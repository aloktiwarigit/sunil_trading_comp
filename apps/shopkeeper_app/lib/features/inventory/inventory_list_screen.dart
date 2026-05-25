// =============================================================================
// InventoryListScreen â€” S4.3 inventory list with + FAB.
//
// Simple list of the shop's inventory SKUs with a FloatingActionButton to
// navigate to the SKU creation form. Real-time listener via Firestore
// snapshots ensures the customer sees new SKUs on next refresh (AC #4).
//
// The list is scoped to the shop via ShopIdProvider and streams all active
// SKUs. For v1 this is the full catalog (typical Ayodhya almirah shop has
// 20-60 SKUs â€” well within memory).
//
// Binding rules:
//   - ALL strings via AppStrings
//   - ALL theme via YugmaColors/YugmaFonts
//   - Indian number formatting for prices
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

/// Riverpod provider that streams the shop's inventory as a real-time list.
final inventoryListProvider =
    StreamProvider.autoDispose<List<InventorySku>>((ref) {
  final shopIdProvider = ref.watch(shopIdProviderProvider);
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('shops')
      .doc(shopIdProvider.shopId)
      .collection('inventory')
      .where('isActive', isEqualTo: true)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) {
            final raw = doc.data();
            return InventorySku.fromJson(<String, dynamic>{
              ...raw,
              'skuId': doc.id,
              'createdAt': _normalizeTimestamp(raw['createdAt']),
              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
            });
          }).toList());
});

/// Normalize Firestore Timestamp to ISO8601 string for Freezed parsing.
Object? _normalizeTimestamp(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is DateTime) return value.toIso8601String();
  return value;
}

YugmaThemeExtension _inventoryTheme(BuildContext context) =>
    Theme.of(context).extension<YugmaThemeExtension>() ??
    YugmaThemeExtension.fromTokens(
      ShopThemeTokens.demoShopDefault(),
    );

/// The inventory list screen â€” shows all active SKUs with a + FAB.
class InventoryListScreen extends ConsumerStatefulWidget {
  const InventoryListScreen({super.key});

  @override
  ConsumerState<InventoryListScreen> createState() =>
      _InventoryListScreenState();
}

class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
  String _searchQuery = '';

  List<InventorySku> _filterSkus(List<InventorySku> skus) {
    if (_searchQuery.isEmpty) return skus;
    final q = _searchQuery.toLowerCase();
    return skus.where((sku) {
      return sku.nameDevanagari.toLowerCase().contains(q) ||
          sku.name.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();
    final theme = _inventoryTheme(context);
    final inventoryAsync = ref.watch(inventoryListProvider);

    return Scaffold(
      backgroundColor: theme.shopBackground,
      appBar: AppBar(
        backgroundColor: theme.shopPrimary,
        foregroundColor: theme.shopTextOnPrimary,
        elevation: 0,
        title: Text(
          strings.inventoryTitle,
          style: theme.h2Deva.copyWith(
            fontSize: YugmaTypeScale.h3,
            color: theme.shopTextOnPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/inventory/create'),
        backgroundColor: theme.shopCommit,
        foregroundColor: theme.shopTextOnPrimary,
        tooltip: strings.createSkuButton,
        child: const Icon(Icons.add),
      ),
      body: inventoryAsync.when(
        loading: () => const YugmaListSkeleton(),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(YugmaSpacing.s4),
            child: Text(
              error.toString(),
              style: TextStyle(
                fontFamily: YugmaFonts.enBody,
                fontSize: YugmaTypeScale.body,
                color: YugmaColors.error,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (skus) {
          if (skus.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(YugmaSpacing.s8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: theme.shopTextMuted,
                    ),
                    const SizedBox(height: YugmaSpacing.s4),
                    Text(
                      strings.inventoryEmpty,
                      style: theme.bodyDeva.copyWith(
                        fontSize: YugmaTypeScale.body,
                        color: theme.shopTextMuted,
                        height: YugmaLineHeights.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final filtered = _filterSkus(skus);

          return Column(
            children: [
              _InventorySummary(
                totalCount: skus.length,
                inStockCount: skus.where((sku) => sku.inStock).length,
                photoCount: skus
                    .where((sku) =>
                        sku.hasGoldenHourPhoto ||
                        sku.fallbackPhotoUrls.isNotEmpty)
                    .length,
                strings: strings,
                theme: theme,
              ),
              // Search field
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  YugmaSpacing.s4,
                  YugmaSpacing.s3,
                  YugmaSpacing.s4,
                  YugmaSpacing.s1,
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: theme.bodyDeva.copyWith(
                    fontSize: YugmaTypeScale.body,
                    color: theme.shopTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'खोजें...',
                    hintStyle: theme.bodyDeva.copyWith(
                      fontSize: YugmaTypeScale.body,
                      color: theme.shopTextMuted,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: theme.shopTextMuted,
                    ),
                    filled: true,
                    fillColor: theme.shopSurface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: YugmaSpacing.s4,
                      vertical: YugmaSpacing.s2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                      borderSide: BorderSide(color: theme.shopDivider),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                      borderSide: BorderSide(color: theme.shopDivider),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                      borderSide: BorderSide(color: theme.shopPrimary),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: theme.shopAccent,
                  backgroundColor: theme.shopSurface,
                  onRefresh: () async {
                    ref.invalidate(inventoryListProvider);
                    await Future<void>.delayed(
                        const Duration(milliseconds: 500));
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.only(
                      top: YugmaSpacing.s4,
                      bottom: YugmaSpacing.s16, // space for FAB
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: YugmaSpacing.s2),
                    itemBuilder: (context, index) {
                      final sku = filtered[index];
                      return GestureDetector(
                        onTap: () => context.push('/inventory/${sku.skuId}'),
                        child: _SkuListTile(sku: sku),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InventorySummary extends StatelessWidget {
  const _InventorySummary({
    required this.totalCount,
    required this.inStockCount,
    required this.photoCount,
    required this.strings,
    required this.theme,
  });

  final int totalCount;
  final int inStockCount;
  final int photoCount;
  final AppStringsHi strings;
  final YugmaThemeExtension theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        YugmaSpacing.s4,
        YugmaSpacing.s4,
        YugmaSpacing.s4,
        YugmaSpacing.s2,
      ),
      padding: const EdgeInsets.all(YugmaSpacing.s3),
      decoration: BoxDecoration(
        color: theme.shopSurface,
        borderRadius: BorderRadius.circular(YugmaRadius.lg),
        border: Border.all(color: theme.shopDivider),
        boxShadow: YugmaShadows.card,
      ),
      child: Row(
        children: [
          _InventorySummaryMetric(
            count: totalCount,
            label: strings.orderItemCount(totalCount),
            icon: Icons.inventory_2_outlined,
            theme: theme,
          ),
          _InventorySummaryMetric(
            count: inStockCount,
            label: strings.skuInStockLabel,
            icon: Icons.check_circle_outline,
            theme: theme,
          ),
          _InventorySummaryMetric(
            count: photoCount,
            label: strings.goldenHourHeroLabel,
            icon: Icons.photo_camera_outlined,
            theme: theme,
          ),
        ],
      ),
    );
  }
}

class _InventorySummaryMetric extends StatelessWidget {
  const _InventorySummaryMetric({
    required this.count,
    required this.label,
    required this.icon,
    required this.theme,
  });

  final int count;
  final String label;
  final IconData icon;
  final YugmaThemeExtension theme;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: theme.shopPrimary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(YugmaRadius.md),
            ),
            child: Icon(
              icon,
              color: theme.shopPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: YugmaSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  count.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.monoNumeral.copyWith(
                    color: theme.shopPrimary,
                    fontSize: YugmaTypeScale.bodyLarge,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.captionDeva.copyWith(
                    color: theme.shopTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Visual product cue for fast stock recognition in the ops list.
class _SkuThumbnail extends StatelessWidget {
  const _SkuThumbnail({required this.sku});

  final InventorySku sku;

  @override
  Widget build(BuildContext context) {
    final theme = _inventoryTheme(context);
    final imageUrl =
        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(YugmaRadius.md),
      child: Container(
        width: 66,
        height: 84,
        decoration: BoxDecoration(
          color: theme.shopBackgroundWarmer,
          border: Border.all(color: theme.shopDivider),
        ),
        child: imageUrl == null
            ? Icon(
                sku.hasGoldenHourPhoto
                    ? Icons.photo_camera_outlined
                    : Icons.inventory_2_outlined,
                color: theme.shopTextMuted,
                size: 28,
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.inventory_2_outlined,
                  color: theme.shopTextMuted,
                  size: 28,
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.shopPrimary,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

/// Single SKU list tile â€” shows name, category, price, stock status.
class _SkuListTile extends StatelessWidget {
  const _SkuListTile({required this.sku});

  final InventorySku sku;

  @override
  Widget build(BuildContext context) {
    final theme = _inventoryTheme(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
      padding: const EdgeInsets.all(YugmaSpacing.s3),
      decoration: BoxDecoration(
        color: theme.shopSurface,
        borderRadius: BorderRadius.circular(YugmaRadius.lg),
        border: Border.all(color: theme.shopDivider),
        boxShadow: YugmaShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkuThumbnail(sku: sku),
          const SizedBox(width: YugmaSpacing.s3),
          // SKU info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Devanagari name
                Text(
                  sku.nameDevanagari,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodyDeva.copyWith(
                    fontSize: YugmaTypeScale.bodyLarge,
                    color: theme.shopTextPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (sku.name != sku.nameDevanagari && sku.name.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: YugmaSpacing.s1),
                    child: Text(
                      sku.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: YugmaFonts.enBody,
                        fontSize: YugmaTypeScale.bodySmall,
                        color: theme.shopTextSecondary,
                      ),
                    ),
                  ),
                const SizedBox(height: YugmaSpacing.s1),
                // Category + material
                Text(
                  '${_categoryLabel(sku.category)} · ${_materialLabel(sku.material)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: YugmaFonts.enBody,
                    fontSize: YugmaTypeScale.caption,
                    color: theme.shopTextMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: YugmaSpacing.s2),
          // Price + stock badge
          SizedBox(
            width: 76,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\u20b9${formatInr(sku.basePrice)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.monoNumeral.copyWith(
                    fontSize: YugmaTypeScale.bodyLarge,
                    color: theme.shopPrimary,
                  ),
                ),
                const SizedBox(height: YugmaSpacing.s1),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: YugmaSpacing.s2,
                    vertical: YugmaSpacing.s1,
                  ),
                  decoration: BoxDecoration(
                    color: sku.inStock
                        ? YugmaColors.success.withValues(alpha: 0.12)
                        : YugmaColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(YugmaRadius.sm),
                  ),
                  child: Text(
                    sku.inStock ? 'स्टॉक में' : 'खत्म',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: YugmaFonts.enBody,
                      fontSize: YugmaTypeScale.label,
                      color:
                          sku.inStock ? YugmaColors.success : YugmaColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SU002 fix: Hindi category and material labels for the shop.
  static String _categoryLabel(SkuCategory c) {
    switch (c) {
      case SkuCategory.steelAlmirah:
        return 'स्टील अलमारी';
      case SkuCategory.woodenWardrobe:
        return 'लकड़ी की अलमारी';
      case SkuCategory.modular:
        return 'मॉड्यूलर';
      case SkuCategory.dressing:
        return 'ड्रेसिंग टेबल';
      case SkuCategory.sideCabinet:
        return 'साइड कैबिनेट';
      case SkuCategory.bed:
        return 'बेड';
      case SkuCategory.sofa:
        return 'सोफा';
      case SkuCategory.storage:
        return 'स्टोरेज';
      case SkuCategory.shoeRack:
        return 'जूता रैक';
      case SkuCategory.roomSet:
        return 'रूम सेट';
    }
  }

  static String _materialLabel(SkuMaterial m) {
    switch (m) {
      case SkuMaterial.steel:
        return 'स्टील';
      case SkuMaterial.woodSheesham:
        return 'शीशम';
      case SkuMaterial.woodTeak:
        return 'सागौन';
      case SkuMaterial.plyLaminate:
        return 'प्लाई / लेमिनेट';
    }
  }
}
