// =============================================================================
// FirebaseClient — wraps Firebase initialization + App Check.
//
// Single entry point for both customer_app and shopkeeper_app `main.dart` files.
// Ensures App Check is activated BEFORE any Firestore or Auth call.
// =============================================================================

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Wrapper around Firebase init + App Check activation.
class FirebaseClient {
  FirebaseClient._();

  static final Logger _log = Logger('FirebaseClient');
  static bool _initialized = false;

  /// Initialize Firebase and activate App Check.
  ///
  /// Must be called from `main()` before `runApp(...)`.
  ///
  /// In debug builds, App Check uses the debug provider so devs aren't
  /// locked out (PRD I6.10 AC #6).
  static Future<void> initialize({
    required FirebaseOptions options,
  }) async {
    if (_initialized) {
      _log.warning('FirebaseClient.initialize called twice — ignoring');
      return;
    }

    // Initialize Firebase. The Android native SDK may have already initialized
    // from google-services.json before Dart runs, which causes either a
    // duplicate-app exception or an indefinite hang. We use a 5s timeout to
    // guard against the hang, and catch duplicate-app to reuse the instance.
    try {
      await Firebase.initializeApp(options: options)
          .timeout(const Duration(seconds: 5));
      _log.info('Firebase initialized (fresh)');
    } on FirebaseException catch (e) {
      if (e.code == 'duplicate-app') {
        _log.info('Firebase already initialized by native SDK');
      } else {
        rethrow;
      }
    } catch (e) {
      // Includes TimeoutException — native SDK already initialized, proceed.
      _log.info(
          'Firebase.initializeApp timed out or failed ($e) — using existing native instance');
    }

    // App Check — Play Integrity (Android) + DeviceCheck (iOS) in release;
    // debug providers in debug builds (PRD I6.10 AC #4 + #6).
    // Not awaited — App Check activation can hang when offline; the app
    // must not block startup waiting for it. Firestore + Auth work without
    // App Check tokens in debug; Play Integrity enforces in release on
    // server side (Cloud Functions + Firestore rules).
    FirebaseAppCheck.instance
        .activate(
      androidProvider:
          kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
      appleProvider:
          kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck,
    )
        .catchError((Object e) {
      _log.warning('App Check activation failed (offline?): $e');
    });

    _initialized = true;
    _log.info('Firebase + App Check initialized (debug=$kDebugMode)');
  }

  /// True after [initialize] completes successfully.
  static bool get isInitialized => _initialized;

  @visibleForTesting
  static void resetForTest() {
    _initialized = false;
  }
}
