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

- Required support email: `TODO`
- Website: `TODO`
- Privacy policy URL: `TODO - host docs/legal/privacy-policy-v0.1.md on a public HTTPS URL before submission`

## Store Assets Checklist

### Required

- App icon: 512 x 512 PNG.
- Feature graphic: 1024 x 500 JPEG or 24-bit PNG.
- Minimum 2 phone screenshots.
- Privacy policy URL.
- Data safety form.
- App access instructions for Google review, because the app requires Google sign-in and approved operator access.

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

## Data Safety Draft

Final answers must match the implemented app and Firebase/Google SDK behavior at submission time.

Likely collected data:

- Name and email address from Google sign-in for operators.
- User IDs and operator role for access control.
- App activity and diagnostics through Firebase Analytics, Crashlytics, and Performance if enabled.
- Photos/audio only when the operator records or uploads catalog content.
- Customer/order data entered or managed by the shop team.

Likely purpose:

- App functionality.
- Account management.
- Security and fraud prevention.
- Analytics and diagnostics.

Data sharing:

- Firebase/Google services as infrastructure providers.
- Cloudinary/Firebase Storage for uploaded catalog media if enabled.

Open submission checks:

- Confirm whether Play App Signing is enabled.
- Confirm App Check enforcement for prod Firebase services.
- Confirm production privacy policy URL.
- Provide reviewer login or demo operator account.
- Seed production-safe demo catalog data before screenshots.
