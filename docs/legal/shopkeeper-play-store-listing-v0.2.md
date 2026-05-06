# Play Store Listing Copy - Yugma Dukaan Shopkeeper

**Version:** v0.2 prod-prep draft  
**Date:** 2026-05-06  
**App:** Shopkeeper app  
**Package name:** `ai.yugmalabs.dukaan.ops`  
**Recommended first release track:** Closed testing or controlled production rollout  

This listing is written for a limited-audience business operations app used by Yugma Dukaan partner shops. It avoids broad public marketplace claims, pricing/ranking claims, testimonials, and keyword stuffing.

## Google Play Field Constraints

- App name: 30 characters max.
- Short description: 80 characters max.
- Full description: 4000 characters max.
- App icon: 512 x 512 PNG, max 1024 KB.
- Feature graphic: 1024 x 500 JPEG or 24-bit PNG.
- Screenshots: minimum 2; recommended 4+ phone screenshots at 1080 x 1920 or higher.

## Main Store Listing

### App Name

```text
Yugma Dukaan Shopkeeper
```

Length: 23 characters.

### Short Description

```text
Manage orders, inventory, chat, and daily shop work in one app.
```

Length: 63 characters.

### Full Description

```text
Yugma Dukaan Shopkeeper is the operations app for furniture shops that work with Yugma Dukaan.

The app helps shop owners and their team manage day-to-day shop work from one place: orders, inventory, customer chat, shop presence, and follow-ups.

What you can do:

- View active customer orders and order details.
- Manage almirah and furniture inventory.
- Add and update item details, prices, photos, and stock status.
- Chat with customers from the shopkeeper side.
- Send item suggestions and curated lists.
- Track shop presence so customers know when the shop team is available.
- Review daily shop tasks and basic shop performance.
- Manage shop settings, branding, and operator access where allowed.

Built for furniture shop teams:

- Bhaiya: shop owner and main decision maker.
- Beta: family member or assistant helping with digital shop work.
- Munshi: back-office support for shop records and follow-ups.

Access is invitation-based. You must have an approved Yugma Dukaan shop account and an operator role to use this app.

Yugma Dukaan is built for Hindi-first local commerce. It is designed for practical shop workflows, local trust, and family-run furniture businesses.
```

Approx length: 1,075 characters.

### What's New

```text
First production-ready shopkeeper release.

- Stabilized dashboard, inventory, settings, and presence screens.
- Added safer inventory loading and clearer error states.
- Improved route-level role protection.
- Updated production Firestore indexes for inventory.
```

## Hindi Listing Option

Use this for a localized Hindi listing after native copy review.

### App Name

```text
Yugma Dukaan Shopkeeper
```

### Short Description

```text
ऑर्डर, सामान, चैट और दुकान का रोज़ का काम एक जगह संभालें।
```

Length: 62 characters.

### Full Description

```text
Yugma Dukaan Shopkeeper फर्नीचर दुकानों के लिए बनाया गया operations app है।

इस app से दुकान की टीम एक जगह से रोज़ का काम संभाल सकती है: ऑर्डर, सामान, ग्राहक चैट, दुकान की उपलब्धता और follow-up.

आप क्या कर सकते हैं:

- ग्राहक ऑर्डर और ऑर्डर की जानकारी देखें।
- अलमारी और फर्नीचर का सामान संभालें।
- सामान का नाम, कीमत, फोटो और stock status अपडेट करें।
- ग्राहक से shopkeeper side से चैट करें।
- ग्राहक के लिए पसंद की सूची और सामान सुझाव भेजें।
- दुकान पर उपलब्ध हैं या नहीं, यह status अपडेट करें।
- आज के काम और दुकान की basic performance देखें।
- अनुमति हो तो दुकान की settings, branding और operator access संभालें।

यह app किसके लिए है:

- Bhaiya: दुकान के मालिक और मुख्य decision maker.
- Beta: परिवार का सदस्य या assistant जो digital काम में मदद करता है।
- Munshi: दुकान के records और follow-up में मदद करने वाला support.

इस app का access invitation-based है। इस्तेमाल करने के लिए approved Yugma Dukaan shop account और operator role ज़रूरी है।

Yugma Dukaan Hindi-first local commerce के लिए बनाया गया है, ताकि परिवार से चलने वाली furniture दुकानों का digital काम सरल और भरोसेमंद रहे।
```

## Category And Tags

- App category: Business
- Suggested tags: Business, Shopping, Productivity
- Content rating expectation: Everyone, assuming screenshots do not expose personal customer data.

## Contact Details

- Required support email: `support@yugmalabs.ai`
- Website: `https://yugmalabs.ai`
- Privacy policy URL: `https://sunil-trading-company.yugmalabs.ai/privacy` (rendered from `docs/legal/privacy-policy-v0.1.md` once Phase A gate A5 lands the marketing `/privacy` route)
- Data privacy / DPDP grievance contact: `data-privacy@yugmalabs.ai`

## App Access (Reviewer Instructions)

Paste this verbatim into Play Console → App content → App access → "All or some functionality is restricted".

```text
Yugma Dukaan Shopkeeper is an invitation-only operations app for partner furniture
shops. The app requires Google Sign-In with a pre-approved operator account that has
been granted a `shopId` + `role` custom claim by our backend (no public sign-up
flow). Without an approved operator binding, the app shows an "access pending"
screen and no business data is loaded.

To review, please use the demo operator credentials provided privately in the
Play Console "App access" reviewer-credentials field. Do not commit reviewer
credentials to source control. The demo account is bound to a sandbox shop seeded
with non-PII catalog data and will be reset between submissions.

If the demo credentials expire or fail, contact support@yugmalabs.ai for a fresh
account; we typically respond within one business day (IST).
```

> **Reviewer credentials provisioning (operations note, NOT to be pasted into Play Console body):** demo Google account email + temporary password for the Play reviewer must be entered into the Play Console "Reviewer credentials" field at submission time. The credentials live in the founder's password manager (1Password / Bitwarden). They MUST NOT be committed to git, this document, or any CI workflow. The sandbox shop is `sunil-trading-company-demo` (or equivalent) seeded by `tools/seed_prod_catalog.ts --dry-run` per Phase A gate A6.

## Store Assets Checklist

### Required

- App icon: 512 x 512 PNG. **Brief:** Yugma Dukaan Ops — oxblood `#7B1F1F` background, brass-gold "य" Tiro Devanagari Hindi lettermark centred, no chrome/border. To be produced by designer (see `_bmad-output/planning-artifacts/frontend-design-bundle/` Workshop Almanac brand language). **Status:** PENDING designer.
- Feature graphic: 1024 x 500 JPEG or 24-bit PNG. **Brief:** Workshop Almanac aesthetic — practical shop-counter dashboard visual, warm oxblood + brass + cream palette, Hindi-first context, dashboard/inventory hints visible on a phone surface, minimal text overlay. To be produced by designer. **Status:** PENDING designer.
- Minimum 2 phone screenshots. **Status:** PENDING — to be captured from prod-seeded data after Phase A gate A6 (production catalog seed) completes; tooling per "Recommended Phone Screenshots" below.
- Privacy policy URL — provided in `## Contact Details` above.
- Data safety form — completed in `## Data Safety` below.
- App access instructions for Google review — completed in `## App Access (Reviewer Instructions)` above.

### Recommended Phone Screenshots

Use production-like seed data, but avoid real customer phone numbers, addresses, personal names, or private order notes.

1. Dashboard: title, shop status, operator role, today's task.
2. Inventory list: several sample SKUs visible.
3. Inventory detail or edit flow: item fields and pricing.
4. Presence screen: available/not available status with bottom CTA visible.
5. Settings: shop branding and operator management, with sensitive values masked.
6. Orders or chat: use seeded/demo customer data only.

### Feature Graphic Brief

Canvas: 1024 x 500.

Concept: a practical shop counter/dashboard visual for a Hindi-first furniture shop operations app. Show a clean phone UI with dashboard/inventory hints, warm shop colors, and a furniture-shop context. Keep text minimal.

Suggested text:

```text
Dukaan ka digital saathi
```

Avoid: "best", "free", "#1", discounts, Play Store badges, external logos, real customer data, or text-heavy layouts.

### Screenshot Alt Text

- Dashboard showing shop status, operator role, and today's task.
- Inventory screen showing furniture items managed by the shop team.
- Presence screen showing whether the shop team is available.
- Settings screen showing shop branding and operator controls.

## Data Safety

Source of truth: `docs/legal/dpdp-consent-notice-v0.1.md` §"Data Safety Form answers (Play Console)" (lines 78–94). The mapping below translates that table into the Play Console Data Safety form structure. Final answers MUST be re-verified against implemented app + Firebase/Google SDK behavior at submission time.

### Data types collected and shared

| Data type | Category (Play taxonomy) | Collected | Shared with third parties | Required or optional | Purpose | Encrypted in transit | User can request deletion |
|---|---|---|---|---|---|---|---|
| Phone number (customer) | Personal info → Phone number | Yes (at commit step) | Yes — with the shopkeeper of the shop the customer is committing to | Required | Account management, App functionality (OTP identity verification + delivery contact) | Yes (TLS 1.3) | Yes |
| Display name (customer) | Personal info → Name | Yes (at commit step) | Yes — with the shopkeeper of the shop the customer is committing to | Optional | App functionality (display in chat) | Yes | Yes |
| Email address (operator) | Personal info → Email | Yes (Google Sign-In) | No (used internally for auth) | Required | Account management, Security and fraud prevention | Yes | Yes |
| Name + profile photo (operator) | Personal info → Name, Photos | Yes (Google Sign-In) | No | Required | Account management | Yes | Yes |
| User IDs (Firebase Auth UID + operator role + shopId claim) | App info and performance → Other IDs | Yes | No | Required | Account management, Security and fraud prevention, App functionality (multi-tenant isolation) | Yes | Yes (when shop deactivates per DPDP 180-day retention) |
| In-app messages — text + voice notes | Messages → Other in-app messages | Yes | Yes — between customer and shopkeeper for the relevant project | Required (when used) | App functionality | Yes | Yes |
| Photos uploaded (catalog SKUs, Golden Hour captures) | Photos and videos → Photos | Yes | No (stored in Firebase Storage / Cloudinary as infrastructure) | Required (when used) | App functionality | Yes | Yes |
| Audio uploaded (voice notes) | Photos and videos → Audio recordings | Yes | Yes — between customer and shopkeeper for the relevant project | Required (when used) | App functionality | Yes | Yes |
| Purchase history (products viewed, order status) | App activity → App interactions | Yes | Yes — with the relevant shopkeeper | Required | App functionality, Analytics | Yes | Yes |
| Crash logs (Firebase Crashlytics) | App info and performance → Crash logs | Yes | Shared with Google as infrastructure provider | Required (always-on) | Analytics (debugging), Security and fraud prevention | Yes | Aggregated; not individually deletable |
| Diagnostics (Firebase Performance, if enabled) | App info and performance → Diagnostics | Yes (if Performance Monitoring is enabled) | Shared with Google as infrastructure provider | Required (always-on) | Analytics | Yes | Aggregated; not individually deletable |

### Data NOT collected

- Precise or approximate **location** data.
- **Contact list** access.
- **Browsing history** outside the Yugma Dukaan apps.
- **Financial / payment credentials** — UPI VPAs, card numbers, bank account numbers are NEVER collected. Payment intent is constructed in the user's UPI app; we record only payment-received status + amount.
- **Health / fitness, biometrics, web-browsing history, calendar events, files & docs (outside what the user explicitly attaches), text-message content (outside in-app messages), call logs, contacts.**

### Data usage

All collected data is used only for: App functionality, Account management, Security and fraud prevention, and (where flagged above) Analytics and diagnostics.

**No data is used for advertising or marketing.** **No data is sold to third parties.**

### Data sharing

| Recipient | What is shared | Why |
|---|---|---|
| Google Firebase / Google Cloud (`asia-south1`, India) | All app data | Infrastructure provider — hosting, database, authentication, cloud functions, crash reporting, performance monitoring. Bound by Google's Data Processing Agreement. |
| Cloudinary (Free tier) | Catalog product photos only — no customer personal data | Image hosting and optimization for the shopkeeper's product catalog. |
| Razorpay (Phase 8 — not yet live in this release) | Transaction amount + UPI VPA when the user initiates UPI payment | Payment processing. Razorpay's own privacy policy applies to payment data. |
| The shopkeeper of the shop the customer is committing to | Customer phone number, display name, in-app messages, voice notes, purchase history scoped to that shop | Core service functionality — the shopkeeper needs this to fulfil the order. |

### Security practices

- All data is encrypted in transit (TLS 1.3).
- All data is encrypted at rest (Google Cloud AES-256).
- Multi-tenant isolation enforced at the database security-rule layer (`firestore.rules`) and verified by automated cross-tenant integrity tests on every code change.
- App Check (Play Integrity in production, debug provider in debug) enforced on callable Cloud Functions.
- HMAC-SHA256 signed tokens (7-day TTL) gate Decision Circle deep-link join flows.

### Data deletion

Users can request deletion by emailing `data-privacy@yugmalabs.ai`. Customer-generated data is retained for the lifetime of the active shop relationship; shop deactivation triggers a DPDP 180-day retention sweep that anonymises 7 PII fields and writes an immutable audit row.

### Open submission checks (engineering pre-flight before Play upload)

- [ ] Confirm Play App Signing is enabled in Play Console for `ai.yugmalabs.dukaan.ops`.
- [ ] Confirm App Check enforcement is enabled in Firebase Console for production callable Cloud Functions.
- [ ] Confirm production privacy policy URL `https://sunil-trading-company.yugmalabs.ai/privacy` returns 200 (depends on Phase A gate A5).
- [ ] Provision reviewer demo Google account, bind to sandbox shop, enter credentials in Play Console reviewer-credentials field (NOT in this document).
- [ ] Seed production-safe demo catalog data via `tools/seed_prod_catalog.ts` (Phase A gate A6) before capturing screenshots.

---

## [PENDING] Items requiring human action before Play submission

This v0.2 listing has been engineering-completed for everything that can be filled by code/docs. The items below require human decision, design output, or external account provisioning before the Play Console submission can proceed.

### Founder / business owner

1. **Lawyer review of `docs/legal/privacy-policy-v0.1.md` and `docs/legal/terms-of-service-v0.1.md`** — required before Phase B Play Store open beta. v0.1 governs only the closed pilot to Sunil Trading Company.
2. **Yugma Labs registered address** — fill the `[Yugma Labs registered address — to be filled by founder]` placeholder in privacy policy §1 and §10. This is also Play Console "Developer address" data.
3. **Designate Data Protection Officer (DPDP §5A)** — name + phone + email alias `dpo@yugmalabs.ai` (currently routes to `data-privacy@yugmalabs.ai`). Update privacy policy §10.
4. **Provision support and data-privacy email aliases** — `support@yugmalabs.ai` (Play Console support contact) and `data-privacy@yugmalabs.ai` (DPDP grievance contact) must be live mailboxes that route to the founder or designated DPO.
5. **Reviewer demo Google account** — create a dedicated `reviewer-google-play+yugma@gmail.com`-style account, bind it to the sandbox shop with `bhaiya` role custom claim. Enter credentials directly into the Play Console "App access → Reviewer credentials" field at submission time. **Never commit these credentials to git.**

### Designer

6. **App icon — 512 × 512 PNG** — oxblood `#7B1F1F` background, brass-gold "य" Tiro Devanagari Hindi lettermark centred. No chrome, no border, no marketing text. Aligns with Workshop Almanac brand language in `_bmad-output/planning-artifacts/frontend-design-bundle/`.
7. **Adaptive launcher icons (Android 8+) — 192 × 192 + 512 × 512, foreground + background layers** — same brand spec; ships as part of B25.
8. **Feature graphic — 1024 × 500 JPEG or 24-bit PNG** — Workshop Almanac aesthetic; warm oxblood + brass + cream palette; phone surface showing dashboard/inventory hint; minimal optional overlay text "Dukaan ka digital saathi". No "best/free/#1" claims, no Play badges, no external logos.

### Engineering — gated by other Phase A items

9. **Production catalog seed (gate A6)** — must complete before screenshots can be captured from non-PII real data.
10. **Privacy / terms marketing routes (gate A5)** — must publish `https://sunil-trading-company.yugmalabs.ai/privacy` and `/terms` before Play Console will accept the privacy URL.
11. **Phone screenshots — minimum 2, recommended 6** — captured from prod-seeded data after A6 lands. Use Maestro flows or `flutter test --update-goldens` on Pixel 6 emulator + spot-check on the 5-device matrix (Realme C21, Redmi 9, Tecno Spark 9T, Galaxy M04, Lava Blaze 2 5G). Strip PII before upload.
12. **Hindi listing native review** — the Hindi short and full descriptions in §"Hindi Listing Option" need a final native-Hindi review pass before the Hindi listing is enabled in Play Console (currently flagged in §"Hindi Listing Option" as "after native copy review").

### Operations

13. **Verify Firebase production project App Check enforcement** for callable functions (Console → Project Settings → App Check). Already set per `staging-setup.md`; re-verify before submission.
14. **Verify Play App Signing** enrolment for `ai.yugmalabs.dukaan.ops` (Play Console → Setup → App signing).
