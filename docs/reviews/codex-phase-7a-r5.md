OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de68e-48ea-70a0-9469-fd1e52274246
--------
user
changes against 'enterprise-hardening/phase-6'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 417ms:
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
index 0000000..ba4d76e
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,318 @@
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
index 0000000..26a56ad
--- /dev/null
+++ b/functions/test/update_message_preview.test.ts
@@ -0,0 +1,474 @@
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
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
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
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 8f61b8424c37adede23add4cfe33df8c8bccddb4; git diff --name-only 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
 .remember/remember.md                         |  14 +
 firestore.rules                               |  44 ++-
 functions/src/index.ts                        |   1 +
 functions/src/update_message_preview.ts       | 318 +++++++++++++++++
 functions/test/update_message_preview.test.ts | 474 ++++++++++++++++++++++++++
 snap_now2.png                                 | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts      |  72 +++-
 7 files changed, 912 insertions(+), 11 deletions(-)
.remember/remember.md
firestore.rules
functions/src/index.ts
functions/src/update_message_preview.ts
functions/test/update_message_preview.test.ts
snap_now2.png
tools/src/cross_tenant_integrity.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content -Path functions/src/update_message_preview.ts | ForEach-Object { $i++; '"'{0,4}: {1}' -f "'$i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:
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
 137:   // Read project + chatThread parents in parallel.
 138:   //   - Project doc verified (a) to exist, (b) Codex r4 #1: to actually be
 139:   //     owned by the same customer the thread claims. The chatThread
 140:   //     create rule only enforces `customerUid == auth.uid`, NOT that the
 141:   //     threadId resolves to a project owned by that customer. So a
 142:   //     malicious customer could create chatThreads/{victimProjectId},
 143:   //     post a message, and trigger this Admin-SDK CF to overwrite the
 144:   //     victim's project preview. Verifying project.customerUid ==
 145:   //     thread.customerUid here closes that path defensively from the CF
 146:   //     side (the rule layer fix is queued for Phase 9+).
 147:   //   - chatThread doc read for the trusted customerUid (Codex r2 #1)
 148:   //     and for parent-existence (Codex r1 #1). If absent, project
 149:   //     update still flows (Codex r3 #1) so the first operator message
 150:   //     appears in the project list.
 151:   const [projectSnap, threadSnap] = await Promise.all([
 152:     projectRef.get(),
 153:     threadRef.get(),
 154:   ]);
 155: 
 156:   if (!projectSnap.exists) {
 157:     // Without a project, we can neither verify ownership nor write a
 158:     // project preview. Skip entirely.
 159:     logger.warn(
 160:       'updateMessagePreview: project parent missing, skipping',
 161:       { shopId, threadId, messageId },
 162:     );
 163:     return;
 164:   }
 165: 
 166:   const threadExists = threadSnap.exists;
 167:   const threadCustomerUid = threadExists
 168:     ? (threadSnap.data()?.customerUid as string | undefined)
 169:     : undefined;
 170:   const projectCustomerUid = projectSnap.data()?.customerUid as
 171:     | string
 172:     | undefined;
 173: 
 174:   // Codex r4 #1: refuse to update the project preview when the thread's
 175:   // customerUid does not match the project's customerUid. This is the
 176:   // cross-customer thread-spoofing defense.
 177:   if (threadExists && threadCustomerUid !== projectCustomerUid) {
 178:     logger.warn(
 179:       'updateMessagePreview: thread.customerUid does not match project.customerUid â€” refusing to update preview (cross-customer spoof attempt)',
 180:       {
 181:         shopId,
 182:         threadId,
 183:         messageId,
 184:         threadCustomerUid,
 185:         projectCustomerUid,
 186:       },
 187:     );
 188:     return;
 189:   }
 190: 
 191:   if (!threadExists) {
 192:     logger.warn(
 193:       'updateMessagePreview: chatThread parent missing, will update project preview only',
 194:       { shopId, threadId, messageId },
 195:     );
 196:   }
 197: 
 198:   // Recipient-side unread routing â€” derived from the rule-bound authorUid
 199:   // and the parent thread's customerUid (trusted comparison). authorRole
 200:   // is intentionally ignored; see the doc-comment above.
 201:   let unreadField:
 202:     | 'unreadCountForShopkeeper'
 203:     | 'unreadCountForCustomer'
 204:     | null = null;
 205:   if (authorUid && threadCustomerUid) {
 206:     if (authorUid === threadCustomerUid) {
 207:       // Customer wrote the message â€” shopkeeper-side unread increments.
 208:       unreadField = 'unreadCountForShopkeeper';
 209:     } else {
 210:       // Anyone other than the thread's customer (operator) â€” customer-side.
 211:       unreadField = 'unreadCountForCustomer';
 212:     }
 213:   } else {
 214:     logger.warn(
 215:       'updateMessagePreview: cannot derive unread field â€” authorUid or thread.customerUid missing',
 216:       {
 217:         shopId,
 218:         threadId,
 219:         messageId,
 220:         authorUidPresent: authorUid != null,
 221:         threadCustomerUidPresent: threadCustomerUid != null,
 222:       },
 223:     );
 224:   }
 225: 
 226:   const batch = db.batch();
 227:   const now = admin.firestore.FieldValue.serverTimestamp();
 228: 
 229:   // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails with
 230:   // NOT_FOUND if the parent doc does not exist, which we catch below. set
 231:   // with merge:true would silently CREATE a malformed parent doc.
 232:   batch.update(projectRef, {
 233:     lastMessagePreview: preview,
 234:     lastMessageAt: now,
 235:     updatedAt: now,
 236:   });
 237: 
 238:   // Codex r3 #1: only enqueue the thread update if the thread doc exists.
 239:   // Skipping the thread write when missing avoids the batch-NOT_FOUND
 240:   // (which would also drop the project write because batch is atomic);
 241:   // the project write proceeds independently so the project/order list
 242:   // shows the first operator message even before the customer opens the
 243:   // chat (and creates the thread doc).
 244:   if (threadExists) {
 245:     const threadUpdate: Record<string, unknown> = {
 246:       lastMessagePreview: preview,
 247:       lastMessageAt: now,
 248:       updatedAt: now,
 249:     };
 250:     if (unreadField !== null) {
 251:       // NOT idempotent under at-least-once retry. See doc-comment.
 252:       threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
 253:     }
 254:     batch.update(threadRef, threadUpdate);
 255:   }
 256: 
 257:   try {
 258:     await batch.commit();
 259:   } catch (err: unknown) {
 260:     // Firestore Admin SDK rejects batch.update on a missing doc with a
 261:     // NOT_FOUND-class error. Treat as a defensive skip: the message is
 262:     // already written to the messages subcollection, but a parent /projects
 263:     // or /chatThreads doc is absent (typically because an operator wrote
 264:     // the first message before the customer-app created the chatThread).
 265:     // Logging warn (not error) keeps the function's success rate dashboards
 266:     // clean; the per-shop missing-parent rate should be the actual signal.
 267:     if (isNotFoundError(err)) {
 268:       logger.warn(
 269:         'updateMessagePreview: parent doc missing, skipping preview update',
 270:         {
 271:           shopId,
 272:           threadId,
 273:           messageId,
 274:           authorUid,
 275:           error: errorMessage(err),
 276:         },
 277:       );
 278:       return;
 279:     }
 280:     throw err;
 281:   }
 282:   logger.info('updateMessagePreview: applied', {
 283:     shopId,
 284:     threadId,
 285:     messageId,
 286:     unreadField,
 287:   });
 288: }
 289: 
 290: function isNotFoundError(err: unknown): boolean {
 291:   if (typeof err !== 'object' || err === null) return false;
 292:   const code = (err as { code?: unknown }).code;
 293:   if (code === 5 || code === 'NOT_FOUND') return true;
 294:   const message = (err as { message?: unknown }).message;
 295:   if (typeof message === 'string' && /NOT_FOUND|No document to update/i.test(message)) {
 296:     return true;
 297:   }
 298:   return false;
 299: }
 300: 
 301: function errorMessage(err: unknown): string {
 302:   if (err instanceof Error) return err.message;
 303:   if (typeof err === 'object' && err !== null) {
 304:     const m = (err as { message?: unknown }).message;
 305:     if (typeof m === 'string') return m;
 306:   }
 307:   return String(err);
 308: }
 309: 
 310: export const updateMessagePreview = onDocumentCreated(
 311:   {
 312:     region: 'asia-south1',
 313:     document: 'shops/{shopId}/chatThreads/{threadId}/messages/{messageId}',
 314:     memory: '256MiB',
 315:     timeoutSeconds: 30,
 316:   },
 317:   handleMessageCreate,
 318: );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$start=700; $end=830; $lines=Get-Content -Path firestore.rules; for($i=$start;$i -le $end;$i++){ '"'{0,4}: {1}' -f "'$i, $lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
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
 751:         // Update: participants may update metadata fields only â€” split
 752:         // by actor so each side can only mutate its OWN unread counter.
 753:         // shopId / customerUid / threadId are ownership fields â€” never
 754:         // in any branch's allowlist.
 755:         //
 756:         // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
 757:         // (phantom â€” no model attribute, no callers) to the canonical
 758:         // `unreadCountForShopkeeper` per chat_thread.dart:25.
 759:         //
 760:         // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
 761:         // shared allowlist let the thread customer write
 762:         // `unreadCountForShopkeeper` (the operator-owned counter), which
 763:         // would have allowed customers to spoof / clear the shopkeeper
 764:         // unread badge. Now:
 765:         //   - customer (resource.data.customerUid == auth.uid)
 766:         //     may write only `unreadCountForCustomer` + the preview
 767:         //     metadata fields.
 768:         //   - shop operator may write only `unreadCountForShopkeeper`
 769:         //     + the preview metadata fields.
 770:         // The CF (Admin SDK) bypasses rules and writes both sides as
 771:         // designed.
 772:         allow update: if isSignedIn()
 773:                       && shopIsWritable(shopId)
 774:                       && (
 775:                         // Customer branch â€” owns unreadCountForCustomer.
 776:                         (resource.data.customerUid == request.auth.uid
 777:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 778:                               'unreadCountForCustomer',
 779:                               'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 780:                             ]))
 781:                         ||
 782:                         // Operator branch â€” owns unreadCountForShopkeeper.
 783:                         (isShopOperator(shopId)
 784:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 785:                               'unreadCountForShopkeeper',
 786:                               'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 787:                             ]))
 788:                       );
 789: 
 790:         allow delete: if false;
 791: 
 792:         // -----------------------------------------------------------------
 793:         // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
 794:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
 795:         // Messages are immutable after create â€” only readByUids can update.
 796:         // -----------------------------------------------------------------
 797: 
 798:         match /messages/{messageId} {
 799:           // Read: look up the parent thread's customerUid to allow the thread
 800:           // owner (including anonymous users who have no shopId claim) and
 801:           // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
 802:           allow read: if isSignedIn()
 803:                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 804:                           || isShopOperator(shopId));
 805: 
 806:           // Create: only the thread's customerUid or a shop operator may post.
 807:           // authorUid must match the caller. shopIsWritable prevents writes
 808:           // into deactivated shops. The get() on the parent thread verifies
 809:           // membership without a separate collection lookup.
 810:           allow create: if isSignedIn()
 811:                         && shopIsWritable(shopId)
 812:                         && request.resource.data.authorUid == request.auth.uid
 813:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 814:                             || isShopOperator(shopId));
 815: 
 816:           // Update: ONLY readByUids (read-tracking). Caller must be the thread
 817:           // owner or a shop operator â€” same membership check as create.
 818:           allow update: if isSignedIn()
 819:                         && shopIsWritable(shopId)
 820:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 821:                             || isShopOperator(shopId))
 822:                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
 823: 
 824:           // Messages are immutable â€” never delete.
 825:           allow delete: if false;
 826:         }
 827:       }
 828: 
 829:       // ---------------------------------------------------------------------
 830:       // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "unreadCountFor(Operator|Shopkeeper|Customer)|lastMessagePreview|lastMessageAt|chatThreads" -n packages apps functions tools firestore.rules | Select-Object -First 300' in C:\Alok\Business Projects\Almira-Project
 succeeded in 491ms:
firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
firestore.rules:447:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
firestore.rules:477:                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
firestore.rules:522:                                'occasion', 'unreadCountForCustomer',
firestore.rules:628:                        // lastMessagePreview / lastMessageAt: written client-side by
firestore.rules:710:                              'unreadCountForShopkeeper',
firestore.rules:716:                              'lastMessagePreview', 'lastMessageAt'
firestore.rules:728:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
firestore.rules:733:      match /chatThreads/{threadId} {
firestore.rules:756:        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
firestore.rules:758:        // `unreadCountForShopkeeper` per chat_thread.dart:25.
firestore.rules:762:        // `unreadCountForShopkeeper` (the operator-owned counter), which
firestore.rules:766:        //     may write only `unreadCountForCustomer` + the preview
firestore.rules:768:        //   - shop operator may write only `unreadCountForShopkeeper`
firestore.rules:775:                        // Customer branch — owns unreadCountForCustomer.
firestore.rules:778:                              'unreadCountForCustomer',
firestore.rules:779:                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
firestore.rules:782:                        // Operator branch — owns unreadCountForShopkeeper.
firestore.rules:785:                              'unreadCountForShopkeeper',
firestore.rules:786:                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
firestore.rules:793:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
firestore.rules:803:                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:813:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:820:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
tools\src\seed_synthetic_shop_0.ts:195:    unreadCountForCustomer: 0,
tools\src\seed_synthetic_shop_0.ts:196:    unreadCountForShopkeeper: 0,
tools\src\seed_synthetic_shop_0.ts:222:  // 9. /shops/{shopId}/chatThreads/{threadId}
tools\src\seed_synthetic_shop_0.ts:223:  batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
tools\src\seed_synthetic_shop_0.ts:228:    lastMessageAt: new Date(),
tools\src\seed_synthetic_shop_0.ts:231:  // 10. /shops/{shopId}/chatThreads/{threadId}/messages/{msgId}
tools\src\seed_synthetic_shop_0.ts:233:    shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
tools\src\cross_tenant_integrity.test.ts:127:        .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:134:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:136:          // unreadCountForShopkeeper per chat_thread.dart:25.
tools\src\cross_tenant_integrity.test.ts:137:          unreadCountForShopkeeper: 1,
tools\src\cross_tenant_integrity.test.ts:138:          lastMessagePreview: 'नमस्ते',
tools\src\cross_tenant_integrity.test.ts:348:  'chatThreads',
tools\src\cross_tenant_integrity.test.ts:927:  // WS5.1 — chatThreads cross-tenant isolation (PR gate for shop #2)
tools\src\cross_tenant_integrity.test.ts:932:  describe('WS5.1 — chatThreads cross-tenant isolation', () => {
tools\src\cross_tenant_integrity.test.ts:933:    test('shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)', async () => {
tools\src\cross_tenant_integrity.test.ts:936:        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
tools\src\cross_tenant_integrity.test.ts:940:    test('shop_1 operator can read /shops/shop_1/chatThreads (own shop — no false positive)', async () => {
tools\src\cross_tenant_integrity.test.ts:943:        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
tools\src\cross_tenant_integrity.test.ts:961:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1226:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1227:          unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1253:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1254:          unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1292:      // /projects, /chatThreads, /decision_circles.
tools\src\cross_tenant_integrity.test.ts:1311:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1312:          unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1342:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1343:          unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1375:            unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1376:            unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1421:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1422:          unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1448:          unreadCountForCustomer: 0,
tools\src\cross_tenant_integrity.test.ts:1449:          unreadCountForShopkeeper: 0,
tools\src\cross_tenant_integrity.test.ts:1457:  describe('Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle', () => {
tools\src\cross_tenant_integrity.test.ts:1461:        db.collection('shops').doc('shop_0').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1473:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1486:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1501:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1513:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1521:      // unreadCountForShopkeeper (matches chat_thread.dart:25).
tools\src\cross_tenant_integrity.test.ts:1528:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1530:          .update({ unreadCountForShopkeeper: 0 }),
tools\src\cross_tenant_integrity.test.ts:1536:      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
tools\src\cross_tenant_integrity.test.ts:1545:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1547:          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
tools\src\cross_tenant_integrity.test.ts:1551:    test('Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)', async () => {
tools\src\cross_tenant_integrity.test.ts:1564:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1566:          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
tools\src\cross_tenant_integrity.test.ts:1570:    test('Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)', async () => {
tools\src\cross_tenant_integrity.test.ts:1573:      // (unreadCountForCustomer: 0) when they open the thread; operators
tools\src\cross_tenant_integrity.test.ts:1576:      // Note: setting unreadCountForCustomer to a value DIFFERENT from
tools\src\cross_tenant_integrity.test.ts:1585:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1587:          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
tools\src\cross_tenant_integrity.test.ts:1591:    test('Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)', async () => {
tools\src\cross_tenant_integrity.test.ts:1593:      // Seed has unreadCountForCustomer: 0; setting to 5 ensures the field
tools\src\cross_tenant_integrity.test.ts:1602:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1604:          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
tools\src\cross_tenant_integrity.test.ts:1616:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1640:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1658:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2103:            .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2126:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2147:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2162:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2176:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2386:    test('operator CAN write lastMessagePreview (transitional — Phase 3 CF target)', async () => {
tools\src\cross_tenant_integrity.test.ts:2397:          .update({ lastMessagePreview: '🎤 आवाज़ नोट', updatedAt: new Date() }),
tools\src\cross_tenant_integrity.test.ts:2401:    test('operator CAN write lastMessageAt (transitional — Phase 3 CF target)', async () => {
tools\src\cross_tenant_integrity.test.ts:2409:          .update({ lastMessageAt: new Date(), updatedAt: new Date() }),
packages\lib_core\test\cross_tenant_integrity_test.dart:199:          unreadCountForCustomer: 0,
packages\lib_core\test\cross_tenant_integrity_test.dart:202:        expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
packages\lib_core\test\cross_tenant_integrity_test.dart:207:        expect(map.keys, isNot(contains('lastMessageAt')));
packages\lib_core\test\cross_tenant_integrity_test.dart:224:        expect(map.keys, isNot(contains('lastMessageAt')));
packages\lib_core\test\cross_tenant_integrity_test.dart:230:          lastMessagePreview: 'hello',
packages\lib_core\test\cross_tenant_integrity_test.dart:231:          lastMessageAt: now,
packages\lib_core\test\cross_tenant_integrity_test.dart:234:        expect(map.keys, containsAll(['lastMessagePreview', 'lastMessageAt']));
packages\lib_core\test\cross_tenant_integrity_test.dart:370:            unreadCountForCustomer: 0,
functions\test\update_message_preview.test.ts:5://   1. text + customer    → preview written; unreadCountForShopkeeper += 1
functions\test\update_message_preview.test.ts:6://   2. text + bhaiya      → preview written; unreadCountForCustomer += 1
functions\test\update_message_preview.test.ts:66:      if (path.includes('/chatThreads/')) {
functions\test\update_message_preview.test.ts:238:  test('customer message (authorUid == thread.customerUid) → unreadCountForShopkeeper += 1', async () => {
functions\test\update_message_preview.test.ts:255:    expect(projectWrite!.lastMessagePreview).toBe('kab tak ready ho jayega?');
functions\test\update_message_preview.test.ts:257:    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
functions\test\update_message_preview.test.ts:259:    expect(threadWrite!.lastMessagePreview).toBe('kab tak ready ho jayega?');
functions\test\update_message_preview.test.ts:260:    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
functions\test\update_message_preview.test.ts:261:    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
functions\test\update_message_preview.test.ts:265:  test('operator message (authorUid != thread.customerUid) → unreadCountForCustomer += 1', async () => {
functions\test\update_message_preview.test.ts:277:    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
functions\test\update_message_preview.test.ts:278:    expect(threadWrite!.unreadCountForCustomer).toEqual({ _increment: 1 });
functions\test\update_message_preview.test.ts:279:    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
functions\test\update_message_preview.test.ts:299:    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
functions\test\update_message_preview.test.ts:300:    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
functions\test\update_message_preview.test.ts:301:    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
functions\test\update_message_preview.test.ts:316:    expect(projectWrite!.lastMessagePreview).toBe('🎤 आवाज़ नोट');
functions\test\update_message_preview.test.ts:331:    expect(projectWrite!.lastMessagePreview).toBe('Order locked');
functions\test\update_message_preview.test.ts:346:    expect(projectWrite!.lastMessagePreview).toBe('मूल्य प्रस्ताव: ₹18,500');
functions\test\update_message_preview.test.ts:359:    expect(findWrite('shops/shop_0/chatThreads/t-99')).toBeDefined();
functions\test\update_message_preview.test.ts:361:    expect(findWrite('shops/shop_1/chatThreads/t-99')).toBeUndefined();
functions\test\update_message_preview.test.ts:379:    expect(projectWrite!.lastMessagePreview).toBe('first message');
functions\test\update_message_preview.test.ts:381:    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
functions\test\update_message_preview.test.ts:416:    expect(projectWrite!.lastMessagePreview).toBe('mystery');
functions\test\update_message_preview.test.ts:417:    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
functions\test\update_message_preview.test.ts:418:    expect(threadWrite!.lastMessagePreview).toBe('mystery');
functions\test\update_message_preview.test.ts:420:    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
functions\test\update_message_preview.test.ts:421:    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
functions\test\update_message_preview.test.ts:436:    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
functions\test\update_message_preview.test.ts:443:    // malicious customer 'mallory' could create chatThreads/{victimsProj},
functions\test\update_message_preview.test.ts:455:    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
functions\test\update_message_preview.test.ts:471:    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
packages\lib_core\test\repositories\project_repo_test.dart:52:      'unreadCountForCustomer': 0,
packages\lib_core\test\repositories\project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
packages\lib_core\test\repositories\project_repo_test.dart:259:        'unreadCountForCustomer': 0,
packages\lib_core\test\repositories\project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,
functions\test\join_decision_circle.test.ts:78:    if (sub === 'projects' || sub === 'chatThreads') {
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:104:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:133:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:190:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:235:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:311:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:353:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:417:            .collection('chatThreads')
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33:  //   unreadCountForShopkeeper: 5,
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:38:  //   lastMessagePreview: 'oops',
packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:56:  // const illegalSystemPatch = ProjectSystemPatch(lastMessagePreview: 'oops');
functions\src\update_message_preview.ts:5://   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
functions\src\update_message_preview.ts:9://   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
functions\src\update_message_preview.ts:12://        - authorRole == 'customer' → unreadCountForShopkeeper += 1
functions\src\update_message_preview.ts:13://        - authorRole in {bhaiya, beta, munshi} → unreadCountForCustomer += 1
functions\src\update_message_preview.ts:27:// a newer message's CF and overwrite the newer preview / lastMessageAt
functions\src\update_message_preview.ts:31:// lastMessageAt + compare with message.sentAt before write — same Phase
functions\src\update_message_preview.ts:35:// batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
functions\src\update_message_preview.ts:53:// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
functions\src\update_message_preview.ts:55:// of the rules included a phantom `unreadCountForOperator` field with no
functions\src\update_message_preview.ts:62://   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
functions\src\update_message_preview.ts:126:  const threadRef = shopRef.collection('chatThreads').doc(threadId);
functions\src\update_message_preview.ts:142:  //     malicious customer could create chatThreads/{victimProjectId},
functions\src\update_message_preview.ts:202:    | 'unreadCountForShopkeeper'
functions\src\update_message_preview.ts:203:    | 'unreadCountForCustomer'
functions\src\update_message_preview.ts:208:      unreadField = 'unreadCountForShopkeeper';
functions\src\update_message_preview.ts:211:      unreadField = 'unreadCountForCustomer';
functions\src\update_message_preview.ts:233:    lastMessagePreview: preview,
functions\src\update_message_preview.ts:234:    lastMessageAt: now,
functions\src\update_message_preview.ts:246:      lastMessagePreview: preview,
functions\src\update_message_preview.ts:247:      lastMessageAt: now,
functions\src\update_message_preview.ts:263:    // or /chatThreads doc is absent (typically because an operator wrote
functions\src\update_message_preview.ts:313:    document: 'shops/{shopId}/chatThreads/{threadId}/messages/{messageId}',
functions\src\multi_tenant_audit.ts:26:  'chatThreads',
packages\lib_core\lib\src\adapters\comms_channel.dart:172:  /// `shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
functions\src\join_decision_circle.ts:309:          .collection('chatThreads')
functions\src\join_decision_circle.ts:338:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:258:            // B1.7 AC #6: update Project lastMessagePreview.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:261:            // lastMessagePreview/lastMessageAt are in the operator firestore.rules
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:269:              'lastMessagePreview': '🎤 आवाज़ नोट',
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:270:              'lastMessageAt': FieldValue.serverTimestamp(),
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:143:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:211:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:253:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:287:        .collection('chatThreads')
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:5://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  /// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:49:  /// Note: the deployed Firestore rules use `chatThreads` (camelCase) per
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:        .collection('chatThreads')
packages\lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — Freezed model for /shops/{shopId}/chatThreads/{threadId}.
packages\lib_core\lib\src\models\chat_thread.dart:22:    DateTime? lastMessageAt,
packages\lib_core\lib\src\models\chat_thread.dart:23:    String? lastMessagePreview,
packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
packages\lib_core\lib\src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
packages\lib_core\lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages\lib_core\lib\src\models\project_patch.dart:373:/// All three fields maintain monotonic invariants — `lastMessageAt` uses
packages\lib_core\lib\src\models\project_patch.dart:378:    String? lastMessagePreview,
packages\lib_core\lib\src\models\project_patch.dart:379:    DateTime? lastMessageAt,
packages\lib_core\lib\src\models\project_patch.dart:387:    if (lastMessagePreview != null) {
packages\lib_core\lib\src\models\project_patch.dart:388:      out['lastMessagePreview'] = lastMessagePreview;
packages\lib_core\lib\src\models\project_patch.dart:390:    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
packages\lib_core\lib\src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages\lib_core\lib\src\models\chat_thread_patch.dart:7://   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages\lib_core\lib\src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages\lib_core\lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages\lib_core\lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages\lib_core\lib\src\models\chat_thread_patch.dart:56:    DateTime? lastMessageAt,
packages\lib_core\lib\src\models\chat_thread_patch.dart:57:    String? lastMessagePreview,
packages\lib_core\lib\src\models\chat_thread_patch.dart:64:    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
packages\lib_core\lib\src\models\chat_thread_patch.dart:65:    if (lastMessagePreview != null) {
packages\lib_core\lib\src\models\chat_thread_patch.dart:66:      out['lastMessagePreview'] = lastMessagePreview;
packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
packages\lib_core\lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages\lib_core\lib\src\models\project.dart:125:    String? lastMessagePreview,
packages\lib_core\lib\src\models\project.dart:129:    DateTime? lastMessageAt,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:42:    'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
packages\lib_core\lib\src\models\message.dart:4://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:29:      .collection('chatThreads');
apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:363:            if (project.lastMessagePreview != null) ...[
apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:366:                project.lastMessagePreview!,
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:49:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\orders\order_list_screen.dart:54:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps\customer_app\lib\features\orders\order_list_screen.dart:203:            if (project.lastMessagePreview != null) ...[
apps\customer_app\lib\features\orders\order_list_screen.dart:206:                project.lastMessagePreview!,
apps\customer_app\lib\features\orders\order_detail_screen.dart:59:      'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$paths=@('"'apps/customer_app/lib/features/chat/chat_controller.dart','apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart','apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart','packages/lib_core/lib/src/models/chat_thread_patch.dart','packages/lib_core/lib/src/repositories/chat_thread_repo.dart','packages/lib_core/lib/src/repositories/project_repo.dart'); foreach("'$p in $paths){ Write-Output "--- $p"; $i=0; Get-Content $p | ForEach-Object { $i++; if($i -le 520){ '"'{0,4}: {1}' -f "'$i, $_ } } | Select-Object -First 520 }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 542ms:
--- apps/customer_app/lib/features/chat/chat_controller.dart
   1: // =============================================================================
   2: // ChatController â€” Riverpod controller for the customer-side chat.
   3: //
   4: // Responsibilities:
   5: //   1. Ensure ChatThread document exists for the project (create if missing)
   6: //   2. Listen to real-time Firestore message stream (P2.4 AC #8)
   7: //   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
   8: //   4. Paginate older messages â€” limit(20), infinite scroll (P2.4 AC #4)
   9: //
  10: // Per Standing Rule 11:
  11: //   - ChatThread writes via ChatThreadParticipantPatch ONLY
  12: //   - Message documents are written directly (immutable after create per SAD Â§6)
  13: //
  14: // Per P2.5 AC #4:
  15: //   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
  16: //   - These are system-owned fields â€” in v1 the Cloud Function handles them.
  17: //     The controller writes the Message only; the Cloud Function triggers
  18: //     on new messages to update the Project and ChatThread system fields.
  19: // =============================================================================
  20: 
  21: import 'dart:async';
  22: 
  23: import 'package:cloud_firestore/cloud_firestore.dart';
  24: import 'package:customer_app/features/project/draft_controller.dart';
  25: import 'package:customer_app/main.dart';
  26: import 'package:flutter_riverpod/flutter_riverpod.dart';
  27: import 'package:lib_core/lib_core.dart';
  28: import 'package:logging/logging.dart';
  29: 
  30: /// State for the chat screen.
  31: class ChatState {
  32:   const ChatState({
  33:     required this.messages,
  34:     required this.pendingMessageIds,
  35:     required this.thread,
  36:     this.isLoadingOlder = false,
  37:     this.hasOlderMessages = true,
  38:   });
  39: 
  40:   /// All messages currently visible, ordered oldest-to-newest.
  41:   final List<Message> messages;
  42: 
  43:   /// Message IDs that are pending Firestore confirmation (optimistic UI).
  44:   final Set<String> pendingMessageIds;
  45: 
  46:   /// The ChatThread document, or null if not yet created.
  47:   final ChatThread? thread;
  48: 
  49:   /// True while fetching older messages for pagination.
  50:   final bool isLoadingOlder;
  51: 
  52:   /// False once we've loaded all messages (no more pagination).
  53:   final bool hasOlderMessages;
  54: 
  55:   ChatState copyWith({
  56:     List<Message>? messages,
  57:     Set<String>? pendingMessageIds,
  58:     ChatThread? thread,
  59:     bool? isLoadingOlder,
  60:     bool? hasOlderMessages,
  61:   }) {
  62:     return ChatState(
  63:       messages: messages ?? this.messages,
  64:       pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
  65:       thread: thread ?? this.thread,
  66:       isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
  67:       hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
  68:     );
  69:   }
  70: }
  71: 
  72: /// Family provider â€” one controller per projectId.
  73: final chatControllerProvider =
  74:     AsyncNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  75:   ChatController.new,
  76: );
  77: 
  78: class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
  79:   static final Logger _log = Logger('ChatController');
  80:   StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;
  81: 
  82:   /// CR #2: lock to prevent double-tap on Accept button.
  83:   bool _acceptingProposal = false;
  84: 
  85:   String get _projectId => arg;
  86: 
  87:   @override
  88:   Future<ChatState> build(String arg) async {
  89:     ref.onDispose(() {
  90:       _messagesSub?.cancel();
  91:     });
  92: 
  93:     final shopId = ref.read(shopIdProviderProvider).shopId;
  94:     final firestore = FirebaseFirestore.instance;
  95:     final authProvider = ref.read(authProviderInstanceProvider);
  96:     final user = authProvider.currentUser;
  97: 
  98:     if (user == null) {
  99:       return const ChatState(
 100:         messages: [],
 101:         pendingMessageIds: {},
 102:         thread: null,
 103:       );
 104:     }
 105: 
 106:     // Ensure ChatThread exists (create if missing).
 107:     final threadRef = firestore
 108:         .collection('shops')
 109:         .doc(shopId)
 110:         .collection('chatThreads')
 111:         .doc(_projectId);
 112: 
 113:     final threadSnap = await threadRef.get();
 114:     ChatThread? thread;
 115: 
 116:     if (threadSnap.exists) {
 117:       thread = ChatThread.fromJson(<String, dynamic>{
 118:         ...threadSnap.data()!,
 119:         'threadId': _projectId,
 120:       });
 121:     } else {
 122:       // Create the chat thread document.
 123:       final threadData = <String, dynamic>{
 124:         'threadId': _projectId,
 125:         'shopId': shopId,
 126:         'projectId': _projectId,
 127:         'customerUid': user.uid,
 128:         'customerDisplayName': user.displayName ?? '',
 129:         'participantUids': [user.uid],
 130:         'createdAt': FieldValue.serverTimestamp(),
 131:         'unreadCountForCustomer': 0,
 132:         'unreadCountForShopkeeper': 0,
 133:       };
 134:       await threadRef.set(threadData);
 135:       thread = ChatThread(
 136:         threadId: _projectId,
 137:         shopId: shopId,
 138:         projectId: _projectId,
 139:         customerUid: user.uid,
 140:         customerDisplayName: user.displayName ?? '',
 141:         participantUids: [user.uid],
 142:         createdAt: DateTime.now(),
 143:       );
 144:     }
 145: 
 146:     // Reset customer unread count on open.
 147:     final chatThreadRepo = ChatThreadRepo(
 148:       firestore: firestore,
 149:       shopIdProvider: ShopIdProvider(shopId),
 150:     );
 151:     await chatThreadRepo.applyParticipantPatch(
 152:       _projectId,
 153:       const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
 154:     );
 155: 
 156:     // Start listening to messages in real-time.
 157:     _startMessageListener(firestore, shopId);
 158: 
 159:     // Fetch initial batch of messages.
 160:     final initialMessages = await _fetchMessages(firestore, shopId);
 161: 
 162:     return ChatState(
 163:       messages: initialMessages,
 164:       pendingMessageIds: const {},
 165:       thread: thread,
 166:       hasOlderMessages: initialMessages.length >= 20,
 167:     );
 168:   }
 169: 
 170:   /// Send a text message with optimistic UI.
 171:   Future<void> sendText(String text) async {
 172:     final current = state.valueOrNull;
 173:     if (current == null) return;
 174: 
 175:     final authProvider = ref.read(authProviderInstanceProvider);
 176:     final user = authProvider.currentUser;
 177:     if (user == null) return;
 178: 
 179:     final shopId = ref.read(shopIdProviderProvider).shopId;
 180:     final firestore = FirebaseFirestore.instance;
 181: 
 182:     final messageId = firestore.collection('_').doc().id;
 183:     final now = DateTime.now();
 184: 
 185:     // Optimistic message â€” appears immediately with pending status.
 186:     final optimisticMessage = Message(
 187:       messageId: messageId,
 188:       shopId: shopId,
 189:       threadId: _projectId,
 190:       projectId: _projectId,
 191:       authorUid: user.uid,
 192:       authorRole: MessageAuthorRole.customer,
 193:       type: MessageType.text,
 194:       sentAt: now,
 195:       textBody: text,
 196:     );
 197: 
 198:     // Update state optimistically.
 199:     state = AsyncData(current.copyWith(
 200:       messages: [...current.messages, optimisticMessage],
 201:       pendingMessageIds: {...current.pendingMessageIds, messageId},
 202:     ));
 203: 
 204:     // Write to Firestore.
 205:     try {
 206:       await firestore
 207:           .collection('shops')
 208:           .doc(shopId)
 209:           .collection('chatThreads')
 210:           .doc(_projectId)
 211:           .collection('messages')
 212:           .doc(messageId)
 213:           .set({
 214:         'messageId': messageId,
 215:         'shopId': shopId,
 216:         'threadId': _projectId,
 217:         'projectId': _projectId,
 218:         'authorUid': user.uid,
 219:         'authorRole': 'customer',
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
 461: 
 462:   void _startMessageListener(
 463:     FirebaseFirestore firestore,
 464:     String shopId,
 465:   ) {
 466:     _messagesSub?.cancel();
 467:     _messagesSub = firestore
 468:         .collection('shops')
 469:         .doc(shopId)
 470:         .collection('chatThreads')
 471:         .doc(_projectId)
 472:         .collection('messages')
 473:         .orderBy('sentAt')
 474:         .limitToLast(20)
 475:         .snapshots()
 476:         .listen((snap) {
 477:       final messages = snap.docs.map((doc) {
 478:         return Message.fromJson(<String, dynamic>{
 479:           ...doc.data(),
 480:           'messageId': doc.id,
 481:         });
 482:       }).toList();
 483: 
 484:       final current = state.valueOrNull;
 485:       if (current == null) return;
 486: 
 487:       // Reconcile: keep older messages from pagination, update recent 20.
 488:       final olderMessages = current.messages
 489:           .where((m) =>
 490:               !messages.any((rm) => rm.messageId == m.messageId) &&
 491:               !current.pendingMessageIds.contains(m.messageId))
 492:           .toList();
 493: 
 494:       // Remove confirmed messages from pending set.
 495:       final confirmedIds = messages.map((m) => m.messageId).toSet();
 496:       final newPending = current.pendingMessageIds
 497:           .where((id) => !confirmedIds.contains(id))
 498:           .toSet();
 499: 
 500:       // Keep pending optimistic messages that haven't been confirmed yet.
 501:       final pendingMessages = current.messages
 502:           .where((m) => newPending.contains(m.messageId))
 503:           .toList();
 504: 
 505:       final merged = [...olderMessages, ...messages, ...pendingMessages];
 506: 
 507:       state = AsyncData(current.copyWith(
 508:         messages: merged,
 509:         pendingMessageIds: newPending,
 510:       ));
 511:     });
 512:   }
 513: }
--- apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart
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
--- apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
   1: // =============================================================================
   2: // ShopkeeperChatScreen â€” wraps lib_core ChatScreen for shopkeeper ops app.
   3: //
   4: // Per S4.8:
   5: //   AC #1: Text input + voice note button (voice deferred to B1.7)
   6: //   AC #2: Messages sent as authorRole: "bhaiya"
   7: //   AC #4: Price proposal sending UI (bottom sheet)
   8: //   AC #5: Operator name appears next to messages
   9: //
  10: // This screen also wires the "propose price" button that opens a
  11: // bottom sheet for selecting a line item and entering a proposed price.
  12: // =============================================================================
  13: 
  14: import 'package:cloud_firestore/cloud_firestore.dart';
  15: import 'package:flutter/material.dart';
  16: import 'package:flutter_riverpod/flutter_riverpod.dart';
  17: import 'package:go_router/go_router.dart';
  18: import 'package:lib_core/lib_core.dart';
  19: 
  20: import 'package:shopkeeper_app/features/auth/auth_controller.dart';
  21: import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
  22: import 'package:shopkeeper_app/features/orders/project_detail_screen.dart';
  23: import 'package:shopkeeper_app/features/voice/voice_recorder_widget.dart';
  24: import 'package:shopkeeper_app/main.dart';
  25: 
  26: /// Shopkeeper-side chat screen.
  27: class ShopkeeperChatScreen extends ConsumerWidget {
  28:   const ShopkeeperChatScreen({
  29:     super.key,
  30:     required this.projectId,
  31:   });
  32: 
  33:   final String projectId;
  34: 
  35:   @override
  36:   Widget build(BuildContext context, WidgetRef ref) {
  37:     final strings = const AppStringsHi();
  38:     final chatAsync = ref.watch(shopkeeperChatControllerProvider(projectId));
  39:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
  40:     final currentUser = authProvider.currentUser;
  41: 
  42:     if (currentUser == null) {
  43:       return Scaffold(
  44:         backgroundColor: YugmaColors.background,
  45:         body: Center(
  46:           child: Text(strings.opsAppNotAuthorized,
  47:               style: TextStyle(fontFamily: YugmaFonts.devaBody)),
  48:         ),
  49:       );
  50:     }
  51: 
  52:     // Generate order suffix.
  53:     final orderSuffix = projectId.length >= 3
  54:         ? projectId.substring(projectId.length - 3).toUpperCase()
  55:         : projectId.toUpperCase();
  56:     final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);
  57: 
  58:     return chatAsync.when(
  59:       loading: () => Scaffold(
  60:         backgroundColor: YugmaColors.background,
  61:         appBar: AppBar(
  62:           backgroundColor: YugmaColors.primary,
  63:           foregroundColor: YugmaColors.textOnPrimary,
  64:           title: Text(threadTitle,
  65:               style: TextStyle(fontFamily: YugmaFonts.devaBody)),
  66:         ),
  67:         body: Center(
  68:           child: CircularProgressIndicator(color: YugmaColors.primary),
  69:         ),
  70:       ),
  71:       error: (err, _) => Scaffold(
  72:         backgroundColor: YugmaColors.background,
  73:         body: Center(child: Text(err.toString())),
  74:       ),
  75:       data: (chatState) {
  76:         final deliveryStatuses = <String, MessageDeliveryStatus>{};
  77:         for (final msg in chatState.messages) {
  78:           deliveryStatuses[msg.messageId] =
  79:               chatState.pendingMessageIds.contains(msg.messageId)
  80:                   ? MessageDeliveryStatus.pending
  81:                   : MessageDeliveryStatus.delivered;
  82:         }
  83: 
  84:         return Scaffold(
  85:           backgroundColor: YugmaColors.background,
  86:           body: Column(
  87:             children: [
  88:               // Chat screen takes most of the space
  89:               Expanded(
  90:                 child: ChatScreen(
  91:                   threadTitle: threadTitle,
  92:                   strings: strings,
  93:                   currentUserUid: currentUser.uid,
  94:                   messages: chatState.messages,
  95:                   deliveryStatuses: deliveryStatuses,
  96:                   isLoadingOlder: chatState.isLoadingOlder,
  97:                   onSendText: (text) {
  98:                     ref
  99:                         .read(shopkeeperChatControllerProvider(projectId)
 100:                             .notifier)
 101:                         .sendText(text);
 102:                   },
 103:                   onBack: () => context.pop(),
 104:                 ),
 105:               ),
 106:               // "Propose price" button bar
 107:               _ProposePriceBar(
 108:                 projectId: projectId,
 109:                 strings: strings,
 110:               ),
 111:             ],
 112:           ),
 113:         );
 114:       },
 115:     );
 116:   }
 117: }
 118: 
 119: /// Bottom bar with "propose price" button.
 120: class _ProposePriceBar extends ConsumerWidget {
 121:   const _ProposePriceBar({
 122:     required this.projectId,
 123:     required this.strings,
 124:   });
 125: 
 126:   final String projectId;
 127:   final AppStrings strings;
 128: 
 129:   @override
 130:   Widget build(BuildContext context, WidgetRef ref) {
 131:     return Container(
 132:       decoration: BoxDecoration(
 133:         color: YugmaColors.surface,
 134:         border: Border(top: BorderSide(color: YugmaColors.divider)),
 135:       ),
 136:       padding: const EdgeInsets.symmetric(
 137:         horizontal: YugmaSpacing.s4,
 138:         vertical: YugmaSpacing.s2,
 139:       ),
 140:       child: SafeArea(
 141:         top: false,
 142:         child: Row(
 143:           children: [
 144:             // B1.7 AC #1: voice note button, always visible
 145:             SizedBox(
 146:               height: YugmaSpacing.s12,
 147:               child: OutlinedButton.icon(
 148:                 onPressed: () => _showVoiceRecorder(context, ref),
 149:                 icon: const Icon(Icons.mic, size: 20),
 150:                 label: const Text('ðŸŽ¤'),
 151:                 style: OutlinedButton.styleFrom(
 152:                   foregroundColor: YugmaColors.primary,
 153:                   side: BorderSide(color: YugmaColors.primary),
 154:                   shape: RoundedRectangleBorder(
 155:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 156:                   ),
 157:                 ),
 158:               ),
 159:             ),
 160:             const SizedBox(width: YugmaSpacing.s2),
 161:             // Propose price button
 162:             Expanded(
 163:               child: SizedBox(
 164:                 height: YugmaSpacing.s12,
 165:                 child: OutlinedButton.icon(
 166:                   onPressed: () => _showProposePriceSheet(context, ref),
 167:                   icon: const Icon(Icons.local_offer_outlined, size: 20),
 168:                   label: Text(strings.proposePriceButton),
 169:                   style: OutlinedButton.styleFrom(
 170:                     foregroundColor: YugmaColors.accent,
 171:                     side: BorderSide(color: YugmaColors.accent),
 172:                     textStyle: TextStyle(
 173:                       fontFamily: YugmaFonts.devaBody,
 174:                       fontSize: YugmaTypeScale.body,
 175:                       fontWeight: FontWeight.w600,
 176:                     ),
 177:                     shape: RoundedRectangleBorder(
 178:                       borderRadius: BorderRadius.circular(YugmaRadius.md),
 179:                     ),
 180:                   ),
 181:                 ),
 182:               ),
 183:             ),
 184:           ],
 185:         ),
 186:       ),
 187:     );
 188:   }
 189: 
 190:   /// B1.7 AC #1â€“6: open voice recorder, upload, create Message + VoiceNote doc.
 191:   void _showVoiceRecorder(BuildContext context, WidgetRef ref) {
 192:     showModalBottomSheet<void>(
 193:       context: context,
 194:       isScrollControlled: true,
 195:       backgroundColor: YugmaColors.surface,
 196:       shape: const RoundedRectangleBorder(
 197:         borderRadius: BorderRadius.vertical(
 198:           top: Radius.circular(YugmaRadius.lg),
 199:         ),
 200:       ),
 201:       builder: (ctx) => VoiceRecorderWidget(
 202:         onCancel: () => Navigator.of(ctx).pop(),
 203:         onSend: (result) async {
 204:           Navigator.of(ctx).pop();
 205: 
 206:           final shopId = ref.read(shopIdProviderProvider).shopId;
 207:           final authState = ref.read(opsAuthControllerProvider).value;
 208:           final op = authState?.operator;
 209:           if (op == null) return;
 210: 
 211:           final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';
 212: 
 213:           try {
 214:             // Step 1: Upload audio via shared MediaStore provider.
 215:             final mediaStore = ref.read(mediaStoreProvider);
 216:             await mediaStore.uploadVoiceNote(
 217:               bytes: result.bytes,
 218:               shopId: shopId,
 219:               voiceNoteId: voiceNoteId,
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
 361:   Widget build(BuildContext context) {
 362:     return Padding(
 363:       padding: EdgeInsets.only(
 364:         left: YugmaSpacing.s4,
 365:         right: YugmaSpacing.s4,
 366:         top: YugmaSpacing.s4,
 367:         bottom: MediaQuery.of(context).viewInsets.bottom + YugmaSpacing.s4,
 368:       ),
 369:       child: Column(
 370:         mainAxisSize: MainAxisSize.min,
 371:         crossAxisAlignment: CrossAxisAlignment.start,
 372:         children: [
 373:           // "Which item?" prompt
 374:           Text(
 375:             widget.strings.proposalSelectItemPrompt,
 376:             style: TextStyle(
 377:               fontFamily: YugmaFonts.devaBody,
 378:               fontSize: YugmaTypeScale.bodyLarge,
 379:               fontWeight: FontWeight.w600,
 380:               color: YugmaColors.textPrimary,
 381:             ),
 382:           ),
 383:           const SizedBox(height: YugmaSpacing.s3),
 384:           // Line item selection
 385:           ...widget.lineItems.map((item) {
 386:             final isSelected = _selectedLineItemId == item.lineItemId;
 387:             return Padding(
 388:               padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
 389:               child: GestureDetector(
 390:                 onTap: () {
 391:                   setState(() {
 392:                     _selectedLineItemId = item.lineItemId;
 393:                   });
 394:                 },
 395:                 child: Container(
 396:                   padding: const EdgeInsets.all(YugmaSpacing.s3),
 397:                   decoration: BoxDecoration(
 398:                     color: isSelected
 399:                         ? YugmaColors.primary.withValues(alpha: 0.08)
 400:                         : YugmaColors.surface,
 401:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 402:                     border: Border.all(
 403:                       color: isSelected
 404:                           ? YugmaColors.primary
 405:                           : YugmaColors.divider,
 406:                       width: isSelected ? 2 : 1,
 407:                     ),
 408:                   ),
 409:                   child: Row(
 410:                     children: [
 411:                       Expanded(
 412:                         child: Text(
 413:                           item.skuName,
 414:                           style: TextStyle(
 415:                             fontFamily: YugmaFonts.devaBody,
 416:                             fontSize: YugmaTypeScale.body,
 417:                             color: YugmaColors.textPrimary,
 418:                           ),
 419:                         ),
 420:                       ),
 421:                       Text(
 422:                         'â‚¹${item.unitPriceInr}',
 423:                         style: TextStyle(
 424:                           fontFamily: YugmaFonts.mono,
 425:                           fontSize: YugmaTypeScale.caption,
 426:                           color: YugmaColors.textSecondary,
 427:                         ),
 428:                       ),
 429:                     ],
 430:                   ),
 431:                 ),
 432:               ),
 433:             );
 434:           }),
 435:           const SizedBox(height: YugmaSpacing.s3),
 436:           // Price input
 437:           Text(
 438:             widget.strings.proposalPriceInputLabel,
 439:             style: TextStyle(
 440:               fontFamily: YugmaFonts.devaBody,
 441:               fontSize: YugmaTypeScale.body,
 442:               color: YugmaColors.textSecondary,
 443:             ),
 444:           ),
 445:           const SizedBox(height: YugmaSpacing.s2),
 446:           TextField(
 447:             controller: _priceController,
 448:             keyboardType: TextInputType.number,
 449:             style: TextStyle(
 450:               fontFamily: YugmaFonts.mono,
 451:               fontSize: YugmaTypeScale.bodyLarge,
 452:             ),
 453:             decoration: InputDecoration(
 454:               prefixText: 'â‚¹ ',
 455:               border: OutlineInputBorder(
 456:                 borderRadius: BorderRadius.circular(YugmaRadius.md),
 457:               ),
 458:               focusedBorder: OutlineInputBorder(
 459:                 borderRadius: BorderRadius.circular(YugmaRadius.md),
 460:                 borderSide: BorderSide(color: YugmaColors.primary, width: 2),
 461:               ),
 462:             ),
 463:           ),
 464:           const SizedBox(height: YugmaSpacing.s4),
 465:           // Send button
 466:           SizedBox(
 467:             height: YugmaSpacing.s12,
 468:             width: double.infinity,
 469:             child: ElevatedButton(
 470:               onPressed: _canSend ? _handleSend : null,
 471:               style: ElevatedButton.styleFrom(
 472:                 backgroundColor: YugmaColors.primary,
 473:                 foregroundColor: YugmaColors.textOnPrimary,
 474:                 disabledBackgroundColor: YugmaColors.divider,
 475:                 textStyle: TextStyle(
 476:                   fontFamily: YugmaFonts.devaBody,
 477:                   fontSize: YugmaTypeScale.body,
 478:                   fontWeight: FontWeight.w600,
 479:                 ),
 480:                 shape: RoundedRectangleBorder(
 481:                   borderRadius: BorderRadius.circular(YugmaRadius.md),
 482:                 ),
 483:               ),
 484:               child: Text(widget.strings.proposalSendButton),
 485:             ),
 486:           ),
 487:         ],
 488:       ),
 489:     );
 490:   }
 491: 
 492:   bool get _canSend {
 493:     if (_selectedLineItemId == null) return false;
 494:     final price = int.tryParse(_priceController.text.trim());
 495:     return price != null && price > 0;
 496:   }
 497: 
 498:   void _handleSend() {
 499:     final price = int.tryParse(_priceController.text.trim());
 500:     if (_selectedLineItemId == null || price == null || price <= 0) return;
 501:     widget.onSend(_selectedLineItemId!, price);
 502:   }
 503: }
--- packages/lib_core/lib/src/models/chat_thread_patch.dart
   1: // =============================================================================
   2: // ChatThread patches â€” partition discipline for ChatThread writes.
   3: //
   4: // Per PRD Standing Rule 11 and SAD Â§9, same shape as Project patches:
   5: //   - Participant (customer) patches: unreadCountForCustomer only
   6: //   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
   7: //   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
   8: //
   9: // See `project_patch.dart` for the design rationale on why these are three
  10: // separate classes, not one sealed union.
  11: // =============================================================================
  12: 
  13: import 'package:freezed_annotation/freezed_annotation.dart';
  14: 
  15: part 'chat_thread_patch.freezed.dart';
  16: 
  17: @freezed
  18: class ChatThreadParticipantPatch with _$ChatThreadParticipantPatch {
  19:   const factory ChatThreadParticipantPatch({
  20:     int? unreadCountForCustomer,
  21:   }) = _ChatThreadParticipantPatch;
  22: 
  23:   const ChatThreadParticipantPatch._();
  24: 
  25:   Map<String, Object?> toFirestoreMap() {
  26:     final out = <String, Object?>{};
  27:     if (unreadCountForCustomer != null) {
  28:       out['unreadCountForCustomer'] = unreadCountForCustomer;
  29:     }
  30:     return out;
  31:   }
  32: }
  33: 
  34: @freezed
  35: class ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
  36:   const factory ChatThreadOperatorPatch({
  37:     int? unreadCountForShopkeeper,
  38:     List<String>? participantUids,
  39:   }) = _ChatThreadOperatorPatch;
  40: 
  41:   const ChatThreadOperatorPatch._();
  42: 
  43:   Map<String, Object?> toFirestoreMap() {
  44:     final out = <String, Object?>{};
  45:     if (unreadCountForShopkeeper != null) {
  46:       out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
  47:     }
  48:     if (participantUids != null) out['participantUids'] = participantUids;
  49:     return out;
  50:   }
  51: }
  52: 
  53: @freezed
  54: class ChatThreadSystemPatch with _$ChatThreadSystemPatch {
  55:   const factory ChatThreadSystemPatch({
  56:     DateTime? lastMessageAt,
  57:     String? lastMessagePreview,
  58:   }) = _ChatThreadSystemPatch;
  59: 
  60:   const ChatThreadSystemPatch._();
  61: 
  62:   Map<String, Object?> toFirestoreMap() {
  63:     final out = <String, Object?>{};
  64:     if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
  65:     if (lastMessagePreview != null) {
  66:       out['lastMessagePreview'] = lastMessagePreview;
  67:     }
  68:     return out;
  69:   }
  70: }
--- packages/lib_core/lib/src/repositories/chat_thread_repo.dart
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
--- packages/lib_core/lib/src/repositories/project_repo.dart
   1: // =============================================================================
   2: // ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
   3: //
   4: // Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes
   5: // partition-scoped typed write methods â€” there is no generic
   6: // `updateProject(Map<String, dynamic>)` method. Static analysis enforces
   7: // that nowhere in the codebase does a Firestore `.update({...})` call target
   8: // the `projects` path.
   9: //
  10: // Typed partition-write methods:
  11: //   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   â€” customer_app
  12: //   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   â€” shopkeeper_app
  13: //   3. applySystemPatch(projectId, ProjectSystemPatch)       â€” Cloud Functions
  14: //
  15: // Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
  16: //   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)
  17: //      â€” the one customer cross-partition mutation: draft â†’ cancelled.
  18: //      Gated by a security rule on `resource.data.state == 'draft'`.
  19: //      Wrapped in a Firestore transaction that re-verifies server-side.
  20: //
  21: // **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly
  22: // three write methods". The spirit of the rule is "no generic Map-based
  23: // update method that defeats partition enforcement" â€” and that spirit is
  24: // fully preserved here (every method takes a typed patch, no Maps). The
  25: // 4th method covers the explicit PRD edge case #1 and is itself typed.
  26: // The count discrepancy is acknowledged as a Sprint 2.1 code-review
  27: // clarification â€” see queued PRD patch note to bump AC #2 wording from
  28: // "exactly three" to "exactly three partition writes + one typed
  29: // cross-partition cancel for edge case #1".
  30: //
  31: // Partition enforcement:
  32: //   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch
  33: //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
  34: //   Cloud Functions import only ProjectSystemPatch
  35: //
  36: // Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.
  37: // =============================================================================
  38: 
  39: import 'package:cloud_firestore/cloud_firestore.dart';
  40: import 'package:logging/logging.dart';
  41: 
  42: import '../models/line_item.dart';
  43: import '../models/project.dart';
  44: import '../models/project_patch.dart';
  45: import '../services/read_budget_meter.dart';
  46: import '../shop_id_provider.dart';
  47: 
  48: /// Exceptions thrown when a patch violates a runtime invariant that the type
  49: /// system couldn't catch (e.g. transaction failure, cross-partition attempt
  50: /// from a reflection-based code path, forbidden state transition).
  51: class ProjectRepoException implements Exception {
  52:   const ProjectRepoException(this.code, this.message);
  53:   final String code;
  54:   final String message;
  55:   @override
  56:   String toString() => 'ProjectRepoException($code): $message';
  57: }
  58: 
  59: /// The Project repository.
  60: ///
  61: /// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The
  62: /// `shopId` is resolved from the provider at every write so there is no
  63: /// risk of a repository instance leaking between tenants in the test suite.
  64: class ProjectRepo {
  65:   ProjectRepo({
  66:     required FirebaseFirestore firestore,
  67:     required ShopIdProvider shopIdProvider,
  68:     ReadBudgetMeter? meter,
  69:   })  : _firestore = firestore,
  70:         _shopIdProvider = shopIdProvider,
  71:         _meter = meter;
  72: 
  73:   final FirebaseFirestore _firestore;
  74:   final ShopIdProvider _shopIdProvider;
  75:   final ReadBudgetMeter? _meter;
  76:   static final Logger _log = Logger('ProjectRepo');
  77: 
  78:   CollectionReference<Map<String, dynamic>> _projectsCollection() => _firestore
  79:       .collection('shops')
  80:       .doc(_shopIdProvider.shopId)
  81:       .collection('projects');
  82: 
  83:   /// Read a single Project document.
  84:   Future<Project?> getById(String projectId) async {
  85:     _meter?.trackRead();
  86:     final snap = await _projectsCollection().doc(projectId).get();
  87:     if (!snap.exists) return null;
  88:     return Project.fromJson(<String, dynamic>{
  89:       ...snap.data()!,
  90:       'projectId': projectId,
  91:     });
  92:   }
  93: 
  94:   /// Stream a Project document for reactive reads.
  95:   Stream<Project?> watchById(String projectId) =>
  96:       _projectsCollection().doc(projectId).snapshots().map((snap) {
  97:         if (!snap.exists) return null;
  98:         return Project.fromJson(<String, dynamic>{
  99:           ...snap.data()!,
 100:           'projectId': projectId,
 101:         });
 102:       });
 103: 
 104:   // ---------------------------------------------------------------------------
 105:   // The three â€” and only three â€” write methods.
 106:   // ---------------------------------------------------------------------------
 107: 
 108:   /// Customer-owned field writes. Called only from `customer_app`.
 109:   Future<void> applyCustomerPatch(
 110:     String projectId,
 111:     ProjectCustomerPatch patch,
 112:   ) async {
 113:     final map = patch.toFirestoreMap();
 114:     if (map.isEmpty) {
 115:       _log.fine(
 116:           'applyCustomerPatch(projectId=$projectId) with empty patch â€” skipping');
 117:       return;
 118:     }
 119:     map['updatedAt'] = FieldValue.serverTimestamp();
 120:     await _projectsCollection()
 121:         .doc(projectId)
 122:         .set(map, SetOptions(merge: true));
 123:     _log.info(
 124:         'customer patch applied: projectId=$projectId fields=${map.keys.toList()}');
 125:   }
 126: 
 127:   /// Operator-owned field writes. Called only from `shopkeeper_app`.
 128:   Future<void> applyOperatorPatch(
 129:     String projectId,
 130:     ProjectOperatorPatch patch,
 131:   ) async {
 132:     // Phase 3 (2026-04-30): state-transitions to `paid` and `closed` must go
 133:     // through the typed transactional patches that enforce Triple Zero
 134:     // atomically. The generic patch is for non-money state moves (e.g.
 135:     // paid â†’ delivering), customer-info fields, the revert path, and the
 136:     // Phase 2 transitional last-message-preview write.
 137:     if (patch.state == ProjectState.paid ||
 138:         patch.state == ProjectState.closed) {
 139:       throw ProjectRepoException(
 140:         'use-typed-method',
 141:         'state=${patch.state!.name} requires '
 142:             'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
 143:       );
 144:     }
 145:     // Phase 3: settlement fields can only be written atomically by the
 146:     // typed mark-paid / close transactions. Catching them here closes the
 147:     // attack vector where a generic patch silently sets paidAt or
 148:     // amountReceivedByShop without the matching state move + Triple Zero
 149:     // re-check. The typed methods build their Firestore maps directly via
 150:     // txn.set(...), so they bypass this guard by construction.
 151:     if (patch.amountReceivedByShop != null ||
 152:         patch.paidAt != null ||
 153:         patch.closedAt != null ||
 154:         patch.paymentMethod != null) {
 155:       throw const ProjectRepoException(
 156:         'use-typed-method',
 157:         'settlement fields (amountReceivedByShop, paidAt, closedAt, '
 158:             'paymentMethod) require applyOperatorMarkPaidPatch / '
 159:             'applyOperatorClosePatch',
 160:       );
 161:     }
 162:     final map = patch.toFirestoreMap();
 163:     if (map.isEmpty) {
 164:       _log.fine(
 165:           'applyOperatorPatch(projectId=$projectId) with empty patch â€” skipping');
 166:       return;
 167:     }
 168:     map['updatedAt'] = FieldValue.serverTimestamp();
 169:     await _projectsCollection()
 170:         .doc(projectId)
 171:         .set(map, SetOptions(merge: true));
 172:     _log.info(
 173:         'operator patch applied: projectId=$projectId fields=${map.keys.toList()}');
 174:   }
 175: 
 176:   /// System-owned field writes. Called only from Cloud Functions.
 177:   Future<void> applySystemPatch(
 178:     String projectId,
 179:     ProjectSystemPatch patch,
 180:   ) async {
 181:     final map = patch.toFirestoreMap();
 182:     if (map.isEmpty) return;
 183:     map['updatedAt'] = FieldValue.serverTimestamp();
 184:     await _projectsCollection()
 185:         .doc(projectId)
 186:         .set(map, SetOptions(merge: true));
 187:   }
 188: 
 189:   /// Operator's typed payment confirmation. Phase 3 (2026-04-30): the only
 190:   /// repo path that can move a project to `paid`. Atomically writes
 191:   /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
 192:   /// paymentMethod=arg.
 193:   ///
 194:   /// Throws ProjectRepoException with codes:
 195:   ///   - 'not-found': project does not exist
 196:   ///   - 'invalid-state-transition': source state â‰  committed/awaiting_verification
 197:   ///   - 'invalid-payment-method': method not in {cash, upi, cod, bank_transfer}
 198:   ///   - 'zero-amount': totalAmount â‰¤ 0
 199:   Future<void> applyOperatorMarkPaidPatch(
 200:     String projectId,
 201:     ProjectOperatorMarkPaidPatch patch,
 202:   ) async {
 203:     if (!patch.hasValidMethod) {
 204:       throw ProjectRepoException(
 205:         'invalid-payment-method',
 206:         'paymentMethod=${patch.paymentMethod} is not in '
 207:             '{cash, upi, cod, bank_transfer}',
 208:       );
 209:     }
 210:     final ref = _projectsCollection().doc(projectId);
 211:     await _firestore.runTransaction((txn) async {
 212:       final snap = await txn.get(ref);
 213:       if (!snap.exists) {
 214:         throw const ProjectRepoException(
 215:           'not-found',
 216:           'Project does not exist',
 217:         );
 218:       }
 219:       final data = snap.data()!;
 220:       final currentState = data['state'] as String?;
 221:       if (currentState != 'committed' &&
 222:           currentState != 'awaiting_verification') {
 223:         throw ProjectRepoException(
 224:           'invalid-state-transition',
 225:           'Cannot mark paid in state $currentState â€” '
 226:               'only committed or awaiting_verification allowed',
 227:         );
 228:       }
 229:       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
 230:       if (totalAmount <= 0) {
 231:         throw ProjectRepoException(
 232:           'zero-amount',
 233:           'Cannot mark paid with totalAmount=$totalAmount',
 234:         );
 235:       }
 236:       final map = patch.toFirestoreMap(totalAmount: totalAmount);
 237:       map['paidAt'] = FieldValue.serverTimestamp();
 238:       map['updatedAt'] = FieldValue.serverTimestamp();
 239:       txn.set(ref, map, SetOptions(merge: true));
 240:     });
 241:     _log.info('operator mark-paid: projectId=$projectId '
 242:         'method=${patch.paymentMethod}');
 243:   }
 244: 
 245:   /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
 246:   /// Triple Zero invariant transactionally before writing closedAt. Replaces
 247:   /// the generic applyOperatorPatch(state: closed) callsite.
 248:   ///
 249:   /// Throws ProjectRepoException with codes:
 250:   ///   - 'not-found': project does not exist
 251:   ///   - 'invalid-state-transition': source state â‰  paid/delivering
 252:   ///   - 'triple-zero-violation': amountReceivedByShop â‰  totalAmount
 253:   Future<void> applyOperatorClosePatch(
 254:     String projectId,
 255:     ProjectOperatorClosePatch patch,
 256:   ) async {
 257:     final ref = _projectsCollection().doc(projectId);
 258:     await _firestore.runTransaction((txn) async {
 259:       final snap = await txn.get(ref);
 260:       if (!snap.exists) {
 261:         throw const ProjectRepoException('not-found', 'Project does not exist');
 262:       }
 263:       final data = snap.data()!;
 264:       final currentState = data['state'] as String?;
 265:       if (currentState != 'paid' && currentState != 'delivering') {
 266:         throw ProjectRepoException(
 267:           'invalid-state-transition',
 268:           'Cannot close in state $currentState â€” '
 269:               'only paid or delivering allowed',
 270:         );
 271:       }
 272:       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
 273:       final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
 274:       if (received != totalAmount) {
 275:         throw ProjectRepoException(
 276:           'triple-zero-violation',
 277:           'Cannot close: amountReceivedByShop ($received) '
 278:               '!= totalAmount ($totalAmount)',
 279:         );
 280:       }
 281:       final map = patch.toFirestoreMap();
 282:       map['closedAt'] = FieldValue.serverTimestamp();
 283:       // Back-fill deliveredAt if the operator closed a paid (not delivering)
 284:       // project â€” i.e. the customer picked up at the shop without a
 285:       // separate delivery leg.
 286:       if (data['deliveredAt'] == null) {
 287:         map['deliveredAt'] = FieldValue.serverTimestamp();
 288:       }
 289:       map['updatedAt'] = FieldValue.serverTimestamp();
 290:       txn.set(ref, map, SetOptions(merge: true));
 291:     });
 292:     _log.info('operator close: projectId=$projectId');
 293:   }
 294: 
 295:   /// Operator's typed revert: any reachable post-draft state â†’ draft.
 296:   ///
 297:   /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
 298:   /// revertReason} via applyOperatorPatch" path with a transactional method
 299:   /// that nulls every downstream timestamp + the Triple Zero field, and
 300:   /// writes a best-effort audit row to
 301:   /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
 302:   /// transaction as the project state change.
 303:   ///
 304:   /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
 305:   /// authoritative. A cooperating operator using this method produces both
 306:   /// writes atomically. A hostile operator reaching the Firestore REST API
 307:   /// directly can write the project state change without writing the audit
 308:   /// row â€” security rules cannot force creation of a sibling document.
 309:   /// Append-only protections (`update, delete: if false` on the history
 310:   /// collection) make tampering with existing rows impossible. If
 311:   /// authoritative audit is required, plan a Firestore-trigger Cloud
 312:   /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
 313:   ///
 314:   /// Throws [ProjectRepoException] with codes:
 315:   ///   - 'not-found': project does not exist
 316:   ///   - 'invalid-state-transition': source state is already draft
 317:   Future<void> applyOperatorRevertPatch(
 318:     String projectId,
 319:     ProjectOperatorRevertPatch patch,
 320:   ) async {
 321:     final ref = _projectsCollection().doc(projectId);
 322:     final auditRef = _firestore
 323:         .collection('shops')
 324:         .doc(_shopIdProvider.shopId)
 325:         .collection('system')
 326:         .doc('project_reverts')
 327:         .collection('history')
 328:         .doc();
 329: 
 330:     String? previousState;
 331:     await _firestore.runTransaction((txn) async {
 332:       final snap = await txn.get(ref);
 333:       if (!snap.exists) {
 334:         throw const ProjectRepoException('not-found', 'Project does not exist');
 335:       }
 336:       final data = snap.data()!;
 337:       final currentState = data['state'] as String?;
 338:       // Codex Phase 6 r1 #1: enumerate revertable source states explicitly.
 339:       // `cancelled` is terminal â€” no outgoing transition in the state
 340:       // machine â€” and must not be silently resurrected via revert. `draft`
 341:       // is the target state; reverting from draft is a no-op.
 342:       const revertableSourceStates = <String>{
 343:         'negotiating',
 344:         'committed',
 345:         'paid',
 346:         'delivering',
 347:         'closed',
 348:         'awaiting_verification',
 349:       };
 350:       if (!revertableSourceStates.contains(currentState)) {
 351:         throw ProjectRepoException(
 352:           'invalid-state-transition',
 353:           'Cannot revert from $currentState â€” '
 354:               'allowed source states: ${revertableSourceStates.join(", ")}',
 355:         );
 356:       }
 357:       previousState = currentState;
 358: 
 359:       final revertMap = patch.toFirestoreMap();
 360:       revertMap['updatedAt'] = FieldValue.serverTimestamp();
 361:       txn.set(ref, revertMap, SetOptions(merge: true));
 362: 
 363:       txn.set(auditRef, <String, dynamic>{
 364:         'auditId': auditRef.id,
 365:         'projectId': projectId,
 366:         'shopId': _shopIdProvider.shopId,
 367:         'revertedByUid': patch.revertedByUid,
 368:         'reason': patch.reason,
 369:         'previousState': currentState,
 370:         'previousAmountReceivedByShop':
 371:             (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
 372:         'revertedAt': FieldValue.serverTimestamp(),
 373:       });
 374:     });
 375:     _log.info('operator revert: projectId=$projectId '
 376:         'previousState=$previousState by=${patch.revertedByUid}');
 377:   }
 378: 
 379:   /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
 380:   /// `committed`; the operator advances state when cash is collected at
 381:   /// delivery via `applyOperatorMarkPaidPatch` (committed â†’ paid).
 382:   Future<void> applyCustomerCodPatch(
 383:     String projectId,
 384:     ProjectCustomerCodPatch patch,
 385:   ) async {
 386:     final ref = _projectsCollection().doc(projectId);
 387:     await _firestore.runTransaction((txn) async {
 388:       final snap = await txn.get(ref);
 389:       if (!snap.exists) {
 390:         throw const ProjectRepoException('not-found', 'Project does not exist');
 391:       }
 392:       final currentState = snap.data()!['state'] as String?;
 393:       if (currentState != 'committed') {
 394:         throw ProjectRepoException(
 395:           'invalid-state-transition',
 396:           'Cannot select COD in state $currentState â€” only committed allowed',
 397:         );
 398:       }
 399:       final map = patch.toFirestoreMap();
 400:       map['updatedAt'] = FieldValue.serverTimestamp();
 401:       txn.set(ref, map, SetOptions(merge: true));
 402:     });
 403:     _log.info('customer COD tag applied (state stays committed): $projectId');
 404:   }
 405: 
 406:   /// Typed customer cross-partition bank transfer â€” committed â†’ awaiting_verification
 407:   /// per C3.7. The shopkeeper must manually verify and move to `paid`.
 408:   Future<void> applyCustomerBankTransferPatch(
 409:     String projectId,
 410:     ProjectCustomerBankTransferPatch patch,
 411:   ) async {
 412:     final ref = _projectsCollection().doc(projectId);
 413:     await _firestore.runTransaction((txn) async {
 414:       final snap = await txn.get(ref);
 415:       if (!snap.exists) {
 416:         throw const ProjectRepoException('not-found', 'Project does not exist');
 417:       }
 418:       final currentState = snap.data()!['state'] as String?;
 419:       if (currentState != 'committed') {
 420:         throw ProjectRepoException(
 421:           'invalid-state-transition',
 422:           'Cannot select bank transfer in state $currentState â€” only committed',
 423:         );
 424:       }
 425:       final map = patch.toFirestoreMap();
 426:       map['updatedAt'] = FieldValue.serverTimestamp();
 427:       txn.set(ref, map, SetOptions(merge: true));
 428:     });
 429:     _log.info('customer bank transfer patch applied: projectId=$projectId');
 430:   }
 431: 
 432:   /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
 433:   /// transitions `committed â†’ awaiting_verification` (NOT paid). The operator
 434:   /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
 435:   /// project moves to `paid`.
 436:   ///
 437:   /// Future PSP path: a Cloud Function with App Check + signed receipt
 438:   /// verification will write `state: paid` via `applySystemPatch`. That path
 439:   /// does not exist yet; until it does, every customer claim is just a claim.
 440:   Future<void> applyCustomerPaymentPatch(
 441:     String projectId,
 442:     ProjectCustomerPaymentPatch patch,
 443:   ) async {
 444:     final ref = _projectsCollection().doc(projectId);
 445:     await _firestore.runTransaction((txn) async {
 446:       final snap = await txn.get(ref);
 447:       if (!snap.exists) {
 448:         throw const ProjectRepoException(
 449:           'not-found',
 450:           'Project does not exist',
 451:         );
 452:       }
 453:       final currentState = snap.data()!['state'] as String?;
 454:       if (currentState != 'committed') {
 455:         throw ProjectRepoException(
 456:           'invalid-state-transition',
 457:           'Cannot claim UPI payment in state $currentState â€” '
 458:               'only committed can transition to awaiting_verification',
 459:         );
 460:       }
 461:       final map = patch.toFirestoreMap();
 462:       map['updatedAt'] = FieldValue.serverTimestamp();
 463:       // Note: NO paidAt write here â€” payment is not confirmed yet.
 464:       txn.set(ref, map, SetOptions(merge: true));
 465:     });
 466:     _log.info(
 467:         'customer UPI claim recorded (awaiting_verification): $projectId');
 468:   }
 469: 
 470:   /// Typed customer cross-partition commit â€” the draft/negotiating â†’ committed
 471:   /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:
 472:   /// the customer writes operator-partition fields for this one gated
 473:   /// transition. Security rules enforce `state in ['draft', 'negotiating']
 474:   /// && request.auth.uid == resource.data.customerUid`.
 475:   ///
 476:   /// The transaction:
 477:   ///   1. Reads the current Project snapshot
 478:   ///   2. Asserts state is 'draft' or 'negotiating'
 479:   ///   3. Computes totalAmount from sum(lineItems[].quantity * unitPriceInr)
 480:   ///   4. Sets state = 'committed' + committedAt + customerPhone/DisplayName
 481:   ///
 482:   /// **Phase 3 (2026-04-30):** the commit deliberately does NOT set
 483:   /// `amountReceivedByShop`. The field stays at 0 from creation through
 484:   /// commit; only `applyOperatorMarkPaidPatch` (run by an authenticated
 485:   /// operator) flips it to `totalAmount`. Pre-setting here would disarm
 486:   /// the Triple Zero invariant on every later checkpoint â€” do not
 487:   /// reintroduce. See `docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
 488:   /// audit finding F1.
 489:   ///
 490:   /// Throws [ProjectRepoException] if the precondition fails.
 491:   Future<void> applyCustomerCommitPatch(
 492:     String projectId,
 493:     ProjectCustomerCommitPatch patch,
 494:   ) async {
 495:     final ref = _projectsCollection().doc(projectId);
 496:     await _firestore.runTransaction((txn) async {
 497:       final snap = await txn.get(ref);
 498:       if (!snap.exists) {
 499:         throw const ProjectRepoException(
 500:           'not-found',
 501:           'Project does not exist',
 502:         );
 503:       }
 504:       final data = snap.data()!;
 505:       final currentState = data['state'] as String?;
 506:       if (currentState != 'draft' && currentState != 'negotiating') {
 507:         throw ProjectRepoException(
 508:           'invalid-state-transition',
 509:           'Cannot commit Project in state $currentState â€” '
 510:               'only draft or negotiating can transition to committed',
 511:         );
 512:       }
 513: 
 514:       // Compute totalAmount from server-side line items (authoritative).
 515:       final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
 516:       if (rawItems.isEmpty) {
 517:         throw const ProjectRepoException(
 518:           'empty-cart',
 519:           'Cannot commit a Project with no line items',
 520:         );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$files=@('"'packages/lib_core/lib/src/repositories/chat_thread_repo.dart','packages/lib_core/lib/src/models/chat_thread_patch.dart','apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart','apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart'); foreach("'$p in $files){ Write-Output "--- $p"; $i=0; Get-Content $p | ForEach-Object { $i++; '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 472ms:
--- packages/lib_core/lib/src/repositories/chat_thread_repo.dart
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
--- packages/lib_core/lib/src/models/chat_thread_patch.dart
   1: // =============================================================================
   2: // ChatThread patches â€” partition discipline for ChatThread writes.
   3: //
   4: // Per PRD Standing Rule 11 and SAD Â§9, same shape as Project patches:
   5: //   - Participant (customer) patches: unreadCountForCustomer only
   6: //   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
   7: //   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
   8: //
   9: // See `project_patch.dart` for the design rationale on why these are three
  10: // separate classes, not one sealed union.
  11: // =============================================================================
  12: 
  13: import 'package:freezed_annotation/freezed_annotation.dart';
  14: 
  15: part 'chat_thread_patch.freezed.dart';
  16: 
  17: @freezed
  18: class ChatThreadParticipantPatch with _$ChatThreadParticipantPatch {
  19:   const factory ChatThreadParticipantPatch({
  20:     int? unreadCountForCustomer,
  21:   }) = _ChatThreadParticipantPatch;
  22: 
  23:   const ChatThreadParticipantPatch._();
  24: 
  25:   Map<String, Object?> toFirestoreMap() {
  26:     final out = <String, Object?>{};
  27:     if (unreadCountForCustomer != null) {
  28:       out['unreadCountForCustomer'] = unreadCountForCustomer;
  29:     }
  30:     return out;
  31:   }
  32: }
  33: 
  34: @freezed
  35: class ChatThreadOperatorPatch with _$ChatThreadOperatorPatch {
  36:   const factory ChatThreadOperatorPatch({
  37:     int? unreadCountForShopkeeper,
  38:     List<String>? participantUids,
  39:   }) = _ChatThreadOperatorPatch;
  40: 
  41:   const ChatThreadOperatorPatch._();
  42: 
  43:   Map<String, Object?> toFirestoreMap() {
  44:     final out = <String, Object?>{};
  45:     if (unreadCountForShopkeeper != null) {
  46:       out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
  47:     }
  48:     if (participantUids != null) out['participantUids'] = participantUids;
  49:     return out;
  50:   }
  51: }
  52: 
  53: @freezed
  54: class ChatThreadSystemPatch with _$ChatThreadSystemPatch {
  55:   const factory ChatThreadSystemPatch({
  56:     DateTime? lastMessageAt,
  57:     String? lastMessagePreview,
  58:   }) = _ChatThreadSystemPatch;
  59: 
  60:   const ChatThreadSystemPatch._();
  61: 
  62:   Map<String, Object?> toFirestoreMap() {
  63:     final out = <String, Object?>{};
  64:     if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
  65:     if (lastMessagePreview != null) {
  66:       out['lastMessagePreview'] = lastMessagePreview;
  67:     }
  68:     return out;
  69:   }
  70: }
--- apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart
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
--- apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
   1: // =============================================================================
   2: // ShopkeeperChatScreen â€” wraps lib_core ChatScreen for shopkeeper ops app.
   3: //
   4: // Per S4.8:
   5: //   AC #1: Text input + voice note button (voice deferred to B1.7)
   6: //   AC #2: Messages sent as authorRole: "bhaiya"
   7: //   AC #4: Price proposal sending UI (bottom sheet)
   8: //   AC #5: Operator name appears next to messages
   9: //
  10: // This screen also wires the "propose price" button that opens a
  11: // bottom sheet for selecting a line item and entering a proposed price.
  12: // =============================================================================
  13: 
  14: import 'package:cloud_firestore/cloud_firestore.dart';
  15: import 'package:flutter/material.dart';
  16: import 'package:flutter_riverpod/flutter_riverpod.dart';
  17: import 'package:go_router/go_router.dart';
  18: import 'package:lib_core/lib_core.dart';
  19: 
  20: import 'package:shopkeeper_app/features/auth/auth_controller.dart';
  21: import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
  22: import 'package:shopkeeper_app/features/orders/project_detail_screen.dart';
  23: import 'package:shopkeeper_app/features/voice/voice_recorder_widget.dart';
  24: import 'package:shopkeeper_app/main.dart';
  25: 
  26: /// Shopkeeper-side chat screen.
  27: class ShopkeeperChatScreen extends ConsumerWidget {
  28:   const ShopkeeperChatScreen({
  29:     super.key,
  30:     required this.projectId,
  31:   });
  32: 
  33:   final String projectId;
  34: 
  35:   @override
  36:   Widget build(BuildContext context, WidgetRef ref) {
  37:     final strings = const AppStringsHi();
  38:     final chatAsync = ref.watch(shopkeeperChatControllerProvider(projectId));
  39:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
  40:     final currentUser = authProvider.currentUser;
  41: 
  42:     if (currentUser == null) {
  43:       return Scaffold(
  44:         backgroundColor: YugmaColors.background,
  45:         body: Center(
  46:           child: Text(strings.opsAppNotAuthorized,
  47:               style: TextStyle(fontFamily: YugmaFonts.devaBody)),
  48:         ),
  49:       );
  50:     }
  51: 
  52:     // Generate order suffix.
  53:     final orderSuffix = projectId.length >= 3
  54:         ? projectId.substring(projectId.length - 3).toUpperCase()
  55:         : projectId.toUpperCase();
  56:     final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);
  57: 
  58:     return chatAsync.when(
  59:       loading: () => Scaffold(
  60:         backgroundColor: YugmaColors.background,
  61:         appBar: AppBar(
  62:           backgroundColor: YugmaColors.primary,
  63:           foregroundColor: YugmaColors.textOnPrimary,
  64:           title: Text(threadTitle,
  65:               style: TextStyle(fontFamily: YugmaFonts.devaBody)),
  66:         ),
  67:         body: Center(
  68:           child: CircularProgressIndicator(color: YugmaColors.primary),
  69:         ),
  70:       ),
  71:       error: (err, _) => Scaffold(
  72:         backgroundColor: YugmaColors.background,
  73:         body: Center(child: Text(err.toString())),
  74:       ),
  75:       data: (chatState) {
  76:         final deliveryStatuses = <String, MessageDeliveryStatus>{};
  77:         for (final msg in chatState.messages) {
  78:           deliveryStatuses[msg.messageId] =
  79:               chatState.pendingMessageIds.contains(msg.messageId)
  80:                   ? MessageDeliveryStatus.pending
  81:                   : MessageDeliveryStatus.delivered;
  82:         }
  83: 
  84:         return Scaffold(
  85:           backgroundColor: YugmaColors.background,
  86:           body: Column(
  87:             children: [
  88:               // Chat screen takes most of the space
  89:               Expanded(
  90:                 child: ChatScreen(
  91:                   threadTitle: threadTitle,
  92:                   strings: strings,
  93:                   currentUserUid: currentUser.uid,
  94:                   messages: chatState.messages,
  95:                   deliveryStatuses: deliveryStatuses,
  96:                   isLoadingOlder: chatState.isLoadingOlder,
  97:                   onSendText: (text) {
  98:                     ref
  99:                         .read(shopkeeperChatControllerProvider(projectId)
 100:                             .notifier)
 101:                         .sendText(text);
 102:                   },
 103:                   onBack: () => context.pop(),
 104:                 ),
 105:               ),
 106:               // "Propose price" button bar
 107:               _ProposePriceBar(
 108:                 projectId: projectId,
 109:                 strings: strings,
 110:               ),
 111:             ],
 112:           ),
 113:         );
 114:       },
 115:     );
 116:   }
 117: }
 118: 
 119: /// Bottom bar with "propose price" button.
 120: class _ProposePriceBar extends ConsumerWidget {
 121:   const _ProposePriceBar({
 122:     required this.projectId,
 123:     required this.strings,
 124:   });
 125: 
 126:   final String projectId;
 127:   final AppStrings strings;
 128: 
 129:   @override
 130:   Widget build(BuildContext context, WidgetRef ref) {
 131:     return Container(
 132:       decoration: BoxDecoration(
 133:         color: YugmaColors.surface,
 134:         border: Border(top: BorderSide(color: YugmaColors.divider)),
 135:       ),
 136:       padding: const EdgeInsets.symmetric(
 137:         horizontal: YugmaSpacing.s4,
 138:         vertical: YugmaSpacing.s2,
 139:       ),
 140:       child: SafeArea(
 141:         top: false,
 142:         child: Row(
 143:           children: [
 144:             // B1.7 AC #1: voice note button, always visible
 145:             SizedBox(
 146:               height: YugmaSpacing.s12,
 147:               child: OutlinedButton.icon(
 148:                 onPressed: () => _showVoiceRecorder(context, ref),
 149:                 icon: const Icon(Icons.mic, size: 20),
 150:                 label: const Text('ðŸŽ¤'),
 151:                 style: OutlinedButton.styleFrom(
 152:                   foregroundColor: YugmaColors.primary,
 153:                   side: BorderSide(color: YugmaColors.primary),
 154:                   shape: RoundedRectangleBorder(
 155:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 156:                   ),
 157:                 ),
 158:               ),
 159:             ),
 160:             const SizedBox(width: YugmaSpacing.s2),
 161:             // Propose price button
 162:             Expanded(
 163:               child: SizedBox(
 164:                 height: YugmaSpacing.s12,
 165:                 child: OutlinedButton.icon(
 166:                   onPressed: () => _showProposePriceSheet(context, ref),
 167:                   icon: const Icon(Icons.local_offer_outlined, size: 20),
 168:                   label: Text(strings.proposePriceButton),
 169:                   style: OutlinedButton.styleFrom(
 170:                     foregroundColor: YugmaColors.accent,
 171:                     side: BorderSide(color: YugmaColors.accent),
 172:                     textStyle: TextStyle(
 173:                       fontFamily: YugmaFonts.devaBody,
 174:                       fontSize: YugmaTypeScale.body,
 175:                       fontWeight: FontWeight.w600,
 176:                     ),
 177:                     shape: RoundedRectangleBorder(
 178:                       borderRadius: BorderRadius.circular(YugmaRadius.md),
 179:                     ),
 180:                   ),
 181:                 ),
 182:               ),
 183:             ),
 184:           ],
 185:         ),
 186:       ),
 187:     );
 188:   }
 189: 
 190:   /// B1.7 AC #1â€“6: open voice recorder, upload, create Message + VoiceNote doc.
 191:   void _showVoiceRecorder(BuildContext context, WidgetRef ref) {
 192:     showModalBottomSheet<void>(
 193:       context: context,
 194:       isScrollControlled: true,
 195:       backgroundColor: YugmaColors.surface,
 196:       shape: const RoundedRectangleBorder(
 197:         borderRadius: BorderRadius.vertical(
 198:           top: Radius.circular(YugmaRadius.lg),
 199:         ),
 200:       ),
 201:       builder: (ctx) => VoiceRecorderWidget(
 202:         onCancel: () => Navigator.of(ctx).pop(),
 203:         onSend: (result) async {
 204:           Navigator.of(ctx).pop();
 205: 
 206:           final shopId = ref.read(shopIdProviderProvider).shopId;
 207:           final authState = ref.read(opsAuthControllerProvider).value;
 208:           final op = authState?.operator;
 209:           if (op == null) return;
 210: 
 211:           final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';
 212: 
 213:           try {
 214:             // Step 1: Upload audio via shared MediaStore provider.
 215:             final mediaStore = ref.read(mediaStoreProvider);
 216:             await mediaStore.uploadVoiceNote(
 217:               bytes: result.bytes,
 218:               shopId: shopId,
 219:               voiceNoteId: voiceNoteId,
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
 361:   Widget build(BuildContext context) {
 362:     return Padding(
 363:       padding: EdgeInsets.only(
 364:         left: YugmaSpacing.s4,
 365:         right: YugmaSpacing.s4,
 366:         top: YugmaSpacing.s4,
 367:         bottom: MediaQuery.of(context).viewInsets.bottom + YugmaSpacing.s4,
 368:       ),
 369:       child: Column(
 370:         mainAxisSize: MainAxisSize.min,
 371:         crossAxisAlignment: CrossAxisAlignment.start,
 372:         children: [
 373:           // "Which item?" prompt
 374:           Text(
 375:             widget.strings.proposalSelectItemPrompt,
 376:             style: TextStyle(
 377:               fontFamily: YugmaFonts.devaBody,
 378:               fontSize: YugmaTypeScale.bodyLarge,
 379:               fontWeight: FontWeight.w600,
 380:               color: YugmaColors.textPrimary,
 381:             ),
 382:           ),
 383:           const SizedBox(height: YugmaSpacing.s3),
 384:           // Line item selection
 385:           ...widget.lineItems.map((item) {
 386:             final isSelected = _selectedLineItemId == item.lineItemId;
 387:             return Padding(
 388:               padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
 389:               child: GestureDetector(
 390:                 onTap: () {
 391:                   setState(() {
 392:                     _selectedLineItemId = item.lineItemId;
 393:                   });
 394:                 },
 395:                 child: Container(
 396:                   padding: const EdgeInsets.all(YugmaSpacing.s3),
 397:                   decoration: BoxDecoration(
 398:                     color: isSelected
 399:                         ? YugmaColors.primary.withValues(alpha: 0.08)
 400:                         : YugmaColors.surface,
 401:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 402:                     border: Border.all(
 403:                       color: isSelected
 404:                           ? YugmaColors.primary
 405:                           : YugmaColors.divider,
 406:                       width: isSelected ? 2 : 1,
 407:                     ),
 408:                   ),
 409:                   child: Row(
 410:                     children: [
 411:                       Expanded(
 412:                         child: Text(
 413:                           item.skuName,
 414:                           style: TextStyle(
 415:                             fontFamily: YugmaFonts.devaBody,
 416:                             fontSize: YugmaTypeScale.body,
 417:                             color: YugmaColors.textPrimary,
 418:                           ),
 419:                         ),
 420:                       ),
 421:                       Text(
 422:                         'â‚¹${item.unitPriceInr}',
 423:                         style: TextStyle(
 424:                           fontFamily: YugmaFonts.mono,
 425:                           fontSize: YugmaTypeScale.caption,
 426:                           color: YugmaColors.textSecondary,
 427:                         ),
 428:                       ),
 429:                     ],
 430:                   ),
 431:                 ),
 432:               ),
 433:             );
 434:           }),
 435:           const SizedBox(height: YugmaSpacing.s3),
 436:           // Price input
 437:           Text(
 438:             widget.strings.proposalPriceInputLabel,
 439:             style: TextStyle(
 440:               fontFamily: YugmaFonts.devaBody,
 441:               fontSize: YugmaTypeScale.body,
 442:               color: YugmaColors.textSecondary,
 443:             ),
 444:           ),
 445:           const SizedBox(height: YugmaSpacing.s2),
 446:           TextField(
 447:             controller: _priceController,
 448:             keyboardType: TextInputType.number,
 449:             style: TextStyle(
 450:               fontFamily: YugmaFonts.mono,
 451:               fontSize: YugmaTypeScale.bodyLarge,
 452:             ),
 453:             decoration: InputDecoration(
 454:               prefixText: 'â‚¹ ',
 455:               border: OutlineInputBorder(
 456:                 borderRadius: BorderRadius.circular(YugmaRadius.md),
 457:               ),
 458:               focusedBorder: OutlineInputBorder(
 459:                 borderRadius: BorderRadius.circular(YugmaRadius.md),
 460:                 borderSide: BorderSide(color: YugmaColors.primary, width: 2),
 461:               ),
 462:             ),
 463:           ),
 464:           const SizedBox(height: YugmaSpacing.s4),
 465:           // Send button
 466:           SizedBox(
 467:             height: YugmaSpacing.s12,
 468:             width: double.infinity,
 469:             child: ElevatedButton(
 470:               onPressed: _canSend ? _handleSend : null,
 471:               style: ElevatedButton.styleFrom(
 472:                 backgroundColor: YugmaColors.primary,
 473:                 foregroundColor: YugmaColors.textOnPrimary,
 474:                 disabledBackgroundColor: YugmaColors.divider,
 475:                 textStyle: TextStyle(
 476:                   fontFamily: YugmaFonts.devaBody,
 477:                   fontSize: YugmaTypeScale.body,
 478:                   fontWeight: FontWeight.w600,
 479:                 ),
 480:                 shape: RoundedRectangleBorder(
 481:                   borderRadius: BorderRadius.circular(YugmaRadius.md),
 482:                 ),
 483:               ),
 484:               child: Text(widget.strings.proposalSendButton),
 485:             ),
 486:           ),
 487:         ],
 488:       ),
 489:     );
 490:   }
 491: 
 492:   bool get _canSend {
 493:     if (_selectedLineItemId == null) return false;
 494:     final price = int.tryParse(_priceController.text.trim());
 495:     return price != null && price > 0;
 496:   }
 497: 
 498:   void _handleSend() {
 499:     final price = int.tryParse(_priceController.text.trim());
 500:     if (_selectedLineItemId == null || price == null || price <= 0) return;
 501:     widget.onSend(_selectedLineItemId!, price);
 502:   }
 503: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content apps/customer_app/lib/features/chat/chat_controller.dart | ForEach-Object { $i++; if($i -ge 100 -and $i -le 520){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
 100:         messages: [],
 101:         pendingMessageIds: {},
 102:         thread: null,
 103:       );
 104:     }
 105: 
 106:     // Ensure ChatThread exists (create if missing).
 107:     final threadRef = firestore
 108:         .collection('shops')
 109:         .doc(shopId)
 110:         .collection('chatThreads')
 111:         .doc(_projectId);
 112: 
 113:     final threadSnap = await threadRef.get();
 114:     ChatThread? thread;
 115: 
 116:     if (threadSnap.exists) {
 117:       thread = ChatThread.fromJson(<String, dynamic>{
 118:         ...threadSnap.data()!,
 119:         'threadId': _projectId,
 120:       });
 121:     } else {
 122:       // Create the chat thread document.
 123:       final threadData = <String, dynamic>{
 124:         'threadId': _projectId,
 125:         'shopId': shopId,
 126:         'projectId': _projectId,
 127:         'customerUid': user.uid,
 128:         'customerDisplayName': user.displayName ?? '',
 129:         'participantUids': [user.uid],
 130:         'createdAt': FieldValue.serverTimestamp(),
 131:         'unreadCountForCustomer': 0,
 132:         'unreadCountForShopkeeper': 0,
 133:       };
 134:       await threadRef.set(threadData);
 135:       thread = ChatThread(
 136:         threadId: _projectId,
 137:         shopId: shopId,
 138:         projectId: _projectId,
 139:         customerUid: user.uid,
 140:         customerDisplayName: user.displayName ?? '',
 141:         participantUids: [user.uid],
 142:         createdAt: DateTime.now(),
 143:       );
 144:     }
 145: 
 146:     // Reset customer unread count on open.
 147:     final chatThreadRepo = ChatThreadRepo(
 148:       firestore: firestore,
 149:       shopIdProvider: ShopIdProvider(shopId),
 150:     );
 151:     await chatThreadRepo.applyParticipantPatch(
 152:       _projectId,
 153:       const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
 154:     );
 155: 
 156:     // Start listening to messages in real-time.
 157:     _startMessageListener(firestore, shopId);
 158: 
 159:     // Fetch initial batch of messages.
 160:     final initialMessages = await _fetchMessages(firestore, shopId);
 161: 
 162:     return ChatState(
 163:       messages: initialMessages,
 164:       pendingMessageIds: const {},
 165:       thread: thread,
 166:       hasOlderMessages: initialMessages.length >= 20,
 167:     );
 168:   }
 169: 
 170:   /// Send a text message with optimistic UI.
 171:   Future<void> sendText(String text) async {
 172:     final current = state.valueOrNull;
 173:     if (current == null) return;
 174: 
 175:     final authProvider = ref.read(authProviderInstanceProvider);
 176:     final user = authProvider.currentUser;
 177:     if (user == null) return;
 178: 
 179:     final shopId = ref.read(shopIdProviderProvider).shopId;
 180:     final firestore = FirebaseFirestore.instance;
 181: 
 182:     final messageId = firestore.collection('_').doc().id;
 183:     final now = DateTime.now();
 184: 
 185:     // Optimistic message â€” appears immediately with pending status.
 186:     final optimisticMessage = Message(
 187:       messageId: messageId,
 188:       shopId: shopId,
 189:       threadId: _projectId,
 190:       projectId: _projectId,
 191:       authorUid: user.uid,
 192:       authorRole: MessageAuthorRole.customer,
 193:       type: MessageType.text,
 194:       sentAt: now,
 195:       textBody: text,
 196:     );
 197: 
 198:     // Update state optimistically.
 199:     state = AsyncData(current.copyWith(
 200:       messages: [...current.messages, optimisticMessage],
 201:       pendingMessageIds: {...current.pendingMessageIds, messageId},
 202:     ));
 203: 
 204:     // Write to Firestore.
 205:     try {
 206:       await firestore
 207:           .collection('shops')
 208:           .doc(shopId)
 209:           .collection('chatThreads')
 210:           .doc(_projectId)
 211:           .collection('messages')
 212:           .doc(messageId)
 213:           .set({
 214:         'messageId': messageId,
 215:         'shopId': shopId,
 216:         'threadId': _projectId,
 217:         'projectId': _projectId,
 218:         'authorUid': user.uid,
 219:         'authorRole': 'customer',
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
 461: 
 462:   void _startMessageListener(
 463:     FirebaseFirestore firestore,
 464:     String shopId,
 465:   ) {
 466:     _messagesSub?.cancel();
 467:     _messagesSub = firestore
 468:         .collection('shops')
 469:         .doc(shopId)
 470:         .collection('chatThreads')
 471:         .doc(_projectId)
 472:         .collection('messages')
 473:         .orderBy('sentAt')
 474:         .limitToLast(20)
 475:         .snapshots()
 476:         .listen((snap) {
 477:       final messages = snap.docs.map((doc) {
 478:         return Message.fromJson(<String, dynamic>{
 479:           ...doc.data(),
 480:           'messageId': doc.id,
 481:         });
 482:       }).toList();
 483: 
 484:       final current = state.valueOrNull;
 485:       if (current == null) return;
 486: 
 487:       // Reconcile: keep older messages from pagination, update recent 20.
 488:       final olderMessages = current.messages
 489:           .where((m) =>
 490:               !messages.any((rm) => rm.messageId == m.messageId) &&
 491:               !current.pendingMessageIds.contains(m.messageId))
 492:           .toList();
 493: 
 494:       // Remove confirmed messages from pending set.
 495:       final confirmedIds = messages.map((m) => m.messageId).toSet();
 496:       final newPending = current.pendingMessageIds
 497:           .where((id) => !confirmedIds.contains(id))
 498:           .toSet();
 499: 
 500:       // Keep pending optimistic messages that haven't been confirmed yet.
 501:       final pendingMessages = current.messages
 502:           .where((m) => newPending.contains(m.messageId))
 503:           .toList();
 504: 
 505:       final merged = [...olderMessages, ...messages, ...pendingMessages];
 506: 
 507:       state = AsyncData(current.copyWith(
 508:         messages: merged,
 509:         pendingMessageIds: newPending,
 510:       ));
 511:     });
 512:   }
 513: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "applyOperatorPatch|unreadCountForShopkeeper|applyParticipantPatch|unreadCountForCustomer" -n apps packages | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
packages\lib_core\test\cross_tenant_integrity_test.dart:199:          unreadCountForCustomer: 0,
packages\lib_core\test\cross_tenant_integrity_test.dart:202:        expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
packages\lib_core\test\cross_tenant_integrity_test.dart:370:            unreadCountForCustomer: 0,
packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:50:  // OperatorPatch via UdhaarLedgerRepo.applyOperatorPatch.
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:26:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:33:  //   unreadCountForShopkeeper: 5,
packages\lib_core\test\repositories\project_repo_test.dart:52:      'unreadCountForCustomer': 0,
packages\lib_core\test\repositories\project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
packages\lib_core\test\repositories\project_repo_test.dart:259:        'unreadCountForCustomer': 0,
packages\lib_core\test\repositories\project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,
packages\lib_core\test\repositories\project_repo_test.dart:624:  // applyOperatorPatch runtime guards — Phase 3 (defense-in-depth)
packages\lib_core\test\repositories\project_repo_test.dart:627:  group('applyOperatorPatch runtime guards', () {
packages\lib_core\test\repositories\project_repo_test.dart:648:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:663:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:679:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:694:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:709:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:724:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:739:      await repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:750:      await repo.applyOperatorPatch(
packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
packages\lib_core\lib\src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages\lib_core\lib\src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages\lib_core\lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages\lib_core\lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
packages\lib_core\lib\src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292:                      await repo.applyOperatorPatch(
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463:    await repo.applyOperatorPatch(
packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
packages\lib_core\lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:49:  Future<void> applyParticipantPatch(
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await projectRepo.applyOperatorPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:12://   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   — shopkeeper_app
packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) with empty patch — skipping');
packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) callsite.
packages\lib_core\lib\src\repositories\project_repo.dart:298:  /// revertReason} via applyOperatorPatch" path with a transactional method
packages\lib_core\lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170:  Future<void> applyOperatorPatch(
apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "unreadCountForShopkeeper|unreadCountForCustomer" -n apps packages/lib_core/lib | Select-Object -First 300' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
packages/lib_core/lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib\src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
packages/lib_core/lib\src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages/lib_core/lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
packages/lib_core/lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
packages/lib_core/lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib\src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages/lib_core/lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
packages/lib_core/lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
packages/lib_core/lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
packages/lib_core/lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
packages/lib_core/lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
packages/lib_core/lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
packages/lib_core/lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
packages/lib_core/lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
packages/lib_core/lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
packages/lib_core/lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content functions/src/index.ts | ForEach-Object { $i++; '"'{0,4}: {1}' -f "'$i, $_ } ; rg "initializeApp|admin'"\\.initializeApp|firebase-admin\" -n functions/src functions/test | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 452ms:
   1: // =============================================================================
   2: // functions/src/index.ts â€” Cloud Functions deploy barrel.
   3: //
   4: // Every Cloud Function in the SAD v1.0.4 Â§7 inventory gets re-exported here
   5: // so `firebase deploy --only functions` picks them up. The deployed function
   6: // name matches the exported identifier â€” do NOT rename exports without
   7: // updating the Pub/Sub topic subscribers + Cloud Scheduler jobs that
   8: // reference them.
   9: //
  10: // Exports (SAD Â§7 inventory â€” all 9 functions implemented + 2 WS additions):
  11: //   - killSwitchOnBudgetAlert (PRD I6.8 + SAD Â§7 Function 1)
  12: //   - triggerMarketingRebuild (M5.5, marketing site rebuild on theme update)
  13: //   - sendUdhaarReminder (Sprint 5, RBI guardrails â€” scheduled daily 09:00 IST)
  14: //   - shopDeactivationSweep (Sprint 6, ADR-013 DPDP â€” scheduled daily 02:00 IST)
  15: //   - phoneAuthQuotaMonitor (Sprint 5 R8 + WS6.2 per-shop â€” scheduled daily 10:00 IST)
  16: //   - multiTenantAudit (Sprint 5, R9 sentinel â€” scheduled weekly Sun 03:00 IST)
  17: //   - joinDecisionCircle (Sprint 4, multi-device â€” HTTPS Callable)
  18: //   - mediaCostMonitor (Sprint 5, S4.16 â€” scheduled daily 11:00 IST)
  19: //   - generateWaMeLink (I6.5 companion â€” HTTPS Callable)
  20: //   - provisionNewShop (WS4 â€” admin-only HTTPS Callable, yugmaAdmin claim required)
  21: //   - aggregateCostAttribution (WS6.3 â€” scheduled daily 12:00 IST)
  22: // =============================================================================
  23: 
  24: import * as admin from 'firebase-admin';
  25: 
  26: // Initialize admin SDK exactly once per function instance. Cloud Functions
  27: // reuse the same Node process across invocations, so repeated
  28: // `admin.initializeApp()` calls would throw `already exists`. The
  29: // `!admin.apps.length` guard is the idiomatic Firebase fix.
  30: if (!admin.apps.length) {
  31:   admin.initializeApp();
  32: }
  33: 
  34: export { killSwitchOnBudgetAlert } from './kill_switch';
  35: export { triggerMarketingRebuild } from './trigger_marketing_rebuild';
  36: export { sendUdhaarReminder } from './send_udhaar_reminder';
  37: export { shopDeactivationSweep } from './shop_deactivation_sweep';
  38: export { phoneAuthQuotaMonitor } from './phone_auth_quota_monitor';
  39: export { multiTenantAudit } from './multi_tenant_audit';
  40: export { joinDecisionCircle } from './join_decision_circle';
  41: export { mediaCostMonitor } from './media_cost_monitor';
  42: export { generateWaMeLink } from './generate_wa_me_link';
  43: export { provisionNewShop } from './provision_new_shop';
  44: export { aggregateCostAttribution } from './aggregate_cost_attribution';
  45: export { updateMessagePreview } from './update_message_preview';
functions/test\join_decision_circle.test.ts:59:// ── Mock firebase-admin ─────────────────────────────────────────────────────
functions/test\join_decision_circle.test.ts:122:jest.mock('firebase-admin', () => ({
functions/test\join_decision_circle.test.ts:124:  initializeApp: jest.fn(),
functions/test\phone_auth_quota_monitor.test.ts:4:// Follows the kill_switch.test.ts mock pattern: mock firebase-admin and
functions/test\phone_auth_quota_monitor.test.ts:20:// ---- Mock firebase-admin BEFORE importing the function module ----
functions/test\phone_auth_quota_monitor.test.ts:91:jest.mock('firebase-admin', () => ({
functions/test\phone_auth_quota_monitor.test.ts:93:  initializeApp: jest.fn(),
functions/test\provision_new_shop.test.ts:39:// ── Mock firebase-admin ─────────────────────────────────────────────────────
functions/test\provision_new_shop.test.ts:82:jest.mock('firebase-admin', () => ({
functions/test\provision_new_shop.test.ts:84:  initializeApp: jest.fn(),
functions/test\kill_switch.test.ts:5:// Firebase emulator for these tests — we mock `firebase-admin` and
functions/test\kill_switch.test.ts:22:// ---- Mock firebase-admin BEFORE importing the function module ----
functions/test\kill_switch.test.ts:70:jest.mock('firebase-admin', () => {
functions/test\kill_switch.test.ts:73:    initializeApp: jest.fn(),
functions/src\generate_wa_me_link.ts:12:import * as admin from 'firebase-admin';
functions/src\update_message_preview.ts:67:import * as admin from 'firebase-admin';
functions/test\update_message_preview.test.ts:110:jest.mock('firebase-admin', () => ({
functions/test\update_message_preview.test.ts:120:  initializeApp: jest.fn(),
functions/src\trigger_marketing_rebuild.ts:27:import * as admin from 'firebase-admin';
functions/src\index.ts:24:import * as admin from 'firebase-admin';
functions/src\index.ts:28:// `admin.initializeApp()` calls would throw `already exists`. The
functions/src\index.ts:31:  admin.initializeApp();
functions/src\kill_switch.ts:43:import * as admin from 'firebase-admin';
functions/src\shop_deactivation_sweep.ts:36:import * as admin from 'firebase-admin';
functions/test\trigger_marketing_rebuild.test.ts:4:// Unit tests for the marketing rebuild trigger. We mock firebase-admin,
functions/test\trigger_marketing_rebuild.test.ts:22:// ---- Mock firebase-admin ----
functions/test\trigger_marketing_rebuild.test.ts:60:jest.mock('firebase-admin', () => {
functions/test\trigger_marketing_rebuild.test.ts:66:    initializeApp: jest.fn(),
functions/src\phone_auth_quota_monitor.ts:19:import * as admin from 'firebase-admin';
functions/src\send_udhaar_reminder.ts:19:import * as admin from 'firebase-admin';
functions/src\multi_tenant_audit.ts:13:import * as admin from 'firebase-admin';
functions/src\media_cost_monitor.ts:19:import * as admin from 'firebase-admin';
functions/src\join_decision_circle.ts:18:import * as admin from 'firebase-admin';
functions/src\provision_new_shop.ts:23:import * as admin from 'firebase-admin';
functions/test\aggregate_cost_attribution.test.ts:95:jest.mock('firebase-admin', () => ({
functions/test\aggregate_cost_attribution.test.ts:97:  initializeApp: jest.fn(),
functions/src\aggregate_cost_attribution.ts:19:import * as admin from 'firebase-admin';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path functions; Get-Content functions/package.json; Get-Content functions/tsconfig.json; Get-Content functions/jest.config.js -ErrorAction SilentlyContinue' in C:\Alok\Business Projects\Almira-Project
 succeeded in 467ms:


    Directory: C:\Alok\Business Projects\Almira-Project\functions


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----          5/1/2026   9:52 PM                lib                                                                  
d-----          5/1/2026   5:50 PM                node_modules                                                         
d-----          5/1/2026  10:34 PM                src                                                                  
d-----          5/1/2026  10:35 PM                test                                                                 
-a----         4/28/2026   9:27 PM            715 .gitignore                                                           
-a----         4/12/2026   1:37 PM           1637 eslint.config.js                                                     
-a----         4/11/2026   9:10 PM            352 jest.config.js                                                       
-a----         4/28/2026   9:28 PM         330694 package-lock.json                                                    
-a----         4/11/2026   9:14 PM           1102 package.json                                                         
-a----         4/11/2026   9:10 PM            609 tsconfig.json                                                        
-a----         4/11/2026   9:10 PM            184 tsconfig.test.json                                                   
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "customerUid" -n packages apps tools firestore.rules | Select-Object -First 250' in C:\Alok\Business Projects\Almira-Project
 succeeded in 456ms:
firestore.rules:59:    // they identify themselves via `customerUid == auth.uid` on the document
firestore.rules:433:                    && (resource.data.customerUid == request.auth.uid
firestore.rules:441:        //   1. customerId == auth.uid   — closes the customerUid/customerId
firestore.rules:466:                      && request.resource.data.customerUid == request.auth.uid
firestore.rules:474:                           'projectId', 'shopId', 'customerUid', 'customerId',
firestore.rules:513:                        (resource.data.customerUid == request.auth.uid
firestore.rules:626:                        // Identity fields (projectId, customerId, shopId, customerUid) frozen.
firestore.rules:636:                         && request.resource.data.customerUid == resource.data.customerUid
firestore.rules:723:                      && resource.data.customerUid == request.auth.uid
firestore.rules:734:        // Read: customer reads their own thread via customerUid match (works for
firestore.rules:740:                    && (resource.data.customerUid == request.auth.uid
firestore.rules:748:                      && request.resource.data.customerUid == request.auth.uid
firestore.rules:753:        // shopId / customerUid / threadId are ownership fields — never
firestore.rules:765:        //   - customer (resource.data.customerUid == auth.uid)
firestore.rules:776:                        (resource.data.customerUid == request.auth.uid
firestore.rules:799:          // Read: look up the parent thread's customerUid to allow the thread
firestore.rules:803:                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:806:          // Create: only the thread's customerUid or a shop operator may post.
firestore.rules:813:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:820:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:947:                      && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
tools\src\cross_tenant_integrity.test.ts:132:          customerUid: `cust-${shopId}-uid`,
tools\src\cross_tenant_integrity.test.ts:167:          customerUid: `cust-${shopId}-uid`,
tools\src\cross_tenant_integrity.test.ts:746:            customerUid: `cust-${shopId}-uid`,
tools\src\cross_tenant_integrity.test.ts:929:  // a tenant-scoped predicate (customerUid match OR isShopOperator(shopId)).
tools\src\cross_tenant_integrity.test.ts:949:      // claim but whose UID matches the customerUid stored on the thread.
tools\src\cross_tenant_integrity.test.ts:1142:          customerUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:1164:    test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
tools\src\cross_tenant_integrity.test.ts:1172:          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
tools\src\cross_tenant_integrity.test.ts:1195:          customerUid: 'alice', // matches caller
tools\src\cross_tenant_integrity.test.ts:1219:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1246:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1270:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1304:          customerUid: 'google-no-claim',
tools\src\cross_tenant_integrity.test.ts:1335:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1368:            customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1414:          customerUid: 'returning-customer',
tools\src\cross_tenant_integrity.test.ts:1442:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1463:          customerUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:1470:    test('chatThread create requires customerUid to match caller uid', async () => {
tools\src\cross_tenant_integrity.test.ts:1475:          customerUid: 'some-other-user',
tools\src\cross_tenant_integrity.test.ts:1488:          customerUid: 'cust-shop_1-uid',
tools\src\cross_tenant_integrity.test.ts:1507:    test('chatThread update cannot mutate customerUid (field allowlist)', async () => {
tools\src\cross_tenant_integrity.test.ts:1515:          .update({ customerUid: 'attacker-uid' }),
tools\src\cross_tenant_integrity.test.ts:1553:      // `customerUid == auth.uid || isShopOperator` predicate, so the
tools\src\cross_tenant_integrity.test.ts:1628:      // stranger-uid has shopId:'shop_1' claim but is NOT thread-p1's customerUid
tools\src\cross_tenant_integrity.test.ts:1744:            customerUid: uid,
tools\src\cross_tenant_integrity.test.ts:1796:          customerUid: 'bob',
tools\src\cross_tenant_integrity.test.ts:1825:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1853:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1881:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1909:          customerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1989:          customerUid: 'returning-customer',
tools\src\cross_tenant_integrity.test.ts:2021:          customerUid: 'returning-customer',
tools\src\cross_tenant_integrity.test.ts:2056:          customerUid: 'bob',
tools\src\cross_tenant_integrity.test.ts:2135:      // stranger-uid has shopId:'shop_1' claim but is not thread-p1's customerUid
tools\src\cross_tenant_integrity.test.ts:2155:    test('thread owner (customerUid) can update readByUids (no false positive)', async () => {
tools\src\cross_tenant_integrity.test.ts:2269:            customerUid: `cust-${shopId}-uid`,
tools\src\cross_tenant_integrity.test.ts:2425:            customerUid: 'cust-shop_1-uid',
tools\src\cross_tenant_integrity.test.ts:2456:            customerUid: 'cust-shop_1-uid',
tools\src\cross_tenant_integrity.test.ts:2515:            customerUid: `cust-${shopId}-uid`,
tools\src\cross_tenant_integrity.test.ts:3134:          customerUid: `cust-${shopId}-uid`,
packages\lib_core\test\repositories\project_repo_test.dart:47:      'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:254:        'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:290:        'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:339:        'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:383:        'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:420:        'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:536:        'customerUid': 'test-customer-uid',
packages\lib_core\test\repositories\project_repo_test.dart:634:        'customerUid': 'u',
packages\lib_core\test\repositories\project_repo_test.dart:765:    const customerUid = 'cust-phase2-uid';
packages\lib_core\test\repositories\project_repo_test.dart:783:        customerUid: customerUid,
packages\lib_core\test\repositories\project_repo_test.dart:791:      expect(data['customerUid'], equals(customerUid));
packages\lib_core\test\repositories\project_repo_test.dart:807:        customerUid: customerUid,
packages\lib_core\test\repositories\project_repo_test.dart:871:        customerUid: customerUid,
packages\lib_core\test\repositories\project_repo_test.dart:995:        'customerUid': 'alice',
packages\lib_core\test\repositories\project_repo_test.dart:1038:        'customerUid': 'alice',
packages\lib_core\test\repositories\project_repo_test.dart:1071:        'customerUid': 'alice',
packages\lib_core\test\repositories\project_repo_test.dart:1127:        'customerUid': 'alice',
packages\lib_core\test\repositories\project_repo_test.dart:1157:        'customerUid': 'alice',
packages\lib_core\test\repositories\customer_memory_repo_test.dart:23:  const customerUid = 'cust_001';
packages\lib_core\test\repositories\customer_memory_repo_test.dart:41:        customerUid: customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:45:      final result = await repo.getMemory(customerUid);
packages\lib_core\test\repositories\customer_memory_repo_test.dart:47:      expect(result!.customerUid, equals(customerUid));
packages\lib_core\test\repositories\customer_memory_repo_test.dart:55:        customerUid: customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:61:        customerUid: customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:67:      final result = await repo.getMemory(customerUid);
packages\lib_core\test\repositories\customer_memory_repo_test.dart:79:        customerUid: customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:84:        customerUid: customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:88:      final result = await repo.getMemory(customerUid);
packages\lib_core\test\repositories\customer_memory_repo_test.dart:93:      final stream = repo.watchMemory(customerUid);
packages\lib_core\test\repositories\customer_memory_repo_test.dart:105:        customerUid: customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:116:          .doc(customerUid)
packages\lib_core\test\repositories\customer_memory_repo_test.dart:119:        'customerUid': customerUid,
packages\lib_core\test\repositories\customer_memory_repo_test.dart:124:      final result = await repo.getMemory(customerUid);
packages\lib_core\test\repositories\customer_memory_repo_test.dart:130:        customerUid: 'cust_a',
packages\lib_core\test\repositories\customer_memory_repo_test.dart:134:        customerUid: 'cust_b',
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:56:    'customerUid': 'cust-uid',
packages\lib_core\lib\src\repositories\project_repo.dart:474:  /// && request.auth.uid == resource.data.customerUid`.
packages\lib_core\lib\src\repositories\project_repo.dart:553:    required String customerUid,
packages\lib_core\lib\src\repositories\project_repo.dart:561:      'customerId': customerUid,
packages\lib_core\lib\src\repositories\project_repo.dart:562:      'customerUid': customerUid,
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:3://   /shops/{shopId}/customer_memory/{customerUid}.
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:9://   - getMemory(customerUid) — fetch existing memory doc (or null).
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:10://   - watchMemory(customerUid) — real-time stream.
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:11://   - upsertMemory(customerUid, fields) — create-or-update. Auto-save path
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:66:  Future<CustomerMemory?> getMemory(String customerUid) async {
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:67:    final snap = await _collection().doc(customerUid).get();
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:71:      'customerUid': customerUid,
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:76:  Stream<CustomerMemory?> watchMemory(String customerUid) =>
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:77:      _collection().doc(customerUid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:81:          'customerUid': customerUid,
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:100:    required String customerUid,
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:109:      'customerUid': customerUid,
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:127:    await _collection().doc(customerUid).set(
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:131:    _log.info('upsertMemory customerUid=$customerUid');
apps\customer_app\test\features\project\payment_controller_test.dart:44:      'customerUid': 'cust-uid',
apps\customer_app\test\features\project\draft_controller_test.dart:338:    customerUid: 'customer-uid-1',
apps\customer_app\lib\features\chat\chat_controller.dart:127:        'customerUid': user.uid,
apps\customer_app\lib\features\chat\chat_controller.dart:139:        customerUid: user.uid,
packages\lib_core\test\models\customer_memory_test.dart:22:        customerUid: 'cust_001',
packages\lib_core\test\models\customer_memory_test.dart:40:      expect(restored.customerUid, equals('cust_001'));
packages\lib_core\test\models\customer_memory_test.dart:56:        customerUid: 'test',
packages\lib_core\test\models\customer_memory_test.dart:78:        customerUid: 'cust_new',
packages\lib_core\test\models\customer_memory_test.dart:92:        customerUid: 'cust_001',
packages\lib_core\test\models\customer_memory_test.dart:102:        customerUid: 'cust_001',
packages\lib_core\test\models\customer_memory_test.dart:112:        customerUid: 'cust_001',
packages\lib_core\test\models\customer_memory_test.dart:123:        'customerUid': 'cust_first_edit',
packages\lib_core\test\models\customer_memory_test.dart:138:        customerUid: 'x',
apps\customer_app\lib\features\project\draft_controller.dart:88:          .where('customerUid', isEqualTo: user.uid)
apps\customer_app\lib\features\project\draft_controller.dart:281:      'customerUid': user.uid,
apps\customer_app\lib\features\project\draft_controller.dart:330:      customerUid: user.uid,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:47:/// S4.9 — Provider for customer memory, streamed by customerUid.
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:49:    .family<CustomerMemory?, String>((ref, customerUid) {
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:60:      .doc(customerUid)
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:68:      'customerUid': snap.id,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:372:      customerMemoryProvider(project.customerUid),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:411:                  project.customerUid,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:968:                  customerId: project.customerUid,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1110:    String customerUid,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1124:        customerUid: customerUid,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1353:    required this.customerUid,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1359:  final String customerUid;
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1449:      customerUid: widget.customerUid,
apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:299:                        project.customerUid.substring(0, 8),
packages\lib_core\test\invoice\invoice_template_test.dart:50:      customerUid: 'uid-1',
packages\lib_core\lib\src\models\project_patch.dart:92:/// request.auth.uid == resource.data.customerUid`.
packages\lib_core\lib\src\models\project_patch.dart:191:/// request.auth.uid == resource.data.customerUid`.
packages\lib_core\lib\src\models\project.dart:67:    required String customerUid,
apps\customer_app\lib\features\orders\order_list_screen.dart:4:// Shows all projects for the current customer (filtered by customerUid).
apps\customer_app\lib\features\orders\order_list_screen.dart:28:/// C3.10 AC #1: filtered by customerUid == currentUid.
apps\customer_app\lib\features\orders\order_list_screen.dart:41:      .where('customerUid', isEqualTo: currentUid)
packages\lib_core\lib\src\models\customer_memory.dart:3://   /shops/{shopId}/customer_memory/{customerUid}.
packages\lib_core\lib\src\models\customer_memory.dart:59:    required String customerUid,
apps\customer_app\lib\features\orders\order_detail_screen.dart:32:/// CR F5: guard by customerUid — defence-in-depth against cross-customer reads.
apps\customer_app\lib\features\orders\order_detail_screen.dart:49:    final projectCustomerUid = raw['customerUid'] as String?;
packages\lib_core\lib\src\models\chat_thread.dart:18:    required String customerUid,
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:250:      final uid = p.customerUid;
packages\lib_core\test\cross_tenant_integrity_test.dart:73:          customerUid: 'uid-1',
packages\lib_core\test\cross_tenant_integrity_test.dart:84:          customerUid: 'uid-1',
packages\lib_core\test\cross_tenant_integrity_test.dart:95:          customerUid: 'cust_001',
packages\lib_core\test\cross_tenant_integrity_test.dart:311:          'customerUid': 'alice',
packages\lib_core\test\cross_tenant_integrity_test.dart:413:      customerUid: 'uid-1',
packages\lib_core\test\components\chat_bubble_test.dart:97:const _customerUid = 'customer-uid-1';
packages\lib_core\test\components\chat_bubble_test.dart:116:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:144:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:165:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:185:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:205:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:226:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:244:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:261:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:278:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:327:            currentUserUid: _customerUid,
packages\lib_core\test\components\chat_bubble_test.dart:347:            currentUserUid: _customerUid,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:29:    const customerUid = 'uid_anon_sunita';
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:96:          authorUid: customerUid,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:114:        expect(doc['authorUid'], equals(customerUid));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:118:        expect(doc['readByUids'], contains(customerUid));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:149:            authorUid: customerUid,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:173:            authorUid: customerUid,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:362:          'authorUid': customerUid,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:367:          'readByUids': <String>[customerUid],
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:426:          'authorUid': customerUid,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:431:          'readByUids': <String>[customerUid],

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content functions/test/update_message_preview.test.ts | ForEach-Object { $i++; if($i -le 230){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:
   1: // =============================================================================
   2: // updateMessagePreview tests â€” Phase 7 chat preview CF migration.
   3: //
   4: // Coverage (9 tests, no idempotency claim â€” see CF doc comment):
   5: //   1. text + customer    â†’ preview written; unreadCountForShopkeeper += 1
   6: //   2. text + bhaiya      â†’ preview written; unreadCountForCustomer += 1
   7: //   3. text + munshi      â†’ same as bhaiya
   8: //   4. text + beta        â†’ same as bhaiya
   9: //   5. voice_note         â†’ preview is 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ'
  10: //   6. system             â†’ preview is first 80 chars of textBody
  11: //   7. price_proposal     â†’ preview is 'à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ: â‚¹{price}'
  12: //   8. cross-tenant       â†’ writes target shops/{eventShopId}, not other shops
  13: //   9. unknown authorRole â†’ preview written; unread NOT incremented (warn)
  14: //
  15: // NOTE: at-least-once delivery is NOT tested as idempotent. The CF
  16: // explicitly accepts best-effort behavior for unread counters; real
  17: // idempotency is queued for Phase 9+. See update_message_preview.ts
  18: // doc comment.
  19: // =============================================================================
  20: 
  21: /* eslint-disable @typescript-eslint/no-explicit-any */
  22: 
  23: // ---- Mocks (must come before importing the CF) ----
  24: 
  25: const mockBatchSet = jest.fn();
  26: const mockBatchUpdate = jest.fn();
  27: const mockBatchCommit = jest.fn().mockResolvedValue(undefined);
  28: const mockBatch = jest.fn(() => ({
  29:   set: mockBatchSet,
  30:   update: mockBatchUpdate,
  31:   commit: mockBatchCommit,
  32: }));
  33: 
  34: interface DocRef {
  35:   _path: string;
  36:   get: () => Promise<{
  37:     exists: boolean;
  38:     data: () => Record<string, unknown> | undefined;
  39:   }>;
  40: }
  41: 
  42: // Test-controlled doc shapes. Each test sets these before invoking
  43: // handleMessageCreate to control:
  44: //   - thread existence + customerUid (trusted unread routing â€” Codex r2 #1)
  45: //   - project existence + customerUid (cross-customer ownership check â€”
  46: //     Codex r4 #1)
  47: let mockThreadDoc: {
  48:   exists: boolean;
  49:   data?: Record<string, unknown>;
  50: } = {
  51:   exists: true,
  52:   data: { customerUid: 'cust-default' },
  53: };
  54: let mockProjectDoc: {
  55:   exists: boolean;
  56:   data?: Record<string, unknown>;
  57: } = {
  58:   exists: true,
  59:   data: { customerUid: 'cust-default' },
  60: };
  61: 
  62: function makeDocRef(path: string): DocRef {
  63:   return {
  64:     _path: path,
  65:     get: async () => {
  66:       if (path.includes('/chatThreads/')) {
  67:         return {
  68:           exists: mockThreadDoc.exists,
  69:           data: () => mockThreadDoc.data,
  70:         };
  71:       }
  72:       if (path.includes('/projects/')) {
  73:         return {
  74:           exists: mockProjectDoc.exists,
  75:           data: () => mockProjectDoc.data,
  76:         };
  77:       }
  78:       // Other doc reads are not exercised by the current CF, but return a
  79:       // benign default so any future read-path additions don't silently throw.
  80:       return { exists: true, data: () => ({}) };
  81:     },
  82:   };
  83: }
  84: 
  85: function makeShopRef(shopId: string): {
  86:   collection: (sub: string) => { doc: (id: string) => DocRef };
  87: } {
  88:   return {
  89:     collection: (sub: string) => ({
  90:       doc: (id: string) => makeDocRef(`shops/${shopId}/${sub}/${id}`),
  91:     }),
  92:   };
  93: }
  94: 
  95: const mockFirestore = jest.fn(() => ({
  96:   collection: (name: string) => {
  97:     if (name !== 'shops') {
  98:       throw new Error(`Unexpected top-level collection: ${name}`);
  99:     }
 100:     return {
 101:       doc: (shopId: string) => makeShopRef(shopId),
 102:     };
 103:   },
 104:   batch: mockBatch,
 105: }));
 106: 
 107: const SERVER_TS_SENTINEL = Symbol('server-ts');
 108: const incrementSpy = jest.fn((n: number) => ({ _increment: n }));
 109: 
 110: jest.mock('firebase-admin', () => ({
 111:   firestore: Object.assign(
 112:     () => mockFirestore(),
 113:     {
 114:       FieldValue: {
 115:         serverTimestamp: () => SERVER_TS_SENTINEL,
 116:         increment: (n: number) => incrementSpy(n),
 117:       },
 118:     },
 119:   ),
 120:   initializeApp: jest.fn(),
 121: }));
 122: 
 123: jest.mock('firebase-functions/v2', () => ({
 124:   logger: {
 125:     info: jest.fn(),
 126:     warn: jest.fn(),
 127:     error: jest.fn(),
 128:   },
 129: }));
 130: 
 131: // onDocumentCreated is invoked at module load to wrap the handler. Stub it
 132: // so we can extract the handler that update_message_preview.ts passes in,
 133: // without actually subscribing to Firestore events.
 134: jest.mock('firebase-functions/v2/firestore', () => ({
 135:   onDocumentCreated: (_options: unknown, handler: unknown) => handler,
 136: }));
 137: 
 138: // ---- Imports (after mocks are wired) ----
 139: 
 140: import {
 141:   derivePreview,
 142:   handleMessageCreate,
 143: } from '../src/update_message_preview';
 144: 
 145: // Helper: build a fake event with the shape the handler reads.
 146: function makeEvent(opts: {
 147:   shopId?: string;
 148:   threadId?: string;
 149:   messageId?: string;
 150:   data: Record<string, unknown>;
 151: }): any {
 152:   return {
 153:     data: { data: () => opts.data },
 154:     params: {
 155:       shopId: opts.shopId ?? 'shop_1',
 156:       threadId: opts.threadId ?? 't-1',
 157:       messageId: opts.messageId ?? 'm-1',
 158:     },
 159:   };
 160: }
 161: 
 162: // Helper: scan mockBatchUpdate (and mockBatchSet for legacy) calls for a
 163: // write to a specific path. Returns the update map argument, or undefined
 164: // if no such write happened. Phase 7a r1 (Codex r1 #1) switched the CF
 165: // from batch.set+merge to batch.update; this helper looks at both so the
 166: // helper survives any future tweaks.
 167: function findWrite(path: string): Record<string, unknown> | undefined {
 168:   for (const call of mockBatchUpdate.mock.calls) {
 169:     const ref = call[0] as DocRef;
 170:     if (ref._path === path) {
 171:       return call[1] as Record<string, unknown>;
 172:     }
 173:   }
 174:   for (const call of mockBatchSet.mock.calls) {
 175:     const ref = call[0] as DocRef;
 176:     if (ref._path === path) {
 177:       return call[1] as Record<string, unknown>;
 178:     }
 179:   }
 180:   return undefined;
 181: }
 182: 
 183: beforeEach(() => {
 184:   mockBatchSet.mockClear();
 185:   mockBatchUpdate.mockClear();
 186:   mockBatchCommit.mockClear();
 187:   mockBatchCommit.mockResolvedValue(undefined);
 188:   mockBatch.mockClear();
 189:   mockFirestore.mockClear();
 190:   incrementSpy.mockClear();
 191:   // Default: thread + project both exist, customerUid 'alice' on both
 192:   // (matching, so ownership check passes). Tests override per scenario.
 193:   mockThreadDoc = {
 194:     exists: true,
 195:     data: { customerUid: 'alice' },
 196:   };
 197:   mockProjectDoc = {
 198:     exists: true,
 199:     data: { customerUid: 'alice' },
 200:   };
 201: });
 202: 
 203: describe('updateMessagePreview â€” derivePreview pure helper', () => {
 204:   test('text type returns first 80 chars; longer text gets ellipsis', () => {
 205:     expect(derivePreview({ type: 'text', textBody: 'hello' })).toBe('hello');
 206:     const long = 'a'.repeat(120);
 207:     const out = derivePreview({ type: 'text', textBody: long });
 208:     expect(out.length).toBe(81); // 80 + ellipsis
 209:     expect(out.endsWith('â€¦')).toBe(true);
 210:   });
 211: 
 212:   test('voice_note returns the canonical Hindi label', () => {
 213:     expect(derivePreview({ type: 'voice_note' })).toBe('ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ');
 214:   });
 215: 
 216:   test('price_proposal formats price with INR locale', () => {
 217:     expect(
 218:       derivePreview({ type: 'price_proposal', proposedPrice: 25000 }),
 219:     ).toBe('à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ: â‚¹25,000');
 220:   });
 221: 
 222:   test('price_proposal without proposedPrice returns the bare label', () => {
 223:     expect(derivePreview({ type: 'price_proposal' })).toBe('à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ');
 224:   });
 225: 
 226:   test('system type uses textBody like text type', () => {
 227:     expect(derivePreview({ type: 'system', textBody: 'Order confirmed' }))
 228:       .toBe('Order confirmed');
 229:   });
 230: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- update_message_preview --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2095ms:

> yugma-dukaan-functions@0.1.0 test
> jest update_message_preview --runInBand

PASS test/update_message_preview.test.ts
  updateMessagePreview — derivePreview pure helper
    √ text type returns first 80 chars; longer text gets ellipsis (2 ms)
    √ voice_note returns the canonical Hindi label
    √ price_proposal formats price with INR locale (9 ms)
    √ price_proposal without proposedPrice returns the bare label
    √ system type uses textBody like text type (1 ms)
    √ empty text falls back to default Hindi placeholder
  updateMessagePreview — handleMessageCreate
    √ customer message (authorUid == thread.customerUid) → unreadCountForShopkeeper += 1 (1 ms)
    √ operator message (authorUid != thread.customerUid) → unreadCountForCustomer += 1
    √ r2 (Codex r2 #1) — price-acceptance flow with authorRole="system" but customer authorUid → routed to shopkeeper unread
    √ voice_note preview is the canonical Hindi label
    √ system message preview falls back to textBody
    √ price_proposal preview formats with INR locale
    √ cross-tenant safety: writes target the event shopId, not other shops (1 ms)
    √ r3 (Codex r3 #1) — chatThread parent missing → project preview still updated, thread write skipped, warn logged
    √ r1 — project doc missing (thread exists) → batch.commit rejects, function swallows NOT_FOUND
    √ missing authorUid → preview written, no unread increment, warn logged
    √ r4 (Codex r4 #1) — project parent missing → skip entirely (cannot verify ownership) (1 ms)
    √ r4 (Codex r4 #1) — thread.customerUid != project.customerUid → refuse to update (cross-customer spoof attempt)
    √ thread missing customerUid → ownership check refuses (project has customerUid, thread does not)

Test Suites: 1 passed, 1 total
Tests:       19 passed, 19 total
Snapshots:   0 total
Time:        1.029 s, estimated 2 s
Ran all test suites matching /update_message_preview/i.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1662ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 8f61b8424c37adede23add4cfe33df8c8bccddb4:apps/customer_app/lib/features/chat/chat_controller.dart | Select-Object -First 80; git show 8f61b8424c37adede23add4cfe33df8c8bccddb4:apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart | Select-Object -First 110' in C:\Alok\Business Projects\Almira-Project
 succeeded in 472ms:
// =============================================================================
// ChatController — Riverpod controller for the customer-side chat.
//
// Responsibilities:
//   1. Ensure ChatThread document exists for the project (create if missing)
//   2. Listen to real-time Firestore message stream (P2.4 AC #8)
//   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
//   4. Paginate older messages — limit(20), infinite scroll (P2.4 AC #4)
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadParticipantPatch ONLY
//   - Message documents are written directly (immutable after create per SAD §6)
//
// Per P2.5 AC #4:
//   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
//   - These are system-owned fields — in v1 the Cloud Function handles them.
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

/// Family provider — one controller per projectId.
final chatControllerProvider =
    AsyncNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  ChatController.new,
);

class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
  static final Logger _log = Logger('ChatController');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;
// =============================================================================
// ShopkeeperChatController — Riverpod controller for shopkeeper-side chat.
//
// Per S4.8:
//   AC #1: Chat screen with text input + voice note button (voice deferred)
//   AC #2: Text messages sent as authorRole: "bhaiya" (or beta/munshi)
//   AC #4: Price proposal sending for a specific line item
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadOperatorPatch ONLY
//   - Message documents written directly (immutable after create per SAD §6)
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

/// Family provider — one controller per projectId.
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
    return op.role.name; // 'bhaiya', 'beta', 'munshi' — matches @JsonValue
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 8f61b8424c37adede23add4cfe33df8c8bccddb4:firestore.rules | Select-String -Pattern "match /chatThreads" -Context 15,80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 449ms:

                        );
  
          // Customers can delete their own DRAFT projects (removing last item).
          // Non-draft projects are never deleted (audit trail requirement).
          allow delete: if isSignedIn()
                        && resource.data.customerUid == request.auth.uid
                        && resource.data.state == 'draft';
        }
  
        // ---------------------------------------------------------------------
        // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
        // 1:1 chat per project (threadId == projectId).
        // Metadata doc: participantUids, unread counts, last message preview.
        // ---------------------------------------------------------------------
  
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages/lib_core/lib/src/adapters/comms_channel_firestore.dart | ForEach-Object { $i++; if($i -le 220){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
   1: // =============================================================================
   2: // CommsChannelFirestore â€” default CommsChannel implementation.
   3: //
   4: // Writes/reads Messages in the sub-sub-collection:
   5: //   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
   6: //
   7: // The thread is assumed to exist (created via ChatThreadRepo in Sprint 4
   8: // P2.4). This adapter is strictly the message I/O layer; it does not create
   9: // threads, does not manage participant membership, and does not update
  10: // read-tracking state â€” all of those are separate concerns.
  11: //
  12: // Kill-switch integration: sendText / sendVoiceNote check the
  13: // `firestore_writes_blocked` flag BEFORE any network call via an injected
  14: // probe. The Phase 1.3 KillSwitchListener supplies the real probe in
  15: // production via Firestore onSnapshot on the runtime feature flag doc.
  16: // =============================================================================
  17: 
  18: import 'dart:async';
  19: 
  20: import 'package:cloud_firestore/cloud_firestore.dart';
  21: import 'package:logging/logging.dart';
  22: 
  23: import '../models/message.dart';
  24: import 'comms_channel.dart';
  25: 
  26: /// Default [CommsChannel] â€” Firestore real-time sub-sub-collection writes.
  27: class CommsChannelFirestore implements CommsChannel {
  28:   /// Create the Firestore-backed CommsChannel.
  29:   ///
  30:   /// [firestore] is the current Firebase project's Firestore instance.
  31:   /// [isWriteKillSwitchActive] is the `firestore_writes_blocked` flag probe;
  32:   /// defaults to a no-op that returns false for tests.
  33:   CommsChannelFirestore({
  34:     required FirebaseFirestore firestore,
  35:     FutureOr<bool> Function()? isWriteKillSwitchActive,
  36:   })  : _firestore = firestore,
  37:         _isWriteKillSwitchActive =
  38:             isWriteKillSwitchActive ?? _defaultKillSwitchProbe;
  39: 
  40:   final FirebaseFirestore _firestore;
  41:   final FutureOr<bool> Function() _isWriteKillSwitchActive;
  42: 
  43:   static final Logger _log = Logger('CommsChannelFirestore');
  44: 
  45:   static bool _defaultKillSwitchProbe() => false;
  46: 
  47:   /// Collection reference for the messages sub-sub-collection of a thread.
  48:   /// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
  49:   /// Note: the deployed Firestore rules use `chatThreads` (camelCase) per
  50:   /// `firestore.rules` line 157 â€” this must match or writes get
  51:   /// permission-denied once rules are deployed for chat.
  52:   CollectionReference<Map<String, dynamic>> _messagesCollection(
  53:     String shopId,
  54:     String projectId,
  55:   ) {
  56:     return _firestore
  57:         .collection('shops')
  58:         .doc(shopId)
  59:         .collection('chatThreads')
  60:         .doc(projectId)
  61:         .collection('messages');
  62:   }
  63: 
  64:   @override
  65:   Future<ConversationHandle> openConversation({
  66:     required String shopId,
  67:     required String projectId,
  68:   }) async {
  69:     _validateIds(shopId: shopId, projectId: projectId);
  70: 
  71:     // Firestore backend: return a handle that keys send/observe calls.
  72:     // Does NOT create the parent thread document â€” caller's responsibility
  73:     // via ChatThreadRepo (Sprint 4 P2.4).
  74:     return FirestoreConversationHandle(
  75:       shopId: shopId,
  76:       projectId: projectId,
  77:     );
  78:   }
  79: 
  80:   @override
  81:   Future<void> sendText({
  82:     required String shopId,
  83:     required String projectId,
  84:     required String authorUid,
  85:     required MessageAuthorRole authorRole,
  86:     required String text,
  87:   }) async {
  88:     _validateIds(shopId: shopId, projectId: projectId);
  89:     _validateAuthor(authorUid: authorUid);
  90: 
  91:     if (text.isEmpty) {
  92:       throw const CommsChannelException(
  93:         CommsChannelErrorCode.sendFailed,
  94:         'text must not be empty',
  95:       );
  96:     }
  97: 
  98:     // Kill-switch gate FIRST (per PRD I6.7 AC #7 â€” no network on block).
  99:     final killed = await _isWriteKillSwitchActive();
 100:     if (killed) {
 101:       _log.warning(
 102:         'sendText blocked: kill-switch active (shop=$shopId, project=$projectId)',
 103:       );
 104:       throw const CommsChannelException(
 105:         CommsChannelErrorCode.killSwitchActive,
 106:         'Firestore writes are currently blocked by the kill-switch flag.',
 107:       );
 108:     }
 109: 
 110:     final messageRef = _messagesCollection(shopId, projectId).doc();
 111:     final message = <String, dynamic>{
 112:       'messageId': messageRef.id,
 113:       'shopId': shopId,
 114:       'threadId': projectId,
 115:       'projectId': projectId,
 116:       'authorUid': authorUid,
 117:       // MessageAuthorRole enum values already match their @JsonValue strings
 118:       // exactly (`customer`, `bhaiya`, `beta`, `munshi`, `system`) so
 119:       // `.name` is the right serialization.
 120:       'authorRole': authorRole.name,
 121:       'type': 'text',
 122:       'textBody': text,
 123:       'sentAt': FieldValue.serverTimestamp(),
 124:       'readByUids': <String>[authorUid],
 125:     };
 126: 
 127:     try {
 128:       await messageRef.set(message);
 129:       _log.info(
 130:         'message sent: shop=$shopId, project=$projectId, id=${messageRef.id}',
 131:       );
 132:     } on FirebaseException catch (e) {
 133:       throw CommsChannelException(
 134:         _mapFirestoreError(e.code),
 135:         'Firestore sendText failed: ${e.message ?? e.code}',
 136:         e,
 137:       );
 138:     } on Object catch (e, st) {
 139:       _log.warning('sendText failed with unexpected error: $e\n$st');
 140:       throw CommsChannelException(
 141:         CommsChannelErrorCode.unknown,
 142:         'Unexpected error sending text: $e',
 143:         e,
 144:       );
 145:     }
 146:   }
 147: 
 148:   @override
 149:   Future<void> sendVoiceNote({
 150:     required String shopId,
 151:     required String projectId,
 152:     required String authorUid,
 153:     required MessageAuthorRole authorRole,
 154:     required String voiceNoteId,
 155:     required int durationSeconds,
 156:   }) async {
 157:     _validateIds(shopId: shopId, projectId: projectId);
 158:     _validateAuthor(authorUid: authorUid);
 159: 
 160:     if (voiceNoteId.isEmpty) {
 161:       throw const CommsChannelException(
 162:         CommsChannelErrorCode.sendFailed,
 163:         'voiceNoteId must not be empty',
 164:       );
 165:     }
 166:     if (durationSeconds < 5 || durationSeconds > 60) {
 167:       throw CommsChannelException(
 168:         CommsChannelErrorCode.sendFailed,
 169:         'durationSeconds must be in [5, 60] per PRD B1.6 AC #2, '
 170:         'got $durationSeconds',
 171:       );
 172:     }
 173: 
 174:     final killed = await _isWriteKillSwitchActive();
 175:     if (killed) {
 176:       throw const CommsChannelException(
 177:         CommsChannelErrorCode.killSwitchActive,
 178:         'Firestore writes are currently blocked by the kill-switch flag.',
 179:       );
 180:     }
 181: 
 182:     final messageRef = _messagesCollection(shopId, projectId).doc();
 183:     final message = <String, dynamic>{
 184:       'messageId': messageRef.id,
 185:       'shopId': shopId,
 186:       'threadId': projectId,
 187:       'projectId': projectId,
 188:       'authorUid': authorUid,
 189:       'authorRole': authorRole.name,
 190:       'type': 'voice_note',
 191:       'voiceNoteId': voiceNoteId,
 192:       'voiceNoteDurationSeconds': durationSeconds,
 193:       'sentAt': FieldValue.serverTimestamp(),
 194:       'readByUids': <String>[authorUid],
 195:     };
 196: 
 197:     try {
 198:       await messageRef.set(message);
 199:       _log.info(
 200:         'voice note message sent: shop=$shopId, project=$projectId, '
 201:         'voiceNoteId=$voiceNoteId',
 202:       );
 203:     } on FirebaseException catch (e) {
 204:       throw CommsChannelException(
 205:         _mapFirestoreError(e.code),
 206:         'Firestore sendVoiceNote failed: ${e.message ?? e.code}',
 207:         e,
 208:       );
 209:     }
 210:   }
 211: 
 212:   @override
 213:   Stream<List<Message>> observeMessages({
 214:     required String shopId,
 215:     required String projectId,
 216:   }) {
 217:     _validateIds(shopId: shopId, projectId: projectId);
 218: 
 219:     return _messagesCollection(shopId, projectId)
 220:         .orderBy('sentAt')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "region:|setGlobalOptions|onDocument" -n functions/src | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 420ms:
functions/src\generate_wa_me_link.ts:48:    region: 'asia-south1',
functions/src\aggregate_cost_attribution.ts:49:    region: 'asia-south1',
functions/src\kill_switch.ts:103:    region: 'asia-south1',
functions/src\media_cost_monitor.ts:54:    region: 'asia-south1',
functions/src\phone_auth_quota_monitor.ts:45:    region: 'asia-south1',
functions/src\join_decision_circle.ts:49:    region: 'asia-south1',
functions/src\provision_new_shop.ts:41:    region: 'asia-south1',
functions/src\multi_tenant_audit.ts:51:    region: 'asia-south1',
functions/src\update_message_preview.ts:16:// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
functions/src\update_message_preview.ts:70:  onDocumentCreated,
functions/src\update_message_preview.ts:310:export const updateMessagePreview = onDocumentCreated(
functions/src\update_message_preview.ts:312:    region: 'asia-south1',
functions/src\send_udhaar_reminder.ts:41:    region: 'asia-south1',
functions/src\shop_deactivation_sweep.ts:198:    region: 'asia-south1',
functions/src\trigger_marketing_rebuild.ts:28:import { onDocumentWritten } from 'firebase-functions/v2/firestore';
functions/src\trigger_marketing_rebuild.ts:58:export const triggerMarketingRebuild = onDocumentWritten(
functions/src\trigger_marketing_rebuild.ts:61:    region: 'asia-south1',
functions/src\trigger_marketing_rebuild.ts:68:    // onDocumentWritten fires on create, update, AND delete. When the theme

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content apps/customer_app/lib/features/chat/read_tracking_controller.dart | ForEach-Object { $i++; '"'{0,4}: {1}' -f "'$i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 396ms:
   1: // =============================================================================
   2: // ReadTrackingController Ã¢â‚¬â€ P2.7: multi-participant message read tracking.
   3: //
   4: // AC #1: message doc has readByUids array (already in Message model)
   5: // AC #2: marked read on view by adding session UID
   6: // AC #3: shows "Ã Â¤Â¦Ã Â¥â€¡Ã Â¤â€“Ã Â¤Â¾ Ã Â¤â€”Ã Â¤Â¯Ã Â¤Â¾" with persona labels
   7: // AC #4: shopkeeper sees same status
   8: // AC #5: works without Decision Circle (per-device fallback)
   9: // =============================================================================
  10: 
  11: import 'package:cloud_firestore/cloud_firestore.dart';
  12: import 'package:flutter_riverpod/flutter_riverpod.dart';
  13: import 'package:lib_core/lib_core.dart';
  14: 
  15: /// P2.7 Ã¢â‚¬â€ Read tracking controller.
  16: ///
  17: /// When the customer views a chat thread, marks all unread messages as read
  18: /// by appending the current UID to readByUids.
  19: class ReadTrackingController {
  20:   ReadTrackingController({
  21:     required this.firestore,
  22:     required this.shopId,
  23:   });
  24: 
  25:   final FirebaseFirestore firestore;
  26:   final String shopId;
  27: 
  28:   /// Mark all messages in a thread as read by the current user.
  29:   /// AC #2: adds uid to readByUids via arrayUnion (idempotent).
  30:   Future<void> markThreadAsRead({
  31:     required String projectId,
  32:     required String currentUid,
  33:     required List<Message> messages,
  34:   }) async {
  35:     final batch = firestore.batch();
  36:     var batchCount = 0;
  37: 
  38:     for (final msg in messages) {
  39:       if (msg.readByUids.contains(currentUid)) continue;
  40: 
  41:       final ref = firestore
  42:           .collection('shops')
  43:           .doc(shopId)
  44:           .collection('chatThreads')
  45:           .doc(projectId)
  46:           .collection('messages')
  47:           .doc(msg.messageId);
  48: 
  49:       batch.update(ref, <String, dynamic>{
  50:         'readByUids': FieldValue.arrayUnion([currentUid]),
  51:       });
  52: 
  53:       batchCount++;
  54:       // Firestore batch limit is 500
  55:       if (batchCount >= 500) break;
  56:     }
  57: 
  58:     if (batchCount > 0) {
  59:       await batch.commit();
  60:     }
  61:   }
  62: }
  63: 
  64: /// Provider for marking messages read when chat opens.
  65: final readTrackingProvider = Provider<ReadTrackingController>((ref) {
  66:   final shopId = ref.read(shopIdProviderProvider).shopId;
  67:   return ReadTrackingController(
  68:     firestore: FirebaseFirestore.instance,
  69:     shopId: shopId,
  70:   );
  71: });
  72: 
  73: /// P2.7 AC #3: helper to build "Ã Â¤Â¦Ã Â¥â€¡Ã Â¤â€“Ã Â¤Â¾ Ã Â¤â€”Ã Â¤Â¯Ã Â¤Â¾" label from readByUids.
  74: /// Maps UIDs to persona labels if Decision Circle data is available.
  75: String readStatusLabel(List<String> readByUids, String currentUid) {
  76:   const strings = AppStringsHi();
  77:   // Filter out current user
  78:   final others = readByUids.where((uid) => uid != currentUid).toList();
  79:   if (others.isEmpty) return '';
  80:   if (others.length == 1) return strings.readStatusSeen;
  81:   return strings.readStatusSeenByCount(others.length);
  82: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "unreadCountForOperator" -n .' in C:\Alok\Business Projects\Almira-Project
 succeeded in 396ms:
.\firestore.rules:756:        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:190:The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:192:The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1419: * drafts mistakenly referenced unreadCountForOperator — that's a phantom
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1555:canonical model in chat_thread.dart:25. The stale unreadCountForOperator
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\functions\src\update_message_preview.ts:55:// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\enterprise-hardening-phase-1-security.md:144:Added `shopIsWritable(shopId)` and `affectedKeys().hasOnly(['unreadCountForCustomer', 'unreadCountForOperator', 'lastMessagePreview', 'lastMessageAt', 'updatedAt'])`.
.\docs\reviews\codex-phase-7a-r5.md:54:+        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
.\docs\reviews\codex-phase-7a-r5.md:75:-                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r5.md:165:+// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r5.md:920:-          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r5.md:940:-          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r5.md:947:+      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r5.md:958:-          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
.\docs\reviews\codex-phase-7a-r5.md:1103:  55: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r5.md:1427: 756:         // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
.\docs\reviews\codex-phase-7a-r5.md:1515:firestore.rules:756:        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
.\docs\reviews\codex-phase-7a-r5.md:1574:tools\src\cross_tenant_integrity.test.ts:1536:      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r5.md:1665:functions\src\update_message_preview.ts:55:// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r5.md:6161:                             'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r5.md:6556:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "unreadCountForOperator" -n .' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:51:+        // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:61:-                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:135:+// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:791:-          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:811:-          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:818:+      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:829:-          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
.\docs\reviews\codex-phase-7a-r4.md:1038:  757:         // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:1104:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart -TotalCount 160; Select-String -Path packages/lib_core/lib/src/**/*.dart -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" -CaseSensitive | Select-Object -First 80 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:1218:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6147:// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6315:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "unreadCountForOperator" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6319:C:\Alok\Business Projects\Almira-Project\firestore.rules:757: // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:6320:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r1.md:2532: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6321:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:1226: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6322:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:2049: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6323:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:1399: firestore.rules:616:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6324:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:2119: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6325:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:914: 654	                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6326:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:2466: 135	          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6327:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:976: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6328:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:2741: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6329:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:1071: 668:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6330:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:24919: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6331:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:26837: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\reviews\codex-phase-7a-r4.md:6332:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:27283: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\docs\reviews\codex-phase-7a-r4.md:6333:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:1099: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6334:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:8981: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6335:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1165: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6336:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1816: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6337:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:3060: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6338:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1435: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6339:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1812: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6340:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:1594: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6341:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2144: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6342:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2971: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6343:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:3259: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6344:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:4700: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6345:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:2370: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6346:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3229: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6347:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3242: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
.\docs\reviews\codex-phase-7a-r4.md:6348:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:2547: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6349:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:3406: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6350:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4619: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6351:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4632: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
.\docs\reviews\codex-phase-7a-r4.md:6352:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r3.md:1011: 737:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6353:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:1855: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6354:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4554: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6355:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4567: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
.\docs\reviews\codex-phase-7a-r4.md:6356:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:422: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6357:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:1395: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6358:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:4013: 758:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6359:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:70: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6360:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:691: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6361:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:1103: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6362:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:10587: firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6363:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16024: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6364:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16142: 27: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6365:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6366:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6367:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:3940: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6368:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:4076: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem apps/shopkeeper_app/lib -Recurse -File | Select-String -Pattern 'unreadCountForShopkeeper|applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForOperator' | ForEach-Object { \"{0}:{1}: {2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6369:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:5572: 43: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6370:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6011: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6371:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6632: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6372:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:7044: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6373:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14698: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6374:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14774: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6375:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:120: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6376:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:1093: > firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6377:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:4882: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForShopkeeper|unreadCountForOperator|unreadCountForCustomer" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6378:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:6737: 55: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6379:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12734: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
.\docs\reviews\codex-phase-7a-r4.md:6380:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12745: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
.\docs\reviews\codex-phase-7a-r4.md:6381:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:51: +        // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:6382:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:61: -                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6383:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:135: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6384:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:791: -          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6385:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:811: -          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6386:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:818: +      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:6387:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:829: -          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
.\docs\reviews\codex-phase-7a-r4.md:6388:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1038: 757:         // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:6389:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1104: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart -TotalCount 160; Select-String -Path packages/lib_core/lib/src/**/*.dart -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" -CaseSensitive | Select-Object -First 80 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6390:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1218: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6391:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6147: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6392:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6315: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "unreadCountForOperator" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6393:C:\Alok\Business Projects\Almira-Project\docs\reviews\enterprise-hardening-phase-1-security.md:144: Added `shopIsWritable(shopId)` and `affectedKeys().hasOnly(['unreadCountForCustomer', 'unreadCountForOperator', 'lastMessagePreview', 'lastMessageAt', 'updatedAt'])`.
.\docs\reviews\codex-phase-7a-r4.md:6394:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34: > - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\reviews\codex-phase-7a-r4.md:6395:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:190: The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.
.\docs\reviews\codex-phase-7a-r4.md:6396:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:192: The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.
.\docs\reviews\codex-phase-7a-r4.md:6397:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1419: * drafts mistakenly referenced unreadCountForOperator — that's a phantom
.\docs\reviews\codex-phase-7a-r4.md:6398:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1555: canonical model in chat_thread.dart:25. The stale unreadCountForOperator
.\docs\reviews\codex-phase-7a-r4.md:6399:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816: - [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\docs\reviews\codex-phase-7a-r4.md:6400:C:\Alok\Business Projects\Almira-Project\functions\lib\update_message_preview.js:56: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6401:C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:55: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6402:C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:1265: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:6403:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1536: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:6409:+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
.\docs\reviews\codex-phase-7a-r4.md:6419:+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
.\docs\reviews\codex-phase-7a-r4.md:6429:+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
.\docs\reviews\codex-phase-7a-r4.md:6436:C:\Alok\Business Projects\Almira-Project\firestore.rules:757: // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:6437:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r1.md:2532: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6438:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:1226: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6439:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r2.md:2049: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6440:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:1399: firestore.rules:616:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6441:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5a-r3.md:2119: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6442:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:914: 654	                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6443:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r1.md:2466: 135	          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6444:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:976: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6445:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r2.md:2741: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6446:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:1071: 668:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6447:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:24919: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6448:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:26837: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\reviews\codex-phase-7a-r4.md:6449:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r3.md:27283: C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\docs\reviews\codex-phase-7a-r4.md:6450:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:1099: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6451:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r4.md:8981: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6452:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1165: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6453:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:1816: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6454:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r5.md:3060: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6455:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1435: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6456:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r6.md:1812: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6457:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:1594: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6458:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2144: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6459:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:2971: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6460:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:3259: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6461:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-5b-r7.md:4700: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6462:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:2370: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6463:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3229: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6464:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r1.md:3242: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
.\docs\reviews\codex-phase-7a-r4.md:6465:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:2547: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6466:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:3406: unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6467:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4619: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6468:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r2.md:4632: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
.\docs\reviews\codex-phase-7a-r4.md:6469:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r3.md:1011: 737:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6470:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:1855: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6471:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4554: tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6472:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r4.md:4567: tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date()
.\docs\reviews\codex-phase-7a-r4.md:6473:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:422: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6474:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:1395: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6475:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-6-r5.md:4013: 758:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6476:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:70: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6477:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:691: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6478:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:1103: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6479:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:10587: firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6480:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16024: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6481:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r1.md:16142: 27: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6482:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6483:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6484:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:3940: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6485:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:4076: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem apps/shopkeeper_app/lib -Recurse -File | Select-String -Pattern 'unreadCountForShopkeeper|applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForOperator' | ForEach-Object { \"{0}:{1}: {2}\" -f "'$_.Path, $_.LineNumber, $_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6486:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:5572: 43: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6487:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6011: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6488:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:6632: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6489:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:7044: Line       :                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6490:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14698: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:108: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6491:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:14774: C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r2.md:1135: C:\Alok\Business Projects\Almira-Project\firestore.rules:758: 'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6492:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:120: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6493:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:1093: > firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6494:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:4882: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForShopkeeper|unreadCountForOperator|unreadCountForCustomer" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6495:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:6737: 55: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6496:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12734: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
.\docs\reviews\codex-phase-7a-r4.md:6497:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r3.md:12745: For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
.\docs\reviews\codex-phase-7a-r4.md:6498:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:51: +        // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:6499:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:61: -                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r4.md:6500:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:135: +// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6501:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:791: -          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r4.md:6502:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:811: -          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-7a-r4.md:6503:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:818: +      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:6504:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:829: -          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
.\docs\reviews\codex-phase-7a-r4.md:6505:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1038: 757:         // increments. The previous form used `unreadCountForOperator`,
.\docs\reviews\codex-phase-7a-r4.md:6506:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1104: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/chat_thread.dart -TotalCount 160; Select-String -Path packages/lib_core/lib/src/**/*.dart -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" -CaseSensitive | Select-Object -First 80 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6507:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:1218: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart | Select-String -Pattern "unreadCountForOperator|unreadCountForShopkeeper|unreadCountForCustomer|lastMessagePreview|lastMessageAt" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6508:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6147: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6509:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-phase-7a-r4.md:6315: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "unreadCountForOperator" | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r4.md:6510:C:\Alok\Business Projects\Almira-Project\docs\reviews\enterprise-hardening-phase-1-security.md:144: Added `shopIsWritable(shopId)` and `affectedKeys().hasOnly(['unreadCountForCustomer', 'unreadCountForOperator', 'lastMessagePreview', 'lastMessageAt', 'updatedAt'])`.
.\docs\reviews\codex-phase-7a-r4.md:6511:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34: > - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\reviews\codex-phase-7a-r4.md:6512:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:190: The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.
.\docs\reviews\codex-phase-7a-r4.md:6513:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:192: The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.
.\docs\reviews\codex-phase-7a-r4.md:6514:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1419: * drafts mistakenly referenced unreadCountForOperator — that's a phantom
.\docs\reviews\codex-phase-7a-r4.md:6515:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1555: canonical model in chat_thread.dart:25. The stale unreadCountForOperator
.\docs\reviews\codex-phase-7a-r4.md:6516:C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816: - [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\docs\reviews\codex-phase-7a-r4.md:6517:C:\Alok\Business Projects\Almira-Project\functions\lib\update_message_preview.js:56: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6518:C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:55: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r4.md:6519:C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:1265: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:6520:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1536: // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:6526:+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
.\docs\reviews\codex-phase-7a-r4.md:6536:+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
.\docs\reviews\codex-phase-7a-r4.md:6546:+ ... curse -File | Select-String -Pattern "unreadCountForOperator" | ForEa ...
.\docs\reviews\codex-phase-7a-r4.md:7659: 1536:       // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
.\docs\reviews\codex-phase-7a-r4.md:13154:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\reviews\codex-phase-7a-r4.md:13168:The canonical `ChatThread` model is `packages/lib_core/lib/src/models/chat_thread.dart:24-25`, which defines exactly two unread fields: `unreadCountForCustomer` and **`unreadCountForShopkeeper`**. The `firestore.rules:616` allowlist mistakenly references `unreadCountForOperator` — a phantom field with no corresponding model attribute and no callsites in `apps/`. The CF MUST write `unreadCountForShopkeeper`, NOT `unreadCountForOperator`. The earlier r1 plan's CF code wrote the wrong field; r2 corrects this.
.\docs\reviews\codex-phase-7a-r4.md:13170:The `unreadCountForOperator` allowlist entry in `firestore.rules:616` is dead code (drift introduced by an earlier rule refactor). Removing it is queued as a separate small cleanup PR independent of Phase 7 — it does not block Phase 7 and is not in this plan's scope.
.\docs\reviews\codex-phase-7a-r4.md:13233: * drafts mistakenly referenced unreadCountForOperator — that's a phantom
.\docs\reviews\codex-phase-7a-r4.md:13260:canonical model in chat_thread.dart:25. The stale unreadCountForOperator
.\docs\reviews\codex-phase-7a-r4.md:13266:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\docs\reviews\codex-phase-7a-r4.md:13314: * drafts mistakenly referenced unreadCountForOperator â€” that's a phantom
.\docs\reviews\codex-phase-7a-r4.md:13341:canonical model in chat_thread.dart:25. The stale unreadCountForOperator
.\docs\reviews\codex-phase-7a-r4.md:13347:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message â€” replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\docs\reviews\codex-phase-7a-r3.md:120:+// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r3.md:1093:> firestore.rules:758:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-7a-r3.md:4882:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "applyOperatorPatch|ChatThreadOperatorPatch|unreadCountForShopkeeper|unreadCountForOperator|unreadCountForCustomer" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-7a-r3.md:6737:  55: // of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r3.md:12734:  For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
.\docs\reviews\codex-phase-7a-r3.md:12745:  For customer-authored messages this increments `unreadCountForShopkeeper`, but the current client/rules path does not reset that field: the shopkeeper controller never applies a reset, and the chatThread rule still allowlists `unreadCountForOperator` rather than `unreadCountForShopkeeper`. Once this ships, shopkeeper unread counts can only grow, so any badge or retry-healing logic based on this counter will be stale.
.\docs\reviews\codex-phase-5a-r2.md:1226:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5a-r2.md:2049:          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-7a-r2.md:108:+// of the rules included a phantom `unreadCountForOperator` field with no
.\docs\reviews\codex-phase-7a-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 90643)
.\docs\reviews\codex-phase-6-r5.md:422:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-6-r5.md:1395:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-6-r5.md:4013: 758:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r5.md:1165:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r5.md:1816: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r5.md:3060: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-5b-r2.md:976:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r2.md:2741:          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-6-r1.md:2370:          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-6-r1.md:3229:  tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-6-r1.md:3242:  tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date() 
.\docs\reviews\codex-phase-6-r1.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 273771)
.\docs\reviews\codex-phase-5b-r1.md:914:654	                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r1.md:2466:135	          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-5b-r4.md:1099:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r4.md:8981:          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-6-r4.md:1855:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-6-r4.md:4554:  tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-6-r4.md:4567:  tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date() 
.\docs\reviews\codex-phase-6-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 331410)
.\docs\reviews\codex-phase-6-r3.md:1011:737:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-6-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 102310)
.\docs\reviews\codex-phase-6-r2.md:2547: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-6-r2.md:3406:          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-6-r2.md:4619:  tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
.\docs\reviews\codex-phase-6-r2.md:4632:  tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date() 
.\docs\reviews\codex-phase-5b-r7.md:1594:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r7.md:2144: 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r7.md:2971:                           'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r7.md:3259:                             'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r7.md:4700:          unreadCountForOperator: 1,
.\docs\reviews\codex-phase-5b-r3.md:1071: 668:                            'unreadCountForCustomer', 'unreadCountForOperator',
.\docs\reviews\codex-phase-5b-r3.md:24919: 135:           unreadCountForOperator: 1,
.\docs\reviews\codex-phase-5b-r3.md:26837:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:34:> - **Phase 7 (D6 + CF code):** Fixed chat schema drift — the canonical model is `unreadCountForShopkeeper` (per `packages/lib_core/lib/src/models/chat_thread.dart:25`), not `unreadCountForOperator`. The latter is a stale entry in `firestore.rules:616` allowlist that has no callsites. CF now writes `unreadCountForShopkeeper`. Idempotency claim is **removed** — `FieldValue.increment(1)` is not idempotent against Cloud Functions at-least-once retries, and we do not add a tracking doc in this phase. The plan now states this honestly. Schema-rename of `unreadCountForOperator` → removal from rule allowlist is queued as a separate cleanup follow-up.
.\docs\reviews\codex-phase-5b-r3.md:27283:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1816:- [x] **Codex r1 #2 (Phase 7 chat schema + idempotency):** D6 + Step 7a.1 test list + Step 7a.2 CF source updated. CF writes `unreadCountForShopkeeper` (not `unreadCountForOperator`) per `chat_thread.dart:25`. authorRole switch handles all four canonical values (customer/bhaiya/beta/munshi) plus unknown defensive default. Idempotency claim REMOVED from CF doc-comment, test list, and PR 7a commit message — replaced with explicit "best-effort, at-least-once delivery; unread counter is not idempotent" disclosure. Real idempotency mechanism deferred to Phase 9+. CF unit-test count is now 9 (not 7).
.\tools\src\cross_tenant_integrity.test.ts:1536:      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/package.json; Get-Content tools/tsconfig.json; Get-ChildItem tools' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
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
{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "lib": ["es2022"],
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": false,
    "sourceMap": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}


    Directory: C:\Alok\Business Projects\Almira-Project\tools


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----          5/1/2026   6:54 PM                .tmp-config                                                          
d-----         4/30/2026   4:53 PM                dist                                                                 
d-----          5/1/2026   6:10 PM                node_modules                                                         
d-----          5/1/2026  10:38 PM                src                                                                  
-a----          5/1/2026   1:09 AM           3077 audit_phase3_doc_drift.sh                                            
-a----         4/30/2026  11:25 PM           5235 audit_project_patch_imports.sh                                       
-a----         4/11/2026   6:53 PM           9514 generate_devanagari_subset.sh                                        
-a----         4/30/2026   5:02 PM            578 jest.config.js                                                       
-a----          5/1/2026   6:13 PM         265245 package-lock.json                                                    
-a----          5/1/2026   6:13 PM            784 package.json                                                         
-a----         4/11/2026   9:27 AM            545 tsconfig.json                                                        



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/jest.config.js' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
/** @type {import('jest').Config} */
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  rootDir: 'src',
  testMatch: ['**/*.test.ts', '**/*.spec.ts'],
  testTimeout: 30000,
  verbose: true,
  // Run test files sequentially so both can share the single Firestore
  // emulator without clearFirestore() in one file racing against seeding
  // in another. Both cross_tenant_integrity.test.ts (Firestore) and
  // cross_tenant_storage.test.ts (Storage, also seeds Firestore for
  // shopIsWritable lookups) call clearFirestore() in beforeEach.
  maxWorkers: 1,
};

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1552ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/lib/update_message_preview.js -TotalCount 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/lib/update_message_preview.js -Pattern "firestore" -Context 0,2 | Select-Object -First 10' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:

> functions\lib\update_message_preview.js:5:// Firestore-trigger CF on
  functions\lib\update_message_preview.js:6://   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  functions\lib\update_message_preview.js:7:// that:
> functions\lib\update_message_preview.js:45:// request.auth.uid` per firestore.rules:784) with the parent thread's
  functions\lib\update_message_preview.js:46:// `customerUid`. The previous form used the message's `authorRole` field,
  functions\lib\update_message_preview.js:47:// which is NOT securely bound by the message-create rule and which the
> functions\lib\update_message_preview.js:64://          allowlist in firestore.rules
  functions\lib\update_message_preview.js:65:// 7a → 7b → 7c. Each as its own PR with its own Codex review.
  functions\lib\update_message_preview.js:66:// 
=============================================================================
> functions\lib\update_message_preview.js:105:const firestore_1 = require("firebase-functions/v2/firestore");
  functions\lib\update_message_preview.js:106:const v2_1 = require("firebase-functions/v2");
  functions\lib\update_message_preview.js:107:const PREVIEW_MAX_CHARS = 80;
> functions\lib\update_message_preview.js:132:/// directly with a mocked admin.firestore() and a constructed event.
  functions\lib\update_message_preview.js:133:async function handleMessageCreate(event) {
  functions\lib\update_message_preview.js:134:    const snap = event.data;
> functions\lib\update_message_preview.js:143:    // request.auth.uid` on message create (firestore.rules:784).
  functions\lib\update_message_preview.js:144:    const authorUid = message.authorUid;
> functions\lib\update_message_preview.js:145:    const db = admin.firestore();
  functions\lib\update_message_preview.js:146:    const shopRef = db.collection('shops').doc(shopId);
  functions\lib\update_message_preview.js:147:    // threadId == projectId (1:1 chat per project per PRD P2.4).
> functions\lib\update_message_preview.js:228:    const now = admin.firestore.FieldValue.serverTimestamp();
  functions\lib\update_message_preview.js:229:    // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails 
with
  functions\lib\update_message_preview.js:230:    // NOT_FOUND if the parent doc does not exist, which we catch below. 
set
> functions\lib\update_message_preview.js:251:            threadUpdate[unreadField] = 
admin.firestore.FieldValue.increment(1);
  functions\lib\update_message_preview.js:252:        }
  functions\lib\update_message_preview.js:253:        batch.update(threadRef, threadUpdate);
> functions\lib\update_message_preview.js:259:        // Firestore Admin SDK rejects batch.update on a missing doc 
with a
  functions\lib\update_message_preview.js:260:        // NOT_FOUND-class error. Treat as a defensive skip: the message 
is
  functions\lib\update_message_preview.js:261:        // already written to the messages subcollection, but a parent 
/projects



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firebase.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 413ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-7a-r5.md -TotalCount 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de68e-48ea-70a0-9469-fd1e52274246
--------
user
changes against 'enterprise-hardening/phase-6'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 417ms:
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
index 0000000..ba4d76e
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,318 @@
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
+export function derivePreview(message: Record<string, unknown>): string {
+  const type = message.type as string | undefined;
+  switch (type) {
+    case 'voice_note':
+      return 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ';
+    case 'price_proposal': {
+      const price = message.proposedPrice as number | undefined;
+      return price != null

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-7a-r5.md -Tail 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 409ms:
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
+export function derivePreview(message: Record<string, unknown>): string {
+  const type = message.type as string | undefined;
+  switch (type) {
+    case 'voice_note':
+      return 'Ã°Å¸Å½Â¤ Ã Â¤â€ Ã Â¤ÂµÃ Â¤Â¾Ã Â¤Å“Ã Â¤Â¼ Ã Â¤Â¨Ã Â¥â€¹Ã Â¤Å¸';
+    case 'price_proposal': {
+      const price = message.proposedPrice as number | undefined;
+      return price != null

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-7a-r5.md -Tail 80' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 8f61b8424c37adede23add4cfe33df8c8bccddb4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint -- --quiet' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1561ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test --quiet


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint -- --quiet' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T02:43:26.603434Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.7 seconds
Output:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts --quiet

'eslint' is not recognized as an internal or external command,
operable program or batch file.

 exited 1 in 680ms:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts --quiet

'eslint' is not recognized as an internal or external command,
operable program or batch file.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "unread|badge|lastMessage" -n apps/shopkeeper_app apps/customer_app packages/lib_core/lib/src | Select-Object -First 300' in C:\Alok\Business Projects\Almira-Project
 succeeded in 455ms:
packages/lib_core/lib/src\components\yugma_empty_state.dart:37:            // Warm-toned icon in a circular badge
packages/lib_core/lib/src\locale\strings_hi.dart:720:  // ---- §25 D-2: Order list state badge labels ----
packages/lib_core/lib/src\locale\strings_en.dart:717:  // ---- §25 D-2: Order list state badge labels ----
packages/lib_core/lib/src\locale\strings_base.dart:106:  /// "Sunil-bhaiya's pick" badge on curated shortlist cards.
packages/lib_core/lib/src\locale\strings_base.dart:250:  /// "Accepted" badge shown on an already-accepted proposal.
packages/lib_core/lib/src\locale\strings_base.dart:415:  /// Voice note / photo upload pending badge.
packages/lib_core/lib/src\locale\strings_base.dart:525:  /// Reminder count badge with parameter — "Reminded: {count}/3".
packages/lib_core/lib/src\locale\strings_base.dart:617:  /// "Negotiating" state badge label.
packages/lib_core/lib/src\locale\strings_base.dart:788:  // §25 — D-2: Order list state badge labels
packages/lib_core/lib/src\locale\strings_base.dart:791:  /// State badge: draft.
packages/lib_core/lib/src\locale\strings_base.dart:794:  /// State badge: negotiating.
packages/lib_core/lib/src\locale\strings_base.dart:797:  /// State badge: committed.
packages/lib_core/lib/src\locale\strings_base.dart:800:  /// State badge: paid.
packages/lib_core/lib/src\locale\strings_base.dart:803:  /// State badge: delivering.
packages/lib_core/lib/src\locale\strings_base.dart:806:  /// State badge: awaiting verification.
packages/lib_core/lib/src\locale\strings_base.dart:809:  /// State badge: closed.
packages/lib_core/lib/src\locale\strings_base.dart:812:  /// State badge: cancelled.
packages/lib_core/lib/src\locale\strings_base.dart:1015:  /// Settled badge: "चुकता"
packages/lib_core/lib/src\components\browse\sku_detail_card.dart:6://   2. Price section: selling price + MRP strikethrough + discount badge
packages/lib_core/lib/src\components\browse\sku_detail_card.dart:259:        // Image count badge — bottom-right
packages/lib_core/lib/src\components\browse\sku_detail_card.dart:322:          // Discount badge
packages/lib_core/lib/src\theme\tokens.dart:57:  /// Antique brass for dividers, badges, highlights.
packages/lib_core/lib/src\components\browse\shortlist_screen.dart:93:              true, // All cards in a curated shortlist get the badge per B1.4 AC #4
packages/lib_core/lib/src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
packages/lib_core/lib/src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages/lib_core/lib/src\models\chat_thread_patch.dart:7://   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
packages/lib_core/lib/src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
packages/lib_core/lib/src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
packages/lib_core/lib/src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib/src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src\models\chat_thread_patch.dart:56:    DateTime? lastMessageAt,
packages/lib_core/lib/src\models\chat_thread_patch.dart:57:    String? lastMessagePreview,
packages/lib_core/lib/src\models\chat_thread_patch.dart:64:    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
packages/lib_core/lib/src\models\chat_thread_patch.dart:65:    if (lastMessagePreview != null) {
packages/lib_core/lib/src\models\chat_thread_patch.dart:66:      out['lastMessagePreview'] = lastMessagePreview;
packages/lib_core/lib/src\components\browse\curated_shortlist_card.dart:10:// badge. Body shows Devanagari name, English name, material + dimensions,
packages/lib_core/lib/src\components\browse\curated_shortlist_card.dart:48:  /// Localized label for "Sunil-bhaiya ki pasand" badge — from
packages/lib_core/lib/src\components\browse\curated_shortlist_card.dart:55:  /// Whether to show the "Sunil-bhaiya ki pasand" badge.
packages/lib_core/lib/src\components\browse\curated_shortlist_card.dart:109:                  // Thumbnail with optional "top pick" badge
packages/lib_core/lib/src\components\chat\price_proposal_bubble.dart:14://   - "Accepted" badge when the proposal has been acted on
packages/lib_core/lib/src\components\chat\price_proposal_bubble.dart:123:          // Accept button or Accepted badge
packages/lib_core/lib/src\models\chat_thread.dart:22:    DateTime? lastMessageAt,
packages/lib_core/lib/src\models\chat_thread.dart:23:    String? lastMessagePreview,
packages/lib_core/lib/src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib/src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
packages/lib_core/lib/src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
packages/lib_core/lib/src\models\project_patch.dart:51:    /// Function writing to the operator's unread field, not the customer's).
packages/lib_core/lib/src\models\project_patch.dart:52:    int? unreadCountForCustomer,
packages/lib_core/lib/src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
packages/lib_core/lib/src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib/src\models\project_patch.dart:165:/// डिलीवरी पर" badge; the operator marks paid (and increments
packages/lib_core/lib/src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src\models\project_patch.dart:373:/// All three fields maintain monotonic invariants — `lastMessageAt` uses
packages/lib_core/lib/src\models\project_patch.dart:378:    String? lastMessagePreview,
packages/lib_core/lib/src\models\project_patch.dart:379:    DateTime? lastMessageAt,
packages/lib_core/lib/src\models\project_patch.dart:387:    if (lastMessagePreview != null) {
packages/lib_core/lib/src\models\project_patch.dart:388:      out['lastMessagePreview'] = lastMessagePreview;
packages/lib_core/lib/src\models\project_patch.dart:390:    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
packages/lib_core/lib/src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
packages/lib_core/lib/src\models\project.dart:53:///                   `unreadCountForShopkeeper`
packages/lib_core/lib/src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
packages/lib_core/lib/src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib/src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src\models\project.dart:125:    String? lastMessagePreview,
packages/lib_core/lib/src\models\project.dart:129:    DateTime? lastMessageAt,
packages/lib_core/lib/src\models\inventory_sku.dart:156:  /// badge on the working-light fallback.
packages/lib_core/lib/src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
packages/lib_core/lib/src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:330:                          // Floating price badge — top-right
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:1073:/// Product card — image-dominant, clean price, stock badge.
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:1128:                  // Discount badge — top-left (like Flipkart)
apps/customer_app\lib\features\udhaar\customer_udhaar_screen.dart:212:            // Row: recorded amount + closed badge
apps/customer_app\lib\features\chat\read_tracking_controller.dart:17:/// When the customer views a chat thread, marks all unread messages as read
apps/customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps/customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps/customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps/customer_app\lib\features\chat\chat_controller.dart:146:    // Reset customer unread count on open.
apps/customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
apps/shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:294:          // Price + stock badge
apps/shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:10:// AC #8: reminder count badge per card
apps/shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:208:                // AC #8: reminder count badge
apps/customer_app\lib\features\orders\order_list_screen.dart:5:// Each card: state badge in Devanagari, total amount, last updated,
apps/customer_app\lib\features\orders\order_list_screen.dart:54:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/customer_app\lib\features\orders\order_list_screen.dart:123:/// C3.10 AC #2: project card with state badge, total, items count, message preview.
apps/customer_app\lib\features\orders\order_list_screen.dart:153:                // State badge
apps/customer_app\lib\features\orders\order_list_screen.dart:203:            if (project.lastMessagePreview != null) ...[
apps/customer_app\lib\features\orders\order_list_screen.dart:206:                project.lastMessagePreview!,
apps/customer_app\lib\features\orders\order_list_screen.dart:220:  /// C3.10 AC #2: state badge â€” locale-aware via AppStrings.
apps/shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:8:// AC #8: lifetime reminder cap badge
apps/customer_app\lib\features\orders\order_detail_screen.dart:59:      'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps/customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:258:            // B1.7 AC #6: update Project lastMessagePreview.
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:261:            // lastMessagePreview/lastMessageAt are in the operator firestore.rules
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:269:              'lastMessagePreview': '🎤 आवाज़ नोट',
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:270:              'lastMessageAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app\lib\features\orders\active_projects_screen.dart:6://   AC #2: Card shows customer name, state badge, total, items count,
apps/shopkeeper_app\lib\features\orders\active_projects_screen.dart:292:            // Top row: customer name + state badge
apps/shopkeeper_app\lib\features\orders\active_projects_screen.dart:363:            if (project.lastMessagePreview != null) ...[
apps/shopkeeper_app\lib\features\orders\active_projects_screen.dart:366:                project.lastMessagePreview!,
apps/shopkeeper_app\lib\features\orders\active_projects_screen.dart:383:/// Devanagari state badge with color coding.
apps/shopkeeper_app\lib\features\orders\project_detail_screen.dart:5://   AC #1: Single scroll — state badge, total, line items, customer info,
apps/shopkeeper_app\lib\features\orders\project_detail_screen.dart:42:    'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/shopkeeper_app\lib\features\curation\curation_screen.dart:11:// AC #8: badge showing count per tab
apps/shopkeeper_app\lib\features\curation\curation_screen.dart:153:                    // AC #8: badge
apps/shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:49:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/shopkeeper_app\lib\features\dashboard\home_dashboard.dart:9:// chat unread count, udhaar summary, presence toggle, analytics tile.
apps/shopkeeper_app\lib\features\dashboard\home_dashboard.dart:30:// SU006: Dashboard count badge providers (Firestore-backed)
apps/shopkeeper_app\lib\features\dashboard\home_dashboard.dart:250:/// SU006: shows pending order count badge.
apps/shopkeeper_app\lib\features\dashboard\home_dashboard.dart:448:/// SU006: shows open udhaar count badge.
apps/shopkeeper_app\lib\features\dashboard\home_dashboard.dart:503:// SU006: Reusable count badge widget for dashboard section cards.
apps/shopkeeper_app\lib\features\dashboard\todays_task_card.dart:136:                // Estimated time badge

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages/lib_core/lib/src/models/project.dart | ForEach-Object { $i++; if($i -le 150){ '"'{0,4}: {1}' -f "'$i, $_ } }; $i=0; Get-Content packages/lib_core/lib/src/models/project_patch.dart | ForEach-Object { $i++; if($i -le 280){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 462ms:
   1: // =============================================================================
   2: // Project â€” Freezed model for /shops/{shopId}/projects/{projectId}.
   3: //
   4: // Schema per SAD v1.0.4 Â§5, Project section, with Â§9 v1.0.4 field-partition
   5: // table annotations. Every field is tagged with its partition owner in the
   6: // doc comment so the sealed-union patches in `project_patch.dart` stay in
   7: // sync without drift.
   8: // =============================================================================
   9: 
  10: import 'package:freezed_annotation/freezed_annotation.dart';
  11: 
  12: import 'line_item.dart';
  13: 
  14: part 'project.freezed.dart';
  15: part 'project.g.dart';
  16: 
  17: /// Project state machine â€” owned by operator (cannot be written by customer
  18: /// except for the special `draft â†’ cancelled` transition, gated by rule).
  19: enum ProjectState {
  20:   @JsonValue('draft')
  21:   draft,
  22: 
  23:   @JsonValue('negotiating')
  24:   negotiating,
  25: 
  26:   @JsonValue('committed')
  27:   committed,
  28: 
  29:   @JsonValue('paid')
  30:   paid,
  31: 
  32:   @JsonValue('delivering')
  33:   delivering,
  34: 
  35:   @JsonValue('closed')
  36:   closed,
  37: 
  38:   @JsonValue('awaiting_verification')
  39:   awaitingVerification,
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
 136:   }) = _Project;
 137: 
 138:   factory Project.fromJson(Map<String, dynamic> json) =>
 139:       _$ProjectFromJson(json);
 140: 
 141:   const Project._();
 142: 
 143:   /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
 144:   /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).
 145:   bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
 146: }
   1: // =============================================================================
   2: // Project patches â€” the three partition-scoped patch types for Project writes.
   3: //
   4: // This file is the compile-time enforcement of PRD Standing Rule 11 and
   5: // SAD v1.0.4 Â§9 field-partition discipline.
   6: //
   7: // **Critical design note â€” why three SEPARATE classes, not one sealed union:**
   8: //
   9: // If these were variants of a single sealed `ProjectPatch` class, a customer_app
  10: // import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`
  11: // calls â€” which is exactly the bug we're trying to prevent. By making them three
  12: // independent classes, the Dart import graph becomes the enforcement mechanism:
  13: //
  14: //   - `customer_app` imports ONLY `ProjectCustomerPatch` + `ProjectCustomerCancelPatch`
  15: //   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
  16: //   - Cloud Functions import ONLY `ProjectSystemPatch`
  17: //
  18: // Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI
  19: // (PRD I6.12 AC #3) and by the negative compilation test at
  20: // `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.
  21: //
  22: // The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and
  23: // `udhaar_ledger_patch.dart` follow the identical pattern.
  24: // =============================================================================
  25: 
  26: import 'package:freezed_annotation/freezed_annotation.dart';
  27: 
  28: import 'line_item.dart';
  29: import 'project.dart';
  30: 
  31: part 'project_patch.freezed.dart';
  32: 
  33: // -----------------------------------------------------------------------------
  34: // Customer-owned patches
  35: // -----------------------------------------------------------------------------
  36: 
  37: /// Fields the customer_app is allowed to mutate on a Project document.
  38: ///
  39: /// Partition per SAD Â§9 v1.0.4: customer-owned = `occasion` (at creation only),
  40: /// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
  41: /// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
  42: @freezed
  43: class ProjectCustomerPatch with _$ProjectCustomerPatch {
  44:   const factory ProjectCustomerPatch({
  45:     /// Write-once at Project creation. Attempting to change after the Project
  46:     /// is no longer in `draft` state is rejected by the security rule.
  47:     String? occasion,
  48: 
  49:     /// Reset to 0 by customer on project open. Monotonic â€” cannot increase
  50:     /// from customer side (the incrementing happens via new-message Cloud
  51:     /// Function writing to the operator's unread field, not the customer's).
  52:     int? unreadCountForCustomer,
  53:   }) = _ProjectCustomerPatch;
  54: 
  55:   const ProjectCustomerPatch._();
  56: 
  57:   /// Converts to a Firestore-ready map with only the non-null fields set.
  58:   Map<String, Object?> toFirestoreMap() {
  59:     final out = <String, Object?>{};
  60:     if (occasion != null) out['occasion'] = occasion;
  61:     if (unreadCountForCustomer != null) {
  62:       out['unreadCountForCustomer'] = unreadCountForCustomer;
  63:     }
  64:     return out;
  65:   }
  66: }
  67: 
  68: /// The one cross-partition customer mutation: cancelling a draft Project.
  69: /// Gated by a security rule that checks `resource.data.state == 'draft'`
  70: /// (PRD I6.12 edge case #1). If the Project has advanced past draft, this
  71: /// patch is rejected at the rule layer.
  72: @freezed
  73: class ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {
  74:   const factory ProjectCustomerCancelPatch({
  75:     @Default(ProjectState.cancelled) ProjectState state,
  76:   }) = _ProjectCustomerCancelPatch;
  77: 
  78:   const ProjectCustomerCancelPatch._();
  79: 
  80:   Map<String, Object?> toFirestoreMap() => <String, Object?>{
  81:         'state': 'cancelled',
  82:       };
  83: }
  84: 
  85: /// The second cross-partition customer mutation: committing a draft Project.
  86: ///
  87: /// This is the PRD C3.4 "promote-to-operator-patch" â€” the customer_app writes
  88: /// operator-partition fields (`state`, `totalAmount`, `committedAt`,
  89: /// `customerPhone`, `customerDisplayName`) for this ONE gated transition.
  90: ///
  91: /// Security rule gate: `state in ['draft', 'negotiating'] &&
  92: /// request.auth.uid == resource.data.customerUid`.
  93: ///
  94: /// **Phase 3 (2026-04-30):** the customer commit no longer pre-sets
  95: /// `amountReceivedByShop`. That field stays at 0 from creation through
  96: /// commit; it only becomes nonzero when the operator confirms cash/UPI/
  97: /// transfer received via `applyOperatorMarkPaidPatch`. Pre-setting it here
  98: /// would disarm the Triple Zero invariant on every later checkpoint.
  99: @freezed
 100: class ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {
 101:   const factory ProjectCustomerCommitPatch({
 102:     /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
 103:     String? customerPhone,
 104: 
 105:     /// Display name captured during the OTP flow (null if unavailable).
 106:     String? customerDisplayName,
 107:   }) = _ProjectCustomerCommitPatch;
 108: 
 109:   const ProjectCustomerCommitPatch._();
 110: 
 111:   /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
 112:   /// supplies `totalAmount` computed from line items â€” this patch does not
 113:   /// carry it because the repo transaction reads the authoritative line items
 114:   /// from the server snapshot, not from client state.
 115:   Map<String, Object?> toFirestoreMap({
 116:     required int totalAmount,
 117:   }) {
 118:     return <String, Object?>{
 119:       'state': 'committed',
 120:       // Phase 3: totalAmount is set at commit; amountReceivedByShop stays at
 121:       // 0 until the operator confirms cash/UPI/transfer received. Setting it
 122:       // here would disarm the Triple Zero invariant downstream.
 123:       'totalAmount': totalAmount,
 124:       if (customerPhone != null) 'customerPhone': customerPhone,
 125:       if (customerDisplayName != null)
 126:         'customerDisplayName': customerDisplayName,
 127:     };
 128:   }
 129: }
 130: 
 131: /// The third cross-partition customer mutation: recording a UPI payment claim.
 132: ///
 133: /// **Phase 3 (2026-04-30):** customer self-attestation cannot move a project to
 134: /// `paid` without an operator confirmation or a verified PSP webhook (future).
 135: /// The claim parks the project in `awaiting_verification`; the operator then
 136: /// verifies and runs `applyOperatorMarkPaidPatch` to advance to `paid`.
 137: ///
 138: /// Security rule gate (D.2 branch (3)): source state == 'committed', target
 139: /// state == 'awaiting_verification', paymentMethod âˆˆ {upi, bank_transfer},
 140: /// affectedKeys âŠ† {state, paymentMethod, customerVpa, updatedAt}.
 141: @freezed
 142: class ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {
 143:   const factory ProjectCustomerPaymentPatch({
 144:     /// UPI VPA the customer used (captured from the UPI intent return).
 145:     String? customerVpa,
 146:   }) = _ProjectCustomerPaymentPatch;
 147: 
 148:   const ProjectCustomerPaymentPatch._();
 149: 
 150:   Map<String, Object?> toFirestoreMap() {
 151:     // Phase 3: customer self-attestation parks at awaiting_verification.
 152:     // Operator's typed mark-paid is the only path to `paid`.
 153:     return <String, Object?>{
 154:       'state': 'awaiting_verification',
 155:       'paymentMethod': 'upi',
 156:       if (customerVpa != null) 'customerVpa': customerVpa,
 157:     };
 158:   }
 159: }
 160: 
 161: /// Customer self-tags COD on a committed project.
 162: ///
 163: /// **Phase 3 (2026-04-30):** COD is a payment-method tag only â€” state stays
 164: /// `committed`. The project sits in the operator's queue with a "à¤¨à¤•à¤¦ â€”
 165: /// à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤ªà¤°" badge; the operator marks paid (and increments
 166: /// amountReceivedByShop) when cash is collected at handoff via
 167: /// `applyOperatorMarkPaidPatch`.
 168: ///
 169: /// Security rule gate (D.1 same-state COD branch): source state == 'committed',
 170: /// target state == 'committed', paymentMethod == 'cod', affectedKeys âŠ†
 171: /// {paymentMethod, updatedAt}.
 172: @freezed
 173: class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {
 174:   const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;
 175: 
 176:   const ProjectCustomerCodPatch._();
 177: 
 178:   Map<String, Object?> toFirestoreMap() {
 179:     // Phase 3: paymentMethod-only; no state change.
 180:     return <String, Object?>{
 181:       'paymentMethod': 'cod',
 182:     };
 183:   }
 184: }
 185: 
 186: /// The fifth cross-partition customer mutation: self-reporting bank transfer.
 187: ///
 188: /// PRD C3.7 â€” committed â†’ awaiting_verification transition. The shopkeeper
 189: /// must manually verify the transfer and move to `paid`.
 190: /// Security rule gate: `state == 'committed' &&
 191: /// request.auth.uid == resource.data.customerUid`.
 192: @freezed
 193: class ProjectCustomerBankTransferPatch with _$ProjectCustomerBankTransferPatch {
 194:   const factory ProjectCustomerBankTransferPatch() =
 195:       _ProjectCustomerBankTransferPatch;
 196: 
 197:   const ProjectCustomerBankTransferPatch._();
 198: 
 199:   Map<String, Object?> toFirestoreMap() {
 200:     return <String, Object?>{
 201:       'state': 'awaiting_verification',
 202:       'paymentMethod': 'bank_transfer',
 203:     };
 204:   }
 205: }
 206: 
 207: // -----------------------------------------------------------------------------
 208: // Operator-owned patches
 209: // -----------------------------------------------------------------------------
 210: 
 211: /// Fields the shopkeeper_app is allowed to mutate on a Project document.
 212: ///
 213: /// Partition per SAD Â§9 v1.0.4. Includes the Triple Zero invariant field
 214: /// `amountReceivedByShop` which customer code paths MUST NOT write.
 215: @freezed
 216: class ProjectOperatorPatch with _$ProjectOperatorPatch {
 217:   const factory ProjectOperatorPatch({
 218:     ProjectState? state,
 219:     int? totalAmount,
 220: 
 221:     /// Triple Zero invariant â€” at `paid` state, must equal `totalAmount`.
 222:     /// CI cross-tenant integrity test verifies this invariant every PR.
 223:     int? amountReceivedByShop,
 224:     List<LineItem>? lineItems,
 225:     DateTime? committedAt,
 226:     DateTime? paidAt,
 227:     DateTime? deliveredAt,
 228:     DateTime? closedAt,
 229:     String? customerDisplayName,
 230:     String? customerPhone,
 231:     String? customerVpa,
 232:     String? decisionCircleId,
 233:     String? paymentMethod,
 234:     String? udhaarLedgerId,
 235:     int? unreadCountForShopkeeper,
 236:   }) = _ProjectOperatorPatch;
 237: 
 238:   const ProjectOperatorPatch._();
 239: 
 240:   Map<String, Object?> toFirestoreMap() {
 241:     final out = <String, Object?>{};
 242:     if (state != null) out['state'] = state!.name;
 243:     if (totalAmount != null) out['totalAmount'] = totalAmount;
 244:     if (amountReceivedByShop != null) {
 245:       out['amountReceivedByShop'] = amountReceivedByShop;
 246:     }
 247:     if (lineItems != null) {
 248:       out['lineItems'] = lineItems!.map((e) => e.toJson()).toList();
 249:     }
 250:     if (committedAt != null) out['committedAt'] = committedAt;
 251:     if (paidAt != null) out['paidAt'] = paidAt;
 252:     if (deliveredAt != null) out['deliveredAt'] = deliveredAt;
 253:     if (closedAt != null) out['closedAt'] = closedAt;
 254:     if (customerDisplayName != null) {
 255:       out['customerDisplayName'] = customerDisplayName;
 256:     }
 257:     if (customerPhone != null) out['customerPhone'] = customerPhone;
 258:     if (customerVpa != null) out['customerVpa'] = customerVpa;
 259:     if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;
 260:     if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
 261:     if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
 262:     if (unreadCountForShopkeeper != null) {
 263:       out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
 264:     }
 265:     return out;
 266:   }
 267: }
 268: 
 269: /// Operator's typed payment confirmation. Per Phase 3 (2026-04-30), this is
 270: /// the ONLY repo path that can move a project to `paid`. The repo transaction:
 271: ///   1. Asserts state âˆˆ {committed, awaiting_verification}
 272: ///   2. Asserts paymentMethod âˆˆ {cash, upi, cod, bank_transfer}
 273: ///   3. Reads totalAmount from server snapshot
 274: ///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
 275: ///      paymentMethod=arg in one atomic write.
 276: ///
 277: /// Triple Zero invariant becomes non-trivial: the field flips from 0 to
 278: /// totalAmount only at this moment, and only by an authenticated operator.
 279: @freezed
 280: class ProjectOperatorMarkPaidPatch with _$ProjectOperatorMarkPaidPatch {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages/lib_core/lib/src/models/message.dart | ForEach-Object { $i++; if($i -le 200){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
   1: // =============================================================================
   2: // Message â€” Freezed model for chat messages in the Sunil-bhaiya Ka Kamra
   3: // thread at:
   4: //   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
   5: //
   6: // Schema per SAD v1.0.4 Â§5 Message entity. Messages are immutable once sent
   7: // (no update, no delete per SAD Â§6 security rule) â€” they are the historical
   8: // record of the shopkeeperâ†”customer conversation attached to a Project.
   9: // =============================================================================
  10: 
  11: import 'package:freezed_annotation/freezed_annotation.dart';
  12: 
  13: part 'message.freezed.dart';
  14: part 'message.g.dart';
  15: 
  16: /// What kind of content this message carries.
  17: enum MessageType {
  18:   /// Plain text written by a customer or operator. `textBody` is set.
  19:   @JsonValue('text')
  20:   text,
  21: 
  22:   /// Voice note reference. `voiceNoteId` is set; audio lives in Firebase
  23:   /// Storage at the path `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`.
  24:   /// Played inline in the chat UI via the bundled VoiceNotePlayer widget.
  25:   @JsonValue('voice_note')
  26:   voiceNote,
  27: 
  28:   /// Image attached to the conversation (photos of delivered almirahs,
  29:   /// customer reference photos, etc.). `imageUrl` is set.
  30:   @JsonValue('image')
  31:   image,
  32: 
  33:   /// System-generated message (e.g., "Project state changed to committed",
  34:   /// "udhaar opened", "delivery scheduled"). `textBody` is the rendered
  35:   /// Devanagari sentence.
  36:   @JsonValue('system')
  37:   system,
  38: 
  39:   /// C3.3: Price proposal from shopkeeper for a specific line item.
  40:   /// `proposedPrice` and `lineItemId` are set. Customer-side renders
  41:   /// an "Accept" button. Multiple proposals for the same lineItem are
  42:   /// allowed; only the most recently accepted one applies.
  43:   @JsonValue('price_proposal')
  44:   priceProposal,
  45: }
  46: 
  47: /// Who sent the message. Mapped to PRD S4.1 / SAD Â§5 operator roles â€” these
  48: /// are not generic "user / admin" values; they are the specific roles in a
  49: /// multi-generational almirah shop family per Brief Â§5.
  50: enum MessageAuthorRole {
  51:   /// The customer side of the conversation (anonymous or phone-verified).
  52:   /// Maps to PRD `anonymous` + `phoneVerified` auth tiers.
  53:   @JsonValue('customer')
  54:   customer,
  55: 
  56:   /// Sunil-bhaiya himself â€” the primary shopkeeper, owner of all customer
  57:   /// relationships. Google Sign-In with role=shopkeeper.
  58:   @JsonValue('bhaiya')
  59:   bhaiya,
  60: 
  61:   /// The shopkeeper's son or nephew (Aditya in the playbook) â€” digital
  62:   /// native, handles inventory entry, photo capture, day-to-day chat
  63:   /// replies. Google Sign-In with role=son.
  64:   @JsonValue('beta')
  65:   beta,
  66: 
  67:   /// The shop's munshi â€” optional role, handles payments and udhaar ledger
  68:   /// reconciliation. Google Sign-In with role=munshi.
  69:   @JsonValue('munshi')
  70:   munshi,
  71: 
  72:   /// Cloud Function-authored system message (state changes, reminders).
  73:   @JsonValue('system')
  74:   system,
  75: }
  76: 
  77: /// Chat message in a Sunil-bhaiya Ka Kamra thread.
  78: ///
  79: /// Immutable after create per SAD Â§6 rules. The `readByUids` array is the
  80: /// ONE field that can be updated after write, and only by the system (not
  81: /// directly by client code) via a dedicated ChatThreadSystemPatch flow â€”
  82: /// Sprint 4 P2.7 will ship the read-tracking mechanism.
  83: ///
  84: /// Field notes:
  85: /// - `textBody` is set for `text` and `system` messages, null otherwise
  86: /// - `voiceNoteId` is set for `voiceNote` messages only
  87: /// - `voiceNoteDurationSeconds` is set alongside `voiceNoteId` for UI rendering
  88: ///   (waveform player needs the duration up front to avoid a second fetch)
  89: /// - `imageUrl` is set for `image` messages only (catalog images are
  90: ///   referenced by publicId, not URL â€” this is for one-off customer
  91: ///   reference photos that do not go through Cloudinary)
  92: @freezed
  93: class Message with _$Message {
  94:   /// Create a message document.
  95:   const factory Message({
  96:     required String messageId,
  97:     required String shopId,
  98:     required String threadId,
  99:     required String projectId,
 100:     required String authorUid,
 101:     required MessageAuthorRole authorRole,
 102:     required MessageType type,
 103:     required DateTime sentAt,
 104: 
 105:     /// Present for `text` and `system` message types.
 106:     String? textBody,
 107: 
 108:     /// Present for `voiceNote` message type. References
 109:     /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
 110:     String? voiceNoteId,
 111: 
 112:     /// Duration of the voice note in seconds (5â€“60 per PRD B1.6 AC #2).
 113:     /// Stored so the chat UI can render the waveform without fetching the
 114:     /// audio first.
 115:     int? voiceNoteDurationSeconds,
 116: 
 117:     /// Present for `image` message type. One-off image URL (customer
 118:     /// reference photos, delivery confirmation shots). Catalog images use
 119:     /// `MediaStore.getCatalogUrl(publicId)` instead.
 120:     String? imageUrl,
 121: 
 122:     // ---- C3.3 price proposal fields ----
 123: 
 124:     /// Proposed price in INR for a specific line item (price_proposal type).
 125:     /// Set by shopkeeper when sending a counter-offer.
 126:     int? proposedPrice,
 127: 
 128:     /// Target line item ID for a price proposal. References
 129:     /// `Project.lineItems[].lineItemId`.
 130:     String? lineItemId,
 131: 
 132:     /// UIDs that have marked this message as read. Updated via a system
 133:     /// patch, not by client code directly. Sprint 4 P2.7 wires this up.
 134:     @Default(<String>[]) List<String> readByUids,
 135:   }) = _Message;
 136: 
 137:   /// JSON round-trip for Firestore serialization.
 138:   factory Message.fromJson(Map<String, dynamic> json) =>
 139:       _$MessageFromJson(json);
 140: 
 141:   const Message._();
 142: 
 143:   /// True iff this message has a renderable text body (text or system type).
 144:   bool get hasText => type == MessageType.text || type == MessageType.system;
 145: 
 146:   /// True iff this message has an inline voice note for playback.
 147:   bool get hasVoiceNote => type == MessageType.voiceNote && voiceNoteId != null;
 148: 
 149:   /// True iff this is a price proposal with valid fields (C3.3).
 150:   bool get isPriceProposal =>
 151:       type == MessageType.priceProposal &&
 152:       proposedPrice != null &&
 153:       lineItemId != null;
 154: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"Project(Customer|Operator)Patch\\(["'^)]*unread|unreadCountFor(Customer|Shopkeeper)" -n apps packages/lib_core/lib/src | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
packages/lib_core/lib/src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
packages/lib_core/lib/src\models\chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages/lib_core/lib/src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
packages/lib_core/lib/src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
packages/lib_core/lib/src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib/src\models\chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib/src\models\chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
packages/lib_core/lib/src\models\project.dart:53:///                   `unreadCountForShopkeeper`
packages/lib_core/lib/src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib/src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
packages/lib_core/lib/src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
packages/lib_core/lib/src\models\project_patch.dart:52:    int? unreadCountForCustomer,
packages/lib_core/lib/src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
packages/lib_core/lib/src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib/src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
packages/lib_core/lib/src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps\customer_app\lib\features\project\draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '(Resolve-Path functions/src/update_message_preview.ts).Path; (Resolve-Path firestore.rules).Path' in C:\Alok\Business Projects\Almira-Project
 succeeded in 392ms:
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts
C:\Alok\Business Projects\Almira-Project\firestore.rules

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content tools/src/cross_tenant_integrity.test.ts | ForEach-Object { $i++; if($i -le 220){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
   1: // =============================================================================
   2: // cross_tenant_integrity.test.ts
   3: //
   4: // THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
   5: //
   6: // Runs the actual `firestore.rules` file against the Firebase emulator and
   7: // asserts that:
   8: //   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
   9: //   2. A shop_1 operator CANNOT write to any shop_0 collection
  10: //   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
  11: //   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
  12: //      (interest, dueDate, overdueFee, etc. â€” ADR-010)
  13: //   5. Anonymous users are scoped correctly
  14: //
  15: // NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
  16: //   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
  17: //   FakeFirebaseFirestore does NOT actually enforce security rules â€” it
  18: //   simulates the data layer only. This TS test is therefore the actual rules
  19: //   enforcement test (uses @firebase/rules-unit-testing against a live
  20: //   emulator). The Dart-side counterpart instead validates SHAPE invariants
  21: //   (every model has a shopId field) â€” complementary, not duplicate.
  22: //
  23: // Run: cd tools && npm run test:rules
  24: // CI:  .github/workflows/ci-cross-tenant-test.yml
  25: // =============================================================================
  26: 
  27: import {
  28:   assertFails,
  29:   assertSucceeds,
  30:   initializeTestEnvironment,
  31:   RulesTestEnvironment,
  32: } from '@firebase/rules-unit-testing';
  33: import { readFileSync } from 'fs';
  34: import { resolve } from 'path';
  35: 
  36: const PROJECT_ID = 'yugma-dukaan-rules-test';
  37: const RULES_PATH = resolve(__dirname, '../../firestore.rules');
  38: 
  39: let testEnv: RulesTestEnvironment;
  40: 
  41: beforeAll(async () => {
  42:   testEnv = await initializeTestEnvironment({
  43:     projectId: PROJECT_ID,
  44:     firestore: {
  45:       rules: readFileSync(RULES_PATH, 'utf8'),
  46:       host: '127.0.0.1',
  47:       port: 8080,
  48:     },
  49:   });
  50: });
  51: 
  52: afterAll(async () => {
  53:   await testEnv.cleanup();
  54: });
  55: 
  56: beforeEach(async () => {
  57:   await testEnv.clearFirestore();
  58: 
  59:   // Seed shop_0 and shop_1 with one document of every entity type via the
  60:   // privileged "withSecurityRulesDisabled" context.
  61:   await testEnv.withSecurityRulesDisabled(async (ctx) => {
  62:     const db = ctx.firestore();
  63: 
  64:     for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
  65:       // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
  66:       await db.collection('shops').doc(shopId).set({
  67:         shopId,
  68:         brandName: `Synthetic Shop ${shopId}`,
  69:         ownerUid: `op-${shopId}-owner`,
  70:         shopLifecycle: 'active',
  71:         shopLifecycleChangedAt: new Date(),
  72:       });
  73: 
  74:       await db
  75:         .collection('shops')
  76:         .doc(shopId)
  77:         .collection('theme')
  78:         .doc('current')
  79:         .set({ shopId, primaryColor: '#000', version: 1 });
  80: 
  81:       await db
  82:         .collection('shops')
  83:         .doc(shopId)
  84:         .collection('udhaarLedger')
  85:         .doc('udh-1')
  86:         .set({
  87:           shopId,
  88:           customerId: 'cust-1',
  89:           recordedAmount: 10000,
  90:           runningBalance: 10000,
  91:           // SAD v1.0.4 RBI guardrail fields
  92:           reminderOptInByBhaiya: false,
  93:           reminderCountLifetime: 0,
  94:           reminderCadenceDays: 14,
  95:         });
  96: 
  97:       // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout).
  98:       await db
  99:         .collection('shops')
 100:         .doc(shopId)
 101:         .collection('feedback')
 102:         .doc('fb-seed-nps')
 103:         .set({
 104:           feedbackId: 'fb-seed-nps',
 105:           shopId,
 106:           type: 'customer_nps',
 107:           authorUid: `cust-${shopId}-uid`,
 108:           authorRole: 'customer',
 109:           score: 9,
 110:           createdAt: new Date(),
 111:         });
 112: 
 113:       await db.collection('operators').doc(`op-${shopId}-owner`).set({
 114:         uid: `op-${shopId}-owner`,
 115:         shopId,
 116:         // Canonical role per Dart enum (bhaiya/beta/munshi). The
 117:         // firestore.rules `isShopOperator` helper expects these names â€”
 118:         // earlier 'shopkeeper' value was stale (drift Â§15.2.C resolved
 119:         // on the rule side; the test seed lagged).
 120:         role: 'bhaiya',
 121:       });
 122: 
 123:       // WS5.1 seed â€” chatThread for cross-tenant isolation tests.
 124:       await db
 125:         .collection('shops')
 126:         .doc(shopId)
 127:         .collection('chatThreads')
 128:         .doc('thread-p1')
 129:         .set({
 130:           shopId,
 131:           threadId: 'thread-p1',
 132:           customerUid: `cust-${shopId}-uid`,
 133:           participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
 134:           unreadCountForCustomer: 0,
 135:           // Phase 7a r3 (Codex r3 #2): canonical field is
 136:           // unreadCountForShopkeeper per chat_thread.dart:25.
 137:           unreadCountForShopkeeper: 1,
 138:           lastMessagePreview: 'à¤¨à¤®à¤¸à¥à¤¤à¥‡',
 139:           createdAt: new Date(),
 140:         });
 141: 
 142:       // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
 143:       await db
 144:         .collection('shops')
 145:         .doc(shopId)
 146:         .collection('decision_circles')
 147:         .doc('dc-p1')
 148:         .set({
 149:           shopId,
 150:           dcId: 'dc-p1',
 151:           creatorUid: `cust-${shopId}-uid`,
 152:           personas: [],
 153:           createdAt: new Date(),
 154:         });
 155: 
 156:       // WS5.5 seeds â€” additional subcollections for expanded cross-tenant coverage.
 157: 
 158:       await db
 159:         .collection('shops')
 160:         .doc(shopId)
 161:         .collection('projects')
 162:         .doc('proj-seed')
 163:         .set({
 164:           shopId,
 165:           projectId: 'proj-seed',
 166:           customerId: `cust-${shopId}-uid`,
 167:           customerUid: `cust-${shopId}-uid`,
 168:           state: 'draft',
 169:           totalAmount: 25000,
 170:           amountReceivedByShop: 0,
 171:           lineItems: [],
 172:           createdAt: new Date(),
 173:         });
 174: 
 175:       await db
 176:         .collection('shops')
 177:         .doc(shopId)
 178:         .collection('customers')
 179:         .doc(`cust-${shopId}-uid`)
 180:         .set({
 181:           shopId,
 182:           customerId: `cust-${shopId}-uid`,
 183:           isPhoneVerified: false,
 184:           previousProjectIds: [],
 185:           createdAt: new Date(),
 186:         });
 187: 
 188:       await db
 189:         .collection('shops')
 190:         .doc(shopId)
 191:         .collection('customer_memory')
 192:         .doc(`cust-${shopId}-uid`)
 193:         .set({
 194:           shopId,
 195:           uid: `cust-${shopId}-uid`,
 196:           notes: 'Test note',
 197:           updatedAt: new Date(),
 198:         });
 199: 
 200:       await db
 201:         .collection('shops')
 202:         .doc(shopId)
 203:         .collection('inventory')
 204:         .doc('sku-seed')
 205:         .set({
 206:           shopId,
 207:           skuId: 'sku-seed',
 208:           nameHindi: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
 209:           isActive: true,
 210:           createdAt: new Date(),
 211:         });
 212: 
 213:       await db
 214:         .collection('shops')
 215:         .doc(shopId)
 216:         .collection('voiceNotes')
 217:         .doc('vn-seed')
 218:         .set({
 219:           shopId,
 220:           voiceNoteId: 'vn-seed',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "function ctxAs|const ctxAs|ctxAsCustomer|ctxAsShopOperator" -n tools/src/cross_tenant_integrity.test.ts | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
307:function ctxAsShopOperator(shopId: string) {
316:function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
380:        const db = ctxAsShopOperator('shop_1').firestore();
395:        const db = ctxAsShopOperator('shop_1').firestore();
408:        const db = ctxAsShopOperator('shop_1').firestore();
418:      const db = ctxAsShopOperator('shop_1').firestore();
434:      const db = ctxAsShopOperator('shop_1').firestore();
450:      const db = ctxAsShopOperator('shop_1').firestore();
455:      const db = ctxAsShopOperator('shop_1').firestore();
484:        const db = ctxAsShopOperator('shop_1').firestore();
502:      const db = ctxAsShopOperator('shop_1').firestore();
524:      const db = ctxAsShopOperator('shop_1').firestore();
543:        const db = ctxAsShopOperator('shop_1').firestore();
562:      const db = ctxAsShopOperator('shop_1').firestore();
579:      const db = ctxAsShopOperator('shop_1').firestore();
593:      const db = ctxAsShopOperator('shop_1').firestore();
623:        const db = ctxAsShopOperator('shop_1').firestore();
662:        const db = ctxAsShopOperator('shop_1').firestore();
688:        const db = ctxAsCustomer('shop_1').firestore();
707:        const db = ctxAsCustomer('shop_1').firestore();
758:      const db = ctxAsShopOperator('shop_1').firestore();
771:      const db = ctxAsShopOperator('shop_1').firestore();
789:      const db = ctxAsShopOperator('shop_1').firestore();
811:      const db = ctxAsShopOperator('shop_1').firestore();
825:      const db = ctxAsShopOperator('shop_1').firestore();
832:      const db = ctxAsShopOperator('shop_1').firestore();
840:      const db = ctxAsCustomer('shop_1', uid).firestore();
861:      const db = ctxAsCustomer('shop_1', uid).firestore();
882:      const db = ctxAsCustomer('shop_1', uid).firestore();
902:      const db = ctxAsShopOperator('shop_1').firestore();
914:      const db = ctxAsShopOperator('shop_1').firestore();
934:      const db = ctxAsShopOperator('shop_1').firestore();
941:      const db = ctxAsShopOperator('shop_1').firestore();
976:      const db = ctxAsShopOperator('shop_1').firestore();
987:      const db = ctxAsShopOperator('shop_1').firestore();
1008:      const db = ctxAsShopOperator('shop_1').firestore();
1105:        const db = ctxAsShopOperator('shop_2').firestore();
1115:        const db = ctxAsShopOperator('shop_2').firestore();
1123:      const db = ctxAsShopOperator('shop_2').firestore();
1138:      const db = ctxAsShopOperator('shop_1').firestore();
1153:      const db = ctxAsShopOperator('shop_0').firestore();
1165:      const db = ctxAsShopOperator('shop_0').firestore();
1459:      const db = ctxAsShopOperator('shop_1').firestore();
1471:      const db = ctxAsCustomer('shop_1').firestore();
1484:      const db = ctxAsCustomer('shop_1').firestore();
1496:      const db = ctxAsShopOperator('shop_0').firestore();
1508:      const db = ctxAsShopOperator('shop_0').firestore();
1523:      const db = ctxAsShopOperator('shop_1').firestore();
1540:      const db = ctxAsShopOperator('shop_1').firestore();
1559:      const db = ctxAsCustomer('shop_1', uid).firestore();
1580:      const db = ctxAsShopOperator('shop_1').firestore();
1597:      const db = ctxAsCustomer('shop_1', uid).firestore();
1611:      const db = ctxAsShopOperator('shop_1').firestore();
1653:      const db = ctxAsCustomer('shop_1', uid).firestore();
1673:      const db = ctxAsCustomer('shop_0', uid).firestore();
1686:      const db = ctxAsCustomer('shop_0', uid).firestore();
1701:      const db = ctxAsCustomer('shop_1', uid).firestore();
1717:      const db = ctxAsCustomer('shop_1').firestore();
1752:      const db = ctxAsCustomer('shop_1', uid).firestore();
1937:      const db = ctxAsShopOperator('shop_0').firestore();
1949:      const db = ctxAsShopOperator('shop_0').firestore();
1962:      const db = ctxAsCustomer('shop_1', uid).firestore();
2121:      const db = ctxAsShopOperator('shop_1').firestore();
2157:      const db = ctxAsCustomer('shop_1', uid).firestore();
2171:      const db = ctxAsShopOperator('shop_1').firestore();
2195:      const db = ctxAsCustomer('shop_0', uid).firestore();
2208:      const db = ctxAsCustomer('shop_0', uid).firestore();
2221:      const db = ctxAsCustomer('shop_1', uid).firestore();
2233:      const db = ctxAsShopOperator('shop_1').firestore();
2283:      const db = ctxAsCustomer(shopId, uid).firestore();
2302:      const db = ctxAsCustomer(shopId, uid).firestore();
2321:      const db = ctxAsCustomer(shopId, uid).firestore();
2340:      const db = ctxAsCustomer(shopId, uid).firestore();
2363:      const db = ctxAsShopOperator('shop_0').firestore();
2375:      const db = ctxAsShopOperator('shop_0').firestore();
2390:      const db = ctxAsShopOperator('shop_0').firestore();
2402:      const db = ctxAsShopOperator('shop_0').firestore();
2433:      const db = ctxAsShopOperator('shop_1').firestore();
2465:      const db = ctxAsShopOperator('shop_1').firestore();
2530:      const db = ctxAsCustomer(shopId, uid).firestore();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content tools/src/cross_tenant_integrity.test.ts | ForEach-Object { $i++; if($i -ge 295 -and $i -le 325){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 575ms:
 295:     // isYugmaAdmin() â€” shop operators and customers must never reach this.
 296:     await db.collection('system').doc('audit_results').set({
 297:       createdAt: new Date(),
 298:       summary: { flagged: 0, checked: 0 },
 299:     });
 300:   });
 301: });
 302: 
 303: // -----------------------------------------------------------------------------
 304: // Helpers
 305: // -----------------------------------------------------------------------------
 306: 
 307: function ctxAsShopOperator(shopId: string) {
 308:   return testEnv.authenticatedContext(`op-${shopId}-owner`, {
 309:     shopId,
 310:     // Canonical role per Dart enum + rule helper (drift Â§15.2.C).
 311:     role: 'bhaiya',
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

- [P2] Validate message fields before building previews — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
  Because message documents are client-created and the create rule only checks authorUid/membership, a caller can create a `text` message with a non-string `textBody` such as a map with `length > 80`. This cast is not a runtime check, so `text.substring` can throw or a non-string can be written to `lastMessagePreview` by the Admin SDK; guard with `typeof textBody === 'string'` and similarly validate numeric proposal prices before deriving the preview.

- [P2] Reset shopkeeper unread counts when opening chat — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
  When a customer-authored message is processed, this increment starts growing `chatThreads/{id}.unreadCountForShopkeeper`, but the current shopkeeper chat open path only fetches/listens to messages and never calls `ChatThreadRepo.applyOperatorPatch(...unreadCountForShopkeeper: 0)`. Since the new rules merely allow that write, the operator-side unread count will grow forever after the first customer message, including duplicate CF deliveries; add the reset in the shopkeeper open flow or avoid incrementing until one exists.
2026-05-02T02:46:13.149667Z ERROR codex_core::session: failed to record rollout items: thread 019de68e-4996-7ab2-b9b6-33231f0b5871 not found
2026-05-02T02:46:13.219853Z ERROR codex_core::session: failed to record rollout items: thread 019de68e-48ea-70a0-9469-fd1e52274246 not found
The new trigger can be driven by malformed client-created message data and introduces an operator unread counter that the existing app never clears. These issues can leave previews/counters incorrect even though the TypeScript build and unit tests pass.

Full review comments:

- [P2] Validate message fields before building previews — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
  Because message documents are client-created and the create rule only checks authorUid/membership, a caller can create a `text` message with a non-string `textBody` such as a map with `length > 80`. This cast is not a runtime check, so `text.substring` can throw or a non-string can be written to `lastMessagePreview` by the Admin SDK; guard with `typeof textBody === 'string'` and similarly validate numeric proposal prices before deriving the preview.

- [P2] Reset shopkeeper unread counts when opening chat — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
  When a customer-authored message is processed, this increment starts growing `chatThreads/{id}.unreadCountForShopkeeper`, but the current shopkeeper chat open path only fetches/listens to messages and never calls `ChatThreadRepo.applyOperatorPatch(...unreadCountForShopkeeper: 0)`. Since the new rules merely allow that write, the operator-side unread count will grow forever after the first customer message, including duplicate CF deliveries; add the reset in the shopkeeper open flow or avoid incrementing until one exists.
