// =============================================================================
// media_store_kill_switch_test.dart — P1-5 kill-switch integration tests.
//
// Verifies that MediaStoreCloudinaryFirebase refuses voice note and catalog
// image uploads when `isUploadKillSwitchActive` returns true, and that the
// upload path proceeds (reaches Firebase Storage) when the kill-switch is off.
//
// Why a separate file from media_store_default_test.dart?
//   The existing test covers kill-switch on uploadCatalogImage (lines 95–168)
//   and is focused on path validation + error mapping. This file is the
//   dedicated P1-5 integration surface for the kill-switch contract across
//   BOTH upload methods, making it easy to grep for "kill_switch" in CI logs.
// =============================================================================

import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/src/adapters/media_store.dart';
import 'package:lib_core/src/adapters/media_store_cloudinary_firebase.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseStorage extends Mock implements FirebaseStorage {}

class _MockReference extends Mock implements Reference {}

class _FakeSettableMetadata extends Fake implements SettableMetadata {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeSettableMetadata());
    // Uint8List is a final class; register a real empty instance so mocktail's
    // `any()` matcher can use it as a type-hint fallback.
    registerFallbackValue(Uint8List(0));
  });

  group('MediaStoreCloudinaryFirebase — kill-switch contract', () {
    late _MockFirebaseStorage mockStorage;
    late _MockReference mockRef;

    setUp(() {
      mockStorage = _MockFirebaseStorage();
      mockRef = _MockReference();
      when(() => mockStorage.ref(any())).thenReturn(mockRef);
    });

    // -------------------------------------------------------------------------
    // Test 1 — uploadVoiceNote: kill-switch active → throws killSwitchActive
    // -------------------------------------------------------------------------

    test(
      'uploadVoiceNote throws MediaStoreErrorCode.killSwitchActive '
      'when kill-switch probe returns true',
      () async {
        final adapter = MediaStoreCloudinaryFirebase(
          firebaseStorage: mockStorage,
          cloudinaryCloudName: 'yugma-test',
          isUploadKillSwitchActive: () async => true,
        );

        await expectLater(
          adapter.uploadVoiceNote(
            bytes: <int>[1, 2, 3],
            shopId: 'sunil-trading-company',
            voiceNoteId: 'vn_01HXYZ',
          ),
          throwsA(
            isA<MediaStoreException>().having(
              (e) => e.code,
              'code',
              MediaStoreErrorCode.killSwitchActive,
            ),
          ),
        );

        // Verify Firebase Storage was NOT contacted — kill-switch must
        // short-circuit before any network call (PRD I6.7 AC #7).
        verifyNever(() => mockStorage.ref(any()));
      },
    );

    // -------------------------------------------------------------------------
    // Test 2 — uploadVoiceNote: kill-switch inactive → reaches Firebase Storage
    // -------------------------------------------------------------------------

    test(
      'uploadVoiceNote reaches Firebase Storage when kill-switch is inactive',
      () async {
        // Arrange: kill-switch OFF; mock putData to throw a known Firebase
        // error so we can verify the ref was built without a real upload.
        when(() => mockRef.putData(any(), any())).thenThrow(
          FirebaseException(
            plugin: 'firebase_storage',
            code: 'retry-limit-exceeded',
            message: 'Simulated network failure',
          ),
        );

        final adapter = MediaStoreCloudinaryFirebase(
          firebaseStorage: mockStorage,
          cloudinaryCloudName: 'yugma-test',
          isUploadKillSwitchActive: () async => false,
        );

        // Act + Assert: expect a MediaStoreException (from the simulated
        // network error), NOT a killSwitchActive exception.
        await expectLater(
          adapter.uploadVoiceNote(
            bytes: <int>[1, 2, 3, 4],
            shopId: 'sunil-trading-company',
            voiceNoteId: 'vn_01HXYZ',
          ),
          throwsA(
            isA<MediaStoreException>().having(
              (e) => e.code,
              'code',
              // retry-limit-exceeded maps to MediaStoreErrorCode.network
              MediaStoreErrorCode.network,
            ),
          ),
        );

        // The canonical shop-scoped path MUST have been constructed,
        // proving the kill-switch did not block the call.
        verify(
          () => mockStorage.ref(
            'shops/sunil-trading-company/voice_notes/vn_01HXYZ.m4a',
          ),
        ).called(1);
      },
    );

    // -------------------------------------------------------------------------
    // Test 3 — uploadCatalogImage: kill-switch active → throws killSwitchActive
    // -------------------------------------------------------------------------

    test(
      'uploadCatalogImage throws MediaStoreErrorCode.killSwitchActive '
      'when kill-switch probe returns true',
      () async {
        final adapter = MediaStoreCloudinaryFirebase(
          firebaseStorage: mockStorage,
          cloudinaryCloudName: 'yugma-test',
          isUploadKillSwitchActive: () async => true,
        );

        await expectLater(
          adapter.uploadCatalogImage(
            bytes: <int>[1, 2, 3],
            shopId: 'sunil-trading-company',
            type: CatalogMediaType.skuPrimary,
          ),
          throwsA(
            isA<MediaStoreException>().having(
              (e) => e.code,
              'code',
              MediaStoreErrorCode.killSwitchActive,
            ),
          ),
        );

        // Firebase Storage must NOT be contacted when the kill-switch is on.
        verifyNever(() => mockStorage.ref(any()));
      },
    );
  });
}
