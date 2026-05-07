# New Shop Onboarding — Yugma Dukaan

> **This is the single reference for onboarding any new client shop onto the Yugma Dukaan platform.**
> Read this first. It links to the detailed runbooks for each step.

**Audience:** Yugma Labs team member running the onboarding (Alok or a future account manager).
**Time to go-live:** ~5 days end-to-end (1 day provisioning + 1 day content + SSL propagation + training).

---

## Who does what

| Actor | Role |
|---|---|
| **Yugma Labs (you)** | Technical provisioning, DNS, marketing site deployment, app installation, first-content session |
| **Bhaiya (shop owner)** | Provides content: SKU list, prices, GST, UPI VPA, WhatsApp number, face photo, inventory photos |
| **Beta / Munshi** | Optional — set up as additional operators after bhaiya is live |

---

## Phase 0 — Pre-flight gate

Before touching production, every box must be checked:

```
[ ] Bhaiya has signed the Letter of Intent (see shopkeeper-onboarding-playbook.md §1)
[ ] Shop slug agreed — lowercase-hyphenated, DNS-safe, permanent
    Pattern: /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/
    Examples: sunil-trading-company, sharma-furniture-lucknow
[ ] Bhaiya has a Google account (Gmail) for shopkeeper sign-in
[ ] Yugma Labs has yugmaAdmin: true claim set on the provisioning account
[ ] provisionNewShop CF is deployed to yugma-dukaan-prod
[ ] cross_tenant_integrity CI is green on latest main commit
[ ] FIREBASE_DEV_SA_KEY + FIREBASE_STAGING_SA_KEY set in GitHub Actions secrets
    (needed for catalog seed workflow)
```

If any box is unchecked, stop. The platform is genuinely multi-tenant — a bad provisioning write can affect existing shops.

---

## Phase 1 — Technical provisioning (Day 1, ~2 hours)

### 1.1 Run provisionNewShop

```typescript
// Call via Firebase Console → Functions → provisionNewShop → Test function
// OR via Admin SDK on your local machine with yugmaAdmin claims

const result = await functions.httpsCallable('provisionNewShop')({
  slug: 'sharma-furniture-lucknow',          // permanent — cannot change
  brandName: 'Sharma Furniture',             // English brand name
  brandNameDevanagari: 'शर्मा फ़र्नीचर',   // Devanagari — shown in app
  ownerUid: '<bhaiya-firebase-uid>',         // from Firebase Auth console
  ownerEmail: 'sharma@gmail.com',
  whatsappNumberE164: '+919876543210',        // optional but recommended
  upiVpa: 'sharma@okaxis',                   // optional but recommended
});
```

**Get bhaiya's Firebase UID:** Ask bhaiya to sign into `https://sunil-trading-company.yugmalabs.ai` once (customer side) or use Firebase Console → Authentication → search by email.

**Verify in Firestore Console:**
- `/shops/{slug}` — `shopLifecycle: 'active'`
- `/shops/{slug}/theme/current` — default theme seeded
- `/shops/{slug}/operators/{uid}` — `role: 'bhaiya'`
- Bhaiya's Auth custom claims — `{ shopId: slug, role: 'bhaiya' }`
- `/system/shop_provisioning_log/{slug}/{auto}` — audit entry written

### 1.2 Update firebase.json + .firebaserc

Add the new shop's hosting target. See `docs/runbook/dns_subdomain_provisioning.md §1`.

```json
// firebase.json — add to "hosting" array
{
  "target": "marketing-sharma-furniture-lucknow",
  "public": "apps/marketing_site/dist",
  "headers": [ /* copy from existing marketing-sunil-trading-company entry */ ],
  "ignore": ["**/.*", "**/node_modules"]
}
```

```json
// .firebaserc — add to each env's targets.hosting
"marketing-sharma-furniture-lucknow": ["yugma-dukaan-prod"]
```

Commit and push. Do not deploy yet — DNS must be live first.

### 1.3 DNS + SSL

Full steps in `docs/runbook/dns_subdomain_provisioning.md`. Summary:

1. Add `TXT` record for domain ownership verification in Firebase Console
2. Add `A` records pointing `sharma-furniture-lucknow.yugmalabs.ai` → Firebase Hosting IPs
3. Wait for TXT verification (minutes to 1 hour)
4. Wait for SSL cert provisioning (up to 24 hours)

**Do not schedule the shopkeeper training session until SSL is confirmed green.**

### 1.4 First marketing site build

Once SSL is live:

```bash
gh workflow run marketing-ci.yml \
  --repo aloktiwarigit/sunil_trading_comp \
  -f shop_id=sharma-furniture-lucknow
```

Verify: `https://sharma-furniture-lucknow.yugmalabs.ai` loads with the default Workshop Almanac theme and the shop's brand name. Content will be sparse until Phase 2.

---

## Phase 2 — Install apps on bhaiya's device (Day 2, ~1 hour)

### 2.1 Shopkeeper app

Install `Yugma Dukaan Ops` from Play Store (or sideload the APK during pilot phase).

First-login steps with bhaiya:
1. Open the app → tap "Google Sign In" → sign in with the Gmail used in Step 1.1
2. Verify: dashboard loads with correct shop name in Hindi
3. Verify: bhaiya role gate active (sees inventory, orders, udhaar, golden hour)
4. Create one test SKU → verify it appears in the customer app

### 2.2 Customer app

Install `Yugma Dukaan` from Play Store (or sideload).

Verify deep-link binding:
1. Visit `https://sharma-furniture-lucknow.yugmalabs.ai` from the phone browser
2. Tap "App में खोलें" (Open in App)
3. Verify: app opens bound to `sharma-furniture-lucknow` (the correct shop loads)
4. Verify: BharosaLanding shows bhaiya's brand name and default theme

**Cross-tenant smoke test:** Log in to customer app as a Sunil Trading Company customer → confirm they CANNOT see Sharma Furniture's inventory (and vice versa).

---

## Phase 3 — Content session with bhaiya (Day 3, 3–4 hours on-site)

This is the most important session. Bring a laptop + the shopkeeper's phone + your own phone.

### What bhaiya provides (collect before arriving)
- Full inventory list with prices (WhatsApp PDF, paper sheet, or verbal)
- UPI VPA + WhatsApp number (confirm E164 format)
- GST number
- Shop location / market area name in Hindi
- 2–3 sentences about his shop in Hindi (for the marketing site tagline)

### 3.1 Load inventory (1.5 hours)

For each SKU category (almirahs, wardrobes, beds, etc.):
1. Open Shopkeeper app → Inventory → Add SKU
2. Enter Hindi name, price, category, material
3. Take golden hour photos (S4.5 flow): find good natural light, tap golden hour capture

Target: **≥20 active SKUs** before leaving. The marketing site only shows real inventory.

### 3.2 Record greeting voice note (15 minutes)

1. Settings → Change Greeting
2. Record 10–20 seconds: bhaiya introduces himself and the shop in Hindi
3. Verify: the voice plays back on the marketing site (`npm run build` + check if needed)

### 3.3 Set up curated shortlists (30 minutes)

Go to Curation → add SKUs to `shaadi`, `naya_ghar`, `budget` shortlists.
Minimum: 3 SKUs per shortlist for a credible browse experience.

### 3.4 Customize theme (optional, 20 minutes)

Settings → Branding:
- Upload bhaiya's face photo (or a good shop photo)
- Adjust primary color if desired (must respect oxblood `#7B1F1F` for commit surfaces — do not change those)
- Update tagline in Hindi and English

---

## Phase 4 — Catalog seed to production (Day 3 evening)

If bhaiya's content is loaded in dev/staging:

1. Trigger dry-run: GitHub Actions → "Seed — production catalog" → `workflow_dispatch`
   - `confirm: SEED-PROD`
   - `shop_id: sharma-furniture-lucknow`
   - `src_env: dev`
   - Review dry-run output (check seeded counts, 0 skips on catalog collections)
2. Approve and run commit mode (same workflow, no dry-run flag)
3. Verify prod: customer app shows real inventory, marketing site rebuilds with real content

See `docs/runbook/prod_catalog_seed.md` for full runbook.

---

## Phase 5 — Soft launch verification (Day 4, ~2 hours)

### Platform smoke test

```
[ ] Marketing site live at https://{slug}.yugmalabs.ai
[ ] Voice greeting plays on marketing site
[ ] Customer app deep-link from marketing site opens correct shop
[ ] At least 20 SKUs visible in customer browse
[ ] Curated shortlists populated (shaadi, naya_ghar, budget)
[ ] Bhaiya face photo + shop photo on landing
[ ] Anonymous browse works (no login required)
[ ] Commit flow: add to shortlist → tap commit → DPDP consent sheet appears → OTP sent
[ ] OTP upgrades anonymous → phone verified in Firestore
[ ] Shopkeeper receives commit notification (chat thread opened)
[ ] Invoice PDF shares cleanly with Hindi rendering correct
[ ] Udhaar: bhaiya can record a test udhaar entry and see it on UdhaarListScreen
[ ] NPS card appears for bhaiya (bi-weekly, dismiss once to confirm snooze)
[ ] Kill-switch test: set killSwitchActive: true in Firestore → verify app degrades gracefully
    Reset immediately after
```

### Cost check

Open shopkeeper app → MediaSpendTile → verify Cloudinary % is at 0–2% (fresh shop).
Check Firebase Console → Blaze spending to confirm $0.

---

## Phase 6 — Go-live (Day 5)

1. Bhaiya shares the marketing site URL in WhatsApp family + friends group
2. First customer commits — verify the full flow end-to-end with bhaiya watching
3. Log the shop as "live" in `_bmad-output/planning-artifacts/session-handoff-*.md` or a Notion page

---

## Additional operators (beta / munshi)

Until `signupNewOperator` CF ships (Phase B), use the manual re-provision script:

```bash
# From functions/ directory, with admin SA credentials
npx ts-node src/scripts/reprovision_operator.ts \
  --shop-id sharma-furniture-lucknow \
  --uid <firebase-uid-of-beta> \
  --role beta
```

Once Phase B ships, bhaiya can do this himself from Settings → Operators.

---

## 30-day follow-up

Follow the shopkeeper coaching schedule in `_bmad-output/planning-artifacts/shopkeeper-onboarding-playbook.md`:
- Week 1: Daily check-in with Alok — any confusion, fix fast
- Week 2: First real customer commit reviewed together
- Week 3: Voice notes habit check (target: ≥3 recorded)
- Month 1 gate: ≥10 voluntary voice notes, ≥20 Golden Hour SKUs, ≥1 observed Decision Circle

If Month 1 gate is missed by >30 days → scope review per Product Brief kill gates.

---

## Reference docs

| Doc | What it covers |
|---|---|
| `docs/runbook/shop_provisioning.md` | Technical provisioning steps in detail |
| `docs/runbook/dns_subdomain_provisioning.md` | DNS + SSL + Firebase Hosting |
| `docs/runbook/prod_catalog_seed.md` | Seeding content from dev → production |
| `docs/runbook/kill_switch_response.md` | If spend spikes unexpectedly |
| `docs/runbook/per_shop_cost_anomaly_response.md` | Cloudinary / SMS quota alerts |
| `docs/runbook/shop_deactivation_full_lifecycle.md` | Off-boarding a shop |
| `_bmad-output/planning-artifacts/shopkeeper-onboarding-playbook.md` | 30-day Sunil-bhaiya coaching playbook (adapt for each client) |

---

## Known gaps (fix before shop #2 at scale)

| Gap | Phase | Impact |
|---|---|---|
| `signupNewOperator` CF missing | B | Operator provisioning requires Yugma Labs admin |
| 5-device matrix (paper only) | B | Device QA still manual before each client launch |
| No self-service shopkeeper signup | B+ | Every new shop needs Yugma Labs to run Step 1.1 |
| Cloudinary free tier caps ~15 shops | C (R2 binding) | Hard limit on photo uploads per shop at scale |
