OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e041e-93ac-78f2-bc54-b9bfe32db257
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 486ms:
 .github/workflows/deploy-production.yml            |  23 +
 .github/workflows/marketing-ci.yml                 |  17 +
 .github/workflows/seed-prod-catalog.yml            | 137 ++++++
 .gitignore                                         |  10 +
 .../lib/features/auth/consent_repo.dart            | 154 ++++++
 .../lib/features/auth/dpdp_consent_sheet.dart      | 237 ++++++++++
 .../lib/features/orders/invoice_fonts.dart         |  75 +++
 .../lib/features/orders/order_detail_screen.dart   |  26 +-
 .../lib/features/project/commit_controller.dart    |  22 +
 .../lib/features/project/commit_screen.dart        | 104 +++-
 apps/customer_app/pubspec.yaml                     |   7 +
 .../test/features/auth/dpdp_consent_test.dart      | 391 +++++++++++++++
 .../features/orders/invoice_template_test.dart     | 135 ++++++
 .../test/golden/typography_smoke_test.dart         | 106 +++++
 apps/marketing_site/package-lock.json              |   4 +-
 .../public/fonts/DMMono-Regular.woff2              | Bin 0 -> 5692 bytes
 .../public/fonts/EBGaramond-Regular.woff2          | Bin 0 -> 62940 bytes
 .../public/fonts/Fraunces-Medium.woff2             | Bin 0 -> 79228 bytes
 .../public/fonts/Fraunces-Regular.woff2            | Bin 0 -> 79120 bytes
 .../marketing_site/public/fonts/Mukta-Medium.woff2 | Bin 0 -> 74448 bytes
 .../public/fonts/Mukta-Regular.woff2               | Bin 0 -> 68396 bytes
 .../public/fonts/TiroDevanagariHindi-Regular.woff2 | Bin 0 -> 73076 bytes
 apps/marketing_site/src/layouts/BaseLayout.astro   | 101 +++-
 apps/marketing_site/src/pages/privacy.astro        | 290 ++++++++++++
 apps/marketing_site/src/pages/terms.astro          | 240 ++++++++++
 .../android/app/src/main/AndroidManifest.xml       |   2 +-
 .../lib/features/settings/settings_screen.dart     |  37 ++
 apps/shopkeeper_app/pubspec.yaml                   |   6 +
 assets/fonts/subset/DMMono-Regular.woff2           | Bin 4828 -> 5692 bytes
 assets/fonts/subset/EBGaramond-Regular.woff2       | Bin 0 -> 62940 bytes
 assets/fonts/subset/Fraunces-Medium.woff2          | Bin 0 -> 79228 bytes
 assets/fonts/subset/Fraunces-Regular.woff2         | Bin 0 -> 79120 bytes
 assets/fonts/subset/Mukta-Medium.woff2             | Bin 66144 -> 74448 bytes
 assets/fonts/subset/Mukta-Regular.woff2            | Bin 60548 -> 68396 bytes
 .../fonts/subset/TiroDevanagariHindi-Regular.woff2 | Bin 62220 -> 73076 bytes
 docs/architecture-source-of-truth.md               |   4 +-
 docs/legal/privacy-policy-v0.1.md                  |  21 +-
 docs/legal/shopkeeper-play-store-listing-v0.2.md   | 298 ++++++++++++
 docs/runbook/disaster_recovery.md                  | 236 +++++++++
 docs/runbook/multi_tenant_breach_response.md       |   7 +-
 docs/runbook/prod_catalog_seed.md                  | 153 ++++++
 docs/runbook/staging-setup.md                      |  89 ++++
 docs/threat-model.md                               | 328 +++++++++++++
 firestore.rules                                    |  57 +++
 functions/required_secrets.json                    |   7 +
 functions/src/firestore_backup.ts                  | 203 ++++++++
 functions/src/index.ts                             |   2 +
 functions/src/join_decision_circle.ts              |  66 ++-
 functions/src/lib/breach_notifier.ts               | 160 +++++++
 functions/src/multi_tenant_audit.ts                | 118 ++++-
 functions/test/breach_notifier.test.ts             | 256 ++++++++++
 functions/test/firestore_backup.test.ts            | 257 ++++++++++
 functions/test/join_decision_circle.test.ts        | 123 ++++-
 functions/test/multi_tenant_audit.test.ts          | 316 +++++++++++++
 .../lib_core/assets/fonts/full/DMMono-Regular.ttf  | Bin 0 -> 49744 bytes
 .../assets/fonts/full/EBGaramond-Regular.ttf       | Bin 0 -> 518872 bytes
 .../assets/fonts/full/Fraunces-Regular.ttf         | Bin 0 -> 195872 bytes
 .../lib_core/assets/fonts/full/Mukta-Regular.ttf   | Bin 0 -> 432248 bytes
 .../fonts/full/TiroDevanagariHindi-Regular.ttf     | Bin 0 -> 423224 bytes
 .../assets/fonts/subset/DMMono-Regular.ttf         | Bin 0 -> 11380 bytes
 .../assets/fonts/subset/EBGaramond-Regular.ttf     | Bin 0 -> 175116 bytes
 .../assets/fonts/subset/Fraunces-Medium.ttf        | Bin 0 -> 145796 bytes
 .../assets/fonts/subset/Fraunces-Regular.ttf       | Bin 0 -> 146068 bytes
 .../lib_core/assets/fonts/subset/Mukta-Medium.ttf  | Bin 0 -> 223112 bytes
 .../lib_core/assets/fonts/subset/Mukta-Regular.ttf | Bin 0 -> 227548 bytes
 .../fonts/subset/TiroDevanagariHindi-Regular.ttf   | Bin 0 -> 211492 bytes
 .../lib_core/lib/src/invoice/invoice_template.dart |  18 +-
 .../lib/src/theme/yugma_theme_extension.dart       |   7 +
 packages/lib_core/pubspec.yaml                     |  34 ++
 tools/download_full_fonts.sh                       | 103 ++++
 tools/generate_devanagari_subset.sh                |  86 +++-
 tools/generate_latin_subset.sh                     | 206 ++++++++
 tools/package.json                                 |   1 +
 tools/src/cross_tenant_integrity.test.ts           | 382 +++++++++++++++
 tools/src/seed_prod_catalog.ts                     | 525 +++++++++++++++++++++
 75 files changed, 6071 insertions(+), 116 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .github/workflows/deploy-production.yml .github/workflows/marketing-ci.yml .github/workflows/seed-prod-catalog.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
diff --git a/.github/workflows/deploy-production.yml b/.github/workflows/deploy-production.yml
index 2a50ed6..56cf39c 100644
--- a/.github/workflows/deploy-production.yml
+++ b/.github/workflows/deploy-production.yml
@@ -67,6 +67,29 @@ jobs:
         working-directory: functions
         run: npm run build
 
+      # ---------------------------------------------------------------------
+      # A12 gate — verify every secret declared in functions/required_secrets.json
+      # exists in Google Secret Manager for yugma-dukaan-prod BEFORE any deploy
+      # touches prod state. Fails the workflow loudly if a secret is missing,
+      # so we never end up with a Firestore rules deploy that lands ahead of a
+      # broken function deploy. To add a new required secret: append its name
+      # to functions/required_secrets.json and run
+      # `firebase functions:secrets:set <NAME> --project production` once.
+      # ---------------------------------------------------------------------
+      - name: Verify required Cloud Function secrets are set
+        if: ${{ hashFiles('functions/required_secrets.json') != '' }}
+        run: |
+          SECRETS=$(cat functions/required_secrets.json | node -e "const d=require('fs').readFileSync(0,'utf8'); JSON.parse(d).secrets.forEach(s=>process.stdout.write(s+'\n'))")
+          if [ -z "$SECRETS" ]; then
+            echo "No secrets declared in functions/required_secrets.json — skipping verification."
+            exit 0
+          fi
+          for SECRET in $SECRETS; do
+            echo "Checking $SECRET..."
+            firebase functions:secrets:access "$SECRET" --project production --json > /dev/null 2>&1 || { echo "FATAL: $SECRET is not set in yugma-dukaan-prod. Run: firebase functions:secrets:set $SECRET --project production"; exit 1; }
+          done
+          echo "All required secrets verified."
+
       - name: Deploy Firestore rules + indexes
         run: firebase deploy --only firestore:rules,firestore:indexes --project production
 
diff --git a/.github/workflows/marketing-ci.yml b/.github/workflows/marketing-ci.yml
index 042ff63..cfa63f0 100644
--- a/.github/workflows/marketing-ci.yml
+++ b/.github/workflows/marketing-ci.yml
@@ -86,6 +86,23 @@ jobs:
             fi
           fi
 
+      # A4: DPDP §6 + Brief Constraint 4 — the live marketing site MUST NOT
+      # fetch fonts from third-party CDNs (leaks visitor IP to Google). Fail
+      # the build if any rendered HTML or CSS references the Google Fonts
+      # hosts. Self-hosted woff2 files live under public/fonts/.
+      - name: Verify no third-party font CDN
+        working-directory: apps/marketing_site
+        run: |
+          if [ ! -d dist ]; then
+            echo "::error::dist/ missing — astro build must run first"
+            exit 1
+          fi
+          if grep -rn -E 'fonts\.googleapis\.com|fonts\.gstatic\.com' dist/; then
+            echo "::error::Google Fonts CDN reference found in dist/ — self-host all Constraint 4 fonts via public/fonts/."
+            exit 1
+          fi
+          echo "OK: no third-party font CDN references in dist/"
+
       - name: Upload dist artifact
         uses: actions/upload-artifact@v4
         with:
diff --git a/.github/workflows/seed-prod-catalog.yml b/.github/workflows/seed-prod-catalog.yml
new file mode 100644
index 0000000..fc4d77c
--- /dev/null
+++ b/.github/workflows/seed-prod-catalog.yml
@@ -0,0 +1,137 @@
+# =============================================================================
+# seed-prod-catalog.yml — A6 prod catalog seed (workflow_dispatch only).
+#
+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
+# metadata, golden_hour_photos metadata) from a source env (dev|staging) to
+# yugma-dukaan-prod for a specific shopId.
+#
+# Triggered manually with two confirmation gates:
+#   1. `confirm` input must be the literal string `SEED-PROD`.
+#   2. `--commit` is set inside this workflow only — the script defaults to
+#      dry-run when run anywhere else.
+#
+# Auth: two service-account keys are required because each Firebase project
+# scopes IAM independently (Truth #1, SAD §1):
+#   - FIREBASE_DEV_SA_KEY     : reader on yugma-dukaan-dev
+#   - FIREBASE_STAGING_SA_KEY : reader on yugma-dukaan-staging
+#   - FIREBASE_PRODUCTION_SA_KEY : writer on yugma-dukaan-prod (mirror of
+#                                  deploy-production.yml)
+#
+# Pre-flight runbook: docs/runbook/prod_catalog_seed.md
+# =============================================================================
+
+name: Seed — production catalog
+
+on:
+  workflow_dispatch:
+    inputs:
+      confirm:
+        description: 'Type SEED-PROD to confirm production catalog seed'
+        required: true
+        type: string
+      shop_id:
+        description: 'Tenant shopId (e.g. sunil-trading-company)'
+        required: true
+        type: string
+      src_env:
+        description: 'Source env to read catalog from'
+        required: true
+        type: choice
+        options:
+          - dev
+          - staging
+        default: dev
+
+concurrency:
+  group: production-seed-${{ github.event.inputs.shop_id }}
+  cancel-in-progress: false
+
+jobs:
+  seed:
+    name: Seed catalog into yugma-dukaan production
+    runs-on: ubuntu-latest
+    timeout-minutes: 15
+    environment: production
+
+    steps:
+      - name: Validate confirmation
+        if: ${{ github.event.inputs.confirm != 'SEED-PROD' }}
+        run: |
+          echo "::error::Confirmation input must be 'SEED-PROD' to proceed"
+          exit 1
+
+      - name: Checkout
+        uses: actions/checkout@v4
+
+      - name: Setup Node 22 LTS
+        uses: actions/setup-node@v4
+        with:
+          node-version: '22'
+
+      - name: Install tools deps
+        working-directory: tools
+        run: npm ci
+
+      - name: Setup source SA (dev)
+        if: ${{ github.event.inputs.src_env == 'dev' }}
+        env:
+          SRC_SA_JSON: ${{ secrets.FIREBASE_DEV_SA_KEY }}
+        run: |
+          if [ -z "$SRC_SA_JSON" ]; then
+            echo "::error::FIREBASE_DEV_SA_KEY secret is not set"
+            exit 1
+          fi
+          echo "$SRC_SA_JSON" > /tmp/sa-src.json
+          echo "GOOGLE_APPLICATION_CREDENTIALS_SRC=/tmp/sa-src.json" >> $GITHUB_ENV
+
+      - name: Setup source SA (staging)
+        if: ${{ github.event.inputs.src_env == 'staging' }}
+        env:
+          SRC_SA_JSON: ${{ secrets.FIREBASE_STAGING_SA_KEY }}
+        run: |
+          if [ -z "$SRC_SA_JSON" ]; then
+            echo "::error::FIREBASE_STAGING_SA_KEY secret is not set"
+            exit 1
+          fi
+          echo "$SRC_SA_JSON" > /tmp/sa-src.json
+          echo "GOOGLE_APPLICATION_CREDENTIALS_SRC=/tmp/sa-src.json" >> $GITHUB_ENV
+
+      - name: Setup destination SA (production)
+        env:
+          DEST_SA_JSON: ${{ secrets.FIREBASE_PRODUCTION_SA_KEY }}
+        run: |
+          if [ -z "$DEST_SA_JSON" ]; then
+            echo "::error::FIREBASE_PRODUCTION_SA_KEY secret is not set"
+            exit 1
+          fi
+          echo "$DEST_SA_JSON" > /tmp/sa-dest.json
+          echo "GOOGLE_APPLICATION_CREDENTIALS_DEST=/tmp/sa-dest.json" >> $GITHUB_ENV
+
+      - name: Validate shop_id (slug-only — prevent shell injection)
+        env:
+          SHOP_ID: ${{ github.event.inputs.shop_id }}
+        run: |
+          if ! echo "$SHOP_ID" | grep -qE '^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$'; then
+            echo "::error::shop_id '$SHOP_ID' is not a valid slug (lowercase alphanumeric + hyphens, 2-64 chars)"
+            exit 1
+          fi
+
+      - name: Run seed (commit mode)
+        working-directory: tools
+        env:
+          YUGMA_ALLOW_PROD_COMMIT: '1'
+          # Pass inputs through env vars — never interpolate untrusted strings
+          # directly into shell scripts (shell injection risk).
+          SEED_SHOP_ID: ${{ github.event.inputs.shop_id }}
+          SEED_SRC_ENV: ${{ github.event.inputs.src_env }}
+        run: |
+          npm run seed-prod-catalog -- \
+            --shop-id "$SEED_SHOP_ID" \
+            --src-env "$SEED_SRC_ENV" \
+            --dest-env prod \
+            --commit
+
+      - name: Cleanup credentials
+        if: always()
+        run: |
+          rm -f /tmp/sa-src.json /tmp/sa-dest.json
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path .firebaserc -ErrorAction SilentlyContinue; Get-Content -Path firebase.json -ErrorAction SilentlyContinue' in C:\Alok\Business Projects\Almira-Project
 succeeded in 386ms:
{
  "projects": {
    "default": "yugma-dukaan-dev",
    "dev": "yugma-dukaan-dev",
    "staging": "yugma-dukaan-staging",
    "prod": "yugma-dukaan-prod",
    "production": "yugma-dukaan-prod"
  },
  "targets": {
    "yugma-dukaan-dev": {
      "hosting": {
        "marketing-sunil-trading-company": [
          "yugma-dukaan-dev"
        ]
      }
    },
    "yugma-dukaan-staging": {
      "hosting": {
        "marketing-sunil-trading-company": [
          "yugma-dukaan-staging"
        ]
      }
    },
    "yugma-dukaan-prod": {
      "hosting": {
        "marketing-sunil-trading-company": [
          "yugma-dukaan-prod"
        ]
      }
    }
  },
  "etags": {}
}
{
  "firestore": {
    "rules": "firestore.rules",
    "indexes": "firestore.indexes.json"
  },
  "storage": {
    "rules": "storage.rules"
  },
  "functions": [
    {
      "source": "functions",
      "codebase": "default",
      "runtime": "nodejs22",
      "ignore": [
        "node_modules",
        ".git",
        "firebase-debug.log",
        "firebase-debug.*.log",
        "*.local"
      ],
      "predeploy": [
        "npm --prefix \"$RESOURCE_DIR\" run lint",
        "npm --prefix \"$RESOURCE_DIR\" run build"
      ]
    }
  ],
  "hosting": [
    {
      "target": "marketing-sunil-trading-company",
      "public": "apps/marketing_site/dist",
      "ignore": [
        "firebase.json",
        "**/.*",
        "**/node_modules/**"
      ],
      "headers": [
        {
          "source": "**/*.@(woff2|woff)",
          "headers": [
            {
              "key": "Cache-Control",
              "value": "public,max-age=31536000,immutable"
            }
          ]
        },
        {
          "source": "**/*.@(jpg|jpeg|png|gif|webp|avif|svg)",
          "headers": [
            {
              "key": "Cache-Control",
              "value": "public,max-age=2592000"
            }
          ]
        }
      ]
    }
  ],
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "functions": {
      "port": 5001
    },
    "storage": {
      "port": 9199
    },
    "hosting": {
      "port": 5000
    },
    "ui": {
      "enabled": true,
      "port": 4000
    },
    "singleProjectMode": true
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/customer_app/lib/features/project/commit_controller.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 394ms:
diff --git a/apps/customer_app/lib/features/auth/consent_repo.dart b/apps/customer_app/lib/features/auth/consent_repo.dart
new file mode 100644
index 0000000..787079b
--- /dev/null
+++ b/apps/customer_app/lib/features/auth/consent_repo.dart
@@ -0,0 +1,154 @@
+// =============================================================================
+// ConsentRepo — DPDP §6 consent persistence (Phase A5).
+//
+// Writes evidence-of-consent to /shops/{shopId}/customers/{uid}/consentLog/{ts}
+// per docs/legal/dpdp-consent-notice-v0.1.md implementation spec lines 63-74.
+//
+// Design notes (validated with Codex on 2026-05-06):
+//   - One-shot Firestore read at the commit moment only (~1 read per session,
+//     0 during browse). Stays inside the customer ≤30-read budget.
+//   - Fail-closed on read errors: hasConsented returns false so the gate
+//     re-shows the sheet rather than silently approving without evidence.
+//   - Uses the lib_core repository convention: ctor takes
+//     (FirebaseFirestore, ShopIdProvider) — see CustomerRepo for the pattern.
+//   - The /customers/{uid} parent doc may not exist yet at first-time consent
+//     (PhoneUpgradeCoordinator creates it AFTER OTP). Sub-collection writes
+//     succeed without the parent existing; rules at /consentLog/{ts} are
+//     evaluated by path, not by parent presence. We additionally write a
+//     minimal merge on the parent doc to make operator reads of the customer
+//     surface usable without waiting for OTP. Identity fields only — the
+//     customer-update rule's strict hasOnly allowlist is satisfied because
+//     identical-value writes diff to an empty key set.
+// =============================================================================
+
+import 'dart:convert';
+
+import 'package:cloud_firestore/cloud_firestore.dart';
+import 'package:crypto/crypto.dart';
+import 'package:flutter/foundation.dart';
+import 'package:flutter_riverpod/flutter_riverpod.dart';
+import 'package:lib_core/lib_core.dart';
+
+import 'dpdp_consent_sheet.dart' show kDpdpConsentNoticeVersion;
+
+/// DPDP §6 consent persistence — reads and writes the per-customer
+/// consentLog sub-collection. See file header for the surrounding
+/// architecture and Codex-validated design notes.
+class ConsentRepo {
+  /// Construct a consent repo against the given Firestore instance and
+  /// scoped to the active shop tenant.
+  ConsentRepo({
+    required FirebaseFirestore firestore,
+    required ShopIdProvider shopIdProvider,
+  })  : _firestore = firestore,
+        _shopIdProvider = shopIdProvider;
+
+  final FirebaseFirestore _firestore;
+  final ShopIdProvider _shopIdProvider;
+
+  CollectionReference<Map<String, dynamic>> _consentLogCollection(String uid) =>
+      _firestore
+          .collection('shops')
+          .doc(_shopIdProvider.shopId)
+          .collection('customers')
+          .doc(uid)
+          .collection('consentLog');
+
+  DocumentReference<Map<String, dynamic>> _customerDoc(String uid) => _firestore
+      .collection('shops')
+      .doc(_shopIdProvider.shopId)
+      .collection('customers')
+      .doc(uid);
+
+  /// Whether the customer has previously recorded consent for the CURRENT
+  /// notice version. Reads at most one matching document.
+  ///
+  /// Filtering by version ensures a notice bump re-prompts the user, which is
+  /// required for DPDP §6 re-consent on material notice changes.
+  ///
+  /// Returns false on read error (fail-closed — DPDP requires evidence
+  /// before personal-data collection; absent evidence, re-show the sheet).
+  Future<bool> hasConsented(String shopId, String uid) async {
+    try {
+      // No orderBy — only checking existence. A where+limit(1) query needs no
+      // composite index; adding orderBy would require one that doesn't exist yet.
+      final snap = await _consentLogCollection(uid)
+          .where('version', isEqualTo: kDpdpConsentNoticeVersion)
+          .limit(1)
+          .get();
+      return snap.docs.isNotEmpty;
+    } on FirebaseException catch (e) {
+      debugPrint('[ConsentRepo] hasConsented read failed (fail-closed): $e');
+      return false;
+    }
+  }
+
+  /// Record a fresh consent grant. Successive grants append new dated rows
+  /// (every consent moment is preserved per DPDP §6(2) evidence requirement).
+  ///
+  /// Writes both the parent /customers/{uid} doc (set+merge with identity
+  /// fields only) and the /consentLog/{auto-id} sub-doc. Identity-only merge
+  /// produces an empty diff against existing customer docs, so the customer-
+  /// update rule's hasOnly([displayName, updatedAt]) check still passes.
+  Future<void> recordConsent({
+    required String shopId,
+    required String uid,
+    required String version,
+    required String noticeText,
+  }) async {
+    // Best-effort parent-doc seed using set+merge. Matches the shape that
+    // CustomerRepo.createAnonymous() produces so that Customer.fromJson()
+    // never throws on a consent-created record. Identical-value merges diff
+    // to an empty keyset so the customer-update rule's hasOnly allowlist still
+    // passes for existing docs.
+    try {
+      await _customerDoc(uid).set(
+        <String, Object?>{
+          'customerId': uid,
+          'shopId': shopId,
+          'isPhoneVerified': false,
+          'previousProjectIds': <String>[],
+          // SetOptions(merge: true) preserves an existing createdAt server
+          // timestamp — identical-value merge means this field is a no-op on
+          // docs that already have it.
+          'createdAt': FieldValue.serverTimestamp(),
+        },
+        SetOptions(merge: true),
+      );
+    } on FirebaseException catch (e) {
+      // Non-fatal — the consent sub-doc write below is what DPDP cares about.
+      debugPrint('[ConsentRepo] parent customer-doc seed skipped: $e');
+    }
+
+    // Hash the trimmed/normalized text — identical to what the consent sheet
+    // displays via kDpdpConsentNoticeText.trim(). Raw triple-quoted strings
+    // can carry leading/trailing newlines not visible to the user; hashing
+    // the raw value would fail audit cross-verification against the display copy.
+    final hash = sha256.convert(utf8.encode(noticeText.trim())).toString();
+    await _consentLogCollection(uid).add(<String, Object?>{
+      'version': version,
+      'noticeHash': hash,
+      'locale': 'hi',
+      'consentedAt': FieldValue.serverTimestamp(),
+    });
+  }
+}
+
+/// Riverpod provider for the consent repo. Override in tests with a
+/// FakeFirebaseFirestore-backed instance.
+final consentRepoProvider = Provider<ConsentRepo>((ref) {
+  return ConsentRepo(
+    firestore: FirebaseFirestore.instance,
+    shopIdProvider: ref.read(shopIdProviderProvider),
+  );
+});
+
+/// Per-ProviderScope memo of `'$shopId|$uid'` strings that have already
+/// been verified-or-recorded as consented during this app session. Lives
+/// alongside the root ProviderScope (i.e., for the lifetime of the app),
+/// and is automatically reset between test ProviderScopes.
+///
+/// This is the in-memory cache that satisfies Codex's per-session
+/// memoization recommendation without polluting the global static state
+/// (which would otherwise leak between widget tests).
+final consentSessionMemoProvider = Provider<Set<String>>((ref) => <String>{});
diff --git a/apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart b/apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart
new file mode 100644
index 0000000..3c7482d
--- /dev/null
+++ b/apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart
@@ -0,0 +1,237 @@
+// =============================================================================
+// DPDP consent bottom sheet (Phase A5).
+//
+// Hindi consent copy mirrors docs/legal/dpdp-consent-notice-v0.1.md lines
+// 38-59 verbatim. Implementation follows the spec at lines 63-74:
+//   - Bottom sheet (NOT full-screen modal)
+//   - Mukta 13sp body, color #666666
+//   - Max 60% of screen height (scrollable)
+//   - Primary CTA "OTP Confirm करें" → returns true (consent granted)
+//   - Secondary CTA "सिर्फ़ देखें" → returns false (browse-only)
+//
+// Override of spec line 71 ("tap outside = NOT consenting"): the A5 brief
+// requires isDismissible: false so users must make an explicit choice
+// (DPDP §6 evidentiary integrity — "withdrawal of consent" must be a
+// deliberate act, not an accidental dismiss).
+//
+// The notice text is exported as `kDpdpConsentNoticeText` so ConsentRepo
+// can hash it (sha256) into noticeHash for the persisted record.
+// =============================================================================
+
+import 'package:flutter/material.dart';
+import 'package:flutter_riverpod/flutter_riverpod.dart';
+import 'package:lib_core/lib_core.dart';
+import 'package:url_launcher/url_launcher.dart';
+
+/// Current notice version. Bump alongside any change to the visible text;
+/// the version is stored in the consent record so we can re-prompt users
+/// when the notice materially changes.
+const String kDpdpConsentNoticeVersion = 'v0.1';
+
+/// Privacy policy URL displayed in the sheet footer. Hosted on the
+/// marketing site (Part B of the A5 plan creates the page).
+const String kPrivacyPolicyUrl =
+    'https://sunil-trading-company.yugmalabs.ai/privacy';
+
+/// Hindi consent notice — matches docs/legal/dpdp-consent-notice-v0.1.md
+/// lines 40-56 verbatim. Hashed into the consent record so a future audit
+/// can prove which version of the notice the user actually saw.
+const String kDpdpConsentNoticeText = '''
+आगे बढ़ने से पहले, यह जानना ज़रूरी है:
+
+जब आप कोई सामान ख़रीदने का फ़ैसला करते हैं, तो Yugma Dukaan आपका फ़ोन नंबर इसलिए माँगता है:
+1. आपकी पहचान verify करने के लिए — एक SMS OTP भेजकर। यह सिर्फ़ यह पक्का करने के लिए है कि आप एक असली इंसान हैं।
+2. दुकानदार से संपर्क के लिए — ताकि वो आपसे delivery की बात कर सकें।
+
+हम क्या नहीं करते:
+- आपका नंबर किसी विज्ञापन या marketing के लिए इस्तेमाल नहीं होता।
+- आपका नंबर किसी और कंपनी को नहीं दिया जाता — सिर्फ़ आपके दुकानदार को।
+- आपकी UPI/payment जानकारी हम store नहीं करते।
+
+आपके अधिकार:
+- आप कभी भी अपना data delete करवा सकते हैं — data-privacy@yugmalabs.ai पर email करें।
+- आप कभी भी app छोड़कर consent वापस ले सकते हैं।
+- आप पूछ सकते हैं कि हमारे पास आपका कौन सा data है।
+
+"OTP Confirm करें" दबाने से आप ऊपर लिखी बातों से सहमत होते हैं।
+''';
+
+/// Show the DPDP consent bottom sheet and await the user's choice.
+///
+/// Returns:
+///   - `true` if the user tapped the primary CTA (consent granted)
+///   - `false` if the user tapped the secondary CTA (browse-only)
+///
+/// The sheet is non-dismissible — the future does not resolve until the
+/// user picks one of the two CTAs.
+Future<bool> showDpdpConsentSheet(
+  BuildContext context,
+  WidgetRef ref,
+) async {
+  final result = await showModalBottomSheet<bool>(
+    context: context,
+    isDismissible: false,
+    enableDrag: false,
+    isScrollControlled: true,
+    useSafeArea: true,
+    backgroundColor: Theme.of(context).colorScheme.surface,
+    shape: const RoundedRectangleBorder(
+      borderRadius: BorderRadius.vertical(top: Radius.circular(YugmaRadius.lg)),
+    ),
+    builder: (sheetContext) => const _DpdpConsentSheet(),
+  );
+  return result ?? false;
+}
+
+class _DpdpConsentSheet extends StatelessWidget {
+  const _DpdpConsentSheet();
+
+  @override
+  Widget build(BuildContext context) {
+    final theme = context.yugmaTheme;
+    final mediaHeight = MediaQuery.of(context).size.height;
+    final maxHeight = mediaHeight * 0.6;
+
+    // Spec lines 67-70: Mukta 13sp, color #666666.
+    const bodyTextStyle = TextStyle(
+      fontFamily: YugmaFonts.devaBody,
+      package: 'lib_core',
+      fontSize: 13.0,
+      color: Color(0xFF666666),
+      height: 1.55,
+    );
+
+    return PopScope(
+      // Block Android system back-button dismissal — the user must explicitly
+      // pick a CTA so we have evidentiary integrity on the consent record.
+      canPop: false,
+      child: ConstrainedBox(
+        constraints: BoxConstraints(maxHeight: maxHeight),
+        child: Column(
+          mainAxisSize: MainAxisSize.min,
+          children: [
+            // Drag handle (visual cue only — drag is disabled by enableDrag: false).
+            Padding(
+              padding: const EdgeInsets.only(top: YugmaSpacing.s2),
+              child: Container(
+                width: 36,
+                height: 4,
+                decoration: BoxDecoration(
+                  color: theme.shopDivider,
+                  borderRadius: BorderRadius.circular(2),
+                ),
+              ),
+            ),
+            // Scrollable body.
+            Flexible(
+              child: SingleChildScrollView(
+                padding: const EdgeInsets.fromLTRB(
+                  YugmaSpacing.s5,
+                  YugmaSpacing.s4,
+                  YugmaSpacing.s5,
+                  YugmaSpacing.s3,
+                ),
+                child: Column(
+                  crossAxisAlignment: CrossAxisAlignment.start,
+                  children: [
+                    Text(
+                      kDpdpConsentNoticeText.trim(),
+                      style: bodyTextStyle,
+                    ),
+                    const SizedBox(height: YugmaSpacing.s3),
+                    // Privacy policy footer link.
+                    InkWell(
+                      onTap: () async {
+                        final uri = Uri.parse(kPrivacyPolicyUrl);
+                        // Use launchUrl directly — canLaunchUrl returns false
+                        // for HTTPS on Android 11+ without an ACTION_VIEW query.
+                        await launchUrl(
+                          uri,
+                          mode: LaunchMode.externalApplication,
+                        );
+                      },
+                      child: Padding(
+                        padding: const EdgeInsets.symmetric(
+                          vertical: YugmaSpacing.s2,
+                        ),
+                        child: Text(
+                          'Privacy Policy (पूरी)',
+                          style: bodyTextStyle.copyWith(
+                            color: theme.shopPrimary,
+                            decoration: TextDecoration.underline,
+                          ),
+                        ),
+                      ),
+                    ),
+                  ],
+                ),
+              ),
+            ),
+            // CTA bar — pinned to the bottom so it never scrolls off.
+            Container(
+              decoration: BoxDecoration(
+                color: theme.shopSurface,
+                border: Border(
+                  top: BorderSide(color: theme.shopDivider, width: 1),
+                ),
+              ),
+              padding: const EdgeInsets.fromLTRB(
+                YugmaSpacing.s4,
+                YugmaSpacing.s3,
+                YugmaSpacing.s4,
+                YugmaSpacing.s4,
+              ),
+              child: SafeArea(
+                top: false,
+                child: Column(
+                  mainAxisSize: MainAxisSize.min,
+                  crossAxisAlignment: CrossAxisAlignment.stretch,
+                  children: [
+                    SizedBox(
+                      height: theme.tapTargetMin,
+                      child: ElevatedButton(
+                        onPressed: () => Navigator.of(context).pop(true),
+                        style: ElevatedButton.styleFrom(
+                          backgroundColor: theme.shopPrimary,
+                          foregroundColor: theme.shopTextOnPrimary,
+                          shape: RoundedRectangleBorder(
+                            borderRadius:
+                                BorderRadius.circular(YugmaRadius.md),
+                          ),
+                          textStyle: TextStyle(
+                            fontFamily: theme.fontFamilyDevanagariBody,
+                            package: 'lib_core',
+                            fontSize: theme.isElderTier ? 18.0 : 15.0,
+                            fontWeight: FontWeight.w700,
+                          ),
+                        ),
+                        child: const Text('OTP Confirm करें'),
+                      ),
+                    ),
+                    const SizedBox(height: YugmaSpacing.s2),
+                    SizedBox(
+                      height: theme.tapTargetMin,
+                      child: TextButton(
+                        onPressed: () => Navigator.of(context).pop(false),
+                        style: TextButton.styleFrom(
+                          foregroundColor: theme.shopTextSecondary,
+                          textStyle: TextStyle(
+                            fontFamily: theme.fontFamilyDevanagariBody,
+                            package: 'lib_core',
+                            fontSize: theme.isElderTier ? 16.0 : 14.0,
+                            fontWeight: FontWeight.w600,
+                          ),
+                        ),
+                        child: const Text('सिर्फ़ देखें'),
+                      ),
+                    ),
+                  ],
+                ),
+              ),
+            ),
+          ],
+        ),
+      ),
+    );
+  }
+}
diff --git a/apps/customer_app/lib/features/orders/invoice_fonts.dart b/apps/customer_app/lib/features/orders/invoice_fonts.dart
new file mode 100644
index 0000000..94a6dff
--- /dev/null
+++ b/apps/customer_app/lib/features/orders/invoice_fonts.dart
@@ -0,0 +1,75 @@
+// =============================================================================
+// invoice_fonts.dart
+// -----------------------------------------------------------------------------
+// Loads the bundled full-glyph TTFs at assets/fonts/full/ for use by the
+// `pdf` package during invoice generation (B1.13 / A2). Replaces the
+// pre-A2 pw.Font.helvetica() fallback that produced empty boxes for every
+// Hindi string in shared invoice PDFs (TODO F021).
+//
+// Per Codex consultation 2026-05-06: invoice PDFs ship with FULL glyph
+// coverage because customer names are arbitrary user input and a missed
+// glyph is a correctness bug, not a styling issue. The Flutter UI uses
+// the narrow subset TTFs at assets/fonts/subset/; PDFs use the full
+// TTFs loaded here.
+// =============================================================================
+
+import 'package:flutter/services.dart' show rootBundle;
+import 'package:pdf/widgets.dart' as pw;
+
+/// Bundle of `pw.Font` instances ready to hand to `InvoiceTemplate`.
+///
+/// Constraint 4 mapping:
+///   * [devaDisplay] ← Tiro Devanagari Hindi (header)
+///   * [devaBody] ← Mukta Regular (line items, body)
+///   * [devaBodyItalic] ← Mukta Regular (signature; italic synthesized
+///     by `pw.TextStyle.fontStyle = pw.FontStyle.italic` because Mukta
+///     does not ship a true italic — synthetic slant is acceptable for
+///     the single signature line)
+///   * [mono] ← DM Mono (prices, project IDs, GST)
+class InvoiceFonts {
+  const InvoiceFonts({
+    required this.devaDisplay,
+    required this.devaBody,
+    required this.devaBodyItalic,
+    required this.mono,
+  });
+
+  final pw.Font devaDisplay;
+  final pw.Font devaBody;
+  final pw.Font devaBodyItalic;
+  final pw.Font mono;
+
+  /// Asset paths for the full-glyph TTFs. The TTFs ship with the lib_core
+  /// package; rootBundle resolves `packages/<name>/...` to the bundled
+  /// asset in the consuming app.
+  static const _tiroPath =
+      'packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf';
+  static const _muktaPath =
+      'packages/lib_core/assets/fonts/full/Mukta-Regular.ttf';
+  static const _dmMonoPath =
+      'packages/lib_core/assets/fonts/full/DMMono-Regular.ttf';
+
+  /// Load the four `pw.Font` instances from the app bundle. Throws if any
+  /// asset is missing — callers should let this propagate so the UI can
+  /// surface a clear error rather than silently fall back to Helvetica.
+  static Future<InvoiceFonts> loadFromBundle() async {
+    final tiroBytes = await rootBundle.load(_tiroPath);
+    final muktaBytes = await rootBundle.load(_muktaPath);
+    final dmMonoBytes = await rootBundle.load(_dmMonoPath);
+
+    final tiro = pw.Font.ttf(tiroBytes);
+    final mukta = pw.Font.ttf(muktaBytes);
+    final dmMono = pw.Font.ttf(dmMonoBytes);
+
+    return InvoiceFonts(
+      devaDisplay: tiro,
+      devaBody: mukta,
+      // Mukta is reused for the italic role — the `pdf` package supports
+      // synthetic italic via TextStyle.fontStyle, and Mukta has no true
+      // italic variant on Google Fonts. The signature is the only italic
+      // surface in the receipt template.
+      devaBodyItalic: mukta,
+      mono: dmMono,
+    );
+  }
+}
diff --git a/apps/customer_app/lib/features/orders/order_detail_screen.dart b/apps/customer_app/lib/features/orders/order_detail_screen.dart
index 933620d..d9b2cbe 100644
--- a/apps/customer_app/lib/features/orders/order_detail_screen.dart
+++ b/apps/customer_app/lib/features/orders/order_detail_screen.dart
@@ -13,11 +13,11 @@ import 'package:flutter/material.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:lib_core/lib_core.dart';
 import 'package:path_provider/path_provider.dart';
-import 'package:pdf/widgets.dart' as pw;
 import 'package:share_plus/share_plus.dart';
 
 import '../../main.dart' show authProviderInstanceProvider;
 import '../onboarding/onboarding_controller.dart';
+import 'invoice_fonts.dart';
 
 /// Normalize Firestore Timestamp → ISO8601 for Freezed JSON parsing.
 Object? _normalizeTimestamp(Object? value) {
@@ -420,22 +420,18 @@ class OrderDetailScreen extends ConsumerWidget {
         );
       }
 
-      // Load fonts for the PDF.
-      // TODO(F021): Bundle a Devanagari TTF (e.g. NotoSansDevanagari) in
-      // assets/fonts/ and load via rootBundle.load() so Hindi text renders
-      // correctly in the invoice PDF. Helvetica cannot render Devanagari
-      // glyphs — customers will see empty boxes for Hindi strings until
-      // this is resolved. Tracking: F021 in gap register.
-      final devaDisplay = pw.Font.helvetica();
-      final devaBody = pw.Font.helvetica();
-      final devaBodyItalic = pw.Font.helveticaOblique();
-      final mono = pw.Font.courier();
+      // A2: Load full-glyph Devanagari TTFs from the app bundle so Hindi
+      // strings render correctly in the shared PDF. Pre-A2 this fell back
+      // to pw.Font.helvetica() which has zero Devanagari coverage —
+      // customers received empty boxes for every Hindi string (F021).
+      final fonts = await InvoiceFonts.loadFromBundle();
+      if (!context.mounted) return;
 
       final template = InvoiceTemplate(
-        devaDisplayFont: devaDisplay,
-        devaBodyFont: devaBody,
-        devaBodyFontItalic: devaBodyItalic,
-        monoFont: mono,
+        devaDisplayFont: fonts.devaDisplay,
+        devaBodyFont: fonts.devaBody,
+        devaBodyFontItalic: fonts.devaBodyItalic,
+        monoFont: fonts.mono,
       );
 
       // Assemble the payload. Read shop tokens from onboarding state.
diff --git a/apps/customer_app/lib/features/project/commit_controller.dart b/apps/customer_app/lib/features/project/commit_controller.dart
index 8a76af1..2529e60 100644
--- a/apps/customer_app/lib/features/project/commit_controller.dart
+++ b/apps/customer_app/lib/features/project/commit_controller.dart
@@ -21,6 +21,9 @@ import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:lib_core/lib_core.dart';
 import 'package:logging/logging.dart';
 
+import 'package:customer_app/features/auth/consent_repo.dart';
+import 'package:customer_app/features/auth/dpdp_consent_sheet.dart'
+    show kDpdpConsentNoticeText, kDpdpConsentNoticeVersion;
 import 'package:customer_app/main.dart';
 
 /// Stages of the commit flow.
@@ -204,6 +207,25 @@ class CommitController extends FamilyAsyncNotifier<CommitFlowState, String> {
         parameters: PhoneUpgradeAnalyticsParams.forResult(result),
       );
 
+      // Consent migration on credential-already-in-use collision:
+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
+      // meaning the UID changed. The primary consent row was written under
+      // the anon UID before OTP; write a second row under the resolved phone
+      // UID so the final account carries its own DPDP evidence.
+      if (result.orphanedAnonymousUid != null) {
+        try {
+          final consentRepo = ref.read(consentRepoProvider);
+          await consentRepo.recordConsent(
+            shopId: shopId,
+            uid: result.user.uid,
+            version: kDpdpConsentNoticeVersion,
+            noticeText: kDpdpConsentNoticeText,
+          );
+        } catch (_) {
+          // Best-effort — primary row under anon UID is still valid DPDP evidence.
+        }
+      }
+
       // Now execute the commit transaction.
       await _executeCommit(
         customerPhone: current.phoneE164,
diff --git a/apps/customer_app/lib/features/project/commit_screen.dart b/apps/customer_app/lib/features/project/commit_screen.dart
index 102b0ee..da07a37 100644
--- a/apps/customer_app/lib/features/project/commit_screen.dart
+++ b/apps/customer_app/lib/features/project/commit_screen.dart
@@ -11,14 +11,19 @@
 // commit button + payment success per handoff §4).
 // =============================================================================
 
+import 'dart:async';
+
 import 'package:flutter/material.dart';
 import 'package:flutter/services.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:lib_core/lib_core.dart';
 
+import 'package:customer_app/features/auth/consent_repo.dart';
+import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
 import 'package:customer_app/features/project/commit_controller.dart';
 import 'package:customer_app/features/project/draft_controller.dart';
+import 'package:customer_app/main.dart';
 
 /// The commit flow screen.
 ///
@@ -43,6 +48,13 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
   final _phoneFormKey = GlobalKey<FormState>();
   final _otpFormKey = GlobalKey<FormState>();
 
+  // A5 DPDP consent gate guards (per Codex 2026-05-06 review):
+  //   _isCommitting blocks double-tap during the async consent check.
+  //   The per-(shopId,uid) in-memory memo lives in consentSessionMemoProvider
+  //   so a user who consents, backs out, and re-enters the commit flow does
+  //   not trigger another Firestore read in the same app launch.
+  bool _isCommitting = false;
+
   @override
   void dispose() {
     _phoneController.dispose();
@@ -50,6 +62,91 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
     super.dispose();
   }
 
+  /// A5 commit-button entry: gates the existing flow on DPDP consent.
+  /// Captured uid + shopId at the start so a mid-flow auth change cannot
+  /// cause us to record consent against the wrong identity.
+  Future<void> _handleCommitTap() async {
+    if (_isCommitting) return;
+    _isCommitting = true;
+
+    try {
+      unawaited(HapticFeedback.heavyImpact());
+
+      final authProvider = ref.read(authProviderInstanceProvider);
+      final user = authProvider.currentUser;
+      if (user == null) {
+        // No signed-in user — let the controller surface its own error.
+        await ref
+            .read(commitControllerProvider(widget.projectId).notifier)
+            .startCommit();
+        return;
+      }
+      final uid = user.uid;
+      final shopId = ref.read(shopIdProviderProvider).shopId;
+      final memoKey = '$shopId|$uid';
+      final memo = ref.read(consentSessionMemoProvider);
+
+      if (!memo.contains(memoKey)) {
+        final repo = ref.read(consentRepoProvider);
+        final already = await repo.hasConsented(shopId, uid);
+        if (!mounted) return;
+
+        if (!already) {
+          final accepted = await showDpdpConsentSheet(context, ref);
+          if (!mounted) return;
+
+          if (!accepted) {
+            ScaffoldMessenger.of(context).showSnackBar(
+              const SnackBar(
+                content: Text('OTP ज़रूरी है ख़रीदारी के लिए'),
+                duration: Duration(seconds: 3),
+              ),
+            );
+            return;
+          }
+          // DPDP §6 requires consent evidence BEFORE personal-data collection.
+          // The OTP phone number is that collection moment — write and persist
+          // consent here, under the current UID (may be anonymous). If the
+          // write fails, abort: fail-safe, not fail-open.
+          // UID migration on credential-already-in-use is handled by
+          // PhoneUpgradeCoordinator as part of the account merge.
+          try {
+            await repo.recordConsent(
+              shopId: shopId,
+              uid: uid,
+              version: kDpdpConsentNoticeVersion,
+              noticeText: kDpdpConsentNoticeText,
+            );
+          } catch (e) {
+            if (!mounted) return;
+            ScaffoldMessenger.of(context).showSnackBar(
+              const SnackBar(
+                content: Text(
+                  'सहमति सहेजना विफल — कृपया फिर कोशिश करें',
+                  // "Consent save failed — please try again"
+                ),
+                duration: Duration(seconds: 4),
+              ),
+            );
+            return; // abort commit — fail-safe
+          }
+          if (!mounted) return;
+        }
+        memo.add(memoKey);
+      }
+
+      // Consent migration on the credential-already-in-use collision path is
+      // handled inside verifyOtpAndCommit() in commit_controller.dart, where
+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
+      // returns before OTP entry, so UID cannot have changed here.
+      await ref
+          .read(commitControllerProvider(widget.projectId).notifier)
+          .startCommit();
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +297,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
             SizedBox(
               height: theme.tapTargetMin,
               child: ElevatedButton(
-                onPressed: () {
-                  HapticFeedback.heavyImpact();
-                  ref
-                      .read(commitControllerProvider(widget.projectId).notifier)
-                      .startCommit();
-                },
+                onPressed: _handleCommitTap,
                 style: ElevatedButton.styleFrom(
                   backgroundColor: theme.shopCommit,
                   foregroundColor: Colors.white,
diff --git a/apps/customer_app/pubspec.yaml b/apps/customer_app/pubspec.yaml
index f6ff0da..d4028ea 100644
--- a/apps/customer_app/pubspec.yaml
+++ b/apps/customer_app/pubspec.yaml
@@ -51,6 +51,9 @@ dependencies:
   # ---- Localization ----
   intl: ^0.20.2
 
+  # ---- DPDP consent — sha256 of consent notice text (A5) ----
+  crypto: ^3.0.6
+
 dev_dependencies:
   flutter_test:
     sdk: flutter
@@ -66,6 +69,10 @@ dev_dependencies:
 
 flutter:
   uses-material-design: true
+  # Constraint 4 fonts are declared in `packages/lib_core/pubspec.yaml` and
+  # auto-bundled via the lib_core dependency. To use them in TextStyle:
+  #   TextStyle(fontFamily: 'Mukta', package: 'lib_core')
+  # or the family-name constants exposed by `YugmaFonts`.
 
 dependency_overrides:
   # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
diff --git a/firestore.rules b/firestore.rules
index 70e25a4..f2bb9f8 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -885,6 +885,63 @@ service cloud.firestore {
                       );
 
         allow delete: if false;
+
+        // -----------------------------------------------------------------
+        // /shops/{shopId}/customers/{customerId}/consentLog/{ts} — A5
+        //
+        // DPDP §6(2) evidence-of-consent records. Append-only by design:
+        // every consent grant is preserved as a new dated row. ConsentRepo
+        // (apps/customer_app/lib/features/auth/consent_repo.dart) is the
+        // sole client writer.
+        //
+        // Rule design (validated with Codex on 2026-05-06):
+        //   - Only the customer themselves can write — operators must
+        //     never self-consent on a customer's behalf
+        //     (callerShopId() == null gate explicitly excludes operators
+        //     who carry the shopId claim)
+        //   - Sign-in provider must be anonymous OR phone (not Google);
+        //     guards against an operator UID accidentally matching customerId
+        //   - shopIsWritable freezes new consent in deactivated shops while
+        //     read still works for ongoing audits
+        //   - exists(parent) ensures the customer doc is present so this
+        //     log is attached to a legitimate identity
+        //   - Strict 4-key schema with type checks (no extra audit-looking
+        //     fields can be smuggled in)
+        //   - consentedAt == request.time prevents REST clients from
+        //     backdating evidence; ConsentRepo writes serverTimestamp()
+        //     which the rules engine resolves to request.time
+        //
+        // Read: shop operator for DPDP audits OR the customer themselves
+        // exercising their DPDP §11 right to know what data is held.
+        //
+        // Update + delete: forbidden in all cases — evidentiary integrity.
+        // -----------------------------------------------------------------
+
+        match /consentLog/{ts} {
+          allow create: if request.auth != null
+                        && request.auth.uid == customerId
+                        && callerShopId() == null
+                        && (isAnonymous() || isPhoneVerified())
+                        && shopIsWritable(shopId)
+                        && exists(/databases/$(database)/documents/shops/$(shopId)/customers/$(customerId))
+                        && request.resource.data.keys().hasOnly([
+                             'version', 'noticeHash', 'locale', 'consentedAt'
+                           ])
+                        && request.resource.data.keys().hasAll([
+                             'version', 'noticeHash', 'locale', 'consentedAt'
+                           ])
+                        && request.resource.data.version is string
+                        && request.resource.data.noticeHash is string
+                        && request.resource.data.locale is string
+                        && request.resource.data.consentedAt == request.time;
+
+          allow read: if isShopOperator(shopId)
+                      || (request.auth != null
+                          && request.auth.uid == customerId
+                          && callerShopId() == null);
+
+          allow update, delete: if false;
+        }
       }
 
       // ---------------------------------------------------------------------
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=760;$i -le 910;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 409ms:
 760:         allow create: if isSignedIn()
 761:                       && shopIdMatches(shopId)
 762:                       && shopIsWritable(shopId)
 763:                       && request.resource.data.customerUid == request.auth.uid
 764:                       && callerShopMatchesOrUnset(shopId);
 765: 
 766:         // Update: participants may update metadata fields only â€” split
 767:         // by actor so each side can only mutate its OWN unread counter.
 768:         // shopId / customerUid / threadId are ownership fields â€” never
 769:         // in any branch's allowlist.
 770:         //
 771:         // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
 772:         // (phantom â€” no model attribute, no callers) to the canonical
 773:         // `unreadCountForShopkeeper` per chat_thread.dart:25.
 774:         //
 775:         // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
 776:         // shared allowlist let the thread customer write
 777:         // `unreadCountForShopkeeper` (the operator-owned counter), which
 778:         // would have allowed customers to spoof / clear the shopkeeper
 779:         // unread badge. Now:
 780:         //   - customer (resource.data.customerUid == auth.uid)
 781:         //     may write only `unreadCountForCustomer` + the preview
 782:         //     metadata fields.
 783:         //   - shop operator may write only `unreadCountForShopkeeper`
 784:         //     + the preview metadata fields.
 785:         // The CF (Admin SDK) bypasses rules and writes both sides as
 786:         // designed.
 787:         allow update: if isSignedIn()
 788:                       && shopIsWritable(shopId)
 789:                       && (
 790:                         // Customer branch â€” owns unreadCountForCustomer.
 791:                         (resource.data.customerUid == request.auth.uid
 792:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 793:                               'unreadCountForCustomer',
 794:                               'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 795:                             ]))
 796:                         ||
 797:                         // Operator branch â€” owns unreadCountForShopkeeper.
 798:                         (isShopOperator(shopId)
 799:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 800:                               'unreadCountForShopkeeper',
 801:                               'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 802:                             ]))
 803:                       );
 804: 
 805:         allow delete: if false;
 806: 
 807:         // -----------------------------------------------------------------
 808:         // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
 809:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
 810:         // Messages are immutable after create â€” only readByUids can update.
 811:         // -----------------------------------------------------------------
 812: 
 813:         match /messages/{messageId} {
 814:           // Read: look up the parent thread's customerUid to allow the thread
 815:           // owner (including anonymous users who have no shopId claim) and
 816:           // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
 817:           allow read: if isSignedIn()
 818:                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 819:                           || isShopOperator(shopId));
 820: 
 821:           // Create: only the thread's customerUid or a shop operator may post.
 822:           // authorUid must match the caller. shopIsWritable prevents writes
 823:           // into deactivated shops. The get() on the parent thread verifies
 824:           // membership without a separate collection lookup.
 825:           allow create: if isSignedIn()
 826:                         && shopIsWritable(shopId)
 827:                         && request.resource.data.authorUid == request.auth.uid
 828:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 829:                             || isShopOperator(shopId));
 830: 
 831:           // Update: ONLY readByUids (read-tracking). Caller must be the thread
 832:           // owner or a shop operator â€” same membership check as create.
 833:           allow update: if isSignedIn()
 834:                         && shopIsWritable(shopId)
 835:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 836:                             || isShopOperator(shopId))
 837:                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
 838: 
 839:           // Messages are immutable â€” never delete.
 840:           allow delete: if false;
 841:         }
 842:       }
 843: 
 844:       // ---------------------------------------------------------------------
 845:       // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
 846:       // Customer profile doc created during anonymous auth, upgraded on
 847:       // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
 848:       // ---------------------------------------------------------------------
 849: 
 850:       match /customers/{customerId} {
 851:         // Read: self (customer reads own doc) OR operator (for customer info
 852:         // display in project detail, memory, etc.).
 853:         allow read: if isSignedIn()
 854:                     && (request.auth.uid == customerId
 855:                         || isShopOperator(shopId));
 856: 
 857:         // Create: customer creates own doc during onboarding.
 858:         // CustomerRepo.createAnonymous() is idempotent via transaction.
 859:         allow create: if isSignedIn()
 860:                       && shopIdMatches(shopId)
 861:                       && request.resource.data.customerId == request.auth.uid
 862:                       && shopIsWritable(shopId);
 863: 
 864:         // Update: partitioned into customer-self and operator branches.
 865:         // shopId and customerId are ownership fields â€” immutable after create.
 866:         // isPhoneVerified and previousProjectIds are CF-only fields: they must
 867:         // never be set by clients (Admin SDK from Cloud Functions is the only
 868:         // authorised writer for those fields).
 869:         allow update: if isSignedIn()
 870:                       && shopIsWritable(shopId)
 871:                       && request.resource.data.shopId == resource.data.shopId
 872:                       && request.resource.data.customerId == resource.data.customerId
 873:                       && (
 874:                         // Customer self-update: safe profile fields only
 875:                         (request.auth.uid == customerId
 876:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 877:                               'displayName', 'updatedAt'
 878:                             ]))
 879:                         ||
 880:                         // Operator update: display name + timestamp
 881:                         (isShopOperator(shopId)
 882:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 883:                               'displayName', 'updatedAt'
 884:                             ]))
 885:                       );
 886: 
 887:         allow delete: if false;
 888: 
 889:         // -----------------------------------------------------------------
 890:         // /shops/{shopId}/customers/{customerId}/consentLog/{ts} â€” A5
 891:         //
 892:         // DPDP Â§6(2) evidence-of-consent records. Append-only by design:
 893:         // every consent grant is preserved as a new dated row. ConsentRepo
 894:         // (apps/customer_app/lib/features/auth/consent_repo.dart) is the
 895:         // sole client writer.
 896:         //
 897:         // Rule design (validated with Codex on 2026-05-06):
 898:         //   - Only the customer themselves can write â€” operators must
 899:         //     never self-consent on a customer's behalf
 900:         //     (callerShopId() == null gate explicitly excludes operators
 901:         //     who carry the shopId claim)
 902:         //   - Sign-in provider must be anonymous OR phone (not Google);
 903:         //     guards against an operator UID accidentally matching customerId
 904:         //   - shopIsWritable freezes new consent in deactivated shops while
 905:         //     read still works for ongoing audits
 906:         //   - exists(parent) ensures the customer doc is present so this
 907:         //     log is attached to a legitimate identity
 908:         //   - Strict 4-key schema with type checks (no extra audit-looking
 909:         //     fields can be smuggled in)
 910:         //   - consentedAt == request.time prevents REST clients from

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=1;$i -le 140;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
   1: rules_version = '2';
   2: 
   3: // =============================================================================
   4: // Yugma Dukaan â€” Firestore Security Rules
   5: // Per-shop scoping enforced on every read and write.
   6: // Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
   7: // against this file on every PR â€” see ADR-012, R9.
   8: //
   9: // Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
  10: // Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
  11: // =============================================================================
  12: 
  13: service cloud.firestore {
  14:   match /databases/{database}/documents {
  15: 
  16:     // -------------------------------------------------------------------------
  17:     // Helper functions
  18:     // -------------------------------------------------------------------------
  19: 
  20:     function isSignedIn() {
  21:       return request.auth != null;
  22:     }
  23: 
  24:     function isAnonymous() {
  25:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
  26:     }
  27: 
  28:     function isPhoneVerified() {
  29:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
  30:     }
  31: 
  32:     function isGoogleSignedIn() {
  33:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
  34:     }
  35: 
  36:     // Phase 5B: defensive read of the shopId custom claim.
  37:     //
  38:     // Firestore rules `Map.foo` member-access THROWS when the key is absent
  39:     // (per rules.Map docs); `Map.get('foo', default)` returns the default.
  40:     // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
  41:     // /projects create rule is documented as allowing them. Returning null
  42:     // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  43:     // anonymous users instead of erroring and forcing the rule into deny.
  44:     // No behavior change for authenticated callers (operator + phone-OTP).
  45:     function callerShopId() {
  46:       return request.auth.token.get('shopId', null);
  47:     }
  48: 
  49:     function callerRole() {
  50:       return request.auth.token.role;
  51:     }
  52: 
  53:     // True when the caller's shopId claim matches the target shopId, OR the
  54:     // caller is a customer (anonymous OR phone-verified) without a shopId
  55:     // claim. Customers are the documented missing-claim path: only operators
  56:     // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
  57:     // provisionNewShop / signupNewOperator. Customers â€” both anonymous
  58:     // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
  59:     // they identify themselves via `customerUid == auth.uid` on the document
  60:     // itself, enforced by the per-collection rules above this layer.
  61:     //
  62:     // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
  63:     // gate the null-claim branch on isAnonymous(), closing the cross-tenant
  64:     // pollution path for non-anonymous-non-customer signed-in users.
  65:     //
  66:     // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
  67:     // without a claim. A returning customer who completed phone-OTP has
  68:     // sign_in_provider='phone' but still no shopId claim (no auth-flow
  69:     // code path issues one for customer UIDs); without this branch they
  70:     // were blocked from creating new drafts, chat threads, and decision
  71:     // circles. Google-signed callers without a shopId claim remain
  72:     // rejected â€” operators must have their claim provisioned before they
  73:     // reach a write rule.
  74:     function callerShopMatchesOrUnset(shopId) {
  75:       return callerShopId() == shopId
  76:           || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
  77:     }
  78: 
  79:     function isShopMember(shopId) {
  80:       return isSignedIn() && callerShopId() == shopId;
  81:     }
  82: 
  83:     function isShopOperator(shopId) {
  84:       return isShopMember(shopId) && isGoogleSignedIn() &&
  85:         (callerRole() == 'bhaiya'
  86:          || callerRole() == 'beta'
  87:          || callerRole() == 'munshi');
  88:     }
  89: 
  90:     // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
  91:     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
  92:     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
  93:     // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
  94:     // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
  95:     // with the same canonical names.
  96: 
  97:     function hasShopId(data) {
  98:       return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
  99:     }
 100: 
 101:     function shopIdMatches(shopId) {
 102:       return hasShopId(request.resource.data)
 103:           && request.resource.data.shopId == shopId;
 104:     }
 105: 
 106:     // App Check enforcement: callable Cloud Functions enforce it via
 107:     // `enforceAppCheck: true` in their onCall options (functions/src/
 108:     // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
 109:     // Storage, App Check enforcement must be toggled on in the Firebase
 110:     // Console (Project Settings â†’ App Check); the rule layer additionally
 111:     // gates writes via the shopId token claim issued through auth flows.
 112: 
 113:     // -------------------------------------------------------------------------
 114:     // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
 115:     // -------------------------------------------------------------------------
 116:     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
 117:     // Reads continue so customers/operators can access their data during the
 118:     // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
 119:     // mutations while the shop is not active, including scoped deletion at
 120:     // retention expiry. Every allow create/update/delete below AND-gates on
 121:     // this helper per the non-optional I6.4 acceptance criterion.
 122: 
 123:     function shopIsWritable(shopId) {
 124:       return exists(/databases/$(database)/documents/shops/$(shopId))
 125:           && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
 126:     }
 127: 
 128:     // -------------------------------------------------------------------------
 129:     // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
 130:     // -------------------------------------------------------------------------
 131: 
 132:     function isOperatorOf(shopId) {
 133:       return isShopOperator(shopId);
 134:     }
 135: 
 136:     function isCustomerOf(shopId) {
 137:       return isShopMember(shopId)
 138:           && (isAnonymous() || isPhoneVerified());
 139:     }
 140: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/commit_controller.dart | Select-Object -First 320 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 480ms:
   1: // =============================================================================
   2: // CommitController â€” Riverpod controller managing the C3.4 commit flow.
   3: //
   4: // State machine: idle â†’ enteringPhone â†’ awaitingOtp â†’ committing â†’
   5: //                committed | error
   6: //
   7: // Per C3.4:
   8: //   AC #1: Prominent commit button when state is draft/negotiating
   9: //   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
  10: //   AC #3: Firestore transaction with Triple Zero invariant
  11: //   AC #5: Post-commit confirmation â†’ payment CTA
  12: //
  13: // Per Standing Rule 11: uses ProjectCustomerCommitPatch (typed cross-
  14: // partition exception, same pattern as ProjectCustomerCancelPatch).
  15: // =============================================================================
  16: 
  17: import 'dart:async';
  18: 
  19: import 'package:cloud_firestore/cloud_firestore.dart';
  20: import 'package:flutter_riverpod/flutter_riverpod.dart';
  21: import 'package:lib_core/lib_core.dart';
  22: import 'package:logging/logging.dart';
  23: 
  24: import 'package:customer_app/features/auth/consent_repo.dart';
  25: import 'package:customer_app/features/auth/dpdp_consent_sheet.dart'
  26:     show kDpdpConsentNoticeText, kDpdpConsentNoticeVersion;
  27: import 'package:customer_app/main.dart';
  28: 
  29: /// Stages of the commit flow.
  30: enum CommitFlowStage {
  31:   /// Ready to start â€” the commit button is visible.
  32:   idle,
  33: 
  34:   /// Customer is entering their phone number for OTP.
  35:   enteringPhone,
  36: 
  37:   /// OTP sent â€” waiting for the customer to enter the code.
  38:   awaitingOtp,
  39: 
  40:   /// Phone verified (or OTP skipped), now writing the commit transaction.
  41:   committing,
  42: 
  43:   /// Commit succeeded â€” show confirmation + payment CTA.
  44:   committed,
  45: 
  46:   /// Something failed â€” the customer can retry.
  47:   error,
  48: }
  49: 
  50: /// Immutable state for the commit flow.
  51: class CommitFlowState {
  52:   const CommitFlowState({
  53:     required this.stage,
  54:     this.verificationId,
  55:     this.phoneE164,
  56:     this.errorMessage,
  57:     this.committedProject,
  58:   });
  59: 
  60:   /// Current stage of the flow.
  61:   final CommitFlowStage stage;
  62: 
  63:   /// Held between requestPhoneVerification â†’ confirmPhoneVerification.
  64:   final String? verificationId;
  65: 
  66:   /// Phone number the customer entered (E.164).
  67:   final String? phoneE164;
  68: 
  69:   /// Human-readable error for the UI.
  70:   final String? errorMessage;
  71: 
  72:   /// The committed Project snapshot (post-commit read).
  73:   final Project? committedProject;
  74: 
  75:   CommitFlowState copyWith({
  76:     CommitFlowStage? stage,
  77:     String? verificationId,
  78:     String? phoneE164,
  79:     String? errorMessage,
  80:     Project? committedProject,
  81:   }) {
  82:     return CommitFlowState(
  83:       stage: stage ?? this.stage,
  84:       verificationId: verificationId ?? this.verificationId,
  85:       phoneE164: phoneE164 ?? this.phoneE164,
  86:       errorMessage: errorMessage ?? this.errorMessage,
  87:       committedProject: committedProject ?? this.committedProject,
  88:     );
  89:   }
  90: }
  91: 
  92: /// Provider for the commit controller, scoped to a specific project.
  93: final commitControllerProvider =
  94:     AsyncNotifierProvider.family<CommitController, CommitFlowState, String>(
  95:   CommitController.new,
  96: );
  97: 
  98: class CommitController extends FamilyAsyncNotifier<CommitFlowState, String> {
  99:   static final Logger _log = Logger('CommitController');
 100: 
 101:   Timer? _cooldownTimer;
 102:   int _otpCooldownSeconds = 0;
 103: 
 104:   /// Remaining seconds before OTP can be re-sent. Zero means ready.
 105:   int get otpCooldownSeconds => _otpCooldownSeconds;
 106: 
 107:   @override
 108:   Future<CommitFlowState> build(String arg) async {
 109:     ref.onDispose(() {
 110:       _cooldownTimer?.cancel();
 111:     });
 112:     return const CommitFlowState(stage: CommitFlowStage.idle);
 113:   }
 114: 
 115:   String get _projectId => arg;
 116: 
 117:   /// Start the commit flow. If the customer is anonymous and OTP is enabled,
 118:   /// transitions to enteringPhone. Otherwise skips to committing.
 119:   Future<void> startCommit() async {
 120:     final authProvider = ref.read(authProviderInstanceProvider);
 121:     final user = authProvider.currentUser;
 122: 
 123:     if (user == null) {
 124:       state = AsyncData(const CommitFlowState(
 125:         stage: CommitFlowStage.error,
 126:         errorMessage: 'Not signed in',
 127:       ));
 128:       return;
 129:     }
 130: 
 131:     // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
 132:     // For Walking Skeleton, otpAtCommitEnabled defaults to true via
 133:     // RuntimeFeatureFlags.safeDefaults (no KillSwitchListener wired yet).
 134:     final needsOtp = user.isAnonymous;
 135: 
 136:     if (needsOtp) {
 137:       state = AsyncData(const CommitFlowState(
 138:         stage: CommitFlowStage.enteringPhone,
 139:       ));
 140:     } else {
 141:       // Already phone-verified or OTP disabled â€” skip to commit.
 142:       await _executeCommit(
 143:         customerPhone: user.phoneNumber,
 144:         customerDisplayName: user.displayName,
 145:       );
 146:     }
 147:   }
 148: 
 149:   /// Customer entered their phone number. Send the OTP.
 150:   Future<void> sendOtp(String phoneE164) async {
 151:     if (_otpCooldownSeconds > 0) return;
 152: 
 153:     final authProvider = ref.read(authProviderInstanceProvider);
 154: 
 155:     try {
 156:       final result = await authProvider.requestPhoneVerification(phoneE164);
 157:       _startCooldown();
 158:       state = AsyncData(CommitFlowState(
 159:         stage: CommitFlowStage.awaitingOtp,
 160:         verificationId: result.verificationId,
 161:         phoneE164: phoneE164,
 162:       ));
 163:     } on AuthException catch (e) {
 164:       _log.warning('OTP send failed: $e');
 165:       state = AsyncData(CommitFlowState(
 166:         stage: CommitFlowStage.error,
 167:         errorMessage: _mapAuthError(e),
 168:         phoneE164: phoneE164,
 169:       ));
 170:     }
 171:   }
 172: 
 173:   /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
 174:   /// then execute the commit transaction.
 175:   Future<void> verifyOtpAndCommit(String otpCode) async {
 176:     final current = state.valueOrNull;
 177:     if (current == null ||
 178:         current.verificationId == null ||
 179:         current.phoneE164 == null) {
 180:       return;
 181:     }
 182: 
 183:     state = AsyncData(current.copyWith(stage: CommitFlowStage.committing));
 184: 
 185:     final authProvider = ref.read(authProviderInstanceProvider);
 186:     final shopId = ref.read(shopIdProviderProvider).shopId;
 187:     final customerRepo = CustomerRepo(
 188:       firestore: FirebaseFirestore.instance,
 189:       shopIdProvider: ShopIdProvider(shopId),
 190:     );
 191: 
 192:     final coordinator = PhoneUpgradeCoordinator(
 193:       authProvider: authProvider,
 194:       customerRepo: customerRepo,
 195:     );
 196: 
 197:     try {
 198:       final result = await coordinator.upgradeAnonymousToPhone(
 199:         verificationId: current.verificationId!,
 200:         otpCode: otpCode,
 201:         phoneE164: current.phoneE164!,
 202:       );
 203: 
 204:       // Log analytics for the upgrade path.
 205:       Observability.analytics.logEvent(
 206:         name: AnalyticsEvents.authPhoneVerified,
 207:         parameters: PhoneUpgradeAnalyticsParams.forResult(result),
 208:       );
 209: 
 210:       // Consent migration on credential-already-in-use collision:
 211:       // orphanedAnonymousUid is non-null only on the collisionMerger path,
 212:       // meaning the UID changed. The primary consent row was written under
 213:       // the anon UID before OTP; write a second row under the resolved phone
 214:       // UID so the final account carries its own DPDP evidence.
 215:       if (result.orphanedAnonymousUid != null) {
 216:         try {
 217:           final consentRepo = ref.read(consentRepoProvider);
 218:           await consentRepo.recordConsent(
 219:             shopId: shopId,
 220:             uid: result.user.uid,
 221:             version: kDpdpConsentNoticeVersion,
 222:             noticeText: kDpdpConsentNoticeText,
 223:           );
 224:         } catch (_) {
 225:           // Best-effort â€” primary row under anon UID is still valid DPDP evidence.
 226:         }
 227:       }
 228: 
 229:       // Now execute the commit transaction.
 230:       await _executeCommit(
 231:         customerPhone: current.phoneE164,
 232:         customerDisplayName: result.user.displayName,
 233:       );
 234:     } on AuthException catch (e) {
 235:       _log.warning('OTP verify failed: $e');
 236:       state = AsyncData(CommitFlowState(
 237:         stage: CommitFlowStage.error,
 238:         errorMessage: _mapAuthError(e),
 239:         verificationId: current.verificationId,
 240:         phoneE164: current.phoneE164,
 241:       ));
 242:     }
 243:   }
 244: 
 245:   /// Execute the Firestore commit transaction via ProjectRepo.
 246:   Future<void> _executeCommit({
 247:     String? customerPhone,
 248:     String? customerDisplayName,
 249:   }) async {
 250:     final current = state.valueOrNull;
 251:     state = AsyncData(CommitFlowState(
 252:       stage: CommitFlowStage.committing,
 253:       verificationId: current?.verificationId,
 254:       phoneE164: current?.phoneE164 ?? customerPhone,
 255:     ));
 256: 
 257:     final shopId = ref.read(shopIdProviderProvider).shopId;
 258:     final projectRepo = ProjectRepo(
 259:       firestore: FirebaseFirestore.instance,
 260:       shopIdProvider: ShopIdProvider(shopId),
 261:     );
 262: 
 263:     try {
 264:       await projectRepo.applyCustomerCommitPatch(
 265:         _projectId,
 266:         ProjectCustomerCommitPatch(
 267:           customerPhone: customerPhone,
 268:           customerDisplayName: customerDisplayName,
 269:         ),
 270:       );
 271: 
 272:       // Read the committed project for the confirmation screen.
 273:       // If this read fails, the commit still succeeded â€” show confirmation
 274:       // with whatever data we have.
 275:       Project? committed;
 276:       try {
 277:         committed = await projectRepo.getById(_projectId);
 278:       } on Exception catch (e) {
 279:         _log.warning('post-commit read failed (commit succeeded): $e');
 280:       }
 281: 
 282:       _log.info('project committed: $_projectId');
 283: 
 284:       state = AsyncData(CommitFlowState(
 285:         stage: CommitFlowStage.committed,
 286:         phoneE164: customerPhone,
 287:         committedProject: committed,
 288:       ));
 289:     } on ProjectRepoException catch (e) {
 290:       _log.warning('commit transaction failed: $e');
 291:       state = AsyncData(CommitFlowState(
 292:         stage: CommitFlowStage.error,
 293:         errorMessage: e.message,
 294:         phoneE164: customerPhone,
 295:       ));
 296:     } on Exception catch (e) {
 297:       _log.warning('commit failed (network/unknown): $e');
 298:       state = AsyncData(CommitFlowState(
 299:         stage: CommitFlowStage.error,
 300:         errorMessage: 'unknown',
 301:         phoneE164: customerPhone,
 302:       ));
 303:     }
 304:   }
 305: 
 306:   /// Reset to idle so the customer can retry.
 307:   void retry() {
 308:     state = const AsyncData(CommitFlowState(stage: CommitFlowStage.idle));
 309:   }
 310: 
 311:   /// Start a 60-second cooldown preventing OTP re-sends.
 312:   void _startCooldown() {
 313:     _otpCooldownSeconds = 60;
 314:     _cooldownTimer?.cancel();
 315:     _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
 316:       _otpCooldownSeconds--;
 317:       if (_otpCooldownSeconds <= 0) {
 318:         timer.cancel();
 319:         _otpCooldownSeconds = 0;
 320:       }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class PhoneUpgradeCoordinator|orphanedAnonymousUid|upgradeAnonymousToPhone" -n .' in C:\Alok\Business Projects\Almira-Project
 succeeded in 413ms:
.\apps\customer_app\lib\features\project\commit_screen.dart:140:      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\apps\customer_app\lib\features\project\commit_controller.dart:198:      final result = await coordinator.upgradeAnonymousToPhone(
.\apps\customer_app\lib\features\project\commit_controller.dart:211:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\apps\customer_app\lib\features\project\commit_controller.dart:215:      if (result.orphanedAnonymousUid != null) {
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:23://   - Returns PhoneUpgradePath.collisionMerger with orphanedAnonymousUid set
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:246:      final result = await coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:253:      expect(result.orphanedAnonymousUid, isNull);
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:332:      final result = await coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:340:      expect(result.orphanedAnonymousUid, equals(sourceUid));
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:351:      await coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:370:      await coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:392:        coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:437:        coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:479:        coordinator.upgradeAnonymousToPhone(
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:145:    this.orphanedAnonymousUid,
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:156:  final String? orphanedAnonymousUid;
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no signed-in user',
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:298:        orphanedAnonymousUid: sourceUid,
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:324:      if (result.orphanedAnonymousUid != null)
.\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:325:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r9.md:781:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r9.md:785:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r9.md:905:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r9.md:7623:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r9.md:7627:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r9.md:7747:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r9.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 869271)
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:840:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:844:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:964:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1391:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class PhoneUpgrade|orphanedAnonymousUid|PhoneUpgradeResult|verifyOtpAndCommit" -n apps/customer_app packages functions -S' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1393:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:23://   - Returns PhoneUpgradePath.collisionMerger with orphanedAnonymousUid set
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1394:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:253:      expect(result.orphanedAnonymousUid, isNull);
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1395:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:340:      expect(result.orphanedAnonymousUid, equals(sourceUid));
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1398:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:145:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1399:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:156:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1400:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1402:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1405:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:298:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1409:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:324:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1410:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:325:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1412:apps/customer_app\lib\features\project\commit_controller.dart:211:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1413:apps/customer_app\lib\features\project\commit_controller.dart:215:      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1415:apps/customer_app\lib\features\project\commit_screen.dart:126:      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1432: 171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1476: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1485: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1490: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:1559: 298:         orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:10305: 198:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:10318: 211:       // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r8.md:10322: 215:       if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r8.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 528484)
.\docs\reviews\codex-phase-5b-r2.md:3996:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-5b-r2.md:4011:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-5b-r2.md:4055:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r2.md:4064:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r2.md:4069:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r2.md:4138:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-5b-r2.md:4164:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-5b-r2.md:4165:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-20260428-1942-p3.md:6766:    this.orphanedAnonymousUid,
.\docs\reviews\codex-20260428-1942-p3.md:6777:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-20260428-1942-p3.md:6792:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-20260428-1942-p3.md:6836:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-20260428-1942-p3.md:6845:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-20260428-1942-p3.md:6850:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-20260428-1942-p3.md:6919:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-20260428-1942-p3.md:6945:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-20260428-1942-p3.md:6946:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-20260428-1806.md:7269:    this.orphanedAnonymousUid,
.\docs\reviews\codex-20260428-1806.md:7280:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-20260428-1806.md:7295:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-20260428-1806.md:7339:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-20260428-1806.md:7348:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-20260428-1806.md:7353:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-20260428-1806.md:7422:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-20260428-1806.md:7448:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-20260428-1806.md:7449:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-5b-r5.md:3713:C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195: final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r5.md:4249: 195:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r5.md:5634:C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195: final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r5.md:5728:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7269: this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-5b-r5.md:5730:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7280: final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-5b-r5.md:5735:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7339: Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r5.md:5736:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7348: 'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r5.md:5738:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7353: 'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r5.md:5743:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7422: orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-5b-r5.md:5746:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7448: if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-5b-r5.md:5747:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7449: 'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:776:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:780:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:900:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:7603:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:7607:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:7727:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12355:packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12680:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12691:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12706:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12750:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12759:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12764:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12837:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12863:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:12864:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:13078:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:13091:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r7.md:13095:      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r7.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 682384)
.\docs\reviews\codex-phase-5b-r4.md:1681:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r4.md:1808:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -File | Where-Object { $_.Name -match '"'\\.(dart|ts|js)"'$'"' } | Select-String -Pattern 'class PhoneUpgradeCoordinator|upgradeAnonymousToPhone|shopId claim|custom claims|setCustomUserClaims|shopId' | Select-Object -First 200 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r4.md:1880:C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r4.md:2012:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path packages apps -Recurse -File -Include *.dart,*.ts,*.js | Select-String -Pattern 'PhoneUpgradeCoordinator|upgradeAnonymousToPhone|requestPhoneVerification' | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r4.md:2015:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "if (Get-Command rg -ErrorAction SilentlyContinue) { rg \"PhoneUpgradeCoordinator|upgradeAnonymousToPhone|requestPhoneVerification\" -n } else { Get-ChildItem -Path . -Recurse -File | Select-String -Pattern 'PhoneUpgradeCoordinator|upgradeAnonymousToPhone|requestPhoneVerification' | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" } }' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r4.md:2296:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-5b-r4.md:2307:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-5b-r4.md:2322:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-5b-r4.md:2366:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r4.md:2375:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r4.md:2380:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r4.md:2449:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-5b-r4.md:2475:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-5b-r4.md:2476:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-5b-r4.md:10877:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7339:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r4.md:10878:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7348:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r4.md:10879:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7353:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r4.md:11005:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9431:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r4.md:11006:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9440:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r4.md:11007:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9445:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-20260428-1937-pass.md:9361:    this.orphanedAnonymousUid,
.\docs\reviews\codex-20260428-1937-pass.md:9372:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-20260428-1937-pass.md:9387:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-20260428-1937-pass.md:9431:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-20260428-1937-pass.md:9440:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-20260428-1937-pass.md:9445:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-20260428-1937-pass.md:9514:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-20260428-1937-pass.md:9540:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-20260428-1937-pass.md:9541:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-20260428-2010-p0final3.md:9119:    this.orphanedAnonymousUid,
.\docs\reviews\codex-20260428-2010-p0final3.md:9130:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-20260428-2010-p0final3.md:9145:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-20260428-2010-p0final3.md:9189:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-20260428-2010-p0final3.md:9198:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-20260428-2010-p0final3.md:9203:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-20260428-2010-p0final3.md:9272:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-20260428-2010-p0final3.md:9298:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-20260428-2010-p0final3.md:9299:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-20260428-1959-p0final.md:4828:real HttpsCallable in Sprint 5+.PhoneUpgradeResultpathorphanedAnonymousUidPhoneUpgradePathhappyPathcollisionMergerPhone
.\docs\reviews\codex-20260428-1959-p0final.md:4830:radeAnonymousToPhoneotpCodesourceUserupgradeAnonymousToPhone called on non-anonymous user uid=— this indicates a UI 
.\docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:776:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:780:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:900:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:7932:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:7945:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:7949:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:8173:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:8622:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:8635:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:8639:      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:8893:      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13467:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13478:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13493:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13537:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13546:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13551:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13620:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13646:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r6.md:13647:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r6.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 947288)
.\docs\reviews\codex-phase-5b-r3.md:19742: 145:     this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-5b-r3.md:19753: 156:   final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-5b-r3.md:19768: 171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-5b-r3.md:19812: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r3.md:19821: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r3.md:19826: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r3.md:19899: 298:         orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-5b-r3.md:19925: 324:       if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-5b-r3.md:19926: 325:         'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-6-r4.md:5704:{��?      final result = await coordinator.upgradeAnonymousToPhone(��0        verificationId: 
.\docs\reviews\codex-phase-6-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 331410)
.\docs\reviews\codex-phase-5b-r7.md:9871:C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195: final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10575:C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-5b-r7.md:10587:C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215: Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r7.md:10589:C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224: 'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r7.md:10590:C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229: 'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r7.md:10681:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:23: //   - Returns PhoneUpgradePath.collisionMerger with orphanedAnonymousUid set
.\docs\reviews\codex-phase-5b-r7.md:10716:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:246: final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10731:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:332: final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10736:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:351: await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10741:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:370: await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10743:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:392: coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10750:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:437: coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:10756:C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:479: coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:14866:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-5b-r7.md:15135:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-5b-r7.md:15146:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-5b-r7.md:15161:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-5b-r7.md:15205:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r7.md:15214:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r7.md:15219:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-5b-r7.md:15290: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-5b-r7.md:15299: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-5b-r7.md:15304: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:978:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:982:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:1116:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:1742: 198:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:1755: 211:       // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:1759: 215:       if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r15.md:1867:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class PhoneUpgradeCoordinator|orphanedAnonymousUid|upgradeAnonymousToPhone" -n .' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r10.md:697:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r10.md:701:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r10.md:821:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r10.md:2823:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r10.md:2827:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r10.md:2947:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r10.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 237712)
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:870:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:874:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:994:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:7596:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:7600:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:7720:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:9443:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:9447:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:9567:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:14967: 145:     this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:14978: 156:   final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:14993: 171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:15037: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:15046: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:15051: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:15120: 298:         orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:15146: 324:       if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:15147: 325:         'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:16008: 198:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:16021: 211:       // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r13.md:16025: 215:       if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r13.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 817103)
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8100: 195:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8168:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class PhoneUpgradeCoordinator\\|upgradeAnonymousToPhone\\|credential-already-in-use\\|previousProjectIds\" packages/lib_core/lib apps/customer_app/lib | Select-Object -First 160" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8171:apps/customer_app/lib/features/project/commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8186:packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8187:packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8188:packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8189:packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8199: 156:   final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8214: 171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8258: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8267: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8272: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8341: 298:         orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8367: 324:       if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r5.md:8368: 325:         'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:7778:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8052:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8063:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8078:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8122:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8131:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8136:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8205:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8231:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8232:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 656759)
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3351:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3478:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone" -n packages apps | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3480:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:246:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3481:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:332:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3482:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:351:      await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3483:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:370:      await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3484:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:392:        coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3485:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:437:        coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3486:packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:479:        coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3487:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3488:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3489:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3490:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3491:apps\customer_app\lib\features\project\commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3640:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3651:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3666:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3710:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3719:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3724:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3793:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3819:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r3.md:3820:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:857:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:861:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:981:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:7675:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:7679:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:7799:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:8040:      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:8876:      final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:8889:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:8893:      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11064:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse packages/lib_core/lib apps/customer_app/lib | Select-String -Pattern "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone|orphanedAnonymousUid" -Context 3,5' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11090:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Path packages/lib_core/lib, apps/customer_app/lib | Select-String -Pattern "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone|orphanedAnonymousUid" -Context 3,5' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11096:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:145:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11108:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:156:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11118:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11130:upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11140:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with 
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11146:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on 
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11157:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:298:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11168:> packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:324:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11170:result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11178:coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11188:> apps\customer_app\lib\features\project\commit_controller.dart:211:      // orphanedAnonymousUid is non-null only on 
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11196:> apps\customer_app\lib\features\project\commit_controller.dart:215:      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11208:> apps\customer_app\lib\features\project\commit_screen.dart:126:      // PhoneUpgradeResult.orphanedAnonymousUid is 
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11367:    this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11378:  final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11393:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11437:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11446:        'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11451:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11520:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11546:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r11.md:11547:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r11.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 946731)
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11021:packages/lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11268: 145:     this.orphanedAnonymousUid,
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11279: 156:   final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11294: 171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11338: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11347: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11352: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11421: 298:         orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11447: 324:       if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:11448: 325:         'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r4.md:12282: 195:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 801977)
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:1130:+      // orphanedAnonymousUid is non-null only on the collisionMerger path,
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:1134:+      if (result.orphanedAnonymousUid != null) {
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:1254:+      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:8720:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:8746:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:8747:        'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:8942:upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:8952:  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with 
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:8958:  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on 
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:9061:  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:298:        orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:9097:  packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:324:      if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r12.md:9099:result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r12.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 1307662)
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10177: 195:       final result = await coordinator.upgradeAnonymousToPhone(
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10304:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib -Pattern "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone" -Recurse | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10310:+ ... ass PhoneUpgradeCoordinator|upgradeAnonymousToPhone" -Recurse | Selec ...
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10319:+ ... ass PhoneUpgradeCoordinator|upgradeAnonymousToPhone" -Recurse | Selec ...
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10326:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem packages/lib_core/lib -Recurse -Filter *.dart | Select-String -Pattern "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone" | Select-Object -First 40' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10329:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10331:upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10332:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no 
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10334:packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on 
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10347: 156:   final String? orphanedAnonymousUid;
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10362: 171: class PhoneUpgradeCoordinator {
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10406: 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10415: 224:         'upgradeAnonymousToPhone called with no signed-in user',
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10420: 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10489: 298:         orphanedAnonymousUid: sourceUid,
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10515: 324:       if (result.orphanedAnonymousUid != null)
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:10516: 325:         'orphaned_uid': result.orphanedAnonymousUid!,
.\docs\reviews\codex-phase-A-prod-readiness-r1.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 1983678)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart | Select-Object -Skip 200 -First 125 | ForEach-Object -Begin {$i=201} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 441ms:
 201:   /// Throws [AuthException] for unrecoverable errors (invalid code, expired
 202:   /// code, network). The caller (Sprint 5 commit screen) must surface those
 203:   /// to the UI.
 204:   ///
 205:   /// **Consistency caveat (Sprint 2.1 code review finding C3):** if
 206:   /// `markPhoneVerified` fails after `confirmPhoneVerification` succeeds,
 207:   /// the user is phone-verified in Firebase Auth but the Customer Firestore
 208:   /// doc is stale. Sprint 2 accepts this gap â€” Firebase Auth IS the source
 209:   /// of truth for the auth tier, and the Customer doc is a denormalized
 210:   /// mirror. Ops-side repair logic in v1.5 (S4.x) can detect drift and
 211:   /// backfill. For now the Sprint 5 commit screen will see the AuthException
 212:   /// and surface "phone verified but profile not saved â€” please retry" to
 213:   /// the user.
 214:   /// TODO(v1.5): add compensating retry via Riverpod persistence queue.
 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
 216:     required String verificationId,
 217:     required String otpCode,
 218:     required String phoneE164,
 219:   }) async {
 220:     final sourceUser = _authProvider.currentUser;
 221:     if (sourceUser == null) {
 222:       throw const AuthException(
 223:         AuthErrorCode.unknown,
 224:         'upgradeAnonymousToPhone called with no signed-in user',
 225:       );
 226:     }
 227:     if (!sourceUser.isAnonymous) {
 228:       _log.warning(
 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
 230:         'â€” this indicates a UI flow bug. Proceeding anyway (link will fail or be no-op).',
 231:       );
 232:     }
 233: 
 234:     try {
 235:       // Happy path: linkWithCredential preserves the UID (SAD Â§4 Flow 1).
 236:       final linkedUser = await _authProvider.confirmPhoneVerification(
 237:         verificationId,
 238:         otpCode,
 239:       );
 240: 
 241:       // PRD I6.2 AC #3: write the upgrade stamp to the Customer doc.
 242:       await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
 243: 
 244:       _log.info(
 245:         'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
 246:       );
 247:       return PhoneUpgradeResult(
 248:         user: linkedUser,
 249:         path: PhoneUpgradePath.happyPath,
 250:       );
 251:     } on AuthCollisionException catch (collision) {
 252:       // SAD Â§4 Flow 4 â€” collision merger. AuthProviderFirebase has
 253:       // already recovered by signing into the destination UID via
 254:       // e.credential + signInWithCredential. The exception carries the
 255:       // resolved destination user + the original anonymous source UID.
 256:       _log.info(
 257:         'collision detected: source=${collision.sourceAnonymousUid} '
 258:         'dest=${collision.destinationUser.uid} â€” running merger',
 259:       );
 260: 
 261:       final sourceUid = collision.sourceAnonymousUid;
 262:       final destUser = collision.destinationUser;
 263: 
 264:       // Step 1: migrate Decision Circle membership + Project drafts +
 265:       // chat thread participation via the joinDecisionCircle Cloud
 266:       // Function. For Sprint 2 this is a NoopStateMigrationCaller that
 267:       // logs intent only; real migration lands in Sprint 5â€“6.
 268:       //
 269:       // If migration fails, we do NOT mark the source for cleanup â€”
 270:       // leaving the source doc intact means a human operator can
 271:       // inspect and repair. We also do NOT mark the dest phone-verified
 272:       // because the migration is the precondition for the dest being
 273:       // a valid target.
 274:       await _migrationCaller.migrateState(
 275:         sourceUid: sourceUid,
 276:         destUid: destUser.uid,
 277:       );
 278: 
 279:       // Step 2: write phone stamp to the destination customer doc. Per
 280:       // review finding C4, this MUST succeed before we mark the source
 281:       // for cleanup â€” otherwise a failed dest-write would orphan the
 282:       // source with no cleanup recovery path.
 283:       await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
 284: 
 285:       // Step 3: mark the orphaned anonymous customer doc for cleanup.
 286:       // Only reached if BOTH steps 1 and 2 succeeded â€” any earlier
 287:       // failure surfaces to the caller before we touch the source doc.
 288:       await _customerRepo.markForCleanup(sourceUid);
 289: 
 290:       _log.info(
 291:         'phone upgrade collision merger complete: sourceUid=$sourceUid '
 292:         'destUid=${destUser.uid} phone=$phoneE164',
 293:       );
 294: 
 295:       return PhoneUpgradeResult(
 296:         user: destUser,
 297:         path: PhoneUpgradePath.collisionMerger,
 298:         orphanedAnonymousUid: sourceUid,
 299:       );
 300:     }
 301:   }
 302: }
 303: 
 304: /// Analytics event name for the upgrade path taken â€” wired by the caller
 305: /// (Sprint 5 commit screen) via `Observability.analytics.logEvent`.
 306: ///
 307: /// Note: these are not in [AnalyticsEvents] because they're sub-events of
 308: /// `auth_phone_verified` which IS in the canonical set. The caller fires
 309: /// the canonical event + this as a parameter.
 310: class PhoneUpgradeAnalyticsParams {
 311:   PhoneUpgradeAnalyticsParams._();
 312: 
 313:   static const String paramPath = 'upgrade_path';
 314:   static const String valueHappyPath = 'happy';
 315:   static const String valueCollisionMerger = 'collision';
 316: 
 317:   /// Convenience: build the params map for a given [PhoneUpgradeResult].
 318:   static Map<String, Object> forResult(PhoneUpgradeResult result) {
 319:     return <String, Object>{
 320:       paramPath: switch (result.path) {
 321:         PhoneUpgradePath.happyPath => valueHappyPath,
 322:         PhoneUpgradePath.collisionMerger => valueCollisionMerger,
 323:       },
 324:       if (result.orphanedAnonymousUid != null)
 325:         'orphaned_uid': result.orphanedAnonymousUid!,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/firestore_backup.ts functions/src/index.ts functions/src/lib/breach_notifier.ts functions/src/multi_tenant_audit.ts functions/src/join_decision_circle.ts functions/required_secrets.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
diff --git a/functions/required_secrets.json b/functions/required_secrets.json
new file mode 100644
index 0000000..d75d87f
--- /dev/null
+++ b/functions/required_secrets.json
@@ -0,0 +1,7 @@
+{
+  "_comment": "List of Cloud Function secret names that MUST exist in Google Secret Manager (project yugma-dukaan-prod) before .github/workflows/deploy-production.yml can deploy. The 'Verify required Cloud Function secrets are set' step in that workflow reads this file and aborts the deploy if any listed secret is missing. To add a new required secret: add its name to the array below, then provision it via `firebase functions:secrets:set <NAME> --project production`. Keep this list in sync with `defineSecret(...)` calls in functions/src/.",
+  "secrets": [
+    "JOIN_TOKEN_HMAC_SECRET",
+    "GITHUB_PAT"
+  ]
+}
diff --git a/functions/src/firestore_backup.ts b/functions/src/firestore_backup.ts
new file mode 100644
index 0000000..a67f796
--- /dev/null
+++ b/functions/src/firestore_backup.ts
@@ -0,0 +1,203 @@
+// =============================================================================
+// firestoreBackup — Sprint A (prod-readiness gate A9, drift §15.2.X).
+//
+// Scheduled daily at 04:00 IST. Triggers a managed Firestore export of every
+// collection in the (default) database to a per-environment GCS bucket:
+//
+//   gs://{projectId}-firestore-backups/{YYYY-MM-DD}/
+//
+// The export is async — `exportDocuments()` returns a long-running operation
+// (LRO); we log the operation name and return. The actual export completion
+// is observable via the GCS bucket and `gcloud firestore operations list`.
+//
+// On every run we write an audit row to:
+//   /system/firestore_backups/history/{auto}
+//
+// shape:
+//   success →
+//     { startedAt, completedAt, durationMs, outputUri, operationName,
+//       projectId, executedByUid: 'system_firestore_backup' }
+//   failure →
+//     { startedAt, failedAt, durationMs, error, projectId,
+//       executedByUid: 'system_firestore_backup' }
+//
+// Why v1.FirestoreAdminClient (not admin.firestore().exportDocuments)?
+//   The data-plane Firestore client (firebase-admin/firestore default export)
+//   has no exportDocuments method. Codex 2026-05-06 verified the idiomatic
+//   path is the Admin client at firebase-admin/firestore.v1.FirestoreAdminClient
+//   — same package, but the LRO surface. See docs/runbook/disaster_recovery.md
+//   for the restore drill (RTO=4h, RPO=24h).
+//
+// Required IAM (one-time per environment, see staging-setup.md Step 5.7):
+//   - Cloud Functions runtime SA: roles/datastore.importExportAdmin on project
+//   - Firestore service agent: roles/storage.admin on the backups bucket
+// =============================================================================
+
+import * as admin from 'firebase-admin';
+import { v1 } from 'firebase-admin/firestore';
+import { onSchedule } from 'firebase-functions/v2/scheduler';
+import { logger } from 'firebase-functions/v2';
+
+const SYSTEM_UID = 'system_firestore_backup';
+const AUDIT_COLLECTION = 'system';
+const AUDIT_DOC_ID = 'firestore_backups';
+const AUDIT_HISTORY_SUBCOLLECTION = 'history';
+
+/**
+ * Resolve the GCP project ID at runtime. Cloud Functions Gen 2 sets
+ * GCLOUD_PROJECT automatically; GCP_PROJECT is the legacy fallback.
+ * Throws if neither is set — refusing to silently back up to a wrong bucket.
+ */
+function resolveProjectId(): string {
+  const projectId =
+    process.env.GCLOUD_PROJECT ||
+    process.env.GCP_PROJECT ||
+    process.env.FIREBASE_PROJECT_ID;
+  if (!projectId) {
+    throw new Error(
+      'firestoreBackup: cannot resolve GCP project ID — none of ' +
+        'GCLOUD_PROJECT / GCP_PROJECT / FIREBASE_PROJECT_ID are set.',
+    );
+  }
+  return projectId;
+}
+
+/**
+ * Format a Date as YYYY-MM-DD in UTC. The schedule runs at 04:00 IST so the
+ * UTC date is stable for the day's run (~22:30 UTC of the previous day).
+ * Using IST date keeps the bucket prefix aligned with operator-facing dates.
+ */
+function dateKeyIst(now: Date): string {
+  // 04:00 IST = 22:30 UTC previous day. Add IST offset (+5:30) to derive
+  // the local date deterministically.
+  const istMs = now.getTime() + (5 * 60 + 30) * 60 * 1000;
+  const ist = new Date(istMs);
+  return `${ist.getUTCFullYear()}-${String(ist.getUTCMonth() + 1).padStart(2, '0')}-${String(ist.getUTCDate()).padStart(2, '0')}`;
+}
+
+export const firestoreBackup = onSchedule(
+  {
+    schedule: '0 4 * * *',
+    timeZone: 'Asia/Kolkata',
+    region: 'asia-south1',
+    memory: '256MiB',
+    timeoutSeconds: 540, // export RPC is fast; LRO completes async.
+    retryCount: 0,
+  },
+  async () => {
+    const startedAt = new Date();
+    const startedMs = startedAt.getTime();
+    const db = admin.firestore();
+
+    let projectId: string;
+    try {
+      projectId = resolveProjectId();
+    } catch (err) {
+      logger.error('firestoreBackup: project ID resolution failed', {
+        error: err instanceof Error ? err.message : String(err),
+      });
+      // Best-effort audit row even when projectId is unknown.
+      try {
+        await db
+          .collection(AUDIT_COLLECTION)
+          .doc(AUDIT_DOC_ID)
+          .collection(AUDIT_HISTORY_SUBCOLLECTION)
+          .add({
+            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
+            failedAt: admin.firestore.FieldValue.serverTimestamp(),
+            durationMs: Date.now() - startedMs,
+            error: err instanceof Error ? err.message : String(err),
+            executedByUid: SYSTEM_UID,
+          });
+      } catch (writeErr) {
+        logger.error('firestoreBackup: audit write also failed', {
+          error: writeErr instanceof Error ? writeErr.message : String(writeErr),
+        });
+      }
+      // Re-throw so Cloud Scheduler marks invocation failed — same as export
+      // errors. A missing project-ID means no backup was attempted; treating
+      // this as green would silently skip daily backups.
+      throw err;
+    }
+
+    const dateKey = dateKeyIst(startedAt);
+    const outputUri = `gs://${projectId}-firestore-backups/${dateKey}`;
+
+    logger.info('firestoreBackup: starting export', {
+      projectId,
+      outputUri,
+      startedAt: startedAt.toISOString(),
+    });
+
+    // Separate export from audit so a Firestore audit-write failure never
+    // masks an export failure (and vice versa).
+    let exportError: unknown = null;
+    let operationName = '';
+
+    try {
+      const client = new v1.FirestoreAdminClient();
+      const databaseName = client.databasePath(projectId, '(default)');
+      const [operation] = await client.exportDocuments({
+        name: databaseName,
+        outputUriPrefix: outputUri,
+        collectionIds: [], // empty = all collection groups
+      });
+      operationName = operation.name ?? '';
+      logger.info('firestoreBackup: export LRO submitted — verify GCS before restore', {
+        projectId,
+        outputUri,
+        operationName,
+      });
+    } catch (err) {
+      exportError = err;
+      logger.error('firestoreBackup: export RPC failed', {
+        projectId,
+        outputUri,
+        error: err instanceof Error ? err.message : String(err),
+      });
+    }
+
+    // Best-effort audit write — never throws back to the caller.
+    const eventAt = new Date();
+    const durationMs = eventAt.getTime() - startedMs;
+    try {
+      if (exportError) {
+        await db
+          .collection(AUDIT_COLLECTION)
+          .doc(AUDIT_DOC_ID)
+          .collection(AUDIT_HISTORY_SUBCOLLECTION)
+          .add({
+            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
+            failedAt: admin.firestore.Timestamp.fromDate(eventAt),
+            durationMs,
+            outputUri,
+            error: exportError instanceof Error ? exportError.message : String(exportError),
+            projectId,
+            executedByUid: SYSTEM_UID,
+          });
+      } else {
+        await db
+          .collection(AUDIT_COLLECTION)
+          .doc(AUDIT_DOC_ID)
+          .collection(AUDIT_HISTORY_SUBCOLLECTION)
+          .add({
+            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
+            submittedAt: admin.firestore.Timestamp.fromDate(eventAt),
+            durationMs,
+            outputUri,
+            operationName,
+            projectId,
+            executedByUid: SYSTEM_UID,
+          });
+      }
+    } catch (writeErr) {
+      logger.error('firestoreBackup: audit write failed (best-effort)', {
+        error: writeErr instanceof Error ? writeErr.message : String(writeErr),
+      });
+    }
+
+    // Re-throw export failure AFTER the best-effort audit write so Cloud
+    // Scheduler marks the invocation failed and fires standard alerts.
+    if (exportError) throw exportError;
+  },
+);
diff --git a/functions/src/index.ts b/functions/src/index.ts
index 144778b..3d45e94 100644
--- a/functions/src/index.ts
+++ b/functions/src/index.ts
@@ -19,6 +19,7 @@
 //   - generateWaMeLink (I6.5 companion — HTTPS Callable)
 //   - provisionNewShop (WS4 — admin-only HTTPS Callable, yugmaAdmin claim required)
 //   - aggregateCostAttribution (WS6.3 — scheduled daily 12:00 IST)
+//   - firestoreBackup (prod-readiness A9 — scheduled daily 04:00 IST)
 // =============================================================================
 
 import * as admin from 'firebase-admin';
@@ -43,3 +44,4 @@ export { generateWaMeLink } from './generate_wa_me_link';
 export { provisionNewShop } from './provision_new_shop';
 export { aggregateCostAttribution } from './aggregate_cost_attribution';
 export { updateMessagePreview } from './update_message_preview';
+export { firestoreBackup } from './firestore_backup';
diff --git a/functions/src/join_decision_circle.ts b/functions/src/join_decision_circle.ts
index 29bedf3..4a908ed 100644
--- a/functions/src/join_decision_circle.ts
+++ b/functions/src/join_decision_circle.ts
@@ -185,6 +185,18 @@ export const joinDecisionCircle = onCall(
       callerUid,
     });
 
+    // Pre-fetch DC refs owned by sourceUid before the transaction.
+    // Firestore disallows collection queries inside transactions; resolve refs
+    // here and pass them in. Only needed on the legacy phone-collision path.
+    let dcRefsToMigrate: admin.firestore.DocumentReference[] = [];
+    if (!tokenPayload) {
+      const dcSnap = await shopRef
+        .collection('decision_circles')
+        .where('primaryCustomerUid', '==', sourceUid)
+        .get();
+      dcRefsToMigrate = dcSnap.docs.map((d) => d.ref);
+    }
+
     try {
       await db.runTransaction(async (txn) => {
         // Verify shop exists.
@@ -194,42 +206,24 @@ export const joinDecisionCircle = onCall(
         }
 
         // ── 1. Migrate Decision Circle membership ──
-        // Token path (wa.me DC join): this is a PARTICIPANT ADD, not a full
-        // account merger. sourceUid is NOT being deprecated — they are still a
-        // valid customer with their own DC memberships and projects. Deleting
-        // sourceMemberRef unconditionally would orphan other projects in the
-        // same shop that weren't part of the shared link. Skip DC migration
-        // entirely; the project + chatThread participant updates in Phases 2
-        // and 3 are sufficient for the wa.me join use case.
-        //
-        // Legacy path (phone collision, no token): full account merge —
-        // sourceUid is being deprecated. Move DC membership to destUid.
-        if (!tokenPayload) {
-          const sourceMemberRef = shopRef
-            .collection('decisionCircle')
-            .doc(sourceUid);
-          const destMemberRef = shopRef
-            .collection('decisionCircle')
-            .doc(destUid);
-
-          const sourceMemberSnap = await txn.get(sourceMemberRef);
-          if (sourceMemberSnap.exists) {
-            const memberData = sourceMemberSnap.data() ?? {};
-            const destMemberSnap = await txn.get(destMemberRef);
-            const existingDestData = destMemberSnap.exists
-              ? destMemberSnap.data() ?? {}
-              : {};
-
-            txn.set(destMemberRef, {
-              ...existingDestData,
-              ...memberData,
-              uid: destUid,
-              mergedFrom: sourceUid,
-              mergedAt: admin.firestore.FieldValue.serverTimestamp(),
-              updatedByUid: SYSTEM_UID,
-            });
-
-            txn.delete(sourceMemberRef);
+        // Token path (wa.me DC join): PARTICIPANT ADD — skip DC migration.
+        // Legacy path (phone collision, no token): reassign primaryCustomerUid.
+        // Docs are keyed by projectId, not uid — use the pre-fetched refs.
+        // All txn.get() calls must precede txn.update() calls: Firestore
+        // rejects reads after writes within the same transaction.
+        if (!tokenPayload && dcRefsToMigrate.length > 0) {
+          const dcSnaps = await Promise.all(
+            dcRefsToMigrate.map((r) => txn.get(r)),
+          );
+          for (const snap of dcSnaps) {
+            if (snap.exists) {
+              txn.update(snap.ref, {
+                primaryCustomerUid: destUid,
+                mergedFrom: sourceUid,
+                mergedAt: admin.firestore.FieldValue.serverTimestamp(),
+                updatedByUid: SYSTEM_UID,
+              });
+            }
           }
         }
       });
diff --git a/functions/src/lib/breach_notifier.ts b/functions/src/lib/breach_notifier.ts
new file mode 100644
index 0000000..a7dbb96
--- /dev/null
+++ b/functions/src/lib/breach_notifier.ts
@@ -0,0 +1,160 @@
+// =============================================================================
+// breach_notifier.ts — prod-readiness gate A11, drift §15.3.I.
+//
+// Wires the actual paging surface that `multi_tenant_breach_response.md`
+// always assumed existed: when the multi-tenant audit flags violations, send
+// a bilingual (per FCM convention) push to every operator across the
+// affected shops, and persist the alert under
+// /system/breach_alerts/history/{auto} for replayability.
+//
+// Why a lib not an index.ts export:
+//   This is a helper consumed by multi_tenant_audit.ts. It is not deployed
+//   on its own surface (no scheduler, no callable). Mirrors the structure of
+//   functions/src/lib/hmac_join_token.ts.
+//
+// FCM strategy:
+//   Per-token send loop (mirrors shop_deactivation_sweep.ts:159-192) rather
+//   than sendEachForMulticast — operator pools are small, stale-token errors
+//   are common, and per-token failure isolation lets the audit complete even
+//   when half the tokens are dead. Bonus: same pattern, no new dependency.
+//
+// Audit row shape (under /system/breach_alerts/history/{auto}):
+//   sentAt, violationCount, violations (capped at 100), shopIds, tokensSent,
+//   tokensFailed, executedByUid='system_breach_notifier'.
+// =============================================================================
+
+import * as admin from 'firebase-admin';
+import { logger } from 'firebase-functions/v2';
+
+const SYSTEM_UID = 'system_breach_notifier';
+const AUDIT_COLLECTION = 'system';
+const AUDIT_DOC_ID = 'breach_alerts';
+const AUDIT_HISTORY_SUBCOLLECTION = 'history';
+
+export interface AuditViolation {
+  shopId: string;
+  type: string;
+  subcollection?: string;
+  documentId?: string;
+  details?: string;
+}
+
+export interface BreachAlertResult {
+  tokensSent: number;
+  tokensFailed: number;
+  alertDocId: string;
+}
+
+/// Collect the de-duplicated set of operator FCM tokens across the affected
+/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
+/// Per-shop read failures are logged and skipped so one bad shop never blocks
+/// the alert.
+async function collectOperatorTokens(
+  db: admin.firestore.Firestore,
+  shopIds: string[],
+): Promise<string[]> {
+  const tokens = new Set<string>();
+  for (const shopId of shopIds) {
+    try {
+      const opsSnap = await db
+        .collection('shops')
+        .doc(shopId)
+        .collection('operators')
+        .get();
+      for (const opDoc of opsSnap.docs) {
+        const t = opDoc.data().fcmToken;
+        if (typeof t === 'string' && t.length > 0) {
+          tokens.add(t);
+        }
+      }
+    } catch (err) {
+      logger.warn('breach_notifier: failed to read operators for shop', {
+        shopId,
+        error: err instanceof Error ? err.message : String(err),
+      });
+    }
+  }
+  return Array.from(tokens);
+}
+
+async function sendToTokens(
+  tokens: string[],
+  notification: { title: string; body: string },
+  data: Record<string, string>,
+): Promise<{ sent: number; failed: number }> {
+  let sent = 0;
+  let failed = 0;
+  for (const token of tokens) {
+    try {
+      await admin.messaging().send({ token, notification, data });
+      sent++;
+    } catch (err) {
+      failed++;
+      logger.warn('breach_notifier: FCM send failed', {
+        error: err instanceof Error ? err.message : String(err),
+      });
+    }
+  }
+  return { sent, failed };
+}
+
+/// Sends a cross-tenant breach FCM page to all operators in the affected
+/// shops and writes an audit row. Audit-write failures are logged but do not
+/// throw — the caller (multi_tenant_audit) must complete its sweep.
+export async function sendBreachAlert(
+  violations: AuditViolation[],
+  shopIds: string[],
+): Promise<BreachAlertResult> {
+  const db = admin.firestore();
+  const sentAt = new Date();
+  const dedupedShopIds = Array.from(new Set(shopIds));
+
+  const tokens = await collectOperatorTokens(db, dedupedShopIds);
+
+  const notification = {
+    title: 'Yugma Dukaan: cross-tenant breach detected',
+    body: `${violations.length} violation${violations.length === 1 ? '' : 's'} flagged across ${dedupedShopIds.length} shop${dedupedShopIds.length === 1 ? '' : 's'}`,
+  };
+  const data: Record<string, string> = {
+    type: 'breach_alert',
+    date: sentAt.toISOString(),
+    violationCount: String(violations.length),
+  };
+
+  const { sent: tokensSent, failed: tokensFailed } = await sendToTokens(
+    tokens,
+    notification,
+    data,
+  );
+
+  if (tokens.length === 0) {
+    logger.warn(
+      'breach_notifier: no operator FCM tokens discovered — alert is audit-only',
+      { shopIds: dedupedShopIds, violationCount: violations.length },
+    );
+  }
+
+  let alertDocId = '';
+  try {
+    const alertRef = await db
+      .collection(AUDIT_COLLECTION)
+      .doc(AUDIT_DOC_ID)
+      .collection(AUDIT_HISTORY_SUBCOLLECTION)
+      .add({
+        sentAt: admin.firestore.Timestamp.fromDate(sentAt),
+        violationCount: violations.length,
+        violations: violations.slice(0, 100),
+        shopIds: dedupedShopIds,
+        tokensSent,
+        tokensFailed,
+        executedByUid: SYSTEM_UID,
+      });
+    alertDocId = alertRef.id;
+  } catch (err) {
+    logger.error('breach_notifier: failed to write audit row', {
+      error: err instanceof Error ? err.message : String(err),
+    });
+  }
+
+  return { tokensSent, tokensFailed, alertDocId };
+}
diff --git a/functions/src/multi_tenant_audit.ts b/functions/src/multi_tenant_audit.ts
index 6386a69..30b3f36 100644
--- a/functions/src/multi_tenant_audit.ts
+++ b/functions/src/multi_tenant_audit.ts
@@ -14,9 +14,25 @@ import * as admin from 'firebase-admin';
 import { onSchedule } from 'firebase-functions/v2/scheduler';
 import { logger } from 'firebase-functions/v2';
 
+import { sendBreachAlert, AuditViolation } from './lib/breach_notifier';
+
 /// Constants.
 const SYSTEM_UID = 'system_multi_tenant_audit';
 
+/// Threshold above which a breach auto-flips the kill-switch on every active
+/// shop. Mirrors kill_switch.ts:flipKillSwitchFlags() exactly — same flags,
+/// same per-shop subcollection path, but `updatedByUid` is system_multi_tenant_audit
+/// so operators can distinguish a breach-triggered freeze from a budget
+/// breach in the runtime flag's `updatedByUid` field.
+///
+/// 10 is one full screen of violations — anything beyond is a systemic
+/// failure (mass shopId mismatch, broken seed, malicious script). Single
+/// shop bugs sit at 1-2 and trip the FCM page only.
+const KILL_SWITCH_VIOLATION_THRESHOLD = 10;
+const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
+const RUNTIME_FLAGS_DOC_ID = 'runtime';
+const KILL_SWITCH_BATCH_SIZE = 500;
+
 /// Known subcollections to audit for shopId consistency.
 const AUDITABLE_SUBCOLLECTIONS = [
   'projects',
@@ -36,12 +52,9 @@ const SHOP_0_EXPECTED_FIELDS: Record<string, unknown> = {
   synthetic: true,
 };
 
-interface Violation {
-  shopId: string;
+interface Violation extends AuditViolation {
+  // Narrows AuditViolation.type to the specific failure modes this CF emits.
   type: 'shopId_mismatch' | 'shop_0_missing' | 'shop_0_mutated';
-  subcollection?: string;
-  documentId?: string;
-  details?: string;
 }
 
 export const multiTenantAudit = onSchedule(
@@ -167,6 +180,59 @@ export const multiTenantAudit = onSchedule(
         violationCount: violations.length,
         violations: violations.slice(0, 10),
       });
+
+      // ── A11 (drift §15.3.I): page operators on every breach ──
+      // For sentinel violations (shop_0_missing / shop_0_mutated), the shopId
+      // is 'shop_0' which is the synthetic sentinel — it has no operator docs.
+      // Route these to ALL real shops' operators so the page actually fires.
+      const violationShopIds = Array.from(new Set(violations.map((v) => v.shopId)));
+      const hasSentinelViolation = violationShopIds.includes('shop_0');
+      const realShopIds = shopsSnap.docs
+        .map((d) => d.id)
+        .filter((id) => id !== 'shop_0');
+      const affectedShopIds = hasSentinelViolation
+        ? realShopIds.length > 0
+          ? realShopIds
+          : violationShopIds // fallback if somehow no real shops yet
+        : violationShopIds;
+      try {
+        const result = await sendBreachAlert(violations, affectedShopIds);
+        logger.warn('multiTenantAudit: breach alert dispatched', {
+          violationCount: violations.length,
+          affectedShopCount: affectedShopIds.length,
+          tokensSent: result.tokensSent,
+          tokensFailed: result.tokensFailed,
+          alertDocId: result.alertDocId,
+        });
+      } catch (err) {
+        logger.error('multiTenantAudit: breach alert dispatch failed', {
+          error: err instanceof Error ? err.message : String(err),
+        });
+      }
+
+      // ── A11 part 2 (drift §15.3.I): auto kill-switch on systemic breach ──
+      // Above threshold = mass mismatch / runaway script / malicious actor.
+      // Flip firestoreWritesBlocked on every active shop so writes stop while
+      // multi_tenant_breach_response.md runbook is followed. Pattern mirrors
+      // kill_switch.ts:flipKillSwitchFlags() exactly — same flag doc, same
+      // batch chunking — but updatedByUid lets operators distinguish source.
+      if (violations.length > KILL_SWITCH_VIOLATION_THRESHOLD) {
+        try {
+          await flipKillSwitchOnBreach(db, shopsSnap.docs);
+          logger.error(
+            'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
+            {
+              violationCount: violations.length,
+              threshold: KILL_SWITCH_VIOLATION_THRESHOLD,
+              shopsFrozen: shopsSnap.size,
+            },
+          );
+        } catch (err) {
+          logger.error('multiTenantAudit: auto kill-switch flip failed', {
+            error: err instanceof Error ? err.message : String(err),
+          });
+        }
+      }
     } else {
       logger.info('multiTenantAudit: clean — no violations');
     }
@@ -177,3 +243,45 @@ export const multiTenantAudit = onSchedule(
     });
   },
 );
+
+/// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
+/// shop's /shops/{shopId}/featureFlags/runtime doc. Mirrors kill_switch.ts
+/// exactly except for `updatedByUid` (system_multi_tenant_audit instead of
+/// system_kill_switch) so operators can attribute the flip to the breach
+/// detector rather than a budget alert.
+async function flipKillSwitchOnBreach(
+  db: admin.firestore.Firestore,
+  shopDocs: admin.firestore.QueryDocumentSnapshot[],
+): Promise<void> {
+  if (shopDocs.length === 0) return;
+  const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
+  for (let i = 0; i < shopDocs.length; i += KILL_SWITCH_BATCH_SIZE) {
+    chunks.push(shopDocs.slice(i, i + KILL_SWITCH_BATCH_SIZE));
+  }
+  for (const chunk of chunks) {
+    const batch = db.batch();
+    for (const shopDoc of chunk) {
+      const flagsRef = shopDoc.ref
+        .collection(RUNTIME_FLAGS_SUBCOLLECTION)
+        .doc(RUNTIME_FLAGS_DOC_ID);
+      // Mirror the complete flag set from kill_switch.ts lines 250-254 so
+      // KillSwitchListener.isXBlocked / otpAtCommitEnabled / authProviderStrategy
+      // all reflect the freeze state. Without the full set, clients rebuild
+      // auth as Firebase (not upi_only) and OTP stays enabled.
+      batch.set(
+        flagsRef,
+        {
+          killSwitchActive: true,
+          cloudinaryUploadsBlocked: true,
+          firestoreWritesBlocked: true,
+          otpAtCommitEnabled: false,
+          authProviderStrategy: 'upi_only',
+          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
+          updatedByUid: SYSTEM_UID,
+        },
+        { merge: true },
+      );
+    }
+    await batch.commit();
+  }
+}
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/multi_tenant_audit.ts | Select-Object -First 260 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 594ms:
   1: // =============================================================================
   2: // multiTenantAudit â€” Sprint 5, R9 sentinel.
   3: //
   4: // Scheduled weekly on Sunday at 03:00 IST. For each shop, scans known
   5: // subcollections and verifies:
   6: //
   7: //   1. shopId field in subcollection documents matches the parent path segment
   8: //   2. shop_0 synthetic docs exist and are unmutated
   9: //
  10: // Violations are logged to /system/audit_results/{YYYY-MM-DD}.
  11: // =============================================================================
  12: 
  13: import * as admin from 'firebase-admin';
  14: import { onSchedule } from 'firebase-functions/v2/scheduler';
  15: import { logger } from 'firebase-functions/v2';
  16: 
  17: import { sendBreachAlert, AuditViolation } from './lib/breach_notifier';
  18: 
  19: /// Constants.
  20: const SYSTEM_UID = 'system_multi_tenant_audit';
  21: 
  22: /// Threshold above which a breach auto-flips the kill-switch on every active
  23: /// shop. Mirrors kill_switch.ts:flipKillSwitchFlags() exactly â€” same flags,
  24: /// same per-shop subcollection path, but `updatedByUid` is system_multi_tenant_audit
  25: /// so operators can distinguish a breach-triggered freeze from a budget
  26: /// breach in the runtime flag's `updatedByUid` field.
  27: ///
  28: /// 10 is one full screen of violations â€” anything beyond is a systemic
  29: /// failure (mass shopId mismatch, broken seed, malicious script). Single
  30: /// shop bugs sit at 1-2 and trip the FCM page only.
  31: const KILL_SWITCH_VIOLATION_THRESHOLD = 10;
  32: const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
  33: const RUNTIME_FLAGS_DOC_ID = 'runtime';
  34: const KILL_SWITCH_BATCH_SIZE = 500;
  35: 
  36: /// Known subcollections to audit for shopId consistency.
  37: const AUDITABLE_SUBCOLLECTIONS = [
  38:   'projects',
  39:   'udhaarLedger',
  40:   'inventory',
  41:   'customers',
  42:   'chatThreads',
  43:   'operators',
  44:   'voiceNotes',
  45:   'curatedShortlists',
  46:   'feedback',
  47: ];
  48: 
  49: /// Expected shape of the shop_0 synthetic sentinel document.
  50: const SHOP_0_EXPECTED_FIELDS: Record<string, unknown> = {
  51:   shopId: 'shop_0',
  52:   synthetic: true,
  53: };
  54: 
  55: interface Violation extends AuditViolation {
  56:   // Narrows AuditViolation.type to the specific failure modes this CF emits.
  57:   type: 'shopId_mismatch' | 'shop_0_missing' | 'shop_0_mutated';
  58: }
  59: 
  60: export const multiTenantAudit = onSchedule(
  61:   {
  62:     schedule: '0 3 * * 0',       // Sunday 03:00.
  63:     timeZone: 'Asia/Kolkata',
  64:     region: 'asia-south1',
  65:     memory: '256MiB',
  66:     timeoutSeconds: 60,
  67:     retryCount: 0,
  68:   },
  69:   async () => {
  70:     const db = admin.firestore();
  71: 
  72:     logger.info('multiTenantAudit: audit started');
  73: 
  74:     const violations: Violation[] = [];
  75: 
  76:     // Fetch all shops.
  77:     const shopsSnap = await db.collection('shops').get();
  78: 
  79:     if (shopsSnap.empty) {
  80:       logger.info('multiTenantAudit: no shops to audit');
  81:       return;
  82:     }
  83: 
  84:     for (const shopDoc of shopsSnap.docs) {
  85:       const shopId = shopDoc.id;
  86: 
  87:       // â”€â”€ Check 1: Verify shopId field in subcollection documents â”€â”€
  88:       for (const subcol of AUDITABLE_SUBCOLLECTIONS) {
  89:         try {
  90:           // Sample up to 100 docs per subcollection to stay within timeout.
  91:           const subSnap = await db
  92:             .collection('shops')
  93:             .doc(shopId)
  94:             .collection(subcol)
  95:             .limit(100)
  96:             .get();
  97: 
  98:           for (const subDoc of subSnap.docs) {
  99:             const data = subDoc.data();
 100:             if (data.shopId !== shopId) {
 101:               violations.push({
 102:                 shopId,
 103:                 type: 'shopId_mismatch',
 104:                 subcollection: subcol,
 105:                 documentId: subDoc.id,
 106:                 details: `Expected shopId '${shopId}', found '${data.shopId}'`,
 107:               });
 108:             }
 109:           }
 110:         } catch (err) {
 111:           logger.warn('Error auditing subcollection', {
 112:             shopId,
 113:             subcollection: subcol,
 114:             error: err instanceof Error ? err.message : String(err),
 115:           });
 116:         }
 117:       }
 118: 
 119:       // â”€â”€ Check 2: Verify shop_0 synthetic sentinel â”€â”€
 120:       try {
 121:         const shop0Ref = db.collection('shops').doc('shop_0');
 122:         const shop0Snap = await shop0Ref.get();
 123: 
 124:         if (!shop0Snap.exists) {
 125:           // Only log this once (when processing the first shop).
 126:           if (shopDoc === shopsSnap.docs[0]) {
 127:             violations.push({
 128:               shopId: 'shop_0',
 129:               type: 'shop_0_missing',
 130:               details: 'shop_0 synthetic document does not exist',
 131:             });
 132:           }
 133:         } else if (shopDoc === shopsSnap.docs[0]) {
 134:           // Verify expected fields on first pass only.
 135:           const data = shop0Snap.data() ?? {};
 136:           for (const [key, expectedVal] of Object.entries(
 137:             SHOP_0_EXPECTED_FIELDS,
 138:           )) {
 139:             if (data[key] !== expectedVal) {
 140:               violations.push({
 141:                 shopId: 'shop_0',
 142:                 type: 'shop_0_mutated',
 143:                 details: `Field '${key}': expected '${expectedVal}', found '${data[key]}'`,
 144:               });
 145:             }
 146:           }
 147:         }
 148:       } catch (err) {
 149:         logger.warn('Error checking shop_0 sentinel', {
 150:           error: err instanceof Error ? err.message : String(err),
 151:         });
 152:       }
 153:     }
 154: 
 155:     // â”€â”€ Write audit results â”€â”€
 156:     const today = new Date();
 157:     const dateKey = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
 158: 
 159:     try {
 160:       await db
 161:         .collection('system')
 162:         .doc('audit_results')
 163:         .collection(dateKey)
 164:         .doc('summary')
 165:         .set({
 166:           auditedAt: admin.firestore.FieldValue.serverTimestamp(),
 167:           shopsAudited: shopsSnap.size,
 168:           violationCount: violations.length,
 169:           violations: violations.slice(0, 100), // Cap stored violations.
 170:           executedByUid: SYSTEM_UID,
 171:         });
 172:     } catch (err) {
 173:       logger.error('Failed to write multi-tenant audit results', {
 174:         error: err instanceof Error ? err.message : String(err),
 175:       });
 176:     }
 177: 
 178:     if (violations.length > 0) {
 179:       logger.error('multiTenantAudit: violations found', {
 180:         violationCount: violations.length,
 181:         violations: violations.slice(0, 10),
 182:       });
 183: 
 184:       // â”€â”€ A11 (drift Â§15.3.I): page operators on every breach â”€â”€
 185:       // For sentinel violations (shop_0_missing / shop_0_mutated), the shopId
 186:       // is 'shop_0' which is the synthetic sentinel â€” it has no operator docs.
 187:       // Route these to ALL real shops' operators so the page actually fires.
 188:       const violationShopIds = Array.from(new Set(violations.map((v) => v.shopId)));
 189:       const hasSentinelViolation = violationShopIds.includes('shop_0');
 190:       const realShopIds = shopsSnap.docs
 191:         .map((d) => d.id)
 192:         .filter((id) => id !== 'shop_0');
 193:       const affectedShopIds = hasSentinelViolation
 194:         ? realShopIds.length > 0
 195:           ? realShopIds
 196:           : violationShopIds // fallback if somehow no real shops yet
 197:         : violationShopIds;
 198:       try {
 199:         const result = await sendBreachAlert(violations, affectedShopIds);
 200:         logger.warn('multiTenantAudit: breach alert dispatched', {
 201:           violationCount: violations.length,
 202:           affectedShopCount: affectedShopIds.length,
 203:           tokensSent: result.tokensSent,
 204:           tokensFailed: result.tokensFailed,
 205:           alertDocId: result.alertDocId,
 206:         });
 207:       } catch (err) {
 208:         logger.error('multiTenantAudit: breach alert dispatch failed', {
 209:           error: err instanceof Error ? err.message : String(err),
 210:         });
 211:       }
 212: 
 213:       // â”€â”€ A11 part 2 (drift Â§15.3.I): auto kill-switch on systemic breach â”€â”€
 214:       // Above threshold = mass mismatch / runaway script / malicious actor.
 215:       // Flip firestoreWritesBlocked on every active shop so writes stop while
 216:       // multi_tenant_breach_response.md runbook is followed. Pattern mirrors
 217:       // kill_switch.ts:flipKillSwitchFlags() exactly â€” same flag doc, same
 218:       // batch chunking â€” but updatedByUid lets operators distinguish source.
 219:       if (violations.length > KILL_SWITCH_VIOLATION_THRESHOLD) {
 220:         try {
 221:           await flipKillSwitchOnBreach(db, shopsSnap.docs);
 222:           logger.error(
 223:             'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
 224:             {
 225:               violationCount: violations.length,
 226:               threshold: KILL_SWITCH_VIOLATION_THRESHOLD,
 227:               shopsFrozen: shopsSnap.size,
 228:             },
 229:           );
 230:         } catch (err) {
 231:           logger.error('multiTenantAudit: auto kill-switch flip failed', {
 232:             error: err instanceof Error ? err.message : String(err),
 233:           });
 234:         }
 235:       }
 236:     } else {
 237:       logger.info('multiTenantAudit: clean â€” no violations');
 238:     }
 239: 
 240:     logger.info('multiTenantAudit: audit complete', {
 241:       shopsAudited: shopsSnap.size,
 242:       violationCount: violations.length,
 243:     });
 244:   },
 245: );
 246: 
 247: /// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
 248: /// shop's /shops/{shopId}/featureFlags/runtime doc. Mirrors kill_switch.ts
 249: /// exactly except for `updatedByUid` (system_multi_tenant_audit instead of
 250: /// system_kill_switch) so operators can attribute the flip to the breach
 251: /// detector rather than a budget alert.
 252: async function flipKillSwitchOnBreach(
 253:   db: admin.firestore.Firestore,
 254:   shopDocs: admin.firestore.QueryDocumentSnapshot[],
 255: ): Promise<void> {
 256:   if (shopDocs.length === 0) return;
 257:   const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
 258:   for (let i = 0; i < shopDocs.length; i += KILL_SWITCH_BATCH_SIZE) {
 259:     chunks.push(shopDocs.slice(i, i + KILL_SWITCH_BATCH_SIZE));
 260:   }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "fcmToken|operators" -n functions apps packages | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 533ms:
functions\test\provision_new_shop.test.ts:178:    // 3 batch.set calls: shop doc, theme doc, operators doc.
functions\test\provision_new_shop.test.ts:202:    // Verify operators doc shape (third call).
functions\test\breach_notifier.test.ts:9://   4. Per-shop operators read failure → logged warn, doesn't abort
functions\test\breach_notifier.test.ts:32:// Per-shop operators map: { shopId → [{ fcmToken? }] }. Tests assign before
functions\test\breach_notifier.test.ts:35:const operatorsByShop = new Map<string, Array<{ fcmToken?: string }>>();
functions\test\breach_notifier.test.ts:47:            if (sub === 'operators') {
functions\test\breach_notifier.test.ts:53:                  const ops = operatorsByShop.get(shopId) ?? [];
functions\test\breach_notifier.test.ts:96:  operatorsByShop.clear();
functions\test\breach_notifier.test.ts:111:    operatorsByShop.set('shop_1', [
functions\test\breach_notifier.test.ts:112:      { fcmToken: 'tok_alpha' },
functions\test\breach_notifier.test.ts:113:      { fcmToken: 'tok_beta' },
functions\test\breach_notifier.test.ts:115:    operatorsByShop.set('shop_2', [{ fcmToken: 'tok_gamma' }]);
functions\test\breach_notifier.test.ts:161:  test('de-duplicates shopIds before reading operators', async () => {
functions\test\breach_notifier.test.ts:162:    operatorsByShop.set('shop_1', [{ fcmToken: 'tok_alpha' }]);
functions\test\breach_notifier.test.ts:166:    // Only one FCM dispatched — no duplicate reads of shop_1's operators.
functions\test\breach_notifier.test.ts:172:  test('de-duplicates tokens that appear on multiple operators', async () => {
functions\test\breach_notifier.test.ts:173:    operatorsByShop.set('shop_1', [
functions\test\breach_notifier.test.ts:174:      { fcmToken: 'tok_shared' },
functions\test\breach_notifier.test.ts:175:      { fcmToken: 'tok_shared' },
functions\test\breach_notifier.test.ts:187:    operatorsByShop.set('shop_1', [{}]); // operator with no fcmToken field
functions\test\breach_notifier.test.ts:205:    operatorsByShop.set('shop_1', [
functions\test\breach_notifier.test.ts:206:      { fcmToken: 'tok_good' },
functions\test\breach_notifier.test.ts:207:      { fcmToken: 'tok_dead' },
functions\test\breach_notifier.test.ts:227:  test('per-shop operators read failure logged and skipped — other shops still processed', async () => {
functions\test\breach_notifier.test.ts:229:    operatorsByShop.set('shop_ok', [{ fcmToken: 'tok_ok' }]);
functions\test\breach_notifier.test.ts:237:      'breach_notifier: failed to read operators for shop',
functions\test\breach_notifier.test.ts:244:    operatorsByShop.set('shop_1', [{ fcmToken: 'tok' }]);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:6://      (so operators can confirm UPI / bank-transfer claims).
packages\lib_core\test\repositories\sprint3_repos_test.dart:69:    test('uses canonical shop-scoped path shops/{shopId}/operators', () async {
packages\lib_core\test\repositories\sprint3_repos_test.dart:85:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:96:    test('listAll returns all operators for the current shop', () async {
packages\lib_core\test\repositories\sprint3_repos_test.dart:137:          .collection('operators')
packages\lib_core\test\models\sprint3_models_test.dart:101:        reason: 'beta must not be able to manage operators',
functions\src\shop_deactivation_sweep.ts:33://     operators doc if present.
functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
functions\src\shop_deactivation_sweep.ts:146:    .collection('operators')
functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
functions\src\provision_new_shop.ts:16://   (c) /shops/{slug}/operators/{ownerUid}
functions\src\provision_new_shop.ts:129:    // (c) /shops/{slug}/operators/{ownerUid}
functions\src\provision_new_shop.ts:130:    batch.set(shopRef.collection('operators').doc(ownerUid), {
functions\src\multi_tenant_audit.ts:25:/// so operators can distinguish a breach-triggered freeze from a budget
functions\src\multi_tenant_audit.ts:43:  'operators',
functions\src\multi_tenant_audit.ts:184:      // ── A11 (drift §15.3.I): page operators on every breach ──
functions\src\multi_tenant_audit.ts:187:      // Route these to ALL real shops' operators so the page actually fires.
functions\src\multi_tenant_audit.ts:218:      // batch chunking — but updatedByUid lets operators distinguish source.
functions\src\multi_tenant_audit.ts:250:/// system_kill_switch) so operators can attribute the flip to the breach
functions\package-lock.json:365:    "node_modules/@babel/plugin-syntax-logical-assignment-operators": {
functions\package-lock.json:367:      "resolved": "https://registry.npmjs.org/@babel/plugin-syntax-logical-assignment-operators/-/plugin-syntax-logical-assignment-operators-7.10.4.tgz",
functions\package-lock.json:2572:        "@babel/plugin-syntax-logical-assignment-operators": "^7.10.4",
functions\src\kill_switch.ts:77:/// `updatedByUid` field so operators can distinguish automatic flips
functions\src\kill_switch.ts:86:///   - At ≥50% threshold: logs warning + (future) FCM notification to operators
functions\src\lib\breach_notifier.ts:49:/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
functions\src\lib\breach_notifier.ts:62:        .collection('operators')
functions\src\lib\breach_notifier.ts:65:        const t = opDoc.data().fcmToken;
functions\src\lib\breach_notifier.ts:71:      logger.warn('breach_notifier: failed to read operators for shop', {
functions\src\lib\breach_notifier.ts:101:/// Sends a cross-tenant breach FCM page to all operators in the affected
packages\lib_core\lib\src\repositories\operator_repo.dart:2:// OperatorRepo — read + write access to /shops/{shopId}/operators/{uid}.
packages\lib_core\lib\src\repositories\operator_repo.dart:52:      .collection('operators');
packages\lib_core\lib\src\repositories\operator_repo.dart:87:  /// List all operators for the current shop. Used by S4.12 Settings.
packages\lib_core\lib\src\repositories\operator_repo.dart:104:        'Failed to list operators: ${e.message ?? e.code}',
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:4:// AC #1: 4 sections — shop profile, branding, feature flags, operators
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:185:        _operatorsSection(shopId, strings),
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:362:  Widget _operatorsSection(String shopId, AppStrings strings) {
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:369:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:630:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:682:        .collection('operators')
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:96:  /// Edge case #2: two operators edit simultaneously → last write wins. This
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:254:  /// writes to Firestore `shops/{shopId}/operators/{uid}/today_tasks/{date}`.
packages\lib_core\lib\src\models\voice_note.dart:74:    /// render doesn't need a second read into the operators collection
packages\lib_core\lib\src\models\operator.dart:2:// Operator — Freezed model for /shops/{shopId}/operators/{uid}.
packages\lib_core\lib\src\models\operator.dart:9:// Scoped to `/shops/{shopId}/operators/{googleUid}`. The doc ID is the
packages\lib_core\lib\src\models\operator.dart:72:    /// Add / remove other operators (self-exclusion enforced at rule
packages\lib_core\lib\src\models\operator.dart:85:/// Firestore rules check `isGoogleSignedIn()` + `exists(operators/{uid})`

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/shop_deactivation_sweep.ts | Select-Object -Skip 120 -First 90 | ForEach-Object -Begin {$i=121} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 598ms:
 121:     // either has closedAt == null OR has no closedAt field at all (docs
 122:     // created before explicit null was set on creation). Both are "open".
 123:     // Firestore .where('closedAt', '==', null) would miss documents
 124:     // where the field is absent entirely, so we filter in-code instead.
 125:     if (openOnly && data.closedAt != null) {
 126:       continue;
 127:     }
 128:     const t = data.customerFcmToken;
 129:     if (typeof t === 'string' && t.length > 0) {
 130:       tokens.add(t);
 131:     }
 132:   }
 133:   return Array.from(tokens);
 134: }
 135: 
 136: /// Best-effort lookup of operator FCM tokens. Operator doc may carry
 137: /// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
 138: /// gap). Today this typically returns [].
 139: async function collectOperatorFcmTokens(
 140:   db: admin.firestore.Firestore,
 141:   shopId: string,
 142: ): Promise<string[]> {
 143:   const opsSnap = await db
 144:     .collection('shops')
 145:     .doc(shopId)
 146:     .collection('operators')
 147:     .get();
 148:   const tokens = new Set<string>();
 149:   for (const opDoc of opsSnap.docs) {
 150:     const t = opDoc.data().fcmToken;
 151:     if (typeof t === 'string' && t.length > 0) {
 152:       tokens.add(t);
 153:     }
 154:   }
 155:   return Array.from(tokens);
 156: }
 157: 
 158: /// Sends a bilingual FCM payload to a list of tokens. Returns the number of
 159: /// successful sends. Errors per-token are logged but do not abort the batch.
 160: async function sendBilingualFcm(
 161:   tokens: string[],
 162:   message: BilingualMessage,
 163:   context: { shopId: string; transition: string },
 164: ): Promise<number> {
 165:   if (tokens.length === 0) {
 166:     return 0;
 167:   }
 168:   let sent = 0;
 169:   for (const token of tokens) {
 170:     try {
 171:       await admin.messaging().send({
 172:         token,
 173:         notification: { title: message.title, body: message.body },
 174:         data: {
 175:           shopId: context.shopId,
 176:           transition: context.transition,
 177:         },
 178:       });
 179:       sent++;
 180:     } catch (err) {
 181:       // Stale tokens (registration-token-not-registered) are common when
 182:       // a customer reinstalls the app. Don't escalate; just count and
 183:       // continue.
 184:       logger.warn('Deactivation FCM send failed', {
 185:         shopId: context.shopId,
 186:         transition: context.transition,
 187:         error: err instanceof Error ? err.message : String(err),
 188:       });
 189:     }
 190:   }
 191:   return sent;
 192: }
 193: 
 194: export const shopDeactivationSweep = onSchedule(
 195:   {
 196:     schedule: '0 2 * * *',
 197:     timeZone: 'Asia/Kolkata',
 198:     region: 'asia-south1',
 199:     memory: '256MiB',
 200:     timeoutSeconds: 60,
 201:     retryCount: 0,
 202:   },
 203:   async () => {
 204:     const db = admin.firestore();
 205:     const now = Date.now();
 206: 
 207:     logger.info('shopDeactivationSweep: sweep started');
 208: 
 209:     let transitioned = 0;
 210:     let purged = 0;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/tsconfig.json; Get-Content functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 500ms:
{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "moduleResolution": "node",
    "lib": ["es2022"],
    "outDir": "lib",
    "rootDir": "src",
    "strict": true,
    "noImplicitAny": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "esModuleInterop": true,
    "forceConsistentCasingInFileNames": true,
    "skipLibCheck": true,
    "resolveJsonModule": true,
    "sourceMap": true,
    "declaration": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "lib", "test"]
}
{
  "name": "yugma-dukaan-functions",
  "version": "0.1.0",
  "description": "Yugma Dukaan Cloud Functions â€” TypeScript on Node 22 LTS. Per SAD v1.0.4 Â§7 inventory (8 functions total).",
  "private": true,
  "main": "lib/index.js",
  "engines": {
    "node": "22"
  },
  "scripts": {
    "lint": "eslint --ext .ts src test",
    "build": "tsc",
    "build:watch": "tsc --watch",
    "serve": "npm run build && firebase emulators:start --only functions",
    "shell": "npm run build && firebase functions:shell",
    "start": "npm run shell",
    "deploy": "firebase deploy --only functions",
    "logs": "firebase functions:log",
    "test": "jest"
  },
  "dependencies": {
    "firebase-admin": "^12.6.0",
    "firebase-functions": "^6.1.0"
  },
  "devDependencies": {
    "@eslint/js": "^9.39.4",
    "@types/jest": "^29.5.12",
    "@types/node": "^22.7.4",
    "@typescript-eslint/eslint-plugin": "^8.8.0",
    "@typescript-eslint/parser": "^8.8.0",
    "eslint": "^9.11.1",
    "eslint-plugin-import": "^2.30.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.2.5",
    "typescript": "^5.6.2"
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1985ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/seed_prod_catalog.ts tools/package.json package-lock.json tools/package-lock.json 2>$null' in C:\Alok\Business Projects\Almira-Project
2026-05-07T20:27:54.587684Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
diff --git a/tools/package.json b/tools/package.json
index ea1b546..7992ae6 100644
--- a/tools/package.json
+++ b/tools/package.json
@@ -8,6 +8,7 @@
     "build": "tsc",
     "seed:synthetic": "tsc && node dist/seed_synthetic_shop_0.js",
     "seed:flagship": "tsc && node dist/seed_flagship.js",
+    "seed-prod-catalog": "tsc && node dist/seed_prod_catalog.js",
     "test:rules": "tsc && jest --config jest.config.js",
     "lint": "eslint src --ext .ts"
   },
diff --git a/tools/src/seed_prod_catalog.ts b/tools/src/seed_prod_catalog.ts
new file mode 100644
index 0000000..a733966
--- /dev/null
+++ b/tools/src/seed_prod_catalog.ts
@@ -0,0 +1,525 @@
+// =============================================================================
+// seed_prod_catalog.ts
+//
+// Copies catalog collections from a source Firebase project (dev/staging) to
+// a destination project (staging/prod) for a specific shopId. Used to bring
+// production up to a populated catalog state before pilot launch (A6 gate).
+//
+// Collections copied (catalog-only — never PII collections):
+//   - inventory          (SKU records)
+//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
+//   - theme              (per-shop branding doc)
+//   - voiceNotes         (METADATA only — storagePath/durationMs; no audio)
+//   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
+//
+// SAFETY GATES:
+//   1. Defaults to DRY-RUN. Without --commit, writes go to /sandbox/{shopId}/
+//      not /shops/{shopId}/. Inspect the sandbox doc tree before promoting.
+//   2. PII scrubbing: any source doc with customerPhone/customerName/
+//      customerUid (non-system) or any field whose name matches /phone|email/
+//      or /uid/ with a non-system-shaped value is SKIPPED entirely (not
+//      surgically scrubbed — fail loud, not soft).
+//   3. On --commit, a synchronous audit row is written to
+//      /system/catalog_seed_log/runs/{seedId}. Read rules already cover
+//      /system/{docId}/{subcollection=**} (firestore.rules SEC006).
+//   4. Doc IDs are preserved; createdAt/updatedAt-class timestamps are
+//      reset to FieldValue.serverTimestamp() on the destination so timing
+//      reflects when prod actually received the row.
+//
+// Auth:
+//   - GOOGLE_APPLICATION_CREDENTIALS_SRC  : path to source-project SA JSON
+//   - GOOGLE_APPLICATION_CREDENTIALS_DEST : path to dest-project SA JSON
+//
+//   Two service-account keys are required (one per Firebase project) — a
+//   single SA cannot read dev and write prod unless granted IAM in both
+//   projects, which we deliberately do NOT do (blast-radius isolation per
+//   SAD §1 Truth #1).
+//
+// Project ID resolution from --src-env / --dest-env:
+//   dev      → yugma-dukaan-dev
+//   staging  → yugma-dukaan-staging
+//   prod     → yugma-dukaan-prod
+//
+// Usage (dry-run, default):
+//   GOOGLE_APPLICATION_CREDENTIALS_SRC=/tmp/sa-dev.json \
+//   GOOGLE_APPLICATION_CREDENTIALS_DEST=/tmp/sa-prod.json \
+//   npm run seed-prod-catalog -- \
+//     --src-env dev --dest-env prod --shop-id sunil-trading-company
+//
+// Usage (commit — only via .github/workflows/seed-prod-catalog.yml):
+//   ... npm run seed-prod-catalog -- ... --commit
+// =============================================================================
+
+import { App, cert, initializeApp as initializeAdminApp } from 'firebase-admin/app';
+import { FieldValue, Firestore, Timestamp, getFirestore } from 'firebase-admin/firestore';
+
+// -----------------------------------------------------------------------------
+// CLI args
+// -----------------------------------------------------------------------------
+
+type SrcEnv = 'dev' | 'staging';
+type DestEnv = 'prod' | 'staging';
+
+interface Args {
+  srcEnv: SrcEnv;
+  destEnv: DestEnv;
+  shopId: string;
+  commit: boolean;
+}
+
+function parseArgs(argv: readonly string[]): Args {
+  let srcEnv: string | undefined;
+  let destEnv: string | undefined;
+  let shopId: string | undefined;
+  let commit = false;
+
+  for (let i = 0; i < argv.length; i++) {
+    const a = argv[i];
+    const next = argv[i + 1];
+    switch (a) {
+      case '--src-env':
+        srcEnv = next;
+        i++;
+        break;
+      case '--dest-env':
+        destEnv = next;
+        i++;
+        break;
+      case '--shop-id':
+        shopId = next;
+        i++;
+        break;
+      case '--dry-run':
+        commit = false;
+        break;
+      case '--commit':
+        commit = true;
+        break;
+      default:
+        if (a.startsWith('--')) {
+          throw new Error(`Unknown argument: ${a}`);
+        }
+    }
+  }
+
+  if (srcEnv !== 'dev' && srcEnv !== 'staging') {
+    throw new Error(`--src-env must be 'dev' or 'staging' (got: ${srcEnv ?? '<missing>'})`);
+  }
+  if (destEnv !== 'prod' && destEnv !== 'staging') {
+    throw new Error(`--dest-env must be 'prod' or 'staging' (got: ${destEnv ?? '<missing>'})`);
+  }
+  if (!shopId) {
+    throw new Error('--shop-id is required');
+  }
+  return { srcEnv, destEnv, shopId, commit };
+}
+
+function projectIdFor(env: SrcEnv | DestEnv): string {
+  switch (env) {
+    case 'dev':
+      return 'yugma-dukaan-dev';
+    case 'staging':
+      return 'yugma-dukaan-staging';
+    case 'prod':
+      return 'yugma-dukaan-prod';
+  }
+}
+
+// -----------------------------------------------------------------------------
+// PII filter — fail-loud skip; do NOT surgically scrub
+// -----------------------------------------------------------------------------
+
+const FORBIDDEN_FIELD_NAMES = new Set([
+  'customerPhone',
+  'customerName',
+  'customerUid',
+  'customerEmail',
+  'customerId',
+]);
+
+// System-prefixed values we treat as non-PII (synthetic seed artifacts, SKU
+// IDs, operator UIDs, message/thread IDs, etc.)
+const SYSTEM_VALUE_PREFIXES = [
+  'op-shop-',
+  'system_',
+  'sku-',
+  'gh-',
+  'thread-',
+  'msg-',
+  'vn-',
+  'cust-1',
+  'cust-0',
+  'proj-',
+  'li-',
+  'fb-seed-',
+  'mem-',
+  'shop_',
+  'udh-',
+];
+
+const SYSTEM_EMAIL_DOMAIN_SUFFIXES = [
+  '@yugma-dukaan-test.local',
+  '@yugma-dukaan-dev.local',
+  '@yugmalabs.ai',
+];
+
+function isSystemValue(v: string): boolean {
+  if (!v || v === '') return true;
+  if (SYSTEM_EMAIL_DOMAIN_SUFFIXES.some((s) => v.endsWith(s))) return true;
+  if (SYSTEM_VALUE_PREFIXES.some((p) => v.startsWith(p))) return true;
+  return false;
+}
+
+interface SkipDecision {
+  skip: boolean;
+  reason: string;
+}
+
+// Fields that reference voice-note documents excluded from seeding.
+// When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
+// docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
+// references would dangle. Strip them from copied docs instead of skipping.
+// Replaced by the more granular VOICE_NOTE_REF_FIELDS_NULLABLE /
+// VOICE_NOTE_REF_FIELDS_REQUIRED_STRING split below (r10 fix).
+
+function checkValueForPii(k: string, v: unknown, path: string): SkipDecision {
+  // Key-name checks FIRST — before any recursion. A PII-named field is
+  // suspicious regardless of whether its value is a string, number, map, or
+  // array. If the key is PII-suspicious and the value is non-system, skip
+  // the entire doc immediately without descending into the value's children.
+  const keyLower = k.toLowerCase();
+
+  if (FORBIDDEN_FIELD_NAMES.has(k)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    // Non-string values under forbidden keys are always flagged.
+    if (typeof v !== 'string') return { skip: true, reason: `forbidden field '${path}' is non-string` };
+    return { skip: true, reason: `forbidden field '${path}' carries non-system value` };
+  }
+
+  // Phone key: skip if value is any non-system non-empty value (string/number/object).
+  if (/phone/.test(keyLower)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    if (typeof v === 'string') {
+      const digits = v.replace(/[\s\-\.\(\)]/g, '');
+      if (/^\+?\d{6,}$/.test(digits)) {
+        return { skip: true, reason: `phone-shaped value in field '${path}'` };
+      }
+    }
+    if (typeof v === 'number') {
+      return { skip: true, reason: `numeric phone value in field '${path}'` };
+    }
+    if (typeof v === 'object' && v !== null) {
+      return { skip: true, reason: `phone field '${path}' has object value — skipping conservatively` };
+    }
+  }
+
+  // Email key: skip conservatively for non-string compound values too.
+  if (/email/.test(keyLower)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    if (typeof v === 'string' && v.includes('@')) {
+      return { skip: true, reason: `email-shaped value in field '${path}'` };
+    }
+    if (typeof v === 'object' && v !== null) {
+      return { skip: true, reason: `email field '${path}' has object value — skipping conservatively` };
+    }
+  }
+
+  // After key checks, recurse into nested maps.
+  if (v !== null && typeof v === 'object' && !Array.isArray(v)) {
+    for (const [nk, nv] of Object.entries(v as Record<string, unknown>)) {
+      const result = checkValueForPii(nk, nv, `${path}.${nk}`);
+      if (result.skip) return result;
+    }
+    return { skip: false, reason: '' };
+  }
+  // Recurse into arrays.
+  if (Array.isArray(v)) {
+    for (let i = 0; i < v.length; i++) {
+      const result = checkValueForPii(`${k}[${i}]`, v[i], `${path}[${i}]`);
+      if (result.skip) return result;
+    }
+    return { skip: false, reason: '' };
+  }
+
+  // Below this point v is a string (primitives only — maps/arrays returned above).
+  if (typeof v !== 'string') return { skip: false, reason: '' };
+
+  // 'uid' substring check — but exclude catalog/SKU field names that contain
+  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
+  // The regex 'uid' matches 'sk*uid*' because lowercase('skuId') = 'skuid'.
+  const SAFE_UID_LOOKING_FIELDS = new Set([
+    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
+  ]);
+  if (/uid/.test(keyLower) && k !== 'shopId' && !SAFE_UID_LOOKING_FIELDS.has(k)) {
+    if (isSystemValue(v)) return { skip: false, reason: '' };
+    if (v.length >= 20) {
+      return { skip: true, reason: `firebase-auth-shaped uid in field '${path}'` };
+    }
+  }
+
+  return { skip: false, reason: '' };
+}
+
+function shouldSkipDoc(data: Record<string, unknown>): SkipDecision {
+  for (const [k, v] of Object.entries(data)) {
+    const result = checkValueForPii(k, v, k);
+    if (result.skip) return result;
+  }
+  return { skip: false, reason: '' };
+}
+
+// Fields that are voice-note refs but are REQUIRED by the Dart model with a
+// non-null type. Deleting them causes fromJson() to throw; replace with ''
+// (the "no voice note" sentinel) instead of omitting.
+const VOICE_NOTE_REF_FIELDS_NULLABLE = new Set([
+  'voiceNoteIds',      // List<String> — replace with []
+  'greetingVoiceNote', // String? — safe to omit
+]);
+const VOICE_NOTE_REF_FIELDS_REQUIRED_STRING = new Set([
+  'greetingVoiceNoteId', // String required in ShopThemeTokens.fromJson
+]);
+
+// Strip voice-note reference fields from a doc before writing to prod.
+// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
+// Required-String fields are replaced with '' instead of deleted so that
+// fromJson() doesn't throw on the seeded doc.
+function stripVoiceNoteRefs(data: Record<string, unknown>): Record<string, unknown> {
+  const out: Record<string, unknown> = {};
+  for (const [k, v] of Object.entries(data)) {
+    if (VOICE_NOTE_REF_FIELDS_NULLABLE.has(k)) continue; // omit
+    if (VOICE_NOTE_REF_FIELDS_REQUIRED_STRING.has(k)) {
+      out[k] = ''; // keep key, clear value — satisfies required String field
+    } else {
+      out[k] = v;
+    }
+  }
+  return out;
+}
+
+// -----------------------------------------------------------------------------
+// Timestamp normalization — destination tracks when *prod* received the row.
+// -----------------------------------------------------------------------------
+
+const TIMESTAMP_FIELDS_TO_NORMALIZE = new Set([
+  'createdAt',
+  'updatedAt',
+  'lastMessageAt',
+  'capturedAt',
+  'acknowledgedAt',
+  'committedAt',
+  'paidAt',
+]);
+
+function normalizeTimestamps(data: Record<string, unknown>): Record<string, unknown> {
+  const out: Record<string, unknown> = {};
+  for (const [k, v] of Object.entries(data)) {
+    if (TIMESTAMP_FIELDS_TO_NORMALIZE.has(k)) {
+      out[k] = FieldValue.serverTimestamp();
+    } else if (v instanceof Timestamp) {
+      out[k] = FieldValue.serverTimestamp();
+    } else {
+      out[k] = v;
+    }
+  }
+  return out;
+}
+
+// -----------------------------------------------------------------------------
+// Catalog collections (deliberately a closed list — adding a collection here
+// is a deliberate change that should be code-reviewed against the PII filter).
+// -----------------------------------------------------------------------------
+
+// voiceNotes excluded: docs carry attachmentType 'project'|'customer',
+// attachmentRefId, and optional transcripts — not catalog-safe for prod seeding.
+const CATALOG_COLLECTIONS: readonly string[] = [
+  'inventory',
+  'curatedShortlists',
+  'theme',
+  'golden_hour_photos',
+];
+
+// -----------------------------------------------------------------------------
+// Main
+// -----------------------------------------------------------------------------
+
+interface SeedSummary {
+  totalSeeded: number;
+  totalSkipped: number;
+  perCollection: Record<string, { seeded: number; skipped: number }>;
+}
+
+async function copyCollection(
+  srcDb: Firestore,
+  destDb: Firestore,
+  shopId: string,
+  collectionName: string,
+  destBasePath: string,
+): Promise<{ seeded: number; skipped: number }> {
+  const srcSnap = await srcDb
+    .collection('shops')
+    .doc(shopId)
+    .collection(collectionName)
+    .get();
+
+  console.log(`[${collectionName}] source has ${srcSnap.size} doc(s)`);
+
+  let seeded = 0;
+  let skipped = 0;
+  // Firestore batch limit is 500 writes — chunk if needed.
+  let batch = destDb.batch();
+  let pendingInBatch = 0;
+  const BATCH_LIMIT = 400;
+
+  for (const doc of srcSnap.docs) {
+    const data = doc.data();
+    const decision = shouldSkipDoc(data);
+    if (decision.skip) {
+      console.log(`  [SKIP] ${collectionName}/${doc.id} — ${decision.reason}`);
+      skipped++;
+      continue;
+    }
+    // Strip voice-note reference fields before normalizing — the referenced
+    // /voiceNotes docs are not seeded, so copying their IDs would produce
+    // dangling references that break catalog/landing voice-note lookups.
+    const stripped = stripVoiceNoteRefs(data);
+    const normalized = normalizeTimestamps(stripped);
+    // destBasePath is either /sandbox/{shopId} or /shops/{shopId}.
+    const destRef = destDb
+      .doc(destBasePath)
+      .collection(collectionName)
+      .doc(doc.id);
+    batch.set(destRef, normalized);
+    seeded++;
+    pendingInBatch++;
+    if (pendingInBatch >= BATCH_LIMIT) {
+      await batch.commit();
+      batch = destDb.batch();
+      pendingInBatch = 0;
+    }
+  }
+
+  if (pendingInBatch > 0) {
+    await batch.commit();
+  }
+  console.log(`[${collectionName}] seeded=${seeded} skipped=${skipped}`);
+  return { seeded, skipped };
+}
+
+async function main(): Promise<void> {
+  const args = parseArgs(process.argv.slice(2));
+
+  console.log('[seed-prod-catalog] Configuration:');
+  console.log(`  src-env  : ${args.srcEnv} (${projectIdFor(args.srcEnv)})`);
+  console.log(`  dest-env : ${args.destEnv} (${projectIdFor(args.destEnv)})`);
+  console.log(`  shop-id  : ${args.shopId}`);
+  console.log(`  mode     : ${args.commit ? 'COMMIT (writes /shops/)' : 'DRY-RUN (writes /sandbox/)'}`);
+  console.log('');
+
+  if (args.commit && args.destEnv === 'prod' && process.env.YUGMA_ALLOW_PROD_COMMIT !== '1') {
+    // Belt-and-braces: require an explicit env-var ack on top of --commit when
+    // dest is prod. The workflow sets YUGMA_ALLOW_PROD_COMMIT=1; locally it
+    // forces a deliberate two-flag ack.
+    throw new Error(
+      'Refusing to commit to prod without YUGMA_ALLOW_PROD_COMMIT=1. ' +
+        'This script is intended to be invoked via .github/workflows/seed-prod-catalog.yml.',
+    );
+  }
+
+  const srcCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_SRC;
+  const destCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_DEST;
+  if (!srcCredPath) {
+    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_SRC env var is required (path to source SA JSON)');
+  }
+  if (!destCredPath) {
+    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_DEST env var is required (path to dest SA JSON)');
+  }
+
+  const srcApp: App = initializeAdminApp(
+    {
+      credential: cert(srcCredPath),
+      projectId: projectIdFor(args.srcEnv),
+    },
+    'src',
+  );
+  const destApp: App = initializeAdminApp(
+    {
+      credential: cert(destCredPath),
+      projectId: projectIdFor(args.destEnv),
+    },
+    'dest',
+  );
+
+  const srcDb: Firestore = getFirestore(srcApp);
+  const destDb: Firestore = getFirestore(destApp);
+
+  const destBasePath = args.commit
+    ? `shops/${args.shopId}`
+    : `sandbox/${args.shopId}`;
+  console.log(`[seed-prod-catalog] destination base path: /${destBasePath}`);
+  console.log('');
+
+  const summary: SeedSummary = {
+    totalSeeded: 0,
+    totalSkipped: 0,
+    perCollection: {},
+  };
+
+  for (const coll of CATALOG_COLLECTIONS) {
+    const result = await copyCollection(srcDb, destDb, args.shopId, coll, destBasePath);
+    summary.perCollection[coll] = result;
+    summary.totalSeeded += result.seeded;
+    summary.totalSkipped += result.skipped;
+  }
+
+  console.log('');
+  console.log('[seed-prod-catalog] Summary:');
+  for (const [coll, counts] of Object.entries(summary.perCollection)) {
+    console.log(`  ${coll}: seeded=${counts.seeded} skipped=${counts.skipped}`);
+  }
+  console.log(`  TOTAL: seeded=${summary.totalSeeded} skipped=${summary.totalSkipped}`);
+  console.log('');
+
+  // Guard: refuse to write an audit row if nothing was actually seeded.
+  // A zero-doc result most likely means the source shop ID is wrong or the
+  // source catalog is empty — fail loudly before the commit step so the
+  // workflow surface is red, not a silent green no-op.
+  if (args.commit && summary.totalSeeded === 0) {
+    throw new Error(
+      `[seed-prod-catalog] ABORT: 0 docs seeded from source shop '${args.shopId}' ` +
+        `on ${args.srcEnv}. Source catalog may be empty or the shop ID may be ` +
+        `incorrect. Run in dry-run mode first to verify the source data exists.`,
+    );
+  }
+
+  if (args.commit) {
+    const seedId = `${Date.now()}_${args.shopId}`;
+    await destDb
+      .collection('system')
+      .doc('catalog_seed_log')
+      .collection('runs')
+      .doc(seedId)
+      .set({
+        seedId,
+        shopId: args.shopId,
+        srcEnv: args.srcEnv,
+        destEnv: args.destEnv,
+        srcProjectId: projectIdFor(args.srcEnv),
+        destProjectId: projectIdFor(args.destEnv),
+        docsSeeded: summary.totalSeeded,
+        docsSkipped: summary.totalSkipped,
+        perCollection: summary.perCollection,
+        seededByUid: 'system_catalog_seeder',
+        seededAt: FieldValue.serverTimestamp(),
+      });
+    console.log(`[seed-prod-catalog] audit log: /system/catalog_seed_log/runs/${seedId}`);
+  } else {
+    console.log('[seed-prod-catalog] (dry-run — no audit log written; inspect /sandbox/ tree)');
+  }
+
+  console.log('[seed-prod-catalog] DONE');
+}
+
+main().catch((err: unknown) => {
+  console.error('[seed-prod-catalog] FAILED:', err);
+  process.exit(1);
+});

 exited 1 in 379ms:
diff --git a/tools/package.json b/tools/package.json
index ea1b546..7992ae6 100644
--- a/tools/package.json
+++ b/tools/package.json
@@ -8,6 +8,7 @@
     "build": "tsc",
     "seed:synthetic": "tsc && node dist/seed_synthetic_shop_0.js",
     "seed:flagship": "tsc && node dist/seed_flagship.js",
+    "seed-prod-catalog": "tsc && node dist/seed_prod_catalog.js",
     "test:rules": "tsc && jest --config jest.config.js",
     "lint": "eslint src --ext .ts"
   },
diff --git a/tools/src/seed_prod_catalog.ts b/tools/src/seed_prod_catalog.ts
new file mode 100644
index 0000000..a733966
--- /dev/null
+++ b/tools/src/seed_prod_catalog.ts
@@ -0,0 +1,525 @@
+// =============================================================================
+// seed_prod_catalog.ts
+//
+// Copies catalog collections from a source Firebase project (dev/staging) to
+// a destination project (staging/prod) for a specific shopId. Used to bring
+// production up to a populated catalog state before pilot launch (A6 gate).
+//
+// Collections copied (catalog-only — never PII collections):
+//   - inventory          (SKU records)
+//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
+//   - theme              (per-shop branding doc)
+//   - voiceNotes         (METADATA only — storagePath/durationMs; no audio)
+//   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
+//
+// SAFETY GATES:
+//   1. Defaults to DRY-RUN. Without --commit, writes go to /sandbox/{shopId}/
+//      not /shops/{shopId}/. Inspect the sandbox doc tree before promoting.
+//   2. PII scrubbing: any source doc with customerPhone/customerName/
+//      customerUid (non-system) or any field whose name matches /phone|email/
+//      or /uid/ with a non-system-shaped value is SKIPPED entirely (not
+//      surgically scrubbed — fail loud, not soft).
+//   3. On --commit, a synchronous audit row is written to
+//      /system/catalog_seed_log/runs/{seedId}. Read rules already cover
+//      /system/{docId}/{subcollection=**} (firestore.rules SEC006).
+//   4. Doc IDs are preserved; createdAt/updatedAt-class timestamps are
+//      reset to FieldValue.serverTimestamp() on the destination so timing
+//      reflects when prod actually received the row.
+//
+// Auth:
+//   - GOOGLE_APPLICATION_CREDENTIALS_SRC  : path to source-project SA JSON
+//   - GOOGLE_APPLICATION_CREDENTIALS_DEST : path to dest-project SA JSON
+//
+//   Two service-account keys are required (one per Firebase project) — a
+//   single SA cannot read dev and write prod unless granted IAM in both
+//   projects, which we deliberately do NOT do (blast-radius isolation per
+//   SAD §1 Truth #1).
+//
+// Project ID resolution from --src-env / --dest-env:
+//   dev      → yugma-dukaan-dev
+//   staging  → yugma-dukaan-staging
+//   prod     → yugma-dukaan-prod
+//
+// Usage (dry-run, default):
+//   GOOGLE_APPLICATION_CREDENTIALS_SRC=/tmp/sa-dev.json \
+//   GOOGLE_APPLICATION_CREDENTIALS_DEST=/tmp/sa-prod.json \
+//   npm run seed-prod-catalog -- \
+//     --src-env dev --dest-env prod --shop-id sunil-trading-company
+//
+// Usage (commit — only via .github/workflows/seed-prod-catalog.yml):
+//   ... npm run seed-prod-catalog -- ... --commit
+// =============================================================================
+
+import { App, cert, initializeApp as initializeAdminApp } from 'firebase-admin/app';
+import { FieldValue, Firestore, Timestamp, getFirestore } from 'firebase-admin/firestore';
+
+// -----------------------------------------------------------------------------
+// CLI args
+// -----------------------------------------------------------------------------
+
+type SrcEnv = 'dev' | 'staging';
+type DestEnv = 'prod' | 'staging';
+
+interface Args {
+  srcEnv: SrcEnv;
+  destEnv: DestEnv;
+  shopId: string;
+  commit: boolean;
+}
+
+function parseArgs(argv: readonly string[]): Args {
+  let srcEnv: string | undefined;
+  let destEnv: string | undefined;
+  let shopId: string | undefined;
+  let commit = false;
+
+  for (let i = 0; i < argv.length; i++) {
+    const a = argv[i];
+    const next = argv[i + 1];
+    switch (a) {
+      case '--src-env':
+        srcEnv = next;
+        i++;
+        break;
+      case '--dest-env':
+        destEnv = next;
+        i++;
+        break;
+      case '--shop-id':
+        shopId = next;
+        i++;
+        break;
+      case '--dry-run':
+        commit = false;
+        break;
+      case '--commit':
+        commit = true;
+        break;
+      default:
+        if (a.startsWith('--')) {
+          throw new Error(`Unknown argument: ${a}`);
+        }
+    }
+  }
+
+  if (srcEnv !== 'dev' && srcEnv !== 'staging') {
+    throw new Error(`--src-env must be 'dev' or 'staging' (got: ${srcEnv ?? '<missing>'})`);
+  }
+  if (destEnv !== 'prod' && destEnv !== 'staging') {
+    throw new Error(`--dest-env must be 'prod' or 'staging' (got: ${destEnv ?? '<missing>'})`);
+  }
+  if (!shopId) {
+    throw new Error('--shop-id is required');
+  }
+  return { srcEnv, destEnv, shopId, commit };
+}
+
+function projectIdFor(env: SrcEnv | DestEnv): string {
+  switch (env) {
+    case 'dev':
+      return 'yugma-dukaan-dev';
+    case 'staging':
+      return 'yugma-dukaan-staging';
+    case 'prod':
+      return 'yugma-dukaan-prod';
+  }
+}
+
+// -----------------------------------------------------------------------------
+// PII filter — fail-loud skip; do NOT surgically scrub
+// -----------------------------------------------------------------------------
+
+const FORBIDDEN_FIELD_NAMES = new Set([
+  'customerPhone',
+  'customerName',
+  'customerUid',
+  'customerEmail',
+  'customerId',
+]);
+
+// System-prefixed values we treat as non-PII (synthetic seed artifacts, SKU
+// IDs, operator UIDs, message/thread IDs, etc.)
+const SYSTEM_VALUE_PREFIXES = [
+  'op-shop-',
+  'system_',
+  'sku-',
+  'gh-',
+  'thread-',
+  'msg-',
+  'vn-',
+  'cust-1',
+  'cust-0',
+  'proj-',
+  'li-',
+  'fb-seed-',
+  'mem-',
+  'shop_',
+  'udh-',
+];
+
+const SYSTEM_EMAIL_DOMAIN_SUFFIXES = [
+  '@yugma-dukaan-test.local',
+  '@yugma-dukaan-dev.local',
+  '@yugmalabs.ai',
+];
+
+function isSystemValue(v: string): boolean {
+  if (!v || v === '') return true;
+  if (SYSTEM_EMAIL_DOMAIN_SUFFIXES.some((s) => v.endsWith(s))) return true;
+  if (SYSTEM_VALUE_PREFIXES.some((p) => v.startsWith(p))) return true;
+  return false;
+}
+
+interface SkipDecision {
+  skip: boolean;
+  reason: string;
+}
+
+// Fields that reference voice-note documents excluded from seeding.
+// When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
+// docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
+// references would dangle. Strip them from copied docs instead of skipping.
+// Replaced by the more granular VOICE_NOTE_REF_FIELDS_NULLABLE /
+// VOICE_NOTE_REF_FIELDS_REQUIRED_STRING split below (r10 fix).
+
+function checkValueForPii(k: string, v: unknown, path: string): SkipDecision {
+  // Key-name checks FIRST — before any recursion. A PII-named field is
+  // suspicious regardless of whether its value is a string, number, map, or
+  // array. If the key is PII-suspicious and the value is non-system, skip
+  // the entire doc immediately without descending into the value's children.
+  const keyLower = k.toLowerCase();
+
+  if (FORBIDDEN_FIELD_NAMES.has(k)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    // Non-string values under forbidden keys are always flagged.
+    if (typeof v !== 'string') return { skip: true, reason: `forbidden field '${path}' is non-string` };
+    return { skip: true, reason: `forbidden field '${path}' carries non-system value` };
+  }
+
+  // Phone key: skip if value is any non-system non-empty value (string/number/object).
+  if (/phone/.test(keyLower)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    if (typeof v === 'string') {
+      const digits = v.replace(/[\s\-\.\(\)]/g, '');
+      if (/^\+?\d{6,}$/.test(digits)) {
+        return { skip: true, reason: `phone-shaped value in field '${path}'` };
+      }
+    }
+    if (typeof v === 'number') {
+      return { skip: true, reason: `numeric phone value in field '${path}'` };
+    }
+    if (typeof v === 'object' && v !== null) {
+      return { skip: true, reason: `phone field '${path}' has object value — skipping conservatively` };
+    }
+  }
+
+  // Email key: skip conservatively for non-string compound values too.
+  if (/email/.test(keyLower)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    if (typeof v === 'string' && v.includes('@')) {
+      return { skip: true, reason: `email-shaped value in field '${path}'` };
+    }
+    if (typeof v === 'object' && v !== null) {
+      return { skip: true, reason: `email field '${path}' has object value — skipping conservatively` };
+    }
+  }
+
+  // After key checks, recurse into nested maps.
+  if (v !== null && typeof v === 'object' && !Array.isArray(v)) {
+    for (const [nk, nv] of Object.entries(v as Record<string, unknown>)) {
+      const result = checkValueForPii(nk, nv, `${path}.${nk}`);
+      if (result.skip) return result;
+    }
+    return { skip: false, reason: '' };
+  }
+  // Recurse into arrays.
+  if (Array.isArray(v)) {
+    for (let i = 0; i < v.length; i++) {
+      const result = checkValueForPii(`${k}[${i}]`, v[i], `${path}[${i}]`);
+      if (result.skip) return result;
+    }
+    return { skip: false, reason: '' };
+  }
+
+  // Below this point v is a string (primitives only — maps/arrays returned above).
+  if (typeof v !== 'string') return { skip: false, reason: '' };
+
+  // 'uid' substring check — but exclude catalog/SKU field names that contain
+  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
+  // The regex 'uid' matches 'sk*uid*' because lowercase('skuId') = 'skuid'.
+  const SAFE_UID_LOOKING_FIELDS = new Set([
+    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
+  ]);
+  if (/uid/.test(keyLower) && k !== 'shopId' && !SAFE_UID_LOOKING_FIELDS.has(k)) {
+    if (isSystemValue(v)) return { skip: false, reason: '' };
+    if (v.length >= 20) {
+      return { skip: true, reason: `firebase-auth-shaped uid in field '${path}'` };
+    }
+  }
+
+  return { skip: false, reason: '' };
+}
+
+function shouldSkipDoc(data: Record<string, unknown>): SkipDecision {
+  for (const [k, v] of Object.entries(data)) {
+    const result = checkValueForPii(k, v, k);
+    if (result.skip) return result;
+  }
+  return { skip: false, reason: '' };
+}
+
+// Fields that are voice-note refs but are REQUIRED by the Dart model with a
+// non-null type. Deleting them causes fromJson() to throw; replace with ''
+// (the "no voice note" sentinel) instead of omitting.
+const VOICE_NOTE_REF_FIELDS_NULLABLE = new Set([
+  'voiceNoteIds',      // List<String> — replace with []
+  'greetingVoiceNote', // String? — safe to omit
+]);
+const VOICE_NOTE_REF_FIELDS_REQUIRED_STRING = new Set([
+  'greetingVoiceNoteId', // String required in ShopThemeTokens.fromJson
+]);
+
+// Strip voice-note reference fields from a doc before writing to prod.
+// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
+// Required-String fields are replaced with '' instead of deleted so that
+// fromJson() doesn't throw on the seeded doc.
+function stripVoiceNoteRefs(data: Record<string, unknown>): Record<string, unknown> {
+  const out: Record<string, unknown> = {};
+  for (const [k, v] of Object.entries(data)) {
+    if (VOICE_NOTE_REF_FIELDS_NULLABLE.has(k)) continue; // omit
+    if (VOICE_NOTE_REF_FIELDS_REQUIRED_STRING.has(k)) {
+      out[k] = ''; // keep key, clear value — satisfies required String field
+    } else {
+      out[k] = v;
+    }
+  }
+  return out;
+}
+
+// -----------------------------------------------------------------------------
+// Timestamp normalization — destination tracks when *prod* received the row.
+// -----------------------------------------------------------------------------
+
+const TIMESTAMP_FIELDS_TO_NORMALIZE = new Set([
+  'createdAt',
+  'updatedAt',
+  'lastMessageAt',
+  'capturedAt',
+  'acknowledgedAt',
+  'committedAt',
+  'paidAt',
+]);
+
+function normalizeTimestamps(data: Record<string, unknown>): Record<string, unknown> {
+  const out: Record<string, unknown> = {};
+  for (const [k, v] of Object.entries(data)) {
+    if (TIMESTAMP_FIELDS_TO_NORMALIZE.has(k)) {
+      out[k] = FieldValue.serverTimestamp();
+    } else if (v instanceof Timestamp) {
+      out[k] = FieldValue.serverTimestamp();
+    } else {
+      out[k] = v;
+    }
+  }
+  return out;
+}
+
+// -----------------------------------------------------------------------------
+// Catalog collections (deliberately a closed list — adding a collection here
+// is a deliberate change that should be code-reviewed against the PII filter).
+// -----------------------------------------------------------------------------
+
+// voiceNotes excluded: docs carry attachmentType 'project'|'customer',
+// attachmentRefId, and optional transcripts — not catalog-safe for prod seeding.
+const CATALOG_COLLECTIONS: readonly string[] = [
+  'inventory',
+  'curatedShortlists',
+  'theme',
+  'golden_hour_photos',
+];
+
+// -----------------------------------------------------------------------------
+// Main
+// -----------------------------------------------------------------------------
+
+interface SeedSummary {
+  totalSeeded: number;
+  totalSkipped: number;
+  perCollection: Record<string, { seeded: number; skipped: number }>;
+}
+
+async function copyCollection(
+  srcDb: Firestore,
+  destDb: Firestore,
+  shopId: string,
+  collectionName: string,
+  destBasePath: string,
+): Promise<{ seeded: number; skipped: number }> {
+  const srcSnap = await srcDb
+    .collection('shops')
+    .doc(shopId)
+    .collection(collectionName)
+    .get();
+
+  console.log(`[${collectionName}] source has ${srcSnap.size} doc(s)`);
+
+  let seeded = 0;
+  let skipped = 0;
+  // Firestore batch limit is 500 writes — chunk if needed.
+  let batch = destDb.batch();
+  let pendingInBatch = 0;
+  const BATCH_LIMIT = 400;
+
+  for (const doc of srcSnap.docs) {
+    const data = doc.data();
+    const decision = shouldSkipDoc(data);
+    if (decision.skip) {
+      console.log(`  [SKIP] ${collectionName}/${doc.id} — ${decision.reason}`);
+      skipped++;
+      continue;
+    }
+    // Strip voice-note reference fields before normalizing — the referenced
+    // /voiceNotes docs are not seeded, so copying their IDs would produce
+    // dangling references that break catalog/landing voice-note lookups.
+    const stripped = stripVoiceNoteRefs(data);
+    const normalized = normalizeTimestamps(stripped);
+    // destBasePath is either /sandbox/{shopId} or /shops/{shopId}.
+    const destRef = destDb
+      .doc(destBasePath)
+      .collection(collectionName)
+      .doc(doc.id);
+    batch.set(destRef, normalized);
+    seeded++;
+    pendingInBatch++;
+    if (pendingInBatch >= BATCH_LIMIT) {
+      await batch.commit();
+      batch = destDb.batch();
+      pendingInBatch = 0;
+    }
+  }
+
+  if (pendingInBatch > 0) {
+    await batch.commit();
+  }
+  console.log(`[${collectionName}] seeded=${seeded} skipped=${skipped}`);
+  return { seeded, skipped };
+}
+
+async function main(): Promise<void> {
+  const args = parseArgs(process.argv.slice(2));
+
+  console.log('[seed-prod-catalog] Configuration:');
+  console.log(`  src-env  : ${args.srcEnv} (${projectIdFor(args.srcEnv)})`);
+  console.log(`  dest-env : ${args.destEnv} (${projectIdFor(args.destEnv)})`);
+  console.log(`  shop-id  : ${args.shopId}`);
+  console.log(`  mode     : ${args.commit ? 'COMMIT (writes /shops/)' : 'DRY-RUN (writes /sandbox/)'}`);
+  console.log('');
+
+  if (args.commit && args.destEnv === 'prod' && process.env.YUGMA_ALLOW_PROD_COMMIT !== '1') {
+    // Belt-and-braces: require an explicit env-var ack on top of --commit when
+    // dest is prod. The workflow sets YUGMA_ALLOW_PROD_COMMIT=1; locally it
+    // forces a deliberate two-flag ack.
+    throw new Error(
+      'Refusing to commit to prod without YUGMA_ALLOW_PROD_COMMIT=1. ' +
+        'This script is intended to be invoked via .github/workflows/seed-prod-catalog.yml.',
+    );
+  }
+
+  const srcCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_SRC;
+  const destCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_DEST;
+  if (!srcCredPath) {
+    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_SRC env var is required (path to source SA JSON)');
+  }
+  if (!destCredPath) {
+    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_DEST env var is required (path to dest SA JSON)');
+  }
+
+  const srcApp: App = initializeAdminApp(
+    {
+      credential: cert(srcCredPath),
+      projectId: projectIdFor(args.srcEnv),
+    },
+    'src',
+  );
+  const destApp: App = initializeAdminApp(
+    {
+      credential: cert(destCredPath),
+      projectId: projectIdFor(args.destEnv),
+    },
+    'dest',
+  );
+
+  const srcDb: Firestore = getFirestore(srcApp);
+  const destDb: Firestore = getFirestore(destApp);
+
+  const destBasePath = args.commit
+    ? `shops/${args.shopId}`
+    : `sandbox/${args.shopId}`;
+  console.log(`[seed-prod-catalog] destination base path: /${destBasePath}`);
+  console.log('');
+
+  const summary: SeedSummary = {
+    totalSeeded: 0,
+    totalSkipped: 0,
+    perCollection: {},
+  };
+
+  for (const coll of CATALOG_COLLECTIONS) {
+    const result = await copyCollection(srcDb, destDb, args.shopId, coll, destBasePath);
+    summary.perCollection[coll] = result;
+    summary.totalSeeded += result.seeded;
+    summary.totalSkipped += result.skipped;
+  }
+
+  console.log('');
+  console.log('[seed-prod-catalog] Summary:');
+  for (const [coll, counts] of Object.entries(summary.perCollection)) {
+    console.log(`  ${coll}: seeded=${counts.seeded} skipped=${counts.skipped}`);
+  }
+  console.log(`  TOTAL: seeded=${summary.totalSeeded} skipped=${summary.totalSkipped}`);
+  console.log('');
+
+  // Guard: refuse to write an audit row if nothing was actually seeded.
+  // A zero-doc result most likely means the source shop ID is wrong or the
+  // source catalog is empty — fail loudly before the commit step so the
+  // workflow surface is red, not a silent green no-op.
+  if (args.commit && summary.totalSeeded === 0) {
+    throw new Error(
+      `[seed-prod-catalog] ABORT: 0 docs seeded from source shop '${args.shopId}' ` +
+        `on ${args.srcEnv}. Source catalog may be empty or the shop ID may be ` +
+        `incorrect. Run in dry-run mode first to verify the source data exists.`,
+    );
+  }
+
+  if (args.commit) {
+    const seedId = `${Date.now()}_${args.shopId}`;
+    await destDb
+      .collection('system')
+      .doc('catalog_seed_log')
+      .collection('runs')
+      .doc(seedId)
+      .set({
+        seedId,
+        shopId: args.shopId,
+        srcEnv: args.srcEnv,
+        destEnv: args.destEnv,
+        srcProjectId: projectIdFor(args.srcEnv),
+        destProjectId: projectIdFor(args.destEnv),
+        docsSeeded: summary.totalSeeded,
+        docsSkipped: summary.totalSkipped,
+        perCollection: summary.perCollection,
+        seededByUid: 'system_catalog_seeder',
+        seededAt: FieldValue.serverTimestamp(),
+      });
+    console.log(`[seed-prod-catalog] audit log: /system/catalog_seed_log/runs/${seedId}`);
+  } else {
+    console.log('[seed-prod-catalog] (dry-run — no audit log written; inspect /sandbox/ tree)');
+  }
+
+  console.log('[seed-prod-catalog] DONE');
+}
+
+main().catch((err: unknown) => {
+  console.error('[seed-prod-catalog] FAILED:', err);
+  process.exit(1);
+});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/shopkeeper_app/pubspec.yaml packages/lib_core/lib/src/invoice/invoice_template.dart packages/lib_core/lib/src/theme/yugma_theme_extension.dart packages/lib_core/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 401ms:
diff --git a/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml b/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
index 4f54482..0c032ba 100644
--- a/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
+++ b/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
@@ -1,6 +1,6 @@
 <manifest xmlns:android="http://schemas.android.com/apk/res/android">
     <application
-        android:label="shopkeeper_app"
+        android:label="Yugma Dukaan Ops"
         android:name="${applicationName}"
         android:icon="@mipmap/ic_launcher">
         <activity
diff --git a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
index 9ff6def..91fd62a 100644
--- a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
+++ b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
@@ -16,9 +16,14 @@ import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:image_picker/image_picker.dart';
 import 'package:lib_core/lib_core.dart';
+import 'package:url_launcher/url_launcher.dart';
 
 import '../auth/auth_controller.dart';
 
+// A5 / DPDP: privacy + terms URLs hosted on the marketing site.
+const String _kPrivacyUrl = 'https://sunil-trading-company.yugmalabs.ai/privacy';
+const String _kTermsUrl = 'https://sunil-trading-company.yugmalabs.ai/terms';
+
 /// S4.12 — Settings screen (bhaiya only).
 class SettingsScreen extends ConsumerStatefulWidget {
   const SettingsScreen({super.key});
@@ -222,10 +227,42 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
           ),
         ),
         const SizedBox(height: YugmaSpacing.s8),
+
+        // ---- A5 / DPDP: Legal section (always last) ----
+        // Strings inlined per A5 brief — LocaleResolver sweep handled by B24.
+        _sectionHeader('कानूनी जानकारी'),
+        const SizedBox(height: YugmaSpacing.s2),
+        _actionTile(
+          icon: Icons.privacy_tip_outlined,
+          label: 'गोपनीयता नीति',
+          onTap: () => _openExternalUrl(_kPrivacyUrl),
+        ),
+        const SizedBox(height: YugmaSpacing.s2),
+        _actionTile(
+          icon: Icons.description_outlined,
+          label: 'उपयोग की शर्तें',
+          onTap: () => _openExternalUrl(_kTermsUrl),
+        ),
+        const SizedBox(height: YugmaSpacing.s8),
       ],
     );
   }
 
+  /// Open a marketing-site URL in the system browser. Failures surface
+  /// quietly via a snackbar so the operator does not see an unhandled
+  /// exception on devices without a default browser.
+  Future<void> _openExternalUrl(String url) async {
+    final uri = Uri.parse(url);
+    // Use launchUrl directly for known HTTPS links — canLaunchUrl returns false
+    // on Android 11+ without an explicit ACTION_VIEW https query in the manifest.
+    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
+    if (!ok && mounted) {
+      ScaffoldMessenger.of(context).showSnackBar(
+        const SnackBar(content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
+      );
+    }
+  }
+
   Widget _sectionHeader(String title) {
     return Text(
       title,
diff --git a/apps/shopkeeper_app/pubspec.yaml b/apps/shopkeeper_app/pubspec.yaml
index 757648c..44c190f 100644
--- a/apps/shopkeeper_app/pubspec.yaml
+++ b/apps/shopkeeper_app/pubspec.yaml
@@ -47,6 +47,9 @@ dependencies:
   # ---- Localization ----
   intl: ^0.20.2
 
+  # ---- Privacy + Terms link launcher (A5 / DPDP) ----
+  url_launcher: ^6.3.1
+
 dev_dependencies:
   flutter_test:
     sdk: flutter
@@ -62,6 +65,9 @@ dev_dependencies:
 
 flutter:
   uses-material-design: true
+  # Constraint 4 fonts are declared in `packages/lib_core/pubspec.yaml` and
+  # auto-bundled via the lib_core dependency. See customer_app/pubspec.yaml
+  # for usage notes.
 
 dependency_overrides:
   # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
diff --git a/packages/lib_core/lib/src/invoice/invoice_template.dart b/packages/lib_core/lib/src/invoice/invoice_template.dart
index debbd15..81060b6 100644
--- a/packages/lib_core/lib/src/invoice/invoice_template.dart
+++ b/packages/lib_core/lib/src/invoice/invoice_template.dart
@@ -128,13 +128,27 @@ class InvoiceTemplate {
     final bodyStyle = pw.TextStyle(font: devaBodyFont, fontSize: 11);
     final bodyBold = pw.TextStyle(
         font: devaBodyFont, fontSize: 11, fontWeight: pw.FontWeight.bold);
-    final monoStyle = pw.TextStyle(font: monoFont, fontSize: 11);
+    // U+20B9 (₹) is absent from DMMono-Regular. Add Mukta (devaBody) as a
+    // fontFallback so the pdf package can substitute the rupee glyph from
+    // Mukta when DM Mono cannot render it. Mukta covers the Indian Rupee sign.
+    final monoStyle = pw.TextStyle(
+      font: monoFont,
+      fontSize: 11,
+      fontFallback: [devaBodyFont],
+    );
     final monoBold = pw.TextStyle(
-        font: monoFont, fontSize: 14, fontWeight: pw.FontWeight.bold);
+      font: monoFont,
+      fontSize: 14,
+      fontWeight: pw.FontWeight.bold,
+      fontFallback: [devaBodyFont],
+    );
     final signatureStyle = pw.TextStyle(
       font: devaBodyFontItalic,
       fontSize: 16,
       fontWeight: pw.FontWeight.bold,
+      // Mukta has no true italic variant; pw.FontStyle.italic produces
+      // synthetic slant from the regular weight — acceptable for the signature.
+      fontStyle: pw.FontStyle.italic,
     );
     final captionStyle = pw.TextStyle(font: devaBodyFont, fontSize: 9);
 
diff --git a/packages/lib_core/lib/src/theme/yugma_theme_extension.dart b/packages/lib_core/lib/src/theme/yugma_theme_extension.dart
index 1304f7c..007eb47 100644
--- a/packages/lib_core/lib/src/theme/yugma_theme_extension.dart
+++ b/packages/lib_core/lib/src/theme/yugma_theme_extension.dart
@@ -263,6 +263,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// Display size Devanagari text style.
   TextStyle get displayDeva => TextStyle(
         fontFamily: fontFamilyDevanagariDisplay,
+        package: 'lib_core',
         fontSize: isElderTier
             ? YugmaTypeScale.elder(YugmaTypeScale.display)
             : YugmaTypeScale.display,
@@ -273,6 +274,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// H1 Devanagari text style.
   TextStyle get h1Deva => TextStyle(
         fontFamily: fontFamilyDevanagariDisplay,
+        package: 'lib_core',
         fontSize: isElderTier
             ? YugmaTypeScale.elder(YugmaTypeScale.h1)
             : YugmaTypeScale.h1,
@@ -283,6 +285,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// H2 Devanagari text style.
   TextStyle get h2Deva => TextStyle(
         fontFamily: fontFamilyDevanagariDisplay,
+        package: 'lib_core',
         fontSize: isElderTier
             ? YugmaTypeScale.elder(YugmaTypeScale.h2)
             : YugmaTypeScale.h2,
@@ -293,6 +296,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// Body Devanagari text style.
   TextStyle get bodyDeva => TextStyle(
         fontFamily: fontFamilyDevanagariBody,
+        package: 'lib_core',
         fontSize: isElderTier
             ? YugmaTypeScale.elder(YugmaTypeScale.body)
             : YugmaTypeScale.body,
@@ -304,6 +308,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// Caption Devanagari text style.
   TextStyle get captionDeva => TextStyle(
         fontFamily: fontFamilyDevanagariBody,
+        package: 'lib_core',
         fontSize: isElderTier
             ? YugmaTypeScale.elder(YugmaTypeScale.caption)
             : YugmaTypeScale.caption,
@@ -314,6 +319,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// Monospace numeral text style — for prices, timestamps.
   TextStyle get monoNumeral => TextStyle(
         fontFamily: YugmaFonts.mono,
+        package: 'lib_core',
         fontSize: isElderTier
             ? YugmaTypeScale.elder(YugmaTypeScale.bodyLarge)
             : YugmaTypeScale.bodyLarge,
@@ -325,6 +331,7 @@ class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
   /// English italic display text style — for tagline cards.
   TextStyle get displayEnglish => TextStyle(
         fontFamily: fontFamilyEnglishDisplay,
+        package: 'lib_core',
         fontSize: isElderTier ? 22.0 : 16.0,
         fontStyle: FontStyle.italic,
         color: shopTextSecondary,
diff --git a/packages/lib_core/pubspec.yaml b/packages/lib_core/pubspec.yaml
index b6623bf..e00a6f1 100644
--- a/packages/lib_core/pubspec.yaml
+++ b/packages/lib_core/pubspec.yaml
@@ -85,6 +85,40 @@ dev_dependencies:
 flutter:
   uses-material-design: true
 
+  # Constraint 4 (Brief v1.4 §8): bundled font families. Declaring `fonts:`
+  # in the package (rather than in each consuming app) lets both apps
+  # inherit the typography stack via `lib_core` dependency. Apps reference
+  # the families with `TextStyle(fontFamily: 'Mukta', package: 'lib_core')`
+  # — or equivalently via the YugmaFonts constants which are re-exported
+  # from this package.
+  fonts:
+    - family: Tiro Devanagari Hindi
+      fonts:
+        - asset: assets/fonts/subset/TiroDevanagariHindi-Regular.ttf
+    - family: Mukta
+      fonts:
+        - asset: assets/fonts/subset/Mukta-Regular.ttf
+        - asset: assets/fonts/subset/Mukta-Medium.ttf
+          weight: 500
+    - family: Fraunces
+      fonts:
+        - asset: assets/fonts/subset/Fraunces-Regular.ttf
+        - asset: assets/fonts/subset/Fraunces-Medium.ttf
+          weight: 500
+    - family: EB Garamond
+      fonts:
+        - asset: assets/fonts/subset/EBGaramond-Regular.ttf
+    - family: DM Mono
+      fonts:
+        - asset: assets/fonts/subset/DMMono-Regular.ttf
+
+  # Full-glyph TTFs loaded by the `pdf` package via rootBundle.load() at
+  # invoice generation time. NOT registered as fonts: — raw assets only.
+  assets:
+    - assets/fonts/full/DMMono-Regular.ttf
+    - assets/fonts/full/Mukta-Regular.ttf
+    - assets/fonts/full/TiroDevanagariHindi-Regular.ttf
+
 dependency_overrides:
   # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
   # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/privacy.astro apps/marketing_site/src/pages/terms.astro apps/marketing_site/package-lock.json apps/marketing_site/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 391ms:
diff --git a/apps/marketing_site/package-lock.json b/apps/marketing_site/package-lock.json
index 6fa63d7..dbb3e3a 100644
--- a/apps/marketing_site/package-lock.json
+++ b/apps/marketing_site/package-lock.json
@@ -1,11 +1,11 @@
 {
-  "name": "sunil-trading-company-marketing",
+  "name": "yugma-dukaan-marketing",
   "version": "1.0.0",
   "lockfileVersion": 3,
   "requires": true,
   "packages": {
     "": {
-      "name": "sunil-trading-company-marketing",
+      "name": "yugma-dukaan-marketing",
       "version": "1.0.0",
       "dependencies": {
         "astro": "^4.0.0",
diff --git a/apps/marketing_site/src/layouts/BaseLayout.astro b/apps/marketing_site/src/layouts/BaseLayout.astro
index b02fb36..81cec1f 100644
--- a/apps/marketing_site/src/layouts/BaseLayout.astro
+++ b/apps/marketing_site/src/layouts/BaseLayout.astro
@@ -22,13 +22,65 @@ const { title, description = '' } = Astro.props;
     <meta name="description" content={description} />
     <title>{title}</title>
 
-    <!-- Subset fonts via Google Fonts — Devanagari display + body -->
-    <link rel="preconnect" href="https://fonts.googleapis.com" />
-    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
-    <link
-      href="https://fonts.googleapis.com/css2?family=Tiro+Devanagari+Hindi&family=Mukta:wght@400;600;700&family=Fraunces:opsz,wght@9..144,400;9..144,700&family=EB+Garamond:wght@400;600&family=DM+Mono&display=swap"
-      rel="stylesheet"
-    />
+    <!--
+      Self-hosted Constraint 4 fonts (DPDP §6: no third-party fetch leaks
+      visitor IP to Google Fonts CDN). Subset woff2 files are generated
+      by tools/generate_devanagari_subset.sh + tools/generate_latin_subset.sh
+      and copied to public/fonts/ at A4 time. Long-lived cache headers are
+      set in firebase.json so the browser revalidates only when the file
+      hash changes.
+    -->
+    <style is:global>
+      @font-face {
+        font-family: 'Tiro Devanagari Hindi';
+        font-style: normal;
+        font-weight: 400;
+        font-display: swap;
+        src: url('/fonts/TiroDevanagariHindi-Regular.woff2') format('woff2');
+      }
+      @font-face {
+        font-family: 'Mukta';
+        font-style: normal;
+        font-weight: 400;
+        font-display: swap;
+        src: url('/fonts/Mukta-Regular.woff2') format('woff2');
+      }
+      @font-face {
+        font-family: 'Mukta';
+        font-style: normal;
+        font-weight: 500;
+        font-display: swap;
+        src: url('/fonts/Mukta-Medium.woff2') format('woff2');
+      }
+      @font-face {
+        font-family: 'Fraunces';
+        font-style: normal;
+        font-weight: 400;
+        font-display: swap;
+        src: url('/fonts/Fraunces-Regular.woff2') format('woff2');
+      }
+      @font-face {
+        font-family: 'Fraunces';
+        font-style: normal;
+        font-weight: 500;
+        font-display: swap;
+        src: url('/fonts/Fraunces-Medium.woff2') format('woff2');
+      }
+      @font-face {
+        font-family: 'EB Garamond';
+        font-style: normal;
+        font-weight: 400;
+        font-display: swap;
+        src: url('/fonts/EBGaramond-Regular.woff2') format('woff2');
+      }
+      @font-face {
+        font-family: 'DM Mono';
+        font-style: normal;
+        font-weight: 400;
+        font-display: swap;
+        src: url('/fonts/DMMono-Regular.woff2') format('woff2');
+      }
+    </style>
 
     <style is:global>
       /* ================================================================
@@ -206,9 +258,44 @@ const { title, description = '' } = Astro.props;
           font-size: 2.25rem;
         }
       }
+
+      /* ── Global legal-link strip (A5 / DPDP) ──
+         Renders on every page beneath the page content. Per DPDP guidance,
+         privacy/terms must be reachable from every page including the legal
+         pages themselves. Lives in the global layout so per-page footers
+         (e.g. the rich shop footer in index.astro) do not need to repeat
+         these links. */
+      .legal-strip {
+        background: var(--color-primary-deep);
+        color: var(--color-text-on-primary);
+        padding: var(--s4) var(--s4);
+        text-align: center;
+        font-family: var(--font-deva-body);
+        font-size: 0.85rem;
+      }
+      .legal-strip a {
+        color: var(--color-accent-glow);
+        text-decoration: none;
+        padding: 0 var(--s2);
+        opacity: 0.85;
+        transition: opacity 0.15s;
+      }
+      .legal-strip a:hover {
+        opacity: 1;
+        text-decoration: underline;
+      }
+      .legal-strip-sep {
+        opacity: 0.4;
+      }
     </style>
   </head>
   <body>
     <slot />
+    <!-- A5 / DPDP: privacy + terms links must be reachable from every page. -->
+    <div class="legal-strip">
+      <a href="/privacy">गोपनीयता नीति</a>
+      <span class="legal-strip-sep">|</span>
+      <a href="/terms">उपयोग की शर्तें</a>
+    </div>
   </body>
 </html>
diff --git a/apps/marketing_site/src/pages/privacy.astro b/apps/marketing_site/src/pages/privacy.astro
new file mode 100644
index 0000000..ec7dc70
--- /dev/null
+++ b/apps/marketing_site/src/pages/privacy.astro
@@ -0,0 +1,290 @@
+---
+// =============================================================================
+// Privacy Policy — Yugma Dukaan (DPDP Act 2023 compliant draft, A5)
+//
+// Source of truth: docs/legal/privacy-policy-v0.1.md. The MD file remains
+// the canonical pre-publication draft (lawyer review pending). This Astro
+// page is the rendered surface that the customer app's consent sheet links
+// to and that the Play Store data-safety form's privacy URL points at.
+//
+// Style: Workshop Almanac body (Mukta self-hosted via BaseLayout), 680px
+// max-width prose, oxblood headings.
+// =============================================================================
+import BaseLayout from '../layouts/BaseLayout.astro';
+---
+
+<BaseLayout
+  title="Privacy Policy — Yugma Dukaan"
+  description="Yugma Dukaan privacy policy — what data we collect, why, and your rights under the DPDP Act 2023."
+>
+  <main class="legal-page">
+    <article class="legal-prose">
+      <header class="legal-header">
+        <h1>Privacy Policy</h1>
+        <p class="legal-meta">
+          <strong>Effective Date:</strong> 2026-05-06 (v0.1 — pending formal legal review before Phase B Play Store open beta)<br />
+          <strong>Last Updated:</strong> 2026-05-06<br />
+          <strong>Hosted at:</strong> https://sunil-trading-company.yugmalabs.ai/privacy<br />
+          <strong>Applies to:</strong> Yugma Dukaan Customer App, Yugma Dukaan Shopkeeper App, and the marketing website at <code>sunil-trading-company.yugmalabs.ai</code> and all <code>*.yugmalabs.ai</code> shop subdomains.
+        </p>
+        <aside class="legal-callout">
+          <strong>Note (v0.1):</strong> This is a first draft prepared by the engineering team and reviewed by a Hindi-language context specialist. It must be reviewed and approved by a qualified Indian lawyer before the Phase B Play Store open beta. DPDP Act 2023 compliance is a legal requirement, not an optional enhancement. The v0.1 effective date above governs only the closed-pilot rollout to Sunil Trading Company.
+        </aside>
+      </header>
+
+      <h2>1. Who We Are</h2>
+      <p>Yugma Labs ("we", "our", "us") operates the Yugma Dukaan platform — a Hindi-first digital shop assistant for furniture retailers in Tier-2/3 India. Our registered address: [Yugma Labs registered address — to be filled by founder]. Website: <a href="https://yugmalabs.ai">https://yugmalabs.ai</a>. Data privacy contact: <a href="mailto:data-privacy@yugmalabs.ai">data-privacy@yugmalabs.ai</a>.</p>
+      <p>For the purpose of the Digital Personal Data Protection Act, 2023 (DPDP Act) and the Information Technology Act, 2000, Yugma Labs is the <strong>Data Fiduciary</strong>.</p>
+
+      <h2>2. What Data We Collect and Why</h2>
+      <h3>2.1 Browsing (anonymous — no account required)</h3>
+      <p>When you browse a shop's catalog, we collect:</p>
+      <ul>
+        <li><strong>Device type, OS version, screen size</strong> — to render Devanagari fonts correctly and optimize for your screen.</li>
+        <li><strong>Shop URL / slug</strong> — to show you the right shop's products.</li>
+        <li><strong>Session activity</strong> (pages viewed, items added to draft) — stored on your device and in our database scoped to this shop only. No cross-shop tracking.</li>
+      </ul>
+      <p><strong>Why:</strong> We need this to provide the browsing service. This is classified as <strong>Legitimate Use</strong> under DPDP Act §7(b) (contractual necessity).</p>
+
+      <h3>2.2 When you commit to buy (OTP verification)</h3>
+      <p>At the time you choose to commit to a purchase, we ask for:</p>
+      <ul>
+        <li><strong>Mobile phone number</strong> — to verify your identity via OTP. This is a one-time step. We do not store the OTP.</li>
+        <li><strong>Display name</strong> — how you want to appear to the shopkeeper. Optional.</li>
+      </ul>
+      <p><strong>Why:</strong> Consent (DPDP Act §6). You initiate the OTP step voluntarily. Your phone number is used only to (a) verify your identity and (b) send you order-status messages from the shopkeeper. We do not use it for marketing.</p>
+
+      <h3>2.3 Payment information</h3>
+      <p>We do <strong>not</strong> store your UPI VPA, bank account number, or card details. Payment intent is constructed in your UPI app (e.g., GPay, PhonePe, Paytm) which handles your payment credentials. We only record whether a payment was received (yes/no + amount).</p>
+
+      <h3>2.4 Voice notes in chat</h3>
+      <p>If you send a voice note in the chat, the audio file is stored in Firebase Storage (Google Cloud, <code>asia-south1</code> region, India). It is accessible only to you and the shopkeeper you are chatting with. It is not shared with third parties.</p>
+
+      <h3>2.5 Decision Circle (optional feature)</h3>
+      <p>If you use the Decision Circle feature (invite family members to weigh in on a purchase), we store the participants' session IDs and persona labels you provide (e.g., "Mummy-ji", "Papa-ji"). We do not independently contact these participants; invitations are sent by you through your own messaging apps.</p>
+
+      <h3>2.6 Shopkeeper (Operator) data</h3>
+      <p>If you are a shopkeeper using the Yugma Dukaan Shopkeeper App:</p>
+      <ul>
+        <li>Your Google account email and photo are used for sign-in.</li>
+        <li>Your shop ID and role are stored as Firebase Auth custom claims and in your operator record.</li>
+        <li>Order history, inventory SKUs, and udhaar (credit) records are stored under your shop's namespace.</li>
+      </ul>
+
+      <h2>3. Data We Do NOT Collect</h2>
+      <p>We do not collect:</p>
+      <ul>
+        <li>Precise or approximate <strong>location</strong> data.</li>
+        <li><strong>Browsing history</strong> outside the Yugma Dukaan app.</li>
+        <li><strong>Contact lists</strong> or device permissions beyond notification access.</li>
+        <li><strong>Financial data</strong> beyond confirming payment receipt.</li>
+        <li>Any data that would classify Yugma Dukaan as an NBFC. The udhaar ledger feature records mutual agreements between shopkeeper and customer; it does not charge interest or impose penalties (technically enforced at the database schema layer).</li>
+      </ul>
+
+      <h2>4. How We Store and Protect Your Data</h2>
+      <ul>
+        <li><strong>Location:</strong> All data is stored in Google Cloud's <code>asia-south1</code> (Mumbai) region in compliance with DPDP Act data localisation guidance.</li>
+        <li><strong>Encryption:</strong> Data in transit uses TLS 1.3. Data at rest is encrypted by Google Cloud with AES-256.</li>
+        <li><strong>Access control:</strong> Multi-tenant security rules ensure your data (under <code>/shops/&#123;shopId&#125;/...</code>) is accessible only to you and the relevant shopkeeper. Cross-shop reads are technically blocked at the database rule layer and verified by automated tests on every code change.</li>
+        <li><strong>Retention:</strong> Customer-generated data is retained for the lifetime of your active relationship with the shop. Shopkeepers can initiate shop deactivation, which starts a retention window per our data deletion policy. Voice notes are deleted when the associated project is permanently closed.</li>
+      </ul>
+
+      <h2>5. Your Rights Under DPDP Act 2023</h2>
+      <p>Under the Digital Personal Data Protection Act, 2023, you have the right to:</p>
+      <table class="legal-table">
+        <thead>
+          <tr><th>Right</th><th>What it means</th><th>How to exercise it</th></tr>
+        </thead>
+        <tbody>
+          <tr><td><strong>Access</strong></td><td>Know what personal data we hold about you</td><td>Email <a href="mailto:data-privacy@yugmalabs.ai">data-privacy@yugmalabs.ai</a></td></tr>
+          <tr><td><strong>Correction</strong></td><td>Correct inaccurate personal data</td><td>Same as above</td></tr>
+          <tr><td><strong>Erasure</strong></td><td>Request deletion of your personal data</td><td>Same as above — we will delete your data within 30 days and confirm by email</td></tr>
+          <tr><td><strong>Grievance redressal</strong></td><td>Raise a complaint with our Data Protection Officer</td><td>DPO: [NAME + CONTACT — to be designated by founder before Phase B open beta]</td></tr>
+          <tr><td><strong>Nominate</strong></td><td>Nominate another person to exercise your rights if you are incapacitated</td><td>Contact us as above</td></tr>
+        </tbody>
+      </table>
+      <p>We will respond to all requests within <strong>30 days</strong>.</p>
+
+      <h2>6. Data Sharing and Third Parties</h2>
+      <p>We share your data with the following categories of processors <strong>only</strong> to deliver the service:</p>
+      <table class="legal-table">
+        <thead>
+          <tr><th>Processor</th><th>What is shared</th><th>Purpose</th></tr>
+        </thead>
+        <tbody>
+          <tr><td><strong>Google Firebase / Google Cloud</strong></td><td>All app data</td><td>Hosting, database, authentication, cloud functions. Google is bound by their Data Processing Agreement and GDPR-equivalent SCCs.</td></tr>
+          <tr><td><strong>Cloudinary</strong> (Free tier)</td><td>Catalog product photos</td><td>Image hosting and optimization for the shopkeeper's product catalog. No customer personal data is sent to Cloudinary.</td></tr>
+          <tr><td><strong>Razorpay</strong> (Phase 8 — not yet live)</td><td>Transaction amounts + UPI VPA (when you initiate UPI payment)</td><td>Payment processing. Razorpay's own privacy policy applies to payment data.</td></tr>
+        </tbody>
+      </table>
+      <p>We do <strong>not</strong> sell your personal data to any third party. We do not share your data with advertisers.</p>
+
+      <h2>7. Cookies and Local Storage</h2>
+      <p>Our apps use local device storage (not cookies) to remember your draft items and app preferences. No third-party tracking cookies are used. The marketing website (<code>*.yugmalabs.ai</code>) uses no advertising trackers.</p>
+
+      <h2>8. Children's Privacy</h2>
+      <p>Our service is intended for adults (18 years and above). We do not knowingly collect personal data from children under 18. If you believe a minor has provided us personal data, please contact us at the address below and we will delete it promptly.</p>
+
+      <h2>9. Changes to This Policy</h2>
+      <p>We will notify you of material changes to this policy via the app (in-app notification) and by updating the "Last Updated" date at the top of this page. Continued use of the service after the effective date constitutes acceptance of the revised policy.</p>
+
+      <h2>10. Contact and Grievance Redressal</h2>
+      <p><strong>Data Protection Officer (Grievance Officer under DPDP Act 2023 + IT Act §5A):</strong></p>
+      <p>
+        [NAME — to be designated by founder before Phase B open beta]<br />
+        Email: <a href="mailto:data-privacy@yugmalabs.ai">data-privacy@yugmalabs.ai</a> (interim — will route to designated DPO once appointed; <code>dpo@yugmalabs.ai</code> alias to follow)<br />
+        [Phone — to be added before Phase B open beta]<br />
+        Postal address: [Yugma Labs registered address — to be filled by founder]
+      </p>
+      <p>We aim to resolve all grievances within <strong>30 days</strong> of receipt.</p>
+      <p>If you are not satisfied with our response, you may approach the <strong>Data Protection Board of India</strong> (once constituted) or a court of competent jurisdiction.</p>
+
+      <p class="legal-credit"><em>Yugma Labs — सुनील ट्रेडिंग कंपनी का डिजिटल दुकान</em></p>
+    </article>
+  </main>
+</BaseLayout>
+
+<style>
+  .legal-page {
+    background: var(--color-background);
+    padding: var(--s10) var(--s4) var(--s12);
+    min-height: 100vh;
+  }
+
+  .legal-prose {
+    max-width: 680px;
+    margin: 0 auto;
+    background: var(--color-surface);
+    padding: var(--s10) var(--s6);
+    border-radius: 12px;
+    border: 1px solid var(--color-divider-solid);
+    box-shadow: var(--shadow-card);
+    font-family: var(--font-deva-body);
+    color: var(--color-text-primary);
+    line-height: 1.7;
+  }
+
+  .legal-header {
+    border-bottom: 2px solid var(--color-accent);
+    padding-bottom: var(--s5);
+    margin-bottom: var(--s8);
+  }
+
+  .legal-prose h1 {
+    font-family: var(--font-deva-display);
+    font-size: 2rem;
+    font-weight: 400;
+    color: var(--color-primary);
+    margin-bottom: var(--s4);
+    line-height: 1.2;
+  }
+
+  .legal-prose h2 {
+    font-family: var(--font-deva-display);
+    font-size: 1.4rem;
+    font-weight: 400;
+    color: var(--color-primary);
+    margin-top: var(--s8);
+    margin-bottom: var(--s3);
+  }
+
+  .legal-prose h3 {
+    font-family: var(--font-deva-body);
+    font-size: 1.05rem;
+    font-weight: 700;
+    color: var(--color-text-primary);
+    margin-top: var(--s5);
+    margin-bottom: var(--s2);
+  }
+
+  .legal-prose p {
+    margin-bottom: var(--s4);
+    font-size: 0.95rem;
+  }
+
+  .legal-prose ul {
+    padding-left: var(--s6);
+    margin-bottom: var(--s4);
+  }
+
+  .legal-prose li {
+    margin-bottom: var(--s2);
+    font-size: 0.95rem;
+  }
+
+  .legal-prose a {
+    color: var(--color-accent);
+    text-decoration: underline;
+  }
+
+  .legal-prose a:hover {
+    color: var(--color-primary);
+  }
+
+  .legal-prose code {
+    font-family: var(--font-mono);
+    font-size: 0.85rem;
+    background: var(--color-bg-warmer);
+    padding: 2px 6px;
+    border-radius: 3px;
+    color: var(--color-primary);
+  }
+
+  .legal-meta {
+    font-size: 0.85rem;
+    color: var(--color-text-secondary);
+    line-height: 1.6;
+  }
+
+  .legal-callout {
+    background: rgba(184, 134, 11, 0.08);
+    border-left: 3px solid var(--color-accent);
+    padding: var(--s4) var(--s5);
+    border-radius: 0 8px 8px 0;
+    margin-top: var(--s5);
+    font-size: 0.9rem;
+    color: var(--color-text-secondary);
+  }
+
+  .legal-table {
+    width: 100%;
+    border-collapse: collapse;
+    margin-bottom: var(--s4);
+    font-size: 0.9rem;
+  }
+
+  .legal-table th,
+  .legal-table td {
+    padding: var(--s2) var(--s3);
+    border-bottom: 1px solid var(--color-divider-solid);
+    text-align: left;
+    vertical-align: top;
+  }
+
+  .legal-table th {
+    background: var(--color-bg-warmer);
+    font-weight: 700;
+    color: var(--color-primary);
+  }
+
+  .legal-credit {
+    margin-top: var(--s10);
+    padding-top: var(--s5);
+    border-top: 1px solid var(--color-divider-solid);
+    text-align: center;
+    font-size: 0.85rem;
+    color: var(--color-text-muted);
+  }
+
+  @media (min-width: 768px) {
+    .legal-prose {
+      padding: var(--s12) var(--s10);
+    }
+    .legal-prose h1 {
+      font-size: 2.5rem;
+    }
+    .legal-prose h2 {
+      font-size: 1.65rem;
+    }
+  }
+</style>
diff --git a/apps/marketing_site/src/pages/terms.astro b/apps/marketing_site/src/pages/terms.astro
new file mode 100644
index 0000000..b96002e
--- /dev/null
+++ b/apps/marketing_site/src/pages/terms.astro
@@ -0,0 +1,240 @@
+---
+// =============================================================================
+// Terms of Service — Yugma Dukaan (A5)
+//
+// Source of truth: docs/legal/terms-of-service-v0.1.md. Same render conventions
+// as privacy.astro — see that page for design notes.
+// =============================================================================
+import BaseLayout from '../layouts/BaseLayout.astro';
+---
+
+<BaseLayout
+  title="Terms of Service — Yugma Dukaan"
+  description="Yugma Dukaan terms of service — your agreement to use the platform."
+>
+  <main class="legal-page">
+    <article class="legal-prose">
+      <header class="legal-header">
+        <h1>Terms of Service</h1>
+        <p class="legal-meta">
+          <strong>Effective Date:</strong> [TO BE SET ON PUBLIC LAUNCH]<br />
+          <strong>Last Updated:</strong> 2026-05-04 (v0.1 draft — pending lawyer review)
+        </p>
+        <aside class="legal-callout">
+          <strong>Note (v0.1):</strong> First engineering draft. Must be reviewed and approved by a qualified Indian lawyer before publishing.
+        </aside>
+      </header>
+
+      <h2>1. Acceptance of Terms</h2>
+      <p>By downloading, installing, or using the Yugma Dukaan Customer App, Yugma Dukaan Shopkeeper App, or visiting any <code>*.yugmalabs.ai</code> website (collectively, the "Service"), you ("User") agree to these Terms of Service ("Terms"). If you do not agree, do not use the Service.</p>
+      <p>Yugma Labs ("Company", "we", "us") reserves the right to update these Terms. Material changes will be communicated via in-app notification. Continued use after the effective date of changes constitutes acceptance.</p>
+
+      <h2>2. Description of Service</h2>
+      <p>Yugma Dukaan is a digital platform that connects furniture retailers ("Shopkeepers") with their customers ("Customers") for the purpose of browsing, selecting, negotiating, and purchasing furniture. The Service facilitates this connection; it is not itself a buyer or seller of furniture.</p>
+      <p><strong>The Company does not:</strong></p>
+      <ul>
+        <li>Take ownership of any furniture at any time.</li>
+        <li>Set or influence furniture prices (these are between Shopkeeper and Customer).</li>
+        <li>Guarantee delivery timelines or product quality.</li>
+        <li>Act as a payment service provider (payments are processed via RBI-regulated UPI infrastructure).</li>
+      </ul>
+
+      <h2>3. Eligibility</h2>
+      <p>You must be at least 18 years old to use this Service. By using the Service, you represent that you are 18 years or older. If you are under 18, do not use the Service.</p>
+
+      <h2>4. User Accounts</h2>
+      <p><strong>Customers</strong> may browse anonymously. An OTP-verified phone number is required only to commit to a purchase.</p>
+      <p><strong>Shopkeepers</strong> must sign in with a Google account. Shopkeeper accounts are provisioned by Yugma Labs after identity verification. You are responsible for maintaining the confidentiality of your account credentials.</p>
+      <p>You agree to provide accurate information and to notify us immediately of any unauthorised use of your account.</p>
+
+      <h2>5. Shopkeeper Responsibilities</h2>
+      <p>Shopkeepers agree to:</p>
+      <ul>
+        <li>Provide accurate descriptions and prices for products listed on the platform.</li>
+        <li>Honor committed orders at the prices confirmed through the platform.</li>
+        <li>Maintain proper tax documentation (GST etc.) for all sales made through the platform.</li>
+        <li>Not use the platform for any illegal commerce.</li>
+        <li>Not list prohibited goods (weapons, narcotics, counterfeit goods, etc.).</li>
+      </ul>
+      <p>Yugma Labs is not responsible for any dispute arising from the Shopkeeper's failure to fulfil a committed order.</p>
+
+      <h2>6. Customer Responsibilities</h2>
+      <p>Customers agree to:</p>
+      <ul>
+        <li>Provide accurate information when creating a purchase commitment.</li>
+        <li>Honour payment obligations for committed orders.</li>
+        <li>Not use the platform to harass Shopkeepers or other users.</li>
+      </ul>
+
+      <h2>7. Udhaar (Credit) Feature</h2>
+      <p>The udhaar ledger feature records mutual credit agreements between Shopkeepers and Customers. This feature:</p>
+      <ul>
+        <li><strong>Does not charge interest</strong> (technically enforced at the platform layer).</li>
+        <li><strong>Does not impose penalties</strong> for late payment.</li>
+        <li>Is a <strong>record-keeping tool only</strong> — it does not create a lending relationship regulated by the Reserve Bank of India.</li>
+      </ul>
+      <p>Yugma Labs is not responsible for any dispute arising from udhaar agreements between Shopkeepers and Customers.</p>
+
+      <h2>8. Payment Processing</h2>
+      <p>Payments are made through UPI (Unified Payments Interface), a payment system regulated by the National Payments Corporation of India (NPCI) and the Reserve Bank of India. Yugma Labs is not a payment aggregator or payment service provider. All payment disputes are between the Customer, the Shopkeeper, and their respective banks/payment apps.</p>
+      <p class="legal-pending">[When Phase 8 / Razorpay integration is live: "Certain payment verification services are provided by Razorpay Software Pvt. Ltd., subject to their terms of service."]</p>
+
+      <h2>9. Intellectual Property</h2>
+      <p>The Yugma Dukaan platform, including its code, design, brand name, and "Yugma Labs" mark, are the intellectual property of Yugma Labs. You may not copy, modify, or distribute any part of the Service without our written permission.</p>
+      <p>Product photos uploaded by Shopkeepers remain the Shopkeeper's intellectual property. By uploading photos, Shopkeepers grant Yugma Labs a non-exclusive licence to display those photos within the Service.</p>
+
+      <h2>10. Limitation of Liability</h2>
+      <p>TO THE MAXIMUM EXTENT PERMITTED BY INDIAN LAW, YUGMA LABS SHALL NOT BE LIABLE FOR:</p>
+      <ul>
+        <li>Any indirect, incidental, or consequential damages arising from use of the Service.</li>
+        <li>Loss of business, revenue, or data.</li>
+        <li>Disputes between Shopkeepers and Customers.</li>
+        <li>Service interruptions due to factors outside our control (Firebase outages, network issues, etc.).</li>
+      </ul>
+      <p>Our total liability to you for any claim arising from the Service shall not exceed ₹1,000 (Indian Rupees One Thousand).</p>
+
+      <h2>11. Indemnification</h2>
+      <p>You agree to indemnify and hold harmless Yugma Labs, its officers, directors, and employees from any claims, losses, or expenses (including legal fees) arising from your use of the Service, your violation of these Terms, or your violation of any third-party rights.</p>
+
+      <h2>12. Governing Law and Dispute Resolution</h2>
+      <p>These Terms are governed by the laws of India. Any disputes shall be subject to the exclusive jurisdiction of the courts of [CITY — to be determined, recommend Mumbai or Delhi where Yugma Labs is registered].</p>
+      <p>For minor disputes, we offer a free grievance redressal process — contact <a href="mailto:grievance@yugmalabs.ai">grievance@yugmalabs.ai</a> within 30 days of the issue arising.</p>
+
+      <h2>13. Termination</h2>
+      <p>We reserve the right to suspend or terminate your account if you violate these Terms, without prior notice. Shopkeeper accounts may also be terminated if the associated shop is deactivated per our shop lifecycle policy.</p>
+
+      <h2>14. Contact</h2>
+      <p>For questions about these Terms:</p>
+      <p>
+        Yugma Labs<br />
+        [Full address — TO BE ADDED]<br />
+        Email: <a href="mailto:legal@yugmalabs.ai">legal@yugmalabs.ai</a>
+      </p>
+
+      <p class="legal-credit"><em>Yugma Labs — सुनील ट्रेडिंग कंपनी का डिजिटल दुकान</em></p>
+    </article>
+  </main>
+</BaseLayout>
+
+<style>
+  /* Reuse the same legal-prose styles from privacy.astro — kept inline so each
+     legal page is a self-contained Astro file. */
+  .legal-page {
+    background: var(--color-background);
+    padding: var(--s10) var(--s4) var(--s12);
+    min-height: 100vh;
+  }
+
+  .legal-prose {
+    max-width: 680px;
+    margin: 0 auto;
+    background: var(--color-surface);
+    padding: var(--s10) var(--s6);
+    border-radius: 12px;
+    border: 1px solid var(--color-divider-solid);
+    box-shadow: var(--shadow-card);
+    font-family: var(--font-deva-body);
+    color: var(--color-text-primary);
+    line-height: 1.7;
+  }
+
+  .legal-header {
+    border-bottom: 2px solid var(--color-accent);
+    padding-bottom: var(--s5);
+    margin-bottom: var(--s8);
+  }
+
+  .legal-prose h1 {
+    font-family: var(--font-deva-display);
+    font-size: 2rem;
+    font-weight: 400;
+    color: var(--color-primary);
+    margin-bottom: var(--s4);
+    line-height: 1.2;
+  }
+
+  .legal-prose h2 {
+    font-family: var(--font-deva-display);
+    font-size: 1.4rem;
+    font-weight: 400;
+    color: var(--color-primary);
+    margin-top: var(--s8);
+    margin-bottom: var(--s3);
+  }
+
+  .legal-prose p {
+    margin-bottom: var(--s4);
+    font-size: 0.95rem;
+  }
+
+  .legal-prose ul {
+    padding-left: var(--s6);
+    margin-bottom: var(--s4);
+  }
+
+  .legal-prose li {
+    margin-bottom: var(--s2);
+    font-size: 0.95rem;
+  }
+
+  .legal-prose a {
+    color: var(--color-accent);
+    text-decoration: underline;
+  }
+
+  .legal-prose a:hover {
+    color: var(--color-primary);
+  }
+
+  .legal-prose code {
+    font-family: var(--font-mono);
+    font-size: 0.85rem;
+    background: var(--color-bg-warmer);
+    padding: 2px 6px;
+    border-radius: 3px;
+    color: var(--color-primary);
+  }
+
+  .legal-meta {
+    font-size: 0.85rem;
+    color: var(--color-text-secondary);
+    line-height: 1.6;
+  }
+
+  .legal-callout {
+    background: rgba(184, 134, 11, 0.08);
+    border-left: 3px solid var(--color-accent);
+    padding: var(--s4) var(--s5);
+    border-radius: 0 8px 8px 0;
+    margin-top: var(--s5);
+    font-size: 0.9rem;
+    color: var(--color-text-secondary);
+  }
+
+  .legal-pending {
+    font-style: italic;
+    color: var(--color-text-muted);
+    font-size: 0.85rem;
+  }
+
+  .legal-credit {
+    margin-top: var(--s10);
+    padding-top: var(--s5);
+    border-top: 1px solid var(--color-divider-solid);
+    text-align: center;
+    font-size: 0.85rem;
+    color: var(--color-text-muted);
+  }
+
+  @media (min-width: 768px) {
+    .legal-prose {
+      padding: var(--s12) var(--s10);
+    }
+    .legal-prose h1 {
+      font-size: 2.5rem;
+    }
+    .legal-prose h2 {
+      font-size: 1.65rem;
+    }
+  }
+</style>
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 386ms:
{
  "name": "yugma-dukaan-marketing",
  "type": "module",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "astro dev",
    "build": "astro build",
    "preview": "astro preview"
  },
  "dependencies": {
    "astro": "^4.0.0",
    "firebase-admin": "^12.6.0"
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/download_full_fonts.sh tools/generate_devanagari_subset.sh tools/generate_latin_subset.sh tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 399ms:
diff --git a/tools/download_full_fonts.sh b/tools/download_full_fonts.sh
new file mode 100644
index 0000000..6a4fedb
--- /dev/null
+++ b/tools/download_full_fonts.sh
@@ -0,0 +1,103 @@
+#!/usr/bin/env bash
+# =============================================================================
+# download_full_fonts.sh
+# -----------------------------------------------------------------------------
+# Download UNSUBSETTED full-glyph TTF copies of the Constraint 4 fonts to
+# assets/fonts/full/. These are loaded by the `pdf` package via
+# rootBundle.load() at invoice generation time (A2) — invoices may contain
+# arbitrary customer names, so the font must carry full glyph coverage and
+# can NOT be the narrow subset we ship with Flutter UI.
+#
+# Variable upstream fonts (Fraunces, EB Garamond) are instanced at the
+# Regular weight (wght=400) so the output is a single-style static TTF.
+#
+# Outputs:
+#   - assets/fonts/full/TiroDevanagariHindi-Regular.ttf
+#   - assets/fonts/full/Mukta-Regular.ttf
+#   - assets/fonts/full/Fraunces-Regular.ttf
+#   - assets/fonts/full/EBGaramond-Regular.ttf
+#   - assets/fonts/full/DMMono-Regular.ttf
+#
+# -----------------------------------------------------------------------------
+# USAGE
+# -----------------------------------------------------------------------------
+#
+#   $ bash tools/download_full_fonts.sh
+#
+# =============================================================================
+
+set -euo pipefail
+
+PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
+# Full-glyph TTFs live inside the lib_core package so both apps consume
+# them via Flutter's `packages/lib_core/...` namespace (rootBundle works).
+OUT_DIR="$PROJECT_ROOT/packages/lib_core/assets/fonts/full"
+TMP_DIR="$(mktemp -d)"
+trap 'rm -rf "$TMP_DIR"' EXIT
+
+mkdir -p "$OUT_DIR"
+
+# Pick a working Python interpreter (for varLib.instancer on variable fonts).
+if command -v python >/dev/null 2>&1 && python -c "import fontTools" >/dev/null 2>&1; then
+  PYBIN="python"
+elif command -v python3 >/dev/null 2>&1 && python3 -c "import fontTools" >/dev/null 2>&1; then
+  PYBIN="python3"
+else
+  echo "ERROR: no Python with fontTools found. Run: pip install fonttools brotli zopfli"
+  exit 1
+fi
+
+echo "============================================================"
+echo "Yugma Dukaan full-glyph font download (PDF use)"
+echo "Out: $OUT_DIR"
+echo "============================================================"
+
+# Static-source fonts — copy as-is.
+declare -A STATIC_FONTS=(
+  ["TiroDevanagariHindi-Regular"]="https://github.com/google/fonts/raw/main/ofl/tirodevanagarihindi/TiroDevanagariHindi-Regular.ttf"
+  ["Mukta-Regular"]="https://github.com/google/fonts/raw/main/ofl/mukta/Mukta-Regular.ttf"
+  ["DMMono-Regular"]="https://github.com/google/fonts/raw/main/ofl/dmmono/DMMono-Regular.ttf"
+)
+
+# Variable-source fonts — instance to Regular weight (wght=400).
+declare -A VARIABLE_FONTS=(
+  ["Fraunces-Regular"]="https://github.com/google/fonts/raw/main/ofl/fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf"
+  ["EBGaramond-Regular"]="https://github.com/google/fonts/raw/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf"
+)
+
+for font in "${!STATIC_FONTS[@]}"; do
+  url="${STATIC_FONTS[$font]}"
+  out="$OUT_DIR/${font}.ttf"
+  echo ""
+  echo "--- $font (static) ---"
+  if ! curl -sSL -o "$out" "$url"; then
+    echo "FAILED to download $font — skipping"
+    continue
+  fi
+  size="$(stat -c '%s' "$out" 2>/dev/null || stat -f '%z' "$out")"
+  printf 'Full TTF: %s bytes (%s KB)\n' "$size" "$((size / 1024))"
+done
+
+for font in "${!VARIABLE_FONTS[@]}"; do
+  url="${VARIABLE_FONTS[$font]}"
+  src_var="$TMP_DIR/${font}.var.ttf"
+  out="$OUT_DIR/${font}.ttf"
+  echo ""
+  echo "--- $font (variable, instancing wght=400) ---"
+  if ! curl -sSL -o "$src_var" "$url"; then
+    echo "FAILED to download $font — skipping"
+    continue
+  fi
+  "$PYBIN" -m fontTools.varLib.instancer \
+    -o "$out" \
+    "$src_var" \
+    "wght=400" >/dev/null
+  size="$(stat -c '%s' "$out" 2>/dev/null || stat -f '%z' "$out")"
+  printf 'Static TTF: %s bytes (%s KB)\n' "$size" "$((size / 1024))"
+done
+
+echo ""
+echo "============================================================"
+echo "Full-glyph TTFs ready at: $OUT_DIR"
+echo "Loaded at runtime via rootBundle.load() for invoice PDF generation."
+echo "============================================================"
diff --git a/tools/generate_devanagari_subset.sh b/tools/generate_devanagari_subset.sh
index fc6fcd4..7f340ae 100644
--- a/tools/generate_devanagari_subset.sh
+++ b/tools/generate_devanagari_subset.sh
@@ -70,11 +70,30 @@
 set -euo pipefail
 
 PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
-OUT_DIR="$PROJECT_ROOT/assets/fonts/subset"
+# Two output destinations:
+#   - TTF goes into the lib_core package so Flutter's pubspec fonts: block
+#     (declared in each app) can reach it via `packages/lib_core/...`.
+#   - WOFF2 stays at the project-root mirror so the marketing site's A4
+#     copy step (apps/marketing_site/public/fonts/) has a stable source.
+OUT_DIR_TTF="$PROJECT_ROOT/packages/lib_core/assets/fonts/subset"
+OUT_DIR_WOFF2="$PROJECT_ROOT/assets/fonts/subset"
+OUT_DIR="$OUT_DIR_WOFF2" # back-compat var for log lines below
 TMP_DIR="$(mktemp -d)"
 trap 'rm -rf "$TMP_DIR"' EXIT
 
-mkdir -p "$OUT_DIR"
+mkdir -p "$OUT_DIR_TTF" "$OUT_DIR_WOFF2"
+
+# Pick a working Python interpreter. The Microsoft Store stub `python3` on
+# Windows is not callable, so prefer `python` if available.
+if command -v python >/dev/null 2>&1 && python -c "import fontTools" >/dev/null 2>&1; then
+  PYBIN="python"
+elif command -v python3 >/dev/null 2>&1 && python3 -c "import fontTools" >/dev/null 2>&1; then
+  PYBIN="python3"
+else
+  echo "ERROR: no Python with fontTools found. Run: pip install fonttools brotli zopfli"
+  exit 1
+fi
+echo "Using Python: $PYBIN ($($PYBIN --version))"
 
 echo "============================================================"
 echo "Yugma Dukaan font subset pipeline"
@@ -87,12 +106,14 @@ echo "============================================================"
 # These are canonical Google Fonts repository raw URLs. If any URL 404s
 # because Google moved the font, update the URL and the SHA (if tracked).
 
+#
+# Devanagari + DMMono only. Latin fonts (Fraunces, EB Garamond) live in
+# the sibling `generate_latin_subset.sh` because they need a wider glyph
+# range (Latin Basic + Extended-A) for arbitrary customer-name rendering.
 declare -A FONT_URLS=(
   ["TiroDevanagariHindi-Regular"]="https://github.com/google/fonts/raw/main/ofl/tirodevanagarihindi/TiroDevanagariHindi-Regular.ttf"
   ["Mukta-Regular"]="https://github.com/google/fonts/raw/main/ofl/mukta/Mukta-Regular.ttf"
   ["Mukta-Medium"]="https://github.com/google/fonts/raw/main/ofl/mukta/Mukta-Medium.ttf"
-  ["Fraunces-Regular"]="https://github.com/google/fonts/raw/main/ofl/fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Csoft%2Cwght%5D.ttf"
-  ["EBGaramond-Regular"]="https://github.com/google/fonts/raw/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf"
   ["DMMono-Regular"]="https://github.com/google/fonts/raw/main/ofl/dmmono/DMMono-Regular.ttf"
 )
 
@@ -131,8 +152,10 @@ fi
 
 echo "Extracting glyphs from strings files..."
 SOURCE_GLYPHS="$(cat "$STRINGS_HI" "$STRINGS_EN" | \
-  python3 -c "
-import sys, unicodedata
+  "$PYBIN" -c "
+import sys
+sys.stdin.reconfigure(encoding='utf-8')
+sys.stdout.reconfigure(encoding='utf-8')
 chars = set()
 for line in sys.stdin:
     for ch in line:
@@ -143,13 +166,15 @@ print(''.join(sorted(chars)))
 
 GLYPH_FILE="$TMP_DIR/glyphs.txt"
 printf '%s%s%s' "$SOURCE_GLYPHS" "$DEVANAGARI_COMMON_GLYPHS" "$LATIN_GLYPHS" \
-  | python3 -c "
+  | "$PYBIN" -c "
 import sys
+sys.stdin.reconfigure(encoding='utf-8')
+sys.stdout.reconfigure(encoding='utf-8')
 chars = set(sys.stdin.read())
 print(''.join(sorted(chars)), end='')
 " > "$GLYPH_FILE"
 
-GLYPH_COUNT="$(python3 -c "import sys; print(len(open('$GLYPH_FILE').read()))")"
+GLYPH_COUNT="$("$PYBIN" -c "import sys; print(len(open(sys.argv[1], encoding='utf-8').read()))" "$GLYPH_FILE")"
 echo "Total unique glyphs to subset: $GLYPH_COUNT"
 
 # -----------------------------------------------------------------------------
@@ -164,10 +189,15 @@ fi
 TOTAL_DEV_BYTES=0
 TOTAL_EN_BYTES=0
 
+# Emit BOTH .woff2 (for marketing-site self-hosting via @font-face) AND
+# .ttf (for Flutter pubspec `fonts:` block — Flutter does not support
+# woff2 in pubspec). The TTF carries the SAME glyph subset, so the
+# bundle stays under PRD I6.9 AC #4 budget.
 for font in "${!FONT_URLS[@]}"; do
   url="${FONT_URLS[$font]}"
   src_ttf="$TMP_DIR/${font}.ttf"
-  out_woff2="$OUT_DIR/${font}.woff2"
+  out_woff2="$OUT_DIR_WOFF2/${font}.woff2"
+  out_ttf="$OUT_DIR_TTF/${font}.ttf"
 
   echo ""
   echo "--- $font ---"
@@ -177,6 +207,7 @@ for font in "${!FONT_URLS[@]}"; do
     continue
   fi
 
+  # Subset → woff2 (marketing site)
   pyftsubset "$src_ttf" \
     --text-file="$GLYPH_FILE" \
     --output-file="$out_woff2" \
@@ -184,18 +215,30 @@ for font in "${!FONT_URLS[@]}"; do
     --with-zopfli \
     --no-hinting \
     --desubroutinize \
-    --drop-tables+=DSIG,GSUB,GPOS \
+    --drop-tables+=DSIG \
     --layout-features='*'
 
-  size="$(stat -c '%s' "$out_woff2" 2>/dev/null || stat -f '%z' "$out_woff2")"
-  printf 'Subset size: %s bytes (%s KB)\n' "$size" "$((size / 1024))"
+  # Subset → TTF (Flutter pubspec). Same glyphs, no flavor flag = SFNT/TTF.
+  pyftsubset "$src_ttf" \
+    --text-file="$GLYPH_FILE" \
+    --output-file="$out_ttf" \
+    --no-hinting \
+    --desubroutinize \
+    --drop-tables+=DSIG \
+    --layout-features='*'
 
+  size_woff2="$(stat -c '%s' "$out_woff2" 2>/dev/null || stat -f '%z' "$out_woff2")"
+  size_ttf="$(stat -c '%s' "$out_ttf" 2>/dev/null || stat -f '%z' "$out_ttf")"
+  printf 'Subset woff2: %s bytes (%s KB)\n' "$size_woff2" "$((size_woff2 / 1024))"
+  printf 'Subset ttf:   %s bytes (%s KB)\n' "$size_ttf" "$((size_ttf / 1024))"
+
+  # Budget tracked against woff2 (the bundle wire format for marketing).
   case "$font" in
     TiroDevanagariHindi-*|Mukta-*)
-      TOTAL_DEV_BYTES=$((TOTAL_DEV_BYTES + size))
+      TOTAL_DEV_BYTES=$((TOTAL_DEV_BYTES + size_woff2))
       ;;
-    Fraunces-*|EBGaramond-*|DMMono-*)
-      TOTAL_EN_BYTES=$((TOTAL_EN_BYTES + size))
+    DMMono-*)
+      TOTAL_EN_BYTES=$((TOTAL_EN_BYTES + size_woff2))
       ;;
   esac
 done
@@ -206,22 +249,23 @@ done
 
 echo ""
 echo "============================================================"
-echo "Budget check vs PRD I6.9 AC #4:"
-printf '  Devanagari pair: %s bytes (%s KB) — budget 102400 (100 KB)\n' \
+echo "Budget check vs PRD I6.9 AC #4 (woff2 wire-format sizes):"
+printf '  Devanagari pair (Tiro + Mukta x2): %s bytes (%s KB) — budget 102400 (100 KB)\n' \
   "$TOTAL_DEV_BYTES" "$((TOTAL_DEV_BYTES / 1024))"
-printf '  English + mono: %s bytes (%s KB) — budget 61440 (60 KB)\n' \
+printf '  DM Mono (numerals): %s bytes (%s KB) — informational\n' \
   "$TOTAL_EN_BYTES" "$((TOTAL_EN_BYTES / 1024))"
 
 if [[ $TOTAL_DEV_BYTES -gt 102400 ]]; then
   echo "  WARNING: Devanagari pair exceeds 100 KB budget"
 fi
-if [[ $TOTAL_EN_BYTES -gt 61440 ]]; then
-  echo "  WARNING: English + mono pair exceeds 60 KB budget"
-fi
+echo "============================================================"
+echo "Latin pair (Fraunces + EB Garamond) handled by generate_latin_subset.sh"
 echo "============================================================"
 
 echo ""
 echo "Subset files written to: $OUT_DIR"
+echo "  *.woff2 — for marketing-site @font-face self-hosting"
+echo "  *.ttf   — for Flutter pubspec.yaml fonts: block"
 echo "Commit these files to assets/fonts/subset/ and reference them"
 echo "from apps/customer_app/pubspec.yaml + apps/shopkeeper_app/pubspec.yaml"
 echo "under the flutter.fonts section."
diff --git a/tools/generate_latin_subset.sh b/tools/generate_latin_subset.sh
new file mode 100644
index 0000000..32fa530
--- /dev/null
+++ b/tools/generate_latin_subset.sh
@@ -0,0 +1,206 @@
+#!/usr/bin/env bash
+# =============================================================================
+# generate_latin_subset.sh
+# -----------------------------------------------------------------------------
+# Subset Fraunces and EB Garamond to a wider Latin glyph range than the
+# Devanagari script uses. Per the project's font strategy:
+#
+#   - generate_devanagari_subset.sh handles Tiro + Mukta + DM Mono with a
+#     narrow glyph set scraped from strings_*.dart.
+#   - THIS script handles Fraunces + EB Garamond (English display + body)
+#     with the FULL Latin Basic + Latin-1 Supplement + Latin Extended-A
+#     range, so customer-name rendering survives anything a Latin script
+#     can throw at it (diacritics, eastern European names, etc.).
+#
+# Per PRD I6.9 AC #4 budget the Latin trio (Fraunces R + Fraunces M +
+# EB Garamond R) must fit ≤ 60 KB combined as woff2. With ≤ 30 KB per
+# file we have a comfortable margin.
+#
+# Per Brief Constraint 4 these are the ONLY permitted English fonts.
+# All sourced from Google Fonts under Open Font License — zero cost.
+#
+# Outputs (woff2 + ttf, both formats, same glyph subset):
+#   - assets/fonts/subset/Fraunces-Regular.woff2     + .ttf
+#   - assets/fonts/subset/Fraunces-Medium.woff2      + .ttf
+#   - assets/fonts/subset/EBGaramond-Regular.woff2   + .ttf
+#
+# -----------------------------------------------------------------------------
+# PREREQUISITES
+# -----------------------------------------------------------------------------
+#
+#   pip install fonttools brotli zopfli
+#
+# -----------------------------------------------------------------------------
+# USAGE
+# -----------------------------------------------------------------------------
+#
+#   $ cd <project-root>
+#   $ bash tools/generate_latin_subset.sh
+#
+# =============================================================================
+
+set -euo pipefail
+
+PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
+# Mirror destinations — see generate_devanagari_subset.sh header.
+OUT_DIR_TTF="$PROJECT_ROOT/packages/lib_core/assets/fonts/subset"
+OUT_DIR_WOFF2="$PROJECT_ROOT/assets/fonts/subset"
+OUT_DIR="$OUT_DIR_WOFF2"
+TMP_DIR="$(mktemp -d)"
+trap 'rm -rf "$TMP_DIR"' EXIT
+
+mkdir -p "$OUT_DIR_TTF" "$OUT_DIR_WOFF2"
+
+# Pick a working Python interpreter.
+if command -v python >/dev/null 2>&1 && python -c "import fontTools" >/dev/null 2>&1; then
+  PYBIN="python"
+elif command -v python3 >/dev/null 2>&1 && python3 -c "import fontTools" >/dev/null 2>&1; then
+  PYBIN="python3"
+else
+  echo "ERROR: no Python with fontTools found. Run: pip install fonttools brotli zopfli"
+  exit 1
+fi
+
+if ! command -v pyftsubset >/dev/null 2>&1; then
+  echo "ERROR: pyftsubset not found. Run: pip install fonttools brotli zopfli"
+  exit 1
+fi
+
+echo "============================================================"
+echo "Yugma Dukaan Latin font subset pipeline (Fraunces + EBGaramond)"
+echo "Out: $OUT_DIR"
+echo "Python: $PYBIN ($($PYBIN --version))"
+echo "============================================================"
+
+# -----------------------------------------------------------------------------
+# Source URLs — Google Fonts upstream variable TTF
+# -----------------------------------------------------------------------------
+# Fraunces and EB Garamond are shipped as variable fonts only — no static/
+# folder exists in the upstream repo. We pin the axis values per output
+# (wght=400 for Regular, wght=500 for Medium) via pyftsubset --variations
+# below. Other Fraunces axes (SOFT, WONK, opsz) are pinned to defaults.
+declare -A FONT_URLS=(
+  ["Fraunces-Regular"]="https://github.com/google/fonts/raw/main/ofl/fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf"
+  ["Fraunces-Medium"]="https://github.com/google/fonts/raw/main/ofl/fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf"
+  ["EBGaramond-Regular"]="https://github.com/google/fonts/raw/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf"
+)
+
+# Per-instance variation pinning. Each entry is a comma-separated list
+# of axis=value assignments passed to pyftsubset --variations. Other
+# axes are dropped (instanced at their defaults) implicitly.
+declare -A FONT_VARIATIONS=(
+  ["Fraunces-Regular"]="wght=400"
+  ["Fraunces-Medium"]="wght=500"
+  ["EBGaramond-Regular"]="wght=400"
+)
+
+# -----------------------------------------------------------------------------
+# Glyph range — Latin Basic + Latin-1 Supplement + Latin Extended-A
+# -----------------------------------------------------------------------------
+# Codepoint-based subsetting via --unicodes. This is wider than the
+# Devanagari script's text-file approach because we don't know what
+# names will appear in customer-facing UI (Müller, Søren, Łucja, Çağlar,
+# all valid Latin names).
+#
+#   U+0020 – U+007E  Basic Latin (printable ASCII)
+#   U+00A0 – U+00FF  Latin-1 Supplement (Western European diacritics)
+#   U+0100 – U+017F  Latin Extended-A (Eastern European, Turkish, etc.)
+#   U+2010 – U+2027  General punctuation (em/en dash, ellipsis, quotes)
+#   U+20A0 – U+20CF  Currency symbols (₹ rupee at U+20B9)
+#   U+2122           ™ trademark (tile-only, but cheap)
+
+UNICODES="U+0020-007E,U+00A0-00FF,U+0100-017F,U+2010-2027,U+20A0-20CF,U+2122"
+
+# -----------------------------------------------------------------------------
+# Subset each font → woff2 + ttf
+# -----------------------------------------------------------------------------
+
+TOTAL_BYTES=0
+PER_FILE_BUDGET=$((30 * 1024))   # 30 KB per file (woff2)
+
+declare -A SRC_CACHE=()  # cache downloads (Fraunces R + M share source)
+
+for font in "${!FONT_URLS[@]}"; do
+  url="${FONT_URLS[$font]}"
+  src_var="$TMP_DIR/${font}.src.ttf"
+  src_static="$TMP_DIR/${font}.static.ttf"
+  out_woff2="$OUT_DIR_WOFF2/${font}.woff2"
+  out_ttf="$OUT_DIR_TTF/${font}.ttf"
+
+  echo ""
+  echo "--- $font ---"
+
+  # Cache by URL — Fraunces R and Fraunces M share the same upstream file.
+  cache_key="$(echo "$url" | sha1sum | awk '{print $1}')"
+  if [[ -n "${SRC_CACHE[$cache_key]:-}" ]]; then
+    cp "${SRC_CACHE[$cache_key]}" "$src_var"
+    echo "Reusing cached download for $font"
+  else
+    echo "Downloading $url"
+    if ! curl -sSL -o "$src_var" "$url"; then
+      echo "FAILED to download $font — skipping"
+      continue
+    fi
+    SRC_CACHE[$cache_key]="$src_var"
+  fi
+
+  # Step 1 — instance variable font to a static at the chosen axis values.
+  # Convert FONT_VARIATIONS comma-separated `wght=400,opsz=12` to space-
+  # separated args for varLib.instancer.
+  variations="${FONT_VARIATIONS[$font]}"
+  IFS=',' read -ra var_parts <<< "$variations"
+  "$PYBIN" -m fontTools.varLib.instancer \
+    -o "$src_static" \
+    "$src_var" \
+    "${var_parts[@]}" >/dev/null
+
+  # Step 2a — subset → woff2 (marketing-site @font-face).
+  pyftsubset "$src_static" \
+    --unicodes="$UNICODES" \
+    --output-file="$out_woff2" \
+    --flavor=woff2 \
+    --with-zopfli \
+    --no-hinting \
+    --desubroutinize \
+    --drop-tables+=DSIG \
+    --layout-features='*'
+
+  # Step 2b — subset → ttf (Flutter pubspec).
+  pyftsubset "$src_static" \
+    --unicodes="$UNICODES" \
+    --output-file="$out_ttf" \
+    --no-hinting \
+    --desubroutinize \
+    --drop-tables+=DSIG \
+    --layout-features='*'
+
+  size_woff2="$(stat -c '%s' "$out_woff2" 2>/dev/null || stat -f '%z' "$out_woff2")"
+  size_ttf="$(stat -c '%s' "$out_ttf" 2>/dev/null || stat -f '%z' "$out_ttf")"
+  printf 'Subset woff2: %s bytes (%s KB)\n' "$size_woff2" "$((size_woff2 / 1024))"
+  printf 'Subset ttf:   %s bytes (%s KB)\n' "$size_ttf" "$((size_ttf / 1024))"
+
+  if [[ $size_woff2 -gt $PER_FILE_BUDGET ]]; then
+    printf '  WARNING: %s.woff2 exceeds per-file 30 KB budget\n' "$font"
+  fi
+
+  TOTAL_BYTES=$((TOTAL_BYTES + size_woff2))
+done
+
+# -----------------------------------------------------------------------------
+# Budget check vs PRD I6.9 AC #4
+# -----------------------------------------------------------------------------
+
+echo ""
+echo "============================================================"
+echo "Budget check vs PRD I6.9 AC #4 (Latin trio woff2):"
+printf '  Fraunces + EB Garamond combined: %s bytes (%s KB) — budget 61440 (60 KB)\n' \
+  "$TOTAL_BYTES" "$((TOTAL_BYTES / 1024))"
+if [[ $TOTAL_BYTES -gt 61440 ]]; then
+  echo "  WARNING: Latin trio exceeds 60 KB budget"
+fi
+echo "============================================================"
+
+echo ""
+echo "Latin subset files written to: $OUT_DIR"
+echo "  *.woff2 — for marketing-site @font-face self-hosting"
+echo "  *.ttf   — for Flutter pubspec.yaml fonts: block"
diff --git a/tools/package.json b/tools/package.json
index ea1b546..7992ae6 100644
--- a/tools/package.json
+++ b/tools/package.json
@@ -8,6 +8,7 @@
     "build": "tsc",
     "seed:synthetic": "tsc && node dist/seed_synthetic_shop_0.js",
     "seed:flagship": "tsc && node dist/seed_flagship.js",
+    "seed-prod-catalog": "tsc && node dist/seed_prod_catalog.js",
     "test:rules": "tsc && jest --config jest.config.js",
     "lint": "eslint src --ext .ts"
   },
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .gitignore' in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
diff --git a/.gitignore b/.gitignore
index 7b0e4ee..fe56b0d 100644
--- a/.gitignore
+++ b/.gitignore
@@ -101,6 +101,16 @@ marketing-site-*.png
 .tmp-*/
 tools/.tmp-*/
 
+# -------- Flutter package-asset mirror --------
+# Flutter materializes package-namespaced assets (referenced via
+# `packages/<name>/...`) into apps/<app>/packages/<name>/... at build/test
+# time. The canonical fonts live in packages/lib_core/assets/ — these are
+# build artifacts that must never be committed.
+apps/*/packages/
+# Older Flutter modes also mirror parent-relative paths into apps/<app>/assets/.
+apps/customer_app/assets/
+apps/shopkeeper_app/assets/
+
 # -------- Troubleshooting screenshots --------
 # Per project lead: snap_*.png are local troubleshooting captures, not
 # meaningful as commits. Pattern matches at any depth.
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path apps/customer_app,apps/shopkeeper_app -Filter pubspec.lock | ForEach-Object { $_.FullName }; git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/pubspec.lock apps/shopkeeper_app/pubspec.lock' in C:\Alok\Business Projects\Almira-Project
 succeeded in 533ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\pubspec.lock
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/customer_app/pubspec.lock -Pattern '"'^  crypto:'"' -Context 0,5; Select-String -Path apps/shopkeeper_app/pubspec.lock -Pattern '"'^  url_launcher:'"' -Context 0,6" in C:\Alok\Business Projects\Almira-Project
 succeeded in 545ms:

> apps\customer_app\pubspec.lock:340:  crypto:
  apps\customer_app\pubspec.lock:341:    dependency: "direct main"
  apps\customer_app\pubspec.lock:342:    description:
  apps\customer_app\pubspec.lock:343:      name: crypto
  apps\customer_app\pubspec.lock:344:      sha256: c8ea0233063ba03258fbcf2ca4d6dadfefe14f02fab57702265467a19f27fadf
  apps\customer_app\pubspec.lock:345:      url: "https://pub.dev"
> apps\shopkeeper_app\pubspec.lock:1516:  url_launcher:
  apps\shopkeeper_app\pubspec.lock:1517:    dependency: "direct main"
  apps\shopkeeper_app\pubspec.lock:1518:    description:
  apps\shopkeeper_app\pubspec.lock:1519:      name: url_launcher
  apps\shopkeeper_app\pubspec.lock:1520:      sha256: f6a7e5c4835bb4e3026a04793a4199ca2d14c739ec378fdfe23fc8075d0439f8
  apps\shopkeeper_app\pubspec.lock:1521:      url: "https://pub.dev"
  apps\shopkeeper_app\pubspec.lock:1522:    source: hosted



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T20:30:54.254140Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120235 milliseconds

 exited 124 in 120235ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Process | Where-Object { $_.ProcessName -match '"'dart|flutter' } | Select-Object Id,ProcessName,CPU,StartTime" in C:\Alok\Business Projects\Almira-Project
 succeeded in 496ms:

   Id ProcessName         CPU StartTime          
   -- -----------         --- ---------          
28948 dart           0.140625 5/7/2026 4:21:16 PM
29436 dart                                       
33964 dartaotruntime 0.609375 5/7/2026 4:21:17 PM



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/test/features/auth/dpdp_consent_test.dart | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 466ms:
diff --git a/apps/customer_app/test/features/auth/dpdp_consent_test.dart b/apps/customer_app/test/features/auth/dpdp_consent_test.dart
new file mode 100644
index 0000000..5de6672
--- /dev/null
+++ b/apps/customer_app/test/features/auth/dpdp_consent_test.dart
@@ -0,0 +1,391 @@
+// =============================================================================
+// DPDP consent gate — pump-the-commit-screen test (Phase A5).
+//
+// Per the A5 brief, this exercises the consent gate end-to-end:
+//   1. Bottom sheet appears when commit is tapped without prior consent
+//   2. Tapping "OTP Confirm करें" writes a consent doc + advances the flow
+//      to the OTP entry stage (i.e., requestPhoneVerification path is now
+//      reachable)
+//   3. Tapping "सिर्फ़ देखें" suppresses any OTP request — flow stays idle
+//
+// Implementation note: the A5 brief asked for `integration_test/` and a
+// Firebase emulator. Customer_app has no integration_test driver wired up
+// (no `flutter drive` infra, no emulator config in CI), and putting a
+// widget test under integration_test/ forces Flutter to look for a device.
+// Filed under test/features/auth/ to match the existing pattern (see
+// payment_controller_test.dart). The fake_cloud_firestore exercises the
+// repo contract end-to-end; the cross-tenant integrity test (Part D)
+// covers the rule layer separately.
+//
+// Run with: cd apps/customer_app && flutter test test/features/auth/dpdp_consent_test.dart
+// =============================================================================
+
+import 'dart:async';
+
+import 'package:cloud_firestore/cloud_firestore.dart';
+import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
+import 'package:flutter/material.dart';
+import 'package:flutter_riverpod/flutter_riverpod.dart';
+import 'package:flutter_test/flutter_test.dart';
+import 'package:lib_core/lib_core.dart';
+
+import 'package:customer_app/features/auth/consent_repo.dart';
+import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
+import 'package:customer_app/features/project/commit_screen.dart';
+import 'package:customer_app/features/project/draft_controller.dart';
+import 'package:customer_app/main.dart';
+
+const _shopId = 'sunil-trading-company';
+const _customerUid = 'cust-test-uid';
+const _projectId = 'project-test-id';
+
+void main() {
+  // Bind the Flutter test instance binding so MediaQuery has a useful size.
+  TestWidgetsFlutterBinding.ensureInitialized();
+
+  late FakeFirebaseFirestore firestore;
+  late _StubAuthProvider authProvider;
+  late AppStringsHi strings;
+
+  setUp(() async {
+    firestore = FakeFirebaseFirestore();
+    authProvider = _StubAuthProvider(
+      const AppUser(
+        uid: _customerUid,
+        tier: AuthTier.anonymous,
+        isAnonymous: true,
+        isPhoneVerified: false,
+      ),
+    );
+    strings = const AppStringsHi();
+
+    // Seed a draft project so DraftController.build returns a non-empty
+    // draft and the order-summary commit button renders.
+    await firestore
+        .collection('shops')
+        .doc(_shopId)
+        .collection('projects')
+        .doc(_projectId)
+        .set({
+      'projectId': _projectId,
+      'shopId': _shopId,
+      'customerId': _customerUid,
+      'customerUid': _customerUid,
+      'state': 'draft',
+      'totalAmount': 18000,
+      'amountReceivedByShop': 0,
+      'lineItems': <Map<String, dynamic>>[
+        {
+          'lineItemId': 'li-1',
+          'skuId': 'sku-1',
+          'skuName': 'अलमारी',
+          'quantity': 1,
+          'unitPriceInr': 18000,
+        },
+      ],
+      'createdAt': Timestamp.fromDate(DateTime(2026, 5, 1)),
+    });
+  });
+
+  Future<void> pumpCommitScreen(WidgetTester tester) async {
+    // Use a fixed surface size so the bottom sheet has room to render
+    // its 60% max-height constraint.
+    tester.view.physicalSize = const Size(1080, 1920);
+    tester.view.devicePixelRatio = 3.0;
+    addTearDown(tester.view.resetPhysicalSize);
+    addTearDown(tester.view.resetDevicePixelRatio);
+
+    await tester.pumpWidget(
+      ProviderScope(
+        overrides: [
+          shopIdProviderProvider
+              .overrideWithValue(const ShopIdProvider(_shopId)),
+          authProviderInstanceProvider.overrideWithValue(authProvider),
+          consentRepoProvider.overrideWithValue(
+            ConsentRepo(
+              firestore: firestore,
+              shopIdProvider: const ShopIdProvider(_shopId),
+            ),
+          ),
+          // Stub the draft controller — the production version reads
+          // FirebaseFirestore.instance directly which is unconfigured in
+          // tests. We just need a non-empty draft so the order-summary
+          // commit button renders.
+          draftControllerProvider.overrideWith(_StubDraftController.new),
+        ],
+        child: MaterialApp(
+          theme: ThemeData(
+            useMaterial3: true,
+            extensions: [
+              YugmaThemeExtension.fromTokens(
+                ShopThemeTokens.sunilTradingCompanyDefault(),
+              ),
+            ],
+          ),
+          home: CommitScreen(
+            projectId: _projectId,
+            strings: strings,
+          ),
+        ),
+      ),
+    );
+    // Let DraftController.build resolve its async query against the fake.
+    await tester.pumpAndSettle();
+  }
+
+  testWidgets(
+      'commit tap shows DPDP sheet when no prior consent — accept records doc',
+      (tester) async {
+    await pumpCommitScreen(tester);
+
+    // Order summary visible — the oxblood commit button reads "ऑर्डर पक्का कीजिए".
+    // The same string is also the AppBar title, so we look for the button widget directly.
+    expect(
+      find.widgetWithText(ElevatedButton, strings.commitButtonPakka),
+      findsOneWidget,
+    );
+
+    await tester.tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
+    await tester.pumpAndSettle();
+
+    // Sheet primary CTA is visible.
+    expect(find.text('OTP Confirm करें'), findsOneWidget);
+    expect(find.text('सिर्फ़ देखें'), findsOneWidget);
+
+    await tester.tap(find.text('OTP Confirm करें'));
+    await tester.pumpAndSettle();
+
+    // Consent log doc was written under the customer.
+    final consentDocs = await firestore
+        .collection('shops')
+        .doc(_shopId)
+        .collection('customers')
+        .doc(_customerUid)
+        .collection('consentLog')
+        .get();
+    expect(consentDocs.docs, hasLength(1));
+    final stored = consentDocs.docs.first.data();
+    expect(stored['version'], kDpdpConsentNoticeVersion);
+    expect(stored['locale'], 'hi');
+    expect(stored['noticeHash'], isA<String>());
+    expect((stored['noticeHash'] as String).length, 64); // sha256 hex
+
+    // After accept, the controller advances to enteringPhone — the bhaiya
+    // framing copy from CommitController is now on screen.
+    expect(find.text(strings.otpPromptBhaiyaNeedsIt), findsOneWidget);
+  });
+
+  testWidgets(
+      'commit tap shows DPDP sheet when no prior consent — decline blocks OTP',
+      (tester) async {
+    await pumpCommitScreen(tester);
+
+    await tester.tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
+    await tester.pumpAndSettle();
+    expect(find.text('सिर्फ़ देखें'), findsOneWidget);
+
+    await tester.tap(find.text('सिर्फ़ देखें'));
+    await tester.pumpAndSettle();
+
+    // Snackbar surfaced.
+    expect(find.text('OTP ज़रूरी है ख़रीदारी के लिए'), findsOneWidget);
+
+    // No consent doc written.
+    final consentDocs = await firestore
+        .collection('shops')
+        .doc(_shopId)
+        .collection('customers')
+        .doc(_customerUid)
+        .collection('consentLog')
+        .get();
+    expect(consentDocs.docs, isEmpty);
+
+    // No OTP request was made — phone-prompt copy is NOT visible; the
+    // order-summary commit button is still showing.
+    expect(find.text(strings.otpPromptBhaiyaNeedsIt), findsNothing);
+    expect(find.text(strings.commitButtonPakka), findsWidgets);
+
+    // Anonymous tier preserved.
+    expect(authProvider.requestedPhoneVerification, isFalse);
+    expect(authProvider.currentUser?.isAnonymous, isTrue);
+  });
+
+  testWidgets(
+      'commit tap skips DPDP sheet when prior consent exists in Firestore',
+      (tester) async {
+    // Pre-seed a consent record from a prior session.
+    await firestore
+        .collection('shops')
+        .doc(_shopId)
+        .collection('customers')
+        .doc(_customerUid)
+        .collection('consentLog')
+        .add({
+      'version': 'v0.1',
+      'noticeHash': 'a' * 64,
+      'locale': 'hi',
+      'consentedAt': Timestamp.fromDate(DateTime(2026, 4, 30)),
+    });
+
+    await pumpCommitScreen(tester);
+    await tester.tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
+    await tester.pumpAndSettle();
+
+    // Sheet did NOT appear — flow advanced straight to phone-entry copy.
+    expect(find.text('OTP Confirm करें'), findsNothing);
+    expect(find.text(strings.otpPromptBhaiyaNeedsIt), findsOneWidget);
+
+    // No NEW consent doc was written (still 1 from the seed).
+    final consentDocs = await firestore
+        .collection('shops')
+        .doc(_shopId)
+        .collection('customers')
+        .doc(_customerUid)
+        .collection('consentLog')
+        .get();
+    expect(consentDocs.docs, hasLength(1));
+  });
+
+  test('ConsentRepo.recordConsent writes notice hash + version + locale',
+      () async {
+    final repo = ConsentRepo(
+      firestore: firestore,
+      shopIdProvider: const ShopIdProvider(_shopId),
+    );
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/test/features/auth/dpdp_consent_test.dart | Select-Object -Skip 260 -First 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 531ms:
+    await repo.recordConsent(
+      shopId: _shopId,
+      uid: _customerUid,
+      version: kDpdpConsentNoticeVersion,
+      noticeText: kDpdpConsentNoticeText,
+    );
+    final logs = await firestore
+        .collection('shops')
+        .doc(_shopId)
+        .collection('customers')
+        .doc(_customerUid)
+        .collection('consentLog')
+        .get();
+    expect(logs.docs, hasLength(1));
+    final data = logs.docs.first.data();
+    expect(data['version'], kDpdpConsentNoticeVersion);
+    expect(data['locale'], 'hi');
+    expect((data['noticeHash'] as String).length, 64);
+  });
+
+  test('ConsentRepo.hasConsented returns false until first record', () async {
+    final repo = ConsentRepo(
+      firestore: firestore,
+      shopIdProvider: const ShopIdProvider(_shopId),
+    );
+    expect(await repo.hasConsented(_shopId, _customerUid), isFalse);
+    await repo.recordConsent(
+      shopId: _shopId,
+      uid: _customerUid,
+      version: kDpdpConsentNoticeVersion,
+      noticeText: kDpdpConsentNoticeText,
+    );
+    expect(await repo.hasConsented(_shopId, _customerUid), isTrue);
+  });
+}
+
+// -----------------------------------------------------------------------------
+// Test doubles
+// -----------------------------------------------------------------------------
+
+/// Stand-in DraftController that returns a fixed non-empty draft so the
+/// commit screen renders the order summary + commit button without needing
+/// a Firestore round-trip.
+class _StubDraftController extends AsyncNotifier<DraftState>
+    implements DraftController {
+  @override
+  Future<DraftState> build() async {
+    final project = Project(
+      projectId: _projectId,
+      shopId: _shopId,
+      customerId: _customerUid,
+      customerUid: _customerUid,
+      state: ProjectState.draft,
+      lineItems: const [
+        LineItem(
+          lineItemId: 'li-1',
+          skuId: 'sku-1',
+          skuName: 'अलमारी',
+          quantity: 1,
+          unitPriceInr: 18000,
+        ),
+      ],
+      createdAt: DateTime(2026, 5, 1),
+    );
+    return DraftState(project: project, lineItems: project.lineItems);
+  }
+
+  @override
+  Future<bool> addSku(InventorySku sku) async => false;
+  @override
+  Future<void> removeLineItem(String lineItemId) async {}
+  @override
+  Future<void> updateQuantity(String lineItemId, int newQuantity) async {}
+  @override
+  Future<void> undoRemoveLineItem(LineItem item) async {}
+  @override
+  Future<void> cancelDraft() async {}
+}
+
+/// Minimal AuthProvider stub for the consent gate. Only `currentUser` and
+/// `authStateChanges` are exercised by the screen under test; the OTP
+/// methods record the fact they were called so the decline-path test can
+/// assert non-invocation.
+class _StubAuthProvider implements AuthProvider {
+  _StubAuthProvider(AppUser? user) : _user = user;
+
+  AppUser? _user;
+  bool requestedPhoneVerification = false;
+  final _controller = StreamController<AppUser?>.broadcast();
+
+  @override
+  AppUser? get currentUser => _user;
+
+  @override
+  Stream<AppUser?> get authStateChanges => _controller.stream;
+
+  @override
+  Future<AppUser> signInAnonymous() async {
+    _user ??= const AppUser(
+      uid: _customerUid,
+      tier: AuthTier.anonymous,
+      isAnonymous: true,
+      isPhoneVerified: false,
+    );
+    _controller.add(_user);
+    return _user!;
+  }
+
+  @override
+  Future<PhoneVerificationResult> requestPhoneVerification(
+    String phoneE164,
+  ) async {
+    requestedPhoneVerification = true;
+    return const PhoneVerificationResult(
+      verificationId: 'fake-verification',
+      codeExpiry: Duration(seconds: 60),
+    );
+  }
+
+  @override
+  Future<AppUser> confirmPhoneVerification(
+    String verificationId,
+    String code,
+  ) async {
+    throw UnimplementedError();
+  }
+
+  @override
+  Future<AppUser> signInWithGoogle() async => throw UnimplementedError();
+
+  @override
+  Future<void> signOut() async {}
+
+  @override
+  Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false}) =>
+      Future.value(<String, dynamic>{});
+}
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts | Select-Object -First 300' in C:\Alok\Business Projects\Almira-Project
 succeeded in 462ms:
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index b1554c4..b4c52f9 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -30,6 +30,7 @@ import {
   initializeTestEnvironment,
   RulesTestEnvironment,
 } from '@firebase/rules-unit-testing';
+import { serverTimestamp } from 'firebase/firestore';
 import { readFileSync } from 'fs';
 import { resolve } from 'path';
 
@@ -993,6 +994,62 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .get(),
       );
     });
+
+    // ---------------------------------------------------------------------
+    // A3 (drift §15.1.X) — canonical-path contract
+    //
+    // Background: functions/src/join_decision_circle.ts previously wrote to
+    // /shops/{shopId}/decisionCircle (camelCase singular) on the legacy
+    // phone-collision merge path while every other surface — rules,
+    // customer app, this harness — uses /shops/{shopId}/decision_circles.
+    // Admin SDK bypassed rules so the CF "succeeded" but produced an
+    // unprotected ghost collection.
+    //
+    // These tests pin the contract:
+    //   1. The canonical `decision_circles` path is rules-enforced.
+    //   2. The legacy `decisionCircle` path has NO matching rule and is
+    //      therefore default-denied for clients. If a future regression
+    //      reintroduces it, no client can read what the CF wrote — the
+    //      split-brain reappears immediately, caught here.
+    //   3. Cross-tenant: shop_2 cannot read shop_1's decision_circles
+    //      (extends WS5.2 to the third synthetic tenant).
+    // ---------------------------------------------------------------------
+    test('legacy /decisionCircle path has no matching rule — operator read is denied (default-deny)', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('decisionCircle') // camelCase singular — must NOT be allowed
+          .get(),
+      );
+    });
+
+    test('legacy /decisionCircle path has no matching rule — operator write is denied (default-deny)', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('decisionCircle')
+          .doc('uid_legacy_probe')
+          .set({
+            shopId: 'shop_1',
+            uid: 'uid_legacy_probe',
+          }),
+      );
+    });
+
+    test('shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)', async () => {
+      const db = ctxAsShopOperator('shop_2').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('decision_circles')
+          .get(),
+      );
+    });
   });
 
   // -------------------------------------------------------------------------
@@ -3468,4 +3525,329 @@ describe('Cross-tenant integrity (rules.test)', () => {
       );
     });
   });
+
+  // ---------------------------------------------------------------------------
+  // A5 — DPDP consent log isolation + immutability
+  //
+  // Validates the consentLog sub-collection rule added in firestore.rules
+  // alongside the customer_app DPDP consent gate. Covers cross-tenant read
+  // isolation (the brief's 4 acceptance cases) plus the schema/integrity
+  // tightenings layered on top of Codex's review:
+  //   - operator self-consent forbidden (callerShopId() == null gate)
+  //   - rows are immutable (update + delete forbidden)
+  //   - schema is exactly {version, noticeHash, locale, consentedAt}
+  //   - consentedAt cannot be backdated (must equal request.time)
+  //   - shopIsWritable freeze blocks new consent in deactivated shops
+  //   - parent customer doc must exist
+  // ---------------------------------------------------------------------------
+
+  describe('A5 — DPDP consent log isolation + immutability', () => {
+    const validBody = () => ({
+      version: 'v0.1',
+      noticeHash: 'a'.repeat(64),
+      locale: 'hi',
+      consentedAt: serverTimestamp(),
+    });
+
+    function ctxAsAnonCustomer(uid: string) {
+      return testEnv.authenticatedContext(uid, {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+    }
+
+    // Phone-verified customer authenticated WITHOUT a shopId custom claim —
+    // matches the actual customer auth contract on this codebase. The shared
+    // ctxAsCustomer() helper above issues a shopId claim, which is correct
+    // for the older tests it serves but violates the contract for the
+    // consent-log rule's `callerShopId() == null` gate. Defined inline here
+    // rather than fixing the shared helper to avoid disturbing the 200+
+    // existing tests that depend on its current behaviour.
+    function ctxAsPhoneCustomer(uid: string) {
+      return testEnv.authenticatedContext(uid, {
+        firebase: { sign_in_provider: 'phone' },
+      });
+    }
+
+    test('anonymous customer of shop_1 can create OWN consent record', async () => {
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertSucceeds(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add(validBody()),
+      );
+    });
+
+    test('phone-verified customer of shop_1 can create OWN consent record', async () => {
+      const db = ctxAsPhoneCustomer('cust-shop_1-uid').firestore();
+      await assertSucceeds(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add(validBody()),
+      );
+    });
+
+    test('shop_1 customer CANNOT create consent under shop_2 customer doc', async () => {
+      // The seeded cust-shop_1-uid is signed in but tries to write into the
+      // shop_2 customer's consentLog path.
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
+          )
+          .add(validBody()),
+      );
+    });
+
+    test('shop_1 customer CANNOT read shop_2 customer consentLog', async () => {
+      // Seed a consent row on shop_2 then try to read as shop_1 customer.
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .collection(
+            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'b'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
+      });
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
+          )
+          .get(),
+      );
+    });
+
+    test('shop_1 operator CAN read shop_1 customer consentLog (audit)', async () => {
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'c'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
+      });
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertSucceeds(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .get(),
+      );
+    });
+
+    test('shop_1 operator CANNOT read shop_2 customer consentLog (cross-tenant audit barrier)', async () => {
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .collection(
+            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'd'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
+      });
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
+          )
+          .get(),
+      );
+    });
+
+    test('customer can read OWN consentLog (DPDP §11 right to know)', async () => {
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'e'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
+      });
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertSucceeds(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .get(),
+      );
+    });
+
+    test('shop_1 operator CANNOT self-consent on behalf of a customer', async () => {
+      // Operator carries shopId claim — callerShopId() != null gate blocks them.
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add(validBody()),
+      );
+    });
+
+    test('consentLog rows are immutable — update is forbidden', async () => {
+      let docPath = '';
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        const ref = await ctx
+          .firestore()
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'f'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
+        docPath = ref.path;
+      });
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(db.doc(docPath).update({ noticeHash: 'tamper' }));
+    });
+
+    test('consentLog rows are immutable — delete is forbidden', async () => {
+      let docPath = '';
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        const ref = await ctx
+          .firestore()
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'g'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 300 -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
+        docPath = ref.path;
+      });
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(db.doc(docPath).delete());
+    });
+
+    test('schema enforcement — extra field is rejected', async () => {
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            ...validBody(),
+            tampered: 'audit-bypass',
+          }),
+      );
+    });
+
+    test('schema enforcement — missing field is rejected', async () => {
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            locale: 'hi',
+            consentedAt: serverTimestamp(),
+            // noticeHash deliberately omitted
+          }),
+      );
+    });
+
+    test('backdated consentedAt (client-supplied Date) is rejected', async () => {
+      // Client-supplied Date never equals server request.time, so the rule
+      // rejects any non-serverTimestamp value. Defeats REST-API forgery of
+      // historic consent evidence.
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add({
+            ...validBody(),
+            consentedAt: new Date('2020-01-01'),
+          }),
+      );
+    });
+
+    test('consent create blocked when shop is deactivated', async () => {
+      await setShopLifecycle('shop_1', 'deactivating');
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
+          )
+          .add(validBody()),
+      );
+      // Restore for subsequent tests in the same describe block — beforeEach
+      // re-seeds anyway, but explicit reset documents the post-condition.
+      await setShopLifecycle('shop_1', 'active');
+    });
+
+    test('consent create blocked when parent customer doc does not exist', async () => {
+      // No customer doc seeded for this brand-new uid; the exists() guard
+      // inside the rule should reject the write.
+      const orphanUid = 'cust-orphan-uid';
+      const db = ctxAsAnonCustomer(orphanUid).firestore();
+      await assertFails(
+        db
+          .collection(`shops/shop_1/customers/${orphanUid}/consentLog`)
+          .add(validBody()),
+      );
+    });
+
+    test('cross-shop spoof — anon customer of shop_1 cannot read consentLog under any other shop', async () => {
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .collection(
+            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
+          )
+          .add({
+            version: 'v0.1',
+            noticeHash: 'h'.repeat(64),
+            locale: 'hi',
+            consentedAt: new Date(),
+          });
+      });
+      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
+      await assertFails(
+        db
+          .collection(
+            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
+          )
+          .get(),
+      );
+    });
+  });
 });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/join_decision_circle.ts | Select-Object -First 360 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 457ms:
   1: // =============================================================================
   2: // joinDecisionCircle â€” Sprint 4, multi-device Decision Circle merge.
   3: //
   4: // HTTPS Callable (onCall). Migrates a customer from one Decision Circle
   5: // identity to another within a shop. This covers the scenario where a
   6: // family member (e.g. bhabhi) who was browsing on a separate device wants
   7: // to merge into an existing customer's Decision Circle.
   8: //
   9: // Input: { sourceUid, destUid, shopId }
  10: // Auth: caller must be sourceUid or an operator.
  11: // Behavior: Firestore transaction to atomically:
  12: //   1. Migrate Decision Circle membership document
  13: //   2. Reassign Project.customerUid from source â†’ dest
  14: //   3. Update ChatThread.participantUids arrays
  15: // Returns: { success: true }
  16: // =============================================================================
  17: 
  18: import * as admin from 'firebase-admin';
  19: import { onCall, HttpsError } from 'firebase-functions/v2/https';
  20: import { logger } from 'firebase-functions/v2';
  21: 
  22: import { verifyJoinToken, JoinTokenPayload } from './lib/hmac_join_token';
  23: 
  24: /// Audit trail constants.
  25: const AUDIT_COLLECTION = 'system';
  26: const AUDIT_DOC_ID = 'decision_circle_joins';
  27: const AUDIT_HISTORY_SUBCOLLECTION = 'history';
  28: const SYSTEM_UID = 'system_join_decision_circle';
  29: 
  30: /// Firestore batch size limit.
  31: const BATCH_SIZE = 500;
  32: 
  33: interface JoinDecisionCircleRequest {
  34:   sourceUid: string;
  35:   destUid: string;
  36:   shopId: string;
  37:   /**
  38:    * Optional (Â§15.1.A / ADR-009 v1.0.3 + Codex P1-1 backwards-compat).
  39:    * HMAC-SHA256 token minted by `generateWaMeLink`. When present and valid,
  40:    * the token-verified path runs (existing behavior). When absent, falls back
  41:    * to legacy SEC001 caller-uid-or-role check with a structured warning.
  42:    * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
  43:    */
  44:   joinToken?: string;
  45: }
  46: 
  47: export const joinDecisionCircle = onCall(
  48:   {
  49:     region: 'asia-south1',
  50:     memory: '256MiB',
  51:     timeoutSeconds: 30,
  52:     // Â§15.1.C â€” server-side App Check enforcement. Rejects calls that
  53:     // arrive without a valid App Check token; pairs with the client-side
  54:     // FirebaseAppCheck.activate() in customer_app/shopkeeper_app main.dart.
  55:     // Debug provider tokens are accepted in non-release builds.
  56:     enforceAppCheck: true,
  57:     // Â§15.1.A â€” HMAC join token verification. Wired via Firebase Secret
  58:     // Manager: set with `firebase functions:secrets:set
  59:     // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
  60:     secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  61:   },
  62:   async (request) => {
  63:     // â”€â”€ Auth check â”€â”€
  64:     if (!request.auth) {
  65:       throw new HttpsError('unauthenticated', 'Authentication required.');
  66:     }
  67: 
  68:     const data = request.data as JoinDecisionCircleRequest;
  69: 
  70:     // â”€â”€ Input validation â”€â”€
  71:     if (!data.sourceUid || typeof data.sourceUid !== 'string') {
  72:       throw new HttpsError('invalid-argument', 'sourceUid is required.');
  73:     }
  74:     if (!data.destUid || typeof data.destUid !== 'string') {
  75:       throw new HttpsError('invalid-argument', 'destUid is required.');
  76:     }
  77:     if (!data.shopId || typeof data.shopId !== 'string') {
  78:       throw new HttpsError('invalid-argument', 'shopId is required.');
  79:     }
  80:     if (data.sourceUid === data.destUid) {
  81:       throw new HttpsError(
  82:         'invalid-argument',
  83:         'sourceUid and destUid must be different.',
  84:       );
  85:     }
  86:     const { sourceUid, destUid, shopId } = data;
  87:     const callerUid = request.auth.uid;
  88: 
  89:     // Normalise joinToken â€” empty string counts as absent (Codex P1-1).
  90:     const joinToken: string | undefined =
  91:       typeof data.joinToken === 'string' && data.joinToken
  92:         ? data.joinToken
  93:         : undefined;
  94: 
  95:     // Hoisted so Phases 2 + 3 can scope queries to the token's projectId (Codex P1-2).
  96:     let tokenPayload: JoinTokenPayload | undefined;
  97: 
  98:     if (joinToken) {
  99:       // Â§15.1.A â€” Token-verified path. HMAC token verification + payload
 100:       // binding check proves the token is unforged + unexpired, and that
 101:       // it was minted FOR this specific request (matching shopId +
 102:       // originalCustomerUid).
 103:       const verifyResult = verifyJoinToken(joinToken);
 104:       if (!verifyResult.ok) {
 105:         logger.warn('joinDecisionCircle: token verification failed', {
 106:           callerUid,
 107:           shopId,
 108:           sourceUid,
 109:           destUid,
 110:           error: verifyResult.error,
 111:         });
 112:         throw new HttpsError(
 113:           'permission-denied',
 114:           `Invalid join token (${verifyResult.error}).`,
 115:         );
 116:       }
 117:       tokenPayload = verifyResult.payload!;
 118:       if (tokenPayload.shopId !== shopId) {
 119:         throw new HttpsError(
 120:           'permission-denied',
 121:           'Token shopId does not match request shopId.',
 122:         );
 123:       }
 124:       if (tokenPayload.originalCustomerUid !== sourceUid) {
 125:         throw new HttpsError(
 126:           'permission-denied',
 127:           'Token originalCustomerUid does not match request sourceUid.',
 128:         );
 129:       }
 130:     } else {
 131:       // Legacy fallback (Codex P1-1 backwards-compat) â€” joinToken absent.
 132:       // HttpsCallableStateMigrationCaller calls without a token; this path
 133:       // keeps mergers working until Sprint 5-6 when the flag flips on and
 134:       // the client starts minting tokens. SEC001 + SEC002 guards still apply.
 135:       logger.warn(
 136:         'joinDecisionCircle: joinToken absent â€” falling back to legacy auth. ' +
 137:           'Will require token when join_decision_circle_enabled flag ships in Sprint 5-6.',
 138:         { callerUid, shopId, sourceUid, destUid },
 139:       );
 140:     }
 141: 
 142:     // SEC002: caller's shop claim must match the request shopId. Applies in
 143:     // both token and legacy paths â€” ensures the caller's session is bound to
 144:     // this shop even when the HMAC token isn't present to enforce it.
 145:     const callerShopId = request.auth.token?.shopId;
 146:     if (callerShopId !== shopId) {
 147:       throw new HttpsError(
 148:         'permission-denied',
 149:         'Shop mismatch: caller does not belong to this shop.',
 150:       );
 151:     }
 152: 
 153:     const callerRole = request.auth.token?.role;
 154:     const isOperator =
 155:       callerRole === 'bhaiya' ||
 156:       callerRole === 'beta' ||
 157:       callerRole === 'munshi';
 158: 
 159:     if (joinToken) {
 160:       // Token path: caller must be destUid (the joiner) or an operator.
 161:       // The verified token is the primary authorization; this is defense in depth.
 162:       if (callerUid !== destUid && !isOperator) {
 163:         throw new HttpsError(
 164:           'permission-denied',
 165:           'Caller must be destUid (the joiner) or an operator.',
 166:         );
 167:       }
 168:     } else {
 169:       // Legacy path (SEC001): caller must be sourceUid or an operator.
 170:       if (callerUid !== sourceUid && !isOperator) {
 171:         throw new HttpsError(
 172:           'permission-denied',
 173:           'Caller must be sourceUid or an operator (legacy auth â€” joinToken absent).',
 174:         );
 175:       }
 176:     }
 177: 
 178:     const db = admin.firestore();
 179:     const shopRef = db.collection('shops').doc(shopId);
 180: 
 181:     logger.info('joinDecisionCircle: starting merge', {
 182:       sourceUid,
 183:       destUid,
 184:       shopId,
 185:       callerUid,
 186:     });
 187: 
 188:     // Pre-fetch DC refs owned by sourceUid before the transaction.
 189:     // Firestore disallows collection queries inside transactions; resolve refs
 190:     // here and pass them in. Only needed on the legacy phone-collision path.
 191:     let dcRefsToMigrate: admin.firestore.DocumentReference[] = [];
 192:     if (!tokenPayload) {
 193:       const dcSnap = await shopRef
 194:         .collection('decision_circles')
 195:         .where('primaryCustomerUid', '==', sourceUid)
 196:         .get();
 197:       dcRefsToMigrate = dcSnap.docs.map((d) => d.ref);
 198:     }
 199: 
 200:     try {
 201:       await db.runTransaction(async (txn) => {
 202:         // Verify shop exists.
 203:         const shopSnap = await txn.get(shopRef);
 204:         if (!shopSnap.exists) {
 205:           throw new HttpsError('not-found', `Shop '${shopId}' not found.`);
 206:         }
 207: 
 208:         // â”€â”€ 1. Migrate Decision Circle membership â”€â”€
 209:         // Token path (wa.me DC join): PARTICIPANT ADD â€” skip DC migration.
 210:         // Legacy path (phone collision, no token): reassign primaryCustomerUid.
 211:         // Docs are keyed by projectId, not uid â€” use the pre-fetched refs.
 212:         // All txn.get() calls must precede txn.update() calls: Firestore
 213:         // rejects reads after writes within the same transaction.
 214:         if (!tokenPayload && dcRefsToMigrate.length > 0) {
 215:           const dcSnaps = await Promise.all(
 216:             dcRefsToMigrate.map((r) => txn.get(r)),
 217:           );
 218:           for (const snap of dcSnaps) {
 219:             if (snap.exists) {
 220:               txn.update(snap.ref, {
 221:                 primaryCustomerUid: destUid,
 222:                 mergedFrom: sourceUid,
 223:                 mergedAt: admin.firestore.FieldValue.serverTimestamp(),
 224:                 updatedByUid: SYSTEM_UID,
 225:               });
 226:             }
 227:           }
 228:         }
 229:       });
 230: 
 231:       // â”€â”€ 2. Reassign Project.customerUid â”€â”€
 232:       // Token path (wa.me DC join): SKIP. The token path is a participant
 233:       // add â€” sourceUid remains the customer of record for their project.
 234:       // Reassigning customerUid to destUid would break the `firestore.rules`
 235:       // gate `resource.data.customerUid == request.auth.uid` for sourceUid,
 236:       // locking the original customer out of their own order.
 237:       //
 238:       // Legacy path (phone collision, no token): full reassignment.
 239:       // SEC003 fix: sequential batches, merged arrayRemove+arrayUnion.
 240:       let projectsSnap: admin.firestore.QuerySnapshot | null = null;
 241:       if (!tokenPayload) {
 242:         const projectsQuery = shopRef
 243:           .collection('projects')
 244:           .where('customerUid', '==', sourceUid);
 245:         projectsSnap = await projectsQuery.get();
 246:       }
 247: 
 248:       if (projectsSnap && !projectsSnap.empty) {
 249:         const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
 250:         for (let i = 0; i < projectsSnap.docs.length; i += BATCH_SIZE) {
 251:           chunks.push(projectsSnap.docs.slice(i, i + BATCH_SIZE));
 252:         }
 253: 
 254:         for (const chunk of chunks) {
 255:           const batch = db.batch();
 256:           for (const projDoc of chunk) {
 257:             batch.update(projDoc.ref, {
 258:               customerUid: destUid,
 259:               previousCustomerUid: sourceUid,
 260:               updatedAt: admin.firestore.FieldValue.serverTimestamp(),
 261:               updatedByUid: SYSTEM_UID,
 262:             });
 263:           }
 264:           await batch.commit();
 265:         }
 266:       }
 267: 
 268:       // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
 269:       // Codex P1-2: when a token is present, the thread to update is the one
 270:       // whose threadId == tokenPayload.projectId. Since threadId == projectId
 271:       // (architecture Â§6.1 â€” chatThread document ID == project document ID),
 272:       // we fetch it directly by doc ID â€” no compound query, no index needed.
 273:       // Legacy path (no token) still queries by participantUids array-contains.
 274:       // updateThread helper â€” `replaceSource` controls whether sourceUid is
 275:       // removed before destUid is added.
 276:       //   Token path (participant add): replaceSource=false â†’ sourceUid stays,
 277:       //     destUid is added. The original customer keeps chat access.
 278:       //   Legacy path (account merge): replaceSource=true â†’ sourceUid removed,
 279:       //     destUid takes over (existing behaviour).
 280:       const updateThread = async (
 281:         threadRef: admin.firestore.DocumentReference,
 282:         threadData: admin.firestore.DocumentData,
 283:         replaceSource: boolean,
 284:       ): Promise<void> => {
 285:         const currentParticipants: string[] = threadData.participantUids ?? [];
 286:         const filtered = replaceSource
 287:           ? currentParticipants.filter((uid: string) => uid !== sourceUid)
 288:           : currentParticipants;
 289:         const uniqueParticipants = [...new Set([...filtered, destUid])];
 290:         const batch = db.batch();
 291:         batch.update(threadRef, {
 292:           participantUids: uniqueParticipants,
 293:           updatedAt: admin.firestore.FieldValue.serverTimestamp(),
 294:           updatedByUid: SYSTEM_UID,
 295:         });
 296:         await batch.commit();
 297:       };
 298: 
 299:       let threadsUpdated = 0;
 300:       if (tokenPayload) {
 301:         // Token path: direct fetch by projectId (no index required).
 302:         const threadSnap = await shopRef
 303:           .collection('chatThreads')
 304:           .doc(tokenPayload.projectId)
 305:           .get();
 306:         if (!threadSnap.exists) {
 307:           // A valid token whose projectId has no matching chatThread means the
 308:           // project was deleted or the thread was never created. Surface an
 309:           // explicit error rather than silently returning { success: true }.
 310:           throw new HttpsError(
 311:             'not-found',
 312:             `chatThread for project '${tokenPayload.projectId}' not found.`,
 313:           );
 314:         }
 315:         const threadData = threadSnap.data()!;
 316:         const participants: string[] = threadData.participantUids ?? [];
 317:         // Verify sourceUid is already a participant in this thread.
 318:         // Prevents a malicious customer from adding themselves to
 319:         // another customer's thread by guessing a projectId.
 320:         if (!participants.includes(sourceUid)) {
 321:           throw new HttpsError(
 322:             'permission-denied',
 323:             'sourceUid is not a participant in the target chatThread.',
 324:           );
 325:         }
 326:         // Token path: ADD destUid, keep sourceUid (participant add, not merge).
 327:         await updateThread(threadSnap.ref, threadData, /* replaceSource= */ false);
 328:         threadsUpdated = 1;
 329:       } else {
 330:         // Legacy path: query by participantUids.
 331:         const threadsSnap = await shopRef
 332:           .collection('chatThreads')
 333:           .where('participantUids', 'array-contains', sourceUid)
 334:           .get();
 335:         if (!threadsSnap.empty) {
 336:           threadsUpdated = threadsSnap.size;
 337:           const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
 338:           for (let i = 0; i < threadsSnap.docs.length; i += BATCH_SIZE) {
 339:             chunks.push(threadsSnap.docs.slice(i, i + BATCH_SIZE));
 340:           }
 341:           for (const chunk of chunks) {
 342:             for (const threadDoc of chunk) {
 343:               // Legacy path: REPLACE sourceUid with destUid (full account merge).
 344:               await updateThread(threadDoc.ref, threadDoc.data(), /* replaceSource= */ true);
 345:             }
 346:           }
 347:         }
 348:       }
 349: 
 350:       // â”€â”€ Audit trail â”€â”€
 351:       try {
 352:         await db
 353:           .collection(AUDIT_COLLECTION)
 354:           .doc(AUDIT_DOC_ID)
 355:           .collection(AUDIT_HISTORY_SUBCOLLECTION)
 356:           .add({
 357:             executedAt: admin.firestore.FieldValue.serverTimestamp(),
 358:             sourceUid,
 359:             destUid,
 360:             shopId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/join_decision_circle.ts | Select-Object -Skip 360 -First 100 | ForEach-Object -Begin {$i=361} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
 361:             callerUid,
 362:             projectsReassigned: projectsSnap?.size ?? 0,
 363:             threadsUpdated: threadsUpdated,
 364:             executedByUid: SYSTEM_UID,
 365:           });
 366:       } catch (err) {
 367:         logger.error('Failed to write decision circle audit entry', {
 368:           error: err instanceof Error ? err.message : String(err),
 369:         });
 370:       }
 371: 
 372:       logger.info('joinDecisionCircle: merge complete', {
 373:         sourceUid,
 374:         destUid,
 375:         shopId,
 376:         projectsReassigned: projectsSnap?.size ?? 0,
 377:         threadsUpdated: threadsUpdated,
 378:       });
 379: 
 380:       return { success: true };
 381:     } catch (err) {
 382:       if (err instanceof HttpsError) {
 383:         throw err;
 384:       }
 385:       logger.error('joinDecisionCircle: transaction failed', {
 386:         sourceUid,
 387:         destUid,
 388:         shopId,
 389:         error: err instanceof Error ? err.message : String(err),
 390:       });
 391:       throw new HttpsError(
 392:         'internal',
 393:         'Failed to merge Decision Circle membership.',
 394:       );
 395:     }
 396:   },
 397: );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:functions/src/join_decision_circle.ts | Select-Object -First 220 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:
   1: // =============================================================================
   2: // joinDecisionCircle — Sprint 4, multi-device Decision Circle merge.
   3: //
   4: // HTTPS Callable (onCall). Migrates a customer from one Decision Circle
   5: // identity to another within a shop. This covers the scenario where a
   6: // family member (e.g. bhabhi) who was browsing on a separate device wants
   7: // to merge into an existing customer's Decision Circle.
   8: //
   9: // Input: { sourceUid, destUid, shopId }
  10: // Auth: caller must be sourceUid or an operator.
  11: // Behavior: Firestore transaction to atomically:
  12: //   1. Migrate Decision Circle membership document
  13: //   2. Reassign Project.customerUid from source → dest
  14: //   3. Update ChatThread.participantUids arrays
  15: // Returns: { success: true }
  16: // =============================================================================
  17: 
  18: import * as admin from 'firebase-admin';
  19: import { onCall, HttpsError } from 'firebase-functions/v2/https';
  20: import { logger } from 'firebase-functions/v2';
  21: 
  22: import { verifyJoinToken, JoinTokenPayload } from './lib/hmac_join_token';
  23: 
  24: /// Audit trail constants.
  25: const AUDIT_COLLECTION = 'system';
  26: const AUDIT_DOC_ID = 'decision_circle_joins';
  27: const AUDIT_HISTORY_SUBCOLLECTION = 'history';
  28: const SYSTEM_UID = 'system_join_decision_circle';
  29: 
  30: /// Firestore batch size limit.
  31: const BATCH_SIZE = 500;
  32: 
  33: interface JoinDecisionCircleRequest {
  34:   sourceUid: string;
  35:   destUid: string;
  36:   shopId: string;
  37:   /**
  38:    * Optional (§15.1.A / ADR-009 v1.0.3 + Codex P1-1 backwards-compat).
  39:    * HMAC-SHA256 token minted by `generateWaMeLink`. When present and valid,
  40:    * the token-verified path runs (existing behavior). When absent, falls back
  41:    * to legacy SEC001 caller-uid-or-role check with a structured warning.
  42:    * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
  43:    */
  44:   joinToken?: string;
  45: }
  46: 
  47: export const joinDecisionCircle = onCall(
  48:   {
  49:     region: 'asia-south1',
  50:     memory: '256MiB',
  51:     timeoutSeconds: 30,
  52:     // §15.1.C — server-side App Check enforcement. Rejects calls that
  53:     // arrive without a valid App Check token; pairs with the client-side
  54:     // FirebaseAppCheck.activate() in customer_app/shopkeeper_app main.dart.
  55:     // Debug provider tokens are accepted in non-release builds.
  56:     enforceAppCheck: true,
  57:     // §15.1.A — HMAC join token verification. Wired via Firebase Secret
  58:     // Manager: set with `firebase functions:secrets:set
  59:     // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
  60:     secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  61:   },
  62:   async (request) => {
  63:     // ── Auth check ──
  64:     if (!request.auth) {
  65:       throw new HttpsError('unauthenticated', 'Authentication required.');
  66:     }
  67: 
  68:     const data = request.data as JoinDecisionCircleRequest;
  69: 
  70:     // ── Input validation ──
  71:     if (!data.sourceUid || typeof data.sourceUid !== 'string') {
  72:       throw new HttpsError('invalid-argument', 'sourceUid is required.');
  73:     }
  74:     if (!data.destUid || typeof data.destUid !== 'string') {
  75:       throw new HttpsError('invalid-argument', 'destUid is required.');
  76:     }
  77:     if (!data.shopId || typeof data.shopId !== 'string') {
  78:       throw new HttpsError('invalid-argument', 'shopId is required.');
  79:     }
  80:     if (data.sourceUid === data.destUid) {
  81:       throw new HttpsError(
  82:         'invalid-argument',
  83:         'sourceUid and destUid must be different.',
  84:       );
  85:     }
  86:     const { sourceUid, destUid, shopId } = data;
  87:     const callerUid = request.auth.uid;
  88: 
  89:     // Normalise joinToken — empty string counts as absent (Codex P1-1).
  90:     const joinToken: string | undefined =
  91:       typeof data.joinToken === 'string' && data.joinToken
  92:         ? data.joinToken
  93:         : undefined;
  94: 
  95:     // Hoisted so Phases 2 + 3 can scope queries to the token's projectId (Codex P1-2).
  96:     let tokenPayload: JoinTokenPayload | undefined;
  97: 
  98:     if (joinToken) {
  99:       // §15.1.A — Token-verified path. HMAC token verification + payload
 100:       // binding check proves the token is unforged + unexpired, and that
 101:       // it was minted FOR this specific request (matching shopId +
 102:       // originalCustomerUid).
 103:       const verifyResult = verifyJoinToken(joinToken);
 104:       if (!verifyResult.ok) {
 105:         logger.warn('joinDecisionCircle: token verification failed', {
 106:           callerUid,
 107:           shopId,
 108:           sourceUid,
 109:           destUid,
 110:           error: verifyResult.error,
 111:         });
 112:         throw new HttpsError(
 113:           'permission-denied',
 114:           `Invalid join token (${verifyResult.error}).`,
 115:         );
 116:       }
 117:       tokenPayload = verifyResult.payload!;
 118:       if (tokenPayload.shopId !== shopId) {
 119:         throw new HttpsError(
 120:           'permission-denied',
 121:           'Token shopId does not match request shopId.',
 122:         );
 123:       }
 124:       if (tokenPayload.originalCustomerUid !== sourceUid) {
 125:         throw new HttpsError(
 126:           'permission-denied',
 127:           'Token originalCustomerUid does not match request sourceUid.',
 128:         );
 129:       }
 130:     } else {
 131:       // Legacy fallback (Codex P1-1 backwards-compat) — joinToken absent.
 132:       // HttpsCallableStateMigrationCaller calls without a token; this path
 133:       // keeps mergers working until Sprint 5-6 when the flag flips on and
 134:       // the client starts minting tokens. SEC001 + SEC002 guards still apply.
 135:       logger.warn(
 136:         'joinDecisionCircle: joinToken absent — falling back to legacy auth. ' +
 137:           'Will require token when join_decision_circle_enabled flag ships in Sprint 5-6.',
 138:         { callerUid, shopId, sourceUid, destUid },
 139:       );
 140:     }
 141: 
 142:     // SEC002: caller's shop claim must match the request shopId. Applies in
 143:     // both token and legacy paths — ensures the caller's session is bound to
 144:     // this shop even when the HMAC token isn't present to enforce it.
 145:     const callerShopId = request.auth.token?.shopId;
 146:     if (callerShopId !== shopId) {
 147:       throw new HttpsError(
 148:         'permission-denied',
 149:         'Shop mismatch: caller does not belong to this shop.',
 150:       );
 151:     }
 152: 
 153:     const callerRole = request.auth.token?.role;
 154:     const isOperator =
 155:       callerRole === 'bhaiya' ||
 156:       callerRole === 'beta' ||
 157:       callerRole === 'munshi';
 158: 
 159:     if (joinToken) {
 160:       // Token path: caller must be destUid (the joiner) or an operator.
 161:       // The verified token is the primary authorization; this is defense in depth.
 162:       if (callerUid !== destUid && !isOperator) {
 163:         throw new HttpsError(
 164:           'permission-denied',
 165:           'Caller must be destUid (the joiner) or an operator.',
 166:         );
 167:       }
 168:     } else {
 169:       // Legacy path (SEC001): caller must be sourceUid or an operator.
 170:       if (callerUid !== sourceUid && !isOperator) {
 171:         throw new HttpsError(
 172:           'permission-denied',
 173:           'Caller must be sourceUid or an operator (legacy auth — joinToken absent).',
 174:         );
 175:       }
 176:     }
 177: 
 178:     const db = admin.firestore();
 179:     const shopRef = db.collection('shops').doc(shopId);
 180: 
 181:     logger.info('joinDecisionCircle: starting merge', {
 182:       sourceUid,
 183:       destUid,
 184:       shopId,
 185:       callerUid,
 186:     });
 187: 
 188:     try {
 189:       await db.runTransaction(async (txn) => {
 190:         // Verify shop exists.
 191:         const shopSnap = await txn.get(shopRef);
 192:         if (!shopSnap.exists) {
 193:           throw new HttpsError('not-found', `Shop '${shopId}' not found.`);
 194:         }
 195: 
 196:         // ── 1. Migrate Decision Circle membership ──
 197:         // Token path (wa.me DC join): this is a PARTICIPANT ADD, not a full
 198:         // account merger. sourceUid is NOT being deprecated — they are still a
 199:         // valid customer with their own DC memberships and projects. Deleting
 200:         // sourceMemberRef unconditionally would orphan other projects in the
 201:         // same shop that weren't part of the shared link. Skip DC migration
 202:         // entirely; the project + chatThread participant updates in Phases 2
 203:         // and 3 are sufficient for the wa.me join use case.
 204:         //
 205:         // Legacy path (phone collision, no token): full account merge —
 206:         // sourceUid is being deprecated. Move DC membership to destUid.
 207:         if (!tokenPayload) {
 208:           const sourceMemberRef = shopRef
 209:             .collection('decisionCircle')
 210:             .doc(sourceUid);
 211:           const destMemberRef = shopRef
 212:             .collection('decisionCircle')
 213:             .doc(destUid);
 214: 
 215:           const sourceMemberSnap = await txn.get(sourceMemberRef);
 216:           if (sourceMemberSnap.exists) {
 217:             const memberData = sourceMemberSnap.data() ?? {};
 218:             const destMemberSnap = await txn.get(destMemberRef);
 219:             const existingDestData = destMemberSnap.exists
 220:               ? destMemberSnap.data() ?? {}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "decision_circles|DecisionCircle" -n packages apps functions | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
functions\src\index.ts:17://   - joinDecisionCircle (Sprint 4, multi-device — HTTPS Callable)
functions\src\index.ts:41:export { joinDecisionCircle } from './join_decision_circle';
functions\src\generate_wa_me_link.ts:127:    // by `joinDecisionCircle` before the actual merge. The caller's
functions\src\join_decision_circle.ts:2:// joinDecisionCircle — Sprint 4, multi-device Decision Circle merge.
functions\src\join_decision_circle.ts:33:interface JoinDecisionCircleRequest {
functions\src\join_decision_circle.ts:42:   * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
functions\src\join_decision_circle.ts:47:export const joinDecisionCircle = onCall(
functions\src\join_decision_circle.ts:68:    const data = request.data as JoinDecisionCircleRequest;
functions\src\join_decision_circle.ts:105:        logger.warn('joinDecisionCircle: token verification failed', {
functions\src\join_decision_circle.ts:136:        'joinDecisionCircle: joinToken absent — falling back to legacy auth. ' +
functions\src\join_decision_circle.ts:181:    logger.info('joinDecisionCircle: starting merge', {
functions\src\join_decision_circle.ts:194:        .collection('decision_circles')
functions\src\join_decision_circle.ts:372:      logger.info('joinDecisionCircle: merge complete', {
functions\src\join_decision_circle.ts:385:      logger.error('joinDecisionCircle: transaction failed', {
functions\test\join_decision_circle.test.ts:4:// Validates that joinDecisionCircle accepts calls without a joinToken via the
functions\test\join_decision_circle.test.ts:85:// writes to `decision_circles` (snake_case plural — matches firestore.rules
functions\test\join_decision_circle.test.ts:96:    if (sub === 'decisionCircle' || sub === 'decision_circles') {
functions\test\join_decision_circle.test.ts:200:describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () => {
functions\test\join_decision_circle.test.ts:298:  // Background: firestore.rules:920 matches `/decision_circles/{dcId}`
functions\test\join_decision_circle.test.ts:300:  // cross_tenant_integrity rules harness all use `decision_circles`. The
functions\test\join_decision_circle.test.ts:308:  describe('A3 — decision_circles canonical-path contract', () => {
functions\test\join_decision_circle.test.ts:309:    test('legacy phone collision merge writes to /shops/{shopId}/decision_circles, not /decisionCircle', async () => {
functions\test\join_decision_circle.test.ts:319:      expect(mockShopCollectionNames).toContain('decision_circles');
functions\test\join_decision_circle.test.ts:329:      expect(updatedRef._collection).toBe('decision_circles');
functions\test\join_decision_circle.test.ts:358:      expect(mockShopCollectionNames).not.toContain('decision_circles');
functions\src\lib\hmac_join_token.ts:5:// permission to call `joinDecisionCircle` for a specific shop/project on
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:166:        _featureFlagInfo(strings.settingsDecisionCircle, true),
packages\lib_core\test\locale\strings_test.dart:113:    'emptyDecisionCircle': s.emptyDecisionCircle,
apps\customer_app\lib\features\project\draft_controller.dart:277:    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
apps\customer_app\lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:19://   4. coordinator calls joinDecisionCircle (Cloud Function, SAD §7 Fn 6)
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:26:// joinDecisionCircle Cloud Function ships in Sprint 5-6 per the Cloud
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:40:/// Stub interface for the `joinDecisionCircle` Cloud Function (SAD §7 Fn 6).
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:48:  /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` which
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:62:/// Sprint 5–6 when joinDecisionCircle deploys to dev.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:81:/// C-6: Real HTTPS Callable implementation that calls the `joinDecisionCircle`
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:102:      'Calling joinDecisionCircle: sourceUid=$sourceUid destUid=$destUid '
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:106:    final callable = _functions.httpsCallable('joinDecisionCircle');
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:114:      'joinDecisionCircle returned: ${result.data}',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:122:/// Gate: `joinDecisionCircle_enabled` Remote Config flag. Returns Noop
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:132:        remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:265:      // chat thread participation via the joinDecisionCircle Cloud
apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
packages\lib_core\lib\src\locale\strings_hi.dart:360:  String get emptyDecisionCircle =>
packages\lib_core\lib\src\locale\strings_hi.dart:886:  String get settingsDecisionCircle => 'Decision Circle (परिवार)';
packages\lib_core\lib\src\locale\strings_en.dart:356:  String get emptyDecisionCircle =>
packages\lib_core\lib\src\locale\strings_en.dart:883:  String get settingsDecisionCircle => 'Decision Circle (Family)';
packages\lib_core\lib\src\locale\strings_base.dart:406:  String get emptyDecisionCircle;
packages\lib_core\lib\src\locale\strings_base.dart:963:  String get settingsDecisionCircle;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:44:  bool get joinDecisionCircleEnabled =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:45:      _remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:72:    this.joinDecisionCircleEnabled = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:98:  bool joinDecisionCircleEnabled;
packages\lib_core\lib\src\feature_flags\feature_flags.dart:49:  /// C-6: joinDecisionCircle Cloud Function — gates the real UID merger.
packages\lib_core\lib\src\feature_flags\feature_flags.dart:51:  static const String joinDecisionCircleEnabled =
packages\lib_core\lib\src\models\decision_circle.dart:2:// DecisionCircle — Freezed model for
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.
packages\lib_core\lib\src\models\decision_circle.dart:5:// Per SAD §5 DecisionCircle (optional schema) + ADR-009.
packages\lib_core\lib\src\models\decision_circle.dart:8:// The DecisionCircle is the Pariwar pillar's core primitive — it tracks
packages\lib_core\lib\src\models\decision_circle.dart:21:class DecisionCircleParticipant with _$DecisionCircleParticipant {
packages\lib_core\lib\src\models\decision_circle.dart:22:  const factory DecisionCircleParticipant({
packages\lib_core\lib\src\models\decision_circle.dart:27:  }) = _DecisionCircleParticipant;
packages\lib_core\lib\src\models\decision_circle.dart:29:  factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>
packages\lib_core\lib\src\models\decision_circle.dart:30:      _$DecisionCircleParticipantFromJson(json);
packages\lib_core\lib\src\models\decision_circle.dart:33:/// The DecisionCircle document.
packages\lib_core\lib\src\models\decision_circle.dart:35:class DecisionCircle with _$DecisionCircle {
packages\lib_core\lib\src\models\decision_circle.dart:36:  const factory DecisionCircle({
packages\lib_core\lib\src\models\decision_circle.dart:43:    @Default(<DecisionCircleParticipant>[])
packages\lib_core\lib\src\models\decision_circle.dart:44:    List<DecisionCircleParticipant> participants,
packages\lib_core\lib\src\models\decision_circle.dart:51:  }) = _DecisionCircle;
packages\lib_core\lib\src\models\decision_circle.dart:53:  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
packages\lib_core\lib\src\models\decision_circle.dart:54:      _$DecisionCircleFromJson(json);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/decision_circle.dart; Get-Content apps/customer_app/lib/features/project/draft_controller.dart | Select-Object -Skip 250 -First 70' in C:\Alok\Business Projects\Almira-Project
 succeeded in 665ms:
// =============================================================================
// DecisionCircle â€” Freezed model for
//   /shops/{shopId}/decision_circles/{projectId}.
//
// Per SAD Â§5 DecisionCircle (optional schema) + ADR-009.
// Feature-flagged via `decisionCircleEnabled`.
//
// The DecisionCircle is the Pariwar pillar's core primitive â€” it tracks
// which family member is currently looking at the phone and maintains a
// participant history. It is OPTIONAL: deleting it does not affect the
// Project (per ADR-009 AC #5).
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'decision_circle.freezed.dart';
part 'decision_circle.g.dart';

/// A participant session in the decision circle.
@freezed
class DecisionCircleParticipant with _$DecisionCircleParticipant {
  const factory DecisionCircleParticipant({
    required String sessionId,
    required String personaLabel,
    String? deviceId,
    DateTime? lastSeenAt,
  }) = _DecisionCircleParticipant;

  factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>
      _$DecisionCircleParticipantFromJson(json);
}

/// The DecisionCircle document.
@freezed
class DecisionCircle with _$DecisionCircle {
  const factory DecisionCircle({
    required String projectId,
    required String shopId,
    required String primaryCustomerUid,

    /// Participant sessions â€” each one represents a persona who has
    /// looked at this project on this device.
    @Default(<DecisionCircleParticipant>[])
    List<DecisionCircleParticipant> participants,

    /// The currently active persona label â€” updated when the device-holder
    /// switches personas via P2.2 toggle. Shopkeeper sees this in the
    /// project detail to know who is currently looking.
    String? currentActivePersona,
    required DateTime createdAt,
  }) = _DecisionCircle;

  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
      _$DecisionCircleFromJson(json);
}
    );

    // Reset draft state.
    state = const AsyncData(DraftState(project: null, lineItems: []));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _createDraftProject(List<LineItem> items) async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    final projectId = await repo.createDraft(
      customerUid: user.uid,
      items: items,
    );

    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
    final dcEnabled = FirebaseRemoteConfig.instance
        .getBool(FeatureFlags.decisionCircleEnabled);
    if (dcEnabled) {
      await FirebaseFirestore.instance
          .collection('shops')
          .doc(shopId)
          .collection('decision_circles')
          .doc(projectId)
          .set(<String, dynamic>{
        'projectId': projectId,
        'shopId': shopId,
        'primaryCustomerUid': user.uid,
        'participants': [
          {
            'sessionId': user.uid,
            'personaLabel': 'à¤®à¥ˆà¤‚',
            'lastSeenAt': FieldValue.serverTimestamp(),
          },
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final project = Project(
      projectId: projectId,
      shopId: shopId,
      customerId: user.uid,
      customerUid: user.uid,
      state: ProjectState.draft,
      lineItems: items,
      createdAt: DateTime.now(),
    );
    state = AsyncData(DraftState(project: project, lineItems: items));
  }

  Future<void> _updateDraftLineItems(
    String projectId,
    List<LineItem> items,
  ) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "decision_circles" -n firestore.rules apps/customer_app/lib packages/lib_core/lib | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 582ms:
firestore.rules:967:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
firestore.rules:972:      match /decision_circles/{dcId} {
apps/customer_app/lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps/customer_app/lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
packages/lib_core/lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=950;$i -le 1025;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 520ms:
 950:       // the customer â€” this is the shopkeeper's private relationship context.
 951:       // ---------------------------------------------------------------------
 952: 
 953:       match /customer_memory/{uid} {
 954:         // Read: operator ONLY. Customer must never see these notes.
 955:         allow read: if isShopOperator(shopId);
 956: 
 957:         // Write: operator only (bhaiya + beta can write; munshi can read
 958:         // via isShopOperator but the UI role-gates write to bhaiya/beta).
 959:         allow create, update: if isShopOperator(shopId)
 960:                               && shopIdMatches(shopId)
 961:                               && shopIsWritable(shopId);
 962: 
 963:         allow delete: if false;
 964:       }
 965: 
 966:       // ---------------------------------------------------------------------
 967:       // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
 968:       // Optional (feature-flagged). Auto-created on first draft if enabled.
 969:       // Removable without affecting Project (PRD P2.1 design note).
 970:       // ---------------------------------------------------------------------
 971: 
 972:       match /decision_circles/{dcId} {
 973:         // Read:
 974:         //   (a) operators / claimed shop members â€” via isShopMember (covers
 975:         //       Google-signed operators with shopId claim).
 976:         //   (b) the DC's primaryCustomerUid (the customer who owns it),
 977:         //       gated through callerShopMatchesOrUnset so the no-claim
 978:         //       customer branch (anonymous OR phone-verified) can read
 979:         //       their own DC. Without (b), returning phone-verified
 980:         //       customers (who never get a shopId claim â€” only operators
 981:         //       do) could create a DC but immediately hit
 982:         //       permission-denied reading it.
 983:         //
 984:         // WS5.2: replaced bare isSignedIn() â€” any signed-in user of shop B
 985:         // was able to read shop A's decision circles before this fix.
 986:         // Phase 5C r2 (Codex r6 #1): added customer-owned read path so the
 987:         // returning-customer flow surfaced by Phase 5B's null-claim widening
 988:         // can actually use the DC document it created.
 989:         allow read: if isShopMember(shopId)
 990:                     || (resource.data.primaryCustomerUid == request.auth.uid
 991:                         && callerShopMatchesOrUnset(shopId));
 992: 
 993:         // Create: authenticated users whose shopId claim matches (or is
 994:         // unset for anonymous / phone-verified customers who don't receive
 995:         // a claim â€” see callerShopMatchesOrUnset for the policy).
 996:         //
 997:         // Phase 5C (Codex r5 #1, bundled into PR #4): path + body binding.
 998:         //   Path: dcId must equal an existing project in this shop, and that
 999:         //         project must be owned by the caller. Closes orphan
1000:         //         (no project) and cross-customer (other-uid project) DC
1001:         //         creation.
1002:         //   Body: projectId / shopId / primaryCustomerUid match path + caller,
1003:         //         and keys().hasOnly([...]) restricts to the 5 fields the
1004:         //         actual create body writes (draft_controller.dart:312-323).
1005:         //         Closes the variant where path is bound but the body
1006:         //         internally claims a different identity.
1007:         //
1008:         // Cost: one rule get() per DC create â€” once-per-draft under PRD P2.1
1009:         // auto-create-on-first-draft, well within 30-read budget.
1010:         //
1011:         // OUT OF SCOPE â€” full anonymous-write-surface closure remains a
1012:         // Phase 9+ App Check + CF migration concern. This phase only closes
1013:         // the DC-specific orphan / cross-customer sub-surface.
1014:         allow create: if isSignedIn()
1015:                       && shopIdMatches(shopId)
1016:                       && shopIsWritable(shopId)
1017:                       && callerShopMatchesOrUnset(shopId)
1018:                       && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId))
1019:                       && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
1020:                       && request.resource.data.projectId == dcId
1021:                       && request.resource.data.shopId == shopId
1022:                       && request.resource.data.primaryCustomerUid == request.auth.uid
1023:                       && request.resource.data.keys().hasOnly([
1024:                            'projectId', 'shopId', 'primaryCustomerUid',
1025:                            'participants', 'createdAt'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=1020;$i -le 1075;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 541ms:
1020:                       && request.resource.data.projectId == dcId
1021:                       && request.resource.data.shopId == shopId
1022:                       && request.resource.data.primaryCustomerUid == request.auth.uid
1023:                       && request.resource.data.keys().hasOnly([
1024:                            'projectId', 'shopId', 'primaryCustomerUid',
1025:                            'participants', 'createdAt'
1026:                          ]);
1027: 
1028:         // Update: shop members (operators) OR the DC's primary customer.
1029:         // shopId / projectId / primaryCustomerUid are ownership fields â€”
1030:         // not in allowlist; only personas / updatedAt / lastActivityAt /
1031:         // inviteState can change post-create.
1032:         //
1033:         // Phase 5C r2 (Codex r6 #1): added customer-owned update path so
1034:         // returning phone-verified customers (no shopId claim) can edit
1035:         // their own DC's personas/inviteState. Same callerShopMatchesOrUnset
1036:         // gate as the read rule above, plus the field-level allowlist still
1037:         // blocks identity rewrites.
1038:         allow update: if isSignedIn()
1039:                       && shopIdMatches(shopId)
1040:                       && shopIsWritable(shopId)
1041:                       && (
1042:                         isShopMember(shopId)
1043:                         || (resource.data.primaryCustomerUid == request.auth.uid
1044:                             && callerShopMatchesOrUnset(shopId))
1045:                       )
1046:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
1047:                            'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
1048:                          ]);
1049: 
1050:         allow delete: if false;
1051:       }
1052: 
1053:       // ---------------------------------------------------------------------
1054:       // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
1055:       // Metadata for Golden Hour photo captures. Actual files in Cloudinary.
1056:       // ---------------------------------------------------------------------
1057: 
1058:       match /golden_hour_photos/{photoId} {
1059:         allow read: if isSignedIn();
1060:         allow create, update: if isShopOperator(shopId)
1061:                               && shopIdMatches(shopId)
1062:                               && shopIsWritable(shopId);
1063:         allow delete: if false;
1064:       }
1065: 
1066:       // ---------------------------------------------------------------------
1067:       // /shops/{shopId}/telemetry/{docId} â€” per PRD S4.16
1068:       // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
1069:       // ---------------------------------------------------------------------
1070: 
1071:       match /telemetry/{docId} {
1072:         allow read: if isShopOperator(shopId);
1073:         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
1074:       }
1075: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/index.ts | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 576ms:
// =============================================================================
// functions/src/index.ts â€” Cloud Functions deploy barrel.
//
// Every Cloud Function in the SAD v1.0.4 Â§7 inventory gets re-exported here
// so `firebase deploy --only functions` picks them up. The deployed function
// name matches the exported identifier â€” do NOT rename exports without
// updating the Pub/Sub topic subscribers + Cloud Scheduler jobs that
// reference them.
//
// Exports (SAD Â§7 inventory â€” all 9 functions implemented + 2 WS additions):
//   - killSwitchOnBudgetAlert (PRD I6.8 + SAD Â§7 Function 1)
//   - triggerMarketingRebuild (M5.5, marketing site rebuild on theme update)
//   - sendUdhaarReminder (Sprint 5, RBI guardrails â€” scheduled daily 09:00 IST)
//   - shopDeactivationSweep (Sprint 6, ADR-013 DPDP â€” scheduled daily 02:00 IST)
//   - phoneAuthQuotaMonitor (Sprint 5 R8 + WS6.2 per-shop â€” scheduled daily 10:00 IST)
//   - multiTenantAudit (Sprint 5, R9 sentinel â€” scheduled weekly Sun 03:00 IST)
//   - joinDecisionCircle (Sprint 4, multi-device â€” HTTPS Callable)
//   - mediaCostMonitor (Sprint 5, S4.16 â€” scheduled daily 11:00 IST)
//   - generateWaMeLink (I6.5 companion â€” HTTPS Callable)
//   - provisionNewShop (WS4 â€” admin-only HTTPS Callable, yugmaAdmin claim required)
//   - aggregateCostAttribution (WS6.3 â€” scheduled daily 12:00 IST)
//   - firestoreBackup (prod-readiness A9 â€” scheduled daily 04:00 IST)
// =============================================================================

import * as admin from 'firebase-admin';

// Initialize admin SDK exactly once per function instance. Cloud Functions
// reuse the same Node process across invocations, so repeated
// `admin.initializeApp()` calls would throw `already exists`. The
// `!admin.apps.length` guard is the idiomatic Firebase fix.
if (!admin.apps.length) {
  admin.initializeApp();
}

export { killSwitchOnBudgetAlert } from './kill_switch';
export { triggerMarketingRebuild } from './trigger_marketing_rebuild';
export { sendUdhaarReminder } from './send_udhaar_reminder';
export { shopDeactivationSweep } from './shop_deactivation_sweep';
export { phoneAuthQuotaMonitor } from './phone_auth_quota_monitor';
export { multiTenantAudit } from './multi_tenant_audit';
export { joinDecisionCircle } from './join_decision_circle';
export { mediaCostMonitor } from './media_cost_monitor';
export { generateWaMeLink } from './generate_wa_me_link';
export { provisionNewShop } from './provision_new_shop';
export { aggregateCostAttribution } from './aggregate_cost_attribution';
export { updateMessagePreview } from './update_message_preview';
export { firestoreBackup } from './firestore_backup';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/deploy-production.yml | Select-Object -First 140 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 579ms:
   1: # =============================================================================
   2: # deploy-production.yml â€” deploy everything to yugma-dukaan production.
   3: #
   4: # Trigger: manual `workflow_dispatch` ONLY (requires DEPLOY confirmation).
   5: # Deploys:
   6: #   - Firestore rules + indexes
   7: #   - Cloud Functions (TS)
   8: #   - Astro marketing site to Firebase Hosting target "marketing"
   9: #
  10: # Mobile app deploys (customer_app + shopkeeper_app) happen via Codemagic
  11: # (free Flutter tier) per SAD Â§1 â€” NOT from this workflow.
  12: # =============================================================================
  13: 
  14: name: Deploy â€” production
  15: 
  16: on:
  17:   workflow_dispatch:
  18:     inputs:
  19:       confirm:
  20:         description: 'Type DEPLOY to confirm production deployment'
  21:         required: true
  22:         type: string
  23: 
  24: concurrency:
  25:   group: production-deploy
  26:   cancel-in-progress: false
  27: 
  28: jobs:
  29:   deploy:
  30:     name: Deploy to yugma-dukaan production
  31:     runs-on: ubuntu-latest
  32:     timeout-minutes: 20
  33:     environment: production
  34: 
  35:     steps:
  36:       - name: Validate confirmation
  37:         if: ${{ github.event.inputs.confirm != 'DEPLOY' }}
  38:         run: |
  39:           echo "::error::Confirmation input must be 'DEPLOY' to proceed"
  40:           exit 1
  41: 
  42:       - name: Checkout
  43:         uses: actions/checkout@v4
  44: 
  45:       - name: Setup Node 22 LTS
  46:         uses: actions/setup-node@v4
  47:         with:
  48:           node-version: '22'
  49: 
  50:       - name: Install Firebase CLI
  51:         run: npm install -g firebase-tools@latest
  52: 
  53:       - name: Authenticate to Firebase
  54:         env:
  55:           GOOGLE_APPLICATION_CREDENTIALS_JSON: ${{ secrets.FIREBASE_PRODUCTION_SA_KEY }}
  56:         run: |
  57:           echo "$GOOGLE_APPLICATION_CREDENTIALS_JSON" > /tmp/sa-key.json
  58:           echo "GOOGLE_APPLICATION_CREDENTIALS=/tmp/sa-key.json" >> $GITHUB_ENV
  59: 
  60:       - name: Install function deps
  61:         if: ${{ hashFiles('functions/package.json') != '' }}
  62:         working-directory: functions
  63:         run: npm ci
  64: 
  65:       - name: Build functions
  66:         if: ${{ hashFiles('functions/package.json') != '' }}
  67:         working-directory: functions
  68:         run: npm run build
  69: 
  70:       # ---------------------------------------------------------------------
  71:       # A12 gate â€” verify every secret declared in functions/required_secrets.json
  72:       # exists in Google Secret Manager for yugma-dukaan-prod BEFORE any deploy
  73:       # touches prod state. Fails the workflow loudly if a secret is missing,
  74:       # so we never end up with a Firestore rules deploy that lands ahead of a
  75:       # broken function deploy. To add a new required secret: append its name
  76:       # to functions/required_secrets.json and run
  77:       # `firebase functions:secrets:set <NAME> --project production` once.
  78:       # ---------------------------------------------------------------------
  79:       - name: Verify required Cloud Function secrets are set
  80:         if: ${{ hashFiles('functions/required_secrets.json') != '' }}
  81:         run: |
  82:           SECRETS=$(cat functions/required_secrets.json | node -e "const d=require('fs').readFileSync(0,'utf8'); JSON.parse(d).secrets.forEach(s=>process.stdout.write(s+'\n'))")
  83:           if [ -z "$SECRETS" ]; then
  84:             echo "No secrets declared in functions/required_secrets.json â€” skipping verification."
  85:             exit 0
  86:           fi
  87:           for SECRET in $SECRETS; do
  88:             echo "Checking $SECRET..."
  89:             firebase functions:secrets:access "$SECRET" --project production --json > /dev/null 2>&1 || { echo "FATAL: $SECRET is not set in yugma-dukaan-prod. Run: firebase functions:secrets:set $SECRET --project production"; exit 1; }
  90:           done
  91:           echo "All required secrets verified."
  92: 
  93:       - name: Deploy Firestore rules + indexes
  94:         run: firebase deploy --only firestore:rules,firestore:indexes --project production
  95: 
  96:       - name: Deploy Storage rules
  97:         run: firebase deploy --only storage --project production
  98: 
  99:       - name: Deploy Cloud Functions
 100:         if: ${{ hashFiles('functions/package.json') != '' }}
 101:         run: firebase deploy --only functions --project production
 102: 
 103:       - name: Build marketing site
 104:         if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
 105:         working-directory: apps/marketing_site
 106:         run: |
 107:           npm ci
 108:           npm run build
 109: 
 110:       - name: Deploy marketing hosting target
 111:         if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
 112:         run: firebase deploy --only hosting:marketing --project production
 113: 
 114:       - name: Cleanup credentials
 115:         if: always()
 116:         run: rm -f /tmp/sa-key.json

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "defineSecret|GITHUB_PAT|JOIN_TOKEN_HMAC_SECRET" -n functions/src' in C:\Alok\Business Projects\Almira-Project
 succeeded in 641ms:
functions/src\generate_wa_me_link.ts:57:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
functions/src\generate_wa_me_link.ts:58:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\join_decision_circle.ts:59:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
functions/src\join_decision_circle.ts:60:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\provision_new_shop.ts:45:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\trigger_marketing_rebuild.ts:18://   #3: GitHub PAT rotation → update via `firebase functions:secrets:set GITHUB_PAT`
functions/src\trigger_marketing_rebuild.ts:20:// Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
functions/src\trigger_marketing_rebuild.ts:29:import { defineSecret, defineString } from 'firebase-functions/params';
functions/src\trigger_marketing_rebuild.ts:34:const githubPat = defineSecret('GITHUB_PAT');
functions/src\trigger_marketing_rebuild.ts:151:        'GITHUB_PAT secret is empty — cannot trigger workflow_dispatch. ' +
functions/src\trigger_marketing_rebuild.ts:152:          'Run: firebase functions:secrets:set GITHUB_PAT',
functions/src\lib\hmac_join_token.ts:7:// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
functions/src\lib\hmac_join_token.ts:40: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
functions/src\lib\hmac_join_token.ts:44:  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
functions/src\lib\hmac_join_token.ts:51:      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
functions/src\lib\hmac_join_token.ts:52:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"process\\.env\\.|defineSecret\\(|secrets: \\[\" -n functions/src | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 452ms:
functions/src\firestore_backup.ts:53:    process.env.GCLOUD_PROJECT ||
functions/src\firestore_backup.ts:54:    process.env.GCP_PROJECT ||
functions/src\firestore_backup.ts:55:    process.env.FIREBASE_PROJECT_ID;
functions/src\join_decision_circle.ts:60:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\trigger_marketing_rebuild.ts:34:const githubPat = defineSecret('GITHUB_PAT');
functions/src\trigger_marketing_rebuild.ts:64:    secrets: [githubPat],
functions/src\generate_wa_me_link.ts:58:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\provision_new_shop.ts:45:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\lib\hmac_join_token.ts:40: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
functions/src\lib\hmac_join_token.ts:44:  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'firebase --version; firebase functions:secrets:access --help | Select-Object -First 50' in C:\Alok\Business Projects\Almira-Project
2026-05-07T20:32:39.450241Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.6 seconds
Output:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at Object.load (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\index.js:64:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\index.js:51:23)
    at Module._compile (node:internal/modules/cjs/loader:1804:14)
    at Object..js (node:internal/modules/cjs/loader:1936:10)
    at Module.load (node:internal/modules/cjs/loader:1525:32) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at Object.load (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\index.js:64:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\index.js:51:23)
    at Module._compile (node:internal/modules/cjs/loader:1804:14)
    at Object..js (node:internal/modules/cjs/loader:1936:10)
    at Module.load (node:internal/modules/cjs/loader:1525:32) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1

 exited 1 in 1565ms:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at Object.load (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\index.js:64:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\index.js:51:23)
    at Module._compile (node:internal/modules/cjs/loader:1804:14)
    at Object..js (node:internal/modules/cjs/loader:1936:10)
    at Module.load (node:internal/modules/cjs/loader:1525:32) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at Object.load (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\index.js:64:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\index.js:51:23)
    at Module._compile (node:internal/modules/cjs/loader:1804:14)
    at Object..js (node:internal/modules/cjs/loader:1936:10)
    at Module.load (node:internal/modules/cjs/loader:1525:32) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/marketing-ci.yml | Select-Object -First 130 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 471ms:
   1: name: Marketing site CI
   2: 
   3: on:
   4:   pull_request:
   5:     branches: [main]
   6:     paths:
   7:       - 'apps/marketing_site/**'
   8:       - '.github/workflows/ci-marketing.yml'
   9:   push:
  10:     branches: [main]
  11:     paths:
  12:       - 'apps/marketing_site/**'
  13: 
  14:   workflow_dispatch:
  15:     inputs:
  16:       shop_id:
  17:         description: 'Shop ID to rebuild (e.g. sunil-trading-company)'
  18:         required: true
  19:         default: 'sunil-trading-company'
  20:         type: string
  21: 
  22:   schedule:
  23:     - cron: '30 20 * * *'
  24: 
  25: concurrency:
  26:   group: marketing-deploy-${{ github.event_name }}-${{ github.event.inputs.shop_id || 'default' }}
  27:   cancel-in-progress: true
  28: 
  29: jobs:
  30:   build-and-deploy:
  31:     name: Build and deploy Astro site
  32:     runs-on: ubuntu-latest
  33:     timeout-minutes: 10
  34:     if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
  35: 
  36:     steps:
  37:       - name: Checkout
  38:         uses: actions/checkout@v4
  39: 
  40:       - name: Setup Node 22 LTS
  41:         uses: actions/setup-node@v4
  42:         with:
  43:           node-version: '22'
  44:           cache: 'npm'
  45:           cache-dependency-path: apps/marketing_site/package-lock.json
  46: 
  47:       - name: Install dependencies
  48:         working-directory: apps/marketing_site
  49:         run: npm ci
  50: 
  51:       - name: Lint
  52:         working-directory: apps/marketing_site
  53:         run: npm run lint --if-present
  54: 
  55:       - name: Resolve shop ID
  56:         id: shop
  57:         env:
  58:           RAW_SHOP_ID: ${{ github.event.inputs.shop_id }}
  59:         run: |
  60:           SHOP_ID="${RAW_SHOP_ID}"
  61:           if [ -z "$SHOP_ID" ]; then
  62:             SHOP_ID="sunil-trading-company"
  63:           fi
  64:           if ! echo "$SHOP_ID" | grep -qE '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$'; then
  65:             echo "::error::Invalid shop_id '${SHOP_ID}'. Must be lowercase alphanumeric + hyphens, 1-63 chars."
  66:             exit 1
  67:           fi
  68:           echo "shop_id=$SHOP_ID" >> "$GITHUB_OUTPUT"
  69: 
  70:       - name: Astro build
  71:         working-directory: apps/marketing_site
  72:         env:
  73:           SHOP_ID: ${{ steps.shop.outputs.shop_id }}
  74:           FIREBASE_MARKETING_READONLY_SA_JSON: ${{ secrets.FIREBASE_MARKETING_READONLY_SA_JSON }}
  75:           FIREBASE_STORAGE_BUCKET: yugma-dukaan-dev.firebasestorage.app
  76:         run: npm run build
  77: 
  78:       - name: Check bundle size
  79:         working-directory: apps/marketing_site
  80:         run: |
  81:           if [ -d dist ]; then
  82:             SIZE=$(du -sb dist/index.html 2>/dev/null | awk '{print $1}' || echo 0)
  83:             echo "index.html size: $SIZE bytes"
  84:             if [ "$SIZE" -gt 102400 ]; then
  85:               echo "::warning::index.html exceeds 100 KB target"
  86:             fi
  87:           fi
  88: 
  89:       # A4: DPDP Â§6 + Brief Constraint 4 â€” the live marketing site MUST NOT
  90:       # fetch fonts from third-party CDNs (leaks visitor IP to Google). Fail
  91:       # the build if any rendered HTML or CSS references the Google Fonts
  92:       # hosts. Self-hosted woff2 files live under public/fonts/.
  93:       - name: Verify no third-party font CDN
  94:         working-directory: apps/marketing_site
  95:         run: |
  96:           if [ ! -d dist ]; then
  97:             echo "::error::dist/ missing â€” astro build must run first"
  98:             exit 1
  99:           fi
 100:           if grep -rn -E 'fonts\.googleapis\.com|fonts\.gstatic\.com' dist/; then
 101:             echo "::error::Google Fonts CDN reference found in dist/ â€” self-host all Constraint 4 fonts via public/fonts/."
 102:             exit 1
 103:           fi
 104:           echo "OK: no third-party font CDN references in dist/"
 105: 
 106:       - name: Upload dist artifact
 107:         uses: actions/upload-artifact@v4
 108:         with:
 109:           name: marketing-dist
 110:           path: apps/marketing_site/dist/
 111: 
 112:       - name: Deploy to Firebase Hosting
 113:         if: ${{ github.event_name != 'pull_request' }}
 114:         uses: FirebaseExtended/action-hosting-deploy@v0
 115:         with:
 116:           repoToken: ${{ secrets.GITHUB_TOKEN }}
 117:           firebaseServiceAccount: ${{ secrets.FIREBASE_SERVICE_ACCOUNT }}
 118:           channelId: live
 119:           # For shop #2, add marketing-{slug} to firebase.json + .firebaserc
 120:           target: marketing-${{ steps.shop.outputs.shop_id }}
 121:           projectId: yugma-dukaan-dev
 122: 
 123:   notify-on-failure:
 124:     name: Notify on build failure
 125:     runs-on: ubuntu-latest
 126:     needs: build-and-deploy
 127:     if: ${{ failure() }}
 128:     steps:
 129:       - name: Log failure for ops
 130:         run: |

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/orders/order_detail_screen.dart | Select-Object -Skip 360 -First 160 | ForEach-Object -Begin {$i=361} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 466ms:
 361:         boxShadow: YugmaShadows.card,
 362:       ),
 363:       child: Column(
 364:         children: [
 365:           for (var i = 0; i < project.lineItems.length; i++) ...[
 366:             if (i > 0) Divider(color: theme.shopDivider, height: 1),
 367:             Padding(
 368:               padding: const EdgeInsets.all(YugmaSpacing.s3),
 369:               child: Row(
 370:                 children: [
 371:                   Expanded(
 372:                     child: Text(
 373:                       project.lineItems[i].skuName,
 374:                       style: theme.bodyDeva.copyWith(
 375:                         color: theme.shopTextPrimary,
 376:                       ),
 377:                     ),
 378:                   ),
 379:                   Text(
 380:                     'Ã—${project.lineItems[i].quantity}',
 381:                     style: theme.monoNumeral.copyWith(
 382:                       fontSize: YugmaTypeScale.caption,
 383:                       color: theme.shopTextSecondary,
 384:                     ),
 385:                   ),
 386:                   const SizedBox(width: YugmaSpacing.s2),
 387:                   Text(
 388:                     'â‚¹${formatInr(project.lineItems[i].effectivePrice)}',
 389:                     style: theme.monoNumeral.copyWith(
 390:                       fontSize: YugmaTypeScale.body,
 391:                       fontWeight: FontWeight.w600,
 392:                       color: theme.shopTextPrimary,
 393:                     ),
 394:                   ),
 395:                 ],
 396:               ),
 397:             ),
 398:           ],
 399:         ],
 400:       ),
 401:     );
 402:   }
 403: 
 404:   /// B-6: Generate invoice PDF and share via platform sheet.
 405:   Future<void> _generateAndShareInvoice(
 406:     BuildContext context,
 407:     Project project,
 408:   ) async {
 409:     try {
 410:       // Show loading indicator.
 411:       if (context.mounted) {
 412:         ScaffoldMessenger.of(context).showSnackBar(
 413:           SnackBar(
 414:             content: Text(
 415:               strings.receiptGenerating,
 416:               style: context.yugmaTheme.bodyDeva,
 417:             ),
 418:             duration: const Duration(seconds: 2),
 419:           ),
 420:         );
 421:       }
 422: 
 423:       // A2: Load full-glyph Devanagari TTFs from the app bundle so Hindi
 424:       // strings render correctly in the shared PDF. Pre-A2 this fell back
 425:       // to pw.Font.helvetica() which has zero Devanagari coverage â€”
 426:       // customers received empty boxes for every Hindi string (F021).
 427:       final fonts = await InvoiceFonts.loadFromBundle();
 428:       if (!context.mounted) return;
 429: 
 430:       final template = InvoiceTemplate(
 431:         devaDisplayFont: fonts.devaDisplay,
 432:         devaBodyFont: fonts.devaBody,
 433:         devaBodyFontItalic: fonts.devaBodyItalic,
 434:         monoFont: fonts.mono,
 435:       );
 436: 
 437:       // Assemble the payload. Read shop tokens from onboarding state.
 438:       // The onboardingControllerProvider is available via ProviderScope.
 439:       final container = ProviderScope.containerOf(context);
 440:       final onboardingState =
 441:           container.read(onboardingControllerProvider).valueOrNull;
 442:       if (onboardingState == null) return;
 443: 
 444:       final customerName =
 445:           onboardingState.user.displayName ?? strings.receiptCustomerFallback;
 446: 
 447:       final payload = InvoicePayload(
 448:         project: project,
 449:         shopTokens: onboardingState.themeTokens,
 450:         customerDisplayName: customerName,
 451:       );
 452: 
 453:       // Generate PDF bytes.
 454:       final pdfBytes = await template.generate(payload);
 455: 
 456:       // Save to temp directory.
 457:       final tempDir = await getTemporaryDirectory();
 458:       final date = project.committedAt ?? project.createdAt;
 459:       final fileName = InvoiceTemplate.fileName(project.projectId, date);
 460:       final file = File('${tempDir.path}/$fileName');
 461:       await file.writeAsBytes(pdfBytes);
 462: 
 463:       // Share via platform sheet.
 464:       await Share.shareXFiles(
 465:         [XFile(file.path)],
 466:         subject: strings.receiptShareSubject(project.projectId),
 467:       );
 468:     } catch (e) {
 469:       if (context.mounted) {
 470:         ScaffoldMessenger.of(context).showSnackBar(
 471:           SnackBar(
 472:             content: Text(
 473:               strings.receiptGenerationError('$e'),
 474:               style: context.yugmaTheme.bodyDeva,
 475:             ),
 476:             backgroundColor: Colors.red.shade700,
 477:           ),
 478:         );
 479:       }
 480:     }
 481:   }
 482: }
 483: 
 484: /// A single row in the vertical timeline.
 485: class _TimelineRow extends StatelessWidget {
 486:   const _TimelineRow({
 487:     required this.entry,
 488:     required this.isFirst,
 489:     required this.isLast,
 490:     required this.strings,
 491:   });
 492: 
 493:   final _TimelineEntry entry;
 494:   final bool isFirst;
 495:   final bool isLast;
 496:   final AppStrings strings;
 497: 
 498:   @override
 499:   Widget build(BuildContext context) {
 500:     final theme = context.yugmaTheme;
 501:     final activeColor = entry.isActive ? theme.shopPrimary : theme.shopDivider;
 502:     final textColor =
 503:         entry.isActive ? theme.shopTextPrimary : theme.shopTextMuted;
 504: 
 505:     return IntrinsicHeight(
 506:       child: Row(
 507:         crossAxisAlignment: CrossAxisAlignment.start,
 508:         children: [
 509:           // Timeline line + dot
 510:           SizedBox(
 511:             width: 32,
 512:             child: Column(
 513:               children: [
 514:                 // Top line (hidden for first)
 515:                 if (!isFirst)
 516:                   Container(width: 2, height: 8, color: activeColor),
 517:                 // Dot
 518:                 Container(
 519:                   width: entry.isCurrent ? 16 : 12,
 520:                   height: entry.isCurrent ? 16 : 12,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/test/features/orders/invoice_template_test.dart apps/customer_app/test/golden/typography_smoke_test.dart | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 449ms:
diff --git a/apps/customer_app/test/features/orders/invoice_template_test.dart b/apps/customer_app/test/features/orders/invoice_template_test.dart
new file mode 100644
index 0000000..97da070
--- /dev/null
+++ b/apps/customer_app/test/features/orders/invoice_template_test.dart
@@ -0,0 +1,135 @@
+// =============================================================================
+// invoice_template_test.dart
+// -----------------------------------------------------------------------------
+// Locks the contract that invoice PDFs render Devanagari with bundled
+// full-glyph TTFs (Tiro Devanagari Hindi + Mukta + DM Mono) — never via
+// the `pdf` package's built-in Helvetica which has zero Devanagari coverage.
+//
+// This is a regression net for F021 (TODO marker in order_detail_screen.dart
+// pre-A2): customers tapping "Share invoice" used to receive a PDF with
+// empty boxes for every Hindi string. A2 replaces helvetica() with TTF
+// loads via rootBundle. The test asserts both:
+//
+//   1. Loading the bundled fonts succeeds (rootBundle finds them at the
+//      pubspec-declared assets/fonts/full/ paths).
+//   2. The InvoiceTemplate accepts those fonts and produces a non-empty
+//      PDF byte stream.
+//
+// We deliberately do NOT compare PDF bytes against a golden file — PDF
+// output is non-deterministic (timestamps, internal object ordering). The
+// contract that matters is "fonts loaded + PDF generated", not pixel parity.
+// =============================================================================
+
+import 'dart:typed_data';
+
+import 'package:customer_app/features/orders/invoice_fonts.dart';
+import 'package:flutter/services.dart';
+import 'package:flutter_test/flutter_test.dart';
+import 'package:lib_core/lib_core.dart';
+import 'package:pdf/widgets.dart' as pw;
+
+void main() {
+  // rootBundle requires Flutter test bindings.
+  TestWidgetsFlutterBinding.ensureInitialized();
+
+  group('InvoiceFonts — Devanagari TTF bundling (A2)', () {
+    test('loads all required full-glyph fonts from assets/fonts/full/',
+        (() async {
+      final fonts = await InvoiceFonts.loadFromBundle();
+
+      // Each font field is a `pw.Font` instance with non-empty glyph data.
+      expect(fonts.devaDisplay, isA<pw.Font>());
+      expect(fonts.devaBody, isA<pw.Font>());
+      expect(fonts.devaBodyItalic, isA<pw.Font>());
+      expect(fonts.mono, isA<pw.Font>());
+    }));
+
+    test('does NOT use pw.Font.helvetica() for any Devanagari role', () async {
+      // Negative assertion: Helvetica has no Devanagari glyphs and was the
+      // pre-A2 source of empty-box PDFs (TODO F021). The loader must not
+      // fall back to Helvetica when bundle assets are present.
+      final fonts = await InvoiceFonts.loadFromBundle();
+
+      final helvetica = pw.Font.helvetica();
+      final helveticaName = helvetica.fontName;
+
+      expect(fonts.devaDisplay.fontName, isNot(equals(helveticaName)),
+          reason: 'devaDisplay must be Tiro Devanagari Hindi, not Helvetica');
+      expect(fonts.devaBody.fontName, isNot(equals(helveticaName)),
+          reason: 'devaBody must be Mukta, not Helvetica');
+      expect(fonts.devaBodyItalic.fontName, isNot(equals(helveticaName)),
+          reason: 'devaBodyItalic must be a Mukta variant, not Helvetica');
+    });
+
+    test('full TTF is significantly larger than subset TTF (full coverage)',
+        () async {
+      // A full-glyph TTF carries the entire Devanagari Unicode block; a
+      // subset bundles only the ~200 glyphs we sampled from strings_*.dart.
+      // If someone accidentally points loadFromBundle at the subset TTF,
+      // PDFs would lose coverage for arbitrary customer names.
+      final fullTiro = await rootBundle.load(
+          'packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf');
+      final fullSize = fullTiro.lengthInBytes;
+      // Empirically the full TTF is >300 KB; the subset is <80 KB. Pick a
+      // floor that's clearly above the subset to catch a mis-wire.
+      expect(fullSize, greaterThan(150 * 1024),
+          reason:
+              'Full Tiro TTF is suspiciously small ($fullSize bytes) — '
+              'pubspec may be bundling the subset by mistake');
+    });
+  });
+
+  group('InvoiceTemplate — generates PDF bytes with bundled fonts', () {
+    test('generate() returns non-empty Uint8List for a sample payload',
+        () async {
+      final fonts = await InvoiceFonts.loadFromBundle();
+      final template = InvoiceTemplate(
+        devaDisplayFont: fonts.devaDisplay,
+        devaBodyFont: fonts.devaBody,
+        devaBodyFontItalic: fonts.devaBodyItalic,
+        monoFont: fonts.mono,
+      );
+
+      final bytes = await template.generate(_samplePayload());
+      expect(bytes, isA<Uint8List>());
+      expect(bytes.length, greaterThan(1024),
+          reason: 'PDF output is suspiciously small — generation likely '
+              'failed silently');
+      // PDF magic header.
+      expect(bytes[0], equals(0x25)); // %
+      expect(bytes[1], equals(0x50)); // P
+      expect(bytes[2], equals(0x44)); // D
+      expect(bytes[3], equals(0x46)); // F
+    });
+  });
+}
+
+InvoicePayload _samplePayload() {
+  final shopTokens = ShopThemeTokens.sunilTradingCompanyDefault();
+  final project = Project(
+    projectId: 'test_project_123456',
+    shopId: 'sunil-trading-company',
+    customerId: 'test_customer_id',
+    customerUid: 'test_customer_uid',
+    state: ProjectState.committed,
+    createdAt: DateTime(2026, 5, 6, 10, 0),
+    committedAt: DateTime(2026, 5, 6, 14, 30),
+    lineItems: const [
+      LineItem(
+        lineItemId: 'li_1',
+        skuId: 'sku_almirah_5door',
+        skuName: 'पाँच दरवाज़े वाली अलमारी',
+        quantity: 1,
+        unitPriceInr: 12499,
+      ),
+    ],
+    totalAmount: 12499,
+    paymentMethod: 'upi',
+  );
+  return InvoicePayload(
+    project: project,
+    shopTokens: shopTokens,
+    // Mixed Devanagari + Latin diacritic — exercises full glyph coverage.
+    customerDisplayName: 'Müller पाणिनी',
+  );
+}
diff --git a/apps/customer_app/test/golden/typography_smoke_test.dart b/apps/customer_app/test/golden/typography_smoke_test.dart
new file mode 100644
index 0000000..0aad16d
--- /dev/null
+++ b/apps/customer_app/test/golden/typography_smoke_test.dart
@@ -0,0 +1,106 @@
+// =============================================================================
+// typography_smoke_test.dart
+// -----------------------------------------------------------------------------
+// Locks the Brief v1.4 Constraint 4 typography stack: Tiro Devanagari Hindi
+// (Devanagari display) + Mukta (Devanagari body) + Fraunces (English display)
+// + EB Garamond (English body) + DM Mono (numerals).
+//
+// The test does NOT compare pixel-level rendering (golden image diffs are
+// flaky across the matrix of 5 release-blocking devices). Instead, it
+// asserts that:
+//
+//   1. Each Text widget rendered with `fontFamily: <YugmaFont>` resolves to
+//      that family in the Element tree — i.e. Flutter is loading the font
+//      we declared in pubspec.yaml's `fonts:` block, not silently falling
+//      back to Roboto.
+//
+//   2. A negative assertion: no resolved fontFamily equals 'Roboto' or is
+//      null/empty for the families we control.
+//
+// If pubspec.yaml's `fonts:` block is missing or mis-declared, this test
+// goes red because Flutter's runtime swaps the requested family for Roboto
+// (or the platform default) and the resolved style reflects that fallback.
+// =============================================================================
+//
+// Prerequisites:
+//   - tools/generate_devanagari_subset.sh has been run (TTFs present)
+//   - tools/generate_latin_subset.sh has been run (TTFs present)
+//   - apps/customer_app/pubspec.yaml has the `fonts:` block
+
+import 'package:flutter/material.dart';
+import 'package:flutter_test/flutter_test.dart';
+import 'package:lib_core/lib_core.dart' show YugmaFonts;
+
+void main() {
+  group('Typography stack — Constraint 4 lock', () {
+    // Sample Devanagari + Latin text. Source: AppStringsHi-style strings
+    // from packages/lib_core/lib/src/locale/strings_hi.dart, plus a
+    // representative Latin name with diacritics to exercise the extended
+    // range we subset for Fraunces / EB Garamond.
+    const samples = <String, String>{
+      'Tiro Devanagari Hindi': 'सुनील ट्रेडिंग कंपनी',
+      'Mukta': 'अयोध्या में आपका स्वागत है',
+      'Fraunces': 'Sunil Trading Company',
+      'EB Garamond': 'Müller, Søren — naya ghar',
+      'DM Mono': '₹ 12,499',
+    };
+
+    testWidgets('every Constraint 4 family renders without Roboto fallback',
+        (tester) async {
+      await tester.pumpWidget(
+        MaterialApp(
+          home: Scaffold(
+            body: Column(
+              children: samples.entries
+                  .map(
+                    (entry) => Text(
+                      entry.value,
+                      key: Key('typography_smoke_${entry.key}'),
+                      // Pass package: 'lib_core' — Flutter internally stores
+                      // fontFamily as 'packages/lib_core/<family>', which is
+                      // the exact name registered in the FontManifest. This
+                      // validates that package resolution is wired correctly.
+                      style: TextStyle(
+                        fontFamily: entry.key,
+                        package: 'lib_core',
+                        fontSize: 18,
+                      ),
+                    ),
+                  )
+                  .toList(),
+            ),
+          ),
+        ),
+      );
+
+      for (final family in samples.keys) {
+        final finder = find.byKey(Key('typography_smoke_$family'));
+        expect(finder, findsOneWidget, reason: '$family Text not found');
+
+        final widget = tester.widget<Text>(finder);
+        final resolved = widget.style?.fontFamily;
+
+        // Flutter sets fontFamily = 'packages/<pkg>/<family>' when package is
+        // specified. Asserting this catches: (a) missing pubspec fonts: block,
+        // (b) wrong package name, (c) YugmaFonts constant drift.
+        final expected = 'packages/lib_core/$family';
+        expect(
+          resolved,
+          equals(expected),
+          reason: '$family: expected fontFamily=$expected, got $resolved — '
+              'check lib_core/pubspec.yaml fonts: block and YugmaFonts constants',
+        );
+      }
+    });
+
+    test('YugmaFonts constants match the Constraint 4 family list', () {
+      // Catches accidental rename of a font-family identifier on the
+      // packages/lib_core side without a matching pubspec asset rename.
+      expect(YugmaFonts.devaDisplay, equals('Tiro Devanagari Hindi'));
+      expect(YugmaFonts.devaBody, equals('Mukta'));
+      expect(YugmaFonts.enDisplay, equals('Fraunces'));
+      expect(YugmaFonts.enBody, equals('EB Garamond'));
+      expect(YugmaFonts.mono, equals('DM Mono'));
+    });
+  });
+}
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 2010ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/provision_new_shop.ts | Select-Object -Skip 120 -First 45' in C:\Alok\Business Projects\Almira-Project
 succeeded in 529ms:
      accentColor: '#A0522D',
      whatsappNumberE164,
      upiVpa,
      brandName,
      brandNameDevanagari,
      version: 1,
    });

    // (c) /shops/{slug}/operators/{ownerUid}
    batch.set(shopRef.collection('operators').doc(ownerUid), {
      uid: ownerUid,
      shopId: slug,
      role: 'bhaiya',
      displayName: brandName,
      email: ownerEmail,
      joinedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    await batch.commit();

    // (d) Custom claims
    await admin.auth().setCustomUserClaims(ownerUid, {
      shopId: slug,
      role: 'bhaiya',
    });

    // (e) Audit trail â€” best-effort, never blocks the success return.
    try {
      await db
        .collection('system')
        .doc('shop_provisioning_log')
        .collection(slug)
        .add({
          provisionedAt: admin.firestore.FieldValue.serverTimestamp(),
          slug,
          ownerUid,
          ownerEmail,
          brandName,
          callerUid: request.auth.uid,
        });
    } catch (err) {
      logger.error('provisionNewShop: audit log write failed (non-fatal)', {
        slug,
        error: err instanceof Error ? err.message : String(err),
      });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path tools/package-lock.json; Get-ChildItem tools | Select-Object Name' in C:\Alok\Business Projects\Almira-Project
 succeeded in 440ms:
True

Name                          
----                          
dist                          
node_modules                  
src                           
audit_phase3_doc_drift.sh     
audit_project_patch_imports.sh
download_full_fonts.sh        
generate_devanagari_subset.sh 
generate_latin_subset.sh      
jest.config.js                
package-lock.json             
package.json                  
tsconfig.json                 



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/test/firestore_backup.test.ts | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 470ms:
diff --git a/functions/test/firestore_backup.test.ts b/functions/test/firestore_backup.test.ts
new file mode 100644
index 0000000..1e3aae9
--- /dev/null
+++ b/functions/test/firestore_backup.test.ts
@@ -0,0 +1,257 @@
+// =============================================================================
+// firestoreBackup tests — prod-readiness A9, drift §15.2.X.
+//
+// Coverage:
+//   1. Happy path: export submitted, /system/firestore_backups/history/{auto}
+//      written with submittedAt + outputUri + operationName.
+//   2. Failure path: exportDocuments throws → error logged + history doc
+//      written with failedAt + error.
+//   3. Project-id resolution failure: no GCLOUD_PROJECT → audit row written
+//      with `error` field, never calls exportDocuments.
+//   4. Schedule + region + retryCount config matches the project invariant
+//      (asia-south1, retryCount=0, schedule '0 4 * * *', timezone Asia/Kolkata).
+// =============================================================================
+
+/* eslint-disable @typescript-eslint/no-explicit-any */
+
+// ── Capture the onSchedule handler + config ─────────────────────────────────
+let capturedHandler: (() => Promise<void>) | null = null;
+let capturedConfig: any = null;
+
+jest.mock('firebase-functions/v2/scheduler', () => ({
+  onSchedule: jest.fn((config: any, handler: any) => {
+    capturedConfig = config;
+    capturedHandler = handler;
+    return handler;
+  }),
+}));
+
+// ── Mock logger ──────────────────────────────────────────────────────────────
+const mockLoggerInfo = jest.fn();
+const mockLoggerError = jest.fn();
+const mockLoggerWarn = jest.fn();
+
+jest.mock('firebase-functions/v2', () => ({
+  logger: {
+    info: mockLoggerInfo,
+    error: mockLoggerError,
+    warn: mockLoggerWarn,
+  },
+}));
+
+// ── Mock v1.FirestoreAdminClient (the LRO export client) ─────────────────────
+const mockExportDocuments = jest.fn();
+const mockDatabasePath = jest.fn(
+  (projectId: string, db: string) => `projects/${projectId}/databases/${db}`,
+);
+
+jest.mock('firebase-admin/firestore', () => ({
+  v1: {
+    FirestoreAdminClient: jest.fn().mockImplementation(() => ({
+      exportDocuments: mockExportDocuments,
+      databasePath: mockDatabasePath,
+    })),
+  },
+}));
+
+// ── Mock firebase-admin (data-plane firestore for audit writes) ──────────────
+const mockHistoryAdd = jest.fn(async () => ({ id: 'audit_doc_id' }));
+const mockFirestore = jest.fn(() => ({
+  collection: (name: string) => {
+    if (name === 'system') {
+      return {
+        doc: (_docId: string) => ({
+          collection: (_sub: string) => ({
+            add: mockHistoryAdd,
+          }),
+        }),
+      };
+    }
+    return {};
+  },
+}));
+(mockFirestore as any).FieldValue = {
+  serverTimestamp: () => '__server_timestamp__',
+};
+(mockFirestore as any).Timestamp = {
+  fromDate: (d: Date) => ({ _seconds: Math.floor(d.getTime() / 1000) }),
+};
+
+jest.mock('firebase-admin', () => ({
+  apps: [{ name: '[DEFAULT]' }],
+  initializeApp: jest.fn(),
+  firestore: mockFirestore,
+}));
+
+// ── Helpers ─────────────────────────────────────────────────────────────────
+const ORIGINAL_ENV = { ...process.env };
+
+function resetEnv(): void {
+  process.env = { ...ORIGINAL_ENV };
+  // Default project id for happy-path tests; tests can override / delete.
+  process.env.GCLOUD_PROJECT = 'yugma-dukaan-test';
+}
+
+async function loadModule(): Promise<void> {
+  jest.resetModules();
+  await jest.isolateModulesAsync(async () => {
+    await import('../src/firestore_backup');
+  });
+}
+
+beforeEach(async () => {
+  jest.clearAllMocks();
+  resetEnv();
+  await loadModule();
+});
+
+afterAll(() => {
+  process.env = ORIGINAL_ENV;
+});
+
+// ── Tests ────────────────────────────────────────────────────────────────────
+
+describe('firestoreBackup — onSchedule config (drift §15.2.X invariants)', () => {
+  test('schedule, region, retryCount, timezone match project invariants', () => {
+    expect(capturedConfig).toEqual(
+      expect.objectContaining({
+        schedule: '0 4 * * *',
+        timeZone: 'Asia/Kolkata',
+        region: 'asia-south1',
+        retryCount: 0,
+        memory: '256MiB',
+      }),
+    );
+  });
+});
+
+describe('firestoreBackup — happy path', () => {
+  test('submits export to gs://{projectId}-firestore-backups/{date} and writes audit row', async () => {
+    expect(capturedHandler).not.toBeNull();
+
+    mockExportDocuments.mockResolvedValueOnce([
+      { name: 'projects/yugma-dukaan-test/databases/(default)/operations/op_123' },
+    ]);
+
+    await capturedHandler!();
+
+    // exportDocuments called with correct database path + bucket prefix.
+    expect(mockExportDocuments).toHaveBeenCalledTimes(1);
+    const [exportArgs] = mockExportDocuments.mock.calls[0] as any[];
+    expect(exportArgs.name).toBe(
+      'projects/yugma-dukaan-test/databases/(default)',
+    );
+    expect(exportArgs.outputUriPrefix).toMatch(
+      /^gs:\/\/yugma-dukaan-test-firestore-backups\/\d{4}-\d{2}-\d{2}$/,
+    );
+    expect(exportArgs.collectionIds).toEqual([]); // all collection groups
+
+    // Audit row written with success shape.
+    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
+    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
+    expect(auditDoc).toEqual(
+      expect.objectContaining({
+        outputUri: expect.stringMatching(
+          /^gs:\/\/yugma-dukaan-test-firestore-backups\/\d{4}-\d{2}-\d{2}$/,
+        ),
+        operationName:
+          'projects/yugma-dukaan-test/databases/(default)/operations/op_123',
+        projectId: 'yugma-dukaan-test',
+        executedByUid: 'system_firestore_backup',
+        durationMs: expect.any(Number),
+      }),
+    );
+    expect(auditDoc.submittedAt).toBeDefined();
+    expect(auditDoc.startedAt).toBeDefined();
+    expect(auditDoc.failedAt).toBeUndefined();
+    expect(auditDoc.error).toBeUndefined();
+
+    // No error logger calls on success.
+    expect(mockLoggerError).not.toHaveBeenCalled();
+  });
+
+  test('uses GCP_PROJECT when GCLOUD_PROJECT is unset', async () => {
+    delete process.env.GCLOUD_PROJECT;
+    process.env.GCP_PROJECT = 'yugma-dukaan-fallback';
+    loadModule();
+
+    mockExportDocuments.mockResolvedValueOnce([{ name: 'op/abc' }]);
+
+    await capturedHandler!();
+
+    const [exportArgs] = mockExportDocuments.mock.calls[0] as any[];
+    expect(exportArgs.name).toBe(
+      'projects/yugma-dukaan-fallback/databases/(default)',
+    );
+    expect(exportArgs.outputUriPrefix).toMatch(
+      /^gs:\/\/yugma-dukaan-fallback-firestore-backups\//,
+    );
+  });
+});
+
+describe('firestoreBackup — failure paths', () => {
+  test('export RPC failure logs error, writes failure audit row, and re-throws', async () => {
+    mockExportDocuments.mockRejectedValueOnce(
+      new Error('PERMISSION_DENIED: missing roles/datastore.importExportAdmin'),
+    );
+
+    // Handler must re-throw so Cloud Scheduler marks the invocation failed.
+    await expect(capturedHandler!()).rejects.toThrow('PERMISSION_DENIED');
+
+    // Error logger fired with structured fields.
+    expect(mockLoggerError).toHaveBeenCalledWith(
+      'firestoreBackup: export RPC failed',
+      expect.objectContaining({
+        projectId: 'yugma-dukaan-test',
+        error: expect.stringContaining('PERMISSION_DENIED'),
+      }),
+    );
+
+    // Audit row written with failure shape.
+    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
+    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
+    expect(auditDoc).toEqual(
+      expect.objectContaining({
+        error: expect.stringContaining('PERMISSION_DENIED'),
+        projectId: 'yugma-dukaan-test',
+        executedByUid: 'system_firestore_backup',
+      }),
+    );
+    expect(auditDoc.failedAt).toBeDefined();
+    expect(auditDoc.submittedAt).toBeUndefined();
+  });
+
+  test('missing project ID short-circuits before exportDocuments and writes failure row', async () => {
+    delete process.env.GCLOUD_PROJECT;
+    delete process.env.GCP_PROJECT;
+    delete process.env.FIREBASE_PROJECT_ID;
+    loadModule();
+
+    // Missing project ID must cause the handler to throw so Cloud Scheduler
+    // marks the run failed — not silently green with no backup attempted.
+    await expect(capturedHandler!()).rejects.toThrow(/GCLOUD_PROJECT/);
+
+    // Never reached the LRO client.
+    expect(mockExportDocuments).not.toHaveBeenCalled();
+
+    // Error logged + audit row written.
+    expect(mockLoggerError).toHaveBeenCalledWith(
+      'firestoreBackup: project ID resolution failed',
+      expect.objectContaining({
+        error: expect.stringContaining('GCLOUD_PROJECT'),
+      }),
+    );
+    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
+    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
+    expect(auditDoc.error).toMatch(/GCLOUD_PROJECT/);
+    expect(auditDoc.executedByUid).toBe('system_firestore_backup');
+  });
+
+  test('audit-write failure after success is logged but not thrown', async () => {
+    mockExportDocuments.mockResolvedValueOnce([{ name: 'op/xyz' }]);
+    mockHistoryAdd.mockRejectedValueOnce(new Error('Firestore unavailable'));
+
+    // Handler must not throw — audit write failure is best-effort.
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/test/firestore_backup.test.ts | Select-Object -Skip 260 -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 455ms:
+    await expect(capturedHandler!()).resolves.toBeUndefined();
+  });
+});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2576ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/firestore_backup.test.ts
PASS test/update_message_preview.test.ts
PASS test/multi_tenant_audit.test.ts
PASS test/breach_notifier.test.ts
PASS test/hmac_join_token.test.ts
PASS test/join_decision_circle.test.ts
PASS test/kill_switch.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/aggregate_cost_attribution.test.ts
PASS test/provision_new_shop.test.ts

Test Suites: 11 passed, 11 total
Tests:       107 passed, 107 total
Snapshots:   0 total
Time:        1.441 s, estimated 24 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run test:rules -- --runInBand' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-07T20:34:02.197887Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 5.7 seconds
Total output lines: 4640
Output:

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js --runInBand

FAIL src/cross_tenant_integrity.test.ts
  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/udhaarLedger (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/feedback (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/projects (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customers (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customer_memory (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/chatThreads (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/decision_circles (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/telemetry (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/today_tasks (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/operators (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/theme (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/featureFlags (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/inventory (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/voiceNotes (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0 doc (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot create a doc in shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot update shop_0/theme/current

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_mo…46022 tokens truncated…
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › schema enforcement — extra field is rejected

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › schema enforcement — missing field is rejected

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › backdated consentedAt (client-supplied Date) is rejected

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › consent create blocked when shop is deactivated

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › consent create blocked when parent customer doc does not exist

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › cross-shop spoof — anon customer of shop_1 cannot read consentLog under any other shop

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 52 |[39m
     [90m 53 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 54 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 55 |[39m })[33m;[39m
     [90m 56 |[39m
     [90m 57 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_integrity.test.ts:54:17)

FAIL src/cross_tenant_storage.test.ts
  ● Storage rules — voice_notes › shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › customer (phone sign-in) cannot upload voice note (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload with wrong content type is rejected (must be audio/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › same-shop operator can upload valid voice note (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › shop_1 operator cannot upload branding to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › customer (phone sign-in) cannot upload branding (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload with wrong content type is rejected (must be image/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › same-shop operator can upload valid branding image (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › unauthenticated upload is rejected

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › path outside /shops/* is denied

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › branding read is public (marketing site path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 69 |[39m
     [90m 70 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 71 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 72 |[39m })[33m;[39m
     [90m 73 |[39m
     [90m 74 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_storage.test.ts:71:17)

Test Suites: 2 failed, 2 total
Tests:       219 failed, 219 total
Snapshots:   0 total
Time:        3.283 s
Ran all test suites.

 exited 1 in 5722ms:

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js --runInBand

FAIL src/cross_tenant_integrity.test.ts
  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/udhaarLedger (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/feedback (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/projects (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customers (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customer_memory (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/chatThreads (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/decision_circles (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/telemetry (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/today_tasks (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/operators (private)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/theme (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/featureFlags (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/inventory (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/voiceNotes (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0 doc (public by design)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot create a doc in shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot update shop_0/theme/current

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1/theme/current

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: interest

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: interestRate

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: overdueFee

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: dueDate

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: lendingTerms

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: borrowerObligation

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: defaultStatus

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: collectionAttempt

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › allows udhaar write with only permitted fields

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › catch-all default deny › unknown top-level collection is denied for any user

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › catch-all default deny › unauthenticated user cannot read any shop

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=purge_scheduled rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=purged rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=active allows operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating rejects theme/current writes

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating still allows reads (DPDP retention window)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › udhaar forbidden-field write is rejected at rule layer even from authenticated operator (PRD I6.12 AC #6 + ADR-010)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › udhaar operator write with only allowed fields succeeds (no false positives)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › customer cannot write to udhaarLedger at all (ADR-010 shopkeeper-initiated only)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › theme/current writes are operator-only (customer partition rejection)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close with matched Triple Zero succeeds

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close with mismatched amounts is REJECTED

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close where mismatch is repaired in same write succeeds

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › non-close state transitions still allow transient mismatch

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › shop_1 operator cannot read shop_0 feedback (cross-tenant)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › shop_1 operator can read own shop_1 feedback

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer can create own customer_nps feedback

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer cannot create shopkeeper_burnout_self_report (wrong role)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer cannot spoof authorUid as another user

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › feedback is immutable after create (no update)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › feedback is not deletable

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_1 operator can read /shops/shop_1/chatThreads (own shop — no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › legacy /decisionCircle path has no matching rule — operator read is denied (default-deny)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › legacy /decisionCircle path has no matching rule — operator write is denied (default-deny)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.3 — /system/* reads restricted to isYugmaAdmin › shop_1 operator cannot read /system/audit_results (bhaiya claim, not yugmaAdmin)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.3 — /system/* reads restricted to isYugmaAdmin › anonymous customer cannot read /system/audit_results

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.4 — multiTenantAudit missing-shopId detection › doc without shopId field is flagged by the fixed audit condition

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.4 — multiTenantAudit missing-shopId detection › old broken condition silently misses docs with no shopId field

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/feedback

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/projects

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/customers

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/customer_memory

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/chatThreads

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/decision_circles

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/telemetry

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/today_tasks

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/operators

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/udhaarLedger

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/feedback

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/projects

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/customers

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/customer_memory

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/chatThreads

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/decision_circles

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/telemetry

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/today_tasks

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/operators

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator can read own /shops/shop_2 doc (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › shop_1 operator cannot create project under shop_0 (missing callerShopId check)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › operator cannot mutate shopId on own project (ownership immutability)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › operator cannot mutate customerUid on own project (ownership immutability)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects customerId mismatch

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects amountReceivedByShop != 0

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects pre-set paidAt

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r2/r4 (Codex r1 #1, narrowed by r4) — Google-signed user without shopId claim cannot create project (operator pre-claim window)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own draft (Five Truths #2 OTP-at-commit gate)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › shop_1 operator cannot create chatThread under shop_0 (cross-tenant)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread create requires customerUid to match caller uid

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread create is frozen when shop is deactivating

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update cannot mutate shopId (field allowlist)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update cannot mutate customerUid (field allowlist)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update is frozen when shop is deactivating

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update of allowed field succeeds (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › C3.2 AC#3 — customer can update lineItemsCount on own draft (denormalized count sync)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › shop_1 operator cannot create message in shop_0 thread (cross-tenant)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › non-member (wrong uid, same shop) cannot send message in a thread they do not own

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › thread owner can send message (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer cannot mutate own shopId field

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer cannot mutate own customerId field

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer can update own allowed profile fields (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › same-shop customer can create DC (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create denied when no project owns the dcId

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create denied when project is owned by a different uid

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create succeeds when caller owns the matching project (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC body projectId mismatch denied (path bound, body lies)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC body primaryCustomerUid != caller denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC create with extra unexpected field denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update cannot mutate creatorUid (ownership immutability)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update cannot mutate shopId (ownership immutability)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update of personas succeeds (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can read own DC

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can update own DC personas

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — no-claim customer cannot read DC owned by different primaryCustomerUid

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › same-shop stranger (not thread owner, not operator) cannot update readByUids

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › thread owner (customerUid) can update readByUids (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › same-shop operator can update readByUids (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer cannot self-set isPhoneVerified (CF-only field)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer cannot self-mutate previousProjectIds (CF-only field)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer can update displayName and updatedAt (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › operator can update customer displayName (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer can update lineItems and totalAmount on own draft project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own committed project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own paid project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own delivering project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator cannot mutate projectId (identity field)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator cannot mutate customerId (identity field)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › Phase 7c — operator client-side lastMessagePreview write is now DENIED (CF-only field)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › Phase 7c — operator client-side lastMessageAt write is now DENIED (CF-only field)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can update state + paidAt + updatedAt (no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can revert committed project to draft (ProjectOperatorRevertPatch)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=paid via REST

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=delivering via REST

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=closed via REST

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot move awaiting_verification → paid via REST

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate amountReceivedByShop via REST

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate paidAt via REST

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer CAN move committed → awaiting_verification (UPI claim)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD: paymentMethod-only update succeeds while in committed

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD: paymentMethod="upi" same-state write is REJECTED

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD same-state write REJECTED on paid project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: draft → negotiating succeeds

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: negotiating → negotiating (re-propose) succeeds

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: committed → negotiating REJECTED

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate customerVpa same-state on paid project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate customerVpa same-state on committed project

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification cannot mutate lineItems

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification REJECTED if paymentMethod is cod

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate customerVpa

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate lineItems (server-authoritative on commit)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed SUCCEEDS with the commit-branch allowlist exactly

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate lineItems

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → cancelled SUCCEEDS with state-only write

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid REJECTED if amountReceivedByShop != totalAmount

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid SUCCEEDS with matched Triple Zero

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid from awaiting_verification succeeds

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert without revertedByUid is denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert that does not null paidAt is denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator can revert from paid (any reachable post-draft state, no false positive)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert audit row create succeeds when caller is operator

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert audit row update is denied (append-only)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r3 (Codex r3 #2) — operator revert with empty-string revertReason is denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — audit row read by anonymous user is denied

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › anonymous customer of shop_1 can create OWN consent record

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › phone-verified customer of shop_1 can create OWN consent record

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › shop_1 customer CANNOT create consent under shop_2 customer doc

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › shop_1 customer CANNOT read shop_2 customer consentLog

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › shop_1 operator CAN read shop_1 customer consentLog (audit)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › shop_1 operator CANNOT read shop_2 customer consentLog (cross-tenant audit barrier)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › customer can read OWN consentLog (DPDP §11 right to know)

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › shop_1 operator CANNOT self-consent on behalf of a customer

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › consentLog rows are immutable — update is forbidden

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › consentLog rows are immutable — delete is forbidden

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › schema enforcement — extra field is rejected

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › schema enforcement — missing field is rejected

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › backdated consentedAt (client-supplied Date) is rejected

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › consent create blocked when shop is deactivated

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › consent create blocked when parent customer doc does not exist

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › A5 — DPDP consent log isolation + immutability › cross-shop spoof — anon customer of shop_1 cannot read consentLog under any other shop

    TypeError: fetch failed

    [0m [90m 41 |[39m
     [90m 42 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 43 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 44 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 45 |[39m     firestore[33m:[39m {
     [90m 46 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:43:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 52 |[39m
     [90m 53 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 54 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 55 |[39m })[33m;[39m
     [90m 56 |[39m
     [90m 57 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_integrity.test.ts:54:17)

FAIL src/cross_tenant_storage.test.ts
  ● Storage rules — voice_notes › shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › customer (phone sign-in) cannot upload voice note (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload with wrong content type is rejected (must be audio/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › same-shop operator can upload valid voice note (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › shop_1 operator cannot upload branding to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › customer (phone sign-in) cannot upload branding (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload with wrong content type is rejected (must be image/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › same-shop operator can upload valid branding image (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › unauthenticated upload is rejected

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › path outside /shops/* is denied

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › branding read is public (marketing site path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 69 |[39m
     [90m 70 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 71 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 72 |[39m })[33m;[39m
     [90m 73 |[39m
     [90m 74 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_storage.test.ts:71:17)

Test Suites: 2 failed, 2 total
Tests:       219 failed, 219 total
Snapshots:   0 total
Time:        3.283 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\apps\marketing_site
2026-05-07T20:34:07.267986Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.2 seconds
Output:

> yugma-dukaan-marketing@1.0.0 build
> astro build

16:34:07 [types] Generated 27ms
16:34:07 [build] output: "static"
16:34:07 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
16:34:07 [build] Collecting build info...
16:34:07 [build] ✓ Completed in 35ms.
16:34:07 [build] Building static entrypoints...
16:34:07 [ERROR] [vite] [31mx[39m Build failed in 17ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

 exited 1 in 2200ms:

> yugma-dukaan-marketing@1.0.0 build
> astro build

16:34:07 [types] Generated 27ms
16:34:07 [build] output: "static"
16:34:07 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
16:34:07 [build] Collecting build info...
16:34:07 [build] ✓ Completed in 35ms.
16:34:07 [build] Building static entrypoints...
16:34:07 [ERROR] [vite] [31mx[39m Build failed in 17ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/src/layouts/BaseLayout.astro | Select-Object -First 260 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:
   1: ---
   2: // Base layout for all marketing pages.
   3: // Per M5.1 AC #2: <100KB initial bundle including subset Devanagari font.
   4: // Per Constraint 4: 5 fonts only â€” Tiro Devanagari Hindi, Mukta, Fraunces,
   5: // EB Garamond, DM Mono.
   6: //
   7: // Design system: Workshop Almanac v1.1
   8: // Aesthetic: Artisan Industrial â€” warm family shopkeeper meets honest iron.
   9: interface Props {
  10:   title: string;
  11:   description?: string;
  12: }
  13: 
  14: const { title, description = '' } = Astro.props;
  15: ---
  16: 
  17: <!doctype html>
  18: <html lang="hi">
  19:   <head>
  20:     <meta charset="utf-8" />
  21:     <meta name="viewport" content="width=device-width, initial-scale=1" />
  22:     <meta name="description" content={description} />
  23:     <title>{title}</title>
  24: 
  25:     <!--
  26:       Self-hosted Constraint 4 fonts (DPDP Â§6: no third-party fetch leaks
  27:       visitor IP to Google Fonts CDN). Subset woff2 files are generated
  28:       by tools/generate_devanagari_subset.sh + tools/generate_latin_subset.sh
  29:       and copied to public/fonts/ at A4 time. Long-lived cache headers are
  30:       set in firebase.json so the browser revalidates only when the file
  31:       hash changes.
  32:     -->
  33:     <style is:global>
  34:       @font-face {
  35:         font-family: 'Tiro Devanagari Hindi';
  36:         font-style: normal;
  37:         font-weight: 400;
  38:         font-display: swap;
  39:         src: url('/fonts/TiroDevanagariHindi-Regular.woff2') format('woff2');
  40:       }
  41:       @font-face {
  42:         font-family: 'Mukta';
  43:         font-style: normal;
  44:         font-weight: 400;
  45:         font-display: swap;
  46:         src: url('/fonts/Mukta-Regular.woff2') format('woff2');
  47:       }
  48:       @font-face {
  49:         font-family: 'Mukta';
  50:         font-style: normal;
  51:         font-weight: 500;
  52:         font-display: swap;
  53:         src: url('/fonts/Mukta-Medium.woff2') format('woff2');
  54:       }
  55:       @font-face {
  56:         font-family: 'Fraunces';
  57:         font-style: normal;
  58:         font-weight: 400;
  59:         font-display: swap;
  60:         src: url('/fonts/Fraunces-Regular.woff2') format('woff2');
  61:       }
  62:       @font-face {
  63:         font-family: 'Fraunces';
  64:         font-style: normal;
  65:         font-weight: 500;
  66:         font-display: swap;
  67:         src: url('/fonts/Fraunces-Medium.woff2') format('woff2');
  68:       }
  69:       @font-face {
  70:         font-family: 'EB Garamond';
  71:         font-style: normal;
  72:         font-weight: 400;
  73:         font-display: swap;
  74:         src: url('/fonts/EBGaramond-Regular.woff2') format('woff2');
  75:       }
  76:       @font-face {
  77:         font-family: 'DM Mono';
  78:         font-style: normal;
  79:         font-weight: 400;
  80:         font-display: swap;
  81:         src: url('/fonts/DMMono-Regular.woff2') format('woff2');
  82:       }
  83:     </style>
  84: 
  85:     <style is:global>
  86:       /* ================================================================
  87:        * Yugma Dukaan Marketing â€” Workshop Almanac Design System
  88:        *
  89:        * Aesthetic: Artisan Industrial
  90:        * "A hand-bound 1960s North Indian shop ledger meets polished
  91:        *  sheesham wood, with the honest weight of iron and steel."
  92:        * ================================================================ */
  93: 
  94:       :root {
  95:         /* â”€â”€ Workshop Almanac Color Tokens (ADR-003) â”€â”€ */
  96:         --color-primary: #6B3410;
  97:         --color-primary-deep: #4A2308;
  98:         --color-secondary: #8B4513;
  99:         --color-accent: #B8860B;
 100:         --color-accent-glow: #D4A547;
 101:         --color-background: #FAF3E7;
 102:         --color-bg-warmer: #F5EBD7;
 103:         --color-surface: #FFFAF0;
 104:         --color-text-primary: #1F1611;
 105:         --color-text-secondary: #5C4A3A;
 106:         --color-text-muted: #8B7A6B;
 107:         --color-text-on-primary: #FAF3E7;
 108:         --color-divider: rgba(107, 52, 16, 0.12);
 109:         --color-divider-solid: #E8DFD2;
 110: 
 111:         /* â”€â”€ Font families (Constraint 4: 5 only) â”€â”€ */
 112:         --font-deva-display: 'Tiro Devanagari Hindi', serif;
 113:         --font-deva-body: 'Mukta', sans-serif;
 114:         --font-en-display: 'Fraunces', serif;
 115:         --font-en-body: 'EB Garamond', serif;
 116:         --font-mono: 'DM Mono', monospace;
 117: 
 118:         /* â”€â”€ Spacing â”€â”€ */
 119:         --s1: 4px;
 120:         --s2: 8px;
 121:         --s3: 12px;
 122:         --s4: 16px;
 123:         --s5: 20px;
 124:         --s6: 24px;
 125:         --s8: 32px;
 126:         --s10: 40px;
 127:         --s12: 48px;
 128:         --s16: 64px;
 129: 
 130:         /* â”€â”€ Shadows (warm, never gray) â”€â”€ */
 131:         --shadow-card: 0 2px 8px rgba(74, 35, 8, 0.10);
 132:         --shadow-card-hover: 0 4px 16px rgba(74, 35, 8, 0.18);
 133:         --shadow-hero: 0 4px 24px rgba(0, 0, 0, 0.3);
 134:       }
 135: 
 136:       * {
 137:         margin: 0;
 138:         padding: 0;
 139:         box-sizing: border-box;
 140:       }
 141: 
 142:       html {
 143:         scroll-behavior: smooth;
 144:       }
 145: 
 146:       body {
 147:         font-family: var(--font-deva-body);
 148:         background-color: var(--color-background);
 149:         color: var(--color-text-primary);
 150:         line-height: 1.6;
 151:         -webkit-font-smoothing: antialiased;
 152:       }
 153: 
 154:       a {
 155:         color: var(--color-primary);
 156:         text-decoration: none;
 157:       }
 158: 
 159:       img {
 160:         max-width: 100%;
 161:         height: auto;
 162:       }
 163: 
 164:       /* â”€â”€ Button system (48px min touch target) â”€â”€ */
 165:       .btn {
 166:         display: inline-flex;
 167:         align-items: center;
 168:         justify-content: center;
 169:         gap: var(--s2);
 170:         min-height: 48px;
 171:         padding: var(--s3) var(--s6);
 172:         border-radius: 8px;
 173:         font-family: var(--font-deva-body);
 174:         font-size: 1rem;
 175:         font-weight: 600;
 176:         cursor: pointer;
 177:         border: none;
 178:         transition: all 0.2s ease;
 179:         text-decoration: none;
 180:       }
 181: 
 182:       .btn:hover { opacity: 0.92; transform: translateY(-1px); }
 183:       .btn:active { transform: translateY(0); }
 184: 
 185:       .btn-primary {
 186:         background-color: var(--color-primary);
 187:         color: var(--color-text-on-primary);
 188:       }
 189: 
 190:       .btn-accent {
 191:         background-color: var(--color-accent);
 192:         color: var(--color-text-on-primary);
 193:       }
 194: 
 195:       .btn-outline {
 196:         background-color: transparent;
 197:         border: 2px solid var(--color-primary);
 198:         color: var(--color-primary);
 199:       }
 200: 
 201:       .btn-outline:hover {
 202:         background-color: var(--color-primary);
 203:         color: var(--color-text-on-primary);
 204:       }
 205: 
 206:       .btn-whatsapp {
 207:         background-color: #25D366;
 208:         color: #fff;
 209:       }
 210: 
 211:       .btn-whatsapp:hover {
 212:         background-color: #1DA851;
 213:       }
 214: 
 215:       /* â”€â”€ Section system â”€â”€ */
 216:       .section {
 217:         padding: var(--s12) var(--s4);
 218:       }
 219: 
 220:       .section-inner {
 221:         max-width: 900px;
 222:         margin: 0 auto;
 223:       }
 224: 
 225:       .section-title {
 226:         font-family: var(--font-deva-display);
 227:         font-size: 1.75rem;
 228:         font-weight: 400;
 229:         color: var(--color-text-primary);
 230:         margin-bottom: var(--s2);
 231:       }
 232: 
 233:       .section-subtitle {
 234:         font-family: var(--font-en-display);
 235:         font-size: 0.9rem;
 236:         font-weight: 400;
 237:         font-style: italic;
 238:         color: var(--color-text-muted);
 239:         margin-bottom: var(--s8);
 240:       }
 241: 
 242:       /* â”€â”€ Brass divider â”€â”€ */
 243:       .brass-divider {
 244:         width: 60px;
 245:         height: 2px;
 246:         background: linear-gradient(90deg, var(--color-accent), var(--color-accent-glow), var(--color-accent));
 247:         margin: var(--s6) auto;
 248:         border: none;
 249:       }
 250: 
 251:       /* â”€â”€ Responsive â”€â”€ */
 252:       @media (min-width: 768px) {
 253:         .section {
 254:           padding: var(--s16) var(--s8);
 255:         }
 256: 
 257:         .section-title {
 258:           font-size: 2.25rem;
 259:         }
 260:       }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"font-weight:\\s*(600|700|bold)|Fraunces|font-en-display\" -n apps/marketing_site/src | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
apps/marketing_site/src\pages\visit.astro:134:    font-weight: 600;
apps/marketing_site/src\pages\visit.astro:149:    font-weight: 600;
apps/marketing_site/src\pages\privacy.astro:194:    font-weight: 700;
apps/marketing_site/src\pages\privacy.astro:266:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:432:    font-family: var(--font-en-display);
apps/marketing_site/src\pages\index.astro:487:    font-weight: 600;
apps/marketing_site/src\pages\index.astro:586:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:673:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:688:    font-weight: 600;
apps/marketing_site/src\pages\index.astro:789:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:868:    font-family: var(--font-en-display);
apps/marketing_site/src\pages\index.astro:884:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:900:    font-weight: 600;
apps/marketing_site/src\pages\index.astro:929:    font-family: var(--font-en-display);
apps/marketing_site/src\layouts\BaseLayout.astro:4:// Per Constraint 4: 5 fonts only — Tiro Devanagari Hindi, Mukta, Fraunces,
apps/marketing_site/src\layouts\BaseLayout.astro:56:        font-family: 'Fraunces';
apps/marketing_site/src\layouts\BaseLayout.astro:60:        src: url('/fonts/Fraunces-Regular.woff2') format('woff2');
apps/marketing_site/src\layouts\BaseLayout.astro:63:        font-family: 'Fraunces';
apps/marketing_site/src\layouts\BaseLayout.astro:67:        src: url('/fonts/Fraunces-Medium.woff2') format('woff2');
apps/marketing_site/src\layouts\BaseLayout.astro:114:        --font-en-display: 'Fraunces', serif;
apps/marketing_site/src\layouts\BaseLayout.astro:175:        font-weight: 600;
apps/marketing_site/src\layouts\BaseLayout.astro:234:        font-family: var(--font-en-display);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class Customer|factory Customer" -n packages/lib_core/lib/src/models packages/lib_core/lib/src/repositories; Get-Content packages/lib_core/lib/src/models/customer.dart | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
packages/lib_core/lib/src/repositories\customer_repo.dart:22:class CustomerRepoException implements Exception {
packages/lib_core/lib/src/repositories\customer_repo.dart:30:class CustomerRepo {
packages/lib_core/lib/src/models\customer.dart:13:class Customer with _$Customer {
packages/lib_core/lib/src/models\customer.dart:14:  const factory Customer({
packages/lib_core/lib/src/models\customer.dart:30:  factory Customer.fromJson(Map<String, dynamic> json) =>
packages/lib_core/lib/src/repositories\customer_memory_repo.dart:38:class CustomerMemoryRepoException implements Exception {
packages/lib_core/lib/src/repositories\customer_memory_repo.dart:46:class CustomerMemoryRepo {
packages/lib_core/lib/src/models\customer_memory.dart:57:class CustomerMemory with _$CustomerMemory {
packages/lib_core/lib/src/models\customer_memory.dart:58:  const factory CustomerMemory({
packages/lib_core/lib/src/models\customer_memory.dart:92:  factory CustomerMemory.fromJson(Map<String, dynamic> json) =>
// =============================================================================
// Customer â€” Freezed model for /shops/{shopId}/customers/{customerId}.
//
// Schema per SAD v1.0.4 Â§5 with S4.18 repeat-customer tracking field.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'customer.freezed.dart';
part 'customer.g.dart';

@freezed
class Customer with _$Customer {
  const factory Customer({
    required String shopId,
    required String customerId,
    String? displayName,
    String? phoneNumber,
    @Default(false) bool isPhoneVerified,
    DateTime? phoneVerifiedAt,
    String? upiVpa,

    /// S4.18 â€” repeat-customer event tracking. Cloud Function appends the
    /// new Project ID on every Project commit and caps the array at 10
    /// most-recent entries. Read by the ops dashboard to compute repeat %.
    @Default(<String>[]) List<String> previousProjectIds,
    required DateTime createdAt,
  }) = _Customer;

  factory Customer.fromJson(Map<String, dynamic> json) =>
      _$CustomerFromJson(json);

  const Customer._();

  /// True iff this customer has at least one completed prior Project
  /// (S4.18 analytics dashboard tile).
  bool get isRepeatCustomer => previousProjectIds.isNotEmpty;
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze --no-pub lib/features/auth/consent_repo.dart lib/features/auth/dpdp_consent_sheet.dart lib/features/project/commit_screen.dart lib/features/project/commit_controller.dart lib/features/orders/invoice_fonts.dart lib/features/orders/order_detail_screen.dart' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T20:39:47.858012Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 300.2 seconds
Output:
command timed out after 300224 milliseconds

 exited 124 in 300224ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/commit_screen.dart | Select-Object -First 380 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 510ms:
   1: // =============================================================================
   2: // CommitScreen â€” the C3.4 commit flow UI.
   3: //
   4: // Per C3.4:
   5: //   AC #1: Prominent oxblood "à¤‘à¤°à¥à¤¡à¤° à¤ªà¤•à¥à¤•à¤¾ à¤•à¥€à¤œà¤¿à¤" button from draft view
   6: //   AC #2: OTP ceremony with bhaiya framing (otpPromptBhaiyaNeedsIt)
   7: //   AC #5: Post-commit confirmation with line items, total, payment CTA
   8: //   AC #8: Standing Rule 11 â€” uses ProjectCustomerCommitPatch via controller
   9: //
  10: // Oxblood `shopCommit` color is the FIRST legitimate use (reserved for
  11: // commit button + payment success per handoff Â§4).
  12: // =============================================================================
  13: 
  14: import 'dart:async';
  15: 
  16: import 'package:flutter/material.dart';
  17: import 'package:flutter/services.dart';
  18: import 'package:flutter_riverpod/flutter_riverpod.dart';
  19: import 'package:go_router/go_router.dart';
  20: import 'package:lib_core/lib_core.dart';
  21: 
  22: import 'package:customer_app/features/auth/consent_repo.dart';
  23: import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
  24: import 'package:customer_app/features/project/commit_controller.dart';
  25: import 'package:customer_app/features/project/draft_controller.dart';
  26: import 'package:customer_app/main.dart';
  27: 
  28: /// The commit flow screen.
  29: ///
  30: /// Shows order summary â†’ OTP flow (if needed) â†’ confirmation.
  31: class CommitScreen extends ConsumerStatefulWidget {
  32:   const CommitScreen({
  33:     super.key,
  34:     required this.projectId,
  35:     required this.strings,
  36:   });
  37: 
  38:   final String projectId;
  39:   final AppStrings strings;
  40: 
  41:   @override
  42:   ConsumerState<CommitScreen> createState() => _CommitScreenState();
  43: }
  44: 
  45: class _CommitScreenState extends ConsumerState<CommitScreen> {
  46:   final _phoneController = TextEditingController();
  47:   final _otpController = TextEditingController();
  48:   final _phoneFormKey = GlobalKey<FormState>();
  49:   final _otpFormKey = GlobalKey<FormState>();
  50: 
  51:   // A5 DPDP consent gate guards (per Codex 2026-05-06 review):
  52:   //   _isCommitting blocks double-tap during the async consent check.
  53:   //   The per-(shopId,uid) in-memory memo lives in consentSessionMemoProvider
  54:   //   so a user who consents, backs out, and re-enters the commit flow does
  55:   //   not trigger another Firestore read in the same app launch.
  56:   bool _isCommitting = false;
  57: 
  58:   @override
  59:   void dispose() {
  60:     _phoneController.dispose();
  61:     _otpController.dispose();
  62:     super.dispose();
  63:   }
  64: 
  65:   /// A5 commit-button entry: gates the existing flow on DPDP consent.
  66:   /// Captured uid + shopId at the start so a mid-flow auth change cannot
  67:   /// cause us to record consent against the wrong identity.
  68:   Future<void> _handleCommitTap() async {
  69:     if (_isCommitting) return;
  70:     _isCommitting = true;
  71: 
  72:     try {
  73:       unawaited(HapticFeedback.heavyImpact());
  74: 
  75:       final authProvider = ref.read(authProviderInstanceProvider);
  76:       final user = authProvider.currentUser;
  77:       if (user == null) {
  78:         // No signed-in user â€” let the controller surface its own error.
  79:         await ref
  80:             .read(commitControllerProvider(widget.projectId).notifier)
  81:             .startCommit();
  82:         return;
  83:       }
  84:       final uid = user.uid;
  85:       final shopId = ref.read(shopIdProviderProvider).shopId;
  86:       final memoKey = '$shopId|$uid';
  87:       final memo = ref.read(consentSessionMemoProvider);
  88: 
  89:       if (!memo.contains(memoKey)) {
  90:         final repo = ref.read(consentRepoProvider);
  91:         final already = await repo.hasConsented(shopId, uid);
  92:         if (!mounted) return;
  93: 
  94:         if (!already) {
  95:           final accepted = await showDpdpConsentSheet(context, ref);
  96:           if (!mounted) return;
  97: 
  98:           if (!accepted) {
  99:             ScaffoldMessenger.of(context).showSnackBar(
 100:               const SnackBar(
 101:                 content: Text('OTP à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ à¤–à¤¼à¤°à¥€à¤¦à¤¾à¤°à¥€ à¤•à¥‡ à¤²à¤¿à¤'),
 102:                 duration: Duration(seconds: 3),
 103:               ),
 104:             );
 105:             return;
 106:           }
 107:           // DPDP Â§6 requires consent evidence BEFORE personal-data collection.
 108:           // The OTP phone number is that collection moment â€” write and persist
 109:           // consent here, under the current UID (may be anonymous). If the
 110:           // write fails, abort: fail-safe, not fail-open.
 111:           // UID migration on credential-already-in-use is handled by
 112:           // PhoneUpgradeCoordinator as part of the account merge.
 113:           try {
 114:             await repo.recordConsent(
 115:               shopId: shopId,
 116:               uid: uid,
 117:               version: kDpdpConsentNoticeVersion,
 118:               noticeText: kDpdpConsentNoticeText,
 119:             );
 120:           } catch (e) {
 121:             if (!mounted) return;
 122:             ScaffoldMessenger.of(context).showSnackBar(
 123:               const SnackBar(
 124:                 content: Text(
 125:                   'à¤¸à¤¹à¤®à¤¤à¤¿ à¤¸à¤¹à¥‡à¤œà¤¨à¤¾ à¤µà¤¿à¤«à¤² â€” à¤•à¥ƒà¤ªà¤¯à¤¾ à¤«à¤¿à¤° à¤•à¥‹à¤¶à¤¿à¤¶ à¤•à¤°à¥‡à¤‚',
 126:                   // "Consent save failed â€” please try again"
 127:                 ),
 128:                 duration: Duration(seconds: 4),
 129:               ),
 130:             );
 131:             return; // abort commit â€” fail-safe
 132:           }
 133:           if (!mounted) return;
 134:         }
 135:         memo.add(memoKey);
 136:       }
 137: 
 138:       // Consent migration on the credential-already-in-use collision path is
 139:       // handled inside verifyOtpAndCommit() in commit_controller.dart, where
 140:       // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
 141:       // returns before OTP entry, so UID cannot have changed here.
 142:       await ref
 143:           .read(commitControllerProvider(widget.projectId).notifier)
 144:           .startCommit();
 145:     } finally {
 146:       if (mounted) _isCommitting = false;
 147:     }
 148:   }
 149: 
 150:   @override
 151:   Widget build(BuildContext context) {
 152:     final theme = context.yugmaTheme;
 153:     final commitAsync = ref.watch(commitControllerProvider(widget.projectId));
 154:     final draftAsync = ref.watch(draftControllerProvider);
 155: 
 156:     return Scaffold(
 157:       backgroundColor: theme.shopBackground,
 158:       appBar: AppBar(
 159:         title: Text(
 160:           widget.strings.commitButtonPakka,
 161:           style: theme.h2Deva,
 162:         ),
 163:         backgroundColor: theme.shopBackground,
 164:         elevation: 0,
 165:         scrolledUnderElevation: 0,
 166:         iconTheme: IconThemeData(color: theme.shopPrimary),
 167:       ),
 168:       body: commitAsync.when(
 169:         loading: () => Center(
 170:           child: CircularProgressIndicator(color: theme.shopAccent),
 171:         ),
 172:         error: (err, _) => YugmaErrorBanner(error: err),
 173:         data: (flowState) {
 174:           return switch (flowState.stage) {
 175:             CommitFlowStage.idle =>
 176:               _buildOrderSummary(context, theme, draftAsync),
 177:             CommitFlowStage.enteringPhone => _buildPhoneInput(context, theme),
 178:             CommitFlowStage.awaitingOtp => _buildOtpInput(context, theme),
 179:             CommitFlowStage.committing => _buildCommitting(context, theme),
 180:             CommitFlowStage.committed =>
 181:               _buildConfirmation(context, theme, flowState),
 182:             CommitFlowStage.error => _buildError(context, theme, flowState),
 183:           };
 184:         },
 185:       ),
 186:     );
 187:   }
 188: 
 189:   // ---------------------------------------------------------------------------
 190:   // Stage: idle â€” Order summary with commit button
 191:   // ---------------------------------------------------------------------------
 192: 
 193:   Widget _buildOrderSummary(
 194:     BuildContext context,
 195:     YugmaThemeExtension theme,
 196:     AsyncValue<DraftState> draftAsync,
 197:   ) {
 198:     return draftAsync.when(
 199:       loading: () => Center(
 200:         child: CircularProgressIndicator(color: theme.shopAccent),
 201:       ),
 202:       error: (err, _) => YugmaErrorBanner(error: err),
 203:       data: (draftState) {
 204:         if (draftState.isEmpty) {
 205:           return Center(
 206:             child: Text(
 207:               widget.strings.emptyDraftList,
 208:               style: theme.bodyDeva,
 209:               textAlign: TextAlign.center,
 210:             ),
 211:           );
 212:         }
 213: 
 214:         final items = draftState.lineItems;
 215:         var total = 0;
 216:         for (final item in items) {
 217:           total += item.quantity * item.unitPriceInr;
 218:         }
 219: 
 220:         return Column(
 221:           children: [
 222:             // Line items list
 223:             Expanded(
 224:               child: ListView.separated(
 225:                 padding: const EdgeInsets.all(YugmaSpacing.s4),
 226:                 itemCount: items.length,
 227:                 separatorBuilder: (_, __) =>
 228:                     Divider(color: theme.shopDivider, height: 1),
 229:                 itemBuilder: (context, index) {
 230:                   final item = items[index];
 231:                   return Padding(
 232:                     padding:
 233:                         const EdgeInsets.symmetric(vertical: YugmaSpacing.s3),
 234:                     child: Row(
 235:                       children: [
 236:                         Expanded(
 237:                           child: Text(
 238:                             item.skuName,
 239:                             style: theme.bodyDeva
 240:                                 .copyWith(fontWeight: FontWeight.w600),
 241:                           ),
 242:                         ),
 243:                         Text(
 244:                           '${item.quantity} Ã— â‚¹${formatInr(item.unitPriceInr)}',
 245:                           style: theme.monoNumeral,
 246:                         ),
 247:                       ],
 248:                     ),
 249:                   );
 250:                 },
 251:               ),
 252:             ),
 253:             // Total + commit button
 254:             _buildCommitBar(context, theme, total),
 255:           ],
 256:         );
 257:       },
 258:     );
 259:   }
 260: 
 261:   Widget _buildCommitBar(
 262:     BuildContext context,
 263:     YugmaThemeExtension theme,
 264:     int total,
 265:   ) {
 266:     return Container(
 267:       decoration: BoxDecoration(
 268:         color: theme.shopSurface,
 269:         boxShadow: YugmaShadows.card,
 270:       ),
 271:       padding: const EdgeInsets.all(YugmaSpacing.s4),
 272:       child: SafeArea(
 273:         top: false,
 274:         child: Column(
 275:           mainAxisSize: MainAxisSize.min,
 276:           crossAxisAlignment: CrossAxisAlignment.stretch,
 277:           children: [
 278:             // Total row
 279:             Row(
 280:               mainAxisAlignment: MainAxisAlignment.spaceBetween,
 281:               children: [
 282:                 Text(
 283:                   widget.strings.orderTotalLabel,
 284:                   style: theme.bodyDeva.copyWith(fontWeight: FontWeight.w600),
 285:                 ),
 286:                 Text(
 287:                   'â‚¹${formatInr(total)}',
 288:                   style: theme.monoNumeral.copyWith(
 289:                     fontSize: theme.isElderTier ? 22.0 : 18.0,
 290:                     fontWeight: FontWeight.w700,
 291:                   ),
 292:                 ),
 293:               ],
 294:             ),
 295:             const SizedBox(height: YugmaSpacing.s4),
 296:             // Oxblood commit button â€” FIRST legitimate use of shopCommit
 297:             SizedBox(
 298:               height: theme.tapTargetMin,
 299:               child: ElevatedButton(
 300:                 onPressed: _handleCommitTap,
 301:                 style: ElevatedButton.styleFrom(
 302:                   backgroundColor: theme.shopCommit,
 303:                   foregroundColor: Colors.white,
 304:                   shape: RoundedRectangleBorder(
 305:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 306:                   ),
 307:                   textStyle: TextStyle(
 308:                     fontFamily: theme.fontFamilyDevanagariBody,
 309:                     fontSize: theme.isElderTier ? 20.0 : 16.0,
 310:                     fontWeight: FontWeight.w700,
 311:                   ),
 312:                 ),
 313:                 child: Text(widget.strings.commitButtonPakka),
 314:               ),
 315:             ),
 316:           ],
 317:         ),
 318:       ),
 319:     );
 320:   }
 321: 
 322:   // ---------------------------------------------------------------------------
 323:   // Stage: enteringPhone â€” Phone number input with bhaiya framing
 324:   // ---------------------------------------------------------------------------
 325: 
 326:   Widget _buildPhoneInput(
 327:     BuildContext context,
 328:     YugmaThemeExtension theme,
 329:   ) {
 330:     return Padding(
 331:       padding: const EdgeInsets.all(YugmaSpacing.s6),
 332:       child: Column(
 333:         crossAxisAlignment: CrossAxisAlignment.stretch,
 334:         children: [
 335:           const SizedBox(height: YugmaSpacing.s8),
 336:           // Bhaiya framing â€” the critical R12 copy
 337:           Text(
 338:             widget.strings.otpPromptBhaiyaNeedsIt,
 339:             style: theme.bodyDeva.copyWith(
 340:               fontSize: theme.isElderTier ? 20.0 : 16.0,
 341:               height: 1.5,
 342:             ),
 343:             textAlign: TextAlign.center,
 344:           ),
 345:           const SizedBox(height: YugmaSpacing.s8),
 346:           // Phone number field
 347:           Form(
 348:             key: _phoneFormKey,
 349:             child: TextFormField(
 350:               controller: _phoneController,
 351:               keyboardType: TextInputType.phone,
 352:               style: theme.monoNumeral.copyWith(
 353:                 fontSize: theme.isElderTier ? 22.0 : 18.0,
 354:               ),
 355:               autovalidateMode: AutovalidateMode.onUserInteraction,
 356:               validator: (value) {
 357:                 final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
 358:                 if (digits.isEmpty) return widget.strings.validationRequired;
 359:                 final normalized = digits.startsWith('91') && digits.length > 10
 360:                     ? digits.substring(2)
 361:                     : digits;
 362:                 if (normalized.length != 10) {
 363:                   return widget.strings.validationRequired;
 364:                 }
 365:                 return null;
 366:               },
 367:               decoration: InputDecoration(
 368:                 labelText: widget.strings.phoneInputLabel,
 369:                 labelStyle: theme.bodyDeva.copyWith(
 370:                   color: theme.shopTextSecondary,
 371:                 ),
 372:                 prefixText: '+91 ',
 373:                 prefixStyle: theme.monoNumeral.copyWith(
 374:                   fontSize: theme.isElderTier ? 22.0 : 18.0,
 375:                   color: theme.shopTextSecondary,
 376:                 ),
 377:                 border: OutlineInputBorder(
 378:                   borderRadius: BorderRadius.circular(YugmaRadius.md),
 379:                 ),
 380:                 focusedBorder: OutlineInputBorder(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/customer_app/pubspec.yaml | Select-Object -First 130; git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:packages/lib_core/pubspec.yaml | Select-Object -Skip 70 -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 496ms:
name: customer_app
description: Yugma Dukaan customer app — Sunil Trading Company.
version: 0.2.0+2
publish_to: none

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # Shared core — imports barrel for adapters + infra, but NOT project_patch
  # operator variants (enforced by tools/audit_project_patch_imports.sh).
  lib_core:
    path: ../../packages/lib_core

  # ---- State + routing ----
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5
  go_router: ^14.3.0

  # ---- Models ----
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

  # ---- Firebase (transitive via lib_core, but needed for direct use) ----
  cloud_firestore: ^5.4.4
  firebase_remote_config: ^5.1.3

  # ---- UPI intent (C3.5 — free, no payment gateway) ----
  url_launcher: ^6.3.1

  # ---- Audio playback (B1.3, B1.7, B1.10, P2.6 — voice notes) ----
  just_audio: ^0.9.40
  firebase_storage: ^12.3.4

  # ---- Invoice sharing (B1.13) ----
  share_plus: ^10.0.0
  path_provider: ^2.1.5

  # ---- Deep linking (WS1: tenant resolver) ----
  app_links: ^6.3.4

  # ---- Persistence ----
  shared_preferences: ^2.3.3

  # ---- Localization ----
  intl: ^0.20.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  riverpod_generator: ^2.4.3
  custom_lint: ^0.7.3
  riverpod_lint: ^2.3.13
  # Phase 3: in-process Firestore for repo-path tests of payment_controller.
  fake_cloud_firestore: ^3.0.3

flutter:
  uses-material-design: true

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
  analyzer_plugin: ^0.13.0
  # ---- Codegen ----
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  riverpod_generator: ^2.4.3
  custom_lint: ^0.7.3
  riverpod_lint: ^2.3.13

  # ---- Test mocks ----
  mocktail: ^1.0.4
  firebase_auth_mocks: ^0.14.1
  fake_cloud_firestore: ^3.0.3
  google_sign_in_mocks: ^0.3.0

flutter:
  uses-material-design: true

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
  analyzer_plugin: ^0.13.0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"TextStyle\\(|fontFamily:\" apps packages -n | Select-String -Pattern \"fontFamily\" | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
2026-05-07T20:40:12.140448Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.6 seconds
Output:

packages\lib_core\pubspec.yaml:91:  # the families with `TextStyle(fontFamily: 'Mukta', package: 'lib_core')`
apps\customer_app\test\golden\typography_smoke_test.dart:12://   1. Each Text widget rendered with `fontFamily: 
<YugmaFont>` resolves to
apps\customer_app\test\golden\typography_smoke_test.dart:64:                        fontFamily: entry.key,
apps\customer_app\pubspec.yaml:74:  #   TextStyle(fontFamily: 'Mukta', package: 'lib_core')
apps\customer_app\lib\routes\router.dart:219:                      fontFamily: YugmaFonts.devaDisplay,
apps\customer_app\lib\routes\router.dart:229:                      fontFamily: YugmaFonts.enBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:265:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:276:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:287:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:298:        fontFamily: fontFamilyDevanagariBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:310:        fontFamily: fontFamilyDevanagariBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:321:        fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:333:        fontFamily: fontFamilyEnglishDisplay,
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:64:            fontFamily: 
theme.fontFamilyDevanagariDisplay,
apps\shopkeeper_app\lib\routes\router.dart:233:                fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\routes\router.dart:243:                fontFamily: YugmaFonts.enDisplay,
packages\lib_core\lib\src\components\voice_note_player.dart:128:            fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:276:                  fontFamily: 'DM Mono',
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:302:              fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:314:              fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:335:                fontFamily: 'DM Mono',
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:360:              fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:372:              fontFamily: 
theme.fontFamilyEnglishBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:382:                fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:410:                      fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:439:              fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:554:                      fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:584:                      fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:654:                fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:664:                fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:698:            fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:128:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:140:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:166:                          fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:233:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:286:                                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:296:                                  fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:344:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:354:                            fontFamily: 
YugmaFonts.devaBody,
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:131:                        fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:146:            fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:163:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:187:              fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:201:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:226:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:259:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:297:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:329:                        fontFamily: 
YugmaFonts.devaBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:127:                                  
fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:194:                  fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:213:            fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:224:            fontFamily: 
theme.fontFamilyEnglishDisplay,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:242:            fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:259:            fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:270:              fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:47:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:65:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:173:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:374:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:412:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:421:                          fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:437:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:447:              fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:473:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:40:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:89:                          fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:101:                          fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:134:                          fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:166:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:196:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:203:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:212:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:250:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:469:              fontFamily: 
YugmaFonts.devaBody,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:317:            fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:89:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:102:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:113:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:130:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:199:                          fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:223:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:238:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:250:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:260:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:276:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:90:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:110:                fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:135:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:163:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:170:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:263:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:275:                        fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:286:                    fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:301:                  fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:322:                    fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:68:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:79:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:86:                style: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:121:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:130:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:142:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:161:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:178:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:196:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:225:                              fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:244:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:270:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:302:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:315:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:324:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:433:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:83:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:98:                fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:118:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:170:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:191:                        fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:210:                        fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:265:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:304:                          style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:329:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:378:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:477:        fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:484:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:530:        fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:537:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:590:        fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:598:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:603:          fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:656:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:677:            fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:44:                  fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:57:                  fontFamily: YugmaFonts.enDisplay,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:94:                      fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:131:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:163:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:213:                  fontFamily: YugmaFonts.devaBody,
apps\customer_app\lib\features\project\payment_screen.dart:166:                        fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:247:                  fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:370:                    fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:394:                    fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:489:                  fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:693:                        fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\onboarding\splash_screen.dart:88:                        fontFamily: 
YugmaFonts.devaDisplay,
apps\customer_app\lib\features\onboarding\splash_screen.dart:100:                    fontFamily: 
YugmaFonts.devaDisplay,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:100:                    fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:110:                    fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:129:                      fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:149:                      fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:173:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:187:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:204:                fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:240:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:275:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:286:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:299:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:71:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:81:                      fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:104:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:429:                fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:526:          fontFamily: theme.fontFamilyEnglishBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:144:                    fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:157:                    fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:188:                        fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:209:              hintStyle: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:214:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:230:                    fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:88:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:127:              fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:136:              fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:160:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:181:                  fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:208:                      fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:255:                  fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:278:                  fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:315:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:326:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:60:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:98:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:108:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:140:              fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:201:                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:213:                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:234:                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:246:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:48:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:74:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:89:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:105:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:127:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:157:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:178:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:202:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:212:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:222:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:237:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:262:              fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:282:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:73:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:112:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:133:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),



 exited 1 in 571ms:

packages\lib_core\pubspec.yaml:91:  # the families with `TextStyle(fontFamily: 'Mukta', package: 'lib_core')`
apps\customer_app\test\golden\typography_smoke_test.dart:12://   1. Each Text widget rendered with `fontFamily: 
<YugmaFont>` resolves to
apps\customer_app\test\golden\typography_smoke_test.dart:64:                        fontFamily: entry.key,
apps\customer_app\pubspec.yaml:74:  #   TextStyle(fontFamily: 'Mukta', package: 'lib_core')
apps\customer_app\lib\routes\router.dart:219:                      fontFamily: YugmaFonts.devaDisplay,
apps\customer_app\lib\routes\router.dart:229:                      fontFamily: YugmaFonts.enBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:265:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:276:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:287:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:298:        fontFamily: fontFamilyDevanagariBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:310:        fontFamily: fontFamilyDevanagariBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:321:        fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:333:        fontFamily: fontFamilyEnglishDisplay,
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:64:            fontFamily: 
theme.fontFamilyDevanagariDisplay,
apps\shopkeeper_app\lib\routes\router.dart:233:                fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\routes\router.dart:243:                fontFamily: YugmaFonts.enDisplay,
packages\lib_core\lib\src\components\voice_note_player.dart:128:            fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:276:                  fontFamily: 'DM Mono',
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:302:              fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:314:              fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:335:                fontFamily: 'DM Mono',
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:360:              fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:372:              fontFamily: 
theme.fontFamilyEnglishBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:382:                fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:410:                      fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:439:              fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:554:                      fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:584:                      fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:654:                fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:664:                fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:698:            fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:128:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:140:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:166:                          fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:233:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:286:                                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:296:                                  fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:344:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:354:                            fontFamily: 
YugmaFonts.devaBody,
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:131:                        fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:146:            fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:163:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:187:              fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:201:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:226:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:259:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:297:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:329:                        fontFamily: 
YugmaFonts.devaBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:127:                                  
fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:194:                  fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:213:            fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:224:            fontFamily: 
theme.fontFamilyEnglishDisplay,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:242:            fontFamily: 
theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:259:            fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:270:              fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:47:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:65:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:173:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:374:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:412:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:421:                          fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:437:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:447:              fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:473:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:40:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:89:                          fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:101:                          fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:134:                          fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:166:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:196:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:203:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:212:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:250:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:469:              fontFamily: 
YugmaFonts.devaBody,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:317:            fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:89:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:102:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:113:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:130:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:199:                          fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:223:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:238:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:250:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:260:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:276:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:90:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:110:                fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:135:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:163:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:170:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:263:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:275:                        fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:286:                    fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:301:                  fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:322:                    fontFamily: 
YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:68:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:79:              style: TextStyle(fontFamily: 
YugmaFonts.devaBody)),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:86:                style: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:121:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:130:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:142:                    fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:161:                        fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:178:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:196:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:225:                              fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:244:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:270:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:302:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:315:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:324:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:433:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:83:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:98:                fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:118:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:170:                  fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:191:                        fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:210:                        fontFamily: 
YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:265:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:304:                          style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:329:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:378:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:477:        fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:484:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:530:        fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:537:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:590:        fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:598:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:603:          fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:656:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:677:            fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:44:                  fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:57:                  fontFamily: YugmaFonts.enDisplay,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:94:                      fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:131:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:163:          fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:213:                  fontFamily: YugmaFonts.devaBody,
apps\customer_app\lib\features\project\payment_screen.dart:166:                        fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:247:                  fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:370:                    fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:394:                    fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:489:                  fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\project\payment_screen.dart:693:                        fontFamily: 
theme.fontFamilyDevanagariBody,
apps\customer_app\lib\features\onboarding\splash_screen.dart:88:                        fontFamily: 
YugmaFonts.devaDisplay,
apps\customer_app\lib\features\onboarding\splash_screen.dart:100:                    fontFamily: 
YugmaFonts.devaDisplay,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:100:                    fontFamily: 
theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:110:                    fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:129:                      fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:149:                      fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:173:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:187:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:204:                fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:240:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:275:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:286:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:299:                fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:71:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:81:                      fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:104:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:429:                fontFamily: 
theme.fontFamilyDevanagariBody,
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:526:          fontFamily: theme.fontFamilyEnglishBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:144:                    fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:157:                    fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:188:                        fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:209:              hintStyle: TextStyle(fontFamily: 
YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:214:              fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:230:                    fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:88:            fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:127:              fontFamily: YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:136:              fontFamily: YugmaFonts.enBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:160:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:181:                  fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:208:                      fontFamily: YugmaFonts.mono,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:255:                  fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:278:                  fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:315:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:326:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:60:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:98:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:108:                    fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:140:              fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:201:                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:213:                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:234:                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:246:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:48:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:74:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:89:            fontFamily: YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:105:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:127:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:157:                      fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:178:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:202:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:212:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:222:            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:237:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:262:              fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:282:                fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:73:            fontFamily: 
YugmaFonts.devaDisplay,
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:112:                            fontFamily: 
YugmaFonts.devaBody,
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:133:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/repositories/customer_repo.dart | Select-Object -First 190 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 456ms:
   1: // =============================================================================
   2: // CustomerRepo â€” Firestore access for /shops/{shopId}/customers/{customerId}.
   3: //
   4: // Sprint 2.1 scope: the minimum write surface needed by the phone-upgrade
   5: // coordinator (I6.2). Full customer-owned / operator-owned partition
   6: // discipline consistent with Standing Rule 11 lands in Sprint 4 when
   7: // customer-written fields (occasion, preferences) start appearing.
   8: //
   9: // For Sprint 2, this repo exposes only the system-owned writes that the
  10: // upgrade flow needs:
  11: //   - createAnonymous(uid) â€” first-time anonymous customer doc creation
  12: //   - markPhoneVerified(uid, phoneE164) â€” upgrade stamp per PRD I6.2 AC #3
  13: //   - markForCleanup(uid) â€” orphan marker for PRD I6.2 AC #4 collision path
  14: // =============================================================================
  15: 
  16: import 'package:cloud_firestore/cloud_firestore.dart';
  17: import 'package:logging/logging.dart';
  18: 
  19: import '../models/customer.dart';
  20: import '../shop_id_provider.dart';
  21: 
  22: class CustomerRepoException implements Exception {
  23:   const CustomerRepoException(this.code, this.message);
  24:   final String code;
  25:   final String message;
  26:   @override
  27:   String toString() => 'CustomerRepoException($code): $message';
  28: }
  29: 
  30: class CustomerRepo {
  31:   CustomerRepo({
  32:     required FirebaseFirestore firestore,
  33:     required ShopIdProvider shopIdProvider,
  34:   })  : _firestore = firestore,
  35:         _shopIdProvider = shopIdProvider;
  36: 
  37:   final FirebaseFirestore _firestore;
  38:   final ShopIdProvider _shopIdProvider;
  39:   static final Logger _log = Logger('CustomerRepo');
  40: 
  41:   CollectionReference<Map<String, dynamic>> _collection() => _firestore
  42:       .collection('shops')
  43:       .doc(_shopIdProvider.shopId)
  44:       .collection('customers');
  45: 
  46:   // ---------------------------------------------------------------------------
  47:   // Reads
  48:   // ---------------------------------------------------------------------------
  49: 
  50:   Future<Customer?> getByUid(String uid) async {
  51:     final snap = await _collection().doc(uid).get();
  52:     if (!snap.exists) return null;
  53:     return Customer.fromJson(<String, dynamic>{
  54:       ...snap.data()!,
  55:       'customerId': uid,
  56:     });
  57:   }
  58: 
  59:   Stream<Customer?> watchByUid(String uid) =>
  60:       _collection().doc(uid).snapshots().map((snap) {
  61:         if (!snap.exists) return null;
  62:         return Customer.fromJson(<String, dynamic>{
  63:           ...snap.data()!,
  64:           'customerId': uid,
  65:         });
  66:       });
  67: 
  68:   // ---------------------------------------------------------------------------
  69:   // System writes (upgrade flow only â€” not user-initiated)
  70:   // ---------------------------------------------------------------------------
  71: 
  72:   /// Create a minimal customer document on first anonymous sign-in.
  73:   ///
  74:   /// Truly idempotent â€” wraps the write in a Firestore transaction that
  75:   /// first checks if the document exists. If it exists, no write happens
  76:   /// at all. If it doesn't exist, the fields below are written with
  77:   /// server timestamp `createdAt`.
  78:   ///
  79:   /// **Why a transaction:** a naive `set(..., merge: true)` with
  80:   /// `FieldValue.serverTimestamp()` would overwrite `createdAt` on every
  81:   /// retry because Firestore regenerates the timestamp on every merge
  82:   /// regardless of field existence. This was flagged as finding B3 in
  83:   /// the Sprint 2.1 code review.
  84:   Future<void> createAnonymous(String uid) async {
  85:     final ref = _collection().doc(uid);
  86:     await _firestore.runTransaction((txn) async {
  87:       final snap = await txn.get(ref);
  88:       if (snap.exists) {
  89:         // Already created â€” do nothing. createdAt is preserved verbatim.
  90:         return;
  91:       }
  92:       txn.set(ref, <String, Object?>{
  93:         'customerId': uid,
  94:         'shopId': _shopIdProvider.shopId,
  95:         'isPhoneVerified': false,
  96:         'previousProjectIds': <String>[],
  97:         'createdAt': FieldValue.serverTimestamp(),
  98:       });
  99:     });
 100:     _log.info('createAnonymous uid=$uid');
 101:   }
 102: 
 103:   /// Mark a customer as phone-verified with E.164 phone number.
 104:   ///
 105:   /// Called by PhoneUpgradeCoordinator after a successful
 106:   /// `linkWithCredential` on the Firebase Auth side per PRD I6.2 AC #3.
 107:   /// Uses server timestamp for `phoneVerifiedAt` so the value is
 108:   /// authoritative regardless of clock skew.
 109:   Future<void> markPhoneVerified(String uid, String phoneE164) async {
 110:     await _collection().doc(uid).set(
 111:       <String, Object?>{
 112:         'isPhoneVerified': true,
 113:         'phoneNumber': phoneE164,
 114:         'phoneVerifiedAt': FieldValue.serverTimestamp(),
 115:         'updatedAt': FieldValue.serverTimestamp(),
 116:       },
 117:       SetOptions(merge: true),
 118:     );
 119:     _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
 120:   }
 121: 
 122:   /// Mark an anonymous customer document as orphaned after a phone-upgrade
 123:   /// collision. The `cleanupAfter` timestamp is written so a periodic
 124:   /// Cloud Function sweep can hard-delete it after a safe retention window.
 125:   ///
 126:   /// Per PRD I6.2 AC #4: when `linkWithCredential` fails with
 127:   /// `credential-already-in-use`, the caller signs into the existing
 128:   /// phone-verified UID, migrates state via a one-shot Cloud Function,
 129:   /// and calls this method on the orphaned anonymous UID.
 130:   Future<void> markForCleanup(String uid) async {
 131:     await _collection().doc(uid).set(
 132:       <String, Object?>{
 133:         'isAbandoned': true,
 134:         'abandonedAt': FieldValue.serverTimestamp(),
 135:       },
 136:       SetOptions(merge: true),
 137:     );
 138:     _log.info('markForCleanup uid=$uid');
 139:   }
 140: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/kill_switch.ts | Select-Object -Skip 220 -First 70 | ForEach-Object -Begin {$i=221} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 463ms:
 221: ///
 222: /// Chunk math: at shop #1 through shop #500 this completes in one batch.
 223: /// Beyond shop #500 we chunk â€” but per Brief Â§11 vision we are still
 224: /// ~50-200 shops at year 3, so chunking is future-proofing not immediate.
 225: async function flipKillSwitchFlags(): Promise<void> {
 226:   const db = admin.firestore();
 227:   const shopsSnap = await db.collection('shops').get();
 228: 
 229:   if (shopsSnap.empty) {
 230:     logger.warn('No shops to flip â€” kill-switch fired on empty tenant set');
 231:     return;
 232:   }
 233: 
 234:   const BATCH_SIZE = 500;
 235:   const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
 236:   for (let i = 0; i < shopsSnap.docs.length; i += BATCH_SIZE) {
 237:     chunks.push(shopsSnap.docs.slice(i, i + BATCH_SIZE));
 238:   }
 239: 
 240:   let totalFlipped = 0;
 241:   for (const chunk of chunks) {
 242:     const batch = db.batch();
 243:     for (const shopDoc of chunk) {
 244:       const flagsRef = shopDoc.ref
 245:         .collection(RUNTIME_FLAGS_SUBCOLLECTION)
 246:         .doc(RUNTIME_FLAGS_DOC_ID);
 247:       batch.set(
 248:         flagsRef,
 249:         {
 250:           killSwitchActive: true,
 251:           cloudinaryUploadsBlocked: true,
 252:           firestoreWritesBlocked: true,
 253:           otpAtCommitEnabled: false,
 254:           authProviderStrategy: 'upi_only',
 255:           updatedAt: admin.firestore.FieldValue.serverTimestamp(),
 256:           updatedByUid: KILL_SWITCH_AUDIT_UID,
 257:         },
 258:         { merge: true },
 259:       );
 260:     }
 261:     await batch.commit();
 262:     totalFlipped += chunk.length;
 263:   }
 264: 
 265:   logger.error(`Kill-switch flipped for ${totalFlipped} shop(s)`);
 266: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/shopkeeper_app/pubspec.lock | Select-String -Pattern '"'^  url_launcher:'"' -Context 0,3; git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/shopkeeper_app/pubspec.yaml | Select-Object -First 70" in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
name: shopkeeper_app
description: Yugma Dukaan shopkeeper ops app — Sunil Trading Company.
version: 0.1.0+1
publish_to: none

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # Shared core — imports barrel for adapters + infra, but NOT project_patch
  # customer variants (enforced by tools/audit_project_patch_imports.sh).
  lib_core:
    path: ../../packages/lib_core

  # ---- State + routing ----
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5
  go_router: ^14.3.0

  # ---- Firebase ----
  cloud_firestore: ^5.6.5
  firebase_auth: ^5.5.1

  # ---- Local storage ----
  shared_preferences: ^2.3.4

  # ---- Models ----
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

  # ---- Camera capture (S4.5 Golden Hour photos + D-10 face upload) ----
  image_picker: ^1.1.2

  # ---- D-10: Color picker for shop branding ----
  flutter_colorpicker: ^1.0.3

  # ---- Audio recording (B1.6 + B1.7 voice notes) ----
  record: ^5.1.2
  path_provider: ^2.1.5

  # ---- Localization ----
  intl: ^0.20.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  riverpod_generator: ^2.4.3
  custom_lint: ^0.7.3
  riverpod_lint: ^2.3.13
  # Phase 4 G3: in-process Firestore for project_detail_screen widget test.
  fake_cloud_firestore: ^3.0.3

flutter:
  uses-material-design: true

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
  analyzer_plugin: ^0.13.0
fatal: path 'apps/shopkeeper_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
?? .codex-review/
?? docs/prod-readiness-sessions/
?? docs/production-readiness-review-2026-05-06.md
?? docs/reviews/codex-phase-A-prod-readiness-r1.md
?? docs/reviews/codex-phase-A-prod-readiness-r10.md
?? docs/reviews/codex-phase-A-prod-readiness-r11.md
?? docs/reviews/codex-phase-A-prod-readiness-r12.md
?? docs/reviews/codex-phase-A-prod-readiness-r13.md
?? docs/reviews/codex-phase-A-prod-readiness-r14.md
?? docs/reviews/codex-phase-A-prod-readiness-r15.md
?? docs/reviews/codex-phase-A-prod-readiness-r2.md
?? docs/reviews/codex-phase-A-prod-readiness-r3.md
?? docs/reviews/codex-phase-A-prod-readiness-r4.md
?? docs/reviews/codex-phase-A-prod-readiness-r5.md
?? docs/reviews/codex-phase-A-prod-readiness-r6.md
?? docs/reviews/codex-phase-A-prod-readiness-r7.md
?? docs/reviews/codex-phase-A-prod-readiness-r8.md
?? docs/reviews/codex-phase-A-prod-readiness-r9.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Filter analysis_options.yaml -Recurse | ForEach-Object { $_.FullName }; Get-Content analysis_options.yaml -ErrorAction SilentlyContinue; Get-Content apps/customer_app/analysis_options.yaml -ErrorAction SilentlyContinue' in C:\Alok\Business Projects\Almira-Project
 succeeded in 11816ms:
C:\Alok\Business Projects\Almira-Project\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\shopkeeper_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\packages\lib_core\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A1-typography\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A1-typography\apps\customer_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A1-typography\apps\shopkeeper_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A1-typography\packages\lib_core\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A2-backend\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A2-backend\apps\customer_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A2-backend\apps\shopkeeper_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A2-backend\packages\lib_core\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A3-infra\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A3-infra\apps\customer_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A3-infra\apps\shopkeeper_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat-prod-readiness-A3-infra\packages\lib_core\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\apps\customer_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\packages\lib_core\analysis_options.yaml
# =============================================================================
# Yugma Dukaan â€” shared analyzer config
# Applies to lib_core, customer_app, shopkeeper_app
# =============================================================================

include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.gr.dart"
    - "build/**"
    - ".dart_tool/**"
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    # Promote critical hygiene to errors so CI fails loudly
    invalid_annotation_target: ignore
    missing_required_param: error
    missing_return: error
    todo: ignore
    # Force await on Futures â€” silent fire-and-forget is a frequent bug source
    unawaited_futures: error
    # Forbidden vocabulary on udhaar â€” enforced via custom_lint, see ADR-010
    avoid_print: error

linter:
  rules:
    # Style
    - prefer_const_constructors
    - prefer_const_constructors_in_immutables
    - prefer_const_declarations
    - prefer_const_literals_to_create_immutables
    - prefer_final_fields
    - prefer_final_in_for_each
    - prefer_final_locals
    - prefer_single_quotes
    - sort_pub_dependencies
    - sort_constructors_first
    - require_trailing_commas

    # Correctness
    - always_declare_return_types
    - always_use_package_imports
    - avoid_dynamic_calls
    - avoid_empty_else
    - avoid_relative_lib_imports
    - avoid_returning_null_for_future
    - avoid_slow_async_io
    - avoid_type_to_string
    - cancel_subscriptions
    - close_sinks
    - control_flow_in_finally
    - hash_and_equals
    - throw_in_finally
    - unnecessary_statements
    - use_build_context_synchronously

    # Documentation
    - public_member_api_docs

    # Async hygiene
    - discarded_futures
include: ../../analysis_options.yaml

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "flutter analyze|dart analyze" -n .github apps packages | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:
packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:10://   dart analyze packages/lib_core/test/fails_to_compile/ \

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/customer_app/pubspec.lock -Pattern '"'^  pdf:'"' -Context 0,8; rg \"pdf:\" -n apps/customer_app/pubspec.yaml packages/lib_core/pubspec.yaml" in C:\Alok\Business Projects\Almira-Project
 succeeded in 477ms:

> apps\customer_app\pubspec.lock:1063:  pdf:
  apps\customer_app\pubspec.lock:1064:    dependency: transitive
  apps\customer_app\pubspec.lock:1065:    description:
  apps\customer_app\pubspec.lock:1066:      name: pdf
  apps\customer_app\pubspec.lock:1067:      sha256: "28eacad99bffcce2e05bba24e50153890ad0255294f4dd78a17075a2ba5c8416"
  apps\customer_app\pubspec.lock:1068:      url: "https://pub.dev"
  apps\customer_app\pubspec.lock:1069:    source: hosted
  apps\customer_app\pubspec.lock:1070:    version: "3.11.3"
  apps\customer_app\pubspec.lock:1071:  petitparser:
packages/lib_core/pubspec.yaml:49:  pdf: ^3.11.1



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart | Select-Object -First 260 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
   1: // =============================================================================
   2: // InvoiceTemplate â€” B1.13 Devanagari invoice / receipt generation.
   3: //
   4: // Client-side PDF via the `pdf` Dart package per SAD v1.0.4 ADR-015.
   5: // No Cloud Function. Works fully offline.
   6: //
   7: // Per B1.13 ACs:
   8: //   AC #2: client-side via `pdf` package, template at this file path
   9: //   AC #3: header â€” shop logo fallback, brandName, address, GST, since year
  10: //   AC #4: body â€” project ID, date, customer name, line items, total, method
  11: //   AC #5: footer â€” thank-you line + Mukta italic signature
  12: //   AC #6: numerics in DM Mono per Constraint 4
  13: //   AC #7: saved to local storage + platform share sheet
  14: //   AC #8: filename convention: à¤°à¤¸à¥€à¤¦_{shortProjectId}_{date}.pdf
  15: //   AC #9: embedded font faces from app binary â€” no network fetch
  16: //
  17: // Font stack compliance (Constraint 4):
  18: //   - Tiro Devanagari Hindi â†’ header display
  19: //   - Mukta â†’ body text + signature italic
  20: //   - DM Mono â†’ prices, project ID, numerics
  21: //   - Fraunces / EB Garamond â€” NOT used in PDF (Latin display fonts)
  22: //
  23: // ADR-010 compliance: NO forbidden vocabulary in any string or field name.
  24: // =============================================================================
  25: 
  26: import 'dart:typed_data';
  27: 
  28: import 'package:pdf/pdf.dart';
  29: import 'package:pdf/widgets.dart' as pw;
  30: 
  31: import '../models/line_item.dart';
  32: import '../utils/format_inr.dart';
  33: import '../models/project.dart';
  34: import '../theme/shop_theme_tokens.dart';
  35: 
  36: /// Data payload for invoice generation. Decouples the template from
  37: /// Firestore reads â€” the caller assembles this from Project + Shop docs.
  38: class InvoicePayload {
  39:   const InvoicePayload({
  40:     required this.project,
  41:     required this.shopTokens,
  42:     required this.customerDisplayName,
  43:     this.udhaarRunningBalance,
  44:   });
  45: 
  46:   final Project project;
  47:   final ShopThemeTokens shopTokens;
  48:   final String customerDisplayName;
  49: 
  50:   /// If udhaar khaata is open, show the running balance on receipt.
  51:   /// ADR-010: labeled "à¤¬à¤¾à¤•à¥€" not "balance due" or "outstanding".
  52:   final int? udhaarRunningBalance;
  53: }
  54: 
  55: /// Generates a Devanagari receipt PDF as raw bytes.
  56: ///
  57: /// The caller is responsible for:
  58: ///   1. Loading font data (TTF bytes) for Mukta and DM Mono
  59: ///   2. Saving the returned bytes to local storage
  60: ///   3. Opening the platform share sheet
  61: ///
  62: /// Font loading is deferred to the caller because the `pdf` package needs
  63: /// raw TTF bytes, and asset loading requires Flutter's rootBundle which is
  64: /// not available in pure-Dart tests.
  65: class InvoiceTemplate {
  66:   const InvoiceTemplate({
  67:     required this.devaDisplayFont,
  68:     required this.devaBodyFont,
  69:     required this.devaBodyFontItalic,
  70:     required this.monoFont,
  71:   });
  72: 
  73:   /// Tiro Devanagari Hindi â€” header display.
  74:   final pw.Font devaDisplayFont;
  75: 
  76:   /// Mukta â€” body text.
  77:   final pw.Font devaBodyFont;
  78: 
  79:   /// Mukta Italic â€” footer signature approximation (AC #5).
  80:   final pw.Font devaBodyFontItalic;
  81: 
  82:   /// DM Mono â€” prices, project ID, numerics (AC #6).
  83:   final pw.Font monoFont;
  84: 
  85:   /// Generate the PDF bytes for the given invoice payload.
  86:   Future<Uint8List> generate(InvoicePayload payload) async {
  87:     final pdf = pw.Document();
  88:     final project = payload.project;
  89:     final shop = payload.shopTokens;
  90: 
  91:     // Devanagari month names for date formatting (AC #4).
  92:     const months = <int, String>{
  93:       1: 'à¤œà¤¨à¤µà¤°à¥€',
  94:       2: 'à¤«à¤¼à¤°à¤µà¤°à¥€',
  95:       3: 'à¤®à¤¾à¤°à¥à¤š',
  96:       4: 'à¤…à¤ªà¥à¤°à¥ˆà¤²',
  97:       5: 'à¤®à¤ˆ',
  98:       6: 'à¤œà¥‚à¤¨',
  99:       7: 'à¤œà¥à¤²à¤¾à¤ˆ',
 100:       8: 'à¤…à¤—à¤¸à¥à¤¤',
 101:       9: 'à¤¸à¤¿à¤¤à¤‚à¤¬à¤°',
 102:       10: 'à¤…à¤•à¥à¤Ÿà¥‚à¤¬à¤°',
 103:       11: 'à¤¨à¤µà¤‚à¤¬à¤°',
 104:       12: 'à¤¦à¤¿à¤¸à¤‚à¤¬à¤°',
 105:     };
 106: 
 107:     final date = project.committedAt ?? project.createdAt;
 108:     final dateStr = '${date.day} ${months[date.month]} ${date.year}';
 109:     final shortId = project.projectId.length > 6
 110:         ? project.projectId.substring(project.projectId.length - 6)
 111:         : project.projectId;
 112: 
 113:     // Payment method in Devanagari (AC #4).
 114:     final paymentMethodLabel = switch (project.paymentMethod) {
 115:       'upi' => 'UPI',
 116:       'cod' => 'à¤¨à¤•à¤¦ (à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤ªà¤°)',
 117:       'bank_transfer' => 'à¤¬à¥ˆà¤‚à¤• à¤Ÿà¥à¤°à¤¾à¤‚à¤¸à¤«à¤¼à¤°',
 118:       'udhaar' => 'à¤‰à¤§à¤¾à¤° à¤–à¤¾à¤¤à¤¾',
 119:       _ => '',
 120:     };
 121: 
 122:     // Build text styles.
 123:     final headerStyle = pw.TextStyle(
 124:       font: devaDisplayFont,
 125:       fontSize: 22,
 126:       fontWeight: pw.FontWeight.bold,
 127:     );
 128:     final bodyStyle = pw.TextStyle(font: devaBodyFont, fontSize: 11);
 129:     final bodyBold = pw.TextStyle(
 130:         font: devaBodyFont, fontSize: 11, fontWeight: pw.FontWeight.bold);
 131:     // U+20B9 (â‚¹) is absent from DMMono-Regular. Add Mukta (devaBody) as a
 132:     // fontFallback so the pdf package can substitute the rupee glyph from
 133:     // Mukta when DM Mono cannot render it. Mukta covers the Indian Rupee sign.
 134:     final monoStyle = pw.TextStyle(
 135:       font: monoFont,
 136:       fontSize: 11,
 137:       fontFallback: [devaBodyFont],
 138:     );
 139:     final monoBold = pw.TextStyle(
 140:       font: monoFont,
 141:       fontSize: 14,
 142:       fontWeight: pw.FontWeight.bold,
 143:       fontFallback: [devaBodyFont],
 144:     );
 145:     final signatureStyle = pw.TextStyle(
 146:       font: devaBodyFontItalic,
 147:       fontSize: 16,
 148:       fontWeight: pw.FontWeight.bold,
 149:       // Mukta has no true italic variant; pw.FontStyle.italic produces
 150:       // synthetic slant from the regular weight â€” acceptable for the signature.
 151:       fontStyle: pw.FontStyle.italic,
 152:     );
 153:     final captionStyle = pw.TextStyle(font: devaBodyFont, fontSize: 9);
 154: 
 155:     pdf.addPage(
 156:       pw.MultiPage(
 157:         pageFormat: PdfPageFormat.a4,
 158:         margin: const pw.EdgeInsets.all(40),
 159:         build: (context) => [
 160:           // ============== HEADER ==============
 161:           _buildHeader(shop, headerStyle, bodyStyle, monoStyle, captionStyle),
 162:           pw.SizedBox(height: 20),
 163:           pw.Divider(thickness: 1),
 164:           pw.SizedBox(height: 12),
 165: 
 166:           // ============== PROJECT INFO ==============
 167:           pw.Row(
 168:             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
 169:             children: [
 170:               pw.Column(
 171:                 crossAxisAlignment: pw.CrossAxisAlignment.start,
 172:                 children: [
 173:                   pw.Text(dateStr, style: bodyStyle),
 174:                   pw.SizedBox(height: 4),
 175:                   pw.Text(
 176:                     payload.customerDisplayName,
 177:                     style: bodyBold,
 178:                   ),
 179:                 ],
 180:               ),
 181:               pw.Text('#$shortId', style: monoBold),
 182:             ],
 183:           ),
 184:           pw.SizedBox(height: 16),
 185: 
 186:           // ============== LINE ITEMS TABLE ==============
 187:           _buildLineItemsTable(
 188:             project.lineItems,
 189:             bodyStyle,
 190:             bodyBold,
 191:             monoStyle,
 192:           ),
 193:           pw.SizedBox(height: 12),
 194: 
 195:           // ============== TOTALS ==============
 196:           pw.Divider(thickness: 0.5),
 197:           pw.SizedBox(height: 8),
 198:           pw.Row(
 199:             mainAxisAlignment: pw.MainAxisAlignment.end,
 200:             children: [
 201:               pw.Text('à¤•à¥à¤²: ', style: bodyBold),
 202:               pw.Text(
 203:                 'â‚¹${formatInr(project.totalAmount)}',
 204:                 style: monoBold,
 205:               ),
 206:             ],
 207:           ),
 208:           if (paymentMethodLabel.isNotEmpty) ...[
 209:             pw.SizedBox(height: 4),
 210:             pw.Row(
 211:               mainAxisAlignment: pw.MainAxisAlignment.end,
 212:               children: [
 213:                 pw.Text('à¤­à¥à¤—à¤¤à¤¾à¤¨: ', style: captionStyle),
 214:                 pw.Text(paymentMethodLabel, style: captionStyle),
 215:               ],
 216:             ),
 217:           ],
 218: 
 219:           // Udhaar balance (edge case #2)
 220:           if (payload.udhaarRunningBalance != null &&
 221:               payload.udhaarRunningBalance! > 0) ...[
 222:             pw.SizedBox(height: 8),
 223:             pw.Row(
 224:               mainAxisAlignment: pw.MainAxisAlignment.end,
 225:               children: [
 226:                 pw.Text('à¤¬à¤¾à¤•à¥€: ', style: bodyBold),
 227:                 pw.Text(
 228:                   'â‚¹${formatInr(payload.udhaarRunningBalance!)}',
 229:                   style: monoBold,
 230:                 ),
 231:               ],
 232:             ),
 233:           ],
 234: 
 235:           // Cancelled watermark (edge case #5)
 236:           if (project.state == ProjectState.cancelled)
 237:             pw.Center(
 238:               child: pw.Transform.rotateBox(
 239:                 angle: -0.3,
 240:                 child: pw.Text(
 241:                   'à¤°à¤¦à¥à¤¦',
 242:                   style: pw.TextStyle(
 243:                     font: devaDisplayFont,
 244:                     fontSize: 60,
 245:                     color: PdfColor.fromHex('#CC0000'),
 246:                   ),
 247:                 ),
 248:               ),
 249:             ),
 250: 
 251:           pw.SizedBox(height: 40),
 252: 
 253:           // ============== FOOTER ==============
 254:           pw.Divider(thickness: 0.5),
 255:           pw.SizedBox(height: 12),
 256:           // Thank-you line (AC #5)
 257:           pw.Center(
 258:             child: pw.Text(
 259:               'à¤§à¤¨à¥à¤¯à¤µà¤¾à¤¦, à¤†à¤ªà¤•à¤¾ à¤µà¤¿à¤¶à¥à¤µà¤¾à¤¸ à¤¹à¤®à¤¾à¤°à¤¾ à¤­à¤µà¤¿à¤·à¥à¤¯ à¤¹à¥ˆ',
 260:               style: bodyStyle,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart | Select-Object -Skip 260 -First 160 | ForEach-Object -Begin {$i=261} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 438ms:
 261:             ),
 262:           ),
 263:           pw.SizedBox(height: 20),
 264:           // Signature â€” Mukta italic at larger size (AC #5, Constraint 4)
 265:           pw.Align(
 266:             alignment: pw.Alignment.centerRight,
 267:             child: pw.Text(
 268:               shop.ownerName,
 269:               style: signatureStyle,
 270:             ),
 271:           ),
 272:           pw.SizedBox(height: 4),
 273:           pw.Align(
 274:             alignment: pw.Alignment.centerRight,
 275:             child: pw.Text(
 276:               shop.brandName,
 277:               style: captionStyle,
 278:             ),
 279:           ),
 280:         ],
 281:       ),
 282:     );
 283: 
 284:     return pdf.save();
 285:   }
 286: 
 287:   pw.Widget _buildHeader(
 288:     ShopThemeTokens shop,
 289:     pw.TextStyle headerStyle,
 290:     pw.TextStyle bodyStyle,
 291:     pw.TextStyle monoStyle,
 292:     pw.TextStyle captionStyle,
 293:   ) {
 294:     return pw.Row(
 295:       crossAxisAlignment: pw.CrossAxisAlignment.start,
 296:       children: [
 297:         // Shop initial fallback (AC #3 edge case #4)
 298:         pw.Container(
 299:           width: 50,
 300:           height: 50,
 301:           decoration: pw.BoxDecoration(
 302:             color: PdfColor.fromHex(shop.primaryColorHex.replaceAll('#', '')),
 303:             borderRadius: pw.BorderRadius.circular(25),
 304:           ),
 305:           child: pw.Center(
 306:             child: pw.Text(
 307:               shop.brandName.isNotEmpty ? shop.brandName[0] : '',
 308:               style: pw.TextStyle(
 309:                 font: devaDisplayFont,
 310:                 fontSize: 24,
 311:                 color: PdfColors.white,
 312:               ),
 313:             ),
 314:           ),
 315:         ),
 316:         pw.SizedBox(width: 12),
 317:         pw.Expanded(
 318:           child: pw.Column(
 319:             crossAxisAlignment: pw.CrossAxisAlignment.start,
 320:             children: [
 321:               pw.Text(shop.brandName, style: headerStyle),
 322:               pw.SizedBox(height: 2),
 323:               pw.Text(
 324:                 '${shop.marketArea}, ${shop.city} Â· ${shop.establishedYear} à¤¸à¥‡',
 325:                 style: captionStyle,
 326:               ),
 327:               if (shop.gstNumber != null && shop.gstNumber!.isNotEmpty) ...[
 328:                 pw.SizedBox(height: 2),
 329:                 pw.Text('GST: ${shop.gstNumber}', style: monoStyle),
 330:               ],
 331:               pw.SizedBox(height: 2),
 332:               pw.Text(shop.upiVpa, style: monoStyle),
 333:             ],
 334:           ),
 335:         ),
 336:       ],
 337:     );
 338:   }
 339: 
 340:   pw.Widget _buildLineItemsTable(
 341:     List<LineItem> items,
 342:     pw.TextStyle bodyStyle,
 343:     pw.TextStyle bodyBold,
 344:     pw.TextStyle monoStyle,
 345:   ) {
 346:     return pw.TableHelper.fromTextArray(
 347:       border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
 348:       headerStyle: bodyBold,
 349:       cellStyle: bodyStyle,
 350:       headerDecoration: pw.BoxDecoration(
 351:         color: PdfColor.fromHex('F5F0EB'),
 352:       ),
 353:       cellAlignments: {
 354:         0: pw.Alignment.centerLeft,
 355:         1: pw.Alignment.center,
 356:         2: pw.Alignment.centerRight,
 357:         3: pw.Alignment.centerRight,
 358:       },
 359:       headers: ['à¤¸à¤¾à¤®à¤¾à¤¨', 'à¤®à¤¾à¤¤à¥à¤°à¤¾', 'à¤¦à¤¾à¤®', 'à¤•à¥à¤²'],
 360:       data: items.map((item) {
 361:         final effectivePrice = item.finalPrice ?? item.unitPriceInr;
 362:         final lineTotal = effectivePrice * item.quantity;
 363:         return [
 364:           item.skuName,
 365:           '${item.quantity}',
 366:           'â‚¹${formatInr(effectivePrice)}',
 367:           'â‚¹${formatInr(lineTotal)}',
 368:         ];
 369:       }).toList(),
 370:     );
 371:   }
 372: 
 373:   /// Generate the filename per AC #8.
 374:   static String fileName(String projectId, DateTime date) {
 375:     final shortId = projectId.length > 6
 376:         ? projectId.substring(projectId.length - 6)
 377:         : projectId;
 378:     final dateStr =
 379:         '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
 380:     return 'à¤°à¤¸à¥€à¤¦_${shortId}_$dateStr.pdf';
 381:   }
 382: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:tools/generate_devanagari_subset.sh | Select-String -Pattern "declare -A"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 470ms:

declare -A FONT_URLS=(



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:firebase.json | Select-String -Pattern "woff" -Context 2,6' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:

        "headers": [
          {
>           "source": "**/*.@(woff2|woff)",
            "headers": [
              {
                "key": "Cache-Control",
                "value": "public,max-age=31536000,immutable"
              }
            ]



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-A-prod-readiness-r15.md -Pattern \"\\[P\" -Context 0,3 | Select-Object -First 50" in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:

> docs\reviews\codex-phase-A-prod-readiness-r15.md:2361: 317:   /// Convenience: build the params map for a given 
[PhoneUpgradeResult].
  docs\reviews\codex-phase-A-prod-readiness-r15.md:2362: 318:   static Map<String, Object> 
forResult(PhoneUpgradeResult result) {
  docs\reviews\codex-phase-A-prod-readiness-r15.md:2363: 319:     return <String, Object>{
  docs\reviews\codex-phase-A-prod-readiness-r15.md:2364: 320:       paramPath: switch (result.path) {
> docs\reviews\codex-phase-A-prod-readiness-r15.md:5144:+        [Phone — to be added before Phase B open beta]<br />
  docs\reviews\codex-phase-A-prod-readiness-r15.md:5145:+        Postal address: [Yugma Labs registered address — to 
be filled by founder]
  docs\reviews\codex-phase-A-prod-readiness-r15.md:5146:+      </p>
  docs\reviews\codex-phase-A-prod-readiness-r15.md:5147:+      <p>We aim to resolve all grievances within <strong>30 
days</strong> of receipt.</p>
> docs\reviews\codex-phase-A-prod-readiness-r15.md:17050:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.ex
e" -Command "Select-String -Path docs/reviews/codex-phase-A-prod-readiness-r15.md -Pattern \"\\[P\" -Context 0,3 | 
Select-Object -First 50" in C:\Alok\Business Projects\Almira-Project



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem docs/reviews/codex-phase-A-prod-readiness-r*.md | ForEach-Object { $m=Select-String -Path $_.FullName -Pattern '"'\"findings\"|\\[P[0-3]\\]' -SimpleMatch:"'$false | Select-Object -First 5; if($m){ $_.Name; $m | ForEach-Object { $_.Line } } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 800ms:
codex-phase-A-prod-readiness-r1.md
- [P1] Await the commit flow Future before clearing the guard — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:118-120
- [P2] Use the lib_core package namespace for bundled fonts — C:\Alok\Business Projects\Almira-Project\packages\lib_core\pubspec.yaml:94-98
- [P2] Check python3 instead of an uninitialized PYBIN — C:\Alok\Business Projects\Almira-Project\tools\generate_devanagari_subset.sh:90-90
- [P2] Keep GITHUB_PAT in the required secret list — C:\Alok\Business Projects\Almira-Project\functions\required_secrets.json:4-4
- [P2] Launch known HTTPS legal links without canLaunchUrl — C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:256-257
codex-phase-A-prod-readiness-r10.md
- [P1] Preserve required theme greeting field during seed — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:182-185
- [P3] Preserve the invoice signature's italic face — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart:67-71
- [P1] Preserve required theme greeting field during seed — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:182-185
- [P3] Preserve the invoice signature's italic face — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart:67-71
codex-phase-A-prod-readiness-r11.md
- [P1] Pass shop_id through env before shell expansion — C:\Alok\Business Projects\Almira-Project\.github\workflows\seed-prod-catalog.yml:116-116
- [P1] Check PII-looking keys before recursing — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:187-192
- [P2] Mirror the full kill-switch flag set on breach — C:\Alok\Business Projects\Almira-Project\functions\src\multi_tenant_audit.ts:260-265
- [P1] Pass shop_id through env before shell expansion — C:\Alok\Business Projects\Almira-Project\.github\workflows\seed-prod-catalog.yml:116-116
- [P1] Check PII-looking keys before recursing — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:187-192
codex-phase-A-prod-readiness-r12.md
- [P2] Add rupee fallback for invoice mono amounts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart:72-72
- [P3] Make the typography smoke test resolve package fonts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\golden\typography_smoke_test.dart:59-59
- [P2] Add rupee fallback for invoice mono amounts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart:72-72
- [P3] Make the typography smoke test resolve package fonts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\golden\typography_smoke_test.dart:59-59
codex-phase-A-prod-readiness-r13.md
- [P2] Re-throw backup submission failures — C:\Alok\Business Projects\Almira-Project\functions\src\firestore_backup.ts:170-173
- [P2] Surface consent-write failures to the user — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:113-118
- [P2] Re-throw backup submission failures — C:\Alok\Business Projects\Almira-Project\functions\src\firestore_backup.ts:170-173
- [P2] Surface consent-write failures to the user — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:113-118
codex-phase-A-prod-readiness-r14.md
Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller — C:\Alok\Business 
Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller — C:\Alok\Business 
- [P2] Re-throw project-id failures after auditing — C:\Alok\Business Projects\Almira-Project\functions\src\firestore_backup.ts:117-117
- [P2] Page real operators for shop_0 sentinel breaches — C:\Alok\Business Projects\Almira-Project\functions\src\multi_tenant_audit.ts:188-188
- [P3] Namespace consent CTA fonts to lib_core — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\dpdp_consent_sheet.dart:202-202
codex-phase-A-prod-readiness-r2.md
- [P1] Remove the forbidden require in the backup test — C:\Alok\Business Projects\Almira-Project\functions\test\firestore_backup.test.ts:98-98
- [P1] Await the futures in the async commit handler — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:71-79
- [P2] Launch the privacy URL without the canLaunchUrl gate — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\dpdp_consent_sheet.dart:146-147
- [P2] Record consent after the final phone UID is known — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:107-112
- [P2] Require consent for the current notice version — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:72-72
codex-phase-A-prod-readiness-r3.md
- [P1] Persist consent before starting the commit flow — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:115-117
- [P1] Exclude customer voice notes from prod seeding — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:255-255
- [P2] Seed customer parents with required fields — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:102-108
- [P2] Avoid an unindexed consent lookup — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:75-75
- [P1] Persist consent before starting the commit flow — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:115-117
codex-phase-A-prod-readiness-r4.md
- [P2] Migrate consent when OTP resolves to an existing UID — C:/Alok/Business Projects/Almira-Project/apps/customer_app/lib/features/project/commit_screen.dart:113-118
- [P2] Copy or strip voice-note references during catalog seed — C:/Alok/Business Projects/Almira-Project/tools/src/seed_prod_catalog.ts:253-258
- [P2] Inspect nested and non-string PII before copying — C:/Alok/Business Projects/Almira-Project/tools/src/seed_prod_catalog.ts:187-187
- [P2] Migrate consent when OTP resolves to an existing UID — C:/Alok/Business Projects/Almira-Project/apps/customer_app/lib/features/project/commit_screen.dart:113-118
- [P2] Copy or strip voice-note references during catalog seed — C:/Alok/Business Projects/Almira-Project/tools/src/seed_prod_catalog.ts:253-258
codex-phase-A-prod-readiness-r5.md
- [P1] Whitelist SKU IDs in the UID PII filter — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:230-233
- [P2] Move collision consent copy after OTP verification — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:124-126
- [P1] Whitelist SKU IDs in the UID PII filter — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:230-233
- [P2] Move collision consent copy after OTP verification — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:124-126
codex-phase-A-prod-readiness-r6.md
- [P2] Migrate real decision-circle docs instead of UID docs — C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:215-216
- [P2] Reject zero-doc catalog seeds — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:431-435
- [P2] Migrate real decision-circle docs instead of UID docs — C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:215-216
- [P2] Reject zero-doc catalog seeds — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:431-435
codex-phase-A-prod-readiness-r7.md
- [P1] Use an imported Firestore type here — C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:192-192
- [P2] Read all decision-circle docs before updating — C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:214-217
- [P1] Use an imported Firestore type here — C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:192-192
- [P2] Read all decision-circle docs before updating — C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:214-217
codex-phase-A-prod-readiness-r8.md
- [P1] Guard the context after loading invoice fonts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:427-427
- [P2] Hash the same notice text that is displayed — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:123-123
- [P1] Guard the context after loading invoice fonts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:427-427
- [P2] Hash the same notice text that is displayed — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:123-123
codex-phase-A-prod-readiness-r9.md
- [P1] Do not mark submitted backups as completed — C:\Alok\Business Projects\Almira-Project\functions\src\firestore_backup.ts:139-141
- [P1] Close the phone-field PII bypass in the seeder — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:212-218
- [P2] Keep voice-note metadata in the catalog seed — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:298-303
- [P1] Do not mark submitted backups as completed — C:\Alok\Business Projects\Almira-Project\functions\src\firestore_backup.ts:139-141
- [P1] Close the phone-field PII bypass in the seeder — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:212-218

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/reviews/codex-phase-A-prod-readiness-r14.md -Pattern "Preserve the old joinDecisionCircle" -Context 0,6 | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 468ms:

> docs\reviews\codex-phase-A-prod-readiness-r14.md:8186:Line       : - [P1] Preserve the old joinDecisionCircle 
contract or update its caller — C:\Alok\Business 
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8187:             
Projects\Almira-Project\functions\src\join_decision_circle.ts:86-91
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8188:
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8189:Path       : C:\Alok\Business 
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8190:             
Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-20260428-1806.md
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8191:LineNumber : 8306
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8192:Line       :   When the `joinDecisionCircle_enabled` flag is 
on, the phone-number collision path still calls this 
> docs\reviews\codex-phase-A-prod-readiness-r14.md:8201:Line       : - [P1] Preserve the old joinDecisionCircle 
contract or update its caller — C:\Alok\Business 
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8202:             
Projects\Almira-Project\functions\src\join_decision_circle.ts:86-91
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8203:
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8204:Path       : C:\Alok\Business 
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8205:             
Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-20260428-1806.md
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8206:LineNumber : 8315
  docs\reviews\codex-phase-A-prod-readiness-r14.md:8207:Line       :   When the `joinDecisionCircle_enabled` flag is 
on, the phone-number collision path still calls this 



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'docs/reviews/codex-phase-A-prod-readiness-r14.md'; "'$lines=Get-Content $path; for($i=8300;$i -le 8320;$i++){ if($i -le $lines.Count){ '"'{0,5}: {1}' -f "'$i,$lines[$i-1] } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 713ms:
 8300: Line       : +Client-side `FirebaseAppCheck.activate(playIntegrity / deviceCheck)` in release; debug provider in 
 8301:              debug. **Server-side enforcement on callables is now active** (resolved Â§15.1.C): both 
 8302:              `joinDecisionCircle` and `generateWaMeLink` ship with `enforceAppCheck: true` in their onCall options â€” 
 8303:              un-attested calls are rejected. Firestore + Storage App Check enforcement is configured in the Firebase 
 8304:              Console (Project Settings â†’ App Check), an ops step captured in `docs/runbook/staging-setup.md`.
 8305: 
 8306: Path       : C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-
 8307:              20260428-1857-rerun.md
 8308: LineNumber : 1637
 8309: Line       : +| ADR-009 | Decision Circle as feature-flagged optional doc | Accepted | DC document optional; 
 8310:              `decisionCircleEnabled` flag; deletable with no migration |
 8311: 
 8312: Path       : C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-
 8313:              20260428-1857-rerun.md
 8314: LineNumber : 1669
 8315: Line       : +| **B** | **Decision Circle path mismatch** â€” `firestore.rules:557` defines `decision_circles/{dcId}` 
 8316:              (snake_case, plural); `join_decision_circle.ts:114-119` writes to `decisionCircle/{uid}` (camelCase, 
 8317:              singular). Client SDK reads of `decisionCircle/...` hit the catch-all deny. | Pick one path; align rule + 
 8318:              function + Dart repo. Recommend snake_case plural per existing collection-naming convention. |
 8319: 
 8320: Path       : C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "Preserve the old joinDecisionCircle|When the `joinDecisionCircle_enabled`" -n docs/reviews/codex-phase-A-prod-readiness-r14.md | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
2026-05-07T20:42:40.275776Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
The string is missing the terminator: ".
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

 exited 1 in 496ms:
The string is missing the terminator: ".
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg 'Preserve the old joinDecisionCircle|When the "'`joinDecisionCircle_enabled`'"' -n docs/reviews/codex-phase-A-prod-readiness-r14.md | Select-Object -First 20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
8186:Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller — C:\Alok\Business 
8192:Line       :   When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this 
8201:Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller — C:\Alok\Business 
8207:Line       :   When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content docs/reviews/codex-phase-A-prod-readiness-r14.md; for($i=8184;$i -le 8198;$i++){ '"'{0,5}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 718ms:
 8184:              Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-20260428-1806.md
 8185: LineNumber : 8305
 8186: Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller â€” C:\Alok\Business 
 8187:              Projects\Almira-Project\functions\src\join_decision_circle.ts:86-91
 8188: 
 8189: Path       : C:\Alok\Business 
 8190:              Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-20260428-1806.md
 8191: LineNumber : 8306
 8192: Line       :   When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this 
 8193:              Callable with only `sourceUid`, `destUid`, and `shopId` from `HttpsCallableStateMigrationCaller` in 
 8194:              `packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart`. Requiring `joinToken` here makes 
 8195:              every collision merger fail with `invalid-argument`, so affected users can no longer upgrade an anonymous 
 8196:              session to an existing phone UID.
 8197: 
 8198: Path       : C:\Alok\Business 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-A-prod-readiness-r15.md | Select-Object -Last 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 516ms:
The string is missing the terminator: ".
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

 exited 1 in 496ms:
The string is missing the terminator: ".
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg 'Preserve the old joinDecisionCircle|When the "'`joinDecisionCircle_enabled`'"' -n docs/reviews/codex-phase-A-prod-readiness-r14.md | Select-Object -First 20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
8186:Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller â€” C:\Alok\Business 
8192:Line       :   When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this 
8201:Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller â€” C:\Alok\Business 
8207:Line       :   When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content docs/reviews/codex-phase-A-prod-readiness-r14.md; for($i=8184;$i -le 8198;$i++){ '"'{0,5}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 718ms:
 8184:              Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-20260428-1806.md
 8185: LineNumber : 8305
 8186: Line       : - [P1] Preserve the old joinDecisionCircle contract or update its caller Ã¢â‚¬â€ C:\Alok\Business 
 8187:              Projects\Almira-Project\functions\src\join_decision_circle.ts:86-91
 8188: 
 8189: Path       : C:\Alok\Business 
 8190:              Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\docs\reviews\codex-20260428-1806.md
 8191: LineNumber : 8306
 8192: Line       :   When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this 
 8193:              Callable with only `sourceUid`, `destUid`, and `shopId` from `HttpsCallableStateMigrationCaller` in 
 8194:              `packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart`. Requiring `joinToken` here makes 
 8195:              every collision merger fail with `invalid-argument`, so affected users can no longer upgrade an anonymous 
 8196:              session to an existing phone UID.
 8197: 
 8198: Path       : C:\Alok\Business 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-A-prod-readiness-r15.md | Select-Object -Last 40' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "curatedShortlists|skuIds|skuIdsInOrder|defaultSkuId|primarySkuId" -n packages apps tools functions docs | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
2026-05-07T20:43:15.793721Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
packages\lib_core\test\repositories\sprint3_repos_test.dart:257:          skuIdsInOrder: skus,
packages\lib_core\test\repositories\sprint3_repos_test.dart:281:        fetched.skuIdsInOrder,
packages\lib_core\test\repositories\sprint3_repos_test.dart:319:        fetched!.skuIdsInOrder,
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
packages\lib_core\test\repositories\sprint3_repos_test.dart:414:        'skuIdsInOrder': <String>[],
packages\lib_core\test\models\sprint3_models_test.dart:222:        skuIdsInOrder: const <String>['sku_a', 'sku_b', 'sku_c', 'sku_d'],
packages\lib_core\test\models\sprint3_models_test.dart:232:        restored.skuIdsInOrder,
packages\lib_core\test\models\sprint3_models_test.dart:270:            skuIdsInOrder: List.generate(count, (i) => 'sku_$i'),
packages\lib_core\test\components\browse_test.dart:83:  List<String> skuIds = const ['sku-1', 'sku-2'],
packages\lib_core\test\components\browse_test.dart:91:    skuIdsInOrder: skuIds,
packages\lib_core\test\components\browse_test.dart:313:            shortlist: _testShortlist(skuIds: []),
packages\lib_core\test\components\browse_test.dart:332:            shortlist: _testShortlist(skuIds: ['sku-1']),
packages\lib_core\test\components\browse_test.dart:350:              shortlist: _testShortlist(occasion: occasion, skuIds: []),
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:47:      .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:52:      final skuIds = List<String>.from(
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:53:        doc.data()['skuIds'] as List? ?? <String>[],
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:55:      result[doc.id] = skuIds;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:189:              final skuIds = shortlists[occasionTag] ?? <String>[];
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:192:                skuIds: skuIds,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:208:    required this.skuIds,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:214:  final List<String> skuIds;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:220:    final inShortlist = skuIds.toSet();
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:228:          child: skuIds.isEmpty
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:241:                  itemCount: skuIds.length,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:243:                    final updated = List<String>.from(skuIds);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:251:                        .where((s) => s.skuId == skuIds[i])
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:254:                      key: ValueKey(skuIds[i]),
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:265:                        final updated = List<String>.from(skuIds)..removeAt(i);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:284:                                sku?.nameDevanagari ?? skuIds[i],
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:328:                    final updated = List<String>.from(skuIds)..add(sku.skuId);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:377:        .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:381:      'skuIds': updatedSkuIds,
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:9://   - PRD B1.4 (curated shortlist → resolves skuIdsInOrder to SKUs)
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:110:  /// skuIdsInOrder into actual SKU objects in one whereIn query (max
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:113:  /// **Read budget:** N reads where N = skuIds.length (typically ≤6).
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:120:  /// **Order preservation:** result order matches the input [skuIds] order
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:124:  Future<List<InventorySku>> getByIds(List<String> skuIds) async {
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:125:    if (skuIds.isEmpty) return const <InventorySku>[];
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:126:    if (skuIds.length > 10) {
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:137:          .where(FieldPath.documentId, whereIn: skuIds)
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:151:      return skuIds
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:2:// CuratedShortlistRepo — /shops/{shopId}/curatedShortlists/{shortlistId}.
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:55:      .collection('curatedShortlists');
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:117:  /// duplicate SKU IDs in the skuIdsInOrder array. A duplicate would render
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:131:    if (shortlist.skuIdsInOrder.length > finiteCap) {
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:134:        'CuratedShortlist.skuIdsInOrder exceeds finite cap of $finiteCap '
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:135:            'per UX Spec §4.3 — got ${shortlist.skuIdsInOrder.length}',
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:138:    if (shortlist.skuIdsInOrder.toSet().length !=
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:139:        shortlist.skuIdsInOrder.length) {
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:142:        'CuratedShortlist.skuIdsInOrder contains duplicate SKU IDs — '
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:153:        'skuCount=${shortlist.skuIdsInOrder.length}',
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:165:  /// reorder. Writes the new `skuIdsInOrder` array in a single set() so
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:194:          'skuIdsInOrder': newOrder,
packages\lib_core\lib\src\models\curated_shortlist.dart:2:// CuratedShortlist — Freezed model for /shops/{shopId}/curatedShortlists/{id}.
packages\lib_core\lib\src\models\curated_shortlist.dart:53:/// The `skuIdsInOrder` field is the load-bearing state — the shopkeeper's
packages\lib_core\lib\src\models\curated_shortlist.dart:78:    @Default(<String>[]) List<String> skuIdsInOrder,
packages\lib_core\lib\src\models\curated_shortlist.dart:96:  bool get isCurated => skuIdsInOrder.isNotEmpty;
packages\lib_core\lib\src\models\curated_shortlist.dart:101:  bool get atFiniteCap => skuIdsInOrder.length >= 6;
packages\lib_core\lib\src\components\browse\shortlist_screen.dart:32:  /// Resolved SKU models for each ID in [shortlist.skuIdsInOrder].
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\production-readiness-review-2026-05-06.md:25:| `curatedShortlists` | 0 | 0 |
docs\production-readiness-review-2026-05-06.md:37:| `curatedShortlists` | 5 | 5 |
docs\production-readiness-review-2026-05-06.md:48:- Seed prod-safe `inventory`, `curatedShortlists`, and `theme/current`.
docs\production-readiness-review-2026-05-06.md:283:  - `shops/sunil-trading-company/curatedShortlists`
docs\reviews\enterprise-hardening-phase-1-security.md:239:| `/shops/{shopId}/curatedShortlists/{shortlistId}` | `allow read: if isSignedIn()` | Shortlist is a marketing-facing catalog view. |
docs\architecture-source-of-truth.md:376:| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\architecture-source-of-truth.md:450:  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\architecture-source-of-truth.md:489:    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\architecture-source-of-truth.md:557:        array skuIdsInOrder "max 6"
tools\src\seed_synthetic_shop_0.ts:211:  // 8. /shops/{shopId}/curatedShortlists/{shortlistId}
tools\src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
tools\src\seed_synthetic_shop_0.ts:216:    skuIds: ['sku-1'],
tools\src\seed_prod_catalog.ts:10://   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
tools\src\seed_prod_catalog.ts:248:  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
tools\src\seed_prod_catalog.ts:251:    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
tools\src\seed_prod_catalog.ts:336:  'curatedShortlists',
docs\runbook\prod_catalog_seed.md:3:Routine operation: copy catalog collections (inventory, curatedShortlists,
docs\runbook\prod_catalog_seed.md:30:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,golden_hour_photos}`,
docs\runbook\prod_catalog_seed.md:66:                                                / curatedShortlists / shaadi
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
tools\src\seed_flagship.ts:277:      skuIdsInOrder: [
tools\src\seed_flagship.ts:290:      skuIdsInOrder: [
tools\src\seed_flagship.ts:302:      skuIdsInOrder: [
tools\src\seed_flagship.ts:314:      skuIdsInOrder: [
tools\src\seed_flagship.ts:326:      skuIdsInOrder: [SKU_BUDGET_STEEL, SKU_STEEL_DRESSING, SKU_STEEL_LOCKER],
tools\src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
tools\src\seed_flagship.ts:340:        skuIdsInOrder: sl.skuIdsInOrder,
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:15:Problem: yugma-dukaan-prod has 0 inventory, 0 curatedShortlists, 0 theme docs.
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
docs\reviews\codex-refactor-customer-app-r2.md:3241:  firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-refactor-customer-app-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 240051)
tools\src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
tools\src\cross_tenant_integrity.test.ts:236:          skuIdsInOrder: [],
tools\src\cross_tenant_integrity.test.ts:341:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
tools\src\cross_tenant_integrity.test.ts:366:  'curatedShortlists',
docs\reviews\codex-refactor-customer-app-r1.md:2303:  C:\Alok\Business Projects\Almira-Project\firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
functions\src\multi_tenant_audit.ts:45:  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r9.md:88:+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r9.md:3080:+Routine operation: copy catalog collections (inventory, curatedShortlists,
docs\reviews\codex-phase-A-prod-readiness-r9.md:3101:+  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r9.md:3137:+                                                / curatedShortlists / shaadi
docs\reviews\codex-phase-A-prod-readiness-r9.md:3351:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r9.md:6428:+//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
docs\reviews\codex-phase-A-prod-readiness-r9.md:6648:+  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
docs\reviews\codex-phase-A-prod-readiness-r9.md:6651:+    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
docs\reviews\codex-phase-A-prod-readiness-r9.md:6718:+  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r9.md:8880:  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r9.md:9822:operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase 
docs\reviews\codex-phase-A-prod-readiness-r9.md:9903:operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase 
docs\reviews\codex-phase-A-prod-readiness-r9.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 869271)
docs\reviews\codex-phase-A-prod-readiness-r8.md:168:+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r8.md:4048:  45:   'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r8.md:4681:+//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
docs\reviews\codex-phase-A-prod-readiness-r8.md:4901:+  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
docs\reviews\codex-phase-A-prod-readiness-r8.md:4904:+    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
docs\reviews\codex-phase-A-prod-readiness-r8.md:4971:+  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r8.md:5202:tools/src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
docs\reviews\codex-phase-A-prod-readiness-r8.md:5220:tools/src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
docs\reviews\codex-phase-A-prod-readiness-r8.md:5270:packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:5294:tools/src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:5305:tools/src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
docs\reviews\codex-phase-A-prod-readiness-r8.md:5323:tools/src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
docs\reviews\codex-phase-A-prod-readiness-r8.md:5373:packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:5397:tools/src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:7952:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r8.md:8155:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r8.md:9696: 230:         .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:9702: 236:           skuIdsInOrder: [],
docs\reviews\codex-phase-A-prod-readiness-r8.md:9738: 341: // than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
docs\reviews\codex-phase-A-prod-readiness-r8.md:9756: 359: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-A-prod-readiness-r8.md:9763: 366:   'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r8.md:11101:.github/workflows/seed-prod-catalog.yml:4:# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r8.md:11113:docs/runbook/prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r8.md:11121:   3: Routine operation: copy catalog collections (inventory, curatedShortlists,
docs\reviews\codex-phase-A-prod-readiness-r8.md:11142:  24:   in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r8.md:11178:  60:                                                 / curatedShortlists / shaadi
docs\reviews\codex-phase-A-prod-readiness-r8.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 528484)
docs\reviews\codex-phase-6-r2.md:3531:  tools\src\cross_tenant_integrity.test.ts:338:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
apps\marketing_site\src\lib\fetch_shop_content.ts:10://   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
apps\marketing_site\src\lib\fetch_shop_content.ts:206:      .collection('curatedShortlists')
apps\marketing_site\src\lib\fetch_shop_content.ts:214:      const skuIds = (shortlist.skuIdsInOrder as string[]).slice(0, 6);
apps\marketing_site\src\lib\fetch_shop_content.ts:216:      for (const skuId of skuIds) {
docs\reviews\codex-20260428-1942-p3.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1942-p3.md:725:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1942-p3.md:764:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1942-p3.md:832:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1942-p3.md:7209:firestore.rules:183:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-20260428-1942-p3.md:7640:apps\shopkeeper_app\lib\features\curation\curation_screen.dart:188:              final skuIds = shortlists[occasionTag] ?? <String>[];
docs\reviews\codex-20260428-1942-p3.md:8082:      skuIdsInOrder: (json['skuIdsInOrder'] as List<dynamic>?)
docs\reviews\codex-20260428-1942-p3.md:8102:      'skuIdsInOrder': instance.skuIdsInOrder,
docs\reviews\codex-20260428-1959-p0final.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1959-p0final.md:725:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1959-p0final.md:764:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1959-p0final.md:832:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1959-p0final.md:4806:stRepoException(CuratedShortlistRepofiniteCapcuratedShortlistsFailed to read shortlist listAllwhereisEqualToarrayContai
docs\reviews\codex-20260428-1959-p0final.md:4808:iled to list shortlists: upsertshortlistfinite-cap-exceededCuratedShortlist.skuIdsInOrder exceeds finite cap of per UX 
docs\reviews\codex-20260428-1959-p0final.md:4814:getByIdsskuIdsbyId:sync-for-iteratoriteratormoveNextwhereTypeFailed to read SKUs: SKU upserted: skuId=Failed to upsert 
docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
docs\reviews\codex-phase-5a-r4.md:1078:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5a-r4.md:1155:      // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
docs\reviews\codex-phase-5a-r4.md:1164:      //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5a-r4.md:1169:      match /curatedShortlists/{shortlistId} {
docs\reviews\codex-phase-5a-r4.md:6058:  firestore.rules:188:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-20260428-1949-final2.md:697:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1949-final2.md:771:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1949-final2.md:810:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1949-final2.md:878:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1949-final2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 297122)
docs\reviews\codex-20260428-1956-p0only.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1956-p0only.md:725:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1956-p0only.md:764:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1956-p0only.md:832:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1956-p0only.md:6623:// CuratedShortlist â€” Freezed model for /shops/{shopId}/curatedShortlists/{id}.
docs\reviews\codex-20260428-1956-p0only.md:6674:/// The `skuIdsInOrder` field is the load-bearing state â€” the shopkeeper's
docs\reviews\codex-20260428-1956-p0only.md:6699:    @Default(<String>[]) List<String> skuIdsInOrder,
docs\reviews\codex-20260428-1956-p0only.md:6718:  bool get isCurated => skuIdsInOrder.isNotEmpty;
docs\reviews\codex-20260428-1956-p0only.md:6723:  bool get atFiniteCap => skuIdsInOrder.length >= 6;
docs\reviews\codex-phase-5b-r3.md:564: 205:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:641: 282:       // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
docs\reviews\codex-phase-5b-r3.md:650: 291:       //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5b-r3.md:655: 296:       match /curatedShortlists/{shortlistId} {
docs\reviews\codex-phase-5b-r3.md:20555:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)
docs\reviews\codex-phase-5b-r3.md:21417:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)
docs\reviews\codex-phase-5b-r3.md:25015: 227:         .collection('curatedShortlists')
docs\reviews\codex-phase-5b-r3.md:25021: 233:           skuIdsInOrder: [],
docs\reviews\codex-phase-5b-r3.md:25126: 338: // than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:25144: 356: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-5b-r3.md:25151: 363:   'curatedShortlists',
docs\reviews\codex-phase-5b-r3.md:25496: 188:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:25573: 265:       // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
docs\reviews\codex-phase-5b-r3.md:25582: 274:       //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5b-r3.md:25587: 279:       match /curatedShortlists/{shortlistId} {
docs\reviews\codex-phase-5b-r3.md:25968: 188:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:26045: 265:       // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
docs\reviews\codex-phase-5b-r3.md:26054: 274:       //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5b-r3.md:26059: 279:       match /curatedShortlists/{shortlistId} {
apps\customer_app\lib\routes\router.dart:128:                      .watch(curatedShortlistsPreviewProvider)
apps\customer_app\lib\routes\router.dart:174:                  ref.invalidate(curatedShortlistsPreviewProvider);
docs\reviews\codex-20260428-2016-p0final4.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |

 exited 1 in 452ms:
packages\lib_core\test\repositories\sprint3_repos_test.dart:257:          skuIdsInOrder: skus,
packages\lib_core\test\repositories\sprint3_repos_test.dart:281:        fetched.skuIdsInOrder,
packages\lib_core\test\repositories\sprint3_repos_test.dart:319:        fetched!.skuIdsInOrder,
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
packages\lib_core\test\repositories\sprint3_repos_test.dart:414:        'skuIdsInOrder': <String>[],
packages\lib_core\test\models\sprint3_models_test.dart:222:        skuIdsInOrder: const <String>['sku_a', 'sku_b', 'sku_c', 'sku_d'],
packages\lib_core\test\models\sprint3_models_test.dart:232:        restored.skuIdsInOrder,
packages\lib_core\test\models\sprint3_models_test.dart:270:            skuIdsInOrder: List.generate(count, (i) => 'sku_$i'),
packages\lib_core\test\components\browse_test.dart:83:  List<String> skuIds = const ['sku-1', 'sku-2'],
packages\lib_core\test\components\browse_test.dart:91:    skuIdsInOrder: skuIds,
packages\lib_core\test\components\browse_test.dart:313:            shortlist: _testShortlist(skuIds: []),
packages\lib_core\test\components\browse_test.dart:332:            shortlist: _testShortlist(skuIds: ['sku-1']),
packages\lib_core\test\components\browse_test.dart:350:              shortlist: _testShortlist(occasion: occasion, skuIds: []),
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:47:      .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:52:      final skuIds = List<String>.from(
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:53:        doc.data()['skuIds'] as List? ?? <String>[],
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:55:      result[doc.id] = skuIds;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:189:              final skuIds = shortlists[occasionTag] ?? <String>[];
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:192:                skuIds: skuIds,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:208:    required this.skuIds,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:214:  final List<String> skuIds;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:220:    final inShortlist = skuIds.toSet();
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:228:          child: skuIds.isEmpty
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:241:                  itemCount: skuIds.length,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:243:                    final updated = List<String>.from(skuIds);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:251:                        .where((s) => s.skuId == skuIds[i])
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:254:                      key: ValueKey(skuIds[i]),
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:265:                        final updated = List<String>.from(skuIds)..removeAt(i);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:284:                                sku?.nameDevanagari ?? skuIds[i],
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:328:                    final updated = List<String>.from(skuIds)..add(sku.skuId);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:377:        .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:381:      'skuIds': updatedSkuIds,
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:9://   - PRD B1.4 (curated shortlist → resolves skuIdsInOrder to SKUs)
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:110:  /// skuIdsInOrder into actual SKU objects in one whereIn query (max
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:113:  /// **Read budget:** N reads where N = skuIds.length (typically ≤6).
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:120:  /// **Order preservation:** result order matches the input [skuIds] order
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:124:  Future<List<InventorySku>> getByIds(List<String> skuIds) async {
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:125:    if (skuIds.isEmpty) return const <InventorySku>[];
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:126:    if (skuIds.length > 10) {
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:137:          .where(FieldPath.documentId, whereIn: skuIds)
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:151:      return skuIds
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:2:// CuratedShortlistRepo — /shops/{shopId}/curatedShortlists/{shortlistId}.
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:55:      .collection('curatedShortlists');
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:117:  /// duplicate SKU IDs in the skuIdsInOrder array. A duplicate would render
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:131:    if (shortlist.skuIdsInOrder.length > finiteCap) {
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:134:        'CuratedShortlist.skuIdsInOrder exceeds finite cap of $finiteCap '
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:135:            'per UX Spec §4.3 — got ${shortlist.skuIdsInOrder.length}',
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:138:    if (shortlist.skuIdsInOrder.toSet().length !=
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:139:        shortlist.skuIdsInOrder.length) {
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:142:        'CuratedShortlist.skuIdsInOrder contains duplicate SKU IDs — '
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:153:        'skuCount=${shortlist.skuIdsInOrder.length}',
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:165:  /// reorder. Writes the new `skuIdsInOrder` array in a single set() so
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:194:          'skuIdsInOrder': newOrder,
packages\lib_core\lib\src\models\curated_shortlist.dart:2:// CuratedShortlist — Freezed model for /shops/{shopId}/curatedShortlists/{id}.
packages\lib_core\lib\src\models\curated_shortlist.dart:53:/// The `skuIdsInOrder` field is the load-bearing state — the shopkeeper's
packages\lib_core\lib\src\models\curated_shortlist.dart:78:    @Default(<String>[]) List<String> skuIdsInOrder,
packages\lib_core\lib\src\models\curated_shortlist.dart:96:  bool get isCurated => skuIdsInOrder.isNotEmpty;
packages\lib_core\lib\src\models\curated_shortlist.dart:101:  bool get atFiniteCap => skuIdsInOrder.length >= 6;
packages\lib_core\lib\src\components\browse\shortlist_screen.dart:32:  /// Resolved SKU models for each ID in [shortlist.skuIdsInOrder].
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\production-readiness-review-2026-05-06.md:25:| `curatedShortlists` | 0 | 0 |
docs\production-readiness-review-2026-05-06.md:37:| `curatedShortlists` | 5 | 5 |
docs\production-readiness-review-2026-05-06.md:48:- Seed prod-safe `inventory`, `curatedShortlists`, and `theme/current`.
docs\production-readiness-review-2026-05-06.md:283:  - `shops/sunil-trading-company/curatedShortlists`
docs\reviews\enterprise-hardening-phase-1-security.md:239:| `/shops/{shopId}/curatedShortlists/{shortlistId}` | `allow read: if isSignedIn()` | Shortlist is a marketing-facing catalog view. |
docs\architecture-source-of-truth.md:376:| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\architecture-source-of-truth.md:450:  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\architecture-source-of-truth.md:489:    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\architecture-source-of-truth.md:557:        array skuIdsInOrder "max 6"
tools\src\seed_synthetic_shop_0.ts:211:  // 8. /shops/{shopId}/curatedShortlists/{shortlistId}
tools\src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
tools\src\seed_synthetic_shop_0.ts:216:    skuIds: ['sku-1'],
tools\src\seed_prod_catalog.ts:10://   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
tools\src\seed_prod_catalog.ts:248:  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
tools\src\seed_prod_catalog.ts:251:    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
tools\src\seed_prod_catalog.ts:336:  'curatedShortlists',
docs\runbook\prod_catalog_seed.md:3:Routine operation: copy catalog collections (inventory, curatedShortlists,
docs\runbook\prod_catalog_seed.md:30:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,golden_hour_photos}`,
docs\runbook\prod_catalog_seed.md:66:                                                / curatedShortlists / shaadi
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
tools\src\seed_flagship.ts:277:      skuIdsInOrder: [
tools\src\seed_flagship.ts:290:      skuIdsInOrder: [
tools\src\seed_flagship.ts:302:      skuIdsInOrder: [
tools\src\seed_flagship.ts:314:      skuIdsInOrder: [
tools\src\seed_flagship.ts:326:      skuIdsInOrder: [SKU_BUDGET_STEEL, SKU_STEEL_DRESSING, SKU_STEEL_LOCKER],
tools\src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
tools\src\seed_flagship.ts:340:        skuIdsInOrder: sl.skuIdsInOrder,
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:15:Problem: yugma-dukaan-prod has 0 inventory, 0 curatedShortlists, 0 theme docs.
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
docs\reviews\codex-refactor-customer-app-r2.md:3241:  firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-refactor-customer-app-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 240051)
tools\src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
tools\src\cross_tenant_integrity.test.ts:236:          skuIdsInOrder: [],
tools\src\cross_tenant_integrity.test.ts:341:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
tools\src\cross_tenant_integrity.test.ts:366:  'curatedShortlists',
docs\reviews\codex-refactor-customer-app-r1.md:2303:  C:\Alok\Business Projects\Almira-Project\firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
functions\src\multi_tenant_audit.ts:45:  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r9.md:88:+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r9.md:3080:+Routine operation: copy catalog collections (inventory, curatedShortlists,
docs\reviews\codex-phase-A-prod-readiness-r9.md:3101:+  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r9.md:3137:+                                                / curatedShortlists / shaadi
docs\reviews\codex-phase-A-prod-readiness-r9.md:3351:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r9.md:6428:+//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
docs\reviews\codex-phase-A-prod-readiness-r9.md:6648:+  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
docs\reviews\codex-phase-A-prod-readiness-r9.md:6651:+    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
docs\reviews\codex-phase-A-prod-readiness-r9.md:6718:+  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r9.md:8880:  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r9.md:9822:operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase 
docs\reviews\codex-phase-A-prod-readiness-r9.md:9903:operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase 
docs\reviews\codex-phase-A-prod-readiness-r9.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 869271)
docs\reviews\codex-phase-A-prod-readiness-r8.md:168:+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r8.md:4048:  45:   'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r8.md:4681:+//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
docs\reviews\codex-phase-A-prod-readiness-r8.md:4901:+  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
docs\reviews\codex-phase-A-prod-readiness-r8.md:4904:+    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
docs\reviews\codex-phase-A-prod-readiness-r8.md:4971:+  'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r8.md:5202:tools/src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
docs\reviews\codex-phase-A-prod-readiness-r8.md:5220:tools/src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
docs\reviews\codex-phase-A-prod-readiness-r8.md:5270:packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:5294:tools/src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:5305:tools/src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
docs\reviews\codex-phase-A-prod-readiness-r8.md:5323:tools/src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
docs\reviews\codex-phase-A-prod-readiness-r8.md:5373:packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:5397:tools/src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:7952:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r8.md:8155:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r8.md:9696: 230:         .collection('curatedShortlists')
docs\reviews\codex-phase-A-prod-readiness-r8.md:9702: 236:           skuIdsInOrder: [],
docs\reviews\codex-phase-A-prod-readiness-r8.md:9738: 341: // than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
docs\reviews\codex-phase-A-prod-readiness-r8.md:9756: 359: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-A-prod-readiness-r8.md:9763: 366:   'curatedShortlists',
docs\reviews\codex-phase-A-prod-readiness-r8.md:11101:.github/workflows/seed-prod-catalog.yml:4:# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r8.md:11113:docs/runbook/prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r8.md:11121:   3: Routine operation: copy catalog collections (inventory, curatedShortlists,
docs\reviews\codex-phase-A-prod-readiness-r8.md:11142:  24:   in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r8.md:11178:  60:                                                 / curatedShortlists / shaadi
docs\reviews\codex-phase-A-prod-readiness-r8.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 528484)
docs\reviews\codex-phase-6-r2.md:3531:  tools\src\cross_tenant_integrity.test.ts:338:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
apps\marketing_site\src\lib\fetch_shop_content.ts:10://   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
apps\marketing_site\src\lib\fetch_shop_content.ts:206:      .collection('curatedShortlists')
apps\marketing_site\src\lib\fetch_shop_content.ts:214:      const skuIds = (shortlist.skuIdsInOrder as string[]).slice(0, 6);
apps\marketing_site\src\lib\fetch_shop_content.ts:216:      for (const skuId of skuIds) {
docs\reviews\codex-20260428-1942-p3.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1942-p3.md:725:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1942-p3.md:764:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1942-p3.md:832:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1942-p3.md:7209:firestore.rules:183:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-20260428-1942-p3.md:7640:apps\shopkeeper_app\lib\features\curation\curation_screen.dart:188:              final skuIds = shortlists[occasionTag] ?? <String>[];
docs\reviews\codex-20260428-1942-p3.md:8082:      skuIdsInOrder: (json['skuIdsInOrder'] as List<dynamic>?)
docs\reviews\codex-20260428-1942-p3.md:8102:      'skuIdsInOrder': instance.skuIdsInOrder,
docs\reviews\codex-20260428-1959-p0final.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1959-p0final.md:725:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1959-p0final.md:764:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1959-p0final.md:832:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1959-p0final.md:4806:stRepoException(CuratedShortlistRepofiniteCapcuratedShortlistsFailed to read shortlist listAllwhereisEqualToarrayContai
docs\reviews\codex-20260428-1959-p0final.md:4808:iled to list shortlists: upsertshortlistfinite-cap-exceededCuratedShortlist.skuIdsInOrder exceeds finite cap of per UX 
docs\reviews\codex-20260428-1959-p0final.md:4814:getByIdsskuIdsbyId:sync-for-iteratoriteratormoveNextwhereTypeFailed to read SKUs: SKU upserted: skuId=Failed to upsert 
docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
docs\reviews\codex-phase-5a-r4.md:1078:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5a-r4.md:1155:      // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
docs\reviews\codex-phase-5a-r4.md:1164:      //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5a-r4.md:1169:      match /curatedShortlists/{shortlistId} {
docs\reviews\codex-phase-5a-r4.md:6058:  firestore.rules:188:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-20260428-1949-final2.md:697:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1949-final2.md:771:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1949-final2.md:810:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1949-final2.md:878:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1949-final2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 297122)
docs\reviews\codex-20260428-1956-p0only.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |
docs\reviews\codex-20260428-1956-p0only.md:725:+  ├── curatedShortlists/{shortlistId}            soft-delete only
docs\reviews\codex-20260428-1956-p0only.md:764:+    CURATED_SHORTLIST }o--o{ INVENTORY_SKU : "skuIdsInOrder"
docs\reviews\codex-20260428-1956-p0only.md:832:+        array skuIdsInOrder "max 6"
docs\reviews\codex-20260428-1956-p0only.md:6623:// CuratedShortlist â€” Freezed model for /shops/{shopId}/curatedShortlists/{id}.
docs\reviews\codex-20260428-1956-p0only.md:6674:/// The `skuIdsInOrder` field is the load-bearing state â€” the shopkeeper's
docs\reviews\codex-20260428-1956-p0only.md:6699:    @Default(<String>[]) List<String> skuIdsInOrder,
docs\reviews\codex-20260428-1956-p0only.md:6718:  bool get isCurated => skuIdsInOrder.isNotEmpty;
docs\reviews\codex-20260428-1956-p0only.md:6723:  bool get atFiniteCap => skuIdsInOrder.length >= 6;
docs\reviews\codex-phase-5b-r3.md:564: 205:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:641: 282:       // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
docs\reviews\codex-phase-5b-r3.md:650: 291:       //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5b-r3.md:655: 296:       match /curatedShortlists/{shortlistId} {
docs\reviews\codex-phase-5b-r3.md:20555:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)
docs\reviews\codex-phase-5b-r3.md:21417:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)
docs\reviews\codex-phase-5b-r3.md:25015: 227:         .collection('curatedShortlists')
docs\reviews\codex-phase-5b-r3.md:25021: 233:           skuIdsInOrder: [],
docs\reviews\codex-phase-5b-r3.md:25126: 338: // than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:25144: 356: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-5b-r3.md:25151: 363:   'curatedShortlists',
docs\reviews\codex-phase-5b-r3.md:25496: 188:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:25573: 265:       // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
docs\reviews\codex-phase-5b-r3.md:25582: 274:       //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5b-r3.md:25587: 279:       match /curatedShortlists/{shortlistId} {
docs\reviews\codex-phase-5b-r3.md:25968: 188:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-phase-5b-r3.md:26045: 265:       // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
docs\reviews\codex-phase-5b-r3.md:26054: 274:       //       check on `request.resource.data.skuIdsInOrder` which is
docs\reviews\codex-phase-5b-r3.md:26059: 279:       match /curatedShortlists/{shortlistId} {
apps\customer_app\lib\routes\router.dart:128:                      .watch(curatedShortlistsPreviewProvider)
apps\customer_app\lib\routes\router.dart:174:                  ref.invalidate(curatedShortlistsPreviewProvider);
docs\reviews\codex-20260428-2016-p0final4.md:651:+| `browse/` | B1.4/B1.5 shortlists + SKU detail | `curatedShortlistsPreviewProvider`, `shortlistSkusProvider`, `skuByIdProvider` |

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/seed_flagship.ts | Select-Object -Skip 250 -First 95 | ForEach-Object -Begin {$i=251} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 490ms:
 251:         material: sku.material,
 252:         dimensions: sku.dimensions,
 253:         basePrice: sku.basePrice,
 254:         negotiableDownTo: sku.negotiableDownTo,
 255:         inStock: true,
 256:         isActive: true,
 257:         occasionTags: sku.occasionTags,
 258:         goldenHourPhotoIds: [],
 259:         fallbackPhotoUrls: sku.fallbackPhotoUrls,
 260:         voiceNoteIds: [],
 261:         createdAt: new Date(),
 262:         updatedAt: new Date(),
 263:       },
 264:       { merge: true },
 265:     );
 266:   }
 267:   console.log(`  + ${skus.length} inventory SKUs`);
 268: 
 269:   // ---- 4. Curated shortlists: 5 occasions (all steel/iron products) ----
 270:   const shortlists = [
 271:     {
 272:       id: 'shaadi',
 273:       occasion: 'shaadi',
 274:       titleDevanagari: 'à¤¶à¤¾à¤¦à¥€ à¤•à¥‡ à¤²à¤¿à¤',
 275:       titleEnglish: 'For a wedding',
 276:       heroImageUrl: 'https://images.unsplash.com/photo-1595428774223-ef52624120d2?w=800&q=80',
 277:       skuIdsInOrder: [
 278:         SKU_STEEL_PREMIUM_6DOOR,
 279:         SKU_STEEL_3DOOR_MIRROR,
 280:         SKU_STEEL_DRESSING,
 281:         SKU_GODREJ_4DOOR,
 282:       ],
 283:     },
 284:     {
 285:       id: 'naya_ghar',
 286:       occasion: 'naya_ghar',
 287:       titleDevanagari: 'à¤¨à¤ à¤˜à¤° à¤•à¥‡ à¤²à¤¿à¤',
 288:       titleEnglish: 'For the new home',
 289:       heroImageUrl: 'https://images.unsplash.com/photo-1524758631624-e2822e304c36?w=800&q=80',
 290:       skuIdsInOrder: [
 291:         SKU_GODREJ_4DOOR,
 292:         SKU_STEEL_LOCKER,
 293:         SKU_STEEL_3DOOR_MIRROR,
 294:       ],
 295:     },
 296:     {
 297:       id: 'beti_ka_ghar',
 298:       occasion: 'beti_ka_ghar',
 299:       titleDevanagari: 'à¤¬à¥‡à¤Ÿà¥€ à¤•à¤¾ à¤¨à¤¯à¤¾ à¤˜à¤°',
 300:       titleEnglish: "For daughter's new home",
 301:       heroImageUrl: 'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=800&q=80',
 302:       skuIdsInOrder: [
 303:         SKU_STEEL_PREMIUM_6DOOR,
 304:         SKU_STEEL_3DOOR_MIRROR,
 305:         SKU_STEEL_DRESSING,
 306:       ],
 307:     },
 308:     {
 309:       id: 'replacement',
 310:       occasion: 'replacement',
 311:       titleDevanagari: 'à¤ªà¥à¤°à¤¾à¤¨à¤¾ à¤¬à¤¦à¤²à¤¨à¤¾ à¤¹à¥ˆ',
 312:       titleEnglish: 'Replace the old one',
 313:       heroImageUrl: 'https://images.unsplash.com/photo-1558997519-83ea9252edf8?w=800&q=80',
 314:       skuIdsInOrder: [
 315:         SKU_BUDGET_STEEL,
 316:         SKU_GODREJ_4DOOR,
 317:         SKU_STEEL_LOCKER,
 318:       ],
 319:     },
 320:     {
 321:       id: 'budget',
 322:       occasion: 'budget',
 323:       titleDevanagari: 'à¤¬à¤œà¤Ÿ à¤®à¥‡à¤‚ à¤¬à¤¢à¤¼à¤¿à¤¯à¤¾',
 324:       titleEnglish: 'Best in budget',
 325:       heroImageUrl: 'https://images.unsplash.com/photo-1558997519-83ea9252edf8?w=800&q=80',
 326:       skuIdsInOrder: [SKU_BUDGET_STEEL, SKU_STEEL_DRESSING, SKU_STEEL_LOCKER],
 327:     },
 328:   ];
 329: 
 330:   for (const sl of shortlists) {
 331:     batch.set(
 332:       shopRef.collection('curatedShortlists').doc(sl.id),
 333:       {
 334:         shortlistId: sl.id,
 335:         shopId: SHOP_ID,
 336:         occasion: sl.occasion,
 337:         titleDevanagari: sl.titleDevanagari,
 338:         titleEnglish: sl.titleEnglish,
 339:         heroImageUrl: sl.heroImageUrl,
 340:         skuIdsInOrder: sl.skuIdsInOrder,
 341:         isActive: true,
 342:         createdAt: new Date(),
 343:         updatedAt: new Date(),
 344:       },
 345:       { merge: true },

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "const SKU" -n tools/src/seed_flagship.ts | Select-Object -First 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
71:const SKU_GODREJ_4DOOR = 'sku-godrej-4door';
72:const SKU_STEEL_3DOOR_MIRROR = 'sku-steel-3door-mirror';
73:const SKU_STEEL_LOCKER = 'sku-steel-locker';
74:const SKU_STEEL_PREMIUM_6DOOR = 'sku-steel-premium-6door';
75:const SKU_STEEL_DRESSING = 'sku-steel-dressing';
76:const SKU_BUDGET_STEEL = 'sku-budget-steel';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "skuId" -n apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart packages/lib_core/lib/src/repositories/inventory_sku_repo.dart | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 440ms:
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:2:// InventorySkuRepo — read + write access to /shops/{shopId}/inventory/{skuId}.
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:9://   - PRD B1.4 (curated shortlist → resolves skuIdsInOrder to SKUs)
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:76:  Future<InventorySku?> getById(String skuId) async {
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:78:      final snap = await _collection().doc(skuId).get();
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:83:        'skuId': skuId,
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:90:        'Failed to read SKU $skuId: ${e.message ?? e.code}',
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:97:  Stream<InventorySku?> watchById(String skuId) =>
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:98:      _collection().doc(skuId).snapshots().map((snap) {
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:103:          'skuId': skuId,
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:110:  /// skuIdsInOrder into actual SKU objects in one whereIn query (max
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:113:  /// **Read budget:** N reads where N = skuIds.length (typically ≤6).
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:120:  /// **Order preservation:** result order matches the input [skuIds] order
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:124:  Future<List<InventorySku>> getByIds(List<String> skuIds) async {
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:125:    if (skuIds.isEmpty) return const <InventorySku>[];
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:126:    if (skuIds.length > 10) {
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:137:          .where(FieldPath.documentId, whereIn: skuIds)
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:146:            'skuId': doc.id,
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:151:      return skuIds
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:173:          'skuId': doc.id,
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:192:      await _collection().doc(sku.skuId).set(<String, dynamic>{
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:196:      _log.info('SKU upserted: skuId=${sku.skuId}');
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:200:        'Failed to upsert SKU ${sku.skuId}: ${e.message ?? e.code}',
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:209:  Future<void> softDelete(String skuId) async {
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:211:      await _collection().doc(skuId).set(
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:218:      _log.info('SKU soft-deleted: skuId=$skuId');
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:222:        'Failed to soft-delete SKU $skuId: ${e.message ?? e.code}',
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart:295:              // and has a real skuId. Show guidance to save first.
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart:313:                        skuId: savedSkuId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart | Select-Object -Skip 430 -First 80 | ForEach-Object -Begin {$i=431} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}; Get-Content packages/lib_core/lib/src/repositories/inventory_sku_repo.dart | Select-Object -Skip 160 -First 40 | ForEach-Object -Begin {$i=161} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 464ms:
 431:       case SkuCategory.dressing:
 432:         return 'à¤¡à¥à¤°à¥‡à¤¸à¤¿à¤‚à¤— à¤Ÿà¥‡à¤¬à¤²';
 433:       case SkuCategory.sideCabinet:
 434:         return 'à¤¸à¤¾à¤‡à¤¡ à¤•à¥ˆà¤¬à¤¿à¤¨à¥‡à¤Ÿ';
 435:     }
 436:   }
 437: 
 438:   String _materialDisplayName(SkuMaterial m) {
 439:     switch (m) {
 440:       case SkuMaterial.steel:
 441:         return 'à¤¸à¥à¤Ÿà¥€à¤²';
 442:       case SkuMaterial.woodSheesham:
 443:         return 'à¤¶à¥€à¤¶à¤®';
 444:       case SkuMaterial.woodTeak:
 445:         return 'à¤¸à¤¾à¤—à¥Œà¤¨';
 446:       case SkuMaterial.plyLaminate:
 447:         return 'à¤ªà¥à¤²à¤¾à¤ˆ / à¤²à¥‡à¤®à¤¿à¤¨à¥‡à¤Ÿ';
 448:     }
 449:   }
 450: }
 451: 
 452: // =============================================================================
 453: // Private reusable form field widgets
 454: // =============================================================================
 455: 
 456: /// Text field styled for Devanagari input.
 457: class _DevanagariTextFormField extends StatelessWidget {
 458:   const _DevanagariTextFormField({
 459:     required this.controller,
 460:     required this.label,
 461:     this.validator,
 462:     this.maxLines = 1,
 463:   });
 464: 
 465:   final TextEditingController controller;
 466:   final String label;
 467:   final String? Function(String?)? validator;
 468:   final int maxLines;
 469: 
 470:   @override
 471:   Widget build(BuildContext context) {
 472:     return TextFormField(
 473:       controller: controller,
 474:       validator: validator,
 475:       maxLines: maxLines,
 476:       style: TextStyle(
 477:         fontFamily: YugmaFonts.devaBody,
 478:         fontSize: YugmaTypeScale.body,
 479:         color: YugmaColors.textPrimary,
 480:       ),
 481:       decoration: InputDecoration(
 482:         labelText: label,
 483:         labelStyle: TextStyle(
 484:           fontFamily: YugmaFonts.devaBody,
 485:           fontSize: YugmaTypeScale.bodySmall,
 486:           color: YugmaColors.textSecondary,
 487:         ),
 488:         enabledBorder: OutlineInputBorder(
 489:           borderRadius: BorderRadius.circular(YugmaRadius.md),
 490:           borderSide: BorderSide(color: YugmaColors.divider),
 491:         ),
 492:         focusedBorder: OutlineInputBorder(
 493:           borderRadius: BorderRadius.circular(YugmaRadius.md),
 494:           borderSide: BorderSide(color: YugmaColors.primary, width: 2),
 495:         ),
 496:         errorBorder: OutlineInputBorder(
 497:           borderRadius: BorderRadius.circular(YugmaRadius.md),
 498:           borderSide: BorderSide(color: YugmaColors.error),
 499:         ),
 500:         focusedErrorBorder: OutlineInputBorder(
 501:           borderRadius: BorderRadius.circular(YugmaRadius.md),
 502:           borderSide: BorderSide(color: YugmaColors.error, width: 2),
 503:         ),
 504:         filled: true,
 505:         fillColor: YugmaColors.surface,
 506:         contentPadding: const EdgeInsets.symmetric(
 507:           horizontal: YugmaSpacing.s4,
 508:           vertical: YugmaSpacing.s3,
 509:         ),
 510:       ),
 161:   }
 162: 
 163:   /// List all SKUs in inventory. Used by landing page to display featured
 164:   /// products. For shops with large inventories (>50), callers should add
 165:   /// pagination â€” but v1 caps at ~10 SKUs so a full fetch is fine.
 166:   Future<List<InventorySku>> listAll() async {
 167:     try {
 168:       final snap = await _collection().get();
 169:       return snap.docs.map((doc) {
 170:         final raw = doc.data();
 171:         return InventorySku.fromJson(<String, dynamic>{
 172:           ...raw,
 173:           'skuId': doc.id,
 174:           'shopId': raw['shopId'] ?? _shopIdProvider.shopId,
 175:           'createdAt': _normalizeTimestamp(raw['createdAt']),
 176:           'updatedAt': _normalizeTimestamp(raw['updatedAt']),
 177:         });
 178:       }).toList();
 179:     } on FirebaseException catch (e) {
 180:       throw InventorySkuRepoException(
 181:         e.code,
 182:         'Failed to list all SKUs: ${e.message ?? e.code}',
 183:       );
 184:     }
 185:   }
 186: 
 187:   /// Create or fully replace a SKU document. Write is operator-only at
 188:   /// the rule layer; this repo surfaces rule rejections as
 189:   /// `InventorySkuRepoException('permission-denied', ...)`.
 190:   Future<void> upsert(InventorySku sku) async {
 191:     try {
 192:       await _collection().doc(sku.skuId).set(<String, dynamic>{
 193:         ...sku.toJson(),
 194:         'updatedAt': FieldValue.serverTimestamp(),
 195:       });
 196:       _log.info('SKU upserted: skuId=${sku.skuId}');
 197:     } on FirebaseException catch (e) {
 198:       throw InventorySkuRepoException(
 199:         e.code,
 200:         'Failed to upsert SKU ${sku.skuId}: ${e.message ?? e.code}',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart | Select-Object -Skip 300 -First 85 | ForEach-Object -Begin {$i=301} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
 301:                       SnackBar(
 302:                         content: Text(
 303:                           strings.skuSaveBeforePhoto,
 304:                           style: TextStyle(fontFamily: YugmaFonts.devaBody),
 305:                         ),
 306:                       ),
 307:                     );
 308:                     return;
 309:                   }
 310:                   Navigator.of(context).push(
 311:                     MaterialPageRoute<void>(
 312:                       builder: (_) => GoldenHourCaptureScreen(
 313:                         skuId: savedSkuId,
 314:                         skuName:
 315:                             _nameDevanagariController.text.trim().isNotEmpty
 316:                                 ? _nameDevanagariController.text.trim()
 317:                                 : 'New SKU',
 318:                       ),
 319:                     ),
 320:                   );
 321:                 },
 322:                 icon: Icon(
 323:                   Icons.camera_alt_outlined,
 324:                   color: YugmaColors.accent,
 325:                 ),
 326:                 label: Text(
 327:                   strings.skuGoldenHourPhotoButton,
 328:                   style: TextStyle(
 329:                     fontFamily: YugmaFonts.devaBody,
 330:                     fontSize: YugmaTypeScale.body,
 331:                     color: YugmaColors.accent,
 332:                   ),
 333:                 ),
 334:                 style: OutlinedButton.styleFrom(
 335:                   side: BorderSide(color: YugmaColors.accent),
 336:                   padding: const EdgeInsets.symmetric(
 337:                     horizontal: YugmaSpacing.s4,
 338:                     vertical: YugmaSpacing.s3,
 339:                   ),
 340:                   shape: RoundedRectangleBorder(
 341:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 342:                   ),
 343:                   minimumSize: const Size(
 344:                     double.infinity,
 345:                     YugmaTapTargets.minDefault,
 346:                   ),
 347:                 ),
 348:               ),
 349:               const SizedBox(height: YugmaSpacing.s6),
 350: 
 351:               // â”€â”€ Save button â”€â”€
 352:               SizedBox(
 353:                 width: double.infinity,
 354:                 height: YugmaTapTargets.minDefault,
 355:                 child: ElevatedButton(
 356:                   onPressed: isSaving ? null : _onSave,
 357:                   style: ElevatedButton.styleFrom(
 358:                     backgroundColor: YugmaColors.primary,
 359:                     foregroundColor: YugmaColors.textOnPrimary,
 360:                     disabledBackgroundColor:
 361:                         YugmaColors.primary.withValues(alpha: 0.5),
 362:                     shape: RoundedRectangleBorder(
 363:                       borderRadius: BorderRadius.circular(YugmaRadius.md),
 364:                     ),
 365:                   ),
 366:                   child: isSaving
 367:                       ? SizedBox(
 368:                           height: 24,
 369:                           width: 24,
 370:                           child: CircularProgressIndicator(
 371:                             strokeWidth: 2,
 372:                             color: YugmaColors.textOnPrimary,
 373:                           ),
 374:                         )
 375:                       : Text(
 376:                           strings.skuSaveButton,
 377:                           style: TextStyle(
 378:                             fontFamily: YugmaFonts.devaBody,
 379:                             fontSize: YugmaTypeScale.bodyLarge,
 380:                             fontWeight: FontWeight.w600,
 381:                           ),
 382:                         ),
 383:                 ),
 384:               ),
 385:               const SizedBox(height: YugmaSpacing.s8),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"DateTime|millisecondsSinceEpoch|doc\\(\" -n apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
2026-05-07T20:43:40.624215Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:

 exited 1 in 545ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart | Select-Object -Skip 30 -First 105 | ForEach-Object -Begin {$i=31} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
  31:   const CreateSkuScreen({super.key});
  32: 
  33:   @override
  34:   ConsumerState<CreateSkuScreen> createState() => _CreateSkuScreenState();
  35: }
  36: 
  37: class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
  38:   final _formKey = GlobalKey<FormState>();
  39: 
  40:   // Text controllers
  41:   final _nameDevanagariController = TextEditingController();
  42:   final _nameEnglishController = TextEditingController();
  43:   final _basePriceController = TextEditingController();
  44:   final _negotiableFloorController = TextEditingController();
  45:   final _heightController = TextEditingController();
  46:   final _widthController = TextEditingController();
  47:   final _depthController = TextEditingController();
  48:   final _stockCountController = TextEditingController();
  49:   final _descriptionController = TextEditingController();
  50: 
  51:   // Dropdown values
  52:   SkuCategory _category = SkuCategory.steelAlmirah;
  53:   SkuMaterial _material = SkuMaterial.steel;
  54:   bool _inStock = true;
  55: 
  56:   @override
  57:   void dispose() {
  58:     _nameDevanagariController.dispose();
  59:     _nameEnglishController.dispose();
  60:     _basePriceController.dispose();
  61:     _negotiableFloorController.dispose();
  62:     _heightController.dispose();
  63:     _widthController.dispose();
  64:     _depthController.dispose();
  65:     _stockCountController.dispose();
  66:     _descriptionController.dispose();
  67:     super.dispose();
  68:   }
  69: 
  70:   @override
  71:   Widget build(BuildContext context) {
  72:     final strings = const AppStringsHi();
  73:     final controllerState = ref.watch(createSkuControllerProvider);
  74: 
  75:     // Listen for save success.
  76:     ref.listen<CreateSkuState>(createSkuControllerProvider, (prev, next) {
  77:       if (next.status == CreateSkuStatus.saved) {
  78:         ScaffoldMessenger.of(context).showSnackBar(
  79:           SnackBar(
  80:             content: Text(
  81:               strings.skuSavedSuccess,
  82:               style: TextStyle(
  83:                 fontFamily: YugmaFonts.devaBody,
  84:                 fontSize: YugmaTypeScale.body,
  85:               ),
  86:             ),
  87:             backgroundColor: YugmaColors.success,
  88:           ),
  89:         );
  90:         context.pop();
  91:       } else if (next.status == CreateSkuStatus.error &&
  92:           next.errorMessage != null) {
  93:         ScaffoldMessenger.of(context).showSnackBar(
  94:           SnackBar(
  95:             content: Text(
  96:               next.errorMessage!,
  97:               style: TextStyle(
  98:                 fontFamily: YugmaFonts.enBody,
  99:                 fontSize: YugmaTypeScale.body,
 100:               ),
 101:             ),
 102:             backgroundColor: YugmaColors.error,
 103:           ),
 104:         );
 105:       }
 106:     });
 107: 
 108:     final isSaving = controllerState.status == CreateSkuStatus.saving;
 109: 
 110:     return Scaffold(
 111:       backgroundColor: YugmaColors.background,
 112:       appBar: AppBar(
 113:         backgroundColor: YugmaColors.primary,
 114:         foregroundColor: YugmaColors.textOnPrimary,
 115:         title: Text(
 116:           strings.createSkuButton,
 117:           style: TextStyle(
 118:             fontFamily: YugmaFonts.devaDisplay,
 119:             fontSize: YugmaTypeScale.h3,
 120:           ),
 121:         ),
 122:       ),
 123:       body: SafeArea(
 124:         child: Form(
 125:           key: _formKey,
 126:           child: ListView(
 127:             padding: const EdgeInsets.all(YugmaSpacing.s4),
 128:             children: [
 129:               // â”€â”€ Name in Devanagari (required) â”€â”€
 130:               _DevanagariTextFormField(
 131:                 controller: _nameDevanagariController,
 132:                 label: strings.skuNameDevanagariLabel,
 133:                 validator: (v) => (v == null || v.trim().isEmpty)
 134:                     ? strings.validationRequired
 135:                     : null,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class CreateSkuController|skuId" -n apps/shopkeeper_app/lib packages/lib_core/lib/src | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:117:  /// duplicate SKU IDs in the skuIdsInOrder array. A duplicate would render
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:131:    if (shortlist.skuIdsInOrder.length > finiteCap) {
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:134:        'CuratedShortlist.skuIdsInOrder exceeds finite cap of $finiteCap '
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:135:            'per UX Spec §4.3 — got ${shortlist.skuIdsInOrder.length}',
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:138:    if (shortlist.skuIdsInOrder.toSet().length !=
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:139:        shortlist.skuIdsInOrder.length) {
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:142:        'CuratedShortlist.skuIdsInOrder contains duplicate SKU IDs — '
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:153:        'skuCount=${shortlist.skuIdsInOrder.length}',
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:165:  /// reorder. Writes the new `skuIdsInOrder` array in a single set() so
packages/lib_core/lib/src\repositories\curated_shortlist_repo.dart:194:          'skuIdsInOrder': newOrder,
packages/lib_core/lib/src\models\curated_shortlist.dart:53:/// The `skuIdsInOrder` field is the load-bearing state — the shopkeeper's
packages/lib_core/lib/src\models\curated_shortlist.dart:78:    @Default(<String>[]) List<String> skuIdsInOrder,
packages/lib_core/lib/src\models\curated_shortlist.dart:96:  bool get isCurated => skuIdsInOrder.isNotEmpty;
packages/lib_core/lib/src\models\curated_shortlist.dart:101:  bool get atFiniteCap => skuIdsInOrder.length >= 6;
packages/lib_core/lib/src\models\line_item.dart:14:    required String skuId,
apps/shopkeeper_app/lib\routes\router.dart:151:        path: '/golden-hour/:skuId',
apps/shopkeeper_app/lib\routes\router.dart:153:          final skuId = state.pathParameters['skuId'];
apps/shopkeeper_app/lib\routes\router.dart:154:          if (skuId == null) {
apps/shopkeeper_app/lib\routes\router.dart:159:            skuId: skuId,
apps/shopkeeper_app/lib\routes\router.dart:202:            path: ':skuId',
apps/shopkeeper_app/lib\routes\router.dart:204:              final skuId = state.pathParameters['skuId'];
apps/shopkeeper_app/lib\routes\router.dart:205:              if (skuId == null) {
apps/shopkeeper_app/lib\routes\router.dart:209:              return EditSkuScreen(skuId: skuId);
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:2:// InventorySkuRepo — read + write access to /shops/{shopId}/inventory/{skuId}.
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:9://   - PRD B1.4 (curated shortlist → resolves skuIdsInOrder to SKUs)
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:76:  Future<InventorySku?> getById(String skuId) async {
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:78:      final snap = await _collection().doc(skuId).get();
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:83:        'skuId': skuId,
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:90:        'Failed to read SKU $skuId: ${e.message ?? e.code}',
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:97:  Stream<InventorySku?> watchById(String skuId) =>
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:98:      _collection().doc(skuId).snapshots().map((snap) {
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:103:          'skuId': skuId,
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:110:  /// skuIdsInOrder into actual SKU objects in one whereIn query (max
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:113:  /// **Read budget:** N reads where N = skuIds.length (typically ≤6).
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:120:  /// **Order preservation:** result order matches the input [skuIds] order
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:124:  Future<List<InventorySku>> getByIds(List<String> skuIds) async {
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:125:    if (skuIds.isEmpty) return const <InventorySku>[];
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:126:    if (skuIds.length > 10) {
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:137:          .where(FieldPath.documentId, whereIn: skuIds)
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:146:            'skuId': doc.id,
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:151:      return skuIds
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:173:          'skuId': doc.id,
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:192:      await _collection().doc(sku.skuId).set(<String, dynamic>{
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:196:      _log.info('SKU upserted: skuId=${sku.skuId}');
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:200:        'Failed to upsert SKU ${sku.skuId}: ${e.message ?? e.code}',
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:209:  Future<void> softDelete(String skuId) async {
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:211:      await _collection().doc(skuId).set(
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:218:      _log.info('SKU soft-deleted: skuId=$skuId');
packages/lib_core/lib/src\repositories\inventory_sku_repo.dart:222:        'Failed to soft-delete SKU $skuId: ${e.message ?? e.code}',
packages/lib_core/lib/src\models\inventory_sku.dart:2:// InventorySku — Freezed model for /shops/{shopId}/inventory/{skuId}.
packages/lib_core/lib/src\models\inventory_sku.dart:86:    required String skuId,
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:68:  final void Function(String skuId)? onProductTap;
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:280:                      widget.onProductTap?.call(product.skuId);
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:829:                        widget.onProductTap?.call(product.skuId);
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:52:      final skuIds = List<String>.from(
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:53:        doc.data()['skuIds'] as List? ?? <String>[],
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:55:      result[doc.id] = skuIds;
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:76:              'skuId': doc.id,
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:189:              final skuIds = shortlists[occasionTag] ?? <String>[];
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:192:                skuIds: skuIds,
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:208:    required this.skuIds,
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:214:  final List<String> skuIds;
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:220:    final inShortlist = skuIds.toSet();
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:222:        allInventory.where((sku) => !inShortlist.contains(sku.skuId)).toList();
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:228:          child: skuIds.isEmpty
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:241:                  itemCount: skuIds.length,
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:243:                    final updated = List<String>.from(skuIds);
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:251:                        .where((s) => s.skuId == skuIds[i])
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:254:                      key: ValueKey(skuIds[i]),
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:265:                        final updated = List<String>.from(skuIds)..removeAt(i);
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:284:                                sku?.nameDevanagari ?? skuIds[i],
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:328:                    final updated = List<String>.from(skuIds)..add(sku.skuId);
apps/shopkeeper_app/lib\features\curation\curation_screen.dart:381:      'skuIds': updatedSkuIds,
packages/lib_core/lib/src\components\browse\shortlist_screen.dart:32:  /// Resolved SKU models for each ID in [shortlist.skuIdsInOrder].
apps/shopkeeper_app/lib\features\inventory\inventory_list_screen.dart:41:              'skuId': doc.id,
apps/shopkeeper_app/lib\features\inventory\inventory_list_screen.dart:223:                        onTap: () => context.push('/inventory/${sku.skuId}'),
apps/shopkeeper_app/lib\features\inventory\create_sku_controller.dart:5:// On save: creates doc at shops/{shopId}/inventory/{skuId}.
apps/shopkeeper_app/lib\features\inventory\create_sku_controller.dart:67:class CreateSkuController extends AutoDisposeNotifier<CreateSkuState> {
apps/shopkeeper_app/lib\features\inventory\create_sku_controller.dart:99:      final skuId = firestore
apps/shopkeeper_app/lib\features\inventory\create_sku_controller.dart:107:        skuId: skuId,
apps/shopkeeper_app/lib\features\inventory\create_sku_controller.dart:128:      _log.info('SKU created: skuId=$skuId name=$nameDevanagari');
apps/shopkeeper_app/lib\features\inventory\create_sku_controller.dart:132:        savedSkuId: skuId,
apps/shopkeeper_app/lib\features\inventory\golden_hour_capture_screen.dart:30:    required this.skuId,
apps/shopkeeper_app/lib\features\inventory\golden_hour_capture_screen.dart:34:  final String skuId;
apps/shopkeeper_app/lib\features\inventory\golden_hour_capture_screen.dart:283:        metadata: {'photoId': photoId, 'skuId': widget.skuId},
apps/shopkeeper_app/lib\features\inventory\golden_hour_capture_screen.dart:295:        'skuId': widget.skuId,
apps/shopkeeper_app/lib\features\inventory\golden_hour_capture_screen.dart:306:          .doc(widget.skuId)
apps/shopkeeper_app/lib\features\inventory\create_sku_screen.dart:295:              // and has a real skuId. Show guidance to save first.
apps/shopkeeper_app/lib\features\inventory\create_sku_screen.dart:313:                        skuId: savedSkuId,
apps/shopkeeper_app/lib\features\inventory\edit_sku_screen.dart:26:  const EditSkuScreen({super.key, required this.skuId});
apps/shopkeeper_app/lib\features\inventory\edit_sku_screen.dart:27:  final String skuId;
apps/shopkeeper_app/lib\features\inventory\edit_sku_screen.dart:53:        .doc(widget.skuId)
apps/shopkeeper_app/lib\features\inventory\edit_sku_screen.dart:104:            'skuId': widget.skuId,
apps/shopkeeper_app/lib\features\inventory\edit_sku_screen.dart:396:              attachmentRefId: sku.skuId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart | Select-Object -Skip 80 -First 40 | ForEach-Object -Begin {$i=81} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
  81:     required int depthCm,
  82:     required int basePrice,
  83:     required int negotiableDownTo,
  84:     required bool inStock,
  85:     int? stockCount,
  86:     required String description,
  87:   }) async {
  88:     state = state.copyWith(status: CreateSkuStatus.saving);
  89: 
  90:     try {
  91:       final shopIdProvider = ref.read(shopIdProviderProvider);
  92:       final firestore = FirebaseFirestore.instance;
  93:       final repo = InventorySkuRepo(
  94:         firestore: firestore,
  95:         shopIdProvider: shopIdProvider,
  96:       );
  97: 
  98:       // Generate a new document ID.
  99:       final skuId = firestore
 100:           .collection('shops')
 101:           .doc(shopIdProvider.shopId)
 102:           .collection('inventory')
 103:           .doc()
 104:           .id;
 105: 
 106:       final sku = InventorySku(
 107:         skuId: skuId,
 108:         shopId: shopIdProvider.shopId,
 109:         name: nameEnglish.isNotEmpty ? nameEnglish : nameDevanagari,
 110:         nameDevanagari: nameDevanagari,
 111:         description: description,
 112:         category: category,
 113:         material: material,
 114:         dimensions: SkuDimensions(
 115:           heightCm: heightCm,
 116:           widthCm: widthCm,
 117:           depthCm: depthCm,
 118:         ),
 119:         basePrice: basePrice,
 120:         negotiableDownTo: negotiableDownTo,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content tools/src/seed_prod_catalog.ts; for($i=220;$i -le 260;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
 220:       return { skip: true, reason: `email-shaped value in field '${path}'` };
 221:     }
 222:     if (typeof v === 'object' && v !== null) {
 223:       return { skip: true, reason: `email field '${path}' has object value â€” skipping conservatively` };
 224:     }
 225:   }
 226: 
 227:   // After key checks, recurse into nested maps.
 228:   if (v !== null && typeof v === 'object' && !Array.isArray(v)) {
 229:     for (const [nk, nv] of Object.entries(v as Record<string, unknown>)) {
 230:       const result = checkValueForPii(nk, nv, `${path}.${nk}`);
 231:       if (result.skip) return result;
 232:     }
 233:     return { skip: false, reason: '' };
 234:   }
 235:   // Recurse into arrays.
 236:   if (Array.isArray(v)) {
 237:     for (let i = 0; i < v.length; i++) {
 238:       const result = checkValueForPii(`${k}[${i}]`, v[i], `${path}[${i}]`);
 239:       if (result.skip) return result;
 240:     }
 241:     return { skip: false, reason: '' };
 242:   }
 243: 
 244:   // Below this point v is a string (primitives only â€” maps/arrays returned above).
 245:   if (typeof v !== 'string') return { skip: false, reason: '' };
 246: 
 247:   // 'uid' substring check â€” but exclude catalog/SKU field names that contain
 248:   // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
 249:   // The regex 'uid' matches 'sk*uid*' because lowercase('skuId') = 'skuid'.
 250:   const SAFE_UID_LOOKING_FIELDS = new Set([
 251:     'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
 252:   ]);
 253:   if (/uid/.test(keyLower) && k !== 'shopId' && !SAFE_UID_LOOKING_FIELDS.has(k)) {
 254:     if (isSystemValue(v)) return { skip: false, reason: '' };
 255:     if (v.length >= 20) {
 256:       return { skip: true, reason: `firebase-auth-shaped uid in field '${path}'` };
 257:     }
 258:   }
 259: 
 260:   return { skip: false, reason: '' };

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/test/join_decision_circle.test.ts | Select-Object -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:
diff --git a/functions/test/join_decision_circle.test.ts b/functions/test/join_decision_circle.test.ts
index dd5c073..42a9082 100644
--- a/functions/test/join_decision_circle.test.ts
+++ b/functions/test/join_decision_circle.test.ts
@@ -57,23 +57,60 @@ jest.mock('firebase-functions/v2', () => ({
 }));
 
 // ── Mock firebase-admin ─────────────────────────────────────────────────────
-// mockTxnGet uses a sentinel property (_isShopRef) to distinguish the shop
-// doc (which must exist) from member docs (which need not exist).
+// mockTxnGet uses sentinel properties to distinguish refs:
+//   _isShopRef            → the shop doc (must exist)
+//   _isSourceMemberRef    → existing source DC member doc (must exist for the
+//                           legacy phone-collision path to actually write)
+//   anything else         → returns { exists: false }
 const mockTxnGet = jest.fn(async (ref: any) => {
-  if (ref && ref._isShopRef) return { exists: true };
-  return { exists: false };
+  if (ref && ref._isShopRef) return { exists: true, ref };
+  if (ref && ref._isSourceMemberRef) {
+    return {
+      exists: true,
+      ref,
+      data: () => ({ uid: ref._memberUid, personas: [] }),
+    };
+  }
+  return { exists: false, ref };
 });
 const mockTxnSet = jest.fn();
+const mockTxnUpdate = jest.fn();
 const mockTxnDelete = jest.fn();
-const mockTxn = { get: mockTxnGet, set: mockTxnSet, delete: mockTxnDelete };
+const mockTxn = { get: mockTxnGet, set: mockTxnSet, update: mockTxnUpdate, delete: mockTxnDelete };
 
 const mockAuditAdd = jest.fn(async () => ({}));
 
+// Tracks every sub-collection name accessed on shopRef, in order. Used by the
+// canonical-path contract test to assert the legacy phone-collision merge
+// writes to `decision_circles` (snake_case plural — matches firestore.rules
+// and customer app), NOT the legacy `decisionCircle` ghost collection.
+const mockShopCollectionNames: string[] = [];
+
 const mockShopRef: any = {
   _isShopRef: true,
   collection: (sub: string) => {
-    if (sub === 'decisionCircle') {
-      return { doc: (_uid: string) => ({ _memberRef: true }) };
+    mockShopCollectionNames.push(sub);
+    // Accept both names so the same mock works against the buggy code (red)
+    // and the fixed code (green). The contract test below asserts which
+    // name was actually used.
+    if (sub === 'decisionCircle' || sub === 'decision_circles') {
+      // Mock doc ref used as the pre-fetched DC ref (keyed by projectId).
+      const mockDcDocRef = { _isSourceMemberRef: true, _memberUid: SOURCE_UID, _collection: sub };
+      return {
+        doc: (uid: string) => {
+          if (uid === SOURCE_UID) {
+            return mockDcDocRef;
+          }
+          return { _memberRef: true, _collection: sub };
+        },
+        // Support the pre-transaction query: where('primaryCustomerUid', '==', sourceUid).get()
+        // Returns a snapshot containing one mock DC doc owned by SOURCE_UID.
+        where: (_field: string, _op: string, _val: string) => ({
+          get: async () => ({
+            docs: [{ ref: mockDcDocRef }],
+          }),
+        }),
+      };
     }
     if (sub === 'projects' || sub === 'chatThreads') {
       // Support both the legacy where().get() path and the token path
@@ -157,6 +194,7 @@ const DEST_UID = 'uid_bob';
 
 beforeEach(() => {
   jest.clearAllMocks();
+  mockShopCollectionNames.length = 0;
 });
 
 describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () => {
@@ -253,4 +291,75 @@ describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () =>
       ).rejects.toMatchObject({ code: 'permission-denied' });
     });
   });
+
+  // ──────────────────────────────────────────────────────────────────────────
+  // A3 (drift §15.1.X / split-brain fix) — canonical-path contract
+  //
+  // Background: firestore.rules:920 matches `/decision_circles/{dcId}`
+  // (snake_case plural). draft_controller.dart, persona_toggle.dart, and the
+  // cross_tenant_integrity rules harness all use `decision_circles`. The
+  // legacy phone-collision merge path in this CF previously wrote to
+  // `decisionCircle` (camelCase singular) — a ghost collection that no rule
+  // protects and no client reads.
+  //
+  // This test pins the canonical path. If anyone reverts to `decisionCircle`,
+  // it fails immediately.
+  // ──────────────────────────────────────────────────────────────────────────
+  describe('A3 — decision_circles canonical-path contract', () => {
+    test('legacy phone collision merge writes to /shops/{shopId}/decision_circles, not /decisionCircle', async () => {
+      await capturedHandler!(
+        makeRequest(
+          { uid: SOURCE_UID, shopId: SHOP_ID },
+          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
+        ),
+      );
+
+      // Legacy path executes the DC migration block — must touch the
+      // canonical collection name.
+      expect(mockShopCollectionNames).toContain('decision_circles');
+      // Defense-in-depth: legacy ghost collection must never be referenced.
+      expect(mockShopCollectionNames).not.toContain('decisionCircle');
+
+      // The migration now uses txn.update (not txn.set/delete) — it patches
+      // primaryCustomerUid on the existing projectId-keyed DC doc rather than
+      // moving to a uid-keyed dest doc and deleting the source.
+      expect(mockTxnUpdate).toHaveBeenCalled();
+      const updateCall = mockTxnUpdate.mock.calls[0];
+      const updatedRef = updateCall[0];
+      expect(updatedRef._collection).toBe('decision_circles');
+      const updatePayload = updateCall[1];
+      expect(updatePayload.primaryCustomerUid).toBe(DEST_UID);
+    });
+
+    test('token path (wa.me join) does not touch the DC collection at all', async () => {
+      mockVerifyJoinToken.mockReturnValue({
+        ok: true,
+        payload: {
+          shopId: SHOP_ID,
+          projectId: 'p_001',
+          originalCustomerUid: SOURCE_UID,
+          expiresAt: Date.now() + 999_999,
+        },
+      });
+
+      await capturedHandler!(
+        makeRequest(
+          { uid: DEST_UID, shopId: SHOP_ID },
+          {
+            sourceUid: SOURCE_UID,
+            destUid: DEST_UID,
+            shopId: SHOP_ID,
+            joinToken: 'valid.token',
+          },
+        ),
+      );
+
+      // Token path is a participant add, not a merge — no DC doc rewrite.
+      expect(mockShopCollectionNames).not.toContain('decision_circles');
+      expect(mockShopCollectionNames).not.toContain('decisionCircle');
+      expect(mockTxnUpdate).not.toHaveBeenCalled();
+      expect(mockTxnSet).not.toHaveBeenCalled();
+      expect(mockTxnDelete).not.toHaveBeenCalled();
+    });
+  });
 });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --name-only | ForEach-Object { if(Test-Path $_ -PathType Leaf){ Select-String -Path $_ -Pattern '"'TODO|FIXME|HACK' | ForEach-Object { \""'${($_.Path)}:$($_.LineNumber):$($_.Line)" } } } | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 678ms:
:7:// Hindi string in shared invoice PDFs (TODO F021).
:8:// This is a regression net for F021 (TODO marker in order_detail_screen.dart
:49:      // pre-A2 source of empty-box PDFs (TODO F021). The loader must not
:7274:        "url": "https://github.com/sponsors/colinhacks"
:1404:| **A** | **B1.13 invoice PDF will render Hindi as empty boxes** — `customer_app/pubspec.yaml` has no `fonts:` block; subset script + runbook exist but assets aren't bundled. Call site has `TODO(F021)` substituting Helvetica/Courier. | Run `tools/generate_devanagari_subset.sh`; commit `assets/fonts/subset/*.woff2`; add `fonts:` block to customer_app pubspec; load via `rootBundle.load()` in `order_detail_screen.dart`. |
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/runbook/prod_catalog_seed.md | Select-Object -First 90 | ForEach-Object -Begin {$i=1} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
   1: # Production catalog seed â€” runbook (A6)
   2: 
   3: Routine operation: copy catalog collections (inventory, curatedShortlists,
   4: theme, golden_hour_photos metadata) from a source env
   5: (dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.
   6: 
   7: > **Why this exists.** Production catalog is empty until the product team
   8: > approves the devâ†’prod copy. This is a manually triggered, audited operation
   9: > with a sandbox dry-run preview. It is not part of any auto-deploy.
  10: >
  11: > **voiceNotes are NOT seeded** â€” voice-note docs may contain customer/project
  12: > references, attachment IDs, and optional transcripts that are not safe to
  13: > copy wholesale. Voice note references (`voiceNoteIds`, `greetingVoiceNoteId`)
  14: > are stripped from seeded inventory/theme docs. Operators must record and
  15: > upload voice notes directly in the prod environment via the Shopkeeper app.
  16: 
  17: ---
  18: 
  19: ## Trigger
  20: 
  21: Run this when **all** are true:
  22: 
  23: - Product team has approved seeding dev catalog content into prod for the
  24:   named tenant (record the approval in the PR or Slack thread used to
  25:   authorize the run).
  26: - The source env (`dev` or `staging`) for the named `shopId` has been
  27:   reviewed by Sunil-bhaiya / Sunita-ji and signed off as the catalog they
  28:   want customers to see on Day 1.
  29: - Dest env is `yugma-dukaan-prod` AND that project currently has zero docs
  30:   in `/shops/{shopId}/{inventory,curatedShortlists,theme,golden_hour_photos}`,
  31:   OR an explicit decision has been logged to overwrite existing prod docs.
  32: 
  33: Do **not** run this to "fix" an in-flight customer flow. The seed overwrites
  34: docs by ID; mid-flight customers may see partial state. For corrective
  35: patches, use a per-doc Firestore Console edit instead.
  36: 
  37: ---
  38: 
  39: ## Containment â€” dry-run first, always
  40: 
  41: Every run starts in dry-run mode. The workflow_dispatch path forces
  42: `--commit`; for a dry-run preview, use the local CLI path below.
  43: 
  44: ### Local dry-run preview (recommended before every prod run)
  45: 
  46: ```bash
  47: # Place SA keys somewhere outside the repo. Both must exist.
  48: # - sa-src.json: reader on yugma-dukaan-dev (or yugma-dukaan-staging)
  49: # - sa-dest.json: writer on yugma-dukaan-prod
  50: export GOOGLE_APPLICATION_CREDENTIALS_SRC=$HOME/.gcp/sa-dev.json
  51: export GOOGLE_APPLICATION_CREDENTIALS_DEST=$HOME/.gcp/sa-prod.json
  52: 
  53: cd tools
  54: npm install
  55: npm run seed-prod-catalog -- \
  56:   --src-env dev \
  57:   --dest-env prod \
  58:   --shop-id sunil-trading-company
  59: ```
  60: 
  61: Output goes to `/sandbox/sunil-trading-company/{collection}/...` in
  62: `yugma-dukaan-prod`. Inspect the sandbox tree in Firebase Console:
  63: 
  64: ```
  65: firestore-prod / sandbox / sunil-trading-company / inventory / sku-...
  66:                                                 / curatedShortlists / shaadi
  67:                                                 / theme / current
  68:                                                 / golden_hour_photos / gh-...
  69: ```
  70: 
  71: Verify:
  72: 
  73: - Counts in the dry-run summary match what's expected from dev.
  74: - No SKIP entries exceed the count expected from PII filtering (catalog
  75:   collections should normally have 0 skips â€” investigate if non-zero).
  76: - A spot-check of three SKU docs matches the dev source.
  77: - Theme doc colors match the locked `frontend-design-bundle` palette
  78:   (no `#FF00FF` / synthetic-shop sentinel values).
  79: 
  80: After review, **delete the sandbox tree** before the real seed:
  81: 
  82: ```bash
  83: # In Firebase Console: delete /sandbox/{shopId} (recursive).
  84: # Or via gcloud:
  85: firebase firestore:delete "sandbox/sunil-trading-company" --recursive --project yugma-dukaan-prod --yes
  86: ```
  87: 
  88: ---
  89: 
  90: ## Resolution â€” commit via workflow_dispatch

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart | Select-Object -Skip 270 -First 50 | ForEach-Object -Begin {$i=271} -Process {('"'{0,4}: {1}' -f "'$i,$_); $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:
 271:     setState(() => _uploading = true);
 272: 
 273:     final shopId = ref.read(shopIdProviderProvider).shopId;
 274:     final photoId = 'gh_${DateTime.now().millisecondsSinceEpoch}';
 275: 
 276:     try {
 277:       // AC #4: upload to Cloudinary via shared MediaStore provider
 278:       final mediaStore = ref.read(mediaStoreProvider);
 279:       await mediaStore.uploadCatalogImage(
 280:         bytes: _capturedBytes!,
 281:         shopId: shopId,
 282:         type: CatalogMediaType.goldenHour,
 283:         metadata: {'photoId': photoId, 'skuId': widget.skuId},
 284:       );
 285: 
 286:       // AC #5: create GoldenHourPhoto Firestore doc
 287:       await FirebaseFirestore.instance
 288:           .collection('shops')
 289:           .doc(shopId)
 290:           .collection('golden_hour_photos')
 291:           .doc(photoId)
 292:           .set(<String, dynamic>{
 293:         'photoId': photoId,
 294:         'shopId': shopId,
 295:         'skuId': widget.skuId,
 296:         'tier': _selectedTier,
 297:         'capturedAt': FieldValue.serverTimestamp(),
 298:         'sizeBytes': _capturedBytes!.length,
 299:       });
 300: 
 301:       // AC #6: append to SKU's goldenHourPhotoIds
 302:       await FirebaseFirestore.instance
 303:           .collection('shops')
 304:           .doc(shopId)
 305:           .collection('inventory')
 306:           .doc(widget.skuId)
 307:           .set(<String, dynamic>{
 308:         'goldenHourPhotoIds': FieldValue.arrayUnion([photoId]),
 309:         'updatedAt': FieldValue.serverTimestamp(),
 310:       }, SetOptions(merge: true));
 311: 
 312:       if (mounted) {
 313:         ScaffoldMessenger.of(context).showSnackBar(
 314:           SnackBar(content: Text('Golden Hour à¤«à¤¼à¥‹à¤Ÿà¥‹ à¤¸à¤¹à¥‡à¤œà¤¾ à¤—à¤¯à¤¾')),
 315:         );
 316:         Navigator.of(context).pop();
 317:       }
 318:     } catch (e) {
 319:       if (mounted) {
 320:         ScaffoldMessenger.of(context).showSnackBar(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content packages/lib_core/pubspec.yaml; for($i=85;$i -le 125;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 423ms:
  85: flutter:
  86:   uses-material-design: true
  87: 
  88:   # Constraint 4 (Brief v1.4 Â§8): bundled font families. Declaring `fonts:`
  89:   # in the package (rather than in each consuming app) lets both apps
  90:   # inherit the typography stack via `lib_core` dependency. Apps reference
  91:   # the families with `TextStyle(fontFamily: 'Mukta', package: 'lib_core')`
  92:   # â€” or equivalently via the YugmaFonts constants which are re-exported
  93:   # from this package.
  94:   fonts:
  95:     - family: Tiro Devanagari Hindi
  96:       fonts:
  97:         - asset: assets/fonts/subset/TiroDevanagariHindi-Regular.ttf
  98:     - family: Mukta
  99:       fonts:
 100:         - asset: assets/fonts/subset/Mukta-Regular.ttf
 101:         - asset: assets/fonts/subset/Mukta-Medium.ttf
 102:           weight: 500
 103:     - family: Fraunces
 104:       fonts:
 105:         - asset: assets/fonts/subset/Fraunces-Regular.ttf
 106:         - asset: assets/fonts/subset/Fraunces-Medium.ttf
 107:           weight: 500
 108:     - family: EB Garamond
 109:       fonts:
 110:         - asset: assets/fonts/subset/EBGaramond-Regular.ttf
 111:     - family: DM Mono
 112:       fonts:
 113:         - asset: assets/fonts/subset/DMMono-Regular.ttf
 114: 
 115:   # Full-glyph TTFs loaded by the `pdf` package via rootBundle.load() at
 116:   # invoice generation time. NOT registered as fonts: â€” raw assets only.
 117:   assets:
 118:     - assets/fonts/full/DMMono-Regular.ttf
 119:     - assets/fonts/full/Mukta-Regular.ttf
 120:     - assets/fonts/full/TiroDevanagariHindi-Regular.ttf
 121: 
 122: dependency_overrides:
 123:   # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
 124:   # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
 125:   # the Element2 API introduced in analyzer 7.x.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class YugmaFonts|YugmaFonts" -n packages/lib_core/lib/src | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 455ms:
packages/lib_core/lib/src\components\voice_note_player.dart:128:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\theme\tokens.dart:145:class YugmaFonts {
packages/lib_core/lib/src\theme\tokens.dart:146:  YugmaFonts._();
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:352:                                  fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:1209:                          fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:1221:                          fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\bharosa_landing\bharosa_landing.dart:1235:                      fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\browse\curated_shortlist_card.dart:259:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\chat\chat_bubble.dart:18://   - Font refs via YugmaFonts (rule #5)
packages/lib_core/lib/src\components\chat\chat_bubble.dart:317:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\theme\yugma_theme_extension.dart:321:        fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\chat\price_proposal_bubble.dart:20://   - Font refs via YugmaFonts (binding rule #5)
packages/lib_core/lib/src\components\browse\sku_detail_card.dart:302:              fontFamily: YugmaFonts.mono,
packages/lib_core/lib/src\components\browse\sku_detail_card.dart:314:              fontFamily: YugmaFonts.mono,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/tokens.dart | Select-Object -Skip 135 -First 25' in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:
// PRD I6.9 AC #4 (100 KB Devanagari pair + 60 KB English+mono pair).
// Subsetting script lives at `tools/generate_devanagari_subset.sh`.
//
// Line heights are DELIBERATELY GENEROUS (1.4â€“1.85Ã—). Devanagari conjuncts
// need vertical room â€” pre-mortem failure mode #9 specifically warned
// about clipping on cheap Android. Never use line-height < 1.4 for
// Devanagari text.

/// Font family names per Brief v1.4 Constraint 4.
class YugmaFonts {
  YugmaFonts._();

  // Devanagari (source-of-truth locale per ADR-008)

  /// Devanagari display font â€” characterful, designed for clarity.
  static const String devaDisplay = 'Tiro Devanagari Hindi';

  /// Devanagari body font â€” warm and highly readable.
  static const String devaBody = 'Mukta';

  // English (secondary toggle)

  /// English display font â€” variable serif with personality.
  static const String enDisplay = 'Fraunces';


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/tokens.dart | Select-Object -Skip 160 -First 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 464ms:
  /// English body font â€” classic warm pairing with Fraunces.
  static const String enBody = 'EB Garamond';

  // Universal â€” for numbers, prices, timestamps, technical UI

  /// Monospace font for numerals, prices, timestamps.
  static const String mono = 'DM Mono';
}

/// Type scale in logical pixels (sp on Android, pt on iOS).
class YugmaTypeScale {
  YugmaTypeScale._();

  // Default tier

  /// Display size â€” hero headings.
  static const double display = 32.0;

  /// H1 â€” top-level screen titles.
  static const double h1 = 26.0;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "voiceNoteIds|goldenHourPhotoIds" -n packages/lib_core/lib/src/models/inventory_sku.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 495ms:
123:    @Default(<String>[]) List<String> goldenHourPhotoIds,
132:    @Default(<String>[]) List<String> voiceNoteIds,
157:  bool get hasGoldenHourPhoto => goldenHourPhotoIds.isNotEmpty;
162:  bool get hasVoiceNote => voiceNoteIds.isNotEmpty;

codex
The production seeder can skip real curated shortlist documents with auto-generated SKU IDs, and the package font declaration does not actually cover many existing direct font usages. These issues should be fixed before considering the patch correct.

Full review comments:

- [P2] Preserve SKU field names while scanning arrays — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:238-238
  When a curatedShortlists doc contains app-generated SKU ids in `skuIds`/`skuIdsInOrder` (Firestore auto ids are 20 chars), this recursion calls `checkValueForPii` with keys like `skuIdsInOrder[0]`. That no longer matches `SAFE_UID_LOOKING_FIELDS`, so the later `/uid/` check treats the SKU id as a Firebase Auth UID and skips the whole shortlist, causing prod seeds to silently omit curated shortlists created through the app.

- [P2] Namespace package fonts at direct use sites — C:\Alok\Business Projects\Almira-Project\packages\lib_core\pubspec.yaml:88-94
  Because these fonts are declared only inside the `lib_core` package, Flutter registers them under the package namespace; existing styles that use only `fontFamily: YugmaFonts.devaBody` or similar in the apps will still fall back to platform fonts unless they also pass `package: 'lib_core'` (or the fonts are declared in each app). This leaves many screens outside the updated theme getters not using the bundled Constraint 4 fonts.
2026-05-07T20:48:24.001747Z ERROR codex_core::session: failed to record rollout items: thread 019e041e-9480-7332-b5ee-c505547802fe not found
2026-05-07T20:48:24.083715Z ERROR codex_core::session: failed to record rollout items: thread 019e041e-93ac-78f2-bc54-b9bfe32db257 not found
The production seeder can skip real curated shortlist documents with auto-generated SKU IDs, and the package font declaration does not actually cover many existing direct font usages. These issues should be fixed before considering the patch correct.

Full review comments:

- [P2] Preserve SKU field names while scanning arrays — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:238-238
  When a curatedShortlists doc contains app-generated SKU ids in `skuIds`/`skuIdsInOrder` (Firestore auto ids are 20 chars), this recursion calls `checkValueForPii` with keys like `skuIdsInOrder[0]`. That no longer matches `SAFE_UID_LOOKING_FIELDS`, so the later `/uid/` check treats the SKU id as a Firebase Auth UID and skips the whole shortlist, causing prod seeds to silently omit curated shortlists created through the app.

- [P2] Namespace package fonts at direct use sites — C:\Alok\Business Projects\Almira-Project\packages\lib_core\pubspec.yaml:88-94
  Because these fonts are declared only inside the `lib_core` package, Flutter registers them under the package namespace; existing styles that use only `fontFamily: YugmaFonts.devaBody` or similar in the apps will still fall back to platform fonts unless they also pass `package: 'lib_core'` (or the fonts are declared in each app). This leaves many screens outside the updated theme getters not using the bundled Constraint 4 fonts.
