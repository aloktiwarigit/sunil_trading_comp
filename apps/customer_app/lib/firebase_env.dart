// ignore_for_file: type=lint
//
// Firebase environment selector for the customer app.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

const String? _kEnvRaw = bool.hasEnvironment('FIREBASE_ENV')
    ? String.fromEnvironment('FIREBASE_ENV')
    : null;

String get firebaseEnv => _kEnvRaw ?? 'dev';

bool get firebaseEnvWasExplicit => _kEnvRaw != null;

void assertFirebaseEnvAllowed() {
  final isReleaseLikeBuild = kReleaseMode || kProfileMode;
  if (!isReleaseLikeBuild) return;

  if (!firebaseEnvWasExplicit) {
    throw StateError(
      'Release/profile customer builds must specify FIREBASE_ENV=prod. '
      'Refusing to start because a missing env would target yugma-dukaan-dev.',
    );
  }
  if (firebaseEnv != 'prod') {
    throw StateError(
      'Release/profile customer builds must use FIREBASE_ENV=prod; '
      'got "$firebaseEnv".',
    );
  }
}

void assertFirebaseEnvConfigured(FirebaseOptions options) {
  if (options.apiKey.contains('PLACEHOLDER')) {
    throw StateError(
      'Firebase options for FIREBASE_ENV=$firebaseEnv contain placeholders. '
      'Regenerate the customer Firebase config before building.',
    );
  }
}
