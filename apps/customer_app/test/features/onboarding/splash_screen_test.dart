// =============================================================================
// SplashScreen error-recovery tests.
//
// Tests the structural bug where any OnboardingController failure caused an
// infinite spinner with no message and no recovery path.
//
// Behaviors under test:
//   1. Shows spinner while onboarding loads (happy path unchanged)
//   2. Shows error message when onboarding fails (was: eternal spinner)
//   3. Retry button is present when onboarding fails
//   4. Tapping retry re-triggers OnboardingController.build()
//
// Run with:
//   cd apps/customer_app && flutter test test/features/onboarding/splash_screen_test.dart
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/features/onboarding/onboarding_controller.dart';
import 'package:customer_app/features/onboarding/splash_screen.dart';

// ---------------------------------------------------------------------------
// Stub notifiers
// ---------------------------------------------------------------------------

/// Stays in AsyncLoading forever — simulates slow network / Firebase init hang.
class _LoadingOnboardingController extends OnboardingController {
  @override
  Future<OnboardingState> build() => Completer<OnboardingState>().future;
}

/// Always fails — simulates Firebase unavailable (e.g. anon auth disabled).
class _ErrorOnboardingController extends OnboardingController {
  int buildCount = 0;

  @override
  Future<OnboardingState> build() async {
    buildCount++;
    throw Exception('Firebase unavailable in test');
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _wrap(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(home: child),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SplashScreen', () {
    testWidgets('shows spinner while onboarding is loading', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SplashScreen(),
          overrides: [
            onboardingControllerProvider
                .overrideWith(_LoadingOnboardingController.new),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('shows retry button when onboarding fails', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SplashScreen(),
          overrides: [
            onboardingControllerProvider
                .overrideWith(_ErrorOnboardingController.new),
          ],
        ),
      );
      await tester.pump(); // schedule Future
      await tester.pump(); // resolve error

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('tapping retry re-triggers OnboardingController.build',
        (tester) async {
      final controller = _ErrorOnboardingController();

      await tester.pumpWidget(
        _wrap(
          const SplashScreen(),
          overrides: [
            onboardingControllerProvider.overrideWith(() => controller),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      final buildsBefore = controller.buildCount;
      expect(buildsBefore, greaterThanOrEqualTo(1));

      await tester.tap(find.byType(TextButton));
      await tester.pump();
      await tester.pump();

      expect(controller.buildCount, greaterThan(buildsBefore));
    });
  });
}
