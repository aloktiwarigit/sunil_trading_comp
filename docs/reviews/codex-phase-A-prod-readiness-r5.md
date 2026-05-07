OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e0304-be92-7f41-bc15-f7b6a1012b02
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 955ms:
 .github/workflows/deploy-production.yml            |  23 +
 .github/workflows/marketing-ci.yml                 |  17 +
 .github/workflows/seed-prod-catalog.yml            | 124 ++++++
 .gitignore                                         |  10 +
 .../lib/features/auth/consent_repo.dart            | 150 +++++++
 .../lib/features/auth/dpdp_consent_sheet.dart      | 235 ++++++++++
 .../lib/features/orders/invoice_fonts.dart         |  75 ++++
 .../lib/features/orders/order_detail_screen.dart   |  25 +-
 .../lib/features/project/commit_screen.dart        | 108 ++++-
 apps/customer_app/pubspec.yaml                     |   7 +
 .../test/features/auth/dpdp_consent_test.dart      | 391 +++++++++++++++++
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
 apps/marketing_site/src/pages/privacy.astro        | 290 +++++++++++++
 apps/marketing_site/src/pages/terms.astro          | 240 +++++++++++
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
 functions/src/join_decision_circle.ts              |  10 +-
 functions/src/lib/breach_notifier.ts               | 160 +++++++
 functions/src/multi_tenant_audit.ts                | 102 ++++-
 functions/test/breach_notifier.test.ts             | 256 +++++++++++
 functions/test/firestore_backup.test.ts            | 254 +++++++++++
 functions/test/join_decision_circle.test.ts        | 112 ++++-
 functions/test/multi_tenant_audit.test.ts          | 316 ++++++++++++++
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
 tools/src/cross_tenant_integrity.test.ts           | 382 +++++++++++++++++
 tools/src/seed_prod_catalog.ts                     | 472 +++++++++++++++++++++
 73 files changed, 5899 insertions(+), 77 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .github/workflows/deploy-production.yml .github/workflows/marketing-ci.yml .github/workflows/seed-prod-catalog.yml functions/src/firestore_backup.ts functions/src/multi_tenant_audit.ts functions/src/join_decision_circle.ts functions/src/lib/breach_notifier.ts firestore.rules tools/src/seed_prod_catalog.ts apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/shopkeeper_app/lib/features/settings/settings_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 773ms:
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
diff --git a/apps/customer_app/lib/features/project/commit_screen.dart b/apps/customer_app/lib/features/project/commit_screen.dart
index 102b0ee..eff9939 100644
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
@@ -50,6 +62,95 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+      await ref
+          .read(commitControllerProvider(widget.projectId).notifier)
+          .startCommit();
+
+      // Belt-and-braces: if the OTP upgrade resolved a credential-already-in-use
+      // collision, the UID changed (anon → existing phone UID). Write a second
+      // consent row under the resolved UID so the phone account has its own
+      // DPDP evidence alongside the primary anon-UID row written above.
+      if (mounted) {
+        final resolvedUid =
+            ref.read(authProviderInstanceProvider).currentUser?.uid;
+        if (resolvedUid != null && resolvedUid != uid) {
+          try {
+            await ref.read(consentRepoProvider).recordConsent(
+                  shopId: shopId,
+                  uid: resolvedUid,
+                  version: kDpdpConsentNoticeVersion,
+                  noticeText: kDpdpConsentNoticeText,
+                );
+            ref.read(consentSessionMemoProvider).add('$shopId|$resolvedUid');
+          } catch (_) {
+            // Best-effort — primary consent row already written under anon UID.
+          }
+        }
+      }
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +301,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
diff --git a/functions/src/join_decision_circle.ts b/functions/src/join_decision_circle.ts
index 29bedf3..e87203e 100644
--- a/functions/src/join_decision_circle.ts
+++ b/functions/src/join_decision_circle.ts
@@ -205,11 +205,17 @@ export const joinDecisionCircle = onCall(
         // Legacy path (phone collision, no token): full account merge —
         // sourceUid is being deprecated. Move DC membership to destUid.
         if (!tokenPayload) {
+          // A3 (drift §15.1.X): canonical collection is `decision_circles`
+          // (snake_case plural — matches firestore.rules:920, customer-app
+          // draft_controller.dart, persona_toggle.dart, and the cross-tenant
+          // rules harness). Earlier `decisionCircle` (camelCase singular) was
+          // a ghost-collection write — Admin SDK bypassed rules so runtime
+          // succeeded, but no client read the path it produced.
           const sourceMemberRef = shopRef
-            .collection('decisionCircle')
+            .collection('decision_circles')
             .doc(sourceUid);
           const destMemberRef = shopRef
-            .collection('decisionCircle')
+            .collection('decision_circles')
             .doc(destUid);
 
           const sourceMemberSnap = await txn.get(sourceMemberRef);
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
diff --git a/tools/src/seed_prod_catalog.ts b/tools/src/seed_prod_catalog.ts
new file mode 100644
index 0000000..1a65791
--- /dev/null
+++ b/tools/src/seed_prod_catalog.ts
@@ -0,0 +1,472 @@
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
+  // 'uid' substring — exclude shopId (always system).
+  if (/uid/.test(keyLower) && k !== 'shopId') {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-Object -First 20 | ForEach-Object { $_.FullName }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 556ms:
C:\Alok\Business Projects\Almira-Project\.codex-review-passed
C:\Alok\Business Projects\Almira-Project\.firebaserc
C:\Alok\Business Projects\Almira-Project\.gitignore
C:\Alok\Business Projects\Almira-Project\analysis_options.yaml
C:\Alok\Business Projects\Almira-Project\CLAUDE.md
C:\Alok\Business Projects\Almira-Project\CONTRIBUTING.md
C:\Alok\Business Projects\Almira-Project\firebase.json
C:\Alok\Business Projects\Almira-Project\firestore-debug.log
C:\Alok\Business Projects\Almira-Project\firestore.indexes.json
C:\Alok\Business Projects\Almira-Project\firestore.rules
C:\Alok\Business Projects\Almira-Project\marketing-site-fixed.png
C:\Alok\Business Projects\Almira-Project\marketing-site-full.png
C:\Alok\Business Projects\Almira-Project\melos.yaml
C:\Alok\Business Projects\Almira-Project\melos_yugma_dukaan.iml
C:\Alok\Business Projects\Almira-Project\pubspec.lock
C:\Alok\Business Projects\Almira-Project\pubspec.yaml
C:\Alok\Business Projects\Almira-Project\README.md
C:\Alok\Business Projects\Almira-Project\review_1_landing.png
C:\Alok\Business Projects\Almira-Project\review_2_shortlist.png
C:\Alok\Business Projects\Almira-Project\review_3_budget.png

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/pubspec.yaml apps/shopkeeper_app/pubspec.yaml packages/lib_core/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 492ms:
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
diff --git a/apps/customer_app/lib/features/project/commit_screen.dart b/apps/customer_app/lib/features/project/commit_screen.dart
index 102b0ee..eff9939 100644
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
@@ -50,6 +62,95 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+      await ref
+          .read(commitControllerProvider(widget.projectId).notifier)
+          .startCommit();
+
+      // Belt-and-braces: if the OTP upgrade resolved a credential-already-in-use
+      // collision, the UID changed (anon → existing phone UID). Write a second
+      // consent row under the resolved UID so the phone account has its own
+      // DPDP evidence alongside the primary anon-UID row written above.
+      if (mounted) {
+        final resolvedUid =
+            ref.read(authProviderInstanceProvider).currentUser?.uid;
+        if (resolvedUid != null && resolvedUid != uid) {
+          try {
+            await ref.read(consentRepoProvider).recordConsent(
+                  shopId: shopId,
+                  uid: resolvedUid,
+                  version: kDpdpConsentNoticeVersion,
+                  noticeText: kDpdpConsentNoticeText,
+                );
+            ref.read(consentSessionMemoProvider).add('$shopId|$resolvedUid');
+          } catch (_) {
+            // Best-effort — primary consent row already written under anon UID.
+          }
+        }
+      }
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +301,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 629ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; $start=760; $end=900; for($i=$start;$i -le $end;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 552ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; $start=1; $end=150; for($i=$start;$i -le $end;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 651ms:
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
 141:     // Yugma Labs platform admin â€” issued only via Admin SDK to Yugma engineers.
 142:     // Never issued to shop-level operators (bhaiya/beta/munshi).
 143:     // Required for cross-shop audit reads at /system/*.
 144:     //
 145:     // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
 146:     // Phase 5B's callerShopId â€” `request.auth.token.yugmaAdmin` THROWS on
 147:     // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
 148:     // short-circuit on the new project-revert audit read rule and on the
 149:     // pre-existing /system/audit_results read rules. Defensive Map.get()
 150:     // returns false safely for tokens without the claim. No behavior change

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 740ms:
   1: // =============================================================================
   2: // DPDP consent bottom sheet (Phase A5).
   3: //
   4: // Hindi consent copy mirrors docs/legal/dpdp-consent-notice-v0.1.md lines
   5: // 38-59 verbatim. Implementation follows the spec at lines 63-74:
   6: //   - Bottom sheet (NOT full-screen modal)
   7: //   - Mukta 13sp body, color #666666
   8: //   - Max 60% of screen height (scrollable)
   9: //   - Primary CTA "OTP Confirm à¤•à¤°à¥‡à¤‚" â†’ returns true (consent granted)
  10: //   - Secondary CTA "à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚" â†’ returns false (browse-only)
  11: //
  12: // Override of spec line 71 ("tap outside = NOT consenting"): the A5 brief
  13: // requires isDismissible: false so users must make an explicit choice
  14: // (DPDP Â§6 evidentiary integrity â€” "withdrawal of consent" must be a
  15: // deliberate act, not an accidental dismiss).
  16: //
  17: // The notice text is exported as `kDpdpConsentNoticeText` so ConsentRepo
  18: // can hash it (sha256) into noticeHash for the persisted record.
  19: // =============================================================================
  20: 
  21: import 'package:flutter/material.dart';
  22: import 'package:flutter_riverpod/flutter_riverpod.dart';
  23: import 'package:lib_core/lib_core.dart';
  24: import 'package:url_launcher/url_launcher.dart';
  25: 
  26: /// Current notice version. Bump alongside any change to the visible text;
  27: /// the version is stored in the consent record so we can re-prompt users
  28: /// when the notice materially changes.
  29: const String kDpdpConsentNoticeVersion = 'v0.1';
  30: 
  31: /// Privacy policy URL displayed in the sheet footer. Hosted on the
  32: /// marketing site (Part B of the A5 plan creates the page).
  33: const String kPrivacyPolicyUrl =
  34:     'https://sunil-trading-company.yugmalabs.ai/privacy';
  35: 
  36: /// Hindi consent notice â€” matches docs/legal/dpdp-consent-notice-v0.1.md
  37: /// lines 40-56 verbatim. Hashed into the consent record so a future audit
  38: /// can prove which version of the notice the user actually saw.
  39: const String kDpdpConsentNoticeText = '''
  40: à¤†à¤—à¥‡ à¤¬à¤¢à¤¼à¤¨à¥‡ à¤¸à¥‡ à¤ªà¤¹à¤²à¥‡, à¤¯à¤¹ à¤œà¤¾à¤¨à¤¨à¤¾ à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ:
  41: 
  42: à¤œà¤¬ à¤†à¤ª à¤•à¥‹à¤ˆ à¤¸à¤¾à¤®à¤¾à¤¨ à¤–à¤¼à¤°à¥€à¤¦à¤¨à¥‡ à¤•à¤¾ à¤«à¤¼à¥ˆà¤¸à¤²à¤¾ à¤•à¤°à¤¤à¥‡ à¤¹à¥ˆà¤‚, à¤¤à¥‹ Yugma Dukaan à¤†à¤ªà¤•à¤¾ à¤«à¤¼à¥‹à¤¨ à¤¨à¤‚à¤¬à¤° à¤‡à¤¸à¤²à¤¿à¤ à¤®à¤¾à¤à¤—à¤¤à¤¾ à¤¹à¥ˆ:
  43: 1. à¤†à¤ªà¤•à¥€ à¤ªà¤¹à¤šà¤¾à¤¨ verify à¤•à¤°à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ â€” à¤à¤• SMS OTP à¤­à¥‡à¤œà¤•à¤°à¥¤ à¤¯à¤¹ à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¯à¤¹ à¤ªà¤•à¥à¤•à¤¾ à¤•à¤°à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ à¤¹à¥ˆ à¤•à¤¿ à¤†à¤ª à¤à¤• à¤…à¤¸à¤²à¥€ à¤‡à¤‚à¤¸à¤¾à¤¨ à¤¹à¥ˆà¤‚à¥¤
  44: 2. à¤¦à¥à¤•à¤¾à¤¨à¤¦à¤¾à¤° à¤¸à¥‡ à¤¸à¤‚à¤ªà¤°à¥à¤• à¤•à¥‡ à¤²à¤¿à¤ â€” à¤¤à¤¾à¤•à¤¿ à¤µà¥‹ à¤†à¤ªà¤¸à¥‡ delivery à¤•à¥€ à¤¬à¤¾à¤¤ à¤•à¤° à¤¸à¤•à¥‡à¤‚à¥¤
  45: 
  46: à¤¹à¤® à¤•à¥à¤¯à¤¾ à¤¨à¤¹à¥€à¤‚ à¤•à¤°à¤¤à¥‡:
  47: - à¤†à¤ªà¤•à¤¾ à¤¨à¤‚à¤¬à¤° à¤•à¤¿à¤¸à¥€ à¤µà¤¿à¤œà¥à¤žà¤¾à¤ªà¤¨ à¤¯à¤¾ marketing à¤•à¥‡ à¤²à¤¿à¤ à¤‡à¤¸à¥à¤¤à¥‡à¤®à¤¾à¤² à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹à¤¤à¤¾à¥¤
  48: - à¤†à¤ªà¤•à¤¾ à¤¨à¤‚à¤¬à¤° à¤•à¤¿à¤¸à¥€ à¤”à¤° à¤•à¤‚à¤ªà¤¨à¥€ à¤•à¥‹ à¤¨à¤¹à¥€à¤‚ à¤¦à¤¿à¤¯à¤¾ à¤œà¤¾à¤¤à¤¾ â€” à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤†à¤ªà¤•à¥‡ à¤¦à¥à¤•à¤¾à¤¨à¤¦à¤¾à¤° à¤•à¥‹à¥¤
  49: - à¤†à¤ªà¤•à¥€ UPI/payment à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤¹à¤® store à¤¨à¤¹à¥€à¤‚ à¤•à¤°à¤¤à¥‡à¥¤
  50: 
  51: à¤†à¤ªà¤•à¥‡ à¤…à¤§à¤¿à¤•à¤¾à¤°:
  52: - à¤†à¤ª à¤•à¤­à¥€ à¤­à¥€ à¤…à¤ªà¤¨à¤¾ data delete à¤•à¤°à¤µà¤¾ à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚ â€” data-privacy@yugmalabs.ai à¤ªà¤° email à¤•à¤°à¥‡à¤‚à¥¤
  53: - à¤†à¤ª à¤•à¤­à¥€ à¤­à¥€ app à¤›à¥‹à¤¡à¤¼à¤•à¤° consent à¤µà¤¾à¤ªà¤¸ à¤²à¥‡ à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤
  54: - à¤†à¤ª à¤ªà¥‚à¤› à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚ à¤•à¤¿ à¤¹à¤®à¤¾à¤°à¥‡ à¤ªà¤¾à¤¸ à¤†à¤ªà¤•à¤¾ à¤•à¥Œà¤¨ à¤¸à¤¾ data à¤¹à¥ˆà¥¤
  55: 
  56: "OTP Confirm à¤•à¤°à¥‡à¤‚" à¤¦à¤¬à¤¾à¤¨à¥‡ à¤¸à¥‡ à¤†à¤ª à¤Šà¤ªà¤° à¤²à¤¿à¤–à¥€ à¤¬à¤¾à¤¤à¥‹à¤‚ à¤¸à¥‡ à¤¸à¤¹à¤®à¤¤ à¤¹à¥‹à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤
  57: ''';
  58: 
  59: /// Show the DPDP consent bottom sheet and await the user's choice.
  60: ///
  61: /// Returns:
  62: ///   - `true` if the user tapped the primary CTA (consent granted)
  63: ///   - `false` if the user tapped the secondary CTA (browse-only)
  64: ///
  65: /// The sheet is non-dismissible â€” the future does not resolve until the
  66: /// user picks one of the two CTAs.
  67: Future<bool> showDpdpConsentSheet(
  68:   BuildContext context,
  69:   WidgetRef ref,
  70: ) async {
  71:   final result = await showModalBottomSheet<bool>(
  72:     context: context,
  73:     isDismissible: false,
  74:     enableDrag: false,
  75:     isScrollControlled: true,
  76:     useSafeArea: true,
  77:     backgroundColor: Theme.of(context).colorScheme.surface,
  78:     shape: const RoundedRectangleBorder(
  79:       borderRadius: BorderRadius.vertical(top: Radius.circular(YugmaRadius.lg)),
  80:     ),
  81:     builder: (sheetContext) => const _DpdpConsentSheet(),
  82:   );
  83:   return result ?? false;
  84: }
  85: 
  86: class _DpdpConsentSheet extends StatelessWidget {
  87:   const _DpdpConsentSheet();
  88: 
  89:   @override
  90:   Widget build(BuildContext context) {
  91:     final theme = context.yugmaTheme;
  92:     final mediaHeight = MediaQuery.of(context).size.height;
  93:     final maxHeight = mediaHeight * 0.6;
  94: 
  95:     // Spec lines 67-70: Mukta 13sp, color #666666.
  96:     const bodyTextStyle = TextStyle(
  97:       fontFamily: YugmaFonts.devaBody,
  98:       package: 'lib_core',
  99:       fontSize: 13.0,
 100:       color: Color(0xFF666666),
 101:       height: 1.55,
 102:     );
 103: 
 104:     return PopScope(
 105:       // Block Android system back-button dismissal â€” the user must explicitly
 106:       // pick a CTA so we have evidentiary integrity on the consent record.
 107:       canPop: false,
 108:       child: ConstrainedBox(
 109:         constraints: BoxConstraints(maxHeight: maxHeight),
 110:         child: Column(
 111:           mainAxisSize: MainAxisSize.min,
 112:           children: [
 113:             // Drag handle (visual cue only â€” drag is disabled by enableDrag: false).
 114:             Padding(
 115:               padding: const EdgeInsets.only(top: YugmaSpacing.s2),
 116:               child: Container(
 117:                 width: 36,
 118:                 height: 4,
 119:                 decoration: BoxDecoration(
 120:                   color: theme.shopDivider,
 121:                   borderRadius: BorderRadius.circular(2),
 122:                 ),
 123:               ),
 124:             ),
 125:             // Scrollable body.
 126:             Flexible(
 127:               child: SingleChildScrollView(
 128:                 padding: const EdgeInsets.fromLTRB(
 129:                   YugmaSpacing.s5,
 130:                   YugmaSpacing.s4,
 131:                   YugmaSpacing.s5,
 132:                   YugmaSpacing.s3,
 133:                 ),
 134:                 child: Column(
 135:                   crossAxisAlignment: CrossAxisAlignment.start,
 136:                   children: [
 137:                     Text(
 138:                       kDpdpConsentNoticeText.trim(),
 139:                       style: bodyTextStyle,
 140:                     ),
 141:                     const SizedBox(height: YugmaSpacing.s3),
 142:                     // Privacy policy footer link.
 143:                     InkWell(
 144:                       onTap: () async {
 145:                         final uri = Uri.parse(kPrivacyPolicyUrl);
 146:                         // Use launchUrl directly â€” canLaunchUrl returns false
 147:                         // for HTTPS on Android 11+ without an ACTION_VIEW query.
 148:                         await launchUrl(
 149:                           uri,
 150:                           mode: LaunchMode.externalApplication,
 151:                         );
 152:                       },
 153:                       child: Padding(
 154:                         padding: const EdgeInsets.symmetric(
 155:                           vertical: YugmaSpacing.s2,
 156:                         ),
 157:                         child: Text(
 158:                           'Privacy Policy (à¤ªà¥‚à¤°à¥€)',
 159:                           style: bodyTextStyle.copyWith(
 160:                             color: theme.shopPrimary,
 161:                             decoration: TextDecoration.underline,
 162:                           ),
 163:                         ),
 164:                       ),
 165:                     ),
 166:                   ],
 167:                 ),
 168:               ),
 169:             ),
 170:             // CTA bar â€” pinned to the bottom so it never scrolls off.
 171:             Container(
 172:               decoration: BoxDecoration(
 173:                 color: theme.shopSurface,
 174:                 border: Border(
 175:                   top: BorderSide(color: theme.shopDivider, width: 1),
 176:                 ),
 177:               ),
 178:               padding: const EdgeInsets.fromLTRB(
 179:                 YugmaSpacing.s4,
 180:                 YugmaSpacing.s3,
 181:                 YugmaSpacing.s4,
 182:                 YugmaSpacing.s4,
 183:               ),
 184:               child: SafeArea(
 185:                 top: false,
 186:                 child: Column(
 187:                   mainAxisSize: MainAxisSize.min,
 188:                   crossAxisAlignment: CrossAxisAlignment.stretch,
 189:                   children: [
 190:                     SizedBox(
 191:                       height: theme.tapTargetMin,
 192:                       child: ElevatedButton(
 193:                         onPressed: () => Navigator.of(context).pop(true),
 194:                         style: ElevatedButton.styleFrom(
 195:                           backgroundColor: theme.shopPrimary,
 196:                           foregroundColor: theme.shopTextOnPrimary,
 197:                           shape: RoundedRectangleBorder(
 198:                             borderRadius:
 199:                                 BorderRadius.circular(YugmaRadius.md),
 200:                           ),
 201:                           textStyle: TextStyle(
 202:                             fontFamily: theme.fontFamilyDevanagariBody,
 203:                             fontSize: theme.isElderTier ? 18.0 : 15.0,
 204:                             fontWeight: FontWeight.w700,
 205:                           ),
 206:                         ),
 207:                         child: const Text('OTP Confirm à¤•à¤°à¥‡à¤‚'),
 208:                       ),
 209:                     ),
 210:                     const SizedBox(height: YugmaSpacing.s2),
 211:                     SizedBox(
 212:                       height: theme.tapTargetMin,
 213:                       child: TextButton(
 214:                         onPressed: () => Navigator.of(context).pop(false),
 215:                         style: TextButton.styleFrom(
 216:                           foregroundColor: theme.shopTextSecondary,
 217:                           textStyle: TextStyle(
 218:                             fontFamily: theme.fontFamilyDevanagariBody,
 219:                             fontSize: theme.isElderTier ? 16.0 : 14.0,
 220:                             fontWeight: FontWeight.w600,
 221:                           ),
 222:                         ),
 223:                         child: const Text('à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚'),
 224:                       ),
 225:                     ),
 226:                   ],
 227:                 ),
 228:               ),
 229:             ),
 230:           ],
 231:         ),
 232:       ),
 233:     );
 234:   }
 235: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/customer_app/pubspec.yaml -Pattern 'url_launcher' -Context 1,1" in C:\Alok\Business Projects\Almira-Project
 succeeded in 617ms:

  apps\customer_app\pubspec.yaml:34:  # ---- UPI intent (C3.5 — free, no payment gateway) ----
> apps\customer_app\pubspec.yaml:35:  url_launcher: ^6.3.1
  apps\customer_app\pubspec.yaml:36:



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/firestore_backup.ts | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 677ms:
   1: // =============================================================================
   2: // firestoreBackup â€” Sprint A (prod-readiness gate A9, drift Â§15.2.X).
   3: //
   4: // Scheduled daily at 04:00 IST. Triggers a managed Firestore export of every
   5: // collection in the (default) database to a per-environment GCS bucket:
   6: //
   7: //   gs://{projectId}-firestore-backups/{YYYY-MM-DD}/
   8: //
   9: // The export is async â€” `exportDocuments()` returns a long-running operation
  10: // (LRO); we log the operation name and return. The actual export completion
  11: // is observable via the GCS bucket and `gcloud firestore operations list`.
  12: //
  13: // On every run we write an audit row to:
  14: //   /system/firestore_backups/history/{auto}
  15: //
  16: // shape:
  17: //   success â†’
  18: //     { startedAt, completedAt, durationMs, outputUri, operationName,
  19: //       projectId, executedByUid: 'system_firestore_backup' }
  20: //   failure â†’
  21: //     { startedAt, failedAt, durationMs, error, projectId,
  22: //       executedByUid: 'system_firestore_backup' }
  23: //
  24: // Why v1.FirestoreAdminClient (not admin.firestore().exportDocuments)?
  25: //   The data-plane Firestore client (firebase-admin/firestore default export)
  26: //   has no exportDocuments method. Codex 2026-05-06 verified the idiomatic
  27: //   path is the Admin client at firebase-admin/firestore.v1.FirestoreAdminClient
  28: //   â€” same package, but the LRO surface. See docs/runbook/disaster_recovery.md
  29: //   for the restore drill (RTO=4h, RPO=24h).
  30: //
  31: // Required IAM (one-time per environment, see staging-setup.md Step 5.7):
  32: //   - Cloud Functions runtime SA: roles/datastore.importExportAdmin on project
  33: //   - Firestore service agent: roles/storage.admin on the backups bucket
  34: // =============================================================================
  35: 
  36: import * as admin from 'firebase-admin';
  37: import { v1 } from 'firebase-admin/firestore';
  38: import { onSchedule } from 'firebase-functions/v2/scheduler';
  39: import { logger } from 'firebase-functions/v2';
  40: 
  41: const SYSTEM_UID = 'system_firestore_backup';
  42: const AUDIT_COLLECTION = 'system';
  43: const AUDIT_DOC_ID = 'firestore_backups';
  44: const AUDIT_HISTORY_SUBCOLLECTION = 'history';
  45: 
  46: /**
  47:  * Resolve the GCP project ID at runtime. Cloud Functions Gen 2 sets
  48:  * GCLOUD_PROJECT automatically; GCP_PROJECT is the legacy fallback.
  49:  * Throws if neither is set â€” refusing to silently back up to a wrong bucket.
  50:  */
  51: function resolveProjectId(): string {
  52:   const projectId =
  53:     process.env.GCLOUD_PROJECT ||
  54:     process.env.GCP_PROJECT ||
  55:     process.env.FIREBASE_PROJECT_ID;
  56:   if (!projectId) {
  57:     throw new Error(
  58:       'firestoreBackup: cannot resolve GCP project ID â€” none of ' +
  59:         'GCLOUD_PROJECT / GCP_PROJECT / FIREBASE_PROJECT_ID are set.',
  60:     );
  61:   }
  62:   return projectId;
  63: }
  64: 
  65: /**
  66:  * Format a Date as YYYY-MM-DD in UTC. The schedule runs at 04:00 IST so the
  67:  * UTC date is stable for the day's run (~22:30 UTC of the previous day).
  68:  * Using IST date keeps the bucket prefix aligned with operator-facing dates.
  69:  */
  70: function dateKeyIst(now: Date): string {
  71:   // 04:00 IST = 22:30 UTC previous day. Add IST offset (+5:30) to derive
  72:   // the local date deterministically.
  73:   const istMs = now.getTime() + (5 * 60 + 30) * 60 * 1000;
  74:   const ist = new Date(istMs);
  75:   return `${ist.getUTCFullYear()}-${String(ist.getUTCMonth() + 1).padStart(2, '0')}-${String(ist.getUTCDate()).padStart(2, '0')}`;
  76: }
  77: 
  78: export const firestoreBackup = onSchedule(
  79:   {
  80:     schedule: '0 4 * * *',
  81:     timeZone: 'Asia/Kolkata',
  82:     region: 'asia-south1',
  83:     memory: '256MiB',
  84:     timeoutSeconds: 540, // export RPC is fast; LRO completes async.
  85:     retryCount: 0,
  86:   },
  87:   async () => {
  88:     const startedAt = new Date();
  89:     const startedMs = startedAt.getTime();
  90:     const db = admin.firestore();
  91: 
  92:     let projectId: string;
  93:     try {
  94:       projectId = resolveProjectId();
  95:     } catch (err) {
  96:       logger.error('firestoreBackup: project ID resolution failed', {
  97:         error: err instanceof Error ? err.message : String(err),
  98:       });
  99:       // Best-effort audit row even when projectId is unknown.
 100:       try {
 101:         await db
 102:           .collection(AUDIT_COLLECTION)
 103:           .doc(AUDIT_DOC_ID)
 104:           .collection(AUDIT_HISTORY_SUBCOLLECTION)
 105:           .add({
 106:             startedAt: admin.firestore.Timestamp.fromDate(startedAt),
 107:             failedAt: admin.firestore.FieldValue.serverTimestamp(),
 108:             durationMs: Date.now() - startedMs,
 109:             error: err instanceof Error ? err.message : String(err),
 110:             executedByUid: SYSTEM_UID,
 111:           });
 112:       } catch (writeErr) {
 113:         logger.error('firestoreBackup: audit write also failed', {
 114:           error: writeErr instanceof Error ? writeErr.message : String(writeErr),
 115:         });
 116:       }
 117:       return;
 118:     }
 119: 
 120:     const dateKey = dateKeyIst(startedAt);
 121:     const outputUri = `gs://${projectId}-firestore-backups/${dateKey}`;
 122: 
 123:     logger.info('firestoreBackup: starting export', {
 124:       projectId,
 125:       outputUri,
 126:       startedAt: startedAt.toISOString(),
 127:     });
 128: 
 129:     try {
 130:       const client = new v1.FirestoreAdminClient();
 131:       const databaseName = client.databasePath(projectId, '(default)');
 132: 
 133:       const [operation] = await client.exportDocuments({
 134:         name: databaseName,
 135:         outputUriPrefix: outputUri,
 136:         collectionIds: [], // empty = all collection groups
 137:       });
 138: 
 139:       const completedAt = new Date();
 140:       const durationMs = completedAt.getTime() - startedMs;
 141:       const operationName = operation.name ?? '';
 142: 
 143:       logger.info('firestoreBackup: export operation submitted', {
 144:         projectId,
 145:         outputUri,
 146:         operationName,
 147:         durationMs,
 148:       });
 149: 
 150:       await db
 151:         .collection(AUDIT_COLLECTION)
 152:         .doc(AUDIT_DOC_ID)
 153:         .collection(AUDIT_HISTORY_SUBCOLLECTION)
 154:         .add({
 155:           startedAt: admin.firestore.Timestamp.fromDate(startedAt),
 156:           completedAt: admin.firestore.Timestamp.fromDate(completedAt),
 157:           durationMs,
 158:           outputUri,
 159:           operationName,
 160:           projectId,
 161:           executedByUid: SYSTEM_UID,
 162:         });
 163:     } catch (err) {
 164:       const failedAt = new Date();
 165:       const durationMs = failedAt.getTime() - startedMs;
 166:       const errorMessage = err instanceof Error ? err.message : String(err);
 167: 
 168:       logger.error('firestoreBackup: export failed', {
 169:         projectId,
 170:         outputUri,
 171:         durationMs,
 172:         error: errorMessage,
 173:       });
 174: 
 175:       try {
 176:         await db
 177:           .collection(AUDIT_COLLECTION)
 178:           .doc(AUDIT_DOC_ID)
 179:           .collection(AUDIT_HISTORY_SUBCOLLECTION)
 180:           .add({
 181:             startedAt: admin.firestore.Timestamp.fromDate(startedAt),
 182:             failedAt: admin.firestore.Timestamp.fromDate(failedAt),
 183:             durationMs,
 184:             outputUri,
 185:             error: errorMessage,
 186:             projectId,
 187:             executedByUid: SYSTEM_UID,
 188:           });
 189:       } catch (writeErr) {
 190:         logger.error('firestoreBackup: audit write failed after export failure', {
 191:           error: writeErr instanceof Error ? writeErr.message : String(writeErr),
 192:         });
 193:       }
 194:     }
 195:   },
 196: );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/index.ts | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 631ms:
   1: // =============================================================================
   2: // functions/src/index.ts â€” Cloud Functions deploy barrel.
   3: //
   4: // Every Cloud Function in the SAD v1.0.4 Â§7 inventory gets re-exported here
   5: // so `firebase deploy --only functions` picks them up. The deployed function
   6: // name matches the exported identifier â€” do NOT rename exports without
   7: // updating the Pub/Sub topic subscribers + Cloud Scheduler jobs that
   8: // reference them.
   9: //
  10: // Exports (SAD Â§7 inventory â€” all 9 functions implemented + 2 WS additions):
  11: //   - killSwitchOnBudgetAlert (PRD I6.8 + SAD Â§7 Function 1)
  12: //   - triggerMarketingRebuild (M5.5, marketing site rebuild on theme update)
  13: //   - sendUdhaarReminder (Sprint 5, RBI guardrails â€” scheduled daily 09:00 IST)
  14: //   - shopDeactivationSweep (Sprint 6, ADR-013 DPDP â€” scheduled daily 02:00 IST)
  15: //   - phoneAuthQuotaMonitor (Sprint 5 R8 + WS6.2 per-shop â€” scheduled daily 10:00 IST)
  16: //   - multiTenantAudit (Sprint 5, R9 sentinel â€” scheduled weekly Sun 03:00 IST)
  17: //   - joinDecisionCircle (Sprint 4, multi-device â€” HTTPS Callable)
  18: //   - mediaCostMonitor (Sprint 5, S4.16 â€” scheduled daily 11:00 IST)
  19: //   - generateWaMeLink (I6.5 companion â€” HTTPS Callable)
  20: //   - provisionNewShop (WS4 â€” admin-only HTTPS Callable, yugmaAdmin claim required)
  21: //   - aggregateCostAttribution (WS6.3 â€” scheduled daily 12:00 IST)
  22: //   - firestoreBackup (prod-readiness A9 â€” scheduled daily 04:00 IST)
  23: // =============================================================================
  24: 
  25: import * as admin from 'firebase-admin';
  26: 
  27: // Initialize admin SDK exactly once per function instance. Cloud Functions
  28: // reuse the same Node process across invocations, so repeated
  29: // `admin.initializeApp()` calls would throw `already exists`. The
  30: // `!admin.apps.length` guard is the idiomatic Firebase fix.
  31: if (!admin.apps.length) {
  32:   admin.initializeApp();
  33: }
  34: 
  35: export { killSwitchOnBudgetAlert } from './kill_switch';
  36: export { triggerMarketingRebuild } from './trigger_marketing_rebuild';
  37: export { sendUdhaarReminder } from './send_udhaar_reminder';
  38: export { shopDeactivationSweep } from './shop_deactivation_sweep';
  39: export { phoneAuthQuotaMonitor } from './phone_auth_quota_monitor';
  40: export { multiTenantAudit } from './multi_tenant_audit';
  41: export { joinDecisionCircle } from './join_decision_circle';
  42: export { mediaCostMonitor } from './media_cost_monitor';
  43: export { generateWaMeLink } from './generate_wa_me_link';
  44: export { provisionNewShop } from './provision_new_shop';
  45: export { aggregateCostAttribution } from './aggregate_cost_attribution';
  46: export { updateMessagePreview } from './update_message_preview';
  47: export { firestoreBackup } from './firestore_backup';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/package.json | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 633ms:
   1: {
   2:   "name": "yugma-dukaan-functions",
   3:   "version": "0.1.0",
   4:   "description": "Yugma Dukaan Cloud Functions â€” TypeScript on Node 22 LTS. Per SAD v1.0.4 Â§7 inventory (8 functions total).",
   5:   "private": true,
   6:   "main": "lib/index.js",
   7:   "engines": {
   8:     "node": "22"
   9:   },
  10:   "scripts": {
  11:     "lint": "eslint --ext .ts src test",
  12:     "build": "tsc",
  13:     "build:watch": "tsc --watch",
  14:     "serve": "npm run build && firebase emulators:start --only functions",
  15:     "shell": "npm run build && firebase functions:shell",
  16:     "start": "npm run shell",
  17:     "deploy": "firebase deploy --only functions",
  18:     "logs": "firebase functions:log",
  19:     "test": "jest"
  20:   },
  21:   "dependencies": {
  22:     "firebase-admin": "^12.6.0",
  23:     "firebase-functions": "^6.1.0"
  24:   },
  25:   "devDependencies": {
  26:     "@eslint/js": "^9.39.4",
  27:     "@types/jest": "^29.5.12",
  28:     "@types/node": "^22.7.4",
  29:     "@typescript-eslint/eslint-plugin": "^8.8.0",
  30:     "@typescript-eslint/parser": "^8.8.0",
  31:     "eslint": "^9.11.1",
  32:     "eslint-plugin-import": "^2.30.0",
  33:     "jest": "^29.7.0",
  34:     "ts-jest": "^29.2.5",
  35:     "typescript": "^5.6.2"
  36:   }
  37: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "if (Test-Path functions/node_modules/firebase-admin/lib/firestore/index.d.ts) { Select-String -Path functions/node_modules/firebase-admin/lib/firestore/index.d.ts -Pattern 'v1|FirestoreAdminClient' -Context 1,1 } else { 'no node_modules' }" in C:\Alok\Business Projects\Almira-Project
 succeeded in 728ms:

> functions\node_modules\firebase-admin\lib\firestore\index.d.ts:1:/*! firebase-admin v12.7.0 */
  functions\node_modules\firebase-admin\lib\firestore\index.d.ts:2:/*!
  functions\node_modules\firebase-admin\lib\firestore\index.d.ts:24:import { FirestoreSettings } from 
'./firestore-internal';
> functions\node_modules\firebase-admin\lib\firestore\index.d.ts:25:export { AddPrefixToKeys, AggregateField, 
AggregateFieldType, AggregateQuery, AggregateQuerySnapshot, AggregateSpecData, AggregateSpec, AggregateType, 
BulkWriter, BulkWriterOptions, BundleBuilder, ChildUpdateFields, CollectionGroup, CollectionReference, DocumentChange, 
DocumentChangeType, DocumentData, DocumentReference, DocumentSnapshot, FieldPath, FieldValue, Filter, Firestore, 
FirestoreDataConverter, GeoPoint, GrpcStatus, NestedUpdateFields, OrderByDirection, PartialWithFieldValue, 
Precondition, Primitive, Query, QueryDocumentSnapshot, QueryPartition, QuerySnapshot, ReadOptions, 
ReadOnlyTransactionOptions, ReadWriteTransactionOptions, Settings, SetOptions, Timestamp, Transaction, UpdateData, 
UnionToIntersection, WhereFilterOp, WithFieldValue, WriteBatch, WriteResult, v1, setLogFunction, } from 
'@google-cloud/firestore';
  functions\node_modules\firebase-admin\lib\firestore\index.d.ts:26:export { FirestoreSettings };



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .firebaserc' in C:\Alok\Business Projects\Almira-Project
 succeeded in 518ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/multi_tenant_audit.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 530ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/multi_tenant_audit.ts | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 625ms:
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
 185:       // Previous behaviour: violations only logger.error'd. Nobody was paged.
 186:       // Now: FCM to every operator across the affected shops + audit row at
 187:       // /system/breach_alerts/history/{auto}.
 188:       const affectedShopIds = Array.from(new Set(violations.map((v) => v.shopId)));
 189:       try {
 190:         const result = await sendBreachAlert(violations, affectedShopIds);
 191:         logger.warn('multiTenantAudit: breach alert dispatched', {
 192:           violationCount: violations.length,
 193:           affectedShopCount: affectedShopIds.length,
 194:           tokensSent: result.tokensSent,
 195:           tokensFailed: result.tokensFailed,
 196:           alertDocId: result.alertDocId,
 197:         });
 198:       } catch (err) {
 199:         logger.error('multiTenantAudit: breach alert dispatch failed', {
 200:           error: err instanceof Error ? err.message : String(err),
 201:         });
 202:       }
 203: 
 204:       // â”€â”€ A11 part 2 (drift Â§15.3.I): auto kill-switch on systemic breach â”€â”€
 205:       // Above threshold = mass mismatch / runaway script / malicious actor.
 206:       // Flip firestoreWritesBlocked on every active shop so writes stop while
 207:       // multi_tenant_breach_response.md runbook is followed. Pattern mirrors
 208:       // kill_switch.ts:flipKillSwitchFlags() exactly â€” same flag doc, same
 209:       // batch chunking â€” but updatedByUid lets operators distinguish source.
 210:       if (violations.length > KILL_SWITCH_VIOLATION_THRESHOLD) {
 211:         try {
 212:           await flipKillSwitchOnBreach(db, shopsSnap.docs);
 213:           logger.error(
 214:             'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
 215:             {
 216:               violationCount: violations.length,
 217:               threshold: KILL_SWITCH_VIOLATION_THRESHOLD,
 218:               shopsFrozen: shopsSnap.size,
 219:             },
 220:           );
 221:         } catch (err) {
 222:           logger.error('multiTenantAudit: auto kill-switch flip failed', {
 223:             error: err instanceof Error ? err.message : String(err),
 224:           });
 225:         }
 226:       }
 227:     } else {
 228:       logger.info('multiTenantAudit: clean â€” no violations');
 229:     }
 230: 
 231:     logger.info('multiTenantAudit: audit complete', {
 232:       shopsAudited: shopsSnap.size,
 233:       violationCount: violations.length,
 234:     });
 235:   },
 236: );
 237: 
 238: /// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
 239: /// shop's /shops/{shopId}/featureFlags/runtime doc. Mirrors kill_switch.ts
 240: /// exactly except for `updatedByUid` (system_multi_tenant_audit instead of
 241: /// system_kill_switch) so operators can attribute the flip to the breach
 242: /// detector rather than a budget alert.
 243: async function flipKillSwitchOnBreach(
 244:   db: admin.firestore.Firestore,
 245:   shopDocs: admin.firestore.QueryDocumentSnapshot[],
 246: ): Promise<void> {
 247:   if (shopDocs.length === 0) return;
 248:   const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
 249:   for (let i = 0; i < shopDocs.length; i += KILL_SWITCH_BATCH_SIZE) {
 250:     chunks.push(shopDocs.slice(i, i + KILL_SWITCH_BATCH_SIZE));
 251:   }
 252:   for (const chunk of chunks) {
 253:     const batch = db.batch();
 254:     for (const shopDoc of chunk) {
 255:       const flagsRef = shopDoc.ref
 256:         .collection(RUNTIME_FLAGS_SUBCOLLECTION)
 257:         .doc(RUNTIME_FLAGS_DOC_ID);
 258:       batch.set(
 259:         flagsRef,
 260:         {
 261:           killSwitchActive: true,
 262:           firestoreWritesBlocked: true,
 263:           updatedAt: admin.firestore.FieldValue.serverTimestamp(),
 264:           updatedByUid: SYSTEM_UID,
 265:         },
 266:         { merge: true },
 267:       );
 268:     }
 269:     await batch.commit();
 270:   }
 271: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/kill_switch.ts | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 749ms:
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
 111:     // convenience `.json` accessor (v2 only).
 112:     let payload: BudgetAlertMessage;
 113:     try {
 114:       const messageData = event.data.message.data;
 115:       const decoded = Buffer.from(messageData, 'base64').toString('utf-8');
 116:       payload = JSON.parse(decoded) as BudgetAlertMessage;
 117:     } catch (err) {
 118:       logger.error('Failed to parse budget alert payload', {
 119:         error: err instanceof Error ? err.message : String(err),
 120:         rawMessage: event.data.message.data,
 121:       });
 122:       // Do not re-throw â€” a malformed budget alert should not retry. The
 123:       // error is logged and the function exits cleanly.
 124:       return;
 125:     }
 126: 
 127:     const { costAmount, budgetAmount, budgetDisplayName } = payload;
 128: 
 129:     if (typeof costAmount !== 'number' || typeof budgetAmount !== 'number') {
 130:       logger.error('Budget alert missing numeric costAmount or budgetAmount', {
 131:         payload,
 132:       });
 133:       return;
 134:     }
 135: 
 136:     const thresholdPercent =
 137:       budgetAmount > 0 ? (costAmount / budgetAmount) * 100 : 0;
 138: 
 139:     logger.warn('Budget alert received', {
 140:       budgetDisplayName,
 141:       costAmount,
 142:       budgetAmount,
 143:       thresholdPercent,
 144:     });
 145: 
 146:     // Always record to audit history. Even sub-50% alerts are logged so the
 147:     // ops team can spot cost trends.
 148:     await writeAuditEntry(payload, thresholdPercent);
 149: 
 150:     if (thresholdPercent >= 50 && thresholdPercent < 100) {
 151:       // Warning zone â€” log + notify, but do NOT flip flags yet. The
 152:       // operator gets an early heads-up and can investigate before the
 153:       // automatic kill fires.
 154:       logger.warn(
 155:         `Budget alert at ${thresholdPercent.toFixed(1)}% â€” approaching cap`,
 156:         {
 157:           budgetDisplayName,
 158:           costAmount,
 159:           budgetAmount,
 160:         },
 161:       );
 162:       // Future: send FCM notification to operator devices via
 163:       // admin.messaging().sendMulticast(...). For now, the Cloud Billing
 164:       // email alerts handle the human notification side.
 165:       return;
 166:     }
 167: 
 168:     if (thresholdPercent >= 100) {
 169:       logger.error('BUDGET CAP REACHED â€” flipping kill-switch flags', {
 170:         budgetDisplayName,
 171:         costAmount,
 172:         budgetAmount,
 173:       });
 174:       await flipKillSwitchFlags();
 175:       logger.error('Kill-switch activated across all shops');
 176:       return;
 177:     }
 178: 
 179:     // Sub-50% alerts are informational only â€” logged in audit above.
 180:     logger.info(
 181:       `Budget alert at ${thresholdPercent.toFixed(1)}% â€” informational`,
 182:       {
 183:         budgetDisplayName,
 184:       },
 185:     );
 186:   },
 187: );
 188: 
 189: /// Append an entry to the budget alerts audit trail. Idempotent at the
 190: /// row level via `add()` (each invocation creates a new doc with an
 191: /// auto-generated ID).
 192: async function writeAuditEntry(
 193:   payload: BudgetAlertMessage,
 194:   thresholdPercent: number,
 195: ): Promise<void> {
 196:   try {
 197:     await admin
 198:       .firestore()
 199:       .collection(AUDIT_COLLECTION)
 200:       .doc(AUDIT_DOC_ID)
 201:       .collection(AUDIT_HISTORY_SUBCOLLECTION)
 202:       .add({
 203:         receivedAt: admin.firestore.FieldValue.serverTimestamp(),
 204:         budgetDisplayName: payload.budgetDisplayName,
 205:         costAmount: payload.costAmount,
 206:         budgetAmount: payload.budgetAmount,
 207:         thresholdPercent,
 208:         currencyCode: payload.currencyCode,
 209:       });
 210:   } catch (err) {
 211:     logger.error('Failed to write budget audit entry', {
 212:       error: err instanceof Error ? err.message : String(err),
 213:     });
 214:     // Audit failure must not block the actual kill-switch flip. Swallow.
 215:   }
 216: }
 217: 
 218: /// Iterate every active shop and flip its `featureFlags/runtime` flags to
 219: /// the kill-switch state. Uses a write batch per 500-shop chunk to respect
 220: /// Firestore's batch size limit.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/kill_switch.ts | Select-Object -Skip 217 -First 90 | ForEach-Object -Begin {$i=218} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 617ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/lib/breach_notifier.ts | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 530ms:
   1: // =============================================================================
   2: // breach_notifier.ts â€” prod-readiness gate A11, drift Â§15.3.I.
   3: //
   4: // Wires the actual paging surface that `multi_tenant_breach_response.md`
   5: // always assumed existed: when the multi-tenant audit flags violations, send
   6: // a bilingual (per FCM convention) push to every operator across the
   7: // affected shops, and persist the alert under
   8: // /system/breach_alerts/history/{auto} for replayability.
   9: //
  10: // Why a lib not an index.ts export:
  11: //   This is a helper consumed by multi_tenant_audit.ts. It is not deployed
  12: //   on its own surface (no scheduler, no callable). Mirrors the structure of
  13: //   functions/src/lib/hmac_join_token.ts.
  14: //
  15: // FCM strategy:
  16: //   Per-token send loop (mirrors shop_deactivation_sweep.ts:159-192) rather
  17: //   than sendEachForMulticast â€” operator pools are small, stale-token errors
  18: //   are common, and per-token failure isolation lets the audit complete even
  19: //   when half the tokens are dead. Bonus: same pattern, no new dependency.
  20: //
  21: // Audit row shape (under /system/breach_alerts/history/{auto}):
  22: //   sentAt, violationCount, violations (capped at 100), shopIds, tokensSent,
  23: //   tokensFailed, executedByUid='system_breach_notifier'.
  24: // =============================================================================
  25: 
  26: import * as admin from 'firebase-admin';
  27: import { logger } from 'firebase-functions/v2';
  28: 
  29: const SYSTEM_UID = 'system_breach_notifier';
  30: const AUDIT_COLLECTION = 'system';
  31: const AUDIT_DOC_ID = 'breach_alerts';
  32: const AUDIT_HISTORY_SUBCOLLECTION = 'history';
  33: 
  34: export interface AuditViolation {
  35:   shopId: string;
  36:   type: string;
  37:   subcollection?: string;
  38:   documentId?: string;
  39:   details?: string;
  40: }
  41: 
  42: export interface BreachAlertResult {
  43:   tokensSent: number;
  44:   tokensFailed: number;
  45:   alertDocId: string;
  46: }
  47: 
  48: /// Collect the de-duplicated set of operator FCM tokens across the affected
  49: /// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
  50: /// Per-shop read failures are logged and skipped so one bad shop never blocks
  51: /// the alert.
  52: async function collectOperatorTokens(
  53:   db: admin.firestore.Firestore,
  54:   shopIds: string[],
  55: ): Promise<string[]> {
  56:   const tokens = new Set<string>();
  57:   for (const shopId of shopIds) {
  58:     try {
  59:       const opsSnap = await db
  60:         .collection('shops')
  61:         .doc(shopId)
  62:         .collection('operators')
  63:         .get();
  64:       for (const opDoc of opsSnap.docs) {
  65:         const t = opDoc.data().fcmToken;
  66:         if (typeof t === 'string' && t.length > 0) {
  67:           tokens.add(t);
  68:         }
  69:       }
  70:     } catch (err) {
  71:       logger.warn('breach_notifier: failed to read operators for shop', {
  72:         shopId,
  73:         error: err instanceof Error ? err.message : String(err),
  74:       });
  75:     }
  76:   }
  77:   return Array.from(tokens);
  78: }
  79: 
  80: async function sendToTokens(
  81:   tokens: string[],
  82:   notification: { title: string; body: string },
  83:   data: Record<string, string>,
  84: ): Promise<{ sent: number; failed: number }> {
  85:   let sent = 0;
  86:   let failed = 0;
  87:   for (const token of tokens) {
  88:     try {
  89:       await admin.messaging().send({ token, notification, data });
  90:       sent++;
  91:     } catch (err) {
  92:       failed++;
  93:       logger.warn('breach_notifier: FCM send failed', {
  94:         error: err instanceof Error ? err.message : String(err),
  95:       });
  96:     }
  97:   }
  98:   return { sent, failed };
  99: }
 100: 
 101: /// Sends a cross-tenant breach FCM page to all operators in the affected
 102: /// shops and writes an audit row. Audit-write failures are logged but do not
 103: /// throw â€” the caller (multi_tenant_audit) must complete its sweep.
 104: export async function sendBreachAlert(
 105:   violations: AuditViolation[],
 106:   shopIds: string[],
 107: ): Promise<BreachAlertResult> {
 108:   const db = admin.firestore();
 109:   const sentAt = new Date();
 110:   const dedupedShopIds = Array.from(new Set(shopIds));
 111: 
 112:   const tokens = await collectOperatorTokens(db, dedupedShopIds);
 113: 
 114:   const notification = {
 115:     title: 'Yugma Dukaan: cross-tenant breach detected',
 116:     body: `${violations.length} violation${violations.length === 1 ? '' : 's'} flagged across ${dedupedShopIds.length} shop${dedupedShopIds.length === 1 ? '' : 's'}`,
 117:   };
 118:   const data: Record<string, string> = {
 119:     type: 'breach_alert',
 120:     date: sentAt.toISOString(),
 121:     violationCount: String(violations.length),
 122:   };
 123: 
 124:   const { sent: tokensSent, failed: tokensFailed } = await sendToTokens(
 125:     tokens,
 126:     notification,
 127:     data,
 128:   );
 129: 
 130:   if (tokens.length === 0) {
 131:     logger.warn(
 132:       'breach_notifier: no operator FCM tokens discovered â€” alert is audit-only',
 133:       { shopIds: dedupedShopIds, violationCount: violations.length },
 134:     );
 135:   }
 136: 
 137:   let alertDocId = '';
 138:   try {
 139:     const alertRef = await db
 140:       .collection(AUDIT_COLLECTION)
 141:       .doc(AUDIT_DOC_ID)
 142:       .collection(AUDIT_HISTORY_SUBCOLLECTION)
 143:       .add({
 144:         sentAt: admin.firestore.Timestamp.fromDate(sentAt),
 145:         violationCount: violations.length,
 146:         violations: violations.slice(0, 100),
 147:         shopIds: dedupedShopIds,
 148:         tokensSent,
 149:         tokensFailed,
 150:         executedByUid: SYSTEM_UID,
 151:       });
 152:     alertDocId = alertRef.id;
 153:   } catch (err) {
 154:     logger.error('breach_notifier: failed to write audit row', {
 155:       error: err instanceof Error ? err.message : String(err),
 156:     });
 157:   }
 158: 
 159:   return { tokensSent, tokensFailed, alertDocId };
 160: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | Select-String -Pattern 'fcmToken|fcmTokens|deviceToken' -SimpleMatch | Select-Object -First 60 | ForEach-Object {\""'$($_.Path):$($_.LineNumber): $($_.Line.Trim())"}' in C:\Alok\Business Projects\Almira-Project
2026-05-07T15:21:59.624391Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120323 milliseconds

 exited 124 in 120323ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"fcmToken\\|fcmTokens\\|deviceToken\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 952ms:
_bmad-output/planning-artifacts/prd.md:2040:4. Burnout warning fires but the operator has no `fcmToken`: Crashlytics event still logs; ops runbook handles out-of-band contact.
_bmad-output/planning-artifacts/solution-architecture.md:1849:        const fcmToken = customerDoc.data()?.fcmToken;
_bmad-output/planning-artifacts/solution-architecture.md:1851:        if (!fcmToken) continue;
_bmad-output/planning-artifacts/solution-architecture.md:1855:          token: fcmToken,
_bmad-output/planning-artifacts/solution-architecture.md:2307:        const fcmToken = cust.data().fcmToken;
_bmad-output/planning-artifacts/solution-architecture.md:2308:        if (fcmToken) {
_bmad-output/planning-artifacts/solution-architecture.md:2310:            token: fcmToken,
_bmad-output/planning-artifacts/solution-architecture.md:2974:- (b) Store on a separate `fcmTokens` collection keyed by device ID. Allows pre-auth notification subscription. But: extra collection, extra read, extra security rule.
_bmad-output/planning-artifacts/solution-architecture.md:2978:**🔒 LOCKED — Decision: Option (a). FCM token is stored as a field on the Customer document at `shops/{shopId}/customers/{customerUid}.fcmToken`.** Updated whenever the token rotates (the FCM SDK exposes a token-refresh callback). The `sendUdhaarReminder` function reads it via the customer document. The Firestore schema in §5 already shows this field on the Customer entity. Implementation note for Amelia: handle the token-refresh listener in `lib_core/src/persistence/fcm_token_manager.dart`.
docs/architecture-source-of-truth.md:1395:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1806.md:3085:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1806.md:3098:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1806.md:4937:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1806.md:4950:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1806.md:7991:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken|FirebaseMessaging|getToken\\(|messaging\\(\\)\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1806.md:7996:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1806.md:7997:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:3153:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:3166:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:5074:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:5087:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1857-rerun.md:6791:.\functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6792:.\functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6796:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:6799:.\docs\reviews\codex-20260428-1857-rerun.md:3153:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6800:.\docs\reviews\codex-20260428-1857-rerun.md:3166:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6803:.\docs\reviews\codex-20260428-1857-rerun.md:5074:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6804:.\docs\reviews\codex-20260428-1857-rerun.md:5087:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6805:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1857-rerun.md:6806:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:6809:.\docs\reviews\codex-20260428-1806.md:3085:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6810:.\docs\reviews\codex-20260428-1806.md:3098:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6813:.\docs\reviews\codex-20260428-1806.md:4937:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6814:.\docs\reviews\codex-20260428-1806.md:4950:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6815:.\docs\reviews\codex-20260428-1806.md:7991:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken|FirebaseMessaging|getToken\\(|messaging\\(\\)\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1857-rerun.md:6818:.\docs\reviews\codex-20260428-1806.md:7996:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6819:.\docs\reviews\codex-20260428-1806.md:7997:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6823:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:6826:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6827:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6832:.\_bmad-output\planning-artifacts\prd.md:2040:4. Burnout warning fires but the operator has no `fcmToken`: Crashlytics event still logs; ops runbook handles out-of-band contact.
docs/reviews/codex-20260428-1857-rerun.md:6833:.\_bmad-output\planning-artifacts\solution-architecture.md:1849:        const fcmToken = customerDoc.data()?.fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6834:.\_bmad-output\planning-artifacts\solution-architecture.md:1851:        if (!fcmToken) continue;
docs/reviews/codex-20260428-1857-rerun.md:6835:.\_bmad-output\planning-artifacts\solution-architecture.md:1855:          token: fcmToken,
docs/reviews/codex-20260428-1857-rerun.md:6836:.\_bmad-output\planning-artifacts\solution-architecture.md:2307:        const fcmToken = cust.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6837:.\_bmad-output\planning-artifacts\solution-architecture.md:2308:        if (fcmToken) {
docs/reviews/codex-20260428-1857-rerun.md:6838:.\_bmad-output\planning-artifacts\solution-architecture.md:2310:            token: fcmToken,
docs/reviews/codex-20260428-1857-rerun.md:6839:.\_bmad-output\planning-artifacts\solution-architecture.md:2974:- (b) Store on a separate `fcmTokens` collection keyed by device ID. Allows pre-auth notification subscription. But: extra collection, extra read, extra security rule.
docs/reviews/codex-20260428-1857-rerun.md:6840:.\_bmad-output\planning-artifacts\solution-architecture.md:2978:**🔒 LOCKED — Decision: Option (a). FCM token is stored as a field on the Customer document at `shops/{shopId}/customers/{customerUid}.fcmToken`.** Updated whenever the token rotates (the FCM SDK exposes a token-refresh callback). The `sendUdhaarReminder` function reads it via the customer document. The Firestore schema in §5 already shows this field on the Customer entity. Implementation note for Amelia: handle the token-refresh listener in `lib_core/src/persistence/fcm_token_manager.dart`.
docs/reviews/codex-20260428-1857-rerun.md:6846:.\functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6847:.\functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6851:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:6854:.\docs\reviews\codex-20260428-1857-rerun.md:3153:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6855:.\docs\reviews\codex-20260428-1857-rerun.md:3166:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6858:.\docs\reviews\codex-20260428-1857-rerun.md:5074:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6859:.\docs\reviews\codex-20260428-1857-rerun.md:5087:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6860:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1857-rerun.md:6861:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:6864:.\docs\reviews\codex-20260428-1806.md:3085:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6865:.\docs\reviews\codex-20260428-1806.md:3098:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6868:.\docs\reviews\codex-20260428-1806.md:4937:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6869:.\docs\reviews\codex-20260428-1806.md:4950:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6870:.\docs\reviews\codex-20260428-1806.md:7991:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken|FirebaseMessaging|getToken\\(|messaging\\(\\)\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1857-rerun.md:6873:.\docs\reviews\codex-20260428-1806.md:7996:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6874:.\docs\reviews\codex-20260428-1806.md:7997:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6878:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1857-rerun.md:6881:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:6882:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6887:.\_bmad-output\planning-artifacts\prd.md:2040:4. Burnout warning fires but the operator has no `fcmToken`: Crashlytics event still logs; ops runbook handles out-of-band contact.
docs/reviews/codex-20260428-1857-rerun.md:6888:.\_bmad-output\planning-artifacts\solution-architecture.md:1849:        const fcmToken = customerDoc.data()?.fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6889:.\_bmad-output\planning-artifacts\solution-architecture.md:1851:        if (!fcmToken) continue;
docs/reviews/codex-20260428-1857-rerun.md:6890:.\_bmad-output\planning-artifacts\solution-architecture.md:1855:          token: fcmToken,
docs/reviews/codex-20260428-1857-rerun.md:6891:.\_bmad-output\planning-artifacts\solution-architecture.md:2307:        const fcmToken = cust.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:6892:.\_bmad-output\planning-artifacts\solution-architecture.md:2308:        if (fcmToken) {
docs/reviews/codex-20260428-1857-rerun.md:6893:.\_bmad-output\planning-artifacts\solution-architecture.md:2310:            token: fcmToken,
docs/reviews/codex-20260428-1857-rerun.md:6894:.\_bmad-output\planning-artifacts\solution-architecture.md:2974:- (b) Store on a separate `fcmTokens` collection keyed by device ID. Allows pre-auth notification subscription. But: extra collection, extra read, extra security rule.
docs/reviews/codex-20260428-1857-rerun.md:6895:.\_bmad-output\planning-artifacts\solution-architecture.md:2978:**🔒 LOCKED — Decision: Option (a). FCM token is stored as a field on the Customer document at `shops/{shopId}/customers/{customerUid}.fcmToken`.** Updated whenever the token rotates (the FCM SDK exposes a token-refresh callback). The `sendUdhaarReminder` function reads it via the customer document. The Firestore schema in §5 already shows this field on the Customer entity. Implementation note for Amelia: handle the token-refresh listener in `lib_core/src/persistence/fcm_token_manager.dart`.
docs/reviews/codex-20260428-1857-rerun.md:7025:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:7038:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1857-rerun.md:7349:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|getToken\\(|onTokenRefresh|FirebaseMessaging\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1857-rerun.md:7356:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1857-rerun.md:7357:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1919-final.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1919-final.md:3157:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1919-final.md:3170:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1919-final.md:5680:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1919-final.md:5693:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1919-final.md:7726:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1919-final.md:7739:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1933-clean.md:1663:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1933-clean.md:3161:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1933-clean.md:3174:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1933-clean.md:4985:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1933-clean.md:4998:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:3166:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1937-pass.md:3179:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1937-pass.md:4647:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1937-pass.md:4660:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1937-pass.md:6216:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1937-pass.md:6229:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1937-pass.md:7585:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7596:.\docs\reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7632:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7673:.\docs\reviews\codex-20260428-1933-clean.md:1663:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7716:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7726:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1937-pass.md:7727:.\docs\reviews\codex-20260428-1857-rerun.md:6796:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7728:.\docs\reviews\codex-20260428-1857-rerun.md:6805:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1937-pass.md:7729:.\docs\reviews\codex-20260428-1857-rerun.md:6806:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7730:.\docs\reviews\codex-20260428-1857-rerun.md:6823:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7732:.\docs\reviews\codex-20260428-1857-rerun.md:6851:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7733:.\docs\reviews\codex-20260428-1857-rerun.md:6860:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1937-pass.md:7734:.\docs\reviews\codex-20260428-1857-rerun.md:6861:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7735:.\docs\reviews\codex-20260428-1857-rerun.md:6878:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:7750:.\docs\reviews\codex-20260428-1919-final.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1937-pass.md:8916:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken\" apps packages/lib_core/lib functions/src tools/src -g '"'!docs/**'"'" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1937-pass.md:8920:functions/src\shop_deactivation_sweep.ts:131:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1937-pass.md:8921:functions/src\shop_deactivation_sweep.ts:144:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1942-p3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1942-p3.md:3172:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1942-p3.md:3185:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1942-p3.md:5706:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1942-p3.md:5719:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1942-p3.md:7579:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken\" apps packages functions tools --glob '"'!**/*.g.dart'"'" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1942-p3.md:7586:functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1942-p3.md:7587:functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1949-final2.md:1714:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1949-final2.md:3300:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1949-final2.md:3313:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1956-p0only.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1956-p0only.md:3254:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1956-p0only.md:3267:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1956-p0only.md:5234:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1956-p0only.md:5247:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1959-p0final.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-1959-p0final.md:3324:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1959-p0final.md:3337:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1959-p0final.md:7919:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1959-p0final.md:7932:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1959-p0final.md:9856:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1959-p0final.md:9869:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-1959-p0final.md:14234:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-1959-p0final.md:14247:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2006-p0final2.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2006-p0final2.md:3334:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2006-p0final2.md:3347:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2006-p0final2.md:6158:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2006-p0final2.md:6171:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2010-p0final3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2010-p0final3.md:3354:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2010-p0final3.md:3367:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2010-p0final3.md:5465:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2010-p0final3.md:5478:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2010-p0final3.md:8205:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2010-p0final3.md:8218:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2010-p0final3.md:9721:docs/reviews\codex-20260428-2010-p0final3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2010-p0final3.md:9791:docs/reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2010-p0final3.md:9823:docs/reviews\codex-20260428-2010-p0final3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2010-p0final3.md:9893:docs/reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:3361:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:3374:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:5494:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:5507:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:8676:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "customerFcmToken|fcmToken|udhaarLedger|closedAt|shopDeactivationSweep|shopLifecycle|dpdpRetentionUntil" functions src packages apps firestore.rules tools .' in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:8733:functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:8734:functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:8851:.\_bmad-output\planning-artifacts\ux-spec.md:1402:| 42 | `deactivating` banner | Firestore real-time listener fires on `Shop.shopLifecycle` transition `active → deactivating` | Persistent top banner across all customer-app screens (shop landing, chat, Project detail, mere-orders). Amber warning color token,…75998 tokens truncated…vanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:8852:.\docs\reviews\codex-20260428-1937-pass.md:7750:.\docs\reviews\codex-20260428-1919-final.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:8891:.\docs\reviews\codex-20260428-1937-pass.md:8916:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken\" apps packages/lib_core/lib functions/src tools/src -g '"'!docs/**'"'" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:8894:.\docs\reviews\codex-20260428-1937-pass.md:8920:functions/src\shop_deactivation_sweep.ts:131:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:8895:.\docs\reviews\codex-20260428-1937-pass.md:8921:functions/src\shop_deactivation_sweep.ts:144:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:8932:.\docs\reviews\codex-20260428-1949-final2.md:1714:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:8946:.\docs\reviews\codex-20260428-1949-final2.md:3300:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:8947:.\docs\reviews\codex-20260428-1949-final2.md:3313:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9016:functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9017:functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9170:.\_bmad-output\planning-artifacts\solution-architecture.md:1849:        const fcmToken = customerDoc.data()?.fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9171:.\_bmad-output\planning-artifacts\solution-architecture.md:1851:        if (!fcmToken) continue;
docs/reviews/codex-20260428-2016-p0final4.md:9172:.\_bmad-output\planning-artifacts\solution-architecture.md:1855:          token: fcmToken,
docs/reviews/codex-20260428-2016-p0final4.md:9178:.\_bmad-output\planning-artifacts\solution-architecture.md:2307:        const fcmToken = cust.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9179:.\_bmad-output\planning-artifacts\solution-architecture.md:2308:        if (fcmToken) {
docs/reviews/codex-20260428-2016-p0final4.md:9180:.\_bmad-output\planning-artifacts\solution-architecture.md:2310:            token: fcmToken,
docs/reviews/codex-20260428-2016-p0final4.md:9202:.\_bmad-output\planning-artifacts\solution-architecture.md:2974:- (b) Store on a separate `fcmTokens` collection keyed by device ID. Allows pre-auth notification subscription. But: extra collection, extra read, extra security rule.
docs/reviews/codex-20260428-2016-p0final4.md:9203:.\_bmad-output\planning-artifacts\solution-architecture.md:2978:**🔒 LOCKED — Decision: Option (a). FCM token is stored as a field on the Customer document at `shops/{shopId}/customers/{customerUid}.fcmToken`.** Updated whenever the token rotates (the FCM SDK exposes a token-refresh callback). The `sendUdhaarReminder` function reads it via the customer document. The Firestore schema in §5 already shows this field on the Customer entity. Implementation note for Amelia: handle the token-refresh listener in `lib_core/src/persistence/fcm_token_manager.dart`.
docs/reviews/codex-20260428-2016-p0final4.md:9235:.\_bmad-output\planning-artifacts\prd.md:2040:4. Burnout warning fires but the operator has no `fcmToken`: Crashlytics event still logs; ops runbook handles out-of-band contact.
docs/reviews/codex-20260428-2016-p0final4.md:9399:.\functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9400:.\functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9476:.\docs\reviews\codex-20260428-2016-p0final4.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9490:.\docs\reviews\codex-20260428-2016-p0final4.md:3361:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9491:.\docs\reviews\codex-20260428-2016-p0final4.md:3374:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9514:.\docs\reviews\codex-20260428-2016-p0final4.md:5494:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9515:.\docs\reviews\codex-20260428-2016-p0final4.md:5507:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9532:.\docs\reviews\codex-20260428-2016-p0final4.md:8676:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "customerFcmToken|fcmToken|udhaarLedger|closedAt|shopDeactivationSweep|shopLifecycle|dpdpRetentionUntil" functions src packages apps firestore.rules tools .' in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:9556:.\docs\reviews\codex-20260428-2010-p0final3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9570:.\docs\reviews\codex-20260428-2010-p0final3.md:3354:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9571:.\docs\reviews\codex-20260428-2010-p0final3.md:3367:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9594:.\docs\reviews\codex-20260428-2010-p0final3.md:5465:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9595:.\docs\reviews\codex-20260428-2010-p0final3.md:5478:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9643:.\docs\reviews\codex-20260428-2010-p0final3.md:8205:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9644:.\docs\reviews\codex-20260428-2010-p0final3.md:8218:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9704:.\docs\reviews\codex-20260428-2010-p0final3.md:9721:docs/reviews\codex-20260428-2010-p0final3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9705:.\docs\reviews\codex-20260428-2010-p0final3.md:9791:docs/reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9706:.\docs\reviews\codex-20260428-2010-p0final3.md:9823:docs/reviews\codex-20260428-2010-p0final3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9707:.\docs\reviews\codex-20260428-2010-p0final3.md:9893:docs/reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9744:.\docs\reviews\codex-20260428-2006-p0final2.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9758:.\docs\reviews\codex-20260428-2006-p0final2.md:3334:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9759:.\docs\reviews\codex-20260428-2006-p0final2.md:3347:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9785:.\docs\reviews\codex-20260428-2006-p0final2.md:6158:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9786:.\docs\reviews\codex-20260428-2006-p0final2.md:6171:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9870:.\docs\reviews\codex-20260428-1933-clean.md:1663:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:9882:.\docs\reviews\codex-20260428-1933-clean.md:3161:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9883:.\docs\reviews\codex-20260428-1933-clean.md:3174:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:9902:.\docs\reviews\codex-20260428-1933-clean.md:4985:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:9903:.\docs\reviews\codex-20260428-1933-clean.md:4998:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10009:.\docs\reviews\codex-20260428-1959-p0final.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10023:.\docs\reviews\codex-20260428-1959-p0final.md:3324:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10024:.\docs\reviews\codex-20260428-1959-p0final.md:3337:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10063:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10074:.\docs\reviews\codex-20260428-1806.md:3085:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10075:.\docs\reviews\codex-20260428-1806.md:3098:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10093:.\docs\reviews\codex-20260428-1806.md:4937:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10094:.\docs\reviews\codex-20260428-1806.md:4950:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10116:.\docs\reviews\codex-20260428-1806.md:7991:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken|FirebaseMessaging|getToken\\(|messaging\\(\\)\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10119:.\docs\reviews\codex-20260428-1806.md:7996:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10120:.\docs\reviews\codex-20260428-1806.md:7997:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10147:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10202:.\docs\reviews\codex-20260428-1956-p0only.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10216:.\docs\reviews\codex-20260428-1956-p0only.md:3254:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10217:.\docs\reviews\codex-20260428-1956-p0only.md:3267:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10240:.\docs\reviews\codex-20260428-1956-p0only.md:5234:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10241:.\docs\reviews\codex-20260428-1956-p0only.md:5247:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10279:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10290:.\docs\reviews\codex-20260428-1857-rerun.md:3153:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10291:.\docs\reviews\codex-20260428-1857-rerun.md:3166:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10309:.\docs\reviews\codex-20260428-1857-rerun.md:5074:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10310:.\docs\reviews\codex-20260428-1857-rerun.md:5087:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10319:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10322:.\docs\reviews\codex-20260428-1857-rerun.md:6791:.\functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10323:.\docs\reviews\codex-20260428-1857-rerun.md:6792:.\functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10327:.\docs\reviews\codex-20260428-1857-rerun.md:6796:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10330:.\docs\reviews\codex-20260428-1857-rerun.md:6799:.\docs\reviews\codex-20260428-1857-rerun.md:3153:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10331:.\docs\reviews\codex-20260428-1857-rerun.md:6800:.\docs\reviews\codex-20260428-1857-rerun.md:3166:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10334:.\docs\reviews\codex-20260428-1857-rerun.md:6803:.\docs\reviews\codex-20260428-1857-rerun.md:5074:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10335:.\docs\reviews\codex-20260428-1857-rerun.md:6804:.\docs\reviews\codex-20260428-1857-rerun.md:5087:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10336:.\docs\reviews\codex-20260428-1857-rerun.md:6805:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10337:.\docs\reviews\codex-20260428-1857-rerun.md:6806:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10340:.\docs\reviews\codex-20260428-1857-rerun.md:6809:.\docs\reviews\codex-20260428-1806.md:3085:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10341:.\docs\reviews\codex-20260428-1857-rerun.md:6810:.\docs\reviews\codex-20260428-1806.md:3098:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10344:.\docs\reviews\codex-20260428-1857-rerun.md:6813:.\docs\reviews\codex-20260428-1806.md:4937:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10345:.\docs\reviews\codex-20260428-1857-rerun.md:6814:.\docs\reviews\codex-20260428-1806.md:4950:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10346:.\docs\reviews\codex-20260428-1857-rerun.md:6815:.\docs\reviews\codex-20260428-1806.md:7991:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken|FirebaseMessaging|getToken\\(|messaging\\(\\)\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10349:.\docs\reviews\codex-20260428-1857-rerun.md:6818:.\docs\reviews\codex-20260428-1806.md:7996:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10350:.\docs\reviews\codex-20260428-1857-rerun.md:6819:.\docs\reviews\codex-20260428-1806.md:7997:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10354:.\docs\reviews\codex-20260428-1857-rerun.md:6823:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10357:.\docs\reviews\codex-20260428-1857-rerun.md:6826:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10358:.\docs\reviews\codex-20260428-1857-rerun.md:6827:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10362:.\docs\reviews\codex-20260428-1857-rerun.md:6832:.\_bmad-output\planning-artifacts\prd.md:2040:4. Burnout warning fires but the operator has no `fcmToken`: Crashlytics event still logs; ops runbook handles out-of-band contact.
docs/reviews/codex-20260428-2016-p0final4.md:10363:.\docs\reviews\codex-20260428-1857-rerun.md:6833:.\_bmad-output\planning-artifacts\solution-architecture.md:1849:        const fcmToken = customerDoc.data()?.fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10364:.\docs\reviews\codex-20260428-1857-rerun.md:6834:.\_bmad-output\planning-artifacts\solution-architecture.md:1851:        if (!fcmToken) continue;
docs/reviews/codex-20260428-2016-p0final4.md:10365:.\docs\reviews\codex-20260428-1857-rerun.md:6835:.\_bmad-output\planning-artifacts\solution-architecture.md:1855:          token: fcmToken,
docs/reviews/codex-20260428-2016-p0final4.md:10366:.\docs\reviews\codex-20260428-1857-rerun.md:6836:.\_bmad-output\planning-artifacts\solution-architecture.md:2307:        const fcmToken = cust.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10367:.\docs\reviews\codex-20260428-1857-rerun.md:6837:.\_bmad-output\planning-artifacts\solution-architecture.md:2308:        if (fcmToken) {
docs/reviews/codex-20260428-2016-p0final4.md:10368:.\docs\reviews\codex-20260428-1857-rerun.md:6838:.\_bmad-output\planning-artifacts\solution-architecture.md:2310:            token: fcmToken,
docs/reviews/codex-20260428-2016-p0final4.md:10369:.\docs\reviews\codex-20260428-1857-rerun.md:6839:.\_bmad-output\planning-artifacts\solution-architecture.md:2974:- (b) Store on a separate `fcmTokens` collection keyed by device ID. Allows pre-auth notification subscription. But: extra collection, extra read, extra security rule.
docs/reviews/codex-20260428-2016-p0final4.md:10370:.\docs\reviews\codex-20260428-1857-rerun.md:6840:.\_bmad-output\planning-artifacts\solution-architecture.md:2978:**🔒 LOCKED — Decision: Option (a). FCM token is stored as a field on the Customer document at `shops/{shopId}/customers/{customerUid}.fcmToken`.** Updated whenever the token rotates (the FCM SDK exposes a token-refresh callback). The `sendUdhaarReminder` function reads it via the customer document. The Firestore schema in §5 already shows this field on the Customer entity. Implementation note for Amelia: handle the token-refresh listener in `lib_core/src/persistence/fcm_token_manager.dart`.
docs/reviews/codex-20260428-2016-p0final4.md:10373:.\docs\reviews\codex-20260428-1857-rerun.md:6846:.\functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10374:.\docs\reviews\codex-20260428-1857-rerun.md:6847:.\functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10378:.\docs\reviews\codex-20260428-1857-rerun.md:6851:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10381:.\docs\reviews\codex-20260428-1857-rerun.md:6854:.\docs\reviews\codex-20260428-1857-rerun.md:3153:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10382:.\docs\reviews\codex-20260428-1857-rerun.md:6855:.\docs\reviews\codex-20260428-1857-rerun.md:3166:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10385:.\docs\reviews\codex-20260428-1857-rerun.md:6858:.\docs\reviews\codex-20260428-1857-rerun.md:5074:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10386:.\docs\reviews\codex-20260428-1857-rerun.md:6859:.\docs\reviews\codex-20260428-1857-rerun.md:5087:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10387:.\docs\reviews\codex-20260428-1857-rerun.md:6860:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10388:.\docs\reviews\codex-20260428-1857-rerun.md:6861:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10391:.\docs\reviews\codex-20260428-1857-rerun.md:6864:.\docs\reviews\codex-20260428-1806.md:3085:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10392:.\docs\reviews\codex-20260428-1857-rerun.md:6865:.\docs\reviews\codex-20260428-1806.md:3098:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10395:.\docs\reviews\codex-20260428-1857-rerun.md:6868:.\docs\reviews\codex-20260428-1806.md:4937:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10396:.\docs\reviews\codex-20260428-1857-rerun.md:6869:.\docs\reviews\codex-20260428-1806.md:4950:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10397:.\docs\reviews\codex-20260428-1857-rerun.md:6870:.\docs\reviews\codex-20260428-1806.md:7991:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken|FirebaseMessaging|getToken\\(|messaging\\(\\)\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10400:.\docs\reviews\codex-20260428-1857-rerun.md:6873:.\docs\reviews\codex-20260428-1806.md:7996:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10401:.\docs\reviews\codex-20260428-1857-rerun.md:6874:.\docs\reviews\codex-20260428-1806.md:7997:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10405:.\docs\reviews\codex-20260428-1857-rerun.md:6878:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10408:.\docs\reviews\codex-20260428-1857-rerun.md:6881:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10409:.\docs\reviews\codex-20260428-1857-rerun.md:6882:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10413:.\docs\reviews\codex-20260428-1857-rerun.md:6887:.\_bmad-output\planning-artifacts\prd.md:2040:4. Burnout warning fires but the operator has no `fcmToken`: Crashlytics event still logs; ops runbook handles out-of-band contact.
docs/reviews/codex-20260428-2016-p0final4.md:10414:.\docs\reviews\codex-20260428-1857-rerun.md:6888:.\_bmad-output\planning-artifacts\solution-architecture.md:1849:        const fcmToken = customerDoc.data()?.fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10415:.\docs\reviews\codex-20260428-1857-rerun.md:6889:.\_bmad-output\planning-artifacts\solution-architecture.md:1851:        if (!fcmToken) continue;
docs/reviews/codex-20260428-2016-p0final4.md:10416:.\docs\reviews\codex-20260428-1857-rerun.md:6890:.\_bmad-output\planning-artifacts\solution-architecture.md:1855:          token: fcmToken,
docs/reviews/codex-20260428-2016-p0final4.md:10417:.\docs\reviews\codex-20260428-1857-rerun.md:6891:.\_bmad-output\planning-artifacts\solution-architecture.md:2307:        const fcmToken = cust.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10418:.\docs\reviews\codex-20260428-1857-rerun.md:6892:.\_bmad-output\planning-artifacts\solution-architecture.md:2308:        if (fcmToken) {
docs/reviews/codex-20260428-2016-p0final4.md:10419:.\docs\reviews\codex-20260428-1857-rerun.md:6893:.\_bmad-output\planning-artifacts\solution-architecture.md:2310:            token: fcmToken,
docs/reviews/codex-20260428-2016-p0final4.md:10420:.\docs\reviews\codex-20260428-1857-rerun.md:6894:.\_bmad-output\planning-artifacts\solution-architecture.md:2974:- (b) Store on a separate `fcmTokens` collection keyed by device ID. Allows pre-auth notification subscription. But: extra collection, extra read, extra security rule.
docs/reviews/codex-20260428-2016-p0final4.md:10421:.\docs\reviews\codex-20260428-1857-rerun.md:6895:.\_bmad-output\planning-artifacts\solution-architecture.md:2978:**🔒 LOCKED — Decision: Option (a). FCM token is stored as a field on the Customer document at `shops/{shopId}/customers/{customerUid}.fcmToken`.** Updated whenever the token rotates (the FCM SDK exposes a token-refresh callback). The `sendUdhaarReminder` function reads it via the customer document. The Firestore schema in §5 already shows this field on the Customer entity. Implementation note for Amelia: handle the token-refresh listener in `lib_core/src/persistence/fcm_token_manager.dart`.
docs/reviews/codex-20260428-2016-p0final4.md:10429:.\docs\reviews\codex-20260428-1857-rerun.md:7025:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10430:.\docs\reviews\codex-20260428-1857-rerun.md:7038:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10448:.\docs\reviews\codex-20260428-1857-rerun.md:7349:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|getToken\\(|onTokenRefresh|FirebaseMessaging\" apps packages functions tools -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10451:.\docs\reviews\codex-20260428-1857-rerun.md:7356:functions\src\shop_deactivation_sweep.ts:127:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10452:.\docs\reviews\codex-20260428-1857-rerun.md:7357:functions\src\shop_deactivation_sweep.ts:140:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10531:.\docs\reviews\codex-20260428-1919-final.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10543:.\docs\reviews\codex-20260428-1919-final.md:3157:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10544:.\docs\reviews\codex-20260428-1919-final.md:3170:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10571:.\docs\reviews\codex-20260428-1919-final.md:5680:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10572:.\docs\reviews\codex-20260428-1919-final.md:5693:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10634:.\docs\reviews\codex-20260428-1919-final.md:7726:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10635:.\docs\reviews\codex-20260428-1919-final.md:7739:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10693:.\docs\reviews\codex-20260428-1942-p3.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10707:.\docs\reviews\codex-20260428-1942-p3.md:3172:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10708:.\docs\reviews\codex-20260428-1942-p3.md:3185:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10731:.\docs\reviews\codex-20260428-1942-p3.md:5706:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10732:.\docs\reviews\codex-20260428-1942-p3.md:5719:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10755:.\docs\reviews\codex-20260428-1942-p3.md:7579:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken\" apps packages functions tools --glob '"'!**/*.g.dart'"'" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10761:.\docs\reviews\codex-20260428-1942-p3.md:7586:functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10762:.\docs\reviews\codex-20260428-1942-p3.md:7587:functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10795:.\docs\reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10807:.\docs\reviews\codex-20260428-1937-pass.md:3166:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10808:.\docs\reviews\codex-20260428-1937-pass.md:3179:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10829:.\docs\reviews\codex-20260428-1937-pass.md:4647:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10830:.\docs\reviews\codex-20260428-1937-pass.md:4660:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10852:.\docs\reviews\codex-20260428-1937-pass.md:6216:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10853:.\docs\reviews\codex-20260428-1937-pass.md:6229:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10879:.\docs\reviews\codex-20260428-1937-pass.md:7585:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10880:.\docs\reviews\codex-20260428-1937-pass.md:7596:.\docs\reviews\codex-20260428-1937-pass.md:1668:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10881:.\docs\reviews\codex-20260428-1937-pass.md:7632:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10882:.\docs\reviews\codex-20260428-1937-pass.md:7673:.\docs\reviews\codex-20260428-1933-clean.md:1663:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10883:.\docs\reviews\codex-20260428-1937-pass.md:7716:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10884:.\docs\reviews\codex-20260428-1937-pass.md:7726:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10885:.\docs\reviews\codex-20260428-1937-pass.md:7727:.\docs\reviews\codex-20260428-1857-rerun.md:6796:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10886:.\docs\reviews\codex-20260428-1937-pass.md:7728:.\docs\reviews\codex-20260428-1857-rerun.md:6805:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10887:.\docs\reviews\codex-20260428-1937-pass.md:7729:.\docs\reviews\codex-20260428-1857-rerun.md:6806:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10888:.\docs\reviews\codex-20260428-1937-pass.md:7730:.\docs\reviews\codex-20260428-1857-rerun.md:6823:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10889:.\docs\reviews\codex-20260428-1937-pass.md:7732:.\docs\reviews\codex-20260428-1857-rerun.md:6851:.\docs\reviews\codex-20260428-1857-rerun.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10890:.\docs\reviews\codex-20260428-1937-pass.md:7733:.\docs\reviews\codex-20260428-1857-rerun.md:6860:.\docs\reviews\codex-20260428-1857-rerun.md:6783:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"customerFcmToken|fcmToken|operators\\)\" functions src packages apps tools firestore.rules ." in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10891:.\docs\reviews\codex-20260428-1937-pass.md:7734:.\docs\reviews\codex-20260428-1857-rerun.md:6861:.\docs\reviews\codex-20260428-1806.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10892:.\docs\reviews\codex-20260428-1937-pass.md:7735:.\docs\reviews\codex-20260428-1857-rerun.md:6878:.\docs\architecture-source-of-truth.md:1393:| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10893:.\docs\reviews\codex-20260428-1937-pass.md:7750:.\docs\reviews\codex-20260428-1919-final.md:1659:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10932:.\docs\reviews\codex-20260428-1937-pass.md:8916:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"fcmToken|customerFcmToken\" apps packages/lib_core/lib functions/src tools/src -g '"'!docs/**'"'" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:10935:.\docs\reviews\codex-20260428-1937-pass.md:8920:functions/src\shop_deactivation_sweep.ts:131:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10936:.\docs\reviews\codex-20260428-1937-pass.md:8921:functions/src\shop_deactivation_sweep.ts:144:    const t = opDoc.data().fcmToken;
docs/reviews/codex-20260428-2016-p0final4.md:10973:.\docs\reviews\codex-20260428-1949-final2.md:1714:+| **E** | ✅ **RESOLVED** (server side) — `shop_deactivation_sweep.ts` now sends bilingual (Devanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-20260428-2016-p0final4.md:10987:.\docs\reviews\codex-20260428-1949-final2.md:3300:+/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
docs/reviews/codex-20260428-2016-p0final4.md:10988:.\docs\reviews\codex-20260428-1949-final2.md:3313:+    const t = opDoc.data().fcmToken;
docs/reviews/codex-phase-5a-r1.md:1533:docs/reviews/codex-20260428-2016-p0final4.md:8676:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "customerFcmToken|fcmToken|udhaarLedger|closedAt|shopDeactivationSweep|shopLifecycle|dpdpRetentionUntil" functions src packages apps firestore.rules tools .' in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-phase-5a-r1.md:1584:docs/reviews/codex-20260428-2016-p0final4.md:8851:.\_bmad-output\planning-artifacts\ux-spec.md:1402:| 42 | `deactivating` banner | Firestore real-time listener fires on `Shop.shopLifecycle` transition `active → deactivating` | Persistent top banner across all customer-app screens (shop landing, chat, Project detail, mere-orders). Amber warning color token,…75998 tokens truncated…vanagari title/body + concatenated English) FCM on both `deactivating → purgeScheduled` and `purgeScheduled → purged`. Token discovery is best-effort: customer tokens come from `customerFcmToken` fields on udhaar ledger docs (the only place customer tokens currently land); operator tokens come from the operators collection (`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. The audit history row now includes a `notificationsSent` count. **Caveat:** until customer-side `getToken()` registration lands (drift MT-2 / §15.2.L), customers without an open udhaar ledger won't receive notifications — the function logs an explicit "no tokens available — skipped silently" line so the gap is visible. | (resolved) | (resolved + MT-2 dependency) |
docs/reviews/codex-phase-5a-r1.md:1787:docs/reviews/codex-20260428-2016-p0final4.md:9532:.\docs\reviews\codex-20260428-2016-p0final4.md:8676:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "customerFcmToken|fcmToken|udhaarLedger|closedAt|shopDeactivationSweep|shopLifecycle|dpdpRetentionUntil" functions src packages apps firestore.rules tools .' in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-phase-7a-r3.md:12091:(`fcmToken` field). Per-token failures (stale tokens, etc.) are logged at WARN and counted but don't abort the batch. 
docs/runbook/shop_deactivation_full_lifecycle.md:87:- Operator FCM tokens land on `operators/{uid}` doc (`fcmToken` field) — may be absent if shopkeeper_app hasn't registered its token yet
docs/threat-model.md:24:| A7 | **FCM tokens** (operator + customer device tokens) | Firebase Cloud Messaging | Device-routing identifier (semi-PII) | Firestore (`/shops/{shopId}/operators/{uid}.fcmToken`, future `customers/{uid}.fcmToken`) | Cloud Functions `shop_deactivation_sweep`, `multi_tenant_audit` paging (planned A11) |
functions/src/lib/breach_notifier.ts:49:/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
functions/src/lib/breach_notifier.ts:65:        const t = opDoc.data().fcmToken;
functions/src/shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
functions/src/shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
functions/test/breach_notifier.test.ts:32:// Per-shop operators map: { shopId → [{ fcmToken? }] }. Tests assign before
functions/test/breach_notifier.test.ts:35:const operatorsByShop = new Map<string, Array<{ fcmToken?: string }>>();
functions/test/breach_notifier.test.ts:112:      { fcmToken: 'tok_alpha' },
functions/test/breach_notifier.test.ts:113:      { fcmToken: 'tok_beta' },
functions/test/breach_notifier.test.ts:115:    operatorsByShop.set('shop_2', [{ fcmToken: 'tok_gamma' }]);
functions/test/breach_notifier.test.ts:162:    operatorsByShop.set('shop_1', [{ fcmToken: 'tok_alpha' }]);
functions/test/breach_notifier.test.ts:174:      { fcmToken: 'tok_shared' },
functions/test/breach_notifier.test.ts:175:      { fcmToken: 'tok_shared' },
functions/test/breach_notifier.test.ts:187:    operatorsByShop.set('shop_1', [{}]); // operator with no fcmToken field
functions/test/breach_notifier.test.ts:206:      { fcmToken: 'tok_good' },
functions/test/breach_notifier.test.ts:207:      { fcmToken: 'tok_dead' },
functions/test/breach_notifier.test.ts:229:    operatorsByShop.set('shop_ok', [{ fcmToken: 'tok_ok' }]);
functions/test/breach_notifier.test.ts:244:    operatorsByShop.set('shop_1', [{ fcmToken: 'tok' }]);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/join_decision_circle.ts functions/test/join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 551ms:
diff --git a/functions/src/join_decision_circle.ts b/functions/src/join_decision_circle.ts
index 29bedf3..e87203e 100644
--- a/functions/src/join_decision_circle.ts
+++ b/functions/src/join_decision_circle.ts
@@ -205,11 +205,17 @@ export const joinDecisionCircle = onCall(
         // Legacy path (phone collision, no token): full account merge —
         // sourceUid is being deprecated. Move DC membership to destUid.
         if (!tokenPayload) {
+          // A3 (drift §15.1.X): canonical collection is `decision_circles`
+          // (snake_case plural — matches firestore.rules:920, customer-app
+          // draft_controller.dart, persona_toggle.dart, and the cross-tenant
+          // rules harness). Earlier `decisionCircle` (camelCase singular) was
+          // a ghost-collection write — Admin SDK bypassed rules so runtime
+          // succeeded, but no client read the path it produced.
           const sourceMemberRef = shopRef
-            .collection('decisionCircle')
+            .collection('decision_circles')
             .doc(sourceUid);
           const destMemberRef = shopRef
-            .collection('decisionCircle')
+            .collection('decision_circles')
             .doc(destUid);
 
           const sourceMemberSnap = await txn.get(sourceMemberRef);
diff --git a/functions/test/join_decision_circle.test.ts b/functions/test/join_decision_circle.test.ts
index dd5c073..38dc4ee 100644
--- a/functions/test/join_decision_circle.test.ts
+++ b/functions/test/join_decision_circle.test.ts
@@ -57,10 +57,19 @@ jest.mock('firebase-functions/v2', () => ({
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
   if (ref && ref._isShopRef) return { exists: true };
+  if (ref && ref._isSourceMemberRef) {
+    return {
+      exists: true,
+      data: () => ({ uid: ref._memberUid, personas: [] }),
+    };
+  }
   return { exists: false };
 });
 const mockTxnSet = jest.fn();
@@ -69,11 +78,31 @@ const mockTxn = { get: mockTxnGet, set: mockTxnSet, delete: mockTxnDelete };
 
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
+      return {
+        doc: (uid: string) => {
+          // Source member ref is the one queried first in the legacy path —
+          // mark it so mockTxnGet returns exists=true and the write fires.
+          // Subsequent doc() calls (destMemberRef) return exists=false.
+          if (uid === SOURCE_UID) {
+            return { _isSourceMemberRef: true, _memberUid: uid, _collection: sub };
+          }
+          return { _memberRef: true, _collection: sub };
+        },
+      };
     }
     if (sub === 'projects' || sub === 'chatThreads') {
       // Support both the legacy where().get() path and the token path
@@ -157,6 +186,7 @@ const DEST_UID = 'uid_bob';
 
 beforeEach(() => {
   jest.clearAllMocks();
+  mockShopCollectionNames.length = 0;
 });
 
 describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () => {
@@ -253,4 +283,78 @@ describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () =>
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
+      // The actual write must land on a ref obtained from the canonical
+      // collection. txn.set is called with destMemberRef (collection
+      // 'decision_circles', doc DEST_UID).
+      expect(mockTxnSet).toHaveBeenCalled();
+      const setCall = mockTxnSet.mock.calls[0];
+      const writtenRef = setCall[0];
+      expect(writtenRef._collection).toBe('decision_circles');
+
+      // Source member doc must be deleted from the canonical collection.
+      expect(mockTxnDelete).toHaveBeenCalled();
+      const deleteCall = mockTxnDelete.mock.calls[0];
+      const deletedRef = deleteCall[0];
+      expect(deletedRef._collection).toBe('decision_circles');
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
+      expect(mockTxnSet).not.toHaveBeenCalled();
+      expect(mockTxnDelete).not.toHaveBeenCalled();
+    });
+  });
 });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/privacy.astro apps/marketing_site/src/pages/terms.astro apps/marketing_site/package-lock.json tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 542ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 520ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml apps/customer_app/android/app/src/main/AndroidManifest.xml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 589ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2831ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 2499ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content pubspec.yaml | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 568ms:
# =============================================================================
# Yugma Dukaan â€” workspace root pubspec
# Holds dev_dependencies shared across all member packages
# =============================================================================

name: yugma_dukaan_workspace
publish_to: none

environment:
  sdk: ^3.5.0

# Melos workspace member discovery is via melos.yaml (not native workspace).
# This file exists primarily to host the workspace-level dev tools.

dev_dependencies:
  melos: ^6.3.0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T15:24:58.172852Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120336 milliseconds

 exited 124 in 120336ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem apps/customer_app -Filter pubspec.lock; Get-ChildItem apps/shopkeeper_app -Filter pubspec.lock' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1105ms:


    Directory: C:\Alok\Business Projects\Almira-Project\apps\customer_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          46511 pubspec.lock                                                         


    Directory: C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          49791 pubspec.lock                                                         



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/customer_app/pubspec.lock -Pattern '"'^  crypto:'"' -Context 0,5; Select-String -Path apps/shopkeeper_app/pubspec.lock -Pattern '"'^  url_launcher:'"' -Context 0,5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 620ms:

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



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 540ms:
?? .codex-review/
?? docs/prod-readiness-sessions/
?? docs/production-readiness-review-2026-05-06.md
?? docs/reviews/codex-phase-A-prod-readiness-r1.md
?? docs/reviews/codex-phase-A-prod-readiness-r2.md
?? docs/reviews/codex-phase-A-prod-readiness-r3.md
?? docs/reviews/codex-phase-A-prod-readiness-r4.md
?? docs/reviews/codex-phase-A-prod-readiness-r5.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart analyze lib/features/auth/consent_repo.dart lib/features/auth/dpdp_consent_sheet.dart lib/features/project/commit_screen.dart lib/features/orders/invoice_fonts.dart lib/features/orders/order_detail_screen.dart' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T15:28:14.687581Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 180.4 seconds
Output:
command timed out after 180362 milliseconds

 exited 124 in 180362ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/yugma_theme_extension.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1135ms:
   1: // =============================================================================
   2: // YugmaThemeExtension â€” Material 3 ThemeExtension that consumes
   3: // ShopThemeTokens and exposes them as a coherent ThemeData layer.
   4: //
   5: // Every screen reads colors via:
   6: //   final theme = context.yugmaTheme;
   7: //   Container(color: theme.shopPrimary, ...)
   8: //
   9: // Per ADR-003: NO hardcoded colors in any feature widget. Adding shop #2
  10: // requires a new ShopThemeTokens document, not a code change.
  11: //
  12: // The ThemeExtension implements lerp() so theme transitions
  13: // (e.g., when shopkeeper updates colors via Settings) animate
  14: // smoothly without jarring cuts.
  15: //
  16: // Ported faithfully from `_bmad-output/planning-artifacts/frontend-design-
  17: // bundle/lib_core/theme/yugma_theme_extension.dart` during Phase 2.0 Wave 1.
  18: // =============================================================================
  19: 
  20: import 'package:flutter/material.dart';
  21: 
  22: import 'shop_theme_tokens.dart';
  23: import 'tokens.dart';
  24: 
  25: /// Custom Material 3 ThemeExtension that consumes [ShopThemeTokens] and
  26: /// exposes them as live theme values for widgets to consume.
  27: @immutable
  28: class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
  29:   /// Construct the extension. All fields are required.
  30:   const YugmaThemeExtension({
  31:     required this.shopId,
  32:     required this.brandName,
  33:     required this.brandNameEnglish,
  34:     required this.ownerName,
  35:     required this.taglineDevanagari,
  36:     required this.taglineEnglish,
  37:     required this.shopPrimary,
  38:     required this.shopPrimaryDeep,
  39:     required this.shopSecondary,
  40:     required this.shopAccent,
  41:     required this.shopAccentGlow,
  42:     required this.shopCommit,
  43:     required this.shopBackground,
  44:     required this.shopBackgroundWarmer,
  45:     required this.shopSurface,
  46:     required this.shopSurfaceElevated,
  47:     required this.shopDivider,
  48:     required this.shopTextPrimary,
  49:     required this.shopTextSecondary,
  50:     required this.shopTextMuted,
  51:     required this.shopTextOnPrimary,
  52:     required this.fontFamilyDevanagariDisplay,
  53:     required this.fontFamilyDevanagariBody,
  54:     required this.fontFamilyEnglishDisplay,
  55:     required this.fontFamilyEnglishBody,
  56:     required this.shopkeeperFaceUrl,
  57:     required this.greetingVoiceNoteId,
  58:     required this.city,
  59:     required this.marketArea,
  60:     required this.establishedYear,
  61:     required this.whatsappNumberE164,
  62:     required this.upiVpa,
  63:     required this.gstNumber,
  64:     this.bankAccountNumber,
  65:     this.bankIfsc,
  66:     this.bankAccountHolderName,
  67:     this.bankBranch,
  68:     required this.isElderTier,
  69:   });
  70: 
  71:   /// Factory: build from a [ShopThemeTokens] document with optional elder tier.
  72:   factory YugmaThemeExtension.fromTokens(
  73:     ShopThemeTokens tokens, {
  74:     bool isElderTier = false,
  75:   }) {
  76:     return YugmaThemeExtension(
  77:       shopId: tokens.shopId,
  78:       brandName: tokens.brandName,
  79:       brandNameEnglish: tokens.brandNameEnglish,
  80:       ownerName: tokens.ownerName,
  81:       taglineDevanagari: tokens.taglineDevanagari,
  82:       taglineEnglish: tokens.taglineEnglish,
  83:       shopPrimary: _hexToColor(tokens.primaryColorHex),
  84:       shopPrimaryDeep: _hexToColor(tokens.primaryDeepColorHex),
  85:       shopSecondary: _hexToColor(tokens.secondaryColorHex),
  86:       shopAccent: _hexToColor(tokens.accentColorHex),
  87:       shopAccentGlow: _hexToColor(tokens.accentGlowColorHex),
  88:       shopCommit: _hexToColor(tokens.commitColorHex),
  89:       shopBackground: _hexToColor(tokens.backgroundColorHex),
  90:       shopBackgroundWarmer: YugmaColors.backgroundWarmer, // derived constant
  91:       shopSurface: _hexToColor(tokens.surfaceColorHex),
  92:       shopSurfaceElevated: YugmaColors.surfaceElevated,
  93:       shopDivider: _hexToColor(tokens.primaryColorHex).withValues(alpha: 0.12),
  94:       shopTextPrimary: _hexToColor(tokens.textPrimaryColorHex),
  95:       shopTextSecondary: YugmaColors.textSecondary,
  96:       shopTextMuted: YugmaColors.textMuted,
  97:       shopTextOnPrimary: _hexToColor(tokens.textOnPrimaryColorHex),
  98:       fontFamilyDevanagariDisplay: tokens.fontFamilyDevanagariDisplay,
  99:       fontFamilyDevanagariBody: tokens.fontFamilyDevanagariBody,
 100:       fontFamilyEnglishDisplay: tokens.fontFamilyEnglishDisplay,
 101:       fontFamilyEnglishBody: tokens.fontFamilyEnglishBody,
 102:       shopkeeperFaceUrl: tokens.shopkeeperFaceUrl,
 103:       greetingVoiceNoteId: tokens.greetingVoiceNoteId,
 104:       city: tokens.city,
 105:       marketArea: tokens.marketArea,
 106:       establishedYear: tokens.establishedYear,
 107:       whatsappNumberE164: tokens.whatsappNumberE164,
 108:       upiVpa: tokens.upiVpa,
 109:       gstNumber: tokens.gstNumber,
 110:       bankAccountNumber: tokens.bankAccountNumber,
 111:       bankIfsc: tokens.bankIfsc,
 112:       bankAccountHolderName: tokens.bankAccountHolderName,
 113:       bankBranch: tokens.bankBranch,
 114:       isElderTier: isElderTier,
 115:     );
 116:   }
 117: 
 118:   // â”€â”€â”€ Identity â”€â”€â”€
 119: 
 120:   /// Shop ID slug (e.g., "sunil-trading-company").
 121:   final String shopId;
 122: 
 123:   /// Devanagari brand name.
 124:   final String brandName;
 125: 
 126:   /// English brand name.
 127:   final String brandNameEnglish;
 128: 
 129:   /// Owner's informal name (e.g., "à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾").
 130:   final String ownerName;
 131: 
 132:   /// Devanagari tagline for hero / landing.
 133:   final String taglineDevanagari;
 134: 
 135:   /// English tagline.
 136:   final String taglineEnglish;
 137: 
 138:   // â”€â”€â”€ Colors (live, parsed from ShopThemeTokens hex strings) â”€â”€â”€
 139: 
 140:   /// Primary sheesham brown.
 141:   final Color shopPrimary;
 142: 
 143:   /// Deeper sheesham for pressed states.
 144:   final Color shopPrimaryDeep;
 145: 
 146:   /// Secondary saddle brown.
 147:   final Color shopSecondary;
 148: 
 149:   /// Antique brass accent.
 150:   final Color shopAccent;
 151: 
 152:   /// Brass glow for focus rings.
 153:   final Color shopAccentGlow;
 154: 
 155:   /// Oxblood commit color. ONLY for commit / payment-success / udhaar acceptance.
 156:   final Color shopCommit;
 157: 
 158:   /// Aged cream background.
 159:   final Color shopBackground;
 160: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- packages/lib_core/lib/src/theme/yugma_theme_extension.dart; Get-Content packages/lib_core/lib/src/theme/tokens.dart | Select-String -Pattern 'YugmaFonts' -Context 0,80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 737ms:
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

> class YugmaFonts {
>   YugmaFonts._();
  
    // Devanagari (source-of-truth locale per ADR-008)
  
    /// Devanagari display font â€” characterful, designed for clarity.
    static const String devaDisplay = 'Tiro Devanagari Hindi';
  
    /// Devanagari body font â€” warm and highly readable.
    static const String devaBody = 'Mukta';
  
    // English (secondary toggle)
  
    /// English display font â€” variable serif with personality.
    static const String enDisplay = 'Fraunces';
  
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
  
    /// H2 â€” section headings.
    static const double h2 = 22.0;
  
    /// H3 â€” sub-section headings.
    static const double h3 = 18.0;
  
    /// Body large â€” prominent paragraph text.
    static const double bodyLarge = 17.0;
  
    /// Body â€” default paragraph text.
    static const double body = 15.0;
  
    /// Body small â€” dense lists + metadata.
    static const double bodySmall = 14.0;
  
    /// Caption â€” photo captions + footnotes.
    static const double caption = 13.0;
  
    /// Label â€” buttons + chips.
    static const double label = 12.0;
  
    // Elder tier multiplier (per PRD P2.3, brief Constraint accessibility)
  
    /// Multiplier applied to every type size when elder tier is active.
    /// 1.4Ã— means 15sp body â†’ 21sp body.
    static const double elderMultiplier = 1.4;
  
    /// Helper to compute elder-tier size from a base size.
    static double elder(double base) => base * elderMultiplier;
  }
  
  /// Line heights â€” generous for Devanagari conjuncts.
  class YugmaLineHeights {
    YugmaLineHeights._();
  
    /// Tight line height â€” for display headings only.
    static const double tight = 1.25;
  
    /// Snug â€” for sub-headings.
    static const double snug = 1.4;
  
    /// Normal â€” default for body text.
    static const double normal = 1.6;
  
    /// Loose â€” for poetry / long-form / ritual copy.


warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class InvoiceTemplate\\|InvoiceTemplate\" packages apps/customer_app/lib | Select-Object -First 30" in C:\Alok\Business Projects\Almira-Project
 succeeded in 806ms:
apps/customer_app/lib/features/orders/invoice_fonts.dart:19:/// Bundle of `pw.Font` instances ready to hand to `InvoiceTemplate`.
apps/customer_app/lib/features/orders/order_detail_screen.dart:429:      final template = InvoiceTemplate(
apps/customer_app/lib/features/orders/order_detail_screen.dart:458:      final fileName = InvoiceTemplate.fileName(project.projectId, date);
packages/lib_core/lib/src/invoice/invoice_template.dart:2:// InvoiceTemplate — B1.13 Devanagari invoice / receipt generation.
packages/lib_core/lib/src/invoice/invoice_template.dart:65:class InvoiceTemplate {
packages/lib_core/lib/src/invoice/invoice_template.dart:66:  const InvoiceTemplate({
packages/lib_core/test/invoice/invoice_template_test.dart:2:// InvoiceTemplate — B1.13 unit tests.
packages/lib_core/test/invoice/invoice_template_test.dart:30:  late InvoiceTemplate template;
packages/lib_core/test/invoice/invoice_template_test.dart:33:    template = InvoiceTemplate(
packages/lib_core/test/invoice/invoice_template_test.dart:95:  group('InvoiceTemplate', () {
packages/lib_core/test/invoice/invoice_template_test.dart:144:  group('InvoiceTemplate.fileName', () {
packages/lib_core/test/invoice/invoice_template_test.dart:146:      final name = InvoiceTemplate.fileName(
packages/lib_core/test/invoice/invoice_template_test.dart:154:      final name = InvoiceTemplate.fileName(
packages/lib_core/test/invoice/invoice_template_test.dart:162:      final name = InvoiceTemplate.fileName(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 594ms:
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
 156:               pw.Column(
 157:                 crossAxisAlignment: pw.CrossAxisAlignment.start,
 158:                 children: [
 159:                   pw.Text(dateStr, style: bodyStyle),
 160:                   pw.SizedBox(height: 4),
 161:                   pw.Text(
 162:                     payload.customerDisplayName,
 163:                     style: bodyBold,
 164:                   ),
 165:                 ],
 166:               ),
 167:               pw.Text('#$shortId', style: monoBold),
 168:             ],
 169:           ),
 170:           pw.SizedBox(height: 16),
 171: 
 172:           // ============== LINE ITEMS TABLE ==============
 173:           _buildLineItemsTable(
 174:             project.lineItems,
 175:             bodyStyle,
 176:             bodyBold,
 177:             monoStyle,
 178:           ),
 179:           pw.SizedBox(height: 12),
 180: 
 181:           // ============== TOTALS ==============
 182:           pw.Divider(thickness: 0.5),
 183:           pw.SizedBox(height: 8),
 184:           pw.Row(
 185:             mainAxisAlignment: pw.MainAxisAlignment.end,
 186:             children: [
 187:               pw.Text('à¤•à¥à¤²: ', style: bodyBold),
 188:               pw.Text(
 189:                 'â‚¹${formatInr(project.totalAmount)}',
 190:                 style: monoBold,
 191:               ),
 192:             ],
 193:           ),
 194:           if (paymentMethodLabel.isNotEmpty) ...[
 195:             pw.SizedBox(height: 4),
 196:             pw.Row(
 197:               mainAxisAlignment: pw.MainAxisAlignment.end,
 198:               children: [
 199:                 pw.Text('à¤­à¥à¤—à¤¤à¤¾à¤¨: ', style: captionStyle),
 200:                 pw.Text(paymentMethodLabel, style: captionStyle),
 201:               ],
 202:             ),
 203:           ],
 204: 
 205:           // Udhaar balance (edge case #2)
 206:           if (payload.udhaarRunningBalance != null &&
 207:               payload.udhaarRunningBalance! > 0) ...[
 208:             pw.SizedBox(height: 8),
 209:             pw.Row(
 210:               mainAxisAlignment: pw.MainAxisAlignment.end,
 211:               children: [
 212:                 pw.Text('à¤¬à¤¾à¤•à¥€: ', style: bodyBold),
 213:                 pw.Text(
 214:                   'â‚¹${formatInr(payload.udhaarRunningBalance!)}',
 215:                   style: monoBold,
 216:                 ),
 217:               ],
 218:             ),
 219:           ],
 220: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/test/features/auth/dpdp_consent_test.dart apps/customer_app/test/features/orders/invoice_template_test.dart apps/customer_app/test/golden/typography_smoke_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1365ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .gitignore functions/required_secrets.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 623ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File apps/customer_app/assets,apps/shopkeeper_app/assets -ErrorAction SilentlyContinue | Select-Object -First 20 | ForEach-Object {$_.FullName}; git ls-files apps/customer_app/assets apps/shopkeeper_app/assets | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 12103ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"defineSecret\\|JOIN_TOKEN_HMAC_SECRET\\|GITHUB_PAT\" functions/src .github docs | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
2026-05-07T15:29:24.084257Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.6 seconds
Output:
.github/workflows/ci-flutter.yml:50:        run: echo "$HOME/.pub-cache/bin" >> $GITHUB_PATH
docs/architecture-source-of-truth.md:699:| 2 | `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore `onDocumentWritten` `shops/{shopId}/theme/current` | n/a | `GITHUB_PAT` | Admin |
docs/architecture-source-of-truth.md:745:| `triggerMarketingRebuild` → GitHub Actions | `POST https://api.github.com/repos/aloktiwarigit/sunil_trading_comp/actions/workflows/ci-marketing.yml/dispatches` | `GITHUB_PAT` via Firebase Secret Manager |
docs/architecture-source-of-truth.md:961:    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
docs/architecture-source-of-truth.md:1219:| `GITHUB_PAT` | `triggerMarketingRebuild` Cloud Fn (Secret Manager) | GitHub workflow_dispatch |
docs/architecture-source-of-truth.md:1313:Single Firebase Secret Manager-bound credential: `GITHUB_PAT`. All GitHub Actions secrets listed in §10.3. **No secret-scanning CI step** (gitleaks / trufflehog) — drift §15.2.V. **No Dependabot, no CodeQL, no Semgrep, no Trivy, no SBOM, no SLSA** — agency enterprise floor unmet — drift §15.2.W.
docs/architecture-source-of-truth.md:1391:| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1806.md:158:+- **§15.1 P0 backlog: ALL CLOSED** ✅ on the code side. Remaining ops steps before shop #2: (a) `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per env [P0-A]; (b) Firebase Console App Check enforcement toggle for Firestore + Storage [P0-C]; (c) GitHub branch protection rule requiring `Codex review gate / verify-marker` [P0-Q]; (d) founder ratification of the DPDP grace = 30 days recommendation [P0-D]; (e) Phase 1 multi-tenant work (deep-link infra + customer FCM token registration + tenant onboarding tooling — see `C:\Users\alokt\.claude\plans\modular-shimmying-deer.md`).
docs/reviews/codex-20260428-1806.md:965:+| 2 | `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore `onDocumentWritten` `shops/{shopId}/theme/current` | n/a | `GITHUB_PAT` | Admin |
docs/reviews/codex-20260428-1806.md:1011:+| `triggerMarketingRebuild` → GitHub Actions | `POST https://api.github.com/repos/aloktiwarigit/sunil_trading_comp/actions/workflows/ci-marketing.yml/dispatches` | `GITHUB_PAT` via Firebase Secret Manager |
docs/reviews/codex-20260428-1806.md:1227:+    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
docs/reviews/codex-20260428-1806.md:1483:+| `GITHUB_PAT` | `triggerMarketingRebuild` Cloud Fn (Secret Manager) | GitHub workflow_dispatch |
docs/reviews/codex-20260428-1806.md:1577:+Single Firebase Secret Manager-bound credential: `GITHUB_PAT`. All GitHub Actions secrets listed in §10.3. **No secret-scanning CI step** (gitleaks / trufflehog) — drift §15.2.V. **No Dependabot, no CodeQL, no Semgrep, no Trivy, no SBOM, no SLSA** — agency enterprise floor unmet — drift §15.2.W.
docs/reviews/codex-20260428-1806.md:1655:+| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1806.md:2403:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1806.md:2408:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1806.md:2411:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1806.md:2417:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1806.md:2423:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1806.md:2439:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1806.md:2576:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:2577:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:2658:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:2659:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:2760:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1806.md:2793:+ * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1806.md:2797:+  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:2804:+      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1806.md:2805:+        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1806.md:3270:+      delete process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:3272:+      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
docs/reviews/codex-20260428-1806.md:3427:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:3438:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:3999:// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1806.md:4032: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1806.md:4036:  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:4043:      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1806.md:4044:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1806.md:4271:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1806.md:4276:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1806.md:4279:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1806.md:4285:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1806.md:4291:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1806.md:4307:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1806.md:4428:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:4429:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:4510:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:4511:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:4612:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1806.md:4645:+ * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1806.md:4649:+  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:4656:+      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1806.md:4657:+        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1806.md:5143:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:5144:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:6537:+      delete process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:6539:+      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
docs/reviews/codex-20260428-1806.md:6694:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:6705:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:6839:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:6840:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:6956:docs\reviews\codex-20260428-1806.md:1655:+| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1806.md:7043:docs\architecture-source-of-truth.md:1389:| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1857-rerun.md:158:+- **§15.1 P0 backlog: ALL CLOSED** ✅ on the code side. Remaining ops steps before shop #2: (a) `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per env [P0-A]; (b) Firebase Console App Check enforcement toggle for Firestore + Storage [P0-C]; (c) GitHub branch protection rule requiring `Codex review gate / verify-marker` [P0-Q]; (d) founder ratification of the DPDP grace = 30 days recommendation [P0-D]; (e) Phase 1 multi-tenant work (deep-link infra + customer FCM token registration + tenant onboarding tooling — see `C:\Users\alokt\.claude\plans\modular-shimmying-deer.md`).
docs/reviews/codex-20260428-1857-rerun.md:965:+| 2 | `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore `onDocumentWritten` `shops/{shopId}/theme/current` | n/a | `GITHUB_PAT` | Admin |
docs/reviews/codex-20260428-1857-rerun.md:1011:+| `triggerMarketingRebuild` → GitHub Actions | `POST https://api.github.com/repos/aloktiwarigit/sunil_trading_comp/actions/workflows/ci-marketing.yml/dispatches` | `GITHUB_PAT` via Firebase Secret Manager |
docs/reviews/codex-20260428-1857-rerun.md:1227:+    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
docs/reviews/codex-20260428-1857-rerun.md:1483:+| `GITHUB_PAT` | `triggerMarketingRebuild` Cloud Fn (Secret Manager) | GitHub workflow_dispatch |
docs/reviews/codex-20260428-1857-rerun.md:1577:+Single Firebase Secret Manager-bound credential: `GITHUB_PAT`. All GitHub Actions secrets listed in §10.3. **No secret-scanning CI step** (gitleaks / trufflehog) — drift §15.2.V. **No Dependabot, no CodeQL, no Semgrep, no Trivy, no SBOM, no SLSA** — agency enterprise floor unmet — drift §15.2.W.
docs/reviews/codex-20260428-1857-rerun.md:1655:+| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1857-rerun.md:2403:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1857-rerun.md:2408:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1857-rerun.md:2411:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1857-rerun.md:2417:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1857-rerun.md:2423:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1857-rerun.md:2439:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1857-rerun.md:2576:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:2577:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:2658:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:2659:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:2828:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1857-rerun.md:2861:+ * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1857-rerun.md:2865:+  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1857-rerun.md:2872:+      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1857-rerun.md:2873:+        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1857-rerun.md:3338:+      delete process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1857-rerun.md:3340:+      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
docs/reviews/codex-20260428-1857-rerun.md:3495:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1857-rerun.md:3506:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1857-rerun.md:4340:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1857-rerun.md:4345:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1857-rerun.md:4348:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1857-rerun.md:4354:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1857-rerun.md:4360:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1857-rerun.md:4376:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1857-rerun.md:4497:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:4498:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:4579:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:4580:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:4749:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and

 exited 1 in 594ms:
.github/workflows/ci-flutter.yml:50:        run: echo "$HOME/.pub-cache/bin" >> $GITHUB_PATH
docs/architecture-source-of-truth.md:699:| 2 | `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore `onDocumentWritten` `shops/{shopId}/theme/current` | n/a | `GITHUB_PAT` | Admin |
docs/architecture-source-of-truth.md:745:| `triggerMarketingRebuild` → GitHub Actions | `POST https://api.github.com/repos/aloktiwarigit/sunil_trading_comp/actions/workflows/ci-marketing.yml/dispatches` | `GITHUB_PAT` via Firebase Secret Manager |
docs/architecture-source-of-truth.md:961:    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
docs/architecture-source-of-truth.md:1219:| `GITHUB_PAT` | `triggerMarketingRebuild` Cloud Fn (Secret Manager) | GitHub workflow_dispatch |
docs/architecture-source-of-truth.md:1313:Single Firebase Secret Manager-bound credential: `GITHUB_PAT`. All GitHub Actions secrets listed in §10.3. **No secret-scanning CI step** (gitleaks / trufflehog) — drift §15.2.V. **No Dependabot, no CodeQL, no Semgrep, no Trivy, no SBOM, no SLSA** — agency enterprise floor unmet — drift §15.2.W.
docs/architecture-source-of-truth.md:1391:| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1806.md:158:+- **§15.1 P0 backlog: ALL CLOSED** ✅ on the code side. Remaining ops steps before shop #2: (a) `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per env [P0-A]; (b) Firebase Console App Check enforcement toggle for Firestore + Storage [P0-C]; (c) GitHub branch protection rule requiring `Codex review gate / verify-marker` [P0-Q]; (d) founder ratification of the DPDP grace = 30 days recommendation [P0-D]; (e) Phase 1 multi-tenant work (deep-link infra + customer FCM token registration + tenant onboarding tooling — see `C:\Users\alokt\.claude\plans\modular-shimmying-deer.md`).
docs/reviews/codex-20260428-1806.md:965:+| 2 | `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore `onDocumentWritten` `shops/{shopId}/theme/current` | n/a | `GITHUB_PAT` | Admin |
docs/reviews/codex-20260428-1806.md:1011:+| `triggerMarketingRebuild` → GitHub Actions | `POST https://api.github.com/repos/aloktiwarigit/sunil_trading_comp/actions/workflows/ci-marketing.yml/dispatches` | `GITHUB_PAT` via Firebase Secret Manager |
docs/reviews/codex-20260428-1806.md:1227:+    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
docs/reviews/codex-20260428-1806.md:1483:+| `GITHUB_PAT` | `triggerMarketingRebuild` Cloud Fn (Secret Manager) | GitHub workflow_dispatch |
docs/reviews/codex-20260428-1806.md:1577:+Single Firebase Secret Manager-bound credential: `GITHUB_PAT`. All GitHub Actions secrets listed in §10.3. **No secret-scanning CI step** (gitleaks / trufflehog) — drift §15.2.V. **No Dependabot, no CodeQL, no Semgrep, no Trivy, no SBOM, no SLSA** — agency enterprise floor unmet — drift §15.2.W.
docs/reviews/codex-20260428-1806.md:1655:+| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1806.md:2403:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1806.md:2408:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1806.md:2411:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1806.md:2417:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1806.md:2423:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1806.md:2439:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1806.md:2576:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:2577:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:2658:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:2659:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:2760:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1806.md:2793:+ * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1806.md:2797:+  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:2804:+      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1806.md:2805:+        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1806.md:3270:+      delete process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:3272:+      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
docs/reviews/codex-20260428-1806.md:3427:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:3438:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:3999:// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1806.md:4032: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1806.md:4036:  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:4043:      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1806.md:4044:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1806.md:4271:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1806.md:4276:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1806.md:4279:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1806.md:4285:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1806.md:4291:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1806.md:4307:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1806.md:4428:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:4429:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:4510:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:4511:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:4612:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1806.md:4645:+ * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1806.md:4649:+  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:4656:+      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1806.md:4657:+        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1806.md:5143:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:5144:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:6537:+      delete process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1806.md:6539:+      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
docs/reviews/codex-20260428-1806.md:6694:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:6705:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1806.md:6839:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1806.md:6840:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1806.md:6956:docs\reviews\codex-20260428-1806.md:1655:+| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1806.md:7043:docs\architecture-source-of-truth.md:1389:| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1857-rerun.md:158:+- **§15.1 P0 backlog: ALL CLOSED** ✅ on the code side. Remaining ops steps before shop #2: (a) `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per env [P0-A]; (b) Firebase Console App Check enforcement toggle for Firestore + Storage [P0-C]; (c) GitHub branch protection rule requiring `Codex review gate / verify-marker` [P0-Q]; (d) founder ratification of the DPDP grace = 30 days recommendation [P0-D]; (e) Phase 1 multi-tenant work (deep-link infra + customer FCM token registration + tenant onboarding tooling — see `C:\Users\alokt\.claude\plans\modular-shimmying-deer.md`).
docs/reviews/codex-20260428-1857-rerun.md:965:+| 2 | `triggerMarketingRebuild` | `trigger_marketing_rebuild.ts` | Firestore `onDocumentWritten` `shops/{shopId}/theme/current` | n/a | `GITHUB_PAT` | Admin |
docs/reviews/codex-20260428-1857-rerun.md:1011:+| `triggerMarketingRebuild` → GitHub Actions | `POST https://api.github.com/repos/aloktiwarigit/sunil_trading_comp/actions/workflows/ci-marketing.yml/dispatches` | `GITHUB_PAT` via Firebase Secret Manager |
docs/reviews/codex-20260428-1857-rerun.md:1227:+    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
docs/reviews/codex-20260428-1857-rerun.md:1483:+| `GITHUB_PAT` | `triggerMarketingRebuild` Cloud Fn (Secret Manager) | GitHub workflow_dispatch |
docs/reviews/codex-20260428-1857-rerun.md:1577:+Single Firebase Secret Manager-bound credential: `GITHUB_PAT`. All GitHub Actions secrets listed in §10.3. **No secret-scanning CI step** (gitleaks / trufflehog) — drift §15.2.V. **No Dependabot, no CodeQL, no Semgrep, no Trivy, no SBOM, no SLSA** — agency enterprise floor unmet — drift §15.2.W.
docs/reviews/codex-20260428-1857-rerun.md:1655:+| **A** | ✅ **RESOLVED** (server side) — `functions/src/lib/hmac_join_token.ts` is the new utility (mint + verify, base64url payload + hex hmac-sha256, 7-day default TTL, base64url-decode + JSON parse + payload-shape check + constant-time comparison). `generate_wa_me_link.ts` mints when `includeJoinLink: true` and embeds the per-shop subdomain join URL in the wa.me text; `join_decision_circle.ts` REQUIRES `joinToken` and verifies HMAC + binding (token's shopId / originalCustomerUid must match request). 19 unit tests in `functions/test/hmac_join_token.test.ts` cover roundtrip, malformed/multi-dot/empty rejection, tampered payload + signature, expiry boundary, secret rotation, missing/short secret, non-JSON payload, missing fields. **Ops step:** `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per environment — captured in `docs/runbook/staging-setup.md` Step 5.55. **Customer app router** wa.me-deep-link extractor is Phase 1 multi-tenant work (the URL pattern is `https://{shopId}.yugmalabs.ai/join?token=...` matching the per-shop subdomain plan). | (resolved) | (resolved + secret-set ops step + Phase 1 client work) |
docs/reviews/codex-20260428-1857-rerun.md:2403:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1857-rerun.md:2408:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1857-rerun.md:2411:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1857-rerun.md:2417:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1857-rerun.md:2423:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1857-rerun.md:2439:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1857-rerun.md:2576:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:2577:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:2658:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:2659:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:2828:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
docs/reviews/codex-20260428-1857-rerun.md:2861:+ * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
docs/reviews/codex-20260428-1857-rerun.md:2865:+  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1857-rerun.md:2872:+      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
docs/reviews/codex-20260428-1857-rerun.md:2873:+        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
docs/reviews/codex-20260428-1857-rerun.md:3338:+      delete process.env.JOIN_TOKEN_HMAC_SECRET;
docs/reviews/codex-20260428-1857-rerun.md:3340:+      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
docs/reviews/codex-20260428-1857-rerun.md:3495:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1857-rerun.md:3506:+    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
docs/reviews/codex-20260428-1857-rerun.md:4340:+## Step 5.55 — JOIN_TOKEN_HMAC_SECRET (P0-A ops step)
docs/reviews/codex-20260428-1857-rerun.md:4345:+secrets: ['JOIN_TOKEN_HMAC_SECRET']
docs/reviews/codex-20260428-1857-rerun.md:4348:+This secret is the HMAC-SHA256 key used to sign + verify Decision-Circle join tokens (drift §15.1.A / ADR-009 v1.0.3). Without it set, `firebase deploy --only functions` succeeds but the first invocation throws `JOIN_TOKEN_HMAC_SECRET is not set or is too short`.
docs/reviews/codex-20260428-1857-rerun.md:4354:+openssl rand -hex 32 | xargs -I {} firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env} --data-file <(echo -n "{}")
docs/reviews/codex-20260428-1857-rerun.md:4360:+firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET --project yugma-dukaan-{env}
docs/reviews/codex-20260428-1857-rerun.md:4376:+echo "JOIN_TOKEN_HMAC_SECRET=$(openssl rand -hex 32)" >> functions/.secret.local
docs/reviews/codex-20260428-1857-rerun.md:4497:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:4498:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:4579:+    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
docs/reviews/codex-20260428-1857-rerun.md:4580:+    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
docs/reviews/codex-20260428-1857-rerun.md:4749:+// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions/src/trigger_marketing_rebuild.ts | Select-String -Pattern 'defineSecret|secrets|GITHUB_PAT|process.env' -Context 2,2" in C:\Alok\Business Projects\Almira-Project
 succeeded in 605ms:

  //       read-check-write on system/marketing_builds (F4 TOCTOU fix)
  //   #2: Build fails â†’ previous version stays deployed (Firebase Hosting default)
> //   #3: GitHub PAT rotation â†’ update via `firebase functions:secrets:set GITHUB_PAT`
  //
> // Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
  // The PAT needs `actions:write` scope on the target repo only.
  //
  import * as admin from 'firebase-admin';
  import { onDocumentWritten } from 'firebase-functions/v2/firestore';
> import { defineSecret, defineString } from 'firebase-functions/params';
  import { logger } from 'firebase-functions/v2';
  
> // â”€â”€â”€ Secrets & params â”€â”€â”€
  
> const githubPat = defineSecret('GITHUB_PAT');
  
> // Repo coords are config, not secrets â€” set via firebase.json `params` or
  // `.env.{alias}` files. Defaults match the current production repo so
  // existing deployments need no action.
      memory: '256MiB',
      timeoutSeconds: 30,
>     secrets: [githubPat],
    },
    async (event) => {
      if (!pat) {
        logger.error(
>         'GITHUB_PAT secret is empty â€” cannot trigger workflow_dispatch. ' +
>           'Run: firebase functions:secrets:set GITHUB_PAT',
        );
        return;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions/src/generate_wa_me_link.ts | Select-String -Pattern 'defineSecret|secrets|JOIN_TOKEN' -Context 1,1; Get-Content functions/src/join_decision_circle.ts | Select-String -Pattern 'defineSecret|secrets|JOIN_TOKEN' -Context 1,1" in C:\Alok\Business Projects\Almira-Project
 succeeded in 575ms:

  
> import { mintJoinToken } from './lib/hmac_join_token';
  
      // Â§15.1.A â€” HMAC join token signing. Wired via Firebase Secret
>     // Manager: set with `firebase functions:secrets:set
>     // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
>     secrets: ['JOIN_TOKEN_HMAC_SECRET'],
    },
  
> import { verifyJoinToken, JoinTokenPayload } from './lib/hmac_join_token';
  
      // Â§15.1.A â€” HMAC join token verification. Wired via Firebase Secret
>     // Manager: set with `firebase functions:secrets:set
>     // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
>     secrets: ['JOIN_TOKEN_HMAC_SECRET'],
    },



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 591ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 260 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 523ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class Customer\\|Customer.fromJson\" packages/lib_core/lib apps/customer_app/lib | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 620ms:
apps/customer_app/lib/app.dart:23:class CustomerApp extends ConsumerWidget {
apps/customer_app/lib/features/auth/consent_repo.dart:100:    // CustomerRepo.createAnonymous() produces so that Customer.fromJson()
apps/customer_app/lib/features/chat/customer_chat_screen.dart:26:class CustomerChatScreen extends ConsumerStatefulWidget {
apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dart:43:class CustomerUdhaarScreen extends ConsumerWidget {
packages/lib_core/lib/src/models/customer.dart:13:class Customer with _$Customer {
packages/lib_core/lib/src/models/customer.dart:30:  factory Customer.fromJson(Map<String, dynamic> json) =>
packages/lib_core/lib/src/models/customer_memory.dart:57:class CustomerMemory with _$CustomerMemory {
packages/lib_core/lib/src/repositories/customer_memory_repo.dart:38:class CustomerMemoryRepoException implements Exception {
packages/lib_core/lib/src/repositories/customer_memory_repo.dart:46:class CustomerMemoryRepo {
packages/lib_core/lib/src/repositories/customer_repo.dart:22:class CustomerRepoException implements Exception {
packages/lib_core/lib/src/repositories/customer_repo.dart:30:class CustomerRepo {
packages/lib_core/lib/src/repositories/customer_repo.dart:53:    return Customer.fromJson(<String, dynamic>{
packages/lib_core/lib/src/repositories/customer_repo.dart:62:        return Customer.fromJson(<String, dynamic>{

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/customer.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}; Get-Content packages/lib_core/lib/src/repositories/customer_repo.dart | Select-Object -First 120 | ForEach-Object -Begin {$i=1} -Process {"R{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 601ms:
   1: // =============================================================================
   2: // Customer â€” Freezed model for /shops/{shopId}/customers/{customerId}.
   3: //
   4: // Schema per SAD v1.0.4 Â§5 with S4.18 repeat-customer tracking field.
   5: // =============================================================================
   6: 
   7: import 'package:freezed_annotation/freezed_annotation.dart';
   8: 
   9: part 'customer.freezed.dart';
  10: part 'customer.g.dart';
  11: 
  12: @freezed
  13: class Customer with _$Customer {
  14:   const factory Customer({
  15:     required String shopId,
  16:     required String customerId,
  17:     String? displayName,
  18:     String? phoneNumber,
  19:     @Default(false) bool isPhoneVerified,
  20:     DateTime? phoneVerifiedAt,
  21:     String? upiVpa,
  22: 
  23:     /// S4.18 â€” repeat-customer event tracking. Cloud Function appends the
  24:     /// new Project ID on every Project commit and caps the array at 10
  25:     /// most-recent entries. Read by the ops dashboard to compute repeat %.
  26:     @Default(<String>[]) List<String> previousProjectIds,
  27:     required DateTime createdAt,
  28:   }) = _Customer;
  29: 
  30:   factory Customer.fromJson(Map<String, dynamic> json) =>
  31:       _$CustomerFromJson(json);
  32: 
  33:   const Customer._();
  34: 
  35:   /// True iff this customer has at least one completed prior Project
  36:   /// (S4.18 analytics dashboard tile).
  37:   bool get isRepeatCustomer => previousProjectIds.isNotEmpty;
  38: }
R   1: // =============================================================================
R   2: // CustomerRepo â€” Firestore access for /shops/{shopId}/customers/{customerId}.
R   3: //
R   4: // Sprint 2.1 scope: the minimum write surface needed by the phone-upgrade
R   5: // coordinator (I6.2). Full customer-owned / operator-owned partition
R   6: // discipline consistent with Standing Rule 11 lands in Sprint 4 when
R   7: // customer-written fields (occasion, preferences) start appearing.
R   8: //
R   9: // For Sprint 2, this repo exposes only the system-owned writes that the
R  10: // upgrade flow needs:
R  11: //   - createAnonymous(uid) â€” first-time anonymous customer doc creation
R  12: //   - markPhoneVerified(uid, phoneE164) â€” upgrade stamp per PRD I6.2 AC #3
R  13: //   - markForCleanup(uid) â€” orphan marker for PRD I6.2 AC #4 collision path
R  14: // =============================================================================
R  15: 
R  16: import 'package:cloud_firestore/cloud_firestore.dart';
R  17: import 'package:logging/logging.dart';
R  18: 
R  19: import '../models/customer.dart';
R  20: import '../shop_id_provider.dart';
R  21: 
R  22: class CustomerRepoException implements Exception {
R  23:   const CustomerRepoException(this.code, this.message);
R  24:   final String code;
R  25:   final String message;
R  26:   @override
R  27:   String toString() => 'CustomerRepoException($code): $message';
R  28: }
R  29: 
R  30: class CustomerRepo {
R  31:   CustomerRepo({
R  32:     required FirebaseFirestore firestore,
R  33:     required ShopIdProvider shopIdProvider,
R  34:   })  : _firestore = firestore,
R  35:         _shopIdProvider = shopIdProvider;
R  36: 
R  37:   final FirebaseFirestore _firestore;
R  38:   final ShopIdProvider _shopIdProvider;
R  39:   static final Logger _log = Logger('CustomerRepo');
R  40: 
R  41:   CollectionReference<Map<String, dynamic>> _collection() => _firestore
R  42:       .collection('shops')
R  43:       .doc(_shopIdProvider.shopId)
R  44:       .collection('customers');
R  45: 
R  46:   // ---------------------------------------------------------------------------
R  47:   // Reads
R  48:   // ---------------------------------------------------------------------------
R  49: 
R  50:   Future<Customer?> getByUid(String uid) async {
R  51:     final snap = await _collection().doc(uid).get();
R  52:     if (!snap.exists) return null;
R  53:     return Customer.fromJson(<String, dynamic>{
R  54:       ...snap.data()!,
R  55:       'customerId': uid,
R  56:     });
R  57:   }
R  58: 
R  59:   Stream<Customer?> watchByUid(String uid) =>
R  60:       _collection().doc(uid).snapshots().map((snap) {
R  61:         if (!snap.exists) return null;
R  62:         return Customer.fromJson(<String, dynamic>{
R  63:           ...snap.data()!,
R  64:           'customerId': uid,
R  65:         });
R  66:       });
R  67: 
R  68:   // ---------------------------------------------------------------------------
R  69:   // System writes (upgrade flow only â€” not user-initiated)
R  70:   // ---------------------------------------------------------------------------
R  71: 
R  72:   /// Create a minimal customer document on first anonymous sign-in.
R  73:   ///
R  74:   /// Truly idempotent â€” wraps the write in a Firestore transaction that
R  75:   /// first checks if the document exists. If it exists, no write happens
R  76:   /// at all. If it doesn't exist, the fields below are written with
R  77:   /// server timestamp `createdAt`.
R  78:   ///
R  79:   /// **Why a transaction:** a naive `set(..., merge: true)` with
R  80:   /// `FieldValue.serverTimestamp()` would overwrite `createdAt` on every
R  81:   /// retry because Firestore regenerates the timestamp on every merge
R  82:   /// regardless of field existence. This was flagged as finding B3 in
R  83:   /// the Sprint 2.1 code review.
R  84:   Future<void> createAnonymous(String uid) async {
R  85:     final ref = _collection().doc(uid);
R  86:     await _firestore.runTransaction((txn) async {
R  87:       final snap = await txn.get(ref);
R  88:       if (snap.exists) {
R  89:         // Already created â€” do nothing. createdAt is preserved verbatim.
R  90:         return;
R  91:       }
R  92:       txn.set(ref, <String, Object?>{
R  93:         'customerId': uid,
R  94:         'shopId': _shopIdProvider.shopId,
R  95:         'isPhoneVerified': false,
R  96:         'previousProjectIds': <String>[],
R  97:         'createdAt': FieldValue.serverTimestamp(),
R  98:       });
R  99:     });
R 100:     _log.info('createAnonymous uid=$uid');
R 101:   }
R 102: 
R 103:   /// Mark a customer as phone-verified with E.164 phone number.
R 104:   ///
R 105:   /// Called by PhoneUpgradeCoordinator after a successful
R 106:   /// `linkWithCredential` on the Firebase Auth side per PRD I6.2 AC #3.
R 107:   /// Uses server timestamp for `phoneVerifiedAt` so the value is
R 108:   /// authoritative regardless of clock skew.
R 109:   Future<void> markPhoneVerified(String uid, String phoneE164) async {
R 110:     await _collection().doc(uid).set(
R 111:       <String, Object?>{
R 112:         'isPhoneVerified': true,
R 113:         'phoneNumber': phoneE164,
R 114:         'phoneVerifiedAt': FieldValue.serverTimestamp(),
R 115:         'updatedAt': FieldValue.serverTimestamp(),
R 116:       },
R 117:       SetOptions(merge: true),
R 118:     );
R 119:     _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
R 120:   }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/commit_controller.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 599ms:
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
  24: import 'package:customer_app/main.dart';
  25: 
  26: /// Stages of the commit flow.
  27: enum CommitFlowStage {
  28:   /// Ready to start â€” the commit button is visible.
  29:   idle,
  30: 
  31:   /// Customer is entering their phone number for OTP.
  32:   enteringPhone,
  33: 
  34:   /// OTP sent â€” waiting for the customer to enter the code.
  35:   awaitingOtp,
  36: 
  37:   /// Phone verified (or OTP skipped), now writing the commit transaction.
  38:   committing,
  39: 
  40:   /// Commit succeeded â€” show confirmation + payment CTA.
  41:   committed,
  42: 
  43:   /// Something failed â€” the customer can retry.
  44:   error,
  45: }
  46: 
  47: /// Immutable state for the commit flow.
  48: class CommitFlowState {
  49:   const CommitFlowState({
  50:     required this.stage,
  51:     this.verificationId,
  52:     this.phoneE164,
  53:     this.errorMessage,
  54:     this.committedProject,
  55:   });
  56: 
  57:   /// Current stage of the flow.
  58:   final CommitFlowStage stage;
  59: 
  60:   /// Held between requestPhoneVerification â†’ confirmPhoneVerification.
  61:   final String? verificationId;
  62: 
  63:   /// Phone number the customer entered (E.164).
  64:   final String? phoneE164;
  65: 
  66:   /// Human-readable error for the UI.
  67:   final String? errorMessage;
  68: 
  69:   /// The committed Project snapshot (post-commit read).
  70:   final Project? committedProject;
  71: 
  72:   CommitFlowState copyWith({
  73:     CommitFlowStage? stage,
  74:     String? verificationId,
  75:     String? phoneE164,
  76:     String? errorMessage,
  77:     Project? committedProject,
  78:   }) {
  79:     return CommitFlowState(
  80:       stage: stage ?? this.stage,
  81:       verificationId: verificationId ?? this.verificationId,
  82:       phoneE164: phoneE164 ?? this.phoneE164,
  83:       errorMessage: errorMessage ?? this.errorMessage,
  84:       committedProject: committedProject ?? this.committedProject,
  85:     );
  86:   }
  87: }
  88: 
  89: /// Provider for the commit controller, scoped to a specific project.
  90: final commitControllerProvider =
  91:     AsyncNotifierProvider.family<CommitController, CommitFlowState, String>(
  92:   CommitController.new,
  93: );
  94: 
  95: class CommitController extends FamilyAsyncNotifier<CommitFlowState, String> {
  96:   static final Logger _log = Logger('CommitController');
  97: 
  98:   Timer? _cooldownTimer;
  99:   int _otpCooldownSeconds = 0;
 100: 
 101:   /// Remaining seconds before OTP can be re-sent. Zero means ready.
 102:   int get otpCooldownSeconds => _otpCooldownSeconds;
 103: 
 104:   @override
 105:   Future<CommitFlowState> build(String arg) async {
 106:     ref.onDispose(() {
 107:       _cooldownTimer?.cancel();
 108:     });
 109:     return const CommitFlowState(stage: CommitFlowStage.idle);
 110:   }
 111: 
 112:   String get _projectId => arg;
 113: 
 114:   /// Start the commit flow. If the customer is anonymous and OTP is enabled,
 115:   /// transitions to enteringPhone. Otherwise skips to committing.
 116:   Future<void> startCommit() async {
 117:     final authProvider = ref.read(authProviderInstanceProvider);
 118:     final user = authProvider.currentUser;
 119: 
 120:     if (user == null) {
 121:       state = AsyncData(const CommitFlowState(
 122:         stage: CommitFlowStage.error,
 123:         errorMessage: 'Not signed in',
 124:       ));
 125:       return;
 126:     }
 127: 
 128:     // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
 129:     // For Walking Skeleton, otpAtCommitEnabled defaults to true via
 130:     // RuntimeFeatureFlags.safeDefaults (no KillSwitchListener wired yet).
 131:     final needsOtp = user.isAnonymous;
 132: 
 133:     if (needsOtp) {
 134:       state = AsyncData(const CommitFlowState(
 135:         stage: CommitFlowStage.enteringPhone,
 136:       ));
 137:     } else {
 138:       // Already phone-verified or OTP disabled â€” skip to commit.
 139:       await _executeCommit(
 140:         customerPhone: user.phoneNumber,
 141:         customerDisplayName: user.displayName,
 142:       );
 143:     }
 144:   }
 145: 
 146:   /// Customer entered their phone number. Send the OTP.
 147:   Future<void> sendOtp(String phoneE164) async {
 148:     if (_otpCooldownSeconds > 0) return;
 149: 
 150:     final authProvider = ref.read(authProviderInstanceProvider);
 151: 
 152:     try {
 153:       final result = await authProvider.requestPhoneVerification(phoneE164);
 154:       _startCooldown();
 155:       state = AsyncData(CommitFlowState(
 156:         stage: CommitFlowStage.awaitingOtp,
 157:         verificationId: result.verificationId,
 158:         phoneE164: phoneE164,
 159:       ));
 160:     } on AuthException catch (e) {
 161:       _log.warning('OTP send failed: $e');
 162:       state = AsyncData(CommitFlowState(
 163:         stage: CommitFlowStage.error,
 164:         errorMessage: _mapAuthError(e),
 165:         phoneE164: phoneE164,
 166:       ));
 167:     }
 168:   }
 169: 
 170:   /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
 171:   /// then execute the commit transaction.
 172:   Future<void> verifyOtpAndCommit(String otpCode) async {
 173:     final current = state.valueOrNull;
 174:     if (current == null ||
 175:         current.verificationId == null ||
 176:         current.phoneE164 == null) {
 177:       return;
 178:     }
 179: 
 180:     state = AsyncData(current.copyWith(stage: CommitFlowStage.committing));
 181: 
 182:     final authProvider = ref.read(authProviderInstanceProvider);
 183:     final shopId = ref.read(shopIdProviderProvider).shopId;
 184:     final customerRepo = CustomerRepo(
 185:       firestore: FirebaseFirestore.instance,
 186:       shopIdProvider: ShopIdProvider(shopId),
 187:     );
 188: 
 189:     final coordinator = PhoneUpgradeCoordinator(
 190:       authProvider: authProvider,
 191:       customerRepo: customerRepo,
 192:     );
 193: 
 194:     try {
 195:       final result = await coordinator.upgradeAnonymousToPhone(
 196:         verificationId: current.verificationId!,
 197:         otpCode: otpCode,
 198:         phoneE164: current.phoneE164!,
 199:       );
 200: 
 201:       // Log analytics for the upgrade path.
 202:       Observability.analytics.logEvent(
 203:         name: AnalyticsEvents.authPhoneVerified,
 204:         parameters: PhoneUpgradeAnalyticsParams.forResult(result),
 205:       );
 206: 
 207:       // Now execute the commit transaction.
 208:       await _executeCommit(
 209:         customerPhone: current.phoneE164,
 210:         customerDisplayName: result.user.displayName,
 211:       );
 212:     } on AuthException catch (e) {
 213:       _log.warning('OTP verify failed: $e');
 214:       state = AsyncData(CommitFlowState(
 215:         stage: CommitFlowStage.error,
 216:         errorMessage: _mapAuthError(e),
 217:         verificationId: current.verificationId,
 218:         phoneE164: current.phoneE164,
 219:       ));
 220:     }
 221:   }
 222: 
 223:   /// Execute the Firestore commit transaction via ProjectRepo.
 224:   Future<void> _executeCommit({
 225:     String? customerPhone,
 226:     String? customerDisplayName,
 227:   }) async {
 228:     final current = state.valueOrNull;
 229:     state = AsyncData(CommitFlowState(
 230:       stage: CommitFlowStage.committing,
 231:       verificationId: current?.verificationId,
 232:       phoneE164: current?.phoneE164 ?? customerPhone,
 233:     ));
 234: 
 235:     final shopId = ref.read(shopIdProviderProvider).shopId;
 236:     final projectRepo = ProjectRepo(
 237:       firestore: FirebaseFirestore.instance,
 238:       shopIdProvider: ShopIdProvider(shopId),
 239:     );
 240: 
 241:     try {
 242:       await projectRepo.applyCustomerCommitPatch(
 243:         _projectId,
 244:         ProjectCustomerCommitPatch(
 245:           customerPhone: customerPhone,
 246:           customerDisplayName: customerDisplayName,
 247:         ),
 248:       );
 249: 
 250:       // Read the committed project for the confirmation screen.
 251:       // If this read fails, the commit still succeeded â€” show confirmation
 252:       // with whatever data we have.
 253:       Project? committed;
 254:       try {
 255:         committed = await projectRepo.getById(_projectId);
 256:       } on Exception catch (e) {
 257:         _log.warning('post-commit read failed (commit succeeded): $e');
 258:       }
 259: 
 260:       _log.info('project committed: $_projectId');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class PhoneUpgradeCoordinator\\|upgradeAnonymousToPhone\\|credential-already-in-use\\|previousProjectIds\" packages/lib_core/lib apps/customer_app/lib | Select-Object -First 160" in C:\Alok\Business Projects\Almira-Project
 succeeded in 595ms:
apps/customer_app/lib/features/auth/consent_repo.dart:110:          'previousProjectIds': <String>[],
apps/customer_app/lib/features/project/commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(
apps/customer_app/lib/features/project/commit_screen.dart:111:          // UID migration on credential-already-in-use is handled by
apps/customer_app/lib/features/project/commit_screen.dart:128:      // Belt-and-braces: if the OTP upgrade resolved a credential-already-in-use
packages/lib_core/lib/src/adapters/auth_provider.dart:180:/// call fails with `credential-already-in-use` AND the provider has
packages/lib_core/lib/src/adapters/auth_provider.dart:215:          message ?? 'credential-already-in-use: collision recovered',
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:198:        if (e.code == 'credential-already-in-use' ||
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:205:              'credential-already-in-use with null e.credential — '
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:470:      case 'credential-already-in-use':
packages/lib_core/lib/src/models/customer.dart:26:    @Default(<String>[]) List<String> previousProjectIds,
packages/lib_core/lib/src/models/customer.dart:37:  bool get isRepeatCustomer => previousProjectIds.isNotEmpty;
packages/lib_core/lib/src/repositories/customer_repo.dart:96:        'previousProjectIds': <String>[],
packages/lib_core/lib/src/repositories/customer_repo.dart:127:  /// `credential-already-in-use`, the caller signs into the existing
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:5:// (credential-already-in-use collision merger).
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:16://   2. Firebase returns credential-already-in-use (someone already
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:164:  /// credential-already-in-use collision. Existing phone-verified UID
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no signed-in user',
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -Skip 150 -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 796ms:
 151:   /// Which path the upgrade took â€” useful for analytics.
 152:   final PhoneUpgradePath path;
 153: 
 154:   /// If [path] == [PhoneUpgradePath.collisionMerger], the UID of the
 155:   /// anonymous session that was orphaned and marked for cleanup.
 156:   final String? orphanedAnonymousUid;
 157: }
 158: 
 159: enum PhoneUpgradePath {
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
 326:     };
 327:   }
 328: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content analysis_options.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 709ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/pubspec.yaml | Select-Object -First 80; Get-Content apps/shopkeeper_app/pubspec.yaml | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 632ms:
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

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
  analyzer_plugin: ^0.13.0
  # Pin record to 5.1.2 to prevent pub upgrading to a version whose
  # platform interface adds startStream â€” record_linux@0.7.2 (the latest)
  # doesn't implement it, causing Dart compile errors even on Android builds.
  record: 5.1.2

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/draft_controller.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 621ms:
   1: // =============================================================================
   2: // DraftController â€” Riverpod controller managing project draft state +
   3: // Firestore writes.
   4: //
   5: // Per C3.1:
   6: //   AC #1: From SKU detail, tapping "add to list" creates a Project draft
   7: //   AC #2: Project doc at shops/sunil-trading-company/projects/{projectId}
   8: //          with state="draft"
   9: //   AC #3: Line items added from selected SKU
  10: //   AC #4: Customer can add more items by browsing and tapping "add to list"
  11: //   AC #5: Draft is visible in a "My List" section from landing
  12: //
  13: // Per Standing Rule 11: Project writes via ProjectCustomerPatch ONLY.
  14: // The draft creation uses a direct Firestore set (creating the document),
  15: // which is permitted because the customer is the author of a new draft.
  16: // Subsequent field mutations use ProjectCustomerPatch.
  17: // =============================================================================
  18: 
  19: import 'dart:async';
  20: 
  21: import 'package:flutter/foundation.dart';
  22: import 'package:cloud_firestore/cloud_firestore.dart';
  23: import 'package:firebase_remote_config/firebase_remote_config.dart';
  24: import 'package:flutter_riverpod/flutter_riverpod.dart';
  25: import 'package:lib_core/lib_core.dart';
  26: 
  27: import 'package:customer_app/main.dart';
  28: 
  29: /// State for the active draft project.
  30: class DraftState {
  31:   const DraftState({
  32:     required this.project,
  33:     required this.lineItems,
  34:   });
  35: 
  36:   /// The underlying Project document (may be null if no draft exists yet).
  37:   final Project? project;
  38: 
  39:   /// Current line items in the draft. Kept in sync with Project.lineItems
  40:   /// but also serves as the source-of-truth for optimistic UI before the
  41:   /// Firestore write lands.
  42:   final List<LineItem> lineItems;
  43: 
  44:   /// True if no draft exists yet.
  45:   bool get isEmpty => project == null && lineItems.isEmpty;
  46: 
  47:   /// The draft project ID, or null if no draft.
  48:   String? get projectId => project?.projectId;
  49: 
  50:   DraftState copyWith({
  51:     Project? project,
  52:     List<LineItem>? lineItems,
  53:   }) {
  54:     return DraftState(
  55:       project: project ?? this.project,
  56:       lineItems: lineItems ?? this.lineItems,
  57:     );
  58:   }
  59: }
  60: 
  61: /// Provider for the draft controller.
  62: final draftControllerProvider =
  63:     AsyncNotifierProvider<DraftController, DraftState>(
  64:   DraftController.new,
  65: );
  66: 
  67: class DraftController extends AsyncNotifier<DraftState> {
  68:   @override
  69:   Future<DraftState> build() async {
  70:     // On build, check if there's an existing draft for this customer.
  71:     final authProvider = ref.read(authProviderInstanceProvider);
  72:     final user = authProvider.currentUser;
  73:     if (user == null) {
  74:       return const DraftState(project: null, lineItems: []);
  75:     }
  76: 
  77:     final shopId = ref.read(shopIdProviderProvider).shopId;
  78:     final firestore = FirebaseFirestore.instance;
  79: 
  80:     // Query for existing draft projects by this customer.
  81:     debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
  82:     late final QuerySnapshot<Map<String, dynamic>> query;
  83:     try {
  84:       query = await firestore
  85:           .collection('shops')
  86:           .doc(shopId)
  87:           .collection('projects')
  88:           .where('customerUid', isEqualTo: user.uid)
  89:           .where('state', isEqualTo: 'draft')
  90:           .orderBy('createdAt', descending: true)
  91:           .limit(1)
  92:           .get();
  93:       debugPrint('[DRAFT] query succeeded, docs=${query.docs.length}');
  94:     } catch (e, st) {
  95:       debugPrint('[DRAFT] query FAILED: $e');
  96:       debugPrint('[DRAFT] stack: $st');
  97:       rethrow;
  98:     }
  99: 
 100:     if (query.docs.isNotEmpty) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "createAnonymous" apps/customer_app packages/lib_core/lib | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 659ms:
apps/customer_app/lib/features/auth/consent_repo.dart:100:    // CustomerRepo.createAnonymous() produces so that Customer.fromJson()
packages/lib_core/lib/src/repositories/customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
packages/lib_core/lib/src/repositories/customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {
packages/lib_core/lib/src/repositories/customer_repo.dart:100:    _log.info('createAnonymous uid=$uid');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter test test/features/auth/dpdp_consent_test.dart' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T15:35:53.301281Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 240.3 seconds
Output:
command timed out after 240336 milliseconds

 exited 124 in 240336ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/marketing-ci.yml | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 973ms:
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
 131:           echo "::error::Marketing site build/deploy FAILED for shop: ${{ github.event.inputs.shop_id || 'sunil-trading-company' }}"
 132:           echo "Previous version remains deployed."
 133:           echo "To manually rebuild: gh workflow run ci-marketing.yml -f shop_id=sunil-trading-company"

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path tools/package-lock.json; Get-Content tools/package.json | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 686ms:
True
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/runbook/prod_catalog_seed.md,tools/src/seed_prod_catalog.ts,.github/workflows/seed-prod-catalog.yml -Pattern 'voiceNotes|voice notes|voice-note' -Context 1,2" in C:\Alok\Business Projects\Almira-Project
 succeeded in 924ms:

  docs\runbook\prod_catalog_seed.md:3:Routine operation: copy catalog collections (inventory, curatedShortlists,
> docs\runbook\prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
  docs\runbook\prod_catalog_seed.md:5:(dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.
  docs\runbook\prod_catalog_seed.md:6:
  docs\runbook\prod_catalog_seed.md:23:- Dest env is `yugma-dukaan-prod` AND that project currently has zero docs
> docs\runbook\prod_catalog_seed.md:24:  in 
`/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
  docs\runbook\prod_catalog_seed.md:25:  OR an explicit decision has been logged to overwrite existing prod docs.
  docs\runbook\prod_catalog_seed.md:26:
  docs\runbook\prod_catalog_seed.md:61:                                                / theme / current
> docs\runbook\prod_catalog_seed.md:62:                                                / voiceNotes / vn-...
  docs\runbook\prod_catalog_seed.md:63:                                                / golden_hour_photos / gh-...
  docs\runbook\prod_catalog_seed.md:64:```
  tools\src\seed_prod_catalog.ts:11://   - theme              (per-shop branding doc)
> tools\src\seed_prod_catalog.ts:12://   - voiceNotes         (METADATA only — storagePath/durationMs; no audio)
  tools\src\seed_prod_catalog.ts:13://   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
  tools\src\seed_prod_catalog.ts:14://
  tools\src\seed_prod_catalog.ts:177:
> tools\src\seed_prod_catalog.ts:178:// Fields that reference voice-note documents excluded from seeding.
> tools\src\seed_prod_catalog.ts:179:// When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
> tools\src\seed_prod_catalog.ts:180:// docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
  tools\src\seed_prod_catalog.ts:181:// references would dangle. Strip them from copied docs instead of skipping.
  tools\src\seed_prod_catalog.ts:182:const VOICE_NOTE_REF_FIELDS = new Set([
  tools\src\seed_prod_catalog.ts:247:
> tools\src\seed_prod_catalog.ts:248:// Strip voice-note reference fields from a doc before writing to prod.
> tools\src\seed_prod_catalog.ts:249:// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
  tools\src\seed_prod_catalog.ts:250:function stripVoiceNoteRefs(data: Record<string, unknown>): Record<string, 
unknown> {
  tools\src\seed_prod_catalog.ts:251:  const out: Record<string, unknown> = {};
  tools\src\seed_prod_catalog.ts:290:
> tools\src\seed_prod_catalog.ts:291:// voiceNotes excluded: docs carry attachmentType 'project'|'customer',
  tools\src\seed_prod_catalog.ts:292:// attachmentRefId, and optional transcripts — not catalog-safe for prod seeding.
  tools\src\seed_prod_catalog.ts:293:const CATALOG_COLLECTIONS: readonly string[] = [
  tools\src\seed_prod_catalog.ts:339:    }
> tools\src\seed_prod_catalog.ts:340:    // Strip voice-note reference fields before normalizing — the referenced
> tools\src\seed_prod_catalog.ts:341:    // /voiceNotes docs are not seeded, so copying their IDs would produce
> tools\src\seed_prod_catalog.ts:342:    // dangling references that break catalog/landing voice-note lookups.
  tools\src\seed_prod_catalog.ts:343:    const stripped = stripVoiceNoteRefs(data);
  tools\src\seed_prod_catalog.ts:344:    const normalized = normalizeTimestamps(stripped);
  .github\workflows\seed-prod-catalog.yml:3:#
> .github\workflows\seed-prod-catalog.yml:4:# Copies catalog collections (inventory, curatedShortlists, theme, 
voiceNotes
  .github\workflows\seed-prod-catalog.yml:5:# metadata, golden_hour_photos metadata) from a source env (dev|staging) to
  .github\workflows\seed-prod-catalog.yml:6:# yugma-dukaan-prod for a specific shopId.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"voiceNoteIds\\|greetingVoiceNoteId\\|voiceNotes\" apps packages/lib_core/lib | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 707ms:
apps/customer_app/lib/routes/router.dart:165:                    data.themeTokens.greetingVoiceNoteId.isNotEmpty,
apps/marketing_site/src/lib/fetch_shop_content.ts:9://   - shops/{shopId}/voice_notes/{greetingVoiceNoteId}
apps/marketing_site/src/lib/fetch_shop_content.ts:181:  if (theme.greetingVoiceNoteId) {
apps/marketing_site/src/lib/fetch_shop_content.ts:185:        .file(`shops/${shopId}/voice_notes/${theme.greetingVoiceNoteId}.m4a`);
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:61:              raw['greetingVoiceNoteId'] as String? ?? '';
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:225:                  'greetingVoiceNoteId': '',
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:319:              'greetingVoiceNoteId': voiceNoteId,
packages/lib_core/lib/src/models/inventory_sku.dart:130:    /// Voice note IDs (refs into the `voiceNotes` collection). Ordered —
packages/lib_core/lib/src/models/inventory_sku.dart:132:    @Default(<String>[]) List<String> voiceNoteIds,
packages/lib_core/lib/src/models/inventory_sku.dart:162:  bool get hasVoiceNote => voiceNoteIds.isNotEmpty;
packages/lib_core/lib/src/models/voice_note.dart:2:// VoiceNote — Freezed model for /shops/{shopId}/voiceNotes/{voiceNoteId}.
packages/lib_core/lib/src/repositories/voice_note_repo.dart:2:// VoiceNoteRepo — /shops/{shopId}/voiceNotes/{voiceNoteId}.
packages/lib_core/lib/src/repositories/voice_note_repo.dart:63:      .collection('voiceNotes');
packages/lib_core/lib/src/repositories/voice_note_repo.dart:87:  /// `InventorySku.voiceNoteIds` into actual VoiceNote objects.
packages/lib_core/lib/src/repositories/voice_note_repo.dart:89:  Future<List<VoiceNote>> getByIds(List<String> voiceNoteIds) async {
packages/lib_core/lib/src/repositories/voice_note_repo.dart:90:    if (voiceNoteIds.isEmpty) return const <VoiceNote>[];
packages/lib_core/lib/src/repositories/voice_note_repo.dart:91:    if (voiceNoteIds.length > 10) {
packages/lib_core/lib/src/repositories/voice_note_repo.dart:99:          .where(FieldPath.documentId, whereIn: voiceNoteIds)
packages/lib_core/lib/src/repositories/voice_note_repo.dart:109:      return voiceNoteIds
packages/lib_core/lib/src/theme/shop_theme_tokens.dart:129:    required String greetingVoiceNoteId,
packages/lib_core/lib/src/theme/shop_theme_tokens.dart:226:        greetingVoiceNoteId: 'vn_greeting_v1',
packages/lib_core/lib/src/theme/shop_theme_tokens.dart:273:      greetingVoiceNoteId: '',
packages/lib_core/lib/src/theme/shop_theme_tokens.dart:317:        greetingVoiceNoteId: 'vn_test_silence_1sec',
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:57:    required this.greetingVoiceNoteId,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:103:      greetingVoiceNoteId: tokens.greetingVoiceNoteId,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:206:  final String greetingVoiceNoteId;
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:390:      greetingVoiceNoteId: greetingVoiceNoteId,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:449:      greetingVoiceNoteId:
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:450:          t < 0.5 ? greetingVoiceNoteId : other.greetingVoiceNoteId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"golden_hour_photos\\|goldenHour\" apps packages tools functions firestore.rules | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 616ms:
apps/customer_app/lib/routes/router.dart:558:                        final goldenHourUrl = sku.fallbackPhotoUrls.isNotEmpty
apps/customer_app/lib/routes/router.dart:568:                          goldenHourPhotoUrl: goldenHourUrl,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:9:// AC #6: SKU goldenHourPhotoIds updated
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:58:          _strings.goldenHourTitle,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:95:                  _strings.goldenHourLightGuide,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:138:            _strings.goldenHourCaptureButton,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:200:                    _strings.goldenHourHeroLabel,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:212:                    _strings.goldenHourWorkingLabel,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:233:                    _strings.goldenHourRetake,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:259:                      : Text(_strings.goldenHourSave),
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:282:        type: CatalogMediaType.goldenHour,
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:290:          .collection('golden_hour_photos')
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:301:      // AC #6: append to SKU's goldenHourPhotoIds
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:308:        'goldenHourPhotoIds': FieldValue.arrayUnion([photoId]),
apps/shopkeeper_app/test/inventory_test.dart:316:      expect(sku.goldenHourPhotoIds, isEmpty);
firestore.rules:1054:      // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
firestore.rules:1058:      match /golden_hour_photos/{photoId} {
packages/lib_core/lib/src/adapters/media_store.dart:32:  /// `shops/{shopId}/golden_hour_photos/{photoId}` per SAD §5. Consumed by
packages/lib_core/lib/src/adapters/media_store.dart:34:  goldenHour,
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:13://   - goldenHourToggleLabel: "सुंदर रूप" (beautiful view) — shown when
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:25:  final String goldenHourImageUrl;
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:37:  /// AppStrings.goldenHourToggleBeautiful.
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:38:  final String goldenHourToggleLabel;
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:42:    required this.goldenHourImageUrl,
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:46:    required this.goldenHourToggleLabel,
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:61:        : widget.goldenHourImageUrl;
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:128:                          ? widget.goldenHourToggleLabel
packages/lib_core/lib/src/components/browse/shortlist_screen.dart:87:          thumbnailUrl: sku.goldenHourPhotoIds.isNotEmpty
packages/lib_core/lib/src/components/browse/sku_detail_card.dart:28:  final String goldenHourPhotoUrl;
packages/lib_core/lib/src/components/browse/sku_detail_card.dart:37:    required this.goldenHourPhotoUrl,
packages/lib_core/lib/src/components/browse/sku_detail_card.dart:52:    if (widget.goldenHourPhotoUrl.isNotEmpty) {
packages/lib_core/lib/src/components/browse/sku_detail_card.dart:53:      urls.add(widget.goldenHourPhotoUrl);
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:42:  bool get goldenHourPhotoEnabled =>
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:43:      _remoteConfig.getBool(FeatureFlags.goldenHourPhotoEnabled);
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:71:    this.goldenHourPhotoEnabled = true,
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:96:  bool goldenHourPhotoEnabled;
packages/lib_core/lib/src/feature_flags/feature_flags.dart:45:  static const String goldenHourPhotoEnabled = 'golden_hour_photo_enabled';
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:41:    FeatureFlags.goldenHourPhotoEnabled: true,
packages/lib_core/lib/src/locale/strings_base.dart:113:  String get goldenHourToggleBeautiful;
packages/lib_core/lib/src/locale/strings_base.dart:116:  String get goldenHourTitle;
packages/lib_core/lib/src/locale/strings_base.dart:119:  String get goldenHourLightGuide;
packages/lib_core/lib/src/locale/strings_base.dart:122:  String get goldenHourCaptureButton;
packages/lib_core/lib/src/locale/strings_base.dart:125:  String get goldenHourHeroLabel;
packages/lib_core/lib/src/locale/strings_base.dart:128:  String get goldenHourWorkingLabel;
packages/lib_core/lib/src/locale/strings_base.dart:131:  String get goldenHourRetake;
packages/lib_core/lib/src/locale/strings_base.dart:134:  String get goldenHourSave;
packages/lib_core/lib/src/locale/strings_en.dart:86:  String get goldenHourToggleBeautiful => 'Beautiful view';
packages/lib_core/lib/src/locale/strings_en.dart:88:  String get goldenHourTitle => 'Golden Hour Photo';
packages/lib_core/lib/src/locale/strings_en.dart:90:  String get goldenHourLightGuide => 'Sunlight should fall at an angle';
packages/lib_core/lib/src/locale/strings_en.dart:92:  String get goldenHourCaptureButton => 'Take photo';
packages/lib_core/lib/src/locale/strings_en.dart:94:  String get goldenHourHeroLabel => 'Hero photo';
packages/lib_core/lib/src/locale/strings_en.dart:96:  String get goldenHourWorkingLabel => 'Working photo';
packages/lib_core/lib/src/locale/strings_en.dart:98:  String get goldenHourRetake => 'Retake';
packages/lib_core/lib/src/locale/strings_en.dart:100:  String get goldenHourSave => 'Save';
packages/lib_core/lib/src/locale/strings_hi.dart:92:  String get goldenHourToggleBeautiful => 'सुंदर रूप';
packages/lib_core/lib/src/locale/strings_hi.dart:94:  String get goldenHourTitle => 'Golden Hour फ़ोटो';
packages/lib_core/lib/src/locale/strings_hi.dart:96:  String get goldenHourLightGuide => 'सूरज की रोशनी तिरछी पड़नी चाहिए';
packages/lib_core/lib/src/locale/strings_hi.dart:98:  String get goldenHourCaptureButton => 'फ़ोटो लीजिए';
packages/lib_core/lib/src/locale/strings_hi.dart:100:  String get goldenHourHeroLabel => 'Hero फ़ोटो';
packages/lib_core/lib/src/locale/strings_hi.dart:102:  String get goldenHourWorkingLabel => 'Working फ़ोटो';
packages/lib_core/lib/src/locale/strings_hi.dart:104:  String get goldenHourRetake => 'दुबारा लीजिए';
packages/lib_core/lib/src/locale/strings_hi.dart:106:  String get goldenHourSave => 'सहेजिए';
packages/lib_core/lib/src/models/inventory_sku.dart:121:    /// Golden Hour photo IDs (refs into the `goldenHourPhotos` sub-
packages/lib_core/lib/src/models/inventory_sku.dart:123:    @Default(<String>[]) List<String> goldenHourPhotoIds,
packages/lib_core/lib/src/models/inventory_sku.dart:157:  bool get hasGoldenHourPhoto => goldenHourPhotoIds.isNotEmpty;
packages/lib_core/lib/src/repositories/inventory_sku_repo.dart:13://   - PRD S4.5 (Golden Hour photo attach — updates goldenHourPhotoIds)
packages/lib_core/test/components/browse_test.dart:10://   6. AppStrings new keys — skuTopPickBadge, skuNegotiableLabel, goldenHourToggleBeautiful
packages/lib_core/test/components/browse_test.dart:57:  List<String> goldenHourPhotoIds = const [],
packages/lib_core/test/components/browse_test.dart:75:    goldenHourPhotoIds: goldenHourPhotoIds,
packages/lib_core/test/components/browse_test.dart:374:              goldenHourImageUrl: 'https://example.com/golden.jpg',
packages/lib_core/test/components/browse_test.dart:377:              goldenHourToggleLabel: 'Beautiful view',
packages/lib_core/test/components/browse_test.dart:392:              goldenHourImageUrl: 'https://example.com/golden.jpg',
packages/lib_core/test/components/browse_test.dart:395:              goldenHourToggleLabel: 'Beautiful view',
packages/lib_core/test/components/browse_test.dart:410:              goldenHourImageUrl: 'https://example.com/golden.jpg',
packages/lib_core/test/components/browse_test.dart:413:              goldenHourToggleLabel: 'Beautiful view',
packages/lib_core/test/components/browse_test.dart:440:            goldenHourPhotoUrl: '',
packages/lib_core/test/components/browse_test.dart:457:            goldenHourPhotoUrl: '',
packages/lib_core/test/components/browse_test.dart:475:            goldenHourPhotoUrl: '',
packages/lib_core/test/components/browse_test.dart:490:            goldenHourPhotoUrl: '',
packages/lib_core/test/components/browse_test.dart:504:            goldenHourPhotoUrl: '',
packages/lib_core/test/components/browse_test.dart:525:            goldenHourPhotoUrl: '',
packages/lib_core/test/components/browse_test.dart:552:      expect(hi.goldenHourToggleBeautiful, equals('सुंदर रूप'));
packages/lib_core/test/components/browse_test.dart:559:      expect(en.goldenHourToggleBeautiful, equals('Beautiful view'));
packages/lib_core/test/components/browse_test.dart:666:        hi.goldenHourToggleBeautiful,
packages/lib_core/test/components/browse_test.dart:697:        en.goldenHourToggleBeautiful,
packages/lib_core/test/locale/strings_test.dart:51:    'goldenHourToggleBeautiful': s.goldenHourToggleBeautiful,
packages/lib_core/test/models/sprint3_models_test.dart:200:        goldenHourPhotoIds: const <String>['ghp_01'],
tools/src/cross_tenant_integrity.test.ts:244:        .collection('golden_hour_photos')
tools/src/cross_tenant_integrity.test.ts:342:// golden_hour_photos all use isSignedIn() and are intentionally public.
tools/src/cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
tools/src/cross_tenant_integrity.test.ts:367:  'golden_hour_photos',
tools/src/seed_flagship.ts:258:        goldenHourPhotoIds: [],
tools/src/seed_prod_catalog.ts:13://   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
tools/src/seed_prod_catalog.ts:297:  'golden_hour_photos',
tools/src/seed_synthetic_shop_0.ts:279:  // 14. /shops/{shopId}/golden_hour_photos/{photoId}
tools/src/seed_synthetic_shop_0.ts:280:  batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
from pathlib import Path
s=Path('apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart').read_text(encoding='utf-8')
print(s[s.index('const String kDpdpConsentNoticeText'):s.index(\"''';\", s.index('const String kDpdpConsentNoticeText'))+4])
'@ | python -" in C:\Alok\Business Projects\Almira-Project
2026-05-07T15:36:47.305551Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.1 seconds
Output:
Traceback (most recent call last):
  File "<stdin>", line 3, in <module>
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\encodings\cp1252.py", line 19, in encode
    return codecs.charmap_encode(input,self.errors,encoding_table)[0]
           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
UnicodeEncodeError: 'charmap' codec can't encode characters in position 43-45: character maps to <undefined>

 exited 1 in 1119ms:
Traceback (most recent call last):
  File "<stdin>", line 3, in <module>
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\encodings\cp1252.py", line 19, in encode
    return codecs.charmap_encode(input,self.errors,encoding_table)[0]
           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
UnicodeEncodeError: 'charmap' codec can't encode characters in position 43-45: character maps to <undefined>

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path firestore.rules -Pattern 'system' -Context 2,5 | Select-Object -First 60" in C:\Alok\Business Projects\Almira-Project
 succeeded in 640ms:

  firestore.rules:141:    // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
  firestore.rules:142:    // Never issued to shop-level operators (bhaiya/beta/munshi).
> firestore.rules:143:    // Required for cross-shop audit reads at /system/*.
  firestore.rules:144:    //
  firestore.rules:145:    // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
  firestore.rules:146:    // Phase 5B's callerShopId — `request.auth.token.yugmaAdmin` THROWS on
  firestore.rules:147:    // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
  firestore.rules:148:    // short-circuit on the new project-revert audit read rule and on the
> firestore.rules:149:    // pre-existing /system/audit_results read rules. Defensive Map.get()
  firestore.rules:150:    // returns false safely for tokens without the claim. No behavior change
  firestore.rules:151:    // for admins (their claim still resolves to true).
  firestore.rules:152:    function isYugmaAdmin() {
  firestore.rules:153:      return isSignedIn()
  firestore.rules:154:          && request.auth.token.get('yugmaAdmin', false) == true;
  firestore.rules:419:      // Core commerce collection: project lifecycle from draft to closed.
  firestore.rules:420:      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
> firestore.rules:421:      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
  firestore.rules:422:      // classes + CI import audit. At the rule layer we enforce:
  firestore.rules:423:      //   1. Identity: who is writing (customer vs operator)
  firestore.rules:424:      //   2. State machine: which transitions are valid for each role
  firestore.rules:425:      //   3. shopId scoping + lifecycle freeze
  firestore.rules:426:      // ---------------------------------------------------------------------
  firestore.rules:447:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
  firestore.rules:448:        //      upiTransactionId cannot be pre-set at create — they belong to
> firestore.rules:449:        //      operator-update or system-patch flows. (Phase 7c additionally
  firestore.rules:450:        //      locked lastMessagePreview/lastMessageAt out of operator
  firestore.rules:451:        //      *update* — they are now writable only via the Admin SDK CF.)
  firestore.rules:452:        //   3. amountReceivedByShop IS allowed at create but constrained to
  firestore.rules:453:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
  firestore.rules:454:        //      non-zero value at create is money-state pre-pollution and is
  firestore.rules:631:                        //
  firestore.rules:632:                        // Phase 7c: lastMessagePreview / lastMessageAt are NO LONGER
> firestore.rules:633:                        // in this allowlist. Those fields are system-owned and
  firestore.rules:634:                        // written exclusively by the updateMessagePreview Cloud
  firestore.rules:635:                        // Function via the Admin SDK (Phase 7a). The
  firestore.rules:636:                        // shopkeeper_chat_screen.dart client write was removed
  firestore.rules:637:                        // in Phase 7b.
  firestore.rules:638:                        //
  firestore.rules:672:                           //   - paidAt / committedAt / deliveredAt / closedAt
  firestore.rules:673:                           //     all == null
> firestore.rules:674:                           // The audit row at /shops/{shopId}/system/
  firestore.rules:675:                           // project_reverts/history/{auditId} is best-effort
  firestore.rules:676:                           // (see that rule); rules cannot force its creation.
  firestore.rules:677:                           (request.resource.data.state == 'draft'
  firestore.rules:678:                            && resource.data.state in [
  firestore.rules:679:                                 'negotiating', 'committed', 'paid',
  firestore.rules:722:                              // Phase 7c: lastMessagePreview / lastMessageAt
  firestore.rules:723:                              // REMOVED from the operator allowlist. Those
> firestore.rules:724:                              // fields are now system-owned and written
  firestore.rules:725:                              // exclusively by the updateMessagePreview
  firestore.rules:726:                              // Cloud Function via the Admin SDK (which
  firestore.rules:727:                              // bypasses rules). PR 7a added the CF; PR 7b
  firestore.rules:728:                              // removed the last client-side write in
  firestore.rules:729:                              // shopkeeper_chat_screen.dart; this
  firestore.rules:1087:
  firestore.rules:1088:      // ---------------------------------------------------------------------
> firestore.rules:1089:      // /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
  firestore.rules:1090:      //
  firestore.rules:1091:      // Append-only audit trail for operator revert events. Written
  firestore.rules:1092:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
  firestore.rules:1093:      // transaction as the project state change.
  firestore.rules:1094:      //
  firestore.rules:1104:      // ---------------------------------------------------------------------
  firestore.rules:1105:
> firestore.rules:1106:      match /system/project_reverts {
  firestore.rules:1107:        allow read, write: if false;
  firestore.rules:1108:
  firestore.rules:1109:        match /history/{auditId} {
  firestore.rules:1110:          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  firestore.rules:1111:          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
  firestore.rules:1135:
  firestore.rules:1136:    // -------------------------------------------------------------------------
> firestore.rules:1137:    // /system/{docId} — Audit trail and system state (SEC006 fix)
  firestore.rules:1138:    // Written exclusively by Cloud Functions via Admin SDK.
  firestore.rules:1139:    // Readable by bhaiya for operational visibility (admin dashboard).
  firestore.rules:1140:    // -------------------------------------------------------------------------
  firestore.rules:1141:
> firestore.rules:1142:    match /system/{docId} {
  firestore.rules:1143:      allow read: if isYugmaAdmin();
  firestore.rules:1144:      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
  firestore.rules:1145:
  firestore.rules:1146:      match /{subcollection=**} {
  firestore.rules:1147:        allow read: if isYugmaAdmin();



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand breach_notifier.test.ts firestore_backup.test.ts multi_tenant_audit.test.ts join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 4580ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand breach_notifier.test.ts firestore_backup.test.ts multi_tenant_audit.test.ts join_decision_circle.test.ts

PASS test/breach_notifier.test.ts
PASS test/join_decision_circle.test.ts
PASS test/multi_tenant_audit.test.ts
PASS test/firestore_backup.test.ts

Test Suites: 4 passed, 4 total
Tests:       26 passed, 26 total
Snapshots:   0 total
Time:        2.065 s
Ran all test suites matching /breach_notifier.test.ts|firestore_backup.test.ts|multi_tenant_audit.test.ts|join_decision_circle.test.ts/i.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/deploy-production.yml | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 580ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/generate_devanagari_subset.sh tools/generate_latin_subset.sh tools/download_full_fonts.sh | Select-Object -First 400' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1130ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/generate_latin_subset.sh | Select-Object -Skip 130 -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 585ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart; for($i=160;$i -le 260;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 811ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"firestoreWritesBlocked\\|killSwitchActive\\|cloudinaryUploadsBlocked\\|otpAtCommitEnabled\" apps packages functions firestore.rules | Select-Object -First 160" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2213ms:
apps/customer_app/lib/features/project/commit_controller.dart:9://   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
apps/customer_app/lib/features/project/commit_controller.dart:128:    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
apps/customer_app/lib/features/project/commit_controller.dart:129:    // For Walking Skeleton, otpAtCommitEnabled defaults to true via
functions/src/kill_switch.ts:89:///       - killSwitchActive → true
functions/src/kill_switch.ts:90:///       - cloudinaryUploadsBlocked → true
functions/src/kill_switch.ts:91:///       - firestoreWritesBlocked → true
functions/src/kill_switch.ts:92:///       - otpAtCommitEnabled → false
functions/src/kill_switch.ts:250:          killSwitchActive: true,
functions/src/kill_switch.ts:251:          cloudinaryUploadsBlocked: true,
functions/src/kill_switch.ts:252:          firestoreWritesBlocked: true,
functions/src/kill_switch.ts:253:          otpAtCommitEnabled: false,
functions/src/media_cost_monitor.ts:9://     - At 100%: flip cloudinaryUploadsBlocked = true in featureFlags/runtime
functions/src/media_cost_monitor.ts:13://     - At 100%: flip cloudinaryUploadsBlocked = true in featureFlags/runtime
functions/src/media_cost_monitor.ts:139:    // Flip cloudinaryUploadsBlocked for shops at 100%.
functions/src/media_cost_monitor.ts:158:              cloudinaryUploadsBlocked: true,
functions/src/multi_tenant_audit.ts:206:      // Flip firestoreWritesBlocked on every active shop so writes stop while
functions/src/multi_tenant_audit.ts:238:/// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
functions/src/multi_tenant_audit.ts:261:          killSwitchActive: true,
functions/src/multi_tenant_audit.ts:262:          firestoreWritesBlocked: true,
functions/src/phone_auth_quota_monitor.ts:13://   95% of 10k/mo: also flip otpAtCommitEnabled → false for that shop only.
functions/src/phone_auth_quota_monitor.ts:106:        otpAtCommitEnabled: false,
functions/test/kill_switch.test.ts:273:        killSwitchActive: true,
functions/test/kill_switch.test.ts:274:        cloudinaryUploadsBlocked: true,
functions/test/kill_switch.test.ts:275:        firestoreWritesBlocked: true,
functions/test/kill_switch.test.ts:276:        otpAtCommitEnabled: false,
functions/test/multi_tenant_audit.test.ts:262:          killSwitchActive: true,
functions/test/multi_tenant_audit.test.ts:263:          firestoreWritesBlocked: true,
functions/test/phone_auth_quota_monitor.test.ts:223:        otpAtCommitEnabled: false,
functions/test/phone_auth_quota_monitor.test.ts:254:      expect.objectContaining({ otpAtCommitEnabled: false }),
functions/test/phone_auth_quota_monitor.test.ts:257:    // shop-a gets only msg91 (no otpAtCommitEnabled key)
functions/test/phone_auth_quota_monitor.test.ts:260:      expect.not.objectContaining({ otpAtCommitEnabled: false }),
packages/lib_core/README.md:82:- **Firestore `onSnapshot`** (`kill_switch_listener.dart`) — real-time billable kill-switch flags at `/shops/{shopId}/featureFlags/runtime`: `killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`.
packages/lib_core/lib/src/adapters/comms_channel.dart:109:  killSwitchActive,
packages/lib_core/lib/src/adapters/comms_channel.dart:179:  ///   - [CommsChannelErrorCode.killSwitchActive]
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:105:        CommsChannelErrorCode.killSwitchActive,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:177:        CommsChannelErrorCode.killSwitchActive,
packages/lib_core/lib/src/adapters/media_store.dart:123:  killSwitchActive,
packages/lib_core/lib/src/adapters/media_store.dart:182:  ///   - [MediaStoreErrorCode.killSwitchActive] — `cloudinary_uploads_blocked` is true
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:83:        MediaStoreErrorCode.killSwitchActive,
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:36:  bool get otpAtCommitEnabled =>
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:37:      _remoteConfig.getBool(FeatureFlags.otpAtCommitEnabled);
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:48:  bool get killSwitchActive =>
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:49:      _remoteConfig.getBool(FeatureFlags.killSwitchActive);
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:50:  bool get cloudinaryUploadsBlocked =>
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:51:      _remoteConfig.getBool(FeatureFlags.cloudinaryUploadsBlocked);
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:52:  bool get firestoreWritesBlocked =>
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:53:      _remoteConfig.getBool(FeatureFlags.firestoreWritesBlocked);
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:68:    this.otpAtCommitEnabled = true,
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:73:    this.killSwitchActive = false,
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:74:    this.cloudinaryUploadsBlocked = false,
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:75:    this.firestoreWritesBlocked = false,
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:90:  bool otpAtCommitEnabled;
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:100:  bool killSwitchActive;
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:102:  bool cloudinaryUploadsBlocked;
packages/lib_core/lib/src/feature_flags/feature_flag_service.dart:104:  bool firestoreWritesBlocked;
packages/lib_core/lib/src/feature_flags/feature_flags.dart:35:  static const String otpAtCommitEnabled = 'otp_at_commit_enabled';
packages/lib_core/lib/src/feature_flags/feature_flags.dart:57:  static const String killSwitchActive = 'kill_switch_active';
packages/lib_core/lib/src/feature_flags/feature_flags.dart:59:  static const String cloudinaryUploadsBlocked = 'cloudinary_uploads_blocked';
packages/lib_core/lib/src/feature_flags/feature_flags.dart:60:  static const String firestoreWritesBlocked = 'firestore_writes_blocked';
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:136:  bool get isKillSwitchActive => _current.killSwitchActive;
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:139:  /// Returns true if the master kill-switch is on OR `cloudinaryUploadsBlocked`
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:142:      _current.killSwitchActive || _current.cloudinaryUploadsBlocked;
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:147:      _current.killSwitchActive || _current.firestoreWritesBlocked;
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:162:  bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:204:              'killSwitch=${_current.killSwitchActive} '
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:205:              'cloudinary=${_current.cloudinaryUploadsBlocked} '
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:206:              'firestore=${_current.firestoreWritesBlocked}',
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:38:    FeatureFlags.otpAtCommitEnabled: true,
packages/lib_core/lib/src/feature_flags/runtime_feature_flags.dart:43:    @Default(false) bool killSwitchActive,
packages/lib_core/lib/src/feature_flags/runtime_feature_flags.dart:47:    @Default(false) bool cloudinaryUploadsBlocked,
packages/lib_core/lib/src/feature_flags/runtime_feature_flags.dart:51:    @Default(false) bool firestoreWritesBlocked,
packages/lib_core/lib/src/feature_flags/runtime_feature_flags.dart:73:    @Default(true) bool otpAtCommitEnabled,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:181:              CommsChannelErrorCode.killSwitchActive,
packages/lib_core/test/adapters/media_store_default_test.dart:119:        'throws MediaStoreErrorCode.killSwitchActive when kill-switch probe returns true',
packages/lib_core/test/adapters/media_store_default_test.dart:137:                MediaStoreErrorCode.killSwitchActive,
packages/lib_core/test/adapters/media_store_default_test.dart:165:            expect(e.code, MediaStoreErrorCode.killSwitchActive);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:9://   - Master killSwitchActive implies all sub-kills (cloudinary, firestore)
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:76:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:99:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:111:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:148:          'killSwitchActive': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:149:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:150:          'firestoreWritesBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:154:          'otpAtCommitEnabled': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:172:            .set(<String, dynamic>{'cloudinaryUploadsBlocked': true});
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:190:      test('flipping cloudinaryUploadsBlocked in Firestore updates current',
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:194:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:203:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:215:      test('master killSwitchActive implies cloudinary AND firestore blocked',
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:219:          'killSwitchActive': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:220:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:221:          'firestoreWritesBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:245:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:255:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:260:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:261:          'firestoreWritesBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:269:        expect(emitted.last.firestoreWritesBlocked, isTrue);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:270:        expect(emitted.last.cloudinaryUploadsBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:277:          'cloudinaryUploadsBlocked': false,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:291:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:308:      test('doc with only cloudinaryUploadsBlocked set — others use defaults',
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:311:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:342:          'cloudinaryUploadsBlocked': true,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:356:          'cloudinaryUploadsBlocked': false,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/multi_tenant_audit.test.ts | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 360' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1504ms:
   1: // =============================================================================
   2: // multi_tenant_audit.test.ts â€” A11 alert paging + auto kill-switch.
   3: //
   4: // Coverage (drift Â§15.3.I, prod-readiness Phase A gate A11):
   5: //   1. Clean audit (zero violations): no breach alert, no kill-switch flip.
   6: //   2. Violations > 0 but â‰¤10: sendBreachAlert called once with violations
   7: //      + affected shopIds; NO kill-switch flip.
   8: //   3. Violations > 10: sendBreachAlert called AND kill-switch flipped on
   9: //      every active shop with the multi-tenant-audit attribution UID.
  10: //   4. sendBreachAlert throws: error logged, sweep still completes audit row
  11: //      write (paging is best-effort).
  12: //   5. Schedule + region + retryCount config invariants preserved.
  13: // =============================================================================
  14: 
  15: /* eslint-disable @typescript-eslint/no-explicit-any */
  16: 
  17: // â”€â”€ Capture the onSchedule handler + config â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  18: let capturedHandler: (() => Promise<void>) | null = null;
  19: let capturedConfig: any = null;
  20: 
  21: jest.mock('firebase-functions/v2/scheduler', () => ({
  22:   onSchedule: jest.fn((config: any, handler: any) => {
  23:     capturedConfig = config;
  24:     capturedHandler = handler;
  25:     return handler;
  26:   }),
  27: }));
  28: 
  29: // â”€â”€ Mock logger â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  30: const mockLoggerInfo = jest.fn();
  31: const mockLoggerWarn = jest.fn();
  32: const mockLoggerError = jest.fn();
  33: 
  34: jest.mock('firebase-functions/v2', () => ({
  35:   logger: {
  36:     info: mockLoggerInfo,
  37:     warn: mockLoggerWarn,
  38:     error: mockLoggerError,
  39:   },
  40: }));
  41: 
  42: // â”€â”€ Mock breach_notifier â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  43: const mockSendBreachAlert = jest.fn();
  44: jest.mock('../src/lib/breach_notifier', () => ({
  45:   sendBreachAlert: (...args: any[]) => mockSendBreachAlert(...args),
  46: }));
  47: 
  48: // â”€â”€ Mock firebase-admin â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  49: //
  50: // The audit walks: db.collection('shops').get() â†’ for each shop, multiple
  51: // db.collection('shops').doc(shopId).collection(subcol).limit(100).get()
  52: // reads + db.collection('shops').doc('shop_0').get() (sentinel check).
  53: // Then writes summary at /system/audit_results/{date}/summary.
  54: // Plus the new A11 paths: shopDocRef.collection('featureFlags').doc('runtime')
  55: // for kill-switch writes.
  56: //
  57: // Test setup configures `subcollectionViolations` as a map: per (shopId,
  58: // subcol) it returns docs with `data.shopId` set to a wrong value to
  59: // generate violations. Default: clean.
  60: //
  61: // `mockShopsList` defines which shop docs the audit iterates over.
  62: type SubcolKey = string; // `${shopId}::${subcol}`
  63: const subcollectionViolations = new Map<SubcolKey, Array<{ id: string; shopId: any }>>();
  64: let mockShopsList: string[] = [];
  65: const killSwitchBatchSet = jest.fn();
  66: const killSwitchBatchCommit = jest.fn(async () => undefined);
  67: const summaryDocSet = jest.fn(async () => undefined);
  68: 
  69: const mockFirestore = jest.fn(() => {
  70:   const buildShopDoc = (shopId: string) => {
  71:     const shopRef: any = {
  72:       _shopId: shopId,
  73:       collection: (sub: string) => {
  74:         if (sub === 'featureFlags') {
  75:           return {
  76:             doc: (_id: string) => ({ _flagsRef: true, _shopId: shopId }),
  77:           };
  78:         }
  79:         // Subcollection read for shopId mismatch audit.
  80:         return {
  81:           limit: (_n: number) => ({
  82:             get: async () => {
  83:               const key: SubcolKey = `${shopId}::${sub}`;
  84:               const docs = (subcollectionViolations.get(key) ?? []).map((d) => ({
  85:                 id: d.id,
  86:                 data: () => ({ shopId: d.shopId }),
  87:               }));
  88:               return { docs, size: docs.length, empty: docs.length === 0 };
  89:             },
  90:           }),
  91:         };
  92:       },
  93:       get: async () => {
  94:         // Used for shop_0 sentinel check.
  95:         if (shopId === 'shop_0') {
  96:           return {
  97:             exists: true,
  98:             data: () => ({ shopId: 'shop_0', synthetic: true }),
  99:           };
 100:         }
 101:         return { exists: false, data: () => ({}) };
 102:       },
 103:       // For batch.set on the flags ref the batch does its own thing; this
 104:       // ref doesn't need methods beyond what's used above.
 105:     };
 106:     return shopRef;
 107:   };
 108: 
 109:   return {
 110:     collection: (name: string) => {
 111:       if (name === 'shops') {
 112:         return {
 113:           get: async () => ({
 114:             empty: mockShopsList.length === 0,
 115:             size: mockShopsList.length,
 116:             docs: mockShopsList.map((shopId) => ({
 117:               id: shopId,
 118:               ref: buildShopDoc(shopId),
 119:               data: () => ({}),
 120:             })),
 121:           }),
 122:           doc: (shopId: string) => buildShopDoc(shopId),
 123:         };
 124:       }
 125:       if (name === 'system') {
 126:         return {
 127:           doc: (_id: string) => ({
 128:             collection: (_sub: string) => ({
 129:               doc: (_did: string) => ({
 130:                 set: summaryDocSet,
 131:               }),
 132:             }),
 133:           }),
 134:         };
 135:       }
 136:       return {};
 137:     },
 138:     batch: () => ({
 139:       set: killSwitchBatchSet,
 140:       commit: killSwitchBatchCommit,
 141:     }),
 142:   };
 143: });
 144: (mockFirestore as any).FieldValue = {
 145:   serverTimestamp: () => '__server_timestamp__',
 146: };
 147: (mockFirestore as any).Timestamp = {
 148:   fromDate: (d: Date) => ({ _ts: d.getTime() }),
 149:   fromMillis: (m: number) => ({ _ts: m }),
 150: };
 151: 
 152: jest.mock('firebase-admin', () => ({
 153:   apps: [{ name: '[DEFAULT]' }],
 154:   initializeApp: jest.fn(),
 155:   firestore: mockFirestore,
 156: }));
 157: 
 158: // â”€â”€ Import the function under test AFTER mocks are registered â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
 159: import '../src/multi_tenant_audit';
 160: 
 161: // â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
 162: 
 163: function seedClean(shopIds: string[]): void {
 164:   mockShopsList = shopIds;
 165:   subcollectionViolations.clear();
 166: }
 167: 
 168: function seedShopIdMismatchOnLedger(
 169:   shopId: string,
 170:   count: number,
 171: ): void {
 172:   const docs = Array.from({ length: count }, (_, i) => ({
 173:     id: `udh-bad-${i}`,
 174:     shopId: 'wrong-shop-id', // mismatched on purpose
 175:   }));
 176:   subcollectionViolations.set(`${shopId}::udhaarLedger`, docs);
 177: }
 178: 
 179: beforeEach(() => {
 180:   jest.clearAllMocks();
 181:   mockShopsList = [];
 182:   subcollectionViolations.clear();
 183:   mockSendBreachAlert.mockResolvedValue({
 184:     tokensSent: 0,
 185:     tokensFailed: 0,
 186:     alertDocId: 'alert_test_id',
 187:   });
 188: });
 189: 
 190: // â”€â”€ Tests â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
 191: 
 192: describe('multiTenantAudit â€” onSchedule config invariants', () => {
 193:   test('schedule + region + retryCount + timezone match project invariants', () => {
 194:     expect(capturedConfig).toEqual(
 195:       expect.objectContaining({
 196:         schedule: '0 3 * * 0',
 197:         timeZone: 'Asia/Kolkata',
 198:         region: 'asia-south1',
 199:         retryCount: 0,
 200:       }),
 201:     );
 202:   });
 203: });
 204: 
 205: describe('multiTenantAudit â€” A11 paging behaviour', () => {
 206:   test('clean audit (zero violations) â†’ no breach alert, no kill-switch flip', async () => {
 207:     seedClean(['shop_0', 'shop_1']);
 208: 
 209:     await capturedHandler!();
 210: 
 211:     expect(mockSendBreachAlert).not.toHaveBeenCalled();
 212:     expect(killSwitchBatchSet).not.toHaveBeenCalled();
 213:     expect(killSwitchBatchCommit).not.toHaveBeenCalled();
 214:   });
 215: 
 216:   test('violations > 0 but â‰¤ threshold â†’ breach alert, no kill-switch flip', async () => {
 217:     seedClean(['shop_0', 'shop_1']);
 218:     // 3 mismatched docs in shop_1's udhaar ledger â€” all flagged but well
 219:     // under the 10-violation kill-switch threshold.
 220:     seedShopIdMismatchOnLedger('shop_1', 3);
 221: 
 222:     await capturedHandler!();
 223: 
 224:     expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);
 225:     const [violationsArg, shopIdsArg] = mockSendBreachAlert.mock.calls[0] as any[];
 226:     expect(violationsArg).toHaveLength(3);
 227:     expect(violationsArg[0]).toEqual(
 228:       expect.objectContaining({
 229:         shopId: 'shop_1',
 230:         type: 'shopId_mismatch',
 231:         subcollection: 'udhaarLedger',
 232:       }),
 233:     );
 234:     expect(shopIdsArg).toEqual(['shop_1']); // only the affected shop
 235: 
 236:     // Below threshold â€” no kill-switch flip.
 237:     expect(killSwitchBatchSet).not.toHaveBeenCalled();
 238:     expect(killSwitchBatchCommit).not.toHaveBeenCalled();
 239:   });
 240: 
 241:   test('violations > threshold â†’ breach alert AND kill-switch flipped on every active shop', async () => {
 242:     seedClean(['shop_0', 'shop_1', 'shop_2']);
 243:     // 11 mismatched docs â€” one over the threshold of 10 â†’ systemic breach.
 244:     seedShopIdMismatchOnLedger('shop_1', 11);
 245: 
 246:     await capturedHandler!();
 247: 
 248:     // Breach alert dispatched.
 249:     expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);
 250: 
 251:     // Kill-switch flipped on EVERY active shop (3 shops in this test).
 252:     expect(killSwitchBatchSet).toHaveBeenCalledTimes(3);
 253:     expect(killSwitchBatchCommit).toHaveBeenCalledTimes(1);
 254: 
 255:     // Each batch.set call writes the kill-switch flag shape with the
 256:     // multi-tenant-audit attribution UID.
 257:     for (const call of killSwitchBatchSet.mock.calls) {
 258:       const [ref, payload, opts] = call as any[];
 259:       expect(ref._flagsRef).toBe(true);
 260:       expect(payload).toEqual(
 261:         expect.objectContaining({
 262:           killSwitchActive: true,
 263:           firestoreWritesBlocked: true,
 264:           updatedByUid: 'system_multi_tenant_audit',
 265:         }),
 266:       );
 267:       expect(opts).toEqual({ merge: true });
 268:     }
 269: 
 270:     // Error log captures the auto-flip event.
 271:     expect(mockLoggerError).toHaveBeenCalledWith(
 272:       'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
 273:       expect.objectContaining({
 274:         violationCount: 11,
 275:         threshold: 10,
 276:         shopsFrozen: 3,
 277:       }),
 278:     );
 279:   });
 280: 
 281:   test('breach alert dispatch failure is logged and does not crash sweep', async () => {
 282:     seedClean(['shop_0', 'shop_1']);
 283:     seedShopIdMismatchOnLedger('shop_1', 2);
 284: 
 285:     mockSendBreachAlert.mockRejectedValueOnce(
 286:       new Error('FCM service unavailable'),
 287:     );
 288: 
 289:     // Handler MUST NOT throw â€” paging is best-effort.
 290:     await expect(capturedHandler!()).resolves.toBeUndefined();
 291: 
 292:     expect(mockLoggerError).toHaveBeenCalledWith(
 293:       'multiTenantAudit: breach alert dispatch failed',
 294:       expect.objectContaining({
 295:         error: expect.stringContaining('FCM service unavailable'),
 296:       }),
 297:     );
 298:   });
 299: 
 300:   test('summary doc still written when violations are present (existing invariant preserved)', async () => {
 301:     seedClean(['shop_0', 'shop_1']);
 302:     seedShopIdMismatchOnLedger('shop_1', 2);
 303: 
 304:     await capturedHandler!();
 305: 
 306:     expect(summaryDocSet).toHaveBeenCalledTimes(1);
 307:     const [summaryPayload] = summaryDocSet.mock.calls[0] as any[];
 308:     expect(summaryPayload).toEqual(
 309:       expect.objectContaining({
 310:         shopsAudited: 2,
 311:         violationCount: 2,
 312:         executedByUid: 'system_multi_tenant_audit',
 313:       }),
 314:     );
 315:   });
 316: });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git diff --name-only 1b92e3b52a6eecc6a7c60bee650ccaba2378497c | Select-String 'pubspec.lock|package-lock'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1964ms:

apps/marketing_site/package-lock.json


warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/customer_app/pubspec.lock | Select-String -Pattern '"'^  crypto:'"' -Context 0,2; git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/shopkeeper_app/pubspec.lock | Select-String -Pattern '"'^  url_launcher:'"' -Context 0,2" in C:\Alok\Business Projects\Almira-Project
2026-05-07T15:38:53.439122Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.8 seconds
Output:
fatal: path 'apps/customer_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'
fatal: path 'apps/shopkeeper_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'

 exited 1 in 1769ms:
fatal: path 'apps/customer_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'
fatal: path 'apps/shopkeeper_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/main.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 765ms:
   1: // =============================================================================
   2: // customer_app/main.dart â€” entrypoint for the customer app.
   3: //
   4: // Bootstrap sequence (order is load-bearing â€” do not reorder):
   5: //   1. Flutter bindings
   6: //   2. Firebase + App Check                           (FirebaseClient.initialize)
   7: //   3. Remote Config (fetch + activate with defaults) (RemoteConfigLoader)
   8: //   4. ShopId resolved from deep link / prefs / fallback (TenantResolver)
   9: //   5. AuthProvider resolved from Remote Config flag  (AuthProviderFactory)
  10: //      â€” shopId passed in so AuthProviderFirebase can tag per-shop SMS quota
  11: //   6. Observability (Crashlytics + Analytics + Performance, runZonedGuarded)
  12: //   6.1 Per-shop Crashlytics key + Analytics property (WS6)
  13: //   7. runApp inside the same runZonedGuarded block
  14: //   7.5 Start re-bind stream listener (WS1.5)
  15: //
  16: // See SAD Â§4 Flow 1 (first-time customer) for the user-facing behavior this
  17: // bootstrap enables.
  18: // =============================================================================
  19: 
  20: import 'dart:async';
  21: 
  22: import 'package:firebase_auth/firebase_auth.dart' as fb;
  23: import 'package:flutter/foundation.dart';
  24: import 'package:flutter/material.dart';
  25: import 'package:flutter_riverpod/flutter_riverpod.dart';
  26: import 'package:lib_core/lib_core.dart';
  27: import 'package:logging/logging.dart';
  28: 
  29: import 'app.dart';
  30: // Generated by `flutterfire configure`. Commit to git â€” it points to the
  31: // dev Firebase project by default. Staging/prod bundles override at build time.
  32: import 'firebase_options.dart';
  33: 
  34: final _log = Logger('main');
  35: 
  36: Future<void> main() async {
  37:   // Configure logging before anything else so bootstrap errors are visible.
  38:   _configureLogging();
  39: 
  40:   // Everything runs inside runZonedGuarded so bindings + runApp share the
  41:   // same zone (Flutter requirement since 3.24). Any async errors are caught
  42:   // by Observability's PlatformDispatcher hook.
  43:   await runZonedGuarded<Future<void>>(
  44:     () async {
  45:       // Step 1 â€” Flutter bindings (MUST be in same zone as runApp)
  46:       WidgetsFlutterBinding.ensureInitialized();
  47:       // Step 2 â€” Firebase + App Check
  48:       await FirebaseClient.initialize(
  49:         options: DefaultFirebaseOptions.currentPlatform,
  50:       );
  51: 
  52:       // Step 3 â€” Remote Config
  53:       final remoteConfig = await RemoteConfigLoader.initialize();
  54: 
  55:       // Step 4 â€” ShopId resolution (WS1): deep link â†’ prefs â†’ flagship fallback.
  56:       // Moved before AuthProvider so the shopId can be passed into the auth
  57:       // adapter for per-shop SMS quota tracking (WS6.2).
  58:       final shopId = await TenantResolver.resolveShopId();
  59:       _log.info('Resolved shopId=$shopId');
  60: 
  61:       // Step 5 â€” AuthProvider resolution
  62:       final authProvider = AuthProviderFactory.build(
  63:         remoteConfig: remoteConfig,
  64:         firebaseAuth: fb.FirebaseAuth.instance,
  65:         shopId: shopId,
  66:       );
  67: 
  68:       // Step 6 â€” Observability
  69:       await Observability.initialize();
  70: 
  71:       // Step 6.1 â€” WS6: tag crash reports + analytics session with the
  72:       // resolved shopId so shop #2 incidents can be isolated in the dashboard.
  73:       await Observability.crashlytics.setCustomKey('shopId', shopId);
  74:       await Observability.analytics
  75:           .setUserProperty(name: 'shopId', value: shopId);
  76: 
  77:       // Step 6.5 â€” PRD I6.3: verify persisted session from refresh token.
  78:       await SessionBootstrap.verifyPersistedUser(
  79:         authProvider: authProvider,
  80:         analytics: Observability.analytics,
  81:         crashlytics: Observability.crashlytics,
  82:       );
  83: 
  84:       // Step 7 â€” Run the app inside a ProviderScope with the resolved
  85:       // shopId + authProvider overridden.
  86:       runApp(
  87:         ProviderScope(
  88:           overrides: [
  89:             shopIdProviderProvider.overrideWithValue(
  90:               ShopIdProvider(shopId),
  91:             ),
  92:             authProviderInstanceProvider.overrideWithValue(authProvider),
  93:           ],
  94:           child: const CustomerApp(),
  95:         ),
  96:       );
  97: 
  98:       // Step 7.5 â€” WS1.5: listen for deep-link re-bind while app is running.
  99:       // Dialog is deferred to a follow-up story; for now log + persist only.
 100:       TenantResolver.uriLinkStream.listen((uri) {
 101:         final newShopId = TenantResolver.parseTenantSlug(uri);
 102:         if (newShopId != null && newShopId != shopId) {
 103:           _log.info('shop re-bind requested: $newShopId (current=$shopId)');
 104:           unawaited(TenantResolver.persistShopId(newShopId));
 105:         }
 106:       });
 107:     },
 108:     (error, stack) {
 109:       Observability.crashlytics.recordError(error, stack, fatal: true);
 110:     },
 111:   );
 112: }
 113: 
 114: void _configureLogging() {
 115:   Logger.root.level = kDebugMode ? Level.ALL : Level.INFO;
 116:   Logger.root.onRecord.listen((record) {
 117:     // Pretty-print in debug; JSON-ish in release for Crashlytics log capture.
 118:     if (kDebugMode) {
 119:       debugPrint(
 120:           '[${record.level.name}] ${record.loggerName}: ${record.message}');
 121:     } else {
 122:       Observability.crashlytics.log('${record.loggerName}: ${record.message}');
 123:     }
 124:   });
 125: }
 126: 
 127: /// Provider override hook â€” main() overrides this with the concrete
 128: /// AuthProvider resolved from Remote Config. Feature code consumes it via
 129: /// `ref.watch(authProviderInstanceProvider)`.
 130: final authProviderInstanceProvider = Provider<AuthProvider>((ref) {
 131:   throw UnimplementedError(
 132:     'authProviderInstanceProvider must be overridden in main.dart',
 133:   );
 134: });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/app.dart | Select-Object -First 80; git grep -n "commit_screen" apps/customer_app/lib/app.dart apps/customer_app/lib/routes' in C:\Alok\Business Projects\Almira-Project
 succeeded in 710ms:
// =============================================================================
// CustomerApp â€” MaterialApp.router root widget.
//
// B1.1 AC #4: "ShopThemeTokens loaded; the entire app's theme is reskinned
// to Sunil Trading Company's colors."
//
// The theme integration flows:
//   1. Boot with compile-time YugmaColors defaults (splash screen)
//   2. OnboardingController fetches ShopThemeTokens from Firestore
//   3. Router re-builds with YugmaThemeExtension.fromTokens
//   4. Every widget reads context.yugmaTheme â€” warm sheesham/brass/cream
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'features/onboarding/onboarding_controller.dart';
import 'features/pariwar/elder_tier_provider.dart';
import 'features/pariwar/large_text_toggle.dart';
import 'routes/router.dart';

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('[APP] CustomerApp.build() called');
    final router = ref.watch(routerProvider);
    debugPrint('[APP] routerProvider watched');
    final onboarding = ref.watch(onboardingControllerProvider);
    debugPrint(
        '[APP] onboardingProvider watched â€” isLoading=${onboarding.isLoading}, hasError=${onboarding.hasError}, hasValue=${onboarding.hasValue}');

    // P2.3 + P2.8: Elder tier activation via persona OR large text toggle.
    // Both providers default to false when onboarding hasn't loaded yet.
    final isElder = ref.watch(isElderTierProvider);
    final isLargeText = ref.watch(largeTextProvider);
    final elderTierActive = isElder || isLargeText;

    // Build theme from loaded tokens or use compile-time defaults
    final themeData = onboarding.whenOrNull(
      data: (data) => _buildTheme(data.themeTokens, elderTierActive),
    );

    return MaterialApp.router(
      title: 'Sunil Trading Company',
      debugShowCheckedModeBanner: false,
      theme: themeData ?? _buildDefaultTheme(),
      // P2.3 AC #2: 300ms animated transition when elder tier toggles.
      themeAnimationDuration: const Duration(milliseconds: 300),
      routerConfig: router,
    );
  }

  /// Build the full theme with YugmaThemeExtension from loaded tokens.
  /// [isElderTier] activates 1.4Ã— text, 56dp taps, slower motion per P2.3.
  ThemeData _buildTheme(ShopThemeTokens tokens, bool isElderTier) {
    final ext =
        YugmaThemeExtension.fromTokens(tokens, isElderTier: isElderTier);
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Color(
          int.parse(tokens.primaryColorHex.replaceFirst('#', ''), radix: 16) |
              0xFF000000,
        ),
      ),
      extensions: [ext],
    );
  }

  /// Compile-time default theme used during splash before Firestore loads.
  /// Registers a YugmaThemeExtension from compile-time defaults so any
  /// widget that calls context.yugmaTheme during the splash window does
  /// not crash (code review blocker #1).
  ThemeData _buildDefaultTheme() {
    final defaultExt = YugmaThemeExtension.fromTokens(
      ShopThemeTokens.sunilTradingCompanyDefault(),
    );
apps/customer_app/lib/routes/router.dart:43:import 'package:customer_app/features/project/commit_screen.dart';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "retryCount" functions/src' in C:\Alok\Business Projects\Almira-Project
 succeeded in 645ms:
functions/src/aggregate_cost_attribution.ts:52:    retryCount: 0,
functions/src/firestore_backup.ts:85:    retryCount: 0,
functions/src/media_cost_monitor.ts:57:    retryCount: 0,
functions/src/multi_tenant_audit.ts:67:    retryCount: 0,
functions/src/phone_auth_quota_monitor.ts:48:    retryCount: 0,
functions/src/send_udhaar_reminder.ts:44:    retryCount: 0,
functions/src/shop_deactivation_sweep.ts:201:    retryCount: 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/tsconfig.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 638ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "sku_" tools/src apps packages/lib_core/test | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2337ms:
apps/customer_app/test/features/orders/invoice_template_test.dart:120:        skuId: 'sku_almirah_5door',
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart:26:import 'create_sku_controller.dart';
apps/shopkeeper_app/lib/routes/router.dart:26:import '../features/inventory/create_sku_screen.dart';
apps/shopkeeper_app/lib/routes/router.dart:27:import '../features/inventory/edit_sku_screen.dart';
apps/shopkeeper_app/test/inventory_test.dart:22:import 'package:shopkeeper_app/features/inventory/create_sku_controller.dart';
apps/shopkeeper_app/test/inventory_test.dart:23:import 'package:shopkeeper_app/features/inventory/create_sku_screen.dart';
packages/lib_core/test/adapters/media_store_default_test.dart:58:          'shops/sunil-trading-company/catalog/sku_primary/abc123',
packages/lib_core/test/adapters/media_store_default_test.dart:66:            'shops/sunil-trading-company/catalog/sku_primary/abc123',
packages/lib_core/test/adapters/media_store_default_test.dart:73:          'shops/sunil-trading-company/catalog/sku_primary/abc123',
packages/lib_core/test/adapters/media_store_default_test.dart:80:          endsWith('shops/sunil-trading-company/catalog/sku_primary/abc123'),
packages/lib_core/test/components/browse_test.dart:20:import 'package:lib_core/src/components/browse/sku_detail_card.dart';
packages/lib_core/test/models/sprint3_models_test.dart:115:        skuId: 'sku_01',
packages/lib_core/test/models/sprint3_models_test.dart:222:        skuIdsInOrder: const <String>['sku_a', 'sku_b', 'sku_c', 'sku_d'],
packages/lib_core/test/models/sprint3_models_test.dart:233:        equals(const <String>['sku_a', 'sku_b', 'sku_c', 'sku_d']),
packages/lib_core/test/models/sprint3_models_test.dart:270:            skuIdsInOrder: List.generate(count, (i) => 'sku_$i'),
packages/lib_core/test/models/sprint3_models_test.dart:301:      String refId = 'sku_01',
packages/lib_core/test/repositories/sprint3_repos_test.dart:21:import 'package:lib_core/src/repositories/inventory_sku_repo.dart';
packages/lib_core/test/repositories/sprint3_repos_test.dart:177:      await repo.upsert(buildSku('sku_01'));
packages/lib_core/test/repositories/sprint3_repos_test.dart:178:      final fetched = await repo.getById('sku_01');
packages/lib_core/test/repositories/sprint3_repos_test.dart:181:      expect(fetched!.nameDevanagari, equals('अल्मीरा sku_01'));
packages/lib_core/test/repositories/sprint3_repos_test.dart:190:      await repo.upsert(buildSku('sku_c'));
packages/lib_core/test/repositories/sprint3_repos_test.dart:191:      await repo.upsert(buildSku('sku_a'));
packages/lib_core/test/repositories/sprint3_repos_test.dart:192:      await repo.upsert(buildSku('sku_b'));
packages/lib_core/test/repositories/sprint3_repos_test.dart:194:      final fetched = await repo.getByIds(<String>['sku_a', 'sku_b', 'sku_c']);
packages/lib_core/test/repositories/sprint3_repos_test.dart:197:        equals(<String>['sku_a', 'sku_b', 'sku_c']),
packages/lib_core/test/repositories/sprint3_repos_test.dart:209:        repo.getByIds(List.generate(11, (i) => 'sku_$i')),
packages/lib_core/test/repositories/sprint3_repos_test.dart:221:      await repo.upsert(buildSku('sku_to_remove'));
packages/lib_core/test/repositories/sprint3_repos_test.dart:222:      await repo.softDelete('sku_to_remove');
packages/lib_core/test/repositories/sprint3_repos_test.dart:228:          .doc('sku_to_remove')
packages/lib_core/test/repositories/sprint3_repos_test.dart:273:          skus: const <String>['sku_a', 'sku_b', 'sku_c'],
packages/lib_core/test/repositories/sprint3_repos_test.dart:282:        equals(const <String>['sku_a', 'sku_b', 'sku_c']),
packages/lib_core/test/repositories/sprint3_repos_test.dart:290:        skus: List.generate(7, (i) => 'sku_$i'),
packages/lib_core/test/repositories/sprint3_repos_test.dart:311:          skus: const <String>['sku_a', 'sku_b', 'sku_c'],
packages/lib_core/test/repositories/sprint3_repos_test.dart:315:      await repo.reorderSkus('sl_budget', <String>['sku_c', 'sku_a', 'sku_b']);
packages/lib_core/test/repositories/sprint3_repos_test.dart:320:        equals(const <String>['sku_c', 'sku_a', 'sku_b']),
packages/lib_core/test/repositories/sprint3_repos_test.dart:329:          skus: const <String>['sku_a'],
packages/lib_core/test/repositories/sprint3_repos_test.dart:336:          List.generate(7, (i) => 'sku_$i'),
packages/lib_core/test/repositories/sprint3_repos_test.dart:356:        skus: const <String>['sku_a', 'sku_b', 'sku_a'],
packages/lib_core/test/repositories/sprint3_repos_test.dart:376:          skus: const <String>['sku_a', 'sku_b', 'sku_c'],
packages/lib_core/test/repositories/sprint3_repos_test.dart:383:          const <String>['sku_b', 'sku_a', 'sku_b'],
packages/lib_core/test/repositories/sprint3_repos_test.dart:436:      String refId = 'sku_01',
packages/lib_core/test/repositories/sprint3_repos_test.dart:505:          id: 'vn_sku_a',
packages/lib_core/test/repositories/sprint3_repos_test.dart:507:          refId: 'sku_wanted',
packages/lib_core/test/repositories/sprint3_repos_test.dart:512:          id: 'vn_sku_b',
packages/lib_core/test/repositories/sprint3_repos_test.dart:514:          refId: 'sku_other',
packages/lib_core/test/repositories/sprint3_repos_test.dart:527:        attachmentRefId: 'sku_wanted',
packages/lib_core/test/repositories/sprint3_repos_test.dart:531:      expect(notes.first.voiceNoteId, equals('vn_sku_a'));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart | Select-String -Pattern 'sku' -Context 3,3" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2892ms:

  // =============================================================================
> // CreateSkuController â€” Riverpod controller for S4.3 inventory SKU creation.
  //
> // Manages form state + Firestore write via InventorySkuRepo.upsert().
> // On save: creates doc at shops/{shopId}/inventory/{skuId}.
  //
  // Edge cases handled:
  //   - Duplicate name: warning shown, save allowed (AC edge case #3)
> //   - Photo capture deferred: SKU created with empty photo lists (AC edge case #2)
  //   - Validation: name required, price > 0, floor < base, dimensions > 0
  // =============================================================================
  
  import 'package:lib_core/lib_core.dart';
  import 'package:logging/logging.dart';
  
> /// Possible states for the SKU creation flow.
> enum CreateSkuStatus {
    /// Form is idle and editable.
    idle,
  
    error,
  }
  
> /// State for the create-SKU controller.
> class CreateSkuState {
>   const CreateSkuState({
>     this.status = CreateSkuStatus.idle,
      this.errorMessage,
>     this.savedSkuId,
    });
  
>   final CreateSkuStatus status;
    final String? errorMessage;
>   final String? savedSkuId;
  
>   CreateSkuState copyWith({
>     CreateSkuStatus? status,
      String? errorMessage,
>     String? savedSkuId,
    }) {
>     return CreateSkuState(
        status: status ?? this.status,
        errorMessage: errorMessage ?? this.errorMessage,
>       savedSkuId: savedSkuId ?? this.savedSkuId,
      );
    }
  }
  
> /// Provider for the create-SKU controller.
> final createSkuControllerProvider =
>     AutoDisposeNotifierProvider<CreateSkuController, CreateSkuState>(
>   CreateSkuController.new,
  );
  
> /// Controller for the SKU creation form. Handles validation + Firestore write.
> class CreateSkuController extends AutoDisposeNotifier<CreateSkuState> {
>   static final Logger _log = Logger('CreateSkuController');
  
    @override
>   CreateSkuState build() => const CreateSkuState();
  
>   /// Save the SKU to Firestore. Returns true on success.
    Future<bool> save({
      required String nameDevanagari,
      required String nameEnglish,
>     required SkuCategory category,
>     required SkuMaterial material,
      required int heightCm,
      required int widthCm,
      required int depthCm,
      int? stockCount,
      required String description,
    }) async {
>     state = state.copyWith(status: CreateSkuStatus.saving);
  
      try {
        final shopIdProvider = ref.read(shopIdProviderProvider);
        final firestore = FirebaseFirestore.instance;
>       final repo = InventorySkuRepo(
          firestore: firestore,
          shopIdProvider: shopIdProvider,
        );
  
        // Generate a new document ID.
>       final skuId = firestore
            .collection('shops')
            .doc(shopIdProvider.shopId)
            .collection('inventory')
            .doc()
            .id;
  
>       final sku = InventorySku(
>         skuId: skuId,
          shopId: shopIdProvider.shopId,
          name: nameEnglish.isNotEmpty ? nameEnglish : nameDevanagari,
          nameDevanagari: nameDevanagari,
          description: description,
          category: category,
          material: material,
>         dimensions: SkuDimensions(
            heightCm: heightCm,
            widthCm: widthCm,
            depthCm: depthCm,
          isActive: true,
        );
  
>       await repo.upsert(sku);
>       _log.info('SKU created: skuId=$skuId name=$nameDevanagari');
  
>       state = CreateSkuState(
>         status: CreateSkuStatus.saved,
>         savedSkuId: skuId,
        );
        return true;
>     } on InventorySkuRepoException catch (e) {
>       _log.warning('SKU creation failed: ${e.code} ${e.message}');
>       state = CreateSkuState(
>         status: CreateSkuStatus.error,
          errorMessage: e.message,
        );
        return false;
      } on FirebaseException catch (e) {
>       _log.warning('SKU creation failed: ${e.code} ${e.message}');
>       state = CreateSkuState(
>         status: CreateSkuStatus.error,
          errorMessage: e.message ?? e.code,
        );
        return false;
  
    /// Reset the controller to idle state (e.g., after showing success).
    void reset() {
>     state = const CreateSkuState();
    }
  }



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content tools/src/seed_prod_catalog.ts; for($i=200;$i -le 235;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 3175ms:
 200:       const result = checkValueForPii(`${k}[${i}]`, v[i], `${path}[${i}]`);
 201:       if (result.skip) return result;
 202:     }
 203:     return { skip: false, reason: '' };
 204:   }
 205: 
 206:   // Check forbidden key names â€” catches numeric PII (stored as number) too.
 207:   if (FORBIDDEN_FIELD_NAMES.has(k)) {
 208:     if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
 209:     return { skip: true, reason: `forbidden field '${path}' carries non-system value` };
 210:   }
 211: 
 212:   if (typeof v !== 'string') return { skip: false, reason: '' };
 213:   const keyLower = k.toLowerCase();
 214: 
 215:   if (/phone/.test(keyLower)) {
 216:     if (isSystemValue(v)) return { skip: false, reason: '' };
 217:     if (/^\+?\d{6,}$/.test(v)) {
 218:       return { skip: true, reason: `phone-shaped value in field '${path}'` };
 219:     }
 220:   }
 221: 
 222:   if (/email/.test(keyLower)) {
 223:     if (isSystemValue(v)) return { skip: false, reason: '' };
 224:     if (v.includes('@')) {
 225:       return { skip: true, reason: `email-shaped value in field '${path}'` };
 226:     }
 227:   }
 228: 
 229:   // 'uid' substring â€” exclude shopId (always system).
 230:   if (/uid/.test(keyLower) && k !== 'shopId') {
 231:     if (isSystemValue(v)) return { skip: false, reason: '' };
 232:     if (v.length >= 20) {
 233:       return { skip: true, reason: `firebase-auth-shaped uid in field '${path}'` };
 234:     }
 235:   }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart; for($i=260;$i -le 315;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1902ms:
 260:                 ),
 261:               ),
 262:             ],
 263:           ),
 264:         ],
 265:       ),
 266:     );
 267:   }
 268: 
 269:   Future<void> _upload() async {
 270:     if (_capturedBytes == null) return;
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=300;$i -le 380;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 732ms:
 300: 
 301:       // ---------------------------------------------------------------------
 302:       // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
 303:       // Phase 1.9 add.
 304:       // ---------------------------------------------------------------------
 305:       // Read: public to any shop member â€” customers browse shortlists on
 306:       //       B1.4.
 307:       // Write: operator-only (bhaiya + beta can curate; munshi cannot).
 308:       //       Finite cap of 6 per UX Spec Â§4.3 is enforced in the Dart
 309:       //       CuratedShortlistRepo, not here â€” the rule layer doesn't know
 310:       //       about the SKU count invariant (would require a list-length
 311:       //       check on `request.resource.data.skuIdsInOrder` which is
 312:       //       possible but adds rule complexity). Defense-in-depth via
 313:       //       repo + security rule would require a future `hasAtMost(6)`
 314:       //       helper; queued as Phase 2+ refinement.
 315: 
 316:       match /curatedShortlists/{shortlistId} {
 317:         allow read: if isSignedIn();
 318:         allow create, update: if isShopOperator(shopId)
 319:                               && callerRole() != 'munshi'
 320:                               && shopIdMatches(shopId)
 321:                               && shopIsWritable(shopId);
 322:         // Soft-delete via `isActive: false` update â€” hard delete forbidden.
 323:         allow delete: if false;
 324:       }
 325: 
 326:       // ---------------------------------------------------------------------
 327:       // /shops/{shopId}/cost_attribution/{month} â€” WS6.3 MediaSpendTile source
 328:       // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
 329:       // Read: operator only â€” cost data is internal to the shop.
 330:       // Write: Cloud Function only (admin SDK bypasses rules).
 331:       // ---------------------------------------------------------------------
 332: 
 333:       match /cost_attribution/{month} {
 334:         allow read: if isShopOperator(shopId);
 335:         allow write: if false;
 336:       }
 337: 
 338:       // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
 339:       // can assert the forbidden-field guard works from day one. Writes
 340:       // freeze automatically when shopLifecycle != 'active' per ADR-013.
 341:       match /udhaarLedger/{ledgerId} {
 342:         // Read: operator sees all; customer sees only own ledgers.
 343:         allow read: if isSignedIn()
 344:                     && (isShopOperator(shopId)
 345:                         || resource.data.customerId == request.auth.uid);
 346:         allow create: if isShopOperator(shopId)
 347:                       && shopIdMatches(shopId)
 348:                       && !hasForbiddenUdhaarFields(request.resource.data)
 349:                       && shopIsWritable(shopId);
 350:         // Update: operator only + forbidden vocabulary + RBI reminder caps.
 351:         // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
 352:         // reminderCadenceDays must be 7â€“30 per PRD S4.10 AC #9.
 353:         // DI005 fix: guard checks with field existence to avoid null comparison
 354:         // failures on ledgers created without these optional fields.
 355:         allow update: if isShopOperator(shopId)
 356:                       && shopIdMatches(shopId)
 357:                       && !hasForbiddenUdhaarFields(request.resource.data)
 358:                       && shopIsWritable(shopId)
 359:                       && (!('reminderCountLifetime' in request.resource.data)
 360:                           || request.resource.data.reminderCountLifetime <= 3)
 361:                       && (!('reminderCadenceDays' in request.resource.data)
 362:                           || (request.resource.data.reminderCadenceDays >= 7
 363:                               && request.resource.data.reminderCadenceDays <= 30));
 364:         allow delete: if false;
 365:       }
 366: 
 367:       // ---------------------------------------------------------------------
 368:       // v1.0.4 patch â€” feedback sub-collection (SAD Â§6 + S4.17 NPS + burnout)
 369:       // ---------------------------------------------------------------------
 370:       // Customers create their own customer_nps / customer_csat documents.
 371:       // Operators create their own shopkeeper_burnout_self_report /
 372:       // shopkeeper_usage_sample documents. All feedback is immutable after
 373:       // create â€” no update, no delete. Reads: operators see everything in
 374:       // their shop; customers see only their own submissions.
 375: 
 376:       match /feedback/{feedbackId} {
 377:         allow read: if isSignedIn()
 378:                     && (isShopOperator(shopId)
 379:                         || (resource.data.authorUid == request.auth.uid
 380:                             && resource.data.authorRole == 'customer'));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path firestore.rules -Pattern 'match /inventory' -Context 3,20; Select-String -Path firestore.rules -Pattern 'match /theme' -Context 3,20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 621ms:

  firestore.rules:267:      //       it) but customer reads never surface it in UI because the
  firestore.rules:268:      //       customer_app layer filters at render time.
  firestore.rules:269:
> firestore.rules:270:      match /inventory/{skuId} {
  firestore.rules:271:        allow read: if isSignedIn();
  firestore.rules:272:        allow create, update: if isShopOperator(shopId)
  firestore.rules:273:                              && shopIdMatches(shopId)
  firestore.rules:274:                              && shopIsWritable(shopId);
  firestore.rules:275:        // Soft-delete only per PRD PQ-D — `isActive: false` via update.
  firestore.rules:276:        // Hard-delete forbidden in v1.
  firestore.rules:277:        allow delete: if false;
  firestore.rules:278:      }
  firestore.rules:279:
  firestore.rules:280:      // ---------------------------------------------------------------------
  firestore.rules:281:      // /shops/{shopId}/voiceNotes/{voiceNoteId} — per PRD B1.6/B1.7/B1.8/B1.10.
  firestore.rules:282:      // Phase 1.9 add.
  firestore.rules:283:      // ---------------------------------------------------------------------
  firestore.rules:284:      // Read: public to any shop member — customers hear voice notes
  firestore.rules:285:      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
  firestore.rules:286:      //       B1.10 away banner. The audio file itself is in Cloud Storage
  firestore.rules:287:      //       and is governed by storage.rules (Sprint 3+ delta).
  firestore.rules:288:      // Write: operator-only. Only bhaiya + beta record voice notes per
  firestore.rules:289:      //       VoiceNoteAuthorRole enum. Munshi cannot.
  firestore.rules:290:
  firestore.rules:202:      // Read by customer app at onboarding, written by shopkeeper settings.
  firestore.rules:203:      // ---------------------------------------------------------------------
  firestore.rules:204:
> firestore.rules:205:      match /theme/{themeDocId} {
  firestore.rules:206:        allow read: if isSignedIn();
  firestore.rules:207:        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:208:      }
  firestore.rules:209:
  firestore.rules:210:      // ---------------------------------------------------------------------
  firestore.rules:211:      // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
  firestore.rules:212:      // ---------------------------------------------------------------------
  firestore.rules:213:
  firestore.rules:214:      match /featureFlags/{flagId} {
  firestore.rules:215:        allow read: if isSignedIn();
  firestore.rules:216:        allow write: if false; // managed via Remote Config console only
  firestore.rules:217:      }
  firestore.rules:218:
  firestore.rules:219:      // ---------------------------------------------------------------------
  firestore.rules:220:      // Sub-collections expand in Sprints 2–6 as stories ship:
  firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
  firestore.rules:222:      //
  firestore.rules:223:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
  firestore.rules:224:      // shared models repos target these four sub-collections:
  firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/curated_shortlist.dart | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i,$_ ; $i++} | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1232ms:
   1: // =============================================================================
   2: // CuratedShortlist â€” Freezed model for /shops/{shopId}/curatedShortlists/{id}.
   3: //
   4: // Schema per SAD Â§5 CuratedShortlist entity + PRD B1.4 + UX Spec v1.1 Â§4.3.
   5: //
   6: // "Sunil-bhaiya ki pasand" â€” the shopkeeper hand-picks a FINITE set of
   7: // SKUs (max 6 per occasion per UX Spec Â§4.3 pushback) for each of six
   8: // occasion categories. The customer browses these instead of an infinite
   9: // product grid. The finiteness IS the feature.
  10: //
  11: // Consumed by:
  12: //   - PRD B1.4 (customer-side shortlist render)
  13: //   - PRD B1.12 (shopkeeper-side "remote control for the finger" curation)
  14: // =============================================================================
  15: 
  16: import 'package:freezed_annotation/freezed_annotation.dart';
  17: 
  18: part 'curated_shortlist.freezed.dart';
  19: part 'curated_shortlist.g.dart';
  20: 
  21: /// The 6 occasion categories the customer browses by. Mirrors PRD B1.4
  22: /// AC #1 + UX Spec v1.1 Â§5.5 rows #3-5. Domain-grounded naming â€” NOT
  23: /// generic "category_1..6" or "collection_a/b/c".
  24: enum ShortlistOccasion {
  25:   /// à¤¶à¤¾à¤¦à¥€ à¤•à¥‡ à¤²à¤¿à¤ â€” for a wedding (highest volume driver per Brief Persona A).
  26:   @JsonValue('shaadi')
  27:   shaadi,
  28: 
  29:   /// à¤¨à¤ à¤˜à¤° à¤•à¥‡ à¤²à¤¿à¤ â€” for the new home (Persona B: new homeowner).
  30:   @JsonValue('naya_ghar')
  31:   nayaGhar,
  32: 
  33:   /// à¤¬à¥‡à¤Ÿà¥€ à¤•à¤¾ à¤¨à¤¯à¤¾ à¤˜à¤° â€” for daughter's new home.
  34:   @JsonValue('beti_ka_ghar')
  35:   betiKaGhar,
  36: 
  37:   /// à¤ªà¥à¤°à¤¾à¤¨à¤¾ à¤¬à¤¦à¤²à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ â€” to replace the old one (Persona C: replacement
  38:   /// buyer). Honest framing per Maya's reframe.
  39:   @JsonValue('replacement')
  40:   replacement,
  41: 
  42:   /// à¤¬à¤œà¤Ÿ à¤•à¥‡ à¤…à¤¨à¥à¤¸à¤¾à¤° â€” budget-friendly picks. Never called "cheap" / "à¤¸à¤¸à¥à¤¤à¤¾".
  43:   @JsonValue('budget')
  44:   budget,
  45: 
  46:   /// à¤²à¥‡à¤¡à¥€à¤œ à¤•à¥‡ à¤²à¤¿à¤ â€” for female customers / their specific preferences.
  47:   @JsonValue('ladies')
  48:   ladies,
  49: }
  50: 
  51: /// The curated shortlist document.
  52: ///
  53: /// The `skuIdsInOrder` field is the load-bearing state â€” the shopkeeper's
  54: /// ORDER matters. Drag-to-reorder in S4.12 / B1.12 writes the new order
  55: /// back, and the customer sees SKUs in exactly the order the shopkeeper
  56: /// intended (not alphabetized, not sorted by price).
  57: @freezed
  58: class CuratedShortlist with _$CuratedShortlist {
  59:   /// Construct a curated shortlist.
  60:   const factory CuratedShortlist({
  61:     required String shortlistId,
  62:     required String shopId,
  63:     required ShortlistOccasion occasion,
  64: 
  65:     /// Devanagari title per UX Spec Â§5.5 #3-5. Source-of-truth language.
  66:     required String titleDevanagari,
  67: 
  68:     /// English title for the toggle locale. Mirrors the Devanagari.
  69:     required String titleEnglish,
  70: 
  71:     /// Short description â€” 1 line, shopkeeper's register.
  72:     @Default('') String description,
  73: 
  74:     /// SKU IDs in shopkeeper-curated order. Per PRD B1.4 AC #2 + UX Spec
  75:     /// Â§4.3, the customer sees exactly these SKUs in this order. No
  76:     /// pagination, no "load more" â€” the list is finite by design. Max
  77:     /// 6 per UX Spec Â§4.3.
  78:     @Default(<String>[]) List<String> skuIdsInOrder,
  79:     required DateTime createdAt,
  80:     DateTime? updatedAt,
  81: 
  82:     /// Soft-active flag. A shortlist can exist but be hidden from the
  83:     /// customer (e.g., during seasonal re-curation).
  84:     @Default(true) bool isActive,
  85:   }) = _CuratedShortlist;
  86: 
  87:   /// JSON round-trip for Firestore serialization.
  88:   factory CuratedShortlist.fromJson(Map<String, dynamic> json) =>
  89:       _$CuratedShortlistFromJson(json);
  90: 
  91:   const CuratedShortlist._();
  92: 
  93:   /// True iff this shortlist has been curated with at least one SKU.
  94:   /// Empty shortlists render the "à¤…à¤­à¥€ à¤¤à¤• à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾ à¤¨à¥‡ à¤‡à¤¸à¤®à¥‡à¤‚ à¤•à¥à¤› à¤¨à¤¹à¥€à¤‚ à¤šà¥à¤¨à¤¾"
  95:   /// empty state per UX Spec Â§5.5 #27.
  96:   bool get isCurated => skuIdsInOrder.isNotEmpty;
  97: 
  98:   /// True iff this shortlist has hit the 6-SKU finite cap from UX Spec Â§4.3.
  99:   /// The shopkeeper curation UI (PRD B1.12) uses this to decide whether
 100:   /// to show the "add from inventory" affordance.
 101:   bool get atFiniteCap => skuIdsInOrder.length >= 6;
 102: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages/lib_core/lib/src/models/inventory_sku.dart | Select-String -Pattern 'Uid|By|created|updated|skuId' -Context 0,1" in C:\Alok\Business Projects\Almira-Project
 succeeded in 718ms:

> // InventorySku â€” Freezed model for /shops/{shopId}/inventory/{skuId}.
  //
> // Consumed by PRD B1.4 (curated shortlists read via SKU IDs), B1.5 (SKU
  // detail), S4.3 (ops inventory create), S4.4 (ops inventory edit), S4.5
>     required String skuId,
      required String shopId,
>     /// by the C3.3 discount approval flow and by the S4.12 Settings.
      required int negotiableDownTo,
>     required DateTime createdAt,
>     DateTime? updatedAt,
  



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/customer_app/lib/features/project/commit_screen.dart; for($i=100;$i -le 150;$i++){"{0,4}: {1}" -f $i,$lines[$i-1]}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 828ms:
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
 113:           await repo.recordConsent(
 114:             shopId: shopId,
 115:             uid: uid,
 116:             version: kDpdpConsentNoticeVersion,
 117:             noticeText: kDpdpConsentNoticeText,
 118:           );
 119:           if (!mounted) return;
 120:         }
 121:         memo.add(memoKey);
 122:       }
 123: 
 124:       await ref
 125:           .read(commitControllerProvider(widget.projectId).notifier)
 126:           .startCommit();
 127: 
 128:       // Belt-and-braces: if the OTP upgrade resolved a credential-already-in-use
 129:       // collision, the UID changed (anon â†’ existing phone UID). Write a second
 130:       // consent row under the resolved UID so the phone account has its own
 131:       // DPDP evidence alongside the primary anon-UID row written above.
 132:       if (mounted) {
 133:         final resolvedUid =
 134:             ref.read(authProviderInstanceProvider).currentUser?.uid;
 135:         if (resolvedUid != null && resolvedUid != uid) {
 136:           try {
 137:             await ref.read(consentRepoProvider).recordConsent(
 138:                   shopId: shopId,
 139:                   uid: resolvedUid,
 140:                   version: kDpdpConsentNoticeVersion,
 141:                   noticeText: kDpdpConsentNoticeText,
 142:                 );
 143:             ref.read(consentSessionMemoProvider).add('$shopId|$resolvedUid');
 144:           } catch (_) {
 145:             // Best-effort â€” primary consent row already written under anon UID.
 146:           }
 147:         }
 148:       }
 149:     } finally {
 150:       if (mounted) _isCommitting = false;

codex
The production catalog seeding path will skip normal SKU-based catalog documents, and the consent migration handling misses the actual OTP collision timing. These are functional issues that should be fixed before considering the patch correct.

Full review comments:

- [P1] Whitelist SKU IDs in the UID PII filter — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:230-233
  When seeding real catalog data, fields like `skuId` and `skuIdsInOrder` contain Firestore auto IDs that are 20 characters long. Since `skuId`.toLowerCase() includes the substring `uid`, this branch treats normal SKU references as Firebase Auth UIDs and skips inventory, shortlists, and golden-hour photo docs, leaving the production catalog largely unseeded.

- [P2] Move collision consent copy after OTP verification — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:124-126
  For anonymous users, `startCommit()` only transitions to `enteringPhone` and returns before the customer enters the OTP, so the UID cannot have changed yet. In the credential-already-in-use collision path the auth provider switches to the existing phone UID later in `verifyOtpAndCommit()`, meaning this second consent write never runs and the resolved phone account has no consent row for the current commit.
2026-05-07T15:41:44.861403Z ERROR codex_core::session: failed to record rollout items: thread 019e0304-bf4d-7830-8a24-9761d12b18c9 not found
2026-05-07T15:41:45.077757Z ERROR codex_core::session: failed to record rollout items: thread 019e0304-be92-7f41-bc15-f7b6a1012b02 not found
The production catalog seeding path will skip normal SKU-based catalog documents, and the consent migration handling misses the actual OTP collision timing. These are functional issues that should be fixed before considering the patch correct.

Full review comments:

- [P1] Whitelist SKU IDs in the UID PII filter — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:230-233
  When seeding real catalog data, fields like `skuId` and `skuIdsInOrder` contain Firestore auto IDs that are 20 characters long. Since `skuId`.toLowerCase() includes the substring `uid`, this branch treats normal SKU references as Firebase Auth UIDs and skips inventory, shortlists, and golden-hour photo docs, leaving the production catalog largely unseeded.

- [P2] Move collision consent copy after OTP verification — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:124-126
  For anonymous users, `startCommit()` only transitions to `enteringPhone` and returns before the customer enters the OTP, so the UID cannot have changed yet. In the credential-already-in-use collision path the auth provider switches to the existing phone UID later in `verifyOtpAndCommit()`, meaning this second consent write never runs and the resolved phone account has no consent row for the current commit.
