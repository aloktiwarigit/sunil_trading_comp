OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e02e5-5b33-7bb1-8806-9a8ceacdc96c
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1020ms:
 .github/workflows/deploy-production.yml            |  23 ++
 .github/workflows/marketing-ci.yml                 |  17 +
 .github/workflows/seed-prod-catalog.yml            | 124 ++++++
 .gitignore                                         |  10 +
 .../lib/features/auth/consent_repo.dart            | 141 +++++++
 .../lib/features/auth/dpdp_consent_sheet.dart      | 235 ++++++++++++
 .../lib/features/orders/invoice_fonts.dart         |  75 ++++
 .../lib/features/orders/order_detail_screen.dart   |  25 +-
 .../lib/features/project/commit_screen.dart        |  95 ++++-
 apps/customer_app/pubspec.yaml                     |   7 +
 .../test/features/auth/dpdp_consent_test.dart      | 391 +++++++++++++++++++
 .../features/orders/invoice_template_test.dart     | 135 +++++++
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
 apps/marketing_site/src/pages/privacy.astro        | 290 ++++++++++++++
 apps/marketing_site/src/pages/terms.astro          | 240 ++++++++++++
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
 docs/legal/shopkeeper-play-store-listing-v0.2.md   | 298 ++++++++++++++
 docs/runbook/disaster_recovery.md                  | 233 +++++++++++
 docs/runbook/multi_tenant_breach_response.md       |   7 +-
 docs/runbook/prod_catalog_seed.md                  | 148 +++++++
 docs/runbook/staging-setup.md                      |  89 +++++
 docs/threat-model.md                               | 328 ++++++++++++++++
 firestore.rules                                    |  57 +++
 functions/required_secrets.json                    |   7 +
 functions/src/firestore_backup.ts                  | 196 ++++++++++
 functions/src/index.ts                             |   2 +
 functions/src/join_decision_circle.ts              |  10 +-
 functions/src/lib/breach_notifier.ts               | 160 ++++++++
 functions/src/multi_tenant_audit.ts                | 102 ++++-
 functions/test/breach_notifier.test.ts             | 256 ++++++++++++
 functions/test/firestore_backup.test.ts            | 254 ++++++++++++
 functions/test/join_decision_circle.test.ts        | 112 +++++-
 functions/test/multi_tenant_audit.test.ts          | 316 +++++++++++++++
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
 tools/generate_devanagari_subset.sh                |  86 ++++-
 tools/generate_latin_subset.sh                     | 206 ++++++++++
 tools/package.json                                 |   1 +
 tools/src/cross_tenant_integrity.test.ts           | 382 ++++++++++++++++++
 tools/src/seed_prod_catalog.ts                     | 427 +++++++++++++++++++++
 73 files changed, 5832 insertions(+), 77 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .github/workflows/deploy-production.yml .github/workflows/seed-prod-catalog.yml firestore.rules functions/src/firestore_backup.ts functions/src/index.ts functions/src/join_decision_circle.ts functions/src/lib/breach_notifier.ts functions/src/multi_tenant_audit.ts tools/src/seed_prod_catalog.ts apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/customer_app/lib/features/project/commit_screen.dart apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/customer_app/pubspec.yaml apps/shopkeeper_app/pubspec.yaml packages/lib_core/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 861ms:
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
index 0000000..941b421
--- /dev/null
+++ b/apps/customer_app/lib/features/auth/consent_repo.dart
@@ -0,0 +1,141 @@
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
+      final snap = await _consentLogCollection(uid)
+          .where('version', isEqualTo: kDpdpConsentNoticeVersion)
+          .orderBy('consentedAt', descending: true)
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
+    // Best-effort parent-doc seed. Firestore rules accept create with
+    // {customerId, shopId} (matches /customers/{customerId} create rule),
+    // and accept update because identical-value merge diffs to no keys.
+    try {
+      await _customerDoc(uid).set(
+        <String, Object?>{
+          'customerId': uid,
+          'shopId': shopId,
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
index 102b0ee..6f5a715 100644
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
@@ -50,6 +62,82 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+      bool needsConsentRecord = false;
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
+          // Defer writing the consent row until after startCommit() so the
+          // row is recorded under the post-OTP-upgrade UID, not the abandoned
+          // anonymous UID in case of a credential-already-in-use merge path.
+          needsConsentRecord = true;
+        }
+      }
+
+      await ref
+          .read(commitControllerProvider(widget.projectId).notifier)
+          .startCommit();
+
+      // Write consent under the resolved UID (post-upgrade if phone merge
+      // occurred inside startCommit). Re-read currentUser here for safety.
+      if (needsConsentRecord && mounted) {
+        final resolvedUser = ref.read(authProviderInstanceProvider).currentUser;
+        final resolvedUid = resolvedUser?.uid ?? uid;
+        final resolvedKey = '$shopId|$resolvedUid';
+        final repo = ref.read(consentRepoProvider);
+        await repo.recordConsent(
+          shopId: shopId,
+          uid: resolvedUid,
+          version: kDpdpConsentNoticeVersion,
+          noticeText: kDpdpConsentNoticeText,
+        );
+        ref.read(consentSessionMemoProvider).add(resolvedKey);
+      } else if (!needsConsentRecord) {
+        ref.read(consentSessionMemoProvider).add(memoKey);
+      }
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +288,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
diff --git a/tools/src/seed_prod_catalog.ts b/tools/src/seed_prod_catalog.ts
new file mode 100644
index 0000000..6583e35
--- /dev/null
+++ b/tools/src/seed_prod_catalog.ts
@@ -0,0 +1,427 @@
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
+function shouldSkipDoc(data: Record<string, unknown>): SkipDecision {
+  for (const [k, v] of Object.entries(data)) {
+    // Check forbidden key names before the string-only guard so numeric PII
+    // (e.g. phone stored as a number) is also caught.
+    if (FORBIDDEN_FIELD_NAMES.has(k)) {
+      if (typeof v === 'string' && isSystemValue(v)) continue;
+      return { skip: true, reason: `forbidden field '${k}' carries non-system value` };
+    }
+
+    if (typeof v !== 'string') continue;
+
+    const keyLower = k.toLowerCase();
+
+    if (/phone/.test(keyLower)) {
+      if (isSystemValue(v)) continue;
+      if (/^\+?\d{6,}$/.test(v)) {
+        return { skip: true, reason: `phone-shaped value in field '${k}'` };
+      }
+    }
+
+    if (/email/.test(keyLower)) {
+      if (isSystemValue(v)) continue;
+      if (v.includes('@')) {
+        return { skip: true, reason: `email-shaped value in field '${k}'` };
+      }
+    }
+
+    // 'uid' substring in field name — but exclude shopId (always system).
+    if (/uid/.test(keyLower) && k !== 'shopId') {
+      if (isSystemValue(v)) continue;
+      // Firebase Auth UIDs are 28 chars by default. Anything ≥20 chars in a
+      // *uid field that isn't system-prefixed is treated as real-user PII.
+      if (v.length >= 20) {
+        return { skip: true, reason: `firebase-auth-shaped uid in field '${k}'` };
+      }
+    }
+  }
+  return { skip: false, reason: '' };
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
+const CATALOG_COLLECTIONS: readonly string[] = [
+  'inventory',
+  'curatedShortlists',
+  'theme',
+  'voiceNotes',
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
+    const normalized = normalizeTimestamps(data);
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force' in C:\Alok\Business Projects\Almira-Project
 succeeded in 826ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----          5/5/2026  11:10 PM                .codex-review                                                        
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d--h--          5/7/2026  10:43 AM                .git                                                                 
d-----         4/11/2026  12:45 PM                .github                                                              
d-----         4/30/2026   3:19 PM                .idea                                                                
d-----          5/4/2026   6:20 PM                .playwright-mcp                                                      
d-----          5/4/2026   4:29 PM                .remember                                                            
d-----         4/26/2026  11:51 PM                .serena                                                              
d-----          5/2/2026  11:20 AM                .tmp-config                                                          
d-----          5/4/2026   3:52 PM                .tmp-xdg                                                             
d-----         4/12/2026   7:32 AM                apps                                                                 
d-----          5/4/2026   3:49 PM                assets                                                               
d-----          5/7/2026   9:47 AM                docs                                                                 
d-----          5/7/2026  10:12 AM                functions                                                            
d-----         4/11/2026   9:21 AM                packages                                                             
d-----          5/7/2026  10:12 AM                tools                                                                
d-----         4/10/2026   9:31 PM                _bmad                                                                
d-----         4/10/2026   9:31 PM                _bmad-output                                                         
-a----          5/4/2026  10:54 PM            419 .codex-review-passed                                                 
-a----          5/4/2026   3:49 PM            707 .firebaserc                                                          
-a----          5/7/2026   9:47 AM           3426 .gitignore                                                           
-a----         4/11/2026   9:20 AM           1841 analysis_options.yaml                                                
-a----          5/4/2026   4:29 PM          11607 CLAUDE.md                                                            
-a----         4/11/2026   7:09 PM           9246 CONTRIBUTING.md                                                      
-a----          5/4/2026   3:49 PM           1660 firebase.json                                                        
-a----          5/4/2026   6:45 PM         314256 firestore-debug.log                                                  
-a----          5/6/2026   9:57 PM           1633 firestore.indexes.json                                               
-a----          5/7/2026   9:47 AM          65868 firestore.rules                                                      
-a----          5/4/2026   6:20 PM         619855 marketing-site-fixed.png                                             
-a----          5/4/2026   6:17 PM         561694 marketing-site-full.png                                              
-a----          5/6/2026   9:57 PM           2465 melos.yaml                                                           
-a----         4/30/2026   3:19 PM            517 melos_yugma_dukaan.iml                                               
-a----         4/12/2026   4:15 PM           8077 pubspec.lock                                                         
-a----         4/11/2026   9:20 AM            517 pubspec.yaml                                                         
-a----         4/11/2026   9:20 AM           4687 README.md                                                            
-a----          5/4/2026   3:49 PM         323996 review_1_landing.png                                                 
-a----          5/4/2026   3:49 PM          78425 review_2_shortlist.png                                               
-a----          5/4/2026   3:49 PM          78425 review_3_budget.png                                                  
-a----          5/4/2026   3:49 PM         368411 review_4_fixed.png                                                   
-a----          5/4/2026   3:49 PM         403391 review_5_material.png                                                
-a----          5/4/2026   3:49 PM         324365 review_landing_check.png                                             
-a----          5/4/2026   3:49 PM         145189 screenshot.png                                                       
-a----          5/4/2026   3:49 PM          52524 screenshot2.png                                                      
-a----          5/4/2026   3:49 PM         331275 screenshot_after_reinstall.png                                       
-a----          5/4/2026   3:49 PM          54184 screenshot_cart_error.png                                            
-a----          5/4/2026   3:49 PM         196873 screenshot_check.png                                                 
-a----          5/4/2026   3:49 PM          62121 screenshot_clean_build.png                                           
-a----          5/4/2026   3:49 PM          47260 screenshot_column_body.png                                           
-a----          5/4/2026   3:49 PM          65105 screenshot_column_loaded.png                                         
-a----          5/4/2026   3:49 PM          54271 screenshot_current.png                                               
-a----          5/4/2026   3:49 PM          45954 screenshot_final.png                                                 
-a----          5/4/2026   3:49 PM         134962 screenshot_fixed.png                                                 
-a----          5/4/2026   3:49 PM          64609 screenshot_fixed_layout.png                                          
-a----          5/4/2026   3:49 PM         166532 screenshot_fresh_install.png                                         
-a----          5/4/2026   3:49 PM         145665 screenshot_loaded.png                                                
-a----          5/4/2026   3:49 PM          64221 screenshot_loaded_final.png                                          
-a----          5/4/2026   3:49 PM          55957 screenshot_moto_deploy.png                                           
-a----          5/4/2026   3:49 PM          54946 screenshot_moto_fixed.png                                            
-a----          5/4/2026   3:49 PM          64421 screenshot_moto_g.png                                                
-a----          5/4/2026   3:49 PM          62528 screenshot_moto_now.png                                              
-a----          5/4/2026   3:49 PM          46275 screenshot_new_layout.png                                            
-a----          5/4/2026   3:49 PM         145160 screenshot_now.png                                                   
-a----          5/4/2026   3:49 PM         146047 screenshot_reseeded.png                                              
-a----          5/4/2026   3:49 PM          97408 screenshot_seeded.png                                                
-a----          5/4/2026   3:49 PM          62583 screenshot_theme_fixed.png                                           
-a----          5/4/2026   3:49 PM          64680 screenshot_with_data.png                                             
-a----          5/4/2026   3:52 PM        1134686 snap_cards.png                                                       
-a----          5/4/2026   3:52 PM         524914 snap_cards2.png                                                      
-a----          5/4/2026   3:52 PM          51748 snap_clean_data.png                                                  
-a----          5/4/2026   3:49 PM         138512 snap_current_store.jpg                                               
-a----          5/4/2026   3:52 PM          84099 snap_final.png                                                       
-a----          5/4/2026   3:52 PM         553451 snap_godrej.png                                                      
-a----          5/4/2026   3:52 PM        1055031 snap_godrej2.png                                                     
-a----          5/4/2026   3:52 PM         918504 snap_issue.png                                                       
-a----          5/4/2026   3:52 PM         180737 snap_landing.png                                                     
-a----          5/4/2026   3:52 PM        1219973 snap_landing2.png                                                    
-a----          5/4/2026   3:52 PM          98856 snap_new.png                                                         
-a----          5/4/2026   3:49 PM         237754 snap_premium_store.jpg                                               
-a----          5/5/2026  10:58 PM         158374 snap_screen.png                                                      
-a----          5/4/2026   3:49 PM           2541 storage.rules                                                        



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --name-only' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1009ms:
.github/workflows/deploy-production.yml
.github/workflows/marketing-ci.yml
.github/workflows/seed-prod-catalog.yml
.gitignore
apps/customer_app/lib/features/auth/consent_repo.dart
apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart
apps/customer_app/lib/features/orders/invoice_fonts.dart
apps/customer_app/lib/features/orders/order_detail_screen.dart
apps/customer_app/lib/features/project/commit_screen.dart
apps/customer_app/pubspec.yaml
apps/customer_app/test/features/auth/dpdp_consent_test.dart
apps/customer_app/test/features/orders/invoice_template_test.dart
apps/customer_app/test/golden/typography_smoke_test.dart
apps/marketing_site/package-lock.json
apps/marketing_site/public/fonts/DMMono-Regular.woff2
apps/marketing_site/public/fonts/EBGaramond-Regular.woff2
apps/marketing_site/public/fonts/Fraunces-Medium.woff2
apps/marketing_site/public/fonts/Fraunces-Regular.woff2
apps/marketing_site/public/fonts/Mukta-Medium.woff2
apps/marketing_site/public/fonts/Mukta-Regular.woff2
apps/marketing_site/public/fonts/TiroDevanagariHindi-Regular.woff2
apps/marketing_site/src/layouts/BaseLayout.astro
apps/marketing_site/src/pages/privacy.astro
apps/marketing_site/src/pages/terms.astro
apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
apps/shopkeeper_app/lib/features/settings/settings_screen.dart
apps/shopkeeper_app/pubspec.yaml
assets/fonts/subset/DMMono-Regular.woff2
assets/fonts/subset/EBGaramond-Regular.woff2
assets/fonts/subset/Fraunces-Medium.woff2
assets/fonts/subset/Fraunces-Regular.woff2
assets/fonts/subset/Mukta-Medium.woff2
assets/fonts/subset/Mukta-Regular.woff2
assets/fonts/subset/TiroDevanagariHindi-Regular.woff2
docs/architecture-source-of-truth.md
docs/legal/privacy-policy-v0.1.md
docs/legal/shopkeeper-play-store-listing-v0.2.md
docs/runbook/disaster_recovery.md
docs/runbook/multi_tenant_breach_response.md
docs/runbook/prod_catalog_seed.md
docs/runbook/staging-setup.md
docs/threat-model.md
firestore.rules
functions/required_secrets.json
functions/src/firestore_backup.ts
functions/src/index.ts
functions/src/join_decision_circle.ts
functions/src/lib/breach_notifier.ts
functions/src/multi_tenant_audit.ts
functions/test/breach_notifier.test.ts
functions/test/firestore_backup.test.ts
functions/test/join_decision_circle.test.ts
functions/test/multi_tenant_audit.test.ts
packages/lib_core/assets/fonts/full/DMMono-Regular.ttf
packages/lib_core/assets/fonts/full/EBGaramond-Regular.ttf
packages/lib_core/assets/fonts/full/Fraunces-Regular.ttf
packages/lib_core/assets/fonts/full/Mukta-Regular.ttf
packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf
packages/lib_core/assets/fonts/subset/DMMono-Regular.ttf
packages/lib_core/assets/fonts/subset/EBGaramond-Regular.ttf
packages/lib_core/assets/fonts/subset/Fraunces-Medium.ttf
packages/lib_core/assets/fonts/subset/Fraunces-Regular.ttf
packages/lib_core/assets/fonts/subset/Mukta-Medium.ttf
packages/lib_core/assets/fonts/subset/Mukta-Regular.ttf
packages/lib_core/assets/fonts/subset/TiroDevanagariHindi-Regular.ttf
packages/lib_core/lib/src/theme/yugma_theme_extension.dart
packages/lib_core/pubspec.yaml
tools/download_full_fonts.sh
tools/generate_devanagari_subset.sh
tools/generate_latin_subset.sh
tools/package.json
tools/src/cross_tenant_integrity.test.ts
tools/src/seed_prod_catalog.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\package.json; Write-Output '---'; Get-Content tools\\package.json; Write-Output '---'; Get-Content apps\\customer_app\\pubspec.yaml; Write-Output '---'; Get-Content apps\\shopkeeper_app\\pubspec.yaml" in C:\Alok\Business Projects\Almira-Project
 succeeded in 845ms:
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
---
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
---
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
  analyzer_plugin: ^0.13.0
---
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/shopkeeper_app/lib/features/settings/settings_screen.dart packages/lib_core/lib/src/theme/yugma_theme_extension.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 830ms:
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
index 102b0ee..6f5a715 100644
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
@@ -50,6 +62,82 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+      bool needsConsentRecord = false;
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
+          // Defer writing the consent row until after startCommit() so the
+          // row is recorded under the post-OTP-upgrade UID, not the abandoned
+          // anonymous UID in case of a credential-already-in-use merge path.
+          needsConsentRecord = true;
+        }
+      }
+
+      await ref
+          .read(commitControllerProvider(widget.projectId).notifier)
+          .startCommit();
+
+      // Write consent under the resolved UID (post-upgrade if phone merge
+      // occurred inside startCommit). Re-read currentUser here for safety.
+      if (needsConsentRecord && mounted) {
+        final resolvedUser = ref.read(authProviderInstanceProvider).currentUser;
+        final resolvedUid = resolvedUser?.uid ?? uid;
+        final resolvedKey = '$shopId|$resolvedUid';
+        final repo = ref.read(consentRepoProvider);
+        await repo.recordConsent(
+          shopId: shopId,
+          uid: resolvedUid,
+          version: kDpdpConsentNoticeVersion,
+          noticeText: kDpdpConsentNoticeText,
+        );
+        ref.read(consentSessionMemoProvider).add(resolvedKey);
+      } else if (!needsConsentRecord) {
+        ref.read(consentSessionMemoProvider).add(memoKey);
+      }
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +288,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\lib\\features\\project\\commit_controller.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 769ms:
// =============================================================================
// CommitController â€” Riverpod controller managing the C3.4 commit flow.
//
// State machine: idle â†’ enteringPhone â†’ awaitingOtp â†’ committing â†’
//                committed | error
//
// Per C3.4:
//   AC #1: Prominent commit button when state is draft/negotiating
//   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
//   AC #3: Firestore transaction with Triple Zero invariant
//   AC #5: Post-commit confirmation â†’ payment CTA
//
// Per Standing Rule 11: uses ProjectCustomerCommitPatch (typed cross-
// partition exception, same pattern as ProjectCustomerCancelPatch).
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'package:customer_app/main.dart';

/// Stages of the commit flow.
enum CommitFlowStage {
  /// Ready to start â€” the commit button is visible.
  idle,

  /// Customer is entering their phone number for OTP.
  enteringPhone,

  /// OTP sent â€” waiting for the customer to enter the code.
  awaitingOtp,

  /// Phone verified (or OTP skipped), now writing the commit transaction.
  committing,

  /// Commit succeeded â€” show confirmation + payment CTA.
  committed,

  /// Something failed â€” the customer can retry.
  error,
}

/// Immutable state for the commit flow.
class CommitFlowState {
  const CommitFlowState({
    required this.stage,
    this.verificationId,
    this.phoneE164,
    this.errorMessage,
    this.committedProject,
  });

  /// Current stage of the flow.
  final CommitFlowStage stage;

  /// Held between requestPhoneVerification â†’ confirmPhoneVerification.
  final String? verificationId;

  /// Phone number the customer entered (E.164).
  final String? phoneE164;

  /// Human-readable error for the UI.
  final String? errorMessage;

  /// The committed Project snapshot (post-commit read).
  final Project? committedProject;

  CommitFlowState copyWith({
    CommitFlowStage? stage,
    String? verificationId,
    String? phoneE164,
    String? errorMessage,
    Project? committedProject,
  }) {
    return CommitFlowState(
      stage: stage ?? this.stage,
      verificationId: verificationId ?? this.verificationId,
      phoneE164: phoneE164 ?? this.phoneE164,
      errorMessage: errorMessage ?? this.errorMessage,
      committedProject: committedProject ?? this.committedProject,
    );
  }
}

/// Provider for the commit controller, scoped to a specific project.
final commitControllerProvider =
    AsyncNotifierProvider.family<CommitController, CommitFlowState, String>(
  CommitController.new,
);

class CommitController extends FamilyAsyncNotifier<CommitFlowState, String> {
  static final Logger _log = Logger('CommitController');

  Timer? _cooldownTimer;
  int _otpCooldownSeconds = 0;

  /// Remaining seconds before OTP can be re-sent. Zero means ready.
  int get otpCooldownSeconds => _otpCooldownSeconds;

  @override
  Future<CommitFlowState> build(String arg) async {
    ref.onDispose(() {
      _cooldownTimer?.cancel();
    });
    return const CommitFlowState(stage: CommitFlowStage.idle);
  }

  String get _projectId => arg;

  /// Start the commit flow. If the customer is anonymous and OTP is enabled,
  /// transitions to enteringPhone. Otherwise skips to committing.
  Future<void> startCommit() async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'Not signed in',
      ));
      return;
    }

    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
    // For Walking Skeleton, otpAtCommitEnabled defaults to true via
    // RuntimeFeatureFlags.safeDefaults (no KillSwitchListener wired yet).
    final needsOtp = user.isAnonymous;

    if (needsOtp) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.enteringPhone,
      ));
    } else {
      // Already phone-verified or OTP disabled â€” skip to commit.
      await _executeCommit(
        customerPhone: user.phoneNumber,
        customerDisplayName: user.displayName,
      );
    }
  }

  /// Customer entered their phone number. Send the OTP.
  Future<void> sendOtp(String phoneE164) async {
    if (_otpCooldownSeconds > 0) return;

    final authProvider = ref.read(authProviderInstanceProvider);

    try {
      final result = await authProvider.requestPhoneVerification(phoneE164);
      _startCooldown();
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.awaitingOtp,
        verificationId: result.verificationId,
        phoneE164: phoneE164,
      ));
    } on AuthException catch (e) {
      _log.warning('OTP send failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: _mapAuthError(e),
        phoneE164: phoneE164,
      ));
    }
  }

  /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
  /// then execute the commit transaction.
  Future<void> verifyOtpAndCommit(String otpCode) async {
    final current = state.valueOrNull;
    if (current == null ||
        current.verificationId == null ||
        current.phoneE164 == null) {
      return;
    }

    state = AsyncData(current.copyWith(stage: CommitFlowStage.committing));

    final authProvider = ref.read(authProviderInstanceProvider);
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final customerRepo = CustomerRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    final coordinator = PhoneUpgradeCoordinator(
      authProvider: authProvider,
      customerRepo: customerRepo,
    );

    try {
      final result = await coordinator.upgradeAnonymousToPhone(
        verificationId: current.verificationId!,
        otpCode: otpCode,
        phoneE164: current.phoneE164!,
      );

      // Log analytics for the upgrade path.
      Observability.analytics.logEvent(
        name: AnalyticsEvents.authPhoneVerified,
        parameters: PhoneUpgradeAnalyticsParams.forResult(result),
      );

      // Now execute the commit transaction.
      await _executeCommit(
        customerPhone: current.phoneE164,
        customerDisplayName: result.user.displayName,
      );
    } on AuthException catch (e) {
      _log.warning('OTP verify failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: _mapAuthError(e),
        verificationId: current.verificationId,
        phoneE164: current.phoneE164,
      ));
    }
  }

  /// Execute the Firestore commit transaction via ProjectRepo.
  Future<void> _executeCommit({
    String? customerPhone,
    String? customerDisplayName,
  }) async {
    final current = state.valueOrNull;
    state = AsyncData(CommitFlowState(
      stage: CommitFlowStage.committing,
      verificationId: current?.verificationId,
      phoneE164: current?.phoneE164 ?? customerPhone,
    ));

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final projectRepo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    try {
      await projectRepo.applyCustomerCommitPatch(
        _projectId,
        ProjectCustomerCommitPatch(
          customerPhone: customerPhone,
          customerDisplayName: customerDisplayName,
        ),
      );

      // Read the committed project for the confirmation screen.
      // If this read fails, the commit still succeeded â€” show confirmation
      // with whatever data we have.
      Project? committed;
      try {
        committed = await projectRepo.getById(_projectId);
      } on Exception catch (e) {
        _log.warning('post-commit read failed (commit succeeded): $e');
      }

      _log.info('project committed: $_projectId');

      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.committed,
        phoneE164: customerPhone,
        committedProject: committed,
      ));
    } on ProjectRepoException catch (e) {
      _log.warning('commit transaction failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: e.message,
        phoneE164: customerPhone,
      ));
    } on Exception catch (e) {
      _log.warning('commit failed (network/unknown): $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'unknown',
        phoneE164: customerPhone,
      ));
    }
  }

  /// Reset to idle so the customer can retry.
  void retry() {
    state = const AsyncData(CommitFlowState(stage: CommitFlowStage.idle));
  }

  /// Start a 60-second cooldown preventing OTP re-sends.
  void _startCooldown() {
    _otpCooldownSeconds = 60;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _otpCooldownSeconds--;
      if (_otpCooldownSeconds <= 0) {
        timer.cancel();
        _otpCooldownSeconds = 0;
      }
      // Trigger state rebuild so the UI reflects the countdown.
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncData(current);
      }
    });
  }

  /// Map AuthException codes to user-facing error keys.
  /// The caller renders these via AppStrings.
  static String _mapAuthError(AuthException e) {
    return switch (e.code) {
      AuthErrorCode.invalidCode => 'otpInvalidCode',
      AuthErrorCode.codeExpired => 'otpCodeExpired',
      AuthErrorCode.invalidPhoneNumber => 'invalidPhoneNumber',
      AuthErrorCode.network => 'network',
      AuthErrorCode.quotaExhausted => 'quotaExhausted',
      _ => 'unknown',
    };
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone" -n packages apps | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2528ms:
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:246:      final result = await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:332:      final result = await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:351:      await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:370:      await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:392:        coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:437:        coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:479:        coordinator.upgradeAnonymousToPhone(
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no signed-in user',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
apps\customer_app\lib\features\project\commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\services\\phone_upgrade_coordinator.dart -TotalCount 330" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1746ms:
// =============================================================================
// PhoneUpgradeCoordinator â€” orchestrates the anonymous â†’ phone upgrade flow.
//
// PRD I6.2 Walking Skeleton. SAD Â§4 Flow 1 (happy path) + SAD Â§4 Flow 4
// (credential-already-in-use collision merger).
//
// Architecture rationale: AuthProvider is a low-level adapter and must not
// depend on CustomerRepo or Cloud Function callers. This coordinator sits
// above both and is the single call site used by the Sprint 5 commit
// screen (C3.4). Keeping the orchestration here means the AuthProvider
// interface can be swapped (R8 mitigation) without touching the upgrade
// flow logic.
//
// Collision path (SAD Â§4 Flow 4):
//   1. anonymous user tries linkWithCredential with phone credential
//   2. Firebase returns credential-already-in-use (someone already
//      phone-verified that number with a different UID)
//   3. coordinator signs in to the existing UID via the credential
//   4. coordinator calls joinDecisionCircle (Cloud Function, SAD Â§7 Fn 6)
//      to migrate Decision Circle membership + Project drafts + chat
//      thread participation from sourceUid â†’ destUid
//   5. coordinator marks the orphaned anonymous Customer doc for cleanup
//   6. coordinator returns the final (destUid) AppUser
//
// For Sprint 2, the Cloud Function call site is stubbed â€” the real
// joinDecisionCircle Cloud Function ships in Sprint 5-6 per the Cloud
// Functions inventory. The stub is injectable so the integration test
// can pass a fake implementation.
// =============================================================================

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:logging/logging.dart';

import '../adapters/auth_provider.dart';
import '../feature_flags/feature_flags.dart';
import '../observability/analytics_events.dart';
import '../repositories/customer_repo.dart';

/// Stub interface for the `joinDecisionCircle` Cloud Function (SAD Â§7 Fn 6).
/// Real HTTPS-callable implementation lands in Sprint 5â€“6 with C3.4.
///
/// The coordinator calls this when a collision merger needs to move state
/// from the abandoned anonymous UID to the existing phone-verified UID.
abstract class StateMigrationCaller {
  /// Request that server-side state attached to [sourceUid] be reassigned
  /// to [destUid]. For Sprint 2 this is a no-op stub implementation; for
  /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` which
  /// atomically rewrites Decision Circle memberships, ChatThread
  /// participants, and Project drafts.
  ///
  /// Throws if the call fails. The coordinator does NOT swallow failures â€”
  /// a partial migration leaves the user in a worse state than the
  /// original collision, so the caller must surface the error to the UI.
  Future<void> migrateState({
    required String sourceUid,
    required String destUid,
  });
}

/// Sprint 2 no-op stub. Replaced by a real HttpsCallable-backed impl in
/// Sprint 5â€“6 when joinDecisionCircle deploys to dev.
class NoopStateMigrationCaller implements StateMigrationCaller {
  const NoopStateMigrationCaller();

  static final Logger _log = Logger('NoopStateMigrationCaller');

  @override
  Future<void> migrateState({
    required String sourceUid,
    required String destUid,
  }) async {
    _log.warning(
      'NoopStateMigrationCaller.migrateState called â€” no real migration '
      'performed. sourceUid=$sourceUid destUid=$destUid. This is expected '
      'during Sprint 2â€“4; replace with real HttpsCallable in Sprint 5+.',
    );
  }
}

/// C-6: Real HTTPS Callable implementation that calls the `joinDecisionCircle`
/// Cloud Function (SAD Â§7 Fn 6) to atomically migrate Decision Circle
/// memberships, ChatThread participants, and Project drafts from sourceUid
/// to destUid.
class HttpsCallableStateMigrationCaller implements StateMigrationCaller {
  HttpsCallableStateMigrationCaller({
    required String shopId,
    FirebaseFunctions? functions,
  })  : _shopId = shopId,
        _functions = functions ?? FirebaseFunctions.instance;

  final String _shopId;
  final FirebaseFunctions _functions;
  static final Logger _log = Logger('HttpsCallableStateMigrationCaller');

  @override
  Future<void> migrateState({
    required String sourceUid,
    required String destUid,
  }) async {
    _log.info(
      'Calling joinDecisionCircle: sourceUid=$sourceUid destUid=$destUid '
      'shopId=$_shopId',
    );

    final callable = _functions.httpsCallable('joinDecisionCircle');
    final result = await callable.call<Map<String, dynamic>>(<String, dynamic>{
      'sourceUid': sourceUid,
      'destUid': destUid,
      'shopId': _shopId,
    });

    _log.info(
      'joinDecisionCircle returned: ${result.data}',
    );
  }
}

/// C-6: Factory that selects NoopStateMigrationCaller or
/// HttpsCallableStateMigrationCaller based on feature flag.
///
/// Gate: `joinDecisionCircle_enabled` Remote Config flag. Returns Noop
/// when the flag is false (function not deployed), real caller when true.
class StateMigrationCallerFactory {
  StateMigrationCallerFactory._();

  static StateMigrationCaller create({
    required String shopId,
    required FirebaseRemoteConfig remoteConfig,
  }) {
    final enabled =
        remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
    if (!enabled) {
      return const NoopStateMigrationCaller();
    }
    return HttpsCallableStateMigrationCaller(shopId: shopId);
  }
}

/// Result of a successful upgrade, surfacing which path was taken.
class PhoneUpgradeResult {
  const PhoneUpgradeResult({
    required this.user,
    required this.path,
    this.orphanedAnonymousUid,
  });

  /// The final signed-in user after the upgrade completes.
  final AppUser user;

  /// Which path the upgrade took â€” useful for analytics.
  final PhoneUpgradePath path;

  /// If [path] == [PhoneUpgradePath.collisionMerger], the UID of the
  /// anonymous session that was orphaned and marked for cleanup.
  final String? orphanedAnonymousUid;
}

enum PhoneUpgradePath {
  /// Clean linkWithCredential. Anonymous UID is preserved.
  /// SAD Â§4 Flow 1.
  happyPath,

  /// credential-already-in-use collision. Existing phone-verified UID
  /// signed into. Anonymous state migrated via Cloud Function. Orphan
  /// marked for cleanup. SAD Â§4 Flow 4.
  collisionMerger,
}

/// The coordinator itself.
class PhoneUpgradeCoordinator {
  PhoneUpgradeCoordinator({
    required AuthProvider authProvider,
    required CustomerRepo customerRepo,
    StateMigrationCaller? migrationCaller,
  })  : _authProvider = authProvider,
        _customerRepo = customerRepo,
        _migrationCaller = migrationCaller ?? const NoopStateMigrationCaller();

  final AuthProvider _authProvider;
  final CustomerRepo _customerRepo;
  final StateMigrationCaller _migrationCaller;
  static final Logger _log = Logger('PhoneUpgradeCoordinator');

  /// Upgrade the currently-signed-in anonymous user to phone-verified.
  ///
  /// Steps:
  ///   1. Confirm the phone OTP via AuthProvider. If the current session
  ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
  ///      internally so the UID is preserved (SAD Â§4 Flow 1).
  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
  ///      to the Customer Firestore doc per PRD I6.2 AC #3.
  ///   3. On [AuthCollisionException]: run the merger logic per SAD Â§4
  ///      Flow 4. AuthProviderFirebase has already resolved the collision
  ///      by signing into the existing phone-verified UID via the
  ///      Firebase SDK's e.credential pattern â€” the coordinator just
  ///      needs to migrate state and mark cleanup.
  ///
  /// Returns a [PhoneUpgradeResult] with the final user and the path taken.
  ///
  /// Throws [AuthException] for unrecoverable errors (invalid code, expired
  /// code, network). The caller (Sprint 5 commit screen) must surface those
  /// to the UI.
  ///
  /// **Consistency caveat (Sprint 2.1 code review finding C3):** if
  /// `markPhoneVerified` fails after `confirmPhoneVerification` succeeds,
  /// the user is phone-verified in Firebase Auth but the Customer Firestore
  /// doc is stale. Sprint 2 accepts this gap â€” Firebase Auth IS the source
  /// of truth for the auth tier, and the Customer doc is a denormalized
  /// mirror. Ops-side repair logic in v1.5 (S4.x) can detect drift and
  /// backfill. For now the Sprint 5 commit screen will see the AuthException
  /// and surface "phone verified but profile not saved â€” please retry" to
  /// the user.
  /// TODO(v1.5): add compensating retry via Riverpod persistence queue.
  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
    required String verificationId,
    required String otpCode,
    required String phoneE164,
  }) async {
    final sourceUser = _authProvider.currentUser;
    if (sourceUser == null) {
      throw const AuthException(
        AuthErrorCode.unknown,
        'upgradeAnonymousToPhone called with no signed-in user',
      );
    }
    if (!sourceUser.isAnonymous) {
      _log.warning(
        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
        'â€” this indicates a UI flow bug. Proceeding anyway (link will fail or be no-op).',
      );
    }

    try {
      // Happy path: linkWithCredential preserves the UID (SAD Â§4 Flow 1).
      final linkedUser = await _authProvider.confirmPhoneVerification(
        verificationId,
        otpCode,
      );

      // PRD I6.2 AC #3: write the upgrade stamp to the Customer doc.
      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);

      _log.info(
        'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
      );
      return PhoneUpgradeResult(
        user: linkedUser,
        path: PhoneUpgradePath.happyPath,
      );
    } on AuthCollisionException catch (collision) {
      // SAD Â§4 Flow 4 â€” collision merger. AuthProviderFirebase has
      // already recovered by signing into the destination UID via
      // e.credential + signInWithCredential. The exception carries the
      // resolved destination user + the original anonymous source UID.
      _log.info(
        'collision detected: source=${collision.sourceAnonymousUid} '
        'dest=${collision.destinationUser.uid} â€” running merger',
      );

      final sourceUid = collision.sourceAnonymousUid;
      final destUser = collision.destinationUser;

      // Step 1: migrate Decision Circle membership + Project drafts +
      // chat thread participation via the joinDecisionCircle Cloud
      // Function. For Sprint 2 this is a NoopStateMigrationCaller that
      // logs intent only; real migration lands in Sprint 5â€“6.
      //
      // If migration fails, we do NOT mark the source for cleanup â€”
      // leaving the source doc intact means a human operator can
      // inspect and repair. We also do NOT mark the dest phone-verified
      // because the migration is the precondition for the dest being
      // a valid target.
      await _migrationCaller.migrateState(
        sourceUid: sourceUid,
        destUid: destUser.uid,
      );

      // Step 2: write phone stamp to the destination customer doc. Per
      // review finding C4, this MUST succeed before we mark the source
      // for cleanup â€” otherwise a failed dest-write would orphan the
      // source with no cleanup recovery path.
      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);

      // Step 3: mark the orphaned anonymous customer doc for cleanup.
      // Only reached if BOTH steps 1 and 2 succeeded â€” any earlier
      // failure surfaces to the caller before we touch the source doc.
      await _customerRepo.markForCleanup(sourceUid);

      _log.info(
        'phone upgrade collision merger complete: sourceUid=$sourceUid '
        'destUid=${destUser.uid} phone=$phoneE164',
      );

      return PhoneUpgradeResult(
        user: destUser,
        path: PhoneUpgradePath.collisionMerger,
        orphanedAnonymousUid: sourceUid,
      );
    }
  }
}

/// Analytics event name for the upgrade path taken â€” wired by the caller
/// (Sprint 5 commit screen) via `Observability.analytics.logEvent`.
///
/// Note: these are not in [AnalyticsEvents] because they're sub-events of
/// `auth_phone_verified` which IS in the canonical set. The caller fires
/// the canonical event + this as a parameter.
class PhoneUpgradeAnalyticsParams {
  PhoneUpgradeAnalyticsParams._();

  static const String paramPath = 'upgrade_path';
  static const String valueHappyPath = 'happy';
  static const String valueCollisionMerger = 'collision';

  /// Convenience: build the params map for a given [PhoneUpgradeResult].
  static Map<String, Object> forResult(PhoneUpgradeResult result) {
    return <String, Object>{
      paramPath: switch (result.path) {
        PhoneUpgradePath.happyPath => valueHappyPath,
        PhoneUpgradePath.collisionMerger => valueCollisionMerger,
      },
      if (result.orphanedAnonymousUid != null)
        'orphaned_uid': result.orphanedAnonymousUid!,
    };
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1028ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; $start=780; $end=890; for($i=$start;$i -le $end;$i++){ '"'{0,5}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 825ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function shopIdMatches|function callerShopId|function isAnonymous|function isPhoneVerified|function shopIsWritable" -Context 0,15' in C:\Alok\Business Projects\Almira-Project
 succeeded in 787ms:

> firestore.rules:24:    function isAnonymous() {
  firestore.rules:25:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
  firestore.rules:26:    }
  firestore.rules:27:
> firestore.rules:28:    function isPhoneVerified() {
  firestore.rules:29:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
  firestore.rules:30:    }
  firestore.rules:31:
  firestore.rules:32:    function isGoogleSignedIn() {
  firestore.rules:33:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
  firestore.rules:34:    }
  firestore.rules:35:
  firestore.rules:36:    // Phase 5B: defensive read of the shopId custom claim.
  firestore.rules:37:    //
  firestore.rules:38:    // Firestore rules `Map.foo` member-access THROWS when the key is absent
  firestore.rules:39:    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
  firestore.rules:40:    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
  firestore.rules:41:    // /projects create rule is documented as allowing them. Returning null
  firestore.rules:42:    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  firestore.rules:43:    // anonymous users instead of erroring and forcing the rule into deny.
> firestore.rules:45:    function callerShopId() {
  firestore.rules:46:      return request.auth.token.get('shopId', null);
  firestore.rules:47:    }
  firestore.rules:48:
  firestore.rules:49:    function callerRole() {
  firestore.rules:50:      return request.auth.token.role;
  firestore.rules:51:    }
  firestore.rules:52:
  firestore.rules:53:    // True when the caller's shopId claim matches the target shopId, OR the
  firestore.rules:54:    // caller is a customer (anonymous OR phone-verified) without a shopId
  firestore.rules:55:    // claim. Customers are the documented missing-claim path: only operators
  firestore.rules:56:    // (bhaiya/beta/munshi) receive a shopId custom claim — issued by
  firestore.rules:57:    // provisionNewShop / signupNewOperator. Customers — both anonymous
  firestore.rules:58:    // pre-OTP (PRD P2.1) and returning phone-verified — never get a claim;
  firestore.rules:59:    // they identify themselves via `customerUid == auth.uid` on the document
  firestore.rules:60:    // itself, enforced by the per-collection rules above this layer.
> firestore.rules:101:    function shopIdMatches(shopId) {
  firestore.rules:102:      return hasShopId(request.resource.data)
  firestore.rules:103:          && request.resource.data.shopId == shopId;
  firestore.rules:104:    }
  firestore.rules:105:
  firestore.rules:106:    // App Check enforcement: callable Cloud Functions enforce it via
  firestore.rules:107:    // `enforceAppCheck: true` in their onCall options (functions/src/
  firestore.rules:108:    // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
  firestore.rules:109:    // Storage, App Check enforcement must be toggled on in the Firebase
  firestore.rules:110:    // Console (Project Settings → App Check); the rule layer additionally
  firestore.rules:111:    // gates writes via the shopId token claim issued through auth flows.
  firestore.rules:112:
  firestore.rules:113:    // -------------------------------------------------------------------------
  firestore.rules:114:    // Shop lifecycle write-freeze helper (SAD §6 v1.0.4 + ADR-013 + R16/DPDP)
  firestore.rules:115:    // -------------------------------------------------------------------------
  firestore.rules:116:    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
> firestore.rules:123:    function shopIsWritable(shopId) {
  firestore.rules:124:      return exists(/databases/$(database)/documents/shops/$(shopId))
  firestore.rules:125:          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 
'active';
  firestore.rules:126:    }
  firestore.rules:127:
  firestore.rules:128:    // -------------------------------------------------------------------------
  firestore.rules:129:    // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
  firestore.rules:130:    // -------------------------------------------------------------------------
  firestore.rules:131:
  firestore.rules:132:    function isOperatorOf(shopId) {
  firestore.rules:133:      return isShopOperator(shopId);
  firestore.rules:134:    }
  firestore.rules:135:
  firestore.rules:136:    function isCustomerOf(shopId) {
  firestore.rules:137:      return isShopMember(shopId)
  firestore.rules:138:          && (isAnonymous() || isPhoneVerified());



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; 1..110 | % { '"'{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 624ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\firestore_backup.ts" in C:\Alok\Business Projects\Almira-Project
 succeeded in 947ms:
// =============================================================================
// firestoreBackup â€” Sprint A (prod-readiness gate A9, drift Â§15.2.X).
//
// Scheduled daily at 04:00 IST. Triggers a managed Firestore export of every
// collection in the (default) database to a per-environment GCS bucket:
//
//   gs://{projectId}-firestore-backups/{YYYY-MM-DD}/
//
// The export is async â€” `exportDocuments()` returns a long-running operation
// (LRO); we log the operation name and return. The actual export completion
// is observable via the GCS bucket and `gcloud firestore operations list`.
//
// On every run we write an audit row to:
//   /system/firestore_backups/history/{auto}
//
// shape:
//   success â†’
//     { startedAt, completedAt, durationMs, outputUri, operationName,
//       projectId, executedByUid: 'system_firestore_backup' }
//   failure â†’
//     { startedAt, failedAt, durationMs, error, projectId,
//       executedByUid: 'system_firestore_backup' }
//
// Why v1.FirestoreAdminClient (not admin.firestore().exportDocuments)?
//   The data-plane Firestore client (firebase-admin/firestore default export)
//   has no exportDocuments method. Codex 2026-05-06 verified the idiomatic
//   path is the Admin client at firebase-admin/firestore.v1.FirestoreAdminClient
//   â€” same package, but the LRO surface. See docs/runbook/disaster_recovery.md
//   for the restore drill (RTO=4h, RPO=24h).
//
// Required IAM (one-time per environment, see staging-setup.md Step 5.7):
//   - Cloud Functions runtime SA: roles/datastore.importExportAdmin on project
//   - Firestore service agent: roles/storage.admin on the backups bucket
// =============================================================================

import * as admin from 'firebase-admin';
import { v1 } from 'firebase-admin/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { logger } from 'firebase-functions/v2';

const SYSTEM_UID = 'system_firestore_backup';
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'firestore_backups';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';

/**
 * Resolve the GCP project ID at runtime. Cloud Functions Gen 2 sets
 * GCLOUD_PROJECT automatically; GCP_PROJECT is the legacy fallback.
 * Throws if neither is set â€” refusing to silently back up to a wrong bucket.
 */
function resolveProjectId(): string {
  const projectId =
    process.env.GCLOUD_PROJECT ||
    process.env.GCP_PROJECT ||
    process.env.FIREBASE_PROJECT_ID;
  if (!projectId) {
    throw new Error(
      'firestoreBackup: cannot resolve GCP project ID â€” none of ' +
        'GCLOUD_PROJECT / GCP_PROJECT / FIREBASE_PROJECT_ID are set.',
    );
  }
  return projectId;
}

/**
 * Format a Date as YYYY-MM-DD in UTC. The schedule runs at 04:00 IST so the
 * UTC date is stable for the day's run (~22:30 UTC of the previous day).
 * Using IST date keeps the bucket prefix aligned with operator-facing dates.
 */
function dateKeyIst(now: Date): string {
  // 04:00 IST = 22:30 UTC previous day. Add IST offset (+5:30) to derive
  // the local date deterministically.
  const istMs = now.getTime() + (5 * 60 + 30) * 60 * 1000;
  const ist = new Date(istMs);
  return `${ist.getUTCFullYear()}-${String(ist.getUTCMonth() + 1).padStart(2, '0')}-${String(ist.getUTCDate()).padStart(2, '0')}`;
}

export const firestoreBackup = onSchedule(
  {
    schedule: '0 4 * * *',
    timeZone: 'Asia/Kolkata',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 540, // export RPC is fast; LRO completes async.
    retryCount: 0,
  },
  async () => {
    const startedAt = new Date();
    const startedMs = startedAt.getTime();
    const db = admin.firestore();

    let projectId: string;
    try {
      projectId = resolveProjectId();
    } catch (err) {
      logger.error('firestoreBackup: project ID resolution failed', {
        error: err instanceof Error ? err.message : String(err),
      });
      // Best-effort audit row even when projectId is unknown.
      try {
        await db
          .collection(AUDIT_COLLECTION)
          .doc(AUDIT_DOC_ID)
          .collection(AUDIT_HISTORY_SUBCOLLECTION)
          .add({
            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
            failedAt: admin.firestore.FieldValue.serverTimestamp(),
            durationMs: Date.now() - startedMs,
            error: err instanceof Error ? err.message : String(err),
            executedByUid: SYSTEM_UID,
          });
      } catch (writeErr) {
        logger.error('firestoreBackup: audit write also failed', {
          error: writeErr instanceof Error ? writeErr.message : String(writeErr),
        });
      }
      return;
    }

    const dateKey = dateKeyIst(startedAt);
    const outputUri = `gs://${projectId}-firestore-backups/${dateKey}`;

    logger.info('firestoreBackup: starting export', {
      projectId,
      outputUri,
      startedAt: startedAt.toISOString(),
    });

    try {
      const client = new v1.FirestoreAdminClient();
      const databaseName = client.databasePath(projectId, '(default)');

      const [operation] = await client.exportDocuments({
        name: databaseName,
        outputUriPrefix: outputUri,
        collectionIds: [], // empty = all collection groups
      });

      const completedAt = new Date();
      const durationMs = completedAt.getTime() - startedMs;
      const operationName = operation.name ?? '';

      logger.info('firestoreBackup: export operation submitted', {
        projectId,
        outputUri,
        operationName,
        durationMs,
      });

      await db
        .collection(AUDIT_COLLECTION)
        .doc(AUDIT_DOC_ID)
        .collection(AUDIT_HISTORY_SUBCOLLECTION)
        .add({
          startedAt: admin.firestore.Timestamp.fromDate(startedAt),
          completedAt: admin.firestore.Timestamp.fromDate(completedAt),
          durationMs,
          outputUri,
          operationName,
          projectId,
          executedByUid: SYSTEM_UID,
        });
    } catch (err) {
      const failedAt = new Date();
      const durationMs = failedAt.getTime() - startedMs;
      const errorMessage = err instanceof Error ? err.message : String(err);

      logger.error('firestoreBackup: export failed', {
        projectId,
        outputUri,
        durationMs,
        error: errorMessage,
      });

      try {
        await db
          .collection(AUDIT_COLLECTION)
          .doc(AUDIT_DOC_ID)
          .collection(AUDIT_HISTORY_SUBCOLLECTION)
          .add({
            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
            failedAt: admin.firestore.Timestamp.fromDate(failedAt),
            durationMs,
            outputUri,
            error: errorMessage,
            projectId,
            executedByUid: SYSTEM_UID,
          });
      } catch (writeErr) {
        logger.error('firestoreBackup: audit write failed after export failure', {
          error: writeErr instanceof Error ? writeErr.message : String(writeErr),
        });
      }
    }
  },
);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\lib\\breach_notifier.ts" in C:\Alok\Business Projects\Almira-Project
 succeeded in 638ms:
// =============================================================================
// breach_notifier.ts â€” prod-readiness gate A11, drift Â§15.3.I.
//
// Wires the actual paging surface that `multi_tenant_breach_response.md`
// always assumed existed: when the multi-tenant audit flags violations, send
// a bilingual (per FCM convention) push to every operator across the
// affected shops, and persist the alert under
// /system/breach_alerts/history/{auto} for replayability.
//
// Why a lib not an index.ts export:
//   This is a helper consumed by multi_tenant_audit.ts. It is not deployed
//   on its own surface (no scheduler, no callable). Mirrors the structure of
//   functions/src/lib/hmac_join_token.ts.
//
// FCM strategy:
//   Per-token send loop (mirrors shop_deactivation_sweep.ts:159-192) rather
//   than sendEachForMulticast â€” operator pools are small, stale-token errors
//   are common, and per-token failure isolation lets the audit complete even
//   when half the tokens are dead. Bonus: same pattern, no new dependency.
//
// Audit row shape (under /system/breach_alerts/history/{auto}):
//   sentAt, violationCount, violations (capped at 100), shopIds, tokensSent,
//   tokensFailed, executedByUid='system_breach_notifier'.
// =============================================================================

import * as admin from 'firebase-admin';
import { logger } from 'firebase-functions/v2';

const SYSTEM_UID = 'system_breach_notifier';
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'breach_alerts';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';

export interface AuditViolation {
  shopId: string;
  type: string;
  subcollection?: string;
  documentId?: string;
  details?: string;
}

export interface BreachAlertResult {
  tokensSent: number;
  tokensFailed: number;
  alertDocId: string;
}

/// Collect the de-duplicated set of operator FCM tokens across the affected
/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
/// Per-shop read failures are logged and skipped so one bad shop never blocks
/// the alert.
async function collectOperatorTokens(
  db: admin.firestore.Firestore,
  shopIds: string[],
): Promise<string[]> {
  const tokens = new Set<string>();
  for (const shopId of shopIds) {
    try {
      const opsSnap = await db
        .collection('shops')
        .doc(shopId)
        .collection('operators')
        .get();
      for (const opDoc of opsSnap.docs) {
        const t = opDoc.data().fcmToken;
        if (typeof t === 'string' && t.length > 0) {
          tokens.add(t);
        }
      }
    } catch (err) {
      logger.warn('breach_notifier: failed to read operators for shop', {
        shopId,
        error: err instanceof Error ? err.message : String(err),
      });
    }
  }
  return Array.from(tokens);
}

async function sendToTokens(
  tokens: string[],
  notification: { title: string; body: string },
  data: Record<string, string>,
): Promise<{ sent: number; failed: number }> {
  let sent = 0;
  let failed = 0;
  for (const token of tokens) {
    try {
      await admin.messaging().send({ token, notification, data });
      sent++;
    } catch (err) {
      failed++;
      logger.warn('breach_notifier: FCM send failed', {
        error: err instanceof Error ? err.message : String(err),
      });
    }
  }
  return { sent, failed };
}

/// Sends a cross-tenant breach FCM page to all operators in the affected
/// shops and writes an audit row. Audit-write failures are logged but do not
/// throw â€” the caller (multi_tenant_audit) must complete its sweep.
export async function sendBreachAlert(
  violations: AuditViolation[],
  shopIds: string[],
): Promise<BreachAlertResult> {
  const db = admin.firestore();
  const sentAt = new Date();
  const dedupedShopIds = Array.from(new Set(shopIds));

  const tokens = await collectOperatorTokens(db, dedupedShopIds);

  const notification = {
    title: 'Yugma Dukaan: cross-tenant breach detected',
    body: `${violations.length} violation${violations.length === 1 ? '' : 's'} flagged across ${dedupedShopIds.length} shop${dedupedShopIds.length === 1 ? '' : 's'}`,
  };
  const data: Record<string, string> = {
    type: 'breach_alert',
    date: sentAt.toISOString(),
    violationCount: String(violations.length),
  };

  const { sent: tokensSent, failed: tokensFailed } = await sendToTokens(
    tokens,
    notification,
    data,
  );

  if (tokens.length === 0) {
    logger.warn(
      'breach_notifier: no operator FCM tokens discovered â€” alert is audit-only',
      { shopIds: dedupedShopIds, violationCount: violations.length },
    );
  }

  let alertDocId = '';
  try {
    const alertRef = await db
      .collection(AUDIT_COLLECTION)
      .doc(AUDIT_DOC_ID)
      .collection(AUDIT_HISTORY_SUBCOLLECTION)
      .add({
        sentAt: admin.firestore.Timestamp.fromDate(sentAt),
        violationCount: violations.length,
        violations: violations.slice(0, 100),
        shopIds: dedupedShopIds,
        tokensSent,
        tokensFailed,
        executedByUid: SYSTEM_UID,
      });
    alertDocId = alertRef.id;
  } catch (err) {
    logger.error('breach_notifier: failed to write audit row', {
      error: err instanceof Error ? err.message : String(err),
    });
  }

  return { tokensSent, tokensFailed, alertDocId };
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\shop_deactivation_sweep.ts -TotalCount 240" in C:\Alok\Business Projects\Almira-Project
 succeeded in 610ms:
// =============================================================================
// shopDeactivationSweep â€” Sprint 6, ADR-013 DPDP compliance.
//
// Scheduled daily at 02:00 IST. Manages shop lifecycle transitions:
//
//   1. deactivating â†’ purgeScheduled (after 30-day grace period)
//      - Cancels active projects (draft/negotiating/committed â†’ cancelled)
//      - Freezes open udhaar ledgers
//      - Sets dpdpRetentionUntil = now + 180 days
//      - Sends bilingual (Devanagari + English) FCM to customers with
//        open udhaar + the operator (best-effort â€” see MT-2 caveat).
//
//   2. purgeScheduled â†’ purged (after dpdpRetentionUntil expires)
//      - Anonymizes PII fields
//      - Sets shopLifecycle to 'purged'
//      - Sends final bilingual FCM "data has been removed".
//
// Audit trail at /system/deactivation_sweeps/history/{auto-id}.
// Batch writes in 500-doc chunks per kill_switch.ts pattern.
//
// Drifts addressed:
//   Â§15.1.D â€” GRACE_PERIOD_MS bumped from 24h to 30 days to match the
//     SAD/Five-Truths posture. A shopkeeper who clicks deactivate by
//     mistake at 11 PM gets 30 days (not 24h) to undo before the
//     irreversible purge is scheduled. Recommended default; founder
//     can ratify or override (see docs/architecture-source-of-truth.md
//     Â§15.1.D).
//   Â§15.1.E â€” bilingual FCM dispatch added on both lifecycle transitions.
//     Best-effort: customer FCM tokens come from open udhaar ledgers
//     (the only place customer tokens currently land in Firestore today â€”
//     see drift MT-2 / Â§15.2.L tracking the missing customer-app
//     getToken() registration path). Operator FCM token comes from the
//     operators doc if present.
// =============================================================================

import * as admin from 'firebase-admin';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { logger } from 'firebase-functions/v2';

/// Constants.
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'deactivation_sweeps';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';
const SYSTEM_UID = 'system_deactivation_sweep';
const BATCH_SIZE = 500;

/// 30 days in milliseconds â€” DPDP grace per Â§15.1.D resolution.
const GRACE_PERIOD_MS = 30 * 24 * 60 * 60 * 1000;

/// 180 days in milliseconds (DPDP retention).
const DPDP_RETENTION_MS = 180 * 24 * 60 * 60 * 1000;

/// Project statuses that should be cancelled on deactivation.
const CANCELLABLE_STATUSES = ['draft', 'negotiating', 'committed'];

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Bilingual notification templates (drift Â§15.1.E).
// Devanagari source (per ADR-008 â€” Hindi is canonical) + concatenated
// English fallback. Single FCM payload per recipient â€” cheaper than
// language-specific deliveries; both lines render in the notification body.
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

interface BilingualMessage {
  title: string;
  body: string;
}

function deactivatingToPurgeScheduledMessage(brandName: string): BilingualMessage {
  return {
    title: `${brandName} â€” à¤¦à¥à¤•à¤¾à¤¨ à¤¬à¤‚à¤¦ à¤¹à¥‹ à¤°à¤¹à¥€ à¤¹à¥ˆ`,
    // "180 à¤¦à¤¿à¤¨ à¤®à¥‡à¤‚ à¤†à¤ªà¤•à¥€ à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤¹à¤Ÿà¤¾ à¤¦à¥€ à¤œà¤¾à¤à¤—à¥€à¥¤ à¤¬à¤•à¤¾à¤¯à¤¾ à¤¹à¥‹ à¤¤à¥‹ à¤ªà¥‚à¤°à¤¾ à¤•à¤° à¤²à¥€à¤œà¤¿à¤à¥¤"
    // English: "Your data will be removed in 180 days. Settle any open
    //           transactions soon."
    body:
      '180 à¤¦à¤¿à¤¨ à¤®à¥‡à¤‚ à¤†à¤ªà¤•à¥€ ' +
      'à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤¹à¤Ÿà¤¾ ' +
      'à¤¦à¥€ à¤œà¤¾à¤à¤—à¥€à¥¤ à¤¬à¤•à¤¾' +
      'à¤¯à¤¾ à¤¹à¥‹ à¤¤à¥‹ à¤ªà¥‚à¤°à¤¾ ' +
      'à¤•à¤° à¤²à¥€à¤œà¤¿à¤à¥¤' +
      '\n\n' +
      'Your data will be removed in 180 days. Settle any open transactions soon.',
  };
}

function purgeScheduledToPurgedMessage(brandName: string): BilingualMessage {
  return {
    title: `${brandName} â€” à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤¹à¤Ÿà¤¾ à¤¦à¥€ à¤—à¤ˆ`,
    // "DPDP à¤•à¤¾à¤¨à¥‚à¤¨ à¤•à¥‡ à¤…à¤¨à¥à¤¸à¤¾à¤° à¤†à¤ªà¤•à¥€ à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤…à¤¬ à¤¹à¤®à¤¾à¤°à¥‡ à¤ªà¤¾à¤¸ à¤¨à¤¹à¥€à¤‚ à¤¹à¥ˆà¥¤"
    // English: "Per the DPDP Act, your data has been permanently removed."
    body:
      'DPDP à¤•à¤¾à¤¨à¥‚à¤¨ à¤•à¥‡ à¤…à¤¨à¥' +
      'à¤¸à¤¾à¤° à¤†à¤ªà¤•à¥€ à¤œà¤¾à¤¨à¤•' +
      'à¤¾à¤°à¥€ à¤…à¤¬ à¤¹à¤®à¤¾à¤°à¥‡ ' +
      'à¤ªà¤¾à¤¸ à¤¨à¤¹à¥€à¤‚ à¤¹à¥ˆà¥¤' +
      '\n\n' +
      'Per the DPDP Act, your data has been permanently removed.',
  };
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Best-effort FCM token discovery + bilingual send.
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

/// Returns the de-duplicated set of customer FCM tokens for a shop, sourced
/// from `customerFcmToken` fields on the shop's udhaar ledgers (the only
/// location customer tokens currently land â€” see drift Â§15.2.L / MT-2).
async function collectCustomerFcmTokens(
  db: admin.firestore.Firestore,
  shopId: string,
  openOnly = false,
): Promise<string[]> {
  const ledgersSnap = await db
    .collection('shops')
    .doc(shopId)
    .collection('udhaarLedger')
    .get();
  const tokens = new Set<string>();
  for (const ledgerDoc of ledgersSnap.docs) {
    const data = ledgerDoc.data();
    // When openOnly=true, skip ledgers that are closed. An open ledger
    // either has closedAt == null OR has no closedAt field at all (docs
    // created before explicit null was set on creation). Both are "open".
    // Firestore .where('closedAt', '==', null) would miss documents
    // where the field is absent entirely, so we filter in-code instead.
    if (openOnly && data.closedAt != null) {
      continue;
    }
    const t = data.customerFcmToken;
    if (typeof t === 'string' && t.length > 0) {
      tokens.add(t);
    }
  }
  return Array.from(tokens);
}

/// Best-effort lookup of operator FCM tokens. Operator doc may carry
/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
/// gap). Today this typically returns [].
async function collectOperatorFcmTokens(
  db: admin.firestore.Firestore,
  shopId: string,
): Promise<string[]> {
  const opsSnap = await db
    .collection('shops')
    .doc(shopId)
    .collection('operators')
    .get();
  const tokens = new Set<string>();
  for (const opDoc of opsSnap.docs) {
    const t = opDoc.data().fcmToken;
    if (typeof t === 'string' && t.length > 0) {
      tokens.add(t);
    }
  }
  return Array.from(tokens);
}

/// Sends a bilingual FCM payload to a list of tokens. Returns the number of
/// successful sends. Errors per-token are logged but do not abort the batch.
async function sendBilingualFcm(
  tokens: string[],
  message: BilingualMessage,
  context: { shopId: string; transition: string },
): Promise<number> {
  if (tokens.length === 0) {
    return 0;
  }
  let sent = 0;
  for (const token of tokens) {
    try {
      await admin.messaging().send({
        token,
        notification: { title: message.title, body: message.body },
        data: {
          shopId: context.shopId,
          transition: context.transition,
        },
      });
      sent++;
    } catch (err) {
      // Stale tokens (registration-token-not-registered) are common when
      // a customer reinstalls the app. Don't escalate; just count and
      // continue.
      logger.warn('Deactivation FCM send failed', {
        shopId: context.shopId,
        transition: context.transition,
        error: err instanceof Error ? err.message : String(err),
      });
    }
  }
  return sent;
}

export const shopDeactivationSweep = onSchedule(
  {
    schedule: '0 2 * * *',
    timeZone: 'Asia/Kolkata',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 60,
    retryCount: 0,
  },
  async () => {
    const db = admin.firestore();
    const now = Date.now();

    logger.info('shopDeactivationSweep: sweep started');

    let transitioned = 0;
    let purged = 0;
    let projectsCancelled = 0;
    let ledgersFrozen = 0;
    let notificationsSent = 0;
    const errors: string[] = [];

    // â”€â”€ Phase 1: deactivating â†’ purgeScheduled â”€â”€
    try {
      const deactivatingSnap = await db
        .collection('shops')
        .where('shopLifecycle', '==', 'deactivating')
        .get();

      for (const shopDoc of deactivatingSnap.docs) {
        const shopId = shopDoc.id;
        const data = shopDoc.data();

        try {
          // Check 24h grace period.
          const changedAt = data.shopLifecycleChangedAt;
          if (!changedAt) {
            logger.warn('Shop missing shopLifecycleChangedAt', { shopId });
            continue;
          }

          const changedMs =
            changedAt instanceof admin.firestore.Timestamp
              ? changedAt.toMillis()
              : typeof changedAt === 'number'
                ? changedAt
                : 0;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\multi_tenant_audit.ts" in C:\Alok\Business Projects\Almira-Project
 succeeded in 506ms:
// =============================================================================
// multiTenantAudit â€” Sprint 5, R9 sentinel.
//
// Scheduled weekly on Sunday at 03:00 IST. For each shop, scans known
// subcollections and verifies:
//
//   1. shopId field in subcollection documents matches the parent path segment
//   2. shop_0 synthetic docs exist and are unmutated
//
// Violations are logged to /system/audit_results/{YYYY-MM-DD}.
// =============================================================================

import * as admin from 'firebase-admin';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { logger } from 'firebase-functions/v2';

import { sendBreachAlert, AuditViolation } from './lib/breach_notifier';

/// Constants.
const SYSTEM_UID = 'system_multi_tenant_audit';

/// Threshold above which a breach auto-flips the kill-switch on every active
/// shop. Mirrors kill_switch.ts:flipKillSwitchFlags() exactly â€” same flags,
/// same per-shop subcollection path, but `updatedByUid` is system_multi_tenant_audit
/// so operators can distinguish a breach-triggered freeze from a budget
/// breach in the runtime flag's `updatedByUid` field.
///
/// 10 is one full screen of violations â€” anything beyond is a systemic
/// failure (mass shopId mismatch, broken seed, malicious script). Single
/// shop bugs sit at 1-2 and trip the FCM page only.
const KILL_SWITCH_VIOLATION_THRESHOLD = 10;
const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
const RUNTIME_FLAGS_DOC_ID = 'runtime';
const KILL_SWITCH_BATCH_SIZE = 500;

/// Known subcollections to audit for shopId consistency.
const AUDITABLE_SUBCOLLECTIONS = [
  'projects',
  'udhaarLedger',
  'inventory',
  'customers',
  'chatThreads',
  'operators',
  'voiceNotes',
  'curatedShortlists',
  'feedback',
];

/// Expected shape of the shop_0 synthetic sentinel document.
const SHOP_0_EXPECTED_FIELDS: Record<string, unknown> = {
  shopId: 'shop_0',
  synthetic: true,
};

interface Violation extends AuditViolation {
  // Narrows AuditViolation.type to the specific failure modes this CF emits.
  type: 'shopId_mismatch' | 'shop_0_missing' | 'shop_0_mutated';
}

export const multiTenantAudit = onSchedule(
  {
    schedule: '0 3 * * 0',       // Sunday 03:00.
    timeZone: 'Asia/Kolkata',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 60,
    retryCount: 0,
  },
  async () => {
    const db = admin.firestore();

    logger.info('multiTenantAudit: audit started');

    const violations: Violation[] = [];

    // Fetch all shops.
    const shopsSnap = await db.collection('shops').get();

    if (shopsSnap.empty) {
      logger.info('multiTenantAudit: no shops to audit');
      return;
    }

    for (const shopDoc of shopsSnap.docs) {
      const shopId = shopDoc.id;

      // â”€â”€ Check 1: Verify shopId field in subcollection documents â”€â”€
      for (const subcol of AUDITABLE_SUBCOLLECTIONS) {
        try {
          // Sample up to 100 docs per subcollection to stay within timeout.
          const subSnap = await db
            .collection('shops')
            .doc(shopId)
            .collection(subcol)
            .limit(100)
            .get();

          for (const subDoc of subSnap.docs) {
            const data = subDoc.data();
            if (data.shopId !== shopId) {
              violations.push({
                shopId,
                type: 'shopId_mismatch',
                subcollection: subcol,
                documentId: subDoc.id,
                details: `Expected shopId '${shopId}', found '${data.shopId}'`,
              });
            }
          }
        } catch (err) {
          logger.warn('Error auditing subcollection', {
            shopId,
            subcollection: subcol,
            error: err instanceof Error ? err.message : String(err),
          });
        }
      }

      // â”€â”€ Check 2: Verify shop_0 synthetic sentinel â”€â”€
      try {
        const shop0Ref = db.collection('shops').doc('shop_0');
        const shop0Snap = await shop0Ref.get();

        if (!shop0Snap.exists) {
          // Only log this once (when processing the first shop).
          if (shopDoc === shopsSnap.docs[0]) {
            violations.push({
              shopId: 'shop_0',
              type: 'shop_0_missing',
              details: 'shop_0 synthetic document does not exist',
            });
          }
        } else if (shopDoc === shopsSnap.docs[0]) {
          // Verify expected fields on first pass only.
          const data = shop0Snap.data() ?? {};
          for (const [key, expectedVal] of Object.entries(
            SHOP_0_EXPECTED_FIELDS,
          )) {
            if (data[key] !== expectedVal) {
              violations.push({
                shopId: 'shop_0',
                type: 'shop_0_mutated',
                details: `Field '${key}': expected '${expectedVal}', found '${data[key]}'`,
              });
            }
          }
        }
      } catch (err) {
        logger.warn('Error checking shop_0 sentinel', {
          error: err instanceof Error ? err.message : String(err),
        });
      }
    }

    // â”€â”€ Write audit results â”€â”€
    const today = new Date();
    const dateKey = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;

    try {
      await db
        .collection('system')
        .doc('audit_results')
        .collection(dateKey)
        .doc('summary')
        .set({
          auditedAt: admin.firestore.FieldValue.serverTimestamp(),
          shopsAudited: shopsSnap.size,
          violationCount: violations.length,
          violations: violations.slice(0, 100), // Cap stored violations.
          executedByUid: SYSTEM_UID,
        });
    } catch (err) {
      logger.error('Failed to write multi-tenant audit results', {
        error: err instanceof Error ? err.message : String(err),
      });
    }

    if (violations.length > 0) {
      logger.error('multiTenantAudit: violations found', {
        violationCount: violations.length,
        violations: violations.slice(0, 10),
      });

      // â”€â”€ A11 (drift Â§15.3.I): page operators on every breach â”€â”€
      // Previous behaviour: violations only logger.error'd. Nobody was paged.
      // Now: FCM to every operator across the affected shops + audit row at
      // /system/breach_alerts/history/{auto}.
      const affectedShopIds = Array.from(new Set(violations.map((v) => v.shopId)));
      try {
        const result = await sendBreachAlert(violations, affectedShopIds);
        logger.warn('multiTenantAudit: breach alert dispatched', {
          violationCount: violations.length,
          affectedShopCount: affectedShopIds.length,
          tokensSent: result.tokensSent,
          tokensFailed: result.tokensFailed,
          alertDocId: result.alertDocId,
        });
      } catch (err) {
        logger.error('multiTenantAudit: breach alert dispatch failed', {
          error: err instanceof Error ? err.message : String(err),
        });
      }

      // â”€â”€ A11 part 2 (drift Â§15.3.I): auto kill-switch on systemic breach â”€â”€
      // Above threshold = mass mismatch / runaway script / malicious actor.
      // Flip firestoreWritesBlocked on every active shop so writes stop while
      // multi_tenant_breach_response.md runbook is followed. Pattern mirrors
      // kill_switch.ts:flipKillSwitchFlags() exactly â€” same flag doc, same
      // batch chunking â€” but updatedByUid lets operators distinguish source.
      if (violations.length > KILL_SWITCH_VIOLATION_THRESHOLD) {
        try {
          await flipKillSwitchOnBreach(db, shopsSnap.docs);
          logger.error(
            'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
            {
              violationCount: violations.length,
              threshold: KILL_SWITCH_VIOLATION_THRESHOLD,
              shopsFrozen: shopsSnap.size,
            },
          );
        } catch (err) {
          logger.error('multiTenantAudit: auto kill-switch flip failed', {
            error: err instanceof Error ? err.message : String(err),
          });
        }
      }
    } else {
      logger.info('multiTenantAudit: clean â€” no violations');
    }

    logger.info('multiTenantAudit: audit complete', {
      shopsAudited: shopsSnap.size,
      violationCount: violations.length,
    });
  },
);

/// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
/// shop's /shops/{shopId}/featureFlags/runtime doc. Mirrors kill_switch.ts
/// exactly except for `updatedByUid` (system_multi_tenant_audit instead of
/// system_kill_switch) so operators can attribute the flip to the breach
/// detector rather than a budget alert.
async function flipKillSwitchOnBreach(
  db: admin.firestore.Firestore,
  shopDocs: admin.firestore.QueryDocumentSnapshot[],
): Promise<void> {
  if (shopDocs.length === 0) return;
  const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
  for (let i = 0; i < shopDocs.length; i += KILL_SWITCH_BATCH_SIZE) {
    chunks.push(shopDocs.slice(i, i + KILL_SWITCH_BATCH_SIZE));
  }
  for (const chunk of chunks) {
    const batch = db.batch();
    for (const shopDoc of chunk) {
      const flagsRef = shopDoc.ref
        .collection(RUNTIME_FLAGS_SUBCOLLECTION)
        .doc(RUNTIME_FLAGS_DOC_ID);
      batch.set(
        flagsRef,
        {
          killSwitchActive: true,
          firestoreWritesBlocked: true,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedByUid: SYSTEM_UID,
        },
        { merge: true },
      );
    }
    await batch.commit();
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\kill_switch.ts | Select-Object -First 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 583ms:
// =============================================================================
// killSwitchOnBudgetAlert â€” PRD I6.8 + SAD v1.0.4 Â§7 Function 1.
//
// The Triple Zero safety rail (ADR-007). Subscribes to the Google Cloud
// Billing budget-alerts Pub/Sub topic and automatically disables billable
// operations when the $1/month Blaze budget cap is approached or breached.
//
// Per Brief Â§8 Constraint 3 + ADR-007: the $1 cap is a SAFETY RAIL against
// SMS pumping, runaway queries, or config errors â€” NOT an expected spend.
// Real operation at one-shop scale should cost $0.00 across an entire
// month. Any trigger of this function is an incident.
//
// Wiring (one-time setup per environment, not automated):
//
// 1. Cloud Billing console â†’ create budget at $1 USD on the Firebase
//    project's billing account.
// 2. Budget â†’ "Manage notifications" â†’ add Pub/Sub topic named
//    `budget-alerts` in the same GCP project.
// 3. Alert thresholds at 10% / 50% / 100% of budget.
// 4. Deploy this function: `firebase deploy --only functions --project
//    yugma-dukaan-dev`.
// 5. Verify the function is subscribed by inspecting the topic's
//    subscribers in Pub/Sub console.
//
// Documented in `docs/runbook/staging-setup.md` Â§6 + `docs/runbook/
// kill-switch-response.md` (Phase 2.x follow-up runbook).
//
// Test coverage: see `functions/test/kill_switch.test.ts`. The critical
// invariant is that 100% threshold writes the kill-switch flags to every
// active shop's `featureFlags/runtime` document within the function's
// 60-second timeout, honoring the PRD I6.7 AC #7 <5s client-propagation
// contract transitively via the onSnapshot listeners already shipped in
// Phase 1.3.
//
// Deploy history:
//   - 2026-04-11 initial deploy: failed at Cloud Build (IAM propagation race)
//   - 2026-04-11 rollback: clean
//   - 2026-04-12 redeploy with --force: successful
//   - 2026-04-12 follow-up redeploy: refresh runtime credentials post datastore.user IAM grant
//   - 2026-04-12 Firestore region migration: nam5 â†’ asia-south1 (Mumbai). DB deleted + recreated, rules redeployed, I6.8 sanity-tested clean.
// =============================================================================

import * as admin from 'firebase-admin';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { logger } from 'firebase-functions/v2';

/// Shape of the Cloud Billing budget alert payload (abbreviated â€” we only
/// consume the fields we need for threshold math).
///
/// Reference:
/// https://cloud.google.com/billing/docs/how-to/budgets-programmatic-notifications
interface BudgetAlertMessage {
  /// Budget display name (e.g., "yugma-dukaan-dev $1 cap").
  budgetDisplayName: string;
  /// Actual cost accrued in the current billing period, in USD.
  costAmount: number;
  /// Budgeted cost for the period, in USD.
  budgetAmount: number;
  /// Currency code (always 'USD' for our setup).
  currencyCode: string;
  /// Type of the alert â€” 'FORECASTED_SPEND' or 'ACTUAL_SPEND'.
  alertThresholdExceeded?: number;
}

/// Canonical runtime-flags document path per Phase 1.3
/// `KillSwitchListener` contract. Matches the deployed
/// `firestore.rules:featureFlags` sub-collection scope.
const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
const RUNTIME_FLAGS_DOC_ID = 'runtime';

/// Audit log path for budget alert history.
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'budget_alerts';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';

/// Audit trail UID â€” identifies kill-switch writes in the
/// `updatedByUid` field so operators can distinguish automatic flips
/// from manual Settings changes.
const KILL_SWITCH_AUDIT_UID = 'system_kill_switch';

/// Subscribes to the Cloud Billing budget-alerts Pub/Sub topic and
/// responds to threshold crossings.
///
/// Behavior:
///   - Always logs the alert to `/system/budget_alerts/history/{auto-id}`
///   - At â‰¥50% threshold: logs warning + (future) FCM notification to operators
///   - At â‰¥100% threshold: flips the kill-switch flags in every active
///     shop's `featureFlags/runtime` document:
///       - killSwitchActive â†’ true
///       - cloudinaryUploadsBlocked â†’ true
///       - firestoreWritesBlocked â†’ true
///       - otpAtCommitEnabled â†’ false
///       - authProviderStrategy â†’ 'upi_only'
///       - updatedAt â†’ serverTimestamp
///       - updatedByUid â†’ 'system_kill_switch'
///
/// The Phase 1.3 `KillSwitchListener` in lib_core reads these flags via
/// Firestore `onSnapshot` with <5s propagation, so adapter short-circuits
/// activate on customer devices within seconds of this function firing.
export const killSwitchOnBudgetAlert = onMessagePublished(
  {
    topic: 'budget-alerts',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 60,
    retry: false,
  },
  async (event) => {
    // Parse the Pub/Sub message. Cloud Billing publishes a base64-encoded
    // JSON payload; the Functions SDK exposes both the raw bytes and a
    // convenience `.json` accessor (v2 only).
    let payload: BudgetAlertMessage;
    try {
      const messageData = event.data.message.data;
      const decoded = Buffer.from(messageData, 'base64').toString('utf-8');
      payload = JSON.parse(decoded) as BudgetAlertMessage;
    } catch (err) {
      logger.error('Failed to parse budget alert payload', {
        error: err instanceof Error ? err.message : String(err),
        rawMessage: event.data.message.data,
      });
      // Do not re-throw â€” a malformed budget alert should not retry. The
      // error is logged and the function exits cleanly.
      return;
    }

    const { costAmount, budgetAmount, budgetDisplayName } = payload;

    if (typeof costAmount !== 'number' || typeof budgetAmount !== 'number') {
      logger.error('Budget alert missing numeric costAmount or budgetAmount', {
        payload,
      });
      return;
    }

    const thresholdPercent =
      budgetAmount > 0 ? (costAmount / budgetAmount) * 100 : 0;

    logger.warn('Budget alert received', {
      budgetDisplayName,
      costAmount,
      budgetAmount,
      thresholdPercent,
    });

    // Always record to audit history. Even sub-50% alerts are logged so the
    // ops team can spot cost trends.
    await writeAuditEntry(payload, thresholdPercent);

    if (thresholdPercent >= 50 && thresholdPercent < 100) {
      // Warning zone â€” log + notify, but do NOT flip flags yet. The
      // operator gets an early heads-up and can investigate before the
      // automatic kill fires.
      logger.warn(
        `Budget alert at ${thresholdPercent.toFixed(1)}% â€” approaching cap`,
        {
          budgetDisplayName,
          costAmount,
          budgetAmount,
        },
      );
      // Future: send FCM notification to operator devices via
      // admin.messaging().sendMulticast(...). For now, the Cloud Billing
      // email alerts handle the human notification side.
      return;
    }

    if (thresholdPercent >= 100) {
      logger.error('BUDGET CAP REACHED â€” flipping kill-switch flags', {
        budgetDisplayName,
        costAmount,
        budgetAmount,
      });
      await flipKillSwitchFlags();
      logger.error('Kill-switch activated across all shops');
      return;
    }

    // Sub-50% alerts are informational only â€” logged in audit above.
    logger.info(
      `Budget alert at ${thresholdPercent.toFixed(1)}% â€” informational`,
      {
        budgetDisplayName,
      },
    );
  },
);

/// Append an entry to the budget alerts audit trail. Idempotent at the
/// row level via `add()` (each invocation creates a new doc with an
/// auto-generated ID).
async function writeAuditEntry(
  payload: BudgetAlertMessage,
  thresholdPercent: number,
): Promise<void> {
  try {
    await admin
      .firestore()
      .collection(AUDIT_COLLECTION)
      .doc(AUDIT_DOC_ID)
      .collection(AUDIT_HISTORY_SUBCOLLECTION)
      .add({
        receivedAt: admin.firestore.FieldValue.serverTimestamp(),
        budgetDisplayName: payload.budgetDisplayName,
        costAmount: payload.costAmount,
        budgetAmount: payload.budgetAmount,
        thresholdPercent,
        currencyCode: payload.currencyCode,
      });
  } catch (err) {
    logger.error('Failed to write budget audit entry', {
      error: err instanceof Error ? err.message : String(err),
    });
    // Audit failure must not block the actual kill-switch flip. Swallow.
  }
}

/// Iterate every active shop and flip its `featureFlags/runtime` flags to
/// the kill-switch state. Uses a write batch per 500-shop chunk to respect
/// Firestore's batch size limit.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\kill_switch.ts | Select-Object -Skip 220 -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 651ms:
///
/// Chunk math: at shop #1 through shop #500 this completes in one batch.
/// Beyond shop #500 we chunk â€” but per Brief Â§11 vision we are still
/// ~50-200 shops at year 3, so chunking is future-proofing not immediate.
async function flipKillSwitchFlags(): Promise<void> {
  const db = admin.firestore();
  const shopsSnap = await db.collection('shops').get();

  if (shopsSnap.empty) {
    logger.warn('No shops to flip â€” kill-switch fired on empty tenant set');
    return;
  }

  const BATCH_SIZE = 500;
  const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
  for (let i = 0; i < shopsSnap.docs.length; i += BATCH_SIZE) {
    chunks.push(shopsSnap.docs.slice(i, i + BATCH_SIZE));
  }

  let totalFlipped = 0;
  for (const chunk of chunks) {
    const batch = db.batch();
    for (const shopDoc of chunk) {
      const flagsRef = shopDoc.ref
        .collection(RUNTIME_FLAGS_SUBCOLLECTION)
        .doc(RUNTIME_FLAGS_DOC_ID);
      batch.set(
        flagsRef,
        {
          killSwitchActive: true,
          cloudinaryUploadsBlocked: true,
          firestoreWritesBlocked: true,
          otpAtCommitEnabled: false,
          authProviderStrategy: 'upi_only',
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedByUid: KILL_SWITCH_AUDIT_UID,
        },
        { merge: true },
      );
    }
    await batch.commit();
    totalFlipped += chunk.length;
  }

  logger.error(`Kill-switch flipped for ${totalFlipped} shop(s)`);
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/join_decision_circle.ts functions/test/join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 557ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\src\\join_decision_circle.ts" in C:\Alok\Business Projects\Almira-Project
 succeeded in 994ms:
// =============================================================================
// joinDecisionCircle â€” Sprint 4, multi-device Decision Circle merge.
//
// HTTPS Callable (onCall). Migrates a customer from one Decision Circle
// identity to another within a shop. This covers the scenario where a
// family member (e.g. bhabhi) who was browsing on a separate device wants
// to merge into an existing customer's Decision Circle.
//
// Input: { sourceUid, destUid, shopId }
// Auth: caller must be sourceUid or an operator.
// Behavior: Firestore transaction to atomically:
//   1. Migrate Decision Circle membership document
//   2. Reassign Project.customerUid from source â†’ dest
//   3. Update ChatThread.participantUids arrays
// Returns: { success: true }
// =============================================================================

import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';

import { verifyJoinToken, JoinTokenPayload } from './lib/hmac_join_token';

/// Audit trail constants.
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'decision_circle_joins';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';
const SYSTEM_UID = 'system_join_decision_circle';

/// Firestore batch size limit.
const BATCH_SIZE = 500;

interface JoinDecisionCircleRequest {
  sourceUid: string;
  destUid: string;
  shopId: string;
  /**
   * Optional (Â§15.1.A / ADR-009 v1.0.3 + Codex P1-1 backwards-compat).
   * HMAC-SHA256 token minted by `generateWaMeLink`. When present and valid,
   * the token-verified path runs (existing behavior). When absent, falls back
   * to legacy SEC001 caller-uid-or-role check with a structured warning.
   * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
   */
  joinToken?: string;
}

export const joinDecisionCircle = onCall(
  {
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 30,
    // Â§15.1.C â€” server-side App Check enforcement. Rejects calls that
    // arrive without a valid App Check token; pairs with the client-side
    // FirebaseAppCheck.activate() in customer_app/shopkeeper_app main.dart.
    // Debug provider tokens are accepted in non-release builds.
    enforceAppCheck: true,
    // Â§15.1.A â€” HMAC join token verification. Wired via Firebase Secret
    // Manager: set with `firebase functions:secrets:set
    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  },
  async (request) => {
    // â”€â”€ Auth check â”€â”€
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Authentication required.');
    }

    const data = request.data as JoinDecisionCircleRequest;

    // â”€â”€ Input validation â”€â”€
    if (!data.sourceUid || typeof data.sourceUid !== 'string') {
      throw new HttpsError('invalid-argument', 'sourceUid is required.');
    }
    if (!data.destUid || typeof data.destUid !== 'string') {
      throw new HttpsError('invalid-argument', 'destUid is required.');
    }
    if (!data.shopId || typeof data.shopId !== 'string') {
      throw new HttpsError('invalid-argument', 'shopId is required.');
    }
    if (data.sourceUid === data.destUid) {
      throw new HttpsError(
        'invalid-argument',
        'sourceUid and destUid must be different.',
      );
    }
    const { sourceUid, destUid, shopId } = data;
    const callerUid = request.auth.uid;

    // Normalise joinToken â€” empty string counts as absent (Codex P1-1).
    const joinToken: string | undefined =
      typeof data.joinToken === 'string' && data.joinToken
        ? data.joinToken
        : undefined;

    // Hoisted so Phases 2 + 3 can scope queries to the token's projectId (Codex P1-2).
    let tokenPayload: JoinTokenPayload | undefined;

    if (joinToken) {
      // Â§15.1.A â€” Token-verified path. HMAC token verification + payload
      // binding check proves the token is unforged + unexpired, and that
      // it was minted FOR this specific request (matching shopId +
      // originalCustomerUid).
      const verifyResult = verifyJoinToken(joinToken);
      if (!verifyResult.ok) {
        logger.warn('joinDecisionCircle: token verification failed', {
          callerUid,
          shopId,
          sourceUid,
          destUid,
          error: verifyResult.error,
        });
        throw new HttpsError(
          'permission-denied',
          `Invalid join token (${verifyResult.error}).`,
        );
      }
      tokenPayload = verifyResult.payload!;
      if (tokenPayload.shopId !== shopId) {
        throw new HttpsError(
          'permission-denied',
          'Token shopId does not match request shopId.',
        );
      }
      if (tokenPayload.originalCustomerUid !== sourceUid) {
        throw new HttpsError(
          'permission-denied',
          'Token originalCustomerUid does not match request sourceUid.',
        );
      }
    } else {
      // Legacy fallback (Codex P1-1 backwards-compat) â€” joinToken absent.
      // HttpsCallableStateMigrationCaller calls without a token; this path
      // keeps mergers working until Sprint 5-6 when the flag flips on and
      // the client starts minting tokens. SEC001 + SEC002 guards still apply.
      logger.warn(
        'joinDecisionCircle: joinToken absent â€” falling back to legacy auth. ' +
          'Will require token when join_decision_circle_enabled flag ships in Sprint 5-6.',
        { callerUid, shopId, sourceUid, destUid },
      );
    }

    // SEC002: caller's shop claim must match the request shopId. Applies in
    // both token and legacy paths â€” ensures the caller's session is bound to
    // this shop even when the HMAC token isn't present to enforce it.
    const callerShopId = request.auth.token?.shopId;
    if (callerShopId !== shopId) {
      throw new HttpsError(
        'permission-denied',
        'Shop mismatch: caller does not belong to this shop.',
      );
    }

    const callerRole = request.auth.token?.role;
    const isOperator =
      callerRole === 'bhaiya' ||
      callerRole === 'beta' ||
      callerRole === 'munshi';

    if (joinToken) {
      // Token path: caller must be destUid (the joiner) or an operator.
      // The verified token is the primary authorization; this is defense in depth.
      if (callerUid !== destUid && !isOperator) {
        throw new HttpsError(
          'permission-denied',
          'Caller must be destUid (the joiner) or an operator.',
        );
      }
    } else {
      // Legacy path (SEC001): caller must be sourceUid or an operator.
      if (callerUid !== sourceUid && !isOperator) {
        throw new HttpsError(
          'permission-denied',
          'Caller must be sourceUid or an operator (legacy auth â€” joinToken absent).',
        );
      }
    }

    const db = admin.firestore();
    const shopRef = db.collection('shops').doc(shopId);

    logger.info('joinDecisionCircle: starting merge', {
      sourceUid,
      destUid,
      shopId,
      callerUid,
    });

    try {
      await db.runTransaction(async (txn) => {
        // Verify shop exists.
        const shopSnap = await txn.get(shopRef);
        if (!shopSnap.exists) {
          throw new HttpsError('not-found', `Shop '${shopId}' not found.`);
        }

        // â”€â”€ 1. Migrate Decision Circle membership â”€â”€
        // Token path (wa.me DC join): this is a PARTICIPANT ADD, not a full
        // account merger. sourceUid is NOT being deprecated â€” they are still a
        // valid customer with their own DC memberships and projects. Deleting
        // sourceMemberRef unconditionally would orphan other projects in the
        // same shop that weren't part of the shared link. Skip DC migration
        // entirely; the project + chatThread participant updates in Phases 2
        // and 3 are sufficient for the wa.me join use case.
        //
        // Legacy path (phone collision, no token): full account merge â€”
        // sourceUid is being deprecated. Move DC membership to destUid.
        if (!tokenPayload) {
          // A3 (drift Â§15.1.X): canonical collection is `decision_circles`
          // (snake_case plural â€” matches firestore.rules:920, customer-app
          // draft_controller.dart, persona_toggle.dart, and the cross-tenant
          // rules harness). Earlier `decisionCircle` (camelCase singular) was
          // a ghost-collection write â€” Admin SDK bypassed rules so runtime
          // succeeded, but no client read the path it produced.
          const sourceMemberRef = shopRef
            .collection('decision_circles')
            .doc(sourceUid);
          const destMemberRef = shopRef
            .collection('decision_circles')
            .doc(destUid);

          const sourceMemberSnap = await txn.get(sourceMemberRef);
          if (sourceMemberSnap.exists) {
            const memberData = sourceMemberSnap.data() ?? {};
            const destMemberSnap = await txn.get(destMemberRef);
            const existingDestData = destMemberSnap.exists
              ? destMemberSnap.data() ?? {}
              : {};

            txn.set(destMemberRef, {
              ...existingDestData,
              ...memberData,
              uid: destUid,
              mergedFrom: sourceUid,
              mergedAt: admin.firestore.FieldValue.serverTimestamp(),
              updatedByUid: SYSTEM_UID,
            });

            txn.delete(sourceMemberRef);
          }
        }
      });

      // â”€â”€ 2. Reassign Project.customerUid â”€â”€
      // Token path (wa.me DC join): SKIP. The token path is a participant
      // add â€” sourceUid remains the customer of record for their project.
      // Reassigning customerUid to destUid would break the `firestore.rules`
      // gate `resource.data.customerUid == request.auth.uid` for sourceUid,
      // locking the original customer out of their own order.
      //
      // Legacy path (phone collision, no token): full reassignment.
      // SEC003 fix: sequential batches, merged arrayRemove+arrayUnion.
      let projectsSnap: admin.firestore.QuerySnapshot | null = null;
      if (!tokenPayload) {
        const projectsQuery = shopRef
          .collection('projects')
          .where('customerUid', '==', sourceUid);
        projectsSnap = await projectsQuery.get();
      }

      if (projectsSnap && !projectsSnap.empty) {
        const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
        for (let i = 0; i < projectsSnap.docs.length; i += BATCH_SIZE) {
          chunks.push(projectsSnap.docs.slice(i, i + BATCH_SIZE));
        }

        for (const chunk of chunks) {
          const batch = db.batch();
          for (const projDoc of chunk) {
            batch.update(projDoc.ref, {
              customerUid: destUid,
              previousCustomerUid: sourceUid,
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
              updatedByUid: SYSTEM_UID,
            });
          }
          await batch.commit();
        }
      }

      // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
      // Codex P1-2: when a token is present, the thread to update is the one
      // whose threadId == tokenPayload.projectId. Since threadId == projectId
      // (architecture Â§6.1 â€” chatThread document ID == project document ID),
      // we fetch it directly by doc ID â€” no compound query, no index needed.
      // Legacy path (no token) still queries by participantUids array-contains.
      // updateThread helper â€” `replaceSource` controls whether sourceUid is
      // removed before destUid is added.
      //   Token path (participant add): replaceSource=false â†’ sourceUid stays,
      //     destUid is added. The original customer keeps chat access.
      //   Legacy path (account merge): replaceSource=true â†’ sourceUid removed,
      //     destUid takes over (existing behaviour).
      const updateThread = async (
        threadRef: admin.firestore.DocumentReference,
        threadData: admin.firestore.DocumentData,
        replaceSource: boolean,
      ): Promise<void> => {
        const currentParticipants: string[] = threadData.participantUids ?? [];
        const filtered = replaceSource
          ? currentParticipants.filter((uid: string) => uid !== sourceUid)
          : currentParticipants;
        const uniqueParticipants = [...new Set([...filtered, destUid])];
        const batch = db.batch();
        batch.update(threadRef, {
          participantUids: uniqueParticipants,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedByUid: SYSTEM_UID,
        });
        await batch.commit();
      };

      let threadsUpdated = 0;
      if (tokenPayload) {
        // Token path: direct fetch by projectId (no index required).
        const threadSnap = await shopRef
          .collection('chatThreads')
          .doc(tokenPayload.projectId)
          .get();
        if (!threadSnap.exists) {
          // A valid token whose projectId has no matching chatThread means the
          // project was deleted or the thread was never created. Surface an
          // explicit error rather than silently returning { success: true }.
          throw new HttpsError(
            'not-found',
            `chatThread for project '${tokenPayload.projectId}' not found.`,
          );
        }
        const threadData = threadSnap.data()!;
        const participants: string[] = threadData.participantUids ?? [];
        // Verify sourceUid is already a participant in this thread.
        // Prevents a malicious customer from adding themselves to
        // another customer's thread by guessing a projectId.
        if (!participants.includes(sourceUid)) {
          throw new HttpsError(
            'permission-denied',
            'sourceUid is not a participant in the target chatThread.',
          );
        }
        // Token path: ADD destUid, keep sourceUid (participant add, not merge).
        await updateThread(threadSnap.ref, threadData, /* replaceSource= */ false);
        threadsUpdated = 1;
      } else {
        // Legacy path: query by participantUids.
        const threadsSnap = await shopRef
          .collection('chatThreads')
          .where('participantUids', 'array-contains', sourceUid)
          .get();
        if (!threadsSnap.empty) {
          threadsUpdated = threadsSnap.size;
          const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
          for (let i = 0; i < threadsSnap.docs.length; i += BATCH_SIZE) {
            chunks.push(threadsSnap.docs.slice(i, i + BATCH_SIZE));
          }
          for (const chunk of chunks) {
            for (const threadDoc of chunk) {
              // Legacy path: REPLACE sourceUid with destUid (full account merge).
              await updateThread(threadDoc.ref, threadDoc.data(), /* replaceSource= */ true);
            }
          }
        }
      }

      // â”€â”€ Audit trail â”€â”€
      try {
        await db
          .collection(AUDIT_COLLECTION)
          .doc(AUDIT_DOC_ID)
          .collection(AUDIT_HISTORY_SUBCOLLECTION)
          .add({
            executedAt: admin.firestore.FieldValue.serverTimestamp(),
            sourceUid,
            destUid,
            shopId,
            callerUid,
            projectsReassigned: projectsSnap?.size ?? 0,
            threadsUpdated: threadsUpdated,
            executedByUid: SYSTEM_UID,
          });
      } catch (err) {
        logger.error('Failed to write decision circle audit entry', {
          error: err instanceof Error ? err.message : String(err),
        });
      }

      logger.info('joinDecisionCircle: merge complete', {
        sourceUid,
        destUid,
        shopId,
        projectsReassigned: projectsSnap?.size ?? 0,
        threadsUpdated: threadsUpdated,
      });

      return { success: true };
    } catch (err) {
      if (err instanceof HttpsError) {
        throw err;
      }
      logger.error('joinDecisionCircle: transaction failed', {
        sourceUid,
        destUid,
        shopId,
        error: err instanceof Error ? err.message : String(err),
      });
      throw new HttpsError(
        'internal',
        'Failed to merge Decision Circle membership.',
      );
    }
  },
);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "decision_?circles|decisionCircle|decision_circles" -n apps packages functions firestore.rules tools | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 725ms:
firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
firestore.rules:716:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
firestore.rules:967:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
firestore.rules:972:      match /decision_circles/{dcId} {
functions\test\join_decision_circle.test.ts:83:// writes to `decision_circles` (snake_case plural — matches firestore.rules
functions\test\join_decision_circle.test.ts:84:// and customer app), NOT the legacy `decisionCircle` ghost collection.
functions\test\join_decision_circle.test.ts:94:    if (sub === 'decisionCircle' || sub === 'decision_circles') {
functions\test\join_decision_circle.test.ts:290:  // Background: firestore.rules:920 matches `/decision_circles/{dcId}`
functions\test\join_decision_circle.test.ts:292:  // cross_tenant_integrity rules harness all use `decision_circles`. The
functions\test\join_decision_circle.test.ts:294:  // `decisionCircle` (camelCase singular) — a ghost collection that no rule
functions\test\join_decision_circle.test.ts:297:  // This test pins the canonical path. If anyone reverts to `decisionCircle`,
functions\test\join_decision_circle.test.ts:300:  describe('A3 — decision_circles canonical-path contract', () => {
functions\test\join_decision_circle.test.ts:301:    test('legacy phone collision merge writes to /shops/{shopId}/decision_circles, not /decisionCircle', async () => {
functions\test\join_decision_circle.test.ts:311:      expect(mockShopCollectionNames).toContain('decision_circles');
functions\test\join_decision_circle.test.ts:313:      expect(mockShopCollectionNames).not.toContain('decisionCircle');
functions\test\join_decision_circle.test.ts:317:      // 'decision_circles', doc DEST_UID).
functions\test\join_decision_circle.test.ts:321:      expect(writtenRef._collection).toBe('decision_circles');
functions\test\join_decision_circle.test.ts:327:      expect(deletedRef._collection).toBe('decision_circles');
functions\test\join_decision_circle.test.ts:354:      expect(mockShopCollectionNames).not.toContain('decision_circles');
functions\test\join_decision_circle.test.ts:355:      expect(mockShopCollectionNames).not.toContain('decisionCircle');
tools\src\cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:350:  'decision_circles',
tools\src\cross_tenant_integrity.test.ts:970:  // WS5.2 — decision_circles cross-tenant isolation (PR gate for shop #2)
tools\src\cross_tenant_integrity.test.ts:975:  describe('WS5.2 — decision_circles cross-tenant isolation', () => {
tools\src\cross_tenant_integrity.test.ts:976:    test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
tools\src\cross_tenant_integrity.test.ts:982:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:987:    test('shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)', async () => {
tools\src\cross_tenant_integrity.test.ts:993:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1002:    // /shops/{shopId}/decisionCircle (camelCase singular) on the legacy
tools\src\cross_tenant_integrity.test.ts:1004:    // customer app, this harness — uses /shops/{shopId}/decision_circles.
tools\src\cross_tenant_integrity.test.ts:1009:    //   1. The canonical `decision_circles` path is rules-enforced.
tools\src\cross_tenant_integrity.test.ts:1010:    //   2. The legacy `decisionCircle` path has NO matching rule and is
tools\src\cross_tenant_integrity.test.ts:1014:    //   3. Cross-tenant: shop_2 cannot read shop_1's decision_circles
tools\src\cross_tenant_integrity.test.ts:1017:    test('legacy /decisionCircle path has no matching rule — operator read is denied (default-deny)', async () => {
tools\src\cross_tenant_integrity.test.ts:1023:          .collection('decisionCircle') // camelCase singular — must NOT be allowed
tools\src\cross_tenant_integrity.test.ts:1028:    test('legacy /decisionCircle path has no matching rule — operator write is denied (default-deny)', async () => {
tools\src\cross_tenant_integrity.test.ts:1034:          .collection('decisionCircle')
tools\src\cross_tenant_integrity.test.ts:1043:    test('shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)', async () => {
tools\src\cross_tenant_integrity.test.ts:1049:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:1349:      // /projects, /chatThreads, /decision_circles.
tools\src\cross_tenant_integrity.test.ts:1792:  describe('Phase 1 — decision_circles: cross-tenant create + field allowlist', () => {
tools\src\cross_tenant_integrity.test.ts:1795:      // be able to pollute shop_0's decision_circles namespace.
tools\src\cross_tenant_integrity.test.ts:1798:        db.collection('shops').doc('shop_0').collection('decision_circles').add({
tools\src\cross_tenant_integrity.test.ts:1833:        db.doc('shops/shop_1/decision_circles/dc-greenpath').set({
tools\src\cross_tenant_integrity.test.ts:1860:        db.doc('shops/shop_1/decision_circles/proj-1').set({
tools\src\cross_tenant_integrity.test.ts:1889:        db.doc('shops/shop_1/decision_circles/proj-2').set({
tools\src\cross_tenant_integrity.test.ts:1917:        db.doc('shops/shop_1/decision_circles/proj-3').set({
tools\src\cross_tenant_integrity.test.ts:1945:        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
tools\src\cross_tenant_integrity.test.ts:1973:        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
tools\src\cross_tenant_integrity.test.ts:2001:        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
tools\src\cross_tenant_integrity.test.ts:2021:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2033:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2046:          .collection('decision_circles')
tools\src\cross_tenant_integrity.test.ts:2077:          .doc('shops/shop_1/decision_circles/dc-r2-read')
tools\src\cross_tenant_integrity.test.ts:2091:        db.doc('shops/shop_1/decision_circles/dc-r2-read').get(),
tools\src\cross_tenant_integrity.test.ts:2109:          .doc('shops/shop_1/decision_circles/dc-r2-upd')
tools\src\cross_tenant_integrity.test.ts:2123:        db.doc('shops/shop_1/decision_circles/dc-r2-upd').update({
tools\src\cross_tenant_integrity.test.ts:2144:          .doc('shops/shop_1/decision_circles/dc-r2-other')
tools\src\cross_tenant_integrity.test.ts:2160:        db.doc('shops/shop_1/decision_circles/dc-r2-other').get(),
packages\lib_core\README.md:81:- **Remote Config** (`remote_config_loader.dart`) — slow / cosmetic flags with 1-hour minimum fetch: `decisionCircleEnabled`, `guestModeEnabled`, `voiceSearchEnabled`, `arPlacementEnabled`, `defaultLocale`.
packages\lib_core\test\observability\observability_smoke_test.dart:41:        AnalyticsEvents.decisionCirclePersonaSwitched,
packages\lib_core\test\observability\observability_smoke_test.dart:81:        AnalyticsEvents.decisionCirclePersonaSwitched,
packages\lib_core\test\observability\observability_smoke_test.dart:105:        AnalyticsEvents.decisionCirclePersonaSwitched,
packages\lib_core\test\observability\observability_smoke_test.dart:121:        AnalyticsEvents.decisionCirclePersonaSwitched,
functions\src\join_decision_circle.ts:208:          // A3 (drift §15.1.X): canonical collection is `decision_circles`
functions\src\join_decision_circle.ts:211:          // rules harness). Earlier `decisionCircle` (camelCase singular) was
functions\src\join_decision_circle.ts:215:            .collection('decision_circles')
functions\src\join_decision_circle.ts:218:            .collection('decision_circles')
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:19:// Slow-changing cosmetic flags (`decisionCircleEnabled`, `guestModeEnabled`,
packages\lib_core\lib\src\feature_flags\remote_config_loader.dart:37:    FeatureFlags.decisionCircleEnabled: false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:34:  bool get decisionCircleEnabled =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:35:      _remoteConfig.getBool(FeatureFlags.decisionCircleEnabled);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:67:    this.decisionCircleEnabled = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:88:  bool decisionCircleEnabled;
packages\lib_core\lib\src\feature_flags\feature_flags.dart:31:  static const String decisionCircleEnabled = 'decision_circle_enabled';
packages\lib_core\lib\src\models\project_patch.dart:232:    String? decisionCircleId,
packages\lib_core\lib\src\models\project_patch.dart:259:    if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;
packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
packages\lib_core\lib\src\models\project.dart:109:    String? decisionCircleId,
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.
packages\lib_core\lib\src\models\decision_circle.dart:6:// Feature-flagged via `decisionCircleEnabled`.
packages\lib_core\lib\src\observability\analytics_events.dart:22:  static const String decisionCirclePersonaSwitched =
apps\customer_app\lib\features\project\draft_controller.dart:279:        .getBool(FeatureFlags.decisionCircleEnabled);
apps\customer_app\lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\models\\decision_circle.dart; "'$lines=Get-Content apps'"\\customer_app\\lib\\features\\project\\draft_controller.dart; 250..310 | % { '{0,5}: {1}' -f "'$_,$lines[$_-1] }; $lines=Get-Content apps'"\\customer_app\\lib\\features\\pariwar\\persona_toggle.dart; 80..130 | % { '{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 946ms:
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
  250:       const ProjectCustomerCancelPatch(),
  251:     );
  252: 
  253:     // Reset draft state.
  254:     state = const AsyncData(DraftState(project: null, lineItems: []));
  255:   }
  256: 
  257:   // ---------------------------------------------------------------------------
  258:   // Private helpers
  259:   // ---------------------------------------------------------------------------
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
   80:       state = PersonaState(
   81:         persona: Persona.values[index],
   82:         customLabel: customLabel,
   83:       );
   84:     }
   85:   }
   86: 
   87:   // F001 fix: write persona to Firestore (P2.2 AC #6) in addition to
   88:   // SharedPreferences, so the shopkeeper can see who is actively browsing.
   89:   Future<void> setPersona(Persona persona, {String? customLabel}) async {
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
  126: 
  127:   @override
  128:   Widget build(BuildContext context, WidgetRef ref) {
  129:     // AC #7: hidden when guestModeEnabled is false.
  130:     final guestModeEnabled =

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; 950..1035 | % { '"'{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 603ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; 1035..1075 | % { '"'{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 564ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/privacy.astro apps/marketing_site/src/pages/terms.astro .github/workflows/marketing-ci.yml apps/marketing_site/package-lock.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 593ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\marketing_site\\package.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 523ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem apps\\customer_app -Filter pubspec.lock; Get-ChildItem apps\\shopkeeper_app -Filter pubspec.lock" in C:\Alok\Business Projects\Almira-Project
 succeeded in 686ms:


    Directory: C:\Alok\Business Projects\Almira-Project\apps\customer_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          46511 pubspec.lock                                                         


    Directory: C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          49791 pubspec.lock                                                         



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 710ms:
?? .codex-review/
?? docs/prod-readiness-sessions/
?? docs/production-readiness-review-2026-05-06.md
?? docs/reviews/codex-phase-A-prod-readiness-r1.md
?? docs/reviews/codex-phase-A-prod-readiness-r2.md
?? docs/reviews/codex-phase-A-prod-readiness-r3.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml apps/customer_app/android/app/src/main/AndroidManifest.xml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 553ms:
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
 succeeded in 3182ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 2546ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T14:49:19.934122Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120308 milliseconds

 exited 124 in 120308ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\lib\\main.dart -TotalCount 260" in C:\Alok\Business Projects\Almira-Project
 succeeded in 928ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "commit_screen|CommitScreen|main.dart" apps/customer_app/lib -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 605ms:
apps/customer_app/lib\main.dart:2:// customer_app/main.dart — entrypoint for the customer app.
apps/customer_app/lib\main.dart:132:    'authProviderInstanceProvider must be overridden in main.dart',
apps/customer_app/lib\routes\router.dart:16://   /project/:id/commit     → CommitScreen + dock
apps/customer_app/lib\routes\router.dart:43:import 'package:customer_app/features/project/commit_screen.dart';
apps/customer_app/lib\routes\router.dart:329:                child: CommitScreen(
apps/customer_app/lib\features\orders\order_list_screen.dart:17:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app/lib\features\onboarding\onboarding_controller.dart:22:import '../../main.dart';
apps/customer_app/lib\features\chat\customer_chat_screen.dart:18:import 'package:customer_app/main.dart';
apps/customer_app/lib\features\orders\order_detail_screen.dart:18:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app/lib\features\chat\chat_controller.dart:25:import 'package:customer_app/main.dart';
apps/customer_app/lib\features\udhaar\customer_udhaar_screen.dart:16:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app/lib\features\project\commit_screen.dart:2:// CommitScreen — the C3.4 commit flow UI.
apps/customer_app/lib\features\project\commit_screen.dart:26:import 'package:customer_app/main.dart';
apps/customer_app/lib\features\project\commit_screen.dart:31:class CommitScreen extends ConsumerStatefulWidget {
apps/customer_app/lib\features\project\commit_screen.dart:32:  const CommitScreen({
apps/customer_app/lib\features\project\commit_screen.dart:42:  ConsumerState<CommitScreen> createState() => _CommitScreenState();
apps/customer_app/lib\features\project\commit_screen.dart:45:class _CommitScreenState extends ConsumerState<CommitScreen> {
apps/customer_app/lib\features\project\draft_controller.dart:27:import 'package:customer_app/main.dart';
apps/customer_app/lib\features\project\commit_controller.dart:24:import 'package:customer_app/main.dart';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\lib\\features\\project\\commit_screen.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 595ms:
// =============================================================================
// CommitScreen â€” the C3.4 commit flow UI.
//
// Per C3.4:
//   AC #1: Prominent oxblood "à¤‘à¤°à¥à¤¡à¤° à¤ªà¤•à¥à¤•à¤¾ à¤•à¥€à¤œà¤¿à¤" button from draft view
//   AC #2: OTP ceremony with bhaiya framing (otpPromptBhaiyaNeedsIt)
//   AC #5: Post-commit confirmation with line items, total, payment CTA
//   AC #8: Standing Rule 11 â€” uses ProjectCustomerCommitPatch via controller
//
// Oxblood `shopCommit` color is the FIRST legitimate use (reserved for
// commit button + payment success per handoff Â§4).
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/features/auth/consent_repo.dart';
import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
import 'package:customer_app/features/project/commit_controller.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';

/// The commit flow screen.
///
/// Shows order summary â†’ OTP flow (if needed) â†’ confirmation.
class CommitScreen extends ConsumerStatefulWidget {
  const CommitScreen({
    super.key,
    required this.projectId,
    required this.strings,
  });

  final String projectId;
  final AppStrings strings;

  @override
  ConsumerState<CommitScreen> createState() => _CommitScreenState();
}

class _CommitScreenState extends ConsumerState<CommitScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();

  // A5 DPDP consent gate guards (per Codex 2026-05-06 review):
  //   _isCommitting blocks double-tap during the async consent check.
  //   The per-(shopId,uid) in-memory memo lives in consentSessionMemoProvider
  //   so a user who consents, backs out, and re-enters the commit flow does
  //   not trigger another Firestore read in the same app launch.
  bool _isCommitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  /// A5 commit-button entry: gates the existing flow on DPDP consent.
  /// Captured uid + shopId at the start so a mid-flow auth change cannot
  /// cause us to record consent against the wrong identity.
  Future<void> _handleCommitTap() async {
    if (_isCommitting) return;
    _isCommitting = true;

    try {
      unawaited(HapticFeedback.heavyImpact());

      final authProvider = ref.read(authProviderInstanceProvider);
      final user = authProvider.currentUser;
      if (user == null) {
        // No signed-in user â€” let the controller surface its own error.
        await ref
            .read(commitControllerProvider(widget.projectId).notifier)
            .startCommit();
        return;
      }
      final uid = user.uid;
      final shopId = ref.read(shopIdProviderProvider).shopId;
      final memoKey = '$shopId|$uid';
      final memo = ref.read(consentSessionMemoProvider);

      bool needsConsentRecord = false;
      if (!memo.contains(memoKey)) {
        final repo = ref.read(consentRepoProvider);
        final already = await repo.hasConsented(shopId, uid);
        if (!mounted) return;

        if (!already) {
          final accepted = await showDpdpConsentSheet(context, ref);
          if (!mounted) return;

          if (!accepted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('OTP à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ à¤–à¤¼à¤°à¥€à¤¦à¤¾à¤°à¥€ à¤•à¥‡ à¤²à¤¿à¤'),
                duration: Duration(seconds: 3),
              ),
            );
            return;
          }
          // Defer writing the consent row until after startCommit() so the
          // row is recorded under the post-OTP-upgrade UID, not the abandoned
          // anonymous UID in case of a credential-already-in-use merge path.
          needsConsentRecord = true;
        }
      }

      await ref
          .read(commitControllerProvider(widget.projectId).notifier)
          .startCommit();

      // Write consent under the resolved UID (post-upgrade if phone merge
      // occurred inside startCommit). Re-read currentUser here for safety.
      if (needsConsentRecord && mounted) {
        final resolvedUser = ref.read(authProviderInstanceProvider).currentUser;
        final resolvedUid = resolvedUser?.uid ?? uid;
        final resolvedKey = '$shopId|$resolvedUid';
        final repo = ref.read(consentRepoProvider);
        await repo.recordConsent(
          shopId: shopId,
          uid: resolvedUid,
          version: kDpdpConsentNoticeVersion,
          noticeText: kDpdpConsentNoticeText,
        );
        ref.read(consentSessionMemoProvider).add(resolvedKey);
      } else if (!needsConsentRecord) {
        ref.read(consentSessionMemoProvider).add(memoKey);
      }
    } finally {
      if (mounted) _isCommitting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final commitAsync = ref.watch(commitControllerProvider(widget.projectId));
    final draftAsync = ref.watch(draftControllerProvider);

    return Scaffold(
      backgroundColor: theme.shopBackground,
      appBar: AppBar(
        title: Text(
          widget.strings.commitButtonPakka,
          style: theme.h2Deva,
        ),
        backgroundColor: theme.shopBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: theme.shopPrimary),
      ),
      body: commitAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: theme.shopAccent),
        ),
        error: (err, _) => YugmaErrorBanner(error: err),
        data: (flowState) {
          return switch (flowState.stage) {
            CommitFlowStage.idle =>
              _buildOrderSummary(context, theme, draftAsync),
            CommitFlowStage.enteringPhone => _buildPhoneInput(context, theme),
            CommitFlowStage.awaitingOtp => _buildOtpInput(context, theme),
            CommitFlowStage.committing => _buildCommitting(context, theme),
            CommitFlowStage.committed =>
              _buildConfirmation(context, theme, flowState),
            CommitFlowStage.error => _buildError(context, theme, flowState),
          };
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage: idle â€” Order summary with commit button
  // ---------------------------------------------------------------------------

  Widget _buildOrderSummary(
    BuildContext context,
    YugmaThemeExtension theme,
    AsyncValue<DraftState> draftAsync,
  ) {
    return draftAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator(color: theme.shopAccent),
      ),
      error: (err, _) => YugmaErrorBanner(error: err),
      data: (draftState) {
        if (draftState.isEmpty) {
          return Center(
            child: Text(
              widget.strings.emptyDraftList,
              style: theme.bodyDeva,
              textAlign: TextAlign.center,
            ),
          );
        }

        final items = draftState.lineItems;
        var total = 0;
        for (final item in items) {
          total += item.quantity * item.unitPriceInr;
        }

        return Column(
          children: [
            // Line items list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(YugmaSpacing.s4),
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    Divider(color: theme.shopDivider, height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: YugmaSpacing.s3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.skuName,
                            style: theme.bodyDeva
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '${item.quantity} Ã— â‚¹${formatInr(item.unitPriceInr)}',
                          style: theme.monoNumeral,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Total + commit button
            _buildCommitBar(context, theme, total),
          ],
        );
      },
    );
  }

  Widget _buildCommitBar(
    BuildContext context,
    YugmaThemeExtension theme,
    int total,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.shopSurface,
        boxShadow: YugmaShadows.card,
      ),
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Total row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.strings.orderTotalLabel,
                  style: theme.bodyDeva.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  'â‚¹${formatInr(total)}',
                  style: theme.monoNumeral.copyWith(
                    fontSize: theme.isElderTier ? 22.0 : 18.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: YugmaSpacing.s4),
            // Oxblood commit button â€” FIRST legitimate use of shopCommit
            SizedBox(
              height: theme.tapTargetMin,
              child: ElevatedButton(
                onPressed: _handleCommitTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.shopCommit,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(YugmaRadius.md),
                  ),
                  textStyle: TextStyle(
                    fontFamily: theme.fontFamilyDevanagariBody,
                    fontSize: theme.isElderTier ? 20.0 : 16.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(widget.strings.commitButtonPakka),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage: enteringPhone â€” Phone number input with bhaiya framing
  // ---------------------------------------------------------------------------

  Widget _buildPhoneInput(
    BuildContext context,
    YugmaThemeExtension theme,
  ) {
    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: YugmaSpacing.s8),
          // Bhaiya framing â€” the critical R12 copy
          Text(
            widget.strings.otpPromptBhaiyaNeedsIt,
            style: theme.bodyDeva.copyWith(
              fontSize: theme.isElderTier ? 20.0 : 16.0,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: YugmaSpacing.s8),
          // Phone number field
          Form(
            key: _phoneFormKey,
            child: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: theme.monoNumeral.copyWith(
                fontSize: theme.isElderTier ? 22.0 : 18.0,
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                if (digits.isEmpty) return widget.strings.validationRequired;
                final normalized = digits.startsWith('91') && digits.length > 10
                    ? digits.substring(2)
                    : digits;
                if (normalized.length != 10) {
                  return widget.strings.validationRequired;
                }
                return null;
              },
              decoration: InputDecoration(
                labelText: widget.strings.phoneInputLabel,
                labelStyle: theme.bodyDeva.copyWith(
                  color: theme.shopTextSecondary,
                ),
                prefixText: '+91 ',
                prefixStyle: theme.monoNumeral.copyWith(
                  fontSize: theme.isElderTier ? 22.0 : 18.0,
                  color: theme.shopTextSecondary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                  borderSide: BorderSide(color: theme.shopPrimary, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s6),
          // Send OTP button (with cooldown guard)
          Builder(builder: (context) {
            // Watch provider state so countdown ticks trigger rebuilds.
            ref.watch(commitControllerProvider(widget.projectId));
            final controller =
                ref.read(commitControllerProvider(widget.projectId).notifier);
            final cooldown = controller.otpCooldownSeconds;
            final isCoolingDown = cooldown > 0;

            return SizedBox(
              height: theme.tapTargetMin,
              child: ElevatedButton(
                onPressed: isCoolingDown
                    ? null
                    : () {
                        if (!(_phoneFormKey.currentState?.validate() ?? false))
                          return;
                        var raw = _phoneController.text.trim();
                        if (raw.isEmpty) return;
                        // Strip non-digits and normalize to E.164 (India).
                        raw = raw.replaceAll(RegExp(r'[^0-9]'), '');
                        // Handle if user entered with country code.
                        if (raw.startsWith('91') && raw.length > 10) {
                          raw = raw.substring(2);
                        }
                        if (raw.length != 10)
                          return; // Indian mobile = 10 digits
                        final phoneE164 = '+91$raw';
                        controller.sendOtp(phoneE164);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.shopPrimary,
                  foregroundColor: theme.shopTextOnPrimary,
                  disabledBackgroundColor: theme.shopPrimary.withOpacity(0.4),
                  disabledForegroundColor:
                      theme.shopTextOnPrimary.withOpacity(0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(YugmaRadius.md),
                  ),
                  textStyle: TextStyle(
                    fontFamily: theme.fontFamilyDevanagariBody,
                    fontSize: theme.isElderTier ? 18.0 : 15.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(
                  isCoolingDown
                      ? widget.strings.otpResendCountdown(cooldown)
                      : widget.strings.otpSendButton,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage: awaitingOtp â€” OTP code entry
  // ---------------------------------------------------------------------------

  Widget _buildOtpInput(
    BuildContext context,
    YugmaThemeExtension theme,
  ) {
    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: YugmaSpacing.s8),
          Text(
            widget.strings.otpCodeLabel,
            style: theme.bodyDeva.copyWith(
              fontSize: theme.isElderTier ? 20.0 : 16.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: YugmaSpacing.s8),
          // OTP code field
          Form(
            key: _otpFormKey,
            child: TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: theme.monoNumeral.copyWith(
                fontSize: theme.isElderTier ? 28.0 : 24.0,
                letterSpacing: 8,
              ),
              maxLength: 6,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                if (digits.isEmpty) return widget.strings.validationRequired;
                if (digits.length != 6)
                  return widget.strings.validationRequired;
                return null;
              },
              decoration: InputDecoration(
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                  borderSide: BorderSide(color: theme.shopPrimary, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s6),
          // Verify button
          SizedBox(
            height: theme.tapTargetMin,
            child: ElevatedButton(
              onPressed: () {
                if (!(_otpFormKey.currentState?.validate() ?? false)) return;
                final code = _otpController.text.trim();
                if (code.length < 6) return;
                ref
                    .read(commitControllerProvider(widget.projectId).notifier)
                    .verifyOtpAndCommit(code);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.shopCommit,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
                textStyle: TextStyle(
                  fontFamily: theme.fontFamilyDevanagariBody,
                  fontSize: theme.isElderTier ? 18.0 : 15.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(widget.strings.otpVerifyButton),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s4),
          // Resend OTP with cooldown
          Builder(builder: (context) {
            // Watch provider state so countdown ticks trigger rebuilds.
            final watchedState =
                ref.watch(commitControllerProvider(widget.projectId));
            final controller =
                ref.read(commitControllerProvider(widget.projectId).notifier);
            final cooldown = controller.otpCooldownSeconds;
            final isCoolingDown = cooldown > 0;
            final flowState = watchedState.valueOrNull;

            return TextButton(
              onPressed: isCoolingDown || flowState?.phoneE164 == null
                  ? null
                  : () => controller.sendOtp(flowState!.phoneE164!),
              child: Text(
                isCoolingDown
                    ? widget.strings.otpResendCountdown(cooldown)
                    : widget.strings.otpSendButton,
                style: theme.bodyDeva.copyWith(
                  color: isCoolingDown
                      ? theme.shopTextSecondary
                      : theme.shopPrimary,
                  fontSize: theme.isElderTier ? 16.0 : 14.0,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage: committing â€” loading spinner
  // ---------------------------------------------------------------------------

  Widget _buildCommitting(
    BuildContext context,
    YugmaThemeExtension theme,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: theme.shopCommit),
          const SizedBox(height: YugmaSpacing.s4),
          Text(
            widget.strings.commitButtonPakka,
            style: theme.bodyDeva,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stage: committed â€” confirmation screen (AC #5)
  // ---------------------------------------------------------------------------

  Widget _buildConfirmation(
    BuildContext context,
    YugmaThemeExtension theme,
    CommitFlowState flowState,
  ) {
    final project = flowState.committedProject;
    final items = project?.lineItems ?? [];
    final total = project?.totalAmount ?? 0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(YugmaSpacing.s6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: YugmaSpacing.s6),
                // Success icon
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: YugmaMotion.normal,
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 72,
                    color: theme.shopCommit,
                    semanticLabel: 'Order confirmed',
                  ),
                ),
                const SizedBox(height: YugmaSpacing.s4),
                // Success title
                Text(
                  widget.strings.commitSuccessTitle,
                  style: theme.h2Deva.copyWith(color: theme.shopCommit),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: YugmaSpacing.s6),
                // Line items summary
                ...items.map((item) => Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: YugmaSpacing.s2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(item.skuName, style: theme.bodyDeva),
                          ),
                          Text(
                            '${item.quantity} Ã— â‚¹${formatInr(item.unitPriceInr)}',
                            style: theme.monoNumeral,
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: YugmaSpacing.s4),
                Divider(color: theme.shopDivider),
                const SizedBox(height: YugmaSpacing.s2),
                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.strings.orderTotalLabel,
                      style:
                          theme.bodyDeva.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'â‚¹${formatInr(total)}',
                      style: theme.monoNumeral.copyWith(
                        fontSize: theme.isElderTier ? 22.0 : 18.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Payment CTA
        Container(
          decoration: BoxDecoration(
            color: theme.shopSurface,
            boxShadow: YugmaShadows.card,
          ),
          padding: const EdgeInsets.all(YugmaSpacing.s4),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: theme.tapTargetMin,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Navigate to C3.5 payment screen.
                  context.push('/project/${widget.projectId}/payment');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.shopCommit,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(YugmaRadius.md),
                  ),
                  textStyle: TextStyle(
                    fontFamily: theme.fontFamilyDevanagariBody,
                    fontSize: theme.isElderTier ? 18.0 : 15.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(widget.strings.proceedToPayment),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Stage: error â€” retry screen
  // ---------------------------------------------------------------------------

  Widget _buildError(
    BuildContext context,
    YugmaThemeExtension theme,
    CommitFlowState flowState,
  ) {
    // Map error key to localized string.
    final errorText = switch (flowState.errorMessage) {
      'otpInvalidCode' => widget.strings.otpInvalidCode,
      'otpCodeExpired' => widget.strings.otpCodeExpired,
      _ => widget.strings.commitFailed,
    };

    return Padding(
      padding: const EdgeInsets.all(YugmaSpacing.s6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: theme.shopCommit,
            semanticLabel: 'Error',
          ),
          const SizedBox(height: YugmaSpacing.s4),
          Text(
            errorText,
            style: theme.bodyDeva.copyWith(
              fontSize: theme.isElderTier ? 18.0 : 15.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: YugmaSpacing.s8),
          SizedBox(
            height: theme.tapTargetMin,
            child: ElevatedButton(
              onPressed: () {
                ref
                    .read(commitControllerProvider(widget.projectId).notifier)
                    .retry();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.shopPrimary,
                foregroundColor: theme.shopTextOnPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
                textStyle: TextStyle(
                  fontFamily: theme.fontFamilyDevanagariBody,
                  fontSize: theme.isElderTier ? 18.0 : 15.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(widget.strings.commitButtonPakka),
            ),
          ),
        ],
      ),
    );
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\test\\features\\auth\\dpdp_consent_test.dart -TotalCount 460" in C:\Alok\Business Projects\Almira-Project
 succeeded in 548ms:
// =============================================================================
// DPDP consent gate â€” pump-the-commit-screen test (Phase A5).
//
// Per the A5 brief, this exercises the consent gate end-to-end:
//   1. Bottom sheet appears when commit is tapped without prior consent
//   2. Tapping "OTP Confirm à¤•à¤°à¥‡à¤‚" writes a consent doc + advances the flow
//      to the OTP entry stage (i.e., requestPhoneVerification path is now
//      reachable)
//   3. Tapping "à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚" suppresses any OTP request â€” flow stays idle
//
// Implementation note: the A5 brief asked for `integration_test/` and a
// Firebase emulator. Customer_app has no integration_test driver wired up
// (no `flutter drive` infra, no emulator config in CI), and putting a
// widget test under integration_test/ forces Flutter to look for a device.
// Filed under test/features/auth/ to match the existing pattern (see
// payment_controller_test.dart). The fake_cloud_firestore exercises the
// repo contract end-to-end; the cross-tenant integrity test (Part D)
// covers the rule layer separately.
//
// Run with: cd apps/customer_app && flutter test test/features/auth/dpdp_consent_test.dart
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/features/auth/consent_repo.dart';
import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
import 'package:customer_app/features/project/commit_screen.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';

const _shopId = 'sunil-trading-company';
const _customerUid = 'cust-test-uid';
const _projectId = 'project-test-id';

void main() {
  // Bind the Flutter test instance binding so MediaQuery has a useful size.
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore firestore;
  late _StubAuthProvider authProvider;
  late AppStringsHi strings;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    authProvider = _StubAuthProvider(
      const AppUser(
        uid: _customerUid,
        tier: AuthTier.anonymous,
        isAnonymous: true,
        isPhoneVerified: false,
      ),
    );
    strings = const AppStringsHi();

    // Seed a draft project so DraftController.build returns a non-empty
    // draft and the order-summary commit button renders.
    await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('projects')
        .doc(_projectId)
        .set({
      'projectId': _projectId,
      'shopId': _shopId,
      'customerId': _customerUid,
      'customerUid': _customerUid,
      'state': 'draft',
      'totalAmount': 18000,
      'amountReceivedByShop': 0,
      'lineItems': <Map<String, dynamic>>[
        {
          'lineItemId': 'li-1',
          'skuId': 'sku-1',
          'skuName': 'à¤…à¤²à¤®à¤¾à¤°à¥€',
          'quantity': 1,
          'unitPriceInr': 18000,
        },
      ],
      'createdAt': Timestamp.fromDate(DateTime(2026, 5, 1)),
    });
  });

  Future<void> pumpCommitScreen(WidgetTester tester) async {
    // Use a fixed surface size so the bottom sheet has room to render
    // its 60% max-height constraint.
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shopIdProviderProvider
              .overrideWithValue(const ShopIdProvider(_shopId)),
          authProviderInstanceProvider.overrideWithValue(authProvider),
          consentRepoProvider.overrideWithValue(
            ConsentRepo(
              firestore: firestore,
              shopIdProvider: const ShopIdProvider(_shopId),
            ),
          ),
          // Stub the draft controller â€” the production version reads
          // FirebaseFirestore.instance directly which is unconfigured in
          // tests. We just need a non-empty draft so the order-summary
          // commit button renders.
          draftControllerProvider.overrideWith(_StubDraftController.new),
        ],
        child: MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            extensions: [
              YugmaThemeExtension.fromTokens(
                ShopThemeTokens.sunilTradingCompanyDefault(),
              ),
            ],
          ),
          home: CommitScreen(
            projectId: _projectId,
            strings: strings,
          ),
        ),
      ),
    );
    // Let DraftController.build resolve its async query against the fake.
    await tester.pumpAndSettle();
  }

  testWidgets(
      'commit tap shows DPDP sheet when no prior consent â€” accept records doc',
      (tester) async {
    await pumpCommitScreen(tester);

    // Order summary visible â€” the oxblood commit button reads "à¤‘à¤°à¥à¤¡à¤° à¤ªà¤•à¥à¤•à¤¾ à¤•à¥€à¤œà¤¿à¤".
    // The same string is also the AppBar title, so we look for the button widget directly.
    expect(
      find.widgetWithText(ElevatedButton, strings.commitButtonPakka),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
    await tester.pumpAndSettle();

    // Sheet primary CTA is visible.
    expect(find.text('OTP Confirm à¤•à¤°à¥‡à¤‚'), findsOneWidget);
    expect(find.text('à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚'), findsOneWidget);

    await tester.tap(find.text('OTP Confirm à¤•à¤°à¥‡à¤‚'));
    await tester.pumpAndSettle();

    // Consent log doc was written under the customer.
    final consentDocs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(consentDocs.docs, hasLength(1));
    final stored = consentDocs.docs.first.data();
    expect(stored['version'], kDpdpConsentNoticeVersion);
    expect(stored['locale'], 'hi');
    expect(stored['noticeHash'], isA<String>());
    expect((stored['noticeHash'] as String).length, 64); // sha256 hex

    // After accept, the controller advances to enteringPhone â€” the bhaiya
    // framing copy from CommitController is now on screen.
    expect(find.text(strings.otpPromptBhaiyaNeedsIt), findsOneWidget);
  });

  testWidgets(
      'commit tap shows DPDP sheet when no prior consent â€” decline blocks OTP',
      (tester) async {
    await pumpCommitScreen(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
    await tester.pumpAndSettle();
    expect(find.text('à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚'), findsOneWidget);

    await tester.tap(find.text('à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚'));
    await tester.pumpAndSettle();

    // Snackbar surfaced.
    expect(find.text('OTP à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ à¤–à¤¼à¤°à¥€à¤¦à¤¾à¤°à¥€ à¤•à¥‡ à¤²à¤¿à¤'), findsOneWidget);

    // No consent doc written.
    final consentDocs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(consentDocs.docs, isEmpty);

    // No OTP request was made â€” phone-prompt copy is NOT visible; the
    // order-summary commit button is still showing.
    expect(find.text(strings.otpPromptBhaiyaNeedsIt), findsNothing);
    expect(find.text(strings.commitButtonPakka), findsWidgets);

    // Anonymous tier preserved.
    expect(authProvider.requestedPhoneVerification, isFalse);
    expect(authProvider.currentUser?.isAnonymous, isTrue);
  });

  testWidgets(
      'commit tap skips DPDP sheet when prior consent exists in Firestore',
      (tester) async {
    // Pre-seed a consent record from a prior session.
    await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .add({
      'version': 'v0.1',
      'noticeHash': 'a' * 64,
      'locale': 'hi',
      'consentedAt': Timestamp.fromDate(DateTime(2026, 4, 30)),
    });

    await pumpCommitScreen(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, strings.commitButtonPakka));
    await tester.pumpAndSettle();

    // Sheet did NOT appear â€” flow advanced straight to phone-entry copy.
    expect(find.text('OTP Confirm à¤•à¤°à¥‡à¤‚'), findsNothing);
    expect(find.text(strings.otpPromptBhaiyaNeedsIt), findsOneWidget);

    // No NEW consent doc was written (still 1 from the seed).
    final consentDocs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(consentDocs.docs, hasLength(1));
  });

  test('ConsentRepo.recordConsent writes notice hash + version + locale',
      () async {
    final repo = ConsentRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(_shopId),
    );
    await repo.recordConsent(
      shopId: _shopId,
      uid: _customerUid,
      version: kDpdpConsentNoticeVersion,
      noticeText: kDpdpConsentNoticeText,
    );
    final logs = await firestore
        .collection('shops')
        .doc(_shopId)
        .collection('customers')
        .doc(_customerUid)
        .collection('consentLog')
        .get();
    expect(logs.docs, hasLength(1));
    final data = logs.docs.first.data();
    expect(data['version'], kDpdpConsentNoticeVersion);
    expect(data['locale'], 'hi');
    expect((data['noticeHash'] as String).length, 64);
  });

  test('ConsentRepo.hasConsented returns false until first record', () async {
    final repo = ConsentRepo(
      firestore: firestore,
      shopIdProvider: const ShopIdProvider(_shopId),
    );
    expect(await repo.hasConsented(_shopId, _customerUid), isFalse);
    await repo.recordConsent(
      shopId: _shopId,
      uid: _customerUid,
      version: kDpdpConsentNoticeVersion,
      noticeText: kDpdpConsentNoticeText,
    );
    expect(await repo.hasConsented(_shopId, _customerUid), isTrue);
  });
}

// -----------------------------------------------------------------------------
// Test doubles
// -----------------------------------------------------------------------------

/// Stand-in DraftController that returns a fixed non-empty draft so the
/// commit screen renders the order summary + commit button without needing
/// a Firestore round-trip.
class _StubDraftController extends AsyncNotifier<DraftState>
    implements DraftController {
  @override
  Future<DraftState> build() async {
    final project = Project(
      projectId: _projectId,
      shopId: _shopId,
      customerId: _customerUid,
      customerUid: _customerUid,
      state: ProjectState.draft,
      lineItems: const [
        LineItem(
          lineItemId: 'li-1',
          skuId: 'sku-1',
          skuName: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
          quantity: 1,
          unitPriceInr: 18000,
        ),
      ],
      createdAt: DateTime(2026, 5, 1),
    );
    return DraftState(project: project, lineItems: project.lineItems);
  }

  @override
  Future<bool> addSku(InventorySku sku) async => false;
  @override
  Future<void> removeLineItem(String lineItemId) async {}
  @override
  Future<void> updateQuantity(String lineItemId, int newQuantity) async {}
  @override
  Future<void> undoRemoveLineItem(LineItem item) async {}
  @override
  Future<void> cancelDraft() async {}
}

/// Minimal AuthProvider stub for the consent gate. Only `currentUser` and
/// `authStateChanges` are exercised by the screen under test; the OTP
/// methods record the fact they were called so the decline-path test can
/// assert non-invocation.
class _StubAuthProvider implements AuthProvider {
  _StubAuthProvider(AppUser? user) : _user = user;

  AppUser? _user;
  bool requestedPhoneVerification = false;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser> signInAnonymous() async {
    _user ??= const AppUser(
      uid: _customerUid,
      tier: AuthTier.anonymous,
      isAnonymous: true,
      isPhoneVerified: false,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<PhoneVerificationResult> requestPhoneVerification(
    String phoneE164,
  ) async {
    requestedPhoneVerification = true;
    return const PhoneVerificationResult(
      verificationId: 'fake-verification',
      codeExpiry: Duration(seconds: 60),
    );
  }

  @override
  Future<AppUser> confirmPhoneVerification(
    String verificationId,
    String code,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<AppUser> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false}) =>
      Future.value(<String, dynamic>{});
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 588ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 260 -First 280' in C:\Alok\Business Projects\Almira-Project
 succeeded in 545ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "voiceNotes|voiceNote|storagePath|durationMs" -n apps packages tools firestore.rules docs | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
2026-05-07T14:50:03.029847Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.6 seconds
Output:
firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
firestore.rules:281:      // /shops/{shopId}/voiceNotes/{voiceNoteId} — per PRD B1.6/B1.7/B1.8/B1.10.
firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
docs\architecture-source-of-truth.md:449:  ├── voiceNotes/{voiceNoteId}                   append-only
docs\architecture-source-of-truth.md:549:        array voiceNoteIds
docs\architecture-source-of-truth.md:580:        enum type "text|voiceNote|image|system|priceProposal"
docs\architecture-source-of-truth.md:582:        string voiceNoteId
docs\architecture-source-of-truth.md:597:        string voiceNoteId PK
docs\architecture-source-of-truth.md:636:| 4 | `voiceNotes` | `attachmentType ASC, attachmentRefId ASC, recordedAt DESC` | Voice notes for SKU/message attachment |
docs\production-readiness-review-2026-05-06.md:29:| `voiceNotes` | 0 | n/a |
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:55:   - On success: write audit row to /system/firestore_backups/history/{auto} with { completedAt, outputUri, durationMs, exportedByUid: 'system_firestore_backup' }
tools\src\cross_tenant_integrity.test.ts:217:        .collection('voiceNotes')
tools\src\cross_tenant_integrity.test.ts:221:          voiceNoteId: 'vn-seed',
tools\src\cross_tenant_integrity.test.ts:262:          voiceNoteMinutes: 0,
tools\src\cross_tenant_integrity.test.ts:341:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
tools\src\cross_tenant_integrity.test.ts:365:  'voiceNotes',
tools\src\seed_synthetic_shop_0.ts:244:  // 11. /shops/{shopId}/voiceNotes/{noteId}
tools\src\seed_synthetic_shop_0.ts:245:  batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
tools\src\seed_synthetic_shop_0.ts:247:    storagePath: `shops/${shop.shopId}/voice_notes/vn-1.aac`,
tools\src\seed_synthetic_shop_0.ts:248:    durationMs: 1000,
tools\src\seed_flagship.ts:260:        voiceNoteIds: [],
tools\src\seed_prod_catalog.ts:12://   - voiceNotes         (METADATA only — storagePath/durationMs; no audio)
tools\src\seed_prod_catalog.ts:255:  'voiceNotes',
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
packages\lib_core\test\components\chat_bubble_test.dart:65:Message _voiceNoteMessage({
packages\lib_core\test\components\chat_bubble_test.dart:76:    type: MessageType.voiceNote,
packages\lib_core\test\components\chat_bubble_test.dart:78:    voiceNoteId: 'vn-123',
packages\lib_core\test\components\chat_bubble_test.dart:79:    voiceNoteDurationSeconds: 15,
packages\lib_core\test\components\chat_bubble_test.dart:219:      final msg = _voiceNoteMessage();
docs\runbook\prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\runbook\prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\runbook\prod_catalog_seed.md:62:                                                / voiceNotes / vn-...
packages\lib_core\test\locale\strings_test.dart:119:    'voiceNoteSendFailed': s.voiceNoteSendFailed,
packages\lib_core\test\adapters\media_store_r2_test.dart:41:          voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_r2_test.dart:51:          voiceNoteId: 'vn_01HXYZ',
docs\runbook\multi_tenant_breach_response.md:41:| **P1 — same-day** | Audit script flagged `shopId_mismatch` on a non-PII collection (e.g., `voiceNotes` with wrong `shopId`). |
packages\lib_core\test\adapters\media_store_default_test.dart:9://   - Validation: empty / path-traversal shopId + voiceNoteId rejection
packages\lib_core\test\adapters\media_store_default_test.dart:197:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:219:            voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:236:            voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:253:            voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:265:      test('rejects empty voiceNoteId', () async {
packages\lib_core\test\adapters\media_store_default_test.dart:270:            voiceNoteId: '',
packages\lib_core\test\adapters\media_store_default_test.dart:282:      test('rejects voiceNoteId with path-traversal', () async {
packages\lib_core\test\adapters\media_store_default_test.dart:287:            voiceNoteId: '../../../etc/passwd',
packages\lib_core\test\adapters\media_store_default_test.dart:313:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:340:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:367:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:387:          voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:404:            voiceNoteId: 'vn_01',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:228:          voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:244:        expect(doc['voiceNoteId'], equals('vn_01HXYZ'));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:245:        expect(doc['voiceNoteDurationSeconds'], equals(23));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:256:            voiceNoteId: 'vn_01',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:276:            voiceNoteId: 'vn_01',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:295:          voiceNoteId: 'vn_min',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:304:          voiceNoteId: 'vn_max',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:320:      test('rejects empty voiceNoteId', () async {
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:327:            voiceNoteId: '',
packages\lib_core\test\repositories\sprint3_repos_test.dart:439:          voiceNoteId: id,
packages\lib_core\test\repositories\sprint3_repos_test.dart:531:      expect(notes.first.voiceNoteId, equals('vn_sku_a'));
packages\lib_core\test\repositories\sprint3_repos_test.dart:541:        fetched.map((n) => n.voiceNoteId).toList(),
packages\lib_core\test\models\sprint3_models_test.dart:201:        voiceNoteIds: const <String>['vn_01'],
packages\lib_core\test\models\sprint3_models_test.dart:304:          voiceNoteId: 'vn_01',
packages\lib_core\test\models\sprint3_models_test.dart:321:      expect(restored.voiceNoteId, equals('vn_01'));
packages\lib_core\test\models\message_test.dart:43:        type: MessageType.voiceNote,
packages\lib_core\test\models\message_test.dart:44:        voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\models\message_test.dart:45:        voiceNoteDurationSeconds: 23,
packages\lib_core\test\models\message_test.dart:53:      expect(restored.type, equals(MessageType.voiceNote));
packages\lib_core\test\models\message_test.dart:54:      expect(restored.voiceNoteId, equals('vn_01HXYZ'));
packages\lib_core\test\models\message_test.dart:55:      expect(restored.voiceNoteDurationSeconds, equals(23));
packages\lib_core\test\models\message_test.dart:94:    test('message type voiceNote serializes as snake_case voice_note', () {
packages\lib_core\test\models\message_test.dart:102:        type: MessageType.voiceNote,
packages\lib_core\test\models\message_test.dart:103:        voiceNoteId: 'vn_1',
packages\lib_core\test\models\message_test.dart:104:        voiceNoteDurationSeconds: 10,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:55:    this.voiceNoteProgress,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:80:  final double? voiceNoteProgress;
packages\lib_core\lib\src\components\chat\chat_bubble.dart:256:      case MessageType.voiceNote:
packages\lib_core\lib\src\components\chat\chat_bubble.dart:258:          durationSeconds: message.voiceNoteDurationSeconds ?? 0,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:260:          progress: voiceNoteProgress,
packages\lib_core\lib\src\repositories\voice_note_repo.dart:2:// VoiceNoteRepo — /shops/{shopId}/voiceNotes/{voiceNoteId}.
packages\lib_core\lib\src\repositories\voice_note_repo.dart:8://   1. MediaStore.uploadVoiceNote(bytes, shopId, voiceNoteId)
packages\lib_core\lib\src\repositories\voice_note_repo.dart:63:      .collection('voiceNotes');
packages\lib_core\lib\src\repositories\voice_note_repo.dart:68:  Future<VoiceNote?> getById(String voiceNoteId) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:70:      final snap = await _collection().doc(voiceNoteId).get();
packages\lib_core\lib\src\repositories\voice_note_repo.dart:75:        'voiceNoteId': voiceNoteId,
packages\lib_core\lib\src\repositories\voice_note_repo.dart:81:        'Failed to read voice note $voiceNoteId: ${e.message ?? e.code}',
packages\lib_core\lib\src\repositories\voice_note_repo.dart:87:  /// `InventorySku.voiceNoteIds` into actual VoiceNote objects.
packages\lib_core\lib\src\repositories\voice_note_repo.dart:89:  Future<List<VoiceNote>> getByIds(List<String> voiceNoteIds) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:90:    if (voiceNoteIds.isEmpty) return const <VoiceNote>[];
packages\lib_core\lib\src\repositories\voice_note_repo.dart:91:    if (voiceNoteIds.length > 10) {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:99:          .where(FieldPath.documentId, whereIn: voiceNoteIds)
packages\lib_core\lib\src\repositories\voice_note_repo.dart:105:            'voiceNoteId': doc.id,
packages\lib_core\lib\src\repositories\voice_note_repo.dart:109:      return voiceNoteIds
packages\lib_core\lib\src\repositories\voice_note_repo.dart:126:  Future<void> create(VoiceNote voiceNote) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:127:    if (!voiceNote.hasValidDuration) {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:131:            'per PRD B1.6 AC #2, got ${voiceNote.durationSeconds}',
packages\lib_core\lib\src\repositories\voice_note_repo.dart:135:      await _collection().doc(voiceNote.voiceNoteId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\voice_note_repo.dart:136:        ...voiceNote.toJson(),
packages\lib_core\lib\src\repositories\voice_note_repo.dart:140:        'voice note created: id=${voiceNote.voiceNoteId} '
packages\lib_core\lib\src\repositories\voice_note_repo.dart:141:        'duration=${voiceNote.durationSeconds}s attachment=${voiceNote.attachmentType.name}',
packages\lib_core\lib\src\repositories\voice_note_repo.dart:146:        'Failed to create voice note ${voiceNote.voiceNoteId}: '
packages\lib_core\lib\src\repositories\voice_note_repo.dart:170:          'voiceNoteId': doc.id,
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:127:    /// Format: `{voiceNoteId}` — the full path is constructed via
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:128:    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
packages\lib_core\test\observability\observability_smoke_test.dart:42:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\test\observability\observability_smoke_test.dart:82:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\test\observability\observability_smoke_test.dart:106:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\test\observability\observability_smoke_test.dart:122:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\lib\src\adapters\media_store_r2.dart:54:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_r2.dart:61:    required String voiceNoteId,
docs\reviews\enterprise-hardening-phase-1-security.md:238:| `/shops/{shopId}/voiceNotes/{voiceNoteId}` | `allow read: if isSignedIn()` | Metadata doc (not the audio file). Audio is Storage-gated by `isShopMember`. |
packages\lib_core\lib\src\observability\analytics_events.dart:26:  static const String voiceNoteRecorded = 'voice_note_recorded';
packages\lib_core\lib\src\locale\strings_hi.dart:377:  String get voiceNoteSendFailed =>
packages\lib_core\lib\src\locale\strings_hi.dart:1004:  String get voiceNoteButtonLabel => '🎤 आवाज़ नोट';
packages\lib_core\lib\src\locale\strings_hi.dart:1007:  String get voiceNoteAttached => 'आवाज़ नोट जुड़ गया';
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:114:                    voiceNoteId: currentVoiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:282:          final voiceNoteId =
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:291:              voiceNoteId: voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:300:              voiceNoteId: voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:305:              audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:319:              'greetingVoiceNoteId': voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:351:    required this.voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:355:  final String voiceNoteId;
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:375:    if (old.voiceNoteId != widget.voiceNoteId) {
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:411:          .doc(widget.voiceNoteId)
apps\customer_app\lib\features\chat\voice_playback_controller.dart:4:// AC #1: messages with type voiceNote render as audio player (ChatBubble)
apps\customer_app\lib\features\chat\voice_playback_controller.dart:61:    required String voiceNoteId,
apps\customer_app\lib\features\chat\voice_playback_controller.dart:67:        state.activeVoiceNoteId != voiceNoteId) {
apps\customer_app\lib\features\chat\voice_playback_controller.dart:72:    if (state.activeVoiceNoteId == voiceNoteId && !state.isPlaying) {
apps\customer_app\lib\features\chat\voice_playback_controller.dart:74:        activeVoiceNoteId: voiceNoteId,
apps\customer_app\lib\features\chat\voice_playback_controller.dart:87:      activeVoiceNoteId: voiceNoteId,
apps\customer_app\lib\features\chat\voice_playback_controller.dart:109:              activeVoiceNoteId: voiceNoteId,
packages\lib_core\lib\src\models\voice_note.dart:2:// VoiceNote — Freezed model for /shops/{shopId}/voiceNotes/{voiceNoteId}.
packages\lib_core\lib\src\models\voice_note.dart:10://   gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a
packages\lib_core\lib\src\models\voice_note.dart:67:    required String voiceNoteId,
packages\lib_core\lib\src\models\voice_note.dart:83:    ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
packages\lib_core\lib\src\locale\strings_en.dart:373:  String get voiceNoteSendFailed =>
packages\lib_core\lib\src\locale\strings_en.dart:1003:  String get voiceNoteButtonLabel => 'Voice Note';
packages\lib_core\lib\src\locale\strings_en.dart:1006:  String get voiceNoteAttached => 'Voice note attached';
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:153:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:156:    _validateVoiceNoteId(voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:158:    final ref = _voiceNoteRef(shopId, voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:168:            'voiceNoteId': voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:173:        'voice note uploaded: shop=$shopId, id=$voiceNoteId, bytes=${bytes.length}',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:194:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:197:    _validateVoiceNoteId(voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:199:    final ref = _voiceNoteRef(shopId, voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:212:          'Voice note $voiceNoteId not found in shop $shopId',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:231:  ///   `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:237:  Reference _voiceNoteRef(String shopId, String voiceNoteId) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:238:    return _firebaseStorage.ref('shops/$shopId/voice_notes/$voiceNoteId.m4a');
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:257:  void _validateVoiceNoteId(String voiceNoteId) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:258:    if (voiceNoteId.isEmpty) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:261:        'voiceNoteId must not be empty',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:264:    if (voiceNoteId.contains('/') || voiceNoteId.contains('..')) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:267:        'voiceNoteId contains illegal characters: $voiceNoteId',
packages\lib_core\lib\src\locale\strings_base.dart:422:  String get voiceNoteSendFailed;
packages\lib_core\lib\src\locale\strings_base.dart:1098:  String get voiceNoteButtonLabel;
packages\lib_core\lib\src\locale\strings_base.dart:1101:  String get voiceNoteAttached;
packages\lib_core\lib\src\adapters\media_store.dart:166:///      `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
packages\lib_core\lib\src\adapters\media_store.dart:210:  ///   `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
packages\lib_core\lib\src\adapters\media_store.dart:212:  /// The [voiceNoteId] is the same ID used for the Firestore VoiceNote
packages\lib_core\lib\src\adapters\media_store.dart:213:  /// document under `shops/{shopId}/voice_notes/{voiceNoteId}` per SAD §5.
packages\lib_core\lib\src\adapters\media_store.dart:224:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store.dart:239:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:180:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:154:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:160:    if (voiceNoteId.isEmpty) {
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:163:        'voiceNoteId must not be empty',
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:191:      'voiceNoteId': voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:192:      'voiceNoteDurationSeconds': durationSeconds,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:201:        'voiceNoteId=$voiceNoteId',
docs\reviews\codex-refactor-customer-app-r2.md:2048:    required String voiceNoteId,
docs\reviews\codex-refactor-customer-app-r2.md:3241:  firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-refactor-customer-app-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 240051)
packages\lib_core\lib\src\models\message.dart:22:  /// Voice note reference. `voiceNoteId` is set; audio lives in Firebase
packages\lib_core\lib\src\models\message.dart:23:  /// Storage at the path `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`.
packages\lib_core\lib\src\models\message.dart:26:  voiceNote,
packages\lib_core\lib\src\models\message.dart:86:/// - `voiceNoteId` is set for `voiceNote` messages only
packages\lib_core\lib\src\models\message.dart:87:/// - `voiceNoteDurationSeconds` is set alongside `voiceNoteId` for UI rendering
packages\lib_core\lib\src\models\message.dart:108:    /// Present for `voiceNote` message type. References
packages\lib_core\lib\src\models\message.dart:109:    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
packages\lib_core\lib\src\models\message.dart:110:    String? voiceNoteId,
packages\lib_core\lib\src\models\message.dart:115:    int? voiceNoteDurationSeconds,
packages\lib_core\lib\src\models\message.dart:147:  bool get hasVoiceNote => type == MessageType.voiceNote && voiceNoteId != null;
packages\lib_core\lib\src\adapters\comms_channel.dart:196:  /// resulting [voiceNoteId]. This adapter does NOT upload audio — it
packages\lib_core\lib\src\adapters\comms_channel.dart:201:  /// Firestore backend: creates a Message doc with `type: voiceNote`.
packages\lib_core\lib\src\adapters\comms_channel.dart:208:    required String voiceNoteId,
docs\reviews\codex-refactor-customer-app-r1.md:2303:  C:\Alok\Business Projects\Almira-Project\firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-refactor-customer-app-r1.md:2313:  C:\Alok\Business Projects\Almira-Project\firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
docs\reviews\codex-phase-A-prod-readiness-r3.md:139:+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r3.md:1115:+//     { startedAt, completedAt, durationMs, outputUri, operationName,
docs\reviews\codex-phase-A-prod-readiness-r3.md:1118:+//     { startedAt, failedAt, durationMs, error, projectId,
docs\reviews\codex-phase-A-prod-readiness-r3.md:1205:+            durationMs: Date.now() - startedMs,
docs\reviews\codex-phase-A-prod-readiness-r3.md:1237:+      const durationMs = completedAt.getTime() - startedMs;
docs\reviews\codex-phase-A-prod-readiness-r3.md:1244:+        durationMs,

 exited 1 in 618ms:
firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
firestore.rules:281:      // /shops/{shopId}/voiceNotes/{voiceNoteId} — per PRD B1.6/B1.7/B1.8/B1.10.
firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
docs\architecture-source-of-truth.md:449:  ├── voiceNotes/{voiceNoteId}                   append-only
docs\architecture-source-of-truth.md:549:        array voiceNoteIds
docs\architecture-source-of-truth.md:580:        enum type "text|voiceNote|image|system|priceProposal"
docs\architecture-source-of-truth.md:582:        string voiceNoteId
docs\architecture-source-of-truth.md:597:        string voiceNoteId PK
docs\architecture-source-of-truth.md:636:| 4 | `voiceNotes` | `attachmentType ASC, attachmentRefId ASC, recordedAt DESC` | Voice notes for SKU/message attachment |
docs\production-readiness-review-2026-05-06.md:29:| `voiceNotes` | 0 | n/a |
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:55:   - On success: write audit row to /system/firestore_backups/history/{auto} with { completedAt, outputUri, durationMs, exportedByUid: 'system_firestore_backup' }
tools\src\cross_tenant_integrity.test.ts:217:        .collection('voiceNotes')
tools\src\cross_tenant_integrity.test.ts:221:          voiceNoteId: 'vn-seed',
tools\src\cross_tenant_integrity.test.ts:262:          voiceNoteMinutes: 0,
tools\src\cross_tenant_integrity.test.ts:341:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
tools\src\cross_tenant_integrity.test.ts:365:  'voiceNotes',
tools\src\seed_synthetic_shop_0.ts:244:  // 11. /shops/{shopId}/voiceNotes/{noteId}
tools\src\seed_synthetic_shop_0.ts:245:  batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
tools\src\seed_synthetic_shop_0.ts:247:    storagePath: `shops/${shop.shopId}/voice_notes/vn-1.aac`,
tools\src\seed_synthetic_shop_0.ts:248:    durationMs: 1000,
tools\src\seed_flagship.ts:260:        voiceNoteIds: [],
tools\src\seed_prod_catalog.ts:12://   - voiceNotes         (METADATA only — storagePath/durationMs; no audio)
tools\src\seed_prod_catalog.ts:255:  'voiceNotes',
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
packages\lib_core\test\components\chat_bubble_test.dart:65:Message _voiceNoteMessage({
packages\lib_core\test\components\chat_bubble_test.dart:76:    type: MessageType.voiceNote,
packages\lib_core\test\components\chat_bubble_test.dart:78:    voiceNoteId: 'vn-123',
packages\lib_core\test\components\chat_bubble_test.dart:79:    voiceNoteDurationSeconds: 15,
packages\lib_core\test\components\chat_bubble_test.dart:219:      final msg = _voiceNoteMessage();
docs\runbook\prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\runbook\prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\runbook\prod_catalog_seed.md:62:                                                / voiceNotes / vn-...
packages\lib_core\test\locale\strings_test.dart:119:    'voiceNoteSendFailed': s.voiceNoteSendFailed,
packages\lib_core\test\adapters\media_store_r2_test.dart:41:          voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_r2_test.dart:51:          voiceNoteId: 'vn_01HXYZ',
docs\runbook\multi_tenant_breach_response.md:41:| **P1 — same-day** | Audit script flagged `shopId_mismatch` on a non-PII collection (e.g., `voiceNotes` with wrong `shopId`). |
packages\lib_core\test\adapters\media_store_default_test.dart:9://   - Validation: empty / path-traversal shopId + voiceNoteId rejection
packages\lib_core\test\adapters\media_store_default_test.dart:197:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:219:            voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:236:            voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:253:            voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:265:      test('rejects empty voiceNoteId', () async {
packages\lib_core\test\adapters\media_store_default_test.dart:270:            voiceNoteId: '',
packages\lib_core\test\adapters\media_store_default_test.dart:282:      test('rejects voiceNoteId with path-traversal', () async {
packages\lib_core\test\adapters\media_store_default_test.dart:287:            voiceNoteId: '../../../etc/passwd',
packages\lib_core\test\adapters\media_store_default_test.dart:313:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:340:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:367:              voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\media_store_default_test.dart:387:          voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:404:            voiceNoteId: 'vn_01',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:228:          voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:244:        expect(doc['voiceNoteId'], equals('vn_01HXYZ'));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:245:        expect(doc['voiceNoteDurationSeconds'], equals(23));
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:256:            voiceNoteId: 'vn_01',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:276:            voiceNoteId: 'vn_01',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:295:          voiceNoteId: 'vn_min',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:304:          voiceNoteId: 'vn_max',
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:320:      test('rejects empty voiceNoteId', () async {
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:327:            voiceNoteId: '',
packages\lib_core\test\repositories\sprint3_repos_test.dart:439:          voiceNoteId: id,
packages\lib_core\test\repositories\sprint3_repos_test.dart:531:      expect(notes.first.voiceNoteId, equals('vn_sku_a'));
packages\lib_core\test\repositories\sprint3_repos_test.dart:541:        fetched.map((n) => n.voiceNoteId).toList(),
packages\lib_core\test\models\sprint3_models_test.dart:201:        voiceNoteIds: const <String>['vn_01'],
packages\lib_core\test\models\sprint3_models_test.dart:304:          voiceNoteId: 'vn_01',
packages\lib_core\test\models\sprint3_models_test.dart:321:      expect(restored.voiceNoteId, equals('vn_01'));
packages\lib_core\test\models\message_test.dart:43:        type: MessageType.voiceNote,
packages\lib_core\test\models\message_test.dart:44:        voiceNoteId: 'vn_01HXYZ',
packages\lib_core\test\models\message_test.dart:45:        voiceNoteDurationSeconds: 23,
packages\lib_core\test\models\message_test.dart:53:      expect(restored.type, equals(MessageType.voiceNote));
packages\lib_core\test\models\message_test.dart:54:      expect(restored.voiceNoteId, equals('vn_01HXYZ'));
packages\lib_core\test\models\message_test.dart:55:      expect(restored.voiceNoteDurationSeconds, equals(23));
packages\lib_core\test\models\message_test.dart:94:    test('message type voiceNote serializes as snake_case voice_note', () {
packages\lib_core\test\models\message_test.dart:102:        type: MessageType.voiceNote,
packages\lib_core\test\models\message_test.dart:103:        voiceNoteId: 'vn_1',
packages\lib_core\test\models\message_test.dart:104:        voiceNoteDurationSeconds: 10,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:55:    this.voiceNoteProgress,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:80:  final double? voiceNoteProgress;
packages\lib_core\lib\src\components\chat\chat_bubble.dart:256:      case MessageType.voiceNote:
packages\lib_core\lib\src\components\chat\chat_bubble.dart:258:          durationSeconds: message.voiceNoteDurationSeconds ?? 0,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:260:          progress: voiceNoteProgress,
packages\lib_core\lib\src\repositories\voice_note_repo.dart:2:// VoiceNoteRepo — /shops/{shopId}/voiceNotes/{voiceNoteId}.
packages\lib_core\lib\src\repositories\voice_note_repo.dart:8://   1. MediaStore.uploadVoiceNote(bytes, shopId, voiceNoteId)
packages\lib_core\lib\src\repositories\voice_note_repo.dart:63:      .collection('voiceNotes');
packages\lib_core\lib\src\repositories\voice_note_repo.dart:68:  Future<VoiceNote?> getById(String voiceNoteId) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:70:      final snap = await _collection().doc(voiceNoteId).get();
packages\lib_core\lib\src\repositories\voice_note_repo.dart:75:        'voiceNoteId': voiceNoteId,
packages\lib_core\lib\src\repositories\voice_note_repo.dart:81:        'Failed to read voice note $voiceNoteId: ${e.message ?? e.code}',
packages\lib_core\lib\src\repositories\voice_note_repo.dart:87:  /// `InventorySku.voiceNoteIds` into actual VoiceNote objects.
packages\lib_core\lib\src\repositories\voice_note_repo.dart:89:  Future<List<VoiceNote>> getByIds(List<String> voiceNoteIds) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:90:    if (voiceNoteIds.isEmpty) return const <VoiceNote>[];
packages\lib_core\lib\src\repositories\voice_note_repo.dart:91:    if (voiceNoteIds.length > 10) {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:99:          .where(FieldPath.documentId, whereIn: voiceNoteIds)
packages\lib_core\lib\src\repositories\voice_note_repo.dart:105:            'voiceNoteId': doc.id,
packages\lib_core\lib\src\repositories\voice_note_repo.dart:109:      return voiceNoteIds
packages\lib_core\lib\src\repositories\voice_note_repo.dart:126:  Future<void> create(VoiceNote voiceNote) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:127:    if (!voiceNote.hasValidDuration) {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:131:            'per PRD B1.6 AC #2, got ${voiceNote.durationSeconds}',
packages\lib_core\lib\src\repositories\voice_note_repo.dart:135:      await _collection().doc(voiceNote.voiceNoteId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\voice_note_repo.dart:136:        ...voiceNote.toJson(),
packages\lib_core\lib\src\repositories\voice_note_repo.dart:140:        'voice note created: id=${voiceNote.voiceNoteId} '
packages\lib_core\lib\src\repositories\voice_note_repo.dart:141:        'duration=${voiceNote.durationSeconds}s attachment=${voiceNote.attachmentType.name}',
packages\lib_core\lib\src\repositories\voice_note_repo.dart:146:        'Failed to create voice note ${voiceNote.voiceNoteId}: '
packages\lib_core\lib\src\repositories\voice_note_repo.dart:170:          'voiceNoteId': doc.id,
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:127:    /// Format: `{voiceNoteId}` — the full path is constructed via
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:128:    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
packages\lib_core\test\observability\observability_smoke_test.dart:42:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\test\observability\observability_smoke_test.dart:82:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\test\observability\observability_smoke_test.dart:106:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\test\observability\observability_smoke_test.dart:122:        AnalyticsEvents.voiceNoteRecorded,
packages\lib_core\lib\src\adapters\media_store_r2.dart:54:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_r2.dart:61:    required String voiceNoteId,
docs\reviews\enterprise-hardening-phase-1-security.md:238:| `/shops/{shopId}/voiceNotes/{voiceNoteId}` | `allow read: if isSignedIn()` | Metadata doc (not the audio file). Audio is Storage-gated by `isShopMember`. |
packages\lib_core\lib\src\observability\analytics_events.dart:26:  static const String voiceNoteRecorded = 'voice_note_recorded';
packages\lib_core\lib\src\locale\strings_hi.dart:377:  String get voiceNoteSendFailed =>
packages\lib_core\lib\src\locale\strings_hi.dart:1004:  String get voiceNoteButtonLabel => '🎤 आवाज़ नोट';
packages\lib_core\lib\src\locale\strings_hi.dart:1007:  String get voiceNoteAttached => 'आवाज़ नोट जुड़ गया';
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:114:                    voiceNoteId: currentVoiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:282:          final voiceNoteId =
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:291:              voiceNoteId: voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:300:              voiceNoteId: voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:305:              audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:319:              'greetingVoiceNoteId': voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:351:    required this.voiceNoteId,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:355:  final String voiceNoteId;
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:375:    if (old.voiceNoteId != widget.voiceNoteId) {
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:411:          .doc(widget.voiceNoteId)
apps\customer_app\lib\features\chat\voice_playback_controller.dart:4:// AC #1: messages with type voiceNote render as audio player (ChatBubble)
apps\customer_app\lib\features\chat\voice_playback_controller.dart:61:    required String voiceNoteId,
apps\customer_app\lib\features\chat\voice_playback_controller.dart:67:        state.activeVoiceNoteId != voiceNoteId) {
apps\customer_app\lib\features\chat\voice_playback_controller.dart:72:    if (state.activeVoiceNoteId == voiceNoteId && !state.isPlaying) {
apps\customer_app\lib\features\chat\voice_playback_controller.dart:74:        activeVoiceNoteId: voiceNoteId,
apps\customer_app\lib\features\chat\voice_playback_controller.dart:87:      activeVoiceNoteId: voiceNoteId,
apps\customer_app\lib\features\chat\voice_playback_controller.dart:109:              activeVoiceNoteId: voiceNoteId,
packages\lib_core\lib\src\models\voice_note.dart:2:// VoiceNote — Freezed model for /shops/{shopId}/voiceNotes/{voiceNoteId}.
packages\lib_core\lib\src\models\voice_note.dart:10://   gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a
packages\lib_core\lib\src\models\voice_note.dart:67:    required String voiceNoteId,
packages\lib_core\lib\src\models\voice_note.dart:83:    ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
packages\lib_core\lib\src\locale\strings_en.dart:373:  String get voiceNoteSendFailed =>
packages\lib_core\lib\src\locale\strings_en.dart:1003:  String get voiceNoteButtonLabel => 'Voice Note';
packages\lib_core\lib\src\locale\strings_en.dart:1006:  String get voiceNoteAttached => 'Voice note attached';
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:153:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:156:    _validateVoiceNoteId(voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:158:    final ref = _voiceNoteRef(shopId, voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:168:            'voiceNoteId': voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:173:        'voice note uploaded: shop=$shopId, id=$voiceNoteId, bytes=${bytes.length}',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:194:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:197:    _validateVoiceNoteId(voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:199:    final ref = _voiceNoteRef(shopId, voiceNoteId);
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:212:          'Voice note $voiceNoteId not found in shop $shopId',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:231:  ///   `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:237:  Reference _voiceNoteRef(String shopId, String voiceNoteId) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:238:    return _firebaseStorage.ref('shops/$shopId/voice_notes/$voiceNoteId.m4a');
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:257:  void _validateVoiceNoteId(String voiceNoteId) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:258:    if (voiceNoteId.isEmpty) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:261:        'voiceNoteId must not be empty',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:264:    if (voiceNoteId.contains('/') || voiceNoteId.contains('..')) {
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:267:        'voiceNoteId contains illegal characters: $voiceNoteId',
packages\lib_core\lib\src\locale\strings_base.dart:422:  String get voiceNoteSendFailed;
packages\lib_core\lib\src\locale\strings_base.dart:1098:  String get voiceNoteButtonLabel;
packages\lib_core\lib\src\locale\strings_base.dart:1101:  String get voiceNoteAttached;
packages\lib_core\lib\src\adapters\media_store.dart:166:///      `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
packages\lib_core\lib\src\adapters\media_store.dart:210:  ///   `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
packages\lib_core\lib\src\adapters\media_store.dart:212:  /// The [voiceNoteId] is the same ID used for the Firestore VoiceNote
packages\lib_core\lib\src\adapters\media_store.dart:213:  /// document under `shops/{shopId}/voice_notes/{voiceNoteId}` per SAD §5.
packages\lib_core\lib\src\adapters\media_store.dart:224:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\media_store.dart:239:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:180:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:154:    required String voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:160:    if (voiceNoteId.isEmpty) {
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:163:        'voiceNoteId must not be empty',
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:191:      'voiceNoteId': voiceNoteId,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:192:      'voiceNoteDurationSeconds': durationSeconds,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:201:        'voiceNoteId=$voiceNoteId',
docs\reviews\codex-refactor-customer-app-r2.md:2048:    required String voiceNoteId,
docs\reviews\codex-refactor-customer-app-r2.md:3241:  firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-refactor-customer-app-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 240051)
packages\lib_core\lib\src\models\message.dart:22:  /// Voice note reference. `voiceNoteId` is set; audio lives in Firebase
packages\lib_core\lib\src\models\message.dart:23:  /// Storage at the path `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`.
packages\lib_core\lib\src\models\message.dart:26:  voiceNote,
packages\lib_core\lib\src\models\message.dart:86:/// - `voiceNoteId` is set for `voiceNote` messages only
packages\lib_core\lib\src\models\message.dart:87:/// - `voiceNoteDurationSeconds` is set alongside `voiceNoteId` for UI rendering
packages\lib_core\lib\src\models\message.dart:108:    /// Present for `voiceNote` message type. References
packages\lib_core\lib\src\models\message.dart:109:    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
packages\lib_core\lib\src\models\message.dart:110:    String? voiceNoteId,
packages\lib_core\lib\src\models\message.dart:115:    int? voiceNoteDurationSeconds,
packages\lib_core\lib\src\models\message.dart:147:  bool get hasVoiceNote => type == MessageType.voiceNote && voiceNoteId != null;
packages\lib_core\lib\src\adapters\comms_channel.dart:196:  /// resulting [voiceNoteId]. This adapter does NOT upload audio — it
packages\lib_core\lib\src\adapters\comms_channel.dart:201:  /// Firestore backend: creates a Message doc with `type: voiceNote`.
packages\lib_core\lib\src\adapters\comms_channel.dart:208:    required String voiceNoteId,
docs\reviews\codex-refactor-customer-app-r1.md:2303:  C:\Alok\Business Projects\Almira-Project\firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
docs\reviews\codex-refactor-customer-app-r1.md:2313:  C:\Alok\Business Projects\Almira-Project\firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
docs\reviews\codex-phase-A-prod-readiness-r3.md:139:+# Copies catalog collections (inventory, curatedShortlists, theme, voiceNotes
docs\reviews\codex-phase-A-prod-readiness-r3.md:1115:+//     { startedAt, completedAt, durationMs, outputUri, operationName,
docs\reviews\codex-phase-A-prod-readiness-r3.md:1118:+//     { startedAt, failedAt, durationMs, error, projectId,
docs\reviews\codex-phase-A-prod-readiness-r3.md:1205:+            durationMs: Date.now() - startedMs,
docs\reviews\codex-phase-A-prod-readiness-r3.md:1237:+      const durationMs = completedAt.getTime() - startedMs;
docs\reviews\codex-phase-A-prod-readiness-r3.md:1244:+        durationMs,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\models\\voice_note.dart; "'$lines=Get-Content firestore.rules; 270..330 | % { '"'{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 524ms:
// =============================================================================
// VoiceNote â€” Freezed model for /shops/{shopId}/voiceNotes/{voiceNoteId}.
//
// Schema per SAD Â§5 VoiceNote entity. VoiceNote is the core Bharosa pillar
// primitive â€” every voice-note-enabled screen (B1.2 landing greeting, B1.5
// SKU detail, B1.7 chat reply, B1.8 greeting update, B1.10 away banner)
// references these documents.
//
// **Audio file location:** Firebase Storage at
//   gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a
// Uploaded via MediaStore.uploadVoiceNote (Phase 1.1). The Firestore doc
// itself holds ONLY metadata â€” the audio bytes are in Storage.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_note.freezed.dart';
part 'voice_note.g.dart';

/// The types of thing a voice note can be attached to â€” per SAD Â§5 schema.
enum VoiceNoteAttachment {
  /// Attached to an InventorySku document (played inline in B1.5).
  @JsonValue('sku')
  sku,

  /// Attached to a Project â€” shopkeeper's voice reply in a Project chat
  /// thread (B1.7). Also references the Project via messages sub-sub-
  /// collection.
  @JsonValue('project')
  project,

  /// Attached to a specific customer â€” the shopkeeper's voice memo ABOUT
  /// this customer (stored in customer_memory). Not a chat message.
  @JsonValue('customer')
  customer,

  /// Attached to the shop's presence status â€” "I'm at a wedding, back by
  /// 6 PM" pre-recorded away voice notes (B1.10).
  @JsonValue('absence_status')
  absenceStatus,

  /// Attached to the shop's landing (the greeting voice note every
  /// customer hears on first app open per B1.3).
  @JsonValue('shop_landing')
  shopLanding,
}

/// The operator who recorded a voice note. Subset of [OperatorRole] â€” only
/// `bhaiya` and `beta` record voice notes (munshi does not). Matches the
/// SAD Â§5 VoiceNote.authorRole field constraint.
enum VoiceNoteAuthorRole {
  /// Sunil-bhaiya himself â€” the primary voice the customer expects to hear.
  @JsonValue('bhaiya')
  bhaiya,

  /// The son / nephew â€” secondary voice for routine notes when bhaiya
  /// is away or busy.
  @JsonValue('beta')
  beta,
}

/// The voice note metadata document.
@freezed
class VoiceNote with _$VoiceNote {
  /// Construct a VoiceNote.
  const factory VoiceNote({
    required String voiceNoteId,
    required String shopId,

    /// UID of the Operator who recorded it.
    required String authorUid,

    /// Operator role at record time. Denormalized so the customer-side
    /// render doesn't need a second read into the operators collection
    /// just to show "à¤†à¤µà¤¾à¤œà¤¼: à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾" vs "à¤†à¤µà¤¾à¤œà¤¼: à¤†à¤¦à¤¿à¤¤à¥à¤¯ (à¤¬à¥‡à¤Ÿà¤¾)".
    required VoiceNoteAuthorRole authorRole,

    /// Duration in seconds. PRD B1.6 AC #2 enforces [5, 60]. Stored up
    /// front so the waveform player can render without loading the audio.
    required int durationSeconds,

    /// Firebase Storage path (NOT a URL). Format:
    ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
    /// Matches `MediaStore.uploadVoiceNote` path contract (Phase 1.1).
    /// The download URL is resolved lazily via `MediaStore.getVoiceNoteUrl`.
    required String audioStorageRef,

    /// Audio file size in bytes. Used for the S4.16 media-spend telemetry
    /// tile + cost forecasting per ADR-014.
    required int audioSizeBytes,

    /// What this voice note is attached to. Type-safe enum.
    required VoiceNoteAttachment attachmentType,

    /// ID of the attached entity (SKU ID, Project ID, customer UID, etc.)
    /// Resolution depends on [attachmentType].
    required String attachmentRefId,
    required DateTime recordedAt,

    /// Transcription of the voice note. NULL in v1 â€” deferred to v1.5+
    /// per Brief Â§10 (STT is not free-tier-friendly in 2026).
    String? transcript,
  }) = _VoiceNote;

  /// JSON round-trip for Firestore serialization.
  factory VoiceNote.fromJson(Map<String, dynamic> json) =>
      _$VoiceNoteFromJson(json);

  const VoiceNote._();

  /// True iff duration is within the PRD B1.6 AC #2 bounds [5, 60]. Used
  /// by the repo to double-check before writing, as a defense-in-depth
  /// layer above the security rule.
  bool get hasValidDuration => durationSeconds >= 5 && durationSeconds <= 60;

  /// True iff this voice note was recorded by Sunil-bhaiya himself (as
  /// opposed to his beta). Used by the landing greeting UI to decide
  /// whether to label as "à¤¸à¥à¤µà¤¾à¤—à¤¤ à¤¸à¤‚à¤¦à¥‡à¤¶" (if bhaiya) vs "à¤†à¤¦à¤¿à¤¤à¥à¤¯ à¤•à¤¾ à¤¸à¤‚à¤¦à¥‡à¤¶"
  /// (if beta â€” in the absence-presence fallback per B1.10).
  bool get isByBhaiya => authorRole == VoiceNoteAuthorRole.bhaiya;
}
  270:       match /inventory/{skuId} {
  271:         allow read: if isSignedIn();
  272:         allow create, update: if isShopOperator(shopId)
  273:                               && shopIdMatches(shopId)
  274:                               && shopIsWritable(shopId);
  275:         // Soft-delete only per PRD PQ-D â€” `isActive: false` via update.
  276:         // Hard-delete forbidden in v1.
  277:         allow delete: if false;
  278:       }
  279: 
  280:       // ---------------------------------------------------------------------
  281:       // /shops/{shopId}/voiceNotes/{voiceNoteId} â€” per PRD B1.6/B1.7/B1.8/B1.10.
  282:       // Phase 1.9 add.
  283:       // ---------------------------------------------------------------------
  284:       // Read: public to any shop member â€” customers hear voice notes
  285:       //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
  286:       //       B1.10 away banner. The audio file itself is in Cloud Storage
  287:       //       and is governed by storage.rules (Sprint 3+ delta).
  288:       // Write: operator-only. Only bhaiya + beta record voice notes per
  289:       //       VoiceNoteAuthorRole enum. Munshi cannot.
  290: 
  291:       match /voiceNotes/{voiceNoteId} {
  292:         allow read: if isSignedIn();
  293:         allow create, update: if isShopOperator(shopId)
  294:                               && callerRole() != 'munshi'
  295:                               && shopIdMatches(shopId)
  296:                               && shopIsWritable(shopId);
  297:         // Voice notes are append-only per SAD Â§5 â€” no delete path.
  298:         allow delete: if false;
  299:       }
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "golden_hour_photos|GoldenHour" -n apps packages tools firestore.rules docs | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 607ms:
firestore.rules:1054:      // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
firestore.rules:1058:      match /golden_hour_photos/{photoId} {
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
apps\shopkeeper_app\test\inventory_test.dart:58:      expect(hi.skuGoldenHourPhotoButton, isNotEmpty);
apps\shopkeeper_app\test\inventory_test.dart:94:      expect(en.skuGoldenHourPhotoButton, isNotEmpty);
apps\shopkeeper_app\test\inventory_test.dart:127:      hi.skuGoldenHourPhotoButton,
apps\shopkeeper_app\test\inventory_test.dart:151:      en.skuGoldenHourPhotoButton,
apps\shopkeeper_app\test\inventory_test.dart:317:      expect(sku.hasGoldenHourPhoto, isFalse);
apps\shopkeeper_app\test\inventory_test.dart:379:      expect(find.text(strings.skuGoldenHourPhotoButton), findsOneWidget);
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
tools\src\seed_synthetic_shop_0.ts:279:  // 14. /shops/{shopId}/golden_hour_photos/{photoId}
tools\src\seed_synthetic_shop_0.ts:280:  batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
tools\src\seed_prod_catalog.ts:13://   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
tools\src\seed_prod_catalog.ts:256:  'golden_hour_photos',
docs\architecture-source-of-truth.md:333:        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\architecture-source-of-truth.md:458:  ├── golden_hour_photos/{photoId}
apps\shopkeeper_app\lib\routes\router.dart:158:          return GoldenHourCaptureScreen(
docs\reviews\codex-20260428-1933-clean.md:603:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1933-clean.md:728:+  ├── golden_hour_photos/{photoId}
docs\runbook\prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\runbook\prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\runbook\prod_catalog_seed.md:63:                                                / golden_hour_photos / gh-...
docs\reviews\codex-20260428-1919-final.md:599:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1919-final.md:724:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1919-final.md:5484:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-20260428-1919-final.md:5488:      match /golden_hour_photos/{photoId} {
docs\production-readiness-review-2026-05-06.md:30:| `golden_hour_photos` | 0 | n/a |
tools\src\cross_tenant_integrity.test.ts:244:        .collection('golden_hour_photos')
tools\src\cross_tenant_integrity.test.ts:342:// golden_hour_photos all use isSignedIn() and are intentionally public.
tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
tools\src\cross_tenant_integrity.test.ts:367:  'golden_hour_photos',
docs\reviews\codex-20260428-1857-rerun.md:599:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1857-rerun.md:724:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1857-rerun.md:9154:_bmad-output/planning-artifacts/solution-architecture.md-778-- `golden_hour_photos/{photoId}` — Golden Hour SKU photos
docs\reviews\codex-20260428-1857-rerun.md:9240:_bmad-output/planning-artifacts/solution-architecture.md-1598-        'golden_hour_photos', 'theme', 'feature_flags',
docs\reviews\codex-20260428-1857-rerun.md:9276:_bmad-output/planning-artifacts/solution-architecture.md-2370-        'golden_hour_photos', 'theme', 'feature_flags', 'feedback',
docs\reviews\codex-20260428-1857-rerun.md:9565:586-      // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
docs\reviews\codex-20260428-1857-rerun.md:9569:590-      match /golden_hour_photos/{photoId} {
docs\reviews\codex-20260428-1806.md:599:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1806.md:724:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1806.md:5996:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-20260428-1806.md:6000:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-20260428-1949-final2.md:654:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1949-final2.md:779:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1949-final2.md:4273:-            child: GoldenHourPhotoView(
docs\reviews\codex-20260428-1949-final2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 297122)
packages\lib_core\test\components\browse_test.dart:8://   4. GoldenHourPhotoView — renders image, asli roop toggle
packages\lib_core\test\components\browse_test.dart:364:  // 4. GoldenHourPhotoView
packages\lib_core\test\components\browse_test.dart:367:  group('GoldenHourPhotoView', () {
packages\lib_core\test\components\browse_test.dart:373:            body: GoldenHourPhotoView(
packages\lib_core\test\components\browse_test.dart:391:            body: GoldenHourPhotoView(
packages\lib_core\test\components\browse_test.dart:409:            body: GoldenHourPhotoView(
docs\reviews\codex-20260428-1942-p3.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1942-p3.md:733:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1942-p3.md:7668:docs/architecture-source-of-truth.md-458-  ├── golden_hour_photos/{photoId}
docs\reviews\codex-phase-5b-r1.md:1058:798	      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-5b-r1.md:1062:802	      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-5b-r1.md:2576:241	        .collection('golden_hour_photos')
docs\reviews\codex-phase-5b-r1.md:2674:339	// golden_hour_photos all use isSignedIn() and are intentionally public.
docs\reviews\codex-phase-5b-r1.md:2691:356	// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-5b-r1.md:2699:364	  'golden_hour_photos',
docs\reviews\codex-20260428-1937-pass.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1937-pass.md:733:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1937-pass.md:7489:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-20260428-1937-pass.md:7493:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-20260428-2010-p0final3.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-2010-p0final3.md:733:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-2010-p0final3.md:8744:590-      match /golden_hour_photos/{photoId} {
packages\lib_core\test\models\sprint3_models_test.dart:170:    test('hasGoldenHourPhoto is false when no photo IDs attached', () {
packages\lib_core\test\models\sprint3_models_test.dart:184:      expect(sku.hasGoldenHourPhoto, isFalse);
packages\lib_core\test\models\sprint3_models_test.dart:188:    test('hasGoldenHourPhoto is true when at least one ID present', () {
packages\lib_core\test\models\sprint3_models_test.dart:204:      expect(sku.hasGoldenHourPhoto, isTrue);
docs\reviews\codex-phase-5a-r4.md:1650:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-5a-r4.md:1654:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-20260428-2006-p0final2.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-2006-p0final2.md:733:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-2006-p0final2.md:10319:590-      match /golden_hour_photos/{photoId} {
packages\lib_core\test\locale\strings_test.dart:185:    'skuGoldenHourPhotoButton': s.skuGoldenHourPhotoButton,
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:2:// GoldenHourCaptureScreen — S4.5: golden hour photo capture for SKUs.
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:8:// AC #5: GoldenHourPhoto Firestore doc created
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:26:/// creates a GoldenHourPhoto doc, and updates the SKU's photo array.
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:27:class GoldenHourCaptureScreen extends ConsumerStatefulWidget {
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:28:  const GoldenHourCaptureScreen({
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:38:  ConsumerState<GoldenHourCaptureScreen> createState() =>
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:39:      _GoldenHourCaptureScreenState();
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:42:class _GoldenHourCaptureScreenState
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:43:    extends ConsumerState<GoldenHourCaptureScreen> {
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:286:      // AC #5: create GoldenHourPhoto Firestore doc
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:290:          .collection('golden_hour_photos')
docs\reviews\codex-20260428-1956-p0only.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1956-p0only.md:733:+  ├── golden_hour_photos/{photoId}
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:312:                      builder: (_) => GoldenHourCaptureScreen(
apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:327:                  strings.skuGoldenHourPhotoButton,
docs\reviews\codex-20260428-1959-p0final.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-1959-p0final.md:733:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-20260428-1959-p0final.md:4692:RowshopTextPrimaryfontFamilyEnglishDisplayfontStyletextBaseline₹addAllGoldenHourPhotoViewgoldenHourImageUrlworkingLight
docs\reviews\codex-20260428-1959-p0final.md:4693:ImageUrlasliRoopLabelgoldenHourToggleLabel_GoldenHourPhotoViewState_showAsliimageUrlhorizontalverticalShortlistScreensh
docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
docs\reviews\enterprise-hardening-phase-1-security.md:240:| `/shops/{shopId}/golden_hour_photos/{photoId}` | `allow read: if isSignedIn()` | Photo metadata (Cloudinary URL). Not PII. |
docs\reviews\codex-phase-5a-r2.md:1373:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-5a-r2.md:1377:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-5a-r2.md:2155:        .collection('golden_hour_photos')
packages\lib_core\lib\src\locale\strings_hi.dart:534:  String get skuGoldenHourPhotoButton => 'Golden Hour फ़ोटो लीजिए';
packages\lib_core\lib\src\locale\strings_en.dart:531:  String get skuGoldenHourPhotoButton => 'Capture Golden Hour photo';
packages\lib_core\lib\src\locale\strings_base.dart:578:  String get skuGoldenHourPhotoButton;
docs\reviews\codex-phase-6-r6-final.md:2268:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)
docs\reviews\codex-phase-6-r6-final.md:3129:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)
docs\reviews\codex-phase-6-r6-final.md:10786:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-6-r6-final.md:10790:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-A-prod-readiness-r3.md:140:+# metadata, golden_hour_photos metadata) from a source env (dev|staging) to
docs\reviews\codex-phase-A-prod-readiness-r3.md:1699:+//   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
docs\reviews\codex-phase-A-prod-readiness-r3.md:1942:+  'golden_hour_photos',
docs\reviews\codex-phase-A-prod-readiness-r3.md:6322: 1054:       // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-A-prod-readiness-r3.md:6326: 1058:       match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-A-prod-readiness-r3.md:8911:docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r3.md:8917:tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-A-prod-readiness-r3.md:8926:docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
docs\reviews\codex-phase-A-prod-readiness-r3.md:8927:docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
docs\reviews\codex-phase-A-prod-readiness-r3.md:8933:docs\runbook\prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\reviews\codex-phase-A-prod-readiness-r3.md:8934:docs\runbook\prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r3.md:9113:docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r3.md:9119:tools\src\cross_tenant_integrity.test.ts:359:// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-A-prod-readiness-r3.md:9128:docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
docs\reviews\codex-phase-A-prod-readiness-r3.md:9129:docs\prod-readiness-sessions\P3-infra-seed-launcher-ci.md:24:   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
docs\reviews\codex-phase-A-prod-readiness-r3.md:9135:docs\runbook\prod_catalog_seed.md:4:theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\reviews\codex-phase-A-prod-readiness-r3.md:9136:docs\runbook\prod_catalog_seed.md:24:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r3.md:9491:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "golden_hour_photos|GoldenHour" -n apps packages tools firestore.rules docs | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-2016-p0final4.md:608:+        Browse["browse/<br/>ShortlistScreen<br/>SkuDetailCard<br/>GoldenHourPhotoView"]
docs\reviews\codex-20260428-2016-p0final4.md:733:+  ├── golden_hour_photos/{photoId}
docs\reviews\codex-phase-A-prod-readiness-r2.md:89:+# metadata, golden_hour_photos metadata) from a source env (dev|staging) to
docs\reviews\codex-phase-A-prod-readiness-r2.md:3005:+theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\reviews\codex-phase-A-prod-readiness-r2.md:3025:+  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r2.md:3064:+                                                / golden_hour_photos / gh-...
docs\reviews\codex-phase-A-prod-readiness-r2.md:3275:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r2.md:6286:+//   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
docs\reviews\codex-phase-A-prod-readiness-r2.md:6529:+  'golden_hour_photos',
docs\reviews\codex-phase-A-prod-readiness-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 656759)
docs\reviews\codex-phase-7a-r3.md:11907:  docs\architecture-source-of-truth.md:458:  ├── golden_hour_photos/{photoId}
docs\reviews\codex-phase-6-r2.md:2180: 925:       // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-6-r2.md:2184: 929:       match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-6-r2.md:3532:  tools\src\cross_tenant_integrity.test.ts:339:// golden_hour_photos all use isSignedIn() and are intentionally public.
docs\reviews\codex-phase-5b-r7.md:1790:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-5b-r7.md:1794:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-5b-r7.md:2348: 887:       // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-5b-r7.md:3115:      // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
docs\reviews\codex-phase-5b-r7.md:3119:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-5b-r7.md:4811: 241:         .collection('golden_hour_photos')
docs\reviews\codex-phase-5b-r7.md:4909: 339: // golden_hour_photos all use isSignedIn() and are intentionally public.
docs\reviews\codex-phase-5b-r7.md:4926: 356: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
docs\reviews\codex-phase-5b-r7.md:4934: 364:   'golden_hour_photos',
docs\reviews\codex-phase-5b-r7.md:5418:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)
docs\reviews\codex-phase-5b-r7.md:6280:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)
docs\reviews\codex-phase-6-r5.md:495:       // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
docs\reviews\codex-phase-6-r5.md:499:       match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-6-r5.md:1428:       // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
docs\reviews\codex-phase-6-r5.md:1432:       match /golden_hour_photos/{photoId} {
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:2:// GoldenHourPhotoView — full-width hero photo with "asli roop" toggle.
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:23:class GoldenHourPhotoView extends StatefulWidget {
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:40:  const GoldenHourPhotoView({
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:50:  State<GoldenHourPhotoView> createState() => _GoldenHourPhotoViewState();
packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:53:class _GoldenHourPhotoViewState extends State<GoldenHourPhotoView> {
docs\reviews\codex-phase-7a-r6.md:4897:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)
docs\reviews\codex-phase-7a-r6.md:5758:  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)
packages\lib_core\lib\src\models\inventory_sku.dart:157:  bool get hasGoldenHourPhoto => goldenHourPhotoIds.isNotEmpty;
docs\reviews\codex-phase-6-r1.md:774:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-6-r1.md:778:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-6-r1.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 273771)
docs\reviews\codex-phase-6-r4.md:1965:      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
docs\reviews\codex-phase-6-r4.md:1969:      match /golden_hour_photos/{photoId} {
docs\reviews\codex-phase-6-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 331410)
docs\reviews\codex-phase-A-prod-readiness-r1.md:162:+# metadata, golden_hour_photos metadata) from a source env (dev|staging) to
docs\reviews\codex-phase-A-prod-readiness-r1.md:3077:+theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
docs\reviews\codex-phase-A-prod-readiness-r1.md:3097:+  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
docs\reviews\codex-phase-A-prod-readiness-r1.md:3136:+                                                / golden_hour_photos / gh-...
docs\reviews\codex-phase-A-prod-readiness-r1.md:3347:+| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\reviews\codex-phase-A-prod-readiness-r1.md:6297:+//   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
docs\reviews\codex-phase-A-prod-readiness-r1.md:6538:+  'golden_hour_photos',
docs\reviews\codex-phase-A-prod-readiness-r1.md:11322:packages\lib_core\lib\src\adapters\media_store.dart:14:// See SAD §5 GoldenHourPhoto + VoiceNote entities for the 
docs\reviews\codex-phase-A-prod-readiness-r1.md:11575:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/voice_note.dart | Select-Object -First 160 | ForEach-Object -Begin {$i=1} -Process {"{0,4}: {1}" -f $i++, $_}; Get-ChildItem packages/lib_core/lib/src/models -Filter *.dart | Select-String -Pattern "class Golden|GoldenHour|golden" -Context 0,80 | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-phase-A-prod-readiness-r1.md:11853:> packages\lib_core\lib\src\models\inventory_sku.dart:157:  bool get hasGoldenHourPhoto => 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13206:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem packages apps functions -Recurse -Include *.dart,*.ts,*.rules | Select-String -Pattern "goldenHourPhotos|golden_hour_photos|GoldenHour" | Select-Object -First 160' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-phase-A-prod-readiness-r1.md:13228:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path packages,apps,functions -Recurse -Include *.dart,*.ts,*.rules | Select-String -Pattern "goldenHourPhotos|golden_hour_photos|GoldenHour" | Select-Object -First 160' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-phase-A-prod-readiness-r1.md:13231:packages\lib_core\lib\src\adapters\media_store.dart:14:// See SAD §5 GoldenHourPhoto + VoiceNote entities for the 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13233:packages\lib_core\lib\src\adapters\media_store.dart:32:  /// `shops/{shopId}/golden_hour_photos/{photoId}` per SAD §5. 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13237:`GoldenHourPhoto`,
docs\reviews\codex-phase-A-prod-readiness-r1.md:13238:packages\lib_core\lib\src\adapters\media_store.dart:178:  /// the caller stores in Firestore (on `GoldenHourPhoto`, 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13240:packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:2:// GoldenHourPhotoView — full-width hero 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13244:packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:23:class GoldenHourPhotoView extends 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13249:packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:40:  const GoldenHourPhotoView({
docs\reviews\codex-phase-A-prod-readiness-r1.md:13252:packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:50:  State<GoldenHourPhotoView> createState() 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13253:=> _GoldenHourPhotoViewState();
docs\reviews\codex-phase-A-prod-readiness-r1.md:13254:packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart:53:class _GoldenHourPhotoViewState extends 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13255:State<GoldenHourPhotoView> {
docs\reviews\codex-phase-A-prod-readiness-r1.md:13281:packages\lib_core\lib\src\locale\strings_base.dart:578:  String get skuGoldenHourPhotoButton;
docs\reviews\codex-phase-A-prod-readiness-r1.md:13291:packages\lib_core\lib\src\locale\strings_en.dart:531:  String get skuGoldenHourPhotoButton => 'Capture Golden Hour 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13302:packages\lib_core\lib\src\locale\strings_hi.dart:534:  String get skuGoldenHourPhotoButton => 'Golden Hour फ़ोटो 
docs\reviews\codex-phase-A-prod-readiness-r1.md:13307:packages\lib_core\lib\src\models\inventory_sku.dart:157:  bool get hasGoldenHourPhoto => goldenHourPhotoIds.isNotEmpty;
docs\reviews\codex-phase-A-prod-readiness-r1.md:13356:packages\lib_core\test\components\browse_test.dart:8://   4. GoldenHourPhotoView — renders image, asli roop toggle
docs\reviews\codex-phase-A-prod-readiness-r1.md:13361:packages\lib_core\test\components\browse_test.dart:364:  // 4. GoldenHourPhotoView

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps'"\\shopkeeper_app\\lib\\features\\inventory\\golden_hour_capture_screen.dart; 270..315 | % { '{0,5}: {1}' -f "'$_,$lines[$_-1] }; $lines=Get-Content tools'"\\src\\seed_synthetic_shop_0.ts; 238..292 | % { '{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 712ms:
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
  238:       type: 'text',
  239:       text: 'Test message 1',
  240:       createdAt: new Date(),
  241:     },
  242:   );
  243: 
  244:   // 11. /shops/{shopId}/voiceNotes/{noteId}
  245:   batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
  246:     shopId: shop.shopId,
  247:     storagePath: `shops/${shop.shopId}/voice_notes/vn-1.aac`,
  248:     durationMs: 1000,
  249:     createdAt: new Date(),
  250:   });
  251: 
  252:   // 12. /shops/{shopId}/udhaarLedger/{ledgerId}  (accounting mirror, ADR-010)
  253:   // Deliberately uses ONLY allowed field names â€” no `interest`, no `dueDate`.
  254:   // SAD v1.0.4 Fn 3 RBI guardrails: reminderOptInByBhaiya (explicit opt-in,
  255:   // default false), reminderCountLifetime (capped at 3), reminderCadenceDays
  256:   // (7â€“30 day range, default 14). Per PRD S4.10 AC #7/#8/#9.
  257:   batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
  258:     shopId: shop.shopId,
  259:     customerId: 'cust-1',
  260:     recordedAmount: 10000,
  261:     runningBalance: 10000,
  262:     acknowledgedAt: new Date(),
  263:     partialPaymentReferences: [],
  264:     // ---- SAD v1.0.4 RBI guardrails ----
  265:     reminderOptInByBhaiya: false, // MUST be explicitly opted in by operator
  266:     reminderCountLifetime: 0, // incremented by sendUdhaarReminder, capped at 3
  267:     reminderCadenceDays: 14, // default; operator adjustable 7â€“30
  268:   });
  269: 
  270:   // 13. /shops/{shopId}/customer_memory/{memId}
  271:   batch.set(shopRef.collection('customer_memory').doc('mem-1'), {
  272:     shopId: shop.shopId,
  273:     customerId: 'cust-1',
  274:     note: 'Daughter pursuing MBBS, family from Lucknow originally',
  275:     createdBy: shop.ownerUid,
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
  289:   batch.set(shopRef.collection('featureFlags').doc('active'), {
  290:     shopId: shop.shopId,
  291:     default_locale: 'hi', // Constraint 4 honored; flipped to 'en' only as END STATE B fallback
  292:     decision_circle_enabled: false,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content .firebaserc; Get-Content .github\\workflows\\deploy-production.yml" in C:\Alok\Business Projects\Almira-Project
 succeeded in 997ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\required_secrets.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 819ms:
{
  "_comment": "List of Cloud Function secret names that MUST exist in Google Secret Manager (project yugma-dukaan-prod) before .github/workflows/deploy-production.yml can deploy. The 'Verify required Cloud Function secrets are set' step in that workflow reads this file and aborts the deploy if any listed secret is missing. To add a new required secret: add its name to the array below, then provision it via `firebase functions:secrets:set <NAME> --project production`. Keep this list in sync with `defineSecret(...)` calls in functions/src/.",
  "secrets": [
    "JOIN_TOKEN_HMAC_SECRET",
    "GITHUB_PAT"
  ]
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"GITHUB_PAT|defineSecret|secrets:\" functions\\src functions\\test -n" in C:\Alok\Business Projects\Almira-Project
 succeeded in 568ms:
functions\test\trigger_marketing_rebuild.test.ts:11://   4. Empty GITHUB_PAT logs error and returns
functions\test\trigger_marketing_rebuild.test.ts:85:// ---- Mock defineSecret ----
functions\test\trigger_marketing_rebuild.test.ts:90:  defineSecret: jest.fn((_name: string) => ({
functions\test\trigger_marketing_rebuild.test.ts:230:  // 4. Empty GITHUB_PAT
functions\test\trigger_marketing_rebuild.test.ts:240:      expect.stringContaining('GITHUB_PAT secret is empty'),
functions\src\provision_new_shop.ts:45:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions\src\generate_wa_me_link.ts:56:    // Manager: set with `firebase functions:secrets:set
functions\src\generate_wa_me_link.ts:58:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions\src\lib\hmac_join_token.ts:40: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
functions\src\lib\hmac_join_token.ts:52:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
functions\src\join_decision_circle.ts:58:    // Manager: set with `firebase functions:secrets:set
functions\src\join_decision_circle.ts:60:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions\src\trigger_marketing_rebuild.ts:18://   #3: GitHub PAT rotation → update via `firebase functions:secrets:set GITHUB_PAT`
functions\src\trigger_marketing_rebuild.ts:20:// Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
functions\src\trigger_marketing_rebuild.ts:29:import { defineSecret, defineString } from 'firebase-functions/params';
functions\src\trigger_marketing_rebuild.ts:34:const githubPat = defineSecret('GITHUB_PAT');
functions\src\trigger_marketing_rebuild.ts:64:    secrets: [githubPat],
functions\src\trigger_marketing_rebuild.ts:151:        'GITHUB_PAT secret is empty — cannot trigger workflow_dispatch. ' +
functions\src\trigger_marketing_rebuild.ts:152:          'Run: firebase functions:secrets:set GITHUB_PAT',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/index.ts; Get-Content functions\\src\\index.ts" in C:\Alok\Business Projects\Almira-Project
 succeeded in 597ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\test\\firestore_backup.test.ts -TotalCount 360" in C:\Alok\Business Projects\Almira-Project
 succeeded in 605ms:
// =============================================================================
// firestoreBackup tests â€” prod-readiness A9, drift Â§15.2.X.
//
// Coverage:
//   1. Happy path: export submitted, /system/firestore_backups/history/{auto}
//      written with completedAt + outputUri + operationName.
//   2. Failure path: exportDocuments throws â†’ error logged + history doc
//      written with failedAt + error.
//   3. Project-id resolution failure: no GCLOUD_PROJECT â†’ audit row written
//      with `error` field, never calls exportDocuments.
//   4. Schedule + region + retryCount config matches the project invariant
//      (asia-south1, retryCount=0, schedule '0 4 * * *', timezone Asia/Kolkata).
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// â”€â”€ Capture the onSchedule handler + config â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
let capturedHandler: (() => Promise<void>) | null = null;
let capturedConfig: any = null;

jest.mock('firebase-functions/v2/scheduler', () => ({
  onSchedule: jest.fn((config: any, handler: any) => {
    capturedConfig = config;
    capturedHandler = handler;
    return handler;
  }),
}));

// â”€â”€ Mock logger â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockLoggerInfo = jest.fn();
const mockLoggerError = jest.fn();
const mockLoggerWarn = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: mockLoggerInfo,
    error: mockLoggerError,
    warn: mockLoggerWarn,
  },
}));

// â”€â”€ Mock v1.FirestoreAdminClient (the LRO export client) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockExportDocuments = jest.fn();
const mockDatabasePath = jest.fn(
  (projectId: string, db: string) => `projects/${projectId}/databases/${db}`,
);

jest.mock('firebase-admin/firestore', () => ({
  v1: {
    FirestoreAdminClient: jest.fn().mockImplementation(() => ({
      exportDocuments: mockExportDocuments,
      databasePath: mockDatabasePath,
    })),
  },
}));

// â”€â”€ Mock firebase-admin (data-plane firestore for audit writes) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockHistoryAdd = jest.fn(async () => ({ id: 'audit_doc_id' }));
const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'system') {
      return {
        doc: (_docId: string) => ({
          collection: (_sub: string) => ({
            add: mockHistoryAdd,
          }),
        }),
      };
    }
    return {};
  },
}));
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};
(mockFirestore as any).Timestamp = {
  fromDate: (d: Date) => ({ _seconds: Math.floor(d.getTime() / 1000) }),
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
}));

// â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const ORIGINAL_ENV = { ...process.env };

function resetEnv(): void {
  process.env = { ...ORIGINAL_ENV };
  // Default project id for happy-path tests; tests can override / delete.
  process.env.GCLOUD_PROJECT = 'yugma-dukaan-test';
}

async function loadModule(): Promise<void> {
  jest.resetModules();
  await jest.isolateModulesAsync(async () => {
    await import('../src/firestore_backup');
  });
}

beforeEach(async () => {
  jest.clearAllMocks();
  resetEnv();
  await loadModule();
});

afterAll(() => {
  process.env = ORIGINAL_ENV;
});

// â”€â”€ Tests â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

describe('firestoreBackup â€” onSchedule config (drift Â§15.2.X invariants)', () => {
  test('schedule, region, retryCount, timezone match project invariants', () => {
    expect(capturedConfig).toEqual(
      expect.objectContaining({
        schedule: '0 4 * * *',
        timeZone: 'Asia/Kolkata',
        region: 'asia-south1',
        retryCount: 0,
        memory: '256MiB',
      }),
    );
  });
});

describe('firestoreBackup â€” happy path', () => {
  test('submits export to gs://{projectId}-firestore-backups/{date} and writes audit row', async () => {
    expect(capturedHandler).not.toBeNull();

    mockExportDocuments.mockResolvedValueOnce([
      { name: 'projects/yugma-dukaan-test/databases/(default)/operations/op_123' },
    ]);

    await capturedHandler!();

    // exportDocuments called with correct database path + bucket prefix.
    expect(mockExportDocuments).toHaveBeenCalledTimes(1);
    const [exportArgs] = mockExportDocuments.mock.calls[0] as any[];
    expect(exportArgs.name).toBe(
      'projects/yugma-dukaan-test/databases/(default)',
    );
    expect(exportArgs.outputUriPrefix).toMatch(
      /^gs:\/\/yugma-dukaan-test-firestore-backups\/\d{4}-\d{2}-\d{2}$/,
    );
    expect(exportArgs.collectionIds).toEqual([]); // all collection groups

    // Audit row written with success shape.
    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
    expect(auditDoc).toEqual(
      expect.objectContaining({
        outputUri: expect.stringMatching(
          /^gs:\/\/yugma-dukaan-test-firestore-backups\/\d{4}-\d{2}-\d{2}$/,
        ),
        operationName:
          'projects/yugma-dukaan-test/databases/(default)/operations/op_123',
        projectId: 'yugma-dukaan-test',
        executedByUid: 'system_firestore_backup',
        durationMs: expect.any(Number),
      }),
    );
    expect(auditDoc.completedAt).toBeDefined();
    expect(auditDoc.startedAt).toBeDefined();
    expect(auditDoc.failedAt).toBeUndefined();
    expect(auditDoc.error).toBeUndefined();

    // No error logger calls on success.
    expect(mockLoggerError).not.toHaveBeenCalled();
  });

  test('uses GCP_PROJECT when GCLOUD_PROJECT is unset', async () => {
    delete process.env.GCLOUD_PROJECT;
    process.env.GCP_PROJECT = 'yugma-dukaan-fallback';
    loadModule();

    mockExportDocuments.mockResolvedValueOnce([{ name: 'op/abc' }]);

    await capturedHandler!();

    const [exportArgs] = mockExportDocuments.mock.calls[0] as any[];
    expect(exportArgs.name).toBe(
      'projects/yugma-dukaan-fallback/databases/(default)',
    );
    expect(exportArgs.outputUriPrefix).toMatch(
      /^gs:\/\/yugma-dukaan-fallback-firestore-backups\//,
    );
  });
});

describe('firestoreBackup â€” failure paths', () => {
  test('export RPC failure logs error and writes failure audit row', async () => {
    mockExportDocuments.mockRejectedValueOnce(
      new Error('PERMISSION_DENIED: missing roles/datastore.importExportAdmin'),
    );

    await capturedHandler!();

    // Error logger fired with structured fields.
    expect(mockLoggerError).toHaveBeenCalledWith(
      'firestoreBackup: export failed',
      expect.objectContaining({
        projectId: 'yugma-dukaan-test',
        error: expect.stringContaining('PERMISSION_DENIED'),
      }),
    );

    // Audit row written with failure shape.
    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
    expect(auditDoc).toEqual(
      expect.objectContaining({
        error: expect.stringContaining('PERMISSION_DENIED'),
        projectId: 'yugma-dukaan-test',
        executedByUid: 'system_firestore_backup',
      }),
    );
    expect(auditDoc.failedAt).toBeDefined();
    expect(auditDoc.completedAt).toBeUndefined();
  });

  test('missing project ID short-circuits before exportDocuments and writes failure row', async () => {
    delete process.env.GCLOUD_PROJECT;
    delete process.env.GCP_PROJECT;
    delete process.env.FIREBASE_PROJECT_ID;
    loadModule();

    await capturedHandler!();

    // Never reached the LRO client.
    expect(mockExportDocuments).not.toHaveBeenCalled();

    // Error logged + audit row written.
    expect(mockLoggerError).toHaveBeenCalledWith(
      'firestoreBackup: project ID resolution failed',
      expect.objectContaining({
        error: expect.stringContaining('GCLOUD_PROJECT'),
      }),
    );
    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
    expect(auditDoc.error).toMatch(/GCLOUD_PROJECT/);
    expect(auditDoc.executedByUid).toBe('system_firestore_backup');
  });

  test('audit-write failure after success is logged but not thrown', async () => {
    mockExportDocuments.mockResolvedValueOnce([{ name: 'op/xyz' }]);
    mockHistoryAdd.mockRejectedValueOnce(new Error('Firestore unavailable'));

    // Handler must not throw â€” audit failure is best-effort.
    await expect(capturedHandler!()).resolves.toBeUndefined();
  });
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\test\\breach_notifier.test.ts -TotalCount 340" in C:\Alok\Business Projects\Almira-Project
 succeeded in 569ms:
// =============================================================================
// breach_notifier.test.ts â€” A11 paging helper unit tests.
//
// Coverage:
//   1. No tokens discovered â†’ audit-only warning, history doc still written.
//   2. Tokens discovered â†’ admin.messaging().send() called per token,
//      tokensSent count reflected in history doc.
//   3. Per-token send failure â†’ counted in tokensFailed, doesn't abort batch.
//   4. Per-shop operators read failure â†’ logged warn, doesn't abort
//      collection.
//   5. Audit-write failure â†’ logged error, function still returns the
//      tokensSent/tokensFailed pair.
//   6. shopIds de-duplicated before iteration.
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// â”€â”€ Mock logger â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockLoggerWarn = jest.fn();
const mockLoggerError = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: jest.fn(),
    warn: mockLoggerWarn,
    error: mockLoggerError,
  },
}));

// â”€â”€ Mock firebase-admin â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//
// Per-shop operators map: { shopId â†’ [{ fcmToken? }] }. Tests assign before
// invoking sendBreachAlert. opsReadShouldThrow allows simulating a per-shop
// read failure.
const operatorsByShop = new Map<string, Array<{ fcmToken?: string }>>();
const opsReadShouldThrow = new Set<string>();

const mockMessagingSend = jest.fn();
const historyAdd = jest.fn(async () => ({ id: 'audit_doc_xyz' }));

const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'shops') {
      return {
        doc: (shopId: string) => ({
          collection: (sub: string) => {
            if (sub === 'operators') {
              return {
                get: async () => {
                  if (opsReadShouldThrow.has(shopId)) {
                    throw new Error(`simulated read failure on ${shopId}`);
                  }
                  const ops = operatorsByShop.get(shopId) ?? [];
                  return {
                    docs: ops.map((o, i) => ({
                      id: `op_${shopId}_${i}`,
                      data: () => o,
                    })),
                  };
                },
              };
            }
            return {};
          },
        }),
      };
    }
    if (name === 'system') {
      return {
        doc: (_id: string) => ({
          collection: (_sub: string) => ({
            add: historyAdd,
          }),
        }),
      };
    }
    return {};
  },
}));
(mockFirestore as any).Timestamp = {
  fromDate: (d: Date) => ({ _ts: d.getTime() }),
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
  messaging: () => ({ send: (...args: any[]) => mockMessagingSend(...args) }),
}));

// â”€â”€ Import the helper AFTER mocks are registered â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
import { sendBreachAlert, AuditViolation } from '../src/lib/breach_notifier';

beforeEach(() => {
  jest.clearAllMocks();
  operatorsByShop.clear();
  opsReadShouldThrow.clear();
  mockMessagingSend.mockResolvedValue('msg_id_default');
});

const SAMPLE_VIOLATION: AuditViolation = {
  shopId: 'shop_1',
  type: 'shopId_mismatch',
  subcollection: 'udhaarLedger',
  documentId: 'udh-bad',
  details: 'Expected shop_1, got shop_other',
};

describe('sendBreachAlert â€” happy paths', () => {
  test('discovers tokens across multiple shops, sends one FCM per token, writes history doc', async () => {
    operatorsByShop.set('shop_1', [
      { fcmToken: 'tok_alpha' },
      { fcmToken: 'tok_beta' },
    ]);
    operatorsByShop.set('shop_2', [{ fcmToken: 'tok_gamma' }]);

    const result = await sendBreachAlert(
      [SAMPLE_VIOLATION, { ...SAMPLE_VIOLATION, shopId: 'shop_2' }],
      ['shop_1', 'shop_2'],
    );

    expect(mockMessagingSend).toHaveBeenCalledTimes(3);
    const sentTokens = mockMessagingSend.mock.calls
      .map((c) => (c[0] as any).token as string)
      .sort();
    expect(sentTokens).toEqual(['tok_alpha', 'tok_beta', 'tok_gamma']);

    // Each FCM has the breach notification + data shape.
    for (const call of mockMessagingSend.mock.calls) {
      const payload = call[0] as any;
      expect(payload.notification.title).toMatch(/cross-tenant breach/i);
      expect(payload.notification.body).toMatch(/2 violations/);
      expect(payload.data).toEqual(
        expect.objectContaining({
          type: 'breach_alert',
          violationCount: '2',
        }),
      );
      expect(typeof payload.data.date).toBe('string');
    }

    expect(result.tokensSent).toBe(3);
    expect(result.tokensFailed).toBe(0);
    expect(result.alertDocId).toBe('audit_doc_xyz');

    // History doc carries the affected shopIds and capped violations.
    expect(historyAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
    expect(auditDoc).toEqual(
      expect.objectContaining({
        violationCount: 2,
        shopIds: ['shop_1', 'shop_2'],
        tokensSent: 3,
        tokensFailed: 0,
        executedByUid: 'system_breach_notifier',
      }),
    );
    expect(auditDoc.violations).toHaveLength(2);
  });

  test('de-duplicates shopIds before reading operators', async () => {
    operatorsByShop.set('shop_1', [{ fcmToken: 'tok_alpha' }]);

    await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1', 'shop_1', 'shop_1']);

    // Only one FCM dispatched â€” no duplicate reads of shop_1's operators.
    expect(mockMessagingSend).toHaveBeenCalledTimes(1);
    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
    expect(auditDoc.shopIds).toEqual(['shop_1']);
  });

  test('de-duplicates tokens that appear on multiple operators', async () => {
    operatorsByShop.set('shop_1', [
      { fcmToken: 'tok_shared' },
      { fcmToken: 'tok_shared' },
    ]);

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockMessagingSend).toHaveBeenCalledTimes(1);
    expect(result.tokensSent).toBe(1);
  });
});

describe('sendBreachAlert â€” degraded paths', () => {
  test('no tokens discovered â†’ warn + audit-only history row', async () => {
    operatorsByShop.set('shop_1', [{}]); // operator with no fcmToken field

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockMessagingSend).not.toHaveBeenCalled();
    expect(mockLoggerWarn).toHaveBeenCalledWith(
      expect.stringContaining('no operator FCM tokens'),
      expect.objectContaining({ shopIds: ['shop_1'] }),
    );

    expect(historyAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
    expect(auditDoc.tokensSent).toBe(0);
    expect(auditDoc.tokensFailed).toBe(0);
    expect(result.alertDocId).toBe('audit_doc_xyz');
  });

  test('per-token send failure counted in tokensFailed without aborting batch', async () => {
    operatorsByShop.set('shop_1', [
      { fcmToken: 'tok_good' },
      { fcmToken: 'tok_dead' },
    ]);

    mockMessagingSend
      .mockResolvedValueOnce('ok')
      .mockRejectedValueOnce(new Error('registration-token-not-registered'));

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockMessagingSend).toHaveBeenCalledTimes(2);
    expect(result.tokensSent).toBe(1);
    expect(result.tokensFailed).toBe(1);
    expect(mockLoggerWarn).toHaveBeenCalledWith(
      'breach_notifier: FCM send failed',
      expect.objectContaining({
        error: expect.stringContaining('registration-token-not-registered'),
      }),
    );
  });

  test('per-shop operators read failure logged and skipped â€” other shops still processed', async () => {
    opsReadShouldThrow.add('shop_broken');
    operatorsByShop.set('shop_ok', [{ fcmToken: 'tok_ok' }]);

    const result = await sendBreachAlert(
      [SAMPLE_VIOLATION],
      ['shop_broken', 'shop_ok'],
    );

    expect(mockLoggerWarn).toHaveBeenCalledWith(
      'breach_notifier: failed to read operators for shop',
      expect.objectContaining({ shopId: 'shop_broken' }),
    );
    expect(result.tokensSent).toBe(1); // shop_ok's token still delivered
  });

  test('audit-write failure logged but does not throw', async () => {
    operatorsByShop.set('shop_1', [{ fcmToken: 'tok' }]);
    historyAdd.mockRejectedValueOnce(new Error('Firestore down'));

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockLoggerError).toHaveBeenCalledWith(
      'breach_notifier: failed to write audit row',
      expect.objectContaining({ error: expect.stringContaining('Firestore down') }),
    );
    expect(result.tokensSent).toBe(1); // delivery still happened
    expect(result.alertDocId).toBe(''); // audit row write failed â†’ empty id
  });
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions\\test\\multi_tenant_audit.test.ts -TotalCount 420" in C:\Alok\Business Projects\Almira-Project
 succeeded in 569ms:
// =============================================================================
// multi_tenant_audit.test.ts â€” A11 alert paging + auto kill-switch.
//
// Coverage (drift Â§15.3.I, prod-readiness Phase A gate A11):
//   1. Clean audit (zero violations): no breach alert, no kill-switch flip.
//   2. Violations > 0 but â‰¤10: sendBreachAlert called once with violations
//      + affected shopIds; NO kill-switch flip.
//   3. Violations > 10: sendBreachAlert called AND kill-switch flipped on
//      every active shop with the multi-tenant-audit attribution UID.
//   4. sendBreachAlert throws: error logged, sweep still completes audit row
//      write (paging is best-effort).
//   5. Schedule + region + retryCount config invariants preserved.
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// â”€â”€ Capture the onSchedule handler + config â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
let capturedHandler: (() => Promise<void>) | null = null;
let capturedConfig: any = null;

jest.mock('firebase-functions/v2/scheduler', () => ({
  onSchedule: jest.fn((config: any, handler: any) => {
    capturedConfig = config;
    capturedHandler = handler;
    return handler;
  }),
}));

// â”€â”€ Mock logger â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockLoggerInfo = jest.fn();
const mockLoggerWarn = jest.fn();
const mockLoggerError = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: mockLoggerInfo,
    warn: mockLoggerWarn,
    error: mockLoggerError,
  },
}));

// â”€â”€ Mock breach_notifier â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockSendBreachAlert = jest.fn();
jest.mock('../src/lib/breach_notifier', () => ({
  sendBreachAlert: (...args: any[]) => mockSendBreachAlert(...args),
}));

// â”€â”€ Mock firebase-admin â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//
// The audit walks: db.collection('shops').get() â†’ for each shop, multiple
// db.collection('shops').doc(shopId).collection(subcol).limit(100).get()
// reads + db.collection('shops').doc('shop_0').get() (sentinel check).
// Then writes summary at /system/audit_results/{date}/summary.
// Plus the new A11 paths: shopDocRef.collection('featureFlags').doc('runtime')
// for kill-switch writes.
//
// Test setup configures `subcollectionViolations` as a map: per (shopId,
// subcol) it returns docs with `data.shopId` set to a wrong value to
// generate violations. Default: clean.
//
// `mockShopsList` defines which shop docs the audit iterates over.
type SubcolKey = string; // `${shopId}::${subcol}`
const subcollectionViolations = new Map<SubcolKey, Array<{ id: string; shopId: any }>>();
let mockShopsList: string[] = [];
const killSwitchBatchSet = jest.fn();
const killSwitchBatchCommit = jest.fn(async () => undefined);
const summaryDocSet = jest.fn(async () => undefined);

const mockFirestore = jest.fn(() => {
  const buildShopDoc = (shopId: string) => {
    const shopRef: any = {
      _shopId: shopId,
      collection: (sub: string) => {
        if (sub === 'featureFlags') {
          return {
            doc: (_id: string) => ({ _flagsRef: true, _shopId: shopId }),
          };
        }
        // Subcollection read for shopId mismatch audit.
        return {
          limit: (_n: number) => ({
            get: async () => {
              const key: SubcolKey = `${shopId}::${sub}`;
              const docs = (subcollectionViolations.get(key) ?? []).map((d) => ({
                id: d.id,
                data: () => ({ shopId: d.shopId }),
              }));
              return { docs, size: docs.length, empty: docs.length === 0 };
            },
          }),
        };
      },
      get: async () => {
        // Used for shop_0 sentinel check.
        if (shopId === 'shop_0') {
          return {
            exists: true,
            data: () => ({ shopId: 'shop_0', synthetic: true }),
          };
        }
        return { exists: false, data: () => ({}) };
      },
      // For batch.set on the flags ref the batch does its own thing; this
      // ref doesn't need methods beyond what's used above.
    };
    return shopRef;
  };

  return {
    collection: (name: string) => {
      if (name === 'shops') {
        return {
          get: async () => ({
            empty: mockShopsList.length === 0,
            size: mockShopsList.length,
            docs: mockShopsList.map((shopId) => ({
              id: shopId,
              ref: buildShopDoc(shopId),
              data: () => ({}),
            })),
          }),
          doc: (shopId: string) => buildShopDoc(shopId),
        };
      }
      if (name === 'system') {
        return {
          doc: (_id: string) => ({
            collection: (_sub: string) => ({
              doc: (_did: string) => ({
                set: summaryDocSet,
              }),
            }),
          }),
        };
      }
      return {};
    },
    batch: () => ({
      set: killSwitchBatchSet,
      commit: killSwitchBatchCommit,
    }),
  };
});
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};
(mockFirestore as any).Timestamp = {
  fromDate: (d: Date) => ({ _ts: d.getTime() }),
  fromMillis: (m: number) => ({ _ts: m }),
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
}));

// â”€â”€ Import the function under test AFTER mocks are registered â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
import '../src/multi_tenant_audit';

// â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

function seedClean(shopIds: string[]): void {
  mockShopsList = shopIds;
  subcollectionViolations.clear();
}

function seedShopIdMismatchOnLedger(
  shopId: string,
  count: number,
): void {
  const docs = Array.from({ length: count }, (_, i) => ({
    id: `udh-bad-${i}`,
    shopId: 'wrong-shop-id', // mismatched on purpose
  }));
  subcollectionViolations.set(`${shopId}::udhaarLedger`, docs);
}

beforeEach(() => {
  jest.clearAllMocks();
  mockShopsList = [];
  subcollectionViolations.clear();
  mockSendBreachAlert.mockResolvedValue({
    tokensSent: 0,
    tokensFailed: 0,
    alertDocId: 'alert_test_id',
  });
});

// â”€â”€ Tests â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

describe('multiTenantAudit â€” onSchedule config invariants', () => {
  test('schedule + region + retryCount + timezone match project invariants', () => {
    expect(capturedConfig).toEqual(
      expect.objectContaining({
        schedule: '0 3 * * 0',
        timeZone: 'Asia/Kolkata',
        region: 'asia-south1',
        retryCount: 0,
      }),
    );
  });
});

describe('multiTenantAudit â€” A11 paging behaviour', () => {
  test('clean audit (zero violations) â†’ no breach alert, no kill-switch flip', async () => {
    seedClean(['shop_0', 'shop_1']);

    await capturedHandler!();

    expect(mockSendBreachAlert).not.toHaveBeenCalled();
    expect(killSwitchBatchSet).not.toHaveBeenCalled();
    expect(killSwitchBatchCommit).not.toHaveBeenCalled();
  });

  test('violations > 0 but â‰¤ threshold â†’ breach alert, no kill-switch flip', async () => {
    seedClean(['shop_0', 'shop_1']);
    // 3 mismatched docs in shop_1's udhaar ledger â€” all flagged but well
    // under the 10-violation kill-switch threshold.
    seedShopIdMismatchOnLedger('shop_1', 3);

    await capturedHandler!();

    expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);
    const [violationsArg, shopIdsArg] = mockSendBreachAlert.mock.calls[0] as any[];
    expect(violationsArg).toHaveLength(3);
    expect(violationsArg[0]).toEqual(
      expect.objectContaining({
        shopId: 'shop_1',
        type: 'shopId_mismatch',
        subcollection: 'udhaarLedger',
      }),
    );
    expect(shopIdsArg).toEqual(['shop_1']); // only the affected shop

    // Below threshold â€” no kill-switch flip.
    expect(killSwitchBatchSet).not.toHaveBeenCalled();
    expect(killSwitchBatchCommit).not.toHaveBeenCalled();
  });

  test('violations > threshold â†’ breach alert AND kill-switch flipped on every active shop', async () => {
    seedClean(['shop_0', 'shop_1', 'shop_2']);
    // 11 mismatched docs â€” one over the threshold of 10 â†’ systemic breach.
    seedShopIdMismatchOnLedger('shop_1', 11);

    await capturedHandler!();

    // Breach alert dispatched.
    expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);

    // Kill-switch flipped on EVERY active shop (3 shops in this test).
    expect(killSwitchBatchSet).toHaveBeenCalledTimes(3);
    expect(killSwitchBatchCommit).toHaveBeenCalledTimes(1);

    // Each batch.set call writes the kill-switch flag shape with the
    // multi-tenant-audit attribution UID.
    for (const call of killSwitchBatchSet.mock.calls) {
      const [ref, payload, opts] = call as any[];
      expect(ref._flagsRef).toBe(true);
      expect(payload).toEqual(
        expect.objectContaining({
          killSwitchActive: true,
          firestoreWritesBlocked: true,
          updatedByUid: 'system_multi_tenant_audit',
        }),
      );
      expect(opts).toEqual({ merge: true });
    }

    // Error log captures the auto-flip event.
    expect(mockLoggerError).toHaveBeenCalledWith(
      'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
      expect.objectContaining({
        violationCount: 11,
        threshold: 10,
        shopsFrozen: 3,
      }),
    );
  });

  test('breach alert dispatch failure is logged and does not crash sweep', async () => {
    seedClean(['shop_0', 'shop_1']);
    seedShopIdMismatchOnLedger('shop_1', 2);

    mockSendBreachAlert.mockRejectedValueOnce(
      new Error('FCM service unavailable'),
    );

    // Handler MUST NOT throw â€” paging is best-effort.
    await expect(capturedHandler!()).resolves.toBeUndefined();

    expect(mockLoggerError).toHaveBeenCalledWith(
      'multiTenantAudit: breach alert dispatch failed',
      expect.objectContaining({
        error: expect.stringContaining('FCM service unavailable'),
      }),
    );
  });

  test('summary doc still written when violations are present (existing invariant preserved)', async () => {
    seedClean(['shop_0', 'shop_1']);
    seedShopIdMismatchOnLedger('shop_1', 2);

    await capturedHandler!();

    expect(summaryDocSet).toHaveBeenCalledTimes(1);
    const [summaryPayload] = summaryDocSet.mock.calls[0] as any[];
    expect(summaryPayload).toEqual(
      expect.objectContaining({
        shopsAudited: 2,
        violationCount: 2,
        executedByUid: 'system_multi_tenant_audit',
      }),
    );
  });
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\pubspec.yaml" in C:\Alok\Business Projects\Almira-Project
 succeeded in 610ms:
name: lib_core
description: Yugma Dukaan shared core â€” models, adapters, repositories, theme, locale.
version: 0.1.0
publish_to: none

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # ---- Firebase ----
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  firebase_storage: ^12.3.4
  firebase_remote_config: ^5.1.3
  firebase_app_check: ^0.3.1+5
  firebase_crashlytics: ^4.1.3
  firebase_analytics: ^11.3.3
  firebase_performance: ^0.10.0+8
  cloud_functions: ^5.1.3

  # ---- Auth helpers ----
  google_sign_in: ^6.2.1

  # ---- State + DI ----
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # ---- Models / codegen ----
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

  # ---- Routing ----
  go_router: ^14.3.0

  # ---- Localization ----
  intl: ^0.20.2

  # ---- Networking ----
  http: ^1.2.2

  # ---- PDF generation (B1.13 Devanagari receipt â€” client-side per ADR-015) ----
  pdf: ^3.11.1

  # ---- Connectivity (D-8 offline banner) ----
  connectivity_plus: ^6.0.0

  # ---- Shimmer (loading skeletons) ----
  shimmer: ^3.0.0

  # ---- Deep linking (WS1: TenantResolver) ----
  app_links: ^6.3.4

  # ---- Persistence (WS1: TenantResolver) ----
  shared_preferences: ^2.3.3

  # ---- Logging ----
  logging: ^1.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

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

  # Constraint 4 (Brief v1.4 Â§8): bundled font families. Declaring `fonts:`
  # in the package (rather than in each consuming app) lets both apps
  # inherit the typography stack via `lib_core` dependency. Apps reference
  # the families with `TextStyle(fontFamily: 'Mukta', package: 'lib_core')`
  # â€” or equivalently via the YugmaFonts constants which are re-exported
  # from this package.
  fonts:
    - family: Tiro Devanagari Hindi
      fonts:
        - asset: assets/fonts/subset/TiroDevanagariHindi-Regular.ttf
    - family: Mukta
      fonts:
        - asset: assets/fonts/subset/Mukta-Regular.ttf
        - asset: assets/fonts/subset/Mukta-Medium.ttf
          weight: 500
    - family: Fraunces
      fonts:
        - asset: assets/fonts/subset/Fraunces-Regular.ttf
        - asset: assets/fonts/subset/Fraunces-Medium.ttf
          weight: 500
    - family: EB Garamond
      fonts:
        - asset: assets/fonts/subset/EBGaramond-Regular.ttf
    - family: DM Mono
      fonts:
        - asset: assets/fonts/subset/DMMono-Regular.ttf

  # Full-glyph TTFs loaded by the `pdf` package via rootBundle.load() at
  # invoice generation time. NOT registered as fonts: â€” raw assets only.
  assets:
    - assets/fonts/full/DMMono-Regular.ttf
    - assets/fonts/full/Mukta-Regular.ttf
    - assets/fonts/full/TiroDevanagariHindi-Regular.ttf

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
  analyzer_plugin: ^0.13.0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firebase.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 638ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:.github/workflows/deploy-production.yml | Select-String -Pattern "hosting" -Context 0,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 644ms:

> #   - Astro marketing site to Firebase Hosting target "marketing"
  #
  # Mobile app deploys (customer_app + shopkeeper_app) happen via Codemagic
>       - name: Deploy marketing hosting target
          if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
>         run: firebase deploy --only hosting:marketing --project production
  
        - name: Cleanup credentials



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\test\\features\\orders\\invoice_template_test.dart -TotalCount 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 507ms:
// =============================================================================
// invoice_template_test.dart
// -----------------------------------------------------------------------------
// Locks the contract that invoice PDFs render Devanagari with bundled
// full-glyph TTFs (Tiro Devanagari Hindi + Mukta + DM Mono) â€” never via
// the `pdf` package's built-in Helvetica which has zero Devanagari coverage.
//
// This is a regression net for F021 (TODO marker in order_detail_screen.dart
// pre-A2): customers tapping "Share invoice" used to receive a PDF with
// empty boxes for every Hindi string. A2 replaces helvetica() with TTF
// loads via rootBundle. The test asserts both:
//
//   1. Loading the bundled fonts succeeds (rootBundle finds them at the
//      pubspec-declared assets/fonts/full/ paths).
//   2. The InvoiceTemplate accepts those fonts and produces a non-empty
//      PDF byte stream.
//
// We deliberately do NOT compare PDF bytes against a golden file â€” PDF
// output is non-deterministic (timestamps, internal object ordering). The
// contract that matters is "fonts loaded + PDF generated", not pixel parity.
// =============================================================================

import 'dart:typed_data';

import 'package:customer_app/features/orders/invoice_fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  // rootBundle requires Flutter test bindings.
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InvoiceFonts â€” Devanagari TTF bundling (A2)', () {
    test('loads all required full-glyph fonts from assets/fonts/full/',
        (() async {
      final fonts = await InvoiceFonts.loadFromBundle();

      // Each font field is a `pw.Font` instance with non-empty glyph data.
      expect(fonts.devaDisplay, isA<pw.Font>());
      expect(fonts.devaBody, isA<pw.Font>());
      expect(fonts.devaBodyItalic, isA<pw.Font>());
      expect(fonts.mono, isA<pw.Font>());
    }));

    test('does NOT use pw.Font.helvetica() for any Devanagari role', () async {
      // Negative assertion: Helvetica has no Devanagari glyphs and was the
      // pre-A2 source of empty-box PDFs (TODO F021). The loader must not
      // fall back to Helvetica when bundle assets are present.
      final fonts = await InvoiceFonts.loadFromBundle();

      final helvetica = pw.Font.helvetica();
      final helveticaName = helvetica.fontName;

      expect(fonts.devaDisplay.fontName, isNot(equals(helveticaName)),
          reason: 'devaDisplay must be Tiro Devanagari Hindi, not Helvetica');
      expect(fonts.devaBody.fontName, isNot(equals(helveticaName)),
          reason: 'devaBody must be Mukta, not Helvetica');
      expect(fonts.devaBodyItalic.fontName, isNot(equals(helveticaName)),
          reason: 'devaBodyItalic must be a Mukta variant, not Helvetica');
    });

    test('full TTF is significantly larger than subset TTF (full coverage)',
        () async {
      // A full-glyph TTF carries the entire Devanagari Unicode block; a
      // subset bundles only the ~200 glyphs we sampled from strings_*.dart.
      // If someone accidentally points loadFromBundle at the subset TTF,
      // PDFs would lose coverage for arbitrary customer names.
      final fullTiro = await rootBundle.load(
          'packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf');
      final fullSize = fullTiro.lengthInBytes;
      // Empirically the full TTF is >300 KB; the subset is <80 KB. Pick a
      // floor that's clearly above the subset to catch a mis-wire.
      expect(fullSize, greaterThan(150 * 1024),
          reason:
              'Full Tiro TTF is suspiciously small ($fullSize bytes) â€” '
              'pubspec may be bundling the subset by mistake');
    });
  });

  group('InvoiceTemplate â€” generates PDF bytes with bundled fonts', () {
    test('generate() returns non-empty Uint8List for a sample payload',
        () async {
      final fonts = await InvoiceFonts.loadFromBundle();
      final template = InvoiceTemplate(
        devaDisplayFont: fonts.devaDisplay,
        devaBodyFont: fonts.devaBody,
        devaBodyFontItalic: fonts.devaBodyItalic,
        monoFont: fonts.mono,
      );

      final bytes = await template.generate(_samplePayload());
      expect(bytes, isA<Uint8List>());
      expect(bytes.length, greaterThan(1024),
          reason: 'PDF output is suspiciously small â€” generation likely '
              'failed silently');
      // PDF magic header.
      expect(bytes[0], equals(0x25)); // %
      expect(bytes[1], equals(0x50)); // P
      expect(bytes[2], equals(0x44)); // D
      expect(bytes[3], equals(0x46)); // F
    });
  });
}

InvoicePayload _samplePayload() {
  final shopTokens = ShopThemeTokens.sunilTradingCompanyDefault();
  final project = Project(
    projectId: 'test_project_123456',
    shopId: 'sunil-trading-company',
    customerId: 'test_customer_id',
    customerUid: 'test_customer_uid',
    state: ProjectState.committed,
    createdAt: DateTime(2026, 5, 6, 10, 0),
    committedAt: DateTime(2026, 5, 6, 14, 30),
    lineItems: const [
      LineItem(
        lineItemId: 'li_1',
        skuId: 'sku_almirah_5door',
        skuName: 'à¤ªà¤¾à¤à¤š à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤µà¤¾à¤²à¥€ à¤…à¤²à¤®à¤¾à¤°à¥€',
        quantity: 1,
        unitPriceInr: 12499,
      ),
    ],
    totalAmount: 12499,
    paymentMethod: 'upi',
  );
  return InvoicePayload(
    project: project,
    shopTokens: shopTokens,
    // Mixed Devanagari + Latin diacritic â€” exercises full glyph coverage.
    customerDisplayName: 'MÃ¼ller à¤ªà¤¾à¤£à¤¿à¤¨à¥€',
  );
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .gitignore tools/download_full_fonts.sh tools/generate_devanagari_subset.sh tools/generate_latin_subset.sh' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1872ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps'"\\customer_app\\lib\\features\\orders\\order_detail_screen.dart; 360..500 | % { '{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 714ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.indexes.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 569ms:
{
  "indexes": [
    {
      "collectionGroup": "projects",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "customerUid", "order": "ASCENDING" },
        { "fieldPath": "updatedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "projects",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "customerUid", "order": "ASCENDING" },
        { "fieldPath": "state", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "projects",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "state", "order": "ASCENDING" },
        { "fieldPath": "updatedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "voiceNotes",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "attachmentType", "order": "ASCENDING" },
        { "fieldPath": "attachmentRefId", "order": "ASCENDING" },
        { "fieldPath": "recordedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "udhaarLedger",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "reminderOptInByBhaiya", "order": "ASCENDING" },
        { "fieldPath": "closedAt", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "udhaarLedger",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "closedAt", "order": "ASCENDING" },
        { "fieldPath": "runningBalance", "order": "DESCENDING" }
      ]
    }
  ],
  "fieldOverrides": []
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps'"\\customer_app\\lib\\features\\project\\commit_screen.dart | ForEach-Object { '{0,5}: {1}' -f "'$i,$_ ; $i++ } | Select-Object -First 150' in C:\Alok\Business Projects\Almira-Project
 succeeded in 626ms:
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
   89:       bool needsConsentRecord = false;
   90:       if (!memo.contains(memoKey)) {
   91:         final repo = ref.read(consentRepoProvider);
   92:         final already = await repo.hasConsented(shopId, uid);
   93:         if (!mounted) return;
   94: 
   95:         if (!already) {
   96:           final accepted = await showDpdpConsentSheet(context, ref);
   97:           if (!mounted) return;
   98: 
   99:           if (!accepted) {
  100:             ScaffoldMessenger.of(context).showSnackBar(
  101:               const SnackBar(
  102:                 content: Text('OTP à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ à¤–à¤¼à¤°à¥€à¤¦à¤¾à¤°à¥€ à¤•à¥‡ à¤²à¤¿à¤'),
  103:                 duration: Duration(seconds: 3),
  104:               ),
  105:             );
  106:             return;
  107:           }
  108:           // Defer writing the consent row until after startCommit() so the
  109:           // row is recorded under the post-OTP-upgrade UID, not the abandoned
  110:           // anonymous UID in case of a credential-already-in-use merge path.
  111:           needsConsentRecord = true;
  112:         }
  113:       }
  114: 
  115:       await ref
  116:           .read(commitControllerProvider(widget.projectId).notifier)
  117:           .startCommit();
  118: 
  119:       // Write consent under the resolved UID (post-upgrade if phone merge
  120:       // occurred inside startCommit). Re-read currentUser here for safety.
  121:       if (needsConsentRecord && mounted) {
  122:         final resolvedUser = ref.read(authProviderInstanceProvider).currentUser;
  123:         final resolvedUid = resolvedUser?.uid ?? uid;
  124:         final resolvedKey = '$shopId|$resolvedUid';
  125:         final repo = ref.read(consentRepoProvider);
  126:         await repo.recordConsent(
  127:           shopId: shopId,
  128:           uid: resolvedUid,
  129:           version: kDpdpConsentNoticeVersion,
  130:           noticeText: kDpdpConsentNoticeText,
  131:         );
  132:         ref.read(consentSessionMemoProvider).add(resolvedKey);
  133:       } else if (!needsConsentRecord) {
  134:         ref.read(consentSessionMemoProvider).add(memoKey);
  135:       }
  136:     } finally {
  137:       if (mounted) _isCommitting = false;
  138:     }
  139:   }
  140: 
  141:   @override
  142:   Widget build(BuildContext context) {
  143:     final theme = context.yugmaTheme;
  144:     final commitAsync = ref.watch(commitControllerProvider(widget.projectId));
  145:     final draftAsync = ref.watch(draftControllerProvider);
  146: 
  147:     return Scaffold(
  148:       backgroundColor: theme.shopBackground,
  149:       appBar: AppBar(
  150:         title: Text(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"class YugmaFonts|YugmaFonts\" packages\\lib_core\\lib\\src\\theme -n; Get-Content packages\\lib_core\\lib\\src\\theme\\yugma_theme_extension.dart -TotalCount 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 751ms:
packages\lib_core\lib\src\theme\tokens.dart:145:class YugmaFonts {
packages\lib_core\lib\src\theme\tokens.dart:146:  YugmaFonts._();
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:321:        fontFamily: YugmaFonts.mono,
// =============================================================================
// YugmaThemeExtension â€” Material 3 ThemeExtension that consumes
// ShopThemeTokens and exposes them as a coherent ThemeData layer.
//
// Every screen reads colors via:
//   final theme = context.yugmaTheme;
//   Container(color: theme.shopPrimary, ...)
//
// Per ADR-003: NO hardcoded colors in any feature widget. Adding shop #2
// requires a new ShopThemeTokens document, not a code change.
//
// The ThemeExtension implements lerp() so theme transitions
// (e.g., when shopkeeper updates colors via Settings) animate
// smoothly without jarring cuts.
//
// Ported faithfully from `_bmad-output/planning-artifacts/frontend-design-
// bundle/lib_core/theme/yugma_theme_extension.dart` during Phase 2.0 Wave 1.
// =============================================================================

import 'package:flutter/material.dart';

import 'shop_theme_tokens.dart';
import 'tokens.dart';

/// Custom Material 3 ThemeExtension that consumes [ShopThemeTokens] and
/// exposes them as live theme values for widgets to consume.
@immutable
class YugmaThemeExtension extends ThemeExtension<YugmaThemeExtension> {
  /// Construct the extension. All fields are required.
  const YugmaThemeExtension({
    required this.shopId,
    required this.brandName,
    required this.brandNameEnglish,
    required this.ownerName,
    required this.taglineDevanagari,
    required this.taglineEnglish,
    required this.shopPrimary,
    required this.shopPrimaryDeep,
    required this.shopSecondary,
    required this.shopAccent,
    required this.shopAccentGlow,
    required this.shopCommit,
    required this.shopBackground,
    required this.shopBackgroundWarmer,
    required this.shopSurface,
    required this.shopSurfaceElevated,
    required this.shopDivider,
    required this.shopTextPrimary,
    required this.shopTextSecondary,
    required this.shopTextMuted,
    required this.shopTextOnPrimary,
    required this.fontFamilyDevanagariDisplay,
    required this.fontFamilyDevanagariBody,
    required this.fontFamilyEnglishDisplay,
    required this.fontFamilyEnglishBody,
    required this.shopkeeperFaceUrl,
    required this.greetingVoiceNoteId,
    required this.city,
    required this.marketArea,
    required this.establishedYear,
    required this.whatsappNumberE164,
    required this.upiVpa,
    required this.gstNumber,
    this.bankAccountNumber,
    this.bankIfsc,
    this.bankAccountHolderName,
    this.bankBranch,
    required this.isElderTier,
  });

  /// Factory: build from a [ShopThemeTokens] document with optional elder tier.
  factory YugmaThemeExtension.fromTokens(
    ShopThemeTokens tokens, {
    bool isElderTier = false,
  }) {
    return YugmaThemeExtension(
      shopId: tokens.shopId,
      brandName: tokens.brandName,
      brandNameEnglish: tokens.brandNameEnglish,
      ownerName: tokens.ownerName,
      taglineDevanagari: tokens.taglineDevanagari,
      taglineEnglish: tokens.taglineEnglish,
      shopPrimary: _hexToColor(tokens.primaryColorHex),
      shopPrimaryDeep: _hexToColor(tokens.primaryDeepColorHex),
      shopSecondary: _hexToColor(tokens.secondaryColorHex),
      shopAccent: _hexToColor(tokens.accentColorHex),
      shopAccentGlow: _hexToColor(tokens.accentGlowColorHex),
      shopCommit: _hexToColor(tokens.commitColorHex),
      shopBackground: _hexToColor(tokens.backgroundColorHex),
      shopBackgroundWarmer: YugmaColors.backgroundWarmer, // derived constant
      shopSurface: _hexToColor(tokens.surfaceColorHex),
      shopSurfaceElevated: YugmaColors.surfaceElevated,
      shopDivider: _hexToColor(tokens.primaryColorHex).withValues(alpha: 0.12),
      shopTextPrimary: _hexToColor(tokens.textPrimaryColorHex),
      shopTextSecondary: YugmaColors.textSecondary,
      shopTextMuted: YugmaColors.textMuted,
      shopTextOnPrimary: _hexToColor(tokens.textOnPrimaryColorHex),
      fontFamilyDevanagariDisplay: tokens.fontFamilyDevanagariDisplay,
      fontFamilyDevanagariBody: tokens.fontFamilyDevanagariBody,
      fontFamilyEnglishDisplay: tokens.fontFamilyEnglishDisplay,
      fontFamilyEnglishBody: tokens.fontFamilyEnglishBody,
      shopkeeperFaceUrl: tokens.shopkeeperFaceUrl,
      greetingVoiceNoteId: tokens.greetingVoiceNoteId,
      city: tokens.city,
      marketArea: tokens.marketArea,
      establishedYear: tokens.establishedYear,
      whatsappNumberE164: tokens.whatsappNumberE164,
      upiVpa: tokens.upiVpa,
      gstNumber: tokens.gstNumber,
      bankAccountNumber: tokens.bankAccountNumber,
      bankIfsc: tokens.bankIfsc,
      bankAccountHolderName: tokens.bankAccountHolderName,
      bankBranch: tokens.bankBranch,
      isElderTier: isElderTier,
    );
  }

  // â”€â”€â”€ Identity â”€â”€â”€

  /// Shop ID slug (e.g., "sunil-trading-company").

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content packages'"\\lib_core\\lib\\src\\theme\\tokens.dart; 140..165 | % { '{0,5}: {1}' -f "'$_,$lines[$_-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 500ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps'"\\customer_app\\lib\\features\\auth\\consent_repo.dart | ForEach-Object { '{0,5}: {1}' -f "'$i,$_ ; $i++ } | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1074ms:
    1: // =============================================================================
    2: // ConsentRepo â€” DPDP Â§6 consent persistence (Phase A5).
    3: //
    4: // Writes evidence-of-consent to /shops/{shopId}/customers/{uid}/consentLog/{ts}
    5: // per docs/legal/dpdp-consent-notice-v0.1.md implementation spec lines 63-74.
    6: //
    7: // Design notes (validated with Codex on 2026-05-06):
    8: //   - One-shot Firestore read at the commit moment only (~1 read per session,
    9: //     0 during browse). Stays inside the customer â‰¤30-read budget.
   10: //   - Fail-closed on read errors: hasConsented returns false so the gate
   11: //     re-shows the sheet rather than silently approving without evidence.
   12: //   - Uses the lib_core repository convention: ctor takes
   13: //     (FirebaseFirestore, ShopIdProvider) â€” see CustomerRepo for the pattern.
   14: //   - The /customers/{uid} parent doc may not exist yet at first-time consent
   15: //     (PhoneUpgradeCoordinator creates it AFTER OTP). Sub-collection writes
   16: //     succeed without the parent existing; rules at /consentLog/{ts} are
   17: //     evaluated by path, not by parent presence. We additionally write a
   18: //     minimal merge on the parent doc to make operator reads of the customer
   19: //     surface usable without waiting for OTP. Identity fields only â€” the
   20: //     customer-update rule's strict hasOnly allowlist is satisfied because
   21: //     identical-value writes diff to an empty key set.
   22: // =============================================================================
   23: 
   24: import 'dart:convert';
   25: 
   26: import 'package:cloud_firestore/cloud_firestore.dart';
   27: import 'package:crypto/crypto.dart';
   28: import 'package:flutter/foundation.dart';
   29: import 'package:flutter_riverpod/flutter_riverpod.dart';
   30: import 'package:lib_core/lib_core.dart';
   31: 
   32: import 'dpdp_consent_sheet.dart' show kDpdpConsentNoticeVersion;
   33: 
   34: /// DPDP Â§6 consent persistence â€” reads and writes the per-customer
   35: /// consentLog sub-collection. See file header for the surrounding
   36: /// architecture and Codex-validated design notes.
   37: class ConsentRepo {
   38:   /// Construct a consent repo against the given Firestore instance and
   39:   /// scoped to the active shop tenant.
   40:   ConsentRepo({
   41:     required FirebaseFirestore firestore,
   42:     required ShopIdProvider shopIdProvider,
   43:   })  : _firestore = firestore,
   44:         _shopIdProvider = shopIdProvider;
   45: 
   46:   final FirebaseFirestore _firestore;
   47:   final ShopIdProvider _shopIdProvider;
   48: 
   49:   CollectionReference<Map<String, dynamic>> _consentLogCollection(String uid) =>
   50:       _firestore
   51:           .collection('shops')
   52:           .doc(_shopIdProvider.shopId)
   53:           .collection('customers')
   54:           .doc(uid)
   55:           .collection('consentLog');
   56: 
   57:   DocumentReference<Map<String, dynamic>> _customerDoc(String uid) => _firestore
   58:       .collection('shops')
   59:       .doc(_shopIdProvider.shopId)
   60:       .collection('customers')
   61:       .doc(uid);
   62: 
   63:   /// Whether the customer has previously recorded consent for the CURRENT
   64:   /// notice version. Reads at most one matching document.
   65:   ///
   66:   /// Filtering by version ensures a notice bump re-prompts the user, which is
   67:   /// required for DPDP Â§6 re-consent on material notice changes.
   68:   ///
   69:   /// Returns false on read error (fail-closed â€” DPDP requires evidence
   70:   /// before personal-data collection; absent evidence, re-show the sheet).
   71:   Future<bool> hasConsented(String shopId, String uid) async {
   72:     try {
   73:       final snap = await _consentLogCollection(uid)
   74:           .where('version', isEqualTo: kDpdpConsentNoticeVersion)
   75:           .orderBy('consentedAt', descending: true)
   76:           .limit(1)
   77:           .get();
   78:       return snap.docs.isNotEmpty;
   79:     } on FirebaseException catch (e) {
   80:       debugPrint('[ConsentRepo] hasConsented read failed (fail-closed): $e');
   81:       return false;
   82:     }
   83:   }
   84: 
   85:   /// Record a fresh consent grant. Successive grants append new dated rows
   86:   /// (every consent moment is preserved per DPDP Â§6(2) evidence requirement).
   87:   ///
   88:   /// Writes both the parent /customers/{uid} doc (set+merge with identity
   89:   /// fields only) and the /consentLog/{auto-id} sub-doc. Identity-only merge
   90:   /// produces an empty diff against existing customer docs, so the customer-
   91:   /// update rule's hasOnly([displayName, updatedAt]) check still passes.
   92:   Future<void> recordConsent({
   93:     required String shopId,
   94:     required String uid,
   95:     required String version,
   96:     required String noticeText,
   97:   }) async {
   98:     // Best-effort parent-doc seed. Firestore rules accept create with
   99:     // {customerId, shopId} (matches /customers/{customerId} create rule),
  100:     // and accept update because identical-value merge diffs to no keys.
  101:     try {
  102:       await _customerDoc(uid).set(
  103:         <String, Object?>{
  104:           'customerId': uid,
  105:           'shopId': shopId,
  106:         },
  107:         SetOptions(merge: true),
  108:       );
  109:     } on FirebaseException catch (e) {
  110:       // Non-fatal â€” the consent sub-doc write below is what DPDP cares about.
  111:       debugPrint('[ConsentRepo] parent customer-doc seed skipped: $e');
  112:     }
  113: 
  114:     final hash = sha256.convert(utf8.encode(noticeText)).toString();
  115:     await _consentLogCollection(uid).add(<String, Object?>{
  116:       'version': version,
  117:       'noticeHash': hash,
  118:       'locale': 'hi',
  119:       'consentedAt': FieldValue.serverTimestamp(),
  120:     });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\seed_prod_catalog.ts | ForEach-Object { '{0,5}: {1}' -f "'$i,$_ ; $i++ } | Select-Object -Skip 230 -First 45' in C:\Alok\Business Projects\Almira-Project
 succeeded in 587ms:
  231: 
  232: function normalizeTimestamps(data: Record<string, unknown>): Record<string, unknown> {
  233:   const out: Record<string, unknown> = {};
  234:   for (const [k, v] of Object.entries(data)) {
  235:     if (TIMESTAMP_FIELDS_TO_NORMALIZE.has(k)) {
  236:       out[k] = FieldValue.serverTimestamp();
  237:     } else if (v instanceof Timestamp) {
  238:       out[k] = FieldValue.serverTimestamp();
  239:     } else {
  240:       out[k] = v;
  241:     }
  242:   }
  243:   return out;
  244: }
  245: 
  246: // -----------------------------------------------------------------------------
  247: // Catalog collections (deliberately a closed list â€” adding a collection here
  248: // is a deliberate change that should be code-reviewed against the PII filter).
  249: // -----------------------------------------------------------------------------
  250: 
  251: const CATALOG_COLLECTIONS: readonly string[] = [
  252:   'inventory',
  253:   'curatedShortlists',
  254:   'theme',
  255:   'voiceNotes',
  256:   'golden_hour_photos',
  257: ];
  258: 
  259: // -----------------------------------------------------------------------------
  260: // Main
  261: // -----------------------------------------------------------------------------
  262: 
  263: interface SeedSummary {
  264:   totalSeeded: number;
  265:   totalSkipped: number;
  266:   perCollection: Record<string, { seeded: number; skipped: number }>;
  267: }
  268: 
  269: async function copyCollection(
  270:   srcDb: Firestore,
  271:   destDb: Firestore,
  272:   shopId: string,
  273:   collectionName: string,
  274:   destBasePath: string,
  275: ): Promise<{ seeded: number; skipped: number }> {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"collection\\('theme'|collection\\(\"theme\"|theme\\)\" -n apps packages tools docs firestore.rules | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
2026-05-07T14:54:39.158540Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.6 seconds
Output:
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:898:      .collection('shops')
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:900:      .collection('projects')
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:963:          .collection('shops')
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:965:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1514:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1516:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1540:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1542:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1555:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1557:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1572:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1574:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1590:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1592:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1609:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1611:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1624:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1626:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1640:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1642:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1661:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1663:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1681:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1683:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1703:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1705:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1720:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1722:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1743:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1745:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1770:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1772:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1798:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1800:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1816:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1818:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1836:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1838:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1858:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1860:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1879:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1881:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1902:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1904:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1921:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1923:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1942:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1944:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1963:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1965:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1985:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1987:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2007:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2009:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2026:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2028:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2045:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2047:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2068:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2070:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2088:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2090:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2108:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2110:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2128:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2130:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2229:        .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2231:        .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2259:            .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2261:            .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2282:            .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2284:            .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2303:            .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2305:            .collection('projects')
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
rg: theme|theme\): The filename, directory name, or volume label syntax is incorrect. (os error 123)

 exited 1 in 633ms:
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:898:      .collection('shops')
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:900:      .collection('projects')
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:963:          .collection('shops')
docs\superpowers\plans\2026-05-01-phase4-cleanup.md:965:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1514:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1516:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1540:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1542:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1555:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1557:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1572:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1574:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1590:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1592:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1609:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1611:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1624:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1626:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1640:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1642:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1661:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1663:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1681:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1683:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1703:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1705:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1720:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1722:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1743:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1745:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1770:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1772:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1798:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1800:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1816:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1818:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1836:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1838:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1858:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1860:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1879:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1881:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1902:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1904:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1921:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1923:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1942:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1944:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1963:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1965:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1985:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1987:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2007:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2009:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2026:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2028:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2045:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2047:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2068:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2070:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2088:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2090:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2108:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2110:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2128:          .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2130:          .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2229:        .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2231:        .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2259:            .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2261:            .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2282:            .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2284:            .collection('projects')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2303:            .collection('shops')
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2305:            .collection('projects')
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
rg: theme|theme\): The filename, directory name, or volume label syntax is incorrect. (os error 123)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"class InvoiceTemplate|devaDisplayFont|monoFont|font\" packages\\lib_core\\lib\\src -n | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 692ms:
packages\lib_core\lib\src\invoice\invoice_template.dart:15://   AC #9: embedded font faces from app binary — no network fetch
packages\lib_core\lib\src\invoice\invoice_template.dart:21://   - Fraunces / EB Garamond — NOT used in PDF (Latin display fonts)
packages\lib_core\lib\src\invoice\invoice_template.dart:58:///   1. Loading font data (TTF bytes) for Mukta and DM Mono
packages\lib_core\lib\src\invoice\invoice_template.dart:65:class InvoiceTemplate {
packages\lib_core\lib\src\invoice\invoice_template.dart:67:    required this.devaDisplayFont,
packages\lib_core\lib\src\invoice\invoice_template.dart:70:    required this.monoFont,
packages\lib_core\lib\src\invoice\invoice_template.dart:74:  final pw.Font devaDisplayFont;
packages\lib_core\lib\src\invoice\invoice_template.dart:83:  final pw.Font monoFont;
packages\lib_core\lib\src\invoice\invoice_template.dart:124:      font: devaDisplayFont,
packages\lib_core\lib\src\invoice\invoice_template.dart:125:      fontSize: 22,
packages\lib_core\lib\src\invoice\invoice_template.dart:126:      fontWeight: pw.FontWeight.bold,
packages\lib_core\lib\src\invoice\invoice_template.dart:128:    final bodyStyle = pw.TextStyle(font: devaBodyFont, fontSize: 11);
packages\lib_core\lib\src\invoice\invoice_template.dart:130:        font: devaBodyFont, fontSize: 11, fontWeight: pw.FontWeight.bold);
packages\lib_core\lib\src\invoice\invoice_template.dart:131:    final monoStyle = pw.TextStyle(font: monoFont, fontSize: 11);
packages\lib_core\lib\src\invoice\invoice_template.dart:133:        font: monoFont, fontSize: 14, fontWeight: pw.FontWeight.bold);
packages\lib_core\lib\src\invoice\invoice_template.dart:135:      font: devaBodyFontItalic,
packages\lib_core\lib\src\invoice\invoice_template.dart:136:      fontSize: 16,
packages\lib_core\lib\src\invoice\invoice_template.dart:137:      fontWeight: pw.FontWeight.bold,
packages\lib_core\lib\src\invoice\invoice_template.dart:139:    final captionStyle = pw.TextStyle(font: devaBodyFont, fontSize: 9);
packages\lib_core\lib\src\invoice\invoice_template.dart:229:                    font: devaDisplayFont,
packages\lib_core\lib\src\invoice\invoice_template.dart:230:                    fontSize: 60,
packages\lib_core\lib\src\invoice\invoice_template.dart:295:                font: devaDisplayFont,
packages\lib_core\lib\src\invoice\invoice_template.dart:296:                fontSize: 24,
packages\lib_core\lib\src\components\yugma_connectivity_banner.dart:68:                    fontSize: theme.isElderTier ? 15 : 13,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:352:                                  fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:353:                                  fontSize: 14,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:354:                                  fontWeight: FontWeight.w700,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:379:                                          fontFamily:
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:380:                                              theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:381:                                          fontSize: 18,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:382:                                          fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:403:                                              fontFamily: theme
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:404:                                                  .fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:405:                                              fontSize: 12,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:430:                                      fontFamily:
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:431:                                          theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:432:                                      fontSize: 13,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:433:                                      fontWeight: FontWeight.w700,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:508:                      fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:509:                      fontSize: 17,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:511:                      fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:574:                              fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:575:                              fontSize: 11,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:577:                              fontWeight: FontWeight.w500,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:654:                            fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:655:                            fontSize: 15,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:656:                            fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:667:                            fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:668:                            fontSize: 11,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:762:                          fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:763:                          fontSize: 17,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:765:                          fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:800:                        fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:801:                        fontSize: 12,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:803:                        fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:894:              fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:895:              fontSize: 14,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:897:              fontWeight: FontWeight.w500,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:905:              fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:906:              fontSize: 11,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:994:                fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:995:                fontSize: 16,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:997:                fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1029:                    fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1030:                    fontSize: 10,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1032:                    fontWeight: FontWeight.w500,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1059:                    fontSize: 12,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1060:                    fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1144:                          fontFamily: 'DM Mono',
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1145:                          fontSize: 9,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1147:                          fontWeight: FontWeight.w700,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1191:                      fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1192:                      fontSize: 13,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1193:                      fontWeight: FontWeight.w500,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1209:                          fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1210:                          fontSize: 16,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1211:                          fontWeight: FontWeight.w700,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1221:                          fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1222:                          fontSize: 11,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1235:                      fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1236:                      fontSize: 10,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1253:                          fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1254:                          fontSize: 10,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1256:                          fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1337:              fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1338:              fontSize: 12,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1340:              fontWeight: FontWeight.w600,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1348:              fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1349:              fontSize: 10,
packages\lib_core\lib\src\components\voice_note_player.dart:128:            fontFamily: YugmaFonts.mono,
packages\lib_core\lib\src\components\voice_note_player.dart:129:            fontSize: theme.isElderTier ? 13.0 : 9.0,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:100:                    fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:101:                    fontSize: theme.isElderTier ? 19 : 17,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:110:                    fontFamily: theme.fontFamilyDevanagariBody,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:111:                    fontSize: theme.isElderTier ? 13 : 12,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_face_frame.dart:93:          fontFamily: theme.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_face_frame.dart:94:          fontSize: size * 0.4,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:52:    required this.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:53:    required this.fontFamilyDevanagariBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:54:    required this.fontFamilyEnglishDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:55:    required this.fontFamilyEnglishBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:98:      fontFamilyDevanagariDisplay: tokens.fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:99:      fontFamilyDevanagariBody: tokens.fontFamilyDevanagariBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:100:      fontFamilyEnglishDisplay: tokens.fontFamilyEnglishDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:101:      fontFamilyEnglishBody: tokens.fontFamilyEnglishBody,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:187:  /// Devanagari display font family name.
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:188:  final String fontFamilyDevanagariDisplay;
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:190:  /// Devanagari body font family name.
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:191:  final String fontFamilyDevanagariBody;
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:193:  /// English display font family name.
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:194:  final String fontFamilyEnglishDisplay;
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:196:  /// English body font family name.
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:197:  final String fontFamilyEnglishBody;
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:265:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:267:        fontSize: isElderTier
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:276:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:278:        fontSize: isElderTier
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:287:        fontFamily: fontFamilyDevanagariDisplay,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:289:        fontSize: isElderTier
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:298:        fontFamily: fontFamilyDevanagariBody,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\invoice\\invoice_template.dart -TotalCount 360" in C:\Alok\Business Projects\Almira-Project
 succeeded in 644ms:
// =============================================================================
// InvoiceTemplate â€” B1.13 Devanagari invoice / receipt generation.
//
// Client-side PDF via the `pdf` Dart package per SAD v1.0.4 ADR-015.
// No Cloud Function. Works fully offline.
//
// Per B1.13 ACs:
//   AC #2: client-side via `pdf` package, template at this file path
//   AC #3: header â€” shop logo fallback, brandName, address, GST, since year
//   AC #4: body â€” project ID, date, customer name, line items, total, method
//   AC #5: footer â€” thank-you line + Mukta italic signature
//   AC #6: numerics in DM Mono per Constraint 4
//   AC #7: saved to local storage + platform share sheet
//   AC #8: filename convention: à¤°à¤¸à¥€à¤¦_{shortProjectId}_{date}.pdf
//   AC #9: embedded font faces from app binary â€” no network fetch
//
// Font stack compliance (Constraint 4):
//   - Tiro Devanagari Hindi â†’ header display
//   - Mukta â†’ body text + signature italic
//   - DM Mono â†’ prices, project ID, numerics
//   - Fraunces / EB Garamond â€” NOT used in PDF (Latin display fonts)
//
// ADR-010 compliance: NO forbidden vocabulary in any string or field name.
// =============================================================================

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/line_item.dart';
import '../utils/format_inr.dart';
import '../models/project.dart';
import '../theme/shop_theme_tokens.dart';

/// Data payload for invoice generation. Decouples the template from
/// Firestore reads â€” the caller assembles this from Project + Shop docs.
class InvoicePayload {
  const InvoicePayload({
    required this.project,
    required this.shopTokens,
    required this.customerDisplayName,
    this.udhaarRunningBalance,
  });

  final Project project;
  final ShopThemeTokens shopTokens;
  final String customerDisplayName;

  /// If udhaar khaata is open, show the running balance on receipt.
  /// ADR-010: labeled "à¤¬à¤¾à¤•à¥€" not "balance due" or "outstanding".
  final int? udhaarRunningBalance;
}

/// Generates a Devanagari receipt PDF as raw bytes.
///
/// The caller is responsible for:
///   1. Loading font data (TTF bytes) for Mukta and DM Mono
///   2. Saving the returned bytes to local storage
///   3. Opening the platform share sheet
///
/// Font loading is deferred to the caller because the `pdf` package needs
/// raw TTF bytes, and asset loading requires Flutter's rootBundle which is
/// not available in pure-Dart tests.
class InvoiceTemplate {
  const InvoiceTemplate({
    required this.devaDisplayFont,
    required this.devaBodyFont,
    required this.devaBodyFontItalic,
    required this.monoFont,
  });

  /// Tiro Devanagari Hindi â€” header display.
  final pw.Font devaDisplayFont;

  /// Mukta â€” body text.
  final pw.Font devaBodyFont;

  /// Mukta Italic â€” footer signature approximation (AC #5).
  final pw.Font devaBodyFontItalic;

  /// DM Mono â€” prices, project ID, numerics (AC #6).
  final pw.Font monoFont;

  /// Generate the PDF bytes for the given invoice payload.
  Future<Uint8List> generate(InvoicePayload payload) async {
    final pdf = pw.Document();
    final project = payload.project;
    final shop = payload.shopTokens;

    // Devanagari month names for date formatting (AC #4).
    const months = <int, String>{
      1: 'à¤œà¤¨à¤µà¤°à¥€',
      2: 'à¤«à¤¼à¤°à¤µà¤°à¥€',
      3: 'à¤®à¤¾à¤°à¥à¤š',
      4: 'à¤…à¤ªà¥à¤°à¥ˆà¤²',
      5: 'à¤®à¤ˆ',
      6: 'à¤œà¥‚à¤¨',
      7: 'à¤œà¥à¤²à¤¾à¤ˆ',
      8: 'à¤…à¤—à¤¸à¥à¤¤',
      9: 'à¤¸à¤¿à¤¤à¤‚à¤¬à¤°',
      10: 'à¤…à¤•à¥à¤Ÿà¥‚à¤¬à¤°',
      11: 'à¤¨à¤µà¤‚à¤¬à¤°',
      12: 'à¤¦à¤¿à¤¸à¤‚à¤¬à¤°',
    };

    final date = project.committedAt ?? project.createdAt;
    final dateStr = '${date.day} ${months[date.month]} ${date.year}';
    final shortId = project.projectId.length > 6
        ? project.projectId.substring(project.projectId.length - 6)
        : project.projectId;

    // Payment method in Devanagari (AC #4).
    final paymentMethodLabel = switch (project.paymentMethod) {
      'upi' => 'UPI',
      'cod' => 'à¤¨à¤•à¤¦ (à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤ªà¤°)',
      'bank_transfer' => 'à¤¬à¥ˆà¤‚à¤• à¤Ÿà¥à¤°à¤¾à¤‚à¤¸à¤«à¤¼à¤°',
      'udhaar' => 'à¤‰à¤§à¤¾à¤° à¤–à¤¾à¤¤à¤¾',
      _ => '',
    };

    // Build text styles.
    final headerStyle = pw.TextStyle(
      font: devaDisplayFont,
      fontSize: 22,
      fontWeight: pw.FontWeight.bold,
    );
    final bodyStyle = pw.TextStyle(font: devaBodyFont, fontSize: 11);
    final bodyBold = pw.TextStyle(
        font: devaBodyFont, fontSize: 11, fontWeight: pw.FontWeight.bold);
    final monoStyle = pw.TextStyle(font: monoFont, fontSize: 11);
    final monoBold = pw.TextStyle(
        font: monoFont, fontSize: 14, fontWeight: pw.FontWeight.bold);
    final signatureStyle = pw.TextStyle(
      font: devaBodyFontItalic,
      fontSize: 16,
      fontWeight: pw.FontWeight.bold,
    );
    final captionStyle = pw.TextStyle(font: devaBodyFont, fontSize: 9);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // ============== HEADER ==============
          _buildHeader(shop, headerStyle, bodyStyle, monoStyle, captionStyle),
          pw.SizedBox(height: 20),
          pw.Divider(thickness: 1),
          pw.SizedBox(height: 12),

          // ============== PROJECT INFO ==============
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(dateStr, style: bodyStyle),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    payload.customerDisplayName,
                    style: bodyBold,
                  ),
                ],
              ),
              pw.Text('#$shortId', style: monoBold),
            ],
          ),
          pw.SizedBox(height: 16),

          // ============== LINE ITEMS TABLE ==============
          _buildLineItemsTable(
            project.lineItems,
            bodyStyle,
            bodyBold,
            monoStyle,
          ),
          pw.SizedBox(height: 12),

          // ============== TOTALS ==============
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text('à¤•à¥à¤²: ', style: bodyBold),
              pw.Text(
                'â‚¹${formatInr(project.totalAmount)}',
                style: monoBold,
              ),
            ],
          ),
          if (paymentMethodLabel.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text('à¤­à¥à¤—à¤¤à¤¾à¤¨: ', style: captionStyle),
                pw.Text(paymentMethodLabel, style: captionStyle),
              ],
            ),
          ],

          // Udhaar balance (edge case #2)
          if (payload.udhaarRunningBalance != null &&
              payload.udhaarRunningBalance! > 0) ...[
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text('à¤¬à¤¾à¤•à¥€: ', style: bodyBold),
                pw.Text(
                  'â‚¹${formatInr(payload.udhaarRunningBalance!)}',
                  style: monoBold,
                ),
              ],
            ),
          ],

          // Cancelled watermark (edge case #5)
          if (project.state == ProjectState.cancelled)
            pw.Center(
              child: pw.Transform.rotateBox(
                angle: -0.3,
                child: pw.Text(
                  'à¤°à¤¦à¥à¤¦',
                  style: pw.TextStyle(
                    font: devaDisplayFont,
                    fontSize: 60,
                    color: PdfColor.fromHex('#CC0000'),
                  ),
                ),
              ),
            ),

          pw.SizedBox(height: 40),

          // ============== FOOTER ==============
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 12),
          // Thank-you line (AC #5)
          pw.Center(
            child: pw.Text(
              'à¤§à¤¨à¥à¤¯à¤µà¤¾à¤¦, à¤†à¤ªà¤•à¤¾ à¤µà¤¿à¤¶à¥à¤µà¤¾à¤¸ à¤¹à¤®à¤¾à¤°à¤¾ à¤­à¤µà¤¿à¤·à¥à¤¯ à¤¹à¥ˆ',
              style: bodyStyle,
            ),
          ),
          pw.SizedBox(height: 20),
          // Signature â€” Mukta italic at larger size (AC #5, Constraint 4)
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              shop.ownerName,
              style: signatureStyle,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              shop.brandName,
              style: captionStyle,
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(
    ShopThemeTokens shop,
    pw.TextStyle headerStyle,
    pw.TextStyle bodyStyle,
    pw.TextStyle monoStyle,
    pw.TextStyle captionStyle,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Shop initial fallback (AC #3 edge case #4)
        pw.Container(
          width: 50,
          height: 50,
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex(shop.primaryColorHex.replaceAll('#', '')),
            borderRadius: pw.BorderRadius.circular(25),
          ),
          child: pw.Center(
            child: pw.Text(
              shop.brandName.isNotEmpty ? shop.brandName[0] : '',
              style: pw.TextStyle(
                font: devaDisplayFont,
                fontSize: 24,
                color: PdfColors.white,
              ),
            ),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(shop.brandName, style: headerStyle),
              pw.SizedBox(height: 2),
              pw.Text(
                '${shop.marketArea}, ${shop.city} Â· ${shop.establishedYear} à¤¸à¥‡',
                style: captionStyle,
              ),
              if (shop.gstNumber != null && shop.gstNumber!.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text('GST: ${shop.gstNumber}', style: monoStyle),
              ],
              pw.SizedBox(height: 2),
              pw.Text(shop.upiVpa, style: monoStyle),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildLineItemsTable(
    List<LineItem> items,
    pw.TextStyle bodyStyle,
    pw.TextStyle bodyBold,
    pw.TextStyle monoStyle,
  ) {
    return pw.TableHelper.fromTextArray(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      headerStyle: bodyBold,
      cellStyle: bodyStyle,
      headerDecoration: pw.BoxDecoration(
        color: PdfColor.fromHex('F5F0EB'),
      ),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
      headers: ['à¤¸à¤¾à¤®à¤¾à¤¨', 'à¤®à¤¾à¤¤à¥à¤°à¤¾', 'à¤¦à¤¾à¤®', 'à¤•à¥à¤²'],
      data: items.map((item) {
        final effectivePrice = item.finalPrice ?? item.unitPriceInr;
        final lineTotal = effectivePrice * item.quantity;
        return [
          item.skuName,
          '${item.quantity}',
          'â‚¹${formatInr(effectivePrice)}',
          'â‚¹${formatInr(lineTotal)}',
        ];
      }).toList(),
    );
  }

  /// Generate the filename per AC #8.
  static String fileName(String projectId, DateTime date) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
from fontTools.ttLib import TTFont
import os
for p in ['packages/lib_core/assets/fonts/full/DMMono-Regular.ttf','packages/lib_core/assets/fonts/subset/DMMono-Regular.ttf']:
    f=TTFont(p)
    cps=set()
    for t in f['cmap'].tables:
        cps.update(t.cmap.keys())
    print(p, 'rupee', 0x20B9 in cps, 'len', len(cps), 'sample max', max(cps))
'@ | python -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1153ms:
packages/lib_core/assets/fonts/full/DMMono-Regular.ttf rupee False len 381 sample max 9674
packages/lib_core/assets/fonts/subset/DMMono-Regular.ttf rupee False len 100 sample max 8230

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
from fontTools.ttLib import TTFont
for p in ['packages/lib_core/assets/fonts/full/Mukta-Regular.ttf','packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf']:
 f=TTFont(p); cps=set();
 for t in f['cmap'].tables: cps.update(t.cmap.keys())
 print(p, 'rupee',0x20B9 in cps, 'ü',0xFC in cps, 'देवनागरी क',0x0915 in cps, 'len',len(cps))
'@ | python -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 680ms:
packages/lib_core/assets/fonts/full/Mukta-Regular.ttf rupee True ? True ???????? ? True len 684
packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf rupee True ? True ???????? ? True len 516

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/customer_app/pubspec.yaml | Select-String -Pattern "fonts|assets" -Context 2,5; git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:packages/lib_core/pubspec.yaml | Select-String -Pattern "fonts|assets" -Context 2,5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 570ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\test\\golden\\typography_smoke_test.dart -TotalCount 180" in C:\Alok\Business Projects\Almira-Project
 succeeded in 584ms:
// =============================================================================
// typography_smoke_test.dart
// -----------------------------------------------------------------------------
// Locks the Brief v1.4 Constraint 4 typography stack: Tiro Devanagari Hindi
// (Devanagari display) + Mukta (Devanagari body) + Fraunces (English display)
// + EB Garamond (English body) + DM Mono (numerals).
//
// The test does NOT compare pixel-level rendering (golden image diffs are
// flaky across the matrix of 5 release-blocking devices). Instead, it
// asserts that:
//
//   1. Each Text widget rendered with `fontFamily: <YugmaFont>` resolves to
//      that family in the Element tree â€” i.e. Flutter is loading the font
//      we declared in pubspec.yaml's `fonts:` block, not silently falling
//      back to Roboto.
//
//   2. A negative assertion: no resolved fontFamily equals 'Roboto' or is
//      null/empty for the families we control.
//
// If pubspec.yaml's `fonts:` block is missing or mis-declared, this test
// goes red because Flutter's runtime swaps the requested family for Roboto
// (or the platform default) and the resolved style reflects that fallback.
// =============================================================================
//
// Prerequisites:
//   - tools/generate_devanagari_subset.sh has been run (TTFs present)
//   - tools/generate_latin_subset.sh has been run (TTFs present)
//   - apps/customer_app/pubspec.yaml has the `fonts:` block

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_core/lib_core.dart' show YugmaFonts;

void main() {
  group('Typography stack â€” Constraint 4 lock', () {
    // Sample Devanagari + Latin text. Source: AppStringsHi-style strings
    // from packages/lib_core/lib/src/locale/strings_hi.dart, plus a
    // representative Latin name with diacritics to exercise the extended
    // range we subset for Fraunces / EB Garamond.
    const samples = <String, String>{
      'Tiro Devanagari Hindi': 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
      'Mukta': 'à¤…à¤¯à¥‹à¤§à¥à¤¯à¤¾ à¤®à¥‡à¤‚ à¤†à¤ªà¤•à¤¾ à¤¸à¥à¤µà¤¾à¤—à¤¤ à¤¹à¥ˆ',
      'Fraunces': 'Sunil Trading Company',
      'EB Garamond': 'MÃ¼ller, SÃ¸ren â€” naya ghar',
      'DM Mono': 'â‚¹ 12,499',
    };

    testWidgets('every Constraint 4 family renders without Roboto fallback',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: samples.entries
                  .map(
                    (entry) => Text(
                      entry.value,
                      key: Key('typography_smoke_${entry.key}'),
                      style: TextStyle(fontFamily: entry.key, fontSize: 18),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      );

      for (final family in samples.keys) {
        final finder = find.byKey(Key('typography_smoke_$family'));
        expect(finder, findsOneWidget, reason: '$family Text not found');

        final widget = tester.widget<Text>(finder);
        final resolved = widget.style?.fontFamily;

        expect(
          resolved,
          isNotNull,
          reason: '$family: TextStyle.fontFamily was null â€” pubspec '
              'misconfiguration would cause Roboto fallback',
        );
        expect(
          resolved,
          isNot('Roboto'),
          reason: '$family: resolved to Roboto â€” fonts: block missing in '
              'apps/customer_app/pubspec.yaml',
        );
        expect(
          resolved,
          equals(family),
          reason: '$family: resolved fontFamily mismatch',
        );
      }
    });

    test('YugmaFonts constants match the Constraint 4 family list', () {
      // Catches accidental rename of a font-family identifier on the
      // packages/lib_core side without a matching pubspec asset rename.
      expect(YugmaFonts.devaDisplay, equals('Tiro Devanagari Hindi'));
      expect(YugmaFonts.devaBody, equals('Mukta'));
      expect(YugmaFonts.enDisplay, equals('Fraunces'));
      expect(YugmaFonts.enBody, equals('EB Garamond'));
      expect(YugmaFonts.mono, equals('DM Mono'));
    });
  });
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"createAnonymous|markPhoneVerified|CustomerRepo\" -n packages\\lib_core\\lib\\src\\repositories\\customer_repo.dart; Get-Content packages\\lib_core\\lib\\src\\repositories\\customer_repo.dart -TotalCount 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 600ms:
2:// CustomerRepo — Firestore access for /shops/{shopId}/customers/{customerId}.
11://   - createAnonymous(uid) — first-time anonymous customer doc creation
12://   - markPhoneVerified(uid, phoneE164) — upgrade stamp per PRD I6.2 AC #3
22:class CustomerRepoException implements Exception {
23:  const CustomerRepoException(this.code, this.message);
27:  String toString() => 'CustomerRepoException($code): $message';
30:class CustomerRepo {
31:  CustomerRepo({
39:  static final Logger _log = Logger('CustomerRepo');
84:  Future<void> createAnonymous(String uid) async {
100:    _log.info('createAnonymous uid=$uid');
109:  Future<void> markPhoneVerified(String uid, String phoneE164) async {
119:    _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
// =============================================================================
// CustomerRepo â€” Firestore access for /shops/{shopId}/customers/{customerId}.
//
// Sprint 2.1 scope: the minimum write surface needed by the phone-upgrade
// coordinator (I6.2). Full customer-owned / operator-owned partition
// discipline consistent with Standing Rule 11 lands in Sprint 4 when
// customer-written fields (occasion, preferences) start appearing.
//
// For Sprint 2, this repo exposes only the system-owned writes that the
// upgrade flow needs:
//   - createAnonymous(uid) â€” first-time anonymous customer doc creation
//   - markPhoneVerified(uid, phoneE164) â€” upgrade stamp per PRD I6.2 AC #3
//   - markForCleanup(uid) â€” orphan marker for PRD I6.2 AC #4 collision path
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/customer.dart';
import '../shop_id_provider.dart';

class CustomerRepoException implements Exception {
  const CustomerRepoException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'CustomerRepoException($code): $message';
}

class CustomerRepo {
  CustomerRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('CustomerRepo');

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('customers');

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  Future<Customer?> getByUid(String uid) async {
    final snap = await _collection().doc(uid).get();
    if (!snap.exists) return null;
    return Customer.fromJson(<String, dynamic>{
      ...snap.data()!,
      'customerId': uid,
    });
  }

  Stream<Customer?> watchByUid(String uid) =>
      _collection().doc(uid).snapshots().map((snap) {
        if (!snap.exists) return null;
        return Customer.fromJson(<String, dynamic>{
          ...snap.data()!,
          'customerId': uid,
        });
      });

  // ---------------------------------------------------------------------------
  // System writes (upgrade flow only â€” not user-initiated)
  // ---------------------------------------------------------------------------

  /// Create a minimal customer document on first anonymous sign-in.
  ///
  /// Truly idempotent â€” wraps the write in a Firestore transaction that
  /// first checks if the document exists. If it exists, no write happens
  /// at all. If it doesn't exist, the fields below are written with
  /// server timestamp `createdAt`.
  ///
  /// **Why a transaction:** a naive `set(..., merge: true)` with
  /// `FieldValue.serverTimestamp()` would overwrite `createdAt` on every
  /// retry because Firestore regenerates the timestamp on every merge
  /// regardless of field existence. This was flagged as finding B3 in
  /// the Sprint 2.1 code review.
  Future<void> createAnonymous(String uid) async {
    final ref = _collection().doc(uid);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (snap.exists) {
        // Already created â€” do nothing. createdAt is preserved verbatim.
        return;
      }
      txn.set(ref, <String, Object?>{
        'customerId': uid,
        'shopId': _shopIdProvider.shopId,
        'isPhoneVerified': false,
        'previousProjectIds': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info('createAnonymous uid=$uid');
  }

  /// Mark a customer as phone-verified with E.164 phone number.
  ///
  /// Called by PhoneUpgradeCoordinator after a successful
  /// `linkWithCredential` on the Firebase Auth side per PRD I6.2 AC #3.
  /// Uses server timestamp for `phoneVerifiedAt` so the value is
  /// authoritative regardless of clock skew.
  Future<void> markPhoneVerified(String uid, String phoneE164) async {
    await _collection().doc(uid).set(
      <String, Object?>{
        'isPhoneVerified': true,
        'phoneNumber': phoneE164,
        'phoneVerifiedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
  }

  /// Mark an anonymous customer document as orphaned after a phone-upgrade
  /// collision. The `cleanupAfter` timestamp is written so a periodic
  /// Cloud Function sweep can hard-delete it after a safe retention window.
  ///
  /// Per PRD I6.2 AC #4: when `linkWithCredential` fails with
  /// `credential-already-in-use`, the caller signs into the existing
  /// phone-verified UID, migrates state via a one-shot Cloud Function,
  /// and calls this method on the orphaned anonymous UID.
  Future<void> markForCleanup(String uid) async {
    await _collection().doc(uid).set(
      <String, Object?>{
        'isAbandoned': true,
        'abandonedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    _log.info('markForCleanup uid=$uid');
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"createAnonymous\\(\" -n apps packages" in C:\Alok\Business Projects\Almira-Project
 succeeded in 522ms:
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:240:      await customerRepo.createAnonymous(user.uid);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:301:      await customerRepo.createAnonymous(sourceUid);
packages\lib_core\lib\src\repositories\customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
packages\lib_core\lib\src\repositories\customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"CustomerRepo|customers|createAnonymous|signInAnonymous\" packages\\lib_core\\lib apps\\customer_app\\lib -n | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 573ms:
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:79:      user = await authProvider.signInAnonymous();
apps\customer_app\lib\features\auth\consent_repo.dart:4:// Writes evidence-of-consent to /shops/{shopId}/customers/{uid}/consentLog/{ts}
apps\customer_app\lib\features\auth\consent_repo.dart:13://     (FirebaseFirestore, ShopIdProvider) — see CustomerRepo for the pattern.
apps\customer_app\lib\features\auth\consent_repo.dart:14://   - The /customers/{uid} parent doc may not exist yet at first-time consent
apps\customer_app\lib\features\auth\consent_repo.dart:53:          .collection('customers')
apps\customer_app\lib\features\auth\consent_repo.dart:60:      .collection('customers')
apps\customer_app\lib\features\auth\consent_repo.dart:88:  /// Writes both the parent /customers/{uid} doc (set+merge with identity
apps\customer_app\lib\features\auth\consent_repo.dart:99:    // {customerId, shopId} (matches /customers/{customerId} create rule),
apps\customer_app\lib\features\project\commit_controller.dart:184:    final customerRepo = CustomerRepo(
apps\customer_app\lib\features\orders\order_detail_screen.dart:426:      // customers received empty boxes for every Hindi string (F021).
packages\lib_core\lib\src\locale\strings_en.dart:760:  String get analyticsNewCustomers => 'New customers';
packages\lib_core\lib\src\adapters\auth_provider.dart:240:///   2. [signInAnonymous] is idempotent — calling it on an already-anonymous
packages\lib_core\lib\src\adapters\auth_provider.dart:258:  Future<AppUser> signInAnonymous();
packages\lib_core\lib\src\locale\strings_base.dart:831:  /// "New customers" metric label.
packages\lib_core\lib\src\models\curated_shortlist.dart:46:  /// लेडीज के लिए — for female customers / their specific preferences.
packages\lib_core\lib\src\models\customer.dart:2:// Customer — Freezed model for /shops/{shopId}/customers/{customerId}.
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:31:  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:8:// depend on CustomerRepo or Cloud Function callers. This coordinator sits
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:174:    required CustomerRepo customerRepo,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:181:  final CustomerRepo _customerRepo;
packages\lib_core\lib\src\models\customer_memory.dart:21:/// Occasions that customers typically buy almirahs for.
packages\lib_core\lib\src\models\customer_memory.dart:66:    /// Relationship notes — links to other customers.
packages\lib_core\lib\src\repositories\customer_repo.dart:2:// CustomerRepo — Firestore access for /shops/{shopId}/customers/{customerId}.
packages\lib_core\lib\src\repositories\customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
packages\lib_core\lib\src\repositories\customer_repo.dart:22:class CustomerRepoException implements Exception {
packages\lib_core\lib\src\repositories\customer_repo.dart:23:  const CustomerRepoException(this.code, this.message);
packages\lib_core\lib\src\repositories\customer_repo.dart:27:  String toString() => 'CustomerRepoException($code): $message';
packages\lib_core\lib\src\repositories\customer_repo.dart:30:class CustomerRepo {
packages\lib_core\lib\src\repositories\customer_repo.dart:31:  CustomerRepo({
packages\lib_core\lib\src\repositories\customer_repo.dart:39:  static final Logger _log = Logger('CustomerRepo');
packages\lib_core\lib\src\repositories\customer_repo.dart:44:      .collection('customers');
packages\lib_core\lib\src\repositories\customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:100:    _log.info('createAnonymous uid=$uid');
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:58:  Future<AppUser> signInAnonymous() async {
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:66:      final cred = await _auth.signInAnonymously();
packages\lib_core\lib\src\repositories\project_repo.dart:703:  /// mutation customers are allowed per PRD I6.12 edge case #1. Gated by a
packages\lib_core\lib\src\repositories\shop_repo.dart:5:// (ProjectRepo, CustomerRepo, etc.) this repo reads from the top-level
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:44:  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
packages\lib_core\lib\src\models\inventory_sku.dart:6:// a "negotiable down to" floor the shopkeeper never exposes to customers,
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:4:// If customers culturally reject OTP at commit (R12 — funnel drop-off > 30%),
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:32:  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:6:// scenario is: WhatsApp "eats" the in-app Firestore chat (customers

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\lib\\features\\onboarding\\onboarding_controller.dart -TotalCount 140; Get-Content packages\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart -TotalCount 140" in C:\Alok\Business Projects\Almira-Project
 succeeded in 504ms:
// OnboardingController â€” orchestrates the first-launch bootstrap.
//
// Sequence (B1.1 AC #3: all silent, no UI step):
//   1. Anonymous auth (if not already signed in from a persisted session)
//   2. Shop + theme fetch from Firestore (with fallback on error)
//   3. Locale resolution (Remote Config + user preference)
//   4. Signal ready â†’ router transitions splash â†’ BharosaLanding
//
// This is a Riverpod AsyncNotifier so the router can watch its state
// and transition when ready.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../main.dart';

final _log = Logger('OnboardingController');

/// The resolved onboarding state. Contains everything the landing screen
/// needs to render without additional async work.
class OnboardingState {
  const OnboardingState({
    required this.themeTokens,
    required this.strings,
    required this.localeCode,
    required this.user,
    required this.shop,
  });

  /// Loaded ShopThemeTokens for the flagship shop.
  final ShopThemeTokens themeTokens;

  /// Resolved locale strings.
  final AppStrings strings;

  /// Current locale code ('hi' or 'en').
  final String localeCode;

  /// The authenticated user (anonymous or phone-verified).
  final AppUser user;

  /// Shop document â€” needed for lifecycle state (ADR-013) and
  /// dpdpRetentionUntil (C3.12 FAQ screen).
  final Shop shop;
}

/// Riverpod provider for the onboarding controller.
final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);

/// Locale preference persistence key.
const _localePrefsKey = 'user_locale_override';

class OnboardingController extends AsyncNotifier<OnboardingState> {
  @override
  Future<OnboardingState> build() async {
    debugPrint('[ONBOARDING] build() ENTERED');
    final authProvider = ref.read(authProviderInstanceProvider);
    debugPrint('[ONBOARDING] authProvider OK');
    final shopId = ref.read(shopIdProviderProvider).shopId;
    debugPrint('[ONBOARDING] shopId=$shopId');

    // Step 1: Ensure anonymous auth (B1.1 AC #3 â€” silent, before splash ends)
    AppUser user;
    final existing = authProvider.currentUser;
    debugPrint('[ONBOARDING] currentUser=${existing?.uid ?? "null"}');
    if (existing != null) {
      user = existing;
    } else {
      user = await authProvider.signInAnonymous();
    }

    // Step 2: Fetch Shop document from Firestore (with fallback)
    final firestore = FirebaseFirestore.instance;

    Shop shop;
    try {
      _log.info('Reading shop doc...');
      // CA005 fix: removed Source.server force â€” default reads from cache
      // when offline, preventing a timeout on cold launch with no network.
      final shopDoc = await firestore.collection('shops').doc(shopId).get();
      if (shopDoc.exists && shopDoc.data() != null) {
        final raw = shopDoc.data()!;
        shop = Shop.fromJson(<String, dynamic>{
          ...raw,
          'createdAt': _normalizeTimestamp(raw['createdAt']),
          'activeFromDay': _normalizeTimestamp(raw['activeFromDay']),
          'shopLifecycleChangedAt':
              _normalizeTimestamp(raw['shopLifecycleChangedAt']),
          'dpdpRetentionUntil': _normalizeTimestamp(raw['dpdpRetentionUntil']),
        });
      } else {
        shop = _fallbackShop(shopId);
      }
    } catch (e) {
      _log.warning('Shop doc read failed: $e');
      shop = _fallbackShop(shopId);
    }

    // Fetch ShopThemeTokens (with fallback)
    ShopThemeTokens themeTokens;
    try {
      _log.info('Reading theme doc...');
      final themeDoc = await firestore
          .collection('shops')
          .doc(shopId)
          .collection('theme')
          .doc('current')
          .get();
      if (themeDoc.exists && themeDoc.data() != null) {
        final raw = themeDoc.data()!;
        // Normalize Timestamp fields â€” Firestore stores DateTime as
        // Timestamp objects but Freezed expects ISO8601 strings.
        themeTokens = ShopThemeTokens.fromJson(<String, dynamic>{
          ...raw,
          'updatedAt': _normalizeTimestamp(raw['updatedAt']),
          'createdAt': _normalizeTimestamp(raw['createdAt']),
        });
      } else {
        themeTokens = ShopThemeTokens.sunilTradingCompanyDefault();
      }
    } catch (e) {
      _log.warning('Theme doc read failed: $e');
      themeTokens = ShopThemeTokens.sunilTradingCompanyDefault();
    }

    // Step 3: Resolve locale
    _log.info('Firestore reads done, getting SharedPreferences...');
    final prefs = await SharedPreferences.getInstance();
    _log.info('SharedPreferences loaded, resolving locale...');
    final remoteConfig = FirebaseRemoteConfig.instance;
// =============================================================================
// AuthProviderFirebase â€” the default implementation of AuthProvider.
//
// Wraps `firebase_auth` and `google_sign_in`. Anonymous + Phone + Google are
// all routed through Firebase. The 10k/mo Blaze SMS quota is the cost ceiling
// (per SAD Â§10).
//
// PRD I6.1 AC #2: this class.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logging/logging.dart';

import 'auth_provider.dart';

/// Firebase-backed [AuthProvider]. Production default.
class AuthProviderFirebase implements AuthProvider {
  /// [auth] and [googleSignIn] are injectable for testability â€” production
  /// callers should pass `fb.FirebaseAuth.instance` and a default `GoogleSignIn`.
  ///
  /// [shopId]: when provided, a successful [confirmPhoneVerification] writes a
  /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
  /// the per-shop quota monitor (WS6.2) can apply graduated responses per-shop
  /// rather than globally. Omit in tests that don't need Firestore.
  AuthProviderFirebase({
    required fb.FirebaseAuth auth,
    GoogleSignIn? googleSignIn,
    String? shopId,
    FirebaseFirestore? firestore,
  })  : _auth = auth,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _shopId = shopId,
        _firestore =
            firestore ?? (shopId != null ? FirebaseFirestore.instance : null);

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final String? _shopId;
  final FirebaseFirestore? _firestore;
  static final Logger _log = Logger('AuthProviderFirebase');

  @override
  Stream<AppUser?> get authStateChanges =>
      _auth.authStateChanges().map(_toAppUser);

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  // ---------------------------------------------------------------------------
  // Tier 0 â€” Anonymous
  // ---------------------------------------------------------------------------

  @override
  Future<AppUser> signInAnonymous() async {
    // Idempotent â€” if already signed in (anonymous OR upgraded), return current.
    final existing = _auth.currentUser;
    if (existing != null) {
      return _toAppUser(existing)!;
    }

    try {
      final cred = await _auth.signInAnonymously();
      final user = cred.user;
      if (user == null) {
        throw const AuthException(
          AuthErrorCode.unknown,
          'Anonymous sign-in returned null user',
        );
      }
      _log.info('Anonymous sign-in successful: ${user.uid}');
      return _toAppUser(user)!;
    } on fb.FirebaseAuthException catch (e) {
      throw _normalize(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Tier 1 â€” Phone OTP (with anonymous â†’ phone upgrade preserving UID)
  // ---------------------------------------------------------------------------

  @override
  Future<PhoneVerificationResult> requestPhoneVerification(
    String phoneE164,
  ) async {
    if (!_isE164(phoneE164)) {
      throw AuthException(
        AuthErrorCode.invalidPhoneNumber,
        'Phone number "$phoneE164" is not in E.164 format',
      );
    }

    final completer = Completer<PhoneVerificationResult>();

    // Explicit completion flag â€” the Completer.isCompleted check alone is
    // insufficient under race conditions where two callbacks fire in the
    // same microtask (observed on slow tier-3 Android during network flap).
    // Sprint 2.1 code review finding C7: without this flag,
    // `verificationFailed` and `codeSent` firing simultaneously could both
    // pass the `isCompleted` check and throw "Future already completed".
    // The flag closes the race because Dart is single-threaded within a
    // single isolate â€” once any callback sets it, no other callback can
    // enter the critical section on the same event-loop turn.
    var completed = false;

    void safeComplete(PhoneVerificationResult result) {
      if (completed) return;
      completed = true;
      completer.complete(result);
    }

    void safeCompleteError(Object error) {
      if (completed) return;
      completed = true;
      completer.completeError(error);
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneE164,
        timeout: const Duration(seconds: 60),

        // Android instant-verification path. We treat this as a normal code
        // delivery so the upper layer flow is consistent with iOS.
        verificationCompleted: (fb.PhoneAuthCredential credential) {
          // Intentional no-op: we want the user to type the code so the funnel
          // event is recorded the same way on every platform. Instant-verify
          // does happen on the device but we ignore it.
        },

        verificationFailed: (fb.FirebaseAuthException e) {
          safeCompleteError(_normalize(e));
        },

        codeSent: (String verificationId, int? resendToken) {
          safeComplete(
            PhoneVerificationResult(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\models\\customer.dart -TotalCount 160" in C:\Alok\Business Projects\Almira-Project
 succeeded in 559ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"getByUid\\(|watchByUid\\(|Customer.fromJson\" -n apps packages | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1342ms:
packages\lib_core\test\repositories\sprint3_repos_test.dart:63:      final fetched = await repo.getByUid('google_sunil');
packages\lib_core\test\repositories\sprint3_repos_test.dart:93:      expect(await repo.getByUid('ghost'), isNull);
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:150:      final op = await operatorRepo.getByUid(user.uid);
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:192:    _operatorWatchSub = repo.watchByUid(uid).listen(
packages\lib_core\lib\src\models\customer.dart:30:  factory Customer.fromJson(Map<String, dynamic> json) =>
packages\lib_core\lib\src\repositories\customer_repo.dart:50:  Future<Customer?> getByUid(String uid) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:53:    return Customer.fromJson(<String, dynamic>{
packages\lib_core\lib\src\repositories\customer_repo.dart:59:  Stream<Customer?> watchByUid(String uid) =>
packages\lib_core\lib\src\repositories\customer_repo.dart:62:        return Customer.fromJson(<String, dynamic>{
packages\lib_core\lib\src\repositories\operator_repo.dart:55:  Future<Operator?> getByUid(String uid) async {
packages\lib_core\lib\src\repositories\operator_repo.dart:75:  Stream<Operator?> watchByUid(String uid) =>

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"collection\\('customers'|collection\\(\\\"customers\\\"|customers/\" -n apps packages | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
2026-05-07T14:56:40.038788Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.2 seconds
Output:
rg: regex parse error:
    (?:collection\('customers'|collection\(\)
    ^
error: unclosed group

 exited 1 in 1207ms:
rg: regex parse error:
    (?:collection\('customers'|collection\(\)
    ^
error: unclosed group

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "customers" -n apps packages | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 850ms:
packages\lib_core\test\repositories\customer_memory_repo_test.dart:128:    test('multiple customers have independent memories', () async {
packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:5:// UdhaarLedger is operator-write-only per ADR-010 — customers have read
packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:12:// baseline here — customers never have a write path to this collection.
packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:20:// class name is a policy violation (customers have no construction surface).
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:263:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:308:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:360:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:379:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:408:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:423:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:451:          .collection('customers')
apps\marketing_site\src\pages\terms.astro:33:      <p>Yugma Dukaan is a digital platform that connects furniture retailers ("Shopkeepers") with their customers ("Customers") for the purpose of browsing, selecting, negotiating, and purchasing furniture. The Service facilitates this connection; it is not itself a buyer or seller of furniture.</p>
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:6:// scenario is: WhatsApp "eats" the in-app Firestore chat (customers
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:4:// If customers culturally reject OTP at commit (R12 — funnel drop-off > 30%),
apps\customer_app\test\features\auth\dpdp_consent_test.dart:162:        .collection('customers')
apps\customer_app\test\features\auth\dpdp_consent_test.dart:197:        .collection('customers')
apps\customer_app\test\features\auth\dpdp_consent_test.dart:220:        .collection('customers')
apps\customer_app\test\features\auth\dpdp_consent_test.dart:242:        .collection('customers')
apps\customer_app\test\features\auth\dpdp_consent_test.dart:264:        .collection('customers')
apps\customer_app\test\features\orders\invoice_template_test.dart:9:// pre-A2): customers tapping "Share invoice" used to receive a PDF with
packages\lib_core\lib\src\models\curated_shortlist.dart:46:  /// लेडीज के लिए — for female customers / their specific preferences.
packages\lib_core\lib\src\models\inventory_sku.dart:6:// a "negotiable down to" floor the shopkeeper never exposes to customers,
packages\lib_core\lib\src\models\customer_memory.dart:21:/// Occasions that customers typically buy almirahs for.
packages\lib_core\lib\src\models\customer_memory.dart:66:    /// Relationship notes — links to other customers.
packages\lib_core\lib\src\models\customer.dart:2:// Customer — Freezed model for /shops/{shopId}/customers/{customerId}.
packages\lib_core\lib\src\repositories\customer_repo.dart:2:// CustomerRepo — Firestore access for /shops/{shopId}/customers/{customerId}.
packages\lib_core\lib\src\repositories\customer_repo.dart:44:      .collection('customers');
packages\lib_core\lib\src\locale\strings_en.dart:760:  String get analyticsNewCustomers => 'New customers';
packages\lib_core\lib\src\locale\strings_base.dart:831:  /// "New customers" metric label.
packages\lib_core\lib\src\repositories\project_repo.dart:703:  /// mutation customers are allowed per PRD I6.12 edge case #1. Gated by a
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:5://        new customers.
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:246:    // New customers — those whose first-ever order falls within this month.
apps\customer_app\lib\features\auth\consent_repo.dart:4:// Writes evidence-of-consent to /shops/{shopId}/customers/{uid}/consentLog/{ts}
apps\customer_app\lib\features\auth\consent_repo.dart:14://   - The /customers/{uid} parent doc may not exist yet at first-time consent
apps\customer_app\lib\features\auth\consent_repo.dart:53:          .collection('customers')
apps\customer_app\lib\features\auth\consent_repo.dart:60:      .collection('customers')
apps\customer_app\lib\features\auth\consent_repo.dart:88:  /// Writes both the parent /customers/{uid} doc (set+merge with identity
apps\customer_app\lib\features\auth\consent_repo.dart:99:    // {customerId, shopId} (matches /customers/{customerId} create rule),
apps\customer_app\lib\features\orders\order_detail_screen.dart:426:      // customers received empty boxes for every Hindi string (F021).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 3631ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-07T14:57:14.851013Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.9 seconds
Output:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

 exited 1 in 900ms:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\seed_prod_catalog.ts | ForEach-Object { '{0,5}: {1}' -f "'$i,$_ ; $i++ } | Select-Object -Skip 275 -First 55' in C:\Alok\Business Projects\Almira-Project
 succeeded in 615ms:
  276:   const srcSnap = await srcDb
  277:     .collection('shops')
  278:     .doc(shopId)
  279:     .collection(collectionName)
  280:     .get();
  281: 
  282:   console.log(`[${collectionName}] source has ${srcSnap.size} doc(s)`);
  283: 
  284:   let seeded = 0;
  285:   let skipped = 0;
  286:   // Firestore batch limit is 500 writes â€” chunk if needed.
  287:   let batch = destDb.batch();
  288:   let pendingInBatch = 0;
  289:   const BATCH_LIMIT = 400;
  290: 
  291:   for (const doc of srcSnap.docs) {
  292:     const data = doc.data();
  293:     const decision = shouldSkipDoc(data);
  294:     if (decision.skip) {
  295:       console.log(`  [SKIP] ${collectionName}/${doc.id} â€” ${decision.reason}`);
  296:       skipped++;
  297:       continue;
  298:     }
  299:     const normalized = normalizeTimestamps(data);
  300:     // destBasePath is either /sandbox/{shopId} or /shops/{shopId}.
  301:     const destRef = destDb
  302:       .doc(destBasePath)
  303:       .collection(collectionName)
  304:       .doc(doc.id);
  305:     batch.set(destRef, normalized);
  306:     seeded++;
  307:     pendingInBatch++;
  308:     if (pendingInBatch >= BATCH_LIMIT) {
  309:       await batch.commit();
  310:       batch = destDb.batch();
  311:       pendingInBatch = 0;
  312:     }
  313:   }
  314: 
  315:   if (pendingInBatch > 0) {
  316:     await batch.commit();
  317:   }
  318:   console.log(`[${collectionName}] seeded=${seeded} skipped=${skipped}`);
  319:   return { seeded, skipped };
  320: }
  321: 
  322: async function main(): Promise<void> {
  323:   const args = parseArgs(process.argv.slice(2));
  324: 
  325:   console.log('[seed-prod-catalog] Configuration:');
  326:   console.log(`  src-env  : ${args.srcEnv} (${projectIdFor(args.srcEnv)})`);
  327:   console.log(`  dest-env : ${args.destEnv} (${projectIdFor(args.destEnv)})`);
  328:   console.log(`  shop-id  : ${args.shopId}`);
  329:   console.log(`  mode     : ${args.commit ? 'COMMIT (writes /shops/)' : 'DRY-RUN (writes /sandbox/)'}`);
  330:   console.log('');

codex
The patch introduces production/privacy-sensitive issues in the consent gate and prod catalog seeding. These can allow commits without durable consent evidence and can copy non-catalog voice-note metadata into production.

Full review comments:

- [P1] Persist consent before starting the commit flow — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:115-117
  For already phone-verified users, `startCommit()` performs the project commit before `recordConsent()` runs below; for anonymous users it advances into phone entry before the consent write. If the consent write then fails, the app has already advanced or committed without durable consent evidence, so this gate is fail-open. Persist the consent record successfully before advancing to OTP/commit, or move the commit behind a successful post-OTP consent write.

- [P1] Exclude customer voice notes from prod seeding — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:255-255
  Including the entire `voiceNotes` collection copies more than catalog metadata: project/customer voice notes can carry `attachmentType: 'project'|'customer'`, customer/project references in `attachmentRefId`, and optional transcripts. Because the copy loop seeds every doc and the PII filter does not understand these fields, a staging/dev shop with real chat or customer voice notes will leak that metadata into prod. Restrict this to catalog-safe attachment types or remove `voiceNotes` from the seed set.

- [P2] Seed customer parents with required fields — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:102-108
  When this path creates a first-time `/customers/{uid}` parent, it only writes `customerId` and `shopId`, but the `Customer` model requires `createdAt` and `CustomerRepo.createAnonymous()` normally also initializes fields such as `isPhoneVerified` and `previousProjectIds`. Any later `CustomerRepo.getByUid/watchByUid` on this consent-created record can throw during `Customer.fromJson` instead of returning usable customer info. Seed the same required shape as the normal customer creation path.

- [P2] Avoid an unindexed consent lookup — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:75-75
  This query filters on `version` and orders by `consentedAt`, but no matching `consentLog` composite index was added. In production Firestore this will fail with a missing-index error; the catch returns `false`, so previously consented users are prompted again and duplicate consent rows are written. Since this code only checks existence, remove the `orderBy` or add the required index.
2026-05-07T14:58:47.372134Z ERROR codex_core::session: failed to record rollout items: thread 019e02e5-5c2e-7a43-b67f-7a8a364f3c34 not found
2026-05-07T14:58:47.481839Z ERROR codex_core::session: failed to record rollout items: thread 019e02e5-5b33-7bb1-8806-9a8ceacdc96c not found
The patch introduces production/privacy-sensitive issues in the consent gate and prod catalog seeding. These can allow commits without durable consent evidence and can copy non-catalog voice-note metadata into production.

Full review comments:

- [P1] Persist consent before starting the commit flow — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:115-117
  For already phone-verified users, `startCommit()` performs the project commit before `recordConsent()` runs below; for anonymous users it advances into phone entry before the consent write. If the consent write then fails, the app has already advanced or committed without durable consent evidence, so this gate is fail-open. Persist the consent record successfully before advancing to OTP/commit, or move the commit behind a successful post-OTP consent write.

- [P1] Exclude customer voice notes from prod seeding — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:255-255
  Including the entire `voiceNotes` collection copies more than catalog metadata: project/customer voice notes can carry `attachmentType: 'project'|'customer'`, customer/project references in `attachmentRefId`, and optional transcripts. Because the copy loop seeds every doc and the PII filter does not understand these fields, a staging/dev shop with real chat or customer voice notes will leak that metadata into prod. Restrict this to catalog-safe attachment types or remove `voiceNotes` from the seed set.

- [P2] Seed customer parents with required fields — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:102-108
  When this path creates a first-time `/customers/{uid}` parent, it only writes `customerId` and `shopId`, but the `Customer` model requires `createdAt` and `CustomerRepo.createAnonymous()` normally also initializes fields such as `isPhoneVerified` and `previousProjectIds`. Any later `CustomerRepo.getByUid/watchByUid` on this consent-created record can throw during `Customer.fromJson` instead of returning usable customer info. Seed the same required shape as the normal customer creation path.

- [P2] Avoid an unindexed consent lookup — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:75-75
  This query filters on `version` and orders by `consentedAt`, but no matching `consentLog` composite index was added. In production Firestore this will fail with a missing-index error; the catch returns `false`, so previously consented users are prompted again and duplicate consent rows are written. Since this code only checks existence, remove the `orderBy` or add the required index.
