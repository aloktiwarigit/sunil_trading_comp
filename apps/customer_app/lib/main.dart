// =============================================================================
// customer_app/main.dart — entrypoint for the customer app.
//
// Bootstrap sequence (order is load-bearing — do not reorder):
//   1. Flutter bindings
//   2. Firebase + App Check                           (FirebaseClient.initialize)
//   3. Remote Config (fetch + activate with defaults) (RemoteConfigLoader)
//   4. ShopId resolved from deep link / prefs / fallback (TenantResolver)
//   5. AuthProvider resolved from Remote Config flag  (AuthProviderFactory)
//      — shopId passed in so AuthProviderFirebase can tag per-shop SMS quota
//   6. Observability (Crashlytics + Analytics + Performance, runZonedGuarded)
//   6.1 Per-shop Crashlytics key + Analytics property (WS6)
//   7. runApp inside the same runZonedGuarded block
//   7.5 Start re-bind stream listener (WS1.5)
//
// See SAD §4 Flow 1 (first-time customer) for the user-facing behavior this
// bootstrap enables.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'app.dart';
import 'firebase_env.dart';
import 'firebase_options_dev.dart';
import 'firebase_options_prod.dart';

final _log = Logger('main');

Future<void> main() async {
  // Configure logging before anything else so bootstrap errors are visible.
  _configureLogging();

  // Everything runs inside runZonedGuarded so bindings + runApp share the
  // same zone (Flutter requirement since 3.24). Any async errors are caught
  // by Observability's PlatformDispatcher hook.
  await runZonedGuarded<Future<void>>(
    () async {
      // Step 1 — Flutter bindings (MUST be in same zone as runApp)
      WidgetsFlutterBinding.ensureInitialized();

      assertFirebaseEnvAllowed();
      final FirebaseOptions firebaseOptions;
      switch (firebaseEnv) {
        case 'prod':
          firebaseOptions = ProdFirebaseOptions.currentPlatform;
          assertFirebaseEnvConfigured(firebaseOptions);
        case 'dev':
          firebaseOptions = DevFirebaseOptions.currentPlatform;
        default:
          throw StateError(
            'Unknown FIREBASE_ENV value: "$firebaseEnv". '
            'Customer app supports dev and prod.',
          );
      }
      // Step 2 — Firebase + App Check
      await FirebaseClient.initialize(
        options: firebaseOptions,
      );

      // Step 3 — Remote Config
      final remoteConfig = await RemoteConfigLoader.initialize();

      // Step 4 — ShopId resolution (WS1): deep link → prefs → flagship fallback.
      // Moved before AuthProvider so the shopId can be passed into the auth
      // adapter for per-shop SMS quota tracking (WS6.2).
      final shopId = await TenantResolver.resolveShopId();
      _log.info('Resolved shopId=$shopId');

      final killSwitchListener = KillSwitchListener(
        firestore: FirebaseFirestore.instance,
        shopId: shopId,
      );
      await killSwitchListener.start();
      await killSwitchListener.firstSnapshot.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          _log.warning(
            'featureFlags/runtime warmup timed out for shop=$shopId; '
            'using safe defaults until the listener emits',
          );
        },
      );

      // Step 5 — AuthProvider resolution
      final authProvider = AuthProviderFactory.build(
        remoteConfig: remoteConfig,
        firebaseAuth: fb.FirebaseAuth.instance,
        shopId: shopId,
        authProviderStrategyOverride: killSwitchListener.authProviderStrategy,
      );

      // Step 6 — Observability
      await Observability.initialize();

      // Step 6.1 — WS6: tag crash reports + analytics session with the
      // resolved shopId so shop #2 incidents can be isolated in the dashboard.
      await Observability.crashlytics.setCustomKey('shopId', shopId);
      await Observability.analytics
          .setUserProperty(name: 'shopId', value: shopId);

      // Step 6.5 — PRD I6.3: verify persisted session from refresh token.
      await SessionBootstrap.verifyPersistedUser(
        authProvider: authProvider,
        analytics: Observability.analytics,
        crashlytics: Observability.crashlytics,
      );

      // Step 7 — Run the app inside a ProviderScope with the resolved
      // shopId + authProvider overridden.
      runApp(
        ProviderScope(
          overrides: [
            shopIdProviderProvider.overrideWithValue(
              ShopIdProvider(shopId),
            ),
            killSwitchListenerProvider.overrideWith((ref) {
              ref.onDispose(() {
                unawaited(killSwitchListener.dispose());
              });
              return killSwitchListener;
            }),
            authProviderInstanceProvider.overrideWith((ref) {
              final runtimeFlags =
                  ref.watch(runtimeFeatureFlagsProvider).valueOrNull ??
                      ref.watch(killSwitchListenerProvider).current;
              return AuthProviderFactory.build(
                remoteConfig: remoteConfig,
                firebaseAuth: fb.FirebaseAuth.instance,
                shopId: shopId,
                authProviderStrategyOverride: runtimeFlags.authProviderStrategy,
              );
            }),
          ],
          child: const CustomerApp(),
        ),
      );

      // Step 7.5 — WS1.5: listen for deep-link re-bind while app is running.
      // Dialog is deferred to a follow-up story; for now log + persist only.
      TenantResolver.uriLinkStream.listen((uri) {
        final newShopId = TenantResolver.parseTenantSlug(uri);
        if (newShopId != null && newShopId != shopId) {
          _log.info('shop re-bind requested: $newShopId (current=$shopId)');
          unawaited(TenantResolver.persistShopId(newShopId));
        }
      });
    },
    (error, stack) {
      Observability.crashlytics.recordError(error, stack, fatal: true);
    },
  );
}

void _configureLogging() {
  Logger.root.level = kDebugMode ? Level.ALL : Level.INFO;
  Logger.root.onRecord.listen((record) {
    // Pretty-print in debug; JSON-ish in release for Crashlytics log capture.
    if (kDebugMode) {
      debugPrint(
          '[${record.level.name}] ${record.loggerName}: ${record.message}');
    } else {
      Observability.crashlytics.log('${record.loggerName}: ${record.message}');
    }
  });
}

/// Provider override hook — main() overrides this with the concrete
/// AuthProvider resolved from Remote Config. Feature code consumes it via
/// `ref.watch(authProviderInstanceProvider)`.
final authProviderInstanceProvider = Provider<AuthProvider>((ref) {
  throw UnimplementedError(
    'authProviderInstanceProvider must be overridden in main.dart',
  );
});

/// Runtime kill-switch listener scoped to the resolved customer shop.
final killSwitchListenerProvider = Provider<KillSwitchListener>((ref) {
  final shopId = ref.watch(shopIdProviderProvider).shopId;
  final listener = KillSwitchListener(
    firestore: FirebaseFirestore.instance,
    shopId: shopId,
  );
  unawaited(listener.start());
  ref.onDispose(() {
    unawaited(listener.dispose());
  });
  return listener;
});

/// Latest runtime feature flags. Use [KillSwitchListener.current] as the
/// synchronous fallback before the first stream event reaches Riverpod.
final runtimeFeatureFlagsProvider = StreamProvider<RuntimeFeatureFlags>((ref) {
  try {
    final listener = ref.watch(killSwitchListenerProvider);
    return listener.stream;
  } on FirebaseException catch (e) {
    if (e.code == 'no-app') {
      return Stream<RuntimeFeatureFlags>.value(
        RuntimeFeatureFlags.safeDefaults,
      );
    }
    rethrow;
  }
});
