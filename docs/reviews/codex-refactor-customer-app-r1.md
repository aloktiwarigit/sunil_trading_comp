OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019df49f-d0c0-7e71-bf1a-c54ccf8faa52
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff e1f53c7a0ea8c55766abc521fc6ab72bfcf69de2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1312ms:
diff --git a/apps/customer_app/lib/features/chat/chat_controller.dart b/apps/customer_app/lib/features/chat/chat_controller.dart
index 6039f7f..77127c1 100644
--- a/apps/customer_app/lib/features/chat/chat_controller.dart
+++ b/apps/customer_app/lib/features/chat/chat_controller.dart
@@ -272,79 +272,54 @@ class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
       final targetLineItemId = proposalMsg.lineItemId!;
 
       final shopId = ref.read(shopIdProviderProvider).shopId;
-      final firestore = FirebaseFirestore.instance;
       final authProvider = ref.read(authProviderInstanceProvider);
       final user = authProvider.currentUser;
       if (user == null) return;
 
-      final projectRef = firestore
-          .collection('shops')
-          .doc(shopId)
-          .collection('projects')
-          .doc(_projectId);
+      // Resolve skuName from local draft state for the confirmation message
+      // (best-effort — may be null if the item was removed concurrently).
+      final draftState = ref.read(draftControllerProvider).valueOrNull;
+      final skuName = draftState?.project?.lineItems
+          .where((i) => i.lineItemId == targetLineItemId)
+          .firstOrNull
+          ?.skuName;
+
+      final repo = ProjectRepo(
+        firestore: FirebaseFirestore.instance,
+        shopIdProvider: ShopIdProvider(shopId),
+      );
 
-      // Atomic update: read line items, set finalPrice, recompute total.
+      // Update the project via the typed repo method (transaction-backed).
       var lineItemNotFound = false;
-      await firestore.runTransaction((txn) async {
-        final snap = await txn.get(projectRef);
-        if (!snap.exists) return;
-
-        final data = snap.data()!;
-        final currentState = data['state'] as String?;
-
-        // Only allow acceptance in draft or negotiating state.
-        if (currentState != 'draft' && currentState != 'negotiating') return;
-
-        final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
-        final updatedItems = <Map<String, dynamic>>[];
-        String? skuName;
-        var totalAmount = 0;
-        var lineItemFound = false;
-
-        for (final raw in rawItems) {
-          final item = Map<String, dynamic>.from(raw as Map);
-          if (item['lineItemId'] == targetLineItemId) {
-            item['finalPrice'] = proposedPrice;
-            skuName = item['skuName'] as String?;
-            lineItemFound = true;
-          }
-          // Recompute using finalPrice if set, otherwise unitPriceInr.
-          final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
-              (item['unitPriceInr'] as num?)?.toInt() ??
-              0;
-          final qty = (item['quantity'] as num?)?.toInt() ?? 1;
-          totalAmount += effectivePrice * qty;
-          updatedItems.add(item);
-        }
-
-        // CR #9: abort if the target line item was not found (e.g., removed).
-        if (!lineItemFound) {
+      try {
+        await repo.applyCustomerPriceAcceptancePatch(
+          _projectId,
+          targetLineItemId,
+          proposedPrice,
+        );
+      } on ProjectRepoException catch (e) {
+        if (e.code == 'line-item-not-found') {
           _log.warning(
             'acceptPriceProposal: lineItemId=$targetLineItemId not found '
             'in project=$_projectId — aborting',
           );
           lineItemNotFound = true;
-          return;
+        } else {
+          rethrow;
         }
+      }
 
-        txn.update(projectRef, {
-          'lineItems': updatedItems,
-          'totalAmount': totalAmount,
-          'state': 'negotiating',
-          'updatedAt': FieldValue.serverTimestamp(),
-        });
-
-        // Send a system message confirming the acceptance (AC #6).
+      if (!lineItemNotFound) {
+        // Send system message confirming the acceptance (AC #6).
         // CR #6: use locale-resolved string with INR formatting.
-        final sysMsgRef = firestore
+        final sysMsgRef = FirebaseFirestore.instance
             .collection('shops')
             .doc(shopId)
             .collection('chatThreads')
             .doc(_projectId)
             .collection('messages')
             .doc();
-
-        txn.set(sysMsgRef, {
+        await sysMsgRef.set({
           'messageId': sysMsgRef.id,
           'shopId': shopId,
           'threadId': _projectId,
@@ -353,13 +328,12 @@ class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
           'authorRole': 'system',
           'type': 'system',
           'sentAt': FieldValue.serverTimestamp(),
-          // Hindi source-of-truth for system messages (persisted in Firestore,
-          // not locale-switched at render time).
+          // Hindi source-of-truth for system messages.
           'textBody':
               '₹${formatInr(proposedPrice)} पर ${skuName ?? ''} पक्का हुआ',
           'readByUids': <String>[],
         });
-      });
+      }
 
       // Surface error to UI if the line item was removed while proposal
       // was pending (race condition between shopkeeper and customer).
diff --git a/apps/customer_app/lib/features/project/draft_controller.dart b/apps/customer_app/lib/features/project/draft_controller.dart
index 436b9e1..2008476 100644
--- a/apps/customer_app/lib/features/project/draft_controller.dart
+++ b/apps/customer_app/lib/features/project/draft_controller.dart
@@ -264,46 +264,21 @@ class DraftController extends AsyncNotifier<DraftState> {
     if (user == null) return;
 
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    final firestore = FirebaseFirestore.instance;
-
-    final projectId = _generateId();
-    final now = DateTime.now();
+    final repo = ProjectRepo(
+      firestore: FirebaseFirestore.instance,
+      shopIdProvider: ShopIdProvider(shopId),
+    );
 
-    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.
-    final totalAmount = items.fold<int>(
-      0,
-      (sum, item) => sum + item.lineTotalInr,
+    final projectId = await repo.createDraft(
+      customerUid: user.uid,
+      items: items,
     );
-    final projectData = <String, dynamic>{
-      'projectId': projectId,
-      'shopId': shopId,
-      'customerId': user.uid,
-      'customerUid': user.uid,
-      'state': 'draft',
-      'totalAmount': totalAmount,
-      'amountReceivedByShop': 0,
-      'lineItemsCount': items.length,
-      'lineItems': items.map((e) => e.toJson()).toList(),
-      'unreadCountForCustomer': 0,
-      'unreadCountForShopkeeper': 0,
-      'createdAt': FieldValue.serverTimestamp(),
-      'updatedAt': FieldValue.serverTimestamp(),
-    };
-
-    await firestore
-        .collection('shops')
-        .doc(shopId)
-        .collection('projects')
-        .doc(projectId)
-        .set(projectData);
 
     // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
-    // decisionCircleEnabled is a Remote Config flag (default: true).
-    // Check via FirebaseRemoteConfig.instance.
     final dcEnabled = FirebaseRemoteConfig.instance
         .getBool(FeatureFlags.decisionCircleEnabled);
     if (dcEnabled) {
-      await firestore
+      await FirebaseFirestore.instance
           .collection('shops')
           .doc(shopId)
           .collection('decision_circles')
@@ -330,9 +305,8 @@ class DraftController extends AsyncNotifier<DraftState> {
       customerUid: user.uid,
       state: ProjectState.draft,
       lineItems: items,
-      createdAt: now,
+      createdAt: DateTime.now(),
     );
-
     state = AsyncData(DraftState(project: project, lineItems: items));
   }
 
@@ -341,30 +315,11 @@ class DraftController extends AsyncNotifier<DraftState> {
     List<LineItem> items,
   ) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    final firestore = FirebaseFirestore.instance;
-
-    // Line items are operator-owned per the partition table. However, in the
-    // draft state, the customer is building their list. The security rules
-    // allow customer writes to lineItems when state == 'draft'. We write
-    // directly because ProjectCustomerPatch does not include lineItems
-    // (correct partition discipline). The security rule gates this.
-    //
-    // C3.2 AC #3: recompute lineItemsCount + totalAmount on every edit.
-    final totalAmount = items.fold<int>(
-      0,
-      (sum, item) => sum + item.lineTotalInr,
+    final repo = ProjectRepo(
+      firestore: FirebaseFirestore.instance,
+      shopIdProvider: ShopIdProvider(shopId),
     );
-    await firestore
-        .collection('shops')
-        .doc(shopId)
-        .collection('projects')
-        .doc(projectId)
-        .update({
-      'lineItems': items.map((e) => e.toJson()).toList(),
-      'lineItemsCount': items.length,
-      'totalAmount': totalAmount,
-      'updatedAt': FieldValue.serverTimestamp(),
-    });
+    await repo.applyCustomerDraftLineItemPatch(projectId, items);
 
     final current = state.valueOrNull;
     if (current != null && current.project != null) {
@@ -373,17 +328,14 @@ class DraftController extends AsyncNotifier<DraftState> {
   }
 
   /// C3.2 AC #5: delete the Project document when the last line item is
-  /// removed. The security rule allows customer delete when state == 'draft'.
+  /// removed. Transaction-backed state check ensures only drafts are deleted.
   Future<void> _deleteProject(String projectId) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    final firestore = FirebaseFirestore.instance;
-
-    await firestore
-        .collection('shops')
-        .doc(shopId)
-        .collection('projects')
-        .doc(projectId)
-        .delete();
+    final repo = ProjectRepo(
+      firestore: FirebaseFirestore.instance,
+      shopIdProvider: ShopIdProvider(shopId),
+    );
+    await repo.deleteDraft(projectId);
   }
 
   /// Generate a Firestore-friendly unique ID.
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat e1f53c7a0ea8c55766abc521fc6ab72bfcf69de2; git diff --name-only e1f53c7a0ea8c55766abc521fc6ab72bfcf69de2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 759ms:
 .../lib/features/chat/chat_controller.dart         | 86 ++++++++--------------
 .../lib/features/project/draft_controller.dart     | 86 +++++-----------------
 2 files changed, 49 insertions(+), 123 deletions(-)
apps/customer_app/lib/features/chat/chat_controller.dart
apps/customer_app/lib/features/project/draft_controller.dart
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'apps/customer_app/lib/features/chat/chat_controller.dart' -TotalCount 420 | Select-Object -Skip 230 | Select-Object -First 150" in C:\Alok\Business Projects\Almira-Project
 succeeded in 747ms:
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
      final authProvider = ref.read(authProviderInstanceProvider);
      final user = authProvider.currentUser;
      if (user == null) return;

      // Resolve skuName from local draft state for the confirmation message
      // (best-effort â€” may be null if the item was removed concurrently).
      final draftState = ref.read(draftControllerProvider).valueOrNull;
      final skuName = draftState?.project?.lineItems
          .where((i) => i.lineItemId == targetLineItemId)
          .firstOrNull
          ?.skuName;

      final repo = ProjectRepo(
        firestore: FirebaseFirestore.instance,
        shopIdProvider: ShopIdProvider(shopId),
      );

      // Update the project via the typed repo method (transaction-backed).
      var lineItemNotFound = false;
      try {
        await repo.applyCustomerPriceAcceptancePatch(
          _projectId,
          targetLineItemId,
          proposedPrice,
        );
      } on ProjectRepoException catch (e) {
        if (e.code == 'line-item-not-found') {
          _log.warning(
            'acceptPriceProposal: lineItemId=$targetLineItemId not found '
            'in project=$_projectId â€” aborting',
          );
          lineItemNotFound = true;
        } else {
          rethrow;
        }
      }

      if (!lineItemNotFound) {
        // Send system message confirming the acceptance (AC #6).
        // CR #6: use locale-resolved string with INR formatting.
        final sysMsgRef = FirebaseFirestore.instance
            .collection('shops')
            .doc(shopId)
            .collection('chatThreads')
            .doc(_projectId)
            .collection('messages')
            .doc();
        await sysMsgRef.set({
          'messageId': sysMsgRef.id,
          'shopId': shopId,
          'threadId': _projectId,
          'projectId': _projectId,
          'authorUid': user.uid,
          'authorRole': 'system',
          'type': 'system',
          'sentAt': FieldValue.serverTimestamp(),
          // Hindi source-of-truth for system messages.
          'textBody':
              'â‚¹${formatInr(proposedPrice)} à¤ªà¤° ${skuName ?? ''} à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†',
          'readByUids': <String>[],
        });
      }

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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'apps/customer_app/lib/features/chat/chat_controller.dart' -TotalCount 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 721ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class ProjectRepo|applyCustomerPriceAcceptancePatch|applyCustomerDraftLineItemPatch|deleteDraft|createDraft" -n' in C:\Alok\Business Projects\Almira-Project
2026-05-04T20:13:52.740683Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.9 seconds
Output:

 exited 1 in 866ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Filter *.dart | Select-String -Pattern 'ProjectRepo' | Select-Object -First 50 | ForEach-Object {\""'$($_.Path):$($_.LineNumber):$($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 6162ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:287:      final repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:300:      } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:223:  /// Execute the Firestore commit transaction via ProjectRepo.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:236:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:242:      await projectRepo.applyCustomerCommitPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:255:        committed = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:267:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:243:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:248:    await projectRepo.applyCustomerCancelPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:267:    final repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:318:    final repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:334:    final repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:112:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:116:    final project = await projectRepo.getById(arg);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:187:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:193:      await projectRepo.applyCustomerCodPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:197:      final updated = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:203:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:228:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:234:      await projectRepo.applyCustomerBankTransferPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:238:      final updated = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:244:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:269:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:275:      await projectRepo.applyCustomerPaymentPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:281:      final paid = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:289:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:7:// (ProjectRepo on a fake Firestore) and verify the Phase 3 contract:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:25:  late ProjectRepo repo;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:30:    repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:731:                final projectRepo = ref.read(projectRepoProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await projectRepo.applyOperatorPatch(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:799:                final projectRepo = ref.read(projectRepoProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:800:                await projectRepo.applyOperatorMarkPaidPatch(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:868:                final projectRepo = ref.read(projectRepoProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:869:                await projectRepo.applyOperatorClosePatch(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:7:// (firestoreProvider, projectRepoProvider — both in lib_core) lets us
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:2:// firestoreProvider + projectRepoProvider — Phase 4 G3 dependency-injection.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:9:// `projectRepoProvider` constructs a ProjectRepo from `firestoreProvider`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:11:// `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ...)`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:34:/// Riverpod provider for a ProjectRepo wired to the active firestore +
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:40:final projectRepoProvider = Provider<ProjectRepo>((ref) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:41:  return ProjectRepo(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:111:  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart:2:// ChatThreadRepo — same partition discipline as ProjectRepo.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:2:// ProjectRepo — the ONLY way to write to the /shops/{shopId}/projects/* path.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:51:class ProjectRepoException implements Exception {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:52:  const ProjectRepoException(this.code, this.message);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:56:  String toString() => 'ProjectRepoException($code): $message';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:64:class ProjectRepo {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:65:  ProjectRepo({

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/lib/src/repositories/project_repo.dart' -TotalCount 260" in C:\Alok\Business Projects\Almira-Project
 succeeded in 709ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/lib/src/repositories/project_repo.dart' -TotalCount 620 | Select-Object -Skip 260" in C:\Alok\Business Projects\Almira-Project
 succeeded in 831ms:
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
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot revert from $currentState â€” '
              'allowed source states: ${revertableSourceStates.join(", ")}',
        );
      }
      previousState = currentState;

      final revertMap = patch.toFirestoreMap();
      revertMap['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, revertMap, SetOptions(merge: true));

      txn.set(auditRef, <String, dynamic>{
        'auditId': auditRef.id,
        'projectId': projectId,
        'shopId': _shopIdProvider.shopId,
        'revertedByUid': patch.revertedByUid,
        'reason': patch.reason,
        'previousState': currentState,
        'previousAmountReceivedByShop':
            (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
        'revertedAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info('operator revert: projectId=$projectId '
        'previousState=$previousState by=${patch.revertedByUid}');
  }

  /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
  /// `committed`; the operator advances state when cash is collected at
  /// delivery via `applyOperatorMarkPaidPatch` (committed â†’ paid).
  Future<void> applyCustomerCodPatch(
    String projectId,
    ProjectCustomerCodPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'committed') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot select COD in state $currentState â€” only committed allowed',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer COD tag applied (state stays committed): $projectId');
  }

  /// Typed customer cross-partition bank transfer â€” committed â†’ awaiting_verification
  /// per C3.7. The shopkeeper must manually verify and move to `paid`.
  Future<void> applyCustomerBankTransferPatch(
    String projectId,
    ProjectCustomerBankTransferPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'committed') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot select bank transfer in state $currentState â€” only committed',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer bank transfer patch applied: projectId=$projectId');
  }

  /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
  /// transitions `committed â†’ awaiting_verification` (NOT paid). The operator
  /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
  /// project moves to `paid`.
  ///
  /// Future PSP path: a Cloud Function with App Check + signed receipt
  /// verification will write `state: paid` via `applySystemPatch`. That path
  /// does not exist yet; until it does, every customer claim is just a claim.
  Future<void> applyCustomerPaymentPatch(
    String projectId,
    ProjectCustomerPaymentPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException(
          'not-found',
          'Project does not exist',
        );
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'committed') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot claim UPI payment in state $currentState â€” '
              'only committed can transition to awaiting_verification',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      // Note: NO paidAt write here â€” payment is not confirmed yet.
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info(
        'customer UPI claim recorded (awaiting_verification): $projectId');
  }

  /// Typed customer cross-partition commit â€” the draft/negotiating â†’ committed
  /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:
  /// the customer writes operator-partition fields for this one gated
  /// transition. Security rules enforce `state in ['draft', 'negotiating']
  /// && request.auth.uid == resource.data.customerUid`.
  ///
  /// The transaction:
  ///   1. Reads the current Project snapshot
  ///   2. Asserts state is 'draft' or 'negotiating'
  ///   3. Computes totalAmount from sum(lineItems[].quantity * unitPriceInr)
  ///   4. Sets state = 'committed' + committedAt + customerPhone/DisplayName
  ///
  /// **Phase 3 (2026-04-30):** the commit deliberately does NOT set
  /// `amountReceivedByShop`. The field stays at 0 from creation through
  /// commit; only `applyOperatorMarkPaidPatch` (run by an authenticated
  /// operator) flips it to `totalAmount`. Pre-setting here would disarm
  /// the Triple Zero invariant on every later checkpoint â€” do not
  /// reintroduce. See `docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
  /// audit finding F1.
  ///
  /// Throws [ProjectRepoException] if the precondition fails.
  Future<void> applyCustomerCommitPatch(
    String projectId,
    ProjectCustomerCommitPatch patch,
  ) async {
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
      if (currentState != 'draft' && currentState != 'negotiating') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot commit Project in state $currentState â€” '
              'only draft or negotiating can transition to committed',
        );
      }

      // Compute totalAmount from server-side line items (authoritative).
      final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
      if (rawItems.isEmpty) {
        throw const ProjectRepoException(
          'empty-cart',
          'Cannot commit a Project with no line items',
        );
      }
      var totalAmount = 0;
      for (final raw in rawItems) {
        final item = raw as Map<String, dynamic>;
        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
        totalAmount += qty * price;
      }
      if (totalAmount <= 0) {
        throw ProjectRepoException(
          'zero-amount',
          'Cannot commit a Project with totalAmount=$totalAmount',
        );
      }

      final map = patch.toFirestoreMap(totalAmount: totalAmount);
      map['committedAt'] = FieldValue.serverTimestamp();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer commit patch applied: projectId=$projectId');
  }

  // ---------------------------------------------------------------------------
  // Phase 2 new methods â€” all callsites that were previously direct writes.
  // ---------------------------------------------------------------------------

  /// Creates a new draft Project document.
  ///
  /// Called only from customer_app via DraftController._createDraftProject.
  /// Returns the generated projectId (also stored as a field in the document).
  Future<String> createDraft({
    required String customerUid,
    required List<LineItem> items,
  }) async {
    final projectId = _firestore.collection('_').doc().id;
    final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
    final data = <String, dynamic>{
      'projectId': projectId,
      'shopId': _shopIdProvider.shopId,
      'customerId': customerUid,
      'customerUid': customerUid,
      'state': 'draft',
      'totalAmount': totalAmount,
      'amountReceivedByShop': 0,
      'lineItemsCount': items.length,
      'lineItems': items.map((e) => e.toJson()).toList(),
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await _projectsCollection().doc(projectId).set(data);
    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
    return projectId;
  }

  /// Updates lineItems and totalAmount on a draft Project.
  ///
  /// Transaction-backed: verifies the document exists and state == 'draft'
  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
  /// Does NOT write lineItemsCount (not in the customer update allowlist).
  Future<void> applyCustomerDraftLineItemPatch(
    String projectId,
    List<LineItem> items,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft') {
        throw ProjectRepoException(
          'invalid-state',
          'applyCustomerDraftLineItemPatch requires draft, got $currentState',
        );
      }
      final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
      txn.update(ref, <String, dynamic>{
        'lineItems': items.map((e) => e.toJson()).toList(),
        'totalAmount': totalAmount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info(
      'applyCustomerDraftLineItemPatch: projectId=$projectId '
      'items=${items.length}',
    );
  }

  /// Deletes a draft Project (state must be 'draft').
  ///
  /// Transaction-backed: verifies the document exists and state == 'draft'
  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
  Future<void> deleteDraft(String projectId) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/lib/src/repositories/project_repo.dart' -TotalCount 820 | Select-Object -Skip 620" in C:\Alok\Business Projects\Almira-Project
 succeeded in 686ms:
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft') {
        throw ProjectRepoException(
          'invalid-state',
          'deleteDraft requires draft, got $currentState',
        );
      }
      txn.delete(ref);
    });
    _log.info('deleteDraft: projectId=$projectId');
  }

  /// Accepts a shopkeeper price proposal on one line item.
  ///
  /// Transaction: reads the project, verifies state is draft or negotiating,
  /// sets finalPrice on the target line item, recomputes totalAmount, and
  /// transitions state to 'negotiating'.
  ///
  /// Throws [ProjectRepoException] if the project is missing, state is
  /// invalid, or the target line item is not found.
  Future<void> applyCustomerPriceAcceptancePatch(
    String projectId,
    String lineItemId,
    int proposedPrice,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft' && currentState != 'negotiating') {
        throw ProjectRepoException(
          'invalid-state',
          'Price acceptance requires draft or negotiating, got $currentState',
        );
      }
      final rawItems =
          snap.data()!['lineItems'] as List<dynamic>? ?? <dynamic>[];
      final updated = <Map<String, dynamic>>[];
      var found = false;
      var total = 0;
      for (final raw in rawItems) {
        final item = Map<String, dynamic>.from(raw as Map);
        if (item['lineItemId'] == lineItemId) {
          item['finalPrice'] = proposedPrice;
          found = true;
        }
        final price = (item['finalPrice'] as num?)?.toInt() ??
            (item['unitPriceInr'] as num?)?.toInt() ??
            0;
        total += price * ((item['quantity'] as num?)?.toInt() ?? 1);
        updated.add(item);
      }
      if (!found) {
        throw ProjectRepoException(
          'line-item-not-found',
          'lineItemId=$lineItemId not found in project=$projectId',
        );
      }
      txn.update(ref, <String, dynamic>{
        'lineItems': updated,
        'totalAmount': total,
        'state': 'negotiating',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info(
      'applyCustomerPriceAcceptancePatch: projectId=$projectId '
      'lineItemId=$lineItemId proposedPrice=$proposedPrice',
    );
  }

  /// Typed customer cross-partition cancel â€” the ONE cross-partition
  /// mutation customers are allowed per PRD I6.12 edge case #1. Gated by a
  /// security rule checking `resource.data.state == 'draft'`. Runs in a
  /// Firestore transaction so the precondition is re-verified server-side
  /// and the client cannot replay an offline cancel against a Project
  /// that has already moved past draft.
  ///
  /// Accepts [ProjectCustomerCancelPatch] (rather than bare projectId) to
  /// stay consistent with the typed-patch discipline of the other write
  /// methods â€” even though the patch is currently a zero-field marker.
  /// Future extensions (e.g., a cancel reason field) go on the patch
  /// class without changing this method signature.
  Future<void> applyCustomerCancelPatch(
    String projectId,
    ProjectCustomerCancelPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException(
          'not-found',
          'Project does not exist',
        );
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot cancel Project in state $currentState â€” '
              'only draft is cancellable by customer',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer cancel patch applied: projectId=$projectId');
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'apps/customer_app/lib/features/project/draft_controller.dart' -TotalCount 420" in C:\Alok\Business Projects\Almira-Project
 succeeded in 652ms:
// =============================================================================
// DraftController â€” Riverpod controller managing project draft state +
// Firestore writes.
//
// Per C3.1:
//   AC #1: From SKU detail, tapping "add to list" creates a Project draft
//   AC #2: Project doc at shops/sunil-trading-company/projects/{projectId}
//          with state="draft"
//   AC #3: Line items added from selected SKU
//   AC #4: Customer can add more items by browsing and tapping "add to list"
//   AC #5: Draft is visible in a "My List" section from landing
//
// Per Standing Rule 11: Project writes via ProjectCustomerPatch ONLY.
// The draft creation uses a direct Firestore set (creating the document),
// which is permitted because the customer is the author of a new draft.
// Subsequent field mutations use ProjectCustomerPatch.
// =============================================================================

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/main.dart';

/// State for the active draft project.
class DraftState {
  const DraftState({
    required this.project,
    required this.lineItems,
  });

  /// The underlying Project document (may be null if no draft exists yet).
  final Project? project;

  /// Current line items in the draft. Kept in sync with Project.lineItems
  /// but also serves as the source-of-truth for optimistic UI before the
  /// Firestore write lands.
  final List<LineItem> lineItems;

  /// True if no draft exists yet.
  bool get isEmpty => project == null && lineItems.isEmpty;

  /// The draft project ID, or null if no draft.
  String? get projectId => project?.projectId;

  DraftState copyWith({
    Project? project,
    List<LineItem>? lineItems,
  }) {
    return DraftState(
      project: project ?? this.project,
      lineItems: lineItems ?? this.lineItems,
    );
  }
}

/// Provider for the draft controller.
final draftControllerProvider =
    AsyncNotifierProvider<DraftController, DraftState>(
  DraftController.new,
);

class DraftController extends AsyncNotifier<DraftState> {
  @override
  Future<DraftState> build() async {
    // On build, check if there's an existing draft for this customer.
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) {
      return const DraftState(project: null, lineItems: []);
    }

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    // Query for existing draft projects by this customer.
    debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
    late final QuerySnapshot<Map<String, dynamic>> query;
    try {
      query = await firestore
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .where('customerUid', isEqualTo: user.uid)
          .where('state', isEqualTo: 'draft')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
      debugPrint('[DRAFT] query succeeded, docs=${query.docs.length}');
    } catch (e, st) {
      debugPrint('[DRAFT] query FAILED: $e');
      debugPrint('[DRAFT] stack: $st');
      rethrow;
    }

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final raw = doc.data();
      final project = Project.fromJson(<String, dynamic>{
        ...raw,
        'projectId': doc.id,
        'createdAt': _normalizeTimestamp(raw['createdAt']),
        'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        'committedAt': _normalizeTimestamp(raw['committedAt']),
        'paidAt': _normalizeTimestamp(raw['paidAt']),
        'deliveredAt': _normalizeTimestamp(raw['deliveredAt']),
      });
      return DraftState(
        project: project,
        lineItems: project.lineItems,
      );
    }

    return const DraftState(project: null, lineItems: []);
  }

  /// Add a SKU to the draft. Creates the Project document if it doesn't
  /// exist yet. Returns true if the item was added (false if already present).
  ///
  /// C3.2 Edge #1: optimistic UI â€” state updates before Firestore write.
  Future<bool> addSku(InventorySku sku) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    // Check if SKU is already in the draft.
    final alreadyExists =
        current.lineItems.any((item) => item.skuId == sku.skuId);
    if (alreadyExists) return false;

    final newItem = LineItem(
      lineItemId: _generateId(),
      skuId: sku.skuId,
      skuName: sku.nameDevanagari,
      quantity: 1,
      unitPriceInr: sku.basePrice,
    );

    final updatedItems = [...current.lineItems, newItem];

    // Optimistic update: show the new item immediately.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    if (current.project == null) {
      // Create a new draft project.
      await _createDraftProject(updatedItems);
    } else {
      // Update the existing draft with the new line item.
      await _updateDraftLineItems(current.project!.projectId, updatedItems);
    }

    return true;
  }

  /// Remove a line item from the draft by lineItemId.
  ///
  /// C3.2 AC #5: removing the last line item deletes the entire Project
  /// document and resets draft state.
  Future<void> removeLineItem(String lineItemId) async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;

    final updatedItems =
        current.lineItems.where((i) => i.lineItemId != lineItemId).toList();

    if (updatedItems.isEmpty) {
      // AC #5 â€” last item removed: delete entire Project document.
      // CR #4: delete first, then reset state. If delete fails, state
      // stays intact so the user doesn't end up with an orphaned project.
      try {
        await _deleteProject(current.project!.projectId);
        state = const AsyncData(DraftState(project: null, lineItems: []));
      } catch (_) {
        // Delete failed â€” restore the original state so the user can retry.
        state = AsyncData(current);
      }
      return;
    }

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    await _updateDraftLineItems(current.project!.projectId, updatedItems);
  }

  /// Update the quantity of a line item.
  Future<void> updateQuantity(String lineItemId, int newQuantity) async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;
    if (newQuantity < 1) return;

    final updatedItems = current.lineItems.map((item) {
      if (item.lineItemId == lineItemId) {
        return LineItem(
          lineItemId: item.lineItemId,
          skuId: item.skuId,
          skuName: item.skuName,
          quantity: newQuantity,
          unitPriceInr: item.unitPriceInr,
          notes: item.notes,
          finalPrice: item.finalPrice, // CR #5: preserve negotiated price
        );
      }
      return item;
    }).toList();

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    await _updateDraftLineItems(current.project!.projectId, updatedItems);
  }

  /// Re-insert a previously removed line item (undo action from swipe dismiss).
  ///
  /// C3.2 AC #2: supports the undo snackbar. If the project was deleted
  /// (last-item removal), this re-creates the draft project.
  Future<void> undoRemoveLineItem(LineItem item) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedItems = [...current.lineItems, item];

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    if (current.project == null) {
      // The project was deleted (AC #5 triggered) â€” re-create it.
      await _createDraftProject(updatedItems);
    } else {
      await _updateDraftLineItems(current.project!.projectId, updatedItems);
    }
  }

  /// Cancel the draft project entirely (draft -> cancelled).
  Future<void> cancelDraft() async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final projectRepo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    await projectRepo.applyCustomerCancelPatch(
      current.project!.projectId,
      const ProjectCustomerCancelPatch(),
    );

    // Reset draft state.
    state = const AsyncData(DraftState(project: null, lineItems: []));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _createDraftProject(List<LineItem> items) async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    final projectId = await repo.createDraft(
      customerUid: user.uid,
      items: items,
    );

    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
    final dcEnabled = FirebaseRemoteConfig.instance
        .getBool(FeatureFlags.decisionCircleEnabled);
    if (dcEnabled) {
      await FirebaseFirestore.instance
          .collection('shops')
          .doc(shopId)
          .collection('decision_circles')
          .doc(projectId)
          .set(<String, dynamic>{
        'projectId': projectId,
        'shopId': shopId,
        'primaryCustomerUid': user.uid,
        'participants': [
          {
            'sessionId': user.uid,
            'personaLabel': 'à¤®à¥ˆà¤‚',
            'lastSeenAt': FieldValue.serverTimestamp(),
          },
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final project = Project(
      projectId: projectId,
      shopId: shopId,
      customerId: user.uid,
      customerUid: user.uid,
      state: ProjectState.draft,
      lineItems: items,
      createdAt: DateTime.now(),
    );
    state = AsyncData(DraftState(project: project, lineItems: items));
  }

  Future<void> _updateDraftLineItems(
    String projectId,
    List<LineItem> items,
  ) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );
    await repo.applyCustomerDraftLineItemPatch(projectId, items);

    final current = state.valueOrNull;
    if (current != null && current.project != null) {
      state = AsyncData(current.copyWith(lineItems: items));
    }
  }

  /// C3.2 AC #5: delete the Project document when the last line item is
  /// removed. Transaction-backed state check ensures only drafts are deleted.
  Future<void> _deleteProject(String projectId) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );
    await repo.deleteDraft(projectId);
  }

  /// Generate a Firestore-friendly unique ID.
  static String _generateId() {
    return FirebaseFirestore.instance.collection('_').doc().id;
  }

  /// Normalize Firestore Timestamp â†’ ISO8601 string for Freezed fromJson.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Filter *.dart | Select-String -Pattern 'lineItemsCount' | ForEach-Object {\""'$($_.Path):$($_.LineNumber):$($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 6089ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:132:      // lineItemsCount is simply items.length.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:127:    final lineItemsCount = _asInt(project['lineItemsCount'] ??
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:137:      lineItemsCount: lineItemsCount,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:222:    required int lineItemsCount,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:233:      'सामान: $lineItemsCount पीस',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:566:      'lineItemsCount': items.length,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:582:  /// Does NOT write lineItemsCount (not in the customer update allowlist).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:49:      int lineItemsCount = 2,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:56:          'lineItemsCount': lineItemsCount,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:153:        await seedProject(totalAmount: 150000, lineItemsCount: 3);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:175:            'lineItemsCount': 1,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:796:      expect(data['lineItemsCount'], equals(1));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:810:      // lineItemsCount == 1 after create.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:833:      // lineItemsCount is NOT updated by the patch — remains at create-time value.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:834:      expect(data['lineItemsCount'], equals(1));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/lib/src/adapters/comms_channel_whatsapp.dart' -TotalCount 170 | Select-Object -Skip 105" in C:\Alok\Business Projects\Almira-Project
 succeeded in 764ms:
        CommsChannelErrorCode.notFound,
        'Project $projectId not found in shop $shopId',
      );
    }

    final shop = shopDoc.data()!;
    final project = projectDoc.data()!;

    final whatsappRaw = (shop['whatsappNumber'] ?? '') as String;
    final phoneDigits = whatsappRaw.replaceAll(RegExp(r'[^0-9]'), '');
    if (phoneDigits.isEmpty) {
      throw CommsChannelException(
        CommsChannelErrorCode.sendFailed,
        'Shop $shopId has no whatsappNumber configured',
      );
    }

    final displayName =
        (shop['displayName'] ?? shop['displayNameEnglish'] ?? shopId) as String;
    final totalAmount =
        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
    final lineItemsCount = _asInt(project['lineItemsCount'] ??
            (project['lineItems'] as List?)?.length) ??
        0;

    final message = _buildHindiBody(
      shopDisplayName: displayName,
      projectIdShort: projectId.length <= 6
          ? projectId
          : projectId.substring(projectId.length - 6),
      totalAmount: totalAmount,
      lineItemsCount: lineItemsCount,
    );

    final encodedMessage = Uri.encodeComponent(message);
    final launchUri =
        Uri.parse('https://wa.me/$phoneDigits?text=$encodedMessage');

    _log.info(
      'openConversation (wa.me): shop=$shopId, project=$projectId, '
      'phone=$phoneDigits',
    );

    return ExternalConversationHandle(
      shopId: shopId,
      projectId: projectId,
      launchUri: launchUri,
      prefilledMessageHindi: message,
    );
  }

  @override
  Future<void> sendText({
    required String shopId,
    required String projectId,
    required String authorUid,
    required MessageAuthorRole authorRole,
    required String text,
  }) async {
    throw const CommsChannelException(
      CommsChannelErrorCode.notSupported,
      'sendText is not supported on the WhatsApp backend. The wa.me deep '
      'link launches the native WhatsApp app with a prefilled message â€” '
      'the customer types there, not here. Call openConversation and '
      'launch the returned ExternalConversationHandle.launchUri instead.',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.rules,firestore.rules | Select-String -Pattern 'lineItemsCount|lineItems|totalAmount' | Select-Object -First 80 | ForEach-Object {\""'$($_.Path):$($_.LineNumber):$($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 13610ms:
C:\Alok\Business Projects\Almira-Project\firestore.rules:477:                           'state', 'totalAmount', 'amountReceivedByShop',
C:\Alok\Business Projects\Almira-Project\firestore.rules:478:                           'lineItems', 'lineItemsCount',
C:\Alok\Business Projects\Almira-Project\firestore.rules:488:        // totalAmount: 0 via the Firebase REST API.
C:\Alok\Business Projects\Almira-Project\firestore.rules:492:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
C:\Alok\Business Projects\Almira-Project\firestore.rules:498:        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
C:\Alok\Business Projects\Almira-Project\firestore.rules:508:                             == request.resource.data.totalAmount
C:\Alok\Business Projects\Almira-Project\firestore.rules:529:                              // (b) Draft-only commerce fields: lineItems + totalAmount.
C:\Alok\Business Projects\Almira-Project\firestore.rules:532:                                    'lineItems', 'totalAmount', 'updatedAt'
C:\Alok\Business Projects\Almira-Project\firestore.rules:563:                                 'state', 'lineItems', 'totalAmount', 'updatedAt'
C:\Alok\Business Projects\Almira-Project\firestore.rules:568:                           //     totalAmount from server-side line items).
C:\Alok\Business Projects\Almira-Project\firestore.rules:569:                           //     Excludes lineItems (server-authoritative),
C:\Alok\Business Projects\Almira-Project\firestore.rules:590:                                 'state', 'totalAmount',
C:\Alok\Business Projects\Almira-Project\firestore.rules:710:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'firestore.rules' -TotalCount 580 | Select-Object -Skip 450" in C:\Alok\Business Projects\Almira-Project
 succeeded in 714ms:
        //      *update* â€” they are now writable only via the Admin SDK CF.)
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
                               ]))
                           ||
                           // (2) Commit â€” draft|negotiating â†’ committed.
                           //     Mirrors applyCustomerCommitPatch (computes
                           //     totalAmount from server-side line items).
                           //     Excludes lineItems (server-authoritative),
                           //     paymentMethod, customerVpa,
                           //     amountReceivedByShop, paidAt.
                           //
                           //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
                           //     is the OTP-at-commit gate (Five Truths #2 â€”
                           //     "Anon â†’ Phone OTP at commit â†’ silent
                           //     forever"). Without it, an anonymous caller
                           //     who created a draft via the Phase 5B path
                           //     could immediately commit it via REST,
                           //     bypassing the OTP requirement that the Dart
                           //     applyCustomerCommitPatch enforces

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git show e1f53c7a0ea8c55766abc521fc6ab72bfcf69de2:firestore.rules | Select-String -Pattern \"Draft-only commerce fields|lineItemsCount|lineItems', 'totalAmount\" -Context 2,4" in C:\Alok\Business Projects\Almira-Project
 succeeded in 700ms:

                             'projectId', 'shopId', 'customerUid', 'customerId',
                             'state', 'totalAmount', 'amountReceivedByShop',
>                            'lineItems', 'lineItemsCount',
                             'unreadCountForCustomer', 'unreadCountForShopkeeper',
                             'occasion', 'customerDisplayName', 'customerPhone',
                             'createdAt', 'updatedAt'
                           ]);
                                ])
                                ||
>                               // (b) Draft-only commerce fields: lineItems + totalAmount.
                                (resource.data.state == 'draft'
                                 && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
>                                     'lineItems', 'totalAmount', 'updatedAt'
                                    ]))
                                ||
                                // (c) Phase 3 COD same-state branch: customer
                                //     self-tags COD on a committed project.
                              && resource.data.state in ['draft', 'negotiating']
                              && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
>                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
                                 ]))
                             ||
                             // (2) Commit — draft|negotiating → committed.
                             //     Mirrors applyCustomerCommitPatch (computes



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'apps/customer_app/test/features/project/draft_controller_test.dart' -TotalCount 180" in C:\Alok\Business Projects\Almira-Project
 succeeded in 659ms:
// =============================================================================
// DraftController logic tests â€” C3.1 draft state management.
//
// Tests the DraftState data class and pure logic. The Firestore-dependent
// methods (addSku, removeLineItem, etc.) are integration-tested in the
// cross-tenant integrity test suite which runs against the Firebase emulator.
//
// Covers:
//   1. DraftState.isEmpty when no project and no line items
//   2. DraftState.isEmpty is false when line items are present
//   3. DraftState.projectId returns correct value
//   4. DraftState.copyWith preserves fields correctly
//   5. LineItem.lineTotalInr computes correctly
//   6. Multiple line items with different quantities
// =============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/features/project/draft_controller.dart';

void main() {
  group('DraftState', () {
    test('isEmpty is true when no project and no line items', () {
      const state = DraftState(project: null, lineItems: []);
      expect(state.isEmpty, isTrue);
      expect(state.projectId, isNull);
    });

    test('isEmpty is false when line items are present', () {
      final state = DraftState(
        project: _testProject(),
        lineItems: [_testLineItem()],
      );
      expect(state.isEmpty, isFalse);
      expect(state.projectId, 'project-1');
    });

    test('copyWith preserves fields', () {
      final original = DraftState(
        project: _testProject(),
        lineItems: [_testLineItem()],
      );

      final updated = original.copyWith(
        lineItems: [_testLineItem(), _testLineItem(lineItemId: 'li-2')],
      );

      expect(updated.project?.projectId, 'project-1');
      expect(updated.lineItems.length, 2);
    });

    test('copyWith with empty line items', () {
      final original = DraftState(
        project: _testProject(),
        lineItems: [_testLineItem()],
      );

      final updated = original.copyWith(lineItems: []);
      expect(updated.lineItems, isEmpty);
      // Project is still present â€” just no line items.
      expect(updated.project, isNotNull);
    });
  });

  group('LineItem arithmetic', () {
    test('lineTotalInr computes quantity * unitPrice', () {
      final item = LineItem(
        lineItemId: 'li-1',
        skuId: 'sku-1',
        skuName: 'Test',
        quantity: 3,
        unitPriceInr: 17500,
      );
      expect(item.lineTotalInr, 52500);
    });

    test('lineTotalInr with quantity 1', () {
      final item = _testLineItem();
      expect(item.lineTotalInr, 17500);
    });

    test('multiple line items total correctly', () {
      final items = [
        LineItem(
          lineItemId: 'li-1',
          skuId: 'sku-1',
          skuName: 'Almirah A',
          quantity: 2,
          unitPriceInr: 17500,
        ),
        LineItem(
          lineItemId: 'li-2',
          skuId: 'sku-2',
          skuName: 'Almirah B',
          quantity: 1,
          unitPriceInr: 25000,
        ),
      ];

      final total = items.fold<int>(0, (sum, item) => sum + item.lineTotalInr);
      expect(total, 60000);
    });
  });
  // ===========================================================================
  // C3.2 â€” Edit line items in draft
  // ===========================================================================

  group('C3.2 â€” denormalized field computation', () {
    test('AC #3: totalAmount recomputed from line items', () {
      final items = [
        LineItem(
          lineItemId: 'li-1',
          skuId: 'sku-1',
          skuName: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤Ÿà¥€à¤² à¤…à¤²à¤®à¤¾à¤°à¥€',
          quantity: 2,
          unitPriceInr: 17500,
        ),
        LineItem(
          lineItemId: 'li-2',
          skuId: 'sku-2',
          skuName: 'à¤¡à¥à¤°à¥‡à¤¸à¤¿à¤‚à¤— à¤Ÿà¥‡à¤¬à¤²',
          quantity: 1,
          unitPriceInr: 8000,
        ),
      ];

      final totalAmount =
          items.fold<int>(0, (sum, item) => sum + item.lineTotalInr);
      expect(totalAmount, 43000); // 2*17500 + 1*8000

      // lineItemsCount is simply items.length.
      expect(items.length, 2);
    });

    test('AC #3: totalAmount is 0 for empty list', () {
      final items = <LineItem>[];
      final totalAmount =
          items.fold<int>(0, (sum, item) => sum + item.lineTotalInr);
      expect(totalAmount, 0);
      expect(items.length, 0);
    });

    test('AC #3: totalAmount updates after quantity change', () {
      final original = LineItem(
        lineItemId: 'li-1',
        skuId: 'sku-1',
        skuName: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤Ÿà¥€à¤² à¤…à¤²à¤®à¤¾à¤°à¥€',
        quantity: 1,
        unitPriceInr: 17500,
      );
      expect(original.lineTotalInr, 17500);

      // Simulate quantity change (controller creates a new LineItem).
      final updated = LineItem(
        lineItemId: original.lineItemId,
        skuId: original.skuId,
        skuName: original.skuName,
        quantity: 3,
        unitPriceInr: original.unitPriceInr,
      );
      expect(updated.lineTotalInr, 52500);
    });
  });

  group('C3.2 â€” last-item removal (AC #5)', () {
    test('removing the last item results in empty state', () {
      final state = DraftState(
        project: _testProject(),
        lineItems: [_testLineItem()],
      );

      // After removing the only item, list is empty.
      final updatedItems =
          state.lineItems.where((i) => i.lineItemId != 'li-1').toList();
      expect(updatedItems, isEmpty);

      // The controller should reset to empty DraftState.
      const emptyState = DraftState(project: null, lineItems: []);
      expect(emptyState.isEmpty, isTrue);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show e1f53c7a0ea8c55766abc521fc6ab72bfcf69de2:apps/customer_app/lib/features/chat/chat_controller.dart | Select-Object -Skip 250 -First 130' in C:\Alok\Business Projects\Almira-Project
 succeeded in 683ms:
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
            'in project=$_projectId — aborting',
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
              '₹${formatInr(proposedPrice)} पर ${skuName ?? ''} पक्का हुआ',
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path 'firestore.rules' -Pattern 'chatThreads|messages|authorRole|system' -Context 2,5 | Select-Object -First 160 | ForEach-Object {"'$_.ToString()}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 670ms:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:141:    // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:142:    // Never issued to shop-level operators (bhaiya/beta/munshi).
> C:\Alok\Business Projects\Almira-Project\firestore.rules:143:    // Required for cross-shop audit reads at /system/*.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:144:    //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:145:    // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
  C:\Alok\Business Projects\Almira-Project\firestore.rules:146:    // Phase 5B's callerShopId — `request.auth.token.yugmaAdmin` THROWS on
  C:\Alok\Business Projects\Almira-Project\firestore.rules:147:    // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
  C:\Alok\Business Projects\Almira-Project\firestore.rules:148:    // short-circuit on the new project-revert audit read rule and on the
> C:\Alok\Business Projects\Almira-Project\firestore.rules:149:    // pre-existing /system/audit_results read rules. Defensive Map.get()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:150:    // returns false safely for tokens without the claim. No behavior change
  C:\Alok\Business Projects\Almira-Project\firestore.rules:151:    // for admins (their claim still resolves to true).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:152:    function isYugmaAdmin() {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:153:      return isSignedIn()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:154:          && request.auth.token.get('yugmaAdmin', false) == true;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:219:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:220:      // Sub-collections expand in Sprints 2–6 as stories ship:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
  C:\Alok\Business Projects\Almira-Project\firestore.rules:222:      //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:223:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
  C:\Alok\Business Projects\Almira-Project\firestore.rules:224:      // shared models repos target these four sub-collections:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
  C:\Alok\Business Projects\Almira-Project\firestore.rules:226:      // Each needs an explicit match clause — otherwise they fall through
  C:\Alok\Business Projects\Almira-Project\firestore.rules:283:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:284:      // Read: public to any shop member — customers hear voice notes
> C:\Alok\Business Projects\Almira-Project\firestore.rules:285:      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
  C:\Alok\Business Projects\Almira-Project\firestore.rules:286:      //       B1.10 away banner. The audio file itself is in Cloud Storage
  C:\Alok\Business Projects\Almira-Project\firestore.rules:287:      //       and is governed by storage.rules (Sprint 3+ delta).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:288:      // Write: operator-only. Only bhaiya + beta record voice notes per
> C:\Alok\Business Projects\Almira-Project\firestore.rules:289:      //       VoiceNoteAuthorRole enum. Munshi cannot.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:290:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:292:        allow read: if isSignedIn();
  C:\Alok\Business Projects\Almira-Project\firestore.rules:293:        allow create, update: if isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:294:                              && callerRole() != 'munshi'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:378:                    && (isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:379:                        || (resource.data.authorUid == request.auth.uid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:380:                            && resource.data.authorRole == 'customer'));
  C:\Alok\Business Projects\Almira-Project\firestore.rules:381:        // Uses shopIdMatches() helper for consistency with udhaarLedger
  C:\Alok\Business Projects\Almira-Project\firestore.rules:382:        // rule. Sprint 2.3 cleanup per code review finding Agent A 🟡 #1.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:383:        allow create: if isSignedIn()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:384:                      && shopIdMatches(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:385:                      && request.resource.data.authorUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:419:      // Core commerce collection: project lifecycle from draft to closed.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:420:      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
> C:\Alok\Business Projects\Almira-Project\firestore.rules:421:      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
  C:\Alok\Business Projects\Almira-Project\firestore.rules:422:      // classes + CI import audit. At the rule layer we enforce:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:423:      //   1. Identity: who is writing (customer vs operator)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:424:      //   2. State machine: which transitions are valid for each role
  C:\Alok\Business Projects\Almira-Project\firestore.rules:425:      //   3. shopId scoping + lifecycle freeze
  C:\Alok\Business Projects\Almira-Project\firestore.rules:426:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:447:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
  C:\Alok\Business Projects\Almira-Project\firestore.rules:448:        //      upiTransactionId cannot be pre-set at create — they belong to
> C:\Alok\Business Projects\Almira-Project\firestore.rules:449:        //      operator-update or system-patch flows. (Phase 7c additionally
  C:\Alok\Business Projects\Almira-Project\firestore.rules:450:        //      locked lastMessagePreview/lastMessageAt out of operator
  C:\Alok\Business Projects\Almira-Project\firestore.rules:451:        //      *update* — they are now writable only via the Admin SDK CF.)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:452:        //   3. amountReceivedByShop IS allowed at create but constrained to
  C:\Alok\Business Projects\Almira-Project\firestore.rules:453:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
  C:\Alok\Business Projects\Almira-Project\firestore.rules:454:        //      non-zero value at create is money-state pre-pollution and is
  C:\Alok\Business Projects\Almira-Project\firestore.rules:628:                        //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:629:                        // Phase 7c: lastMessagePreview / lastMessageAt are NO LONGER
> C:\Alok\Business Projects\Almira-Project\firestore.rules:630:                        // in this allowlist. Those fields are system-owned and
  C:\Alok\Business Projects\Almira-Project\firestore.rules:631:                        // written exclusively by the updateMessagePreview Cloud
  C:\Alok\Business Projects\Almira-Project\firestore.rules:632:                        // Function via the Admin SDK (Phase 7a). The
  C:\Alok\Business Projects\Almira-Project\firestore.rules:633:                        // shopkeeper_chat_screen.dart client write was removed
  C:\Alok\Business Projects\Almira-Project\firestore.rules:634:                        // in Phase 7b.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:635:                        //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:669:                           //   - paidAt / committedAt / deliveredAt / closedAt
  C:\Alok\Business Projects\Almira-Project\firestore.rules:670:                           //     all == null
> C:\Alok\Business Projects\Almira-Project\firestore.rules:671:                           // The audit row at /shops/{shopId}/system/
  C:\Alok\Business Projects\Almira-Project\firestore.rules:672:                           // project_reverts/history/{auditId} is best-effort
  C:\Alok\Business Projects\Almira-Project\firestore.rules:673:                           // (see that rule); rules cannot force its creation.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:674:                           (request.resource.data.state == 'draft'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:675:                            && resource.data.state in [
  C:\Alok\Business Projects\Almira-Project\firestore.rules:676:                                 'negotiating', 'committed', 'paid',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:719:                              // Phase 7c: lastMessagePreview / lastMessageAt
  C:\Alok\Business Projects\Almira-Project\firestore.rules:720:                              // REMOVED from the operator allowlist. Those
> C:\Alok\Business Projects\Almira-Project\firestore.rules:721:                              // fields are now system-owned and written
  C:\Alok\Business Projects\Almira-Project\firestore.rules:722:                              // exclusively by the updateMessagePreview
  C:\Alok\Business Projects\Almira-Project\firestore.rules:723:                              // Cloud Function via the Admin SDK (which
  C:\Alok\Business Projects\Almira-Project\firestore.rules:724:                              // bypasses rules). PR 7a added the CF; PR 7b
  C:\Alok\Business Projects\Almira-Project\firestore.rules:725:                              // removed the last client-side write in
  C:\Alok\Business Projects\Almira-Project\firestore.rules:726:                              // shopkeeper_chat_screen.dart; this
  C:\Alok\Business Projects\Almira-Project\firestore.rules:738:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:739:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:740:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
  C:\Alok\Business Projects\Almira-Project\firestore.rules:741:      // 1:1 chat per project (threadId == projectId).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:742:      // Metadata doc: participantUids, unread counts, last message preview.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:743:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:744:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:745:      match /chatThreads/{threadId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:746:        // Read: customer reads their own thread via customerUid match (works for
  C:\Alok\Business Projects\Almira-Project\firestore.rules:747:        // anonymous users who have no shopId claim); operators read all threads
  C:\Alok\Business Projects\Almira-Project\firestore.rules:748:        // in their shop via isShopOperator (which checks the shopId token claim).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:749:        // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
  C:\Alok\Business Projects\Almira-Project\firestore.rules:750:        // able to read shop A's threads before this fix.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:803:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:804:        // -----------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:805:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
  C:\Alok\Business Projects\Almira-Project\firestore.rules:806:        // Per PRD P2.5, P2.6, P2.7 + SAD §6 immutability rule.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:807:        // Messages are immutable after create — only readByUids can update.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:808:        // -----------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:809:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:810:        match /messages/{messageId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:811:          // Read: look up the parent thread's customerUid to allow the thread
  C:\Alok\Business Projects\Almira-Project\firestore.rules:812:          // owner (including anonymous users who have no shopId claim) and
  C:\Alok\Business Projects\Almira-Project\firestore.rules:813:          // shop operators. WS5.1: was bare isSignedIn() — now tenant-scoped.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:814:          allow read: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:815:                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:816:                          || isShopOperator(shopId));
  C:\Alok\Business Projects\Almira-Project\firestore.rules:817:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:818:          // Create: only the thread's customerUid or a shop operator may post.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:819:          // authorUid must match the caller. shopIsWritable prevents writes
  C:\Alok\Business Projects\Almira-Project\firestore.rules:820:          // into deactivated shops. The get() on the parent thread verifies
  C:\Alok\Business Projects\Almira-Project\firestore.rules:823:                        && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:824:                        && request.resource.data.authorUid == request.auth.uid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:825:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:826:                            || isShopOperator(shopId));
  C:\Alok\Business Projects\Almira-Project\firestore.rules:827:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:828:          // Update: ONLY readByUids (read-tracking). Caller must be the thread
  C:\Alok\Business Projects\Almira-Project\firestore.rules:829:          // owner or a shop operator — same membership check as create.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:830:          allow update: if isSignedIn()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:831:                        && shopIsWritable(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:832:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:833:                            || isShopOperator(shopId))
  C:\Alok\Business Projects\Almira-Project\firestore.rules:834:                        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:835:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:836:          // Messages are immutable — never delete.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:837:          allow delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:838:        }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:839:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:840:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:841:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1027:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1028:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:1029:      // /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1030:      //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1031:      // Append-only audit trail for operator revert events. Written
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1032:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1033:      // transaction as the project state change.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1034:      //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1044:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1045:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:1046:      match /system/project_reverts {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1047:        allow read, write: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1048:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1049:        match /history/{auditId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1050:          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1051:          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1075:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1076:    // -------------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:1077:    // /system/{docId} — Audit trail and system state (SEC006 fix)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1078:    // Written exclusively by Cloud Functions via Admin SDK.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1079:    // Readable by bhaiya for operational visibility (admin dashboard).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1080:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1081:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:1082:    match /system/{docId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1083:      allow read: if isYugmaAdmin();
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1084:      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1085:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1086:      match /{subcollection=**} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:1087:        allow read: if isYugmaAdmin();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=80 e1f53c7a0ea8c55766abc521fc6ab72bfcf69de2 -- apps/customer_app/lib/features/project/draft_controller.dart apps/customer_app/lib/features/chat/chat_controller.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 658ms:
diff --git a/apps/customer_app/lib/features/chat/chat_controller.dart b/apps/customer_app/lib/features/chat/chat_controller.dart
index 6039f7f..77127c1 100644
--- a/apps/customer_app/lib/features/chat/chat_controller.dart
+++ b/apps/customer_app/lib/features/chat/chat_controller.dart
@@ -195,248 +195,222 @@ class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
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
 
       // Mark as delivered — remove from pending.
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
   /// (same pattern as DraftController._updateDraftLineItems) — security rules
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
-      final firestore = FirebaseFirestore.instance;
       final authProvider = ref.read(authProviderInstanceProvider);
       final user = authProvider.currentUser;
       if (user == null) return;
 
-      final projectRef = firestore
-          .collection('shops')
-          .doc(shopId)
-          .collection('projects')
-          .doc(_projectId);
+      // Resolve skuName from local draft state for the confirmation message
+      // (best-effort — may be null if the item was removed concurrently).
+      final draftState = ref.read(draftControllerProvider).valueOrNull;
+      final skuName = draftState?.project?.lineItems
+          .where((i) => i.lineItemId == targetLineItemId)
+          .firstOrNull
+          ?.skuName;
+
+      final repo = ProjectRepo(
+        firestore: FirebaseFirestore.instance,
+        shopIdProvider: ShopIdProvider(shopId),
+      );
 
-      // Atomic update: read line items, set finalPrice, recompute total.
+      // Update the project via the typed repo method (transaction-backed).
       var lineItemNotFound = false;
-      await firestore.runTransaction((txn) async {
-        final snap = await txn.get(projectRef);
-        if (!snap.exists) return;
-
-        final data = snap.data()!;
-        final currentState = data['state'] as String?;
-
-        // Only allow acceptance in draft or negotiating state.
-        if (currentState != 'draft' && currentState != 'negotiating') return;
-
-        final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
-        final updatedItems = <Map<String, dynamic>>[];
-        String? skuName;
-        var totalAmount = 0;
-        var lineItemFound = false;
-
-        for (final raw in rawItems) {
-          final item = Map<String, dynamic>.from(raw as Map);
-          if (item['lineItemId'] == targetLineItemId) {
-            item['finalPrice'] = proposedPrice;
-            skuName = item['skuName'] as String?;
-            lineItemFound = true;
-          }
-          // Recompute using finalPrice if set, otherwise unitPriceInr.
-          final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
-              (item['unitPriceInr'] as num?)?.toInt() ??
-              0;
-          final qty = (item['quantity'] as num?)?.toInt() ?? 1;
-          totalAmount += effectivePrice * qty;
-          updatedItems.add(item);
-        }
-
-        // CR #9: abort if the target line item was not found (e.g., removed).
-        if (!lineItemFound) {
+      try {
+        await repo.applyCustomerPriceAcceptancePatch(
+          _projectId,
+          targetLineItemId,
+          proposedPrice,
+        );
+      } on ProjectRepoException catch (e) {
+        if (e.code == 'line-item-not-found') {
           _log.warning(
             'acceptPriceProposal: lineItemId=$targetLineItemId not found '
             'in project=$_projectId — aborting',
           );
           lineItemNotFound = true;
-          return;
+        } else {
+          rethrow;
         }
+      }
 
-        txn.update(projectRef, {
-          'lineItems': updatedItems,
-          'totalAmount': totalAmount,
-          'state': 'negotiating',
-          'updatedAt': FieldValue.serverTimestamp(),
-        });
-
-        // Send a system message confirming the acceptance (AC #6).
+      if (!lineItemNotFound) {
+        // Send system message confirming the acceptance (AC #6).
         // CR #6: use locale-resolved string with INR formatting.
-        final sysMsgRef = firestore
+        final sysMsgRef = FirebaseFirestore.instance
             .collection('shops')
             .doc(shopId)
             .collection('chatThreads')
             .doc(_projectId)
             .collection('messages')
             .doc();
-
-        txn.set(sysMsgRef, {
+        await sysMsgRef.set({
           'messageId': sysMsgRef.id,
           'shopId': shopId,
           'threadId': _projectId,
           'projectId': _projectId,
           'authorUid': user.uid,
           'authorRole': 'system',
           'type': 'system',
           'sentAt': FieldValue.serverTimestamp(),
-          // Hindi source-of-truth for system messages (persisted in Firestore,
-          // not locale-switched at render time).
+          // Hindi source-of-truth for system messages.
           'textBody':
               '₹${formatInr(proposedPrice)} पर ${skuName ?? ''} पक्का हुआ',
           'readByUids': <String>[],
         });
-      });
+      }
 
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
 
   /// Load older messages (pagination — infinite scroll upward).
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
diff --git a/apps/customer_app/lib/features/project/draft_controller.dart b/apps/customer_app/lib/features/project/draft_controller.dart
index 436b9e1..2008476 100644
--- a/apps/customer_app/lib/features/project/draft_controller.dart
+++ b/apps/customer_app/lib/features/project/draft_controller.dart
@@ -187,215 +187,167 @@ class DraftController extends AsyncNotifier<DraftState> {
   }
 
   /// Update the quantity of a line item.
   Future<void> updateQuantity(String lineItemId, int newQuantity) async {
     final current = state.valueOrNull;
     if (current == null || current.project == null) return;
     if (newQuantity < 1) return;
 
     final updatedItems = current.lineItems.map((item) {
       if (item.lineItemId == lineItemId) {
         return LineItem(
           lineItemId: item.lineItemId,
           skuId: item.skuId,
           skuName: item.skuName,
           quantity: newQuantity,
           unitPriceInr: item.unitPriceInr,
           notes: item.notes,
           finalPrice: item.finalPrice, // CR #5: preserve negotiated price
         );
       }
       return item;
     }).toList();
 
     // Optimistic update.
     state = AsyncData(current.copyWith(lineItems: updatedItems));
 
     await _updateDraftLineItems(current.project!.projectId, updatedItems);
   }
 
   /// Re-insert a previously removed line item (undo action from swipe dismiss).
   ///
   /// C3.2 AC #2: supports the undo snackbar. If the project was deleted
   /// (last-item removal), this re-creates the draft project.
   Future<void> undoRemoveLineItem(LineItem item) async {
     final current = state.valueOrNull;
     if (current == null) return;
 
     final updatedItems = [...current.lineItems, item];
 
     // Optimistic update.
     state = AsyncData(current.copyWith(lineItems: updatedItems));
 
     if (current.project == null) {
       // The project was deleted (AC #5 triggered) — re-create it.
       await _createDraftProject(updatedItems);
     } else {
       await _updateDraftLineItems(current.project!.projectId, updatedItems);
     }
   }
 
   /// Cancel the draft project entirely (draft -> cancelled).
   Future<void> cancelDraft() async {
     final current = state.valueOrNull;
     if (current == null || current.project == null) return;
 
     final shopId = ref.read(shopIdProviderProvider).shopId;
     final projectRepo = ProjectRepo(
       firestore: FirebaseFirestore.instance,
       shopIdProvider: ShopIdProvider(shopId),
     );
 
     await projectRepo.applyCustomerCancelPatch(
       current.project!.projectId,
       const ProjectCustomerCancelPatch(),
     );
 
     // Reset draft state.
     state = const AsyncData(DraftState(project: null, lineItems: []));
   }
 
   // ---------------------------------------------------------------------------
   // Private helpers
   // ---------------------------------------------------------------------------
 
   Future<void> _createDraftProject(List<LineItem> items) async {
     final authProvider = ref.read(authProviderInstanceProvider);
     final user = authProvider.currentUser;
     if (user == null) return;
 
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    final firestore = FirebaseFirestore.instance;
-
-    final projectId = _generateId();
-    final now = DateTime.now();
+    final repo = ProjectRepo(
+      firestore: FirebaseFirestore.instance,
+      shopIdProvider: ShopIdProvider(shopId),
+    );
 
-    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.
-    final totalAmount = items.fold<int>(
-      0,
-      (sum, item) => sum + item.lineTotalInr,
+    final projectId = await repo.createDraft(
+      customerUid: user.uid,
+      items: items,
     );
-    final projectData = <String, dynamic>{
-      'projectId': projectId,
-      'shopId': shopId,
-      'customerId': user.uid,
-      'customerUid': user.uid,
-      'state': 'draft',
-      'totalAmount': totalAmount,
-      'amountReceivedByShop': 0,
-      'lineItemsCount': items.length,
-      'lineItems': items.map((e) => e.toJson()).toList(),
-      'unreadCountForCustomer': 0,
-      'unreadCountForShopkeeper': 0,
-      'createdAt': FieldValue.serverTimestamp(),
-      'updatedAt': FieldValue.serverTimestamp(),
-    };
-
-    await firestore
-        .collection('shops')
-        .doc(shopId)
-        .collection('projects')
-        .doc(projectId)
-        .set(projectData);
 
     // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
-    // decisionCircleEnabled is a Remote Config flag (default: true).
-    // Check via FirebaseRemoteConfig.instance.
     final dcEnabled = FirebaseRemoteConfig.instance
         .getBool(FeatureFlags.decisionCircleEnabled);
     if (dcEnabled) {
-      await firestore
+      await FirebaseFirestore.instance
           .collection('shops')
           .doc(shopId)
           .collection('decision_circles')
           .doc(projectId)
           .set(<String, dynamic>{
         'projectId': projectId,
         'shopId': shopId,
         'primaryCustomerUid': user.uid,
         'participants': [
           {
             'sessionId': user.uid,
             'personaLabel': 'मैं',
             'lastSeenAt': FieldValue.serverTimestamp(),
           },
         ],
         'createdAt': FieldValue.serverTimestamp(),
       });
     }
 
     final project = Project(
       projectId: projectId,
       shopId: shopId,
       customerId: user.uid,
       customerUid: user.uid,
       state: ProjectState.draft,
       lineItems: items,
-      createdAt: now,
+      createdAt: DateTime.now(),
     );
-
     state = AsyncData(DraftState(project: project, lineItems: items));
   }
 
   Future<void> _updateDraftLineItems(
     String projectId,
     List<LineItem> items,
   ) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    final firestore = FirebaseFirestore.instance;
-
-    // Line items are operator-owned per the partition table. However, in the
-    // draft state, the customer is building their list. The security rules
-    // allow customer writes to lineItems when state == 'draft'. We write
-    // directly because ProjectCustomerPatch does not include lineItems
-    // (correct partition discipline). The security rule gates this.
-    //
-    // C3.2 AC #3: recompute lineItemsCount + totalAmount on every edit.
-    final totalAmount = items.fold<int>(
-      0,
-      (sum, item) => sum + item.lineTotalInr,
+    final repo = ProjectRepo(
+      firestore: FirebaseFirestore.instance,
+      shopIdProvider: ShopIdProvider(shopId),
     );
-    await firestore
-        .collection('shops')
-        .doc(shopId)
-        .collection('projects')
-        .doc(projectId)
-        .update({
-      'lineItems': items.map((e) => e.toJson()).toList(),
-      'lineItemsCount': items.length,
-      'totalAmount': totalAmount,
-      'updatedAt': FieldValue.serverTimestamp(),
-    });
+    await repo.applyCustomerDraftLineItemPatch(projectId, items);
 
     final current = state.valueOrNull;
     if (current != null && current.project != null) {
       state = AsyncData(current.copyWith(lineItems: items));
     }
   }
 
   /// C3.2 AC #5: delete the Project document when the last line item is
-  /// removed. The security rule allows customer delete when state == 'draft'.
+  /// removed. Transaction-backed state check ensures only drafts are deleted.
   Future<void> _deleteProject(String projectId) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    final firestore = FirebaseFirestore.instance;
-
-    await firestore
-        .collection('shops')
-        .doc(shopId)
-        .collection('projects')
-        .doc(projectId)
-        .delete();
+    final repo = ProjectRepo(
+      firestore: FirebaseFirestore.instance,
+      shopIdProvider: ShopIdProvider(shopId),
+    );
+    await repo.deleteDraft(projectId);
   }
 
   /// Generate a Firestore-friendly unique ID.
   static String _generateId() {
     return FirebaseFirestore.instance.collection('_').doc().id;
   }
 
   /// Normalize Firestore Timestamp → ISO8601 string for Freezed fromJson.
   static Object? _normalizeTimestamp(Object? value) {
     if (value == null) return null;
     if (value is Timestamp) return value.toDate().toIso8601String();
     if (value is DateTime) return value.toIso8601String();
     return value;
   }
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/lib/lib_core.dart'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 688ms:
/// Yugma Dukaan shared core library.
///
/// Exports:
///   - The Three Adapters (AuthProvider, CommsChannel, MediaStore)
///   - Freezed data models (Shop, Project, etc.) with partition discipline
///   - Firestore repositories (partition-scoped write methods only)
///   - Theme + locale + feature flags
///   - Firebase client wrapper + shopId provider
///
/// **Partition import discipline (PRD Standing Rule 11 + I6.12):**
/// This barrel file re-exports ALL patch classes for convenience in tests
/// and Cloud Functions. App code (customer_app + shopkeeper_app) MUST NOT
/// use this barrel file â€” they MUST import the specific partition patch
/// classes directly from `src/models/project_patch.dart` with `show` clauses
/// that restrict the imported symbols to their partition only. The
/// `tools/audit_project_patch_imports.sh` CI script enforces this.
library lib_core;

// ---------- Adapters ----------
export 'src/adapters/auth_provider.dart';
export 'src/adapters/auth_provider_firebase.dart';
export 'src/adapters/auth_provider_msg91.dart';
export 'src/adapters/auth_provider_email_magic_link.dart';
export 'src/adapters/auth_provider_upi_only.dart';
export 'src/adapters/auth_provider_factory.dart';
export 'src/adapters/media_store.dart';
export 'src/adapters/media_store_cloudinary_firebase.dart';
export 'src/adapters/media_store_r2.dart';
export 'src/adapters/media_store_factory.dart';
export 'src/adapters/comms_channel.dart';
export 'src/adapters/comms_channel_firestore.dart';
export 'src/adapters/comms_channel_whatsapp.dart';
export 'src/adapters/comms_channel_factory.dart';

// ---------- Infrastructure ----------
export 'src/firebase_client.dart';
export 'src/firestore_provider.dart';
export 'src/shop_id_provider.dart';
export 'src/feature_flags/remote_config_loader.dart';
export 'src/feature_flags/feature_flags.dart';
export 'src/feature_flags/runtime_feature_flags.dart';
export 'src/feature_flags/kill_switch_listener.dart';
export 'src/feature_flags/feature_flag_service.dart';

// ---------- Locale ----------
export 'src/locale/strings_base.dart';
export 'src/locale/strings_hi.dart';
export 'src/locale/strings_en.dart';
export 'src/locale/locale_resolver.dart';

// ---------- Theme (Phase 2.0 Wave 1) ----------
export 'src/theme/tokens.dart';
export 'src/theme/shop_theme_tokens.dart';
export 'src/theme/yugma_theme_extension.dart';

// ---------- Observability ----------
export 'src/observability/analytics_events.dart';
export 'src/observability/observability.dart';

// ---------- Models ----------
export 'src/models/shop.dart';
export 'src/models/customer.dart';
export 'src/models/line_item.dart';
export 'src/models/project.dart';
export 'src/models/chat_thread.dart';
export 'src/models/message.dart';
export 'src/models/decision_circle.dart';
export 'src/models/udhaar_ledger.dart';
export 'src/models/customer_memory.dart';
export 'src/models/operator.dart';
export 'src/models/inventory_sku.dart';
export 'src/models/curated_shortlist.dart';
export 'src/models/voice_note.dart';

// ---------- Partition patches (see library-level doc comment above) ----------
export 'src/models/project_patch.dart';
export 'src/models/chat_thread_patch.dart';
export 'src/models/udhaar_ledger_patch.dart';

// ---------- Repositories ----------
export 'src/repositories/shop_repo.dart';
export 'src/repositories/project_repo.dart';
export 'src/repositories/chat_thread_repo.dart';
export 'src/repositories/udhaar_ledger_repo.dart';
export 'src/repositories/customer_repo.dart';
export 'src/repositories/customer_memory_repo.dart';
export 'src/repositories/operator_repo.dart';
export 'src/repositories/inventory_sku_repo.dart';
export 'src/repositories/curated_shortlist_repo.dart';
export 'src/repositories/voice_note_repo.dart';

// ---------- Components (Phase 2.1 â€” widget library) ----------
export 'src/components/bharosa_landing/bharosa_landing_barrel.dart';
export 'src/components/voice_note_player.dart';
export 'src/components/browse/browse_barrel.dart';
export 'src/components/chat/chat_barrel.dart';
export 'src/components/yugma_skeleton_card.dart';
export 'src/components/yugma_error_banner.dart';
export 'src/components/yugma_connectivity_banner.dart';
export 'src/components/yugma_alert_dialog.dart';
export 'src/components/yugma_empty_state.dart';

// ---------- Invoice (B1.13 Devanagari receipt â€” client-side PDF) ----------
export 'src/invoice/invoice_template.dart';

// ---------- Routing (shared page transitions) ----------
export 'src/routing/yugma_page_transition.dart';

// ---------- Services (orchestration over adapters + repositories) ----------
export 'src/services/phone_upgrade_coordinator.dart';
export 'src/services/read_budget_meter.dart';
export 'src/services/session_bootstrap.dart';
export 'src/services/tenant_resolver.dart';
export 'src/services/upi_intent_builder.dart';

// ---------- Utilities ----------
export 'src/utils/firestore_helpers.dart';
export 'src/utils/format_inr.dart';
export 'src/utils/retry_with_backoff.dart';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/customer_app/lib/features/project/draft_controller.dart'; "'$i=1; Get-Content $p | ForEach-Object { if($i -ge 310 -and $i -le 325){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }; $p='"'apps/customer_app/lib/features/chat/chat_controller.dart'; "'$i=1; Get-Content $p | ForEach-Object { if($i -ge 274 -and $i -le 322){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 696ms:
 310:     state = AsyncData(DraftState(project: project, lineItems: items));
 311:   }
 312: 
 313:   Future<void> _updateDraftLineItems(
 314:     String projectId,
 315:     List<LineItem> items,
 316:   ) async {
 317:     final shopId = ref.read(shopIdProviderProvider).shopId;
 318:     final repo = ProjectRepo(
 319:       firestore: FirebaseFirestore.instance,
 320:       shopIdProvider: ShopIdProvider(shopId),
 321:     );
 322:     await repo.applyCustomerDraftLineItemPatch(projectId, items);
 323: 
 324:     final current = state.valueOrNull;
 325:     if (current != null && current.project != null) {
 274:       final shopId = ref.read(shopIdProviderProvider).shopId;
 275:       final authProvider = ref.read(authProviderInstanceProvider);
 276:       final user = authProvider.currentUser;
 277:       if (user == null) return;
 278: 
 279:       // Resolve skuName from local draft state for the confirmation message
 280:       // (best-effort â€” may be null if the item was removed concurrently).
 281:       final draftState = ref.read(draftControllerProvider).valueOrNull;
 282:       final skuName = draftState?.project?.lineItems
 283:           .where((i) => i.lineItemId == targetLineItemId)
 284:           .firstOrNull
 285:           ?.skuName;
 286: 
 287:       final repo = ProjectRepo(
 288:         firestore: FirebaseFirestore.instance,
 289:         shopIdProvider: ShopIdProvider(shopId),
 290:       );
 291: 
 292:       // Update the project via the typed repo method (transaction-backed).
 293:       var lineItemNotFound = false;
 294:       try {
 295:         await repo.applyCustomerPriceAcceptancePatch(
 296:           _projectId,
 297:           targetLineItemId,
 298:           proposedPrice,
 299:         );
 300:       } on ProjectRepoException catch (e) {
 301:         if (e.code == 'line-item-not-found') {
 302:           _log.warning(
 303:             'acceptPriceProposal: lineItemId=$targetLineItemId not found '
 304:             'in project=$_projectId â€” aborting',
 305:           );
 306:           lineItemNotFound = true;
 307:         } else {
 308:           rethrow;
 309:         }
 310:       }
 311: 
 312:       if (!lineItemNotFound) {
 313:         // Send system message confirming the acceptance (AC #6).
 314:         // CR #6: use locale-resolved string with INR formatting.
 315:         final sysMsgRef = FirebaseFirestore.instance
 316:             .collection('shops')
 317:             .doc(shopId)
 318:             .collection('chatThreads')
 319:             .doc(_projectId)
 320:             .collection('messages')
 321:             .doc();
 322:         await sysMsgRef.set({

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/customer_app/lib/features/chat/chat_controller.dart'; "'$i=1; Get-Content $p | ForEach-Object { if($i -ge 322 -and $i -le 340){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 684ms:
 322:         await sysMsgRef.set({
 323:           'messageId': sysMsgRef.id,
 324:           'shopId': shopId,
 325:           'threadId': _projectId,
 326:           'projectId': _projectId,
 327:           'authorUid': user.uid,
 328:           'authorRole': 'system',
 329:           'type': 'system',
 330:           'sentAt': FieldValue.serverTimestamp(),
 331:           // Hindi source-of-truth for system messages.
 332:           'textBody':
 333:               'â‚¹${formatInr(proposedPrice)} à¤ªà¤° ${skuName ?? ''} à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†',
 334:           'readByUids': <String>[],
 335:         });
 336:       }
 337: 
 338:       // Surface error to UI if the line item was removed while proposal
 339:       // was pending (race condition between shopkeeper and customer).
 340:       if (lineItemNotFound) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/lib/src/models/project.dart' -TotalCount 240" in C:\Alok\Business Projects\Almira-Project
 succeeded in 697ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 'packages/lib_core/test/repositories/project_repo_test.dart' -TotalCount 860 | Select-Object -Skip 760" in C:\Alok\Business Projects\Almira-Project
 succeeded in 818ms:
  // deleteDraft, applyCustomerPriceAcceptancePatch
  // ===========================================================================

  group('Phase 2 new methods', () {
    const customerUid = 'cust-phase2-uid';

    List<LineItem> _oneItem() => [
          LineItem(
            lineItemId: 'li-1',
            skuId: 'sku-1',
            skuName: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
            quantity: 2,
            unitPriceInr: 5000,
          ),
        ];

    // -------------------------------------------------------------------------
    // createDraft
    // -------------------------------------------------------------------------

    test('createDraft stores document with correct fields', () async {
      final id = await repo.createDraft(
        customerUid: customerUid,
        items: _oneItem(),
      );
      expect(id, isNotEmpty);

      final snap = await projectsCol.doc(id).get();
      expect(snap.exists, isTrue);
      final data = snap.data()!;
      expect(data['customerUid'], equals(customerUid));
      expect(data['state'], equals('draft'));
      expect(data['totalAmount'], equals(10000)); // 2 Ã— 5000
      expect(data['amountReceivedByShop'], equals(0));
      expect((data['lineItems'] as List).length, equals(1));
      expect(data['lineItemsCount'], equals(1));
    });

    // -------------------------------------------------------------------------
    // applyCustomerDraftLineItemPatch
    // -------------------------------------------------------------------------

    test(
        'applyCustomerDraftLineItemPatch updates lineItems and totalAmount on draft',
        () async {
      final id = await repo.createDraft(
        customerUid: customerUid,
        items: _oneItem(), // 1 item, totalAmount = 10000
      );
      // lineItemsCount == 1 after create.

      final twoItems = [
        LineItem(
          lineItemId: 'li-1',
          skuId: 'sku-1',
          skuName: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
          quantity: 2,
          unitPriceInr: 5000,
        ),
        LineItem(
          lineItemId: 'li-2',
          skuId: 'sku-2',
          skuName: 'à¤ªà¤²à¤‚à¤—',
          quantity: 1,
          unitPriceInr: 8000,
        ),
      ];
      await repo.applyCustomerDraftLineItemPatch(id, twoItems);

      final data = (await projectsCol.doc(id).get()).data()!;
      expect(data['lineItems'] as List, hasLength(2));
      expect(data['totalAmount'], equals(18000)); // 2Ã—5000 + 8000
      // lineItemsCount is NOT updated by the patch â€” remains at create-time value.
      expect(data['lineItemsCount'], equals(1));
    });

    test('applyCustomerDraftLineItemPatch throws on non-draft (committed)',
        () async {
      await projectsCol.doc('p-committed').set({
        'projectId': 'p-committed',
        'shopId': shopId,
        'state': 'committed',
        'lineItems': <dynamic>[],
      });
      expect(
        () => repo.applyCustomerDraftLineItemPatch('p-committed', _oneItem()),
        throwsA(isA<ProjectRepoException>()),
      );
    });

    test('applyCustomerDraftLineItemPatch throws on non-draft (paid)',
        () async {
      await projectsCol.doc('p-paid').set({
        'projectId': 'p-paid',
        'shopId': shopId,
        'state': 'paid',
        'lineItems': <dynamic>[],
      });
      expect(
        () => repo.applyCustomerDraftLineItemPatch('p-paid', _oneItem()),

codex
The patch introduces observable consistency regressions in draft metadata and price-acceptance chat confirmations. These can cause stale item counts, malformed confirmation messages, or accepted prices without their required system message.

Full review comments:

- [P2] Read skuName from the synced draft line items — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:282-285
  When a proposal targets an item added after the draft was created, `DraftState.project.lineItems` is stale because the draft controller updates only `DraftState.lineItems` on add/remove/update. The repo still accepts the server-side item, but this lookup returns null and persists a confirmation like `₹... पर  पक्का हुआ`; use the current `draftState.lineItems` or return the accepted `skuName` from the transaction.

- [P2] Keep lineItemsCount in sync on draft edits — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:322-322
  This delegates every non-create draft edit to `applyCustomerDraftLineItemPatch`, but that repo method updates only `lineItems` and `totalAmount`, leaving `lineItemsCount` at its create-time value. After a draft starts with one item and the customer adds/removes another, consumers that prefer the denormalized field, such as `CommsChannelWhatsApp.openConversation`, will show the wrong item count.

- [P2] Preserve atomicity of acceptance and confirmation message — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:322-322
  The project update now commits before the system chat message is written. If the app is killed or the message write fails after `applyCustomerPriceAcceptancePatch` succeeds, the price remains accepted with no confirmation message, whereas the previous transaction committed both writes together.
2026-05-04T20:17:41.679650Z ERROR codex_core::session: failed to record rollout items: thread 019df49f-d1f9-7c63-ad5b-c072d34de93d not found
2026-05-04T20:17:42.009338Z ERROR codex_core::session: failed to record rollout items: thread 019df49f-d0c0-7e71-bf1a-c54ccf8faa52 not found
The patch introduces observable consistency regressions in draft metadata and price-acceptance chat confirmations. These can cause stale item counts, malformed confirmation messages, or accepted prices without their required system message.

Full review comments:

- [P2] Read skuName from the synced draft line items — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:282-285
  When a proposal targets an item added after the draft was created, `DraftState.project.lineItems` is stale because the draft controller updates only `DraftState.lineItems` on add/remove/update. The repo still accepts the server-side item, but this lookup returns null and persists a confirmation like `₹... पर  पक्का हुआ`; use the current `draftState.lineItems` or return the accepted `skuName` from the transaction.

- [P2] Keep lineItemsCount in sync on draft edits — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:322-322
  This delegates every non-create draft edit to `applyCustomerDraftLineItemPatch`, but that repo method updates only `lineItems` and `totalAmount`, leaving `lineItemsCount` at its create-time value. After a draft starts with one item and the customer adds/removes another, consumers that prefer the denormalized field, such as `CommsChannelWhatsApp.openConversation`, will show the wrong item count.

- [P2] Preserve atomicity of acceptance and confirmation message — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:322-322
  The project update now commits before the system chat message is written. If the app is killed or the message write fails after `applyCustomerPriceAcceptancePatch` succeeds, the price remains accepted with no confirmation message, whereas the previous transaction committed both writes together.
