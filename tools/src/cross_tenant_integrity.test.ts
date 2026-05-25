// =============================================================================
// cross_tenant_integrity.test.ts
//
// THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
//
// Runs the actual `firestore.rules` file against the Firebase emulator and
// asserts that:
//   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
//   2. A shop_1 operator CANNOT write to any shop_0 collection
//   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
//   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
//      (interest, dueDate, overdueFee, etc. — ADR-010)
//   5. Anonymous users are scoped correctly
//
// NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
//   The SAD §6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
//   FakeFirebaseFirestore does NOT actually enforce security rules — it
//   simulates the data layer only. This TS test is therefore the actual rules
//   enforcement test (uses @firebase/rules-unit-testing against a live
//   emulator). The Dart-side counterpart instead validates SHAPE invariants
//   (every model has a shopId field) — complementary, not duplicate.
//
// Run: cd tools && npm run test:rules
// CI:  .github/workflows/ci-cross-tenant-test.yml
// =============================================================================

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { serverTimestamp } from 'firebase/firestore';
import { readFileSync } from 'fs';
import { resolve } from 'path';

const PROJECT_ID = 'yugma-dukaan-rules-test';
const RULES_PATH = resolve(__dirname, '../../firestore.rules');

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();

  // Seed shop_0 and shop_1 with one document of every entity type via the
  // privileged "withSecurityRulesDisabled" context.
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();

    for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
      await db.collection('shops').doc(shopId).set({
        shopId,
        brandName: `Synthetic Shop ${shopId}`,
        ownerUid: `op-${shopId}-owner`,
        shopLifecycle: 'active',
        shopLifecycleChangedAt: new Date(),
      });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('theme')
        .doc('current')
        .set({ shopId, primaryColor: '#000', version: 1 });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('udhaarLedger')
        .doc('udh-1')
        .set({
          shopId,
          customerId: 'cust-1',
          recordedAmount: 10000,
          runningBalance: 10000,
          // SAD v1.0.4 RBI guardrail fields
          reminderOptInByBhaiya: false,
          reminderCountLifetime: 0,
          reminderCadenceDays: 14,
        });

      // SAD v1.0.4 §5 feedback sub-collection (S4.17 NPS + burnout).
      await db
        .collection('shops')
        .doc(shopId)
        .collection('feedback')
        .doc('fb-seed-nps')
        .set({
          feedbackId: 'fb-seed-nps',
          shopId,
          type: 'customer_nps',
          authorUid: `cust-${shopId}-uid`,
          authorRole: 'customer',
          score: 9,
          createdAt: new Date(),
        });

      await db.collection('operators').doc(`op-${shopId}-owner`).set({
        uid: `op-${shopId}-owner`,
        shopId,
        // Canonical role per Dart enum (bhaiya/beta/munshi). The
        // firestore.rules `isShopOperator` helper expects these names —
        // earlier 'shopkeeper' value was stale (drift §15.2.C resolved
        // on the rule side; the test seed lagged).
        role: 'bhaiya',
      });

      // WS5.1 seed — chatThread for cross-tenant isolation tests.
      await db
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc('thread-p1')
        .set({
          shopId,
          threadId: 'thread-p1',
          customerUid: `cust-${shopId}-uid`,
          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
          unreadCountForCustomer: 0,
          // Phase 7a r3 (Codex r3 #2): canonical field is
          // unreadCountForShopkeeper per chat_thread.dart:25.
          unreadCountForShopkeeper: 1,
          lastMessagePreview: 'नमस्ते',
          createdAt: new Date(),
        });

      // WS5.2 seed — decision_circle for cross-tenant isolation tests.
      await db
        .collection('shops')
        .doc(shopId)
        .collection('decision_circles')
        .doc('dc-p1')
        .set({
          shopId,
          dcId: 'dc-p1',
          creatorUid: `cust-${shopId}-uid`,
          personas: [],
          createdAt: new Date(),
        });

      // WS5.5 seeds — additional subcollections for expanded cross-tenant coverage.

      await db
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc('proj-seed')
        .set({
          shopId,
          projectId: 'proj-seed',
          customerId: `cust-${shopId}-uid`,
          customerUid: `cust-${shopId}-uid`,
          state: 'draft',
          totalAmount: 25000,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('customers')
        .doc(`cust-${shopId}-uid`)
        .set({
          shopId,
          customerId: `cust-${shopId}-uid`,
          isPhoneVerified: false,
          previousProjectIds: [],
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('customer_memory')
        .doc(`cust-${shopId}-uid`)
        .set({
          shopId,
          uid: `cust-${shopId}-uid`,
          notes: 'Test note',
          updatedAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('inventory')
        .doc('sku-seed')
        .set({
          shopId,
          skuId: 'sku-seed',
          nameHindi: 'अलमारी',
          isActive: true,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('voiceNotes')
        .doc('vn-seed')
        .set({
          shopId,
          voiceNoteId: 'vn-seed',
          authorUid: `op-${shopId}-owner`,
          storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('curatedShortlists')
        .doc('cs-seed')
        .set({
          shopId,
          shortlistId: 'cs-seed',
          occasion: 'shaadi',
          skuIdsInOrder: [],
          isActive: true,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('golden_hour_photos')
        .doc('gh-seed')
        .set({
          shopId,
          photoId: 'gh-seed',
          operatorUid: `op-${shopId}-owner`,
          cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('telemetry')
        .doc('media-seed')
        .set({
          shopId,
          period: '2026-04',
          voiceNoteMinutes: 0,
          imageCount: 0,
          updatedAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('today_tasks')
        .doc('task-seed')
        .set({
          shopId,
          taskId: 'task-seed',
          operatorUid: `op-${shopId}-owner`,
          completed: false,
          createdAt: new Date(),
        });

      // /shops/{shopId}/operators — shop-scoped subcollection (distinct from
      // the top-level /operators/{uid} collection seeded above).
      await db
        .collection('shops')
        .doc(shopId)
        .collection('operators')
        .doc(`op-${shopId}-owner`)
        .set({
          uid: `op-${shopId}-owner`,
          shopId,
          role: 'bhaiya',
        });
    }

    // WS5.3 seed — global system doc. Written via Admin SDK (rules-disabled)
    // to mirror how Cloud Functions write it. Client reads are gated by
    // isYugmaAdmin() — shop operators and customers must never reach this.
    await db.collection('system').doc('audit_results').set({
      createdAt: new Date(),
      summary: { flagged: 0, checked: 0 },
    });
  });
});

// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------

function ctxAsShopOperator(shopId: string) {
  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
    shopId,
    // Canonical role per Dart enum + rule helper (drift §15.2.C).
    role: 'bhaiya',
    firebase: { sign_in_provider: 'google.com' },
  });
}

function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
  return testEnv.authenticatedContext(uid, {
    shopId,
    firebase: { sign_in_provider: 'phone' },
  });
}

async function setShopLifecycle(
  shopId: string,
  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
): Promise<void> {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await ctx
      .firestore()
      .collection('shops')
      .doc(shopId)
      .update({ shopLifecycle: lifecycle });
  });
}

// Sub-collections under /shops/{shopId} that contain PII / shop-private
// data and must NOT be readable across tenants.
// WS5.5: expanded from 4 to 10 — covers all shop-scoped subcollections
// whose read rules gate on isShopOperator/isShopMember/isCustomerOf rather
// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
// golden_hour_photos all use isSignedIn() and are intentionally public.
const PRIVATE_SUB_COLLECTIONS = [
  'udhaarLedger',
  'feedback',
  'projects',
  'customers',
  'customer_memory',
  'chatThreads',
  'decision_circles',
  'telemetry',
  'today_tasks',
  'operators',
];

// Sub-collections that are intentionally readable by any signed-in user
// (the marketing site + customer apps need them for branding, catalog
// browsing, and runtime flags). Cross-tenant read here is DESIGN, not a leak.
// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
// — all use `allow read: if isSignedIn()`.
const PUBLIC_SUB_COLLECTIONS = [
  'theme',
  'featureFlags',
  'inventory',
  'voiceNotes',
  'curatedShortlists',
  'golden_hour_photos',
];

// -----------------------------------------------------------------------------
// Test cases — PRD I6.4 ACs #5–#7
// -----------------------------------------------------------------------------

describe('Cross-tenant integrity (rules.test)', () => {
  // ---- AC #5: cross-tenant READ rejection ----

  describe('shop_1 operator → shop_0 reads', () => {
    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_1 operator cannot read /shops/shop_0/%s (private)',
      async (collection) => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertFails(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test.each(PUBLIC_SUB_COLLECTIONS)(
      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
      async (collection) => {
        // Theme + feature-flag mirrors are intentionally signed-in-readable
        // so the marketing site and customer apps can render any shop's
        // branding without per-shop auth. Cross-tenant READ here is design,
        // not a leak — write paths remain shop-scoped (see operator write
        // rejection tests below).
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',
      async () => {
        // The shop doc itself (brandName, ownerUid, lifecycle) is public
        // for marketing site discovery. PII lives under shop-scoped
        // sub-collections (customers/, customer_memory/, udhaarLedger/)
        // which are tenant-private — see PRIVATE_SUB_COLLECTIONS tests.
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(db.collection('shops').doc('shop_0').get());
      },
    );
  });

  // ---- AC #6: cross-tenant WRITE rejection ----

  describe('shop_1 operator → shop_0 writes', () => {
    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_0',
            customerId: 'malicious',
            recordedAmount: 999,
            runningBalance: 999,
          }),
      );
    });

    test('shop_1 operator cannot update shop_0/theme/current', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('theme')
          .doc('current')
          .update({ primaryColor: '#FF0000' }),
      );
    });
  });

  // ---- Sanity: same-shop reads/writes succeed (no false positives) ----

  describe('shop_1 operator → shop_1 reads (must succeed)', () => {
    test('shop_1 operator can read /shops/shop_1', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(db.collection('shops').doc('shop_1').get());
    });

    test('shop_1 operator can read /shops/shop_1/theme/current', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('theme')
          .doc('current')
          .get(),
      );
    });
  });

  // ---- AC #7: udhaar forbidden vocabulary (ADR-010) ----

  describe('udhaar ledger forbidden vocabulary (ADR-010)', () => {
    const FORBIDDEN_FIELDS = [
      'interest',
      'interestRate',
      'overdueFee',
      'dueDate',
      'lendingTerms',
      'borrowerObligation',
      'defaultStatus',
      'collectionAttempt',
    ];

    test.each(FORBIDDEN_FIELDS)(
      'rejects udhaar write containing forbidden field: %s',
      async (forbiddenField) => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 10000,
              runningBalance: 10000,
              [forbiddenField]: 'malicious-value',
            }),
        );
      },
    );

    test('allows udhaar write with only permitted fields', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_1',
            customerId: 'cust-1',
            recordedAmount: 5000,
            runningBalance: 5000,
            acknowledgedAt: new Date(),
            partialPaymentReferences: [],
          }),
      );
    });
  });

  // ---- Default deny ----

  describe('catch-all default deny', () => {
    test('unknown top-level collection is denied for any user', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(db.collection('martian_data').doc('any').get());
    });

    test('unauthenticated user cannot read any shop', async () => {
      const db = testEnv.unauthenticatedContext().firestore();
      await assertFails(db.collection('shops').doc('shop_1').get());
    });
  });

  // -------------------------------------------------------------------------
  // SAD v1.0.4 ADR-013 — Shop lifecycle write-freeze (R16 / DPDP Act)
  // -------------------------------------------------------------------------

  describe('shop lifecycle write-freeze (ADR-013)', () => {
    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
      'shopLifecycle=%s rejects operator writes to udhaarLedger',
      async (lifecycle) => {
        await setShopLifecycle('shop_1', lifecycle);
        const db = ctxAsShopOperator('shop_1').firestore();

        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 5000,
              runningBalance: 5000,
            }),
        );
      },
    );

    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
      // Sanity: with active state, same write succeeds (no false positive)
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_1',
            customerId: 'cust-1',
            recordedAmount: 5000,
            runningBalance: 5000,
          }),
      );
    });

    test('shopLifecycle=deactivating rejects theme/current writes', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('theme')
          .doc('current')
          .update({ primaryColor: '#FF0000' }),
      );
    });

    test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();

      await assertSucceeds(db.collection('shops').doc('shop_1').get());
    });
  });

  // -------------------------------------------------------------------------
  // PRD I6.12 AC #5(b) + #5(c) + #6 — partition-discipline rule enforcement
  // -------------------------------------------------------------------------
  //
  // These tests verify that the Firestore security rule layer (not just the
  // Dart type system) rejects cross-partition writes. This is critical
  // because a malicious customer_app build could bypass the Dart sealed-union
  // partition and write raw Maps directly to Firestore — the rule layer is
  // the last line of defense.
  //
  // Added in Sprint 2.3 cleanup per code review finding Agent B 🟡 #4.
  // Note: the v1 firestore.rules does NOT yet have Project/ChatThread/
  // UdhaarLedger sub-collection rules because those stories land in Sprint
  // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`
  // sub-collection as the partition test surface because it's the only
  // rule that ships with Sprint 1 and has forbidden-vocabulary discipline.
  // Sprint 4+ will add Project + ChatThread partition tests when those
  // rules exist.

  describe('partition discipline at rule layer (PRD I6.12 AC #5(b)/#6)', () => {
    test(
      'udhaar forbidden-field write is rejected at rule layer even from ' +
        'authenticated operator (PRD I6.12 AC #6 + ADR-010)',
      async () => {
        const db = ctxAsShopOperator('shop_1').firestore();
        // Walk through every forbidden field individually — confirms that
        // the rule's hasForbiddenUdhaarFields() helper is exhaustive AND
        // that the rule layer rejects regardless of the operator's tier.
        // This is the multi-day offline replay invariant: even if a
        // compromised client construction bypasses the Dart partition
        // patches and builds a raw Map with forbidden fields, the rule
        // layer blocks it.
        for (const field of [
          'interest',
          'interestRate',
          'overdueFee',
          'dueDate',
          'lendingTerms',
          'borrowerObligation',
          'defaultStatus',
          'collectionAttempt',
        ]) {
          await assertFails(
            db
              .collection('shops')
              .doc('shop_1')
              .collection('udhaarLedger')
              .add({
                shopId: 'shop_1',
                customerId: 'cust-1',
                recordedAmount: 1000,
                runningBalance: 1000,
                [field]: 'any-value',
              }),
          );
        }
      },
    );

    test(
      'udhaar operator write with only allowed fields succeeds ' +
        '(no false positives)',
      async () => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 10000,
              runningBalance: 7500,
              acknowledgedAt: new Date(),
              partialPaymentReferences: ['txn-1', 'txn-2'],
              // SAD v1.0.4 RBI guardrail fields (not forbidden)
              reminderOptInByBhaiya: true,
              reminderCountLifetime: 1,
              reminderCadenceDays: 14,
            }),
        );
      },
    );

    test(
      'customer cannot write to udhaarLedger at all (ADR-010 ' +
        'shopkeeper-initiated only)',
      async () => {
        const db = ctxAsCustomer('shop_1').firestore();
        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 5000,
              runningBalance: 5000,
            }),
        );
      },
    );

    test(
      'theme/current writes are operator-only (customer partition rejection)',
      async () => {
        const db = ctxAsCustomer('shop_1').firestore();
        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('theme')
            .doc('current')
            .update({ primaryColor: '#FFFFFF' }),
        );
      },
    );
  });

  // -------------------------------------------------------------------------
  // SAD v1.0.4 §5 feedback sub-collection (S4.17 NPS + burnout)
  // -------------------------------------------------------------------------

  // -------------------------------------------------------------------------
  // §15.1.B Triple Zero invariant — server-side rule enforcement
  // -------------------------------------------------------------------------

  describe('Triple Zero invariant at project close (§15.1.B)', () => {
    async function seedProjectInDelivering(
      shopId: string,
      projectId: string,
      totalAmount: number,
      amountReceivedByShop: number,
    ): Promise<void> {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(projectId)
          .set({
            shopId,
            projectId,
            customerId: `cust-${shopId}-uid`,
            customerUid: `cust-${shopId}-uid`,
            state: 'delivering',
            totalAmount,
            amountReceivedByShop,
            lineItems: [],
            createdAt: new Date(),
          });
      });
    }

    test('operator close with matched Triple Zero succeeds', async () => {
      await seedProjectInDelivering('shop_1', 'p-tz-ok', 25000, 25000);
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-ok')
          .update({ state: 'closed', updatedAt: new Date() }),
      );
    });

    test('operator close with mismatched amounts is REJECTED', async () => {
      await seedProjectInDelivering('shop_1', 'p-tz-bad', 25000, 24000);
      const db = ctxAsShopOperator('shop_1').firestore();
      // The threat model: a REST client bypassing the Dart typed patches
      // tries to close while the shop received less than totalAmount.
      // Dart-side `Project.zeroCommissionSatisfied` would catch this in
      // the in-process patch path; this assertion proves the rule layer
      // catches it independently.
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-bad')
          .update({ state: 'closed', updatedAt: new Date() }),
      );
    });

    test('operator close where mismatch is repaired in same write succeeds', async () => {
      await seedProjectInDelivering('shop_1', 'p-tz-fix', 25000, 24000);
      const db = ctxAsShopOperator('shop_1').firestore();
      // Same write that closes also corrects amountReceivedByShop to
      // match totalAmount → invariant satisfied at write time.
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-fix')
          .update({
            state: 'closed',
            amountReceivedByShop: 25000,
            updatedAt: new Date(),
          }),
      );
    });

    test('non-close state transitions still allow transient mismatch', async () => {
      // Earlier states (draft → negotiating, etc.) are allowed to have
      // amountReceivedByShop != totalAmount. The invariant is only
      // enforced AT close.
      await seedProjectInDelivering('shop_1', 'p-tz-draft', 25000, 0);
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-draft')
          .update({ totalAmount: 26000, updatedAt: new Date() }),
      );
    });
  });

  describe('feedback collection (S4.17, SAD v1.0.4)', () => {
    test('shop_1 operator cannot read shop_0 feedback (cross-tenant)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('feedback').get(),
      );
    });

    test('shop_1 operator can read own shop_1 feedback', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').collection('feedback').get(),
      );
    });

    test('customer can create own customer_nps feedback', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();

      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .add({
            feedbackId: 'fb-new-1',
            shopId: 'shop_1',
            type: 'customer_nps',
            authorUid: uid,
            authorRole: 'customer',
            score: 8,
            createdAt: new Date(),
          }),
      );
    });

    test('customer cannot create shopkeeper_burnout_self_report (wrong role)', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .add({
            feedbackId: 'fb-spoofed',
            shopId: 'shop_1',
            type: 'shopkeeper_burnout_self_report',
            authorUid: uid,
            authorRole: 'customer',
            score: 10,
            createdAt: new Date(),
          }),
      );
    });

    test('customer cannot spoof authorUid as another user', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .add({
            feedbackId: 'fb-spoof-uid',
            shopId: 'shop_1',
            type: 'customer_nps',
            authorUid: 'someone-else',
            authorRole: 'customer',
            score: 5,
            createdAt: new Date(),
          }),
      );
    });

    test('feedback is immutable after create (no update)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .doc('fb-seed-nps')
          .update({ score: 1 }),
      );
    });

    test('feedback is not deletable', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .doc('fb-seed-nps')
          .delete(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.1 — chatThreads cross-tenant isolation (PR gate for shop #2)
  // Verifies that the bare `isSignedIn()` read rule has been replaced with
  // a tenant-scoped predicate (customerUid match OR isShopOperator(shopId)).
  // -------------------------------------------------------------------------

  describe('WS5.1 — chatThreads cross-tenant isolation', () => {
    test('shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
      );
    });

    test('shop_1 operator can read /shops/shop_1/chatThreads (own shop — no false positive)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
      );
    });

    test('shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)', async () => {
      // Simulates an anonymous customer who has no shopId token
      // claim but whose UID matches the customerUid stored on the thread.
      const uid = 'cust-shop_0-uid';
      const db = testEnv
        .authenticatedContext(uid, {
          firebase: { sign_in_provider: 'anonymous' },
          // Intentionally no shopId claim — anonymous users don't have it.
        })
        .firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('chatThreads')
          .doc('thread-p1')
          .get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.2 — decision_circles cross-tenant isolation (PR gate for shop #2)
  // Verifies that the bare `isSignedIn()` read rule has been replaced with
  // isShopMember(shopId), which checks the shopId token claim.
  // -------------------------------------------------------------------------

  describe('WS5.2 — decision_circles cross-tenant isolation', () => {
    test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('decision_circles')
          .get(),
      );
    });

    test('shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decision_circles')
          .get(),
      );
    });

    // ---------------------------------------------------------------------
    // A3 (drift §15.1.X) — canonical-path contract
    //
    // Background: functions/src/join_decision_circle.ts previously wrote to
    // /shops/{shopId}/decisionCircle (camelCase singular) on the legacy
    // phone-collision merge path while every other surface — rules,
    // customer app, this harness — uses /shops/{shopId}/decision_circles.
    // Admin SDK bypassed rules so the CF "succeeded" but produced an
    // unprotected ghost collection.
    //
    // These tests pin the contract:
    //   1. The canonical `decision_circles` path is rules-enforced.
    //   2. The legacy `decisionCircle` path has NO matching rule and is
    //      therefore default-denied for clients. If a future regression
    //      reintroduces it, no client can read what the CF wrote — the
    //      split-brain reappears immediately, caught here.
    //   3. Cross-tenant: shop_2 cannot read shop_1's decision_circles
    //      (extends WS5.2 to the third synthetic tenant).
    // ---------------------------------------------------------------------
    test('legacy /decisionCircle path has no matching rule — operator read is denied (default-deny)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decisionCircle') // camelCase singular — must NOT be allowed
          .get(),
      );
    });

    test('legacy /decisionCircle path has no matching rule — operator write is denied (default-deny)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decisionCircle')
          .doc('uid_legacy_probe')
          .set({
            shopId: 'shop_1',
            uid: 'uid_legacy_probe',
          }),
      );
    });

    test('shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)', async () => {
      const db = ctxAsShopOperator('shop_2').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decision_circles')
          .get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.3 — /system/* reads restricted to isYugmaAdmin (PR gate for shop #2)
  // Any bhaiya from any shop could previously read all of /system/* because
  // the rule checked `callerRole() == 'bhaiya'` without requiring the
  // yugmaAdmin custom claim. Now only Yugma Labs admins (claim yugmaAdmin==true)
  // may client-read these docs. Cloud Functions use Admin SDK and are unaffected.
  // -------------------------------------------------------------------------

  describe('WS5.3 — /system/* reads restricted to isYugmaAdmin', () => {
    test('shop_1 operator cannot read /system/audit_results (bhaiya claim, not yugmaAdmin)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('system').doc('audit_results').get(),
      );
    });

    test('anonymous customer cannot read /system/audit_results', async () => {
      const db = testEnv
        .authenticatedContext('anon-cust-1', {
          firebase: { sign_in_provider: 'anonymous' },
          // No shopId, no yugmaAdmin — anonymous customers have neither.
        })
        .firestore();
      await assertFails(
        db.collection('system').doc('audit_results').get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.4 — multiTenantAudit missing-shopId detection
  // The CF's violation-detection condition must flag docs whose shopId field
  // is entirely absent (undefined), not only docs with a wrong shopId value.
  // The scheduled CF is not directly invocable from the emulator context, so
  // we verify the condition logic: once by running it against a seeded doc,
  // once as a pure-logic regression to document the old-vs-new behaviour.
  // -------------------------------------------------------------------------

  describe('WS5.4 — multiTenantAudit missing-shopId detection', () => {
    test('doc without shopId field is flagged by the fixed audit condition', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .doc('udh-missing-shopid')
          .set({
            customerId: 'cust-x',
            recordedAmount: 5000,
            runningBalance: 5000,
            // shopId intentionally omitted — the silent-bug scenario
          });
      });

      const violations: string[] = [];
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const snap = await ctx
          .firestore()
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .get();

        const shopId = 'shop_1';
        for (const doc of snap.docs) {
          const data = doc.data();
          // Fixed condition: undefined !== shopId → violation flagged
          if (data.shopId !== shopId) {
            violations.push(doc.id);
          }
        }
      });

      expect(violations).toContain('udh-missing-shopid');
    });

    test('old broken condition silently misses docs with no shopId field', () => {
      // Pure logic regression — no emulator I/O needed.
      const data: Record<string, unknown> = {
        customerId: 'cust-x',
        recordedAmount: 5000,
        runningBalance: 5000,
        // shopId absent → data.shopId === undefined
      };
      const shopId = 'shop_1';

      const brokenCondition =
        data.shopId !== undefined && data.shopId !== shopId;
      const fixedCondition = data.shopId !== shopId;

      expect(brokenCondition).toBe(false); // bug: violation silently missed
      expect(fixedCondition).toBe(true);   // fix: violation correctly detected
    });
  });

  // -------------------------------------------------------------------------
  // WS5.5 — 3-way isolation (shop_2 operator cannot read shop_0 or shop_1)
  // Verifies that cross-tenant denial is not a 2-shop coincidence but holds
  // for any N-th tenant. shop_2 is seeded identically to shop_0/shop_1 in
  // beforeEach so all private subcollections have at least one document.
  // -------------------------------------------------------------------------

  describe('WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1)', () => {
    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_2 operator cannot read /shops/shop_0/%s',
      async (collection) => {
        const db = ctxAsShopOperator('shop_2').firestore();
        await assertFails(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_2 operator cannot read /shops/shop_1/%s',
      async (collection) => {
        const db = ctxAsShopOperator('shop_2').firestore();
        await assertFails(
          db.collection('shops').doc('shop_1').collection(collection).get(),
        );
      },
    );

    test('shop_2 operator can read own /shops/shop_2 doc (no false positive)', async () => {
      const db = ctxAsShopOperator('shop_2').firestore();
      await assertSucceeds(db.collection('shops').doc('shop_2').get());
    });
  });

  // -------------------------------------------------------------------------
  // Phase 1 — cross-tenant write hardening
  // These tests are RED against the pre-Phase-1 rules. Each asserts a write
  // that must be denied but was previously allowed due to missing guards.
  // -------------------------------------------------------------------------

  describe('Phase 1 — projects: cross-tenant create + ownership immutability', () => {
    test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
      // shop_1 op has shopId:'shop_1' claim — they must not be able to write
      // into another shop's projects namespace even by setting shopId in data.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('projects').add({
          shopId: 'shop_0',
          customerUid: 'op-shop_1-owner',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        }),
      );
    });

    test('operator cannot mutate shopId on own project (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ shopId: 'shop_1', updatedAt: new Date() }),
      );
    });

    test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
      );
    });

    // -------------------------------------------------------------------------
    // Phase 5B — /projects create identity + money-state allowlist
    //
    // Adds three negative tests (customerId mismatch, amountReceivedByShop
    // pre-pollution, settlement-field pre-set) and two green-path tests
    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
    // body — guards against the rule accidentally rejecting the live customer
    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
    // -------------------------------------------------------------------------

    test('Phase 5B — project create rejects customerId mismatch', async () => {
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p1').set({
          projectId: 'p1',
          shopId: 'shop_1',
          customerUid: 'alice', // matches caller
          customerId: 'mallory', // does NOT match caller — should be rejected
          state: 'draft',
          totalAmount: 0,
          lineItems: [],
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
      // (it is part of the existing ProjectRepo.createDraft body) but
      // constrains the value to == 0. Any non-zero value at create is
      // money-state pre-pollution.
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p2').set({
          projectId: 'p2',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
      // Guards against accidentally tightening the rule to exclude
      // amountReceivedByShop entirely, which would break the existing
      // ProjectRepo.createDraft body (which writes 0).
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p2b').set({
          projectId: 'p2b',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0, // explicitly 0 — must be allowed
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — project create rejects pre-set paidAt', async () => {
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p3').set({
          projectId: 'p3',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          paidAt: new Date(), // settlement field — should be rejected at create
          lineItems: [],
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — Google-signed customer WITHOUT shopId claim can create draft', async () => {
      // Customer UIDs do not receive shopId custom claims. A Google/Gmail
      // customer still has to bind project ownership to their own UID, but
      // should not be blocked just because the token has no operator claim.
      const ctx = testEnv.authenticatedContext('google-no-claim', {
        firebase: { sign_in_provider: 'google.com' },
        // Intentionally NO shopId claim — customer accounts do not get one.
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p-noclaim').set({
          projectId: 'p-noclaim',
          shopId: 'shop_1',
          customerUid: 'google-no-claim',
          customerId: 'google-no-claim',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — email-signed customer WITHOUT shopId claim can create draft', async () => {
      const ctx = testEnv.authenticatedContext('email-no-claim', {
        firebase: { sign_in_provider: 'password' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p-email-noclaim').set({
          projectId: 'p-email-noclaim',
          shopId: 'shop_1',
          customerUid: 'email-no-claim',
          customerId: 'email-no-claim',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating', async () => {
      // Regression test for the shopIsWritable() gate. Without it an
      // anonymous caller could create /projects under a shop whose
      // shopLifecycle != 'active', bypassing the ADR-013 write-freeze
      // that the rest of the rule set honours. This test sets shop_2 to
      // 'deactivating' and verifies the create is denied for an anon
      // user even though every other Phase 5B condition is satisfied.
      await setShopLifecycle('shop_2', 'deactivating');
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_2/projects/p-frozen').set({
          projectId: 'p-frozen',
          shopId: 'shop_2',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — customer commit requires captured contact phone', async () => {
      // Checkout no longer requires SMS OTP, but a committed project must
      // still carry a contact phone so the shopkeeper can coordinate delivery.
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/projects/p-anon-commit')
          .set({
            projectId: 'p-anon-commit',
            shopId: 'shop_1',
            customerUid: 'alice',
            customerId: 'alice',
            state: 'draft',
            totalAmount: 0,
            amountReceivedByShop: 0,
            lineItemsCount: 0,
            lineItems: [],
            unreadCountForCustomer: 0,
            unreadCountForShopkeeper: 0,
            createdAt: new Date(),
            updatedAt: new Date(),
          });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p-anon-commit').update({
          state: 'committed',
          committedAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — Google-signed customer WITHOUT shopId claim can commit with contact phone', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/projects/p-google-commit')
          .set({
            projectId: 'p-google-commit',
            shopId: 'shop_1',
            customerUid: 'google-customer',
            customerId: 'google-customer',
            state: 'draft',
            totalAmount: 0,
            amountReceivedByShop: 0,
            lineItemsCount: 0,
            lineItems: [],
            unreadCountForCustomer: 0,
            unreadCountForShopkeeper: 0,
            createdAt: new Date(),
            updatedAt: new Date(),
          });
      });
      const ctx = testEnv.authenticatedContext('google-customer', {
        firebase: { sign_in_provider: 'google.com' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p-google-commit').update({
          state: 'committed',
          totalAmount: 15000,
          customerPhone: '+919876543210',
          customerDisplayName: 'Gmail Customer',
          committedAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)', async () => {
      // Customer UIDs never receive a shopId custom claim — only operators
      // do (provisionNewShop / signupNewOperator). Returning customers with
      // phone auth must still be able to create new drafts.
      const ctx = testEnv.authenticatedContext('returning-customer', {
        firebase: { sign_in_provider: 'phone' },
        // Intentionally NO shopId claim — auth flow does not issue one
        // for customer UIDs. This is the production state for any
        // customer who signed in with phone after browsing anonymously.
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p-returning').set({
          projectId: 'p-returning',
          shopId: 'shop_1',
          customerUid: 'returning-customer',
          customerId: 'returning-customer',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
      // Mirrors the EXACT body that ProjectRepo.createDraft writes
      // (apps/customer_app + packages/lib_core project_repo.dart). If this
      // test fails, customer draft creation is broken in production.
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p4').set({
          projectId: 'p4',
          shopId: 'shop_1',
          customerId: 'alice',
          customerUid: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });
  });

  describe('Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle', () => {
    test('shop_1 operator cannot create chatThread under shop_0 (cross-tenant)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('chatThreads').add({
          shopId: 'shop_0',
          customerUid: 'op-shop_1-owner',
          participantUids: [],
          createdAt: new Date(),
        }),
      );
    });

    test('chatThread create requires customerUid to match caller uid', async () => {
      const db = ctxAsCustomer('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').collection('chatThreads').add({
          shopId: 'shop_1',
          customerUid: 'some-other-user',
          participantUids: [],
          createdAt: new Date(),
        }),
      );
    });

    test('chatThread create is frozen when shop is deactivating', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsCustomer('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').collection('chatThreads').add({
          shopId: 'shop_1',
          customerUid: 'cust-shop_1-uid',
          participantUids: [],
          createdAt: new Date(),
        }),
      );
    });

    test('chatThread update cannot mutate shopId (field allowlist)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ shopId: 'shop_1' }),
      );
    });

    test('chatThread update cannot mutate customerUid (field allowlist)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ customerUid: 'attacker-uid' }),
      );
    });

    test('chatThread update is frozen when shop is deactivating', async () => {
      // Phase 7a r3 (Codex r3 #2): allowlist field is now
      // unreadCountForShopkeeper (matches chat_thread.dart:25).
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ unreadCountForShopkeeper: 0 }),
      );
    });

    test('chatThread update of allowed field succeeds (no false positive)', async () => {
      // Phase 7a r3 (Codex r3 #2): operator can now reset
      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
      // field with no model attribute). Without this allowlist entry,
      // the unread counter that the Phase 7a CF increments could only
      // grow and never reset.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
      );
    });

    test('C3.2 AC#3 — customer can update lineItemsCount on own draft (denormalized count sync)', async () => {
      // Locks in the firestore.rules branch (b) allowlist addition.
      // Without lineItemsCount in the allowlist,
      // ProjectRepo.applyCustomerDraftLineItemPatch fails the rule
      // and draft edits are rejected entirely.
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('proj-seed')
          .update({
            lineItems: [],
            lineItemsCount: 0,
            totalAmount: 0,
            updatedAt: new Date(),
          }),
      );
    });

    test('Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)', async () => {
      // Pre-r4 the chatThread allowlist was shared by the
      // `customerUid == auth.uid || isShopOperator` predicate, so the
      // thread's customer could write the operator-owned shopkeeper
      // counter — and after the CF starts incrementing it on customer
      // messages, a malicious customer could clear or spoof their own
      // shopkeeper unread badge.
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
      );
    });

    test('Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)', async () => {
      // Symmetric guard: operators cannot write the customer-side
      // counter. Customer self-resets via ChatThreadParticipantPatch
      // (unreadCountForCustomer: 0) when they open the thread; operators
      // bumping or clearing it would defeat that contract.
      //
      // Note: setting unreadCountForCustomer to a value DIFFERENT from
      // the seed (which is 0) so the field actually appears in
      // affectedKeys(). Setting it to the same value would not be an
      // affected key and the rule would pass via the no-op path.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
      );
    });

    test('Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)', async () => {
      // Lock in the customer-owned-counter branch of the split allowlist.
      // Seed has unreadCountForCustomer: 0; setting to 5 ensures the field
      // is actually in affectedKeys (otherwise the rule would pass via a
      // no-op path that bypasses the allowlist comparison).
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
      );
    });
  });

  describe('Phase 1 — messages: cross-tenant create + thread membership', () => {
    test('shop_1 operator cannot create message in shop_0 thread (cross-tenant)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('chatThreads')
          .doc('thread-p1')
          .collection('messages')
          .add({
            authorUid: 'op-shop_1-owner',
            text: 'Intruder message',
            createdAt: new Date(),
          }),
      );
    });

    test('non-member (wrong uid, same shop) cannot send message in a thread they do not own', async () => {
      // stranger-uid has shopId:'shop_1' claim but is NOT thread-p1's customerUid
      // and is not an operator (phone sign-in). Must be denied.
      const db = testEnv
        .authenticatedContext('stranger-uid', {
          shopId: 'shop_1',
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .collection('messages')
          .add({
            authorUid: 'stranger-uid',
            text: 'Sneaking in',
            createdAt: new Date(),
          }),
      );
    });

    test('thread owner can send message (no false positive)', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      // The B6 message rule requires messageId == path messageId, so we use
      // .doc(id).set(body) to pin the doc-id ↔ field-id contract. This
      // matches what CommsChannelFirestore actually does in production.
      const messageId = 'm-thread-owner-happy';
      await assertSucceeds(
        db
          .doc(
            `shops/shop_1/chatThreads/thread-p1/messages/${messageId}`,
          )
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-p1',
            projectId: 'thread-p1',
            type: 'text',
            authorUid: uid,
            authorRole: 'customer',
            sentAt: new Date(),
            readByUids: [],
            textBody: 'Hello from the owner',
          }),
      );
    });
  });

  describe('Phase 1 — customers: ownership field immutability', () => {
    test('customer cannot mutate own shopId field', async () => {
      const uid = 'cust-shop_0-uid';
      const db = ctxAsCustomer('shop_0', uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('customers')
          .doc(uid)
          .update({ shopId: 'shop_1' }),
      );
    });

    test('customer cannot mutate own customerId field', async () => {
      const uid = 'cust-shop_0-uid';
      const db = ctxAsCustomer('shop_0', uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('customers')
          .doc(uid)
          .update({ customerId: 'attacker-uid' }),
      );
    });

    test('customer can update own allowed profile fields (no false positive)', async () => {
      // isPhoneVerified is NOT a safe self-update field — only safe fields in
      // the customer branch allowlist (displayName, updatedAt) should pass.
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('customers')
          .doc(uid)
          .update({ displayName: 'Ramesh Kumar', updatedAt: new Date() }),
      );
    });
  });

  describe('Phase 1 — decision_circles: cross-tenant create + field allowlist', () => {
    test('shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)', async () => {
      // phone-verified shop_1 customer has shopId:'shop_1' claim — must not
      // be able to pollute shop_0's decision_circles namespace.
      const db = ctxAsCustomer('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('decision_circles').add({
          shopId: 'shop_0',
          creatorUid: 'cust-shop_1-uid',
          personas: [],
          createdAt: new Date(),
        }),
      );
    });

    test('same-shop customer can create DC (no false positive)', async () => {
      // Phase 5C r1 (Codex r5 #1) — updated to match the new path+body
      // binding rule: dcId must equal an existing project owned by caller,
      // and body must use the production schema (projectId / shopId /
      // primaryCustomerUid / participants / createdAt — exactly 5 fields,
      // matching draft_controller.dart:312-323). The previous form used
      // legacy `creatorUid` / `personas` field names that did not match
      // the production flow.
      const uid = 'cust-shop_1-uid';
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/projects/dc-greenpath')
          .set({
            projectId: 'dc-greenpath',
            shopId: 'shop_1',
            customerUid: uid,
            customerId: uid,
            state: 'draft',
            totalAmount: 0,
            amountReceivedByShop: 0,
            lineItems: [],
          });
      });
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/decision_circles/dc-greenpath').set({
          projectId: 'dc-greenpath',
          shopId: 'shop_1',
          primaryCustomerUid: uid,
          participants: [],
          createdAt: new Date(),
        }),
      );
    });

    // -------------------------------------------------------------------------
    // Phase 5C — DC create path + body binding (Codex r5 #1 bundle)
    //
    // Bundled into Phase 5B's PR #4 because Phase 5B's null-claim widening
    // for phone-verified customers exposed this surface (Codex r5 finding).
    // Closes orphan/cross-customer DC creation. Anonymous project + matching
    // DC remains allowed by PRD P2.1; full anonymous-write-surface closure
    // is Phase 9+ App Check + CF migration.
    // -------------------------------------------------------------------------

    test('Phase 5C — anon DC create denied when no project owns the dcId', async () => {
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      // No /projects/proj-1 exists. DC create with dcId == 'proj-1' must be denied.
      await assertFails(
        db.doc('shops/shop_1/decision_circles/proj-1').set({
          projectId: 'proj-1',
          shopId: 'shop_1',
          primaryCustomerUid: 'alice',
          participants: [],
          createdAt: new Date(),
        }),
      );
    });

    test('Phase 5C — anon DC create denied when project is owned by a different uid', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/proj-2').set({
          projectId: 'proj-2',
          shopId: 'shop_1',
          customerUid: 'bob',
          customerId: 'bob',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      // Project owned by bob; alice tries to create DC for it. Denied.
      await assertFails(
        db.doc('shops/shop_1/decision_circles/proj-2').set({
          projectId: 'proj-2',
          shopId: 'shop_1',
          primaryCustomerUid: 'alice',
          participants: [],
          createdAt: new Date(),
        }),
      );
    });

    test('Phase 5C — anon DC create succeeds when caller owns the matching project (no false positive)', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/proj-3').set({
          projectId: 'proj-3',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/decision_circles/proj-3').set({
          projectId: 'proj-3',
          shopId: 'shop_1',
          primaryCustomerUid: 'alice',
          participants: [],
          createdAt: new Date(),
        }),
      );
    });

    test('Phase 5C r3 — DC body projectId mismatch denied (path bound, body lies)', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/proj-r3a').set({
          projectId: 'proj-r3a',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
          projectId: 'someone-elses-project', // body lies about projectId
          shopId: 'shop_1',
          primaryCustomerUid: 'alice',
          participants: [],
          createdAt: new Date(),
        }),
      );
    });

    test('Phase 5C r3 — DC body primaryCustomerUid != caller denied', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/proj-r3b').set({
          projectId: 'proj-r3b',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
          projectId: 'proj-r3b',
          shopId: 'shop_1',
          primaryCustomerUid: 'mallory', // body claims a different primary
          participants: [],
          createdAt: new Date(),
        }),
      );
    });

    test('Phase 5C r3 — DC create with extra unexpected field denied', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/proj-r3c').set({
          projectId: 'proj-r3c',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
          projectId: 'proj-r3c',
          shopId: 'shop_1',
          primaryCustomerUid: 'alice',
          participants: [],
          createdAt: new Date(),
          // Extra fields not in the create allowlist (these are update-only
          // fields per the rule above) — keys().hasOnly() must reject.
          personas: ['somePersona'],
          inviteState: 'open',
        }),
      );
    });

    test('DC update cannot mutate creatorUid (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('decision_circles')
          .doc('dc-p1')
          .update({ creatorUid: 'attacker', shopId: 'shop_0' }),
      );
    });

    test('DC update cannot mutate shopId (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('decision_circles')
          .doc('dc-p1')
          .update({ shopId: 'shop_1', personas: [] }),
      );
    });

    test('DC update of personas succeeds (no false positive)', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decision_circles')
          .doc('dc-p1')
          .update({ personas: [{ role: 'mummy-ji', uid }], updatedAt: new Date() }),
      );
    });

    // -------------------------------------------------------------------------
    // Phase 5C r2 (Codex r6 #1) — DC read/update by no-claim primary customer
    //
    // Phase 5B's null-claim widening lets phone-verified customers (who never
    // get a shopId claim — only operators do) reach DC create. Without these
    // companion tests + rules, the same customer could create a DC but
    // immediately hit permission-denied trying to read or update it. The
    // following three tests lock in the customer-owned read/update path.
    // -------------------------------------------------------------------------

    test('Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can read own DC', async () => {
      // Seed a project + DC owned by 'returning-customer' (no shopId claim).
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/dc-r2-read').set({
          projectId: 'dc-r2-read',
          shopId: 'shop_1',
          customerUid: 'returning-customer',
          customerId: 'returning-customer',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
        await admCtx
          .firestore()
          .doc('shops/shop_1/decision_circles/dc-r2-read')
          .set({
            projectId: 'dc-r2-read',
            shopId: 'shop_1',
            primaryCustomerUid: 'returning-customer',
            participants: [],
            createdAt: new Date(),
          });
      });
      const ctx = testEnv.authenticatedContext('returning-customer', {
        firebase: { sign_in_provider: 'phone' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/decision_circles/dc-r2-read').get(),
      );
    });

    test('Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can update own DC personas', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/dc-r2-upd').set({
          projectId: 'dc-r2-upd',
          shopId: 'shop_1',
          customerUid: 'returning-customer',
          customerId: 'returning-customer',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
        await admCtx
          .firestore()
          .doc('shops/shop_1/decision_circles/dc-r2-upd')
          .set({
            projectId: 'dc-r2-upd',
            shopId: 'shop_1',
            primaryCustomerUid: 'returning-customer',
            participants: [],
            createdAt: new Date(),
          });
      });
      const ctx = testEnv.authenticatedContext('returning-customer', {
        firebase: { sign_in_provider: 'phone' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/decision_circles/dc-r2-upd').update({
          personas: [{ role: 'mummy-ji', uid: 'returning-customer' }],
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5C r2 (Codex r6 #1) — no-claim customer cannot read DC owned by different primaryCustomerUid', async () => {
      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
        await admCtx.firestore().doc('shops/shop_1/projects/dc-r2-other').set({
          projectId: 'dc-r2-other',
          shopId: 'shop_1',
          customerUid: 'bob',
          customerId: 'bob',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
        });
        await admCtx
          .firestore()
          .doc('shops/shop_1/decision_circles/dc-r2-other')
          .set({
            projectId: 'dc-r2-other',
            shopId: 'shop_1',
            primaryCustomerUid: 'bob', // owned by bob
            participants: [],
            createdAt: new Date(),
          });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'phone' },
      });
      const db = ctx.firestore();
      // alice (no claim) tries to read bob's DC — must fail (neither
      // isShopMember nor primaryCustomerUid match holds).
      await assertFails(
        db.doc('shops/shop_1/decision_circles/dc-r2-other').get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Phase 1 correction A — messages: update must verify thread membership
  // The original message update rule only checked isSignedIn + shopIsWritable
  // + readByUids allowlist. Any signed-in user who knew a message path could
  // update readByUids cross-tenant.
  // -------------------------------------------------------------------------

  describe('Phase 1 correction A — messages: update requires thread membership', () => {
    const MESSAGE_ID = 'msg-seed-1';

    beforeEach(async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        for (const shopId of ['shop_0', 'shop_1']) {
          await ctx
            .firestore()
            .collection('shops')
            .doc(shopId)
            .collection('chatThreads')
            .doc('thread-p1')
            .collection('messages')
            .doc(MESSAGE_ID)
            .set({
              shopId,
              messageId: MESSAGE_ID,
              threadId: 'thread-p1',
              authorUid: `cust-${shopId}-uid`,
              text: 'नमस्ते',
              readByUids: [],
              createdAt: new Date(),
            });
        }
      });
    });

    test('shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('chatThreads')
          .doc('thread-p1')
          .collection('messages')
          .doc(MESSAGE_ID)
          .update({ readByUids: ['op-shop_1-owner'] }),
      );
    });

    test('same-shop stranger (not thread owner, not operator) cannot update readByUids', async () => {
      // stranger-uid has shopId:'shop_1' claim but is not thread-p1's customerUid
      // and is not a shop operator (phone sign-in).
      const db = testEnv
        .authenticatedContext('stranger-uid', {
          shopId: 'shop_1',
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .collection('messages')
          .doc(MESSAGE_ID)
          .update({ readByUids: ['stranger-uid'] }),
      );
    });

    test('thread owner (customerUid) can update readByUids (no false positive)', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .collection('messages')
          .doc(MESSAGE_ID)
          .update({ readByUids: [uid] }),
      );
    });

    test('same-shop operator can update readByUids (no false positive)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('chatThreads')
          .doc('thread-p1')
          .collection('messages')
          .doc(MESSAGE_ID)
          .update({ readByUids: ['op-shop_1-owner'] }),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Phase 1 correction B — customers: field allowlist
  // The original customer update rule protected shopId/customerId but allowed
  // arbitrary field mutation — including isPhoneVerified and previousProjectIds
  // which must only be managed by Cloud Functions (Admin SDK).
  // -------------------------------------------------------------------------

  describe('Phase 1 correction B — customers: field allowlist enforcement', () => {
    test('customer cannot self-set isPhoneVerified (CF-only field)', async () => {
      const uid = 'cust-shop_0-uid';
      const db = ctxAsCustomer('shop_0', uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('customers')
          .doc(uid)
          .update({ isPhoneVerified: true }),
      );
    });

    test('customer cannot self-mutate previousProjectIds (CF-only field)', async () => {
      const uid = 'cust-shop_0-uid';
      const db = ctxAsCustomer('shop_0', uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('customers')
          .doc(uid)
          .update({ previousProjectIds: ['proj-injected'] }),
      );
    });

    test('customer can update displayName and updatedAt (no false positive)', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('customers')
          .doc(uid)
          .update({ displayName: 'Sunita Devi', updatedAt: new Date() }),
      );
    });

    test('operator can update customer displayName (no false positive)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('customers')
          .doc('cust-shop_1-uid')
          .update({ displayName: 'Sunita ji', updatedAt: new Date() }),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Phase 2 — customer same-state lineItems gate: draft-only
  // lineItems and totalAmount must only be customer-writable in draft state.
  // Committed/paid/delivering projects must not accept customer line-item edits
  // even when the customer matches and state does not change.
  // -------------------------------------------------------------------------

  describe('Phase 2 — customer lineItems/totalAmount: draft-only gate', () => {
    async function seedCustomerProject(
      shopId: string,
      projectId: string,
      state: string,
    ): Promise<void> {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(projectId)
          .set({
            shopId,
            projectId,
            customerId: `cust-${shopId}-uid`,
            customerUid: `cust-${shopId}-uid`,
            state,
            totalAmount: 15000,
            amountReceivedByShop: state === 'draft' ? 0 : 15000,
            lineItems: [{ lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 15000 }],
            createdAt: new Date(),
          });
      });
    }

    test('customer can update lineItems and totalAmount on own draft project', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p-li-draft', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p-li-draft')
          .update({
            lineItems: [{ lineItemId: 'li-2', skuId: 'sku-2', quantity: 2, unitPriceInr: 8000 }],
            totalAmount: 16000,
            updatedAt: new Date(),
          }),
      );
    });

    test('customer cannot update lineItems/totalAmount on own committed project', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p-li-committed', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p-li-committed')
          .update({
            lineItems: [],
            totalAmount: 0,
            updatedAt: new Date(),
          }),
      );
    });

    test('customer cannot update lineItems/totalAmount on own paid project', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p-li-paid', 'paid');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p-li-paid')
          .update({
            lineItems: [],
            totalAmount: 0,
            updatedAt: new Date(),
          }),
      );
    });

    test('customer cannot update lineItems/totalAmount on own delivering project', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p-li-delivering', 'delivering');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p-li-delivering')
          .update({
            lineItems: [],
            totalAmount: 0,
            updatedAt: new Date(),
          }),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Phase 2 — operator allowlist: identity immutability + system-field fence
  // + committed→draft revert transition
  // -------------------------------------------------------------------------

  describe('Phase 2 — operator branch: identity + allowlist + revert', () => {
    test('operator cannot mutate projectId (identity field)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ projectId: 'injected-id', state: 'draft' }),
      );
    });

    test('operator cannot mutate customerId (identity field)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ customerId: 'attacker-uid', state: 'draft' }),
      );
    });

    test('Phase 7c — operator client-side lastMessagePreview write is now DENIED (CF-only field)', async () => {
      // Pre-Phase-7c, lastMessagePreview was in the operator allowlist as
      // a "Phase 3 migration target" — shopkeeper_chat_screen.dart wrote
      // it directly after voice-note send. Phase 7a deployed the
      // updateMessagePreview Cloud Function to take over; Phase 7b
      // removed the client write; Phase 7c locks the field down so only
      // the Admin SDK (CF) path can update it.
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ lastMessagePreview: '🎤 आवाज़ नोट', updatedAt: new Date() }),
      );
    });

    test('Phase 7c — operator client-side lastMessageAt write is now DENIED (CF-only field)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ lastMessageAt: new Date(), updatedAt: new Date() }),
      );
    });

    test('operator can update state + paidAt + updatedAt (no false positive)', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p2-committed')
          .set({
            shopId: 'shop_1',
            projectId: 'p2-committed',
            customerId: 'cust-shop_1-uid',
            customerUid: 'cust-shop_1-uid',
            state: 'committed',
            totalAmount: 15000,
            amountReceivedByShop: 15000,
            lineItems: [],
            createdAt: new Date(),
          });
      });
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p2-committed')
          .update({ state: 'paid', paidAt: new Date(), updatedAt: new Date() }),
      );
    });

    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p2-revert')
          .set({
            shopId: 'shop_1',
            projectId: 'p2-revert',
            customerId: 'cust-shop_1-uid',
            customerUid: 'cust-shop_1-uid',
            state: 'committed',
            totalAmount: 15000,
            amountReceivedByShop: 15000,
            committedAt: new Date(),
            lineItems: [],
            createdAt: new Date(),
          });
      });
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p2-revert')
          .update({
            state: 'draft',
            committedAt: null,
            paidAt: null,
            deliveredAt: null,
            closedAt: null,
            amountReceivedByShop: 0,
            // Phase 6 r2 (Codex r2 #1): null payment metadata too.
            paymentMethod: null,
            customerVpa: null,
            revertedByUid: 'op-shop_1-owner',
            revertReason: 'Customer changed mind',
            updatedAt: new Date(),
          }),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Phase 3 — payment correctness: customer cannot write state=paid/delivering/
  // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
  // require Triple Zero in same write; D.2 four-branch transition isolation;
  // explicit source-state check on price-acceptance; COD same-state branch.
  // -------------------------------------------------------------------------

  describe('Phase 3 — payment-state hardening', () => {
    async function seedCustomerProject(
      shopId: string,
      projectId: string,
      state: string,
      overrides: Record<string, unknown> = {},
    ): Promise<void> {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(projectId)
          .set({
            shopId,
            projectId,
            customerId: `cust-${shopId}-uid`,
            customerUid: `cust-${shopId}-uid`,
            state,
            totalAmount: 15000,
            amountReceivedByShop: 0,
            lineItems: [],
            createdAt: new Date(),
            ...overrides,
          });
      });
    }

    test('customer cannot write state=paid via REST', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-paid', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-paid')
          .update({ state: 'paid', updatedAt: new Date() }),
      );
    });

    test('customer cannot write state=delivering via REST', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-deliver', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-deliver')
          .update({ state: 'delivering', updatedAt: new Date() }),
      );
    });

    test('customer cannot write state=closed via REST', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-close', 'committed', {
        amountReceivedByShop: 15000,
      });
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-close')
          .update({ state: 'closed', updatedAt: new Date() }),
      );
    });

    test('customer cannot move awaiting_verification → paid via REST', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-av-paid', 'awaiting_verification');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-paid')
          .update({
            state: 'paid',
            amountReceivedByShop: 15000,
            updatedAt: new Date(),
          }),
      );
    });

    test('customer cannot mutate amountReceivedByShop via REST', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-arc', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-arc')
          .update({ amountReceivedByShop: 15000, updatedAt: new Date() }),
      );
    });

    test('customer cannot mutate paidAt via REST', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-pa', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-pa')
          .update({ paidAt: new Date(), updatedAt: new Date() }),
      );
    });

    test('customer CAN move committed → awaiting_verification (UPI claim)',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-upi', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-upi')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'upi',
            customerVpa: 'sunita@okicici',
            updatedAt: new Date(),
          }),
      );
    });

    test('customer COD: paymentMethod-only update succeeds while in committed',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-cod', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-cod')
          .update({ paymentMethod: 'cod', updatedAt: new Date() }),
      );
    });

    test('customer COD: paymentMethod="upi" same-state write is REJECTED',
        async () => {
      // The same-state COD branch only allows paymentMethod == 'cod'. A
      // customer cannot self-tag UPI without going through the
      // committed → awaiting_verification transition.
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-cod-upi', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-cod-upi')
          .update({ paymentMethod: 'upi', updatedAt: new Date() }),
      );
    });

    test('customer COD same-state write REJECTED on paid project', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-cod-paid', 'paid', {
        amountReceivedByShop: 15000,
        paymentMethod: 'cash',
      });
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-cod-paid')
          .update({ paymentMethod: 'cod', updatedAt: new Date() }),
      );
    });

    // ----- Price acceptance: explicit source-state branch -----

    test('customer price acceptance: draft → negotiating succeeds', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-price-draft', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-price-draft')
          .update({
            state: 'negotiating',
            lineItems: [
              { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 14000, finalPrice: 14000 },
            ],
            totalAmount: 14000,
            updatedAt: new Date(),
          }),
      );
    });

    test('customer price acceptance: negotiating → negotiating (re-propose) succeeds',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-price-neg', 'negotiating');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-price-neg')
          .update({
            state: 'negotiating',
            lineItems: [
              { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 14000, finalPrice: 13500 },
            ],
            totalAmount: 13500,
            updatedAt: new Date(),
          }),
      );
    });

    test('customer price acceptance: committed → negotiating REJECTED', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-price-committed', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-price-committed')
          .update({
            state: 'negotiating',
            lineItems: [
              { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 1000 },
            ],
            totalAmount: 1000,
            updatedAt: new Date(),
          }),
      );
    });

    // ----- customerVpa scoping: write only with the awaiting_verification move -----

    test('customer cannot mutate customerVpa same-state on paid project',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-vpa-paid', 'paid', {
        amountReceivedByShop: 15000,
        paymentMethod: 'cash',
      });
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-vpa-paid')
          .update({ customerVpa: 'attacker@okhdfc', updatedAt: new Date() }),
      );
    });

    test('customer cannot mutate customerVpa same-state on committed project',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-vpa-committed', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-vpa-committed')
          .update({ customerVpa: 'sunita@okicici', updatedAt: new Date() }),
      );
    });

    // ----- Branch-isolation: each target's allowlist is narrow -----

    test('committed → awaiting_verification cannot mutate lineItems', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-av-li', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-li')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'upi',
            customerVpa: 'sunita@okicici',
            // smuggled — must trip the hasOnly check
            lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, unitPriceInr: 1 }],
            updatedAt: new Date(),
          }),
      );
    });

    test('committed → awaiting_verification cannot mutate totalAmount', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-av-total', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-total')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'upi',
            totalAmount: 100, // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-av-min', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-min')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'upi',
            customerVpa: 'sunita@okicici',
            updatedAt: new Date(),
          }),
      );
    });

    test('committed → awaiting_verification REJECTED if paymentMethod is cod',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-av-cod', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-cod')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'cod',
            updatedAt: new Date(),
          }),
      );
    });

    test('draft → committed cannot mutate paymentMethod', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-pm', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-pm')
          .update({
            state: 'committed',
            totalAmount: 15000,
            customerPhone: '+919876543210',
            paymentMethod: 'upi', // smuggled — not in commit branch allowlist
            updatedAt: new Date(),
          }),
      );
    });

    test('draft → committed cannot mutate customerVpa', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-vpa', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-vpa')
          .update({
            state: 'committed',
            totalAmount: 15000,
            customerVpa: 'sunita@okicici', // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('draft → committed cannot mutate lineItems (server-authoritative on commit)',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-li', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-li')
          .update({
            state: 'committed',
            lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, unitPriceInr: 1 }],
            totalAmount: 1,
            customerPhone: '+919876543210',
            updatedAt: new Date(),
          }),
      );
    });

    test('draft → committed SUCCEEDS with the commit-branch allowlist exactly',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-ok', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-ok')
          .update({
            state: 'committed',
            totalAmount: 15000,
            customerPhone: '+919876543210',
            customerDisplayName: 'Sunita',
            committedAt: new Date(),
            updatedAt: new Date(),
          }),
      );
    });

    test('committed → cancelled cannot mutate lineItems', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      // Seed a non-empty lineItems so the smuggled update is a real diff.
      await seedCustomerProject(shopId, 'p3-x-li', 'committed', {
        lineItems: [{ lineItemId: 'l0', skuId: 's0', quantity: 1, unitPriceInr: 1000 }],
      });
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-li')
          .update({
            state: 'cancelled',
            lineItems: [], // smuggled — not in cancel branch allowlist
            updatedAt: new Date(),
          }),
      );
    });

    test('committed → cancelled cannot mutate totalAmount', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-x-total', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-total')
          .update({
            state: 'cancelled',
            totalAmount: 0, // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('committed → cancelled cannot mutate paymentMethod', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-x-pm', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-pm')
          .update({
            state: 'cancelled',
            paymentMethod: 'upi', // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('draft → cancelled SUCCEEDS with state-only write', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-x-ok', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-ok')
          .update({
            state: 'cancelled',
            updatedAt: new Date(),
          }),
      );
    });

    // ----- Operator paid path Triple Zero gating -----

    test('operator mark-paid REJECTED if amountReceivedByShop != totalAmount',
        async () => {
      const shopId = 'shop_1';
      await seedCustomerProject(shopId, 'p3-op-paid-bad', 'committed');
      const db = ctxAsShopOperator(shopId).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-op-paid-bad')
          .update({
            state: 'paid',
            amountReceivedByShop: 14000, // != totalAmount 15000
            paidAt: new Date(),
            paymentMethod: 'cash',
            updatedAt: new Date(),
          }),
      );
    });

    test('operator mark-paid SUCCEEDS with matched Triple Zero', async () => {
      const shopId = 'shop_1';
      await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');
      const db = ctxAsShopOperator(shopId).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-op-paid-ok')
          .update({
            state: 'paid',
            amountReceivedByShop: 15000,
            paidAt: new Date(),
            paymentMethod: 'cash',
            updatedAt: new Date(),
          }),
      );
    });

    test('operator mark-paid from awaiting_verification succeeds', async () => {
      const shopId = 'shop_1';
      await seedCustomerProject(shopId, 'p3-av-confirm', 'awaiting_verification');
      const db = ctxAsShopOperator(shopId).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-confirm')
          .update({
            state: 'paid',
            amountReceivedByShop: 15000,
            paidAt: new Date(),
            paymentMethod: 'upi',
            updatedAt: new Date(),
          }),
      );
    });
  });

  // ===========================================================================
  // Phase 6 — operator revert path (rule + best-effort audit subcollection)
  //
  // Tightens the /projects update operator branch's revert sub-branch to
  // require revertedByUid==caller, revertReason present, and all downstream
  // timestamps + amountReceivedByShop nulled/zeroed. Adds a new append-only
  // /shops/{shopId}/system/project_reverts/history/{auditId} subcollection.
  // ===========================================================================

  describe('Phase 6 — operator revert path', () => {
    async function seedProject(
      shopId: string,
      projectId: string,
      state: string,
    ): Promise<void> {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx.firestore().doc(`shops/${shopId}/projects/${projectId}`).set({
          projectId,
          shopId,
          customerUid: `cust-${shopId}-uid`,
          customerId: `cust-${shopId}-uid`,
          state,
          totalAmount: 100,
          amountReceivedByShop: state === 'paid' ? 100 : 0,
          committedAt: new Date(),
          paidAt: state === 'paid' ? new Date() : null,
          paymentMethod: state === 'paid' ? 'upi' : null,
          lineItems: [],
          createdAt: new Date(),
        });
      });
    }

    test('Phase 6 — operator revert without revertedByUid is denied', async () => {
      await seedProject('shop_1', 'r1', 'paid');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/r1').update({
          state: 'draft',
          amountReceivedByShop: 0,
          paidAt: null,
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          // revertedByUid intentionally absent
          revertReason: 'wrong customer',
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 — operator revert that does not null paidAt is denied', async () => {
      await seedProject('shop_1', 'r2', 'paid');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/r2').update({
          state: 'draft',
          amountReceivedByShop: 0,
          // paidAt left non-null — must be denied
          paidAt: new Date(),
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          revertedByUid: 'op-shop_1-owner',
          revertReason: 'wrong customer',
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 — operator can revert from paid (any reachable post-draft state, no false positive)', async () => {
      // Pre-Phase-6, paid → draft was blocked by isValidProjectStateTransition
      // (only paid → delivering/closed allowed). Phase 6 lifts that for the
      // revert path.
      await seedProject('shop_1', 'r2-paid', 'paid');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/r2-paid').update({
          state: 'draft',
          amountReceivedByShop: 0,
          paidAt: null,
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          // Phase 6 r2 (Codex r2 #1): null payment metadata too.
          paymentMethod: null,
          customerVpa: null,
          revertedByUid: 'op-shop_1-owner',
          revertReason: 'Customer disputed payment',
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 — operator revert audit row create succeeds when caller is operator', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .doc('shops/shop_1/system/project_reverts/history/audit-1')
          .set({
            auditId: 'audit-1',
            projectId: 'r4',
            shopId: 'shop_1',
            revertedByUid: 'op-shop_1-owner',
            reason: 'Customer disputed payment',
            previousState: 'paid',
            previousAmountReceivedByShop: 100,
            revertedAt: new Date(),
          }),
      );
    });

    test('Phase 6 — operator revert audit row update is denied (append-only)', async () => {
      // Seed an audit row (with rules disabled), then attempt to mutate it.
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/system/project_reverts/history/audit-2')
          .set({
            auditId: 'audit-2',
            projectId: 'r5',
            shopId: 'shop_1',
            revertedByUid: 'op-shop_1-owner',
            reason: 'original reason',
            previousState: 'paid',
            previousAmountReceivedByShop: 100,
            revertedAt: new Date(),
          });
      });
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .doc('shops/shop_1/system/project_reverts/history/audit-2')
          .update({ reason: 'tampered reason' }),
      );
    });

    test('Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied', async () => {
      // The original 'revertReason' in body check accepted null values.
      // r3 tightened to `is string && size() > 0`.
      await seedProject('shop_1', 'r-null-reason', 'paid');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/r-null-reason').update({
          state: 'draft',
          amountReceivedByShop: 0,
          paidAt: null,
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          paymentMethod: null,
          customerVpa: null,
          revertedByUid: 'op-shop_1-owner',
          revertReason: null, // null value — must be denied
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 r3 (Codex r3 #2) — operator revert with empty-string revertReason is denied', async () => {
      await seedProject('shop_1', 'r-empty-reason', 'paid');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/r-empty-reason').update({
          state: 'draft',
          amountReceivedByShop: 0,
          paidAt: null,
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          paymentMethod: null,
          customerVpa: null,
          revertedByUid: 'op-shop_1-owner',
          revertReason: '', // empty string — must be denied
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied', async () => {
      // The revert sub-branch now requires paymentMethod / customerVpa to
      // be nulled too. Without it, a draft inherits stale payment metadata
      // and the next mark-paid flow misuses the `?? "cash"` fallback.
      await seedProject('shop_1', 'r-paymeta', 'paid');
      // Add stale payment metadata to the seed.
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/projects/r-paymeta')
          .update({ paymentMethod: 'upi', customerVpa: 'alice@upi' });
      });
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/r-paymeta').update({
          state: 'draft',
          amountReceivedByShop: 0,
          paidAt: null,
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          // paymentMethod intentionally NOT nulled — must reject.
          revertedByUid: 'op-shop_1-owner',
          revertReason: 'should fail',
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)', async () => {
      // cancelled is excluded from the explicit revertable source-state set
      // because it is a terminal state with no outgoing transition. Without
      // the explicit enumeration, the previous predicate (state != "draft")
      // would have allowed cancelled → draft, silently resurrecting the
      // project.
      await seedProject('shop_1', 'r-cancelled', 'cancelled');
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/r-cancelled').update({
          state: 'draft',
          amountReceivedByShop: 0,
          paidAt: null,
          committedAt: null,
          deliveredAt: null,
          closedAt: null,
          revertedByUid: 'op-shop_1-owner',
          revertReason: 'should not work',
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied', async () => {
      // hasOnly restricts the SET of keys but does not require their
      // presence. After r1 the create rule combines hasAll + hasOnly, so
      // omitting any required field rejects the write.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .doc('shops/shop_1/system/project_reverts/history/audit-incomplete')
          .set({
            auditId: 'audit-incomplete',
            projectId: 'rX',
            shopId: 'shop_1',
            revertedByUid: 'op-shop_1-owner',
            // reason intentionally absent
            previousState: 'paid',
            previousAmountReceivedByShop: 100,
            revertedAt: new Date(),
          }),
      );
    });

    test('Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied', async () => {
      // After r1 the create rule requires request.resource.data.auditId ==
      // {auditId} from the path. Otherwise an operator could write a
      // body-claims-A document at path-B and confuse later audit readers.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .doc('shops/shop_1/system/project_reverts/history/audit-path-X')
          .set({
            auditId: 'audit-body-Y', // body lies about its audit identity
            projectId: 'rY',
            shopId: 'shop_1',
            revertedByUid: 'op-shop_1-owner',
            reason: 'mismatched',
            previousState: 'paid',
            previousAmountReceivedByShop: 100,
            revertedAt: new Date(),
          }),
      );
    });

    test('Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row', async () => {
      // Locks in the isYugmaAdmin() helper fix. Pre-r4, dot-access on the
      // missing yugmaAdmin claim threw and short-circuited the
      // `isYugmaAdmin() || isShopOperator(shopId)` predicate, denying the
      // very operators who are supposed to be able to read their own
      // shop's revert history.
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/system/project_reverts/history/audit-op-read')
          .set({
            auditId: 'audit-op-read',
            projectId: 'r-op-read',
            shopId: 'shop_1',
            revertedByUid: 'op-shop_1-owner',
            reason: 'op read test',
            previousState: 'paid',
            previousAmountReceivedByShop: 100,
            revertedAt: new Date(),
          });
      });
      // Regular bhaiya operator — has shopId='shop_1' + role='bhaiya' but
      // NO yugmaAdmin claim (auth provisioning does not issue it).
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .doc('shops/shop_1/system/project_reverts/history/audit-op-read')
          .get(),
      );
    });

    test('Phase 6 — audit row read by anonymous user is denied', async () => {
      // Seed an audit row, then try to read as anonymous (no shopId claim,
      // not yugmaAdmin).
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc('shops/shop_1/system/project_reverts/history/audit-3')
          .set({
            auditId: 'audit-3',
            projectId: 'r6',
            shopId: 'shop_1',
            revertedByUid: 'op-shop_1-owner',
            reason: 'r',
            previousState: 'paid',
            previousAmountReceivedByShop: 100,
            revertedAt: new Date(),
          });
      });
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/system/project_reverts/history/audit-3').get(),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // A5 — DPDP consent log isolation + immutability
  //
  // Validates the consentLog sub-collection rule added in firestore.rules
  // alongside the customer_app DPDP consent gate. Covers cross-tenant read
  // isolation (the brief's 4 acceptance cases) plus the schema/integrity
  // tightenings layered on top of Codex's review:
  //   - operator self-consent forbidden (callerShopId() == null gate)
  //   - rows are immutable (update + delete forbidden)
  //   - schema is exactly {version, noticeHash, locale, consentedAt}
  //   - consentedAt cannot be backdated (must equal request.time)
  //   - shopIsWritable freeze blocks new consent in deactivated shops
  //   - parent customer doc must exist
  // ---------------------------------------------------------------------------

  describe('A5 — DPDP consent log isolation + immutability', () => {
    const validBody = () => ({
      version: 'v0.1',
      noticeHash: 'a'.repeat(64),
      locale: 'hi',
      consentedAt: serverTimestamp(),
    });

    function ctxAsAnonCustomer(uid: string) {
      return testEnv.authenticatedContext(uid, {
        firebase: { sign_in_provider: 'anonymous' },
      });
    }

    // Phone-verified customer authenticated WITHOUT a shopId custom claim —
    // matches the actual customer auth contract on this codebase. The shared
    // ctxAsCustomer() helper above issues a shopId claim, which is correct
    // for the older tests it serves but violates the contract for the
    // consent-log rule's `callerShopId() == null` gate. Defined inline here
    // rather than fixing the shared helper to avoid disturbing the 200+
    // existing tests that depend on its current behaviour.
    function ctxAsPhoneCustomer(uid: string) {
      return testEnv.authenticatedContext(uid, {
        firebase: { sign_in_provider: 'phone' },
      });
    }

    test('anonymous customer of shop_1 can create OWN consent record', async () => {
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertSucceeds(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add(validBody()),
      );
    });

    test('phone-verified customer of shop_1 can create OWN consent record', async () => {
      const db = ctxAsPhoneCustomer('cust-shop_1-uid').firestore();
      await assertSucceeds(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add(validBody()),
      );
    });

    test('shop_1 customer CANNOT create consent under shop_2 customer doc', async () => {
      // The seeded cust-shop_1-uid is signed in but tries to write into the
      // shop_2 customer's consentLog path.
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
          )
          .add(validBody()),
      );
    });

    test('shop_1 customer CANNOT read shop_2 customer consentLog', async () => {
      // Seed a consent row on shop_2 then try to read as shop_1 customer.
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection(
            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'b'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
      });
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
          )
          .get(),
      );
    });

    test('shop_1 operator CAN read shop_1 customer consentLog (audit)', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'c'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
      });
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .get(),
      );
    });

    test('shop_1 operator CANNOT read shop_2 customer consentLog (cross-tenant audit barrier)', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection(
            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'd'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
      });
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
          )
          .get(),
      );
    });

    test('customer can read OWN consentLog (DPDP §11 right to know)', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'e'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
      });
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertSucceeds(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .get(),
      );
    });

    test('shop_1 operator CANNOT self-consent on behalf of a customer', async () => {
      // Operator carries shopId claim — callerShopId() != null gate blocks them.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add(validBody()),
      );
    });

    test('consentLog rows are immutable — update is forbidden', async () => {
      let docPath = '';
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const ref = await ctx
          .firestore()
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'f'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
        docPath = ref.path;
      });
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(db.doc(docPath).update({ noticeHash: 'tamper' }));
    });

    test('consentLog rows are immutable — delete is forbidden', async () => {
      let docPath = '';
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const ref = await ctx
          .firestore()
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'g'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
        docPath = ref.path;
      });
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(db.doc(docPath).delete());
    });

    test('schema enforcement — extra field is rejected', async () => {
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            ...validBody(),
            tampered: 'audit-bypass',
          }),
      );
    });

    test('schema enforcement — missing field is rejected', async () => {
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            locale: 'hi',
            consentedAt: serverTimestamp(),
            // noticeHash deliberately omitted
          }),
      );
    });

    test('backdated consentedAt (client-supplied Date) is rejected', async () => {
      // Client-supplied Date never equals server request.time, so the rule
      // rejects any non-serverTimestamp value. Defeats REST-API forgery of
      // historic consent evidence.
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add({
            ...validBody(),
            consentedAt: new Date('2020-01-01'),
          }),
      );
    });

    test('consent create blocked when shop is deactivated', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
          )
          .add(validBody()),
      );
      // Restore for subsequent tests in the same describe block — beforeEach
      // re-seeds anyway, but explicit reset documents the post-condition.
      await setShopLifecycle('shop_1', 'active');
    });

    test('consent create blocked when parent customer doc does not exist', async () => {
      // No customer doc seeded for this brand-new uid; the exists() guard
      // inside the rule should reject the write.
      const orphanUid = 'cust-orphan-uid';
      const db = ctxAsAnonCustomer(orphanUid).firestore();
      await assertFails(
        db
          .collection(`shops/shop_1/customers/${orphanUid}/consentLog`)
          .add(validBody()),
      );
    });

    test('cross-shop spoof — anon customer of shop_1 cannot read consentLog under any other shop', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection(
            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
          )
          .add({
            version: 'v0.1',
            noticeHash: 'h'.repeat(64),
            locale: 'hi',
            consentedAt: new Date(),
          });
      });
      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
      await assertFails(
        db
          .collection(
            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
          )
          .get(),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // B3 — Multi-shop operator tenant isolation at /shops/{shopId}/operators
  //
  // Locks the rule-layer contract that backs the Dart-side OpsAuthController
  // fix: an operator with shopId='shop_X' MUST read their own operator doc
  // under /shops/shop_X/operators/{uid}, and MUST NOT be able to read any
  // other shop's operator collection. A Google-signed user with no shopId
  // claim MUST not be able to read any /shops/*/operators path — this closes
  // the previous "fall back to flagshipShopId" attack window where a
  // foreign Google user could read the flagship shop's operator roster.
  // ---------------------------------------------------------------------------

  describe('B3 — operator-doc tenant isolation (multi-shop auth)', () => {
    test('shop_1 operator CAN read own /shops/shop_1/operators/{uid}', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('operators')
          .doc('op-shop_1-owner')
          .get(),
      );
    });

    test('shop_1 operator CANNOT read /shops/shop_0/operators (cross-tenant)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('operators')
          .doc('op-shop_0-owner')
          .get(),
      );
    });

    test('Google-signed user WITHOUT shopId claim CANNOT read any operators collection', async () => {
      // This is the regression test for the flagship-fallback bug.
      // Previously, OpsAuthController used ShopIdProvider.flagshipShopId
      // when the shopId claim was missing, which would have probed the
      // flagship shop's operator collection. The rule layer must deny it
      // regardless — defense-in-depth alongside the auth_controller fix.
      const ctx = testEnv.authenticatedContext('google-no-claim', {
        firebase: { sign_in_provider: 'google.com' },
        // No shopId, no role — simulates a freshly-signed-in Google user
        // for whom signupNewOperator has not run yet (or who is not an
        // operator at all).
      });
      const db = ctx.firestore();
      for (const targetShop of ['shop_0', 'shop_1', 'shop_2']) {
        await assertFails(
          db
            .collection('shops')
            .doc(targetShop)
            .collection('operators')
            .doc(`op-${targetShop}-owner`)
            .get(),
        );
      }
    });

    test('Google-signed user with shopId=shop_1 claim CANNOT read shop_2 operators (cross-tenant defense)', async () => {
      // Even with a valid claim, an operator from one tenant must be
      // blocked at the rule layer from reading another tenant's operator
      // roster. This is the same isolation invariant as the
      // PRIVATE_SUB_COLLECTIONS test above but pins it explicitly for
      // the operators sub-collection.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_2')
          .collection('operators')
          .doc('op-shop_2-owner')
          .get(),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // B6 — Shop-doc update allowlist (replaces denylist)
  //
  // The previous rule used a denylist (operators could write anything EXCEPT
  // a fixed set of bhaiya-only fields). The new rule uses a two-tier
  // allowlist: any operator may touch operational fields (presence, isOnline,
  // lastActiveAt, updatedAt); only bhaiya may touch lifecycle / identity /
  // branding fields. Unknown / future fields are rejected by default — a
  // safer posture than "everything is allowed unless we remembered to
  // forbid it".
  // ---------------------------------------------------------------------------

  describe('B6 — /shops/{shopId} update allowlist (Tier 1 vs Tier 2)', () => {
    function ctxAsBetaOperator(shopId: string) {
      // beta operators are Google-signed shop members with role='beta',
      // not bhaiya. Used to verify Tier 2 fields are bhaiya-only.
      return testEnv.authenticatedContext(`beta-${shopId}`, {
        shopId,
        role: 'beta',
        firebase: { sign_in_provider: 'google.com' },
      });
    }

    test('any operator (beta) can update Tier 1 operational fields (presence)', async () => {
      const db = ctxAsBetaOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').update({
          presenceStatus: 'available',
          presenceUpdatedAt: new Date(),
        }),
      );
    });

    test('any operator (beta) can update isOnline + lastActiveAt', async () => {
      const db = ctxAsBetaOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').update({
          isOnline: true,
          lastActiveAt: new Date(),
        }),
      );
    });

    test('non-bhaiya operator CANNOT update Tier 2 lifecycle field (shopLifecycle)', async () => {
      const db = ctxAsBetaOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').update({
          shopLifecycle: 'deactivating',
          shopLifecycleChangedAt: new Date(),
        }),
      );
    });

    test('non-bhaiya operator CANNOT update Tier 2 identity field (upiVpa)', async () => {
      const db = ctxAsBetaOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').update({
          upiVpa: 'attacker@upi',
        }),
      );
    });

    test('non-bhaiya operator CANNOT update unknown field (allowlist rejects defaults)', async () => {
      // The replacement-of-denylist test: any field name not in either
      // Tier 1 or Tier 2 must be rejected, even though it's a "new" field.
      const db = ctxAsBetaOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').update({
          mysteryFutureField: 'should-be-denied',
        }),
      );
    });

    test('bhaiya CAN update Tier 2 lifecycle field (shopLifecycle)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').update({
          shopLifecycle: 'deactivating',
          shopLifecycleChangedAt: new Date(),
          shopLifecycleReason: 'test',
        }),
      );
      // Reset for downstream tests
      await setShopLifecycle('shop_1', 'active');
    });

    test('bhaiya CAN update Tier 1 + Tier 2 mixed (presence + branding)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').update({
          presenceStatus: 'busy',
          taglineDevanagari: 'नया टैगलाइन',
          updatedAt: new Date(),
        }),
      );
    });

    test('bhaiya CANNOT update ownership/provenance fields (shopId, ownerUid, createdAt)', async () => {
      // These are server-side only — set by provisionNewShop. Allowing
      // bhaiya to mutate them would let a compromised bhaiya re-attach the
      // shop to a different owner UID or rename the tenant.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').update({
          ownerUid: 'attacker-uid',
        }),
      );
      await assertFails(
        db.collection('shops').doc('shop_1').update({
          shopId: 'shop_99',
        }),
      );
    });

    test('customer (non-operator) CANNOT update shop doc at all', async () => {
      const db = ctxAsCustomer('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_1').update({
          presenceStatus: 'available',
        }),
      );
    });
  });

  // ---------------------------------------------------------------------------
  // B6 — Chat message create: strict per-type schema allowlist
  //
  // Locks the rule-layer contract that messages have an exact key shape per
  // type, that authorRole matches the caller's actual identity (no role
  // spoofing), and that 'system' messages cannot be created from clients.
  // ---------------------------------------------------------------------------

  describe('B6 — chat messages: strict per-type schema', () => {
    // Helper: seed a thread with a known customerUid so the rule's
    // get(...).data.customerUid check succeeds.
    async function seedThread(
      shopId: string,
      threadId: string,
      customerUid: string,
    ): Promise<void> {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .doc(`shops/${shopId}/chatThreads/${threadId}`)
          .set({
            shopId,
            threadId,
            customerUid,
            participantUids: [customerUid, `op-${shopId}-owner`],
            unreadCountForCustomer: 0,
            unreadCountForShopkeeper: 0,
            createdAt: new Date(),
          });
        // Also seed the parent project so any path-binding checks pass.
        await ctx.firestore().doc(`shops/${shopId}/projects/${threadId}`).set({
          shopId,
          projectId: threadId,
          customerUid,
          customerId: customerUid,
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        });
      });
    }

    function textBody(
      messageId: string,
      shopId: string,
      threadId: string,
      authorUid: string,
      authorRole: string,
      extra: Record<string, unknown> = {},
    ): Record<string, unknown> {
      return {
        messageId,
        shopId,
        threadId,
        projectId: threadId,
        authorUid,
        authorRole,
        type: 'text',
        textBody: 'नमस्ते bhaiya',
        sentAt: new Date(),
        readByUids: [authorUid],
        ...extra,
      };
    }

    beforeEach(async () => {
      await seedThread('shop_1', 'thread-b6', 'cust-b6');
    });

    test('customer can create a valid text message (happy path)', async () => {
      const db = testEnv
        .authenticatedContext('cust-b6', {
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      const messageId = 'm-customer-text';
      await assertSucceeds(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(textBody(messageId, 'shop_1', 'thread-b6', 'cust-b6', 'customer')),
      );
    });

    test('operator (bhaiya) can create a valid text message (happy path)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-bhaiya-text';
      await assertSucceeds(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(
            textBody(
              messageId,
              'shop_1',
              'thread-b6',
              'op-shop_1-owner',
              'bhaiya',
            ),
          ),
      );
    });

    test('text message with extra field is REJECTED (hasOnly enforces allowlist)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-extra-field';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(
            textBody(
              messageId,
              'shop_1',
              'thread-b6',
              'op-shop_1-owner',
              'bhaiya',
              { secretExtraField: 'leak' },
            ),
          ),
      );
    });

    test('text message with missing textBody is REJECTED', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-missing-text';
      const body = textBody(
        messageId,
        'shop_1',
        'thread-b6',
        'op-shop_1-owner',
        'bhaiya',
      );
      delete body.textBody;
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(body),
      );
    });

    test('text message with empty textBody is REJECTED', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-empty-text';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(
            textBody(
              messageId,
              'shop_1',
              'thread-b6',
              'op-shop_1-owner',
              'bhaiya',
              { textBody: '' },
            ),
          ),
      );
    });

    test('customer cannot spoof authorRole=bhaiya', async () => {
      const db = testEnv
        .authenticatedContext('cust-b6', {
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      const messageId = 'm-spoof-role';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(textBody(messageId, 'shop_1', 'thread-b6', 'cust-b6', 'bhaiya')),
      );
    });

    test('customer cannot spoof authorRole=system (client-side system writes blocked)', async () => {
      const db = testEnv
        .authenticatedContext('cust-b6', {
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      const messageId = 'm-spoof-system';
      const body = textBody(
        messageId,
        'shop_1',
        'thread-b6',
        'cust-b6',
        'system',
      );
      // 'system' type would also fail; this asserts the role check alone.
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(body),
      );
    });

    test('operator (bhaiya) cannot spoof authorRole=beta', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-spoof-beta';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set(
            textBody(
              messageId,
              'shop_1',
              'thread-b6',
              'op-shop_1-owner',
              'beta',
            ),
          ),
      );
    });

    test('client CANNOT create system-type message (server-only)', async () => {
      const db = testEnv
        .authenticatedContext('cust-b6', {
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      const messageId = 'm-system-banned';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'cust-b6',
            authorRole: 'customer', // even with valid customer role
            type: 'system',
            textBody: 'should-not-go-through',
            sentAt: new Date(),
            readByUids: ['cust-b6'],
          }),
      );
    });

    test('messageId field must equal path messageId', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/path-id`)
          .set(
            textBody(
              'different-field-id',
              'shop_1',
              'thread-b6',
              'op-shop_1-owner',
              'bhaiya',
            ),
          ),
      );
    });

    test('projectId must equal threadId (1:1 thread↔project contract)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-bad-projectId';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'some-other-project',
            authorUid: 'op-shop_1-owner',
            authorRole: 'bhaiya',
            type: 'text',
            textBody: 'mismatched',
            sentAt: new Date(),
            readByUids: ['op-shop_1-owner'],
          }),
      );
    });

    // ---- voice_note ----

    test('operator (bhaiya) can create a voice_note with valid 30s duration', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-voice-ok';
      await assertSucceeds(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'op-shop_1-owner',
            authorRole: 'bhaiya',
            type: 'voice_note',
            voiceNoteId: 'vn-abc',
            voiceNoteDurationSeconds: 30,
            sentAt: new Date(),
            readByUids: ['op-shop_1-owner'],
          }),
      );
    });

    test('voice_note with missing voiceNoteId is REJECTED', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-voice-missing-id';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'op-shop_1-owner',
            authorRole: 'bhaiya',
            type: 'voice_note',
            voiceNoteDurationSeconds: 30,
            sentAt: new Date(),
            readByUids: ['op-shop_1-owner'],
          }),
      );
    });

    test('voice_note duration outside [5,60] is REJECTED', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      for (const badDuration of [0, 4, 61, 300]) {
        const messageId = `m-voice-bad-${badDuration}`;
        await assertFails(
          db
            .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
            .set({
              messageId,
              shopId: 'shop_1',
              threadId: 'thread-b6',
              projectId: 'thread-b6',
              authorUid: 'op-shop_1-owner',
              authorRole: 'bhaiya',
              type: 'voice_note',
              voiceNoteId: 'vn-bad',
              voiceNoteDurationSeconds: badDuration,
              sentAt: new Date(),
              readByUids: ['op-shop_1-owner'],
            }),
        );
      }
    });

    // ---- price_proposal ----

    test('operator (bhaiya) can create a valid price_proposal', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-pp-ok';
      await assertSucceeds(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'op-shop_1-owner',
            authorRole: 'bhaiya',
            type: 'price_proposal',
            proposedPrice: 5000,
            lineItemId: 'li-1',
            sentAt: new Date(),
            readByUids: ['op-shop_1-owner'],
          }),
      );
    });

    test('customer CANNOT create a price_proposal (operator-only)', async () => {
      const db = testEnv
        .authenticatedContext('cust-b6', {
          firebase: { sign_in_provider: 'phone' },
        })
        .firestore();
      const messageId = 'm-pp-customer';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'cust-b6',
            authorRole: 'customer',
            type: 'price_proposal',
            proposedPrice: 1,
            lineItemId: 'li-1',
            sentAt: new Date(),
            readByUids: ['cust-b6'],
          }),
      );
    });

    test('price_proposal with missing lineItemId is REJECTED', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-pp-missing-li';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'op-shop_1-owner',
            authorRole: 'bhaiya',
            type: 'price_proposal',
            proposedPrice: 5000,
            sentAt: new Date(),
            readByUids: ['op-shop_1-owner'],
          }),
      );
    });

    test('price_proposal with negative proposedPrice is REJECTED', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      const messageId = 'm-pp-neg';
      await assertFails(
        db
          .doc(`shops/shop_1/chatThreads/thread-b6/messages/${messageId}`)
          .set({
            messageId,
            shopId: 'shop_1',
            threadId: 'thread-b6',
            projectId: 'thread-b6',
            authorUid: 'op-shop_1-owner',
            authorRole: 'bhaiya',
            type: 'price_proposal',
            proposedPrice: -100,
            lineItemId: 'li-1',
            sentAt: new Date(),
            readByUids: ['op-shop_1-owner'],
          }),
      );
    });
  });
});
