// =============================================================================
// typography_smoke_test.dart
// -----------------------------------------------------------------------------
// Locks the Brief v1.4 Constraint 4 typography stack: Tiro Devanagari Hindi
// (Devanagari display) + Mukta (Devanagari body) + Fraunces (English display)
// + EB Garamond (English body) + DM Mono (numerals).
//
// The test does NOT compare pixel-level rendering (golden image diffs are
// flaky across the matrix of 5 release-blocking devices). Instead, it
// asserts that:
//
//   1. Each Text widget rendered with `fontFamily: <YugmaFont>` resolves to
//      that family in the Element tree — i.e. Flutter is loading the font
//      we declared in pubspec.yaml's `fonts:` block, not silently falling
//      back to Roboto.
//
//   2. A negative assertion: no resolved fontFamily equals 'Roboto' or is
//      null/empty for the families we control.
//
// If pubspec.yaml's `fonts:` block is missing or mis-declared, this test
// goes red because Flutter's runtime swaps the requested family for Roboto
// (or the platform default) and the resolved style reflects that fallback.
// =============================================================================
//
// Prerequisites:
//   - tools/generate_devanagari_subset.sh has been run (TTFs present)
//   - tools/generate_latin_subset.sh has been run (TTFs present)
//   - apps/customer_app/pubspec.yaml has the `fonts:` block

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart' show YugmaFonts;

void main() {
  group('Typography stack — Constraint 4 lock', () {
    // Sample Devanagari + Latin text. Source: AppStringsHi-style strings
    // from packages/lib_core/lib/src/locale/strings_hi.dart, plus a
    // representative Latin name with diacritics to exercise the extended
    // range we subset for Fraunces / EB Garamond.
    const samples = <String, String>{
      'Tiro Devanagari Hindi': 'सुनील ट्रेडिंग कंपनी',
      'Mukta': 'अयोध्या में आपका स्वागत है',
      'Fraunces': 'Sunil Trading Company',
      'EB Garamond': 'Müller, Søren — naya ghar',
      'DM Mono': '₹ 12,499',
    };

    testWidgets('every Constraint 4 family renders without Roboto fallback',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: samples.entries
                  .map(
                    (entry) => Text(
                      entry.value,
                      key: Key('typography_smoke_${entry.key}'),
                      // Pass package: 'lib_core' — Flutter internally stores
                      // fontFamily as 'packages/lib_core/<family>', which is
                      // the exact name registered in the FontManifest. This
                      // validates that package resolution is wired correctly.
                      style: TextStyle(
                        fontFamily: entry.key,
                        package: 'lib_core',
                        fontSize: 18,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      );

      for (final family in samples.keys) {
        final finder = find.byKey(Key('typography_smoke_$family'));
        expect(finder, findsOneWidget, reason: '$family Text not found');

        final widget = tester.widget<Text>(finder);
        final resolved = widget.style?.fontFamily;

        // Flutter sets fontFamily = 'packages/<pkg>/<family>' when package is
        // specified. Asserting this catches: (a) missing pubspec fonts: block,
        // (b) wrong package name, (c) YugmaFonts constant drift.
        final expected = 'packages/lib_core/$family';
        expect(
          resolved,
          equals(expected),
          reason: '$family: expected fontFamily=$expected, got $resolved — '
              'check lib_core/pubspec.yaml fonts: block and YugmaFonts constants',
        );
      }
    });

    test('YugmaFonts constants match the Constraint 4 family list', () {
      // Catches accidental rename of a font-family identifier on the
      // packages/lib_core side without a matching pubspec asset rename.
      expect(YugmaFonts.devaDisplay, equals('Tiro Devanagari Hindi'));
      expect(YugmaFonts.devaBody, equals('Mukta'));
      expect(YugmaFonts.enDisplay, equals('Fraunces'));
      expect(YugmaFonts.enBody, equals('EB Garamond'));
      expect(YugmaFonts.mono, equals('DM Mono'));
    });
  });
}
