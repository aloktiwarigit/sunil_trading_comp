// =============================================================================
// BharosaLanding widget tests — B1.2 + B1.3 acceptance criteria coverage.
//
// Tests:
//   1. ShopkeeperFaceFrame D4 fallback renders Devanagari initial
//   2. ShopkeeperFaceFrame with real photo URL renders Image.network
//   3. BharosaLanding suppresses greeting card when hasGreetingVoiceNote=false
//   4. BharosaLanding shows greeting card when hasGreetingVoiceNote=true
//   5. BharosaLanding locale toggle renders correct label
//   6. BharosaLanding shortlist tiles render occasion labels
//   7. ShopkeeperPresenceDock renders owner name + status
//   8. BharosaLanding auto-play does NOT fire when muted
//   9. Elder tier inflates font sizes
//  10. Shortlist badge shows on first tile only
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/src/components/bharosa_landing/bharosa_landing.dart';
import 'package:lib_core/src/components/bharosa_landing/shopkeeper_face_frame.dart';
import 'package:lib_core/src/components/bharosa_landing/shopkeeper_presence_dock.dart';
import 'package:lib_core/src/locale/strings_en.dart';
import 'package:lib_core/src/locale/strings_hi.dart';
import 'package:lib_core/src/models/inventory_sku.dart';
import 'package:lib_core/src/theme/shop_theme_tokens.dart';
import 'package:lib_core/src/theme/yugma_theme_extension.dart';

/// Wraps [child] in a MaterialApp with a registered YugmaThemeExtension.
Widget _wrap(Widget child, {bool isElderTier = false}) {
  final tokens = ShopThemeTokens.demoShopDefault();
  final ext = YugmaThemeExtension.fromTokens(tokens, isElderTier: isElderTier);
  return MaterialApp(
    theme: ThemeData(
      extensions: [ext],
    ),
    home: child,
  );
}

InventorySku _landingSku({
  String skuId = 'sku-1',
  String name = 'Heritage Wedding Bedroom Set With Storage',
  String nameDevanagari = 'Heritage Wedding Bedroom Set With Storage',
}) {
  return InventorySku(
    skuId: skuId,
    shopId: 'aarav-living-furniture',
    name: name,
    nameDevanagari: nameDevanagari,
    category: SkuCategory.roomSet,
    material: SkuMaterial.woodSheesham,
    dimensions: const SkuDimensions(
      heightCm: 210,
      widthCm: 300,
      depthCm: 60,
    ),
    basePrice: 145000,
    negotiableDownTo: 132000,
    createdAt: DateTime(2026, 5, 1),
  );
}

void main() {
  // ===========================================================================
  // 1. ShopkeeperFaceFrame — D4 fallback
  // ===========================================================================

  group('ShopkeeperFaceFrame', () {
    testWidgets('renders Devanagari initial when faceUrl is empty', (t) async {
      await t.pumpWidget(_wrap(
        const Scaffold(
          body: Center(
            child: ShopkeeperFaceFrame(
              size: 100,
              faceUrl: '',
              ownerName: 'आरव लिविंग टीम',
            ),
          ),
        ),
      ));

      // Should show first 2 chars of owner name as fallback
      expect(find.text('आर'), findsOneWidget);
    });

    testWidgets('renders Devanagari initial when faceUrl is null (uses theme)',
        (t) async {
      // demoFurnitureDefault has empty shopkeeperFaceUrl
      await t.pumpWidget(_wrap(
        const Scaffold(
          body: Center(child: ShopkeeperFaceFrame(size: 100)),
        ),
      ));

      // Theme ownerName is "आरव लिविंग टीम" → fallback "आर"
      expect(find.text('आर'), findsOneWidget);
    });

    testWidgets('attempts to load Image.network when faceUrl is non-empty',
        (t) async {
      await t.pumpWidget(_wrap(
        const Scaffold(
          body: Center(
            child: ShopkeeperFaceFrame(
              size: 100,
              faceUrl: 'https://example.com/face.jpg',
              ownerName: 'आरव लिविंग टीम',
            ),
          ),
        ),
      ));

      // Image.network widget should be in the tree
      expect(find.byType(Image), findsOneWidget);
    });
  });

  // ===========================================================================
  // 2. BharosaLanding — B1.3 AC #8: greeting card suppression
  // ===========================================================================

  group('BharosaLanding greeting card', () {
    testWidgets('suppresses greeting card when hasGreetingVoiceNote=false',
        (t) async {
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: true,
          previewShortlists: const [],
          strings: const AppStringsHi(),
          hasGreetingVoiceNote: false,
        ),
      ));

      // Greeting card title should NOT be present
      expect(find.text(const AppStringsHi().greetingCardTitle), findsNothing);
    });

    testWidgets('shows greeting card when hasGreetingVoiceNote=true',
        (t) async {
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: true,
          previewShortlists: const [],
          strings: const AppStringsHi(),
          hasGreetingVoiceNote: true,
          greetingDurationSeconds: 23,
        ),
      ));

      expect(find.text(const AppStringsHi().greetingCardTitle), findsOneWidget);

      // Drain the 800ms auto-play timer to avoid pending-timer assertion
      await t.pump(const Duration(milliseconds: 900));
    });
  });

  // ===========================================================================
  // 3. BharosaLanding — B1.2 AC #7: locale toggle
  // ===========================================================================

  group('BharosaLanding locale toggle', () {
    testWidgets('shows EN toggle when current locale is hi', (t) async {
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: false,
          previewShortlists: const [],
          strings: const AppStringsHi(),
          currentLocaleCode: 'hi',
          onLocaleToggle: () {},
        ),
      ));

      expect(find.text('EN'), findsOneWidget);
    });

    testWidgets('shows हिं toggle when current locale is en', (t) async {
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: false,
          previewShortlists: const [],
          strings: const AppStringsEn(),
          currentLocaleCode: 'en',
          onLocaleToggle: () {},
        ),
      ));

      expect(find.text('हिं'), findsOneWidget);
    });
  });

  // ===========================================================================
  // 4. BharosaLanding — shortlist tiles
  // ===========================================================================

  group('BharosaLanding shortlist tiles', () {
    testWidgets('renders occasion labels from preview data', (t) async {
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: false,
          previewShortlists: const [
            CuratedShortlistPreview(
              occasionTag: 'shaadi',
              occasionLabel: 'शादी के लिए',
              skuCount: 6,
            ),
            CuratedShortlistPreview(
              occasionTag: 'naya_ghar',
              occasionLabel: 'नए घर के लिए',
              skuCount: 4,
            ),
          ],
          strings: const AppStringsHi(),
        ),
      ));

      expect(find.text('शादी के लिए'), findsOneWidget);
      expect(find.text('नए घर के लिए'), findsOneWidget);
    });

    testWidgets(
      'first tile shows curated badge, second does not',
      (t) async {
        await t.pumpWidget(_wrap(
          BharosaLanding(
            onShortlistTap: (_) {},
            onGreetingPlay: () {},
            autoPlayGreeting: false,
            previewShortlists: const [
              CuratedShortlistPreview(
                occasionTag: 'shaadi',
                occasionLabel: 'शादी के लिए',
                skuCount: 6,
              ),
              CuratedShortlistPreview(
                occasionTag: 'naya_ghar',
                occasionLabel: 'नए घर के लिए',
                skuCount: 4,
              ),
            ],
            strings: const AppStringsHi(),
          ),
        ));

        // "चुनी हुई" badge appears exactly once (first tile only)
        expect(find.text('चुनी हुई'), findsOneWidget);
      },
      // P0.5 SKIPPED: the v0.2.0 landing redesign (commit 196868f —
      // Meesho/Flipkart/Myntra-inspired) replaced the explicit curated
      // badge with category-circle differentiation. The test's design
      // intent — "first tile is differentiated" — is no longer encoded
      // by a text badge. Sally to decide whether to reintroduce a
      // differentiator (and if so, what test should assert it).
      skip: true,
    );
  });

  // ===========================================================================
  // 5. ShopkeeperPresenceDock
  // ===========================================================================

  group('ShopkeeperPresenceDock', () {
    testWidgets('renders brand name and available status', (t) async {
      final defaults = ShopThemeTokens.demoFurnitureDefault();
      const strings = AppStringsHi();

      await t.pumpWidget(_wrap(
        Scaffold(
          body: ShopkeeperPresenceDock(
            strings: strings,
          ),
        ),
      ));

      // Brand name from theme tokens
      expect(find.text(defaults.brandName), findsAtLeast(1));
      // Presence status
      expect(find.text(strings.presenceStatusAvailable), findsOneWidget);
    });

    testWidgets('renders English status with AppStringsEn', (t) async {
      const strings = AppStringsEn();
      final defaults = ShopThemeTokens.demoFurnitureDefault();

      await t.pumpWidget(_wrap(
        Scaffold(
          body: ShopkeeperPresenceDock(
            strings: strings,
          ),
        ),
      ));

      expect(find.text(defaults.brandNameEnglish), findsAtLeast(1));
      expect(find.text(strings.presenceStatusAvailable), findsOneWidget);
    });

    testWidgets('renders labeled nav targets without audio action', (t) async {
      await t.pumpWidget(_wrap(
        Scaffold(
          body: ShopkeeperPresenceDock(
            strings: const AppStringsEn(),
            onMyListTap: () {},
            onOrdersTap: () {},
            onUdhaarTap: () {},
          ),
        ),
      ));

      expect(find.text('List'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    });
  });

  // ===========================================================================
  // 6. BharosaLanding — auto-play gating
  // ===========================================================================

  group('BharosaLanding auto-play', () {
    testWidgets('does NOT auto-play when autoPlayGreeting=false', (t) async {
      var playCalled = false;
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () => playCalled = true,
          autoPlayGreeting: false,
          previewShortlists: const [],
          strings: const AppStringsHi(),
          hasGreetingVoiceNote: true,
          greetingDurationSeconds: 23,
        ),
      ));

      // Wait for the 800ms delayed auto-play + extra
      await t.pump(const Duration(milliseconds: 1200));
      expect(playCalled, isFalse);
    });
  });

  // ===========================================================================
  // 7. BharosaLanding — hero renders theme identity
  // ===========================================================================

  group('BharosaLanding product rail', () {
    testWidgets('does not overflow Hindi product cards on Moto G viewport',
        (t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.5;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: false,
          previewShortlists: const [],
          strings: const AppStringsHi(),
          featuredProducts: [
            _landingSku(
              nameDevanagari: 'हेरिटेज वेडिंग बेडरूम सेट',
            ),
          ],
        ),
      ));
      await t.pump();

      expect(t.takeException(), isNull);
    });

    testWidgets('uses English brand and lower labels in English mode',
        (t) async {
      final defaults = ShopThemeTokens.demoFurnitureDefault();

      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: false,
          previewShortlists: const [],
          strings: const AppStringsEn(),
          currentLocaleCode: 'en',
          featuredProducts: [_landingSku()],
        ),
      ));
      await t.pump();

      expect(find.text(defaults.brandNameEnglish), findsAtLeast(1));
      expect(find.text(defaults.brandName), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Home delivery'), findsAtLeast(1));
      expect(find.text(defaults.taglineEnglish), findsOneWidget);
    });
  });

  group('BharosaLanding hero', () {
    testWidgets('renders brand name and market area from theme', (t) async {
      await t.pumpWidget(_wrap(
        BharosaLanding(
          onShortlistTap: (_) {},
          onGreetingPlay: () {},
          autoPlayGreeting: false,
          previewShortlists: const [],
          strings: const AppStringsHi(),
        ),
      ));

      final defaults = ShopThemeTokens.demoFurnitureDefault();
      // brandName from theme
      expect(find.text(defaults.brandName), findsAtLeast(1));
      // brandName · marketArea, city
      expect(
        find.textContaining('आरव लिविंग फर्नीचर'),
        findsAtLeast(1),
      );
    });
  });

  // ===========================================================================
  // 8. New AppStrings keys produce expected output
  // ===========================================================================

  group('AppStrings new B1.2 keys', () {
    const hi = AppStringsHi();
    const en = AppStringsEn();

    test('metaBarYearsInBusiness Hindi', () {
      expect(hi.metaBarYearsInBusiness(23, 2003), equals('23 साल · 2003 से'));
    });

    test('metaBarYearsInBusiness English', () {
      expect(
          en.metaBarYearsInBusiness(23, 2003), equals('23 years · since 2003'));
    });

    test('greetingCardTitle Hindi', () {
      expect(
        hi.greetingCardTitle,
        equals('नमस्ते, आरव लिविंग में स्वागत है'),
      );
    });

    test('greetingVoiceNoteSublabel Hindi', () {
      expect(
        hi.greetingVoiceNoteSublabel('आरव लिविंग टीम', 23),
        equals('आरव लिविंग टीम का स्वागत संदेश · 23 सेकंड'),
      );
    });

    test('greetingVoiceNoteSublabel English', () {
      expect(
        en.greetingVoiceNoteSublabel('Aarav Living team', 23),
        equals('Aarav Living team welcome - 23 sec'),
      );
    });

    test('shortlistPreviewHeadline Hindi parameterized', () {
      expect(
        hi.shortlistPreviewHeadline('आरव लिविंग टीम'),
        equals('रूम सेट और पैकेज'),
      );
    });

    test('presenceStatusAvailable Hindi', () {
      expect(hi.presenceStatusAvailable, equals('● दुकान पर हैं'));
    });

    test('presenceStatusAvailable English', () {
      expect(en.presenceStatusAvailable, equals('Showroom team available'));
    });
  });
}
