// File generated from Firebase CLI config - PRODUCTION environment.
// ignore_for_file: type=lint

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class ProdFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
          'Prod FirebaseOptions are not configured for web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Customer iOS production Firebase app is not registered yet.',
        );
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Prod FirebaseOptions are not configured for this platform.',
        );
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk',
    appId: '1:1066843618613:android:c7dfba277a56b80727e07c',
    messagingSenderId: '1066843618613',
    projectId: 'yugma-dukaan-prod',
    storageBucket: 'yugma-dukaan-prod.firebasestorage.app',
  );
}
