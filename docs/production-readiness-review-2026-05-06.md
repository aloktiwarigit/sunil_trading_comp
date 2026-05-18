# Production Readiness Review - 2026-05-06

**Scope:** Yugma Dukaan customer and shopkeeper Android apps, Firebase prod backend, Play Store readiness.  
**Repo:** `c:\Alok\Business Projects\Almira-Project`  
**Target production Firebase project:** `yugma-dukaan-prod`  
**Review stance:** Not a public-production go yet. Android closed testing is close after the blockers below are resolved.

## Executive Decision

**Recommendation:** Do not submit public production yet.

The Android release build path is mostly healthy, and both production Android Firebase apps are registered with the current package names. The remaining blockers are release polish, production data readiness, legal/store metadata, and environment metadata hygiene.

## Blockers

### 1. Production Catalog Is Empty

Android builds currently point to `yugma-dukaan-prod`, but prod `sunil-trading-company` has no customer-visible catalog data.

Observed prod counts:

| Collection | Total | Active |
|---|---:|---:|
| `inventory` | 0 | 0 |
| `curatedShortlists` | 0 | 0 |
| `theme` | 0 | n/a |
| `operators` | 2 | n/a |
| `featureFlags` | 0 | n/a |
| `voiceNotes` | 0 | n/a |
| `golden_hour_photos` | 0 | n/a |

Dev has the working catalog:

| Collection | Total | Active |
|---|---:|---:|
| `inventory` | 6 | 6 |
| `curatedShortlists` | 5 | 5 |
| `theme` | 1 | n/a |

Impact:

- Customer app will not show the catalog in prod.
- Shopkeeper inventory correctly shows the empty-state text.
- Play Store screenshots cannot be captured from realistic prod data.

Required before production:

- Seed prod-safe `inventory`, `curatedShortlists`, and `theme/current`.
- Use only public-safe catalog/photo data.
- Re-test customer browse and shopkeeper inventory against prod after seeding.

### 2. Shopkeeper Launcher Label Is Not Branded

File: `apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml`

Current:

```xml
android:label="shopkeeper_app"
```

Expected:

```xml
android:label="Yugma Dukaan Ops"
```

Impact:

- Device launcher and Play review install will show `shopkeeper_app`.
- This looks unfinished for production and closed testing.

### 3. Legal And Play Store Submission Fields Are Incomplete

Play Store listing draft:

- `docs/legal/shopkeeper-play-store-listing-v0.2.md`

Open fields:

- Support email.
- Website.
- Public privacy policy URL.
- Reviewer login / app access instructions.
- Final Data Safety answers.
- Screenshots.
- App icon.
- Feature graphic.

Privacy policy draft:

- `docs/legal/privacy-policy-v0.1.md`

Open fields:

- Effective date.
- Registered address.
- Contact email.
- Lawyer review/approval.
- Public HTTPS hosting.

Impact:

- Play Console submission cannot be completed cleanly.
- Review may fail if app access instructions are missing, because the shopkeeper app requires Google sign-in and an approved operator record.

## High Priority Findings

### 4. FlutterFire Metadata Is Inconsistent

Actual Android config files currently point to prod and match the registered prod apps.

But per-app FlutterFire metadata still points to old dev app IDs:

- `apps/shopkeeper_app/firebase.json`
- `apps/customer_app/firebase.json`

Risk:

- A future `flutterfire configure` or config regeneration can overwrite the working prod Android config with stale dev package/app IDs.
- Dev still does not have Android apps registered for the new package names:
  - `ai.yugmalabs.dukaan`
  - `ai.yugmalabs.dukaan.ops`

Required:

- Decide the environment strategy:
  - separate dev/prod config files or flavors, or
  - one prod-only release branch config.
- Register new package names in `yugma-dukaan-dev` if dev builds are still expected.
- Regenerate/commit consistent FlutterFire metadata.

### 5. iOS Is Not Production Ready

Both apps still point iOS Firebase options at dev:

- `apps/shopkeeper_app/lib/firebase_options.dart`
- `apps/customer_app/lib/firebase_options.dart`

Firebase prod currently has no registered iOS apps.

Impact:

- Android-only release is acceptable.
- iOS production release is not ready.

Required if iOS is in scope:

- Register prod iOS apps.
- Download/regenerate iOS Firebase config.
- Validate bundle IDs.
- Build/sign iOS through the release pipeline.

### 6. App Versions Need Release Bump

Current versions:

| App | Current version |
|---|---|
| Shopkeeper | `0.1.0+1` |
| Customer | `0.2.0+2` |

Files:

- `apps/shopkeeper_app/pubspec.yaml`
- `apps/customer_app/pubspec.yaml`

Required:

- Bump versions before Play upload.
- Align Play release notes with the version bump.

## Medium Priority Findings

### 7. Shopkeeper Launcher Icons Need Production Polish

Shopkeeper launcher icon files are very small/default-looking compared with customer icons.

Required:

- Provide final branded launcher icons.
- Provide Play Store 512 x 512 app icon.
- Provide 1024 x 500 feature graphic.

### 8. Screenshots Need Seeded Prod-Safe Data

Recommended screenshot set:

1. Customer catalog browse with seeded SKUs.
2. Customer item detail.
3. Customer shortlist/curation.
4. Shopkeeper dashboard.
5. Shopkeeper inventory list.
6. Shopkeeper presence/settings.

Rules:

- Do not expose real customer phone numbers, addresses, names, private notes, or order data.
- Use prod-safe seeded demo content.

## Verified Ready Items

### Android Firebase Registration

Production Android apps exist and match current package names.

| App | Package | Firebase prod app ID | Status |
|---|---|---|---|
| Customer | `ai.yugmalabs.dukaan` | `1:1066843618613:android:8ccf1b6e793194e927e07c` | Active |
| Shopkeeper | `ai.yugmalabs.dukaan.ops` | `1:1066843618613:android:070562deae6db91c27e07c` | Active |

Registered SHA-1 hashes include the local release signing certificate and debug certificate:

- Release SHA-1: `34248e2ac5fe39990f2e19f76ca279975d2ba123`
- Debug SHA-1: `3df23e55392522dfc549d75e69c7c5aec5d2b8fa`

### Android Release Builds

Both current Android release AAB builds succeeded.

| App | Artifact | Approx size | Verification |
|---|---|---:|---|
| Shopkeeper | `apps/shopkeeper_app/build/app/outputs/bundle/release/app-release.aab` | 46.1 MB | `jarsigner` verified |
| Customer | `apps/customer_app/build/app/outputs/bundle/release/app-release.aab` | 48.1 MB | `jarsigner` verified |

Shopkeeper release APK also built and verified:

- `apps/shopkeeper_app/build/app/outputs/flutter-apk/app-release.apk`
- Approx size: 53.3 MB
- `apksigner verify` passed.

Note:

- `jarsigner` warns that the local certificate is self-signed and has no timestamp. That is normal for a local Android upload key path. Confirm Play App Signing/upload-key setup before final Play upload.

### Firebase Backend

Production Functions are active in `asia-south1`, including:

- `generateWaMeLink`
- `joinDecisionCircle`
- `provisionNewShop`
- `triggerMarketingRebuild`
- `updateMessagePreview`
- scheduled monitors/sweeps

HMAC-backed callable Functions have `JOIN_TOKEN_HMAC_SECRET` configured.

### Firestore Indexes

Production composite indexes are ready, including the inventory index required by shopkeeper inventory:

```text
inventory: isActive ASC, createdAt DESC
```

### Test And Build Gates Already Run In This Stabilization Session

Previously verified in this session:

- `apps/shopkeeper_app` tests: `84 passed`, `3 skipped`.
- `packages/lib_core` tests: `384 passed`, `13 skipped`.
- Firestore rules test file: `192 passed`.
- `dart pub global run melos run analyze`: passed.
- `git diff --check`: passed.
- Shopkeeper debug APK build: passed.
- Shopkeeper release APK/AAB builds: passed.
- Customer release AAB build: passed.

## Recommended Release Plan

### Step 1 - Small Code/Config Patch

- Change shopkeeper Android label to `Yugma Dukaan Ops`.
- Bump app versions.
- Update or deliberately document FlutterFire metadata strategy.
- Confirm final launcher icons.

### Step 2 - Prod Data Seed

- Dry-run copy from dev to prod for:
  - `shops/sunil-trading-company/inventory`
  - `shops/sunil-trading-company/curatedShortlists`
  - `shops/sunil-trading-company/theme/current`
- Write only after approval.
- Verify prod counts after write.
- Smoke test customer browse and shopkeeper inventory against prod.

### Step 3 - Play Console Prep

- Finalize public privacy policy URL.
- Fill support email and website.
- Complete Data Safety form using the implemented Firebase/Cloudinary behavior.
- Provide reviewer app access instructions or demo account.
- Upload app icon, feature graphic, and screenshots.

### Step 4 - Closed Testing

- Upload AABs to internal/closed testing first.
- Install from Play track, not local APK.
- Verify:
  - Google sign-in works.
  - Operator role resolves.
  - Inventory loads seeded prod data.
  - Customer catalog loads seeded prod data.
  - App Check/Firebase access does not reject Play-installed builds.

### Step 5 - Public Production Decision

Only move beyond closed testing after:

- Prod catalog/theme seeded and verified.
- Legal/privacy policy finalized and publicly hosted.
- Store listing assets approved.
- Play-installed build smoke-tested.
- No raw Firebase/rules/index errors visible in user flows.

## Current Go/No-Go

| Target | Status |
|---|---|
| Android local release build | Go |
| Android closed testing upload | Go after label/version/listing fields are fixed |
| Android public production | No-go until prod data, legal, assets, and Play-installed smoke are complete |
| iOS production | No-go |
