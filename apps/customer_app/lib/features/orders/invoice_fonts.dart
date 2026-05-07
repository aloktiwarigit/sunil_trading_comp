// =============================================================================
// invoice_fonts.dart
// -----------------------------------------------------------------------------
// Loads the bundled full-glyph TTFs at assets/fonts/full/ for use by the
// `pdf` package during invoice generation (B1.13 / A2). Replaces the
// pre-A2 pw.Font.helvetica() fallback that produced empty boxes for every
// Hindi string in shared invoice PDFs (TODO F021).
//
// Per Codex consultation 2026-05-06: invoice PDFs ship with FULL glyph
// coverage because customer names are arbitrary user input and a missed
// glyph is a correctness bug, not a styling issue. The Flutter UI uses
// the narrow subset TTFs at assets/fonts/subset/; PDFs use the full
// TTFs loaded here.
// =============================================================================

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// Bundle of `pw.Font` instances ready to hand to `InvoiceTemplate`.
///
/// Constraint 4 mapping:
///   * [devaDisplay] ← Tiro Devanagari Hindi (header)
///   * [devaBody] ← Mukta Regular (line items, body)
///   * [devaBodyItalic] ← Mukta Regular (signature; italic synthesized
///     by `pw.TextStyle.fontStyle = pw.FontStyle.italic` because Mukta
///     does not ship a true italic — synthetic slant is acceptable for
///     the single signature line)
///   * [mono] ← DM Mono (prices, project IDs, GST)
class InvoiceFonts {
  const InvoiceFonts({
    required this.devaDisplay,
    required this.devaBody,
    required this.devaBodyItalic,
    required this.mono,
  });

  final pw.Font devaDisplay;
  final pw.Font devaBody;
  final pw.Font devaBodyItalic;
  final pw.Font mono;

  /// Asset paths for the full-glyph TTFs. The TTFs ship with the lib_core
  /// package; rootBundle resolves `packages/<name>/...` to the bundled
  /// asset in the consuming app.
  static const _tiroPath =
      'packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf';
  static const _muktaPath =
      'packages/lib_core/assets/fonts/full/Mukta-Regular.ttf';
  static const _dmMonoPath =
      'packages/lib_core/assets/fonts/full/DMMono-Regular.ttf';

  /// Load the four `pw.Font` instances from the app bundle. Throws if any
  /// asset is missing — callers should let this propagate so the UI can
  /// surface a clear error rather than silently fall back to Helvetica.
  static Future<InvoiceFonts> loadFromBundle() async {
    final tiroBytes = await rootBundle.load(_tiroPath);
    final muktaBytes = await rootBundle.load(_muktaPath);
    final dmMonoBytes = await rootBundle.load(_dmMonoPath);

    final tiro = pw.Font.ttf(tiroBytes);
    final mukta = pw.Font.ttf(muktaBytes);
    final dmMono = pw.Font.ttf(dmMonoBytes);

    return InvoiceFonts(
      devaDisplay: tiro,
      devaBody: mukta,
      // Mukta is reused for the italic role — the `pdf` package supports
      // synthetic italic via TextStyle.fontStyle, and Mukta has no true
      // italic variant on Google Fonts. The signature is the only italic
      // surface in the receipt template.
      devaBodyItalic: mukta,
      mono: dmMono,
    );
  }
}
