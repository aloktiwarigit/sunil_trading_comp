// Staging environment Firebase options — generated 2026-05-15.
// Project: yugma-dukaan-staging (939619699554)
// ignore_for_file: type=lint
//
// iOS app registered via: firebase apps:create ios --bundle-id com.yugmalabs.shopkeeperApp
// Regenerate: firebase apps:sdkconfig ios 1:939619699554:ios:0009a7a9997dd8e6e3ba3b
//
//     --out apps/shopkeeper_app/lib/firebase_options_staging.dart
//
// IMPORTANT: Do NOT commit real credentials to git. The CI pipeline and
// the assertFirebaseEnvConfigured() check in firebase_env.dart will fail
// fast if placeholder strings are detected at runtime for non-dev environments.
//
// Workflow:
//   1. Run the flutterfire configure command above (generates real options).
//   2. Build: flutter build apk --release --dart-define=FIREBASE_ENV=staging
//   3. Do NOT commit the file after step 1 — keep real credentials out of git.
//      The template (this file) stays committed; the real output is ephemeral.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// [FirebaseOptions] for the STAGING environment (yugma-dukaan-staging).
///
/// Selected at build time when --dart-define=FIREBASE_ENV=staging.
/// All values below are PLACEHOLDERS — replace by running:
///   flutterfire configure --project yugma-dukaan-staging
class StagingFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'StagingFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'StagingFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'StagingFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'StagingFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'StagingFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg',
    appId:
        '1:939619699554:android:270e72adf15c52e6e3ba3b', // com.yugmalabs.shopkeeper_app
    messagingSenderId: '939619699554',
    projectId: 'yugma-dukaan-staging',
    storageBucket: 'yugma-dukaan-staging.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBU7eQ_dH69J7CCPwl41pV8RP4OcpeSojU',
    appId: '1:939619699554:ios:0009a7a9997dd8e6e3ba3b',
    messagingSenderId: '939619699554',
    projectId: 'yugma-dukaan-staging',
    storageBucket: 'yugma-dukaan-staging.firebasestorage.app',
    iosBundleId: 'com.yugmalabs.shopkeeperApp',
  );
}
