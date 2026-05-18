import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/src/repositories/chat_thread_repo.dart';
import 'package:lib_core/src/shop_id_provider.dart';

const _shopId = 'sunil-trading-company';

void main() {
  test('getById normalizes Firestore Timestamp fields', () async {
    final firestore = FakeFirebaseFirestore();
    final repo = ChatThreadRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(_shopId),
    );

    await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('chatThreads')
        .doc('thread_ts')
        .set({
      'threadId': 'thread_ts',
      'shopId': _shopId,
      'projectId': 'project_ts',
      'customerUid': 'customer_uid',
      'customerDisplayName': 'Sunita',
      'participantUids': ['customer_uid'],
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 4, 12)),
      'lastMessageAt': Timestamp.fromDate(DateTime.utc(2026, 4, 13)),
      'lastMessagePreview': 'hello',
    });

    final thread = await repo.getById('thread_ts');

    expect(thread, isNotNull);
    expect(thread!.createdAt.toUtc(), DateTime.utc(2026, 4, 12));
    expect(thread.lastMessageAt!.toUtc(), DateTime.utc(2026, 4, 13));
  });
}
