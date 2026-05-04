# DPDP Consent Notice — Yugma Dukaan
**Version:** v0.1 draft — pending lawyer review
**DPDP Act 2023 reference:** §6 (Consent), §7 (Legitimate Use), §11 (Rights of Data Principal)

This document contains two versions of the in-app consent notice:
(a) English — for reference and Play Store data-safety form
(b) Hindi — for display to end users

> **Implementation note:** This notice must be displayed before first collection of personal data (i.e., before the OTP phone number is requested at the commit step). Anonymous browsing does not require this notice; only the commit step does.

---

## (a) English — Consent Notice

**Before we ask for your phone number, here's what you need to know:**

When you choose to commit to a purchase, Yugma Dukaan asks for your phone number to:
1. **Verify your identity** via a one-time SMS code (OTP). We use this to confirm you are a real person and prevent misuse.
2. **Share your contact with the shopkeeper** so they can confirm delivery arrangements.

**What we do NOT do:**
- We do not use your phone number for marketing or advertising.
- We do not share your phone number with any company other than the shopkeeper you are buying from.
- We do not store your UPI payment details (your UPI app handles those).

**Your rights:**
- You can ask us to delete your data at any time by emailing `data-privacy@yugmalabs.ai`.
- You can withdraw consent by stopping use of the Service.
- You have the right to know what data we hold about you.

**By tapping "Confirm OTP", you consent to the above.**

Full Privacy Policy: [URL to be added]
Full Terms of Service: [URL to be added]

---

## (b) Hindi — Consent Notice (OTP स्क्रीन पर दिखाएँ)

**आगे बढ़ने से पहले, यह जानना ज़रूरी है:**

जब आप कोई सामान ख़रीदने का फ़ैसला करते हैं, तो Yugma Dukaan आपका फ़ोन नंबर इसलिए माँगता है:
1. **आपकी पहचान verify करने के लिए** — एक SMS OTP भेजकर। यह सिर्फ़ यह पक्का करने के लिए है कि आप एक असली इंसान हैं।
2. **दुकानदार से संपर्क के लिए** — ताकि वो आपसे delivery की बात कर सकें।

**हम क्या नहीं करते:**
- आपका नंबर किसी विज्ञापन या marketing के लिए इस्तेमाल नहीं होता।
- आपका नंबर किसी और कंपनी को नहीं दिया जाता — सिर्फ़ आपके दुकानदार को।
- आपकी UPI/payment जानकारी हम store नहीं करते।

**आपके अधिकार:**
- आप कभी भी अपना data delete करवा सकते हैं — `data-privacy@yugmalabs.ai` पर email करें।
- आप कभी भी app छोड़कर consent वापस ले सकते हैं।
- आप पूछ सकते हैं कि हमारे पास आपका कौन सा data है।

**"OTP Confirm करें" दबाने से आप ऊपर लिखी बातों से सहमत होते हैं।**

Privacy Policy (पूरी): [URL add करें]
Terms of Service: [URL add करें]

---

## Implementation spec for engineering

```
Screen: OTP Entry Screen (customer_app/lib/features/auth/otp_screen.dart or equivalent)
Trigger: Before the phone number field is shown
Type: Bottom sheet or inline disclosure text — NOT a full-screen modal
Max text: Hindi version above (~180 words) — display in Mukta 13sp, #666666
CTA: "OTP Confirm करें" button — unchanged behavior
Tap outside / dismiss: treat as NOT consenting — show the browse-only state
Consent record: write consent timestamp + version to /customers/{uid}/consentLog/{timestamp}
DPDP requirement: store evidence of consent per §6(2) — timestamp + notice version sufficient
```

---

## Data Safety Form answers (Play Console)

**Data types collected:**

| Category | Type | Required | Shared | Encrypted | Deletable |
|---|---|---|---|---|---|
| Contact info | Phone number | Yes (at commit) | With shopkeeper | Yes (transit + rest) | Yes |
| Contact info | Name (display) | No (optional) | With shopkeeper | Yes | Yes |
| App activity | In-app messages (text + voice) | Yes | Shopkeeper only | Yes | Yes |
| Purchase history | Products viewed, order status | Yes | Shopkeeper only | Yes | Yes |
| App info & performance | Crash logs (Firebase Crashlytics) | Yes | Google only | Yes | No (aggregated) |

**Data NOT collected:** Location, contacts, browsing history outside the app, financial payment data, biometrics.

**No data is sold to third parties.**

**Data is used only for:** Providing the core shopping service + internal analytics (PostHog, anonymised + aggregated).
