OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de680-b27b-7d10-b038-eb95c5f346b7
--------
user
changes against 'enterprise-hardening/phase-6'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:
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
diff --git a/firestore.rules b/firestore.rules
index 0c98707..f890d64 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -750,12 +750,21 @@ service cloud.firestore {
 
         // Update: participants may update metadata fields only.
         // shopId/customerUid/threadId are ownership fields — not in allowlist.
+        //
+        // Phase 7a r3 (Codex r3 #2): the allowlist now uses
+        // `unreadCountForShopkeeper` to match the canonical model field
+        // (chat_thread.dart:25) and the field that the Phase 7a CF
+        // increments. The previous form used `unreadCountForOperator`,
+        // which is a phantom field with no model attribute and no callers.
+        // Without this fix, the shopkeeper controller could not reset the
+        // counter via a rule-allowed update, so unread counts could only
+        // grow.
         allow update: if isSignedIn()
                       && shopIsWritable(shopId)
                       && (resource.data.customerUid == request.auth.uid
                           || isShopOperator(shopId))
                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
-                           'unreadCountForCustomer', 'unreadCountForOperator',
+                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
                            'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                          ]);
 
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
index 0000000..f3ecbc2
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,273 @@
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
+  // Codex r3 #1: do NOT early-return when the chatThread doc is missing.
+  // The /projects preview should still flow so the project list shows
+  // the first operator message before the customer opens the chat. We
+  // only skip the chatThread write itself when its parent is absent.
+  const threadSnap = await threadRef.get();
+  const threadExists = threadSnap.exists;
+  const threadCustomerUid = threadExists
+    ? (threadSnap.data()?.customerUid as string | undefined)
+    : undefined;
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
index 0000000..2d8d2a9
--- /dev/null
+++ b/functions/test/update_message_preview.test.ts
@@ -0,0 +1,420 @@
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
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index cc1a404..db01bce 100644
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
@@ -1535,7 +1544,7 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .doc('shop_1')
           .collection('chatThreads')
           .doc('thread-p1')
-          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
+          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
       );
     });
   });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem functions/src; Get-Content functions/src/index.ts -TotalCount 120; Get-Content functions/package.json; Get-Content functions/tsconfig.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:


    Directory: C:\Alok\Business Projects\Almira-Project\functions\src


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/30/2026   3:47 PM                lib                                                                  
-a----         4/29/2026   5:36 PM           4948 aggregate_cost_attribution.ts                                        
-a----         4/28/2026   7:59 PM           5848 generate_wa_me_link.ts                                               
-a----          5/1/2026   9:52 PM           2585 index.ts                                                             
-a----         4/28/2026   8:14 PM          15835 join_decision_circle.ts                                              
-a----         4/11/2026  11:29 PM          10125 kill_switch.ts                                                       
-a----         4/12/2026   3:36 PM           6322 media_cost_monitor.ts                                                
-a----         4/28/2026  11:43 PM           5510 multi_tenant_audit.ts                                                
-a----         4/29/2026   5:36 PM           5696 phone_auth_quota_monitor.ts                                          
-a----         4/30/2026   3:47 PM           5226 provision_new_shop.ts                                                
-a----         4/12/2026   7:09 PM           7142 send_udhaar_reminder.ts                                              
-a----         4/28/2026   7:42 PM          17795 shop_deactivation_sweep.ts                                           
-a----         4/29/2026   5:00 PM           7172 trigger_marketing_rebuild.ts                                         
-a----          5/1/2026  10:22 PM          11403 update_message_preview.ts                                            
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1757ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$start=700;$end=820;$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge $start -and $i -le $end){ '"'{0,5}: {1}' -f "'$i,$_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 535ms:
  700:                             // applies it to a new payment.
  701:                             && request.resource.data.paymentMethod == null
  702:                             && request.resource.data.customerVpa == null)
  703:                          )
  704:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  705:                               // ProjectOperatorPatch fields
  706:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
  707:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
  708:                               'customerDisplayName', 'customerPhone', 'customerVpa',
  709:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
  710:                               'unreadCountForShopkeeper',
  711:                               // ProjectOperatorRevertPatch audit fields
  712:                               'revertedByUid', 'revertReason',
  713:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
  714:                               'updatedAt',
  715:                               // Phase 3 migration targets: voice-note preview written client-side
  716:                               'lastMessagePreview', 'lastMessageAt'
  717:                             ]))
  718:                       );
  719: 
  720:         // Customers can delete their own DRAFT projects (removing last item).
  721:         // Non-draft projects are never deleted (audit trail requirement).
  722:         allow delete: if isSignedIn()
  723:                       && resource.data.customerUid == request.auth.uid
  724:                       && resource.data.state == 'draft';
  725:       }
  726: 
  727:       // ---------------------------------------------------------------------
  728:       // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
  729:       // 1:1 chat per project (threadId == projectId).
  730:       // Metadata doc: participantUids, unread counts, last message preview.
  731:       // ---------------------------------------------------------------------
  732: 
  733:       match /chatThreads/{threadId} {
  734:         // Read: customer reads their own thread via customerUid match (works for
  735:         // anonymous users who have no shopId claim); operators read all threads
  736:         // in their shop via isShopOperator (which checks the shopId token claim).
  737:         // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
  738:         // able to read shop A's threads before this fix.
  739:         allow read: if isSignedIn()
  740:                     && (resource.data.customerUid == request.auth.uid
  741:                         || isShopOperator(shopId));
  742: 
  743:         // Create: thread owner must be the caller; cross-shop callers blocked.
  744:         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
  745:         allow create: if isSignedIn()
  746:                       && shopIdMatches(shopId)
  747:                       && shopIsWritable(shopId)
  748:                       && request.resource.data.customerUid == request.auth.uid
  749:                       && callerShopMatchesOrUnset(shopId);
  750: 
  751:         // Update: participants may update metadata fields only.
  752:         // shopId/customerUid/threadId are ownership fields â€” not in allowlist.
  753:         //
  754:         // Phase 7a r3 (Codex r3 #2): the allowlist now uses
  755:         // `unreadCountForShopkeeper` to match the canonical model field
  756:         // (chat_thread.dart:25) and the field that the Phase 7a CF
  757:         // increments. The previous form used `unreadCountForOperator`,
  758:         // which is a phantom field with no model attribute and no callers.
  759:         // Without this fix, the shopkeeper controller could not reset the
  760:         // counter via a rule-allowed update, so unread counts could only
  761:         // grow.
  762:         allow update: if isSignedIn()
  763:                       && shopIsWritable(shopId)
  764:                       && (resource.data.customerUid == request.auth.uid
  765:                           || isShopOperator(shopId))
  766:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  767:                            'unreadCountForCustomer', 'unreadCountForShopkeeper',
  768:                            'lastMessagePreview', 'lastMessageAt', 'updatedAt'
  769:                          ]);
  770: 
  771:         allow delete: if false;
  772: 
  773:         // -----------------------------------------------------------------
  774:         // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  775:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
  776:         // Messages are immutable after create â€” only readByUids can update.
  777:         // -----------------------------------------------------------------
  778: 
  779:         match /messages/{messageId} {
  780:           // Read: look up the parent thread's customerUid to allow the thread
  781:           // owner (including anonymous users who have no shopId claim) and
  782:           // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
  783:           allow read: if isSignedIn()
  784:                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  785:                           || isShopOperator(shopId));
  786: 
  787:           // Create: only the thread's customerUid or a shop operator may post.
  788:           // authorUid must match the caller. shopIsWritable prevents writes
  789:           // into deactivated shops. The get() on the parent thread verifies
  790:           // membership without a separate collection lookup.
  791:           allow create: if isSignedIn()
  792:                         && shopIsWritable(shopId)
  793:                         && request.resource.data.authorUid == request.auth.uid
  794:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  795:                             || isShopOperator(shopId));
  796: 
  797:           // Update: ONLY readByUids (read-tracking). Caller must be the thread
  798:           // owner or a shop operator â€” same membership check as create.
  799:           allow update: if isSignedIn()
  800:                         && shopIsWritable(shopId)
  801:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  802:                             || isShopOperator(shopId))
  803:                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
  804: 
  805:           // Messages are immutable â€” never delete.
  806:           allow delete: if false;
  807:         }
  808:       }
  809: 
  810:       // ---------------------------------------------------------------------
  811:       // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
  812:       // Customer profile doc created during anonymous auth, upgraded on
  813:       // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
  814:       // ---------------------------------------------------------------------
  815: 
  816:       match /customers/{customerId} {
  817:         // Read: self (customer reads own doc) OR operator (for customer info
  818:         // display in project detail, memory, etc.).
  819:         allow read: if isSignedIn()
  820:                     && (request.auth.uid == customerId

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart -TotalCount 160; Select-String -Path packages/lib_core/lib/src/**/*.dart -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" -CaseSensitive | Select-Object -First 80 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 486ms:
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
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:22:     DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:23:     String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:24:     @Default(0) int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:25:     @Default(0) int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:30:   DateTime? get lastMessageAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:31:   String? get lastMessagePreview => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:32:   int get unreadCountForCustomer => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:33:   int get unreadCountForShopkeeper => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:59:       DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:60:       String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:61:       int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:62:       int unreadCountForShopkeeper});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:87:     Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:88:     Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:89:     Object? unreadCountForCustomer = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:90:     Object? unreadCountForShopkeeper = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:121:       lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:122:           ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:123:           : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:125:       lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:126:           ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:127:           : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:129:       unreadCountForCustomer: null == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:130:           ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:131:           : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:133:       unreadCountForShopkeeper: null == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:134:           ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:135:           : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:157:       DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:158:       String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:159:       int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:160:       int unreadCountForShopkeeper});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:183:     Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:184:     Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:185:     Object? unreadCountForCustomer = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:186:     Object? unreadCountForShopkeeper = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:217:       lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:218:           ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:219:           : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:221:       lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:222:           ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:223:           : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:225:       unreadCountForCustomer: null == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:226:           ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:227:           : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:229:       unreadCountForShopkeeper: null == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:230:           ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:231:           : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:248:       this.lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:249:       this.lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:250:       this.unreadCountForCustomer = 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:251:       this.unreadCountForShopkeeper = 0})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:278:   final DateTime? lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:280:   final String? lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:283:   final int unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:286:   final int unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:290:     return 'ChatThread(threadId: $threadId, shopId: $shopId, projectId: $projectId, customerUid: $customerUid, customerDisplayName: $customerDisplayName, participantUids: $participantUids, createdAt: $createdAt, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, unreadCountForCustomer: $unreadCountForCustomer, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:311:             (identical(other.lastMessageAt, lastMessageAt) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:312:                 other.lastMessageAt == lastMessageAt) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:313:             (identical(other.lastMessagePreview, lastMessagePreview) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:314:                 other.lastMessagePreview == lastMessagePreview) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:315:             (identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:316:                 other.unreadCountForCustomer == unreadCountForCustomer) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:318:                     other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:319:                 other.unreadCountForShopkeeper == unreadCountForShopkeeper));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:333:       lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:334:       lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:335:       unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:336:       unreadCountForShopkeeper);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:363:       final DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:364:       final String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:365:       final int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:366:       final int unreadCountForShopkeeper}) = _$ChatThreadImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:386:   DateTime? get lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:388:   String? get lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:390:   int get unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:392:   int get unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:20:       lastMessageAt: json['lastMessageAt'] == null
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:22:           : DateTime.parse(json['lastMessageAt'] as String),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:23:       lastMessagePreview: json['lastMessagePreview'] as String?,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 6066ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:15: //   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:131: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:132: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:153: const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:59: 'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_list_screen.dart:54: 'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_list_screen.dart:203: if (project.lastMessagePreview != null) ...[
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_list_screen.dart:206: project.lastMessagePreview!,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:287: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:288: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:258: // B1.7 AC #6: update Project lastMessagePreview.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:261: // lastMessagePreview/lastMessageAt are in the operator firestore.rules
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:269: 'lastMessagePreview': '🎤 आवाज़ नोट',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:270: 'lastMessageAt': FieldValue.serverTimestamp(),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:49: 'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:363: if (project.lastMessagePreview != null) ...[
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:366: project.lastMessagePreview!,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:42: 'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:22: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:23: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:24: @Default(0) int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:25: @Default(0) int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:30: DateTime? get lastMessageAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:31: String? get lastMessagePreview => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:32: int get unreadCountForCustomer => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:33: int get unreadCountForShopkeeper => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:59: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:60: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:61: int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:62: int unreadCountForShopkeeper});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:87: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:88: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:89: Object? unreadCountForCustomer = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:90: Object? unreadCountForShopkeeper = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:121: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:122: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:123: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:125: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:126: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:127: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:129: unreadCountForCustomer: null == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:130: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:131: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:133: unreadCountForShopkeeper: null == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:134: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:135: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:157: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:158: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:159: int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:160: int unreadCountForShopkeeper});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:183: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:184: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:185: Object? unreadCountForCustomer = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:186: Object? unreadCountForShopkeeper = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:217: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:218: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:219: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:221: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:222: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:223: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:225: unreadCountForCustomer: null == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:226: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:227: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:229: unreadCountForShopkeeper: null == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:230: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:231: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:248: this.lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:249: this.lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:250: this.unreadCountForCustomer = 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:251: this.unreadCountForShopkeeper = 0})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:278: final DateTime? lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:280: final String? lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:283: final int unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:286: final int unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:290: return 'ChatThread(threadId: $threadId, shopId: $shopId, projectId: $projectId, customerUid: $customerUid, customerDisplayName: $customerDisplayName, participantUids: $participantUids, createdAt: $createdAt, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, unreadCountForCustomer: $unreadCountForCustomer, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:311: (identical(other.lastMessageAt, lastMessageAt) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:312: other.lastMessageAt == lastMessageAt) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:313: (identical(other.lastMessagePreview, lastMessagePreview) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:314: other.lastMessagePreview == lastMessagePreview) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:315: (identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:316: other.unreadCountForCustomer == unreadCountForCustomer) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:318: other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:319: other.unreadCountForShopkeeper == unreadCountForShopkeeper));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:333: lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:334: lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:335: unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:336: unreadCountForShopkeeper);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:363: final DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:364: final String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:365: final int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:366: final int unreadCountForShopkeeper}) = _$ChatThreadImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:386: DateTime? get lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:388: String? get lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:390: int get unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:392: int get unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:20: lastMessageAt: json['lastMessageAt'] == null
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:22: : DateTime.parse(json['lastMessageAt'] as String),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:23: lastMessagePreview: json['lastMessagePreview'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:24: unreadCountForCustomer:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:25: (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:26: unreadCountForShopkeeper:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:27: (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:39: 'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:40: 'lastMessagePreview': instance.lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:41: 'unreadCountForCustomer': instance.unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:42: 'unreadCountForShopkeeper': instance.unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:5: //   - Participant (customer) patches: unreadCountForCustomer only
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:6: //   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:7: //   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:20: int? unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:27: if (unreadCountForCustomer != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:28: out['unreadCountForCustomer'] = unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:37: int? unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:45: if (unreadCountForShopkeeper != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:46: out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:56: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:57: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:64: if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:65: if (lastMessagePreview != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:66: out['lastMessagePreview'] = lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:19: int? get unreadCountForCustomer => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:35: $Res call({int? unreadCountForCustomer});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:54: Object? unreadCountForCustomer = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:57: unreadCountForCustomer: freezed == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:58: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:59: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:74: $Res call({int? unreadCountForCustomer});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:92: Object? unreadCountForCustomer = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:95: unreadCountForCustomer: freezed == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:96: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:97: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:106: const _$ChatThreadParticipantPatchImpl({this.unreadCountForCustomer})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:110: final int? unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:114: return 'ChatThreadParticipantPatch(unreadCountForCustomer: $unreadCountForCustomer)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:122: (identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:123: other.unreadCountForCustomer == unreadCountForCustomer));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:127: int get hashCode => Object.hash(runtimeType, unreadCountForCustomer);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:141: {final int? unreadCountForCustomer}) = _$ChatThreadParticipantPatchImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:145: int? get unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:157: int? get unreadCountForShopkeeper => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:173: $Res call({int? unreadCountForShopkeeper, List<String>? participantUids});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:192: Object? unreadCountForShopkeeper = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:196: unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:197: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:198: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:217: $Res call({int? unreadCountForShopkeeper, List<String>? participantUids});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:235: Object? unreadCountForShopkeeper = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:239: unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:240: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:241: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:255: {this.unreadCountForShopkeeper, final List<String>? participantUids})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:260: final int? unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:273: return 'ChatThreadOperatorPatch(unreadCountForShopkeeper: $unreadCountForShopkeeper, participantUids: $participantUids)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:282: other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:283: other.unreadCountForShopkeeper == unreadCountForShopkeeper) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:289: int get hashCode => Object.hash(runtimeType, unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:304: {final int? unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:309: int? get unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:323: DateTime? get lastMessageAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:324: String? get lastMessagePreview => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:339: $Res call({DateTime? lastMessageAt, String? lastMessagePreview});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:358: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:359: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:362: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:363: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:364: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:366: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:367: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:368: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:383: $Res call({DateTime? lastMessageAt, String? lastMessagePreview});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:400: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:401: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:404: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:405: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:406: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:408: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:409: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:410: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:420: {this.lastMessageAt, this.lastMessagePreview})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:424: final DateTime? lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:426: final String? lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:430: return 'ChatThreadSystemPatch(lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:438: (identical(other.lastMessageAt, lastMessageAt) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:439: other.lastMessageAt == lastMessageAt) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:440: (identical(other.lastMessagePreview, lastMessagePreview) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:441: other.lastMessagePreview == lastMessagePreview));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:446: Object.hash(runtimeType, lastMessageAt, lastMessagePreview);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:460: {final DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:461: final String? lastMessagePreview}) = _$ChatThreadSystemPatchImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:465: DateTime? get lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:467: String? get lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:48: ///   Customer-owned: `occasion`, `unreadCountForCustomer`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:53: ///                   `unreadCountForShopkeeper`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:54: ///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:76: @Default(0) int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:119: @Default(0) int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:125: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:129: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:34: int get unreadCountForCustomer =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:75: int get unreadCountForShopkeeper =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:79: String? get lastMessagePreview => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:83: DateTime? get lastMessageAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:110: int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:125: int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:126: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:127: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:152: Object? unreadCountForCustomer = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:167: Object? unreadCountForShopkeeper = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:168: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:169: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:194: unreadCountForCustomer: null == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:195: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:196: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:254: unreadCountForShopkeeper: null == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:255: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:256: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:258: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:259: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:260: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:262: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:263: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:264: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:291: int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:306: int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:307: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:308: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:331: Object? unreadCountForCustomer = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:346: Object? unreadCountForShopkeeper = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:347: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:348: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:373: unreadCountForCustomer: null == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:374: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:375: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:433: unreadCountForShopkeeper: null == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:434: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:435: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:437: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:438: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:439: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:441: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:442: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:443: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:466: this.unreadCountForCustomer = 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:481: this.unreadCountForShopkeeper = 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:482: this.lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:483: this.lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:510: final int unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:578: final int unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:583: final String? lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:588: final DateTime? lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:599: return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:616: (identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:617: other.unreadCountForCustomer == unreadCountForCustomer) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:645: other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:646: other.unreadCountForShopkeeper == unreadCountForShopkeeper) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:647: (identical(other.lastMessagePreview, lastMessagePreview) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:648: other.lastMessagePreview == lastMessagePreview) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:649: (identical(other.lastMessageAt, lastMessageAt) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:650: other.lastMessageAt == lastMessageAt) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:666: unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:681: unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:682: lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:683: lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:711: final int unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:726: final int unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:727: final String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:728: final DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:751: int get unreadCountForCustomer; // ---- Operator-owned fields (SAD §9 partition) ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:806: int get unreadCountForShopkeeper; // ---- System-owned fields (Cloud Function writes only) ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:810: String? get lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:815: DateTime? get lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:16: unreadCountForCustomer:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:17: (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:45: unreadCountForShopkeeper:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:46: (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:47: lastMessagePreview: json['lastMessagePreview'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:48: lastMessageAt: json['lastMessageAt'] == null
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:50: : DateTime.parse(json['lastMessageAt'] as String),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:64: 'unreadCountForCustomer': instance.unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:79: 'unreadCountForShopkeeper': instance.unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:80: 'lastMessagePreview': instance.lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:81: 'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:40: /// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:41: /// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:52: int? unreadCountForCustomer,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:61: if (unreadCountForCustomer != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:62: out['unreadCountForCustomer'] = unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:235: int? unreadCountForShopkeeper,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:262: if (unreadCountForShopkeeper != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:263: out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:373: /// All three fields maintain monotonic invariants — `lastMessageAt` uses
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:378: String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:379: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:387: if (lastMessagePreview != null) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:388: out['lastMessagePreview'] = lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:390: if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:26: int? get unreadCountForCustomer => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:41: $Res call({String? occasion, int? unreadCountForCustomer});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:61: Object? unreadCountForCustomer = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:68: unreadCountForCustomer: freezed == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:69: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:70: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:84: $Res call({String? occasion, int? unreadCountForCustomer});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:101: Object? unreadCountForCustomer = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:108: unreadCountForCustomer: freezed == unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:109: ? _value.unreadCountForCustomer
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:110: : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:119: const _$ProjectCustomerPatchImpl({this.occasion, this.unreadCountForCustomer})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:131: final int? unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:135: return 'ProjectCustomerPatch(occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:145: (identical(other.unreadCountForCustomer, unreadCountForCustomer) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:146: other.unreadCountForCustomer == unreadCountForCustomer));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:151: Object.hash(runtimeType, occasion, unreadCountForCustomer);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:167: final int? unreadCountForCustomer}) = _$ProjectCustomerPatchImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:179: int? get unreadCountForCustomer;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:806: int? get unreadCountForShopkeeper => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:836: int? unreadCountForShopkeeper});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:869: Object? unreadCountForShopkeeper = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:928: unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:929: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:930: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:959: int? unreadCountForShopkeeper});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:989: Object? unreadCountForShopkeeper = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1048: unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1049: ? _value.unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1050: : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1074: this.unreadCountForShopkeeper})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1118: final int? unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1122: return 'ProjectOperatorPatch(state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1157: other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1158: other.unreadCountForShopkeeper == unreadCountForShopkeeper));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1178: unreadCountForShopkeeper);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1207: final int? unreadCountForShopkeeper}) = _$ProjectOperatorPatchImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1242: int? get unreadCountForShopkeeper;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1629: String? get lastMessagePreview => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1630: DateTime? get lastMessageAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1647: {String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1648: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1667: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1668: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1672: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1673: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1674: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1676: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1677: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1678: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1697: {String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1698: DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1715: Object? lastMessagePreview = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1716: Object? lastMessageAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1720: lastMessagePreview: freezed == lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1721: ? _value.lastMessagePreview
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1722: : lastMessagePreview // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1724: lastMessageAt: freezed == lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1725: ? _value.lastMessageAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1726: : lastMessageAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1740: {this.lastMessagePreview, this.lastMessageAt, this.updatedAt})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1744: final String? lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1746: final DateTime? lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1752: return 'ProjectSystemPatch(lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1760: (identical(other.lastMessagePreview, lastMessagePreview) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1761: other.lastMessagePreview == lastMessagePreview) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1762: (identical(other.lastMessageAt, lastMessageAt) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1763: other.lastMessageAt == lastMessageAt) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1770: Object.hash(runtimeType, lastMessagePreview, lastMessageAt, updatedAt);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1784: {final String? lastMessagePreview,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1785: final DateTime? lastMessageAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1790: String? get lastMessagePreview;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1792: DateTime? get lastMessageAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:568: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:569: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26: ChatThreadParticipantPatch(unreadCountForCustomer: 0);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33: //   unreadCountForShopkeeper: 5,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:38: //   lastMessagePreview: 'oops',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:56: // const illegalSystemPatch = ProjectSystemPatch(lastMessagePreview: 'oops');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:52: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:53: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:259: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:260: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:199: unreadCountForCustomer: 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:202: expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:207: expect(map.keys, isNot(contains('lastMessageAt')));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:224: expect(map.keys, isNot(contains('lastMessageAt')));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:230: lastMessagePreview: 'hello',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:231: lastMessageAt: now,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:234: expect(map.keys, containsAll(['lastMessagePreview', 'lastMessageAt']));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:370: unreadCountForCustomer: 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$paths=@('"'apps/customer_app/lib/features/chat/chat_controller.dart','apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart','packages/lib_core/lib/src/repositories/project_repo.dart','packages/lib_core/lib/src/models/project.dart','packages/lib_core/lib/src/models/message.dart','packages/lib_core/lib/src/models/chat_message.dart'); foreach("'$p in $paths){ if(Test-Path $p){ Write-Host '"'---' "'$p; Get-Content $p -TotalCount 350 }}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 553ms:
--- apps/customer_app/lib/features/chat/chat_controller.dart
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
--- apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
// =============================================================================
// ShopkeeperChatScreen â€” wraps lib_core ChatScreen for shopkeeper ops app.
//
// Per S4.8:
//   AC #1: Text input + voice note button (voice deferred to B1.7)
//   AC #2: Messages sent as authorRole: "bhaiya"
//   AC #4: Price proposal sending UI (bottom sheet)
//   AC #5: Operator name appears next to messages
//
// This screen also wires the "propose price" button that opens a
// bottom sheet for selecting a line item and entering a proposed price.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import 'package:shopkeeper_app/features/auth/auth_controller.dart';
import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
import 'package:shopkeeper_app/features/orders/project_detail_screen.dart';
import 'package:shopkeeper_app/features/voice/voice_recorder_widget.dart';
import 'package:shopkeeper_app/main.dart';

/// Shopkeeper-side chat screen.
class ShopkeeperChatScreen extends ConsumerWidget {
  const ShopkeeperChatScreen({
    super.key,
    required this.projectId,
  });

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = const AppStringsHi();
    final chatAsync = ref.watch(shopkeeperChatControllerProvider(projectId));
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return Scaffold(
        backgroundColor: YugmaColors.background,
        body: Center(
          child: Text(strings.opsAppNotAuthorized,
              style: TextStyle(fontFamily: YugmaFonts.devaBody)),
        ),
      );
    }

    // Generate order suffix.
    final orderSuffix = projectId.length >= 3
        ? projectId.substring(projectId.length - 3).toUpperCase()
        : projectId.toUpperCase();
    final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);

    return chatAsync.when(
      loading: () => Scaffold(
        backgroundColor: YugmaColors.background,
        appBar: AppBar(
          backgroundColor: YugmaColors.primary,
          foregroundColor: YugmaColors.textOnPrimary,
          title: Text(threadTitle,
              style: TextStyle(fontFamily: YugmaFonts.devaBody)),
        ),
        body: Center(
          child: CircularProgressIndicator(color: YugmaColors.primary),
        ),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: YugmaColors.background,
        body: Center(child: Text(err.toString())),
      ),
      data: (chatState) {
        final deliveryStatuses = <String, MessageDeliveryStatus>{};
        for (final msg in chatState.messages) {
          deliveryStatuses[msg.messageId] =
              chatState.pendingMessageIds.contains(msg.messageId)
                  ? MessageDeliveryStatus.pending
                  : MessageDeliveryStatus.delivered;
        }

        return Scaffold(
          backgroundColor: YugmaColors.background,
          body: Column(
            children: [
              // Chat screen takes most of the space
              Expanded(
                child: ChatScreen(
                  threadTitle: threadTitle,
                  strings: strings,
                  currentUserUid: currentUser.uid,
                  messages: chatState.messages,
                  deliveryStatuses: deliveryStatuses,
                  isLoadingOlder: chatState.isLoadingOlder,
                  onSendText: (text) {
                    ref
                        .read(shopkeeperChatControllerProvider(projectId)
                            .notifier)
                        .sendText(text);
                  },
                  onBack: () => context.pop(),
                ),
              ),
              // "Propose price" button bar
              _ProposePriceBar(
                projectId: projectId,
                strings: strings,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bottom bar with "propose price" button.
class _ProposePriceBar extends ConsumerWidget {
  const _ProposePriceBar({
    required this.projectId,
    required this.strings,
  });

  final String projectId;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: YugmaColors.surface,
        border: Border(top: BorderSide(color: YugmaColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: YugmaSpacing.s4,
        vertical: YugmaSpacing.s2,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // B1.7 AC #1: voice note button, always visible
            SizedBox(
              height: YugmaSpacing.s12,
              child: OutlinedButton.icon(
                onPressed: () => _showVoiceRecorder(context, ref),
                icon: const Icon(Icons.mic, size: 20),
                label: const Text('ðŸŽ¤'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: YugmaColors.primary,
                  side: BorderSide(color: YugmaColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(YugmaRadius.md),
                  ),
                ),
              ),
            ),
            const SizedBox(width: YugmaSpacing.s2),
            // Propose price button
            Expanded(
              child: SizedBox(
                height: YugmaSpacing.s12,
                child: OutlinedButton.icon(
                  onPressed: () => _showProposePriceSheet(context, ref),
                  icon: const Icon(Icons.local_offer_outlined, size: 20),
                  label: Text(strings.proposePriceButton),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: YugmaColors.accent,
                    side: BorderSide(color: YugmaColors.accent),
                    textStyle: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontSize: YugmaTypeScale.body,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// B1.7 AC #1â€“6: open voice recorder, upload, create Message + VoiceNote doc.
  void _showVoiceRecorder(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: YugmaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YugmaRadius.lg),
        ),
      ),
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
--- packages/lib_core/lib/src/repositories/project_repo.dart
// =============================================================================
// ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
//
// Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes
// partition-scoped typed write methods â€” there is no generic
// `updateProject(Map<String, dynamic>)` method. Static analysis enforces
// that nowhere in the codebase does a Firestore `.update({...})` call target
// the `projects` path.
//
// Typed partition-write methods:
//   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   â€” customer_app
//   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   â€” shopkeeper_app
//   3. applySystemPatch(projectId, ProjectSystemPatch)       â€” Cloud Functions
//
// Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
//   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)
//      â€” the one customer cross-partition mutation: draft â†’ cancelled.
//      Gated by a security rule on `resource.data.state == 'draft'`.
//      Wrapped in a Firestore transaction that re-verifies server-side.
//
// **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly
// three write methods". The spirit of the rule is "no generic Map-based
// update method that defeats partition enforcement" â€” and that spirit is
// fully preserved here (every method takes a typed patch, no Maps). The
// 4th method covers the explicit PRD edge case #1 and is itself typed.
// The count discrepancy is acknowledged as a Sprint 2.1 code-review
// clarification â€” see queued PRD patch note to bump AC #2 wording from
// "exactly three" to "exactly three partition writes + one typed
// cross-partition cancel for edge case #1".
//
// Partition enforcement:
//   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch
//   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
//   Cloud Functions import only ProjectSystemPatch
//
// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/line_item.dart';
import '../models/project.dart';
import '../models/project_patch.dart';
import '../services/read_budget_meter.dart';
import '../shop_id_provider.dart';

/// Exceptions thrown when a patch violates a runtime invariant that the type
/// system couldn't catch (e.g. transaction failure, cross-partition attempt
/// from a reflection-based code path, forbidden state transition).
class ProjectRepoException implements Exception {
  const ProjectRepoException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'ProjectRepoException($code): $message';
}

/// The Project repository.
///
/// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The
/// `shopId` is resolved from the provider at every write so there is no
/// risk of a repository instance leaking between tenants in the test suite.
class ProjectRepo {
  ProjectRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
    ReadBudgetMeter? meter,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider,
        _meter = meter;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  final ReadBudgetMeter? _meter;
  static final Logger _log = Logger('ProjectRepo');

  CollectionReference<Map<String, dynamic>> _projectsCollection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('projects');

  /// Read a single Project document.
  Future<Project?> getById(String projectId) async {
    _meter?.trackRead();
    final snap = await _projectsCollection().doc(projectId).get();
    if (!snap.exists) return null;
    return Project.fromJson(<String, dynamic>{
      ...snap.data()!,
      'projectId': projectId,
    });
  }

  /// Stream a Project document for reactive reads.
  Stream<Project?> watchById(String projectId) =>
      _projectsCollection().doc(projectId).snapshots().map((snap) {
        if (!snap.exists) return null;
        return Project.fromJson(<String, dynamic>{
          ...snap.data()!,
          'projectId': projectId,
        });
      });

  // ---------------------------------------------------------------------------
  // The three â€” and only three â€” write methods.
  // ---------------------------------------------------------------------------

  /// Customer-owned field writes. Called only from `customer_app`.
  Future<void> applyCustomerPatch(
    String projectId,
    ProjectCustomerPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) {
      _log.fine(
          'applyCustomerPatch(projectId=$projectId) with empty patch â€” skipping');
      return;
    }
    map['updatedAt'] = FieldValue.serverTimestamp();
    await _projectsCollection()
        .doc(projectId)
        .set(map, SetOptions(merge: true));
    _log.info(
        'customer patch applied: projectId=$projectId fields=${map.keys.toList()}');
  }

  /// Operator-owned field writes. Called only from `shopkeeper_app`.
  Future<void> applyOperatorPatch(
    String projectId,
    ProjectOperatorPatch patch,
  ) async {
    // Phase 3 (2026-04-30): state-transitions to `paid` and `closed` must go
    // through the typed transactional patches that enforce Triple Zero
    // atomically. The generic patch is for non-money state moves (e.g.
    // paid â†’ delivering), customer-info fields, the revert path, and the
    // Phase 2 transitional last-message-preview write.
    if (patch.state == ProjectState.paid ||
        patch.state == ProjectState.closed) {
      throw ProjectRepoException(
        'use-typed-method',
        'state=${patch.state!.name} requires '
            'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
      );
    }
    // Phase 3: settlement fields can only be written atomically by the
    // typed mark-paid / close transactions. Catching them here closes the
    // attack vector where a generic patch silently sets paidAt or
    // amountReceivedByShop without the matching state move + Triple Zero
    // re-check. The typed methods build their Firestore maps directly via
    // txn.set(...), so they bypass this guard by construction.
    if (patch.amountReceivedByShop != null ||
        patch.paidAt != null ||
        patch.closedAt != null ||
        patch.paymentMethod != null) {
      throw const ProjectRepoException(
        'use-typed-method',
        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
            'paymentMethod) require applyOperatorMarkPaidPatch / '
            'applyOperatorClosePatch',
      );
    }
    final map = patch.toFirestoreMap();
    if (map.isEmpty) {
      _log.fine(
          'applyOperatorPatch(projectId=$projectId) with empty patch â€” skipping');
      return;
    }
    map['updatedAt'] = FieldValue.serverTimestamp();
    await _projectsCollection()
        .doc(projectId)
        .set(map, SetOptions(merge: true));
    _log.info(
        'operator patch applied: projectId=$projectId fields=${map.keys.toList()}');
  }

  /// System-owned field writes. Called only from Cloud Functions.
  Future<void> applySystemPatch(
    String projectId,
    ProjectSystemPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    map['updatedAt'] = FieldValue.serverTimestamp();
    await _projectsCollection()
        .doc(projectId)
        .set(map, SetOptions(merge: true));
  }

  /// Operator's typed payment confirmation. Phase 3 (2026-04-30): the only
  /// repo path that can move a project to `paid`. Atomically writes
  /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
  /// paymentMethod=arg.
  ///
  /// Throws ProjectRepoException with codes:
  ///   - 'not-found': project does not exist
  ///   - 'invalid-state-transition': source state â‰  committed/awaiting_verification
  ///   - 'invalid-payment-method': method not in {cash, upi, cod, bank_transfer}
  ///   - 'zero-amount': totalAmount â‰¤ 0
  Future<void> applyOperatorMarkPaidPatch(
    String projectId,
    ProjectOperatorMarkPaidPatch patch,
  ) async {
    if (!patch.hasValidMethod) {
      throw ProjectRepoException(
        'invalid-payment-method',
        'paymentMethod=${patch.paymentMethod} is not in '
            '{cash, upi, cod, bank_transfer}',
      );
    }
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException(
          'not-found',
          'Project does not exist',
        );
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      if (currentState != 'committed' &&
          currentState != 'awaiting_verification') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot mark paid in state $currentState â€” '
              'only committed or awaiting_verification allowed',
        );
      }
      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
      if (totalAmount <= 0) {
        throw ProjectRepoException(
          'zero-amount',
          'Cannot mark paid with totalAmount=$totalAmount',
        );
      }
      final map = patch.toFirestoreMap(totalAmount: totalAmount);
      map['paidAt'] = FieldValue.serverTimestamp();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('operator mark-paid: projectId=$projectId '
        'method=${patch.paymentMethod}');
  }

  /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
  /// Triple Zero invariant transactionally before writing closedAt. Replaces
  /// the generic applyOperatorPatch(state: closed) callsite.
  ///
  /// Throws ProjectRepoException with codes:
  ///   - 'not-found': project does not exist
  ///   - 'invalid-state-transition': source state â‰  paid/delivering
  ///   - 'triple-zero-violation': amountReceivedByShop â‰  totalAmount
  Future<void> applyOperatorClosePatch(
    String projectId,
    ProjectOperatorClosePatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      if (currentState != 'paid' && currentState != 'delivering') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot close in state $currentState â€” '
              'only paid or delivering allowed',
        );
      }
      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
      if (received != totalAmount) {
        throw ProjectRepoException(
          'triple-zero-violation',
          'Cannot close: amountReceivedByShop ($received) '
              '!= totalAmount ($totalAmount)',
        );
      }
      final map = patch.toFirestoreMap();
      map['closedAt'] = FieldValue.serverTimestamp();
      // Back-fill deliveredAt if the operator closed a paid (not delivering)
      // project â€” i.e. the customer picked up at the shop without a
      // separate delivery leg.
      if (data['deliveredAt'] == null) {
        map['deliveredAt'] = FieldValue.serverTimestamp();
      }
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('operator close: projectId=$projectId');
  }

  /// Operator's typed revert: any reachable post-draft state â†’ draft.
  ///
  /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
  /// revertReason} via applyOperatorPatch" path with a transactional method
  /// that nulls every downstream timestamp + the Triple Zero field, and
  /// writes a best-effort audit row to
  /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
  /// transaction as the project state change.
  ///
  /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
  /// authoritative. A cooperating operator using this method produces both
  /// writes atomically. A hostile operator reaching the Firestore REST API
  /// directly can write the project state change without writing the audit
  /// row â€” security rules cannot force creation of a sibling document.
  /// Append-only protections (`update, delete: if false` on the history
  /// collection) make tampering with existing rows impossible. If
  /// authoritative audit is required, plan a Firestore-trigger Cloud
  /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
  ///
  /// Throws [ProjectRepoException] with codes:
  ///   - 'not-found': project does not exist
  ///   - 'invalid-state-transition': source state is already draft
  Future<void> applyOperatorRevertPatch(
    String projectId,
    ProjectOperatorRevertPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    final auditRef = _firestore
        .collection('shops')
        .doc(_shopIdProvider.shopId)
        .collection('system')
        .doc('project_reverts')
        .collection('history')
        .doc();

    String? previousState;
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      // Codex Phase 6 r1 #1: enumerate revertable source states explicitly.
      // `cancelled` is terminal â€” no outgoing transition in the state
      // machine â€” and must not be silently resurrected via revert. `draft`
      // is the target state; reverting from draft is a no-op.
      const revertableSourceStates = <String>{
        'negotiating',
        'committed',
        'paid',
        'delivering',
        'closed',
        'awaiting_verification',
      };
      if (!revertableSourceStates.contains(currentState)) {
--- packages/lib_core/lib/src/models/project.dart
// =============================================================================
// Project â€” Freezed model for /shops/{shopId}/projects/{projectId}.
//
// Schema per SAD v1.0.4 Â§5, Project section, with Â§9 v1.0.4 field-partition
// table annotations. Every field is tagged with its partition owner in the
// doc comment so the sealed-union patches in `project_patch.dart` stay in
// sync without drift.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

import 'line_item.dart';

part 'project.freezed.dart';
part 'project.g.dart';

/// Project state machine â€” owned by operator (cannot be written by customer
/// except for the special `draft â†’ cancelled` transition, gated by rule).
enum ProjectState {
  @JsonValue('draft')
  draft,

  @JsonValue('negotiating')
  negotiating,

  @JsonValue('committed')
  committed,

  @JsonValue('paid')
  paid,

  @JsonValue('delivering')
  delivering,

  @JsonValue('closed')
  closed,

  @JsonValue('awaiting_verification')
  awaitingVerification,

  @JsonValue('cancelled')
  cancelled,
}

/// The Project document.
///
/// Field partition (SAD Â§9 v1.0.4):
///   Customer-owned: `occasion`, `unreadCountForCustomer`
///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,
///                   `closedAt`, `customerDisplayName`, `customerPhone`,
///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
///                   `unreadCountForShopkeeper`
///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
///                   (Cloud Function writes only)
///
/// Enforcement is at compile-time via the three sealed-union patch classes
/// in `project_patch.dart`. Repository methods accept ONLY typed patches,
/// never `Map<String, dynamic>`. See PRD Standing Rule 11.
@freezed
class Project with _$Project {
  const factory Project({
    // ---- Identity ----
    required String projectId,
    required String shopId,
    required String customerId,
    required String customerUid,

    // ---- Customer-owned fields (SAD Â§9 partition) ----

    /// Customer-owned. Set at Project creation, immutable thereafter.
    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.
    String? occasion,

    /// Customer-owned. Reset to 0 on open by the customer.
    @Default(0) int unreadCountForCustomer,

    // ---- Operator-owned fields (SAD Â§9 partition) ----

    /// Operator-owned. State machine transitions are gated by security rules
    /// (special-cased `draft â†’ cancelled` by customer is allowed via
    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
    @Default(ProjectState.draft) ProjectState state,

    /// Operator-owned. Negotiated total in INR (paise omitted for v1 â€”
    /// almirah prices are round rupees at this scale).
    @Default(0) int totalAmount,

    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**
    /// must equal `totalAmount` at the `paid` state. Customer cannot write.
    /// Enforced at CI by cross-tenant integrity test.
    @Default(0) int amountReceivedByShop,

    /// Operator-owned. Denormalized line items for offline reads.
    @Default(<LineItem>[]) List<LineItem> lineItems,

    /// Operator-owned. Set when customer enters phone OTP at commit.
    DateTime? committedAt,
    DateTime? paidAt,
    DateTime? deliveredAt,
    DateTime? closedAt,

    /// Operator-owned. Read from customer_memory or UPI intent return.
    String? customerDisplayName,
    String? customerPhone,
    String? customerVpa,

    /// Operator-owned. Links to the Pariwar pillar (feature-flagged).
    String? decisionCircleId,

    /// Operator-owned. Payment method chosen by customer at checkout.
    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
    String? paymentMethod,

    /// Operator-owned. Links to the ADR-010 accounting mirror.
    String? udhaarLedgerId,

    /// Operator-owned. Reset to 0 on open by any operator.
    @Default(0) int unreadCountForShopkeeper,

    // ---- System-owned fields (Cloud Function writes only) ----

    /// System-owned. Short preview of the most recent chat message for
    /// Project list rendering without an extra read.
    String? lastMessagePreview,

    /// System-owned. Monotonically advances via transactional get + set in
    /// the new-message Cloud Function (SAD Â§9 invariant #3).
    DateTime? lastMessageAt,

    /// System-owned. Server timestamp on every write regardless of actor.
    DateTime? updatedAt,

    // ---- Timestamps (immutable after create) ----
    required DateTime createdAt,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  const Project._();

  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
  /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).
  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
}
--- packages/lib_core/lib/src/models/message.dart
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 230 -and $i -le 360){'"'{0,5}: {1}' -f "'$i,$_}}; $p2='"'apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart'; if(Test-Path "'$p2){ Write-Host '"'---controller'; "'$i=0; Get-Content $p2 | ForEach-Object { $i++; if($i -le 350){'"'{0,5}: {1}' -f "'$i,$_}}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 479ms:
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
  281:               ScaffoldMessenger.of(context).showSnackBar(
  282:                 SnackBar(content: Text(e.toString())),
  283:               );
  284:             }
  285:           }
  286:         },
  287:       ),
  288:     );
  289:   }
  290: 
  291:   void _showProposePriceSheet(BuildContext context, WidgetRef ref) {
  292:     final projectAsync = ref.read(projectDetailProvider(projectId));
  293:     final project = projectAsync.valueOrNull;
  294:     if (project == null || project.lineItems.isEmpty) return;
  295: 
  296:     showModalBottomSheet<void>(
  297:       context: context,
  298:       isScrollControlled: true,
  299:       builder: (sheetContext) {
  300:         return _PriceProposalSheet(
  301:           lineItems: project.lineItems,
  302:           strings: strings,
  303:           onSend: (lineItemId, price) {
  304:             // CR #4: safe lookup â€” line item may have been removed concurrently.
  305:             final lineItem = project.lineItems
  306:                 .where((li) => li.lineItemId == lineItemId)
  307:                 .firstOrNull;
  308:             if (lineItem == null) return;
  309:             ref
  310:                 .read(shopkeeperChatControllerProvider(projectId).notifier)
  311:                 .sendPriceProposal(
  312:                   lineItemId: lineItemId,
  313:                   proposedPrice: price,
  314:                   skuName: lineItem.skuName,
  315:                 );
  316:             Navigator.of(sheetContext).pop();
  317:             ScaffoldMessenger.of(context).showSnackBar(
  318:               SnackBar(content: Text(strings.proposalSentConfirmation)),
  319:             );
  320:           },
  321:         );
  322:       },
  323:     );
  324:   }
  325: }
  326: 
  327: /// Bottom sheet for selecting a line item and entering a proposed price.
  328: class _PriceProposalSheet extends StatefulWidget {
  329:   const _PriceProposalSheet({
  330:     required this.lineItems,
  331:     required this.strings,
  332:     required this.onSend,
  333:   });
  334: 
  335:   final List<LineItem> lineItems;
  336:   final AppStrings strings;
  337:   final void Function(String lineItemId, int price) onSend;
  338: 
  339:   @override
  340:   State<_PriceProposalSheet> createState() => _PriceProposalSheetState();
  341: }
  342: 
  343: class _PriceProposalSheetState extends State<_PriceProposalSheet> {
  344:   String? _selectedLineItemId;
  345:   final _priceController = TextEditingController();
  346: 
  347:   @override
  348:   void initState() {
  349:     super.initState();
  350:     // CR #3: rebuild on text changes so _canSend updates the button state.
  351:     _priceController.addListener(() => setState(() {}));
  352:   }
  353: 
  354:   @override
  355:   void dispose() {
  356:     _priceController.dispose();
  357:     super.dispose();
  358:   }
  359: 
  360:   @override
---controller
    1: // =============================================================================
    2: // ShopkeeperChatController â€” Riverpod controller for shopkeeper-side chat.
    3: //
    4: // Per S4.8:
    5: //   AC #1: Chat screen with text input + voice note button (voice deferred)
    6: //   AC #2: Text messages sent as authorRole: "bhaiya" (or beta/munshi)
    7: //   AC #4: Price proposal sending for a specific line item
    8: //
    9: // Per Standing Rule 11:
   10: //   - ChatThread writes via ChatThreadOperatorPatch ONLY
   11: //   - Message documents written directly (immutable after create per SAD Â§6)
   12: // =============================================================================
   13: 
   14: import 'dart:async';
   15: 
   16: import 'package:cloud_firestore/cloud_firestore.dart';
   17: import 'package:flutter_riverpod/flutter_riverpod.dart';
   18: import 'package:lib_core/lib_core.dart';
   19: import 'package:logging/logging.dart';
   20: 
   21: import 'package:shopkeeper_app/features/auth/role_gate.dart';
   22: import 'package:shopkeeper_app/main.dart';
   23: 
   24: /// State for the shopkeeper chat screen.
   25: class ShopkeeperChatState {
   26:   const ShopkeeperChatState({
   27:     required this.messages,
   28:     required this.pendingMessageIds,
   29:     this.isLoadingOlder = false,
   30:     this.hasOlderMessages = true,
   31:   });
   32: 
   33:   final List<Message> messages;
   34:   final Set<String> pendingMessageIds;
   35:   final bool isLoadingOlder;
   36:   final bool hasOlderMessages;
   37: 
   38:   ShopkeeperChatState copyWith({
   39:     List<Message>? messages,
   40:     Set<String>? pendingMessageIds,
   41:     bool? isLoadingOlder,
   42:     bool? hasOlderMessages,
   43:   }) {
   44:     return ShopkeeperChatState(
   45:       messages: messages ?? this.messages,
   46:       pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
   47:       isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
   48:       hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
   49:     );
   50:   }
   51: }
   52: 
   53: /// Family provider â€” one controller per projectId.
   54: final shopkeeperChatControllerProvider = AsyncNotifierProvider.autoDispose
   55:     .family<ShopkeeperChatController, ShopkeeperChatState, String>(
   56:   ShopkeeperChatController.new,
   57: );
   58: 
   59: class ShopkeeperChatController
   60:     extends AutoDisposeFamilyAsyncNotifier<ShopkeeperChatState, String> {
   61:   static final Logger _log = Logger('ShopkeeperChatController');
   62:   StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;
   63: 
   64:   String get _projectId => arg;
   65: 
   66:   /// Map operator role to message author role.
   67:   /// Falls back to bhaiya if operator data is unavailable (defensive).
   68:   MessageAuthorRole get _authorRole {
   69:     final op = ref.read(currentOperatorProvider);
   70:     if (op == null) return MessageAuthorRole.bhaiya;
   71:     return switch (op.role) {
   72:       OperatorRole.bhaiya => MessageAuthorRole.bhaiya,
   73:       OperatorRole.beta => MessageAuthorRole.beta,
   74:       OperatorRole.munshi => MessageAuthorRole.munshi,
   75:     };
   76:   }
   77: 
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
  106: 
  107:   /// Send a text message as shopkeeper (bhaiya role).
  108:   Future<void> sendText(String text) async {
  109:     final current = state.valueOrNull;
  110:     if (current == null) return;
  111: 
  112:     final shopId = ref.read(shopIdProviderProvider).shopId;
  113:     final firestore = FirebaseFirestore.instance;
  114:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
  115:     final user = authProvider.currentUser;
  116:     if (user == null) return;
  117: 
  118:     final messageId = firestore.collection('_').doc().id;
  119:     final now = DateTime.now();
  120: 
  121:     // Optimistic message.
  122:     final optimistic = Message(
  123:       messageId: messageId,
  124:       shopId: shopId,
  125:       threadId: _projectId,
  126:       projectId: _projectId,
  127:       authorUid: user.uid,
  128:       authorRole: _authorRole,
  129:       type: MessageType.text,
  130:       sentAt: now,
  131:       textBody: text,
  132:     );
  133: 
  134:     state = AsyncData(current.copyWith(
  135:       messages: [...current.messages, optimistic],
  136:       pendingMessageIds: {...current.pendingMessageIds, messageId},
  137:     ));
  138: 
  139:     try {
  140:       await firestore
  141:           .collection('shops')
  142:           .doc(shopId)
  143:           .collection('chatThreads')
  144:           .doc(_projectId)
  145:           .collection('messages')
  146:           .doc(messageId)
  147:           .set({
  148:         'messageId': messageId,
  149:         'shopId': shopId,
  150:         'threadId': _projectId,
  151:         'projectId': _projectId,
  152:         'authorUid': user.uid,
  153:         'authorRole': _authorRoleString,
  154:         'type': 'text',
  155:         'sentAt': FieldValue.serverTimestamp(),
  156:         'textBody': text,
  157:         'readByUids': <String>[],
  158:       });
  159: 
  160:       final updated = state.valueOrNull;
  161:       if (updated != null) {
  162:         final newPending = Set<String>.from(updated.pendingMessageIds)
  163:           ..remove(messageId);
  164:         state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
  165:       }
  166:     } catch (e) {
  167:       _log.warning('sendText failed: $e');
  168:     }
  169:   }
  170: 
  171:   /// Send a price proposal for a specific line item (C3.3 AC #2 + S4.8 AC #4).
  172:   Future<void> sendPriceProposal({
  173:     required String lineItemId,
  174:     required int proposedPrice,
  175:     required String skuName,
  176:   }) async {
  177:     final current = state.valueOrNull;
  178:     if (current == null) return;
  179: 
  180:     final shopId = ref.read(shopIdProviderProvider).shopId;
  181:     final firestore = FirebaseFirestore.instance;
  182:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
  183:     final user = authProvider.currentUser;
  184:     if (user == null) return;
  185: 
  186:     final messageId = firestore.collection('_').doc().id;
  187:     final now = DateTime.now();
  188: 
  189:     final optimistic = Message(
  190:       messageId: messageId,
  191:       shopId: shopId,
  192:       threadId: _projectId,
  193:       projectId: _projectId,
  194:       authorUid: user.uid,
  195:       authorRole: _authorRole,
  196:       type: MessageType.priceProposal,
  197:       sentAt: now,
  198:       proposedPrice: proposedPrice,
  199:       lineItemId: lineItemId,
  200:     );
  201: 
  202:     state = AsyncData(current.copyWith(
  203:       messages: [...current.messages, optimistic],
  204:       pendingMessageIds: {...current.pendingMessageIds, messageId},
  205:     ));
  206: 
  207:     try {
  208:       await firestore
  209:           .collection('shops')
  210:           .doc(shopId)
  211:           .collection('chatThreads')
  212:           .doc(_projectId)
  213:           .collection('messages')
  214:           .doc(messageId)
  215:           .set({
  216:         'messageId': messageId,
  217:         'shopId': shopId,
  218:         'threadId': _projectId,
  219:         'projectId': _projectId,
  220:         'authorUid': user.uid,
  221:         'authorRole': _authorRoleString,
  222:         'type': 'price_proposal',
  223:         'sentAt': FieldValue.serverTimestamp(),
  224:         'proposedPrice': proposedPrice,
  225:         'lineItemId': lineItemId,
  226:         'readByUids': <String>[],
  227:       });
  228: 
  229:       final updated = state.valueOrNull;
  230:       if (updated != null) {
  231:         final newPending = Set<String>.from(updated.pendingMessageIds)
  232:           ..remove(messageId);
  233:         state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
  234:       }
  235:       _log.info(
  236:           'price proposal sent: lineItem=$lineItemId price=$proposedPrice');
  237:     } catch (e) {
  238:       _log.warning('sendPriceProposal failed: $e');
  239:     }
  240:   }
  241: 
  242:   // ---------------------------------------------------------------------------
  243:   // Private helpers
  244:   // ---------------------------------------------------------------------------
  245: 
  246:   Future<List<Message>> _fetchMessages(
  247:     FirebaseFirestore firestore,
  248:     String shopId,
  249:   ) async {
  250:     final snap = await firestore
  251:         .collection('shops')
  252:         .doc(shopId)
  253:         .collection('chatThreads')
  254:         .doc(_projectId)
  255:         .collection('messages')
  256:         .orderBy('sentAt', descending: true)
  257:         .limit(20)
  258:         .get();
  259: 
  260:     return snap.docs.map((doc) {
  261:       final raw = doc.data();
  262:       return Message.fromJson(<String, dynamic>{
  263:         ...raw,
  264:         'messageId': doc.id,
  265:         'sentAt': _normalizeTimestamp(raw['sentAt']),
  266:       });
  267:     }).toList()
  268:       ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  269:   }
  270: 
  271:   /// CR #1: normalize Firestore Timestamp â†’ ISO8601 for Freezed.
  272:   static Object? _normalizeTimestamp(Object? value) {
  273:     if (value == null) return null;
  274:     if (value is Timestamp) return value.toDate().toIso8601String();
  275:     if (value is DateTime) return value.toIso8601String();
  276:     return value;
  277:   }
  278: 
  279:   void _startMessageListener(
  280:     FirebaseFirestore firestore,
  281:     String shopId,
  282:   ) {
  283:     _messagesSub?.cancel();
  284:     _messagesSub = firestore
  285:         .collection('shops')
  286:         .doc(shopId)
  287:         .collection('chatThreads')
  288:         .doc(_projectId)
  289:         .collection('messages')
  290:         .orderBy('sentAt')
  291:         .limitToLast(20)
  292:         .snapshots()
  293:         .listen((snap) {
  294:       final messages = snap.docs.map((doc) {
  295:         final raw = doc.data();
  296:         return Message.fromJson(<String, dynamic>{
  297:           ...raw,
  298:           'messageId': doc.id,
  299:           'sentAt': _normalizeTimestamp(raw['sentAt']),
  300:         });
  301:       }).toList();
  302: 
  303:       final current = state.valueOrNull;
  304:       if (current == null) return;
  305: 
  306:       final confirmedIds = messages.map((m) => m.messageId).toSet();
  307:       final newPending = current.pendingMessageIds
  308:           .where((id) => !confirmedIds.contains(id))
  309:           .toSet();
  310:       final pendingMessages = current.messages
  311:           .where((m) => newPending.contains(m.messageId))
  312:           .toList();
  313: 
  314:       state = AsyncData(current.copyWith(
  315:         messages: [...messages, ...pendingMessages],
  316:         pendingMessageIds: newPending,
  317:       ));
  318:     });
  319:   }
  320: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/customer_app/lib/features/chat/chat_controller.dart'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 220 -and $i -le 360){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
  220:         'type': 'text',
  221:         'sentAt': FieldValue.serverTimestamp(),
  222:         'textBody': text,
  223:         'readByUids': <String>[],
  224:       });
  225: 
  226:       // Mark as delivered â€” remove from pending.
  227:       final updated = state.valueOrNull;
  228:       if (updated != null) {
  229:         final newPending = Set<String>.from(updated.pendingMessageIds)
  230:           ..remove(messageId);
  231:         state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
  232:       }
  233:     } catch (_) {
  234:       // On failure, the optimistic message stays with pending status.
  235:       // The real-time listener will eventually reconcile if the write
  236:       // succeeds on retry. For now, the clock icon remains visible.
  237:     }
  238:   }
  239: 
  240:   /// C3.3: Accept a price proposal.
  241:   ///
  242:   /// 1. Reads the proposal message to get proposedPrice + lineItemId
  243:   /// 2. Updates the target LineItem's finalPrice in the Project document
  244:   /// 3. Recomputes totalAmount atomically
  245:   /// 4. Sends a system message confirming acceptance
  246:   ///
  247:   /// The write to lineItems + totalAmount is a direct Firestore update
  248:   /// (same pattern as DraftController._updateDraftLineItems) â€” security rules
  249:   /// allow customer writes to these fields when state in ['draft', 'negotiating'].
  250:   ///
  251:   /// CR #1: wrapped in try/catch for error handling.
  252:   /// CR #2: double-tap guard via _acceptingProposal lock.
  253:   /// CR #6: system message uses AppStrings (locale-resolved) + INR formatting.
  254:   /// CR #8: invalidates draftControllerProvider after success.
  255:   /// CR #9: aborts if target lineItemId not found in project.
  256:   Future<void> acceptPriceProposal(String messageId) async {
  257:     // CR #2: prevent double-tap.
  258:     if (_acceptingProposal) return;
  259:     _acceptingProposal = true;
  260: 
  261:     try {
  262:       final current = state.valueOrNull;
  263:       if (current == null) return;
  264: 
  265:       // Find the proposal message.
  266:       final proposalMsg = current.messages
  267:           .where((m) => m.messageId == messageId && m.isPriceProposal)
  268:           .firstOrNull;
  269:       if (proposalMsg == null) return;
  270: 
  271:       final proposedPrice = proposalMsg.proposedPrice!;
  272:       final targetLineItemId = proposalMsg.lineItemId!;
  273: 
  274:       final shopId = ref.read(shopIdProviderProvider).shopId;
  275:       final firestore = FirebaseFirestore.instance;
  276:       final authProvider = ref.read(authProviderInstanceProvider);
  277:       final user = authProvider.currentUser;
  278:       if (user == null) return;
  279: 
  280:       final projectRef = firestore
  281:           .collection('shops')
  282:           .doc(shopId)
  283:           .collection('projects')
  284:           .doc(_projectId);
  285: 
  286:       // Atomic update: read line items, set finalPrice, recompute total.
  287:       var lineItemNotFound = false;
  288:       await firestore.runTransaction((txn) async {
  289:         final snap = await txn.get(projectRef);
  290:         if (!snap.exists) return;
  291: 
  292:         final data = snap.data()!;
  293:         final currentState = data['state'] as String?;
  294: 
  295:         // Only allow acceptance in draft or negotiating state.
  296:         if (currentState != 'draft' && currentState != 'negotiating') return;
  297: 
  298:         final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
  299:         final updatedItems = <Map<String, dynamic>>[];
  300:         String? skuName;
  301:         var totalAmount = 0;
  302:         var lineItemFound = false;
  303: 
  304:         for (final raw in rawItems) {
  305:           final item = Map<String, dynamic>.from(raw as Map);
  306:           if (item['lineItemId'] == targetLineItemId) {
  307:             item['finalPrice'] = proposedPrice;
  308:             skuName = item['skuName'] as String?;
  309:             lineItemFound = true;
  310:           }
  311:           // Recompute using finalPrice if set, otherwise unitPriceInr.
  312:           final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
  313:               (item['unitPriceInr'] as num?)?.toInt() ??
  314:               0;
  315:           final qty = (item['quantity'] as num?)?.toInt() ?? 1;
  316:           totalAmount += effectivePrice * qty;
  317:           updatedItems.add(item);
  318:         }
  319: 
  320:         // CR #9: abort if the target line item was not found (e.g., removed).
  321:         if (!lineItemFound) {
  322:           _log.warning(
  323:             'acceptPriceProposal: lineItemId=$targetLineItemId not found '
  324:             'in project=$_projectId â€” aborting',
  325:           );
  326:           lineItemNotFound = true;
  327:           return;
  328:         }
  329: 
  330:         txn.update(projectRef, {
  331:           'lineItems': updatedItems,
  332:           'totalAmount': totalAmount,
  333:           'state': 'negotiating',
  334:           'updatedAt': FieldValue.serverTimestamp(),
  335:         });
  336: 
  337:         // Send a system message confirming the acceptance (AC #6).
  338:         // CR #6: use locale-resolved string with INR formatting.
  339:         final sysMsgRef = firestore
  340:             .collection('shops')
  341:             .doc(shopId)
  342:             .collection('chatThreads')
  343:             .doc(_projectId)
  344:             .collection('messages')
  345:             .doc();
  346: 
  347:         txn.set(sysMsgRef, {
  348:           'messageId': sysMsgRef.id,
  349:           'shopId': shopId,
  350:           'threadId': _projectId,
  351:           'projectId': _projectId,
  352:           'authorUid': user.uid,
  353:           'authorRole': 'system',
  354:           'type': 'system',
  355:           'sentAt': FieldValue.serverTimestamp(),
  356:           // Hindi source-of-truth for system messages (persisted in Firestore,
  357:           // not locale-switched at render time).
  358:           'textBody':
  359:               'â‚¹${formatInr(proposedPrice)} à¤ªà¤° ${skuName ?? ''} à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†',
  360:           'readByUids': <String>[],

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/customer_app/lib/features/chat/chat_controller.dart'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 360 -and $i -le 460){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 420ms:
  360:           'readByUids': <String>[],
  361:         });
  362:       });
  363: 
  364:       // Surface error to UI if the line item was removed while proposal
  365:       // was pending (race condition between shopkeeper and customer).
  366:       if (lineItemNotFound) {
  367:         _log.warning('acceptPriceProposal: surfacing lineItemNotFound to UI');
  368:         throw Exception('lineItemNotFound:$targetLineItemId');
  369:       }
  370: 
  371:       // CR #8: invalidate draft controller so isAccepted updates.
  372:       ref.invalidate(draftControllerProvider);
  373: 
  374:       _log.info('price proposal accepted: messageId=$messageId');
  375:     } catch (e) {
  376:       // CR #1: log the error. The Accept button remains enabled so the user
  377:       // can retry. Emit a warning-level log for Crashlytics breadcrumbs.
  378:       _log.warning('acceptPriceProposal failed: $e');
  379:       Observability.crashlytics.log('acceptPriceProposal failed: $e');
  380:     } finally {
  381:       _acceptingProposal = false;
  382:     }
  383:   }
  384: 
  385:   /// Load older messages (pagination â€” infinite scroll upward).
  386:   Future<void> loadOlderMessages() async {
  387:     final current = state.valueOrNull;
  388:     if (current == null ||
  389:         current.isLoadingOlder ||
  390:         !current.hasOlderMessages) {
  391:       return;
  392:     }
  393: 
  394:     state = AsyncData(current.copyWith(isLoadingOlder: true));
  395: 
  396:     final shopId = ref.read(shopIdProviderProvider).shopId;
  397:     final firestore = FirebaseFirestore.instance;
  398: 
  399:     final oldestMessage =
  400:         current.messages.isNotEmpty ? current.messages.first : null;
  401: 
  402:     Query<Map<String, dynamic>> query = firestore
  403:         .collection('shops')
  404:         .doc(shopId)
  405:         .collection('chatThreads')
  406:         .doc(_projectId)
  407:         .collection('messages')
  408:         .orderBy('sentAt', descending: true)
  409:         .limit(20);
  410: 
  411:     if (oldestMessage != null) {
  412:       query = query.startAfter([oldestMessage.sentAt.toIso8601String()]);
  413:     }
  414: 
  415:     final snap = await query.get();
  416:     final olderMessages = snap.docs.map((doc) {
  417:       return Message.fromJson(<String, dynamic>{
  418:         ...doc.data(),
  419:         'messageId': doc.id,
  420:       });
  421:     }).toList()
  422:       ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  423: 
  424:     final merged = [...olderMessages, ...current.messages];
  425: 
  426:     state = AsyncData(current.copyWith(
  427:       messages: merged,
  428:       isLoadingOlder: false,
  429:       hasOlderMessages: snap.docs.length >= 20,
  430:     ));
  431:   }
  432: 
  433:   // ---------------------------------------------------------------------------
  434:   // Private helpers
  435:   // ---------------------------------------------------------------------------
  436: 
  437:   Future<List<Message>> _fetchMessages(
  438:     FirebaseFirestore firestore,
  439:     String shopId,
  440:   ) async {
  441:     final snap = await firestore
  442:         .collection('shops')
  443:         .doc(shopId)
  444:         .collection('chatThreads')
  445:         .doc(_projectId)
  446:         .collection('messages')
  447:         .orderBy('sentAt', descending: true)
  448:         .limit(20)
  449:         .get();
  450: 
  451:     final messages = snap.docs.map((doc) {
  452:       return Message.fromJson(<String, dynamic>{
  453:         ...doc.data(),
  454:         'messageId': doc.id,
  455:       });
  456:     }).toList()
  457:       ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  458: 
  459:     return messages;
  460:   }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForShopkeeper|unreadCountForCustomer" | Where-Object { $_.Path -notmatch '"'freezed|g\\.dart|models' } | ForEach-Object {\""'$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 5680ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:15: //   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:131: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:132: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:153: const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:287: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:288: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:568: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:569: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26: ChatThreadParticipantPatch(unreadCountForCustomer: 0);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33: //   unreadCountForShopkeeper: 5,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:52: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:53: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:259: 'unreadCountForCustomer': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:260: 'unreadCountForShopkeeper': 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:199: unreadCountForCustomer: 0,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:202: expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:370: unreadCountForCustomer: 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem functions -Force | Select-Object Name; Get-ChildItem functions -Recurse -Include jest.config.*,.eslintrc*,eslint.config.* | ForEach-Object {$_.FullName; Get-Content $_.FullName -TotalCount 200}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1455ms:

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
C:\Alok\Business Projects\Almira-Project\functions\node_modules\ajv\scripts\.eslintrc.yml
rules:
  no-console: 0
  no-empty: [2, allowEmptyCatch: true]
C:\Alok\Business Projects\Almira-Project\functions\node_modules\array-buffer-byte-length\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"DataView": false,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\array-includes\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": [2, { "min": 1, "max": 26 }],
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
				"ToObject",
				"ToIntegerOrInfinity",
				"ToLength",
				"SameValueZero",
				"RequireObjectCoercible",
			],
		}],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"max-lines-per-function": 0,
				"no-invalid-this": 1,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\array.prototype.findlastindex\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"array-bracket-newline": 0,
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
				"Call",
				"Get",
				"IsCallable",
				"LengthOfArrayLike",
				"RequireObjectCoercible",
				"ToBoolean",
				"ToObject",
				"ToString",
			],
		}],
		"no-magic-numbers": 0,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"func-name-matching": 0,
				"max-lines-per-function": 0,
				"no-invalid-this": 1,
				"strict": 1,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\array.prototype.flat\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": [2, {
			"capIsNewExceptions": [
				"ArraySpeciesCreate",
				"Call",
				"CreateDataPropertyOrThrow",
				"FlattenIntoArray",
				"Get",
				"HasProperty",
				"IsArray",
				"Set",
				"ToIntegerOrInfinity",
				"ToLength",
				"ToObject",
				"ToString",
			],
		}],
		"no-magic-numbers": 0,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"func-name-matching": 0,
				"max-params": 0,
				"no-invalid-this": [1],
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\array.prototype.flatmap\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": [2, {
			"capIsNewExceptions": [
				"ArraySpeciesCreate",
				"Call",
				"CreateDataPropertyOrThrow",
				"FlattenIntoArray",
				"Get",
				"HasProperty",
				"IsArray",
				"IsCallable",
				"Set",
				"ToLength",
				"ToObject",
				"ToString",
			]
		}],
		"no-magic-numbers": 0,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"no-invalid-this": [1],
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\arraybuffer.prototype.slice\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"max-params": 0,
		"max-statements": 0,
		"multiline-comment-style": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"IsSharedArrayBuffer",
				"ToIntegerOrInfinity",
				"GetIntrinsic",
				"IsDetachedBuffer",
				"SpeciesConstructor",
			],
		}],
	},

	"overrides": [
		{
			"files": "test/**",
			"globals": {
				"ArrayBuffer": false,
				"Uint8Array": false,
			},
			"rules": {
				"max-lines-per-function": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\async-function\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"overrides": [
		{
			"files": "./index.js",
			"extends": "@ljharb/eslint-config/node/8"
		},
		{
			"files": "./require.mjs",
			"extends": "@ljharb/eslint-config/node/16",
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\available-typed-arrays\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\body-parser\node_modules\debug\.eslintrc
{
  "env": {
    "browser": true,
    "node": true
  },
  "rules": {
    "no-console": 0,
    "no-empty": [1, { "allowEmptyCatch": true }]
  },
  "extends": "eslint:recommended"
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\call-bind\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
		"no-magic-numbers": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\call-bind-apply-helpers\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
		"no-extra-parens": 0,
		"no-magic-numbers": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\call-bound\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\data-view-buffer\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"DataView": false,
	},

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\data-view-byte-length\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"DataView": false,
	},

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\data-view-byte-offset\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"DataView": false,
	},

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\define-data-property\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"complexity": 0,
		"id-length": 0,
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"max-lines-per-function": "off",
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\define-properties\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": [2, { "min": 1, "max": 35 }],
		"max-params": [2, 4],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"max-lines-per-function": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\dunder-proto\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-abstract\eslint.config.mjs
import ljharb from '@ljharb/eslint-config/flat';
import ljharbNodeLatest from '@ljharb/eslint-config/flat/node/latest';
import ljharbTests from '@ljharb/eslint-config/flat/tests';

export default [
	{
		ignores: [
			'.nyc_output',
		],
	},
	...ljharb,
	{
		languageOptions: {
			globals: {
				DataView: false,
				Float16Array: false,
				Float32Array: false,
				Float64Array: false,
				Int8Array: false,
				Int16Array: false,
				Int32Array: false,
				Intl: false,
				Uint8Array: false,
				Uint8ClampedArray: false,
				Uint16Array: false,
				Uint32Array: false,
			},
		},
		rules: {
			'array-bracket-newline': 'off',
			complexity: 'off',
			eqeqeq: ['error', 'allow-null'],
			'func-name-matching': 'off',
			'id-length': ['error', { min: 1, max: 40 }],
			'max-lines-per-function': 'warn',
			'max-params': ['error', 5],
			'max-statements': 'warn',
			'max-statements-per-line': ['error', { max: 2 }],
			'multiline-comment-style': 'off',
			'new-cap': 'off',
			'no-extra-parens': 'warn',
			'no-implicit-coercion': ['error', {
				boolean: false,
				number: false,
				string: true,
			}],
			'no-magic-numbers': 'off',
			'sort-keys': 'off',
		},
	},
	{
		files: ['GetIntrinsic.js'],
		rules: {
			'max-statements': 'off',
		},
	},
	{
		files: ['operations/*'],
		rules: {
			'max-lines': 'off',
		},
	},
	...ljharbNodeLatest
		.filter((c) => !c.files?.some((f) => typeof f === 'function' || f === '**/*.mjs'))
		.map((c) => ({
			...c,
			files: [
				'operations/deltas.js',
				'operations/getOps.js',
				'operations/spackle.js',
				'operations/years.js',
			],
		})),
	{
		files: [
			'operations/deltas.js',
			'operations/getOps.js',
			'operations/spackle.js',
			'operations/years.js',
		],
		rules: {
			complexity: 'off',
			'func-style': 'off',
			'max-lines-per-function': 'off',
			'max-nested-callbacks': 'off',
			'max-statements': 'off',
			'no-magic-numbers': 'off',
			'no-throw-literal': 'off',
		},
	},
	...ljharbTests.map((c) => ({
		...c,
		files: ['test/**'],
	})),
	{
		files: ['test/**'],
		rules: {
			'max-len': 'off',
			'max-lines-per-function': 'off',
			'no-implicit-coercion': 'off',
			'no-invalid-this': 'warn',
			'prefer-promise-reject-errors': 'off',
		},
	},
	{
		files: [
			'*/Num*ToRawBytes.js',
			'*/RawBytesToNum*.js',
			'helpers/bytesAs*.js',
			'helpers/valueToFloat*.js',
		],
		rules: {
			'max-lines-per-function': 'off',
			'max-statements': 'off',
			'no-redeclare': 'warn',
			'operator-linebreak': ['error', 'before', {
				overrides: {
					'=': 'none',
				},
			}],
		},
	},
	{
		files: ['*/GetSubstitution.js'],
		rules: {
			'max-depth': 'off',
		},
	},
];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-define-property\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-errors\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-object-atoms\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"eqeqeq": ["error", "allow-null"],
		"id-length": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"RequireObjectCoercible",
				"ToObject",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-set-tostringtag\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-shim-unscopables\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"env": {
		"es6": true,
		"es2017": true,
		"es2020": true,
		"es2021": true,
		"es2022": true,
	},

	"rules": {
		"array-bracket-newline": 0,
		"complexity": 0,
		"eqeqeq": [2, "allow-null"],
		"func-name-matching": 0,
		"id-length": 0,
		"max-lines-per-function": [2, 80],
		"max-params": [2, 4],
		"max-statements": 0,
		"max-statements-per-line": [2, { "max": 2 }],
		"multiline-comment-style": 0,
		"no-magic-numbers": 0,
		"sort-keys": 0,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"new-cap": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\es-to-primitive\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
		"id-length": [2, { "min": 1, "max": 24, "properties": "never" }],
		"new-cap": [2, { "capIsNewExceptions": ["GetMethod"] }]
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"max-lines-per-function": 0,
			},
		}
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\express\node_modules\debug\.eslintrc
{
  "env": {
    "browser": true,
    "node": true
  },
  "rules": {
    "no-console": 0,
    "no-empty": [1, { "allowEmptyCatch": true }]
  },
  "extends": "eslint:recommended"
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\extend\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"complexity": [2, 20],
		"eqeqeq": [2, "allow-null"],
		"func-name-matching": [1],
		"max-depth": [1, 4],
		"max-statements": [2, 26],
		"no-extra-parens": [1],
		"no-magic-numbers": [0],
		"no-restricted-syntax": [2, "BreakStatement", "ContinueStatement", "DebuggerStatement", "LabeledStatement", "WithStatement"],
		"sort-keys": [0],
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\fast-json-stable-stringify\.eslintrc.yml
extends: eslint:recommended
env:
  node: true
  browser: true
rules:
  block-scoped-var: 2
  callback-return: 2
  dot-notation: 2
  indent: 2
  linebreak-style: [2, unix]
  new-cap: 2
  no-console: [2, allow: [warn, error]]
  no-else-return: 2
  no-eq-null: 2
  no-fallthrough: 2
  no-invalid-this: 2
  no-return-assign: 2
  no-shadow: 1
  no-trailing-spaces: 2
  no-use-before-define: [2, nofunc]
  quotes: [2, single, avoid-escape]
  semi: [2, always]
  strict: [2, global]
  valid-jsdoc: [2, requireReturn: false]
  no-control-regex: 0
  no-useless-escape: 2
C:\Alok\Business Projects\Almira-Project\functions\node_modules\finalhandler\node_modules\debug\.eslintrc
{
  "env": {
    "browser": true,
    "node": true
  },
  "rules": {
    "no-console": 0,
    "no-empty": [1, { "allowEmptyCatch": true }]
  },
  "extends": "eslint:recommended"
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\for-each\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"eqeqeq": [2, "allow-null"],
		"func-name-matching": 0,
		"func-style": 0,
		"indent": [2, 4],
		"max-nested-callbacks": [2, 3],
		"max-params": [2, 3],
		"max-statements": [2, 14],
		"no-extra-parens": 0,
		"no-invalid-this": 1,
		"no-restricted-syntax": [2, "BreakStatement", "ContinueStatement", "DebuggerStatement", "LabeledStatement", "WithStatement"],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"array-bracket-newline": 0,
				"array-element-newline": 0,
				"max-statements-per-line": 0,
				"no-magic-numbers": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\function-bind\test\.eslintrc
{
	"rules": {
		"array-bracket-newline": 0,
		"array-element-newline": 0,
		"max-statements-per-line": [2, { "max": 2 }],
		"no-invalid-this": 0,
		"no-magic-numbers": 0,
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\function-bind\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
		"indent": [2, 4],
		"no-new-func": [1],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"max-lines-per-function": 0,
				"strict": [0]
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\function.prototype.name\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"max-lines-per-function": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"HasOwnProperty",
				"IsCallable",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\functions-have-names\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": [2, "always"],
		"id-length": 1,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"func-name-matching": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\generator-function\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"overrides": [
		{
			"files": "./index.js",
			"extends": "@ljharb/eslint-config/node/8"
		},
		{
			"files": "./require.mjs",
			"extends": "@ljharb/eslint-config/node/16",
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\get-intrinsic\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"env": {
		"es6": true,
		"es2017": true,
		"es2020": true,
		"es2021": true,
		"es2022": true,
	},

	"globals": {
		"Float16Array": false,
	},

	"rules": {
		"array-bracket-newline": 0,
		"complexity": 0,
		"eqeqeq": [2, "allow-null"],
		"func-name-matching": 0,
		"id-length": 0,
		"max-lines": 0,
		"max-lines-per-function": [2, 90],
		"max-params": [2, 4],
		"max-statements": 0,
		"max-statements-per-line": [2, { "max": 2 }],
		"multiline-comment-style": 0,
		"no-magic-numbers": 0,
		"sort-keys": 0,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"new-cap": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\get-proto\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"sort-keys": "off",
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\get-symbol-description\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\globalthis\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"env": {
		"browser": true,
		"node": true,
	},

	"ignorePatterns": [
		"dist",
	],

	"rules": {
		"max-statements-per-line": [2, { "max": 2 }]
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\gopd\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-style": [2, "declaration"],
		"id-length": 0,
		"multiline-comment-style": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\handlebars\bin\.eslintrc.js
module.exports = {
  rules: {
    'no-console': 0,
    'no-var': 0
  }
};
C:\Alok\Business Projects\Almira-Project\functions\node_modules\handlebars\lib\.eslintrc.js
module.exports = {
  env: {
    // Handlebars should not use node or browser-specific APIs
    'shared-node-browser': true,
    node: false,
    browser: false
  }
};
C:\Alok\Business Projects\Almira-Project\functions\node_modules\has-bigints\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\has-property-descriptors\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": ["GetIntrinsic"],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\has-proto\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\has-symbols\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"max-statements-per-line": [2, { "max": 2 }],
		"no-magic-numbers": 0,
		"multiline-comment-style": 0,
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\has-tostringtag\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\hasown\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\internal-slot\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"max-params": [2, 3],
		"new-cap": [2, { "capIsNewExceptions": ["GetIntrinsic"] }],
		"no-magic-numbers": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-array-buffer\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"DataView": false,
	},

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-async-function\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"no-new-func": 1,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-bigint\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-boolean-object\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"overrides": [
		{
			"files": "test-corejs.js",
			"extends": "@ljharb/eslint-config/tests",
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-callable\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"max-statements-per-line": [2, { "max": 2 }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-core-module\.eslintrc
{
    "extends": "@ljharb",
    "root": true,
    "rules": {
		"func-style": 1,
    },
    "overrides": [
        {
            "files": "test/**",
            "rules": {
                "global-require": 0,
				"max-depth": 0,
                "max-lines-per-function": 0,
				"no-negated-condition": 0,
            },
        },
    ],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-data-view\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"DataView": false
	},

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-date-object\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		//"max-statements": [2, 12]
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-finalizationregistry\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-generator-function\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"no-new-func": 1,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-map\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-negative-zero\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"no-magic-numbers": 0
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-number-object\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
	},

	"overrides": [
		{
			"files": "test-core-js.js",
			"extends": "@ljharb/eslint-config/tests",
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-regex\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-style": 0,
		"id-length": [1],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-set\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-shared-array-buffer\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-string\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-name-matching": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-symbol\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"no-restricted-properties": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-typed-array\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"globalThis": false
	},

	"rules": {
		"max-statements-per-line": [2, { "max": 2 }]
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-weakmap\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-weakref\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\is-weakset\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\jest-resolve\node_modules\resolve\.eslintrc
{
    "root": true,

    "extends": "@ljharb",

    "rules": {
        "indent": [2, 4],
        "strict": 0,
        "complexity": 0,
        "consistent-return": 0,
        "curly": 0,
        "dot-notation": [2, { "allowKeywords": true }],
        "func-name-matching": 0,
        "func-style": 0,
        "global-require": 1,
        "id-length": [2, { "min": 1, "max": 40 }],
        "max-lines": [2, 360],
        "max-lines-per-function": 0,
        "max-nested-callbacks": 0,
        "max-params": 0,
        "max-statements-per-line": [2, { "max": 2 }],
        "max-statements": 0,
        "no-magic-numbers": 0,
        "no-shadow": 0,
        "no-use-before-define": 0,
        "sort-keys": 0,
    },
    "overrides": [
        {
            "files": "bin/**",
            "rules": {
                "no-process-exit": "off",
            },
        },
        {
            "files": "example/**",
            "rules": {
                "no-console": 0,
            },
        },
        {
            "files": "test/resolver/nested_symlinks/mylib/*.js",
            "rules": {
                "no-throw-literal": 0,
            },
        },
        {
            "files": "test/**",
            "parserOptions": {
                "ecmaVersion": 5,
                "allowReserved": false,
            },
            "rules": {
                "dot-notation": [2, { "allowPattern": "throws" }],
                "max-lines": 0,
                "max-lines-per-function": 0,
                "no-unused-vars": [2, { "vars": "all", "args": "none" }],
            },
        },
    ],

    "ignorePatterns": [
        "./test/resolver/malformed_package_json/package.json",
    ],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\jest-resolve\node_modules\resolve\eslint.config.mjs
import ljharb from '@ljharb/eslint-config/flat';

export default [
	...ljharb,
	{
		ignores: [
			'test/resolver/malformed_package_json/package.json',
			'test/list-exports/**',
		],
	},
	{
		rules: {
			'array-bracket-newline': 'off',
			complexity: 'off',
			'consistent-return': 'off',
			curly: 'off',
			'dot-notation': ['error', { allowKeywords: true }],
			'func-name-matching': 'off',
			'func-style': 'off',
			'global-require': 'warn',
			'id-length': ['error', { min: 1, max: 40 }],
			'max-depth': 'off',
			'max-lines-per-function': 'off',
			'max-lines': 'off',
			'max-nested-callbacks': 'off',
			'max-params': 'off',
			'max-statements-per-line': ['error', { max: 2 }],
			'max-statements': 'off',
			'multiline-comment-style': 'off',
			'no-magic-numbers': 'off',
			'no-shadow': 'off',
			'no-use-before-define': 'off',
			'sort-keys': 'off',
			strict: 'off',
		},
	},
	{
		files: ['**/*.js'],
		rules: {
			indent: ['error', 4],
		},
	},
	{
		files: ['bin/**'],
		rules: {
			'no-process-exit': 'off',
		},
	},
	{
		files: ['example/**'],
		rules: {
			'no-console': 'off',
		},
	},
	{
		files: ['test/resolver/nested_symlinks/mylib/*.js'],
		rules: {
			'no-throw-literal': 'off',
		},
	},
	{
		files: ['test/**'],
		languageOptions: {
			ecmaVersion: 5,
			parserOptions: {
				allowReserved: false,
			},
		},
		rules: {
			'dot-notation': ['error', { allowPattern: 'throws' }],
			'max-lines': 'off',
			'max-lines-per-function': 'off',
			'no-unused-vars': ['error', {
				vars: 'all',
				args: 'none',
				caughtErrors: 'none',
			}],
		},
	},
];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\json-schema-traverse\spec\.eslintrc.yml
parserOptions:
  ecmaVersion: 6
globals:
  beforeEach: false
  describe: false
  it: false
C:\Alok\Business Projects\Almira-Project\functions\node_modules\json-schema-traverse\.eslintrc.yml
extends: eslint:recommended
env:
  node: true
  browser: true
rules:
  block-scoped-var: 2
  complexity: [2, 13]
  curly: [2, multi-or-nest, consistent]
  dot-location: [2, property]
  dot-notation: 2
  indent: [2, 2, SwitchCase: 1]
  linebreak-style: [2, unix]
  new-cap: 2
  no-console: [2, allow: [warn, error]]
  no-else-return: 2
  no-eq-null: 2
  no-fallthrough: 2
  no-invalid-this: 2
  no-return-assign: 2
  no-shadow: 1
  no-trailing-spaces: 2
  no-use-before-define: [2, nofunc]
  quotes: [2, single, avoid-escape]
  semi: [2, always]
  strict: [2, global]
  valid-jsdoc: [2, requireReturn: false]
  no-control-regex: 0
C:\Alok\Business Projects\Almira-Project\functions\node_modules\math-intrinsics\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"eqeqeq": ["error", "allow-null"],
		"id-length": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"RequireObjectCoercible",
				"ToObject",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\minimist\.eslintrc
{
	"root": true,

	"extends": "@ljharb/eslint-config/node/0.4",

	"rules": {
		"array-element-newline": 0,
		"complexity": 0,
		"func-style": [2, "declaration"],
		"max-lines-per-function": 0,
		"max-nested-callbacks": 1,
		"max-statements-per-line": 1,
		"max-statements": 0,
		"multiline-comment-style": 0,
		"no-continue": 1,
		"no-param-reassign": 1,
		"no-restricted-syntax": 1,
		"object-curly-newline": 0,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"camelcase": 0,
			},
		},
	]
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\node-exports-info\eslint.config.mjs
import ljharbConfig from '@ljharb/eslint-config/flat';

export default [
	...ljharbConfig,
	{
		rules: {
			'func-name-matching': ['error', 'always'],
			'id-length': 'off',
			'multiline-comment-style': 'off',
			'no-magic-numbers': ['error', { ignore: [0, 1] }],
			'sort-keys': 'off',
		},
	},
];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object-inspect\.eslintrc
{
    "root": true,
    "extends": "@ljharb",
    "rules": {
        "complexity": 0,
        "func-style": [2, "declaration"],
        "indent": [2, 4],
        "max-lines": 1,
        "max-lines-per-function": 1,
        "max-params": [2, 4],
        "max-statements": 0,
        "max-statements-per-line": [2, { "max": 2 }],
        "no-magic-numbers": 0,
        "no-param-reassign": 1,
        "strict": 0, // TODO
    },
    "overrides": [
        {
            "files": ["test/**", "test-*", "example/**"],
            "extends": "@ljharb/eslint-config/tests",
            "rules": {
              "id-length": 0,
            },
        },
        {
            "files": ["example/**"],
            "rules": {
                "no-console": 0,
            },
        },
        {
            "files": ["test/browser/**"],
            "env": {
                "browser": true,
            },
        },
        {
            "files": ["test/bigint*"],
            "rules": {
                "new-cap": [2, { "capIsNewExceptions": ["BigInt"] }],
            },
        },
        {
            "files": "index.js",
            "globals": {
                "HTMLElement": false,
            },
            "rules": {
                "no-use-before-define": 1,
            },
        },
    ],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object-keys\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"complexity": [2, 23],
		"id-length": [2, { "min": 1, "max": 40 }],
		"max-params": [2, 3],
		"max-statements": [2, 23],
		"max-statements-per-line": [2, { "max": 2 }],
		"no-extra-parens": [1],
		"no-invalid-this": [1],
		"no-restricted-syntax": [2, "BreakStatement", "ContinueStatement", "LabeledStatement", "WithStatement"],
		"operator-linebreak": [2, "after"]
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.assign\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"ignorePatterns": ["dist/"],

	"rules": {
		"eqeqeq": [2, "allow-null"],
		"id-length": [2, { "min": 1, "max": 30 }],
		"max-statements": [2, 33],
		"max-statements-per-line": [2, { "max": 2 }],
		"no-magic-numbers": [1, { "ignore": [0] }],
		"no-restricted-syntax": [2, "BreakStatement", "ContinueStatement", "DebuggerStatement", "LabeledStatement", "WithStatement"],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"no-invalid-this": 1,
				"max-lines-per-function": 0,
				"max-statements-per-line": [2, { "max": 3 }],
				"no-magic-numbers": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.entries\test\.eslintrc
{
	"rules": {
		"array-bracket-newline": 0,
		"max-lines-per-function": 0,
		"max-nested-callbacks": [2, 3],
		"max-statements": [2, 12],
		"max-statements-per-line": [2, { "max": 3 }],
		"no-invalid-this": [1],
		"object-curly-newline": 0,
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.entries\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"new-cap": [2, { "capIsNewExceptions": ["RequireObjectCoercible"] }],
		"no-restricted-syntax": [2, "BreakStatement", "ContinueStatement", "DebuggerStatement", "LabeledStatement", "WithStatement"]
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.fromentries\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"AddEntriesFromIterable",
				"CreateDataPropertyOrThrow",
				"Get",
				"GetIterator",
				"IsArray",
				"IteratorStep",
				"IteratorClose",
				"IteratorValue",
				"ThrowCompletion",
				"ToPropertyKey",
				"Type",
				"RequireObjectCoercible",
			],
		}],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"no-invalid-this": 1,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.groupby\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"array-bracket-newline": "off",
		"id-length": "off",
		"max-lines-per-function": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"CreateDataPropertyOrThrow",
				"GroupBy",
				"OrdinaryObjectCreate",
			],
		}],
	},

	"overrides": [
		{
			"files": "aos/*.js",
			"rules": {
				"max-statements": "off",
			},
		},
		{
			"files": "test/tests.js",
			"rules": {
				"max-lines-per-function": "off",
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.values\test\.eslintrc
{
	"rules": {
		"array-bracket-newline": 0,
		"max-lines-per-function": 0,
		"max-nested-callbacks": [2, 3],
		"max-statements": [2, 12],
		"max-statements-per-line": [2, { "max": 2 }],
		"no-invalid-this": [1],
		"object-curly-newline": 0,
	}
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\object.values\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"new-cap": [2, { "capIsNewExceptions": ["RequireObjectCoercible"] }],
		"no-restricted-syntax": [2, "BreakStatement", "ContinueStatement", "DebuggerStatement", "LabeledStatement", "WithStatement"],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\own-keys\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"func-style": "off",
		"id-length": "off",
		"max-lines-per-function": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\possible-typed-array-names\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\qs\eslint.config.mjs
import ljharbConfig from '@ljharb/eslint-config/flat';

export default [
    {
        ignores: ['dist/'],
    },

    ...ljharbConfig,

    {
        rules: {
            complexity: 'off',
            'consistent-return': 'warn',
            'func-name-matching': 'off',
            'id-length': [
                'error',
                {
                    max: 25,
                    min: 1,
                    properties: 'never',
                },
            ],
            indent: ['error', 4],
            'max-lines': 'off',
            'max-lines-per-function': [
                'error',
                { max: 150 },
            ],
            'max-params': ['error', 18],
            'max-statements': ['error', 100],
            'multiline-comment-style': 'off',
            'no-continue': 'warn',
            'no-magic-numbers': 'off',
            'no-restricted-syntax': [
                'error',
                'BreakStatement',
                'DebuggerStatement',
                'ForInStatement',
                'LabeledStatement',
                'WithStatement',
            ],
        },
    },

    {
        files: ['test/**'],
        rules: {
            'function-paren-newline': 'off',
            'max-lines-per-function': 'off',
            'max-statements': 'off',
            'no-buffer-constructor': 'off',
            'no-extend-native': 'off',
            'no-throw-literal': 'off',
        },
    },
];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\reflect.getprototypeof\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"max-statements": [2, 25],
		"new-cap": [2, {
			"capIsNewExceptions": [
				"GetIntrinsic",
				"IsCallable",
				"Type",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\regexp.prototype.flags\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"eqeqeq": [2, "allow-null"],
		"id-length": 0,
		"no-invalid-this": "off",
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"max-lines-per-function": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\resolve\eslint.config.mjs
import ljharb from '@ljharb/eslint-config/flat';

export default [
	...ljharb,
	{
		ignores: [
			'test/resolver/malformed_package_json/package.json',
			'test/list-exports/**',
		],
	},
	{
		rules: {
			'array-bracket-newline': 'off',
			complexity: 'off',
			'consistent-return': 'off',
			curly: 'off',
			'dot-notation': ['error', { allowKeywords: true }],
			eqeqeq: ['error', 'allow-null'],
			'func-name-matching': 'off',
			'func-style': 'off',
			'global-require': 'warn',
			'id-length': ['error', { min: 1, max: 40 }],
			'max-depth': 'off',
			'max-lines-per-function': 'off',
			'max-lines': 'off',
			'max-nested-callbacks': 'off',
			'max-params': 'off',
			'max-statements-per-line': ['error', { max: 2 }],
			'max-statements': 'off',
			'multiline-comment-style': 'off',
			'no-extra-parens': 'off',
			'no-magic-numbers': 'off',
			'no-shadow': 'off',
			'no-use-before-define': 'off',
			'sort-keys': 'off',
			strict: 'off',
		},
	},
	{
		files: ['**/*.js'],
		rules: {
			indent: ['error', 4],
		},
	},
	{
		files: ['bin/**'],
		rules: {
			'no-process-exit': 'off',
		},
	},
	{
		files: ['example/**'],
		rules: {
			'no-console': 'off',
		},
	},
	{
		files: ['test/resolver/nested_symlinks/mylib/*.js'],
		rules: {
			'no-throw-literal': 'off',
		},
	},
	{
		files: ['test/**'],
		languageOptions: {
			ecmaVersion: 5,
			parserOptions: {
				allowReserved: false,
			},
		},
		rules: {
			'dot-notation': ['error', { allowPattern: 'throws' }],
			'max-lines': 'off',
			'max-lines-per-function': 'off',
			'no-unused-vars': ['error', {
				vars: 'all',
				args: 'none',
				caughtErrors: 'none',
			}],
		},
	},
];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\safe-array-concat\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"max-lines-per-function": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\safe-push-apply\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"max-lines-per-function": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\safe-regex-test\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": [2, { "capIsNewExceptions": ["GetIntrinsic"] }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\send\node_modules\debug\.eslintrc
{
  "env": {
    "browser": true,
    "node": true
  },
  "rules": {
    "no-console": 0,
    "no-empty": [1, { "allowEmptyCatch": true }]
  },
  "extends": "eslint:recommended"
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\set-function-length\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic"
			],
		}],
		"no-extra-parens": "off",
	},

	"overrides": [
		{
			"files": ["test/**/*.js"],
			"rules": {
				"id-length": "off",
				"max-lines-per-function": "off",
				"multiline-comment-style": "off",
				"no-empty-function": "off",
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\set-function-name\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"no-extra-parens": "off",
	},

	"overrides": [
		{
			"files": ["test/**/*.js"],
			"rules": {
				"id-length": "off",
				"multiline-comment-style": "off",
				"no-empty-function": "off",
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\set-proto\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"sort-keys": "off",
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\side-channel\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"max-lines-per-function": 0,
		"multiline-comment-style": 1,
		"new-cap": [2, { "capIsNewExceptions": ["GetIntrinsic"] }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\side-channel-list\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"max-lines-per-function": 0,
		"multiline-comment-style": 1,
		"new-cap": [2, { "capIsNewExceptions": ["GetIntrinsic"] }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\side-channel-map\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"max-lines-per-function": 0,
		"multiline-comment-style": 1,
		"new-cap": [2, { "capIsNewExceptions": ["GetIntrinsic"] }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\side-channel-weakmap\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"max-lines-per-function": 0,
		"multiline-comment-style": 1,
		"new-cap": [2, { "capIsNewExceptions": ["GetIntrinsic"] }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\stop-iteration-iterator\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"StopIteration": false,
	},

	"rules": {
		"func-name-matching": [2, "always"],
		"id-length": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\string.prototype.trim\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": 0,
		"new-cap": [2, {
			"capIsNewExceptions": [
				"RequireObjectCoercible",
				"ToString",
			],
		}],
		"no-invalid-this": 1,
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"id-length": 0,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\string.prototype.trimend\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"RequireObjectCoercible",
			],
		}],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"id-length": 0,
				"no-invalid-this": 1,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\string.prototype.trimstart\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"id-length": "off",
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"RequireObjectCoercible",
			],
		}],
	},

	"overrides": [
		{
			"files": "test/**",
			"rules": {
				"id-length": 0,
				"no-invalid-this": 1,
			},
		},
	],
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\supports-preserve-symlinks-flag\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"env": {
		"browser": true,
		"node": true,
	},

	"rules": {
		"id-length": "off",
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\typed-array-buffer\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"new-cap": ["error", {
			"capIsNewExceptions": [
				"GetIntrinsic",
			],
		}],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\typed-array-byte-length\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"globals": {
		"Uint8Array": false,
	},

	"rules": {
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\typed-array-byte-offset\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\typed-array-length\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"complexity": [2, 11],
		"max-statements": [2, 15],
		"new-cap": [2, { "capIsNewExceptions": ["IsCallable"] }],
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\unbox-primitive\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\which-boxed-primitive\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\which-builtin-type\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"complexity": 0,
		"eqeqeq": [2, "allow-null"],
		"func-name-matching": 0,
		"id-length": 0,
		"max-lines-per-function": 0,
		"max-statements": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\which-collection\.eslintrc
{
	"root": true,

	"extends": "@ljharb",
}
C:\Alok\Business Projects\Almira-Project\functions\node_modules\which-typed-array\.eslintrc
{
	"root": true,

	"extends": "@ljharb",

	"rules": {
		"max-statements-per-line": [2, { "max": 2 }],
		"no-extra-parens": 0,
	},
}
C:\Alok\Business Projects\Almira-Project\functions\eslint.config.js
// ESLint flat config for ESLint v9+.
// https://eslint.org/docs/latest/use/configure/configuration-files
//
// Replaces the legacy .eslintrc.js format.

const js = require('@eslint/js');
const tseslint = require('@typescript-eslint/eslint-plugin');
const tsparser = require('@typescript-eslint/parser');

module.exports = [
  {
    ignores: [
      'lib/**',
      'node_modules/**',
      '*.config.js',
      'eslint.config.js',
      'jest.config.js',
      'coverage/**',
    ],
  },
  js.configs.recommended,
  {
    files: ['src/**/*.ts', 'test/**/*.ts'],
    languageOptions: {
      parser: tsparser,
      parserOptions: {
        ecmaVersion: 2022,
        sourceType: 'module',
      },
      globals: {
        // Node 22 LTS environment
        Buffer: 'readonly',
        process: 'readonly',
        console: 'readonly',
        fetch: 'readonly',
        global: 'readonly',
        // Jest globals
        describe: 'readonly',
        test: 'readonly',
        expect: 'readonly',
        beforeEach: 'readonly',
        afterEach: 'readonly',
        beforeAll: 'readonly',
        afterAll: 'readonly',
        jest: 'readonly',
      },
    },
    plugins: {
      '@typescript-eslint': tseslint,
    },
    rules: {
      ...tseslint.configs.recommended.rules,
      'quotes': ['error', 'single', { avoidEscape: true }],
      'semi': ['error', 'always'],
      'no-console': 'off',
      '@typescript-eslint/no-unused-vars': [
        'error',
        { argsIgnorePattern: '^_', varsIgnorePattern: '^_' },
      ],
      '@typescript-eslint/no-explicit-any': 'warn',
      'no-unused-vars': 'off',
    },
  },
];
C:\Alok\Business Projects\Almira-Project\functions\jest.config.js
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



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2286ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/update_message_preview.test.ts
PASS test/hmac_join_token.test.ts
PASS test/join_decision_circle.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/provision_new_shop.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/kill_switch.test.ts
PASS test/aggregate_cost_attribution.test.ts

Test Suites: 8 passed, 8 total
Tests:       81 passed, 81 total
Snapshots:   0 total
Time:        1.249 s, estimated 2 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/src/*.ts -Pattern "region" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 449ms:
C:\Alok\Business Projects\Almira-Project\functions\src\aggregate_cost_attribution.ts:49: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:48: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:49: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\kill_switch.ts:40: //   - 2026-04-12 Firestore region migration: nam5 → asia-south1 (Mumbai). DB deleted + recreated, rules redeployed, I6.8 sanity-tested clean.
C:\Alok\Business Projects\Almira-Project\functions\src\kill_switch.ts:103: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\media_cost_monitor.ts:54: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\multi_tenant_audit.ts:51: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:45: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\provision_new_shop.ts:41: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\send_udhaar_reminder.ts:41: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:198: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\trigger_marketing_rebuild.ts:61: region: 'asia-south1',
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:267: region: 'asia-south1',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/lib/update_message_preview.js -TotalCount 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/lib/update_message_preview.js -Pattern "firebase-functions/v2/firestore|FirestoreEvent|QueryDocumentSnapshot|onDocumentCreated" -Context 0,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 456ms:

> functions\lib\update_message_preview.js:17:// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
  functions\lib\update_message_preview.js:18:// at-least-once. The preview field writes are last-write-wins — safe to
  functions\lib\update_message_preview.js:19:// retry. The unread-count increment is NOT idempotent — a retry will
> functions\lib\update_message_preview.js:105:const firestore_1 = require("firebase-functions/v2/firestore");
  functions\lib\update_message_preview.js:106:const v2_1 = require("firebase-functions/v2");
  functions\lib\update_message_preview.js:107:const PREVIEW_MAX_CHARS = 80;
> functions\lib\update_message_preview.js:274:exports.updateMessagePreview = (0, firestore_1.onDocumentCreated)({
  functions\lib\update_message_preview.js:275:    region: 'asia-south1',
  functions\lib\update_message_preview.js:276:    document: 
'shops/{shopId}/chatThreads/{threadId}/messages/{messageId}',



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge 1 -and $i -le 120){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
    1: rules_version = '2';
    2: 
    3: // =============================================================================
    4: // Yugma Dukaan â€” Firestore Security Rules
    5: // Per-shop scoping enforced on every read and write.
    6: // Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
    7: // against this file on every PR â€” see ADR-012, R9.
    8: //
    9: // Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
   10: // Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
   11: // =============================================================================
   12: 
   13: service cloud.firestore {
   14:   match /databases/{database}/documents {
   15: 
   16:     // -------------------------------------------------------------------------
   17:     // Helper functions
   18:     // -------------------------------------------------------------------------
   19: 
   20:     function isSignedIn() {
   21:       return request.auth != null;
   22:     }
   23: 
   24:     function isAnonymous() {
   25:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
   26:     }
   27: 
   28:     function isPhoneVerified() {
   29:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
   30:     }
   31: 
   32:     function isGoogleSignedIn() {
   33:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
   34:     }
   35: 
   36:     // Phase 5B: defensive read of the shopId custom claim.
   37:     //
   38:     // Firestore rules `Map.foo` member-access THROWS when the key is absent
   39:     // (per rules.Map docs); `Map.get('foo', default)` returns the default.
   40:     // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
   41:     // /projects create rule is documented as allowing them. Returning null
   42:     // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
   43:     // anonymous users instead of erroring and forcing the rule into deny.
   44:     // No behavior change for authenticated callers (operator + phone-OTP).
   45:     function callerShopId() {
   46:       return request.auth.token.get('shopId', null);
   47:     }
   48: 
   49:     function callerRole() {
   50:       return request.auth.token.role;
   51:     }
   52: 
   53:     // True when the caller's shopId claim matches the target shopId, OR the
   54:     // caller is a customer (anonymous OR phone-verified) without a shopId
   55:     // claim. Customers are the documented missing-claim path: only operators
   56:     // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
   57:     // provisionNewShop / signupNewOperator. Customers â€” both anonymous
   58:     // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
   59:     // they identify themselves via `customerUid == auth.uid` on the document
   60:     // itself, enforced by the per-collection rules above this layer.
   61:     //
   62:     // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
   63:     // gate the null-claim branch on isAnonymous(), closing the cross-tenant
   64:     // pollution path for non-anonymous-non-customer signed-in users.
   65:     //
   66:     // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
   67:     // without a claim. A returning customer who completed phone-OTP has
   68:     // sign_in_provider='phone' but still no shopId claim (no auth-flow
   69:     // code path issues one for customer UIDs); without this branch they
   70:     // were blocked from creating new drafts, chat threads, and decision
   71:     // circles. Google-signed callers without a shopId claim remain
   72:     // rejected â€” operators must have their claim provisioned before they
   73:     // reach a write rule.
   74:     function callerShopMatchesOrUnset(shopId) {
   75:       return callerShopId() == shopId
   76:           || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
   77:     }
   78: 
   79:     function isShopMember(shopId) {
   80:       return isSignedIn() && callerShopId() == shopId;
   81:     }
   82: 
   83:     function isShopOperator(shopId) {
   84:       return isShopMember(shopId) && isGoogleSignedIn() &&
   85:         (callerRole() == 'bhaiya'
   86:          || callerRole() == 'beta'
   87:          || callerRole() == 'munshi');
   88:     }
   89: 
   90:     // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
   91:     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
   92:     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
   93:     // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
   94:     // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
   95:     // with the same canonical names.
   96: 
   97:     function hasShopId(data) {
   98:       return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
   99:     }
  100: 
  101:     function shopIdMatches(shopId) {
  102:       return hasShopId(request.resource.data)
  103:           && request.resource.data.shopId == shopId;
  104:     }
  105: 
  106:     // App Check enforcement: callable Cloud Functions enforce it via
  107:     // `enforceAppCheck: true` in their onCall options (functions/src/
  108:     // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
  109:     // Storage, App Check enforcement must be toggled on in the Firebase
  110:     // Console (Project Settings â†’ App Check); the rule layer additionally
  111:     // gates writes via the shopId token claim issued through auth flows.
  112: 
  113:     // -------------------------------------------------------------------------
  114:     // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
  115:     // -------------------------------------------------------------------------
  116:     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
  117:     // Reads continue so customers/operators can access their data during the
  118:     // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
  119:     // mutations while the shop is not active, including scoped deletion at
  120:     // retention expiry. Every allow create/update/delete below AND-gates on

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "unreadCountForOperator" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:28:16.618942Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 74.2 seconds
Output:
C:\Alok\Business Projects\Almira-Project\firestore.rules:757: // increments. The previous form used `unreadCountForOperator`,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r1.md:2532: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:1226: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:2049: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:1399: firestore.rules:616:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:2119: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:914: 654	                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:2466: 135	          unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:976: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:2741: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:1071: 668:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:24919: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:26837: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:27283: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:1099: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:8981: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1165: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1816: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:3060: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1435: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1812: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:1594: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2144: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2971: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:3259: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:4700: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:2370: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3229: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3242: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:2547: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:3406: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4619: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4632: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r3.md:1011: 737:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:1855: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4554: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4567: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:422: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:1395: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:4013: 758:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:70: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:691: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:1103: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:10587: firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16024: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16142: 27: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:3940: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:4076: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem apps/shopkeeper_app/lib -Recurse -File | Select-String -Pattern 'unreadCountForShopkeeper|applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForOperator' | ForEach-Object { \"{0}:{1}: {2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:5572: 43: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6011: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6632: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:7044: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14698: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14774: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:120: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:1093: > firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:4882: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForShopkeeper|unreadCountForOperator|unreadCountForCustomer" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:6737: 55: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12734: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12745: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:51: +        // increments. The previous form used `unreadCountForOperator`,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:61: -                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:135: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:791: -          unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:811: -          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:818: +      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:829: -          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1038: 757:         // increments. The previous form used `unreadCountForOperator`,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1104: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart -TotalCount 160; Select-String -Path packages/lib_core/lib/src/**/*.dart -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" -CaseSensitive | Select-Object -First 80 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1218: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6147: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6315: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "unreadCountForOperator" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\enterprise-hardening-phase-1-security.md:144: Added `shopIsWritable(shopId)` and `affectedKeys().hasOnly(['unreadCountForCustomer', 'unreadCountForOperator', 'lastMessagePreview', 'lastMessageAt', 'updatedAt'])`.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34: > - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:190: The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:192: The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1419: * drafts mistakenly referenced unreadCountForOperator — that's a phantom
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1555: canonical model in chat_thread.dart:25. The stale unreadCountForOperator
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816: - [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
C:\Alok\Business Projects\Almira-Project\functions\lib\update_message_preview.js:56: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:55: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:1265: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1536: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
Select-String : The file C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\intermediates\intermediar
y_bundle\release\packageReleaseBundle\intermediary-bundle.aab cannot be read: Access to the path 'C:\Alok\Business Proj
ects\Almira-Project\apps\customer_app\build\app\intermediates\intermediary_bundle\release\packageReleaseBundle\intermed
iary-bundle.aab' is denied.
At line:2 char:32
+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
+                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 
Select-String : The file C:\Alok\Business 
Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html cannot be read: Access to the 
path 'C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html' is 
denied.
At line:2 char:32
+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
+                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 
Select-String : The file C:\Alok\Business 
Projects\Almira-Project\apps\shopkeeper_app\build\reports\problems\problems-report.html cannot be read: Access to the 
path 'C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\build\reports\problems\problems-report.html' is 
denied.
At line:2 char:32
+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
+                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 74177ms:
C:\Alok\Business Projects\Almira-Project\firestore.rules:757: // increments. The previous form used `unreadCountForOperator`,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r1.md:2532: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:1226: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:2049: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:1399: firestore.rules:616:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:2119: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:914: 654	                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:2466: 135	          unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:976: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:2741: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:1071: 668:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:24919: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:26837: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:27283: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:1099: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:8981: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1165: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1816: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:3060: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1435: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1812: 135:           unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:1594: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2144: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2971: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:3259: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:4700: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:2370: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3229: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3242: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:2547: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:3406: unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4619: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4632: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r3.md:1011: 737:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:1855: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4554: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4567: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:422: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:1395: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:4013: 758:                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:70: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:691: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:1103: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:10587: firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16024: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16142: 27: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:3940: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:4076: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem apps/shopkeeper_app/lib -Recurse -File | Select-String -Pattern 'unreadCountForShopkeeper|applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForOperator' | ForEach-Object { \"{0}:{1}: {2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:5572: 43: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6011: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6632: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:7044: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14698: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14774: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:120: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:1093: > firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:4882: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForShopkeeper|unreadCountForOperator|unreadCountForCustomer" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:6737: 55: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12734: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12745: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:51: +        // increments. The previous form used `unreadCountForOperator`,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:61: -                           'unreadCountForCustomer', 'unreadCountForOperator',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:135: +// of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:791: -          unreadCountForOperator: 1,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:811: -          .update({ unreadCountForOperator: 0 }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:818: +      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:829: -          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1038: 757:         // increments. The previous form used `unreadCountForOperator`,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1104: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart -TotalCount 160; Select-String -Path packages/lib_core/lib/src/**/*.dart -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" -CaseSensitive | Select-Object -First 80 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1218: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6147: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6315: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "unreadCountForOperator" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\enterprise-hardening-phase-1-security.md:144: Added `shopIsWritable(shopId)` and `affectedKeys().hasOnly(['unreadCountForCustomer', 'unreadCountForOperator', 'lastMessagePreview', 'lastMessageAt', 'updatedAt'])`.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34: > - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:190: The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:192: The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1419: * drafts mistakenly referenced unreadCountForOperator — that's a phantom
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1555: canonical model in chat_thread.dart:25. The stale unreadCountForOperator
C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816: - [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
C:\Alok\Business Projects\Almira-Project\functions\lib\update_message_preview.js:56: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:55: // of the rules included a phantom `unreadCountForOperator` field with no
C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:1265: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1536: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
Select-String : The file C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\intermediates\intermediar
y_bundle\release\packageReleaseBundle\intermediary-bundle.aab cannot be read: Access to the path 'C:\Alok\Business Proj
ects\Almira-Project\apps\customer_app\build\app\intermediates\intermediary_bundle\release\packageReleaseBundle\intermed
iary-bundle.aab' is denied.
At line:2 char:32
+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
+                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 
Select-String : The file C:\Alok\Business 
Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html cannot be read: Access to the 
path 'C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html' is 
denied.
At line:2 char:32
+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
+                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 
Select-String : The file C:\Alok\Business 
Projects\Almira-Project\apps\shopkeeper_app\build\reports\problems\problems-report.html cannot be read: Access to the 
path 'C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\build\reports\problems\problems-report.html' is 
denied.
At line:2 char:32
+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
+                   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern \"applyOperatorPatch\\(|ChatThreadOperatorPatch\\(|unreadCountForShopkeeper\" -Context 2,3 | ForEach-Object {\"--- "'$($_.Path):$($_.LineNumber)`n$($_.Context.PreContext -join "`n")`n$($_.Line)`n$($_.Context.PostContext -join "`n")"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2378ms:
--- C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:15
//
// Per P2.5 AC #4:
//   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
//   - These are system-owned fields — in v1 the Cloud Function handles them.
//     The controller writes the Message only; the Cloud Function triggers
//     on new messages to update the Project and ChatThread system fields.
--- C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:132
        'createdAt': FieldValue.serverTimestamp(),
        'unreadCountForCustomer': 0,
        'unreadCountForShopkeeper': 0,
      };
      await threadRef.set(threadData);
      thread = ChatThread(
--- C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:288
      'lineItems': items.map((e) => e.toJson()).toList(),
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
--- C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732
                // firestore.
                final projectRepo = ref.read(projectRepoProvider);
                await projectRepo.applyOperatorPatch(
                  project.projectId,
                  const ProjectOperatorPatch(state: ProjectState.delivering),
                );
--- C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463
      ),
    );
    await repo.applyOperatorPatch(
      ledgerId,
      UdhaarLedgerOperatorPatch(reminderCadenceDays: newCadence),
    );
--- C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292
                        ),
                      );
                      await repo.applyOperatorPatch(
                        ledger.ledgerId,
                        UdhaarLedgerOperatorPatch(
                          reminderOptInByBhaiya: value,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart:25
    String? lastMessagePreview,
    @Default(0) int unreadCountForCustomer,
    @Default(0) int unreadCountForShopkeeper,
  }) = _ChatThread;

  factory ChatThread.fromJson(Map<String, dynamic> json) =>
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:33
  String? get lastMessagePreview => throw _privateConstructorUsedError;
  int get unreadCountForCustomer => throw _privateConstructorUsedError;
  int get unreadCountForShopkeeper => throw _privateConstructorUsedError;

  /// Serializes this ChatThread to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:62
      String? lastMessagePreview,
      int unreadCountForCustomer,
      int unreadCountForShopkeeper});
}

/// @nodoc
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:90
    Object? lastMessagePreview = freezed,
    Object? unreadCountForCustomer = null,
    Object? unreadCountForShopkeeper = null,
  }) {
    return _then(_value.copyWith(
      threadId: null == threadId
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:133
          : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
              as int,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:134
              as int,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:135
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:160
      String? lastMessagePreview,
      int unreadCountForCustomer,
      int unreadCountForShopkeeper});
}

/// @nodoc
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:186
    Object? lastMessagePreview = freezed,
    Object? unreadCountForCustomer = null,
    Object? unreadCountForShopkeeper = null,
  }) {
    return _then(_$ChatThreadImpl(
      threadId: null == threadId
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:229
          : unreadCountForCustomer // ignore: cast_nullable_to_non_nullable
              as int,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:230
              as int,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
    ));
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:231
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:251
      this.lastMessagePreview,
      this.unreadCountForCustomer = 0,
      this.unreadCountForShopkeeper = 0})
      : _participantUids = participantUids;

  factory _$ChatThreadImpl.fromJson(Map<String, dynamic> json) =>
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:286
  @override
  @JsonKey()
  final int unreadCountForShopkeeper;

  @override
  String toString() {
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:290
  @override
  String toString() {
    return 'ChatThread(threadId: $threadId, shopId: $shopId, projectId: $projectId, customerUid: $customerUid, customerDisplayName: $customerDisplayName, participantUids: $participantUids, createdAt: $createdAt, lastMessageAt: $lastMessageAt, lastMessagePreview: $lastMessagePreview, unreadCountForCustomer: $unreadCountForCustomer, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  }

  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:318
                other.unreadCountForCustomer == unreadCountForCustomer) &&
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper));
  }

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:319
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:336
      lastMessagePreview,
      unreadCountForCustomer,
      unreadCountForShopkeeper);

  /// Create a copy of ChatThread
  /// with the given fields replaced by the non-null parameter values.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:366
      final String? lastMessagePreview,
      final int unreadCountForCustomer,
      final int unreadCountForShopkeeper}) = _$ChatThreadImpl;

  factory _ChatThread.fromJson(Map<String, dynamic> json) =
      _$ChatThreadImpl.fromJson;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart:392
  int get unreadCountForCustomer;
  @override
  int get unreadCountForShopkeeper;

  /// Create a copy of ChatThread
  /// with the given fields replaced by the non-null parameter values.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:26
      unreadCountForCustomer:
          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
      unreadCountForShopkeeper:
          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
    );

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:27
          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
      unreadCountForShopkeeper:
          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$ChatThreadImplToJson(_$ChatThreadImpl instance) =>
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart:42
      'lastMessagePreview': instance.lastMessagePreview,
      'unreadCountForCustomer': instance.unreadCountForCustomer,
      'unreadCountForShopkeeper': instance.unreadCountForShopkeeper,
    };
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:6
// Per PRD Standing Rule 11 and SAD §9, same shape as Project patches:
//   - Participant (customer) patches: unreadCountForCustomer only
//   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
//   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
//
// See `project_patch.dart` for the design rationale on why these are three
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:36
@freezed
class ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
  const factory ChatThreadOperatorPatch({
    int? unreadCountForShopkeeper,
    List<String>? participantUids,
  }) = _ChatThreadOperatorPatch;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:37
class ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
  const factory ChatThreadOperatorPatch({
    int? unreadCountForShopkeeper,
    List<String>? participantUids,
  }) = _ChatThreadOperatorPatch;

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:45
  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (unreadCountForShopkeeper != null) {
      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
    }
    if (participantUids != null) out['participantUids'] = participantUids;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart:46
    final out = <String, Object?>{};
    if (unreadCountForShopkeeper != null) {
      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
    }
    if (participantUids != null) out['participantUids'] = participantUids;
    return out;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:157
/// @nodoc
mixin _$ChatThreadOperatorPatch {
  int? get unreadCountForShopkeeper => throw _privateConstructorUsedError;
  List<String>? get participantUids => throw _privateConstructorUsedError;

  /// Create a copy of ChatThreadOperatorPatch
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:173
      _$ChatThreadOperatorPatchCopyWithImpl<$Res, ChatThreadOperatorPatch>;
  @useResult
  $Res call({int? unreadCountForShopkeeper, List<String>? participantUids});
}

/// @nodoc
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:192
  @override
  $Res call({
    Object? unreadCountForShopkeeper = freezed,
    Object? participantUids = freezed,
  }) {
    return _then(_value.copyWith(
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:196
  }) {
    return _then(_value.copyWith(
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:197
    return _then(_value.copyWith(
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
      participantUids: freezed == participantUids
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:198
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
      participantUids: freezed == participantUids
          ? _value.participantUids
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:217
  @override
  @useResult
  $Res call({int? unreadCountForShopkeeper, List<String>? participantUids});
}

/// @nodoc
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:235
  @override
  $Res call({
    Object? unreadCountForShopkeeper = freezed,
    Object? participantUids = freezed,
  }) {
    return _then(_$ChatThreadOperatorPatchImpl(
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:239
  }) {
    return _then(_$ChatThreadOperatorPatchImpl(
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:240
    return _then(_$ChatThreadOperatorPatchImpl(
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
      participantUids: freezed == participantUids
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:241
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
      participantUids: freezed == participantUids
          ? _value._participantUids
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:255
class _$ChatThreadOperatorPatchImpl extends _ChatThreadOperatorPatch {
  const _$ChatThreadOperatorPatchImpl(
      {this.unreadCountForShopkeeper, final List<String>? participantUids})
      : _participantUids = participantUids,
        super._();

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:260

  @override
  final int? unreadCountForShopkeeper;
  final List<String>? _participantUids;
  @override
  List<String>? get participantUids {
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:273
  @override
  String toString() {
    return 'ChatThreadOperatorPatch(unreadCountForShopkeeper: $unreadCountForShopkeeper, participantUids: $participantUids)';
  }

  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:282
            other is _$ChatThreadOperatorPatchImpl &&
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper) &&
            const DeepCollectionEquality()
                .equals(other._participantUids, _participantUids));
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:283
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper) &&
            const DeepCollectionEquality()
                .equals(other._participantUids, _participantUids));
  }
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:289

  @override
  int get hashCode => Object.hash(runtimeType, unreadCountForShopkeeper,
      const DeepCollectionEquality().hash(_participantUids));

  /// Create a copy of ChatThreadOperatorPatch
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:303

abstract class _ChatThreadOperatorPatch extends ChatThreadOperatorPatch {
  const factory _ChatThreadOperatorPatch(
      {final int? unreadCountForShopkeeper,
      final List<String>? participantUids}) = _$ChatThreadOperatorPatchImpl;
  const _ChatThreadOperatorPatch._() : super._();
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:304
abstract class _ChatThreadOperatorPatch extends ChatThreadOperatorPatch {
  const factory _ChatThreadOperatorPatch(
      {final int? unreadCountForShopkeeper,
      final List<String>? participantUids}) = _$ChatThreadOperatorPatchImpl;
  const _ChatThreadOperatorPatch._() : super._();

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart:309

  @override
  int? get unreadCountForShopkeeper;
  @override
  List<String>? get participantUids;

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:53
///                   `closedAt`, `customerDisplayName`, `customerPhone`,
///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
///                   `unreadCountForShopkeeper`
///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
///                   (Cloud Function writes only)
///
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:119

    /// Operator-owned. Reset to 0 on open by any operator.
    @Default(0) int unreadCountForShopkeeper,

    // ---- System-owned fields (Cloud Function writes only) ----

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:75

  /// Operator-owned. Reset to 0 on open by any operator.
  int get unreadCountForShopkeeper =>
      throw _privateConstructorUsedError; // ---- System-owned fields (Cloud Function writes only) ----
  /// System-owned. Short preview of the most recent chat message for
  /// Project list rendering without an extra read.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:125
      String? paymentMethod,
      String? udhaarLedgerId,
      int unreadCountForShopkeeper,
      String? lastMessagePreview,
      DateTime? lastMessageAt,
      DateTime? updatedAt,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:167
    Object? paymentMethod = freezed,
    Object? udhaarLedgerId = freezed,
    Object? unreadCountForShopkeeper = null,
    Object? lastMessagePreview = freezed,
    Object? lastMessageAt = freezed,
    Object? updatedAt = freezed,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:254
          : udhaarLedgerId // ignore: cast_nullable_to_non_nullable
              as String?,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:255
              as String?,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
      lastMessagePreview: freezed == lastMessagePreview
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:256
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
      lastMessagePreview: freezed == lastMessagePreview
          ? _value.lastMessagePreview
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:306
      String? paymentMethod,
      String? udhaarLedgerId,
      int unreadCountForShopkeeper,
      String? lastMessagePreview,
      DateTime? lastMessageAt,
      DateTime? updatedAt,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:346
    Object? paymentMethod = freezed,
    Object? udhaarLedgerId = freezed,
    Object? unreadCountForShopkeeper = null,
    Object? lastMessagePreview = freezed,
    Object? lastMessageAt = freezed,
    Object? updatedAt = freezed,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:433
          : udhaarLedgerId // ignore: cast_nullable_to_non_nullable
              as String?,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:434
              as String?,
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
      lastMessagePreview: freezed == lastMessagePreview
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:435
      unreadCountForShopkeeper: null == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int,
      lastMessagePreview: freezed == lastMessagePreview
          ? _value.lastMessagePreview
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:481
      this.paymentMethod,
      this.udhaarLedgerId,
      this.unreadCountForShopkeeper = 0,
      this.lastMessagePreview,
      this.lastMessageAt,
      this.updatedAt,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:578
  @override
  @JsonKey()
  final int unreadCountForShopkeeper;
// ---- System-owned fields (Cloud Function writes only) ----
  /// System-owned. Short preview of the most recent chat message for
  /// Project list rendering without an extra read.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:599
  @override
  String toString() {
    return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
  }

  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:645
                other.udhaarLedgerId == udhaarLedgerId) &&
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper) &&
            (identical(other.lastMessagePreview, lastMessagePreview) ||
                other.lastMessagePreview == lastMessagePreview) &&
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:646
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper) &&
            (identical(other.lastMessagePreview, lastMessagePreview) ||
                other.lastMessagePreview == lastMessagePreview) &&
            (identical(other.lastMessageAt, lastMessageAt) ||
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:681
        paymentMethod,
        udhaarLedgerId,
        unreadCountForShopkeeper,
        lastMessagePreview,
        lastMessageAt,
        updatedAt,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:726
      final String? paymentMethod,
      final String? udhaarLedgerId,
      final int unreadCountForShopkeeper,
      final String? lastMessagePreview,
      final DateTime? lastMessageAt,
      final DateTime? updatedAt,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:806
  /// Operator-owned. Reset to 0 on open by any operator.
  @override
  int get unreadCountForShopkeeper; // ---- System-owned fields (Cloud Function writes only) ----
  /// System-owned. Short preview of the most recent chat message for
  /// Project list rendering without an extra read.
  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:45
      paymentMethod: json['paymentMethod'] as String?,
      udhaarLedgerId: json['udhaarLedgerId'] as String?,
      unreadCountForShopkeeper:
          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
      lastMessagePreview: json['lastMessagePreview'] as String?,
      lastMessageAt: json['lastMessageAt'] == null
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:46
      udhaarLedgerId: json['udhaarLedgerId'] as String?,
      unreadCountForShopkeeper:
          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
      lastMessagePreview: json['lastMessagePreview'] as String?,
      lastMessageAt: json['lastMessageAt'] == null
          ? null
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:79
      'paymentMethod': instance.paymentMethod,
      'udhaarLedgerId': instance.udhaarLedgerId,
      'unreadCountForShopkeeper': instance.unreadCountForShopkeeper,
      'lastMessagePreview': instance.lastMessagePreview,
      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:235
    String? paymentMethod,
    String? udhaarLedgerId,
    int? unreadCountForShopkeeper,
  }) = _ProjectOperatorPatch;

  const ProjectOperatorPatch._();
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:262
    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
    if (unreadCountForShopkeeper != null) {
      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
    }
    return out;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:263
    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
    if (unreadCountForShopkeeper != null) {
      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
    }
    return out;
  }
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:307
/// Operator's typed close patch. Phase 3: re-asserts the Triple Zero
/// invariant transactionally before writing closedAt. Replaces the generic
/// applyOperatorPatch(state: closed) callsite.
@freezed
class ProjectOperatorClosePatch with _$ProjectOperatorClosePatch {
  const factory ProjectOperatorClosePatch() = _ProjectOperatorClosePatch;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:806
  String? get paymentMethod => throw _privateConstructorUsedError;
  String? get udhaarLedgerId => throw _privateConstructorUsedError;
  int? get unreadCountForShopkeeper => throw _privateConstructorUsedError;

  /// Create a copy of ProjectOperatorPatch
  /// with the given fields replaced by the non-null parameter values.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:836
      String? paymentMethod,
      String? udhaarLedgerId,
      int? unreadCountForShopkeeper});
}

/// @nodoc
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:869
    Object? paymentMethod = freezed,
    Object? udhaarLedgerId = freezed,
    Object? unreadCountForShopkeeper = freezed,
  }) {
    return _then(_value.copyWith(
      state: freezed == state
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:928
          : udhaarLedgerId // ignore: cast_nullable_to_non_nullable
              as String?,
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:929
              as String?,
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:930
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:959
      String? paymentMethod,
      String? udhaarLedgerId,
      int? unreadCountForShopkeeper});
}

/// @nodoc
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:989
    Object? paymentMethod = freezed,
    Object? udhaarLedgerId = freezed,
    Object? unreadCountForShopkeeper = freezed,
  }) {
    return _then(_$ProjectOperatorPatchImpl(
      state: freezed == state
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1048
          : udhaarLedgerId // ignore: cast_nullable_to_non_nullable
              as String?,
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1049
              as String?,
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1050
      unreadCountForShopkeeper: freezed == unreadCountForShopkeeper
          ? _value.unreadCountForShopkeeper
          : unreadCountForShopkeeper // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1074
      this.paymentMethod,
      this.udhaarLedgerId,
      this.unreadCountForShopkeeper})
      : _lineItems = lineItems,
        super._();

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1118
  final String? udhaarLedgerId;
  @override
  final int? unreadCountForShopkeeper;

  @override
  String toString() {
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1122
  @override
  String toString() {
    return 'ProjectOperatorPatch(state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  }

  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1157
                other.udhaarLedgerId == udhaarLedgerId) &&
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper));
  }

--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1158
            (identical(
                    other.unreadCountForShopkeeper, unreadCountForShopkeeper) ||
                other.unreadCountForShopkeeper == unreadCountForShopkeeper));
  }

  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1178
      paymentMethod,
      udhaarLedgerId,
      unreadCountForShopkeeper);

  /// Create a copy of ProjectOperatorPatch
  /// with the given fields replaced by the non-null parameter values.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1207
      final String? paymentMethod,
      final String? udhaarLedgerId,
      final int? unreadCountForShopkeeper}) = _$ProjectOperatorPatchImpl;
  const _ProjectOperatorPatch._() : super._();

  @override
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1242
  String? get udhaarLedgerId;
  @override
  int? get unreadCountForShopkeeper;

  /// Create a copy of ProjectOperatorPatch
  /// with the given fields replaced by the non-null parameter values.
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59
  }

  Future<void> applyOperatorPatch(
    String threadId,
    ChatThreadOperatorPatch patch,
  ) async {
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:12
// Typed partition-write methods:
//   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   — customer_app
//   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   — shopkeeper_app
//   3. applySystemPatch(projectId, ProjectSystemPatch)       — Cloud Functions
//
// Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:128

  /// Operator-owned field writes. Called only from `shopkeeper_app`.
  Future<void> applyOperatorPatch(
    String projectId,
    ProjectOperatorPatch patch,
  ) async {
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:165
    if (map.isEmpty) {
      _log.fine(
          'applyOperatorPatch(projectId=$projectId) with empty patch — skipping');
      return;
    }
    map['updatedAt'] = FieldValue.serverTimestamp();
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:247
  /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
  /// Triple Zero invariant transactionally before writing closedAt. Replaces
  /// the generic applyOperatorPatch(state: closed) callsite.
  ///
  /// Throws ProjectRepoException with codes:
  ///   - 'not-found': project does not exist
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:569
      'lineItems': items.map((e) => e.toJson()).toList(),
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170
  /// collection per ADR-010. The Firestore rule layer will reject any
  /// write attempt from a non-operator auth context regardless.
  Future<void> applyOperatorPatch(
    String ledgerId,
    UdhaarLedgerOperatorPatch patch,
  ) async {
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:32
  // ---- Uncomment to verify the enforcement works:
  //
  // const illegalOperatorPatch = ChatThreadOperatorPatch(
  //   unreadCountForShopkeeper: 5,
  //   participantUids: <String>['uid_a', 'uid_b'],
  // );
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33
  //
  // const illegalOperatorPatch = ChatThreadOperatorPatch(
  //   unreadCountForShopkeeper: 5,
  //   participantUids: <String>['uid_a', 'uid_b'],
  // );
  //
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:53
      'lineItems': lineItems,
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
    });
    return ref.id;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:260
        'lineItems': <Map<String, dynamic>>[],
        'unreadCountForCustomer': 0,
        'unreadCountForShopkeeper': 0,
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });
      return ref.id;
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:648
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(state: ProjectState.paid),
        ),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:663
      final id = await seedAt('paid', rec: 1000);
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(state: ProjectState.closed),
        ),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:679
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(amountReceivedByShop: 1000),
        ),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:694
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          ProjectOperatorPatch(paidAt: DateTime(2026, 4, 30)),
        ),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:709
      final id = await seedAt('paid', rec: 1000);
      expect(
        () => repo.applyOperatorPatch(
          id,
          ProjectOperatorPatch(closedAt: DateTime(2026, 4, 30)),
        ),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:724
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(paymentMethod: 'cash'),
        ),
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:739
        () async {
      final id = await seedAt('paid', rec: 1000);
      await repo.applyOperatorPatch(
        id,
        const ProjectOperatorPatch(state: ProjectState.delivering),
      );
--- C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:750
        () async {
      final id = await seedAt('committed');
      await repo.applyOperatorPatch(
        id,
        const ProjectOperatorPatch(customerDisplayName: 'Sunita ji'),
      );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'functions/src/update_message_preview.ts'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 185 -and $i -le 205){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
  185:   // NOT_FOUND if the parent doc does not exist, which we catch below. set
  186:   // with merge:true would silently CREATE a malformed parent doc.
  187:   batch.update(projectRef, {
  188:     lastMessagePreview: preview,
  189:     lastMessageAt: now,
  190:     updatedAt: now,
  191:   });
  192: 
  193:   // Codex r3 #1: only enqueue the thread update if the thread doc exists.
  194:   // Skipping the thread write when missing avoids the batch-NOT_FOUND
  195:   // (which would also drop the project write because batch is atomic);
  196:   // the project write proceeds independently so the project/order list
  197:   // shows the first operator message even before the customer opens the
  198:   // chat (and creates the thread doc).
  199:   if (threadExists) {
  200:     const threadUpdate: Record<string, unknown> = {
  201:       lastMessagePreview: preview,
  202:       lastMessageAt: now,
  203:       updatedAt: now,
  204:     };
  205:     if (unreadField !== null) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'functions/src/update_message_preview.ts'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 205 -and $i -le 215){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
  205:     if (unreadField !== null) {
  206:       // NOT idempotent under at-least-once retry. See doc-comment.
  207:       threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
  208:     }
  209:     batch.update(threadRef, threadUpdate);
  210:   }
  211: 
  212:   try {
  213:     await batch.commit();
  214:   } catch (err: unknown) {
  215:     // Firestore Admin SDK rejects batch.update on a missing doc with a

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'functions/src/update_message_preview.ts'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 145 -and $i -le 170){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
  145:     : undefined;
  146:   if (!threadExists) {
  147:     logger.warn(
  148:       'updateMessagePreview: chatThread parent missing, will update project preview only',
  149:       { shopId, threadId, messageId },
  150:     );
  151:   }
  152: 
  153:   // Recipient-side unread routing â€” derived from the rule-bound authorUid
  154:   // and the parent thread's customerUid (trusted comparison). authorRole
  155:   // is intentionally ignored; see the doc-comment above.
  156:   let unreadField:
  157:     | 'unreadCountForShopkeeper'
  158:     | 'unreadCountForCustomer'
  159:     | null = null;
  160:   if (authorUid && threadCustomerUid) {
  161:     if (authorUid === threadCustomerUid) {
  162:       // Customer wrote the message â€” shopkeeper-side unread increments.
  163:       unreadField = 'unreadCountForShopkeeper';
  164:     } else {
  165:       // Anyone other than the thread's customer (operator) â€” customer-side.
  166:       unreadField = 'unreadCountForCustomer';
  167:     }
  168:   } else {
  169:     logger.warn(
  170:       'updateMessagePreview: cannot derive unread field â€” authorUid or thread.customerUid missing',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 330 -and $i -le 390){'"'{0,5}: {1}' -f "'$i,$_}}; $p='"'apps/customer_app/lib/features/orders/order_list_screen.dart'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 180 -and $i -le 220){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
  330:                     fontFamily: YugmaFonts.devaBody,
  331:                     fontSize: YugmaTypeScale.caption,
  332:                     fontWeight: FontWeight.w600,
  333:                     color: YugmaColors.accent,
  334:                   ),
  335:                 ),
  336:               ),
  337:               const SizedBox(height: YugmaSpacing.s2),
  338:             ],
  339:             // Amount + item count
  340:             Row(
  341:               children: [
  342:                 Text(
  343:                   'â‚¹${formatInr(project.totalAmount)}',
  344:                   style: TextStyle(
  345:                     fontFamily: YugmaFonts.enBody,
  346:                     fontSize: YugmaTypeScale.bodyLarge,
  347:                     fontWeight: FontWeight.w700,
  348:                     color: YugmaColors.textPrimary,
  349:                   ),
  350:                 ),
  351:                 const SizedBox(width: YugmaSpacing.s3),
  352:                 Text(
  353:                   '${project.lineItems.length} items',
  354:                   style: TextStyle(
  355:                     fontFamily: YugmaFonts.enBody,
  356:                     fontSize: YugmaTypeScale.caption,
  357:                     color: YugmaColors.textSecondary,
  358:                   ),
  359:                 ),
  360:               ],
  361:             ),
  362:             // Last message preview
  363:             if (project.lastMessagePreview != null) ...[
  364:               const SizedBox(height: YugmaSpacing.s2),
  365:               Text(
  366:                 project.lastMessagePreview!,
  367:                 style: TextStyle(
  368:                   fontFamily: YugmaFonts.devaBody,
  369:                   fontSize: YugmaTypeScale.caption,
  370:                   color: YugmaColors.textMuted,
  371:                 ),
  372:                 maxLines: 1,
  373:                 overflow: TextOverflow.ellipsis,
  374:               ),
  375:             ],
  376:           ],
  377:         ),
  378:       ),
  379:     );
  380:   }
  381: }
  382: 
  383: /// Devanagari state badge with color coding.
  384: class _StateBadge extends StatelessWidget {
  385:   const _StateBadge({required this.state, required this.strings});
  386: 
  387:   final ProjectState state;
  388:   final AppStrings strings;
  389: 
  390:   @override
  180:             ),
  181:             const SizedBox(height: YugmaSpacing.s2),
  182:             Row(
  183:               children: [
  184:                 Text(
  185:                   'Ã¢â€šÂ¹${formatInr(project.totalAmount)}',
  186:                   style: theme.monoNumeral.copyWith(
  187:                     fontSize: YugmaTypeScale.bodyLarge,
  188:                     fontWeight: FontWeight.w700,
  189:                     color: theme.shopTextPrimary,
  190:                   ),
  191:                 ),
  192:                 const SizedBox(width: YugmaSpacing.s2),
  193:                 Text(
  194:                   strings.orderItemCount(project.lineItems.length),
  195:                   style: TextStyle(
  196:                     fontFamily: theme.fontFamilyEnglishBody,
  197:                     fontSize: YugmaTypeScale.caption,
  198:                     color: theme.shopTextSecondary,
  199:                   ),
  200:                 ),
  201:               ],
  202:             ),
  203:             if (project.lastMessagePreview != null) ...[
  204:               const SizedBox(height: YugmaSpacing.s2),
  205:               Text(
  206:                 project.lastMessagePreview!,
  207:                 maxLines: 1,
  208:                 overflow: TextOverflow.ellipsis,
  209:                 style: theme.captionDeva.copyWith(
  210:                   color: theme.shopTextMuted,
  211:                 ),
  212:               ),
  213:             ],
  214:           ],
  215:         ),
  216:       ),
  217:     );
  218:   }
  219: 
  220:   /// C3.10 AC #2: state badge Ã¢â‚¬â€ locale-aware via AppStrings.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/package.json -TotalCount 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 375ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'tools/src/cross_tenant_integrity.test.ts'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 1480 -and $i -le 1565){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 420ms:
 1480:     });
 1481: 
 1482:     test('chatThread create is frozen when shop is deactivating', async () => {
 1483:       await setShopLifecycle('shop_1', 'deactivating');
 1484:       const db = ctxAsCustomer('shop_1').firestore();
 1485:       await assertFails(
 1486:         db.collection('shops').doc('shop_1').collection('chatThreads').add({
 1487:           shopId: 'shop_1',
 1488:           customerUid: 'cust-shop_1-uid',
 1489:           participantUids: [],
 1490:           createdAt: new Date(),
 1491:         }),
 1492:       );
 1493:     });
 1494: 
 1495:     test('chatThread update cannot mutate shopId (field allowlist)', async () => {
 1496:       const db = ctxAsShopOperator('shop_0').firestore();
 1497:       await assertFails(
 1498:         db
 1499:           .collection('shops')
 1500:           .doc('shop_0')
 1501:           .collection('chatThreads')
 1502:           .doc('thread-p1')
 1503:           .update({ shopId: 'shop_1' }),
 1504:       );
 1505:     });
 1506: 
 1507:     test('chatThread update cannot mutate customerUid (field allowlist)', async () => {
 1508:       const db = ctxAsShopOperator('shop_0').firestore();
 1509:       await assertFails(
 1510:         db
 1511:           .collection('shops')
 1512:           .doc('shop_0')
 1513:           .collection('chatThreads')
 1514:           .doc('thread-p1')
 1515:           .update({ customerUid: 'attacker-uid' }),
 1516:       );
 1517:     });
 1518: 
 1519:     test('chatThread update is frozen when shop is deactivating', async () => {
 1520:       // Phase 7a r3 (Codex r3 #2): allowlist field is now
 1521:       // unreadCountForShopkeeper (matches chat_thread.dart:25).
 1522:       await setShopLifecycle('shop_1', 'deactivating');
 1523:       const db = ctxAsShopOperator('shop_1').firestore();
 1524:       await assertFails(
 1525:         db
 1526:           .collection('shops')
 1527:           .doc('shop_1')
 1528:           .collection('chatThreads')
 1529:           .doc('thread-p1')
 1530:           .update({ unreadCountForShopkeeper: 0 }),
 1531:       );
 1532:     });
 1533: 
 1534:     test('chatThread update of allowed field succeeds (no false positive)', async () => {
 1535:       // Phase 7a r3 (Codex r3 #2): operator can now reset
 1536:       // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
 1537:       // field with no model attribute). Without this allowlist entry,
 1538:       // the unread counter that the Phase 7a CF increments could only
 1539:       // grow and never reset.
 1540:       const db = ctxAsShopOperator('shop_1').firestore();
 1541:       await assertSucceeds(
 1542:         db
 1543:           .collection('shops')
 1544:           .doc('shop_1')
 1545:           .collection('chatThreads')
 1546:           .doc('thread-p1')
 1547:           .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
 1548:       );
 1549:     });
 1550:   });
 1551: 
 1552:   describe('Phase 1 â€” messages: cross-tenant create + thread membership', () => {
 1553:     test('shop_1 operator cannot create message in shop_0 thread (cross-tenant)', async () => {
 1554:       const db = ctxAsShopOperator('shop_1').firestore();
 1555:       await assertFails(
 1556:         db
 1557:           .collection('shops')
 1558:           .doc('shop_0')
 1559:           .collection('chatThreads')
 1560:           .doc('thread-p1')
 1561:           .collection('messages')
 1562:           .add({
 1563:             authorUid: 'op-shop_1-owner',
 1564:             text: 'Intruder message',
 1565:             createdAt: new Date(),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'packages/lib_core/lib/src/repositories/chat_thread_repo.dart'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 1 -and $i -le 100){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 429ms:
    1: // =============================================================================
    2: // ChatThreadRepo â€” same partition discipline as ProjectRepo.
    3: //
    4: // Per PRD Standing Rule 11: participant (customer) / operator / system.
    5: // See `project_repo.dart` for the design rationale.
    6: // =============================================================================
    7: 
    8: import 'package:cloud_firestore/cloud_firestore.dart';
    9: import 'package:logging/logging.dart';
   10: 
   11: import '../models/chat_thread.dart';
   12: import '../models/chat_thread_patch.dart';
   13: import '../shop_id_provider.dart';
   14: 
   15: class ChatThreadRepo {
   16:   ChatThreadRepo({
   17:     required FirebaseFirestore firestore,
   18:     required ShopIdProvider shopIdProvider,
   19:   })  : _firestore = firestore,
   20:         _shopIdProvider = shopIdProvider;
   21: 
   22:   final FirebaseFirestore _firestore;
   23:   final ShopIdProvider _shopIdProvider;
   24:   static final Logger _log = Logger('ChatThreadRepo');
   25: 
   26:   CollectionReference<Map<String, dynamic>> _collection() => _firestore
   27:       .collection('shops')
   28:       .doc(_shopIdProvider.shopId)
   29:       .collection('chatThreads');
   30: 
   31:   Future<ChatThread?> getById(String threadId) async {
   32:     final snap = await _collection().doc(threadId).get();
   33:     if (!snap.exists) return null;
   34:     return ChatThread.fromJson(<String, dynamic>{
   35:       ...snap.data()!,
   36:       'threadId': threadId,
   37:     });
   38:   }
   39: 
   40:   Stream<ChatThread?> watchById(String threadId) =>
   41:       _collection().doc(threadId).snapshots().map((snap) {
   42:         if (!snap.exists) return null;
   43:         return ChatThread.fromJson(<String, dynamic>{
   44:           ...snap.data()!,
   45:           'threadId': threadId,
   46:         });
   47:       });
   48: 
   49:   Future<void> applyParticipantPatch(
   50:     String threadId,
   51:     ChatThreadParticipantPatch patch,
   52:   ) async {
   53:     final map = patch.toFirestoreMap();
   54:     if (map.isEmpty) return;
   55:     await _collection().doc(threadId).set(map, SetOptions(merge: true));
   56:     _log.info('participant patch applied: threadId=$threadId');
   57:   }
   58: 
   59:   Future<void> applyOperatorPatch(
   60:     String threadId,
   61:     ChatThreadOperatorPatch patch,
   62:   ) async {
   63:     final map = patch.toFirestoreMap();
   64:     if (map.isEmpty) return;
   65:     await _collection().doc(threadId).set(map, SetOptions(merge: true));
   66:     _log.info('operator patch applied: threadId=$threadId');
   67:   }
   68: 
   69:   Future<void> applySystemPatch(
   70:     String threadId,
   71:     ChatThreadSystemPatch patch,
   72:   ) async {
   73:     final map = patch.toFirestoreMap();
   74:     if (map.isEmpty) return;
   75:     await _collection().doc(threadId).set(map, SetOptions(merge: true));
   76:   }
   77: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart,*.ts -Path apps,packages,tools,functions | Select-String -Pattern \"'text'\\s*:|\\\"text\\\"\\s*:|textBody\" | Where-Object {"'$_.Path -notmatch '"'freezed|g\\.dart|node_modules|lib\\\\'} | Select-Object -First 120 | ForEach-Object {\""'$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:29:44.378716Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
Select-String : The string 'text'\s*:|\ is not a valid regular expression: parsing "'text'\s*:|\" - Illegal \ at end 
of pattern.
At line:2 char:83
+ ... functions | Select-String -Pattern "'text'\s*:|\"text\"\s*:|textBody" ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : InvalidRegex,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 518ms:
Select-String : The string 'text'\s*:|\ is not a valid regular expression: parsing "'text'\s*:|\" - Illegal \ at end 
of pattern.
At line:2 char:83
+ ... functions | Select-String -Pattern "'text'\s*:|\"text\"\s*:|textBody" ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : InvalidRegex,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart,*.ts -Path apps,packages,tools,functions | Select-String -Pattern "textBody" | Where-Object {$_.Path -notmatch '"'freezed|g\\.dart|node_modules|\\\\lib\\\\'} | Select-Object -First 120 | ForEach-Object {\""'$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}; Write-Host '"'--- text field'; Get-ChildItem -Recurse -Include *.dart,*.ts -Path apps,packages,tools,functions | Select-String -SimpleMatch \"'text':\" | Where-Object {"'$_.Path -notmatch '"'freezed|g\\.dart|node_modules|\\\\lib\\\\'} | Select-Object -First 120 | ForEach-Object {\""'$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 10757ms:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:117: expect(doc['textBody'], equals('Bhaiya, polish kab tak ho jayega?'));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:365: 'textBody': 'first',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:378: 'textBody': 'second',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:391: expect(messages[0].textBody, equals('first'));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:392: expect(messages[1].textBody, equals('second'));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_firestore_test.dart:429: 'textBody': 'first',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:10: //   6. Text messages render textBody
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:49: String textBody = 'Hello Sunil-bhaiya',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:61: textBody: textBody,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:93: textBody: 'Project state changed',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:136: textBody: 'Ji, bilkul',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:254: textBody: 'Ji',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\chat_bubble_test.dart:319: textBody: 'Reply',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\models\message_test.dart:19: textBody: 'Bhaiya, polish kab tak ho jayega?',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\models\message_test.dart:30: expect(restored.textBody, equals(original.textBody));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\models\message_test.dart:82: textBody: 'test',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\models\message_test.dart:121: textBody: 'ऑर्डर पक्का हुआ',
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97: const text = (message.textBody as string | undefined) ?? '';
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:10: //   6. system             → preview is first 80 chars of textBody
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:186: expect(derivePreview({ type: 'text', textBody: 'hello' })).toBe('hello');
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:188: const out = derivePreview({ type: 'text', textBody: long });
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:207: test('system type uses textBody like text type', () => {
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:208: expect(derivePreview({ type: 'system', textBody: 'Order confirmed' }))
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:213: expect(derivePreview({ type: 'text', textBody: '' })).toBe('नया संदेश');
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:225: textBody: 'kab tak ready ho jayega?',
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:252: textBody: 'aap kal aa jaaiye',
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:300: test('system message preview falls back to textBody', async () => {
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:306: textBody: 'Order locked',
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:336: data: { type: 'text', textBody: 'hi', authorUid: 'alice' },
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:354: data: { type: 'text', textBody: 'first message', authorUid: 'op-1' },
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:381: data: { type: 'text', textBody: 'orphan', authorUid: 'alice' },
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:392: data: { type: 'text', textBody: 'mystery' /* no authorUid */ },
C:\Alok\Business Projects\Almira-Project\functions\test\update_message_preview.test.ts:412: data: { type: 'text', textBody: 'data', authorUid: 'alice' },
--- text field
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:94: case 'text':

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:
 .remember/remember.md                         |  14 +
 firestore.rules                               |  11 +-
 functions/src/index.ts                        |   1 +
 functions/src/update_message_preview.ts       | 273 +++++++++++++++++
 functions/test/update_message_preview.test.ts | 420 ++++++++++++++++++++++++++
 snap_now2.png                                 | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts      |  15 +-
 7 files changed, 730 insertions(+), 4 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1899ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1625ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run test:rules -- --runInBand' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T02:30:29.042161Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 4.4 seconds
Total output lines: 4157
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
      at initializeTestEnvironment (../node_mo…40102 tokens truncated…nant_integrity.test.ts:42:13)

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
Tests:       196 failed, 196 total
Snapshots:   0 total
Time:        2.367 s, estimated 24 s
Ran all test suites.

 exited 1 in 4428ms:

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
Tests:       196 failed, 196 total
Snapshots:   0 total
Time:        2.367 s, estimated 24 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.g.dart -TotalCount 60; Get-Content packages/lib_core/lib/src/models/project.g.dart -TotalCount 60' in C:\Alok\Business Projects\Almira-Project
 succeeded in 416ms:
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_thread.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChatThreadImpl _$$ChatThreadImplFromJson(Map<String, dynamic> json) =>
    _$ChatThreadImpl(
      threadId: json['threadId'] as String,
      shopId: json['shopId'] as String,
      projectId: json['projectId'] as String,
      customerUid: json['customerUid'] as String,
      customerDisplayName: json['customerDisplayName'] as String,
      participantUids: (json['participantUids'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastMessageAt: json['lastMessageAt'] == null
          ? null
          : DateTime.parse(json['lastMessageAt'] as String),
      lastMessagePreview: json['lastMessagePreview'] as String?,
      unreadCountForCustomer:
          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
      unreadCountForShopkeeper:
          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$ChatThreadImplToJson(_$ChatThreadImpl instance) =>
    <String, dynamic>{
      'threadId': instance.threadId,
      'shopId': instance.shopId,
      'projectId': instance.projectId,
      'customerUid': instance.customerUid,
      'customerDisplayName': instance.customerDisplayName,
      'participantUids': instance.participantUids,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
      'lastMessagePreview': instance.lastMessagePreview,
      'unreadCountForCustomer': instance.unreadCountForCustomer,
      'unreadCountForShopkeeper': instance.unreadCountForShopkeeper,
    };
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProjectImpl _$$ProjectImplFromJson(Map<String, dynamic> json) =>
    _$ProjectImpl(
      projectId: json['projectId'] as String,
      shopId: json['shopId'] as String,
      customerId: json['customerId'] as String,
      customerUid: json['customerUid'] as String,
      occasion: json['occasion'] as String?,
      unreadCountForCustomer:
          (json['unreadCountForCustomer'] as num?)?.toInt() ?? 0,
      state: $enumDecodeNullable(_$ProjectStateEnumMap, json['state']) ??
          ProjectState.draft,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      amountReceivedByShop:
          (json['amountReceivedByShop'] as num?)?.toInt() ?? 0,
      lineItems: (json['lineItems'] as List<dynamic>?)
              ?.map((e) => LineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <LineItem>[],
      committedAt: json['committedAt'] == null
          ? null
          : DateTime.parse(json['committedAt'] as String),
      paidAt: json['paidAt'] == null
          ? null
          : DateTime.parse(json['paidAt'] as String),
      deliveredAt: json['deliveredAt'] == null
          ? null
          : DateTime.parse(json['deliveredAt'] as String),
      closedAt: json['closedAt'] == null
          ? null
          : DateTime.parse(json['closedAt'] as String),
      customerDisplayName: json['customerDisplayName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      customerVpa: json['customerVpa'] as String?,
      decisionCircleId: json['decisionCircleId'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      udhaarLedgerId: json['udhaarLedgerId'] as String?,
      unreadCountForShopkeeper:
          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 0,
      lastMessagePreview: json['lastMessagePreview'] as String?,
      lastMessageAt: json['lastMessageAt'] == null
          ? null
          : DateTime.parse(json['lastMessageAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$ProjectImplToJson(_$ProjectImpl instance) =>
    <String, dynamic>{
      'projectId': instance.projectId,
      'shopId': instance.shopId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/fails_to_compile/customer_app_constructs_chat_thread_operator_patch.dart -TotalCount 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 409ms:
// =============================================================================
// Negative compilation test â€” PRD I6.12 AC #5(a) extended to ChatThread.
//
// Phase 1.9 code review cleanup (my pre-review finding): the original
// `customer_app_constructs_operator_patch.dart` only covered Project. The
// PRD I6.12 AC #4 extended Standing Rule 11 to ChatThread and UdhaarLedger,
// but this partition discipline was never enforced by a matching negative
// compilation test. This file closes the gap for ChatThread.
//
// See the original Project variant (`customer_app_constructs_operator_patch.dart`)
// for the full documentation of the pattern â€” this file mirrors it.
// =============================================================================

// ignore_for_file: unused_import, unused_local_variable
// ignore_for_file: undefined_class, undefined_identifier, uri_does_not_exist

// Deliberate: import ONLY the participant (customer) patch class, mirroring
// the customer_app repository layer's import discipline. The Operator and
// System patches should NOT be in scope.
import 'package:lib_core/src/models/chat_thread_patch.dart'
    show ChatThreadParticipantPatch;

void expectThisFileFailsToCompile() {
  // Compiles cleanly â€” customer can construct its own participant patch.
  const okParticipantPatch =
      ChatThreadParticipantPatch(unreadCountForCustomer: 0);

  // The following lines are DELIBERATELY broken to trigger compile errors.
  //
  // ---- Uncomment to verify the enforcement works:
  //
  // const illegalOperatorPatch = ChatThreadOperatorPatch(
  //   unreadCountForShopkeeper: 5,
  //   participantUids: <String>['uid_a', 'uid_b'],
  // );
  //
  // const illegalSystemPatch = ChatThreadSystemPatch(
  //   lastMessagePreview: 'oops',
  // );
  //
  // ---- End uncomment block
  //
  // In normal CI runs these lines stay commented. The `show` restriction on
  // the import IS the enforcement â€” `tools/audit_project_patch_imports.sh`
  // fails the build if a future engineer un-restricts the import.
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/superpowers/plans/2026-05-01-enterprise-hardening-phases-5-through-8.md -Pattern "shopkeeper.*reset|unreadCountForShopkeeper|ChatThreadOperatorPatch|ParticipantPatch" -Context 2,3 | Select-Object -First 80 | ForEach-Object {"--- $($_.LineNumber)`n$($_.Context.PreContext -join "`n")`n$($_.Line)`n$($_.Context.PostContext -join "`n")"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:
--- 34
> - **Phase 5C (gap row + D4 + section heading):** Reframed honestly. The proposed rule closes **orphan / cross-customer DC creation**, NOT anonymous tenant pollution as a whole. An anonymous caller can still create a project in any active shop (Phase 5B tightens fields but does not require phone verification — PRD P2.1 disallows that gate) and then create the matching DC. Full anonymous-write-surface closure is deferred to a Phase 9+ App-Check-gated CF migration. Section now spells out what is and is not closed.
> - **Phase 6 (D5):** Audit subcollection downgraded from "authoritative audit" to **"best-effort append-only audit / defense-in-depth telemetry."** A hostile or buggy operator can skip writing the row entirely (rule denies update/delete but cannot force creation). If authoritative audit is required, a Cloud Function that observes state transitions and writes audit rows server-side is queued as a Phase 9+ slice.
> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
>
> **Ceremony tiers per phase:**
> - **Phase 5A:** Tier B — landing already-implemented Phase 0.1 + Phase 1 work. Codex review mandatory.
--- 129
**Decision:** add a create-time `affectedKeys` allowlist. The allowlist **includes `amountReceivedByShop`** but pairs it with `request.resource.data.amountReceivedByShop == 0` so the field can only be set to zero at create. **Why include it instead of excluding it:** the existing `ProjectRepo.createDraft` (`packages/lib_core/lib/src/repositories/project_repo.dart:467-491`) writes `'amountReceivedByShop': 0` as part of the document body. If the allowlist excludes the field outright, every customer draft creation breaks — which is exactly what Codex r1 caught. Keeping it in the allowlist with an `== 0` constraint preserves the existing client write while still defending against pre-pollution (any value other than 0 is rejected at create).

The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.

### D4. Phase 5C — DC create scope (orphan / cross-customer closure ONLY)

--- 190
**Codex r1 correction baked in — chat schema:**

The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.

The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.

--- 195

`message.authorRole` values are: `'customer'` | `'bhaiya'` | `'beta'` | `'munshi'` (per `MessageAuthorRole` enum in `packages/lib_core/lib/src/models/`). The CF logic is:
- `authorRole == 'customer'` → increment `unreadCountForShopkeeper` on chatThread (a customer message increments the shopkeeper-side unread).
- `authorRole in ['bhaiya', 'beta', 'munshi']` → increment `unreadCountForCustomer` on chatThread.
- Any other / unknown value → log warning, do not increment either side (defensive default).

--- 203
**Codex r1 correction baked in — idempotency:**

`FieldValue.increment(1)` is **NOT idempotent against Cloud Functions at-least-once retries.** If the trigger fires twice for the same message (due to platform retry, deploy churn, or a transient error during the batch commit), the unread counter will be incremented twice. We do not add a real idempotency mechanism in this phase — the simplest viable mechanisms (a) write a marker to a `/system/processed_message_events/{messageId}` collection inside the same batch and short-circuit if it exists, or (b) read the message's own state via a separate doc field, both add cost and complexity to the hot path. The decision for Phase 7 is to **explicitly accept best-effort delivery** for the unread counter — over- or under-counting is recoverable by either side opening the thread (which resets the count to 0 via the existing `ChatThreadParticipantPatch` flow) — and to NOT claim idempotency in commit messages, PR descriptions, or runbooks.

If real idempotency becomes a hard requirement (e.g., the unread counter starts feeding billing or PSP webhook logic), Phase 9+ adds the `/system/processed_message_events/{messageId}` marker doc + `txn.create` transactional write to make it idempotent.

--- 491
      lineItems: [],
      unreadCountForCustomer: 0,
      unreadCountForShopkeeper: 0,
      createdAt: firebase.firestore.FieldValue.serverTimestamp(),
      updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
    }),
--- 516
      lineItems: [],
      unreadCountForCustomer: 0,
      unreadCountForShopkeeper: 0,
      createdAt: firebase.firestore.FieldValue.serverTimestamp(),
      updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
    }),
--- 560
      lineItems: [],
      unreadCountForCustomer: 0,
      unreadCountForShopkeeper: 0,
      createdAt: firebase.firestore.FieldValue.serverTimestamp(),
      updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
    }),
--- 599
                   'state', 'totalAmount', 'amountReceivedByShop',
                   'lineItems', 'lineItemsCount',
                   'unreadCountForCustomer', 'unreadCountForShopkeeper',
                   'occasion', 'customerDisplayName', 'customerPhone',
                   'createdAt', 'updatedAt'
                 ]);
--- 1366
// 1. text message (authorRole=customer) → preview = first 80 chars of
//    textBody on BOTH project and chatThread; lastMessageAt = server ts;
//    chatThread.unreadCountForShopkeeper incremented by 1.
// 2. text message (authorRole=bhaiya) → same preview pattern;
//    chatThread.unreadCountForCustomer incremented by 1 (NOT shopkeeper).
// 3. text message (authorRole=munshi) → same as bhaiya (any non-customer
--- 1414
 * double-increment. Phase 7 accepts this best-effort behavior because
 * either side opening the chat thread resets the count via the existing
 * ChatThreadParticipantPatch flow. Real idempotency (a processed-events
 * marker doc + transactional create) is queued for Phase 9+.
 *
 * **Schema (r2):** writes the chatThread.unreadCountForShopkeeper field
--- 1417
 * marker doc + transactional create) is queued for Phase 9+.
 *
 * **Schema (r2):** writes the chatThread.unreadCountForShopkeeper field
 * (per packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier
 * drafts mistakenly referenced unreadCountForOperator — that's a phantom
 * field with no model attribute and only a stale entry in firestore.rules
--- 1460
    // bhaiya/beta/munshi message → customer-side unread increments.
    // Unknown role → log warning, do not increment (defensive default).
    let unreadField: 'unreadCountForShopkeeper' | 'unreadCountForCustomer' | null = null;
    if (authorRole === 'customer') {
      unreadField = 'unreadCountForShopkeeper';
    } else if (authorRole && NON_CUSTOMER_ROLES.has(authorRole)) {
--- 1462
    let unreadField: 'unreadCountForShopkeeper' | 'unreadCountForCustomer' | null = null;
    if (authorRole === 'customer') {
      unreadField = 'unreadCountForShopkeeper';
    } else if (authorRole && NON_CUSTOMER_ROLES.has(authorRole)) {
      unreadField = 'unreadCountForCustomer';
    } else {
--- 1550
docs in one batch, increments the recipient-side unread count on
the chatThread doc:
  - authorRole == 'customer' → unreadCountForShopkeeper += 1
  - authorRole in {bhaiya,beta,munshi} → unreadCountForCustomer += 1
  - unknown authorRole → log warn, do not increment (defensive default)

--- 1554
  - unknown authorRole → log warn, do not increment (defensive default)

Schema note: writes chatThread.unreadCountForShopkeeper per the
canonical model in chat_thread.dart:25. The stale unreadCountForOperator
entry in firestore.rules:616 has no model attribute and no callsites;
its removal is queued as a separate small cleanup PR.
--- 1816

- [x] **Codex r1 #1 (Phase 5B allowlist breaks createDraft):** D3 + Step 5B.1 + Step 5B.3 + Step 5B.6 updated. Allowlist now includes `amountReceivedByShop` constrained to `== 0`. New green-path test mirrors the exact `ProjectRepo.createDraft` body (project_repo.dart:472-487). 5B count is now 5 tests (not 4).
- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
- [x] **Codex r1 #3 (Phase 5C scope wording):** Section 1 gap row + D4 + Phase 5C section heading + Phase 5C commit message all reframed. The phase is now described as "orphan / cross-customer DC create closure" with explicit "what this phase does NOT close" sub-section. Anonymous project creation is acknowledged as still-open under PRD P2.1, with full closure deferred to Phase 9+ App-Check + CF migration.
- [x] **Codex r1 #4 (Phase 6 audit authority):** D5 + Phase 6 section heading + Phase 6 commit message all updated. Audit subcollection is now described as "best-effort, append-only telemetry / defense-in-depth" with explicit acknowledgement that hostile operators can skip the row. If authoritative audit is required, a Firestore-trigger CF on `/projects` `onDocumentUpdated` is the correct mechanism, queued for Phase 9+.


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-7a-r4.md -Tail 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 387ms:
--- 516
      lineItems: [],
      unreadCountForCustomer: 0,
      unreadCountForShopkeeper: 0,
      createdAt: firebase.firestore.FieldValue.serverTimestamp(),
      updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
    }),
--- 560
      lineItems: [],
      unreadCountForCustomer: 0,
      unreadCountForShopkeeper: 0,
      createdAt: firebase.firestore.FieldValue.serverTimestamp(),
      updatedAt: firebase.firestore.FieldValue.serverTimestamp(),
    }),
--- 599
                   'state', 'totalAmount', 'amountReceivedByShop',
                   'lineItems', 'lineItemsCount',
                   'unreadCountForCustomer', 'unreadCountForShopkeeper',
                   'occasion', 'customerDisplayName', 'customerPhone',
                   'createdAt', 'updatedAt'
                 ]);
--- 1366
// 1. text message (authorRole=customer) â†’ preview = first 80 chars of
//    textBody on BOTH project and chatThread; lastMessageAt = server ts;
//    chatThread.unreadCountForShopkeeper incremented by 1.
// 2. text message (authorRole=bhaiya) â†’ same preview pattern;
//    chatThread.unreadCountForCustomer incremented by 1 (NOT shopkeeper).
// 3. text message (authorRole=munshi) â†’ same as bhaiya (any non-customer
--- 1414
 * double-increment. Phase 7 accepts this best-effort behavior because
 * either side opening the chat thread resets the count via the existing
 * ChatThreadParticipantPatch flow. Real idempotency (a processed-events
 * marker doc + transactional create) is queued for Phase 9+.
 *
 * **Schema (r2):** writes the chatThread.unreadCountForShopkeeper field
--- 1417
 * marker doc + transactional create) is queued for Phase 9+.
 *
 * **Schema (r2):** writes the chatThread.unreadCountForShopkeeper field
 * (per packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier
 * drafts mistakenly referenced unreadCountForOperator â€” that's a phantom
 * field with no model attribute and only a stale entry in firestore.rules
--- 1460
    // bhaiya/beta/munshi message â†’ customer-side unread increments.
    // Unknown role â†’ log warning, do not increment (defensive default).
    let unreadField: 'unreadCountForShopkeeper' | 'unreadCountForCustomer' | null = null;
    if (authorRole === 'customer') {
      unreadField = 'unreadCountForShopkeeper';
    } else if (authorRole && NON_CUSTOMER_ROLES.has(authorRole)) {
--- 1462
    let unreadField: 'unreadCountForShopkeeper' | 'unreadCountForCustomer' | null = null;
    if (authorRole === 'customer') {
      unreadField = 'unreadCountForShopkeeper';
    } else if (authorRole && NON_CUSTOMER_ROLES.has(authorRole)) {
      unreadField = 'unreadCountForCustomer';
    } else {
--- 1550
docs in one batch, increments the recipient-side unread count on
the chatThread doc:
  - authorRole == 'customer' â†’ unreadCountForShopkeeper += 1
  - authorRole in {bhaiya,beta,munshi} â†’ unreadCountForCustomer += 1
  - unknown authorRole â†’ log warn, do not increment (defensive default)

--- 1554
  - unknown authorRole â†’ log warn, do not increment (defensive default)

Schema note: writes chatThread.unreadCountForShopkeeper per the
canonical model in chat_thread.dart:25. The stale unreadCountForOperator
entry in firestore.rules:616 has no model attribute and no callsites;
its removal is queued as a separate small cleanup PR.
--- 1816

- [x] **Codex r1 #1 (Phase 5B allowlist breaks createDraft):** D3 + Step 5B.1 + Step 5B.3 + Step 5B.6 updated. Allowlist now includes `amountReceivedByShop` constrained to `== 0`. New green-path test mirrors the exact `ProjectRepo.createDraft` body (project_repo.dart:472-487). 5B count is now 5 tests (not 4).
- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message â€” replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
- [x] **Codex r1 #3 (Phase 5C scope wording):** Section 1 gap row + D4 + Phase 5C section heading + Phase 5C commit message all reframed. The phase is now described as "orphan / cross-customer DC create closure" with explicit "what this phase does NOT close" sub-section. Anonymous project creation is acknowledged as still-open under PRD P2.1, with full closure deferred to Phase 9+ App-Check + CF migration.
- [x] **Codex r1 #4 (Phase 6 audit authority):** D5 + Phase 6 section heading + Phase 6 commit message all updated. Audit subcollection is now described as "best-effort, append-only telemetry / defense-in-depth" with explicit acknowledgement that hostile operators can skip the row. If authoritative audit is required, a Firestore-trigger CF on `/projects` `onDocumentUpdated` is the correct mechanism, queued for Phase 9+.


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-7a-r4.md -Tail 80' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 452ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge 560 -and $i -le 720){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:
  560:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  561:                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
  562:                                ]))
  563:                            ||
  564:                            // (2) Commit â€” draft|negotiating â†’ committed.
  565:                            //     Mirrors applyCustomerCommitPatch (computes
  566:                            //     totalAmount from server-side line items).
  567:                            //     Excludes lineItems (server-authoritative),
  568:                            //     paymentMethod, customerVpa,
  569:                            //     amountReceivedByShop, paidAt.
  570:                            //
  571:                            //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
  572:                            //     is the OTP-at-commit gate (Five Truths #2 â€”
  573:                            //     "Anon â†’ Phone OTP at commit â†’ silent
  574:                            //     forever"). Without it, an anonymous caller
  575:                            //     who created a draft via the Phase 5B path
  576:                            //     could immediately commit it via REST,
  577:                            //     bypassing the OTP requirement that the Dart
  578:                            //     applyCustomerCommitPatch enforces
  579:                            //     client-side. The check is defensive against
  580:                            //     REST clients that bypass Dart.
  581:                            (request.resource.data.state == 'committed'
  582:                             && isPhoneVerified()
  583:                             && isValidProjectStateTransition(
  584:                                  resource.data.state,
  585:                                  request.resource.data.state
  586:                                )
  587:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  588:                                  'state', 'totalAmount',
  589:                                  'customerPhone', 'committedAt',
  590:                                  'customerDisplayName', 'updatedAt'
  591:                                ]))
  592:                            ||
  593:                            // (3) UPI / bank-transfer claim â€” committed â†’
  594:                            //     awaiting_verification. Mirrors
  595:                            //     applyCustomerPaymentPatch (UPI) +
  596:                            //     applyCustomerBankTransferPatch.
  597:                            //     paymentMethod must be in {upi,bank_transfer};
  598:                            //     cod has its own same-state branch above.
  599:                            (request.resource.data.state == 'awaiting_verification'
  600:                             && isValidProjectStateTransition(
  601:                                  resource.data.state,
  602:                                  request.resource.data.state
  603:                                )
  604:                             && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
  605:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  606:                                  'state', 'paymentMethod', 'customerVpa', 'updatedAt'
  607:                                ]))
  608:                            ||
  609:                            // (4) Cancel â€” anything reachable â†’ cancelled.
  610:                            //     Mirrors applyCustomerCancelPatch.
  611:                            //     Dart writes only {state: 'cancelled'} + repo
  612:                            //     adds updatedAt. No audit fields today.
  613:                            (request.resource.data.state == 'cancelled'
  614:                             && isValidProjectStateTransition(
  615:                                  resource.data.state,
  616:                                  request.resource.data.state
  617:                                )
  618:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  619:                                  'state', 'updatedAt'
  620:                                ]))
  621:                          ))
  622:                         ||
  623:                         // --- Operator updates ---
  624:                         // Allowed fields: ProjectOperatorPatch + revert fields +
  625:                         // transitional last-message-preview fields (Phase 3 CF target).
  626:                         // Identity fields (projectId, customerId, shopId, customerUid) frozen.
  627:                         //
  628:                         // lastMessagePreview / lastMessageAt: written client-side by
  629:                         // shopkeeper_chat_screen.dart after voice-note send until Phase 3
  630:                         // routes this to a Cloud Function.
  631:                         //
  632:                         // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
  633:                         // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
  634:                         (isShopOperator(shopId)
  635:                          && request.resource.data.shopId == resource.data.shopId
  636:                          && request.resource.data.customerUid == resource.data.customerUid
  637:                          && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
  638:                          && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
  639:                          && (
  640:                            // Same-state OR forward state transition through the
  641:                            // canonical state machine (excluding any â†’ draft).
  642:                            request.resource.data.state == resource.data.state
  643:                            || (isValidProjectStateTransition(
  644:                                  resource.data.state,
  645:                                  request.resource.data.state
  646:                                )
  647:                                && request.resource.data.state != 'draft')
  648:                            ||
  649:                            // Phase 6 revert path. Target state is 'draft'. Source
  650:                            // is enumerated explicitly â€” only states with semantic
  651:                            // operator-revertability. `cancelled` is terminal and
  652:                            // is intentionally excluded (Codex Phase 6 r1 #1):
  653:                            // a cancelled project that has no outgoing state-
  654:                            // machine transition should not be implicitly
  655:                            // resurrected via revert. Lifts the
  656:                            // isValidProjectStateTransition restriction so the
  657:                            // operator may revert from paid / delivering / closed
  658:                            // / awaiting_verification (which the helper alone
  659:                            // would block).
  660:                            //
  661:                            // Strict required fields:
  662:                            //   - revertedByUid == caller (audit identity)
  663:                            //   - revertReason present
  664:                            //   - amountReceivedByShop == 0   (Triple Zero reset)
  665:                            //   - paidAt / committedAt / deliveredAt / closedAt
  666:                            //     all == null
  667:                            // The audit row at /shops/{shopId}/system/
  668:                            // project_reverts/history/{auditId} is best-effort
  669:                            // (see that rule); rules cannot force its creation.
  670:                            (request.resource.data.state == 'draft'
  671:                             && resource.data.state in [
  672:                                  'negotiating', 'committed', 'paid',
  673:                                  'delivering', 'closed',
  674:                                  'awaiting_verification'
  675:                                ]
  676:                             && request.resource.data.revertedByUid == request.auth.uid
  677:                             // Phase 6 r3 (Codex r3 #2): revertReason must be a
  678:                             // non-empty string, not just present. The previous
  679:                             // `'revertReason' in request.resource.data` accepted
  680:                             // a null value AND let a stale revertReason from a
  681:                             // prior revert/recommit cycle satisfy the check
  682:                             // without the operator writing a fresh reason.
  683:                             // Rules cannot enforce "freshly written" cleanly,
  684:                             // but requiring `is string` + `size() > 0` rules
  685:                             // out null/empty/wrong-type values from REST
  686:                             // bypassers and matches what the Dart layer already
  687:                             // writes (always a non-empty string).
  688:                             && request.resource.data.revertReason is string
  689:                             && request.resource.data.revertReason.size() > 0
  690:                             && request.resource.data.amountReceivedByShop == 0
  691:                             && request.resource.data.paidAt == null
  692:                             && request.resource.data.committedAt == null
  693:                             && request.resource.data.deliveredAt == null
  694:                             && request.resource.data.closedAt == null
  695:                             // Phase 6 r2 (Codex r2 #1): customer-payment
  696:                             // metadata must also be cleared. Without this,
  697:                             // a draft inherits a stale paymentMethod /
  698:                             // customerVpa from a previous paid lifecycle
  699:                             // and the mark-paid flow's `?? 'cash'` fallback
  700:                             // applies it to a new payment.
  701:                             && request.resource.data.paymentMethod == null
  702:                             && request.resource.data.customerVpa == null)
  703:                          )
  704:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  705:                               // ProjectOperatorPatch fields
  706:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
  707:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
  708:                               'customerDisplayName', 'customerPhone', 'customerVpa',
  709:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
  710:                               'unreadCountForShopkeeper',
  711:                               // ProjectOperatorRevertPatch audit fields
  712:                               'revertedByUid', 'revertReason',
  713:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
  714:                               'updatedAt',
  715:                               // Phase 3 migration targets: voice-note preview written client-side
  716:                               'lastMessagePreview', 'lastMessageAt'
  717:                             ]))
  718:                       );
  719: 
  720:         // Customers can delete their own DRAFT projects (removing last item).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge 500 -and $i -le 560){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 433ms:
  500:         // diverge transiently.
  501:         allow update: if isSignedIn()
  502:                       && shopIsWritable(shopId)
  503:                       && (
  504:                         !(request.resource.data.state in ['paid', 'closed'])
  505:                         || request.resource.data.amountReceivedByShop
  506:                              == request.resource.data.totalAmount
  507:                       )
  508:                       && (
  509:                         // --- Customer updates ---
  510:                         // Customer can update ONLY customer-partition fields.
  511:                         // Field allowlist enforces the partition discipline at
  512:                         // the security-rule layer, not just the Dart layer.
  513:                         (resource.data.customerUid == request.auth.uid
  514:                          && (
  515:                            // Customer same-state writes â€” three sub-branches.
  516:                            (request.resource.data.state == resource.data.state
  517:                             && (
  518:                               // (a) General metadata: allowed in any state.
  519:                               //     customerVpa is NOT here â€” it travels with
  520:                               //     the awaiting_verification UPI claim only.
  521:                               request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  522:                                 'occasion', 'unreadCountForCustomer',
  523:                                 'updatedAt', 'customerDisplayName',
  524:                                 'customerPhone'
  525:                               ])
  526:                               ||
  527:                               // (b) Draft-only commerce fields: lineItems + totalAmount.
  528:                               (resource.data.state == 'draft'
  529:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  530:                                     'lineItems', 'totalAmount', 'updatedAt'
  531:                                   ]))
  532:                               ||
  533:                               // (c) Phase 3 COD same-state branch: customer
  534:                               //     self-tags COD on a committed project.
  535:                               //     Stays in committed; only paymentMethod
  536:                               //     flips, and only to 'cod'. Mirrors the
  537:                               //     Dart applyCustomerCodPatch surface.
  538:                               (resource.data.state == 'committed'
  539:                                && request.resource.data.paymentMethod == 'cod'
  540:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  541:                                     'paymentMethod', 'updatedAt'
  542:                                   ]))
  543:                             ))
  544:                            ||
  545:                            // State transitions: each target gets its own branch
  546:                            // with a narrow hasOnly allowlist mirroring the
  547:                            // corresponding Dart typed patch. Phase 3: customer
  548:                            // can NEVER write paid, delivering, or closed.
  549: 
  550:                            // (1) Price acceptance â€” draft|negotiating â†’
  551:                            //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
  552:                            //     which writes state='negotiating' from EITHER
  553:                            //     draft OR negotiating (subsequent re-propose).
  554:                            //     Uses an explicit source-state check rather
  555:                            //     than the global state-machine helper, because
  556:                            //     the helper intentionally does not include
  557:                            //     negotiating â†’ negotiating.
  558:                            (request.resource.data.state == 'negotiating'
  559:                             && resource.data.state in ['draft', 'negotiating']
  560:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'functions/src/update_message_preview.ts'; "'$i=0; Get-Content $p | ForEach-Object { $i++; if($i -ge 125 -and $i -le 138){'"'{0,5}: {1}' -f "'$i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 429ms:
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
  137:   // Codex r3 #1: do NOT early-return when the chatThread doc is missing.
  138:   // The /projects preview should still flow so the project list shows

codex
The patch introduces an Admin project-preview write path without proving the chat thread belongs to that project’s customer, and the unread-count migration leaves the new shopkeeper counter both unreset by the app and writable by customers. These are correctness/security issues that should be fixed before landing.

Full review comments:

- [P1] Validate project ownership before Admin preview writes — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:187-187
  When a customer has no shopId claim (the allowed customer path), the chatThread create rule only checks that the new thread's `customerUid` is the caller, not that `threadId` belongs to one of their projects. Such a caller can create `chatThreads/{victimProjectId}`, post a message, and this Admin-triggered update will overwrite `/projects/{victimProjectId}`'s preview, so please read the project and verify `project.customerUid == thread.customerUid` (or enforce that in rules) before updating it.

- [P2] Add the missing shopkeeper unread reset — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:163-163
  When a customer sends a message this branch increments `unreadCountForShopkeeper`, but the shopkeeper app never clears that field when the operator opens the thread: the only existing open reset is `ChatThreadParticipantPatch(unreadCountForCustomer: 0)` in the customer controller, and there is no app call to `ChatThreadRepo.applyOperatorPatch`. As a result normal customer messages make the shopkeeper unread count grow indefinitely despite the comments relying on open-to-reset.

- [P2] Restrict shopkeeper unread resets to operators — C:\Alok\Business Projects\Almira-Project\firestore.rules:767-767
  Because this allowlist is shared by `resource.data.customerUid == request.auth.uid || isShopOperator(shopId)`, adding the real `unreadCountForShopkeeper` field here means the thread customer can directly set the shopkeeper-owned counter. Once the CF increments this field for their messages, a client can immediately clear or spoof the shopkeeper unread count; use actor-specific allowlists/conditions for the two counters.
2026-05-02T02:33:20.223996Z ERROR codex_core::session: failed to record rollout items: thread 019de680-b31d-7512-8fd6-ea71a7b78a2f not found
2026-05-02T02:33:20.285658Z ERROR codex_core::session: failed to record rollout items: thread 019de680-b27b-7d10-b038-eb95c5f346b7 not found
The patch introduces an Admin project-preview write path without proving the chat thread belongs to that project’s customer, and the unread-count migration leaves the new shopkeeper counter both unreset by the app and writable by customers. These are correctness/security issues that should be fixed before landing.

Full review comments:

- [P1] Validate project ownership before Admin preview writes — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:187-187
  When a customer has no shopId claim (the allowed customer path), the chatThread create rule only checks that the new thread's `customerUid` is the caller, not that `threadId` belongs to one of their projects. Such a caller can create `chatThreads/{victimProjectId}`, post a message, and this Admin-triggered update will overwrite `/projects/{victimProjectId}`'s preview, so please read the project and verify `project.customerUid == thread.customerUid` (or enforce that in rules) before updating it.

- [P2] Add the missing shopkeeper unread reset — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:163-163
  When a customer sends a message this branch increments `unreadCountForShopkeeper`, but the shopkeeper app never clears that field when the operator opens the thread: the only existing open reset is `ChatThreadParticipantPatch(unreadCountForCustomer: 0)` in the customer controller, and there is no app call to `ChatThreadRepo.applyOperatorPatch`. As a result normal customer messages make the shopkeeper unread count grow indefinitely despite the comments relying on open-to-reset.

- [P2] Restrict shopkeeper unread resets to operators — C:\Alok\Business Projects\Almira-Project\firestore.rules:767-767
  Because this allowlist is shared by `resource.data.customerUid == request.auth.uid || isShopOperator(shopId)`, adding the real `unreadCountForShopkeeper` field here means the thread customer can directly set the shopkeeper-owned counter. Once the CF increments this field for their messages, a client can immediately clear or spoof the shopkeeper unread count; use actor-specific allowlists/conditions for the two counters.
