# AI Development Workflow — Yugma Dukaan

> Lean session protocol for continuing this project with Claude Code + Superpowers + BMAD.

## Phase 0 — Discovery pack (first 5 minutes of any session)

1. Read `.remember/recovery-status.md` → know what is broken or pending
2. Read `.remember/product-journeys.md` → know what is built vs stubbed
3. Read `_bmad-output/planning-artifacts/session-handoff-sprint-23-complete.md` → pick up exact sprint state
4. Check `_bmad-output/implementation-artifacts/sprint-status.yaml` → current sprint number
5. Run `git log --oneline -10` → confirm HEAD, check if pushes are pending

Skip BMAD planning docs unless starting a new epic or the handoff is unclear.

## Phase 1 — Vertical slice first

Before implementing any story:
- Identify the single route + screen + controller + model it touches
- Write the failing test first (`/superpowers:test-driven-development`)
- Stub the screen with real empty/loading/error states (never a blank widget)
- Wire the route in router.dart before building any internal logic

## Phase 2 — Story execution (Tier B default)

| Step | Tool / Command |
|---|---|
| Load story spec | Read `_bmad-output/planning-artifacts/epics-and-stories.md` for the story |
| Write failing test | Red phase — `melos run test` must show failure |
| Implement | Green phase — minimal code to pass |
| Refactor | Clean up without changing behavior |
| Codegen | `melos run build_runner` if any Freezed/Riverpod files changed |
| Analysis | `melos run analyze` → must pass |
| Cross-tenant | `melos run test:cross-tenant` → must pass |

Use Sonnet 4.6 for Tier B stories. Only escalate to Opus for Tier A (see CLAUDE.md §5).

## Phase 3 — Visual proof gate

Before calling a story done:
1. Run the customer or shopkeeper app against dev Firebase
2. Walk the golden path for this story (tap through all states)
3. Verify on a low-end reference device profile (Redmi 9 density, small screen)
4. Check: loading skeleton shows, empty state shows, error state shows, happy path shows
5. Check: Hindi strings display correctly, no English-only copy
6. Screenshot the result for the session handoff

If you cannot run the app (CI-only session), mark the story UNTESTED-VISUALLY in the handoff.

## Phase 4 — Codex review gate

```bash
codex review --approval never
```

Run against the diff since last clean state. Block merge if Codex flags P0/P1 issues. P2/P3 may be deferred with a logged rationale. The `.codex-review-passed` marker is written by the `codex-review-gate.yml` workflow on PRs.

## Phase 5 — CI

Push → GitHub Actions runs automatically:
- `ci-flutter.yml` → analyze + test + APK smoke
- `ci-cross-tenant-test.yml` → cross-tenant integrity
- `cloud-functions-ci.yml` → TS typecheck + Jest
- `codex-review-gate.yml` → Codex review

All must be green before merging to main.

## Phase 6 — Session handoff

Create or update `_bmad-output/planning-artifacts/session-handoff-sprint-N-complete.md`:
- What was shipped (story-by-story)
- Test counts (lib_core / customer / shopkeeper)
- New gotchas
- Pending on Alok
- Next session's starting point

Commit the handoff file as the last commit of the session (`docs(sprint-status): N/67 done`).

## When to create a reusable Claude skill

Create a skill when:
- You find yourself writing the same multi-step prompt 3+ times in different sessions
- A workflow has a clear start/end and domain-specific judgment calls (e.g., "how to handle Firestore partition discipline")
- A review checklist would save >10 minutes per story (e.g., forbidden vocabulary scan)

Do NOT create a skill for:
- Single-use session tasks
- Steps that are already in CLAUDE.md or BMAD skills
- Anything that is just "run this command" — put that in melos scripts instead

## Model routing quick reference

| Task | Model |
|---|---|
| Tier B story implementation | Sonnet 4.6 (default) |
| Tier A plan writing, architecture ADRs | Opus 4.7 |
| Tier C codemods, renames, lint sweeps | Haiku 4.5 |
| Codex review synthesis / conflicting signals | Opus 4.7 |
| Debugging subtle state/concurrency bugs | Opus 4.7 (only after Sonnet fails) |

## Key invariants — never break

- `amountReceivedByShop == totalAmount` (Triple Zero)
- Every doc has a `shopId` field (multi-tenant isolation)
- No direct `FirebaseAuth` calls from screens (always through `AuthProvider`)
- `dahej` must not reappear in enums or strings
- Oxblood `#7B1F1F` on exactly 3 surfaces only
- `melos run test:cross-tenant` must pass before every merge
