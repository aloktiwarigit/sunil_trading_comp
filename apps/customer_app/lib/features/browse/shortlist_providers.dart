// =============================================================================
// Shortlist providers — Riverpod providers for B1.4 curated catalog browsing.
//
// Per PRD B1.4:
//   AC #1: 6 named occasion shortlists displayed on landing
//   AC #2: Each contains EXACTLY 6 SKU cards (finite, shopkeeper-curated)
//   AC #3: Customer taps shortlist tile → full shortlist screen
//   AC #4: Customer taps SKU card → full SKU detail screen
//
// Data flow:
//   BharosaLanding (preview tiles) → ShortlistScreen → SkuDetailCard
//
// All Firestore reads are scoped by shopId via lib_core repos.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

// ---------------------------------------------------------------------------
// Repo providers — scoped by shopId
// ---------------------------------------------------------------------------

final _curatedShortlistRepoProvider = Provider<CuratedShortlistRepo>((ref) {
  return CuratedShortlistRepo(
    firestore: FirebaseFirestore.instance,
    shopIdProvider: ref.read(shopIdProviderProvider),
  );
});

final _inventorySkuRepoProvider = Provider<InventorySkuRepo>((ref) {
  return InventorySkuRepo(
    firestore: FirebaseFirestore.instance,
    shopIdProvider: ref.read(shopIdProviderProvider),
  );
});

// ---------------------------------------------------------------------------
// Preview provider — used by BharosaLanding to show shortlist tiles.
// Returns list of CuratedShortlistPreview for the horizontal scroll.
// ---------------------------------------------------------------------------

final curatedShortlistsPreviewProvider =
    FutureProvider<List<CuratedShortlistPreview>>((ref) async {
  final repo = ref.read(_curatedShortlistRepoProvider);
  final shopId = ref.read(shopIdProviderProvider).shopId;
  final shortlists = await _listShortlistsOrDemo(repo, shopId);

  // Map to the preview model used by BharosaLanding.
  return shortlists.map(_previewFromShortlist).toList();
});

// ---------------------------------------------------------------------------
// Full shortlist provider — used by ShortlistScreen.
// Family provider keyed by occasion tag (e.g., "shaadi", "naya_ghar").
// ---------------------------------------------------------------------------

final curatedShortlistByOccasionProvider =
    FutureProvider.family<CuratedShortlist?, String>((ref, occasionTag) async {
  final repo = ref.read(_curatedShortlistRepoProvider);
  final shopId = ref.read(shopIdProviderProvider).shopId;
  final allShortlists = await _listShortlistsOrDemo(repo, shopId);

  // Find the shortlist matching the occasion tag.
  return allShortlists.cast<CuratedShortlist?>().firstWhere(
        (s) => _occasionTag(s!.occasion) == occasionTag,
        orElse: () => null,
      );
});

// ---------------------------------------------------------------------------
// SKU list provider — resolves SKU IDs from a shortlist to full models.
// Family provider keyed by occasion tag.
// Uses InventorySkuRepo.getByIds (capped at 6 per shortlist, well within
// the Firestore whereIn limit of 10).
// ---------------------------------------------------------------------------

final shortlistSkusProvider =
    FutureProvider.family<List<InventorySku>, String>((ref, occasionTag) async {
  final shortlist =
      await ref.watch(curatedShortlistByOccasionProvider(occasionTag).future);
  if (shortlist == null) return const [];

  final skuRepo = ref.read(_inventorySkuRepoProvider);
  final demoSkuMap = {
    for (final sku in _demoLandingSkus(shortlist.shopId)) sku.skuId: sku,
  };
  final skus = await _getSkusOrEmpty(skuRepo, shortlist.skuIdsInOrder);

  // Preserve shopkeeper-curated order (getByIds may return unordered).
  final skuMap = {
    ...demoSkuMap,
    for (final s in skus) s.skuId: s,
  };
  return shortlist.skuIdsInOrder
      .where((id) => skuMap.containsKey(id))
      .map((id) => skuMap[id]!)
      .toList();
});

// ---------------------------------------------------------------------------
// All active SKUs provider — used by BharosaLanding for featured products
// carousel and storefront grid. Returns a showroom-led mix instead of a raw
// inventory dump: room sets first, then beds/sofas/wardrobes/storage.
// ---------------------------------------------------------------------------

final allActiveSkusProvider = FutureProvider<List<InventorySku>>((ref) async {
  final repo = ref.read(_inventorySkuRepoProvider);
  final shopId = ref.read(shopIdProviderProvider).shopId;
  final skus = await _listSkusOrDemo(repo, shopId);
  return _sortLandingSkus(skus).take(18).toList();
});

// ---------------------------------------------------------------------------
// Individual SKU provider — used by SkuDetailCard route.
// Stream for real-time updates when shopkeeper edits SKU details.
// ---------------------------------------------------------------------------

final skuByIdProvider =
    StreamProvider.family<InventorySku?, String>((ref, skuId) async* {
  final repo = ref.read(_inventorySkuRepoProvider);
  final shopId = ref.read(shopIdProviderProvider).shopId;
  final demoSku = _demoSkuById(shopId, skuId);
  try {
    await for (final sku in repo.watchById(skuId)) {
      yield sku ?? demoSku;
    }
  } catch (_) {
    yield demoSku;
  }
});

Future<List<CuratedShortlist>> _listShortlistsOrDemo(
  CuratedShortlistRepo repo,
  String shopId,
) async {
  if (_isAspirationalDemoShop(shopId)) {
    return _demoShortlists(shopId);
  }
  try {
    final shortlists = await repo.listAll();
    if (shortlists.isNotEmpty) return shortlists;
  } catch (_) {
    // The demo should still open beautifully if Firestore/App Check is not
    // ready on a showroom phone.
  }
  return _demoShortlists(shopId);
}

Future<List<InventorySku>> _listSkusOrDemo(
  InventorySkuRepo repo,
  String shopId,
) async {
  if (_isAspirationalDemoShop(shopId)) {
    return _demoLandingSkus(shopId);
  }
  try {
    final skus = await repo.listAll();
    if (skus.any((s) => s.isActive && s.inStock)) return skus;
  } catch (_) {
    // Fall back to local aspirational sample stock for demo reliability.
  }
  return _demoLandingSkus(shopId);
}

bool _isAspirationalDemoShop(String shopId) =>
    shopId == 'aarav-living-furniture';

Future<List<InventorySku>> _getSkusOrEmpty(
  InventorySkuRepo repo,
  List<String> skuIds,
) async {
  try {
    return repo.getByIds(skuIds);
  } catch (_) {
    return const [];
  }
}

CuratedShortlistPreview _previewFromShortlist(CuratedShortlist shortlist) {
  final occasionTag = _occasionTag(shortlist.occasion);
  return CuratedShortlistPreview(
    occasionTag: occasionTag,
    occasionLabel: shortlist.titleDevanagari,
    occasionLabelEnglish: shortlist.titleEnglish,
    skuCount: shortlist.skuIdsInOrder.length,
    imageUrl: shortlist.shortlistId.startsWith('demo-') ||
            shortlist.shopId == 'aarav-living-furniture'
        ? _demoShortlistImageForOccasion(shortlist.shopId, occasionTag)
        : null,
  );
}

InventorySku? _demoSkuByPreferredId(String shopId, String skuId) {
  for (final sku in _demoLandingSkus(shopId)) {
    if (sku.skuId == skuId) return sku;
  }
  return null;
}

String? _demoShortlistImageForOccasion(String shopId, String occasionTag) {
  final preferredSkuId = switch (occasionTag) {
    'shaadi' => 'demo-wedding-bedroom-set',
    'naya_ghar' => 'demo-new-home-package',
    'beti_ka_ghar' => 'demo-queen-storage-bed',
    'replacement' => 'demo-sliding-wardrobe',
    'budget' => 'demo-budget-storage-set',
    'ladies' => 'demo-led-dressing',
    _ => null,
  };
  if (preferredSkuId == null) return null;
  final sku = _demoSkuByPreferredId(shopId, preferredSkuId);
  if (sku == null || sku.fallbackPhotoUrls.isEmpty) return null;
  return sku.fallbackPhotoUrls.first;
}

List<InventorySku> _sortLandingSkus(List<InventorySku> skus) {
  return skus.where((s) => s.isActive && s.inStock).toList()
    ..sort((a, b) {
      final categoryCompare = _landingCategoryRank(a.category)
          .compareTo(_landingCategoryRank(b.category));
      if (categoryCompare != 0) return categoryCompare;
      return b.basePrice.compareTo(a.basePrice);
    });
}

InventorySku? _demoSkuById(String shopId, String skuId) {
  for (final sku in _demoLandingSkus(shopId)) {
    if (sku.skuId == skuId) return sku;
  }
  return null;
}

List<InventorySku> demoLandingSkusForShop(String shopId) =>
    _sortLandingSkus(_demoLandingSkus(shopId)).take(18).toList();

List<CuratedShortlistPreview> demoShortlistPreviewsForShop(String shopId) =>
    _demoShortlists(shopId).map(_previewFromShortlist).toList();

List<CuratedShortlist> _demoShortlists(String shopId) {
  final createdAt = DateTime(2026, 5, 1);
  return [
    CuratedShortlist(
      shortlistId: 'demo-wedding-room',
      shopId: shopId,
      occasion: ShortlistOccasion.shaadi,
      titleDevanagari: 'शादी का कमरा',
      titleEnglish: 'Wedding room edit',
      description: 'Wardrobe, bed and dressing table in one look',
      skuIdsInOrder: const [
        'demo-wedding-bedroom-set',
        'demo-sheesham-wardrobe',
        'demo-led-dressing',
        'demo-queen-storage-bed',
        'demo-bedside-pair',
        'demo-l-shape-sofa',
      ],
      createdAt: createdAt,
    ),
    CuratedShortlist(
      shortlistId: 'demo-new-home',
      shopId: shopId,
      occasion: ShortlistOccasion.nayaGhar,
      titleDevanagari: 'नए घर के लिए',
      titleEnglish: 'New home package',
      description: 'Bedroom, living room and entryway essentials',
      skuIdsInOrder: const [
        'demo-new-home-package',
        'demo-l-shape-sofa',
        'demo-tv-unit',
        'demo-king-bed',
        'demo-sliding-wardrobe',
        'demo-shoe-bench',
      ],
      createdAt: createdAt,
    ),
    CuratedShortlist(
      shortlistId: 'demo-daughter-home',
      shopId: shopId,
      occasion: ShortlistOccasion.betiKaGhar,
      titleDevanagari: 'बेटी का घर',
      titleEnglish: "Daughter's home",
      description: 'Soft bedroom storage with a polished vanity',
      skuIdsInOrder: const [
        'demo-led-dressing',
        'demo-compact-home-package',
        'demo-queen-storage-bed',
        'demo-sheesham-wardrobe',
        'demo-bedside-pair',
        'demo-drawer-chest',
      ],
      createdAt: createdAt,
    ),
    CuratedShortlist(
      shortlistId: 'demo-replacement',
      shopId: shopId,
      occasion: ShortlistOccasion.replacement,
      titleDevanagari: 'पुरानी अलमारी बदलें',
      titleEnglish: 'Wardrobe upgrade',
      description: 'Cleaner storage options for existing homes',
      skuIdsInOrder: const [
        'demo-sliding-wardrobe',
        'demo-sheesham-wardrobe',
        'demo-classic-steel-wardrobe',
        'demo-utility-cabinet',
        'demo-drawer-chest',
        'demo-shoe-bench',
      ],
      createdAt: createdAt,
    ),
    CuratedShortlist(
      shortlistId: 'demo-budget-storage',
      shopId: shopId,
      occasion: ShortlistOccasion.budget,
      titleDevanagari: 'बजट स्टोरेज',
      titleEnglish: 'Budget storage',
      description: 'Practical pieces that still look showroom-ready',
      skuIdsInOrder: const [
        'demo-budget-storage-set',
        'demo-classic-steel-wardrobe',
        'demo-storage-divan',
        'demo-utility-cabinet',
        'demo-shoe-rack',
        'demo-compact-dressing',
      ],
      createdAt: createdAt,
    ),
    CuratedShortlist(
      shortlistId: 'demo-vanity-bedroom',
      shopId: shopId,
      occasion: ShortlistOccasion.ladies,
      titleDevanagari: 'वैनिटी और बेडरूम',
      titleEnglish: 'Vanity & bedroom',
      description: 'Dressing, side storage and wardrobe accents',
      skuIdsInOrder: const [
        'demo-led-dressing',
        'demo-compact-dressing',
        'demo-bedside-pair',
        'demo-drawer-chest',
        'demo-sheesham-wardrobe',
        'demo-queen-storage-bed',
      ],
      createdAt: createdAt,
    ),
  ];
}

List<InventorySku> _demoLandingSkus(String shopId) {
  final createdAt = DateTime(2026, 5, 1);
  return [
    InventorySku(
      skuId: 'demo-wedding-bedroom-set',
      shopId: shopId,
      name: 'Heritage Wedding Bedroom Set',
      nameDevanagari: 'हेरिटेज वेडिंग बेडरूम सेट',
      description: 'Queen storage bed, wardrobe, dressing table and side pair',
      category: SkuCategory.roomSet,
      material: SkuMaterial.woodSheesham,
      dimensions: const SkuDimensions(heightCm: 210, widthCm: 300, depthCm: 60),
      basePrice: 145000,
      negotiableDownTo: 132000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['shaadi', 'beti_ka_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-new-home-package',
      shopId: shopId,
      name: 'Modern New Home Package',
      nameDevanagari: 'मॉडर्न न्यू होम पैकेज',
      description: 'A coordinated first-home furniture package',
      category: SkuCategory.roomSet,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 210, widthCm: 320, depthCm: 60),
      basePrice: 168000,
      negotiableDownTo: 152000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['naya_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-budget-storage-set',
      shopId: shopId,
      name: 'Smart Budget Storage Set',
      nameDevanagari: 'स्मार्ट बजट स्टोरेज सेट',
      description: 'Wardrobe, shoe rack and utility storage for a compact home',
      category: SkuCategory.roomSet,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 198, widthCm: 240, depthCm: 50),
      basePrice: 62000,
      negotiableDownTo: 56000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1493809842364-78817add7ffb?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['budget'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-compact-home-package',
      shopId: shopId,
      name: 'Compact Apartment Package',
      nameDevanagari: 'कॉम्पैक्ट अपार्टमेंट पैकेज',
      description: 'Space-saving bed, wardrobe and vanity for apartments',
      category: SkuCategory.roomSet,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 204, widthCm: 260, depthCm: 56),
      basePrice: 98000,
      negotiableDownTo: 89000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1600566753190-17f0baa2a6c3?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['beti_ka_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-king-bed',
      shopId: shopId,
      name: 'Premium King Storage Bed',
      nameDevanagari: 'प्रीमियम किंग स्टोरेज बेड',
      description: 'Deep hydraulic storage with a quiet upholstered headboard',
      category: SkuCategory.bed,
      material: SkuMaterial.woodTeak,
      dimensions:
          const SkuDimensions(heightCm: 112, widthCm: 198, depthCm: 210),
      basePrice: 74000,
      negotiableDownTo: 68000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['naya_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-queen-storage-bed',
      shopId: shopId,
      name: 'Queen Hydraulic Storage Bed',
      nameDevanagari: 'क्वीन हाइड्रोलिक स्टोरेज बेड',
      description: 'Everyday bedroom storage with a warm wood finish',
      category: SkuCategory.bed,
      material: SkuMaterial.woodSheesham,
      dimensions:
          const SkuDimensions(heightCm: 108, widthCm: 160, depthCm: 205),
      basePrice: 56000,
      negotiableDownTo: 51000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['shaadi', 'beti_ka_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-storage-divan',
      shopId: shopId,
      name: 'Storage Divan Bed',
      nameDevanagari: 'स्टोरेज दीवान बेड',
      description: 'A compact divan with practical under-bed storage',
      category: SkuCategory.bed,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 82, widthCm: 150, depthCm: 198),
      basePrice: 34000,
      negotiableDownTo: 30000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1200&q=82',
      ],
      occasionTags: const ['budget'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-l-shape-sofa',
      shopId: shopId,
      name: 'L-Shape Family Sofa',
      nameDevanagari: 'एल-शेप फैमिली सोफा',
      description: 'Large living-room seating with a clean fabric finish',
      category: SkuCategory.sofa,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 88, widthCm: 260, depthCm: 170),
      basePrice: 68500,
      negotiableDownTo: 62000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['naya_ghar', 'shaadi'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-sheesham-wardrobe',
      shopId: shopId,
      name: 'Sheesham Four-Door Wardrobe',
      nameDevanagari: 'शीशम चार दरवाज़ा वार्डरोब',
      description: 'Solid wood wardrobe with drawers and hanging space',
      category: SkuCategory.woodenWardrobe,
      material: SkuMaterial.woodSheesham,
      dimensions: const SkuDimensions(heightCm: 210, widthCm: 184, depthCm: 58),
      basePrice: 82000,
      negotiableDownTo: 75000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['shaadi', 'beti_ka_ghar', 'replacement'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-sliding-wardrobe',
      shopId: shopId,
      name: 'Sliding Mirror Wardrobe',
      nameDevanagari: 'स्लाइडिंग मिरर वार्डरोब',
      description: 'Full-height sliding wardrobe for modern bedrooms',
      category: SkuCategory.modular,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 220, widthCm: 180, depthCm: 62),
      basePrice: 76000,
      negotiableDownTo: 69000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1600566753190-17f0baa2a6c3?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['naya_ghar', 'replacement'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-classic-steel-wardrobe',
      shopId: shopId,
      name: 'Classic Steel Wardrobe',
      nameDevanagari: 'क्लासिक स्टील वार्डरोब',
      description: 'Reliable steel storage with locker and shelves',
      category: SkuCategory.steelAlmirah,
      material: SkuMaterial.steel,
      dimensions: const SkuDimensions(heightCm: 198, widthCm: 91, depthCm: 50),
      basePrice: 24500,
      negotiableDownTo: 22000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=1200&q=82',
      ],
      occasionTags: const ['replacement', 'budget'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-led-dressing',
      shopId: shopId,
      name: 'LED Mirror Dressing Table',
      nameDevanagari: 'एलईडी मिरर ड्रेसिंग टेबल',
      description: 'Bedroom vanity with storage drawers and mirror lighting',
      category: SkuCategory.dressing,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 176, widthCm: 92, depthCm: 42),
      basePrice: 38500,
      negotiableDownTo: 34500,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['shaadi', 'ladies', 'beti_ka_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-compact-dressing',
      shopId: shopId,
      name: 'Compact Dressing Table',
      nameDevanagari: 'कॉम्पैक्ट ड्रेसिंग टेबल',
      description: 'Slim dressing table for smaller bedrooms',
      category: SkuCategory.dressing,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 168, widthCm: 76, depthCm: 38),
      basePrice: 18500,
      negotiableDownTo: 16500,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1618220179428-22790b461013?auto=format&fit=crop&w=1200&q=82',
      ],
      occasionTags: const ['ladies', 'budget'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-drawer-chest',
      shopId: shopId,
      name: 'Six Drawer Chest',
      nameDevanagari: 'छह दराज़ चेस्ट',
      description: 'Bedroom storage for linen, clothing and daily items',
      category: SkuCategory.storage,
      material: SkuMaterial.woodSheesham,
      dimensions: const SkuDimensions(heightCm: 92, widthCm: 120, depthCm: 45),
      basePrice: 32000,
      negotiableDownTo: 29000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['beti_ka_ghar', 'ladies', 'replacement'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-tv-unit',
      shopId: shopId,
      name: 'Floating TV Unit',
      nameDevanagari: 'फ्लोटिंग टीवी यूनिट',
      description: 'Living room media storage with clean cable management',
      category: SkuCategory.storage,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 52, widthCm: 180, depthCm: 38),
      basePrice: 43000,
      negotiableDownTo: 39000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1600607687644-c7171b42498b?auto=format&fit=crop&w=1200&q=88',
      ],
      occasionTags: const ['naya_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-utility-cabinet',
      shopId: shopId,
      name: 'Tall Utility Cabinet',
      nameDevanagari: 'टॉल यूटिलिटी कैबिनेट',
      description: 'Closed storage for kitchen, hallway or utility spaces',
      category: SkuCategory.storage,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 180, widthCm: 76, depthCm: 42),
      basePrice: 22500,
      negotiableDownTo: 20000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1595428774223-ef52624120d2?auto=format&fit=crop&w=1200&q=82',
      ],
      occasionTags: const ['replacement', 'budget'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-bedside-pair',
      shopId: shopId,
      name: 'Bedside Cabinet Pair',
      nameDevanagari: 'बेडसाइड कैबिनेट जोड़ी',
      description: 'Matching side cabinets for a finished bedroom look',
      category: SkuCategory.sideCabinet,
      material: SkuMaterial.woodSheesham,
      dimensions: const SkuDimensions(heightCm: 58, widthCm: 48, depthCm: 42),
      basePrice: 18000,
      negotiableDownTo: 16000,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=1200&q=82',
      ],
      occasionTags: const ['shaadi', 'beti_ka_ghar', 'ladies'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-shoe-bench',
      shopId: shopId,
      name: 'Entryway Shoe Bench',
      nameDevanagari: 'एंट्रीवे शू बेंच',
      description: 'A neat entryway seat with concealed shoe storage',
      category: SkuCategory.shoeRack,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 54, widthCm: 110, depthCm: 38),
      basePrice: 15500,
      negotiableDownTo: 13800,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1631889993959-41b4e9c6e3c5?auto=format&fit=crop&w=1200&q=82',
      ],
      occasionTags: const ['naya_ghar'],
      createdAt: createdAt,
    ),
    InventorySku(
      skuId: 'demo-shoe-rack',
      shopId: shopId,
      name: 'Four-Door Shoe Rack',
      nameDevanagari: 'चार दरवाज़ा शू रैक',
      description: 'Compact shoe storage for apartments and entryways',
      category: SkuCategory.shoeRack,
      material: SkuMaterial.plyLaminate,
      dimensions: const SkuDimensions(heightCm: 92, widthCm: 82, depthCm: 34),
      basePrice: 9800,
      negotiableDownTo: 8600,
      fallbackPhotoUrls: const [
        'https://images.unsplash.com/photo-1631889993959-41b4e9c6e3c5?auto=format&fit=crop&w=1200&q=80',
      ],
      occasionTags: const ['budget'],
      createdAt: createdAt,
    ),
  ];
}

String _occasionTag(ShortlistOccasion occasion) => switch (occasion) {
      ShortlistOccasion.shaadi => 'shaadi',
      ShortlistOccasion.nayaGhar => 'naya_ghar',
      ShortlistOccasion.betiKaGhar => 'beti_ka_ghar',
      ShortlistOccasion.replacement => 'replacement',
      ShortlistOccasion.budget => 'budget',
      ShortlistOccasion.ladies => 'ladies',
    };

int _landingCategoryRank(SkuCategory category) => switch (category) {
      SkuCategory.roomSet => 0,
      SkuCategory.bed => 1,
      SkuCategory.sofa => 2,
      SkuCategory.woodenWardrobe => 3,
      SkuCategory.modular => 4,
      SkuCategory.steelAlmirah => 5,
      SkuCategory.dressing => 6,
      SkuCategory.storage => 7,
      SkuCategory.sideCabinet => 8,
      SkuCategory.shoeRack => 9,
    };
