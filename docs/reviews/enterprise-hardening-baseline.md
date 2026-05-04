# Enterprise Hardening — Phase 0 Baseline

**Date:** 2026-04-30  
**Branch:** main  
**Commit:** `351235b`  
**Engineer:** Claude Sonnet 4.6 (automated)  
**Purpose:** Establish a reproducible gate-by-gate baseline before any hardening changes are applied.

---

## Environment

| Item | Value |
|---|---|
| OS | Windows 11 Pro 10.0.26200 |
| Shell | PowerShell 5.1 (bash for non-.bat tools) |
| Flutter/Dart | fvm-pinned (bootstrapped via `flutter pub get`) |
| melos | 6.3.3 (installed as Dart global package — **not on system PATH**; must be invoked via `dart pub global run melos` or by adding `%LOCALAPPDATA%\Pub\Cache\bin` to PATH) |
| Node | system default |
| Firebase emulator | **not running** (no `firebase emulators:start` in this environment) |

---

## Repo Structure — Entry Points

| Entry Point | Type | Path |
|---|---|---|
| customer_app | Flutter app | `apps/customer_app/` |
| shopkeeper_app | Flutter app | `apps/shopkeeper_app/` |
| marketing_site | Astro static | `apps/marketing_site/` |
| lib_core | Shared Dart library | `packages/lib_core/` |
| Cloud Functions | TypeScript / Node 22 | `functions/` |
| Dev tooling | TypeScript (seeder, font subsetter) | `tools/` |
| CI pipelines | GitHub Actions | `.github/workflows/` (7 files) |

---

## Command Results

### 1. `melos bootstrap`

```
dart pub global run melos bootstrap
```

| Result | PASS |
|---|---|

All 3 packages resolved. Extensive "newer versions incompatible with dependency constraints" notices — these are informational (locked by pubspec constraints) and expected. `analyzer_plugin`, `lib_core`, and `record` are intentionally overridden via `pubspec_overrides.yaml`.

---

### 2. `melos run build_runner`

```
dart pub global run melos run build_runner
```

| Result | PASS |
|---|---|

- `lib_core`: **48 outputs written** (Freezed models, Riverpod generators, json_serializable). Full rebuild.
- `customer_app`: 0 outputs (already up to date, ~193s).
- `shopkeeper_app`: 0 outputs (already up to date, ~189s).

---

### 3. `melos run analyze`

```
dart pub global run melos run analyze
```

| Result | PASS (exit 0) |
|---|---|

`--fatal-warnings` is set; only `info`-level diagnostics produced. No `warning` or `error` level found.

**Issue counts (all `info`, non-blocking):**

| Package | Issues |
|---|---|
| lib_core | 540 |
| shopkeeper_app | 636 |
| customer_app | 258 |
| **Total** | **1,434** |

**Dominant categories:**
- `public_member_api_docs` — missing public API documentation (majority)
- `require_trailing_commas` — style (majority)
- `discarded_futures` — unawaited futures (potential correctness concern in production code)
- `depend_on_referenced_packages` — transitive package use without explicit dependency (e.g. `firebase_auth`, `logging`, `meta` imported directly in `customer_app/lib/main.dart` without being listed in `pubspec.yaml`)
- `always_use_package_imports` — relative imports used instead of `package:` URIs
- `avoid_types_as_parameter_names` — one instance in `customer_app`
- `sort_pub_dependencies` — pubspec ordering

> **Note:** `discarded_futures` and `depend_on_referenced_packages` are the only categories with production-correctness implications. All others are style/documentation.

---

### 4. `melos run format`

```
dart pub global run melos run format
```

| Result | PASS |
|---|---|

```
[customer_app]: Formatted 29 files (0 changed)
[shopkeeper_app]: Formatted 33 files (0 changed)
[lib_core]: Formatted 150 files (0 changed)
```

All Dart files are already correctly formatted.

---

### 5. `melos run test`

```
dart pub global run melos run test
```

| Result | PASS |
|---|---|

| Package | Passed | Skipped |
|---|---|---|
| lib_core | 344 | 13 |
| shopkeeper_app | 54 | 3 |
| customer_app | 26 | 4 |
| **Total** | **424** | **20** |

No failures. Run time ~2m20s (dominated by lib_core).

---

### 6. `melos run test:cross-tenant`

```
dart pub global run melos run test:cross-tenant
```

| Result | PASS |
|---|---|

```
00:00 +21: All tests passed!
```

21 cross-tenant integrity tests green. This is the PR-blocking gate (ADR-012). It verifies:
- Every model carries `shopId`
- Shop lifecycle state machine restrictions
- Project zero-commission invariant (`amountReceivedByShop == totalAmount`)
- Field partition (customer / operator / system patch types)
- UdhaarLedger RBI guardrails (default opt-in=false, cadence cap, count cap)
- ProjectRepo write-time partition enforcement

---

### 7. `cd tools; npm ci; npm run build; npm run test:rules`

#### 7a. `npm ci` (tools)

| Result | PASS |
|---|---|

12 vulnerabilities (2 low, 9 moderate, 1 critical) in dev dependencies. `node_modules` installed. Known issue with `inflight` and `glob` deprecations.

#### 7b. `npm run build` (tools)

| Result | PASS |
|---|---|

TypeScript compiled cleanly (`tsc`).

#### 7c. `npm run test:rules` (tools)

| Result | **FAIL** |
|---|---|
| **Root cause** | Firestore emulator not running |
| **Classification** | **Environment** |

```
TypeError: fetch failed
  at loadFirestoreRules (node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
  at initializeTestEnvironment (cross_tenant_integrity.test.ts:42:13)
Cause: connect ECONNREFUSED 127.0.0.1:8080
```

`@firebase/rules-unit-testing` requires the Firestore emulator on `localhost:8080`. Every test in `tools/src/cross_tenant_integrity.test.ts` fails at `beforeAll()` setup for this reason — **not a code defect**.

**To unblock locally:**
```bash
firebase emulators:start --only firestore
# then in another terminal:
cd tools && npm run test:rules
```

**To unblock in CI:** The `ci-cross-tenant-test.yml` workflow must start the emulator before running this suite.

---

### 8. `cd functions; npm ci; npm run lint; npm run build; npm test`

#### 8a. `npm ci` (functions)

| Result | PASS |
|---|---|

#### 8b. `npm run lint` (functions)

| Result | **FAIL** |
|---|---|
| **Root cause** | 9 ESLint errors in source and test files |
| **Classification** | **Code** |

Full error list:

```
functions/src/lib/hmac_join_token.ts:157:3
  error  Unnecessary try/catch wrapper  no-useless-catch

functions/src/provision_new_shop.ts:67:9
  error  Strings must use singlequote  quotes

functions/test/hmac_join_token.test.ts:38:17
  error  A `require()` style import is forbidden  @typescript-eslint/no-require-imports
  error  'require' is not defined                 no-undef
functions/test/hmac_join_token.test.ts:224:20
  error  A `require()` style import is forbidden  @typescript-eslint/no-require-imports
  error  'require' is not defined                 no-undef
functions/test/hmac_join_token.test.ts:240:20
  error  A `require()` style import is forbidden  @typescript-eslint/no-require-imports
  error  'require' is not defined                 no-undef

functions/test/join_decision_circle.test.ts:82:13
  error  'emptyDocSnap' is assigned a value but never used  @typescript-eslint/no-unused-vars

✖ 9 problems (9 errors, 0 warnings)
```

**Breakdown:**

| File | Error | Fix |
|---|---|---|
| `src/lib/hmac_join_token.ts:157` | `no-useless-catch` — try/catch that only re-throws | Remove the wrapper or add handling |
| `src/provision_new_shop.ts:67` | `quotes` — double-quoted string literal | Change to single-quote |
| `test/hmac_join_token.test.ts:38,224,240` | `require()` imports forbidden — should use ESM `import` | Convert `require()` to `import` |
| `test/join_decision_circle.test.ts:82` | `emptyDocSnap` assigned but never used | Prefix with `_` or remove |

#### 8c. `npm run build` (functions)

| Result | PASS |
|---|---|

TypeScript compiled cleanly despite lint errors (lint and build are independent steps).

#### 8d. `npm test` (functions)

| Result | PASS |
|---|---|

```
Test Suites: 7 passed, 7 total
Tests:       64 passed, 64 total
Time:        4.749s
```

All 64 function unit tests pass.

---

### 9. `cd apps/marketing_site; npm ci; npm run build`

#### 9a. `npm ci` (marketing_site)

| Result | PASS |
|---|---|

16 vulnerabilities (2 low, 12 moderate, 1 high, 1 critical) in dev dependencies.

#### 9b. `npm run build` (marketing_site)

| Result | PASS |
|---|---|

```
15:35:29 [build] 2 page(s) built in 774ms
15:35:29 [build] Complete!
```

Build uses fallback shop data (`No FIREBASE_MARKETING_READONLY_SA_JSON — using fallback data.`). This is expected in local dev without the Firebase service account JSON set. Static output: 2 pages.

---

## Summary Table

| # | Command | Result | Classification |
|---|---|---|---|
| 1 | `melos bootstrap` | ✅ PASS | — |
| 2 | `melos run build_runner` | ✅ PASS | — |
| 3 | `melos run analyze` | ✅ PASS (1,434 infos) | — |
| 4 | `melos run format` | ✅ PASS | — |
| 5 | `melos run test` | ✅ PASS (424/444) | — |
| 6 | `melos run test:cross-tenant` | ✅ PASS (21/21) | — |
| 7a | `tools: npm ci` | ✅ PASS | — |
| 7b | `tools: npm run build` | ✅ PASS | — |
| 7c | `tools: npm run test:rules` | ❌ FAIL | **Environment** — Firestore emulator not running |
| 8a | `functions: npm ci` | ✅ PASS | — |
| 8b | `functions: npm run lint` | ❌ FAIL | **Code** — 9 ESLint errors |
| 8c | `functions: npm run build` | ✅ PASS | — |
| 8d | `functions: npm test` | ✅ PASS (64/64) | — |
| 9a | `marketing_site: npm ci` | ✅ PASS | — |
| 9b | `marketing_site: npm run build` | ✅ PASS | — |

**2 failures. 13 passes.**

---

## Known Environment Note

`melos` is not on the Windows system PATH. It is installed as a Dart global package (`~\AppData\Local\Pub\Cache\bin\melos.bat`). All melos commands must be run via `dart pub global run melos <cmd>` or the PATH must be extended. CI pipelines should add this directory to `PATH` if using shell steps directly.

---

## Recommended First Implementation Slice

**Slice 1: Fix `functions/` ESLint lint gate (9 errors — code issue, highest CI impact)**

This is the single most actionable blocker. The lint gate is defined in `ship.yml` and blocks every PR. All 9 errors are small, isolated, and mechanical:

1. `src/lib/hmac_join_token.ts:157` — remove useless try/catch wrapper
2. `src/provision_new_shop.ts:67` — change double-quote to single-quote
3. `test/hmac_join_token.test.ts:38,224,240` — convert 3 `require()` calls to ESM `import`
4. `test/join_decision_circle.test.ts:82` — prefix `emptyDocSnap` with `_` or delete it

Estimated effort: 15–20 minutes. Zero blast radius (test file and one src file). Restores the CI lint gate to green.

**Slice 2: Wire Firestore emulator into `tools/test:rules` CI step (environment)**

Once Slice 1 is merged, the next blocker is the rules-unit-testing suite. This requires:
- Starting `firebase emulators:start --only firestore` before running `npm run test:rules` in CI
- The `ci-cross-tenant-test.yml` workflow should already handle this — verify it does

Estimated effort: 30 minutes (CI YAML change + local verification).

**Slice 3 (deferred): Analyze info backlog**

1,434 info-level issues are non-blocking but include `discarded_futures` (unawaited futures in production UI code — potential data-loss risk) and `depend_on_referenced_packages` (undeclared transitive deps that can break on pub upgrade). These should be resolved before the first external tenant onboarding.

---

*Phase 0 complete. Awaiting review before Phase 1.*
