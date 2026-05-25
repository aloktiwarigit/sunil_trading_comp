# Shopkeeper / Technician Play Store Submission

Last checked: 2026-05-24

## App identity

- App name: Yugma Dukaan Ops
- Android package name: `ai.yugmalabs.dukaan.ops`
- Version: `0.1.0+1`
- Target SDK: 35
- Distribution artifact: Android App Bundle (`.aab`)

Do not create the Play Console app with any other package name. Google Play package names are permanent.

## Build

From `apps/shopkeeper_app`:

```powershell
$env:FIREBASE_ENV='prod'
flutter build appbundle --release --dart-define=FIREBASE_ENV=prod
```

Upload this file to Play Console:

```text
apps/shopkeeper_app/build/app/outputs/bundle/release/app-release.aab
```

Latest local verification:

- `flutter build appbundle --release --dart-define=FIREBASE_ENV=prod`: passed
- `flutter test`: passed
- Release manifest package: `ai.yugmalabs.dukaan.ops`
- Release manifest target SDK: `35`
- Advertising ID permissions: removed from the merged release manifest

## Firebase

Registered Firebase Android apps:

- Prod: `1:1066843618613:android:070562deae6db91c27e07c`
- Staging: `1:939619699554:android:d29c3aca7cf65056e3ba3b`
- Dev: `1:934939527575:android:39da33c481a9e01b98dcd2`

The local `google-services.prod.json`, `google-services.staging.json`, `google-services.dev.json`, and Dart Firebase options now point at `ai.yugmalabs.dukaan.ops`.

After the first Play upload, go to Play Console > App integrity > App signing, copy the Google Play app signing certificate SHA-1 and SHA-256, add them to the Firebase prod Android app above, then download an updated `google-services.prod.json` if Firebase creates new OAuth clients.

## Play Console setup

Create app:

- Default language: English (United States)
- App name: Yugma Dukaan Ops
- Type: App
- Free or paid: Free
- Category: Business
- Contact email: `support@yugmalabs.ai`
- Privacy policy URL: `https://yugma-dukaan-prod.web.app/privacy/`

Recommended first release track:

- Use internal testing first.
- Use closed testing for reviewer/operator validation because this is an invitation-only operations app.

Play App Signing:

- Use Play App Signing.
- For a new app, use the Google-generated app signing key unless there is a strong reason to manage the app signing key yourself.
- Keep `apps/shopkeeper_app/android/upload-keystore.jks` and `keystore.properties` private. This local key is the upload key.

## Store listing inputs

Use `docs/legal/shopkeeper-play-store-listing-v0.2.md` as the copy source.

Short description:

```text
Manage orders, inventory, chat, and daily shop work in one app.
```

Full description:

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

Access is invitation-based. You must have an approved Yugma Dukaan shop account and an operator role to use this app.
```

Assets:

- App icon: `apps/shopkeeper_app/app-icon-512.png` (`512x512`)
- Feature graphic: not found in repo yet; Play requires `1024x500`
- Phone screenshots: not found for shopkeeper app yet; Play requires at least 2

## App access

This app is restricted. In Play Console > App content > App access, mark that some functionality is restricted and provide reviewer credentials for a demo Google account bound to a sandbox shop/operator role.

Suggested reviewer note:

```text
Yugma Dukaan Ops is an invitation-only operations app for partner furniture shops.
The app requires Google Sign-In with a pre-approved operator account that has a
shopId and role binding. Without an approved operator binding, the app shows an
access pending state and no business data is loaded.

Please use the reviewer credentials provided in the Play Console credentials
field. The demo account is bound to a sandbox shop with non-PII catalog data.
```

## App content and policy items

Before submitting for review, finish these in Play Console:

- Privacy policy: use the live Firebase Hosting URL above unless the custom domain is fixed.
- Data safety: disclose operator email/name/profile photo, inventory photos, order/chat data, voice notes/audio, app interactions, crash logs, diagnostics, and service-provider processing by Firebase/Google Cloud.
- Ads: No.
- Advertising ID: No. The merged release manifest no longer contains advertising ID permissions.
- Content rating questionnaire.
- Target audience and content.
- App access reviewer credentials.
- Data deletion/contact instructions.

## Open blockers before production review

- Create/upload a shopkeeper feature graphic (`1024x500`).
- Capture at least 2 shopkeeper phone screenshots from sandbox/non-PII data.
- Replace placeholders in the privacy policy before public production.
- Add Google Play app signing certificate fingerprints to Firebase prod after the first Play upload.

## References

- Google Play app setup: https://support.google.com/googleplay/android-developer/answer/9859152
- Play App Signing: https://support.google.com/googleplay/android-developer/answer/9842756
- Target API requirements: https://support.google.com/googleplay/android-developer/answer/11926878
- Data safety form: https://support.google.com/googleplay/android-developer/answer/10787469
