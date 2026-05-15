// =============================================================================
// providers.dart — app-level Riverpod providers for the shopkeeper app.
//
// Kept in a separate file from main.dart so that auth_controller.dart can
// import main.dart (for shopkeeperAuthProviderInstance) without creating a
// circular dependency — auth_controller ← main, main ← providers,
// providers ← auth_controller.
// =============================================================================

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
/// Starts watching as soon as [resolvedShopIdProvider] emits a shopId.
/// Uses [RuntimeFeatureFlags.safeDefaults] (all flags off → fail-open) until
/// the first snapshot arrives, so adapter probes called during app startup
/// are safe.
///
/// Automatically disposes the Firestore subscription when the provider is
/// no longer watched (e.g., on full app shutdown).
final killSwitchListenerProvider = Provider<KillSwitchListener>((ref) {
  final shopId = ref.watch(resolvedShopIdProvider);
  final listener = KillSwitchListener(
    firestore: FirebaseFirestore.instance,
    shopId: shopId,
  );
  // Start the listener. Fire-and-forget — errors are logged internally with
  // fail-open posture (see KillSwitchListener class doc comment).
  listener.start();
  ref.onDispose(() => listener.dispose());
  return listener;
});
