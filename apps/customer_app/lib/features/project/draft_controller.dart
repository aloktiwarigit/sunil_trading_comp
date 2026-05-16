// =============================================================================
// DraftController — Riverpod controller managing project draft state +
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

    // Query for the customer's active pre-commit project.
    //
    // A project moves from draft -> negotiating when the customer accepts a
    // shopkeeper price proposal. It is still the customer's active "My List"
    // and can be committed, but Firestore rules no longer allow line-item
    // edits at that stage.
    debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
    late final QuerySnapshot<Map<String, dynamic>> query;
    try {
      query = await firestore
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .where('customerUid', isEqualTo: user.uid)
          .where('state', whereIn: ['draft', 'negotiating'])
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
  /// C3.2 Edge #1: optimistic UI — state updates before Firestore write.
  Future<bool> addSku(InventorySku sku) async {
    final current = await _currentOrBuild();

    // After a price proposal is accepted the active project is negotiating.
    // Customers can review and commit it, but cannot add new line items until
    // an operator reverts it to draft.
    if (current.project != null &&
        current.project!.state != ProjectState.draft) {
      return false;
    }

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
    if (current.project!.state != ProjectState.draft) return;

    final updatedItems =
        current.lineItems.where((i) => i.lineItemId != lineItemId).toList();

    if (updatedItems.isEmpty) {
      // AC #5 — last item removed: delete entire Project document.
      // CR #4: delete first, then reset state. If delete fails, state
      // stays intact so the user doesn't end up with an orphaned project.
      try {
        await _deleteProject(current.project!.projectId);
        state = const AsyncData(DraftState(project: null, lineItems: []));
      } catch (_) {
        // Delete failed — restore the original state so the user can retry.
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
    if (current.project!.state != ProjectState.draft) return;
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
    if (current.project != null &&
        current.project!.state != ProjectState.draft) {
      return;
    }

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

  Future<DraftState> _currentOrBuild() async {
    final current = state.valueOrNull;
    if (current != null) return current;

    final loaded = await build();
    state = AsyncData(loaded);
    return loaded;
  }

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

  /// Normalize Firestore Timestamp → ISO8601 string for Freezed fromJson.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}
