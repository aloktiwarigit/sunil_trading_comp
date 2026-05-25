// =============================================================================
// CommitController — Riverpod controller managing the C3.4 commit flow.
//
// State machine: idle → enteringPhone → committing →
//                committed | error
//
// Per C3.4:
//   AC #1: Prominent commit button when state is draft/negotiating
//   AC #2: capture contact phone when the signed-in user has none
//   AC #3: Firestore transaction with Triple Zero invariant
//   AC #5: Post-commit confirmation → payment CTA
//
// Per Standing Rule 11: uses ProjectCustomerCommitPatch (typed cross-
// partition exception, same pattern as ProjectCustomerCancelPatch).
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';

/// Stages of the commit flow.
enum CommitFlowStage {
  /// Ready to start — the commit button is visible.
  idle,

  /// Customer is entering their delivery contact phone number.
  enteringPhone,

  /// Contact phone captured, now writing the commit transaction.
  committing,

  /// Commit succeeded — show confirmation + payment CTA.
  committed,

  /// Something failed — the customer can retry.
  error,
}

/// Immutable state for the commit flow.
class CommitFlowState {
  const CommitFlowState({
    required this.stage,
    this.phoneE164,
    this.errorMessage,
    this.committedProject,
  });

  /// Current stage of the flow.
  final CommitFlowStage stage;

  /// Phone number the customer entered (E.164).
  final String? phoneE164;

  /// Human-readable error for the UI.
  final String? errorMessage;

  /// The committed Project snapshot (post-commit read).
  final Project? committedProject;
}

/// Provider for the commit controller, scoped to a specific project.
final commitControllerProvider =
    AsyncNotifierProvider.family<CommitController, CommitFlowState, String>(
  CommitController.new,
);

class CommitController extends FamilyAsyncNotifier<CommitFlowState, String> {
  static final Logger _log = Logger('CommitController');

  @override
  Future<CommitFlowState> build(String arg) async {
    return const CommitFlowState(stage: CommitFlowStage.idle);
  }

  String get _projectId => arg;

  RuntimeFeatureFlags get _runtimeFlags {
    try {
      final asyncFlags = ref.read(runtimeFeatureFlagsProvider).valueOrNull;
      return asyncFlags ?? ref.read(killSwitchListenerProvider).current;
    } on FirebaseException catch (e) {
      if (e.code == 'no-app') {
        return RuntimeFeatureFlags.safeDefaults;
      }
      rethrow;
    }
  }

  /// Start the commit flow. If the signed-in customer does not have a contact
  /// phone on auth/customer profile, ask for one without sending OTP.
  Future<void> startCommit() async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'Not signed in',
      ));
      return;
    }

    final runtimeFlags = _runtimeFlags;
    if (runtimeFlags.killSwitchActive || runtimeFlags.firestoreWritesBlocked) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'commitTemporarilyUnavailable',
      ));
      return;
    }

    final existingPhone = await _resolveContactPhone(user);
    if (existingPhone == null) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.enteringPhone,
      ));
    } else {
      await _executeCommit(
        customerPhone: existingPhone,
        customerDisplayName: user.displayName,
      );
    }
  }

  Future<String?> _resolveContactPhone(AppUser user) async {
    final authPhone = user.phoneNumber?.trim();
    if (authPhone != null && authPhone.isNotEmpty) return authPhone;

    try {
      final shopId = ref.read(shopIdProviderProvider).shopId;
      final customerRepo = CustomerRepo(
        firestore: FirebaseFirestore.instance,
        shopIdProvider: ShopIdProvider(shopId),
      );
      final customer = await customerRepo.getByUid(user.uid);
      final storedPhone = customer?.phoneNumber?.trim();
      if (storedPhone != null && storedPhone.isNotEmpty) {
        return storedPhone;
      }
    } on FirebaseException catch (e) {
      _log.warning('contact phone lookup skipped: $e');
    }

    return null;
  }

  /// Customer entered a delivery contact phone. Save it as an unverified
  /// contact number where rules allow, then commit the order. No OTP is sent.
  Future<void> submitPhoneAndCommit(String phoneE164) async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'Not signed in',
        phoneE164: phoneE164,
      ));
      return;
    }

    state = AsyncData(CommitFlowState(
      stage: CommitFlowStage.committing,
      phoneE164: phoneE164,
    ));

    await _recordContactPhoneBestEffort(user.uid, phoneE164);
    await _executeCommit(
      customerPhone: phoneE164,
      customerDisplayName: user.displayName,
    );
  }

  Future<void> _recordContactPhoneBestEffort(
    String uid,
    String phoneE164,
  ) async {
    try {
      final shopId = ref.read(shopIdProviderProvider).shopId;
      final customerRepo = CustomerRepo(
        firestore: FirebaseFirestore.instance,
        shopIdProvider: ShopIdProvider(shopId),
      );
      await customerRepo.recordContactPhone(uid, phoneE164);
    } on Exception catch (e) {
      _log.warning('contact phone profile save skipped: $e');
    }
  }

  /// Execute the Firestore commit transaction via ProjectRepo.
  Future<void> _executeCommit({
    String? customerPhone,
    String? customerDisplayName,
  }) async {
    final current = state.valueOrNull;
    final runtimeFlags = _runtimeFlags;
    if (runtimeFlags.killSwitchActive || runtimeFlags.firestoreWritesBlocked) {
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'commitTemporarilyUnavailable',
        phoneE164: current?.phoneE164 ?? customerPhone,
      ));
      return;
    }

    state = AsyncData(CommitFlowState(
      stage: CommitFlowStage.committing,
      phoneE164: current?.phoneE164 ?? customerPhone,
    ));

    if (isLocalDraftProjectId(_projectId)) {
      final draftState = ref.read(draftControllerProvider).valueOrNull;
      final draftProject = draftState?.project;
      if (draftProject == null || draftProject.projectId != _projectId) {
        state = AsyncData(CommitFlowState(
          stage: CommitFlowStage.error,
          errorMessage: 'unknown',
          phoneE164: current?.phoneE164 ?? customerPhone,
        ));
        return;
      }

      final committed = draftProject.copyWith(
        state: ProjectState.committed,
        totalAmount: draftProject.totalAmount == 0
            ? draftProject.lineItems.fold<int>(
                0,
                (sum, item) => sum + item.lineTotalInr,
              )
            : draftProject.totalAmount,
        customerPhone: customerPhone,
        customerDisplayName: customerDisplayName,
        committedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await persistLocalDemoOrder(committed);
      ref.read(localDemoOrderProvider.notifier).state = committed;
      _log.info('local demo project committed: $_projectId');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.committed,
        phoneE164: customerPhone,
        committedProject: committed,
      ));
      return;
    }

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final projectRepo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    try {
      await projectRepo.applyCustomerCommitPatch(
        _projectId,
        ProjectCustomerCommitPatch(
          customerPhone: customerPhone,
          customerDisplayName: customerDisplayName,
        ),
      );

      // Read the committed project for the confirmation screen.
      // If this read fails, the commit still succeeded — show confirmation
      // with whatever data we have.
      Project? committed;
      try {
        committed = await projectRepo.getById(_projectId);
      } on Exception catch (e) {
        _log.warning('post-commit read failed (commit succeeded): $e');
      }

      _log.info('project committed: $_projectId');

      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.committed,
        phoneE164: customerPhone,
        committedProject: committed,
      ));
    } on ProjectRepoException catch (e) {
      _log.warning('commit transaction failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: e.message,
        phoneE164: customerPhone,
      ));
    } on Exception catch (e) {
      _log.warning('commit failed (network/unknown): $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'unknown',
        phoneE164: customerPhone,
      ));
    }
  }

  /// Reset to idle so the customer can retry.
  void retry() {
    state = const AsyncData(CommitFlowState(stage: CommitFlowStage.idle));
  }
}
