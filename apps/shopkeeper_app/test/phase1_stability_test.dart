import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

import 'package:shopkeeper_app/features/inventory/inventory_list_screen.dart';
import 'package:shopkeeper_app/features/presence/presence_toggle_screen.dart';
import 'package:shopkeeper_app/features/settings/settings_screen.dart';
import 'package:shopkeeper_app/shared/shopkeeper_app_bar.dart';

ThemeData _testTheme() => ThemeData(
      extensions: <ThemeExtension<dynamic>>[
        YugmaThemeExtension.fromTokens(
          ShopThemeTokens.sunilTradingCompanyDefault(),
        ),
      ],
    );

Widget _shopkeeperProviderApp({
  required FirebaseFirestore firestore,
  required Widget child,
}) {
  return ProviderScope(
    overrides: [
      firestoreProvider.overrideWithValue(firestore),
      shopIdProviderProvider.overrideWithValue(
        const ShopIdProvider(ShopIdProvider.flagshipShopId),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('ShopkeeperAppBar title uses text-on-primary contrast',
      (tester) async {
    final theme = YugmaThemeExtension.fromTokens(
      ShopThemeTokens.sunilTradingCompanyDefault(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: _testTheme(),
        home: Scaffold(
          appBar: ShopkeeperAppBar(
            title: const AppStringsHi().opsDashboardTitle,
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(
      find.text(const AppStringsHi().opsDashboardTitle),
    );
    expect(title.style?.color, theme.shopTextOnPrimary);
    expect(title.style?.fontSize, YugmaTypeScale.h3);
  });

  testWidgets('SettingsScreen falls back when theme document is missing',
      (tester) async {
    final fakeFirestore = FakeFirebaseFirestore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreProvider.overrideWithValue(fakeFirestore),
          shopIdProviderProvider.overrideWithValue(
            const ShopIdProvider('sunil-trading-company'),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(const AppStringsHi().settingsShopInfo), findsOneWidget);
    expect(
      find.text(const AppStringsHi().settingsTaglineHindi),
      findsOneWidget,
    );
  });

  testWidgets('InventoryListScreen shows friendly error instead of raw index',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shopIdProviderProvider.overrideWithValue(
            const ShopIdProvider('sunil-trading-company'),
          ),
          inventoryListProvider.overrideWith(
            (ref) => Stream<List<InventorySku>>.error(
              FirebaseException(
                plugin: 'cloud_firestore',
                code: 'failed-precondition',
                message: 'The query requires an index. https://example.test',
              ),
            ),
          ),
        ],
        child: const MaterialApp(home: InventoryListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(const AppStringsHi().inventoryLoadError), findsOneWidget);
    expect(find.textContaining('FirebaseException'), findsNothing);
    expect(find.textContaining('failed-precondition'), findsNothing);
    expect(find.textContaining('https://'), findsNothing);
  });

  testWidgets('Presence update CTA is placed inside bottom SafeArea',
      (tester) async {
    final fakeFirestore = FakeFirebaseFirestore();

    await tester.pumpWidget(
      _shopkeeperProviderApp(
        firestore: fakeFirestore,
        child: const PresenceToggleScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final button = find.widgetWithText(
      ElevatedButton,
      const AppStringsHi().presenceUpdateButton,
    );
    final safeAreaFinder = find.ancestor(
      of: button,
      matching: find.byType(SafeArea),
    );

    expect(button, findsOneWidget);
    expect(safeAreaFinder, findsOneWidget);

    final safeArea = tester.widget<SafeArea>(safeAreaFinder);
    expect(safeArea.top, isFalse);
    expect(safeArea.minimum.bottom, YugmaSpacing.s4);
  });

  testWidgets('PresenceToggleScreen preloads existing status before editing',
      (tester) async {
    const shopId = ShopIdProvider.flagshipShopId;
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('shops').doc(shopId).set({
      'shopId': shopId,
      'presenceStatus': PresenceStatus.busyWithCustomer.name,
      'presenceReturnTime': '7 PM',
    });

    await tester.pumpWidget(
      _shopkeeperProviderApp(
        firestore: fakeFirestore,
        child: const PresenceToggleScreen(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.text(const AppStringsHi().presenceReturnTimePrompt),
      findsOneWidget,
    );

    final returnTimeField = tester.widget<TextField>(find.byType(TextField));
    expect(returnTimeField.controller?.text, '7 PM');
  });
}
