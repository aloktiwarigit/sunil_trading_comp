# Phase 4: Post-Phase-3 Cleanup Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.
>
> **Ceremony tier:** B (default — internal naming, doc sweep, DI provider extraction). Tier A escalation only if the widget test refactor turns up cross-cutting Riverpod scope changes; flag in PR if so. Codex review mandatory regardless.

**Goal:** Close the three Phase 3 follow-up gaps captured in [issue #2](https://github.com/aloktiwarigit/sunil_trading_comp/issues/2) — stale `amountReceivedByShop` docs, misleading `PaymentFlowStage.paid` enum value, and the predicate-only shopkeeper visibility test that should exercise the real button → callback → repo path.

**Architecture:** Three independent gap fixes, each with a clear blast-radius boundary. Gap 1 is docs-only (zero behaviour change). Gap 2 is an internal customer_app rename — `paid → submitted` — keeping a deprecated alias for one release for in-flight branches. Gap 3 introduces two new lib_core Riverpod providers (`firestoreProvider`, `projectRepoProvider`) and refactors `project_detail_screen.dart` to consume them, so a real `ProjectDetailScreen` widget test can drive the awaiting_verification → mark-paid path against `FakeFirebaseFirestore`. The 20 other shopkeeper_app files that read `FirebaseFirestore.instance` directly are deliberately NOT touched (YAGNI — Phase 4 only refactors what the widget test needs).

**Tech Stack:** Dart 3 / Flutter 3 · Freezed 3 · Riverpod 3 · `fake_cloud_firestore` (already a dev dep in customer_app + lib_core after Phase 3) · `@firebase/rules-unit-testing` v4 · Markdown.

---

## Gap inventory — the spec

Each row is a Phase 3 follow-up that landed in [issue #2](https://github.com/aloktiwarigit/sunil_trading_comp/issues/2). The columns are exactly what the user asked for: tests, rules/code changes, verification gates, rollback risk.

| # | Gap | Tests | Rules / code changes | Verification gate | Rollback risk |
|---|---|---|---|---|---|
| **G1** | Stale `amountReceivedByShop` / "Triple Zero at commit" prose in canonical docs | None (docs-only). Add a CI grep guard that fails on the legacy phrase `amountReceivedByShop = totalAmount` outside historical artifacts. | No rule changes. No production code changes. Edit `docs/architecture-source-of-truth.md` (primary), `_bmad-output/planning-artifacts/solution-architecture.md` and `prd.md` spot-fixes (secondary). Add `tools/audit_phase3_doc_drift.sh`. | Grep guard exits 0 against canonical docs; existing test suites untouched and green. | **Zero.** Pure prose. Worst case: a phrase reading inaccurately for one release; revert is `git revert` of the doc commit. |
| **G2** | `PaymentFlowStage.paid` set on UPI/COD/bank-transfer flows that don't actually move the project to `paid` | Update `apps/customer_app/test/features/project/payment_controller_test.dart` to assert the new stage; existing 3 tests are sufficient. New: rename-aware test asserting the deprecated `paid` constant still resolves (one-release alias). | Rename enum value `paid → submitted` in `apps/customer_app/lib/features/project/payment_controller.dart:35`. Update 3 controller callsites (`payment_controller.dart:183, 224, 269`). Update 1 screen switch arm (`payment_screen.dart:67`). Add a `@Deprecated` static getter `PaymentFlowStage.paid => PaymentFlowStage.submitted` for one release. | `flutter analyze apps/customer_app/lib` → 0 errors. `flutter test` in customer_app → all pass. Hot-reload smoke test through emulator: UPI tap, COD tap, bank-transfer tap each show the right copy. | **Low.** Internal `customer_app` enum, no Firestore schema, no rule, no inter-app contract. Deprecated alias keeps any in-flight branch compiling. Revert is one commit. |
| **G3** | Predicate-only shopkeeper visibility test does not exercise the real button → callback → repo path | New widget test `apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart`. Pumps `ProjectDetailScreen('p1')` inside `ProviderScope` with `firestoreProvider` overridden to a `FakeFirebaseFirestore` seeded with a `state: 'awaiting_verification', paymentMethod: 'upi'` project. Taps "भुगतान मिला". Reads back the doc and asserts `state == 'paid'`, `amountReceivedByShop == totalAmount`, `paymentMethod == 'upi'`, `paidAt != null`. | New: `firestoreProvider` and `projectRepoProvider` in `packages/lib_core/lib/src/firestore_provider.dart` (new file). Refactor in `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart`: 3 stream-provider Firestore reads (lines 50, 77, 100) AND exactly 3 inline `ProjectRepo(firestore: FirebaseFirestore.instance, ...)` constructions: `_confirmStartDelivery` (~line 724), `_confirmMarkPaid` (~line 792), `_confirmDelivery` (~line 867). The `_showRecordPaymentDialog` callback (~line 1066) constructs a `UdhaarLedgerRepo` and the `_MemoryEditSheet` (~line 1401) constructs a `CustomerMemoryRepo` — both **stay untouched** in Phase 4 (out of scope). 20 other files in shopkeeper_app are also out of scope. | `flutter analyze apps/shopkeeper_app/lib` → 0 errors. `flutter test` in shopkeeper_app → all pass, including the new widget test. Manual smoke: seed an awaiting_verification project in the emulator, tap "भुगतान मिला" in shopkeeper_app, observe project advances to `paid` via the same path. | **Low–Medium.** Provider extraction touches one screen but the providers default to `FirebaseFirestore.instance` and `ProjectRepo(firestore: …, shopIdProvider: …)` so production behaviour is identical. Revert is one commit per task. |

**Out of scope (deferred to Phase 4.5 or later):**
- The 20 other `FirebaseFirestore.instance` callsites in shopkeeper_app — sweep when their next refactor lands.
- Phase 3 D.9 deferrals (lastMessagePreview Cloud Function migration; PSP webhook for verified UPI; typed `applyOperatorRevertPatch`). These remain on the Phase 3 plan's "Out of scope" section and are tracked as future phases — NOT Phase 4.
- Cleanup of historical artifacts (`docs/reviews/codex-*.md`, `_bmad-output/.../session-handoff-*.md`, `docs/superpowers/plans/2026-04-30-*.md`). These are point-in-time records and must NOT be retroactively edited.

---

## Design Decisions (lock before implementation)

### D1. Gap 2 — rename, not split

`paid` is renamed to `submitted` everywhere it appears in `customer_app`. **Rejected alternative:** keeping `paid` for a future PSP webhook path and adding `submitted` alongside. YAGNI — there is no PSP webhook today, the customer-side controller will never reach a real `paid` state without a server-driven write, and a PSP path (when it exists) is server-driven and won't even use this enum. Single name, minimal surface area.

A **`@Deprecated` static getter inside the enum body** keeps `PaymentFlowStage.paid` callsites compiling for exactly one release. Dart 3's enhanced-enum form allows the values list to end with a semicolon followed by member declarations:

```dart
enum PaymentFlowStage {
  idle, launching, awaitingReturn, recording, submitted, error;

  @Deprecated('Renamed to PaymentFlowStage.submitted in Phase 4. '
      'Will be removed in Phase 5.')
  static PaymentFlowStage get paid => PaymentFlowStage.submitted;
}
```

This is the only deprecation idiom used. **Rejected alternatives** (do not reintroduce):
- Top-level `const PaymentFlowStagePaid = PaymentFlowStage.submitted;` — changes the call shape (`PaymentFlowStagePaid` vs `PaymentFlowStage.paid`), so in-flight branches still break.
- Extension on `PaymentFlowStage` — Dart extensions cannot define new static members reachable as `PaymentFlowStage.paid`.
- Skipping the alias entirely and doing an atomic rename — only safe if `grep` confirms zero `PaymentFlowStage.paid` references outside the three callsites this PR rewrites; even then, the static getter is cheap insurance for an unmerged branch.

The deprecation removal is tracked as a Phase 5 follow-up in the plan's hand-off, not in Phase 4 itself.

### D2. Gap 3 — provider scope is exactly what the widget test needs, no more

`packages/lib_core/lib/src/firestore_provider.dart` exposes:
- `firestoreProvider` — `Provider<FirebaseFirestore>` returning `FirebaseFirestore.instance` by default. Override in tests.
- `projectRepoProvider` — `Provider<ProjectRepo>` reading `firestoreProvider` and `shopIdProviderProvider`. Override in tests if the test wants a fake repo; in practice, overriding `firestoreProvider` to a fake firestore is enough for almost every test.

The Phase 3-era inline `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ShopIdProvider(shopId))` construction inside `project_detail_screen.dart` is replaced with `ref.read(projectRepoProvider)` at exactly **three** callsites: `_confirmStartDelivery`, `_confirmMarkPaid`, `_confirmDelivery`. The `_showRecordPaymentDialog` callback (which constructs a `UdhaarLedgerRepo`, not a `ProjectRepo`) and the `_MemoryEditSheet` (`CustomerMemoryRepo`) are intentionally untouched — Phase 4 only refactors the `ProjectRepo` path. The 20 other shopkeeper_app files also keep their inline constructions until their own next refactor — Phase 4 explicitly does NOT do a global sweep.

The 3 stream providers in `project_detail_screen.dart` (`projectDetailProvider`, `chatPreviewProvider`, `customerMemoryProvider`) now read `ref.watch(firestoreProvider)` instead of `FirebaseFirestore.instance`. This is the minimal surface area change that lets the widget test override the firestore once and have all three streams + the typed-patch write all see the same fake.

### D3. Gap 1 — what counts as "canonical" for the sweep

In scope:
- `docs/architecture-source-of-truth.md` (primary single doc per project CLAUDE.md §1)
- `_bmad-output/planning-artifacts/solution-architecture.md` (the SAD)
- `_bmad-output/planning-artifacts/prd.md` (PRD §C3.4 AC #4 + §C3.5 AC #8 wording)

Out of scope (intentional — these are point-in-time records):
- `docs/reviews/codex-*.md` — past Codex review reports
- `docs/superpowers/plans/2026-04-30-*.md` — Phase 3's plan as authored
- `_bmad-output/planning-artifacts/session-handoff-*.md` — sprint snapshots
- `_bmad-output/planning-artifacts/party-mode-*.md`, `product-brief-elicitation-*.md`, etc. — historical synthesis docs
- `.remember/*.md` — internal session memory
- `CLAUDE.md` files — agency / project / user instructions are already correct

### D4. Gap 1 — CI guard is a precise regex grep, not a doc linter

`tools/audit_phase3_doc_drift.sh` runs `grep -En` (extended regex) against the in-scope canonical docs only and fails on any of these four explicit patterns:

| # | Regex | What it catches |
|---|---|---|
| 1 | `ProjectCustomerCommitPatch.*amountReceivedByShop\s*=?\s*totalAmount` | Prose like "the customer commit patch sets `amountReceivedByShop = totalAmount`" — directly contradicts Phase 3 audit finding F1 |
| 2 | `Triple Zero invariant set client-side` | Pre-Phase-3 SAD framing that the customer side enforces the invariant |
| 3 | `Triple Zero set:.*amountReceivedByShop\s*=\s*totalAmount` | The existing stale line in the state-diagram annotation: `note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)` |
| 4 | `amountReceivedByShop set at commit` | Catches alternative phrasings of (1) without the type name |

**Deliberately NOT banned:** the bare phrase `amountReceivedByShop = totalAmount`. Operator-mark-paid prose, the Phase 3 patch footnote, and the close-state Triple Zero rule passage all legitimately describe that assignment — banning it broadly would force false workarounds. The patterns above bind the assignment to its illegitimate *contexts* (the commit patch, the client-side framing, the state diagram).

The script ignores the historical-artifacts paths listed in D3. Wired into CI via the existing audit-script workflow (mirror `tools/audit_project_patch_imports.sh`'s shape).

### D5. Order of execution

G1 first (docs + CI guard, smallest blast radius). G2 second (rename, mostly mechanical). G3 last (the widget test refactor — biggest surface area, but well-isolated to one screen).

---

## File Structure

| File | Status | Responsibility |
|---|---|---|
| `tools/audit_phase3_doc_drift.sh` | **Create** | CI grep guard against legacy "Triple Zero at commit" phrasing in canonical docs |
| `docs/architecture-source-of-truth.md` | Modify (multiple sections — see G1 task) | Update lines 50, 521, 673, 805–806, 993, 1153 to reflect the Phase 3 contract: amountReceivedByShop set in `applyOperatorMarkPaidPatch`; Triple Zero asserted at any transition into paid OR closed |
| `_bmad-output/planning-artifacts/solution-architecture.md` | Modify (line ~876 + a new §9 patch note) | Patch the example seed annotation; add a Phase 3 cross-reference note on `amountReceivedByShop` |
| `_bmad-output/planning-artifacts/prd.md` | Modify (lines around C3.4 AC #4 + C3.5 AC #8) | Update wording — C3.4 AC #4 "amountReceivedByShop set at commit" no longer holds; C3.5 AC #8 now covers awaiting_verification claim |
| `apps/customer_app/lib/features/project/payment_controller.dart` | Modify (line 35–58 + lines 183, 224, 269) | Rename `PaymentFlowStage.paid → submitted`; add deprecated alias |
| `apps/customer_app/lib/features/project/payment_screen.dart` | Modify (line 67 + helper at line 403) | Update switch arm to match new enum value name |
| `apps/customer_app/test/features/project/payment_controller_test.dart` | Modify | Update existing test references; add deprecation-alias test |
| `packages/lib_core/lib/src/firestore_provider.dart` | **Create** | `firestoreProvider` (Provider\<FirebaseFirestore\>) + `projectRepoProvider` (Provider\<ProjectRepo\>) |
| `packages/lib_core/lib/lib_core.dart` | Modify (export line) | Re-export `firestore_provider.dart` |
| `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` | Modify (3 stream providers at lines 50, 77, 100; **exactly 3** `ProjectRepo` callsites at lines 724, 792, 867 — `_confirmStartDelivery`, `_confirmMarkPaid`, `_confirmDelivery`) | Stream providers read `ref.watch(firestoreProvider)`; the 3 inline `ProjectRepo(...)` constructions replaced with `ref.read(projectRepoProvider)`. `_showRecordPaymentDialog` (UdhaarLedgerRepo, ~line 1066) and `_MemoryEditSheet` (CustomerMemoryRepo, ~line 1401) are **out of scope** and remain unchanged. |
| `apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart` | **Create** | Widget test pumping `ProjectDetailScreen` with overridden `firestoreProvider` + seeded awaiting_verification project; taps "भुगतान मिला"; verifies repo write |

---

## Pre-flight: confirm green baseline

- [ ] **Step 0.1: lib_core repo tests are green**

Run: `cd packages/lib_core && flutter test test/repositories/project_repo_test.dart`

Expected: all 40 tests PASS (Phase 3 baseline).

- [ ] **Step 0.2: customer_app + shopkeeper_app suites green**

Run (in parallel):
- `cd apps/customer_app && flutter test`
- `cd apps/shopkeeper_app && flutter test`

Expected: customer 29 PASS, shopkeeper 73 PASS (Phase 3 + r5 baseline).

- [ ] **Step 0.3: rules emulator suite green**

Boot emulator: `firebase emulators:start --only firestore,storage --project demo-yugma-rules-test`
Run: `cd tools && npx jest --config jest.config.js --testPathPattern="cross_tenant_integrity"`

Expected: 152 PASS.

- [ ] **Step 0.4: import audit green**

Run: `bash tools/audit_project_patch_imports.sh`

Expected: `✓ project_patch import audit PASSED`.

---

## Task G1: Doc sweep + CI guard

**Files:**
- Create: `tools/audit_phase3_doc_drift.sh`
- Modify: `docs/architecture-source-of-truth.md` (multiple line edits)
- Modify: `_bmad-output/planning-artifacts/solution-architecture.md` (one line edit + footnote)
- Modify: `_bmad-output/planning-artifacts/prd.md` (C3.4 AC #4 + C3.5 AC #8 wording)

### G1.1 — Create the CI grep guard FIRST (so it can verify the doc fixes after)

- [ ] **Step G1.1.1: Write the audit script**

Create `tools/audit_phase3_doc_drift.sh`:

```bash
#!/usr/bin/env bash
# =============================================================================
# audit_phase3_doc_drift.sh — Phase 4 doc-drift guard.
#
# Verifies that the Phase 3 contract (amountReceivedByShop set inside
# applyOperatorMarkPaidPatch, Triple Zero asserted at paid OR closed) is not
# contradicted in the canonical docs. Historical artifacts are intentionally
# excluded.
#
# Patterns are precise extended regexes — they catch the illegitimate
# *contexts* (commit patch, client-side framing, state diagram) without
# banning the bare assignment `amountReceivedByShop = totalAmount` (which
# legitimately appears in operator-mark-paid and close prose).
#
# Wired into CI via .github/workflows/ci-cross-tenant-test.yml (mirror
# audit_project_patch_imports.sh shape).
#
# Exit 0 on pass, exit 1 on any drift. Run from repo root.
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Canonical docs (in scope). Historical artifacts (docs/reviews/, session
# handoffs, party-mode synthesis, plans, .remember, CLAUDE.md) are out of
# scope by design — see Phase 4 plan §D3.
CANONICAL_DOCS=(
  "$REPO_ROOT/docs/architecture-source-of-truth.md"
  "$REPO_ROOT/_bmad-output/planning-artifacts/solution-architecture.md"
  "$REPO_ROOT/_bmad-output/planning-artifacts/prd.md"
)

# Forbidden regex patterns. Each binds the "amountReceivedByShop set at
# commit / client-side" claim to a specific illegitimate context. The bare
# phrase `amountReceivedByShop = totalAmount` is intentionally NOT banned —
# operator-mark-paid prose and Phase 3 patch notes legitimately use it.
# See Phase 4 plan §D4 for the full rationale.
FORBIDDEN_PATTERNS=(
  # Prose: "the customer commit patch sets amountReceivedByShop = totalAmount"
  'ProjectCustomerCommitPatch.*amountReceivedByShop[[:space:]]*=?[[:space:]]*totalAmount'
  # Pre-Phase-3 SAD framing
  'Triple Zero invariant set client-side'
  # State-diagram annotation: `Triple Zero set: ... amountReceivedByShop = totalAmount`
  'Triple Zero set:.*amountReceivedByShop[[:space:]]*=[[:space:]]*totalAmount'
  # Alternative phrasings without the type name
  'amountReceivedByShop set at commit'
)

FAIL=0

for doc in "${CANONICAL_DOCS[@]}"; do
  if [ ! -f "$doc" ]; then
    echo "❌ canonical doc missing: $doc"
    FAIL=1
    continue
  fi

  for pattern in "${FORBIDDEN_PATTERNS[@]}"; do
    # grep -E: extended regex; -n: line numbers; --color=never: stable in CI;
    # || true so an empty match doesn't trip set -e before we inspect it.
    matches=$(grep -En --color=never "$pattern" "$doc" || true)
    if [ -n "$matches" ]; then
      echo "❌ FORBIDDEN pattern in $doc:"
      echo "   /$pattern/ — Phase 3 moved this to applyOperatorMarkPaidPatch"
      echo "$matches"
      echo ""
      FAIL=1
    fi
  done
done

if [ $FAIL -eq 0 ]; then
  echo "✓ Phase 3 doc-drift audit PASSED"
  exit 0
else
  echo ""
  echo "✗ Phase 3 doc-drift audit FAILED — see Phase 4 plan §G1 for fix guide."
  exit 1
fi
```

- [ ] **Step G1.1.2: Make the script executable + run it RED**

```bash
chmod +x tools/audit_phase3_doc_drift.sh
bash tools/audit_phase3_doc_drift.sh
```

Expected: at least the third regex (`Triple Zero set:.*amountReceivedByShop[[:space:]]*=[[:space:]]*totalAmount`) hits the existing line in `docs/architecture-source-of-truth.md` (around line 993) that reads `note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)`. Other regex hits may also fire on `architecture-source-of-truth.md` lines 50, 521, 673, 805–806, 1153 depending on exact phrasing. Exit 1.

If it exits 0 already (no drift), skip the canonical-doc edits below — the docs were already correct. Otherwise proceed to G1.2.

### G1.2 — Update `architecture-source-of-truth.md`

The file has six drift spots. Apply each edit individually so the diff stays reviewable.

- [ ] **Step G1.2.1: Update line 50 (Five Truths §1)**

Find:

```
1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
```

Replace with:

```
1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every project that reaches `paid` or `closed`. The field is set ONLY inside `applyOperatorMarkPaidPatch` (Phase 3, 2026-04-30); customer-driven paths leave it at `0`. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
```

- [ ] **Step G1.2.2: Update line 521 (ER diagram annotation)**

Find:

```
        int amountReceivedByShop "Triple Zero == totalAmount on close"
```

Replace with:

```
        int amountReceivedByShop "Triple Zero == totalAmount on paid|closed (set in applyOperatorMarkPaidPatch)"
```

- [ ] **Step G1.2.3: Rewrite §15.1.B passage at line 673**

Find the block beginning:

```
**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
```

Replace with:

```
**The Triple Zero invariant is now enforced at the rule layer (Phase 3, 2026-04-30).** `firestore.rules` (post-Phase-3) gates every transition into `paid` or `closed` on `request.resource.data.amountReceivedByShop == request.resource.data.totalAmount`. Customer rules cannot write `state ∈ {paid, delivering, closed}` and cannot write `amountReceivedByShop` or `paidAt` at all. The field is set client-side by `ProjectRepo.applyOperatorMarkPaidPatch` (operator-only typed transactional patch) which atomically writes `state=paid`, `amountReceivedByShop=totalAmount`, `paidAt=server`, and `paymentMethod=arg`. The earlier rule-layer gap noted in §15.1.B was closed by Phase 3 task D.3. The Dart shape test at `cross_tenant_integrity_test.dart` remains for defense-in-depth.
```

- [ ] **Step G1.2.4: Update sequence-diagram lines 805–806**

Find:

```
    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
    Note over PUC,FS: Triple Zero invariant set client-side
```

Replace with:

```
    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', totalAmount}
    Note over PUC,FS: Phase 3: amountReceivedByShop stays 0 at commit
```

- [ ] **Step G1.2.5: Update state-diagram annotation at line 993**

Find:

```
    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
```

Replace with:

```
    note right of committed: Phase 3: amountReceivedByShop = 0<br/>flips to totalAmount inside<br/>applyOperatorMarkPaidPatch (operator)
```

- [ ] **Step G1.2.6: Update typed-patch summary at line 1153**

Find:

```
- `ProjectCustomerCommitPatch` — customer_app only — sets `state='committed'` and Triple Zero invariant
```

Replace with:

```
- `ProjectCustomerCommitPatch` — customer_app only — sets `state='committed'` and `totalAmount` (Phase 3: does NOT set amountReceivedByShop)
- `ProjectOperatorMarkPaidPatch` — shopkeeper_app only — atomically sets `state='paid'`, `amountReceivedByShop=totalAmount`, `paidAt`, `paymentMethod` (Phase 3 operator's-only path to paid)
- `ProjectOperatorClosePatch` — shopkeeper_app only — re-asserts Triple Zero, sets `state='closed'`, `closedAt` (Phase 3)
```

- [ ] **Step G1.2.7: Run the audit script — expect GREEN for architecture-source-of-truth.md**

Run: `bash tools/audit_phase3_doc_drift.sh`

Expected: any remaining FORBIDDEN-phrase hits are now in `solution-architecture.md` or `prd.md` only (handled in G1.3 + G1.4). If `architecture-source-of-truth.md` still trips a hit, re-grep for the exact phrase shown and adjust above.

### G1.3 — Update `_bmad-output/planning-artifacts/solution-architecture.md`

- [ ] **Step G1.3.1: Locate Phase 3 patch insertion point**

Find the example seed near line 876:

```
  amountReceivedByShop: 22000,              // INR, denormalized; invariant: == totalAmount
```

Replace with:

```
  amountReceivedByShop: 22000,              // INR, denormalized; invariant: == totalAmount AT paid|closed (Phase 3, 2026-04-30)
```

- [ ] **Step G1.3.2: Add a Phase 3 patch footnote at the end of the file**

Append after the last line of the file:

```markdown

---

## Phase 3 patch note (2026-04-30 → 2026-05-01)

The `amountReceivedByShop` field semantics tightened in Phase 3:

- Set **only** inside `applyOperatorMarkPaidPatch` (operator typed patch). Customer-driven paths (`applyCustomerCommitPatch`, `applyCustomerPaymentPatch`, `applyCustomerCodPatch`, `applyCustomerBankTransferPatch`) leave it at `0`.
- Triple Zero invariant (`amountReceivedByShop == totalAmount`) asserted at the rule layer for any transition into `state ∈ {paid, closed}`. Earlier states allow transient mismatch.
- Customer rules cannot write `state ∈ {paid, delivering, closed}` or mutate `amountReceivedByShop` / `paidAt` — closes the REST-bypass attack vector noted in §15.1.B (now resolved).

Any v1.0.x SAD passage that says "amountReceivedByShop set at commit" or "Triple Zero invariant set client-side at commit" predates Phase 3 and is contradicted by `firestore.rules` + `packages/lib_core/lib/src/repositories/project_repo.dart:applyOperatorMarkPaidPatch`. Update on next SAD revision (v1.0.5 candidate).
```

### G1.4 — Update `_bmad-output/planning-artifacts/prd.md` C3.4 + C3.5

- [ ] **Step G1.4.1: Find C3.4 AC #4 (around line 2422)**

Search for `Gap 9 (zero-commission math invariant)` or `C3.4 AC #4`. Find the wording that says `amountReceivedByShop == totalAmount` is tested in CI.

The current line 2422 reads:

```
  - *Gap 9 (zero-commission math invariant) → closed by **C3.4 AC #4 + C3.5 AC #8** (`amountReceivedByShop == totalAmount` tested in CI)*
```

Replace with:

```
  - *Gap 9 (zero-commission math invariant) → closed by **C3.4 + operator mark-paid (Phase 3, 2026-04-30)**: `amountReceivedByShop` stays 0 through commit, flips to `totalAmount` only inside `applyOperatorMarkPaidPatch`; rule layer asserts equality at every transition into `paid|closed`. Tested in CI (`cross_tenant_integrity.test.ts` Phase 3 describe block, 30 tests).*
```

- [ ] **Step G1.4.2: Find C3.4 AC #4 itself if it appears as a separate section**

Run:

```bash
grep -nE "C3\.4.*AC.*4|AC #4.*amountReceivedByShop" _bmad-output/planning-artifacts/prd.md | head
```

If C3.4 AC #4 is written as something like "amountReceivedByShop = totalAmount set at commit", change it to: "amountReceivedByShop is NOT written at commit. The operator-only `applyOperatorMarkPaidPatch` is the sole path that writes the field; this AC verifies that the customer commit patch leaves it at 0." If no separate section exists (the AC may live only in the gap-mapping table), G1.4.1 is sufficient.

- [ ] **Step G1.4.3: Find C3.5 AC #8**

```bash
grep -nE "C3\.5.*AC.*8|AC #8" _bmad-output/planning-artifacts/prd.md | head
```

C3.5 was redefined in Phase 3: it no longer transitions to `paid` directly; the customer claim parks at `awaiting_verification`. If AC #8 says "Triple Zero re-verified at paid transition", change to: "C3.5 customer UPI claim transitions `committed → awaiting_verification`. The operator's `applyOperatorMarkPaidPatch` is the sole path to `paid`. The rule-layer Triple Zero check fires on the operator's write, not on the customer's claim."

If no separate AC #8 section exists, the gap-table edit in G1.4.1 suffices.

### G1.5 — Final audit + commit

- [ ] **Step G1.5.1: Run audit script — expect GREEN**

Run: `bash tools/audit_phase3_doc_drift.sh`

Expected: `✓ Phase 3 doc-drift audit PASSED`.

- [ ] **Step G1.5.2: Wire into CI**

Read `.github/workflows/ci-cross-tenant-test.yml` (or whichever workflow runs `audit_project_patch_imports.sh`). Add a step right after that audit:

```yaml
      - name: Phase 3 doc-drift audit
        run: bash tools/audit_phase3_doc_drift.sh
```

If multiple workflows run audits, add to the same workflow that runs the project-patch import audit — keep all audits in one place.

- [ ] **Step G1.5.3: Commit G1**

```bash
git add tools/audit_phase3_doc_drift.sh \
        docs/architecture-source-of-truth.md \
        _bmad-output/planning-artifacts/solution-architecture.md \
        _bmad-output/planning-artifacts/prd.md \
        .github/workflows/  # whichever workflow added the audit step
git commit -m "$(cat <<'EOF'
docs(phase4-G1): align canonical docs with Phase 3 contract + CI guard

Sweeps stale 'Triple Zero set at commit' / 'amountReceivedByShop set
client-side' phrasing in:
- docs/architecture-source-of-truth.md (6 spots: Five Truths §1, ER
  diagram annotation, §15.1.B passage, sequence diagram, state diagram,
  typed-patch summary)
- _bmad-output/planning-artifacts/solution-architecture.md (example
  seed annotation + new Phase 3 patch footnote)
- _bmad-output/planning-artifacts/prd.md (Gap 9 mapping + C3.4 AC #4
  + C3.5 AC #8)

New: tools/audit_phase3_doc_drift.sh — CI grep guard that fails on
the legacy phrases in canonical docs. Historical artifacts (codex
reviews, session handoffs, plans) are intentionally excluded.

Resolves issue #2 item 1.
EOF
)"
```

---

## Task G2: Rename `PaymentFlowStage.paid → submitted`

**Files:**
- Modify: `apps/customer_app/lib/features/project/payment_controller.dart` (enum + 3 callsites)
- Modify: `apps/customer_app/lib/features/project/payment_screen.dart` (1 switch arm + 1 helper)
- Modify: `apps/customer_app/test/features/project/payment_controller_test.dart` (test refs + new alias test)

### G2.1 — Update tests first

- [ ] **Step G2.1.1: Edit `payment_controller_test.dart` test names + assertions**

Find the existing 3 tests in `apps/customer_app/test/features/project/payment_controller_test.dart`. Their test names and assertions are repo-level (they don't read `PaymentFlowStage` directly). They will continue to pass without change. To make the rename traceable, append a fourth test verifying the deprecated alias resolves:

```dart
  test('PaymentFlowStage.paid alias resolves to .submitted (deprecated)', () {
    // Phase 4 G2: `paid` was renamed to `submitted`. The old name remains
    // as a deprecated static getter for one release so any in-flight
    // branch still compiles.
    // ignore: deprecated_member_use_from_same_package
    expect(PaymentFlowStage.paid, PaymentFlowStage.submitted);
  });
```

Add this test after the existing `selectBankTransfer` test inside the same `void main()`. Add the import line at the top if not already present:

```dart
import 'package:customer_app/features/project/payment_controller.dart';
```

- [ ] **Step G2.1.2: Run, confirm RED**

Run: `cd apps/customer_app && flutter test test/features/project/payment_controller_test.dart`

Expected: FAIL with `Undefined name 'submitted'.` (the rename hasn't landed yet).

### G2.2 — Land the rename + deprecated alias

- [ ] **Step G2.2.1: Edit the enum (Dart enhanced-enum static getter pattern)**

In `apps/customer_app/lib/features/project/payment_controller.dart`, replace lines 21–53 (the entire enum + docstring block) with the Dart 3 enhanced-enum form. The values list ends with a semicolon, then a `@Deprecated`-annotated static getter named `paid` returns `PaymentFlowStage.submitted` so any in-flight `PaymentFlowStage.paid` callsite still compiles for one release:

```dart
/// Stages of the payment flow.
///
/// **Phase 4 (2026-05-01):** the previously misleading `paid` value was
/// renamed to `submitted` — the customer's flow finishing does NOT mean
/// the project's state is `ProjectState.paid`. Under Phase 3 the resulting
/// project state may be:
///   - `awaiting_verification` (UPI / bank-transfer claim — operator must
///     still confirm via `applyOperatorMarkPaidPatch`)
///   - `committed` (COD self-tag — operator marks paid at cash collection)
///   - `paid` (only via the future PSP webhook path; not reachable today)
///
/// `payment_screen.dart` `_successHeadline` branches on the actual project
/// state to render the right copy, so behaviour is unchanged. Issue #2
/// tracked the rename; this enum is the resolution.
///
/// A `@Deprecated` static getter `paid` is kept for one release so any
/// in-flight branch with `PaymentFlowStage.paid` callsites still compiles.
/// Removed in Phase 5.
enum PaymentFlowStage {
  /// Ready — UPI button visible.
  idle,

  /// UPI intent launching.
  launching,

  /// UPI app opened — waiting for the customer to return.
  awaitingReturn,

  /// Recording payment in Firestore.
  recording,

  /// The customer's flow finished. Despite the historical name `paid`, the
  /// project may be in `awaiting_verification`, `committed` (COD), or `paid`
  /// — see enum docstring.
  submitted,

  /// Something failed.
  error;

  /// Phase 4 deprecation alias for the historical `paid` value. Kept for
  /// one release per Phase 4 plan §D1. Remove in Phase 5.
  ///
  /// Dart 3 enhanced-enum form: a static getter inside the enum body lets
  /// `PaymentFlowStage.paid` resolve to `PaymentFlowStage.submitted`
  /// without polluting the value set or introducing an extension.
  @Deprecated('Renamed to PaymentFlowStage.submitted in Phase 4. '
      'Will be removed in Phase 5.')
  static PaymentFlowStage get paid => PaymentFlowStage.submitted;
}
```

Note the semicolon after the last enum value (`error;`) — that's required by Dart 3's enhanced-enum syntax to allow members (the static getter) to follow.

- [ ] **Step G2.2.2: Update the 3 callsites in payment_controller.dart**

Lines 183, 224, 269 each contain `stage: PaymentFlowStage.paid`. Replace each:

```dart
        stage: PaymentFlowStage.submitted,
```

- [ ] **Step G2.2.3: Update payment_screen.dart switch arm**

In `apps/customer_app/lib/features/project/payment_screen.dart` line 67, change:

```dart
            PaymentFlowStage.paid => _buildSuccess(context, theme, flowState),
```

to:

```dart
            PaymentFlowStage.submitted => _buildSuccess(context, theme, flowState),
```

- [ ] **Step G2.2.4: Verify no other callsites exist**

Run: `grep -rn 'PaymentFlowStage\.paid' apps/customer_app/lib apps/customer_app/test`

Expected: zero hits (or only the deprecated-alias test in G2.1.1).

- [ ] **Step G2.2.5: Run full customer_app suite — expect GREEN**

Run: `cd apps/customer_app && flutter test`

Expected: 30 PASS (29 baseline + 1 alias test). All previously-passing tests still pass.

- [ ] **Step G2.2.6: Run analyze — expect 0 errors**

Run: `cd apps/customer_app && flutter analyze`

Expected: 0 errors. Existing pre-Phase-4 info-level warnings are acceptable.

- [ ] **Step G2.2.7: Commit G2**

```bash
git add apps/customer_app/lib/features/project/payment_controller.dart \
        apps/customer_app/lib/features/project/payment_screen.dart \
        apps/customer_app/test/features/project/payment_controller_test.dart
git commit -m "$(cat <<'EOF'
refactor(phase4-G2): PaymentFlowStage.paid -> submitted

The customer-side payment flow's terminal stage is renamed from `paid`
to `submitted` because under Phase 3 the customer's tap parks the
project in `awaiting_verification` (UPI / bank-transfer) or leaves it
in `committed` (COD) — never directly in `paid`. The screen's
_successHeadline already branches on the real project state for copy,
so behaviour is unchanged.

Deprecated alias kept for one release so any in-flight branch still
compiles; removal tracked for Phase 5.

Resolves issue #2 item 2.
EOF
)"
```

---

## Task G3: Real button → callback widget test (with provider extraction)

**Files:**
- Create: `packages/lib_core/lib/src/firestore_provider.dart`
- Modify: `packages/lib_core/lib/lib_core.dart` (export)
- Modify: `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` (**exactly 3** inline ProjectRepo constructions + 3 stream provider Firestore reads). The `_showRecordPaymentDialog` callback (UdhaarLedgerRepo, ~line 1066) and the `_MemoryEditSheet` (CustomerMemoryRepo, ~line 1401) are **out of scope** in Phase 4 and remain unchanged.
- Create: `apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart`

### G3.1 — Add `firestoreProvider` + `projectRepoProvider` to lib_core

- [ ] **Step G3.1.1: Create the provider file**

Create `packages/lib_core/lib/src/firestore_provider.dart`:

```dart
// =============================================================================
// firestoreProvider + projectRepoProvider — Phase 4 G3 dependency-injection.
//
// `firestoreProvider` returns FirebaseFirestore.instance by default. Tests
// override it with a FakeFirebaseFirestore via ProviderScope.overrides so
// the screen's stream providers + the typed-patch writes all see the same
// fake.
//
// `projectRepoProvider` constructs a ProjectRepo from `firestoreProvider`
// and `shopIdProviderProvider`. Replaces inline
// `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ...)`
// constructions on the screen.
//
// Phase 4 scope: only consumed by `apps/shopkeeper_app/lib/features/orders/
// project_detail_screen.dart`. The 20 other shopkeeper_app callsites that
// read FirebaseFirestore.instance directly are NOT touched in Phase 4 —
// they migrate when their next refactor lands.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repositories/project_repo.dart';
import 'shop_id_provider.dart';

/// Riverpod provider for the active FirebaseFirestore instance.
///
/// Production: returns `FirebaseFirestore.instance`.
/// Tests: override with `firestoreProvider.overrideWithValue(fakeFirestore)`.
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// Riverpod provider for a ProjectRepo wired to the active firestore +
/// shop-id providers.
///
/// Tests: override `firestoreProvider` to a FakeFirebaseFirestore and
/// `shopIdProviderProvider` to a `ShopIdProvider('test-shop')`. The repo
/// constructed by this provider then reads/writes through the fake.
final projectRepoProvider = Provider<ProjectRepo>((ref) {
  return ProjectRepo(
    firestore: ref.watch(firestoreProvider),
    shopIdProvider: ref.watch(shopIdProviderProvider),
  );
});
```

- [ ] **Step G3.1.2: Re-export from lib_core barrel**

Edit `packages/lib_core/lib/lib_core.dart` and add an export line. Find the existing exports (sorted by path) and add:

```dart
export 'src/firestore_provider.dart';
```

- [ ] **Step G3.1.3: Quick analyze**

Run: `cd packages/lib_core && flutter analyze lib/`

Expected: 0 errors. The new file compiles, the export line resolves.

### G3.2 — Refactor `project_detail_screen.dart` to consume the providers

**Exactly three** `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ShopIdProvider(shopId))` constructions are migrated:
- `_confirmStartDelivery` (around line 724)
- `_confirmMarkPaid` (around line 792)
- `_confirmDelivery` (around line 867)

**Out of scope (do NOT touch):**
- `_showRecordPaymentDialog` (around line 1066) — constructs a `UdhaarLedgerRepo`, not a `ProjectRepo`. Phase 4 does not migrate udhaar callsites.
- `_MemoryEditSheet` (around line 1401) — constructs a `CustomerMemoryRepo`. Phase 4 does not migrate customer-memory callsites.

Three stream providers read `FirebaseFirestore.instance` and ARE migrated:
- `customerMemoryProvider` (around line 50)
- `projectDetailProvider` (around line 77)
- `chatPreviewProvider` (around line 100)

- [ ] **Step G3.2.1: Refactor `customerMemoryProvider`**

Around line 50, replace:

```dart
final customerMemoryProvider = StreamProvider.autoDispose
    .family<CustomerMemory?, String>((ref, customerUid) {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;
```

with:

```dart
final customerMemoryProvider = StreamProvider.autoDispose
    .family<CustomerMemory?, String>((ref, customerUid) {
  // Phase 4 G3: read firestore from the provider so widget tests can
  // override with a FakeFirebaseFirestore and have all three stream
  // providers + the typed-patch writes see the same fake.
  final firestore = ref.watch(firestoreProvider);
  final shopId = ref.read(shopIdProviderProvider).shopId;
```

- [ ] **Step G3.2.2: Refactor `projectDetailProvider` (around line 77)**

Same pattern: replace `FirebaseFirestore.instance` with `ref.watch(firestoreProvider)`. The `ref` parameter is already in scope inside the StreamProvider callback.

- [ ] **Step G3.2.3: Refactor `chatPreviewProvider` (around line 100)**

Same pattern: `FirebaseFirestore.instance` → `ref.watch(firestoreProvider)`.

- [ ] **Step G3.2.4: Refactor `_confirmStartDelivery`'s ProjectRepo construction (line 724)**

Find:

```dart
                final shopId = ref.read(shopIdProviderProvider).shopId;
                final projectRepo = ProjectRepo(
                  firestore: FirebaseFirestore.instance,
                  shopIdProvider: ShopIdProvider(shopId),
                );
```

Replace with:

```dart
                // Phase 4 G3: repo from provider so widget tests can
                // override firestore.
                final projectRepo = ref.read(projectRepoProvider);
```

- [ ] **Step G3.2.5: Refactor `_confirmMarkPaid` (line 792) — same pattern**

```dart
                final projectRepo = ref.read(projectRepoProvider);
```

(Replaces the same 4-line inline construction.)

- [ ] **Step G3.2.6: Refactor `_confirmDelivery` (line 867) — same pattern**

```dart
                final projectRepo = ref.read(projectRepoProvider);
```

- [ ] **Step G3.2.7: Verify all 3 ProjectRepo constructions migrated**

Run:

```bash
grep -nE 'ProjectRepo\(|UdhaarLedgerRepo\(|CustomerMemoryRepo\(' apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart
```

Expected:
- Zero `ProjectRepo(` matches (all three inline constructions migrated to `ref.read(projectRepoProvider)`).
- One `UdhaarLedgerRepo(` match around line 1066 — out of scope, must remain.
- One `CustomerMemoryRepo(` match around line 1401 — out of scope, must remain.

If `ProjectRepo(` returns any matches, a callsite was missed; locate and migrate it (one of the 3 mentioned above), then re-run.

- [ ] **Step G3.2.8: Analyze + run shopkeeper_app suite — expect GREEN (no behaviour change)**

Run:

```bash
cd apps/shopkeeper_app && flutter analyze lib/features/orders/project_detail_screen.dart
cd apps/shopkeeper_app && flutter test
```

Expected:
- analyze: 0 errors. (Pre-existing const-hint info warnings are fine.)
- test: 73 PASS (Phase 3 + r5 baseline). The refactor is behaviour-preserving — the predicate-only test from r5 still passes because the visibility logic is unchanged.

### G3.3 — Add the real button → callback widget test

- [ ] **Step G3.3.1: Verify `fake_cloud_firestore` is available in shopkeeper_app**

Run:

```bash
grep fake_cloud_firestore apps/shopkeeper_app/pubspec.yaml
```

If not present, add to `dev_dependencies` matching the customer_app version added in Phase 3:

```yaml
  fake_cloud_firestore: ^3.0.3
```

Then `cd apps/shopkeeper_app && flutter pub get`.

- [ ] **Step G3.3.2: Write the widget test**

Create `apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart`:

```dart
// =============================================================================
// project_detail_screen — real button → callback → repo widget test.
//
// Phase 4 G3 (2026-05-01): replaces the predicate-only test from Phase 3 r5
// with a test that pumps the actual screen, finds the actual button, taps
// it, and asserts the actual Firestore write that lands. Provider extraction
// (firestoreProvider, projectRepoProvider — both in lib_core) lets us
// override firestore with a FakeFirebaseFirestore in the ProviderScope so
// the screen's stream providers + the typed mark-paid write all see the
// same fake.
//
// What this test proves end-to-end:
//   1. An awaiting_verification project with paymentMethod=upi renders the
//      "भुगतान मिला" Mark Paid button (Phase 3 r5 visibility fix).
//   2. Tapping the button triggers the dialog confirm flow.
//   3. The confirm flow calls applyOperatorMarkPaidPatch under the hood
//      (the typed transactional path).
//   4. The Firestore doc reflects state=paid, paymentMethod=upi,
//      amountReceivedByShop=totalAmount, paidAt non-null.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

import 'package:shopkeeper_app/features/orders/project_detail_screen.dart';

const _shopId = 'test-shop';

/// Mirrors the production theme so widgets that read context.yugmaTheme
/// (used inside ProjectDetailScreen) can build inside tests.
ThemeData _testTheme() => ThemeData(
      extensions: <ThemeExtension<dynamic>>[
        YugmaThemeExtension.fromTokens(
          ShopThemeTokens.sunilTradingCompanyDefault(),
        ),
      ],
    );

Future<void> _seedAwaitingVerificationProject(
  FakeFirebaseFirestore fake,
  String projectId,
) async {
  await fake
      .collection('shops')
      .doc(_shopId)
      .collection('projects')
      .doc(projectId)
      .set({
    'projectId': projectId,
    'shopId': _shopId,
    'customerId': 'cust-uid',
    'customerUid': 'cust-uid',
    'state': 'awaiting_verification',
    'totalAmount': 18000,
    'amountReceivedByShop': 0,
    'paymentMethod': 'upi',
    'customerVpa': 'sunita@okicici',
    'lineItems': <Map<String, dynamic>>[],
    'createdAt': Timestamp.fromDate(DateTime(2026, 5, 1)),
  });
}

void main() {
  testWidgets(
    'awaiting_verification → operator taps भुगतान मिला → repo writes paid',
    (tester) async {
      final fake = FakeFirebaseFirestore();
      const projectId = 'p-aw-verify';
      await _seedAwaitingVerificationProject(fake, projectId);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firestoreProvider.overrideWithValue(fake),
            shopIdProviderProvider.overrideWithValue(
              const ShopIdProvider(_shopId),
            ),
          ],
          child: MaterialApp(
            theme: _testTheme(),
            home: const ProjectDetailScreen(projectId: projectId),
          ),
        ),
      );
      // First pump renders the loading spinner. Settle the stream so the
      // project loads.
      await tester.pumpAndSettle();

      // 1. Mark Paid button is rendered.
      final markPaidFinder = find.text('भुगतान मिला');
      expect(markPaidFinder, findsOneWidget,
          reason: 'awaiting_verification must show Mark Paid');

      // 2. Tap the button. The screen opens a confirmation dialog.
      await tester.tap(markPaidFinder);
      await tester.pumpAndSettle();

      // 3. Confirm in the dialog. The dialog's confirm button uses
      //    `strings.draftQtyHighConfirm` ("पक्का"). Tap it.
      final confirmFinder = find.text('पक्का');
      expect(confirmFinder, findsOneWidget,
          reason: 'mark-paid dialog must surface a confirm button');
      await tester.tap(confirmFinder);
      await tester.pumpAndSettle();

      // 4. Read back the Firestore doc and verify the typed mark-paid
      //    transaction landed.
      final after = await fake
          .collection('shops')
          .doc(_shopId)
          .collection('projects')
          .doc(projectId)
          .get();
      final data = after.data()!;
      expect(data['state'], 'paid',
          reason: 'mark-paid must transition state to paid');
      expect(data['paymentMethod'], 'upi',
          reason: 'mark-paid must preserve customer-claimed paymentMethod');
      expect(data['amountReceivedByShop'], 18000,
          reason: 'Triple Zero: amountReceivedByShop = totalAmount');
      expect(data['paidAt'], isNotNull,
          reason: 'mark-paid must stamp paidAt');
    },
    // Some widget tests in this codebase use higher timeouts because of
    // Riverpod stream debouncing.
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
```

- [ ] **Step G3.3.3: Run the new widget test — expect GREEN**

Run:

```bash
cd apps/shopkeeper_app && flutter test test/features/orders/project_detail_screen_test.dart
```

Expected: 1 PASS.

> **Implementer note on debugging tips if it fails:**
>
> - If `find.text('भुगतान मिला')` returns 0 widgets, the screen is still in the loading state. Increase `pumpAndSettle` timeout, or pump with `tester.pump(const Duration(seconds: 1))` before `pumpAndSettle`.
> - If `find.text('पक्का')` is ambiguous (multiple dialogs / buttons), constrain with `find.descendant(of: find.byType(AlertDialog), matching: find.text('पक्का'))`.
> - If the post-tap read shows `state: 'awaiting_verification'` (no transition), check that the dialog actually closed and the transaction ran — add `tester.pumpAndSettle(const Duration(seconds: 2))` after the confirm tap so the runTransaction completes.
> - If the assertion `paymentMethod: 'upi'` fails because the inline `_confirmMarkPaid` callback hard-codes `'cash'`, look at line ~795 — it should read `paymentMethod: project.paymentMethod ?? 'cash'`. Phase 3 already set this correctly; if it regressed, fix it before continuing.
> - If `firestoreProvider` is undefined in the test, the export line in `packages/lib_core/lib/lib_core.dart` (G3.1.2) didn't land — re-check.

- [ ] **Step G3.3.4: Run the full shopkeeper_app suite — expect GREEN**

Run: `cd apps/shopkeeper_app && flutter test`

Expected: 74 PASS (73 baseline + 1 new widget test). Phase 3 r5's predicate test still passes (kept for state-coverage matrix; one test asserts the screen renders the button, the other asserts the predicate maps every state correctly — complementary).

- [ ] **Step G3.3.5: Commit G3**

```bash
git add packages/lib_core/lib/src/firestore_provider.dart \
        packages/lib_core/lib/lib_core.dart \
        apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart \
        apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart \
        apps/shopkeeper_app/pubspec.yaml  # if fake_cloud_firestore was added
git commit -m "$(cat <<'EOF'
test(phase4-G3): real ProjectDetailScreen widget test for awaiting_verification

Phase 3 r5 left the visibility fix covered by predicate-only tests. This
adds the real button -> callback -> repo widget test:
- Pumps ProjectDetailScreen('p1') in a ProviderScope with firestoreProvider
  overridden to FakeFirebaseFirestore seeded with state='awaiting_verification',
  paymentMethod='upi'.
- Finds 'भुगतान मिला' (Mark Paid) — proves the Phase 3 r5 visibility fix.
- Taps it, confirms the dialog.
- Reads back the doc and asserts state='paid', paymentMethod='upi',
  amountReceivedByShop=totalAmount, paidAt is non-null.

Two new lib_core providers (`firestoreProvider`, `projectRepoProvider`)
let the screen's three stream providers + the typed mark-paid write all
share the same fake firestore in tests. Exactly three inline
`ProjectRepo(...)` constructions migrate (_confirmStartDelivery,
_confirmMarkPaid, _confirmDelivery). The udhaar
(_showRecordPaymentDialog) and customer-memory (_MemoryEditSheet)
callsites stay untouched — they construct UdhaarLedgerRepo /
CustomerMemoryRepo, not ProjectRepo, and are out of scope. Production
behaviour is identical (the providers default to
FirebaseFirestore.instance). The 20 other shopkeeper_app files that
still construct `FirebaseFirestore.instance` inline are intentionally
NOT touched — Phase 4 only refactors what this test needs (YAGNI).

Resolves issue #2 item 3.
EOF
)"
```

---

## Final verification gate

- [ ] **Step Z.1: lib_core full Dart suite**

Run: `cd packages/lib_core && flutter test`

Expected: 372+ PASS (Phase 3 baseline; provider extraction adds no tests on this side).

- [ ] **Step Z.2a: customer_app full Dart suite**

Run: `cd apps/customer_app && flutter test`

Expected: 30 PASS (29 baseline + 1 deprecation-alias test from G2).

- [ ] **Step Z.2b: shopkeeper_app full Dart suite**

Run: `cd apps/shopkeeper_app && flutter test`

Expected: 74 PASS (73 baseline + 1 widget test from G3).

- [ ] **Step Z.3: Rules emulator suite**

```bash
firebase emulators:start --only firestore,storage --project demo-yugma-rules-test
# (in another shell)
cd tools && npx jest --config jest.config.js --testPathPattern="cross_tenant_integrity"
```

Expected: 152 PASS unchanged. Phase 4 doesn't touch firestore.rules.

- [ ] **Step Z.4: Cross-tenant Dart shape test**

Run: `cd packages/lib_core && flutter test test/cross_tenant_integrity_test.dart`

Expected: 21 PASS unchanged.

- [ ] **Step Z.5: Project-patch import audit**

Run: `bash tools/audit_project_patch_imports.sh`

Expected: `✓ project_patch import audit PASSED`.

- [ ] **Step Z.6: Phase 3 doc-drift audit (new in Phase 4)**

Run: `bash tools/audit_phase3_doc_drift.sh`

Expected: `✓ Phase 3 doc-drift audit PASSED`.

- [ ] **Step Z.7: Codex review gate**

Run `/codex-review-gate` (or the project's invocation) against the branch. Must pass before merge.

- [ ] **Step Z.8: Manual emulator smoke (G2 + G3 visual confirmation)**

1. Boot emulators + customer_app + shopkeeper_app against the emulators.
2. Customer flow: tap UPI → "I paid" → expect "सुनील भैया बैंक चेक करेंगे — थोड़ा इंतज़ार कीजिए" copy. Project doc shows `state: 'awaiting_verification'`.
3. Customer flow: tap COD → expect "सुनील भैया डिलीवरी के समय पैसे लेंगे" copy. Project doc shows `state: 'committed'`, `paymentMethod: 'cod'`.
4. Shopkeeper flow: open the awaiting_verification project. Confirm "भुगतान मिला" button is present. Tap. Confirm. Project doc moves to `state: 'paid'` with `amountReceivedByShop = totalAmount`.

All four steps must look right. If any step shows wrong copy or a missing button, file a Phase 4 fix issue before merging.

---

## Self-review against the spec

| Spec line item (issue #2) | Coverage |
|---|---|
| Item 1: stale `amountReceivedByShop` docs/comments | G1 — 6 spot-fixes in `architecture-source-of-truth.md`, 1 spot + footnote in `solution-architecture.md`, 2 spot-fixes in `prd.md`, plus a new CI grep guard at `tools/audit_phase3_doc_drift.sh`. |
| Item 2: rename or clarify `PaymentFlowStage.paid` | G2 — rename to `submitted` with a one-release deprecated alias, switch arm + 3 callsites updated. |
| Item 3: strengthen the shopkeeper action test to exercise the real button/callback path | G3 — new widget test pumps `ProjectDetailScreen` with overridden `firestoreProvider`, taps "भुगतान मिला", and asserts the repo write lands. Two new lib_core providers (`firestoreProvider`, `projectRepoProvider`) make the test possible without a global refactor. |
| User constraints: don't widen scope; keep COD same-state; keep price-acceptance source-state explicit | Phase 4 doesn't touch `firestore.rules` at all. The 20 other shopkeeper_app files that still use `FirebaseFirestore.instance` directly are explicitly out of scope (D2). The Phase 3 D.9 deferrals (CF lastMessagePreview, PSP path, typed revert) remain on Phase 3's deferred list — Phase 4 does not pick them up. |

**Placeholder scan:** none of "TBD / TODO / implement later / fill in details / Add appropriate error handling / Similar to Task N" appear in the plan body. Every step has a concrete code block, command, or precise file/line reference.

**Type consistency:**
- `firestoreProvider` and `projectRepoProvider` are `Provider<T>` — same idiom used in G3.1.1, G3.2.x, G3.3.2.
- `PaymentFlowStage.submitted` is the new name in G2.2.1, G2.2.2, G2.2.3, and the deprecation-alias test in G2.1.1. The deprecated `PaymentFlowStage.paid` getter resolves to `.submitted` in both the implementer-note alternative and the canonical path.
- `ShopIdProvider` and `shopIdProviderProvider` (the existing pattern in `packages/lib_core/lib/src/shop_id_provider.dart`) are reused identically in G3.1.1 + G3.3.2.

---

## Hand-off

**This plan is revision r3 — ready for the third Codex CLI review.** Revision history:

**r1 → r2 (Codex pass 1):** 2 blockers resolved — audit script switched from fixed-string to extended-regex with four context-bound patterns (so it actually catches the existing stale state-diagram line and stops false-positiving on legitimate operator-mark-paid prose); G3 corrected from "4 inline ProjectRepo constructions" to "exactly 3" with explicit out-of-scope notes for `_showRecordPaymentDialog` (UdhaarLedgerRepo) and `_MemoryEditSheet` (CustomerMemoryRepo).

**r2 → r3 (Codex pass 2):** 2 blockers resolved:

| # | r3 fix | Resolved by |
|---|---|---|
| 1 | r2 missed one stale "4 inline ProjectRepo constructions" reference in the Task G3 Files block. | The Task G3 `Files:` bullet now reads "**exactly 3** inline ProjectRepo constructions + 3 stream provider Firestore reads" with the explicit out-of-scope note for `_showRecordPaymentDialog` and `_MemoryEditSheet`. |
| 2 | r2's G2.2.1 deprecation guidance offered three alternative idioms (extension on `PaymentFlowStage`, extension on `Type`, top-level `const PaymentFlowStagePaid`), none of which preserve `PaymentFlowStage.paid` as a working callsite after removing the enum value. | §D1 + §G2.2.1 now mandate the **Dart 3 enhanced-enum static-getter** pattern: values end with `error;`, then `@Deprecated static PaymentFlowStage get paid => PaymentFlowStage.submitted;` lives inside the enum body. The rejected alternatives are documented in §D1 as "do not reintroduce". The alias test stays as `expect(PaymentFlowStage.paid, PaymentFlowStage.submitted);`. |

Do not begin Task G1 until Codex r3 review is green. Per project CLAUDE.md §1, Codex is the authoritative cross-model gate.

**Phase 5 successor backlog (NOT Phase 4 work — track separately when Phase 4 ships):**

1. Remove `PaymentFlowStage.paid` deprecation alias (G2 D1 commitment).
2. Sweep the 20 other shopkeeper_app files that read `FirebaseFirestore.instance` directly — migrate to `firestoreProvider` as their next refactor lands.
3. Phase 3 D.9 deferrals: lastMessagePreview Cloud Function migration (Phase 5 candidate), PSP webhook for verified UPI auto-paid (Phase 6 candidate), typed `applyOperatorRevertPatch` (Phase 5 candidate).
4. Equivalent typed-patch rename / split if `PaymentFlowStage.submitted` proves under-specific (e.g., split into `submittedAwaitingVerification` and `submittedCod` if telemetry shows operator confusion).

**Execution options after Codex r1 review is green:**

1. **Subagent-Driven (recommended for scope-bounded cleanup like Phase 4)** — fresh subagent per task (G1, G2, G3), two-stage review.
2. **Inline Execution** — single session with checkpoints between G1, G2, G3.

Either way, every task ends with a commit and the verification gate Z.1–Z.8 must pass before push/merge.
