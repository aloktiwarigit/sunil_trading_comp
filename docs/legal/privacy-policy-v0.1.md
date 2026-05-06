# Privacy Policy — Yugma Dukaan
**Effective Date:** 2026-05-06 (v0.1 — pending formal legal review before Phase B play store open beta)
**Last Updated:** 2026-05-06
**Hosted at:** https://sunil-trading-company.yugmalabs.ai/privacy
**Applies to:** Yugma Dukaan Customer App, Yugma Dukaan Shopkeeper App, and the marketing website at `sunil-trading-company.yugmalabs.ai` and all `*.yugmalabs.ai` shop subdomains.

> **NOTE (v0.1):** This is a first draft prepared by the engineering team and reviewed by a Hindi-language context specialist. It **must** be reviewed and approved by a qualified Indian lawyer before the Phase B Play Store open beta. DPDP Act 2023 compliance is a legal requirement, not an optional enhancement. The v0.1 effective date above governs only the closed-pilot rollout to Sunil Trading Company.

---

## 1. Who We Are

Yugma Labs ("we", "our", "us") operates the Yugma Dukaan platform — a Hindi-first digital shop assistant for furniture retailers in Tier-2/3 India. Our registered address: [Yugma Labs registered address — to be filled by founder]. Website: https://yugmalabs.ai. Data privacy contact: data-privacy@yugmalabs.ai.

For the purpose of the Digital Personal Data Protection Act, 2023 (DPDP Act) and the Information Technology Act, 2000, Yugma Labs is the **Data Fiduciary**.

---

## 2. What Data We Collect and Why

### 2.1 Browsing (anonymous — no account required)
When you browse a shop's catalog, we collect:
- **Device type, OS version, screen size** — to render Devanagari fonts correctly and optimize for your screen.
- **Shop URL / slug** — to show you the right shop's products.
- **Session activity** (pages viewed, items added to draft) — stored on your device and in our database scoped to this shop only. No cross-shop tracking.

**Why:** We need this to provide the browsing service. This is classified as **Legitimate Use** under DPDP Act §7(b) (contractual necessity) and §7(e) (public order/safety is not applicable — retained as contractual necessity).

### 2.2 When you commit to buy (OTP verification)
At the time you choose to commit to a purchase, we ask for:
- **Mobile phone number** — to verify your identity via OTP. This is a one-time step. We do not store the OTP.
- **Display name** — how you want to appear to the shopkeeper. Optional.

**Why:** Consent (DPDP Act §6). You initiate the OTP step voluntarily. Your phone number is used only to (a) verify your identity and (b) send you order-status messages from the shopkeeper. We do not use it for marketing.

### 2.3 Payment information
We do **not** store your UPI VPA, bank account number, or card details. Payment intent is constructed in your UPI app (e.g., GPay, PhonePe, Paytm) which handles your payment credentials. We only record whether a payment was received (yes/no + amount).

### 2.4 Voice notes in chat
If you send a voice note in the chat, the audio file is stored in Firebase Storage (Google Cloud, `asia-south1` region, India). It is accessible only to you and the shopkeeper you are chatting with. It is not shared with third parties.

### 2.5 Decision Circle (optional feature)
If you use the Decision Circle feature (invite family members to weigh in on a purchase), we store the participants' session IDs and persona labels you provide (e.g., "Mummy-ji", "Papa-ji"). We do not independently contact these participants; invitations are sent by you through your own messaging apps.

### 2.6 Shopkeeper (Operator) data
If you are a shopkeeper using the Yugma Dukaan Shopkeeper App:
- Your Google account email and photo are used for sign-in.
- Your shop ID and role are stored as Firebase Auth custom claims and in your operator record.
- Order history, inventory SKUs, and udhaar (credit) records are stored under your shop's namespace.

---

## 3. Data We Do NOT Collect

We do not collect:
- Precise or approximate **location** data.
- **Browsing history** outside the Yugma Dukaan app.
- **Contact lists** or device permissions beyond notification access.
- **Financial data** beyond confirming payment receipt.
- Any data that would classify Yugma Dukaan as an NBFC (Non-Banking Financial Company). The udhaar ledger feature records mutual agreements between shopkeeper and customer; it does not charge interest or impose penalties (technically enforced at the database schema layer).

---

## 4. How We Store and Protect Your Data

- **Location:** All data is stored in Google Cloud's `asia-south1` (Mumbai) region in compliance with DPDP Act data localisation guidance.
- **Encryption:** Data in transit uses TLS 1.3. Data at rest is encrypted by Google Cloud with AES-256.
- **Access control:** Multi-tenant security rules ensure your data (under `/shops/{shopId}/...`) is accessible only to you and the relevant shopkeeper. Cross-shop reads are technically blocked at the database rule layer and verified by automated tests on every code change.
- **Retention:** Customer-generated data is retained for the lifetime of your active relationship with the shop. Shopkeepers can initiate shop deactivation, which starts a retention window per our data deletion policy below. Voice notes are deleted when the associated project is permanently closed.

---

## 5. Your Rights Under DPDP Act 2023

Under the Digital Personal Data Protection Act, 2023, you have the right to:

| Right | What it means | How to exercise it |
|---|---|---|
| **Access** | Know what personal data we hold about you | Email us at data-privacy@yugmalabs.ai |
| **Correction** | Correct inaccurate personal data | Same as above |
| **Erasure** | Request deletion of your personal data | Same as above — we will delete your data within 30 days and confirm by email |
| **Grievance redressal** | Raise a complaint with our Data Protection Officer | DPO: [NAME + CONTACT — to be designated by founder before Phase B open beta] |
| **Nominate** | Nominate another person to exercise your rights if you are incapacitated | Contact us as above |

We will respond to all requests within **30 days**.

---

## 6. Data Sharing and Third Parties

We share your data with the following categories of processors **only** to deliver the service:

| Processor | What is shared | Purpose |
|---|---|---|
| **Google Firebase / Google Cloud** | All app data | Hosting, database, authentication, cloud functions. Google is bound by their Data Processing Agreement and GDPR-equivalent SCCs. |
| **Cloudinary** (Free tier) | Catalog product photos | Image hosting and optimization for the shopkeeper's product catalog. No customer personal data is sent to Cloudinary. |
| **Razorpay** (Phase 8 — not yet live) | Transaction amounts + UPI VPA (when you initiate UPI payment) | Payment processing. Razorpay's own privacy policy applies to payment data. |

We do **not** sell your personal data to any third party. We do not share your data with advertisers.

---

## 7. Cookies and Local Storage

Our apps use local device storage (not cookies) to remember your draft items and app preferences. No third-party tracking cookies are used. The marketing website (`*.yugmalabs.ai`) uses no advertising trackers.

---

## 8. Children's Privacy

Our service is intended for adults (18 years and above). We do not knowingly collect personal data from children under 18. If you believe a minor has provided us personal data, please contact us at the address below and we will delete it promptly.

---

## 9. Changes to This Policy

We will notify you of material changes to this policy via the app (in-app notification) and by updating the "Last Updated" date at the top of this page. Continued use of the service after the effective date constitutes acceptance of the revised policy.

---

## 10. Contact and Grievance Redressal

**Data Protection Officer (Grievance Officer under DPDP Act 2023 + IT Act §5A):**
[NAME — to be designated by founder before Phase B open beta]
Email: data-privacy@yugmalabs.ai (interim — will route to designated DPO once appointed; dpo@yugmalabs.ai alias to follow)
[Phone — to be added before Phase B open beta]
Postal address: [Yugma Labs registered address — to be filled by founder]

We aim to resolve all grievances within **30 days** of receipt.

If you are not satisfied with our response, you may approach the **Data Protection Board of India** (once constituted) or a court of competent jurisdiction.

---

*Yugma Labs — सुनील ट्रेडिंग कंपनी का डिजिटल दुकान*
