// File generated from Firebase CLI config - DEV environment.
// ignore_for_file: type=lint

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DevFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Dev FirebaseOptions are not configured for web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Dev FirebaseOptions are not configured for this platform.',
        );
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8',
    appId: '1:934939527575:android:c3627ecadbd4f75298dcd2',
    messagingSenderId: '934939527575',
    projectId: 'yugma-dukaan-dev',
    storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyALRsfjo7C8QD1hODxP6YB9xrSK94mgCwk',
    appId: '1:934939527575:ios:b8d3e901fad2bab898dcd2',
    messagingSenderId: '934939527575',
    projectId: 'yugma-dukaan-dev',
    storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
    iosBundleId: 'com.yugmalabs.customerApp',
  );
}
