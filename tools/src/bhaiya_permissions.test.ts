// =============================================================================
// bhaiya_permissions.test.ts
//
// Role-based permission tests for bhaiya-only Firestore and Storage paths.
//
// Covers:
//   Firestore:
//     1. bhaiya CAN write to /shops/{shopId}/theme/current
//     2. beta  CANNOT write to /shops/{shopId}/theme/current
//     3. munshi CANNOT write to /shops/{shopId}/theme/current
//     4. bhaiya CAN update shopLifecycle on /shops/{shopId}
//     5. beta  CANNOT update shopLifecycle on /shops/{shopId}
//     6. munshi CANNOT update shopLifecycle on /shops/{shopId}
//     7. any operator CAN update operational fields (presence/isOnline)
//        on /shops/{shopId} (non-bhaiya-only fields)
//
//   Storage:
//     8. bhaiya CAN write branding to /shops/{shopId}/branding/face.jpg
//     9. beta   CANNOT write branding (bhaiya-only after Sprint 3 tightening)
//    10. munshi  CANNOT write branding
//    11. bhaiya CAN write voice notes
//    12. beta   CAN write voice notes (bhaiya + beta per voiceNotes Firestore rule)
//    13. munshi  CANNOT write voice notes (Storage uses isShopOperator — the
//                munshi exclusion lives in the Firestore voiceNotes sub-collection
//                rule; Storage voice_notes are written via isShopOperator which
//                includes munshi. This test documents the current Storage state.)
//
// Run: firebase emulators:exec --only firestore,storage \
//        --project yugma-dukaan-rules-test \
//        "cd tools && npm run test:rules"
// =============================================================================

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, setDoc, updateDoc } from 'firebase/firestore';
import firebase from 'firebase/compat/app';
import 'firebase/compat/storage';
import { readFileSync } from 'fs';
import { resolve } from 'path';

const PROJECT_ID = 'yugma-dukaan-rules-test';
const FIRESTORE_RULES_PATH = resolve(__dirname, '../../firestore.rules');
const STORAGE_RULES_PATH   = resolve(__dirname, '../../storage.rules');

const SHOP_ID = 'shop_bhaiya_perm_test';

// Small PNG magic bytes — rules only check contentType metadata.
const IMAGE_BYTES = new Uint8Array([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
const AUDIO_BYTES = new Uint8Array([0xFF, 0xF1, 0x50, 0x80, 0x00, 0x1F, 0x00, 0x00]);

function upload(
  ref: firebase.storage.Reference,
  bytes: Uint8Array,
  meta: { contentType: string },
): Promise<void> {
  return ref.put(bytes, meta).then(() => undefined);
}

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(FIRESTORE_RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
    storage: {
      rules: readFileSync(STORAGE_RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 9199,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.clearStorage();

  // Seed the shop document so shopIsWritable() lookups resolve correctly.
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.collection('shops').doc(SHOP_ID).set({
      shopId: SHOP_ID,
      shopLifecycle: 'active',
      shopLifecycleChangedAt: new Date(),
      brandName: 'Test Bhaiya Shop',
      isOnline: false,
      presence: 'offline',
      taglineDevanagari: 'टेस्ट',
      taglineEnglish: 'test',
    });

    // Seed the theme doc so bhaiya can update (merge: true) it.
    await db
      .collection('shops')
      .doc(SHOP_ID)
      .collection('theme')
      .doc('current')
      .set({ shopId: SHOP_ID, primaryColorHex: '#7B1F1F', version: 1 });
  });
});

// ---- Auth context helpers ----------------------------------------------------

function asBhaiya() {
  return testEnv.authenticatedContext(`op-${SHOP_ID}-bhaiya`, {
    shopId: SHOP_ID,
    role: 'bhaiya',
    firebase: { sign_in_provider: 'google.com' },
  });
}

function asBeta() {
  return testEnv.authenticatedContext(`op-${SHOP_ID}-beta`, {
    shopId: SHOP_ID,
    role: 'beta',
    firebase: { sign_in_provider: 'google.com' },
  });
}

function asMunshi() {
  return testEnv.authenticatedContext(`op-${SHOP_ID}-munshi`, {
    shopId: SHOP_ID,
    role: 'munshi',
    firebase: { sign_in_provider: 'google.com' },
  });
}

// =============================================================================
// Firestore — /shops/{shopId}/theme/{themeDocId}
// =============================================================================

describe('Firestore — /shops/{shopId}/theme (bhaiya-only write)', () => {
  const themeData = { primaryColorHex: '#FFFFFF', updatedAt: new Date() };

  test('bhaiya CAN write to /theme/current', async () => {
    const db = asBhaiya().firestore();
    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
    await assertSucceeds(setDoc(ref, themeData, { merge: true }));
  });

  test('beta CANNOT write to /theme/current', async () => {
    const db = asBeta().firestore();
    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
    await assertFails(setDoc(ref, themeData, { merge: true }));
  });

  test('munshi CANNOT write to /theme/current', async () => {
    const db = asMunshi().firestore();
    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
    await assertFails(setDoc(ref, themeData, { merge: true }));
  });
});

// =============================================================================
// Firestore — /shops/{shopId} bhaiya-only fields (shopLifecycle)
// =============================================================================

describe('Firestore — /shops/{shopId} shopLifecycle update (bhaiya-only)', () => {
  test('bhaiya CAN update shopLifecycle on /shops/{shopId}', async () => {
    const db = asBhaiya().firestore();
    const ref = doc(db, 'shops', SHOP_ID);
    await assertSucceeds(updateDoc(ref, {
      shopLifecycle: 'deactivating',
      shopLifecycleChangedAt: new Date(),
      shopLifecycleReason: 'retiring',
    }));
  });

  test('beta CANNOT update shopLifecycle on /shops/{shopId}', async () => {
    const db = asBeta().firestore();
    const ref = doc(db, 'shops', SHOP_ID);
    await assertFails(updateDoc(ref, {
      shopLifecycle: 'deactivating',
      shopLifecycleChangedAt: new Date(),
      shopLifecycleReason: 'no permission',
    }));
  });

  test('munshi CANNOT update shopLifecycle on /shops/{shopId}', async () => {
    const db = asMunshi().firestore();
    const ref = doc(db, 'shops', SHOP_ID);
    await assertFails(updateDoc(ref, {
      shopLifecycle: 'deactivating',
      shopLifecycleChangedAt: new Date(),
      shopLifecycleReason: 'no permission',
    }));
  });

  test('beta CAN update non-bhaiya-only operational fields (presence)', async () => {
    // Verify the operational-field path is NOT accidentally locked to bhaiya.
    const db = asBeta().firestore();
    const ref = doc(db, 'shops', SHOP_ID);
    await assertSucceeds(updateDoc(ref, { isOnline: true, lastActiveAt: new Date() }));
  });

  test('munshi CAN update non-bhaiya-only operational fields (presence)', async () => {
    const db = asMunshi().firestore();
    const ref = doc(db, 'shops', SHOP_ID);
    await assertSucceeds(updateDoc(ref, { isOnline: true, lastActiveAt: new Date() }));
  });
});

// =============================================================================
// Storage — /shops/{shopId}/branding (bhaiya-only write)
// =============================================================================

describe('Storage — /shops/{shopId}/branding (bhaiya-only write)', () => {
  test('bhaiya CAN upload branding (face.jpg)', async () => {
    const storage = asBhaiya().storage();
    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
    await assertSucceeds(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
  });

  test('beta CANNOT upload branding (bhaiya-only after Sprint 3 tightening)', async () => {
    const storage = asBeta().storage();
    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
    await assertFails(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
  });

  test('munshi CANNOT upload branding', async () => {
    const storage = asMunshi().storage();
    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
    await assertFails(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
  });
});

// =============================================================================
// Storage — /shops/{shopId}/voice_notes (bhaiya + beta; munshi excluded)
//
// Per SAD §5 + voiceNotes Firestore rule: only bhaiya + beta record voice
// notes. The Storage voice_notes rule additionally blocks munshi at the
// binary-upload layer (defence-in-depth: `role != 'munshi'` added to prevent
// orphaned audio files when the Firestore metadata write is rejected).
// =============================================================================

describe('Storage — /shops/{shopId}/voice_notes (bhaiya + beta access)', () => {
  test('bhaiya CAN write a voice note', async () => {
    const storage = asBhaiya().storage();
    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/greeting.aac`);
    await assertSucceeds(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
  });

  test('beta CAN write a voice note', async () => {
    const storage = asBeta().storage();
    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/reply.aac`);
    await assertSucceeds(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
  });

  // Storage layer now also blocks munshi (role != 'munshi' in voice_notes write rule).
  // This prevents orphaned audio blobs when the Firestore metadata doc is rejected.
  test('munshi CANNOT write audio at Storage layer (blocked at both layers)', async () => {
    const storage = asMunshi().storage();
    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/munshi-attempt.aac`);
    await assertFails(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
  });
});
