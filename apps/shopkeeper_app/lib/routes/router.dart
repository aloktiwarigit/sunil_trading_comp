// =============================================================================
// Shopkeeper app router — GoRouter with auth-based routing.
//
// Flow per S4.1:
//   / (boot splash) → /sign-in (if not authenticated) → /home (dashboard)
//
// S4.3 additions:
//   /inventory → inventory list with + FAB
//   /inventory/create → SKU creation form
//
// The router watches the OpsAuthController state and redirects accordingly:
//   - loading → boot splash
//   - signedOut / unauthorized / permissionRevoked → sign-in screen
//   - authorized → home dashboard
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/dashboard/analytics_dashboard_screen.dart';
import '../features/dashboard/home_dashboard.dart';
import '../features/inventory/create_sku_screen.dart';
import '../features/inventory/edit_sku_screen.dart';
import '../features/inventory/inventory_list_screen.dart';
import '../features/chat/shopkeeper_chat_screen.dart';
import '../features/curation/curation_screen.dart';
import '../features/inventory/golden_hour_capture_screen.dart';
import '../features/presence/presence_toggle_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/shop_deactivation_screen.dart';
import '../features/orders/active_projects_screen.dart';
import '../features/orders/project_detail_screen.dart';
import '../features/udhaar/udhaar_detail_screen.dart';
import '../features/udhaar/udhaar_list_screen.dart';
import '../features/voice/greeting_management_screen.dart';

/// ChangeNotifier bridge so GoRouter re-evaluates its redirect whenever
/// the OpsAuthController state changes (loading → signedOut → authorized).
class _AuthStateNotifier extends ChangeNotifier {
  _AuthStateNotifier(ProviderRef<GoRouter> ref) {
    ref.listen<AsyncValue<OpsAuthState>>(opsAuthControllerProvider, (_, __) {
      notifyListeners();
    });
  }
}

/// Returns true when [role] can navigate directly to [location].
@visibleForTesting
bool operatorRoleCanAccessRoute(OperatorRole role, String location) {
  final path = location.split('?').first;
  bool matches(String prefix) => path == prefix || path.startsWith('$prefix/');

  if (path == '/home' ||
      path == '/dashboard' ||
      path == '/presence' ||
      matches('/orders')) {
    return true;
  }

  if (matches('/inventory') || matches('/golden-hour') || path == '/curation') {
    return role == OperatorRole.bhaiya || role == OperatorRole.beta;
  }

  if (matches('/udhaar')) {
    return role == OperatorRole.bhaiya || role == OperatorRole.munshi;
  }

  if (path == '/settings' || path == '/greeting' || path == '/deactivate') {
    return role == OperatorRole.bhaiya;
  }

  return false;
}

final shopkeeperRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = _AuthStateNotifier(ref);
  ref.onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authAsync = ref.read(opsAuthControllerProvider);
      final authState = authAsync.value;

      // Still loading — stay on splash.
      if (authAsync.isLoading || authState == null) {
        return state.matchedLocation == '/' ? null : '/';
      }

      final isOnSignIn = state.matchedLocation == '/sign-in';
      final isOnHome = state.matchedLocation == '/home';

      switch (authState.status) {
        case OpsAuthStatus.loading:
          return state.matchedLocation == '/' ? null : '/';

        case OpsAuthStatus.signedOut:
        case OpsAuthStatus.unauthorized:
        case OpsAuthStatus.permissionRevoked:
          return isOnSignIn ? null : '/sign-in';

        case OpsAuthStatus.authorized:
          final role = authState.operator?.role;
          if (role == null) return '/sign-in';
          return isOnHome ||
                  operatorRoleCanAccessRoute(role, state.matchedLocation)
              ? null
              : '/home';
      }
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const _OpsBootSplash(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const OpsSignInScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeDashboard(),
      ),
      // S4.6 — Active projects / orders list
      GoRoute(
        path: '/orders',
        builder: (context, state) => const ActiveProjectsScreen(),
        routes: <RouteBase>[
          // S4.7 — Project detail
          GoRoute(
            path: ':projectId',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId'];
              if (projectId == null) {
                return const Scaffold(
                    body: Center(child: Text('Missing route parameter')));
              }
              return ProjectDetailScreen(projectId: projectId);
            },
            routes: <RouteBase>[
              // S4.8 — Shopkeeper chat
              GoRoute(
                path: 'chat',
                builder: (context, state) {
                  final projectId = state.pathParameters['projectId'];
                  if (projectId == null) {
                    return const Scaffold(
                        body: Center(child: Text('Missing route parameter')));
                  }
                  return ShopkeeperChatScreen(projectId: projectId);
                },
              ),
            ],
          ),
        ],
      ),
      // S4.11 — Analytics dashboard
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const AnalyticsDashboardScreen(),
      ),
      // S4.12 — Settings (bhaiya only)
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      // B1.9 — Presence status toggle
      GoRoute(
        path: '/presence',
        builder: (context, state) => const PresenceToggleScreen(),
      ),
      // S4.19 — Shop deactivation flow
      GoRoute(
        path: '/deactivate',
        builder: (context, state) => const ShopDeactivationScreen(),
      ),
      // S4.5 — Golden Hour photo capture
      GoRoute(
        path: '/golden-hour/:skuId',
        builder: (context, state) {
          final skuId = state.pathParameters['skuId'];
          if (skuId == null) {
            return const Scaffold(
                body: Center(child: Text('Missing route parameter')));
          }
          return GoldenHourCaptureScreen(
            skuId: skuId,
            skuName: state.uri.queryParameters['name'] ?? '',
          );
        },
      ),
      // B1.12 — Curation screen
      GoRoute(
        path: '/curation',
        builder: (context, state) => const CurationScreen(),
      ),
      // B1.8 — Greeting voice note management (bhaiya only)
      GoRoute(
        path: '/greeting',
        builder: (context, state) => const GreetingManagementScreen(),
      ),
      // S4.10 — Udhaar ledger management
      GoRoute(
        path: '/udhaar',
        builder: (context, state) => const UdhaarListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: ':ledgerId',
            builder: (context, state) {
              final ledgerId = state.pathParameters['ledgerId'];
              if (ledgerId == null) {
                return const Scaffold(
                    body: Center(child: Text('Missing route parameter')));
              }
              return UdhaarDetailScreen(ledgerId: ledgerId);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/inventory',
        builder: (context, state) => const InventoryListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'create',
            builder: (context, state) => const CreateSkuScreen(),
          ),
          // S4.4 — Edit existing SKU
          GoRoute(
            path: ':skuId',
            builder: (context, state) {
              final skuId = state.pathParameters['skuId'];
              if (skuId == null) {
                return const Scaffold(
                    body: Center(child: Text('Missing route parameter')));
              }
              return EditSkuScreen(skuId: skuId);
            },
          ),
        ],
      ),
    ],
  );
});

/// Boot splash — shown while the auth state is being resolved.
class _OpsBootSplash extends StatelessWidget {
  const _OpsBootSplash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YugmaColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              const AppStringsHi().shopDisplayName,
              style: TextStyle(
                fontFamily: YugmaFonts.devaDisplay,
                fontSize: YugmaTypeScale.display,
                height: YugmaLineHeights.tight,
                color: YugmaColors.primary,
              ),
            ),
            const SizedBox(height: YugmaSpacing.s2),
            Text(
              'Ops',
              style: TextStyle(
                fontFamily: YugmaFonts.enDisplay,
                fontSize: YugmaTypeScale.h3,
                fontStyle: FontStyle.italic,
                color: YugmaColors.textSecondary,
              ),
            ),
            const SizedBox(height: YugmaSpacing.s8),
            CircularProgressIndicator(
              color: YugmaColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
