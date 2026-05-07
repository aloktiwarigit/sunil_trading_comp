OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e0393-ba19-7050-9887-5a3535629156
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 517ms:
 .github/workflows/deploy-production.yml            |  23 +
 .github/workflows/marketing-ci.yml                 |  17 +
 .github/workflows/seed-prod-catalog.yml            | 124 +++++
 .gitignore                                         |  10 +
 .../lib/features/auth/consent_repo.dart            | 154 +++++++
 .../lib/features/auth/dpdp_consent_sheet.dart      | 235 ++++++++++
 .../lib/features/orders/invoice_fonts.dart         |  75 ++++
 .../lib/features/orders/order_detail_screen.dart   |  26 +-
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
 docs/legal/shopkeeper-play-store-listing-v0.2.md   | 298 ++++++++++++
 docs/runbook/disaster_recovery.md                  | 236 ++++++++++
 docs/runbook/multi_tenant_breach_response.md       |   7 +-
 docs/runbook/prod_catalog_seed.md                  | 153 +++++++
 docs/runbook/staging-setup.md                      |  89 ++++
 docs/threat-model.md                               | 328 ++++++++++++++
 firestore.rules                                    |  57 +++
 functions/required_secrets.json                    |   7 +
 functions/src/firestore_backup.ts                  | 203 +++++++++
 functions/src/index.ts                             |   2 +
 functions/src/join_decision_circle.ts              |  66 ++-
 functions/src/lib/breach_notifier.ts               | 160 +++++++
 functions/src/multi_tenant_audit.ts                | 102 ++++-
 functions/test/breach_notifier.test.ts             | 256 +++++++++++
 functions/test/firestore_backup.test.ts            | 254 +++++++++++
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
 .../lib/src/theme/yugma_theme_extension.dart       |   7 +
 packages/lib_core/pubspec.yaml                     |  34 ++
 tools/download_full_fonts.sh                       | 103 +++++
 tools/generate_devanagari_subset.sh                |  86 +++-
 tools/generate_latin_subset.sh                     | 206 +++++++++
 tools/package.json                                 |   1 +
 tools/src/cross_tenant_integrity.test.ts           | 382 ++++++++++++++++
 tools/src/seed_prod_catalog.ts                     | 499 +++++++++++++++++++++
 74 files changed, 5980 insertions(+), 114 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .github/workflows/seed-prod-catalog.yml functions/src/firestore_backup.ts functions/src/lib/breach_notifier.ts functions/src/multi_tenant_audit.ts functions/src/join_decision_circle.ts firestore.rules tools/src/seed_prod_catalog.ts apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/project/commit_controller.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/customer_app/pubspec.yaml apps/shopkeeper_app/pubspec.yaml packages/lib_core/pubspec.yaml functions/src/index.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:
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
index 0000000..a610502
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
+      // exportDocuments() returns after the LRO is SUBMITTED, not completed.
+      // A full Firestore export takes minutes; we cannot wait for the LRO
+      // within a Cloud Function invocation. Record 'submittedAt' (not
+      // 'completedAt') so the DR runbook knows to verify the export file
+      // exists in GCS before treating the row as restorable.
+      const submittedAt = new Date();
+      const durationMs = submittedAt.getTime() - startedMs;
+      const operationName = operation.name ?? '';
+
+      logger.info('firestoreBackup: export operation submitted (async LRO — verify GCS before restore)', {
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
+          submittedAt: admin.firestore.Timestamp.fromDate(submittedAt),
+          durationMs,
+          outputUri,
+          operationName,
+          projectId,
+          executedByUid: SYSTEM_UID,
+          // completedAt intentionally absent — export is async (LRO).
+          // Verify gs://outputUri exists before restore per disaster_recovery.md.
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
index 0000000..5fd639b
--- /dev/null
+++ b/tools/src/seed_prod_catalog.ts
@@ -0,0 +1,499 @@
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
+  const keyLower = k.toLowerCase();
+
+  // Phone key check BEFORE the string-only guard — catches numeric phone values
+  // (e.g. phoneNumber: 9876543210) and formatted strings ('+91 98765 43210').
+  if (/phone/.test(keyLower)) {
+    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
+    if (typeof v === 'number') {
+      return { skip: true, reason: `numeric phone value in field '${path}'` };
+    }
+    if (typeof v === 'string') {
+      // Strip formatting chars (spaces, dashes, dots, parens) then test digit run.
+      const digits = v.replace(/[\s\-\.\(\)]/g, '');
+      if (/^\+?\d{6,}$/.test(digits)) {
+        return { skip: true, reason: `phone-shaped value in field '${path}'` };
+      }
+    }
+  }
+
+  if (typeof v !== 'string') return { skip: false, reason: '' };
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c --name-only' in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:
.github/workflows/deploy-production.yml
.github/workflows/marketing-ci.yml
.github/workflows/seed-prod-catalog.yml
.gitignore
apps/customer_app/lib/features/auth/consent_repo.dart
apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart
apps/customer_app/lib/features/orders/invoice_fonts.dart
apps/customer_app/lib/features/orders/order_detail_screen.dart
apps/customer_app/lib/features/project/commit_controller.dart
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/lib/features/project/commit_controller.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 373ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 354ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'firestore.rules'; "'$lines=Get-Content $p; for($i=760;$i -le 930;$i++){ if($i -le $lines.Length){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }}' in C:\Alok\Business Projects\Almira-Project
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
 911:         //     backdating evidence; ConsentRepo writes serverTimestamp()
 912:         //     which the rules engine resolves to request.time
 913:         //
 914:         // Read: shop operator for DPDP audits OR the customer themselves
 915:         // exercising their DPDP Â§11 right to know what data is held.
 916:         //
 917:         // Update + delete: forbidden in all cases â€” evidentiary integrity.
 918:         // -----------------------------------------------------------------
 919: 
 920:         match /consentLog/{ts} {
 921:           allow create: if request.auth != null
 922:                         && request.auth.uid == customerId
 923:                         && callerShopId() == null
 924:                         && (isAnonymous() || isPhoneVerified())
 925:                         && shopIsWritable(shopId)
 926:                         && exists(/databases/$(database)/documents/shops/$(shopId)/customers/$(customerId))
 927:                         && request.resource.data.keys().hasOnly([
 928:                              'version', 'noticeHash', 'locale', 'consentedAt'
 929:                            ])
 930:                         && request.resource.data.keys().hasAll([

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=1;$i -le 140;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/pubspec.yaml apps/shopkeeper_app/pubspec.yaml apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml apps/shopkeeper_app/lib/features/settings/settings_screen.dart packages/lib_core/lib/src/theme/yugma_theme_extension.dart .github/workflows/deploy-production.yml .github/workflows/marketing-ci.yml tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 389ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/firestore_backup.ts functions/src/index.ts functions/src/join_decision_circle.ts functions/src/lib/breach_notifier.ts functions/src/multi_tenant_audit.ts functions/required_secrets.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 358ms:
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
index 0000000..a610502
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
+      // exportDocuments() returns after the LRO is SUBMITTED, not completed.
+      // A full Firestore export takes minutes; we cannot wait for the LRO
+      // within a Cloud Function invocation. Record 'submittedAt' (not
+      // 'completedAt') so the DR runbook knows to verify the export file
+      // exists in GCS before treating the row as restorable.
+      const submittedAt = new Date();
+      const durationMs = submittedAt.getTime() - startedMs;
+      const operationName = operation.name ?? '';
+
+      logger.info('firestoreBackup: export operation submitted (async LRO — verify GCS before restore)', {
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
+          submittedAt: admin.firestore.Timestamp.fromDate(submittedAt),
+          durationMs,
+          outputUri,
+          operationName,
+          projectId,
+          executedByUid: SYSTEM_UID,
+          // completedAt intentionally absent — export is async (LRO).
+          // Verify gs://outputUri exists before restore per disaster_recovery.md.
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/multi_tenant_audit.ts | % { $global:i=0 } { $global:i++; '"'{0,4}: {1}' -f "'$global:i,$_ } | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 429ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/multi_tenant_audit.ts | Select-Object -Skip 258 | % { $global:j=258 } { $global:j++; '"'{0,4}: {1}' -f "'$global:j,$_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 441ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .firebaserc -ErrorAction SilentlyContinue; Get-Content firebase.json -ErrorAction SilentlyContinue' in C:\Alok\Business Projects\Almira-Project
 succeeded in 384ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1767ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1710ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T17:58:15.625703Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120190 milliseconds

 exited 124 in 120190ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T18:03:20.177253Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 300.4 seconds
Output:
command timed out after 300415 milliseconds

 exited 124 in 300415ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/privacy.astro apps/marketing_site/src/pages/terms.astro apps/marketing_site/package-lock.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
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
 succeeded in 364ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\apps\marketing_site
2026-05-07T18:03:33.119367Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.2 seconds
Output:

> yugma-dukaan-marketing@1.0.0 build
> astro build

14:03:33 [types] Generated 21ms
14:03:33 [build] output: "static"
14:03:33 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
14:03:33 [build] Collecting build info...
14:03:33 [build] ✓ Completed in 32ms.
14:03:33 [build] Building static entrypoints...
14:03:33 [ERROR] [vite] [31mx[39m Build failed in 16ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

 exited 1 in 2223ms:

> yugma-dukaan-marketing@1.0.0 build
> astro build

14:03:33 [types] Generated 21ms
14:03:33 [build] output: "static"
14:03:33 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
14:03:33 [build] Collecting build info...
14:03:33 [build] ✓ Completed in 32ms.
14:03:33 [build] Building static entrypoints...
14:03:33 [ERROR] [vite] [31mx[39m Build failed in 16ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/test/features/auth/dpdp_consent_test.dart | Select-Object -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 423ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/test/features/auth/dpdp_consent_test.dart | Select-Object -Skip 220 -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/commit_controller.dart | Select-Object -First 280' in C:\Alok\Business Projects\Almira-Project
 succeeded in 462ms:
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

import 'package:customer_app/features/auth/consent_repo.dart';
import 'package:customer_app/features/auth/dpdp_consent_sheet.dart'
    show kDpdpConsentNoticeText, kDpdpConsentNoticeVersion;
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

      // Consent migration on credential-already-in-use collision:
      // orphanedAnonymousUid is non-null only on the collisionMerger path,
      // meaning the UID changed. The primary consent row was written under
      // the anon UID before OTP; write a second row under the resolved phone
      // UID so the final account carries its own DPDP evidence.
      if (result.orphanedAnonymousUid != null) {
        try {
          final consentRepo = ref.read(consentRepoProvider);
          await consentRepo.recordConsent(
            shopId: shopId,
            uid: result.user.uid,
            version: kDpdpConsentNoticeVersion,
            noticeText: kDpdpConsentNoticeText,
          );
        } catch (_) {
          // Best-effort â€” primary row under anon UID is still valid DPDP evidence.
        }
      }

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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class AppUser|class PhoneUpgradeCoordinator|orphanedAnonymousUid|createAnonymous|previousProjectIds" -n packages apps/customer_app/lib | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:
packages\lib_core\test\cross_tenant_integrity_test.dart:65:        expect(cust.previousProjectIds, isEmpty);
apps/customer_app/lib\features\auth\consent_repo.dart:100:    // CustomerRepo.createAnonymous() produces so that Customer.fromJson()
apps/customer_app/lib\features\auth\consent_repo.dart:110:          'previousProjectIds': <String>[],
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:23://   - Returns PhoneUpgradePath.collisionMerger with orphanedAnonymousUid set
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:240:      await customerRepo.createAnonymous(user.uid);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:253:      expect(result.orphanedAnonymousUid, isNull);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:301:      await customerRepo.createAnonymous(sourceUid);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:315:        'previousProjectIds': <String>[],
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:340:      expect(result.orphanedAnonymousUid, equals(sourceUid));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:431:        'previousProjectIds': <String>[],
apps/customer_app/lib\features\project\commit_controller.dart:211:      // orphanedAnonymousUid is non-null only on the collisionMerger path,
apps/customer_app/lib\features\project\commit_controller.dart:215:      if (result.orphanedAnonymousUid != null) {
apps/customer_app/lib\features\project\commit_screen.dart:126:      // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
packages\lib_core\lib\src\adapters\auth_provider.dart:40:class AppUser {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:145:    this.orphanedAnonymousUid,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:156:  final String? orphanedAnonymousUid;
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:298:        orphanedAnonymousUid: sourceUid,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:324:      if (result.orphanedAnonymousUid != null)
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:325:        'orphaned_uid': result.orphanedAnonymousUid!,
packages\lib_core\lib\src\repositories\customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
packages\lib_core\lib\src\repositories\customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:96:        'previousProjectIds': <String>[],
packages\lib_core\lib\src\repositories\customer_repo.dart:100:    _log.info('createAnonymous uid=$uid');
packages\lib_core\lib\src\models\customer.dart:26:    @Default(<String>[]) List<String> previousProjectIds,
packages\lib_core\lib\src\models\customer.dart:37:  bool get isRepeatCustomer => previousProjectIds.isNotEmpty;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/repositories/customer_repo.dart | Select-Object -First 180; Get-Content packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart | Select-Object -First 380' in C:\Alok\Business Projects\Almira-Project
 succeeded in 411ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/join_decision_circle.ts | Select-Object -First 360' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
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

    // Pre-fetch DC refs owned by sourceUid before the transaction.
    // Firestore disallows collection queries inside transactions; resolve refs
    // here and pass them in. Only needed on the legacy phone-collision path.
    let dcRefsToMigrate: admin.firestore.DocumentReference[] = [];
    if (!tokenPayload) {
      const dcSnap = await shopRef
        .collection('decision_circles')
        .where('primaryCustomerUid', '==', sourceUid)
        .get();
      dcRefsToMigrate = dcSnap.docs.map((d) => d.ref);
    }

    try {
      await db.runTransaction(async (txn) => {
        // Verify shop exists.
        const shopSnap = await txn.get(shopRef);
        if (!shopSnap.exists) {
          throw new HttpsError('not-found', `Shop '${shopId}' not found.`);
        }

        // â”€â”€ 1. Migrate Decision Circle membership â”€â”€
        // Token path (wa.me DC join): PARTICIPANT ADD â€” skip DC migration.
        // Legacy path (phone collision, no token): reassign primaryCustomerUid.
        // Docs are keyed by projectId, not uid â€” use the pre-fetched refs.
        // All txn.get() calls must precede txn.update() calls: Firestore
        // rejects reads after writes within the same transaction.
        if (!tokenPayload && dcRefsToMigrate.length > 0) {
          const dcSnaps = await Promise.all(
            dcRefsToMigrate.map((r) => txn.get(r)),
          );
          for (const snap of dcSnaps) {
            if (snap.exists) {
              txn.update(snap.ref, {
                primaryCustomerUid: destUid,
                mergedFrom: sourceUid,
                mergedAt: admin.firestore.FieldValue.serverTimestamp(),
                updatedByUid: SYSTEM_UID,
              });
            }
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/join_decision_circle.ts | Select-Object -Skip 360 -First 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "decisionCircle|decision_circles|DecisionCircle" -n' in C:\Alok\Business Projects\Almira-Project
2026-05-07T18:04:11.334335Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 370ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | Select-String -Pattern 'decisionCircle|decision_circles|Decision Circle|decision circle' -CaseSensitive:"'$false | Select-Object -First 200 | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2327ms:
C:\Alok\Business Projects\Almira-Project\CLAUDE.md:79:4. **Decision Circle is a feature flag, NOT a schema foundation.** A `Project` works fully without any `DecisionCircle` document.
C:\Alok\Business Projects\Almira-Project\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
C:\Alok\Business Projects\Almira-Project\firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
C:\Alok\Business Projects\Almira-Project\firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\firestore.rules:716:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
C:\Alok\Business Projects\Almira-Project\firestore.rules:967:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
C:\Alok\Business Projects\Almira-Project\firestore.rules:972:      match /decision_circles/{dcId} {
C:\Alok\Business Projects\Almira-Project\firestore.rules:985:        // was able to read shop A's decision circles before this fix.
C:\Alok\Business Projects\Almira-Project\README.md:41:4. **Decision Circle is a feature flag, NOT a schema foundation.** A Project works fully without any DecisionCircle document.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\CLAUDE.md:79:4. **Decision Circle is a feature flag, NOT a schema foundation.** A `Project` works fully without any `DecisionCircle` document.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:716:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:967:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:972:      match /decision_circles/{dcId} {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:985:        // was able to read shop A's decision circles before this fix.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\README.md:41:4. **Decision Circle is a feature flag, NOT a schema foundation.** A Project works fully without any DecisionCircle document.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\.remember\project-map.md:72:| `joinDecisionCircle` | `join_decision_circle.ts` | HTTPS Callable — HMAC-gated DC membership |
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\.remember\ui-quality-bar.md:76:| Decision Circle as required schema | DC is a feature flag, not a schema foundation |
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:129777:// AC #5: works without Decision Circle (per-device fallback)
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:129843:/// Maps UIDs to persona labels if Decision Circle data is available.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:131153:// AC #2: applies elder UI tier regardless of Decision Circle
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:131155:// AC #4: works even if Decision Circle disabled
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:131237:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:131335:            .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:132933:    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:132935:        .getBool(FeatureFlags.decisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:132940:          .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:136319:� �5� �@� �G� �L� �V� �Z� �e� �o� �y� �}� ��� ��� ��� ��� ��� ��� ��� ��� ��� ��� ��� �� �	� �� �$� �/� �<� �I� �S� �d� �s� �~� ��� ��� ��� ��� ��� ��� ��� �&� �7� �A� �W� �k� ��� ��� ��� ��� ��� ��� ��� �� �� �&� �1� �I� �P� �g� �z� ��� ��� ��� ��� ��� ��CustomerAppkey$creationLocationd_0dea112b090073317d4buildcontextref[APP] CustomerApp.build() calledwrapWidthrouterwatch[APP] routerProvider watchedonboarding[APP] onboardingProvider watched — isLoading=isLoading, hasError=, hasValue=hasValueisElderisLargeTextelderTierActivethemeDatadata_buildThemethemeTokenstitleSunil Trading CompanydebugShowCheckedModeBannertheme_buildDefaultThemethemeAnimationDurationrouterConfigtokensisElderTierextuseMaterial3colorSchemeseedColorprimaryColorHexreplaceFirst#radix|4278190080extensionsdefaultExtConsentRepo_firestore_shopIdProviderfirestoreshopIdProvider_consentLogCollectionuidcollectionshopsdocshopIdcustomersconsentLog_customerDochasConsentedsnaporderByconsentedAtdescendinglimitgetdocsisNotEmptye[ConsentRepo] hasConsented read failed (fail-closed): recordConsentversionnoticeTextsetcustomerIdmerge[ConsentRepo] parent customer-doc seed skipped: hashconvertencodetoStringaddnoticeHashlocalehiconsentRepoProviderreadconsentSessionMemoProvider_DpdpConsentSheetmediaHeightsizeheightmaxHeight*canPopchildconstraintsmainAxisSizechildrenpaddingwidthdecorationcolorshopDividerborderRadiuscrossAxisAlignmenttrimstyleonTapurimodePrivacy Policy (पूरी)copyWithshopPrimarybackgroundbackgroundColordebugLabeldecorationColordecorationStyledecorationThicknessfontFamilyfontFamilyFallbackfontFeaturesfontSizefontStylefontVariationsfontWeightforegroundinheritleadingDistributionletterSpacingoverflowpackageshadowstextBaselinewordSpacingshopSurfacebordertoptapTargetMinonPressedpopforegroundColorshopTextOnPrimaryshapetextStylefontFamilyDevanagariBodyshopTextSecondarykDpdpConsentNoticeVersionkPrivacyPolicyUrlkDpdpConsentNoticeTextshowDpdpConsentSheetresultisDismissibleenableDragisScrollControlleduseSafeAreasurfacebuildersheetContext_curatedShortlistRepoProvider_inventorySkuRepoProvidercuratedShortlistsPreviewProviderreposhortlistslistAllmapsoccasionTagoccasionoccasionLabeltitleDevanagariskuCountskuIdsInOrderlengthtoListgrowablecuratedShortlistByOccasionProvidercallallShortlistscastfirstWhereorElsedependenciesnameshortlistSkusProvidershortlistfutureskuReposkusgetByIdsskuMap:sync-for-iteratoriteratormoveNextcurrent[]=skuIdwhereidcontainsKey[]allActiveSkusProvideractiveisActiveinStocksortabbasePricecompareToskuByIdProviderwatchByIdChatStatemessagespendingMessageIdsthreadisLoadingOlderhasOlderMessagesChatController_log_messagesSub_acceptingProposal_projectIdargonDisposecancelauthProviderusercurrentUserthreadRefchatThreadsthreadSnapexiststhreadIdthreadDataprojectIdcustomerUidcustomerDisplayNamedisplayNameparticipantUidscreatedAtunreadCountForCustomerunreadCountForShopkeeperchatThreadRepoapplyParticipantPatch_startMessageListenerinitialMessages_fetchMessages>=sendTexttextstatemessageId_nowoptimisticMessageauthorUidauthorRoletypesentAttextBodycustomerreadByUidsupdatednewPendingremoveacceptPriceProposalproposalMsgmisPriceProposalproposedPricetargetLineItemIdlineItemIdprojectRefprojectslineItemNotFoundrunTransactiontxncurrentStatedraftnegotiatingrawItemslineItemsupdatedItemsskuNametotalAmountlineItemFoundrawitemfinalPriceeffectivePricetoIntunitPriceInrqtyquantity+warningacceptPriceProposal: lineItemId= not found in project= — abortingupdateupdatedAtsysMsgRefsystem₹ पर  पक्का हुआmaxAttemptstimeoutacceptPriceProposal: surfacing lineItemNotFound to UIlineItemNotFound:invalidateinfoprice proposal accepted: messageId=acceptPriceProposal failed: logloadOlderMessagesoldestMessagefirstquerystartAftertoIso8601StringolderMessagesmergedaddAlllimitToLastsnapshotsincludeMetadataChangessourcelistenanyrmcontainsconfirmedIdstoSetpendingMessagescancelOnErroronDoneonErrorchatControllerProviderfamilyCustomerChatScreenstringscreateState_CustomerChatScreenState_hasMarkedReadchatAsyncwidgetshopBackgroundbodyopsAppNotAuthorizedbodyDevaorderSuffixsubstring-toUpperCasethreadTitlechatThreadTitleWithOrderloadingappBariconThemeshopAccenterrorerrchatStateaddPostFrameCallbackmarkThreadAsReadcurrentUiddeliveryStatusesmsgdraftStateproposalMetadatalineItemliisAcceptedoriginalPricecurrentUserUidonSendTextnotifieronLoadOlderonBackonAcceptProposalReadTrackingControllerbatchbatchCount>commitreadTrackingProviderreadStatusLabelothersisEmptyreadStatusSeenreadStatusSeenByCountOnboardingStatelocaleCodeshopOnboardingController[ONBOARDING] build() ENTERED[ONBOARDING] authProvider OK[ONBOARDING] shopId=existing[ONBOARDING] currentUser=nullsignInAnonymousReading shop doc...shopDocactiveFromDayshopLifecycleChangedAtdpdpRetentionUntilShop doc read failed: Reading theme doc...themeDocTheme doc read failed: Firestore reads done, getting SharedPreferences...prefsSharedPreferences loaded, resolving locale...remoteConfiguserOverridegetStringOnboarding complete — locale=, shop=toggleLocalenewCodeennewStringssetStringrefreshTheme_fallbackShopbrandNamebrandNameEnglishbrandNameDevanagariownerUidmarketmarketArea_normalizeTimestampvaluetoDateonboardingControllerProvider_localePrefsKeySplashScreen_SplashScreenState_controller_fadeAnimation_scaleAnimationinitStatevsyncdurationcurvedparentcurvebeginendanimateforwardfromdisposeopacityscalemainAxisAlignmentgradient__SplashScreenState&State&SingleTickerProviderStateMixin_ticker_tickerModeNotifier was disposed with an active Ticker.runtimeType created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active. The Ticker must be disposed before calling super.dispose().describeForErrorThe offending ticker wasremoveListener_updateTickercreateTickeronTick is a SingleTickerProviderStateMixin but multiple tickers were created.A SingleTickerProviderStateMixin can only be used as a TickerProvider once.created by _updateTickerModeNotifieractivatemutednewNotifieraddListenerdebugFillPropertiespropertiestickerDescription#0#0#0#3#0#3#isSet#0#1#0#1#isSet#0#5#0#5#isSet#0#7#0#7#isSetactive but mutedinactive and mutedinactivetickerdescriptionshowSeparatordefaultValuerootBundlepwInvoiceFontsdevaDisplaydevaBodydevaBodyItalicmono_tiroPath_muktaPath_dmMonoPathloadFromBundletiroBytesloadmuktaBytesdmMonoBytestiromuktadmMonoauthProviderInstanceProvider_TimelineEntrylabeltimestampisCurrentOrderDetailScreenprojectAsyncordersTitleh2DevaprojectemptyOrdersList_buildDetailshortIdboxShadowmonoNumeralshopTextPrimaryorderItemCount · #fontFamilyEnglishBodyorderStatusLabel_buildTimeline_generateAndShareInvoiceiconorderDownloadReceiptsidelineItemsHeader_buildLineItemsentries_buildTimelineEntriesi<entryisFirstisLastcommittedAttimelineCommittedpaidAtudhaarLedgerIdtimelineUdhaarStartedtimelinePaidtimelineBankTransferPendingdeliveredAttimelineDeliveringtimelineDeliveredclosedAttimelineClosedtimelineCancelledtimelineDraft×mountedshowSnackBarcontentreceiptGeneratingsnackBarAnimationStylefontstemplatedevaDisplayFontdevaBodyFontdevaBodyFontItalicmonoFontcontaineronboardingStatecustomerNamereceiptCustomerFallbackpayloadshopTokenspdfBytesgeneratetempDirdatefileNamefilepath/writeAsBytesflushsubjectreceiptShareSubjectreceiptGenerationErrorshade700_TimelineRowactiveColortextColorshopTextMuted_formatDatehouramPmPMAMminminutepadLeft0day monthNamemonthyear, :customerProjectDetailProviderprojectCustomerUidlastMessageAtOrderListScreenprojectsAsyncnoOrdersYettextAlignonRefreshitemCountseparatorBuilder__itemBuilderctx_OrderCardstateLabel/orders/withValuesalphabluecolorSpacegreenredcaptionDevaâ‚¹lastMessagePreviewmaxLines_stateLabelstateBadgeDraftstateBadgeNegotiatingstateBadgeCommittedstateBadgePaidstateBadgeDeliveringstateBadgeAwaitingVerificationstateBadgeClosedstateBadgeCancelledcustomerProjectsProviderisEqualToarrayContainsarrayContainsAnyisGreaterThanisGreaterThanOrEqualToisLessThanisLessThanOrEqualToisNotEqualToisNullwhereInwhereNotInisElderTierProviderpersonaStateLargeTextNotifier_loadgetBoollarge_text_enabledtogglesetBoolLargeTextTogglelargeTextToggleLabelonChangedlargeTextProviderPersonamemummyJipapaJibhabhidadichachaJiothervalues#index#name_enumToStringPersona._namePersonaStatepersonacustomLabeldisplayLabelPersonaNotifierindexgetIntpersona_indexpersona_custom_labelsetPersonasetIntcurrent_shop_idcurrent_user_uiddecision_circlescurrentActivePersonapersonaDisplayLabelPersonaToggleButtonguestModeEnabledguest_mode_enabled_showPersonaSheetcustomLabelControllersetSheetStatepersonaSheetTitlespacingrunSpacingpisSelectedselectedselectedColoronSelectedcontrollermaxLengthhintTextpersonaCustomLabelHinthintStyleonSubmittedthenPersonaAppBarIndicatorpersonaProviderCommitFlowStageidleenteringPhoneawaitingOtpcommittingcommittedCommitFlowStage.CommitFlowStatestageverificationIdphoneE164errorMessagecommittedProjectCommitController_cooldownTimer_otpCooldownSecondsotpCooldownSecondsstartCommitneedsOtpisAnonymous_executeCommitcustomerPhonephoneNumbersendOtprequestPhoneVerification_startCooldownOTP send failed: verifyOtpAndCommitotpCodecustomerRepocoordinatorupgradeAnonymousToPhonelogEventparameterscallOptionsOTP verify failed: projectRepoapplyCustomerCommitPatchgetByIdpost-commit read failed (commit succeeded): project committed: commit transaction failed: messagecommit failed (network/unknown): unknownretrytimer<=_mapAuthErrorcodeotpInvalidCodeotpCodeExpiredinvalidPhoneNumbernetworkquotaExhaustedcommitControllerProviderCommitScreen_CommitScreenState_phoneController_otpController_phoneFormKey_otpFormKey_isCommitting_handleCommitTapmemoKeymemoalreadyacceptedcommitAsyncdraftAsynccommitButtonPakkaelevationscrolledUnderElevationflowState_buildOrderSummary_buildPhoneInput_buildOtpInput_buildCommitting_buildConfirmation_buildErroremptyDraftListitemstotal × ₹_buildCommitBarorderTotalLabelshopCommitotpPromptBhaiyaNeedsItkeyboardTypeautovalidateModevalidatordigitsreplaceAll[^0-9]validationRequirednormalizedstartsWith91labelTextphoneInputLabellabelStyleprefixText+91 prefixStylefocusedBorderborderSidecooldownisCoolingDownvalidate+91disabledBackgroundColorwithOpacitydisabledForegroundColorotpResendCountdownotpSendButtonotpCodeLabelcounterTextotpVerifyButtonwatchedStatetweensemanticLabelOrder confirmedcommitSuccessTitle/project//paymentproceedToPaymenterrorTextcommitFailedErrorDraftStateDraftController[DRAFT] querying drafts for uid=, shopId=[DRAFT] query succeeded, docs=st[DRAFT] query FAILED: [DRAFT] stack: addSkuskualreadyExistsnewItemnameDevanagari_createDraftProject_updateDraftLineItemsremoveLineItem_deleteProjectupdateQuantitynewQuantitynotesundoRemoveLineItemcancelDraftapplyCustomerCancelPatchcreateDraftdcEnabledprimaryCustomerUidparticipantssessionIdpersonaLabelमैंlastSeenAtapplyCustomerDraftLineItemPatchdeleteDraft_generateIddraftControllerProviderDraftListScreenonBrowseonTalkToBhaiyaonCommitmyListTitle_buildEmptyState_buildItemsList_computeTotalfoldsumlineTotalInrskuAddToListdirectionalignmentRemove itemonDismissedremovedItemdraftItemRemovedactiondraftUndoRemoveonRemoveonQuantityChangedconfirmeddraftQtyHighTitledraftQtyHighBodyactionsdraftQtyHighCanceldraftQtyHighConfirm_buildBottomBardraftTotalLabelskuTalkToBhaiya_DraftLineItemTileDecrease quantityIncrease quantityminWidthminHeight_QuantityButtonPaymentFlowStagelaunchingawaitingReturnrecordingsubmittedPaymentFlowStage.paidPaymentFlowStatePaymentControllerlaunchUpiPaymentshopVpashopNameupiUrilaunching UPI intent: canLaunchnoUpiAppUPI launch failed: launchFailedselectCodapplyCustomerCodPatchCOD selected: COD selection failed: COD failed (network/unknown): selectBankTransferapplyCustomerBankTransferPatchbank transfer reported: bank transfer failed: bank transfer failed (network/unknown): confirmPaymentcustomerVpaapplyCustomerPaymentPatchpayment recorded: payment recording failed: payment failed (network/unknown): paymentControllerProviderPaymentScreenpaymentAsyncupiPayButton_buildPaymentOptions_buildLoading_buildAwaitingReturn_buildSuccessupiVpa_showOtherMethodspaymentOtherMethodsPayment processingpaymentProcessingpaymentSuccessPakkaPayment successful_successHeadline_successSubtitlepaymentSuccessViewOrder/landingpaymentSuccessBackHomeawaitingVerificationMessagepaymentMethodcodcodConfirmNotenoUpiAppFoundpaymentFailedPayment errorcodOption_showCodConfirmationhasBankDetailsbankTransferOption_showBankDetailsdialogContextcodConfirmButtonbankAccountNumberLabelbankAccountNumberbankIfscLabelbankIfscbankAccountHolderLabelbankAccountHolderNamebankBranchLabelbankBranchUPIbankTransferMarkPaid_OtherMethodTile_BankDetailRowonLongPressCopiedDeactivationBannershopLifecycleonFaqTaponExportTapretentionDaysdifferenceinDaysclampbannerTextshopPurgeScheduledBannershopDeactivatingBannerbottomshopDeactivationFaqTitledataExportCtaDeactivationFaqScreen_faqItemदुकान क्यों बंद हो रही है?मेरे पैसे का क्या होगा?मेरे ऑर्डर का क्या होगा?उधार खाता?मेरा डेटा कब तक सुरक्षित है?आपका डेटा  दिन तक सुरक्षित है। उसके बाद हटा दिया जाएगा।questionanswerPresenceBannerpresenceStatuspresenceMessagereturnTimehasAwayVoiceNoteonPlayVoiceNoteavailableresolvedStringsreturnTextpresenceReturnBy_statusIcontooltippresenceListenVoiceCustomerUdhaarScreenledgersAsyncudhaarScreenTitlefontFamilyDevanagariDisplayledgersudhaarNoLedgersopenlisClosedclosed_buildSummaryCardudhaarOpenLedgersledger_buildLedgerCardudhaarClosedLedgersopenLedgerstotalBaakirunningBalanceudhaarTotalBaakiudhaarOpenAccountsCountudhaarOriginalAmountPrefix: ₹recordedAmountudhaarSettledBadgeudhaarBaakiLabelpartialPaymentReferencesudhaarPartialPaymentCountreminderCountLifetimeudhaarRemindersSentCountledgerId_udhaarLedgerRepoProvider_customerUdhaarLedgersProviderwatchByCustomerFirebaseOptionsdefaultTargetPlatformkIsWebTargetPlatformDefaultFirebaseOptionsandroidioscurrentPlatformDefaultFirebaseOptions are not supported for this platform.fbmainauthProviderInstanceProvider must be overridden in main.dartoptionsResolved shopId=firebaseAuthsetCustomKeysetUserPropertyanalyticscrashlyticsoverridesoverrideWithValuenewShopIdshop re-bind requested:  (current=)stackrecordErrorfatalinformationprintDetailsreason_configureLogginglevelonRecordrecord[] loggerName: routerProviderinitialLocationredirectmatchedLocation/unresolved-shophasErrorisReadyisOnSplashisOnLandingroutesinnerRefpreviewsfeaturedProductslifecycledeactivationBanner/deactivation-faqpresenceBanneronShortlistTap/shortlist/onGreetingPlayautoPlayGreetingonPresenceVoiceNotepreviewShortlistshasGreetingVoiceNotegreetingVoiceNoteIdgreetingDurationSecondscurrentLocaleCodeonLocaleToggleonMyListTap/draftonOrdersTap/ordersonUdhaarTap/udhaaronDeactivationFaqTaponProductTap/sku/shellRefshellOnboardingonVoiceNotepageBuilderpageKey/chat/commit/project/:id/commitpathParameters/project/:id/payment/orders/:idretentionUntil/shortlist/:occasionTagshortlistAsyncskusAsyncemptyShortlistNotYetCuratedonSkuTap/sku/:skuIdskuAsyncgoldenHourUrlfallbackPhotoUrlsworkingUrlgoldenHourPhotoUrlworkingLightPhotoUrlonAddToList/project/:id/chat_buildTransitionPagetransitionsBuilderanimationsecondaryAnimationpositiontransitionDurationfile:///C:/Alok/Business%20Projects/Almira-Project/.claude/worktrees/feat+prod-readiness-A5-dpdp/apps/customer_app/lib/app.dartMaterialAppsRGBfile:///C:/Alok/Business%20Projects/Almira-Project/.claude/worktrees/feat+prod-readiness-A5-dpdp/apps/customer_app/lib/features/auth/dpdp_consent_sheet.dartContainerPaddingstartआगे बढ़ने से पहले, यह जानना ज़रूरी है:
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:954997:///   3. Run any state migration (Decision Circle / Project draft / chat
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962201:  bool get decisionCircleEnabled =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962202:      _remoteConfig.getBool(FeatureFlags.decisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962211:  bool get joinDecisionCircleEnabled =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962212:      _remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962234:    this.decisionCircleEnabled = false,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962239:    this.joinDecisionCircleEnabled = false,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962255:  bool decisionCircleEnabled;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962265:  bool joinDecisionCircleEnabled;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962323:  /// Decision Circle (Pariwar pillar) — feature-flagged per ADR-009.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962326:  static const String decisionCircleEnabled = 'decision_circle_enabled';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962344:  /// C-6: joinDecisionCircle Cloud Function — gates the real UID merger.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962346:  static const String joinDecisionCircleEnabled =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962668:    FeatureFlags.decisionCircleEnabled: false,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:962727:// Slow-changing cosmetic flags (`decisionCircleEnabled`, `guestModeEnabled`,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:964271:  /// Empty Decision Circle — only the primary user so far.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:964272:  String get emptyDecisionCircle;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:964302:  // §10 — Decision Circle persona toggle (UX Spec §5.5 #23–24)
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:964828:  /// "Decision Circle (family)" feature label.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:964829:  String get settingsDecisionCircle;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:965334:  String get emptyDecisionCircle =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:965366:  // ---- §10 Decision Circle persona toggle ----
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:965861:  String get settingsDecisionCircle => 'Decision Circle (Family)';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:966652:  String get emptyDecisionCircle =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:966684:  // ---- §10 Decision Circle persona toggle ----
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:967178:  String get settingsDecisionCircle => 'Decision Circle (परिवार)';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970309:// DecisionCircle — Freezed model for
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970310://   /shops/{shopId}/decision_circles/{projectId}.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970312:// Per SAD §5 DecisionCircle (optional schema) + ADR-009.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970313:// Feature-flagged via `decisionCircleEnabled`.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970315:// The DecisionCircle is the Pariwar pillar's core primitive — it tracks
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970326:/// A participant session in the decision circle.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970328:class DecisionCircleParticipant with _$DecisionCircleParticipant {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970329:  const factory DecisionCircleParticipant({
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970334:  }) = _DecisionCircleParticipant;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970336:  factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970337:      _$DecisionCircleParticipantFromJson(json);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970340:/// The DecisionCircle document.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970342:class DecisionCircle with _$DecisionCircle {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970343:  const factory DecisionCircle({
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970350:    @Default(<DecisionCircleParticipant>[])
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970351:    List<DecisionCircleParticipant> participants,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970358:  }) = _DecisionCircle;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970360:  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970361:      _$DecisionCircleFromJson(json);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970381:DecisionCircleParticipant _$DecisionCircleParticipantFromJson(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970383:  return _DecisionCircleParticipant.fromJson(json);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970387:mixin _$DecisionCircleParticipant {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970393:  /// Serializes this DecisionCircleParticipant to a JSON map.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970396:  /// Create a copy of DecisionCircleParticipant
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970399:  $DecisionCircleParticipantCopyWith<DecisionCircleParticipant> get copyWith =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970404:abstract class $DecisionCircleParticipantCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970405:  factory $DecisionCircleParticipantCopyWith(DecisionCircleParticipant value,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970406:          $Res Function(DecisionCircleParticipant) then) =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970407:      _$DecisionCircleParticipantCopyWithImpl<$Res, DecisionCircleParticipant>;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970417:class _$DecisionCircleParticipantCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970418:        $Val extends DecisionCircleParticipant>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970419:    implements $DecisionCircleParticipantCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970420:  _$DecisionCircleParticipantCopyWithImpl(this._value, this._then);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970427:  /// Create a copy of DecisionCircleParticipant
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970459:abstract class _$$DecisionCircleParticipantImplCopyWith<$Res>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970460:    implements $DecisionCircleParticipantCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970461:  factory _$$DecisionCircleParticipantImplCopyWith(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970462:          _$DecisionCircleParticipantImpl value,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970463:          $Res Function(_$DecisionCircleParticipantImpl) then) =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970464:      __$$DecisionCircleParticipantImplCopyWithImpl<$Res>;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970475:class __$$DecisionCircleParticipantImplCopyWithImpl<$Res>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970476:    extends _$DecisionCircleParticipantCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970477:        _$DecisionCircleParticipantImpl>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970478:    implements _$$DecisionCircleParticipantImplCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970479:  __$$DecisionCircleParticipantImplCopyWithImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970480:      _$DecisionCircleParticipantImpl _value,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970481:      $Res Function(_$DecisionCircleParticipantImpl) _then)
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970484:  /// Create a copy of DecisionCircleParticipant
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970494:    return _then(_$DecisionCircleParticipantImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970517:class _$DecisionCircleParticipantImpl implements _DecisionCircleParticipant {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970518:  const _$DecisionCircleParticipantImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970524:  factory _$DecisionCircleParticipantImpl.fromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970525:      _$$DecisionCircleParticipantImplFromJson(json);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970538:    return 'DecisionCircleParticipant(sessionId: $sessionId, personaLabel: $personaLabel, deviceId: $deviceId, lastSeenAt: $lastSeenAt)';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970545:            other is _$DecisionCircleParticipantImpl &&
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970561:  /// Create a copy of DecisionCircleParticipant
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970566:  _$$DecisionCircleParticipantImplCopyWith<_$DecisionCircleParticipantImpl>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970567:      get copyWith => __$$DecisionCircleParticipantImplCopyWithImpl<
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970568:          _$DecisionCircleParticipantImpl>(this, _$identity);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970572:    return _$$DecisionCircleParticipantImplToJson(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970578:abstract class _DecisionCircleParticipant implements DecisionCircleParticipant {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970579:  const factory _DecisionCircleParticipant(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970583:      final DateTime? lastSeenAt}) = _$DecisionCircleParticipantImpl;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970585:  factory _DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970586:      _$DecisionCircleParticipantImpl.fromJson;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970597:  /// Create a copy of DecisionCircleParticipant
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970601:  _$$DecisionCircleParticipantImplCopyWith<_$DecisionCircleParticipantImpl>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970605:DecisionCircle _$DecisionCircleFromJson(Map<String, dynamic> json) {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970606:  return _DecisionCircle.fromJson(json);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970610:mixin _$DecisionCircle {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970617:  List<DecisionCircleParticipant> get participants =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970626:  /// Serializes this DecisionCircle to a JSON map.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970629:  /// Create a copy of DecisionCircle
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970632:  $DecisionCircleCopyWith<DecisionCircle> get copyWith =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970637:abstract class $DecisionCircleCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970638:  factory $DecisionCircleCopyWith(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970639:          DecisionCircle value, $Res Function(DecisionCircle) then) =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970640:      _$DecisionCircleCopyWithImpl<$Res, DecisionCircle>;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970646:      List<DecisionCircleParticipant> participants,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970652:class _$DecisionCircleCopyWithImpl<$Res, $Val extends DecisionCircle>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970653:    implements $DecisionCircleCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970654:  _$DecisionCircleCopyWithImpl(this._value, this._then);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970661:  /// Create a copy of DecisionCircle
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970689:              as List<DecisionCircleParticipant>,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970703:abstract class _$$DecisionCircleImplCopyWith<$Res>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970704:    implements $DecisionCircleCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970705:  factory _$$DecisionCircleImplCopyWith(_$DecisionCircleImpl value,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970706:          $Res Function(_$DecisionCircleImpl) then) =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970707:      __$$DecisionCircleImplCopyWithImpl<$Res>;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970714:      List<DecisionCircleParticipant> participants,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970720:class __$$DecisionCircleImplCopyWithImpl<$Res>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970721:    extends _$DecisionCircleCopyWithImpl<$Res, _$DecisionCircleImpl>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970722:    implements _$$DecisionCircleImplCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970723:  __$$DecisionCircleImplCopyWithImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970724:      _$DecisionCircleImpl _value, $Res Function(_$DecisionCircleImpl) _then)
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970727:  /// Create a copy of DecisionCircle
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970739:    return _then(_$DecisionCircleImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970755:              as List<DecisionCircleParticipant>,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970770:class _$DecisionCircleImpl implements _DecisionCircle {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970771:  const _$DecisionCircleImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970775:      final List<DecisionCircleParticipant> participants =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970776:          const <DecisionCircleParticipant>[],
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970781:  factory _$DecisionCircleImpl.fromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970782:      _$$DecisionCircleImplFromJson(json);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970793:  final List<DecisionCircleParticipant> _participants;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970799:  List<DecisionCircleParticipant> get participants {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970815:    return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970822:            other is _$DecisionCircleImpl &&
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970847:  /// Create a copy of DecisionCircle
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970852:  _$$DecisionCircleImplCopyWith<_$DecisionCircleImpl> get copyWith =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970853:      __$$DecisionCircleImplCopyWithImpl<_$DecisionCircleImpl>(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970858:    return _$$DecisionCircleImplToJson(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970864:abstract class _DecisionCircle implements DecisionCircle {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970865:  const factory _DecisionCircle(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970869:      final List<DecisionCircleParticipant> participants,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970871:      required final DateTime createdAt}) = _$DecisionCircleImpl;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970873:  factory _DecisionCircle.fromJson(Map<String, dynamic> json) =
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970874:      _$DecisionCircleImpl.fromJson;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970886:  List<DecisionCircleParticipant> get participants;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970896:  /// Create a copy of DecisionCircle
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970900:  _$$DecisionCircleImplCopyWith<_$DecisionCircleImpl> get copyWith =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970920:_$DecisionCircleParticipantImpl _$$DecisionCircleParticipantImplFromJson(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970922:    _$DecisionCircleParticipantImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970931:Map<String, dynamic> _$$DecisionCircleParticipantImplToJson(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970932:        _$DecisionCircleParticipantImpl instance) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970940:_$DecisionCircleImpl _$$DecisionCircleImplFromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970941:    _$DecisionCircleImpl(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970947:                  DecisionCircleParticipant.fromJson(e as Map<String, dynamic>))
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970949:          const <DecisionCircleParticipant>[],
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970954:Map<String, dynamic> _$$DecisionCircleImplToJson(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:970955:        _$DecisionCircleImpl instance) =>
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974243:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974300:    String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974404:  String? get decisionCircleId => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974461:      String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974503:    Object? decisionCircleId = freezed,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974581:      decisionCircleId: freezed == decisionCircleId
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974582:          ? _value.decisionCircleId
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974583:          : decisionCircleId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974642:      String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974682:    Object? decisionCircleId = freezed,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974760:      decisionCircleId: freezed == decisionCircleId
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974761:          ? _value.decisionCircleId
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:974762:          : decisionCircleId // ignore: cast_nullable_to_non_nullable

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"decision_circles|decisionCircle\" -n --glob '"'!**/build/**'"' --glob '"'!**/.claude/**'"'" in C:\Alok\Business Projects\Almira-Project
2026-05-07T18:04:22.218997Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 386ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -File -Include *.dart,*.ts,*.rules,*.md | Where-Object { $_.FullName -notlike '"'*\\build\\*' -and "'$_.FullName -notlike '"'*\\.claude\\*' } | Select-String -Pattern 'decision_circles|decisionCircle' | Select-Object -First 120 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 36395ms:
C:\Alok\Business Projects\Almira-Project\.remember\project-map.md:72:| `joinDecisionCircle` | `join_decision_circle.ts` | HTTPS Callable — HMAC-gated DC membership |
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:277:    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:279:        .getBool(FeatureFlags.decisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:166:        _featureFlagInfo(strings.settingsDecisionCircle, true),
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:21:Bug: functions/src/join_decision_circle.ts:209,212 writes to .collection('decisionCircle')
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:22:(camelCase singular). All other code uses 'decision_circles' (snake_case plural, matches
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:27:2. Change line 209: .collection('decisionCircle') → .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:28:3. Change line 212: .collection('decisionCircle') → .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:30:5. Add test: "legacy phone collision merge writes to canonical decision_circles path"
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:32:   - Call joinDecisionCircle with no tokenPayload (legacy path)
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:33:   - Assert write lands at /shops/{shopId}/decision_circles/{uid}, NOT /decisionCircle/{uid}
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:36:   - Synthetic shop_1 legacy DC merge path writes ONLY to shops/shop_1/decision_circles
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:37:   - Cross-tenant denial: shop_2 operator cannot read shop_1's decision_circles
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P2-backend-ops-DC-fix-backup-paging.md:40:Commit A3: "fix(A3): resolve decision_circles path split-brain in join_decision_circle.ts"
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\P5-dpdp-consent-surface.md:6:   Also verify: git log --oneline -5 should show "fix(A3): resolve decision_circles path split-brain"
C:\Alok\Business Projects\Almira-Project\docs\prod-readiness-sessions\README.md:68:**P2 (A3+A9+A11):** A3 — 7 new tests including mock that records collection-name accesses + 3 rules contract tests asserting legacy `decisionCircle` ghost path is default-denied. A9 — used `v1.FirestoreAdminClient.exportDocuments()` (Codex confirmed 2026 idiomatic path; data-plane Firestore client has no exportDocuments method); quarterly drill cadence in DR runbook. A11 — per-token send loop (not multicast) for FCM; audit row at /system/breach_alerts/history/{auto}; auto kill-switch flip >10 violations mirrors kill_switch.ts exactly. Tests: 107/107 pass (+19 from 88 baseline).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:368:+4. **Decision Circle is a feature flag, NOT a schema foundation.** A `Project` works fully without any `DecisionCircle` document. The DC document type is deletable with no migration (ADR-009).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:542:+        DC["DecisionCircle"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:723:+  ├── decision_circles/{dcId}                    ← drift: function writes `decisionCircle/{uid}`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:970:+| 7 | `joinDecisionCircle` | `join_decision_circle.ts` | HTTPS `onCall` | n/a | none | `request.auth` + token.shopId match + role check |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:981:+**App Check is not enforced on either Callable** (`joinDecisionCircle`, `generateWaMeLink`) — `firebase.json` has no App Check directive and `enforceAppCheck: true` is absent from the `onCall` options. The comment in `firestore.rules:71–73` claims App Check is enforced "at the Firebase product level" — false. See §15.1.C.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:983:+**ADR-009 v1.0.3 specified HMAC-SHA256 7-day join tokens for `joinDecisionCircle`. NOT IMPLEMENTED.** Grep for `HMAC|sha256|joinToken` returns zero hits. The function instead trusts caller-uid-or-operator-role directly. See §15.1.A.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:988:+joinDecisionCircle(input: { sourceUid: string, destUid: string, shopId: string })
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:990:+  → effect: writes /shops/{shopId}/decisionCircle/{destUid}, audits to /system/decision_circle_joins/history
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1066:+        PUC->>App: Cloud Fn joinDecisionCircle(sourceUid, destUid, shopId)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1101:+    CApp->>CF: joinDecisionCircle({sourceUid, destUid, shopId})
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1102:+    CF->>FS: write /shops/{shopId}/decisionCircle/{destUid}
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1103:+    Note over CF,FS: Drift §15.2.B — function writes camelCase singular,<br/>rule expects snake_case plural decision_circles
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1543:+| **Elevation of privilege** DC join token forge | `joinDecisionCircle` | HMAC-SHA256 token verification (§15.1.A resolved) + caller-uid OR operator-role + App Check | No remaining gaps server-side; client wa.me-deep-link route is Phase 1 multi-tenant work |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1573:+Client-side `FirebaseAppCheck.activate(playIntegrity / deviceCheck)` in release; debug provider in debug. **Server-side enforcement on callables is now active** (resolved §15.1.C): both `joinDecisionCircle` and `generateWaMeLink` ship with `enforceAppCheck: true` in their onCall options — un-attested calls are rejected. Firestore + Storage App Check enforcement is configured in the Firebase Console (Project Settings → App Check), an ops step captured in `docs/runbook/staging-setup.md`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1637:+| ADR-009 | Decision Circle as feature-flagged optional doc | Accepted | DC document optional; `decisionCircleEnabled` flag; deletable with no migration |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1669:+| **B** | **Decision Circle path mismatch** — `firestore.rules:557` defines `decision_circles/{dcId}` (snake_case, plural); `join_decision_circle.ts:114-119` writes to `decisionCircle/{uid}` (camelCase, singular). Client SDK reads of `decisionCircle/...` hit the catch-all deny. | Pick one path; align rule + function + Dart repo. Recommend snake_case plural per existing collection-naming convention. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1685:+| **R** | **7 of 9 Cloud Functions have zero unit-test coverage.** Only `kill_switch.test.ts` and `trigger_marketing_rebuild.test.ts` exist. | Author tests for `sendUdhaarReminder`, `shopDeactivationSweep`, `phoneAuthQuotaMonitor`, `mediaCostMonitor`, `multiTenantAudit`, `joinDecisionCircle`, `generateWaMeLink`. Add Firebase emulator harness. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2111:+2. **Function layer:** Was a Callable invoked with a forged `shopId` input? Check function logs for the relevant call. The HMAC join token (drift §15.1.A) must be implemented to close this surface for `joinDecisionCircle`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2405:+The `joinDecisionCircle` and `generateWaMeLink` Cloud Functions both declare a Firebase Secret Manager dependency:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2430:+firebase deploy --only functions:joinDecisionCircle,functions:generateWaMeLink \
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2594:+    // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2632:@@ -32,6 +34,14 @@ interface JoinDecisionCircleRequest {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2646: export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2647:@@ -39,6 +49,15 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2663:@@ -64,12 +83,55 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2686:+      logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2720:@@ -78,17 +140,23 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2758:+// permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3997:// permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4273:+The `joinDecisionCircle` and `generateWaMeLink` Cloud Functions both declare a Firebase Secret Manager dependency:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4298:+firebase deploy --only functions:joinDecisionCircle,functions:generateWaMeLink \
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4446:+    // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4484:@@ -32,6 +34,14 @@ interface JoinDecisionCircleRequest {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4498: export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4499:@@ -39,6 +49,15 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4515:@@ -64,12 +83,55 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4538:+      logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4572:@@ -78,17 +140,23 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4610:+// permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5086:// joinDecisionCircle â€” Sprint 4, multi-device Decision Circle merge.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5117:interface JoinDecisionCircleRequest {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5131:export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5152:    const data = request.data as JoinDecisionCircleRequest;
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5188:      logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5250:    logger.info('joinDecisionCircle: starting merge', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5267:          .collection('decisionCircle')
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5270:          .collection('decisionCircle')
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5383:      logger.info('joinDecisionCircle: merge complete', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5396:      logger.error('joinDecisionCircle: transaction failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5589:      //   projects/, customers/, chatThreads/, customerMemory/, decisionCircles/
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5977:      // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5982:      match /decision_circles/{dcId} {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6909:    // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6938:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "joinDecisionCircle|generateWaMeLink|includeJoinLink|joinToken" -S' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6940:docs\runbook\staging-setup.md:147:The `joinDecisionCircle` and `generateWaMeLink` Cloud Functions both declare a Firebase Secret Manager dependency:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6941:docs\runbook\staging-setup.md:172:firebase deploy --only functions:joinDecisionCircle,functions:generateWaMeLink \
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6942:docs\runbook\multi_tenant_breach_response.md:95:2. **Function layer:** Was a Callable invoked with a forged `shopId` input? Check function logs for the relevant call. The HMAC join token (drift §15.1.A) must be implemented to close this surface for `joinDecisionCircle`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6943:docs\reviews\codex-20260428-1806.md:970:+| 7 | `joinDecisionCircle` | `join_decision_circle.ts` | HTTPS `onCall` | n/a | none | `request.auth` + token.shopId match + role check |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6945:docs\reviews\codex-20260428-1806.md:981:+**App Check is not enforced on either Callable** (`joinDecisionCircle`, `generateWaMeLink`) — `firebase.json` has no App Check directive and `enforceAppCheck: true` is absent from the `onCall` options. The comment in `firestore.rules:71–73` claims App Check is enforced "at the Firebase product level" — false. See §15.1.C.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6946:docs\reviews\codex-20260428-1806.md:983:+**ADR-009 v1.0.3 specified HMAC-SHA256 7-day join tokens for `joinDecisionCircle`. NOT IMPLEMENTED.** Grep for `HMAC|sha256|joinToken` returns zero hits. The function instead trusts caller-uid-or-operator-role directly. See §15.1.A.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6947:docs\reviews\codex-20260428-1806.md:988:+joinDecisionCircle(input: { sourceUid: string, destUid: string, shopId: string })
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6949:docs\reviews\codex-20260428-1806.md:1066:+        PUC->>App: Cloud Fn joinDecisionCircle(sourceUid, destUid, shopId)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6952:docs\reviews\codex-20260428-1806.md:1101:+    CApp->>CF: joinDecisionCircle({sourceUid, destUid, shopId})
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6953:docs\reviews\codex-20260428-1806.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6954:docs\reviews\codex-20260428-1806.md:1543:+| **Elevation of privilege** DC join token forge | `joinDecisionCircle` | HMAC-SHA256 token verification (§15.1.A resolved) + caller-uid OR operator-role + App Check | No remaining gaps server-side; client wa.me-deep-link route is Phase 1 multi-tenant work |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6955:docs\reviews\codex-20260428-1806.md:1573:+Client-side `FirebaseAppCheck.activate(playIntegrity / deviceCheck)` in release; debug provider in debug. **Server-side enforcement on callables is now active** (resolved §15.1.C): both `joinDecisionCircle` and `generateWaMeLink` ship with `enforceAppCheck: true` in their onCall options — un-attested calls are rejected. Firestore + Storage App Check enforcement is configured in the Firebase Console (Project Settings → App Check), an ops step captured in `docs/runbook/staging-setup.md`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6957:docs\reviews\codex-20260428-1806.md:1685:+| **R** | **7 of 9 Cloud Functions have zero unit-test coverage.** Only `kill_switch.test.ts` and `trigger_marketing_rebuild.test.ts` exist. | Author tests for `sendUdhaarReminder`, `shopDeactivationSweep`, `phoneAuthQuotaMonitor`, `mediaCostMonitor`, `multiTenantAudit`, `joinDecisionCircle`, `generateWaMeLink`. Add Firebase emulator harness. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6958:docs\reviews\codex-20260428-1806.md:2111:+2. **Function layer:** Was a Callable invoked with a forged `shopId` input? Check function logs for the relevant call. The HMAC join token (drift §15.1.A) must be implemented to close this surface for `joinDecisionCircle`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6959:docs\reviews\codex-20260428-1806.md:2405:+The `joinDecisionCircle` and `generateWaMeLink` Cloud Functions both declare a Firebase Secret Manager dependency:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6960:docs\reviews\codex-20260428-1806.md:2430:+firebase deploy --only functions:joinDecisionCircle,functions:generateWaMeLink \
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6965:docs\reviews\codex-20260428-1806.md:2594:+    // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6973:docs\reviews\codex-20260428-1806.md:2646: export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6974:docs\reviews\codex-20260428-1806.md:2647:@@ -39,6 +49,15 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6975:docs\reviews\codex-20260428-1806.md:2663:@@ -64,12 +83,55 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6980:docs\reviews\codex-20260428-1806.md:2686:+      logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6981:docs\reviews\codex-20260428-1806.md:2720:@@ -78,17 +140,23 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6982:docs\reviews\codex-20260428-1806.md:2758:+// permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6983:docs\reviews\codex-20260428-1806.md:3997:// permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6984:docs\reviews\codex-20260428-1806.md:4273:+The `joinDecisionCircle` and `generateWaMeLink` Cloud Functions both declare a Firebase Secret Manager dependency:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6985:docs\reviews\codex-20260428-1806.md:4298:+firebase deploy --only functions:joinDecisionCircle,functions:generateWaMeLink \
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6990:docs\reviews\codex-20260428-1806.md:4446:+    // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6998:docs\reviews\codex-20260428-1806.md:4498: export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6999:docs\reviews\codex-20260428-1806.md:4499:@@ -39,6 +49,15 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7000:docs\reviews\codex-20260428-1806.md:4515:@@ -64,12 +83,55 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7005:docs\reviews\codex-20260428-1806.md:4538:+      logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7006:docs\reviews\codex-20260428-1806.md:4572:@@ -78,17 +140,23 @@ export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7007:docs\reviews\codex-20260428-1806.md:4610:+// permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7008:docs\reviews\codex-20260428-1806.md:5086:// joinDecisionCircle â€” Sprint 4, multi-device Decision Circle merge.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7011:docs\reviews\codex-20260428-1806.md:5131:export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7016:docs\reviews\codex-20260428-1806.md:5188:      logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7017:docs\reviews\codex-20260428-1806.md:5250:    logger.info('joinDecisionCircle: starting merge', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7018:docs\reviews\codex-20260428-1806.md:5383:      logger.info('joinDecisionCircle: merge complete', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7019:docs\reviews\codex-20260428-1806.md:5396:      logger.error('joinDecisionCircle: transaction failed', {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7023:docs\reviews\codex-20260428-1806.md:6909:    // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7029:docs\reviews\codex-20260428-1806.md:6938:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "joinDecisionCircle|generateWaMeLink|includeJoinLink|joinToken" -S' in C:\Alok\Business Projects\Almira-Project
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7030:docs\architecture-source-of-truth.md:704:| 7 | `joinDecisionCircle` | `join_decision_circle.ts` | HTTPS `onCall` | n/a | none | `request.auth` + token.shopId match + role check |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7032:docs\architecture-source-of-truth.md:715:**App Check is not enforced on either Callable** (`joinDecisionCircle`, `generateWaMeLink`) — `firebase.json` has no App Check directive and `enforceAppCheck: true` is absent from the `onCall` options. The comment in `firestore.rules:71–73` claims App Check is enforced "at the Firebase product level" — false. See §15.1.C.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7033:docs\architecture-source-of-truth.md:717:**ADR-009 v1.0.3 specified HMAC-SHA256 7-day join tokens for `joinDecisionCircle`. NOT IMPLEMENTED.** Grep for `HMAC|sha256|joinToken` returns zero hits. The function instead trusts caller-uid-or-operator-role directly. See §15.1.A.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7034:docs\architecture-source-of-truth.md:722:joinDecisionCircle(input: { sourceUid: string, destUid: string, shopId: string })
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7036:docs\architecture-source-of-truth.md:800:        PUC->>App: Cloud Fn joinDecisionCircle(sourceUid, destUid, shopId)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:functions/src/join_decision_circle.ts | Select-Object -First 280' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
// =============================================================================
// joinDecisionCircle — Sprint 4, multi-device Decision Circle merge.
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
//   2. Reassign Project.customerUid from source → dest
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
   * Optional (§15.1.A / ADR-009 v1.0.3 + Codex P1-1 backwards-compat).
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
    // §15.1.C — server-side App Check enforcement. Rejects calls that
    // arrive without a valid App Check token; pairs with the client-side
    // FirebaseAppCheck.activate() in customer_app/shopkeeper_app main.dart.
    // Debug provider tokens are accepted in non-release builds.
    enforceAppCheck: true,
    // §15.1.A — HMAC join token verification. Wired via Firebase Secret
    // Manager: set with `firebase functions:secrets:set
    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  },
  async (request) => {
    // ── Auth check ──
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Authentication required.');
    }

    const data = request.data as JoinDecisionCircleRequest;

    // ── Input validation ──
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

    // Normalise joinToken — empty string counts as absent (Codex P1-1).
    const joinToken: string | undefined =
      typeof data.joinToken === 'string' && data.joinToken
        ? data.joinToken
        : undefined;

    // Hoisted so Phases 2 + 3 can scope queries to the token's projectId (Codex P1-2).
    let tokenPayload: JoinTokenPayload | undefined;

    if (joinToken) {
      // §15.1.A — Token-verified path. HMAC token verification + payload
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
      // Legacy fallback (Codex P1-1 backwards-compat) — joinToken absent.
      // HttpsCallableStateMigrationCaller calls without a token; this path
      // keeps mergers working until Sprint 5-6 when the flag flips on and
      // the client starts minting tokens. SEC001 + SEC002 guards still apply.
      logger.warn(
        'joinDecisionCircle: joinToken absent — falling back to legacy auth. ' +
          'Will require token when join_decision_circle_enabled flag ships in Sprint 5-6.',
        { callerUid, shopId, sourceUid, destUid },
      );
    }

    // SEC002: caller's shop claim must match the request shopId. Applies in
    // both token and legacy paths — ensures the caller's session is bound to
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
          'Caller must be sourceUid or an operator (legacy auth — joinToken absent).',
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

        // ── 1. Migrate Decision Circle membership ──
        // Token path (wa.me DC join): this is a PARTICIPANT ADD, not a full
        // account merger. sourceUid is NOT being deprecated — they are still a
        // valid customer with their own DC memberships and projects. Deleting
        // sourceMemberRef unconditionally would orphan other projects in the
        // same shop that weren't part of the shared link. Skip DC migration
        // entirely; the project + chatThread participant updates in Phases 2
        // and 3 are sufficient for the wa.me join use case.
        //
        // Legacy path (phone collision, no token): full account merge —
        // sourceUid is being deprecated. Move DC membership to destUid.
        if (!tokenPayload) {
          const sourceMemberRef = shopRef
            .collection('decisionCircle')
            .doc(sourceUid);
          const destMemberRef = shopRef
            .collection('decisionCircle')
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

      // ── 2. Reassign Project.customerUid ──
      // Token path (wa.me DC join): SKIP. The token path is a participant
      // add — sourceUid remains the customer of record for their project.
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

      // ── 3. Update ChatThread.participantUids ──
      // Codex P1-2: when a token is present, the thread to update is the one
      // whose threadId == tokenPayload.projectId. Since threadId == projectId
      // (architecture §6.1 — chatThread document ID == project document ID),
      // we fetch it directly by doc ID — no compound query, no index needed.
      // Legacy path (no token) still queries by participantUids array-contains.
      // updateThread helper — `replaceSource` controls whether sourceUid is

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/join_decision_circle.test.ts | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:
// =============================================================================
// join_decision_circle.test.ts â€” joinToken backwards-compat (Codex P1-1).
//
// Validates that joinDecisionCircle accepts calls without a joinToken via the
// legacy SEC001 caller-uid-or-role fallback path, while still enforcing the
// token-verified path when a token IS provided.
//
// Coverage:
//   1. Fallback path: sourceUid caller, no joinToken â†’ succeeds + warn logged
//   2. Fallback path: operator caller, no joinToken â†’ succeeds + warn logged
//   3. Fallback path: unauthorized caller (not sourceUid/operator), no joinToken
//      â†’ permission-denied
//   4. Token path: valid token + destUid caller â†’ succeeds, verify called, no warn
//   5. Token path: invalid token â†’ permission-denied
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// â”€â”€ Capture the onCall handler â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Must be declared before jest.mock() so the factory closure can reference it.
let capturedHandler: ((request: any) => Promise<any>) | null = null;

jest.mock('firebase-functions/v2/https', () => ({
  onCall: jest.fn((_config: unknown, handler: any) => {
    capturedHandler = handler;
    return handler;
  }),
  // Minimal HttpsError that carries .code so tests can match on it.
  HttpsError: class extends Error {
    code: string;
    constructor(code: string, message: string) {
      super(message);
      this.code = code;
    }
  },
}));

// â”€â”€ Mock verifyJoinToken â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Variables starting with 'mock' are hoisted alongside jest.mock() so the
// factory can reference them safely (Jest treats them specially).
const mockVerifyJoinToken = jest.fn();
jest.mock('../src/lib/hmac_join_token', () => ({
  verifyJoinToken: (...args: any[]) => mockVerifyJoinToken(...args),
}));

// â”€â”€ Mock logger â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const mockLoggerWarn = jest.fn();
const mockLoggerInfo = jest.fn();
const mockLoggerError = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    warn: mockLoggerWarn,
    info: mockLoggerInfo,
    error: mockLoggerError,
  },
}));

// â”€â”€ Mock firebase-admin â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// mockTxnGet uses sentinel properties to distinguish refs:
//   _isShopRef            â†’ the shop doc (must exist)
//   _isSourceMemberRef    â†’ existing source DC member doc (must exist for the
//                           legacy phone-collision path to actually write)
//   anything else         â†’ returns { exists: false }
const mockTxnGet = jest.fn(async (ref: any) => {
  if (ref && ref._isShopRef) return { exists: true, ref };
  if (ref && ref._isSourceMemberRef) {
    return {
      exists: true,
      ref,
      data: () => ({ uid: ref._memberUid, personas: [] }),
    };
  }
  return { exists: false, ref };
});
const mockTxnSet = jest.fn();
const mockTxnUpdate = jest.fn();
const mockTxnDelete = jest.fn();
const mockTxn = { get: mockTxnGet, set: mockTxnSet, update: mockTxnUpdate, delete: mockTxnDelete };

const mockAuditAdd = jest.fn(async () => ({}));

// Tracks every sub-collection name accessed on shopRef, in order. Used by the
// canonical-path contract test to assert the legacy phone-collision merge
// writes to `decision_circles` (snake_case plural â€” matches firestore.rules
// and customer app), NOT the legacy `decisionCircle` ghost collection.
const mockShopCollectionNames: string[] = [];

const mockShopRef: any = {
  _isShopRef: true,
  collection: (sub: string) => {
    mockShopCollectionNames.push(sub);
    // Accept both names so the same mock works against the buggy code (red)
    // and the fixed code (green). The contract test below asserts which
    // name was actually used.
    if (sub === 'decisionCircle' || sub === 'decision_circles') {
      // Mock doc ref used as the pre-fetched DC ref (keyed by projectId).
      const mockDcDocRef = { _isSourceMemberRef: true, _memberUid: SOURCE_UID, _collection: sub };
      return {
        doc: (uid: string) => {
          if (uid === SOURCE_UID) {
            return mockDcDocRef;
          }
          return { _memberRef: true, _collection: sub };
        },
        // Support the pre-transaction query: where('primaryCustomerUid', '==', sourceUid).get()
        // Returns a snapshot containing one mock DC doc owned by SOURCE_UID.
        where: (_field: string, _op: string, _val: string) => ({
          get: async () => ({
            docs: [{ ref: mockDcDocRef }],
          }),
        }),
      };
    }
    if (sub === 'projects' || sub === 'chatThreads') {
      // Support both the legacy where().get() path and the token path
      // doc(id).get() (Codex P1-2 â€” direct fetch avoids composite index).
      const emptySnap = { empty: true, docs: [], size: 0 };
      const q: any = { where: () => q, get: async () => emptySnap };
      return {
        where: () => q,
        // Return an existing thread that contains SOURCE_UID as a participant
        // so the token path can verify ownership + add DEST_UID.
        doc: (_id: string) => ({
          get: async () => ({
            exists: true,
            ref: { update: jest.fn() },
            data: () => ({ participantUids: ['uid_alice'] }),
          }),
          ref: {},
        }),
      };
    }
    return {};
  },
};

const mockBatchUpdate = jest.fn();
const mockBatchCommit = jest.fn(async () => ({}));
const mockBatch = { update: mockBatchUpdate, commit: mockBatchCommit };

const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'shops') return { doc: () => mockShopRef };
    if (name === 'system') {
      return {
        doc: () => ({ collection: () => ({ add: mockAuditAdd }) }),
      };
    }
    return {};
  },
  runTransaction: async (fn: any) => fn(mockTxn),
  batch: () => mockBatch,
}));
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
}));

// â”€â”€ Import the function under test AFTER mocks are registered â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
import '../src/join_decision_circle';

// â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

interface AuthOpts {
  uid: string;
  shopId: string;
  role?: string;
}

function makeRequest(auth: AuthOpts, data: Record<string, unknown>): any {
  return {
    auth: {
      uid: auth.uid,
      token: {
        shopId: auth.shopId,
        ...(auth.role ? { role: auth.role } : {}),
      },
    },
    data,
  };
}

const SHOP_ID = 'sunil-trading-company';
const SOURCE_UID = 'uid_alice';
const DEST_UID = 'uid_bob';

// â”€â”€ Tests â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

beforeEach(() => {
  jest.clearAllMocks();
  mockShopCollectionNames.length = 0;
});

describe('joinDecisionCircle â€” joinToken backwards-compat (Codex P1-1)', () => {
  describe('fallback path (no joinToken)', () => {
    test('sourceUid caller without joinToken succeeds and logs a warning', async () => {
      expect(capturedHandler).not.toBeNull();

      const result = await capturedHandler!(
        makeRequest(
          { uid: SOURCE_UID, shopId: SHOP_ID },
          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
        ),
      );

      expect(result).toEqual({ success: true });
      expect(mockLoggerWarn).toHaveBeenCalledWith(
        expect.stringContaining('joinToken absent'),
        expect.objectContaining({ callerUid: SOURCE_UID, shopId: SHOP_ID }),
      );
      expect(mockVerifyJoinToken).not.toHaveBeenCalled();
    });

    test('operator caller without joinToken succeeds', async () => {
      const result = await capturedHandler!(
        makeRequest(
          { uid: 'uid_bhaiya', shopId: SHOP_ID, role: 'bhaiya' },
          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
        ),
      );

      expect(result).toEqual({ success: true });
      expect(mockLoggerWarn).toHaveBeenCalledWith(
        expect.stringContaining('joinToken absent'),
        expect.any(Object),
      );
    });

    test('unauthorized caller without joinToken is rejected with permission-denied', async () => {
      await expect(
        capturedHandler!(
          makeRequest(
            { uid: 'uid_attacker', shopId: SHOP_ID },
            { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
          ),
        ),
      ).rejects.toMatchObject({ code: 'permission-denied' });
    });
  });

  describe('token path (joinToken provided)', () => {
    test('valid token with destUid caller succeeds without a fallback warning', async () => {
      mockVerifyJoinToken.mockReturnValue({
        ok: true,
        payload: {
          shopId: SHOP_ID,
          projectId: 'p_001',
          originalCustomerUid: SOURCE_UID,
          expiresAt: Date.now() + 999_999,
        },
      });

      const result = await capturedHandler!(
        makeRequest(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/join_decision_circle.test.ts | Select-Object -Skip 260 -First 240' in C:\Alok\Business Projects\Almira-Project
 succeeded in 416ms:
          { uid: DEST_UID, shopId: SHOP_ID },
          {
            sourceUid: SOURCE_UID,
            destUid: DEST_UID,
            shopId: SHOP_ID,
            joinToken: 'valid.token',
          },
        ),
      );

      expect(result).toEqual({ success: true });
      expect(mockVerifyJoinToken).toHaveBeenCalledWith('valid.token');
      expect(mockLoggerWarn).not.toHaveBeenCalled();
    });

    test('invalid token is rejected with permission-denied', async () => {
      mockVerifyJoinToken.mockReturnValue({ ok: false, error: 'bad_signature' });

      await expect(
        capturedHandler!(
          makeRequest(
            { uid: DEST_UID, shopId: SHOP_ID },
            {
              sourceUid: SOURCE_UID,
              destUid: DEST_UID,
              shopId: SHOP_ID,
              joinToken: 'forged.token',
            },
          ),
        ),
      ).rejects.toMatchObject({ code: 'permission-denied' });
    });
  });

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  // A3 (drift Â§15.1.X / split-brain fix) â€” canonical-path contract
  //
  // Background: firestore.rules:920 matches `/decision_circles/{dcId}`
  // (snake_case plural). draft_controller.dart, persona_toggle.dart, and the
  // cross_tenant_integrity rules harness all use `decision_circles`. The
  // legacy phone-collision merge path in this CF previously wrote to
  // `decisionCircle` (camelCase singular) â€” a ghost collection that no rule
  // protects and no client reads.
  //
  // This test pins the canonical path. If anyone reverts to `decisionCircle`,
  // it fails immediately.
  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  describe('A3 â€” decision_circles canonical-path contract', () => {
    test('legacy phone collision merge writes to /shops/{shopId}/decision_circles, not /decisionCircle', async () => {
      await capturedHandler!(
        makeRequest(
          { uid: SOURCE_UID, shopId: SHOP_ID },
          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
        ),
      );

      // Legacy path executes the DC migration block â€” must touch the
      // canonical collection name.
      expect(mockShopCollectionNames).toContain('decision_circles');
      // Defense-in-depth: legacy ghost collection must never be referenced.
      expect(mockShopCollectionNames).not.toContain('decisionCircle');

      // The migration now uses txn.update (not txn.set/delete) â€” it patches
      // primaryCustomerUid on the existing projectId-keyed DC doc rather than
      // moving to a uid-keyed dest doc and deleting the source.
      expect(mockTxnUpdate).toHaveBeenCalled();
      const updateCall = mockTxnUpdate.mock.calls[0];
      const updatedRef = updateCall[0];
      expect(updatedRef._collection).toBe('decision_circles');
      const updatePayload = updateCall[1];
      expect(updatePayload.primaryCustomerUid).toBe(DEST_UID);
    });

    test('token path (wa.me join) does not touch the DC collection at all', async () => {
      mockVerifyJoinToken.mockReturnValue({
        ok: true,
        payload: {
          shopId: SHOP_ID,
          projectId: 'p_001',
          originalCustomerUid: SOURCE_UID,
          expiresAt: Date.now() + 999_999,
        },
      });

      await capturedHandler!(
        makeRequest(
          { uid: DEST_UID, shopId: SHOP_ID },
          {
            sourceUid: SOURCE_UID,
            destUid: DEST_UID,
            shopId: SHOP_ID,
            joinToken: 'valid.token',
          },
        ),
      );

      // Token path is a participant add, not a merge â€” no DC doc rewrite.
      expect(mockShopCollectionNames).not.toContain('decision_circles');
      expect(mockShopCollectionNames).not.toContain('decisionCircle');
      expect(mockTxnUpdate).not.toHaveBeenCalled();
      expect(mockTxnSet).not.toHaveBeenCalled();
      expect(mockTxnDelete).not.toHaveBeenCalled();
    });
  });
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/decision_circle.dart -ErrorAction SilentlyContinue; Get-Content apps/customer_app/lib/features/project/draft_controller.dart | Select-Object -Skip 250 -First 80; Get-Content apps/customer_app/lib/features/pariwar/persona_toggle.dart | Select-Object -First 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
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
    );
    await repo.applyCustomerDraftLineItemPatch(projectId, items);

    final current = state.valueOrNull;
    if (current != null && current.project != null) {
      state = AsyncData(current.copyWith(lineItems: items));
    }
  }

  /// C3.2 AC #5: delete the Project document when the last line item is
// =============================================================================
// PersonaToggle â€” P2.2 Guest Mode persona toggle.
//
// AC #1: persistent button bottom-right, labeled with current persona
// AC #2: tapping opens sheet with persona options
// AC #3: selecting a persona changes the UI tier
// AC #4: current persona displayed in top bar
// AC #5: stored in SharedPreferences, survives restarts
// AC #6: updates DecisionCircle.currentActivePersona in Firestore
// AC #7: hidden when guestModeEnabled is false
// Edge #2: "Someone else" allows custom label (max 20 chars)
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persona options â€” domain-grounded per P2.2 AC #2.
enum Persona {
  me('à¤®à¥ˆà¤‚'),
  mummyJi('à¤®à¤®à¥à¤®à¥€ à¤œà¥€'),
  papaJi('à¤ªà¤¾à¤ªà¤¾ à¤œà¥€'),
  bhabhi('à¤­à¤¾à¤­à¥€'),
  dadi('à¤¦à¤¾à¤¦à¥€'),
  chachaJi('à¤šà¤¾à¤šà¤¾ à¤œà¥€'),
  other('à¤•à¥‹à¤ˆ à¤”à¤°');

  const Persona(this.label);
  final String label;

  /// Whether this persona triggers the elder UI tier (P2.3).
  bool get isElder => switch (this) {
        Persona.me => false,
        Persona.mummyJi => true,
        Persona.papaJi => true,
        Persona.bhabhi => false,
        Persona.dadi => true,
        Persona.chachaJi => true,
        Persona.other => false,
      };
}

/// Current persona state â€” stored in SharedPreferences.
class PersonaState {
  const PersonaState({
    required this.persona,
    this.customLabel,
  });

  final Persona persona;
  final String? customLabel;

  String get displayLabel => persona == Persona.other && customLabel != null
      ? customLabel!
      : persona.label;

  bool get isElder => persona.isElder;
}

/// Provider for the current persona. Reads from SharedPreferences on init.
final personaProvider =
    StateNotifierProvider<PersonaNotifier, PersonaState>((ref) {
  return PersonaNotifier();
});

class PersonaNotifier extends StateNotifier<PersonaState> {
  PersonaNotifier() : super(const PersonaState(persona: Persona.me)) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt('persona_index') ?? 0;
    final customLabel = prefs.getString('persona_custom_label');
    if (index >= 0 && index < Persona.values.length) {
      state = PersonaState(
        persona: Persona.values[index],
        customLabel: customLabel,
      );
    }
  }

  // F001 fix: write persona to Firestore (P2.2 AC #6) in addition to
  // SharedPreferences, so the shopkeeper can see who is actively browsing.
  Future<void> setPersona(Persona persona, {String? customLabel}) async {
    state = PersonaState(persona: persona, customLabel: customLabel);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('persona_index', persona.index);
    if (customLabel != null) {
      await prefs.setString('persona_custom_label', customLabel);
    } else {
      await prefs.remove('persona_custom_label');
    }

    // Write to Firestore for shopkeeper visibility.
    try {
      final shopId = prefs.getString('current_shop_id');
      final uid = prefs.getString('current_user_uid');
      if (shopId != null && uid != null) {
        await FirebaseFirestore.instance
            .collection('shops')
            .doc(shopId)
            .collection('decision_circles')
            .doc(uid)
            .set(<String, dynamic>{
          'currentActivePersona': persona.name,
          'personaDisplayLabel': customLabel ?? persona.label,
          'isElderTier': persona.isElder,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (_) {
      // Firestore write is best-effort â€” don't block the local persona change.
    }
  }
}

/// P2.2 AC #1: floating persona toggle button.
/// Place this in a Stack at the bottom-right of every customer screen.
class PersonaToggleButton extends ConsumerWidget {
  const PersonaToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // AC #7: hidden when guestModeEnabled is false.
    final guestModeEnabled =
        FirebaseRemoteConfig.instance.getBool('guest_mode_enabled');
    if (!guestModeEnabled) return const SizedBox.shrink();

    final personaState = ref.watch(personaProvider);

    // F002 fix: removed hardcoded Positioned â€” parent screen controls placement.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showPersonaSheet(context, ref),
        borderRadius: BorderRadius.circular(YugmaRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: YugmaSpacing.s3,
            vertical: YugmaSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: YugmaColors.surface,
            borderRadius: BorderRadius.circular(YugmaRadius.lg),
            boxShadow: YugmaShadows.card,
            border: Border.all(
              color: personaState.isElder
                  ? YugmaColors.accent
                  : YugmaColors.divider,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/seed_prod_catalog.ts | Select-Object -First 360' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
// =============================================================================
// seed_prod_catalog.ts
//
// Copies catalog collections from a source Firebase project (dev/staging) to
// a destination project (staging/prod) for a specific shopId. Used to bring
// production up to a populated catalog state before pilot launch (A6 gate).
//
// Collections copied (catalog-only â€” never PII collections):
//   - inventory          (SKU records)
//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
//   - theme              (per-shop branding doc)
//   - voiceNotes         (METADATA only â€” storagePath/durationMs; no audio)
//   - golden_hour_photos (METADATA only â€” cloudinaryPublicId; no binary)
//
// SAFETY GATES:
//   1. Defaults to DRY-RUN. Without --commit, writes go to /sandbox/{shopId}/
//      not /shops/{shopId}/. Inspect the sandbox doc tree before promoting.
//   2. PII scrubbing: any source doc with customerPhone/customerName/
//      customerUid (non-system) or any field whose name matches /phone|email/
//      or /uid/ with a non-system-shaped value is SKIPPED entirely (not
//      surgically scrubbed â€” fail loud, not soft).
//   3. On --commit, a synchronous audit row is written to
//      /system/catalog_seed_log/runs/{seedId}. Read rules already cover
//      /system/{docId}/{subcollection=**} (firestore.rules SEC006).
//   4. Doc IDs are preserved; createdAt/updatedAt-class timestamps are
//      reset to FieldValue.serverTimestamp() on the destination so timing
//      reflects when prod actually received the row.
//
// Auth:
//   - GOOGLE_APPLICATION_CREDENTIALS_SRC  : path to source-project SA JSON
//   - GOOGLE_APPLICATION_CREDENTIALS_DEST : path to dest-project SA JSON
//
//   Two service-account keys are required (one per Firebase project) â€” a
//   single SA cannot read dev and write prod unless granted IAM in both
//   projects, which we deliberately do NOT do (blast-radius isolation per
//   SAD Â§1 Truth #1).
//
// Project ID resolution from --src-env / --dest-env:
//   dev      â†’ yugma-dukaan-dev
//   staging  â†’ yugma-dukaan-staging
//   prod     â†’ yugma-dukaan-prod
//
// Usage (dry-run, default):
//   GOOGLE_APPLICATION_CREDENTIALS_SRC=/tmp/sa-dev.json \
//   GOOGLE_APPLICATION_CREDENTIALS_DEST=/tmp/sa-prod.json \
//   npm run seed-prod-catalog -- \
//     --src-env dev --dest-env prod --shop-id sunil-trading-company
//
// Usage (commit â€” only via .github/workflows/seed-prod-catalog.yml):
//   ... npm run seed-prod-catalog -- ... --commit
// =============================================================================

import { App, cert, initializeApp as initializeAdminApp } from 'firebase-admin/app';
import { FieldValue, Firestore, Timestamp, getFirestore } from 'firebase-admin/firestore';

// -----------------------------------------------------------------------------
// CLI args
// -----------------------------------------------------------------------------

type SrcEnv = 'dev' | 'staging';
type DestEnv = 'prod' | 'staging';

interface Args {
  srcEnv: SrcEnv;
  destEnv: DestEnv;
  shopId: string;
  commit: boolean;
}

function parseArgs(argv: readonly string[]): Args {
  let srcEnv: string | undefined;
  let destEnv: string | undefined;
  let shopId: string | undefined;
  let commit = false;

  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    const next = argv[i + 1];
    switch (a) {
      case '--src-env':
        srcEnv = next;
        i++;
        break;
      case '--dest-env':
        destEnv = next;
        i++;
        break;
      case '--shop-id':
        shopId = next;
        i++;
        break;
      case '--dry-run':
        commit = false;
        break;
      case '--commit':
        commit = true;
        break;
      default:
        if (a.startsWith('--')) {
          throw new Error(`Unknown argument: ${a}`);
        }
    }
  }

  if (srcEnv !== 'dev' && srcEnv !== 'staging') {
    throw new Error(`--src-env must be 'dev' or 'staging' (got: ${srcEnv ?? '<missing>'})`);
  }
  if (destEnv !== 'prod' && destEnv !== 'staging') {
    throw new Error(`--dest-env must be 'prod' or 'staging' (got: ${destEnv ?? '<missing>'})`);
  }
  if (!shopId) {
    throw new Error('--shop-id is required');
  }
  return { srcEnv, destEnv, shopId, commit };
}

function projectIdFor(env: SrcEnv | DestEnv): string {
  switch (env) {
    case 'dev':
      return 'yugma-dukaan-dev';
    case 'staging':
      return 'yugma-dukaan-staging';
    case 'prod':
      return 'yugma-dukaan-prod';
  }
}

// -----------------------------------------------------------------------------
// PII filter â€” fail-loud skip; do NOT surgically scrub
// -----------------------------------------------------------------------------

const FORBIDDEN_FIELD_NAMES = new Set([
  'customerPhone',
  'customerName',
  'customerUid',
  'customerEmail',
  'customerId',
]);

// System-prefixed values we treat as non-PII (synthetic seed artifacts, SKU
// IDs, operator UIDs, message/thread IDs, etc.)
const SYSTEM_VALUE_PREFIXES = [
  'op-shop-',
  'system_',
  'sku-',
  'gh-',
  'thread-',
  'msg-',
  'vn-',
  'cust-1',
  'cust-0',
  'proj-',
  'li-',
  'fb-seed-',
  'mem-',
  'shop_',
  'udh-',
];

const SYSTEM_EMAIL_DOMAIN_SUFFIXES = [
  '@yugma-dukaan-test.local',
  '@yugma-dukaan-dev.local',
  '@yugmalabs.ai',
];

function isSystemValue(v: string): boolean {
  if (!v || v === '') return true;
  if (SYSTEM_EMAIL_DOMAIN_SUFFIXES.some((s) => v.endsWith(s))) return true;
  if (SYSTEM_VALUE_PREFIXES.some((p) => v.startsWith(p))) return true;
  return false;
}

interface SkipDecision {
  skip: boolean;
  reason: string;
}

// Fields that reference voice-note documents excluded from seeding.
// When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
// docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
// references would dangle. Strip them from copied docs instead of skipping.
const VOICE_NOTE_REF_FIELDS = new Set([
  'voiceNoteIds',
  'greetingVoiceNoteId',
  'greetingVoiceNote',
]);

function checkValueForPii(k: string, v: unknown, path: string): SkipDecision {
  // Recurse into nested maps.
  if (v !== null && typeof v === 'object' && !Array.isArray(v)) {
    for (const [nk, nv] of Object.entries(v as Record<string, unknown>)) {
      const result = checkValueForPii(nk, nv, `${path}.${nk}`);
      if (result.skip) return result;
    }
    return { skip: false, reason: '' };
  }
  // Recurse into arrays.
  if (Array.isArray(v)) {
    for (let i = 0; i < v.length; i++) {
      const result = checkValueForPii(`${k}[${i}]`, v[i], `${path}[${i}]`);
      if (result.skip) return result;
    }
    return { skip: false, reason: '' };
  }

  // Check forbidden key names â€” catches numeric PII (stored as number) too.
  if (FORBIDDEN_FIELD_NAMES.has(k)) {
    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
    return { skip: true, reason: `forbidden field '${path}' carries non-system value` };
  }

  const keyLower = k.toLowerCase();

  // Phone key check BEFORE the string-only guard â€” catches numeric phone values
  // (e.g. phoneNumber: 9876543210) and formatted strings ('+91 98765 43210').
  if (/phone/.test(keyLower)) {
    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
    if (typeof v === 'number') {
      return { skip: true, reason: `numeric phone value in field '${path}'` };
    }
    if (typeof v === 'string') {
      // Strip formatting chars (spaces, dashes, dots, parens) then test digit run.
      const digits = v.replace(/[\s\-\.\(\)]/g, '');
      if (/^\+?\d{6,}$/.test(digits)) {
        return { skip: true, reason: `phone-shaped value in field '${path}'` };
      }
    }
  }

  if (typeof v !== 'string') return { skip: false, reason: '' };

  if (/email/.test(keyLower)) {
    if (isSystemValue(v)) return { skip: false, reason: '' };
    if (v.includes('@')) {
      return { skip: true, reason: `email-shaped value in field '${path}'` };
    }
  }

  // 'uid' substring check â€” but exclude catalog/SKU field names that contain
  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
  // The regex 'uid' matches 'sk*uid*' because lowercase('skuId') = 'skuid'.
  const SAFE_UID_LOOKING_FIELDS = new Set([
    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
  ]);
  if (/uid/.test(keyLower) && k !== 'shopId' && !SAFE_UID_LOOKING_FIELDS.has(k)) {
    if (isSystemValue(v)) return { skip: false, reason: '' };
    if (v.length >= 20) {
      return { skip: true, reason: `firebase-auth-shaped uid in field '${path}'` };
    }
  }

  return { skip: false, reason: '' };
}

function shouldSkipDoc(data: Record<string, unknown>): SkipDecision {
  for (const [k, v] of Object.entries(data)) {
    const result = checkValueForPii(k, v, k);
    if (result.skip) return result;
  }
  return { skip: false, reason: '' };
}

// Strip voice-note reference fields from a doc before writing to prod.
// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
function stripVoiceNoteRefs(data: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data)) {
    if (!VOICE_NOTE_REF_FIELDS.has(k)) out[k] = v;
  }
  return out;
}

// -----------------------------------------------------------------------------
// Timestamp normalization â€” destination tracks when *prod* received the row.
// -----------------------------------------------------------------------------

const TIMESTAMP_FIELDS_TO_NORMALIZE = new Set([
  'createdAt',
  'updatedAt',
  'lastMessageAt',
  'capturedAt',
  'acknowledgedAt',
  'committedAt',
  'paidAt',
]);

function normalizeTimestamps(data: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data)) {
    if (TIMESTAMP_FIELDS_TO_NORMALIZE.has(k)) {
      out[k] = FieldValue.serverTimestamp();
    } else if (v instanceof Timestamp) {
      out[k] = FieldValue.serverTimestamp();
    } else {
      out[k] = v;
    }
  }
  return out;
}

// -----------------------------------------------------------------------------
// Catalog collections (deliberately a closed list â€” adding a collection here
// is a deliberate change that should be code-reviewed against the PII filter).
// -----------------------------------------------------------------------------

// voiceNotes excluded: docs carry attachmentType 'project'|'customer',
// attachmentRefId, and optional transcripts â€” not catalog-safe for prod seeding.
const CATALOG_COLLECTIONS: readonly string[] = [
  'inventory',
  'curatedShortlists',
  'theme',
  'golden_hour_photos',
];

// -----------------------------------------------------------------------------
// Main
// -----------------------------------------------------------------------------

interface SeedSummary {
  totalSeeded: number;
  totalSkipped: number;
  perCollection: Record<string, { seeded: number; skipped: number }>;
}

async function copyCollection(
  srcDb: Firestore,
  destDb: Firestore,
  shopId: string,
  collectionName: string,
  destBasePath: string,
): Promise<{ seeded: number; skipped: number }> {
  const srcSnap = await srcDb
    .collection('shops')
    .doc(shopId)
    .collection(collectionName)
    .get();

  console.log(`[${collectionName}] source has ${srcSnap.size} doc(s)`);

  let seeded = 0;
  let skipped = 0;
  // Firestore batch limit is 500 writes â€” chunk if needed.
  let batch = destDb.batch();
  let pendingInBatch = 0;
  const BATCH_LIMIT = 400;

  for (const doc of srcSnap.docs) {
    const data = doc.data();
    const decision = shouldSkipDoc(data);
    if (decision.skip) {
      console.log(`  [SKIP] ${collectionName}/${doc.id} â€” ${decision.reason}`);
      skipped++;
      continue;
    }
    // Strip voice-note reference fields before normalizing â€” the referenced
    // /voiceNotes docs are not seeded, so copying their IDs would produce
    // dangling references that break catalog/landing voice-note lookups.
    const stripped = stripVoiceNoteRefs(data);
    const normalized = normalizeTimestamps(stripped);
    // destBasePath is either /sandbox/{shopId} or /shops/{shopId}.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/seed_prod_catalog.ts | Select-Object -Skip 360 -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 423ms:
    const destRef = destDb
      .doc(destBasePath)
      .collection(collectionName)
      .doc(doc.id);
    batch.set(destRef, normalized);
    seeded++;
    pendingInBatch++;
    if (pendingInBatch >= BATCH_LIMIT) {
      await batch.commit();
      batch = destDb.batch();
      pendingInBatch = 0;
    }
  }

  if (pendingInBatch > 0) {
    await batch.commit();
  }
  console.log(`[${collectionName}] seeded=${seeded} skipped=${skipped}`);
  return { seeded, skipped };
}

async function main(): Promise<void> {
  const args = parseArgs(process.argv.slice(2));

  console.log('[seed-prod-catalog] Configuration:');
  console.log(`  src-env  : ${args.srcEnv} (${projectIdFor(args.srcEnv)})`);
  console.log(`  dest-env : ${args.destEnv} (${projectIdFor(args.destEnv)})`);
  console.log(`  shop-id  : ${args.shopId}`);
  console.log(`  mode     : ${args.commit ? 'COMMIT (writes /shops/)' : 'DRY-RUN (writes /sandbox/)'}`);
  console.log('');

  if (args.commit && args.destEnv === 'prod' && process.env.YUGMA_ALLOW_PROD_COMMIT !== '1') {
    // Belt-and-braces: require an explicit env-var ack on top of --commit when
    // dest is prod. The workflow sets YUGMA_ALLOW_PROD_COMMIT=1; locally it
    // forces a deliberate two-flag ack.
    throw new Error(
      'Refusing to commit to prod without YUGMA_ALLOW_PROD_COMMIT=1. ' +
        'This script is intended to be invoked via .github/workflows/seed-prod-catalog.yml.',
    );
  }

  const srcCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_SRC;
  const destCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_DEST;
  if (!srcCredPath) {
    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_SRC env var is required (path to source SA JSON)');
  }
  if (!destCredPath) {
    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_DEST env var is required (path to dest SA JSON)');
  }

  const srcApp: App = initializeAdminApp(
    {
      credential: cert(srcCredPath),
      projectId: projectIdFor(args.srcEnv),
    },
    'src',
  );
  const destApp: App = initializeAdminApp(
    {
      credential: cert(destCredPath),
      projectId: projectIdFor(args.destEnv),
    },
    'dest',
  );

  const srcDb: Firestore = getFirestore(srcApp);
  const destDb: Firestore = getFirestore(destApp);

  const destBasePath = args.commit
    ? `shops/${args.shopId}`
    : `sandbox/${args.shopId}`;
  console.log(`[seed-prod-catalog] destination base path: /${destBasePath}`);
  console.log('');

  const summary: SeedSummary = {
    totalSeeded: 0,
    totalSkipped: 0,
    perCollection: {},
  };

  for (const coll of CATALOG_COLLECTIONS) {
    const result = await copyCollection(srcDb, destDb, args.shopId, coll, destBasePath);
    summary.perCollection[coll] = result;
    summary.totalSeeded += result.seeded;
    summary.totalSkipped += result.skipped;
  }

  console.log('');
  console.log('[seed-prod-catalog] Summary:');
  for (const [coll, counts] of Object.entries(summary.perCollection)) {
    console.log(`  ${coll}: seeded=${counts.seeded} skipped=${counts.skipped}`);
  }
  console.log(`  TOTAL: seeded=${summary.totalSeeded} skipped=${summary.totalSkipped}`);
  console.log('');

  // Guard: refuse to write an audit row if nothing was actually seeded.
  // A zero-doc result most likely means the source shop ID is wrong or the
  // source catalog is empty â€” fail loudly before the commit step so the
  // workflow surface is red, not a silent green no-op.
  if (args.commit && summary.totalSeeded === 0) {
    throw new Error(
      `[seed-prod-catalog] ABORT: 0 docs seeded from source shop '${args.shopId}' ` +
        `on ${args.srcEnv}. Source catalog may be empty or the shop ID may be ` +
        `incorrect. Run in dry-run mode first to verify the source data exists.`,
    );
  }

  if (args.commit) {
    const seedId = `${Date.now()}_${args.shopId}`;
    await destDb
      .collection('system')
      .doc('catalog_seed_log')
      .collection('runs')
      .doc(seedId)
      .set({
        seedId,
        shopId: args.shopId,
        srcEnv: args.srcEnv,
        destEnv: args.destEnv,
        srcProjectId: projectIdFor(args.srcEnv),
        destProjectId: projectIdFor(args.destEnv),
        docsSeeded: summary.totalSeeded,
        docsSkipped: summary.totalSkipped,
        perCollection: summary.perCollection,
        seededByUid: 'system_catalog_seeder',
        seededAt: FieldValue.serverTimestamp(),
      });
    console.log(`[seed-prod-catalog] audit log: /system/catalog_seed_log/runs/${seedId}`);
  } else {
    console.log('[seed-prod-catalog] (dry-run â€” no audit log written; inspect /sandbox/ tree)');
  }

  console.log('[seed-prod-catalog] DONE');
}

main().catch((err: unknown) => {
  console.error('[seed-prod-catalog] FAILED:', err);
  process.exit(1);
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/node_modules/firebase-admin/lib/app/credential-factory.d.ts -Pattern "cert" -Context 0,10' in C:\Alok\Business Projects\Almira-Project
 succeeded in 429ms:

> tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:64: *   credential: cert(serviceAccount),
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:65: *   databaseURL: 
"https://<DATABASE_NAME>.firebaseio.com"
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:66: * });
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:67: * ```
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:68: *
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:69: * @example
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:70: * ```javascript
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:71: * // Providing a service account object inline
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:72: * initializeApp({
> tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:73: *   credential: cert({
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:74: *     projectId: "<PROJECT_ID>",
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:75: *     clientEmail: 
"foo@<PROJECT_ID>.iam.gserviceaccount.com",
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:76: *     privateKey: "-----BEGIN PRIVATE 
KEY-----<KEY>-----END PRIVATE KEY-----\n"
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:77: *   }),
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:78: *   databaseURL: 
"https://<DATABASE_NAME>.firebaseio.com"
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:79: * });
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:80: * ```
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:81: *
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:82: * @param serviceAccountPathOrObject - The path 
to a service
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:83: *   account key JSON file or an object 
representing a service account key.
> tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:90:export declare function 
cert(serviceAccountPathOrObject: string | ServiceAccount, httpAgent?: Agent): Credential;
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:91:/**
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:92: * Returns a credential created from the 
provided refresh token that grants
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:93: * admin access to Firebase services. This 
credential can be used in the call
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:94: * to {@link firebase-admin.app#initializeApp}.
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:95: *
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:96: * See
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:97: * {@link 
https://firebase.google.com/docs/admin/setup#initialize_the_sdk | Initialize the SDK}
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:98: * for more details.
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:99: *
  tools\node_modules\firebase-admin\lib\app\credential-factory.d.ts:100: * @example



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "defineSecret|GITHUB_PAT|JOIN_TOKEN_HMAC_SECRET" functions/src functions/test -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 385ms:
functions/src\trigger_marketing_rebuild.ts:18://   #3: GitHub PAT rotation → update via `firebase functions:secrets:set GITHUB_PAT`
functions/src\trigger_marketing_rebuild.ts:20:// Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
functions/src\trigger_marketing_rebuild.ts:29:import { defineSecret, defineString } from 'firebase-functions/params';
functions/src\trigger_marketing_rebuild.ts:34:const githubPat = defineSecret('GITHUB_PAT');
functions/src\trigger_marketing_rebuild.ts:151:        'GITHUB_PAT secret is empty — cannot trigger workflow_dispatch. ' +
functions/src\trigger_marketing_rebuild.ts:152:          'Run: firebase functions:secrets:set GITHUB_PAT',
functions/test\hmac_join_token.test.ts:36:      delete process.env.JOIN_TOKEN_HMAC_SECRET;
functions/test\hmac_join_token.test.ts:38:      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
functions/test\hmac_join_token.test.ts:193:    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
functions/test\hmac_join_token.test.ts:204:    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
functions/test\trigger_marketing_rebuild.test.ts:11://   4. Empty GITHUB_PAT logs error and returns
functions/test\trigger_marketing_rebuild.test.ts:85:// ---- Mock defineSecret ----
functions/test\trigger_marketing_rebuild.test.ts:90:  defineSecret: jest.fn((_name: string) => ({
functions/test\trigger_marketing_rebuild.test.ts:230:  // 4. Empty GITHUB_PAT
functions/test\trigger_marketing_rebuild.test.ts:240:      expect.stringContaining('GITHUB_PAT secret is empty'),
functions/src\join_decision_circle.ts:59:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
functions/src\join_decision_circle.ts:60:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\generate_wa_me_link.ts:57:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
functions/src\generate_wa_me_link.ts:58:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\lib\hmac_join_token.ts:7:// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
functions/src\lib\hmac_join_token.ts:40: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
functions/src\lib\hmac_join_token.ts:44:  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
functions/src\lib\hmac_join_token.ts:51:      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
functions/src\lib\hmac_join_token.ts:52:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
functions/src\provision_new_shop.ts:45:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/deploy-production.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 366ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:.github/workflows/deploy-production.yml | Select-String -Pattern "Deploy marketing" -Context 0,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:

>       - name: Deploy marketing hosting target
          if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
          run: firebase deploy --only hosting:marketing --project production



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- .gitignore tools/generate_devanagari_subset.sh tools/generate_latin_subset.sh tools/download_full_fonts.sh' in C:\Alok\Business Projects\Almira-Project
 succeeded in 382ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class YugmaFonts|YugmaFonts" packages/lib_core/lib -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 391ms:
packages/lib_core/lib\src\components\voice_note_player.dart:128:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:321:        fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\theme\tokens.dart:145:class YugmaFonts {
packages/lib_core/lib\src\theme\tokens.dart:146:  YugmaFonts._();
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:302:              fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:314:              fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\chat\price_proposal_bubble.dart:20://   - Font refs via YugmaFonts (binding rule #5)
packages/lib_core/lib\src\components\chat\chat_bubble.dart:18://   - Font refs via YugmaFonts (rule #5)
packages/lib_core/lib\src\components\chat\chat_bubble.dart:317:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:259:            fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:352:                                  fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1209:                          fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1221:                          fontFamily: YugmaFonts.mono,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1235:                      fontFamily: YugmaFonts.mono,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/tokens.dart | Select-Object -Skip 130 -First 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
//   - Fraunces (English display) â€” variable serif with personality
//   - EB Garamond (English body) â€” classic warm pairing
//   - DM Mono (numerals/labels) â€” for prices, timestamps, technical UI
//
// All five are Google Fonts, all subset-able to â‰¤160 KB total per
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

  /// English body font â€” classic warm pairing with Fraunces.
  static const String enBody = 'EB Garamond';

  // Universal â€” for numbers, prices, timestamps, technical UI

  /// Monospace font for numerals, prices, timestamps.
  static const String mono = 'DM Mono';
}

/// Type scale in logical pixels (sp on Android, pt on iOS).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class InvoiceTemplate|InvoiceTemplate" -n packages apps/customer_app/lib apps/customer_app/test | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 399ms:
apps/customer_app/test\features\orders\invoice_template_test.dart:15://   2. The InvoiceTemplate accepts those fonts and produces a non-empty
apps/customer_app/test\features\orders\invoice_template_test.dart:82:  group('InvoiceTemplate — generates PDF bytes with bundled fonts', () {
apps/customer_app/test\features\orders\invoice_template_test.dart:86:      final template = InvoiceTemplate(
packages\lib_core\test\invoice\invoice_template_test.dart:2:// InvoiceTemplate — B1.13 unit tests.
packages\lib_core\test\invoice\invoice_template_test.dart:30:  late InvoiceTemplate template;
packages\lib_core\test\invoice\invoice_template_test.dart:33:    template = InvoiceTemplate(
packages\lib_core\test\invoice\invoice_template_test.dart:95:  group('InvoiceTemplate', () {
packages\lib_core\test\invoice\invoice_template_test.dart:144:  group('InvoiceTemplate.fileName', () {
packages\lib_core\test\invoice\invoice_template_test.dart:146:      final name = InvoiceTemplate.fileName(
packages\lib_core\test\invoice\invoice_template_test.dart:154:      final name = InvoiceTemplate.fileName(
packages\lib_core\test\invoice\invoice_template_test.dart:162:      final name = InvoiceTemplate.fileName(
apps/customer_app/lib\features\orders\invoice_fonts.dart:19:/// Bundle of `pw.Font` instances ready to hand to `InvoiceTemplate`.
apps/customer_app/lib\features\orders\order_detail_screen.dart:430:      final template = InvoiceTemplate(
apps/customer_app/lib\features\orders\order_detail_screen.dart:459:      final fileName = InvoiceTemplate.fileName(project.projectId, date);
packages\lib_core\lib\src\invoice\invoice_template.dart:2:// InvoiceTemplate — B1.13 Devanagari invoice / receipt generation.
packages\lib_core\lib\src\invoice\invoice_template.dart:65:class InvoiceTemplate {
packages\lib_core\lib\src\invoice\invoice_template.dart:66:  const InvoiceTemplate({

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart | Select-Object -First 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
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


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"_buildHeader|Text\\(\" packages/lib_core/lib/src/invoice/invoice_template.dart -n" in C:\Alok\Business Projects\Almira-Project
 succeeded in 354ms:
147:          _buildHeader(shop, headerStyle, bodyStyle, monoStyle, captionStyle),
159:                  pw.Text(dateStr, style: bodyStyle),
161:                  pw.Text(
167:              pw.Text('#$shortId', style: monoBold),
187:              pw.Text('कुल: ', style: bodyBold),
188:              pw.Text(
199:                pw.Text('भुगतान: ', style: captionStyle),
200:                pw.Text(paymentMethodLabel, style: captionStyle),
212:                pw.Text('बाकी: ', style: bodyBold),
213:                pw.Text(
226:                child: pw.Text(
244:            child: pw.Text(
253:            child: pw.Text(
261:            child: pw.Text(
273:  pw.Widget _buildHeader(
292:            child: pw.Text(
307:              pw.Text(shop.brandName, style: headerStyle),
309:              pw.Text(
315:                pw.Text('GST: ${shop.gstNumber}', style: monoStyle),
318:              pw.Text(shop.upiVpa, style: monoStyle),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart | Select-Object -Skip 180 -First 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/invoice/invoice_template.dart | Select-Object -Skip 340 -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 418ms:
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
    final shortId = projectId.length > 6
        ? projectId.substring(projectId.length - 6)
        : projectId;
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return 'à¤°à¤¸à¥€à¤¦_${shortId}_$dateStr.pdf';
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class ShopThemeTokens|sunilTradingCompanyDefault|brandName" packages/lib_core/lib/src/theme/shop_theme_tokens.dart -n; Get-Content packages/lib_core/lib/src/theme/shop_theme_tokens.dart | Select-Object -First 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:
20:// + shop identity strings in `sunilTradingCompanyDefault` are pending
40:class ShopThemeTokens with _$ShopThemeTokens {
43:  /// via [sunilTradingCompanyDefault]; synthetic testing defaults via
52:    required String brandName,
56:    required String brandNameEnglish,
158:    /// Account holder name (may differ from brandName).
192:  /// - `brandName` + `ownerName` are the shop's LEGAL IDENTITY per
204:  static ShopThemeTokens sunilTradingCompanyDefault() => ShopThemeTokens(
206:        brandName: 'सुनील ट्रेडिंग कंपनी', // shop's legal name
207:        brandNameEnglish: 'Sunil Trading Company',
249:    if (shopId == 'sunil-trading-company') return sunilTradingCompanyDefault();
253:      brandName: 'दुकान',
254:      brandNameEnglish: 'Shop',
297:        brandName: 'TEST SHOP — DO NOT DISPLAY',
298:        brandNameEnglish: 'CROSS-TENANT INTEGRITY TEST TENANT',
// =============================================================================
// ShopThemeTokens â€” the multi-tenant theme document.
//
// One ShopThemeTokens document lives at /shops/{shopId}/theme/current
// in Firestore per SAD Â§5 schema. Loaded at app boot via the
// ThemeLoader (lands in Sprint 2 alongside B1.2); consumed by
// YugmaThemeExtension to build the live ThemeData.
//
// Adding a new shop = adding a new ShopThemeTokens document. NO code change.
// This is the strangler-fig pattern's actual on-ramp for shop #2 onboarding.
//
// Per ADR-003 + ADR-008: every visual decision in the app reads from a
// token here, never hardcoded. The synthetic shop_0 tenant has deliberately
// ugly colors so cross-tenant leakage is visually obvious in screenshots.
//
// Ported faithfully from `_bmad-output/planning-artifacts/frontend-design-
// bundle/lib_core/theme/shop_theme_tokens.dart` during Phase 2.0 Wave 1.
//
// **Sprint 0 / Constraint 15 note:** the Sally-authored Devanagari taglines
// + shop identity strings in `sunilTradingCompanyDefault` are pending
// Hindi-native review per PRD I6.11. These are the approved UX Spec v1.1
// defaults â€” reviewer can override at Sprint 0 close by writing a new
// Firestore document. The shop's LITERAL name (`à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€`) and
// owner name (`à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾`) are not subject to review â€” they are the
// shop's legal identity per Alok's directive.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop_theme_tokens.freezed.dart';
part 'shop_theme_tokens.g.dart';

/// The multi-tenant theme document at `/shops/{shopId}/theme/current`.
///
/// Every visual decision in the app reads from a field here rather than
/// hardcoding. Adding a new shop is zero-code â€” create a new Firestore
/// document with the shop's tokens and the theme loader picks it up at
/// next boot.
@freezed
class ShopThemeTokens with _$ShopThemeTokens {
  /// Construct a ShopThemeTokens record. All fields are required â€” there
  /// is no partial theme. Defaults for Sunil Trading Company are available
  /// via [sunilTradingCompanyDefault]; synthetic testing defaults via
  /// [syntheticShop0].
  const factory ShopThemeTokens({
    /// Slug â€” matches the document ID at /shops/{shopId}.
    /// e.g., "sunil-trading-company"
    required String shopId,

    /// Devanagari display name â€” used in app bars, hero, splash.
    /// e.g., "à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€"
    required String brandName,

    /// English display name â€” used when locale toggle is English.
    /// e.g., "Sunil Trading Company"
    required String brandNameEnglish,

    /// Owner's display name (informal) â€” e.g., "à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾".
    /// Used in the Shopkeeper Presence Dock + chat thread sender label.
    required String ownerName,

    /// Tagline in Devanagari for hero + landing.
    required String taglineDevanagari,

    /// Tagline in English (italic Fraunces in display).
    required String taglineEnglish,

    // â”€â”€â”€ Color tokens â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // All as hex strings (parsed by YugmaThemeExtension) for easy
    // editing in the ops app Settings screen and easy storage in JSON

    /// Primary sheesham brown hex (e.g., "#6B3410").
    required String primaryColorHex,

    /// Deep sheesham hover/pressed hex.
    required String primaryDeepColorHex,

    /// Secondary saddle brown hex.
    required String secondaryColorHex,

    /// Antique brass accent hex.
    required String accentColorHex,

    /// Brighter brass glow hex.
    required String accentGlowColorHex,

    /// Oxblood commit hex â€” RESERVED for commit/payment/udhaar moments.
    required String commitColorHex,

    /// Aged cream background hex.
    required String backgroundColorHex,

    /// Card/panel surface hex.
    required String surfaceColorHex,

    /// Primary text hex (warm near-black).
    required String textPrimaryColorHex,

    /// Text on primary-colored surfaces (cream on dark).
    required String textOnPrimaryColorHex,

    // â”€â”€â”€ Font tokens â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // Defaults to Tiro Devanagari Hindi / Mukta / Fraunces / EB Garamond
    // but each shop CAN override (e.g., a Bengali shop in v1.5 might
    // swap to Tiro Bangla)

    /// Devanagari display font family name.
    required String fontFamilyDevanagariDisplay,

    /// Devanagari body font family name.
    required String fontFamilyDevanagariBody,

    /// English display font family name.
    required String fontFamilyEnglishDisplay,

    /// English body font family name.
    required String fontFamilyEnglishBody,

    // â”€â”€â”€ Asset references â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

    /// Cloudinary public ID OR Cloud Storage path for shopkeeper face.
    /// Empty string triggers the D4 Devanagari-initial fallback per
    /// frontend-design-bundle.
    required String shopkeeperFaceUrl,

    /// Cloud Storage path fragment for the greeting voice note.
    /// Format: `{voiceNoteId}` â€” the full path is constructed via
    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
    required String greetingVoiceNoteId,

    // â”€â”€â”€ Identity â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

    /// City the shop is located in (e.g., "Ayodhya").
    required String city,

    /// Market area / neighborhood (e.g., "Harringtonganj").
    required String marketArea,

    /// Year the shop was established.
    required int establishedYear,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/shop_theme_tokens.dart | Select-Object -Skip 190 -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
  /// **Sprint 0 / Constraint 15 discipline (Phase 2.0 Option C scope):**
  /// - `brandName` + `ownerName` are the shop's LEGAL IDENTITY per
  ///   Alok's directive â€” Sunil-bhaiya's real shop + real name. Not
  ///   subject to Hindi-native design review. Already in production
  ///   via Sprint 1.6 `_BootSplashScreen`.
  /// - `taglineDevanagari` + `taglineEnglish` intentionally start as
  ///   EMPTY STRINGS. The Sally-authored tagline from UX Spec v1.1 Â§5.5
  ///   lives in the runtime Firestore document at
  ///   `/shops/sunil-trading-company/theme/current`, NOT here. When
  ///   Sprint 0 closes (END STATE A or B), the reviewer populates the
  ///   tagline in the Firestore document. Until then, the customer app
  ///   renders no tagline on first-launch-offline â€” an empty Text widget
  ///   is cleaner than shipping unreviewed design copy.
  static ShopThemeTokens sunilTradingCompanyDefault() => ShopThemeTokens(
        shopId: 'sunil-trading-company',
        brandName: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€', // shop's legal name
        brandNameEnglish: 'Sunil Trading Company',
        ownerName: 'à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾', // shopkeeper's literal first name + honorific
        taglineDevanagari: '', // populated at runtime post-Sprint-0
        taglineEnglish: '', // populated at runtime post-Sprint-0
        primaryColorHex: '#6B3410',
        primaryDeepColorHex: '#4A2308',
        secondaryColorHex: '#8B4513',
        accentColorHex: '#B8860B',
        accentGlowColorHex: '#D4A547',
        commitColorHex: '#7B1F1F',
        backgroundColorHex: '#FAF3E7',
        surfaceColorHex: '#FFFAF0',
        textPrimaryColorHex: '#1F1611',
        textOnPrimaryColorHex: '#FAF3E7',
        fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
        fontFamilyDevanagariBody: 'Mukta',
        fontFamilyEnglishDisplay: 'Fraunces',
        fontFamilyEnglishBody: 'EB Garamond',
        shopkeeperFaceUrl: '', // populated post-onboarding (D4 fallback until)
        greetingVoiceNoteId: 'vn_greeting_v1',
        city: 'Ayodhya',
        marketArea: 'Harringtonganj',
        establishedYear: 2003,
        whatsappNumberE164: '+91XXXXXXXXXX', // TBD pending onboarding
        upiVpa: 'sunil@oksbi', // TBD pending onboarding
        gstNumber: null, // TBD pending onboarding
        bankAccountNumber: null, // TBD pending onboarding
        bankIfsc: null,
        bankAccountHolderName: null,
        bankBranch: null,
        version: 1,
        updatedAt: DateTime(2026, 4, 11),
      );


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/marketing-ci.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 368ms:
name: Marketing site CI

on:
  pull_request:
    branches: [main]
    paths:
      - 'apps/marketing_site/**'
      - '.github/workflows/ci-marketing.yml'
  push:
    branches: [main]
    paths:
      - 'apps/marketing_site/**'

  workflow_dispatch:
    inputs:
      shop_id:
        description: 'Shop ID to rebuild (e.g. sunil-trading-company)'
        required: true
        default: 'sunil-trading-company'
        type: string

  schedule:
    - cron: '30 20 * * *'

concurrency:
  group: marketing-deploy-${{ github.event_name }}-${{ github.event.inputs.shop_id || 'default' }}
  cancel-in-progress: true

jobs:
  build-and-deploy:
    name: Build and deploy Astro site
    runs-on: ubuntu-latest
    timeout-minutes: 10
    if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node 22 LTS
        uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
          cache-dependency-path: apps/marketing_site/package-lock.json

      - name: Install dependencies
        working-directory: apps/marketing_site
        run: npm ci

      - name: Lint
        working-directory: apps/marketing_site
        run: npm run lint --if-present

      - name: Resolve shop ID
        id: shop
        env:
          RAW_SHOP_ID: ${{ github.event.inputs.shop_id }}
        run: |
          SHOP_ID="${RAW_SHOP_ID}"
          if [ -z "$SHOP_ID" ]; then
            SHOP_ID="sunil-trading-company"
          fi
          if ! echo "$SHOP_ID" | grep -qE '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$'; then
            echo "::error::Invalid shop_id '${SHOP_ID}'. Must be lowercase alphanumeric + hyphens, 1-63 chars."
            exit 1
          fi
          echo "shop_id=$SHOP_ID" >> "$GITHUB_OUTPUT"

      - name: Astro build
        working-directory: apps/marketing_site
        env:
          SHOP_ID: ${{ steps.shop.outputs.shop_id }}
          FIREBASE_MARKETING_READONLY_SA_JSON: ${{ secrets.FIREBASE_MARKETING_READONLY_SA_JSON }}
          FIREBASE_STORAGE_BUCKET: yugma-dukaan-dev.firebasestorage.app
        run: npm run build

      - name: Check bundle size
        working-directory: apps/marketing_site
        run: |
          if [ -d dist ]; then
            SIZE=$(du -sb dist/index.html 2>/dev/null | awk '{print $1}' || echo 0)
            echo "index.html size: $SIZE bytes"
            if [ "$SIZE" -gt 102400 ]; then
              echo "::warning::index.html exceeds 100 KB target"
            fi
          fi

      # A4: DPDP Â§6 + Brief Constraint 4 â€” the live marketing site MUST NOT
      # fetch fonts from third-party CDNs (leaks visitor IP to Google). Fail
      # the build if any rendered HTML or CSS references the Google Fonts
      # hosts. Self-hosted woff2 files live under public/fonts/.
      - name: Verify no third-party font CDN
        working-directory: apps/marketing_site
        run: |
          if [ ! -d dist ]; then
            echo "::error::dist/ missing â€” astro build must run first"
            exit 1
          fi
          if grep -rn -E 'fonts\.googleapis\.com|fonts\.gstatic\.com' dist/; then
            echo "::error::Google Fonts CDN reference found in dist/ â€” self-host all Constraint 4 fonts via public/fonts/."
            exit 1
          fi
          echo "OK: no third-party font CDN references in dist/"

      - name: Upload dist artifact
        uses: actions/upload-artifact@v4
        with:
          name: marketing-dist
          path: apps/marketing_site/dist/

      - name: Deploy to Firebase Hosting
        if: ${{ github.event_name != 'pull_request' }}
        uses: FirebaseExtended/action-hosting-deploy@v0
        with:
          repoToken: ${{ secrets.GITHUB_TOKEN }}
          firebaseServiceAccount: ${{ secrets.FIREBASE_SERVICE_ACCOUNT }}
          channelId: live
          # For shop #2, add marketing-{slug} to firebase.json + .firebaserc
          target: marketing-${{ steps.shop.outputs.shop_id }}
          projectId: yugma-dukaan-dev

  notify-on-failure:
    name: Notify on build failure
    runs-on: ubuntu-latest
    needs: build-and-deploy
    if: ${{ failure() }}
    steps:
      - name: Log failure for ops
        run: |
          echo "::error::Marketing site build/deploy FAILED for shop: ${{ github.event.inputs.shop_id || 'sunil-trading-company' }}"
          echo "Previous version remains deployed."
          echo "To manually rebuild: gh workflow run ci-marketing.yml -f shop_id=sunil-trading-company"

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:.github/workflows/marketing-ci.yml | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
name: Marketing site CI

on:
  pull_request:
    branches: [main]
    paths:
      - 'apps/marketing_site/**'
      - '.github/workflows/ci-marketing.yml'
  push:
    branches: [main]
    paths:
      - 'apps/marketing_site/**'

  workflow_dispatch:
    inputs:
      shop_id:
        description: 'Shop ID to rebuild (e.g. sunil-trading-company)'
        required: true
        default: 'sunil-trading-company'
        type: string

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
// =============================================================================
// cross_tenant_integrity.test.ts
//
// THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
//
// Runs the actual `firestore.rules` file against the Firebase emulator and
// asserts that:
//   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
//   2. A shop_1 operator CANNOT write to any shop_0 collection
//   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
//   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
//      (interest, dueDate, overdueFee, etc. â€” ADR-010)
//   5. Anonymous users are scoped correctly
//
// NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
//   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
//   FakeFirebaseFirestore does NOT actually enforce security rules â€” it
//   simulates the data layer only. This TS test is therefore the actual rules
//   enforcement test (uses @firebase/rules-unit-testing against a live
//   emulator). The Dart-side counterpart instead validates SHAPE invariants
//   (every model has a shopId field) â€” complementary, not duplicate.
//
// Run: cd tools && npm run test:rules
// CI:  .github/workflows/ci-cross-tenant-test.yml
// =============================================================================

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { serverTimestamp } from 'firebase/firestore';
import { readFileSync } from 'fs';
import { resolve } from 'path';

const PROJECT_ID = 'yugma-dukaan-rules-test';
const RULES_PATH = resolve(__dirname, '../../firestore.rules');

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();

  // Seed shop_0 and shop_1 with one document of every entity type via the
  // privileged "withSecurityRulesDisabled" context.
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();

    for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
      await db.collection('shops').doc(shopId).set({
        shopId,
        brandName: `Synthetic Shop ${shopId}`,
        ownerUid: `op-${shopId}-owner`,
        shopLifecycle: 'active',
        shopLifecycleChangedAt: new Date(),
      });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('theme')
        .doc('current')
        .set({ shopId, primaryColor: '#000', version: 1 });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('udhaarLedger')
        .doc('udh-1')
        .set({
          shopId,
          customerId: 'cust-1',
          recordedAmount: 10000,
          runningBalance: 10000,
          // SAD v1.0.4 RBI guardrail fields
          reminderOptInByBhaiya: false,
          reminderCountLifetime: 0,
          reminderCadenceDays: 14,
        });

      // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout).
      await db
        .collection('shops')
        .doc(shopId)
        .collection('feedback')
        .doc('fb-seed-nps')
        .set({
          feedbackId: 'fb-seed-nps',
          shopId,
          type: 'customer_nps',
          authorUid: `cust-${shopId}-uid`,
          authorRole: 'customer',
          score: 9,
          createdAt: new Date(),
        });

      await db.collection('operators').doc(`op-${shopId}-owner`).set({
        uid: `op-${shopId}-owner`,
        shopId,
        // Canonical role per Dart enum (bhaiya/beta/munshi). The
        // firestore.rules `isShopOperator` helper expects these names â€”
        // earlier 'shopkeeper' value was stale (drift Â§15.2.C resolved
        // on the rule side; the test seed lagged).
        role: 'bhaiya',
      });

      // WS5.1 seed â€” chatThread for cross-tenant isolation tests.
      await db
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc('thread-p1')
        .set({
          shopId,
          threadId: 'thread-p1',
          customerUid: `cust-${shopId}-uid`,
          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
          unreadCountForCustomer: 0,
          // Phase 7a r3 (Codex r3 #2): canonical field is
          // unreadCountForShopkeeper per chat_thread.dart:25.
          unreadCountForShopkeeper: 1,
          lastMessagePreview: 'à¤¨à¤®à¤¸à¥à¤¤à¥‡',
          createdAt: new Date(),
        });

      // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
      await db
        .collection('shops')
        .doc(shopId)
        .collection('decision_circles')
        .doc('dc-p1')
        .set({
          shopId,
          dcId: 'dc-p1',
          creatorUid: `cust-${shopId}-uid`,
          personas: [],
          createdAt: new Date(),
        });

      // WS5.5 seeds â€” additional subcollections for expanded cross-tenant coverage.

      await db
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc('proj-seed')
        .set({
          shopId,
          projectId: 'proj-seed',
          customerId: `cust-${shopId}-uid`,
          customerUid: `cust-${shopId}-uid`,
          state: 'draft',
          totalAmount: 25000,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('customers')
        .doc(`cust-${shopId}-uid`)
        .set({
          shopId,
          customerId: `cust-${shopId}-uid`,
          isPhoneVerified: false,
          previousProjectIds: [],
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('customer_memory')
        .doc(`cust-${shopId}-uid`)
        .set({
          shopId,
          uid: `cust-${shopId}-uid`,
          notes: 'Test note',
          updatedAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('inventory')
        .doc('sku-seed')
        .set({
          shopId,
          skuId: 'sku-seed',
          nameHindi: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
          isActive: true,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('voiceNotes')
        .doc('vn-seed')
        .set({
          shopId,
          voiceNoteId: 'vn-seed',
          authorUid: `op-${shopId}-owner`,
          storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('curatedShortlists')
        .doc('cs-seed')
        .set({
          shopId,
          shortlistId: 'cs-seed',
          occasion: 'shaadi',
          skuIdsInOrder: [],
          isActive: true,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('golden_hour_photos')
        .doc('gh-seed')
        .set({
          shopId,
          photoId: 'gh-seed',
          operatorUid: `op-${shopId}-owner`,
          cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('telemetry')
        .doc('media-seed')
        .set({
          shopId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 260 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
          period: '2026-04',
          voiceNoteMinutes: 0,
          imageCount: 0,
          updatedAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('today_tasks')
        .doc('task-seed')
        .set({
          shopId,
          taskId: 'task-seed',
          operatorUid: `op-${shopId}-owner`,
          completed: false,
          createdAt: new Date(),
        });

      // /shops/{shopId}/operators â€” shop-scoped subcollection (distinct from
      // the top-level /operators/{uid} collection seeded above).
      await db
        .collection('shops')
        .doc(shopId)
        .collection('operators')
        .doc(`op-${shopId}-owner`)
        .set({
          uid: `op-${shopId}-owner`,
          shopId,
          role: 'bhaiya',
        });
    }

    // WS5.3 seed â€” global system doc. Written via Admin SDK (rules-disabled)
    // to mirror how Cloud Functions write it. Client reads are gated by
    // isYugmaAdmin() â€” shop operators and customers must never reach this.
    await db.collection('system').doc('audit_results').set({
      createdAt: new Date(),
      summary: { flagged: 0, checked: 0 },
    });
  });
});

// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------

function ctxAsShopOperator(shopId: string) {
  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
    shopId,
    // Canonical role per Dart enum + rule helper (drift Â§15.2.C).
    role: 'bhaiya',
    firebase: { sign_in_provider: 'google.com' },
  });
}

function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
  return testEnv.authenticatedContext(uid, {
    shopId,
    firebase: { sign_in_provider: 'phone' },
  });
}

async function setShopLifecycle(
  shopId: string,
  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
): Promise<void> {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await ctx
      .firestore()
      .collection('shops')
      .doc(shopId)
      .update({ shopLifecycle: lifecycle });
  });
}

// Sub-collections under /shops/{shopId} that contain PII / shop-private
// data and must NOT be readable across tenants.
// WS5.5: expanded from 4 to 10 â€” covers all shop-scoped subcollections
// whose read rules gate on isShopOperator/isShopMember/isCustomerOf rather
// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
// golden_hour_photos all use isSignedIn() and are intentionally public.
const PRIVATE_SUB_COLLECTIONS = [
  'udhaarLedger',
  'feedback',
  'projects',
  'customers',
  'customer_memory',
  'chatThreads',
  'decision_circles',
  'telemetry',
  'today_tasks',
  'operators',
];

// Sub-collections that are intentionally readable by any signed-in user
// (the marketing site + customer apps need them for branding, catalog
// browsing, and runtime flags). Cross-tenant read here is DESIGN, not a leak.
// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
// â€” all use `allow read: if isSignedIn()`.
const PUBLIC_SUB_COLLECTIONS = [
  'theme',
  'featureFlags',
  'inventory',
  'voiceNotes',
  'curatedShortlists',
  'golden_hour_photos',
];

// -----------------------------------------------------------------------------
// Test cases â€” PRD I6.4 ACs #5â€“#7
// -----------------------------------------------------------------------------

describe('Cross-tenant integrity (rules.test)', () => {
  // ---- AC #5: cross-tenant READ rejection ----

  describe('shop_1 operator â†’ shop_0 reads', () => {
    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_1 operator cannot read /shops/shop_0/%s (private)',
      async (collection) => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertFails(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test.each(PUBLIC_SUB_COLLECTIONS)(
      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
      async (collection) => {
        // Theme + feature-flag mirrors are intentionally signed-in-readable
        // so the marketing site and customer apps can render any shop's
        // branding without per-shop auth. Cross-tenant READ here is design,
        // not a leak â€” write paths remain shop-scoped (see operator write
        // rejection tests below).
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',
      async () => {
        // The shop doc itself (brandName, ownerUid, lifecycle) is public
        // for marketing site discovery. PII lives under shop-scoped
        // sub-collections (customers/, customer_memory/, udhaarLedger/)
        // which are tenant-private â€” see PRIVATE_SUB_COLLECTIONS tests.
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(db.collection('shops').doc('shop_0').get());
      },
    );
  });

  // ---- AC #6: cross-tenant WRITE rejection ----

  describe('shop_1 operator â†’ shop_0 writes', () => {
    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_0',
            customerId: 'malicious',
            recordedAmount: 999,
            runningBalance: 999,
          }),
      );
    });

    test('shop_1 operator cannot update shop_0/theme/current', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('theme')
          .doc('current')
          .update({ primaryColor: '#FF0000' }),
      );
    });
  });

  // ---- Sanity: same-shop reads/writes succeed (no false positives) ----

  describe('shop_1 operator â†’ shop_1 reads (must succeed)', () => {
    test('shop_1 operator can read /shops/shop_1', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(db.collection('shops').doc('shop_1').get());
    });

    test('shop_1 operator can read /shops/shop_1/theme/current', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('theme')
          .doc('current')
          .get(),
      );
    });
  });

  // ---- AC #7: udhaar forbidden vocabulary (ADR-010) ----

  describe('udhaar ledger forbidden vocabulary (ADR-010)', () => {
    const FORBIDDEN_FIELDS = [
      'interest',
      'interestRate',
      'overdueFee',
      'dueDate',
      'lendingTerms',
      'borrowerObligation',
      'defaultStatus',
      'collectionAttempt',
    ];

    test.each(FORBIDDEN_FIELDS)(
      'rejects udhaar write containing forbidden field: %s',
      async (forbiddenField) => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 10000,
              runningBalance: 10000,
              [forbiddenField]: 'malicious-value',
            }),
        );
      },
    );

    test('allows udhaar write with only permitted fields', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_1',
            customerId: 'cust-1',
            recordedAmount: 5000,
            runningBalance: 5000,
            acknowledgedAt: new Date(),
            partialPaymentReferences: [],
          }),
      );
    });
  });


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 520 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
  // ---- Default deny ----

  describe('catch-all default deny', () => {
    test('unknown top-level collection is denied for any user', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(db.collection('martian_data').doc('any').get());
    });

    test('unauthenticated user cannot read any shop', async () => {
      const db = testEnv.unauthenticatedContext().firestore();
      await assertFails(db.collection('shops').doc('shop_1').get());
    });
  });

  // -------------------------------------------------------------------------
  // SAD v1.0.4 ADR-013 â€” Shop lifecycle write-freeze (R16 / DPDP Act)
  // -------------------------------------------------------------------------

  describe('shop lifecycle write-freeze (ADR-013)', () => {
    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
      'shopLifecycle=%s rejects operator writes to udhaarLedger',
      async (lifecycle) => {
        await setShopLifecycle('shop_1', lifecycle);
        const db = ctxAsShopOperator('shop_1').firestore();

        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 5000,
              runningBalance: 5000,
            }),
        );
      },
    );

    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
      // Sanity: with active state, same write succeeds (no false positive)
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_1',
            customerId: 'cust-1',
            recordedAmount: 5000,
            runningBalance: 5000,
          }),
      );
    });

    test('shopLifecycle=deactivating rejects theme/current writes', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('theme')
          .doc('current')
          .update({ primaryColor: '#FF0000' }),
      );
    });

    test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();

      await assertSucceeds(db.collection('shops').doc('shop_1').get());
    });
  });

  // -------------------------------------------------------------------------
  // PRD I6.12 AC #5(b) + #5(c) + #6 â€” partition-discipline rule enforcement
  // -------------------------------------------------------------------------
  //
  // These tests verify that the Firestore security rule layer (not just the
  // Dart type system) rejects cross-partition writes. This is critical
  // because a malicious customer_app build could bypass the Dart sealed-union
  // partition and write raw Maps directly to Firestore â€” the rule layer is
  // the last line of defense.
  //
  // Added in Sprint 2.3 cleanup per code review finding Agent B ðŸŸ¡ #4.
  // Note: the v1 firestore.rules does NOT yet have Project/ChatThread/
  // UdhaarLedger sub-collection rules because those stories land in Sprint
  // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`
  // sub-collection as the partition test surface because it's the only
  // rule that ships with Sprint 1 and has forbidden-vocabulary discipline.
  // Sprint 4+ will add Project + ChatThread partition tests when those
  // rules exist.

  describe('partition discipline at rule layer (PRD I6.12 AC #5(b)/#6)', () => {
    test(
      'udhaar forbidden-field write is rejected at rule layer even from ' +
        'authenticated operator (PRD I6.12 AC #6 + ADR-010)',
      async () => {
        const db = ctxAsShopOperator('shop_1').firestore();
        // Walk through every forbidden field individually â€” confirms that
        // the rule's hasForbiddenUdhaarFields() helper is exhaustive AND
        // that the rule layer rejects regardless of the operator's tier.
        // This is the multi-day offline replay invariant: even if a
        // compromised client construction bypasses the Dart partition
        // patches and builds a raw Map with forbidden fields, the rule
        // layer blocks it.
        for (const field of [
          'interest',
          'interestRate',
          'overdueFee',
          'dueDate',
          'lendingTerms',
          'borrowerObligation',
          'defaultStatus',
          'collectionAttempt',
        ]) {
          await assertFails(
            db
              .collection('shops')
              .doc('shop_1')
              .collection('udhaarLedger')
              .add({
                shopId: 'shop_1',
                customerId: 'cust-1',
                recordedAmount: 1000,
                runningBalance: 1000,
                [field]: 'any-value',
              }),
          );
        }
      },
    );

    test(
      'udhaar operator write with only allowed fields succeeds ' +
        '(no false positives)',
      async () => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 10000,
              runningBalance: 7500,
              acknowledgedAt: new Date(),
              partialPaymentReferences: ['txn-1', 'txn-2'],
              // SAD v1.0.4 RBI guardrail fields (not forbidden)
              reminderOptInByBhaiya: true,
              reminderCountLifetime: 1,
              reminderCadenceDays: 14,
            }),
        );
      },
    );

    test(
      'customer cannot write to udhaarLedger at all (ADR-010 ' +
        'shopkeeper-initiated only)',
      async () => {
        const db = ctxAsCustomer('shop_1').firestore();
        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 5000,
              runningBalance: 5000,
            }),
        );
      },
    );

    test(
      'theme/current writes are operator-only (customer partition rejection)',
      async () => {
        const db = ctxAsCustomer('shop_1').firestore();
        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('theme')
            .doc('current')
            .update({ primaryColor: '#FFFFFF' }),
        );
      },
    );
  });

  // -------------------------------------------------------------------------
  // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout)
  // -------------------------------------------------------------------------

  // -------------------------------------------------------------------------
  // Â§15.1.B Triple Zero invariant â€” server-side rule enforcement
  // -------------------------------------------------------------------------

  describe('Triple Zero invariant at project close (Â§15.1.B)', () => {
    async function seedProjectInDelivering(
      shopId: string,
      projectId: string,
      totalAmount: number,
      amountReceivedByShop: number,
    ): Promise<void> {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(projectId)
          .set({
            shopId,
            projectId,
            customerId: `cust-${shopId}-uid`,
            customerUid: `cust-${shopId}-uid`,
            state: 'delivering',
            totalAmount,
            amountReceivedByShop,
            lineItems: [],
            createdAt: new Date(),
          });
      });
    }

    test('operator close with matched Triple Zero succeeds', async () => {
      await seedProjectInDelivering('shop_1', 'p-tz-ok', 25000, 25000);
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-ok')
          .update({ state: 'closed', updatedAt: new Date() }),
      );
    });

    test('operator close with mismatched amounts is REJECTED', async () => {
      await seedProjectInDelivering('shop_1', 'p-tz-bad', 25000, 24000);
      const db = ctxAsShopOperator('shop_1').firestore();
      // The threat model: a REST client bypassing the Dart typed patches
      // tries to close while the shop received less than totalAmount.
      // Dart-side `Project.zeroCommissionSatisfied` would catch this in
      // the in-process patch path; this assertion proves the rule layer
      // catches it independently.
      await assertFails(
        db
          .collection('shops')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 780 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 427ms:
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-bad')
          .update({ state: 'closed', updatedAt: new Date() }),
      );
    });

    test('operator close where mismatch is repaired in same write succeeds', async () => {
      await seedProjectInDelivering('shop_1', 'p-tz-fix', 25000, 24000);
      const db = ctxAsShopOperator('shop_1').firestore();
      // Same write that closes also corrects amountReceivedByShop to
      // match totalAmount â†’ invariant satisfied at write time.
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-fix')
          .update({
            state: 'closed',
            amountReceivedByShop: 25000,
            updatedAt: new Date(),
          }),
      );
    });

    test('non-close state transitions still allow transient mismatch', async () => {
      // Earlier states (draft â†’ negotiating, etc.) are allowed to have
      // amountReceivedByShop != totalAmount. The invariant is only
      // enforced AT close.
      await seedProjectInDelivering('shop_1', 'p-tz-draft', 25000, 0);
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('projects')
          .doc('p-tz-draft')
          .update({ totalAmount: 26000, updatedAt: new Date() }),
      );
    });
  });

  describe('feedback collection (S4.17, SAD v1.0.4)', () => {
    test('shop_1 operator cannot read shop_0 feedback (cross-tenant)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('feedback').get(),
      );
    });

    test('shop_1 operator can read own shop_1 feedback', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').collection('feedback').get(),
      );
    });

    test('customer can create own customer_nps feedback', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();

      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .add({
            feedbackId: 'fb-new-1',
            shopId: 'shop_1',
            type: 'customer_nps',
            authorUid: uid,
            authorRole: 'customer',
            score: 8,
            createdAt: new Date(),
          }),
      );
    });

    test('customer cannot create shopkeeper_burnout_self_report (wrong role)', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .add({
            feedbackId: 'fb-spoofed',
            shopId: 'shop_1',
            type: 'shopkeeper_burnout_self_report',
            authorUid: uid,
            authorRole: 'customer',
            score: 10,
            createdAt: new Date(),
          }),
      );
    });

    test('customer cannot spoof authorUid as another user', async () => {
      const uid = 'cust-shop_1-uid';
      const db = ctxAsCustomer('shop_1', uid).firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .add({
            feedbackId: 'fb-spoof-uid',
            shopId: 'shop_1',
            type: 'customer_nps',
            authorUid: 'someone-else',
            authorRole: 'customer',
            score: 5,
            createdAt: new Date(),
          }),
      );
    });

    test('feedback is immutable after create (no update)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .doc('fb-seed-nps')
          .update({ score: 1 }),
      );
    });

    test('feedback is not deletable', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('feedback')
          .doc('fb-seed-nps')
          .delete(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.1 â€” chatThreads cross-tenant isolation (PR gate for shop #2)
  // Verifies that the bare `isSignedIn()` read rule has been replaced with
  // a tenant-scoped predicate (customerUid match OR isShopOperator(shopId)).
  // -------------------------------------------------------------------------

  describe('WS5.1 â€” chatThreads cross-tenant isolation', () => {
    test('shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
      );
    });

    test('shop_1 operator can read /shops/shop_1/chatThreads (own shop â€” no false positive)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
      );
    });

    test('shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)', async () => {
      // Simulates an anonymous customer (pre-OTP) who has no shopId token
      // claim but whose UID matches the customerUid stored on the thread.
      const uid = 'cust-shop_0-uid';
      const db = testEnv
        .authenticatedContext(uid, {
          firebase: { sign_in_provider: 'anonymous' },
          // Intentionally no shopId claim â€” anonymous users don't have it.
        })
        .firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('chatThreads')
          .doc('thread-p1')
          .get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.2 â€” decision_circles cross-tenant isolation (PR gate for shop #2)
  // Verifies that the bare `isSignedIn()` read rule has been replaced with
  // isShopMember(shopId), which checks the shopId token claim.
  // -------------------------------------------------------------------------

  describe('WS5.2 â€” decision_circles cross-tenant isolation', () => {
    test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('decision_circles')
          .get(),
      );
    });

    test('shop_1 operator can read /shops/shop_1/decision_circles (own shop â€” no false positive)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decision_circles')
          .get(),
      );
    });

    // ---------------------------------------------------------------------
    // A3 (drift Â§15.1.X) â€” canonical-path contract
    //
    // Background: functions/src/join_decision_circle.ts previously wrote to
    // /shops/{shopId}/decisionCircle (camelCase singular) on the legacy
    // phone-collision merge path while every other surface â€” rules,
    // customer app, this harness â€” uses /shops/{shopId}/decision_circles.
    // Admin SDK bypassed rules so the CF "succeeded" but produced an
    // unprotected ghost collection.
    //
    // These tests pin the contract:
    //   1. The canonical `decision_circles` path is rules-enforced.
    //   2. The legacy `decisionCircle` path has NO matching rule and is
    //      therefore default-denied for clients. If a future regression
    //      reintroduces it, no client can read what the CF wrote â€” the
    //      split-brain reappears immediately, caught here.
    //   3. Cross-tenant: shop_2 cannot read shop_1's decision_circles
    //      (extends WS5.2 to the third synthetic tenant).
    // ---------------------------------------------------------------------
    test('legacy /decisionCircle path has no matching rule â€” operator read is denied (default-deny)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decisionCircle') // camelCase singular â€” must NOT be allowed
          .get(),
      );
    });

    test('legacy /decisionCircle path has no matching rule â€” operator write is denied (default-deny)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decisionCircle')
          .doc('uid_legacy_probe')
          .set({
            shopId: 'shop_1',
            uid: 'uid_legacy_probe',
          }),
      );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 1040 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
    });

    test('shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)', async () => {
      const db = ctxAsShopOperator('shop_2').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('decision_circles')
          .get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.3 â€” /system/* reads restricted to isYugmaAdmin (PR gate for shop #2)
  // Any bhaiya from any shop could previously read all of /system/* because
  // the rule checked `callerRole() == 'bhaiya'` without requiring the
  // yugmaAdmin custom claim. Now only Yugma Labs admins (claim yugmaAdmin==true)
  // may client-read these docs. Cloud Functions use Admin SDK and are unaffected.
  // -------------------------------------------------------------------------

  describe('WS5.3 â€” /system/* reads restricted to isYugmaAdmin', () => {
    test('shop_1 operator cannot read /system/audit_results (bhaiya claim, not yugmaAdmin)', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('system').doc('audit_results').get(),
      );
    });

    test('anonymous customer cannot read /system/audit_results', async () => {
      const db = testEnv
        .authenticatedContext('anon-cust-1', {
          firebase: { sign_in_provider: 'anonymous' },
          // No shopId, no yugmaAdmin â€” anonymous customers have neither.
        })
        .firestore();
      await assertFails(
        db.collection('system').doc('audit_results').get(),
      );
    });
  });

  // -------------------------------------------------------------------------
  // WS5.4 â€” multiTenantAudit missing-shopId detection
  // The CF's violation-detection condition must flag docs whose shopId field
  // is entirely absent (undefined), not only docs with a wrong shopId value.
  // The scheduled CF is not directly invocable from the emulator context, so
  // we verify the condition logic: once by running it against a seeded doc,
  // once as a pure-logic regression to document the old-vs-new behaviour.
  // -------------------------------------------------------------------------

  describe('WS5.4 â€” multiTenantAudit missing-shopId detection', () => {
    test('doc without shopId field is flagged by the fixed audit condition', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        await ctx
          .firestore()
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .doc('udh-missing-shopid')
          .set({
            customerId: 'cust-x',
            recordedAmount: 5000,
            runningBalance: 5000,
            // shopId intentionally omitted â€” the silent-bug scenario
          });
      });

      const violations: string[] = [];
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const snap = await ctx
          .firestore()
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .get();

        const shopId = 'shop_1';
        for (const doc of snap.docs) {
          const data = doc.data();
          // Fixed condition: undefined !== shopId â†’ violation flagged
          if (data.shopId !== shopId) {
            violations.push(doc.id);
          }
        }
      });

      expect(violations).toContain('udh-missing-shopid');
    });

    test('old broken condition silently misses docs with no shopId field', () => {
      // Pure logic regression â€” no emulator I/O needed.
      const data: Record<string, unknown> = {
        customerId: 'cust-x',
        recordedAmount: 5000,
        runningBalance: 5000,
        // shopId absent â†’ data.shopId === undefined
      };
      const shopId = 'shop_1';

      const brokenCondition =
        data.shopId !== undefined && data.shopId !== shopId;
      const fixedCondition = data.shopId !== shopId;

      expect(brokenCondition).toBe(false); // bug: violation silently missed
      expect(fixedCondition).toBe(true);   // fix: violation correctly detected
    });
  });

  // -------------------------------------------------------------------------
  // WS5.5 â€” 3-way isolation (shop_2 operator cannot read shop_0 or shop_1)
  // Verifies that cross-tenant denial is not a 2-shop coincidence but holds
  // for any N-th tenant. shop_2 is seeded identically to shop_0/shop_1 in
  // beforeEach so all private subcollections have at least one document.
  // -------------------------------------------------------------------------

  describe('WS5.5 â€” 3-way isolation (shop_2 â†’ shop_0 and shop_1)', () => {
    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_2 operator cannot read /shops/shop_0/%s',
      async (collection) => {
        const db = ctxAsShopOperator('shop_2').firestore();
        await assertFails(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_2 operator cannot read /shops/shop_1/%s',
      async (collection) => {
        const db = ctxAsShopOperator('shop_2').firestore();
        await assertFails(
          db.collection('shops').doc('shop_1').collection(collection).get(),
        );
      },
    );

    test('shop_2 operator can read own /shops/shop_2 doc (no false positive)', async () => {
      const db = ctxAsShopOperator('shop_2').firestore();
      await assertSucceeds(db.collection('shops').doc('shop_2').get());
    });
  });

  // -------------------------------------------------------------------------
  // Phase 1 â€” cross-tenant write hardening
  // These tests are RED against the pre-Phase-1 rules. Each asserts a write
  // that must be denied but was previously allowed due to missing guards.
  // -------------------------------------------------------------------------

  describe('Phase 1 â€” projects: cross-tenant create + ownership immutability', () => {
    test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
      // shop_1 op has shopId:'shop_1' claim â€” they must not be able to write
      // into another shop's projects namespace even by setting shopId in data.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('projects').add({
          shopId: 'shop_0',
          customerUid: 'op-shop_1-owner',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        }),
      );
    });

    test('operator cannot mutate shopId on own project (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ shopId: 'shop_1', updatedAt: new Date() }),
      );
    });

    test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
      );
    });

    // -------------------------------------------------------------------------
    // Phase 5B â€” /projects create identity + money-state allowlist
    //
    // Adds three negative tests (customerId mismatch, amountReceivedByShop
    // pre-pollution, settlement-field pre-set) and two green-path tests
    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
    // body â€” guards against the rule accidentally rejecting the live customer
    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
    // -------------------------------------------------------------------------

    test('Phase 5B â€” project create rejects customerId mismatch', async () => {
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p1').set({
          projectId: 'p1',
          shopId: 'shop_1',
          customerUid: 'alice', // matches caller
          customerId: 'mallory', // does NOT match caller â€” should be rejected
          state: 'draft',
          totalAmount: 0,
          lineItems: [],
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B â€” project create rejects amountReceivedByShop != 0', async () => {
      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
      // (it is part of the existing ProjectRepo.createDraft body) but
      // constrains the value to == 0. Any non-zero value at create is
      // money-state pre-pollution.
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p2').set({
          projectId: 'p2',
          shopId: 'shop_1',
          customerUid: 'alice',
          customerId: 'alice',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 99999, // non-zero pre-pollution â€” rejected
          lineItemsCount: 0,
          lineItems: [],
          unreadCountForCustomer: 0,
          unreadCountForShopkeeper: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        }),
      );
    });

    test('Phase 5B â€” project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
      // Guards against accidentally tightening the rule to exclude
      // amountReceivedByShop entirely, which would break the existing
      // ProjectRepo.createDraft body (which writes 0).
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertSucceeds(
        db.doc('shops/shop_1/projects/p2b').set({

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/src/cross_tenant_integrity.test.ts -Pattern "consent" -Context 5,20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 443ms:

  tools\src\cross_tenant_integrity.test.ts:3525:      );
  tools\src\cross_tenant_integrity.test.ts:3526:    });
  tools\src\cross_tenant_integrity.test.ts:3527:  });
  tools\src\cross_tenant_integrity.test.ts:3528:
  tools\src\cross_tenant_integrity.test.ts:3529:  // 
---------------------------------------------------------------------------
> tools\src\cross_tenant_integrity.test.ts:3530:  // A5 — DPDP consent log isolation + immutability
  tools\src\cross_tenant_integrity.test.ts:3531:  //
> tools\src\cross_tenant_integrity.test.ts:3532:  // Validates the consentLog sub-collection rule added in 
firestore.rules
> tools\src\cross_tenant_integrity.test.ts:3533:  // alongside the customer_app DPDP consent gate. Covers cross-tenant 
read
  tools\src\cross_tenant_integrity.test.ts:3534:  // isolation (the brief's 4 acceptance cases) plus the 
schema/integrity
  tools\src\cross_tenant_integrity.test.ts:3535:  // tightenings layered on top of Codex's review:
> tools\src\cross_tenant_integrity.test.ts:3536:  //   - operator self-consent forbidden (callerShopId() == null gate)
  tools\src\cross_tenant_integrity.test.ts:3537:  //   - rows are immutable (update + delete forbidden)
> tools\src\cross_tenant_integrity.test.ts:3538:  //   - schema is exactly {version, noticeHash, locale, consentedAt}
> tools\src\cross_tenant_integrity.test.ts:3539:  //   - consentedAt cannot be backdated (must equal request.time)
> tools\src\cross_tenant_integrity.test.ts:3540:  //   - shopIsWritable freeze blocks new consent in deactivated shops
  tools\src\cross_tenant_integrity.test.ts:3541:  //   - parent customer doc must exist
  tools\src\cross_tenant_integrity.test.ts:3542:  // 
---------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:3543:
> tools\src\cross_tenant_integrity.test.ts:3544:  describe('A5 — DPDP consent log isolation + immutability', () => {
  tools\src\cross_tenant_integrity.test.ts:3545:    const validBody = () => ({
  tools\src\cross_tenant_integrity.test.ts:3546:      version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3547:      noticeHash: 'a'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3548:      locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3549:      consentedAt: serverTimestamp(),
  tools\src\cross_tenant_integrity.test.ts:3550:    });
  tools\src\cross_tenant_integrity.test.ts:3551:
  tools\src\cross_tenant_integrity.test.ts:3552:    function ctxAsAnonCustomer(uid: string) {
  tools\src\cross_tenant_integrity.test.ts:3553:      return testEnv.authenticatedContext(uid, {
  tools\src\cross_tenant_integrity.test.ts:3554:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:3555:      });
  tools\src\cross_tenant_integrity.test.ts:3556:    }
  tools\src\cross_tenant_integrity.test.ts:3557:
  tools\src\cross_tenant_integrity.test.ts:3558:    // Phone-verified customer authenticated WITHOUT a shopId custom 
claim —
  tools\src\cross_tenant_integrity.test.ts:3559:    // matches the actual customer auth contract on this codebase. The 
shared
  tools\src\cross_tenant_integrity.test.ts:3560:    // ctxAsCustomer() helper above issues a shopId claim, which is 
correct
  tools\src\cross_tenant_integrity.test.ts:3561:    // for the older tests it serves but violates the contract for the
> tools\src\cross_tenant_integrity.test.ts:3562:    // consent-log rule's `callerShopId() == null` gate. Defined 
inline here
  tools\src\cross_tenant_integrity.test.ts:3563:    // rather than fixing the shared helper to avoid disturbing the 
200+
  tools\src\cross_tenant_integrity.test.ts:3564:    // existing tests that depend on its current behaviour.
  tools\src\cross_tenant_integrity.test.ts:3565:    function ctxAsPhoneCustomer(uid: string) {
  tools\src\cross_tenant_integrity.test.ts:3566:      return testEnv.authenticatedContext(uid, {
  tools\src\cross_tenant_integrity.test.ts:3567:        firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:3568:      });
  tools\src\cross_tenant_integrity.test.ts:3569:    }
  tools\src\cross_tenant_integrity.test.ts:3570:
> tools\src\cross_tenant_integrity.test.ts:3571:    test('anonymous customer of shop_1 can create OWN consent record', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:3572:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3573:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3574:        db
  tools\src\cross_tenant_integrity.test.ts:3575:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3576:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3577:          )
  tools\src\cross_tenant_integrity.test.ts:3578:          .add(validBody()),
  tools\src\cross_tenant_integrity.test.ts:3579:      );
  tools\src\cross_tenant_integrity.test.ts:3580:    });
  tools\src\cross_tenant_integrity.test.ts:3581:
> tools\src\cross_tenant_integrity.test.ts:3582:    test('phone-verified customer of shop_1 can create OWN consent 
record', async () => {
  tools\src\cross_tenant_integrity.test.ts:3583:      const db = ctxAsPhoneCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3584:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3585:        db
  tools\src\cross_tenant_integrity.test.ts:3586:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3587:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3588:          )
  tools\src\cross_tenant_integrity.test.ts:3589:          .add(validBody()),
  tools\src\cross_tenant_integrity.test.ts:3590:      );
  tools\src\cross_tenant_integrity.test.ts:3591:    });
  tools\src\cross_tenant_integrity.test.ts:3592:
> tools\src\cross_tenant_integrity.test.ts:3593:    test('shop_1 customer CANNOT create consent under shop_2 customer 
doc', async () => {
  tools\src\cross_tenant_integrity.test.ts:3594:      // The seeded cust-shop_1-uid is signed in but tries to write 
into the
> tools\src\cross_tenant_integrity.test.ts:3595:      // shop_2 customer's consentLog path.
  tools\src\cross_tenant_integrity.test.ts:3596:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3597:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3598:        db
  tools\src\cross_tenant_integrity.test.ts:3599:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3600:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3601:          )
  tools\src\cross_tenant_integrity.test.ts:3602:          .add(validBody()),
  tools\src\cross_tenant_integrity.test.ts:3603:      );
  tools\src\cross_tenant_integrity.test.ts:3604:    });
  tools\src\cross_tenant_integrity.test.ts:3605:
> tools\src\cross_tenant_integrity.test.ts:3606:    test('shop_1 customer CANNOT read shop_2 customer consentLog', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:3607:      // Seed a consent row on shop_2 then try to read as shop_1 
customer.
  tools\src\cross_tenant_integrity.test.ts:3608:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3609:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3610:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3611:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3612:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3613:          )
  tools\src\cross_tenant_integrity.test.ts:3614:          .add({
  tools\src\cross_tenant_integrity.test.ts:3615:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3616:            noticeHash: 'b'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3617:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3618:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3619:          });
  tools\src\cross_tenant_integrity.test.ts:3620:      });
  tools\src\cross_tenant_integrity.test.ts:3621:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3622:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3623:        db
  tools\src\cross_tenant_integrity.test.ts:3624:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3625:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3626:          )
  tools\src\cross_tenant_integrity.test.ts:3627:          .get(),
  tools\src\cross_tenant_integrity.test.ts:3628:      );
  tools\src\cross_tenant_integrity.test.ts:3629:    });
  tools\src\cross_tenant_integrity.test.ts:3630:
> tools\src\cross_tenant_integrity.test.ts:3631:    test('shop_1 operator CAN read shop_1 customer consentLog 
(audit)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3632:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3633:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3634:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3635:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3636:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3637:          )
  tools\src\cross_tenant_integrity.test.ts:3638:          .add({
  tools\src\cross_tenant_integrity.test.ts:3639:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3640:            noticeHash: 'c'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3641:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3642:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3643:          });
  tools\src\cross_tenant_integrity.test.ts:3644:      });
  tools\src\cross_tenant_integrity.test.ts:3645:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3646:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3647:        db
  tools\src\cross_tenant_integrity.test.ts:3648:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3649:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3650:          )
  tools\src\cross_tenant_integrity.test.ts:3651:          .get(),
  tools\src\cross_tenant_integrity.test.ts:3652:      );
  tools\src\cross_tenant_integrity.test.ts:3653:    });
  tools\src\cross_tenant_integrity.test.ts:3654:
> tools\src\cross_tenant_integrity.test.ts:3655:    test('shop_1 operator CANNOT read shop_2 customer consentLog 
(cross-tenant audit barrier)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3656:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3657:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3658:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3659:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3660:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3661:          )
  tools\src\cross_tenant_integrity.test.ts:3662:          .add({
  tools\src\cross_tenant_integrity.test.ts:3663:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3664:            noticeHash: 'd'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3665:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3666:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3667:          });
  tools\src\cross_tenant_integrity.test.ts:3668:      });
  tools\src\cross_tenant_integrity.test.ts:3669:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3670:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3671:        db
  tools\src\cross_tenant_integrity.test.ts:3672:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3673:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3674:          )
  tools\src\cross_tenant_integrity.test.ts:3675:          .get(),
  tools\src\cross_tenant_integrity.test.ts:3676:      );
  tools\src\cross_tenant_integrity.test.ts:3677:    });
  tools\src\cross_tenant_integrity.test.ts:3678:
> tools\src\cross_tenant_integrity.test.ts:3679:    test('customer can read OWN consentLog (DPDP §11 right to know)', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:3680:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3681:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3682:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3683:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3684:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3685:          )
  tools\src\cross_tenant_integrity.test.ts:3686:          .add({
  tools\src\cross_tenant_integrity.test.ts:3687:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3688:            noticeHash: 'e'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3689:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3690:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3691:          });
  tools\src\cross_tenant_integrity.test.ts:3692:      });
  tools\src\cross_tenant_integrity.test.ts:3693:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3694:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3695:        db
  tools\src\cross_tenant_integrity.test.ts:3696:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3697:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3698:          )
  tools\src\cross_tenant_integrity.test.ts:3699:          .get(),
  tools\src\cross_tenant_integrity.test.ts:3700:      );
  tools\src\cross_tenant_integrity.test.ts:3701:    });
  tools\src\cross_tenant_integrity.test.ts:3702:
> tools\src\cross_tenant_integrity.test.ts:3703:    test('shop_1 operator CANNOT self-consent on behalf of a 
customer', async () => {
  tools\src\cross_tenant_integrity.test.ts:3704:      // Operator carries shopId claim — callerShopId() != null gate 
blocks them.
  tools\src\cross_tenant_integrity.test.ts:3705:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3706:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3707:        db
  tools\src\cross_tenant_integrity.test.ts:3708:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3709:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3710:          )
  tools\src\cross_tenant_integrity.test.ts:3711:          .add(validBody()),
  tools\src\cross_tenant_integrity.test.ts:3712:      );
  tools\src\cross_tenant_integrity.test.ts:3713:    });
  tools\src\cross_tenant_integrity.test.ts:3714:
> tools\src\cross_tenant_integrity.test.ts:3715:    test('consentLog rows are immutable — update is forbidden', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:3716:      let docPath = '';
  tools\src\cross_tenant_integrity.test.ts:3717:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3718:        const ref = await ctx
  tools\src\cross_tenant_integrity.test.ts:3719:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3720:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3721:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3722:          )
  tools\src\cross_tenant_integrity.test.ts:3723:          .add({
  tools\src\cross_tenant_integrity.test.ts:3724:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3725:            noticeHash: 'f'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3726:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3727:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3728:          });
  tools\src\cross_tenant_integrity.test.ts:3729:        docPath = ref.path;
  tools\src\cross_tenant_integrity.test.ts:3730:      });
  tools\src\cross_tenant_integrity.test.ts:3731:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3732:      await assertFails(db.doc(docPath).update({ noticeHash: 'tamper' 
}));
  tools\src\cross_tenant_integrity.test.ts:3733:    });
  tools\src\cross_tenant_integrity.test.ts:3734:
> tools\src\cross_tenant_integrity.test.ts:3735:    test('consentLog rows are immutable — delete is forbidden', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:3736:      let docPath = '';
  tools\src\cross_tenant_integrity.test.ts:3737:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3738:        const ref = await ctx
  tools\src\cross_tenant_integrity.test.ts:3739:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3740:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3741:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3742:          )
  tools\src\cross_tenant_integrity.test.ts:3743:          .add({
  tools\src\cross_tenant_integrity.test.ts:3744:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3745:            noticeHash: 'g'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3746:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3747:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3748:          });
  tools\src\cross_tenant_integrity.test.ts:3749:        docPath = ref.path;
  tools\src\cross_tenant_integrity.test.ts:3750:      });
  tools\src\cross_tenant_integrity.test.ts:3751:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3752:      await assertFails(db.doc(docPath).delete());
  tools\src\cross_tenant_integrity.test.ts:3753:    });
  tools\src\cross_tenant_integrity.test.ts:3754:
  tools\src\cross_tenant_integrity.test.ts:3755:    test('schema enforcement — extra field is rejected', async () => {
  tools\src\cross_tenant_integrity.test.ts:3756:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3757:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3758:        db
  tools\src\cross_tenant_integrity.test.ts:3759:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3760:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3761:          )
  tools\src\cross_tenant_integrity.test.ts:3762:          .add({
  tools\src\cross_tenant_integrity.test.ts:3763:            ...validBody(),
  tools\src\cross_tenant_integrity.test.ts:3764:            tampered: 'audit-bypass',
  tools\src\cross_tenant_integrity.test.ts:3765:          }),
  tools\src\cross_tenant_integrity.test.ts:3766:      );
  tools\src\cross_tenant_integrity.test.ts:3767:    });
  tools\src\cross_tenant_integrity.test.ts:3768:
  tools\src\cross_tenant_integrity.test.ts:3769:    test('schema enforcement — missing field is rejected', async () => 
{
  tools\src\cross_tenant_integrity.test.ts:3770:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3771:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3772:        db
  tools\src\cross_tenant_integrity.test.ts:3773:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3774:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3775:          )
  tools\src\cross_tenant_integrity.test.ts:3776:          .add({
  tools\src\cross_tenant_integrity.test.ts:3777:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3778:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3779:            consentedAt: serverTimestamp(),
  tools\src\cross_tenant_integrity.test.ts:3780:            // noticeHash deliberately omitted
  tools\src\cross_tenant_integrity.test.ts:3781:          }),
  tools\src\cross_tenant_integrity.test.ts:3782:      );
  tools\src\cross_tenant_integrity.test.ts:3783:    });
  tools\src\cross_tenant_integrity.test.ts:3784:
> tools\src\cross_tenant_integrity.test.ts:3785:    test('backdated consentedAt (client-supplied Date) is rejected', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:3786:      // Client-supplied Date never equals server request.time, so the 
rule
  tools\src\cross_tenant_integrity.test.ts:3787:      // rejects any non-serverTimestamp value. Defeats REST-API 
forgery of
> tools\src\cross_tenant_integrity.test.ts:3788:      // historic consent evidence.
  tools\src\cross_tenant_integrity.test.ts:3789:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3790:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3791:        db
  tools\src\cross_tenant_integrity.test.ts:3792:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3793:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3794:          )
  tools\src\cross_tenant_integrity.test.ts:3795:          .add({
  tools\src\cross_tenant_integrity.test.ts:3796:            ...validBody(),
> tools\src\cross_tenant_integrity.test.ts:3797:            consentedAt: new Date('2020-01-01'),
  tools\src\cross_tenant_integrity.test.ts:3798:          }),
  tools\src\cross_tenant_integrity.test.ts:3799:      );
  tools\src\cross_tenant_integrity.test.ts:3800:    });
  tools\src\cross_tenant_integrity.test.ts:3801:
> tools\src\cross_tenant_integrity.test.ts:3802:    test('consent create blocked when shop is deactivated', async () 
=> {
  tools\src\cross_tenant_integrity.test.ts:3803:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:3804:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3805:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3806:        db
  tools\src\cross_tenant_integrity.test.ts:3807:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3808:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3809:          )
  tools\src\cross_tenant_integrity.test.ts:3810:          .add(validBody()),
  tools\src\cross_tenant_integrity.test.ts:3811:      );
  tools\src\cross_tenant_integrity.test.ts:3812:      // Restore for subsequent tests in the same describe block — 
beforeEach
  tools\src\cross_tenant_integrity.test.ts:3813:      // re-seeds anyway, but explicit reset documents the 
post-condition.
  tools\src\cross_tenant_integrity.test.ts:3814:      await setShopLifecycle('shop_1', 'active');
  tools\src\cross_tenant_integrity.test.ts:3815:    });
  tools\src\cross_tenant_integrity.test.ts:3816:
> tools\src\cross_tenant_integrity.test.ts:3817:    test('consent create blocked when parent customer doc does not 
exist', async () => {
  tools\src\cross_tenant_integrity.test.ts:3818:      // No customer doc seeded for this brand-new uid; the exists() 
guard
  tools\src\cross_tenant_integrity.test.ts:3819:      // inside the rule should reject the write.
  tools\src\cross_tenant_integrity.test.ts:3820:      const orphanUid = 'cust-orphan-uid';
  tools\src\cross_tenant_integrity.test.ts:3821:      const db = ctxAsAnonCustomer(orphanUid).firestore();
  tools\src\cross_tenant_integrity.test.ts:3822:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3823:        db
> tools\src\cross_tenant_integrity.test.ts:3824:          .collection(`shops/shop_1/customers/${orphanUid}/consentLog`)
  tools\src\cross_tenant_integrity.test.ts:3825:          .add(validBody()),
  tools\src\cross_tenant_integrity.test.ts:3826:      );
  tools\src\cross_tenant_integrity.test.ts:3827:    });
  tools\src\cross_tenant_integrity.test.ts:3828:
> tools\src\cross_tenant_integrity.test.ts:3829:    test('cross-shop spoof — anon customer of shop_1 cannot read 
consentLog under any other shop', async () => {
  tools\src\cross_tenant_integrity.test.ts:3830:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3831:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3832:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3833:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3834:            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3835:          )
  tools\src\cross_tenant_integrity.test.ts:3836:          .add({
  tools\src\cross_tenant_integrity.test.ts:3837:            version: 'v0.1',
  tools\src\cross_tenant_integrity.test.ts:3838:            noticeHash: 'h'.repeat(64),
  tools\src\cross_tenant_integrity.test.ts:3839:            locale: 'hi',
> tools\src\cross_tenant_integrity.test.ts:3840:            consentedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3841:          });
  tools\src\cross_tenant_integrity.test.ts:3842:      });
  tools\src\cross_tenant_integrity.test.ts:3843:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
  tools\src\cross_tenant_integrity.test.ts:3844:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3845:        db
  tools\src\cross_tenant_integrity.test.ts:3846:          .collection(
> tools\src\cross_tenant_integrity.test.ts:3847:            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
  tools\src\cross_tenant_integrity.test.ts:3848:          )
  tools\src\cross_tenant_integrity.test.ts:3849:          .get(),
  tools\src\cross_tenant_integrity.test.ts:3850:      );
  tools\src\cross_tenant_integrity.test.ts:3851:    });
  tools\src\cross_tenant_integrity.test.ts:3852:  });
  tools\src\cross_tenant_integrity.test.ts:3853:});



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 3036ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/firestore_backup.test.ts
PASS test/update_message_preview.test.ts
PASS test/hmac_join_token.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/join_decision_circle.test.ts
PASS test/kill_switch.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/multi_tenant_audit.test.ts
PASS test/aggregate_cost_attribution.test.ts
PASS test/breach_notifier.test.ts
PASS test/provision_new_shop.test.ts

Test Suites: 11 passed, 11 total
Tests:       107 passed, 107 total
Snapshots:   0 total
Time:        1.739 s, estimated 2 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter test test/features/auth/dpdp_consent_test.dart -r compact' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T18:13:02.673244Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 300.2 seconds
Output:
command timed out after 300219 milliseconds

 exited 124 in 300219ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Process | Where-Object { $_.ProcessName -like '"'*dart*' -or "'$_.ProcessName -like '"'*flutter*' } | Select-Object Id,ProcessName,CPU,StartTime,Path" in C:\Alok\Business Projects\Almira-Project
 succeeded in 548ms:


Id          : 29436
ProcessName : dart
CPU         : 
StartTime   : 
Path        : 

Id          : 29480
ProcessName : dart
CPU         : 0.21875
StartTime   : 5/7/2026 2:06:32 PM
Path        : C:\dev\flutter\bin\cache\dart-sdk\bin\dart.exe

Id          : 33940
ProcessName : dart
CPU         : 0.109375
StartTime   : 5/7/2026 2:06:32 PM
Path        : C:\dev\flutter\bin\cache\dart-sdk\bin\dart.exe

Id          : 34868
ProcessName : dart
CPU         : 7.390625
StartTime   : 5/7/2026 2:06:06 PM
Path        : C:\dev\flutter\bin\cache\dart-sdk\bin\dart.exe

Id          : 10336
ProcessName : dartaotruntime
CPU         : 3.359375
StartTime   : 5/7/2026 2:06:09 PM
Path        : C:\dev\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe

Id          : 23856
ProcessName : dartaotruntime
CPU         : 4.375
StartTime   : 5/7/2026 2:06:32 PM
Path        : C:\dev\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/test/golden/typography_smoke_test.dart | Select-Object -First 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content apps/customer_app/lib/features/orders/order_detail_screen.dart; for($i=380;$i -le 500;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "retryCount" functions/src -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 387ms:
functions/src\firestore_backup.ts:85:    retryCount: 0,
functions/src\aggregate_cost_attribution.ts:52:    retryCount: 0,
functions/src\media_cost_monitor.ts:57:    retryCount: 0,
functions/src\phone_auth_quota_monitor.ts:48:    retryCount: 0,
functions/src\multi_tenant_audit.ts:67:    retryCount: 0,
functions/src\send_udhaar_reminder.ts:44:    retryCount: 0,
functions/src\shop_deactivation_sweep.ts:201:    retryCount: 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "fcmToken|fcm|notification|messaging" -n apps packages functions/src | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:
functions/src\kill_switch.ts:17:// 2. Budget → "Manage notifications" → add Pub/Sub topic named
functions/src\kill_switch.ts:51:/// https://cloud.google.com/billing/docs/how-to/budgets-programmatic-notifications
functions/src\kill_switch.ts:86:///   - At ≥50% threshold: logs warning + (future) FCM notification to operators
functions/src\kill_switch.ts:162:      // Future: send FCM notification to operator devices via
functions/src\kill_switch.ts:163:      // admin.messaging().sendMulticast(...). For now, the Cloud Billing
functions/src\kill_switch.ts:164:      // email alerts handle the human notification side.
functions/src\lib\breach_notifier.ts:49:/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
functions/src\lib\breach_notifier.ts:65:        const t = opDoc.data().fcmToken;
functions/src\lib\breach_notifier.ts:82:  notification: { title: string; body: string },
functions/src\lib\breach_notifier.ts:89:      await admin.messaging().send({ token, notification, data });
functions/src\lib\breach_notifier.ts:114:  const notification = {
functions/src\lib\breach_notifier.ts:126:    notification,
functions/src\send_udhaar_reminder.ts:6:// notifications to customers who are due for a reminder (respecting cadence
functions/src\send_udhaar_reminder.ts:132:            // Send FCM notification if token is available.
functions/src\send_udhaar_reminder.ts:135:                await admin.messaging().send({
functions/src\send_udhaar_reminder.ts:137:                  notification: {
functions/src\send_udhaar_reminder.ts:152:              } catch (fcmErr) {
functions/src\send_udhaar_reminder.ts:157:                    fcmErr instanceof Error
functions/src\send_udhaar_reminder.ts:158:                      ? fcmErr.message
functions/src\send_udhaar_reminder.ts:159:                      : String(fcmErr),
functions/src\shop_deactivation_sweep.ts:57:// Bilingual notification templates (drift §15.1.E).
functions/src\shop_deactivation_sweep.ts:60:// language-specific deliveries; both lines render in the notification body.
functions/src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
functions/src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
functions/src\shop_deactivation_sweep.ts:171:      await admin.messaging().send({
functions/src\shop_deactivation_sweep.ts:173:        notification: { title: message.title, body: message.body },
functions/src\shop_deactivation_sweep.ts:213:    let notificationsSent = 0;
functions/src\shop_deactivation_sweep.ts:332:          notificationsSent += sent;
functions/src\shop_deactivation_sweep.ts:335:              'No FCM tokens available for shop deactivation notification — ' +
functions/src\shop_deactivation_sweep.ts:408:          // Send the final bilingual "data has been removed" notification
functions/src\shop_deactivation_sweep.ts:417:          notificationsSent += sent;
functions/src\shop_deactivation_sweep.ts:442:          notificationsSent,
functions/src\shop_deactivation_sweep.ts:458:      notificationsSent,
apps\marketing_site\src\pages\terms.astro:30:      <p>Yugma Labs ("Company", "we", "us") reserves the right to update these Terms. Material changes will be communicated via in-app notification. Continued use after the effective date of changes constitutes acceptance.</p>
apps\marketing_site\src\pages\privacy.astro:64:      <p>If you use the Decision Circle feature (invite family members to weigh in on a purchase), we store the participants' session IDs and persona labels you provide (e.g., "Mummy-ji", "Papa-ji"). We do not independently contact these participants; invitations are sent by you through your own messaging apps.</p>
apps\marketing_site\src\pages\privacy.astro:79:        <li><strong>Contact lists</strong> or device permissions beyond notification access.</li>
apps\marketing_site\src\pages\privacy.astro:129:      <p>We will notify you of material changes to this policy via the app (in-app notification) and by updating the "Last Updated" date at the top of this page. Continued use of the service after the effective date constitutes acceptance of the revised policy.</p>
apps\shopkeeper_app\lib\firebase_options.dart:55:    messagingSenderId: '934939527575',
apps\shopkeeper_app\lib\firebase_options.dart:63:    messagingSenderId: '934939527575',
packages\lib_core\lib\src\adapters\comms_channel.dart:11://   - Firestore: full programmatic messaging (send, observe, multi-device)
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:7:// habituate to WhatsApp's unified notification surface and stop opening
packages\lib_core\lib\src\locale\strings_base.dart:378:  /// Udhaar proposal notification — shopkeeper has proposed a khaata.
packages\lib_core\lib\src\locale\strings_base.dart:388:  /// Udhaar reminder push notification body with parameter.
apps\customer_app\lib\firebase_options.dart:55:    messagingSenderId: '934939527575',
apps\customer_app\lib\firebase_options.dart:63:    messagingSenderId: '934939527575',
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:288:                      Icons.notifications_outlined,
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:11://   #7: NO push notifications

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 1b92e3b52a6eecc6a7c60bee650ccaba2378497c' in C:\Alok\Business Projects\Almira-Project
2026-05-07T18:13:47.025674Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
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

 exited 1 in 470ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path apps/customer_app/pubspec.lock; Test-Path apps/shopkeeper_app/pubspec.lock; Get-ChildItem apps/customer_app -Filter pubspec.lock' in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
True
True


    Directory: C:\Alok\Business Projects\Almira-Project\apps\customer_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          46511 pubspec.lock                                                         



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/customer_app/pubspec.lock -Pattern "crypto:" -Context 0,4; Select-String -Path apps/shopkeeper_app/pubspec.lock -Pattern "url_launcher:" -Context 0,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 470ms:

> apps\customer_app\pubspec.lock:340:  crypto:
  apps\customer_app\pubspec.lock:341:    dependency: "direct main"
  apps\customer_app\pubspec.lock:342:    description:
  apps\customer_app\pubspec.lock:343:      name: crypto
  apps\customer_app\pubspec.lock:344:      sha256: c8ea0233063ba03258fbcf2ca4d6dadfefe14f02fab57702265467a19f27fadf
> apps\shopkeeper_app\pubspec.lock:1516:  url_launcher:
  apps\shopkeeper_app\pubspec.lock:1517:    dependency: "direct main"
  apps\shopkeeper_app\pubspec.lock:1518:    description:
  apps\shopkeeper_app\pubspec.lock:1519:      name: url_launcher
  apps\shopkeeper_app\pubspec.lock:1520:      sha256: f6a7e5c4835bb4e3026a04793a4199ca2d14c739ec378fdfe23fc8075d0439f8



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
?? .codex-review/
?? docs/prod-readiness-sessions/
?? docs/production-readiness-review-2026-05-06.md
?? docs/reviews/codex-phase-A-prod-readiness-r1.md
?? docs/reviews/codex-phase-A-prod-readiness-r10.md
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/customer_app/pubspec.lock | Select-String -Pattern "crypto:" -Context 0,4; git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/shopkeeper_app/pubspec.lock | Select-String -Pattern "url_launcher:" -Context 0,4' in C:\Alok\Business Projects\Almira-Project
2026-05-07T18:14:12.528632Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
fatal: path 'apps/customer_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'
fatal: path 'apps/shopkeeper_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'

 exited 1 in 437ms:
fatal: path 'apps/customer_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'
fatal: path 'apps/shopkeeper_app/pubspec.lock' exists on disk, but not in '1b92e3b52a6eecc6a7c60bee650ccaba2378497c'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path .gitignore -Pattern "pubspec.lock" -Context 0,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:

> .gitignore:13:pubspec.lock
  .gitignore:14:.fvm/flutter_sdk
  .gitignore:15:**/generated_plugin_registrant.*



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'apps/customer_app/lib/features/auth/consent_repo.dart'; "'$lines=Get-Content $path; for($i=1;$i -le $lines.Length;$i++){ if($i -ge 60 -and $i -le 125){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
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
  73:       // No orderBy â€” only checking existence. A where+limit(1) query needs no
  74:       // composite index; adding orderBy would require one that doesn't exist yet.
  75:       final snap = await _consentLogCollection(uid)
  76:           .where('version', isEqualTo: kDpdpConsentNoticeVersion)
  77:           .limit(1)
  78:           .get();
  79:       return snap.docs.isNotEmpty;
  80:     } on FirebaseException catch (e) {
  81:       debugPrint('[ConsentRepo] hasConsented read failed (fail-closed): $e');
  82:       return false;
  83:     }
  84:   }
  85: 
  86:   /// Record a fresh consent grant. Successive grants append new dated rows
  87:   /// (every consent moment is preserved per DPDP Â§6(2) evidence requirement).
  88:   ///
  89:   /// Writes both the parent /customers/{uid} doc (set+merge with identity
  90:   /// fields only) and the /consentLog/{auto-id} sub-doc. Identity-only merge
  91:   /// produces an empty diff against existing customer docs, so the customer-
  92:   /// update rule's hasOnly([displayName, updatedAt]) check still passes.
  93:   Future<void> recordConsent({
  94:     required String shopId,
  95:     required String uid,
  96:     required String version,
  97:     required String noticeText,
  98:   }) async {
  99:     // Best-effort parent-doc seed using set+merge. Matches the shape that
 100:     // CustomerRepo.createAnonymous() produces so that Customer.fromJson()
 101:     // never throws on a consent-created record. Identical-value merges diff
 102:     // to an empty keyset so the customer-update rule's hasOnly allowlist still
 103:     // passes for existing docs.
 104:     try {
 105:       await _customerDoc(uid).set(
 106:         <String, Object?>{
 107:           'customerId': uid,
 108:           'shopId': shopId,
 109:           'isPhoneVerified': false,
 110:           'previousProjectIds': <String>[],
 111:           // SetOptions(merge: true) preserves an existing createdAt server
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
 123:     // Hash the trimmed/normalized text â€” identical to what the consent sheet
 124:     // displays via kDpdpConsentNoticeText.trim(). Raw triple-quoted strings
 125:     // can carry leading/trailing newlines not visible to the user; hashing

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'apps/customer_app/lib/features/project/commit_screen.dart'; "'$lines=Get-Content $path; for($i=70;$i -le 140;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 405ms:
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
 124:       // Consent migration on the credential-already-in-use collision path is
 125:       // handled inside verifyOtpAndCommit() in commit_controller.dart, where
 126:       // PhoneUpgradeResult.orphanedAnonymousUid is available. startCommit()
 127:       // returns before OTP entry, so UID cannot have changed here.
 128:       await ref
 129:           .read(commitControllerProvider(widget.projectId).notifier)
 130:           .startCommit();
 131:     } finally {
 132:       if (mounted) _isCommitting = false;
 133:     }
 134:   }
 135: 
 136:   @override
 137:   Widget build(BuildContext context) {
 138:     final theme = context.yugmaTheme;
 139:     final commitAsync = ref.watch(commitControllerProvider(widget.projectId));
 140:     final draftAsync = ref.watch(draftControllerProvider);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'apps/shopkeeper_app/lib/features/settings/settings_screen.dart'; "'$lines=Get-Content $path; for($i=250;$i -le 285;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 398ms:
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
 281:     TextInputType keyboardType = TextInputType.text,
 282:   }) {
 283:     return TextField(
 284:       controller: controller,
 285:       keyboardType: keyboardType,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/test/features/orders/invoice_template_test.dart | Select-Object -First 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '(Resolve-Path apps/customer_app/lib/features/orders/invoice_fonts.dart).Path; (Resolve-Path functions/src/multi_tenant_audit.ts).Path; (Resolve-Path firestore.rules).Path' in C:\Alok\Business Projects\Almira-Project
 succeeded in 369ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart
C:\Alok\Business Projects\Almira-Project\functions\src\multi_tenant_audit.ts
C:\Alok\Business Projects\Almira-Project\firestore.rules

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/index.ts | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"ThemeLoader|theme/current|ShopThemeTokens.fromJson|collection\\('theme'\\)\" -n packages apps functions tools/src | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:
tools/src\seed_synthetic_shop_0.ts:150:  // 3. /shops/{shopId}/theme/current
tools/src\seed_synthetic_shop_0.ts:151:  batch.set(shopRef.collection('theme').doc('current'), {
packages\lib_core\test\theme\theme_test.dart:83:      final restored = ShopThemeTokens.fromJson(json);
packages\lib_core\test\theme\theme_test.dart:95:      final restored = ShopThemeTokens.fromJson(json);
tools/src\seed_flagship.ts:100:    shopRef.collection('theme').doc('current'),
tools/src\seed_flagship.ts:139:  console.log('  + theme/current');
tools/src\cross_tenant_integrity.test.ts:78:        .collection('theme')
tools/src\cross_tenant_integrity.test.ts:434:    test('shop_1 operator cannot update shop_0/theme/current', async () => {
tools/src\cross_tenant_integrity.test.ts:440:          .collection('theme')
tools/src\cross_tenant_integrity.test.ts:455:    test('shop_1 operator can read /shops/shop_1/theme/current', async () => {
tools/src\cross_tenant_integrity.test.ts:461:          .collection('theme')
tools/src\cross_tenant_integrity.test.ts:578:    test('shopLifecycle=deactivating rejects theme/current writes', async () => {
tools/src\cross_tenant_integrity.test.ts:586:          .collection('theme')
tools/src\cross_tenant_integrity.test.ts:706:      'theme/current writes are operator-only (customer partition rejection)',
tools/src\cross_tenant_integrity.test.ts:713:            .collection('theme')
functions\src\generate_wa_me_link.ts:94:      .collection('theme')
functions\src\trigger_marketing_rebuild.ts:4:// Watches writes to `shops/{shopId}/theme/current` and triggers a GitHub
functions\src\trigger_marketing_rebuild.ts:8://   AC #1: Cloud Function triggered by writes to shops/{shopId}/theme/current
functions\src\trigger_marketing_rebuild.ts:55:/// Triggered whenever any field in `shops/{shopId}/theme/current` is written.
functions\src\trigger_marketing_rebuild.ts:60:    document: 'shops/{shopId}/theme/current',
functions\src\provision_new_shop.ts:15://   (b) /shops/{slug}/theme/current
functions\src\provision_new_shop.ts:118:    // (b) /shops/{slug}/theme/current
functions\src\provision_new_shop.ts:119:    batch.set(shopRef.collection('theme').doc('current'), {
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:4:// One ShopThemeTokens document lives at /shops/{shopId}/theme/current
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:6:// ThemeLoader (lands in Sprint 2 alongside B1.2); consumed by
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:33:/// The multi-tenant theme document at `/shops/{shopId}/theme/current`.
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:175:  factory ShopThemeTokens.fromJson(Map<String, dynamic> json) =>
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:199:  ///   `/shops/sunil-trading-company/theme/current`, NOT here. When
apps\shopkeeper_app\lib\app.dart:16:/// Watches /shops/{shopId}/theme/current and maps to ShopThemeTokens.
apps\shopkeeper_app\lib\app.dart:24:        .collection('theme')
apps\shopkeeper_app\lib\app.dart:29:      return ShopThemeTokens.fromJson(<String, dynamic>{
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:49:            .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:222:                    .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:316:                .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:391:          .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:89:            .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:105:          final tokens = ShopThemeTokens.fromJson(raw);
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:487:                  .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:528:        .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:695:          .collection('theme')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:116:          .collection('theme')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:123:        themeTokens = ShopThemeTokens.fromJson(<String, dynamic>{
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:191:        .collection('theme')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:197:      themeTokens = ShopThemeTokens.fromJson(themeDoc.data()!);
apps\marketing_site\src\lib\fetch_shop_content.ts:8://   - shops/{shopId}/theme/current
apps\marketing_site\src\lib\fetch_shop_content.ts:166:    .collection('theme')
apps\marketing_site\src\lib\fetch_shop_content.ts:172:      `[fetch_shop_content] No theme at shops/${shopId}/theme/current — using fallback.`,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/onboarding/onboarding_controller.dart | Select-Object -Skip 100 -First 120; Get-Content apps/marketing_site/src/lib/fetch_shop_content.ts | Select-Object -Skip 150 -First 80; Get-Content tools/src/seed_flagship.ts | Select-Object -Skip 80 -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 484ms:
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
    final userOverride = prefs.getString(_localePrefsKey) ?? '';

    final strings = LocaleResolver.resolve(
      remoteConfig: remoteConfig,
      userOverride: userOverride,
    );
    final localeCode = strings.localeCode;

    _log.info('Onboarding complete â€” locale=$localeCode, shop=${shop.shopId}');

    return OnboardingState(
      themeTokens: themeTokens,
      strings: strings,
      localeCode: localeCode,
      user: user,
      shop: shop,
    );
  }

  /// Toggle locale between hi/en. Persists to SharedPreferences.
  /// B1.2 AC #7.
  Future<void> toggleLocale() async {
    final current = state.valueOrNull;
    if (current == null) return;

    final newCode = current.localeCode == 'hi' ? 'en' : 'hi';
    final newStrings = LocaleResolver.forCode(newCode);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localePrefsKey, newCode);

    state = AsyncData(OnboardingState(
      themeTokens: current.themeTokens,
      strings: newStrings,
      localeCode: newCode,
      user: current.user,
      shop: current.shop,
    ));
  }

  /// Refresh shop theme tokens from Firestore. B1.2 AC #6.
  Future<void> refreshTheme() async {
    final current = state.valueOrNull;
    if (current == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final themeDoc = await firestore
        .collection('shops')
        .doc(shopId)
        .collection('theme')
        .doc('current')
        .get();

    ShopThemeTokens themeTokens;
    if (themeDoc.exists && themeDoc.data() != null) {
      themeTokens = ShopThemeTokens.fromJson(themeDoc.data()!);
    } else {
      themeTokens = ShopThemeTokens.sunilTradingCompanyDefault();
    }

    state = AsyncData(OnboardingState(
      themeTokens: themeTokens,
      strings: current.strings,
      localeCode: current.localeCode,
      user: current.user,
      shop: current.shop,
    ));
  }

  /// Fallback Shop for when Firestore is unavailable or permission denied.
  /// Uses ShopThemeTokens.fallbackForShopId so branding matches the active
  /// tenant rather than always returning Sunil Trading Company.
  static Shop _fallbackShop(String shopId) {
    final tokens = ShopThemeTokens.fallbackForShopId(shopId);
    return Shop(
      shopId: shopId,
      brandName: tokens.brandNameEnglish,
      brandNameDevanagari: tokens.brandName,
      ownerUid: '',
      : initializeApp({
          credential: cert(serviceAccount),
          storageBucket:
            import.meta.env.FIREBASE_STORAGE_BUCKET
            ?? process.env.FIREBASE_STORAGE_BUCKET
            ?? 'yugma-dukaan-dev.firebasestorage.app',
        });

  const db = getFirestore(app);
  const storage = getStorage(app);

  // 1. Fetch shop theme tokens
  const themeDoc = await db
    .collection('shops')
    .doc(shopId)
    .collection('theme')
    .doc('current')
    .get();

  if (!themeDoc.exists) {
    console.warn(
      `[fetch_shop_content] No theme at shops/${shopId}/theme/current â€” using fallback.`,
    );
    return { ...FALLBACK_SHOP, shopId };
  }

  const theme = themeDoc.data()!;

  // 2. Fetch greeting voice note signed URL (7-day expiry)
  let greetingVoiceNoteUrl = '';
  if (theme.greetingVoiceNoteId) {
    try {
      const voiceFile = storage
        .bucket()
        .file(`shops/${shopId}/voice_notes/${theme.greetingVoiceNoteId}.m4a`);
      const [signedUrl] = await voiceFile.getSignedUrl({
        action: 'read',
        expires: Date.now() + 7 * 24 * 60 * 60 * 1000,
      });
      greetingVoiceNoteUrl = signedUrl;
    } catch (e) {
      console.warn(
        `[fetch_shop_content] Voice note unavailable for ${shopId}:`,
        e,
      );
    }
  }

  // 3. Fetch top curated shortlist for catalog preview (M5.3 AC #1)
  const curatedPreview: SkuPreview[] = [];

  try {
    const shortlistsSnap = await db
      .collection('shops')
      .doc(shopId)
      .collection('curatedShortlists')
      .where('isActive', '==', true)
      .where('occasion', '==', 'shaadi')
      .limit(1)
      .get();

    if (!shortlistsSnap.empty) {
      const shortlist = shortlistsSnap.docs[0].data();
      const skuIds = (shortlist.skuIdsInOrder as string[]).slice(0, 6);

      for (const skuId of skuIds) {
        const skuDoc = await db
          .collection('shops')
          .doc(shopId)
          .collection('inventory')
          .doc(skuId)
          .get();

        if (skuDoc.exists) {
          const sku = skuDoc.data()!;
          curatedPreview.push({
            skuId,
            nameDevanagari: sku.nameDevanagari ?? sku.name ?? '',
            nameEnglish: sku.nameEnglish ?? sku.name ?? '',
            priceInr: sku.basePrice ?? 0,

async function seedFlagship(): Promise<void> {
  console.log(`[seed:flagship] Seeding ${SHOP_ID}...`);

  const batch = db.batch();

  // ---- 1. Shop doc ----
  seedShopDoc(batch, db, {
    shopId: SHOP_ID,
    brandName: 'Sunil Trading Company',
    brandNameDevanagari: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
    ownerUid: '', // no operator linked in customer-only context
    market: 'Harringtonganj, Ayodhya',
    activeFromDay: new Date('2003-01-01'),
  });
  console.log('  + shop doc');

  // ---- 2. Theme doc (matches ShopThemeTokens.sunilTradingCompanyDefault) ----
  batch.set(
    shopRef.collection('theme').doc('current'),
    {
      shopId: SHOP_ID,
      brandName: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
      brandNameEnglish: 'Sunil Trading Company',
      ownerName: 'à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾',
      taglineDevanagari: 'à¤ªà¥€à¤¢à¤¼à¤¿à¤¯à¥‹à¤‚ à¤•à¤¾ à¤­à¤°à¥‹à¤¸à¤¾, à¤†à¤œ à¤­à¥€',
      taglineEnglish: 'Generations of trust, even today',
      primaryColorHex: '#6B3410',
      primaryDeepColorHex: '#4A2308',
      secondaryColorHex: '#8B4513',
      accentColorHex: '#B8860B',
      accentGlowColorHex: '#D4A547',
      commitColorHex: '#7B1F1F',
      backgroundColorHex: '#FAF3E7',
      surfaceColorHex: '#FFFAF0',
      textPrimaryColorHex: '#1F1611',
      textOnPrimaryColorHex: '#FAF3E7',
      fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
      fontFamilyDevanagariBody: 'Mukta',
      fontFamilyEnglishDisplay: 'Fraunces',
      fontFamilyEnglishBody: 'EB Garamond',
      shopkeeperFaceUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=80',
      greetingVoiceNoteId: '', // no audio file uploaded yet
      city: 'Ayodhya',
      marketArea: 'Harringtonganj',
      establishedYear: 2003,
      whatsappNumberE164: '+919876543210',
      upiVpa: 'sunil@oksbi',
      gstNumber: null,
      bankAccountNumber: null,
      bankIfsc: null,
      bankAccountHolderName: null,
      bankBranch: null,
      version: 1,
      updatedAt: new Date(),
    },
    { merge: true },
  );
  console.log('  + theme/current');

  // ---- 3. Inventory: 6 SKUs (mostly iron/steel â€” Sunil bhaiya's specialty) ----
  const skus = [
    {
      skuId: SKU_GODREJ_4DOOR,
      name: 'Godrej Slimline 2-Door with Locker',
      nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤²à¤¿à¤®à¤²à¤¾à¤‡à¤¨ 2 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤²à¥‰à¤•à¤° à¤µà¤¾à¤²à¥€',
      description: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤•à¥€ à¤¸à¤¬à¤¸à¥‡ à¤œà¤¼à¥à¤¯à¤¾à¤¦à¤¾ à¤¬à¤¿à¤•à¤¨à¥‡ à¤µà¤¾à¤²à¥€ à¤…à¤²à¤®à¤¾à¤°à¥€ â€” à¤…à¤‚à¤¦à¤° à¤²à¥‰à¤•à¤°, 4 à¤¶à¥‡à¤²à¥à¤«à¤¼, à¤ªà¤¾à¤‰à¤¡à¤° à¤•à¥‹à¤Ÿà¥‡à¤¡ à¤«à¤¼à¤¿à¤¨à¤¿à¤¶à¥¤ 10 à¤¸à¤¾à¤² à¤•à¥€ à¤µà¤¾à¤°à¤‚à¤Ÿà¥€à¥¤',
      category: 'steel_almirah',
      material: 'steel',
      dimensions: { heightCm: 195, widthCm: 90, depthCm: 50 },
      basePrice: 24190,
      negotiableDownTo: 21500,
      occasionTags: ['shaadi', 'naya_ghar', 'replacement'],
      fallbackPhotoUrls: [
        'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
        'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
      ],
    },
    {
      skuId: SKU_STEEL_3DOOR_MIRROR,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/theme/shop_theme_tokens.g.dart -Pattern "greetingVoiceNoteId" -Context 3,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 422ms:

  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:31:      fontFamilyEnglishDisplay: 
json['fontFamilyEnglishDisplay'] as String,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:32:      fontFamilyEnglishBody: 
json['fontFamilyEnglishBody'] as String,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:33:      shopkeeperFaceUrl: json['shopkeeperFaceUrl'] as 
String,
> packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:34:      greetingVoiceNoteId: json['greetingVoiceNoteId'] 
as String,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:35:      city: json['city'] as String,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:36:      marketArea: json['marketArea'] as String,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:37:      establishedYear: (json['establishedYear'] as 
num).toInt(),
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:38:      whatsappNumberE164: json['whatsappNumberE164'] as 
String,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:70:      'fontFamilyEnglishDisplay': 
instance.fontFamilyEnglishDisplay,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:71:      'fontFamilyEnglishBody': 
instance.fontFamilyEnglishBody,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:72:      'shopkeeperFaceUrl': instance.shopkeeperFaceUrl,
> packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:73:      'greetingVoiceNoteId': 
instance.greetingVoiceNoteId,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:74:      'city': instance.city,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:75:      'marketArea': instance.marketArea,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:76:      'establishedYear': instance.establishedYear,
  packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart:77:      'whatsappNumberE164': instance.whatsappNumberE164,



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart | Select-Object -Skip 70 -First 60; Get-Content apps/shopkeeper_app/lib/app.dart | Select-Object -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:

    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          strings.settingsTitle,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('shops')
            .doc(shopId)
            .collection('theme')
            .doc('current')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: CircularProgressIndicator(color: YugmaColors.primary),
            );
          }

          final raw = snapshot.data!.data()!;
          // Normalize updatedAt timestamp
          if (raw['updatedAt'] is Timestamp) {
            raw['updatedAt'] =
                (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
          }
          final tokens = ShopThemeTokens.fromJson(raw);
          _populateFromTokens(tokens);

          return _buildSettings(context, tokens, shopId, strings);
        },
      ),
    );
  }

  Widget _buildSettings(
    BuildContext context,
    ShopThemeTokens tokens,
    String shopId,
    AppStrings strings,
  ) {
    return ListView(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      children: [
        // ---- Section 1: Shop Profile ----
        _sectionHeader(strings.settingsShopInfo),
        const SizedBox(height: YugmaSpacing.s2),
        _buildTextField(strings.settingsTaglineHindi, _taglineDevaController),
        const SizedBox(height: YugmaSpacing.s2),
        _buildTextField('Tagline (English)', _taglineEnController),
        const SizedBox(height: YugmaSpacing.s2),
        _buildTextField(strings.settingsGst, _gstController),
// =============================================================================
// ShopkeeperApp â€” MaterialApp.router root widget.
//
// Sprint 3 scope: wired with YugmaThemeExtension from ShopThemeTokens.
// Real ops screens (inventory, orders, chat, udhaar, settings, absence/
// presence) ship in subsequent sprints as S4.x stories.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'routes/router.dart';

/// Watches /shops/{shopId}/theme/current and maps to ShopThemeTokens.
/// Falls back to sunilTradingCompanyDefault() on any error or absence.
final shopThemeProvider = FutureProvider<ShopThemeTokens>((ref) async {
  final shopId = ref.read(shopIdProviderProvider).shopId;
  try {
    final doc = await FirebaseFirestore.instance
        .collection('shops')
        .doc(shopId)
        .collection('theme')
        .doc('current')
        .get();
    if (doc.exists && doc.data() != null) {
      final raw = doc.data()!;
      return ShopThemeTokens.fromJson(<String, dynamic>{
        ...raw,
        'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        'createdAt': _normalizeTimestamp(raw['createdAt']),
      });
    }
  } catch (_) {
    // fall through to default
  }
  return ShopThemeTokens.sunilTradingCompanyDefault();
});

/// Normalizes a Firestore Timestamp or DateTime to ISO8601 for Freezed.
Object? _normalizeTimestamp(Object? value) {
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is DateTime) return value.toIso8601String();
  return value;
}

class ShopkeeperApp extends ConsumerWidget {
  const ShopkeeperApp({super.key});


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "greetingVoiceNoteId" -n apps packages | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:57:    required this.greetingVoiceNoteId,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:103:      greetingVoiceNoteId: tokens.greetingVoiceNoteId,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:206:  final String greetingVoiceNoteId;
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:390:      greetingVoiceNoteId: greetingVoiceNoteId,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:449:      greetingVoiceNoteId:
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:450:          t < 0.5 ? greetingVoiceNoteId : other.greetingVoiceNoteId,
apps\marketing_site\src\lib\fetch_shop_content.ts:9://   - shops/{shopId}/voice_notes/{greetingVoiceNoteId}
apps\marketing_site\src\lib\fetch_shop_content.ts:181:  if (theme.greetingVoiceNoteId) {
apps\marketing_site\src\lib\fetch_shop_content.ts:185:        .file(`shops/${shopId}/voice_notes/${theme.greetingVoiceNoteId}.m4a`);
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:129:    required String greetingVoiceNoteId,
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:226:        greetingVoiceNoteId: 'vn_greeting_v1',
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:273:      greetingVoiceNoteId: '',
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:317:        greetingVoiceNoteId: 'vn_test_silence_1sec',
apps\customer_app\lib\routes\router.dart:165:                    data.themeTokens.greetingVoiceNoteId.isNotEmpty,
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:61:              raw['greetingVoiceNoteId'] as String? ?? '';
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:225:                  'greetingVoiceNoteId': '',
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:319:              'greetingVoiceNoteId': voiceNoteId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/routes/router.dart | Select-Object -Skip 140 -First 40; Get-Content packages/lib_core/lib/src/theme/shop_theme_tokens.dart | Select-Object -Skip 250 -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 539ms:
                  shopLifecycle: lifecycle,
                  dpdpRetentionUntil: data.shop.dpdpRetentionUntil,
                  strings: data.strings,
                  onFaqTap: () => context.push('/deactivation-faq'),
                );
              }

              // B1.9: Presence banner (defaults to available â€” hidden).
              final presenceBanner = PresenceBanner(
                presenceStatus: 'available',
                presenceMessage: '',
                strings: data.strings,
              );

              return BharosaLanding(
                onShortlistTap: (occasionTag) {
                  context.push('/shortlist/$occasionTag');
                },
                onGreetingPlay: () {},
                autoPlayGreeting: false,
                onPresenceVoiceNote: () {},
                previewShortlists: previews,
                strings: data.strings,
                hasGreetingVoiceNote:
                    data.themeTokens.greetingVoiceNoteId.isNotEmpty,
                greetingDurationSeconds: 0,
                currentLocaleCode: data.localeCode,
                onLocaleToggle: () {
                  ref
                      .read(onboardingControllerProvider.notifier)
                      .toggleLocale();
                },
                onRefresh: () async {
                  ref.invalidate(curatedShortlistsPreviewProvider);
                  ref.invalidate(allActiveSkusProvider);
                  await ref
                      .read(onboardingControllerProvider.notifier)
                      .refreshTheme();
                },
                onMyListTap: () => context.push('/draft'),
    return ShopThemeTokens(
      shopId: shopId,
      brandName: 'à¤¦à¥à¤•à¤¾à¤¨',
      brandNameEnglish: 'Shop',
      ownerName: 'à¤­à¥ˆà¤¯à¤¾',
      taglineDevanagari: '',
      taglineEnglish: '',
      primaryColorHex: '#6B3410',
      primaryDeepColorHex: '#4A2308',
      secondaryColorHex: '#8B4513',
      accentColorHex: '#B8860B',
      accentGlowColorHex: '#D4A547',
      commitColorHex: '#7B1F1F',
      backgroundColorHex: '#FAF3E7',
      surfaceColorHex: '#FFFAF0',
      textPrimaryColorHex: '#1F1611',
      textOnPrimaryColorHex: '#FAF3E7',
      fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
      fontFamilyDevanagariBody: 'Mukta',
      fontFamilyEnglishDisplay: 'Fraunces',
      fontFamilyEnglishBody: 'EB Garamond',
      shopkeeperFaceUrl: '',
      greetingVoiceNoteId: '',
      city: '',
      marketArea: '',
      establishedYear: 2024,
      whatsappNumberE164: '',
      upiVpa: '',
      gstNumber: null,
      version: 1,
      updatedAt: DateTime.utc(2024),
    );
  }

  // â”€â”€â”€ Synthetic shop_0 tenant â€” for cross-tenant integrity testing â”€â”€â”€
  //
  // Per ADR-012: this tenant is maintained continuously from day one
  // of v1 development. The colors are DELIBERATELY UGLY so any
  // accidental cross-tenant leakage is immediately visible in screenshots.
  // If shop_0 ever appears in a real screenshot, the bug is obvious.

  /// Synthetic shop_0 tenant defaults â€” deliberately ugly colors so any
  /// cross-tenant leakage is visually obvious. Used by the cross-tenant
  /// integrity test per ADR-012.
  static ShopThemeTokens syntheticShop0() => ShopThemeTokens(
        shopId: 'shop_0',
        brandName: 'TEST SHOP â€” DO NOT DISPLAY',
        brandNameEnglish: 'CROSS-TENANT INTEGRITY TEST TENANT',
        ownerName: 'shop_0_test_user',
        taglineDevanagari: 'à¤¯à¤¹ à¤¶à¥‹ à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹à¤¨à¤¾ à¤šà¤¾à¤¹à¤¿à¤',
        taglineEnglish: 'IF YOU SEE THIS, FILE A P0 BUG',
        primaryColorHex: '#FF00FF', // ugly magenta
        primaryDeepColorHex: '#CC00CC',
        secondaryColorHex: '#00FF00', // ugly green
        accentColorHex: '#FFFF00', // ugly yellow
        accentGlowColorHex: '#FFFF66',
        commitColorHex: '#00FFFF', // ugly cyan
        backgroundColorHex: '#FF00FF',
        surfaceColorHex: '#FFFF00',
        textPrimaryColorHex: '#000000',
        textOnPrimaryColorHex: '#FFFFFF',
        fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
        fontFamilyDevanagariBody: 'Mukta',
        fontFamilyEnglishDisplay: 'Fraunces',
        fontFamilyEnglishBody: 'EB Garamond',
        shopkeeperFaceUrl: '',
        greetingVoiceNoteId: 'vn_test_silence_1sec',
        city: 'TEST',
        marketArea: 'TEST',
        establishedYear: 2026,
        whatsappNumberE164: '+10000000000',
        upiVpa: 'test@test',
        gstNumber: null,
        bankAccountNumber: '0000000000',
        bankIfsc: 'TEST0000000',
        bankAccountHolderName: 'TEST SHOP OWNER',
        bankBranch: 'TEST BRANCH',
        version: 1,
        updatedAt: DateTime(2026, 4, 11),
      );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'tools/src/seed_prod_catalog.ts'; "'$lines=Get-Content $path; for($i=160;$i -le 185;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 465ms:
 160: const SYSTEM_EMAIL_DOMAIN_SUFFIXES = [
 161:   '@yugma-dukaan-test.local',
 162:   '@yugma-dukaan-dev.local',
 163:   '@yugmalabs.ai',
 164: ];
 165: 
 166: function isSystemValue(v: string): boolean {
 167:   if (!v || v === '') return true;
 168:   if (SYSTEM_EMAIL_DOMAIN_SUFFIXES.some((s) => v.endsWith(s))) return true;
 169:   if (SYSTEM_VALUE_PREFIXES.some((p) => v.startsWith(p))) return true;
 170:   return false;
 171: }
 172: 
 173: interface SkipDecision {
 174:   skip: boolean;
 175:   reason: string;
 176: }
 177: 
 178: // Fields that reference voice-note documents excluded from seeding.
 179: // When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
 180: // docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
 181: // references would dangle. Strip them from copied docs instead of skipping.
 182: const VOICE_NOTE_REF_FIELDS = new Set([
 183:   'voiceNoteIds',
 184:   'greetingVoiceNoteId',
 185:   'greetingVoiceNote',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/marketing_site/src/layouts/BaseLayout.astro -Pattern "font-weight|700|600|500|bold" -Context 0,0 | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 579ms:

apps\marketing_site\src\layouts\BaseLayout.astro:37:        font-weight: 400;
apps\marketing_site\src\layouts\BaseLayout.astro:44:        font-weight: 400;
apps\marketing_site\src\layouts\BaseLayout.astro:51:        font-weight: 500;
apps\marketing_site\src\layouts\BaseLayout.astro:58:        font-weight: 400;
apps\marketing_site\src\layouts\BaseLayout.astro:65:        font-weight: 500;
apps\marketing_site\src\layouts\BaseLayout.astro:72:        font-weight: 400;
apps\marketing_site\src\layouts\BaseLayout.astro:79:        font-weight: 400;
apps\marketing_site\src\layouts\BaseLayout.astro:175:        font-weight: 600;
apps\marketing_site\src\layouts\BaseLayout.astro:228:        font-weight: 400;
apps\marketing_site\src\layouts\BaseLayout.astro:236:        font-weight: 400;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'apps/customer_app/lib/features/orders/invoice_fonts.dart'; "'$lines=Get-Content $path; for($i=55;$i -le 73;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 456ms:
  55:   static Future<InvoiceFonts> loadFromBundle() async {
  56:     final tiroBytes = await rootBundle.load(_tiroPath);
  57:     final muktaBytes = await rootBundle.load(_muktaPath);
  58:     final dmMonoBytes = await rootBundle.load(_dmMonoPath);
  59: 
  60:     final tiro = pw.Font.ttf(tiroBytes);
  61:     final mukta = pw.Font.ttf(muktaBytes);
  62:     final dmMono = pw.Font.ttf(dmMonoBytes);
  63: 
  64:     return InvoiceFonts(
  65:       devaDisplay: tiro,
  66:       devaBody: mukta,
  67:       // Mukta is reused for the italic role â€” the `pdf` package supports
  68:       // synthetic italic via TextStyle.fontStyle, and Mukta has no true
  69:       // italic variant on Google Fonts. The signature is the only italic
  70:       // surface in the receipt template.
  71:       devaBodyItalic: mukta,
  72:       mono: dmMono,
  73:     );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem apps/customer_app -Directory | Select-Object Name; Get-ChildItem apps/shopkeeper_app -Directory | Select-Object Name' in C:\Alok\Business Projects\Almira-Project
 succeeded in 443ms:

Name      
----      
.dart_tool
.idea     
android   
build     
ios       
lib       
test      
.dart_tool
.idea     
android   
build     
ios       
lib       
test      



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path docs/legal/terms-of-service-v0.1.md; Get-ChildItem docs/legal | Select-Object Name' in C:\Alok\Business Projects\Almira-Project
 succeeded in 547ms:
True

Name                                 
----                                 
dpdp-consent-notice-v0.1.md          
play-store-listing-v0.1.md           
privacy-policy-v0.1.md               
shopkeeper-play-store-listing-v0.2.md
terms-of-service-v0.1.md             



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 361ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/runbook/prod_catalog_seed.md -Pattern "voice|greeting|theme" -Context 1,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:

  docs\runbook\prod_catalog_seed.md:3:Routine operation: copy catalog collections (inventory, curatedShortlists,
> docs\runbook\prod_catalog_seed.md:4:theme, golden_hour_photos metadata) from a source env
  docs\runbook\prod_catalog_seed.md:5:(dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.
  docs\runbook\prod_catalog_seed.md:6:
  docs\runbook\prod_catalog_seed.md:10:>
> docs\runbook\prod_catalog_seed.md:11:> **voiceNotes are NOT seeded** — voice-note docs may contain customer/project
  docs\runbook\prod_catalog_seed.md:12:> references, attachment IDs, and optional transcripts that are not safe to
> docs\runbook\prod_catalog_seed.md:13:> copy wholesale. Voice note references (`voiceNoteIds`, `greetingVoiceNoteId`)
> docs\runbook\prod_catalog_seed.md:14:> are stripped from seeded inventory/theme docs. Operators must record and
> docs\runbook\prod_catalog_seed.md:15:> upload voice notes directly in the prod environment via the Shopkeeper app.
  docs\runbook\prod_catalog_seed.md:16:
  docs\runbook\prod_catalog_seed.md:17:---
  docs\runbook\prod_catalog_seed.md:29:- Dest env is `yugma-dukaan-prod` AND that project currently has zero docs
> docs\runbook\prod_catalog_seed.md:30:  in `/shops/{shopId}/{inventory,curatedShortlists,theme,golden_hour_photos}`,
  docs\runbook\prod_catalog_seed.md:31:  OR an explicit decision has been logged to overwrite existing prod docs.
  docs\runbook\prod_catalog_seed.md:32:
  docs\runbook\prod_catalog_seed.md:66:                                                / curatedShortlists / shaadi
> docs\runbook\prod_catalog_seed.md:67:                                                / theme / current
  docs\runbook\prod_catalog_seed.md:68:                                                / golden_hour_photos / gh-...
  docs\runbook\prod_catalog_seed.md:69:```
  docs\runbook\prod_catalog_seed.md:76:- A spot-check of three SKU docs matches the dev source.
> docs\runbook\prod_catalog_seed.md:77:- Theme doc colors match the locked `frontend-design-bundle` palette
  docs\runbook\prod_catalog_seed.md:78:  (no `#FF00FF` / synthetic-shop sentinel values).
  docs\runbook\prod_catalog_seed.md:79:



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "voiceNoteIds|greetingVoiceNote" packages/lib_core/lib/src/models -n; rg "voiceNoteIds" -n packages apps | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 502ms:
packages/lib_core/lib/src/models\inventory_sku.dart:132:    @Default(<String>[]) List<String> voiceNoteIds,
packages/lib_core/lib/src/models\inventory_sku.dart:162:  bool get hasVoiceNote => voiceNoteIds.isNotEmpty;
packages\lib_core\test\models\sprint3_models_test.dart:201:        voiceNoteIds: const <String>['vn_01'],
packages\lib_core\lib\src\repositories\voice_note_repo.dart:87:  /// `InventorySku.voiceNoteIds` into actual VoiceNote objects.
packages\lib_core\lib\src\repositories\voice_note_repo.dart:89:  Future<List<VoiceNote>> getByIds(List<String> voiceNoteIds) async {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:90:    if (voiceNoteIds.isEmpty) return const <VoiceNote>[];
packages\lib_core\lib\src\repositories\voice_note_repo.dart:91:    if (voiceNoteIds.length > 10) {
packages\lib_core\lib\src\repositories\voice_note_repo.dart:99:          .where(FieldPath.documentId, whereIn: voiceNoteIds)
packages\lib_core\lib\src\repositories\voice_note_repo.dart:109:      return voiceNoteIds
packages\lib_core\lib\src\models\inventory_sku.dart:132:    @Default(<String>[]) List<String> voiceNoteIds,
packages\lib_core\lib\src\models\inventory_sku.dart:162:  bool get hasVoiceNote => voiceNoteIds.isNotEmpty;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/marketing_site/src/layouts/BaseLayout.astro -Pattern "--font" -Context 0,1' in C:\Alok\Business Projects\Almira-Project
 succeeded in 479ms:

> apps\marketing_site\src\layouts\BaseLayout.astro:112:        --font-deva-display: 'Tiro Devanagari Hindi', serif;
> apps\marketing_site\src\layouts\BaseLayout.astro:113:        --font-deva-body: 'Mukta', sans-serif;
> apps\marketing_site\src\layouts\BaseLayout.astro:114:        --font-en-display: 'Fraunces', serif;
> apps\marketing_site\src\layouts\BaseLayout.astro:115:        --font-en-body: 'EB Garamond', serif;
> apps\marketing_site\src\layouts\BaseLayout.astro:116:        --font-mono: 'DM Mono', monospace;
  apps\marketing_site\src\layouts\BaseLayout.astro:117:
> apps\marketing_site\src\layouts\BaseLayout.astro:147:        font-family: var(--font-deva-body);
  apps\marketing_site\src\layouts\BaseLayout.astro:148:        background-color: var(--color-background);
> apps\marketing_site\src\layouts\BaseLayout.astro:173:        font-family: var(--font-deva-body);
  apps\marketing_site\src\layouts\BaseLayout.astro:174:        font-size: 1rem;
> apps\marketing_site\src\layouts\BaseLayout.astro:226:        font-family: var(--font-deva-display);
  apps\marketing_site\src\layouts\BaseLayout.astro:227:        font-size: 1.75rem;
> apps\marketing_site\src\layouts\BaseLayout.astro:234:        font-family: var(--font-en-display);
  apps\marketing_site\src\layouts\BaseLayout.astro:235:        font-size: 0.9rem;
> apps\marketing_site\src\layouts\BaseLayout.astro:273:        font-family: var(--font-deva-body);
  apps\marketing_site\src\layouts\BaseLayout.astro:274:        font-size: 0.85rem;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/shop_theme_tokens.dart | Select-Object -Skip 120 -First 70' in C:\Alok\Business Projects\Almira-Project
 succeeded in 557ms:
    /// Cloudinary public ID OR Cloud Storage path for shopkeeper face.
    /// Empty string triggers the D4 Devanagari-initial fallback per
    /// frontend-design-bundle.
    required String shopkeeperFaceUrl,

    /// Cloud Storage path fragment for the greeting voice note.
    /// Format: `{voiceNoteId}` â€” the full path is constructed via
    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
    required String greetingVoiceNoteId,

    // â”€â”€â”€ Identity â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

    /// City the shop is located in (e.g., "Ayodhya").
    required String city,

    /// Market area / neighborhood (e.g., "Harringtonganj").
    required String marketArea,

    /// Year the shop was established.
    required int establishedYear,

    /// E.164 WhatsApp number for wa.me deep links.
    required String whatsappNumberE164,

    /// UPI VPA for payment intents (e.g., "shopkeeper@oksbi").
    required String upiVpa,

    /// GST registration number (nullable â€” not every shop has one).
    required String? gstNumber,

    // â”€â”€â”€ Bank details (C3.7 â€” nullable, hidden if absent) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    /// Bank account number for direct transfer. Null = option hidden.
    String? bankAccountNumber,

    /// IFSC code.
    String? bankIfsc,

    /// Account holder name (may differ from brandName).
    String? bankAccountHolderName,

    /// Bank branch name.
    String? bankBranch,

    // â”€â”€â”€ Versioning (for cache invalidation) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

    /// Bumped on every Settings save by the shopkeeper.
    /// Customer app re-fetches if local cached version != Firestore version.
    required int version,

    /// Server timestamp of last write.
    required DateTime updatedAt,
  }) = _ShopThemeTokens;

  /// JSON round-trip for Firestore serialization.
  factory ShopThemeTokens.fromJson(Map<String, dynamic> json) =>
      _$ShopThemeTokensFromJson(json);

  // â”€â”€â”€ Default tokens for SUNIL TRADING COMPANY (the flagship) â”€â”€â”€â”€â”€â”€â”€
  //
  // These are the working defaults shipped in the app binary as a
  // fallback. The runtime app fetches the live document from Firestore
  // and overrides these on first successful read.
  //
  // Per Brief v1.4 Â§1: "Sunil Trading Company (à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€)
  // â€” a real multi-generational almirah shop in Ayodhya's
  // Harringtonganj market"

  /// Compile-time defaults for the flagship Sunil Trading Company shop.
  /// Used as fallback when Firestore is unreachable on first launch.
  ///

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/src/kill_switch.ts -Pattern "featureFlags|runtime|killSwitchActive|firestoreWritesBlocked" -Context 2,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 427ms:

  functions\src\kill_switch.ts:28:// Test coverage: see `functions/test/kill_switch.test.ts`. The critical
  functions\src\kill_switch.ts:29:// invariant is that 100% threshold writes the kill-switch flags to every
> functions\src\kill_switch.ts:30:// active shop's `featureFlags/runtime` document within the function's
  functions\src\kill_switch.ts:31:// 60-second timeout, honoring the PRD I6.7 AC #7 <5s client-propagation
  functions\src\kill_switch.ts:32:// contract transitively via the onSnapshot listeners already shipped in
  functions\src\kill_switch.ts:33:// Phase 1.3.
  functions\src\kill_switch.ts:37://   - 2026-04-11 rollback: clean
  functions\src\kill_switch.ts:38://   - 2026-04-12 redeploy with --force: successful
> functions\src\kill_switch.ts:39://   - 2026-04-12 follow-up redeploy: refresh runtime credentials post 
datastore.user IAM grant
  functions\src\kill_switch.ts:40://   - 2026-04-12 Firestore region migration: nam5 → asia-south1 (Mumbai). DB 
deleted + recreated, rules redeployed, I6.8 sanity-tested clean.
  functions\src\kill_switch.ts:41:// =============================================================================
  functions\src\kill_switch.ts:42:
  functions\src\kill_switch.ts:63:}
  functions\src\kill_switch.ts:64:
> functions\src\kill_switch.ts:65:/// Canonical runtime-flags document path per Phase 1.3
  functions\src\kill_switch.ts:66:/// `KillSwitchListener` contract. Matches the deployed
> functions\src\kill_switch.ts:67:/// `firestore.rules:featureFlags` sub-collection scope.
> functions\src\kill_switch.ts:68:const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
> functions\src\kill_switch.ts:69:const RUNTIME_FLAGS_DOC_ID = 'runtime';
  functions\src\kill_switch.ts:70:
  functions\src\kill_switch.ts:71:/// Audit log path for budget alert history.
  functions\src\kill_switch.ts:72:const AUDIT_COLLECTION = 'system';
  functions\src\kill_switch.ts:86:///   - At ≥50% threshold: logs warning + (future) FCM notification to operators
  functions\src\kill_switch.ts:87:///   - At ≥100% threshold: flips the kill-switch flags in every active
> functions\src\kill_switch.ts:88:///     shop's `featureFlags/runtime` document:
> functions\src\kill_switch.ts:89:///       - killSwitchActive → true
  functions\src\kill_switch.ts:90:///       - cloudinaryUploadsBlocked → true
> functions\src\kill_switch.ts:91:///       - firestoreWritesBlocked → true
  functions\src\kill_switch.ts:92:///       - otpAtCommitEnabled → false
  functions\src\kill_switch.ts:93:///       - authProviderStrategy → 'upi_only'
  functions\src\kill_switch.ts:94:///       - updatedAt → serverTimestamp
  functions\src\kill_switch.ts:216:}
  functions\src\kill_switch.ts:217:
> functions\src\kill_switch.ts:218:/// Iterate every active shop and flip its `featureFlags/runtime` flags to
  functions\src\kill_switch.ts:219:/// the kill-switch state. Uses a write batch per 500-shop chunk to respect
  functions\src\kill_switch.ts:220:/// Firestore's batch size limit.
  functions\src\kill_switch.ts:221:///
  functions\src\kill_switch.ts:243:    for (const shopDoc of chunk) {
  functions\src\kill_switch.ts:244:      const flagsRef = shopDoc.ref
> functions\src\kill_switch.ts:245:        .collection(RUNTIME_FLAGS_SUBCOLLECTION)
> functions\src\kill_switch.ts:246:        .doc(RUNTIME_FLAGS_DOC_ID);
  functions\src\kill_switch.ts:247:      batch.set(
  functions\src\kill_switch.ts:248:        flagsRef,
  functions\src\kill_switch.ts:249:        {
> functions\src\kill_switch.ts:250:          killSwitchActive: true,
  functions\src\kill_switch.ts:251:          cloudinaryUploadsBlocked: true,
> functions\src\kill_switch.ts:252:          firestoreWritesBlocked: true,
  functions\src\kill_switch.ts:253:          otpAtCommitEnabled: false,
  functions\src\kill_switch.ts:254:          authProviderStrategy: 'upi_only',
  functions\src\kill_switch.ts:255:          updatedAt: admin.firestore.FieldValue.serverTimestamp(),



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/kill_switch.ts | Select-Object -Skip 228 -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "firestoreWritesBlocked|cloudinaryUploadsBlocked|authProviderStrategy|otpAtCommitEnabled|killSwitchActive" -n packages apps functions/src | Select-Object -First 240' in C:\Alok\Business Projects\Almira-Project
 succeeded in 462ms:
functions/src\kill_switch.ts:89:///       - killSwitchActive → true
functions/src\kill_switch.ts:90:///       - cloudinaryUploadsBlocked → true
functions/src\kill_switch.ts:91:///       - firestoreWritesBlocked → true
functions/src\kill_switch.ts:92:///       - otpAtCommitEnabled → false
functions/src\kill_switch.ts:93:///       - authProviderStrategy → 'upi_only'
functions/src\kill_switch.ts:250:          killSwitchActive: true,
functions/src\kill_switch.ts:251:          cloudinaryUploadsBlocked: true,
functions/src\kill_switch.ts:252:          firestoreWritesBlocked: true,
functions/src\kill_switch.ts:253:          otpAtCommitEnabled: false,
functions/src\kill_switch.ts:254:          authProviderStrategy: 'upi_only',
functions/src\phone_auth_quota_monitor.ts:12://   80% of 10k/mo: flip authProviderStrategy → 'msg91' for that shop only.
functions/src\phone_auth_quota_monitor.ts:13://   95% of 10k/mo: also flip otpAtCommitEnabled → false for that shop only.
functions/src\phone_auth_quota_monitor.ts:105:        authProviderStrategy: 'msg91',
functions/src\phone_auth_quota_monitor.ts:106:        otpAtCommitEnabled: false,
functions/src\phone_auth_quota_monitor.ts:111:        authProviderStrategy: 'msg91',
functions/src\media_cost_monitor.ts:9://     - At 100%: flip cloudinaryUploadsBlocked = true in featureFlags/runtime
functions/src\media_cost_monitor.ts:13://     - At 100%: flip cloudinaryUploadsBlocked = true in featureFlags/runtime
functions/src\media_cost_monitor.ts:139:    // Flip cloudinaryUploadsBlocked for shops at 100%.
functions/src\media_cost_monitor.ts:158:              cloudinaryUploadsBlocked: true,
functions/src\multi_tenant_audit.ts:206:      // Flip firestoreWritesBlocked on every active shop so writes stop while
functions/src\multi_tenant_audit.ts:238:/// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
functions/src\multi_tenant_audit.ts:261:          killSwitchActive: true,
functions/src\multi_tenant_audit.ts:262:          firestoreWritesBlocked: true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:9://   - Master killSwitchActive implies all sub-kills (cloudinary, firestore)
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:57:        expect(listener.authProviderStrategy, equals('firebase'));
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:76:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:99:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:111:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:148:          'killSwitchActive': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:149:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:150:          'firestoreWritesBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:151:          'authProviderStrategy': 'firebase',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:154:          'otpAtCommitEnabled': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:172:            .set(<String, dynamic>{'cloudinaryUploadsBlocked': true});
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:190:      test('flipping cloudinaryUploadsBlocked in Firestore updates current',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:194:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:203:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:215:      test('master killSwitchActive implies cloudinary AND firestore blocked',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:219:          'killSwitchActive': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:220:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:221:          'firestoreWritesBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:245:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:255:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:260:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:261:          'firestoreWritesBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:269:        expect(emitted.last.firestoreWritesBlocked, isTrue);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:270:        expect(emitted.last.cloudinaryUploadsBlocked, isFalse);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:277:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:291:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:308:      test('doc with only cloudinaryUploadsBlocked set — others use defaults',
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:311:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:319:        expect(listener.authProviderStrategy, equals('firebase'));
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:342:          'cloudinaryUploadsBlocked': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:356:          'cloudinaryUploadsBlocked': false,
packages\lib_core\test\adapters\media_store_default_test.dart:119:        'throws MediaStoreErrorCode.killSwitchActive when kill-switch probe returns true',
packages\lib_core\test\adapters\media_store_default_test.dart:137:                MediaStoreErrorCode.killSwitchActive,
packages\lib_core\test\adapters\media_store_default_test.dart:165:            expect(e.code, MediaStoreErrorCode.killSwitchActive);
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:181:              CommsChannelErrorCode.killSwitchActive,
packages\lib_core\README.md:82:- **Firestore `onSnapshot`** (`kill_switch_listener.dart`) — real-time billable kill-switch flags at `/shops/{shopId}/featureFlags/runtime`: `killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`.
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:105:        CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:177:        CommsChannelErrorCode.killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel.dart:109:  killSwitchActive,
packages\lib_core\lib\src\adapters\comms_channel.dart:179:  ///   - [CommsChannelErrorCode.killSwitchActive]
packages\lib_core\lib\src\adapters\media_store.dart:123:  killSwitchActive,
packages\lib_core\lib\src\adapters\media_store.dart:182:  ///   - [MediaStoreErrorCode.killSwitchActive] — `cloudinary_uploads_blocked` is true
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:83:        MediaStoreErrorCode.killSwitchActive,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:43:    @Default(false) bool killSwitchActive,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:47:    @Default(false) bool cloudinaryUploadsBlocked,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:51:    @Default(false) bool firestoreWritesBlocked,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:59:    @Default('firebase') String authProviderStrategy,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:73:    @Default(true) bool otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\remote_config_loader.dart:38:    FeatureFlags.otpAtCommitEnabled: true,
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:136:  bool get isKillSwitchActive => _current.killSwitchActive;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:139:  /// Returns true if the master kill-switch is on OR `cloudinaryUploadsBlocked`
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:142:      _current.killSwitchActive || _current.cloudinaryUploadsBlocked;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:147:      _current.killSwitchActive || _current.firestoreWritesBlocked;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:151:  String get authProviderStrategy => _current.authProviderStrategy;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:162:  bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:204:              'killSwitch=${_current.killSwitchActive} '
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:205:              'cloudinary=${_current.cloudinaryUploadsBlocked} '
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:206:              'firestore=${_current.firestoreWritesBlocked}',
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:22:  String get authProviderStrategy =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:23:      _remoteConfig.getString(FeatureFlags.authProviderStrategy);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:36:  bool get otpAtCommitEnabled =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:37:      _remoteConfig.getBool(FeatureFlags.otpAtCommitEnabled);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:48:  bool get killSwitchActive =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:49:      _remoteConfig.getBool(FeatureFlags.killSwitchActive);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:50:  bool get cloudinaryUploadsBlocked =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:51:      _remoteConfig.getBool(FeatureFlags.cloudinaryUploadsBlocked);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:52:  bool get firestoreWritesBlocked =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:53:      _remoteConfig.getBool(FeatureFlags.firestoreWritesBlocked);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:63:    this.authProviderStrategy = 'firebase',
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:68:    this.otpAtCommitEnabled = true,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:73:    this.killSwitchActive = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:74:    this.cloudinaryUploadsBlocked = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:75:    this.firestoreWritesBlocked = false,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:80:  String authProviderStrategy;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:90:  bool otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:100:  bool killSwitchActive;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:102:  bool cloudinaryUploadsBlocked;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:104:  bool firestoreWritesBlocked;
packages\lib_core\lib\src\feature_flags\feature_flags.dart:14:  static const String authProviderStrategy = 'auth_provider_strategy';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:35:  static const String otpAtCommitEnabled = 'otp_at_commit_enabled';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:57:  static const String killSwitchActive = 'kill_switch_active';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:59:  static const String cloudinaryUploadsBlocked = 'cloudinary_uploads_blocked';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:60:  static const String firestoreWritesBlocked = 'firestore_writes_blocked';
apps\customer_app\lib\features\project\commit_controller.dart:9://   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
apps\customer_app\lib\features\project\commit_controller.dart:131:    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
apps\customer_app\lib\features\project\commit_controller.dart:132:    // For Walking Skeleton, otpAtCommitEnabled defaults to true via

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "firestoreWritesBlocked|killSwitchActive" firestore.rules packages/lib_core/lib/src/feature_flags -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 500ms:
packages/lib_core/lib/src/feature_flags\runtime_feature_flags.dart:43:    @Default(false) bool killSwitchActive,
packages/lib_core/lib/src/feature_flags\runtime_feature_flags.dart:51:    @Default(false) bool firestoreWritesBlocked,
packages/lib_core/lib/src/feature_flags\feature_flags.dart:57:  static const String killSwitchActive = 'kill_switch_active';
packages/lib_core/lib/src/feature_flags\feature_flags.dart:60:  static const String firestoreWritesBlocked = 'firestore_writes_blocked';
packages/lib_core/lib/src/feature_flags\kill_switch_listener.dart:136:  bool get isKillSwitchActive => _current.killSwitchActive;
packages/lib_core/lib/src/feature_flags\kill_switch_listener.dart:142:      _current.killSwitchActive || _current.cloudinaryUploadsBlocked;
packages/lib_core/lib/src/feature_flags\kill_switch_listener.dart:147:      _current.killSwitchActive || _current.firestoreWritesBlocked;
packages/lib_core/lib/src/feature_flags\kill_switch_listener.dart:204:              'killSwitch=${_current.killSwitchActive} '
packages/lib_core/lib/src/feature_flags\kill_switch_listener.dart:206:              'firestore=${_current.firestoreWritesBlocked}',
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:48:  bool get killSwitchActive =>
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:49:      _remoteConfig.getBool(FeatureFlags.killSwitchActive);
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:52:  bool get firestoreWritesBlocked =>
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:53:      _remoteConfig.getBool(FeatureFlags.firestoreWritesBlocked);
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:73:    this.killSwitchActive = false,
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:75:    this.firestoreWritesBlocked = false,
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:100:  bool killSwitchActive;
packages/lib_core/lib/src/feature_flags\feature_flag_service.dart:104:  bool firestoreWritesBlocked;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart | Select-Object -Skip 130 -First 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
  /// riverpod_generator providers in the app layer) that need to rebuild
  /// UI when a flag flips (e.g., showing a "à¤…à¤­à¥€ upload à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹ à¤°à¤¹à¤¾" banner).
  Stream<RuntimeFeatureFlags> get stream => _controller.stream;

  /// Synchronous probe for the master kill-switch.
  bool get isKillSwitchActive => _current.killSwitchActive;

  /// Synchronous probe used by `MediaStoreCloudinaryFirebase.uploadCatalogImage`.
  /// Returns true if the master kill-switch is on OR `cloudinaryUploadsBlocked`
  /// is specifically set â€” master kill implies all sub-kills.
  bool get isCloudinaryBlocked =>
      _current.killSwitchActive || _current.cloudinaryUploadsBlocked;

  /// Synchronous probe used by `CommsChannelFirestore.sendText` /
  /// `sendVoiceNote`. Master kill implies all sub-kills.
  bool get isFirestoreBlocked =>
      _current.killSwitchActive || _current.firestoreWritesBlocked;

  /// Current auth provider strategy. Consumed by AuthProviderFactory on
  /// rebuild. Defaults to `firebase` before first snapshot.
  String get authProviderStrategy => _current.authProviderStrategy;

  /// Current comms channel strategy. Consumed by CommsChannelFactory on
  /// rebuild. Defaults to `firestore` before first snapshot.
  String get commsChannelStrategy => _current.commsChannelStrategy;

  /// Current media store strategy. Consumed by MediaStoreFactory on
  /// rebuild. Defaults to `cloudinary_firebase` before first snapshot.
  String get mediaStoreStrategy => _current.mediaStoreStrategy;

  /// Current OTP-at-commit flag. R12 kill-switch.
  bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Start listening. MUST be called before any adapter probe relies on
  /// the listener's state (though the probes are safe to call before start;
  /// they just return [RuntimeFeatureFlags.safeDefaults]).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/src/kill_switch.ts -Pattern "shopLifecycle" -Context 2,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 387ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/runbook/multi_tenant_breach_response.md -Pattern "operator|shop_0|breach" -Context 1,2 | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 481ms:

> docs\runbook\multi_tenant_breach_response.md:1:# Multi-tenant breach incident response runbook
  docs\runbook\multi_tenant_breach_response.md:2:
> docs\runbook\multi_tenant_breach_response.md:3:> When data from one shop leaks into another shop's view, OR a client 
of shop A successfully writes/reads shop B's data. The cross-tenant invariant is the load-bearing security claim of 
the platform — a real breach is a P0.
  docs\runbook\multi_tenant_breach_response.md:4:
  docs\runbook\multi_tenant_breach_response.md:5:---
  docs\runbook\multi_tenant_breach_response.md:8:
> docs\runbook\multi_tenant_breach_response.md:9:The platform's strongest single claim is per-shop isolation: every 
Firestore document has a `shopId` field, every read/write is gated by `shopIdMatches()` + `isShopOperator()` / 
`isCustomerOf()` rule helpers, and the cross-tenant integrity test (`tools/src/cross_tenant_integrity.test.ts`) runs 
on every PR with no path filter (ADR-012).
  docs\runbook\multi_tenant_breach_response.md:10:
> docs\runbook\multi_tenant_breach_response.md:11:**A breach means one of those layers failed.** Possible failure 
modes:
  docs\runbook\multi_tenant_breach_response.md:12:
  docs\runbook\multi_tenant_breach_response.md:13:1. **Rule layer:** a new collection was added without proper 
`shopId` gating, OR a helper function was misused (e.g., `isSignedIn()` where `isShopMember(shopId)` was meant).
  docs\runbook\multi_tenant_breach_response.md:23:|---|---|
> docs\runbook\multi_tenant_breach_response.md:24:| **`multiTenantAudit` weekly run** | Sun 03:00 IST writes 
`/system/audit_results/{date}/summary` with `violationCount > 0` (`shopId_mismatch` / `shop_0_missing` / 
`shop_0_mutated`). |
> docs\runbook\multi_tenant_breach_response.md:25:| **FCM push to operators** | Prod-readiness A11 wires 
`sendBreachAlert()` to fire on every violation. Operators receive a "Yugma Dukaan: cross-tenant breach detected" 
notification with violation count. The page lands on every operator FCM token across the affected shops. |
> docs\runbook\multi_tenant_breach_response.md:26:| **`/system/breach_alerts/history/{auto}`** | Audit row written by 
`breach_notifier.ts` for every dispatched alert. Carries `violationCount`, `violations[]` (capped at 100), `shopIds`, 
`tokensSent`, `tokensFailed`. Use this to confirm the page actually went out and to whom. |
> docs\runbook\multi_tenant_breach_response.md:27:| **Auto kill-switch flip (>10 violations)** | Systemic breaches 
automatically flip `firestoreWritesBlocked: true` + `killSwitchActive: true` on every active shop's 
`/shops/{shopId}/featureFlags/runtime` doc, attributed `updatedByUid: 'system_multi_tenant_audit'` (distinguishes from 
a budget-driven flip whose UID is `system_kill_switch`). Apps go read-only within ~5s. |
  docs\runbook\multi_tenant_breach_response.md:28:| **CI gate failure** | `ci-cross-tenant-test.yml` fails on a PR 
(the gate is no-path-filter). |
  docs\runbook\multi_tenant_breach_response.md:29:| **Customer / shopkeeper report** | "I see a customer/order/almirah 
that isn't ours." Treat as immediate P0 until disproven. |
> docs\runbook\multi_tenant_breach_response.md:30:| **Firestore console manual review** | Operator notices anomalous 
data. |
  docs\runbook\multi_tenant_breach_response.md:31:
> docs\runbook\multi_tenant_breach_response.md:32:Drift §15.3.I (auto-paging gap) is **resolved as of prod-readiness 
Phase A gate A11**. The previous manual-Sunday-check workaround is no longer required — paging is automatic. Operators 
must, however, register their FCM token on the shopkeeper_app for the push to land (drift MT-2 / §15.2.L tracks the 
customer-side registration gap; operator-side registration ships with the standard auth flow).
  docs\runbook\multi_tenant_breach_response.md:33:
  docs\runbook\multi_tenant_breach_response.md:34:---
  docs\runbook\multi_tenant_breach_response.md:41:| **P1 — same-day** | Audit script flagged `shopId_mismatch` on a 
non-PII collection (e.g., `voiceNotes` with wrong `shopId`). |
> docs\runbook\multi_tenant_breach_response.md:42:| **P2 — next-day** | Synthetic shop_0 mutation detected (someone 
wrote to it — synthetic must stay pristine). |
  docs\runbook\multi_tenant_breach_response.md:43:| **P3 — review** | CI test fails on a PR but the change wasn't 
merged. Block merge, fix the rule, no real-data risk. |
  docs\runbook\multi_tenant_breach_response.md:44:
> docs\runbook\multi_tenant_breach_response.md:45:DPDP Act 2023 mandates **breach notification within 72 hours** to 
the Data Protection Board for any PII breach affecting data principals. P0 timer starts at the moment of confirmation.
  docs\runbook\multi_tenant_breach_response.md:46:
  docs\runbook\multi_tenant_breach_response.md:47:---
  docs\runbook\multi_tenant_breach_response.md:52:
> docs\runbook\multi_tenant_breach_response.md:53:Identify the breach surface:
  docs\runbook\multi_tenant_breach_response.md:54:
  docs\runbook\multi_tenant_breach_response.md:55:- **Read leak:** the offending client successfully READ another 
shop's data. Stop further reads:
  docs\runbook\multi_tenant_breach_response.md:56:  - Firestore console → `/shops/{shopId}/featureFlags/runtime` → set 
`firestoreWritesBlocked: true` AND `killSwitchActive: true` for the AFFECTED shop. This freezes apps without nuking 
the audit trail.
> docs\runbook\multi_tenant_breach_response.md:57:  - If the read was via a Cloud Function with Admin SDK, deploy an 
empty version of the function to disable it: `firebase deploy --only functions:{name} --project {env}` after replacing 
the function body with `throw new Error('disabled pending breach review')`.
  docs\runbook\multi_tenant_breach_response.md:58:
  docs\runbook\multi_tenant_breach_response.md:59:- **Write leak:** a doc with the wrong `shopId` exists. **Don't 
delete it yet** — it's evidence. Read the doc, screenshot/export the data, then continue diagnosis.
  docs\runbook\multi_tenant_breach_response.md:62:
> docs\runbook\multi_tenant_breach_response.md:63:### 2. Snapshot the breach state
  docs\runbook\multi_tenant_breach_response.md:64:
  docs\runbook\multi_tenant_breach_response.md:65:```bash
  docs\runbook\multi_tenant_breach_response.md:66:# Export the offending shop's data for forensic analysis.
> docs\runbook\multi_tenant_breach_response.md:67:gcloud firestore export 
gs://yugma-dukaan-{env}-breach-snapshots/$(date +%Y%m%d-%H%M)/ \
  docs\runbook\multi_tenant_breach_response.md:68:  --collection-ids=projects,customers,udhaarLedger,chatThreads \
  docs\runbook\multi_tenant_breach_response.md:69:  --project yugma-dukaan-{env}
  docs\runbook\multi_tenant_breach_response.md:71:
> docs\runbook\multi_tenant_breach_response.md:72:(If the breach-snapshots GCS bucket doesn't exist yet, create it 
first: `gcloud storage buckets create gs://yugma-dukaan-{env}-breach-snapshots --location=asia-south1`. This is a 
one-time setup deferred from drift §15.2.X — Firestore backup strategy.)
  docs\runbook\multi_tenant_breach_response.md:73:
  docs\runbook\multi_tenant_breach_response.md:74:### 3. Notify Alok
  docs\runbook\multi_tenant_breach_response.md:75:
> docs\runbook\multi_tenant_breach_response.md:76:P0 breach: WhatsApp + phone call, not email. The 72-hour DPDP clock 
starts now.
  docs\runbook\multi_tenant_breach_response.md:77:
  docs\runbook\multi_tenant_breach_response.md:78:---
  docs\runbook\multi_tenant_breach_response.md:109:
> docs\runbook\multi_tenant_breach_response.md:110:### Path A — single-doc breach (P1)
  docs\runbook\multi_tenant_breach_response.md:111:
  docs\runbook\multi_tenant_breach_response.md:112:A handful of docs (≤ 10) ended up with wrong `shopId`:
  docs\runbook\multi_tenant_breach_response.md:113:
> docs\runbook\multi_tenant_breach_response.md:114:1. Identify the correct `shopId` for each via the original creator 
(customer phone number, operator's session at creation time, etc.).
> docs\runbook\multi_tenant_breach_response.md:115:2. Update the docs in place via Firestore console: change `shopId` 
to the correct value, add a `breachReassignedAt` field with the timestamp.
  docs\runbook\multi_tenant_breach_response.md:116:3. Re-run the cross-tenant integrity audit script:
  docs\runbook\multi_tenant_breach_response.md:117:   ```bash
  docs\runbook\multi_tenant_breach_response.md:128:   - "Aapki kuch jaankari galat shop ke saath dikh rahi thi. Hum 
thik kar rahe hain. 24 ghante mein aapko update milega." (Some of your information was visible to the wrong shop. We 
are fixing it. You'll get an update within 24 hours.)
> docs\runbook\multi_tenant_breach_response.md:129:3. File the DPDP breach notification within 72 hours. Template 
lives at `docs/legal/dpdp_breach_template.md` (TBD — file as a follow-up if not present).
  docs\runbook\multi_tenant_breach_response.md:130:4. After fix is deployed and tests pass for 24 hours, restore the 
docs to their correct tenant.
  docs\runbook\multi_tenant_breach_response.md:131:5. Schedule a customer apology + udhaar discount as goodwill 
(in-product, not legally required).
  docs\runbook\multi_tenant_breach_response.md:132:
> docs\runbook\multi_tenant_breach_response.md:133:### Path C — synthetic shop_0 mutation (P2)
  docs\runbook\multi_tenant_breach_response.md:134:
> docs\runbook\multi_tenant_breach_response.md:135:Synthetic `shop_0` was supposed to be pristine. A mutation 
indicates either:
  docs\runbook\multi_tenant_breach_response.md:136:- A real client successfully wrote to it (rule failure)
  docs\runbook\multi_tenant_breach_response.md:137:- The seeder script collided with itself (idempotency bug)
  docs\runbook\multi_tenant_breach_response.md:140:2. If a real client UID, freeze that client's session 
(refresh-token revoke).
> docs\runbook\multi_tenant_breach_response.md:141:3. Re-seed shop_0 from clean state: 
`GCLOUD_PROJECT=yugma-dukaan-{env} node tools/dist/seed_synthetic_shop_0.js`.
  docs\runbook\multi_tenant_breach_response.md:142:4. Investigate which rule allowed the write.
  docs\runbook\multi_tenant_breach_response.md:143:
  docs\runbook\multi_tenant_breach_response.md:148:1. Block the PR merge.
> docs\runbook\multi_tenant_breach_response.md:149:2. Read the failure output — the test names (e.g., `shop_1 operator 
cannot read /shops/shop_0/...`) say which collection's rule regressed.
  docs\runbook\multi_tenant_breach_response.md:150:3. Patch the rule.
  docs\runbook\multi_tenant_breach_response.md:151:4. Re-run the test, get green, merge.
  docs\runbook\multi_tenant_breach_response.md:158:|---|---|---|---|
> docs\runbook\multi_tenant_breach_response.md:159:| **Alok** | Immediately, any tier ≥ P1 | WhatsApp + phone | 
"Multi-tenant breach detected on `{env}`. Tier `{P0/P1}`. `{N}` docs affected. Containment in progress." |
  docs\runbook\multi_tenant_breach_response.md:160:| **Affected real customers** | Within 24h on confirmed P0 PII leak 
| FCM (bilingual) + wa.me link | See "Path B" template above. |
  docs\runbook\multi_tenant_breach_response.md:161:| **Affected shopkeepers** | Within 1h on P0 | wa.me | "Bhaiya, ek 
security issue tha — aapka data abhi safe hai. Detail mein 1 ghante mein bata raha hoon." (There was a security issue 
— your data is safe now. I'll explain in detail in 1 hour.) |
  docs\runbook\multi_tenant_breach_response.md:171:1. **Root cause:** which layer failed, why.
> docs\runbook\multi_tenant_breach_response.md:172:2. **Detection time:** breach occurred at T0, detected at T1. T1 - 
T0 should be < 24h. If longer, file a detection-improvement task.
  docs\runbook\multi_tenant_breach_response.md:173:3. **Containment time:** detection to stop-the-bleed. Should be < 
30 min.
  docs\runbook\multi_tenant_breach_response.md:174:4. **Resolution time:** stop-the-bleed to all-clear. Should be < 
24h on P0.
> docs\runbook\multi_tenant_breach_response.md:175:5. **Test added:** every P0 breach must result in a new 
cross-tenant test case.
  docs\runbook\multi_tenant_breach_response.md:176:6. **Communication audit:** were all required parties notified 
within their SLA?
  docs\runbook\multi_tenant_breach_response.md:177:
> docs\runbook\multi_tenant_breach_response.md:178:File the post-mortem at 
`docs/incidents/{YYYY-MM-DD}-multi-tenant-breach.md` and link from `docs/architecture-source-of-truth.md` §15.
  docs\runbook\multi_tenant_breach_response.md:179:
  docs\runbook\multi_tenant_breach_response.md:180:---
  docs\runbook\multi_tenant_breach_response.md:183:
> docs\runbook\multi_tenant_breach_response.md:184:- `docs/architecture-source-of-truth.md` §9.2 (multi-tenancy 
isolation), ADR-012 (synthetic shop_0).
  docs\runbook\multi_tenant_breach_response.md:185:- `firestore.rules` (the rule layer being defended).
  docs\runbook\multi_tenant_breach_response.md:186:- `tools/src/cross_tenant_integrity.test.ts` (the PR-blocker test).
  docs\runbook\multi_tenant_breach_response.md:188:- `docs/runbook/kill_switch_response.md` (when containment requires 
the kill-switch).
> docs\runbook\multi_tenant_breach_response.md:189:- DPDP Act 2023 §8(6) — breach notification within 72 hours.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/customer_app/lib/features/orders/order_detail_screen.dart -Pattern \"pw\\.\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 517ms:

apps\customer_app\lib\features\orders\order_detail_screen.dart:425:      // to pw.Font.helvetica() which has zero 
Devanagari coverage —



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/multi_tenant_audit.test.ts | Select-Object -First 240' in C:\Alok\Business Projects\Almira-Project
 succeeded in 463ms:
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


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/multi_tenant_audit.test.ts | Select-Object -Skip 240 -First 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 556ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/kill_switch.ts | Select-Object -Skip 210 -First 25' in C:\Alok\Business Projects\Almira-Project
 succeeded in 502ms:
    logger.error('Failed to write budget audit entry', {
      error: err instanceof Error ? err.message : String(err),
    });
    // Audit failure must not block the actual kill-switch flip. Swallow.
  }
}

/// Iterate every active shop and flip its `featureFlags/runtime` flags to
/// the kill-switch state. Uses a write batch per 500-shop chunk to respect
/// Firestore's batch size limit.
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/firestore_backup.test.ts | Select-Object -First 240' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
// =============================================================================
// firestoreBackup tests â€” prod-readiness A9, drift Â§15.2.X.
//
// Coverage:
//   1. Happy path: export submitted, /system/firestore_backups/history/{auto}
//      written with submittedAt + outputUri + operationName.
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
    expect(auditDoc.submittedAt).toBeDefined();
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
    expect(auditDoc.submittedAt).toBeUndefined();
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --summary 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 465ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/android/app/src/main/AndroidManifest.xml -ErrorAction SilentlyContinue | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:label="Yugma Dukaan"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <!-- Specifies an Android theme to apply to this Activity as soon as
                 the Android process has started. This theme is visible to the user
                 while the Flutter UI initializes. After that, this theme continues
                 to determine the Window background behind the Flutter UI. -->
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
            <!-- WS1: App Links â€” resolves shopId from https://<slug>.yugmalabs.ai -->
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data
                    android:scheme="https"
                    android:host="*.yugmalabs.ai"/>
            </intent-filter>
        </activity>
        <!-- Don't delete the meta-data below.
             This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
    <!-- Required to query activities that can process text, see:
         https://developer.android.com/training/package-visibility and
         https://developer.android.com/reference/android/content/Intent#ACTION_PROCESS_TEXT.

         In particular, this is used by the Flutter engine in io.flutter.plugin.text.ProcessTextPlugin. -->
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/marketing_site/package.json | Select-Object -First 5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
{
  "name": "yugma-dukaan-marketing",
  "type": "module",
  "version": "1.0.0",
  "private": true,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "createAnonymous" -n apps packages | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 536ms:
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:240:      await customerRepo.createAnonymous(user.uid);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:301:      await customerRepo.createAnonymous(sourceUid);
packages\lib_core\lib\src\repositories\customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
packages\lib_core\lib\src\repositories\customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:100:    _log.info('createAnonymous uid=$uid');
apps\customer_app\lib\features\auth\consent_repo.dart:100:    // CustomerRepo.createAnonymous() produces so that Customer.fromJson()

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:apps/customer_app/lib/features/orders/order_detail_screen.dart | Select-Object -Skip 440 -First 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 501ms:
      // Assemble the payload. Read shop tokens from onboarding state.
      // The onboardingControllerProvider is available via ProviderScope.
      final container = ProviderScope.containerOf(context);
      final onboardingState =
          container.read(onboardingControllerProvider).valueOrNull;
      if (onboardingState == null) return;

      final customerName =
          onboardingState.user.displayName ?? strings.receiptCustomerFallback;

      final payload = InvoicePayload(
        project: project,
        shopTokens: onboardingState.themeTokens,
        customerDisplayName: customerName,
      );

      // Generate PDF bytes.
      final pdfBytes = await template.generate(payload);

      // Save to temp directory.
      final tempDir = await getTemporaryDirectory();
      final date = project.committedAt ?? project.createdAt;
      final fileName = InvoiceTemplate.fileName(project.projectId, date);
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pdfBytes);

      // Share via platform sheet.
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: strings.receiptShareSubject(project.projectId),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.receiptGenerationError('$e'),
              style: context.yugmaTheme.bodyDeva,
            ),
            backgroundColor: Colors.red.shade700,

codex
The production catalog seeder can write an unparsable theme document by deleting a required field, which can break the seeded production app experience. There is also a smaller invoice rendering regression for the signature style.

Full review comments:

- [P1] Preserve required theme greeting field during seed — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:182-185
  When seeding `theme/current`, this strips `greetingVoiceNoteId` even though `ShopThemeTokens.fromJson` requires that key (`json['greetingVoiceNoteId'] as String`). Source theme docs include the field even when no voice note exists, so a prod seed writes a theme doc the apps cannot parse: the customer app falls back to bundled defaults and the shopkeeper settings stream can throw. If voice notes are excluded, special-case theme to keep this field as `''` rather than deleting it.

- [P3] Preserve the invoice signature's italic face — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart:67-71
  Here `devaBodyItalic` is the same regular Mukta font. `InvoiceTemplate` only selects `devaBodyFontItalic` for the signature and never sets `fontStyle`, so every invoice generated after this change loses the italic signature that `pw.Font.helveticaOblique()` previously provided. This affects the receipt signature surface; pass an actual italic face or set synthetic italic in the template.
2026-05-07T18:23:46.924458Z ERROR codex_core::session: failed to record rollout items: thread 019e0393-bad2-7c81-a51c-e6c566e96029 not found
2026-05-07T18:23:47.080058Z ERROR codex_core::session: failed to record rollout items: thread 019e0393-ba19-7050-9887-5a3535629156 not found
The production catalog seeder can write an unparsable theme document by deleting a required field, which can break the seeded production app experience. There is also a smaller invoice rendering regression for the signature style.

Full review comments:

- [P1] Preserve required theme greeting field during seed — C:\Alok\Business Projects\Almira-Project\tools\src\seed_prod_catalog.ts:182-185
  When seeding `theme/current`, this strips `greetingVoiceNoteId` even though `ShopThemeTokens.fromJson` requires that key (`json['greetingVoiceNoteId'] as String`). Source theme docs include the field even when no voice note exists, so a prod seed writes a theme doc the apps cannot parse: the customer app falls back to bundled defaults and the shopkeeper settings stream can throw. If voice notes are excluded, special-case theme to keep this field as `''` rather than deleting it.

- [P3] Preserve the invoice signature's italic face — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\invoice_fonts.dart:67-71
  Here `devaBodyItalic` is the same regular Mukta font. `InvoiceTemplate` only selects `devaBodyFontItalic` for the signature and never sets `fontStyle`, so every invoice generated after this change loses the italic signature that `pw.Font.helveticaOblique()` previously provided. This affects the receipt signature surface; pass an actual italic face or set synthetic italic in the template.
