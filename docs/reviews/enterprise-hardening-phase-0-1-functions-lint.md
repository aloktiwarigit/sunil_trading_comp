# Enterprise Hardening — Phase 0.1: Cloud Functions Lint Gate

**Date:** 2026-04-30
**Branch:** main
**Base commit:** `351235b`
**Engineer:** Claude Sonnet 4.6 (automated)
**Purpose:** Restore the `functions/` ESLint lint gate from 9 errors → 0 errors without touching Firestore rules, app code, payment flow, CI workflows, or product behavior.

---

## Scope

Exactly 4 files changed, all within `functions/src/` or `functions/test/`:

| File | Change |
|---|---|
| `functions/src/lib/hmac_join_token.ts` | Remove useless try/catch |
| `functions/src/provision_new_shop.ts` | Fix quote style (1 string) |
| `functions/test/hmac_join_token.test.ts` | Replace 3 `require()` usages |
| `functions/test/join_decision_circle.test.ts` | Remove unused variable |

---

## Fixes Applied

### 1. `src/lib/hmac_join_token.ts:157` — `no-useless-catch`

**Before:**
```typescript
let secret: string;
try {
  secret = readSecret();
} catch (err) {
  // Re-raise — a missing secret is an operational failure, not a token
  // verification failure. Don't swallow it as `bad_signature` (that
  // would mask the real cause).
  throw err;
}
```

**After:**
```typescript
const secret = readSecret();
```

The original comment explaining why the error isn't swallowed is preserved implicitly — `readSecret()` throws directly and the caller receives it. The behavior is identical; the dead wrapper is gone.

---

### 2. `src/provision_new_shop.ts:67` — `quotes`

**Before:**
```typescript
`slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.`,
```

**After:**
```typescript
'slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.',
```

Template literal had no interpolation. ESLint config: `quotes: ['error', 'single', { avoidEscape: true }]`. No content change.

---

### 3. `test/hmac_join_token.test.ts:38,224,240` — `@typescript-eslint/no-require-imports` + `no-undef`

Three `require()` usages; two different patterns:

**Lines 224 and 240 — inline `require('crypto')`:**

```typescript
// Before (in each test body):
const crypto = require('crypto');
```

Fixed by adding a single top-level ESM import at the top of the file:
```typescript
import * as crypto from 'crypto';
```

The two inline `const crypto = require('crypto')` declarations were removed. The existing crypto usage within those tests (`.createHmac`, `.digest`) picks up the top-level import.

**Line 38 — `require('../src/lib/hmac_join_token')` inside `loadModule()`:**

```typescript
// Before:
const mod = require('../src/lib/hmac_join_token');
```

```typescript
// After:
const mod = jest.requireActual('../src/lib/hmac_join_token') as typeof import('../src/lib/hmac_join_token');
```

`jest.requireActual()` is a Jest global method (already in scope via the ESLint `globals` config), not a `require()` call. It respects `jest.resetModules()` identically to `require()` — after module registry reset, it loads a fresh instance. The type cast `as typeof import(...)` gives TypeScript correct types without a separate interface declaration. No behavioral change.

---

### 4. `test/join_decision_circle.test.ts:82` — `@typescript-eslint/no-unused-vars`

**Before:**
```typescript
const emptySnap = { empty: true, docs: [], size: 0 };
const emptyDocSnap = { exists: false };
const q: any = { where: () => q, get: async () => emptySnap };
```

**After:**
```typescript
const emptySnap = { empty: true, docs: [], size: 0 };
const q: any = { where: () => q, get: async () => emptySnap };
```

`emptyDocSnap` was declared but never referenced anywhere in the file. Removed outright — no underscore-prefix workaround needed.

---

## Verification Results

| Command | Result |
|---|---|
| `cd functions; npm run lint` | ✅ **PASS — 0 errors, 0 warnings** (was: 9 errors) |
| `cd functions; npm run build` | ✅ PASS |
| `cd functions; npm test` | ✅ PASS — 64/64 (all 7 suites green) |

### `npm run lint` output
```
(no output — exit 0)
```

### `npm test` output
```
PASS test/phone_auth_quota_monitor.test.ts
PASS test/aggregate_cost_attribution.test.ts
PASS test/kill_switch.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/join_decision_circle.test.ts
PASS test/provision_new_shop.test.ts
PASS test/hmac_join_token.test.ts

Test Suites: 7 passed, 7 total
Tests:       64 passed, 64 total
Time: 30.336 s
```

---

## Git Diff Scope

```
functions/src/lib/hmac_join_token.ts
functions/src/provision_new_shop.ts
functions/test/hmac_join_token.test.ts
functions/test/join_decision_circle.test.ts
```

No other source files modified. (`.remember/remember.md` and `snap_now2.png` appear in `git diff --name-only` but were already dirty before this slice — present in the session-start git status.)

---

## Status

**Ready for Codex review.** Lint gate restored. No product behavior changed. No Firestore rules, app code, payment flow, or CI workflows touched.

**Next slice:** Phase 0.2 — wire Firestore emulator into `tools/test:rules` CI step (environment-only failure in baseline §7c).
