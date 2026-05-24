// =============================================================================
// OpsBootSplash + OpsSignInScreen error-recovery tests.
//
// Tests the structural gaps where any OpsAuthController failure could leave
// the operator with no escape from the boot splash or sign-in screen.
//
// Behaviors under test:
//   1. Boot splash shows spinner while auth loads (happy path unchanged)
//   2. Boot splash shows error message + retry when provider errors
//   3. Tapping boot splash retry re-triggers OpsAuthController.build()
//   4. Sign-in screen shows opsBootAuthError (not noInternetShowingCached)
//   5. Sign-in screen retry button re-triggers OpsAuthController.build()
//
// Run with:
//   cd apps/shopkeeper_app && flutter test test/features/auth/ops_boot_error_test.dart
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

import 'package:shopkeeper_app/features/auth/auth_controller.dart';
import 'package:shopkeeper_app/features/auth/ops_boot_splash.dart';
import 'package:shopkeeper_app/features/auth/sign_in_screen.dart';

// ---------------------------------------------------------------------------
// Stub notifiers
// ---------------------------------------------------------------------------

/// Stays in AsyncLoading forever — simulates slow Firebase init / network hang.
class _LoadingOpsAuthController extends OpsAuthController {
  @override
  Future<OpsAuthState> build() => Completer<OpsAuthState>().future;
}

/// Always fails — simulates Firebase unavailable or token-refresh timeout.
class _ErrorOpsAuthController extends OpsAuthController {
  int buildCount = 0;

  @override
  Future<OpsAuthState> build() async {
    buildCount++;
    throw Exception('Firebase unavailable in test');
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

ThemeData _testTheme() => ThemeData(
      extensions: <ThemeExtension<dynamic>>[
        YugmaThemeExtension.fromTokens(
          ShopThemeTokens.sunilTradingCompanyDefault(),
        ),
      ],
    );

Widget _wrap(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(theme: _testTheme(), home: child),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OpsBootSplash', () {
    testWidgets('shows spinner while auth is loading', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const OpsBootSplash(),
          overrides: [
            opsAuthControllerProvider
                .overrideWith(_LoadingOpsAuthController.new),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('shows retry button when auth provider errors', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const OpsBootSplash(),
          overrides: [
            opsAuthControllerProvider
                .overrideWith(_ErrorOpsAuthController.new),
          ],
        ),
      );
      await tester.pump(); // schedule Future
      await tester.pump(); // resolve error

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('tapping retry re-triggers OpsAuthController.build',
        (tester) async {
      final controller = _ErrorOpsAuthController();

      await tester.pumpWidget(
        _wrap(
          const OpsBootSplash(),
          overrides: [
            opsAuthControllerProvider.overrideWith(() => controller),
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

  group('OpsSignInScreen error state', () {
    testWidgets('shows opsBootAuthError string (not noInternetShowingCached)',
        (tester) async {
      final controller = _ErrorOpsAuthController();

      await tester.pumpWidget(
        _wrap(
          const OpsSignInScreen(),
          overrides: [
            opsAuthControllerProvider.overrideWith(() => controller),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(
        find.text(const AppStringsHi().opsBootAuthError),
        findsOneWidget,
      );
      expect(
        find.text(const AppStringsHi().noInternetShowingCached),
        findsNothing,
      );
    });

    testWidgets('shows retry TextButton when auth has error', (tester) async {
      final controller = _ErrorOpsAuthController();

      await tester.pumpWidget(
        _wrap(
          const OpsSignInScreen(),
          overrides: [
            opsAuthControllerProvider.overrideWith(() => controller),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      // Sign-in screen should have a retry TextButton in the error state.
      expect(find.byType(TextButton), findsOneWidget);

      final buildsBefore = controller.buildCount;
      await tester.tap(find.byType(TextButton));
      await tester.pump();
      await tester.pump();

      expect(controller.buildCount, greaterThan(buildsBefore));
    });
  });
}
