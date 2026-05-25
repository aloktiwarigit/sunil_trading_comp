// =============================================================================
// AuthController — Riverpod AsyncNotifier for the shopkeeper ops app.
//
// Flow: Google sign-in --> load Operator doc --> determine role --> signal
// ready or unauthorized per S4.1 ACs #1-6.
//
// Edge cases:
//   - No network: cached operator doc allows offline read-only access
//   - Operator doc deleted while signed in: permission-denied
//   - Multiple Google accounts: standard account picker via AuthProvider
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../main.dart';

/// The resolved auth state for the ops app.
enum OpsAuthStatus {
  /// Not yet determined — splash screen should be showing.
  loading,

  /// No Google session — show the sign-in screen.
  signedOut,

  /// Google session exists but no operator doc found.
  unauthorized,

  /// Operator doc found and valid — grant scoped access.
  authorized,

  /// Operator doc was deleted while signed in.
  permissionRevoked,
}

/// Holds the operator's resolved state after sign-in.
class OpsAuthState {
  const OpsAuthState({
    required this.status,
    this.user,
    this.operator,
    this.shopId, // from custom claim; null until authorized
  });

  final OpsAuthStatus status;
  final AppUser? user;
  final Operator? operator;

  /// Real shopId from the operator's Firebase custom claim (`token.shopId`).
  /// Null until the operator is authorized. Falls back to the flagship shop
  /// in [resolvedShopIdProvider] when null.
  final String? shopId;

  /// Factory for the initial loading state.
  static const loading = OpsAuthState(status: OpsAuthStatus.loading);

  /// Factory for signed-out state.
  static const signedOut = OpsAuthState(status: OpsAuthStatus.signedOut);
}

/// Auth controller provider for the ops app.
final opsAuthControllerProvider =
    AsyncNotifierProvider<OpsAuthController, OpsAuthState>(
  OpsAuthController.new,
);

/// The ops auth controller. Manages:
/// 1. Google sign-in via AuthProvider
/// 2. Operator doc lookup via OperatorRepo
/// 3. Reactive operator doc watching (deletion detection)
/// 4. Sign-out with local storage cleanup
class OpsAuthController extends AsyncNotifier<OpsAuthState> {
  static final Logger _log = Logger('OpsAuthController');

  StreamSubscription<Operator?>? _operatorWatchSub;

  @override
  Future<OpsAuthState> build() async {
    // Clean up operator watch when provider is disposed.
    ref.onDispose(() {
      _operatorWatchSub?.cancel();
    });

    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final currentUser = authProvider.currentUser;

    if (currentUser == null ||
        currentUser.tier == AuthTier.signedOut ||
        currentUser.isAnonymous) {
      return OpsAuthState.signedOut;
    }

    // User has a persisted Google session — check operator doc.
    return _resolveOperator(currentUser);
  }

  /// Trigger the Google sign-in flow and resolve operator status.
  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final authProvider = ref.read(shopkeeperAuthProviderInstance);
      final user = await authProvider.signInWithGoogle();
      return _resolveOperator(user);
    });
  }

  /// Sign out: cancel watches, clear local storage, reset state.
  Future<void> signOut() async {
    _operatorWatchSub?.cancel();
    _operatorWatchSub = null;

    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    await authProvider.signOut();

    // Clear any cached operator/task data from local storage.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    state = const AsyncValue.data(OpsAuthState.signedOut);
  }

  /// Look up the operator doc and start watching for live changes.
  /// Role is resolved from ID-token claims (matching Firestore rule layer);
  /// the Operator doc provides displayName, email, joinedAt, permissions.
  ///
  /// Tenant-correctness contract (multi-shop):
  ///   1. We fetch the operator's custom claims BEFORE building OperatorRepo.
  ///   2. A missing `shopId` claim is treated as **unauthorized** — we DO
  ///      NOT silently fall back to `ShopIdProvider.flagshipShopId` for the
  ///      operator lookup. The flagship default is only safe for boot /
  ///      pre-auth UI placeholders; using it to *authorize* a signed-in
  ///      operator against the flagship shop's data is a cross-tenant leak
  ///      (any Google-signed user whose claim has not been issued yet
  ///      would resolve against `aarav-living-furniture`).
  ///   3. We build OperatorRepo with the **claimed** shopId so reads land
  ///      in the operator's actual tenant, not the flagship.
  ///   4. Observability tags are only updated AFTER a real shopId is
  ///      resolved — they must never log flagship for a foreign operator.
  Future<OpsAuthState> _resolveOperator(AppUser user) async {
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final firestore = FirebaseFirestore.instance;

    // Force-refresh claims so a freshly provisioned operator (claims set
    // server-side moments ago by signupNewOperator) sees them on this turn.
    var claims = await authProvider
        .getTokenClaims(forceRefresh: true)
        .timeout(const Duration(seconds: 10));
    var claimedShopId = claims['shopId'] as String?;

    if (claimedShopId == null || claimedShopId.isEmpty) {
      // No shopId claim yet. Two possibilities:
      //   (a) A bhaiya invited this Google email — the pending invite doc
      //       exists, but the user just signed in for the first time so
      //       signupNewOperator hasn't run yet. Calling the callable here
      //       promotes the pending invite to a real operator doc and
      //       issues the {shopId, role} custom claim.
      //   (b) This is a stranger / un-invited Google account. The function
      //       returns { provisioned: false, reason: 'no_invite' } and we
      //       surface unauthorized — exactly the same outcome as if the
      //       function did not exist.
      // Either way the rule layer would (correctly) deny reads under any
      // shop's operators collection — we DO NOT silently probe the
      // flagship shop. Observability tags are intentionally NOT updated
      // until a real shopId is resolved.
      _log.warning(
        'token claim "shopId" missing/empty for uid=${user.uid} — '
        'attempting signupNewOperator self-provisioning',
      );

      final didProvision = await _attemptSelfProvisioning(user);
      if (!didProvision) {
        return OpsAuthState(
          status: OpsAuthStatus.unauthorized,
          user: user,
        );
      }

      // Force-refresh again so the freshly-issued custom claims land on
      // the local token. Without the refresh, the next getIdToken() call
      // would still return the pre-provisioning token.
      claims = await authProvider
          .getTokenClaims(forceRefresh: true)
          .timeout(const Duration(seconds: 10));
      claimedShopId = claims['shopId'] as String?;
      if (claimedShopId == null || claimedShopId.isEmpty) {
        // The callable claimed success but the refresh did not pick up
        // the claim. Surface unauthorized so the user can sign out + back
        // in to force a full token mint.
        _log.warning(
          'self-provisioning succeeded but shopId claim still missing '
          'on refreshed token — sign out and back in to refresh',
        );
        return OpsAuthState(
          status: OpsAuthStatus.unauthorized,
          user: user,
        );
      }
    }

    // Both branches above exit (return) when claimedShopId is still null/empty,
    // so flow analysis has already promoted it to non-null. The local copy
    // gives every site below a clearly non-nullable name to use.
    final resolvedShopId = claimedShopId;

    _log.info('shopId claim resolved: "$resolvedShopId" for uid=${user.uid}');

    // Resolve role from claims — this is what Firestore security rules see.
    final roleStr = claims['role'] as String? ?? '';
    final role = OperatorRole.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () {
        _log.warning(
          'token claim "role" missing or unrecognised '
          '(got: "$roleStr") for uid=${user.uid} — falling back to beta',
        );
        return OperatorRole.beta;
      },
    );

    // Build OperatorRepo against the CLAIMED shopId — never the flagship
    // default. This is the tenant-correctness fix: an operator of shop_2
    // must look up their doc under /shops/shop_2/operators/{uid}, not
    // /shops/<flagship>/operators/{uid}.
    final operatorRepo = OperatorRepo(
      firestore: firestore,
      shopIdProvider: ShopIdProvider(resolvedShopId),
    );

    // Update observability tags with the definitive shopId. Deliberately
    // performed AFTER the claim check so a no-claim Google user never
    // leaves flagship-tagged crash reports behind.
    unawaited(
      Observability.crashlytics.setCustomKey('shopId', resolvedShopId),
    );
    unawaited(
      Observability.analytics.setUserProperty(
        name: 'shopId',
        value: resolvedShopId,
      ),
    );

    try {
      var op = await operatorRepo.getByUid(user.uid);
      // Effective claim-derived values that may be replaced by the recovery
      // branch below. Initialized from the pre-recovery resolution; if
      // signupNewOperator reissues claims with different shopId/role, the
      // recovery branch rebinds these to the new values.
      var effectiveShopId = resolvedShopId;
      var effectiveRole = role;
      var effectiveRepo = operatorRepo;

      // Codex r7 finding #3: claim-set-but-doc-missing recovery.
      //
      // The codex-r4 fix on the server side moved setCustomUserClaims BEFORE
      // the Firestore batch commit. If the batch fails transiently, the user
      // is left with valid {shopId, role} claims but no
      // /shops/{shopId}/operators/{uid} doc. Without this recovery branch,
      // the next sign-in resolves the claims, looks up the doc here, finds
      // null, and returns `unauthorized` permanently — the server-side
      // signupNewOperator recovery branch is never reached because we only
      // call it when shopId claim is missing.
      //
      // Trigger self-provisioning once for this case. The callable's
      // idempotency check (r6) verifies whether the doc actually exists at
      // the claimed path; if claim+doc both present it returns
      // alreadyProvisioned (no-op), otherwise it re-runs the batch using
      // the same pending-invite query.
      //
      // Codex r8 finding #3: after a recovery, the refreshed token may
      // carry a different shopId/role than the pre-recovery claim (a
      // bhaiya may have re-issued the invite under a different shop or
      // role between the partial commit and this sign-in). Re-read the
      // claims and rebuild OperatorRepo + role against the NEW values
      // before declaring authorization.
      if (op == null) {
        _log.warning(
          'operator doc missing despite shopId claim — '
          'attempting signupNewOperator recovery for uid=${user.uid} '
          'shopId=$resolvedShopId',
        );
        final didRecover = await _attemptSelfProvisioning(user);
        if (didRecover) {
          // Force-refresh and rebind to the post-recovery claims.
          final recoveredClaims = await authProvider
              .getTokenClaims(forceRefresh: true)
              .timeout(const Duration(seconds: 10));
          final recoveredShopId = (recoveredClaims['shopId'] as String?) ?? '';
          final recoveredRoleStr = (recoveredClaims['role'] as String?) ?? '';
          if (recoveredShopId.isEmpty) {
            _log.warning(
              'recovery succeeded but refreshed token still missing shopId — '
              'returning unauthorized (sign out + back in to refresh)',
            );
            return OpsAuthState(
              status: OpsAuthStatus.unauthorized,
              user: user,
            );
          }
          effectiveShopId = recoveredShopId;
          effectiveRole = OperatorRole.values.firstWhere(
            (r) => r.name == recoveredRoleStr,
            orElse: () => OperatorRole.beta,
          );
          effectiveRepo = OperatorRepo(
            firestore: firestore,
            shopIdProvider: ShopIdProvider(effectiveShopId),
          );
          // Refresh observability tags if the recovered shopId differs.
          if (effectiveShopId != resolvedShopId) {
            unawaited(Observability.crashlytics
                .setCustomKey('shopId', effectiveShopId));
            unawaited(Observability.analytics.setUserProperty(
              name: 'shopId',
              value: effectiveShopId,
            ));
          }
          op = await effectiveRepo.getByUid(user.uid);
        }
      }

      if (op == null) {
        _log.info('operator doc not found for uid=${user.uid} — unauthorized');
        return OpsAuthState(
          status: OpsAuthStatus.unauthorized,
          user: user,
        );
      }

      _log.info(
        'operator resolved: uid=${user.uid} role=${effectiveRole.name} '
        'shopId=$effectiveShopId (from claims)',
      );

      // Touch lastActiveAt for burnout telemetry (non-blocking).
      unawaited(effectiveRepo.touchLastActive(user.uid));

      // Start watching the operator doc for live deletions / role changes.
      // MUST use effectiveRepo (post-recovery scope) so the watch points at
      // the same tenant we just read from.
      _startOperatorWatch(effectiveRepo, user.uid);

      return OpsAuthState(
        status: OpsAuthStatus.authorized,
        user: user,
        // Role from refreshed token claims; rest (displayName, email,
        // joinedAt, permissions) from the Operator doc.
        operator: op.copyWith(role: effectiveRole),
        // Real shopId from the refreshed custom claim — resolvedShopIdProvider
        // will propagate this to every downstream repo and provider.
        shopId: effectiveShopId,
      );
    } on OperatorRepoException catch (e) {
      if (e.code == 'permission-denied') {
        return OpsAuthState(
          status: OpsAuthStatus.permissionRevoked,
          user: user,
        );
      }
      rethrow;
    }
  }

  /// Call the `signupNewOperator` Cloud Function once to see if this
  /// Google-signed user matches a pending invite a bhaiya already wrote.
  /// Returns true when a fresh claim was issued (caller must refresh the
  /// token), false otherwise.
  ///
  /// Failure modes are all swallowed and treated as "no provisioning" —
  /// the user lands on the unauthorized banner. We never throw out of
  /// this method because (a) the controller has already moved into the
  /// "resolving" state and an unhandled exception there would surface as
  /// a crash, and (b) "no invite" is a legitimate, common outcome (any
  /// Google user can attempt to sign in).
  ///
  /// Network failures are logged but not retried — the user can pull
  /// down the sign-in screen to retry, or sign out + back in.
  Future<bool> _attemptSelfProvisioning(AppUser user) async {
    try {
      final functions = FirebaseFunctions.instanceFor(region: 'asia-south1');
      final callable = functions.httpsCallable('signupNewOperator');
      final result = await callable
          .call<Map<String, dynamic>>(<String, dynamic>{}).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw TimeoutException(
          'signupNewOperator did not respond within 15 s',
        ),
      );
      final data = Map<String, dynamic>.from(result.data);
      final provisioned = data['provisioned'] == true;
      final alreadyProvisioned = data['alreadyProvisioned'] == true;
      if (provisioned || alreadyProvisioned) {
        _log.info(
          'signupNewOperator succeeded for uid=${user.uid}: '
          'shopId=${data['shopId']} role=${data['role']} '
          'reissued=${data['reissued'] == true}',
        );
        return true;
      }
      _log.info(
        'signupNewOperator returned no_invite for uid=${user.uid} — '
        'this Google account has not been invited',
      );
      return false;
    } on FirebaseFunctionsException catch (e) {
      _log.warning(
        'signupNewOperator threw FirebaseFunctionsException: '
        '${e.code} ${e.message}',
      );
      return false;
    } on Object catch (e, st) {
      _log.warning('signupNewOperator failed: $e\n$st');
      return false;
    }
  }

  /// Watch the operator doc for live deletions. If the doc disappears
  /// while the user is signed in, transition to permissionRevoked.
  void _startOperatorWatch(OperatorRepo repo, String uid) {
    _operatorWatchSub?.cancel();
    _operatorWatchSub = repo.watchByUid(uid).listen(
      (op) {
        if (op == null) {
          _log.warning('operator doc deleted for uid=$uid — revoking access');
          state = AsyncValue.data(
            OpsAuthState(
              status: OpsAuthStatus.permissionRevoked,
              user: state.value?.user,
            ),
          );
        }
      },
      onError: (Object error) {
        _log.warning('operator watch error for uid=$uid: $error');
        if (error is FirebaseException && error.code == 'permission-denied') {
          state = AsyncValue.data(
            OpsAuthState(
              status: OpsAuthStatus.permissionRevoked,
              user: state.value?.user,
            ),
          );
        }
      },
    );
  }
}
