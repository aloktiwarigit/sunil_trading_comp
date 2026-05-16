// ignore_for_file: type=lint
//
// Firebase environment selector for the shopkeeper app.
//
// Controlled via --dart-define=FIREBASE_ENV=dev|staging|prod at build time.
// Defaults to 'dev' if not specified — but ONLY in debug builds. Release and
// profile builds REJECT a missing or 'dev' FIREBASE_ENV at startup so that
// a plain `flutter build apk --release` cannot silently ship pointing at the
// dev Firebase project.
//
// Usage:
//   flutter run                                              # dev (default, debug)
//   flutter run --dart-define=FIREBASE_ENV=staging           # staging in debug
//   flutter build apk --release --dart-define=FIREBASE_ENV=prod
//   flutter build apk --release --dart-define=FIREBASE_ENV=staging
//
// Why the hard guard exists:
// A B2B app silently talking to a dev Firebase project is an enterprise-grade
// security incident: dev rules are looser, dev data may contain test secrets,
// and operational telemetry would land in the wrong console. The guard
// converts the previous "documentation-only" convention into a startup
// failure that fires BEFORE Firebase.initialize() ever runs.
//
// Verified by:
//   - Debug without FIREBASE_ENV → still runs against dev (developer ergonomics).
//   - Release/profile without FIREBASE_ENV → assertFirebaseEnvAllowed throws
//     a StateError before any network traffic.
//   - Release with FIREBASE_ENV=prod → uses prod options.
//   - Release with FIREBASE_ENV=staging → uses staging options.
//   - Release with FIREBASE_ENV=dev → assertFirebaseEnvAllowed throws (explicit
//     'dev' in release is still rejected — only debug may use dev).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// The compile-time --dart-define value, or null if the developer did not
/// pass one. We keep this distinct from the resolved value so that the
/// release-mode guard can distinguish "missing flag" from "explicit dev".
const String? _kEnvRaw = bool.hasEnvironment('FIREBASE_ENV')
    ? String.fromEnvironment('FIREBASE_ENV')
    : null;

/// The Firebase environment name for the current build.
///
/// In debug mode, defaults to 'dev' when no --dart-define is passed.
/// In release/profile mode, [assertFirebaseEnvAllowed] must have been called
/// before this is read — otherwise an explicit FIREBASE_ENV is required.
String get firebaseEnv => _kEnvRaw ?? 'dev';

/// Whether [firebaseEnv] was selected by an explicit --dart-define
/// (vs falling back to the debug-only 'dev' default).
bool get firebaseEnvWasExplicit => _kEnvRaw != null;

/// Run BEFORE selecting a FirebaseOptions value. Throws [StateError] when:
///   1. We are in a release or profile build AND
///      a. FIREBASE_ENV was not provided, OR
///      b. FIREBASE_ENV resolves to 'dev'.
/// Debug builds without FIREBASE_ENV continue to default to dev, matching
/// the developer-ergonomics behaviour of `flutter run`.
///
/// This guard fires BEFORE Firebase.initializeApp() so that no network traffic
/// is ever sent to the wrong project on a misconfigured release build.
void assertFirebaseEnvAllowed() {
  final isReleaseLikeBuild = kReleaseMode || kProfileMode;
  if (!isReleaseLikeBuild) {
    return;
  }
  if (!firebaseEnvWasExplicit) {
    throw StateError(
      'Release/profile builds MUST specify FIREBASE_ENV at compile time.\n'
      'Re-build with one of:\n'
      '  flutter build apk --release --dart-define=FIREBASE_ENV=staging\n'
      '  flutter build apk --release --dart-define=FIREBASE_ENV=prod\n'
      'Refusing to start: a release build without an explicit env would '
      'silently target yugma-dukaan-dev.',
    );
  }
  if (firebaseEnv == 'dev') {
    throw StateError(
      'Release/profile builds MUST NOT use FIREBASE_ENV=dev.\n'
      'The dev Firebase project (yugma-dukaan-dev) has looser security rules '
      'and is reserved for local debug builds.\n'
      'Re-build with --dart-define=FIREBASE_ENV=staging or =prod.',
    );
  }
}

/// Fail-fast check: if FIREBASE_ENV=prod or FIREBASE_ENV=staging but the
/// options file still contains placeholder values, throw immediately during
/// app startup so the release build fails visibly rather than silently using
/// wrong credentials.
///
/// This protects against a developer accidentally building a staging/prod APK
/// without first running `flutterfire configure` for that environment.
void assertFirebaseEnvConfigured(FirebaseOptions options) {
  if (options.apiKey.contains('PLACEHOLDER')) {
    throw StateError(
      'Firebase options for FIREBASE_ENV=$firebaseEnv contain placeholder values. '
      'Run `flutterfire configure --project yugma-dukaan-$firebaseEnv` and commit '
      'the real options file before building for this environment.\n'
      'DO NOT use dev Firebase in staging or production.',
    );
  }
}
