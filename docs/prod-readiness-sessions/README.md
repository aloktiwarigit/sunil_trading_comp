# Production Readiness — Parallel Session Prompts

Paste each file's contents into a new Claude Code session (Opus 4.7).
P1–P4 start simultaneously. P5 starts only after P1+P2 are merged to main.

## Parallel (start all at once)

| File | Branch | Gates | Effort | Touches |
|---|---|---|---|---|
| P1-typography-invoice-marketing-fonts.md | feat/prod-readiness-A1-typography | A1+A2+A4 | ~4 days | pubspec, assets/fonts, order_detail_screen, BaseLayout.astro fonts section |
| P2-backend-ops-DC-fix-backup-paging.md | feat/prod-readiness-A2-backend | A3+A9+A11 | ~2 days | functions/src, functions/test, docs/runbook |
| P3-infra-seed-launcher-ci.md | feat/prod-readiness-A3-infra | A6+A7+A12 | ~1.5 days | tools/src, AndroidManifest.xml, deploy-production.yml |
| P4-docs-legal-threat-model.md | feat/prod-readiness-A4-docs | A8+A10 | ~2 days | docs/legal, docs/threat-model.md |

## Sequential (after P1+P2 merge)

| File | Branch | Gates | Effort | Touches |
|---|---|---|---|---|
| P5-dpdp-consent-surface.md | feat/prod-readiness-A5-dpdp | A5 | ~2 days | auth screens, firestore.rules, marketing pages, shopkeeper settings |

## Status

| Session | Status | Commits | Branch base | Notes |
|---|---|---|---|---|
| P4 (docs) | ✅ DONE | e758fc0, 62c375c | feat/package-rename ⚠️ | cherry-pick onto main — do NOT merge branch directly |
| P3 (infra) | ✅ DONE | f29abb5, 5ccda46, 72ec7e0 | main | worktree at .claude/worktrees/feat-prod-readiness-A3-infra |
| P1 (typography) | ✅ DONE | d64ea7f, f444282, eeee57c | main ✅ | normal merge; worktree at .claude/worktrees/feat-prod-readiness-A1-typography |
| P2 (backend) | ✅ DONE | abff1df, d59740b, b1a4b32 | feat/package-rename ⚠️ | cherry-pick onto main; branch auto-named worktree-feat-prod-readiness-A2-backend; worktree at .claude/worktrees/feat-prod-readiness-A2-backend |
| P5 (DPDP) | 🟢 UNBLOCKED — trigger now | — | start after merging P1+P2 | paste P5-dpdp-consent-surface.md into new Opus session |

## Merge order

```
# P4 — cherry-pick only (branched off feat/package-rename, not main)
git checkout main
git cherry-pick e758fc0   # A8 — legal + Play Store metadata
git cherry-pick 62c375c   # A10 — threat model

# P3 — normal merge (branched off main, no overlap)
git merge feat/prod-readiness-A3-infra

# P2, P1 — when their sessions complete
git merge feat/prod-readiness-A2-backend
git merge feat/prod-readiness-A1-typography  # pubspecs + fonts last

# P5 — after P1+P2 merged
git merge feat/prod-readiness-A5-dpdp

codex review --base main                  # authoritative gate before pilot
```

## What needs you (not the agent)

- **Before P3 seed workflow can run:** provision `FIREBASE_DEV_SA_KEY` and `FIREBASE_STAGING_SA_KEY` secrets in GitHub Actions (P3 A6 needs separate SAs per Firebase project per Five Truths)
- **Before feat/package-rename merges to main:** confirm its commits are clean (package ID rename + shopkeeper hardening — already on current working branch)
- Visual font QA on Realme C21 / Redmi 9 after P1 merges
- Prod catalog dry-run review before triggering seed-prod-catalog with --commit (A6 also requires `YUGMA_ALLOW_PROD_COMMIT=1` env var — set only in workflow, not CLI)
- Support email + demo Play reviewer account (P4 leaves these as [to be provided separately])
- Codex review run after all 5 sessions merge
- App icon + feature graphic (1024×500) — designer asset, flagged in P4

## Design decisions logged by agents (for orchestrator awareness)

**P3 (A6):** Seed script needs 2 extra SA keys (FIREBASE_DEV_SA_KEY, FIREBASE_STAGING_SA_KEY) — IAM is per-project, single SA can't cross projects. Belt-and-braces: YUGMA_ALLOW_PROD_COMMIT=1 env var required in addition to --commit. Uses `tsc && node dist/` (not ts-node — not in devDependencies). Audit log path: /system/catalog_seed_log/runs/{seedId} under existing SEC006 rule. A12 secret check placed before ALL deploys (not just functions), so missing secret aborts before any partial state lands.

**P4 (A10):** Codex (gpt-5.5) flagged 6 extra vectors beyond the prompt — server-side secrets bundle, custom-claims drift, account-linking takeover, SIM swap, Cloudinary EXIF, Storage path-guessing — all incorporated into threat model §3/§4/§6.

**P2 (A3+A9+A11):** A3 — 7 new tests including mock that records collection-name accesses + 3 rules contract tests asserting legacy `decisionCircle` ghost path is default-denied. A9 — used `v1.FirestoreAdminClient.exportDocuments()` (Codex confirmed 2026 idiomatic path; data-plane Firestore client has no exportDocuments method); quarterly drill cadence in DR runbook. A11 — per-token send loop (not multicast) for FCM; audit row at /system/breach_alerts/history/{auto}; auto kill-switch flip >10 violations mirrors kill_switch.ts exactly. Tests: 107/107 pass (+19 from 88 baseline).

**P1 (A1+A2+A4):** ⚠️ ARCHITECTURE DEVIATION — fonts moved to `packages/lib_core/assets/fonts/` (not project-root assets/). Flutter's rootBundle.load() silently rejects parent-relative paths; Codex confirmed package idiom is correct; both apps inherit fonts via lib_core dep. Project-root `assets/fonts/subset/*.woff2` preserved for marketing site only. ⚠️ BUDGET DEVIATION — Devanagari pair is 210 KB (was ≤100 KB target). Previous subsets met budget by dropping GSUB/GPOS tables, causing silent conjunct rendering breakage. Tables restored; 210 KB is correct. PRD I6.9 AC #4 budget needs revision. ⚠️ KNOWN GAP — Mukta TTF lacks U+20B9 (₹); PDF invoice falls back silently; fix by routing rupee glyph through DM Mono in Phase B. Tests: 36/36 customer_app, 74/74 shopkeeper_app, 379/379 lib_core. Marketing build clean, zero Google Fonts CDN refs.
