// =============================================================================
// SkuDetailCard — premium furniture product detail page.
//
// Layout:
//   1. Image gallery with page dots (swipe between photos)
//   2. Price section: current selling price
//   3. Product name + description
//   4. Specs table (dimensions, material, finish, warranty)
//   5. Delivery, customization, and shop support signals
//   6. Action buttons: "Add to List" + "Talk to shop"
//
// All strings from AppStrings. All colors via context.yugmaTheme.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../locale/strings_base.dart';
import '../../utils/format_inr.dart';
import '../../models/inventory_sku.dart';
import '../../theme/tokens.dart';
import '../../theme/yugma_theme_extension.dart';

/// Full SKU detail view — image gallery + specs + action buttons.
class SkuDetailCard extends StatefulWidget {
  final InventorySku sku;
  final AppStrings strings;
  final String goldenHourPhotoUrl;
  final String? workingLightPhotoUrl;
  final VoidCallback? onAddToList;
  final VoidCallback? onTalkToBhaiya;
  final VoidCallback? onShare;
  final VoidCallback? onToggleWishlist;

  const SkuDetailCard({
    super.key,
    required this.sku,
    required this.strings,
    required this.goldenHourPhotoUrl,
    this.workingLightPhotoUrl,
    this.onAddToList,
    this.onTalkToBhaiya,
    this.onShare,
    this.onToggleWishlist,
  });

  @override
  State<SkuDetailCard> createState() => _SkuDetailCardState();
}

class _SkuDetailCardState extends State<SkuDetailCard> {
  int _currentImageIndex = 0;

  bool get _isEnglish => widget.strings.localeCode == 'en';

  String _localized(String hi, String en) => _isEnglish ? en : hi;

  String _displayName(InventorySku sku) =>
      _isEnglish ? sku.name : sku.nameDevanagari;

  String _secondaryName(InventorySku sku) =>
      _isEnglish ? sku.nameDevanagari : sku.name;

  List<String> get _imageUrls {
    final urls = <String>[];
    if (widget.goldenHourPhotoUrl.isNotEmpty) {
      urls.add(widget.goldenHourPhotoUrl);
    }
    if (widget.workingLightPhotoUrl != null &&
        widget.workingLightPhotoUrl!.isNotEmpty) {
      urls.add(widget.workingLightPhotoUrl!);
    }
    // Also add any remaining fallback URLs
    for (final url in widget.sku.fallbackPhotoUrls) {
      if (!urls.contains(url)) urls.add(url);
    }
    return urls;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final sku = widget.sku;
    final images = _imageUrls;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── 1. IMAGE GALLERY ──
                  _buildImageGallery(theme, images),

                  // ── 2. PRICE SECTION ──
                  _buildPriceSection(theme, sku),

                  // Divider
                  Divider(height: 1, color: theme.shopDivider),

                  // ── 3. NAME + DESCRIPTION ──
                  _buildProductInfo(theme, sku),

                  // Divider
                  Divider(height: 1, color: theme.shopDivider),

                  // ── 4. SPECS TABLE ──
                  _buildSpecsTable(theme, sku),

                  // Divider
                  Divider(height: 1, color: theme.shopDivider),

                  // ── 5. DELIVERY & TRUST ──
                  _buildTrustSection(theme),

                  const SizedBox(height: 100), // Button clearance
                ],
              ),
            ),
          ),

          // ── 6. STICKY ACTION BUTTONS ──
          _buildStickyButtons(theme, sku),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 1. IMAGE GALLERY — swipeable with page dots
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildImageGallery(YugmaThemeExtension theme, List<String> images) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // Image carousel
        SizedBox(
          height: screenWidth, // 1:1 square
          child: images.isEmpty
              ? Container(
                  color: const Color(0xFFF5F5F5),
                  child: Center(
                    child: Icon(Icons.kitchen_rounded,
                        size: 80, color: theme.shopDivider),
                  ),
                )
              : PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _currentImageIndex = i),
                  itemBuilder: (context, index) {
                    return Image.network(
                      images[index],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFF5F5F5),
                        child: Center(
                          child: Icon(Icons.kitchen_rounded,
                              size: 80, color: theme.shopDivider),
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Back button — top-left
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 8,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
          ),
        ),

        // Share button — top-right
        if (widget.onShare != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 8,
            child: Material(
              color: Colors.white.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onShare!();
                },
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.share_outlined, size: 20),
                ),
              ),
            ),
          ),

        // Wishlist heart — top-right, below share
        if (widget.onToggleWishlist != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 56,
            right: 8,
            child: Material(
              color: Colors.white.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onToggleWishlist!();
                },
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.favorite_border_rounded, size: 20),
                ),
              ),
            ),
          ),

        // Page indicator dots — bottom center
        if (images.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (i) {
                final isActive = i == _currentImageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isActive ? 20 : 8,
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: isActive
                        ? theme.shopPrimary
                        : Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),
          ),

        // Image count badge — bottom-right
        if (images.length > 1)
          Positioned(
            bottom: 12,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentImageIndex + 1}/${images.length}',
                style: const TextStyle(
                  fontFamily: 'DM Mono',
                  fontSize: 11,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 2. PRICE SECTION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildPriceSection(YugmaThemeExtension theme, InventorySku sku) {
    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          // Selling price — large
          Text(
            '\u20B9${formatInr(sku.basePrice)}',
            style: TextStyle(
              fontFamily: YugmaFonts.mono,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: theme.shopTextPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 3. NAME + DESCRIPTION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildProductInfo(YugmaThemeExtension theme, InventorySku sku) {
    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Devanagari name
          Text(
            _displayName(sku),
            style: TextStyle(
              fontFamily: _isEnglish
                  ? theme.fontFamilyEnglishDisplay
                  : theme.fontFamilyDevanagariDisplay,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: theme.shopTextPrimary,
              height: YugmaLineHeights.snug,
            ),
          ),
          const SizedBox(height: 4),
          // English name
          Text(
            _secondaryName(sku),
            style: TextStyle(
              fontFamily: _isEnglish
                  ? theme.fontFamilyDevanagariBody
                  : theme.fontFamilyEnglishBody,
              fontSize: 14,
              color: theme.shopTextSecondary,
            ),
          ),
          if (sku.description.isNotEmpty) ...[
            const SizedBox(height: YugmaSpacing.s4),
            Text(
              sku.description,
              style: TextStyle(
                fontFamily: _isEnglish
                    ? theme.fontFamilyEnglishBody
                    : theme.fontFamilyDevanagariBody,
                fontSize: 14,
                color: theme.shopTextSecondary,
                height: YugmaLineHeights.normal,
              ),
            ),
          ],
          // Negotiable label
          if (sku.negotiableDownTo < sku.basePrice) ...[
            const SizedBox(height: YugmaSpacing.s3),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: theme.shopAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.handshake_outlined,
                      size: 16, color: theme.shopAccent),
                  const SizedBox(width: 6),
                  Text(
                    widget.strings.skuNegotiableLabel,
                    style: TextStyle(
                      fontFamily: theme.fontFamilyDevanagariBody,
                      fontSize: 13,
                      color: theme.shopAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 4. SPECS TABLE — clean showroom-style rows
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSpecsTable(YugmaThemeExtension theme, InventorySku sku) {
    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Text(
            _localized('विवरण', 'Details'),
            style: TextStyle(
              fontFamily: _isEnglish
                  ? theme.fontFamilyEnglishDisplay
                  : theme.fontFamilyDevanagariDisplay,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.shopTextPrimary,
            ),
          ),
          const SizedBox(height: YugmaSpacing.s3),
          // Specs rows
          _SpecRow(
            label: _localized('साइज़', 'Dimensions'),
            value:
                '${sku.dimensions.heightCm} \u00D7 ${sku.dimensions.widthCm} \u00D7 ${sku.dimensions.depthCm} cm',
            theme: theme,
          ),
          _SpecRow(
            label: _localized('सामग्री', 'Material'),
            value: _materialLabel(sku.material),
            theme: theme,
          ),
          _SpecRow(
            label: _localized('कैटेगरी', 'Category'),
            value: _categoryLabel(sku.category),
            theme: theme,
          ),
          _SpecRow(
            label: _localized('फिनिश', 'Finish'),
            value: _finishLabel(sku),
            theme: theme,
          ),
          _SpecRow(
            label: _localized('वारंटी', 'Warranty'),
            value: _localized('दुकान की सर्विस सपोर्ट के साथ',
                'With local shop service support'),
            theme: theme,
          ),
          _SpecRow(
            label: _localized('स्टॉक', 'Stock'),
            value: sku.inStock
                ? _localized('हाँ, उपलब्ध', 'Available')
                : _localized('उपलब्ध नहीं', 'Not available'),
            theme: theme,
            valueColor:
                sku.inStock ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
          ),
          if (sku.stockCount != null)
            _SpecRow(
              label: _localized('संख्या', 'Quantity'),
              value: '${sku.stockCount}',
              theme: theme,
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 5. TRUST SECTION — delivery and shop support signals
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTrustSection(YugmaThemeExtension theme) {
    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: Row(
        children: [
          _TrustItem(
            icon: Icons.local_shipping_outlined,
            label: _localized('घर पर डिलीवरी', 'Home delivery'),
            theme: theme,
          ),
          const SizedBox(width: YugmaSpacing.s6),
          _TrustItem(
            icon: Icons.design_services_outlined,
            label: _localized('कस्टम साइज़ पूछें', 'Ask for custom size'),
            theme: theme,
          ),
          const SizedBox(width: YugmaSpacing.s6),
          _TrustItem(
            icon: Icons.storefront_rounded,
            label: _localized('दुकान से जानकारी', 'Shop support'),
            theme: theme,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 6. STICKY ACTION BUTTONS — pinned at bottom
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildStickyButtons(YugmaThemeExtension theme, InventorySku sku) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        YugmaSpacing.s4,
        YugmaSpacing.s3,
        YugmaSpacing.s4,
        YugmaSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // "Talk to shop" — secondary
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('skuDetailTalkToBhaiyaButton'),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    widget.onTalkToBhaiya?.call();
                  },
                  icon: Icon(Icons.chat_bubble_outline_rounded,
                      size: 18, color: theme.shopPrimary),
                  label: Text(
                    widget.strings.skuTalkToBhaiya,
                    style: TextStyle(
                      fontFamily: _isEnglish
                          ? theme.fontFamilyEnglishBody
                          : theme.fontFamilyDevanagariBody,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.shopPrimary,
                    side: BorderSide(color: theme.shopPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // "Add to List" — primary
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('skuDetailAddToListButton'),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.onAddToList?.call();
                  },
                  icon: const Icon(Icons.add_shopping_cart_rounded,
                      size: 18, color: Colors.white),
                  label: Text(
                    widget.strings.skuAddToList,
                    style: TextStyle(
                      fontFamily: _isEnglish
                          ? theme.fontFamilyEnglishBody
                          : theme.fontFamilyDevanagariBody,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.shopPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _materialLabel(SkuMaterial material) => switch (material) {
        SkuMaterial.steel => _localized('स्टील', 'Steel'),
        SkuMaterial.woodSheesham => _localized('शीशम', 'Sheesham'),
        SkuMaterial.woodTeak => _localized('सागौन', 'Teak'),
        SkuMaterial.plyLaminate => _localized('प्लाई/लैमिनेट', 'Ply/Laminate'),
      };

  String _categoryLabel(SkuCategory category) => switch (category) {
        SkuCategory.steelAlmirah =>
          _localized('स्टील अलमारी', 'Steel wardrobe'),
        SkuCategory.woodenWardrobe =>
          _localized('लकड़ी का वॉर्डरोब', 'Wooden wardrobe'),
        SkuCategory.modular => _localized('मॉड्यूलर', 'Modular'),
        SkuCategory.dressing => _localized('ड्रेसिंग टेबल', 'Dressing table'),
        SkuCategory.sideCabinet => _localized('साइड कैबिनेट', 'Side cabinet'),
        SkuCategory.bed => _localized('बेड', 'Bed'),
        SkuCategory.sofa => _localized('सोफा', 'Sofa'),
        SkuCategory.storage => _localized('स्टोरेज', 'Storage'),
        SkuCategory.shoeRack => _localized('जूता रैक', 'Shoe rack'),
        SkuCategory.roomSet => _localized('रूम सेट', 'Room set'),
      };

  String _finishLabel(InventorySku sku) => switch (sku.material) {
        SkuMaterial.steel =>
          _localized('पाउडर-कोटेड मैट फिनिश', 'Powder-coated matte finish'),
        SkuMaterial.woodSheesham =>
          _localized('वार्म वुड पॉलिश', 'Warm wood polish'),
        SkuMaterial.woodTeak =>
          _localized('प्रीमियम टीक पॉलिश', 'Premium teak polish'),
        SkuMaterial.plyLaminate => _localized(
            'स्क्रैच-रेजिस्टेंट लैमिनेट', 'Scratch-resistant laminate'),
      };
}

/// A single spec row — label: value.
class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final YugmaThemeExtension theme;
  final Color? valueColor;

  const _SpecRow({
    required this.label,
    required this.value,
    required this.theme,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: theme.fontFamilyDevanagariBody,
                fontSize: 13,
                color: theme.shopTextMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: theme.fontFamilyDevanagariBody,
                fontSize: 13,
                color: valueColor ?? theme.shopTextPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Trust item — icon + label.
class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final YugmaThemeExtension theme;

  const _TrustItem({
    required this.icon,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 22, color: theme.shopAccent),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: theme.fontFamilyDevanagariBody,
            fontSize: 10,
            color: theme.shopTextMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
