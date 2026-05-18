# Staging Firebase setup runbook

**Purpose:** document the exact steps to enable `yugma-dukaan-staging` (and eventually `yugma-dukaan-prod`) to the same service baseline as `yugma-dukaan-dev`. This is a **dev-env decision that requires Alok's approval** — the runbook exists so that when the approval lands, the steps are mechanical and fast.

**Current state (as of Phase 1.8, 2026-04-11):**

```
yugma-dukaan-dev      ✅ Firestore deployed, Auth enabled, apps registered, rules deployed
yugma-dukaan-staging  ⏸ Project exists, NO services enabled
yugma-dukaan-prod     ⏸ Project exists, NO services enabled
```

**Why `staging` before `prod`:** per Brief §9 R9, the first time multi-tenant logic is exercised in production is the highest-risk moment in the product timeline. Staging absorbs that risk first. Sprint 5 integration tests + Sprint 6 Month 3 gate validation both run against staging, not dev, so the `dev` project stays available for day-to-day development.

---

## Prerequisites (one-time per environment)

### 1. Alok's approval
Staging setup touches billing (Blaze upgrade), rule deployment, and custom-claim provisioning — all outside the "autonomous commit at phase boundary" scope. Never run this runbook without an explicit go from Alok.

### 2. Firebase CLI authenticated
```bash
firebase login
# Verify:
firebase projects:list | grep yugma-dukaan
```

Expect 3 projects: `yugma-dukaan-dev`, `yugma-dukaan-staging`, `yugma-dukaan-prod`.

### 3. The `staging` alias exists in `.firebaserc`
Verify with `firebase use` — the list should include `staging`. If not, add it:

```bash
firebase use --add
# Select yugma-dukaan-staging → alias staging
```

---

## Step 1 — Enable Firestore (one-time)

```bash
firebase use staging
firebase firestore:databases:list
```

If the default database does not exist, create it in `asia-south1` (Mumbai) — **this must match dev exactly** per SAD §1. Firestore region cannot be changed after creation.

1. Open the Firebase console → Firestore Database → Create database
2. Select **asia-south1 (Mumbai)**
3. Start in **production mode** (rules will be deployed in step 3 below — do NOT use "test mode")

---

## Step 2 — Enable Authentication providers

Firebase console → Authentication → Get started, then enable:

| Provider | Why |
|---|---|
| **Anonymous** | Customer app browse phase (PRD I6.1 + I6.2) |
| **Phone** | Customer app commit phase (PRD I6.2 + C3.4) — uses the 10k/mo Blaze free quota |
| **Google** | Shopkeeper ops app (PRD S4.1) |

No Apple / Facebook / email — not in scope per Brief §10.

---

## Step 3 — Deploy Firestore rules + indexes

From the project root:

```bash
cd "C:/Alok/Business Projects/Almira-Project"
firebase deploy --only firestore:rules,firestore:indexes --project yugma-dukaan-staging
```

Verify:

```bash
firebase firestore:rules --project yugma-dukaan-staging
# Should print the current firestore.rules version with Sprint 1.4 + 2.x fixes
```

**Drift §15.2.C — RESOLVED:** the rule layer (lines 48-52) now uses canonical `'bhaiya' / 'beta' / 'munshi'` to match the Dart enum. This was confirmed during P0-B; the test seed + helper were the stale piece, and that has been corrected. The remaining piece (drift §15.2.L) is the `signupNewOperator` Cloud Function — when it lands, it must issue custom claims with these canonical role names, not the old `'shopkeeper'/'son'`.

---

## Step 4 — Register both apps via flutterfire

```bash
cd apps/customer_app
flutterfire configure --project yugma-dukaan-staging
# This regenerates lib/firebase_options.dart — you'll need to choose
# a dart-only mode that does NOT overwrite the dev options.
# RECOMMENDED: use the `--config-out` flag to write to a separate file
# (e.g. firebase_options_staging.dart) so the dev + staging options
# can coexist. The app's main.dart switches between them via a
# --dart-define flag at build time.

cd ../shopkeeper_app
flutterfire configure --project yugma-dukaan-staging
```

**IMPORTANT:** Do NOT run `flutterfire configure` with the default output path when the dev options are already committed — that will clobber dev. The SAD §3 build pipeline expects dev / staging / prod options to coexist in the same repo selectable at build time. This is a one-time per-environment decision.

---

## Step 5 — Enable Storage (deferred until B1.6 voice notes land)

Storage is required by the `MediaStoreCloudinaryFirebase.uploadVoiceNote` path (Phase 1.1). Until Sprint 3 B1.3 / B1.6 actually need to upload voice notes against staging, Storage stays un-enabled.

When ready:

1. Firebase console → Storage → Get started
2. Select the same region (`asia-south1`) — MUST match Firestore
3. Start in **production mode**
4. Deploy `storage.rules`:
   ```bash
   firebase deploy --only storage --project yugma-dukaan-staging
   ```

---

## Step 5.5 — App Check enforcement (Console toggle, P0-C ops step)

The customer + shopkeeper apps already activate App Check at boot (Play Integrity / DeviceCheck in release; debug provider in debug). The two callable Cloud Functions ship with `enforceAppCheck: true` in their onCall options. **For Firestore + Storage**, App Check enforcement must be toggled in the Firebase Console — there is no firebase.json directive for this.

For each environment (`yugma-dukaan-dev`, `yugma-dukaan-staging`, `yugma-dukaan-prod`):

1. Firebase Console → **App Check** → **Apps** tab.
2. For each registered app (customer_app Android, customer_app iOS, shopkeeper_app Android, shopkeeper_app iOS), confirm the attestation provider is configured (Play Integrity for Android release, DeviceCheck for iOS — already done as part of the SDK init).
3. Switch to the **APIs** tab.
4. For **Cloud Firestore**: change "Enforcement" from `Unenforced` → `Enforced`.
5. For **Cloud Storage for Firebase**: same toggle.
6. (Cloud Functions: enforcement is per-function via `enforceAppCheck: true` — already in code, no Console step.)

**Do this AFTER the apps have been released for at least one full release cycle.** Switching to Enforced before all clients ship App Check tokens will lock out legitimate users.

Drift §15.1.C is fully resolved only after this Console toggle lands per environment.

---

## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)

The `joinDecisionCircle` and `generateWaMeLink` Cloud Functions both declare a Firebase Secret Manager dependency:

```typescript
secrets: ['JOIN_TOKEN_HMAC_SECRET']
```

This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.

For each environment, generate a 64-character random secret and bind it once:

```bash
# Generate a secret value (saved nowhere — feed it directly to firebase).
openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
```

Or interactively (Firebase prompts for the value, accepts paste):

```bash
firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
# (paste 64+ random hex chars when prompted)
```

Then redeploy the affected functions so they pick up the new secret binding:

```bash
firebase deploy --only functions:joinDecisionCircle,functions:generateWaMeLink \
  --project yugma-dukaan-{env}
```

**Secret rotation:** if the secret is suspected compromised, generate a new one with the same command (Firebase versions secrets — old tokens will fail to verify, which is the desired behavior). Allow a 7-day overlap if you can — that's the default token TTL, and any in-flight wa.me link minted under the old secret will be unverifiable post-rotation. For the v1 single-shop flagship, instant rotation is fine.

**Local emulator:** when running the functions emulator, set the secret via `.secret.local`:

```bash
echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
```

(`.secret.local` is gitignored.)

Drift §15.1.A is fully resolved only after this secret is set per environment.

---

## Step 5.6 — Codex review gate branch protection (P0-Q ops step)

`.github/workflows/codex-review-gate.yml` exists and runs on every PR — but for it to actually block merges, the GitHub branch protection rule needs to require it.

For the `main` branch:

1. GitHub repo → **Settings** → **Branches**.
2. Add or edit the protection rule for `main`.
3. Tick **"Require status checks to pass before merging"**.
4. In the search box, look up `Codex review gate / verify-marker` and add it to the required checks list.
5. (Recommended also) tick **"Require branches to be up to date before merging"** so the marker check sees the merge commit's diff, not stale base.
6. Save.

Now any PR without a fresh `.codex-review-passed` marker (added or refreshed within the PR's commit range) cannot be merged. Drift §15.2.Q is fully resolved only after this branch-protection step lands.

Repeat the same for any other long-lived branches (none today).

---

## Step 5.7 — Provision Firestore backup GCS bucket (P0-A9 ops step)

`functions/src/firestore_backup.ts` runs daily at 04:00 IST and exports the entire `(default)` Firestore database to `gs://{projectId}-firestore-backups/{YYYY-MM-DD}/`. The bucket and its IAM bindings are not created automatically by `firebase deploy`, so each environment needs this one-time manual provisioning.

See `docs/runbook/disaster_recovery.md` for the corresponding restore drill (RTO=4h, RPO=24h).

### Step 5.7.1 — Create the bucket per environment

```bash
# Replace {env} with dev | staging | prod.
PROJECT="yugma-dukaan-{env}"
BUCKET="gs://${PROJECT}-firestore-backups"

# Standard storage class, asia-south1 region (matches Firestore + Cloud Functions).
gsutil mb -p "${PROJECT}" -c standard -l asia-south1 -b on "${BUCKET}"
```

`-b on` enables uniform bucket-level access (rules out per-object ACL drift).

### Step 5.7.2 — Lifecycle: delete after 30 days

Per ADR / drift §15.2.X retention budget — 30 days of dailies is enough for RPO=24h coverage and well under DPDP §8(7) erasure timelines. Save the following as `lifecycle.json`:

```json
{
  "lifecycle": {
    "rule": [
      {
        "action": { "type": "Delete" },
        "condition": { "age": 30 }
      }
    ]
  }
}
```

Apply it:

```bash
gsutil lifecycle set lifecycle.json "${BUCKET}"
# Verify:
gsutil lifecycle get "${BUCKET}"
```

### Step 5.7.3 — IAM bindings

Two bindings are required:

```bash
# 1. Cloud Functions runtime SA needs Datastore export/import on the project.
#    The default Gen 2 runtime SA is the Compute Engine default SA:
#    {project-number}-compute@developer.gserviceaccount.com
PROJECT_NUMBER="$(gcloud projects describe "${PROJECT}" --format='value(projectNumber)')"
RUNTIME_SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"

gcloud projects add-iam-policy-binding "${PROJECT}" \
  --member="serviceAccount:${RUNTIME_SA}" \
  --role="roles/datastore.importExportAdmin"

# 2. Firestore service agent needs storage.admin on the backup bucket.
#    The Firestore service agent is provisioned the first time you use
#    Firestore export — its email is service-{project-number}@gcp-sa-firestore.iam.gserviceaccount.com.
FIRESTORE_SA="service-${PROJECT_NUMBER}@gcp-sa-firestore.iam.gserviceaccount.com"

gsutil iam ch \
  "serviceAccount:${FIRESTORE_SA}:roles/storage.admin" \
  "${BUCKET}"
```

> If the Firestore service agent doesn't exist yet (fresh project), trigger it once with a manual `gcloud firestore export gs://${PROJECT}-firestore-backups/bootstrap` — the first export auto-provisions the agent.

### Step 5.7.4 — Verify the schedule lands after deploy

After `firebase deploy --only functions:firestoreBackup --project {env}`:

```bash
# Confirm the Cloud Scheduler job exists and runs at 04:00 IST.
gcloud scheduler jobs list --project="${PROJECT}" --location=asia-south1 \
  | grep firestoreBackup

# After the first run (next day 04:00 IST), confirm output:
gsutil ls "${BUCKET}/"
firebase firestore:get system/firestore_backups/history --project "${PROJECT}" --limit 1
```

The audit row at `/system/firestore_backups/history/{auto}` should show `completedAt`, `outputUri`, and a non-empty `operationName`.

---

## Step 6 — Blaze upgrade + budget alerts + kill-switch function deploy

**Required before:** Cloud Functions deploy (Sprint 5–6), Phone Auth SMS beyond free quota, or any scheduled job.

### Step 6.1 — Blaze upgrade
1. Firebase console → Settings → Usage and billing → Modify plan → Blaze (Pay-as-you-go)
2. Link a billing account (requires Google Cloud billing account)

### Step 6.2 — Budget alerts (minimum safety)
3. Set up budget alerts at **$0.10 / $0.50 / $1.00** per Brief §10 + ADR-007:
   - Firebase console → Settings → Billing → Budgets & alerts
   - Create budget → amount = $1.00
   - Alerts at 10% / 50% / 100% of budget
   - Subscribe the Yugma Labs ops contact email (`aloktiwari49@gmail.com`)

This gives email-to-operator notifications immediately. That's the minimum safety.

### Step 6.3 — Pub/Sub topic + kill-switch function (automated response)

For automated circuit-breaker behavior (not just email), wire a Pub/Sub topic:

4. Go to Google Cloud Console → Billing → Budgets → your budget → "Edit" → Notifications → "Pub/Sub" section → "Connect a Cloud Pub/Sub topic"
5. Create a topic named exactly **`budget-alerts`** in the same GCP project (e.g., `yugma-dukaan-dev`)
6. Save the budget. Cloud Billing will start publishing threshold crossings to the topic.

### Step 6.4 — Pre-deploy IAM fix (required first time per GCP project)

**Lesson learned from the 2026-04-11 first-deploy attempt:** Google Cloud tightened default IAM policies in 2024. The first-time `firebase deploy --only functions` on a fresh Blaze project returns:

```
Build failed with status: FAILURE. Could not build the function due
to a missing permission on the build service account.
```

**Fix (via Cloud Console IAM UI):**

1. Open https://console.cloud.google.com/iam-admin/iam?project=yugma-dukaan-dev
2. Find the **compute default service account** — ends in `{project-number}-compute@developer.gserviceaccount.com` (e.g., `934939527575-compute@developer.gserviceaccount.com` for dev)
3. Click the pencil icon to edit → **Add another role** → add all of:
   - `Cloud Build Service Account`
   - `Artifact Registry Writer`
   - `Storage Object Viewer`
   - `Logs Writer`
4. Save
5. Also verify the **Cloud Build service account** (`{project-number}@cloudbuild.gserviceaccount.com`) has the `Cloud Build Service Account` role — usually does by default but tightened orgs may not

**Fix (via gcloud CLI alternative):**
```bash
PROJECT=yugma-dukaan-dev
PROJECT_NUMBER=$(gcloud projects describe $PROJECT --format='value(projectNumber)')
COMPUTE_SA="$PROJECT_NUMBER-compute@developer.gserviceaccount.com"

gcloud projects add-iam-policy-binding $PROJECT \
  --member="serviceAccount:$COMPUTE_SA" \
  --role="roles/cloudbuild.builds.builder"

gcloud projects add-iam-policy-binding $PROJECT \
  --member="serviceAccount:$COMPUTE_SA" \
  --role="roles/artifactregistry.writer"

gcloud projects add-iam-policy-binding $PROJECT \
  --member="serviceAccount:$COMPUTE_SA" \
  --role="roles/storage.objectViewer"
```

### Step 6.5 — Deploy the kill-switch Cloud Function

Phase 2.x scaffolded the `killSwitchOnBudgetAlert` function (PRD I6.8 + SAD §7 Function 1). Deploy it once Blaze + budget + Pub/Sub + IAM are wired:

```bash
cd "C:/Alok/Business Projects/Almira-Project"
firebase deploy --only functions --project yugma-dukaan-dev --force
```

**Always include `--force`** on first deploy so Firebase auto-sets the Artifact Registry cleanup policy (keeps only recent container images, stays inside the 500 MB free-tier ceiling).

Expected output:
```
=== Deploying to 'yugma-dukaan-dev'...
i  deploying functions
i  functions: preparing functions directory for uploading...
i  functions: packaged C:\Alok\...\functions (XX.XX KB) for uploading
✔  functions: functions folder uploaded successfully
i  functions: creating Node.js 22 function killSwitchOnBudgetAlert(asia-south1)...
✔  functions[killSwitchOnBudgetAlert(asia-south1)]: Successful create operation.
Function URL: (pubsub trigger — no HTTPS URL)
✔  Deploy complete!
```

### Step 6.5 — Verify subscriber

After deploy, confirm the function is attached to the topic:
```bash
gcloud pubsub topics list-subscriptions budget-alerts --project=yugma-dukaan-dev
```
Expected: at least one subscription whose target is the deployed function.

### Step 6.6 — Sanity test (optional but recommended)

Manually publish a test payload to the topic to exercise the function end-to-end:
```bash
gcloud pubsub topics publish budget-alerts \
  --project=yugma-dukaan-dev \
  --message='{"budgetDisplayName":"test","costAmount":0.3,"budgetAmount":1.0,"currencyCode":"USD"}'
```

Expected: the function logs the alert at 30% (informational). Check via `firebase functions:log --project yugma-dukaan-dev` — should see `"Budget alert at 30.0% — informational"`.

**Do NOT publish a test payload with `costAmount >= 1.0` unless you want to flip the kill-switch on the real tenant.** The 100% threshold writes real kill-switch flags to every shop's `featureFlags/runtime` doc, which would freeze real adapters.

**Safety posture:** the $1 cap is a safety rail against SMS pumping attacks or runaway queries — NOT an expected spend. Real staging traffic at one-shop scale should cost $0.00 across an entire month. If staging ever approaches the cap, treat it as an incident and investigate before raising the cap.

---

## Step 7 — Seed the synthetic `shop_0` tenant

```bash
cd tools
npm ci
npm run build
GCLOUD_PROJECT=yugma-dukaan-staging node dist/seed_synthetic_shop_0.js
```

This creates one document of every entity type under `/shops/shop_0/`. The cross-tenant integrity test (`cross_tenant_integrity_test.dart`) uses these docs to assert a `shop_1` authed session cannot read or write them.

Without the seed, the cross-tenant test will silently pass against an empty tenant — which is a false positive.

---

## Step 8 — Deploy the first operator (manual, per PQ-C locked answer)

Per PRD PQ-C the first Operator doc must be created manually during shop onboarding (Yugma Labs ops action, not a self-serve flow). For the staging test run:

1. Ask Alok to sign in to a test Gmail account on a test Android device
2. Note the resulting Firebase UID from Firebase console → Authentication
3. Create the Operator document at `/shops/sunil-trading-company/operators/{uid}` with:
   ```json
   {
     "uid": "<google-uid>",
     "shopId": "sunil-trading-company",
     "role": "bhaiya",
     "displayName": "Sunil (staging test)",
     "email": "<test-email>",
     "joinedAt": <server-timestamp>,
     "permissions": {
       "canEditInventory": true,
       "canApproveDiscounts": true,
       "canRecordUdhaar": true,
       "canDeleteOrders": true,
       "canManageOperators": true
     },
     "weeklyHoursCommitted": 20
   }
   ```

After this, the shopkeeper_app signed in with that Gmail account gets full bhaiya access to staging's `sunil-trading-company` tenant.

---

## Step 9 — Smoke test

From the customer_app:

```bash
cd apps/customer_app
flutter run --dart-define=FIREBASE_ENV=staging
```

Expected:
- Anonymous sign-in succeeds silently
- Shop document loads (the one from `seed_synthetic_shop_0.js` + any manually seeded docs)
- Cross-tenant integrity test passes against the staging tenant
- Crashlytics + Analytics events start appearing in the staging project's Firebase console within 30 seconds

If any of these fails, do NOT proceed to the Month 3 gate validation — fix the staging bootstrap first.

---

## Rollback

If staging ever gets corrupted (wrong data, wrong rules version, wrong auth provider config):

1. Firebase console → Firestore → select the database → **Clear all data** (not "delete database" — that requires re-creation)
2. Re-deploy rules: `firebase deploy --only firestore:rules --project yugma-dukaan-staging`
3. Re-seed: `GCLOUD_PROJECT=yugma-dukaan-staging node tools/dist/seed_synthetic_shop_0.js`
4. Re-create the first Operator doc (step 8)

Prod rollback is **never** done via this runbook — production recovery is a separate incident response playbook that doesn't exist yet (Sprint 6 deliverable).

---

## When to run this runbook

**Trigger 1:** Sprint 5 integration test preparation. Alok approves → run steps 1–8 in one sitting, then proceed to integration test script.

**Trigger 2:** Sprint 6 Month 3 gate validation. By this point staging should already be fully configured — this trigger is only a sanity-check re-run of step 9 smoke test.

**Trigger 3:** Staging corruption incident. Run the rollback + re-run of steps 3, 7, 8.

---

---

## Build commands per environment

### Dev (local development — default)
```
flutter run --debug
# or
flutter build apk --debug
```
No extra flags needed. `FIREBASE_ENV` defaults to `dev`, which selects
`firebase_options_dev.dart` (real dev credentials, safe to commit).

### Staging
```bash
# First, ensure firebase_options_staging.dart has real credentials:
flutterfire configure --project yugma-dukaan-staging \
  --out apps/shopkeeper_app/lib/firebase_options_staging.dart

# Build — FIREBASE_ENV must be set BOTH as an OS env var (so the Android
# Gradle plugin in build.gradle.kts picks the right google-services.{env}.json)
# AND as a --dart-define (so the Flutter app selects the right
# FirebaseOptions). Flutter's --dart-define does NOT propagate to Gradle.

# macOS / Linux:
FIREBASE_ENV=staging flutter build apk --release --dart-define=FIREBASE_ENV=staging
FIREBASE_ENV=staging flutter build ipa --release --dart-define=FIREBASE_ENV=staging

# Windows PowerShell:
$env:FIREBASE_ENV='staging'; flutter build apk --release --dart-define=FIREBASE_ENV=staging
$env:FIREBASE_ENV='staging'; flutter build ipa --release --dart-define=FIREBASE_ENV=staging
```

### Production
```bash
# First, ensure firebase_options_prod.dart has real credentials:
flutterfire configure --project yugma-dukaan-prod \
  --out apps/shopkeeper_app/lib/firebase_options_prod.dart

# Build — same dual-set rule as staging: FIREBASE_ENV in the env AND
# --dart-define. If you forget the env var, Gradle silently builds against
# google-services.json (which on most workspaces is dev), while Dart talks
# to prod Firebase — a split-brain that breaks Google Sign-In + FCM.

# macOS / Linux:
FIREBASE_ENV=prod flutter build apk --release --dart-define=FIREBASE_ENV=prod
FIREBASE_ENV=prod flutter build ipa --release --dart-define=FIREBASE_ENV=prod

# Windows PowerShell:
$env:FIREBASE_ENV='prod'; flutter build apk --release --dart-define=FIREBASE_ENV=prod
$env:FIREBASE_ENV='prod'; flutter build ipa --release --dart-define=FIREBASE_ENV=prod
```

Note: Never run a release build for staging/prod without first running
`flutterfire configure` for that environment. The `assertFirebaseEnvConfigured()`
call in `firebase_env.dart` will throw a `StateError` at app startup if
placeholder credentials are detected — the build fails fast with a clear error
rather than silently connecting to the wrong Firebase project. Likewise the
Android Gradle plugin (`android/app/build.gradle.kts`) throws a
`GradleException` if FIREBASE_ENV is set to an env whose
`google-services.{env}.json` is missing from `android/app/`.

The committed `firebase_options_staging.dart` and `firebase_options_prod.dart`
are **template files** with placeholder strings. They compile cleanly and
are safe to commit. Only the real-credential output (which you must NOT
commit) enables actual staging/prod connectivity.

---

---

## iOS GoogleService-Info.plist setup

`GoogleService-Info.plist` is gitignored (see `apps/shopkeeper_app/ios/.gitignore`). You must place the real file for each environment before building or running the iOS app.

### Step 1 — Download the plist for each environment

1. Open the [Firebase Console](https://console.firebase.google.com/).
2. Select the Firebase project for the target environment (`yugma-dukaan-dev`, `yugma-dukaan-staging`, or `yugma-dukaan-prod`).
3. Go to **Project Settings** (gear icon) → **Your apps** → select the iOS app (bundle ID `com.yugmalabs.shopkeeperApp` or similar).
4. Click **Download GoogleService-Info.plist**.
5. Place it at `apps/shopkeeper_app/ios/Runner/GoogleService-Info.plist`.

Repeat for each environment, swapping the file at build time (or maintain separate files named `GoogleService-Info-dev.plist` etc. and copy the right one before each build).

### Step 2 — Configure `GOOGLE_SIGN_IN_CLIENT_ID_REVERSED` per environment

`Info.plist` references `$(GOOGLE_SIGN_IN_CLIENT_ID_REVERSED)` for the Google Sign-In OAuth callback URL scheme. The value differs per Firebase environment because each environment has its own OAuth client.

The repo holds the wiring in three files (per the B5 cleanup):

| File | Purpose | Committed? |
|---|---|---|
| `apps/shopkeeper_app/ios/Flutter/Debug.xcconfig` | Includes `firebase/google_sign_in.dev.xcconfig` | yes |
| `apps/shopkeeper_app/ios/Flutter/Release.xcconfig` | Includes `firebase/google_sign_in.prod.xcconfig` | yes |
| `apps/shopkeeper_app/ios/firebase/google_sign_in.prod.xcconfig` | Real prod REVERSED_CLIENT_ID | yes (public OAuth ID) |
| `apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig.template` | Template for the dev variant | yes |
| `apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig` | Developer-local dev REVERSED_CLIENT_ID | **no — gitignored** |
| `apps/shopkeeper_app/ios/firebase/google_sign_in.staging.xcconfig` | Staging REVERSED_CLIENT_ID | yes (when populated — see below) |

**For a debug build against dev Firebase (your laptop):**

```bash
cd apps/shopkeeper_app/ios/firebase
cp google_sign_in.dev.xcconfig.template google_sign_in.dev.xcconfig
# Edit and set GOOGLE_SIGN_IN_CLIENT_ID_REVERSED to the dev project's
# REVERSED_CLIENT_ID from its GoogleService-Info.plist.
```

The local `.dev.xcconfig` is gitignored — your value never leaves your machine.

**For a release build against staging:**

1. Enable Google Sign-In for `yugma-dukaan-staging` in the Firebase Console (Authentication → Sign-in method → Google → Enable). This generates the staging OAuth client.
2. Download the updated `GoogleService-Info.plist` for the staging iOS app and place it at `apps/shopkeeper_app/ios/firebase/GoogleService-Info.staging.plist` (overwriting the existing one). The new plist will include `REVERSED_CLIENT_ID`.
3. Create `apps/shopkeeper_app/ios/firebase/google_sign_in.staging.xcconfig` with:
   ```
   GOOGLE_SIGN_IN_CLIENT_ID_REVERSED = com.googleusercontent.apps.939619699554-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
   ```
   Substitute the real REVERSED_CLIENT_ID from the staging plist. Commit this file — OAuth client IDs are public per Google's documentation.
4. Switch the `#include?` line in `Release.xcconfig` to `google_sign_in.staging.xcconfig` before archiving (or wait for Phase D "Release-staging" Xcode configuration).

**Why this matters:** without the right xcconfig include, iOS will not register the correct custom URL scheme for the OAuth callback. The sign-in flow will fail with an "OAuth scheme not registered" error on the first sign-in attempt — the intended failure mode (visible failure > silently bouncing through the prod OAuth client like the old hardcoded setup did).

### Step 3 — SHA registration for Android (keystore steps)

When you generate a release keystore, register its SHA-1 fingerprint with Firebase so Google Sign-In works on Android release builds:

1. Extract the SHA-1 from your keystore:
   ```bash
   keytool -list -v -keystore /path/to/release.keystore -alias YOUR_KEY_ALIAS
   ```
   Copy the `SHA1:` line from the output.

2. Go to **Firebase Console** → **Project Settings** → **Your apps** → select the Android app.
3. Scroll to **SHA certificate fingerprints** → **Add fingerprint**.
4. Paste the SHA-1 value and save.
5. Re-download `google-services.json` and commit the updated file to `apps/shopkeeper_app/android/app/google-services.json`.

Repeat for each environment (dev / staging / prod), using the corresponding keystore and Firebase project.

---

*Last updated: 2026-05-14 (Phase B prod-readiness — Android release signing + iOS permission strings + GoogleService-Info.plist setup).*
