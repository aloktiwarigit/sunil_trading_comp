// =============================================================================
// media_store_kill_switch_test.dart — P1-5 kill-switch contract tests.
//
// Verifies the architectural split in MediaStoreCloudinaryFirebase:
//   - uploadCatalogImage IS gated by isUploadKillSwitchActive (Cloudinary
//     budget protection per PRD I6.7 AC #7).
//   - uploadVoiceNote is NOT gated by that probe — the probe is wired to
//     `listener.isCloudinaryBlocked`, a Cloudinary-specific flag that must
//     not block Firebase Storage voice notes.
//
// See the comment at media_store_cloudinary_firebase.dart uploadVoiceNote()
// for the full architectural rationale.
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
    registerFallbackValue(Uint8List(0));
  });

  group('MediaStoreCloudinaryFirebase — kill-switch contract', () {
    late _MockFirebaseStorage mockStorage;
    late _MockReference mockRef;

    setUp(() {
      mockStorage = _MockFirebaseStorage();
      mockRef = _MockReference();
      // uploadVoiceNote calls ref(path) — one-arg form.
      when(() => mockStorage.ref(any())).thenReturn(mockRef);
      // uploadCatalogImage calls ref() (no arg) then .child(path) — zero-arg form
      // is distinct in mocktail; stub both and chain the child call.
      when(() => mockStorage.ref()).thenReturn(mockRef);
      when(() => mockRef.child(any())).thenReturn(mockRef);
    });

    // -------------------------------------------------------------------------
    // Test 1 — uploadCatalogImage: kill-switch active → killSwitchActive thrown
    // -------------------------------------------------------------------------

    test(
      'uploadCatalogImage throws killSwitchActive when probe returns true',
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

        // Firebase Storage must NOT be contacted (PRD I6.7 AC #7).
        // uploadCatalogImage calls ref() with no args — use the zero-arg form.
        verifyNever(() => mockStorage.ref());
      },
    );

    // -------------------------------------------------------------------------
    // Test 2 — uploadVoiceNote: Cloudinary kill-switch does NOT block it.
    // Voice notes go to Firebase Storage — blocking them on the Cloudinary
    // budget flag would be a regression.
    // -------------------------------------------------------------------------

    test(
      'uploadVoiceNote is NOT blocked by the Cloudinary kill-switch probe',
      () async {
        // Arrange: Cloudinary kill-switch is active; mock putData so the upload
        // reaches Firebase Storage but throws a known error (no real network).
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
          isUploadKillSwitchActive: () async => true, // Cloudinary blocked
        );

        // Expect a network error, NOT a killSwitchActive error.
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

        // Firebase Storage WAS contacted — kill-switch did not short-circuit it.
        verify(
          () => mockStorage.ref(
            'shops/sunil-trading-company/voice_notes/vn_01HXYZ.m4a',
          ),
        ).called(1);
      },
    );

    // -------------------------------------------------------------------------
    // Test 3 — uploadCatalogImage: kill-switch inactive → reaches Firebase
    // -------------------------------------------------------------------------

    test(
      'uploadCatalogImage reaches Firebase Storage when kill-switch is inactive',
      () async {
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
              // uploadCatalogImage wraps all post-kill-switch errors as
              // uploadFailed (generic catch) — unlike uploadVoiceNote which
              // uses on FirebaseException and maps to network.
              MediaStoreErrorCode.uploadFailed,
            ),
          ),
        );

        // Firebase Storage WAS called — kill-switch did not block.
        // uploadCatalogImage calls ref() with no args — verify the zero-arg form.
        verify(() => mockStorage.ref()).called(1);
      },
    );
  });
}
