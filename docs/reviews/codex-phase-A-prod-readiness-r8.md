OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e0369-cc6a-7171-b66d-aa6a4b10e0c1
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 393ms:
 .github/workflows/deploy-production.yml            |  23 +
 .github/workflows/marketing-ci.yml                 |  17 +
 .github/workflows/seed-prod-catalog.yml            | 124 ++++++
 .gitignore                                         |  10 +
 .../lib/features/auth/consent_repo.dart            | 150 +++++++
 .../lib/features/auth/dpdp_consent_sheet.dart      | 235 ++++++++++
 .../lib/features/orders/invoice_fonts.dart         |  75 ++++
 .../lib/features/orders/order_detail_screen.dart   |  25 +-
 .../lib/features/project/commit_controller.dart    |  22 +
 .../lib/features/project/commit_screen.dart        |  90 +++-
 apps/customer_app/pubspec.yaml                     |   7 +
 .../test/features/auth/dpdp_consent_test.dart      | 391 ++++++++++++++++
 .../features/orders/invoice_template_test.dart     | 135 ++++++
 .../test/golden/typography_smoke_test.dart         | 105 +++++
 apps/marketing_site/package-lock.json              |   4 +-
 .../public/fonts/DMMono-Regular.woff2              | Bin 0 -> 5692 bytes
 .../public/fonts/EBGaramond-Regular.woff2          | Bin 0 -> 62940 bytes
 .../public/fonts/Fraunces-Medium.woff2             | Bin 0 -> 79228 bytes
 .../public/fonts/Fraunces-Regular.woff2            | Bin 0 -> 79120 bytes
 .../marketing_site/public/fonts/Mukta-Medium.woff2 | Bin 0 -> 74448 bytes
 .../public/fonts/Mukta-Regular.woff2               | Bin 0 -> 68396 bytes
 .../public/fonts/TiroDevanagariHindi-Regular.woff2 | Bin 0 -> 73076 bytes
 apps/marketing_site/src/layouts/BaseLayout.astro   | 101 ++++-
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
 docs/legal/shopkeeper-play-store-listing-v0.2.md   | 298 +++++++++++++
 docs/runbook/disaster_recovery.md                  | 233 ++++++++++
 docs/runbook/multi_tenant_breach_response.md       |   7 +-
 docs/runbook/prod_catalog_seed.md                  | 148 +++++++
 docs/runbook/staging-setup.md                      |  89 ++++
 docs/threat-model.md                               | 328 ++++++++++++++
 firestore.rules                                    |  57 +++
 functions/required_secrets.json                    |   7 +
 functions/src/firestore_backup.ts                  | 196 +++++++++
 functions/src/index.ts                             |   2 +
 functions/src/join_decision_circle.ts              |  66 ++-
 functions/src/lib/breach_notifier.ts               | 160 +++++++
 functions/src/multi_tenant_audit.ts                | 102 ++++-
 functions/test/breach_notifier.test.ts             | 256 +++++++++++
 functions/test/firestore_backup.test.ts            | 254 +++++++++++
 functions/test/join_decision_circle.test.ts        | 123 +++++-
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
 .../lib/src/theme/yugma_theme_extension.dart       |   7 +
 packages/lib_core/pubspec.yaml                     |  34 ++
 tools/download_full_fonts.sh                       | 103 +++++
 tools/generate_devanagari_subset.sh                |  86 +++-
 tools/generate_latin_subset.sh                     | 206 +++++++++
 tools/package.json                                 |   1 +
 tools/src/cross_tenant_integrity.test.ts           | 382 ++++++++++++++++
 tools/src/seed_prod_catalog.ts                     | 489 +++++++++++++++++++++
 74 files changed, 5950 insertions(+), 114 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .github/workflows/deploy-production.yml .github/workflows/marketing-ci.yml .github/workflows/seed-prod-catalog.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 342ms:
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
index 0000000..9136602
--- /dev/null
+++ b/.github/workflows/seed-prod-catalog.yml
@@ -0,0 +1,124 @@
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
+      - name: Run seed (commit mode)
+        working-directory: tools
+        env:
+          YUGMA_ALLOW_PROD_COMMIT: '1'
+        run: |
+          npm run seed-prod-catalog -- \
+            --shop-id "${{ github.event.inputs.shop_id }}" \
+            --src-env "${{ github.event.inputs.src_env }}" \
+            --dest-env prod \
+            --commit
+
+      - name: Cleanup credentials
+        if: always()
+        run: |
+          rm -f /tmp/sa-src.json /tmp/sa-dest.json
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/project/commit_controller.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 349ms:
diff --git a/apps/customer_app/lib/features/auth/consent_repo.dart b/apps/customer_app/lib/features/auth/consent_repo.dart
new file mode 100644
index 0000000..d78991d
--- /dev/null
+++ b/apps/customer_app/lib/features/auth/consent_repo.dart
@@ -0,0 +1,150 @@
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
+    final hash = sha256.convert(utf8.encode(noticeText)).toString();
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
index 0000000..d2e9090
--- /dev/null
+++ b/apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart
@@ -0,0 +1,235 @@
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
index 933620d..edba15e 100644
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
@@ -420,22 +420,17 @@ class OrderDetailScreen extends ConsumerWidget {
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
index 102b0ee..eecf8f2 100644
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
@@ -50,6 +62,77 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+          await repo.recordConsent(
+            shopId: shopId,
+            uid: uid,
+            version: kDpdpConsentNoticeVersion,
+            noticeText: kDpdpConsentNoticeText,
+          );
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
@@ -200,12 +283,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
 succeeded in 331ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; $start=760; $end=910; for($i=$start;$i -le $end;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 363ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; for($i=1;$i -le 140;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 365ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class PhoneUpgrade|orphanedAnonymousUid|PhoneUpgradeResult|verifyOtpAndCommit" -n apps/customer_app packages functions -S' in C:\Alok\Business Projects\Almira-Project
 succeeded in 330ms:
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:23://   - Returns PhoneUpgradePath.collisionMerger with orphanedAnonymousUid set
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:253:      expect(result.orphanedAnonymousUid, isNull);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:340:      expect(result.orphanedAnonymousUid, equals(sourceUid));
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:141:class PhoneUpgradeResult {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:142:  const PhoneUpgradeResult({
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:145:    this.orphanedAnonymousUid,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:156:  final String? orphanedAnonymousUid;
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:199:  /// Returns a [PhoneUpgradeResult] with the final user and the path taken.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:247:      return PhoneUpgradeResult(
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:295:      return PhoneUpgradeResult(
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:298:        orphanedAnonymousUid: sourceUid,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:310:class PhoneUpgradeAnalyticsParams {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:317:  /// Convenience: build the params map for a given [PhoneUpgradeResult].
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:318:  static Map<String, Object> forResult(PhoneUpgradeResult result) {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:324:      if (result.orphanedAnonymousUid != null)
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:325:        'orphaned_uid': result.orphanedAnonymousUid!,
apps/customer_app\lib\features\project\commit_controller.dart:175:  Future<void> verifyOtpAndCommit(String otpCode) async {
apps/customer_app\lib\features\project\commit_controller.dart:211:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
apps/customer_app\lib\features\project\commit_controller.dart:215:      if (result.orphanedAnonymousUid != null) {
apps/customer_app\lib\features\project\commit_screen.dart:125:      // handled inside verifyOtpAndCommit() in commit_controller.dart, where
apps/customer_app\lib\features\project\commit_screen.dart:126:      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
apps/customer_app\lib\features\project\commit_screen.dart:497:                    .verifyOtpAndCommit(code);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart; for($i=160;$i -le 315;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 340ms:
 160:   /// Clean linkWithCredential. Anonymous UID is preserved.
 161:   /// SAD Â§4 Flow 1.
 162:   happyPath,
 163: 
 164:   /// credential-already-in-use collision. Existing phone-verified UID
 165:   /// signed into. Anonymous state migrated via Cloud Function. Orphan
 166:   /// marked for cleanup. SAD Â§4 Flow 4.
 167:   collisionMerger,
 168: }
 169: 
 170: /// The coordinator itself.
 171: class PhoneUpgradeCoordinator {
 172:   PhoneUpgradeCoordinator({
 173:     required AuthProvider authProvider,
 174:     required CustomerRepo customerRepo,
 175:     StateMigrationCaller? migrationCaller,
 176:   })  : _authProvider = authProvider,
 177:         _customerRepo = customerRepo,
 178:         _migrationCaller = migrationCaller ?? const NoopStateMigrationCaller();
 179: 
 180:   final AuthProvider _authProvider;
 181:   final CustomerRepo _customerRepo;
 182:   final StateMigrationCaller _migrationCaller;
 183:   static final Logger _log = Logger('PhoneUpgradeCoordinator');
 184: 
 185:   /// Upgrade the currently-signed-in anonymous user to phone-verified.
 186:   ///
 187:   /// Steps:
 188:   ///   1. Confirm the phone OTP via AuthProvider. If the current session
 189:   ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
 190:   ///      internally so the UID is preserved (SAD Â§4 Flow 1).
 191:   ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
 192:   ///      to the Customer Firestore doc per PRD I6.2 AC #3.
 193:   ///   3. On [AuthCollisionException]: run the merger logic per SAD Â§4
 194:   ///      Flow 4. AuthProviderFirebase has already resolved the collision
 195:   ///      by signing into the existing phone-verified UID via the
 196:   ///      Firebase SDK's e.credential pattern â€” the coordinator just
 197:   ///      needs to migrate state and mark cleanup.
 198:   ///
 199:   /// Returns a [PhoneUpgradeResult] with the final user and the path taken.
 200:   ///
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- packages/lib_core/pubspec.yaml packages/lib_core/lib/src/theme/yugma_theme_extension.dart apps/shopkeeper_app/pubspec.yaml apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 356ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class YugmaFonts|YugmaFonts" packages/lib_core/lib -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 341ms:
packages/lib_core/lib\src\components\voice_note_player.dart:128:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\chat\chat_bubble.dart:18://   - Font refs via YugmaFonts (rule #5)
packages/lib_core/lib\src\components\chat\chat_bubble.dart:317:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\chat\price_proposal_bubble.dart:20://   - Font refs via YugmaFonts (binding rule #5)
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:352:                                  fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1209:                          fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1221:                          fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1235:                      fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:259:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\theme\tokens.dart:145:class YugmaFonts {
packages/lib_core/lib\src\theme\tokens.dart:146:  YugmaFonts._();
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:302:              fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:314:              fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:321:        fontFamily: YugmaFonts.mono,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content packages/lib_core/lib/src/theme/tokens.dart; for($i=130;$i -le 170;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 354ms:
 130: //   - Mukta (body) â€” warmer than Noto, still highly readable
 131: //   - Fraunces (English display) â€” variable serif with personality
 132: //   - EB Garamond (English body) â€” classic warm pairing
 133: //   - DM Mono (numerals/labels) â€” for prices, timestamps, technical UI
 134: //
 135: // All five are Google Fonts, all subset-able to â‰¤160 KB total per
 136: // PRD I6.9 AC #4 (100 KB Devanagari pair + 60 KB English+mono pair).
 137: // Subsetting script lives at `tools/generate_devanagari_subset.sh`.
 138: //
 139: // Line heights are DELIBERATELY GENEROUS (1.4â€“1.85Ã—). Devanagari conjuncts
 140: // need vertical room â€” pre-mortem failure mode #9 specifically warned
 141: // about clipping on cheap Android. Never use line-height < 1.4 for
 142: // Devanagari text.
 143: 
 144: /// Font family names per Brief v1.4 Constraint 4.
 145: class YugmaFonts {
 146:   YugmaFonts._();
 147: 
 148:   // Devanagari (source-of-truth locale per ADR-008)
 149: 
 150:   /// Devanagari display font â€” characterful, designed for clarity.
 151:   static const String devaDisplay = 'Tiro Devanagari Hindi';
 152: 
 153:   /// Devanagari body font â€” warm and highly readable.
 154:   static const String devaBody = 'Mukta';
 155: 
 156:   // English (secondary toggle)
 157: 
 158:   /// English display font â€” variable serif with personality.
 159:   static const String enDisplay = 'Fraunces';
 160: 
 161:   /// English body font â€” classic warm pairing with Fraunces.
 162:   static const String enBody = 'EB Garamond';
 163: 
 164:   // Universal â€” for numbers, prices, timestamps, technical UI
 165: 
 166:   /// Monospace font for numerals, prices, timestamps.
 167:   static const String mono = 'DM Mono';
 168: }
 169: 
 170: /// Type scale in logical pixels (sp on Android, pt on iOS).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/test/golden/typography_smoke_test.dart apps/customer_app/test/features/orders/invoice_template_test.dart apps/customer_app/test/features/auth/dpdp_consent_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 345ms:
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
index 0000000..1edeb3e
--- /dev/null
+++ b/apps/customer_app/test/golden/typography_smoke_test.dart
@@ -0,0 +1,105 @@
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
+                      style: TextStyle(fontFamily: entry.key, fontSize: 18),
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
+        expect(
+          resolved,
+          isNotNull,
+          reason: '$family: TextStyle.fontFamily was null — pubspec '
+              'misconfiguration would cause Roboto fallback',
+        );
+        expect(
+          resolved,
+          isNot('Roboto'),
+          reason: '$family: resolved to Roboto — fonts: block missing in '
+              'apps/customer_app/pubspec.yaml',
+        );
+        expect(
+          resolved,
+          equals(family),
+          reason: '$family: resolved fontFamily mismatch',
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/pubspec.yaml | Select-String -Pattern "url_launcher|share_plus|pdf|path_provider|firebase" -Context 2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 385ms:

    json_annotation: ^4.9.0
  
>   # ---- Firebase (transitive via lib_core, but needed for direct use) ----
    cloud_firestore: ^5.4.4
>   firebase_remote_config: ^5.1.3
  
    # ---- UPI intent (C3.5 â€” free, no payment gateway) ----
>   url_launcher: ^6.3.1
  
    # ---- Audio playback (B1.3, B1.7, B1.10, P2.6 â€” voice notes) ----
    just_audio: ^0.9.40
>   firebase_storage: ^12.3.4
  
    # ---- Invoice sharing (B1.13) ----
>   share_plus: ^10.0.0
>   path_provider: ^2.1.5
  
    # ---- Deep linking (WS1: tenant resolver) ----



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/privacy.astro apps/marketing_site/src/pages/terms.astro apps/marketing_site/package-lock.json tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 340ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/firestore_backup.ts functions/src/index.ts functions/src/join_decision_circle.ts functions/src/lib/breach_notifier.ts functions/src/multi_tenant_audit.ts functions/required_secrets.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 337ms:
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
index 0000000..dc7ecdd
--- /dev/null
+++ b/functions/src/firestore_backup.ts
@@ -0,0 +1,196 @@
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
+      return;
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
+    try {
+      const client = new v1.FirestoreAdminClient();
+      const databaseName = client.databasePath(projectId, '(default)');
+
+      const [operation] = await client.exportDocuments({
+        name: databaseName,
+        outputUriPrefix: outputUri,
+        collectionIds: [], // empty = all collection groups
+      });
+
+      const completedAt = new Date();
+      const durationMs = completedAt.getTime() - startedMs;
+      const operationName = operation.name ?? '';
+
+      logger.info('firestoreBackup: export operation submitted', {
+        projectId,
+        outputUri,
+        operationName,
+        durationMs,
+      });
+
+      await db
+        .collection(AUDIT_COLLECTION)
+        .doc(AUDIT_DOC_ID)
+        .collection(AUDIT_HISTORY_SUBCOLLECTION)
+        .add({
+          startedAt: admin.firestore.Timestamp.fromDate(startedAt),
+          completedAt: admin.firestore.Timestamp.fromDate(completedAt),
+          durationMs,
+          outputUri,
+          operationName,
+          projectId,
+          executedByUid: SYSTEM_UID,
+        });
+    } catch (err) {
+      const failedAt = new Date();
+      const durationMs = failedAt.getTime() - startedMs;
+      const errorMessage = err instanceof Error ? err.message : String(err);
+
+      logger.error('firestoreBackup: export failed', {
+        projectId,
+        outputUri,
+        durationMs,
+        error: errorMessage,
+      });
+
+      try {
+        await db
+          .collection(AUDIT_COLLECTION)
+          .doc(AUDIT_DOC_ID)
+          .collection(AUDIT_HISTORY_SUBCOLLECTION)
+          .add({
+            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
+            failedAt: admin.firestore.Timestamp.fromDate(failedAt),
+            durationMs,
+            outputUri,
+            error: errorMessage,
+            projectId,
+            executedByUid: SYSTEM_UID,
+          });
+      } catch (writeErr) {
+        logger.error('firestoreBackup: audit write failed after export failure', {
+          error: writeErr instanceof Error ? writeErr.message : String(writeErr),
+        });
+      }
+    }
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
index 6386a69..f15b383 100644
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
@@ -167,6 +180,50 @@ export const multiTenantAudit = onSchedule(
         violationCount: violations.length,
         violations: violations.slice(0, 10),
       });
+
+      // ── A11 (drift §15.3.I): page operators on every breach ──
+      // Previous behaviour: violations only logger.error'd. Nobody was paged.
+      // Now: FCM to every operator across the affected shops + audit row at
+      // /system/breach_alerts/history/{auto}.
+      const affectedShopIds = Array.from(new Set(violations.map((v) => v.shopId)));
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
@@ -177,3 +234,38 @@ export const multiTenantAudit = onSchedule(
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
+      batch.set(
+        flagsRef,
+        {
+          killSwitchActive: true,
+          firestoreWritesBlocked: true,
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "fcmToken|fcm|push" -n functions packages apps tools | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
functions\package-lock.json:3456:        "safe-push-apply": "^1.0.0",
functions\package-lock.json:7059:        "safe-push-apply": "^1.0.0"
functions\package-lock.json:7695:    "node_modules/safe-push-apply": {
functions\package-lock.json:7697:      "resolved": "https://registry.npmjs.org/safe-push-apply/-/safe-push-apply-1.0.0.tgz",
functions\test\join_decision_circle.test.ts:92:    mockShopCollectionNames.push(sub);
functions\src\aggregate_cost_attribution.ts:103:      summaries.push({
functions\src\aggregate_cost_attribution.ts:125:      chunks.push(summaries.slice(i, i + BATCH_SIZE));
functions\test\breach_notifier.test.ts:32:// Per-shop operators map: { shopId → [{ fcmToken? }] }. Tests assign before
functions\test\breach_notifier.test.ts:35:const operatorsByShop = new Map<string, Array<{ fcmToken?: string }>>();
functions\test\breach_notifier.test.ts:112:      { fcmToken: 'tok_alpha' },
functions\test\breach_notifier.test.ts:113:      { fcmToken: 'tok_beta' },
functions\test\breach_notifier.test.ts:115:    operatorsByShop.set('shop_2', [{ fcmToken: 'tok_gamma' }]);
functions\test\breach_notifier.test.ts:162:    operatorsByShop.set('shop_1', [{ fcmToken: 'tok_alpha' }]);
functions\test\breach_notifier.test.ts:174:      { fcmToken: 'tok_shared' },
functions\test\breach_notifier.test.ts:175:      { fcmToken: 'tok_shared' },
functions\test\breach_notifier.test.ts:187:    operatorsByShop.set('shop_1', [{}]); // operator with no fcmToken field
functions\test\breach_notifier.test.ts:206:      { fcmToken: 'tok_good' },
functions\test\breach_notifier.test.ts:207:      { fcmToken: 'tok_dead' },
functions\test\breach_notifier.test.ts:229:    operatorsByShop.set('shop_ok', [{ fcmToken: 'tok_ok' }]);
functions\test\breach_notifier.test.ts:244:    operatorsByShop.set('shop_1', [{ fcmToken: 'tok' }]);
functions\src\kill_switch.ts:237:    chunks.push(shopsSnap.docs.slice(i, i + BATCH_SIZE));
apps\marketing_site\src\lib\fetch_shop_content.ts:226:          curatedPreview.push({
functions\src\join_decision_circle.ts:251:          chunks.push(projectsSnap.docs.slice(i, i + BATCH_SIZE));
functions\src\join_decision_circle.ts:339:            chunks.push(threadsSnap.docs.slice(i, i + BATCH_SIZE));
functions\src\multi_tenant_audit.ts:101:              violations.push({
functions\src\multi_tenant_audit.ts:127:            violations.push({
functions\src\multi_tenant_audit.ts:140:              violations.push({
functions\src\multi_tenant_audit.ts:250:    chunks.push(shopDocs.slice(i, i + KILL_SWITCH_BATCH_SIZE));
functions\src\media_cost_monitor.ts:104:        shopsToBlock.push(shopId);
functions\src\media_cost_monitor.ts:129:      results.push({
functions\src\media_cost_monitor.ts:144:        chunks.push(shopsToBlock.slice(i, i + CHUNK_SIZE));
tools\src\cross_tenant_integrity.test.ts:1124:            violations.push(doc.id);
functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
functions\src\shop_deactivation_sweep.ts:257:            projectChunks.push(projectsSnap.docs.slice(i, i + BATCH_SIZE));
functions\src\shop_deactivation_sweep.ts:293:            ledgerChunks.push(ledgersSnap.docs.slice(i, i + BATCH_SIZE));
functions\src\shop_deactivation_sweep.ts:346:          errors.push(`deactivating/${shopId}: ${msg}`);
functions\src\shop_deactivation_sweep.ts:352:      errors.push(`deactivating_query: ${msg}`);
functions\src\shop_deactivation_sweep.ts:421:          errors.push(`purge/${shopId}: ${msg}`);
functions\src\shop_deactivation_sweep.ts:427:      errors.push(`purge_query: ${msg}`);
functions\src\send_udhaar_reminder.ts:112:          eligibleDocs.push(ledgerDoc);
functions\src\send_udhaar_reminder.ts:118:          chunks.push(eligibleDocs.slice(i, i + BATCH_SIZE));
functions\src\send_udhaar_reminder.ts:151:                successfulLedgerRefs.push(ledgerDoc.ref);
functions\src\send_udhaar_reminder.ts:152:              } catch (fcmErr) {
functions\src\send_udhaar_reminder.ts:157:                    fcmErr instanceof Error
functions\src\send_udhaar_reminder.ts:158:                      ? fcmErr.message
functions\src\send_udhaar_reminder.ts:159:                      : String(fcmErr),
functions\src\send_udhaar_reminder.ts:185:        errors.push(`${shopId}: ${msg}`);
functions\src\phone_auth_quota_monitor.ts:81:        criticalShops.push(shopId);
functions\src\phone_auth_quota_monitor.ts:90:        warningShops.push(shopId);
functions\src\phone_auth_quota_monitor.ts:99:      results.push({ shopId, smsCount, usagePercent, action });
functions\src\phone_auth_quota_monitor.ts:155:    chunks.push(shopIds.slice(i, i + BATCH_SIZE));
apps\customer_app\lib\routes\router.dart:144:                  onFaqTap: () => context.push('/deactivation-faq'),
apps\customer_app\lib\routes\router.dart:157:                  context.push('/shortlist/$occasionTag');
apps\customer_app\lib\routes\router.dart:180:                onMyListTap: () => context.push('/draft'),
apps\customer_app\lib\routes\router.dart:181:                onOrdersTap: () => context.push('/orders'),
apps\customer_app\lib\routes\router.dart:182:                onUdhaarTap: () => context.push('/udhaar'),
apps\customer_app\lib\routes\router.dart:185:                onDeactivationFaqTap: () => context.push('/deactivation-faq'),
apps\customer_app\lib\routes\router.dart:191:                onProductTap: (skuId) => context.push('/sku/$skuId'),
apps\customer_app\lib\routes\router.dart:293:                      context.push('/project/$projectId/chat');
apps\customer_app\lib\routes\router.dart:302:                      context.push('/project/$projectId/commit');
apps\customer_app\lib\routes\router.dart:509:                        context.push('/sku/${sku.skuId}');
apps\customer_app\lib\routes\router.dart:576:                              context.push('/draft');
apps\customer_app\lib\routes\router.dart:586:                              context.push('/project/$projectId/chat');
apps\customer_app\lib\routes\router.dart:592:                                context.push('/draft');
functions\src\lib\breach_notifier.ts:6:// a bilingual (per FCM convention) push to every operator across the
functions\src\lib\breach_notifier.ts:49:/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
functions\src\lib\breach_notifier.ts:65:        const t = opDoc.data().fcmToken;
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:177:      onTap: () => context.push('/udhaar/${ledger.ledgerId}'),
apps\customer_app\lib\features\project\commit_screen.dart:675:                  context.push('/project/${widget.projectId}/payment');
apps\customer_app\lib\features\orders\order_list_screen.dart:139:      onTap: () => context.push('/orders/${project.projectId}'),
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:145:          onTap: () => context.push('/greeting'),
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:195:          onTap: () => context.push('/deactivate'),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:505:            onTap: () => context.push('/orders/$projectId/chat'),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:542:            onPressed: () => context.push('/orders/$projectId/chat'),
apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:186:                        context.push(
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:11://   #7: NO push notifications
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:207:      onTap: () => context.push('/inventory'),
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:262:      onTap: () => context.push('/orders'),
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:315:      onTap: () => context.push('/curation'),
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:359:      onTap: () => context.push('/settings'),
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:403:      onTap: () => context.push('/dashboard'),
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:459:      onTap: () => context.push('/udhaar'),
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:556:      onTap: () => context.push('/presence'),
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:310:                  Navigator.of(context).push(
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:147:                  onTap: () => context.push('/orders'),
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:157:                  onTap: () => context.push('/orders'),
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:170:                  onTap: () => context.push('/orders'),
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:180:                  onTap: () => context.push('/udhaar'),
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:96:        onPressed: () => context.push('/inventory/create'),
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:223:                        onTap: () => context.push('/inventory/${sku.skuId}'),
packages\lib_core\lib\src\models\curated_shortlist.dart:7:// SKUs (max 6 per occasion per UX Spec §4.3 pushback) for each of six
packages\lib_core\lib\src\locale\strings_base.dart:388:  /// Udhaar reminder push notification body with parameter.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content functions/src/shop_deactivation_sweep.ts; for($i=120;$i -le 170;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 355ms:
 120:     // When openOnly=true, skip ledgers that are closed. An open ledger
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content functions/src/multi_tenant_audit.ts; for($i=1;$i -le 180;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 363ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/tsconfig.json; Get-Content functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 347ms:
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
 succeeded in 1568ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/seed_prod_catalog.ts tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 348ms:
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
diff --git a/tools/src/seed_prod_catalog.ts b/tools/src/seed_prod_catalog.ts
new file mode 100644
index 0000000..885754d
--- /dev/null
+++ b/tools/src/seed_prod_catalog.ts
@@ -0,0 +1,489 @@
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
+const VOICE_NOTE_REF_FIELDS = new Set([
+  'voiceNoteIds',
+  'greetingVoiceNoteId',
+  'greetingVoiceNote',
+]);
+
+function checkValueForPii(k: string, v: unknown, path: string): SkipDecision {
+  // Recurse into nested maps.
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
+  // Check forbidden key names — catches numeric PII (stored as number) too.
+  if (FORBIDDEN_FIELD_NAMES.has(k)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    return { skip: true, reason: `forbidden field '${path}' carries non-system value` };
+  }
+
+  if (typeof v !== 'string') return { skip: false, reason: '' };
+  const keyLower = k.toLowerCase();
+
+  if (/phone/.test(keyLower)) {
+    if (isSystemValue(v)) return { skip: false, reason: '' };
+    if (/^\+?\d{6,}$/.test(v)) {
+      return { skip: true, reason: `phone-shaped value in field '${path}'` };
+    }
+  }
+
+  if (/email/.test(keyLower)) {
+    if (isSystemValue(v)) return { skip: false, reason: '' };
+    if (v.includes('@')) {
+      return { skip: true, reason: `email-shaped value in field '${path}'` };
+    }
+  }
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
+// Strip voice-note reference fields from a doc before writing to prod.
+// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
+function stripVoiceNoteRefs(data: Record<string, unknown>): Record<string, unknown> {
+  const out: Record<string, unknown> = {};
+  for (const [k, v] of Object.entries(data)) {
+    if (!VOICE_NOTE_REF_FIELDS.has(k)) out[k] = v;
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/node_modules/firebase-admin/lib/app/credential-factory.d.ts -Pattern "function cert|cert" -Context 2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 377ms:

  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:62: * const serviceAccount = 
require("path/to/serviceAccountKey.json");
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:63: * initializeApp({
> tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:64: *   credential: cert(serviceAccount),
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:65: *   databaseURL: 
"https://<DATABASE_NAME>.firebaseio.com"
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:66: * });
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:71: * // Providing a service account object inline
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:72: * initializeApp({
> tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:73: *   credential: cert({
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:74: *     projectId: "<PROJECT_ID>",
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:75: *     clientEmail: 
"foo@<PROJECT_ID>.iam.gserviceaccount.com",
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:88: *   provided service account that can be used 
to initialize an app.
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:89: */
> tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:90:export declare function 
cert(serviceAccountPathOrObject: string | ServiceAccount, httpAgent?: Agent): Credential;
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:91:/**
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:92: * Returns a credential created from the 
provided refresh token that grants



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"collection\\('theme'|collection\\(\"theme\"|theme\" tools/src apps packages functions -n | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:11:02.714350Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
tools/src\seed_synthetic_shop_0.ts:137:  const shopRef = db.collection('shops').doc(shop.shopId);
tools/src\seed_synthetic_shop_0.ts:151:  batch.set(shopRef.collection('theme').doc('current'), {
tools/src\seed_synthetic_shop_0.ts:164:  batch.set(db.collection('operators').doc(shop.ownerUid), {
tools/src\seed_synthetic_shop_0.ts:175:  batch.set(shopRef.collection('customers').doc('cust-1'), {
tools/src\seed_synthetic_shop_0.ts:187:  batch.set(shopRef.collection('projects').doc('proj-1'), {
tools/src\seed_synthetic_shop_0.ts:202:  batch.set(shopRef.collection('inventory').doc('sku-1'), {
tools/src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
tools/src\seed_synthetic_shop_0.ts:223:  batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
tools/src\seed_synthetic_shop_0.ts:233:    shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
tools/src\seed_synthetic_shop_0.ts:245:  batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
tools/src\seed_synthetic_shop_0.ts:257:  batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
tools/src\seed_synthetic_shop_0.ts:271:  batch.set(shopRef.collection('customer_memory').doc('mem-1'), {
tools/src\seed_synthetic_shop_0.ts:280:  batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
tools/src\seed_synthetic_shop_0.ts:289:  batch.set(shopRef.collection('featureFlags').doc('active'), {
tools/src\seed_synthetic_shop_0.ts:302:  batch.set(shopRef.collection('feedback').doc('fb-seed-customer-nps'), {
tools/src\seed_synthetic_shop_0.ts:312:  batch.set(shopRef.collection('feedback').doc('fb-seed-shopkeeper-burnout'), {
tools/src\seed_prod_catalog.ts:323:    .collection('shops')
tools/src\seed_prod_catalog.ts:325:    .collection(collectionName)
tools/src\seed_prod_catalog.ts:353:      .collection(collectionName)
tools/src\seed_prod_catalog.ts:461:      .collection('system')
tools/src\seed_prod_catalog.ts:463:      .collection('runs')
tools/src\seed_flagship.ts:68:const shopRef = db.collection('shops').doc(SHOP_ID);
tools/src\seed_flagship.ts:100:    shopRef.collection('theme').doc('current'),
tools/src\seed_flagship.ts:243:      shopRef.collection('inventory').doc(sku.skuId),
tools/src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
tools/src\re-provision-operator.ts:46:    .collection('shops')
tools/src\re-provision-operator.ts:48:    .collection('operators')
tools/src\lib\seed_shop_doc.ts:30:  const shopRef = db.collection('shops').doc(params.shopId);
functions\src\update_message_preview.ts:133:  const shopRef = db.collection('shops').doc(shopId);
functions\src\update_message_preview.ts:135:  const projectRef = shopRef.collection('projects').doc(threadId);
functions\src\update_message_preview.ts:136:  const threadRef = shopRef.collection('chatThreads').doc(threadId);
tools/src\cross_tenant_storage.test.ts:82:      await db.collection('shops').doc(shopId).set({
tools/src\cross_tenant_storage.test.ts:113:    await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
functions\src\trigger_marketing_rebuild.ts:89:      .collection(REBUILD_STATUS_COLLECTION)
functions\src\shop_deactivation_sweep.ts:113:    .collection('shops')
functions\src\shop_deactivation_sweep.ts:115:    .collection('udhaarLedger')
functions\src\shop_deactivation_sweep.ts:144:    .collection('shops')
functions\src\shop_deactivation_sweep.ts:146:    .collection('operators')
functions\src\shop_deactivation_sweep.ts:219:        .collection('shops')
functions\src\shop_deactivation_sweep.ts:249:            .collection('shops')
functions\src\shop_deactivation_sweep.ts:251:            .collection('projects')
functions\src\shop_deactivation_sweep.ts:285:            .collection('shops')
functions\src\shop_deactivation_sweep.ts:287:            .collection('udhaarLedger')
functions\src\shop_deactivation_sweep.ts:358:        .collection('shops')
functions\src\shop_deactivation_sweep.ts:433:        .collection(AUDIT_COLLECTION)
functions\src\shop_deactivation_sweep.ts:435:        .collection(AUDIT_HISTORY_SUBCOLLECTION)
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:261:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:263:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:306:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:308:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:321:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:325:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:358:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:360:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:377:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:379:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:406:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:408:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:421:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:423:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:449:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:451:          .collection('customers')
functions\src\send_udhaar_reminder.ts:53:    const shopsSnap = await db.collection('shops').get();
functions\src\send_udhaar_reminder.ts:71:          .collection('shops')
functions\src\send_udhaar_reminder.ts:73:          .collection('udhaarLedger')
functions\src\send_udhaar_reminder.ts:192:        .collection(AUDIT_COLLECTION)
functions\src\send_udhaar_reminder.ts:194:        .collection(AUDIT_HISTORY_SUBCOLLECTION)
packages\lib_core\test\repositories\sprint3_repos_test.dart:83:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:85:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:135:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:137:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:225:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:227:          .collection('inventory')
packages\lib_core\test\repositories\sprint3_repos_test.dart:404:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
tools/src\cross_tenant_integrity.test.ts:67:      await db.collection('shops').doc(shopId).set({
tools/src\cross_tenant_integrity.test.ts:76:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:78:        .collection('theme')
tools/src\cross_tenant_integrity.test.ts:83:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:85:        .collection('udhaarLedger')
tools/src\cross_tenant_integrity.test.ts:100:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:102:        .collection('feedback')
tools/src\cross_tenant_integrity.test.ts:114:      await db.collection('operators').doc(`op-${shopId}-owner`).set({
tools/src\cross_tenant_integrity.test.ts:126:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:128:        .collection('chatThreads')
tools/src\cross_tenant_integrity.test.ts:145:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools/src\cross_tenant_integrity.test.ts:160:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:162:        .collection('projects')
tools/src\cross_tenant_integrity.test.ts:177:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:179:        .collection('customers')
tools/src\cross_tenant_integrity.test.ts:190:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:192:        .collection('customer_memory')
tools/src\cross_tenant_integrity.test.ts:202:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:204:        .collection('inventory')
tools/src\cross_tenant_integrity.test.ts:215:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:217:        .collection('voiceNotes')
tools/src\cross_tenant_integrity.test.ts:228:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
tools/src\cross_tenant_integrity.test.ts:242:        .collection('shops')
rg: theme|theme: The filename, directory name, or volume label syntax is incorrect. (os error 123)

 exited 1 in 392ms:
tools/src\seed_synthetic_shop_0.ts:137:  const shopRef = db.collection('shops').doc(shop.shopId);
tools/src\seed_synthetic_shop_0.ts:151:  batch.set(shopRef.collection('theme').doc('current'), {
tools/src\seed_synthetic_shop_0.ts:164:  batch.set(db.collection('operators').doc(shop.ownerUid), {
tools/src\seed_synthetic_shop_0.ts:175:  batch.set(shopRef.collection('customers').doc('cust-1'), {
tools/src\seed_synthetic_shop_0.ts:187:  batch.set(shopRef.collection('projects').doc('proj-1'), {
tools/src\seed_synthetic_shop_0.ts:202:  batch.set(shopRef.collection('inventory').doc('sku-1'), {
tools/src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
tools/src\seed_synthetic_shop_0.ts:223:  batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
tools/src\seed_synthetic_shop_0.ts:233:    shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
tools/src\seed_synthetic_shop_0.ts:245:  batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
tools/src\seed_synthetic_shop_0.ts:257:  batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
tools/src\seed_synthetic_shop_0.ts:271:  batch.set(shopRef.collection('customer_memory').doc('mem-1'), {
tools/src\seed_synthetic_shop_0.ts:280:  batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
tools/src\seed_synthetic_shop_0.ts:289:  batch.set(shopRef.collection('featureFlags').doc('active'), {
tools/src\seed_synthetic_shop_0.ts:302:  batch.set(shopRef.collection('feedback').doc('fb-seed-customer-nps'), {
tools/src\seed_synthetic_shop_0.ts:312:  batch.set(shopRef.collection('feedback').doc('fb-seed-shopkeeper-burnout'), {
tools/src\seed_prod_catalog.ts:323:    .collection('shops')
tools/src\seed_prod_catalog.ts:325:    .collection(collectionName)
tools/src\seed_prod_catalog.ts:353:      .collection(collectionName)
tools/src\seed_prod_catalog.ts:461:      .collection('system')
tools/src\seed_prod_catalog.ts:463:      .collection('runs')
tools/src\seed_flagship.ts:68:const shopRef = db.collection('shops').doc(SHOP_ID);
tools/src\seed_flagship.ts:100:    shopRef.collection('theme').doc('current'),
tools/src\seed_flagship.ts:243:      shopRef.collection('inventory').doc(sku.skuId),
tools/src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
tools/src\re-provision-operator.ts:46:    .collection('shops')
tools/src\re-provision-operator.ts:48:    .collection('operators')
tools/src\lib\seed_shop_doc.ts:30:  const shopRef = db.collection('shops').doc(params.shopId);
functions\src\update_message_preview.ts:133:  const shopRef = db.collection('shops').doc(shopId);
functions\src\update_message_preview.ts:135:  const projectRef = shopRef.collection('projects').doc(threadId);
functions\src\update_message_preview.ts:136:  const threadRef = shopRef.collection('chatThreads').doc(threadId);
tools/src\cross_tenant_storage.test.ts:82:      await db.collection('shops').doc(shopId).set({
tools/src\cross_tenant_storage.test.ts:113:    await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
functions\src\trigger_marketing_rebuild.ts:89:      .collection(REBUILD_STATUS_COLLECTION)
functions\src\shop_deactivation_sweep.ts:113:    .collection('shops')
functions\src\shop_deactivation_sweep.ts:115:    .collection('udhaarLedger')
functions\src\shop_deactivation_sweep.ts:144:    .collection('shops')
functions\src\shop_deactivation_sweep.ts:146:    .collection('operators')
functions\src\shop_deactivation_sweep.ts:219:        .collection('shops')
functions\src\shop_deactivation_sweep.ts:249:            .collection('shops')
functions\src\shop_deactivation_sweep.ts:251:            .collection('projects')
functions\src\shop_deactivation_sweep.ts:285:            .collection('shops')
functions\src\shop_deactivation_sweep.ts:287:            .collection('udhaarLedger')
functions\src\shop_deactivation_sweep.ts:358:        .collection('shops')
functions\src\shop_deactivation_sweep.ts:433:        .collection(AUDIT_COLLECTION)
functions\src\shop_deactivation_sweep.ts:435:        .collection(AUDIT_HISTORY_SUBCOLLECTION)
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:261:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:263:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:306:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:308:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:321:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:325:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:358:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:360:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:377:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:379:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:406:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:408:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:421:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:423:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:449:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:451:          .collection('customers')
functions\src\send_udhaar_reminder.ts:53:    const shopsSnap = await db.collection('shops').get();
functions\src\send_udhaar_reminder.ts:71:          .collection('shops')
functions\src\send_udhaar_reminder.ts:73:          .collection('udhaarLedger')
functions\src\send_udhaar_reminder.ts:192:        .collection(AUDIT_COLLECTION)
functions\src\send_udhaar_reminder.ts:194:        .collection(AUDIT_HISTORY_SUBCOLLECTION)
packages\lib_core\test\repositories\sprint3_repos_test.dart:83:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:85:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:135:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:137:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:225:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:227:          .collection('inventory')
packages\lib_core\test\repositories\sprint3_repos_test.dart:404:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
tools/src\cross_tenant_integrity.test.ts:67:      await db.collection('shops').doc(shopId).set({
tools/src\cross_tenant_integrity.test.ts:76:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:78:        .collection('theme')
tools/src\cross_tenant_integrity.test.ts:83:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:85:        .collection('udhaarLedger')
tools/src\cross_tenant_integrity.test.ts:100:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:102:        .collection('feedback')
tools/src\cross_tenant_integrity.test.ts:114:      await db.collection('operators').doc(`op-${shopId}-owner`).set({
tools/src\cross_tenant_integrity.test.ts:126:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:128:        .collection('chatThreads')
tools/src\cross_tenant_integrity.test.ts:145:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools/src\cross_tenant_integrity.test.ts:160:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:162:        .collection('projects')
tools/src\cross_tenant_integrity.test.ts:177:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:179:        .collection('customers')
tools/src\cross_tenant_integrity.test.ts:190:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:192:        .collection('customer_memory')
tools/src\cross_tenant_integrity.test.ts:202:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:204:        .collection('inventory')
tools/src\cross_tenant_integrity.test.ts:215:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:217:        .collection('voiceNotes')
tools/src\cross_tenant_integrity.test.ts:228:        .collection('shops')
tools/src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
tools/src\cross_tenant_integrity.test.ts:242:        .collection('shops')
rg: theme|theme: The filename, directory name, or volume label syntax is incorrect. (os error 123)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content tools/src/seed_flagship.ts; for($i=80;$i -le 120;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content tools/src/seed_synthetic_shop_0.ts; for($i=145;$i -le 165;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 357ms:
  80: // -----------------------------------------------------------------------------
  81: 
  82: async function seedFlagship(): Promise<void> {
  83:   console.log(`[seed:flagship] Seeding ${SHOP_ID}...`);
  84: 
  85:   const batch = db.batch();
  86: 
  87:   // ---- 1. Shop doc ----
  88:   seedShopDoc(batch, db, {
  89:     shopId: SHOP_ID,
  90:     brandName: 'Sunil Trading Company',
  91:     brandNameDevanagari: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
  92:     ownerUid: '', // no operator linked in customer-only context
  93:     market: 'Harringtonganj, Ayodhya',
  94:     activeFromDay: new Date('2003-01-01'),
  95:   });
  96:   console.log('  + shop doc');
  97: 
  98:   // ---- 2. Theme doc (matches ShopThemeTokens.sunilTradingCompanyDefault) ----
  99:   batch.set(
 100:     shopRef.collection('theme').doc('current'),
 101:     {
 102:       shopId: SHOP_ID,
 103:       brandName: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
 104:       brandNameEnglish: 'Sunil Trading Company',
 105:       ownerName: 'à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾',
 106:       taglineDevanagari: 'à¤ªà¥€à¤¢à¤¼à¤¿à¤¯à¥‹à¤‚ à¤•à¤¾ à¤­à¤°à¥‹à¤¸à¤¾, à¤†à¤œ à¤­à¥€',
 107:       taglineEnglish: 'Generations of trust, even today',
 108:       primaryColorHex: '#6B3410',
 109:       primaryDeepColorHex: '#4A2308',
 110:       secondaryColorHex: '#8B4513',
 111:       accentColorHex: '#B8860B',
 112:       accentGlowColorHex: '#D4A547',
 113:       commitColorHex: '#7B1F1F',
 114:       backgroundColorHex: '#FAF3E7',
 115:       surfaceColorHex: '#FFFAF0',
 116:       textPrimaryColorHex: '#1F1611',
 117:       textOnPrimaryColorHex: '#FAF3E7',
 118:       fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
 119:       fontFamilyDevanagariBody: 'Mukta',
 120:       fontFamilyEnglishDisplay: 'Fraunces',
 145:     ownerUid: shop.ownerUid,
 146:     market: 'Synthetic Market, Test City',
 147:     activeFromDay: new Date(),
 148:   });
 149: 
 150:   // 3. /shops/{shopId}/theme/current
 151:   batch.set(shopRef.collection('theme').doc('current'), {
 152:     shopId: shop.shopId,
 153:     primaryColor: shop.uglyColors ? '#FF00FF' : '#6B3410',
 154:     secondaryColor: shop.uglyColors ? '#00FFFF' : '#B8860B',
 155:     accentColor: shop.uglyColors ? '#FFFF00' : '#7B1F1F',
 156:     backgroundColor: shop.uglyColors ? '#000000' : '#FAF3E7',
 157:     textColor: shop.uglyColors ? '#FFFFFF' : '#2C1810',
 158:     fontFamilyDevanagari: 'Tiro Devanagari Hindi',
 159:     fontFamilyEnglish: 'Fraunces',
 160:     version: 1,
 161:   });
 162: 
 163:   // 4. /operators/{uid}
 164:   batch.set(db.collection('operators').doc(shop.ownerUid), {
 165:     uid: shop.ownerUid,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1544ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content functions/src/join_decision_circle.ts; for($i=1;$i -le 430;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 391ms:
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
 398: 
 399: 
 400: 
 401: 
 402: 
 403: 
 404: 
 405: 
 406: 
 407: 
 408: 
 409: 
 410: 
 411: 
 412: 
 413: 
 414: 
 415: 
 416: 
 417: 
 418: 
 419: 
 420: 
 421: 
 422: 
 423: 
 424: 
 425: 
 426: 
 427: 
 428: 
 429: 
 430: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "decision_circles|DecisionCircle|primaryCustomerUid" -n packages apps functions tools | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 374ms:
tools\src\cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:350:  'decision_circles',
tools\src\cross_tenant_integrity.test.ts:970:  // WS5.2 — decision_circles cross-tenant isolation (PR gate for shop #2)
tools\src\cross_tenant_integrity.test.ts:975:  describe('WS5.2 — decision_circles cross-tenant isolation', () => {
tools\src\cross_tenant_integrity.test.ts:976:    test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
tools\src\cross_tenant_integrity.test.ts:982:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:987:    test('shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)', async () => {
tools\src\cross_tenant_integrity.test.ts:993:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1004:    // customer app, this harness — uses /shops/{shopId}/decision_circles.
tools\src\cross_tenant_integrity.test.ts:1009:    //   1. The canonical `decision_circles` path is rules-enforced.
tools\src\cross_tenant_integrity.test.ts:1014:    //   3. Cross-tenant: shop_2 cannot read shop_1's decision_circles
tools\src\cross_tenant_integrity.test.ts:1043:    test('shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)', async () => {
tools\src\cross_tenant_integrity.test.ts:1049:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1349:      // /projects, /chatThreads, /decision_circles.
tools\src\cross_tenant_integrity.test.ts:1792:  describe('Phase 1 — decision_circles: cross-tenant create + field allowlist', () => {
tools\src\cross_tenant_integrity.test.ts:1795:      // be able to pollute shop_0's decision_circles namespace.
tools\src\cross_tenant_integrity.test.ts:1798:        db.collection('shops').doc('shop_0').collection('decision_circles').add({
tools\src\cross_tenant_integrity.test.ts:1811:      // primaryCustomerUid / participants / createdAt — exactly 5 fields,
tools\src\cross_tenant_integrity.test.ts:1833:        db.doc('shops/shop_1/decision_circles/dc-greenpath').set({
tools\src\cross_tenant_integrity.test.ts:1836:          primaryCustomerUid: uid,
tools\src\cross_tenant_integrity.test.ts:1860:        db.doc('shops/shop_1/decision_circles/proj-1').set({
tools\src\cross_tenant_integrity.test.ts:1863:          primaryCustomerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1889:        db.doc('shops/shop_1/decision_circles/proj-2').set({
tools\src\cross_tenant_integrity.test.ts:1892:          primaryCustomerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1917:        db.doc('shops/shop_1/decision_circles/proj-3').set({
tools\src\cross_tenant_integrity.test.ts:1920:          primaryCustomerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1945:        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
tools\src\cross_tenant_integrity.test.ts:1948:          primaryCustomerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:1955:    test('Phase 5C r3 — DC body primaryCustomerUid != caller denied', async () => {
tools\src\cross_tenant_integrity.test.ts:1973:        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
tools\src\cross_tenant_integrity.test.ts:1976:          primaryCustomerUid: 'mallory', // body claims a different primary
tools\src\cross_tenant_integrity.test.ts:2001:        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
tools\src\cross_tenant_integrity.test.ts:2004:          primaryCustomerUid: 'alice',
tools\src\cross_tenant_integrity.test.ts:2021:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2033:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2046:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2077:          .doc('shops/shop_1/decision_circles/dc-r2-read')
tools\src\cross_tenant_integrity.test.ts:2081:            primaryCustomerUid: 'returning-customer',
tools\src\cross_tenant_integrity.test.ts:2091:        db.doc('shops/shop_1/decision_circles/dc-r2-read').get(),
tools\src\cross_tenant_integrity.test.ts:2109:          .doc('shops/shop_1/decision_circles/dc-r2-upd')
tools\src\cross_tenant_integrity.test.ts:2113:            primaryCustomerUid: 'returning-customer',
tools\src\cross_tenant_integrity.test.ts:2123:        db.doc('shops/shop_1/decision_circles/dc-r2-upd').update({
tools\src\cross_tenant_integrity.test.ts:2130:    test('Phase 5C r2 (Codex r6 #1) — no-claim customer cannot read DC owned by different primaryCustomerUid', async () => {
tools\src\cross_tenant_integrity.test.ts:2144:          .doc('shops/shop_1/decision_circles/dc-r2-other')
tools\src\cross_tenant_integrity.test.ts:2148:            primaryCustomerUid: 'bob', // owned by bob
tools\src\cross_tenant_integrity.test.ts:2158:      // isShopMember nor primaryCustomerUid match holds).
tools\src\cross_tenant_integrity.test.ts:2160:        db.doc('shops/shop_1/decision_circles/dc-r2-other').get(),
functions\src\lib\hmac_join_token.ts:5:// permission to call `joinDecisionCircle` for a specific shop/project on
functions\test\join_decision_circle.test.ts:4:// Validates that joinDecisionCircle accepts calls without a joinToken via the
functions\test\join_decision_circle.test.ts:85:// writes to `decision_circles` (snake_case plural — matches firestore.rules
functions\test\join_decision_circle.test.ts:96:    if (sub === 'decisionCircle' || sub === 'decision_circles') {
functions\test\join_decision_circle.test.ts:106:        // Support the pre-transaction query: where('primaryCustomerUid', '==', sourceUid).get()
functions\test\join_decision_circle.test.ts:200:describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () => {
functions\test\join_decision_circle.test.ts:298:  // Background: firestore.rules:920 matches `/decision_circles/{dcId}`
functions\test\join_decision_circle.test.ts:300:  // cross_tenant_integrity rules harness all use `decision_circles`. The
functions\test\join_decision_circle.test.ts:308:  describe('A3 — decision_circles canonical-path contract', () => {
functions\test\join_decision_circle.test.ts:309:    test('legacy phone collision merge writes to /shops/{shopId}/decision_circles, not /decisionCircle', async () => {
functions\test\join_decision_circle.test.ts:319:      expect(mockShopCollectionNames).toContain('decision_circles');
functions\test\join_decision_circle.test.ts:324:      // primaryCustomerUid on the existing projectId-keyed DC doc rather than
functions\test\join_decision_circle.test.ts:329:      expect(updatedRef._collection).toBe('decision_circles');
functions\test\join_decision_circle.test.ts:331:      expect(updatePayload.primaryCustomerUid).toBe(DEST_UID);
functions\test\join_decision_circle.test.ts:358:      expect(mockShopCollectionNames).not.toContain('decision_circles');
functions\src\join_decision_circle.ts:2:// joinDecisionCircle — Sprint 4, multi-device Decision Circle merge.
functions\src\join_decision_circle.ts:33:interface JoinDecisionCircleRequest {
functions\src\join_decision_circle.ts:42:   * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
functions\src\join_decision_circle.ts:47:export const joinDecisionCircle = onCall(
functions\src\join_decision_circle.ts:68:    const data = request.data as JoinDecisionCircleRequest;
functions\src\join_decision_circle.ts:105:        logger.warn('joinDecisionCircle: token verification failed', {
functions\src\join_decision_circle.ts:136:        'joinDecisionCircle: joinToken absent — falling back to legacy auth. ' +
functions\src\join_decision_circle.ts:181:    logger.info('joinDecisionCircle: starting merge', {
functions\src\join_decision_circle.ts:194:        .collection('decision_circles')
functions\src\join_decision_circle.ts:195:        .where('primaryCustomerUid', '==', sourceUid)
functions\src\join_decision_circle.ts:210:        // Legacy path (phone collision, no token): reassign primaryCustomerUid.
functions\src\join_decision_circle.ts:221:                primaryCustomerUid: destUid,
functions\src\join_decision_circle.ts:372:      logger.info('joinDecisionCircle: merge complete', {
functions\src\join_decision_circle.ts:385:      logger.error('joinDecisionCircle: transaction failed', {
functions\src\index.ts:17://   - joinDecisionCircle (Sprint 4, multi-device — HTTPS Callable)
functions\src\index.ts:41:export { joinDecisionCircle } from './join_decision_circle';
functions\src\generate_wa_me_link.ts:127:    // by `joinDecisionCircle` before the actual merge. The caller's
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
packages\lib_core\lib\src\models\decision_circle.dart:39:    required String primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.dart:43:    @Default(<DecisionCircleParticipant>[])
packages\lib_core\lib\src\models\decision_circle.dart:44:    List<DecisionCircleParticipant> participants,
packages\lib_core\lib\src\models\decision_circle.dart:51:  }) = _DecisionCircle;
packages\lib_core\lib\src\models\decision_circle.dart:53:  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
packages\lib_core\lib\src\models\decision_circle.dart:54:      _$DecisionCircleFromJson(json);
packages\lib_core\test\locale\strings_test.dart:113:    'emptyDecisionCircle': s.emptyDecisionCircle,
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:166:        _featureFlagInfo(strings.settingsDecisionCircle, true),
apps\customer_app\lib\features\project\draft_controller.dart:277:    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
apps\customer_app\lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
apps\customer_app\lib\features\project\draft_controller.dart:289:        'primaryCustomerUid': user.uid,
apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/decision_circle.dart; $lines=Get-Content apps/customer_app/lib/features/project/draft_controller.dart; for($i=260;$i -le 310;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content apps/customer_app/lib/features/pariwar/persona_toggle.dart; for($i=90;$i -le 125;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 348ms:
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
 260: 
 261:   Future<void> _createDraftProject(List<LineItem> items) async {
 262:     final authProvider = ref.read(authProviderInstanceProvider);
 263:     final user = authProvider.currentUser;
 264:     if (user == null) return;
 265: 
 266:     final shopId = ref.read(shopIdProviderProvider).shopId;
 267:     final repo = ProjectRepo(
 268:       firestore: FirebaseFirestore.instance,
 269:       shopIdProvider: ShopIdProvider(shopId),
 270:     );
 271: 
 272:     final projectId = await repo.createDraft(
 273:       customerUid: user.uid,
 274:       items: items,
 275:     );
 276: 
 277:     // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
 278:     final dcEnabled = FirebaseRemoteConfig.instance
 279:         .getBool(FeatureFlags.decisionCircleEnabled);
 280:     if (dcEnabled) {
 281:       await FirebaseFirestore.instance
 282:           .collection('shops')
 283:           .doc(shopId)
 284:           .collection('decision_circles')
 285:           .doc(projectId)
 286:           .set(<String, dynamic>{
 287:         'projectId': projectId,
 288:         'shopId': shopId,
 289:         'primaryCustomerUid': user.uid,
 290:         'participants': [
 291:           {
 292:             'sessionId': user.uid,
 293:             'personaLabel': 'à¤®à¥ˆà¤‚',
 294:             'lastSeenAt': FieldValue.serverTimestamp(),
 295:           },
 296:         ],
 297:         'createdAt': FieldValue.serverTimestamp(),
 298:       });
 299:     }
 300: 
 301:     final project = Project(
 302:       projectId: projectId,
 303:       shopId: shopId,
 304:       customerId: user.uid,
 305:       customerUid: user.uid,
 306:       state: ProjectState.draft,
 307:       lineItems: items,
 308:       createdAt: DateTime.now(),
 309:     );
 310:     state = AsyncData(DraftState(project: project, lineItems: items));
  90:     state = PersonaState(persona: persona, customLabel: customLabel);
  91:     final prefs = await SharedPreferences.getInstance();
  92:     await prefs.setInt('persona_index', persona.index);
  93:     if (customLabel != null) {
  94:       await prefs.setString('persona_custom_label', customLabel);
  95:     } else {
  96:       await prefs.remove('persona_custom_label');
  97:     }
  98: 
  99:     // Write to Firestore for shopkeeper visibility.
 100:     try {
 101:       final shopId = prefs.getString('current_shop_id');
 102:       final uid = prefs.getString('current_user_uid');
 103:       if (shopId != null && uid != null) {
 104:         await FirebaseFirestore.instance
 105:             .collection('shops')
 106:             .doc(shopId)
 107:             .collection('decision_circles')
 108:             .doc(uid)
 109:             .set(<String, dynamic>{
 110:           'currentActivePersona': persona.name,
 111:           'personaDisplayLabel': customLabel ?? persona.label,
 112:           'isElderTier': persona.isElder,
 113:           'updatedAt': FieldValue.serverTimestamp(),
 114:         }, SetOptions(merge: true));
 115:       }
 116:     } catch (_) {
 117:       // Firestore write is best-effort â€” don't block the local persona change.
 118:     }
 119:   }
 120: }
 121: 
 122: /// P2.2 AC #1: floating persona toggle button.
 123: /// Place this in a Stack at the bottom-right of every customer screen.
 124: class PersonaToggleButton extends ConsumerWidget {
 125:   const PersonaToggleButton({super.key});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=420;$i -le 550;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 364ms:
 420:       // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
 421:       // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
 422:       // classes + CI import audit. At the rule layer we enforce:
 423:       //   1. Identity: who is writing (customer vs operator)
 424:       //   2. State machine: which transitions are valid for each role
 425:       //   3. shopId scoping + lifecycle freeze
 426:       // ---------------------------------------------------------------------
 427: 
 428:       match /projects/{projectId} {
 429:         // Read: customer sees only own projects; operator sees all.
 430:         // BE002 fix: restrict customer reads to their own projects to
 431:         // prevent PII leakage (phone, VPA, name) of other customers.
 432:         allow read: if isSignedIn()
 433:                     && (resource.data.customerUid == request.auth.uid
 434:                         || isShopOperator(shopId));
 435: 
 436:         // Create: customer creates draft. Anonymous or phone-verified.
 437:         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
 438:         // authenticated users from another shop are blocked.
 439:         //
 440:         // Phase 5B hardening (PR #4):
 441:         //   1. customerId == auth.uid   â€” closes the customerUid/customerId
 442:         //      mismatch attack via REST API where one identity field bypassed
 443:         //      the partition check while the other tagged the doc to a victim.
 444:         //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
 445:         //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
 446:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
 447:         //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
 448:         //      upiTransactionId cannot be pre-set at create â€” they belong to
 449:         //      operator-update or system-patch flows. (Phase 7c additionally
 450:         //      locked lastMessagePreview/lastMessageAt out of operator
 451:         //      *update* â€” they are now writable only via the Admin SDK CF.)
 452:         //   3. amountReceivedByShop IS allowed at create but constrained to
 453:         //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
 454:         //      non-zero value at create is money-state pre-pollution and is
 455:         //      rejected; the Triple Zero invariant remains enforced at the
 456:         //      paid/closed state transitions in `allow update` below.
 457:         //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
 458:         //      Honours the ADR-013 lifecycle freeze for anonymous callers
 459:         //      too. Previously omitted on the (incorrect) premise that
 460:         //      shopIsWritable's internal get() required the caller's
 461:         //      shopId claim â€” it does not. Without this gate, an anonymous
 462:         //      caller could create projects in a missing or deactivated
 463:         //      shop, bypassing the documented write-freeze.
 464:         allow create: if isSignedIn()
 465:                       && shopIdMatches(shopId)
 466:                       && callerShopMatchesOrUnset(shopId)
 467:                       && shopIsWritable(shopId)
 468:                       && request.resource.data.customerUid == request.auth.uid
 469:                       && request.resource.data.customerId == request.auth.uid
 470:                       && request.resource.data.state == 'draft'
 471:                       && (
 472:                         !('amountReceivedByShop' in request.resource.data)
 473:                         || request.resource.data.amountReceivedByShop == 0
 474:                       )
 475:                       && request.resource.data.keys().hasOnly([
 476:                            'projectId', 'shopId', 'customerUid', 'customerId',
 477:                            'state', 'totalAmount', 'amountReceivedByShop',
 478:                            'lineItems', 'lineItemsCount',
 479:                            'unreadCountForCustomer', 'unreadCountForShopkeeper',
 480:                            'occasion', 'customerDisplayName', 'customerPhone',
 481:                            'createdAt', 'updatedAt'
 482:                          ]);
 483: 
 484:         // Update: partitioned by identity + state machine + field restriction.
 485:         // SEC004 fix: customer updates are now field-restricted via
 486:         // affectedKeys().hasOnly() to prevent REST API bypass of Dart
 487:         // typed-patch classes. Without this, a malicious client could set
 488:         // totalAmount: 0 via the Firebase REST API.
 489:         //
 490:         // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
 491:         // Whenever a project transitions into (or remains in) `closed`,
 492:         // amountReceivedByShop MUST equal totalAmount. The Dart typed
 493:         // patches enforce this client-side; this rule blocks REST clients
 494:         // that bypass them. Earlier states (draft, negotiating) are
 495:         // allowed to have the values diverge transiently.
 496:         // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
 497:         // Whenever a project transitions into (or remains in) `paid` or
 498:         // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
 499:         // typed patches enforce this client-side; this rule blocks REST
 500:         // clients that bypass them. Earlier states (draft, negotiating,
 501:         // committed, awaiting_verification) are allowed to have the values
 502:         // diverge transiently.
 503:         allow update: if isSignedIn()
 504:                       && shopIsWritable(shopId)
 505:                       && (
 506:                         !(request.resource.data.state in ['paid', 'closed'])
 507:                         || request.resource.data.amountReceivedByShop
 508:                              == request.resource.data.totalAmount
 509:                       )
 510:                       && (
 511:                         // --- Customer updates ---
 512:                         // Customer can update ONLY customer-partition fields.
 513:                         // Field allowlist enforces the partition discipline at
 514:                         // the security-rule layer, not just the Dart layer.
 515:                         (resource.data.customerUid == request.auth.uid
 516:                          && (
 517:                            // Customer same-state writes â€” three sub-branches.
 518:                            (request.resource.data.state == resource.data.state
 519:                             && (
 520:                               // (a) General metadata: allowed in any state.
 521:                               //     customerVpa is NOT here â€” it travels with
 522:                               //     the awaiting_verification UPI claim only.
 523:                               request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 524:                                 'occasion', 'unreadCountForCustomer',
 525:                                 'updatedAt', 'customerDisplayName',
 526:                                 'customerPhone'
 527:                               ])
 528:                               ||
 529:                               // (b) Draft-only commerce fields: lineItems + lineItemsCount + totalAmount.
 530:                               // lineItemsCount added per C3.2 AC #3 (denormalized on every draft
 531:                               // edit so downstream consumers like CommsChannelWhatsApp show the
 532:                               // correct item count without reading the full lineItems array).
 533:                               (resource.data.state == 'draft'
 534:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 535:                                     'lineItems', 'lineItemsCount', 'totalAmount', 'updatedAt'
 536:                                   ]))
 537:                               ||
 538:                               // (c) Phase 3 COD same-state branch: customer
 539:                               //     self-tags COD on a committed project.
 540:                               //     Stays in committed; only paymentMethod
 541:                               //     flips, and only to 'cod'. Mirrors the
 542:                               //     Dart applyCustomerCodPatch surface.
 543:                               (resource.data.state == 'committed'
 544:                                && request.resource.data.paymentMethod == 'cod'
 545:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 546:                                     'paymentMethod', 'updatedAt'
 547:                                   ]))
 548:                             ))
 549:                            ||
 550:                            // State transitions: each target gets its own branch

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "match /decision_circles" -n firestore.rules; $lines=Get-Content firestore.rules; for($i=660;$i -le 740;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 363ms:
972:      match /decision_circles/{dcId} {
 660:                            // a cancelled project that has no outgoing state-
 661:                            // machine transition should not be implicitly
 662:                            // resurrected via revert. Lifts the
 663:                            // isValidProjectStateTransition restriction so the
 664:                            // operator may revert from paid / delivering / closed
 665:                            // / awaiting_verification (which the helper alone
 666:                            // would block).
 667:                            //
 668:                            // Strict required fields:
 669:                            //   - revertedByUid == caller (audit identity)
 670:                            //   - revertReason present
 671:                            //   - amountReceivedByShop == 0   (Triple Zero reset)
 672:                            //   - paidAt / committedAt / deliveredAt / closedAt
 673:                            //     all == null
 674:                            // The audit row at /shops/{shopId}/system/
 675:                            // project_reverts/history/{auditId} is best-effort
 676:                            // (see that rule); rules cannot force its creation.
 677:                            (request.resource.data.state == 'draft'
 678:                             && resource.data.state in [
 679:                                  'negotiating', 'committed', 'paid',
 680:                                  'delivering', 'closed',
 681:                                  'awaiting_verification'
 682:                                ]
 683:                             && request.resource.data.revertedByUid == request.auth.uid
 684:                             // Phase 6 r3 (Codex r3 #2): revertReason must be a
 685:                             // non-empty string, not just present. The previous
 686:                             // `'revertReason' in request.resource.data` accepted
 687:                             // a null value AND let a stale revertReason from a
 688:                             // prior revert/recommit cycle satisfy the check
 689:                             // without the operator writing a fresh reason.
 690:                             // Rules cannot enforce "freshly written" cleanly,
 691:                             // but requiring `is string` + `size() > 0` rules
 692:                             // out null/empty/wrong-type values from REST
 693:                             // bypassers and matches what the Dart layer already
 694:                             // writes (always a non-empty string).
 695:                             && request.resource.data.revertReason is string
 696:                             && request.resource.data.revertReason.size() > 0
 697:                             && request.resource.data.amountReceivedByShop == 0
 698:                             && request.resource.data.paidAt == null
 699:                             && request.resource.data.committedAt == null
 700:                             && request.resource.data.deliveredAt == null
 701:                             && request.resource.data.closedAt == null
 702:                             // Phase 6 r2 (Codex r2 #1): customer-payment
 703:                             // metadata must also be cleared. Without this,
 704:                             // a draft inherits a stale paymentMethod /
 705:                             // customerVpa from a previous paid lifecycle
 706:                             // and the mark-paid flow's `?? 'cash'` fallback
 707:                             // applies it to a new payment.
 708:                             && request.resource.data.paymentMethod == null
 709:                             && request.resource.data.customerVpa == null)
 710:                          )
 711:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 712:                               // ProjectOperatorPatch fields
 713:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
 714:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
 715:                               'customerDisplayName', 'customerPhone', 'customerVpa',
 716:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
 717:                               'unreadCountForShopkeeper',
 718:                               // ProjectOperatorRevertPatch audit fields
 719:                               'revertedByUid', 'revertReason',
 720:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
 721:                               'updatedAt'
 722:                               // Phase 7c: lastMessagePreview / lastMessageAt
 723:                               // REMOVED from the operator allowlist. Those
 724:                               // fields are now system-owned and written
 725:                               // exclusively by the updateMessagePreview
 726:                               // Cloud Function via the Admin SDK (which
 727:                               // bypasses rules). PR 7a added the CF; PR 7b
 728:                               // removed the last client-side write in
 729:                               // shopkeeper_chat_screen.dart; this
 730:                               // tightening locks the rule layer to match
 731:                               // the new client trust surface.
 732:                             ]))
 733:                       );
 734: 
 735:         // Customers can delete their own DRAFT projects (removing last item).
 736:         // Non-draft projects are never deleted (audit trail requirement).
 737:         allow delete: if isSignedIn()
 738:                       && resource.data.customerUid == request.auth.uid
 739:                       && resource.data.state == 'draft';
 740:       }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=940;$i -le 1040;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 347ms:
 940:                           && request.auth.uid == customerId
 941:                           && callerShopId() == null);
 942: 
 943:           allow update, delete: if false;
 944:         }
 945:       }
 946: 
 947:       // ---------------------------------------------------------------------
 948:       // /shops/{shopId}/customer_memory/{uid} â€” per PRD B1.11, S4.9
 949:       // Private shopkeeper notes about each customer. NEVER readable by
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=1038;$i -le 1085;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 365ms:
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
1076:       // ---------------------------------------------------------------------
1077:       // /shops/{shopId}/today_tasks/{taskId} â€” per PRD S4.13
1078:       // Per-operator daily task completion tracking.
1079:       // ---------------------------------------------------------------------
1080: 
1081:       match /today_tasks/{taskId} {
1082:         allow read: if isShopOperator(shopId);
1083:         allow create, update: if isShopOperator(shopId)
1084:                               && shopIsWritable(shopId);
1085:         allow delete: if false;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/test/firestore_backup.test.ts functions/test/breach_notifier.test.ts functions/test/multi_tenant_audit.test.ts functions/test/join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 345ms:
diff --git a/functions/test/breach_notifier.test.ts b/functions/test/breach_notifier.test.ts
new file mode 100644
index 0000000..43b26ce
--- /dev/null
+++ b/functions/test/breach_notifier.test.ts
@@ -0,0 +1,256 @@
+// =============================================================================
+// breach_notifier.test.ts — A11 paging helper unit tests.
+//
+// Coverage:
+//   1. No tokens discovered → audit-only warning, history doc still written.
+//   2. Tokens discovered → admin.messaging().send() called per token,
+//      tokensSent count reflected in history doc.
+//   3. Per-token send failure → counted in tokensFailed, doesn't abort batch.
+//   4. Per-shop operators read failure → logged warn, doesn't abort
+//      collection.
+//   5. Audit-write failure → logged error, function still returns the
+//      tokensSent/tokensFailed pair.
+//   6. shopIds de-duplicated before iteration.
+// =============================================================================
+
+/* eslint-disable @typescript-eslint/no-explicit-any */
+
+// ── Mock logger ──────────────────────────────────────────────────────────────
+const mockLoggerWarn = jest.fn();
+const mockLoggerError = jest.fn();
+
+jest.mock('firebase-functions/v2', () => ({
+  logger: {
+    info: jest.fn(),
+    warn: mockLoggerWarn,
+    error: mockLoggerError,
+  },
+}));
+
+// ── Mock firebase-admin ─────────────────────────────────────────────────────
+//
+// Per-shop operators map: { shopId → [{ fcmToken? }] }. Tests assign before
+// invoking sendBreachAlert. opsReadShouldThrow allows simulating a per-shop
+// read failure.
+const operatorsByShop = new Map<string, Array<{ fcmToken?: string }>>();
+const opsReadShouldThrow = new Set<string>();
+
+const mockMessagingSend = jest.fn();
+const historyAdd = jest.fn(async () => ({ id: 'audit_doc_xyz' }));
+
+const mockFirestore = jest.fn(() => ({
+  collection: (name: string) => {
+    if (name === 'shops') {
+      return {
+        doc: (shopId: string) => ({
+          collection: (sub: string) => {
+            if (sub === 'operators') {
+              return {
+                get: async () => {
+                  if (opsReadShouldThrow.has(shopId)) {
+                    throw new Error(`simulated read failure on ${shopId}`);
+                  }
+                  const ops = operatorsByShop.get(shopId) ?? [];
+                  return {
+                    docs: ops.map((o, i) => ({
+                      id: `op_${shopId}_${i}`,
+                      data: () => o,
+                    })),
+                  };
+                },
+              };
+            }
+            return {};
+          },
+        }),
+      };
+    }
+    if (name === 'system') {
+      return {
+        doc: (_id: string) => ({
+          collection: (_sub: string) => ({
+            add: historyAdd,
+          }),
+        }),
+      };
+    }
+    return {};
+  },
+}));
+(mockFirestore as any).Timestamp = {
+  fromDate: (d: Date) => ({ _ts: d.getTime() }),
+};
+
+jest.mock('firebase-admin', () => ({
+  apps: [{ name: '[DEFAULT]' }],
+  initializeApp: jest.fn(),
+  firestore: mockFirestore,
+  messaging: () => ({ send: (...args: any[]) => mockMessagingSend(...args) }),
+}));
+
+// ── Import the helper AFTER mocks are registered ────────────────────────────
+import { sendBreachAlert, AuditViolation } from '../src/lib/breach_notifier';
+
+beforeEach(() => {
+  jest.clearAllMocks();
+  operatorsByShop.clear();
+  opsReadShouldThrow.clear();
+  mockMessagingSend.mockResolvedValue('msg_id_default');
+});
+
+const SAMPLE_VIOLATION: AuditViolation = {
+  shopId: 'shop_1',
+  type: 'shopId_mismatch',
+  subcollection: 'udhaarLedger',
+  documentId: 'udh-bad',
+  details: 'Expected shop_1, got shop_other',
+};
+
+describe('sendBreachAlert — happy paths', () => {
+  test('discovers tokens across multiple shops, sends one FCM per token, writes history doc', async () => {
+    operatorsByShop.set('shop_1', [
+      { fcmToken: 'tok_alpha' },
+      { fcmToken: 'tok_beta' },
+    ]);
+    operatorsByShop.set('shop_2', [{ fcmToken: 'tok_gamma' }]);
+
+    const result = await sendBreachAlert(
+      [SAMPLE_VIOLATION, { ...SAMPLE_VIOLATION, shopId: 'shop_2' }],
+      ['shop_1', 'shop_2'],
+    );
+
+    expect(mockMessagingSend).toHaveBeenCalledTimes(3);
+    const sentTokens = mockMessagingSend.mock.calls
+      .map((c) => (c[0] as any).token as string)
+      .sort();
+    expect(sentTokens).toEqual(['tok_alpha', 'tok_beta', 'tok_gamma']);
+
+    // Each FCM has the breach notification + data shape.
+    for (const call of mockMessagingSend.mock.calls) {
+      const payload = call[0] as any;
+      expect(payload.notification.title).toMatch(/cross-tenant breach/i);
+      expect(payload.notification.body).toMatch(/2 violations/);
+      expect(payload.data).toEqual(
+        expect.objectContaining({
+          type: 'breach_alert',
+          violationCount: '2',
+        }),
+      );
+      expect(typeof payload.data.date).toBe('string');
+    }
+
+    expect(result.tokensSent).toBe(3);
+    expect(result.tokensFailed).toBe(0);
+    expect(result.alertDocId).toBe('audit_doc_xyz');
+
+    // History doc carries the affected shopIds and capped violations.
+    expect(historyAdd).toHaveBeenCalledTimes(1);
+    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
+    expect(auditDoc).toEqual(
+      expect.objectContaining({
+        violationCount: 2,
+        shopIds: ['shop_1', 'shop_2'],
+        tokensSent: 3,
+        tokensFailed: 0,
+        executedByUid: 'system_breach_notifier',
+      }),
+    );
+    expect(auditDoc.violations).toHaveLength(2);
+  });
+
+  test('de-duplicates shopIds before reading operators', async () => {
+    operatorsByShop.set('shop_1', [{ fcmToken: 'tok_alpha' }]);
+
+    await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1', 'shop_1', 'shop_1']);
+
+    // Only one FCM dispatched — no duplicate reads of shop_1's operators.
+    expect(mockMessagingSend).toHaveBeenCalledTimes(1);
+    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
+    expect(auditDoc.shopIds).toEqual(['shop_1']);
+  });
+
+  test('de-duplicates tokens that appear on multiple operators', async () => {
+    operatorsByShop.set('shop_1', [
+      { fcmToken: 'tok_shared' },
+      { fcmToken: 'tok_shared' },
+    ]);
+
+    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);
+
+    expect(mockMessagingSend).toHaveBeenCalledTimes(1);
+    expect(result.tokensSent).toBe(1);
+  });
+});
+
+describe('sendBreachAlert — degraded paths', () => {
+  test('no tokens discovered → warn + audit-only history row', async () => {
+    operatorsByShop.set('shop_1', [{}]); // operator with no fcmToken field
+
+    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);
+
+    expect(mockMessagingSend).not.toHaveBeenCalled();
+    expect(mockLoggerWarn).toHaveBeenCalledWith(
+      expect.stringContaining('no operator FCM tokens'),
+      expect.objectContaining({ shopIds: ['shop_1'] }),
+    );
+
+    expect(historyAdd).toHaveBeenCalledTimes(1);
+    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
+    expect(auditDoc.tokensSent).toBe(0);
+    expect(auditDoc.tokensFailed).toBe(0);
+    expect(result.alertDocId).toBe('audit_doc_xyz');
+  });
+
+  test('per-token send failure counted in tokensFailed without aborting batch', async () => {
+    operatorsByShop.set('shop_1', [
+      { fcmToken: 'tok_good' },
+      { fcmToken: 'tok_dead' },
+    ]);
+
+    mockMessagingSend
+      .mockResolvedValueOnce('ok')
+      .mockRejectedValueOnce(new Error('registration-token-not-registered'));
+
+    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);
+
+    expect(mockMessagingSend).toHaveBeenCalledTimes(2);
+    expect(result.tokensSent).toBe(1);
+    expect(result.tokensFailed).toBe(1);
+    expect(mockLoggerWarn).toHaveBeenCalledWith(
+      'breach_notifier: FCM send failed',
+      expect.objectContaining({
+        error: expect.stringContaining('registration-token-not-registered'),
+      }),
+    );
+  });
+
+  test('per-shop operators read failure logged and skipped — other shops still processed', async () => {
+    opsReadShouldThrow.add('shop_broken');
+    operatorsByShop.set('shop_ok', [{ fcmToken: 'tok_ok' }]);
+
+    const result = await sendBreachAlert(
+      [SAMPLE_VIOLATION],
+      ['shop_broken', 'shop_ok'],
+    );
+
+    expect(mockLoggerWarn).toHaveBeenCalledWith(
+      'breach_notifier: failed to read operators for shop',
+      expect.objectContaining({ shopId: 'shop_broken' }),
+    );
+    expect(result.tokensSent).toBe(1); // shop_ok's token still delivered
+  });
+
+  test('audit-write failure logged but does not throw', async () => {
+    operatorsByShop.set('shop_1', [{ fcmToken: 'tok' }]);
+    historyAdd.mockRejectedValueOnce(new Error('Firestore down'));
+
+    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);
+
+    expect(mockLoggerError).toHaveBeenCalledWith(
+      'breach_notifier: failed to write audit row',
+      expect.objectContaining({ error: expect.stringContaining('Firestore down') }),
+    );
+    expect(result.tokensSent).toBe(1); // delivery still happened
+    expect(result.alertDocId).toBe(''); // audit row write failed → empty id
+  });
+});
diff --git a/functions/test/firestore_backup.test.ts b/functions/test/firestore_backup.test.ts
new file mode 100644
index 0000000..cdacdc1
--- /dev/null
+++ b/functions/test/firestore_backup.test.ts
@@ -0,0 +1,254 @@
+// =============================================================================
+// firestoreBackup tests — prod-readiness A9, drift §15.2.X.
+//
+// Coverage:
+//   1. Happy path: export submitted, /system/firestore_backups/history/{auto}
+//      written with completedAt + outputUri + operationName.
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
+    expect(auditDoc.completedAt).toBeDefined();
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
+  test('export RPC failure logs error and writes failure audit row', async () => {
+    mockExportDocuments.mockRejectedValueOnce(
+      new Error('PERMISSION_DENIED: missing roles/datastore.importExportAdmin'),
+    );
+
+    await capturedHandler!();
+
+    // Error logger fired with structured fields.
+    expect(mockLoggerError).toHaveBeenCalledWith(
+      'firestoreBackup: export failed',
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
+    expect(auditDoc.completedAt).toBeUndefined();
+  });
+
+  test('missing project ID short-circuits before exportDocuments and writes failure row', async () => {
+    delete process.env.GCLOUD_PROJECT;
+    delete process.env.GCP_PROJECT;
+    delete process.env.FIREBASE_PROJECT_ID;
+    loadModule();
+
+    await capturedHandler!();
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
+    // Handler must not throw — audit failure is best-effort.
+    await expect(capturedHandler!()).resolves.toBeUndefined();
+  });
+});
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
diff --git a/functions/test/multi_tenant_audit.test.ts b/functions/test/multi_tenant_audit.test.ts
new file mode 100644
index 0000000..356bfc2
--- /dev/null
+++ b/functions/test/multi_tenant_audit.test.ts
@@ -0,0 +1,316 @@
+// =============================================================================
+// multi_tenant_audit.test.ts — A11 alert paging + auto kill-switch.
+//
+// Coverage (drift §15.3.I, prod-readiness Phase A gate A11):
+//   1. Clean audit (zero violations): no breach alert, no kill-switch flip.
+//   2. Violations > 0 but ≤10: sendBreachAlert called once with violations
+//      + affected shopIds; NO kill-switch flip.
+//   3. Violations > 10: sendBreachAlert called AND kill-switch flipped on
+//      every active shop with the multi-tenant-audit attribution UID.
+//   4. sendBreachAlert throws: error logged, sweep still completes audit row
+//      write (paging is best-effort).
+//   5. Schedule + region + retryCount config invariants preserved.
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
+const mockLoggerWarn = jest.fn();
+const mockLoggerError = jest.fn();
+
+jest.mock('firebase-functions/v2', () => ({
+  logger: {
+    info: mockLoggerInfo,
+    warn: mockLoggerWarn,
+    error: mockLoggerError,
+  },
+}));
+
+// ── Mock breach_notifier ─────────────────────────────────────────────────────
+const mockSendBreachAlert = jest.fn();
+jest.mock('../src/lib/breach_notifier', () => ({
+  sendBreachAlert: (...args: any[]) => mockSendBreachAlert(...args),
+}));
+
+// ── Mock firebase-admin ─────────────────────────────────────────────────────
+//
+// The audit walks: db.collection('shops').get() → for each shop, multiple
+// db.collection('shops').doc(shopId).collection(subcol).limit(100).get()
+// reads + db.collection('shops').doc('shop_0').get() (sentinel check).
+// Then writes summary at /system/audit_results/{date}/summary.
+// Plus the new A11 paths: shopDocRef.collection('featureFlags').doc('runtime')
+// for kill-switch writes.
+//
+// Test setup configures `subcollectionViolations` as a map: per (shopId,
+// subcol) it returns docs with `data.shopId` set to a wrong value to
+// generate violations. Default: clean.
+//
+// `mockShopsList` defines which shop docs the audit iterates over.
+type SubcolKey = string; // `${shopId}::${subcol}`
+const subcollectionViolations = new Map<SubcolKey, Array<{ id: string; shopId: any }>>();
+let mockShopsList: string[] = [];
+const killSwitchBatchSet = jest.fn();
+const killSwitchBatchCommit = jest.fn(async () => undefined);
+const summaryDocSet = jest.fn(async () => undefined);
+
+const mockFirestore = jest.fn(() => {
+  const buildShopDoc = (shopId: string) => {
+    const shopRef: any = {
+      _shopId: shopId,
+      collection: (sub: string) => {
+        if (sub === 'featureFlags') {
+          return {
+            doc: (_id: string) => ({ _flagsRef: true, _shopId: shopId }),
+          };
+        }
+        // Subcollection read for shopId mismatch audit.
+        return {
+          limit: (_n: number) => ({
+            get: async () => {
+              const key: SubcolKey = `${shopId}::${sub}`;
+              const docs = (subcollectionViolations.get(key) ?? []).map((d) => ({
+                id: d.id,
+                data: () => ({ shopId: d.shopId }),
+              }));
+              return { docs, size: docs.length, empty: docs.length === 0 };
+            },
+          }),
+        };
+      },
+      get: async () => {
+        // Used for shop_0 sentinel check.
+        if (shopId === 'shop_0') {
+          return {
+            exists: true,
+            data: () => ({ shopId: 'shop_0', synthetic: true }),
+          };
+        }
+        return { exists: false, data: () => ({}) };
+      },
+      // For batch.set on the flags ref the batch does its own thing; this
+      // ref doesn't need methods beyond what's used above.
+    };
+    return shopRef;
+  };
+
+  return {
+    collection: (name: string) => {
+      if (name === 'shops') {
+        return {
+          get: async () => ({
+            empty: mockShopsList.length === 0,
+            size: mockShopsList.length,
+            docs: mockShopsList.map((shopId) => ({
+              id: shopId,
+              ref: buildShopDoc(shopId),
+              data: () => ({}),
+            })),
+          }),
+          doc: (shopId: string) => buildShopDoc(shopId),
+        };
+      }
+      if (name === 'system') {
+        return {
+          doc: (_id: string) => ({
+            collection: (_sub: string) => ({
+              doc: (_did: string) => ({
+                set: summaryDocSet,
+              }),
+            }),
+          }),
+        };
+      }
+      return {};
+    },
+    batch: () => ({
+      set: killSwitchBatchSet,
+      commit: killSwitchBatchCommit,
+    }),
+  };
+});
+(mockFirestore as any).FieldValue = {
+  serverTimestamp: () => '__server_timestamp__',
+};
+(mockFirestore as any).Timestamp = {
+  fromDate: (d: Date) => ({ _ts: d.getTime() }),
+  fromMillis: (m: number) => ({ _ts: m }),
+};
+
+jest.mock('firebase-admin', () => ({
+  apps: [{ name: '[DEFAULT]' }],
+  initializeApp: jest.fn(),
+  firestore: mockFirestore,
+}));
+
+// ── Import the function under test AFTER mocks are registered ───────────────
+import '../src/multi_tenant_audit';
+
+// ── Helpers ─────────────────────────────────────────────────────────────────
+
+function seedClean(shopIds: string[]): void {
+  mockShopsList = shopIds;
+  subcollectionViolations.clear();
+}
+
+function seedShopIdMismatchOnLedger(
+  shopId: string,
+  count: number,
+): void {
+  const docs = Array.from({ length: count }, (_, i) => ({
+    id: `udh-bad-${i}`,
+    shopId: 'wrong-shop-id', // mismatched on purpose
+  }));
+  subcollectionViolations.set(`${shopId}::udhaarLedger`, docs);
+}
+
+beforeEach(() => {
+  jest.clearAllMocks();
+  mockShopsList = [];
+  subcollectionViolations.clear();
+  mockSendBreachAlert.mockResolvedValue({
+    tokensSent: 0,
+    tokensFailed: 0,
+    alertDocId: 'alert_test_id',
+  });
+});
+
+// ── Tests ────────────────────────────────────────────────────────────────────
+
+describe('multiTenantAudit — onSchedule config invariants', () => {
+  test('schedule + region + retryCount + timezone match project invariants', () => {
+    expect(capturedConfig).toEqual(
+      expect.objectContaining({
+        schedule: '0 3 * * 0',
+        timeZone: 'Asia/Kolkata',
+        region: 'asia-south1',
+        retryCount: 0,
+      }),
+    );
+  });
+});
+
+describe('multiTenantAudit — A11 paging behaviour', () => {
+  test('clean audit (zero violations) → no breach alert, no kill-switch flip', async () => {
+    seedClean(['shop_0', 'shop_1']);
+
+    await capturedHandler!();
+
+    expect(mockSendBreachAlert).not.toHaveBeenCalled();
+    expect(killSwitchBatchSet).not.toHaveBeenCalled();
+    expect(killSwitchBatchCommit).not.toHaveBeenCalled();
+  });
+
+  test('violations > 0 but ≤ threshold → breach alert, no kill-switch flip', async () => {
+    seedClean(['shop_0', 'shop_1']);
+    // 3 mismatched docs in shop_1's udhaar ledger — all flagged but well
+    // under the 10-violation kill-switch threshold.
+    seedShopIdMismatchOnLedger('shop_1', 3);
+
+    await capturedHandler!();
+
+    expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);
+    const [violationsArg, shopIdsArg] = mockSendBreachAlert.mock.calls[0] as any[];
+    expect(violationsArg).toHaveLength(3);
+    expect(violationsArg[0]).toEqual(
+      expect.objectContaining({
+        shopId: 'shop_1',
+        type: 'shopId_mismatch',
+        subcollection: 'udhaarLedger',
+      }),
+    );
+    expect(shopIdsArg).toEqual(['shop_1']); // only the affected shop
+
+    // Below threshold — no kill-switch flip.
+    expect(killSwitchBatchSet).not.toHaveBeenCalled();
+    expect(killSwitchBatchCommit).not.toHaveBeenCalled();
+  });
+
+  test('violations > threshold → breach alert AND kill-switch flipped on every active shop', async () => {
+    seedClean(['shop_0', 'shop_1', 'shop_2']);
+    // 11 mismatched docs — one over the threshold of 10 → systemic breach.
+    seedShopIdMismatchOnLedger('shop_1', 11);
+
+    await capturedHandler!();
+
+    // Breach alert dispatched.
+    expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);
+
+    // Kill-switch flipped on EVERY active shop (3 shops in this test).
+    expect(killSwitchBatchSet).toHaveBeenCalledTimes(3);
+    expect(killSwitchBatchCommit).toHaveBeenCalledTimes(1);
+
+    // Each batch.set call writes the kill-switch flag shape with the
+    // multi-tenant-audit attribution UID.
+    for (const call of killSwitchBatchSet.mock.calls) {
+      const [ref, payload, opts] = call as any[];
+      expect(ref._flagsRef).toBe(true);
+      expect(payload).toEqual(
+        expect.objectContaining({
+          killSwitchActive: true,
+          firestoreWritesBlocked: true,
+          updatedByUid: 'system_multi_tenant_audit',
+        }),
+      );
+      expect(opts).toEqual({ merge: true });
+    }
+
+    // Error log captures the auto-flip event.
+    expect(mockLoggerError).toHaveBeenCalledWith(
+      'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
+      expect.objectContaining({
+        violationCount: 11,
+        threshold: 10,
+        shopsFrozen: 3,
+      }),
+    );
+  });
+
+  test('breach alert dispatch failure is logged and does not crash sweep', async () => {
+    seedClean(['shop_0', 'shop_1']);
+    seedShopIdMismatchOnLedger('shop_1', 2);
+
+    mockSendBreachAlert.mockRejectedValueOnce(
+      new Error('FCM service unavailable'),
+    );
+
+    // Handler MUST NOT throw — paging is best-effort.
+    await expect(capturedHandler!()).resolves.toBeUndefined();
+
+    expect(mockLoggerError).toHaveBeenCalledWith(
+      'multiTenantAudit: breach alert dispatch failed',
+      expect.objectContaining({
+        error: expect.stringContaining('FCM service unavailable'),
+      }),
+    );
+  });
+
+  test('summary doc still written when violations are present (existing invariant preserved)', async () => {
+    seedClean(['shop_0', 'shop_1']);
+    seedShopIdMismatchOnLedger('shop_1', 2);
+
+    await capturedHandler!();
+
+    expect(summaryDocSet).toHaveBeenCalledTimes(1);
+    const [summaryPayload] = summaryDocSet.mock.calls[0] as any[];
+    expect(summaryPayload).toEqual(
+      expect.objectContaining({
+        shopsAudited: 2,
+        violationCount: 2,
+        executedByUid: 'system_multi_tenant_audit',
+      }),
+    );
+  });
+});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 360ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .firebaserc; Get-Content firebase.json | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 355ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "defineSecret|secrets:" functions/src -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 316ms:
functions/src\generate_wa_me_link.ts:56:    // Manager: set with `firebase functions:secrets:set
functions/src\generate_wa_me_link.ts:58:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\trigger_marketing_rebuild.ts:18://   #3: GitHub PAT rotation → update via `firebase functions:secrets:set GITHUB_PAT`
functions/src\trigger_marketing_rebuild.ts:20:// Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
functions/src\trigger_marketing_rebuild.ts:29:import { defineSecret, defineString } from 'firebase-functions/params';
functions/src\trigger_marketing_rebuild.ts:34:const githubPat = defineSecret('GITHUB_PAT');
functions/src\trigger_marketing_rebuild.ts:64:    secrets: [githubPat],
functions/src\trigger_marketing_rebuild.ts:152:          'Run: firebase functions:secrets:set GITHUB_PAT',
functions/src\provision_new_shop.ts:45:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\join_decision_circle.ts:58:    // Manager: set with `firebase functions:secrets:set
functions/src\join_decision_circle.ts:60:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\lib\hmac_join_token.ts:40: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
functions/src\lib\hmac_join_token.ts:52:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2301ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/join_decision_circle.test.ts
PASS test/hmac_join_token.test.ts
PASS test/update_message_preview.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/firestore_backup.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/aggregate_cost_attribution.test.ts
PASS test/breach_notifier.test.ts
PASS test/kill_switch.test.ts
PASS test/provision_new_shop.test.ts
PASS test/multi_tenant_audit.test.ts

Test Suites: 11 passed, 11 total
Tests:       107 passed, 107 total
Snapshots:   0 total
Time:        1.281 s, estimated 2 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .gitignore docs/legal/privacy-policy-v0.1.md docs/runbook/staging-setup.md docs/threat-model.md | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:12:20.727001Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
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
diff --git a/docs/legal/privacy-policy-v0.1.md b/docs/legal/privacy-policy-v0.1.md
index a77ca8a..ff2c951 100644
--- a/docs/legal/privacy-policy-v0.1.md
+++ b/docs/legal/privacy-policy-v0.1.md
@@ -1,15 +1,16 @@
 # Privacy Policy — Yugma Dukaan
-**Effective Date:** [TO BE SET ON PUBLIC LAUNCH]
-**Last Updated:** 2026-05-04 (v0.1 draft — pending lawyer review)
+**Effective Date:** 2026-05-06 (v0.1 — pending formal legal review before Phase B play store open beta)
+**Last Updated:** 2026-05-06
+**Hosted at:** https://sunil-trading-company.yugmalabs.ai/privacy
 **Applies to:** Yugma Dukaan Customer App, Yugma Dukaan Shopkeeper App, and the marketing website at `sunil-trading-company.yugmalabs.ai` and all `*.yugmalabs.ai` shop subdomains.
 
-> **NOTE (v0.1):** This is a first draft prepared by the engineering team and reviewed by a Hindi-language context specialist. It **must** be reviewed and approved by a qualified Indian lawyer before publishing. DPDP Act 2023 compliance is a legal requirement, not an optional enhancement.
+> **NOTE (v0.1):** This is a first draft prepared by the engineering team and reviewed by a Hindi-language context specialist. It **must** be reviewed and approved by a qualified Indian lawyer before the Phase B Play Store open beta. DPDP Act 2023 compliance is a legal requirement, not an optional enhancement. The v0.1 effective date above governs only the closed-pilot rollout to Sunil Trading Company.
 
 ---
 
 ## 1. Who We Are
 
-Yugma Labs ("we", "our", "us") operates the Yugma Dukaan platform — a Hindi-first digital shop assistant for furniture retailers in Tier-2/3 India. Our registered address: [TO BE INSERTED]. Contact: [email TO BE INSERTED].
+Yugma Labs ("we", "our", "us") operates the Yugma Dukaan platform — a Hindi-first digital shop assistant for furniture retailers in Tier-2/3 India. Our registered address: [Yugma Labs registered address — to be filled by founder]. Website: https://yugmalabs.ai. Data privacy contact: data-privacy@yugmalabs.ai.
 
 For the purpose of the Digital Personal Data Protection Act, 2023 (DPDP Act) and the Information Technology Act, 2000, Yugma Labs is the **Data Fiduciary**.
 
@@ -75,10 +76,10 @@ Under the Digital Personal Data Protection Act, 2023, you have the right to:
 
 | Right | What it means | How to exercise it |
 |---|---|---|
-| **Access** | Know what personal data we hold about you | Email us at [data-privacy@yugmalabs.ai — TO BE SET UP] |
+| **Access** | Know what personal data we hold about you | Email us at data-privacy@yugmalabs.ai |
 | **Correction** | Correct inaccurate personal data | Same as above |
 | **Erasure** | Request deletion of your personal data | Same as above — we will delete your data within 30 days and confirm by email |
-| **Grievance redressal** | Raise a complaint with our Data Protection Officer | DPO: [NAME + CONTACT — TO BE DESIGNATED] |
+| **Grievance redressal** | Raise a complaint with our Data Protection Officer | DPO: [NAME + CONTACT — to be designated by founder before Phase B open beta] |
 | **Nominate** | Nominate another person to exercise your rights if you are incapacitated | Contact us as above |
 
 We will respond to all requests within **30 days**.
@@ -120,10 +121,10 @@ We will notify you of material changes to this policy via the app (in-app notifi
 ## 10. Contact and Grievance Redressal
 
 **Data Protection Officer (Grievance Officer under DPDP Act 2023 + IT Act §5A):**
-[NAME — TO BE DESIGNATED]
-[Email — TO BE SET UP: dpo@yugmalabs.ai]
-[Phone — TO BE ADDED]
-[Address — TO BE ADDED]
+[NAME — to be designated by founder before Phase B open beta]
+Email: data-privacy@yugmalabs.ai (interim — will route to designated DPO once appointed; dpo@yugmalabs.ai alias to follow)
+[Phone — to be added before Phase B open beta]
+Postal address: [Yugma Labs registered address — to be filled by founder]
 
 We aim to resolve all grievances within **30 days** of receipt.
 
diff --git a/docs/runbook/staging-setup.md b/docs/runbook/staging-setup.md
index 525939e..b1f3f80 100644
--- a/docs/runbook/staging-setup.md
+++ b/docs/runbook/staging-setup.md
@@ -206,6 +206,95 @@ Repeat the same for any other long-lived branches (none today).
 
 ---
 
+## Step 5.7 — Provision Firestore backup GCS bucket (P0-A9 ops step)
+
+`functions/src/firestore_backup.ts` runs daily at 04:00 IST and exports the entire `(default)` Firestore database to `gs://{projectId}-firestore-backups/{YYYY-MM-DD}/`. The bucket and its IAM bindings are not created automatically by `firebase deploy`, so each environment needs this one-time manual provisioning.
+
+See `docs/runbook/disaster_recovery.md` for the corresponding restore drill (RTO=4h, RPO=24h).
+
+### Step 5.7.1 — Create the bucket per environment
+
+```bash
+# Replace {env} with dev | staging | prod.
+PROJECT="yugma-dukaan-{env}"
+BUCKET="gs://${PROJECT}-firestore-backups"
+
+# Standard storage class, asia-south1 region (matches Firestore + Cloud Functions).
+gsutil mb -p "${PROJECT}" -c standard -l asia-south1 -b on "${BUCKET}"
+```
+
+`-b on` enables uniform bucket-level access (rules out per-object ACL drift).
+
+### Step 5.7.2 — Lifecycle: delete after 30 days
+
+Per ADR / drift §15.2.X retention budget — 30 days of dailies is enough for RPO=24h coverage and well under DPDP §8(7) erasure timelines. Save the following as `lifecycle.json`:
+
+```json
+{
+  "lifecycle": {
+    "rule": [
+      {
+        "action": { "type": "Delete" },
+        "condition": { "age": 30 }
+      }
+    ]
+  }
+}
+```
+
+Apply it:
+
+```bash
+gsutil lifecycle set lifecycle.json "${BUCKET}"
+# Verify:
+gsutil lifecycle get "${BUCKET}"
+```
+
+### Step 5.7.3 — IAM bindings
+
+Two bindings are required:
+
+```bash
+# 1. Cloud Functions runtime SA needs Datastore export/import on the project.
+#    The default Gen 2 runtime SA is the Compute Engine default SA:
+#    {project-number}-compute@developer.gserviceaccount.com
+PROJECT_NUMBER="$(gcloud projects describe "${PROJECT}" --format='value(projectNumber)')"
+RUNTIME_SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
+
+gcloud projects add-iam-policy-binding "${PROJECT}" \
+  --member="serviceAccount:${RUNTIME_SA}" \
+  --role="roles/datastore.importExportAdmin"
+
+# 2. Firestore service agent needs storage.admin on the backup bucket.
+#    The Firestore service agent is provisioned the first time you use
+#    Firestore export — its email is service-{project-number}@gcp-sa-firestore.iam.gserviceaccount.com.
+FIRESTORE_SA="service-${PROJECT_NUMBER}@gcp-sa-firestore.iam.gserviceaccount.com"
+
+gsutil iam ch \
+  "serviceAccount:${FIRESTORE_SA}:roles/storage.admin" \
+  "${BUCKET}"
+```
+
+> If the Firestore service agent doesn't exist yet (fresh project), trigger it once with a manual `gcloud firestore export gs://${PROJECT}-firestore-backups/bootstrap` — the first export auto-provisions the agent.
+
+### Step 5.7.4 — Verify the schedule lands after deploy
+
+After `firebase deploy --only functions:firestoreBackup --project {env}`:
+
+```bash
+# Confirm the Cloud Scheduler job exists and runs at 04:00 IST.
+gcloud scheduler jobs list --project="${PROJECT}" --location=asia-south1 \
+  | grep firestoreBackup
+
+# After the first run (next day 04:00 IST), confirm output:
+gsutil ls "${BUCKET}/"
+firebase firestore:get system/firestore_backups/history --project "${PROJECT}" --limit 1
+```
+
+The audit row at `/system/firestore_backups/history/{auto}` should show `completedAt`, `outputUri`, and a non-empty `operationName`.
+
+---
+
 ## Step 6 — Blaze upgrade + budget alerts + kill-switch function deploy
 
 **Required before:** Cloud Functions deploy (Sprint 5–6), Phone Auth SMS beyond free quota, or any scheduled job.
diff --git a/docs/threat-model.md b/docs/threat-model.md
new file mode 100644
index 0000000..ce1a861
--- /dev/null
+++ b/docs/threat-model.md
@@ -0,0 +1,328 @@
+# Yugma Dukaan — Threat Model
+
+**Version:** v0.1 (pre-pilot)
+**Date:** 2026-05-06
+**Author:** Phase A · P0 gate A10 (Principal Architect / Opus 4.7)
+**Codex consulted:** yes — surface validation pass run before drafting (see §"Codex consultation log" at end)
+**Scope:** Pre-pilot production posture for Sunil Trading Company shop on `yugma-dukaan-prod`. Does not yet cover iOS or shop #2+ (deferred to Phase C).
+**Methodology:** STRIDE-by-asset, with explicit residual-risk and compensating-control tables. Linked to `docs/architecture-source-of-truth.md` §3–4 (architecture) and §12 (security & compliance), and to the executable schema at `firestore.rules`.
+
+---
+
+## 1. Asset Inventory
+
+The 11 assets below cover everything an attacker could realistically target in the current architecture. Subcollections of Firestore are folded into a single "Firestore per-shop data" asset because they share the same multi-tenant rule layer; a separate row is given for cross-tenant audit/system collections that are NOT scoped to a shop.
+
+| # | Asset | Custodian | Classification | Storage location | Access surface |
+|---|---|---|---|---|---|
+| A1 | **Firebase Auth tokens** (anon → phone OTP → Google) | Google Identity Platform | Authn material | Google Identity (in-flight only; verified by SDK) | Customer + Shopkeeper apps; Firestore/Storage rules; Cloud Functions `request.auth` |
+| A2 | **Operator custom claims** (`shopId`, `role ∈ {bhaiya, beta, munshi, yugmaAdmin}`) | Firebase Auth (claim store) | Authz material | Auth user record (Google-managed) | Set only via Cloud Function `provisionNewShop` and (planned B7) `signupNewOperator` |
+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 395ms:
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
diff --git a/docs/legal/privacy-policy-v0.1.md b/docs/legal/privacy-policy-v0.1.md
index a77ca8a..ff2c951 100644
--- a/docs/legal/privacy-policy-v0.1.md
+++ b/docs/legal/privacy-policy-v0.1.md
@@ -1,15 +1,16 @@
 # Privacy Policy — Yugma Dukaan
-**Effective Date:** [TO BE SET ON PUBLIC LAUNCH]
-**Last Updated:** 2026-05-04 (v0.1 draft — pending lawyer review)
+**Effective Date:** 2026-05-06 (v0.1 — pending formal legal review before Phase B play store open beta)
+**Last Updated:** 2026-05-06
+**Hosted at:** https://sunil-trading-company.yugmalabs.ai/privacy
 **Applies to:** Yugma Dukaan Customer App, Yugma Dukaan Shopkeeper App, and the marketing website at `sunil-trading-company.yugmalabs.ai` and all `*.yugmalabs.ai` shop subdomains.
 
-> **NOTE (v0.1):** This is a first draft prepared by the engineering team and reviewed by a Hindi-language context specialist. It **must** be reviewed and approved by a qualified Indian lawyer before publishing. DPDP Act 2023 compliance is a legal requirement, not an optional enhancement.
+> **NOTE (v0.1):** This is a first draft prepared by the engineering team and reviewed by a Hindi-language context specialist. It **must** be reviewed and approved by a qualified Indian lawyer before the Phase B Play Store open beta. DPDP Act 2023 compliance is a legal requirement, not an optional enhancement. The v0.1 effective date above governs only the closed-pilot rollout to Sunil Trading Company.
 
 ---
 
 ## 1. Who We Are
 
-Yugma Labs ("we", "our", "us") operates the Yugma Dukaan platform — a Hindi-first digital shop assistant for furniture retailers in Tier-2/3 India. Our registered address: [TO BE INSERTED]. Contact: [email TO BE INSERTED].
+Yugma Labs ("we", "our", "us") operates the Yugma Dukaan platform — a Hindi-first digital shop assistant for furniture retailers in Tier-2/3 India. Our registered address: [Yugma Labs registered address — to be filled by founder]. Website: https://yugmalabs.ai. Data privacy contact: data-privacy@yugmalabs.ai.
 
 For the purpose of the Digital Personal Data Protection Act, 2023 (DPDP Act) and the Information Technology Act, 2000, Yugma Labs is the **Data Fiduciary**.
 
@@ -75,10 +76,10 @@ Under the Digital Personal Data Protection Act, 2023, you have the right to:
 
 | Right | What it means | How to exercise it |
 |---|---|---|
-| **Access** | Know what personal data we hold about you | Email us at [data-privacy@yugmalabs.ai — TO BE SET UP] |
+| **Access** | Know what personal data we hold about you | Email us at data-privacy@yugmalabs.ai |
 | **Correction** | Correct inaccurate personal data | Same as above |
 | **Erasure** | Request deletion of your personal data | Same as above — we will delete your data within 30 days and confirm by email |
-| **Grievance redressal** | Raise a complaint with our Data Protection Officer | DPO: [NAME + CONTACT — TO BE DESIGNATED] |
+| **Grievance redressal** | Raise a complaint with our Data Protection Officer | DPO: [NAME + CONTACT — to be designated by founder before Phase B open beta] |
 | **Nominate** | Nominate another person to exercise your rights if you are incapacitated | Contact us as above |
 
 We will respond to all requests within **30 days**.
@@ -120,10 +121,10 @@ We will notify you of material changes to this policy via the app (in-app notifi
 ## 10. Contact and Grievance Redressal
 
 **Data Protection Officer (Grievance Officer under DPDP Act 2023 + IT Act §5A):**
-[NAME — TO BE DESIGNATED]
-[Email — TO BE SET UP: dpo@yugmalabs.ai]
-[Phone — TO BE ADDED]
-[Address — TO BE ADDED]
+[NAME — to be designated by founder before Phase B open beta]
+Email: data-privacy@yugmalabs.ai (interim — will route to designated DPO once appointed; dpo@yugmalabs.ai alias to follow)
+[Phone — to be added before Phase B open beta]
+Postal address: [Yugma Labs registered address — to be filled by founder]
 
 We aim to resolve all grievances within **30 days** of receipt.
 
diff --git a/docs/runbook/staging-setup.md b/docs/runbook/staging-setup.md
index 525939e..b1f3f80 100644
--- a/docs/runbook/staging-setup.md
+++ b/docs/runbook/staging-setup.md
@@ -206,6 +206,95 @@ Repeat the same for any other long-lived branches (none today).
 
 ---
 
+## Step 5.7 — Provision Firestore backup GCS bucket (P0-A9 ops step)
+
+`functions/src/firestore_backup.ts` runs daily at 04:00 IST and exports the entire `(default)` Firestore database to `gs://{projectId}-firestore-backups/{YYYY-MM-DD}/`. The bucket and its IAM bindings are not created automatically by `firebase deploy`, so each environment needs this one-time manual provisioning.
+
+See `docs/runbook/disaster_recovery.md` for the corresponding restore drill (RTO=4h, RPO=24h).
+
+### Step 5.7.1 — Create the bucket per environment
+
+```bash
+# Replace {env} with dev | staging | prod.
+PROJECT="yugma-dukaan-{env}"
+BUCKET="gs://${PROJECT}-firestore-backups"
+
+# Standard storage class, asia-south1 region (matches Firestore + Cloud Functions).
+gsutil mb -p "${PROJECT}" -c standard -l asia-south1 -b on "${BUCKET}"
+```
+
+`-b on` enables uniform bucket-level access (rules out per-object ACL drift).
+
+### Step 5.7.2 — Lifecycle: delete after 30 days
+
+Per ADR / drift §15.2.X retention budget — 30 days of dailies is enough for RPO=24h coverage and well under DPDP §8(7) erasure timelines. Save the following as `lifecycle.json`:
+
+```json
+{
+  "lifecycle": {
+    "rule": [
+      {
+        "action": { "type": "Delete" },
+        "condition": { "age": 30 }
+      }
+    ]
+  }
+}
+```
+
+Apply it:
+
+```bash
+gsutil lifecycle set lifecycle.json "${BUCKET}"
+# Verify:
+gsutil lifecycle get "${BUCKET}"
+```
+
+### Step 5.7.3 — IAM bindings
+
+Two bindings are required:
+
+```bash
+# 1. Cloud Functions runtime SA needs Datastore export/import on the project.
+#    The default Gen 2 runtime SA is the Compute Engine default SA:
+#    {project-number}-compute@developer.gserviceaccount.com
+PROJECT_NUMBER="$(gcloud projects describe "${PROJECT}" --format='value(projectNumber)')"
+RUNTIME_SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
+
+gcloud projects add-iam-policy-binding "${PROJECT}" \
+  --member="serviceAccount:${RUNTIME_SA}" \
+  --role="roles/datastore.importExportAdmin"
+
+# 2. Firestore service agent needs storage.admin on the backup bucket.
+#    The Firestore service agent is provisioned the first time you use
+#    Firestore export — its email is service-{project-number}@gcp-sa-firestore.iam.gserviceaccount.com.
+FIRESTORE_SA="service-${PROJECT_NUMBER}@gcp-sa-firestore.iam.gserviceaccount.com"
+
+gsutil iam ch \
+  "serviceAccount:${FIRESTORE_SA}:roles/storage.admin" \
+  "${BUCKET}"
+```
+
+> If the Firestore service agent doesn't exist yet (fresh project), trigger it once with a manual `gcloud firestore export gs://${PROJECT}-firestore-backups/bootstrap` — the first export auto-provisions the agent.
+
+### Step 5.7.4 — Verify the schedule lands after deploy
+
+After `firebase deploy --only functions:firestoreBackup --project {env}`:
+
+```bash
+# Confirm the Cloud Scheduler job exists and runs at 04:00 IST.
+gcloud scheduler jobs list --project="${PROJECT}" --location=asia-south1 \
+  | grep firestoreBackup
+
+# After the first run (next day 04:00 IST), confirm output:
+gsutil ls "${BUCKET}/"
+firebase firestore:get system/firestore_backups/history --project "${PROJECT}" --limit 1
+```
+
+The audit row at `/system/firestore_backups/history/{auto}` should show `completedAt`, `outputUri`, and a non-empty `operationName`.
+
+---
+
 ## Step 6 — Blaze upgrade + budget alerts + kill-switch function deploy
 
 **Required before:** Cloud Functions deploy (Sprint 5–6), Phone Auth SMS beyond free quota, or any scheduled job.
diff --git a/docs/threat-model.md b/docs/threat-model.md
new file mode 100644
index 0000000..ce1a861
--- /dev/null
+++ b/docs/threat-model.md
@@ -0,0 +1,328 @@
+# Yugma Dukaan — Threat Model
+
+**Version:** v0.1 (pre-pilot)
+**Date:** 2026-05-06
+**Author:** Phase A · P0 gate A10 (Principal Architect / Opus 4.7)
+**Codex consulted:** yes — surface validation pass run before drafting (see §"Codex consultation log" at end)
+**Scope:** Pre-pilot production posture for Sunil Trading Company shop on `yugma-dukaan-prod`. Does not yet cover iOS or shop #2+ (deferred to Phase C).
+**Methodology:** STRIDE-by-asset, with explicit residual-risk and compensating-control tables. Linked to `docs/architecture-source-of-truth.md` §3–4 (architecture) and §12 (security & compliance), and to the executable schema at `firestore.rules`.
+
+---
+
+## 1. Asset Inventory
+
+The 11 assets below cover everything an attacker could realistically target in the current architecture. Subcollections of Firestore are folded into a single "Firestore per-shop data" asset because they share the same multi-tenant rule layer; a separate row is given for cross-tenant audit/system collections that are NOT scoped to a shop.
+
+| # | Asset | Custodian | Classification | Storage location | Access surface |
+|---|---|---|---|---|---|
+| A1 | **Firebase Auth tokens** (anon → phone OTP → Google) | Google Identity Platform | Authn material | Google Identity (in-flight only; verified by SDK) | Customer + Shopkeeper apps; Firestore/Storage rules; Cloud Functions `request.auth` |
+| A2 | **Operator custom claims** (`shopId`, `role ∈ {bhaiya, beta, munshi, yugmaAdmin}`) | Firebase Auth (claim store) | Authz material | Auth user record (Google-managed) | Set only via Cloud Function `provisionNewShop` and (planned B7) `signupNewOperator` |
+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force apps/customer_app | Select-Object Name,Mode; Get-ChildItem -Force apps/shopkeeper_app | Select-Object Name,Mode; git ls-files apps/customer_app/assets apps/shopkeeper_app/assets' in C:\Alok\Business Projects\Almira-Project
 succeeded in 399ms:

Name                          Mode  
----                          ----  
.dart_tool                    d-----
.idea                         d-----
android                       d-----
build                         d-----
ios                           d-----
lib                           d-----
test                          d-----
.flutter-plugins-dependencies -a----
.gitignore                    -a----
.metadata                     -a----
analysis_options.yaml         -a----
app-icon-512.png              -a----
app-icon.png                  -a----
customer_app.iml              -a----
Feature-Graphics-1024x500.png -a----
Feature-Graphics.png          -a----
firebase.json                 -a----
melos_customer_app.iml        -a----
pubspec.lock                  -a----
pubspec.yaml                  -a----
pubspec_overrides.yaml        -a----
README.md                     -a----
.dart_tool                    d-----
.idea                         d-----
android                       d-----
build                         d-----
ios                           d-----
lib                           d-----
test                          d-----
.flutter-plugins-dependencies -a----
.gitignore                    -a----
.metadata                     -a----
analysis_options.yaml         -a----
firebase.json                 -a----
melos_shopkeeper_app.iml      -a----
pubspec.lock                  -a----
pubspec.yaml                  -a----
pubspec_overrides.yaml        -a----
README.md                     -a----
shopkeeper_app.iml            -a----



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "flutter pub get|pubspec.lock|--offline|pub get" .github -n' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:12:31.821988Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.3 seconds
Output:

 exited 1 in 327ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem .github/workflows; Get-Content apps/customer_app/pubspec.lock | Select-String -Pattern "crypto|url_launcher" -Context 1; Get-Content apps/shopkeeper_app/pubspec.lock | Select-String -Pattern "url_launcher" -Context 1' in C:\Alok\Business Projects\Almira-Project
 succeeded in 460ms:


    Directory: C:\Alok\Business Projects\Almira-Project\.github\workflows


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/4/2026   3:49 PM           4654 ci-cross-tenant-test.yml                                             
-a----          5/4/2026   3:49 PM           2606 ci-flutter.yml                                                       
-a----          5/4/2026   3:49 PM           1048 cloud-functions-ci.yml                                               
-a----          5/4/2026   3:49 PM           4299 codex-review-gate.yml                                                
-a----          5/7/2026   9:47 AM           4647 deploy-production.yml                                                
-a----          5/4/2026   3:49 PM           2860 deploy-staging.yml                                                   
-a----          5/7/2026   9:47 AM           4680 marketing-ci.yml                                                     
-a----          5/7/2026   9:47 AM           4288 seed-prod-catalog.yml                                                

IgnoreCase : True
LineNumber : 340
Line       :   crypto:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 343
Line       :       name: crypto
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1404
Line       :   url_launcher:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1407
Line       :       name: url_launcher
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1412
Line       :   url_launcher_android:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1415
Line       :       name: url_launcher_android
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1420
Line       :   url_launcher_ios:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1423
Line       :       name: url_launcher_ios
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1428
Line       :   url_launcher_linux:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1431
Line       :       name: url_launcher_linux
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1436
Line       :   url_launcher_macos:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1439
Line       :       name: url_launcher_macos
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1444
Line       :   url_launcher_platform_interface:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1447
Line       :       name: url_launcher_platform_interface
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1452
Line       :   url_launcher_web:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1455
Line       :       name: url_launcher_web
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1460
Line       :   url_launcher_windows:
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1463
Line       :       name: url_launcher_windows
Filename   : InputStream
Path       : InputStream
Pattern    : crypto|url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1516
Line       :   url_launcher:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1519
Line       :       name: url_launcher
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1524
Line       :   url_launcher_android:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1527
Line       :       name: url_launcher_android
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1532
Line       :   url_launcher_ios:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1535
Line       :       name: url_launcher_ios
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1540
Line       :   url_launcher_linux:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1543
Line       :       name: url_launcher_linux
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1548
Line       :   url_launcher_macos:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1551
Line       :       name: url_launcher_macos
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1556
Line       :   url_launcher_platform_interface:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1559
Line       :       name: url_launcher_platform_interface
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1564
Line       :   url_launcher_web:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1567
Line       :       name: url_launcher_web
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1572
Line       :   url_launcher_windows:
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}


IgnoreCase : True
LineNumber : 1575
Line       :       name: url_launcher_windows
Filename   : InputStream
Path       : InputStream
Pattern    : url_launcher
Context    : Microsoft.PowerShell.Commands.MatchInfoContext
Matches    : {0}




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/ci-flutter.yml; Get-Content .github/workflows/ci-cross-tenant-test.yml; Get-Content .github/workflows/cloud-functions-ci.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 351ms:
# =============================================================================
# ci-flutter.yml â€” analyze + test + smoke-build the Flutter targets.
#
# Runs on: PR to main + push to main, filtered to apps/ + packages/ changes.
# Scope: lib_core + customer_app + shopkeeper_app (not marketing, not functions).
# =============================================================================

name: Flutter CI

on:
  pull_request:
    branches: [main]
    paths:
      - 'apps/**'
      - 'packages/**'
      - 'melos.yaml'
      - 'analysis_options.yaml'
      - '.github/workflows/ci-flutter.yml'
  push:
    branches: [main]
    paths:
      - 'apps/**'
      - 'packages/**'
      - 'melos.yaml'
      - 'analysis_options.yaml'

jobs:
  analyze-and-test:
    name: Analyze + test (lib_core + apps)
    runs-on: ubuntu-latest
    timeout-minutes: 25

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Verify Flutter installation
        run: flutter --version

      - name: Install melos
        run: dart pub global activate melos

      - name: Add pub global bin to PATH
        run: echo "$HOME/.pub-cache/bin" >> $GITHUB_PATH

      - name: Bootstrap workspace
        run: melos bootstrap

      - name: Run build_runner (Freezed + json_serializable + riverpod_generator)
        run: melos run build_runner

      - name: Static analysis
        run: melos run analyze

      - name: Format check
        run: melos run format

      - name: Run all unit tests
        run: melos run test

      - name: Smoke-build customer_app APK (debug)
        working-directory: apps/customer_app
        run: flutter build apk --debug --no-pub

      # Smoke-build shopkeeper_app APK is disabled: record_linux@0.7.2
      # (the latest version on pub.dev) is missing the startStream
      # implementation required by the record platform interface that
      # ships with Flutter 3.41.8. Once record_linux is updated on pub.dev,
      # this step can be re-enabled.
      # - name: Smoke-build shopkeeper_app APK (debug)
      #   working-directory: apps/shopkeeper_app
      #   run: flutter build apk --debug --no-pub

      - name: Upload analysis artifacts
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: flutter-ci-artifacts
          path: |
            **/build/reports/
            **/test/coverage/
# =============================================================================
# ci-cross-tenant-test.yml â€” THE non-negotiable CI gate per ADR-012 + R9.
#
# Runs on every PR to main, regardless of path filter. Runs three gates:
#
#   1. TS rules test (`tools/src/cross_tenant_integrity.test.ts`)
#      against the Firebase emulator with the real firestore.rules loaded.
#      This is the actual security rule enforcement test.
#
#   2. Dart shape test (`packages/lib_core/test/cross_tenant_integrity_test.dart`)
#      using fake_cloud_firestore. Verifies model + repository shape
#      invariants that can't be expressed in rules (every model has shopId,
#      partition patches emit only owned fields, etc.).
#
#   3. project_patch import audit (`tools/audit_project_patch_imports.sh`).
#      Verifies customer_app and shopkeeper_app respect the partition
#      discipline per PRD I6.12 AC #3 + Standing Rule 11.
#
# If ANY of the three fails, the PR is blocked.
# =============================================================================

name: Cross-tenant integrity

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  # ---------------------------------------------------------------------------
  # Job 1 -- TS rules test against Firebase emulator
  # ---------------------------------------------------------------------------

  ts-rules-test:
    name: TS rules test (emulator)
    runs-on: ubuntu-latest
    timeout-minutes: 15

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node 22 LTS
        uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
          cache-dependency-path: tools/package-lock.json

      - name: Setup Java (required for Firebase emulator)
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '21'

      - name: Cache Firebase emulators
        uses: actions/cache@v4
        with:
          path: ~/.cache/firebase/emulators
          key: firebase-emulators-${{ runner.os }}-v1

      - name: Install Firebase CLI
        run: npm install -g firebase-tools@latest

      - name: Install tools dependencies
        working-directory: tools
        run: npm ci

      - name: Build TS
        working-directory: tools
        run: npm run build

      - name: Run TS rules test (firestore + storage emulators)
        working-directory: tools
        env:
          GCLOUD_PROJECT: yugma-dukaan-rules-test
        run: |
          # Use `firebase emulators:exec` so the CLI owns the lifecycle
          # (start, wait-for-ready, run wrapped command, tear down). This
          # matches the documented local invocation in
          # tools/src/cross_tenant_storage.test.ts:18-20 and avoids
          # endpoint-specific readiness probes â€” Storage's "/" route does
          # not return 2xx, so curl-based polling is unreliable (see
          # codex review of PR #3 r2).
          firebase emulators:exec \
            --only firestore,storage \
            --project yugma-dukaan-rules-test \
            "npm run test:rules"

  # ---------------------------------------------------------------------------
  # Job 2 -- Dart shape test
  # ---------------------------------------------------------------------------

  dart-shape-test:
    name: Dart shape test
    runs-on: ubuntu-latest
    timeout-minutes: 10

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Install melos
        run: dart pub global activate melos

      - name: Bootstrap workspace
        run: melos bootstrap

      - name: Run build_runner (Freezed + json_serializable codegen)
        run: melos run build_runner

      - name: Run Dart cross-tenant shape test
        run: melos run test:cross-tenant

  # ---------------------------------------------------------------------------
  # Job 3 -- project_patch import audit
  # ---------------------------------------------------------------------------

  import-audit:
    name: project_patch import audit
    runs-on: ubuntu-latest
    timeout-minutes: 5

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Run import audit
        run: bash tools/audit_project_patch_imports.sh

      - name: Phase 3 doc-drift audit
        run: bash tools/audit_phase3_doc_drift.sh
name: Cloud Functions CI

on:
  pull_request:
    branches: [main]
    paths:
      - 'functions/**'
      - '.github/workflows/ci-cloud-functions.yml'
  push:
    branches: [main]
    paths:
      - 'functions/**'

jobs:
  build-and-test:
    name: Lint + build + test
    runs-on: ubuntu-latest
    timeout-minutes: 10
    if: ${{ hashFiles('functions/package.json') != '' }}

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node 22 LTS
        uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
          cache-dependency-path: functions/package-lock.json

      - name: Install dependencies
        working-directory: functions
        run: npm ci

      - name: Lint
        working-directory: functions
        run: npm run lint

      - name: Build
        working-directory: functions
        run: npm run build

      - name: Unit tests
        working-directory: functions
        run: npm test --if-present

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter --version' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:14:44.316315Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120176 milliseconds

 exited 124 in 120176ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/main.dart | Select-Object -First 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
// =============================================================================
// customer_app/main.dart â€” entrypoint for the customer app.
//
// Bootstrap sequence (order is load-bearing â€” do not reorder):
//   1. Flutter bindings
//   2. Firebase + App Check                           (FirebaseClient.initialize)
//   3. Remote Config (fetch + activate with defaults) (RemoteConfigLoader)
//   4. ShopId resolved from deep link / prefs / fallback (TenantResolver)
//   5. AuthProvider resolved from Remote Config flag  (AuthProviderFactory)
//      â€” shopId passed in so AuthProviderFirebase can tag per-shop SMS quota
//   6. Observability (Crashlytics + Analytics + Performance, runZonedGuarded)
//   6.1 Per-shop Crashlytics key + Analytics property (WS6)
//   7. runApp inside the same runZonedGuarded block
//   7.5 Start re-bind stream listener (WS1.5)
//
// See SAD Â§4 Flow 1 (first-time customer) for the user-facing behavior this
// bootstrap enables.
// =============================================================================

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'app.dart';
// Generated by `flutterfire configure`. Commit to git â€” it points to the
// dev Firebase project by default. Staging/prod bundles override at build time.
import 'firebase_options.dart';

final _log = Logger('main');

Future<void> main() async {
  // Configure logging before anything else so bootstrap errors are visible.
  _configureLogging();

  // Everything runs inside runZonedGuarded so bindings + runApp share the
  // same zone (Flutter requirement since 3.24). Any async errors are caught
  // by Observability's PlatformDispatcher hook.
  await runZonedGuarded<Future<void>>(
    () async {
      // Step 1 â€” Flutter bindings (MUST be in same zone as runApp)
      WidgetsFlutterBinding.ensureInitialized();
      // Step 2 â€” Firebase + App Check
      await FirebaseClient.initialize(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Step 3 â€” Remote Config
      final remoteConfig = await RemoteConfigLoader.initialize();

      // Step 4 â€” ShopId resolution (WS1): deep link â†’ prefs â†’ flagship fallback.
      // Moved before AuthProvider so the shopId can be passed into the auth
      // adapter for per-shop SMS quota tracking (WS6.2).
      final shopId = await TenantResolver.resolveShopId();
      _log.info('Resolved shopId=$shopId');

      // Step 5 â€” AuthProvider resolution
      final authProvider = AuthProviderFactory.build(
        remoteConfig: remoteConfig,
        firebaseAuth: fb.FirebaseAuth.instance,
        shopId: shopId,
      );

      // Step 6 â€” Observability
      await Observability.initialize();

      // Step 6.1 â€” WS6: tag crash reports + analytics session with the
      // resolved shopId so shop #2 incidents can be isolated in the dashboard.
      await Observability.crashlytics.setCustomKey('shopId', shopId);
      await Observability.analytics
          .setUserProperty(name: 'shopId', value: shopId);

      // Step 6.5 â€” PRD I6.3: verify persisted session from refresh token.
      await SessionBootstrap.verifyPersistedUser(
        authProvider: authProvider,
        analytics: Observability.analytics,
        crashlytics: Observability.crashlytics,
      );

      // Step 7 â€” Run the app inside a ProviderScope with the resolved
      // shopId + authProvider overridden.
      runApp(
        ProviderScope(
          overrides: [
            shopIdProviderProvider.overrideWithValue(
              ShopIdProvider(shopId),
            ),
            authProviderInstanceProvider.overrideWithValue(authProvider),
          ],
          child: const CustomerApp(),
        ),
      );

      // Step 7.5 â€” WS1.5: listen for deep-link re-bind while app is running.
      // Dialog is deferred to a follow-up story; for now log + persist only.
      TenantResolver.uriLinkStream.listen((uri) {
        final newShopId = TenantResolver.parseTenantSlug(uri);
        if (newShopId != null && newShopId != shopId) {
          _log.info('shop re-bind requested: $newShopId (current=$shopId)');
          unawaited(TenantResolver.persistShopId(newShopId));
        }
      });
    },
    (error, stack) {
      Observability.crashlytics.recordError(error, stack, fatal: true);
    },
  );
}

void _configureLogging() {
  Logger.root.level = kDebugMode ? Level.ALL : Level.INFO;
  Logger.root.onRecord.listen((record) {
    // Pretty-print in debug; JSON-ish in release for Crashlytics log capture.
    if (kDebugMode) {
      debugPrint(
          '[${record.level.name}] ${record.loggerName}: ${record.message}');
    } else {
      Observability.crashlytics.log('${record.loggerName}: ${record.message}');
    }
  });
}

/// Provider override hook â€” main() overrides this with the concrete
/// AuthProvider resolved from Remote Config. Feature code consumes it via
/// `ref.watch(authProviderInstanceProvider)`.
final authProviderInstanceProvider = Provider<AuthProvider>((ref) {
  throw UnimplementedError(
    'authProviderInstanceProvider must be overridden in main.dart',
  );
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content analysis_options.yaml; Get-Content apps/customer_app/analysis_options.yaml; Get-Content packages/lib_core/analysis_options.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 354ms:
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
include: ../../analysis_options.yaml

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/pubspec.yaml | Select-Object -First 80; Get-Content apps/shopkeeper_app/pubspec.yaml | Select-Object -First 70' in C:\Alok\Business Projects\Almira-Project
 succeeded in 404ms:
name: customer_app
description: Yugma Dukaan customer app â€” Sunil Trading Company.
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

  # Shared core â€” imports barrel for adapters + infra, but NOT project_patch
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

  # ---- UPI intent (C3.5 â€” free, no payment gateway) ----
  url_launcher: ^6.3.1

  # ---- Audio playback (B1.3, B1.7, B1.10, P2.6 â€” voice notes) ----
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

  # ---- DPDP consent â€” sha256 of consent notice text (A5) ----
  crypto: ^3.0.6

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
  # Constraint 4 fonts are declared in `packages/lib_core/pubspec.yaml` and
  # auto-bundled via the lib_core dependency. To use them in TextStyle:
  #   TextStyle(fontFamily: 'Mukta', package: 'lib_core')
  # or the family-name constants exposed by `YugmaFonts`.

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
name: shopkeeper_app
description: Yugma Dukaan shopkeeper ops app â€” Sunil Trading Company.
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

  # Shared core â€” imports barrel for adapters + infra, but NOT project_patch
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

  # ---- Privacy + Terms link launcher (A5 / DPDP) ----
  url_launcher: ^6.3.1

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
  # Constraint 4 fonts are declared in `packages/lib_core/pubspec.yaml` and
  # auto-bundled via the lib_core dependency. See customer_app/pubspec.yaml
  # for usage notes.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart --version' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:17:08.542696Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120195 milliseconds

 exited 124 in 120195ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "''^import '"'\\.\\.|"'^import '"'[a-zA-Z_].*\\.dart'\" apps/customer_app/lib apps/shopkeeper_app/lib packages/lib_core/lib -n | Select-Object -First 50" in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:17:12.527706Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
packages/lib_core/lib\src\utils\retry_with_backoff.dart:15:import 'package:cloud_firestore/cloud_firestore.dart';
packages/lib_core/lib\src\utils\retry_with_backoff.dart:16:import 'package:logging/logging.dart';
packages/lib_core/lib\src\utils\firestore_helpers.dart:1:import 'package:cloud_firestore/cloud_firestore.dart';
packages/lib_core/lib\src\adapters\media_store_r2.dart:19:import 'media_store.dart';
apps/customer_app/lib\routes\router.dart:30:import 'package:flutter/material.dart';
apps/customer_app/lib\routes\router.dart:31:import 'package:flutter/services.dart';
apps/customer_app/lib\routes\router.dart:32:import 'package:flutter_riverpod/flutter_riverpod.dart';
apps/customer_app/lib\routes\router.dart:33:import 'package:go_router/go_router.dart';
apps/customer_app/lib\routes\router.dart:34:import 'package:lib_core/lib_core.dart';
apps/customer_app/lib\routes\router.dart:36:import 'package:customer_app/features/chat/customer_chat_screen.dart';
apps/customer_app/lib\routes\router.dart:37:import 'package:customer_app/features/onboarding/onboarding_controller.dart';
apps/customer_app/lib\routes\router.dart:38:import 'package:customer_app/features/onboarding/splash_screen.dart';
apps/customer_app/lib\routes\router.dart:39:import 'package:customer_app/features/orders/order_detail_screen.dart';
apps/customer_app/lib\routes\router.dart:40:import 'package:customer_app/features/orders/order_list_screen.dart';
apps/customer_app/lib\routes\router.dart:41:import 'package:customer_app/features/shop/deactivation_banner.dart';
apps/customer_app/lib\routes\router.dart:42:import 'package:customer_app/features/shop/presence_banner.dart';
apps/customer_app/lib\routes\router.dart:43:import 'package:customer_app/features/project/commit_screen.dart';
apps/customer_app/lib\routes\router.dart:44:import 'package:customer_app/features/browse/shortlist_providers.dart';
apps/customer_app/lib\routes\router.dart:45:import 'package:customer_app/features/udhaar/customer_udhaar_screen.dart';
apps/customer_app/lib\routes\router.dart:46:import 'package:customer_app/features/project/draft_controller.dart';
apps/customer_app/lib\routes\router.dart:47:import 'package:customer_app/features/project/draft_list_screen.dart';
apps/customer_app/lib\routes\router.dart:48:import 'package:customer_app/features/project/payment_screen.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:18:import 'package:firebase_crashlytics/firebase_crashlytics.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:19:import 'package:firebase_remote_config/firebase_remote_config.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:20:import 'package:firebase_storage/firebase_storage.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:21:import 'package:logging/logging.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:23:import 'media_store.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:24:import 'media_store_cloudinary_firebase.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:25:import 'media_store_r2.dart';
apps/customer_app/lib\main.dart:22:import 'package:firebase_auth/firebase_auth.dart' as fb;
apps/customer_app/lib\main.dart:23:import 'package:flutter/foundation.dart';
apps/customer_app/lib\main.dart:24:import 'package:flutter/material.dart';
apps/customer_app/lib\main.dart:25:import 'package:flutter_riverpod/flutter_riverpod.dart';
apps/customer_app/lib\main.dart:26:import 'package:lib_core/lib_core.dart';
apps/customer_app/lib\main.dart:27:import 'package:logging/logging.dart';
apps/customer_app/lib\main.dart:29:import 'app.dart';
apps/customer_app/lib\main.dart:32:import 'firebase_options.dart';
packages/lib_core/lib\src\adapters\media_store_cloudinary_firebase.dart:28:import 'package:firebase_storage/firebase_storage.dart';
packages/lib_core/lib\src\adapters\media_store_cloudinary_firebase.dart:29:import 'package:logging/logging.dart';
packages/lib_core/lib\src\adapters\media_store_cloudinary_firebase.dart:31:import 'media_store.dart';
apps/customer_app/lib\firebase_options.dart:3:import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
apps/customer_app/lib\firebase_options.dart:4:import 'package:flutter/foundation.dart'
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:37:import 'package:cloud_firestore/cloud_firestore.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:38:import 'package:logging/logging.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:40:import '../models/message.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:41:import '../utils/format_inr.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:42:import 'comms_channel.dart';
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:20:import 'package:flutter/material.dart';
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:22:import 'shop_theme_tokens.dart';
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:23:import 'tokens.dart';

 exited 1 in 400ms:
packages/lib_core/lib\src\utils\retry_with_backoff.dart:15:import 'package:cloud_firestore/cloud_firestore.dart';
packages/lib_core/lib\src\utils\retry_with_backoff.dart:16:import 'package:logging/logging.dart';
packages/lib_core/lib\src\utils\firestore_helpers.dart:1:import 'package:cloud_firestore/cloud_firestore.dart';
packages/lib_core/lib\src\adapters\media_store_r2.dart:19:import 'media_store.dart';
apps/customer_app/lib\routes\router.dart:30:import 'package:flutter/material.dart';
apps/customer_app/lib\routes\router.dart:31:import 'package:flutter/services.dart';
apps/customer_app/lib\routes\router.dart:32:import 'package:flutter_riverpod/flutter_riverpod.dart';
apps/customer_app/lib\routes\router.dart:33:import 'package:go_router/go_router.dart';
apps/customer_app/lib\routes\router.dart:34:import 'package:lib_core/lib_core.dart';
apps/customer_app/lib\routes\router.dart:36:import 'package:customer_app/features/chat/customer_chat_screen.dart';
apps/customer_app/lib\routes\router.dart:37:import 'package:customer_app/features/onboarding/onboarding_controller.dart';
apps/customer_app/lib\routes\router.dart:38:import 'package:customer_app/features/onboarding/splash_screen.dart';
apps/customer_app/lib\routes\router.dart:39:import 'package:customer_app/features/orders/order_detail_screen.dart';
apps/customer_app/lib\routes\router.dart:40:import 'package:customer_app/features/orders/order_list_screen.dart';
apps/customer_app/lib\routes\router.dart:41:import 'package:customer_app/features/shop/deactivation_banner.dart';
apps/customer_app/lib\routes\router.dart:42:import 'package:customer_app/features/shop/presence_banner.dart';
apps/customer_app/lib\routes\router.dart:43:import 'package:customer_app/features/project/commit_screen.dart';
apps/customer_app/lib\routes\router.dart:44:import 'package:customer_app/features/browse/shortlist_providers.dart';
apps/customer_app/lib\routes\router.dart:45:import 'package:customer_app/features/udhaar/customer_udhaar_screen.dart';
apps/customer_app/lib\routes\router.dart:46:import 'package:customer_app/features/project/draft_controller.dart';
apps/customer_app/lib\routes\router.dart:47:import 'package:customer_app/features/project/draft_list_screen.dart';
apps/customer_app/lib\routes\router.dart:48:import 'package:customer_app/features/project/payment_screen.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:18:import 'package:firebase_crashlytics/firebase_crashlytics.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:19:import 'package:firebase_remote_config/firebase_remote_config.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:20:import 'package:firebase_storage/firebase_storage.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:21:import 'package:logging/logging.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:23:import 'media_store.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:24:import 'media_store_cloudinary_firebase.dart';
packages/lib_core/lib\src\adapters\media_store_factory.dart:25:import 'media_store_r2.dart';
apps/customer_app/lib\main.dart:22:import 'package:firebase_auth/firebase_auth.dart' as fb;
apps/customer_app/lib\main.dart:23:import 'package:flutter/foundation.dart';
apps/customer_app/lib\main.dart:24:import 'package:flutter/material.dart';
apps/customer_app/lib\main.dart:25:import 'package:flutter_riverpod/flutter_riverpod.dart';
apps/customer_app/lib\main.dart:26:import 'package:lib_core/lib_core.dart';
apps/customer_app/lib\main.dart:27:import 'package:logging/logging.dart';
apps/customer_app/lib\main.dart:29:import 'app.dart';
apps/customer_app/lib\main.dart:32:import 'firebase_options.dart';
packages/lib_core/lib\src\adapters\media_store_cloudinary_firebase.dart:28:import 'package:firebase_storage/firebase_storage.dart';
packages/lib_core/lib\src\adapters\media_store_cloudinary_firebase.dart:29:import 'package:logging/logging.dart';
packages/lib_core/lib\src\adapters\media_store_cloudinary_firebase.dart:31:import 'media_store.dart';
apps/customer_app/lib\firebase_options.dart:3:import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
apps/customer_app/lib\firebase_options.dart:4:import 'package:flutter/foundation.dart'
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:37:import 'package:cloud_firestore/cloud_firestore.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:38:import 'package:logging/logging.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:40:import '../models/message.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:41:import '../utils/format_inr.dart';
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:42:import 'comms_channel.dart';
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:20:import 'package:flutter/material.dart';
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:22:import 'shop_theme_tokens.dart';
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:23:import 'tokens.dart';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/draft_controller.dart | Select-Object -First 80; rg "draftControllerProvider" apps/customer_app/lib/features/project/draft_controller.dart -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
// =============================================================================
// DraftController â€” Riverpod controller managing project draft state +
// Firestore writes.
//
// Per C3.1:
//   AC #1: From SKU detail, tapping "add to list" creates a Project draft
//   AC #2: Project doc at shops/sunil-trading-company/projects/{projectId}
//          with state="draft"
//   AC #3: Line items added from selected SKU
//   AC #4: Customer can add more items by browsing and tapping "add to list"
//   AC #5: Draft is visible in a "My List" section from landing
//
// Per Standing Rule 11: Project writes via ProjectCustomerPatch ONLY.
// The draft creation uses a direct Firestore set (creating the document),
// which is permitted because the customer is the author of a new draft.
// Subsequent field mutations use ProjectCustomerPatch.
// =============================================================================

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/main.dart';

/// State for the active draft project.
class DraftState {
  const DraftState({
    required this.project,
    required this.lineItems,
  });

  /// The underlying Project document (may be null if no draft exists yet).
  final Project? project;

  /// Current line items in the draft. Kept in sync with Project.lineItems
  /// but also serves as the source-of-truth for optimistic UI before the
  /// Firestore write lands.
  final List<LineItem> lineItems;

  /// True if no draft exists yet.
  bool get isEmpty => project == null && lineItems.isEmpty;

  /// The draft project ID, or null if no draft.
  String? get projectId => project?.projectId;

  DraftState copyWith({
    Project? project,
    List<LineItem>? lineItems,
  }) {
    return DraftState(
      project: project ?? this.project,
      lineItems: lineItems ?? this.lineItems,
    );
  }
}

/// Provider for the draft controller.
final draftControllerProvider =
    AsyncNotifierProvider<DraftController, DraftState>(
  DraftController.new,
);

class DraftController extends AsyncNotifier<DraftState> {
  @override
  Future<DraftState> build() async {
    // On build, check if there's an existing draft for this customer.
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) {
      return const DraftState(project: null, lineItems: []);
    }

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    // Query for existing draft projects by this customer.
62:final draftControllerProvider =

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content tools/package.json; Get-Content tools/package-lock.json | Select-String -Pattern '\"firebase\"' -Context 1 | Select-Object -First 20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
{
  "name": "yugma-dukaan-tools",
  "version": "0.1.0",
  "private": true,
  "description": "Yugma Dukaan dev tooling: synthetic shop_0 seeder, font subsetter, cost forecaster",
  "main": "dist/index.js",
  "scripts": {
    "build": "tsc",
    "seed:synthetic": "tsc && node dist/seed_synthetic_shop_0.js",
    "seed:flagship": "tsc && node dist/seed_flagship.js",
    "seed-prod-catalog": "tsc && node dist/seed_prod_catalog.js",
    "test:rules": "tsc && jest --config jest.config.js",
    "lint": "eslint src --ext .ts"
  },
  "dependencies": {
    "firebase-admin": "^12.5.0"
  },
  "devDependencies": {
    "@firebase/rules-unit-testing": "^4.0.1",
    "@types/jest": "^29.5.13",
    "@types/node": "^22.7.4",
    "firebase": "^11.0.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.2.5",
    "typescript": "^5.6.2"
  }
}

          "@types/node": "^22.7.4",
>         "firebase": "^11.0.0",
          "jest": "^29.7.0",
        "peerDependencies": {
>         "firebase": "^11.0.0"
        }



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content tools/src/cross_tenant_integrity.test.ts; for($i=1;$i -le 260;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; for($i=330;$i -le 370;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
   1: // =============================================================================
   2: // cross_tenant_integrity.test.ts
   3: //
   4: // THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
   5: //
   6: // Runs the actual `firestore.rules` file against the Firebase emulator and
   7: // asserts that:
   8: //   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
   9: //   2. A shop_1 operator CANNOT write to any shop_0 collection
  10: //   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
  11: //   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
  12: //      (interest, dueDate, overdueFee, etc. â€” ADR-010)
  13: //   5. Anonymous users are scoped correctly
  14: //
  15: // NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
  16: //   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
  17: //   FakeFirebaseFirestore does NOT actually enforce security rules â€” it
  18: //   simulates the data layer only. This TS test is therefore the actual rules
  19: //   enforcement test (uses @firebase/rules-unit-testing against a live
  20: //   emulator). The Dart-side counterpart instead validates SHAPE invariants
  21: //   (every model has a shopId field) â€” complementary, not duplicate.
  22: //
  23: // Run: cd tools && npm run test:rules
  24: // CI:  .github/workflows/ci-cross-tenant-test.yml
  25: // =============================================================================
  26: 
  27: import {
  28:   assertFails,
  29:   assertSucceeds,
  30:   initializeTestEnvironment,
  31:   RulesTestEnvironment,
  32: } from '@firebase/rules-unit-testing';
  33: import { serverTimestamp } from 'firebase/firestore';
  34: import { readFileSync } from 'fs';
  35: import { resolve } from 'path';
  36: 
  37: const PROJECT_ID = 'yugma-dukaan-rules-test';
  38: const RULES_PATH = resolve(__dirname, '../../firestore.rules');
  39: 
  40: let testEnv: RulesTestEnvironment;
  41: 
  42: beforeAll(async () => {
  43:   testEnv = await initializeTestEnvironment({
  44:     projectId: PROJECT_ID,
  45:     firestore: {
  46:       rules: readFileSync(RULES_PATH, 'utf8'),
  47:       host: '127.0.0.1',
  48:       port: 8080,
  49:     },
  50:   });
  51: });
  52: 
  53: afterAll(async () => {
  54:   await testEnv.cleanup();
  55: });
  56: 
  57: beforeEach(async () => {
  58:   await testEnv.clearFirestore();
  59: 
  60:   // Seed shop_0 and shop_1 with one document of every entity type via the
  61:   // privileged "withSecurityRulesDisabled" context.
  62:   await testEnv.withSecurityRulesDisabled(async (ctx) => {
  63:     const db = ctx.firestore();
  64: 
  65:     for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
  66:       // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
  67:       await db.collection('shops').doc(shopId).set({
  68:         shopId,
  69:         brandName: `Synthetic Shop ${shopId}`,
  70:         ownerUid: `op-${shopId}-owner`,
  71:         shopLifecycle: 'active',
  72:         shopLifecycleChangedAt: new Date(),
  73:       });
  74: 
  75:       await db
  76:         .collection('shops')
  77:         .doc(shopId)
  78:         .collection('theme')
  79:         .doc('current')
  80:         .set({ shopId, primaryColor: '#000', version: 1 });
  81: 
  82:       await db
  83:         .collection('shops')
  84:         .doc(shopId)
  85:         .collection('udhaarLedger')
  86:         .doc('udh-1')
  87:         .set({
  88:           shopId,
  89:           customerId: 'cust-1',
  90:           recordedAmount: 10000,
  91:           runningBalance: 10000,
  92:           // SAD v1.0.4 RBI guardrail fields
  93:           reminderOptInByBhaiya: false,
  94:           reminderCountLifetime: 0,
  95:           reminderCadenceDays: 14,
  96:         });
  97: 
  98:       // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout).
  99:       await db
 100:         .collection('shops')
 101:         .doc(shopId)
 102:         .collection('feedback')
 103:         .doc('fb-seed-nps')
 104:         .set({
 105:           feedbackId: 'fb-seed-nps',
 106:           shopId,
 107:           type: 'customer_nps',
 108:           authorUid: `cust-${shopId}-uid`,
 109:           authorRole: 'customer',
 110:           score: 9,
 111:           createdAt: new Date(),
 112:         });
 113: 
 114:       await db.collection('operators').doc(`op-${shopId}-owner`).set({
 115:         uid: `op-${shopId}-owner`,
 116:         shopId,
 117:         // Canonical role per Dart enum (bhaiya/beta/munshi). The
 118:         // firestore.rules `isShopOperator` helper expects these names â€”
 119:         // earlier 'shopkeeper' value was stale (drift Â§15.2.C resolved
 120:         // on the rule side; the test seed lagged).
 121:         role: 'bhaiya',
 122:       });
 123: 
 124:       // WS5.1 seed â€” chatThread for cross-tenant isolation tests.
 125:       await db
 126:         .collection('shops')
 127:         .doc(shopId)
 128:         .collection('chatThreads')
 129:         .doc('thread-p1')
 130:         .set({
 131:           shopId,
 132:           threadId: 'thread-p1',
 133:           customerUid: `cust-${shopId}-uid`,
 134:           participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
 135:           unreadCountForCustomer: 0,
 136:           // Phase 7a r3 (Codex r3 #2): canonical field is
 137:           // unreadCountForShopkeeper per chat_thread.dart:25.
 138:           unreadCountForShopkeeper: 1,
 139:           lastMessagePreview: 'à¤¨à¤®à¤¸à¥à¤¤à¥‡',
 140:           createdAt: new Date(),
 141:         });
 142: 
 143:       // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
 144:       await db
 145:         .collection('shops')
 146:         .doc(shopId)
 147:         .collection('decision_circles')
 148:         .doc('dc-p1')
 149:         .set({
 150:           shopId,
 151:           dcId: 'dc-p1',
 152:           creatorUid: `cust-${shopId}-uid`,
 153:           personas: [],
 154:           createdAt: new Date(),
 155:         });
 156: 
 157:       // WS5.5 seeds â€” additional subcollections for expanded cross-tenant coverage.
 158: 
 159:       await db
 160:         .collection('shops')
 161:         .doc(shopId)
 162:         .collection('projects')
 163:         .doc('proj-seed')
 164:         .set({
 165:           shopId,
 166:           projectId: 'proj-seed',
 167:           customerId: `cust-${shopId}-uid`,
 168:           customerUid: `cust-${shopId}-uid`,
 169:           state: 'draft',
 170:           totalAmount: 25000,
 171:           amountReceivedByShop: 0,
 172:           lineItems: [],
 173:           createdAt: new Date(),
 174:         });
 175: 
 176:       await db
 177:         .collection('shops')
 178:         .doc(shopId)
 179:         .collection('customers')
 180:         .doc(`cust-${shopId}-uid`)
 181:         .set({
 182:           shopId,
 183:           customerId: `cust-${shopId}-uid`,
 184:           isPhoneVerified: false,
 185:           previousProjectIds: [],
 186:           createdAt: new Date(),
 187:         });
 188: 
 189:       await db
 190:         .collection('shops')
 191:         .doc(shopId)
 192:         .collection('customer_memory')
 193:         .doc(`cust-${shopId}-uid`)
 194:         .set({
 195:           shopId,
 196:           uid: `cust-${shopId}-uid`,
 197:           notes: 'Test note',
 198:           updatedAt: new Date(),
 199:         });
 200: 
 201:       await db
 202:         .collection('shops')
 203:         .doc(shopId)
 204:         .collection('inventory')
 205:         .doc('sku-seed')
 206:         .set({
 207:           shopId,
 208:           skuId: 'sku-seed',
 209:           nameHindi: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
 210:           isActive: true,
 211:           createdAt: new Date(),
 212:         });
 213: 
 214:       await db
 215:         .collection('shops')
 216:         .doc(shopId)
 217:         .collection('voiceNotes')
 218:         .doc('vn-seed')
 219:         .set({
 220:           shopId,
 221:           voiceNoteId: 'vn-seed',
 222:           authorUid: `op-${shopId}-owner`,
 223:           storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,
 224:           createdAt: new Date(),
 225:         });
 226: 
 227:       await db
 228:         .collection('shops')
 229:         .doc(shopId)
 230:         .collection('curatedShortlists')
 231:         .doc('cs-seed')
 232:         .set({
 233:           shopId,
 234:           shortlistId: 'cs-seed',
 235:           occasion: 'shaadi',
 236:           skuIdsInOrder: [],
 237:           isActive: true,
 238:           createdAt: new Date(),
 239:         });
 240: 
 241:       await db
 242:         .collection('shops')
 243:         .doc(shopId)
 244:         .collection('golden_hour_photos')
 245:         .doc('gh-seed')
 246:         .set({
 247:           shopId,
 248:           photoId: 'gh-seed',
 249:           operatorUid: `op-${shopId}-owner`,
 250:           cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
 251:           createdAt: new Date(),
 252:         });
 253: 
 254:       await db
 255:         .collection('shops')
 256:         .doc(shopId)
 257:         .collection('telemetry')
 258:         .doc('media-seed')
 259:         .set({
 260:           shopId,
 330:       .firestore()
 331:       .collection('shops')
 332:       .doc(shopId)
 333:       .update({ shopLifecycle: lifecycle });
 334:   });
 335: }
 336: 
 337: // Sub-collections under /shops/{shopId} that contain PII / shop-private
 338: // data and must NOT be readable across tenants.
 339: // WS5.5: expanded from 4 to 10 â€” covers all shop-scoped subcollections
 340: // whose read rules gate on isShopOperator/isShopMember/isCustomerOf rather
 341: // than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
 342: // golden_hour_photos all use isSignedIn() and are intentionally public.
 343: const PRIVATE_SUB_COLLECTIONS = [
 344:   'udhaarLedger',
 345:   'feedback',
 346:   'projects',
 347:   'customers',
 348:   'customer_memory',
 349:   'chatThreads',
 350:   'decision_circles',
 351:   'telemetry',
 352:   'today_tasks',
 353:   'operators',
 354: ];
 355: 
 356: // Sub-collections that are intentionally readable by any signed-in user
 357: // (the marketing site + customer apps need them for branding, catalog
 358: // browsing, and runtime flags). Cross-tenant read here is DESIGN, not a leak.
 359: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
 360: // â€” all use `allow read: if isSignedIn()`.
 361: const PUBLIC_SUB_COLLECTIONS = [
 362:   'theme',
 363:   'featureFlags',
 364:   'inventory',
 365:   'voiceNotes',
 366:   'curatedShortlists',
 367:   'golden_hour_photos',
 368: ];
 369: 
 370: // -----------------------------------------------------------------------------

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart; for($i=1;$i -le 280;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
   1: // =============================================================================
   2: // SettingsScreen â€” S4.12: shop settings (bhaiya only).
   3: //
   4: // AC #1: 4 sections â€” shop profile, branding, feature flags, operators
   5: // AC #2: saving updates Firestore + bumps version
   6: // AC #3: customer app sees changes via real-time listener
   7: // AC #4: bhaiya role check (UI hidden for beta/munshi)
   8: // AC #5: reset to default per section
   9: // =============================================================================
  10: 
  11: import 'package:cloud_firestore/cloud_firestore.dart';
  12: import 'package:firebase_storage/firebase_storage.dart';
  13: import 'package:flutter/material.dart';
  14: import 'package:flutter_colorpicker/flutter_colorpicker.dart';
  15: import 'package:flutter_riverpod/flutter_riverpod.dart';
  16: import 'package:go_router/go_router.dart';
  17: import 'package:image_picker/image_picker.dart';
  18: import 'package:lib_core/lib_core.dart';
  19: import 'package:url_launcher/url_launcher.dart';
  20: 
  21: import '../auth/auth_controller.dart';
  22: 
  23: // A5 / DPDP: privacy + terms URLs hosted on the marketing site.
  24: const String _kPrivacyUrl = 'https://sunil-trading-company.yugmalabs.ai/privacy';
  25: const String _kTermsUrl = 'https://sunil-trading-company.yugmalabs.ai/terms';
  26: 
  27: /// S4.12 â€” Settings screen (bhaiya only).
  28: class SettingsScreen extends ConsumerStatefulWidget {
  29:   const SettingsScreen({super.key});
  30: 
  31:   @override
  32:   ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
  33: }
  34: 
  35: class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  36:   // Shop profile controllers
  37:   final _taglineDevaController = TextEditingController();
  38:   final _taglineEnController = TextEditingController();
  39:   final _gstController = TextEditingController();
  40:   final _whatsappController = TextEditingController();
  41:   final _upiVpaController = TextEditingController();
  42: 
  43:   bool _loaded = false;
  44:   bool _saving = false;
  45:   final AppStrings _strings = const AppStringsHi();
  46: 
  47:   @override
  48:   void dispose() {
  49:     _taglineDevaController.dispose();
  50:     _taglineEnController.dispose();
  51:     _gstController.dispose();
  52:     _whatsappController.dispose();
  53:     _upiVpaController.dispose();
  54:     super.dispose();
  55:   }
  56: 
  57:   void _populateFromTokens(ShopThemeTokens tokens) {
  58:     if (_loaded) return;
  59:     _loaded = true;
  60:     _taglineDevaController.text = tokens.taglineDevanagari;
  61:     _taglineEnController.text = tokens.taglineEnglish;
  62:     _gstController.text = tokens.gstNumber ?? '';
  63:     _whatsappController.text = tokens.whatsappNumberE164;
  64:     _upiVpaController.text = tokens.upiVpa;
  65:   }
  66: 
  67:   @override
  68:   Widget build(BuildContext context) {
  69:     final shopId = ref.read(shopIdProviderProvider).shopId;
  70:     final strings = _strings;
  71: 
  72:     return Scaffold(
  73:       backgroundColor: YugmaColors.background,
  74:       appBar: AppBar(
  75:         backgroundColor: YugmaColors.primary,
  76:         foregroundColor: YugmaColors.textOnPrimary,
  77:         title: Text(
  78:           strings.settingsTitle,
  79:           style: TextStyle(
  80:             fontFamily: YugmaFonts.devaDisplay,
  81:             fontSize: YugmaTypeScale.h3,
  82:           ),
  83:         ),
  84:       ),
  85:       body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
  86:         stream: FirebaseFirestore.instance
  87:             .collection('shops')
  88:             .doc(shopId)
  89:             .collection('theme')
  90:             .doc('current')
  91:             .snapshots(),
  92:         builder: (context, snapshot) {
  93:           if (!snapshot.hasData || !snapshot.data!.exists) {
  94:             return Center(
  95:               child: CircularProgressIndicator(color: YugmaColors.primary),
  96:             );
  97:           }
  98: 
  99:           final raw = snapshot.data!.data()!;
 100:           // Normalize updatedAt timestamp
 101:           if (raw['updatedAt'] is Timestamp) {
 102:             raw['updatedAt'] =
 103:                 (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
 104:           }
 105:           final tokens = ShopThemeTokens.fromJson(raw);
 106:           _populateFromTokens(tokens);
 107: 
 108:           return _buildSettings(context, tokens, shopId, strings);
 109:         },
 110:       ),
 111:     );
 112:   }
 113: 
 114:   Widget _buildSettings(
 115:     BuildContext context,
 116:     ShopThemeTokens tokens,
 117:     String shopId,
 118:     AppStrings strings,
 119:   ) {
 120:     return ListView(
 121:       padding: const EdgeInsets.all(YugmaSpacing.s4),
 122:       children: [
 123:         // ---- Section 1: Shop Profile ----
 124:         _sectionHeader(strings.settingsShopInfo),
 125:         const SizedBox(height: YugmaSpacing.s2),
 126:         _buildTextField(strings.settingsTaglineHindi, _taglineDevaController),
 127:         const SizedBox(height: YugmaSpacing.s2),
 128:         _buildTextField('Tagline (English)', _taglineEnController),
 129:         const SizedBox(height: YugmaSpacing.s2),
 130:         _buildTextField(strings.settingsGst, _gstController),
 131:         const SizedBox(height: YugmaSpacing.s2),
 132:         _buildTextField(strings.settingsWhatsapp, _whatsappController,
 133:             keyboardType: TextInputType.phone),
 134:         const SizedBox(height: YugmaSpacing.s2),
 135:         _buildTextField('UPI VPA', _upiVpaController),
 136:         const SizedBox(height: YugmaSpacing.s4),
 137: 
 138:         // ---- Section 2: Branding ----
 139:         _sectionHeader(strings.settingsBranding),
 140:         const SizedBox(height: YugmaSpacing.s2),
 141:         // Greeting voice note â€” link to B1.8
 142:         _actionTile(
 143:           icon: Icons.record_voice_over,
 144:           label: strings.settingsChangeGreeting,
 145:           onTap: () => context.push('/greeting'),
 146:         ),
 147:         const SizedBox(height: YugmaSpacing.s2),
 148:         // D-10: Color picker tile
 149:         _actionTile(
 150:           icon: Icons.palette,
 151:           label: strings.settingsColorPicker,
 152:           onTap: () => _showColorPicker(context, tokens, shopId),
 153:         ),
 154:         const SizedBox(height: YugmaSpacing.s2),
 155:         // D-10: Face photo upload tile
 156:         _actionTile(
 157:           icon: Icons.face,
 158:           label: strings.settingsFaceUpload,
 159:           onTap: () => _pickAndUploadFace(shopId),
 160:         ),
 161:         const SizedBox(height: YugmaSpacing.s4),
 162: 
 163:         // ---- Section 3: Feature Flags ----
 164:         _sectionHeader(strings.settingsFeatures),
 165:         const SizedBox(height: YugmaSpacing.s2),
 166:         _featureFlagInfo(strings.settingsDecisionCircle, true),
 167:         _featureFlagInfo('Guest Mode', true),
 168:         _featureFlagInfo('OTP at Commit', true),
 169:         _featureFlagInfo('In-app Chat', true),
 170:         const SizedBox(height: YugmaSpacing.s1),
 171:         Text(
 172:           strings.settingsRemoteConfigNote,
 173:           style: TextStyle(
 174:             fontFamily: YugmaFonts.devaBody,
 175:             fontSize: YugmaTypeScale.caption,
 176:             color: YugmaColors.textMuted,
 177:             fontStyle: FontStyle.italic,
 178:           ),
 179:         ),
 180:         const SizedBox(height: YugmaSpacing.s4),
 181: 
 182:         // ---- Section 4: Operators ----
 183:         _sectionHeader(strings.settingsOperators),
 184:         const SizedBox(height: YugmaSpacing.s2),
 185:         _operatorsSection(shopId, strings),
 186:         const SizedBox(height: YugmaSpacing.s4),
 187: 
 188:         // ---- S4.19: Shop closure option ----
 189:         _sectionHeader(strings.shopClosureSettingsOption),
 190:         const SizedBox(height: YugmaSpacing.s2),
 191:         _actionTile(
 192:           icon: Icons.power_settings_new,
 193:           label: strings.shopClosureSettingsOption,
 194:           color: YugmaColors.commit,
 195:           onTap: () => context.push('/deactivate'),
 196:         ),
 197:         const SizedBox(height: YugmaSpacing.s6),
 198: 
 199:         // Save button (AC #2)
 200:         SizedBox(
 201:           height: YugmaSpacing.s12,
 202:           width: double.infinity,
 203:           child: ElevatedButton(
 204:             onPressed: _saving ? null : () => _save(tokens, shopId),
 205:             style: ElevatedButton.styleFrom(
 206:               backgroundColor: YugmaColors.primary,
 207:               foregroundColor: YugmaColors.textOnPrimary,
 208:               textStyle: TextStyle(
 209:                 fontFamily: YugmaFonts.devaBody,
 210:                 fontSize: YugmaTypeScale.body,
 211:                 fontWeight: FontWeight.w600,
 212:               ),
 213:               shape: RoundedRectangleBorder(
 214:                 borderRadius: BorderRadius.circular(YugmaRadius.md),
 215:               ),
 216:             ),
 217:             child: _saving
 218:                 ? SizedBox(
 219:                     width: 24,
 220:                     height: 24,
 221:                     child: CircularProgressIndicator(
 222:                       strokeWidth: 2,
 223:                       color: YugmaColors.textOnPrimary,
 224:                     ),
 225:                   )
 226:                 : Text(strings.settingsSave),
 227:           ),
 228:         ),
 229:         const SizedBox(height: YugmaSpacing.s8),
 230: 
 231:         // ---- A5 / DPDP: Legal section (always last) ----
 232:         // Strings inlined per A5 brief â€” LocaleResolver sweep handled by B24.
 233:         _sectionHeader('à¤•à¤¾à¤¨à¥‚à¤¨à¥€ à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€'),
 234:         const SizedBox(height: YugmaSpacing.s2),
 235:         _actionTile(
 236:           icon: Icons.privacy_tip_outlined,
 237:           label: 'à¤—à¥‹à¤ªà¤¨à¥€à¤¯à¤¤à¤¾ à¤¨à¥€à¤¤à¤¿',
 238:           onTap: () => _openExternalUrl(_kPrivacyUrl),
 239:         ),
 240:         const SizedBox(height: YugmaSpacing.s2),
 241:         _actionTile(
 242:           icon: Icons.description_outlined,
 243:           label: 'à¤‰à¤ªà¤¯à¥‹à¤— à¤•à¥€ à¤¶à¤°à¥à¤¤à¥‡à¤‚',
 244:           onTap: () => _openExternalUrl(_kTermsUrl),
 245:         ),
 246:         const SizedBox(height: YugmaSpacing.s8),
 247:       ],
 248:     );
 249:   }
 250: 
 251:   /// Open a marketing-site URL in the system browser. Failures surface
 252:   /// quietly via a snackbar so the operator does not see an unhandled
 253:   /// exception on devices without a default browser.
 254:   Future<void> _openExternalUrl(String url) async {
 255:     final uri = Uri.parse(url);
 256:     // Use launchUrl directly for known HTTPS links â€” canLaunchUrl returns false
 257:     // on Android 11+ without an explicit ACTION_VIEW https query in the manifest.
 258:     final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
 259:     if (!ok && mounted) {
 260:       ScaffoldMessenger.of(context).showSnackBar(
 261:         const SnackBar(content: Text('Browser à¤¨à¤¹à¥€à¤‚ à¤–à¥à¤²à¤¾ â€” link à¤–à¥à¤¦ copy à¤•à¥€à¤œà¤¿à¤')),
 262:       );
 263:     }
 264:   }
 265: 
 266:   Widget _sectionHeader(String title) {
 267:     return Text(
 268:       title,
 269:       style: TextStyle(
 270:         fontFamily: YugmaFonts.devaBody,
 271:         fontSize: YugmaTypeScale.bodyLarge,
 272:         fontWeight: FontWeight.w700,
 273:         color: YugmaColors.textPrimary,
 274:       ),
 275:     );
 276:   }
 277: 
 278:   Widget _buildTextField(
 279:     String label,
 280:     TextEditingController controller, {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class Customer|factory Customer" packages/lib_core/lib/src -n; Get-Content packages/lib_core/lib/src/models/customer.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 380ms:
packages/lib_core/lib/src\repositories\customer_repo.dart:22:class CustomerRepoException implements Exception {
packages/lib_core/lib/src\repositories\customer_repo.dart:30:class CustomerRepo {
packages/lib_core/lib/src\repositories\customer_memory_repo.dart:38:class CustomerMemoryRepoException implements Exception {
packages/lib_core/lib/src\repositories\customer_memory_repo.dart:46:class CustomerMemoryRepo {
packages/lib_core/lib/src\models\customer.dart:13:class Customer with _$Customer {
packages/lib_core/lib/src\models\customer.dart:14:  const factory Customer({
packages/lib_core/lib/src\models\customer.dart:30:  factory Customer.fromJson(Map<String, dynamic> json) =>
packages/lib_core/lib/src\models\customer_memory.dart:57:class CustomerMemory with _$CustomerMemory {
packages/lib_core/lib/src\models\customer_memory.dart:58:  const factory CustomerMemory({
packages/lib_core/lib/src\models\customer_memory.dart:92:  factory CustomerMemory.fromJson(Map<String, dynamic> json) =>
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/customer_app/lib/features/project/commit_controller.dart; for($i=1;$i -le 270;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 377ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/customer_app/lib/features/project/commit_controller.dart; for($i=270;$i -le 360;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 352ms:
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
 321:       // Trigger state rebuild so the UI reflects the countdown.
 322:       final current = state.valueOrNull;
 323:       if (current != null) {
 324:         state = AsyncData(current);
 325:       }
 326:     });
 327:   }
 328: 
 329:   /// Map AuthException codes to user-facing error keys.
 330:   /// The caller renders these via AppStrings.
 331:   static String _mapAuthError(AuthException e) {
 332:     return switch (e.code) {
 333:       AuthErrorCode.invalidCode => 'otpInvalidCode',
 334:       AuthErrorCode.codeExpired => 'otpCodeExpired',
 335:       AuthErrorCode.invalidPhoneNumber => 'invalidPhoneNumber',
 336:       AuthErrorCode.network => 'network',
 337:       AuthErrorCode.quotaExhausted => 'quotaExhausted',
 338:       _ => 'unknown',
 339:     };
 340:   }
 341: }
 342: 
 343: 
 344: 
 345: 
 346: 
 347: 
 348: 
 349: 
 350: 
 351: 
 352: 
 353: 
 354: 
 355: 
 356: 
 357: 
 358: 
 359: 
 360: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/download_full_fonts.sh tools/generate_devanagari_subset.sh tools/generate_latin_subset.sh' in C:\Alok\Business Projects\Almira-Project
 succeeded in 348ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class InvoiceTemplate|devaBodyFontItalic|FontStyle.italic" packages apps -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 352ms:
apps\shopkeeper_app\lib\routes\router.dart:245:                fontStyle: FontStyle.italic,
packages\lib_core\test\invoice\invoice_template_test.dart:36:      devaBodyFontItalic: pw.Font.helveticaOblique(),
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:336:        fontStyle: FontStyle.italic,
apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:59:                  fontStyle: FontStyle.italic,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:135:                fontStyle: FontStyle.italic,
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:226:            fontStyle: FontStyle.italic,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:208:                fontStyle: FontStyle.italic,
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:92:            fontStyle: FontStyle.italic,
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:177:            fontStyle: FontStyle.italic,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:453:                      fontStyle: FontStyle.italic,
apps\customer_app\test\features\orders\invoice_template_test.dart:89:        devaBodyFontItalic: fonts.devaBodyItalic,
packages\lib_core\lib\src\invoice\invoice_template.dart:65:class InvoiceTemplate {
packages\lib_core\lib\src\invoice\invoice_template.dart:69:    required this.devaBodyFontItalic,
packages\lib_core\lib\src\invoice\invoice_template.dart:80:  final pw.Font devaBodyFontItalic;
packages\lib_core\lib\src\invoice\invoice_template.dart:135:      font: devaBodyFontItalic,
apps\customer_app\lib\features\orders\invoice_fonts.dart:25:///     by `pw.TextStyle.fontStyle = pw.FontStyle.italic` because Mukta
apps\customer_app\lib\features\orders\order_detail_screen.dart:432:        devaBodyFontItalic: fonts.devaBodyItalic,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart; for($i=60;$i -le 155;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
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
 131:     final monoStyle = pw.TextStyle(font: monoFont, fontSize: 11);
 132:     final monoBold = pw.TextStyle(
 133:         font: monoFont, fontSize: 14, fontWeight: pw.FontWeight.bold);
 134:     final signatureStyle = pw.TextStyle(
 135:       font: devaBodyFontItalic,
 136:       fontSize: 16,
 137:       fontWeight: pw.FontWeight.bold,
 138:     );
 139:     final captionStyle = pw.TextStyle(font: devaBodyFont, fontSize: 9);
 140: 
 141:     pdf.addPage(
 142:       pw.MultiPage(
 143:         pageFormat: PdfPageFormat.a4,
 144:         margin: const pw.EdgeInsets.all(40),
 145:         build: (context) => [
 146:           // ============== HEADER ==============
 147:           _buildHeader(shop, headerStyle, bodyStyle, monoStyle, captionStyle),
 148:           pw.SizedBox(height: 20),
 149:           pw.Divider(thickness: 1),
 150:           pw.SizedBox(height: 12),
 151: 
 152:           // ============== PROJECT INFO ==============
 153:           pw.Row(
 154:             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
 155:             children: [

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "voiceNotes|voice notes|voice-note" docs/runbook/prod_catalog_seed.md tools/src/seed_prod_catalog.ts .github/workflows/seed-prod-catalog.yml -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 354ms:
.github/workflows/seed-prod-catalog.yml:4:# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
tools/src/seed_prod_catalog.ts:12://   - voiceNotes         (METADATA only — storagePath/durationMs; no audio)
tools/src/seed_prod_catalog.ts:178:// Fields that reference voice-note documents excluded from seeding.
tools/src/seed_prod_catalog.ts:179:// When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
tools/src/seed_prod_catalog.ts:180:// docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
tools/src/seed_prod_catalog.ts:253:// Strip voice-note reference fields from a doc before writing to prod.
tools/src/seed_prod_catalog.ts:254:// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
tools/src/seed_prod_catalog.ts:296:// voiceNotes excluded: docs carry attachmentType 'project'|'customer',
tools/src/seed_prod_catalog.ts:345:    // Strip voice-note reference fields before normalizing — the referenced
tools/src/seed_prod_catalog.ts:346:    // /voiceNotes docs are not seeded, so copying their IDs would produce
tools/src/seed_prod_catalog.ts:347:    // dangling references that break catalog/landing voice-note lookups.
docs/runbook/prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs/runbook/prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs/runbook/prod_catalog_seed.md:62:                                                / voiceNotes / vn-...

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content docs/runbook/prod_catalog_seed.md; for($i=1;$i -le 110;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 353ms:
   1: # Production catalog seed â€” runbook (A6)
   2: 
   3: Routine operation: copy catalog collections (inventory, curatedShortlists,
   4: theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
   5: (dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.
   6: 
   7: > **Why this exists.** Production catalog is empty until the product team
   8: > approves the devâ†’prod copy. This is a manually triggered, audited operation
   9: > with a sandbox dry-run preview. It is not part of any auto-deploy.
  10: 
  11: ---
  12: 
  13: ## Trigger
  14: 
  15: Run this when **all** are true:
  16: 
  17: - Product team has approved seeding dev catalog content into prod for the
  18:   named tenant (record the approval in the PR or Slack thread used to
  19:   authorize the run).
  20: - The source env (`dev` or `staging`) for the named `shopId` has been
  21:   reviewed by Sunil-bhaiya / Sunita-ji and signed off as the catalog they
  22:   want customers to see on Day 1.
  23: - Dest env is `yugma-dukaan-prod` AND that project currently has zero docs
  24:   in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
  25:   OR an explicit decision has been logged to overwrite existing prod docs.
  26: 
  27: Do **not** run this to "fix" an in-flight customer flow. The seed overwrites
  28: docs by ID; mid-flight customers may see partial state. For corrective
  29: patches, use a per-doc Firestore Console edit instead.
  30: 
  31: ---
  32: 
  33: ## Containment â€” dry-run first, always
  34: 
  35: Every run starts in dry-run mode. The workflow_dispatch path forces
  36: `--commit`; for a dry-run preview, use the local CLI path below.
  37: 
  38: ### Local dry-run preview (recommended before every prod run)
  39: 
  40: ```bash
  41: # Place SA keys somewhere outside the repo. Both must exist.
  42: # - sa-src.json: reader on yugma-dukaan-dev (or yugma-dukaan-staging)
  43: # - sa-dest.json: writer on yugma-dukaan-prod
  44: export GOOGLE_APPLICATION_CREDENTIALS_SRC=$HOME/.gcp/sa-dev.json
  45: export GOOGLE_APPLICATION_CREDENTIALS_DEST=$HOME/.gcp/sa-prod.json
  46: 
  47: cd tools
  48: npm install
  49: npm run seed-prod-catalog -- \
  50:   --src-env dev \
  51:   --dest-env prod \
  52:   --shop-id sunil-trading-company
  53: ```
  54: 
  55: Output goes to `/sandbox/sunil-trading-company/{collection}/...` in
  56: `yugma-dukaan-prod`. Inspect the sandbox tree in Firebase Console:
  57: 
  58: ```
  59: firestore-prod / sandbox / sunil-trading-company / inventory / sku-...
  60:                                                 / curatedShortlists / shaadi
  61:                                                 / theme / current
  62:                                                 / voiceNotes / vn-...
  63:                                                 / golden_hour_photos / gh-...
  64: ```
  65: 
  66: Verify:
  67: 
  68: - Counts in the dry-run summary match what's expected from dev.
  69: - No SKIP entries exceed the count expected from PII filtering (catalog
  70:   collections should normally have 0 skips â€” investigate if non-zero).
  71: - A spot-check of three SKU docs matches the dev source.
  72: - Theme doc colors match the locked `frontend-design-bundle` palette
  73:   (no `#FF00FF` / synthetic-shop sentinel values).
  74: 
  75: After review, **delete the sandbox tree** before the real seed:
  76: 
  77: ```bash
  78: # In Firebase Console: delete /sandbox/{shopId} (recursive).
  79: # Or via gcloud:
  80: firebase firestore:delete "sandbox/sunil-trading-company" --recursive --project yugma-dukaan-prod --yes
  81: ```
  82: 
  83: ---
  84: 
  85: ## Resolution â€” commit via workflow_dispatch
  86: 
  87: After a clean dry-run review, run the workflow:
  88: 
  89: 1. Navigate to GitHub â†’ Actions â†’ **Seed â€” production catalog** â†’ Run workflow.
  90: 2. Inputs:
  91:    - `confirm` = `SEED-PROD` (literal string)
  92:    - `shop_id` = e.g. `sunil-trading-company`
  93:    - `src_env` = `dev` (or `staging`)
  94: 3. Click Run.
  95: 
  96: The workflow:
  97: 
  98: - Validates `confirm == SEED-PROD`.
  99: - Loads `FIREBASE_DEV_SA_KEY` (or `FIREBASE_STAGING_SA_KEY`) and
 100:   `FIREBASE_PRODUCTION_SA_KEY` from repo secrets.
 101: - Sets `YUGMA_ALLOW_PROD_COMMIT=1` and runs the script with `--commit`.
 102: - Writes catalog docs to `/shops/{shopId}/...`.
 103: - Writes a synchronous audit row to `/system/catalog_seed_log/runs/{seedId}`
 104:   with `{seedId, shopId, srcEnv, destEnv, docsSeeded, docsSkipped,
 105:   perCollection, seededByUid: 'system_catalog_seeder', seededAt}`.
 106: - Removes the SA keys from the runner.
 107: 
 108: **On success:** verify the audit row exists and the doc counts match the
 109: dry-run summary. Inform the requester (Slack thread, PR comment).
 110: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/customer_app/lib/features/orders/order_detail_screen.dart; for($i=360;$i -le 500;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 384ms:
 360:         borderRadius: BorderRadius.circular(YugmaRadius.lg),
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
 428: 
 429:       final template = InvoiceTemplate(
 430:         devaDisplayFont: fonts.devaDisplay,
 431:         devaBodyFont: fonts.devaBody,
 432:         devaBodyFontItalic: fonts.devaBodyItalic,
 433:         monoFont: fonts.mono,
 434:       );
 435: 
 436:       // Assemble the payload. Read shop tokens from onboarding state.
 437:       // The onboardingControllerProvider is available via ProviderScope.
 438:       final container = ProviderScope.containerOf(context);
 439:       final onboardingState =
 440:           container.read(onboardingControllerProvider).valueOrNull;
 441:       if (onboardingState == null) return;
 442: 
 443:       final customerName =
 444:           onboardingState.user.displayName ?? strings.receiptCustomerFallback;
 445: 
 446:       final payload = InvoicePayload(
 447:         project: project,
 448:         shopTokens: onboardingState.themeTokens,
 449:         customerDisplayName: customerName,
 450:       );
 451: 
 452:       // Generate PDF bytes.
 453:       final pdfBytes = await template.generate(payload);
 454: 
 455:       // Save to temp directory.
 456:       final tempDir = await getTemporaryDirectory();
 457:       final date = project.committedAt ?? project.createdAt;
 458:       final fileName = InvoiceTemplate.fileName(project.projectId, date);
 459:       final file = File('${tempDir.path}/$fileName');
 460:       await file.writeAsBytes(pdfBytes);
 461: 
 462:       // Share via platform sheet.
 463:       await Share.shareXFiles(
 464:         [XFile(file.path)],
 465:         subject: strings.receiptShareSubject(project.projectId),
 466:       );
 467:     } catch (e) {
 468:       if (context.mounted) {
 469:         ScaffoldMessenger.of(context).showSnackBar(
 470:           SnackBar(
 471:             content: Text(
 472:               strings.receiptGenerationError('$e'),
 473:               style: context.yugmaTheme.bodyDeva,
 474:             ),
 475:             backgroundColor: Colors.red.shade700,
 476:           ),
 477:         );
 478:       }
 479:     }
 480:   }
 481: }
 482: 
 483: /// A single row in the vertical timeline.
 484: class _TimelineRow extends StatelessWidget {
 485:   const _TimelineRow({
 486:     required this.entry,
 487:     required this.isFirst,
 488:     required this.isLast,
 489:     required this.strings,
 490:   });
 491: 
 492:   final _TimelineEntry entry;
 493:   final bool isFirst;
 494:   final bool isLast;
 495:   final AppStrings strings;
 496: 
 497:   @override
 498:   Widget build(BuildContext context) {
 499:     final theme = context.yugmaTheme;
 500:     final activeColor = entry.isActive ? theme.shopPrimary : theme.shopDivider;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content packages/lib_core/lib/src/repositories/customer_repo.dart; for($i=1;$i -le 180;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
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
 141: 
 142: 
 143: 
 144: 
 145: 
 146: 
 147: 
 148: 
 149: 
 150: 
 151: 
 152: 
 153: 
 154: 
 155: 
 156: 
 157: 
 158: 
 159: 
 160: 
 161: 
 162: 
 163: 
 164: 
 165: 
 166: 
 167: 
 168: 
 169: 
 170: 
 171: 
 172: 
 173: 
 174: 
 175: 
 176: 
 177: 
 178: 
 179: 
 180: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content tools/src/seed_flagship.ts; for($i=360;$i -le 430;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content tools/src/seed_synthetic_shop_0.ts; for($i=276;$i -le 288;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 369ms:
 360: 
 361: 
 362: 
 363: 
 364: 
 365: 
 366: 
 367: 
 368: 
 369: 
 370: 
 371: 
 372: 
 373: 
 374: 
 375: 
 376: 
 377: 
 378: 
 379: 
 380: 
 381: 
 382: 
 383: 
 384: 
 385: 
 386: 
 387: 
 388: 
 389: 
 390: 
 391: 
 392: 
 393: 
 394: 
 395: 
 396: 
 397: 
 398: 
 399: 
 400: 
 401: 
 402: 
 403: 
 404: 
 405: 
 406: 
 407: 
 408: 
 409: 
 410: 
 411: 
 412: 
 413: 
 414: 
 415: 
 416: 
 417: 
 418: 
 419: 
 420: 
 421: 
 422: 
 423: 
 424: 
 425: 
 426: 
 427: 
 428: 
 429: 
 430: 
 276:     createdAt: new Date(),
 277:   });
 278: 
 279:   // 14. /shops/{shopId}/golden_hour_photos/{photoId}
 280:   batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
 281:     shopId: shop.shopId,
 282:     skuId: 'sku-1',
 283:     cloudinaryPublicId: `synthetic/${shop.shopId}/gh-1`,
 284:     capturedAt: new Date(),
 285:   });
 286: 
 287:   // 15. /shops/{shopId}/featureFlags/active
 288:   // SAD v1.0.4 Â§5 adds default_locale for Brief Constraint 15 fallback.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/customer_app/pubspec.yaml -Pattern '"'^'"\\s+pdf:'; Select-String -Path packages/lib_core/pubspec.yaml -Pattern '"'^'"\\s+pdf:'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 417ms:

packages\lib_core\pubspec.yaml:49:  pdf: ^3.11.1



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1554ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-07T17:22:07.071524Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.6 seconds
Output:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

 exited 1 in 614ms:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\apps\marketing_site
2026-05-07T17:22:12.243776Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.4 seconds
Output:

> yugma-dukaan-marketing@1.0.0 build
> astro build

13:22:12 [types] Generated 17ms
13:22:12 [build] output: "static"
13:22:12 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
13:22:12 [build] Collecting build info...
13:22:12 [build] ✓ Completed in 23ms.
13:22:12 [build] Building static entrypoints...
13:22:12 [ERROR] [vite] [31mx[39m Build failed in 15ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

 exited 1 in 1432ms:

> yugma-dukaan-marketing@1.0.0 build
> astro build

13:22:12 [types] Generated 17ms
13:22:12 [build] output: "static"
13:22:12 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
13:22:12 [build] Collecting build info...
13:22:12 [build] ✓ Completed in 23ms.
13:22:12 [build] Building static entrypoints...
13:22:12 [ERROR] [vite] [31mx[39m Build failed in 15ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path = Resolve-Path apps/customer_app/lib/features/orders/order_detail_screen.dart; Write-Output $path; $lines=Get-Content $path; for($i=420;$i -le 440;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:

Path                                                                                                   
----                                                                                                   
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart
 420:         );
 421:       }
 422: 
 423:       // A2: Load full-glyph Devanagari TTFs from the app bundle so Hindi
 424:       // strings render correctly in the shared PDF. Pre-A2 this fell back
 425:       // to pw.Font.helvetica() which has zero Devanagari coverage â€”
 426:       // customers received empty boxes for every Hindi string (F021).
 427:       final fonts = await InvoiceFonts.loadFromBundle();
 428: 
 429:       final template = InvoiceTemplate(
 430:         devaDisplayFont: fonts.devaDisplay,
 431:         devaBodyFont: fonts.devaBody,
 432:         devaBodyFontItalic: fonts.devaBodyItalic,
 433:         monoFont: fonts.mono,
 434:       );
 435: 
 436:       // Assemble the payload. Read shop tokens from onboarding state.
 437:       // The onboardingControllerProvider is available via ProviderScope.
 438:       final container = ProviderScope.containerOf(context);
 439:       final onboardingState =
 440:           container.read(onboardingControllerProvider).valueOrNull;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path=Resolve-Path tools/src/seed_prod_catalog.ts; Write-Output $path; $lines=Get-Content $path; for($i=286;$i -le 305;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:

Path                                                                   
----                                                                   
C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts
 286:     }
 287:   }
 288:   return out;
 289: }
 290: 
 291: // -----------------------------------------------------------------------------
 292: // Catalog collections (deliberately a closed list â€” adding a collection here
 293: // is a deliberate change that should be code-reviewed against the PII filter).
 294: // -----------------------------------------------------------------------------
 295: 
 296: // voiceNotes excluded: docs carry attachmentType 'project'|'customer',
 297: // attachmentRefId, and optional transcripts â€” not catalog-safe for prod seeding.
 298: const CATALOG_COLLECTIONS: readonly string[] = [
 299:   'inventory',
 300:   'curatedShortlists',
 301:   'theme',
 302:   'golden_hour_photos',
 303: ];
 304: 
 305: // -----------------------------------------------------------------------------



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/customer_app/pubspec.lock; for($i=336;$i -le 350;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content apps/shopkeeper_app/pubspec.lock; for($i=1512;$i -le 1524;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
 336:       sha256: "28bb3ae56f117b5aec029d702a90f57d285cd975c3c5c281eaca38dbc47c5937"
 337:       url: "https://pub.dev"
 338:     source: hosted
 339:     version: "0.3.5+2"
 340:   crypto:
 341:     dependency: "direct main"
 342:     description:
 343:       name: crypto
 344:       sha256: c8ea0233063ba03258fbcf2ca4d6dadfefe14f02fab57702265467a19f27fadf
 345:       url: "https://pub.dev"
 346:     source: hosted
 347:     version: "3.0.7"
 348:   custom_lint:
 349:     dependency: "direct dev"
 350:     description:
1512:       sha256: f9049c039ebfeb4cf7a7104a675823cd72dba8297f264b6637062516699fa006
1513:       url: "https://pub.dev"
1514:     source: hosted
1515:     version: "1.4.0"
1516:   url_launcher:
1517:     dependency: "direct main"
1518:     description:
1519:       name: url_launcher
1520:       sha256: f6a7e5c4835bb4e3026a04793a4199ca2d14c739ec378fdfe23fc8075d0439f8
1521:       url: "https://pub.dev"
1522:     source: hosted
1523:     version: "6.3.2"
1524:   url_launcher_android:

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "triggerMarketing" functions/src/index.ts functions/src -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 331ms:
functions/src/index.ts:12://   - triggerMarketingRebuild (M5.5, marketing site rebuild on theme update)
functions/src/index.ts:36:export { triggerMarketingRebuild } from './trigger_marketing_rebuild';
functions/src\trigger_marketing_rebuild.ts:2:// triggerMarketingRebuild — PRD M5.5 + SAD v1.0.4 §7 Function 6.
functions/src\trigger_marketing_rebuild.ts:58:export const triggerMarketingRebuild = onDocumentWritten(
functions/src\index.ts:12://   - triggerMarketingRebuild (M5.5, marketing site rebuild on theme update)
functions/src\index.ts:36:export { triggerMarketingRebuild } from './trigger_marketing_rebuild';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/deploy-production.yml | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
# =============================================================================
# deploy-production.yml â€” deploy everything to yugma-dukaan production.
#
# Trigger: manual `workflow_dispatch` ONLY (requires DEPLOY confirmation).
# Deploys:
#   - Firestore rules + indexes
#   - Cloud Functions (TS)
#   - Astro marketing site to Firebase Hosting target "marketing"
#
# Mobile app deploys (customer_app + shopkeeper_app) happen via Codemagic
# (free Flutter tier) per SAD Â§1 â€” NOT from this workflow.
# =============================================================================

name: Deploy â€” production

on:
  workflow_dispatch:
    inputs:
      confirm:
        description: 'Type DEPLOY to confirm production deployment'
        required: true
        type: string

concurrency:
  group: production-deploy
  cancel-in-progress: false

jobs:
  deploy:
    name: Deploy to yugma-dukaan production
    runs-on: ubuntu-latest
    timeout-minutes: 20
    environment: production

    steps:
      - name: Validate confirmation
        if: ${{ github.event.inputs.confirm != 'DEPLOY' }}
        run: |
          echo "::error::Confirmation input must be 'DEPLOY' to proceed"
          exit 1

      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node 22 LTS
        uses: actions/setup-node@v4
        with:
          node-version: '22'

      - name: Install Firebase CLI
        run: npm install -g firebase-tools@latest

      - name: Authenticate to Firebase
        env:
          GOOGLE_APPLICATION_CREDENTIALS_JSON: ${{ secrets.FIREBASE_PRODUCTION_SA_KEY }}
        run: |
          echo "$GOOGLE_APPLICATION_CREDENTIALS_JSON" > /tmp/sa-key.json
          echo "GOOGLE_APPLICATION_CREDENTIALS=/tmp/sa-key.json" >> $GITHUB_ENV

      - name: Install function deps
        if: ${{ hashFiles('functions/package.json') != '' }}
        working-directory: functions
        run: npm ci

      - name: Build functions
        if: ${{ hashFiles('functions/package.json') != '' }}
        working-directory: functions
        run: npm run build

      # ---------------------------------------------------------------------
      # A12 gate â€” verify every secret declared in functions/required_secrets.json
      # exists in Google Secret Manager for yugma-dukaan-prod BEFORE any deploy
      # touches prod state. Fails the workflow loudly if a secret is missing,
      # so we never end up with a Firestore rules deploy that lands ahead of a
      # broken function deploy. To add a new required secret: append its name
      # to functions/required_secrets.json and run
      # `firebase functions:secrets:set <NAME> --project production` once.
      # ---------------------------------------------------------------------
      - name: Verify required Cloud Function secrets are set
        if: ${{ hashFiles('functions/required_secrets.json') != '' }}
        run: |
          SECRETS=$(cat functions/required_secrets.json | node -e "const d=require('fs').readFileSync(0,'utf8'); JSON.parse(d).secrets.forEach(s=>process.stdout.write(s+'\n'))")
          if [ -z "$SECRETS" ]; then
            echo "No secrets declared in functions/required_secrets.json â€” skipping verification."
            exit 0
          fi
          for SECRET in $SECRETS; do
            echo "Checking $SECRET..."
            firebase functions:secrets:access "$SECRET" --project production --json > /dev/null 2>&1 || { echo "FATAL: $SECRET is not set in yugma-dukaan-prod. Run: firebase functions:secrets:set $SECRET --project production"; exit 1; }
          done
          echo "All required secrets verified."

      - name: Deploy Firestore rules + indexes
        run: firebase deploy --only firestore:rules,firestore:indexes --project production

      - name: Deploy Storage rules
        run: firebase deploy --only storage --project production

      - name: Deploy Cloud Functions
        if: ${{ hashFiles('functions/package.json') != '' }}
        run: firebase deploy --only functions --project production

      - name: Build marketing site
        if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
        working-directory: apps/marketing_site
        run: |
          npm ci
          npm run build

      - name: Deploy marketing hosting target
        if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
        run: firebase deploy --only hosting:marketing --project production

      - name: Cleanup credentials
        if: always()
        run: rm -f /tmp/sa-key.json

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"collection\\('operators'\\)|collection\\(\"operators\"\\)|/operators\" -n functions apps packages tools | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:24:06.284561Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
packages\lib_core\test\cross_tenant_integrity_test.dart:304:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:306:            .collection('projects')
packages\lib_core\test\cross_tenant_integrity_test.dart:329:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:331:            .collection('system')
packages\lib_core\test\cross_tenant_integrity_test.dart:333:            .collection('history')
packages\lib_core\test\cross_tenant_integrity_test.dart:342:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:344:            .collection('system')
packages\lib_core\test\cross_tenant_integrity_test.dart:346:            .collection('history')
packages\lib_core\test\cross_tenant_integrity_test.dart:354:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:356:            .collection('projects')
packages\lib_core\test\cross_tenant_integrity_test.dart:375:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:377:            .collection('projects')
tools\src\seed_synthetic_shop_0.ts:137:  const shopRef = db.collection('shops').doc(shop.shopId);
tools\src\seed_synthetic_shop_0.ts:151:  batch.set(shopRef.collection('theme').doc('current'), {
tools\src\seed_synthetic_shop_0.ts:164:  batch.set(db.collection('operators').doc(shop.ownerUid), {
tools\src\seed_synthetic_shop_0.ts:175:  batch.set(shopRef.collection('customers').doc('cust-1'), {
tools\src\seed_synthetic_shop_0.ts:187:  batch.set(shopRef.collection('projects').doc('proj-1'), {
tools\src\seed_synthetic_shop_0.ts:202:  batch.set(shopRef.collection('inventory').doc('sku-1'), {
tools\src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
tools\src\seed_synthetic_shop_0.ts:223:  batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
tools\src\seed_synthetic_shop_0.ts:233:    shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
tools\src\seed_synthetic_shop_0.ts:245:  batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
tools\src\seed_synthetic_shop_0.ts:257:  batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
tools\src\seed_synthetic_shop_0.ts:271:  batch.set(shopRef.collection('customer_memory').doc('mem-1'), {
tools\src\seed_synthetic_shop_0.ts:280:  batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
tools\src\seed_synthetic_shop_0.ts:289:  batch.set(shopRef.collection('featureFlags').doc('active'), {
tools\src\seed_synthetic_shop_0.ts:302:  batch.set(shopRef.collection('feedback').doc('fb-seed-customer-nps'), {
tools\src\seed_synthetic_shop_0.ts:312:  batch.set(shopRef.collection('feedback').doc('fb-seed-shopkeeper-burnout'), {
tools\src\seed_prod_catalog.ts:323:    .collection('shops')
tools\src\seed_prod_catalog.ts:325:    .collection(collectionName)
tools\src\seed_prod_catalog.ts:353:      .collection(collectionName)
tools\src\seed_prod_catalog.ts:461:      .collection('system')
tools\src\seed_prod_catalog.ts:463:      .collection('runs')
tools\src\seed_flagship.ts:68:const shopRef = db.collection('shops').doc(SHOP_ID);
tools\src\seed_flagship.ts:100:    shopRef.collection('theme').doc('current'),
tools\src\seed_flagship.ts:243:      shopRef.collection('inventory').doc(sku.skuId),
tools\src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
tools\src\re-provision-operator.ts:46:    .collection('shops')
tools\src\re-provision-operator.ts:48:    .collection('operators')
tools\src\lib\seed_shop_doc.ts:30:  const shopRef = db.collection('shops').doc(params.shopId);
tools\src\cross_tenant_integrity.test.ts:67:      await db.collection('shops').doc(shopId).set({
tools\src\cross_tenant_integrity.test.ts:76:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:78:        .collection('theme')
tools\src\cross_tenant_integrity.test.ts:83:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:85:        .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:100:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:102:        .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:114:      await db.collection('operators').doc(`op-${shopId}-owner`).set({
tools\src\cross_tenant_integrity.test.ts:126:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:128:        .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:145:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:160:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:162:        .collection('projects')
tools\src\cross_tenant_integrity.test.ts:177:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:179:        .collection('customers')
tools\src\cross_tenant_integrity.test.ts:190:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:192:        .collection('customer_memory')
tools\src\cross_tenant_integrity.test.ts:202:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:204:        .collection('inventory')
tools\src\cross_tenant_integrity.test.ts:215:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:217:        .collection('voiceNotes')
tools\src\cross_tenant_integrity.test.ts:228:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
tools\src\cross_tenant_integrity.test.ts:242:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:244:        .collection('golden_hour_photos')
tools\src\cross_tenant_integrity.test.ts:255:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:257:        .collection('telemetry')
tools\src\cross_tenant_integrity.test.ts:268:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:270:        .collection('today_tasks')
tools\src\cross_tenant_integrity.test.ts:283:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:285:        .collection('operators')
tools\src\cross_tenant_integrity.test.ts:297:    await db.collection('system').doc('audit_results').set({
tools\src\cross_tenant_integrity.test.ts:331:      .collection('shops')
tools\src\cross_tenant_integrity.test.ts:383:          db.collection('shops').doc('shop_0').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:398:          db.collection('shops').doc('shop_0').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:410:        await assertSucceeds(db.collection('shops').doc('shop_0').get());
tools\src\cross_tenant_integrity.test.ts:422:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:424:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:438:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:440:          .collection('theme')
tools\src\cross_tenant_integrity.test.ts:452:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
tools\src\cross_tenant_integrity.test.ts:459:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:461:          .collection('theme')
tools\src\cross_tenant_integrity.test.ts:488:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:490:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:506:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:508:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:526:      await assertFails(db.collection('martian_data').doc('any').get());
tools\src\cross_tenant_integrity.test.ts:531:      await assertFails(db.collection('shops').doc('shop_1').get());
tools\src\cross_tenant_integrity.test.ts:548:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:550:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:566:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:568:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:584:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:586:          .collection('theme')
tools\src\cross_tenant_integrity.test.ts:596:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
tools\src\cross_tenant_integrity.test.ts:644:              .collection('shops')
tools\src\cross_tenant_integrity.test.ts:646:              .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:666:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:668:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:692:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:694:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:711:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:713:            .collection('theme')
tools\src\cross_tenant_integrity.test.ts:739:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:741:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:762:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:764:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:780:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:782:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:795:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:797:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:815:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:817:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:828:        db.collection('shops').doc('shop_0').collection('feedback').get(),
tools\src\cross_tenant_integrity.test.ts:835:        db.collection('shops').doc('shop_1').collection('feedback').get(),
tools\src\cross_tenant_integrity.test.ts:845:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:847:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:866:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:868:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:887:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:889:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:906:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:908:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:918:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:920:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:937:        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
tools\src\cross_tenant_integrity.test.ts:944:        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
tools\src\cross_tenant_integrity.test.ts:960:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:962:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:980:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:982:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:991:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:993:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1021:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1023:          .collection('decisionCircle') // camelCase singular — must NOT be allowed
tools\src\cross_tenant_integrity.test.ts:1032:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1034:          .collection('decisionCircle')
tools\src\cross_tenant_integrity.test.ts:1047:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1049:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1067:        db.collection('system').doc('audit_results').get(),
tools\src\cross_tenant_integrity.test.ts:1079:        db.collection('system').doc('audit_results').get(),
tools\src\cross_tenant_integrity.test.ts:1098:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1100:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:1114:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1116:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:1164:          db.collection('shops').doc('shop_0').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:1174:          db.collection('shops').doc('shop_1').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:1181:      await assertSucceeds(db.collection('shops').doc('shop_2').get());
tools\src\cross_tenant_integrity.test.ts:1197:        db.collection('shops').doc('shop_0').collection('projects').add({
tools\src\cross_tenant_integrity.test.ts:1213:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1215:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:1225:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1227:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:1518:        db.collection('shops').doc('shop_0').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1530:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1543:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1556:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1558:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1568:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1570:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1583:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1585:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1600:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1602:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1617:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1619:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:1641:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1643:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1662:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1664:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1679:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1681:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1693:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1695:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1697:          .collection('messages')
tools\src\cross_tenant_integrity.test.ts:1717:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1719:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1721:          .collection('messages')
tools\src\cross_tenant_integrity.test.ts:1735:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1737:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1739:          .collection('messages')
tools\src\cross_tenant_integrity.test.ts:1755:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1757:          .collection('customers')
tools\src\cross_tenant_integrity.test.ts:1768:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1770:          .collection('customers')
tools\src\cross_tenant_integrity.test.ts:1783:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1785:          .collection('customers')
tools\src\cross_tenant_integrity.test.ts:1798:        db.collection('shops').doc('shop_0').collection('decision_circles').add({
tools\src\cross_tenant_integrity.test.ts:2019:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2021:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2031:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2033:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2044:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2046:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2180:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2182:            .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2184:            .collection('messages')
tools\src\cross_tenant_integrity.test.ts:2203:          .collection('shops')
rg: operators\)|/operators: The system cannot find the path specified. (os error 3)

 exited 1 in 419ms:
packages\lib_core\test\cross_tenant_integrity_test.dart:304:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:306:            .collection('projects')
packages\lib_core\test\cross_tenant_integrity_test.dart:329:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:331:            .collection('system')
packages\lib_core\test\cross_tenant_integrity_test.dart:333:            .collection('history')
packages\lib_core\test\cross_tenant_integrity_test.dart:342:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:344:            .collection('system')
packages\lib_core\test\cross_tenant_integrity_test.dart:346:            .collection('history')
packages\lib_core\test\cross_tenant_integrity_test.dart:354:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:356:            .collection('projects')
packages\lib_core\test\cross_tenant_integrity_test.dart:375:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:377:            .collection('projects')
tools\src\seed_synthetic_shop_0.ts:137:  const shopRef = db.collection('shops').doc(shop.shopId);
tools\src\seed_synthetic_shop_0.ts:151:  batch.set(shopRef.collection('theme').doc('current'), {
tools\src\seed_synthetic_shop_0.ts:164:  batch.set(db.collection('operators').doc(shop.ownerUid), {
tools\src\seed_synthetic_shop_0.ts:175:  batch.set(shopRef.collection('customers').doc('cust-1'), {
tools\src\seed_synthetic_shop_0.ts:187:  batch.set(shopRef.collection('projects').doc('proj-1'), {
tools\src\seed_synthetic_shop_0.ts:202:  batch.set(shopRef.collection('inventory').doc('sku-1'), {
tools\src\seed_synthetic_shop_0.ts:212:  batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
tools\src\seed_synthetic_shop_0.ts:223:  batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
tools\src\seed_synthetic_shop_0.ts:233:    shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
tools\src\seed_synthetic_shop_0.ts:245:  batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
tools\src\seed_synthetic_shop_0.ts:257:  batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
tools\src\seed_synthetic_shop_0.ts:271:  batch.set(shopRef.collection('customer_memory').doc('mem-1'), {
tools\src\seed_synthetic_shop_0.ts:280:  batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
tools\src\seed_synthetic_shop_0.ts:289:  batch.set(shopRef.collection('featureFlags').doc('active'), {
tools\src\seed_synthetic_shop_0.ts:302:  batch.set(shopRef.collection('feedback').doc('fb-seed-customer-nps'), {
tools\src\seed_synthetic_shop_0.ts:312:  batch.set(shopRef.collection('feedback').doc('fb-seed-shopkeeper-burnout'), {
tools\src\seed_prod_catalog.ts:323:    .collection('shops')
tools\src\seed_prod_catalog.ts:325:    .collection(collectionName)
tools\src\seed_prod_catalog.ts:353:      .collection(collectionName)
tools\src\seed_prod_catalog.ts:461:      .collection('system')
tools\src\seed_prod_catalog.ts:463:      .collection('runs')
tools\src\seed_flagship.ts:68:const shopRef = db.collection('shops').doc(SHOP_ID);
tools\src\seed_flagship.ts:100:    shopRef.collection('theme').doc('current'),
tools\src\seed_flagship.ts:243:      shopRef.collection('inventory').doc(sku.skuId),
tools\src\seed_flagship.ts:332:      shopRef.collection('curatedShortlists').doc(sl.id),
tools\src\re-provision-operator.ts:46:    .collection('shops')
tools\src\re-provision-operator.ts:48:    .collection('operators')
tools\src\lib\seed_shop_doc.ts:30:  const shopRef = db.collection('shops').doc(params.shopId);
tools\src\cross_tenant_integrity.test.ts:67:      await db.collection('shops').doc(shopId).set({
tools\src\cross_tenant_integrity.test.ts:76:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:78:        .collection('theme')
tools\src\cross_tenant_integrity.test.ts:83:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:85:        .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:100:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:102:        .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:114:      await db.collection('operators').doc(`op-${shopId}-owner`).set({
tools\src\cross_tenant_integrity.test.ts:126:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:128:        .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:145:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:160:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:162:        .collection('projects')
tools\src\cross_tenant_integrity.test.ts:177:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:179:        .collection('customers')
tools\src\cross_tenant_integrity.test.ts:190:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:192:        .collection('customer_memory')
tools\src\cross_tenant_integrity.test.ts:202:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:204:        .collection('inventory')
tools\src\cross_tenant_integrity.test.ts:215:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:217:        .collection('voiceNotes')
tools\src\cross_tenant_integrity.test.ts:228:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:230:        .collection('curatedShortlists')
tools\src\cross_tenant_integrity.test.ts:242:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:244:        .collection('golden_hour_photos')
tools\src\cross_tenant_integrity.test.ts:255:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:257:        .collection('telemetry')
tools\src\cross_tenant_integrity.test.ts:268:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:270:        .collection('today_tasks')
tools\src\cross_tenant_integrity.test.ts:283:        .collection('shops')
tools\src\cross_tenant_integrity.test.ts:285:        .collection('operators')
tools\src\cross_tenant_integrity.test.ts:297:    await db.collection('system').doc('audit_results').set({
tools\src\cross_tenant_integrity.test.ts:331:      .collection('shops')
tools\src\cross_tenant_integrity.test.ts:383:          db.collection('shops').doc('shop_0').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:398:          db.collection('shops').doc('shop_0').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:410:        await assertSucceeds(db.collection('shops').doc('shop_0').get());
tools\src\cross_tenant_integrity.test.ts:422:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:424:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:438:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:440:          .collection('theme')
tools\src\cross_tenant_integrity.test.ts:452:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
tools\src\cross_tenant_integrity.test.ts:459:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:461:          .collection('theme')
tools\src\cross_tenant_integrity.test.ts:488:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:490:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:506:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:508:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:526:      await assertFails(db.collection('martian_data').doc('any').get());
tools\src\cross_tenant_integrity.test.ts:531:      await assertFails(db.collection('shops').doc('shop_1').get());
tools\src\cross_tenant_integrity.test.ts:548:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:550:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:566:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:568:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:584:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:586:          .collection('theme')
tools\src\cross_tenant_integrity.test.ts:596:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
tools\src\cross_tenant_integrity.test.ts:644:              .collection('shops')
tools\src\cross_tenant_integrity.test.ts:646:              .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:666:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:668:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:692:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:694:            .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:711:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:713:            .collection('theme')
tools\src\cross_tenant_integrity.test.ts:739:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:741:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:762:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:764:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:780:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:782:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:795:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:797:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:815:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:817:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:828:        db.collection('shops').doc('shop_0').collection('feedback').get(),
tools\src\cross_tenant_integrity.test.ts:835:        db.collection('shops').doc('shop_1').collection('feedback').get(),
tools\src\cross_tenant_integrity.test.ts:845:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:847:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:866:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:868:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:887:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:889:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:906:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:908:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:918:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:920:          .collection('feedback')
tools\src\cross_tenant_integrity.test.ts:937:        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
tools\src\cross_tenant_integrity.test.ts:944:        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
tools\src\cross_tenant_integrity.test.ts:960:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:962:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:980:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:982:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:991:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:993:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1021:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1023:          .collection('decisionCircle') // camelCase singular — must NOT be allowed
tools\src\cross_tenant_integrity.test.ts:1032:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1034:          .collection('decisionCircle')
tools\src\cross_tenant_integrity.test.ts:1047:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1049:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1067:        db.collection('system').doc('audit_results').get(),
tools\src\cross_tenant_integrity.test.ts:1079:        db.collection('system').doc('audit_results').get(),
tools\src\cross_tenant_integrity.test.ts:1098:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1100:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:1114:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1116:          .collection('udhaarLedger')
tools\src\cross_tenant_integrity.test.ts:1164:          db.collection('shops').doc('shop_0').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:1174:          db.collection('shops').doc('shop_1').collection(collection).get(),
tools\src\cross_tenant_integrity.test.ts:1181:      await assertSucceeds(db.collection('shops').doc('shop_2').get());
tools\src\cross_tenant_integrity.test.ts:1197:        db.collection('shops').doc('shop_0').collection('projects').add({
tools\src\cross_tenant_integrity.test.ts:1213:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1215:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:1225:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1227:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:1518:        db.collection('shops').doc('shop_0').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1530:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1543:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
tools\src\cross_tenant_integrity.test.ts:1556:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1558:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1568:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1570:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1583:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1585:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1600:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1602:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1617:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1619:          .collection('projects')
tools\src\cross_tenant_integrity.test.ts:1641:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1643:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1662:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1664:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1679:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1681:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1693:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1695:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1697:          .collection('messages')
tools\src\cross_tenant_integrity.test.ts:1717:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1719:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1721:          .collection('messages')
tools\src\cross_tenant_integrity.test.ts:1735:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1737:          .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:1739:          .collection('messages')
tools\src\cross_tenant_integrity.test.ts:1755:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1757:          .collection('customers')
tools\src\cross_tenant_integrity.test.ts:1768:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1770:          .collection('customers')
tools\src\cross_tenant_integrity.test.ts:1783:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:1785:          .collection('customers')
tools\src\cross_tenant_integrity.test.ts:1798:        db.collection('shops').doc('shop_0').collection('decision_circles').add({
tools\src\cross_tenant_integrity.test.ts:2019:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2021:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2031:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2033:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2044:          .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2046:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2180:            .collection('shops')
tools\src\cross_tenant_integrity.test.ts:2182:            .collection('chatThreads')
tools\src\cross_tenant_integrity.test.ts:2184:            .collection('messages')
tools\src\cross_tenant_integrity.test.ts:2203:          .collection('shops')
rg: operators\)|/operators: The system cannot find the path specified. (os error 3)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content tools/src/cross_tenant_integrity.test.ts; for($i=276;$i -le 294;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content functions/src/provision_new_shop.ts; for($i=150;$i -le 240;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content tools/src/re-provision-operator.ts; for($i=35;$i -le 70;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 395ms:
 276:           completed: false,
 277:           createdAt: new Date(),
 278:         });
 279: 
 280:       // /shops/{shopId}/operators â€” shop-scoped subcollection (distinct from
 281:       // the top-level /operators/{uid} collection seeded above).
 282:       await db
 283:         .collection('shops')
 284:         .doc(shopId)
 285:         .collection('operators')
 286:         .doc(`op-${shopId}-owner`)
 287:         .set({
 288:           uid: `op-${shopId}-owner`,
 289:           shopId,
 290:           role: 'bhaiya',
 291:         });
 292:     }
 293: 
 294:     // WS5.3 seed â€” global system doc. Written via Admin SDK (rules-disabled)
 150:         .collection('system')
 151:         .doc('shop_provisioning_log')
 152:         .collection(slug)
 153:         .add({
 154:           provisionedAt: admin.firestore.FieldValue.serverTimestamp(),
 155:           slug,
 156:           ownerUid,
 157:           ownerEmail,
 158:           brandName,
 159:           callerUid: request.auth.uid,
 160:         });
 161:     } catch (err) {
 162:       logger.error('provisionNewShop: audit log write failed (non-fatal)', {
 163:         slug,
 164:         error: err instanceof Error ? err.message : String(err),
 165:       });
 166:     }
 167: 
 168:     logger.info('provisionNewShop: done', { slug, ownerUid });
 169: 
 170:     return { success: true, shopId: slug };
 171:   },
 172: );
 173: 
 174: 
 175: 
 176: 
 177: 
 178: 
 179: 
 180: 
 181: 
 182: 
 183: 
 184: 
 185: 
 186: 
 187: 
 188: 
 189: 
 190: 
 191: 
 192: 
 193: 
 194: 
 195: 
 196: 
 197: 
 198: 
 199: 
 200: 
 201: 
 202: 
 203: 
 204: 
 205: 
 206: 
 207: 
 208: 
 209: 
 210: 
 211: 
 212: 
 213: 
 214: 
 215: 
 216: 
 217: 
 218: 
 219: 
 220: 
 221: 
 222: 
 223: 
 224: 
 225: 
 226: 
 227: 
 228: 
 229: 
 230: 
 231: 
 232: 
 233: 
 234: 
 235: 
 236: 
 237: 
 238: 
 239: 
 240: 
  35:   const user = await admin.auth().getUserByEmail(EMAIL);
  36:   const uid = user.uid;
  37:   console.log(`   UID: ${uid}`);
  38:   console.log(`   Providers: ${user.providerData.map((p) => p.providerId).join(', ')}`);
  39: 
  40:   console.log(`\nðŸ” Setting custom claims: {shopId: '${SHOP}', role: '${ROLE}'}...`);
  41:   await admin.auth().setCustomUserClaims(uid, { shopId: SHOP, role: ROLE });
  42:   console.log('   Claims set âœ“');
  43: 
  44:   console.log(`\nðŸ“ Upserting operator doc /shops/${SHOP}/operators/${uid}...`);
  45:   await db
  46:     .collection('shops')
  47:     .doc(SHOP)
  48:     .collection('operators')
  49:     .doc(uid)
  50:     .set(
  51:       {
  52:         uid,
  53:         shopId: SHOP,
  54:         email: EMAIL,
  55:         displayName: user.displayName ?? user.email ?? EMAIL,
  56:         role: ROLE,
  57:         joinedAt: admin.firestore.FieldValue.serverTimestamp(),
  58:         googleProviderId: user.providerData.find((p) => p.providerId === 'google.com')?.uid ?? null,
  59:       },
  60:       { merge: true },
  61:     );
  62:   console.log('   Operator doc upserted âœ“');
  63: 
  64:   console.log('\nâœ… DONE. Token refresh will apply within ~1 minute.');
  65:   console.log('   Ask the operator to sign out and sign in again if needed.');
  66:   process.exit(0);
  67: }
  68: 
  69: run().catch((err) => {
  70:   console.error('\nâŒ Failed:', err.message || err);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content functions/src/provision_new_shop.ts; for($i=80;$i -le 150;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 364ms:
  80:       throw new HttpsError('invalid-argument', 'ownerEmail is required.');
  81:     }
  82: 
  83:     const { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail } = data;
  84:     const whatsappNumberE164 = data.whatsappNumberE164 ?? null;
  85:     const upiVpa = data.upiVpa ?? null;
  86: 
  87:     const db = admin.firestore();
  88:     const shopRef = db.collection('shops').doc(slug);
  89: 
  90:     const existingSnap = await shopRef.get();
  91:     if (existingSnap.exists) {
  92:       logger.info('provisionNewShop: idempotent return â€” shop already exists', {
  93:         slug,
  94:         callerUid: request.auth.uid,
  95:       });
  96:       return { exists: true, shopId: slug };
  97:     }
  98: 
  99:     logger.info('provisionNewShop: provisioning new shop', {
 100:       slug,
 101:       ownerUid,
 102:       callerUid: request.auth.uid,
 103:     });
 104: 
 105:     const batch = db.batch();
 106: 
 107:     // (a) /shops/{slug}
 108:     batch.set(shopRef, {
 109:       shopId: slug,
 110:       brandName,
 111:       brandNameDevanagari,
 112:       ownerUid,
 113:       ownerEmail,
 114:       shopLifecycle: 'active',
 115:       createdAt: admin.firestore.FieldValue.serverTimestamp(),
 116:     });
 117: 
 118:     // (b) /shops/{slug}/theme/current
 119:     batch.set(shopRef.collection('theme').doc('current'), {
 120:       primaryColor: '#6B3410',
 121:       accentColor: '#A0522D',
 122:       whatsappNumberE164,
 123:       upiVpa,
 124:       brandName,
 125:       brandNameDevanagari,
 126:       version: 1,
 127:     });
 128: 
 129:     // (c) /shops/{slug}/operators/{ownerUid}
 130:     batch.set(shopRef.collection('operators').doc(ownerUid), {
 131:       uid: ownerUid,
 132:       shopId: slug,
 133:       role: 'bhaiya',
 134:       displayName: brandName,
 135:       email: ownerEmail,
 136:       joinedAt: admin.firestore.FieldValue.serverTimestamp(),
 137:     });
 138: 
 139:     await batch.commit();
 140: 
 141:     // (d) Custom claims
 142:     await admin.auth().setCustomUserClaims(ownerUid, {
 143:       shopId: slug,
 144:       role: 'bhaiya',
 145:     });
 146: 
 147:     // (e) Audit trail â€” best-effort, never blocks the success return.
 148:     try {
 149:       await db
 150:         .collection('system')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "firestoreWritesBlocked|killSwitchActive|featureFlags" -n firestore.rules functions/src apps packages | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
firestore.rules:211:      // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
firestore.rules:214:      match /featureFlags/{flagId} {
functions/src\phone_auth_quota_monitor.ts:31:const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
functions/src\phone_auth_quota_monitor.ts:147:/// Update featureFlags/runtime for a specific list of shops.
functions/src\multi_tenant_audit.ts:32:const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
functions/src\multi_tenant_audit.ts:206:      // Flip firestoreWritesBlocked on every active shop so writes stop while
functions/src\multi_tenant_audit.ts:238:/// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
functions/src\multi_tenant_audit.ts:239:/// shop's /shops/{shopId}/featureFlags/runtime doc. Mirrors kill_switch.ts
functions/src\multi_tenant_audit.ts:261:          killSwitchActive: true,
functions/src\multi_tenant_audit.ts:262:          firestoreWritesBlocked: true,
functions/src\media_cost_monitor.ts:9://     - At 100%: flip cloudinaryUploadsBlocked = true in featureFlags/runtime
functions/src\media_cost_monitor.ts:13://     - At 100%: flip cloudinaryUploadsBlocked = true in featureFlags/runtime
functions/src\media_cost_monitor.ts:38:const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
functions/src\kill_switch.ts:30:// active shop's `featureFlags/runtime` document within the function's
functions/src\kill_switch.ts:67:/// `firestore.rules:featureFlags` sub-collection scope.
functions/src\kill_switch.ts:68:const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
functions/src\kill_switch.ts:88:///     shop's `featureFlags/runtime` document:
functions/src\kill_switch.ts:89:///       - killSwitchActive → true
functions/src\kill_switch.ts:91:///       - firestoreWritesBlocked → true
functions/src\kill_switch.ts:218:/// Iterate every active shop and flip its `featureFlags/runtime` flags to
functions/src\kill_switch.ts:250:          killSwitchActive: true,
functions/src\kill_switch.ts:252:          firestoreWritesBlocked: true,
packages\lib_core\README.md:82:- **Firestore `onSnapshot`** (`kill_switch_listener.dart`) — real-time billable kill-switch flags at `/shops/{shopId}/featureFlags/runtime`: `killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`.
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:9://   - Master killSwitchActive implies all sub-kills (cloudinary, firestore)
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:14://   - Shop-scoped path: /shops/{shopId}/featureFlags/runtime
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:34:          .collection('featureFlags')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:148:          'killSwitchActive': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:150:          'firestoreWritesBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:165:      test('uses canonical shop-scoped path featureFlags/runtime', () async {
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:180:          reason: 'listener should ignore writes outside featureFlags/runtime',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:215:      test('master killSwitchActive implies cloudinary AND firestore blocked',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:219:          'killSwitchActive': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:221:          'firestoreWritesBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:261:          'firestoreWritesBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:269:        expect(emitted.last.firestoreWritesBlocked, isTrue);
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:2:// RuntimeFeatureFlags — Freezed model for /shops/{shopId}/featureFlags/runtime.
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:43:    @Default(false) bool killSwitchActive,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:51:    @Default(false) bool firestoreWritesBlocked,
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:3:// /shops/{shopId}/featureFlags/runtime document.
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:26:/// Watches `/shops/{shopId}/featureFlags/runtime` and caches the latest
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:136:  bool get isKillSwitchActive => _current.killSwitchActive;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:142:      _current.killSwitchActive || _current.cloudinaryUploadsBlocked;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:147:      _current.killSwitchActive || _current.firestoreWritesBlocked;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:182:        .collection('featureFlags')
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:189:            'no featureFlags/runtime doc for $_shopId yet — using safe defaults',
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:204:              'killSwitch=${_current.killSwitchActive} '
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:206:              'firestore=${_current.firestoreWritesBlocked}',
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:210:              'failed to parse featureFlags/runtime for $_shopId: $e\n$st',
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:223:          'featureFlags/runtime onSnapshot error for $_shopId: $error\n$st',
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:48:  bool get killSwitchActive =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:49:      _remoteConfig.getBool(FeatureFlags.killSwitchActive);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:52:  bool get firestoreWritesBlocked =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:53:      _remoteConfig.getBool(FeatureFlags.firestoreWritesBlocked);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:73:    this.killSwitchActive = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:75:    this.firestoreWritesBlocked = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:100:  bool killSwitchActive;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:104:  bool firestoreWritesBlocked;
packages\lib_core\lib\src\feature_flags\feature_flags.dart:57:  static const String killSwitchActive = 'kill_switch_active';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:60:  static const String firestoreWritesBlocked = 'firestore_writes_blocked';
packages\lib_core\test\adapters\media_store_default_test.dart:119:        'throws MediaStoreErrorCode.killSwitchActive when kill-switch probe returns true',
packages\lib_core\test\adapters\media_store_default_test.dart:137:                MediaStoreErrorCode.killSwitchActive,
packages\lib_core\test\adapters\media_store_default_test.dart:165:            expect(e.code, MediaStoreErrorCode.killSwitchActive);
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:181:              CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel.dart:109:  killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel.dart:179:  ///   - [CommsChannelErrorCode.killSwitchActive]
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:105:        CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:177:        CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\media_store.dart:123:  killSwitchActive,
packages\lib_core\lib\src\adapters\media_store.dart:182:  ///   - [MediaStoreErrorCode.killSwitchActive] — `cloudinary_uploads_blocked` is true
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:83:        MediaStoreErrorCode.killSwitchActive,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=190;$i -le 225;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }; $lines=Get-Content functions/src/kill_switch.ts; for($i=1;$i -le 110;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 391ms:
 190:     // Anonymous users don't have shopId custom claims, but they need read
 191:     // access for onboarding (B1.1) and browsing (B1.4/B1.5).
 192:     // -------------------------------------------------------------------------
 193: 
 194:     match /shops/{shopId} {
 195:       allow read: if isSignedIn();
 196:       allow create: if false; // shops are created server-side via admin SDK
 197:       allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
 198:       allow delete: if false;
 199: 
 200:       // ---------------------------------------------------------------------
 201:       // /shops/{shopId}/theme/{docId} â€” ShopThemeTokens current doc
 202:       // Read by customer app at onboarding, written by shopkeeper settings.
 203:       // ---------------------------------------------------------------------
 204: 
 205:       match /theme/{themeDocId} {
 206:         allow read: if isSignedIn();
 207:         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
 208:       }
 209: 
 210:       // ---------------------------------------------------------------------
 211:       // /shops/{shopId}/featureFlags/{flagId} â€” Remote Config mirror
 212:       // ---------------------------------------------------------------------
 213: 
 214:       match /featureFlags/{flagId} {
 215:         allow read: if isSignedIn();
 216:         allow write: if false; // managed via Remote Config console only
 217:       }
 218: 
 219:       // ---------------------------------------------------------------------
 220:       // Sub-collections expand in Sprints 2â€“6 as stories ship:
 221:       //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
 222:       //
 223:       // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
 224:       // shared models repos target these four sub-collections:
 225:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
   1: // =============================================================================
   2: // killSwitchOnBudgetAlert â€” PRD I6.8 + SAD v1.0.4 Â§7 Function 1.
   3: //
   4: // The Triple Zero safety rail (ADR-007). Subscribes to the Google Cloud
   5: // Billing budget-alerts Pub/Sub topic and automatically disables billable
   6: // operations when the $1/month Blaze budget cap is approached or breached.
   7: //
   8: // Per Brief Â§8 Constraint 3 + ADR-007: the $1 cap is a SAFETY RAIL against
   9: // SMS pumping, runaway queries, or config errors â€” NOT an expected spend.
  10: // Real operation at one-shop scale should cost $0.00 across an entire
  11: // month. Any trigger of this function is an incident.
  12: //
  13: // Wiring (one-time setup per environment, not automated):
  14: //
  15: // 1. Cloud Billing console â†’ create budget at $1 USD on the Firebase
  16: //    project's billing account.
  17: // 2. Budget â†’ "Manage notifications" â†’ add Pub/Sub topic named
  18: //    `budget-alerts` in the same GCP project.
  19: // 3. Alert thresholds at 10% / 50% / 100% of budget.
  20: // 4. Deploy this function: `firebase deploy --only functions --project
  21: //    yugma-dukaan-dev`.
  22: // 5. Verify the function is subscribed by inspecting the topic's
  23: //    subscribers in Pub/Sub console.
  24: //
  25: // Documented in `docs/runbook/staging-setup.md` Â§6 + `docs/runbook/
  26: // kill-switch-response.md` (Phase 2.x follow-up runbook).
  27: //
  28: // Test coverage: see `functions/test/kill_switch.test.ts`. The critical
  29: // invariant is that 100% threshold writes the kill-switch flags to every
  30: // active shop's `featureFlags/runtime` document within the function's
  31: // 60-second timeout, honoring the PRD I6.7 AC #7 <5s client-propagation
  32: // contract transitively via the onSnapshot listeners already shipped in
  33: // Phase 1.3.
  34: //
  35: // Deploy history:
  36: //   - 2026-04-11 initial deploy: failed at Cloud Build (IAM propagation race)
  37: //   - 2026-04-11 rollback: clean
  38: //   - 2026-04-12 redeploy with --force: successful
  39: //   - 2026-04-12 follow-up redeploy: refresh runtime credentials post datastore.user IAM grant
  40: //   - 2026-04-12 Firestore region migration: nam5 â†’ asia-south1 (Mumbai). DB deleted + recreated, rules redeployed, I6.8 sanity-tested clean.
  41: // =============================================================================
  42: 
  43: import * as admin from 'firebase-admin';
  44: import { onMessagePublished } from 'firebase-functions/v2/pubsub';
  45: import { logger } from 'firebase-functions/v2';
  46: 
  47: /// Shape of the Cloud Billing budget alert payload (abbreviated â€” we only
  48: /// consume the fields we need for threshold math).
  49: ///
  50: /// Reference:
  51: /// https://cloud.google.com/billing/docs/how-to/budgets-programmatic-notifications
  52: interface BudgetAlertMessage {
  53:   /// Budget display name (e.g., "yugma-dukaan-dev $1 cap").
  54:   budgetDisplayName: string;
  55:   /// Actual cost accrued in the current billing period, in USD.
  56:   costAmount: number;
  57:   /// Budgeted cost for the period, in USD.
  58:   budgetAmount: number;
  59:   /// Currency code (always 'USD' for our setup).
  60:   currencyCode: string;
  61:   /// Type of the alert â€” 'FORECASTED_SPEND' or 'ACTUAL_SPEND'.
  62:   alertThresholdExceeded?: number;
  63: }
  64: 
  65: /// Canonical runtime-flags document path per Phase 1.3
  66: /// `KillSwitchListener` contract. Matches the deployed
  67: /// `firestore.rules:featureFlags` sub-collection scope.
  68: const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
  69: const RUNTIME_FLAGS_DOC_ID = 'runtime';
  70: 
  71: /// Audit log path for budget alert history.
  72: const AUDIT_COLLECTION = 'system';
  73: const AUDIT_DOC_ID = 'budget_alerts';
  74: const AUDIT_HISTORY_SUBCOLLECTION = 'history';
  75: 
  76: /// Audit trail UID â€” identifies kill-switch writes in the
  77: /// `updatedByUid` field so operators can distinguish automatic flips
  78: /// from manual Settings changes.
  79: const KILL_SWITCH_AUDIT_UID = 'system_kill_switch';
  80: 
  81: /// Subscribes to the Cloud Billing budget-alerts Pub/Sub topic and
  82: /// responds to threshold crossings.
  83: ///
  84: /// Behavior:
  85: ///   - Always logs the alert to `/system/budget_alerts/history/{auto-id}`
  86: ///   - At â‰¥50% threshold: logs warning + (future) FCM notification to operators
  87: ///   - At â‰¥100% threshold: flips the kill-switch flags in every active
  88: ///     shop's `featureFlags/runtime` document:
  89: ///       - killSwitchActive â†’ true
  90: ///       - cloudinaryUploadsBlocked â†’ true
  91: ///       - firestoreWritesBlocked â†’ true
  92: ///       - otpAtCommitEnabled â†’ false
  93: ///       - authProviderStrategy â†’ 'upi_only'
  94: ///       - updatedAt â†’ serverTimestamp
  95: ///       - updatedByUid â†’ 'system_kill_switch'
  96: ///
  97: /// The Phase 1.3 `KillSwitchListener` in lib_core reads these flags via
  98: /// Firestore `onSnapshot` with <5s propagation, so adapter short-circuits
  99: /// activate on customer devices within seconds of this function firing.
 100: export const killSwitchOnBudgetAlert = onMessagePublished(
 101:   {
 102:     topic: 'budget-alerts',
 103:     region: 'asia-south1',
 104:     memory: '256MiB',
 105:     timeoutSeconds: 60,
 106:     retry: false,
 107:   },
 108:   async (event) => {
 109:     // Parse the Pub/Sub message. Cloud Billing publishes a base64-encoded
 110:     // JSON payload; the Functions SDK exposes both the raw bytes and a

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content functions/src/kill_switch.ts; for($i=218;$i -le 266;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 373ms:
 218: /// Iterate every active shop and flip its `featureFlags/runtime` flags to
 219: /// the kill-switch state. Uses a write batch per 500-shop chunk to respect
 220: /// Firestore's batch size limit.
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "otpAtCommitEnabled|authProviderStrategy|firestoreWritesBlocked|isFirestoreBlocked|killSwitchActive" -n apps packages | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 388ms:
packages\lib_core\README.md:82:- **Firestore `onSnapshot`** (`kill_switch_listener.dart`) — real-time billable kill-switch flags at `/shops/{shopId}/featureFlags/runtime`: `killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`.
packages\lib_core\test\adapters\media_store_default_test.dart:119:        'throws MediaStoreErrorCode.killSwitchActive when kill-switch probe returns true',
packages\lib_core\test\adapters\media_store_default_test.dart:137:                MediaStoreErrorCode.killSwitchActive,
packages\lib_core\test\adapters\media_store_default_test.dart:165:            expect(e.code, MediaStoreErrorCode.killSwitchActive);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:9://   - Master killSwitchActive implies all sub-kills (cloudinary, firestore)
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:56:        expect(listener.isFirestoreBlocked, isFalse);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:57:        expect(listener.authProviderStrategy, equals('firebase'));
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:148:          'killSwitchActive': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:150:          'firestoreWritesBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:151:          'authProviderStrategy': 'firebase',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:154:          'otpAtCommitEnabled': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:161:        expect(listener.isFirestoreBlocked, isFalse);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:215:      test('master killSwitchActive implies cloudinary AND firestore blocked',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:219:          'killSwitchActive': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:221:          'firestoreWritesBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:235:          listener.isFirestoreBlocked,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:261:          'firestoreWritesBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:269:        expect(emitted.last.firestoreWritesBlocked, isTrue);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:318:        expect(listener.isFirestoreBlocked, isFalse);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:319:        expect(listener.authProviderStrategy, equals('firebase'));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:181:              CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel.dart:109:  killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel.dart:179:  ///   - [CommsChannelErrorCode.killSwitchActive]
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:43:    @Default(false) bool killSwitchActive,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:51:    @Default(false) bool firestoreWritesBlocked,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:59:    @Default('firebase') String authProviderStrategy,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:73:    @Default(true) bool otpAtCommitEnabled,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:83:        MediaStoreErrorCode.killSwitchActive,
packages\lib_core\lib\src\feature_flags\remote_config_loader.dart:38:    FeatureFlags.otpAtCommitEnabled: true,
packages\lib_core\lib\src\adapters\media_store.dart:123:  killSwitchActive,
packages\lib_core\lib\src\adapters\media_store.dart:182:  ///   - [MediaStoreErrorCode.killSwitchActive] — `cloudinary_uploads_blocked` is true
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:49:///   isWriteKillSwitchActive: () => listener.isFirestoreBlocked,
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:136:  bool get isKillSwitchActive => _current.killSwitchActive;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:142:      _current.killSwitchActive || _current.cloudinaryUploadsBlocked;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:146:  bool get isFirestoreBlocked =>
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:147:      _current.killSwitchActive || _current.firestoreWritesBlocked;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:151:  String get authProviderStrategy => _current.authProviderStrategy;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:162:  bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:204:              'killSwitch=${_current.killSwitchActive} '
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:206:              'firestore=${_current.firestoreWritesBlocked}',
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:22:  String get authProviderStrategy =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:23:      _remoteConfig.getString(FeatureFlags.authProviderStrategy);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:36:  bool get otpAtCommitEnabled =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:37:      _remoteConfig.getBool(FeatureFlags.otpAtCommitEnabled);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:48:  bool get killSwitchActive =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:49:      _remoteConfig.getBool(FeatureFlags.killSwitchActive);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:52:  bool get firestoreWritesBlocked =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:53:      _remoteConfig.getBool(FeatureFlags.firestoreWritesBlocked);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:63:    this.authProviderStrategy = 'firebase',
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:68:    this.otpAtCommitEnabled = true,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:73:    this.killSwitchActive = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:75:    this.firestoreWritesBlocked = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:80:  String authProviderStrategy;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:90:  bool otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:100:  bool killSwitchActive;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:104:  bool firestoreWritesBlocked;
packages\lib_core\lib\src\feature_flags\feature_flags.dart:14:  static const String authProviderStrategy = 'auth_provider_strategy';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:35:  static const String otpAtCommitEnabled = 'otp_at_commit_enabled';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:57:  static const String killSwitchActive = 'kill_switch_active';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:60:  static const String firestoreWritesBlocked = 'firestore_writes_blocked';
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:105:        CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:177:        CommsChannelErrorCode.killSwitchActive,
apps\customer_app\lib\features\project\commit_controller.dart:9://   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
apps\customer_app\lib\features\project\commit_controller.dart:131:    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
apps\customer_app\lib\features\project\commit_controller.dart:132:    // For Walking Skeleton, otpAtCommitEnabled defaults to true via

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:25:47.652061Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (diff --git a/do...ach_response.md:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (index 3a4117f..f515430 100644:PSObject) [Get-Content], ParameterBindin 
   gException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (--- a/docs/runb...ach_response.md:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+++ b/docs/runb...ach_response.md:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (@@ -21,12 +21,1...y Firestore doc:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | Channel | Signal |:PSObject) [Get-Content], ParameterBindingExcepti 
   on
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( |---|---|:PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (-| **`multiTena..._0_mutated`). |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **`multiTena..._0_mutated`). |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **FCM push t...fected shops. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **`/system/b... and to whom. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **Auto kill-...y within ~5s. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | **CI gate fa...path-filter). |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | **Customer /...il disproven. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | **Firestore ...omalous data. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (-Per drift §15....at 09:00 IST.**:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+Drift §15.3.I ...ard auth flow).:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( ---:PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 

 exited 1 in 536ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (diff --git a/do...ach_response.md:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (index 3a4117f..f515430 100644:PSObject) [Get-Content], ParameterBindin 
   gException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (--- a/docs/runb...ach_response.md:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+++ b/docs/runb...ach_response.md:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (@@ -21,12 +21,1...y Firestore doc:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | Channel | Signal |:PSObject) [Get-Content], ParameterBindingExcepti 
   on
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( |---|---|:PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (-| **`multiTena..._0_mutated`). |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **`multiTena..._0_mutated`). |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **FCM push t...fected shops. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **`/system/b... and to whom. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+| **Auto kill-...y within ~5s. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | **CI gate fa...path-filter). |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | **Customer /...il disproven. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( | **Firestore ...omalous data. |:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (-Per drift §15....at 09:00 IST.**:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: (+Drift §15.3.I ...ard auth flow).:PSObject) [Get-Content], ParameterBi 
   ndingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( ---:PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 
cat : The input object cannot be bound to any parameters for the command either because the command does not take 
pipeline input or the input and its properties do not match any of the parameters that take pipeline input.
At line:2 char:101
+ ... 50ccaba2378497c -- docs/runbook/multi_tenant_breach_response.md | cat
+                                                                       ~~~
    + CategoryInfo          : InvalidArgument: ( :PSObject) [Get-Content], ParameterBindingException
    + FullyQualifiedErrorId : InputObjectNotBound,Microsoft.PowerShell.Commands.GetContentCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "firebase_messaging|FirebaseMessaging|fcmToken" apps/shopkeeper_app apps/customer_app packages/lib_core -n' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:25:54.671134Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.3 seconds
Output:

 exited 1 in 340ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 368ms:
?? .codex-review/
?? docs/prod-readiness-sessions/
?? docs/production-readiness-review-2026-05-06.md
?? docs/reviews/codex-phase-A-prod-readiness-r1.md
?? docs/reviews/codex-phase-A-prod-readiness-r2.md
?? docs/reviews/codex-phase-A-prod-readiness-r3.md
?? docs/reviews/codex-phase-A-prod-readiness-r4.md
?? docs/reviews/codex-phase-A-prod-readiness-r5.md
?? docs/reviews/codex-phase-A-prod-readiness-r6.md
?? docs/reviews/codex-phase-A-prod-readiness-r7.md
?? docs/reviews/codex-phase-A-prod-readiness-r8.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 1b92e3b52a6eecc6a7c60bee650ccaba2378497c' in C:\Alok\Business Projects\Almira-Project
2026-05-07T17:26:06.711999Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
docs/legal/shopkeeper-play-store-listing-v0.2.md:3: trailing whitespace.
+**Version:** v0.2 prod-prep draft  
docs/legal/shopkeeper-play-store-listing-v0.2.md:4: trailing whitespace.
+**Date:** 2026-05-06  
docs/legal/shopkeeper-play-store-listing-v0.2.md:5: trailing whitespace.
+**App:** Shopkeeper app  
docs/legal/shopkeeper-play-store-listing-v0.2.md:6: trailing whitespace.
+**Package name:** `ai.yugmalabs.dukaan.ops`  
docs/legal/shopkeeper-play-store-listing-v0.2.md:7: trailing whitespace.
+**Recommended first release track:** Closed testing or controlled production rollout  
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 366ms:
docs/legal/shopkeeper-play-store-listing-v0.2.md:3: trailing whitespace.
+**Version:** v0.2 prod-prep draft  
docs/legal/shopkeeper-play-store-listing-v0.2.md:4: trailing whitespace.
+**Date:** 2026-05-06  
docs/legal/shopkeeper-play-store-listing-v0.2.md:5: trailing whitespace.
+**App:** Shopkeeper app  
docs/legal/shopkeeper-play-store-listing-v0.2.md:6: trailing whitespace.
+**Package name:** `ai.yugmalabs.dukaan.ops`  
docs/legal/shopkeeper-play-store-listing-v0.2.md:7: trailing whitespace.
+**Recommended first release track:** Closed testing or controlled production rollout  
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "Future<.*> (addSku|removeLineItem|updateQuantity|undoRemoveLineItem|cancelDraft)" -n apps/customer_app/lib/features/project/draft_controller.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 332ms:
125:  Future<bool> addSku(InventorySku sku) async {
162:  Future<void> removeLineItem(String lineItemId) async {
190:  Future<void> updateQuantity(String lineItemId, int newQuantity) async {
220:  Future<void> undoRemoveLineItem(LineItem item) async {
238:  Future<void> cancelDraft() async {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/marketing_site/src/layouts/BaseLayout.astro; for($i=80;$i -le 160;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 382ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path=Resolve-Path apps/customer_app/lib/features/auth/consent_repo.dart; Write-Output $path; $lines=Get-Content $path; for($i=112;$i -le 126;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:

Path                                                                                          
----                                                                                          
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart
 112:           // timestamp â€” identical-value merge means this field is a no-op on
 113:           // docs that already have it.
 114:           'createdAt': FieldValue.serverTimestamp(),
 115:         },
 116:         SetOptions(merge: true),
 117:       );
 118:     } on FirebaseException catch (e) {
 119:       // Non-fatal â€” the consent sub-doc write below is what DPDP cares about.
 120:       debugPrint('[ConsentRepo] parent customer-doc seed skipped: $e');
 121:     }
 122: 
 123:     final hash = sha256.convert(utf8.encode(noticeText)).toString();
 124:     await _consentLogCollection(uid).add(<String, Object?>{
 125:       'version': version,
 126:       'noticeHash': hash,



codex
The invoice sharing change introduces an unsafe BuildContext use after an async gap that can fail CI analysis and cause runtime errors. The consent evidence hash also does not correspond to the exact displayed notice text.

Full review comments:

- [P1] Guard the context after loading invoice fonts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:427-427
  After this new `await`, a user can leave the order detail screen while the font assets are loading, but the code then still calls `ProviderScope.containerOf(context)` without a fresh `context.mounted` check. With `use_build_context_synchronously` enabled this should also fail analysis; add `if (!context.mounted) return;` after the font load before using `context` again.

- [P2] Hash the same notice text that is displayed — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:123-123
  The consent sheet displays `kDpdpConsentNoticeText.trim()`, but this hashes the raw triple-quoted string, which includes leading/trailing newlines that the user never sees. When an audit recomputes `noticeHash` from the rendered notice or the documented copy, these valid consent rows will not match; hash the same trimmed/normalized text used for display.
2026-05-07T17:27:28.809184Z ERROR codex_core::session: failed to record rollout items: thread 019e0369-ccfa-72f1-9867-97f67237270f not found
2026-05-07T17:27:29.029358Z ERROR codex_core::session: failed to record rollout items: thread 019e0369-cc6a-7171-b66d-aa6a4b10e0c1 not found
The invoice sharing change introduces an unsafe BuildContext use after an async gap that can fail CI analysis and cause runtime errors. The consent evidence hash also does not correspond to the exact displayed notice text.

Full review comments:

- [P1] Guard the context after loading invoice fonts — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:427-427
  After this new `await`, a user can leave the order detail screen while the font assets are loading, but the code then still calls `ProviderScope.containerOf(context)` without a fresh `context.mounted` check. With `use_build_context_synchronously` enabled this should also fail analysis; add `if (!context.mounted) return;` after the font load before using `context` again.

- [P2] Hash the same notice text that is displayed — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:123-123
  The consent sheet displays `kDpdpConsentNoticeText.trim()`, but this hashes the raw triple-quoted string, which includes leading/trailing newlines that the user never sees. When an audit recomputes `noticeHash` from the rendered notice or the documented copy, these valid consent rows will not match; hash the same trimmed/normalized text used for display.
