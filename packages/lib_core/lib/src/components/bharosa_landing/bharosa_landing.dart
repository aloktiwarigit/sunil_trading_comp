// ═══════════════════════════════════════════════════════════════════════════
// BharosaLanding — "Editorial Showroom" landing screen.
//
// Aesthetic: aspirational furniture storefront with image-dominant browsing,
// compact discovery shortcuts, and a showroom welcome moment.
//
// Layout rhythm (intentional pacing — dense→breathe→dense→breathe):
//   1. Header bar (dense — compact, functional)
//   2. Hero carousel (BREATHE — full-bleed, aspirational)
//   3. Category circles (dense — quick scan, functional)
//   4. Voice greeting (BREATHE — warm, personal, unique)
//   5. Product grid (dense — shopping mode, browsing)
//   6. Trust footer (BREATHE — confidence, closure)
//
// ALL strings from AppStrings. ALL theme from context.yugmaTheme.
// ═══════════════════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../locale/strings_base.dart';
import '../../models/inventory_sku.dart';
import '../../theme/tokens.dart';
import '../../theme/yugma_theme_extension.dart';
import 'shopkeeper_face_frame.dart';
import 'shopkeeper_presence_dock.dart';

/// Data class for the curated shortlist preview tiles.
class CuratedShortlistPreview {
  final String occasionTag;
  final String occasionLabel;
  final String occasionLabelEnglish;
  final int skuCount;
  final String? imageUrl;

  const CuratedShortlistPreview({
    required this.occasionTag,
    required this.occasionLabel,
    this.occasionLabelEnglish = '',
    required this.skuCount,
    this.imageUrl,
  });
}

/// The Bharosa landing screen — first screen every customer sees.
class BharosaLanding extends StatefulWidget {
  final void Function(String occasionTag) onShortlistTap;
  final VoidCallback onGreetingPlay;
  final bool autoPlayGreeting;
  final VoidCallback onPresenceVoiceNote;
  final List<CuratedShortlistPreview> previewShortlists;
  final AppStrings strings;
  final bool hasGreetingVoiceNote;
  final int greetingDurationSeconds;
  final VoidCallback? onLocaleToggle;
  final String currentLocaleCode;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onMyListTap;
  final VoidCallback? onOrdersTap;
  final VoidCallback? onUdhaarTap;
  final String? shopLifecycle;
  final DateTime? dpdpRetentionUntil;
  final VoidCallback? onDeactivationFaqTap;
  final String presenceStatus;
  final String presenceMessage;
  final Widget? deactivationBanner;
  final Widget? presenceBanner;
  final List<InventorySku> featuredProducts;
  final void Function(String skuId)? onProductTap;
  final void Function(InventorySku sku)? onWishlistTap;

  const BharosaLanding({
    super.key,
    required this.onShortlistTap,
    required this.onGreetingPlay,
    required this.autoPlayGreeting,
    required this.onPresenceVoiceNote,
    required this.previewShortlists,
    required this.strings,
    this.hasGreetingVoiceNote = false,
    this.greetingDurationSeconds = 0,
    this.onLocaleToggle,
    this.currentLocaleCode = 'hi',
    this.onRefresh,
    this.onMyListTap,
    this.onOrdersTap,
    this.onUdhaarTap,
    this.shopLifecycle,
    this.dpdpRetentionUntil,
    this.onDeactivationFaqTap,
    this.presenceStatus = 'available',
    this.presenceMessage = '',
    this.deactivationBanner,
    this.presenceBanner,
    this.featuredProducts = const [],
    this.onProductTap,
    this.onWishlistTap,
  });

  @override
  State<BharosaLanding> createState() => _BharosaLandingState();
}

class _BharosaLandingState extends State<BharosaLanding>
    with SingleTickerProviderStateMixin {
  bool _isMuted = false;
  late final AnimationController _entranceController;
  late final PageController _bannerController;
  Timer? _bannerTimer;
  int _currentBannerPage = 0;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bannerController = PageController(viewportFraction: 0.94);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _entranceController.forward();
      if (widget.autoPlayGreeting && widget.hasGreetingVoiceNote && !_isMuted) {
        Future.delayed(
          const Duration(milliseconds: 800),
          widget.onGreetingPlay,
        );
      }
      _startBannerAutoScroll();
    });
  }

  void _startBannerAutoScroll() {
    if (widget.featuredProducts.length <= 1) return;
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      _currentBannerPage =
          (_currentBannerPage + 1) % widget.featuredProducts.take(4).length;
      _bannerController.animateToPage(
        _currentBannerPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  // ── Occasion → accent color mapping ──
  static Color _occasionColor(String tag) => switch (tag) {
        'shaadi' => const Color(0xFFD81B60),
        'naya_ghar' => const Color(0xFF2E7D32),
        'beti_ka_ghar' => const Color(0xFFE65100),
        'replacement' => const Color(0xFF3949AB),
        'budget' => const Color(0xFF00796B),
        _ => const Color(0xFF546E7A),
      };

  String _localized(String hi, String en) =>
      widget.currentLocaleCode == 'en' ? en : hi;

  String _displayFont(YugmaThemeExtension theme) =>
      widget.currentLocaleCode == 'en'
          ? theme.fontFamilyEnglishDisplay
          : theme.fontFamilyDevanagariDisplay;

  String _bodyFont(YugmaThemeExtension theme) =>
      widget.currentLocaleCode == 'en'
          ? theme.fontFamilyEnglishBody
          : theme.fontFamilyDevanagariBody;

  String _brandName(YugmaThemeExtension theme) =>
      widget.currentLocaleCode == 'en'
          ? theme.brandNameEnglish
          : theme.brandName;

  String _tagline(YugmaThemeExtension theme) => widget.currentLocaleCode == 'en'
      ? theme.taglineEnglish
      : theme.taglineDevanagari;

  String _categoryLabel(CuratedShortlistPreview preview) =>
      widget.currentLocaleCode == 'en' &&
              preview.occasionLabelEnglish.isNotEmpty
          ? preview.occasionLabelEnglish
          : preview.occasionLabel;

  String? _previewImageUrl(CuratedShortlistPreview preview) {
    if (preview.imageUrl != null && preview.imageUrl!.isNotEmpty) {
      return preview.imageUrl;
    }
    final preferredSkuId = _preferredPreviewSkuId(preview.occasionTag);
    if (preferredSkuId != null) {
      for (final product in widget.featuredProducts) {
        if (product.skuId == preferredSkuId &&
            product.fallbackPhotoUrls.isNotEmpty) {
          return product.fallbackPhotoUrls.first;
        }
      }
    }
    for (final product in widget.featuredProducts) {
      if (product.occasionTags.contains(preview.occasionTag) &&
          product.fallbackPhotoUrls.isNotEmpty) {
        return product.fallbackPhotoUrls.first;
      }
    }
    for (final product in widget.featuredProducts) {
      if (product.fallbackPhotoUrls.isNotEmpty) {
        return product.fallbackPhotoUrls.first;
      }
    }
    return null;
  }

  static String? _preferredPreviewSkuId(String occasionTag) =>
      switch (occasionTag) {
        'shaadi' => 'demo-wedding-bedroom-set',
        'naya_ghar' => 'demo-new-home-package',
        'beti_ka_ghar' => 'demo-queen-storage-bed',
        'replacement' => 'demo-sliding-wardrobe',
        'budget' => 'demo-budget-storage-set',
        'ladies' => 'demo-led-dressing',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final years = DateTime.now().year - theme.establishedYear;
    final products = widget.featuredProducts;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5), // Neutral warm grey
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── 0. Deactivation Banner ──
                      if (widget.deactivationBanner != null)
                        widget.deactivationBanner!,

                      // ── 1. HEADER BAR ──
                      _HeaderBar(
                        theme: theme,
                        entranceController: _entranceController,
                        currentLocaleCode: widget.currentLocaleCode,
                        onLocaleToggle: widget.onLocaleToggle,
                      ),

                      // ── 1b. Presence Banner ──
                      if (widget.presenceBanner != null) widget.presenceBanner!,

                      // ── 2. HERO CAROUSEL ──
                      if (products.isNotEmpty)
                        _buildBannerCarousel(theme, products),

                      // ── 3. TRUST CHIPS ──
                      _buildTrustChips(theme, years),

                      // ── 4. CATEGORY CIRCLES ──
                      if (widget.previewShortlists.isNotEmpty)
                        _buildCategoryStrip(theme),

                      // ── 5. PRODUCT GRID ──
                      if (products.isNotEmpty)
                        _buildProductGrid(theme, products),

                      // ── 6. VOICE GREETING (the warm moment) ──
                      if (widget.hasGreetingVoiceNote)
                        _buildVoiceGreeting(theme),

                      // ── 7. TRUST FOOTER ──
                      _buildTrustFooter(theme, years),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
              // Dock
              ShopkeeperPresenceDock(
                onVoiceNote: widget.onPresenceVoiceNote,
                strings: widget.strings,
                presenceStatus: widget.presenceStatus,
                onMyListTap: widget.onMyListTap,
                onOrdersTap: widget.onOrdersTap,
                onUdhaarTap: widget.onUdhaarTap,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 2. HERO CAROUSEL — Myntra-style peek carousel with depth
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildBannerCarousel(
      YugmaThemeExtension theme, List<InventorySku> products) {
    final bannerItems = products.take(4).toList();
    if (bannerItems.isEmpty) return const SizedBox.shrink();

    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.15, 0.7, curve: Curves.easeOut),
      ),
      child: Column(
        children: [
          const SizedBox(height: YugmaSpacing.s2),
          SizedBox(
            height: 318,
            child: PageView.builder(
              controller: _bannerController,
              itemCount: bannerItems.length,
              onPageChanged: (i) => setState(() => _currentBannerPage = i),
              itemBuilder: (context, index) {
                final product = bannerItems[index];
                final imageUrl = product.fallbackPhotoUrls.isNotEmpty
                    ? product.fallbackPhotoUrls.first
                    : null;

                return _ScaleOnScroll(
                  controller: _bannerController,
                  index: index,
                  currentPage: _currentBannerPage,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.onProductTap?.call(product.skuId);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Product image — full bleed
                          if (imageUrl != null)
                            Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) =>
                                  progress == null
                                      ? child
                                      : _BannerPlaceholder(theme: theme),
                              errorBuilder: (_, __, ___) =>
                                  _BannerPlaceholder(theme: theme),
                            )
                          else
                            _BannerPlaceholder(theme: theme),

                          // Cinematic gradient — stronger, more dramatic
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  stops: const [0.0, 0.42, 1.0],
                                  colors: [
                                    Colors.black.withValues(alpha: 0.58),
                                    Colors.black.withValues(alpha: 0.08),
                                    Colors.black.withValues(alpha: 0.72),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Premium category signal — top-left
                          Positioned(
                            left: 18,
                            right: 96,
                            top: 18,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _localized(
                                    'पूरे घर के लिए फर्नीचर',
                                    'Furniture for every room',
                                  ),
                                  style: TextStyle(
                                    fontFamily: _displayFont(theme),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: YugmaLineHeights.tight,
                                    shadows: const [
                                      Shadow(
                                        offset: Offset(0, 1),
                                        blurRadius: 8,
                                        color: Color(0x66000000),
                                      ),
                                    ],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _localized(
                                    'क्यूरेटेड रूम सेट, वार्डरोब, बेड और सोफा',
                                    'Curated room sets, wardrobes, beds and sofas',
                                  ),
                                  style: TextStyle(
                                    fontFamily: _bodyFont(theme),
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.84),
                                    height: YugmaLineHeights.snug,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // Floating price badge — top-right
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Text(
                                '\u20B9${_formatPrice(product.basePrice)}',
                                style: TextStyle(
                                  fontFamily: YugmaFonts.mono,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: theme.shopPrimary,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ),

                          // Product name + CTA — bottom
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 18,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        widget.currentLocaleCode == 'en'
                                            ? product.name
                                            : product.nameDevanagari,
                                        style: TextStyle(
                                          fontFamily: _displayFont(theme),
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          height: YugmaLineHeights.tight,
                                          shadows: const [
                                            Shadow(
                                              offset: Offset(0, 1),
                                              blurRadius: 6,
                                              color: Color(0x66000000),
                                            ),
                                          ],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (product.description.isNotEmpty)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 3),
                                          child: Text(
                                            product.description,
                                            style: TextStyle(
                                              fontFamily: _bodyFont(theme),
                                              fontSize: 12,
                                              color: Colors.white
                                                  .withValues(alpha: 0.8),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // CTA pill
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _localized('देखिए', 'View'),
                                    style: TextStyle(
                                      fontFamily: _bodyFont(theme),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: theme.shopPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Page indicator — pill style like Myntra
          if (bannerItems.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(bannerItems.length, (i) {
                  final isActive = i == _currentBannerPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    width: isActive ? 24 : 8,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? theme.shopPrimary
                          : theme.shopPrimary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrustChips(YugmaThemeExtension theme, int years) {
    final chips = [
      (
        icon: Icons.verified_rounded,
        label: _localized('$years+ साल', '$years+ years'),
      ),
      (
        icon: Icons.location_on_outlined,
        label: '${theme.marketArea}, ${theme.city}',
      ),
      (
        icon: Icons.local_shipping_outlined,
        label: _localized('घर पर डिलीवरी', 'Home delivery'),
      ),
    ];

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
      alignment: Alignment.centerLeft,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: YugmaSpacing.s2),
        itemBuilder: (context, index) {
          final chip = chips[index];
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: YugmaSpacing.s3,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(YugmaRadius.pill),
              border: Border.all(color: theme.shopDivider),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(chip.icon, size: 16, color: theme.shopPrimary),
                const SizedBox(width: 6),
                Text(
                  chip.label,
                  style: TextStyle(
                    fontFamily: _bodyFont(theme),
                    fontSize: 12,
                    color: theme.shopTextPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 3. CATEGORY STRIP — Flipkart-style clean circles
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildCategoryStrip(YugmaThemeExtension theme) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 0.85, curve: Curves.easeOut),
      ),
      child: Container(
        margin: const EdgeInsets.only(top: YugmaSpacing.s2),
        padding:
            const EdgeInsets.fromLTRB(0, YugmaSpacing.s3, 0, YugmaSpacing.s4),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.strings.shortlistPreviewHeadline(
                        _brandName(theme),
                      ),
                      style: TextStyle(
                        fontFamily: _displayFont(theme),
                        fontSize: 18,
                        color: theme.shopTextPrimary,
                        fontWeight: FontWeight.w700,
                        height: YugmaLineHeights.tight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    _localized('रूम एडिट', 'Room edits'),
                    style: TextStyle(
                      fontFamily: _bodyFont(theme),
                      fontSize: 12,
                      color: theme.shopPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: YugmaSpacing.s3),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
                itemCount: widget.previewShortlists.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: YugmaSpacing.s3),
                itemBuilder: (context, index) {
                  final preview = widget.previewShortlists[index];
                  final imageUrl = _previewImageUrl(preview);
                  final color = _occasionColor(preview.occasionTag);

                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.onShortlistTap(preview.occasionTag);
                    },
                    child: SizedBox(
                      width: 126,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (imageUrl != null)
                              Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) =>
                                    progress == null
                                        ? child
                                        : _TileImageLoading(color: color),
                                errorBuilder: (_, __, ___) =>
                                    _TileImageLoading(color: color),
                              )
                            else
                              _TileImageLoading(color: color),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.08),
                                    Colors.black.withValues(alpha: 0.62),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 10,
                              right: 10,
                              bottom: 10,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _categoryLabel(preview),
                                    style: TextStyle(
                                      fontFamily: _displayFont(theme),
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      height: YugmaLineHeights.tight,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _localized(
                                      '${preview.skuCount} पीस',
                                      '${preview.skuCount} pieces',
                                    ),
                                    style: TextStyle(
                                      fontFamily: _bodyFont(theme),
                                      fontSize: 11,
                                      color:
                                          Colors.white.withValues(alpha: 0.86),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 4. VOICE GREETING — warm personal moment
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildVoiceGreeting(YugmaThemeExtension theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        YugmaSpacing.s4,
        YugmaSpacing.s5,
        YugmaSpacing.s4,
        0,
      ),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            widget.onGreetingPlay();
          },
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.shopPrimary,
                  theme.shopPrimaryDeep,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(YugmaSpacing.s4),
              child: Row(
                children: [
                  // Face — large enough to feel personal
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const ShopkeeperFaceFrame(size: 48),
                  ),
                  const SizedBox(width: YugmaSpacing.s3),
                  // Text content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.strings.greetingCardTitle,
                          style: TextStyle(
                            fontFamily: _displayFont(theme),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.strings.greetingVoiceNoteSublabel(
                            _brandName(theme),
                            widget.greetingDurationSeconds,
                          ),
                          style: TextStyle(
                            fontFamily: _bodyFont(theme),
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: YugmaSpacing.s2),
                  // Waveform bars + play circle
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Mini waveform
                      ...([
                        5.0,
                        12.0,
                        7.0,
                        16.0,
                        9.0,
                        13.0,
                        6.0
                      ].map((h) => Container(
                            width: 2.5,
                            height: h,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color:
                                  theme.shopAccentGlow.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ))),
                      const SizedBox(width: 10),
                      // Play circle
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(
                          _isMuted
                              ? Icons.volume_off_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 5. PRODUCT GRID — image-dominant storefront browsing.
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildProductGrid(
      YugmaThemeExtension theme, List<InventorySku> products) {
    final visibleProducts = products.take(10).toList();
    return Container(
      margin: const EdgeInsets.only(top: YugmaSpacing.s2),
      padding:
          const EdgeInsets.fromLTRB(0, YugmaSpacing.s3, 0, YugmaSpacing.s4),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.strings.skuTopPickBadge,
                    style: TextStyle(
                      fontFamily: _displayFont(theme),
                      fontSize: 18,
                      color: theme.shopTextPrimary,
                      fontWeight: FontWeight.w700,
                      height: YugmaLineHeights.tight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  _localized('शोरूम से चुना', 'Showroom picked'),
                  style: TextStyle(
                    fontFamily: _bodyFont(theme),
                    fontSize: 12,
                    color: theme.shopTextMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: YugmaSpacing.s3),
          SizedBox(
            height: 340,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
              itemCount: visibleProducts.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: YugmaSpacing.s3),
              itemBuilder: (context, index) {
                final product = visibleProducts[index];
                return _ProductCard(
                  product: product,
                  width: 164,
                  theme: theme,
                  currentLocaleCode: widget.currentLocaleCode,
                  onWishlistTap: widget.onWishlistTap == null
                      ? null
                      : () => widget.onWishlistTap!(product),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    widget.onProductTap?.call(product.skuId);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // 6. TRUST FOOTER — confidence & closure
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildTrustFooter(YugmaThemeExtension theme, int years) {
    return Padding(
      padding: const EdgeInsets.only(
        top: YugmaSpacing.s6,
        bottom: YugmaSpacing.s2,
        left: YugmaSpacing.s4,
        right: YugmaSpacing.s4,
      ),
      child: Column(
        children: [
          // Three trust columns
          Row(
            children: [
              _TrustColumn(
                icon: Icons.verified_rounded,
                value: '$years+',
                label: _localized(
                  '\u0938\u093E\u0932 \u0915\u093E \u0905\u0928\u0941\u092D\u0935',
                  'years experience',
                ),
                theme: theme,
                fontFamily: _bodyFont(theme),
              ),
              Container(
                width: 1,
                height: 36,
                color: theme.shopDivider,
              ),
              _TrustColumn(
                icon: Icons.storefront_rounded,
                value: theme.marketArea,
                label: theme.city,
                theme: theme,
                fontFamily: _bodyFont(theme),
              ),
              Container(
                width: 1,
                height: 36,
                color: theme.shopDivider,
              ),
              _TrustColumn(
                icon: Icons.local_shipping_outlined,
                value: _localized(
                  '\u0921\u093F\u0932\u0940\u0935\u0930\u0940',
                  'Delivery',
                ),
                label: _localized('\u0918\u0930 \u092A\u0930', 'Home'),
                theme: theme,
                fontFamily: _bodyFont(theme),
              ),
            ],
          ),
          const SizedBox(height: YugmaSpacing.s5),
          // Brand lockup
          Text(
            _brandName(theme),
            style: TextStyle(
              fontFamily: _displayFont(theme),
              fontSize: 14,
              color: theme.shopTextMuted.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _tagline(theme),
            style: TextStyle(
              fontFamily: _bodyFont(theme),
              fontSize: 11,
              color: theme.shopTextMuted.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  /// Format price with Indian comma grouping (1,23,456).
  static String _formatPrice(int price) {
    if (price < 1000) return '$price';
    final str = price.toString();
    final last3 = str.substring(str.length - 3);
    var rest = str.substring(0, str.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},${last3}';
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// EXTRACTED WIDGETS — clean separation for readability
// ═══════════════════════════════════════════════════════════════════════════

/// Compact header bar for the customer storefront.
class _HeaderBar extends StatelessWidget {
  final YugmaThemeExtension theme;
  final AnimationController entranceController;
  final String currentLocaleCode;
  final VoidCallback? onLocaleToggle;

  const _HeaderBar({
    required this.theme,
    required this.entranceController,
    required this.currentLocaleCode,
    this.onLocaleToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isEnglish = currentLocaleCode == 'en';
    final brandName = isEnglish ? theme.brandNameEnglish : theme.brandName;
    final displayFont = isEnglish
        ? theme.fontFamilyEnglishDisplay
        : theme.fontFamilyDevanagariDisplay;
    final bodyFont = isEnglish
        ? theme.fontFamilyEnglishBody
        : theme.fontFamilyDevanagariBody;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        YugmaSpacing.s4,
        YugmaSpacing.s2,
        YugmaSpacing.s4,
        YugmaSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: theme.shopSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: entranceController,
                  curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
                ),
                child: const ShopkeeperFaceFrame(size: 34),
              ),
              const SizedBox(width: YugmaSpacing.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      brandName,
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontSize: 15,
                        color: theme.shopTextPrimary,
                        fontWeight: FontWeight.w700,
                        height: YugmaLineHeights.tight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${theme.marketArea}, ${theme.city}',
                      style: TextStyle(
                        fontFamily: theme.fontFamilyEnglishBody,
                        fontSize: 11,
                        color: theme.shopTextMuted,
                        height: YugmaLineHeights.tight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: YugmaColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(YugmaRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: YugmaColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isEnglish ? 'Open' : '\u0916\u0941\u0932\u093E',
                      style: TextStyle(
                        fontFamily: bodyFont,
                        fontSize: 11,
                        color: YugmaColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (onLocaleToggle != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(YugmaRadius.pill),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onLocaleToggle!();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.shopPrimary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(YugmaRadius.pill),
                    ),
                    child: Text(
                      currentLocaleCode == 'hi' ? 'EN' : '\u0939\u093F\u0902',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: theme.shopPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: YugmaSpacing.s2),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F2EA),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.shopDivider),
            ),
            child: Row(
              children: [
                const SizedBox(width: YugmaSpacing.s3),
                Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: theme.shopTextMuted,
                ),
                const SizedBox(width: YugmaSpacing.s2),
                Expanded(
                  child: Text(
                    currentLocaleCode == 'en'
                        ? 'Search wardrobes, beds, sofas'
                        : 'वार्डरोब, बेड, सोफा खोजें',
                    style: TextStyle(
                      fontFamily: bodyFont,
                      fontSize: 13,
                      color: theme.shopTextMuted,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: theme.shopTextMuted,
                ),
                const SizedBox(width: YugmaSpacing.s3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Product card — image-dominant, clean price, stock badge.
class _ProductCard extends StatelessWidget {
  final InventorySku product;
  final double width;
  final YugmaThemeExtension theme;
  final String currentLocaleCode;
  final VoidCallback onTap;
  final VoidCallback? onWishlistTap;

  const _ProductCard({
    required this.product,
    required this.width,
    required this.theme,
    required this.currentLocaleCode,
    required this.onTap,
    this.onWishlistTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.fallbackPhotoUrls.isNotEmpty
        ? product.fallbackPhotoUrls.first
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE0E0E0),
            width: 0.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image — 1:1 aspect
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl != null)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : _imagePlaceholder(),
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  else
                    _imagePlaceholder(),
                  if (onWishlistTap != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onWishlistTap!();
                          },
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.favorite_border_rounded,
                              size: 16,
                              color: theme.shopTextMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Product info
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    currentLocaleCode == 'en'
                        ? product.name
                        : product.nameDevanagari,
                    style: TextStyle(
                      fontFamily: currentLocaleCode == 'en'
                          ? theme.fontFamilyEnglishBody
                          : theme.fontFamilyDevanagariBody,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: theme.shopTextPrimary,
                      height: YugmaLineHeights.snug,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\u20B9${_BharosaLandingState._formatPrice(product.basePrice)}',
                    style: TextStyle(
                      fontFamily: YugmaFonts.mono,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.shopTextPrimary,
                      letterSpacing: 0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Dimensions
                  Text(
                    '${product.dimensions.heightCm} \u00D7 ${product.dimensions.widthCm} \u00D7 ${product.dimensions.depthCm} cm',
                    style: TextStyle(
                      fontFamily: YugmaFonts.mono,
                      fontSize: 10,
                      color: theme.shopTextMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Delivery tag
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: 12,
                        color: theme.shopAccent,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          currentLocaleCode == 'en'
                              ? 'Home delivery'
                              : 'घर पर डिलीवरी',
                          style: TextStyle(
                            fontFamily: currentLocaleCode == 'en'
                                ? theme.fontFamilyEnglishBody
                                : theme.fontFamilyDevanagariBody,
                            fontSize: 10,
                            color: theme.shopAccent,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF0F0F0),
      child: Center(
        child: Icon(
          Icons.chair_alt_rounded,
          size: 44,
          color: const Color(0xFFBDBDBD),
        ),
      ),
    );
  }
}

class _TileImageLoading extends StatelessWidget {
  final Color color;

  const _TileImageLoading({required this.color});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color.withValues(alpha: 0.14),
      child: Center(
        child: Icon(
          Icons.chair_alt_rounded,
          color: color.withValues(alpha: 0.5),
          size: 30,
        ),
      ),
    );
  }
}

/// Banner placeholder when no product image is available.
class _BannerPlaceholder extends StatelessWidget {
  final YugmaThemeExtension theme;
  const _BannerPlaceholder({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.shopSecondary.withValues(alpha: 0.2),
            theme.shopPrimaryDeep.withValues(alpha: 0.1),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.weekend_rounded,
          size: 56,
          color: theme.shopPrimary.withValues(alpha: 0.15),
        ),
      ),
    );
  }
}

/// Trust footer column.
class _TrustColumn extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final YugmaThemeExtension theme;
  final String fontFamily;

  const _TrustColumn({
    required this.icon,
    required this.value,
    required this.label,
    required this.theme,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: theme.shopTextMuted),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 12,
              color: theme.shopTextPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 10,
              color: theme.shopTextMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Scales carousel items based on distance from current page.
class _ScaleOnScroll extends StatelessWidget {
  final PageController controller;
  final int index;
  final int currentPage;
  final Widget child;

  const _ScaleOnScroll({
    required this.controller,
    required this.index,
    required this.currentPage,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        double scale = 1.0;
        if (controller.position.haveDimensions) {
          final page = controller.page ?? currentPage.toDouble();
          scale = 1.0 - (page - index).abs() * 0.06;
          scale = scale.clamp(0.9, 1.0);
        }
        return Transform.scale(scale: scale, child: child!);
      },
      child: child,
    );
  }
}
