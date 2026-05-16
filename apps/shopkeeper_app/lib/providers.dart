// =============================================================================
// providers.dart — app-level Riverpod providers for the shopkeeper app.
//
// Kept in a separate file from main.dart so that auth_controller.dart can
// import main.dart (for shopkeeperAuthProviderInstance) without creating a
// circular dependency — auth_controller ← main, main ← providers,
// providers ← auth_controller.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'features/auth/auth_controller.dart';

/// Reactive shopId provider — resolves to the operator's real shopId claim
/// once authorized, falling back to the flagship shop during boot / pre-auth.
///
/// This is what [shopIdProviderProvider] is overridden with in [main.dart].
/// Because it watches [opsAuthControllerProvider], any update to the auth
/// state (sign-in, token refresh) automatically propagates the correct
/// shopId to every downstream provider and repository.
final resolvedShopIdProvider = Provider<String>((ref) {
  final authState = ref.watch(opsAuthControllerProvider).valueOrNull;
  if (authState?.status == OpsAuthStatus.authorized &&
      authState?.shopId != null) {
    return authState!.shopId!;
  }
  // Boot default / pre-auth / operator without a provisioned claim.
  return ShopIdProvider.flagshipShopId;
});

/// KillSwitch listener scoped to the current operator's shop.
///
/// Watches `/shops/{shopId}/featureFlags/runtime` via Firestore onSnapshot
/// for <5 s flag propagation per PRD I6.7 AC #7 + SAD ADR-007.
///
/// Automatically disposes the Firestore subscription when the provider is
/// no longer watched (e.g., on full app shutdown).
///
/// Callers that need probes to reflect actual server state should either:
///   (a) wait until [KillSwitchListener.firstSnapshot] completes, or
///   (b) rely on [HomeDashboard] eagerly watching this provider so the first
///       snapshot arrives before the operator reaches any write surface.
///
/// The [_killSwitchWarmupProvider] below awaits the first snapshot with a
/// timeout so the kill-switch state is definitely server-sourced before any
/// write probe is consulted.
final killSwitchListenerProvider = Provider<KillSwitchListener>((ref) {
  final shopId = ref.watch(resolvedShopIdProvider);
  final listener = KillSwitchListener(
    firestore: FirebaseFirestore.instance,
    shopId: shopId,
  );
  unawaited(listener.start());
  ref.onDispose(() => listener.dispose());
  return listener;
});

/// Awaits the first Firestore snapshot from the kill-switch listener so that
/// probes read by [mediaStoreProvider] and chat write guards reflect the real
/// server flag state (not safeDefaults). Resolves after the first snapshot or
/// after a 3 s timeout (fail-open posture: if Firestore is unreachable, the
/// kill switch is assumed off, same as the KillSwitchListener default).
///
/// [HomeDashboard] watches this provider eagerly so the warmup is complete
/// before the operator can navigate to any write surface.
final killSwitchWarmupProvider = FutureProvider<void>((ref) async {
  final listener = ref.watch(killSwitchListenerProvider);
  await listener.firstSnapshot.timeout(
    const Duration(seconds: 3),
    onTimeout: () {/* fail-open: treat safeDefaults as server state */},
  );
});
