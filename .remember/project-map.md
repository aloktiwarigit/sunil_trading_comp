# Project Map — Yugma Dukaan

> Wedding-furniture / almirah e-commerce. Flagship tenant: Sunil Trading Company, Ayodhya. Multi-tenant by `shopId` on every Firestore doc.

## Repo layout

```
apps/customer_app/       Flutter — families browse, chat, commit, pay
apps/shopkeeper_app/     Flutter — Sunil-bhaiya ops (inventory, orders, udhaar)
apps/marketing_site/     Astro static — sunil-trading-company.yugmalabs.ai
packages/lib_core/       Shared: adapters, models, repos, theme, locale
functions/src/           TypeScript Cloud Functions Gen 2 (Node 22, asia-south1)
tools/src/               Seeder (shop_0), cross-tenant integrity test, font subsetter
.github/workflows/       7 CI pipelines (see below)
firestore.rules          Per-shop security rules — multi-tenant isolation
_bmad-output/            BMAD planning artifacts (canonical source)
docs/                    architecture-source-of-truth.md + runbooks
```

## Tech stack

| Layer | Choice |
|---|---|
| Mobile | Flutter 3.x / Dart 3.x |
| State | Riverpod 3 + Freezed 3 + GoRouter |
| UI | Material 3 + custom YugmaThemeExtension |
| Backend | Firebase Functions Gen 2 (TypeScript) |
| DB | Firestore (offline-first, ≤30 reads/session) |
| Auth | Anon → Phone OTP (FirebaseAuth adapter) |
| Media | Cloudinary Free (catalog images), Firebase Storage (voice notes) |
| Marketing | Astro (ADR-011, NOT Flutter Web) |
| Monorepo | melos (preferred over pubspec workspaces) |
| CI gate | Codex CLI (cross-model), GitHub Actions |

## Key entry points

| What | File |
|---|---|
| Customer app boot | `apps/customer_app/lib/main.dart` |
| Customer router | `apps/customer_app/lib/routes/router.dart` |
| Shopkeeper app boot | `apps/shopkeeper_app/lib/main.dart` |
| Shopkeeper router | `apps/shopkeeper_app/lib/routes/router.dart` |
| lib_core barrel | `packages/lib_core/lib/lib_core.dart` |
| Functions index | `functions/src/index.ts` |
| Marketing site | `apps/marketing_site/astro.config.mjs` |

## Build / test commands (melos)

```bash
melos bootstrap            # install deps across all packages
melos run build_runner     # Freezed + Riverpod codegen
melos run analyze          # static analysis (--fatal-warnings)
melos run format           # dart format check
melos run test             # all unit tests
melos run test:cross-tenant # THE PR-blocking cross-tenant test
melos run dev:customer     # run customer app
melos run dev:shopkeeper   # run shopkeeper app
```

## Cloud Functions (11 deployed)

Exported from `functions/src/index.ts` — names match Firebase deployed identifiers exactly.

| Exported name | File | Purpose |
|---|---|---|
| `killSwitchOnBudgetAlert` | `kill_switch.ts` | Emergency halt all writes (Firestore trigger) |
| `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore trigger → GitHub Actions `workflow_dispatch` on theme change |
| `sendUdhaarReminder` | `send_udhaar_reminder.ts` | Scheduled daily 09:00 IST — SMS/WhatsApp reminder (RBI-guardrailed) |
| `shopDeactivationSweep` | `shop_deactivation_sweep.ts` | Scheduled daily 02:00 IST — DPDP lifecycle + purge |
| `phoneAuthQuotaMonitor` | `phone_auth_quota_monitor.ts` | Scheduled daily 10:00 IST — per-shop SMS cap watchdog |
| `multiTenantAudit` | `multi_tenant_audit.ts` | Scheduled weekly Sun 03:00 IST — cross-tenant sentinel |
| `joinDecisionCircle` | `join_decision_circle.ts` | HTTPS Callable — HMAC-gated DC membership |
| `mediaCostMonitor` | `media_cost_monitor.ts` | Scheduled daily 11:00 IST — Cloudinary spend alerting |
| `generateWaMeLink` | `generate_wa_me_link.ts` | HTTPS Callable — WhatsApp deep-link builder |
| `provisionNewShop` | `provision_new_shop.ts` | HTTPS Callable — admin-only, `yugmaAdmin` claim required |
| `aggregateCostAttribution` | `aggregate_cost_attribution.ts` | Scheduled daily 12:00 IST — per-shop cost rollup |

## CI workflows

| File | Scope | Trigger |
|---|---|---|
| `ci-flutter.yml` | analyze + test + APK smoke (customer only) | PR/push to main |
| `ci-cross-tenant-test.yml` | cross_tenant_integrity_test | PR/push to main |
| `cloud-functions-ci.yml` | TS typecheck + Jest | PR/push to main |
| `marketing-ci.yml` | Astro build | PR/push to main |
| `codex-review-gate.yml` | Codex cross-model review | PR to main |
| `deploy-staging.yml` | Deploy to staging Firebase | merge to main |
| `deploy-production.yml` | Deploy to prod Firebase | manual trigger |

## The Three Adapters (never bypass)

- `AuthProvider` — `packages/lib_core/lib/src/adapters/auth_provider.dart`
- `CommsChannel` — `packages/lib_core/lib/src/adapters/comms_channel.dart`
- `MediaStore` — `packages/lib_core/lib/src/adapters/media_store.dart`
