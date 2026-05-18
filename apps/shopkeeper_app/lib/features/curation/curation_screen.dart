// =============================================================================
// CurationScreen — B1.12: "Remote control for the finger" curation UX.
//
// AC #1: single screen titled "मेरी पसंद"
// AC #2: six tabs for occasion shortlists
// AC #3: vertical drag-to-reorder list per tab
// AC #4: "add from inventory" horizontal scroll below
// AC #5: long-press to remove
// AC #6: drag handle for reorder
// AC #7: auto-save on every change
// AC #8: badge showing count per tab
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

/// The 6 occasion shortlist keys per B1.4 + B1.12.
const _occasionKeys = <String>[
  'shaadi',
  'naya_ghar',
  'beti_ka_ghar',
  'replacement',
  'budget',
];

/// D-2: Resolve occasion label from AppStrings.
String _occasionLabel(String key, AppStrings strings) => switch (key) {
      'shaadi' => strings.shortlistTitleShaadi,
      'naya_ghar' => strings.shortlistTitleNayaGhar,
      'beti_ka_ghar' => strings.shortlistTitleBetiKaGhar,
      'replacement' => strings.shortlistTitlePuranaBadlne,
      'budget' => strings.shortlistTitleBudget,
      _ => key,
    };

String _occasionTitleEnglish(String key) => switch (key) {
      'shaadi' => 'For weddings',
      'naya_ghar' => 'For new homes',
      'beti_ka_ghar' => "For daughter's new home",
      'replacement' => 'To replace the old one',
      'budget' => 'Budget-friendly picks',
      _ => key,
    };

/// Provider for all shortlists in the shop.
final shortlistsProvider =
    StreamProvider.autoDispose<Map<String, List<String>>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  return firestore
      .collection('shops')
      .doc(shopId)
      .collection('curatedShortlists')
      .snapshots()
      .map((snap) {
    final result = <String, List<String>>{};
    for (final doc in snap.docs) {
      final data = doc.data();
      final rawSkuIds =
          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
      result[doc.id] = skuIds;
    }
    return result;
  });
});

/// Provider for all inventory SKUs (for the "add" section).
final allInventoryProvider =
    StreamProvider.autoDispose<List<InventorySku>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  return firestore
      .collection('shops')
      .doc(shopId)
      .collection('inventory')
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

Object? _normalizeTimestamp(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is DateTime) return value.toIso8601String();
  return value;
}

/// B1.12 — Curation screen.
class CurationScreen extends ConsumerStatefulWidget {
  const CurationScreen({super.key});

  @override
  ConsumerState<CurationScreen> createState() => _CurationScreenState();
}

class _CurationScreenState extends ConsumerState<CurationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _occasionKeys.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();
    final shortlistsAsync = ref.watch(shortlistsProvider);
    final inventoryAsync = ref.watch(allInventoryProvider);

    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          strings.curationMyPicks,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
            color: YugmaColors.textOnPrimary,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: YugmaColors.textOnPrimary,
          labelColor: YugmaColors.textOnPrimary,
          unselectedLabelColor:
              YugmaColors.textOnPrimary.withValues(alpha: 0.6),
          labelStyle: TextStyle(
            fontFamily: YugmaFonts.devaBody,
            fontSize: YugmaTypeScale.caption,
            fontWeight: FontWeight.w600,
          ),
          tabs: _occasionKeys.map((key) {
            final count = shortlistsAsync.valueOrNull?[key]?.length ?? 0;
            return Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_occasionLabel(key, strings)),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    // AC #8: badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: YugmaColors.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontFamily: YugmaFonts.mono,
                          fontSize: 10,
                          color: YugmaColors.textOnPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: SafeArea(
        child: shortlistsAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: YugmaColors.primary),
          ),
          error: (err, _) => Center(child: Text(err.toString())),
          data: (shortlists) {
            final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
            return TabBarView(
              controller: _tabController,
              children: _occasionKeys.map((occasionTag) {
                final skuIds = shortlists[occasionTag] ?? <String>[];
                return _OccasionTab(
                  occasionTag: occasionTag,
                  skuIds: skuIds,
                  allInventory: inventory,
                  strings: strings,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

/// A single occasion tab — shows the shortlist + "add from inventory".
class _OccasionTab extends ConsumerWidget {
  const _OccasionTab({
    required this.occasionTag,
    required this.skuIds,
    required this.allInventory,
    required this.strings,
  });

  final String occasionTag;
  final List<String> skuIds;
  final List<InventorySku> allInventory;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inShortlist = skuIds.toSet();
    final available =
        allInventory.where((sku) => !inShortlist.contains(sku.skuId)).toList();

    return Column(
      children: [
        // AC #3: reorderable list
        Expanded(
          child: skuIds.isEmpty
              ? Center(
                  child: Text(
                    strings.curationEmptyPrompt,
                    style: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontSize: YugmaTypeScale.body,
                      color: YugmaColors.textMuted,
                    ),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(YugmaSpacing.s2),
                  itemCount: skuIds.length,
                  onReorder: (oldIndex, newIndex) {
                    final updated = List<String>.from(skuIds);
                    if (newIndex > oldIndex) newIndex--;
                    final item = updated.removeAt(oldIndex);
                    updated.insert(newIndex, item);
                    _saveOrder(context, ref, updated);
                  },
                  itemBuilder: (ctx, i) {
                    final sku = allInventory
                        .where((s) => s.skuId == skuIds[i])
                        .firstOrNull;
                    return Dismissible(
                      key: ValueKey(skuIds[i]),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: YugmaColors.commit.withValues(alpha: 0.15),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: YugmaSpacing.s4),
                        child: Icon(Icons.delete_outline,
                            color: YugmaColors.commit),
                      ),
                      // AC #5: long-press or swipe to remove
                      onDismissed: (_) {
                        final updated = List<String>.from(skuIds)..removeAt(i);
                        _saveOrder(context, ref, updated);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: YugmaSpacing.s1),
                        padding: const EdgeInsets.all(YugmaSpacing.s3),
                        decoration: BoxDecoration(
                          color: YugmaColors.surface,
                          borderRadius: BorderRadius.circular(YugmaRadius.md),
                          boxShadow: YugmaShadows.card,
                        ),
                        child: Row(
                          children: [
                            _SkuPhoto(sku: sku),
                            const SizedBox(width: YugmaSpacing.s2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sku?.nameDevanagari ?? skuIds[i],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: YugmaFonts.devaBody,
                                      fontSize: YugmaTypeScale.body,
                                      color: YugmaColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (sku?.name.isNotEmpty == true &&
                                      sku!.name != sku.nameDevanagari)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        sku.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: YugmaFonts.enBody,
                                          fontSize: YugmaTypeScale.caption,
                                          color: YugmaColors.textMuted,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: YugmaSpacing.s2),
                            if (sku != null)
                              SizedBox(
                                width: 76,
                                child: Text(
                                  '₹${formatInr(sku.basePrice)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontFamily: YugmaFonts.mono,
                                    fontSize: YugmaTypeScale.caption,
                                    color: YugmaColors.textSecondary,
                                  ),
                                ),
                              ),
                            const SizedBox(width: YugmaSpacing.s1),
                            // AC #6: drag handle
                            Icon(Icons.drag_handle,
                                color: YugmaColors.textMuted, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        // AC #4: "Add from inventory" horizontal scroll
        if (available.isNotEmpty)
          Container(
            height: 138,
            decoration: BoxDecoration(
              color: YugmaColors.surface,
              border: Border(
                top: BorderSide(color: YugmaColors.divider),
              ),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(YugmaSpacing.s2),
              itemCount: available.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: YugmaSpacing.s2),
              itemBuilder: (ctx, i) {
                final sku = available[i];
                return InkWell(
                  onTap: () {
                    final updated = List<String>.from(skuIds)..add(sku.skuId);
                    _saveOrder(context, ref, updated);
                  },
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                  child: SizedBox(
                    width: 132,
                    child: Container(
                      padding: const EdgeInsets.all(YugmaSpacing.s2),
                      decoration: BoxDecoration(
                        border: Border.all(color: YugmaColors.divider),
                        borderRadius: BorderRadius.circular(YugmaRadius.md),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(child: _SkuPhoto(sku: sku)),
                          const SizedBox(height: YugmaSpacing.s1),
                          Text(
                            sku.nameDevanagari,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: YugmaFonts.devaBody,
                              fontSize: YugmaTypeScale.caption,
                              color: YugmaColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            strings.curationAddButton,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: YugmaFonts.devaBody,
                              fontSize: 10,
                              color: YugmaColors.primary,
                              fontWeight: FontWeight.w600,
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
    );
  }

  /// AC #7: auto-save on every change.
  Future<void> _saveOrder(
    BuildContext context,
    WidgetRef ref,
    List<String> updatedSkuIds,
  ) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final docRef = FirebaseFirestore.instance
        .collection('shops')
        .doc(shopId)
        .collection('curatedShortlists')
        .doc(occasionTag);

    try {
      final existing = await docRef.get();
      final payload = <String, dynamic>{
        'shortlistId': occasionTag,
        'shopId': shopId,
        'occasionTag': occasionTag,
        'occasion': occasionTag,
        'titleDevanagari': _occasionLabel(occasionTag, strings),
        'titleEnglish': _occasionTitleEnglish(occasionTag),
        'skuIdsInOrder': updatedSkuIds,
        'isActive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      // Set createdAt when the doc is new OR when it already exists but was
      // created before createdAt was added to the schema (legacy shortlist).
      // Without this backfill, legacy docs activated here are returned by the
      // customer shortlist query and fail CuratedShortlist.fromJson because
      // createdAt is required. merge: true means existing createdAt is not
      // overwritten if already present.
      if (!existing.exists || existing.data()?['createdAt'] == null) {
        payload['createdAt'] = FieldValue.serverTimestamp();
      }

      await docRef.set(payload, SetOptions(merge: true));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }
}

class _SkuPhoto extends StatelessWidget {
  const _SkuPhoto({required this.sku});

  final InventorySku? sku;

  @override
  Widget build(BuildContext context) {
    final imageUrl = sku != null && sku!.fallbackPhotoUrls.isNotEmpty
        ? sku!.fallbackPhotoUrls.first
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(YugmaRadius.sm),
      child: Container(
        width: 48,
        height: 58,
        decoration: BoxDecoration(
          color: YugmaColors.background,
          border: Border.all(color: YugmaColors.divider),
        ),
        child: imageUrl == null
            ? Icon(
                Icons.inventory_2_outlined,
                color: YugmaColors.textMuted,
                size: 22,
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.inventory_2_outlined,
                  color: YugmaColors.textMuted,
                  size: 22,
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: YugmaColors.primary,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
