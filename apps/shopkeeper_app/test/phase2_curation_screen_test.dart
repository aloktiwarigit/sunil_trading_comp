import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:shopkeeper_app/features/curation/curation_screen.dart';

void main() {
  testWidgets(
    'curation screen renders all six canonical occasion tabs',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            shopIdProviderProvider.overrideWithValue(
              const ShopIdProvider('shop_0'),
            ),
            shortlistsProvider.overrideWith(
              (ref) => Stream.value(<String, CuratedShortlist>{}),
            ),
            allInventoryProvider.overrideWith(
              (ref) => Stream.value(<InventorySku>[]),
            ),
          ],
          child: const MaterialApp(
            home: CurationScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(
        find.text(const AppStringsHi().shortlistTitleShaadi),
        findsOneWidget,
      );
      expect(
        find.text(const AppStringsHi().shortlistTitleNayaGhar),
        findsOneWidget,
      );
      expect(
        find.text(const AppStringsHi().shortlistTitleBetiKaGhar),
        findsOneWidget,
      );
      expect(
        find.text(const AppStringsHi().shortlistTitlePuranaBadlne),
        findsOneWidget,
      );
      expect(
        find.text(const AppStringsHi().shortlistTitleBudget),
        findsOneWidget,
      );
      expect(
        find.text(const AppStringsHi().shortlistTitleLadies),
        findsOneWidget,
      );
    },
  );
}
