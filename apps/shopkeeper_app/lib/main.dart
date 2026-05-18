// =============================================================================
// shopkeeper_app/main.dart — entrypoint for Sunil-bhaiya's ops app.
//
// Same bootstrap sequence as customer_app/main.dart, except:
//   - shopId is resolved reactively from the operator's Firebase custom claim
//     (`token.shopId`) via [resolvedShopIdProvider]. The flagship shop is used
//     as the boot default until [OpsAuthController] authorizes the operator.
//   - Auth flow is Google Sign-In (AuthTier.googleOperator), NOT anonymous.
// =============================================================================

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'app.dart';
import 'firebase_env.dart';
import 'firebase_options_dev.dart';
import 'firebase_options_prod.dart';
import 'firebase_options_staging.dart';
import 'providers.dart';

Future<void> main() async {
  _configureLogging();

  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Refuse release/profile builds that didn't pick an explicit
      // FIREBASE_ENV (or that picked 'dev'). Must run BEFORE we touch any
      // FirebaseOptions class — otherwise a release build could resolve dev
      // credentials and call Firebase.initializeApp() before we noticed.
      assertFirebaseEnvAllowed();

      final FirebaseOptions firebaseOptions;
      switch (firebaseEnv) {
        case 'prod':
          firebaseOptions = ProdFirebaseOptions.currentPlatform;
          assertFirebaseEnvConfigured(firebaseOptions);
        case 'staging':
          firebaseOptions = StagingFirebaseOptions.currentPlatform;
          assertFirebaseEnvConfigured(firebaseOptions);
        case 'dev':
          firebaseOptions = DevFirebaseOptions.currentPlatform;
        default:
          throw StateError(
            'Unknown FIREBASE_ENV value: "$firebaseEnv". '
            'Must be one of: dev, staging, prod.',
          );
      }

      await FirebaseClient.initialize(
        options: firebaseOptions,
      );

      final remoteConfig = await RemoteConfigLoader.initialize();

      final authProvider = AuthProviderFactory.build(
        remoteConfig: remoteConfig,
        firebaseAuth: fb.FirebaseAuth.instance,
      );

      await Observability.initialize();

      // WS6.1 — per-shop Crashlytics key + Analytics property so shopkeeper
      // incidents are filterable by shop in the Firebase console.
      // Boot default: flagship shop. OpsAuthController overwrites these with
      // the real shopId from the operator's custom claim in _resolveOperator().
      await Observability.crashlytics
          .setCustomKey('shopId', ShopIdProvider.flagshipShopId);
      await Observability.analytics.setUserProperty(
        name: 'shopId',
        value: ShopIdProvider.flagshipShopId,
      );

      // PRD I6.3 — verify persisted session (same rationale as customer_app).
      // For ops users this means the bhaiya / son / munshi doesn't re-type
      // Google Sign-In every morning.
      await SessionBootstrap.verifyPersistedUser(
        authProvider: authProvider,
        analytics: Observability.analytics,
        crashlytics: Observability.crashlytics,
      );

      runApp(
        ProviderScope(
          overrides: [
            // Reactive shopId: resolvedShopIdProvider watches OpsAuthController
            // and returns the operator's custom-claim shopId once authorized,
            // falling back to the flagship shop during boot / pre-auth.
            shopIdProviderProvider.overrideWith((ref) {
              final shopId = ref.watch(resolvedShopIdProvider);
              return ShopIdProvider(shopId);
            }),
            shopkeeperAuthProviderInstance.overrideWithValue(authProvider),
          ],
          child: const ShopkeeperApp(),
        ),
      );
    },
    (error, stack) {
      Observability.crashlytics.recordError(error, stack, fatal: true);
    },
  );
}

void _configureLogging() {
  Logger.root.level = kDebugMode ? Level.ALL : Level.INFO;
  Logger.root.onRecord.listen((record) {
    if (kDebugMode) {
      debugPrint(
          '[${record.level.name}] ${record.loggerName}: ${record.message}');
    } else {
      Observability.crashlytics.log('${record.loggerName}: ${record.message}');
    }
  });
}

/// Provider override hook — main() overrides this with the concrete
/// AuthProvider resolved from Remote Config.
final shopkeeperAuthProviderInstance = Provider<AuthProvider>((ref) {
  throw UnimplementedError(
    'shopkeeperAuthProviderInstance must be overridden in main.dart',
  );
});

/// Singleton MediaStore for the shopkeeper app. Used by voice note recording,
/// golden hour photo capture, and greeting management screens. Avoids ad-hoc
/// MediaStoreCloudinaryFirebase construction per handoff §4 gotcha.
///
/// Injects the [killSwitchListenerProvider] probe so that catalog image and
/// voice note uploads are blocked within <5 s of the ops team flipping the
/// `cloudinary_uploads_blocked` or master `killSwitchActive` flag in
/// Firestore (PRD I6.7 AC #7 + SAD ADR-007).
final mediaStoreProvider = Provider<MediaStore>((ref) {
  final cloudName =
      FirebaseRemoteConfig.instance.getString(FeatureFlags.cloudinaryCloudName);
  final listener = ref.watch(killSwitchListenerProvider);
  return MediaStoreCloudinaryFirebase(
    firebaseStorage: FirebaseStorage.instance,
    cloudinaryCloudName: cloudName.isNotEmpty ? cloudName : 'yugma-dukaan-dev',
    isUploadKillSwitchActive: () => listener.isCloudinaryBlocked,
    // Codex r8 P2 #2 fix: voice-note paths (greeting / SKU intro /
    // presence absence / chat audio) now honour the master killSwitchActive
    // + firestoreWritesBlocked sub-flag, not just the Cloudinary probe.
    isFirestoreStorageKillSwitchActive: () => listener.isFirestoreBlocked,
  );
});
