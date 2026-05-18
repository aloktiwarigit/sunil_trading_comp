# Runbook: Operator Invite & Provisioning

**Scope:** How a new operator (beta/munshi) is invited by bhaiya and provisioned into the system via the `signupNewOperator` Cloud Function.

---

## 1. Bhaiya creates a pending invite (Settings screen)

1. Bhaiya opens **Settings → Operators → Add Operator**.
2. Fills in: **Name**, **Email** (the exact Google account the invitee will use to sign in), **Role** (beta / munshi).
3. Both fields must be non-empty — the confirm button is disabled otherwise.
4. On confirm, a pending invite doc is written:

```
/shops/{shopId}/operators/pending_{timestamp}
```

with fields:
```json
{
  "displayName": "Rahul Tiwari",
  "email": "rahul@gmail.com",
  "role": "beta",
  "status": "pending_invite",
  "addedAt": "<server timestamp>",
  "shopId": "sunil-trading-company"
}
```

5. A SnackBar confirms: `आमंत्रण भेजा गया — rahul@gmail.com को साइन-इन के बाद activate होगा`.

The operator **cannot log in yet** — the pending doc is a pre-registration marker only. Custom claims are not set at this point.

---

## 2. Self-service provisioning via `signupNewOperator`

When the invitee signs in to the shopkeeper app with the invited Google account:

1. `OpsAuthController` (apps/shopkeeper_app/lib/features/auth/auth_controller.dart) inspects the new user's custom claims via `getTokenClaims(forceRefresh: true)`.
2. The user has NO `shopId` claim yet — they were just provisioned in Firebase Auth via Google Sign-In, but `signupNewOperator` has not been called yet.
3. The state resolves to `OpsAuthStatus.unauthorized` (per the B3 fix: no `shopId` claim = unauthorized; the controller does NOT fall back to the flagship shop).
4. The sign-in screen UI surfaces a "Just a moment — provisioning your access" affordance and calls the `signupNewOperator` HTTPS callable.
5. The function ([functions/src/signup_new_operator.ts](../../functions/src/signup_new_operator.ts)):
   - Verifies the caller is Google-signed, has a verified email, and does NOT already hold a `{shopId, role}` claim (idempotent recovery path otherwise).
   - Uses a `collectionGroup('operators')` query to find a pending invite with `status == 'pending_invite' && email == callerEmail`.
   - If no match: returns `{ provisioned: false, reason: 'no_invite' }`. The app surfaces the standard "not authorized" state.
   - If a match is found:
     1. Creates `/shops/{shopId}/operators/{firebaseUid}` with `{uid, shopId, role, displayName, email, joinedAt, status: 'active'}` via Admin SDK (bypasses rules).
     2. Sets `{shopId, role}` custom claims on the user via `admin.auth().setCustomUserClaims(uid, ...)`.
     3. Deletes the `pending_{timestamp}` invite doc in the same batch.
     4. Writes an audit row at `/system/operator_provisioning_log/{shopId}/{auto-id}`.
   - Returns `{ provisioned: true, shopId, role }`.
6. The app then asks the user to sign out and back in (or calls `getIdToken(true)` to force a refresh) so the new claims propagate. After the refresh, `OpsAuthController` resolves to `authorized`.

---

## 3. Why a callable, not a Firebase Auth blocking trigger

Firebase Functions v2 supports `beforeUserCreated` / `beforeUserSignedIn` identity blocking triggers, but they require **Google Cloud Identity Platform (GCIP)** — a paid Firebase upgrade.

Per Yugma Dukaan's free-tier posture (`CLAUDE.md` — "free features only — never recommend paid SaaS/APIs"), we use an HTTPS callable invoked by the client after Google Sign-In. Security is unchanged:

- Custom claims are still set server-side via Admin SDK only. Clients never set claims.
- The Firestore rule for `/shops/{shopId}/operators` requires `callerRole() == 'bhaiya'` for client writes — bhaiya creates the pending invite, the function (Admin SDK) promotes it.
- App Check is enforced on the callable (same posture as `provisionNewShop` and `generateWaMeLink`).

If the project is ever upgraded to GCIP, `signupNewOperator` can be re-shaped as a `beforeUserCreated` trigger without UI changes — the call site (`OpsAuthController`) simply becomes vestigial.

---

## 4. Manual provisioning fallback (admin emergency only)

If `signupNewOperator` is unavailable (function not deployed in a fresh environment, or a one-off recovery), Yugma admin can provision manually:

**Step A — Create the operators doc (Firebase Console or Admin SDK):**
```
/shops/{shopId}/operators/{firebase_uid}
{
  "uid": "<firebase_uid>",
  "displayName": "Rahul Tiwari",
  "email": "rahul@gmail.com",
  "role": "beta",
  "shopId": "sunil-trading-company",
  "status": "active",
  "joinedAt": <now>
}
```

**Step B — Set custom claims via Admin SDK (Node script or Cloud Shell):**
```js
await admin.auth().setCustomUserClaims(uid, { role: 'beta', shopId: 'sunil-trading-company' });
```

**Step C — Ask the operator to sign out and back in** to receive a fresh token with the new claims. Without this, Firestore rules will deny their writes.

**Step D — Delete the `pending_*` marker doc** from `/shops/{shopId}/operators/`.

If the operator doc already exists but the claim was never set (e.g., from a previous botched provisioning), `signupNewOperator` enters its **claim-reissue** path: it re-runs `setCustomUserClaims`, deletes any leftover pending invite, and returns `{ reissued: true }`. No manual recovery needed.

---

## 5. Security invariants (non-negotiable)

- **Client code never sets custom claims.** Claims are server-side only (Admin SDK from Cloud Functions or the Firebase Console).
- The Firestore rule `allow create, update` on `/shops/{shopId}/operators/{operatorUid}` requires `callerRole() == 'bhaiya'`. Only bhaiya can write pending invite markers from a client.
- The top-level `/operators/{uid}` collection is written by the Cloud Function only (`allow write: if false` for clients).
- `OpsAuthController` (apps/shopkeeper_app/lib/features/auth/auth_controller.dart) treats a missing `shopId` claim as **unauthorized** — it does NOT fall back to `ShopIdProvider.flagshipShopId`. This closes the previous cross-tenant probe attack window where any signed-in Google user could resolve against the flagship shop's operator doc. Tests pin this contract in `tools/src/cross_tenant_integrity.test.ts` (the "B3 — operator-doc tenant isolation" describe block).
- `signupNewOperator` rejects non-Google sign-ins, unverified emails, and (defense-in-depth) tokens lacking an email field. The pending-invite document is the authorization anchor — without it, no provisioning happens regardless of who calls.

---

## 6. Where to look in code

| Component | Path |
|---|---|
| Callable function | `functions/src/signup_new_operator.ts` |
| Export wiring | `functions/src/index.ts` |
| Function tests | `functions/test/signup_new_operator.test.ts` |
| Pending-invite UI | `apps/shopkeeper_app/lib/features/settings/settings_screen.dart` |
| Auth state machine | `apps/shopkeeper_app/lib/features/auth/auth_controller.dart` |
| Operator-doc rule | `firestore.rules` → `/shops/{shopId}/operators/{operatorUid}` |
| Operator tenant tests | `tools/src/cross_tenant_integrity.test.ts` (B3 describe block) |
