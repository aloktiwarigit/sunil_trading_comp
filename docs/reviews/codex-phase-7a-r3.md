OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de678-aefe-7890-946b-4a74deea4894
--------
user
changes against 'enterprise-hardening/phase-6'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 409ms:
 .remember/remember.md                         |  14 +
 functions/src/index.ts                        |   1 +
 functions/src/update_message_preview.ts       | 261 ++++++++++++++++
 functions/test/update_message_preview.test.ts | 417 ++++++++++++++++++++++++++
 snap_now2.png                                 | Bin 63154 -> 84099 bytes
 5 files changed, 693 insertions(+)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 -- functions/src/index.ts functions/src/update_message_preview.ts functions/test/update_message_preview.test.ts .remember/remember.md' in C:\Alok\Business Projects\Almira-Project
 succeeded in 377ms:
diff --git a/.remember/remember.md b/.remember/remember.md
index 2358bf5..68f5fb1 100644
--- a/.remember/remember.md
+++ b/.remember/remember.md
@@ -1,3 +1,17 @@
+# .remember Index
+
+## Compact memory layer (created 2026-04-29)
+
+| File | What it contains |
+|---|---|
+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI workflows, Cloud Functions |
+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, shopkeeper app, marketing site; remaining 5 stories |
+| [ui-quality-bar.md](ui-quality-bar.md) | Typography lock, color rules, screen-state requirements, anti-patterns |
+| [recovery-status.md](recovery-status.md) | Build/test/visual health, integration risks, priority fixes before prod |
+| [ai-workflow.md](ai-workflow.md) | Session protocol, vertical-slice-first, story execution, Codex gate, skill-creation criteria |
+
+---
+
 # Handoff
 
 ## State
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
index 0000000..372a563
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,261 @@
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
+export function derivePreview(message: Record<string, unknown>): string {
+  const type = message.type as string | undefined;
+  switch (type) {
+    case 'voice_note':
+      return '🎤 आवाज़ नोट';
+    case 'price_proposal': {
+      const price = message.proposedPrice as number | undefined;
+      return price != null
+        ? `मूल्य प्रस्ताव: ₹${price.toLocaleString('en-IN')}`
+        : 'मूल्य प्रस्ताव';
+    }
+    case 'text':
+    case 'system':
+    default: {
+      const text = (message.textBody as string | undefined) ?? '';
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
+  const threadSnap = await threadRef.get();
+  if (!threadSnap.exists) {
+    logger.warn(
+      'updateMessagePreview: chatThread parent missing, skipping',
+      { shopId, threadId, messageId },
+    );
+    return;
+  }
+  const threadCustomerUid = threadSnap.data()?.customerUid as
+    | string
+    | undefined;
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
+  const threadUpdate: Record<string, unknown> = {
+    lastMessagePreview: preview,
+    lastMessageAt: now,
+    updatedAt: now,
+  };
+  if (unreadField !== null) {
+    // NOT idempotent under at-least-once retry. See doc-comment.
+    threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
+  }
+  batch.update(threadRef, threadUpdate);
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
index 0000000..e5ea27d
--- /dev/null
+++ b/functions/test/update_message_preview.test.ts
@@ -0,0 +1,417 @@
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
+// Test-controlled chatThread doc shape. Each test sets this before invoking
+// handleMessageCreate to control whether the parent thread exists and what
+// customerUid is stored on it (for trusted unread routing — Codex r2 #1).
+let mockThreadDoc: {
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
+      // Project / other doc reads are not exercised by the current CF, but
+      // return a benign default so any future read-path additions don't
+      // silently throw.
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
+  // Default: thread exists, customer is 'cust-default'. Tests override.
+  mockThreadDoc = {
+    exists: true,
+    data: { customerUid: 'cust-default' },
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
+  test('r1 (Codex r1 #1) — chatThread parent missing → return early, no batch commit, warn logged', async () => {
+    // Pre-r1 the CF used batch.set+merge, which silently CREATED a
+    // malformed parent doc when absent. r1 switched to a pre-batch read:
+    // if the chatThread doc is missing, return early without touching
+    // either parent. The `r1 batch fails` test from r1 is now redundant
+    // because we never reach batch.commit when the thread is missing.
+    mockThreadDoc = { exists: false };
+    await expect(
+      handleMessageCreate(
+        makeEvent({
+          data: { type: 'text', textBody: 'orphan', authorUid: 'alice' },
+        }),
+      ),
+    ).resolves.toBeUndefined();
+    // No batch commit because we return early.
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+    expect(mockBatchUpdate).not.toHaveBeenCalled();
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
+  test('thread missing customerUid → preview written, no unread increment, warn logged', async () => {
+    // The thread doc exists but lacks customerUid (a malformed thread doc
+    // — defensive default). Preview still flows; unread routing skipped.
+    mockThreadDoc = { exists: true, data: {} };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'data', authorUid: 'alice' },
+      }),
+    );
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.lastMessagePreview).toBe('data');
+    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+  });
+});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File functions/src | Select-Object -ExpandProperty FullName; Get-ChildItem -Recurse -File functions/test | Select-Object -ExpandProperty FullName' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
C:\Alok\Business Projects\Almira-Project\functions\src\aggregate_cost_attribution.ts
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts
C:\Alok\Business Projects\Almira-Project\functions\src\index.ts
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts
C:\Alok\Business Projects\Almira-Project\functions\src\kill_switch.ts
C:\Alok\Business Projects\Almira-Project\functions\src\media_cost_monitor.ts
C:\Alok\Business Projects\Almira-Project\functions\src\multi_tenant_audit.ts
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts
C:\Alok\Business Projects\Almira-Project\functions\src\provision_new_shop.ts
C:\Alok\Business Projects\Almira-Project\functions\src\send_udhaar_reminder.ts
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts
C:\Alok\Business Projects\Almira-Project\functions\src\trigger_marketing_rebuild.ts
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts
C:\Alok\Business Projects\Almira-Project\functions\src\lib\hmac_join_token.ts
C:\Alok\Business Projects\Almira-Project\functions\test\aggregate_cost_attribution.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\hmac_join_token.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\join_decision_circle.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\kill_switch.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\provision_new_shop.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\trigger_marketing_rebuild.test.ts
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/index.ts; Get-Content functions/package.json; Get-Content firebase.json -ErrorAction SilentlyContinue' in C:\Alok\Business Projects\Almira-Project
 succeeded in 389ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "chatThreads|messages|lastMessage|unreadCount|authorUid|authorRole" -Context 4,8' in C:\Alok\Business Projects\Almira-Project
 succeeded in 456ms:

  firestore.rules:217:      }
  firestore.rules:218:
  firestore.rules:219:      // ---------------------------------------------------------------------
  firestore.rules:220:      // Sub-collections expand in Sprints 2–6 as stories ship:
> firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
  firestore.rules:222:      //
  firestore.rules:223:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
  firestore.rules:224:      // shared models repos target these four sub-collections:
  firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
  firestore.rules:226:      // Each needs an explicit match clause — otherwise they fall through
  firestore.rules:227:      // to the catch-all `allow read, write: if false` at line 122-124 and
  firestore.rules:228:      // every repo call fails with permission-denied at runtime. Baseline
  firestore.rules:229:      // rules below honor the documented access model; per-story stories
  firestore.rules:281:      // /shops/{shopId}/voiceNotes/{voiceNoteId} — per PRD B1.6/B1.7/B1.8/B1.10.
  firestore.rules:282:      // Phase 1.9 add.
  firestore.rules:283:      // ---------------------------------------------------------------------
  firestore.rules:284:      // Read: public to any shop member — customers hear voice notes
> firestore.rules:285:      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
  firestore.rules:286:      //       B1.10 away banner. The audio file itself is in Cloud Storage
  firestore.rules:287:      //       and is governed by storage.rules (Sprint 3+ delta).
  firestore.rules:288:      // Write: operator-only. Only bhaiya + beta record voice notes per
> firestore.rules:289:      //       VoiceNoteAuthorRole enum. Munshi cannot.
  firestore.rules:290:
  firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
  firestore.rules:292:        allow read: if isSignedIn();
  firestore.rules:293:        allow create, update: if isShopOperator(shopId)
  firestore.rules:294:                              && callerRole() != 'munshi'
  firestore.rules:295:                              && shopIdMatches(shopId)
  firestore.rules:296:                              && shopIsWritable(shopId);
  firestore.rules:297:        // Voice notes are append-only per SAD §5 — no delete path.
  firestore.rules:375:
  firestore.rules:376:      match /feedback/{feedbackId} {
  firestore.rules:377:        allow read: if isSignedIn()
  firestore.rules:378:                    && (isShopOperator(shopId)
> firestore.rules:379:                        || (resource.data.authorUid == request.auth.uid
> firestore.rules:380:                            && resource.data.authorRole == 'customer'));
  firestore.rules:381:        // Uses shopIdMatches() helper for consistency with udhaarLedger
  firestore.rules:382:        // rule. Sprint 2.3 cleanup per code review finding Agent A 🟡 #1.
  firestore.rules:383:        allow create: if isSignedIn()
  firestore.rules:384:                      && shopIdMatches(shopId)
> firestore.rules:385:                      && request.resource.data.authorUid == request.auth.uid
  firestore.rules:386:                      && shopIsWritable(shopId)
  firestore.rules:387:                      && (
  firestore.rules:388:                           (request.resource.data.type in ['customer_nps', 'customer_csat']
  firestore.rules:389:                            && isCustomerOf(shopId))
  firestore.rules:390:                           ||
  firestore.rules:391:                           (request.resource.data.type in ['shopkeeper_burnout_self_report', 
'shopkeeper_usage_sample']
  firestore.rules:392:                            && isOperatorOf(shopId))
  firestore.rules:393:                         );
  firestore.rules:443:        //      the partition check while the other tagged the doc to a victim.
  firestore.rules:444:        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
  firestore.rules:445:        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
  firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
> firestore.rules:447:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
  firestore.rules:448:        //      upiTransactionId cannot be pre-set at create — they belong to
  firestore.rules:449:        //      operator-update or system-patch flows.
  firestore.rules:450:        //   3. amountReceivedByShop IS allowed at create but constrained to
  firestore.rules:451:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
  firestore.rules:452:        //      non-zero value at create is money-state pre-pollution and is
  firestore.rules:453:        //      rejected; the Triple Zero invariant remains enforced at the
  firestore.rules:454:        //      paid/closed state transitions in `allow update` below.
  firestore.rules:455:        //   4. shopIsWritable(shopId) — Phase 5B r3 (Codex r2 #1).
  firestore.rules:473:                      && request.resource.data.keys().hasOnly([
  firestore.rules:474:                           'projectId', 'shopId', 'customerUid', 'customerId',
  firestore.rules:475:                           'state', 'totalAmount', 'amountReceivedByShop',
  firestore.rules:476:                           'lineItems', 'lineItemsCount',
> firestore.rules:477:                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
  firestore.rules:478:                           'occasion', 'customerDisplayName', 'customerPhone',
  firestore.rules:479:                           'createdAt', 'updatedAt'
  firestore.rules:480:                         ]);
  firestore.rules:481:
  firestore.rules:482:        // Update: partitioned by identity + state machine + field restriction.
  firestore.rules:483:        // SEC004 fix: customer updates are now field-restricted via
  firestore.rules:484:        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
  firestore.rules:485:        // typed-patch classes. Without this, a malicious client could set
  firestore.rules:518:                              // (a) General metadata: allowed in any state.
  firestore.rules:519:                              //     customerVpa is NOT here — it travels with
  firestore.rules:520:                              //     the awaiting_verification UPI claim only.
  firestore.rules:521:                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
> firestore.rules:522:                                'occasion', 'unreadCountForCustomer',
  firestore.rules:523:                                'updatedAt', 'customerDisplayName',
  firestore.rules:524:                                'customerPhone'
  firestore.rules:525:                              ])
  firestore.rules:526:                              ||
  firestore.rules:527:                              // (b) Draft-only commerce fields: lineItems + totalAmount.
  firestore.rules:528:                              (resource.data.state == 'draft'
  firestore.rules:529:                               && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  firestore.rules:530:                                    'lineItems', 'totalAmount', 'updatedAt'
  firestore.rules:624:                        // Allowed fields: ProjectOperatorPatch + revert fields +
  firestore.rules:625:                        // transitional last-message-preview fields (Phase 3 CF target).
  firestore.rules:626:                        // Identity fields (projectId, customerId, shopId, customerUid) frozen.
  firestore.rules:627:                        //
> firestore.rules:628:                        // lastMessagePreview / lastMessageAt: written client-side by
  firestore.rules:629:                        // shopkeeper_chat_screen.dart after voice-note send until Phase 3
  firestore.rules:630:                        // routes this to a Cloud Function.
  firestore.rules:631:                        //
  firestore.rules:632:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
  firestore.rules:633:                        // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
  firestore.rules:634:                        (isShopOperator(shopId)
  firestore.rules:635:                         && request.resource.data.shopId == resource.data.shopId
  firestore.rules:636:                         && request.resource.data.customerUid == resource.data.customerUid
  firestore.rules:706:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
  firestore.rules:707:                              'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
  firestore.rules:708:                              'customerDisplayName', 'customerPhone', 'customerVpa',
  firestore.rules:709:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
> firestore.rules:710:                              'unreadCountForShopkeeper',
  firestore.rules:711:                              // ProjectOperatorRevertPatch audit fields
  firestore.rules:712:                              'revertedByUid', 'revertReason',
  firestore.rules:713:                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
  firestore.rules:714:                              'updatedAt',
  firestore.rules:715:                              // Phase 3 migration targets: voice-note preview written 
client-side
> firestore.rules:716:                              'lastMessagePreview', 'lastMessageAt'
  firestore.rules:717:                            ]))
  firestore.rules:718:                      );
  firestore.rules:719:
  firestore.rules:720:        // Customers can delete their own DRAFT projects (removing last item).
  firestore.rules:721:        // Non-draft projects are never deleted (audit trail requirement).
  firestore.rules:722:        allow delete: if isSignedIn()
  firestore.rules:723:                      && resource.data.customerUid == request.auth.uid
  firestore.rules:724:                      && resource.data.state == 'draft';
  firestore.rules:725:      }
  firestore.rules:726:
  firestore.rules:727:      // ---------------------------------------------------------------------
> firestore.rules:728:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
  firestore.rules:729:      // 1:1 chat per project (threadId == projectId).
  firestore.rules:730:      // Metadata doc: participantUids, unread counts, last message preview.
  firestore.rules:731:      // ---------------------------------------------------------------------
  firestore.rules:732:
> firestore.rules:733:      match /chatThreads/{threadId} {
  firestore.rules:734:        // Read: customer reads their own thread via customerUid match (works for
  firestore.rules:735:        // anonymous users who have no shopId claim); operators read all threads
  firestore.rules:736:        // in their shop via isShopOperator (which checks the shopId token claim).
  firestore.rules:737:        // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
  firestore.rules:738:        // able to read shop A's threads before this fix.
  firestore.rules:739:        allow read: if isSignedIn()
  firestore.rules:740:                    && (resource.data.customerUid == request.auth.uid
  firestore.rules:741:                        || isShopOperator(shopId));
  firestore.rules:754:                      && shopIsWritable(shopId)
  firestore.rules:755:                      && (resource.data.customerUid == request.auth.uid
  firestore.rules:756:                          || isShopOperator(shopId))
  firestore.rules:757:                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
> firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
> firestore.rules:759:                           'lastMessagePreview', 'lastMessageAt', 'updatedAt'
  firestore.rules:760:                         ]);
  firestore.rules:761:
  firestore.rules:762:        allow delete: if false;
  firestore.rules:763:
  firestore.rules:764:        // -----------------------------------------------------------------
> firestore.rules:765:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  firestore.rules:766:        // Per PRD P2.5, P2.6, P2.7 + SAD §6 immutability rule.
> firestore.rules:767:        // Messages are immutable after create — only readByUids can update.
  firestore.rules:768:        // -----------------------------------------------------------------
  firestore.rules:769:
> firestore.rules:770:        match /messages/{messageId} {
  firestore.rules:771:          // Read: look up the parent thread's customerUid to allow the thread
  firestore.rules:772:          // owner (including anonymous users who have no shopId claim) and
  firestore.rules:773:          // shop operators. WS5.1: was bare isSignedIn() — now tenant-scoped.
  firestore.rules:774:          allow read: if isSignedIn()
> firestore.rules:775:                      && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  firestore.rules:776:                          || isShopOperator(shopId));
  firestore.rules:777:
  firestore.rules:778:          // Create: only the thread's customerUid or a shop operator may post.
> firestore.rules:779:          // authorUid must match the caller. shopIsWritable prevents writes
  firestore.rules:780:          // into deactivated shops. The get() on the parent thread verifies
  firestore.rules:781:          // membership without a separate collection lookup.
  firestore.rules:782:          allow create: if isSignedIn()
  firestore.rules:783:                        && shopIsWritable(shopId)
> firestore.rules:784:                        && request.resource.data.authorUid == request.auth.uid
> firestore.rules:785:                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  firestore.rules:786:                            || isShopOperator(shopId));
  firestore.rules:787:
  firestore.rules:788:          // Update: ONLY readByUids (read-tracking). Caller must be the thread
  firestore.rules:789:          // owner or a shop operator — same membership check as create.
  firestore.rules:790:          allow update: if isSignedIn()
  firestore.rules:791:                        && shopIsWritable(shopId)
> firestore.rules:792:                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  firestore.rules:793:                            || isShopOperator(shopId))
  firestore.rules:794:                        && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
  firestore.rules:795:
> firestore.rules:796:          // Messages are immutable — never delete.
  firestore.rules:797:          allow delete: if false;
  firestore.rules:798:        }
  firestore.rules:799:      }
  firestore.rules:800:
  firestore.rules:801:      // ---------------------------------------------------------------------
  firestore.rules:802:      // /shops/{shopId}/customers/{customerId} — per PRD I6.2, SAD §4
  firestore.rules:803:      // Customer profile doc created during anonymous auth, upgraded on
  firestore.rules:804:      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart; Select-String -Path packages/lib_core/lib/src/**/*.dart apps/**/*.dart -Pattern "unreadCountFor|lastMessagePreview|chatThreads|ChatThread" -CaseSensitive:$false -Context 2,4' in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:16:25.493477Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
// =============================================================================
// ChatThread â€” Freezed model for /shops/{shopId}/chatThreads/{threadId}.
//
// Same partition discipline as Project per PRD Standing Rule 11.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_thread.freezed.dart';
part 'chat_thread.g.dart';

@freezed
class ChatThread with _$ChatThread {
  const factory ChatThread({
    required String threadId,
    required String shopId,
    required String projectId,
    required String customerUid,
    required String customerDisplayName,
    required List<String> participantUids,
    required DateTime createdAt,
    DateTime? lastMessageAt,
    String? lastMessagePreview,
    @Default(0) int unreadCountForCustomer,
    @Default(0) int unreadCountForShopkeeper,
  }) = _ChatThread;

  factory ChatThread.fromJson(Map<String, dynamic> json) =>
      _$ChatThreadFromJson(json);
}
Select-String : A positional parameter cannot be found that accepts argument 'apps/**/*.dart'.
At line:2 char:64
+ ... hread.dart; Select-String -Path packages/lib_core/lib/src/**/*.dart a ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 495ms:
// =============================================================================
// ChatThread â€” Freezed model for /shops/{shopId}/chatThreads/{threadId}.
//
// Same partition discipline as Project per PRD Standing Rule 11.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_thread.freezed.dart';
part 'chat_thread.g.dart';

@freezed
class ChatThread with _$ChatThread {
  const factory ChatThread({
    required String threadId,
    required String shopId,
    required String projectId,
    required String customerUid,
    required String customerDisplayName,
    required List<String> participantUids,
    required DateTime createdAt,
    DateTime? lastMessageAt,
    String? lastMessagePreview,
    @Default(0) int unreadCountForCustomer,
    @Default(0) int unreadCountForShopkeeper,
  }) = _ChatThread;

  factory ChatThread.fromJson(Map<String, dynamic> json) =>
      _$ChatThreadFromJson(json);
}
Select-String : A positional parameter cannot be found that accepts argument 'apps/**/*.dart'.
At line:2 char:64
+ ... hread.dart; Select-String -Path packages/lib_core/lib/src/**/*.dart a ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path packages,apps | Select-String -Pattern "unreadCountFor|lastMessagePreview|chatThreads|ChatThread" -CaseSensitive:$false -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2883ms:

  packages\lib_core\lib\src\adapters\comms_channel.dart:26://
  packages\lib_core\lib\src\adapters\comms_channel.dart:27:// See PRD I6.5 for acceptance criteria.
> packages\lib_core\lib\src\adapters\comms_channel.dart:28:// See SAD §5 ChatThread + Message + §7 Function 2 for the 
Firestore schema.
  packages\lib_core\lib\src\adapters\comms_channel.dart:29:// See SAD ADR-005 for the architectural rationale.
  packages\lib_core\lib\src\adapters\comms_channel.dart:30:// 
=============================================================================
  packages\lib_core\lib\src\adapters\comms_channel.dart:31:
  packages\lib_core\lib\src\adapters\comms_channel.dart:32:import '../models/message.dart';
  packages\lib_core\lib\src\adapters\comms_channel.dart:46:
  packages\lib_core\lib\src\adapters\comms_channel.dart:47:  /// The Project this conversation is attached to. In 
Firestore, this also
> packages\lib_core\lib\src\adapters\comms_channel.dart:48:  /// equals the `threadId` per SAD §5 ChatThread schema 
(1:1 mapping).
  packages\lib_core\lib\src\adapters\comms_channel.dart:49:  final String projectId;
  packages\lib_core\lib\src\adapters\comms_channel.dart:50:}
  packages\lib_core\lib\src\adapters\comms_channel.dart:51:
  packages\lib_core\lib\src\adapters\comms_channel.dart:52:/// In-app Firestore chat handle — the default backend. The 
UI layer opens
  packages\lib_core\lib\src\adapters\comms_channel.dart:61:  });
  packages\lib_core\lib\src\adapters\comms_channel.dart:62:
> packages\lib_core\lib\src\adapters\comms_channel.dart:63:  /// The threadId is 1:1 with the Project per SAD §5 
ChatThread schema.
  packages\lib_core\lib\src\adapters\comms_channel.dart:64:  String get threadId => projectId;
  packages\lib_core\lib\src\adapters\comms_channel.dart:65:}
  packages\lib_core\lib\src\adapters\comms_channel.dart:66:
  packages\lib_core\lib\src\adapters\comms_channel.dart:67:/// External launcher handle — WhatsApp `wa.me` fallback. 
The UI layer calls
  packages\lib_core\lib\src\adapters\comms_channel.dart:95:
  packages\lib_core\lib\src\adapters\comms_channel.dart:96:  /// The thread (or its parent Project) does not exist. 
Usually means the
> packages\lib_core\lib\src\adapters\comms_channel.dart:97:  /// caller forgot to create the thread via ChatThreadRepo 
before sending.
  packages\lib_core\lib\src\adapters\comms_channel.dart:98:  notFound,
  packages\lib_core\lib\src\adapters\comms_channel.dart:99:
  packages\lib_core\lib\src\adapters\comms_channel.dart:100:  /// Network failure — offline, timeout, DNS, etc.
  packages\lib_core\lib\src\adapters\comms_channel.dart:101:  network,
  packages\lib_core\lib\src\adapters\comms_channel.dart:143:///   1. Every method takes `shopId` + `projectId` as 
explicit parameters —
  packages\lib_core\lib\src\adapters\comms_channel.dart:144:///      there is no ambient state. Shop-scoped per PRD 
Standing Rule 7.
> packages\lib_core\lib\src\adapters\comms_channel.dart:145:///   2. [openConversation] does NOT create the parent 
ChatThread document.
> packages\lib_core\lib\src\adapters\comms_channel.dart:146:///      That is the caller's job via [ChatThreadRepo] — 
Sprint 4 P2.4 adds
  packages\lib_core\lib\src\adapters\comms_channel.dart:147:///      the create-if-missing method. Phase 1 adapter 
assumes the thread
  packages\lib_core\lib\src\adapters\comms_channel.dart:148:///      either exists or will be created by the caller 
before sending.
  packages\lib_core\lib\src\adapters\comms_channel.dart:149:///   3. [sendText] and [sendVoiceNote] check the 
kill-switch flag BEFORE
  packages\lib_core\lib\src\adapters\comms_channel.dart:150:///      any network call, honoring PRD I6.7 AC #7 (<5s 
propagation from
  packages\lib_core\lib\src\adapters\comms_channel.dart:170:  ///
  packages\lib_core\lib\src\adapters\comms_channel.dart:171:  /// Firestore backend: creates a new Message document in
> packages\lib_core\lib\src\adapters\comms_channel.dart:172:  /// 
`shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
> packages\lib_core\lib\src\adapters\comms_channel.dart:173:  /// updates the parent thread's system fields via 
[ChatThreadRepo].
  packages\lib_core\lib\src\adapters\comms_channel.dart:174:  ///
  packages\lib_core\lib\src\adapters\comms_channel.dart:175:  /// WhatsApp backend: throws 
[CommsChannelErrorCode.notSupported]. Callers
  packages\lib_core\lib\src\adapters\comms_channel.dart:176:  /// that hold an [ExternalConversationHandle] should not 
call this method.
  packages\lib_core\lib\src\adapters\comms_channel.dart:177:  ///
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:3://
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:4:// Writes/reads Messages in the sub-sub-collection:
> packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:5://   
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:6://
> packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:7:// The thread is assumed to exist (created via 
ChatThreadRepo in Sprint 4
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:8:// P2.4). This adapter is strictly the message I/O 
layer; it does not create
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:9:// threads, does not manage participant 
membership, and does not update
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:10:// read-tracking state — all of those are 
separate concerns.
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:11://
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:46:
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:47:  /// Collection reference for the messages 
sub-sub-collection of a thread.
> packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  /// Path: 
`shops/{shopId}/chatThreads/{projectId}/messages`.
> packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:49:  /// Note: the deployed Firestore rules use 
`chatThreads` (camelCase) per
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:50:  /// `firestore.rules` line 157 — this must 
match or writes get
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:51:  /// permission-denied once rules are deployed 
for chat.
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:52:  CollectionReference<Map<String, dynamic>> 
_messagesCollection(
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:53:    String shopId,
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:57:        .collection('shops')
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:58:        .doc(shopId)
> packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:        .collection('chatThreads')
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:60:        .doc(projectId)
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:61:        .collection('messages');
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:62:  }
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:63:
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:71:    // Firestore backend: return a handle that 
keys send/observe calls.
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:72:    // Does NOT create the parent thread document 
— caller's responsibility
> packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:73:    // via ChatThreadRepo (Sprint 4 P2.4).
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:74:    return FirestoreConversationHandle(
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:75:      shopId: shopId,
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:76:      projectId: projectId,
  packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:77:    );
  packages\lib_core\lib\src\locale\strings_base.dart:177:
  packages\lib_core\lib\src\locale\strings_base.dart:178:  /// Title of the Sunil-bhaiya Ka Kamra chat thread.
> packages\lib_core\lib\src\locale\strings_base.dart:179:  String get chatThreadTitle;
  packages\lib_core\lib\src\locale\strings_base.dart:180:
  packages\lib_core\lib\src\locale\strings_base.dart:181:  /// Chat input placeholder.
  packages\lib_core\lib\src\locale\strings_base.dart:182:  String get chatInputPlaceholder;
  packages\lib_core\lib\src\locale\strings_base.dart:183:
  packages\lib_core\lib\src\locale\strings_base.dart:188:  /// Chat thread title with order suffix.
  packages\lib_core\lib\src\locale\strings_base.dart:189:  /// Example hi: `सुनील भैया का कमरा — आपका ऑर्डर #abc123`
> packages\lib_core\lib\src\locale\strings_base.dart:190:  String chatThreadTitleWithOrder(String suffix);
  packages\lib_core\lib\src\locale\strings_base.dart:191:
  packages\lib_core\lib\src\locale\strings_base.dart:192:  /// "My list" title for the draft list screen.
  packages\lib_core\lib\src\locale\strings_base.dart:193:  String get myListTitle;
  packages\lib_core\lib\src\locale\strings_base.dart:194:
  packages\lib_core\lib\src\locale\strings_en.dart:134:
  packages\lib_core\lib\src\locale\strings_en.dart:135:  @override
> packages\lib_core\lib\src\locale\strings_en.dart:136:  String get chatThreadTitle => "Sunil-bhaiya's room";
  packages\lib_core\lib\src\locale\strings_en.dart:137:
  packages\lib_core\lib\src\locale\strings_en.dart:138:  @override
  packages\lib_core\lib\src\locale\strings_en.dart:139:  String get chatInputPlaceholder => 'Type your message here…';
  packages\lib_core\lib\src\locale\strings_en.dart:140:
  packages\lib_core\lib\src\locale\strings_en.dart:142:
  packages\lib_core\lib\src\locale\strings_en.dart:143:  @override
> packages\lib_core\lib\src\locale\strings_en.dart:144:  String chatThreadTitleWithOrder(String suffix) =>
  packages\lib_core\lib\src\locale\strings_en.dart:145:      "Sunil-bhaiya's room — your order #$suffix";
  packages\lib_core\lib\src\locale\strings_en.dart:146:
  packages\lib_core\lib\src\locale\strings_en.dart:147:  @override
  packages\lib_core\lib\src\locale\strings_en.dart:148:  String get myListTitle => 'My list';
  packages\lib_core\lib\src\locale\strings_hi.dart:140:
  packages\lib_core\lib\src\locale\strings_hi.dart:141:  @override
> packages\lib_core\lib\src\locale\strings_hi.dart:142:  String get chatThreadTitle => 'सुनील भैया का कमरा';
  packages\lib_core\lib\src\locale\strings_hi.dart:143:
  packages\lib_core\lib\src\locale\strings_hi.dart:144:  @override
  packages\lib_core\lib\src\locale\strings_hi.dart:145:  String get chatInputPlaceholder => 'यहाँ संदेश लिखिए...';
  packages\lib_core\lib\src\locale\strings_hi.dart:146:
  packages\lib_core\lib\src\locale\strings_hi.dart:148:
  packages\lib_core\lib\src\locale\strings_hi.dart:149:  @override
> packages\lib_core\lib\src\locale\strings_hi.dart:150:  String chatThreadTitleWithOrder(String suffix) =>
  packages\lib_core\lib\src\locale\strings_hi.dart:151:      'सुनील भैया का कमरा — आपका ऑर्डर #$suffix';
  packages\lib_core\lib\src\locale\strings_hi.dart:152:
  packages\lib_core\lib\src\locale\strings_hi.dart:153:  @override
  packages\lib_core\lib\src\locale\strings_hi.dart:154:  String get myListTitle => 'मेरी सूची';
  packages\lib_core\lib\src\models\chat_thread.dart:1:// 
=============================================================================
> packages\lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — Freezed model for 
/shops/{shopId}/chatThreads/{threadId}.
  packages\lib_core\lib\src\models\chat_thread.dart:3://
  packages\lib_core\lib\src\models\chat_thread.dart:4:// Same partition discipline as Project per PRD Standing Rule 11.
  packages\lib_core\lib\src\models\chat_thread.dart:5:// 
=============================================================================
  packages\lib_core\lib\src\models\chat_thread.dart:6:
  packages\lib_core\lib\src\models\chat_thread.dart:11:
  packages\lib_core\lib\src\models\chat_thread.dart:12:@freezed
> packages\lib_core\lib\src\models\chat_thread.dart:13:class ChatThread with _$ChatThread {
> packages\lib_core\lib\src\models\chat_thread.dart:14:  const factory ChatThread({
  packages\lib_core\lib\src\models\chat_thread.dart:15:    required String threadId,
  packages\lib_core\lib\src\models\chat_thread.dart:16:    required String shopId,
  packages\lib_core\lib\src\models\chat_thread.dart:17:    required String projectId,
  packages\lib_core\lib\src\models\chat_thread.dart:18:    required String customerUid,
  packages\lib_core\lib\src\models\chat_thread.dart:21:    required DateTime createdAt,
  packages\lib_core\lib\src\models\chat_thread.dart:22:    DateTime? lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread.dart:23:    String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\chat_thread.dart:26:  }) = _ChatThread;
  packages\lib_core\lib\src\models\chat_thread.dart:27:
> packages\lib_core\lib\src\models\chat_thread.dart:28:  factory ChatThread.fromJson(Map<String, dynamic> json) =>
> packages\lib_core\lib\src\models\chat_thread.dart:29:      _$ChatThreadFromJson(json);
  packages\lib_core\lib\src\models\chat_thread.dart:30:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:15:    'It seems like you constructed your class using 
`MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use 
it.\nPlease check the documentation here for more information: 
https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:16:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:17:ChatThread _$ChatThreadFromJson(Map<String, dynamic> 
json) {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:18:  return _ChatThread.fromJson(json);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:19:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:20:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:21:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:22:mixin _$ChatThread {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:23:  String get threadId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:24:  String get shopId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:25:  String get projectId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:26:  String get customerUid => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:29:  DateTime get createdAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:30:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:31:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:32:  int get unreadCountForCustomer => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:33:  int get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:34:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:35:  /// Serializes this ChatThread to a JSON map.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:36:  Map<String, dynamic> toJson() => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:37:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:38:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:39:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:40:  @JsonKey(includeFromJson: false, includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:41:  $ChatThreadCopyWith<ChatThread> get copyWith =>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:42:      throw _privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:43:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:44:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:45:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:46:abstract class $ChatThreadCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:47:  factory $ChatThreadCopyWith(
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:48:          ChatThread value, $Res Function(ChatThread) 
then) =
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:49:      _$ChatThreadCopyWithImpl<$Res, ChatThread>;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:50:  @useResult
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:51:  $Res call(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:52:      {String threadId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:53:      String shopId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:58:      DateTime createdAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:59:      DateTime? lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:60:      String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:61:      int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:62:      int unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:63:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:64:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:65:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:66:class _$ChatThreadCopyWithImpl<$Res, $Val extends 
ChatThread>
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:67:    implements $ChatThreadCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:68:  _$ChatThreadCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:69:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:70:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:71:  final $Val _value;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:72:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:73:  final $Res Function($Val) _then;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:74:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:75:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:76:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:77:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:78:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:79:  $Res call({
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:86:    Object? createdAt = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:87:    Object? lastMessageAt = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:88:    Object? lastMessagePreview = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:89:    Object? unreadCountForCustomer = null,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:90:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:91:  }) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:92:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:93:      threadId: null == threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:94:          ? _value.threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:123:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:124:              as DateTime?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:125:      lastMessagePreview: freezed == lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:126:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:127:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:128:              as String?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:129:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:130:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:131:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:132:              as int,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:133:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:134:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:135:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:136:              as int,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:137:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:138:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:139:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:140:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:141:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:142:abstract class _$$ChatThreadImplCopyWith<$Res>
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:143:    implements $ChatThreadCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:144:  factory _$$ChatThreadImplCopyWith(
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:145:          _$ChatThreadImpl value, $Res 
Function(_$ChatThreadImpl) then) =
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:146:      __$$ChatThreadImplCopyWithImpl<$Res>;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:147:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:148:  @useResult
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:149:  $Res call(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:150:      {String threadId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:156:      DateTime createdAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:157:      DateTime? lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:158:      String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:159:      int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:160:      int unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:161:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:162:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:163:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:164:class __$$ChatThreadImplCopyWithImpl<$Res>
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:165:    extends _$ChatThreadCopyWithImpl<$Res, 
_$ChatThreadImpl>
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:166:    implements _$$ChatThreadImplCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:167:  __$$ChatThreadImplCopyWithImpl(
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:168:      _$ChatThreadImpl _value, $Res 
Function(_$ChatThreadImpl) _then)
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:169:      : super(_value, _then);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:170:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:171:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:172:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:173:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:174:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:175:  $Res call({
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:182:    Object? createdAt = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:183:    Object? lastMessageAt = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:184:    Object? lastMessagePreview = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:185:    Object? unreadCountForCustomer = null,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:186:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:187:  }) {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:188:    return _then(_$ChatThreadImpl(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:189:      threadId: null == threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:190:          ? _value.threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:191:          : threadId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:192:              as String,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:219:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:220:              as DateTime?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:221:      lastMessagePreview: freezed == lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:222:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:223:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:224:              as String?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:225:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:226:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:227:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:228:              as int,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:229:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:230:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:231:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:232:              as int,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:233:    ));
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:234:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:235:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:237:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:238:@JsonSerializable()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:239:class _$ChatThreadImpl implements _ChatThread {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:240:  const _$ChatThreadImpl(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:241:      {required this.threadId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:242:      required this.shopId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:243:      required this.projectId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:244:      required this.customerUid,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:247:      required this.createdAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:248:      this.lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:249:      this.lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:250:      this.unreadCountForCustomer = 0,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:251:      this.unreadCountForShopkeeper = 0})
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:252:      : _participantUids = participantUids;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:253:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:254:  factory _$ChatThreadImpl.fromJson(Map<String, 
dynamic> json) =>
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:255:      _$$ChatThreadImplFromJson(json);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:256:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:257:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:258:  final String threadId;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:259:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:278:  final DateTime? lastMessageAt;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:279:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:280:  final String? lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:281:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:282:  @JsonKey()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:283:  final int unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:284:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:285:  @JsonKey()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:286:  final int unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:287:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:288:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:289:  String toString() {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:290:    return 'ChatThread(threadId: $threadId, shopId: 
$shopId, projectId: $projectId, customerUid: $customerUid, customerDisplayName: $customerDisplayName, participantUids: 
$participantUids, createdAt: $createdAt, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, 
unreadCountForCustomer: $unreadCountForCustomer, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:291:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:292:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:293:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:294:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:295:    return identical(this, other) ||
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:296:        (other.runtimeType == runtimeType &&
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:297:            other is _$ChatThreadImpl &&
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:298:            (identical(other.threadId, threadId) ||
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:299:                other.threadId == threadId) &&
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:300:            (identical(other.shopId, shopId) || 
other.shopId == shopId) &&
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:301:            (identical(other.projectId, projectId) ||
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:311:            (identical(other.lastMessageAt, 
lastMessageAt) ||
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:312:                other.lastMessageAt == lastMessageAt) 
&&
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:313:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:314:                other.lastMessagePreview == 
lastMessagePreview) &&
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:315:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:316:                other.unreadCountForCustomer == 
unreadCountForCustomer) &&
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:317:            (identical(
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:318:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:319:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:320:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:321:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:322:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:323:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:332:      createdAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:333:      lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:334:      lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:335:      unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:336:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:337:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:338:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:339:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:340:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:341:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:342:  @pragma('vm:prefer-inline')
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:343:  _$$ChatThreadImplCopyWith<_$ChatThreadImpl> get 
copyWith =>
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:344:      
__$$ChatThreadImplCopyWithImpl<_$ChatThreadImpl>(this, _$identity);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:345:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:346:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:347:  Map<String, dynamic> toJson() {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:348:    return _$$ChatThreadImplToJson(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:349:      this,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:350:    );
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:351:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:352:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:353:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:354:abstract class _ChatThread implements ChatThread {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:355:  const factory _ChatThread(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:356:      {required final String threadId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:357:      required final String shopId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:358:      required final String projectId,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:359:      required final String customerUid,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:362:      required final DateTime createdAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:363:      final DateTime? lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:364:      final String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:365:      final int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:366:      final int unreadCountForShopkeeper}) = 
_$ChatThreadImpl;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:367:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:368:  factory _ChatThread.fromJson(Map<String, dynamic> 
json) =
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:369:      _$ChatThreadImpl.fromJson;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:370:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:371:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:372:  String get threadId;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:373:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:386:  DateTime? get lastMessageAt;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:387:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:388:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:389:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:390:  int get unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:391:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:392:  int get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:393:
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:394:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:395:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:396:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:397:  @JsonKey(includeFromJson: false, includeToJson: 
false)
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:398:  _$$ChatThreadImplCopyWith<_$ChatThreadImpl> get 
copyWith =>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:399:      throw _privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:400:}
  packages\lib_core\lib\src\models\chat_thread.g.dart:7:// 
**************************************************************************
  packages\lib_core\lib\src\models\chat_thread.g.dart:8:
> packages\lib_core\lib\src\models\chat_thread.g.dart:9:_$ChatThreadImpl _$$ChatThreadImplFromJson(Map<String, 
dynamic> json) =>
> packages\lib_core\lib\src\models\chat_thread.g.dart:10:    _$ChatThreadImpl(
  packages\lib_core\lib\src\models\chat_thread.g.dart:11:      threadId: json['threadId'] as String,
  packages\lib_core\lib\src\models\chat_thread.g.dart:12:      shopId: json['shopId'] as String,
  packages\lib_core\lib\src\models\chat_thread.g.dart:13:      projectId: json['projectId'] as String,
  packages\lib_core\lib\src\models\chat_thread.g.dart:14:      customerUid: json['customerUid'] as String,
  packages\lib_core\lib\src\models\chat_thread.g.dart:21:          ? null
  packages\lib_core\lib\src\models\chat_thread.g.dart:22:          : DateTime.parse(json['lastMessageAt'] as String),
> packages\lib_core\lib\src\models\chat_thread.g.dart:23:      lastMessagePreview: json['lastMessagePreview'] as 
String?,
> packages\lib_core\lib\src\models\chat_thread.g.dart:24:      unreadCountForCustomer:
> packages\lib_core\lib\src\models\chat_thread.g.dart:25:          (json['unreadCountForCustomer'] as num?)?.toInt() 
?? 0,
> packages\lib_core\lib\src\models\chat_thread.g.dart:26:      unreadCountForShopkeeper:
> packages\lib_core\lib\src\models\chat_thread.g.dart:27:          (json['unreadCountForShopkeeper'] as num?)?.toInt() 
?? 0,
  packages\lib_core\lib\src\models\chat_thread.g.dart:28:    );
  packages\lib_core\lib\src\models\chat_thread.g.dart:29:
> packages\lib_core\lib\src\models\chat_thread.g.dart:30:Map<String, dynamic> _$$ChatThreadImplToJson(_$ChatThreadImpl 
instance) =>
  packages\lib_core\lib\src\models\chat_thread.g.dart:31:    <String, dynamic>{
  packages\lib_core\lib\src\models\chat_thread.g.dart:32:      'threadId': instance.threadId,
  packages\lib_core\lib\src\models\chat_thread.g.dart:33:      'shopId': instance.shopId,
  packages\lib_core\lib\src\models\chat_thread.g.dart:34:      'projectId': instance.projectId,
  packages\lib_core\lib\src\models\chat_thread.g.dart:38:      'createdAt': instance.createdAt.toIso8601String(),
  packages\lib_core\lib\src\models\chat_thread.g.dart:39:      'lastMessageAt': 
instance.lastMessageAt?.toIso8601String(),
> packages\lib_core\lib\src\models\chat_thread.g.dart:40:      'lastMessagePreview': instance.lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.g.dart:41:      'unreadCountForCustomer': 
instance.unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.g.dart:42:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread.g.dart:43:    };
  packages\lib_core\lib\src\models\chat_thread_patch.dart:1:// 
=============================================================================
> packages\lib_core\lib\src\models\chat_thread_patch.dart:2:// ChatThread patches — partition discipline for 
ChatThread writes.
  packages\lib_core\lib\src\models\chat_thread_patch.dart:3://
  packages\lib_core\lib\src\models\chat_thread_patch.dart:4:// Per PRD Standing Rule 11 and SAD §9, same shape as 
Project patches:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: 
unreadCountForCustomer only
> packages\lib_core\lib\src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper 
+ participant mgmt
> packages\lib_core\lib\src\models\chat_thread_patch.dart:7://   - System patches: lastMessageAt, lastMessagePreview 
(Cloud Function only)
  packages\lib_core\lib\src\models\chat_thread_patch.dart:8://
  packages\lib_core\lib\src\models\chat_thread_patch.dart:9:// See `project_patch.dart` for the design rationale on 
why these are three
  packages\lib_core\lib\src\models\chat_thread_patch.dart:10:// separate classes, not one sealed union.
  packages\lib_core\lib\src\models\chat_thread_patch.dart:11:// 
=============================================================================
  packages\lib_core\lib\src\models\chat_thread_patch.dart:16:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:17:@freezed
> packages\lib_core\lib\src\models\chat_thread_patch.dart:18:class ChatThreadParticipantPatch with 
_$ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:19:  const factory ChatThreadParticipantPatch({
> packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread_patch.dart:21:  }) = _ChatThreadParticipantPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:22:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:23:  const ChatThreadParticipantPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:24:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:25:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:26:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = 
unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:29:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:30:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:31:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:32:}
  packages\lib_core\lib\src\models\chat_thread_patch.dart:33:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:34:@freezed
> packages\lib_core\lib\src\models\chat_thread_patch.dart:35:class ChatThreadOperatorPatch with 
_$ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:36:  const factory ChatThreadOperatorPatch({
> packages\lib_core\lib\src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.dart:38:    List<String>? participantUids,
> packages\lib_core\lib\src\models\chat_thread_patch.dart:39:  }) = _ChatThreadOperatorPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:40:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:41:  const ChatThreadOperatorPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:42:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:43:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:44:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:47:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:48:    if (participantUids != null) out['participantUids'] = 
participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:49:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:50:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:52:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:53:@freezed
> packages\lib_core\lib\src\models\chat_thread_patch.dart:54:class ChatThreadSystemPatch with _$ChatThreadSystemPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:55:  const factory ChatThreadSystemPatch({
  packages\lib_core\lib\src\models\chat_thread_patch.dart:56:    DateTime? lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread_patch.dart:57:    String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread_patch.dart:58:  }) = _ChatThreadSystemPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:59:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:60:  const ChatThreadSystemPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:61:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:62:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:63:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\chat_thread_patch.dart:64:    if (lastMessageAt != null) out['lastMessageAt'] = 
lastMessageAt;
> packages\lib_core\lib\src\models\chat_thread_patch.dart:65:    if (lastMessagePreview != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:66:      out['lastMessagePreview'] = lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:67:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:68:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:69:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:70:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:16:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:17:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:18:mixin _$ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:19:  int? get unreadCountForCustomer => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:20:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:21:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:22:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:23:  @JsonKey(includeFromJson: false, includeToJson: 
false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:24:  
$ChatThreadParticipantPatchCopyWith<ChatThreadParticipantPatch>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:25:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:26:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:27:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:28:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:29:abstract class 
$ChatThreadParticipantPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:30:  factory 
$ChatThreadParticipantPatchCopyWith(ChatThreadParticipantPatch value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:31:          $Res 
Function(ChatThreadParticipantPatch) then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:32:      
_$ChatThreadParticipantPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:33:          ChatThreadParticipantPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:34:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:35:  $Res call({int? unreadCountForCustomer});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:36:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:37:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:38:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:39:class 
_$ChatThreadParticipantPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:40:        $Val extends ChatThreadParticipantPatch>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:41:    implements 
$ChatThreadParticipantPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:42:  
_$ChatThreadParticipantPatchCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:43:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:44:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:45:  final $Val _value;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:46:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:47:  final $Res Function($Val) _then;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:48:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:49:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:50:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:51:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:52:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:53:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:54:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:55:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:56:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:57:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:58:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:59:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:60:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:61:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:62:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:63:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:64:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:65:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:66:abstract class 
_$$ChatThreadParticipantPatchImplCopyWith<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:67:    implements 
$ChatThreadParticipantPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:68:  factory 
_$$ChatThreadParticipantPatchImplCopyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:69:          _$ChatThreadParticipantPatchImpl value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:70:          $Res 
Function(_$ChatThreadParticipantPatchImpl) then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:71:      
__$$ChatThreadParticipantPatchImplCopyWithImpl<$Res>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:72:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:73:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:74:  $Res call({int? unreadCountForCustomer});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:75:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:76:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:77:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:78:class 
__$$ChatThreadParticipantPatchImplCopyWithImpl<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:79:    extends 
_$ChatThreadParticipantPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:80:        _$ChatThreadParticipantPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:81:    implements 
_$$ChatThreadParticipantPatchImplCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:82:  __$$ChatThreadParticipantPatchImplCopyWithImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:83:      _$ChatThreadParticipantPatchImpl _value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:84:      $Res 
Function(_$ChatThreadParticipantPatchImpl) _then)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:85:      : super(_value, _then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:86:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:87:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:88:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:89:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:90:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:91:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:92:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:93:  }) {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:94:    return _then(_$ChatThreadParticipantPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:95:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:96:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:97:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:98:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:99:    ));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:100:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:101:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:103:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:104:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:105:class _$ChatThreadParticipantPatchImpl extends 
_ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:106:  const 
_$ChatThreadParticipantPatchImpl({this.unreadCountForCustomer})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:107:      : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:108:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:109:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:110:  final int? unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:111:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:112:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:113:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:114:    return 
'ChatThreadParticipantPatch(unreadCountForCustomer: $unreadCountForCustomer)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:115:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:116:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:117:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:118:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:119:    return identical(this, other) ||
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:120:        (other.runtimeType == runtimeType &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:121:            other is 
_$ChatThreadParticipantPatchImpl &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:122:            
(identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:123:                other.unreadCountForCustomer == 
unreadCountForCustomer));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:124:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:125:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:126:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:127:  int get hashCode => Object.hash(runtimeType, 
unreadCountForCustomer);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:128:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:129:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:130:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:131:  @JsonKey(includeFromJson: false, 
includeToJson: false)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:132:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:133:  @pragma('vm:prefer-inline')
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:134:  
_$$ChatThreadParticipantPatchImplCopyWith<_$ChatThreadParticipantPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:135:      get copyWith => 
__$$ChatThreadParticipantPatchImplCopyWithImpl<
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:136:          
_$ChatThreadParticipantPatchImpl>(this, _$identity);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:137:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:138:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:139:abstract class _ChatThreadParticipantPatch 
extends ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:140:  const factory _ChatThreadParticipantPatch(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:141:      {final int? unreadCountForCustomer}) = 
_$ChatThreadParticipantPatchImpl;
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:142:  const _ChatThreadParticipantPatch._() : 
super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:143:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:144:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:145:  int? get unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:146:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:147:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:148:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:149:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:150:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:151:  
_$$ChatThreadParticipantPatchImplCopyWith<_$ChatThreadParticipantPatchImpl>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:152:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:153:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:154:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:155:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:156:mixin _$ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:157:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:158:  List<String>? get participantUids => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:159:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:160:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:161:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:162:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:163:  
$ChatThreadOperatorPatchCopyWith<ChatThreadOperatorPatch> get copyWith =>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:164:      throw _privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:165:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:166:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:167:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:168:abstract class 
$ChatThreadOperatorPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:169:  factory 
$ChatThreadOperatorPatchCopyWith(ChatThreadOperatorPatch value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:170:          $Res Function(ChatThreadOperatorPatch) 
then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:171:      
_$ChatThreadOperatorPatchCopyWithImpl<$Res, ChatThreadOperatorPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:172:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:173:  $Res call({int? unreadCountForShopkeeper, 
List<String>? participantUids});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:174:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:175:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:176:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:177:class _$ChatThreadOperatorPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:178:        $Val extends ChatThreadOperatorPatch>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:179:    implements 
$ChatThreadOperatorPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:180:  
_$ChatThreadOperatorPatchCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:181:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:182:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:183:  final $Val _value;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:184:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:185:  final $Res Function($Val) _then;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:186:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:187:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:188:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:189:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:190:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:191:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:192:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:193:    Object? participantUids = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:194:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:195:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:196:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:197:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:198:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:199:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:200:      participantUids: freezed == participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:201:          ? _value.participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:202:          : participantUids // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:207:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:208:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:209:abstract class 
_$$ChatThreadOperatorPatchImplCopyWith<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:210:    implements 
$ChatThreadOperatorPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:211:  factory _$$ChatThreadOperatorPatchImplCopyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:212:          _$ChatThreadOperatorPatchImpl value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:213:          $Res 
Function(_$ChatThreadOperatorPatchImpl) then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:214:      
__$$ChatThreadOperatorPatchImplCopyWithImpl<$Res>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:215:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:216:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:217:  $Res call({int? unreadCountForShopkeeper, 
List<String>? participantUids});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:218:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:219:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:220:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:221:class 
__$$ChatThreadOperatorPatchImplCopyWithImpl<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:222:    extends 
_$ChatThreadOperatorPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:223:        _$ChatThreadOperatorPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:224:    implements 
_$$ChatThreadOperatorPatchImplCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:225:  __$$ChatThreadOperatorPatchImplCopyWithImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:226:      _$ChatThreadOperatorPatchImpl _value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:227:      $Res 
Function(_$ChatThreadOperatorPatchImpl) _then)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:228:      : super(_value, _then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:229:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:230:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:231:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:232:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:233:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:234:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:235:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:236:    Object? participantUids = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:237:  }) {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:238:    return _then(_$ChatThreadOperatorPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:239:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:240:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:241:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:242:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:243:      participantUids: freezed == participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:244:          ? _value._participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:245:          : participantUids // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:251:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:252:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:253:class _$ChatThreadOperatorPatchImpl extends 
_ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:254:  const _$ChatThreadOperatorPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:255:      {this.unreadCountForShopkeeper, final 
List<String>? participantUids})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:256:      : _participantUids = participantUids,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:257:        super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:258:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:259:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:260:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:261:  final List<String>? _participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:262:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:263:  List<String>? get participantUids {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:264:    final value = _participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:271:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:272:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:273:    return 
'ChatThreadOperatorPatch(unreadCountForShopkeeper: $unreadCountForShopkeeper, participantUids: $participantUids)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:274:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:275:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:276:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:277:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:278:    return identical(this, other) ||
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:279:        (other.runtimeType == runtimeType &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:280:            other is 
_$ChatThreadOperatorPatchImpl &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:281:            (identical(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:282:                    
other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:283:                other.unreadCountForShopkeeper 
== unreadCountForShopkeeper) &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:284:            const DeepCollectionEquality()
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:285:                .equals(other._participantUids, 
_participantUids));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:286:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:287:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:288:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:289:  int get hashCode => Object.hash(runtimeType, 
unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:290:      const 
DeepCollectionEquality().hash(_participantUids));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:291:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:292:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:293:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:294:  @JsonKey(includeFromJson: false, 
includeToJson: false)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:295:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:296:  @pragma('vm:prefer-inline')
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:297:  
_$$ChatThreadOperatorPatchImplCopyWith<_$ChatThreadOperatorPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:298:      get copyWith => 
__$$ChatThreadOperatorPatchImplCopyWithImpl<
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:299:          _$ChatThreadOperatorPatchImpl>(this, 
_$identity);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:300:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:301:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:302:abstract class _ChatThreadOperatorPatch extends 
ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:303:  const factory _ChatThreadOperatorPatch(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:304:      {final int? unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:305:      final List<String>? participantUids}) = 
_$ChatThreadOperatorPatchImpl;
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:306:  const _ChatThreadOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:307:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:308:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:309:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:310:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:311:  List<String>? get participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:312:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:313:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:314:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:315:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:316:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:317:  
_$$ChatThreadOperatorPatchImplCopyWith<_$ChatThreadOperatorPatchImpl>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:318:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:319:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:320:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:321:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:322:mixin _$ChatThreadSystemPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:323:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:324:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:325:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:326:  /// Create a copy of ChatThreadSystemPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:327:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:328:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:329:  
$ChatThreadSystemPatchCopyWith<ChatThreadSystemPatch> get copyWith =>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:330:      throw _privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:331:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:332:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:333:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:334:abstract class 
$ChatThreadSystemPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:335:  factory 
$ChatThreadSystemPatchCopyWith(ChatThreadSystemPatch value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:336:          $Res Function(ChatThreadSystemPatch) 
then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:337:      _$ChatThreadSystemPatchCopyWithImpl<$Res, 
ChatThreadSystemPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:338:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:339:  $Res call({DateTime? lastMessageAt, String? 
lastMessagePreview});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:340:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:341:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:342:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:343:class _$ChatThreadSystemPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:344:        $Val extends ChatThreadSystemPatch>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:345:    implements 
$ChatThreadSystemPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:346:  
_$ChatThreadSystemPatchCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:347:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:348:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:349:  final $Val _value;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:350:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:351:  final $Res Function($Val) _then;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:352:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:353:  /// Create a copy of ChatThreadSystemPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:354:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:355:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:356:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:357:  $Res call({
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:358:    Object? lastMessageAt = freezed,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:359:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:360:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:361:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:362:      lastMessageAt: freezed == lastMessageAt
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:363:          ? _value.lastMessageAt
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:364:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:365:              as DateTime?,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:366:      lastMessagePreview: freezed == 
lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:367:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:368:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:369:              as String?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:370:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:371:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:372:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:373:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:374:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:375:abstract class 
_$$ChatThreadSystemPatchImplCopyWith<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:376:    implements 
$ChatThreadSystemPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:377:  factory _$$ChatThreadSystemPatchImplCopyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:378:          _$ChatThreadSystemPatchImpl value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:379:          $Res 
Function(_$ChatThreadSystemPatchImpl) then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:380:      
__$$ChatThreadSystemPatchImplCopyWithImpl<$Res>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:381:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:382:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:383:  $Res call({DateTime? lastMessageAt, String? 
lastMessagePreview});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:384:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:385:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:386:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:387:class 
__$$ChatThreadSystemPatchImplCopyWithImpl<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:388:    extends 
_$ChatThreadSystemPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:389:        _$ChatThreadSystemPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:390:    implements 
_$$ChatThreadSystemPatchImplCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:391:  
__$$ChatThreadSystemPatchImplCopyWithImpl(_$ChatThreadSystemPatchImpl _value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:392:      $Res Function(_$ChatThreadSystemPatchImpl) 
_then)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:393:      : super(_value, _then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:394:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:395:  /// Create a copy of ChatThreadSystemPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:396:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:397:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:398:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:399:  $Res call({
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:400:    Object? lastMessageAt = freezed,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:401:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:402:  }) {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:403:    return _then(_$ChatThreadSystemPatchImpl(
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:404:      lastMessageAt: freezed == lastMessageAt
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:405:          ? _value.lastMessageAt
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:406:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:407:              as DateTime?,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:408:      lastMessagePreview: freezed == 
lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:409:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:410:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:411:              as String?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:412:    ));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:413:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:414:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:416:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:417:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:418:class _$ChatThreadSystemPatchImpl extends 
_ChatThreadSystemPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:419:  const _$ChatThreadSystemPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:420:      {this.lastMessageAt, 
this.lastMessagePreview})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:421:      : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:422:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:423:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:424:  final DateTime? lastMessageAt;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:425:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:426:  final String? lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:427:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:428:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:429:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:430:    return 'ChatThreadSystemPatch(lastMessageAt: 
$lastMessageAt, lastMessagePreview: $lastMessagePreview)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:431:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:432:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:433:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:434:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:435:    return identical(this, other) ||
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:436:        (other.runtimeType == runtimeType &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:437:            other is _$ChatThreadSystemPatchImpl 
&&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:438:            (identical(other.lastMessageAt, 
lastMessageAt) ||
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:439:                other.lastMessageAt == 
lastMessageAt) &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:440:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:441:                other.lastMessagePreview == 
lastMessagePreview));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:442:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:443:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:444:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:445:  int get hashCode =>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:446:      Object.hash(runtimeType, lastMessageAt, 
lastMessagePreview);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:447:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:448:  /// Create a copy of ChatThreadSystemPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:449:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:450:  @JsonKey(includeFromJson: false, 
includeToJson: false)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:451:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:452:  @pragma('vm:prefer-inline')
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:453:  
_$$ChatThreadSystemPatchImplCopyWith<_$ChatThreadSystemPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:454:      get copyWith => 
__$$ChatThreadSystemPatchImplCopyWithImpl<
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:455:          _$ChatThreadSystemPatchImpl>(this, 
_$identity);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:456:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:457:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:458:abstract class _ChatThreadSystemPatch extends 
ChatThreadSystemPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:459:  const factory _ChatThreadSystemPatch(
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:460:      {final DateTime? lastMessageAt,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:461:      final String? lastMessagePreview}) = 
_$ChatThreadSystemPatchImpl;
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:462:  const _ChatThreadSystemPatch._() : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:463:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:464:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:465:  DateTime? get lastMessageAt;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:466:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:467:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:468:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:469:  /// Create a copy of ChatThreadSystemPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:470:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:471:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:472:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:473:  
_$$ChatThreadSystemPatchImplCopyWith<_$ChatThreadSystemPatchImpl>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:474:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:475:}
  packages\lib_core\lib\src\models\message.dart:2:// Message — Freezed model for chat messages in the Sunil-bhaiya Ka 
Kamra
  packages\lib_core\lib\src\models\message.dart:3:// thread at:
> packages\lib_core\lib\src\models\message.dart:4://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  packages\lib_core\lib\src\models\message.dart:5://
  packages\lib_core\lib\src\models\message.dart:6:// Schema per SAD v1.0.4 §5 Message entity. Messages are immutable 
once sent
  packages\lib_core\lib\src\models\message.dart:7:// (no update, no delete per SAD §6 security rule) — they are the 
historical
  packages\lib_core\lib\src\models\message.dart:8:// record of the shopkeeper↔customer conversation attached to a 
Project.
  packages\lib_core\lib\src\models\message.dart:79:/// Immutable after create per SAD §6 rules. The `readByUids` array 
is the
  packages\lib_core\lib\src\models\message.dart:80:/// ONE field that can be updated after write, and only by the 
system (not
> packages\lib_core\lib\src\models\message.dart:81:/// directly by client code) via a dedicated ChatThreadSystemPatch 
flow —
  packages\lib_core\lib\src\models\message.dart:82:/// Sprint 4 P2.7 will ship the read-tracking mechanism.
  packages\lib_core\lib\src\models\message.dart:83:///
  packages\lib_core\lib\src\models\message.dart:84:/// Field notes:
  packages\lib_core\lib\src\models\message.dart:85:/// - `textBody` is set for `text` and `system` messages, null 
otherwise
  packages\lib_core\lib\src\models\project.dart:46:///
  packages\lib_core\lib\src\models\project.dart:47:/// Field partition (SAD §9 v1.0.4):
> packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
  packages\lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, 
`amountReceivedByShop`,
  packages\lib_core\lib\src\models\project.dart:50:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  packages\lib_core\lib\src\models\project.dart:51:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
  packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
> packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
> packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:56:///
  packages\lib_core\lib\src\models\project.dart:57:/// Enforcement is at compile-time via the three sealed-union patch 
classes
  packages\lib_core\lib\src\models\project.dart:58:/// in `project_patch.dart`. Repository methods accept ONLY typed 
patches,
  packages\lib_core\lib\src\models\project.dart:74:
  packages\lib_core\lib\src\models\project.dart:75:    /// Customer-owned. Reset to 0 on open by the customer.
> packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.dart:77:
  packages\lib_core\lib\src\models\project.dart:78:    // ---- Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.dart:79:
  packages\lib_core\lib\src\models\project.dart:80:    /// Operator-owned. State machine transitions are gated by 
security rules
  packages\lib_core\lib\src\models\project.dart:117:
  packages\lib_core\lib\src\models\project.dart:118:    /// Operator-owned. Reset to 0 on open by any operator.
> packages\lib_core\lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.dart:120:
  packages\lib_core\lib\src\models\project.dart:121:    // ---- System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.dart:122:
  packages\lib_core\lib\src\models\project.dart:123:    /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.dart:124:    /// Project list rendering without an extra read.
> packages\lib_core\lib\src\models\project.dart:125:    String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.dart:126:
  packages\lib_core\lib\src\models\project.dart:127:    /// System-owned. Monotonically advances via transactional get 
+ set in
  packages\lib_core\lib\src\models\project.dart:128:    /// the new-message Cloud Function (SAD §9 invariant #3).
  packages\lib_core\lib\src\models\project.dart:129:    DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:32:
  packages\lib_core\lib\src\models\project.freezed.dart:33:  /// Customer-owned. Reset to 0 on open by the customer.
> packages\lib_core\lib\src\models\project.freezed.dart:34:  int get unreadCountForCustomer =>
  packages\lib_core\lib\src\models\project.freezed.dart:35:      throw _privateConstructorUsedError; // ---- 
Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:36:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:37:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:38:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:73:
  packages\lib_core\lib\src\models\project.freezed.dart:74:  /// Operator-owned. Reset to 0 on open by any operator.
> packages\lib_core\lib\src\models\project.freezed.dart:75:  int get unreadCountForShopkeeper =>
  packages\lib_core\lib\src\models\project.freezed.dart:76:      throw _privateConstructorUsedError; // ---- 
System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:77:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:78:  /// Project list rendering without an extra read.
> packages\lib_core\lib\src\models\project.freezed.dart:79:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project.freezed.dart:80:
  packages\lib_core\lib\src\models\project.freezed.dart:81:  /// System-owned. Monotonically advances via 
transactional get + set in
  packages\lib_core\lib\src\models\project.freezed.dart:82:  /// the new-message Cloud Function (SAD §9 invariant #3).
  packages\lib_core\lib\src\models\project.freezed.dart:83:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project.freezed.dart:108:      String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:109:      String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:110:      int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:111:      ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:112:      int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:113:      int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:114:      List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:123:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:125:      int unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\project.freezed.dart:126:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:127:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:128:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:129:      DateTime createdAt});
  packages\lib_core\lib\src\models\project.freezed.dart:130:}
  packages\lib_core\lib\src\models\project.freezed.dart:150:    Object? customerUid = null,
  packages\lib_core\lib\src\models\project.freezed.dart:151:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:152:    Object? unreadCountForCustomer = null,
  packages\lib_core\lib\src\models\project.freezed.dart:153:    Object? state = null,
  packages\lib_core\lib\src\models\project.freezed.dart:154:    Object? totalAmount = null,
  packages\lib_core\lib\src\models\project.freezed.dart:155:    Object? amountReceivedByShop = null,
  packages\lib_core\lib\src\models\project.freezed.dart:156:    Object? lineItems = null,
  packages\lib_core\lib\src\models\project.freezed.dart:165:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:167:    Object? unreadCountForShopkeeper = null,
> packages\lib_core\lib\src\models\project.freezed.dart:168:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:169:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:170:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:171:    Object? createdAt = null,
  packages\lib_core\lib\src\models\project.freezed.dart:172:  }) {
  packages\lib_core\lib\src\models\project.freezed.dart:192:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:193:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:194:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:195:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:196:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:197:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:198:      state: null == state
  packages\lib_core\lib\src\models\project.freezed.dart:199:          ? _value.state
  packages\lib_core\lib\src\models\project.freezed.dart:200:          : state // ignore: cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:253:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:254:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:255:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:256:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:257:              as int,
> packages\lib_core\lib\src\models\project.freezed.dart:258:      lastMessagePreview: freezed == lastMessagePreview
> packages\lib_core\lib\src\models\project.freezed.dart:259:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\project.freezed.dart:260:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:261:              as String?,
  packages\lib_core\lib\src\models\project.freezed.dart:262:      lastMessageAt: freezed == lastMessageAt
  packages\lib_core\lib\src\models\project.freezed.dart:263:          ? _value.lastMessageAt
  packages\lib_core\lib\src\models\project.freezed.dart:264:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:289:      String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:290:      String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:291:      int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:292:      ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:293:      int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:294:      int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:295:      List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:304:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:306:      int unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\project.freezed.dart:307:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:308:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:309:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:310:      DateTime createdAt});
  packages\lib_core\lib\src\models\project.freezed.dart:311:}
  packages\lib_core\lib\src\models\project.freezed.dart:329:    Object? customerUid = null,
  packages\lib_core\lib\src\models\project.freezed.dart:330:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:331:    Object? unreadCountForCustomer = null,
  packages\lib_core\lib\src\models\project.freezed.dart:332:    Object? state = null,
  packages\lib_core\lib\src\models\project.freezed.dart:333:    Object? totalAmount = null,
  packages\lib_core\lib\src\models\project.freezed.dart:334:    Object? amountReceivedByShop = null,
  packages\lib_core\lib\src\models\project.freezed.dart:335:    Object? lineItems = null,
  packages\lib_core\lib\src\models\project.freezed.dart:344:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:346:    Object? unreadCountForShopkeeper = null,
> packages\lib_core\lib\src\models\project.freezed.dart:347:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:348:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:349:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:350:    Object? createdAt = null,
  packages\lib_core\lib\src\models\project.freezed.dart:351:  }) {
  packages\lib_core\lib\src\models\project.freezed.dart:371:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:372:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:373:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:374:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:375:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:376:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:377:      state: null == state
  packages\lib_core\lib\src\models\project.freezed.dart:378:          ? _value.state
  packages\lib_core\lib\src\models\project.freezed.dart:379:          : state // ignore: cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:432:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:433:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:434:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:435:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:436:              as int,
> packages\lib_core\lib\src\models\project.freezed.dart:437:      lastMessagePreview: freezed == lastMessagePreview
> packages\lib_core\lib\src\models\project.freezed.dart:438:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\project.freezed.dart:439:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:440:              as String?,
  packages\lib_core\lib\src\models\project.freezed.dart:441:      lastMessageAt: freezed == lastMessageAt
  packages\lib_core\lib\src\models\project.freezed.dart:442:          ? _value.lastMessageAt
  packages\lib_core\lib\src\models\project.freezed.dart:443:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:464:      required this.customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:465:      this.occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:466:      this.unreadCountForCustomer = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:467:      this.state = ProjectState.draft,
  packages\lib_core\lib\src\models\project.freezed.dart:468:      this.totalAmount = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:469:      this.amountReceivedByShop = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:470:      final List<LineItem> lineItems = const <LineItem>[],
  packages\lib_core\lib\src\models\project.freezed.dart:479:      this.paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:481:      this.unreadCountForShopkeeper = 0,
> packages\lib_core\lib\src\models\project.freezed.dart:482:      this.lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:483:      this.lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:484:      this.updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:485:      required this.createdAt})
  packages\lib_core\lib\src\models\project.freezed.dart:486:      : _lineItems = lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:508:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:509:  @JsonKey()
> packages\lib_core\lib\src\models\project.freezed.dart:510:  final int unreadCountForCustomer;
  packages\lib_core\lib\src\models\project.freezed.dart:511:// ---- Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:512:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:513:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:514:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:576:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:577:  @JsonKey()
> packages\lib_core\lib\src\models\project.freezed.dart:578:  final int unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project.freezed.dart:579:// ---- System-owned fields (Cloud Function writes only) 
----
  packages\lib_core\lib\src\models\project.freezed.dart:580:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:581:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:582:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:583:  final String? lastMessagePreview;
  packages\lib_core\lib\src\models\project.freezed.dart:584:
  packages\lib_core\lib\src\models\project.freezed.dart:585:  /// System-owned. Monotonically advances via 
transactional get + set in
  packages\lib_core\lib\src\models\project.freezed.dart:586:  /// the new-message Cloud Function (SAD §9 invariant #3).
  packages\lib_core\lib\src\models\project.freezed.dart:587:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:597:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:598:  String toString() {
> packages\lib_core\lib\src\models\project.freezed.dart:599:    return 'Project(projectId: $projectId, shopId: 
$shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: 
$unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, 
lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, 
customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: 
$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
$unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: 
$updatedAt, createdAt: $createdAt)';
  packages\lib_core\lib\src\models\project.freezed.dart:600:  }
  packages\lib_core\lib\src\models\project.freezed.dart:601:
  packages\lib_core\lib\src\models\project.freezed.dart:602:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:603:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project.freezed.dart:614:            (identical(other.occasion, occasion) ||
  packages\lib_core\lib\src\models\project.freezed.dart:615:                other.occasion == occasion) &&
> packages\lib_core\lib\src\models\project.freezed.dart:616:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\project.freezed.dart:617:                other.unreadCountForCustomer == 
unreadCountForCustomer) &&
  packages\lib_core\lib\src\models\project.freezed.dart:618:            (identical(other.state, state) || other.state 
== state) &&
  packages\lib_core\lib\src\models\project.freezed.dart:619:            (identical(other.totalAmount, totalAmount) ||
  packages\lib_core\lib\src\models\project.freezed.dart:620:                other.totalAmount == totalAmount) &&
  packages\lib_core\lib\src\models\project.freezed.dart:621:            (identical(other.amountReceivedByShop, 
amountReceivedByShop) ||
  packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project.freezed.dart:644:            (identical(
> packages\lib_core\lib\src\models\project.freezed.dart:645:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\project.freezed.dart:646:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper) &&
> packages\lib_core\lib\src\models\project.freezed.dart:647:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
> packages\lib_core\lib\src\models\project.freezed.dart:648:                other.lastMessagePreview == 
lastMessagePreview) &&
  packages\lib_core\lib\src\models\project.freezed.dart:649:            (identical(other.lastMessageAt, lastMessageAt) 
||
  packages\lib_core\lib\src\models\project.freezed.dart:650:                other.lastMessageAt == lastMessageAt) &&
  packages\lib_core\lib\src\models\project.freezed.dart:651:            (identical(other.updatedAt, updatedAt) ||
  packages\lib_core\lib\src\models\project.freezed.dart:652:                other.updatedAt == updatedAt) &&
  packages\lib_core\lib\src\models\project.freezed.dart:664:        customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:665:        occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:666:        unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:667:        state,
  packages\lib_core\lib\src\models\project.freezed.dart:668:        totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:669:        amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:670:        const DeepCollectionEquality().hash(_lineItems),
  packages\lib_core\lib\src\models\project.freezed.dart:679:        paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:681:        unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\project.freezed.dart:682:        lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:683:        lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:684:        updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:685:        createdAt
  packages\lib_core\lib\src\models\project.freezed.dart:686:      ]);
  packages\lib_core\lib\src\models\project.freezed.dart:709:      required final String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:710:      final String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:711:      final int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:712:      final ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:713:      final int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:714:      final int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:715:      final List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:724:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:726:      final int unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\project.freezed.dart:727:      final String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:728:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:729:      final DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:730:      required final DateTime createdAt}) = _$ProjectImpl;
  packages\lib_core\lib\src\models\project.freezed.dart:731:  const _Project._() : super._();
  packages\lib_core\lib\src\models\project.freezed.dart:749:  /// Customer-owned. Reset to 0 on open by the customer.
  packages\lib_core\lib\src\models\project.freezed.dart:750:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:751:  int get unreadCountForCustomer; // ---- Operator-owned 
fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:752:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:753:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:754:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:755:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:804:  /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.freezed.dart:805:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:806:  int get unreadCountForShopkeeper; // ---- System-owned 
fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:807:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:808:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:809:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:810:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\project.freezed.dart:811:
  packages\lib_core\lib\src\models\project.freezed.dart:812:  /// System-owned. Monotonically advances via 
transactional get + set in
  packages\lib_core\lib\src\models\project.freezed.dart:813:  /// the new-message Cloud Function (SAD §9 invariant #3).
  packages\lib_core\lib\src\models\project.freezed.dart:814:  @override
  packages\lib_core\lib\src\models\project.g.dart:14:      customerUid: json['customerUid'] as String,
  packages\lib_core\lib\src\models\project.g.dart:15:      occasion: json['occasion'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:16:      unreadCountForCustomer:
> packages\lib_core\lib\src\models\project.g.dart:17:          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\models\project.g.dart:18:      state: $enumDecodeNullable(_$ProjectStateEnumMap, 
json['state']) ??
  packages\lib_core\lib\src\models\project.g.dart:19:          ProjectState.draft,
  packages\lib_core\lib\src\models\project.g.dart:20:      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\models\project.g.dart:21:      amountReceivedByShop:
  packages\lib_core\lib\src\models\project.g.dart:43:      paymentMethod: json['paymentMethod'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:45:      unreadCountForShopkeeper:
> packages\lib_core\lib\src\models\project.g.dart:46:          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 
0,
> packages\lib_core\lib\src\models\project.g.dart:47:      lastMessagePreview: json['lastMessagePreview'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:48:      lastMessageAt: json['lastMessageAt'] == null
  packages\lib_core\lib\src\models\project.g.dart:49:          ? null
  packages\lib_core\lib\src\models\project.g.dart:50:          : DateTime.parse(json['lastMessageAt'] as String),
  packages\lib_core\lib\src\models\project.g.dart:51:      updatedAt: json['updatedAt'] == null
  packages\lib_core\lib\src\models\project.g.dart:62:      'customerUid': instance.customerUid,
  packages\lib_core\lib\src\models\project.g.dart:63:      'occasion': instance.occasion,
> packages\lib_core\lib\src\models\project.g.dart:64:      'unreadCountForCustomer': instance.unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.g.dart:65:      'state': _$ProjectStateEnumMap[instance.state]!,
  packages\lib_core\lib\src\models\project.g.dart:66:      'totalAmount': instance.totalAmount,
  packages\lib_core\lib\src\models\project.g.dart:67:      'amountReceivedByShop': instance.amountReceivedByShop,
  packages\lib_core\lib\src\models\project.g.dart:68:      'lineItems': instance.lineItems.map((e) => 
e.toJson()).toList(),
  packages\lib_core\lib\src\models\project.g.dart:77:      'paymentMethod': instance.paymentMethod,
  packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
> packages\lib_core\lib\src\models\project.g.dart:79:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\project.g.dart:80:      'lastMessagePreview': instance.lastMessagePreview,
  packages\lib_core\lib\src\models\project.g.dart:81:      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:82:      'updatedAt': instance.updatedAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:83:      'createdAt': instance.createdAt.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:84:    };
  packages\lib_core\lib\src\models\project_patch.dart:20:// 
`test/fails_to_compile/customer_app_constructs_operator_patch.dart`.
  packages\lib_core\lib\src\models\project_patch.dart:21://
> packages\lib_core\lib\src\models\project_patch.dart:22:// The `ChatThread` and `UdhaarLedger` patches in 
`chat_thread_patch.dart` and
  packages\lib_core\lib\src\models\project_patch.dart:23:// `udhaar_ledger_patch.dart` follow the identical pattern.
  packages\lib_core\lib\src\models\project_patch.dart:24:// 
=============================================================================
  packages\lib_core\lib\src\models\project_patch.dart:25:
  packages\lib_core\lib\src\models\project_patch.dart:26:import 'package:freezed_annotation/freezed_annotation.dart';
  packages\lib_core\lib\src\models\project_patch.dart:38:///
  packages\lib_core\lib\src\models\project_patch.dart:39:/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` 
(at creation only),
> packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are 
immutable-against-replay
> packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and 
`unreadCountForCustomer` is monotonic.
  packages\lib_core\lib\src\models\project_patch.dart:42:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:43:class ProjectCustomerPatch with _$ProjectCustomerPatch {
  packages\lib_core\lib\src\models\project_patch.dart:44:  const factory ProjectCustomerPatch({
  packages\lib_core\lib\src\models\project_patch.dart:45:    /// Write-once at Project creation. Attempting to change 
after the Project
  packages\lib_core\lib\src\models\project_patch.dart:50:    /// from customer side (the incrementing happens via 
new-message Cloud
  packages\lib_core\lib\src\models\project_patch.dart:51:    /// Function writing to the operator's unread field, not 
the customer's).
> packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
  packages\lib_core\lib\src\models\project_patch.dart:53:  }) = _ProjectCustomerPatch;
  packages\lib_core\lib\src\models\project_patch.dart:54:
  packages\lib_core\lib\src\models\project_patch.dart:55:  const ProjectCustomerPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:56:
  packages\lib_core\lib\src\models\project_patch.dart:59:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:60:    if (occasion != null) out['occasion'] = occasion;
> packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
> packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.dart:63:    }
  packages\lib_core\lib\src\models\project_patch.dart:64:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:65:  }
  packages\lib_core\lib\src\models\project_patch.dart:66:}
  packages\lib_core\lib\src\models\project_patch.dart:233:    String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project_patch.dart:236:  }) = _ProjectOperatorPatch;
  packages\lib_core\lib\src\models\project_patch.dart:237:
  packages\lib_core\lib\src\models\project_patch.dart:238:  const ProjectOperatorPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:239:
  packages\lib_core\lib\src\models\project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = 
paymentMethod;
  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
udhaarLedgerId;
> packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
> packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.dart:264:    }
  packages\lib_core\lib\src\models\project_patch.dart:265:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:266:  }
  packages\lib_core\lib\src\models\project_patch.dart:267:}
  packages\lib_core\lib\src\models\project_patch.dart:376:class ProjectSystemPatch with _$ProjectSystemPatch {
  packages\lib_core\lib\src\models\project_patch.dart:377:  const factory ProjectSystemPatch({
> packages\lib_core\lib\src\models\project_patch.dart:378:    String? lastMessagePreview,
  packages\lib_core\lib\src\models\project_patch.dart:379:    DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project_patch.dart:380:    DateTime? updatedAt,
  packages\lib_core\lib\src\models\project_patch.dart:381:  }) = _ProjectSystemPatch;
  packages\lib_core\lib\src\models\project_patch.dart:382:
  packages\lib_core\lib\src\models\project_patch.dart:385:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:386:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\project_patch.dart:387:    if (lastMessagePreview != null) {
> packages\lib_core\lib\src\models\project_patch.dart:388:      out['lastMessagePreview'] = lastMessagePreview;
  packages\lib_core\lib\src\models\project_patch.dart:389:    }
  packages\lib_core\lib\src\models\project_patch.dart:390:    if (lastMessageAt != null) out['lastMessageAt'] = 
lastMessageAt;
  packages\lib_core\lib\src\models\project_patch.dart:391:    if (updatedAt != null) out['updatedAt'] = updatedAt;
  packages\lib_core\lib\src\models\project_patch.dart:392:    return out;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:24:  /// from customer side (the incrementing happens 
via new-message Cloud
  packages\lib_core\lib\src\models\project_patch.freezed.dart:25:  /// Function writing to the operator's unread 
field, not the customer's).
> packages\lib_core\lib\src\models\project_patch.freezed.dart:26:  int? get unreadCountForCustomer => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:27:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:28:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:29:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:30:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:39:      _$ProjectCustomerPatchCopyWithImpl<$Res, 
ProjectCustomerPatch>;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:40:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:41:  $Res call({String? occasion, int? 
unreadCountForCustomer});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:42:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:43:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:44:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:45:class _$ProjectCustomerPatchCopyWithImpl<$Res,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:59:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:60:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:61:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:62:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:63:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:64:      occasion: freezed == occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:65:          ? _value.occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:66:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:67:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:68:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:69:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:70:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:71:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:72:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:73:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:74:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:82:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:83:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:84:  $Res call({String? occasion, int? 
unreadCountForCustomer});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:85:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:86:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:87:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:88:class __$$ProjectCustomerPatchImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:99:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:100:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:101:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:102:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:103:    return _then(_$ProjectCustomerPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:104:      occasion: freezed == occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:105:          ? _value.occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:106:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:107:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:108:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:109:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:110:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:111:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:112:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:113:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:114:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:117:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:118:class _$ProjectCustomerPatchImpl extends 
_ProjectCustomerPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:119:  const _$ProjectCustomerPatchImpl({this.occasion, 
this.unreadCountForCustomer})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:120:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:121:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:122:  /// Write-once at Project creation. Attempting to 
change after the Project
  packages\lib_core\lib\src\models\project_patch.freezed.dart:123:  /// is no longer in `draft` state is rejected by 
the security rule.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:129:  /// Function writing to the operator's unread 
field, not the customer's).
  packages\lib_core\lib\src\models\project_patch.freezed.dart:130:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:131:  final int? unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:132:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:133:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:134:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:135:    return 'ProjectCustomerPatch(occasion: 
$occasion, unreadCountForCustomer: $unreadCountForCustomer)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:136:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:137:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:138:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:139:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:143:            (identical(other.occasion, occasion) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:144:                other.occasion == occasion) &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:145:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:146:                other.unreadCountForCustomer == 
unreadCountForCustomer));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:147:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:148:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:149:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:150:  int get hashCode =>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:151:      Object.hash(runtimeType, occasion, 
unreadCountForCustomer);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:152:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:153:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:154:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:155:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:165:  const factory _ProjectCustomerPatch(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:166:      {final String? occasion,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:167:      final int? unreadCountForCustomer}) = 
_$ProjectCustomerPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:168:  const _ProjectCustomerPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:169:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:170:  /// Write-once at Project creation. Attempting to 
change after the Project
  packages\lib_core\lib\src\models\project_patch.freezed.dart:171:  /// is no longer in `draft` state is rejected by 
the security rule.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:177:  /// Function writing to the operator's unread 
field, not the customer's).
  packages\lib_core\lib\src\models\project_patch.freezed.dart:178:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:179:  int? get unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:180:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:181:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:182:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:183:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:804:  String? get paymentMethod => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:806:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:807:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:808:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:809:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:810:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:834:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:836:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:837:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:838:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:839:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:840:class _$ProjectOperatorPatchCopyWithImpl<$Res,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:867:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:869:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:870:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:871:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:872:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:873:          ? _value.state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:927:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:928:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:929:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:930:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:931:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:932:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:933:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:934:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:957:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:959:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:960:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:961:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:962:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:963:class __$$ProjectOperatorPatchImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:987:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:988:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:989:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:990:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:991:    return _then(_$ProjectOperatorPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:992:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:993:          ? _value.state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1046:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1047:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1048:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1049:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1050:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1051:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1052:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1053:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1054:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1072:      this.paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1073:      this.udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1074:      this.unreadCountForShopkeeper})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1075:      : _lineItems = lineItems,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1076:        super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1077:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1078:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1116:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1117:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1118:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1119:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1120:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1121:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:    return 'ProjectOperatorPatch(state: $state, 
totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: 
$committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: 
$customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, 
paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1123:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1124:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1125:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1126:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1155:                other.udhaarLedgerId == 
udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1156:            (identical(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1157:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1158:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1159:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1160:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1161:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1162:  int get hashCode => Object.hash(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1176:      paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1177:      udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1178:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1179:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1180:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1181:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1182:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1205:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1206:      final String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1207:      final int? unreadCountForShopkeeper}) = 
_$ProjectOperatorPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1208:  const _ProjectOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1209:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1210:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1211:  ProjectState? get state;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1240:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1241:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1242:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1243:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1244:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1245:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1246:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1627:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1628:mixin _$ProjectSystemPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1629:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1630:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1631:  DateTime? get updatedAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1632:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1633:  /// Create a copy of ProjectSystemPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1645:  @useResult
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1646:  $Res call(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1647:      {String? lastMessagePreview,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1648:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1649:      DateTime? updatedAt});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1650:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1651:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1665:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1666:  $Res call({
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1667:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1668:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1669:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1670:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1671:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1672:      lastMessagePreview: freezed == 
lastMessagePreview
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1673:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1674:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1675:              as String?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1676:      lastMessageAt: freezed == lastMessageAt
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1677:          ? _value.lastMessageAt
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1678:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1695:  @useResult
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1696:  $Res call(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1697:      {String? lastMessagePreview,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1698:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1699:      DateTime? updatedAt});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1700:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1701:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1713:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1714:  $Res call({
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1715:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1716:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1717:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1718:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1719:    return _then(_$ProjectSystemPatchImpl(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1720:      lastMessagePreview: freezed == 
lastMessagePreview
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1721:          ? _value.lastMessagePreview
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1722:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1723:              as String?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1724:      lastMessageAt: freezed == lastMessageAt
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1725:          ? _value.lastMessageAt
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1726:          : lastMessageAt // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1738:class _$ProjectSystemPatchImpl extends 
_ProjectSystemPatch {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1739:  const _$ProjectSystemPatchImpl(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1740:      {this.lastMessagePreview, this.lastMessageAt, 
this.updatedAt})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1741:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1742:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1743:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1744:  final String? lastMessagePreview;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1745:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1746:  final DateTime? lastMessageAt;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1747:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1748:  final DateTime? updatedAt;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1750:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1751:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1752:    return 'ProjectSystemPatch(lastMessagePreview: 
$lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1753:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1754:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1755:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1756:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1758:        (other.runtimeType == runtimeType &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1759:            other is _$ProjectSystemPatchImpl &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1760:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1761:                other.lastMessagePreview == 
lastMessagePreview) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1762:            (identical(other.lastMessageAt, 
lastMessageAt) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1763:                other.lastMessageAt == 
lastMessageAt) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1764:            (identical(other.updatedAt, updatedAt) 
||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1765:                other.updatedAt == updatedAt));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1768:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1769:  int get hashCode =>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1770:      Object.hash(runtimeType, lastMessagePreview, 
lastMessageAt, updatedAt);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1771:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1772:  /// Create a copy of ProjectSystemPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1773:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1774:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1782:abstract class _ProjectSystemPatch extends 
ProjectSystemPatch {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1783:  const factory _ProjectSystemPatch(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1784:      {final String? lastMessagePreview,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1785:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1786:      final DateTime? updatedAt}) = 
_$ProjectSystemPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1787:  const _ProjectSystemPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1788:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1789:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1790:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1791:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1792:  DateTime? get lastMessageAt;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1793:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1794:  DateTime? get updatedAt;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:1:// 
=============================================================================
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:2:// ChatThreadRepo — same partition discipline as 
ProjectRepo.
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:3://
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:4:// Per PRD Standing Rule 11: participant (customer) / 
operator / system.
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:5:// See `project_repo.dart` for the design rationale.
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:6:// 
=============================================================================
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:13:import '../shop_id_provider.dart';
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:14:
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:15:class ChatThreadRepo {
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:16:  ChatThreadRepo({
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:17:    required FirebaseFirestore firestore,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:18:    required ShopIdProvider shopIdProvider,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:19:  })  : _firestore = firestore,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:20:        _shopIdProvider = shopIdProvider;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:22:  final FirebaseFirestore _firestore;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:23:  final ShopIdProvider _shopIdProvider;
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:24:  static final Logger _log = 
Logger('ChatThreadRepo');
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:25:
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:26:  CollectionReference<Map<String, dynamic>> 
_collection() => _firestore
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:27:      .collection('shops')
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:28:      .doc(_shopIdProvider.shopId)
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:29:      .collection('chatThreads');
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:30:
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:31:  Future<ChatThread?> getById(String threadId) async 
{
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:32:    final snap = await 
_collection().doc(threadId).get();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:33:    if (!snap.exists) return null;
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:34:    return ChatThread.fromJson(<String, dynamic>{
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:35:      ...snap.data()!,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:36:      'threadId': threadId,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:37:    });
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:38:  }
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:39:
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:40:  Stream<ChatThread?> watchById(String threadId) =>
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:41:      
_collection().doc(threadId).snapshots().map((snap) {
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:42:        if (!snap.exists) return null;
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:43:        return ChatThread.fromJson(<String, dynamic>{
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:44:          ...snap.data()!,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:45:          'threadId': threadId,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:46:        });
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:47:      });
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:49:  Future<void> applyParticipantPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:50:    String threadId,
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:51:    ChatThreadParticipantPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:52:  ) async {
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:53:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:54:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:55:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:60:    String threadId,
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:61:    ChatThreadOperatorPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:62:  ) async {
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:63:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:64:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:65:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:69:  Future<void> applySystemPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:70:    String threadId,
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:71:    ChatThreadSystemPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:72:  ) async {
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:73:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:74:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:75:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:566:      'lineItemsCount': items.length,
  packages\lib_core\lib\src\repositories\project_repo.dart:567:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> packages\lib_core\lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
> packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:570:      'createdAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:571:      'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:572:    };
  packages\lib_core\lib\src\repositories\project_repo.dart:573:    await 
_projectsCollection().doc(projectId).set(data);
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:47:  /// to [destUid]. For Sprint 2 this is a 
no-op stub implementation; for
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:48:  /// Sprint 5+ this issues an HTTPS callable 
to `joinDecisionCircle` which
> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:49:  /// atomically rewrites Decision Circle 
memberships, ChatThread
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:50:  /// participants, and Project drafts.
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:51:  ///
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:52:  /// Throws if the call fails. The coordinator 
does NOT swallow failures —
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:53:  /// a partial migration leaves the user in a 
worse state than the
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:81:/// C-6: Real HTTPS Callable implementation 
that calls the `joinDecisionCircle`
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:82:/// Cloud Function (SAD §7 Fn 6) to atomically 
migrate Decision Circle
> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:83:/// memberships, ChatThread participants, and 
Project drafts from sourceUid
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:84:/// to destUid.
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:85:class HttpsCallableStateMigrationCaller 
implements StateMigrationCaller {
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:86:  HttpsCallableStateMigrationCaller({
  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:87:    required String shopId,
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:102:            .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:103:            .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:104:            .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:105:            .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:106:            .collection('messages')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:107:            .get();
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:108:
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:131:                .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:132:                .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:133:                .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:134:                .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:135:                .collection('messages')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:136:                .get())
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:137:            .docs
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:188:            .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:189:            .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:190:            .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:191:            .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:192:            .collection('messages')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:193:            .get();
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:194:        expect(messages.docs, isEmpty);
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:233:                .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:234:                .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:235:                .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:236:                .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:237:                .collection('messages')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:238:                .get())
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:239:            .docs
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:309:                .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:310:                .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:311:                .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:312:                .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:313:                .collection('messages')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:314:                .get())
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:315:            .docs;
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:351:            .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:352:            .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:353:            .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:354:            .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:355:            .collection('messages');
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:356:
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:357:        await col.doc('m1').set(<String, 
dynamic>{
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:415:            .collection('shops')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:416:            .doc(shopId)
> packages\lib_core\test\adapters\comms_channel_firestore_test.dart:417:            .collection('chatThreads')
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:418:            .doc(projectId)
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:419:            .collection('messages');
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:420:
  packages\lib_core\test\adapters\comms_channel_firestore_test.dart:421:        await col.doc('m1').set(<String, 
dynamic>{
  packages\lib_core\test\components\chat_bubble_test.dart:364:      expect(hi.chatSenderBhaiya, 'सुनील भैया');
  packages\lib_core\test\components\chat_bubble_test.dart:365:      expect(
> packages\lib_core\test\components\chat_bubble_test.dart:366:        hi.chatThreadTitleWithOrder('A3F'),
  packages\lib_core\test\components\chat_bubble_test.dart:367:        'सुनील भैया का कमरा — आपका ऑर्डर #A3F',
  packages\lib_core\test\components\chat_bubble_test.dart:368:      );
  packages\lib_core\test\components\chat_bubble_test.dart:369:      expect(hi.chatSendButton, 'भेजिए');
  packages\lib_core\test\components\chat_bubble_test.dart:370:      expect(hi.chatMessagePending, 'भेज रहे हैं...');
  packages\lib_core\test\components\chat_bubble_test.dart:378:      expect(en.chatSenderBhaiya, 'Sunil-bhaiya');
  packages\lib_core\test\components\chat_bubble_test.dart:379:      expect(
> packages\lib_core\test\components\chat_bubble_test.dart:380:        en.chatThreadTitleWithOrder('A3F'),
  packages\lib_core\test\components\chat_bubble_test.dart:381:        "Sunil-bhaiya's room — your order #A3F",
  packages\lib_core\test\components\chat_bubble_test.dart:382:      );
  packages\lib_core\test\components\chat_bubble_test.dart:383:      expect(en.chatSendButton, 'Send');
  packages\lib_core\test\components\chat_bubble_test.dart:384:      expect(en.chatMessagePending, 'Sending...');
  packages\lib_core\test\components\chat_bubble_test.dart:430:        hi.chatSenderYou,
  packages\lib_core\test\components\chat_bubble_test.dart:431:        hi.chatSenderBhaiya,
> packages\lib_core\test\components\chat_bubble_test.dart:432:        hi.chatThreadTitleWithOrder('X'),
  packages\lib_core\test\components\chat_bubble_test.dart:433:        hi.chatSendButton,
  packages\lib_core\test\components\chat_bubble_test.dart:434:        hi.chatMessagePending,
  packages\lib_core\test\components\chat_bubble_test.dart:435:      ];
  packages\lib_core\test\components\chat_bubble_test.dart:436:      final enStrings = [
  packages\lib_core\test\components\chat_bubble_test.dart:439:        en.chatSenderYou,
  packages\lib_core\test\components\chat_bubble_test.dart:440:        en.chatSenderBhaiya,
> packages\lib_core\test\components\chat_bubble_test.dart:441:        en.chatThreadTitleWithOrder('X'),
  packages\lib_core\test\components\chat_bubble_test.dart:442:        en.chatSendButton,
  packages\lib_core\test\components\chat_bubble_test.dart:443:        en.chatMessagePending,
  packages\lib_core\test\components\chat_bubble_test.dart:444:      ];
  packages\lib_core\test\components\chat_bubble_test.dart:445:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:1:// 
=============================================================================
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:2:// Negative 
compilation test — PRD I6.12 AC #5(a) extended to ChatThread.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:3://
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:4:// Phase 1.9 code 
review cleanup (my pre-review finding): the original
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:5:// 
`customer_app_constructs_operator_patch.dart` only covered Project. The
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:6:// PRD I6.12 AC #4 
extended Standing Rule 11 to ChatThread and UdhaarLedger,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:7:// but this 
partition discipline was never enforced by a matching negative
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:8:// compilation 
test. This file closes the gap for ChatThread.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:9://
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:10:// See the 
original Project variant (`customer_app_constructs_operator_patch.dart`)
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:11:// for the full 
documentation of the pattern — this file mirrors it.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:12:// 
=============================================================================
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:19:// System patches 
should NOT be in scope.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:20:import 
'package:lib_core/src/models/chat_thread_patch.dart'
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:21:    show 
ChatThreadParticipantPatch;
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:22:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:23:void 
expectThisFileFailsToCompile() {
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:24:  // Compiles 
cleanly — customer can construct its own participant patch.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:25:  const 
okParticipantPatch =
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26:      
ChatThreadParticipantPatch(unreadCountForCustomer: 0);
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:27:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:28:  // The 
following lines are DELIBERATELY broken to trigger compile errors.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:29:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:30:  // ---- 
Uncomment to verify the enforcement works:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:31:  //
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:32:  // const 
illegalOperatorPatch = ChatThreadOperatorPatch(
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33:  //   
unreadCountForShopkeeper: 5,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:34:  //   
participantUids: <String>['uid_a', 'uid_b'],
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:35:  // );
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:36:  //
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:37:  // const 
illegalSystemPatch = ChatThreadSystemPatch(
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:38:  //   
lastMessagePreview: 'oops',
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:39:  // );
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:40:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:41:  // ---- End 
uncomment block
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:42:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:54:  // );
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:55:  //
> packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:56:  // const illegalSystemPatch 
= ProjectSystemPatch(lastMessagePreview: 'oops');
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:57:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:58:  // ---- End uncomment block
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:59:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:60:  // In normal CI runs these 
lines stay commented. The presence of the
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:2:// Negative compilation 
test — PRD I6.12 AC #5(a) extended to UdhaarLedger.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:3://
> packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:4:// Phase 1.9 code 
review cleanup: same rationale as the ChatThread variant.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:5:// UdhaarLedger is 
operator-write-only per ADR-010 — customers have read
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:6:// access only. There 
is no ParticipantPatch / CustomerPatch for this entity;
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:7:// the ONLY 
customer-accessible surface is via `UdhaarLedgerRepo.getById` /
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:8:// `watchByCustomer` 
reads. This negative compilation test proves that a
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:9:// customer_app code 
path cannot construct an `UdhaarLedgerOperatorPatch`.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:10://
> packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:11:// Unlike the Project 
and ChatThread variants, there is no "okCustomerPatch"
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:12:// baseline here — 
customers never have a write path to this collection.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:13:// 
=============================================================================
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:14:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:15:// ignore_for_file: 
unused_import, unused_local_variable
  packages\lib_core\test\locale\strings_test.dart:65:
  packages\lib_core\test\locale\strings_test.dart:66:    // ---- §4 Chat ----
> packages\lib_core\test\locale\strings_test.dart:67:    'chatThreadTitle': s.chatThreadTitle,
  packages\lib_core\test\locale\strings_test.dart:68:    'chatInputPlaceholder': s.chatInputPlaceholder,
  packages\lib_core\test\locale\strings_test.dart:69:
  packages\lib_core\test\locale\strings_test.dart:70:    // ---- §4b C3.1 + P2.4 + P2.5 Chat + Draft ----
> packages\lib_core\test\locale\strings_test.dart:71:    'chatThreadTitleWithOrder': 
s.chatThreadTitleWithOrder('abc123'),
  packages\lib_core\test\locale\strings_test.dart:72:    'myListTitle': s.myListTitle,
  packages\lib_core\test\locale\strings_test.dart:73:    'addedToList': s.addedToList,
  packages\lib_core\test\locale\strings_test.dart:74:    'chatSenderYou': s.chatSenderYou,
  packages\lib_core\test\locale\strings_test.dart:75:    'chatSenderBhaiya': s.chatSenderBhaiya,
  packages\lib_core\test\repositories\project_repo_test.dart:50:      'amountReceivedByShop': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:51:      'lineItems': lineItems,
> packages\lib_core\test\repositories\project_repo_test.dart:52:      'unreadCountForCustomer': 0,
> packages\lib_core\test\repositories\project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:54:      'createdAt': Timestamp.fromDate(DateTime(2026, 
4, 12)),
  packages\lib_core\test\repositories\project_repo_test.dart:55:    });
  packages\lib_core\test\repositories\project_repo_test.dart:56:    return ref.id;
  packages\lib_core\test\repositories\project_repo_test.dart:57:  }
  packages\lib_core\test\repositories\project_repo_test.dart:257:        'amountReceivedByShop': amountReceivedByShop,
  packages\lib_core\test\repositories\project_repo_test.dart:258:        'lineItems': <Map<String, dynamic>>[],
> packages\lib_core\test\repositories\project_repo_test.dart:259:        'unreadCountForCustomer': 0,
> packages\lib_core\test\repositories\project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:261:        'createdAt': 
Timestamp.fromDate(DateTime(2026, 4, 12)),
  packages\lib_core\test\repositories\project_repo_test.dart:262:      });
  packages\lib_core\test\repositories\project_repo_test.dart:263:      return ref.id;
  packages\lib_core\test\repositories\project_repo_test.dart:264:    }
  packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:318:      // Simulate "stuff the user owned 
while anonymous" — generic fake docs
  packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:319:      // keyed by sourceUid. Sprint 4 test 
addendum replaces these with real
> packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:320:      // DC + Project + ChatThread models.
  packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:321:      await 
firestore.collection('_test_user_owned_docs').add({
  packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:322:        'ownerUid': sourceUid,
  packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:323:        'type': 
'decision_circle_membership_stub',
  packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:324:      });
  packages\lib_core\test\cross_tenant_integrity_test.dart:77:      });
  packages\lib_core\test\cross_tenant_integrity_test.dart:78:
> packages\lib_core\test\cross_tenant_integrity_test.dart:79:      test('ChatThread has shopId', () {
> packages\lib_core\test\cross_tenant_integrity_test.dart:80:        final thread = ChatThread(
  packages\lib_core\test\cross_tenant_integrity_test.dart:81:          threadId: 't1',
  packages\lib_core\test\cross_tenant_integrity_test.dart:82:          shopId: 'sunil-trading-company',
  packages\lib_core\test\cross_tenant_integrity_test.dart:83:          projectId: 'p1',
  packages\lib_core\test\cross_tenant_integrity_test.dart:84:          customerUid: 'uid-1',
  packages\lib_core\test\cross_tenant_integrity_test.dart:197:        const patch = ProjectCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:198:          occasion: 'shaadi',
> packages\lib_core\test\cross_tenant_integrity_test.dart:199:          unreadCountForCustomer: 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:200:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:201:        final map = patch.toFirestoreMap();
> packages\lib_core\test\cross_tenant_integrity_test.dart:202:        expect(map.keys, containsAll(['occasion', 
'unreadCountForCustomer']));
  packages\lib_core\test\cross_tenant_integrity_test.dart:203:        // Must NOT emit operator or system fields.
  packages\lib_core\test\cross_tenant_integrity_test.dart:204:        expect(map.keys, isNot(contains('state')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:205:        expect(map.keys, isNot(contains('totalAmount')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:206:        expect(map.keys, 
isNot(contains('amountReceivedByShop')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:228:        final now = DateTime.now();
  packages\lib_core\test\cross_tenant_integrity_test.dart:229:        final patch = ProjectSystemPatch(
> packages\lib_core\test\cross_tenant_integrity_test.dart:230:          lastMessagePreview: 'hello',
  packages\lib_core\test\cross_tenant_integrity_test.dart:231:          lastMessageAt: now,
  packages\lib_core\test\cross_tenant_integrity_test.dart:232:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:233:        final map = patch.toFirestoreMap();
> packages\lib_core\test\cross_tenant_integrity_test.dart:234:        expect(map.keys, 
containsAll(['lastMessagePreview', 'lastMessageAt']));
  packages\lib_core\test\cross_tenant_integrity_test.dart:235:        expect(map.keys, isNot(contains('occasion')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:236:        expect(map.keys, isNot(contains('totalAmount')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:237:      });
  packages\lib_core\test\cross_tenant_integrity_test.dart:238:    });
  packages\lib_core\test\cross_tenant_integrity_test.dart:368:          const ProjectCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:369:            occasion: 'shaadi',
> packages\lib_core\test\cross_tenant_integrity_test.dart:370:            unreadCountForCustomer: 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:371:          ),
  packages\lib_core\test\cross_tenant_integrity_test.dart:372:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:373:
  packages\lib_core\test\cross_tenant_integrity_test.dart:374:        final snap = await fakeFirestore
  apps\customer_app\lib\features\chat\chat_controller.dart:3://
  apps\customer_app\lib\features\chat\chat_controller.dart:4:// Responsibilities:
> apps\customer_app\lib\features\chat\chat_controller.dart:5://   1. Ensure ChatThread document exists for the project 
(create if missing)
  apps\customer_app\lib\features\chat\chat_controller.dart:6://   2. Listen to real-time Firestore message stream 
(P2.4 AC #8)
  apps\customer_app\lib\features\chat\chat_controller.dart:7://   3. Send text messages with optimistic UI (P2.5 AC 
#2, #3)
  apps\customer_app\lib\features\chat\chat_controller.dart:8://   4. Paginate older messages — limit(20), infinite 
scroll (P2.4 AC #4)
  apps\customer_app\lib\features\chat\chat_controller.dart:9://
  apps\customer_app\lib\features\chat\chat_controller.dart:10:// Per Standing Rule 11:
> apps\customer_app\lib\features\chat\chat_controller.dart:11://   - ChatThread writes via ChatThreadParticipantPatch 
ONLY
  apps\customer_app\lib\features\chat\chat_controller.dart:12://   - Message documents are written directly (immutable 
after create per SAD §6)
  apps\customer_app\lib\features\chat\chat_controller.dart:13://
  apps\customer_app\lib\features\chat\chat_controller.dart:14:// Per P2.5 AC #4:
> apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + 
lastMessageAt + unreadCountForShopkeeper
  apps\customer_app\lib\features\chat\chat_controller.dart:16://   - These are system-owned fields — in v1 the Cloud 
Function handles them.
  apps\customer_app\lib\features\chat\chat_controller.dart:17://     The controller writes the Message only; the Cloud 
Function triggers
> apps\customer_app\lib\features\chat\chat_controller.dart:18://     on new messages to update the Project and 
ChatThread system fields.
  apps\customer_app\lib\features\chat\chat_controller.dart:19:// 
=============================================================================
  apps\customer_app\lib\features\chat\chat_controller.dart:20:
  apps\customer_app\lib\features\chat\chat_controller.dart:21:import 'dart:async';
  apps\customer_app\lib\features\chat\chat_controller.dart:22:
  apps\customer_app\lib\features\chat\chat_controller.dart:44:  final Set<String> pendingMessageIds;
  apps\customer_app\lib\features\chat\chat_controller.dart:45:
> apps\customer_app\lib\features\chat\chat_controller.dart:46:  /// The ChatThread document, or null if not yet 
created.
> apps\customer_app\lib\features\chat\chat_controller.dart:47:  final ChatThread? thread;
  apps\customer_app\lib\features\chat\chat_controller.dart:48:
  apps\customer_app\lib\features\chat\chat_controller.dart:49:  /// True while fetching older messages for pagination.
  apps\customer_app\lib\features\chat\chat_controller.dart:50:  final bool isLoadingOlder;
  apps\customer_app\lib\features\chat\chat_controller.dart:51:
  apps\customer_app\lib\features\chat\chat_controller.dart:56:    List<Message>? messages,
  apps\customer_app\lib\features\chat\chat_controller.dart:57:    Set<String>? pendingMessageIds,
> apps\customer_app\lib\features\chat\chat_controller.dart:58:    ChatThread? thread,
  apps\customer_app\lib\features\chat\chat_controller.dart:59:    bool? isLoadingOlder,
  apps\customer_app\lib\features\chat\chat_controller.dart:60:    bool? hasOlderMessages,
  apps\customer_app\lib\features\chat\chat_controller.dart:61:  }) {
  apps\customer_app\lib\features\chat\chat_controller.dart:62:    return ChatState(
  apps\customer_app\lib\features\chat\chat_controller.dart:104:    }
  apps\customer_app\lib\features\chat\chat_controller.dart:105:
> apps\customer_app\lib\features\chat\chat_controller.dart:106:    // Ensure ChatThread exists (create if missing).
  apps\customer_app\lib\features\chat\chat_controller.dart:107:    final threadRef = firestore
  apps\customer_app\lib\features\chat\chat_controller.dart:108:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:109:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:111:        .doc(_projectId);
  apps\customer_app\lib\features\chat\chat_controller.dart:112:
  apps\customer_app\lib\features\chat\chat_controller.dart:113:    final threadSnap = await threadRef.get();
> apps\customer_app\lib\features\chat\chat_controller.dart:114:    ChatThread? thread;
  apps\customer_app\lib\features\chat\chat_controller.dart:115:
  apps\customer_app\lib\features\chat\chat_controller.dart:116:    if (threadSnap.exists) {
> apps\customer_app\lib\features\chat\chat_controller.dart:117:      thread = ChatThread.fromJson(<String, dynamic>{
  apps\customer_app\lib\features\chat\chat_controller.dart:118:        ...threadSnap.data()!,
  apps\customer_app\lib\features\chat\chat_controller.dart:119:        'threadId': _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:120:      });
  apps\customer_app\lib\features\chat\chat_controller.dart:121:    } else {
  apps\customer_app\lib\features\chat\chat_controller.dart:129:        'participantUids': [user.uid],
  apps\customer_app\lib\features\chat\chat_controller.dart:130:        'createdAt': FieldValue.serverTimestamp(),
> apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\chat\chat_controller.dart:133:      };
  apps\customer_app\lib\features\chat\chat_controller.dart:134:      await threadRef.set(threadData);
> apps\customer_app\lib\features\chat\chat_controller.dart:135:      thread = ChatThread(
  apps\customer_app\lib\features\chat\chat_controller.dart:136:        threadId: _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:137:        shopId: shopId,
  apps\customer_app\lib\features\chat\chat_controller.dart:138:        projectId: _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:139:        customerUid: user.uid,
  apps\customer_app\lib\features\chat\chat_controller.dart:145:
  apps\customer_app\lib\features\chat\chat_controller.dart:146:    // Reset customer unread count on open.
> apps\customer_app\lib\features\chat\chat_controller.dart:147:    final chatThreadRepo = ChatThreadRepo(
  apps\customer_app\lib\features\chat\chat_controller.dart:148:      firestore: firestore,
  apps\customer_app\lib\features\chat\chat_controller.dart:149:      shopIdProvider: ShopIdProvider(shopId),
  apps\customer_app\lib\features\chat\chat_controller.dart:150:    );
> apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
  apps\customer_app\lib\features\chat\chat_controller.dart:152:      _projectId,
> apps\customer_app\lib\features\chat\chat_controller.dart:153:      const 
ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  apps\customer_app\lib\features\chat\chat_controller.dart:154:    );
  apps\customer_app\lib\features\chat\chat_controller.dart:155:
  apps\customer_app\lib\features\chat\chat_controller.dart:156:    // Start listening to messages in real-time.
  apps\customer_app\lib\features\chat\chat_controller.dart:157:    _startMessageListener(firestore, shopId);
  apps\customer_app\lib\features\chat\chat_controller.dart:207:          .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:208:          .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:210:          .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:211:          .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:212:          .doc(messageId)
  apps\customer_app\lib\features\chat\chat_controller.dart:213:          .set({
  apps\customer_app\lib\features\chat\chat_controller.dart:340:            .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:341:            .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:343:            .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:344:            .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:345:            .doc();
  apps\customer_app\lib\features\chat\chat_controller.dart:346:
  apps\customer_app\lib\features\chat\chat_controller.dart:403:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:404:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:406:        .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:407:        .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:408:        .orderBy('sentAt', descending: true)
  apps\customer_app\lib\features\chat\chat_controller.dart:409:        .limit(20);
  apps\customer_app\lib\features\chat\chat_controller.dart:442:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:443:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:445:        .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:446:        .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:447:        .orderBy('sentAt', descending: true)
  apps\customer_app\lib\features\chat\chat_controller.dart:448:        .limit(20)
  apps\customer_app\lib\features\chat\chat_controller.dart:468:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:469:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:471:        .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:472:        .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:473:        .orderBy('sentAt')
  apps\customer_app\lib\features\chat\chat_controller.dart:474:        .limitToLast(20)
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:71:        : widget.projectId.toUpperCase();
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:72:
> apps\customer_app\lib\features\chat\customer_chat_screen.dart:73:    final threadTitle = 
widget.strings.chatThreadTitleWithOrder(orderSuffix);
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:74:
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:75:    return chatAsync.when(
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:76:      loading: () => Scaffold(
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:77:        backgroundColor: theme.shopBackground,
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:42:          .collection('shops')
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:43:          .doc(shopId)
> apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:45:          .doc(projectId)
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:46:          .collection('messages')
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:47:          .doc(msg.messageId);
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:48:
  apps\customer_app\lib\features\orders\order_list_screen.dart:201:              ],
  apps\customer_app\lib\features\orders\order_list_screen.dart:202:            ),
> apps\customer_app\lib\features\orders\order_list_screen.dart:203:            if (project.lastMessagePreview != null) 
...[
  apps\customer_app\lib\features\orders\order_list_screen.dart:204:              const SizedBox(height: 
YugmaSpacing.s2),
  apps\customer_app\lib\features\orders\order_list_screen.dart:205:              Text(
> apps\customer_app\lib\features\orders\order_list_screen.dart:206:                project.lastMessagePreview!,
  apps\customer_app\lib\features\orders\order_list_screen.dart:207:                maxLines: 1,
  apps\customer_app\lib\features\orders\order_list_screen.dart:208:                overflow: TextOverflow.ellipsis,
  apps\customer_app\lib\features\orders\order_list_screen.dart:209:                style: theme.captionDeva.copyWith(
  apps\customer_app\lib\features\orders\order_list_screen.dart:210:                  color: theme.shopTextMuted,
  apps\customer_app\lib\features\project\draft_controller.dart:285:      'lineItemsCount': items.length,
  apps\customer_app\lib\features\project\draft_controller.dart:286:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\project\draft_controller.dart:289:      'createdAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:290:      'updatedAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:291:    };
  apps\customer_app\lib\features\project\draft_controller.dart:292:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:8://
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:9:// Per Standing Rule 11:
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:10://   - ChatThread writes via 
ChatThreadOperatorPatch ONLY
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:11://   - Message documents written directly 
(immutable after create per SAD §6)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:12:// 
=============================================================================
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:13:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:14:import 'dart:async';
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:141:          .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:142:          .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:143:          .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:144:          .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:145:          .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:146:          .doc(messageId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:147:          .set({
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:209:          .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:210:          .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:211:          .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:212:          .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:213:          .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:214:          .doc(messageId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:215:          .set({
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:251:        .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:252:        .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:253:        .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:254:        .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:255:        .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:256:        .orderBy('sentAt', descending: 
true)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:257:        .limit(20)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:285:        .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:286:        .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:287:        .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:288:        .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:289:        .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:290:        .orderBy('sentAt')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:291:        .limitToLast(20)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:54:        ? projectId.substring(projectId.length 
- 3).toUpperCase()
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:55:        : projectId.toUpperCase();
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:56:    final threadTitle = 
strings.chatThreadTitleWithOrder(orderSuffix);
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:57:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:58:    return chatAsync.when(
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:59:      loading: () => Scaffold(
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:60:        backgroundColor: YugmaColors.background,
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:245:                .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:246:                .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:248:                .doc(projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:249:                .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:250:                .add(<String, dynamic>{
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:251:              'type': 'voice_note',
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:256:            });
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:257:
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:258:            // B1.7 AC #6: update Project 
lastMessagePreview.
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:259:            // Phase 3 migration target: these 
are system-owned fields written
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:260:            // client-side pending a Cloud 
Function that triggers on new messages.
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:261:            // 
lastMessagePreview/lastMessageAt are in the operator firestore.rules
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:262:            // allowlist transitionally until 
the CF migration lands.
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:263:            await FirebaseFirestore.instance
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:264:                .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:265:                .doc(shopId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:267:                .doc(projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:268:                .set(<String, dynamic>{
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:269:              'lastMessagePreview': '🎤 आवाज़ 
नोट',
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:270:              'lastMessageAt': 
FieldValue.serverTimestamp(),
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:271:              'updatedAt': 
FieldValue.serverTimestamp(),
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:272:            }, SetOptions(merge: true));
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:273:
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:361:            ),
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:362:            // Last message preview
> apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:363:            if (project.lastMessagePreview 
!= null) ...[
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:364:              const SizedBox(height: 
YugmaSpacing.s2),
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:365:              Text(
> apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:366:                project.lastMessagePreview!,
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:367:                style: TextStyle(
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:368:                  fontFamily: 
YugmaFonts.devaBody,
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:369:                  fontSize: 
YugmaTypeScale.caption,
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:370:                  color: 
YugmaColors.textMuted,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:110:      .collection('shops')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:111:      .doc(shopId)
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:113:      .doc(projectId)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:114:      .collection('messages')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:115:      .orderBy('sentAt', descending: true)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:116:      .limit(10)



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *chat_thread*.*,*.dart -Path packages/lib_core/lib/src,apps/customer_app/lib,apps/shopkeeper_app/lib | Where-Object {$_.Name -like '"'*chat_thread*' -or "'$_.FullName -like '"'*chat*'} | Select-Object -ExpandProperty FullName" in C:\Alok\Business Projects\Almira-Project
 succeeded in 463ms:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\chat_barrel.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\chat_bubble.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\chat_screen.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\customer_chat_screen.dart
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\read_tracking_controller.dart
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread_patch.dart; Get-Content packages/lib_core/lib/src/repositories/chat_thread_repo.dart; Get-Content apps/customer_app/lib/features/chat/chat_controller.dart; Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:
// =============================================================================
// ChatThread patches â€” partition discipline for ChatThread writes.
//
// Per PRD Standing Rule 11 and SAD Â§9, same shape as Project patches:
//   - Participant (customer) patches: unreadCountForCustomer only
//   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
//   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
//
// See `project_patch.dart` for the design rationale on why these are three
// separate classes, not one sealed union.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_thread_patch.freezed.dart';

@freezed
class ChatThreadParticipantPatch with _$ChatThreadParticipantPatch {
  const factory ChatThreadParticipantPatch({
    int? unreadCountForCustomer,
  }) = _ChatThreadParticipantPatch;

  const ChatThreadParticipantPatch._();

  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (unreadCountForCustomer != null) {
      out['unreadCountForCustomer'] = unreadCountForCustomer;
    }
    return out;
  }
}

@freezed
class ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
  const factory ChatThreadOperatorPatch({
    int? unreadCountForShopkeeper,
    List<String>? participantUids,
  }) = _ChatThreadOperatorPatch;

  const ChatThreadOperatorPatch._();

  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (unreadCountForShopkeeper != null) {
      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
    }
    if (participantUids != null) out['participantUids'] = participantUids;
    return out;
  }
}

@freezed
class ChatThreadSystemPatch with _$ChatThreadSystemPatch {
  const factory ChatThreadSystemPatch({
    DateTime? lastMessageAt,
    String? lastMessagePreview,
  }) = _ChatThreadSystemPatch;

  const ChatThreadSystemPatch._();

  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
    if (lastMessagePreview != null) {
      out['lastMessagePreview'] = lastMessagePreview;
    }
    return out;
  }
}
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForShopkeeper|unreadCountForOperator|unreadCountForCustomer" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2938ms:

  apps\customer_app\lib\features\chat\chat_controller.dart:13://
  apps\customer_app\lib\features\chat\chat_controller.dart:14:// Per P2.5 AC #4:
> apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + 
lastMessageAt + unreadCountForShopkeeper
  apps\customer_app\lib\features\chat\chat_controller.dart:16://   - These are system-owned fields — in v1 the Cloud 
Function handles them.
  apps\customer_app\lib\features\chat\chat_controller.dart:17://     The controller writes the Message only; the Cloud 
Function triggers
  apps\customer_app\lib\features\chat\chat_controller.dart:18://     on new messages to update the Project and 
ChatThread system fields.
  apps\customer_app\lib\features\chat\chat_controller.dart:19:// 
=============================================================================
  apps\customer_app\lib\features\chat\chat_controller.dart:129:        'participantUids': [user.uid],
  apps\customer_app\lib\features\chat\chat_controller.dart:130:        'createdAt': FieldValue.serverTimestamp(),
> apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\chat\chat_controller.dart:133:      };
  apps\customer_app\lib\features\chat\chat_controller.dart:134:      await threadRef.set(threadData);
  apps\customer_app\lib\features\chat\chat_controller.dart:135:      thread = ChatThread(
  apps\customer_app\lib\features\chat\chat_controller.dart:136:        threadId: _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
  apps\customer_app\lib\features\chat\chat_controller.dart:152:      _projectId,
> apps\customer_app\lib\features\chat\chat_controller.dart:153:      const 
ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  apps\customer_app\lib\features\chat\chat_controller.dart:154:    );
  apps\customer_app\lib\features\chat\chat_controller.dart:155:
  apps\customer_app\lib\features\chat\chat_controller.dart:156:    // Start listening to messages in real-time.
  apps\customer_app\lib\features\chat\chat_controller.dart:157:    _startMessageListener(firestore, shopId);
  apps\customer_app\lib\features\project\draft_controller.dart:285:      'lineItemsCount': items.length,
  apps\customer_app\lib\features\project\draft_controller.dart:286:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\project\draft_controller.dart:289:      'createdAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:290:      'updatedAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:291:    };
  apps\customer_app\lib\features\project\draft_controller.dart:292:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:8://
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:9:// Per Standing Rule 11:
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:10://   - ChatThread writes via 
ChatThreadOperatorPatch ONLY
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:11://   - Message documents written directly 
(immutable after create per SAD §6)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:12:// 
=============================================================================
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:13:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:14:import 'dart:async';
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:730:                // firestore.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:731:                final projectRepo = 
ref.read(projectRepoProvider);
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await 
projectRepo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:733:                  project.projectId,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:734:                  const 
ProjectOperatorPatch(state: ProjectState.delivering),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:735:                );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:736:                if (context.mounted) {
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:461:      ),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:462:    );
> apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463:    await repo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:464:      ledgerId,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:465:      
UdhaarLedgerOperatorPatch(reminderCadenceDays: newCadence),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:466:    );
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:467:  }
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:290:                        ),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:291:                      );
> apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292:                      await 
repo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:293:                        ledger.ledgerId,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:294:                        
UdhaarLedgerOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:295:                          reminderOptInByBhaiya: 
value,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:296:                        ),
  packages\lib_core\lib\src\models\chat_thread.dart:22:    DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.dart:23:    String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread.dart:26:  }) = _ChatThread;
  packages\lib_core\lib\src\models\chat_thread.dart:27:
  packages\lib_core\lib\src\models\chat_thread.dart:28:  factory ChatThread.fromJson(Map<String, dynamic> json) =>
  packages\lib_core\lib\src\models\chat_thread.dart:29:      _$ChatThreadFromJson(json);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:30:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:31:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:32:  int get unreadCountForCustomer => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:33:  int get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:34:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:35:  /// Serializes this ChatThread to a JSON map.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:36:  Map<String, dynamic> toJson() => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:37:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:59:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:60:      String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:61:      int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:62:      int unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:63:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:64:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:65:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:66:class _$ChatThreadCopyWithImpl<$Res, $Val extends 
ChatThread>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:87:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:88:    Object? lastMessagePreview = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:89:    Object? unreadCountForCustomer = null,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:90:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:91:  }) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:92:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:93:      threadId: null == threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:94:          ? _value.threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:127:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:128:              as String?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:129:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:130:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:131:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:132:              as int,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:133:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:134:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:135:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:136:              as int,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:137:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:138:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:139:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:157:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:158:      String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:159:      int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:160:      int unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:161:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:162:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:163:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:164:class __$$ChatThreadImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:183:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:184:    Object? lastMessagePreview = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:185:    Object? unreadCountForCustomer = null,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:186:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:187:  }) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:188:    return _then(_$ChatThreadImpl(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:189:      threadId: null == threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:190:          ? _value.threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:223:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:224:              as String?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:225:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:226:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:227:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:228:              as int,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:229:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:230:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:231:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:232:              as int,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:233:    ));
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:234:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:235:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:248:      this.lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:249:      this.lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:250:      this.unreadCountForCustomer = 0,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:251:      this.unreadCountForShopkeeper = 0})
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:252:      : _participantUids = participantUids;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:253:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:254:  factory _$ChatThreadImpl.fromJson(Map<String, 
dynamic> json) =>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:255:      _$$ChatThreadImplFromJson(json);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:281:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:282:  @JsonKey()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:283:  final int unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:284:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:285:  @JsonKey()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:286:  final int unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:287:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:288:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:289:  String toString() {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:290:    return 'ChatThread(threadId: $threadId, shopId: 
$shopId, projectId: $projectId, customerUid: $customerUid, customerDisplayName: $customerDisplayName, participantUids: 
$participantUids, createdAt: $createdAt, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, 
unreadCountForCustomer: $unreadCountForCustomer, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:291:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:292:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:293:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:294:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:313:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:314:                other.lastMessagePreview == 
lastMessagePreview) &&
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:315:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:316:                other.unreadCountForCustomer == 
unreadCountForCustomer) &&
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:317:            (identical(
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:318:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:319:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:320:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:321:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:322:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:323:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:333:      lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:334:      lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:335:      unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:336:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:337:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:338:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:339:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:340:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:363:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:364:      final String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:365:      final int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:366:      final int unreadCountForShopkeeper}) = 
_$ChatThreadImpl;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:367:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:368:  factory _ChatThread.fromJson(Map<String, dynamic> 
json) =
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:369:      _$ChatThreadImpl.fromJson;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:370:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:388:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:389:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:390:  int get unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:391:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:392:  int get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:393:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:394:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:395:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:396:  @override
  packages\lib_core\lib\src\models\chat_thread.g.dart:22:          : DateTime.parse(json['lastMessageAt'] as String),
  packages\lib_core\lib\src\models\chat_thread.g.dart:23:      lastMessagePreview: json['lastMessagePreview'] as 
String?,
> packages\lib_core\lib\src\models\chat_thread.g.dart:24:      unreadCountForCustomer:
> packages\lib_core\lib\src\models\chat_thread.g.dart:25:          (json['unreadCountForCustomer'] as num?)?.toInt() 
?? 0,
> packages\lib_core\lib\src\models\chat_thread.g.dart:26:      unreadCountForShopkeeper:
> packages\lib_core\lib\src\models\chat_thread.g.dart:27:          (json['unreadCountForShopkeeper'] as num?)?.toInt() 
?? 0,
  packages\lib_core\lib\src\models\chat_thread.g.dart:28:    );
  packages\lib_core\lib\src\models\chat_thread.g.dart:29:
  packages\lib_core\lib\src\models\chat_thread.g.dart:30:Map<String, dynamic> _$$ChatThreadImplToJson(_$ChatThreadImpl 
instance) =>
  packages\lib_core\lib\src\models\chat_thread.g.dart:31:    <String, dynamic>{
  packages\lib_core\lib\src\models\chat_thread.g.dart:39:      'lastMessageAt': 
instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\chat_thread.g.dart:40:      'lastMessagePreview': instance.lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.g.dart:41:      'unreadCountForCustomer': 
instance.unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.g.dart:42:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread.g.dart:43:    };
  packages\lib_core\lib\src\models\chat_thread_patch.dart:3://
  packages\lib_core\lib\src\models\chat_thread_patch.dart:4:// Per PRD Standing Rule 11 and SAD §9, same shape as 
Project patches:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: 
unreadCountForCustomer only
> packages\lib_core\lib\src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper 
+ participant mgmt
  packages\lib_core\lib\src\models\chat_thread_patch.dart:7://   - System patches: lastMessageAt, lastMessagePreview 
(Cloud Function only)
  packages\lib_core\lib\src\models\chat_thread_patch.dart:8://
  packages\lib_core\lib\src\models\chat_thread_patch.dart:9:// See `project_patch.dart` for the design rationale on 
why these are three
  packages\lib_core\lib\src\models\chat_thread_patch.dart:10:// separate classes, not one sealed union.
  packages\lib_core\lib\src\models\chat_thread_patch.dart:18:class ChatThreadParticipantPatch with 
_$ChatThreadParticipantPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:19:  const factory ChatThreadParticipantPatch({
> packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
  packages\lib_core\lib\src\models\chat_thread_patch.dart:21:  }) = _ChatThreadParticipantPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:22:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:23:  const ChatThreadParticipantPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:24:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:25:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:26:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = 
unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:29:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:30:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:31:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:32:}
  packages\lib_core\lib\src\models\chat_thread_patch.dart:33:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:34:@freezed
> packages\lib_core\lib\src\models\chat_thread_patch.dart:35:class ChatThreadOperatorPatch with 
_$ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:36:  const factory ChatThreadOperatorPatch({
> packages\lib_core\lib\src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.dart:38:    List<String>? participantUids,
> packages\lib_core\lib\src\models\chat_thread_patch.dart:39:  }) = _ChatThreadOperatorPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:40:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:41:  const ChatThreadOperatorPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:42:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:43:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:44:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:47:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:48:    if (participantUids != null) out['participantUids'] = 
participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:49:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:50:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:17:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:18:mixin _$ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:19:  int? get unreadCountForCustomer => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:20:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:21:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:22:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:23:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:33:          ChatThreadParticipantPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:34:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:35:  $Res call({int? unreadCountForCustomer});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:36:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:37:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:38:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:39:class 
_$ChatThreadParticipantPatchCopyWithImpl<$Res,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:52:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:53:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:54:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:55:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:56:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:57:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:58:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:59:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:60:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:61:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:62:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:63:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:72:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:73:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:74:  $Res call({int? unreadCountForCustomer});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:75:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:76:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:77:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:78:class 
__$$ChatThreadParticipantPatchImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:90:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:91:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:92:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:93:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:94:    return _then(_$ChatThreadParticipantPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:95:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:96:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:97:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:98:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:99:    ));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:100:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:101:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:104:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:105:class _$ChatThreadParticipantPatchImpl extends 
_ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:106:  const 
_$ChatThreadParticipantPatchImpl({this.unreadCountForCustomer})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:107:      : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:108:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:109:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:110:  final int? unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:111:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:112:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:113:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:114:    return 
'ChatThreadParticipantPatch(unreadCountForCustomer: $unreadCountForCustomer)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:115:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:116:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:117:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:118:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:120:        (other.runtimeType == runtimeType &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:121:            other is 
_$ChatThreadParticipantPatchImpl &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:122:            
(identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:123:                other.unreadCountForCustomer == 
unreadCountForCustomer));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:124:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:125:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:126:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:127:  int get hashCode => Object.hash(runtimeType, 
unreadCountForCustomer);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:128:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:129:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:130:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:131:  @JsonKey(includeFromJson: false, 
includeToJson: false)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:139:abstract class _ChatThreadParticipantPatch 
extends ChatThreadParticipantPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:140:  const factory _ChatThreadParticipantPatch(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:141:      {final int? unreadCountForCustomer}) = 
_$ChatThreadParticipantPatchImpl;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:142:  const _ChatThreadParticipantPatch._() : 
super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:143:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:144:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:145:  int? get unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:146:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:147:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:148:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:149:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:154:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:155:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:156:mixin _$ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:157:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:158:  List<String>? get participantUids => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:159:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:160:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:161:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:162:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:163:  
$ChatThreadOperatorPatchCopyWith<ChatThreadOperatorPatch> get copyWith =>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:164:      throw _privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:165:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:166:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:167:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:168:abstract class 
$ChatThreadOperatorPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:169:  factory 
$ChatThreadOperatorPatchCopyWith(ChatThreadOperatorPatch value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:170:          $Res Function(ChatThreadOperatorPatch) 
then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:171:      
_$ChatThreadOperatorPatchCopyWithImpl<$Res, ChatThreadOperatorPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:172:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:173:  $Res call({int? unreadCountForShopkeeper, 
List<String>? participantUids});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:174:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:175:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:176:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:177:class _$ChatThreadOperatorPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:178:        $Val extends ChatThreadOperatorPatch>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:179:    implements 
$ChatThreadOperatorPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:180:  
_$ChatThreadOperatorPatchCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:181:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:182:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:183:  final $Val _value;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:184:  // ignore: unused_field
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:185:  final $Res Function($Val) _then;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:186:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:187:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:188:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:189:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:190:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:191:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:192:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:193:    Object? participantUids = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:194:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:195:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:196:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:197:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:198:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:199:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:200:      participantUids: freezed == participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:201:          ? _value.participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:202:          : participantUids // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:207:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:208:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:209:abstract class 
_$$ChatThreadOperatorPatchImplCopyWith<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:210:    implements 
$ChatThreadOperatorPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:211:  factory _$$ChatThreadOperatorPatchImplCopyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:212:          _$ChatThreadOperatorPatchImpl value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:213:          $Res 
Function(_$ChatThreadOperatorPatchImpl) then) =
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:214:      
__$$ChatThreadOperatorPatchImplCopyWithImpl<$Res>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:215:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:216:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:217:  $Res call({int? unreadCountForShopkeeper, 
List<String>? participantUids});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:218:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:219:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:220:/// @nodoc
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:221:class 
__$$ChatThreadOperatorPatchImplCopyWithImpl<$Res>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:222:    extends 
_$ChatThreadOperatorPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:223:        _$ChatThreadOperatorPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:224:    implements 
_$$ChatThreadOperatorPatchImplCopyWith<$Res> {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:225:  __$$ChatThreadOperatorPatchImplCopyWithImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:226:      _$ChatThreadOperatorPatchImpl _value,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:227:      $Res 
Function(_$ChatThreadOperatorPatchImpl) _then)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:228:      : super(_value, _then);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:229:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:230:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:231:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:232:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:233:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:234:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:235:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:236:    Object? participantUids = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:237:  }) {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:238:    return _then(_$ChatThreadOperatorPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:239:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:240:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:241:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:242:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:243:      participantUids: freezed == participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:244:          ? _value._participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:245:          : participantUids // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:251:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:252:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:253:class _$ChatThreadOperatorPatchImpl extends 
_ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:254:  const _$ChatThreadOperatorPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:255:      {this.unreadCountForShopkeeper, final 
List<String>? participantUids})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:256:      : _participantUids = participantUids,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:257:        super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:258:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:259:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:260:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:261:  final List<String>? _participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:262:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:263:  List<String>? get participantUids {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:264:    final value = _participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:271:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:272:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:273:    return 
'ChatThreadOperatorPatch(unreadCountForShopkeeper: $unreadCountForShopkeeper, participantUids: $participantUids)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:274:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:275:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:276:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:277:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:278:    return identical(this, other) ||
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:279:        (other.runtimeType == runtimeType &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:280:            other is 
_$ChatThreadOperatorPatchImpl &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:281:            (identical(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:282:                    
other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:283:                other.unreadCountForShopkeeper 
== unreadCountForShopkeeper) &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:284:            const DeepCollectionEquality()
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:285:                .equals(other._participantUids, 
_participantUids));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:286:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:287:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:288:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:289:  int get hashCode => Object.hash(runtimeType, 
unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:290:      const 
DeepCollectionEquality().hash(_participantUids));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:291:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:292:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:293:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:294:  @JsonKey(includeFromJson: false, 
includeToJson: false)
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:295:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:296:  @pragma('vm:prefer-inline')
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:297:  
_$$ChatThreadOperatorPatchImplCopyWith<_$ChatThreadOperatorPatchImpl>
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:298:      get copyWith => 
__$$ChatThreadOperatorPatchImplCopyWithImpl<
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:299:          _$ChatThreadOperatorPatchImpl>(this, 
_$identity);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:300:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:301:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:302:abstract class _ChatThreadOperatorPatch extends 
ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:303:  const factory _ChatThreadOperatorPatch(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:304:      {final int? unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:305:      final List<String>? participantUids}) = 
_$ChatThreadOperatorPatchImpl;
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:306:  const _ChatThreadOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:307:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:308:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:309:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:310:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:311:  List<String>? get participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:312:
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:313:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:314:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:315:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:316:  @JsonKey(includeFromJson: false, 
includeToJson: false)
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:317:  
_$$ChatThreadOperatorPatchImplCopyWith<_$ChatThreadOperatorPatchImpl>
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:318:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:319:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:320:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:321:/// @nodoc
  packages\lib_core\lib\src\models\project.dart:46:///
  packages\lib_core\lib\src\models\project.dart:47:/// Field partition (SAD §9 v1.0.4):
> packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
  packages\lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, 
`amountReceivedByShop`,
  packages\lib_core\lib\src\models\project.dart:50:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  packages\lib_core\lib\src\models\project.dart:51:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
  packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
> packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
  packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:56:///
  packages\lib_core\lib\src\models\project.dart:57:/// Enforcement is at compile-time via the three sealed-union patch 
classes
  packages\lib_core\lib\src\models\project.dart:74:
  packages\lib_core\lib\src\models\project.dart:75:    /// Customer-owned. Reset to 0 on open by the customer.
> packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.dart:77:
  packages\lib_core\lib\src\models\project.dart:78:    // ---- Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.dart:79:
  packages\lib_core\lib\src\models\project.dart:80:    /// Operator-owned. State machine transitions are gated by 
security rules
  packages\lib_core\lib\src\models\project.dart:117:
  packages\lib_core\lib\src\models\project.dart:118:    /// Operator-owned. Reset to 0 on open by any operator.
> packages\lib_core\lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.dart:120:
  packages\lib_core\lib\src\models\project.dart:121:    // ---- System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.dart:122:
  packages\lib_core\lib\src\models\project.dart:123:    /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:32:
  packages\lib_core\lib\src\models\project.freezed.dart:33:  /// Customer-owned. Reset to 0 on open by the customer.
> packages\lib_core\lib\src\models\project.freezed.dart:34:  int get unreadCountForCustomer =>
  packages\lib_core\lib\src\models\project.freezed.dart:35:      throw _privateConstructorUsedError; // ---- 
Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:36:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:37:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:38:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:73:
  packages\lib_core\lib\src\models\project.freezed.dart:74:  /// Operator-owned. Reset to 0 on open by any operator.
> packages\lib_core\lib\src\models\project.freezed.dart:75:  int get unreadCountForShopkeeper =>
  packages\lib_core\lib\src\models\project.freezed.dart:76:      throw _privateConstructorUsedError; // ---- 
System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:77:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:78:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:79:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project.freezed.dart:108:      String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:109:      String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:110:      int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:111:      ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:112:      int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:113:      int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:114:      List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:123:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:125:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:126:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:127:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:128:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:129:      DateTime createdAt});
  packages\lib_core\lib\src\models\project.freezed.dart:150:    Object? customerUid = null,
  packages\lib_core\lib\src\models\project.freezed.dart:151:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:152:    Object? unreadCountForCustomer = null,
  packages\lib_core\lib\src\models\project.freezed.dart:153:    Object? state = null,
  packages\lib_core\lib\src\models\project.freezed.dart:154:    Object? totalAmount = null,
  packages\lib_core\lib\src\models\project.freezed.dart:155:    Object? amountReceivedByShop = null,
  packages\lib_core\lib\src\models\project.freezed.dart:156:    Object? lineItems = null,
  packages\lib_core\lib\src\models\project.freezed.dart:165:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:167:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:168:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:169:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:170:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:171:    Object? createdAt = null,
  packages\lib_core\lib\src\models\project.freezed.dart:192:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:193:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:194:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:195:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:196:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:197:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:198:      state: null == state
  packages\lib_core\lib\src\models\project.freezed.dart:199:          ? _value.state
  packages\lib_core\lib\src\models\project.freezed.dart:200:          : state // ignore: cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:253:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:254:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:255:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:256:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:257:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:258:      lastMessagePreview: freezed == lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:259:          ? _value.lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:260:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:289:      String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:290:      String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:291:      int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:292:      ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:293:      int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:294:      int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:295:      List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:304:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:306:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:307:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:308:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:309:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:310:      DateTime createdAt});
  packages\lib_core\lib\src\models\project.freezed.dart:329:    Object? customerUid = null,
  packages\lib_core\lib\src\models\project.freezed.dart:330:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:331:    Object? unreadCountForCustomer = null,
  packages\lib_core\lib\src\models\project.freezed.dart:332:    Object? state = null,
  packages\lib_core\lib\src\models\project.freezed.dart:333:    Object? totalAmount = null,
  packages\lib_core\lib\src\models\project.freezed.dart:334:    Object? amountReceivedByShop = null,
  packages\lib_core\lib\src\models\project.freezed.dart:335:    Object? lineItems = null,
  packages\lib_core\lib\src\models\project.freezed.dart:344:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:346:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:347:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:348:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:349:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:350:    Object? createdAt = null,
  packages\lib_core\lib\src\models\project.freezed.dart:371:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:372:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:373:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:374:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:375:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:376:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:377:      state: null == state
  packages\lib_core\lib\src\models\project.freezed.dart:378:          ? _value.state
  packages\lib_core\lib\src\models\project.freezed.dart:379:          : state // ignore: cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:432:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:433:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:434:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:435:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:436:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:437:      lastMessagePreview: freezed == lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:438:          ? _value.lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:439:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:464:      required this.customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:465:      this.occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:466:      this.unreadCountForCustomer = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:467:      this.state = ProjectState.draft,
  packages\lib_core\lib\src\models\project.freezed.dart:468:      this.totalAmount = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:469:      this.amountReceivedByShop = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:470:      final List<LineItem> lineItems = const <LineItem>[],
  packages\lib_core\lib\src\models\project.freezed.dart:479:      this.paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:481:      this.unreadCountForShopkeeper = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:482:      this.lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:483:      this.lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:484:      this.updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:485:      required this.createdAt})
  packages\lib_core\lib\src\models\project.freezed.dart:508:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:509:  @JsonKey()
> packages\lib_core\lib\src\models\project.freezed.dart:510:  final int unreadCountForCustomer;
  packages\lib_core\lib\src\models\project.freezed.dart:511:// ---- Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:512:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:513:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:514:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:576:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:577:  @JsonKey()
> packages\lib_core\lib\src\models\project.freezed.dart:578:  final int unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project.freezed.dart:579:// ---- System-owned fields (Cloud Function writes only) 
----
  packages\lib_core\lib\src\models\project.freezed.dart:580:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:581:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:582:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:597:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:598:  String toString() {
> packages\lib_core\lib\src\models\project.freezed.dart:599:    return 'Project(projectId: $projectId, shopId: 
$shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: 
$unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, 
lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, 
customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: 
$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
$unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: 
$updatedAt, createdAt: $createdAt)';
  packages\lib_core\lib\src\models\project.freezed.dart:600:  }
  packages\lib_core\lib\src\models\project.freezed.dart:601:
  packages\lib_core\lib\src\models\project.freezed.dart:602:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:603:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project.freezed.dart:614:            (identical(other.occasion, occasion) ||
  packages\lib_core\lib\src\models\project.freezed.dart:615:                other.occasion == occasion) &&
> packages\lib_core\lib\src\models\project.freezed.dart:616:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\project.freezed.dart:617:                other.unreadCountForCustomer == 
unreadCountForCustomer) &&
  packages\lib_core\lib\src\models\project.freezed.dart:618:            (identical(other.state, state) || other.state 
== state) &&
  packages\lib_core\lib\src\models\project.freezed.dart:619:            (identical(other.totalAmount, totalAmount) ||
  packages\lib_core\lib\src\models\project.freezed.dart:620:                other.totalAmount == totalAmount) &&
  packages\lib_core\lib\src\models\project.freezed.dart:621:            (identical(other.amountReceivedByShop, 
amountReceivedByShop) ||
  packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project.freezed.dart:644:            (identical(
> packages\lib_core\lib\src\models\project.freezed.dart:645:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\project.freezed.dart:646:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper) &&
  packages\lib_core\lib\src\models\project.freezed.dart:647:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
  packages\lib_core\lib\src\models\project.freezed.dart:648:                other.lastMessagePreview == 
lastMessagePreview) &&
  packages\lib_core\lib\src\models\project.freezed.dart:649:            (identical(other.lastMessageAt, lastMessageAt) 
||
  packages\lib_core\lib\src\models\project.freezed.dart:650:                other.lastMessageAt == lastMessageAt) &&
  packages\lib_core\lib\src\models\project.freezed.dart:664:        customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:665:        occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:666:        unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:667:        state,
  packages\lib_core\lib\src\models\project.freezed.dart:668:        totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:669:        amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:670:        const DeepCollectionEquality().hash(_lineItems),
  packages\lib_core\lib\src\models\project.freezed.dart:679:        paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:681:        unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:682:        lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:683:        lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:684:        updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:685:        createdAt
  packages\lib_core\lib\src\models\project.freezed.dart:709:      required final String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:710:      final String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:711:      final int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:712:      final ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:713:      final int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:714:      final int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:715:      final List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.freezed.dart:724:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:726:      final int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:727:      final String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:728:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:729:      final DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:730:      required final DateTime createdAt}) = _$ProjectImpl;
  packages\lib_core\lib\src\models\project.freezed.dart:749:  /// Customer-owned. Reset to 0 on open by the customer.
  packages\lib_core\lib\src\models\project.freezed.dart:750:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:751:  int get unreadCountForCustomer; // ---- Operator-owned 
fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:752:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:753:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:754:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:755:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:804:  /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.freezed.dart:805:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:806:  int get unreadCountForShopkeeper; // ---- System-owned 
fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:807:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:808:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:809:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:810:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\project.g.dart:14:      customerUid: json['customerUid'] as String,
  packages\lib_core\lib\src\models\project.g.dart:15:      occasion: json['occasion'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:16:      unreadCountForCustomer:
> packages\lib_core\lib\src\models\project.g.dart:17:          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\models\project.g.dart:18:      state: $enumDecodeNullable(_$ProjectStateEnumMap, 
json['state']) ??
  packages\lib_core\lib\src\models\project.g.dart:19:          ProjectState.draft,
  packages\lib_core\lib\src\models\project.g.dart:20:      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\models\project.g.dart:21:      amountReceivedByShop:
  packages\lib_core\lib\src\models\project.g.dart:43:      paymentMethod: json['paymentMethod'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:45:      unreadCountForShopkeeper:
> packages\lib_core\lib\src\models\project.g.dart:46:          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 
0,
  packages\lib_core\lib\src\models\project.g.dart:47:      lastMessagePreview: json['lastMessagePreview'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:48:      lastMessageAt: json['lastMessageAt'] == null
  packages\lib_core\lib\src\models\project.g.dart:49:          ? null
  packages\lib_core\lib\src\models\project.g.dart:50:          : DateTime.parse(json['lastMessageAt'] as String),
  packages\lib_core\lib\src\models\project.g.dart:62:      'customerUid': instance.customerUid,
  packages\lib_core\lib\src\models\project.g.dart:63:      'occasion': instance.occasion,
> packages\lib_core\lib\src\models\project.g.dart:64:      'unreadCountForCustomer': instance.unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.g.dart:65:      'state': _$ProjectStateEnumMap[instance.state]!,
  packages\lib_core\lib\src\models\project.g.dart:66:      'totalAmount': instance.totalAmount,
  packages\lib_core\lib\src\models\project.g.dart:67:      'amountReceivedByShop': instance.amountReceivedByShop,
  packages\lib_core\lib\src\models\project.g.dart:68:      'lineItems': instance.lineItems.map((e) => 
e.toJson()).toList(),
  packages\lib_core\lib\src\models\project.g.dart:77:      'paymentMethod': instance.paymentMethod,
  packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
> packages\lib_core\lib\src\models\project.g.dart:79:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.g.dart:80:      'lastMessagePreview': instance.lastMessagePreview,
  packages\lib_core\lib\src\models\project.g.dart:81:      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:82:      'updatedAt': instance.updatedAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:83:      'createdAt': instance.createdAt.toIso8601String(),
  packages\lib_core\lib\src\models\project_patch.dart:38:///
  packages\lib_core\lib\src\models\project_patch.dart:39:/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` 
(at creation only),
> packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are 
immutable-against-replay
> packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and 
`unreadCountForCustomer` is monotonic.
  packages\lib_core\lib\src\models\project_patch.dart:42:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:43:class ProjectCustomerPatch with _$ProjectCustomerPatch {
  packages\lib_core\lib\src\models\project_patch.dart:44:  const factory ProjectCustomerPatch({
  packages\lib_core\lib\src\models\project_patch.dart:45:    /// Write-once at Project creation. Attempting to change 
after the Project
  packages\lib_core\lib\src\models\project_patch.dart:50:    /// from customer side (the incrementing happens via 
new-message Cloud
  packages\lib_core\lib\src\models\project_patch.dart:51:    /// Function writing to the operator's unread field, not 
the customer's).
> packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
  packages\lib_core\lib\src\models\project_patch.dart:53:  }) = _ProjectCustomerPatch;
  packages\lib_core\lib\src\models\project_patch.dart:54:
  packages\lib_core\lib\src\models\project_patch.dart:55:  const ProjectCustomerPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:56:
  packages\lib_core\lib\src\models\project_patch.dart:59:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:60:    if (occasion != null) out['occasion'] = occasion;
> packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
> packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.dart:63:    }
  packages\lib_core\lib\src\models\project_patch.dart:64:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:65:  }
  packages\lib_core\lib\src\models\project_patch.dart:66:}
  packages\lib_core\lib\src\models\project_patch.dart:233:    String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project_patch.dart:236:  }) = _ProjectOperatorPatch;
  packages\lib_core\lib\src\models\project_patch.dart:237:
  packages\lib_core\lib\src\models\project_patch.dart:238:  const ProjectOperatorPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:239:
  packages\lib_core\lib\src\models\project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = 
paymentMethod;
  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
udhaarLedgerId;
> packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
> packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.dart:264:    }
  packages\lib_core\lib\src\models\project_patch.dart:265:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:266:  }
  packages\lib_core\lib\src\models\project_patch.dart:267:}
  packages\lib_core\lib\src\models\project_patch.dart:305:/// Operator's typed close patch. Phase 3: re-asserts the 
Triple Zero
  packages\lib_core\lib\src\models\project_patch.dart:306:/// invariant transactionally before writing closedAt. 
Replaces the generic
> packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
  packages\lib_core\lib\src\models\project_patch.dart:308:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:309:class ProjectOperatorClosePatch with 
_$ProjectOperatorClosePatch {
  packages\lib_core\lib\src\models\project_patch.dart:310:  const factory ProjectOperatorClosePatch() = 
_ProjectOperatorClosePatch;
  packages\lib_core\lib\src\models\project_patch.dart:311:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:24:  /// from customer side (the incrementing happens 
via new-message Cloud
  packages\lib_core\lib\src\models\project_patch.freezed.dart:25:  /// Function writing to the operator's unread 
field, not the customer's).
> packages\lib_core\lib\src\models\project_patch.freezed.dart:26:  int? get unreadCountForCustomer => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:27:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:28:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:29:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:30:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:39:      _$ProjectCustomerPatchCopyWithImpl<$Res, 
ProjectCustomerPatch>;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:40:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:41:  $Res call({String? occasion, int? 
unreadCountForCustomer});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:42:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:43:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:44:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:45:class _$ProjectCustomerPatchCopyWithImpl<$Res,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:59:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:60:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:61:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:62:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:63:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:64:      occasion: freezed == occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:65:          ? _value.occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:66:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:67:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:68:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:69:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:70:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:71:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:72:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:73:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:74:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:82:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:83:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:84:  $Res call({String? occasion, int? 
unreadCountForCustomer});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:85:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:86:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:87:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:88:class __$$ProjectCustomerPatchImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:99:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:100:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:101:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:102:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:103:    return _then(_$ProjectCustomerPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:104:      occasion: freezed == occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:105:          ? _value.occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:106:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:107:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:108:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:109:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:110:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:111:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:112:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:113:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:114:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:117:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:118:class _$ProjectCustomerPatchImpl extends 
_ProjectCustomerPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:119:  const _$ProjectCustomerPatchImpl({this.occasion, 
this.unreadCountForCustomer})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:120:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:121:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:122:  /// Write-once at Project creation. Attempting to 
change after the Project
  packages\lib_core\lib\src\models\project_patch.freezed.dart:123:  /// is no longer in `draft` state is rejected by 
the security rule.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:129:  /// Function writing to the operator's unread 
field, not the customer's).
  packages\lib_core\lib\src\models\project_patch.freezed.dart:130:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:131:  final int? unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:132:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:133:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:134:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:135:    return 'ProjectCustomerPatch(occasion: 
$occasion, unreadCountForCustomer: $unreadCountForCustomer)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:136:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:137:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:138:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:139:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:143:            (identical(other.occasion, occasion) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:144:                other.occasion == occasion) &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:145:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:146:                other.unreadCountForCustomer == 
unreadCountForCustomer));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:147:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:148:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:149:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:150:  int get hashCode =>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:151:      Object.hash(runtimeType, occasion, 
unreadCountForCustomer);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:152:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:153:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:154:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:155:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:165:  const factory _ProjectCustomerPatch(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:166:      {final String? occasion,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:167:      final int? unreadCountForCustomer}) = 
_$ProjectCustomerPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:168:  const _ProjectCustomerPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:169:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:170:  /// Write-once at Project creation. Attempting to 
change after the Project
  packages\lib_core\lib\src\models\project_patch.freezed.dart:171:  /// is no longer in `draft` state is rejected by 
the security rule.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:177:  /// Function writing to the operator's unread 
field, not the customer's).
  packages\lib_core\lib\src\models\project_patch.freezed.dart:178:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:179:  int? get unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:180:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:181:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:182:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:183:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:804:  String? get paymentMethod => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:806:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:807:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:808:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:809:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:810:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:834:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:836:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:837:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:838:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:839:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:840:class _$ProjectOperatorPatchCopyWithImpl<$Res,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:867:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:869:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:870:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:871:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:872:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:873:          ? _value.state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:927:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:928:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:929:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:930:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:931:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:932:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:933:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:934:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:957:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:959:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:960:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:961:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:962:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:963:class __$$ProjectOperatorPatchImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:987:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:988:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:989:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:990:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:991:    return _then(_$ProjectOperatorPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:992:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:993:          ? _value.state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1046:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1047:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1048:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1049:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1050:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1051:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1052:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1053:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1054:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1072:      this.paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1073:      this.udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1074:      this.unreadCountForShopkeeper})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1075:      : _lineItems = lineItems,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1076:        super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1077:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1078:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1116:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1117:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1118:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1119:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1120:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1121:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:    return 'ProjectOperatorPatch(state: $state, 
totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: 
$committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: 
$customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, 
paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1123:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1124:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1125:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1126:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1155:                other.udhaarLedgerId == 
udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1156:            (identical(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1157:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1158:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1159:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1160:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1161:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1162:  int get hashCode => Object.hash(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1176:      paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1177:      udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1178:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1179:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1180:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1181:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1182:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1205:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1206:      final String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1207:      final int? unreadCountForShopkeeper}) = 
_$ProjectOperatorPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1208:  const _ProjectOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1209:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1210:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1211:  ProjectState? get state;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1240:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1241:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1242:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1243:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1244:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1245:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1246:  @override
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:57:  }
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:58:
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:60:    String threadId,
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:61:    ChatThreadOperatorPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:62:  ) async {
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:63:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:64:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:65:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:10:// Typed partition-write methods:
  packages\lib_core\lib\src\repositories\project_repo.dart:11://   1. applyCustomerPatch(projectId, 
ProjectCustomerPatch)   — customer_app
> packages\lib_core\lib\src\repositories\project_repo.dart:12://   2. applyOperatorPatch(projectId, 
ProjectOperatorPatch)   — shopkeeper_app
  packages\lib_core\lib\src\repositories\project_repo.dart:13://   3. applySystemPatch(projectId, ProjectSystemPatch)  
     — Cloud Functions
  packages\lib_core\lib\src\repositories\project_repo.dart:14://
  packages\lib_core\lib\src\repositories\project_repo.dart:15:// Typed cross-partition exception methods (PRD I6.12 
edge cases #1 + #2):
  packages\lib_core\lib\src\repositories\project_repo.dart:16://   4. applyCustomerCancelPatch(projectId, 
ProjectCustomerCancelPatch)
  packages\lib_core\lib\src\repositories\project_repo.dart:126:
  packages\lib_core\lib\src\repositories\project_repo.dart:127:  /// Operator-owned field writes. Called only from 
`shopkeeper_app`.
> packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:129:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:130:    ProjectOperatorPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:131:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:132:    // Phase 3 (2026-04-30): state-transitions to 
`paid` and `closed` must go
  packages\lib_core\lib\src\repositories\project_repo.dart:163:    if (map.isEmpty) {
  packages\lib_core\lib\src\repositories\project_repo.dart:164:      _log.fine(
> packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) 
with empty patch — skipping');
  packages\lib_core\lib\src\repositories\project_repo.dart:166:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:167:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:168:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:169:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:245:  /// Operator's typed close patch. Phase 3 
(2026-04-30): re-asserts the
  packages\lib_core\lib\src\repositories\project_repo.dart:246:  /// Triple Zero invariant transactionally before 
writing closedAt. Replaces
> packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) 
callsite.
  packages\lib_core\lib\src\repositories\project_repo.dart:248:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:250:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:251:  ///   - 'invalid-state-transition': source state ≠ 
paid/delivering
  packages\lib_core\lib\src\repositories\project_repo.dart:296:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:297:  /// Phase 6: replaces the implicit "operator can 
write {state, revertedByUid,
> packages\lib_core\lib\src\repositories\project_repo.dart:298:  /// revertReason} via applyOperatorPatch" path with a 
transactional method
  packages\lib_core\lib\src\repositories\project_repo.dart:299:  /// that nulls every downstream timestamp + the 
Triple Zero field, and
  packages\lib_core\lib\src\repositories\project_repo.dart:300:  /// writes a best-effort audit row to
  packages\lib_core\lib\src\repositories\project_repo.dart:301:  /// 
`/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
  packages\lib_core\lib\src\repositories\project_repo.dart:302:  /// transaction as the project state change.
  packages\lib_core\lib\src\repositories\project_repo.dart:566:      'lineItemsCount': items.length,
  packages\lib_core\lib\src\repositories\project_repo.dart:567:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> packages\lib_core\lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
> packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:570:      'createdAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:571:      'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:572:    };
  packages\lib_core\lib\src\repositories\project_repo.dart:573:    await 
_projectsCollection().doc(projectId).set(data);
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:168:  /// collection per ADR-010. The Firestore rule 
layer will reject any
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:169:  /// write attempt from a non-operator auth 
context regardless.
> packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:171:    String ledgerId,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:172:    UdhaarLedgerOperatorPatch patch,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:173:  ) async {
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:174:    final map = patch.toFirestoreMap();
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:24:  // Compiles 
cleanly — customer can construct its own participant patch.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:25:  const 
okParticipantPatch =
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26:      
ChatThreadParticipantPatch(unreadCountForCustomer: 0);
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:27:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:28:  // The 
following lines are DELIBERATELY broken to trigger compile errors.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:29:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:30:  // ---- 
Uncomment to verify the enforcement works:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:31:  //
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:32:  // const 
illegalOperatorPatch = ChatThreadOperatorPatch(
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33:  //   
unreadCountForShopkeeper: 5,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:34:  //   
participantUids: <String>['uid_a', 'uid_b'],
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:35:  // );
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:36:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:37:  // const 
illegalSystemPatch = ChatThreadSystemPatch(
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:48:  // Cloud Function Fn 
3 (sendUdhaarReminder) is the ONLY writer of the
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:49:  // SystemPatch; 
shopkeeper_app (operator side) is the ONLY writer of the
> packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:50:  // OperatorPatch via 
UdhaarLedgerRepo.applyOperatorPatch.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:51:}
  packages\lib_core\test\repositories\project_repo_test.dart:50:      'amountReceivedByShop': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:51:      'lineItems': lineItems,
> packages\lib_core\test\repositories\project_repo_test.dart:52:      'unreadCountForCustomer': 0,
> packages\lib_core\test\repositories\project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:54:      'createdAt': Timestamp.fromDate(DateTime(2026, 
4, 12)),
  packages\lib_core\test\repositories\project_repo_test.dart:55:    });
  packages\lib_core\test\repositories\project_repo_test.dart:56:    return ref.id;
  packages\lib_core\test\repositories\project_repo_test.dart:57:  }
  packages\lib_core\test\repositories\project_repo_test.dart:257:        'amountReceivedByShop': amountReceivedByShop,
  packages\lib_core\test\repositories\project_repo_test.dart:258:        'lineItems': <Map<String, dynamic>>[],
> packages\lib_core\test\repositories\project_repo_test.dart:259:        'unreadCountForCustomer': 0,
> packages\lib_core\test\repositories\project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:261:        'createdAt': 
Timestamp.fromDate(DateTime(2026, 4, 12)),
  packages\lib_core\test\repositories\project_repo_test.dart:262:      });
  packages\lib_core\test\repositories\project_repo_test.dart:263:      return ref.id;
  packages\lib_core\test\repositories\project_repo_test.dart:264:    }
  packages\lib_core\test\repositories\project_repo_test.dart:622:
  packages\lib_core\test\repositories\project_repo_test.dart:623:  // 
===========================================================================
> packages\lib_core\test\repositories\project_repo_test.dart:624:  // applyOperatorPatch runtime guards — Phase 3 
(defense-in-depth)
  packages\lib_core\test\repositories\project_repo_test.dart:625:  // 
===========================================================================
  packages\lib_core\test\repositories\project_repo_test.dart:626:
> packages\lib_core\test\repositories\project_repo_test.dart:627:  group('applyOperatorPatch runtime guards', () {
  packages\lib_core\test\repositories\project_repo_test.dart:628:    Future<String> seedAt(String state, {int rec = 0, 
int total = 1000}) async {
  packages\lib_core\test\repositories\project_repo_test.dart:629:      final ref = projectsCol.doc();
  packages\lib_core\test\repositories\project_repo_test.dart:630:      await ref.set({
  packages\lib_core\test\repositories\project_repo_test.dart:631:        'projectId': ref.id,
  packages\lib_core\test\repositories\project_repo_test.dart:646:      final id = await seedAt('committed');
  packages\lib_core\test\repositories\project_repo_test.dart:647:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:648:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:649:          id,
  packages\lib_core\test\repositories\project_repo_test.dart:650:          const ProjectOperatorPatch(state: 
ProjectState.paid),
  packages\lib_core\test\repositories\project_repo_test.dart:651:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:652:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:661:      final id = await seedAt('paid', rec: 1000);
  packages\lib_core\test\repositories\project_repo_test.dart:662:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:663:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:664:          id,
  packages\lib_core\test\repositories\project_repo_test.dart:665:          const ProjectOperatorPatch(state: 
ProjectState.closed),
  packages\lib_core\test\repositories\project_repo_test.dart:666:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:667:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:677:      final id = await seedAt('committed');
  packages\lib_core\test\repositories\project_repo_test.dart:678:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:679:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:680:          id,
  packages\lib_core\test\repositories\project_repo_test.dart:681:          const 
ProjectOperatorPatch(amountReceivedByShop: 1000),
  packages\lib_core\test\repositories\project_repo_test.dart:682:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:683:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:692:      final id = await seedAt('committed');
  packages\lib_core\test\repositories\project_repo_test.dart:693:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:694:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:695:          id,
  packages\lib_core\test\repositories\project_repo_test.dart:696:          ProjectOperatorPatch(paidAt: DateTime(2026, 
4, 30)),
  packages\lib_core\test\repositories\project_repo_test.dart:697:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:698:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:707:      final id = await seedAt('paid', rec: 1000);
  packages\lib_core\test\repositories\project_repo_test.dart:708:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:709:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:710:          id,
  packages\lib_core\test\repositories\project_repo_test.dart:711:          ProjectOperatorPatch(closedAt: 
DateTime(2026, 4, 30)),
  packages\lib_core\test\repositories\project_repo_test.dart:712:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:713:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:722:      final id = await seedAt('committed');
  packages\lib_core\test\repositories\project_repo_test.dart:723:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:724:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:725:          id,
  packages\lib_core\test\repositories\project_repo_test.dart:726:          const ProjectOperatorPatch(paymentMethod: 
'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:727:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:728:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:737:        () async {
  packages\lib_core\test\repositories\project_repo_test.dart:738:      final id = await seedAt('paid', rec: 1000);
> packages\lib_core\test\repositories\project_repo_test.dart:739:      await repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:740:        id,
  packages\lib_core\test\repositories\project_repo_test.dart:741:        const ProjectOperatorPatch(state: 
ProjectState.delivering),
  packages\lib_core\test\repositories\project_repo_test.dart:742:      );
  packages\lib_core\test\repositories\project_repo_test.dart:743:      final data = (await 
projectsCol.doc(id).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:748:        () async {
  packages\lib_core\test\repositories\project_repo_test.dart:749:      final id = await seedAt('committed');
> packages\lib_core\test\repositories\project_repo_test.dart:750:      await repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:751:        id,
  packages\lib_core\test\repositories\project_repo_test.dart:752:        const 
ProjectOperatorPatch(customerDisplayName: 'Sunita ji'),
  packages\lib_core\test\repositories\project_repo_test.dart:753:      );
  packages\lib_core\test\repositories\project_repo_test.dart:754:      final data = (await 
projectsCol.doc(id).get()).data()!;
  packages\lib_core\test\cross_tenant_integrity_test.dart:197:        const patch = ProjectCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:198:          occasion: 'shaadi',
> packages\lib_core\test\cross_tenant_integrity_test.dart:199:          unreadCountForCustomer: 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:200:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:201:        final map = patch.toFirestoreMap();
> packages\lib_core\test\cross_tenant_integrity_test.dart:202:        expect(map.keys, containsAll(['occasion', 
'unreadCountForCustomer']));
  packages\lib_core\test\cross_tenant_integrity_test.dart:203:        // Must NOT emit operator or system fields.
  packages\lib_core\test\cross_tenant_integrity_test.dart:204:        expect(map.keys, isNot(contains('state')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:205:        expect(map.keys, isNot(contains('totalAmount')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:206:        expect(map.keys, 
isNot(contains('amountReceivedByShop')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:368:          const ProjectCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:369:            occasion: 'shaadi',
> packages\lib_core\test\cross_tenant_integrity_test.dart:370:            unreadCountForCustomer: 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:371:          ),
  packages\lib_core\test\cross_tenant_integrity_test.dart:372:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:373:
  packages\lib_core\test\cross_tenant_integrity_test.dart:374:        final snap = await fakeFirestore



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages/lib_core/lib/src/models/project.dart,packages/lib_core/lib/src/repositories/project_repo.dart,apps/**/*.dart -Pattern \"lastMessageAt|lastMessagePreview|orderBy\\('lastMessageAt|updatedAt\" -Context 2,4" in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:

  packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
  packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
> packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:56:///
  packages\lib_core\lib\src\models\project.dart:57:/// Enforcement is at compile-time via the three sealed-union patch 
classes
  packages\lib_core\lib\src\models\project.dart:58:/// in `project_patch.dart`. Repository methods accept ONLY typed 
patches,
  packages\lib_core\lib\src\models\project.dart:123:    /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.dart:124:    /// Project list rendering without an extra read.
> packages\lib_core\lib\src\models\project.dart:125:    String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.dart:126:
  packages\lib_core\lib\src\models\project.dart:127:    /// System-owned. Monotonically advances via transactional get 
+ set in
  packages\lib_core\lib\src\models\project.dart:128:    /// the new-message Cloud Function (SAD §9 invariant #3).
> packages\lib_core\lib\src\models\project.dart:129:    DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.dart:130:
  packages\lib_core\lib\src\models\project.dart:131:    /// System-owned. Server timestamp on every write regardless 
of actor.
> packages\lib_core\lib\src\models\project.dart:132:    DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.dart:133:
  packages\lib_core\lib\src\models\project.dart:134:    // ---- Timestamps (immutable after create) ----
  packages\lib_core\lib\src\models\project.dart:135:    required DateTime createdAt,
  packages\lib_core\lib\src\models\project.dart:136:  }) = _Project;
  packages\lib_core\lib\src\repositories\project_repo.dart:117:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:118:    }
> packages\lib_core\lib\src\repositories\project_repo.dart:119:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:120:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:121:        .doc(projectId)
  packages\lib_core\lib\src\repositories\project_repo.dart:122:        .set(map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:123:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:166:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:167:    }
> packages\lib_core\lib\src\repositories\project_repo.dart:168:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:169:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:170:        .doc(projectId)
  packages\lib_core\lib\src\repositories\project_repo.dart:171:        .set(map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:172:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:181:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:182:    if (map.isEmpty) return;
> packages\lib_core\lib\src\repositories\project_repo.dart:183:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:184:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:185:        .doc(projectId)
  packages\lib_core\lib\src\repositories\project_repo.dart:186:        .set(map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:187:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:236:      final map = patch.toFirestoreMap(totalAmount: 
totalAmount);
  packages\lib_core\lib\src\repositories\project_repo.dart:237:      map['paidAt'] = FieldValue.serverTimestamp();
> packages\lib_core\lib\src\repositories\project_repo.dart:238:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:239:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:240:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:241:    _log.info('operator mark-paid: projectId=$projectId 
'
  packages\lib_core\lib\src\repositories\project_repo.dart:242:        'method=${patch.paymentMethod}');
  packages\lib_core\lib\src\repositories\project_repo.dart:287:        map['deliveredAt'] = 
FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:288:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:289:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:290:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:291:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:292:    _log.info('operator close: projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:293:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:358:
  packages\lib_core\lib\src\repositories\project_repo.dart:359:      final revertMap = patch.toFirestoreMap();
> packages\lib_core\lib\src\repositories\project_repo.dart:360:      revertMap['updatedAt'] = 
FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:361:      txn.set(ref, revertMap, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:362:
  packages\lib_core\lib\src\repositories\project_repo.dart:363:      txn.set(auditRef, <String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:364:        'auditId': auditRef.id,
  packages\lib_core\lib\src\repositories\project_repo.dart:398:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:399:      final map = patch.toFirestoreMap();
> packages\lib_core\lib\src\repositories\project_repo.dart:400:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:401:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:402:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:403:    _log.info('customer COD tag applied (state stays 
committed): $projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:404:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:424:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:425:      final map = patch.toFirestoreMap();
> packages\lib_core\lib\src\repositories\project_repo.dart:426:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:427:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:428:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:429:    _log.info('customer bank transfer patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:430:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:460:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:461:      final map = patch.toFirestoreMap();
> packages\lib_core\lib\src\repositories\project_repo.dart:462:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:463:      // Note: NO paidAt write here — payment is not 
confirmed yet.
  packages\lib_core\lib\src\repositories\project_repo.dart:464:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:465:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:466:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:536:      final map = patch.toFirestoreMap(totalAmount: 
totalAmount);
  packages\lib_core\lib\src\repositories\project_repo.dart:537:      map['committedAt'] = FieldValue.serverTimestamp();
> packages\lib_core\lib\src\repositories\project_repo.dart:538:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:539:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:540:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:541:    _log.info('customer commit patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:542:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:570:      'createdAt': FieldValue.serverTimestamp(),
> packages\lib_core\lib\src\repositories\project_repo.dart:571:      'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:572:    };
  packages\lib_core\lib\src\repositories\project_repo.dart:573:    await 
_projectsCollection().doc(projectId).set(data);
  packages\lib_core\lib\src\repositories\project_repo.dart:574:    _log.info('createDraft: projectId=$projectId 
totalAmount=$totalAmount');
  packages\lib_core\lib\src\repositories\project_repo.dart:575:    return projectId;
  packages\lib_core\lib\src\repositories\project_repo.dart:602:        'lineItems': items.map((e) => 
e.toJson()).toList(),
  packages\lib_core\lib\src\repositories\project_repo.dart:603:        'totalAmount': totalAmount,
> packages\lib_core\lib\src\repositories\project_repo.dart:604:        'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:605:      });
  packages\lib_core\lib\src\repositories\project_repo.dart:606:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:607:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:608:      'applyCustomerDraftLineItemPatch: 
projectId=$projectId '
  packages\lib_core\lib\src\repositories\project_repo.dart:687:        'totalAmount': total,
  packages\lib_core\lib\src\repositories\project_repo.dart:688:        'state': 'negotiating',
> packages\lib_core\lib\src\repositories\project_repo.dart:689:        'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:690:      });
  packages\lib_core\lib\src\repositories\project_repo.dart:691:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:692:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:693:      'applyCustomerPriceAcceptancePatch: 
projectId=$projectId '
  packages\lib_core\lib\src\repositories\project_repo.dart:730:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:731:      final map = patch.toFirestoreMap();
> packages\lib_core\lib\src\repositories\project_repo.dart:732:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:733:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:734:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:735:    _log.info('customer cancel patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:736:  }



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Test-Path functions/node_modules/firebase-functions/lib/v2/providers/firestore.d.ts; if (Test-Path functions/node_modules/firebase-functions/lib/v2/providers/firestore.d.ts) { Select-String -Path functions/node_modules/firebase-functions/lib/v2/providers/firestore.d.ts -Pattern \"export.*QueryDocumentSnapshot|interface QueryDocumentSnapshot|type QueryDocumentSnapshot|FirestoreEvent\" -Context 1,2 } else { Write-Output 'no node_modules' }" in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:
True

  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:9:/** A Firestore QueryDocumentSnapshot */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:10:export type QueryDocumentSnapshot = 
firestore.QueryDocumentSnapshot;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:11:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:12: * AuthType defines the possible values 
for the authType field in a Firestore event with auth context.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:20:/** A CloudEvent that contains a 
DocumentSnapshot or a Change<DocumentSnapshot> */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:21:export interface FirestoreEvent<T, 
Params = Record<string, string>> extends CloudEvent<T> {
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:22:    /** The location of the Firestore 
instance */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:23:    location: string;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:37:}
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:38:export interface FirestoreAuthEvent<T, 
Params = Record<string, string>> extends FirestoreEvent<T, Params> {
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:39:    /** The type of principal that 
triggered the event */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:40:    authType: AuthType;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:58: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:59:export declare function 
onDocumentWritten<Document extends string>(document: Document, handler: (event: 
FirestoreEvent<Change<DocumentSnapshot> | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreEvent<Change<DocumentSnapshot> | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:60:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:61: * Event handler that triggers when a 
document is created, updated, or deleted in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:65: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:66:export declare function 
onDocumentWritten<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreEvent<Change<DocumentSnapshot> | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreEvent<Change<DocumentSnapshot> | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:67:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:68: * Event handler that triggers when a 
document is created, updated, or deleted in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:88: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:89:export declare function 
onDocumentCreated<Document extends string>(document: Document, handler: (event: FirestoreEvent<QueryDocumentSnapshot | 
undefined, ParamsOf<Document>>) => any | Promise<any>): CloudFunction<FirestoreEvent<QueryDocumentSnapshot | 
undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:90:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:91: * Event handler that triggers when a 
document is created in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:95: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:96:export declare function 
onDocumentCreated<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:97:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:98: * Event handler that triggers when a 
document is created in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:103: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:104:export declare function 
onDocumentCreatedWithAuthContext<Document extends string>(document: Document, handler: (event: 
FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:105:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:106: * Event handler that triggers when a 
document is created in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:111: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:112:export declare function 
onDocumentCreatedWithAuthContext<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:113:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:114: * Event handler that triggers when a 
document is updated in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:118: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:119:export declare function 
onDocumentUpdated<Document extends string>(document: Document, handler: (event: 
FirestoreEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:120:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:121: * Event handler that triggers when a 
document is updated in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:125: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:126:export declare function 
onDocumentUpdated<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:127:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:128: * Event handler that triggers when a 
document is updated in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:133: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:134:export declare function 
onDocumentUpdatedWithAuthContext<Document extends string>(document: Document, handler: (event: 
FirestoreAuthEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreAuthEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:135:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:136: * Event handler that triggers when a 
document is updated in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:141: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:142:export declare function 
onDocumentUpdatedWithAuthContext<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreAuthEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreAuthEvent<Change<QueryDocumentSnapshot> | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:143:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:144: * Event handler that triggers when a 
document is deleted in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:148: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:149:export declare function 
onDocumentDeleted<Document extends string>(document: Document, handler: (event: FirestoreEvent<QueryDocumentSnapshot | 
undefined, ParamsOf<Document>>) => any | Promise<any>): CloudFunction<FirestoreEvent<QueryDocumentSnapshot | 
undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:150:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:151: * Event handler that triggers when a 
document is deleted in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:155: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:156:export declare function 
onDocumentDeleted<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:157:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:158: * Event handler that triggers when a 
document is deleted in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:163: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:164:export declare function 
onDocumentDeletedWithAuthContext<Document extends string>(document: Document, handler: (event: 
FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:165:/**
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:166: * Event handler that triggers when a 
document is deleted in Firestore.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:171: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:172:export declare function 
onDocumentDeletedWithAuthContext<Document extends string>(opts: DocumentOptions<Document>, handler: (event: 
FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>) => any | Promise<any>): 
CloudFunction<FirestoreAuthEvent<QueryDocumentSnapshot | undefined, ParamsOf<Document>>>;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand update_message_preview.test.ts' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2015ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand update_message_preview.test.ts

PASS test/update_message_preview.test.ts
  updateMessagePreview — derivePreview pure helper
    √ text type returns first 80 chars; longer text gets ellipsis (1 ms)
    √ voice_note returns the canonical Hindi label
    √ price_proposal formats price with INR locale (9 ms)
    √ price_proposal without proposedPrice returns the bare label
    √ system type uses textBody like text type
    √ empty text falls back to default Hindi placeholder
  updateMessagePreview — handleMessageCreate
    √ customer message (authorUid == thread.customerUid) → unreadCountForShopkeeper += 1 (1 ms)
    √ operator message (authorUid != thread.customerUid) → unreadCountForCustomer += 1
    √ r2 (Codex r2 #1) — price-acceptance flow with authorRole="system" but customer authorUid → routed to shopkeeper unread
    √ voice_note preview is the canonical Hindi label
    √ system message preview falls back to textBody
    √ price_proposal preview formats with INR locale
    √ cross-tenant safety: writes target the event shopId, not other shops
    √ r1 (Codex r1 #1) — chatThread parent missing → return early, no batch commit, warn logged
    √ r1 — project doc missing (thread exists) → batch.commit rejects, function swallows NOT_FOUND
    √ missing authorUid → preview written, no unread increment, warn logged (1 ms)
    √ thread missing customerUid → preview written, no unread increment, warn logged

Test Suites: 1 passed, 1 total
Tests:       17 passed, 17 total
Snapshots:   0 total
Time:        1.009 s
Ran all test suites matching /update_message_preview.test.ts/i.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1631ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions/src/update_message_preview.ts | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 446ms:
   1: // =============================================================================
   2: // updateMessagePreview â€” Phase 7 chat preview Cloud Function migration.
   3: //
   4: // Firestore-trigger CF on
   5: //   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
   6: // that:
   7: //   1. Derives a message preview by message type (text / voice_note /
   8: //      system / price_proposal).
   9: //   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
  10: //      and the chatThread doc in one batch.
  11: //   3. Increments the recipient-side unread counter on the chatThread doc:
  12: //        - authorRole == 'customer' â†’ unreadCountForShopkeeper += 1
  13: //        - authorRole in {bhaiya, beta, munshi} â†’ unreadCountForCustomer += 1
  14: //        - unknown / missing authorRole â†’ log warning, do not increment.
  15: //
  16: // **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
  17: // at-least-once. The preview field writes are last-write-wins â€” safe to
  18: // retry. The unread-count increment is NOT idempotent â€” a retry will
  19: // double-increment. Phase 7 explicitly accepts this best-effort behavior
  20: // because either side opening the chat thread resets the count via the
  21: // existing ChatThreadParticipantPatch flow. Real idempotency (a
  22: // processed-events marker doc + transactional create) is queued for
  23: // Phase 9+.
  24: //
  25: // **Preview ordering caveat (Codex r1 #2 â€” accepted, queued for Phase 9+):**
  26: // Under concurrent or retried events, an older message's CF can run AFTER
  27: // a newer message's CF and overwrite the newer preview / lastMessageAt
  28: // values. The plan accepts this best-effort behavior because it self-heals
  29: // on the next message (the next CF call writes the actual newest preview).
  30: // Real ordering guarantees require a transactional read of stored
  31: // lastMessageAt + compare with message.sentAt before write â€” same Phase
  32: // 9+ slice as the idempotency marker.
  33: //
  34: // **Parent existence (Codex r1 #1 â€” fixed):** uses batch.update (NOT
  35: // batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
  36: // fails with NOT_FOUND if the parent doc does not exist, which is caught
  37: // and logged as a warn. Without this, set+merge would CREATE a malformed
  38: // chatThread doc (preview/unread fields only, no customerUid / shopId /
  39: // projectId), causing customer reads to be denied permanently.
  40: //
  41: // **Trusted unread routing (Codex r2 #1 â€” fixed):** the recipient-side
  42: // unread field is derived by comparing the trust-bound authorUid (the
  43: // message-create rule binds `request.resource.data.authorUid ==
  44: // request.auth.uid` per firestore.rules:784) with the parent thread's
  45: // `customerUid`. The previous form used the message's `authorRole` field,
  46: // which is NOT securely bound by the message-create rule and which the
  47: // price-acceptance flow legitimately writes as `'system'` with the
  48: // customer's authorUid â€” both cases would have routed the unread to the
  49: // wrong side. The new derivation is symmetric: authorUid == customerUid
  50: // â†’ customer message â†’ shopkeeper unread; otherwise â†’ operator message
  51: // â†’ customer unread.
  52: //
  53: // **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
  54: // packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
  55: // of the rules included a phantom `unreadCountForOperator` field with no
  56: // model attribute; cleanup of that residue is queued separately.
  57: //
  58: // Phase 7 deploy ordering (CRITICAL):
  59: //   PR 7a: this CF + tests + index export (deploy + verify on staging)
  60: //   PR 7b: remove the existing client-side write in
  61: //          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
  62: //   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
  63: //          allowlist in firestore.rules
  64: // 7a â†’ 7b â†’ 7c. Each as its own PR with its own Codex review.
  65: // =============================================================================
  66: 
  67: import * as admin from 'firebase-admin';
  68: import {
  69:   FirestoreEvent,
  70:   onDocumentCreated,
  71:   QueryDocumentSnapshot,
  72: } from 'firebase-functions/v2/firestore';
  73: import { logger } from 'firebase-functions/v2';
  74: 
  75: const PREVIEW_MAX_CHARS = 80;
  76: 
  77: type MessageEvent = FirestoreEvent<
  78:   QueryDocumentSnapshot | undefined,
  79:   { shopId: string; threadId: string; messageId: string }
  80: >;
  81: 
  82: /// Pure helper â€” exposed for unit testing.
  83: export function derivePreview(message: Record<string, unknown>): string {
  84:   const type = message.type as string | undefined;
  85:   switch (type) {
  86:     case 'voice_note':
  87:       return 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ';
  88:     case 'price_proposal': {
  89:       const price = message.proposedPrice as number | undefined;
  90:       return price != null
  91:         ? `à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ: â‚¹${price.toLocaleString('en-IN')}`
  92:         : 'à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ';
  93:     }
  94:     case 'text':
  95:     case 'system':
  96:     default: {
  97:       const text = (message.textBody as string | undefined) ?? '';
  98:       if (text.length > PREVIEW_MAX_CHARS) {
  99:         return `${text.substring(0, PREVIEW_MAX_CHARS)}â€¦`;
 100:       }
 101:       return text || 'à¤¨à¤¯à¤¾ à¤¸à¤‚à¤¦à¥‡à¤¶';
 102:     }
 103:   }
 104: }
 105: 
 106: /// Exported for unit testing â€” allows the test suite to invoke the handler
 107: /// directly with a mocked admin.firestore() and a constructed event.
 108: export async function handleMessageCreate(event: MessageEvent): Promise<void> {
 109:   const snap = event.data;
 110:   if (!snap) {
 111:     logger.warn('updateMessagePreview: no snapshot in event');
 112:     return;
 113:   }
 114:   const message = snap.data();
 115:   const { shopId, threadId, messageId } = event.params;
 116: 
 117:   const preview = derivePreview(message);
 118:   // Trust anchor: rule layer binds `request.resource.data.authorUid ==
 119:   // request.auth.uid` on message create (firestore.rules:784).
 120:   const authorUid = message.authorUid as string | undefined;
 121: 
 122:   const db = admin.firestore();
 123:   const shopRef = db.collection('shops').doc(shopId);
 124:   // threadId == projectId (1:1 chat per project per PRD P2.4).
 125:   const projectRef = shopRef.collection('projects').doc(threadId);
 126:   const threadRef = shopRef.collection('chatThreads').doc(threadId);
 127: 
 128:   // Pre-batch read of the chatThread doc, for two reasons:
 129:   //   (a) Verify it exists â€” Codex Phase 7a r1 #1. If the thread parent
 130:   //       is absent, return early so we don't even try to write a preview
 131:   //       (the batch.update on a missing parent would NOT_FOUND below
 132:   //       anyway, but reading first lets us also guard the project doc
 133:   //       which lives under the same conceptual session).
 134:   //   (b) Read the trusted `customerUid` for unread routing â€” Codex
 135:   //       Phase 7a r2 #1. Compared against the message's authorUid to
 136:   //       decide which side's unread counter to increment.
 137:   const threadSnap = await threadRef.get();
 138:   if (!threadSnap.exists) {
 139:     logger.warn(
 140:       'updateMessagePreview: chatThread parent missing, skipping',
 141:       { shopId, threadId, messageId },
 142:     );
 143:     return;
 144:   }
 145:   const threadCustomerUid = threadSnap.data()?.customerUid as
 146:     | string
 147:     | undefined;
 148: 
 149:   // Recipient-side unread routing â€” derived from the rule-bound authorUid
 150:   // and the parent thread's customerUid (trusted comparison). authorRole
 151:   // is intentionally ignored; see the doc-comment above.
 152:   let unreadField:
 153:     | 'unreadCountForShopkeeper'
 154:     | 'unreadCountForCustomer'
 155:     | null = null;
 156:   if (authorUid && threadCustomerUid) {
 157:     if (authorUid === threadCustomerUid) {
 158:       // Customer wrote the message â€” shopkeeper-side unread increments.
 159:       unreadField = 'unreadCountForShopkeeper';
 160:     } else {
 161:       // Anyone other than the thread's customer (operator) â€” customer-side.
 162:       unreadField = 'unreadCountForCustomer';
 163:     }
 164:   } else {
 165:     logger.warn(
 166:       'updateMessagePreview: cannot derive unread field â€” authorUid or thread.customerUid missing',
 167:       {
 168:         shopId,
 169:         threadId,
 170:         messageId,
 171:         authorUidPresent: authorUid != null,
 172:         threadCustomerUidPresent: threadCustomerUid != null,
 173:       },
 174:     );
 175:   }
 176: 
 177:   const batch = db.batch();
 178:   const now = admin.firestore.FieldValue.serverTimestamp();
 179: 
 180:   // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails with
 181:   // NOT_FOUND if the parent doc does not exist, which we catch below. set
 182:   // with merge:true would silently CREATE a malformed parent doc.
 183:   batch.update(projectRef, {
 184:     lastMessagePreview: preview,
 185:     lastMessageAt: now,
 186:     updatedAt: now,
 187:   });
 188: 
 189:   const threadUpdate: Record<string, unknown> = {
 190:     lastMessagePreview: preview,
 191:     lastMessageAt: now,
 192:     updatedAt: now,
 193:   };
 194:   if (unreadField !== null) {
 195:     // NOT idempotent under at-least-once retry. See doc-comment.
 196:     threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
 197:   }
 198:   batch.update(threadRef, threadUpdate);
 199: 
 200:   try {
 201:     await batch.commit();
 202:   } catch (err: unknown) {
 203:     // Firestore Admin SDK rejects batch.update on a missing doc with a
 204:     // NOT_FOUND-class error. Treat as a defensive skip: the message is
 205:     // already written to the messages subcollection, but a parent /projects
 206:     // or /chatThreads doc is absent (typically because an operator wrote
 207:     // the first message before the customer-app created the chatThread).
 208:     // Logging warn (not error) keeps the function's success rate dashboards
 209:     // clean; the per-shop missing-parent rate should be the actual signal.
 210:     if (isNotFoundError(err)) {
 211:       logger.warn(
 212:         'updateMessagePreview: parent doc missing, skipping preview update',
 213:         {
 214:           shopId,
 215:           threadId,
 216:           messageId,
 217:           authorUid,
 218:           error: errorMessage(err),
 219:         },
 220:       );
 221:       return;
 222:     }
 223:     throw err;
 224:   }
 225:   logger.info('updateMessagePreview: applied', {
 226:     shopId,
 227:     threadId,
 228:     messageId,
 229:     unreadField,
 230:   });
 231: }
 232: 
 233: function isNotFoundError(err: unknown): boolean {
 234:   if (typeof err !== 'object' || err === null) return false;
 235:   const code = (err as { code?: unknown }).code;
 236:   if (code === 5 || code === 'NOT_FOUND') return true;
 237:   const message = (err as { message?: unknown }).message;
 238:   if (typeof message === 'string' && /NOT_FOUND|No document to update/i.test(message)) {
 239:     return true;
 240:   }
 241:   return false;
 242: }
 243: 
 244: function errorMessage(err: unknown): string {
 245:   if (err instanceof Error) return err.message;
 246:   if (typeof err === 'object' && err !== null) {
 247:     const m = (err as { message?: unknown }).message;
 248:     if (typeof m === 'string') return m;
 249:   }
 250:   return String(err);
 251: }
 252: 
 253: export const updateMessagePreview = onDocumentCreated(
 254:   {
 255:     region: 'asia-south1',
 256:     document: 'shops/{shopId}/chatThreads/{threadId}/messages/{messageId}',
 257:     memory: '256MiB',
 258:     timeoutSeconds: 30,
 259:   },
 260:   handleMessageCreate,
 261: );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart,*.ts -Path apps,packages,functions | Select-String -Pattern \"authorRole': 'system'|authorRole\\\": \\\"system\\\"|authorRole.*system|type': 'system'|type\\\": \\\"system\\\"\" -Context 3,5" in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:17:27.826447Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
The string is missing the terminator: '.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

 exited 1 in 392ms:
The string is missing the terminator: '.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart,*.ts -Path apps,packages,functions | Select-String -Pattern "authorRole.*system","type.*system" -CaseSensitive:$false -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 4622ms:

  apps\customer_app\lib\features\chat\chat_controller.dart:351:          'projectId': _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:352:          'authorUid': user.uid,
> apps\customer_app\lib\features\chat\chat_controller.dart:353:          'authorRole': 'system',
> apps\customer_app\lib\features\chat\chat_controller.dart:354:          'type': 'system',
  apps\customer_app\lib\features\chat\chat_controller.dart:355:          'sentAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\chat\chat_controller.dart:356:          // Hindi source-of-truth for system messages 
(persisted in Firestore,
  apps\customer_app\lib\features\chat\chat_controller.dart:357:          // not locale-switched at render time).
  apps\customer_app\lib\features\chat\chat_controller.dart:358:          'textBody':
  apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:23: * currently no way to disable this 
otherwise while keeping the rest of telemetry enabled.
  apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:24: */
> apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:25:export type SystemInfo = {
  apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:26:    systemPlatform: NodeJS.Platform;
  apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:27:    systemRelease: string;
  apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:28:    systemArchitecture: string;
  apps\marketing_site\node_modules\@astrojs\telemetry\dist\system-info.d.ts:29:    astroVersion: string;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:317:    );
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:318:    /* This needs to happen before the emitter is 
used. Unfortunately we can't
> apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:319:     * enforce this with the type system. We need 
to construct this emitter
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:320:     * before calling the 
CallInvocationTransformer, and we need to create the
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:321:     * call after that. */
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:322:    emitter.call = call;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:323:    let responseMessage: ResponseType | null = null;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:450:    );
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:451:    /* This needs to happen before the emitter is 
used. Unfortunately we can't
> apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:452:     * enforce this with the type system. We need 
to construct this emitter
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:453:     * before calling the 
CallInvocationTransformer, and we need to create the
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:454:     * call after that. */
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:455:    emitter.call = call;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:456:    let responseMessage: ResponseType | null = null;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:588:    );
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:589:    /* This needs to happen before the emitter is 
used. Unfortunately we can't
> apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:590:     * enforce this with the type system. We need 
to construct this emitter
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:591:     * before calling the 
CallInvocationTransformer, and we need to create the
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:592:     * call after that. */
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:593:    stream.call = call;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:594:    let receivedStatus = false;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:683:    );
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:684:    /* This needs to happen before the emitter is 
used. Unfortunately we can't
> apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:685:     * enforce this with the type system. We need 
to construct this emitter
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:686:     * before calling the 
CallInvocationTransformer, and we need to create the
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:687:     * call after that. */
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:688:    stream.call = call;
  apps\marketing_site\node_modules\@grpc\grpc-js\src\client.ts:689:    let receivedStatus = false;
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:13:    (filepath: string): string[];
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:14:}
> apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:15:export declare type FileSystemAdapter = 
fsStat.FileSystemAdapter & {
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:16:    readdir: ReaddirAsynchronousMethod;
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:17:    readdirSync: 
ReaddirSynchronousMethod;
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:18:};
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\adapters\fs.d.ts:19:export declare const 
FILE_SYSTEM_ADAPTER: FileSystemAdapter;
> apps\marketing_site\node_modules\@nodelib\fs.scandir\out\index.d.ts:1:import type { FileSystemAdapter, 
ReaddirAsynchronousMethod, ReaddirSynchronousMethod } from './adapters/fs';
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\index.d.ts:2:import * as async from './providers/async';
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\index.d.ts:3:import Settings, { Options } from './settings';
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\index.d.ts:4:import type { Dirent, Entry } from './types';
  apps\marketing_site\node_modules\@nodelib\fs.scandir\out\index.d.ts:5:declare type AsyncCallback = 
async.AsyncCallback;
> apps\marketing_site\node_modules\@nodelib\fs.stat\out\index.d.ts:1:import type { FileSystemAdapter, 
StatAsynchronousMethod, StatSynchronousMethod } from './adapters/fs';
  apps\marketing_site\node_modules\@nodelib\fs.stat\out\index.d.ts:2:import * as async from './providers/async';
  apps\marketing_site\node_modules\@nodelib\fs.stat\out\index.d.ts:3:import Settings, { Options } from './settings';
  apps\marketing_site\node_modules\@nodelib\fs.stat\out\index.d.ts:4:import type { Stats } from './types';
  apps\marketing_site\node_modules\@nodelib\fs.stat\out\index.d.ts:5:declare type AsyncCallback = async.AsyncCallback;
  apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:1:/// <reference types="node" />
  apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:2:import type { Readable } from 'stream';
> apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:3:import type { Dirent, FileSystemAdapter } from 
'@nodelib/fs.scandir';
  apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:4:import { AsyncCallback } from './providers/async';
  apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:5:import Settings, { DeepFilterFunction, 
EntryFilterFunction, ErrorFilterFunction, Options } from './settings';
  apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:6:import type { Entry } from './types';
  apps\marketing_site\node_modules\@nodelib\fs.walk\out\index.d.ts:7:declare function walk(directory: string, 
callback: AsyncCallback): void;
  apps\marketing_site\node_modules\@types\hast\index.d.ts:196:
  apps\marketing_site\node_modules\@types\hast\index.d.ts:197:/**
> apps\marketing_site\node_modules\@types\hast\index.d.ts:198: * Info associated with hast doctypes by the ecosystem.
  apps\marketing_site\node_modules\@types\hast\index.d.ts:199: */
  apps\marketing_site\node_modules\@types\hast\index.d.ts:200:export interface DoctypeData extends Data {}
  apps\marketing_site\node_modules\@types\hast\index.d.ts:201:
  apps\marketing_site\node_modules\@types\hast\index.d.ts:202:/**
  apps\marketing_site\node_modules\@types\node\console.d.ts:94:             *
  apps\marketing_site\node_modules\@types\node\console.d.ts:95:             * The specific operation of 
`console.clear()` can vary across operating systems
> apps\marketing_site\node_modules\@types\node\console.d.ts:96:             * and terminal types. For most Linux 
operating systems, `console.clear()` operates similarly to the `clear` shell command. On Windows, `console.clear()` 
will clear only the output in the
  apps\marketing_site\node_modules\@types\node\console.d.ts:97:             * current terminal viewport for the Node.js
  apps\marketing_site\node_modules\@types\node\console.d.ts:98:             * binary.
  apps\marketing_site\node_modules\@types\node\console.d.ts:99:             * @since v8.3.0
  apps\marketing_site\node_modules\@types\node\console.d.ts:100:             */
  apps\marketing_site\node_modules\@types\node\dns.d.ts:49:    // Supported getaddrinfo flags.
  apps\marketing_site\node_modules\@types\node\dns.d.ts:50:    /**
> apps\marketing_site\node_modules\@types\node\dns.d.ts:51:     * Limits returned address types to the types of 
non-loopback addresses configured on the system. For example, IPv4 addresses are
  apps\marketing_site\node_modules\@types\node\dns.d.ts:52:     * only returned if the current system has at least one 
IPv4 address configured.
  apps\marketing_site\node_modules\@types\node\dns.d.ts:53:     */
  apps\marketing_site\node_modules\@types\node\dns.d.ts:54:    export const ADDRCONFIG: number;
  apps\marketing_site\node_modules\@types\node\dns.d.ts:55:    /**
  apps\marketing_site\node_modules\@types\node\fs.d.ts:136:    }
  apps\marketing_site\node_modules\@types\node\fs.d.ts:137:    export interface StatsFsBase<T> {
> apps\marketing_site\node_modules\@types\node\fs.d.ts:138:        /** Type of file system. */
  apps\marketing_site\node_modules\@types\node\fs.d.ts:139:        type: T;
  apps\marketing_site\node_modules\@types\node\fs.d.ts:140:        /**  Optimal transfer block size. */
  apps\marketing_site\node_modules\@types\node\fs.d.ts:141:        bsize: T;
  apps\marketing_site\node_modules\@types\node\fs.d.ts:142:        /**  Total data blocks in file system. */
  apps\marketing_site\node_modules\@types\node\tls.d.ts:1219:     * if the same certificate is repeatedly stored in 
multiple sources.
  apps\marketing_site\node_modules\@types\node\tls.d.ts:1220:     */
> apps\marketing_site\node_modules\@types\node\tls.d.ts:1221:    function getCACertificates(type?: "default" | 
"system" | "bundled" | "extra"): string[];
  apps\marketing_site\node_modules\@types\node\tls.d.ts:1222:    /**
  apps\marketing_site\node_modules\@types\node\tls.d.ts:1223:     * Returns an array with the names of the supported 
TLS ciphers. The names are
  apps\marketing_site\node_modules\@types\node\tls.d.ts:1224:     * lower-case for historical reasons, but must be 
uppercased to be used in
  apps\marketing_site\node_modules\@types\node\tls.d.ts:1225:     * the `ciphers` option of `{@link 
createSecureContext}`.
  apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:1:import nodeFs from 'node:fs';
  apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:2:import type * as vite from 'vite';
> apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:3:type NodeFileSystemModule = 
typeof nodeFs;
  apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:4:export interface 
LoadFallbackPluginParams {
  apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:5:    fs?: NodeFileSystemModule;
  apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:6:    root: URL;
  apps\marketing_site\node_modules\astro\dist\vite-plugin-load-fallback\index.d.ts:7:}
  apps\marketing_site\node_modules\fast-glob\out\types\index.d.ts:29:    strictSlashes?: boolean;
  apps\marketing_site\node_modules\fast-glob\out\types\index.d.ts:30:};
> apps\marketing_site\node_modules\fast-glob\out\types\index.d.ts:31:export type FileSystemAdapter = 
fsWalk.FileSystemAdapter;
  apps\marketing_site\node_modules\fast-glob\out\index.d.ts:17:    type Task = taskManager.Task;
  apps\marketing_site\node_modules\fast-glob\out\index.d.ts:18:    type Pattern = PatternInternal;
> apps\marketing_site\node_modules\fast-glob\out\index.d.ts:19:    type FileSystemAdapter = FileSystemAdapterInternal;
  apps\marketing_site\node_modules\fast-glob\out\index.d.ts:20:    const glob: typeof FastGlob;
  apps\marketing_site\node_modules\fast-glob\out\index.d.ts:21:    const globSync: typeof sync;
  apps\marketing_site\node_modules\fast-glob\out\index.d.ts:22:    const globStream: typeof stream;
  apps\marketing_site\node_modules\fast-glob\out\index.d.ts:23:    const async: typeof FastGlob;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:3:    let abruptClosingOfEmptyComment: 
ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:4:    let abruptDoctypePublicIdentifier: 
ErrorInfo;
> apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:5:    let abruptDoctypeSystemIdentifier: 
ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:6:    let 
absenceOfDigitsInNumericCharacterReference: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:7:    let cdataInHtmlContent: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:8:    let 
characterReferenceOutsideUnicodeRange: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:9:    let 
closingOfElementWithOpenChildElements: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:32:    let missingDoctypeName: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:33:    let missingDoctypePublicIdentifier: 
ErrorInfo;
> apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:34:    let missingDoctypeSystemIdentifier: 
ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:35:    let missingEndTagName: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:36:    let 
missingQuoteBeforeDoctypePublicIdentifier: ErrorInfo;
> apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:37:    let 
missingQuoteBeforeDoctypeSystemIdentifier: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:38:    let 
missingSemicolonAfterCharacterReference: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:39:    let 
missingWhitespaceAfterDoctypePublicKeyword: ErrorInfo;
> apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:40:    let 
missingWhitespaceAfterDoctypeSystemKeyword: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:41:    let missingWhitespaceBeforeDoctypeName: 
ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:42:    let missingWhitespaceBetweenAttributes: 
ErrorInfo;
> apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:43:    let 
missingWhitespaceBetweenDoctypePublicAndSystemIdentifiers: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:44:    let nestedComment: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:45:    let nestedNoscriptInHead: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:46:    let nonConformingDoctype: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:47:    let 
nonVoidHtmlElementStartTagWithTrailingSolidus: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:52:    let surrogateCharacterReference: 
ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:53:    let surrogateInInputStream: ErrorInfo;
> apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:54:    let 
unexpectedCharacterAfterDoctypeSystemIdentifier: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:55:    let unexpectedCharacterInAttributeName: 
ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:56:    let 
unexpectedCharacterInUnquotedAttributeValue: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:57:    let 
unexpectedEqualsSignBeforeAttributeName: ErrorInfo;
  apps\marketing_site\node_modules\hast-util-from-html\lib\errors.d.ts:58:    let unexpectedNullCharacter: ErrorInfo;
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:20:    unknownNamedCharacterReference = 
"unknown-named-character-reference",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:21:    
missingSemicolonAfterCharacterReference = "missing-semicolon-after-character-reference",
> apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:22:    
unexpectedCharacterAfterDoctypeSystemIdentifier = "unexpected-character-after-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:23:    
unexpectedCharacterInUnquotedAttributeValue = "unexpected-character-in-unquoted-attribute-value",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:24:    eofBeforeTagName = 
"eof-before-tag-name",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:25:    eofInTag = "eof-in-tag",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:26:    missingAttributeValue = 
"missing-attribute-value",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:27:    missingWhitespaceBetweenAttributes = 
"missing-whitespace-between-attributes",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:28:    
missingWhitespaceAfterDoctypePublicKeyword = "missing-whitespace-after-doctype-public-keyword",
> apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:29:    
missingWhitespaceBetweenDoctypePublicAndSystemIdentifiers = 
"missing-whitespace-between-doctype-public-and-system-identifiers",
> apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:30:    
missingWhitespaceAfterDoctypeSystemKeyword = "missing-whitespace-after-doctype-system-keyword",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:31:    
missingQuoteBeforeDoctypePublicIdentifier = "missing-quote-before-doctype-public-identifier",
> apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:32:    
missingQuoteBeforeDoctypeSystemIdentifier = "missing-quote-before-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:33:    missingDoctypePublicIdentifier = 
"missing-doctype-public-identifier",
> apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:34:    missingDoctypeSystemIdentifier = 
"missing-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:35:    abruptDoctypePublicIdentifier = 
"abrupt-doctype-public-identifier",
> apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:36:    abruptDoctypeSystemIdentifier = 
"abrupt-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:37:    cdataInHtmlContent = 
"cdata-in-html-content",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:38:    incorrectlyOpenedComment = 
"incorrectly-opened-comment",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:39:    eofInScriptHtmlCommentLikeText = 
"eof-in-script-html-comment-like-text",
  apps\marketing_site\node_modules\parse5\dist\cjs\common\error-codes.d.ts:40:    eofInDoctype = "eof-in-doctype",
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:65:    DOCTYPE_PUBLIC_IDENTIFIER_SINGLE_QUOTED 
= 59,
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:66:    AFTER_DOCTYPE_PUBLIC_IDENTIFIER = 60,
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:67:    
BETWEEN_DOCTYPE_PUBLIC_AND_SYSTEM_IDENTIFIERS = 61,
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:68:    AFTER_DOCTYPE_SYSTEM_KEYWORD = 62,
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:69:    BEFORE_DOCTYPE_SYSTEM_IDENTIFIER = 63,
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:70:    DOCTYPE_SYSTEM_IDENTIFIER_DOUBLE_QUOTED 
= 64,
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:71:    DOCTYPE_SYSTEM_IDENTIFIER_SINGLE_QUOTED 
= 65,
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:72:    AFTER_DOCTYPE_SYSTEM_IDENTIFIER = 66,
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:73:    BOGUS_DOCTYPE = 67,
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:74:    CDATA_SECTION = 68,
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:75:    CDATA_SECTION_BRACKET = 69,
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:76:    CDATA_SECTION_END = 70,
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:232:    protected 
_stateDoctypePublicIdentifierSingleQuoted(cp: number): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:233:    protected 
_stateAfterDoctypePublicIdentifier(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:234:    protected 
_stateBetweenDoctypePublicAndSystemIdentifiers(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:235:    protected 
_stateAfterDoctypeSystemKeyword(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:236:    protected 
_stateBeforeDoctypeSystemIdentifier(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:237:    protected 
_stateDoctypeSystemIdentifierDoubleQuoted(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:238:    protected 
_stateDoctypeSystemIdentifierSingleQuoted(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:239:    protected 
_stateAfterDoctypeSystemIdentifier(cp: number): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:240:    protected _stateBogusDoctype(cp: 
number): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:241:    protected _stateCdataSection(cp: 
number): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:242:    protected 
_stateCdataSectionBracket(cp: number): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tokenizer\index.d.ts:243:    protected _stateCdataSectionEnd(cp: 
number): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:73:    /** Document type public 
identifier. */
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:74:    publicId: string;
> apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:75:    /** Document type system 
identifier. */
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:76:    systemId: string;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:77:    /** Comment source code location 
info. Available if location info is enabled. */
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:78:    sourceCodeLocation?: Location | 
null;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\default.d.ts:79:}
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:107:    
getDocumentTypeNodePublicId(doctypeNode: T['documentType']): string;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:108:    /**
> apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:109:     * Returns the given document 
type node's system identifier.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:110:     *
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:111:     * @param doctypeNode - 
Document type node.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:112:     */
> apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:113:    
getDocumentTypeNodeSystemId(doctypeNode: T['documentType']): string;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:114:    /**
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:115:     * Returns the first child of 
the given node.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:116:     *
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:117:     * @param node - Node.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:212:    setDocumentMode(document: 
T['document'], mode: DOCUMENT_MODE): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:213:    /**
> apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:214:     * Sets the document type. If 
the `document` already contains a document type node, the `name`, `publicId` and `systemId`
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:215:     * properties of this node 
will be updated with the provided values. Otherwise, creates a new document type node
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:216:     * with the given properties 
and inserts it into the `document`.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:217:     *
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:218:     * @param document - Document 
node.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:219:     * @param name -  Document 
type name.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:220:     * @param publicId - Document 
type public identifier.
> apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:221:     * @param systemId - Document 
type system identifier.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:222:     */
> apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:223:    setDocumentType(document: 
T['document'], name: string, publicId: string, systemId: string): void;
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:224:    /**
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:225:     * Attaches source code 
location information to the node.
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:226:     *
  apps\marketing_site\node_modules\parse5\dist\cjs\tree-adapters\interface.d.ts:227:     * @param node - Node.
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:20:    unknownNamedCharacterReference = 
"unknown-named-character-reference",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:21:    missingSemicolonAfterCharacterReference 
= "missing-semicolon-after-character-reference",
> apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:22:    
unexpectedCharacterAfterDoctypeSystemIdentifier = "unexpected-character-after-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:23:    
unexpectedCharacterInUnquotedAttributeValue = "unexpected-character-in-unquoted-attribute-value",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:24:    eofBeforeTagName = "eof-before-tag-name",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:25:    eofInTag = "eof-in-tag",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:26:    missingAttributeValue = 
"missing-attribute-value",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:27:    missingWhitespaceBetweenAttributes = 
"missing-whitespace-between-attributes",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:28:    
missingWhitespaceAfterDoctypePublicKeyword = "missing-whitespace-after-doctype-public-keyword",
> apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:29:    
missingWhitespaceBetweenDoctypePublicAndSystemIdentifiers = 
"missing-whitespace-between-doctype-public-and-system-identifiers",
> apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:30:    
missingWhitespaceAfterDoctypeSystemKeyword = "missing-whitespace-after-doctype-system-keyword",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:31:    
missingQuoteBeforeDoctypePublicIdentifier = "missing-quote-before-doctype-public-identifier",
> apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:32:    
missingQuoteBeforeDoctypeSystemIdentifier = "missing-quote-before-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:33:    missingDoctypePublicIdentifier = 
"missing-doctype-public-identifier",
> apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:34:    missingDoctypeSystemIdentifier = 
"missing-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:35:    abruptDoctypePublicIdentifier = 
"abrupt-doctype-public-identifier",
> apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:36:    abruptDoctypeSystemIdentifier = 
"abrupt-doctype-system-identifier",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:37:    cdataInHtmlContent = 
"cdata-in-html-content",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:38:    incorrectlyOpenedComment = 
"incorrectly-opened-comment",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:39:    eofInScriptHtmlCommentLikeText = 
"eof-in-script-html-comment-like-text",
  apps\marketing_site\node_modules\parse5\dist\common\error-codes.d.ts:40:    eofInDoctype = "eof-in-doctype",
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:65:    DOCTYPE_PUBLIC_IDENTIFIER_SINGLE_QUOTED = 
59,
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:66:    AFTER_DOCTYPE_PUBLIC_IDENTIFIER = 60,
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:67:    
BETWEEN_DOCTYPE_PUBLIC_AND_SYSTEM_IDENTIFIERS = 61,
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:68:    AFTER_DOCTYPE_SYSTEM_KEYWORD = 62,
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:69:    BEFORE_DOCTYPE_SYSTEM_IDENTIFIER = 63,
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:70:    DOCTYPE_SYSTEM_IDENTIFIER_DOUBLE_QUOTED = 
64,
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:71:    DOCTYPE_SYSTEM_IDENTIFIER_SINGLE_QUOTED = 
65,
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:72:    AFTER_DOCTYPE_SYSTEM_IDENTIFIER = 66,
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:73:    BOGUS_DOCTYPE = 67,
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:74:    CDATA_SECTION = 68,
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:75:    CDATA_SECTION_BRACKET = 69,
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:76:    CDATA_SECTION_END = 70,
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:232:    protected 
_stateDoctypePublicIdentifierSingleQuoted(cp: number): void;
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:233:    protected 
_stateAfterDoctypePublicIdentifier(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:234:    protected 
_stateBetweenDoctypePublicAndSystemIdentifiers(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:235:    protected 
_stateAfterDoctypeSystemKeyword(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:236:    protected 
_stateBeforeDoctypeSystemIdentifier(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:237:    protected 
_stateDoctypeSystemIdentifierDoubleQuoted(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:238:    protected 
_stateDoctypeSystemIdentifierSingleQuoted(cp: number): void;
> apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:239:    protected 
_stateAfterDoctypeSystemIdentifier(cp: number): void;
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:240:    protected _stateBogusDoctype(cp: number): 
void;
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:241:    protected _stateCdataSection(cp: number): 
void;
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:242:    protected _stateCdataSectionBracket(cp: 
number): void;
  apps\marketing_site\node_modules\parse5\dist\tokenizer\index.d.ts:243:    protected _stateCdataSectionEnd(cp: 
number): void;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:73:    /** Document type public identifier. 
*/
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:74:    publicId: string;
> apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:75:    /** Document type system identifier. 
*/
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:76:    systemId: string;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:77:    /** Comment source code location 
info. Available if location info is enabled. */
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:78:    sourceCodeLocation?: Location | null;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\default.d.ts:79:}
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:107:    
getDocumentTypeNodePublicId(doctypeNode: T['documentType']): string;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:108:    /**
> apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:109:     * Returns the given document type 
node's system identifier.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:110:     *
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:111:     * @param doctypeNode - Document 
type node.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:112:     */
> apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:113:    
getDocumentTypeNodeSystemId(doctypeNode: T['documentType']): string;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:114:    /**
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:115:     * Returns the first child of the 
given node.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:116:     *
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:117:     * @param node - Node.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:212:    setDocumentMode(document: 
T['document'], mode: DOCUMENT_MODE): void;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:213:    /**
> apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:214:     * Sets the document type. If the 
`document` already contains a document type node, the `name`, `publicId` and `systemId`
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:215:     * properties of this node will be 
updated with the provided values. Otherwise, creates a new document type node
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:216:     * with the given properties and 
inserts it into the `document`.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:217:     *
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:218:     * @param document - Document node.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:219:     * @param name -  Document type 
name.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:220:     * @param publicId - Document type 
public identifier.
> apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:221:     * @param systemId - Document type 
system identifier.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:222:     */
> apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:223:    setDocumentType(document: 
T['document'], name: string, publicId: string, systemId: string): void;
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:224:    /**
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:225:     * Attaches source code location 
information to the node.
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:226:     *
  apps\marketing_site\node_modules\parse5\dist\tree-adapters\interface.d.ts:227:     * @param node - Node.
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:759:}
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:760:
> apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:761:export type InternalModuleFormat = 'amd' | 'cjs' | 'es' 
| 'iife' | 'system' | 'umd';
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:762:export type ImportAttributesKey = 'with' | 'assert';
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:763:
> apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:764:export type ModuleFormat = InternalModuleFormat | 
'commonjs' | 'esm' | 'module' | 'systemjs';
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:765:
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:766:type GeneratedCodePreset = 'es5' | 'es2015';
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:767:
  apps\marketing_site\node_modules\rollup\dist\rollup.d.ts:768:interface NormalizedGeneratedCodeOptions {
  apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:5:Infer the length of the given array `<T>`.
  apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:6:
> apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:7:@link 
https://itnext.io/implementing-arithmetic-within-typescripts-type-system-a1ef140a6f6f
  apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:8:*/
  apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:9:type ArrayLength<T extends readonly 
unknown[]> = T extends {readonly length: infer L} ? L : never;
  apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:10:
  apps\marketing_site\node_modules\type-fest\source\internal\array.d.ts:11:/**
  apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:36:If `<Fill>` is not provided, it will 
default to `unknown`.
  apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:37:
> apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:38:@link 
https://itnext.io/implementing-arithmetic-within-typescripts-type-system-a1ef140a6f6f
  apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:39:*/
  apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:40:export type BuildTuple<L extends number, 
Fill = unknown, T extends readonly unknown[] = []> = number extends L
  apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:41:	? Fill[]
  apps\marketing_site\node_modules\type-fest\source\internal\tuple.d.ts:42:	: L extends T['length']
  apps\marketing_site\node_modules\type-fest\source\get.d.ts:124:
  apps\marketing_site\node_modules\type-fest\source\get.d.ts:125:Note:
> apps\marketing_site\node_modules\type-fest\source\get.d.ts:126:- Returns `unknown` if `Key` is not a property of 
`BaseType`, since TypeScript uses structural typing, and it cannot be guaranteed that extra properties unknown to the 
type system will exist at runtime.
  apps\marketing_site\node_modules\type-fest\source\get.d.ts:127:- Returns `undefined` from nullish values, to match 
the behaviour of most deep-key libraries like `lodash`, `dot-prop`, etc.
  apps\marketing_site\node_modules\type-fest\source\get.d.ts:128:*/
  apps\marketing_site\node_modules\type-fest\source\get.d.ts:129:type PropertyOf<BaseType, Key extends string, Options 
extends Required<GetOptions>> =
  apps\marketing_site\node_modules\type-fest\source\get.d.ts:130:	BaseType extends null | undefined
  apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:2:
  apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:3:/**
> apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:4:Create an [invariant 
type](https://basarat.gitbook.io/typescript/type-system/type-compatibility#footnote-invariance), which is a type that 
does not accept supertypes and subtypes.
  apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:5:
  apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:6:Use-case:
  apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:7:- Prevent runtime errors that may occur due to 
assigning subtypes to supertypes.
  apps\marketing_site\node_modules\type-fest\source\invariant-of.d.ts:8:- Improve type signature of object methods 
like [`Object.keys()` or 
`Object.entries()`](https://github.com/microsoft/TypeScript/pull/12253#issuecomment-263132208) by sealing the object 
type.
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:12:A type returned by `Tagged` can be passed to 
`Tagged` again, to create a type with multiple tags.
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:13:
> apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:14:[Read more about tagged 
types.](https://medium.com/@KevinBGreene/surviving-the-typescript-ecosystem-branding-and-type-tagging-6cf6e516523d)
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:15:
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:16:A tag's name is usually a string (and must be a 
string, number, or symbol), but each application of a tag can also contain an arbitrary type as its "metadata". See 
{@link GetTagMetadata} for examples and explanation.
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:17:
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:18:A type `A` returned by `Tagged` is assignable to 
another type `B` returned by `Tagged` if and only if:
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:150:Also note that this implementation is limited to a 
single tag. If you want to allow multiple tags, use `Tagged` instead.
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:151:
> apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:152:[Read more about tagged 
types.](https://medium.com/@KevinBGreene/surviving-the-typescript-ecosystem-branding-and-type-tagging-6cf6e516523d)
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:153:
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:154:There have been several discussions about adding 
similar features to TypeScript. Unfortunately, nothing has (yet) moved forward:
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:155:	- 
[Microsoft/TypeScript#202](https://github.com/microsoft/TypeScript/issues/202)
  apps\marketing_site\node_modules\type-fest\source\tagged.d.ts:156:	- 
[Microsoft/TypeScript#15408](https://github.com/Microsoft/TypeScript/issues/15408)
  apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:964:
  apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:965:		/**
> apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:966:		Emit `__importStar` and `__importDefault` 
helpers for runtime Babel ecosystem compatibility and enable `--allowSyntheticDefaultImports` for typesystem 
compatibility.
  apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:967:
  apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:968:		@default false
  apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:969:		*/
  apps\marketing_site\node_modules\type-fest\source\tsconfig-json.d.ts:970:		esModuleInterop?: boolean;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8671:    createDocument(namespace: string | null, 
qualifiedName: string | null, doctype?: DocumentType | null): XMLDocument;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8672:    /**
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8673:     * The 
**`DOMImplementation.createDocumentType()`** method returns a DocumentType object which can either be used with into 
the document via methods like Node.insertBefore() or ```js-nolint createDocumentType(qualifiedNameStr, publicId, 
systemId) ``` - `qualifiedNameStr` - : A string containing the qualified name, like `svg:svg`.
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8674:     *
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8675:     * [MDN 
Reference](https://developer.mozilla.org/docs/Web/API/DOMImplementation/createDocumentType)
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8676:     */
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8677:    createDocumentType(name: string, publicId: 
string, systemId: string): DocumentType;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8678:    /**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8679:     * The 
**`DOMImplementation.createHTMLDocument()`** method creates a new HTML Document.
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8680:     *
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:8681:     * [MDN 
Reference](https://developer.mozilla.org/docs/Web/API/DOMImplementation/createHTMLDocument)
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10493:     * The read-only **`systemId`** property of 
the DocumentType returns the URL of the associated DTD.
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10494:     *
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10495:     * [MDN 
Reference](https://developer.mozilla.org/docs/Web/API/DocumentType/systemId)
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10496:     */
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10497:    readonly systemId: string;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10498:    /** [MDN 
Reference](https://developer.mozilla.org/en-US/docs/Web/API/Node/textContent) */
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10499:    get textContent(): null;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11772:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11773:declare var FileSystem: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11774:    prototype: FileSystem;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11775:    new(): FileSystem;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11776:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11777:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11778:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11803:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11804:declare var FileSystemDirectoryEntry: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11805:    prototype: FileSystemDirectoryEntry;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11806:    new(): FileSystemDirectoryEntry;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11807:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11808:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11809:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11842:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11843:declare var FileSystemDirectoryHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11844:    prototype: FileSystemDirectoryHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11845:    new(): FileSystemDirectoryHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11846:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11847:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11848:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11861:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11862:declare var FileSystemDirectoryReader: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11863:    prototype: FileSystemDirectoryReader;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11864:    new(): FileSystemDirectoryReader;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11865:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11866:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11867:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11910:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11911:declare var FileSystemEntry: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11912:    prototype: FileSystemEntry;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11913:    new(): FileSystemEntry;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11914:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11915:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11916:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11929:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11930:declare var FileSystemFileEntry: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11931:    prototype: FileSystemFileEntry;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11932:    new(): FileSystemFileEntry;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11933:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11934:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11935:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11956:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11957:declare var FileSystemFileHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11958:    prototype: FileSystemFileHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11959:    new(): FileSystemFileHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11960:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11961:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11962:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11988:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11989:declare var FileSystemHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11990:    prototype: FileSystemHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11991:    new(): FileSystemHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11992:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11993:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:11994:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12020:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12021:declare var FileSystemWritableFileStream: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12022:    prototype: FileSystemWritableFileStream;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12023:    new(): FileSystemWritableFileStream;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12024:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12025:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:12026:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20042:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20043:declare var MediaKeySystemAccess: {
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20044:    prototype: MediaKeySystemAccess;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20045:    new(): MediaKeySystemAccess;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20046:};
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20047:
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:20048:/**
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39183:type EpochTimeStamp = number;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39184:type EventListenerOrEventListenerObject = 
EventListener | EventListenerObject;
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39185:type FileSystemWriteChunkType = BufferSource | 
Blob | string | WriteParams;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39186:type Float32List = Float32Array<ArrayBufferLike> 
| GLfloat[];
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39187:type FormDataEntryValue = File | string;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39188:type GLbitfield = number;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39189:type GLboolean = boolean;
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39291:type EndOfStreamError = "decode" | "network";
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39292:type EndingType = "native" | "transparent";
> apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39293:type FileSystemHandleKind = "directory" | "file";
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39294:type FillLightMode = "auto" | "flash" | "off";
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39295:type FillMode = "auto" | "backwards" | "both" | 
"forwards" | "none";
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39296:type FontDisplay = "auto" | "block" | "fallback" 
| "optional" | "swap";
  apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:39297:type FontFaceLoadStatus = "error" | "loaded" | 
"loading" | "unloaded";
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4390:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4391:declare var FileSystemDirectoryHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4392:    prototype: FileSystemDirectoryHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4393:    new(): FileSystemDirectoryHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4394:};
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4395:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4396:/**
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4423:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4424:declare var FileSystemFileHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4425:    prototype: FileSystemFileHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4426:    new(): FileSystemFileHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4427:};
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4428:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4429:/**
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4455:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4456:declare var FileSystemHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4457:    prototype: FileSystemHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4458:    new(): FileSystemHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4459:};
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4460:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4461:/**
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4505:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4506:declare var FileSystemSyncAccessHandle: {
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4507:    prototype: FileSystemSyncAccessHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4508:    new(): FileSystemSyncAccessHandle;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4509:};
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4510:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4511:/**
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4537:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4538:declare var FileSystemWritableFileStream: {
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4539:    prototype: FileSystemWritableFileStream;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4540:    new(): FileSystemWritableFileStream;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4541:};
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4542:
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4543:/**
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13025:type EpochTimeStamp = number;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13026:type EventListenerOrEventListenerObject = 
EventListener | EventListenerObject;
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13027:type FileSystemWriteChunkType = 
BufferSource | Blob | string | WriteParams;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13028:type Float32List = 
Float32Array<ArrayBufferLike> | GLfloat[];
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13029:type FormDataEntryValue = File | string;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13030:type GLbitfield = number;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13031:type GLboolean = boolean;
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13090:type EncodedVideoChunkType = "delta" | 
"key";
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13091:type EndingType = "native" | "transparent";
> apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13092:type FileSystemHandleKind = "directory" | 
"file";
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13093:type FontDisplay = "auto" | "block" | 
"fallback" | "optional" | "swap";
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13094:type FontFaceLoadStatus = "error" | 
"loaded" | "loading" | "unloaded";
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13095:type FontFaceSetLoadStatus = "loaded" | 
"loading";
  apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:13096:type FrameType = "auxiliary" | "nested" | 
"none" | "top-level";
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10125:         *
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10126:         * While these represent the majority 
of syntax-related diagnostics, there are some
> apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10127:         * that require the type system, which 
will be present in `getSemanticDiagnostics`.
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10128:         *
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10129:         * @param fileName A path to the file 
you want syntactic diagnostics for
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10130:         */
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10131:        getSyntacticDiagnostics(fileName: 
string): DiagnosticWithLocation[];
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10132:        /**
> apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10133:         * Gets warnings or errors indicating 
type system issues in a given file.
> apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10134:         * Requesting semantic diagnostics may 
start up the type system and
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10135:         * run deferred work, so the first 
call may take longer than subsequent calls.
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10136:         *
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10137:         * Unlike the other get*Diagnostics 
functions, these diagnostics can potentially not
  apps\marketing_site\node_modules\typescript\lib\typescript.d.ts:10138:         * include a reference to a source 
file. Specifically, the first time this is called,
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:44:  : Fallback
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:45:/**
> apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:46: * Check whether a node matches a primitive 
check in the type system.
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:47: */
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:48:export type MatchesOne<Value, Check> = 
Check extends null | undefined
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:49:  ? Value
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:50:  : Value extends {
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:60:  : never
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:61:/**
> apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:62: * Check whether a node matches a check in 
the type system.
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:63: */
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:64:export type Matches<Value, Check> = Check 
extends Array<any>
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:65:  ? MatchesOne<Value, Check[keyof Check]>
  apps\marketing_site\node_modules\unist-util-find-after\lib\index.d.ts:66:  : MatchesOne<Value, Check>
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:108:export type Predicate<Fn, Fallback> = (Fn 
extends (value: any) => value is infer Thing ? Thing : Fallback);
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:109:/**
> apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:110: * Check whether a node matches a primitive 
check in the type system.
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:111: */
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:112:export type MatchesOne<Value, Check> = (Check 
extends null | undefined ? Value : Value extends {
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:113:    type: Check;
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:114:} ? Value : Value extends Check ? Value : Check 
extends Function ? Predicate<Check, Value> extends Value ? Predicate<Check, Value> : never : never);
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:115:/**
> apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:116: * Check whether a node matches a check in the 
type system.
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:117: */
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:118:export type Matches<Value, Check> = (Check 
extends ReadonlyArray<any> ? MatchesOne<Value, Check[number]> : MatchesOne<Value, Check>);
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:119:/**
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:120: * Number; capped reasonably.
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:122:export type Uint = 0 | 1 | 2 | 3 | 4 | 5 | 6 | 
7 | 8 | 9 | 10;
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:123:/**
> apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:124: * Increment a number in the type system.
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:125: */
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:126:export type Increment<I extends Uint = 0> = I 
extends 0 ? 1 : I extends 1 ? 2 : I extends 2 ? 3 : I extends 3 ? 4 : I extends 4 ? 5 : I extends 5 ? 6 : I extends 6 
? 7 : I extends 7 ? 8 : I extends 8 ? 9 : 10;
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:127:/**
  apps\marketing_site\node_modules\unist-util-visit\lib\index.d.ts:128: * Collect nodes that can be parents of `Child`.
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:120:export type Predicate<Fn, Fallback> = 
(Fn extends (value: any) => value is infer Thing ? Thing : Fallback);
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:121:/**
> apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:122: * Check whether a node matches a 
primitive check in the type system.
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:123: */
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:124:export type MatchesOne<Value, Check> = 
(Check extends null | undefined ? Value : Value extends {
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:125:    type: Check;
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:126:} ? Value : Value extends Check ? Value 
: Check extends Function ? Predicate<Check, Value> extends Value ? Predicate<Check, Value> : never : never);
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:127:/**
> apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:128: * Check whether a node matches a check 
in the type system.
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:129: */
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:130:export type Matches<Value, Check> = 
(Check extends ReadonlyArray<infer T> ? MatchesOne<Value, T> : Check extends Array<infer T> ? MatchesOne<Value, T> : 
MatchesOne<Value, Check>);
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:131:/**
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:132: * Number; capped reasonably.
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:134:export type Uint = 0 | 1 | 2 | 3 | 4 | 
5 | 6 | 7 | 8 | 9 | 10;
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:135:/**
> apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:136: * Increment a number in the type 
system.
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:137: */
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:138:export type Increment<I extends Uint = 
0> = I extends 0 ? 1 : I extends 1 ? 2 : I extends 2 ? 3 : I extends 3 ? 4 : I extends 4 ? 5 : I extends 5 ? 6 : I 
extends 6 ? 7 : I extends 7 ? 8 : I extends 8 ? 9 : 10;
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:139:/**
  apps\marketing_site\node_modules\unist-util-visit-parents\lib\index.d.ts:140: * Collect nodes that can be parents of 
`Child`.
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2557:    fileName?: string | ((format: ModuleFormat, 
entryName: string) => string);
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2558:}
> apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2559:type LibraryFormats = 'es' | 'cjs' | 'umd' | 'iife' 
| 'system';
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2560:interface ModulePreloadOptions {
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2561:    /**
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2562:     * Whether to inject a module preload polyfill.
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:2563:     * Note: does not apply to library mode.
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:3625:}
  apps\marketing_site\node_modules\vite\dist\node\index.d.ts:3626:
> apps\marketing_site\node_modules\vite\dist\node\index.d.ts:3627:export { type Alias, type AliasOptions, type 
AnymatchFn, type AnymatchPattern, type AppType, type AwaitWriteFinishOptions, type BindCLIShortcutsOptions, type 
BuildOptions, type CLIShortcut, type CSSModulesOptions, type CSSOptions, type CommonServerOptions, type ConfigEnv, 
Connect, type CorsOptions, type CorsOrigin, type DepOptimizationConfig, type DepOptimizationMetadata, type 
DepOptimizationOptions, type ESBuildOptions, type ESBuildTransformResult, type ExperimentalOptions, type ExportsData, 
FSWatcher, type FetchModuleOptions, type FileSystemServeOptions, type FilterPattern, type HMRBroadcaster, type 
HMRBroadcasterClient, type HMRChannel, type HTMLOptions, type HmrContext, type HmrOptions, type HookHandler, type 
HtmlTagDescriptor, HttpProxy, type HttpServer, type IndexHtmlTransform, type IndexHtmlTransformContext, type 
IndexHtmlTransformHook, type IndexHtmlTransformResult, type InlineConfig, type InternalResolveOptions, type 
JsonOptions, type LegacyOptions, type LibraryFormats, type LibraryOptions, type LightningCSSOptions, type 
LogErrorOptions, type LogLevel, type LogOptions, type LogType, type Logger, type LoggerOptions, type 
MainThreadRuntimeOptions, type Manifest, type ManifestChunk, type MapToFunction, type AnymatchMatcher as Matcher, 
ModuleGraph, ModuleNode, type ModulePreloadOptions, type OptimizedDepInfo, type Plugin, PluginContainer, type 
PluginHookUtils, type PluginOption, type PreprocessCSSResult, type PreviewOptions, type PreviewServer, type 
PreviewServerHook, type ProxyOptions, type RenderBuiltAssetUrl, type ResolveFn, type 
ResolveModulePreloadDependenciesFn, type ResolveOptions, type ResolvedBuildOptions, type ResolvedCSSOptions, type 
ResolvedConfig, type ResolvedModulePreloadOptions, type ResolvedPreviewOptions, type ResolvedSSROptions, type 
ResolvedServerOptions, type ResolvedServerUrls, type ResolvedUrl, type ResolvedWorkerOptions, type ResolverFunction, 
type ResolverObject, type RollupCommonJSOptions, type RollupDynamicImportVarsOptions, type SSROptions, type SSRTarget, 
type SendOptions, type ServerHMRChannel, ServerHMRConnector, type ServerHook, type ServerOptions, 
SplitVendorChunkCache, type SsrDepOptimizationOptions, Terser, type TerserOptions, type TransformOptions, type 
TransformResult, type UserConfig, type UserConfigExport, type UserConfigFn, type UserConfigFnObject, type 
UserConfigFnPromise, type ViteDevServer, type WatchOptions, WebSocket, WebSocketAlias, type WebSocketClient, type 
WebSocketCustomListener, WebSocketServer, build, buildErrorMessage, createFilter, createLogger, createServer, 
createViteRuntime, defineConfig, fetchModule, formatPostcssSourceMap, isCSSRequest, isFileLoadingAllowed, 
isFileServingAllowed, loadConfigFromFile, loadEnv, mergeAlias, mergeConfig, normalizePath, optimizeDeps, 
preprocessCSS, preview, resolveConfig, resolveEnvPrefix, rollupVersion, searchForWorkspaceRoot, send, sortUserPlugins, 
splitVendorChunk, splitVendorChunkPlugin, transformWithEsbuild, VERSION as version };
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1230:    // CR #8: show meaningful preview for 
non-text messages.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1231:    final body = switch (message.type) {
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1232:      MessageType.text || MessageType.system 
=> message.textBody ?? '',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1233:      MessageType.priceProposal => 
'₹${message.proposedPrice ?? 0}',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1234:      MessageType.voiceNote => '🎤',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1235:      MessageType.image => '📷',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1236:    };
  packages\lib_core\lib\src\adapters\auth_provider.dart:198:/// the collision signal from the happy-path callers. 
Throwing with the
  packages\lib_core\lib\src\adapters\auth_provider.dart:199:/// destination user attached preserves the "success" 
semantic for the
> packages\lib_core\lib\src\adapters\auth_provider.dart:200:/// coordinator while surfacing the collision signal in 
the type system.
  packages\lib_core\lib\src\adapters\auth_provider.dart:201:///
  packages\lib_core\lib\src\adapters\auth_provider.dart:202:/// **Fixes Sprint 2.1 code review finding C1 + C2:** the 
original
  packages\lib_core\lib\src\adapters\auth_provider.dart:203:/// implementation re-called `confirmPhoneVerification` on 
collision,
  packages\lib_core\lib\src\adapters\auth_provider.dart:204:/// which broke because Firebase consumes the verification 
code on first
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:10://   - Sender labels: "आप" for customer, "सुनील भैया" 
for shopkeeper
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:11:// Per P2.4 AC #7:
> packages\lib_core\lib\src\components\chat\chat_bubble.dart:12://   - Message types: text, voice note (inline 
player), image, system
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:13://
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:14:// BINDING RULES enforced:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:15://   - ALL strings via AppStrings parameters (no 
hardcoded Devanagari)
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:16://   - ALL colors via context.yugmaTheme (no hardcoded 
colors)
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:102:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:103:  /// True if this is a system-generated message.
> packages\lib_core\lib\src\components\chat\chat_bubble.dart:104:  bool get _isSystemMessage => message.authorRole == 
MessageAuthorRole.system;
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:105:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:106:  @override
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:107:  Widget build(BuildContext context) {
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:108:    final theme = context.yugmaTheme;
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:240:      case MessageAuthorRole.customer:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:241:        return strings.chatSenderYou;
> packages\lib_core\lib\src\components\chat\chat_bubble.dart:242:      case MessageAuthorRole.system:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:243:        return '';
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:244:    }
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:245:  }
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:246:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:283:        );
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:284:
> packages\lib_core\lib\src\components\chat\chat_bubble.dart:285:      case MessageType.system:
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:286:        // Should not reach here — system messages 
are handled above.
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:287:        return Text(
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:288:          message.textBody ?? '',
  packages\lib_core\lib\src\components\chat\chat_bubble.dart:289:          style: theme.captionDeva,
  packages\lib_core\lib\src\models\message.dart:142:
  packages\lib_core\lib\src\models\message.dart:143:  /// True iff this message has a renderable text body (text or 
system type).
> packages\lib_core\lib\src\models\message.dart:144:  bool get hasText => type == MessageType.text || type == 
MessageType.system;
  packages\lib_core\lib\src\models\message.dart:145:
  packages\lib_core\lib\src\models\message.dart:146:  /// True iff this message has an inline voice note for playback.
  packages\lib_core\lib\src\models\message.dart:147:  bool get hasVoiceNote => type == MessageType.voiceNote && 
voiceNoteId != null;
  packages\lib_core\lib\src\models\message.dart:148:
  packages\lib_core\lib\src\models\message.g.dart:54:  MessageAuthorRole.beta: 'beta',
  packages\lib_core\lib\src\models\message.g.dart:55:  MessageAuthorRole.munshi: 'munshi',
> packages\lib_core\lib\src\models\message.g.dart:56:  MessageAuthorRole.system: 'system',
  packages\lib_core\lib\src\models\message.g.dart:57:};
  packages\lib_core\lib\src\models\message.g.dart:58:
  packages\lib_core\lib\src\models\message.g.dart:59:const _$MessageTypeEnumMap = {
  packages\lib_core\lib\src\models\message.g.dart:60:  MessageType.text: 'text',
  packages\lib_core\lib\src\models\message.g.dart:61:  MessageType.voiceNote: 'voice_note',
  packages\lib_core\lib\src\models\message.g.dart:62:  MessageType.image: 'image',
> packages\lib_core\lib\src\models\message.g.dart:63:  MessageType.system: 'system',
  packages\lib_core\lib\src\models\message.g.dart:64:  MessageType.priceProposal: 'price_proposal',
  packages\lib_core\lib\src\models\message.g.dart:65:};
  packages\lib_core\lib\src\utils\retry_with_backoff.dart:98:  }
  packages\lib_core\lib\src\utils\retry_with_backoff.dart:99:
> packages\lib_core\lib\src\utils\retry_with_backoff.dart:100:  // Unreachable, but satisfies the type system.
  packages\lib_core\lib\src\utils\retry_with_backoff.dart:101:  throw StateError('retryWithBackoff: exhausted all 
attempts');
  packages\lib_core\lib\src\utils\retry_with_backoff.dart:102:}
  packages\lib_core\test\components\chat_bubble_test.dart:88:    projectId: 'project-1',
  packages\lib_core\test\components\chat_bubble_test.dart:89:    authorUid: 'system',
> packages\lib_core\test\components\chat_bubble_test.dart:90:    authorRole: MessageAuthorRole.system,
> packages\lib_core\test\components\chat_bubble_test.dart:91:    type: MessageType.system,
  packages\lib_core\test\components\chat_bubble_test.dart:92:    sentAt: DateTime(2026, 4, 11, 14, 32),
  packages\lib_core\test\components\chat_bubble_test.dart:93:    textBody: 'Project state changed',
  packages\lib_core\test\components\chat_bubble_test.dart:94:  );
  packages\lib_core\test\components\chat_bubble_test.dart:95:}
  packages\lib_core\test\models\message_test.dart:68:        MessageAuthorRole.beta: 'beta',
  packages\lib_core\test\models\message_test.dart:69:        MessageAuthorRole.munshi: 'munshi',
> packages\lib_core\test\models\message_test.dart:70:        MessageAuthorRole.system: 'system',
  packages\lib_core\test\models\message_test.dart:71:      };
  packages\lib_core\test\models\message_test.dart:72:
  packages\lib_core\test\models\message_test.dart:73:      for (final entry in roleJsonMap.entries) {
  packages\lib_core\test\models\message_test.dart:74:        final msg = Message(
  packages\lib_core\test\models\message_test.dart:79:          authorUid: 'u',
  packages\lib_core\test\models\message_test.dart:80:          authorRole: entry.key,
> packages\lib_core\test\models\message_test.dart:81:          type: MessageType.system,
  packages\lib_core\test\models\message_test.dart:82:          textBody: 'test',
  packages\lib_core\test\models\message_test.dart:83:          sentAt: DateTime.parse('2026-04-11T00:00:00Z'),
  packages\lib_core\test\models\message_test.dart:84:        );
  packages\lib_core\test\models\message_test.dart:85:        final json = msg.toJson();
  packages\lib_core\test\models\message_test.dart:117:        projectId: 'p',
  packages\lib_core\test\models\message_test.dart:118:        authorUid: 'system',
> packages\lib_core\test\models\message_test.dart:119:        authorRole: MessageAuthorRole.system,
> packages\lib_core\test\models\message_test.dart:120:        type: MessageType.system,
  packages\lib_core\test\models\message_test.dart:121:        textBody: 'ऑर्डर पक्का हुआ',
  packages\lib_core\test\models\message_test.dart:122:        sentAt: DateTime.parse('2026-04-11T00:00:00Z'),
  packages\lib_core\test\models\message_test.dart:123:      );
  packages\lib_core\test\models\message_test.dart:124:
  functions\node_modules\@grpc\grpc-js\src\client.ts:317:    );
  functions\node_modules\@grpc\grpc-js\src\client.ts:318:    /* This needs to happen before the emitter is used. 
Unfortunately we can't
> functions\node_modules\@grpc\grpc-js\src\client.ts:319:     * enforce this with the type system. We need to 
construct this emitter
  functions\node_modules\@grpc\grpc-js\src\client.ts:320:     * before calling the CallInvocationTransformer, and we 
need to create the
  functions\node_modules\@grpc\grpc-js\src\client.ts:321:     * call after that. */
  functions\node_modules\@grpc\grpc-js\src\client.ts:322:    emitter.call = call;
  functions\node_modules\@grpc\grpc-js\src\client.ts:323:    let responseMessage: ResponseType | null = null;
  functions\node_modules\@grpc\grpc-js\src\client.ts:450:    );
  functions\node_modules\@grpc\grpc-js\src\client.ts:451:    /* This needs to happen before the emitter is used. 
Unfortunately we can't
> functions\node_modules\@grpc\grpc-js\src\client.ts:452:     * enforce this with the type system. We need to 
construct this emitter
  functions\node_modules\@grpc\grpc-js\src\client.ts:453:     * before calling the CallInvocationTransformer, and we 
need to create the
  functions\node_modules\@grpc\grpc-js\src\client.ts:454:     * call after that. */
  functions\node_modules\@grpc\grpc-js\src\client.ts:455:    emitter.call = call;
  functions\node_modules\@grpc\grpc-js\src\client.ts:456:    let responseMessage: ResponseType | null = null;
  functions\node_modules\@grpc\grpc-js\src\client.ts:588:    );
  functions\node_modules\@grpc\grpc-js\src\client.ts:589:    /* This needs to happen before the emitter is used. 
Unfortunately we can't
> functions\node_modules\@grpc\grpc-js\src\client.ts:590:     * enforce this with the type system. We need to 
construct this emitter
  functions\node_modules\@grpc\grpc-js\src\client.ts:591:     * before calling the CallInvocationTransformer, and we 
need to create the
  functions\node_modules\@grpc\grpc-js\src\client.ts:592:     * call after that. */
  functions\node_modules\@grpc\grpc-js\src\client.ts:593:    stream.call = call;
  functions\node_modules\@grpc\grpc-js\src\client.ts:594:    let receivedStatus = false;
  functions\node_modules\@grpc\grpc-js\src\client.ts:683:    );
  functions\node_modules\@grpc\grpc-js\src\client.ts:684:    /* This needs to happen before the emitter is used. 
Unfortunately we can't
> functions\node_modules\@grpc\grpc-js\src\client.ts:685:     * enforce this with the type system. We need to 
construct this emitter
  functions\node_modules\@grpc\grpc-js\src\client.ts:686:     * before calling the CallInvocationTransformer, and we 
need to create the
  functions\node_modules\@grpc\grpc-js\src\client.ts:687:     * call after that. */
  functions\node_modules\@grpc\grpc-js\src\client.ts:688:    stream.call = call;
  functions\node_modules\@grpc\grpc-js\src\client.ts:689:    let receivedStatus = false;
  functions\node_modules\@sinclair\typebox\system\system.d.ts:1:import * as Types from '../typebox';
> functions\node_modules\@sinclair\typebox\system\system.d.ts:2:export declare class TypeSystemDuplicateTypeKind 
extends Error {
  functions\node_modules\@sinclair\typebox\system\system.d.ts:3:    constructor(kind: string);
  functions\node_modules\@sinclair\typebox\system\system.d.ts:4:}
> functions\node_modules\@sinclair\typebox\system\system.d.ts:5:export declare class TypeSystemDuplicateFormat extends 
Error {
  functions\node_modules\@sinclair\typebox\system\system.d.ts:6:    constructor(kind: string);
  functions\node_modules\@sinclair\typebox\system\system.d.ts:7:}
  functions\node_modules\@sinclair\typebox\system\system.d.ts:8:/** Creates user defined types and formats and 
provides overrides for value checking behaviours */
> functions\node_modules\@sinclair\typebox\system\system.d.ts:9:export declare namespace TypeSystem {
  functions\node_modules\@sinclair\typebox\system\system.d.ts:10:    /** Sets whether TypeBox should assert optional 
properties using the TypeScript `exactOptionalPropertyTypes` assertion policy. The default is `false` */
  functions\node_modules\@sinclair\typebox\system\system.d.ts:11:    let ExactOptionalPropertyTypes: boolean;
  functions\node_modules\@sinclair\typebox\system\system.d.ts:12:    /** Sets whether arrays should be treated as a 
kind of objects. The default is `false` */
  functions\node_modules\@sinclair\typebox\system\system.d.ts:13:    let AllowArrayObjects: boolean;
  functions\node_modules\@sinclair\typebox\system\system.d.ts:20:    /** Creates a new string format */
  functions\node_modules\@sinclair\typebox\system\system.d.ts:21:    function Format<F extends string>(format: F, 
check: (value: string) => boolean): F;
> functions\node_modules\@sinclair\typebox\system\system.d.ts:22:    /** @deprecated Use `TypeSystem.Type()` instead. 
*/
  functions\node_modules\@sinclair\typebox\system\system.d.ts:23:    function CreateType<Type, Options = object>(kind: 
string, check: (options: Options, value: unknown) => boolean): (options?: Partial<Options>) => Types.TUnsafe<Type>;
> functions\node_modules\@sinclair\typebox\system\system.d.ts:24:    /** @deprecated Use `TypeSystem.Format()` 
instead.  */
  functions\node_modules\@sinclair\typebox\system\system.d.ts:25:    function CreateFormat<F extends string>(format: 
F, check: (value: string) => boolean): F;
  functions\node_modules\@sinclair\typebox\system\system.d.ts:26:}
  functions\node_modules\@types\node\console.d.ts:94:             *
  functions\node_modules\@types\node\console.d.ts:95:             * The specific operation of `console.clear()` can 
vary across operating systems
> functions\node_modules\@types\node\console.d.ts:96:             * and terminal types. For most Linux operating 
systems, `console.clear()` operates similarly to the `clear` shell command. On Windows, `console.clear()` will clear 
only the output in the
  functions\node_modules\@types\node\console.d.ts:97:             * current terminal viewport for the Node.js
  functions\node_modules\@types\node\console.d.ts:98:             * binary.
  functions\node_modules\@types\node\console.d.ts:99:             * @since v8.3.0
  functions\node_modules\@types\node\console.d.ts:100:             */
  functions\node_modules\@types\node\dns.d.ts:49:    // Supported getaddrinfo flags.
  functions\node_modules\@types\node\dns.d.ts:50:    /**
> functions\node_modules\@types\node\dns.d.ts:51:     * Limits returned address types to the types of non-loopback 
addresses configured on the system. For example, IPv4 addresses are
  functions\node_modules\@types\node\dns.d.ts:52:     * only returned if the current system has at least one IPv4 
address configured.
  functions\node_modules\@types\node\dns.d.ts:53:     */
  functions\node_modules\@types\node\dns.d.ts:54:    export const ADDRCONFIG: number;
  functions\node_modules\@types\node\dns.d.ts:55:    /**
  functions\node_modules\@types\node\fs.d.ts:136:    }
  functions\node_modules\@types\node\fs.d.ts:137:    export interface StatsFsBase<T> {
> functions\node_modules\@types\node\fs.d.ts:138:        /** Type of file system. */
  functions\node_modules\@types\node\fs.d.ts:139:        type: T;
  functions\node_modules\@types\node\fs.d.ts:140:        /**  Optimal transfer block size. */
  functions\node_modules\@types\node\fs.d.ts:141:        bsize: T;
  functions\node_modules\@types\node\fs.d.ts:142:        /**  Total data blocks in file system. */
  functions\node_modules\@types\node\tls.d.ts:1219:     * if the same certificate is repeatedly stored in multiple 
sources.
  functions\node_modules\@types\node\tls.d.ts:1220:     */
> functions\node_modules\@types\node\tls.d.ts:1221:    function getCACertificates(type?: "default" | "system" | 
"bundled" | "extra"): string[];
  functions\node_modules\@types\node\tls.d.ts:1222:    /**
  functions\node_modules\@types\node\tls.d.ts:1223:     * Returns an array with the names of the supported TLS 
ciphers. The names are
  functions\node_modules\@types\node\tls.d.ts:1224:     * lower-case for historical reasons, but must be uppercased to 
be used in
  functions\node_modules\@types\node\tls.d.ts:1225:     * the `ciphers` option of `{@link createSecureContext}`.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:17: * - unknown: a general type to capture 
all other principals not captured in the other auth types.
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:18: */
> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:19:export type AuthType = 
"service_account" | "api_key" | "system" | "unauthenticated" | "unknown";
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:20:/** A CloudEvent that contains a 
DocumentSnapshot or a Change<DocumentSnapshot> */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:21:export interface FirestoreEvent<T, 
Params = Record<string, string>> extends CloudEvent<T> {
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:22:    /** The location of the Firestore 
instance */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:23:    location: string;
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:5:Infer the length of the given 
array `<T>`.
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:6:
> functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:7:@link 
https://itnext.io/implementing-arithmetic-within-typescripts-type-system-a1ef140a6f6f
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:8:*/
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:9:type ArrayLength<T extends 
readonly unknown[]> = T extends {readonly length: infer L} ? L : never;
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:10:
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\array.d.ts:11:/**
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:36:If `<Fill>` is not provided, it 
will default to `unknown`.
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:37:
> functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:38:@link 
https://itnext.io/implementing-arithmetic-within-typescripts-type-system-a1ef140a6f6f
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:39:*/
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:40:export type BuildTuple<L extends 
number, Fill = unknown, T extends readonly unknown[] = []> = number extends L
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:41:	? Fill[]
  functions\node_modules\ts-jest\node_modules\type-fest\source\internal\tuple.d.ts:42:	: L extends T['length']
  functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:124:
  functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:125:Note:
> functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:126:- Returns `unknown` if `Key` is not a 
property of `BaseType`, since TypeScript uses structural typing, and it cannot be guaranteed that extra properties 
unknown to the type system will exist at runtime.
  functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:127:- Returns `undefined` from nullish values, 
to match the behaviour of most deep-key libraries like `lodash`, `dot-prop`, etc.
  functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:128:*/
  functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:129:type PropertyOf<BaseType, Key extends 
string, Options extends Required<GetOptions>> =
  functions\node_modules\ts-jest\node_modules\type-fest\source\get.d.ts:130:	BaseType extends null | undefined
  functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:2:
  functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:3:/**
> functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:4:Create an [invariant 
type](https://basarat.gitbook.io/typescript/type-system/type-compatibility#footnote-invariance), which is a type that 
does not accept supertypes and subtypes.
  functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:5:
  functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:6:Use-case:
  functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:7:- Prevent runtime errors that may 
occur due to assigning subtypes to supertypes.
  functions\node_modules\ts-jest\node_modules\type-fest\source\invariant-of.d.ts:8:- Improve type signature of object 
methods like [`Object.keys()` or 
`Object.entries()`](https://github.com/microsoft/TypeScript/pull/12253#issuecomment-263132208) by sealing the object 
type.
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:12:A type returned by `Tagged` can be 
passed to `Tagged` again, to create a type with multiple tags.
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:13:
> functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:14:[Read more about tagged 
types.](https://medium.com/@KevinBGreene/surviving-the-typescript-ecosystem-branding-and-type-tagging-6cf6e516523d)
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:15:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:16:A tag's name is usually a string (and 
must be a string, number, or symbol), but each application of a tag can also contain an arbitrary type as its 
"metadata". See {@link GetTagMetadata} for examples and explanation.
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:17:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:18:A type `A` returned by `Tagged` is 
assignable to another type `B` returned by `Tagged` if and only if:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:150:Also note that this implementation is 
limited to a single tag. If you want to allow multiple tags, use `Tagged` instead.
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:151:
> functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:152:[Read more about tagged 
types.](https://medium.com/@KevinBGreene/surviving-the-typescript-ecosystem-branding-and-type-tagging-6cf6e516523d)
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:153:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:154:There have been several discussions 
about adding similar features to TypeScript. Unfortunately, nothing has (yet) moved forward:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:155:	- 
[Microsoft/TypeScript#202](https://github.com/microsoft/TypeScript/issues/202)
  functions\node_modules\ts-jest\node_modules\type-fest\source\tagged.d.ts:156:	- 
[Microsoft/TypeScript#15408](https://github.com/Microsoft/TypeScript/issues/15408)
  functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:964:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:965:		/**
> functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:966:		Emit `__importStar` and 
`__importDefault` helpers for runtime Babel ecosystem compatibility and enable `--allowSyntheticDefaultImports` for 
typesystem compatibility.
  functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:967:
  functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:968:		@default false
  functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:969:		*/
  functions\node_modules\ts-jest\node_modules\type-fest\source\tsconfig-json.d.ts:970:		esModuleInterop?: boolean;
  functions\node_modules\type-fest\source\tsconfig-json.d.ts:717:
  functions\node_modules\type-fest\source\tsconfig-json.d.ts:718:		/**
> functions\node_modules\type-fest\source\tsconfig-json.d.ts:719:		Emit `__importStar` and `__importDefault` helpers 
for runtime Babel ecosystem compatibility and enable `--allowSyntheticDefaultImports` for typesystem compatibility.
  functions\node_modules\type-fest\source\tsconfig-json.d.ts:720:
  functions\node_modules\type-fest\source\tsconfig-json.d.ts:721:		Requires TypeScript version 2.7 or later.
  functions\node_modules\type-fest\source\tsconfig-json.d.ts:722:
  functions\node_modules\type-fest\source\tsconfig-json.d.ts:723:		@default false
  functions\node_modules\type-fest\ts41\get.d.ts:74:
  functions\node_modules\type-fest\ts41\get.d.ts:75:Note:
> functions\node_modules\type-fest\ts41\get.d.ts:76:- Returns `unknown` if `Key` is not a property of `BaseType`, 
since TypeScript uses structural typing, and it cannot be guaranteed that extra properties unknown to the type system 
will exist at runtime.
  functions\node_modules\type-fest\ts41\get.d.ts:77:- Returns `undefined` from nullish values, to match the behaviour 
of most deep-key libraries like `lodash`, `dot-prop`, etc.
  functions\node_modules\type-fest\ts41\get.d.ts:78:*/
  functions\node_modules\type-fest\ts41\get.d.ts:79:type PropertyOf<BaseType, Key extends string> =
  functions\node_modules\type-fest\ts41\get.d.ts:80:	BaseType extends null | undefined
  functions\node_modules\typescript\lib\lib.dom.d.ts:8671:    createDocument(namespace: string | null, qualifiedName: 
string | null, doctype?: DocumentType | null): XMLDocument;
  functions\node_modules\typescript\lib\lib.dom.d.ts:8672:    /**
> functions\node_modules\typescript\lib\lib.dom.d.ts:8673:     * The **`DOMImplementation.createDocumentType()`** 
method returns a DocumentType object which can either be used with into the document via methods like 
Node.insertBefore() or ```js-nolint createDocumentType(qualifiedNameStr, publicId, systemId) ``` - `qualifiedNameStr` 
- : A string containing the qualified name, like `svg:svg`.
  functions\node_modules\typescript\lib\lib.dom.d.ts:8674:     *
  functions\node_modules\typescript\lib\lib.dom.d.ts:8675:     * [MDN 
Reference](https://developer.mozilla.org/docs/Web/API/DOMImplementation/createDocumentType)
  functions\node_modules\typescript\lib\lib.dom.d.ts:8676:     */
> functions\node_modules\typescript\lib\lib.dom.d.ts:8677:    createDocumentType(name: string, publicId: string, 
systemId: string): DocumentType;
  functions\node_modules\typescript\lib\lib.dom.d.ts:8678:    /**
  functions\node_modules\typescript\lib\lib.dom.d.ts:8679:     * The **`DOMImplementation.createHTMLDocument()`** 
method creates a new HTML Document.
  functions\node_modules\typescript\lib\lib.dom.d.ts:8680:     *
  functions\node_modules\typescript\lib\lib.dom.d.ts:8681:     * [MDN 
Reference](https://developer.mozilla.org/docs/Web/API/DOMImplementation/createHTMLDocument)
  functions\node_modules\typescript\lib\lib.dom.d.ts:10493:     * The read-only **`systemId`** property of the 
DocumentType returns the URL of the associated DTD.
  functions\node_modules\typescript\lib\lib.dom.d.ts:10494:     *
> functions\node_modules\typescript\lib\lib.dom.d.ts:10495:     * [MDN 
Reference](https://developer.mozilla.org/docs/Web/API/DocumentType/systemId)
  functions\node_modules\typescript\lib\lib.dom.d.ts:10496:     */
  functions\node_modules\typescript\lib\lib.dom.d.ts:10497:    readonly systemId: string;
  functions\node_modules\typescript\lib\lib.dom.d.ts:10498:    /** [MDN 
Reference](https://developer.mozilla.org/en-US/docs/Web/API/Node/textContent) */
  functions\node_modules\typescript\lib\lib.dom.d.ts:10499:    get textContent(): null;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11772:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11773:declare var FileSystem: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11774:    prototype: FileSystem;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11775:    new(): FileSystem;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11776:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11777:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11778:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11803:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11804:declare var FileSystemDirectoryEntry: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11805:    prototype: FileSystemDirectoryEntry;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11806:    new(): FileSystemDirectoryEntry;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11807:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11808:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11809:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11842:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11843:declare var FileSystemDirectoryHandle: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11844:    prototype: FileSystemDirectoryHandle;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11845:    new(): FileSystemDirectoryHandle;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11846:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11847:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11848:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11861:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11862:declare var FileSystemDirectoryReader: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11863:    prototype: FileSystemDirectoryReader;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11864:    new(): FileSystemDirectoryReader;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11865:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11866:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11867:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11910:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11911:declare var FileSystemEntry: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11912:    prototype: FileSystemEntry;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11913:    new(): FileSystemEntry;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11914:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11915:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11916:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11929:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11930:declare var FileSystemFileEntry: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11931:    prototype: FileSystemFileEntry;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11932:    new(): FileSystemFileEntry;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11933:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11934:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11935:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11956:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11957:declare var FileSystemFileHandle: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11958:    prototype: FileSystemFileHandle;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11959:    new(): FileSystemFileHandle;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11960:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11961:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11962:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:11988:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11989:declare var FileSystemHandle: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:11990:    prototype: FileSystemHandle;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11991:    new(): FileSystemHandle;
  functions\node_modules\typescript\lib\lib.dom.d.ts:11992:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:11993:
  functions\node_modules\typescript\lib\lib.dom.d.ts:11994:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:12020:
  functions\node_modules\typescript\lib\lib.dom.d.ts:12021:declare var FileSystemWritableFileStream: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:12022:    prototype: FileSystemWritableFileStream;
  functions\node_modules\typescript\lib\lib.dom.d.ts:12023:    new(): FileSystemWritableFileStream;
  functions\node_modules\typescript\lib\lib.dom.d.ts:12024:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:12025:
  functions\node_modules\typescript\lib\lib.dom.d.ts:12026:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:20042:
  functions\node_modules\typescript\lib\lib.dom.d.ts:20043:declare var MediaKeySystemAccess: {
> functions\node_modules\typescript\lib\lib.dom.d.ts:20044:    prototype: MediaKeySystemAccess;
  functions\node_modules\typescript\lib\lib.dom.d.ts:20045:    new(): MediaKeySystemAccess;
  functions\node_modules\typescript\lib\lib.dom.d.ts:20046:};
  functions\node_modules\typescript\lib\lib.dom.d.ts:20047:
  functions\node_modules\typescript\lib\lib.dom.d.ts:20048:/**
  functions\node_modules\typescript\lib\lib.dom.d.ts:39183:type EpochTimeStamp = number;
  functions\node_modules\typescript\lib\lib.dom.d.ts:39184:type EventListenerOrEventListenerObject = EventListener | 
EventListenerObject;
> functions\node_modules\typescript\lib\lib.dom.d.ts:39185:type FileSystemWriteChunkType = BufferSource | Blob | 
string | WriteParams;
  functions\node_modules\typescript\lib\lib.dom.d.ts:39186:type Float32List = Float32Array<ArrayBufferLike> | 
GLfloat[];
  functions\node_modules\typescript\lib\lib.dom.d.ts:39187:type FormDataEntryValue = File | string;
  functions\node_modules\typescript\lib\lib.dom.d.ts:39188:type GLbitfield = number;
  functions\node_modules\typescript\lib\lib.dom.d.ts:39189:type GLboolean = boolean;
  functions\node_modules\typescript\lib\lib.dom.d.ts:39291:type EndOfStreamError = "decode" | "network";
  functions\node_modules\typescript\lib\lib.dom.d.ts:39292:type EndingType = "native" | "transparent";
> functions\node_modules\typescript\lib\lib.dom.d.ts:39293:type FileSystemHandleKind = "directory" | "file";
  functions\node_modules\typescript\lib\lib.dom.d.ts:39294:type FillLightMode = "auto" | "flash" | "off";
  functions\node_modules\typescript\lib\lib.dom.d.ts:39295:type FillMode = "auto" | "backwards" | "both" | "forwards" 
| "none";
  functions\node_modules\typescript\lib\lib.dom.d.ts:39296:type FontDisplay = "auto" | "block" | "fallback" | 
"optional" | "swap";
  functions\node_modules\typescript\lib\lib.dom.d.ts:39297:type FontFaceLoadStatus = "error" | "loaded" | "loading" | 
"unloaded";
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4390:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4391:declare var FileSystemDirectoryHandle: {
> functions\node_modules\typescript\lib\lib.webworker.d.ts:4392:    prototype: FileSystemDirectoryHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4393:    new(): FileSystemDirectoryHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4394:};
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4395:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4396:/**
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4423:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4424:declare var FileSystemFileHandle: {
> functions\node_modules\typescript\lib\lib.webworker.d.ts:4425:    prototype: FileSystemFileHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4426:    new(): FileSystemFileHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4427:};
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4428:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4429:/**
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4455:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4456:declare var FileSystemHandle: {
> functions\node_modules\typescript\lib\lib.webworker.d.ts:4457:    prototype: FileSystemHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4458:    new(): FileSystemHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4459:};
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4460:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4461:/**
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4505:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4506:declare var FileSystemSyncAccessHandle: {
> functions\node_modules\typescript\lib\lib.webworker.d.ts:4507:    prototype: FileSystemSyncAccessHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4508:    new(): FileSystemSyncAccessHandle;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4509:};
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4510:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4511:/**
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4537:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4538:declare var FileSystemWritableFileStream: {
> functions\node_modules\typescript\lib\lib.webworker.d.ts:4539:    prototype: FileSystemWritableFileStream;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4540:    new(): FileSystemWritableFileStream;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4541:};
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4542:
  functions\node_modules\typescript\lib\lib.webworker.d.ts:4543:/**
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13025:type EpochTimeStamp = number;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13026:type EventListenerOrEventListenerObject = 
EventListener | EventListenerObject;
> functions\node_modules\typescript\lib\lib.webworker.d.ts:13027:type FileSystemWriteChunkType = BufferSource | Blob | 
string | WriteParams;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13028:type Float32List = Float32Array<ArrayBufferLike> | 
GLfloat[];
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13029:type FormDataEntryValue = File | string;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13030:type GLbitfield = number;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13031:type GLboolean = boolean;
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13090:type EncodedVideoChunkType = "delta" | "key";
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13091:type EndingType = "native" | "transparent";
> functions\node_modules\typescript\lib\lib.webworker.d.ts:13092:type FileSystemHandleKind = "directory" | "file";
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13093:type FontDisplay = "auto" | "block" | "fallback" | 
"optional" | "swap";
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13094:type FontFaceLoadStatus = "error" | "loaded" | 
"loading" | "unloaded";
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13095:type FontFaceSetLoadStatus = "loaded" | "loading";
  functions\node_modules\typescript\lib\lib.webworker.d.ts:13096:type FrameType = "auxiliary" | "nested" | "none" | 
"top-level";
  functions\node_modules\typescript\lib\typescript.d.ts:10125:         *
  functions\node_modules\typescript\lib\typescript.d.ts:10126:         * While these represent the majority of 
syntax-related diagnostics, there are some
> functions\node_modules\typescript\lib\typescript.d.ts:10127:         * that require the type system, which will be 
present in `getSemanticDiagnostics`.
  functions\node_modules\typescript\lib\typescript.d.ts:10128:         *
  functions\node_modules\typescript\lib\typescript.d.ts:10129:         * @param fileName A path to the file you want 
syntactic diagnostics for
  functions\node_modules\typescript\lib\typescript.d.ts:10130:         */
  functions\node_modules\typescript\lib\typescript.d.ts:10131:        getSyntacticDiagnostics(fileName: string): 
DiagnosticWithLocation[];
  functions\node_modules\typescript\lib\typescript.d.ts:10132:        /**
> functions\node_modules\typescript\lib\typescript.d.ts:10133:         * Gets warnings or errors indicating type 
system issues in a given file.
> functions\node_modules\typescript\lib\typescript.d.ts:10134:         * Requesting semantic diagnostics may start up 
the type system and
  functions\node_modules\typescript\lib\typescript.d.ts:10135:         * run deferred work, so the first call may take 
longer than subsequent calls.
  functions\node_modules\typescript\lib\typescript.d.ts:10136:         *
  functions\node_modules\typescript\lib\typescript.d.ts:10137:         * Unlike the other get*Diagnostics functions, 
these diagnostics can potentially not
  functions\node_modules\typescript\lib\typescript.d.ts:10138:         * include a reference to a source file. 
Specifically, the first time this is called,
  functions\test\update_message_preview.test.ts:206:
  functions\test\update_message_preview.test.ts:207:  test('system type uses textBody like text type', () => {
> functions\test\update_message_preview.test.ts:208:    expect(derivePreview({ type: 'system', textBody: 'Order 
confirmed' }))
  functions\test\update_message_preview.test.ts:209:      .toBe('Order confirmed');
  functions\test\update_message_preview.test.ts:210:  });
  functions\test\update_message_preview.test.ts:211:
  functions\test\update_message_preview.test.ts:212:  test('empty text falls back to default Hindi placeholder', () => 
{
  functions\test\update_message_preview.test.ts:261:  });
  functions\test\update_message_preview.test.ts:262:
> functions\test\update_message_preview.test.ts:263:  test('r2 (Codex r2 #1) — price-acceptance flow with 
authorRole="system" but customer authorUid → routed to shopkeeper unread', async () => {
> functions\test\update_message_preview.test.ts:264:    // The price-acceptance flow legitimately writes 
authorRole='system'
  functions\test\update_message_preview.test.ts:265:    // with the customer's authorUid. The pre-r2 form 
(authorRole-based
  functions\test\update_message_preview.test.ts:266:    // routing) would have skipped the unread increment because 
'system'
  functions\test\update_message_preview.test.ts:267:    // is not in {customer,bhaiya,beta,munshi}. After r2 the 
trust-bound
  functions\test\update_message_preview.test.ts:268:    // authorUid+customerUid comparison correctly routes to 
shopkeeper.
  functions\test\update_message_preview.test.ts:274:          proposedPrice: 22000,
  functions\test\update_message_preview.test.ts:275:          authorUid: 'alice', // customer
> functions\test\update_message_preview.test.ts:276:          authorRole: 'system', // legitimately written by 
price-acceptance flow
  functions\test\update_message_preview.test.ts:277:        },
  functions\test\update_message_preview.test.ts:278:      }),
  functions\test\update_message_preview.test.ts:279:    );
  functions\test\update_message_preview.test.ts:280:    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
  functions\test\update_message_preview.test.ts:303:      makeEvent({
  functions\test\update_message_preview.test.ts:304:        data: {
> functions\test\update_message_preview.test.ts:305:          type: 'system',
  functions\test\update_message_preview.test.ts:306:          textBody: 'Order locked',
  functions\test\update_message_preview.test.ts:307:          authorUid: 'op-shop_1-owner',
  functions\test\update_message_preview.test.ts:308:        },
  functions\test\update_message_preview.test.ts:309:      }),



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern \"project\\.unread|unreadCountForShopkeeper|unreadCountForCustomer\" -CaseSensitive:"'$false -Context 2,3 | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2647ms:

  apps\customer_app\lib\features\chat\chat_controller.dart:13://
  apps\customer_app\lib\features\chat\chat_controller.dart:14:// Per P2.5 AC #4:
> apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + 
lastMessageAt + unreadCountForShopkeeper
  apps\customer_app\lib\features\chat\chat_controller.dart:16://   - These are system-owned fields — in v1 the Cloud 
Function handles them.
  apps\customer_app\lib\features\chat\chat_controller.dart:17://     The controller writes the Message only; the Cloud 
Function triggers
  apps\customer_app\lib\features\chat\chat_controller.dart:18://     on new messages to update the Project and 
ChatThread system fields.
  apps\customer_app\lib\features\chat\chat_controller.dart:129:        'participantUids': [user.uid],
  apps\customer_app\lib\features\chat\chat_controller.dart:130:        'createdAt': FieldValue.serverTimestamp(),
> apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\chat\chat_controller.dart:133:      };
  apps\customer_app\lib\features\chat\chat_controller.dart:134:      await threadRef.set(threadData);
  apps\customer_app\lib\features\chat\chat_controller.dart:135:      thread = ChatThread(
  apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
  apps\customer_app\lib\features\chat\chat_controller.dart:152:      _projectId,
> apps\customer_app\lib\features\chat\chat_controller.dart:153:      const 
ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  apps\customer_app\lib\features\chat\chat_controller.dart:154:    );
  apps\customer_app\lib\features\chat\chat_controller.dart:155:
  apps\customer_app\lib\features\chat\chat_controller.dart:156:    // Start listening to messages in real-time.
  apps\customer_app\lib\features\project\draft_controller.dart:285:      'lineItemsCount': items.length,
  apps\customer_app\lib\features\project\draft_controller.dart:286:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\project\draft_controller.dart:289:      'createdAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:290:      'updatedAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:291:    };
  packages\lib_core\lib\src\models\chat_thread.dart:22:    DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.dart:23:    String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread.dart:26:  }) = _ChatThread;
  packages\lib_core\lib\src\models\chat_thread.dart:27:
  packages\lib_core\lib\src\models\chat_thread.dart:28:  factory ChatThread.fromJson(Map<String, dynamic> json) =>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:30:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:31:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:32:  int get unreadCountForCustomer => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:33:  int get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:34:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:35:  /// Serializes this ChatThread to a JSON map.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:36:  Map<String, dynamic> toJson() => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:59:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:60:      String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:61:      int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:62:      int unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:63:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:64:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:65:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:87:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:88:    Object? lastMessagePreview = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:89:    Object? unreadCountForCustomer = null,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:90:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:91:  }) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:92:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:93:      threadId: null == threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:127:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:128:              as String?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:129:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:130:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:131:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:132:              as int,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:133:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:134:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:135:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:136:              as int,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:137:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:138:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:157:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:158:      String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:159:      int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:160:      int unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:161:}
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:162:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:163:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:183:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:184:    Object? lastMessagePreview = freezed,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:185:    Object? unreadCountForCustomer = null,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:186:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:187:  }) {
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:188:    return _then(_$ChatThreadImpl(
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:189:      threadId: null == threadId
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:223:          : lastMessagePreview // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:224:              as String?,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:225:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:226:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:227:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:228:              as int,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:229:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:230:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:231:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:232:              as int,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:233:    ));
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:234:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:248:      this.lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:249:      this.lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:250:      this.unreadCountForCustomer = 0,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:251:      this.unreadCountForShopkeeper = 0})
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:252:      : _participantUids = participantUids;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:253:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:254:  factory _$ChatThreadImpl.fromJson(Map<String, 
dynamic> json) =>
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:281:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:282:  @JsonKey()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:283:  final int unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:284:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:285:  @JsonKey()
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:286:  final int unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:287:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:288:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:289:  String toString() {
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:290:    return 'ChatThread(threadId: $threadId, shopId: 
$shopId, projectId: $projectId, customerUid: $customerUid, customerDisplayName: $customerDisplayName, participantUids: 
$participantUids, createdAt: $createdAt, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, 
unreadCountForCustomer: $unreadCountForCustomer, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:291:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:292:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:293:  @override
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:313:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:314:                other.lastMessagePreview == 
lastMessagePreview) &&
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:315:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:316:                other.unreadCountForCustomer == 
unreadCountForCustomer) &&
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:317:            (identical(
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:318:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:319:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:320:  }
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:321:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:322:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:333:      lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:334:      lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:335:      unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:336:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:337:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:338:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:339:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:363:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:364:      final String? lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:365:      final int unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:366:      final int unreadCountForShopkeeper}) = 
_$ChatThreadImpl;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:367:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:368:  factory _ChatThread.fromJson(Map<String, dynamic> 
json) =
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:369:      _$ChatThreadImpl.fromJson;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:388:  String? get lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:389:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:390:  int get unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:391:  @override
> packages\lib_core\lib\src\models\chat_thread.freezed.dart:392:  int get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:393:
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:394:  /// Create a copy of ChatThread
  packages\lib_core\lib\src\models\chat_thread.freezed.dart:395:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\chat_thread.g.dart:22:          : DateTime.parse(json['lastMessageAt'] as String),
  packages\lib_core\lib\src\models\chat_thread.g.dart:23:      lastMessagePreview: json['lastMessagePreview'] as 
String?,
> packages\lib_core\lib\src\models\chat_thread.g.dart:24:      unreadCountForCustomer:
> packages\lib_core\lib\src\models\chat_thread.g.dart:25:          (json['unreadCountForCustomer'] as num?)?.toInt() 
?? 0,
> packages\lib_core\lib\src\models\chat_thread.g.dart:26:      unreadCountForShopkeeper:
> packages\lib_core\lib\src\models\chat_thread.g.dart:27:          (json['unreadCountForShopkeeper'] as num?)?.toInt() 
?? 0,
  packages\lib_core\lib\src\models\chat_thread.g.dart:28:    );
  packages\lib_core\lib\src\models\chat_thread.g.dart:29:
  packages\lib_core\lib\src\models\chat_thread.g.dart:30:Map<String, dynamic> _$$ChatThreadImplToJson(_$ChatThreadImpl 
instance) =>
  packages\lib_core\lib\src\models\chat_thread.g.dart:39:      'lastMessageAt': 
instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\chat_thread.g.dart:40:      'lastMessagePreview': instance.lastMessagePreview,
> packages\lib_core\lib\src\models\chat_thread.g.dart:41:      'unreadCountForCustomer': 
instance.unreadCountForCustomer,
> packages\lib_core\lib\src\models\chat_thread.g.dart:42:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread.g.dart:43:    };
  packages\lib_core\lib\src\models\chat_thread_patch.dart:3://
  packages\lib_core\lib\src\models\chat_thread_patch.dart:4:// Per PRD Standing Rule 11 and SAD §9, same shape as 
Project patches:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: 
unreadCountForCustomer only
> packages\lib_core\lib\src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper 
+ participant mgmt
  packages\lib_core\lib\src\models\chat_thread_patch.dart:7://   - System patches: lastMessageAt, lastMessagePreview 
(Cloud Function only)
  packages\lib_core\lib\src\models\chat_thread_patch.dart:8://
  packages\lib_core\lib\src\models\chat_thread_patch.dart:9:// See `project_patch.dart` for the design rationale on 
why these are three
  packages\lib_core\lib\src\models\chat_thread_patch.dart:18:class ChatThreadParticipantPatch with 
_$ChatThreadParticipantPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:19:  const factory ChatThreadParticipantPatch({
> packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
  packages\lib_core\lib\src\models\chat_thread_patch.dart:21:  }) = _ChatThreadParticipantPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:22:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:23:  const ChatThreadParticipantPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:25:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:26:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = 
unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:29:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:30:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:31:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:35:class ChatThreadOperatorPatch with 
_$ChatThreadOperatorPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:36:  const factory ChatThreadOperatorPatch({
> packages\lib_core\lib\src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.dart:38:    List<String>? participantUids,
  packages\lib_core\lib\src\models\chat_thread_patch.dart:39:  }) = _ChatThreadOperatorPatch;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:40:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:43:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:44:    final out = <String, Object?>{};
> packages\lib_core\lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
> packages\lib_core\lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:47:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:48:    if (participantUids != null) out['participantUids'] = 
participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:49:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:17:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:18:mixin _$ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:19:  int? get unreadCountForCustomer => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:20:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:21:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:22:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:33:          ChatThreadParticipantPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:34:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:35:  $Res call({int? unreadCountForCustomer});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:36:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:37:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:38:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:52:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:53:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:54:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:55:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:56:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:57:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:58:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:59:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:60:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:61:    ) as $Val);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:62:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:72:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:73:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:74:  $Res call({int? unreadCountForCustomer});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:75:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:76:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:77:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:90:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:91:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:92:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:93:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:94:    return _then(_$ChatThreadParticipantPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:95:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:96:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:97:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:98:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:99:    ));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:100:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:104:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:105:class _$ChatThreadParticipantPatchImpl extends 
_ChatThreadParticipantPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:106:  const 
_$ChatThreadParticipantPatchImpl({this.unreadCountForCustomer})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:107:      : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:108:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:109:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:110:  final int? unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:111:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:112:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:113:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:114:    return 
'ChatThreadParticipantPatch(unreadCountForCustomer: $unreadCountForCustomer)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:115:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:116:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:117:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:120:        (other.runtimeType == runtimeType &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:121:            other is 
_$ChatThreadParticipantPatchImpl &&
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:122:            
(identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:123:                other.unreadCountForCustomer == 
unreadCountForCustomer));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:124:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:125:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:126:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:127:  int get hashCode => Object.hash(runtimeType, 
unreadCountForCustomer);
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:128:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:129:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:130:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:139:abstract class _ChatThreadParticipantPatch 
extends ChatThreadParticipantPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:140:  const factory _ChatThreadParticipantPatch(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:141:      {final int? unreadCountForCustomer}) = 
_$ChatThreadParticipantPatchImpl;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:142:  const _ChatThreadParticipantPatch._() : 
super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:143:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:144:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:145:  int? get unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:146:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:147:  /// Create a copy of ChatThreadParticipantPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:148:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:155:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:156:mixin _$ChatThreadOperatorPatch {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:157:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:158:  List<String>? get participantUids => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:159:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:160:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:171:      
_$ChatThreadOperatorPatchCopyWithImpl<$Res, ChatThreadOperatorPatch>;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:172:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:173:  $Res call({int? unreadCountForShopkeeper, 
List<String>? participantUids});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:174:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:175:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:176:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:190:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:191:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:192:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:193:    Object? participantUids = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:194:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:195:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:196:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:197:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:198:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:199:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:200:      participantUids: freezed == participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:201:          ? _value.participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:215:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:216:  @useResult
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:217:  $Res call({int? unreadCountForShopkeeper, 
List<String>? participantUids});
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:218:}
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:219:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:220:/// @nodoc
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:233:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:234:  $Res call({
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:235:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:236:    Object? participantUids = freezed,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:237:  }) {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:238:    return _then(_$ChatThreadOperatorPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:239:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:240:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:241:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:242:              as int?,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:243:      participantUids: freezed == participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:244:          ? _value._participantUids
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:253:class _$ChatThreadOperatorPatchImpl extends 
_ChatThreadOperatorPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:254:  const _$ChatThreadOperatorPatchImpl(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:255:      {this.unreadCountForShopkeeper, final 
List<String>? participantUids})
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:256:      : _participantUids = participantUids,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:257:        super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:258:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:259:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:260:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:261:  final List<String>? _participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:262:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:263:  List<String>? get participantUids {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:271:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:272:  String toString() {
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:273:    return 
'ChatThreadOperatorPatch(unreadCountForShopkeeper: $unreadCountForShopkeeper, participantUids: $participantUids)';
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:274:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:275:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:276:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:280:            other is 
_$ChatThreadOperatorPatchImpl &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:281:            (identical(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:282:                    
other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:283:                other.unreadCountForShopkeeper 
== unreadCountForShopkeeper) &&
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:284:            const DeepCollectionEquality()
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:285:                .equals(other._participantUids, 
_participantUids));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:286:  }
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:287:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:288:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:289:  int get hashCode => Object.hash(runtimeType, 
unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:290:      const 
DeepCollectionEquality().hash(_participantUids));
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:291:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:292:  /// Create a copy of ChatThreadOperatorPatch
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:302:abstract class _ChatThreadOperatorPatch extends 
ChatThreadOperatorPatch {
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:303:  const factory _ChatThreadOperatorPatch(
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:304:      {final int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:305:      final List<String>? participantUids}) = 
_$ChatThreadOperatorPatchImpl;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:306:  const _ChatThreadOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:307:
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:308:  @override
> packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:309:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:310:  @override
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:311:  List<String>? get participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:312:
  packages\lib_core\lib\src\models\project.dart:46:///
  packages\lib_core\lib\src\models\project.dart:47:/// Field partition (SAD §9 v1.0.4):
> packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
  packages\lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, 
`amountReceivedByShop`,
  packages\lib_core\lib\src\models\project.dart:50:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  packages\lib_core\lib\src\models\project.dart:51:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
  packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
> packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
  packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:56:///
  packages\lib_core\lib\src\models\project.dart:74:
  packages\lib_core\lib\src\models\project.dart:75:    /// Customer-owned. Reset to 0 on open by the customer.
> packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.dart:77:
  packages\lib_core\lib\src\models\project.dart:78:    // ---- Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.dart:79:
  packages\lib_core\lib\src\models\project.dart:117:
  packages\lib_core\lib\src\models\project.dart:118:    /// Operator-owned. Reset to 0 on open by any operator.
> packages\lib_core\lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.dart:120:
  packages\lib_core\lib\src\models\project.dart:121:    // ---- System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.dart:122:
  packages\lib_core\lib\src\models\project.freezed.dart:32:
  packages\lib_core\lib\src\models\project.freezed.dart:33:  /// Customer-owned. Reset to 0 on open by the customer.
> packages\lib_core\lib\src\models\project.freezed.dart:34:  int get unreadCountForCustomer =>
  packages\lib_core\lib\src\models\project.freezed.dart:35:      throw _privateConstructorUsedError; // ---- 
Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:36:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:37:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:73:
  packages\lib_core\lib\src\models\project.freezed.dart:74:  /// Operator-owned. Reset to 0 on open by any operator.
> packages\lib_core\lib\src\models\project.freezed.dart:75:  int get unreadCountForShopkeeper =>
  packages\lib_core\lib\src\models\project.freezed.dart:76:      throw _privateConstructorUsedError; // ---- 
System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:77:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:78:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:108:      String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:109:      String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:110:      int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:111:      ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:112:      int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:113:      int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:123:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:125:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:126:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:127:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:128:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:150:    Object? customerUid = null,
  packages\lib_core\lib\src\models\project.freezed.dart:151:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:152:    Object? unreadCountForCustomer = null,
  packages\lib_core\lib\src\models\project.freezed.dart:153:    Object? state = null,
  packages\lib_core\lib\src\models\project.freezed.dart:154:    Object? totalAmount = null,
  packages\lib_core\lib\src\models\project.freezed.dart:155:    Object? amountReceivedByShop = null,
  packages\lib_core\lib\src\models\project.freezed.dart:165:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:167:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:168:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:169:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:170:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:192:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:193:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:194:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:195:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:196:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:197:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:198:      state: null == state
  packages\lib_core\lib\src\models\project.freezed.dart:199:          ? _value.state
  packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:253:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:254:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:255:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:256:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:257:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:258:      lastMessagePreview: freezed == lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:259:          ? _value.lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:289:      String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:290:      String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:291:      int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:292:      ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:293:      int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:294:      int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:304:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:306:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:307:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:308:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:309:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:329:    Object? customerUid = null,
  packages\lib_core\lib\src\models\project.freezed.dart:330:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:331:    Object? unreadCountForCustomer = null,
  packages\lib_core\lib\src\models\project.freezed.dart:332:    Object? state = null,
  packages\lib_core\lib\src\models\project.freezed.dart:333:    Object? totalAmount = null,
  packages\lib_core\lib\src\models\project.freezed.dart:334:    Object? amountReceivedByShop = null,
  packages\lib_core\lib\src\models\project.freezed.dart:344:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:346:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:347:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:348:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:349:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:371:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:372:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:373:      unreadCountForCustomer: null == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:374:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project.freezed.dart:375:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:376:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:377:      state: null == state
  packages\lib_core\lib\src\models\project.freezed.dart:378:          ? _value.state
  packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:432:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:433:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:434:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project.freezed.dart:435:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:436:              as int,
  packages\lib_core\lib\src\models\project.freezed.dart:437:      lastMessagePreview: freezed == lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:438:          ? _value.lastMessagePreview
  packages\lib_core\lib\src\models\project.freezed.dart:464:      required this.customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:465:      this.occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:466:      this.unreadCountForCustomer = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:467:      this.state = ProjectState.draft,
  packages\lib_core\lib\src\models\project.freezed.dart:468:      this.totalAmount = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:469:      this.amountReceivedByShop = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:479:      this.paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:481:      this.unreadCountForShopkeeper = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:482:      this.lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:483:      this.lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:484:      this.updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:508:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:509:  @JsonKey()
> packages\lib_core\lib\src\models\project.freezed.dart:510:  final int unreadCountForCustomer;
  packages\lib_core\lib\src\models\project.freezed.dart:511:// ---- Operator-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:512:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:513:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:576:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:577:  @JsonKey()
> packages\lib_core\lib\src\models\project.freezed.dart:578:  final int unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project.freezed.dart:579:// ---- System-owned fields (Cloud Function writes only) 
----
  packages\lib_core\lib\src\models\project.freezed.dart:580:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:581:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:597:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:598:  String toString() {
> packages\lib_core\lib\src\models\project.freezed.dart:599:    return 'Project(projectId: $projectId, shopId: 
$shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: 
$unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, 
lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, 
customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: 
$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
$unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: 
$updatedAt, createdAt: $createdAt)';
  packages\lib_core\lib\src\models\project.freezed.dart:600:  }
  packages\lib_core\lib\src\models\project.freezed.dart:601:
  packages\lib_core\lib\src\models\project.freezed.dart:602:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:614:            (identical(other.occasion, occasion) ||
  packages\lib_core\lib\src\models\project.freezed.dart:615:                other.occasion == occasion) &&
> packages\lib_core\lib\src\models\project.freezed.dart:616:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\project.freezed.dart:617:                other.unreadCountForCustomer == 
unreadCountForCustomer) &&
  packages\lib_core\lib\src\models\project.freezed.dart:618:            (identical(other.state, state) || other.state 
== state) &&
  packages\lib_core\lib\src\models\project.freezed.dart:619:            (identical(other.totalAmount, totalAmount) ||
  packages\lib_core\lib\src\models\project.freezed.dart:620:                other.totalAmount == totalAmount) &&
  packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project.freezed.dart:644:            (identical(
> packages\lib_core\lib\src\models\project.freezed.dart:645:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\project.freezed.dart:646:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper) &&
  packages\lib_core\lib\src\models\project.freezed.dart:647:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
  packages\lib_core\lib\src\models\project.freezed.dart:648:                other.lastMessagePreview == 
lastMessagePreview) &&
  packages\lib_core\lib\src\models\project.freezed.dart:649:            (identical(other.lastMessageAt, lastMessageAt) 
||
  packages\lib_core\lib\src\models\project.freezed.dart:664:        customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:665:        occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:666:        unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:667:        state,
  packages\lib_core\lib\src\models\project.freezed.dart:668:        totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:669:        amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:679:        paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:681:        unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:682:        lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:683:        lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:684:        updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:709:      required final String customerUid,
  packages\lib_core\lib\src\models\project.freezed.dart:710:      final String? occasion,
> packages\lib_core\lib\src\models\project.freezed.dart:711:      final int unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.freezed.dart:712:      final ProjectState state,
  packages\lib_core\lib\src\models\project.freezed.dart:713:      final int totalAmount,
  packages\lib_core\lib\src\models\project.freezed.dart:714:      final int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.freezed.dart:724:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project.freezed.dart:726:      final int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:727:      final String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:728:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:729:      final DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:749:  /// Customer-owned. Reset to 0 on open by the customer.
  packages\lib_core\lib\src\models\project.freezed.dart:750:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:751:  int get unreadCountForCustomer; // ---- Operator-owned 
fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.freezed.dart:752:  /// Operator-owned. State machine transitions are gated 
by security rules
  packages\lib_core\lib\src\models\project.freezed.dart:753:  /// (special-cased `draft → cancelled` by customer is 
allowed via
  packages\lib_core\lib\src\models\project.freezed.dart:754:  /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.freezed.dart:804:  /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.freezed.dart:805:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:806:  int get unreadCountForShopkeeper; // ---- System-owned 
fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:807:  /// System-owned. Short preview of the most recent chat 
message for
  packages\lib_core\lib\src\models\project.freezed.dart:808:  /// Project list rendering without an extra read.
  packages\lib_core\lib\src\models\project.freezed.dart:809:  @override
  packages\lib_core\lib\src\models\project.g.dart:14:      customerUid: json['customerUid'] as String,
  packages\lib_core\lib\src\models\project.g.dart:15:      occasion: json['occasion'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:16:      unreadCountForCustomer:
> packages\lib_core\lib\src\models\project.g.dart:17:          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\models\project.g.dart:18:      state: $enumDecodeNullable(_$ProjectStateEnumMap, 
json['state']) ??
  packages\lib_core\lib\src\models\project.g.dart:19:          ProjectState.draft,
  packages\lib_core\lib\src\models\project.g.dart:20:      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\models\project.g.dart:43:      paymentMethod: json['paymentMethod'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:45:      unreadCountForShopkeeper:
> packages\lib_core\lib\src\models\project.g.dart:46:          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 
0,
  packages\lib_core\lib\src\models\project.g.dart:47:      lastMessagePreview: json['lastMessagePreview'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:48:      lastMessageAt: json['lastMessageAt'] == null
  packages\lib_core\lib\src\models\project.g.dart:49:          ? null
  packages\lib_core\lib\src\models\project.g.dart:62:      'customerUid': instance.customerUid,
  packages\lib_core\lib\src\models\project.g.dart:63:      'occasion': instance.occasion,
> packages\lib_core\lib\src\models\project.g.dart:64:      'unreadCountForCustomer': instance.unreadCountForCustomer,
  packages\lib_core\lib\src\models\project.g.dart:65:      'state': _$ProjectStateEnumMap[instance.state]!,
  packages\lib_core\lib\src\models\project.g.dart:66:      'totalAmount': instance.totalAmount,
  packages\lib_core\lib\src\models\project.g.dart:67:      'amountReceivedByShop': instance.amountReceivedByShop,
  packages\lib_core\lib\src\models\project.g.dart:77:      'paymentMethod': instance.paymentMethod,
  packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
> packages\lib_core\lib\src\models\project.g.dart:79:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.g.dart:80:      'lastMessagePreview': instance.lastMessagePreview,
  packages\lib_core\lib\src\models\project.g.dart:81:      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:82:      'updatedAt': instance.updatedAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project_patch.dart:38:///
  packages\lib_core\lib\src\models\project_patch.dart:39:/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` 
(at creation only),
> packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are 
immutable-against-replay
> packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and 
`unreadCountForCustomer` is monotonic.
  packages\lib_core\lib\src\models\project_patch.dart:42:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:43:class ProjectCustomerPatch with _$ProjectCustomerPatch {
  packages\lib_core\lib\src\models\project_patch.dart:44:  const factory ProjectCustomerPatch({
  packages\lib_core\lib\src\models\project_patch.dart:50:    /// from customer side (the incrementing happens via 
new-message Cloud
  packages\lib_core\lib\src\models\project_patch.dart:51:    /// Function writing to the operator's unread field, not 
the customer's).
> packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
  packages\lib_core\lib\src\models\project_patch.dart:53:  }) = _ProjectCustomerPatch;
  packages\lib_core\lib\src\models\project_patch.dart:54:
  packages\lib_core\lib\src\models\project_patch.dart:55:  const ProjectCustomerPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:59:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:60:    if (occasion != null) out['occasion'] = occasion;
> packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
> packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.dart:63:    }
  packages\lib_core\lib\src\models\project_patch.dart:64:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:65:  }
  packages\lib_core\lib\src\models\project_patch.dart:233:    String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project_patch.dart:236:  }) = _ProjectOperatorPatch;
  packages\lib_core\lib\src\models\project_patch.dart:237:
  packages\lib_core\lib\src\models\project_patch.dart:238:  const ProjectOperatorPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = 
paymentMethod;
  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
udhaarLedgerId;
> packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
> packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.dart:264:    }
  packages\lib_core\lib\src\models\project_patch.dart:265:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:266:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:24:  /// from customer side (the incrementing happens 
via new-message Cloud
  packages\lib_core\lib\src\models\project_patch.freezed.dart:25:  /// Function writing to the operator's unread 
field, not the customer's).
> packages\lib_core\lib\src\models\project_patch.freezed.dart:26:  int? get unreadCountForCustomer => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:27:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:28:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:29:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:39:      _$ProjectCustomerPatchCopyWithImpl<$Res, 
ProjectCustomerPatch>;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:40:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:41:  $Res call({String? occasion, int? 
unreadCountForCustomer});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:42:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:43:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:44:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:59:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:60:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:61:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:62:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:63:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:64:      occasion: freezed == occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:66:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:67:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:68:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:69:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:70:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:71:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:72:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:73:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:82:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:83:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:84:  $Res call({String? occasion, int? 
unreadCountForCustomer});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:85:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:86:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:87:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:99:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:100:    Object? occasion = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:101:    Object? unreadCountForCustomer = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:102:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:103:    return _then(_$ProjectCustomerPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:104:      occasion: freezed == occasion
  packages\lib_core\lib\src\models\project_patch.freezed.dart:106:          : occasion // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:107:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:108:      unreadCountForCustomer: freezed == 
unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:109:          ? _value.unreadCountForCustomer
> packages\lib_core\lib\src\models\project_patch.freezed.dart:110:          : unreadCountForCustomer // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:111:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:112:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:113:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:117:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:118:class _$ProjectCustomerPatchImpl extends 
_ProjectCustomerPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:119:  const _$ProjectCustomerPatchImpl({this.occasion, 
this.unreadCountForCustomer})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:120:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:121:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:122:  /// Write-once at Project creation. Attempting to 
change after the Project
  packages\lib_core\lib\src\models\project_patch.freezed.dart:129:  /// Function writing to the operator's unread 
field, not the customer's).
  packages\lib_core\lib\src\models\project_patch.freezed.dart:130:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:131:  final int? unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:132:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:133:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:134:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:135:    return 'ProjectCustomerPatch(occasion: 
$occasion, unreadCountForCustomer: $unreadCountForCustomer)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:136:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:137:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:138:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:143:            (identical(other.occasion, occasion) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:144:                other.occasion == occasion) &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:145:            (identical(other.unreadCountForCustomer, 
unreadCountForCustomer) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:146:                other.unreadCountForCustomer == 
unreadCountForCustomer));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:147:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:148:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:149:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:150:  int get hashCode =>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:151:      Object.hash(runtimeType, occasion, 
unreadCountForCustomer);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:152:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:153:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:154:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:165:  const factory _ProjectCustomerPatch(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:166:      {final String? occasion,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:167:      final int? unreadCountForCustomer}) = 
_$ProjectCustomerPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:168:  const _ProjectCustomerPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:169:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:170:  /// Write-once at Project creation. Attempting to 
change after the Project
  packages\lib_core\lib\src\models\project_patch.freezed.dart:177:  /// Function writing to the operator's unread 
field, not the customer's).
  packages\lib_core\lib\src\models\project_patch.freezed.dart:178:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:179:  int? get unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:180:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:181:  /// Create a copy of ProjectCustomerPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:182:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:804:  String? get paymentMethod => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:806:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:807:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:808:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:809:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:834:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:836:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:837:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:838:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:839:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:867:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:869:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:870:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:871:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:872:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:927:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:928:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:929:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:930:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:931:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:932:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:933:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:957:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:959:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:960:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:961:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:962:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:987:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:988:    Object? udhaarLedgerId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:989:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:990:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:991:    return _then(_$ProjectOperatorPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:992:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1046:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1047:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1048:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1049:          ? _value.unreadCountForShopkeeper
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1050:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1051:              as int?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1052:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1053:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1072:      this.paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1073:      this.udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1074:      this.unreadCountForShopkeeper})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1075:      : _lineItems = lineItems,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1076:        super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1077:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1116:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1117:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1118:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1119:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1120:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1121:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:    return 'ProjectOperatorPatch(state: $state, 
totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: 
$committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: 
$customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, 
paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1123:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1124:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1125:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1155:                other.udhaarLedgerId == 
udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1156:            (identical(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1157:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1158:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1159:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1160:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1161:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1176:      paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1177:      udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1178:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1179:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1180:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1181:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1205:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1206:      final String? udhaarLedgerId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1207:      final int? unreadCountForShopkeeper}) = 
_$ProjectOperatorPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1208:  const _ProjectOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1209:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1210:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1240:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1241:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1242:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1243:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1244:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1245:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\repositories\project_repo.dart:566:      'lineItemsCount': items.length,
  packages\lib_core\lib\src\repositories\project_repo.dart:567:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> packages\lib_core\lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
> packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:570:      'createdAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:571:      'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:572:    };
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:24:  // Compiles 
cleanly — customer can construct its own participant patch.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:25:  const 
okParticipantPatch =
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26:      
ChatThreadParticipantPatch(unreadCountForCustomer: 0);
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:27:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:28:  // The 
following lines are DELIBERATELY broken to trigger compile errors.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:29:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:31:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:32:  // const 
illegalOperatorPatch = ChatThreadOperatorPatch(
> packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33:  //   
unreadCountForShopkeeper: 5,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:34:  //   
participantUids: <String>['uid_a', 'uid_b'],
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:35:  // );
  packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:36:  //
  packages\lib_core\test\repositories\project_repo_test.dart:50:      'amountReceivedByShop': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:51:      'lineItems': lineItems,
> packages\lib_core\test\repositories\project_repo_test.dart:52:      'unreadCountForCustomer': 0,
> packages\lib_core\test\repositories\project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:54:      'createdAt': Timestamp.fromDate(DateTime(2026, 
4, 12)),
  packages\lib_core\test\repositories\project_repo_test.dart:55:    });
  packages\lib_core\test\repositories\project_repo_test.dart:56:    return ref.id;
  packages\lib_core\test\repositories\project_repo_test.dart:257:        'amountReceivedByShop': amountReceivedByShop,
  packages\lib_core\test\repositories\project_repo_test.dart:258:        'lineItems': <Map<String, dynamic>>[],
> packages\lib_core\test\repositories\project_repo_test.dart:259:        'unreadCountForCustomer': 0,
> packages\lib_core\test\repositories\project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,
  packages\lib_core\test\repositories\project_repo_test.dart:261:        'createdAt': 
Timestamp.fromDate(DateTime(2026, 4, 12)),
  packages\lib_core\test\repositories\project_repo_test.dart:262:      });
  packages\lib_core\test\repositories\project_repo_test.dart:263:      return ref.id;
  packages\lib_core\test\cross_tenant_integrity_test.dart:197:        const patch = ProjectCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:198:          occasion: 'shaadi',
> packages\lib_core\test\cross_tenant_integrity_test.dart:199:          unreadCountForCustomer: 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:200:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:201:        final map = patch.toFirestoreMap();
> packages\lib_core\test\cross_tenant_integrity_test.dart:202:        expect(map.keys, containsAll(['occasion', 
'unreadCountForCustomer']));
  packages\lib_core\test\cross_tenant_integrity_test.dart:203:        // Must NOT emit operator or system fields.
  packages\lib_core\test\cross_tenant_integrity_test.dart:204:        expect(map.keys, isNot(contains('state')));
  packages\lib_core\test\cross_tenant_integrity_test.dart:205:        expect(map.keys, isNot(contains('totalAmount')));



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages/lib_core/lib/src | Where-Object { $_.FullName -notlike '"'*freezed.dart' -and "'$_.FullName -notlike '"'*.g.dart' } | Select-String -Pattern \"unreadCountForShopkeeper|unreadCountForCustomer\" -CaseSensitive:"'$false | ForEach-Object { '"'{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2542ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:15: //   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:131: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:132: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:153: const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:287: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:288: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:24: @Default(0) int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:25: @Default(0) int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:5: //   - Participant (customer) patches: unreadCountForCustomer only
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:6: //   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:20: int? unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:27: if (unreadCountForCustomer != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:28: out['unreadCountForCustomer'] = unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:37: int? unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:45: if (unreadCountForShopkeeper != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:46: out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:48: ///   Customer-owned: `occasion`, `unreadCountForCustomer`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:53: ///                   `unreadCountForShopkeeper`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:76: @Default(0) int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:119: @Default(0) int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:40: /// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:41: /// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:52: int? unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:61: if (unreadCountForCustomer != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:62: out['unreadCountForCustomer'] = unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:235: int? unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:262: if (unreadCountForShopkeeper != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:263: out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:568: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:569: 'unreadCountForShopkeeper': 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart,apps/shopkeeper_app/lib/**/*.dart -Pattern "ShopkeeperChatScreen|shopkeeperChat|chat" -CaseSensitive:$false -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 475ms:

  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:4:// Per S4.7:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:5://   AC #1: Single scroll — state badge, total, 
line items, customer info,
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:6://          chat preview, action buttons
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:7://   AC #2: Customer memory section (read-only 
in S4.7; editable in S4.9)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:8://   AC #3: Quick state transition buttons 
contextual to current state
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:9://   AC #4: Chat thread expand opens full chat 
(S4.8)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:10://
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:11:// Edge cases:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:12://   #1: No customer memory → "नया ग्राहक" 
placeholder
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:13://   #2: 50+ messages → pagination on expand 
(handled by ChatScreen)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:14:// 
=============================================================================
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:15:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:16:import 'dart:async';
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:17:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:99:});
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:100:
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:101:/// Provider for chat preview messages (last 
10).
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:102:/// CR #2: reads shopId from provider instead 
of hardcoding.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:103:/// Phase 4 G3: reads firestore from 
firestoreProvider.
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:104:final chatPreviewProvider =
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:105:    
StreamProvider.autoDispose.family<List<Message>, String>((ref, projectId) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:106:  final firestore = 
ref.watch(firestoreProvider);
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:107:  final shopId = 
ref.read(shopIdProviderProvider).shopId;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:108:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:110:      .collection('shops')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:111:      .doc(shopId)
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:113:      .doc(projectId)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:114:      .collection('messages')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:115:      .orderBy('sentAt', descending: true)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:116:      .limit(10)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:164:    final strings = const AppStringsHi();
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:165:    final projectAsync = 
ref.watch(projectDetailProvider(projectId));
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:166:    final chatAsync = 
ref.watch(chatPreviewProvider(projectId));
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:167:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:168:    return Scaffold(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:169:      backgroundColor: YugmaColors.background,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:170:      appBar: AppBar(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:196:            );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:197:          }
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:198:          return _buildDetail(context, ref, 
project, chatAsync, strings);
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:199:        },
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:200:      ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:201:    );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:202:  }
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:206:    WidgetRef ref,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:207:    Project project,
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:208:    AsyncValue<List<Message>> chatAsync,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:209:    AppStrings strings,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:210:  ) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:211:    return SingleChildScrollView(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:212:      padding: const 
EdgeInsets.all(YugmaSpacing.s4),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:230:          const SizedBox(height: 
YugmaSpacing.s4),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:231:
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:232:          // ---- Chat preview ----
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:233:          chatAsync.when(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:234:            loading: () => const 
SizedBox.shrink(),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:235:            error: (_, __) => const 
SizedBox.shrink(),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:236:            data: (messages) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:237:              return Column(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:239:                children: [
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:240:                  _buildSectionHeader(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:241:                    
strings.chatPreviewHeader(messages.length),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:242:                  ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:243:                  const SizedBox(height: 
YugmaSpacing.s2),
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:244:                  _buildChatPreview(context, 
messages, strings),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:245:                  const SizedBox(height: 
YugmaSpacing.s4),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:246:                ],
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:247:              );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:248:            },
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:465:  }
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:466:
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:467:  Widget _buildChatPreview(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:468:    BuildContext context,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:469:    List<Message> messages,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:470:    AppStrings strings,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:471:  ) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:478:        ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:479:        child: Text(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:480:          strings.chatInputPlaceholder,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:481:          style: TextStyle(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:482:            fontFamily: YugmaFonts.devaBody,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:483:            fontSize: YugmaTypeScale.caption,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:484:            color: YugmaColors.textMuted,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:498:          for (var i = 0; i < 
messages.length; i++) ...[
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:499:            if (i > 0) Divider(color: 
YugmaColors.divider, height: 1),
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:500:            _ChatPreviewRow(message: 
messages[i], strings: strings),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:501:          ],
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:502:          // "Open full chat" button
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:503:          Divider(color: YugmaColors.divider, 
height: 1),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:504:          InkWell(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:505:            onTap: () => 
context.push('/orders/$projectId/chat'),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:506:            borderRadius: const 
BorderRadius.vertical(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:507:              bottom: 
Radius.circular(YugmaRadius.lg),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:508:            ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:509:            child: Container(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:540:          height: YugmaSpacing.s12,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:541:          child: ElevatedButton.icon(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:542:            onPressed: () => 
context.push('/orders/$projectId/chat'),
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:543:            icon: const 
Icon(Icons.chat_bubble_outline, size: 20),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:544:            label: 
Text(strings.sendMessageButton),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:545:            style: ElevatedButton.styleFrom(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:546:              backgroundColor: 
YugmaColors.primary,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:547:              foregroundColor: 
YugmaColors.textOnPrimary,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1213:}
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1214:
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1215:/// Chat preview row — compact one-line per 
message.
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1216:class _ChatPreviewRow extends 
StatelessWidget {
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1217:  const _ChatPreviewRow({
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1218:    required this.message,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1219:    required this.strings,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1220:  });
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1221:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1227:    final isCustomer = message.authorRole == 
MessageAuthorRole.customer;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1228:    final sender =
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1229:        isCustomer ? strings.chatSenderYou : 
strings.chatSenderBhaiya;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1230:    // CR #8: show meaningful preview for 
non-text messages.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1231:    final body = switch (message.type) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1232:      MessageType.text || MessageType.system 
=> message.textBody ?? '',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1233:      MessageType.priceProposal => 
'₹${message.proposedPrice ?? 0}',
  apps\shopkeeper_app\lib\routes\router.dart:27:import '../features/inventory/edit_sku_screen.dart';
  apps\shopkeeper_app\lib\routes\router.dart:28:import '../features/inventory/inventory_list_screen.dart';
> apps\shopkeeper_app\lib\routes\router.dart:29:import '../features/chat/shopkeeper_chat_screen.dart';
  apps\shopkeeper_app\lib\routes\router.dart:30:import '../features/curation/curation_screen.dart';
  apps\shopkeeper_app\lib\routes\router.dart:31:import '../features/inventory/golden_hour_capture_screen.dart';
  apps\shopkeeper_app\lib\routes\router.dart:32:import '../features/presence/presence_toggle_screen.dart';
  apps\shopkeeper_app\lib\routes\router.dart:33:import '../features/settings/settings_screen.dart';
  apps\shopkeeper_app\lib\routes\router.dart:111:            },
  apps\shopkeeper_app\lib\routes\router.dart:112:            routes: <RouteBase>[
> apps\shopkeeper_app\lib\routes\router.dart:113:              // S4.8 — Shopkeeper chat
  apps\shopkeeper_app\lib\routes\router.dart:114:              GoRoute(
> apps\shopkeeper_app\lib\routes\router.dart:115:                path: 'chat',
  apps\shopkeeper_app\lib\routes\router.dart:116:                builder: (context, state) {
  apps\shopkeeper_app\lib\routes\router.dart:117:                  final projectId = state.pathParameters['projectId'];
  apps\shopkeeper_app\lib\routes\router.dart:118:                  if (projectId == null) {
  apps\shopkeeper_app\lib\routes\router.dart:119:                    return const Scaffold(
  apps\shopkeeper_app\lib\routes\router.dart:120:                        body: Center(child: Text('Missing route 
parameter')));
  apps\shopkeeper_app\lib\routes\router.dart:121:                  }
> apps\shopkeeper_app\lib\routes\router.dart:122:                  return ShopkeeperChatScreen(projectId: projectId);
  apps\shopkeeper_app\lib\routes\router.dart:123:                },
  apps\shopkeeper_app\lib\routes\router.dart:124:              ),
  apps\shopkeeper_app\lib\routes\router.dart:125:            ],
  apps\shopkeeper_app\lib\routes\router.dart:126:          ),



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File -Include *.md,*.txt,*.dart,*.ts,*.rules -Path . | Where-Object { $_.FullName -notlike '"'*node_modules*' -and "'$_.FullName -notlike '"'*build*' -and "'$_.FullName -notlike '"'*\\.git*' } | Select-String -Pattern \"updateMessagePreview|lastMessageAt|new-message Cloud Function|SAD §9 invariant|unreadCountForShopkeeper|unreadCountForCustomer|chatThread\" -CaseSensitive:"'$false -Context 2,2 | Select-Object -First 400' in C:\Alok\Business Projects\Almira-Project
 succeeded in 4680ms:

  apps\customer_app\lib\features\chat\chat_controller.dart:3://
  apps\customer_app\lib\features\chat\chat_controller.dart:4:// Responsibilities:
> apps\customer_app\lib\features\chat\chat_controller.dart:5://   1. Ensure ChatThread document exists for the project 
(create if missing)
  apps\customer_app\lib\features\chat\chat_controller.dart:6://   2. Listen to real-time Firestore message stream 
(P2.4 AC #8)
  apps\customer_app\lib\features\chat\chat_controller.dart:7://   3. Send text messages with optimistic UI (P2.5 AC 
#2, #3)
  apps\customer_app\lib\features\chat\chat_controller.dart:9://
  apps\customer_app\lib\features\chat\chat_controller.dart:10:// Per Standing Rule 11:
> apps\customer_app\lib\features\chat\chat_controller.dart:11://   - ChatThread writes via ChatThreadParticipantPatch 
ONLY
  apps\customer_app\lib\features\chat\chat_controller.dart:12://   - Message documents are written directly (immutable 
after create per SAD §6)
  apps\customer_app\lib\features\chat\chat_controller.dart:13://
  apps\customer_app\lib\features\chat\chat_controller.dart:14:// Per P2.5 AC #4:
> apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + 
lastMessageAt + unreadCountForShopkeeper
  apps\customer_app\lib\features\chat\chat_controller.dart:16://   - These are system-owned fields — in v1 the Cloud 
Function handles them.
  apps\customer_app\lib\features\chat\chat_controller.dart:17://     The controller writes the Message only; the Cloud 
Function triggers
> apps\customer_app\lib\features\chat\chat_controller.dart:18://     on new messages to update the Project and 
ChatThread system fields.
  apps\customer_app\lib\features\chat\chat_controller.dart:19:// 
=============================================================================
  apps\customer_app\lib\features\chat\chat_controller.dart:20:
  apps\customer_app\lib\features\chat\chat_controller.dart:44:  final Set<String> pendingMessageIds;
  apps\customer_app\lib\features\chat\chat_controller.dart:45:
> apps\customer_app\lib\features\chat\chat_controller.dart:46:  /// The ChatThread document, or null if not yet 
created.
> apps\customer_app\lib\features\chat\chat_controller.dart:47:  final ChatThread? thread;
  apps\customer_app\lib\features\chat\chat_controller.dart:48:
  apps\customer_app\lib\features\chat\chat_controller.dart:49:  /// True while fetching older messages for pagination.
  apps\customer_app\lib\features\chat\chat_controller.dart:56:    List<Message>? messages,
  apps\customer_app\lib\features\chat\chat_controller.dart:57:    Set<String>? pendingMessageIds,
> apps\customer_app\lib\features\chat\chat_controller.dart:58:    ChatThread? thread,
  apps\customer_app\lib\features\chat\chat_controller.dart:59:    bool? isLoadingOlder,
  apps\customer_app\lib\features\chat\chat_controller.dart:60:    bool? hasOlderMessages,
  apps\customer_app\lib\features\chat\chat_controller.dart:104:    }
  apps\customer_app\lib\features\chat\chat_controller.dart:105:
> apps\customer_app\lib\features\chat\chat_controller.dart:106:    // Ensure ChatThread exists (create if missing).
  apps\customer_app\lib\features\chat\chat_controller.dart:107:    final threadRef = firestore
  apps\customer_app\lib\features\chat\chat_controller.dart:108:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:109:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:111:        .doc(_projectId);
  apps\customer_app\lib\features\chat\chat_controller.dart:112:
  apps\customer_app\lib\features\chat\chat_controller.dart:113:    final threadSnap = await threadRef.get();
> apps\customer_app\lib\features\chat\chat_controller.dart:114:    ChatThread? thread;
  apps\customer_app\lib\features\chat\chat_controller.dart:115:
  apps\customer_app\lib\features\chat\chat_controller.dart:116:    if (threadSnap.exists) {
> apps\customer_app\lib\features\chat\chat_controller.dart:117:      thread = ChatThread.fromJson(<String, dynamic>{
  apps\customer_app\lib\features\chat\chat_controller.dart:118:        ...threadSnap.data()!,
  apps\customer_app\lib\features\chat\chat_controller.dart:119:        'threadId': _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:129:        'participantUids': [user.uid],
  apps\customer_app\lib\features\chat\chat_controller.dart:130:        'createdAt': FieldValue.serverTimestamp(),
> apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\chat\chat_controller.dart:133:      };
  apps\customer_app\lib\features\chat\chat_controller.dart:134:      await threadRef.set(threadData);
> apps\customer_app\lib\features\chat\chat_controller.dart:135:      thread = ChatThread(
  apps\customer_app\lib\features\chat\chat_controller.dart:136:        threadId: _projectId,
  apps\customer_app\lib\features\chat\chat_controller.dart:137:        shopId: shopId,
  apps\customer_app\lib\features\chat\chat_controller.dart:145:
  apps\customer_app\lib\features\chat\chat_controller.dart:146:    // Reset customer unread count on open.
> apps\customer_app\lib\features\chat\chat_controller.dart:147:    final chatThreadRepo = ChatThreadRepo(
  apps\customer_app\lib\features\chat\chat_controller.dart:148:      firestore: firestore,
  apps\customer_app\lib\features\chat\chat_controller.dart:149:      shopIdProvider: ShopIdProvider(shopId),
  apps\customer_app\lib\features\chat\chat_controller.dart:150:    );
> apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
  apps\customer_app\lib\features\chat\chat_controller.dart:152:      _projectId,
> apps\customer_app\lib\features\chat\chat_controller.dart:153:      const 
ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  apps\customer_app\lib\features\chat\chat_controller.dart:154:    );
  apps\customer_app\lib\features\chat\chat_controller.dart:155:
  apps\customer_app\lib\features\chat\chat_controller.dart:207:          .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:208:          .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:210:          .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:211:          .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:340:            .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:341:            .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:343:            .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:344:            .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:403:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:404:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:406:        .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:407:        .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:442:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:443:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:445:        .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:446:        .collection('messages')
  apps\customer_app\lib\features\chat\chat_controller.dart:468:        .collection('shops')
  apps\customer_app\lib\features\chat\chat_controller.dart:469:        .doc(shopId)
> apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')
  apps\customer_app\lib\features\chat\chat_controller.dart:471:        .doc(_projectId)
  apps\customer_app\lib\features\chat\chat_controller.dart:472:        .collection('messages')
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:71:        : widget.projectId.toUpperCase();
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:72:
> apps\customer_app\lib\features\chat\customer_chat_screen.dart:73:    final threadTitle = 
widget.strings.chatThreadTitleWithOrder(orderSuffix);
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:74:
  apps\customer_app\lib\features\chat\customer_chat_screen.dart:75:    return chatAsync.when(
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:42:          .collection('shops')
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:43:          .doc(shopId)
> apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:45:          .doc(projectId)
  apps\customer_app\lib\features\chat\read_tracking_controller.dart:46:          .collection('messages')
  apps\customer_app\lib\features\orders\order_detail_screen.dart:57:      'deliveredAt': 
_normalizeTimestamp(raw['deliveredAt']),
  apps\customer_app\lib\features\orders\order_detail_screen.dart:58:      'closedAt': 
_normalizeTimestamp(raw['closedAt']),
> apps\customer_app\lib\features\orders\order_detail_screen.dart:59:      'lastMessageAt': 
_normalizeTimestamp(raw['lastMessageAt']),
  apps\customer_app\lib\features\orders\order_detail_screen.dart:60:      'updatedAt': 
_normalizeTimestamp(raw['updatedAt']),
  apps\customer_app\lib\features\orders\order_detail_screen.dart:61:    });
  apps\customer_app\lib\features\orders\order_list_screen.dart:52:              'deliveredAt': 
_normalizeTimestamp(raw['deliveredAt']),
  apps\customer_app\lib\features\orders\order_list_screen.dart:53:              'closedAt': 
_normalizeTimestamp(raw['closedAt']),
> apps\customer_app\lib\features\orders\order_list_screen.dart:54:              'lastMessageAt': 
_normalizeTimestamp(raw['lastMessageAt']),
  apps\customer_app\lib\features\orders\order_list_screen.dart:55:              'updatedAt': 
_normalizeTimestamp(raw['updatedAt']),
  apps\customer_app\lib\features\orders\order_list_screen.dart:56:            });
  apps\customer_app\lib\features\project\draft_controller.dart:285:      'lineItemsCount': items.length,
  apps\customer_app\lib\features\project\draft_controller.dart:286:      'lineItems': items.map((e) => 
e.toJson()).toList(),
> apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
> apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
  apps\customer_app\lib\features\project\draft_controller.dart:289:      'createdAt': FieldValue.serverTimestamp(),
  apps\customer_app\lib\features\project\draft_controller.dart:290:      'updatedAt': FieldValue.serverTimestamp(),
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:8://
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:9:// Per Standing Rule 11:
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:10://   - ChatThread writes via 
ChatThreadOperatorPatch ONLY
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:11://   - Message documents written directly 
(immutable after create per SAD §6)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:12:// 
=============================================================================
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:141:          .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:142:          .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:143:          .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:144:          .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:145:          .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:209:          .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:210:          .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:211:          .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:212:          .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:213:          .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:251:        .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:252:        .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:253:        .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:254:        .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:255:        .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:285:        .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:286:        .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:287:        .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:288:        .doc(_projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:289:        .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:54:        ? projectId.substring(projectId.length 
- 3).toUpperCase()
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:55:        : projectId.toUpperCase();
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:56:    final threadTitle = 
strings.chatThreadTitleWithOrder(orderSuffix);
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:57:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:58:    return chatAsync.when(
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:245:                .collection('shops')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:246:                .doc(shopId)
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:248:                .doc(projectId)
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:249:                .collection('messages')
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:259:            // Phase 3 migration target: these 
are system-owned fields written
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:260:            // client-side pending a Cloud 
Function that triggers on new messages.
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:261:            // 
lastMessagePreview/lastMessageAt are in the operator firestore.rules
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:262:            // allowlist transitionally until 
the CF migration lands.
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:263:            await FirebaseFirestore.instance
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:268:                .set(<String, dynamic>{
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:269:              'lastMessagePreview': '🎤 आवाज़ 
नोट',
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:270:              'lastMessageAt': 
FieldValue.serverTimestamp(),
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:271:              'updatedAt': 
FieldValue.serverTimestamp(),
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:272:            }, SetOptions(merge: true));
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:47:              'deliveredAt': 
_normalizeTimestamp(raw['deliveredAt']),
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:48:              'closedAt': 
_normalizeTimestamp(raw['closedAt']),
> apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:49:              'lastMessageAt': 
_normalizeTimestamp(raw['lastMessageAt']),
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:50:              'updatedAt': 
_normalizeTimestamp(raw['updatedAt']),
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:51:            });
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:40:    'deliveredAt': 
_normalizeTimestamp(raw['deliveredAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:41:    'closedAt': 
_normalizeTimestamp(raw['closedAt']),
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:42:    'lastMessageAt': 
_normalizeTimestamp(raw['lastMessageAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:43:    'updatedAt': 
_normalizeTimestamp(raw['updatedAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:44:  };
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:110:      .collection('shops')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:111:      .doc(shopId)
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:113:      .doc(projectId)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:114:      .collection('messages')
  docs\reviews\codex-20260428-1806.md:539:+        Customer["Customer"]
  docs\reviews\codex-20260428-1806.md:540:+        Project["Project + 5 patch classes"]
> docs\reviews\codex-20260428-1806.md:541:+        ChatThread["ChatThread + Message"]
  docs\reviews\codex-20260428-1806.md:542:+        DC["DecisionCircle"]
  docs\reviews\codex-20260428-1806.md:543:+        Udhaar["UdhaarLedger + 3 patches"]
  docs\reviews\codex-20260428-1806.md:553:+        CR["CustomerRepo"]
  docs\reviews\codex-20260428-1806.md:554:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
> docs\reviews\codex-20260428-1806.md:555:+        CTR["ChatThreadRepo"]
  docs\reviews\codex-20260428-1806.md:556:+        UR["UdhaarLedgerRepo"]
  docs\reviews\codex-20260428-1806.md:557:+        ISR["InventorySkuRepo"]
  docs\reviews\codex-20260428-1806.md:718:+  ├── feedback/{feedbackId}                      create-only
  docs\reviews\codex-20260428-1806.md:719:+  ├── projects/{projectId}                       state-machine guarded
> docs\reviews\codex-20260428-1806.md:720:+  ├── chatThreads/{threadId}/messages/{msgId}    immutable except readByUids
  docs\reviews\codex-20260428-1806.md:721:+  ├── customers/{customerId}
  docs\reviews\codex-20260428-1806.md:722:+  ├── customer_memory/{uid}                      operator-only (private)
  docs\reviews\codex-20260428-1806.md:1415:+The codebase uses **three deliberately-distinct (NOT sealed-union) Freezed 
classes** per partitioned entity:
  docs\reviews\codex-20260428-1806.md:1416:+
> docs\reviews\codex-20260428-1806.md:1417:+- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\reviews\codex-20260428-1806.md:1418:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` 
only
  docs\reviews\codex-20260428-1806.md:1419:+- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and Triple Zero invariant
  docs\reviews\codex-20260428-1806.md:1420:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, 
`amountReceivedByShop`, `lineItems`, etc.
  docs\reviews\codex-20260428-1806.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\reviews\codex-20260428-1806.md:1422:+- `ProjectSystemPatch` — Cloud Functions only — `lastMessagePreview`, 
`lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1806.md:1423:+
> docs\reviews\codex-20260428-1806.md:1424:+`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement is 
**four-layer**:
  docs\reviews\codex-20260428-1806.md:1425:+1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\reviews\codex-20260428-1806.md:1426:+2. `tools/audit_project_patch_imports.sh` CI script
  docs\reviews\codex-20260428-1806.md:2079:+# Export the offending shop's data for forensic analysis.
  docs\reviews\codex-20260428-1806.md:2080:+gcloud firestore export gs://yugma-dukaan-{env}-breach-snapshots/$(date 
+%Y%m%d-%H%M)/ \
> docs\reviews\codex-20260428-1806.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\reviews\codex-20260428-1806.md:2082:+  --project yugma-dukaan-{env}
  docs\reviews\codex-20260428-1806.md:2083:+```
  docs\reviews\codex-20260428-1806.md:5096://   1. Migrate Decision Circle membership document
  docs\reviews\codex-20260428-1806.md:5097://   2. Reassign Project.customerUid from source â†’ dest
> docs\reviews\codex-20260428-1806.md:5098://   3. Update ChatThread.participantUids arrays
  docs\reviews\codex-20260428-1806.md:5099:// Returns: { success: true }
  docs\reviews\codex-20260428-1806.md:5100:// 
=============================================================================
  docs\reviews\codex-20260428-1806.md:5322:      }
  docs\reviews\codex-20260428-1806.md:5323:
> docs\reviews\codex-20260428-1806.md:5324:      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  docs\reviews\codex-20260428-1806.md:5325:      const threadsSnap = await shopRef
> docs\reviews\codex-20260428-1806.md:5326:        .collection('chatThreads')
  docs\reviews\codex-20260428-1806.md:5327:        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1806.md:5328:        .get();
  docs\reviews\codex-20260428-1806.md:5587:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1806.md:5588:      // Sub-collections expand in Sprints 2â€“6 as stories ship:
> docs\reviews\codex-20260428-1806.md:5589:      //   projects/, customers/, chatThreads/, customerMemory/, 
decisionCircles/
  docs\reviews\codex-20260428-1806.md:5590:      //
  docs\reviews\codex-20260428-1806.md:5591:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
  docs\reviews\codex-20260428-1806.md:5827:                           (request.resource.data.state == 
resource.data.state
  docs\reviews\codex-20260428-1806.md:5828:                            && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly([
> docs\reviews\codex-20260428-1806.md:5829:                                 'occasion', 'unreadCountForCustomer',
  docs\reviews\codex-20260428-1806.md:5830:                                 'updatedAt', 'customerDisplayName',
  docs\reviews\codex-20260428-1806.md:5831:                                 'customerPhone', 'customerVpa',
  docs\reviews\codex-20260428-1806.md:5877:
  docs\reviews\codex-20260428-1806.md:5878:      // 
---------------------------------------------------------------------
> docs\reviews\codex-20260428-1806.md:5879:      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
  docs\reviews\codex-20260428-1806.md:5880:      // 1:1 chat per project (threadId == projectId).
  docs\reviews\codex-20260428-1806.md:5881:      // Metadata doc: participantUids, unread counts, last message preview.
  docs\reviews\codex-20260428-1806.md:5882:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1806.md:5883:
> docs\reviews\codex-20260428-1806.md:5884:      match /chatThreads/{threadId} {
  docs\reviews\codex-20260428-1806.md:5885:        // Read: any signed-in user can read their own thread (customerUid 
match)
  docs\reviews\codex-20260428-1806.md:5886:        // or operators can read all. For single-shop, any signed-in read 
is safe.
  docs\reviews\codex-20260428-1806.md:5899:
  docs\reviews\codex-20260428-1806.md:5900:        // -----------------------------------------------------------------
> docs\reviews\codex-20260428-1806.md:5901:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1806.md:5902:        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
  docs\reviews\codex-20260428-1806.md:5903:        // Messages are immutable after create â€” only readByUids can 
update.
  docs\reviews\codex-20260428-1806.md:7171:  /// to [destUid]. For Sprint 2 this is a no-op stub implementation; for
  docs\reviews\codex-20260428-1806.md:7172:  /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` which
> docs\reviews\codex-20260428-1806.md:7173:  /// atomically rewrites Decision Circle memberships, ChatThread
  docs\reviews\codex-20260428-1806.md:7174:  /// participants, and Project drafts.
  docs\reviews\codex-20260428-1806.md:7175:  ///
  docs\reviews\codex-20260428-1806.md:7205:/// C-6: Real HTTPS Callable implementation that calls the 
`joinDecisionCircle`
  docs\reviews\codex-20260428-1806.md:7206:/// Cloud Function (SAD Â§7 Fn 6) to atomically migrate Decision Circle
> docs\reviews\codex-20260428-1806.md:7207:/// memberships, ChatThread participants, and Project drafts from sourceUid
  docs\reviews\codex-20260428-1806.md:7208:/// to destUid.
  docs\reviews\codex-20260428-1806.md:7209:class HttpsCallableStateMigrationCaller implements StateMigrationCaller {
  docs\reviews\codex-20260428-1806.md:7495:packages\lib_core\lib\src\models\operator.dart:9:// Scoped to 
`/shops/{shopId}/operators/{googleUid}`. The doc ID is the
  docs\reviews\codex-20260428-1806.md:7496:
> docs\reviews\codex-20260428-1806.md:7497:2026-04-28T22:07:45.367896Z ERROR codex_core::tools::router: 
error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"state.?==.?['\\\"]closed['\\\
"]|closed'|ProjectState\\.closed|unreadCountForCustomer|update\\(\\{["'^'"\\n]*updatedAt|closed\\)\" packages apps 
functions -S"` rejected: blocked by policy
  docs\reviews\codex-20260428-1806.md:7498:exec
> docs\reviews\codex-20260428-1806.md:7499:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"rg -n \"state.?==.?['\\\"]closed['\\\"]|closed'|ProjectState\\.closed|unreadCountForCustomer|update\\(\\{["'^'"\\n]*up
datedAt|closed\\)\" packages apps functions -S" in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1806.md:7500: declined in 0ms:
> docs\reviews\codex-20260428-1806.md:7501:`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"rg -n \"state.?==.?['\\\"]closed['\\\"]|closed'|ProjectState\\.closed|unreadCountForCustomer|update\\(\\{["'^'"\\n]*up
datedAt|closed\\)\" packages apps functions -S"` rejected: blocked by policy
  docs\reviews\codex-20260428-1806.md:7502:exec
> docs\reviews\codex-20260428-1806.md:7503:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"rg -n \"ProjectState\\.closed|state == 'closed'|state: 'closed'|unreadCountForCustomer\" packages apps functions -S" 
in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1806.md:7504: succeeded in 276ms:
> docs\reviews\codex-20260428-1806.md:7505:apps\customer_app\lib\features\project\draft_controller.dart:287:      
'unreadCountForCustomer': 0,
  docs\reviews\codex-20260428-1806.md:7506:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:240:     
 ProjectState.closed => strings.filterClosed,
  docs\reviews\codex-20260428-1806.md:7507:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:844:     
             state: ProjectState.closed,
  docs\reviews\codex-20260428-1806.md:7508:apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:370:    
  ProjectState.closed => (strings.filterClosed, YugmaColors.textMuted),
> docs\reviews\codex-20260428-1806.md:7509:apps\customer_app\lib\features\chat\chat_controller.dart:131:        
'unreadCountForCustomer': 0,
> docs\reviews\codex-20260428-1806.md:7510:apps\customer_app\lib\features\chat\chat_controller.dart:153:      const 
ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  docs\reviews\codex-20260428-1806.md:7511:apps\customer_app\lib\features\orders\order_list_screen.dart:230:        
ProjectState.closed => strings.stateBadgeClosed,
  docs\reviews\codex-20260428-1806.md:7512:apps\customer_app\lib\features\orders\order_detail_screen.dart:191:         
 if (project.state == ProjectState.closed ||
  docs\reviews\codex-20260428-1806.md:7515:apps\customer_app\lib\features\orders\order_detail_screen.dart:316:        
isCurrent: currentState == ProjectState.closed &&
  docs\reviews\codex-20260428-1806.md:7516:apps\customer_app\lib\features\orders\order_detail_screen.dart:327:        
isCurrent: currentState == ProjectState.closed,
> docs\reviews\codex-20260428-1806.md:7517:packages\lib_core\test\repositories\project_repo_test.dart:51:      
'unreadCountForCustomer': 0,
> docs\reviews\codex-20260428-1806.md:7518:packages\lib_core\test\repositories\project_repo_test.dart:250:        
'unreadCountForCustomer': 0,
> docs\reviews\codex-20260428-1806.md:7519:packages\lib_core\lib\src\models\project_patch.dart:40:/// 
`unreadCountForCustomer` (reset on open). Both are immutable-against-replay
> docs\reviews\codex-20260428-1806.md:7520:packages\lib_core\lib\src\models\project_patch.dart:41:/// because 
`occasion` is write-once and `unreadCountForCustomer` is monotonic.
> docs\reviews\codex-20260428-1806.md:7521:packages\lib_core\lib\src\models\project_patch.dart:52:    int? 
unreadCountForCustomer,
> docs\reviews\codex-20260428-1806.md:7522:packages\lib_core\lib\src\models\project_patch.dart:61:    if 
(unreadCountForCustomer != null) {
> docs\reviews\codex-20260428-1806.md:7523:packages\lib_core\lib\src\models\project_patch.dart:62:      
out['unreadCountForCustomer'] = unreadCountForCustomer;
> docs\reviews\codex-20260428-1806.md:7524:packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_
operator_patch.dart:27:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
> docs\reviews\codex-20260428-1806.md:7525:packages\lib_core\test\cross_tenant_integrity_test.dart:200:          
unreadCountForCustomer: 0,
> docs\reviews\codex-20260428-1806.md:7526:packages\lib_core\test\cross_tenant_integrity_test.dart:203:        
expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
> docs\reviews\codex-20260428-1806.md:7527:packages\lib_core\test\cross_tenant_integrity_test.dart:314:            
unreadCountForCustomer: 0,
> docs\reviews\codex-20260428-1806.md:7528:packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: 
`occasion`, `unreadCountForCustomer`
> docs\reviews\codex-20260428-1806.md:7529:packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int 
unreadCountForCustomer,
> docs\reviews\codex-20260428-1806.md:7530:packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - 
Participant (customer) patches: unreadCountForCustomer only
> docs\reviews\codex-20260428-1806.md:7531:packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? 
unreadCountForCustomer,
> docs\reviews\codex-20260428-1806.md:7532:packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if 
(unreadCountForCustomer != null) {
> docs\reviews\codex-20260428-1806.md:7533:packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      
out['unreadCountForCustomer'] = unreadCountForCustomer;
> docs\reviews\codex-20260428-1806.md:7534:packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int 
unreadCountForCustomer,
  docs\reviews\codex-20260428-1806.md:7535:packages\lib_core\test\invoice\invoice_template_test.dart:42:    
ProjectState state = ProjectState.closed,
  docs\reviews\codex-20260428-1806.md:7536:packages\lib_core\test\invoice\invoice_template_test.dart:78:    
ProjectState state = ProjectState.closed,
  docs\reviews\codex-20260428-1806.md:7540:
  docs\reviews\codex-20260428-1806.md:7541:exec
> docs\reviews\codex-20260428-1806.md:7542:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
'rg -n "ProjectCustomerPatch|ProjectOperatorPatch|ProjectSystemPatch|unreadCountForCustomer: 0|mark.*closed|state: 
ProjectState.closed" packages/lib_core apps -S' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1806.md:7543: succeeded in 282ms:
  docs\reviews\codex-20260428-1806.md:7544:packages/lib_core\test\cross_tenant_integrity_test.dart:178:      
test('ProjectCustomerPatch and ProjectOperatorPatch are unrelated', () {
  docs\reviews\codex-20260428-1806.md:7547:packages/lib_core\test\cross_tenant_integrity_test.dart:196:      
test('ProjectCustomerPatch.toFirestoreMap() only emits customer fields',
  docs\reviews\codex-20260428-1806.md:7548:packages/lib_core\test\cross_tenant_integrity_test.dart:198:        const 
patch = ProjectCustomerPatch(
> docs\reviews\codex-20260428-1806.md:7549:packages/lib_core\test\cross_tenant_integrity_test.dart:200:          
unreadCountForCustomer: 0,
  docs\reviews\codex-20260428-1806.md:7550:packages/lib_core\test\cross_tenant_integrity_test.dart:211:      
test('ProjectOperatorPatch.toFirestoreMap() can emit amountReceivedByShop',
  docs\reviews\codex-20260428-1806.md:7551:packages/lib_core\test\cross_tenant_integrity_test.dart:213:        const 
patch = ProjectOperatorPatch(
  docs\reviews\codex-20260428-1806.md:7553:packages/lib_core\test\cross_tenant_integrity_test.dart:229:        final 
patch = ProjectSystemPatch(
  docs\reviews\codex-20260428-1806.md:7554:packages/lib_core\test\cross_tenant_integrity_test.dart:312:          const 
ProjectCustomerPatch(
> docs\reviews\codex-20260428-1806.md:7555:packages/lib_core\test\cross_tenant_integrity_test.dart:314:            
unreadCountForCustomer: 0,
> docs\reviews\codex-20260428-1806.md:7556:packages/lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_
operator_patch.dart:27:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
  docs\reviews\codex-20260428-1806.md:7557:packages/lib_core\test\fails_to_compile\customer_app_constructs_operator_pat
ch.dart:5:// customer-app code path cannot accidentally construct a `ProjectOperatorPatch`
  docs\reviews\codex-20260428-1806.md:7558:packages/lib_core\test\fails_to_compile\customer_app_constructs_operator_pat
ch.dart:19://   1. `undefined_identifier` — the `ProjectOperatorPatch` constructor is
  docs\reviews\codex-20260428-1806.md:7596:apps\customer_app\lib\features\project\draft_controller.dart:16:// 
Subsequent field mutations use ProjectCustomerPatch.
  docs\reviews\codex-20260428-1806.md:7597:apps\customer_app\lib\features\project\draft_controller.dart:349:    // 
directly because ProjectCustomerPatch does not include lineItems
> docs\reviews\codex-20260428-1806.md:7598:apps\customer_app\lib\features\chat\chat_controller.dart:153:      const 
ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  docs\reviews\codex-20260428-1806.md:7599:
  docs\reviews\codex-20260428-1806.md:7600:exec
  docs\reviews\codex-20260428-1806.md:8307:
  docs\reviews\codex-20260428-1806.md:8308:- [P1] Bind the join token to the project it was minted for — 
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:111-120
> docs\reviews\codex-20260428-1806.md:8309:  The new token payload includes `projectId`, but the verifier never checks 
it before the function rewrites *all* `projects` and `chatThreads` for `sourceUid`. For customers who have more than 
one project in the same shop, a link shared for project A now authorizes merging access to unrelated project B as 
well, which defeats the advertised per-project scope of the signed token.
  docs\reviews\codex-20260428-1806.md:8310:The new HMAC/App Check work adds useful protections, but it also introduces 
a hard regression in the existing phone-upgrade collision flow and leaves the token's `projectId` scope unenforced 
while the function still migrates all customer state. Those issues are significant enough that the patch should not be 
considered correct yet.
  docs\reviews\codex-20260428-1806.md:8311:
  docs\reviews\codex-20260428-1806.md:8316:
  docs\reviews\codex-20260428-1806.md:8317:- [P1] Bind the join token to the project it was minted for — 
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:111-120
> docs\reviews\codex-20260428-1806.md:8318:  The new token payload includes `projectId`, but the verifier never checks 
it before the function rewrites *all* `projects` and `chatThreads` for `sourceUid`. For customers who have more than 
one project in the same shop, a link shared for project A now authorizes merging access to unrelated project B as 
well, which defeats the advertised per-project scope of the signed token.
  docs\reviews\codex-20260428-1857-rerun.md:539:+        Customer["Customer"]
  docs\reviews\codex-20260428-1857-rerun.md:540:+        Project["Project + 5 patch classes"]
> docs\reviews\codex-20260428-1857-rerun.md:541:+        ChatThread["ChatThread + Message"]
  docs\reviews\codex-20260428-1857-rerun.md:542:+        DC["DecisionCircle"]
  docs\reviews\codex-20260428-1857-rerun.md:543:+        Udhaar["UdhaarLedger + 3 patches"]
  docs\reviews\codex-20260428-1857-rerun.md:553:+        CR["CustomerRepo"]
  docs\reviews\codex-20260428-1857-rerun.md:554:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic 
update)"]
> docs\reviews\codex-20260428-1857-rerun.md:555:+        CTR["ChatThreadRepo"]
  docs\reviews\codex-20260428-1857-rerun.md:556:+        UR["UdhaarLedgerRepo"]
  docs\reviews\codex-20260428-1857-rerun.md:557:+        ISR["InventorySkuRepo"]
  docs\reviews\codex-20260428-1857-rerun.md:718:+  ├── feedback/{feedbackId}                      create-only
  docs\reviews\codex-20260428-1857-rerun.md:719:+  ├── projects/{projectId}                       state-machine guarded
> docs\reviews\codex-20260428-1857-rerun.md:720:+  ├── chatThreads/{threadId}/messages/{msgId}    immutable except 
readByUids
  docs\reviews\codex-20260428-1857-rerun.md:721:+  ├── customers/{customerId}
  docs\reviews\codex-20260428-1857-rerun.md:722:+  ├── customer_memory/{uid}                      operator-only 
(private)
  docs\reviews\codex-20260428-1857-rerun.md:1415:+The codebase uses **three deliberately-distinct (NOT sealed-union) 
Freezed classes** per partitioned entity:
  docs\reviews\codex-20260428-1857-rerun.md:1416:+
> docs\reviews\codex-20260428-1857-rerun.md:1417:+- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\reviews\codex-20260428-1857-rerun.md:1418:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → 
cancelled` only
  docs\reviews\codex-20260428-1857-rerun.md:1419:+- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and Triple Zero invariant
  docs\reviews\codex-20260428-1857-rerun.md:1420:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, 
`totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
  docs\reviews\codex-20260428-1857-rerun.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\reviews\codex-20260428-1857-rerun.md:1422:+- `ProjectSystemPatch` — Cloud Functions only — 
`lastMessagePreview`, `lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1857-rerun.md:1423:+
> docs\reviews\codex-20260428-1857-rerun.md:1424:+`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement 
is **four-layer**:
  docs\reviews\codex-20260428-1857-rerun.md:1425:+1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\reviews\codex-20260428-1857-rerun.md:1426:+2. `tools/audit_project_patch_imports.sh` CI script
  docs\reviews\codex-20260428-1857-rerun.md:2079:+# Export the offending shop's data for forensic analysis.
  docs\reviews\codex-20260428-1857-rerun.md:2080:+gcloud firestore export 
gs://yugma-dukaan-{env}-breach-snapshots/$(date +%Y%m%d-%H%M)/ \
> docs\reviews\codex-20260428-1857-rerun.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\reviews\codex-20260428-1857-rerun.md:2082:+  --project yugma-dukaan-{env}
  docs\reviews\codex-20260428-1857-rerun.md:2083:+```
  docs\reviews\codex-20260428-1857-rerun.md:2793:       }
  docs\reviews\codex-20260428-1857-rerun.md:2794: 
> docs\reviews\codex-20260428-1857-rerun.md:2795:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1857-rerun.md:2796:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1857-rerun.md:2797:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1857-rerun.md:2798:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1857-rerun.md:2799:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1857-rerun.md:2800:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1857-rerun.md:2801:         .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:2802:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1857-rerun.md:2803:-        .get();
  docs\reviews\codex-20260428-1857-rerun.md:3661:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1857-rerun.md:3662:+    }
> docs\reviews\codex-20260428-1857-rerun.md:3663:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1857-rerun.md:3664:+      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1857-rerun.md:3665:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1857-rerun.md:4714:       }
  docs\reviews\codex-20260428-1857-rerun.md:4715: 
> docs\reviews\codex-20260428-1857-rerun.md:4716:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1857-rerun.md:4717:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1857-rerun.md:4718:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1857-rerun.md:4719:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1857-rerun.md:4720:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1857-rerun.md:4721:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1857-rerun.md:4722:         .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:4723:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1857-rerun.md:4724:-        .get();
  docs\reviews\codex-20260428-1857-rerun.md:5440://   1. Migrate Decision Circle membership document
  docs\reviews\codex-20260428-1857-rerun.md:5441://   2. Reassign Project.customerUid from source â†’ dest
> docs\reviews\codex-20260428-1857-rerun.md:5442://   3. Update ChatThread.participantUids arrays
  docs\reviews\codex-20260428-1857-rerun.md:5443:// Returns: { success: true }
  docs\reviews\codex-20260428-1857-rerun.md:5444:// 
=============================================================================
  docs\reviews\codex-20260428-1857-rerun.md:5690:      }
  docs\reviews\codex-20260428-1857-rerun.md:5691:
> docs\reviews\codex-20260428-1857-rerun.md:5692:      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  docs\reviews\codex-20260428-1857-rerun.md:5693:      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1857-rerun.md:5694:      // whose threadId equals the token's projectId (architecture 
Â§6.1 â€”
> docs\reviews\codex-20260428-1857-rerun.md:5695:      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1857-rerun.md:5696:      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1857-rerun.md:5697:        .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:5698:        .where('participantUids', 'array-contains', sourceUid);
  docs\reviews\codex-20260428-1857-rerun.md:5699:      if (tokenPayload) {
  docs\reviews\codex-20260428-1857-rerun.md:6147:      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1857-rerun.md:6148:    }
> docs\reviews\codex-20260428-1857-rerun.md:6149:    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1857-rerun.md:6150:      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1857-rerun.md:6151:      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1857-rerun.md:6464:);
  docs\reviews\codex-20260428-1857-rerun.md:6465:
> docs\reviews\codex-20260428-1857-rerun.md:6466:2026-04-28T22:58:05.213061Z ERROR codex_core::tools::router: 
error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | 
Select-String -Pattern \"collection\\('chatThreads'\\)|threadId:\" -CaseSensitive | Select-Object -First 200 | 
ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line }'` rejected: blocked by policy
  docs\reviews\codex-20260428-1857-rerun.md:6467:2026-04-28T22:58:05.214685Z ERROR codex_core::tools::router: 
error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | 
Select-String -Pattern \"collection\\('projects'\\)|projectId:\" -CaseSensitive | Select-Object -First 200 | 
ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line }'` rejected: blocked by policy
  docs\reviews\codex-20260428-1857-rerun.md:6468:exec
> docs\reviews\codex-20260428-1857-rerun.md:6469:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -File | Select-String -Pattern \"collection\\('chatThreads'\\)|threadId:\" 
-CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line 
}' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1857-rerun.md:6470:exec
  docs\reviews\codex-20260428-1857-rerun.md:6471:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -File | Select-String -Pattern \"collection\\('projects'\\)|projectId:\" 
-CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line 
}' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1857-rerun.md:6472: declined in 0ms:
> docs\reviews\codex-20260428-1857-rerun.md:6473:`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -File | Select-String -Pattern \"collection\\('chatThreads'\\)|threadId:\" 
-CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line 
}'` rejected: blocked by policy
  docs\reviews\codex-20260428-1857-rerun.md:6474: declined in 0ms:
  docs\reviews\codex-20260428-1857-rerun.md:6475:`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -File | Select-String -Pattern \"collection\\('projects'\\)|projectId:\" 
-CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line 
}'` rejected: blocked by policy
  docs\reviews\codex-20260428-1857-rerun.md:6477:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "rg -n \"projectId:|collection\\('projects'\\)\" ." in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1857-rerun.md:6478:exec
> docs\reviews\codex-20260428-1857-rerun.md:6479:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "rg -n \"threadId:|collection\\('chatThreads'\\)\" ." in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1857-rerun.md:6480: succeeded in 255ms:
> docs\reviews\codex-20260428-1857-rerun.md:6481:.\docs\reviews\codex-20260428-1806.md:5326:        
.collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6482:.\docs\reviews\codex-20260428-1857-rerun.md:2801:         
.collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6483:.\docs\reviews\codex-20260428-1857-rerun.md:4722:         
.collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6484:.\docs\reviews\codex-20260428-1857-rerun.md:5697:        
.collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6485:.\docs\reviews\codex-20260428-1857-rerun.md:6466:2026-04-28T22:58:05.2
13061Z ERROR codex_core::tools::router: error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -File | Select-String -Pattern \"collection\\('chatThreads'\\)|threadId:\" 
-CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + '"':' + "'$_.LineNumber + '"': ' + "'$_.Line 
}'` rejected: blocked by policy
> docs\reviews\codex-20260428-1857-rerun.md:6486:.\docs\reviews\codex-20260428-1857-rerun.md:6469:"C:\\Windows\\System3
2\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | Select-String -Pattern 
\"collection\\('chatThreads'\\)|threadId:\" -CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + 
'"':' + "'$_.LineNumber + '"': ' + "'$_.Line }' in C:\Alok\Business Projects\Almira-Project
> docs\reviews\codex-20260428-1857-rerun.md:6487:.\docs\reviews\codex-20260428-1857-rerun.md:6473:`"C:\\Windows\\System
32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | Select-String -Pattern 
\"collection\\('chatThreads'\\)|threadId:\" -CaseSensitive | Select-Object -First 200 | ForEach-Object { "'$_.Path + 
'"':' + "'$_.LineNumber + '"': ' + "'$_.Line }'` rejected: blocked by policy
> docs\reviews\codex-20260428-1857-rerun.md:6488:.\docs\reviews\codex-20260428-1857-rerun.md:6479:"C:\\Windows\\System3
2\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"threadId:|collection\\('chatThreads'\\)\" ." in 
C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1857-rerun.md:6489:.\packages\lib_core\test\models\message_test.dart:14:        
threadId: 'proj_abc',
  docs\reviews\codex-20260428-1857-rerun.md:6490:.\packages\lib_core\test\models\message_test.dart:39:        
threadId: 'proj_abc',
  docs\reviews\codex-20260428-1857-rerun.md:6492:.\packages\lib_core\test\models\message_test.dart:99:        
threadId: 't',
  docs\reviews\codex-20260428-1857-rerun.md:6493:.\packages\lib_core\test\models\message_test.dart:117:        
threadId: 't',
> 
docs\reviews\codex-20260428-1857-rerun.md:6494:.\apps\customer_app\lib\features\chat\read_tracking_controller.dart:46: 
         .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:6495:.\packages\lib_core\test\cross_tenant_integrity_test.dart:82:         
 threadId: 't1',
  docs\reviews\codex-20260428-1857-rerun.md:6496:.\packages\lib_core\test\components\chat_bubble_test.dart:55:    
threadId: 'project-1',
  docs\reviews\codex-20260428-1857-rerun.md:6497:.\packages\lib_core\test\components\chat_bubble_test.dart:72:    
threadId: 'project-1',
  docs\reviews\codex-20260428-1857-rerun.md:6498:.\packages\lib_core\test\components\chat_bubble_test.dart:87:    
threadId: 'project-1',
> docs\reviews\codex-20260428-1857-rerun.md:6499:.\apps\customer_app\lib\features\chat\chat_controller.dart:110:       
 .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:6500:.\apps\customer_app\lib\features\chat\chat_controller.dart:136:       
 threadId: _projectId,
  docs\reviews\codex-20260428-1857-rerun.md:6501:.\apps\customer_app\lib\features\chat\chat_controller.dart:189:      
threadId: _projectId,
> docs\reviews\codex-20260428-1857-rerun.md:6502:.\apps\customer_app\lib\features\chat\chat_controller.dart:209:       
   .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6503:.\apps\customer_app\lib\features\chat\chat_controller.dart:343:       
     .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6504:.\apps\customer_app\lib\features\chat\chat_controller.dart:403:       
 .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6505:.\apps\customer_app\lib\features\chat\chat_controller.dart:442:       
 .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6506:.\apps\customer_app\lib\features\chat\chat_controller.dart:468:       
 .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6507:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:10
3:            .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6508:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:13
2:                .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6509:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:18
9:            .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6510:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:23
4:                .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6511:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:31
0:                .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6512:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:35
2:            .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6513:.\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:41
6:            .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6514:.\functions\src\join_decision_circle.ts:269:        
.collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6515:.\packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59: 
       .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6516:.\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1
06:      .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6517:.\packages\lib_core\lib\src\repositories\chat_thread_repo.dart:30:    
      .collection('chatThreads');
> docs\reviews\codex-20260428-1857-rerun.md:6518:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:24
8:                .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:6519:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dar
t:125:      threadId: _projectId,
> docs\reviews\codex-20260428-1857-rerun.md:6520:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dar
t:143:          .collection('chatThreads')
  docs\reviews\codex-20260428-1857-rerun.md:6521:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dar
t:192:      threadId: _projectId,
> docs\reviews\codex-20260428-1857-rerun.md:6522:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dar
t:211:          .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6523:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dar
t:252:        .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6524:.\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dar
t:286:        .collection('chatThreads')
> docs\reviews\codex-20260428-1857-rerun.md:6525:.\tools\src\seed_synthetic_shop_0.ts:231:  
batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
> docs\reviews\codex-20260428-1857-rerun.md:6526:.\tools\src\seed_synthetic_shop_0.ts:241:    
shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
  docs\reviews\codex-20260428-1857-rerun.md:6527:.\tools\src\seed_synthetic_shop_0.ts:244:      threadId: 'thread-1',
  docs\reviews\codex-20260428-1857-rerun.md:6528:.\_bmad-output\planning-artifacts\solution-architecture.md:986:  
threadId: "<projectId>",                   // 1:1 with Project
  docs\reviews\codex-20260428-1857-rerun.md:8336:417-                           (request.resource.data.state == 
resource.data.state
  docs\reviews\codex-20260428-1857-rerun.md:8337:418-                            && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly([
> docs\reviews\codex-20260428-1857-rerun.md:8338:419-                                 'occasion', 
'unreadCountForCustomer',
  docs\reviews\codex-20260428-1857-rerun.md:8339:420-                                 'updatedAt', 
'customerDisplayName',
  docs\reviews\codex-20260428-1857-rerun.md:8340:421-                                 'customerPhone', 'customerVpa',
  docs\reviews\codex-20260428-1857-rerun.md:8346:467-
  docs\reviews\codex-20260428-1857-rerun.md:8347:468-      // 
---------------------------------------------------------------------
> docs\reviews\codex-20260428-1857-rerun.md:8348:469-      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, 
SAD §5
  docs\reviews\codex-20260428-1857-rerun.md:8349:470-      // 1:1 chat per project (threadId == projectId).
  docs\reviews\codex-20260428-1857-rerun.md:8350:471-      // Metadata doc: participantUids, unread counts, last 
message preview.
  docs\reviews\codex-20260428-1857-rerun.md:8351:472-      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1857-rerun.md:8352:473-
> docs\reviews\codex-20260428-1857-rerun.md:8353:474-      match /chatThreads/{threadId} {
  docs\reviews\codex-20260428-1857-rerun.md:8354:475-        // Read: any signed-in user can read their own thread 
(customerUid match)
  docs\reviews\codex-20260428-1857-rerun.md:8355:476-        // or operators can read all. For single-shop, any 
signed-in read is safe.
  docs\reviews\codex-20260428-1857-rerun.md:8368:489-
  docs\reviews\codex-20260428-1857-rerun.md:8369:490-        // 
-----------------------------------------------------------------
> docs\reviews\codex-20260428-1857-rerun.md:8370:491-        // 
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1857-rerun.md:8371:492-        // Per PRD P2.5, P2.6, P2.7 + SAD §6 immutability rule.
  docs\reviews\codex-20260428-1857-rerun.md:8372:493-        // Messages are immutable after create — only readByUids 
can update.
  docs\reviews\codex-20260428-1857-rerun.md:8828:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'rg -n "decisionCircle" apps packages functions firestore.rules tools -S' in C:\Alok\Business 
Projects\Almira-Project
  docs\reviews\codex-20260428-1857-rerun.md:8829: succeeded in 229ms:
> docs\reviews\codex-20260428-1857-rerun.md:8830:firestore.rules:179:      //   projects/, customers/, chatThreads/, 
customerMemory/, decisionCircles/
  docs\reviews\codex-20260428-1857-rerun.md:8831:functions\test\join_decision_circle.test.ts:75:    if (sub === 
'decisionCircle') {
  docs\reviews\codex-20260428-1857-rerun.md:8832:functions\src\join_decision_circle.ts:198:          
.collection('decisionCircle')
  docs\reviews\codex-20260428-1857-rerun.md:8963:///
  docs\reviews\codex-20260428-1857-rerun.md:8964:/// Field partition (SAD Â§9 v1.0.4):
> docs\reviews\codex-20260428-1857-rerun.md:8965:///   Customer-owned: `occasion`, `unreadCountForCustomer`
  docs\reviews\codex-20260428-1857-rerun.md:8966:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
  docs\reviews\codex-20260428-1857-rerun.md:8967:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  docs\reviews\codex-20260428-1857-rerun.md:8968:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
  docs\reviews\codex-20260428-1857-rerun.md:8969:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
> docs\reviews\codex-20260428-1857-rerun.md:8970:///                   `unreadCountForShopkeeper`
> docs\reviews\codex-20260428-1857-rerun.md:8971:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  docs\reviews\codex-20260428-1857-rerun.md:8972:///                   (Cloud Function writes only)
  docs\reviews\codex-20260428-1857-rerun.md:8973:///
  docs\reviews\codex-20260428-1857-rerun.md:8991:
  docs\reviews\codex-20260428-1857-rerun.md:8992:    /// Customer-owned. Reset to 0 on open by the customer.
> docs\reviews\codex-20260428-1857-rerun.md:8993:    @Default(0) int unreadCountForCustomer,
  docs\reviews\codex-20260428-1857-rerun.md:8994:
  docs\reviews\codex-20260428-1857-rerun.md:8995:    // ---- Operator-owned fields (SAD Â§9 partition) ----
  docs\reviews\codex-20260428-1857-rerun.md:9034:
  docs\reviews\codex-20260428-1857-rerun.md:9035:    /// Operator-owned. Reset to 0 on open by any operator.
> docs\reviews\codex-20260428-1857-rerun.md:9036:    @Default(0) int unreadCountForShopkeeper,
  docs\reviews\codex-20260428-1857-rerun.md:9037:
  docs\reviews\codex-20260428-1857-rerun.md:9038:    // ---- System-owned fields (Cloud Function writes only) ----
  docs\reviews\codex-20260428-1857-rerun.md:9043:
  docs\reviews\codex-20260428-1857-rerun.md:9044:    /// System-owned. Monotonically advances via transactional get + 
set in
> docs\reviews\codex-20260428-1857-rerun.md:9045:    /// the new-message Cloud Function (SAD Â§9 invariant #3).
> docs\reviews\codex-20260428-1857-rerun.md:9046:    DateTime? lastMessageAt,
  docs\reviews\codex-20260428-1857-rerun.md:9047:
  docs\reviews\codex-20260428-1857-rerun.md:9048:    /// System-owned. Server timestamp on every write regardless of 
actor.
  docs\reviews\codex-20260428-1857-rerun.md:9159:_bmad-output/planning-artifacts/solution-architecture.md-883-  // 
Denormalized chat metadata
  docs\reviews\codex-20260428-1857-rerun.md:9160:_bmad-output/planning-artifacts/solution-architecture.md-884-  
lastMessagePreview: "Bhaiya, polish kab tak ho jayega?",
> docs\reviews\codex-20260428-1857-rerun.md:9161:_bmad-output/planning-artifacts/solution-architecture.md-885-  
lastMessageAt: <timestamp>,
> docs\reviews\codex-20260428-1857-rerun.md:9162:_bmad-output/planning-artifacts/solution-architecture.md-886-  
unreadCountForShopkeeper: 1,
> docs\reviews\codex-20260428-1857-rerun.md:9163:_bmad-output/planning-artifacts/solution-architecture.md-887-  
unreadCountForCustomer: 0,
  docs\reviews\codex-20260428-1857-rerun.md:9164:_bmad-output/planning-artifacts/solution-architecture.md-888-
  docs\reviews\codex-20260428-1857-rerun.md:9165:_bmad-output/planning-artifacts/solution-architecture.md-889-  // 
Decision Circle reference (null if feature flag is off)
  docs\reviews\codex-20260428-1857-rerun.md:9247:--
  docs\reviews\codex-20260428-1857-rerun.md:9248:_bmad-output/planning-artifacts/solution-architecture.md-2141-      
// Append
> docs\reviews\codex-20260428-1857-rerun.md:9249:_bmad-output/planning-artifacts/solution-architecture.md-2142-      
txn.update(chatThreadRef, {
  docs\reviews\codex-20260428-1857-rerun.md:9250:_bmad-output/planning-artifacts/solution-architecture.md-2143-        
participantUids: admin.firestore.FieldValue.arrayUnion(joiningUid),
  docs\reviews\codex-20260428-1857-rerun.md:9251:_bmad-output/planning-artifacts/solution-architecture.md-2144-      
});
  docs\reviews\codex-20260428-1857-rerun.md:9287:_bmad-output/planning-artifacts/solution-architecture.md-2644-| 
`customerDisplayName`, `customerPhone`, `customerVpa` | Operator | Ops app (from customer_memory or UPI intent return) 
|
  docs\reviews\codex-20260428-1857-rerun.md:9288:_bmad-output/planning-artifacts/solution-architecture.md-2645-| 
`occasion` | Customer | Customer app at Project creation, immutable after |
> docs\reviews\codex-20260428-1857-rerun.md:9289:_bmad-output/planning-artifacts/solution-architecture.md-2646-| 
`unreadCountForCustomer` | Customer | Customer app (reset on open) |
> docs\reviews\codex-20260428-1857-rerun.md:9290:_bmad-output/planning-artifacts/solution-architecture.md-2647-| 
`unreadCountForShopkeeper` | Operator | Ops app (reset on open) |
> docs\reviews\codex-20260428-1857-rerun.md:9291:_bmad-output/planning-artifacts/solution-architecture.md-2648-| 
`lastMessagePreview`, `lastMessageAt` | Either | Cloud Function triggered by new message write (neither client writes 
directly) |
  docs\reviews\codex-20260428-1857-rerun.md:9292:_bmad-output/planning-artifacts/solution-architecture.md:2649:| 
`decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
  docs\reviews\codex-20260428-1857-rerun.md:9293:_bmad-output/planning-artifacts/solution-architecture.md-2650-| 
`createdAt`, `updatedAt` | Either | `updatedAt` uses `FieldValue.serverTimestamp()` on every write regardless of actor 
|
  docs\reviews\codex-20260428-1857-rerun.md:9294:_bmad-output/planning-artifacts/solution-architecture.md-2651-
> 
docs\reviews\codex-20260428-1857-rerun.md:9295:_bmad-output/planning-artifacts/solution-architecture.md-2652-**Offline 
write discipline.** When customer-app writes queue during offline, they touch ONLY customer-owned fields. When ops-app 
writes queue during offline, they touch ONLY operator-owned fields. Repository methods enforce this at compile time 
via Freezed sealed unions (`ProjectCustomerPatch` / `ProjectOperatorPatch` / `ProjectSystemPatch` — the third variant 
is Cloud-Function-owned, covering `lastMessagePreview` / `lastMessageAt` / `updatedAt`) — a repository method cannot 
construct a patch that touches the wrong partition. *(Phase 6 IR Check v1.2 patch 2026-04-11: naming corrected from 
stale "`CustomerProjectPatch` vs `OperatorProjectPatch`" to the canonical downstream naming used in PRD Standing Rule 
11, Epics List §11 item 11, I6.12, and the bundle's `components_library.dart` comments. The `ProjectSystemPatch` third 
variant was implicit in the original design and is now explicit. The same sealed-union discipline extends to 
`ChatThread` and `UdhaarLedger` per PRD Standing Rule 11.)* This guarantees that field-merge semantics ARE always 
conflict-free, not just "usually conflict-free." The one remaining cross-partition write — `state: draft → cancelled` 
by either side — uses a Firestore Transaction with an `if-not-committed` precondition.
  docs\reviews\codex-20260428-1857-rerun.md:9296:_bmad-output/planning-artifacts/solution-architecture.md-2653-
  docs\reviews\codex-20260428-1857-rerun.md:9297:_bmad-output/planning-artifacts/solution-architecture.md-2654-**Multi-
day offline replay invariants.**
  docs\reviews\codex-20260428-1857-rerun.md:9298:_bmad-output/planning-artifacts/solution-architecture.md-2655-1. A 
customer offline for 3 days cannot inadvertently revert operator state by replaying stale writes — the partition 
prevents it.
> docs\reviews\codex-20260428-1857-rerun.md:9299:_bmad-output/planning-artifacts/solution-architecture.md-2656-2. An 
operator offline for 3 days cannot overwrite customer messages or unreadCountForCustomer — same reason.
> docs\reviews\codex-20260428-1857-rerun.md:9300:_bmad-output/planning-artifacts/solution-architecture.md-2657-3. 
`lastMessageAt` always advances monotonically because the new-message Cloud Function uses 
`FieldValue.serverTimestamp()` and a transaction `get` before set.
  docs\reviews\codex-20260428-1857-rerun.md:9301:--
  docs\reviews\codex-20260428-1857-rerun.md:9302:_bmad-output/planning-artifacts/solution-architecture.md-2867-- *No 
font subsetting:* rejected — full Noto Sans Devanagari is ~500 KB, too heavy for Tier-3 3G
  docs\reviews\codex-20260428-1857-rerun.md:9344:firestore.rules-177-      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1857-rerun.md:9345:firestore.rules-178-      // Sub-collections expand in Sprints 2–6 as 
stories ship:
> docs\reviews\codex-20260428-1857-rerun.md:9346:firestore.rules:179:      //   projects/, customers/, chatThreads/, 
customerMemory/, decisionCircles/
  docs\reviews\codex-20260428-1857-rerun.md:9347:firestore.rules-180-      //
  docs\reviews\codex-20260428-1857-rerun.md:9348:firestore.rules-181-      // Phase 1.9 code review cleanup (Agent A 
finding #1): the Phase 1.5
  docs\reviews\codex-20260428-1857-rerun.md:9426:177-      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1857-rerun.md:9427:178-      // Sub-collections expand in Sprints 2–6 as stories ship:
> docs\reviews\codex-20260428-1857-rerun.md:9428:179-      //   projects/, customers/, chatThreads/, customerMemory/, 
decisionCircles/
  docs\reviews\codex-20260428-1857-rerun.md:9429:180-      //
  docs\reviews\codex-20260428-1857-rerun.md:9430:181-      // Phase 1.9 code review cleanup (Agent A finding #1): the 
Phase 1.5
  docs\reviews\codex-20260428-1857-rerun.md:9499:467-
  docs\reviews\codex-20260428-1857-rerun.md:9500:468-      // 
---------------------------------------------------------------------
> docs\reviews\codex-20260428-1857-rerun.md:9501:469-      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, 
SAD §5
  docs\reviews\codex-20260428-1857-rerun.md:9502:470-      // 1:1 chat per project (threadId == projectId).
  docs\reviews\codex-20260428-1857-rerun.md:9503:471-      // Metadata doc: participantUids, unread counts, last 
message preview.
  docs\reviews\codex-20260428-1857-rerun.md:9504:472-      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1857-rerun.md:9505:473-
> docs\reviews\codex-20260428-1857-rerun.md:9506:474-      match /chatThreads/{threadId} {
  docs\reviews\codex-20260428-1857-rerun.md:9507:475-        // Read: any signed-in user can read their own thread 
(customerUid match)
  docs\reviews\codex-20260428-1857-rerun.md:9508:476-        // or operators can read all. For single-shop, any 
signed-in read is safe.
  docs\reviews\codex-20260428-1857-rerun.md:9521:489-
  docs\reviews\codex-20260428-1857-rerun.md:9522:490-        // 
-----------------------------------------------------------------
> docs\reviews\codex-20260428-1857-rerun.md:9523:491-        // 
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1857-rerun.md:9524:492-        // Per PRD P2.5, P2.6, P2.7 + SAD §6 immutability rule.
  docs\reviews\codex-20260428-1857-rerun.md:9525:493-        // Messages are immutable after create — only readByUids 
can update.
  docs\reviews\codex-20260428-1919-final.md:539:+        Customer["Customer"]
  docs\reviews\codex-20260428-1919-final.md:540:+        Project["Project + 5 patch classes"]
> docs\reviews\codex-20260428-1919-final.md:541:+        ChatThread["ChatThread + Message"]
  docs\reviews\codex-20260428-1919-final.md:542:+        DC["DecisionCircle"]
  docs\reviews\codex-20260428-1919-final.md:543:+        Udhaar["UdhaarLedger + 3 patches"]
  docs\reviews\codex-20260428-1919-final.md:553:+        CR["CustomerRepo"]
  docs\reviews\codex-20260428-1919-final.md:554:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic 
update)"]
> docs\reviews\codex-20260428-1919-final.md:555:+        CTR["ChatThreadRepo"]
  docs\reviews\codex-20260428-1919-final.md:556:+        UR["UdhaarLedgerRepo"]
  docs\reviews\codex-20260428-1919-final.md:557:+        ISR["InventorySkuRepo"]
  docs\reviews\codex-20260428-1919-final.md:718:+  ├── feedback/{feedbackId}                      create-only
  docs\reviews\codex-20260428-1919-final.md:719:+  ├── projects/{projectId}                       state-machine guarded
> docs\reviews\codex-20260428-1919-final.md:720:+  ├── chatThreads/{threadId}/messages/{msgId}    immutable except 
readByUids
  docs\reviews\codex-20260428-1919-final.md:721:+  ├── customers/{customerId}
  docs\reviews\codex-20260428-1919-final.md:722:+  ├── customer_memory/{uid}                      operator-only 
(private)
  docs\reviews\codex-20260428-1919-final.md:1415:+The codebase uses **three deliberately-distinct (NOT sealed-union) 
Freezed classes** per partitioned entity:
  docs\reviews\codex-20260428-1919-final.md:1416:+
> docs\reviews\codex-20260428-1919-final.md:1417:+- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\reviews\codex-20260428-1919-final.md:1418:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → 
cancelled` only
  docs\reviews\codex-20260428-1919-final.md:1419:+- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and Triple Zero invariant
  docs\reviews\codex-20260428-1919-final.md:1420:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, 
`totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
  docs\reviews\codex-20260428-1919-final.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\reviews\codex-20260428-1919-final.md:1422:+- `ProjectSystemPatch` — Cloud Functions only — 
`lastMessagePreview`, `lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1919-final.md:1423:+
> docs\reviews\codex-20260428-1919-final.md:1424:+`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement 
is **four-layer**:
  docs\reviews\codex-20260428-1919-final.md:1425:+1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\reviews\codex-20260428-1919-final.md:1426:+2. `tools/audit_project_patch_imports.sh` CI script
  docs\reviews\codex-20260428-1919-final.md:2079:+# Export the offending shop's data for forensic analysis.
  docs\reviews\codex-20260428-1919-final.md:2080:+gcloud firestore export 
gs://yugma-dukaan-{env}-breach-snapshots/$(date +%Y%m%d-%H%M)/ \
> docs\reviews\codex-20260428-1919-final.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\reviews\codex-20260428-1919-final.md:2082:+  --project yugma-dukaan-{env}
  docs\reviews\codex-20260428-1919-final.md:2083:+```
  docs\reviews\codex-20260428-1919-final.md:2793:       }
  docs\reviews\codex-20260428-1919-final.md:2794: 
> docs\reviews\codex-20260428-1919-final.md:2795:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1919-final.md:2796:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1919-final.md:2797:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1919-final.md:2798:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1919-final.md:2799:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1919-final.md:2800:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1919-final.md:2801:         .collection('chatThreads')
  docs\reviews\codex-20260428-1919-final.md:2802:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1919-final.md:2803:-        .get();
  docs\reviews\codex-20260428-1919-final.md:3665:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1919-final.md:3666:+    }
> docs\reviews\codex-20260428-1919-final.md:3667:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1919-final.md:3668:+      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1919-final.md:3669:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1919-final.md:4550://   1. Migrate Decision Circle membership document
  docs\reviews\codex-20260428-1919-final.md:4551://   2. Reassign Project.customerUid from source â†’ dest
> docs\reviews\codex-20260428-1919-final.md:4552://   3. Update ChatThread.participantUids arrays
  docs\reviews\codex-20260428-1919-final.md:4553:// Returns: { success: true }
  docs\reviews\codex-20260428-1919-final.md:4554:// 
=============================================================================
  docs\reviews\codex-20260428-1919-final.md:4800:      }
  docs\reviews\codex-20260428-1919-final.md:4801:
> docs\reviews\codex-20260428-1919-final.md:4802:      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  docs\reviews\codex-20260428-1919-final.md:4803:      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1919-final.md:4804:      // whose threadId equals the token's projectId (architecture 
Â§6.1 â€”
> docs\reviews\codex-20260428-1919-final.md:4805:      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1919-final.md:4806:      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1919-final.md:4807:        .collection('chatThreads')
  docs\reviews\codex-20260428-1919-final.md:4808:        .where('participantUids', 'array-contains', sourceUid);
  docs\reviews\codex-20260428-1919-final.md:4809:      if (tokenPayload) {
  docs\reviews\codex-20260428-1919-final.md:5075:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1919-final.md:5076:      // Sub-collections expand in Sprints 2â€“6 as stories ship:
> docs\reviews\codex-20260428-1919-final.md:5077:      //   projects/, customers/, chatThreads/, customerMemory/, 
decisionCircles/
  docs\reviews\codex-20260428-1919-final.md:5078:      //
  docs\reviews\codex-20260428-1919-final.md:5079:      // Phase 1.9 code review cleanup (Agent A finding #1): the 
Phase 1.5
  docs\reviews\codex-20260428-1919-final.md:5315:                           (request.resource.data.state == 
resource.data.state
  docs\reviews\codex-20260428-1919-final.md:5316:                            && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly([
> docs\reviews\codex-20260428-1919-final.md:5317:                                 'occasion', 'unreadCountForCustomer',
  docs\reviews\codex-20260428-1919-final.md:5318:                                 'updatedAt', 'customerDisplayName',
  docs\reviews\codex-20260428-1919-final.md:5319:                                 'customerPhone', 'customerVpa',
  docs\reviews\codex-20260428-1919-final.md:5365:
  docs\reviews\codex-20260428-1919-final.md:5366:      // 
---------------------------------------------------------------------
> docs\reviews\codex-20260428-1919-final.md:5367:      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD 
Â§5
  docs\reviews\codex-20260428-1919-final.md:5368:      // 1:1 chat per project (threadId == projectId).
  docs\reviews\codex-20260428-1919-final.md:5369:      // Metadata doc: participantUids, unread counts, last message 
preview.
  docs\reviews\codex-20260428-1919-final.md:5370:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1919-final.md:5371:
> docs\reviews\codex-20260428-1919-final.md:5372:      match /chatThreads/{threadId} {
  docs\reviews\codex-20260428-1919-final.md:5373:        // Read: any signed-in user can read their own thread 
(customerUid match)
  docs\reviews\codex-20260428-1919-final.md:5374:        // or operators can read all. For single-shop, any signed-in 
read is safe.
  docs\reviews\codex-20260428-1919-final.md:5387:
  docs\reviews\codex-20260428-1919-final.md:5388:        // 
-----------------------------------------------------------------
> docs\reviews\codex-20260428-1919-final.md:5389:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1919-final.md:5390:        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
  docs\reviews\codex-20260428-1919-final.md:5391:        // Messages are immutable after create â€” only readByUids 
can update.
  docs\reviews\codex-20260428-1919-final.md:6313:       }
  docs\reviews\codex-20260428-1919-final.md:6314: 
> docs\reviews\codex-20260428-1919-final.md:6315:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1919-final.md:6316:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1919-final.md:6317:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1919-final.md:6318:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1919-final.md:6319:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1919-final.md:6320:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1919-final.md:6321:         .collection('chatThreads')
  docs\reviews\codex-20260428-1919-final.md:6322:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1919-final.md:6323:-        .get();
  docs\reviews\codex-20260428-1919-final.md:6546:+}
  docs\reviews\codex-20260428-1919-final.md:6547:
> docs\reviews\codex-20260428-1919-final.md:6548:2026-04-28T23:20:27.236598Z ERROR codex_core::tools::router: 
error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Path 
packages,apps,functions,tools -Include *.dart,*.ts | Select-String -Pattern 
"threadId|projectId:|decisionCircle|decision_circles|chatThreads" | Select-Object -First 200 | ForEach-Object { 
$_.Path + '"':' + "'$_.LineNumber + '"':' + "'$_.Line }'` rejected: blocked by policy
  docs\reviews\codex-20260428-1919-final.md:6549:exec
  docs\reviews\codex-20260428-1919-final.md:6550:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'Get-Content functions/test/join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1919-final.md:6551:exec
> docs\reviews\codex-20260428-1919-final.md:6552:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'Get-ChildItem -Recurse -Path packages,apps,functions,tools -Include *.dart,*.ts | Select-String -Pattern 
"threadId|projectId:|decisionCircle|decision_circles|chatThreads" | Select-Object -First 200 | ForEach-Object { 
$_.Path + '"':' + "'$_.LineNumber + '"':' + "'$_.Line }' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1919-final.md:6553: declined in 0ms:
> docs\reviews\codex-20260428-1919-final.md:6554:`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'Get-ChildItem -Recurse -Path packages,apps,functions,tools -Include *.dart,*.ts | Select-String -Pattern 
"threadId|projectId:|decisionCircle|decision_circles|chatThreads" | Select-Object -First 200 | ForEach-Object { 
$_.Path + '"':' + "'$_.LineNumber + '"':' + "'$_.Line }'` rejected: blocked by policy
  docs\reviews\codex-20260428-1919-final.md:6555: succeeded in 893ms:
  docs\reviews\codex-20260428-1919-final.md:6556:// 
=============================================================================
  docs\reviews\codex-20260428-1919-final.md:6631:      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1919-final.md:6632:    }
> docs\reviews\codex-20260428-1919-final.md:6633:    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1919-final.md:6634:      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1919-final.md:6635:      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1919-final.md:6793:});
  docs\reviews\codex-20260428-1919-final.md:6794:
> docs\reviews\codex-20260428-1919-final.md:6795:2026-04-28T23:20:31.819540Z ERROR codex_core::tools::router: 
error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Path 
packages,apps,functions,tools -Include *.dart,*.ts | Select-String -Pattern 
'threadId|projectId:|decisionCircle|decision_circles|chatThreads' | Select-Object -First 200 | ForEach-Object { 
\"{0}:{1}:{2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }'` rejected: blocked by policy
  docs\reviews\codex-20260428-1919-final.md:6796:exec
> docs\reviews\codex-20260428-1919-final.md:6797:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -Path packages,apps,functions,tools -Include *.dart,*.ts | Select-String -Pattern 
'threadId|projectId:|decisionCircle|decision_circles|chatThreads' | Select-Object -First 200 | ForEach-Object { 
\"{0}:{1}:{2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1919-final.md:6798: declined in 0ms:
> docs\reviews\codex-20260428-1919-final.md:6799:`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "Get-ChildItem -Recurse -Path packages,apps,functions,tools -Include *.dart,*.ts | Select-String -Pattern 
'threadId|projectId:|decisionCircle|decision_circles|chatThreads' | Select-Object -First 200 | ForEach-Object { 
\"{0}:{1}:{2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }'` rejected: blocked by policy
  docs\reviews\codex-20260428-1919-final.md:6800:exec
  docs\reviews\codex-20260428-1919-final.md:6801:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'rg -n "decision_circles|decisionCircle|threadId|projectId" packages apps functions tools' in 
C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1919-final.md:6837:tools\src\seed_synthetic_shop_0.ts:56:    initializeAdminApp({ 
projectId: PROJECT_ID });
  docs\reviews\codex-20260428-1919-final.md:6838:tools\src\seed_synthetic_shop_0.ts:68:      projectId: PROJECT_ID,
> docs\reviews\codex-20260428-1919-final.md:6839:tools\src\seed_synthetic_shop_0.ts:230:  // 9. 
/shops/{shopId}/chatThreads/{threadId}
> docs\reviews\codex-20260428-1919-final.md:6840:tools\src\seed_synthetic_shop_0.ts:239:  // 10. 
/shops/{shopId}/chatThreads/{threadId}/messages/{msgId}
  docs\reviews\codex-20260428-1919-final.md:6841:tools\src\seed_synthetic_shop_0.ts:244:      threadId: 'thread-1',
  docs\reviews\codex-20260428-1919-final.md:6842:functions\test\join_decision_circle.test.ts:75:    if (sub === 
'decisionCircle') {
  docs\reviews\codex-20260428-1919-final.md:6963:packages\lib_core\lib\src\models\project.dart:64:    required String 
projectId,
  docs\reviews\codex-20260428-1919-final.md:6964:packages\lib_core\lib\src\models\project.dart:109:    String? 
decisionCircleId,
> docs\reviews\codex-20260428-1919-final.md:6965:packages\lib_core\lib\src\models\message.dart:4://   
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1919-final.md:6966:packages\lib_core\lib\src\models\message.dart:98:    required String 
threadId,
  docs\reviews\codex-20260428-1919-final.md:6967:packages\lib_core\lib\src\models\message.dart:99:    required String 
projectId,
  docs\reviews\codex-20260428-1919-final.md:6969:packages\lib_core\lib\src\models\decision_circle.dart:6:// 
Feature-flagged via `decisionCircleEnabled`.
  docs\reviews\codex-20260428-1919-final.md:6970:packages\lib_core\lib\src\models\decision_circle.dart:37:    required 
String projectId,
> docs\reviews\codex-20260428-1919-final.md:6971:packages\lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — 
Freezed model for /shops/{shopId}/chatThreads/{threadId}.
  docs\reviews\codex-20260428-1919-final.md:6972:packages\lib_core\lib\src\models\chat_thread.dart:15:    required 
String threadId,
  docs\reviews\codex-20260428-1919-final.md:6973:packages\lib_core\lib\src\models\chat_thread.dart:17:    required 
String projectId,
  docs\reviews\codex-20260428-1919-final.md:7016:packages\lib_core\test\cross_tenant_integrity_test.dart:84:          
projectId: 'p1',
  docs\reviews\codex-20260428-1919-final.md:7017:packages\lib_core\test\cross_tenant_integrity_test.dart:354:      
projectId: 'p1',
> docs\reviews\codex-20260428-1919-final.md:7018:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:32:  
Future<ChatThread?> getById(String threadId) async {
  docs\reviews\codex-20260428-1919-final.md:7019:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:33:    
final snap = await _collection().doc(threadId).get();
  docs\reviews\codex-20260428-1919-final.md:7020:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:37:      
'threadId': threadId,
> docs\reviews\codex-20260428-1919-final.md:7021:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:41:  
Stream<ChatThread?> watchById(String threadId) =>
  docs\reviews\codex-20260428-1919-final.md:7022:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:42:      
_collection().doc(threadId).snapshots().map((snap) {
  docs\reviews\codex-20260428-1919-final.md:7023:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:46:      
    'threadId': threadId,
  docs\reviews\codex-20260428-1919-final.md:7273:apps\customer_app\lib\features\chat\chat_controller.dart:469:        
.doc(_projectId)
  docs\reviews\codex-20260428-1919-final.md:7274:packages\lib_core\lib\src\adapters\comms_channel.dart:41:    required 
this.projectId,
> docs\reviews\codex-20260428-1919-final.md:7275:packages\lib_core\lib\src\adapters\comms_channel.dart:48:  /// equals 
the `threadId` per SAD §5 ChatThread schema (1:1 mapping).
  docs\reviews\codex-20260428-1919-final.md:7276:packages\lib_core\lib\src\adapters\comms_channel.dart:49:  final 
String projectId;
  docs\reviews\codex-20260428-1919-final.md:7277:packages\lib_core\lib\src\adapters\comms_channel.dart:56:  /// Create 
a Firestore handle. The caller uses [shopId] + [projectId] to
  docs\reviews\codex-20260428-1919-final.md:7278:packages\lib_core\lib\src\adapters\comms_channel.dart:60:    required 
super.projectId,
> docs\reviews\codex-20260428-1919-final.md:7279:packages\lib_core\lib\src\adapters\comms_channel.dart:63:  /// The 
threadId is 1:1 with the Project per SAD §5 ChatThread schema.
  docs\reviews\codex-20260428-1919-final.md:7280:packages\lib_core\lib\src\adapters\comms_channel.dart:64:  String get 
threadId => projectId;
  docs\reviews\codex-20260428-1919-final.md:7281:packages\lib_core\lib\src\adapters\comms_channel.dart:75:    required 
super.projectId,
  docs\reviews\codex-20260428-1919-final.md:7282:packages\lib_core\lib\src\adapters\comms_channel.dart:143:///   1. 
Every method takes `shopId` + `projectId` as explicit parameters —
  docs\reviews\codex-20260428-1919-final.md:7283:packages\lib_core\lib\src\adapters\comms_channel.dart:166:    
required String projectId,
> docs\reviews\codex-20260428-1919-final.md:7284:packages\lib_core\lib\src\adapters\comms_channel.dart:172:  /// 
`shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
  docs\reviews\codex-20260428-1919-final.md:7285:packages\lib_core\lib\src\adapters\comms_channel.dart:186:    
required String projectId,
  docs\reviews\codex-20260428-1919-final.md:7286:packages\lib_core\lib\src\adapters\comms_channel.dart:205:    
required String projectId,
  docs\reviews\codex-20260428-1919-final.md:7287:packages\lib_core\lib\src\adapters\comms_channel.dart:224:    
required String projectId,
> docs\reviews\codex-20260428-1919-final.md:7288:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:5://  
 /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
> docs\reviews\codex-20260428-1919-final.md:7289:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  
/// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
  docs\reviews\codex-20260428-1919-final.md:7290:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:54:   
 String projectId,
  docs\reviews\codex-20260428-1919-final.md:7291:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:60:   
     .doc(projectId)
  docs\reviews\codex-20260428-1919-final.md:7872:
  docs\reviews\codex-20260428-1919-final.md:7873:exec
> docs\reviews\codex-20260428-1919-final.md:7874:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "rg -n \"unreadCountForCustomer|amountReceivedByShop|state: 
'closed'|closedAt|paymentConfirmedByCustomer|updatedAt\" apps packages/lib_core | Select-Object -First 200" in 
C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1919-final.md:7875: succeeded in 310ms:
  docs\reviews\codex-20260428-1919-final.md:7876:packages/lib_core\test\cross_tenant_integrity_test.dart:15://     
Project has the `amountReceivedByShop` invariant, and the three
  docs\reviews\codex-20260428-1919-final.md:7881:packages/lib_core\test\cross_tenant_integrity_test.dart:162:      
test('amountReceivedByShop < totalAmount VIOLATES', () {
  docs\reviews\codex-20260428-1919-final.md:7882:packages/lib_core\test\cross_tenant_integrity_test.dart:165:          
amountReceivedByShop: 24000, // commission-like leakage
> docs\reviews\codex-20260428-1919-final.md:7883:packages/lib_core\test\cross_tenant_integrity_test.dart:200:          
unreadCountForCustomer: 0,
> docs\reviews\codex-20260428-1919-final.md:7884:packages/lib_core\test\cross_tenant_integrity_test.dart:203:        
expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
  docs\reviews\codex-20260428-1919-final.md:7885:packages/lib_core\test\cross_tenant_integrity_test.dart:207:        
expect(map.keys, isNot(contains('amountReceivedByShop')));
  docs\reviews\codex-20260428-1919-final.md:7886:packages/lib_core\test\cross_tenant_integrity_test.dart:211:      
test('ProjectOperatorPatch.toFirestoreMap() can emit amountReceivedByShop',
  docs\reviews\codex-20260428-1919-final.md:7888:packages/lib_core\test\cross_tenant_integrity_test.dart:219:        
expect(map['amountReceivedByShop'], equals(25000));
  docs\reviews\codex-20260428-1919-final.md:7889:packages/lib_core\test\cross_tenant_integrity_test.dart:307:          
'amountReceivedByShop': 0,
> docs\reviews\codex-20260428-1919-final.md:7890:packages/lib_core\test\cross_tenant_integrity_test.dart:314:          
  unreadCountForCustomer: 0,
  docs\reviews\codex-20260428-1919-final.md:7891:packages/lib_core\test\cross_tenant_integrity_test.dart:328:        
expect(snap.data()!['amountReceivedByShop'], equals(0));
  docs\reviews\codex-20260428-1919-final.md:7892:packages/lib_core\test\invoice\invoice_template_test.dart:53:      
amountReceivedByShop: 45000,
  docs\reviews\codex-20260428-1919-final.md:7895:packages/lib_core\lib\src\theme\shop_theme_tokens.dart:235:        
updatedAt: DateTime(2026, 4, 11),
  docs\reviews\codex-20260428-1919-final.md:7896:packages/lib_core\lib\src\theme\shop_theme_tokens.dart:282:        
updatedAt: DateTime(2026, 4, 11),
> docs\reviews\codex-20260428-1919-final.md:7897:packages/lib_core\test\fails_to_compile\customer_app_constructs_chat_t
hread_operator_patch.dart:27:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
  docs\reviews\codex-20260428-1919-final.md:7898:apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart
:229:                  'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:7899:apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart
:322:              'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:7900:packages/lib_core\test\repositories\project_repo_test.dart:6://   2. 
Triple Zero invariant: amountReceivedByShop == totalAmount
  docs\reviews\codex-20260428-1919-final.md:7901:packages/lib_core\test\repositories\project_repo_test.dart:49:      
'amountReceivedByShop': 0,
> docs\reviews\codex-20260428-1919-final.md:7902:packages/lib_core\test\repositories\project_repo_test.dart:51:      
'unreadCountForCustomer': 0,
  docs\reviews\codex-20260428-1919-final.md:7903:packages/lib_core\test\repositories\project_repo_test.dart:104:    
test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',
  docs\reviews\codex-20260428-1919-final.md:7904:packages/lib_core\test\repositories\project_repo_test.dart:127:      
expect(data['amountReceivedByShop'], data['totalAmount']);
  docs\reviews\codex-20260428-1919-final.md:7907:packages/lib_core\test\repositories\project_repo_test.dart:238:      
int? amountReceivedByShop,
  docs\reviews\codex-20260428-1919-final.md:7908:packages/lib_core\test\repositories\project_repo_test.dart:248:       
 'amountReceivedByShop': amountReceivedByShop ?? totalAmount,
> docs\reviews\codex-20260428-1919-final.md:7909:packages/lib_core\test\repositories\project_repo_test.dart:250:       
 'unreadCountForCustomer': 0,
  docs\reviews\codex-20260428-1919-final.md:7910:packages/lib_core\test\repositories\project_repo_test.dart:273:      
// The transaction internally asserts amountReceivedByShop == totalAmount
  docs\reviews\codex-20260428-1919-final.md:7911:packages/lib_core\test\repositories\project_repo_test.dart:290:       
 amountReceivedByShop: 21000, // != totalAmount — violation
  docs\reviews\codex-20260428-1919-final.md:7972:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.
dart:242:        .fold<int>(0, (sum, p) => sum + (p.totalAmount - p.amountReceivedByShop));
  
docs\reviews\codex-20260428-1919-final.md:7973:packages/lib_core\lib\src\feature_flags\kill_switch_listener.dart:199:  
            'updatedAt': _normalizeTimestamp(raw['updatedAt']),
> docs\reviews\codex-20260428-1919-final.md:7974:apps\customer_app\lib\features\chat\chat_controller.dart:131:        
'unreadCountForCustomer': 0,
> docs\reviews\codex-20260428-1919-final.md:7975:apps\customer_app\lib\features\chat\chat_controller.dart:153:      
const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
  docs\reviews\codex-20260428-1919-final.md:7976:apps\customer_app\lib\features\chat\chat_controller.dart:335:         
 'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:7977:apps\customer_app\lib\features\project\draft_controller.dart:107:     
   'updatedAt': _normalizeTimestamp(raw['updatedAt']),
  docs\reviews\codex-20260428-1919-final.md:7978:apps\customer_app\lib\features\project\draft_controller.dart:284:     
 'amountReceivedByShop': 0,
> docs\reviews\codex-20260428-1919-final.md:7979:apps\customer_app\lib\features\project\draft_controller.dart:287:     
 'unreadCountForCustomer': 0,
  docs\reviews\codex-20260428-1919-final.md:7980:apps\customer_app\lib\features\project\draft_controller.dart:290:     
 'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:7981:apps\customer_app\lib\features\project\draft_controller.dart:366:     
 'updatedAt': FieldValue.serverTimestamp(),
> docs\reviews\codex-20260428-1919-final.md:7982:packages/lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) 
int unreadCountForCustomer,
  docs\reviews\codex-20260428-1919-final.md:7983:apps\customer_app\lib\features\pariwar\persona_toggle.dart:114:       
   'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:7984:apps\customer_app\lib\features\orders\order_list_screen.dart:27:/// 
Provider for customer's projects list, sorted by updatedAt desc.
  docs\reviews\codex-20260428-1919-final.md:7998:packages/lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get 
isClosed => closedAt != null || runningBalance == 0;
  docs\reviews\codex-20260428-1919-final.md:7999:packages/lib_core\lib\src\adapters\comms_channel_whatsapp.dart:127:   
     _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
> docs\reviews\codex-20260428-1919-final.md:8000:packages/lib_core\lib\src\models\project_patch.dart:40:/// 
`unreadCountForCustomer` (reset on open). Both are immutable-against-replay
> docs\reviews\codex-20260428-1919-final.md:8001:packages/lib_core\lib\src\models\project_patch.dart:41:/// because 
`occasion` is write-once and `unreadCountForCustomer` is monotonic.
> docs\reviews\codex-20260428-1919-final.md:8002:packages/lib_core\lib\src\models\project_patch.dart:52:    int? 
unreadCountForCustomer,
> docs\reviews\codex-20260428-1919-final.md:8003:packages/lib_core\lib\src\models\project_patch.dart:61:    if 
(unreadCountForCustomer != null) {
> docs\reviews\codex-20260428-1919-final.md:8004:packages/lib_core\lib\src\models\project_patch.dart:62:      
out['unreadCountForCustomer'] = unreadCountForCustomer;
  docs\reviews\codex-20260428-1919-final.md:8005:packages/lib_core\lib\src\models\project_patch.dart:88:/// 
operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,
  docs\reviews\codex-20260428-1919-final.md:8006:packages/lib_core\lib\src\models\project_patch.dart:95:/// Triple 
Zero invariant (`amountReceivedByShop == totalAmount`) at write time.
  docs\reviews\codex-20260428-1919-final.md:8021:packages/lib_core\lib\src\models\project_patch.dart:322:    if 
(updatedAt != null) out['updatedAt'] = updatedAt;
  docs\reviews\codex-20260428-1919-final.md:8022:packages/lib_core\lib\src\models\curated_shortlist.dart:81:    
DateTime? updatedAt,
> docs\reviews\codex-20260428-1919-final.md:8023:packages/lib_core\lib\src\models\chat_thread_patch.dart:5://   - 
Participant (customer) patches: unreadCountForCustomer only
> docs\reviews\codex-20260428-1919-final.md:8024:packages/lib_core\lib\src\models\chat_thread_patch.dart:20:    int? 
unreadCountForCustomer,
> docs\reviews\codex-20260428-1919-final.md:8025:packages/lib_core\lib\src\models\chat_thread_patch.dart:27:    if 
(unreadCountForCustomer != null) {
> docs\reviews\codex-20260428-1919-final.md:8026:packages/lib_core\lib\src\models\chat_thread_patch.dart:28:      
out['unreadCountForCustomer'] = unreadCountForCustomer;
> docs\reviews\codex-20260428-1919-final.md:8027:packages/lib_core\lib\src\models\project.dart:48:///   
Customer-owned: `occasion`, `unreadCountForCustomer`
  docs\reviews\codex-20260428-1919-final.md:8028:packages/lib_core\lib\src\models\project.dart:49:///   
Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
  docs\reviews\codex-20260428-1919-final.md:8029:packages/lib_core\lib\src\models\project.dart:51:///                  
 `closedAt`, `customerDisplayName`, `customerPhone`,
> docs\reviews\codex-20260428-1919-final.md:8030:packages/lib_core\lib\src\models\project.dart:54:///   System-owned:  
 `lastMessagePreview`, `lastMessageAt`, `updatedAt`
> docs\reviews\codex-20260428-1919-final.md:8031:packages/lib_core\lib\src\models\project.dart:76:    @Default(0) int 
unreadCountForCustomer,
  docs\reviews\codex-20260428-1919-final.md:8032:packages/lib_core\lib\src\models\project.dart:92:    @Default(0) int 
amountReceivedByShop,
  docs\reviews\codex-20260428-1919-final.md:8033:packages/lib_core\lib\src\models\project.dart:101:    DateTime? 
closedAt,
  docs\reviews\codex-20260428-1919-final.md:8402:
  docs\reviews\codex-20260428-1919-final.md:8403:exec
> docs\reviews\codex-20260428-1919-final.md:8404:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "rg -n \"applySystemPatch\\(|lastMessagePreview|lastMessageAt\" apps packages/lib_core functions" in 
C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1919-final.md:8405: succeeded in 379ms:
> docs\reviews\codex-20260428-1919-final.md:8406:apps\customer_app\lib\features\chat\chat_controller.dart:15://   - 
Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
> docs\reviews\codex-20260428-1919-final.md:8407:apps\customer_app\lib\features\orders\order_list_screen.dart:54:      
        'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
  docs\reviews\codex-20260428-1919-final.md:8408:apps\customer_app\lib\features\orders\order_list_screen.dart:203:     
       if (project.lastMessagePreview != null) ...[
  docs\reviews\codex-20260428-1919-final.md:8409:apps\customer_app\lib\features\orders\order_list_screen.dart:206:     
           project.lastMessagePreview!,
> docs\reviews\codex-20260428-1919-final.md:8410:apps\customer_app\lib\features\orders\order_detail_screen.dart:59:    
  'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
> docs\reviews\codex-20260428-1919-final.md:8411:packages/lib_core\test\cross_tenant_integrity_test.dart:208:        
expect(map.keys, isNot(contains('lastMessageAt')));
> docs\reviews\codex-20260428-1919-final.md:8412:packages/lib_core\test\cross_tenant_integrity_test.dart:224:        
expect(map.keys, isNot(contains('lastMessageAt')));
  docs\reviews\codex-20260428-1919-final.md:8413:packages/lib_core\test\cross_tenant_integrity_test.dart:230:          
lastMessagePreview: 'hello',
> docs\reviews\codex-20260428-1919-final.md:8414:packages/lib_core\test\cross_tenant_integrity_test.dart:231:          
lastMessageAt: now,
> docs\reviews\codex-20260428-1919-final.md:8415:packages/lib_core\test\cross_tenant_integrity_test.dart:234:        
expect(map.keys, containsAll(['lastMessagePreview', 'lastMessageAt']));
  docs\reviews\codex-20260428-1919-final.md:8416:packages/lib_core\test\fails_to_compile\customer_app_constructs_operat
or_patch.dart:57:  // const illegalSystemPatch = ProjectSystemPatch(lastMessagePreview: 'oops');
  docs\reviews\codex-20260428-1919-final.md:8417:packages/lib_core\test\fails_to_compile\customer_app_constructs_chat_t
hread_operator_patch.dart:39:  //   lastMessagePreview: 'oops',
  
docs\reviews\codex-20260428-1919-final.md:8418:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:259:  
          // B1.7 AC #6: update Project lastMessagePreview.
  
docs\reviews\codex-20260428-1919-final.md:8419:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:266:  
            'lastMessagePreview': '🎤 आवाज़ नोट',
> 
docs\reviews\codex-20260428-1919-final.md:8420:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:267:  
            'lastMessageAt': FieldValue.serverTimestamp(),
> 
docs\reviews\codex-20260428-1919-final.md:8421:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:42:  
  'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
  docs\reviews\codex-20260428-1919-final.md:8422:apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:33
5:            if (project.lastMessagePreview != null) ...[
  docs\reviews\codex-20260428-1919-final.md:8423:apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:33
8:                project.lastMessagePreview!,
> docs\reviews\codex-20260428-1919-final.md:8424:packages/lib_core\lib\src\models\chat_thread_patch.dart:7://   - 
System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
> docs\reviews\codex-20260428-1919-final.md:8425:packages/lib_core\lib\src\models\chat_thread_patch.dart:56:    
DateTime? lastMessageAt,
  docs\reviews\codex-20260428-1919-final.md:8426:packages/lib_core\lib\src\models\chat_thread_patch.dart:57:    
String? lastMessagePreview,
> docs\reviews\codex-20260428-1919-final.md:8427:packages/lib_core\lib\src\models\chat_thread_patch.dart:64:    if 
(lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
  docs\reviews\codex-20260428-1919-final.md:8428:packages/lib_core\lib\src\models\chat_thread_patch.dart:65:    if 
(lastMessagePreview != null) {
  docs\reviews\codex-20260428-1919-final.md:8429:packages/lib_core\lib\src\models\chat_thread_patch.dart:66:      
out['lastMessagePreview'] = lastMessagePreview;
> docs\reviews\codex-20260428-1919-final.md:8430:packages/lib_core\lib\src\models\chat_thread.dart:22:    DateTime? 
lastMessageAt,
  docs\reviews\codex-20260428-1919-final.md:8431:packages/lib_core\lib\src\models\chat_thread.dart:23:    String? 
lastMessagePreview,
> docs\reviews\codex-20260428-1919-final.md:8432:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.
dart:49:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
> docs\reviews\codex-20260428-1919-final.md:8433:packages/lib_core\lib\src\models\project_patch.dart:304:/// All three 
fields maintain monotonic invariants — `lastMessageAt` uses
  docs\reviews\codex-20260428-1919-final.md:8434:packages/lib_core\lib\src\models\project_patch.dart:309:    String? 
lastMessagePreview,
> docs\reviews\codex-20260428-1919-final.md:8435:packages/lib_core\lib\src\models\project_patch.dart:310:    DateTime? 
lastMessageAt,
  docs\reviews\codex-20260428-1919-final.md:8436:packages/lib_core\lib\src\models\project_patch.dart:318:    if 
(lastMessagePreview != null) {
  docs\reviews\codex-20260428-1919-final.md:8437:packages/lib_core\lib\src\models\project_patch.dart:319:      
out['lastMessagePreview'] = lastMessagePreview;
> docs\reviews\codex-20260428-1919-final.md:8438:packages/lib_core\lib\src\models\project_patch.dart:321:    if 
(lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
> docs\reviews\codex-20260428-1919-final.md:8439:packages/lib_core\lib\src\models\project.dart:54:///   System-owned:  
 `lastMessagePreview`, `lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1919-final.md:8440:packages/lib_core\lib\src\models\project.dart:125:    String? 
lastMessagePreview,
> docs\reviews\codex-20260428-1919-final.md:8441:packages/lib_core\lib\src\models\project.dart:129:    DateTime? 
lastMessageAt,
  docs\reviews\codex-20260428-1919-final.md:8442:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:70:  
Future<void> applySystemPatch(
  docs\reviews\codex-20260428-1919-final.md:8443:packages/lib_core\lib\src\repositories\project_repo.dart:13://   3. 
applySystemPatch(projectId, ProjectSystemPatch)       — Cloud Functions
  docs\reviews\codex-20260428-1919-final.md:8502:        ? projectId.substring(projectId.length - 3).toUpperCase()
  docs\reviews\codex-20260428-1919-final.md:8503:        : projectId.toUpperCase();
> docs\reviews\codex-20260428-1919-final.md:8504:    final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);
  docs\reviews\codex-20260428-1919-final.md:8505:
  docs\reviews\codex-20260428-1919-final.md:8506:    return chatAsync.when(
  docs\reviews\codex-20260428-1919-final.md:8694:                .collection('shops')
  docs\reviews\codex-20260428-1919-final.md:8695:                .doc(shopId)
> docs\reviews\codex-20260428-1919-final.md:8696:                .collection('chatThreads')
  docs\reviews\codex-20260428-1919-final.md:8697:                .doc(projectId)
  docs\reviews\codex-20260428-1919-final.md:8698:                .collection('messages')
  docs\reviews\codex-20260428-1919-final.md:8713:                .set(<String, dynamic>{
  docs\reviews\codex-20260428-1919-final.md:8714:              'lastMessagePreview': 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ',
> docs\reviews\codex-20260428-1919-final.md:8715:              'lastMessageAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:8716:              'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:8717:            }, SetOptions(merge: true));
  docs\reviews\codex-20260428-1919-final.md:9238:      'lineItemsCount': items.length,
  docs\reviews\codex-20260428-1919-final.md:9239:      'lineItems': items.map((e) => e.toJson()).toList(),
> docs\reviews\codex-20260428-1919-final.md:9240:      'unreadCountForCustomer': 0,
> docs\reviews\codex-20260428-1919-final.md:9241:      'unreadCountForShopkeeper': 0,
  docs\reviews\codex-20260428-1919-final.md:9242:      'createdAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1919-final.md:9243:      'updatedAt': FieldValue.serverTimestamp(),
  docs\reviews\codex-20260428-1933-clean.md:543:+        Customer["Customer"]
  docs\reviews\codex-20260428-1933-clean.md:544:+        Project["Project + 5 patch classes"]
> docs\reviews\codex-20260428-1933-clean.md:545:+        ChatThread["ChatThread + Message"]
  docs\reviews\codex-20260428-1933-clean.md:546:+        DC["DecisionCircle"]
  docs\reviews\codex-20260428-1933-clean.md:547:+        Udhaar["UdhaarLedger + 3 patches"]
  docs\reviews\codex-20260428-1933-clean.md:557:+        CR["CustomerRepo"]
  docs\reviews\codex-20260428-1933-clean.md:558:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic 
update)"]
> docs\reviews\codex-20260428-1933-clean.md:559:+        CTR["ChatThreadRepo"]
  docs\reviews\codex-20260428-1933-clean.md:560:+        UR["UdhaarLedgerRepo"]
  docs\reviews\codex-20260428-1933-clean.md:561:+        ISR["InventorySkuRepo"]
  docs\reviews\codex-20260428-1933-clean.md:722:+  ├── feedback/{feedbackId}                      create-only
  docs\reviews\codex-20260428-1933-clean.md:723:+  ├── projects/{projectId}                       state-machine guarded
> docs\reviews\codex-20260428-1933-clean.md:724:+  ├── chatThreads/{threadId}/messages/{msgId}    immutable except 
readByUids
  docs\reviews\codex-20260428-1933-clean.md:725:+  ├── customers/{customerId}
  docs\reviews\codex-20260428-1933-clean.md:726:+  ├── customer_memory/{uid}                      operator-only 
(private)
  docs\reviews\codex-20260428-1933-clean.md:1419:+The codebase uses **three deliberately-distinct (NOT sealed-union) 
Freezed classes** per partitioned entity:
  docs\reviews\codex-20260428-1933-clean.md:1420:+
> docs\reviews\codex-20260428-1933-clean.md:1421:+- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\reviews\codex-20260428-1933-clean.md:1422:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → 
cancelled` only
  docs\reviews\codex-20260428-1933-clean.md:1423:+- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and Triple Zero invariant
  docs\reviews\codex-20260428-1933-clean.md:1424:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, 
`totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
  docs\reviews\codex-20260428-1933-clean.md:1425:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\reviews\codex-20260428-1933-clean.md:1426:+- `ProjectSystemPatch` — Cloud Functions only — 
`lastMessagePreview`, `lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1933-clean.md:1427:+
> docs\reviews\codex-20260428-1933-clean.md:1428:+`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement 
is **four-layer**:
  docs\reviews\codex-20260428-1933-clean.md:1429:+1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\reviews\codex-20260428-1933-clean.md:1430:+2. `tools/audit_project_patch_imports.sh` CI script
  docs\reviews\codex-20260428-1933-clean.md:2083:+# Export the offending shop's data for forensic analysis.
  docs\reviews\codex-20260428-1933-clean.md:2084:+gcloud firestore export 
gs://yugma-dukaan-{env}-breach-snapshots/$(date +%Y%m%d-%H%M)/ \
> docs\reviews\codex-20260428-1933-clean.md:2085:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\reviews\codex-20260428-1933-clean.md:2086:+  --project yugma-dukaan-{env}
  docs\reviews\codex-20260428-1933-clean.md:2087:+```
  docs\reviews\codex-20260428-1933-clean.md:2797:       }
  docs\reviews\codex-20260428-1933-clean.md:2798: 
> docs\reviews\codex-20260428-1933-clean.md:2799:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1933-clean.md:2800:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1933-clean.md:2801:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1933-clean.md:2802:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1933-clean.md:2803:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1933-clean.md:2804:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1933-clean.md:2805:         .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:2806:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1933-clean.md:2807:-        .get();
  docs\reviews\codex-20260428-1933-clean.md:3669:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1933-clean.md:3670:+    }
> docs\reviews\codex-20260428-1933-clean.md:3671:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1933-clean.md:3672:+      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1933-clean.md:3673:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1933-clean.md:4830:       }
  docs\reviews\codex-20260428-1933-clean.md:4831: 
> docs\reviews\codex-20260428-1933-clean.md:4832:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1933-clean.md:4833:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1933-clean.md:4834:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1933-clean.md:4835:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1933-clean.md:4836:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1933-clean.md:4837:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1933-clean.md:4838:         .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:4839:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1933-clean.md:4840:-        .get();
  docs\reviews\codex-20260428-1933-clean.md:5220:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1933-clean.md:5221:+    }
> docs\reviews\codex-20260428-1933-clean.md:5222:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1933-clean.md:5223:+      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1933-clean.md:5224:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1933-clean.md:5846://   1. Migrate Decision Circle membership document
  docs\reviews\codex-20260428-1933-clean.md:5847://   2. Reassign Project.customerUid from source â†’ dest
> docs\reviews\codex-20260428-1933-clean.md:5848://   3. Update ChatThread.participantUids arrays
  docs\reviews\codex-20260428-1933-clean.md:5849:// Returns: { success: true }
  docs\reviews\codex-20260428-1933-clean.md:5850:// 
=============================================================================
  docs\reviews\codex-20260428-1933-clean.md:6096:      }
  docs\reviews\codex-20260428-1933-clean.md:6097:
> docs\reviews\codex-20260428-1933-clean.md:6098:      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  docs\reviews\codex-20260428-1933-clean.md:6099:      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1933-clean.md:6100:      // whose threadId equals the token's projectId (architecture 
Â§6.1 â€”
> docs\reviews\codex-20260428-1933-clean.md:6101:      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1933-clean.md:6102:      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1933-clean.md:6103:        .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6104:        .where('participantUids', 'array-contains', sourceUid);
  docs\reviews\codex-20260428-1933-clean.md:6105:      if (tokenPayload) {
  docs\reviews\codex-20260428-1933-clean.md:6502:
  docs\reviews\codex-20260428-1933-clean.md:6503:exec
> docs\reviews\codex-20260428-1933-clean.md:6504:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'rg -n "class ChatThread|threadId|chatThreads" packages apps functions _bmad-output/planning-artifacts -S' in 
C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1933-clean.md:6505: succeeded in 314ms:
> 
docs\reviews\codex-20260428-1933-clean.md:6506:_bmad-output/planning-artifacts\session-handoff-phase-2-ready.md:277:- 
Canonical Firestore collections: **camelCase** (`chatThreads`, `featureFlags`, `udhaarLedger`, `customerMemory`, etc.)
  docs\reviews\codex-20260428-1933-clean.md:6507:_bmad-output/planning-artifacts\solution-architecture.md:986:  
threadId: "<projectId>",                   // 1:1 with Project
  docs\reviews\codex-20260428-1933-clean.md:6508:_bmad-output/planning-artifacts\solution-architecture.md:1011:  
threadId: "<projectId>",
  docs\reviews\codex-20260428-1933-clean.md:6514:_bmad-output/planning-artifacts\solution-architecture.md:1462:        
               (get(/databases/$(database)/documents/shops/$(shopId)/chat_threads/$(threadId))
  docs\reviews\codex-20260428-1933-clean.md:6515:_bmad-output/planning-artifacts\solution-architecture.md:1464:        
                request.auth.uid in get(/databases/$(database)/documents/shops/$(shopId)/chat_threads/$(threadId))
> docs\reviews\codex-20260428-1933-clean.md:6516:functions\test\join_decision_circle.test.ts:78:    if (sub === 
'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1933-clean.md:6517:packages\lib_core\test\cross_tenant_integrity_test.dart:82:          
threadId: 't1',
  docs\reviews\codex-20260428-1933-clean.md:6518:functions\src\join_decision_circle.ts:266:      // whose threadId 
equals the token's projectId (architecture §6.1 —
> docs\reviews\codex-20260428-1933-clean.md:6519:functions\src\join_decision_circle.ts:269:        
.collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6520:functions\src\join_decision_circle.ts:273:          'threadId',
  docs\reviews\codex-20260428-1933-clean.md:6521:packages\lib_core\test\components\chat_bubble_test.dart:55:    
threadId: 'project-1',
  docs\reviews\codex-20260428-1933-clean.md:6522:packages\lib_core\test\components\chat_bubble_test.dart:72:    
threadId: 'project-1',
  docs\reviews\codex-20260428-1933-clean.md:6523:packages\lib_core\test\components\chat_bubble_test.dart:87:    
threadId: 'project-1',
> docs\reviews\codex-20260428-1933-clean.md:6524:functions\src\multi_tenant_audit.ts:26:  'chatThreads',
  docs\reviews\codex-20260428-1933-clean.md:6525:packages\lib_core\test\models\message_test.dart:14:        threadId: 
'proj_abc',
  docs\reviews\codex-20260428-1933-clean.md:6526:packages\lib_core\test\models\message_test.dart:39:        threadId: 
'proj_abc',
  docs\reviews\codex-20260428-1933-clean.md:6530:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:52: 
         (handle as FirestoreConversationHandle).threadId,
  docs\reviews\codex-20260428-1933-clean.md:6531:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:54: 
         reason: 'threadId is 1:1 with projectId per SAD §5',
> 
docs\reviews\codex-20260428-1933-clean.md:6532:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:103:  
          .collection('chatThreads')
  
docs\reviews\codex-20260428-1933-clean.md:6533:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:112:  
      expect(doc['threadId'], equals(projectId));
> 
docs\reviews\codex-20260428-1933-clean.md:6534:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:132:  
              .collection('chatThreads')
> 
docs\reviews\codex-20260428-1933-clean.md:6535:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:189:  
          .collection('chatThreads')
> 
docs\reviews\codex-20260428-1933-clean.md:6536:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:234:  
              .collection('chatThreads')
> 
docs\reviews\codex-20260428-1933-clean.md:6537:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:310:  
              .collection('chatThreads')
> 
docs\reviews\codex-20260428-1933-clean.md:6538:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:352:  
          .collection('chatThreads')
  
docs\reviews\codex-20260428-1933-clean.md:6539:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:359:  
        'threadId': projectId,
  
docs\reviews\codex-20260428-1933-clean.md:6540:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:372:  
        'threadId': projectId,
> 
docs\reviews\codex-20260428-1933-clean.md:6541:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:416:  
          .collection('chatThreads')
  
docs\reviews\codex-20260428-1933-clean.md:6542:packages\lib_core\test\adapters\comms_channel_firestore_test.dart:423:  
        'threadId': projectId,
> docs\reviews\codex-20260428-1933-clean.md:6543:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:15:class 
ChatThreadRepo {
> docs\reviews\codex-20260428-1933-clean.md:6544:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:30:      
    .collection('chatThreads');
> docs\reviews\codex-20260428-1933-clean.md:6545:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:32:  
Future<ChatThread?> getById(String threadId) async {
  docs\reviews\codex-20260428-1933-clean.md:6546:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:33:    
final snap = await _collection().doc(threadId).get();
  docs\reviews\codex-20260428-1933-clean.md:6547:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:37:      
'threadId': threadId,
> docs\reviews\codex-20260428-1933-clean.md:6548:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:41:  
Stream<ChatThread?> watchById(String threadId) =>
  docs\reviews\codex-20260428-1933-clean.md:6549:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:42:      
_collection().doc(threadId).snapshots().map((snap) {
  docs\reviews\codex-20260428-1933-clean.md:6550:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:46:      
    'threadId': threadId,
  docs\reviews\codex-20260428-1933-clean.md:6557:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:71:    
String threadId,
  docs\reviews\codex-20260428-1933-clean.md:6558:packages\lib_core\lib\src\repositories\chat_thread_repo.dart:76:    
await _collection().doc(threadId).set(map, SetOptions(merge: true));
> docs\reviews\codex-20260428-1933-clean.md:6559:packages\lib_core\lib\src\models\chat_thread_patch.dart:18:class 
ChatThreadParticipantPatch with _$ChatThreadParticipantPatch {
> docs\reviews\codex-20260428-1933-clean.md:6560:packages\lib_core\lib\src\models\chat_thread_patch.dart:35:class 
ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
> docs\reviews\codex-20260428-1933-clean.md:6561:packages\lib_core\lib\src\models\chat_thread_patch.dart:54:class 
ChatThreadSystemPatch with _$ChatThreadSystemPatch {
> docs\reviews\codex-20260428-1933-clean.md:6562:packages\lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — 
Freezed model for /shops/{shopId}/chatThreads/{threadId}.
> docs\reviews\codex-20260428-1933-clean.md:6563:packages\lib_core\lib\src\models\chat_thread.dart:13:class ChatThread 
with _$ChatThread {
  docs\reviews\codex-20260428-1933-clean.md:6564:packages\lib_core\lib\src\models\chat_thread.dart:15:    required 
String threadId,
> docs\reviews\codex-20260428-1933-clean.md:6565:packages\lib_core\lib\src\models\message.dart:4://   
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1933-clean.md:6566:packages\lib_core\lib\src\models\message.dart:98:    required String 
threadId,
> docs\reviews\codex-20260428-1933-clean.md:6567:packages\lib_core\lib\src\adapters\comms_channel.dart:48:  /// equals 
the `threadId` per SAD §5 ChatThread schema (1:1 mapping).
> docs\reviews\codex-20260428-1933-clean.md:6568:packages\lib_core\lib\src\adapters\comms_channel.dart:63:  /// The 
threadId is 1:1 with the Project per SAD §5 ChatThread schema.
  docs\reviews\codex-20260428-1933-clean.md:6569:packages\lib_core\lib\src\adapters\comms_channel.dart:64:  String get 
threadId => projectId;
> docs\reviews\codex-20260428-1933-clean.md:6570:packages\lib_core\lib\src\adapters\comms_channel.dart:172:  /// 
`shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
> docs\reviews\codex-20260428-1933-clean.md:6571:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:5://  
 /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
> docs\reviews\codex-20260428-1933-clean.md:6572:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  
/// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
> docs\reviews\codex-20260428-1933-clean.md:6573:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:49:  
/// Note: the deployed Firestore rules use `chatThreads` (camelCase) per
> docs\reviews\codex-20260428-1933-clean.md:6574:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:   
     .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6575:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:114:  
    'threadId': projectId,
  docs\reviews\codex-20260428-1933-clean.md:6576:packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:186:  
    'threadId': projectId,
> docs\reviews\codex-20260428-1933-clean.md:6577:apps\customer_app\lib\features\chat\read_tracking_controller.dart:46: 
         .collection('chatThreads')
> 
docs\reviews\codex-20260428-1933-clean.md:6578:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:248:  
              .collection('chatThreads')
> docs\reviews\codex-20260428-1933-clean.md:6579:apps\customer_app\lib\features\chat\chat_controller.dart:110:        
.collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6580:apps\customer_app\lib\features\chat\chat_controller.dart:119:        
'threadId': _projectId,
  docs\reviews\codex-20260428-1933-clean.md:6581:apps\customer_app\lib\features\chat\chat_controller.dart:124:        
'threadId': _projectId,
  docs\reviews\codex-20260428-1933-clean.md:6582:apps\customer_app\lib\features\chat\chat_controller.dart:136:        
threadId: _projectId,
  docs\reviews\codex-20260428-1933-clean.md:6583:apps\customer_app\lib\features\chat\chat_controller.dart:189:      
threadId: _projectId,
> docs\reviews\codex-20260428-1933-clean.md:6584:apps\customer_app\lib\features\chat\chat_controller.dart:209:         
 .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6585:apps\customer_app\lib\features\chat\chat_controller.dart:216:        
'threadId': _projectId,
> docs\reviews\codex-20260428-1933-clean.md:6586:apps\customer_app\lib\features\chat\chat_controller.dart:343:         
   .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6587:apps\customer_app\lib\features\chat\chat_controller.dart:351:         
 'threadId': _projectId,
> docs\reviews\codex-20260428-1933-clean.md:6588:apps\customer_app\lib\features\chat\chat_controller.dart:403:        
.collection('chatThreads')
> docs\reviews\codex-20260428-1933-clean.md:6589:apps\customer_app\lib\features\chat\chat_controller.dart:442:        
.collection('chatThreads')
> docs\reviews\codex-20260428-1933-clean.md:6590:apps\customer_app\lib\features\chat\chat_controller.dart:468:        
.collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6591:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
125:      threadId: _projectId,
> docs\reviews\codex-20260428-1933-clean.md:6592:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
143:          .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6593:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
150:        'threadId': _projectId,
  docs\reviews\codex-20260428-1933-clean.md:6594:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
192:      threadId: _projectId,
> docs\reviews\codex-20260428-1933-clean.md:6595:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
211:          .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6596:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
218:        'threadId': _projectId,
> docs\reviews\codex-20260428-1933-clean.md:6597:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
252:        .collection('chatThreads')
> docs\reviews\codex-20260428-1933-clean.md:6598:apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:
286:        .collection('chatThreads')
> 
docs\reviews\codex-20260428-1933-clean.md:6599:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:106: 
     .collection('chatThreads')
  docs\reviews\codex-20260428-1933-clean.md:6600:
  docs\reviews\codex-20260428-1933-clean.md:6601:exec
  docs\reviews\codex-20260428-1933-clean.md:6880:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1933-clean.md:6881:      // Sub-collections expand in Sprints 2â€“6 as stories ship:
> docs\reviews\codex-20260428-1933-clean.md:6882:      //   projects/, customers/, chatThreads/, customerMemory/, 
decisionCircles/
  docs\reviews\codex-20260428-1933-clean.md:6883:      //
  docs\reviews\codex-20260428-1933-clean.md:6884:      // Phase 1.9 code review cleanup (Agent A finding #1): the 
Phase 1.5
  docs\reviews\codex-20260428-1937-pass.md:548:+        Customer["Customer"]
  docs\reviews\codex-20260428-1937-pass.md:549:+        Project["Project + 5 patch classes"]
> docs\reviews\codex-20260428-1937-pass.md:550:+        ChatThread["ChatThread + Message"]
  docs\reviews\codex-20260428-1937-pass.md:551:+        DC["DecisionCircle"]
  docs\reviews\codex-20260428-1937-pass.md:552:+        Udhaar["UdhaarLedger + 3 patches"]
  docs\reviews\codex-20260428-1937-pass.md:562:+        CR["CustomerRepo"]
  docs\reviews\codex-20260428-1937-pass.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
> docs\reviews\codex-20260428-1937-pass.md:564:+        CTR["ChatThreadRepo"]
  docs\reviews\codex-20260428-1937-pass.md:565:+        UR["UdhaarLedgerRepo"]
  docs\reviews\codex-20260428-1937-pass.md:566:+        ISR["InventorySkuRepo"]
  docs\reviews\codex-20260428-1937-pass.md:727:+  ├── feedback/{feedbackId}                      create-only
  docs\reviews\codex-20260428-1937-pass.md:728:+  ├── projects/{projectId}                       state-machine guarded
> docs\reviews\codex-20260428-1937-pass.md:729:+  ├── chatThreads/{threadId}/messages/{msgId}    immutable except 
readByUids
  docs\reviews\codex-20260428-1937-pass.md:730:+  ├── customers/{customerId}
  docs\reviews\codex-20260428-1937-pass.md:731:+  ├── customer_memory/{uid}                      operator-only 
(private)
  docs\reviews\codex-20260428-1937-pass.md:1424:+The codebase uses **three deliberately-distinct (NOT sealed-union) 
Freezed classes** per partitioned entity:
  docs\reviews\codex-20260428-1937-pass.md:1425:+
> docs\reviews\codex-20260428-1937-pass.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\reviews\codex-20260428-1937-pass.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → 
cancelled` only
  docs\reviews\codex-20260428-1937-pass.md:1428:+- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and Triple Zero invariant
  docs\reviews\codex-20260428-1937-pass.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, 
`totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
  docs\reviews\codex-20260428-1937-pass.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\reviews\codex-20260428-1937-pass.md:1431:+- `ProjectSystemPatch` — Cloud Functions only — `lastMessagePreview`, 
`lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1937-pass.md:1432:+
> docs\reviews\codex-20260428-1937-pass.md:1433:+`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement 
is **four-layer**:
  docs\reviews\codex-20260428-1937-pass.md:1434:+1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\reviews\codex-20260428-1937-pass.md:1435:+2. `tools/audit_project_patch_imports.sh` CI script
  docs\reviews\codex-20260428-1937-pass.md:2088:+# Export the offending shop's data for forensic analysis.
  docs\reviews\codex-20260428-1937-pass.md:2089:+gcloud firestore export 
gs://yugma-dukaan-{env}-breach-snapshots/$(date +%Y%m%d-%H%M)/ \
> docs\reviews\codex-20260428-1937-pass.md:2090:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\reviews\codex-20260428-1937-pass.md:2091:+  --project yugma-dukaan-{env}
  docs\reviews\codex-20260428-1937-pass.md:2092:+```
  docs\reviews\codex-20260428-1937-pass.md:2802:       }
  docs\reviews\codex-20260428-1937-pass.md:2803: 
> docs\reviews\codex-20260428-1937-pass.md:2804:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1937-pass.md:2805:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1937-pass.md:2806:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1937-pass.md:2807:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1937-pass.md:2808:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1937-pass.md:2809:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1937-pass.md:2810:         .collection('chatThreads')
  docs\reviews\codex-20260428-1937-pass.md:2811:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1937-pass.md:2812:-        .get();
  docs\reviews\codex-20260428-1937-pass.md:3685:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1937-pass.md:3686:+    }
> docs\reviews\codex-20260428-1937-pass.md:3687:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1937-pass.md:3688:+      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1937-pass.md:3689:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1937-pass.md:4980:       }
  docs\reviews\codex-20260428-1937-pass.md:4981: 
> docs\reviews\codex-20260428-1937-pass.md:4982:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1937-pass.md:4983:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1937-pass.md:4984:+      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1937-pass.md:4985:+      // whose threadId equals the token's projectId (architecture 
§6.1 —
> docs\reviews\codex-20260428-1937-pass.md:4986:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1937-pass.md:4987:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1937-pass.md:4988:         .collection('chatThreads')
  docs\reviews\codex-20260428-1937-pass.md:4989:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1937-pass.md:4990:-        .get();
  docs\reviews\codex-20260428-1937-pass.md:5576:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1937-pass.md:5577:+    }
> docs\reviews\codex-20260428-1937-pass.md:5578:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1937-pass.md:5579:+      // Support chained .where().where() when a join token is 
present (Codex P1-2).
  docs\reviews\codex-20260428-1937-pass.md:5580:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1937-pass.md:6555://   1. Migrate Decision Circle membership document
  docs\reviews\codex-20260428-1937-pass.md:6556://   2. Reassign Project.customerUid from source â†’ dest
> docs\reviews\codex-20260428-1937-pass.md:6557://   3. Update ChatThread.participantUids arrays
  docs\reviews\codex-20260428-1937-pass.md:6558:// Returns: { success: true }
  docs\reviews\codex-20260428-1937-pass.md:6559:// 
=============================================================================
  docs\reviews\codex-20260428-1937-pass.md:6805:      }
  docs\reviews\codex-20260428-1937-pass.md:6806:
> docs\reviews\codex-20260428-1937-pass.md:6807:      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  docs\reviews\codex-20260428-1937-pass.md:6808:      // Codex P1-2: when a token is present, scope to the single 
thread
  docs\reviews\codex-20260428-1937-pass.md:6809:      // whose threadId equals the token's projectId (architecture 
Â§6.1 â€”
> docs\reviews\codex-20260428-1937-pass.md:6810:      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1937-pass.md:6811:      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1937-pass.md:6812:        .collection('chatThreads')
  docs\reviews\codex-20260428-1937-pass.md:6813:        .where('participantUids', 'array-contains', sourceUid);
  docs\reviews\codex-20260428-1937-pass.md:6814:      if (tokenPayload) {
  docs\reviews\codex-20260428-1937-pass.md:7080:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1937-pass.md:7081:      // Sub-collections expand in Sprints 2â€“6 as stories ship:
> docs\reviews\codex-20260428-1937-pass.md:7082:      //   projects/, customers/, chatThreads/, customerMemory/, 
decisionCircles/
  docs\reviews\codex-20260428-1937-pass.md:7083:      //
  docs\reviews\codex-20260428-1937-pass.md:7084:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 
1.5
  docs\reviews\codex-20260428-1937-pass.md:7320:                           (request.resource.data.state == 
resource.data.state
  docs\reviews\codex-20260428-1937-pass.md:7321:                            && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly([
> docs\reviews\codex-20260428-1937-pass.md:7322:                                 'occasion', 'unreadCountForCustomer',
  docs\reviews\codex-20260428-1937-pass.md:7323:                                 'updatedAt', 'customerDisplayName',
  docs\reviews\codex-20260428-1937-pass.md:7324:                                 'customerPhone', 'customerVpa',
  docs\reviews\codex-20260428-1937-pass.md:7370:
  docs\reviews\codex-20260428-1937-pass.md:7371:      // 
---------------------------------------------------------------------
> docs\reviews\codex-20260428-1937-pass.md:7372:      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD 
Â§5
  docs\reviews\codex-20260428-1937-pass.md:7373:      // 1:1 chat per project (threadId == projectId).
  docs\reviews\codex-20260428-1937-pass.md:7374:      // Metadata doc: participantUids, unread counts, last message 
preview.
  docs\reviews\codex-20260428-1937-pass.md:7375:      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1937-pass.md:7376:
> docs\reviews\codex-20260428-1937-pass.md:7377:      match /chatThreads/{threadId} {
  docs\reviews\codex-20260428-1937-pass.md:7378:        // Read: any signed-in user can read their own thread 
(customerUid match)
  docs\reviews\codex-20260428-1937-pass.md:7379:        // or operators can read all. For single-shop, any signed-in 
read is safe.
  docs\reviews\codex-20260428-1937-pass.md:7392:
  docs\reviews\codex-20260428-1937-pass.md:7393:        // 
-----------------------------------------------------------------
> docs\reviews\codex-20260428-1937-pass.md:7394:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1937-pass.md:7395:        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
  docs\reviews\codex-20260428-1937-pass.md:7396:        // Messages are immutable after create â€” only readByUids can 
update.
  docs\reviews\codex-20260428-1937-pass.md:7949:packages/lib_core\test\adapters\comms_channel_firestore_test.dart:454: 
         projectId: projectId,
  docs\reviews\codex-20260428-1937-pass.md:7950:packages/lib_core\lib\src\adapters\comms_channel.dart:41:    required 
this.projectId,
> docs\reviews\codex-20260428-1937-pass.md:7951:packages/lib_core\lib\src\adapters\comms_channel.dart:48:  /// equals 
the `threadId` per SAD §5 ChatThread schema (1:1 mapping).
  docs\reviews\codex-20260428-1937-pass.md:7952:packages/lib_core\lib\src\adapters\comms_channel.dart:49:  final 
String projectId;
  docs\reviews\codex-20260428-1937-pass.md:7953:packages/lib_core\lib\src\adapters\comms_channel.dart:56:  /// Create 
a Firestore handle. The caller uses [shopId] + [projectId] to
  docs\reviews\codex-20260428-1937-pass.md:7954:packages/lib_core\lib\src\adapters\comms_channel.dart:60:    required 
super.projectId,
> docs\reviews\codex-20260428-1937-pass.md:7955:packages/lib_core\lib\src\adapters\comms_channel.dart:63:  /// The 
threadId is 1:1 with the Project per SAD §5 ChatThread schema.
  docs\reviews\codex-20260428-1937-pass.md:7956:packages/lib_core\lib\src\adapters\comms_channel.dart:64:  String get 
threadId => projectId;
  docs\reviews\codex-20260428-1937-pass.md:7957:packages/lib_core\lib\src\adapters\comms_channel.dart:75:    required 
super.projectId,
  docs\reviews\codex-20260428-1937-pass.md:7958:packages/lib_core\lib\src\adapters\comms_channel.dart:143:///   1. 
Every method takes `shopId` + `projectId` as explicit parameters —
  docs\reviews\codex-20260428-1937-pass.md:7959:packages/lib_core\lib\src\adapters\comms_channel.dart:166:    required 
String projectId,
> docs\reviews\codex-20260428-1937-pass.md:7960:packages/lib_core\lib\src\adapters\comms_channel.dart:172:  /// 
`shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
  docs\reviews\codex-20260428-1937-pass.md:7961:packages/lib_core\lib\src\adapters\comms_channel.dart:186:    required 
String projectId,
  docs\reviews\codex-20260428-1937-pass.md:7962:packages/lib_core\lib\src\adapters\comms_channel.dart:205:    required 
String projectId,
  docs\reviews\codex-20260428-1937-pass.md:8020:packages/lib_core\test\repositories\project_repo_test.dart:311:        
  projectId,
  docs\reviews\codex-20260428-1937-pass.md:8021:packages/lib_core\test\repositories\project_repo_test.dart:325:        
'projectId': ref.id,
> docs\reviews\codex-20260428-1937-pass.md:8022:packages/lib_core\lib\src\adapters\comms_channel_firestore.dart:5://   
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
> docs\reviews\codex-20260428-1937-pass.md:8023:packages/lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  
/// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
  docs\reviews\codex-20260428-1937-pass.md:8024:packages/lib_core\lib\src\adapters\comms_channel_firestore.dart:54:    
String projectId,
  docs\reviews\codex-20260428-1937-pass.md:8025:packages/lib_core\lib\src\adapters\comms_channel_firestore.dart:60:    
    .doc(projectId)
  docs\reviews\codex-20260428-1937-pass.md:8197:packages/lib_core\lib\src\services\upi_intent_builder.dart:34:    
required String projectId,
  docs\reviews\codex-20260428-1937-pass.md:8198:packages/lib_core\lib\src\services\upi_intent_builder.dart:43:        
'tn': 'Order $projectId',
> docs\reviews\codex-20260428-1937-pass.md:8199:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:32:  
Future<ChatThread?> getById(String threadId) async {
  docs\reviews\codex-20260428-1937-pass.md:8200:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:33:    
final snap = await _collection().doc(threadId).get();
  docs\reviews\codex-20260428-1937-pass.md:8201:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:37:      
'threadId': threadId,
> docs\reviews\codex-20260428-1937-pass.md:8202:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:41:  
Stream<ChatThread?> watchById(String threadId) =>
  docs\reviews\codex-20260428-1937-pass.md:8203:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:42:      
_collection().doc(threadId).snapshots().map((snap) {
  docs\reviews\codex-20260428-1937-pass.md:8204:packages/lib_core\lib\src\repositories\chat_thread_repo.dart:46:       
   'threadId': threadId,
  docs\reviews\codex-20260428-1937-pass.md:8215:packages/lib_core\lib\src\models\project.dart:2:// Project — Freezed 
model for /shops/{shopId}/projects/{projectId}.
  docs\reviews\codex-20260428-1937-pass.md:8216:packages/lib_core\lib\src\models\project.dart:64:    required String 
projectId,
> docs\reviews\codex-20260428-1937-pass.md:8217:packages/lib_core\lib\src\models\message.dart:4://   
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1937-pass.md:8218:packages/lib_core\lib\src\models\message.dart:98:    required String 
threadId,
  docs\reviews\codex-20260428-1937-pass.md:8219:packages/lib_core\lib\src\models\message.dart:99:    required String 
projectId,
> docs\reviews\codex-20260428-1937-pass.md:8220:packages/lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — 
Freezed model for /shops/{shopId}/chatThreads/{threadId}.
  docs\reviews\codex-20260428-1937-pass.md:8221:packages/lib_core\lib\src\models\chat_thread.dart:15:    required 
String threadId,
  docs\reviews\codex-20260428-1937-pass.md:8222:packages/lib_core\lib\src\models\chat_thread.dart:17:    required 
String projectId,
  docs\reviews\codex-20260428-1937-pass.md:9263:  /// to [destUid]. For Sprint 2 this is a no-op stub implementation; 
for
  docs\reviews\codex-20260428-1937-pass.md:9264:  /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` 
which
> docs\reviews\codex-20260428-1937-pass.md:9265:  /// atomically rewrites Decision Circle memberships, ChatThread
  docs\reviews\codex-20260428-1937-pass.md:9266:  /// participants, and Project drafts.
  docs\reviews\codex-20260428-1937-pass.md:9267:  ///
  docs\reviews\codex-20260428-1937-pass.md:9297:/// C-6: Real HTTPS Callable implementation that calls the 
`joinDecisionCircle`
  docs\reviews\codex-20260428-1937-pass.md:9298:/// Cloud Function (SAD Â§7 Fn 6) to atomically migrate Decision Circle
> docs\reviews\codex-20260428-1937-pass.md:9299:/// memberships, ChatThread participants, and Project drafts from 
sourceUid
  docs\reviews\codex-20260428-1937-pass.md:9300:/// to destUid.
  docs\reviews\codex-20260428-1937-pass.md:9301:class HttpsCallableStateMigrationCaller implements 
StateMigrationCaller {
  docs\reviews\codex-20260428-1942-p3.md:548:+        Customer["Customer"]
  docs\reviews\codex-20260428-1942-p3.md:549:+        Project["Project + 5 patch classes"]
> docs\reviews\codex-20260428-1942-p3.md:550:+        ChatThread["ChatThread + Message"]
  docs\reviews\codex-20260428-1942-p3.md:551:+        DC["DecisionCircle"]
  docs\reviews\codex-20260428-1942-p3.md:552:+        Udhaar["UdhaarLedger + 3 patches"]
  docs\reviews\codex-20260428-1942-p3.md:562:+        CR["CustomerRepo"]
  docs\reviews\codex-20260428-1942-p3.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
> docs\reviews\codex-20260428-1942-p3.md:564:+        CTR["ChatThreadRepo"]
  docs\reviews\codex-20260428-1942-p3.md:565:+        UR["UdhaarLedgerRepo"]
  docs\reviews\codex-20260428-1942-p3.md:566:+        ISR["InventorySkuRepo"]
  docs\reviews\codex-20260428-1942-p3.md:727:+  ├── feedback/{feedbackId}                      create-only
  docs\reviews\codex-20260428-1942-p3.md:728:+  ├── projects/{projectId}                       state-machine guarded
> docs\reviews\codex-20260428-1942-p3.md:729:+  ├── chatThreads/{threadId}/messages/{msgId}    immutable except 
readByUids
  docs\reviews\codex-20260428-1942-p3.md:730:+  ├── customers/{customerId}
  docs\reviews\codex-20260428-1942-p3.md:731:+  ├── customer_memory/{uid}                      operator-only (private)
  docs\reviews\codex-20260428-1942-p3.md:1424:+The codebase uses **three deliberately-distinct (NOT sealed-union) 
Freezed classes** per partitioned entity:
  docs\reviews\codex-20260428-1942-p3.md:1425:+
> docs\reviews\codex-20260428-1942-p3.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\reviews\codex-20260428-1942-p3.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → 
cancelled` only
  docs\reviews\codex-20260428-1942-p3.md:1428:+- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and Triple Zero invariant
  docs\reviews\codex-20260428-1942-p3.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, 
`totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
  docs\reviews\codex-20260428-1942-p3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\reviews\codex-20260428-1942-p3.md:1431:+- `ProjectSystemPatch` — Cloud Functions only — `lastMessagePreview`, 
`lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1942-p3.md:1432:+
> docs\reviews\codex-20260428-1942-p3.md:1433:+`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement is 
**four-layer**:
  docs\reviews\codex-20260428-1942-p3.md:1434:+1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\reviews\codex-20260428-1942-p3.md:1435:+2. `tools/audit_project_patch_imports.sh` CI script
  docs\reviews\codex-20260428-1942-p3.md:2088:+# Export the offending shop's data for forensic analysis.
  docs\reviews\codex-20260428-1942-p3.md:2089:+gcloud firestore export gs://yugma-dukaan-{env}-breach-snapshots/$(date 
+%Y%m%d-%H%M)/ \
> docs\reviews\codex-20260428-1942-p3.md:2090:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\reviews\codex-20260428-1942-p3.md:2091:+  --project yugma-dukaan-{env}
  docs\reviews\codex-20260428-1942-p3.md:2092:+```
  docs\reviews\codex-20260428-1942-p3.md:2802:       }
  docs\reviews\codex-20260428-1942-p3.md:2803: 
> docs\reviews\codex-20260428-1942-p3.md:2804:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1942-p3.md:2805:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1942-p3.md:2806:+      // Codex P1-2: when a token is present, scope to the single thread
  docs\reviews\codex-20260428-1942-p3.md:2807:+      // whose threadId equals the token's projectId (architecture §6.1 
—
> docs\reviews\codex-20260428-1942-p3.md:2808:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1942-p3.md:2809:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1942-p3.md:2810:         .collection('chatThreads')
  docs\reviews\codex-20260428-1942-p3.md:2811:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1942-p3.md:2812:-        .get();
  docs\reviews\codex-20260428-1942-p3.md:3691:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1942-p3.md:3692:+    }
> docs\reviews\codex-20260428-1942-p3.md:3693:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1942-p3.md:3694:+      // Support chained .where().where() when a join token is present 
(Codex P1-2).
  docs\reviews\codex-20260428-1942-p3.md:3695:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1942-p3.md:4606:       }
  docs\reviews\codex-20260428-1942-p3.md:4607: 
> docs\reviews\codex-20260428-1942-p3.md:4608:       // ── 3. Update ChatThread.participantUids ──
  docs\reviews\codex-20260428-1942-p3.md:4609:-      const threadsSnap = await shopRef
  docs\reviews\codex-20260428-1942-p3.md:4610:+      // Codex P1-2: when a token is present, scope to the single thread
  docs\reviews\codex-20260428-1942-p3.md:4611:+      // whose threadId equals the token's projectId (architecture §6.1 
—
> docs\reviews\codex-20260428-1942-p3.md:4612:+      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1942-p3.md:4613:+      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1942-p3.md:4614:         .collection('chatThreads')
  docs\reviews\codex-20260428-1942-p3.md:4615:-        .where('participantUids', 'array-contains', sourceUid)
  docs\reviews\codex-20260428-1942-p3.md:4616:-        .get();
  docs\reviews\codex-20260428-1942-p3.md:5202:+      return { doc: (_uid: string) => ({ _memberRef: true }) };
  docs\reviews\codex-20260428-1942-p3.md:5203:+    }
> docs\reviews\codex-20260428-1942-p3.md:5204:+    if (sub === 'projects' || sub === 'chatThreads') {
  docs\reviews\codex-20260428-1942-p3.md:5205:+      // Support chained .where().where() when a join token is present 
(Codex P1-2).
  docs\reviews\codex-20260428-1942-p3.md:5206:+      const emptySnap = { empty: true, docs: [], size: 0 };
  docs\reviews\codex-20260428-1942-p3.md:6057://   1. Migrate Decision Circle membership document
  docs\reviews\codex-20260428-1942-p3.md:6058://   2. Reassign Project.customerUid from source â†’ dest
> docs\reviews\codex-20260428-1942-p3.md:6059://   3. Update ChatThread.participantUids arrays
  docs\reviews\codex-20260428-1942-p3.md:6060:// Returns: { success: true }
  docs\reviews\codex-20260428-1942-p3.md:6061:// 
=============================================================================
  docs\reviews\codex-20260428-1942-p3.md:6307:      }
  docs\reviews\codex-20260428-1942-p3.md:6308:
> docs\reviews\codex-20260428-1942-p3.md:6309:      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  docs\reviews\codex-20260428-1942-p3.md:6310:      // Codex P1-2: when a token is present, scope to the single thread
  docs\reviews\codex-20260428-1942-p3.md:6311:      // whose threadId equals the token's projectId (architecture Â§6.1 
â€”
> docs\reviews\codex-20260428-1942-p3.md:6312:      // chatThread doc ID == project doc ID).
  docs\reviews\codex-20260428-1942-p3.md:6313:      let threadsQuery: admin.firestore.Query = shopRef
> docs\reviews\codex-20260428-1942-p3.md:6314:        .collection('chatThreads')
  docs\reviews\codex-20260428-1942-p3.md:6315:        .where('participantUids', 'array-contains', sourceUid);
  docs\reviews\codex-20260428-1942-p3.md:6316:      if (tokenPayload) {
  docs\reviews\codex-20260428-1942-p3.md:6668:  /// to [destUid]. For Sprint 2 this is a no-op stub implementation; for
  docs\reviews\codex-20260428-1942-p3.md:6669:  /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` 
which
> docs\reviews\codex-20260428-1942-p3.md:6670:  /// atomically rewrites Decision Circle memberships, ChatThread
  docs\reviews\codex-20260428-1942-p3.md:6671:  /// participants, and Project drafts.
  docs\reviews\codex-20260428-1942-p3.md:6672:  ///
  docs\reviews\codex-20260428-1942-p3.md:6702:/// C-6: Real HTTPS Callable implementation that calls the 
`joinDecisionCircle`
  docs\reviews\codex-20260428-1942-p3.md:6703:/// Cloud Function (SAD Â§7 Fn 6) to atomically migrate Decision Circle
> docs\reviews\codex-20260428-1942-p3.md:6704:/// memberships, ChatThread participants, and Project drafts from 
sourceUid
  docs\reviews\codex-20260428-1942-p3.md:6705:/// to destUid.
  docs\reviews\codex-20260428-1942-p3.md:6706:class HttpsCallableStateMigrationCaller implements StateMigrationCaller {
  docs\reviews\codex-20260428-1942-p3.md:7103:packages/lib_core/lib/src/models/project.dart-46-///
  docs\reviews\codex-20260428-1942-p3.md:7104:packages/lib_core/lib/src/models/project.dart-47-/// Field partition 
(SAD §9 v1.0.4):
> docs\reviews\codex-20260428-1942-p3.md:7105:packages/lib_core/lib/src/models/project.dart-48-///   Customer-owned: 
`occasion`, `unreadCountForCustomer`
  docs\reviews\codex-20260428-1942-p3.md:7106:packages/lib_core/lib/src/models/project.dart:49:///   Operator-owned: 
`state`, `totalAmount`, `amountReceivedByShop`,
  docs\reviews\codex-20260428-1942-p3.md:7107:packages/lib_core/lib/src/models/project.dart-50-///                   
`lineItems`, `committedAt`, `paidAt`, `deliveredAt`,
  docs\reviews\codex-20260428-1942-p3.md:7108:packages/lib_core/lib/src/models/project.dart-51-///                   
`closedAt`, `customerDisplayName`, `customerPhone`,
  docs\reviews\codex-20260428-1942-p3.md:7109:packages/lib_core/lib/src/models/project.dart-52-///                   
`customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
> docs\reviews\codex-20260428-1942-p3.md:7110:packages/lib_core/lib/src/models/project.dart-53-///                   
`unreadCountForShopkeeper`
  docs\reviews\codex-20260428-1942-p3.md:7111:--
  docs\reviews\codex-20260428-1942-p3.md:7112:packages/lib_core/lib/src/models/project.dart-88-
  docs\reviews\codex-20260428-1942-p3.md:7182:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'rg -n "operators" apps packages functions tools firestore.rules' in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1942-p3.md:7183:exec
> docs\reviews\codex-20260428-1942-p3.md:7184:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command 'rg -n "decisionCircle|chatThreads|projects|udhaarLedger|feedback|themeTokens|featureFlags" firestore.rules' 
in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1942-p3.md:7185: succeeded in 159ms:
  docs\reviews\codex-20260428-1942-p3.md:7186:150:      // /shops/{shopId}/themeTokens/{docId} — multi-tenant theming 
(SAD §8)
  docs\reviews\codex-20260428-1942-p3.md:7188:169:      // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
  docs\reviews\codex-20260428-1942-p3.md:7189:172:      match /featureFlags/{flagId} {
> docs\reviews\codex-20260428-1942-p3.md:7190:179:      //   projects/, customers/, chatThreads/, customerMemory/, 
decisionCircles/
  docs\reviews\codex-20260428-1942-p3.md:7191:284:      // Sprint 1 stub for udhaarLedger — present so the 
cross-tenant test
  docs\reviews\codex-20260428-1942-p3.md:7192:287:      match /udhaarLedger/{ledgerId} {
  docs\reviews\codex-20260428-1942-p3.md:7201:461:        // Customers can delete their own DRAFT projects (removing 
last item).
  docs\reviews\codex-20260428-1942-p3.md:7202:462:        // Non-draft projects are never deleted (audit trail 
requirement).
> docs\reviews\codex-20260428-1942-p3.md:7203:469:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD 
§5
> docs\reviews\codex-20260428-1942-p3.md:7204:474:      match /chatThreads/{threadId} {
> docs\reviews\codex-20260428-1942-p3.md:7205:491:        // 
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1942-p3.md:7206:
  docs\reviews\codex-20260428-1942-p3.md:7207: succeeded in 164ms:
  docs\reviews\codex-20260428-1942-p3.md:7251:
  docs\reviews\codex-20260428-1942-p3.md:7252:exec
> docs\reviews\codex-20260428-1942-p3.md:7253:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "rg -n \"class ChatThread|threadId|projectId:\" packages/lib_core/lib/src/models apps packages/lib_core/test 
tools/src/seed_flagship.ts functions/src -g '"'!**/*.g.dart'"'" in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1942-p3.md:7254:exec
  docs\reviews\codex-20260428-1942-p3.md:7255:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" 
-Command "rg -n \"projectId\" tools/src/seed_flagship.ts tools/src/seed_synthetic_shop_0.ts 
packages/lib_core/lib/src/models/project.dart packages/lib_core/lib/src/models/chat_thread.dart apps --glob 
'"'!**/*.g.dart'"'" in C:\Alok\Business Projects\Almira-Project
  docs\reviews\codex-20260428-1942-p3.md:7509:packages/lib_core/test\cross_tenant_integrity_test.dart:84:          
projectId: 'p1',
  docs\reviews\codex-20260428-1942-p3.md:7510:packages/lib_core/test\cross_tenant_integrity_test.dart:354:      
projectId: 'p1',
> docs\reviews\codex-20260428-1942-p3.md:7511:packages/lib_core/lib/src/models\chat_thread_patch.dart:18:class 
ChatThreadParticipantPatch with _$ChatThreadParticipantPatch {
> docs\reviews\codex-20260428-1942-p3.md:7512:packages/lib_core/lib/src/models\chat_thread_patch.dart:35:class 
ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
> docs\reviews\codex-20260428-1942-p3.md:7513:packages/lib_core/lib/src/models\chat_thread_patch.dart:54:class 
ChatThreadSystemPatch with _$ChatThreadSystemPatch {
> docs\reviews\codex-20260428-1942-p3.md:7514:packages/lib_core/lib/src/models\chat_thread.dart:2:// ChatThread — 
Freezed model for /shops/{shopId}/chatThreads/{threadId}.
> docs\reviews\codex-20260428-1942-p3.md:7515:packages/lib_core/lib/src/models\chat_thread.dart:13:class ChatThread 
with _$ChatThread {
  docs\reviews\codex-20260428-1942-p3.md:7516:packages/lib_core/lib/src/models\chat_thread.dart:15:    required String 
threadId,
  docs\reviews\codex-20260428-1942-p3.md:7517:packages/lib_core/test\invoice\invoice_template_test.dart:47:      
projectId: 'ULID01ABCDEFGH',
  docs\reviews\codex-20260428-1942-p3.md:7543:apps\shopkeeper_app\lib\routes\router.dart:109:              return 
ProjectDetailScreen(projectId: projectId);
  docs\reviews\codex-20260428-1942-p3.md:7544:apps\shopkeeper_app\lib\routes\router.dart:120:                  return 
ShopkeeperChatScreen(projectId: projectId);
> docs\reviews\codex-20260428-1942-p3.md:7545:packages/lib_core/lib/src/models\message.dart:4://   
/shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  docs\reviews\codex-20260428-1942-p3.md:7546:packages/lib_core/lib/src/models\message.dart:98:    required String 
threadId,
  docs\reviews\codex-20260428-1942-p3.md:7547:functions/src\lib\hmac_join_token.ts:15://     projectId: string,
  docs\reviews\codex-20260428-1942-p3.md:7657:firestore.rules-177-      // 
---------------------------------------------------------------------
  docs\reviews\codex-20260428-1942-p3.md:7658:firestore.rules-178-      // Sub-collections expand in Sprints 2–6 as 
stories ship:
> docs\reviews\codex-20260428-1942-p3.md:7659:firestore.rules:179:      //   projects/, customers/, chatThreads/, 
customerMemory/, decisionCircles/
  docs\reviews\codex-20260428-1942-p3.md:7660:firestore.rules-180-      //
  docs\reviews\codex-20260428-1942-p3.md:7661:firestore.rules-181-      // Phase 1.9 code review cleanup (Agent A 
finding #1): the Phase 1.5
  docs\reviews\codex-20260428-1942-p3.md:7662:firestore.rules-182-      // shared models repos target these four 
sub-collections:
  docs\reviews\codex-20260428-1942-p3.md:7663:--
> docs\reviews\codex-20260428-1942-p3.md:7664:docs/architecture-source-of-truth.md-454-  ├── 
chatThreads/{threadId}/messages/{msgId}    immutable except readByUids
  docs\reviews\codex-20260428-1942-p3.md:7665:docs/architecture-source-of-truth.md-455-  ├── customers/{customerId}
  docs\reviews\codex-20260428-1942-p3.md:7666:docs/architecture-source-of-truth.md-456-  ├── customer_memory/{uid}     
                 operator-only (private)
  docs\reviews\codex-20260428-1942-p3.md:7727:packages/lib_core/lib/src/models\project_patch.dart-222-    String? 
paymentMethod,
  docs\reviews\codex-20260428-1942-p3.md:7728:packages/lib_core/lib/src/models\project_patch.dart-223-    String? 
udhaarLedgerId,
> docs\reviews\codex-20260428-1942-p3.md:7729:packages/lib_core/lib/src/models\project_patch.dart-224-    int? 
unreadCountForShopkeeper,
  docs\reviews\codex-20260428-1942-p3.md:7730:--
  docs\reviews\codex-20260428-1942-p3.md:7731:packages/lib_core/lib/src/models\project_patch.dart-245-    }
  docs\reviews\codex-20260428-1942-p3.md:7735:packages/lib_core/lib/src/models\project_patch.dart-249-    if 
(paymentMethod != null) out['paymentMethod'] = paymentMethod;
  docs\reviews\codex-20260428-1942-p3.md:7736:packages/lib_core/lib/src/models\project_patch.dart-250-    if 
(udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
> docs\reviews\codex-20260428-1942-p3.md:7737:packages/lib_core/lib/src/models\project_patch.dart-251-    if 
(unreadCountForShopkeeper != null) {
  docs\reviews\codex-20260428-1942-p3.md:7738:--
  docs\reviews\codex-20260428-1942-p3.md:7739:packages/lib_core/lib/src/models\project.dart-49-///   Operator-owned: 
`state`, `totalAmount`, `amountReceivedByShop`,
  docs\reviews\codex-20260428-1942-p3.md:7741:packages/lib_core/lib/src/models\project.dart-51-///                   
`closedAt`, `customerDisplayName`, `customerPhone`,
  docs\reviews\codex-20260428-1942-p3.md:7742:packages/lib_core/lib/src/models\project.dart:52:///                   
`customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
> docs\reviews\codex-20260428-1942-p3.md:7743:packages/lib_core/lib/src/models\project.dart-53-///                   
`unreadCountForShopkeeper`
> docs\reviews\codex-20260428-1942-p3.md:7744:packages/lib_core/lib/src/models\project.dart-54-///   System-owned:   
`lastMessagePreview`, `lastMessageAt`, `updatedAt`
  docs\reviews\codex-20260428-1942-p3.md:7745:packages/lib_core/lib/src/models\project.dart-55-///                   
(Cloud Function writes only)
  docs\reviews\codex-20260428-1942-p3.md:7746:--
  docs\reviews\codex-20260428-1942-p3.md:8364:
  docs\reviews\codex-20260428-1942-p3.md:8365:- [P2] Add the composite index needed for token-scoped chat merges — 
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:270-274
> docs\reviews\codex-20260428-1942-p3.md:8366:  When `joinToken` is present, this function now queries `chatThreads` 
with both `participantUids array-contains sourceUid` and `threadId == tokenPayload.projectId`. Firestore requires a 
composite index for that combination, but this patch does not add one to `firestore.indexes.json`, so the token-based 
join path will fail at runtime with `FAILED_PRECONDITION: The query requires an index` as soon as a real share-link 
merge hits this branch.
  docs\reviews\codex-20260428-1942-p3.md:8367:The patch introduces a backwards-incompatible wire-format change for 
stored customer-memory data and a new Firestore compound query without the required index. Either issue can break real 
runtime flows once the affected code paths are exercised.
  docs\reviews\codex-20260428-1942-p3.md:8368:



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/architecture-source-of-truth.md -Pattern "lastMessageAt|lastMessagePreview|unreadCountFor|new-message|Cloud Function|ChatThread" -Context 3,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 513ms:

  docs\architecture-source-of-truth.md:42:
  docs\architecture-source-of-truth.md:43:## 1. Executive summary
  docs\architecture-source-of-truth.md:44:
> docs\architecture-source-of-truth.md:45:**Yugma Dukaan** is a Hindi-first, multi-tenant, single-category 
(almirah/wedding-furniture) e-commerce platform targeting Tier-2/3 North India. The flagship tenant is **Sunil Trading 
Company** in Ayodhya. The product comprises **two Flutter apps** (customer + shopkeeper), an **Astro static marketing 
site**, a **shared Dart core package**, and a **TypeScript Cloud Functions backend** running on a single Firebase 
project per environment (Spark→Blaze with $1 hard cap).
  docs\architecture-source-of-truth.md:46:
  docs\architecture-source-of-truth.md:47:The architecture is built on **Five Truths** (multi-tenant by `shopId`, 
layered swappable auth, offline-first ≤30-read sessions, Decision Circle as a feature flag not a schema, udhaar khaata 
as an accounting mirror with a forbidden-vocabulary list) and **Three Adapters** (`AuthProvider`, `CommsChannel`, 
`MediaStore`) that allow every billable or risk-bearing dependency to be swapped at runtime via a real-time-listened 
Firestore feature flag.
  docs\architecture-source-of-truth.md:48:
  docs\architecture-source-of-truth.md:49:Two product invariants are load-bearing:
  docs\architecture-source-of-truth.md:161:|---|---|---|---|
  docs\architecture-source-of-truth.md:162:| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → 
cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
  docs\architecture-source-of-truth.md:163:| Firestore reads/writes | 50k reads / 20k writes / 1GB free per day | 
Quota exhausted | Read budget ≤30/session; kill-switch CF flips `firestoreWritesBlocked` |
> docs\architecture-source-of-truth.md:164:| Cloud Functions invocations | 2M free per month | First to break is 
`triggerMarketingRebuild` | Debounce + `mediaCostMonitor` |
  docs\architecture-source-of-truth.md:165:| Cloudinary | 25 credits/mo free | Breaks at shop #5–7 (FIRST ceiling) | 
`mediaCostMonitor` flips `media_store_strategy → r2` |
  docs\architecture-source-of-truth.md:166:| Firebase Storage | 5GB free | Breaks at shop #25 | Same flag + R2 stub |
  docs\architecture-source-of-truth.md:167:| Google Sign-In | Free | n/a | n/a |
  docs\architecture-source-of-truth.md:168:| WhatsApp wa.me | Free | Policy change | `CommsChannel` adapter swaps to 
`firestore` |
  docs\architecture-source-of-truth.md:191:        FS[("Firestore<br/>multi-tenant by shopId")]
  docs\architecture-source-of-truth.md:192:        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
  docs\architecture-source-of-truth.md:193:        ST[("Firebase Storage<br/>voice notes + branding")]
> docs\architecture-source-of-truth.md:194:        FNX["Cloud Functions Gen 2<br/>9 functions, asia-south1<br/>Node 
22"]
  docs\architecture-source-of-truth.md:195:        RC["Remote Config<br/>(slow flags)"]
  docs\architecture-source-of-truth.md:196:        AC["App Check<br/>Play Integrity / DeviceCheck"]
  docs\architecture-source-of-truth.md:197:        FCM["FCM"]
  docs\architecture-source-of-truth.md:198:        Crashlytics["Crashlytics"]
  docs\architecture-source-of-truth.md:239:- `shopkeeper_app` — Sunil-bhaiya / beta / munshi: inventory, golden-hour 
capture, curation, chat reply, orders triage, udhaar entry, settings/branding, NPS/burnout, deactivation.
  docs\architecture-source-of-truth.md:240:- `lib_core` — every model, repo, adapter, theme token, locale string, 
observability bootstrap, feature-flag plumbing, PDF invoice template, UPI intent builder. **Apps depend on lib_core; 
lib_core depends on nothing app-specific.**
  docs\architecture-source-of-truth.md:241:- `marketing_site` — Astro static landing per shop, build-time content 
fetch via firebase-admin, voice greeting playback, deployed to Firebase Hosting target `marketing`.
> docs\architecture-source-of-truth.md:242:- `Cloud Functions` — 9 Gen-2 TS functions in `asia-south1`: kill-switch, 
marketing rebuild, udhaar reminder, deactivation sweep, phone-auth quota monitor, multi-tenant audit, DC join, media 
cost monitor, wa.me link generator.
  docs\architecture-source-of-truth.md:243:- `GitHub Actions` — 4 CI pipelines + 2 deploy pipelines (see §10).
  docs\architecture-source-of-truth.md:244:- `Codemagic` — mobile APK release pipeline; **not in this repo** (per SAD 
§1).
  docs\architecture-source-of-truth.md:245:
  docs\architecture-source-of-truth.md:246:---
  docs\architecture-source-of-truth.md:272:        Shop["Shop"]
  docs\architecture-source-of-truth.md:273:        Customer["Customer"]
  docs\architecture-source-of-truth.md:274:        Project["Project + 5 patch classes"]
> docs\architecture-source-of-truth.md:275:        ChatThread["ChatThread + Message"]
  docs\architecture-source-of-truth.md:276:        DC["DecisionCircle"]
  docs\architecture-source-of-truth.md:277:        Udhaar["UdhaarLedger + 3 patches"]
  docs\architecture-source-of-truth.md:278:        InvSku["InventorySku"]
  docs\architecture-source-of-truth.md:279:        Curated["CuratedShortlist"]
  docs\architecture-source-of-truth.md:286:        SR["ShopRepo"]
  docs\architecture-source-of-truth.md:287:        CR["CustomerRepo"]
  docs\architecture-source-of-truth.md:288:        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
> docs\architecture-source-of-truth.md:289:        CTR["ChatThreadRepo"]
  docs\architecture-source-of-truth.md:290:        UR["UdhaarLedgerRepo"]
  docs\architecture-source-of-truth.md:291:        ISR["InventorySkuRepo"]
  docs\architecture-source-of-truth.md:292:        CSR["CuratedShortlistRepo"]
  docs\architecture-source-of-truth.md:293:        VNR["VoiceNoteRepo"]
  docs\architecture-source-of-truth.md:416:
  docs\architecture-source-of-truth.md:417:Astro 4.x static. Two pages: `index.astro` (full landing — hero / trust / 
catalog by occasion / about / CTA / footer; voice greeting playback live) and `visit.astro` (M5.4 contact + map). One 
layout (`BaseLayout.astro`) with all design tokens inlined. Build-time content fetch via 
`src/lib/fetch_shop_content.ts` (firebase-admin SDK, dynamically imported so it doesn't enter the static bundle). 
Hosted at `sunil-trading-company.yugmalabs.ai` via Firebase Hosting target `marketing`.
  docs\architecture-source-of-truth.md:418:
> docs\architecture-source-of-truth.md:419:### 5.5 `functions/` — Cloud Functions Gen 2
  docs\architecture-source-of-truth.md:420:
  docs\architecture-source-of-truth.md:421:9 functions, all `asia-south1`, all `256MiB`, all Node 22. See §7.1 
inventory.
  docs\architecture-source-of-truth.md:422:
  docs\architecture-source-of-truth.md:423:---
  docs\architecture-source-of-truth.md:451:  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
  docs\architecture-source-of-truth.md:452:  ├── feedback/{feedbackId}                      create-only
  docs\architecture-source-of-truth.md:453:  ├── projects/{projectId}                       state-machine guarded
> docs\architecture-source-of-truth.md:454:  ├── chatThreads/{threadId}/messages/{msgId}    immutable except readByUids
  docs\architecture-source-of-truth.md:455:  ├── customers/{customerId}
  docs\architecture-source-of-truth.md:456:  ├── customer_memory/{uid}                      operator-only (private)
  docs\architecture-source-of-truth.md:457:  ├── decision_circles/{dcId}                    ← drift: function writes 
`decisionCircle/{uid}`
  docs\architecture-source-of-truth.md:458:  ├── golden_hour_photos/{photoId}
  docs\architecture-source-of-truth.md:689:
  docs\architecture-source-of-truth.md:690:## 7. API surface
  docs\architecture-source-of-truth.md:691:
> docs\architecture-source-of-truth.md:692:### 7.1 Cloud Functions inventory (9 — code, not 8 as SAD §7 claims)
  docs\architecture-source-of-truth.md:693:
  docs\architecture-source-of-truth.md:694:All functions: gen 2, region `asia-south1`, runtime `nodejs22`, memory 
`256MiB`, retryCount `0`. Predeploy `npm run lint && npm run build`.
  docs\architecture-source-of-truth.md:695:
  docs\architecture-source-of-truth.md:696:| # | Function | File | Trigger | Schedule | Secrets | Auth gate |
  docs\architecture-source-of-truth.md:1021:| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; 
**silent sign-in forever** after one OTP per install |
  docs\architecture-source-of-truth.md:1022:| 2 — Google | Google Sign-In | Shopkeeper ops | Google session |
  docs\architecture-source-of-truth.md:1023:
> docs\architecture-source-of-truth.md:1024:**Custom claims** issued by the `signupNewOperator` Cloud Function — 
**which does not exist yet**. Operators are seeded manually via Firebase Auth console; this is a v1 ops gap (§15.2.L).
  docs\architecture-source-of-truth.md:1025:
> docs\architecture-source-of-truth.md:1026:**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` 
orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft 
Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the 
framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
  docs\architecture-source-of-truth.md:1027:
  docs\architecture-source-of-truth.md:1028:**Crashlytics user identifier** is the UID, never the phone (DPDP 
minimization at `session_bootstrap.dart:135`).
  docs\architecture-source-of-truth.md:1029:
  docs\architecture-source-of-truth.md:1030:### 9.2 Multi-tenancy isolation — the crown jewel
  docs\architecture-source-of-truth.md:1037:
  docs\architecture-source-of-truth.md:1038:**Synthetic shop_0 seeder (`tools/src/seed_synthetic_shop_0.ts`) is NOT 
invoked in CI** — the TS test uses inline `beforeEach` seeding instead. Two seed paths exist; refactor deferred (drift 
§15.3.A).
  docs\architecture-source-of-truth.md:1039:
> docs\architecture-source-of-truth.md:1040:**`multiTenantAudit` Cloud Function** runs weekly Sunday 03:00 IST and 
flags `shopId_mismatch | shop_0_missing | shop_0_mutated` to `system/audit_results/{date}/summary`. **No paging — just 
dashboard signal.**
  docs\architecture-source-of-truth.md:1041:
  docs\architecture-source-of-truth.md:1042:### 9.3 Feature flags (Remote Config + Firestore real-time)
  docs\architecture-source-of-truth.md:1043:
  docs\architecture-source-of-truth.md:1044:Per ADR-007 v1.0.4, flags are split across two stores:
  docs\architecture-source-of-truth.md:1074:11. `read_budget_warning`
  docs\architecture-source-of-truth.md:1075:12. `read_budget_exceeded`
  docs\architecture-source-of-truth.md:1076:
> docs\architecture-source-of-truth.md:1077:**Cloud Functions logging**: `firebase-functions/v2 
logger.{info,warn,error}` with structured field bags (e.g., `{shopId, ledgerId, error}`). No traceId / requestId 
correlator field convention yet (drift §15.3.B).
  docs\architecture-source-of-truth.md:1078:
  docs\architecture-source-of-truth.md:1079:### 9.5 i18n / localization
  docs\architecture-source-of-truth.md:1080:
  docs\architecture-source-of-truth.md:1081:**Hindi is source-of-truth** (ADR-008). `strings_hi.dart` is canonical; 
`strings_en.dart` is a derived translation. There is no `intl` ARB file system — by deliberate choice (header in 
`strings_base.dart` says "no ICU MessageFormat, no intl_utils code generation"). Strings are pure Dart const classes 
for compile-time safety + Devanagari readability in source.
  docs\architecture-source-of-truth.md:1082:
  docs\architecture-source-of-truth.md:1083:`LocaleResolver.resolve({remoteConfig, userOverride})` precedence: 
`userOverride > remoteConfig.default_locale > 'hi'`. User toggle persists in `shared_preferences`. Unknown locale → 
fallback to `hi` with Crashlytics warning.
  docs\architecture-source-of-truth.md:1084:
> docs\architecture-source-of-truth.md:1085:**Cloud Function copy is currently Romanized Hindi only** (e.g., 
`send_udhaar_reminder.ts:139` says `"... se aapka udhaar baaki hai..."`). Not Devanagari, not bilingual. The 
DPDP-mandated bilingual deactivation FCM is NOT implemented — drift §15.1.E and §15.2.H.
  docs\architecture-source-of-truth.md:1086:
  docs\architecture-source-of-truth.md:1087:### 9.6 Accessibility
  docs\architecture-source-of-truth.md:1088:
  docs\architecture-source-of-truth.md:1089:**Two tiers** per UX Spec §7:
  docs\architecture-source-of-truth.md:1148:
  docs\architecture-source-of-truth.md:1149:The codebase uses **three deliberately-distinct (NOT sealed-union) Freezed 
classes** per partitioned entity:
  docs\architecture-source-of-truth.md:1150:
> docs\architecture-source-of-truth.md:1151:- `ProjectCustomerPatch` — customer_app only — `occasion`, 
`unreadCountForCustomer`
  docs\architecture-source-of-truth.md:1152:- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` 
only
  docs\architecture-source-of-truth.md:1153:- `ProjectCustomerCommitPatch` — customer_app only — sets 
`state='committed'` and `totalAmount` (Phase 3: does NOT set amountReceivedByShop)
  docs\architecture-source-of-truth.md:1154:- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, 
`lineItems`, etc. (settlement fields gated by runtime guard — see ProjectOperatorMarkPaidPatch / 
ProjectOperatorClosePatch)
  docs\architecture-source-of-truth.md:1155:- `ProjectOperatorMarkPaidPatch` — shopkeeper_app only — atomically sets 
`state='paid'`, `amountReceivedByShop=totalAmount`, `paidAt`, `paymentMethod` (Phase 3 operator's-only path to paid)
  docs\architecture-source-of-truth.md:1156:- `ProjectOperatorClosePatch` — shopkeeper_app only — re-asserts Triple 
Zero, sets `state='closed'`, `closedAt` (Phase 3)
  docs\architecture-source-of-truth.md:1157:- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
> docs\architecture-source-of-truth.md:1158:- `ProjectSystemPatch` — Cloud Functions only — `lastMessagePreview`, 
`lastMessageAt`, `updatedAt`
  docs\architecture-source-of-truth.md:1159:
> docs\architecture-source-of-truth.md:1160:`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement is 
**four-layer**:
  docs\architecture-source-of-truth.md:1161:1. Dart import graph — apps import patches with `show 
ProjectCustomerPatch;` to keep operator types out of scope
  docs\architecture-source-of-truth.md:1162:2. `tools/audit_project_patch_imports.sh` CI script
  docs\architecture-source-of-truth.md:1163:3. **Negative-compilation tests** at 
`packages/lib_core/test/fails_to_compile/` — three files that *must fail* `dart analyze --fatal-infos 
--fatal-warnings`. CI runs analyzer; if these compile, build breaks.
  docs\architecture-source-of-truth.md:1164:4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed 
patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
  docs\architecture-source-of-truth.md:1182:| Pipeline | File | Trigger | Gates | Deploy |
  docs\architecture-source-of-truth.md:1183:|---|---|---|---|---|
  docs\architecture-source-of-truth.md:1184:| Flutter CI | `ci-flutter.yml` | PR + push (paths: `apps/**`, 
`packages/**`, `melos.yaml`, `analysis_options.yaml`) | melos bootstrap → build_runner → analyze → format check → test 
→ smoke build customer + shopkeeper APK debug | none |
> docs\architecture-source-of-truth.md:1185:| Cloud Functions CI | `ci-cloud-functions.yml` | PR + push (paths: 
`functions/**`) | npm ci → lint → build → test (`--if-present`) | none |
  docs\architecture-source-of-truth.md:1186:| **Cross-tenant integrity** | `ci-cross-tenant-test.yml` | **EVERY PR + 
push to main, no path filter** (ADR-012) | TS rules test (emulator) + Dart shape test + 
`audit_project_patch_imports.sh` | none — gate only |
  docs\architecture-source-of-truth.md:1187:| Marketing CI | `ci-marketing.yml` | PR + push (paths: 
`apps/marketing_site/**`); `workflow_dispatch` from `triggerMarketingRebuild`; cron `30 20 * * *` (02:00 IST) | 
shop_id regex validation → astro build → bundle size warn (>100KB) → upload artifact → deploy | Hosting target 
`marketing`, project `yugma-dukaan-dev`, channel `live` |
  docs\architecture-source-of-truth.md:1188:| Deploy staging | `deploy-staging.yml` | `workflow_dispatch` + push to 
main (paths: rules, indexes, storage, functions, marketing) | env protection: `staging` | rules + indexes + storage + 
functions + hosting:marketing → `staging` |
  docs\architecture-source-of-truth.md:1189:| Deploy production | `deploy-production.yml` | `workflow_dispatch` only; 
first step rejects unless `confirm == "DEPLOY"` | env protection: `production` + DEPLOY string | same scope → 
`production` |
  docs\architecture-source-of-truth.md:1240:| Integration (Dart — fake) | 1 | 
`packages/lib_core/test/cross_tenant_integrity_test.dart` (21 assertions) |
  docs\architecture-source-of-truth.md:1241:| Negative-compilation | 3 | `packages/lib_core/test/fails_to_compile/` — 
must fail `dart analyze` |
  docs\architecture-source-of-truth.md:1242:| App-level Dart | 6 | 4 customer_app + 2 shopkeeper_app — light coverage |
> docs\architecture-source-of-truth.md:1243:| Cloud Functions | 2 of 9 | `functions/test/kill_switch.test.ts`, 
`trigger_marketing_rebuild.test.ts` only — drift §15.2.R |
  docs\architecture-source-of-truth.md:1244:| E2E (Playwright) | 0 | None — drift §15.3.G |
  docs\architecture-source-of-truth.md:1245:| Coverage gate | 0 | No Codecov, no `--coverage` flag, no 80% gate — 
drift §15.2.S |
  docs\architecture-source-of-truth.md:1246:
  docs\architecture-source-of-truth.md:1247:### 11.2 The cross-tenant integrity test (THE gate)
  docs\architecture-source-of-truth.md:1271:| **Spoofing** auth identity | Callable Functions | `request.auth` + token 
claims | App Check NOT enforced — §15.1.C |
  docs\architecture-source-of-truth.md:1272:| **Tampering** udhaar fields | Firestore client write | Forbidden-field 
rule | No CI grep on Dart source — §15.3.E |
  docs\architecture-source-of-truth.md:1273:| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch 
| NOT enforced in rule — §15.1.B |
> docs\architecture-source-of-truth.md:1274:| **Repudiation** of operator action | n/a | Cloud Function audit logs in 
`system/*/history` | Unbounded retention — §15.2.T |
  docs\architecture-source-of-truth.md:1275:| **Information disclosure** PII | Customer doc reads | Phone read scoped 
to operators | No encryption-at-rest beyond GCP default; no PII data flow diagram |
  docs\architecture-source-of-truth.md:1276:| **Information disclosure** cross-tenant | Firestore queries | 
Multi-tenant rules + cross-tenant test | `multiTenantAudit` violations don't page — §15.3.I |
> docs\architecture-source-of-truth.md:1277:| **Denial of service** budget exhaustion | Cloud Functions / Firestore | 
Kill-switch CF + budget alerts | Single-region (asia-south1); regional outage = full outage — §15.3.J |
  docs\architecture-source-of-truth.md:1278:| **Elevation of privilege** customer → operator | Custom claims | 
`request.auth.token.role` check | `signupNewOperator` CF doesn't exist — §15.2.L |
  docs\architecture-source-of-truth.md:1279:| **Elevation of privilege** DC join token forge | `joinDecisionCircle` | 
HMAC-SHA256 token verification (§15.1.A resolved) + caller-uid OR operator-role + App Check | No remaining gaps 
server-side; client wa.me-deep-link route is Phase 1 multi-tenant work |
  docs\architecture-source-of-truth.md:1280:
  docs\architecture-source-of-truth.md:1281:### 12.2 RBI Digital Lending Guidelines posture (ADR-010)
  docs\architecture-source-of-truth.md:1282:
  docs\architecture-source-of-truth.md:1283:- **Forbidden vocabulary** enforced in 3 layers (rules + TS test + Dart 
tests).
> docs\architecture-source-of-truth.md:1284:- **Reminder caps** enforced 3 layers: rule (`firestore.rules:298–307`), 
Dart patch (`UdhaarLedgerOperatorPatch` validator), Cloud Function (`send_udhaar_reminder.ts:170` 
increment-on-success).
  docs\architecture-source-of-truth.md:1285:- **Customer cannot self-create udhaar** — rule denies; only 
shopkeeper-initiated writes allowed.
  docs\architecture-source-of-truth.md:1286:- **No reminder on closed ledger** — query filters `closedAt == null`.
  docs\architecture-source-of-truth.md:1287:
  docs\architecture-source-of-truth.md:1288:### 12.3 DPDP Act 2023 (ADR-013)
  docs\architecture-source-of-truth.md:1341:| Concern | Status |
  docs\architecture-source-of-truth.md:1342:|---|---|
  docs\architecture-source-of-truth.md:1343:| Firestore backup (`gcloud firestore export`) | **NOT FOUND** — drift 
§15.2.X |
> docs\architecture-source-of-truth.md:1344:| Cloud Functions rollback | Native (`firebase deploy --only 
functions:fn`) — not codified in runbook |
  docs\architecture-source-of-truth.md:1345:| Hosting rollback | Native (`firebase hosting:rollback`) — not codified |
  docs\architecture-source-of-truth.md:1346:| RTO / RPO targets | **NOT DOCUMENTED** — drift §15.3.M |
  docs\architecture-source-of-truth.md:1347:| Region | Single (asia-south1) — regional outage = full outage |
  docs\architecture-source-of-truth.md:1348:| Multi-region strategy | None |
  docs\architecture-source-of-truth.md:1376:| ADR-012 | Synthetic shop_0 continuous testing in v1 | Accepted 
(overrides Brief §7) | Cross-tenant test on every PR; non-negotiable v1 |
  docs\architecture-source-of-truth.md:1377:| ADR-013 | Shop lifecycle state machine + DPDP scoped deletion | Accepted 
(v1.0.4 patch) | `shopLifecycle` enum, `shopIsWritable` rule helper, 180-day retention, sweep CF |
  docs\architecture-source-of-truth.md:1378:| ADR-014 | Programmatic MediaStore cost monitoring + Cloudinary→R2 swap | 
Accepted (v1.0.4 patch) | `mediaCostMonitor` CF symmetric with phone-auth monitor; auto-swap |
> docs\architecture-source-of-truth.md:1379:| ADR-015 | Client-side Devanagari invoice via Dart `pdf` package | 
Accepted (v1.0.4 patch) | `invoice_template.dart`, no Cloud Function, fully offline |
  docs\architecture-source-of-truth.md:1380:
  docs\architecture-source-of-truth.md:1381:---
  docs\architecture-source-of-truth.md:1382:
  docs\architecture-source-of-truth.md:1383:## 15. Known drift & remediation backlog
  docs\architecture-source-of-truth.md:1395:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now 
sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and 
`purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on 
udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection 
(`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. 
The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` 
registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the 
function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | 
(resolved + MT-2 dependency) |
  docs\architecture-source-of-truth.md:1396:| **F** | ✅ **RESOLVED** — hosting targets now bound for 
`yugma-dukaan-dev`, `-staging`, `-prod`. Adjacent fix: added `production` alias (`deploy-production.yml` references 
`--project production` which had no entry; `prod` retained for backwards compat). Note: `firebase hosting:sites:create 
yugma-dukaan-{staging,prod}` may still need to be run once per environment if the default hosting sites haven't been 
initialized — that's an ops step, see `docs/runbook/staging-setup.md`. | (resolved) | (resolved) |
  docs\architecture-source-of-truth.md:1397:| **G** | ✅ **RESOLVED** — `dahej` removal completed: 
`PreferredOccasion.dahej` renamed to `betiKaGhar`; `project_detail_screen.dart` switch case updated; 
`customer_memory_test.dart`, `sprint3_models_test.dart`, `sprint3_repos_test.dart`, and `strings_test.dart` (4 broken 
files, not 3) all green; freezed/g.dart regenerated. Only residual reference is an intentional historical pointer in 
`strings_base.dart` shortlist-title comment. SAD-side enum drift remains Mary's patch. | (resolved) | (resolved) |
> docs\architecture-source-of-truth.md:1398:| **H** | ✅ **RESOLVED** — all three SAD-prescribed runbooks authored: 
`kill_switch_response.md`, `multi_tenant_breach_response.md`, `phone_quota_breach_response.md`. Each follows a 
consistent structure (trigger / severity / containment / diagnosis / resolution / communication / post-mortem) and 
cross-links to the others + the relevant Cloud Function source. Bonus: `staging-setup.md` updated with the App Check 
Console toggle (P0-C ops step) and Codex branch protection step (P0-Q ops step). | (resolved) | (resolved) |
  docs\architecture-source-of-truth.md:1399:
  docs\architecture-source-of-truth.md:1400:### 15.2 P1 — correctness / contract / floor
  docs\architecture-source-of-truth.md:1401:
  docs\architecture-source-of-truth.md:1402:| ID | Issue | Fix |
  docs\architecture-source-of-truth.md:1403:|---|---|---|
  docs\architecture-source-of-truth.md:1404:| **A** | **B1.13 invoice PDF will render Hindi as empty boxes** — 
`customer_app/pubspec.yaml` has no `fonts:` block; subset script + runbook exist but assets aren't bundled. Call site 
has `TODO(F021)` substituting Helvetica/Courier. | Run `tools/generate_devanagari_subset.sh`; commit 
`assets/fonts/subset/*.woff2`; add `fonts:` block to customer_app pubspec; load via `rootBundle.load()` in 
`order_detail_screen.dart`. |
  docs\architecture-source-of-truth.md:1405:| **B** | **Decision Circle path mismatch** — `firestore.rules:557` 
defines `decision_circles/{dcId}` (snake_case, plural); `join_decision_circle.ts:114-119` writes to 
`decisionCircle/{uid}` (camelCase, singular). Client SDK reads of `decisionCircle/...` hit the catch-all deny. | Pick 
one path; align rule + function + Dart repo. Recommend snake_case plural per existing collection-naming convention. |
> docs\architecture-source-of-truth.md:1406:| **C** | ⚠️ **PARTIALLY RESOLVED** — `firestore.rules:48-52` already uses 
canonical `bhaiya/beta/munshi` (the doc claim that rules used `shopkeeper/son/munshi` was stale). 
`cross_tenant_integrity.test.ts` operator seed + `ctxAsShopOperator` helper updated from stale `'shopkeeper'` to 
`'bhaiya'` as part of P0-B. Still pending: `signupNewOperator` Cloud Function (drift §15.2.L) must issue custom claims 
with `bhaiya/beta/munshi` when implemented. |
> docs\architecture-source-of-truth.md:1407:| **D** | **Cloud Function count drift (9 vs SAD's 8) + 4 cron cadence 
drifts.** `triggerMarketingRebuild` undocumented; `multiTenantAudit` weekly-Sun in code, daily in SAD; 
`mediaCostMonitor` daily 11:00 in code, every-6h in SAD; `phoneAuthQuotaMonitor` daily 10:00 in code, every-6h in SAD; 
`shopDeactivationSweep` 02:00 in code, 03:00 in SAD. | Patch SAD §7 to reflect the 9 functions and the actual cron 
strings. |
  docs\architecture-source-of-truth.md:1408:| **E** | **Hardcoded GitHub coords** in 
`trigger_marketing_rebuild.ts:39-40` (`aloktiwarigit/sunil_trading_comp`). | Move to a Functions config param / env 
var to support per-environment GitHub repos. |
  docs\architecture-source-of-truth.md:1409:| **F** | **Shop lifecycle vocabulary fragmentation** — code uses 
`deactivating | purgeScheduled | purged`; SAD uses `active | deactivating | deactivated | retained_for_dpdp | 
purge_scheduled`. Rule freeze still works (`!= 'active'`) but operators looking up runbooks find non-matching states. 
| Pick the canonical 5-state model; align code, SAD, runbooks. |
  docs\architecture-source-of-truth.md:1410:| **G** | **DPDP audit collection name divergence** — code writes 
`system/deactivation_sweeps/history/{auto}`; SAD spec calls for `system/dpdp_purge_audit`. | Pick one; fix 
`shop_deactivation_sweep.ts:25` and update SAD. |
> docs\architecture-source-of-truth.md:1411:| **H** | **Cloud Function notification copy is Romanized Hindi only**, 
single locale (`send_udhaar_reminder.ts:139`). Not Devanagari, not bilingual. | Switch to Devanagari source + English 
fallback; consume `LocaleResolver` equivalent from a shared TS strings module. |
  docs\architecture-source-of-truth.md:1412:| **I** | **`guest_mode_enabled` flag undeclared** in canonical 
`FeatureFlags` constants but consumed at `apps/customer_app/lib/features/pariwar/persona_toggle.dart:131,297`. Easy to 
typo-rot. | Declare in `feature_flags.dart` + register default in `RemoteConfigLoader._defaults`. |
  docs\architecture-source-of-truth.md:1413:| **J** | **`/users/{uid}` undefined in rules** — SAD lists it as a 
top-level collection; rules have no match block. Either remove from SAD or add a rule. | Decide canonical state; 
update rule or SAD. |
  docs\architecture-source-of-truth.md:1414:| **K** | **No schema-version stamp** on documents; field renames must 
coordinate four sites in one PR. | Add `schemaVersion: int` to top-level docs (Project, Customer, Shop, UdhaarLedger). 
|
> docs\architecture-source-of-truth.md:1415:| **L** | **`signupNewOperator` Cloud Function does not exist** — 
operators are seeded manually. Custom claims (`shopId`, `role`) are set by hand in Firebase console. | Implement the 
function per SAD §7 (HTTPS callable invoked by bhaiya, sets custom claims via Admin SDK). |
  docs\architecture-source-of-truth.md:1416:| **M** | **`MediaStoreR2` is a stub** — throws `UnimplementedError`. The 
auto-swap path exists but the swap target doesn't function. Acceptable today (no shop near #20) but blocks 
shop-scaling. | Bind R2 via `aws-sdk` (S3-compatible) when shop count crosses 15. Add real upload + signed URL 
methods. |
  docs\architecture-source-of-truth.md:1417:| **N** | **5-device QA matrix is paper.** No Firebase Test Lab / 
Codemagic device matrix step. The Realme C21 / Redmi 9 / Tecno Spark 9T / Samsung M04 / Lava Blaze 2 5G verification 
is documentation-only. | Wire Firebase Test Lab job in `ci-flutter.yml` running widget tests across the 5 devices on 
every PR. |
  docs\architecture-source-of-truth.md:1418:| **O** | **Elder Tier flag flips a bool but no `MediaQuery.textScaler` 
override exists.** `isElderTierProvider` consumed by some widgets for tap-target sizing; no actual font-scaling path. 
| Wire `MediaQuery(data: data.copyWith(textScaler: TextScaler.linear(1.4)))` at the `MaterialApp.builder` based on 
`isElderTierProvider`. |
  docs\architecture-source-of-truth.md:1419:| **P** | **Marketing site loads Google Fonts CDN**, bypassing the subset 
build. Tier-3 3G target unmet on first visit; third-party request leaks IP without consent. | Self-host the subset 
woff2 outputs in `apps/marketing_site/public/fonts/`; use `@font-face` with `font-display: swap`; remove Google Fonts 
links. |
  docs\architecture-source-of-truth.md:1420:| **Q** | ✅ **RESOLVED** (workflow side) — 
`.github/workflows/codex-review-gate.yml` checks for the `.codex-review-passed` marker on every PR and rejects stale 
markers (the marker must have been added or modified within the PR's commit range, not copied from main). **Branch 
protection step still required** (manual, in GitHub UI) to make the check truly blocking — captured in the 
staging-setup runbook. | (resolved) | (resolved + branch-protection step) |
> docs\architecture-source-of-truth.md:1421:| **R** | **7 of 9 Cloud Functions have zero unit-test coverage.** Only 
`kill_switch.test.ts` and `trigger_marketing_rebuild.test.ts` exist. | Author tests for `sendUdhaarReminder`, 
`shopDeactivationSweep`, `phoneAuthQuotaMonitor`, `mediaCostMonitor`, `multiTenantAudit`, `joinDecisionCircle`, 
`generateWaMeLink`. Add Firebase emulator harness. |
  docs\architecture-source-of-truth.md:1422:| **S** | **No coverage gate.** `package.json` Jest has no 
`coverageThreshold`; `ci-flutter.yml` has no `--coverage` flag. | Add 80% threshold per agency floor; wire `lcov.info` 
to a coverage badge (free Codecov OR CodSpeed). |
  docs\architecture-source-of-truth.md:1423:| **T** | **Audit history collections grow unbounded.** 
`/system/*/history` has no TTL; at year-3 scale (~50–200 shops × daily writes × 365 × 3) ≈ 200k+ docs in 
`system/*/history`. | Add a `cleanupAuditHistory` scheduler CF that deletes records older than 365 days (or moves to 
GCS for cold storage). |
  docs\architecture-source-of-truth.md:1424:| **U** | **No cookie consent on marketing site.** Loads Google Fonts CDN 
— third-party request, no consent UI. DPDP requires informed consent for non-essential tracking. | Add a consent 
banner; load Google Fonts only post-consent OR self-host (preferred per P). |
  docs\architecture-source-of-truth.md:1425:| **V** | **No secret scanning** (gitleaks / trufflehog). | Add gitleaks 
job to CI; block on findings. |
  docs\architecture-source-of-truth.md:1431:| ID | Issue | Fix |
  docs\architecture-source-of-truth.md:1432:|---|---|---|
  docs\architecture-source-of-truth.md:1433:| **A** | Two synthetic-shop seed paths 
(`tools/src/seed_synthetic_shop_0.ts` vs `cross_tenant_integrity.test.ts beforeEach`) not unified. | Refactor: test 
`beforeEach` should call into the seeder. |
> docs\architecture-source-of-truth.md:1434:| **B** | Cloud Function logs lack `traceId`/`requestId` correlator. | Add 
a `withCorrelation()` wrapper that injects a UUIDv7 traceId into every log call. |
  docs\architecture-source-of-truth.md:1435:| **C** | No axe-core / Pa11y / Lighthouse CI for marketing site. | Add 
`pa11y-ci` step in `ci-marketing.yml`. |
  docs\architecture-source-of-truth.md:1436:| **D** | No dev overlay for read-budget meter. | Add a debug-only 
`Banner` showing live read count + threshold. |
  docs\architecture-source-of-truth.md:1437:| **E** | No CI grep for forbidden English vocab in Dart source. | Add a 
workflow step grep-failing on the 8 banned tokens in `**/*.dart`. |
  docs\architecture-source-of-truth.md:1438:| **F** | README says 5 CI pipelines; actual is 6. | Update README. |



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/node_modules/firebase-functions/lib/v2/providers/firestore.d.ts -Pattern "export interface DocumentOptions|retry" -Context 0,8' in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:

> functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:45:export interface 
DocumentOptions<Document extends string = string> extends EventHandlerOptions {
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:46:    /** The document path */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:47:    document: Document | 
Expression<string>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:48:    /** The Firestore database */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:49:    database?: string | 
Expression<string>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:50:    /** The Firestore namespace */
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:51:    namespace?: string | 
Expression<string>;
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:52:}
  functions\node_modules\firebase-functions\lib\v2\providers\firestore.d.ts:53:/**



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/node_modules/firebase-functions/lib/v2/options.d.ts -Pattern "interface EventHandlerOptions|retry" -Context 0,20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 438ms:

> functions\node_modules\firebase-functions\lib\v2\options.d.ts:136:export interface EventHandlerOptions extends 
Omit<GlobalOptions, "enforceAppCheck"> {
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:137:    /** Type of the event. */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:138:    eventType?: string;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:139:    /**
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:140:     * Filters events based on exact matches on 
the CloudEvents attributes.
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:141:     *
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:142:     * Each key-value pair represents an attribute 
name and its required value for exact matching.
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:143:     * Events must match all specified filters to 
trigger the function.
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:144:     */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:145:    eventFilters?: Record<string, string | 
Expression<string>>;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:146:    /**
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:147:     * Filters events based on path pattern 
matching on the CloudEvents attributes.
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:148:     *
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:149:     * Similar to eventFilters, but supports 
wildcard patterns for flexible matching where `*` matches
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:150:     * any single path segment, `**` matches zero 
or more path segments, and `{param}` captures a path segment
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:151:     * as a parameter
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:152:     */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:153:    eventFilterPathPatterns?: Record<string, 
string | Expression<string>>;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:154:    /** Whether failed executions should be 
delivered again. */
> functions\node_modules\firebase-functions\lib\v2\options.d.ts:155:    retry?: boolean | Expression<boolean> | 
ResetValue;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:156:    /** Region of the EventArc trigger. */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:157:    region?: string | Expression<string> | 
ResetValue;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:158:    /** The service account that EventArc should 
use to invoke this function. Requires the P4SA to have ActAs permission on this service account. */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:159:    serviceAccount?: string | Expression<string> | 
ResetValue;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:160:    /** The name of the channel where the function 
receives events. */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:161:    channel?: string;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:162:}
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:163:/**
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:164: * @hidden
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:165: * @alpha
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:166: */
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:167:export declare function __getSpec(): {
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:168:    globalOptions: GlobalOptions;
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:169:    params: ParamSpec<any>[];
  functions\node_modules\firebase-functions\lib\v2\options.d.ts:170:};



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1510ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2234ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/update_message_preview.test.ts
PASS test/hmac_join_token.test.ts
PASS test/join_decision_circle.test.ts
PASS test/kill_switch.test.ts
PASS test/provision_new_shop.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/aggregate_cost_attribution.test.ts

Test Suites: 8 passed, 8 total
Tests:       81 passed, 81 total
Snapshots:   0 total
Time:        1.182 s, estimated 2 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path functions/src/*.ts -Pattern \"region: '\" | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
C:\Alok\Business Projects\Almira-Project\functions\src\aggregate_cost_attribution.ts:49: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:48: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:49: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\kill_switch.ts:103: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\media_cost_monitor.ts:54: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\multi_tenant_audit.ts:51: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:45: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\provision_new_shop.ts:41: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\send_udhaar_reminder.ts:41: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:198: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\trigger_marketing_rebuild.ts:61: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:255: region: 'asia-south1',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/message.dart; Get-Content packages/lib_core/lib/src/models/message.g.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 377ms:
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
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MessageImpl _$$MessageImplFromJson(Map<String, dynamic> json) =>
    _$MessageImpl(
      messageId: json['messageId'] as String,
      shopId: json['shopId'] as String,
      threadId: json['threadId'] as String,
      projectId: json['projectId'] as String,
      authorUid: json['authorUid'] as String,
      authorRole: $enumDecode(_$MessageAuthorRoleEnumMap, json['authorRole']),
      type: $enumDecode(_$MessageTypeEnumMap, json['type']),
      sentAt: DateTime.parse(json['sentAt'] as String),
      textBody: json['textBody'] as String?,
      voiceNoteId: json['voiceNoteId'] as String?,
      voiceNoteDurationSeconds:
          (json['voiceNoteDurationSeconds'] as num?)?.toInt(),
      imageUrl: json['imageUrl'] as String?,
      proposedPrice: (json['proposedPrice'] as num?)?.toInt(),
      lineItemId: json['lineItemId'] as String?,
      readByUids: (json['readByUids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$$MessageImplToJson(_$MessageImpl instance) =>
    <String, dynamic>{
      'messageId': instance.messageId,
      'shopId': instance.shopId,
      'threadId': instance.threadId,
      'projectId': instance.projectId,
      'authorUid': instance.authorUid,
      'authorRole': _$MessageAuthorRoleEnumMap[instance.authorRole]!,
      'type': _$MessageTypeEnumMap[instance.type]!,
      'sentAt': instance.sentAt.toIso8601String(),
      'textBody': instance.textBody,
      'voiceNoteId': instance.voiceNoteId,
      'voiceNoteDurationSeconds': instance.voiceNoteDurationSeconds,
      'imageUrl': instance.imageUrl,
      'proposedPrice': instance.proposedPrice,
      'lineItemId': instance.lineItemId,
      'readByUids': instance.readByUids,
    };

const _$MessageAuthorRoleEnumMap = {
  MessageAuthorRole.customer: 'customer',
  MessageAuthorRole.bhaiya: 'bhaiya',
  MessageAuthorRole.beta: 'beta',
  MessageAuthorRole.munshi: 'munshi',
  MessageAuthorRole.system: 'system',
};

const _$MessageTypeEnumMap = {
  MessageType.text: 'text',
  MessageType.voiceNote: 'voice_note',
  MessageType.image: 'image',
  MessageType.system: 'system',
  MessageType.priceProposal: 'price_proposal',
};

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$start=220;$end=280;$i=1; Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart | ForEach-Object { if ($i -ge $start -and $i -le $end) { '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:
 220:             );
 221: 
 222:             // Step 2: Create VoiceNote metadata doc.
 223:             final vnRepo = VoiceNoteRepo(
 224:               firestore: FirebaseFirestore.instance,
 225:               shopIdProvider: ShopIdProvider(shopId),
 226:             );
 227:             await vnRepo.create(VoiceNote(
 228:               voiceNoteId: voiceNoteId,
 229:               shopId: shopId,
 230:               authorUid: op.uid,
 231:               authorRole: op.isBhaiya
 232:                   ? VoiceNoteAuthorRole.bhaiya
 233:                   : VoiceNoteAuthorRole.beta,
 234:               durationSeconds: result.durationSeconds,
 235:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
 236:               audioSizeBytes: result.bytes.length,
 237:               attachmentType: VoiceNoteAttachment.project,
 238:               attachmentRefId: projectId,
 239:               recordedAt: DateTime.now(),
 240:             ));
 241: 
 242:             // Step 3: Create chat Message with type voiceNote.
 243:             // B1.7 AC #4: message doc in chat thread.
 244:             await FirebaseFirestore.instance
 245:                 .collection('shops')
 246:                 .doc(shopId)
 247:                 .collection('chatThreads')
 248:                 .doc(projectId)
 249:                 .collection('messages')
 250:                 .add(<String, dynamic>{
 251:               'type': 'voice_note',
 252:               'voiceNoteId': voiceNoteId,
 253:               'authorUid': op.uid,
 254:               'authorRole': 'bhaiya',
 255:               'sentAt': FieldValue.serverTimestamp(),
 256:             });
 257: 
 258:             // B1.7 AC #6: update Project lastMessagePreview.
 259:             // Phase 3 migration target: these are system-owned fields written
 260:             // client-side pending a Cloud Function that triggers on new messages.
 261:             // lastMessagePreview/lastMessageAt are in the operator firestore.rules
 262:             // allowlist transitionally until the CF migration lands.
 263:             await FirebaseFirestore.instance
 264:                 .collection('shops')
 265:                 .doc(shopId)
 266:                 .collection('projects')
 267:                 .doc(projectId)
 268:                 .set(<String, dynamic>{
 269:               'lastMessagePreview': 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ',
 270:               'lastMessageAt': FieldValue.serverTimestamp(),
 271:               'updatedAt': FieldValue.serverTimestamp(),
 272:             }, SetOptions(merge: true));
 273: 
 274:             if (context.mounted) {
 275:               ScaffoldMessenger.of(context).showSnackBar(
 276:                 SnackBar(content: Text('à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ à¤­à¥‡à¤œà¤¾ à¤—à¤¯à¤¾')),
 277:               );
 278:             }
 279:           } catch (e) {
 280:             if (context.mounted) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages/lib_core/lib/src/models/project.dart | ForEach-Object { if($i -ge 40 -and $i -le 135){'"'{0,4}: {1}' -f "'$i,$_}; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
  40: 
  41:   @JsonValue('cancelled')
  42:   cancelled,
  43: }
  44: 
  45: /// The Project document.
  46: ///
  47: /// Field partition (SAD Â§9 v1.0.4):
  48: ///   Customer-owned: `occasion`, `unreadCountForCustomer`
  49: ///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
  50: ///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,
  51: ///                   `closedAt`, `customerDisplayName`, `customerPhone`,
  52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
  53: ///                   `unreadCountForShopkeeper`
  54: ///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
  55: ///                   (Cloud Function writes only)
  56: ///
  57: /// Enforcement is at compile-time via the three sealed-union patch classes
  58: /// in `project_patch.dart`. Repository methods accept ONLY typed patches,
  59: /// never `Map<String, dynamic>`. See PRD Standing Rule 11.
  60: @freezed
  61: class Project with _$Project {
  62:   const factory Project({
  63:     // ---- Identity ----
  64:     required String projectId,
  65:     required String shopId,
  66:     required String customerId,
  67:     required String customerUid,
  68: 
  69:     // ---- Customer-owned fields (SAD Â§9 partition) ----
  70: 
  71:     /// Customer-owned. Set at Project creation, immutable thereafter.
  72:     /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.
  73:     String? occasion,
  74: 
  75:     /// Customer-owned. Reset to 0 on open by the customer.
  76:     @Default(0) int unreadCountForCustomer,
  77: 
  78:     // ---- Operator-owned fields (SAD Â§9 partition) ----
  79: 
  80:     /// Operator-owned. State machine transitions are gated by security rules
  81:     /// (special-cased `draft â†’ cancelled` by customer is allowed via
  82:     /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  83:     @Default(ProjectState.draft) ProjectState state,
  84: 
  85:     /// Operator-owned. Negotiated total in INR (paise omitted for v1 â€”
  86:     /// almirah prices are round rupees at this scale).
  87:     @Default(0) int totalAmount,
  88: 
  89:     /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**
  90:     /// must equal `totalAmount` at the `paid` state. Customer cannot write.
  91:     /// Enforced at CI by cross-tenant integrity test.
  92:     @Default(0) int amountReceivedByShop,
  93: 
  94:     /// Operator-owned. Denormalized line items for offline reads.
  95:     @Default(<LineItem>[]) List<LineItem> lineItems,
  96: 
  97:     /// Operator-owned. Set when customer enters phone OTP at commit.
  98:     DateTime? committedAt,
  99:     DateTime? paidAt,
 100:     DateTime? deliveredAt,
 101:     DateTime? closedAt,
 102: 
 103:     /// Operator-owned. Read from customer_memory or UPI intent return.
 104:     String? customerDisplayName,
 105:     String? customerPhone,
 106:     String? customerVpa,
 107: 
 108:     /// Operator-owned. Links to the Pariwar pillar (feature-flagged).
 109:     String? decisionCircleId,
 110: 
 111:     /// Operator-owned. Payment method chosen by customer at checkout.
 112:     /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
 113:     String? paymentMethod,
 114: 
 115:     /// Operator-owned. Links to the ADR-010 accounting mirror.
 116:     String? udhaarLedgerId,
 117: 
 118:     /// Operator-owned. Reset to 0 on open by any operator.
 119:     @Default(0) int unreadCountForShopkeeper,
 120: 
 121:     // ---- System-owned fields (Cloud Function writes only) ----
 122: 
 123:     /// System-owned. Short preview of the most recent chat message for
 124:     /// Project list rendering without an extra read.
 125:     String? lastMessagePreview,
 126: 
 127:     /// System-owned. Monotonically advances via transactional get + set in
 128:     /// the new-message Cloud Function (SAD Â§9 invariant #3).
 129:     DateTime? lastMessageAt,
 130: 
 131:     /// System-owned. Server timestamp on every write regardless of actor.
 132:     DateTime? updatedAt,
 133: 
 134:     // ---- Timestamps (immutable after create) ----
 135:     required DateTime createdAt,

codex
The new function drops valid first-message preview updates when the chatThread parent has not yet been created, and it starts incrementing a shopkeeper unread counter that the deployed client/rules path cannot clear. These are functional issues in the chat preview/unread migration.

Full review comments:

- [P2] Preserve first-message previews without a thread — C:/Alok/Business Projects/Almira-Project/functions/src/update_message_preview.ts:137-143
  When an operator starts a chat before the customer has opened it, the shopkeeper chat path writes the message subdocument directly and the parent `chatThreads/{projectId}` doc may not exist yet. This early return skips updating even the existing `projects/{projectId}` preview, so the first operator message will not appear in the project/order list until a later message is sent.

- [P2] Avoid incrementing an unread count that cannot reset — C:/Alok/Business Projects/Almira-Project/functions/src/update_message_preview.ts:194-196
  For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
2026-05-02T02:21:15.030001Z ERROR codex_core::session: failed to record rollout items: thread 019de678-afa3-72a3-b5e3-d2dd2f4e7c4a not found
2026-05-02T02:21:15.096221Z ERROR codex_core::session: failed to record rollout items: thread 019de678-aefe-7890-946b-4a74deea4894 not found
The new function drops valid first-message preview updates when the chatThread parent has not yet been created, and it starts incrementing a shopkeeper unread counter that the deployed client/rules path cannot clear. These are functional issues in the chat preview/unread migration.

Full review comments:

- [P2] Preserve first-message previews without a thread — C:/Alok/Business Projects/Almira-Project/functions/src/update_message_preview.ts:137-143
  When an operator starts a chat before the customer has opened it, the shopkeeper chat path writes the message subdocument directly and the parent `chatThreads/{projectId}` doc may not exist yet. This early return skips updating even the existing `projects/{projectId}` preview, so the first operator message will not appear in the project/order list until a later message is sent.

- [P2] Avoid incrementing an unread count that cannot reset — C:/Alok/Business Projects/Almira-Project/functions/src/update_message_preview.ts:194-196
  For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
