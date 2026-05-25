// =============================================================================
// ShopThemeTokens — the multi-tenant theme document.
//
// One ShopThemeTokens document lives at /shops/{shopId}/theme/current
// in Firestore per SAD §5 schema. Loaded at app boot via the
// ThemeLoader (lands in Sprint 2 alongside B1.2); consumed by
// YugmaThemeExtension to build the live ThemeData.
//
// Adding a new shop = adding a new ShopThemeTokens document. NO code change.
// This is the strangler-fig pattern's actual on-ramp for shop #2 onboarding.
//
// Per ADR-003 + ADR-008: every visual decision in the app reads from a
// token here, never hardcoded. The synthetic shop_0 tenant has deliberately
// ugly colors so cross-tenant leakage is visually obvious in screenshots.
//
// Ported faithfully from `_bmad-output/planning-artifacts/frontend-design-
// bundle/lib_core/theme/shop_theme_tokens.dart` during Phase 2.0 Wave 1.
//
// Demo defaults use a fictional furniture-shop identity. Real shops override
// these values by writing their own `/shops/{shopId}/theme/current` document.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop_theme_tokens.freezed.dart';
part 'shop_theme_tokens.g.dart';

/// The multi-tenant theme document at `/shops/{shopId}/theme/current`.
///
/// Every visual decision in the app reads from a field here rather than
/// hardcoding. Adding a new shop is zero-code — create a new Firestore
/// document with the shop's tokens and the theme loader picks it up at
/// next boot.
@freezed
class ShopThemeTokens with _$ShopThemeTokens {
  /// Construct a ShopThemeTokens record. All fields are required — there
  /// is no partial theme. Defaults for the demo furniture shop are available
  /// via [demoFurnitureDefault]; synthetic testing defaults via
  /// [syntheticShop0].
  const factory ShopThemeTokens({
    /// Slug — matches the document ID at /shops/{shopId}.
    /// e.g., "aarav-living-furniture"
    required String shopId,

    /// Devanagari display name — used in app bars, hero, splash.
    /// e.g., "आरव लिविंग फर्नीचर"
    required String brandName,

    /// English display name — used when locale toggle is English.
    /// e.g., "Aarav Living Furniture"
    required String brandNameEnglish,

    /// Owner/team display name — e.g., "आरव लिविंग टीम".
    /// Used in the Shopkeeper Presence Dock + chat thread sender label.
    required String ownerName,

    /// Tagline in Devanagari for hero + landing.
    required String taglineDevanagari,

    /// Tagline in English (italic Fraunces in display).
    required String taglineEnglish,

    // ─── Color tokens ──────────────────────────
    // All as hex strings (parsed by YugmaThemeExtension) for easy
    // editing in the ops app Settings screen and easy storage in JSON

    /// Primary sheesham brown hex (e.g., "#6B3410").
    required String primaryColorHex,

    /// Deep sheesham hover/pressed hex.
    required String primaryDeepColorHex,

    /// Secondary saddle brown hex.
    required String secondaryColorHex,

    /// Antique brass accent hex.
    required String accentColorHex,

    /// Brighter brass glow hex.
    required String accentGlowColorHex,

    /// Oxblood commit hex — RESERVED for commit/payment/udhaar moments.
    required String commitColorHex,

    /// Aged cream background hex.
    required String backgroundColorHex,

    /// Card/panel surface hex.
    required String surfaceColorHex,

    /// Primary text hex (warm near-black).
    required String textPrimaryColorHex,

    /// Text on primary-colored surfaces (cream on dark).
    required String textOnPrimaryColorHex,

    // ─── Font tokens ──────────────────────────
    // Defaults to Tiro Devanagari Hindi / Mukta / Fraunces / EB Garamond
    // but each shop CAN override (e.g., a Bengali shop in v1.5 might
    // swap to Tiro Bangla)

    /// Devanagari display font family name.
    required String fontFamilyDevanagariDisplay,

    /// Devanagari body font family name.
    required String fontFamilyDevanagariBody,

    /// English display font family name.
    required String fontFamilyEnglishDisplay,

    /// English body font family name.
    required String fontFamilyEnglishBody,

    // ─── Asset references ──────────────────────────

    /// Cloudinary public ID OR Cloud Storage path for shopkeeper face.
    /// Empty string triggers the D4 Devanagari-initial fallback per
    /// frontend-design-bundle.
    required String shopkeeperFaceUrl,

    /// Cloud Storage path fragment for the greeting voice note.
    /// Format: `{voiceNoteId}` — the full path is constructed via
    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
    required String greetingVoiceNoteId,

    // ─── Identity ──────────────────────────

    /// City the shop is located in (e.g., "Jaipur").
    required String city,

    /// Market area / neighborhood (e.g., "Vaishali Nagar").
    required String marketArea,

    /// Year the shop was established.
    required int establishedYear,

    /// E.164 WhatsApp number for wa.me deep links.
    required String whatsappNumberE164,

    /// UPI VPA for payment intents (e.g., "shopkeeper@oksbi").
    required String upiVpa,

    /// GST registration number (nullable — not every shop has one).
    required String? gstNumber,

    // ─── Bank details (C3.7 — nullable, hidden if absent) ──────────────
    /// Bank account number for direct transfer. Null = option hidden.
    String? bankAccountNumber,

    /// IFSC code.
    String? bankIfsc,

    /// Account holder name (may differ from brandName).
    String? bankAccountHolderName,

    /// Bank branch name.
    String? bankBranch,

    // ─── Versioning (for cache invalidation) ──────────────────────────

    /// Bumped on every Settings save by the shopkeeper.
    /// Customer app re-fetches if local cached version != Firestore version.
    required int version,

    /// Server timestamp of last write.
    required DateTime updatedAt,
  }) = _ShopThemeTokens;

  /// JSON round-trip for Firestore serialization.
  factory ShopThemeTokens.fromJson(Map<String, dynamic> json) =>
      _$ShopThemeTokensFromJson(json);

  // ─── Default tokens for the fictional demo furniture shop ──────────
  //
  // These are the working defaults shipped in the app binary as a
  // fallback. The runtime app fetches the live document from Firestore
  // and overrides these on first successful read.
  //
  /// Compile-time defaults for the fictional demo furniture shop. Used as
  /// fallback when Firestore is unreachable on first launch.
  static ShopThemeTokens demoFurnitureDefault() => ShopThemeTokens(
        shopId: 'aarav-living-furniture',
        brandName: 'आरव लिविंग फर्नीचर',
        brandNameEnglish: 'Aarav Living Furniture',
        ownerName: 'आरव लिविंग टीम',
        taglineDevanagari: 'अलमारी से पूरे घर तक',
        taglineEnglish: 'Rooms styled for modern Indian homes.',
        primaryColorHex: '#355E56',
        primaryDeepColorHex: '#1F403A',
        secondaryColorHex: '#8A6A3E',
        accentColorHex: '#C69B4A',
        accentGlowColorHex: '#E7C66D',
        commitColorHex: '#8E3B46',
        backgroundColorHex: '#F7F4ED',
        surfaceColorHex: '#FFFFFF',
        textPrimaryColorHex: '#171B1A',
        textOnPrimaryColorHex: '#FFFFFF',
        fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
        fontFamilyDevanagariBody: 'Mukta',
        fontFamilyEnglishDisplay: 'Fraunces',
        fontFamilyEnglishBody: 'EB Garamond',
        shopkeeperFaceUrl: '',
        greetingVoiceNoteId: '',
        city: 'Jaipur',
        marketArea: 'Vaishali Nagar',
        establishedYear: 2016,
        whatsappNumberE164: '+91XXXXXXXXXX',
        upiVpa: 'demo@oksbi',
        gstNumber: null,
        bankAccountNumber: null,
        bankIfsc: null,
        bankAccountHolderName: null,
        bankBranch: null,
        version: 2,
        updatedAt: DateTime(2026, 5, 24),
      );

  /// Compatibility alias for older tests and call sites.
  static ShopThemeTokens demoShopDefault() => demoFurnitureDefault();

  // ─── Generic fallback for unknown shops ─────────────────────────────
  //
  // Used by OnboardingController when Firestore is unreachable and the
  // shopId is not a known compile-time tenant.

  /// Returns tenant-specific compile-time defaults for known shops;
  /// generic furniture-shop branding for any unknown shopId.
  static ShopThemeTokens fallbackForShopId(String shopId) {
    if (shopId == 'aarav-living-furniture') return demoFurnitureDefault();
    if (shopId == 'shop_0') return syntheticShop0();
    return ShopThemeTokens(
      shopId: shopId,
      brandName: 'फर्नीचर स्टोर',
      brandNameEnglish: 'Furniture Store',
      ownerName: 'दुकान टीम',
      taglineDevanagari: 'घर के लिए चुना हुआ फर्नीचर',
      taglineEnglish: 'Curated furniture for your home',
      primaryColorHex: '#355E56',
      primaryDeepColorHex: '#1F403A',
      secondaryColorHex: '#8A6A3E',
      accentColorHex: '#C69B4A',
      accentGlowColorHex: '#E7C66D',
      commitColorHex: '#8E3B46',
      backgroundColorHex: '#F7F4ED',
      surfaceColorHex: '#FFFFFF',
      textPrimaryColorHex: '#171B1A',
      textOnPrimaryColorHex: '#FFFFFF',
      fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
      fontFamilyDevanagariBody: 'Mukta',
      fontFamilyEnglishDisplay: 'Fraunces',
      fontFamilyEnglishBody: 'EB Garamond',
      shopkeeperFaceUrl: '',
      greetingVoiceNoteId: '',
      city: '',
      marketArea: '',
      establishedYear: 2024,
      whatsappNumberE164: '',
      upiVpa: '',
      gstNumber: null,
      version: 1,
      updatedAt: DateTime.utc(2024),
    );
  }

  // ─── Synthetic shop_0 tenant — for cross-tenant integrity testing ───
  //
  // Per ADR-012: this tenant is maintained continuously from day one
  // of v1 development. The colors are DELIBERATELY UGLY so any
  // accidental cross-tenant leakage is immediately visible in screenshots.
  // If shop_0 ever appears in a real screenshot, the bug is obvious.

  /// Synthetic shop_0 tenant defaults — deliberately ugly colors so any
  /// cross-tenant leakage is visually obvious. Used by the cross-tenant
  /// integrity test per ADR-012.
  static ShopThemeTokens syntheticShop0() => ShopThemeTokens(
        shopId: 'shop_0',
        brandName: 'TEST SHOP — DO NOT DISPLAY',
        brandNameEnglish: 'CROSS-TENANT INTEGRITY TEST TENANT',
        ownerName: 'shop_0_test_user',
        taglineDevanagari: 'यह शो नहीं होना चाहिए',
        taglineEnglish: 'IF YOU SEE THIS, FILE A P0 BUG',
        primaryColorHex: '#FF00FF', // ugly magenta
        primaryDeepColorHex: '#CC00CC',
        secondaryColorHex: '#00FF00', // ugly green
        accentColorHex: '#FFFF00', // ugly yellow
        accentGlowColorHex: '#FFFF66',
        commitColorHex: '#00FFFF', // ugly cyan
        backgroundColorHex: '#FF00FF',
        surfaceColorHex: '#FFFF00',
        textPrimaryColorHex: '#000000',
        textOnPrimaryColorHex: '#FFFFFF',
        fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
        fontFamilyDevanagariBody: 'Mukta',
        fontFamilyEnglishDisplay: 'Fraunces',
        fontFamilyEnglishBody: 'EB Garamond',
        shopkeeperFaceUrl: '',
        greetingVoiceNoteId: 'vn_test_silence_1sec',
        city: 'TEST',
        marketArea: 'TEST',
        establishedYear: 2026,
        whatsappNumberE164: '+10000000000',
        upiVpa: 'test@test',
        gstNumber: null,
        bankAccountNumber: '0000000000',
        bankIfsc: 'TEST0000000',
        bankAccountHolderName: 'TEST SHOP OWNER',
        bankBranch: 'TEST BRANCH',
        version: 1,
        updatedAt: DateTime(2026, 4, 11),
      );
}
