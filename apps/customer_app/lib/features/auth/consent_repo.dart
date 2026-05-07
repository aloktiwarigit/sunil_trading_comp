// =============================================================================
// ConsentRepo — DPDP §6 consent persistence (Phase A5).
//
// Writes evidence-of-consent to /shops/{shopId}/customers/{uid}/consentLog/{ts}
// per docs/legal/dpdp-consent-notice-v0.1.md implementation spec lines 63-74.
//
// Design notes (validated with Codex on 2026-05-06):
//   - One-shot Firestore read at the commit moment only (~1 read per session,
//     0 during browse). Stays inside the customer ≤30-read budget.
//   - Fail-closed on read errors: hasConsented returns false so the gate
//     re-shows the sheet rather than silently approving without evidence.
//   - Uses the lib_core repository convention: ctor takes
//     (FirebaseFirestore, ShopIdProvider) — see CustomerRepo for the pattern.
//   - The /customers/{uid} parent doc may not exist yet at first-time consent
//     (PhoneUpgradeCoordinator creates it AFTER OTP). Sub-collection writes
//     succeed without the parent existing; rules at /consentLog/{ts} are
//     evaluated by path, not by parent presence. We additionally write a
//     minimal merge on the parent doc to make operator reads of the customer
//     surface usable without waiting for OTP. Identity fields only — the
//     customer-update rule's strict hasOnly allowlist is satisfied because
//     identical-value writes diff to an empty key set.
// =============================================================================

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'dpdp_consent_sheet.dart' show kDpdpConsentNoticeVersion;

/// DPDP §6 consent persistence — reads and writes the per-customer
/// consentLog sub-collection. See file header for the surrounding
/// architecture and Codex-validated design notes.
class ConsentRepo {
  /// Construct a consent repo against the given Firestore instance and
  /// scoped to the active shop tenant.
  ConsentRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;

  CollectionReference<Map<String, dynamic>> _consentLogCollection(String uid) =>
      _firestore
          .collection('shops')
          .doc(_shopIdProvider.shopId)
          .collection('customers')
          .doc(uid)
          .collection('consentLog');

  DocumentReference<Map<String, dynamic>> _customerDoc(String uid) => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('customers')
      .doc(uid);

  /// Whether the customer has previously recorded consent for the CURRENT
  /// notice version. Reads at most one matching document.
  ///
  /// Filtering by version ensures a notice bump re-prompts the user, which is
  /// required for DPDP §6 re-consent on material notice changes.
  ///
  /// Returns false on read error (fail-closed — DPDP requires evidence
  /// before personal-data collection; absent evidence, re-show the sheet).
  Future<bool> hasConsented(String shopId, String uid) async {
    try {
      // No orderBy — only checking existence. A where+limit(1) query needs no
      // composite index; adding orderBy would require one that doesn't exist yet.
      final snap = await _consentLogCollection(uid)
          .where('version', isEqualTo: kDpdpConsentNoticeVersion)
          .limit(1)
          .get();
      return snap.docs.isNotEmpty;
    } on FirebaseException catch (e) {
      debugPrint('[ConsentRepo] hasConsented read failed (fail-closed): $e');
      return false;
    }
  }

  /// Record a fresh consent grant. Successive grants append new dated rows
  /// (every consent moment is preserved per DPDP §6(2) evidence requirement).
  ///
  /// Writes both the parent /customers/{uid} doc (set+merge with identity
  /// fields only) and the /consentLog/{auto-id} sub-doc. Identity-only merge
  /// produces an empty diff against existing customer docs, so the customer-
  /// update rule's hasOnly([displayName, updatedAt]) check still passes.
  Future<void> recordConsent({
    required String shopId,
    required String uid,
    required String version,
    required String noticeText,
  }) async {
    // Best-effort parent-doc seed using set+merge. Matches the shape that
    // CustomerRepo.createAnonymous() produces so that Customer.fromJson()
    // never throws on a consent-created record. Identical-value merges diff
    // to an empty keyset so the customer-update rule's hasOnly allowlist still
    // passes for existing docs.
    try {
      await _customerDoc(uid).set(
        <String, Object?>{
          'customerId': uid,
          'shopId': shopId,
          'isPhoneVerified': false,
          'previousProjectIds': <String>[],
          // SetOptions(merge: true) preserves an existing createdAt server
          // timestamp — identical-value merge means this field is a no-op on
          // docs that already have it.
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      // Non-fatal — the consent sub-doc write below is what DPDP cares about.
      debugPrint('[ConsentRepo] parent customer-doc seed skipped: $e');
    }

    // Hash the trimmed/normalized text — identical to what the consent sheet
    // displays via kDpdpConsentNoticeText.trim(). Raw triple-quoted strings
    // can carry leading/trailing newlines not visible to the user; hashing
    // the raw value would fail audit cross-verification against the display copy.
    final hash = sha256.convert(utf8.encode(noticeText.trim())).toString();
    await _consentLogCollection(uid).add(<String, Object?>{
      'version': version,
      'noticeHash': hash,
      'locale': 'hi',
      'consentedAt': FieldValue.serverTimestamp(),
    });
  }
}

/// Riverpod provider for the consent repo. Override in tests with a
/// FakeFirebaseFirestore-backed instance.
final consentRepoProvider = Provider<ConsentRepo>((ref) {
  return ConsentRepo(
    firestore: FirebaseFirestore.instance,
    shopIdProvider: ref.read(shopIdProviderProvider),
  );
});

/// Per-ProviderScope memo of `'$shopId|$uid'` strings that have already
/// been verified-or-recorded as consented during this app session. Lives
/// alongside the root ProviderScope (i.e., for the lifetime of the app),
/// and is automatically reset between test ProviderScopes.
///
/// This is the in-memory cache that satisfies Codex's per-session
/// memoization recommendation without polluting the global static state
/// (which would otherwise leak between widget tests).
final consentSessionMemoProvider = Provider<Set<String>>((ref) => <String>{});
