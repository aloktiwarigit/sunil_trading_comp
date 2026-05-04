# Phase 3: Payment Correctness & Money-State Hardening — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Ceremony tier:** A (high blast radius — security rules, money invariants, multi-tenant integrity). Per project CLAUDE.md §5: full BMAD ceremony, Codex review mandatory, paired stories ship together.

**Goal:** Close every customer-controlled path that can move a project to `paid`/`closed` without operator verification or real payment proof, restore the Triple Zero invariant to a non-trivial guarantee, and require typed/state-gated patches for every money-state transition.

**Architecture:** Today the customer's "I paid" tap and the COD button can both move state past `committed` without any operator confirmation, and `amountReceivedByShop` is set to `totalAmount` at *commit* time — so the Triple Zero invariant `amountReceivedByShop == totalAmount` is *always* trivially satisfied at every later checkpoint. This plan splits payment intent (customer's claim) from payment confirmation (operator's verification). Customer UPI/bank transfer transition `committed → awaiting_verification`; COD stays in `committed` and only sets `paymentMethod`. Operator mark-paid becomes a typed transactional patch that atomically sets `state=paid`, `amountReceivedByShop=totalAmount`, `paidAt`, and `paymentMethod`. Close becomes a typed patch that re-asserts Triple Zero. Rules block customer writes of `state ∈ {paid, delivering, closed}` and customer mutations of `amountReceivedByShop` / `paidAt`. No PSP integration is added — that path stays open for a future system-only `applySystemPatch` write.

**Tech Stack:** Dart 3 / Flutter 3 · Freezed 3 · Riverpod 3 · Cloud Firestore · `@firebase/rules-unit-testing` v4 · Jest · Firebase Emulator (`firestore`) · `fake_cloud_firestore` (Dart unit tests)

---

## Audit findings — what is actually broken today

Each row is a customer-reachable path that can move money state without operator verification or real payment proof.

| # | Path | Source | Today's outcome | Why it is broken |
|---|---|---|---|---|
| F1 | `applyCustomerCommitPatch` sets `amountReceivedByShop = totalAmount` at commit | `project_patch.dart:118-120`, `project_repo.dart:319` | Triple Zero invariant becomes always-true on every later checkpoint | Money has not been received at commit; setting the field then is a lie that disarms every downstream check |
| F2 | `applyCustomerPaymentPatch` UPI "I paid" → `state: paid` | `project_patch.dart:146-151`, `project_repo.dart:217-257` | Customer self-attestation moves project to `paid` with zero operator confirmation and zero PSP proof | Triple Zero re-check at this transition is trivially true (see F1); no audit field records who confirmed |
| F3 | `applyCustomerCodPatch` → `state: delivering` | `project_patch.dart:166-171`, `project_repo.dart:161-183` | Customer can move project to `delivering` (a post-paid state) without any payment | "delivering → closed" is allowed by rule and the rule's Triple Zero check at close passes because of F1 |
| F4 | Customer rule allowlist permits `state`, `amountReceivedByShop`, `paidAt` | `firestore.rules:461-477` | A REST client bypassing Dart typed patches can write `state: paid` directly from `committed` (valid transition) and self-write `amountReceivedByShop`+`paidAt` | Typed patches are compile-time only; rules are the runtime gate and are too permissive |
| F5 | Rule allows `awaiting_verification → paid` from any caller | `firestore.rules:377` | Customer holding a project in `awaiting_verification` can call `update({state: 'paid'})` via REST — rule accepts it because the transition is "valid" and customer is in the field-allowlist branch | Identity check (`customerUid`) does not gate which state values the customer can write |
| F6 | Generic `applyOperatorPatch(state: paid, paidAt: now)` has no precondition | `project_repo.dart:128-144`, called from `project_detail_screen.dart:768-774` | Operator marks paid without writing `amountReceivedByShop` or `paymentMethod` | Money-state mutation is untyped at the repo layer; relies entirely on rule layer to catch missing fields, but rule does not require Triple Zero at `paid` (only at `closed`) |
| F7 | Customer rule allowlist contains shadow fields never written by Dart code | `firestore.rules:471-475` (`paymentConfirmedByCustomer`, `cancelledAt`, `cancelledByRole`, `codConfirmedAt`, `bankTransferMarkedAt`, `selectedSkuIds`) | Surface area for REST-bypass attacks; cruft makes the rule harder to audit | Confirmed via grep: no Dart code reads or writes these fields |
| F8 | "Mark Delivered" button visible while `state == committed` | `project_detail_screen.dart:582-585` | Operator UI suggests closing a project that is not yet paid | Under F1 the close gate would still pass; under the new rules it would fail at write time and the user would see a generic error |

**Out of audit:** the `lastMessagePreview` / `lastMessageAt` write in `shopkeeper_chat_screen.dart:263-272` is the documented Phase 2 exception and is not in scope. The chat-controller and draft-controller direct writes were already migrated in Phase 2.

---

## Design Decisions (lock before implementation)

### D1. `amountReceivedByShop` becomes "money the operator has actually received"

The field stays at `0` from project creation through commit. It only becomes nonzero when the operator transactionally sets it together with `state = paid`, OR when a future PSP webhook (out of scope here) writes via `applySystemPatch`. The Project model's existing `zeroCommissionSatisfied` getter (`project.dart:145`) keeps its semantics — it just becomes a real check instead of a tautology.

**Migration impact:** existing in-flight projects with `amountReceivedByShop == totalAmount && state == committed` are stale-but-harmless. The new rules only enforce the invariant on *new* transitions. No data migration job is needed; the synthetic shop_0 seeder updates to the new shape. Existing test fixtures in `tools/src/cross_tenant_integrity.test.ts` that pre-set `amountReceivedByShop` need to be updated where they assert behavior on the commit→paid path.

### D2. UPI customer "I paid" goes to `awaiting_verification`, not `paid`

Until a verified PSP webhook exists (Phase 4 candidate), any customer-initiated payment claim is just a claim. The customer-side `applyCustomerPaymentPatch` (UPI) and `applyCustomerBankTransferPatch` both transition to `awaiting_verification` and set `paymentMethod` ('upi' or 'bank_transfer'). The operator then verifies and moves to `paid` via the new typed mark-paid patch.

**UX implication:** the customer's UPI success copy changes from "भुगतान हो गया" to "दुकानदार भुगतान देख रहे हैं" (shopkeeper is verifying). New strings are added; old ones are deleted. Mary/Sunil signoff on the new copy is captured in Task G.

### D3. COD stays in `committed` until operator confirms cash received

`applyCustomerCodPatch` no longer transitions state. It writes `paymentMethod = 'cod'` only and stays in `committed`. The shopkeeper sees a "नकद — डिलीवरी पर" badge on the project list. The operator, at handoff time, runs the typed mark-paid patch which transitions `committed → paid` and sets `amountReceivedByShop = totalAmount`. Then `paid → delivering → closed` follows the normal operator state machine.

**Rejected alternative:** introducing a new `awaiting_cash_collection` state. Adds machine churn for no gain — the existing `committed` state with `paymentMethod = 'cod'` carries the same information.

### D4. Operator mark-paid becomes a typed transactional patch

New `ProjectOperatorMarkPaidPatch` + `ProjectRepo.applyOperatorMarkPaidPatch`. Source state must be `committed` or `awaiting_verification`. The repo transaction reads the snapshot, asserts state precondition, and writes `state=paid`, `amountReceivedByShop=totalAmount` (computed from server snapshot), `paidAt=serverTimestamp`, `paymentMethod=<arg>` atomically. Rejects with typed exception codes on failure. The generic `applyOperatorPatch` adds a runtime guard that throws if a caller attempts `state ∈ {paid, closed}` OR a direct write of any settlement field (`amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod`) — defense-in-depth that points callers at the typed methods.

### D5. Close becomes a typed transactional patch

New `ProjectOperatorClosePatch` + `ProjectRepo.applyOperatorClosePatch`. Source state must be `paid` or `delivering`. The repo transaction reads the snapshot, asserts `amountReceivedByShop == totalAmount` (Triple Zero), and writes `state=closed`, `closedAt=serverTimestamp`, and (if not already set) `deliveredAt=serverTimestamp`. The existing rule-layer Triple Zero check at close stays — defense-in-depth. The `applyOperatorPatch(state: closed)` callsite is removed.

### D6. Rules: customer cannot write `state ∈ {paid, delivering, closed}` and cannot mutate `amountReceivedByShop` / `paidAt`

The customer transition allowlist is reduced to `state ∈ {committed, awaiting_verification, cancelled}`. The customer field allowlist drops `amountReceivedByShop` and `paidAt`. Shadow fields (F7) are also removed from the allowlist. Operator allowlist is unchanged except for explicit Triple Zero gating on `state == paid`.

### D7. Rules: any state == paid requires Triple Zero in the same write

Currently the rule checks Triple Zero only at `state == 'closed'`. Phase 3 extends this to: `state ∈ {paid, closed}` requires `amountReceivedByShop == totalAmount`. This catches REST-bypass attempts that try to write `state: paid` without the matching money-field update.

### D8. `applyOperatorPatch` keeps the `delivering` transition

Operator transitioning `paid → delivering` (start delivery) stays on the generic `applyOperatorPatch` — it is just a state move and the typed-patch surface should not expand without need. The runtime guard (D4) only fires for `paid` and `closed`.

### D9. Out of scope (explicit, to keep blast radius small)

- Real PSP integration / UPI callback parsing. Documented as the future trusted path: a Cloud Function with App Check + signed receipt verification writes `state=paid` via `applySystemPatch`.
- `lastMessagePreview` / `lastMessageAt` migration to a Cloud Function (Phase 2 deferred; no change here).
- `decision_circles`, `udhaarLedger`, chat threads — untouched.
- The Phase 2 ProjectRepo write-boundary contract is preserved — every callsite keeps using the typed patches.
- The `applyOperatorRevertPatch` audit-log write to `/shops/{shopId}/audit/{eventId}` referenced in `project_patch.dart:259` is still on the deferred backlog and is not added here.

---

## Files

| File | Change |
|---|---|
| `packages/lib_core/lib/src/models/project_patch.dart` | Modify `ProjectCustomerCommitPatch` (drop `amountReceivedByShop`); modify `ProjectCustomerPaymentPatch` (target `awaiting_verification`); modify `ProjectCustomerCodPatch` (no state); add `ProjectOperatorMarkPaidPatch`; add `ProjectOperatorClosePatch` |
| `packages/lib_core/lib/src/repositories/project_repo.dart` | Modify `applyCustomerCommitPatch` (remove `amountReceivedByShop` set); modify `applyCustomerPaymentPatch` (target awaiting_verification); modify `applyCustomerCodPatch` (no state transition; committed-state assertion retained); add `applyOperatorMarkPaidPatch`; add `applyOperatorClosePatch`; add runtime guard in `applyOperatorPatch` |
| `packages/lib_core/test/repositories/project_repo_test.dart` | Update existing commit/payment/cod tests; add mark-paid + close test groups |
| `packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_mark_paid_patch.dart` | New negative-compilation test |
| `packages/lib_core/lib/src/locale/strings_hi.dart` | New keys for awaiting-verification copy + COD-pending badge; remove "I paid → success" copy |
| `packages/lib_core/lib/src/locale/strings_en.dart` | Same keys mirrored |
| `packages/lib_core/lib/src/locale/strings_base.dart` | Abstract method declarations for new keys |
| `apps/customer_app/lib/features/project/payment_controller.dart` | Update `confirmPayment` success state copy reference; no logic change (repo target is now awaiting_verification) |
| `apps/customer_app/lib/features/project/payment_screen.dart` (or wherever the result UI lives) | Render new "awaiting verification" success state |
| `apps/customer_app/test/features/project/payment_controller_test.dart` | New: TDD tests for selectCod, selectBankTransfer, confirmPayment |
| `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` | Switch `_confirmMarkPaid` to `applyOperatorMarkPaidPatch`; switch `_confirmDelivery` (close) to `applyOperatorClosePatch`; remove `committed` from "Mark Delivered" visibility |
| `firestore.rules` | Reduce customer allowlists; block customer state ∈ {paid, delivering, closed}; extend Triple Zero check to `state == paid` |
| `tools/src/cross_tenant_integrity.test.ts` | New describe block: Phase 3 customer state restrictions + operator Triple Zero gating |
| `tools/src/seed_synthetic_shop_0.ts` | Update if it currently seeds `amountReceivedByShop` at commit (no change to invariant; just align fixture) |
| `firestore.indexes.json` | No change |
| `_bmad-output/planning-artifacts/solution-architecture.md` | Add SAD patch note (queued — not blocking): document that `awaiting_verification` is the customer's terminal state for self-reported payments |

---

## Pre-flight: confirm baseline

- [ ] **Step 0.1: Run the existing Dart repo test to confirm green baseline**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart`

Expected: PASS (15+ tests).

- [ ] **Step 0.2: Run the existing rules tests to confirm green baseline**

Run: `cd tools && npm run test:rules`

Expected: PASS (all describe blocks).

- [ ] **Step 0.3: Verify no PSP integration exists yet**

Run: `grep -rn "verifyPayment\|pspProof\|paymentWebhook" functions/src apps/ packages/lib_core/lib/`

Expected: zero hits. Confirms Phase 3 is operating in a no-PSP world.

---

## Task A: Refactor customer-side patches (no state change yet to wiring)

**Files:**
- Modify: `packages/lib_core/lib/src/models/project_patch.dart`
- Modify: `packages/lib_core/lib/src/repositories/project_repo.dart`

### A.1 — `ProjectCustomerCommitPatch` no longer sets `amountReceivedByShop`

- [ ] **Step A.1.1: Update the failing test first**

Edit `packages/lib_core/test/repositories/project_repo_test.dart` line 127 region. Replace:

```dart
      // THE invariant — zero commission, zero platform fee.
      expect(data['amountReceivedByShop'], data['totalAmount']);
      expect(data['amountReceivedByShop'], 18000);
      expect(data['totalAmount'], 18000);
```

with:

```dart
      // Phase 3: amountReceivedByShop stays 0 at commit. The Triple Zero
      // invariant is now non-trivial — it is only satisfied when the
      // operator confirms the money has actually been received.
      expect(data['amountReceivedByShop'], 0);
      expect(data['totalAmount'], 18000);
```

Also update the negotiating-state test at line 196:

```dart
      expect(snap.data()!['totalAmount'], 30000);
      expect(snap.data()!['amountReceivedByShop'], 0); // was 30000
```

- [ ] **Step A.1.2: Run the test, confirm RED**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart -p chrome --name "Triple Zero invariant"`

Expected: FAIL with `Expected: 0, Actual: 18000`.

- [ ] **Step A.1.3: Patch `ProjectCustomerCommitPatch.toFirestoreMap`**

Edit `packages/lib_core/lib/src/models/project_patch.dart` lines 112-124. Remove the `amountReceivedByShop` write:

```dart
  Map<String, Object?> toFirestoreMap({
    required int totalAmount,
  }) {
    return <String, Object?>{
      'state': 'committed',
      // Phase 3: totalAmount is set at commit; amountReceivedByShop stays
      // at 0 until the operator confirms cash/UPI/transfer received.
      // Setting it here would disarm the Triple Zero invariant downstream.
      'totalAmount': totalAmount,
      if (customerPhone != null) 'customerPhone': customerPhone,
      if (customerDisplayName != null)
        'customerDisplayName': customerDisplayName,
    };
  }
```

Also update the docstring above the class (around line 86-95) to remove the Triple Zero language about the commit transition.

- [ ] **Step A.1.4: Regenerate Freezed**

Run: `cd packages/lib_core && dart run build_runner build --delete-conflicting-outputs`

Expected: clean build, no manual edits to `project_patch.freezed.dart`.

- [ ] **Step A.1.5: Run the test, confirm GREEN**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart`

Expected: all commit-group tests pass.

- [ ] **Step A.1.6: Commit**

```bash
git add packages/lib_core/lib/src/models/project_patch.dart \
        packages/lib_core/lib/src/models/project_patch.freezed.dart \
        packages/lib_core/test/repositories/project_repo_test.dart
git commit -m "feat(phase3-A1): commit no longer pre-sets amountReceivedByShop

Triple Zero invariant becomes non-trivial — money-received field stays 0
until operator confirms. Resolves audit finding F1."
```

### A.2 — `ProjectCustomerPaymentPatch` (UPI) targets `awaiting_verification`

- [ ] **Step A.2.1: Update the failing test first**

Edit `packages/lib_core/test/repositories/project_repo_test.dart` `applyCustomerPaymentPatch` group (line 234). Replace the happy path test:

```dart
    test('UPI claim transitions committed → awaiting_verification', () async {
      final projectId = await seedCommittedProject();

      await repo.applyCustomerPaymentPatch(
        projectId,
        const ProjectCustomerPaymentPatch(customerVpa: 'sunita@okicici'),
      );

      final snap = await projectsCol.doc(projectId).get();
      expect(snap.data()!['state'], 'awaiting_verification');
      expect(snap.data()!['paymentMethod'], 'upi');
      expect(snap.data()!['customerVpa'], 'sunita@okicici');
      // Critically, the customer cannot self-write amountReceivedByShop.
      expect(snap.data()!['amountReceivedByShop'], 0);
    });
```

Delete the "rejects paid transition if Triple Zero violated" test (lines 286-304) — that scenario is no longer reachable from the customer side. Replace with an awaiting_verification-from-non-committed rejection test:

```dart
    test('rejects UPI claim from non-committed state (e.g. paid already)',
        () async {
      final ref = projectsCol.doc();
      await ref.set({
        'projectId': ref.id,
        'shopId': shopId,
        'customerId': 'test-customer-uid',
        'customerUid': 'test-customer-uid',
        'state': 'paid',
        'totalAmount': 5000,
        'amountReceivedByShop': 5000,
        'lineItems': <Map<String, dynamic>>[],
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });

      expect(
        () => repo.applyCustomerPaymentPatch(
          ref.id,
          const ProjectCustomerPaymentPatch(),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'invalid-state-transition',
        )),
      );
    });
```

Also update the seed helper `seedCommittedProject` (line 237) to set `amountReceivedByShop: 0` instead of `totalAmount`.

- [ ] **Step A.2.2: Run, confirm RED**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart --name "applyCustomerPaymentPatch"`

Expected: FAIL — current code writes `state: paid`.

- [ ] **Step A.2.3: Patch `ProjectCustomerPaymentPatch.toFirestoreMap`**

Edit `packages/lib_core/lib/src/models/project_patch.dart` lines 137-152:

```dart
@freezed
class ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {
  const factory ProjectCustomerPaymentPatch({
    /// UPI VPA the customer used (captured from the UPI intent return).
    String? customerVpa,
  }) = _ProjectCustomerPaymentPatch;

  const ProjectCustomerPaymentPatch._();

  Map<String, Object?> toFirestoreMap() {
    // Phase 3: customer self-attestation cannot move to `paid` without an
    // operator confirmation or a verified PSP webhook (future). The claim
    // parks the project in `awaiting_verification` for the shopkeeper to
    // review.
    return <String, Object?>{
      'state': 'awaiting_verification',
      'paymentMethod': 'upi',
      if (customerVpa != null) 'customerVpa': customerVpa,
    };
  }
}
```

- [ ] **Step A.2.4: Patch `ProjectRepo.applyCustomerPaymentPatch`**

Edit `packages/lib_core/lib/src/repositories/project_repo.dart` lines 217-257. The Triple Zero re-verification block is no longer applicable (the customer is not transitioning to paid). Simplify:

```dart
  /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
  /// transitions `committed → awaiting_verification` (NOT paid). The operator
  /// must confirm the payment before the project moves to `paid`.
  ///
  /// Future PSP path: a Cloud Function with App Check + signed receipt
  /// verification will write `state: paid` via `applySystemPatch`. That path
  /// does not exist yet; until it does, every customer claim is just a claim.
  Future<void> applyCustomerPaymentPatch(
    String projectId,
    ProjectCustomerPaymentPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException(
          'not-found',
          'Project does not exist',
        );
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'committed') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot claim UPI payment in state $currentState — '
              'only committed can transition to awaiting_verification',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      // Note: NO paidAt write here — payment is not confirmed yet.
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
  }
```

- [ ] **Step A.2.5: Regenerate, run, confirm GREEN**

```
cd packages/lib_core
dart run build_runner build --delete-conflicting-outputs
flutter test test/repositories/project_repo_test.dart
```

Expected: all tests pass.

- [ ] **Step A.2.6: Commit**

```bash
git add packages/lib_core/lib/src/models/project_patch.dart \
        packages/lib_core/lib/src/models/project_patch.freezed.dart \
        packages/lib_core/lib/src/repositories/project_repo.dart \
        packages/lib_core/test/repositories/project_repo_test.dart
git commit -m "feat(phase3-A2): customer UPI claim → awaiting_verification, not paid

Splits payment intent (customer claim) from confirmation (operator
verification). Resolves audit finding F2."
```

### A.3 — `ProjectCustomerCodPatch` no longer transitions state

- [ ] **Step A.3.1: Add the failing test**

Append to `applyCustomerPaymentPatch` group in `project_repo_test.dart`:

```dart
  group('applyCustomerCodPatch', () {
    Future<String> seedCommittedProject() async {
      final ref = projectsCol.doc();
      await ref.set({
        'projectId': ref.id,
        'shopId': shopId,
        'customerId': 'test-customer-uid',
        'customerUid': 'test-customer-uid',
        'state': 'committed',
        'totalAmount': 18000,
        'amountReceivedByShop': 0,
        'lineItems': <Map<String, dynamic>>[],
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });
      return ref.id;
    }

    test('COD selection sets paymentMethod and stays in committed', () async {
      final projectId = await seedCommittedProject();

      await repo.applyCustomerCodPatch(
        projectId,
        const ProjectCustomerCodPatch(),
      );

      final snap = await projectsCol.doc(projectId).get();
      // Phase 3: COD does NOT advance state. The shopkeeper collects cash
      // at delivery and runs applyOperatorMarkPaidPatch then.
      expect(snap.data()!['state'], 'committed');
      expect(snap.data()!['paymentMethod'], 'cod');
      expect(snap.data()!['amountReceivedByShop'], 0);
    });

    test('COD selection rejects on non-committed state', () async {
      final ref = projectsCol.doc();
      await ref.set({
        'projectId': ref.id,
        'shopId': shopId,
        'customerId': 'test-customer-uid',
        'customerUid': 'test-customer-uid',
        'state': 'draft',
        'totalAmount': 5000,
        'amountReceivedByShop': 0,
        'lineItems': <Map<String, dynamic>>[],
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });

      expect(
        () => repo.applyCustomerCodPatch(
          ref.id,
          const ProjectCustomerCodPatch(),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'invalid-state-transition',
        )),
      );
    });
  });
```

- [ ] **Step A.3.2: Run, confirm RED**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart --name "applyCustomerCodPatch"`

Expected: FAIL — current code writes `state: delivering`.

- [ ] **Step A.3.3: Patch `ProjectCustomerCodPatch.toFirestoreMap`**

Edit `packages/lib_core/lib/src/models/project_patch.dart` lines 161-172:

```dart
@freezed
class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {
  const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;

  const ProjectCustomerCodPatch._();

  Map<String, Object?> toFirestoreMap() {
    // Phase 3: COD is a payment-method tag only. State stays `committed` so
    // the project sits in the operator's queue with a "नकद — डिलीवरी पर"
    // badge. The operator marks paid (and increments amountReceivedByShop)
    // when cash is collected at handoff.
    return <String, Object?>{
      'paymentMethod': 'cod',
    };
  }
}
```

- [ ] **Step A.3.4: Patch `ProjectRepo.applyCustomerCodPatch`**

Edit `packages/lib_core/lib/src/repositories/project_repo.dart` lines 161-183. The transaction body stays — only the patch's effect on state is removed. The state precondition still requires `committed`:

```dart
  /// Customer self-tags the project as cash-on-delivery. State stays
  /// `committed`; the operator advances state when cash is collected at
  /// delivery via `applyOperatorMarkPaidPatch` (committed → paid).
  Future<void> applyCustomerCodPatch(
    String projectId,
    ProjectCustomerCodPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'committed') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot select COD in state $currentState — only committed allowed',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer COD tag applied (state stays committed): $projectId');
  }
```

- [ ] **Step A.3.5: Regenerate, run, confirm GREEN**

```
cd packages/lib_core
dart run build_runner build --delete-conflicting-outputs
flutter test test/repositories/project_repo_test.dart
```

- [ ] **Step A.3.6: Commit**

```bash
git add packages/lib_core/lib/src/models/project_patch.dart \
        packages/lib_core/lib/src/models/project_patch.freezed.dart \
        packages/lib_core/lib/src/repositories/project_repo.dart \
        packages/lib_core/test/repositories/project_repo_test.dart
git commit -m "feat(phase3-A3): COD stays in committed; paymentMethod-only write

Customer cannot move project past committed via COD. Operator marks paid
when cash is collected at delivery. Resolves audit finding F3."
```

---

## Task B: Operator typed mark-paid + close patches

**Files:**
- Modify: `packages/lib_core/lib/src/models/project_patch.dart`
- Modify: `packages/lib_core/lib/src/repositories/project_repo.dart`
- Modify: `packages/lib_core/test/repositories/project_repo_test.dart`

### B.1 — `ProjectOperatorMarkPaidPatch` + `applyOperatorMarkPaidPatch`

- [ ] **Step B.1.1: Add the failing tests first**

Append a new group to `project_repo_test.dart`:

```dart
  // ===========================================================================
  // applyOperatorMarkPaidPatch — Phase 3
  // ===========================================================================

  group('applyOperatorMarkPaidPatch', () {
    Future<String> seedProject({
      required String state,
      int totalAmount = 18000,
      int amountReceivedByShop = 0,
    }) async {
      final ref = projectsCol.doc();
      await ref.set({
        'projectId': ref.id,
        'shopId': shopId,
        'customerId': 'test-customer-uid',
        'customerUid': 'test-customer-uid',
        'state': state,
        'totalAmount': totalAmount,
        'amountReceivedByShop': amountReceivedByShop,
        'lineItems': <Map<String, dynamic>>[],
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });
      return ref.id;
    }

    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
        () async {
      final projectId = await seedProject(state: 'committed');

      await repo.applyOperatorMarkPaidPatch(
        projectId,
        const ProjectOperatorMarkPaidPatch(paymentMethod: 'cod'),
      );

      final data = (await projectsCol.doc(projectId).get()).data()!;
      expect(data['state'], 'paid');
      expect(data['paymentMethod'], 'cod');
      expect(data['amountReceivedByShop'], 18000); // == totalAmount
      expect(data['paidAt'], isNotNull);
    });

    test('awaiting_verification → paid succeeds (operator confirms UPI/bank)',
        () async {
      final projectId = await seedProject(state: 'awaiting_verification');

      await repo.applyOperatorMarkPaidPatch(
        projectId,
        const ProjectOperatorMarkPaidPatch(paymentMethod: 'upi'),
      );

      final data = (await projectsCol.doc(projectId).get()).data()!;
      expect(data['state'], 'paid');
      expect(data['amountReceivedByShop'], 18000);
    });

    test('rejects from draft state', () async {
      final projectId = await seedProject(state: 'draft');
      expect(
        () => repo.applyOperatorMarkPaidPatch(
          projectId,
          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'invalid-state-transition',
        )),
      );
    });

    test('rejects from already-paid state', () async {
      final projectId = await seedProject(
        state: 'paid',
        amountReceivedByShop: 18000,
      );
      expect(
        () => repo.applyOperatorMarkPaidPatch(
          projectId,
          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
        ),
        throwsA(isA<ProjectRepoException>()),
      );
    });

    test('rejects unknown payment method', () async {
      final projectId = await seedProject(state: 'committed');
      expect(
        () => repo.applyOperatorMarkPaidPatch(
          projectId,
          const ProjectOperatorMarkPaidPatch(paymentMethod: 'crypto'),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'invalid-payment-method',
        )),
      );
    });

    test('throws on non-existent project', () async {
      expect(
        () => repo.applyOperatorMarkPaidPatch(
          'does-not-exist',
          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'not-found',
        )),
      );
    });
  });
```

- [ ] **Step B.1.2: Run, confirm RED**

Expected: FAIL — `applyOperatorMarkPaidPatch` does not exist; compile error.

- [ ] **Step B.1.3: Add `ProjectOperatorMarkPaidPatch` class**

Append to `packages/lib_core/lib/src/models/project_patch.dart` after `ProjectOperatorPatch` (around line 256):

```dart
/// Operator's typed payment confirmation. Per Phase 3, this is the ONLY
/// path that can move a project to `paid`. The repo transaction:
///   1. Asserts state ∈ {committed, awaiting_verification}
///   2. Asserts paymentMethod ∈ {cash, upi, cod, bank_transfer}
///   3. Reads totalAmount from server snapshot
///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
///      paymentMethod=arg in one atomic write.
///
/// Triple Zero invariant becomes non-trivial: the field flips from 0 to
/// totalAmount only at this moment, and only by an authenticated operator.
@freezed
class ProjectOperatorMarkPaidPatch with _$ProjectOperatorMarkPaidPatch {
  const factory ProjectOperatorMarkPaidPatch({
    /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
    required String paymentMethod,
  }) = _ProjectOperatorMarkPaidPatch;

  const ProjectOperatorMarkPaidPatch._();

  static const _allowedMethods = {'cash', 'upi', 'cod', 'bank_transfer'};

  bool get hasValidMethod => _allowedMethods.contains(paymentMethod);

  /// The repo supplies `totalAmount` from the server snapshot — never the
  /// client. Mirrors the commit patch's totalAmount-from-snapshot pattern
  /// (see ProjectCustomerCommitPatch).
  Map<String, Object?> toFirestoreMap({
    required int totalAmount,
  }) {
    return <String, Object?>{
      'state': 'paid',
      'amountReceivedByShop': totalAmount,
      'paymentMethod': paymentMethod,
    };
  }
}
```

- [ ] **Step B.1.4: Add `applyOperatorMarkPaidPatch` to ProjectRepo**

Append to `packages/lib_core/lib/src/repositories/project_repo.dart` after `applySystemPatch` (around line 158):

```dart
  /// Operator's typed payment confirmation. Phase 3: the only path that can
  /// move a project to `paid`. Atomically writes state=paid,
  /// amountReceivedByShop=totalAmount, paidAt=server, paymentMethod=arg.
  ///
  /// Throws ProjectRepoException with codes:
  ///   - 'not-found': project does not exist
  ///   - 'invalid-state-transition': source state is not committed/awaiting_verification
  ///   - 'invalid-payment-method': method not in allowed set
  Future<void> applyOperatorMarkPaidPatch(
    String projectId,
    ProjectOperatorMarkPaidPatch patch,
  ) async {
    if (!patch.hasValidMethod) {
      throw ProjectRepoException(
        'invalid-payment-method',
        'paymentMethod=${patch.paymentMethod} is not in '
            '{cash, upi, cod, bank_transfer}',
      );
    }
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException(
          'not-found',
          'Project does not exist',
        );
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      if (currentState != 'committed' &&
          currentState != 'awaiting_verification') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot mark paid in state $currentState — '
              'only committed or awaiting_verification allowed',
        );
      }
      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
      if (totalAmount <= 0) {
        throw ProjectRepoException(
          'zero-amount',
          'Cannot mark paid with totalAmount=$totalAmount',
        );
      }
      final map = patch.toFirestoreMap(totalAmount: totalAmount);
      map['paidAt'] = FieldValue.serverTimestamp();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('operator mark-paid: projectId=$projectId '
        'method=${patch.paymentMethod}');
  }
```

- [ ] **Step B.1.5: Regenerate, run, confirm GREEN**

```
cd packages/lib_core
dart run build_runner build --delete-conflicting-outputs
flutter test test/repositories/project_repo_test.dart --name "applyOperatorMarkPaidPatch"
```

- [ ] **Step B.1.6: Commit**

```bash
git add packages/lib_core/lib/src/models/project_patch.dart \
        packages/lib_core/lib/src/models/project_patch.freezed.dart \
        packages/lib_core/lib/src/repositories/project_repo.dart \
        packages/lib_core/test/repositories/project_repo_test.dart
git commit -m "feat(phase3-B1): typed operator mark-paid patch

Operator confirmation is now the only path to state=paid. Atomically sets
amountReceivedByShop, paidAt, paymentMethod. Resolves audit finding F6."
```

### B.2 — `ProjectOperatorClosePatch` + `applyOperatorClosePatch`

- [ ] **Step B.2.1: Add the failing tests**

Append to `project_repo_test.dart`:

```dart
  // ===========================================================================
  // applyOperatorClosePatch — Phase 3
  // ===========================================================================

  group('applyOperatorClosePatch', () {
    Future<String> seedProject({
      required String state,
      int totalAmount = 18000,
      int amountReceivedByShop = 18000,
      DateTime? deliveredAt,
    }) async {
      final ref = projectsCol.doc();
      await ref.set({
        'projectId': ref.id,
        'shopId': shopId,
        'customerId': 'test-customer-uid',
        'customerUid': 'test-customer-uid',
        'state': state,
        'totalAmount': totalAmount,
        'amountReceivedByShop': amountReceivedByShop,
        'lineItems': <Map<String, dynamic>>[],
        if (deliveredAt != null)
          'deliveredAt': Timestamp.fromDate(deliveredAt),
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });
      return ref.id;
    }

    test('paid → closed sets closedAt and back-fills deliveredAt', () async {
      final projectId = await seedProject(state: 'paid');

      await repo.applyOperatorClosePatch(
        projectId,
        const ProjectOperatorClosePatch(),
      );

      final data = (await projectsCol.doc(projectId).get()).data()!;
      expect(data['state'], 'closed');
      expect(data['closedAt'], isNotNull);
      expect(data['deliveredAt'], isNotNull);
    });

    test('delivering → closed preserves existing deliveredAt', () async {
      final pre = DateTime(2026, 4, 25);
      final projectId = await seedProject(
        state: 'delivering',
        deliveredAt: pre,
      );

      await repo.applyOperatorClosePatch(
        projectId,
        const ProjectOperatorClosePatch(),
      );

      final data = (await projectsCol.doc(projectId).get()).data()!;
      expect(data['state'], 'closed');
      // deliveredAt was preserved (not overwritten by serverTimestamp).
      final deliveredTs = data['deliveredAt'] as Timestamp;
      expect(deliveredTs.toDate(), pre);
    });

    test('rejects close when Triple Zero violated', () async {
      final projectId = await seedProject(
        state: 'paid',
        totalAmount: 18000,
        amountReceivedByShop: 17000, // mismatch
      );

      expect(
        () => repo.applyOperatorClosePatch(
          projectId,
          const ProjectOperatorClosePatch(),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'triple-zero-violation',
        )),
      );
    });

    test('rejects close from committed state', () async {
      final projectId = await seedProject(
        state: 'committed',
        amountReceivedByShop: 0,
      );
      expect(
        () => repo.applyOperatorClosePatch(
          projectId,
          const ProjectOperatorClosePatch(),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code,
          'code',
          'invalid-state-transition',
        )),
      );
    });
  });
```

- [ ] **Step B.2.2: Run, confirm RED**

Expected: compile error — class does not exist.

- [ ] **Step B.2.3: Add `ProjectOperatorClosePatch`**

Append to `project_patch.dart` after `ProjectOperatorMarkPaidPatch`:

```dart
/// Operator's typed close patch. Asserts Triple Zero invariant transactionally
/// (defense-in-depth alongside the rule-layer check). Source state must be
/// `paid` or `delivering`. Sets `closedAt = serverTimestamp` and back-fills
/// `deliveredAt` with serverTimestamp if it was not already set.
@freezed
class ProjectOperatorClosePatch with _$ProjectOperatorClosePatch {
  const factory ProjectOperatorClosePatch() = _ProjectOperatorClosePatch;

  const ProjectOperatorClosePatch._();

  Map<String, Object?> toFirestoreMap() => <String, Object?>{
        'state': 'closed',
      };
}
```

- [ ] **Step B.2.4: Add `applyOperatorClosePatch` to ProjectRepo**

Append after `applyOperatorMarkPaidPatch`:

```dart
  /// Operator's typed close patch. Phase 3 hardening: re-asserts the Triple
  /// Zero invariant transactionally before writing closedAt. Replaces the
  /// generic applyOperatorPatch(state: closed) callsite.
  Future<void> applyOperatorClosePatch(
    String projectId,
    ProjectOperatorClosePatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      if (currentState != 'paid' && currentState != 'delivering') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot close in state $currentState — '
              'only paid or delivering allowed',
        );
      }
      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
      if (received != totalAmount) {
        throw ProjectRepoException(
          'triple-zero-violation',
          'Cannot close: amountReceivedByShop ($received) '
              '!= totalAmount ($totalAmount)',
        );
      }
      final map = patch.toFirestoreMap();
      map['closedAt'] = FieldValue.serverTimestamp();
      // Back-fill deliveredAt if the operator closed a paid (not delivering)
      // project — i.e. the customer picked up at the shop without a
      // separate delivery leg.
      if (data['deliveredAt'] == null) {
        map['deliveredAt'] = FieldValue.serverTimestamp();
      }
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('operator close: projectId=$projectId');
  }
```

- [ ] **Step B.2.5: Regenerate, run, confirm GREEN**

```
cd packages/lib_core
dart run build_runner build --delete-conflicting-outputs
flutter test test/repositories/project_repo_test.dart --name "applyOperatorClosePatch"
```

- [ ] **Step B.2.6: Commit**

```bash
git add packages/lib_core/lib/src/models/project_patch.dart \
        packages/lib_core/lib/src/models/project_patch.freezed.dart \
        packages/lib_core/lib/src/repositories/project_repo.dart \
        packages/lib_core/test/repositories/project_repo_test.dart
git commit -m "feat(phase3-B2): typed operator close patch with Triple Zero re-check

Replaces generic applyOperatorPatch(state: closed). Repo transaction
rejects close when amountReceivedByShop != totalAmount."
```

### B.3 — Runtime guard on generic `applyOperatorPatch` (state + settlement fields)

The guard rejects two attack vectors on the generic patch: (a) state transitions to `paid`/`closed` (must go through typed mark-paid / close), and (b) any direct write of money-settlement fields — `amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod` — outside the typed methods. Settlement fields are only legitimately written atomically with the typed paid/close transactions; allowing the generic patch to set them silently re-opens audit-trail gaps. The generic patch retains: state transitions to `delivering`, customer-info fields (`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), the `lineItems`/`totalAmount` revert paths, and `committedAt`/`deliveredAt` timestamps used outside the typed methods, plus the Phase 2 `lastMessagePreview`/`lastMessageAt` transitional write (which goes through `applyOperatorPatch`-equivalent set, not through this method directly).

- [ ] **Step B.3.1: Add the failing tests**

Append to `project_repo_test.dart`:

```dart
  group('applyOperatorPatch runtime guards', () {
    Future<String> seedAt(String state, {int rec = 0, int total = 1000}) async {
      final ref = projectsCol.doc();
      await ref.set({
        'projectId': ref.id,
        'shopId': shopId,
        'customerId': 'u',
        'customerUid': 'u',
        'state': state,
        'totalAmount': total,
        'amountReceivedByShop': rec,
        'lineItems': <Map<String, dynamic>>[],
        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
      });
      return ref.id;
    }

    test('rejects state=paid via generic operator patch (use typed method)',
        () async {
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(state: ProjectState.paid),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code, 'code', 'use-typed-method',
        )),
      );
    });

    test('rejects state=closed via generic operator patch', () async {
      final id = await seedAt('paid', rec: 1000);
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(state: ProjectState.closed),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code, 'code', 'use-typed-method',
        )),
      );
    });

    test('rejects amountReceivedByShop write via generic operator patch',
        () async {
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(amountReceivedByShop: 1000),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code, 'code', 'use-typed-method',
        )),
      );
    });

    test('rejects paidAt write via generic operator patch', () async {
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          ProjectOperatorPatch(paidAt: DateTime(2026, 4, 30)),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code, 'code', 'use-typed-method',
        )),
      );
    });

    test('rejects closedAt write via generic operator patch', () async {
      final id = await seedAt('paid', rec: 1000);
      expect(
        () => repo.applyOperatorPatch(
          id,
          ProjectOperatorPatch(closedAt: DateTime(2026, 4, 30)),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code, 'code', 'use-typed-method',
        )),
      );
    });

    test('rejects paymentMethod write via generic operator patch', () async {
      final id = await seedAt('committed');
      expect(
        () => repo.applyOperatorPatch(
          id,
          const ProjectOperatorPatch(paymentMethod: 'cash'),
        ),
        throwsA(isA<ProjectRepoException>().having(
          (e) => e.code, 'code', 'use-typed-method',
        )),
      );
    });

    test('allows state=delivering via generic operator patch (no guard)',
        () async {
      final id = await seedAt('paid', rec: 1000);
      await repo.applyOperatorPatch(
        id,
        const ProjectOperatorPatch(state: ProjectState.delivering),
      );
      final data = (await projectsCol.doc(id).get()).data()!;
      expect(data['state'], 'delivering');
    });

    test('allows customer-info fields via generic operator patch (no guard)',
        () async {
      final id = await seedAt('committed');
      await repo.applyOperatorPatch(
        id,
        const ProjectOperatorPatch(customerDisplayName: 'Sunita ji'),
      );
      final data = (await projectsCol.doc(id).get()).data()!;
      expect(data['customerDisplayName'], 'Sunita ji');
    });
  });
```

- [ ] **Step B.3.2: Run, confirm RED**

Expected: all five "rejects" tests FAIL because the generic patch currently allows the writes.

- [ ] **Step B.3.3: Add the runtime guard**

Edit `packages/lib_core/lib/src/repositories/project_repo.dart` `applyOperatorPatch` (line 128). Add at the very top of the method body, before the empty-map check:

```dart
  Future<void> applyOperatorPatch(
    String projectId,
    ProjectOperatorPatch patch,
  ) async {
    // Phase 3: state-transitions to `paid` and `closed` must go through the
    // typed transactional patches that enforce Triple Zero atomically. The
    // generic patch is for non-money state moves (e.g. paid → delivering),
    // customer-info fields, the revert path, and the Phase 2 transitional
    // last-message-preview write.
    if (patch.state == ProjectState.paid ||
        patch.state == ProjectState.closed) {
      throw ProjectRepoException(
        'use-typed-method',
        'state=${patch.state!.name} requires '
            'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
      );
    }
    // Phase 3: settlement fields can only be written atomically by the typed
    // mark-paid / close transactions. Catching them here closes the
    // attack vector where a generic patch silently sets paidAt or
    // amountReceivedByShop without the matching state move + Triple Zero
    // re-check. The typed methods build their Firestore maps directly via
    // txn.set(...), so they bypass this guard by construction.
    if (patch.amountReceivedByShop != null ||
        patch.paidAt != null ||
        patch.closedAt != null ||
        patch.paymentMethod != null) {
      throw const ProjectRepoException(
        'use-typed-method',
        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
            'paymentMethod) require applyOperatorMarkPaidPatch / '
            'applyOperatorClosePatch',
      );
    }
    final map = patch.toFirestoreMap();
    if (map.isEmpty) {
      _log.fine(
          'applyOperatorPatch(projectId=$projectId) with empty patch — skipping');
      return;
    }
    // ... rest unchanged
```

> **Implementer note on the revert path:** `ProjectOperatorRevertPatch` (`project_patch.dart:269`) writes `amountReceivedByShop: 0`, `paidAt: null`, `closedAt: null` as part of resetting a project to draft. Today there is no `applyOperatorRevertPatch` repo method; the revert flow is on the deferred backlog. If/when it ships, it must use a dedicated typed method (mirroring mark-paid / close) — NOT route through `applyOperatorPatch` — exactly because of this guard. Document this with an inline comment in `project_patch.dart` so the future implementer of revert sees the constraint.

- [ ] **Step B.3.4: Run, confirm GREEN**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart --name "applyOperatorPatch runtime guards"`

- [ ] **Step B.3.5: Commit**

```bash
git add packages/lib_core/lib/src/repositories/project_repo.dart \
        packages/lib_core/test/repositories/project_repo_test.dart
git commit -m "feat(phase3-B3): runtime guard on applyOperatorPatch — state + settlement fields

Defense-in-depth: generic patch rejects state=paid/closed AND any direct
write of amountReceivedByShop, paidAt, closedAt, or paymentMethod. These
must go through the typed mark-paid / close transactions so the Triple
Zero invariant holds atomically with the state move."
```

---

## Task C: Wire app controllers to the new patches

**Files:**
- Modify: `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart`
- (Customer-side payment_controller.dart needs no change — it already calls `applyCustomerPaymentPatch` and `applyCustomerCodPatch`, which now have new semantics. UI copy/state strings change separately in Task G.)

### C.1 — Switch `_confirmMarkPaid` to typed patch

- [ ] **Step C.1.1: Edit the dialog action**

In `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` lines 759-783 (`_confirmMarkPaid`), replace the `applyOperatorPatch` call:

```dart
              try {
                final shopId = ref.read(shopIdProviderProvider).shopId;
                final projectRepo = ProjectRepo(
                  firestore: FirebaseFirestore.instance,
                  shopIdProvider: ShopIdProvider(shopId),
                );
                // Phase 3: typed mark-paid patch atomically sets state, paidAt,
                // amountReceivedByShop, and paymentMethod.
                await projectRepo.applyOperatorMarkPaidPatch(
                  project.projectId,
                  ProjectOperatorMarkPaidPatch(
                    paymentMethod: project.paymentMethod ?? 'cash',
                  ),
                );
```

The `paymentMethod ?? 'cash'` default reflects: if the customer had self-tagged COD/UPI/bank_transfer the field already exists; if not, the operator marking paid defaults to `cash`. (A future iteration could surface a method picker — out of scope.)

### C.2 — Switch `_confirmDelivery` close to typed patch

- [ ] **Step C.2.1: Edit the dialog action**

In `_confirmDelivery` lines 832-846, replace:

```dart
              try {
                final shopId = ref.read(shopIdProviderProvider).shopId;
                final projectRepo = ProjectRepo(
                  firestore: FirebaseFirestore.instance,
                  shopIdProvider: ShopIdProvider(shopId),
                );
                // Phase 3: typed close patch re-asserts Triple Zero
                // transactionally and back-fills deliveredAt if needed.
                await projectRepo.applyOperatorClosePatch(
                  project.projectId,
                  const ProjectOperatorClosePatch(),
                );
```

### C.3 — Visibility cleanup: "Mark Delivered" excludes `committed`

- [ ] **Step C.3.1: Tighten the visibility predicate**

Lines 582-585: replace

```dart
        if (project.state == ProjectState.paid ||
            project.state == ProjectState.committed ||
            project.state == ProjectState.delivering)
```

with

```dart
        // Phase 3: the operator can only close a paid (or delivering) project.
        // For COD, the operator first runs Mark Paid, then Mark Delivered.
        if (project.state == ProjectState.paid ||
            project.state == ProjectState.delivering)
```

### C.4 — Smoke-test the wiring locally

- [ ] **Step C.4.1: Run flutter analyze**

Run: `cd apps/shopkeeper_app && flutter analyze`

Expected: zero errors. (Warnings about unused imports if `ProjectOperatorPatch` is no longer needed elsewhere are fine — clean them.)

- [ ] **Step C.4.2: Run shopkeeper widget tests if any cover this path**

Run: `cd apps/shopkeeper_app && flutter test`

Expected: existing tests pass; if a test covered the old generic-patch path, update it to expect the typed patch.

- [ ] **Step C.4.3: Commit**

```bash
git add apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart
git commit -m "feat(phase3-C): shopkeeper detail screen uses typed payment patches

Mark Paid → applyOperatorMarkPaidPatch.
Mark Delivered (close) → applyOperatorClosePatch.
Visibility: committed projects no longer show Mark Delivered."
```

---

## Task D: Tighten firestore.rules

**Files:**
- Modify: `firestore.rules`

### D.1 — Reduce customer same-state allowlist + add COD same-state branch

- [ ] **Step D.1.1: Edit lines 437-454**

Replace the same-state customer field allowlist with three explicit sub-branches: general metadata (no money/VPA), draft-only commerce, and a dedicated COD same-state write. `customerVpa` is dropped from the general metadata allowlist — it is only writable as part of the UPI claim transition (see D.2). `paymentMethod` is allowed same-state ONLY when the value is `cod` and the project is in `committed` (no other same-state paymentMethod write is permitted from the customer):

```python
                           // Customer-partition fields, no state change — three sub-branches:
                           (request.resource.data.state == resource.data.state
                            && (
                              // (a) General metadata: allowed in any state.
                              //     customerVpa is NOT here — it travels with the
                              //     awaiting_verification (UPI claim) transition only.
                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                'occasion', 'unreadCountForCustomer',
                                'updatedAt', 'customerDisplayName',
                                'customerPhone'
                              ])
                              ||
                              // (b) Draft-only commerce fields: lineItems + totalAmount.
                              (resource.data.state == 'draft'
                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                    'lineItems', 'totalAmount', 'updatedAt'
                                  ]))
                              ||
                              // (c) COD same-state write: customer self-tags COD on a
                              //     committed project. Stays in committed; only the
                              //     paymentMethod field flips, and only to 'cod'.
                              //     Mirrors the Dart applyCustomerCodPatch surface.
                              (resource.data.state == 'committed'
                               && request.resource.data.paymentMethod == 'cod'
                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                    'paymentMethod', 'updatedAt'
                                  ]))
                            ))
```

Why a third branch (not just adding `paymentMethod` to the general metadata allowlist): widening the metadata allowlist would let a customer mutate `paymentMethod` on a `paid` or `closed` project, which is a settlement field once the operator confirms. Gating the field by state + value keeps the rule narrow.

(Also removes `selectedSkuIds` from any list — confirmed unused via grep.)

### D.2 — Split customer transition rule into target-specific branches

A single shared allowlist (the r2 design) is too permissive: it lets a commit transition mutate `paymentMethod` or `customerVpa`, and lets a UPI claim mutate `lineItems` or `totalAmount`, simply because all those fields appear in the union allowlist. Codex r2 review correctly flagged this. The fix: one branch per *target* state, each with its own narrow `hasOnly` allowlist that mirrors what the corresponding Dart typed patch actually writes.

The four customer-driven target states map to four branches:

| Target | Source states (via `isValidProjectStateTransition`) | `affectedKeys.hasOnly([...])` | Dart typed patch |
|---|---|---|---|
| `negotiating` | `draft`, `negotiating` (explicit, not via helper) | `state, lineItems, totalAmount, updatedAt` | `applyCustomerPriceAcceptancePatch` |
| `committed` | `draft`, `negotiating` | `state, totalAmount, customerPhone, committedAt, customerDisplayName, updatedAt` | `applyCustomerCommitPatch` |
| `awaiting_verification` | `committed` | `state, paymentMethod, customerVpa, updatedAt` (and `paymentMethod ∈ {upi, bank_transfer}`) | `applyCustomerPaymentPatch` (UPI) + `applyCustomerBankTransferPatch` |
| `cancelled` | `draft`, `negotiating`, `committed`, `awaiting_verification` | `state, updatedAt` | `applyCustomerCancelPatch` |

Notes:
- The `negotiating` branch uses an **explicit** source-state check (`resource.data.state in ['draft', 'negotiating']`) rather than the generic `isValidProjectStateTransition` helper. Reason: `applyCustomerPriceAcceptancePatch` (`project_repo.dart:426-478`) writes `state: 'negotiating'` regardless of whether the project is currently in `draft` or already in `negotiating` (subsequent re-propose). The state-machine helper does NOT permit `negotiating → negotiating`, and intentionally so — adding it globally would change the meaning of "valid transition" for every callsite that uses the helper. This branch carves out same-state negotiation as a price-acceptance-specific allowance, leaving the helper untouched.
- The `committed` branch deliberately excludes `lineItems` — the Dart commit transaction computes `totalAmount` from the server-side line items snapshot (`project_repo.dart:296-310`); the customer never sends `lineItems` on the commit write. Excluding it removes a REST-bypass vector where a customer could resubmit cheaper line items inside the commit transition.
- The `awaiting_verification` branch requires `paymentMethod ∈ {upi, bank_transfer}` (not `cod` — COD has its own same-state branch in D.1, never carries a state transition).
- The `cancelled` branch is `state, updatedAt` only — `ProjectCustomerCancelPatch.toFirestoreMap` (`project_patch.dart:80-83`) writes only `state: 'cancelled'`, plus the repo adds `updatedAt`. No audit fields are written by Dart code today; if a future patch adds `cancelReason`, this allowlist gets extended at the same time as the patch.

- [ ] **Step D.2.1: Replace lines 456-477 with the four target-specific branches**

```python
                           ||
                           // State transitions: each target gets its own branch
                           // with a narrow hasOnly allowlist that mirrors the
                           // corresponding Dart typed patch. Phase 3: customer
                           // can NEVER write paid, delivering, or closed.

                           // (1) Price acceptance — draft|negotiating → negotiating.
                           //     Mirrors applyCustomerPriceAcceptancePatch which
                           //     writes state='negotiating' from EITHER draft OR
                           //     negotiating (subsequent re-propose). Uses an
                           //     explicit source-state check rather than the
                           //     generic state-machine helper, because the helper
                           //     intentionally does not include negotiating →
                           //     negotiating (adding it globally would change
                           //     transition semantics for every other callsite).
                           (request.resource.data.state == 'negotiating'
                            && resource.data.state in ['draft', 'negotiating']
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'lineItems', 'totalAmount', 'updatedAt'
                               ]))
                           ||
                           // (2) Commit — draft|negotiating → committed.
                           //     Mirrors applyCustomerCommitPatch (which computes
                           //     totalAmount from server-side line items).
                           //     Notably excludes: lineItems (server-authoritative),
                           //     paymentMethod, customerVpa, amountReceivedByShop,
                           //     paidAt — all explicitly disallowed at commit.
                           (request.resource.data.state == 'committed'
                            && isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'totalAmount',
                                 'customerPhone', 'committedAt',
                                 'customerDisplayName', 'updatedAt'
                               ]))
                           ||
                           // (3) UPI / bank-transfer claim — committed → awaiting_verification.
                           //     Mirrors applyCustomerPaymentPatch (UPI) +
                           //     applyCustomerBankTransferPatch. Method must be
                           //     in {upi, bank_transfer}; cod has its own
                           //     same-state branch (D.1) and never carries a
                           //     state transition.
                           (request.resource.data.state == 'awaiting_verification'
                            && isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                            && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'paymentMethod', 'customerVpa', 'updatedAt'
                               ]))
                           ||
                           // (4) Cancel — anything reachable → cancelled.
                           //     Mirrors applyCustomerCancelPatch.
                           //     ProjectCustomerCancelPatch.toFirestoreMap writes
                           //     only {state: 'cancelled'}; the repo adds updatedAt.
                           //     No audit fields today; extend allowlist together
                           //     with any future cancel-reason field.
                           (request.resource.data.state == 'cancelled'
                            && isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'updatedAt'
                               ]))
```

Removed from any customer allowlist: `amountReceivedByShop`, `paidAt`, `paymentConfirmedByCustomer`, `cancelledAt`, `cancelledByRole`, `codConfirmedAt`, `bankTransferMarkedAt`. (Confirmed unused via grep.) `paymentMethod` and `customerVpa` survive only inside branch (3); `lineItems` survives only inside branch (1); `committedAt` survives only inside branch (2).

### D.3 — Extend Triple Zero check to `state == paid`

- [ ] **Step D.3.1: Edit lines 422-428**

Replace the close-state predicate:

```python
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && (
                        // Phase 3: Triple Zero invariant enforced at every
                        // money-state checkpoint, not just close.
                        !(request.resource.data.state in ['paid', 'closed'])
                        || request.resource.data.amountReceivedByShop
                             == request.resource.data.totalAmount
                      )
                      && (
```

This catches a REST client that tries to write `state: paid` without also writing `amountReceivedByShop = totalAmount`.

### D.4 — Validate the rules build

- [ ] **Step D.4.1: Run the rules unit tests against the new file**

Run: `cd tools && npm run test:rules`

Expected: most existing tests still pass. Two existing tests will FAIL under the new rules — these are intentional: the test file is updated in Task E to match the new allowlists.

- [ ] **Step D.4.2: Commit**

```bash
git add firestore.rules
git commit -m "feat(phase3-D): firestore rules — money-state hardening

- Customer cannot write state ∈ {paid, delivering, closed}
- Customer cannot mutate amountReceivedByShop or paidAt
- Triple Zero check extended to state == paid (was: only state == closed)
- Drop unused shadow fields from customer allowlist
Resolves audit findings F4, F5, F7."
```

---

## Task E: Add cross-tenant rules tests for Phase 3 constraints

**Files:**
- Modify: `tools/src/cross_tenant_integrity.test.ts`

### E.1 — Update existing seeds that pre-set `amountReceivedByShop` at commit

- [ ] **Step E.1.1: Update the `committed` seeds**

Search the test file for `state: 'committed'` seeds that set `amountReceivedByShop: 15000` — those reflect the old behavior. Update them to `amountReceivedByShop: 0` (the Phase 3 baseline). Specifically: lines 1619, 1775, 1806 already in cross_tenant_integrity.test.ts. The line 1619 seed for committed/paid/delivering uses ternary `state === 'draft' ? 0 : 15000` — change to `state === 'paid' ? 15000 : 0` (only paid has money received).

- [ ] **Step E.1.2: The `paid` seeds keep amountReceivedByShop = totalAmount**

Lines 755, 768, 786 (Triple Zero invariant tests) seed `state: 'delivering'`. The new rule fires Triple Zero on `paid` AND `closed`. The `delivering` state is OK to have any amountReceivedByShop value pre-write — only the post-write state matters. But the `assertSucceeds` for `state: 'closed'` needs the post-write amountReceivedByShop to == totalAmount, which they already enforce. No change needed.

### E.2 — Add Phase 3 describe block

- [ ] **Step E.2.1: Append to the file (after the Phase 2 operator branch describe at line 1832)**

```typescript
  // -------------------------------------------------------------------------
  // Phase 3 — payment correctness: customer cannot write state=paid/delivering/
  // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
  // require Triple Zero in same write.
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
        amountReceivedByShop: 15000, // even pre-fixed, customer is blocked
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
      // Even though awaiting_verification → paid is in the state machine,
      // the customer's allowlist now restricts target states to
      // committed/awaiting_verification/cancelled.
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
      // committed → awaiting_verification transition (which carries the
      // paymentMethod=upi value as part of the state move).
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

    test('customer COD same-state write REJECTED on paid project',
        async () => {
      // The same-state COD branch is gated on resource.data.state == 'committed'.
      // A customer who somehow reaches a paid project (operator already
      // confirmed) cannot mutate paymentMethod via the same-state branch.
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

    // ----- Phase 2 price-acceptance must still work under the new allowlist -----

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
      // The price-acceptance branch's source-state check is explicit
      // ('draft' or 'negotiating' only). A customer cannot revert a
      // committed project back to negotiating via this branch. Once the
      // project is committed, the customer's only escape paths are
      // awaiting_verification (UPI/bank claim) or cancelled.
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
      // customerVpa is no longer in the same-state general metadata allowlist.
      // The only path that writes it is the awaiting_verification transition.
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
    // Each customer transition lives in its own branch (D.2). Fields not in
    // a branch's hasOnly cannot smuggle through that transition even when the
    // attacker also writes the legitimate fields.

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
      // The awaiting_verification branch requires paymentMethod ∈ {upi, bank_transfer}.
      // COD must stay in committed via the same-state COD branch (D.1).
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
      await seedCustomerProject(shopId, 'p3-x-li', 'committed');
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
      // Mirrors the existing applyCustomerCancelPatch flow which is gated to
      // draft today by the repo (not by rule); rule allows any reachable
      // source per state-machine helper. Confirms the cancel branch's narrow
      // hasOnly is the only fence on field smuggling.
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
```

- [ ] **Step E.2.2: Run the test suite**

Run: `cd tools && npm run test:rules`

Expected: all tests pass — both pre-existing and new Phase 3.

- [ ] **Step E.2.3: Commit**

```bash
git add tools/src/cross_tenant_integrity.test.ts
git commit -m "test(phase3-E): rules tests for customer money-state restrictions

26+ new tests cover:
- customer state ∈ {paid, delivering, closed} blocked
- customer amountReceivedByShop / paidAt mutations blocked
- customer awaiting_verification → paid blocked (E5 closure)
- COD same-state branch: cod allowed, upi rejected, blocked on paid
- price-acceptance (draft → negotiating + negotiating → negotiating
  re-propose) still passes; committed → negotiating REJECTED
- customerVpa cannot be mutated same-state (committed or paid)
- branch-isolation per D.2 split:
  * commit branch rejects lineItems/paymentMethod/customerVpa
  * commit branch passes with the exact narrow allowlist
  * awaiting_verification branch rejects lineItems/totalAmount
  * awaiting_verification branch rejects paymentMethod=cod
  * cancel branch rejects lineItems/totalAmount/paymentMethod
- operator mark-paid Triple Zero gating
- legitimate customer UPI/COD claims still pass"
```

---

## Task F: Customer-side controller test + negative-compile test

**Files:**
- Create: `apps/customer_app/test/features/project/payment_controller_test.dart`
- Create: `packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_mark_paid_patch.dart`

### F.1 — payment_controller_test.dart

- [ ] **Step F.1.1: Write the test file**

```dart
// =============================================================================
// PaymentController tests — Phase 3 payment correctness.
//
// Verifies:
//   1. confirmPayment() (UPI) transitions committed → awaiting_verification
//   2. selectCod() stays in committed and sets paymentMethod
//   3. selectBankTransfer() transitions committed → awaiting_verification
//   4. None of these write amountReceivedByShop or paidAt
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';
import 'package:customer_app/features/project/payment_controller.dart';

class _FakeAuthProvider extends AuthProvider {
  // Test stubs as needed for payment_controller's auth read.
}

void main() {
  late FakeFirebaseFirestore firestore;
  late ProviderContainer container;
  const shopId = 'sunil-trading-company';

  setUp(() {
    firestore = FakeFirebaseFirestore();
    container = ProviderContainer(overrides: [
      shopIdProviderProvider.overrideWith((_) => const ShopIdProvider(shopId)),
      // Override Firestore via Riverpod if there is a provider; otherwise
      // PaymentController reads FirebaseFirestore.instance directly. In that
      // case this test exercises the repo path via a per-test direct repo
      // construction (mirror the controller's logic). Adjust to match the
      // real provider wiring once verified.
    ]);
  });

  tearDown(() => container.dispose());

  Future<String> seedCommittedProject() async {
    final ref = firestore
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc();
    await ref.set({
      'projectId': ref.id,
      'shopId': shopId,
      'customerId': 'u',
      'customerUid': 'u',
      'state': 'committed',
      'totalAmount': 18000,
      'amountReceivedByShop': 0,
      'lineItems': <Map<String, dynamic>>[],
      'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
    });
    return ref.id;
  }

  test('confirmPayment moves committed → awaiting_verification, never paid',
      () async {
    final projectId = await seedCommittedProject();
    final repo = ProjectRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(shopId),
    );
    await repo.applyCustomerPaymentPatch(
      projectId,
      const ProjectCustomerPaymentPatch(customerVpa: 'sunita@okicici'),
    );
    final data = (await firestore
            .collection('shops')
            .doc(shopId)
            .collection('projects')
            .doc(projectId)
            .get())
        .data()!;
    expect(data['state'], 'awaiting_verification');
    expect(data['paymentMethod'], 'upi');
    expect(data['amountReceivedByShop'], 0);
    expect(data['paidAt'], isNull);
  });

  test('selectCod stays in committed and sets paymentMethod=cod', () async {
    final projectId = await seedCommittedProject();
    final repo = ProjectRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(shopId),
    );
    await repo.applyCustomerCodPatch(
      projectId,
      const ProjectCustomerCodPatch(),
    );
    final data = (await firestore
            .collection('shops')
            .doc(shopId)
            .collection('projects')
            .doc(projectId)
            .get())
        .data()!;
    expect(data['state'], 'committed');
    expect(data['paymentMethod'], 'cod');
  });

  test('selectBankTransfer moves committed → awaiting_verification', () async {
    final projectId = await seedCommittedProject();
    final repo = ProjectRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(shopId),
    );
    await repo.applyCustomerBankTransferPatch(
      projectId,
      const ProjectCustomerBankTransferPatch(),
    );
    final data = (await firestore
            .collection('shops')
            .doc(shopId)
            .collection('projects')
            .doc(projectId)
            .get())
        .data()!;
    expect(data['state'], 'awaiting_verification');
    expect(data['paymentMethod'], 'bank_transfer');
  });
}
```

> **Note for the implementing agent:** verify the actual Riverpod wiring of `PaymentController` and `FirebaseFirestore` in `apps/customer_app/lib/main.dart`. If `FirebaseFirestore.instance` is used directly inside the controller (as it is today, see `payment_controller.dart:240`), drive the test through `ProjectRepo` directly as shown — that exercises the same repo path the controller uses. If a Firestore provider exists, override it on the container instead.

- [ ] **Step F.1.2: Run, confirm GREEN**

Run: `cd apps/customer_app && flutter test test/features/project/payment_controller_test.dart`

Expected: 3 PASS.

### F.2 — Negative-compile fixture (restricted import) + extend audit script

The existing fixture at `packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_patch.dart` is the canonical pattern. It uses a **deep restricted import** with `show ProjectCustomerPatch` so that `ProjectOperatorPatch` is not in scope, then keeps the forbidden constructions commented (the `show` restriction itself is the enforcement). The forbidden-construction lines are de-commented only when an engineer wants to verify the analyzer error locally; the persistent CI block lives in `tools/audit_project_patch_imports.sh`.

**Do not** import `package:lib_core/lib_core.dart` in a fails-to-compile fixture — that public-export barrel exposes every patch class and lets the forbidden construction compile cleanly.

- [ ] **Step F.2.1: Add the new fixture mirroring the existing one**

Create `packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_mark_paid_patch.dart`:

```dart
// =============================================================================
// Negative compilation test — Phase 3 partition discipline.
//
// Mirrors customer_app_constructs_operator_patch.dart. This file exists to
// PROVE that a customer-app code path cannot accidentally construct
// `ProjectOperatorMarkPaidPatch` or `ProjectOperatorClosePatch` via a
// customer-typed variable. The `show` clause on the import is the enforcement
// — neither symbol is in scope, so the commented examples below are
// `undefined_identifier` errors when un-commented.
//
// The persistent CI block on customer_app importing the operator patches
// lives in tools/audit_project_patch_imports.sh.
// =============================================================================

// ignore_for_file: unused_import, unused_local_variable
// ignore_for_file: undefined_class, undefined_identifier, uri_does_not_exist

// Deliberate: import ONLY the customer patch classes, mirroring the
// customer_app repository layer's import discipline.
import 'package:lib_core/src/models/project_patch.dart'
    show ProjectCustomerPatch, ProjectCustomerPaymentPatch,
         ProjectCustomerCodPatch, ProjectCustomerBankTransferPatch;

void expectThisFileFailsToCompile() {
  // OK — customer can construct customer-side patches.
  const okCustomer = ProjectCustomerPatch(occasion: 'shaadi');
  const okUpiClaim = ProjectCustomerPaymentPatch(customerVpa: 'sunita@okicici');
  const okCod = ProjectCustomerCodPatch();
  const okBankTransfer = ProjectCustomerBankTransferPatch();

  // The following are DELIBERATELY broken — they require the operator-only
  // patch classes to be in scope, but the `show` clause above does not
  // import them. Un-commenting either line should produce an
  // `undefined_identifier` analyzer error.
  //
  // ---- Uncomment to verify the test works:
  //
  // final illegalMarkPaid = ProjectOperatorMarkPaidPatch(paymentMethod: 'cash');
  // const illegalClose = ProjectOperatorClosePatch();
  //
  // ---- End uncomment block.
  //
  // Real CI enforcement: tools/audit_project_patch_imports.sh greps every
  // file under apps/customer_app/ for any import of ProjectOperatorPatch /
  // ProjectOperatorMarkPaidPatch / ProjectOperatorClosePatch and fails the
  // build on a hit.
}
```

- [ ] **Step F.2.2: Update the audit script**

Read `tools/audit_project_patch_imports.sh` and extend the forbidden-symbol grep for `apps/customer_app/`. The script today catches `ProjectOperatorPatch`; add `ProjectOperatorMarkPaidPatch` and `ProjectOperatorClosePatch` to the same pattern (e.g. via an alternation in the regex, or an additional grep invocation that joins results into the same exit code).

> **Implementer note:** read the script first to match its style. It may be a single grep with an extended regex like `ProjectOperatorPatch|ProjectOperatorRevertPatch` — in which case the alternation extends to `ProjectOperatorPatch|ProjectOperatorRevertPatch|ProjectOperatorMarkPaidPatch|ProjectOperatorClosePatch`. If it's separate `grep ... && exit 1` lines per symbol, mirror that style. Either is fine; consistency with the existing pattern matters more.

- [ ] **Step F.2.3: Run the audit + analyzer on the fixture**

```
bash tools/audit_project_patch_imports.sh
cd packages/lib_core && dart analyze test/fails_to_compile/ --fatal-infos --fatal-warnings
```

Expected: audit script exits 0 (no customer_app file imports the operator patches today). Analyzer finds zero errors in `test/fails_to_compile/` while the forbidden lines stay commented; un-commenting either of the two illegal lines must produce an `undefined_identifier` error — verify locally before re-committing.

- [ ] **Step F.2.4: Commit**

```bash
git add apps/customer_app/test/features/project/payment_controller_test.dart \
        packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_mark_paid_patch.dart \
        tools/audit_project_patch_imports.sh
git commit -m "test(phase3-F): customer payment controller + negative-compile guard

PaymentController repo-level tests cover UPI / COD / bank-transfer flows.
Audit script extended to block ProjectOperatorMarkPaidPatch +
ProjectOperatorClosePatch imports under apps/customer_app/."
```

---

## Task G: Hindi/English copy + UI updates for the new payment flow

**Files:**
- Modify: `packages/lib_core/lib/src/locale/strings_base.dart`
- Modify: `packages/lib_core/lib/src/locale/strings_hi.dart`
- Modify: `packages/lib_core/lib/src/locale/strings_en.dart`
- Modify: `apps/customer_app/lib/features/project/payment_controller.dart` (or the result-screen widget that consumes its state)
- Modify: `apps/shopkeeper_app/lib/features/orders/order_list_screen.dart` (or wherever the project-row badge is rendered) to surface "नकद — डिलीवरी पर" on COD-tagged committed projects

> **Owner:** Mary (Brief v1.4) signs off on copy. Sunil-bhaiya's voice should be reflected — terse, respectful, no mythic vocabulary (per project CLAUDE.md §3 forbidden list).

### G.1 — Add new string keys (proposed copy; subject to Mary signoff)

Hindi:
- `paymentClaimedAwaitingVerification`: "भुगतान की जानकारी मिली। दुकानदार जल्द ही पुष्टि करेंगे।"
- `paymentBankTransferAwaiting`: "ट्रांसफ़र की जानकारी मिली। दुकानदार जाँच कर रहे हैं।"
- `paymentCodSelectedBadge`: "नकद — डिलीवरी पर"
- `paymentCodSelectedFull`: "डिलीवरी पर नकद देंगे। दुकानदार समय पर लेकर पहुँचेंगे।"

English (parity for tests + emergency fallback):
- `paymentClaimedAwaitingVerification`: "Payment recorded. Shopkeeper will verify shortly."
- `paymentBankTransferAwaiting`: "Transfer recorded. Shopkeeper is verifying."
- `paymentCodSelectedBadge`: "COD — at delivery"
- `paymentCodSelectedFull`: "Cash at delivery. Shopkeeper will collect on arrival."

Existing strings to deprecate (search-and-remove): any "भुगतान सफल" / "Payment successful" message gated on the customer-side success screen — those wording are now untrue at the point of the customer's tap.

- [ ] **Step G.1.1: Add abstract getters in `strings_base.dart`**
- [ ] **Step G.1.2: Add Hindi values in `strings_hi.dart`**
- [ ] **Step G.1.3: Add English values in `strings_en.dart`**

### G.2 — Wire copy into the customer payment result screen

- [ ] **Step G.2.1: Update payment_controller's success state copy and the screen that renders it**

Replace any "Payment successful — paid" UI rendering in the customer payment flow with the awaiting-verification message. The `paid` stage in `PaymentFlowStage` is now reached only when the customer reads back a project that the operator has confirmed — the controller's `confirmPayment` no longer sets stage to `paid`. Update the stage enum:

```dart
enum PaymentFlowStage {
  idle,
  launching,
  awaitingReturn,
  recording,
  /// Phase 3: customer's claim is recorded; project is now in
  /// `awaiting_verification`. The shopkeeper will confirm.
  awaitingVerification,
  /// Reached only when a separate read shows operator has confirmed.
  paid,
  error,
}
```

In `confirmPayment`, change the success transition to `PaymentFlowStage.awaitingVerification`. Same for `selectBankTransfer`. For `selectCod`, transition to a new `codSelected` stage (or reuse `awaitingVerification` with a method discriminator on `paymentMethod`).

### G.3 — Shopkeeper list badge for COD-pending projects

- [ ] **Step G.3.1: Add a badge to the order/project row**

In whichever widget renders the project list (e.g. `apps/shopkeeper_app/lib/features/orders/order_list_screen.dart`), if `project.state == ProjectState.committed && project.paymentMethod == 'cod'`, render the `paymentCodSelectedBadge` chip in oxblood-secondary tone (NOT the `#7B1F1F` reserved oxblood — see project CLAUDE.md §3 reserved-color rule; use `YugmaColors.accent` or a neutral chip color).

- [ ] **Step G.3.2: Visual smoke-test**

Run the shopkeeper app against the emulator with a seeded committed+COD project and confirm the badge renders. (See project CLAUDE.md §3 5-device matrix — actual device QA happens at Phase 3 release gate, not in-task.)

### G.4 — Commit

```bash
git add packages/lib_core/lib/src/locale/ \
        apps/customer_app/lib/features/project/payment_controller.dart \
        apps/shopkeeper_app/lib/features/orders/
git commit -m "feat(phase3-G): copy + UI for awaiting-verification + COD-pending

Customer success screen no longer claims 'paid' on tap; it reflects
'shopkeeper will verify'. COD-tagged committed projects show 'नकद —
डिलीवरी पर' badge in operator list. Subject to Mary signoff."
```

---

## Task H: Update synthetic shop_0 seeder + migration sweep

**Files:**
- Modify: `tools/src/seed_synthetic_shop_0.ts`

### H.1 — Align seeder with new commit semantics

- [ ] **Step H.1.1: Inspect the seeder for hardcoded `amountReceivedByShop` at commit/post-commit states**

Current state (per audit): seeder sets `amountReceivedByShop: 0` for draft projects (correct under Phase 3). Search for any seed entries with `state: 'committed'` and `amountReceivedByShop: <totalAmount>`. If found, change to 0 to match the new post-Phase-3 expectation. (Verified at line 194 — currently correct.)

- [ ] **Step H.1.2: Run the seeder dry-run to confirm clean fit**

Run: `cd tools && npm run seed:shop0:dry-run` (or whichever command exists; check package.json).

Expected: no errors; all seeded projects pass the cross-tenant integrity test.

- [ ] **Step H.1.3: Commit if any change made (skip if no-op)**

```bash
git add tools/src/seed_synthetic_shop_0.ts
git commit -m "chore(phase3-H): synthetic seeder aligned with new commit semantics"
```

---

## Final verification gate

- [ ] **Step Z.1: Full Dart test suite**

Run: `cd packages/lib_core && flutter test` — all tests pass.

- [ ] **Step Z.2: Customer + shopkeeper app analysis + tests**

```
cd apps/customer_app && flutter analyze && flutter test
cd apps/shopkeeper_app && flutter analyze && flutter test
```

Expected: all green.

- [ ] **Step Z.3: Rules emulator suite**

Run: `cd tools && npm run test:rules` — all green.

- [ ] **Step Z.4: Cross-tenant integrity Dart shape test**

Run: `cd packages/lib_core && flutter test test/cross_tenant_integrity_test.dart` — all green.

- [ ] **Step Z.5: Audit script**

Run: `bash tools/audit_project_patch_imports.sh` — exit 0.

- [ ] **Step Z.6: Codex CLI review gate**

Run: `/codex-review-gate` (or the project's invocation) on the branch. Must pass before merge — non-negotiable per agency CLAUDE.md.

- [ ] **Step Z.7: Manual emulator smoke test of the customer flow**

Boot the customer app against the Firebase emulator with a seeded committed project. Walk through:

1. UPI tap → expect "shopkeeper will verify" copy. Project doc shows `state: awaiting_verification, paymentMethod: upi, amountReceivedByShop: 0`.
2. COD tap → expect "नकद — डिलीवरी पर" copy. Project doc shows `state: committed, paymentMethod: cod, amountReceivedByShop: 0`.
3. Bank transfer tap → expect "shopkeeper is verifying" copy. Project doc shows `state: awaiting_verification, paymentMethod: bank_transfer`.

Then on the shopkeeper app:

4. For the awaiting_verification project, tap "भुगतान मिला" → project becomes `state: paid, amountReceivedByShop: totalAmount, paidAt: <ts>, paymentMethod: upi`.
5. For the COD-committed project, tap "भुगतान मिला" → same transition with `paymentMethod: cod`.
6. Tap "Mark Delivered" → close transaction passes Triple Zero, project becomes `closed`.

If any step shows a permission-denied or invariant-violation error, the implementation needs another pass.

- [ ] **Step Z.8: Open the PR, attach the Codex review report**

PR title: `Phase 3: payment correctness + money-state hardening`

PR body must include:
- Audit findings (F1–F8) and how each is closed
- The state machine diagram delta (committed → awaiting_verification, COD does not advance)
- The 11+ new rules tests + 6+ new repo tests as a ✅ checklist
- Codex review summary

---

## Self-review against Phase 3 spec

| Spec line item | Coverage |
|---|---|
| Audit customer payment flows: UPI/manual "I paid", COD, bank transfer, shopkeeper mark-paid, delivery/close | Audit findings table (F1–F8) covers all five paths |
| Verify customer-controlled paths can move project to paid/closed without operator verification | F2 (UPI), F3 (COD via delivering), F4/F5 (REST bypass) all flagged |
| customer UPI/bank transfer → awaiting_verification, not paid, unless verified PSP/server proof | Tasks A.2 + D.2 enforce; PSP path documented as out-of-scope but reachable via future `applySystemPatch` |
| COD should not imply paid until operator confirms cash received | Task A.3 + C.3 + G.3 |
| closed requires `amountReceivedByShop == totalAmount` | Task B.2 (repo) + Task D.3 (rule) — both layers |
| customer cannot mutate `amountReceivedByShop` | Task D.1 + D.2 (rule allowlist) + Task E.2 (test) |
| operator payment updates are typed and state-gated | Task B.1 (mark-paid) + B.2 (close) + B.3 (runtime guard covers state + settlement fields) + C.1 + C.2 (callsites) |
| Repo transaction tests | Task A test updates + B.1/B.2/B.3 new tests (B.3 covers paid/closed/amountReceivedByShop/paidAt/closedAt/paymentMethod) |
| Firestore rules tests | Task E.2 new describe (26+ tests including COD branch, price-acceptance with explicit source-state check, customerVpa scoping, branch-isolation per the D.2 split, and the committed → negotiating rejection) |
| App controller tests | Task F.1 |
| Phase 2 accepted behavior unchanged | No direct project writes added; price-acceptance flow preserved (D.2 keeps `negotiating` target + lineItems/totalAmount); lastMessagePreview write left untouched (D9) |
| Plan saved to `docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md` | This file |
| Stop for Codex review before implementation | The plan ends here. Implementation does not begin until Codex review feedback is incorporated. |

---

## Hand-off

This plan is **revision r4 — ready for the fourth Codex CLI review**. Revision history:

**r1 → r2 (Codex pass 1):** 6 blockers resolved — COD rules contradiction, missing `negotiating` target, customerVpa over-scoped, narrow runtime guard, broken negative-compile import, files-table wording.

**r2 → r3 (Codex pass 2):** 1 blocker — D.2 shared transition allowlist let fields smuggle across branches. Resolved by splitting D.2 into four target-specific branches.

**r3 → r4 (Codex pass 3):** 1 blocker — the price-acceptance branch's source-state check used `isValidProjectStateTransition()`, which intentionally does not list `negotiating → negotiating`. `applyCustomerPriceAcceptancePatch` writes `state: 'negotiating'` from EITHER `draft` OR `negotiating` (the same-state re-propose path), so the rule would have rejected the legitimate re-propose. Resolved:

| # | r4 fix | Resolved by |
|---|---|---|
| 1 | Price-acceptance branch uses an explicit `resource.data.state in ['draft', 'negotiating']` source-state check instead of the global state-machine helper. The global helper is left untouched — adding `negotiating → negotiating` there would change transition semantics for every callsite. | D.2 sub-branch (1) |
| 2 | New negative test: `committed → negotiating` is REJECTED. Confirms the explicit source-state list is the only fence. | E.2 |

Test counts: branch-isolation tests now 12 (was 11), total Phase 3 rules suite ≥ 26.

The COD same-state branch (D.1), the four D.2 target branches structurally, and every other r3 decision are unchanged.

Per project CLAUDE.md §1 + agency CLAUDE.md, Codex is the authoritative cross-model gate. Do not begin Task A until Codex has reviewed this revised plan and any issues are resolved.

Run: `/codex-review-gate docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`

When Codex review is green, execution options:

1. **Subagent-Driven (recommended for Tier A)** — `superpowers:subagent-driven-development`, fresh subagent per task, two-stage review.
2. **Inline Execution** — `superpowers:executing-plans`, batch execution with checkpoints.

Either way, every task ends with a commit, and Codex re-review is mandatory before the merge / push.
