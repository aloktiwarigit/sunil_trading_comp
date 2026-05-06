import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

void main() {
  group('Phase 2 Firestore contracts', () {
    late FakeFirebaseFirestore firestore;
    late ShopIdProvider shopIdProvider;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      shopIdProvider = const ShopIdProvider('shop_0');
    });

    test('CuratedShortlistRepo reads legacy skuIds as skuIdsInOrder', () async {
      await firestore
          .collection('shops')
          .doc('shop_0')
          .collection('curatedShortlists')
          .doc('shaadi')
          .set(<String, dynamic>{
        'occasionTag': 'shaadi',
        'skuIds': <String>['sku_2', 'sku_1'],
        'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
      });

      final repo = CuratedShortlistRepo(
        firestore: firestore,
        shopIdProvider: shopIdProvider,
      );

      final shortlists = await repo.watchAllActive().first;

      expect(shortlists, hasLength(1));
      expect(shortlists.single.shortlistId, 'shaadi');
      expect(shortlists.single.shopId, 'shop_0');
      expect(shortlists.single.occasion, ShortlistOccasion.shaadi);
      expect(shortlists.single.skuIdsInOrder, <String>['sku_2', 'sku_1']);
    });

    test('CuratedShortlistRepo writes canonical skuIdsInOrder only', () async {
      final repo = CuratedShortlistRepo(
        firestore: firestore,
        shopIdProvider: shopIdProvider,
      );

      await repo.upsert(
        CuratedShortlist(
          shortlistId: 'ladies',
          shopId: 'shop_0',
          occasion: ShortlistOccasion.ladies,
          titleDevanagari: const AppStringsHi().shortlistTitleLadies,
          titleEnglish: const AppStringsEn().shortlistTitleLadies,
          skuIdsInOrder: const <String>['sku_1', 'sku_3'],
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );

      final data = (await firestore
              .collection('shops')
              .doc('shop_0')
              .collection('curatedShortlists')
              .doc('ladies')
              .get())
          .data()!;

      expect(data['occasion'], 'ladies');
      expect(data['skuIdsInOrder'], <String>['sku_1', 'sku_3']);
      expect(data.containsKey('skuIds'), isFalse);
      expect(data.containsKey('occasionTag'), isFalse);
    });

    test('VoiceNoteRepo writes metadata under voiceNotes only', () async {
      final repo = VoiceNoteRepo(
        firestore: firestore,
        shopIdProvider: shopIdProvider,
      );

      await repo.create(
        VoiceNote(
          voiceNoteId: 'vn_1',
          shopId: 'shop_0',
          authorUid: 'op_1',
          authorRole: VoiceNoteAuthorRole.bhaiya,
          durationSeconds: 12,
          audioStorageRef: 'shops/shop_0/voice_notes/vn_1.m4a',
          audioSizeBytes: 1234,
          attachmentType: VoiceNoteAttachment.shopLanding,
          attachmentRefId: 'shop_0',
          recordedAt: DateTime.utc(2026, 1, 1),
        ),
      );

      final canonical = await firestore
          .collection('shops')
          .doc('shop_0')
          .collection('voiceNotes')
          .doc('vn_1')
          .get();
      final legacy = await firestore
          .collection('shops')
          .doc('shop_0')
          .collection('voice_notes')
          .doc('vn_1')
          .get();

      expect(canonical.exists, isTrue);
      expect(legacy.exists, isFalse);
    });

    test('UdhaarLedgerRepo streams runningBalance and normalizes dates',
        () async {
      final ledgers = firestore
          .collection('shops')
          .doc('shop_0')
          .collection('udhaarLedger');
      await ledgers.doc('ledger_low').set(<String, dynamic>{
        'shopId': 'shop_0',
        'customerId': 'customer_1',
        'recordedAmount': 500,
        'runningBalance': 100,
        'partialPaymentReferences': <String>[],
        'acknowledgedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
      });
      await ledgers.doc('ledger_high').set(<String, dynamic>{
        'shopId': 'shop_0',
        'customerId': 'customer_2',
        'recordedAmount': 900,
        'runningBalance': 700,
        'partialPaymentReferences': <String>[],
        'closedAt': Timestamp.fromDate(DateTime.utc(2026, 2, 1)),
      });

      final repo = UdhaarLedgerRepo(
        firestore: firestore,
        shopIdProvider: shopIdProvider,
      );

      final streamed = await repo.watchAllByRunningBalance().first;
      final ledgerLow = await repo.watchById('ledger_low').first;

      expect(
        streamed.map((ledger) => ledger.ledgerId),
        <String>['ledger_high', 'ledger_low'],
      );
      expect(ledgerLow!.acknowledgedAt!.toUtc(), DateTime.utc(2026, 1, 1));
    });

    test('ProjectRepo open-order count uses Project.state', () async {
      final projects =
          firestore.collection('shops').doc('shop_0').collection('projects');
      await projects.doc('draft').set(<String, dynamic>{'state': 'draft'});
      await projects
          .doc('committed')
          .set(<String, dynamic>{'state': 'committed'});
      await projects
          .doc('awaiting')
          .set(<String, dynamic>{'state': 'awaiting_verification'});
      await projects.doc('closed').set(<String, dynamic>{'state': 'closed'});

      final repo = ProjectRepo(
        firestore: firestore,
        shopIdProvider: shopIdProvider,
      );

      expect(await repo.watchOpenOrderCount().first, 2);
    });
  });
}
