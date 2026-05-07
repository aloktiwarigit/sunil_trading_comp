# Yugma Dukaan — Project Memory for Claude Code

> सुनील ट्रेडिंग कंपनी का डिजिटल दुकान — wedding-furniture/almirah e-commerce platform built by Yugma Labs, Hindi-first, Tier-2/3 North India.
>
> Flagship tenant: **Sunil Trading Company**, Harringtonganj market, Ayodhya. Slug: `sunil-trading-company`.

This file tells future sessions **where to look first** before touching code or making suggestions. The agency-wide policy lives in `~/.claude/CLAUDE.md`; this file is the project-specific overlay.

---

## 1. Canonical sources of truth — read these before anything else

### Architecture source-of-truth (single doc, machine-readable, with mermaid)

| Path | What it is | Status |
|---|---|---|
| **`docs/architecture-source-of-truth.md`** | The single canonical architecture doc — every layer, component, flow, NFR, ADR, deployment topology, with embedded Mermaid diagrams (C4 context + container + component, ER diagram, 9 sequence diagrams, 2 state diagrams, deployment diagram). Includes a P0–P3 prioritized **drift backlog** (§15) of 30+ code-vs-spec gaps. **THIS IS THE FIRST DOC TO READ.** | **v1.0** — synthesized 2026-04-26 from 5-agent multi-agent code audit on commit `3e6e2b0` |

If `docs/architecture-source-of-truth.md` is missing, fall back to the BMAD planning artifacts below.

### BMAD planning artifacts — full canonical source (pre-distillation)

All authoritative planning docs live at `_bmad-output/planning-artifacts/`:

| Artifact | Latest version | Purpose |
|---|---|---|
| `product-brief.md` | v1.4 | Vision, personas, scope (Mary). The "why and what". |
| `solution-architecture.md` | v1.0.4 | The SAD — 14 sections, **15 ADRs** (ADR-001 → ADR-015), 8 Cloud Functions, Five Truths, Three Adapters (Winston). |
| `prd.md` | v1.0.5 | **67 stories** across 6 epics, 11 standing rules (John). |
| `epics-and-stories.md` | v1.2 | 67 stories, 19 Walking Skeleton, sprint plan, dependency graph. |
| `ux-spec.md` | v1.1 | UX strategy, 10 principles, **67-state catalog**, 5 critical journeys, 5-device QA matrix (Sally). |
| `frontend-design-bundle/` | v1.1 | "Workshop Almanac" design system — components, mockups, fonts, typography. |
| `shopkeeper-onboarding-playbook.md` | — | 30-day Sunil-bhaiya onboarding ops runbook. |
| `implementation-readiness-report.md` | v1.2 | Phase 6 IR Check — 11 criteria, 11 patches, 🟢 ready. |
| `sprint-0-execution-kit.md` | — | Sprint 0 governance kit. |
| `session-handoff-sprint-N-complete.md` | latest sprint-23 | Per-sprint session handoffs (chronological state). |

**Drift to be aware of:**
- README claims `docs/prd.md`, `docs/architecture.md`, `docs/adr/0001-*.md`, `docs/threat-model.md` exist per agency greenfield protocol — **they don't**. Canonical lives under `_bmad-output/planning-artifacts/`. The architecture-source-of-truth doc bridges this gap.
- SAD §3 prescribes `docs/runbook/{kill_switch_response,multi_tenant_breach_response,phone_quota_breach_response}.md` — **none exist yet**. Existing runbook files are `font-subset-build.md`, `hindi_design_capacity_verification.md`, `staging-setup.md`.
- SAD CuratedShortlist enum still lists `dahej`; **codebase has removed it** (commits `99d319c`, `c72cf1f`). Code is ahead of SAD.

### Operational runbooks

`docs/runbook/` — exists but partial. Currently has font subset build, Hindi design capacity verification, staging setup. SAD-prescribed incident runbooks not yet authored.

---

## 2. Repo layout (memorize)

```
apps/
  customer_app/         Flutter — wedding families browse, DC, chat, commit, pay
  shopkeeper_app/       Flutter — Sunil-bhaiya & team behind the counter
  marketing_site/       Astro static — sunil-trading-company.yugmalabs.ai
packages/
  lib_core/             Shared models, repos, AuthProvider/CommsChannel/MediaStore adapters, theme, locale
functions/              TypeScript Cloud Functions Gen 2, Node 22, asia-south1
tools/                  Synthetic shop_0 seeder, font subsetter, cost forecaster, fails_to_compile/ negative tests
.github/workflows/      5 CI pipelines (Flutter, marketing, functions, cross-tenant, deploy)
firestore.rules         Per-shop security rules — multi-tenant isolation by shopId
firestore.indexes.json
storage.rules
firebase.json           dev/staging/prod alias config
melos.yaml              Dart workspace (preferred over native pubspec workspaces per SAD §3)
_bmad-output/           BMAD planning artifacts (see §1)
docs/                   Runbooks + (eventually) architecture-source-of-truth.md
```

---

## 3. The non-negotiables — break these and code review will block

### The Five Truths (SAD §1 — load-bearing)

1. **One Firebase project per environment** — dev/staging/prod = 3 projects. Multi-tenant by `shopId` field on every doc. Synthetic `shop_0` seeded continuously; cross-tenant integrity test blocks every PR (ADR-012).
2. **Auth is layered behind a swappable adapter** — Anon → Phone OTP at commit → silent forever. AuthProvider is THE auth interface; never call FirebaseAuth directly from screens.
3. **Firestore is offline-first; ≤30 reads per typical customer session.** Schema is the budget — if a feature can't fit, the feature redesigns.
4. **Decision Circle is a feature flag, NOT a schema foundation.** A `Project` works fully without any `DecisionCircle` document.
5. **Udhaar khaata is an accounting mirror.** See forbidden vocabulary below.

### Forbidden vocabulary (ADR-010 — enforced at security rule layer + CI lint)

**English (will not exist anywhere in code):** `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt`.

**Hindi (banned in copy):** `ब्याज`, `पेनल्टी`, `बकाया तारीख`, `देरी का जुर्माना`, `ऋण`, `वसूली`, `क़िस्त`.

**Mythic copy banned (UX Spec §5.6 "show, don't sutra"):** `शुभ`, `मंदिर`, `धर्म`, `तीर्थ`, `आशीर्वाद`, `पूज्य`, `मंगल`, `स्वागतम्` (use `स्वागत`), `उत्पाद`, `गुणवत्ता`, `श्रेष्ठ`.

**Removed:** `dahej` — purged from enum/strings/curation/seed (commits `99d319c`, `c72cf1f`). Do not reintroduce.

### Triple Zero invariant (machine-verified on every closed Project)

```
amountReceivedByShop == totalAmount
```

Zero commission to shopkeeper. Zero fees to customer. Zero ops cost (operationally — through ~shop #10–33). Tested in `firestore.rules` + integration test.

### Locked typography stack (Brief v1.4 §8 Constraint 4)

Tiro Devanagari Hindi (Devanagari display) + Mukta (Devanagari body) + Fraunces (English display) + EB Garamond (English body) + DM Mono (numerals). Subset payload ≤100KB Devanagari pair + ≤60KB English pair. Rejected: Noto Sans Devanagari, Inter, Roboto, Caveat. The `tools/font_subsetter` enforces this.

### Reserved oxblood `#7B1F1F`

Allowed on EXACTLY three surfaces: commit button, payment success, udhaar acceptance. Anywhere else = code-review block.

### 5-device release-blocking matrix

Realme C21, Redmi 9, Tecno Spark 9T, Samsung Galaxy M04, Lava Blaze 2 5G. All five must pass Devanagari rendering + cold-start <3s before any release.

### The Three Adapters

`AuthProvider`, `CommsChannel`, `MediaStore` — **never bypass these.** Concrete bindings selected at runtime via flags (kill-switch family + MediaStore via Firestore real-time per ADR-007/ADR-014; cosmetic flags via Remote Config).

---

## 4. Stack & versioning — locked

- Flutter 3.x / Dart 3.x (pinned in `.fvm/fvm_config.json` once added)
- Riverpod 3 + GoRouter + Material 3 + Freezed 3 (ADR-004)
- Node 22 LTS (Cloud Functions + marketing site build)
- Firebase Functions Gen 2, all in `asia-south1`
- Astro for marketing site (ADR-011 — NOT Flutter Web)
- Cloudinary Free for catalog images, Firebase Storage for voice notes, R2 stub for shop #20+ (ADR-006/ADR-014)
- melos for monorepo (ADR per SAD §3)

---

## 5. Per-story protocol (project-specific overlay on agency tiers)

Per agency `~/.claude/CLAUDE.md` §"Per-Story Protocol", ceremony tiers (A/B/C) are defined here:

- **Tier A (high blast radius)** — XL stories: I6.2 UID merger, I6.4 multi-tenant scoping, I6.12 sealed-union field-partition, B1.1 first-time onboarding, C3.4 commit with OTP, S4.2 multi-operator concurrent access. Full BMAD ceremony, plan written on Opus, Codex review mandatory, paired stories ship together (e.g., C3.12 ↔ S4.19).
- **Tier B (default)** — every other PRD story. TDD red/green/refactor on Sonnet. Cross-tenant integrity test must pass. Codex review mandatory.
- **Tier C (codemod / mechanical)** — renames, lint sweeps, doc-index updates. Haiku is sufficient. Codex review mandatory regardless.

**Non-negotiable across all tiers:** TDD + Codex CLI review gate + CI green. The cross-tenant integrity test in `packages/lib_core/test/cross_tenant_integrity_test.dart` blocks every PR.

---

## 6. Domain glossary (preserved Hindi terms — never anglicize)

`bhaiya`, `beta`, `munshi`, `shaadi`, `naya_ghar`, `pariwar`, `bharosa`, `udhaar`, `khaata`, `kishti`, `almirah`, `Mummy-ji`, `Papa-ji`, `bahu`, `dadi`, `chacha-ji`. `CuratedShortlist.occasion` enum: `shaadi | naya_ghar | budget | replacement | ladies | gents`.

---

## 7. Where to find current state quickly

| Question | Look here |
|---|---|
| What did the last session do? | Latest `_bmad-output/planning-artifacts/session-handoff-sprint-N-complete.md` |
| What's the current sprint? | Same — sprint number in filename |
| Why does X exist this way? | The relevant ADR (ADR-001 → ADR-015) inside `solution-architecture.md` §11 |
| What does feature Y look like? | UX Spec §3 (5 critical journeys), §6 (67-state catalog), `frontend-design-bundle/mockups/walking-skeleton.html` |
| What's the data model? | `solution-architecture.md` §5 + `firestore.rules` (rules are the executable schema) |
| What functions exist? | `solution-architecture.md` §7 (8 functions) + `functions/src/` |
| What blocks merge? | `.github/workflows/` + cross-tenant integrity test + Codex review gate |
| What's planned next? | `epics-and-stories.md` §9 dependency graph + open Sprint 0 I6.11 (Hindi-design-capacity gate) |
| **How to onboard a new client shop?** | **`docs/runbook/new_shop_onboarding.md`** — the single end-to-end guide (Phase 0 gate → provisioning → content session → seed → soft launch → go-live). Read this before doing anything for a new tenant. |

---

## 8. Open items future sessions inherit

- **Sprint 0 / I6.11** — CLOSED. END STATE A (Alok is Hindi reviewer). Typography stack shipped in Phase A (Tiro/Mukta/Fraunces/EBGaramond/DMMono bundled).
- **Doc migration** — agency greenfield expects `docs/prd.md`, `docs/architecture.md`, `docs/adr/0001-*.md`. Bridge via `docs/architecture-source-of-truth.md`; full migration Phase C.
- **SAD-prescribed runbooks** — all present now in `docs/runbook/`. (Previously "missing" — resolved in Phase A.)
- **SAD enum drift** — `dahej` removed from codebase (commits `99d319c`, `c72cf1f`). SAD enum still lists it; needs re-patch in Phase C.
- **Threat model** — `docs/threat-model.md` now exists (Phase A, A10). Links to `docs/architecture-source-of-truth.md §12.1`.
- **Phase B open items** — see `C:\Users\alokt\.claude\plans\staged-zooming-trinket.md §4` for the full 26-gate P1 batch (signupNewOperator, SAST/dep scanning, 5-device matrix, version bumps, app icons, Sentry, font namespace sweep, etc.).
- **Font namespace gap** — direct `TextStyle` usages outside `YugmaThemeExtension` still need `package: 'lib_core'`. Phase B sweep. See `docs/reviews/codex-phase-A-prod-readiness-r15.md P2-2`.

---

*Last updated: 2026-05-07. Update this file whenever the canonical source-of-truth doc relocates, an ADR is added, or a non-negotiable convention changes.*
