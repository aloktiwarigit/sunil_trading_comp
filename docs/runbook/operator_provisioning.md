# Runbook: Operator Invite & Provisioning

**Scope:** How a new operator (beta/munshi) is invited by bhaiya and provisioned into the system.

---

## 1. Bhaiya creates a pending invite (Settings screen)

1. Bhaiya opens **Settings → Operators → Add Operator**.
2. Fills in: **Name**, **Email** (Google account the invitee will use), **Role** (beta / munshi).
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

## 2. Automated provisioning (signupNewOperator Cloud Function)

When the invitee signs in with Google using the invited email address:

1. The `signupNewOperator` Cloud Function (CF-4, `functions/src/signupNewOperator.ts`) fires on `auth.user().onCreate`.
2. It queries `/shops/{shopId}/operators` for a doc where `email == newUser.email && status == 'pending_invite'`.
3. On match:
   - Creates `/shops/{shopId}/operators/{firebase_uid}` with `{displayName, email, role, shopId, status: 'active', createdAt}`.
   - Issues custom claims via Admin SDK: `admin.auth().setCustomUserClaims(uid, { role, shopId })`.
   - Deletes the `pending_*` marker doc.
4. The operator **must sign out and back in** to get a refreshed ID token with the new claims. The app should prompt for this.

---

## 3. Manual provisioning (if CF is not yet deployed)

If the `signupNewOperator` Cloud Function is not deployed, Yugma admin must provision manually:

**Step A — Create the operators doc (Firebase Console or Admin SDK):**
```
/shops/{shopId}/operators/{firebase_uid}
{
  "displayName": "Rahul Tiwari",
  "email": "rahul@gmail.com",
  "role": "beta",
  "shopId": "sunil-trading-company",
  "status": "active",
  "createdAt": <now>
}
```

**Step B — Set custom claims via Admin SDK (Node script or Cloud Shell):**
```js
await admin.auth().setCustomUserClaims(uid, { role: 'beta', shopId: 'sunil-trading-company' });
```

**Step C — Ask the operator to sign out and back in** to receive a fresh token with the new claims. Without this, Firestore rules will deny their writes.

**Step D — Delete the `pending_*` marker doc** from `/shops/{shopId}/operators/`.

---

## 4. Security invariants (non-negotiable)

- **Client code never sets custom claims.** Claims are server-side only (Admin SDK or Cloud Function).
- The Firestore rules `allow create, update` on `/shops/{shopId}/operators/{operatorUid}` requires `callerRole() == 'bhaiya'` — only bhaiya can write invite markers.
- The top-level `/operators/{uid}` collection is written by the Cloud Function only (`allow write: if false` for clients).
