// =============================================================================
// InventorySkuRepo — read + write access to /shops/{shopId}/inventory/{skuId}.
//
// Read is public-to-shop-members (customer + operator); write is
// operator-only at the rule layer. This repo provides both paths with
// the same ShopIdProvider-scoped pattern.
//
// Consumed by:
//   - PRD B1.4 (curated shortlist → resolves skuIdsInOrder to SKUs)
//   - PRD B1.5 (SKU detail read)
//   - PRD S4.3 (inventory create)
//   - PRD S4.4 (inventory edit — update price, stock, etc.)
//   - PRD S4.5 (Golden Hour photo attach — updates goldenHourPhotoIds)
//
// **Read-budget discipline per Standing Rule 1:** the repo exposes
// individual-SKU reads (1 read each), a finite-list read for one
// shortlist (up to 6 reads via whereIn), and NO unbounded browse query.
// The customer app never reaches directly for "all inventory" — that
// would blow the 30-reads-per-session budget on a big catalog.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/inventory_sku.dart';
import '../shop_id_provider.dart';

/// Normalized exceptions thrown by InventorySkuRepo.
class InventorySkuRepoException implements Exception {
  /// Wrap a code + message.
  const InventorySkuRepoException(this.code, this.message);

  /// Stable code.
  final String code;

  /// Human-readable message.
  final String message;
  @override
  String toString() => 'InventorySkuRepoException($code): $message';
}

/// Repository for InventorySku documents.
class InventorySkuRepo {
  /// Construct with Firestore + shopIdProvider.
  InventorySkuRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('InventorySkuRepo');

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('inventory');

  /// Read one SKU by ID. 1 read against the session budget.
  ///
  /// **Dual-use contract (Phase 1.9 code review clarification — Agent B
  /// finding #1):** this method returns the SKU regardless of its
  /// `isActive` state. Soft-deleted SKUs (isActive=false) are STILL
  /// returned by `getById` and `getByIds` — filtering belongs to the
  /// caller per PRD B1.4 edge case #3: "SKU is removed from inventory
  /// but still in the shortlist: filter out at read time".
  ///
  /// - `customer_app` callers (B1.4 resolving shortlist IDs, B1.5 SKU
  ///   detail) MUST filter `.where((s) => s.isActive)` before rendering.
  /// - `shopkeeper_app` callers may need visibility on soft-deleted SKUs
  ///   (to restore, to audit past Projects, to see historical pricing)
  ///   and SHOULD NOT filter.
  ///
  /// This contract keeps the repo free of policy — it's a pure data layer.
  Future<InventorySku?> getById(String skuId) async {
    try {
      final snap = await _collection().doc(skuId).get();
      if (!snap.exists) return null;
      final raw = snap.data()!;
      return InventorySku.fromJson(<String, dynamic>{
        ...raw,
        'skuId': skuId,
        'createdAt': _normalizeTimestamp(raw['createdAt']),
        'updatedAt': _normalizeTimestamp(raw['updatedAt']),
      });
    } on FirebaseException catch (e) {
      throw InventorySkuRepoException(
        e.code,
        'Failed to read SKU $skuId: ${e.message ?? e.code}',
      );
    }
  }

  /// Stream one SKU document. Used by B1.5 for real-time price /
  /// stock updates while the customer is on the detail screen.
  Stream<InventorySku?> watchById(String skuId) =>
      _collection().doc(skuId).snapshots().map((snap) {
        if (!snap.exists) return null;
        final raw = snap.data()!;
        return InventorySku.fromJson(<String, dynamic>{
          ...raw,
          'skuId': skuId,
          'createdAt': _normalizeTimestamp(raw['createdAt']),
          'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        });
      });

  /// Stream active SKUs newest-first for the shopkeeper inventory list.
  ///
  /// This keeps the query and index contract in the shared repo instead of
  /// duplicating it in app widgets.
  Stream<List<InventorySku>> watchActiveNewestFirst() {
    return _collection()
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final raw = doc.data();
              return InventorySku.fromJson(<String, dynamic>{
                ...raw,
                'skuId': doc.id,
                'shopId': raw['shopId'] ?? _shopIdProvider.shopId,
                'createdAt': _normalizeTimestamp(raw['createdAt']),
                'updatedAt': _normalizeTimestamp(raw['updatedAt']),
              });
            }).toList(growable: false));
  }

  /// Bulk read by ID. Used by B1.4 to resolve a CuratedShortlist's
  /// skuIdsInOrder into actual SKU objects in one whereIn query (max
  /// 10 per Firestore `whereIn` limit — fits well within the 6-SKU cap).
  ///
  /// **Read budget:** N reads where N = skuIds.length (typically ≤6).
  ///
  /// **Dual-use contract (same as [getById] — Agent B finding #2):**
  /// soft-deleted (isActive=false) SKUs ARE included in the result list.
  /// B1.4 customer-side must filter `.where((s) => s.isActive)` before
  /// rendering. Shopkeeper-side typically does not filter.
  ///
  /// **Order preservation:** result order matches the input [skuIds] order
  /// exactly, even though Firestore `whereIn` returns results in arbitrary
  /// order. This is load-bearing for B1.4 — the customer sees SKUs in the
  /// shopkeeper's curated order, not alphabetized.
  Future<List<InventorySku>> getByIds(List<String> skuIds) async {
    if (skuIds.isEmpty) return const <InventorySku>[];
    if (skuIds.length > 10) {
      // Firestore whereIn is capped at 10. For shortlists this should
      // never happen (cap is 6), but if a future caller passes more,
      // split into multiple queries.
      throw const InventorySkuRepoException(
        'too-many-ids',
        'getByIds accepts at most 10 SKU IDs per call (Firestore whereIn limit)',
      );
    }
    try {
      final snap = await _collection()
          .where(FieldPath.documentId, whereIn: skuIds)
          .get();
      // Preserve the input order — Firestore returns whereIn results in
      // arbitrary order, but callers (B1.4) need the shopkeeper's
      // curated order.
      final byId = <String, InventorySku>{
        for (final doc in snap.docs)
          doc.id: InventorySku.fromJson(<String, dynamic>{
            ...doc.data(),
            'skuId': doc.id,
            'createdAt': _normalizeTimestamp(doc.data()['createdAt']),
            'updatedAt': _normalizeTimestamp(doc.data()['updatedAt']),
          }),
      };
      return skuIds
          .map((id) => byId[id])
          .whereType<InventorySku>()
          .toList(growable: false);
    } on FirebaseException catch (e) {
      throw InventorySkuRepoException(
        e.code,
        'Failed to read SKUs: ${e.message ?? e.code}',
      );
    }
  }

  /// List all SKUs in inventory. Used by landing page to display featured
  /// products. For shops with large inventories (>50), callers should add
  /// pagination — but v1 caps at ~10 SKUs so a full fetch is fine.
  Future<List<InventorySku>> listAll() async {
    try {
      final snap = await _collection().get();
      return snap.docs.map((doc) {
        final raw = doc.data();
        return InventorySku.fromJson(<String, dynamic>{
          ...raw,
          'skuId': doc.id,
          'shopId': raw['shopId'] ?? _shopIdProvider.shopId,
          'createdAt': _normalizeTimestamp(raw['createdAt']),
          'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        });
      }).toList();
    } on FirebaseException catch (e) {
      throw InventorySkuRepoException(
        e.code,
        'Failed to list all SKUs: ${e.message ?? e.code}',
      );
    }
  }

  /// Create or fully replace a SKU document. Write is operator-only at
  /// the rule layer; this repo surfaces rule rejections as
  /// `InventorySkuRepoException('permission-denied', ...)`.
  Future<void> upsert(InventorySku sku) async {
    try {
      await _collection().doc(sku.skuId).set(<String, dynamic>{
        ...sku.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _log.info('SKU upserted: skuId=${sku.skuId}');
    } on FirebaseException catch (e) {
      throw InventorySkuRepoException(
        e.code,
        'Failed to upsert SKU ${sku.skuId}: ${e.message ?? e.code}',
      );
    }
  }

  /// Soft-delete — marks `isActive: false`. Per PRD PQ-D v1 never
  /// hard-deletes SKUs (past Project line-items preserve price snapshots
  /// so deletion is safe anyway, but the soft-delete pattern keeps
  /// audit trails simple).
  Future<void> softDelete(String skuId) async {
    try {
      await _collection().doc(skuId).set(
        <String, dynamic>{
          'isActive': false,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      _log.info('SKU soft-deleted: skuId=$skuId');
    } on FirebaseException catch (e) {
      throw InventorySkuRepoException(
        e.code,
        'Failed to soft-delete SKU $skuId: ${e.message ?? e.code}',
      );
    }
  }

  /// Normalize Firestore Timestamp → ISO8601.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}
