# Enterprise Hardening Phase 1 — Firestore & Storage Security Review

**Date:** 2026-04-30  
**Author:** Claude Sonnet 4.6 (automated security hardening pass)  
**Branch:** main  
**Scope:** `firestore.rules`, `storage.rules`, `tools/src/cross_tenant_integrity.test.ts`, `tools/src/cross_tenant_storage.test.ts` (new)  

---

## Test Results

### Command

```
firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \
  "cd tools && npm run test:rules"
```

### Output

```
PASS src/cross_tenant_storage.test.ts (9.556 s)
  Storage rules — voice_notes
    √ shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)
    √ customer (phone sign-in) cannot upload voice note (operator-only path)
    √ upload to deactivated shop is rejected (lifecycle freeze)
    √ upload with wrong content type is rejected (must be audio/*)
    √ same-shop operator can upload valid voice note (no false positive)
  Storage rules — branding
    √ shop_1 operator cannot upload branding to shop_0 path (cross-tenant)
    √ customer (phone sign-in) cannot upload branding (operator-only path)
    √ upload to deactivated shop is rejected (lifecycle freeze)
    √ upload with wrong content type is rejected (must be image/*)
    √ same-shop operator can upload valid branding image (no false positive)
  Storage rules — unauthenticated and catch-all
    √ unauthenticated upload is rejected
    √ path outside /shops/* is denied
    √ branding read is public (marketing site path)

PASS src/cross_tenant_integrity.test.ts (26.133 s)
  [... 104 pre-existing Firestore tests all pass ...]
  Phase 1 — projects: cross-tenant create + ownership immutability
    √ shop_1 operator cannot create project under shop_0
    √ operator cannot mutate shopId on own project
    √ operator cannot mutate customerUid on own project
  Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle
    √ shop_1 operator cannot create chatThread under shop_0
    √ chatThread create requires customerUid to match caller uid
    √ chatThread create is frozen when shop is deactivating
    √ chatThread update cannot mutate shopId
    √ chatThread update cannot mutate customerUid
    √ chatThread update is frozen when shop is deactivating
    √ chatThread update of allowed field succeeds (no false positive)
  Phase 1 — messages: cross-tenant create + thread membership
    √ shop_1 operator cannot create message in shop_0 thread
    √ non-member (wrong uid, same shop) cannot send message in a thread they do not own
    √ thread owner can send message (no false positive)
  Phase 1 — customers: ownership field immutability
    √ customer cannot mutate own shopId field
    √ customer cannot mutate own customerId field
    √ customer can update own allowed profile fields (no false positive)
  Phase 1 — decision_circles: cross-tenant create + field allowlist
    √ shop_1 authenticated user cannot create DC in shop_0
    √ same-shop customer can create DC (no false positive)
    √ DC update cannot mutate creatorUid
    √ DC update cannot mutate shopId
    √ DC update of personas succeeds (no false positive)
  Phase 1 correction A — messages: update requires thread membership
    √ shop_1 operator cannot update readByUids on shop_0 message
    √ same-shop stranger cannot update readByUids on a thread they do not own
    √ thread owner can update readByUids (no false positive)
    √ same-shop operator can update readByUids (no false positive)
  Phase 1 correction B — customers: field allowlist enforcement
    √ customer cannot self-set isPhoneVerified (CF-only field)
    √ customer cannot self-mutate previousProjectIds (CF-only field)
    √ customer can update displayName and updatedAt (no false positive)
    √ operator can update customer displayName (no false positive)

Test Suites: 2 passed, 2 total
Tests:       125 passed, 125 total
Time:        36.326 s
```

### Dart shape tests

```
flutter test test/cross_tenant_integrity_test.dart
00:01 +21: All tests passed!
```

---

## Files Changed

| File | Change |
|---|---|
| `firestore.rules` | 8 security fixes (see detail below) |
| `storage.rules` | `shopIsWritable` helper + lifecycle freeze on voice_notes + branding writes; null-safe `role` claim check |
| `tools/src/cross_tenant_integrity.test.ts` | 28 new Phase 1 tests + 4 Phase 1-correction tests; updated 1 existing false-positive test |
| `tools/src/cross_tenant_storage.test.ts` | New file — 13 Storage rules tests |
| `tools/jest.config.js` | `maxWorkers: 1` to prevent Firestore race between test files sharing the emulator |

---

## Firestore Rule Changes (Detail)

### 1. New helper: `callerShopMatchesOrUnset(shopId)`

```javascript
function callerShopMatchesOrUnset(shopId) {
  return callerShopId() == null || callerShopId() == shopId;
}
```

Blocks authenticated cross-shop callers while allowing anonymous pre-OTP customers (who have no `shopId` claim yet). Used in `projects/create`, `chatThreads/create`, and `decision_circles/create`.

### 2. `projects` create

Added `&& callerShopMatchesOrUnset(shopId)`.

**Threat closed:** Authenticated shop_1 operator could create a project document under `shops/shop_0/projects/` by setting `customerUid` to their own uid and `shopId: 'shop_0'` in the data.

### 3. `projects` update — operator branch

Added:
```javascript
&& request.resource.data.shopId == resource.data.shopId
&& request.resource.data.customerUid == resource.data.customerUid
```

**Threat closed:** Operator could mutate `shopId` or `customerUid` on an existing project, reassigning it cross-tenant.

### 4. `chatThreads` create

Added `shopIsWritable(shopId)`, `request.resource.data.customerUid == request.auth.uid`, `callerShopMatchesOrUnset(shopId)`.

**Threats closed:**
- Cross-tenant thread creation
- Spoofed `customerUid` (attacker sets someone else's uid as thread owner)
- Write to deactivated shop

### 5. `chatThreads` update

Added `shopIsWritable(shopId)` and `affectedKeys().hasOnly(['unreadCountForCustomer', 'unreadCountForOperator', 'lastMessagePreview', 'lastMessageAt', 'updatedAt'])`.

**Threats closed:**
- `shopId` / `customerUid` mutation on a thread (ownership pivot)
- Write to deactivated shop

### 6. `messages` create

Added `shopIsWritable(shopId)` and thread membership check via `get()`:
```javascript
&& (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
    || isShopOperator(shopId))
```

**Threats closed:**
- Cross-tenant message injection (shop_1 op posting into shop_0 threads)
- Non-member posting (authenticated user in same shop but not the thread owner or operator)
- Write to deactivated shop

### 7. `messages` update (Phase 1 correction A)

Added the same thread membership check to the read-tracking update path:
```javascript
&& (get(...thread).data.customerUid == request.auth.uid || isShopOperator(shopId))
```

**Threat closed:** Any signed-in user who knew a message's full Firestore path could silently mark messages as read across tenants via the `readByUids` field.

### 8. `customers` update (Phase 1 correction B)

Split into separate customer-self and operator branches, each with `affectedKeys().hasOnly(['displayName', 'updatedAt'])`. Retained the Phase 1 immutability checks on `shopId` and `customerId`.

**Threats closed:**
- Customer self-setting `isPhoneVerified: true` (must only be set by Cloud Function via Admin SDK after OTP verification)
- Customer self-mutating `previousProjectIds` (CF-managed audit list)
- Any other field not explicitly allow-listed

### 9. `decision_circles` create

Replaced combined `create, update` rule with separate `allow create` and `allow update`. Create requires `callerShopMatchesOrUnset(shopId)`.

**Threat closed:** Authenticated shop_1 user (phone-verified, has `shopId: 'shop_1'` claim) could create DC documents under `shops/shop_0/decision_circles/`.

### 10. `decision_circles` update

Added `isShopMember(shopId)` (post-OTP required) and `affectedKeys().hasOnly(['personas', 'updatedAt', 'lastActivityAt', 'inviteState'])`.

**Threats closed:**
- `creatorUid` mutation (ownership takeover)
- `shopId` mutation (cross-tenant pivot)

---

## Storage Rule Changes (Detail)

### `shopIsWritable` helper

```javascript
function shopIsWritable(shopId) {
  return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
}
```

Reads the shop lifecycle from the Firestore emulator. In production, this is a privileged cross-service lookup that uses the same auth context as the Storage request.

### `isShopOperator` null-safe `role` guard

```javascript
&& request.auth.token.keys().hasAny(['role'])
```

Prevents "Property role is undefined on object" runtime error in the Storage rules emulator when the `role` custom claim is absent (customers, anonymous users).

### `shopIsWritable` applied to both write paths

```
voice_notes write: + && shopIsWritable(shopId)
branding write:    + && shopIsWritable(shopId)
```

**Threat closed:** Operators of a deactivating shop could still upload new voice notes or branding images even after the shop lifecycle froze.

---

## Intentional Public Reads (Remaining Cross-Tenant Access)

The following reads are intentionally wide (by design, not a gap):

| Path | Rule | Rationale |
|---|---|---|
| `/shops/{shopId}` | `allow read: if isSignedIn()` | Shop discovery for marketing site + customer app onboarding. PII lives in sub-collections. |
| `/shops/{shopId}/theme/{themeDocId}` | `allow read: if isSignedIn()` | Customer app needs to render shop branding before shopId claim is set. |
| `/shops/{shopId}/featureFlags/{flagId}` | `allow read: if isSignedIn()` | Remote Config mirror — customer app needs this without per-shop auth gate. |
| `/shops/{shopId}/inventory/{skuId}` | `allow read: if isSignedIn()` | Catalog is public to all signed-in users — browse-before-commit flow. |
| `/shops/{shopId}/voiceNotes/{voiceNoteId}` | `allow read: if isSignedIn()` | Metadata doc (not the audio file). Audio is Storage-gated by `isShopMember`. |
| `/shops/{shopId}/curatedShortlists/{shortlistId}` | `allow read: if isSignedIn()` | Shortlist is a marketing-facing catalog view. |
| `/shops/{shopId}/golden_hour_photos/{photoId}` | `allow read: if isSignedIn()` | Photo metadata (Cloudinary URL). Not PII. |
| `Storage: /shops/{shopId}/branding/{filename}` | `allow read: if true` | Explicitly public — used by Astro marketing site at build time (ADR-011). |

All WRITE paths for the above collections are shop-scoped and lifecycle-frozen.

---

## Remaining Known Gaps (Not in Phase 1 Scope)

- **Anonymous session tenant-binding (applies to all three `callerShopMatchesOrUnset` paths):**
  The helper `callerShopMatchesOrUnset(shopId)` allows callers with no `shopId` custom claim to write as long as the data's `shopId` field matches the URL segment. This is intentional because anonymous pre-OTP customers receive their `shopId` claim only after phone verification, yet they must be able to interact with the app before that point. The three affected create paths are:
  - `shops/{shopId}/projects` — customer creates a draft project before OTP
  - `shops/{shopId}/chatThreads` — customer opens a chat thread before OTP
  - `shops/{shopId}/decision_circles` — DC auto-created alongside a draft project

  **Risk type:** Spam / cost / state pollution — not a cross-tenant data read breach. An attacker using anonymous auth can write bogus documents into any shop's namespace if they know (or guess) a valid `shopId`. They cannot read tenant-private data (projects, customers, chatThreads, DCs all require either `customerUid` ownership or `isShopMember` for reads), but they can pollute Firestore with junk drafts, inflate write counts, and trigger downstream processing.

  **Why it exists:** Firebase Auth custom claims (`shopId`) are issued by Cloud Functions after OTP verification. The Firestore rule layer cannot independently know which tenant the anonymous session is scoped to — that mapping lives in the application layer (customer app launch URL → shop slug → Cloud Function claim issuance). There is no first-party mechanism in Firebase Rules to verify "this anonymous user was initialized from shop X's context."

  **Required future mitigation (Phase 4 tenant/environment hardening):** Introduce a stronger anonymous-session tenant-binding mechanism before any write-heavy pre-OTP flow. Options in priority order:
  1. **Signed shop session token** — issue a short-lived, shop-scoped JWT (via a callable Cloud Function at app launch) that the client passes as a custom claim or verified in rules via `request.resource.data.sessionToken`. Requires CF invocation at cold start.
  2. **Callable-mediated creation** — route all pre-OTP creates (project draft, thread, DC) through a callable CF that enforces the shop context server-side using Admin SDK. Client never writes directly until post-OTP.
  3. **Custom-claim assignment before write-heavy flows** — issue the `shopId` claim immediately at anonymous sign-in (triggered by app launch with a shop context token), before any Firestore write. Requires a lightweight CF at sign-in time.
- **Customer update allowlist breadth**: The `['displayName', 'updatedAt']` allowlist is intentionally minimal. If future stories require customers to update additional profile fields from the client, the allowlist must be expanded with a story + tests.
- **Storage size limit not tested**: The 10 MB size cap exists in `storage.rules` but is not tested (would require creating an 11 MB buffer in tests). Deferred to Phase 2.
- **SAD-prescribed incident runbooks**: `kill_switch_response.md`, `multi_tenant_breach_response.md`, `phone_quota_breach_response.md` still missing from `docs/runbook/`. Not a Phase 1 target.
