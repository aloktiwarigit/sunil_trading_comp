OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e02ca-aacf-7383-8f1a-cd67585ba59c
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c' in C:\Alok\Business Projects\Almira-Project
 succeeded in 781ms:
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
diff --git a/apps/customer_app/lib/features/auth/consent_repo.dart b/apps/customer_app/lib/features/auth/consent_repo.dart
new file mode 100644
index 0000000..42705c1
--- /dev/null
+++ b/apps/customer_app/lib/features/auth/consent_repo.dart
@@ -0,0 +1,135 @@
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
+  /// Whether the customer has previously recorded consent for ANY notice
+  /// version. Reads at most one document.
+  ///
+  /// Returns false on read error (fail-closed — DPDP requires evidence
+  /// before personal-data collection; absent evidence, re-show the sheet).
+  Future<bool> hasConsented(String shopId, String uid) async {
+    try {
+      final snap = await _consentLogCollection(uid)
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
index 0000000..28ceb9c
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
+                        if (await canLaunchUrl(uri)) {
+                          await launchUrl(
+                            uri,
+                            mode: LaunchMode.externalApplication,
+                          );
+                        }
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
index 102b0ee..d532fda 100644
--- a/apps/customer_app/lib/features/project/commit_screen.dart
+++ b/apps/customer_app/lib/features/project/commit_screen.dart
@@ -17,8 +17,11 @@ import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:lib_core/lib_core.dart';
 
+import 'package:customer_app/features/auth/consent_repo.dart';
+import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
 import 'package:customer_app/features/project/commit_controller.dart';
 import 'package:customer_app/features/project/draft_controller.dart';
+import 'package:customer_app/main.dart';
 
 /// The commit flow screen.
 ///
@@ -43,6 +46,13 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
@@ -50,6 +60,69 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+      HapticFeedback.heavyImpact();
+
+      final authProvider = ref.read(authProviderInstanceProvider);
+      final user = authProvider.currentUser;
+      if (user == null) {
+        // No signed-in user — let the controller surface its own error.
+        ref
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
+
+          // Idempotent — successive consent grants append new dated rows.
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
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +273,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
diff --git a/apps/marketing_site/public/fonts/DMMono-Regular.woff2 b/apps/marketing_site/public/fonts/DMMono-Regular.woff2
new file mode 100644
index 0000000..d77046f
Binary files /dev/null and b/apps/marketing_site/public/fonts/DMMono-Regular.woff2 differ
diff --git a/apps/marketing_site/public/fonts/EBGaramond-Regular.woff2 b/apps/marketing_site/public/fonts/EBGaramond-Regular.woff2
new file mode 100644
index 0000000..d4d0c2c
Binary files /dev/null and b/apps/marketing_site/public/fonts/EBGaramond-Regular.woff2 differ
diff --git a/apps/marketing_site/public/fonts/Fraunces-Medium.woff2 b/apps/marketing_site/public/fonts/Fraunces-Medium.woff2
new file mode 100644
index 0000000..b25aa4b
Binary files /dev/null and b/apps/marketing_site/public/fonts/Fraunces-Medium.woff2 differ
diff --git a/apps/marketing_site/public/fonts/Fraunces-Regular.woff2 b/apps/marketing_site/public/fonts/Fraunces-Regular.woff2
new file mode 100644
index 0000000..b10b89a
Binary files /dev/null and b/apps/marketing_site/public/fonts/Fraunces-Regular.woff2 differ
diff --git a/apps/marketing_site/public/fonts/Mukta-Medium.woff2 b/apps/marketing_site/public/fonts/Mukta-Medium.woff2
new file mode 100644
index 0000000..fd00f67
Binary files /dev/null and b/apps/marketing_site/public/fonts/Mukta-Medium.woff2 differ
diff --git a/apps/marketing_site/public/fonts/Mukta-Regular.woff2 b/apps/marketing_site/public/fonts/Mukta-Regular.woff2
new file mode 100644
index 0000000..aaa8931
Binary files /dev/null and b/apps/marketing_site/public/fonts/Mukta-Regular.woff2 differ
diff --git a/apps/marketing_site/public/fonts/TiroDevanagariHindi-Regular.woff2 b/apps/marketing_site/public/fonts/TiroDevanagariHindi-Regular.woff2
new file mode 100644
index 0000000..e5d46ee
Binary files /dev/null and b/apps/marketing_site/public/fonts/TiroDevanagariHindi-Regular.woff2 differ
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
diff --git a/assets/fonts/subset/DMMono-Regular.woff2 b/assets/fonts/subset/DMMono-Regular.woff2
index 63e715a..d77046f 100644
Binary files a/assets/fonts/subset/DMMono-Regular.woff2 and b/assets/fonts/subset/DMMono-Regular.woff2 differ
diff --git a/assets/fonts/subset/EBGaramond-Regular.woff2 b/assets/fonts/subset/EBGaramond-Regular.woff2
new file mode 100644
index 0000000..d4d0c2c
Binary files /dev/null and b/assets/fonts/subset/EBGaramond-Regular.woff2 differ
diff --git a/assets/fonts/subset/Fraunces-Medium.woff2 b/assets/fonts/subset/Fraunces-Medium.woff2
new file mode 100644
index 0000000..b25aa4b
Binary files /dev/null and b/assets/fonts/subset/Fraunces-Medium.woff2 differ
diff --git a/assets/fonts/subset/Fraunces-Regular.woff2 b/assets/fonts/subset/Fraunces-Regular.woff2
new file mode 100644
index 0000000..b10b89a
Binary files /dev/null and b/assets/fonts/subset/Fraunces-Regular.woff2 differ
diff --git a/assets/fonts/subset/Mukta-Medium.woff2 b/assets/fonts/subset/Mukta-Medium.woff2
index 5ce58a7..fd00f67 100644
Binary files a/assets/fonts/subset/Mukta-Medium.woff2 and b/assets/fonts/subset/Mukta-Medium.woff2 differ
diff --git a/assets/fonts/subset/Mukta-Regular.woff2 b/assets/fonts/subset/Mukta-Regular.woff2
index 3844d07..aaa8931 100644
Binary files a/assets/fonts/subset/Mukta-Regular.woff2 and b/assets/fonts/subset/Mukta-Regular.woff2 differ
diff --git a/assets/fonts/subset/TiroDevanagariHindi-Regular.woff2 b/assets/fonts/subset/TiroDevanagariHindi-Regular.woff2
index 1dead6c..e5d46ee 100644
Binary files a/assets/fonts/subset/TiroDevanagariHindi-Regular.woff2 and b/assets/fonts/subset/TiroDevanagariHindi-Regular.woff2 differ
diff --git a/docs/architecture-source-of-truth.md b/docs/architecture-source-of-truth.md
index 21c790e..0dce632 100644
--- a/docs/architecture-source-of-truth.md
+++ b/docs/architecture-source-of-truth.md
@@ -1262,9 +1262,9 @@ The canonical PR-blocker. Three jobs:
 
 ## 12. Security & compliance
 
-### 12.1 STRIDE-lite threat model
+### 12.1 STRIDE threat model
 
-There is no `docs/threat-model.md`. Drift §15.3.H — author one. Pending that, headline threats:
+Full STRIDE-by-asset threat model lives at **[`docs/threat-model.md`](./threat-model.md)** (v0.1, 2026-05-06 — Phase A · P0 gate A10 deliverable, drift §15.3.H closed). It covers 11 assets, 5 trust zones, 5 top residual risks, 11 compensating controls, and 12 open follow-ups; Codex (gpt-5.5) consulted on the threat surface before drafting per the cross-model review policy. Headline threats summarised here:
 
 | Threat (STRIDE) | Surface | Current mitigation | Gap |
 |---|---|---|---|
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
 
diff --git a/docs/legal/shopkeeper-play-store-listing-v0.2.md b/docs/legal/shopkeeper-play-store-listing-v0.2.md
new file mode 100644
index 0000000..bc5d349
--- /dev/null
+++ b/docs/legal/shopkeeper-play-store-listing-v0.2.md
@@ -0,0 +1,298 @@
+# Play Store Listing Copy - Yugma Dukaan Shopkeeper
+
+**Version:** v0.2 prod-prep draft  
+**Date:** 2026-05-06  
+**App:** Shopkeeper app  
+**Package name:** `ai.yugmalabs.dukaan.ops`  
+**Recommended first release track:** Closed testing or controlled production rollout  
+
+This listing is written for a limited-audience business operations app used by Yugma Dukaan partner shops. It avoids broad public marketplace claims, pricing/ranking claims, testimonials, and keyword stuffing.
+
+## Google Play Field Constraints
+
+- App name: 30 characters max.
+- Short description: 80 characters max.
+- Full description: 4000 characters max.
+- App icon: 512 x 512 PNG, max 1024 KB.
+- Feature graphic: 1024 x 500 JPEG or 24-bit PNG.
+- Screenshots: minimum 2; recommended 4+ phone screenshots at 1080 x 1920 or higher.
+
+## Main Store Listing
+
+### App Name
+
+```text
+Yugma Dukaan Shopkeeper
+```
+
+Length: 23 characters.
+
+### Short Description
+
+```text
+Manage orders, inventory, chat, and daily shop work in one app.
+```
+
+Length: 63 characters.
+
+### Full Description
+
+```text
+Yugma Dukaan Shopkeeper is the operations app for furniture shops that work with Yugma Dukaan.
+
+The app helps shop owners and their team manage day-to-day shop work from one place: orders, inventory, customer chat, shop presence, and follow-ups.
+
+What you can do:
+
+- View active customer orders and order details.
+- Manage almirah and furniture inventory.
+- Add and update item details, prices, photos, and stock status.
+- Chat with customers from the shopkeeper side.
+- Send item suggestions and curated lists.
+- Track shop presence so customers know when the shop team is available.
+- Review daily shop tasks and basic shop performance.
+- Manage shop settings, branding, and operator access where allowed.
+
+Built for furniture shop teams:
+
+- Bhaiya: shop owner and main decision maker.
+- Beta: family member or assistant helping with digital shop work.
+- Munshi: back-office support for shop records and follow-ups.
+
+Access is invitation-based. You must have an approved Yugma Dukaan shop account and an operator role to use this app.
+
+Yugma Dukaan is built for Hindi-first local commerce. It is designed for practical shop workflows, local trust, and family-run furniture businesses.
+```
+
+Approx length: 1,075 characters.
+
+### What's New
+
+```text
+First production-ready shopkeeper release.
+
+- Stabilized dashboard, inventory, settings, and presence screens.
+- Added safer inventory loading and clearer error states.
+- Improved route-level role protection.
+- Updated production Firestore indexes for inventory.
+```
+
+## Hindi Listing Option
+
+Use this for a localized Hindi listing after native copy review.
+
+### App Name
+
+```text
+Yugma Dukaan Shopkeeper
+```
+
+### Short Description
+
+```text
+ऑर्डर, सामान, चैट और दुकान का रोज़ का काम एक जगह संभालें।
+```
+
+Length: 62 characters.
+
+### Full Description
+
+```text
+Yugma Dukaan Shopkeeper फर्नीचर दुकानों के लिए बनाया गया operations app है।
+
+इस app से दुकान की टीम एक जगह से रोज़ का काम संभाल सकती है: ऑर्डर, सामान, ग्राहक चैट, दुकान की उपलब्धता और follow-up.
+
+आप क्या कर सकते हैं:
+
+- ग्राहक ऑर्डर और ऑर्डर की जानकारी देखें।
+- अलमारी और फर्नीचर का सामान संभालें।
+- सामान का नाम, कीमत, फोटो और stock status अपडेट करें।
+- ग्राहक से shopkeeper side से चैट करें।
+- ग्राहक के लिए पसंद की सूची और सामान सुझाव भेजें।
+- दुकान पर उपलब्ध हैं या नहीं, यह status अपडेट करें।
+- आज के काम और दुकान की basic performance देखें।
+- अनुमति हो तो दुकान की settings, branding और operator access संभालें।
+
+यह app किसके लिए है:
+
+- Bhaiya: दुकान के मालिक और मुख्य decision maker.
+- Beta: परिवार का सदस्य या assistant जो digital काम में मदद करता है।
+- Munshi: दुकान के records और follow-up में मदद करने वाला support.
+
+इस app का access invitation-based है। इस्तेमाल करने के लिए approved Yugma Dukaan shop account और operator role ज़रूरी है।
+
+Yugma Dukaan Hindi-first local commerce के लिए बनाया गया है, ताकि परिवार से चलने वाली furniture दुकानों का digital काम सरल और भरोसेमंद रहे।
+```
+
+## Category And Tags
+
+- App category: Business
+- Suggested tags: Business, Shopping, Productivity
+- Content rating expectation: Everyone, assuming screenshots do not expose personal customer data.
+
+## Contact Details
+
+- Required support email: `support@yugmalabs.ai`
+- Website: `https://yugmalabs.ai`
+- Privacy policy URL: `https://sunil-trading-company.yugmalabs.ai/privacy` (rendered from `docs/legal/privacy-policy-v0.1.md` once Phase A gate A5 lands the marketing `/privacy` route)
+- Data privacy / DPDP grievance contact: `data-privacy@yugmalabs.ai`
+
+## App Access (Reviewer Instructions)
+
+Paste this verbatim into Play Console → App content → App access → "All or some functionality is restricted".
+
+```text
+Yugma Dukaan Shopkeeper is an invitation-only operations app for partner furniture
+shops. The app requires Google Sign-In with a pre-approved operator account that has
+been granted a `shopId` + `role` custom claim by our backend (no public sign-up
+flow). Without an approved operator binding, the app shows an "access pending"
+screen and no business data is loaded.
+
+To review, please use the demo operator credentials provided privately in the
+Play Console "App access" reviewer-credentials field. Do not commit reviewer
+credentials to source control. The demo account is bound to a sandbox shop seeded
+with non-PII catalog data and will be reset between submissions.
+
+If the demo credentials expire or fail, contact support@yugmalabs.ai for a fresh
+account; we typically respond within one business day (IST).
+```
+
+> **Reviewer credentials provisioning (operations note, NOT to be pasted into Play Console body):** demo Google account email + temporary password for the Play reviewer must be entered into the Play Console "Reviewer credentials" field at submission time. The credentials live in the founder's password manager (1Password / Bitwarden). They MUST NOT be committed to git, this document, or any CI workflow. The sandbox shop is `sunil-trading-company-demo` (or equivalent) seeded by `tools/seed_prod_catalog.ts --dry-run` per Phase A gate A6.
+
+## Store Assets Checklist
+
+### Required
+
+- App icon: 512 x 512 PNG. **Brief:** Yugma Dukaan Ops — oxblood `#7B1F1F` background, brass-gold "य" Tiro Devanagari Hindi lettermark centred, no chrome/border. To be produced by designer (see `_bmad-output/planning-artifacts/frontend-design-bundle/` Workshop Almanac brand language). **Status:** PENDING designer.
+- Feature graphic: 1024 x 500 JPEG or 24-bit PNG. **Brief:** Workshop Almanac aesthetic — practical shop-counter dashboard visual, warm oxblood + brass + cream palette, Hindi-first context, dashboard/inventory hints visible on a phone surface, minimal text overlay. To be produced by designer. **Status:** PENDING designer.
+- Minimum 2 phone screenshots. **Status:** PENDING — to be captured from prod-seeded data after Phase A gate A6 (production catalog seed) completes; tooling per "Recommended Phone Screenshots" below.
+- Privacy policy URL — provided in `## Contact Details` above.
+- Data safety form — completed in `## Data Safety` below.
+- App access instructions for Google review — completed in `## App Access (Reviewer Instructions)` above.
+
+### Recommended Phone Screenshots
+
+Use production-like seed data, but avoid real customer phone numbers, addresses, personal names, or private order notes.
+
+1. Dashboard: title, shop status, operator role, today's task.
+2. Inventory list: several sample SKUs visible.
+3. Inventory detail or edit flow: item fields and pricing.
+4. Presence screen: available/not available status with bottom CTA visible.
+5. Settings: shop branding and operator management, with sensitive values masked.
+6. Orders or chat: use seeded/demo customer data only.
+
+### Feature Graphic Brief
+
+Canvas: 1024 x 500.
+
+Concept: a practical shop counter/dashboard visual for a Hindi-first furniture shop operations app. Show a clean phone UI with dashboard/inventory hints, warm shop colors, and a furniture-shop context. Keep text minimal.
+
+Suggested text:
+
+```text
+Dukaan ka digital saathi
+```
+
+Avoid: "best", "free", "#1", discounts, Play Store badges, external logos, real customer data, or text-heavy layouts.
+
+### Screenshot Alt Text
+
+- Dashboard showing shop status, operator role, and today's task.
+- Inventory screen showing furniture items managed by the shop team.
+- Presence screen showing whether the shop team is available.
+- Settings screen showing shop branding and operator controls.
+
+## Data Safety
+
+Source of truth: `docs/legal/dpdp-consent-notice-v0.1.md` §"Data Safety Form answers (Play Console)" (lines 78–94). The mapping below translates that table into the Play Console Data Safety form structure. Final answers MUST be re-verified against implemented app + Firebase/Google SDK behavior at submission time.
+
+### Data types collected and shared
+
+| Data type | Category (Play taxonomy) | Collected | Shared with third parties | Required or optional | Purpose | Encrypted in transit | User can request deletion |
+|---|---|---|---|---|---|---|---|
+| Phone number (customer) | Personal info → Phone number | Yes (at commit step) | Yes — with the shopkeeper of the shop the customer is committing to | Required | Account management, App functionality (OTP identity verification + delivery contact) | Yes (TLS 1.3) | Yes |
+| Display name (customer) | Personal info → Name | Yes (at commit step) | Yes — with the shopkeeper of the shop the customer is committing to | Optional | App functionality (display in chat) | Yes | Yes |
+| Email address (operator) | Personal info → Email | Yes (Google Sign-In) | No (used internally for auth) | Required | Account management, Security and fraud prevention | Yes | Yes |
+| Name + profile photo (operator) | Personal info → Name, Photos | Yes (Google Sign-In) | No | Required | Account management | Yes | Yes |
+| User IDs (Firebase Auth UID + operator role + shopId claim) | App info and performance → Other IDs | Yes | No | Required | Account management, Security and fraud prevention, App functionality (multi-tenant isolation) | Yes | Yes (when shop deactivates per DPDP 180-day retention) |
+| In-app messages — text + voice notes | Messages → Other in-app messages | Yes | Yes — between customer and shopkeeper for the relevant project | Required (when used) | App functionality | Yes | Yes |
+| Photos uploaded (catalog SKUs, Golden Hour captures) | Photos and videos → Photos | Yes | No (stored in Firebase Storage / Cloudinary as infrastructure) | Required (when used) | App functionality | Yes | Yes |
+| Audio uploaded (voice notes) | Photos and videos → Audio recordings | Yes | Yes — between customer and shopkeeper for the relevant project | Required (when used) | App functionality | Yes | Yes |
+| Purchase history (products viewed, order status) | App activity → App interactions | Yes | Yes — with the relevant shopkeeper | Required | App functionality, Analytics | Yes | Yes |
+| Crash logs (Firebase Crashlytics) | App info and performance → Crash logs | Yes | Shared with Google as infrastructure provider | Required (always-on) | Analytics (debugging), Security and fraud prevention | Yes | Aggregated; not individually deletable |
+| Diagnostics (Firebase Performance, if enabled) | App info and performance → Diagnostics | Yes (if Performance Monitoring is enabled) | Shared with Google as infrastructure provider | Required (always-on) | Analytics | Yes | Aggregated; not individually deletable |
+
+### Data NOT collected
+
+- Precise or approximate **location** data.
+- **Contact list** access.
+- **Browsing history** outside the Yugma Dukaan apps.
+- **Financial / payment credentials** — UPI VPAs, card numbers, bank account numbers are NEVER collected. Payment intent is constructed in the user's UPI app; we record only payment-received status + amount.
+- **Health / fitness, biometrics, web-browsing history, calendar events, files & docs (outside what the user explicitly attaches), text-message content (outside in-app messages), call logs, contacts.**
+
+### Data usage
+
+All collected data is used only for: App functionality, Account management, Security and fraud prevention, and (where flagged above) Analytics and diagnostics.
+
+**No data is used for advertising or marketing.** **No data is sold to third parties.**
+
+### Data sharing
+
+| Recipient | What is shared | Why |
+|---|---|---|
+| Google Firebase / Google Cloud (`asia-south1`, India) | All app data | Infrastructure provider — hosting, database, authentication, cloud functions, crash reporting, performance monitoring. Bound by Google's Data Processing Agreement. |
+| Cloudinary (Free tier) | Catalog product photos only — no customer personal data | Image hosting and optimization for the shopkeeper's product catalog. |
+| Razorpay (Phase 8 — not yet live in this release) | Transaction amount + UPI VPA when the user initiates UPI payment | Payment processing. Razorpay's own privacy policy applies to payment data. |
+| The shopkeeper of the shop the customer is committing to | Customer phone number, display name, in-app messages, voice notes, purchase history scoped to that shop | Core service functionality — the shopkeeper needs this to fulfil the order. |
+
+### Security practices
+
+- All data is encrypted in transit (TLS 1.3).
+- All data is encrypted at rest (Google Cloud AES-256).
+- Multi-tenant isolation enforced at the database security-rule layer (`firestore.rules`) and verified by automated cross-tenant integrity tests on every code change.
+- App Check (Play Integrity in production, debug provider in debug) enforced on callable Cloud Functions.
+- HMAC-SHA256 signed tokens (7-day TTL) gate Decision Circle deep-link join flows.
+
+### Data deletion
+
+Users can request deletion by emailing `data-privacy@yugmalabs.ai`. Customer-generated data is retained for the lifetime of the active shop relationship; shop deactivation triggers a DPDP 180-day retention sweep that anonymises 7 PII fields and writes an immutable audit row.
+
+### Open submission checks (engineering pre-flight before Play upload)
+
+- [ ] Confirm Play App Signing is enabled in Play Console for `ai.yugmalabs.dukaan.ops`.
+- [ ] Confirm App Check enforcement is enabled in Firebase Console for production callable Cloud Functions.
+- [ ] Confirm production privacy policy URL `https://sunil-trading-company.yugmalabs.ai/privacy` returns 200 (depends on Phase A gate A5).
+- [ ] Provision reviewer demo Google account, bind to sandbox shop, enter credentials in Play Console reviewer-credentials field (NOT in this document).
+- [ ] Seed production-safe demo catalog data via `tools/seed_prod_catalog.ts` (Phase A gate A6) before capturing screenshots.
+
+---
+
+## [PENDING] Items requiring human action before Play submission
+
+This v0.2 listing has been engineering-completed for everything that can be filled by code/docs. The items below require human decision, design output, or external account provisioning before the Play Console submission can proceed.
+
+### Founder / business owner
+
+1. **Lawyer review of `docs/legal/privacy-policy-v0.1.md` and `docs/legal/terms-of-service-v0.1.md`** — required before Phase B Play Store open beta. v0.1 governs only the closed pilot to Sunil Trading Company.
+2. **Yugma Labs registered address** — fill the `[Yugma Labs registered address — to be filled by founder]` placeholder in privacy policy §1 and §10. This is also Play Console "Developer address" data.
+3. **Designate Data Protection Officer (DPDP §5A)** — name + phone + email alias `dpo@yugmalabs.ai` (currently routes to `data-privacy@yugmalabs.ai`). Update privacy policy §10.
+4. **Provision support and data-privacy email aliases** — `support@yugmalabs.ai` (Play Console support contact) and `data-privacy@yugmalabs.ai` (DPDP grievance contact) must be live mailboxes that route to the founder or designated DPO.
+5. **Reviewer demo Google account** — create a dedicated `reviewer-google-play+yugma@gmail.com`-style account, bind it to the sandbox shop with `bhaiya` role custom claim. Enter credentials directly into the Play Console "App access → Reviewer credentials" field at submission time. **Never commit these credentials to git.**
+
+### Designer
+
+6. **App icon — 512 × 512 PNG** — oxblood `#7B1F1F` background, brass-gold "य" Tiro Devanagari Hindi lettermark centred. No chrome, no border, no marketing text. Aligns with Workshop Almanac brand language in `_bmad-output/planning-artifacts/frontend-design-bundle/`.
+7. **Adaptive launcher icons (Android 8+) — 192 × 192 + 512 × 512, foreground + background layers** — same brand spec; ships as part of B25.
+8. **Feature graphic — 1024 × 500 JPEG or 24-bit PNG** — Workshop Almanac aesthetic; warm oxblood + brass + cream palette; phone surface showing dashboard/inventory hint; minimal optional overlay text "Dukaan ka digital saathi". No "best/free/#1" claims, no Play badges, no external logos.
+
+### Engineering — gated by other Phase A items
+
+9. **Production catalog seed (gate A6)** — must complete before screenshots can be captured from non-PII real data.
+10. **Privacy / terms marketing routes (gate A5)** — must publish `https://sunil-trading-company.yugmalabs.ai/privacy` and `/terms` before Play Console will accept the privacy URL.
+11. **Phone screenshots — minimum 2, recommended 6** — captured from prod-seeded data after A6 lands. Use Maestro flows or `flutter test --update-goldens` on Pixel 6 emulator + spot-check on the 5-device matrix (Realme C21, Redmi 9, Tecno Spark 9T, Galaxy M04, Lava Blaze 2 5G). Strip PII before upload.
+12. **Hindi listing native review** — the Hindi short and full descriptions in §"Hindi Listing Option" need a final native-Hindi review pass before the Hindi listing is enabled in Play Console (currently flagged in §"Hindi Listing Option" as "after native copy review").
+
+### Operations
+
+13. **Verify Firebase production project App Check enforcement** for callable functions (Console → Project Settings → App Check). Already set per `staging-setup.md`; re-verify before submission.
+14. **Verify Play App Signing** enrolment for `ai.yugmalabs.dukaan.ops` (Play Console → Setup → App signing).
diff --git a/docs/runbook/disaster_recovery.md b/docs/runbook/disaster_recovery.md
new file mode 100644
index 0000000..46fb571
--- /dev/null
+++ b/docs/runbook/disaster_recovery.md
@@ -0,0 +1,233 @@
+# Disaster recovery runbook
+
+> Restore Firestore from the most recent daily export when prod data is corrupted, deleted, or held by an attacker. **RTO = 4 hours. RPO = 24 hours.**
+
+---
+
+## What this is
+
+`functions/src/firestore_backup.ts` is a scheduled Cloud Function (asia-south1, daily 04:00 IST, `retryCount=0`) that calls `v1.FirestoreAdminClient.exportDocuments()` to back up the entire `(default)` database to:
+
+```
+gs://{projectId}-firestore-backups/{YYYY-MM-DD}/
+```
+
+Each run writes an audit row to `/system/firestore_backups/history/{auto}` with the `outputUri` and the long-running operation name. A 30-day GCS lifecycle rule auto-deletes older exports (see `staging-setup.md` Step 5.7).
+
+This runbook is the playbook for **restoring** from those exports. It mirrors the section structure of `kill_switch_response.md` so on-call paths are identical across runbooks.
+
+**RTO/RPO budget (ADR drift §15.2.X):**
+
+| Metric | Target | Rationale |
+|---|---|---|
+| **RTO** (recovery time objective) | **4 hours** | Sunil-bhaiya pilot can tolerate a half-day outage; Indian shop hours are 10:00–20:00 IST so a 4h window covers most realistic incidents without business impact. |
+| **RPO** (recovery point objective) | **24 hours** | Daily export at 04:00 IST. Worst-case data loss = one day of writes (commits + chats + payments + udhaar). Acceptable at pilot scale (~1 shop, <50 customers). Tighten to 6h when shop count ≥10 by switching to PITR or 4-hour exports. |
+
+---
+
+## Trigger
+
+| Channel | Signal |
+|---|---|
+| **Email** | Cloud Billing alert OR Crashlytics paged Alok with widespread Firestore read failures. |
+| **App** | Operators / customers report missing data: orders gone, chats blank, udhaar ledger zeroed. |
+| **Audit log** | `/system/firestore_backups/history/{auto}` shows last successful export — confirms how recent the recovery point is. |
+| **Manual** | Bad rules deploy (`firebase deploy --only firestore:rules`) wiped client access; or a destructive Cloud Function bug overwrote a collection. |
+| **Tenant breach kill-switch** | `multi_tenant_breach_response.md` triggered an auto kill-switch; if data was tampered with, restore is the next step. |
+
+---
+
+## Severity
+
+| Tier | Condition | First action within |
+|---|---|---|
+| **P0 — page** | Real customer data corrupted or missing in prod, ongoing customer impact, and verified via spot-checks across multiple shops. | 15 min |
+| **P1 — wake-up** | Single-shop scoped data loss, contained, no ongoing corruption (e.g., one operator deleted a doc by mistake). | 1 hour |
+| **P2 — next day** | Staging or dev data loss, no customer impact. | next morning |
+| **P3 — informational** | Restore drill (planned exercise — see Post-mortem §3 below). | n/a |
+
+Default to P0 in production unless the blast radius is provably one shop.
+
+---
+
+## Containment (≤ 5 minutes)
+
+The goal of containment is to **stop the bleed before restoring**, otherwise the restore will be overwritten by the same corrupting source.
+
+1. **Identify the corrupting source.** Likely candidates:
+   - A bad rules deploy → revert via `firebase deploy --only firestore:rules` from the previous git tag.
+   - A runaway Cloud Function → `firebase functions:delete <name> --project prod` to halt it; investigate after restore.
+   - A malicious operator → revoke their `bhaiya`/`beta`/`munshi` custom claim via the auth console; later revoke via `provisionNewShop` companion if implemented.
+   - A compromised service account key → rotate immediately (`gcloud iam service-accounts keys list/delete`).
+
+2. **Flip the kill-switch on the affected shop(s)** to freeze writes:
+   ```
+   /shops/{shopId}/featureFlags/runtime
+     killSwitchActive: true
+     firestoreWritesBlocked: true
+     updatedAt: <serverTimestamp>
+     updatedByUid: '<your-uid>'
+   ```
+   Apps detect within ~5 seconds and stop new writes (`KillSwitchListener`, `kill_switch_response.md`).
+
+3. **Capture forensic state before restore** — copy the corrupted state into `gs://{projectId}-firestore-backups/forensic-{YYYY-MM-DD-HHmm}/`:
+   ```bash
+   gcloud firestore export "gs://${PROJECT}-firestore-backups/forensic-$(date +%Y-%m-%d-%H%M)" \
+     --project="${PROJECT}"
+   ```
+   This is the audit trail for the post-mortem and any DPDP §8 breach notification obligation.
+
+4. **Notify Alok** if you're not Alok. Restore decisions cross the Triple Zero invariant — do not run them solo.
+
+---
+
+## Diagnosis (5–30 minutes)
+
+Before triggering restore, confirm what to restore from and to.
+
+### 1. Find the most recent good export
+
+```bash
+PROJECT="yugma-dukaan-prod"
+gsutil ls "gs://${PROJECT}-firestore-backups/" | sort | tail -10
+```
+
+The newest folder whose date predates the corruption event is your restore source.
+
+Cross-check against `/system/firestore_backups/history`:
+```bash
+firebase firestore:get system/firestore_backups/history \
+  --project "${PROJECT}" --limit 5
+```
+Pick the latest entry with `completedAt` set (not just `failedAt`).
+
+### 2. Decide: restore-in-place vs restore-to-test-project
+
+**Recommended:** restore to a separate test project first, validate, then either swap projects or selectively re-import.
+
+| Option | When | Risk |
+|---|---|---|
+| **A — Restore-in-place over prod** | Total prod data loss; no concurrent writes (kill-switch held). | Overwrites everything. Cannot recover writes between the export and the corruption event — those are RPO loss. |
+| **B — Restore to `yugma-dukaan-restore-test`** | Selective restore: only one collection or one shop is corrupted. | Higher RTO (extra import step). Lower blast radius. Recommended default. |
+
+### 3. Confirm IAM is in place
+
+```bash
+PROJECT_NUMBER=$(gcloud projects describe "${PROJECT}" --format='value(projectNumber)')
+
+# Importer must be the project's Firestore service agent.
+gcloud projects get-iam-policy "${PROJECT}" \
+  --flatten="bindings[].members" \
+  --format="table(bindings.role, bindings.members)" \
+  --filter="bindings.members:service-${PROJECT_NUMBER}@gcp-sa-firestore"
+```
+
+If `roles/datastore.importExportAdmin` is missing, see `staging-setup.md` Step 5.7.3 to add it before proceeding.
+
+---
+
+## Resolution
+
+### Path A — restore-in-place (P0 only, full data loss)
+
+**Pre-conditions:** kill-switch held on every active shop, Alok's explicit go-ahead, post-`forensic-{ts}` export captured.
+
+```bash
+PROJECT="yugma-dukaan-prod"
+RESTORE_DATE="YYYY-MM-DD"   # the chosen good export
+
+gcloud firestore import \
+  "gs://${PROJECT}-firestore-backups/${RESTORE_DATE}" \
+  --project="${PROJECT}"
+```
+
+Watch the operation:
+```bash
+gcloud firestore operations list --project="${PROJECT}"
+gcloud firestore operations describe <operation-name> --project="${PROJECT}"
+```
+
+Once `done: true`:
+1. Spot-check a sample of shops via Firebase console (look at `/shops/sunil-trading-company/projects` count, latest doc).
+2. Run the cross-tenant integrity smoke test against prod:
+   ```bash
+   cd tools && npm run test:rules -- --project="${PROJECT}"
+   ```
+3. Reset the kill-switch flags (manual write per `kill_switch_response.md` Path A step 2).
+4. Verify customer + shopkeeper apps reconnect and read correctly (force-quit + relaunch).
+
+### Path B — restore to test project, selective re-import (default)
+
+**Pre-conditions:** test project (`yugma-dukaan-restore-test`) provisioned with same region + Firestore database mode (Native).
+
+```bash
+TEST_PROJECT="yugma-dukaan-restore-test"
+RESTORE_DATE="YYYY-MM-DD"
+
+# 1. Grant the test project's Firestore SA read on the prod backup bucket.
+TEST_PROJECT_NUMBER=$(gcloud projects describe "${TEST_PROJECT}" --format='value(projectNumber)')
+gsutil iam ch \
+  "serviceAccount:service-${TEST_PROJECT_NUMBER}@gcp-sa-firestore.iam.gserviceaccount.com:roles/storage.objectViewer" \
+  "gs://yugma-dukaan-prod-firestore-backups"
+
+# 2. Import.
+gcloud firestore import \
+  "gs://yugma-dukaan-prod-firestore-backups/${RESTORE_DATE}" \
+  --project="${TEST_PROJECT}"
+
+# 3. Validate the test project — Triple Zero invariant on a sample project.
+firebase firestore:get "shops/sunil-trading-company/projects" \
+  --project="${TEST_PROJECT}" --limit 3
+```
+
+Then choose:
+- If only one collection / shop needs restoration → run a small Admin SDK script (template in `tools/src/restore_collection.ts` to be added in Phase B P1) that copies specific docs from `${TEST_PROJECT}` back to `${PROJECT}`. Always preserve existing prod docs unless Alok explicitly approves overwrite.
+- If full prod restore is needed → switch to Path A.
+
+### Path C — point-in-time recovery (deferred, post-pilot)
+
+GCP Firestore PITR is not enabled on free / Spark plans. Phase C upgrade target — when shop count ≥10 and RPO needs to drop below 24h. Not in scope for prod-readiness Phase A.
+
+---
+
+## Communication
+
+| Audience | When | Channel | Message template |
+|---|---|---|---|
+| **Alok (founder)** | Immediately on P0 detection | WhatsApp | "DR runbook fired on `{env}` — `{shopId or all}` data loss detected at `{time}`. Last good backup: `{date}`. RPO loss window: `{N hours}`. Containment held; awaiting restore decision." |
+| **Sunil-bhaiya (operator)** | Within 30 min if customer-visible | WhatsApp | "Bhaiya, app mein ek system update chal raha hai — pichle 24 ghante ka data wapis aana shuru ho raha hai. Aaj ke commits + udhaar ki entries phir se daalni padengi. Customer ko bata dijiye." (Hindi: a system update is in progress — last 24h of data is being restored. Today's commits + udhaar entries will need to be re-entered. Inform customers.) |
+| **Affected customers** | Within DPDP §8 timelines (max 72h) IF personal data was lost | n/a v1 | DPDP requires Data Protection Board notification within 72 hours of becoming aware of a personal-data breach. Use the `data-privacy@yugmalabs.ai` channel. |
+| **Yugma Labs status page** | Eventually (post-shop #2) | n/a v1 | Not yet exists. |
+
+---
+
+## Post-mortem
+
+After resolution, within 24h:
+
+1. Add a row to `/system/firestore_backups/history` with `kind: 'incident'`, `incidentRootCause: '...'`, `restoreSource: 'gs://.../YYYY-MM-DD'`, `dataLossWindow: 'YYYY-MM-DD..YYYY-MM-DD'`, `restoreOperationName: '...'`.
+2. Open a tracking task. Title: `Post-incident: DR restore {date} — {root cause}`.
+3. **Schedule the next restore drill within 30 days.** Drills are how you find broken IAM, missing buckets, stale runbooks. Cadence:
+   - Quarterly in pilot (≤3 shops): test-project restore (Path B), no prod impact.
+   - Monthly post-pilot (≥4 shops): same.
+   - Drill checklist:
+     - [ ] Pick yesterday's export.
+     - [ ] Restore to `yugma-dukaan-restore-test`.
+     - [ ] Run cross-tenant integrity test against the restored project.
+     - [ ] Verify Triple Zero invariant on `shops/shop_0/projects` sample.
+     - [ ] Time-box: target full drill < 90 minutes (well under RTO=4h).
+     - [ ] Capture results in `/system/firestore_backups/history/{auto}` with `kind: 'drill'`.
+4. If RPO=24h was insufficient (i.e., the lost-write window contained material business state), file a Phase B/C drift item to tighten RPO via PITR or 4-hour exports.
+5. If a runbook gap was found (missing IAM, wrong bucket name, broken command), file a runbook improvement against this file.
+
+---
+
+## See also
+
+- `docs/architecture-source-of-truth.md` §15.2.X (this drift item).
+- `functions/src/firestore_backup.ts` (the export function).
+- `docs/runbook/staging-setup.md` Step 5.7 (bucket + IAM provisioning).
+- `docs/runbook/kill_switch_response.md` (write-freeze before restore).
+- `docs/runbook/multi_tenant_breach_response.md` (when the trigger was a tenant breach, not a bug).
+- `docs/runbook/shop_deactivation_full_lifecycle.md` (DPDP §8 retention boundaries that interact with backup retention).
+- GCP docs: [Firestore export/import](https://cloud.google.com/firestore/docs/manage-data/export-import), [Firestore IAM](https://cloud.google.com/firestore/docs/security/iam).
diff --git a/docs/runbook/multi_tenant_breach_response.md b/docs/runbook/multi_tenant_breach_response.md
index 3a4117f..f515430 100644
--- a/docs/runbook/multi_tenant_breach_response.md
+++ b/docs/runbook/multi_tenant_breach_response.md
@@ -21,12 +21,15 @@ The platform's strongest single claim is per-shop isolation: every Firestore doc
 
 | Channel | Signal |
 |---|---|
-| **`multiTenantAudit` weekly run** | Sun 03:00 IST writes `/system/audit_results/{date}/summary` with `flagged > 0` (`shopId_mismatch` / `shop_0_missing` / `shop_0_mutated`). |
+| **`multiTenantAudit` weekly run** | Sun 03:00 IST writes `/system/audit_results/{date}/summary` with `violationCount > 0` (`shopId_mismatch` / `shop_0_missing` / `shop_0_mutated`). |
+| **FCM push to operators** | Prod-readiness A11 wires `sendBreachAlert()` to fire on every violation. Operators receive a "Yugma Dukaan: cross-tenant breach detected" notification with violation count. The page lands on every operator FCM token across the affected shops. |
+| **`/system/breach_alerts/history/{auto}`** | Audit row written by `breach_notifier.ts` for every dispatched alert. Carries `violationCount`, `violations[]` (capped at 100), `shopIds`, `tokensSent`, `tokensFailed`. Use this to confirm the page actually went out and to whom. |
+| **Auto kill-switch flip (>10 violations)** | Systemic breaches automatically flip `firestoreWritesBlocked: true` + `killSwitchActive: true` on every active shop's `/shops/{shopId}/featureFlags/runtime` doc, attributed `updatedByUid: 'system_multi_tenant_audit'` (distinguishes from a budget-driven flip whose UID is `system_kill_switch`). Apps go read-only within ~5s. |
 | **CI gate failure** | `ci-cross-tenant-test.yml` fails on a PR (the gate is no-path-filter). |
 | **Customer / shopkeeper report** | "I see a customer/order/almirah that isn't ours." Treat as immediate P0 until disproven. |
 | **Firestore console manual review** | Operator notices anomalous data. |
 
-Per drift §15.3.I, audit-flagged violations don't auto-page yet. Until that's wired, the operator must manually check the `system/audit_results/{date}/summary` doc weekly. **Add a calendar reminder for every Sunday at 09:00 IST.**
+Drift §15.3.I (auto-paging gap) is **resolved as of prod-readiness Phase A gate A11**. The previous manual-Sunday-check workaround is no longer required — paging is automatic. Operators must, however, register their FCM token on the shopkeeper_app for the push to land (drift MT-2 / §15.2.L tracks the customer-side registration gap; operator-side registration ships with the standard auth flow).
 
 ---
 
diff --git a/docs/runbook/prod_catalog_seed.md b/docs/runbook/prod_catalog_seed.md
new file mode 100644
index 0000000..748f05f
--- /dev/null
+++ b/docs/runbook/prod_catalog_seed.md
@@ -0,0 +1,148 @@
+# Production catalog seed — runbook (A6)
+
+Routine operation: copy catalog collections (inventory, curatedShortlists,
+theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
+(dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.
+
+> **Why this exists.** Production catalog is empty until the product team
+> approves the dev→prod copy. This is a manually triggered, audited operation
+> with a sandbox dry-run preview. It is not part of any auto-deploy.
+
+---
+
+## Trigger
+
+Run this when **all** are true:
+
+- Product team has approved seeding dev catalog content into prod for the
+  named tenant (record the approval in the PR or Slack thread used to
+  authorize the run).
+- The source env (`dev` or `staging`) for the named `shopId` has been
+  reviewed by Sunil-bhaiya / Sunita-ji and signed off as the catalog they
+  want customers to see on Day 1.
+- Dest env is `yugma-dukaan-prod` AND that project currently has zero docs
+  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
+  OR an explicit decision has been logged to overwrite existing prod docs.
+
+Do **not** run this to "fix" an in-flight customer flow. The seed overwrites
+docs by ID; mid-flight customers may see partial state. For corrective
+patches, use a per-doc Firestore Console edit instead.
+
+---
+
+## Containment — dry-run first, always
+
+Every run starts in dry-run mode. The workflow_dispatch path forces
+`--commit`; for a dry-run preview, use the local CLI path below.
+
+### Local dry-run preview (recommended before every prod run)
+
+```bash
+# Place SA keys somewhere outside the repo. Both must exist.
+# - sa-src.json: reader on yugma-dukaan-dev (or yugma-dukaan-staging)
+# - sa-dest.json: writer on yugma-dukaan-prod
+export GOOGLE_APPLICATION_CREDENTIALS_SRC=$HOME/.gcp/sa-dev.json
+export GOOGLE_APPLICATION_CREDENTIALS_DEST=$HOME/.gcp/sa-prod.json
+
+cd tools
+npm install
+npm run seed-prod-catalog -- \
+  --src-env dev \
+  --dest-env prod \
+  --shop-id sunil-trading-company
+```
+
+Output goes to `/sandbox/sunil-trading-company/{collection}/...` in
+`yugma-dukaan-prod`. Inspect the sandbox tree in Firebase Console:
+
+```
+firestore-prod / sandbox / sunil-trading-company / inventory / sku-...
+                                                / curatedShortlists / shaadi
+                                                / theme / current
+                                                / voiceNotes / vn-...
+                                                / golden_hour_photos / gh-...
+```
+
+Verify:
+
+- Counts in the dry-run summary match what's expected from dev.
+- No SKIP entries exceed the count expected from PII filtering (catalog
+  collections should normally have 0 skips — investigate if non-zero).
+- A spot-check of three SKU docs matches the dev source.
+- Theme doc colors match the locked `frontend-design-bundle` palette
+  (no `#FF00FF` / synthetic-shop sentinel values).
+
+After review, **delete the sandbox tree** before the real seed:
+
+```bash
+# In Firebase Console: delete /sandbox/{shopId} (recursive).
+# Or via gcloud:
+firebase firestore:delete "sandbox/sunil-trading-company" --recursive --project yugma-dukaan-prod --yes
+```
+
+---
+
+## Resolution — commit via workflow_dispatch
+
+After a clean dry-run review, run the workflow:
+
+1. Navigate to GitHub → Actions → **Seed — production catalog** → Run workflow.
+2. Inputs:
+   - `confirm` = `SEED-PROD` (literal string)
+   - `shop_id` = e.g. `sunil-trading-company`
+   - `src_env` = `dev` (or `staging`)
+3. Click Run.
+
+The workflow:
+
+- Validates `confirm == SEED-PROD`.
+- Loads `FIREBASE_DEV_SA_KEY` (or `FIREBASE_STAGING_SA_KEY`) and
+  `FIREBASE_PRODUCTION_SA_KEY` from repo secrets.
+- Sets `YUGMA_ALLOW_PROD_COMMIT=1` and runs the script with `--commit`.
+- Writes catalog docs to `/shops/{shopId}/...`.
+- Writes a synchronous audit row to `/system/catalog_seed_log/runs/{seedId}`
+  with `{seedId, shopId, srcEnv, destEnv, docsSeeded, docsSkipped,
+  perCollection, seededByUid: 'system_catalog_seeder', seededAt}`.
+- Removes the SA keys from the runner.
+
+**On success:** verify the audit row exists and the doc counts match the
+dry-run summary. Inform the requester (Slack thread, PR comment).
+
+**On failure:** the script exits non-zero; the workflow marks the run as
+failed. Read the failed step's logs. Do **not** re-run blindly — failures
+mid-batch leave a partial write to `/shops/{shopId}/`. Inspect the audit
+collection (no row will have been written if the script aborted before
+the audit step) and the affected collections, then either:
+
+- Roll forward: fix the cause, run dry-run again, re-run commit (the
+  script overwrites by doc ID, so re-runs are idempotent for the docs
+  it managed to copy).
+- Roll back: manually delete the partially-written docs from prod via
+  Firebase Console, then start over from the dry-run step.
+
+---
+
+## Post-mortem
+
+Routine op — no post-mortem required for successful runs. The audit row
+at `/system/catalog_seed_log/runs/{seedId}` is the durable record (rules
+SEC006 makes this readable to platform admin claims only).
+
+For failed runs that required a manual roll-back, write a one-paragraph
+note in the runbook history below describing what failed and what was
+rolled back, so the next operator has context.
+
+### Run history
+
+| Date | shopId | src→dest | Outcome | Notes |
+|---|---|---|---|---|
+| _add rows here_ | | | | |
+
+---
+
+## Related
+
+- Script: `tools/src/seed_prod_catalog.ts`
+- Workflow: `.github/workflows/seed-prod-catalog.yml`
+- Rules covering audit collection: `firestore.rules` `/system/{docId}` (SEC006)
+- Sister runbook (deploy gate): `.github/workflows/deploy-production.yml`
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
+| A4 | **Firestore system collections** — `/system/{audit_results, deactivation_sweeps/history, breach_alerts, firestore_backups/history, operator_provisioning_log, …}` | Firebase Firestore | Audit + ops state | Firestore native | Read-deny-all in `firestore.rules`; written only by Cloud Functions admin SDK |
+| A5 | **HMAC join-token secret** (`JOIN_TOKEN_HMAC_SECRET`) | Firebase Secret Manager | Cryptographic key (signing) | GCP Secret Manager → Functions runtime | `joinDecisionCircle` HMAC-SHA256 verify; rotated manually |
+| A6 | **Cloudinary credentials** (cloud name + API key + API secret + signed-upload preset) | Yugma Labs Cloudinary tenant | Service credential | Functions env / Cloudinary console | Catalog image upload + transformations (operator-mediated) |
+| A7 | **FCM tokens** (operator + customer device tokens) | Firebase Cloud Messaging | Device-routing identifier (semi-PII) | Firestore (`/shops/{shopId}/operators/{uid}.fcmToken`, future `customers/{uid}.fcmToken`) | Cloud Functions `shop_deactivation_sweep`, `multi_tenant_audit` paging (planned A11) |
+| A8 | **Voice notes** (chat audio attachments) | Firebase Storage (`asia-south1`) | PII (voice biometric + content) | `gs://<prod>.appspot.com/shops/{shopId}/voice_notes/{projectId}/{ulid}.m4a` | Storage rules + `MediaStore` adapter; never bypassed |
+| A9 | **Golden hour photos** (catalog SKU images) | Cloudinary | Business asset (not PII) | `cloudinary://yugma-dukaan/shops/{shopId}/inventory/{sku}/{public_id}` | Operator-only upload; public-CDN read for catalog |
+| A10 | **Payment intent / UPI reference** (`paymentRef`, amount, channel; **no card data, no UPI VPA stored**) | Firestore (`/shops/{shopId}/projects/{projectId}.paymentIntent`) | Transaction record | Firestore native | Operator-write-only after marking paid; rule-checked Triple Zero invariant |
+| A11 | **Kill-switch / runtime feature flags** (`/shops/{shopId}/featureFlags/runtime`, `/system/featureFlags/runtime`, `triggerMarketingRebuild`-style) | Firebase Firestore | Operational control plane | Firestore native | Rule-restricted to `yugmaAdmin` role + admin-SDK functions; client read-only via `RuntimeFeatureFlags` listener |
+
+**Out-of-scope assets (this version):** iOS device data, shopkeeper laptop/desktop browsers (no admin web console exists yet), mobile-device-stored DraftCart state (offline-only, not durable), wa.me deep-link URLs (treated as channel, not asset — no secret in URL beyond signed HMAC payload covered under A5).
+
+---
+
+## 2. Trust Boundaries
+
+The system spans five trust zones. Boundary crossings are where authentication, authorization, and validation must always happen.
+
+```mermaid
+flowchart LR
+    subgraph Z1["Zone 1 · Customer device (Flutter)<br/>Untrusted client"]
+        CA["customer_app<br/>anon → phone OTP"]
+    end
+    subgraph Z2["Zone 2 · Shopkeeper device (Flutter)<br/>Operator-authenticated client"]
+        SA["shopkeeper_app<br/>Google Sign-In + custom claims"]
+    end
+    subgraph Z3["Zone 3 · Yugma Labs control plane<br/>Trusted backend (asia-south1)"]
+        FN["Cloud Functions Gen 2<br/>(12 functions)"]
+        FS[(Firestore<br/>multi-tenant rules)]
+        ST[(Firebase Storage<br/>per-shop paths)]
+        SM[("Secret Manager<br/>JOIN_TOKEN_HMAC_SECRET")]
+    end
+    subgraph Z4["Zone 4 · External processors<br/>Contracted, DPA-bound"]
+        CL["Cloudinary<br/>catalog images"]
+        SMS["Phone-OTP SMS gateway<br/>(Firebase-managed)"]
+        WA["wa.me<br/>(WhatsApp deep link)"]
+    end
+    subgraph Z5["Zone 5 · Public web<br/>Marketing surface"]
+        MS["sunil-trading-company.<br/>yugmalabs.ai<br/>(Astro static)"]
+    end
+
+    CA -- "TLS 1.3 + App Check + auth.token" --> FN
+    CA -- "TLS 1.3 + App Check + rules" --> FS
+    CA -- "TLS 1.3 + Storage rules" --> ST
+    SA -- "TLS 1.3 + App Check + custom claims" --> FN
+    SA -- "TLS 1.3 + App Check + rules" --> FS
+    SA -- "TLS 1.3 + Storage rules" --> ST
+    FN -- "Admin SDK<br/>(bypasses rules)" --> FS
+    FN -- "Secret accessor" --> SM
+    FN -- "REST + signed upload" --> CL
+    SA -- "Public-CDN read" --> CL
+    CA -- "Public-CDN read" --> CL
+    CA -- "OTP send/verify" --> SMS
+    CA -- "Deep-link handoff (no auth)" --> WA
+    SA -- "Deep-link handoff (no auth)" --> WA
+    MS -. "fetch_shop_content (read-only)" .-> FS
+```
+
+**Boundary controls — what runs at each crossing:**
+
+| Boundary | Authn | Authz | Integrity | Confidentiality |
+|---|---|---|---|---|
+| Z1/Z2 → Z3 (callable) | Firebase Auth ID token | App Check + `request.auth.token.role` + custom-claim `shopId` match | TLS 1.3 + payload schema validation | TLS 1.3 |
+| Z1/Z2 → Z3 (Firestore direct) | Firebase Auth ID token | `firestore.rules` per-path predicates | TLS 1.3 + rule-enforced field validators | TLS 1.3 + per-shop scoping |
+| Z1/Z2 → Z3 (Storage) | Firebase Auth ID token | `storage.rules` per-path predicates | TLS 1.3 | TLS 1.3 + per-shop paths |
+| Z3 → Z3 (Functions ↔ Firestore admin) | Service account | Code-level validation only (Admin SDK bypasses rules) | Function input validation | Network-internal |
+| Z3 → Z4 (Cloudinary) | Cloudinary API key + signed-upload preset | Signed-upload preset binds path to `shopId` | TLS 1.3 + signature | TLS 1.3 |
+| Z3 → Z4 (SMS) | Firebase-managed phone-auth quota | Firebase-managed | TLS via Firebase | TLS via Firebase |
+| Z1/Z2 → Z4 (wa.me) | None — open deep link | None — open deep link | URL only (no payload) | URL is opaque to attacker only inasmuch as the recipient phone is non-secret |
+| Public → Z5 (marketing) | None | None | TLS 1.3 + Firebase Hosting | TLS 1.3 |
+| Z5 → Z3 (read-only marketing fetch) | Service-account-less anonymous read; rule-allowed for `/shops/{shopId}/marketing/*` only | `firestore.rules` allow-listed path | TLS 1.3 | TLS 1.3 |
+
+---
+
+## 3. STRIDE Matrix
+
+For each asset: the most relevant STRIDE attacks, the current mitigation in place (with citation where applicable), and the residual risk after that mitigation. "Resolved §15.X.Y" markers tie back to the architecture-source-of-truth drift backlog so prioritisation stays consistent.
+
+### A1 · Firebase Auth tokens
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Stolen ID token replayed against callables/Firestore | Short-lived (1h) ID token + refresh-token rotation; TLS-only; App Check on callables (resolved §15.1.C) | Stolen device with unlocked session = full impersonation until token expiry. **Mitigated only by device-lock posture, not by us.** |
+| **S** | Anonymous-to-phone/Google account-link confusion at commit (legacy collision merge) | `joinDecisionCircle` legacy-merge path + `provisionNewShop` write to canonical `decision_circles` (A3 fix); `customers/{uid}` doc preserves anon→phone identity continuity | Account-takeover via collision is theoretical — phone-OTP is single-use; logged for forensic |
+| **T** | Token tampering (alg=none, key-confusion) | Firebase SDK ID-token verification (RS256, JWKS pinned to Firebase) | None — Firebase-controlled |
+| **R** | User denies operator action they performed | Per-write `actorUid` + `actorRole` recorded on Firestore doc (operators only); audit logs in `system/*/history` (drift §15.2.T — unbounded retention) | Cloud-Functions-side actions are logged with traceId (planned B16); pre-B16 actions traceable only via Crashlytics + Functions logs |
+| **I** | OTP code intercepted (SIM-swap, SS7, malware) | OTP delivered via Firebase phone-auth (Indian SMS aggregators); user friction high; consent + DPDP notice (gate A5) | **HIGH** — SIM-swap is a known Indian fraud vector; we have no fallback verification (face/email/etc.) for the customer flow. Accepted: pilot population is small + transaction values are bounded by Triple Zero; operator-initiated chat-confirm acts as compensating control. |
+| **D** | OTP-quota exhaustion DoS (forced spend on every shop visitor) | Firebase phone-auth quotas + `phoneAuthQuotaMonitor` CF flips kill-switch when quota approaches limit (resolved §15.1.H) | Quota-flip pages no human (drift §15.3.I — paging deferred to A11) |
+| **E** | Anon user escalates to operator via auth-link bug | Operator role granted ONLY by `provisionNewShop`/`signupNewOperator` Cloud Functions; client-side `setCustomUserClaims` not possible | None known; protected by Admin-SDK boundary |
+
+### A2 · Operator custom claims
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Forged claim in client-decoded token | `request.auth.token` verified server-side by Firebase rules engine + Functions `getAuth().verifyIdToken()` | None |
+| **T** | Operator alters own claim | Custom claims are a Firebase Auth privileged operation; only Admin SDK can write | None |
+| **R** | Claim issuance not auditable | `provisionNewShop` writes `system/operator_provisioning_log/{shopId}/{auto}` (existing); planned `signupNewOperator` (B7) follows the same pattern | Pre-B7, beta/munshi creation isn't isolated to a dedicated audited callable |
+| **I** | Claim leaked in logs | Crashlytics `setUserIdentifier(uid)` only — no claims (DPDP-min, ASOT §12.4) | Claims appear in Cloud Functions debug logs; production log retention is 30 days; access is GCP IAM-gated |
+| **D** | Mass claim-mint attack against `provisionNewShop` | App Check + `enforceAppCheck: true` + caller-must-have-`yugmaAdmin`-claim guard | DoS via repeated calls — low risk; rate-limited by App Check throttling |
+| **E** | **Stale claim drift** — operator removed but cached token still has `shopId`+`role` | Token TTL = 1h; operators removed by deleting the operator doc which the rule layer also checks (`exists(/shops/{shopId}/operators/{uid})`) | Up to 1 hour of zombie-access between operator removal and token refresh. Accepted: explicitly documented; planned mitigation is force-revoke via `auth.revokeRefreshTokens(uid)` in B-batch operator-removal CF (not yet built). |
+
+### A3 · Firestore per-shop data
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Spoof of `customerId` field on a project doc | `firestore.rules` requires `request.auth.uid == request.resource.data.customerId` on create | None for client paths; admin-SDK paths are code-validated |
+| **T** | Client mutates `shopId` to cross-tenant | `shopId` is **immutable** at the rule layer (`request.resource.data.shopId == resource.data.shopId` on update); `multiTenantAudit` weekly cron flags any drift | Audit runs only weekly; up to 7 days of undetected drift if it slipped past rules. Synthetic `shop_0` cross-tenant integrity test on every PR makes new drift-introducing changes hard to ship. |
+| **T** | Client tampers `amountReceivedByShop` (Triple Zero break) | Rule predicate enforces `amountReceivedByShop == totalAmount` on payment-mark transitions (resolved §15.1.B); typed Dart patches at the client | None known |
+| **T** | Forbidden-vocabulary injection (`interest`, `overdueFee`, `ब्याज`, …) | 3-layer enforcement: rules + TS test + Dart tests (ASOT §12.2 / ADR-010) | None known |
+| **R** | Operator denies a price edit / udhaar entry | Per-doc `actorUid` + `lastUpdatedAt` + immutable history subcollections for sensitive flows | History retention unbounded (drift §15.2.T) — defer to Phase C `cleanupAuditHistory` |
+| **I** | Cross-tenant read via collection-group query | All collection-group queries gated by `firestore.rules` containing `resource.data.shopId == request.auth.token.shopId` checks; weekly audit (resolved by `multi_tenant_audit.ts`); cross-tenant integrity test gates every PR | Audit cadence is weekly; alerting on violations doesn't page anyone (drift §15.3.I → A11). Until A11 lands, breach detection is best-effort. |
+| **I** | Customer phone visible to operator (PII exposure within tenant) | DPDP §6 consent surface (gate A5) + privacy policy publication; phone scoped to operators of the same shop only; deletion path documented | **HIGH** — phone is intentionally shared with the operator (core feature). DPDP-compliant by consent, but the customer cannot un-share without full account deletion. Documented in privacy policy §2.2. |
+| **D** | Expensive-query spam (full collection scans on `inventory`) | `firestore.indexes.json` covers all production query shapes; pagination enforced in clients | Untrusted-client forced query without index pages = $-throttle path; budget alert + kill-switch via `killSwitchOnBudgetAlert` |
+| **E** | Operator from shop A reads/writes shop B | `firestore.rules` `request.auth.token.shopId == shopId` predicate on every per-shop path; `multiTenantAudit` cross-checks; `cross_tenant_integrity_test.dart` blocks PR | None at known surfaces; new collections need to be added to the audit allowlist or the audit will log false positives — process discipline only |
+
+### A4 · Firestore system collections
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S/T/E** | Client writes to `/system/*` | `firestore.rules` deny-all for clients; only admin SDK writes | None |
+| **R** | System action attribution lost | All system writes emit `traceId` (post-B16) + `actorFunction` (function name) + timestamp | Pre-B16 functions log with no correlation ID — drift §15.3.B |
+| **I** | System collection leaks via marketing read path | Marketing static fetch is path-allowlisted to `/shops/{shopId}/marketing/*` only | None known |
+| **D** | Audit-history bloat (unbounded growth) | Drift §15.2.T — `cleanupAuditHistory` deferred to Phase C | Cost growth is linear in audit events; budget alert catches before runaway |
+
+### A5 · HMAC join-token secret
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Forge a join token without the secret | HMAC-SHA256 over `{shopId, projectId, inviterUid, expiry}`; verified in `joinDecisionCircle`; resolved §15.1.A; 18-test coverage | None at the cryptographic layer |
+| **T** | Tamper with payload while keeping signature | HMAC binds the full payload; tamper invalidates signature | None |
+| **R** | Inviter denies sending an invite | Token-issue path writes `decision_circles/{dcId}/invites/{auto}` with inviterUid + timestamp + token-hash | Pre-B16 traceId rollout: cross-function correlation harder; auditable but verbose to reconstruct |
+| **I** | Secret leak via Functions log/Crashlytics | Secret accessed via `defineSecret('JOIN_TOKEN_HMAC_SECRET')` (Firebase v2); never logged; CI deploy verifies presence (gate A12) | Secret is single — leak = full DC system reset (rotate-and-invalidate-7d); manual rotation procedure documented but not automated (top-5 below) |
+| **I** | Token replay within 7-day TTL | TTL-only check; tokens are NOT bound to a single recipient device or single use | **HIGH** — see "Top 5 residual risks" §4 |
+| **D** | Brute-force HMAC | 256-bit secret, SHA-256 — economically infeasible | None |
+| **E** | Forged token grants DC access on wrong shop | Token includes `shopId`; rule layer cross-checks; planned: also bind to inviterUid via doc lookup before grant | None at the cryptographic layer; logical binding is via the `decision_circles/{dcId}` rule predicate |
+
+### A6 · Cloudinary credentials
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Forged upload to wrong shop's catalog | Cloud Function constructs signed-upload preset with `folder = shops/{shopId}/inventory/{sku}` derived from caller's `shopId` claim; Cloudinary signature binds the folder | None at the upload path |
+| **T** | Image-URL tampering or destructive transformation abuse (e.g., `w_99999`) | Cloudinary delivery URL signing for transformations not enforced (free-tier limitation); inventory `imageUrl` field is rule-validated to start with our cloud-name prefix | Bandwidth-DoS via uncached transform parameters — see top-5 |
+| **R** | Operator denies uploading a particular SKU image | Upload events written to `/shops/{shopId}/inventory/{sku}.history` subcollection with actorUid | Pre-B16 traceId: same caveat as A4 |
+| **I** | Public-CDN catalog images crawled cross-shop | Catalog images are intentionally public (catalog discovery); no PII in images | None — by design |
+| **I** | **EXIF / GPS metadata leakage from Golden Hour photos** | Cloudinary `eager` transformations with `fl_strip_profile` should strip EXIF on delivery — **not currently configured** | **HIGH** — see "Top 5 residual risks" §4 |
+| **D** | Cloudinary bandwidth quota exhaustion | Free-tier 25GB/mo bandwidth; budget monitoring; kill-switch fall-back to placeholder image | Once free-tier is blown, images degrade — not a security issue but listed for completeness |
+| **E** | Cloudinary API secret leaked → arbitrary uploads to our tenant | Stored in Functions env (not in repo); CI never logs it; gitleaks/Semgrep scanning (planned B8) | Manual rotation procedure not automated (top-5) |
+
+### A7 · FCM tokens
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Forged FCM send to a tenant's device | Send only via Admin SDK from Cloud Functions; FCM server-key is in Firebase service-account scope, not exposed | None |
+| **T** | Token-swap → cross-tenant push | FCM sends iterate operator/customer docs scoped by `shopId`; tokens are stored on the per-shop doc — token from wrong shop won't be picked up | None at code path; token-leak risk = phishing-grade only |
+| **R** | "Did the system send this notification?" | All push-sends emit a `system/notifications/{shopId}/{auto}` row with actorFunction + delivery status | Same B16 caveat |
+| **I** | Token leak in logs | Logged at debug level only; redacted in production; no token in user-visible UI | Operator's own FCM token visible in their operator doc; minor exposure |
+| **D** | FCM push-flood (cost / spam) | Send paths are CF-only (no client-direct); budget kill-switch | Stale tokens (operator left the shop, token still in doc) → wasted sends; cleanup deferred (B14 follow-up) |
+| **E** | Customer FCM token used to deliver operator-scoped push | Notification payloads are role-scoped at the function layer; UI surfaces are role-bound | None known |
+
+### A8 · Voice notes (Firebase Storage)
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Forged write to another customer's voice path | `storage.rules` `match /shops/{shopId}/voice_notes/{projectId}/{file}` requires `request.auth.uid` to be a participant of that project | None |
+| **T** | Voice file replaced post-upload | Files are content-addressed by ULID; `chatMessage` doc stores immutable ref; replace would create a new ref | None at the protocol layer |
+| **R** | Customer denies sending a voice note | Storage write event emits a `chatMessage` doc with `senderUid` + `audioStorageRef` + timestamp | Pre-B13 (`voice_playback_controller` MediaStore compliance), playback URL is fetched directly from FirebaseStorage (drift §15.2.X) — bypass of MediaStore adapter is a code smell, not a security issue |
+| **I** | **Path-guessing attack on voice notes** | Storage path uses ULID (≈80 bits entropy); rules require auth + project-participant check — even a guessed path won't read | None |
+| **I** | PII in voice content (phone numbers spoken aloud) | Voice notes are explicitly private (operator + customer only); DPDP retention + deletion path applies | Inherent to the feature; documented in privacy policy |
+| **D** | Storage upload-flood (cost) | App Check + per-uid rate limiting via Storage rules (`request.time > resource.timeCreated + duration.value(1, 's')` style throttle); budget kill-switch | Limited rule expressivity for true rate limits — accepted |
+| **E** | Voice path read across tenants | Path scoped by `shopId` segment; rule cross-checks customer/operator participation | None known |
+
+### A9 · Golden hour photos (Cloudinary)
+
+Mostly covered under A6 (Cloudinary credentials). Adds:
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **I** | **EXIF GPS leakage** of where the operator photographed the SKU (potentially their home/workshop) | Currently NOT stripped at upload; Cloudinary delivery transformation `fl_strip_profile` should be enabled (action item) | **HIGH — top-5** |
+
+### A10 · Payment intent / UPI reference
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Spoofed "marked paid" by customer | Only the operator can flip `paymentStatus = 'paid'` via rule predicate (`request.auth.token.role in ['bhaiya','beta','munshi']`) — customers cannot self-mark | None at rule layer |
+| **T** | Operator under-records `amountReceivedByShop` to embezzle | Triple Zero predicate forces `amountReceivedByShop == totalAmount` on close; udhaar split paths require explicit `udhaarLedger` row whose closed-amount + paid-amount must reconcile | Internal-fraud detection beyond rule predicates is out-of-scope; pilot scale = founder-visible |
+| **R** | "Did the customer actually pay?" | Operator-side mark + customer-side acknowledgement (planned, S4.X spec); paymentRef stored as opaque string (UPI ref) | Without bank-side reconciliation, it's mutual-trust + paymentRef. Documented; pilot risk acceptance. |
+| **I** | UPI VPA leakage | We do NOT store the customer's UPI VPA — only the post-payment reference string. Privacy policy §2.3 confirms. | None |
+| **D** | Forced replay of paymentRef | `paymentRef` is opaque + paired with project; replay across projects rejected by rule predicate enforcing project-scope | None known |
+| **E** | Customer escalates to operator role to mark own paid | Custom-claim model; covered under A2 | None |
+
+### A11 · Kill-switch / runtime feature flags
+
+| STRIDE | Attack scenario | Current mitigation | Residual risk |
+|---|---|---|---|
+| **S** | Forged write flips `firestoreWritesBlocked` | Rule allows write only by `yugmaAdmin` claim or admin SDK; CF `killSwitchOnBudgetAlert` writes via service account | None |
+| **T** | Tampered flag value | Rule validates the small set of allowed values; reactive `RuntimeFeatureFlags` listener treats unrecognised values as `false` | None at validation layer |
+| **R** | "Who turned off the kill switch?" | Each flag write writes `/system/featureFlags_history/{auto}` with actor + previous value + new value + reason | Reason is operator-supplied — not cryptographically attested. Acceptable. |
+| **I** | Flag-state visible to public | Flags are public-by-design (clients need to read them); no secret in flag values | None |
+| **D** | Stale-cache bypass — client ignores kill-switch | Real-time listener pattern; clients re-listen on resume; CF-side rule layer also checks the flag for the riskiest paths | Brief offline window — acceptable; documented in `kill_switch_response.md` |
+| **E** | Operator (non-yugmaAdmin) flips a kill-switch via Firestore-direct write | Rule predicate denies non-yugmaAdmin writes; B23 will surface UI Switch widgets that wrap rule-allowed operations only | None at rule layer |
+
+---
+
+## 4. Top 5 Residual Risks
+
+Ordered by severity. Severity = (likelihood × impact) for the pre-pilot population (Sunil-bhaiya + ~50 customers).
+
+### 1 · Customer phone numbers in chat threads — operator-visible, immutable, no self-deletion path (HIGH)
+
+**Surface:** A3 (Firestore per-shop data → `chatThreads`, `customers/{uid}.phone`).
+**Attack:** Compromised operator device or insider abuse exposes customer phone roster. There is no "delete my number from this shop's records" workflow short of full DPDP-erasure (`data-privacy@yugmalabs.ai` request), which triggers shop-level dead-letter handling.
+**Why we accept it for pilot:** the feature requires sharing the phone with the operator — it's the core trust path. Documented in privacy policy §2.2 with explicit consent (gate A5 surfaces the DPDP notice before the OTP step).
+**What closes it (Phase B/C):**
+- Granular delete-from-chat workflow (item-level erasure, not full account)
+- Operator off-boarding triggers force-revoke + cleanup of cached PII on operator's device
+
+### 2 · DPDP consent log not yet wired (`consent_repo` pending; gate A5 in this Phase A) (HIGH — but actively being closed)
+
+**Surface:** A1, A3.
+**Attack:** Today, customers committing to a purchase do not see a DPDP §6 notice before the OTP step. Pilot launch without A5 = direct DPDP violation.
+**Why it's HIGH:** Regulatory, not technical.
+**What closes it:** **Gate A5 (DPDP consent surface)** — same Phase A as this threat model. Three surfaces (customer bottom sheet, marketing footer privacy/terms, shopkeeper settings link) + `consent_repo.dart` writing to `/shops/{shopId}/customers/{uid}/consentLog/{ts}`. **Threat model assumes A5 lands before any external user sees the system.**
+
+### 3 · Admin SDK in Cloud Functions bypasses `firestore.rules` (ACCEPTED)
+
+**Surface:** A3, A4, A11 (every CF write).
+**Attack:** A bug in a Cloud Function that fails to validate caller `shopId` against payload `shopId` would bypass the entire multi-tenant rule layer.
+**Why we accept:** Admin SDK is architecturally necessary for CF (rules engine doesn't run on service-account writes). Defence in depth comes from:
+- **Code-level input validation** in every callable (`request.auth.token.shopId === payload.shopId`)
+- **Synthetic shop_0 cross-tenant integrity test** on every PR (`packages/lib_core/test/cross_tenant_integrity_test.dart`)
+- **Weekly `multiTenantAudit` cron** (Sunday 03:00 IST) cross-references all per-shop docs against the rule expectations
+- **Code review** — Codex CLI gate before merge (CLAUDE.md mandate)
+**What hardens further (Phase B):**
+- Add Function-level helper `assertCallerOwnsShop(context, payload.shopId)` invoked first-line in every callable so the check is uniform and lint-detectable
+- B16 traceId rollout makes anomaly investigation cheaper
+
+### 4 · HMAC secret rotation procedure not automated; risks split between environments (MEDIUM)
+
+**Surface:** A5.
+**Attack:** Manual rotation = drift between dev/staging/prod. If a stale token is accepted in prod after rotation in staging, that's a silent invariant break. Conversely, if prod rotation skipped staging, all 7-day-window tokens fail simultaneously on a deploy boundary.
+**Why MEDIUM:** Single secret, single function path; the blast radius is bounded to Decision Circle which is itself a feature-flag-gated optional flow.
+**What closes it:** Phase B — write a `tools/rotate_join_token_secret.ts` script that:
+- Generates a new 32-byte secret
+- Writes BOTH old + new to Secret Manager versioned-secrets (Firebase v2 supports this)
+- Deploy Functions with `[currentSecret, previousSecret]` accept-list for the 7-day overlap
+- Cron-clean the previous secret 8 days later
+- Audit the rotation event
+
+### 5 · Single region (`asia-south1`) — outage = full outage (ACCEPTED, RTO=4h)
+
+**Surface:** All assets.
+**Attack:** GCP `asia-south1` regional outage → Firestore unavailable, Functions unavailable, Storage unavailable. Multi-region failover not implemented.
+**Why we accept:** Pilot scale, free-tier constraint, GCP regional-outage frequency historically <1/yr. RTO=4h is documented; backup CF (gate A9) gives RPO=24h restore-from-export capability into a different region if needed.
+**What hardens further (Phase C):**
+- Cross-region backup replication
+- Multi-region Firestore (paid feature — out of free-tier scope)
+- Read-only fallback marketing page during outage
+
+---
+
+## 5. Compensating Controls Summary
+
+| Control | Implementation | Coverage | Known gaps |
+|---|---|---|---|
+| **App Check (Play Integrity / DeviceCheck)** | Activated client-side; `enforceAppCheck: true` on `joinDecisionCircle` + `generateWaMeLink` callables (resolved §15.1.C); Firestore + Storage Console-side enforcement set per `staging-setup.md` | All callables + Firestore + Storage | iOS production not yet enrolled (deferred Phase C — no iOS production app yet); rate-limit nuance — App Check throttles but does not eliminate quota burn |
+| **HMAC-SHA256 join token (7-day TTL)** | `joinDecisionCircle` verify path; 18 unit tests; secret in Firebase Secret Manager | Decision Circle deep-link join only | Replay-within-TTL not prevented — see top-5 |
+| **Multi-tenant rules (`shopId` predicate)** | `firestore.rules` (executable schema); `storage.rules` parallel | Every per-shop path; collection-group queries | Admin SDK in Cloud Functions bypasses — see top-5 |
+| **Synthetic `shop_0` cross-tenant integrity test** | `packages/lib_core/test/cross_tenant_integrity_test.dart` blocks every PR | Adds defence to multi-tenant boundary | Test-coverage shape-bound; new collections require allowlist update — process discipline |
+| **Weekly `multiTenantAudit` cron** | `functions/src/multi_tenant_audit.ts` Sunday 03:00 IST | Cross-checks all per-shop docs | Currently dashboard-only; does not page (drift §15.3.I → A11 in this Phase A) |
+| **Triple Zero rule predicate** | `firestore.rules` `amountReceivedByShop == totalAmount` predicate on close | Project payment-close path | Embezzlement via internally-correct-but-malicious split: requires social audit, not cryptographic |
+| **TLS 1.3 everywhere** | Firebase + Cloudinary + GCP all default to TLS 1.3 | All boundary crossings except wa.me deep link (URL only — no payload) | wa.me deep link is intentionally unauthenticated |
+| **Per-shop Crashlytics tagging** | `setUserIdentifier(uid)` only; `setCustomKey('shopId', …)` for ops grouping | All Flutter crashes | UID-only — no PII (intentional, DPDP-min) |
+| **Forbidden-vocabulary three-layer enforcement** | Rules + TS test + Dart test (ASOT §12.2 / ADR-010) | Udhaar paths primarily | RBI guardrail; not a confidentiality control |
+| **Kill-switch (real-time)** | `RuntimeFeatureFlags` listener; `killSwitchOnBudgetAlert` CF | Budget runaway, multi-tenant breach (planned A11), phone-quota breach | Operator must manually trigger non-budget kill-switches via the Console for now (B23 wires UI) |
+| **Reminder caps (3-layer)** | Rule + Dart patch + CF increment-on-success | Udhaar reminder loop | Not security-critical but RBI-compliance-critical |
+
+---
+
+## 6. Open Follow-ups (will be patched in Phase B/C)
+
+| Item | Where it surfaces today | Phase | Owner |
+|---|---|---|---|
+| **iOS bundle ID verification** | Phase C deferred per existing review; iOS production path not yet built | C | — |
+| **`signupNewOperator` claims-scoping** | Drift §15.2.L; planned B7 mirrors `provisionNewShop` pattern with App Check + `bhaiya` caller-claim guard + audit row | B7 | — |
+| **PostHog data minimisation** | PostHog Cloud deferred to Phase C (OSS self-hosted preferred per agency policy) | C | — |
+| **DPDP consent verification cross-check** | `consent_repo` writes consentLog in A5; periodic audit that every customer with a phone number has a corresponding consentLog entry not yet built | B (extend `multiTenantAudit`) | — |
+| **Force-revoke refresh tokens on operator off-boarding** | A2 stale-claim drift — close 1h zombie window | B (extend operator-removal CF) | — |
+| **Cloudinary EXIF-strip on upload** | A6/A9 — top-5 residual risk #3-equivalent | B (Cloudinary upload preset config + verification) | — |
+| **HMAC secret rotation automation** | Top-5 residual risk #4 | B (`tools/rotate_join_token_secret.ts`) | — |
+| **Audit history TTL / cold-storage** | Drift §15.2.T — unbounded retention | C (`cleanupAuditHistory` CF) | — |
+| **Per-tenant budget alarm + kill-switch isolation** | Single budget alert today fires shop-wide kill-switch; per-shop budget granularity not implemented | C | — |
+| **B16 traceId / correlationId rollout** | Repudiation evidence quality across CF chain | B16 | — |
+| **multiTenantAudit alerting** | Drift §15.3.I — A11 in this Phase A closes by paging FCM + email + auto-kill-switch on >10 violations / 24h | A11 | — |
+| **Firestore daily backup + DR runbook** | A9 in this Phase A | A9 | — |
+
+---
+
+## 7. Codex consultation log
+
+Before drafting this matrix, the threat surface was validated against OpenAI Codex (gpt-5.5) per the agency cross-model review policy. The conversation:
+
+> **Q:** [Asset list + control list given] — validate threat surface and flag anything missed.
+> **A (key gaps adopted into this matrix):** Cloud Functions/callables as first-class attack surface; server-side secrets bundle (HMAC keys, service-account creds, Cloudinary, FCM, CI/CD); join-token replay/forwarding/lack-of-revocation; custom-claims drift (stale `shopId`/`role` after operator removal); anonymous → phone/Google account-linking takeover; SIM-swap on phone OTP; Cloudinary EXIF/GPS leakage from "Golden Hour" photos; Storage path-guessing on voice notes; audit trail for kill-switch flag changes; spoofed payment confirmation / over-trusting client-submitted payment state.
+
+All gaps surfaced by the consultation are explicitly addressed in the STRIDE matrix above (§3) or surfaced as residual risk (§4) or open follow-up (§6).
+
+---
+
+*Last updated 2026-05-06. This is v0.1 — pending Codex CLI security review at the end of Phase A. Per CLAUDE.md, A10 is one of the few triggers that justifies invoking `/security-review` in addition to the default Codex review gate.*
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
index 0000000..0daf1ee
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
+function loadModule(): void {
+  jest.resetModules();
+  jest.isolateModules(() => {
+    require('../src/firestore_backup');
+  });
+}
+
+beforeEach(() => {
+  jest.clearAllMocks();
+  resetEnv();
+  loadModule();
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
diff --git a/packages/lib_core/assets/fonts/full/DMMono-Regular.ttf b/packages/lib_core/assets/fonts/full/DMMono-Regular.ttf
new file mode 100644
index 0000000..1cdda91
Binary files /dev/null and b/packages/lib_core/assets/fonts/full/DMMono-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/full/EBGaramond-Regular.ttf b/packages/lib_core/assets/fonts/full/EBGaramond-Regular.ttf
new file mode 100644
index 0000000..0f527af
Binary files /dev/null and b/packages/lib_core/assets/fonts/full/EBGaramond-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/full/Fraunces-Regular.ttf b/packages/lib_core/assets/fonts/full/Fraunces-Regular.ttf
new file mode 100644
index 0000000..64aa3f9
Binary files /dev/null and b/packages/lib_core/assets/fonts/full/Fraunces-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/full/Mukta-Regular.ttf b/packages/lib_core/assets/fonts/full/Mukta-Regular.ttf
new file mode 100644
index 0000000..ccb22cf
Binary files /dev/null and b/packages/lib_core/assets/fonts/full/Mukta-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf b/packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf
new file mode 100644
index 0000000..9a55b8c
Binary files /dev/null and b/packages/lib_core/assets/fonts/full/TiroDevanagariHindi-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/DMMono-Regular.ttf b/packages/lib_core/assets/fonts/subset/DMMono-Regular.ttf
new file mode 100644
index 0000000..f248515
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/DMMono-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/EBGaramond-Regular.ttf b/packages/lib_core/assets/fonts/subset/EBGaramond-Regular.ttf
new file mode 100644
index 0000000..96f9072
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/EBGaramond-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/Fraunces-Medium.ttf b/packages/lib_core/assets/fonts/subset/Fraunces-Medium.ttf
new file mode 100644
index 0000000..b4be7b9
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/Fraunces-Medium.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/Fraunces-Regular.ttf b/packages/lib_core/assets/fonts/subset/Fraunces-Regular.ttf
new file mode 100644
index 0000000..bcab174
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/Fraunces-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/Mukta-Medium.ttf b/packages/lib_core/assets/fonts/subset/Mukta-Medium.ttf
new file mode 100644
index 0000000..ae6e9e2
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/Mukta-Medium.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/Mukta-Regular.ttf b/packages/lib_core/assets/fonts/subset/Mukta-Regular.ttf
new file mode 100644
index 0000000..884afca
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/Mukta-Regular.ttf differ
diff --git a/packages/lib_core/assets/fonts/subset/TiroDevanagariHindi-Regular.ttf b/packages/lib_core/assets/fonts/subset/TiroDevanagariHindi-Regular.ttf
new file mode 100644
index 0000000..62ab630
Binary files /dev/null and b/packages/lib_core/assets/fonts/subset/TiroDevanagariHindi-Regular.ttf differ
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --name-only 1b92e3b52a6eecc6a7c60bee650ccaba2378497c' in C:\Alok\Business Projects\Almira-Project
 succeeded in 600ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 1b92e3b52a6eecc6a7c60bee650ccaba2378497c' in C:\Alok\Business Projects\Almira-Project
 succeeded in 619ms:
 .github/workflows/deploy-production.yml            |  23 ++
 .github/workflows/marketing-ci.yml                 |  17 +
 .github/workflows/seed-prod-catalog.yml            | 124 ++++++
 .gitignore                                         |  10 +
 .../lib/features/auth/consent_repo.dart            | 135 +++++++
 .../lib/features/auth/dpdp_consent_sheet.dart      | 235 ++++++++++++
 .../lib/features/orders/invoice_fonts.dart         |  75 ++++
 .../lib/features/orders/order_detail_screen.dart   |  25 +-
 .../lib/features/project/commit_screen.dart        |  80 +++-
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
 73 files changed, 5811 insertions(+), 77 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force' in C:\Alok\Business Projects\Almira-Project
 succeeded in 670ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----          5/5/2026  11:10 PM                .codex-review                                                        
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d--h--          5/7/2026  10:14 AM                .git                                                                 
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/order_detail_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 606ms:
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
index 102b0ee..d532fda 100644
--- a/apps/customer_app/lib/features/project/commit_screen.dart
+++ b/apps/customer_app/lib/features/project/commit_screen.dart
@@ -17,8 +17,11 @@ import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:lib_core/lib_core.dart';
 
+import 'package:customer_app/features/auth/consent_repo.dart';
+import 'package:customer_app/features/auth/dpdp_consent_sheet.dart';
 import 'package:customer_app/features/project/commit_controller.dart';
 import 'package:customer_app/features/project/draft_controller.dart';
+import 'package:customer_app/main.dart';
 
 /// The commit flow screen.
 ///
@@ -43,6 +46,13 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
@@ -50,6 +60,69 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
+      HapticFeedback.heavyImpact();
+
+      final authProvider = ref.read(authProviderInstanceProvider);
+      final user = authProvider.currentUser;
+      if (user == null) {
+        // No signed-in user — let the controller surface its own error.
+        ref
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
+
+          // Idempotent — successive consent grants append new dated rows.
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
+    } finally {
+      if (mounted) _isCommitting = false;
+    }
+  }
+
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
@@ -200,12 +273,7 @@ class _CommitScreenState extends ConsumerState<CommitScreen> {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 536ms:
// =============================================================================
// DPDP consent bottom sheet (Phase A5).
//
// Hindi consent copy mirrors docs/legal/dpdp-consent-notice-v0.1.md lines
// 38-59 verbatim. Implementation follows the spec at lines 63-74:
//   - Bottom sheet (NOT full-screen modal)
//   - Mukta 13sp body, color #666666
//   - Max 60% of screen height (scrollable)
//   - Primary CTA "OTP Confirm à¤•à¤°à¥‡à¤‚" â†’ returns true (consent granted)
//   - Secondary CTA "à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚" â†’ returns false (browse-only)
//
// Override of spec line 71 ("tap outside = NOT consenting"): the A5 brief
// requires isDismissible: false so users must make an explicit choice
// (DPDP Â§6 evidentiary integrity â€” "withdrawal of consent" must be a
// deliberate act, not an accidental dismiss).
//
// The notice text is exported as `kDpdpConsentNoticeText` so ConsentRepo
// can hash it (sha256) into noticeHash for the persisted record.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:url_launcher/url_launcher.dart';

/// Current notice version. Bump alongside any change to the visible text;
/// the version is stored in the consent record so we can re-prompt users
/// when the notice materially changes.
const String kDpdpConsentNoticeVersion = 'v0.1';

/// Privacy policy URL displayed in the sheet footer. Hosted on the
/// marketing site (Part B of the A5 plan creates the page).
const String kPrivacyPolicyUrl =
    'https://sunil-trading-company.yugmalabs.ai/privacy';

/// Hindi consent notice â€” matches docs/legal/dpdp-consent-notice-v0.1.md
/// lines 40-56 verbatim. Hashed into the consent record so a future audit
/// can prove which version of the notice the user actually saw.
const String kDpdpConsentNoticeText = '''
à¤†à¤—à¥‡ à¤¬à¤¢à¤¼à¤¨à¥‡ à¤¸à¥‡ à¤ªà¤¹à¤²à¥‡, à¤¯à¤¹ à¤œà¤¾à¤¨à¤¨à¤¾ à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ:

à¤œà¤¬ à¤†à¤ª à¤•à¥‹à¤ˆ à¤¸à¤¾à¤®à¤¾à¤¨ à¤–à¤¼à¤°à¥€à¤¦à¤¨à¥‡ à¤•à¤¾ à¤«à¤¼à¥ˆà¤¸à¤²à¤¾ à¤•à¤°à¤¤à¥‡ à¤¹à¥ˆà¤‚, à¤¤à¥‹ Yugma Dukaan à¤†à¤ªà¤•à¤¾ à¤«à¤¼à¥‹à¤¨ à¤¨à¤‚à¤¬à¤° à¤‡à¤¸à¤²à¤¿à¤ à¤®à¤¾à¤à¤—à¤¤à¤¾ à¤¹à¥ˆ:
1. à¤†à¤ªà¤•à¥€ à¤ªà¤¹à¤šà¤¾à¤¨ verify à¤•à¤°à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ â€” à¤à¤• SMS OTP à¤­à¥‡à¤œà¤•à¤°à¥¤ à¤¯à¤¹ à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¯à¤¹ à¤ªà¤•à¥à¤•à¤¾ à¤•à¤°à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ à¤¹à¥ˆ à¤•à¤¿ à¤†à¤ª à¤à¤• à¤…à¤¸à¤²à¥€ à¤‡à¤‚à¤¸à¤¾à¤¨ à¤¹à¥ˆà¤‚à¥¤
2. à¤¦à¥à¤•à¤¾à¤¨à¤¦à¤¾à¤° à¤¸à¥‡ à¤¸à¤‚à¤ªà¤°à¥à¤• à¤•à¥‡ à¤²à¤¿à¤ â€” à¤¤à¤¾à¤•à¤¿ à¤µà¥‹ à¤†à¤ªà¤¸à¥‡ delivery à¤•à¥€ à¤¬à¤¾à¤¤ à¤•à¤° à¤¸à¤•à¥‡à¤‚à¥¤

à¤¹à¤® à¤•à¥à¤¯à¤¾ à¤¨à¤¹à¥€à¤‚ à¤•à¤°à¤¤à¥‡:
- à¤†à¤ªà¤•à¤¾ à¤¨à¤‚à¤¬à¤° à¤•à¤¿à¤¸à¥€ à¤µà¤¿à¤œà¥à¤žà¤¾à¤ªà¤¨ à¤¯à¤¾ marketing à¤•à¥‡ à¤²à¤¿à¤ à¤‡à¤¸à¥à¤¤à¥‡à¤®à¤¾à¤² à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹à¤¤à¤¾à¥¤
- à¤†à¤ªà¤•à¤¾ à¤¨à¤‚à¤¬à¤° à¤•à¤¿à¤¸à¥€ à¤”à¤° à¤•à¤‚à¤ªà¤¨à¥€ à¤•à¥‹ à¤¨à¤¹à¥€à¤‚ à¤¦à¤¿à¤¯à¤¾ à¤œà¤¾à¤¤à¤¾ â€” à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤†à¤ªà¤•à¥‡ à¤¦à¥à¤•à¤¾à¤¨à¤¦à¤¾à¤° à¤•à¥‹à¥¤
- à¤†à¤ªà¤•à¥€ UPI/payment à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤¹à¤® store à¤¨à¤¹à¥€à¤‚ à¤•à¤°à¤¤à¥‡à¥¤

à¤†à¤ªà¤•à¥‡ à¤…à¤§à¤¿à¤•à¤¾à¤°:
- à¤†à¤ª à¤•à¤­à¥€ à¤­à¥€ à¤…à¤ªà¤¨à¤¾ data delete à¤•à¤°à¤µà¤¾ à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚ â€” data-privacy@yugmalabs.ai à¤ªà¤° email à¤•à¤°à¥‡à¤‚à¥¤
- à¤†à¤ª à¤•à¤­à¥€ à¤­à¥€ app à¤›à¥‹à¤¡à¤¼à¤•à¤° consent à¤µà¤¾à¤ªà¤¸ à¤²à¥‡ à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤
- à¤†à¤ª à¤ªà¥‚à¤› à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚ à¤•à¤¿ à¤¹à¤®à¤¾à¤°à¥‡ à¤ªà¤¾à¤¸ à¤†à¤ªà¤•à¤¾ à¤•à¥Œà¤¨ à¤¸à¤¾ data à¤¹à¥ˆà¥¤

"OTP Confirm à¤•à¤°à¥‡à¤‚" à¤¦à¤¬à¤¾à¤¨à¥‡ à¤¸à¥‡ à¤†à¤ª à¤Šà¤ªà¤° à¤²à¤¿à¤–à¥€ à¤¬à¤¾à¤¤à¥‹à¤‚ à¤¸à¥‡ à¤¸à¤¹à¤®à¤¤ à¤¹à¥‹à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤
''';

/// Show the DPDP consent bottom sheet and await the user's choice.
///
/// Returns:
///   - `true` if the user tapped the primary CTA (consent granted)
///   - `false` if the user tapped the secondary CTA (browse-only)
///
/// The sheet is non-dismissible â€” the future does not resolve until the
/// user picks one of the two CTAs.
Future<bool> showDpdpConsentSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(YugmaRadius.lg)),
    ),
    builder: (sheetContext) => const _DpdpConsentSheet(),
  );
  return result ?? false;
}

class _DpdpConsentSheet extends StatelessWidget {
  const _DpdpConsentSheet();

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final mediaHeight = MediaQuery.of(context).size.height;
    final maxHeight = mediaHeight * 0.6;

    // Spec lines 67-70: Mukta 13sp, color #666666.
    const bodyTextStyle = TextStyle(
      fontFamily: YugmaFonts.devaBody,
      package: 'lib_core',
      fontSize: 13.0,
      color: Color(0xFF666666),
      height: 1.55,
    );

    return PopScope(
      // Block Android system back-button dismissal â€” the user must explicitly
      // pick a CTA so we have evidentiary integrity on the consent record.
      canPop: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle (visual cue only â€” drag is disabled by enableDrag: false).
            Padding(
              padding: const EdgeInsets.only(top: YugmaSpacing.s2),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.shopDivider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Scrollable body.
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  YugmaSpacing.s5,
                  YugmaSpacing.s4,
                  YugmaSpacing.s5,
                  YugmaSpacing.s3,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kDpdpConsentNoticeText.trim(),
                      style: bodyTextStyle,
                    ),
                    const SizedBox(height: YugmaSpacing.s3),
                    // Privacy policy footer link.
                    InkWell(
                      onTap: () async {
                        final uri = Uri.parse(kPrivacyPolicyUrl);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: YugmaSpacing.s2,
                        ),
                        child: Text(
                          'Privacy Policy (à¤ªà¥‚à¤°à¥€)',
                          style: bodyTextStyle.copyWith(
                            color: theme.shopPrimary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // CTA bar â€” pinned to the bottom so it never scrolls off.
            Container(
              decoration: BoxDecoration(
                color: theme.shopSurface,
                border: Border(
                  top: BorderSide(color: theme.shopDivider, width: 1),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                YugmaSpacing.s4,
                YugmaSpacing.s3,
                YugmaSpacing.s4,
                YugmaSpacing.s4,
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: theme.tapTargetMin,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.shopPrimary,
                          foregroundColor: theme.shopTextOnPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(YugmaRadius.md),
                          ),
                          textStyle: TextStyle(
                            fontFamily: theme.fontFamilyDevanagariBody,
                            fontSize: theme.isElderTier ? 18.0 : 15.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('OTP Confirm à¤•à¤°à¥‡à¤‚'),
                      ),
                    ),
                    const SizedBox(height: YugmaSpacing.s2),
                    SizedBox(
                      height: theme.tapTargetMin,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.shopTextSecondary,
                          textStyle: TextStyle(
                            fontFamily: theme.fontFamilyDevanagariBody,
                            fontSize: theme.isElderTier ? 16.0 : 14.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¦à¥‡à¤–à¥‡à¤‚'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "authProviderInstanceProvider|class .*Auth|currentUser|signInAnonymously|cust-" apps/customer_app packages/lib_core -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 566ms:
packages/lib_core\test\components\chat_bubble_test.dart:116:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:144:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:165:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:185:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:205:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:226:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:244:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:261:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:278:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:327:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:347:            currentUserUid: _customerUid,
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:65:class _CollisionSimulatingAuthProvider implements AuthProvider {
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:70:  AppUser? _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:89:  AppUser? get currentUser => _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:93:    final cred = await _anonymousMockAuth.signInAnonymously();
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:94:    _currentUser = AppUser(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:100:    return _currentUser!;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:119:    final sourceUid = _currentUser?.uid ?? 'unknown-source';
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:128:    _currentUser = destinationUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:142:    _currentUser = null;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:158:class _HappyPathAuthProvider implements AuthProvider {
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:162:  AppUser? _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:165:  Stream<AppUser?> get authStateChanges => Stream.value(_currentUser);
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:168:  AppUser? get currentUser => _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:172:    _currentUser = const AppUser(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:178:    return _currentUser!;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:193:    _currentUser = const AppUser(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:200:    return _currentUser!;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:207:  Future<void> signOut() async => _currentUser = null;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:244:      final anonUidBefore = authProvider.currentUser!.uid;
packages/lib_core\test\repositories\project_repo_test.dart:765:    const customerUid = 'cust-phase2-uid';
apps/customer_app\test\features\project\payment_controller_test.dart:43:      'customerId': 'cust-uid',
apps/customer_app\test\features\project\payment_controller_test.dart:44:      'customerUid': 'cust-uid',
apps/customer_app\test\features\auth\dpdp_consent_test.dart:39:const _customerUid = 'cust-test-uid';
apps/customer_app\test\features\auth\dpdp_consent_test.dart:103:          authProviderInstanceProvider.overrideWithValue(authProvider),
apps/customer_app\test\features\auth\dpdp_consent_test.dart:210:    expect(authProvider.currentUser?.isAnonymous, isTrue);
apps/customer_app\test\features\auth\dpdp_consent_test.dart:334:/// Minimal AuthProvider stub for the consent gate. Only `currentUser` and
apps/customer_app\test\features\auth\dpdp_consent_test.dart:338:class _StubAuthProvider implements AuthProvider {
apps/customer_app\test\features\auth\dpdp_consent_test.dart:346:  AppUser? get currentUser => _user;
apps/customer_app\lib\main.dart:92:            authProviderInstanceProvider.overrideWithValue(authProvider),
apps/customer_app\lib\main.dart:129:/// `ref.watch(authProviderInstanceProvider)`.
apps/customer_app\lib\main.dart:130:final authProviderInstanceProvider = Provider<AuthProvider>((ref) {
apps/customer_app\lib\main.dart:132:    'authProviderInstanceProvider must be overridden in main.dart',
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:52:      test('currentUser reflects the signed-in anonymous user', () async {
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:53:        expect(provider.currentUser, isNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:57:        expect(provider.currentUser, isNotNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:58:        expect(provider.currentUser!.uid, equals(user.uid));
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:92:          expect(provider.currentUser, isNotNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:96:          expect(provider.currentUser, isNull);
apps/customer_app\lib\features\udhaar\customer_udhaar_screen.dart:16:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app\lib\features\udhaar\customer_udhaar_screen.dart:33:  final uid = ref.read(authProviderInstanceProvider).currentUser?.uid;
packages/lib_core\test\adapters\auth_provider_stubs_test.dart:74:      expect(stub.currentUser, isNull);
apps/customer_app\lib\features\chat\chat_controller.dart:95:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\chat\chat_controller.dart:96:    final user = authProvider.currentUser;
apps/customer_app\lib\features\chat\chat_controller.dart:175:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\chat\chat_controller.dart:176:    final user = authProvider.currentUser;
apps/customer_app\lib\features\chat\chat_controller.dart:276:      final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\chat\chat_controller.dart:277:      final user = authProvider.currentUser;
packages/lib_core\lib\src\services\session_bootstrap.dart:19://   - On first launch: currentUser is null. No event fired.
packages/lib_core\lib\src\services\session_bootstrap.dart:20://   - On subsequent launch with persisted refresh token: currentUser is
packages/lib_core\lib\src\services\session_bootstrap.dart:103:    final user = authProvider.currentUser;
apps/customer_app\lib\features\orders\order_list_screen.dart:17:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app\lib\features\orders\order_list_screen.dart:33:  final currentUid = ref.read(authProviderInstanceProvider).currentUser?.uid;
apps/customer_app\lib\features\chat\customer_chat_screen.dart:53:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\chat\customer_chat_screen.dart:54:    final currentUser = authProvider.currentUser;
apps/customer_app\lib\features\chat\customer_chat_screen.dart:56:    if (currentUser == null) {
apps/customer_app\lib\features\chat\customer_chat_screen.dart:105:                  currentUid: currentUser.uid,
apps/customer_app\lib\features\chat\customer_chat_screen.dart:142:          currentUserUid: currentUser.uid,
packages/lib_core\lib\src\services\phone_upgrade_coordinator.dart:220:    final sourceUser = _authProvider.currentUser;
apps/customer_app\lib\features\orders\order_detail_screen.dart:18:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app\lib\features\orders\order_detail_screen.dart:37:  final currentUid = ref.read(authProviderInstanceProvider).currentUser?.uid;
apps/customer_app\lib\features\project\commit_controller.dart:117:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\project\commit_controller.dart:118:    final user = authProvider.currentUser;
apps/customer_app\lib\features\project\commit_controller.dart:150:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\project\commit_controller.dart:182:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\project\draft_controller.dart:71:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\project\draft_controller.dart:72:    final user = authProvider.currentUser;
apps/customer_app\lib\features\project\draft_controller.dart:262:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\project\draft_controller.dart:263:    final user = authProvider.currentUser;
apps/customer_app\lib\features\onboarding\onboarding_controller.dart:67:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\onboarding\onboarding_controller.dart:74:    final existing = authProvider.currentUser;
apps/customer_app\lib\features\onboarding\onboarding_controller.dart:75:    debugPrint('[ONBOARDING] currentUser=${existing?.uid ?? "null"}');
apps/customer_app\lib\features\project\commit_screen.dart:73:      final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app\lib\features\project\commit_screen.dart:74:      final user = authProvider.currentUser;
packages/lib_core\lib\src\components\chat\chat_screen.dart:54:    required this.currentUserUid,
packages/lib_core\lib\src\components\chat\chat_screen.dart:73:  final String currentUserUid;
packages/lib_core\lib\src\components\chat\chat_screen.dart:259:          currentUserUid: widget.currentUserUid,
packages/lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:17:class AuthProviderEmailMagicLink implements AuthProvider {
packages/lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:28:  AppUser? get currentUser => _firebase.currentUser;
packages/lib_core\lib\src\components\chat\chat_bubble.dart:52:    required this.currentUserUid,
packages/lib_core\lib\src\components\chat\chat_bubble.dart:74:  final String currentUserUid;
packages/lib_core\lib\src\components\chat\chat_bubble.dart:101:  bool get _isCustomerMessage => message.authorUid == currentUserUid;
packages/lib_core\lib\src\adapters\auth_provider.dart:167:class AuthException implements Exception {
packages/lib_core\lib\src\adapters\auth_provider.dart:208:class AuthCollisionException extends AuthException {
packages/lib_core\lib\src\adapters\auth_provider.dart:248:abstract class AuthProvider {
packages/lib_core\lib\src\adapters\auth_provider.dart:254:  AppUser? get currentUser;
packages/lib_core\lib\src\adapters\auth_provider_upi_only.dart:18:class AuthProviderUpiOnly implements AuthProvider {
packages/lib_core\lib\src\adapters\auth_provider_upi_only.dart:29:  AppUser? get currentUser => _firebase.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_factory.dart:22:class AuthProviderStrategy {
packages/lib_core\lib\src\adapters\auth_provider_factory.dart:41:class AuthProviderFactory {
packages/lib_core\lib\src\adapters\auth_provider_msg91.dart:25:class AuthProviderMsg91 implements AuthProvider {
packages/lib_core\lib\src\adapters\auth_provider_msg91.dart:41:  AppUser? get currentUser => _firebase.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:21:class AuthProviderFirebase implements AuthProvider {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:51:  AppUser? get currentUser => _toAppUser(_auth.currentUser);
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:60:    final existing = _auth.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:66:      final cred = await _auth.signInAnonymously();
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:169:    final existing = _auth.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:353:    final user = _auth.currentUser;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/lib/features/project/commit_controller.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 534ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 470ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/join_decision_circle.ts functions/test/join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 490ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- firestore.rules | Select-Object -First 240' in C:\Alok\Business Projects\Almira-Project
 succeeded in 668ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=800;$i -le 890;$i++){ '"'{0,5}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 753ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines=Get-Content firestore.rules; for($i=1;$i -le 140;$i++){ '"'{0,5}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 654ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/test/features/auth/dpdp_consent_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 597ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- packages/lib_core/pubspec.yaml packages/lib_core/lib/src/theme/yugma_theme_extension.dart apps/shopkeeper_app/pubspec.yaml apps/customer_app/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 891ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class InvoiceTemplate|devaBodyFontItalic|FontStyle.italic|fontStyle" -n packages apps/customer_app/lib apps/customer_app/test' in C:\Alok\Business Projects\Almira-Project
 succeeded in 509ms:
apps/customer_app/test\features\orders\invoice_template_test.dart:89:        devaBodyFontItalic: fonts.devaBodyItalic,
packages\lib_core\lib\src\theme\yugma_theme_extension.dart:336:        fontStyle: FontStyle.italic,
apps/customer_app/lib\features\orders\invoice_fonts.dart:25:///     by `pw.TextStyle.fontStyle = pw.FontStyle.italic` because Mukta
apps/customer_app/lib\features\orders\invoice_fonts.dart:68:      // synthetic italic via TextStyle.fontStyle, and Mukta has no true
apps/customer_app/lib\features\orders\order_detail_screen.dart:432:        devaBodyFontItalic: fonts.devaBodyItalic,
packages\lib_core\lib\src\invoice\invoice_template.dart:65:class InvoiceTemplate {
packages\lib_core\lib\src\invoice\invoice_template.dart:69:    required this.devaBodyFontItalic,
packages\lib_core\lib\src\invoice\invoice_template.dart:80:  final pw.Font devaBodyFontItalic;
packages\lib_core\lib\src\invoice\invoice_template.dart:135:      font: devaBodyFontItalic,
packages\lib_core\test\invoice\invoice_template_test.dart:36:      devaBodyFontItalic: pw.Font.helveticaOblique(),
packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart:226:            fontStyle: FontStyle.italic,
packages\lib_core\lib\src\components\chat\chat_bubble.dart:135:                fontStyle: FontStyle.italic,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw packages/lib_core/lib/src/invoice/invoice_template.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 524ms:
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
    final shortId = projectId.length > 6
        ? projectId.substring(projectId.length - 6)
        : projectId;
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return 'à¤°à¤¸à¥€à¤¦_${shortId}_$dateStr.pdf';
  }
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/privacy.astro apps/marketing_site/src/pages/terms.astro apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 498ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- functions/src/firestore_backup.ts functions/src/index.ts functions/src/lib/breach_notifier.ts functions/src/multi_tenant_audit.ts functions/test/firestore_backup.test.ts functions/test/breach_notifier.test.ts functions/test/multi_tenant_audit.test.ts functions/package.json functions/required_secrets.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 519ms:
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
index 0000000..0daf1ee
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
+function loadModule(): void {
+  jest.resetModules();
+  jest.isolateModules(() => {
+    require('../src/firestore_backup');
+  });
+}
+
+beforeEach(() => {
+  jest.clearAllMocks();
+  resetEnv();
+  loadModule();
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw functions/src/multi_tenant_audit.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 490ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 510ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw firebase.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 583ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw tools/package.json; Get-Content -Raw tools/tsconfig.json -ErrorAction SilentlyContinue; Get-ChildItem tools' in C:\Alok\Business Projects\Almira-Project
 succeeded in 615ms:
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

{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "lib": ["es2022"],
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": false,
    "sourceMap": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}



    Directory: C:\Alok\Business Projects\Almira-Project\tools


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----          5/7/2026   9:54 AM                dist                                                                 
d-----          5/1/2026   6:10 PM                node_modules                                                         
d-----          5/7/2026  10:12 AM                src                                                                  
-a----          5/4/2026   3:49 PM           3157 audit_phase3_doc_drift.sh                                            
-a----          5/4/2026   3:49 PM           5371 audit_project_patch_imports.sh                                       
-a----          5/7/2026   9:47 AM           4245 download_full_fonts.sh                                               
-a----          5/7/2026  10:12 AM          11969 generate_devanagari_subset.sh                                        
-a----          5/7/2026   9:47 AM           8696 generate_latin_subset.sh                                             
-a----          5/4/2026   3:49 PM            593 jest.config.js                                                       
-a----          5/4/2026   3:49 PM         265245 package-lock.json                                                    
-a----          5/7/2026   9:47 AM            851 package.json                                                         
-a----         4/11/2026   9:27 AM            545 tsconfig.json                                                        



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 3109ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2328ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T14:19:05.538993Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120293 milliseconds

 exited 124 in 120293ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 497ms:
?? .codex-review/
?? docs/prod-readiness-sessions/
?? docs/production-readiness-review-2026-05-06.md
?? docs/reviews/codex-phase-A-prod-readiness-r1.md
?? docs/reviews/codex-phase-A-prod-readiness-r2.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw .firebaserc' in C:\Alok\Business Projects\Almira-Project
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "defineSecret|JOIN_TOKEN_HMAC_SECRET|GITHUB_PAT|params" functions/src -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:
functions/src\generate_wa_me_link.ts:57:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
functions/src\generate_wa_me_link.ts:58:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\update_message_preview.ts:125:  const { shopId, threadId, messageId } = event.params;
functions/src\join_decision_circle.ts:59:    // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
functions/src\join_decision_circle.ts:60:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\provision_new_shop.ts:45:    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
functions/src\trigger_marketing_rebuild.ts:18://   #3: GitHub PAT rotation → update via `firebase functions:secrets:set GITHUB_PAT`
functions/src\trigger_marketing_rebuild.ts:20:// Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
functions/src\trigger_marketing_rebuild.ts:29:import { defineSecret, defineString } from 'firebase-functions/params';
functions/src\trigger_marketing_rebuild.ts:32:// ─── Secrets & params ───
functions/src\trigger_marketing_rebuild.ts:34:const githubPat = defineSecret('GITHUB_PAT');
functions/src\trigger_marketing_rebuild.ts:36:// Repo coords are config, not secrets — set via firebase.json `params` or
functions/src\trigger_marketing_rebuild.ts:73:        shopId: event.params.shopId,
functions/src\trigger_marketing_rebuild.ts:78:    const shopId = event.params.shopId;
functions/src\trigger_marketing_rebuild.ts:151:        'GITHUB_PAT secret is empty — cannot trigger workflow_dispatch. ' +
functions/src\trigger_marketing_rebuild.ts:152:          'Run: firebase functions:secrets:set GITHUB_PAT',
functions/src\lib\hmac_join_token.ts:7:// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
functions/src\lib\hmac_join_token.ts:40: * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
functions/src\lib\hmac_join_token.ts:44:  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
functions/src\lib\hmac_join_token.ts:51:      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
functions/src\lib\hmac_join_token.ts:52:        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw functions/src/index.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 481ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "fcmToken|fcmTokens|notificationToken|operators" -n functions packages apps' in C:\Alok\Business Projects\Almira-Project
 succeeded in 485ms:
functions\test\provision_new_shop.test.ts:178:    // 3 batch.set calls: shop doc, theme doc, operators doc.
functions\test\provision_new_shop.test.ts:202:    // Verify operators doc shape (third call).
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:6://      (so operators can confirm UPI / bank-transfer claims).
packages\lib_core\test\repositories\sprint3_repos_test.dart:69:    test('uses canonical shop-scoped path shops/{shopId}/operators', () async {
packages\lib_core\test\repositories\sprint3_repos_test.dart:85:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:96:    test('listAll returns all operators for the current shop', () async {
packages\lib_core\test\repositories\sprint3_repos_test.dart:137:          .collection('operators')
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
functions\src\shop_deactivation_sweep.ts:33://     operators doc if present.
functions\src\shop_deactivation_sweep.ts:137:/// `fcmToken` once shopkeeper_app starts registering it (MT-2 tracks the
functions\src\shop_deactivation_sweep.ts:146:    .collection('operators')
functions\src\shop_deactivation_sweep.ts:150:    const t = opDoc.data().fcmToken;
packages\lib_core\test\models\sprint3_models_test.dart:101:        reason: 'beta must not be able to manage operators',
functions\src\provision_new_shop.ts:16://   (c) /shops/{slug}/operators/{ownerUid}
functions\src\provision_new_shop.ts:129:    // (c) /shops/{slug}/operators/{ownerUid}
functions\src\provision_new_shop.ts:130:    batch.set(shopRef.collection('operators').doc(ownerUid), {
functions\src\multi_tenant_audit.ts:25:/// so operators can distinguish a breach-triggered freeze from a budget
functions\src\multi_tenant_audit.ts:43:  'operators',
functions\src\multi_tenant_audit.ts:184:      // ── A11 (drift §15.3.I): page operators on every breach ──
functions\src\multi_tenant_audit.ts:209:      // batch chunking — but updatedByUid lets operators distinguish source.
functions\src\multi_tenant_audit.ts:241:/// system_kill_switch) so operators can attribute the flip to the breach
functions\src\lib\breach_notifier.ts:49:/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
functions\src\lib\breach_notifier.ts:62:        .collection('operators')
functions\src\lib\breach_notifier.ts:65:        const t = opDoc.data().fcmToken;
functions\src\lib\breach_notifier.ts:71:      logger.warn('breach_notifier: failed to read operators for shop', {
functions\src\lib\breach_notifier.ts:101:/// Sends a cross-tenant breach FCM page to all operators in the affected
functions\src\kill_switch.ts:77:/// `updatedByUid` field so operators can distinguish automatic flips
functions\src\kill_switch.ts:86:///   - At ≥50% threshold: logs warning + (future) FCM notification to operators
functions\package-lock.json:365:    "node_modules/@babel/plugin-syntax-logical-assignment-operators": {
functions\package-lock.json:367:      "resolved": "https://registry.npmjs.org/@babel/plugin-syntax-logical-assignment-operators/-/plugin-syntax-logical-assignment-operators-7.10.4.tgz",
functions\package-lock.json:2572:        "@babel/plugin-syntax-logical-assignment-operators": "^7.10.4",
packages\lib_core\lib\src\repositories\operator_repo.dart:2:// OperatorRepo — read + write access to /shops/{shopId}/operators/{uid}.
packages\lib_core\lib\src\repositories\operator_repo.dart:52:      .collection('operators');
packages\lib_core\lib\src\repositories\operator_repo.dart:87:  /// List all operators for the current shop. Used by S4.12 Settings.
packages\lib_core\lib\src\repositories\operator_repo.dart:104:        'Failed to list operators: ${e.message ?? e.code}',
packages\lib_core\lib\src\models\voice_note.dart:74:    /// render doesn't need a second read into the operators collection
packages\lib_core\lib\src\models\operator.dart:2:// Operator — Freezed model for /shops/{shopId}/operators/{uid}.
packages\lib_core\lib\src\models\operator.dart:9:// Scoped to `/shops/{shopId}/operators/{googleUid}`. The doc ID is the
packages\lib_core\lib\src\models\operator.dart:72:    /// Add / remove other operators (self-exclusion enforced at rule
packages\lib_core\lib\src\models\operator.dart:85:/// Firestore rules check `isGoogleSignedIn()` + `exists(operators/{uid})`
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:4:// AC #1: 4 sections — shop profile, branding, feature flags, operators
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:185:        _operatorsSection(shopId, strings),
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:362:  Widget _operatorsSection(String shopId, AppStrings strings) {
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:369:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:630:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:682:        .collection('operators')
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:96:  /// Edge case #2: two operators edit simultaneously → last write wins. This
apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:254:  /// writes to Firestore `shops/{shopId}/operators/{uid}/today_tasks/{date}`.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw .github/workflows/deploy-production.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 463ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "customerPhone|customerName|customerUid|phone|email|uid" tools/src -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 595ms:
tools/src\cross_tenant_storage.test.ts:100:// Helper: authenticated customer context (phone sign-in — NOT an operator)
tools/src\cross_tenant_storage.test.ts:102:  return testEnv.authenticatedContext(`cust-${shopId}-uid`, {
tools/src\cross_tenant_storage.test.ts:104:    firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_storage.test.ts:128:  test('customer (phone sign-in) cannot upload voice note (operator-only path)', async () => {
tools/src\cross_tenant_storage.test.ts:165:  test('customer (phone sign-in) cannot upload branding (operator-only path)', async () => {
tools/src\cross_tenant_integrity.test.ts:108:          authorUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:115:        uid: `op-${shopId}-owner`,
tools/src\cross_tenant_integrity.test.ts:133:          customerUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:134:          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
tools/src\cross_tenant_integrity.test.ts:152:          creatorUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:167:          customerId: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:168:          customerUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:180:        .doc(`cust-${shopId}-uid`)
tools/src\cross_tenant_integrity.test.ts:183:          customerId: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:193:        .doc(`cust-${shopId}-uid`)
tools/src\cross_tenant_integrity.test.ts:196:          uid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:281:      // the top-level /operators/{uid} collection seeded above).
tools/src\cross_tenant_integrity.test.ts:288:          uid: `op-${shopId}-owner`,
tools/src\cross_tenant_integrity.test.ts:317:function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
tools/src\cross_tenant_integrity.test.ts:318:  return testEnv.authenticatedContext(uid, {
tools/src\cross_tenant_integrity.test.ts:320:    firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:746:            customerId: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:747:            customerUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:840:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:841:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:852:            authorUid: uid,
tools/src\cross_tenant_integrity.test.ts:861:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:862:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:873:            authorUid: uid,
tools/src\cross_tenant_integrity.test.ts:882:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:883:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:891:            feedbackId: 'fb-spoof-uid',
tools/src\cross_tenant_integrity.test.ts:930:  // a tenant-scoped predicate (customerUid match OR isShopOperator(shopId)).
tools/src\cross_tenant_integrity.test.ts:950:      // claim but whose UID matches the customerUid stored on the thread.
tools/src\cross_tenant_integrity.test.ts:951:      const uid = 'cust-shop_0-uid';
tools/src\cross_tenant_integrity.test.ts:953:        .authenticatedContext(uid, {
tools/src\cross_tenant_integrity.test.ts:1003:    // phone-collision merge path while every other surface — rules,
tools/src\cross_tenant_integrity.test.ts:1035:          .doc('uid_legacy_probe')
tools/src\cross_tenant_integrity.test.ts:1038:            uid: 'uid_legacy_probe',
tools/src\cross_tenant_integrity.test.ts:1199:          customerUid: 'op-shop_1-owner',
tools/src\cross_tenant_integrity.test.ts:1221:    test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
tools/src\cross_tenant_integrity.test.ts:1229:          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
tools/src\cross_tenant_integrity.test.ts:1252:          customerUid: 'alice', // matches caller
tools/src\cross_tenant_integrity.test.ts:1276:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1303:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1327:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1361:          customerUid: 'google-no-claim',
tools/src\cross_tenant_integrity.test.ts:1392:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1415:      // Seed a draft project owned by anon uid 'alice', then have anon
tools/src\cross_tenant_integrity.test.ts:1417:      // not phone-verified.
tools/src\cross_tenant_integrity.test.ts:1425:            customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1451:    test('Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)', async () => {
tools/src\cross_tenant_integrity.test.ts:1453:      // Customer UIDs (anonymous or phone-verified) never receive a shopId
tools/src\cross_tenant_integrity.test.ts:1457:      // changes from 'anonymous' to 'phone' but the shopId claim never
tools/src\cross_tenant_integrity.test.ts:1461:        firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:1471:          customerUid: 'returning-customer',
tools/src\cross_tenant_integrity.test.ts:1499:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1520:          customerUid: 'op-shop_1-owner',
tools/src\cross_tenant_integrity.test.ts:1527:    test('chatThread create requires customerUid to match caller uid', async () => {
tools/src\cross_tenant_integrity.test.ts:1532:          customerUid: 'some-other-user',
tools/src\cross_tenant_integrity.test.ts:1545:          customerUid: 'cust-shop_1-uid',
tools/src\cross_tenant_integrity.test.ts:1564:    test('chatThread update cannot mutate customerUid (field allowlist)', async () => {
tools/src\cross_tenant_integrity.test.ts:1572:          .update({ customerUid: 'attacker-uid' }),
tools/src\cross_tenant_integrity.test.ts:1613:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:1614:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1632:      // `customerUid == auth.uid || isShopOperator` predicate, so the
tools/src\cross_tenant_integrity.test.ts:1637:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:1638:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1675:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:1676:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1706:    test('non-member (wrong uid, same shop) cannot send message in a thread they do not own', async () => {
tools/src\cross_tenant_integrity.test.ts:1707:      // stranger-uid has shopId:'shop_1' claim but is NOT thread-p1's customerUid
tools/src\cross_tenant_integrity.test.ts:1708:      // and is not an operator (phone sign-in). Must be denied.
tools/src\cross_tenant_integrity.test.ts:1710:        .authenticatedContext('stranger-uid', {
tools/src\cross_tenant_integrity.test.ts:1712:          firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:1723:            authorUid: 'stranger-uid',
tools/src\cross_tenant_integrity.test.ts:1731:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:1732:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1741:            authorUid: uid,
tools/src\cross_tenant_integrity.test.ts:1751:      const uid = 'cust-shop_0-uid';
tools/src\cross_tenant_integrity.test.ts:1752:      const db = ctxAsCustomer('shop_0', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1758:          .doc(uid)
tools/src\cross_tenant_integrity.test.ts:1764:      const uid = 'cust-shop_0-uid';
tools/src\cross_tenant_integrity.test.ts:1765:      const db = ctxAsCustomer('shop_0', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1771:          .doc(uid)
tools/src\cross_tenant_integrity.test.ts:1772:          .update({ customerId: 'attacker-uid' }),
tools/src\cross_tenant_integrity.test.ts:1779:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:1780:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1786:          .doc(uid)
tools/src\cross_tenant_integrity.test.ts:1794:      // phone-verified shop_1 customer has shopId:'shop_1' claim — must not
tools/src\cross_tenant_integrity.test.ts:1800:          creatorUid: 'cust-shop_1-uid',
tools/src\cross_tenant_integrity.test.ts:1815:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:1823:            customerUid: uid,
tools/src\cross_tenant_integrity.test.ts:1824:            customerId: uid,
tools/src\cross_tenant_integrity.test.ts:1831:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:1836:          primaryCustomerUid: uid,
tools/src\cross_tenant_integrity.test.ts:1847:    // for phone-verified customers exposed this surface (Codex r5 finding).
tools/src\cross_tenant_integrity.test.ts:1870:    test('Phase 5C — anon DC create denied when project is owned by a different uid', async () => {
tools/src\cross_tenant_integrity.test.ts:1875:          customerUid: 'bob',
tools/src\cross_tenant_integrity.test.ts:1904:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1932:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1960:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:1988:          customerUid: 'alice',
tools/src\cross_tenant_integrity.test.ts:2040:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:2041:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2048:          .update({ personas: [{ role: 'mummy-ji', uid }], updatedAt: new Date() }),
tools/src\cross_tenant_integrity.test.ts:2055:    // Phase 5B's null-claim widening lets phone-verified customers (who never
tools/src\cross_tenant_integrity.test.ts:2062:    test('Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can read own DC', async () => {
tools/src\cross_tenant_integrity.test.ts:2068:          customerUid: 'returning-customer',
tools/src\cross_tenant_integrity.test.ts:2087:        firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:2095:    test('Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can update own DC personas', async () => {
tools/src\cross_tenant_integrity.test.ts:2100:          customerUid: 'returning-customer',
tools/src\cross_tenant_integrity.test.ts:2119:        firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:2124:          personas: [{ role: 'mummy-ji', uid: 'returning-customer' }],
tools/src\cross_tenant_integrity.test.ts:2135:          customerUid: 'bob',
tools/src\cross_tenant_integrity.test.ts:2154:        firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:2190:              authorUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:2214:      // stranger-uid has shopId:'shop_1' claim but is not thread-p1's customerUid
tools/src\cross_tenant_integrity.test.ts:2215:      // and is not a shop operator (phone sign-in).
tools/src\cross_tenant_integrity.test.ts:2217:        .authenticatedContext('stranger-uid', {
tools/src\cross_tenant_integrity.test.ts:2219:          firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:2230:          .update({ readByUids: ['stranger-uid'] }),
tools/src\cross_tenant_integrity.test.ts:2234:    test('thread owner (customerUid) can update readByUids (no false positive)', async () => {
tools/src\cross_tenant_integrity.test.ts:2235:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:2236:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2245:          .update({ readByUids: [uid] }),
tools/src\cross_tenant_integrity.test.ts:2273:      const uid = 'cust-shop_0-uid';
tools/src\cross_tenant_integrity.test.ts:2274:      const db = ctxAsCustomer('shop_0', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2280:          .doc(uid)
tools/src\cross_tenant_integrity.test.ts:2286:      const uid = 'cust-shop_0-uid';
tools/src\cross_tenant_integrity.test.ts:2287:      const db = ctxAsCustomer('shop_0', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2293:          .doc(uid)
tools/src\cross_tenant_integrity.test.ts:2299:      const uid = 'cust-shop_1-uid';
tools/src\cross_tenant_integrity.test.ts:2300:      const db = ctxAsCustomer('shop_1', uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2306:          .doc(uid)
tools/src\cross_tenant_integrity.test.ts:2318:          .doc('cust-shop_1-uid')
tools/src\cross_tenant_integrity.test.ts:2347:            customerId: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:2348:            customerUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:2360:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2362:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2379:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2381:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2398:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2400:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2417:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2419:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2461:          .update({ customerId: 'attacker-uid', state: 'draft' }),
tools/src\cross_tenant_integrity.test.ts:2506:            customerId: 'cust-shop_1-uid',
tools/src\cross_tenant_integrity.test.ts:2507:            customerUid: 'cust-shop_1-uid',
tools/src\cross_tenant_integrity.test.ts:2537:            customerId: 'cust-shop_1-uid',
tools/src\cross_tenant_integrity.test.ts:2538:            customerUid: 'cust-shop_1-uid',
tools/src\cross_tenant_integrity.test.ts:2596:            customerId: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:2597:            customerUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:2610:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2612:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2625:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2627:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2640:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2644:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2657:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2659:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2676:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2678:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2691:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2693:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2707:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2709:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2728:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2730:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2747:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2749:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2762:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2767:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2782:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2784:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2805:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2807:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2827:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2829:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2852:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2857:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2871:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2873:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2888:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2890:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2910:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2912:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2931:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2933:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2952:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2954:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2971:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2973:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:2983:            customerPhone: '+919876543210',
tools/src\cross_tenant_integrity.test.ts:2992:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:2994:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3013:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:3015:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3026:            customerPhone: '+919876543210',
tools/src\cross_tenant_integrity.test.ts:3035:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:3037:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3047:            customerPhone: '+919876543210',
tools/src\cross_tenant_integrity.test.ts:3057:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:3062:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3079:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:3081:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3098:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:3100:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3117:      const uid = `cust-${shopId}-uid`;
tools/src\cross_tenant_integrity.test.ts:3119:      const db = ctxAsCustomer(shopId, uid).firestore();
tools/src\cross_tenant_integrity.test.ts:3216:          customerUid: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:3217:          customerId: `cust-${shopId}-uid`,
tools/src\cross_tenant_integrity.test.ts:3552:    function ctxAsAnonCustomer(uid: string) {
tools/src\cross_tenant_integrity.test.ts:3553:      return testEnv.authenticatedContext(uid, {
tools/src\cross_tenant_integrity.test.ts:3565:    function ctxAsPhoneCustomer(uid: string) {
tools/src\cross_tenant_integrity.test.ts:3566:      return testEnv.authenticatedContext(uid, {
tools/src\cross_tenant_integrity.test.ts:3567:        firebase: { sign_in_provider: 'phone' },
tools/src\cross_tenant_integrity.test.ts:3572:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3576:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3582:    test('phone-verified customer of shop_1 can create OWN consent record', async () => {
tools/src\cross_tenant_integrity.test.ts:3583:      const db = ctxAsPhoneCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3587:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3594:      // The seeded cust-shop_1-uid is signed in but tries to write into the
tools/src\cross_tenant_integrity.test.ts:3596:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3600:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3612:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3621:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3625:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3636:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3649:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3660:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3673:            'shops/shop_2/customers/cust-shop_2-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3684:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3693:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3697:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3709:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3721:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3731:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3741:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3751:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3756:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3760:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3770:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3774:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3789:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3793:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3804:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3808:            'shops/shop_1/customers/cust-shop_1-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3818:      // No customer doc seeded for this brand-new uid; the exists() guard
tools/src\cross_tenant_integrity.test.ts:3820:      const orphanUid = 'cust-orphan-uid';
tools/src\cross_tenant_integrity.test.ts:3834:            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
tools/src\cross_tenant_integrity.test.ts:3843:      const db = ctxAsAnonCustomer('cust-shop_1-uid').firestore();
tools/src\cross_tenant_integrity.test.ts:3847:            'shops/shop_0/customers/cust-shop_0-uid/consentLog',
tools/src\seed_prod_catalog.ts:18://   2. PII scrubbing: any source doc with customerPhone/customerName/
tools/src\seed_prod_catalog.ts:19://      customerUid (non-system) or any field whose name matches /phone|email/
tools/src\seed_prod_catalog.ts:20://      or /uid/ with a non-system-shaped value is SKIPPED entirely (not
tools/src\seed_prod_catalog.ts:133:  'customerPhone',
tools/src\seed_prod_catalog.ts:134:  'customerName',
tools/src\seed_prod_catalog.ts:135:  'customerUid',
tools/src\seed_prod_catalog.ts:181:    // (e.g. phone stored as a number) is also caught.
tools/src\seed_prod_catalog.ts:191:    if (/phone/.test(keyLower)) {
tools/src\seed_prod_catalog.ts:194:        return { skip: true, reason: `phone-shaped value in field '${k}'` };
tools/src\seed_prod_catalog.ts:198:    if (/email/.test(keyLower)) {
tools/src\seed_prod_catalog.ts:201:        return { skip: true, reason: `email-shaped value in field '${k}'` };
tools/src\seed_prod_catalog.ts:205:    // 'uid' substring in field name — but exclude shopId (always system).
tools/src\seed_prod_catalog.ts:206:    if (/uid/.test(keyLower) && k !== 'shopId') {
tools/src\seed_prod_catalog.ts:209:      // *uid field that isn't system-prefixed is treated as real-user PII.
tools/src\seed_prod_catalog.ts:211:        return { skip: true, reason: `firebase-auth-shaped uid in field '${k}'` };
tools/src\re-provision-operator.ts:9://     --email anshutiwari183@gmail.com \
tools/src\re-provision-operator.ts:14://   1. Looks up the Firebase Auth user by email (Google-provider UID)
tools/src\re-provision-operator.ts:16://   3. Updates the /shops/{shop}/operators/{uid} doc with the real UID
tools/src\re-provision-operator.ts:36:  const uid = user.uid;
tools/src\re-provision-operator.ts:37:  console.log(`   UID: ${uid}`);
tools/src\re-provision-operator.ts:41:  await admin.auth().setCustomUserClaims(uid, { shopId: SHOP, role: ROLE });
tools/src\re-provision-operator.ts:44:  console.log(`\n📝 Upserting operator doc /shops/${SHOP}/operators/${uid}...`);
tools/src\re-provision-operator.ts:49:    .doc(uid)
tools/src\re-provision-operator.ts:52:        uid,
tools/src\re-provision-operator.ts:54:        email: EMAIL,
tools/src\re-provision-operator.ts:55:        displayName: user.displayName ?? user.email ?? EMAIL,
tools/src\re-provision-operator.ts:58:        googleProviderId: user.providerData.find((p) => p.providerId === 'google.com')?.uid ?? null,
tools/src\seed_synthetic_shop_0.ts:120:      uid: shop.ownerUid,
tools/src\seed_synthetic_shop_0.ts:121:      email: shop.ownerEmail,
tools/src\seed_synthetic_shop_0.ts:122:      emailVerified: true,
tools/src\seed_synthetic_shop_0.ts:163:  // 4. /operators/{uid}
tools/src\seed_synthetic_shop_0.ts:165:    uid: shop.ownerUid,
tools/src\seed_synthetic_shop_0.ts:169:    email: shop.ownerEmail,
tools/src\seed_synthetic_shop_0.ts:178:    phoneNumber: '+919999900001',
tools/src\seed_synthetic_shop_0.ts:306:    authorUid: 'cust-1-uid-placeholder',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw analysis_options.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1947ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class YugmaFonts|devaBody|fontFamilyDevanagari" packages/lib_core/lib/src/theme/yugma_theme_extension.dart packages/lib_core/lib -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 726ms:
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:52:    required this.fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:53:    required this.fontFamilyDevanagariBody,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:98:      fontFamilyDevanagariDisplay: tokens.fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:99:      fontFamilyDevanagariBody: tokens.fontFamilyDevanagariBody,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:188:  final String fontFamilyDevanagariDisplay;
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:191:  final String fontFamilyDevanagariBody;
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:265:        fontFamily: fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:276:        fontFamily: fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:287:        fontFamily: fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:298:        fontFamily: fontFamilyDevanagariBody,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:310:        fontFamily: fontFamilyDevanagariBody,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:385:      fontFamilyDevanagariDisplay: fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:386:      fontFamilyDevanagariBody: fontFamilyDevanagariBody,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:439:      fontFamilyDevanagariDisplay: t < 0.5
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:440:          ? fontFamilyDevanagariDisplay
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:441:          : other.fontFamilyDevanagariDisplay,
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:442:      fontFamilyDevanagariBody:
packages/lib_core/lib/src/theme/yugma_theme_extension.dart:443:          t < 0.5 ? fontFamilyDevanagariBody : other.fontFamilyDevanagariBody,
packages/lib_core/lib\src\invoice\invoice_template.dart:68:    required this.devaBodyFont,
packages/lib_core/lib\src\invoice\invoice_template.dart:69:    required this.devaBodyFontItalic,
packages/lib_core/lib\src\invoice\invoice_template.dart:77:  final pw.Font devaBodyFont;
packages/lib_core/lib\src\invoice\invoice_template.dart:80:  final pw.Font devaBodyFontItalic;
packages/lib_core/lib\src\invoice\invoice_template.dart:128:    final bodyStyle = pw.TextStyle(font: devaBodyFont, fontSize: 11);
packages/lib_core/lib\src\invoice\invoice_template.dart:130:        font: devaBodyFont, fontSize: 11, fontWeight: pw.FontWeight.bold);
packages/lib_core/lib\src\invoice\invoice_template.dart:135:      font: devaBodyFontItalic,
packages/lib_core/lib\src\invoice\invoice_template.dart:139:    final captionStyle = pw.TextStyle(font: devaBodyFont, fontSize: 9);
packages/lib_core/lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:100:                    fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:110:                    fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\shopkeeper_face_frame.dart:93:          fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:380:                                              theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:404:                                                  .fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:431:                                          theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:508:                      fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:574:                              fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:654:                            fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:667:                            fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:762:                          fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:800:                        fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:894:              fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:905:              fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:994:                fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1029:                    fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1191:                      fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1253:                          fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1337:              fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\bharosa_landing\bharosa_landing.dart:1348:              fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\chat\price_proposal_bubble.dart:146:            fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:52:    required this.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:53:    required this.fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:98:      fontFamilyDevanagariDisplay: tokens.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:99:      fontFamilyDevanagariBody: tokens.fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:188:  final String fontFamilyDevanagariDisplay;
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:191:  final String fontFamilyDevanagariBody;
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:265:        fontFamily: fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:276:        fontFamily: fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:287:        fontFamily: fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:298:        fontFamily: fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:310:        fontFamily: fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:385:      fontFamilyDevanagariDisplay: fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:386:      fontFamilyDevanagariBody: fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:439:      fontFamilyDevanagariDisplay: t < 0.5
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:440:          ? fontFamilyDevanagariDisplay
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:441:          : other.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:442:      fontFamilyDevanagariBody:
packages/lib_core/lib\src\theme\yugma_theme_extension.dart:443:          t < 0.5 ? fontFamilyDevanagariBody : other.fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\tokens.dart:145:class YugmaFonts {
packages/lib_core/lib\src\theme\tokens.dart:154:  static const String devaBody = 'Mukta';
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:108:    required String fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:111:    required String fontFamilyDevanagariBody,
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:221:        fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:222:        fontFamilyDevanagariBody: 'Mukta',
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:268:      fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:269:      fontFamilyDevanagariBody: 'Mukta',
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:312:        fontFamilyDevanagariDisplay: 'Tiro Devanagari Hindi',
packages/lib_core/lib\src\theme\shop_theme_tokens.dart:313:        fontFamilyDevanagariBody: 'Mukta',
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:360:              fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:382:                fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:410:                      fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:439:              fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:554:                      fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:584:                      fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:654:                fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:664:                fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\sku_detail_card.dart:698:            fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\golden_hour_photo_view.dart:131:                        fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:127:                                  fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:194:                  fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:213:            fontFamily: theme.fontFamilyDevanagariDisplay,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:242:            fontFamily: theme.fontFamilyDevanagariBody,
packages/lib_core/lib\src\components\browse\curated_shortlist_card.dart:270:              fontFamily: theme.fontFamilyDevanagariBody,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem apps/customer_app -Filter pubspec.lock; Get-ChildItem apps/shopkeeper_app -Filter pubspec.lock; Get-Content apps/customer_app/pubspec.lock -TotalCount 5 -ErrorAction SilentlyContinue' in C:\Alok\Business Projects\Almira-Project
 succeeded in 578ms:


    Directory: C:\Alok\Business Projects\Almira-Project\apps\customer_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          46511 pubspec.lock                                                         


    Directory: C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/7/2026  10:13 AM          49791 pubspec.lock                                                         
# Generated by pub
# See https://dart.dev/tools/pub/glossary#lockfile
packages:
  _fe_analyzer_shared:
    dependency: transitive



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git ls-files apps/customer_app/pubspec.lock apps/shopkeeper_app/pubspec.lock; git diff -- apps/customer_app/pubspec.lock | Select-Object -First 10' in C:\Alok\Business Projects\Almira-Project
 succeeded in 636ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- apps/marketing_site/package-lock.json apps/marketing_site/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 630ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/marketing_site/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 524ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw functions/src/trigger_marketing_rebuild.ts | Select-String -Pattern "onDocument|secrets|defineSecret|defineString" -Context 3,5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 632ms:

> // =============================================================================
// triggerMarketingRebuild â€” PRD M5.5 + SAD v1.0.4 Â§7 Function 6.
//
// Watches writes to `shops/{shopId}/theme/current` and triggers a GitHub
// Actions workflow_dispatch to rebuild the Astro marketing site for that shop.
//
// Per M5.5 ACs:
//   AC #1: Cloud Function triggered by writes to shops/{shopId}/theme/current
//   AC #2: Calls GitHub Actions workflow_dispatch on ci-marketing.yml
//   AC #3: CI workflow runs Astro build for affected shop only (shop_id input)
//   AC #6: Nightly cron also rebuilds (configured in ci-marketing.yml, not here)
//   AC #7: Failed builds notify ops via email (configured in ci-marketing.yml)
//
// Edge cases:
//   #1: Multiple theme updates within 60s â†’ debounce via transactional
//       read-check-write on system/marketing_builds (F4 TOCTOU fix)
//   #2: Build fails â†’ previous version stays deployed (Firebase Hosting default)
//   #3: GitHub PAT rotation â†’ update via `firebase functions:secrets:set GITHUB_PAT`
//
// Security: GitHub PAT is stored as a Firebase Functions secret (defineSecret).
// The PAT needs `actions:write` scope on the target repo only.
//
// Free-tier: GitHub Actions free for public repos / 2000 min/month private.
// Cloud Functions free tier covers this easily at one-shop scale.
// =============================================================================

import * as admin from 'firebase-admin';
import { onDocumentWritten } from 'firebase-functions/v2/firestore';
import { defineSecret, defineString } from 'firebase-functions/params';
import { logger } from 'firebase-functions/v2';

// â”€â”€â”€ Secrets & params â”€â”€â”€

const githubPat = defineSecret('GITHUB_PAT');

// Repo coords are config, not secrets â€” set via firebase.json `params` or
// `.env.{alias}` files. Defaults match the current production repo so
// existing deployments need no action.
const githubOwner = defineString('GITHUB_OWNER', { default: 'aloktiwarigit' });
const githubRepo = defineString('GITHUB_REPO', { default: 'sunil_trading_comp' });

// â”€â”€â”€ Constants â”€â”€â”€

const GITHUB_WORKFLOW_FILE = 'ci-marketing.yml';

/// Debounce tracking document path.
const REBUILD_STATUS_COLLECTION = 'system';
const REBUILD_STATUS_DOC = 'marketing_builds';

/// Minimum interval between rebuilds in milliseconds (60 seconds per Edge #1).
const DEBOUNCE_MS = 60_000;

// â”€â”€â”€ Cloud Function â”€â”€â”€

/// Triggered whenever any field in `shops/{shopId}/theme/current` is written.
/// Debounces rapid updates (Edge #1) and dispatches a GitHub Actions workflow
/// to rebuild + deploy the marketing site for the affected shop.
export const triggerMarketingRebuild = onDocumentWritten(
  {
    document: 'shops/{shopId}/theme/current',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 30,
    secrets: [githubPat],
  },
  async (event) => {
    // â”€â”€ F5: Skip delete events â”€â”€
    // onDocumentWritten fires on create, update, AND delete. When the theme
    // document is deleted (e.g. shopDeactivationSweep per ADR-013 DPDP),
    // there is no theme to rebuild â€” exit early. Create + update proceed.
    if (!event.data?.after?.exists) {
      logger.info('Theme document deleted â€” skipping rebuild', {
        shopId: event.params.shopId,
      });
      return;
    }

    const shopId = event.params.shopId;

    logger.info('Theme update detected', { shopId });

    // â”€â”€ F4: Transactional debounce â”€â”€
    // Use a Firestore transaction for atomic read-check-write on
    // system/marketing_builds. This prevents two concurrent invocations
    // from both passing the debounce window and dispatching duplicate
    // workflow_dispatch calls (TOCTOU fix).
    const db = admin.firestore();
    const statusRef = db
      .collection(REBUILD_STATUS_COLLECTION)
      .doc(REBUILD_STATUS_DOC);

    const lastTriggeredField = `lastTriggeredAt_${shopId}`;

    let shouldDispatch: boolean;
    try {
      shouldDispatch = await db.runTransaction(async (txn) => {
        const statusDoc = await txn.get(statusRef);
        const statusData = statusDoc.data() ?? {};
        const lastTriggered = statusData[lastTriggeredField];

        if (lastTriggered) {
          const lastTriggeredMs =
            lastTriggered instanceof admin.firestore.Timestamp
              ? lastTriggered.toMillis()
              : typeof lastTriggered === 'number'
                ? lastTriggered
                : 0;

          const elapsed = Date.now() - lastTriggeredMs;
          if (elapsed < DEBOUNCE_MS) {
            logger.info('Debounced â€” rebuild already triggered recently', {
              shopId,
              elapsedMs: elapsed,
              debounceMs: DEBOUNCE_MS,
            });
            return false;
          }
        }

        // Claim the debounce slot atomically. Any concurrent transaction
        // that reads after this commit will see the fresh timestamp and
        // be debounced.
        txn.set(
          statusRef,
          {
            [lastTriggeredField]:
              admin.firestore.FieldValue.serverTimestamp(),
            lastShopId: shopId,
          },
          { merge: true },
        );
        return true;
      });
    } catch (err) {
      // Fail closed: nightly cron (AC #6) will catch any missed rebuilds.
      logger.error('Debounce transaction failed â€” skipping dispatch', {
        shopId,
        error: err instanceof Error ? err.message : String(err),
      });
      return;
    }

    if (!shouldDispatch) {
      return;
    }

    // â”€â”€ Dispatch GitHub Actions workflow â”€â”€
    const pat = githubPat.value();
    if (!pat) {
      logger.error(
        'GITHUB_PAT secret is empty â€” cannot trigger workflow_dispatch. ' +
          'Run: firebase functions:secrets:set GITHUB_PAT',
      );
      return;
    }

    const dispatchUrl =
      `https://api.github.com/repos/${githubOwner.value()}/${githubRepo.value()}` +
      `/actions/workflows/${GITHUB_WORKFLOW_FILE}/dispatches`;

    try {
      const response = await fetch(dispatchUrl, {
        method: 'POST',
        headers: {
          Accept: 'application/vnd.github.v3+json',
          Authorization: `Bearer ${pat}`,
          'Content-Type': 'application/json',
          'User-Agent': 'yugma-dukaan-cloud-function',
        },
        body: JSON.stringify({
          ref: 'main',
          inputs: {
            shop_id: shopId,
          },
        }),
      });

      if (response.status === 204) {
        logger.info('GitHub Actions workflow_dispatch successful', {
          shopId,
          dispatchUrl,
        });
      } else {
        const body = await response.text();
        logger.error('GitHub Actions workflow_dispatch failed', {
          shopId,
          status: response.status,
          body,
        });
        return;
      }
    } catch (err) {
      logger.error('Network error calling GitHub Actions', {
        shopId,
        error: err instanceof Error ? err.message : String(err),
      });
      return;
    }

    logger.info('Marketing rebuild triggered successfully', { shopId });
  },
);




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 1b92e3b52a6eecc6a7c60bee650ccaba2378497c -- tools/download_full_fonts.sh tools/generate_devanagari_subset.sh tools/generate_latin_subset.sh' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1109ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/test/features/orders/invoice_template_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 468ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter test test/features/orders/invoice_template_test.dart' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T14:24:17.102234Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 180.3 seconds
Output:
command timed out after 180285 milliseconds

 exited 124 in 180285ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\apps\marketing_site
2026-05-07T14:24:27.876679Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3.3 seconds
Output:

> yugma-dukaan-marketing@1.0.0 build
> astro build

10:24:27 [types] Generated 37ms
10:24:27 [build] output: "static"
10:24:27 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
10:24:27 [build] Collecting build info...
10:24:27 [build] ✓ Completed in 47ms.
10:24:27 [build] Building static entrypoints...
10:24:27 [ERROR] [vite] [31mx[39m Build failed in 19ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

 exited 1 in 3344ms:

> yugma-dukaan-marketing@1.0.0 build
> astro build

10:24:27 [types] Generated 37ms
10:24:27 [build] output: "static"
10:24:27 [build] directory: C:\Alok\Business Projects\Almira-Project\apps\marketing_site\dist\
10:24:27 [build] Collecting build info...
10:24:27 [build] ✓ Completed in 47ms.
10:24:27 [build] Building static entrypoints...
10:24:27 [ERROR] [vite] [31mx[39m Build failed in 19ms
[@astro/plugin-build-pages] Could not load  @astro-page:src/pages/.well-known/assetlinks.json@_@ts: spawn EPERM
  Stack trace:
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.execFile (node:child_process:349:17)
    at optimizeSafeRealPathSync (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:17165:3)
    at getRealPath (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:45901:16)
    at tryCleanFsResolve (file:///C:/Alok/Business%20Projects/Almira-Project/apps/marketing_site/node_modules/vite/dist/node/chunks/dep-BK3b2jBa.js:46337:30)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "node -e \"const f=require('firebase-admin/firestore'); console.log(Object.keys(f).filter(k=>k.includes('v')||k==='v1')); console.log(typeof f.v1?.FirestoreAdminClient)\"" in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 710ms:
[ 'v1' ]
function

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/pubspec.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 492ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/lib/features/onboarding/onboarding_controller.dart; Get-Content -Raw packages/lib_core/lib/src/services/session_bootstrap.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 551ms:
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
      market: tokens.marketArea,
      createdAt: DateTime.now(),
      activeFromDay: DateTime.now(),
    );
  }

  /// Normalize Firestore Timestamp â†’ ISO8601 for Freezed JSON round-trip.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}

// =============================================================================
// SessionBootstrap â€” verifies the persisted Firebase Auth session on app boot.
//
// PRD I6.3 Walking Skeleton â€” founder hard requirement: "every time user
// logs in should not use authentication." Firebase Auth SDK persists the
// refresh token automatically on all platforms (IndexedDB on web,
// SharedPreferences on Android, Keychain on iOS) â€” but we want explicit
// telemetry and a well-defined bootstrap entry point so:
//
//   1. Any future regression in Firebase SDK persistence behavior is
//      caught by Crashlytics instead of silently degrading UX
//   2. Analytics has a distinct event for "session survived app restart"
//      vs "user signed in fresh" so the Month 3 success gate can measure
//      silent-sign-in rate empirically
//   3. main.dart has a single line to call, rather than sprinkling
//      conditional auth logic across every entrypoint
//
// Behavior:
//   - On first launch: currentUser is null. No event fired.
//   - On subsequent launch with persisted refresh token: currentUser is
//     populated by Firebase SDK before our check runs. We fire the
//     `session_restored_from_refresh_token` analytics event with the
//     user's tier as a parameter and return the AppUser.
//   - On subsequent launch where persistence was expected but empty
//     (regression detection): log to Crashlytics as a non-fatal error.
//
// Must be called AFTER FirebaseClient.initialize() and BEFORE any screen
// that conditionally renders based on auth state. Typically from main()
// right after Observability.initialize().
// =============================================================================

import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';

import '../adapters/auth_provider.dart';
import '../observability/analytics_events.dart';

/// Outcome of the boot-time session check.
enum SessionBootstrapOutcome {
  /// No persisted user found â€” this is a first launch (or user previously
  /// signed out). The caller's UI should route to anonymous sign-in.
  firstLaunchOrSignedOut,

  /// A persisted user was restored from the refresh token successfully.
  /// The caller's UI should route directly to the landing screen.
  sessionRestored,
}

/// Result object â€” includes both the outcome enum and the restored user
/// (null when outcome is [SessionBootstrapOutcome.firstLaunchOrSignedOut]).
class SessionBootstrapResult {
  const SessionBootstrapResult({
    required this.outcome,
    this.restoredUser,
  });

  final SessionBootstrapOutcome outcome;
  final AppUser? restoredUser;
}

/// The bootstrap service.
class SessionBootstrap {
  SessionBootstrap._();

  static final Logger _log = Logger('SessionBootstrap');

  /// Inspect the current AuthProvider for a persisted user.
  ///
  /// Must be called after [FirebaseClient.initialize] so the Firebase
  /// SDK has had a chance to restore the refresh token from platform
  /// storage.
  ///
  /// [analytics] and [crashlytics] are optional for testability â€” in
  /// production main() MUST pass both (enforced by the assert below in
  /// release builds per Sprint 2.1 code review finding C8: a production
  /// caller that forgot to pass crashlytics would silently ship without
  /// user ID on crashes, making crash triage much harder).
  static Future<SessionBootstrapResult> verifyPersistedUser({
    required AuthProvider authProvider,
    FirebaseAnalytics? analytics,
    FirebaseCrashlytics? crashlytics,
  }) async {
    // Production misconfiguration guard â€” in release builds, both
    // analytics and crashlytics must be non-null. Debug and test runs
    // are exempt so unit tests can exercise the bootstrap logic without
    // wiring real Firebase SDKs.
    if (kReleaseMode) {
      if (analytics == null || crashlytics == null) {
        throw StateError(
          'SessionBootstrap.verifyPersistedUser called in release mode '
          'without analytics and/or crashlytics â€” this is a production '
          'misconfiguration. Pass Observability.analytics + '
          'Observability.crashlytics from main.dart.',
        );
      }
    }

    final user = authProvider.currentUser;

    if (user == null) {
      _log.info('no persisted user â€” first launch or signed-out state');
      return const SessionBootstrapResult(
        outcome: SessionBootstrapOutcome.firstLaunchOrSignedOut,
      );
    }

    _log.info(
      'session restored from refresh token: uid=${user.uid} '
      'tier=${user.tier} phoneVerified=${user.isPhoneVerified}',
    );

    // PRD I6.3 â€” fire analytics event so the Month 3 gate can measure
    // silent-sign-in rate empirically. Event name is scoped under the
    // existing auth_ namespace for discoverability in the Firebase
    // Analytics dashboard.
    if (analytics != null) {
      unawaited(
        analytics.logEvent(
          name: AnalyticsEvents.sessionRestoredFromRefreshToken,
          parameters: <String, Object>{
            'tier': user.tier.name,
            'is_phone_verified': user.isPhoneVerified ? 1 : 0,
          },
        ),
      );
    }

    // Set the user ID on Crashlytics so any subsequent crash is tied to
    // this UID without exposing phone number (which would violate
    // DPDP Act minimization).
    if (crashlytics != null) {
      unawaited(crashlytics.setUserIdentifier(user.uid));
    }

    return SessionBootstrapResult(
      outcome: SessionBootstrapOutcome.sessionRestored,
      restoredUser: user,
    );
  }

  /// Test-only reset hook. Exposed via `@visibleForTesting` so production
  /// callers cannot accidentally reach it.
  @visibleForTesting
  static void resetForTest() {
    _log.clearListeners();
  }
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"createAnonymous|CustomerRepo\\(\" -n apps/customer_app packages/lib_core/lib/src/services packages/lib_core/lib/src/repositories" in C:\Alok\Business Projects\Almira-Project
 succeeded in 498ms:
packages/lib_core/lib/src/repositories\customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
packages/lib_core/lib/src/repositories\customer_repo.dart:31:  CustomerRepo({
packages/lib_core/lib/src/repositories\customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {
packages/lib_core/lib/src/repositories\customer_repo.dart:100:    _log.info('createAnonymous uid=$uid');
apps/customer_app\lib\features\project\commit_controller.dart:184:    final customerRepo = CustomerRepo(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw packages/lib_core/lib/src/repositories/customer_repo.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 546ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"createAnonymous\\(\" -n ." in C:\Alok\Business Projects\Almira-Project
 succeeded in 567ms:
.\firestore.rules:858:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:240:      await customerRepo.createAnonymous(user.uid);
.\packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:301:      await customerRepo.createAnonymous(sourceUid);
.\packages\lib_core\lib\src\repositories\customer_repo.dart:11://   - createAnonymous(uid) — first-time anonymous customer doc creation
.\packages\lib_core\lib\src\repositories\customer_repo.dart:84:  Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-20260428-1937-pass.md:7434:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-20260428-1919-final.md:5429:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r4.md:1156:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r4.md:11444://   - createAnonymous(uid) â€” first-time anonymous customer doc creation
.\docs\reviews\codex-phase-5b-r4.md:11517:  Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-20260428-1806.md:5941:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-20260428-1857-rerun.md:8410:531-        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5a-r2.md:1286:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r1.md:971:711	        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5a-r4.md:1563:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r2.md:1033:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r2.md:4186:  Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-20260428-2006-p0final2.md:10549:531-        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r3.md:1128: 725:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r3.md:19934: 725:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r3.md:20068:  11: //   - createAnonymous(uid) â€” first-time anonymous customer doc creation
.\docs\reviews\codex-phase-5b-r3.md:20141:  84:   Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-phase-5b-r7.md:1651:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r7.md:2201: 748:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r7.md:3028:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r7.md:3300:          // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r7.md:16187://   - createAnonymous(uid) â€” first-time anonymous customer doc creation
.\docs\reviews\codex-phase-5b-r7.md:16260:  Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-phase-5b-r8-final.md:4315: 748:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r5.md:1222:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r5.md:1873: 748:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-5b-r5.md:5717:C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5941: // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-6-r5.md:4070: 815:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:7530:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:15302:  11: //   - createAnonymous(uid) â€” first-time anonymous customer doc creation
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:15375:  84:   Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:15460:C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\customer_repo.dart:11: //   - createAnonymous(uid) — first-time anonymous customer doc creation
.\docs\reviews\codex-phase-A-prod-readiness-r1.md:15461:C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\customer_repo.dart:84: Future<void> createAnonymous(String uid) async {
.\docs\reviews\codex-phase-A-prod-readiness-r1.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 1983678)
.\docs\reviews\codex-phase-7b-r1.md:941:  firestore.rules:843:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-7b-r1.md:2682:  firestore.rules:843:        // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-A-prod-readiness-r2.md:8548:  858:         // CustomerRepo.createAnonymous() is idempotent via transaction.
.\docs\reviews\codex-phase-A-prod-readiness-r2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 656759)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 1b92e3b52a6eecc6a7c60bee650ccaba2378497c:firestore.rules | Select-String -Pattern "match /customers" -Context 0,45' in C:\Alok\Business Projects\Almira-Project
 succeeded in 580ms:

>       match /customers/{customerId} {
          // Read: self (customer reads own doc) OR operator (for customer info
          // display in project detail, memory, etc.).
          allow read: if isSignedIn()
                      && (request.auth.uid == customerId
                          || isShopOperator(shopId));
  
          // Create: customer creates own doc during onboarding.
          // CustomerRepo.createAnonymous() is idempotent via transaction.
          allow create: if isSignedIn()
                        && shopIdMatches(shopId)
                        && request.resource.data.customerId == request.auth.uid
                        && shopIsWritable(shopId);
  
          // Update: partitioned into customer-self and operator branches.
          // shopId and customerId are ownership fields — immutable after create.
          // isPhoneVerified and previousProjectIds are CF-only fields: they must
          // never be set by clients (Admin SDK from Cloud Functions is the only
          // authorised writer for those fields).
          allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && request.resource.data.shopId == resource.data.shopId
                        && request.resource.data.customerId == resource.data.customerId
                        && (
                          // Customer self-update: safe profile fields only
                          (request.auth.uid == customerId
                           && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                'displayName', 'updatedAt'
                              ]))
                          ||
                          // Operator update: display name + timestamp
                          (isShopOperator(shopId)
                           && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                'displayName', 'updatedAt'
                              ]))
                        );
  
          allow delete: if false;
        }
  
        // ---------------------------------------------------------------------
        // /shops/{shopId}/customer_memory/{uid} — per PRD B1.11, S4.9
        // Private shopkeeper notes about each customer. NEVER readable by
        // the customer — this is the shopkeeper's private relationship context.
        // ---------------------------------------------------------------------
  



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "url_launcher" apps/customer_app/pubspec.yaml apps/customer_app/android/app/src/main/AndroidManifest.xml apps/customer_app/lib -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 514ms:
apps/customer_app/pubspec.yaml:35:  url_launcher: ^6.3.1
apps/customer_app/lib\features\auth\dpdp_consent_sheet.dart:24:import 'package:url_launcher/url_launcher.dart';
apps/customer_app/lib\features\project\payment_controller.dart:8://   AC #2: UPI deep link via url_launcher
apps/customer_app/lib\features\project\payment_controller.dart:22:import 'package:url_launcher/url_launcher.dart';
apps/customer_app/lib\features\project\payment_screen.dart:6://   AC #2: UPI deep link launched via url_launcher

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/android/app/src/main/AndroidManifest.xml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart | ForEach-Object { if($i -ge 145 -and $i -le 175){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 579ms:
  145:                         final uri = Uri.parse(kPrivacyPolicyUrl);
  146:                         if (await canLaunchUrl(uri)) {
  147:                           await launchUrl(
  148:                             uri,
  149:                             mode: LaunchMode.externalApplication,
  150:                           );
  151:                         }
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/customer_app/lib/features/project/commit_screen.dart | ForEach-Object { if($i -ge 68 -and $i -le 117){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 568ms:
   68:     _isCommitting = true;
   69: 
   70:     try {
   71:       HapticFeedback.heavyImpact();
   72: 
   73:       final authProvider = ref.read(authProviderInstanceProvider);
   74:       final user = authProvider.currentUser;
   75:       if (user == null) {
   76:         // No signed-in user â€” let the controller surface its own error.
   77:         ref
   78:             .read(commitControllerProvider(widget.projectId).notifier)
   79:             .startCommit();
   80:         return;
   81:       }
   82:       final uid = user.uid;
   83:       final shopId = ref.read(shopIdProviderProvider).shopId;
   84:       final memoKey = '$shopId|$uid';
   85:       final memo = ref.read(consentSessionMemoProvider);
   86: 
   87:       if (!memo.contains(memoKey)) {
   88:         final repo = ref.read(consentRepoProvider);
   89:         final already = await repo.hasConsented(shopId, uid);
   90:         if (!mounted) return;
   91: 
   92:         if (!already) {
   93:           final accepted = await showDpdpConsentSheet(context, ref);
   94:           if (!mounted) return;
   95: 
   96:           if (!accepted) {
   97:             ScaffoldMessenger.of(context).showSnackBar(
   98:               const SnackBar(
   99:                 content: Text('OTP à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ à¤–à¤¼à¤°à¥€à¤¦à¤¾à¤°à¥€ à¤•à¥‡ à¤²à¤¿à¤'),
  100:                 duration: Duration(seconds: 3),
  101:               ),
  102:             );
  103:             return;
  104:           }
  105: 
  106:           // Idempotent â€” successive consent grants append new dated rows.
  107:           await repo.recordConsent(
  108:             shopId: shopId,
  109:             uid: uid,
  110:             version: kDpdpConsentNoticeVersion,
  111:             noticeText: kDpdpConsentNoticeText,
  112:           );
  113:           if (!mounted) return;
  114:         }
  115:         memo.add(memoKey);
  116:       }
  117: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/customer_app/lib/features/project/commit_screen.dart | ForEach-Object { if($i -ge 117 -and $i -le 126){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 526ms:
  117: 
  118:       await ref
  119:           .read(commitControllerProvider(widget.projectId).notifier)
  120:           .startCommit();
  121:     } finally {
  122:       if (mounted) _isCommitting = false;
  123:     }
  124:   }
  125: 
  126:   @override

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/customer_app/lib/features/auth/consent_repo.dart | ForEach-Object { if($i -ge 58 -and $i -le 75){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 540ms:
   58:       .collection('customers')
   59:       .doc(uid);
   60: 
   61:   /// Whether the customer has previously recorded consent for ANY notice
   62:   /// version. Reads at most one document.
   63:   ///
   64:   /// Returns false on read error (fail-closed â€” DPDP requires evidence
   65:   /// before personal-data collection; absent evidence, re-show the sheet).
   66:   Future<bool> hasConsented(String shopId, String uid) async {
   67:     try {
   68:       final snap = await _consentLogCollection(uid)
   69:           .orderBy('consentedAt', descending: true)
   70:           .limit(1)
   71:           .get();
   72:       return snap.docs.isNotEmpty;
   73:     } on FirebaseException catch (e) {
   74:       debugPrint('[ConsentRepo] hasConsented read failed (fail-closed): $e');
   75:       return false;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
2026-05-07T14:26:43.381197Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3.2 seconds
Output:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


C:\Alok\Business Projects\Almira-Project\functions\test\firestore_backup.test.ts
  98:5  error  A `require()` style import is forbidden  @typescript-eslint/no-require-imports
  98:5  error  'require' is not defined                 no-undef

✖ 2 problems (2 errors, 0 warnings)


 exited 1 in 3211ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


C:\Alok\Business Projects\Almira-Project\functions\test\firestore_backup.test.ts
  98:5  error  A `require()` style import is forbidden  @typescript-eslint/no-require-imports
  98:5  error  'require' is not defined                 no-undef

✖ 2 problems (2 errors, 0 warnings)


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions/test/firestore_backup.test.ts | ForEach-Object { if($i -ge 88 -and $i -le 104){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 603ms:
   88: 
   89: function resetEnv(): void {
   90:   process.env = { ...ORIGINAL_ENV };
   91:   // Default project id for happy-path tests; tests can override / delete.
   92:   process.env.GCLOUD_PROJECT = 'yugma-dukaan-test';
   93: }
   94: 
   95: function loadModule(): void {
   96:   jest.resetModules();
   97:   jest.isolateModules(() => {
   98:     require('../src/firestore_backup');
   99:   });
  100: }
  101: 
  102: beforeEach(() => {
  103:   jest.clearAllMocks();
  104:   resetEnv();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-07T14:26:55.882332Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.8 seconds
Output:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

 exited 1 in 830ms:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand firestore_backup.test.ts breach_notifier.test.ts multi_tenant_audit.test.ts join_decision_circle.test.ts' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 3174ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand firestore_backup.test.ts breach_notifier.test.ts multi_tenant_audit.test.ts join_decision_circle.test.ts

PASS test/multi_tenant_audit.test.ts
PASS test/firestore_backup.test.ts
PASS test/breach_notifier.test.ts
PASS test/join_decision_circle.test.ts

Test Suites: 4 passed, 4 total
Tests:       26 passed, 26 total
Snapshots:   0 total
Time:        1.593 s, estimated 39 s
Ran all test suites matching /firestore_backup.test.ts|breach_notifier.test.ts|multi_tenant_audit.test.ts|join_decision_circle.test.ts/i.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter analyze --no-pub' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T14:29:06.610628Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.4 seconds
Output:
command timed out after 120357 milliseconds

 exited 124 in 120357ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart analyze --no-fatal-infos .' in C:\Alok\Business Projects\Almira-Project\apps\customer_app
2026-05-07T14:31:12.627349Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120338 milliseconds

 exited 124 in 120338ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class YugmaRadius|YugmaRadius" packages/lib_core/lib/src/theme/tokens.dart -n -C 2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 457ms:
272-
273-/// Corner radius tokens.
274:class YugmaRadius {
275:  YugmaRadius._();
276-
277-  /// 4dp — subtle rounding for chips.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/theme/tokens.dart | Select-Object -Skip 274 -First 35' in C:\Alok\Business Projects\Almira-Project
 succeeded in 591ms:
  YugmaRadius._();

  /// 4dp â€” subtle rounding for chips.
  static const double sm = 4.0;

  /// 8dp â€” default button radius.
  static const double md = 8.0;

  /// 12dp â€” card radius.
  static const double lg = 12.0;

  /// 16dp â€” hero card radius.
  static const double xl = 16.0;

  /// Pill shape â€” fully rounded.
  static const double pill = 9999.0;
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// TAP TARGETS â€” accessibility minimums
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//
// Per Sally's UX Spec Â§7 and PRD P2.3 elder tier requirements

/// Tap target size thresholds.
class YugmaTapTargets {
  YugmaTapTargets._();

  /// 48dp â€” WCAG AA minimum for default tier.
  static const double minDefault = 48.0;

  /// 56dp â€” elder tier minimum per PRD P2.3.
  static const double minElder = 56.0;
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "flutter analyze|dart analyze|melos" .github/workflows -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 656ms:
.github/workflows\ci-flutter.yml:16:      - 'melos.yaml'
.github/workflows\ci-flutter.yml:24:      - 'melos.yaml'
.github/workflows\ci-flutter.yml:46:      - name: Install melos
.github/workflows\ci-flutter.yml:47:        run: dart pub global activate melos
.github/workflows\ci-flutter.yml:53:        run: melos bootstrap
.github/workflows\ci-flutter.yml:56:        run: melos run build_runner
.github/workflows\ci-flutter.yml:59:        run: melos run analyze
.github/workflows\ci-flutter.yml:62:        run: melos run format
.github/workflows\ci-flutter.yml:65:        run: melos run test
.github/workflows\ci-cross-tenant-test.yml:110:      - name: Install melos
.github/workflows\ci-cross-tenant-test.yml:111:        run: dart pub global activate melos
.github/workflows\ci-cross-tenant-test.yml:114:        run: melos bootstrap
.github/workflows\ci-cross-tenant-test.yml:117:        run: melos run build_runner
.github/workflows\ci-cross-tenant-test.yml:120:        run: melos run test:cross-tenant

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw melos.yaml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 580ms:
# =============================================================================
# Yugma Dukaan â€” Melos workspace config
# Per SAD Â§3 â€” recommended over native pubspec workspaces (more mature 2026)
# =============================================================================

name: yugma_dukaan

repository: https://github.com/yugmalabs/yugma-dukaan

packages:
  - apps/customer_app
  - apps/shopkeeper_app
  - packages/lib_core

command:
  bootstrap:
    runPubGetInParallel: true
    usePubspecOverrides: true

scripts:
  # ---------- Codegen ----------
  build_runner:
    description: Run build_runner across all packages (Freezed, Riverpod, json_serializable)
    run: melos exec --depends-on="build_runner" -- "dart run build_runner build --delete-conflicting-outputs"

  build_runner_watch:
    description: Watch mode for build_runner
    run: melos exec --depends-on="build_runner" -- "dart run build_runner watch --delete-conflicting-outputs"

  # ---------- Quality ----------
  analyze:
    description: Static analysis across all packages
    # --fatal-warnings escalates actual errors/warnings to exit 1.
    # --fatal-infos was removed because the 536 style infos (prefer_const,
    # require_trailing_commas, etc.) are not correctness issues and blocked CI.
    # Correctness items remain as error: in analysis_options.yaml (errors block).
    run: melos exec -- "dart analyze --fatal-warnings"

  format:
    description: Format all Dart files
    run: melos exec -- "dart format --set-exit-if-changed ."

  # ---------- Tests ----------
  test:
    description: Run unit tests across all packages
    run: melos exec --dir-exists="test" -- "flutter test"

  test:cross-tenant:
    description: Run the cross-tenant integrity test (THE one that blocks every PR â€” see ADR-012)
    run: melos exec --scope="lib_core" -- "flutter test test/cross_tenant_integrity_test.dart"

  # ---------- Dev ----------
  dev:customer:
    description: Run customer app in debug mode
    exec:
      concurrency: 1
    run: flutter run
    packageFilters:
      scope: customer_app

  dev:shopkeeper:
    description: Run shopkeeper app in debug mode
    exec:
      concurrency: 1
    run: flutter run
    packageFilters:
      scope: shopkeeper_app

  # ---------- Clean ----------
  clean:
    description: Clean all Flutter build artifacts
    run: melos exec -- "flutter clean"



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/project/commit_screen.dart -TotalCount 30' in C:\Alok\Business Projects\Almira-Project
 succeeded in 496ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem .github/workflows | Select-Object -ExpandProperty Name; rg "functions|npm run lint|eslint|npm ci" .github/workflows -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 752ms:
ci-cross-tenant-test.yml
ci-flutter.yml
cloud-functions-ci.yml
codex-review-gate.yml
deploy-production.yml
deploy-staging.yml
marketing-ci.yml
seed-prod-catalog.yml
.github/workflows\ci-flutter.yml:5:# Scope: lib_core + customer_app + shopkeeper_app (not marketing, not functions).
.github/workflows\cloud-functions-ci.yml:7:      - 'functions/**'
.github/workflows\cloud-functions-ci.yml:8:      - '.github/workflows/ci-cloud-functions.yml'
.github/workflows\cloud-functions-ci.yml:12:      - 'functions/**'
.github/workflows\cloud-functions-ci.yml:19:    if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\cloud-functions-ci.yml:30:          cache-dependency-path: functions/package-lock.json
.github/workflows\cloud-functions-ci.yml:33:        working-directory: functions
.github/workflows\cloud-functions-ci.yml:34:        run: npm ci
.github/workflows\cloud-functions-ci.yml:37:        working-directory: functions
.github/workflows\cloud-functions-ci.yml:38:        run: npm run lint
.github/workflows\cloud-functions-ci.yml:41:        working-directory: functions
.github/workflows\cloud-functions-ci.yml:45:        working-directory: functions
.github/workflows\ci-cross-tenant-test.yml:68:        run: npm ci
.github/workflows\marketing-ci.yml:49:        run: npm ci
.github/workflows\marketing-ci.yml:53:        run: npm run lint --if-present
.github/workflows\seed-prod-catalog.yml:73:        run: npm ci
.github/workflows\deploy-staging.yml:24:      - 'functions/**'
.github/workflows\deploy-staging.yml:58:        if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\deploy-staging.yml:59:        working-directory: functions
.github/workflows\deploy-staging.yml:60:        run: npm ci
.github/workflows\deploy-staging.yml:62:      - name: Build functions
.github/workflows\deploy-staging.yml:63:        if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\deploy-staging.yml:64:        working-directory: functions
.github/workflows\deploy-staging.yml:74:        if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\deploy-staging.yml:75:        run: firebase deploy --only functions --project staging
.github/workflows\deploy-staging.yml:81:          npm ci
.github/workflows\deploy-production.yml:61:        if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\deploy-production.yml:62:        working-directory: functions
.github/workflows\deploy-production.yml:63:        run: npm ci
.github/workflows\deploy-production.yml:65:      - name: Build functions
.github/workflows\deploy-production.yml:66:        if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\deploy-production.yml:67:        working-directory: functions
.github/workflows\deploy-production.yml:71:      # A12 gate — verify every secret declared in functions/required_secrets.json
.github/workflows\deploy-production.yml:76:      # to functions/required_secrets.json and run
.github/workflows\deploy-production.yml:77:      # `firebase functions:secrets:set <NAME> --project production` once.
.github/workflows\deploy-production.yml:80:        if: ${{ hashFiles('functions/required_secrets.json') != '' }}
.github/workflows\deploy-production.yml:82:          SECRETS=$(cat functions/required_secrets.json | node -e "const d=require('fs').readFileSync(0,'utf8'); JSON.parse(d).secrets.forEach(s=>process.stdout.write(s+'\n'))")
.github/workflows\deploy-production.yml:84:            echo "No secrets declared in functions/required_secrets.json — skipping verification."
.github/workflows\deploy-production.yml:89:            firebase functions:secrets:access "$SECRET" --project production --json > /dev/null 2>&1 || { echo "FATAL: $SECRET is not set in yugma-dukaan-prod. Run: firebase functions:secrets:set $SECRET --project production"; exit 1; }
.github/workflows\deploy-production.yml:100:        if: ${{ hashFiles('functions/package.json') != '' }}
.github/workflows\deploy-production.yml:101:        run: firebase deploy --only functions --project production
.github/workflows\deploy-production.yml:107:          npm ci

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem functions -Force | Where-Object {$_.Name -like '"'*eslint*' -or "'$_.Name -eq '"'eslint.config.js'} | Format-Table Name; Get-Content -Raw functions/eslint.config.js -ErrorAction SilentlyContinue" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1043ms:

Name            
----            
eslint.config.js


// ESLint flat config for ESLint v9+.
// https://eslint.org/docs/latest/use/configure/configuration-files
//
// Replaces the legacy .eslintrc.js format.

const js = require('@eslint/js');
const tseslint = require('@typescript-eslint/eslint-plugin');
const tsparser = require('@typescript-eslint/parser');

module.exports = [
  {
    ignores: [
      'lib/**',
      'node_modules/**',
      '*.config.js',
      'eslint.config.js',
      'jest.config.js',
      'coverage/**',
    ],
  },
  js.configs.recommended,
  {
    files: ['src/**/*.ts', 'test/**/*.ts'],
    languageOptions: {
      parser: tsparser,
      parserOptions: {
        ecmaVersion: 2022,
        sourceType: 'module',
      },
      globals: {
        // Node 22 LTS environment
        Buffer: 'readonly',
        process: 'readonly',
        console: 'readonly',
        fetch: 'readonly',
        global: 'readonly',
        // Jest globals
        describe: 'readonly',
        test: 'readonly',
        expect: 'readonly',
        beforeEach: 'readonly',
        afterEach: 'readonly',
        beforeAll: 'readonly',
        afterAll: 'readonly',
        jest: 'readonly',
      },
    },
    plugins: {
      '@typescript-eslint': tseslint,
    },
    rules: {
      ...tseslint.configs.recommended.rules,
      'quotes': ['error', 'single', { avoidEscape: true }],
      'semi': ['error', 'always'],
      'no-console': 'off',
      '@typescript-eslint/no-unused-vars': [
        'error',
        { argsIgnorePattern: '^_', varsIgnorePattern: '^_' },
      ],
      '@typescript-eslint/no-explicit-any': 'warn',
      'no-unused-vars': 'off',
    },
  },
];


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw docs/legal/dpdp-consent-notice-v0.1.md -ErrorAction SilentlyContinue | Select-String -Pattern "version|re-prompt|consentLog|notice" -Context 2,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 669ms:

> # DPDP Consent Notice â€” Yugma Dukaan
**Version:** v0.1 draft â€” pending lawyer review
**DPDP Act 2023 reference:** Â§6 (Consent), Â§7 (Legitimate Use), Â§11 (Rights of Data Principal)

This document contains two versions of the in-app consent notice:
(a) English â€” for reference and Play Store data-safety form
(b) Hindi â€” for display to end users

> **Implementation note:** This notice must be displayed before first collection of personal data (i.e., before the 
OTP phone number is requested at the commit step). Anonymous browsing does not require this notice; only the commit 
step does.

---

## (a) English â€” Consent Notice

**Before we ask for your phone number, here's what you need to know:**

When you choose to commit to a purchase, Yugma Dukaan asks for your phone number to:
1. **Verify your identity** via a one-time SMS code (OTP). We use this to confirm you are a real person and prevent 
misuse.
2. **Share your contact with the shopkeeper** so they can confirm delivery arrangements.

**What we do NOT do:**
- We do not use your phone number for marketing or advertising.
- We do not share your phone number with any company other than the shopkeeper you are buying from.
- We do not store your UPI payment details (your UPI app handles those).

**Your rights:**
- You can ask us to delete your data at any time by emailing `data-privacy@yugmalabs.ai`.
- You can withdraw consent by stopping use of the Service.
- You have the right to know what data we hold about you.

**By tapping "Confirm OTP", you consent to the above.**

Full Privacy Policy: [URL to be added]
Full Terms of Service: [URL to be added]

---

## (b) Hindi â€” Consent Notice (OTP à¤¸à¥à¤•à¥à¤°à¥€à¤¨ à¤ªà¤° à¤¦à¤¿à¤–à¤¾à¤à¤)

**à¤†à¤—à¥‡ à¤¬à¤¢à¤¼à¤¨à¥‡ à¤¸à¥‡ à¤ªà¤¹à¤²à¥‡, à¤¯à¤¹ à¤œà¤¾à¤¨à¤¨à¤¾ à¤œà¤¼à¤°à¥‚à¤°à¥€ à¤¹à¥ˆ:**

à¤œà¤¬ à¤†à¤ª à¤•à¥‹à¤ˆ à¤¸à¤¾à¤®à¤¾à¤¨ à¤–à¤¼à¤°à¥€à¤¦à¤¨à¥‡ à¤•à¤¾ à¤«à¤¼à¥ˆà¤¸à¤²à¤¾ à¤•à¤°à¤¤à¥‡ à¤¹à¥ˆà¤‚, à¤¤à¥‹ 
Yugma Dukaan à¤†à¤ªà¤•à¤¾ à¤«à¤¼à¥‹à¤¨ à¤¨à¤‚à¤¬à¤° à¤‡à¤¸à¤²à¤¿à¤ à¤®à¤¾à¤à¤—à¤¤à¤¾ à¤¹à¥ˆ:
1. **à¤†à¤ªà¤•à¥€ à¤ªà¤¹à¤šà¤¾à¤¨ verify à¤•à¤°à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤** â€” à¤à¤• SMS OTP à¤à¥‡à¤œà¤•à¤°à¥¤ à¤¯à¤¹ 
à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤¯à¤¹ à¤ªà¤•à¥à¤•à¤¾ à¤•à¤°à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ à¤¹à¥ˆ à¤•à¤¿ à¤†à¤ª à¤à¤• à¤…à¤¸à¤²à¥€ 
à¤‡à¤‚à¤¸à¤¾à¤¨ à¤¹à¥ˆà¤‚à¥¤
2. **à¤¦à¥à¤•à¤¾à¤¨à¤¦à¤¾à¤° à¤¸à¥‡ à¤¸à¤‚à¤ªà¤°à¥à¤• à¤•à¥‡ à¤²à¤¿à¤** â€” à¤¤à¤¾à¤•à¤¿ à¤µà¥‹ à¤†à¤ªà¤¸à¥‡ 
delivery à¤•à¥€ à¤¬à¤¾à¤¤ à¤•à¤° à¤¸à¤•à¥‡à¤‚à¥¤

**à¤¹à¤® à¤•à¥à¤¯à¤¾ à¤¨à¤¹à¥€à¤‚ à¤•à¤°à¤¤à¥‡:**
- à¤†à¤ªà¤•à¤¾ à¤¨à¤‚à¤¬à¤° à¤•à¤¿à¤¸à¥€ à¤µà¤¿à¤œà¥à¤žà¤¾à¤ªà¤¨ à¤¯à¤¾ marketing à¤•à¥‡ à¤²à¤¿à¤ 
à¤‡à¤¸à¥à¤¤à¥‡à¤®à¤¾à¤² à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹à¤¤à¤¾à¥¤
- à¤†à¤ªà¤•à¤¾ à¤¨à¤‚à¤¬à¤° à¤•à¤¿à¤¸à¥€ à¤”à¤° à¤•à¤‚à¤ªà¤¨à¥€ à¤•à¥‹ à¤¨à¤¹à¥€à¤‚ à¤¦à¤¿à¤¯à¤¾ à¤œà¤¾à¤¤à¤¾ â€” 
à¤¸à¤¿à¤°à¥à¤«à¤¼ à¤†à¤ªà¤•à¥‡ à¤¦à¥à¤•à¤¾à¤¨à¤¦à¤¾à¤° à¤•à¥‹à¥¤
- à¤†à¤ªà¤•à¥€ UPI/payment à¤œà¤¾à¤¨à¤•à¤¾à¤°à¥€ à¤¹à¤® store à¤¨à¤¹à¥€à¤‚ à¤•à¤°à¤¤à¥‡à¥¤

**à¤†à¤ªà¤•à¥‡ à¤…à¤§à¤¿à¤•à¤¾à¤°:**
- à¤†à¤ª à¤•à¤à¥€ à¤à¥€ à¤…à¤ªà¤¨à¤¾ data delete à¤•à¤°à¤µà¤¾ à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚ â€” `data-privacy@yugmalabs.ai` 
à¤ªà¤° email à¤•à¤°à¥‡à¤‚à¥¤
- à¤†à¤ª à¤•à¤­à¥€ à¤­à¥€ app à¤›à¥‹à¤¡à¤¼à¤•à¤° consent à¤µà¤¾à¤ªà¤¸ à¤²à¥‡ à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤
- à¤†à¤ª à¤ªà¥‚à¤› à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚ à¤•à¤¿ à¤¹à¤®à¤¾à¤°à¥‡ à¤ªà¤¾à¤¸ à¤†à¤ªà¤•à¤¾ à¤•à¥Œà¤¨ à¤¸à¤¾ data à¤¹à¥ˆà¥¤

**"OTP Confirm à¤•à¤°à¥‡à¤‚" à¤¦à¤¬à¤¾à¤¨à¥‡ à¤¸à¥‡ à¤†à¤ª à¤Šà¤ªà¤° à¤²à¤¿à¤–à¥€ à¤¬à¤¾à¤¤à¥‹à¤‚ à¤¸à¥‡ à¤¸à¤¹à¤®à¤¤ 
à¤¹à¥‹à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤**

Privacy Policy (à¤ªà¥‚à¤°à¥€): [URL add à¤•à¤°à¥‡à¤‚]
Terms of Service: [URL add à¤•à¤°à¥‡à¤‚]

---

## Implementation spec for engineering

```
Screen: OTP Entry Screen (customer_app/lib/features/auth/otp_screen.dart or equivalent)
Trigger: Before the phone number field is shown
Type: Bottom sheet or inline disclosure text â€” NOT a full-screen modal
Max text: Hindi version above (~180 words) â€” display in Mukta 13sp, #666666
CTA: "OTP Confirm à¤•à¤°à¥‡à¤‚" button â€” unchanged behavior
Tap outside / dismiss: treat as NOT consenting â€” show the browse-only state
Consent record: write consent timestamp + version to /customers/{uid}/consentLog/{timestamp}
DPDP requirement: store evidence of consent per Â§6(2) â€” timestamp + notice version sufficient
```

---

## Data Safety Form answers (Play Console)

**Data types collected:**

| Category | Type | Required | Shared | Encrypted | Deletable |
|---|---|---|---|---|---|
| Contact info | Phone number | Yes (at commit) | With shopkeeper | Yes (transit + rest) | Yes |
| Contact info | Name (display) | No (optional) | With shopkeeper | Yes | Yes |
| App activity | In-app messages (text + voice) | Yes | Shopkeeper only | Yes | Yes |
| Purchase history | Products viewed, order status | Yes | Shopkeeper only | Yes | Yes |
| App info & performance | Crash logs (Firebase Crashlytics) | Yes | Google only | Yes | No (aggregated) |

**Data NOT collected:** Location, contacts, browsing history outside the app, financial payment data, biometrics.

**No data is sold to third parties.**

**Data is used only for:** Providing the core shopping service + internal analytics (PostHog, anonymised + aggregated).




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw apps/customer_app/test/golden/typography_smoke_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 695ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw packages/lib_core/lib/src/models/operator.dart; Get-Content -Raw functions/src/provision_new_shop.ts | Select-String -Pattern "operators" -Context 2,16' in C:\Alok\Business Projects\Almira-Project
 succeeded in 665ms:
// =============================================================================
// Operator â€” Freezed model for /shops/{shopId}/operators/{uid}.
//
// Per SAD Â§5 Operator schema + PRD S4.1 + S4.2 + Brief Â§5 "the app users
// â€” the shopkeeper, beta/bhatija, and munshi". An Operator is a Google-
// signed-in user who has a role in a specific shop. Multi-operator support
// from day one per Constraint 13 + Brief R1 burnout mitigation.
//
// Scoped to `/shops/{shopId}/operators/{googleUid}`. The doc ID is the
// Google UID (from firebase_auth) so the Firestore rule helper
// `isOperatorOf(shopId)` can `exists()` check the path without a read.
//
// **Pre-existing rules drift (flagged Phase 1.2):**
// firestore.rules lines 50-52 currently check `callerRole() == 'shopkeeper'
// || 'son' || 'munshi'` â€” but SAD Â§5 + this model use the canonical
// `bhaiya / beta / munshi`. This model follows SAD canonical. Sprint 4
// P2.4 reconciliation will fix the rules drift.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'operator.freezed.dart';
part 'operator.g.dart';

/// An operator's role in the shop family. Per SAD Â§5 canonical naming.
///
/// Domain-grounded vocabulary (NOT generic "admin / manager / user"):
///   - `bhaiya`: Sunil-bhaiya himself â€” the primary shopkeeper, owner of
///     customer relationships, voice-note author, curation decider,
///     udhaar approver.
///   - `beta`: the son / nephew / digital-native younger family member
///     (Aditya in the Brief). Handles inventory entry, Golden Hour photo
///     capture, day-to-day chat replies. ~60% of daily ops volume.
///   - `munshi`: the shop's traditional bookkeeper role â€” optional in v1.
///     Reconciles payments, records udhaar ledger entries, manages cash.
enum OperatorRole {
  /// The primary shopkeeper. Only role with `canManageOperators: true`.
  @JsonValue('bhaiya')
  bhaiya,

  /// The digital-native son/nephew role. Handles routine ops.
  @JsonValue('beta')
  beta,

  /// The bookkeeper role. Payments + udhaar ledger only.
  @JsonValue('munshi')
  munshi,
}

/// Per-operator capability flags â€” what this role can actually DO. Gated
/// at the Firestore rule layer via role checks, mirrored here so the
/// customer_app / shopkeeper_app UI can decide whether to show or hide
/// buttons without waiting for a rule failure round-trip.
@freezed
class OperatorPermissions with _$OperatorPermissions {
  /// Create a permissions record. All defaults are permissive enough for
  /// `beta` â€” `bhaiya` sets the stricter flags to true at its discretion.
  const factory OperatorPermissions({
    /// Add / edit SKUs, upload Golden Hour photos.
    @Default(true) bool canEditInventory,

    /// Apply discounts beyond the SKU's `negotiableDownTo` floor.
    /// `bhaiya` only.
    @Default(false) bool canApproveDiscounts,

    /// Record udhaar ledger entries + payments. `bhaiya` + `munshi`.
    @Default(false) bool canRecordUdhaar,

    /// Mark Projects as cancelled / deleted. `bhaiya` only.
    @Default(false) bool canDeleteOrders,

    /// Add / remove other operators (self-exclusion enforced at rule
    /// layer). `bhaiya` only.
    @Default(false) bool canManageOperators,
  }) = _OperatorPermissions;

  /// JSON round-trip for Firestore serialization.
  factory OperatorPermissions.fromJson(Map<String, dynamic> json) =>
      _$OperatorPermissionsFromJson(json);
}

/// The Operator document.
///
/// Identity: `uid` is the Google Sign-In UID from firebase_auth. The
/// Firestore rules check `isGoogleSignedIn()` + `exists(operators/{uid})`
/// to authorize ops-app actions.
@freezed
class Operator with _$Operator {
  /// Construct an Operator.
  const factory Operator({
    required String uid,
    required String shopId,
    required OperatorRole role,
    required String displayName,
    required String email,
    required DateTime joinedAt,

    /// Capability flags â€” see [OperatorPermissions].
    @Default(OperatorPermissions()) OperatorPermissions permissions,

    /// Honest expectation of hours/week the operator can commit to the
    /// shop's digital operations. NOT enforced â€” just telemetry for the
    /// Brief R1 burnout watch.
    @Default(0) int weeklyHoursCommitted,
    DateTime? lastActiveAt,
  }) = _Operator;

  /// JSON round-trip for Firestore serialization.
  factory Operator.fromJson(Map<String, dynamic> json) =>
      _$OperatorFromJson(json);

  const Operator._();

  /// True iff this operator is the primary `bhaiya` â€” the only role with
  /// operator-management rights. Use for quick UI branch-point checks.
  bool get isBhaiya => role == OperatorRole.bhaiya;
}


> // =============================================================================
// provisionNewShop â€” Admin callable to create a new tenant from scratch.
//
// HTTPS Callable (onCall). Idempotent: if /shops/{slug} already exists,
// returns { exists: true, shopId: slug } without writing.
//
// Auth: caller must have request.auth.token.yugmaAdmin == true.
//       This claim is issued manually by the Yugma Labs team only.
//
// Input: { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail,
//          whatsappNumberE164?, upiVpa? }
//
// Steps (on success):
//   (a) /shops/{slug}
//   (b) /shops/{slug}/theme/current
//   (c) /shops/{slug}/operators/{ownerUid}
//   (d) Custom claims: { shopId: slug, role: 'bhaiya' } on ownerUid
//   (e) Audit: /system/shop_provisioning_log/{slug}/{auto-id}
//
// Returns: { success: true, shopId: slug }
// =============================================================================

import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';

const SLUG_REGEX = /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/;

interface ProvisionNewShopRequest {
  slug: string;
  brandName: string;
  brandNameDevanagari: string;
  ownerUid: string;
  ownerEmail: string;
  whatsappNumberE164?: string;
  upiVpa?: string;
}

export const provisionNewShop = onCall(
  {
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 60,
    enforceAppCheck: true,
    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Authentication required.');
    }

    if (!request.auth.token?.yugmaAdmin) {
      throw new HttpsError(
        'permission-denied',
        'Only Yugma admins may provision new shops.',
      );
    }

    const data = request.data as ProvisionNewShopRequest;

    if (!data.slug || typeof data.slug !== 'string') {
      throw new HttpsError('invalid-argument', 'slug is required.');
    }
    if (!SLUG_REGEX.test(data.slug)) {
      throw new HttpsError(
        'invalid-argument',
        'slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.',
      );
    }
    if (!data.brandName || typeof data.brandName !== 'string') {
      throw new HttpsError('invalid-argument', 'brandName is required.');
    }
    if (!data.brandNameDevanagari || typeof data.brandNameDevanagari !== 'string') {
      throw new HttpsError('invalid-argument', 'brandNameDevanagari is required.');
    }
    if (!data.ownerUid || typeof data.ownerUid !== 'string') {
      throw new HttpsError('invalid-argument', 'ownerUid is required.');
    }
    if (!data.ownerEmail || typeof data.ownerEmail !== 'string') {
      throw new HttpsError('invalid-argument', 'ownerEmail is required.');
    }

    const { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail } = data;
    const whatsappNumberE164 = data.whatsappNumberE164 ?? null;
    const upiVpa = data.upiVpa ?? null;

    const db = admin.firestore();
    const shopRef = db.collection('shops').doc(slug);

    const existingSnap = await shopRef.get();
    if (existingSnap.exists) {
      logger.info('provisionNewShop: idempotent return â€” shop already exists', {
        slug,
        callerUid: request.auth.uid,
      });
      return { exists: true, shopId: slug };
    }

    logger.info('provisionNewShop: provisioning new shop', {
      slug,
      ownerUid,
      callerUid: request.auth.uid,
    });

    const batch = db.batch();

    // (a) /shops/{slug}
    batch.set(shopRef, {
      shopId: slug,
      brandName,
      brandNameDevanagari,
      ownerUid,
      ownerEmail,
      shopLifecycle: 'active',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // (b) /shops/{slug}/theme/current
    batch.set(shopRef.collection('theme').doc('current'), {
      primaryColor: '#6B3410',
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
    }

    logger.info('provisionNewShop: done', { slug, ownerUid });

    return { success: true, shopId: slug };
  },
);




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "match /system" -n firestore.rules -C 2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 554ms:
1104-      // ---------------------------------------------------------------------
1105-
1106:      match /system/project_reverts {
1107-        allow read, write: if false;
1108-
--
1140-    // -------------------------------------------------------------------------
1141-
1142:    match /system/{docId} {
1143-      allow read: if isYugmaAdmin();
1144-      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 1138 -and $i -le 1155){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 645ms:
 1138:     // Written exclusively by Cloud Functions via Admin SDK.
 1139:     // Readable by bhaiya for operational visibility (admin dashboard).
 1140:     // -------------------------------------------------------------------------
 1141: 
 1142:     match /system/{docId} {
 1143:       allow read: if isYugmaAdmin();
 1144:       allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
 1145: 
 1146:       match /{subcollection=**} {
 1147:         allow read: if isYugmaAdmin();
 1148:         allow write: if false;
 1149:       }
 1150:     }
 1151: 
 1152:     // -------------------------------------------------------------------------
 1153:     // /operators/{uid} â€” Shopkeeper / son / munshi mapping
 1154:     // Created by signupNewOperator Cloud Function only.
 1155:     // -------------------------------------------------------------------------

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw .github/workflows/marketing-ci.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 635ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw .github/workflows/deploy-staging.yml | Select-String -Pattern "hosting" -Context 2,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 579ms:

> # =============================================================================
# deploy-staging.yml â€” deploy everything to yugma-dukaan-staging.
#
# Triggers: manual `workflow_dispatch` + post-merge to main.
# Deploys:
#   - Firestore rules + indexes
#   - Cloud Functions (TS)
#   - Astro marketing site to Firebase Hosting target "marketing"
#
# Mobile app deploys (customer_app + shopkeeper_app) happen via Codemagic
# (free Flutter tier) per SAD Â§1 â€” NOT from this workflow.
# =============================================================================

name: Deploy â€” staging

on:
  workflow_dispatch:
  push:
    branches: [main]
    paths:
      - 'firestore.rules'
      - 'firestore.indexes.json'
      - 'storage.rules'
      - 'functions/**'
      - 'apps/marketing_site/**'

concurrency:
  group: staging-deploy
  cancel-in-progress: false

jobs:
  deploy:
    name: Deploy to yugma-dukaan-staging
    runs-on: ubuntu-latest
    timeout-minutes: 20
    environment: staging

    steps:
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
          GOOGLE_APPLICATION_CREDENTIALS_JSON: ${{ secrets.FIREBASE_STAGING_SA_KEY }}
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

      - name: Deploy Firestore rules + indexes
        run: firebase deploy --only firestore:rules,firestore:indexes --project staging

      - name: Deploy Storage rules
        run: firebase deploy --only storage --project staging

      - name: Deploy Cloud Functions
        if: ${{ hashFiles('functions/package.json') != '' }}
        run: firebase deploy --only functions --project staging

      - name: Build marketing site
        if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
        working-directory: apps/marketing_site
        run: |
          npm ci
          npm run build

      - name: Deploy marketing hosting target
        if: ${{ hashFiles('apps/marketing_site/package.json') != '' }}
        run: firebase deploy --only hosting:marketing --project staging

      - name: Cleanup credentials
        if: always()
        run: rm -f /tmp/sa-key.json




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw .github/workflows/cloud-functions-ci.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart format --output=none --set-exit-if-changed apps/customer_app/lib/features/auth/consent_repo.dart apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart apps/customer_app/lib/features/project/commit_screen.dart apps/customer_app/lib/features/orders/invoice_fonts.dart apps/customer_app/test/features/auth/dpdp_consent_test.dart apps/customer_app/test/features/orders/invoice_template_test.dart apps/customer_app/test/golden/typography_smoke_test.dart apps/shopkeeper_app/lib/features/settings/settings_screen.dart packages/lib_core/lib/src/theme/yugma_theme_extension.dart' in C:\Alok\Business Projects\Almira-Project
2026-05-07T14:35:56.925496Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120285 milliseconds

 exited 124 in 120285ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"context.go|GoRouter|go\\(\" apps/customer_app/lib/features/project/commit_screen.dart" in C:\Alok\Business Projects\Almira-Project
2026-05-07T14:36:06.832986Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.9 seconds
Output:

 exited 1 in 941ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"Fraunces|font-weight: 700|font-weight: 600|var\\(--font-en-display|font-family: var\\(--font\" apps/marketing_site/src -n" in C:\Alok\Business Projects\Almira-Project
 succeeded in 876ms:
apps/marketing_site/src\pages\visit.astro:81:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\visit.astro:89:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\visit.astro:132:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\visit.astro:134:    font-weight: 600;
apps/marketing_site/src\pages\visit.astro:147:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\visit.astro:149:    font-weight: 600;
apps/marketing_site/src\pages\visit.astro:157:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\visit.astro:164:    font-family: var(--font-en-body);
apps/marketing_site/src\pages\visit.astro:170:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:409:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\index.astro:424:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\index.astro:432:    font-family: var(--font-en-display);
apps/marketing_site/src\pages\index.astro:441:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:455:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:485:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:487:    font-weight: 600;
apps/marketing_site/src\pages\index.astro:584:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:586:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:592:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:671:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:673:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:679:    font-family: var(--font-en-body);
apps/marketing_site/src\pages\index.astro:686:    font-family: var(--font-mono);
apps/marketing_site/src\pages\index.astro:688:    font-weight: 600;
apps/marketing_site/src\pages\index.astro:718:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:734:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:754:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:762:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\index.astro:787:    font-family: var(--font-mono);
apps/marketing_site/src\pages\index.astro:789:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:795:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:811:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\index.astro:818:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:862:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\index.astro:868:    font-family: var(--font-en-display);
apps/marketing_site/src\pages\index.astro:882:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:884:    font-weight: 700;
apps/marketing_site/src\pages\index.astro:892:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:900:    font-weight: 600;
apps/marketing_site/src\pages\index.astro:905:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\index.astro:923:    font-family: var(--font-en-body);
apps/marketing_site/src\pages\index.astro:929:    font-family: var(--font-en-display);
apps/marketing_site/src\pages\terms.astro:136:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\terms.astro:148:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\terms.astro:157:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\terms.astro:190:    font-family: var(--font-mono);
apps/marketing_site/src\pages\privacy.astro:162:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\privacy.astro:174:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\privacy.astro:183:    font-family: var(--font-deva-display);
apps/marketing_site/src\pages\privacy.astro:192:    font-family: var(--font-deva-body);
apps/marketing_site/src\pages\privacy.astro:194:    font-weight: 700;
apps/marketing_site/src\pages\privacy.astro:225:    font-family: var(--font-mono);
apps/marketing_site/src\pages\privacy.astro:266:    font-weight: 700;
apps/marketing_site/src\layouts\BaseLayout.astro:4:// Per Constraint 4: 5 fonts only — Tiro Devanagari Hindi, Mukta, Fraunces,
apps/marketing_site/src\layouts\BaseLayout.astro:56:        font-family: 'Fraunces';
apps/marketing_site/src\layouts\BaseLayout.astro:60:        src: url('/fonts/Fraunces-Regular.woff2') format('woff2');
apps/marketing_site/src\layouts\BaseLayout.astro:63:        font-family: 'Fraunces';
apps/marketing_site/src\layouts\BaseLayout.astro:67:        src: url('/fonts/Fraunces-Medium.woff2') format('woff2');
apps/marketing_site/src\layouts\BaseLayout.astro:114:        --font-en-display: 'Fraunces', serif;
apps/marketing_site/src\layouts\BaseLayout.astro:147:        font-family: var(--font-deva-body);
apps/marketing_site/src\layouts\BaseLayout.astro:173:        font-family: var(--font-deva-body);
apps/marketing_site/src\layouts\BaseLayout.astro:175:        font-weight: 600;
apps/marketing_site/src\layouts\BaseLayout.astro:226:        font-family: var(--font-deva-display);
apps/marketing_site/src\layouts\BaseLayout.astro:234:        font-family: var(--font-en-display);
apps/marketing_site/src\layouts\BaseLayout.astro:273:        font-family: var(--font-deva-body);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions/src/join_decision_circle.ts | ForEach-Object { if($i -ge 175 -and $i -le 250){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 755ms:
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
  196:         // â”€â”€ 1. Migrate Decision Circle membership â”€â”€
  197:         // Token path (wa.me DC join): this is a PARTICIPANT ADD, not a full
  198:         // account merger. sourceUid is NOT being deprecated â€” they are still a
  199:         // valid customer with their own DC memberships and projects. Deleting
  200:         // sourceMemberRef unconditionally would orphan other projects in the
  201:         // same shop that weren't part of the shared link. Skip DC migration
  202:         // entirely; the project + chatThread participant updates in Phases 2
  203:         // and 3 are sufficient for the wa.me join use case.
  204:         //
  205:         // Legacy path (phone collision, no token): full account merge â€”
  206:         // sourceUid is being deprecated. Move DC membership to destUid.
  207:         if (!tokenPayload) {
  208:           // A3 (drift Â§15.1.X): canonical collection is `decision_circles`
  209:           // (snake_case plural â€” matches firestore.rules:920, customer-app
  210:           // draft_controller.dart, persona_toggle.dart, and the cross-tenant
  211:           // rules harness). Earlier `decisionCircle` (camelCase singular) was
  212:           // a ghost-collection write â€” Admin SDK bypassed rules so runtime
  213:           // succeeded, but no client read the path it produced.
  214:           const sourceMemberRef = shopRef
  215:             .collection('decision_circles')
  216:             .doc(sourceUid);
  217:           const destMemberRef = shopRef
  218:             .collection('decision_circles')
  219:             .doc(destUid);
  220: 
  221:           const sourceMemberSnap = await txn.get(sourceMemberRef);
  222:           if (sourceMemberSnap.exists) {
  223:             const memberData = sourceMemberSnap.data() ?? {};
  224:             const destMemberSnap = await txn.get(destMemberRef);
  225:             const existingDestData = destMemberSnap.exists
  226:               ? destMemberSnap.data() ?? {}
  227:               : {};
  228: 
  229:             txn.set(destMemberRef, {
  230:               ...existingDestData,
  231:               ...memberData,
  232:               uid: destUid,
  233:               mergedFrom: sourceUid,
  234:               mergedAt: admin.firestore.FieldValue.serverTimestamp(),
  235:               updatedByUid: SYSTEM_UID,
  236:             });
  237: 
  238:             txn.delete(sourceMemberRef);
  239:           }
  240:         }
  241:       });
  242: 
  243:       // â”€â”€ 2. Reassign Project.customerUid â”€â”€
  244:       // Token path (wa.me DC join): SKIP. The token path is a participant
  245:       // add â€” sourceUid remains the customer of record for their project.
  246:       // Reassigning customerUid to destUid would break the `firestore.rules`
  247:       // gate `resource.data.customerUid == request.auth.uid` for sourceUid,
  248:       // locking the original customer out of their own order.
  249:       //
  250:       // Legacy path (phone collision, no token): full reassignment.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "decision_circles" -n apps packages firestore.rules tools/src/cross_tenant_integrity.test.ts | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 727ms:
firestore.rules:967:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
firestore.rules:972:      match /decision_circles/{dcId} {
tools/src/cross_tenant_integrity.test.ts:147:        .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:350:  'decision_circles',
tools/src/cross_tenant_integrity.test.ts:970:  // WS5.2 — decision_circles cross-tenant isolation (PR gate for shop #2)
tools/src/cross_tenant_integrity.test.ts:975:  describe('WS5.2 — decision_circles cross-tenant isolation', () => {
tools/src/cross_tenant_integrity.test.ts:976:    test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
tools/src/cross_tenant_integrity.test.ts:982:          .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:987:    test('shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)', async () => {
tools/src/cross_tenant_integrity.test.ts:993:          .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:1004:    // customer app, this harness — uses /shops/{shopId}/decision_circles.
tools/src/cross_tenant_integrity.test.ts:1009:    //   1. The canonical `decision_circles` path is rules-enforced.
tools/src/cross_tenant_integrity.test.ts:1014:    //   3. Cross-tenant: shop_2 cannot read shop_1's decision_circles
tools/src/cross_tenant_integrity.test.ts:1043:    test('shop_2 operator cannot read /shops/shop_1/decision_circles (cross-tenant denial)', async () => {
tools/src/cross_tenant_integrity.test.ts:1049:          .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:1349:      // /projects, /chatThreads, /decision_circles.
tools/src/cross_tenant_integrity.test.ts:1792:  describe('Phase 1 — decision_circles: cross-tenant create + field allowlist', () => {
tools/src/cross_tenant_integrity.test.ts:1795:      // be able to pollute shop_0's decision_circles namespace.
tools/src/cross_tenant_integrity.test.ts:1798:        db.collection('shops').doc('shop_0').collection('decision_circles').add({
tools/src/cross_tenant_integrity.test.ts:1833:        db.doc('shops/shop_1/decision_circles/dc-greenpath').set({
tools/src/cross_tenant_integrity.test.ts:1860:        db.doc('shops/shop_1/decision_circles/proj-1').set({
tools/src/cross_tenant_integrity.test.ts:1889:        db.doc('shops/shop_1/decision_circles/proj-2').set({
tools/src/cross_tenant_integrity.test.ts:1917:        db.doc('shops/shop_1/decision_circles/proj-3').set({
tools/src/cross_tenant_integrity.test.ts:1945:        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
tools/src/cross_tenant_integrity.test.ts:1973:        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
tools/src/cross_tenant_integrity.test.ts:2001:        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
tools/src/cross_tenant_integrity.test.ts:2021:          .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:2033:          .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:2046:          .collection('decision_circles')
tools/src/cross_tenant_integrity.test.ts:2077:          .doc('shops/shop_1/decision_circles/dc-r2-read')
tools/src/cross_tenant_integrity.test.ts:2091:        db.doc('shops/shop_1/decision_circles/dc-r2-read').get(),
tools/src/cross_tenant_integrity.test.ts:2109:          .doc('shops/shop_1/decision_circles/dc-r2-upd')
tools/src/cross_tenant_integrity.test.ts:2123:        db.doc('shops/shop_1/decision_circles/dc-r2-upd').update({
tools/src/cross_tenant_integrity.test.ts:2144:          .doc('shops/shop_1/decision_circles/dc-r2-other')
tools/src/cross_tenant_integrity.test.ts:2160:        db.doc('shops/shop_1/decision_circles/dc-r2-other').get(),
apps\customer_app\lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/customer_app/lib/features/project/draft_controller.dart | ForEach-Object { if($i -ge 260 -and $i -le 310){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }; $i=1; Get-Content packages/lib_core/lib/src/models/decision_circle.dart | ForEach-Object { if($i -le 90){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1607ms:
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
    1: // =============================================================================
    2: // DecisionCircle â€” Freezed model for
    3: //   /shops/{shopId}/decision_circles/{projectId}.
    4: //
    5: // Per SAD Â§5 DecisionCircle (optional schema) + ADR-009.
    6: // Feature-flagged via `decisionCircleEnabled`.
    7: //
    8: // The DecisionCircle is the Pariwar pillar's core primitive â€” it tracks
    9: // which family member is currently looking at the phone and maintains a
   10: // participant history. It is OPTIONAL: deleting it does not affect the
   11: // Project (per ADR-009 AC #5).
   12: // =============================================================================
   13: 
   14: import 'package:freezed_annotation/freezed_annotation.dart';
   15: 
   16: part 'decision_circle.freezed.dart';
   17: part 'decision_circle.g.dart';
   18: 
   19: /// A participant session in the decision circle.
   20: @freezed
   21: class DecisionCircleParticipant with _$DecisionCircleParticipant {
   22:   const factory DecisionCircleParticipant({
   23:     required String sessionId,
   24:     required String personaLabel,
   25:     String? deviceId,
   26:     DateTime? lastSeenAt,
   27:   }) = _DecisionCircleParticipant;
   28: 
   29:   factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>
   30:       _$DecisionCircleParticipantFromJson(json);
   31: }
   32: 
   33: /// The DecisionCircle document.
   34: @freezed
   35: class DecisionCircle with _$DecisionCircle {
   36:   const factory DecisionCircle({
   37:     required String projectId,
   38:     required String shopId,
   39:     required String primaryCustomerUid,
   40: 
   41:     /// Participant sessions â€” each one represents a persona who has
   42:     /// looked at this project on this device.
   43:     @Default(<DecisionCircleParticipant>[])
   44:     List<DecisionCircleParticipant> participants,
   45: 
   46:     /// The currently active persona label â€” updated when the device-holder
   47:     /// switches personas via P2.2 toggle. Shopkeeper sees this in the
   48:     /// project detail to know who is currently looking.
   49:     String? currentActivePersona,
   50:     required DateTime createdAt,
   51:   }) = _DecisionCircle;
   52: 
   53:   factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
   54:       _$DecisionCircleFromJson(json);
   55: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions/src/join_decision_circle.ts | ForEach-Object { if($i -ge 243 -and $i -le 380){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 937ms:
  243:       // â”€â”€ 2. Reassign Project.customerUid â”€â”€
  244:       // Token path (wa.me DC join): SKIP. The token path is a participant
  245:       // add â€” sourceUid remains the customer of record for their project.
  246:       // Reassigning customerUid to destUid would break the `firestore.rules`
  247:       // gate `resource.data.customerUid == request.auth.uid` for sourceUid,
  248:       // locking the original customer out of their own order.
  249:       //
  250:       // Legacy path (phone collision, no token): full reassignment.
  251:       // SEC003 fix: sequential batches, merged arrayRemove+arrayUnion.
  252:       let projectsSnap: admin.firestore.QuerySnapshot | null = null;
  253:       if (!tokenPayload) {
  254:         const projectsQuery = shopRef
  255:           .collection('projects')
  256:           .where('customerUid', '==', sourceUid);
  257:         projectsSnap = await projectsQuery.get();
  258:       }
  259: 
  260:       if (projectsSnap && !projectsSnap.empty) {
  261:         const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
  262:         for (let i = 0; i < projectsSnap.docs.length; i += BATCH_SIZE) {
  263:           chunks.push(projectsSnap.docs.slice(i, i + BATCH_SIZE));
  264:         }
  265: 
  266:         for (const chunk of chunks) {
  267:           const batch = db.batch();
  268:           for (const projDoc of chunk) {
  269:             batch.update(projDoc.ref, {
  270:               customerUid: destUid,
  271:               previousCustomerUid: sourceUid,
  272:               updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  273:               updatedByUid: SYSTEM_UID,
  274:             });
  275:           }
  276:           await batch.commit();
  277:         }
  278:       }
  279: 
  280:       // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
  281:       // Codex P1-2: when a token is present, the thread to update is the one
  282:       // whose threadId == tokenPayload.projectId. Since threadId == projectId
  283:       // (architecture Â§6.1 â€” chatThread document ID == project document ID),
  284:       // we fetch it directly by doc ID â€” no compound query, no index needed.
  285:       // Legacy path (no token) still queries by participantUids array-contains.
  286:       // updateThread helper â€” `replaceSource` controls whether sourceUid is
  287:       // removed before destUid is added.
  288:       //   Token path (participant add): replaceSource=false â†’ sourceUid stays,
  289:       //     destUid is added. The original customer keeps chat access.
  290:       //   Legacy path (account merge): replaceSource=true â†’ sourceUid removed,
  291:       //     destUid takes over (existing behaviour).
  292:       const updateThread = async (
  293:         threadRef: admin.firestore.DocumentReference,
  294:         threadData: admin.firestore.DocumentData,
  295:         replaceSource: boolean,
  296:       ): Promise<void> => {
  297:         const currentParticipants: string[] = threadData.participantUids ?? [];
  298:         const filtered = replaceSource
  299:           ? currentParticipants.filter((uid: string) => uid !== sourceUid)
  300:           : currentParticipants;
  301:         const uniqueParticipants = [...new Set([...filtered, destUid])];
  302:         const batch = db.batch();
  303:         batch.update(threadRef, {
  304:           participantUids: uniqueParticipants,
  305:           updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  306:           updatedByUid: SYSTEM_UID,
  307:         });
  308:         await batch.commit();
  309:       };
  310: 
  311:       let threadsUpdated = 0;
  312:       if (tokenPayload) {
  313:         // Token path: direct fetch by projectId (no index required).
  314:         const threadSnap = await shopRef
  315:           .collection('chatThreads')
  316:           .doc(tokenPayload.projectId)
  317:           .get();
  318:         if (!threadSnap.exists) {
  319:           // A valid token whose projectId has no matching chatThread means the
  320:           // project was deleted or the thread was never created. Surface an
  321:           // explicit error rather than silently returning { success: true }.
  322:           throw new HttpsError(
  323:             'not-found',
  324:             `chatThread for project '${tokenPayload.projectId}' not found.`,
  325:           );
  326:         }
  327:         const threadData = threadSnap.data()!;
  328:         const participants: string[] = threadData.participantUids ?? [];
  329:         // Verify sourceUid is already a participant in this thread.
  330:         // Prevents a malicious customer from adding themselves to
  331:         // another customer's thread by guessing a projectId.
  332:         if (!participants.includes(sourceUid)) {
  333:           throw new HttpsError(
  334:             'permission-denied',
  335:             'sourceUid is not a participant in the target chatThread.',
  336:           );
  337:         }
  338:         // Token path: ADD destUid, keep sourceUid (participant add, not merge).
  339:         await updateThread(threadSnap.ref, threadData, /* replaceSource= */ false);
  340:         threadsUpdated = 1;
  341:       } else {
  342:         // Legacy path: query by participantUids.
  343:         const threadsSnap = await shopRef
  344:           .collection('chatThreads')
  345:           .where('participantUids', 'array-contains', sourceUid)
  346:           .get();
  347:         if (!threadsSnap.empty) {
  348:           threadsUpdated = threadsSnap.size;
  349:           const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
  350:           for (let i = 0; i < threadsSnap.docs.length; i += BATCH_SIZE) {
  351:             chunks.push(threadsSnap.docs.slice(i, i + BATCH_SIZE));
  352:           }
  353:           for (const chunk of chunks) {
  354:             for (const threadDoc of chunk) {
  355:               // Legacy path: REPLACE sourceUid with destUid (full account merge).
  356:               await updateThread(threadDoc.ref, threadDoc.data(), /* replaceSource= */ true);
  357:             }
  358:           }
  359:         }
  360:       }
  361: 
  362:       // â”€â”€ Audit trail â”€â”€
  363:       try {
  364:         await db
  365:           .collection(AUDIT_COLLECTION)
  366:           .doc(AUDIT_DOC_ID)
  367:           .collection(AUDIT_HISTORY_SUBCOLLECTION)
  368:           .add({
  369:             executedAt: admin.firestore.FieldValue.serverTimestamp(),
  370:             sourceUid,
  371:             destUid,
  372:             shopId,
  373:             callerUid,
  374:             projectsReassigned: projectsSnap?.size ?? 0,
  375:             threadsUpdated: threadsUpdated,
  376:             executedByUid: SYSTEM_UID,
  377:           });
  378:       } catch (err) {
  379:         logger.error('Failed to write decision circle audit entry', {
  380:           error: err instanceof Error ? err.message : String(err),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"decision_circles.*get|collection\\('decision_circles'\\).*snapshots|DecisionCircle.fromJson|collection\\('decision_circles'\\)\" -n apps packages" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1068ms:
packages\lib_core\lib\src\models\decision_circle.dart:53:  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
apps\customer_app\lib\features\project\draft_controller.dart:284:          .collection('decision_circles')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/customer_app/lib/features/pariwar/persona_toggle.dart | ForEach-Object { if($i -ge 80 -and $i -le 130){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1103ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 960 -and $i -le 1040){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 849ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 1038 -and $i -le 1070){ '"'{0,5}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 815ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw docs/runbook/prod_catalog_seed.md | Select-String -Pattern "shop doc|provision|pre-flight|shopId|active" -Context 2,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 686ms:

> # Production catalog seed â€” runbook (A6)

Routine operation: copy catalog collections (inventory, curatedShortlists,
theme, voiceNotes metadata, golden_hour_photos metadata) from a source env
(dev or staging) into `yugma-dukaan-prod` for a specific tenant `shopId`.

> **Why this exists.** Production catalog is empty until the product team
> approves the devâ†’prod copy. This is a manually triggered, audited operation
> with a sandbox dry-run preview. It is not part of any auto-deploy.

---

## Trigger

Run this when **all** are true:

- Product team has approved seeding dev catalog content into prod for the
  named tenant (record the approval in the PR or Slack thread used to
  authorize the run).
- The source env (`dev` or `staging`) for the named `shopId` has been
  reviewed by Sunil-bhaiya / Sunita-ji and signed off as the catalog they
  want customers to see on Day 1.
- Dest env is `yugma-dukaan-prod` AND that project currently has zero docs
  in `/shops/{shopId}/{inventory,curatedShortlists,theme,voiceNotes,golden_hour_photos}`,
  OR an explicit decision has been logged to overwrite existing prod docs.

Do **not** run this to "fix" an in-flight customer flow. The seed overwrites
docs by ID; mid-flight customers may see partial state. For corrective
patches, use a per-doc Firestore Console edit instead.

---

## Containment â€” dry-run first, always

Every run starts in dry-run mode. The workflow_dispatch path forces
`--commit`; for a dry-run preview, use the local CLI path below.

### Local dry-run preview (recommended before every prod run)

```bash
# Place SA keys somewhere outside the repo. Both must exist.
# - sa-src.json: reader on yugma-dukaan-dev (or yugma-dukaan-staging)
# - sa-dest.json: writer on yugma-dukaan-prod
export GOOGLE_APPLICATION_CREDENTIALS_SRC=$HOME/.gcp/sa-dev.json
export GOOGLE_APPLICATION_CREDENTIALS_DEST=$HOME/.gcp/sa-prod.json

cd tools
npm install
npm run seed-prod-catalog -- \
  --src-env dev \
  --dest-env prod \
  --shop-id sunil-trading-company
```

Output goes to `/sandbox/sunil-trading-company/{collection}/...` in
`yugma-dukaan-prod`. Inspect the sandbox tree in Firebase Console:

```
firestore-prod / sandbox / sunil-trading-company / inventory / sku-...
                                                / curatedShortlists / shaadi
                                                / theme / current
                                                / voiceNotes / vn-...
                                                / golden_hour_photos / gh-...
```

Verify:

- Counts in the dry-run summary match what's expected from dev.
- No SKIP entries exceed the count expected from PII filtering (catalog
  collections should normally have 0 skips â€” investigate if non-zero).
- A spot-check of three SKU docs matches the dev source.
- Theme doc colors match the locked `frontend-design-bundle` palette
  (no `#FF00FF` / synthetic-shop sentinel values).

After review, **delete the sandbox tree** before the real seed:

```bash
# In Firebase Console: delete /sandbox/{shopId} (recursive).
# Or via gcloud:
firebase firestore:delete "sandbox/sunil-trading-company" --recursive --project yugma-dukaan-prod --yes
```

---

## Resolution â€” commit via workflow_dispatch

After a clean dry-run review, run the workflow:

1. Navigate to GitHub â†’ Actions â†’ **Seed â€” production catalog** â†’ Run workflow.
2. Inputs:
   - `confirm` = `SEED-PROD` (literal string)
   - `shop_id` = e.g. `sunil-trading-company`
   - `src_env` = `dev` (or `staging`)
3. Click Run.

The workflow:

- Validates `confirm == SEED-PROD`.
- Loads `FIREBASE_DEV_SA_KEY` (or `FIREBASE_STAGING_SA_KEY`) and
  `FIREBASE_PRODUCTION_SA_KEY` from repo secrets.
- Sets `YUGMA_ALLOW_PROD_COMMIT=1` and runs the script with `--commit`.
- Writes catalog docs to `/shops/{shopId}/...`.
- Writes a synchronous audit row to `/system/catalog_seed_log/runs/{seedId}`
  with `{seedId, shopId, srcEnv, destEnv, docsSeeded, docsSkipped,
  perCollection, seededByUid: 'system_catalog_seeder', seededAt}`.
- Removes the SA keys from the runner.

**On success:** verify the audit row exists and the doc counts match the
dry-run summary. Inform the requester (Slack thread, PR comment).

**On failure:** the script exits non-zero; the workflow marks the run as
failed. Read the failed step's logs. Do **not** re-run blindly â€” failures
mid-batch leave a partial write to `/shops/{shopId}/`. Inspect the audit
collection (no row will have been written if the script aborted before
the audit step) and the affected collections, then either:

- Roll forward: fix the cause, run dry-run again, re-run commit (the
  script overwrites by doc ID, so re-runs are idempotent for the docs
  it managed to copy).
- Roll back: manually delete the partially-written docs from prod via
  Firebase Console, then start over from the dry-run step.

---

## Post-mortem

Routine op â€” no post-mortem required for successful runs. The audit row
at `/system/catalog_seed_log/runs/{seedId}` is the durable record (rules
SEC006 makes this readable to platform admin claims only).

For failed runs that required a manual roll-back, write a one-paragraph
note in the runbook history below describing what failed and what was
rolled back, so the next operator has context.

### Run history

| Date | shopId | srcâ†’dest | Outcome | Notes |
|---|---|---|---|---|
| _add rows here_ | | | | |

---

## Related

- Script: `tools/src/seed_prod_catalog.ts`
- Workflow: `.github/workflows/seed-prod-catalog.yml`
- Rules covering audit collection: `firestore.rules` `/system/{docId}` (SEC006)
- Sister runbook (deploy gate): `.github/workflows/deploy-production.yml`




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 1b92e3b52a6eecc6a7c60bee650ccaba2378497c' in C:\Alok\Business Projects\Almira-Project
2026-05-07T14:38:11.705308Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.7 seconds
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

 exited 1 in 692ms:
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

codex
The patch introduces CI/deploy blockers in Functions linting and Flutter analysis. It also has consent-flow edge cases and a privacy-link launch issue that should be fixed before considering the change correct.

Full review comments:

- [P1] Remove the forbidden require in the backup test — C:\Alok\Business Projects\Almira-Project\functions\test\firestore_backup.test.ts:98-98
  The functions ESLint config parses tests as ES modules and forbids `require`; running `npm run lint` now fails at this line with `@typescript-eslint/no-require-imports` and `no-undef`. Cloud Functions CI and Firebase predeploy both run this lint step, so this blocks deploying the new backup function.

- [P1] Await the futures in the async commit handler — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:71-79
  `unawaited_futures` is promoted to an error in `analysis_options.yaml`, and this async handler now drops the Futures from `HapticFeedback.heavyImpact()` and the null-user `startCommit()` branch. This makes `melos run analyze` fail for `customer_app`; await them or explicitly wrap them in `unawaited(...)`.

- [P2] Launch the privacy URL without the canLaunchUrl gate — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\dpdp_consent_sheet.dart:146-147
  On Android 11+ this app's manifest does not declare an `ACTION_VIEW` `https` query, so `canLaunchUrl` can return false for ordinary browser links; because `launchUrl` is only called inside this branch, the Privacy Policy link silently does nothing on those devices. Use `launchUrl` directly or add the required queries.

- [P2] Record consent after the final phone UID is known — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:107-112
  When an anonymous OTP upgrade hits `credential-already-in-use`, `PhoneUpgradeCoordinator` signs into the existing phone UID after this consent row has already been written under the abandoned anonymous UID. The purchase then commits under the destination UID with no `consentLog` evidence attached to that final customer identity, so record/migrate the consent after the upgrade resolves.

- [P2] Require consent for the current notice version — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:72-72
  Because this returns true for any existing row, a user who consented to `v0.1` will skip the sheet after `kDpdpConsentNoticeVersion` is bumped, even though the sheet documents that version changes should re-prompt. That leaves no `consentLog` evidence for the new notice text/version; filter by the current version or notice hash before memoizing.
2026-05-07T14:39:17.924079Z ERROR codex_core::session: failed to record rollout items: thread 019e02ca-ab92-78b1-a320-fcbce5195c86 not found
2026-05-07T14:39:18.108370Z ERROR codex_core::session: failed to record rollout items: thread 019e02ca-aacf-7383-8f1a-cd67585ba59c not found
The patch introduces CI/deploy blockers in Functions linting and Flutter analysis. It also has consent-flow edge cases and a privacy-link launch issue that should be fixed before considering the change correct.

Full review comments:

- [P1] Remove the forbidden require in the backup test — C:\Alok\Business Projects\Almira-Project\functions\test\firestore_backup.test.ts:98-98
  The functions ESLint config parses tests as ES modules and forbids `require`; running `npm run lint` now fails at this line with `@typescript-eslint/no-require-imports` and `no-undef`. Cloud Functions CI and Firebase predeploy both run this lint step, so this blocks deploying the new backup function.

- [P1] Await the futures in the async commit handler — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:71-79
  `unawaited_futures` is promoted to an error in `analysis_options.yaml`, and this async handler now drops the Futures from `HapticFeedback.heavyImpact()` and the null-user `startCommit()` branch. This makes `melos run analyze` fail for `customer_app`; await them or explicitly wrap them in `unawaited(...)`.

- [P2] Launch the privacy URL without the canLaunchUrl gate — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\dpdp_consent_sheet.dart:146-147
  On Android 11+ this app's manifest does not declare an `ACTION_VIEW` `https` query, so `canLaunchUrl` can return false for ordinary browser links; because `launchUrl` is only called inside this branch, the Privacy Policy link silently does nothing on those devices. Use `launchUrl` directly or add the required queries.

- [P2] Record consent after the final phone UID is known — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:107-112
  When an anonymous OTP upgrade hits `credential-already-in-use`, `PhoneUpgradeCoordinator` signs into the existing phone UID after this consent row has already been written under the abandoned anonymous UID. The purchase then commits under the destination UID with no `consentLog` evidence attached to that final customer identity, so record/migrate the consent after the upgrade resolves.

- [P2] Require consent for the current notice version — C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\auth\consent_repo.dart:72-72
  Because this returns true for any existing row, a user who consented to `v0.1` will skip the sheet after `kDpdpConsentNoticeVersion` is bumped, even though the sheet documents that version changes should re-prompt. That leaves no `consentLog` evidence for the new notice text/version; filter by the current version or notice hash before memoizing.
