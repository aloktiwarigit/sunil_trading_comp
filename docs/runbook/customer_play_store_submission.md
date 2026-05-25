# Customer Play Store Submission

Last checked: 2026-05-24

## App identity

- App name: Yugma Dukaan
- Android package name: `ai.yugmalabs.dukaan.customer`
- Version: `0.2.0+2`
- Target SDK: 35
- Distribution artifact: Android App Bundle (`.aab`)

Do not create the Play Console app with any other package name. Google Play package names are permanent.

## Build

From `apps/customer_app`:

```powershell
$env:FIREBASE_ENV='prod'
flutter build appbundle --release --dart-define=FIREBASE_ENV=prod
```

Upload this file to Play Console:

```text
apps/customer_app/build/app/outputs/bundle/release/app-release.aab
```

Latest local verification:

- `flutter build appbundle --release --dart-define=FIREBASE_ENV=prod`: passed
- `flutter test`: passed
- Release manifest package: `ai.yugmalabs.dukaan.customer`
- Release manifest target SDK: `35`
- Advertising ID permissions: removed from the merged release manifest

## Firebase

Registered Firebase Android apps:

- Prod: `1:1066843618613:android:c66aa7a2a50716c927e07c`
- Dev: `1:934939527575:android:c3627ecadbd4f75298dcd2`

The local `google-services.prod.json`, `google-services.dev.json`, and Dart Firebase options now point at the new package.

After the first Play upload, go to Play Console > App integrity > App signing, copy the Google Play app signing certificate SHA-1 and SHA-256, add them to the Firebase prod Android app above, then download an updated `google-services.prod.json` if Firebase creates new OAuth clients.

## Play Console setup

Create app:

- Default language: English (United States)
- App name: Yugma Dukaan
- Type: App
- Free or paid: Free
- Contact email: use the production support email for Yugma Dukaan
- Declarations: accept Developer Program Policies, US export laws, and Play App Signing terms

Recommended first release track:

- Use internal testing first.
- Then closed testing or open testing after the privacy policy, screenshots, and app-content declarations are final.

Play App Signing:

- Use Play App Signing.
- For a new app, use the Google-generated app signing key unless there is a strong reason to manage the app signing key yourself.
- Keep `apps/customer_app/android/upload-keystore.jks` and `key.properties` private. This local key is the upload key.

## Store listing inputs

Use `docs/legal/play-store-listing-v0.1.md` as the copy source.

Assets:

- App icon: `apps/customer_app/app-icon-512.png` (`512x512`)
- Feature graphic: `apps/customer_app/Feature-Graphics-1024x500.png` (`1024x500`)
- Screenshots: use current customer app screenshots from `snapshots/` or capture fresh Play-sized screenshots before review

Suggested category:

- Shopping

## App content and policy items

Before submitting for review, finish these in Play Console:

- Privacy policy URL: must be live, public, non-editable by users, and must not contain placeholders.
- Data safety: disclose phone number, optional display name, order/chat content, voice notes, app interactions, crash logs, diagnostics, and service-provider processing by Firebase/Google Cloud.
- Ads: No.
- Advertising ID: No. The merged release manifest no longer contains advertising ID permissions.
- Financial features: disclose UPI/COD/bank-transfer purchase flow accurately. The app constructs UPI intents but does not store UPI IDs, bank accounts, or card details.
- Content rating questionnaire.
- Target audience and content.
- Data deletion/contact instructions.
- App access instructions if reviewers need a seeded shop link or test phone flow.

## Open blockers before public production

- Replace placeholders in `docs/legal/privacy-policy-v0.1.md`, especially registered address, DPO/grievance officer, phone, and final legal review note.
- Confirm the privacy and terms pages are deployed at the URLs used in Play Console.
- Add the Google Play app signing certificate fingerprints to Firebase prod after the first Play upload.
- Decide whether the first external release should be closed testing or open testing.

## References

- Google Play app setup: https://support.google.com/googleplay/android-developer/answer/9859152
- Play App Signing: https://support.google.com/googleplay/android-developer/answer/9842756
- Target API requirements: https://support.google.com/googleplay/android-developer/answer/11926878
- Data safety form: https://support.google.com/googleplay/android-developer/answer/10787469
