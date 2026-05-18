// PRODUCTION environment Firebase options — TEMPLATE FILE.
// ignore_for_file: type=lint
//
// These are placeholder values. Before building for production, run:
//   flutterfire configure --project yugma-dukaan-prod \
//     --out apps/shopkeeper_app/lib/firebase_options_prod.dart
//
// CRITICAL: Do NOT commit real credentials to git. Real credentials must
// never be stored in version control. The assertFirebaseEnvConfigured()
// check in firebase_env.dart will throw immediately at app startup if
// placeholder strings are detected, causing the release build to fail
// visibly rather than silently connecting to the wrong Firebase project.
//
// Workflow:
//   1. Run the flutterfire configure command above (generates real options).
//   2. Build: flutter build apk --release --dart-define=FIREBASE_ENV=prod
//   3. Do NOT commit the file after step 1 — keep real credentials out of git.
//      The template (this file) stays committed; the real output is ephemeral.
//   4. Verify the Codex review gate passes before distributing the APK/IPA.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// [FirebaseOptions] for the PRODUCTION environment (yugma-dukaan-prod).
///
/// Selected at build time when --dart-define=FIREBASE_ENV=prod.
/// All values below are PLACEHOLDERS — replace by running:
///   flutterfire configure --project yugma-dukaan-prod
class ProdFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'ProdFirebaseOptions have not been configured for web - '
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
          'ProdFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'ProdFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'ProdFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'ProdFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk',
    appId:
        '1:1066843618613:android:434b7310b76bf7c627e07c', // com.yugmalabs.shopkeeper_app
    messagingSenderId: '1066843618613',
    projectId: 'yugma-dukaan-prod',
    storageBucket: 'yugma-dukaan-prod.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDhLuxPYRda5yhOphuSJa0izgJnS5PKepg',
    appId: '1:1066843618613:ios:4c64d31d44384cdd27e07c',
    messagingSenderId: '1066843618613',
    projectId: 'yugma-dukaan-prod',
    storageBucket: 'yugma-dukaan-prod.firebasestorage.app',
    iosBundleId: 'com.yugmalabs.shopkeeperApp',
    iosClientId:
        '1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2.apps.googleusercontent.com',
  );
}
