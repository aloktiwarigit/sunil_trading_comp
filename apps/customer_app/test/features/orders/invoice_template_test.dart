// =============================================================================
// invoice_template_test.dart
// -----------------------------------------------------------------------------
// Locks the contract that invoice PDFs render Devanagari with bundled
// full-glyph TTFs (Tiro Devanagari Hindi + Mukta + DM Mono) Ã¢â‚¬â€ never via
// the `pdf` package's built-in Helvetica which has zero Devanagari coverage.
//
// This is a regression net for F021 (TODO marker in order_detail_screen.dart
// pre-A2): customers tapping "Share invoice" used to receive a PDF with
// empty boxes for every Hindi string. A2 replaces helvetica() with TTF
// loads via rootBundle. The test asserts both:
//
//   1. Loading the bundled fonts succeeds (rootBundle finds them at the
//      pubspec-declared assets/fonts/full/ paths).
//   2. The InvoiceTemplate accepts those fonts and produces a non-empty
//      PDF byte stream.
//
// We deliberately do NOT compare PDF bytes against a golden file Ã¢â‚¬â€ PDF
// output is non-deterministic (timestamps, internal object ordering). The
// contract that matters is "fonts loaded + PDF generated", not pixel parity.
// =============================================================================

import 'dart:typed_data';

import 'package:customer_app/features/orders/invoice_fonts.dart';
import 'package:customer_app/features/orders/order_detail_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  // rootBundle requires Flutter test bindings.
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InvoiceFonts Ã¢â‚¬â€ Devanagari TTF bundling (A2)', () {
    test('loads all required full-glyph fonts from assets/fonts/full/',
        (() async {
      final fonts = await InvoiceFonts.loadFromBundle();

      // Each font field is a `pw.Font` instance with non-empty glyph data.
      expect(fonts.devaDisplay, isA<pw.Font>());
      expect(fonts.devaBody, isA<pw.Font>());
      expect(fonts.devaBodyItalic, isA<pw.Font>());
      expect(fonts.mono, isA<pw.Font>());
    }));

    test('does NOT use pw.Font.helvetica() for any Devanagari role', () async {
      // Negative assertion: Helvetica has no Devanagari glyphs and was the
      // pre-A2 source of empty-box PDFs (TODO F021). The loader must not
      // fall back to Helvetica when bundle assets are present.
      final fonts = await InvoiceFonts.loadFromBundle();

      final helvetica = pw.Font.helvetica();
      final helveticaName = helvetica.fontName;

      expect(fonts.devaDisplay.fontName, isNot(equals(helveticaName)),
          reason: 'devaDisplay must be Tiro Devanagari Hindi, not Helvetica');
      expect(fonts.devaBody.fontName, isNot(equals(helveticaName)),
          reason: 'devaBody must be Mukta, not Helvetica');
      expect(fonts.devaBodyItalic.fontName, isNot(equals(helveticaName)),
          reason: 'devaBodyItalic must be a Mukta variant, not Helvetica');
    });

    test('full TTF is significantly larger than subset TTF (full coverage)',
        () async {
      // A full-glyph TTF carries the entire Devanagari Unicode block; a
      // subset bundles only the ~200 glyphs we sampled from strings_*.dart.
      // If someone accidentally points loadFromBundle at the subset TTF,
      // PDFs would lose coverage for arbitrary customer names.
      final fullTiro = await rootBundle.load(
          'packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf');
      final fullSize = fullTiro.lengthInBytes;
      // Empirically the full TTF is >300 KB; the subset is <80 KB. Pick a
      // floor that's clearly above the subset to catch a mis-wire.
      expect(fullSize, greaterThan(150 * 1024),
          reason:
              'Full Tiro TTF is suspiciously small ($fullSize bytes) Ã¢â‚¬â€ '
              'pubspec may be bundling the subset by mistake');
    });
  });

  group('InvoiceTemplate Ã¢â‚¬â€ generates PDF bytes with bundled fonts', () {
    test('generate() returns non-empty Uint8List for a sample payload',
        () async {
      final fonts = await InvoiceFonts.loadFromBundle();
      final template = InvoiceTemplate(
        devaDisplayFont: fonts.devaDisplay,
        devaBodyFont: fonts.devaBody,
        devaBodyFontItalic: fonts.devaBodyItalic,
        monoFont: fonts.mono,
      );

      final bytes = await template.generate(_samplePayload());
      expect(bytes, isA<Uint8List>());
      expect(bytes.length, greaterThan(1024),
          reason: 'PDF output is suspiciously small Ã¢â‚¬â€ generation likely '
              'failed silently');
      // PDF magic header.
      expect(bytes[0], equals(0x25)); // %
      expect(bytes[1], equals(0x50)); // P
      expect(bytes[2], equals(0x44)); // D
      expect(bytes[3], equals(0x46)); // F
    });
  });

  group('Order detail receipt reachability', () {
    test('allows receipt for COD committed orders', () {
      final codCommitted = _samplePayload().project.copyWith(
            state: ProjectState.committed,
            paymentMethod: 'cod',
          );
      final upiCommitted = _samplePayload().project.copyWith(
            state: ProjectState.committed,
            paymentMethod: 'upi',
          );

      expect(canDownloadReceipt(codCommitted), isTrue);
      expect(canDownloadReceipt(upiCommitted), isFalse);
    });
  });
}

InvoicePayload _samplePayload() {
  final shopTokens = ShopThemeTokens.demoShopDefault();
  final project = Project(
    projectId: 'test_project_123456',
    shopId: 'aarav-living-furniture',
    customerId: 'test_customer_id',
    customerUid: 'test_customer_uid',
    state: ProjectState.committed,
    createdAt: DateTime(2026, 5, 6, 10, 0),
    committedAt: DateTime(2026, 5, 6, 14, 30),
    lineItems: const [
      LineItem(
        lineItemId: 'li_1',
        skuId: 'sku_almirah_5door',
        skuName:
            'Ã Â¤ÂªÃ Â¤Â¾Ã Â¤ÂÃ Â¤Å¡ Ã Â¤Â¦Ã Â¤Â°Ã Â¤ÂµÃ Â¤Â¾Ã Â¤Å“Ã Â¤Â¼Ã Â¥â€¡ Ã Â¤ÂµÃ Â¤Â¾Ã Â¤Â²Ã Â¥â‚¬ Ã Â¤â€¦Ã Â¤Â²Ã Â¤Â®Ã Â¤Â¾Ã Â¤Â°Ã Â¥â‚¬',
        quantity: 1,
        unitPriceInr: 12499,
      ),
    ],
    totalAmount: 12499,
    paymentMethod: 'upi',
  );
  return InvoicePayload(
    project: project,
    shopTokens: shopTokens,
    // Mixed Devanagari + Latin diacritic Ã¢â‚¬â€ exercises full glyph coverage.
    customerDisplayName: 'MÃƒÂ¼ller Ã Â¤ÂªÃ Â¤Â¾Ã Â¤Â£Ã Â¤Â¿Ã Â¤Â¨Ã Â¥â‚¬',
  );
}
