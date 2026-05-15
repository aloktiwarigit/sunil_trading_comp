// ignore_for_file: type=lint
//
// Firebase environment selector for the shopkeeper app.
//
// Controlled via --dart-define=FIREBASE_ENV=dev|staging|prod at build time.
// Defaults to 'dev' if not specified (safe for local development).
//
// Usage:
//   flutter run                                         # dev (default)
//   flutter build apk --dart-define=FIREBASE_ENV=staging
//   flutter build apk --dart-define=FIREBASE_ENV=prod
import 'package:firebase_core/firebase_core.dart';

const String _kEnv =
    String.fromEnvironment('FIREBASE_ENV', defaultValue: 'dev');

/// The Firebase environment name for the current build.
///
/// One of: 'dev', 'staging', 'prod'.
String get firebaseEnv => _kEnv;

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
      'Firebase options for FIREBASE_ENV=$_kEnv contain placeholder values. '
      'Run `flutterfire configure --project yugma-dukaan-$_kEnv` and commit '
      'the real options file before building for this environment.\n'
      'DO NOT use dev Firebase in staging or production.',
    );
  }
}
