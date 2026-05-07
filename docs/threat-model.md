# Yugma Dukaan — Threat Model

**Version:** v0.1 (pre-pilot)
**Date:** 2026-05-06
**Author:** Phase A · P0 gate A10 (Principal Architect / Opus 4.7)
**Codex consulted:** yes — surface validation pass run before drafting (see §"Codex consultation log" at end)
**Scope:** Pre-pilot production posture for Sunil Trading Company shop on `yugma-dukaan-prod`. Does not yet cover iOS or shop #2+ (deferred to Phase C).
**Methodology:** STRIDE-by-asset, with explicit residual-risk and compensating-control tables. Linked to `docs/architecture-source-of-truth.md` §3–4 (architecture) and §12 (security & compliance), and to the executable schema at `firestore.rules`.

---

## 1. Asset Inventory

The 11 assets below cover everything an attacker could realistically target in the current architecture. Subcollections of Firestore are folded into a single "Firestore per-shop data" asset because they share the same multi-tenant rule layer; a separate row is given for cross-tenant audit/system collections that are NOT scoped to a shop.

| # | Asset | Custodian | Classification | Storage location | Access surface |
|---|---|---|---|---|---|
| A1 | **Firebase Auth tokens** (anon → phone OTP → Google) | Google Identity Platform | Authn material | Google Identity (in-flight only; verified by SDK) | Customer + Shopkeeper apps; Firestore/Storage rules; Cloud Functions `request.auth` |
| A2 | **Operator custom claims** (`shopId`, `role ∈ {bhaiya, beta, munshi, yugmaAdmin}`) | Firebase Auth (claim store) | Authz material | Auth user record (Google-managed) | Set only via Cloud Function `provisionNewShop` and (planned B7) `signupNewOperator` |
| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
| A4 | **Firestore system collections** — `/system/{audit_results, deactivation_sweeps/history, breach_alerts, firestore_backups/history, operator_provisioning_log, …}` | Firebase Firestore | Audit + ops state | Firestore native | Read-deny-all in `firestore.rules`; written only by Cloud Functions admin SDK |
| A5 | **HMAC join-token secret** (`JOIN_TOKEN_HMAC_SECRET`) | Firebase Secret Manager | Cryptographic key (signing) | GCP Secret Manager → Functions runtime | `joinDecisionCircle` HMAC-SHA256 verify; rotated manually |
| A6 | **Cloudinary credentials** (cloud name + API key + API secret + signed-upload preset) | Yugma Labs Cloudinary tenant | Service credential | Functions env / Cloudinary console | Catalog image upload + transformations (operator-mediated) |
| A7 | **FCM tokens** (operator + customer device tokens) | Firebase Cloud Messaging | Device-routing identifier (semi-PII) | Firestore (`/shops/{shopId}/operators/{uid}.fcmToken`, future `customers/{uid}.fcmToken`) | Cloud Functions `shop_deactivation_sweep`, `multi_tenant_audit` paging (planned A11) |
| A8 | **Voice notes** (chat audio attachments) | Firebase Storage (`asia-south1`) | PII (voice biometric + content) | `gs://<prod>.appspot.com/shops/{shopId}/voice_notes/{projectId}/{ulid}.m4a` | Storage rules + `MediaStore` adapter; never bypassed |
| A9 | **Golden hour photos** (catalog SKU images) | Cloudinary | Business asset (not PII) | `cloudinary://yugma-dukaan/shops/{shopId}/inventory/{sku}/{public_id}` | Operator-only upload; public-CDN read for catalog |
| A10 | **Payment intent / UPI reference** (`paymentRef`, amount, channel; **no card data, no UPI VPA stored**) | Firestore (`/shops/{shopId}/projects/{projectId}.paymentIntent`) | Transaction record | Firestore native | Operator-write-only after marking paid; rule-checked Triple Zero invariant |
| A11 | **Kill-switch / runtime feature flags** (`/shops/{shopId}/featureFlags/runtime`, `/system/featureFlags/runtime`, `triggerMarketingRebuild`-style) | Firebase Firestore | Operational control plane | Firestore native | Rule-restricted to `yugmaAdmin` role + admin-SDK functions; client read-only via `RuntimeFeatureFlags` listener |

**Out-of-scope assets (this version):** iOS device data, shopkeeper laptop/desktop browsers (no admin web console exists yet), mobile-device-stored DraftCart state (offline-only, not durable), wa.me deep-link URLs (treated as channel, not asset — no secret in URL beyond signed HMAC payload covered under A5).

---

## 2. Trust Boundaries

The system spans five trust zones. Boundary crossings are where authentication, authorization, and validation must always happen.

```mermaid
flowchart LR
    subgraph Z1["Zone 1 · Customer device (Flutter)<br/>Untrusted client"]
        CA["customer_app<br/>anon → phone OTP"]
    end
    subgraph Z2["Zone 2 · Shopkeeper device (Flutter)<br/>Operator-authenticated client"]
        SA["shopkeeper_app<br/>Google Sign-In + custom claims"]
    end
    subgraph Z3["Zone 3 · Yugma Labs control plane<br/>Trusted backend (asia-south1)"]
        FN["Cloud Functions Gen 2<br/>(12 functions)"]
        FS[(Firestore<br/>multi-tenant rules)]
        ST[(Firebase Storage<br/>per-shop paths)]
        SM[("Secret Manager<br/>JOIN_TOKEN_HMAC_SECRET")]
    end
    subgraph Z4["Zone 4 · External processors<br/>Contracted, DPA-bound"]
        CL["Cloudinary<br/>catalog images"]
        SMS["Phone-OTP SMS gateway<br/>(Firebase-managed)"]
        WA["wa.me<br/>(WhatsApp deep link)"]
    end
    subgraph Z5["Zone 5 · Public web<br/>Marketing surface"]
        MS["sunil-trading-company.<br/>yugmalabs.ai<br/>(Astro static)"]
    end

    CA -- "TLS 1.3 + App Check + auth.token" --> FN
    CA -- "TLS 1.3 + App Check + rules" --> FS
    CA -- "TLS 1.3 + Storage rules" --> ST
    SA -- "TLS 1.3 + App Check + custom claims" --> FN
    SA -- "TLS 1.3 + App Check + rules" --> FS
    SA -- "TLS 1.3 + Storage rules" --> ST
    FN -- "Admin SDK<br/>(bypasses rules)" --> FS
    FN -- "Secret accessor" --> SM
    FN -- "REST + signed upload" --> CL
    SA -- "Public-CDN read" --> CL
    CA -- "Public-CDN read" --> CL
    CA -- "OTP send/verify" --> SMS
    CA -- "Deep-link handoff (no auth)" --> WA
    SA -- "Deep-link handoff (no auth)" --> WA
    MS -. "fetch_shop_content (read-only)" .-> FS
```

**Boundary controls — what runs at each crossing:**

| Boundary | Authn | Authz | Integrity | Confidentiality |
|---|---|---|---|---|
| Z1/Z2 → Z3 (callable) | Firebase Auth ID token | App Check + `request.auth.token.role` + custom-claim `shopId` match | TLS 1.3 + payload schema validation | TLS 1.3 |
| Z1/Z2 → Z3 (Firestore direct) | Firebase Auth ID token | `firestore.rules` per-path predicates | TLS 1.3 + rule-enforced field validators | TLS 1.3 + per-shop scoping |
| Z1/Z2 → Z3 (Storage) | Firebase Auth ID token | `storage.rules` per-path predicates | TLS 1.3 | TLS 1.3 + per-shop paths |
| Z3 → Z3 (Functions ↔ Firestore admin) | Service account | Code-level validation only (Admin SDK bypasses rules) | Function input validation | Network-internal |
| Z3 → Z4 (Cloudinary) | Cloudinary API key + signed-upload preset | Signed-upload preset binds path to `shopId` | TLS 1.3 + signature | TLS 1.3 |
| Z3 → Z4 (SMS) | Firebase-managed phone-auth quota | Firebase-managed | TLS via Firebase | TLS via Firebase |
| Z1/Z2 → Z4 (wa.me) | None — open deep link | None — open deep link | URL only (no payload) | URL is opaque to attacker only inasmuch as the recipient phone is non-secret |
| Public → Z5 (marketing) | None | None | TLS 1.3 + Firebase Hosting | TLS 1.3 |
| Z5 → Z3 (read-only marketing fetch) | Service-account-less anonymous read; rule-allowed for `/shops/{shopId}/marketing/*` only | `firestore.rules` allow-listed path | TLS 1.3 | TLS 1.3 |

---

## 3. STRIDE Matrix

For each asset: the most relevant STRIDE attacks, the current mitigation in place (with citation where applicable), and the residual risk after that mitigation. "Resolved §15.X.Y" markers tie back to the architecture-source-of-truth drift backlog so prioritisation stays consistent.

### A1 · Firebase Auth tokens

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Stolen ID token replayed against callables/Firestore | Short-lived (1h) ID token + refresh-token rotation; TLS-only; App Check on callables (resolved §15.1.C) | Stolen device with unlocked session = full impersonation until token expiry. **Mitigated only by device-lock posture, not by us.** |
| **S** | Anonymous-to-phone/Google account-link confusion at commit (legacy collision merge) | `joinDecisionCircle` legacy-merge path + `provisionNewShop` write to canonical `decision_circles` (A3 fix); `customers/{uid}` doc preserves anon→phone identity continuity | Account-takeover via collision is theoretical — phone-OTP is single-use; logged for forensic |
| **T** | Token tampering (alg=none, key-confusion) | Firebase SDK ID-token verification (RS256, JWKS pinned to Firebase) | None — Firebase-controlled |
| **R** | User denies operator action they performed | Per-write `actorUid` + `actorRole` recorded on Firestore doc (operators only); audit logs in `system/*/history` (drift §15.2.T — unbounded retention) | Cloud-Functions-side actions are logged with traceId (planned B16); pre-B16 actions traceable only via Crashlytics + Functions logs |
| **I** | OTP code intercepted (SIM-swap, SS7, malware) | OTP delivered via Firebase phone-auth (Indian SMS aggregators); user friction high; consent + DPDP notice (gate A5) | **HIGH** — SIM-swap is a known Indian fraud vector; we have no fallback verification (face/email/etc.) for the customer flow. Accepted: pilot population is small + transaction values are bounded by Triple Zero; operator-initiated chat-confirm acts as compensating control. |
| **D** | OTP-quota exhaustion DoS (forced spend on every shop visitor) | Firebase phone-auth quotas + `phoneAuthQuotaMonitor` CF flips kill-switch when quota approaches limit (resolved §15.1.H) | Quota-flip pages no human (drift §15.3.I — paging deferred to A11) |
| **E** | Anon user escalates to operator via auth-link bug | Operator role granted ONLY by `provisionNewShop`/`signupNewOperator` Cloud Functions; client-side `setCustomUserClaims` not possible | None known; protected by Admin-SDK boundary |

### A2 · Operator custom claims

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Forged claim in client-decoded token | `request.auth.token` verified server-side by Firebase rules engine + Functions `getAuth().verifyIdToken()` | None |
| **T** | Operator alters own claim | Custom claims are a Firebase Auth privileged operation; only Admin SDK can write | None |
| **R** | Claim issuance not auditable | `provisionNewShop` writes `system/operator_provisioning_log/{shopId}/{auto}` (existing); planned `signupNewOperator` (B7) follows the same pattern | Pre-B7, beta/munshi creation isn't isolated to a dedicated audited callable |
| **I** | Claim leaked in logs | Crashlytics `setUserIdentifier(uid)` only — no claims (DPDP-min, ASOT §12.4) | Claims appear in Cloud Functions debug logs; production log retention is 30 days; access is GCP IAM-gated |
| **D** | Mass claim-mint attack against `provisionNewShop` | App Check + `enforceAppCheck: true` + caller-must-have-`yugmaAdmin`-claim guard | DoS via repeated calls — low risk; rate-limited by App Check throttling |
| **E** | **Stale claim drift** — operator removed but cached token still has `shopId`+`role` | Token TTL = 1h; operators removed by deleting the operator doc which the rule layer also checks (`exists(/shops/{shopId}/operators/{uid})`) | Up to 1 hour of zombie-access between operator removal and token refresh. Accepted: explicitly documented; planned mitigation is force-revoke via `auth.revokeRefreshTokens(uid)` in B-batch operator-removal CF (not yet built). |

### A3 · Firestore per-shop data

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Spoof of `customerId` field on a project doc | `firestore.rules` requires `request.auth.uid == request.resource.data.customerId` on create | None for client paths; admin-SDK paths are code-validated |
| **T** | Client mutates `shopId` to cross-tenant | `shopId` is **immutable** at the rule layer (`request.resource.data.shopId == resource.data.shopId` on update); `multiTenantAudit` weekly cron flags any drift | Audit runs only weekly; up to 7 days of undetected drift if it slipped past rules. Synthetic `shop_0` cross-tenant integrity test on every PR makes new drift-introducing changes hard to ship. |
| **T** | Client tampers `amountReceivedByShop` (Triple Zero break) | Rule predicate enforces `amountReceivedByShop == totalAmount` on payment-mark transitions (resolved §15.1.B); typed Dart patches at the client | None known |
| **T** | Forbidden-vocabulary injection (`interest`, `overdueFee`, `ब्याज`, …) | 3-layer enforcement: rules + TS test + Dart tests (ASOT §12.2 / ADR-010) | None known |
| **R** | Operator denies a price edit / udhaar entry | Per-doc `actorUid` + `lastUpdatedAt` + immutable history subcollections for sensitive flows | History retention unbounded (drift §15.2.T) — defer to Phase C `cleanupAuditHistory` |
| **I** | Cross-tenant read via collection-group query | All collection-group queries gated by `firestore.rules` containing `resource.data.shopId == request.auth.token.shopId` checks; weekly audit (resolved by `multi_tenant_audit.ts`); cross-tenant integrity test gates every PR | Audit cadence is weekly; alerting on violations doesn't page anyone (drift §15.3.I → A11). Until A11 lands, breach detection is best-effort. |
| **I** | Customer phone visible to operator (PII exposure within tenant) | DPDP §6 consent surface (gate A5) + privacy policy publication; phone scoped to operators of the same shop only; deletion path documented | **HIGH** — phone is intentionally shared with the operator (core feature). DPDP-compliant by consent, but the customer cannot un-share without full account deletion. Documented in privacy policy §2.2. |
| **D** | Expensive-query spam (full collection scans on `inventory`) | `firestore.indexes.json` covers all production query shapes; pagination enforced in clients | Untrusted-client forced query without index pages = $-throttle path; budget alert + kill-switch via `killSwitchOnBudgetAlert` |
| **E** | Operator from shop A reads/writes shop B | `firestore.rules` `request.auth.token.shopId == shopId` predicate on every per-shop path; `multiTenantAudit` cross-checks; `cross_tenant_integrity_test.dart` blocks PR | None at known surfaces; new collections need to be added to the audit allowlist or the audit will log false positives — process discipline only |

### A4 · Firestore system collections

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S/T/E** | Client writes to `/system/*` | `firestore.rules` deny-all for clients; only admin SDK writes | None |
| **R** | System action attribution lost | All system writes emit `traceId` (post-B16) + `actorFunction` (function name) + timestamp | Pre-B16 functions log with no correlation ID — drift §15.3.B |
| **I** | System collection leaks via marketing read path | Marketing static fetch is path-allowlisted to `/shops/{shopId}/marketing/*` only | None known |
| **D** | Audit-history bloat (unbounded growth) | Drift §15.2.T — `cleanupAuditHistory` deferred to Phase C | Cost growth is linear in audit events; budget alert catches before runaway |

### A5 · HMAC join-token secret

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Forge a join token without the secret | HMAC-SHA256 over `{shopId, projectId, inviterUid, expiry}`; verified in `joinDecisionCircle`; resolved §15.1.A; 18-test coverage | None at the cryptographic layer |
| **T** | Tamper with payload while keeping signature | HMAC binds the full payload; tamper invalidates signature | None |
| **R** | Inviter denies sending an invite | Token-issue path writes `decision_circles/{dcId}/invites/{auto}` with inviterUid + timestamp + token-hash | Pre-B16 traceId rollout: cross-function correlation harder; auditable but verbose to reconstruct |
| **I** | Secret leak via Functions log/Crashlytics | Secret accessed via `defineSecret('JOIN_TOKEN_HMAC_SECRET')` (Firebase v2); never logged; CI deploy verifies presence (gate A12) | Secret is single — leak = full DC system reset (rotate-and-invalidate-7d); manual rotation procedure documented but not automated (top-5 below) |
| **I** | Token replay within 7-day TTL | TTL-only check; tokens are NOT bound to a single recipient device or single use | **HIGH** — see "Top 5 residual risks" §4 |
| **D** | Brute-force HMAC | 256-bit secret, SHA-256 — economically infeasible | None |
| **E** | Forged token grants DC access on wrong shop | Token includes `shopId`; rule layer cross-checks; planned: also bind to inviterUid via doc lookup before grant | None at the cryptographic layer; logical binding is via the `decision_circles/{dcId}` rule predicate |

### A6 · Cloudinary credentials

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Forged upload to wrong shop's catalog | Cloud Function constructs signed-upload preset with `folder = shops/{shopId}/inventory/{sku}` derived from caller's `shopId` claim; Cloudinary signature binds the folder | None at the upload path |
| **T** | Image-URL tampering or destructive transformation abuse (e.g., `w_99999`) | Cloudinary delivery URL signing for transformations not enforced (free-tier limitation); inventory `imageUrl` field is rule-validated to start with our cloud-name prefix | Bandwidth-DoS via uncached transform parameters — see top-5 |
| **R** | Operator denies uploading a particular SKU image | Upload events written to `/shops/{shopId}/inventory/{sku}.history` subcollection with actorUid | Pre-B16 traceId: same caveat as A4 |
| **I** | Public-CDN catalog images crawled cross-shop | Catalog images are intentionally public (catalog discovery); no PII in images | None — by design |
| **I** | **EXIF / GPS metadata leakage from Golden Hour photos** | Cloudinary `eager` transformations with `fl_strip_profile` should strip EXIF on delivery — **not currently configured** | **HIGH** — see "Top 5 residual risks" §4 |
| **D** | Cloudinary bandwidth quota exhaustion | Free-tier 25GB/mo bandwidth; budget monitoring; kill-switch fall-back to placeholder image | Once free-tier is blown, images degrade — not a security issue but listed for completeness |
| **E** | Cloudinary API secret leaked → arbitrary uploads to our tenant | Stored in Functions env (not in repo); CI never logs it; gitleaks/Semgrep scanning (planned B8) | Manual rotation procedure not automated (top-5) |

### A7 · FCM tokens

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Forged FCM send to a tenant's device | Send only via Admin SDK from Cloud Functions; FCM server-key is in Firebase service-account scope, not exposed | None |
| **T** | Token-swap → cross-tenant push | FCM sends iterate operator/customer docs scoped by `shopId`; tokens are stored on the per-shop doc — token from wrong shop won't be picked up | None at code path; token-leak risk = phishing-grade only |
| **R** | "Did the system send this notification?" | All push-sends emit a `system/notifications/{shopId}/{auto}` row with actorFunction + delivery status | Same B16 caveat |
| **I** | Token leak in logs | Logged at debug level only; redacted in production; no token in user-visible UI | Operator's own FCM token visible in their operator doc; minor exposure |
| **D** | FCM push-flood (cost / spam) | Send paths are CF-only (no client-direct); budget kill-switch | Stale tokens (operator left the shop, token still in doc) → wasted sends; cleanup deferred (B14 follow-up) |
| **E** | Customer FCM token used to deliver operator-scoped push | Notification payloads are role-scoped at the function layer; UI surfaces are role-bound | None known |

### A8 · Voice notes (Firebase Storage)

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Forged write to another customer's voice path | `storage.rules` `match /shops/{shopId}/voice_notes/{projectId}/{file}` requires `request.auth.uid` to be a participant of that project | None |
| **T** | Voice file replaced post-upload | Files are content-addressed by ULID; `chatMessage` doc stores immutable ref; replace would create a new ref | None at the protocol layer |
| **R** | Customer denies sending a voice note | Storage write event emits a `chatMessage` doc with `senderUid` + `audioStorageRef` + timestamp | Pre-B13 (`voice_playback_controller` MediaStore compliance), playback URL is fetched directly from FirebaseStorage (drift §15.2.X) — bypass of MediaStore adapter is a code smell, not a security issue |
| **I** | **Path-guessing attack on voice notes** | Storage path uses ULID (≈80 bits entropy); rules require auth + project-participant check — even a guessed path won't read | None |
| **I** | PII in voice content (phone numbers spoken aloud) | Voice notes are explicitly private (operator + customer only); DPDP retention + deletion path applies | Inherent to the feature; documented in privacy policy |
| **D** | Storage upload-flood (cost) | App Check + per-uid rate limiting via Storage rules (`request.time > resource.timeCreated + duration.value(1, 's')` style throttle); budget kill-switch | Limited rule expressivity for true rate limits — accepted |
| **E** | Voice path read across tenants | Path scoped by `shopId` segment; rule cross-checks customer/operator participation | None known |

### A9 · Golden hour photos (Cloudinary)

Mostly covered under A6 (Cloudinary credentials). Adds:

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **I** | **EXIF GPS leakage** of where the operator photographed the SKU (potentially their home/workshop) | Currently NOT stripped at upload; Cloudinary delivery transformation `fl_strip_profile` should be enabled (action item) | **HIGH — top-5** |

### A10 · Payment intent / UPI reference

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Spoofed "marked paid" by customer | Only the operator can flip `paymentStatus = 'paid'` via rule predicate (`request.auth.token.role in ['bhaiya','beta','munshi']`) — customers cannot self-mark | None at rule layer |
| **T** | Operator under-records `amountReceivedByShop` to embezzle | Triple Zero predicate forces `amountReceivedByShop == totalAmount` on close; udhaar split paths require explicit `udhaarLedger` row whose closed-amount + paid-amount must reconcile | Internal-fraud detection beyond rule predicates is out-of-scope; pilot scale = founder-visible |
| **R** | "Did the customer actually pay?" | Operator-side mark + customer-side acknowledgement (planned, S4.X spec); paymentRef stored as opaque string (UPI ref) | Without bank-side reconciliation, it's mutual-trust + paymentRef. Documented; pilot risk acceptance. |
| **I** | UPI VPA leakage | We do NOT store the customer's UPI VPA — only the post-payment reference string. Privacy policy §2.3 confirms. | None |
| **D** | Forced replay of paymentRef | `paymentRef` is opaque + paired with project; replay across projects rejected by rule predicate enforcing project-scope | None known |
| **E** | Customer escalates to operator role to mark own paid | Custom-claim model; covered under A2 | None |

### A11 · Kill-switch / runtime feature flags

| STRIDE | Attack scenario | Current mitigation | Residual risk |
|---|---|---|---|
| **S** | Forged write flips `firestoreWritesBlocked` | Rule allows write only by `yugmaAdmin` claim or admin SDK; CF `killSwitchOnBudgetAlert` writes via service account | None |
| **T** | Tampered flag value | Rule validates the small set of allowed values; reactive `RuntimeFeatureFlags` listener treats unrecognised values as `false` | None at validation layer |
| **R** | "Who turned off the kill switch?" | Each flag write writes `/system/featureFlags_history/{auto}` with actor + previous value + new value + reason | Reason is operator-supplied — not cryptographically attested. Acceptable. |
| **I** | Flag-state visible to public | Flags are public-by-design (clients need to read them); no secret in flag values | None |
| **D** | Stale-cache bypass — client ignores kill-switch | Real-time listener pattern; clients re-listen on resume; CF-side rule layer also checks the flag for the riskiest paths | Brief offline window — acceptable; documented in `kill_switch_response.md` |
| **E** | Operator (non-yugmaAdmin) flips a kill-switch via Firestore-direct write | Rule predicate denies non-yugmaAdmin writes; B23 will surface UI Switch widgets that wrap rule-allowed operations only | None at rule layer |

---

## 4. Top 5 Residual Risks

Ordered by severity. Severity = (likelihood × impact) for the pre-pilot population (Sunil-bhaiya + ~50 customers).

### 1 · Customer phone numbers in chat threads — operator-visible, immutable, no self-deletion path (HIGH)

**Surface:** A3 (Firestore per-shop data → `chatThreads`, `customers/{uid}.phone`).
**Attack:** Compromised operator device or insider abuse exposes customer phone roster. There is no "delete my number from this shop's records" workflow short of full DPDP-erasure (`data-privacy@yugmalabs.ai` request), which triggers shop-level dead-letter handling.
**Why we accept it for pilot:** the feature requires sharing the phone with the operator — it's the core trust path. Documented in privacy policy §2.2 with explicit consent (gate A5 surfaces the DPDP notice before the OTP step).
**What closes it (Phase B/C):**
- Granular delete-from-chat workflow (item-level erasure, not full account)
- Operator off-boarding triggers force-revoke + cleanup of cached PII on operator's device

### 2 · DPDP consent log not yet wired (`consent_repo` pending; gate A5 in this Phase A) (HIGH — but actively being closed)

**Surface:** A1, A3.
**Attack:** Today, customers committing to a purchase do not see a DPDP §6 notice before the OTP step. Pilot launch without A5 = direct DPDP violation.
**Why it's HIGH:** Regulatory, not technical.
**What closes it:** **Gate A5 (DPDP consent surface)** — same Phase A as this threat model. Three surfaces (customer bottom sheet, marketing footer privacy/terms, shopkeeper settings link) + `consent_repo.dart` writing to `/shops/{shopId}/customers/{uid}/consentLog/{ts}`. **Threat model assumes A5 lands before any external user sees the system.**

### 3 · Admin SDK in Cloud Functions bypasses `firestore.rules` (ACCEPTED)

**Surface:** A3, A4, A11 (every CF write).
**Attack:** A bug in a Cloud Function that fails to validate caller `shopId` against payload `shopId` would bypass the entire multi-tenant rule layer.
**Why we accept:** Admin SDK is architecturally necessary for CF (rules engine doesn't run on service-account writes). Defence in depth comes from:
- **Code-level input validation** in every callable (`request.auth.token.shopId === payload.shopId`)
- **Synthetic shop_0 cross-tenant integrity test** on every PR (`packages/lib_core/test/cross_tenant_integrity_test.dart`)
- **Weekly `multiTenantAudit` cron** (Sunday 03:00 IST) cross-references all per-shop docs against the rule expectations
- **Code review** — Codex CLI gate before merge (CLAUDE.md mandate)
**What hardens further (Phase B):**
- Add Function-level helper `assertCallerOwnsShop(context, payload.shopId)` invoked first-line in every callable so the check is uniform and lint-detectable
- B16 traceId rollout makes anomaly investigation cheaper

### 4 · HMAC secret rotation procedure not automated; risks split between environments (MEDIUM)

**Surface:** A5.
**Attack:** Manual rotation = drift between dev/staging/prod. If a stale token is accepted in prod after rotation in staging, that's a silent invariant break. Conversely, if prod rotation skipped staging, all 7-day-window tokens fail simultaneously on a deploy boundary.
**Why MEDIUM:** Single secret, single function path; the blast radius is bounded to Decision Circle which is itself a feature-flag-gated optional flow.
**What closes it:** Phase B — write a `tools/rotate_join_token_secret.ts` script that:
- Generates a new 32-byte secret
- Writes BOTH old + new to Secret Manager versioned-secrets (Firebase v2 supports this)
- Deploy Functions with `[currentSecret, previousSecret]` accept-list for the 7-day overlap
- Cron-clean the previous secret 8 days later
- Audit the rotation event

### 5 · Single region (`asia-south1`) — outage = full outage (ACCEPTED, RTO=4h)

**Surface:** All assets.
**Attack:** GCP `asia-south1` regional outage → Firestore unavailable, Functions unavailable, Storage unavailable. Multi-region failover not implemented.
**Why we accept:** Pilot scale, free-tier constraint, GCP regional-outage frequency historically <1/yr. RTO=4h is documented; backup CF (gate A9) gives RPO=24h restore-from-export capability into a different region if needed.
**What hardens further (Phase C):**
- Cross-region backup replication
- Multi-region Firestore (paid feature — out of free-tier scope)
- Read-only fallback marketing page during outage

---

## 5. Compensating Controls Summary

| Control | Implementation | Coverage | Known gaps |
|---|---|---|---|
| **App Check (Play Integrity / DeviceCheck)** | Activated client-side; `enforceAppCheck: true` on `joinDecisionCircle` + `generateWaMeLink` callables (resolved §15.1.C); Firestore + Storage Console-side enforcement set per `staging-setup.md` | All callables + Firestore + Storage | iOS production not yet enrolled (deferred Phase C — no iOS production app yet); rate-limit nuance — App Check throttles but does not eliminate quota burn |
| **HMAC-SHA256 join token (7-day TTL)** | `joinDecisionCircle` verify path; 18 unit tests; secret in Firebase Secret Manager | Decision Circle deep-link join only | Replay-within-TTL not prevented — see top-5 |
| **Multi-tenant rules (`shopId` predicate)** | `firestore.rules` (executable schema); `storage.rules` parallel | Every per-shop path; collection-group queries | Admin SDK in Cloud Functions bypasses — see top-5 |
| **Synthetic `shop_0` cross-tenant integrity test** | `packages/lib_core/test/cross_tenant_integrity_test.dart` blocks every PR | Adds defence to multi-tenant boundary | Test-coverage shape-bound; new collections require allowlist update — process discipline |
| **Weekly `multiTenantAudit` cron** | `functions/src/multi_tenant_audit.ts` Sunday 03:00 IST | Cross-checks all per-shop docs | Currently dashboard-only; does not page (drift §15.3.I → A11 in this Phase A) |
| **Triple Zero rule predicate** | `firestore.rules` `amountReceivedByShop == totalAmount` predicate on close | Project payment-close path | Embezzlement via internally-correct-but-malicious split: requires social audit, not cryptographic |
| **TLS 1.3 everywhere** | Firebase + Cloudinary + GCP all default to TLS 1.3 | All boundary crossings except wa.me deep link (URL only — no payload) | wa.me deep link is intentionally unauthenticated |
| **Per-shop Crashlytics tagging** | `setUserIdentifier(uid)` only; `setCustomKey('shopId', …)` for ops grouping | All Flutter crashes | UID-only — no PII (intentional, DPDP-min) |
| **Forbidden-vocabulary three-layer enforcement** | Rules + TS test + Dart test (ASOT §12.2 / ADR-010) | Udhaar paths primarily | RBI guardrail; not a confidentiality control |
| **Kill-switch (real-time)** | `RuntimeFeatureFlags` listener; `killSwitchOnBudgetAlert` CF | Budget runaway, multi-tenant breach (planned A11), phone-quota breach | Operator must manually trigger non-budget kill-switches via the Console for now (B23 wires UI) |
| **Reminder caps (3-layer)** | Rule + Dart patch + CF increment-on-success | Udhaar reminder loop | Not security-critical but RBI-compliance-critical |

---

## 6. Open Follow-ups (will be patched in Phase B/C)

| Item | Where it surfaces today | Phase | Owner |
|---|---|---|---|
| **iOS bundle ID verification** | Phase C deferred per existing review; iOS production path not yet built | C | — |
| **`signupNewOperator` claims-scoping** | Drift §15.2.L; planned B7 mirrors `provisionNewShop` pattern with App Check + `bhaiya` caller-claim guard + audit row | B7 | — |
| **PostHog data minimisation** | PostHog Cloud deferred to Phase C (OSS self-hosted preferred per agency policy) | C | — |
| **DPDP consent verification cross-check** | `consent_repo` writes consentLog in A5; periodic audit that every customer with a phone number has a corresponding consentLog entry not yet built | B (extend `multiTenantAudit`) | — |
| **Force-revoke refresh tokens on operator off-boarding** | A2 stale-claim drift — close 1h zombie window | B (extend operator-removal CF) | — |
| **Cloudinary EXIF-strip on upload** | A6/A9 — top-5 residual risk #3-equivalent | B (Cloudinary upload preset config + verification) | — |
| **HMAC secret rotation automation** | Top-5 residual risk #4 | B (`tools/rotate_join_token_secret.ts`) | — |
| **Audit history TTL / cold-storage** | Drift §15.2.T — unbounded retention | C (`cleanupAuditHistory` CF) | — |
| **Per-tenant budget alarm + kill-switch isolation** | Single budget alert today fires shop-wide kill-switch; per-shop budget granularity not implemented | C | — |
| **B16 traceId / correlationId rollout** | Repudiation evidence quality across CF chain | B16 | — |
| **multiTenantAudit alerting** | Drift §15.3.I — A11 in this Phase A closes by paging FCM + email + auto-kill-switch on >10 violations / 24h | A11 | — |
| **Firestore daily backup + DR runbook** | A9 in this Phase A | A9 | — |

---

## 7. Codex consultation log

Before drafting this matrix, the threat surface was validated against OpenAI Codex (gpt-5.5) per the agency cross-model review policy. The conversation:

> **Q:** [Asset list + control list given] — validate threat surface and flag anything missed.
> **A (key gaps adopted into this matrix):** Cloud Functions/callables as first-class attack surface; server-side secrets bundle (HMAC keys, service-account creds, Cloudinary, FCM, CI/CD); join-token replay/forwarding/lack-of-revocation; custom-claims drift (stale `shopId`/`role` after operator removal); anonymous → phone/Google account-linking takeover; SIM-swap on phone OTP; Cloudinary EXIF/GPS leakage from "Golden Hour" photos; Storage path-guessing on voice notes; audit trail for kill-switch flag changes; spoofed payment confirmation / over-trusting client-submitted payment state.

All gaps surfaced by the consultation are explicitly addressed in the STRIDE matrix above (§3) or surfaced as residual risk (§4) or open follow-up (§6).

---

*Last updated 2026-05-06. This is v0.1 — pending Codex CLI security review at the end of Phase A. Per CLAUDE.md, A10 is one of the few triggers that justifies invoking `/security-review` in addition to the default Codex review gate.*
