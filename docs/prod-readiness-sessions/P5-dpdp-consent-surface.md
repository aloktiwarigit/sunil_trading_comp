You are implementing Phase A (P0) production readiness for Yugma Dukaan — DPDP consent stream.

⚠️  PREREQUISITE CHECK — do this before anything else:
   grep -r "Fraunces" apps/marketing_site/public/fonts/
   If that returns empty → P1 (typography session) hasn't merged yet. STOP and report back.
   Also verify: git log --oneline -5 should show "fix(A3): resolve decision_circles path split-brain"
   If A3 isn't merged → P2 (backend session) hasn't merged. STOP and report back.

Branch off from main into a worktree: feat/prod-readiness-A5-dpdp

CONTEXT:
- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gate A5
- C:\Alok\Business Projects\Almira-Project\docs\legal\dpdp-consent-notice-v0.1.md — READ THIS IN FULL
  (it has the bilingual consent copy + implementation spec at lines 63-74)
- C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md §9 (auth cross-cutting)

MODEL: Opus 4.7

AUTONOMY INSTRUCTION: Implement autonomously. For anything touching auth or Firestore rules,
run: codex exec "<question>" before proceeding. Auth + consent is high-blast-radius.

CRITICAL: Customer auth contract (from project memory):
- Customers (anon + phone) NEVER get shopId claim — only operators do
- Rules must use Map.get('claim', null) + document-field identity, never dot-access claims
- Anonymous auth already enabled for browse; OTP only at commit moment

=== GATE A5: DPDP consent surface (three-app rollout) ===

Before implementing, read and understand:
1. apps/customer_app/lib/features/auth/otp_screen.dart (or wherever OTP is triggered — search for AuthProvider.requestOtp or similar)
2. apps/customer_app/lib/features/project/draft_controller.dart (where commit flow starts)
3. packages/lib_core/lib/src/adapters/auth_provider.dart (interface and AuthTier enum)
4. firestore.rules — understand existing customers/{uid} document structure

Then ask Codex before building the consent gate:
codex exec "In a Flutter app using Riverpod where anonymous auth is always active and phone OTP is only requested at the 'commit' moment (C3.4), what is the cleanest pattern for a DPDP consent gate — show or skip bottom sheet based on a Firestore-persisted consent log? Should I use a Riverpod AsyncNotifier, a simple Riverpod FutureProvider, or a one-shot initState check? The consent log is at /shops/{shopId}/customers/{uid}/consentLog/{timestamp}."

=== PART A: customer_app consent sheet and gate ===

1. Create apps/customer_app/lib/features/auth/consent_repo.dart:
   - Method: Future<bool> hasConsented(String shopId, String uid)
     → queries /shops/{shopId}/customers/{uid}/consentLog (get latest doc, check if exists)
   - Method: Future<void> recordConsent(String shopId, String uid, String version)
     → writes /shops/{shopId}/customers/{uid}/consentLog/{timestamp}: { version, noticeHash: sha256(noticeText), locale: 'hi', consentedAt: serverTimestamp() }
   - The /customers/{uid} document may or may not exist yet — use set with merge
   - DO NOT call FirebaseFirestore.instance directly — go through existing Firestore access pattern in the codebase (check how other repos do it in lib_core)

2. Create apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart:
   - showDpdpConsentSheet(BuildContext context, WidgetRef ref) → Future<bool>
   - Uses showModalBottomSheet (NOT Navigator.push — per implementation spec)
   - NOT dismissable by tapping outside (isDismissible: false) — user must choose
   - Content from docs/legal/dpdp-consent-notice-v0.1.md lines 38-59 (Hindi text)
   - Font: Mukta 13sp, color #666666 (per spec lines 67-70)
   - Max height: 60% of screen height (scrollable if needed)
   - Primary CTA: "OTP Confirm करें" → returns true (consent given)
   - Secondary CTA: "सिर्फ़ देखें" (Browse only) → returns false (no consent, stay anon)
   - Footer links to privacy policy URL: https://sunil-trading-company.yugmalabs.ai/privacy
   - Uses Riverpod ref to read consentRepo

3. Find where OTP is requested (search for the phone OTP trigger in the commit flow):
   - It should be somewhere in draft_controller.dart or a screen that calls AuthProvider.requestOtp
   - Insert consent gate BEFORE the OTP request:
     if (!await consentRepo.hasConsented(shopId, uid)) {
       final consented = await showDpdpConsentSheet(context, ref);
       if (!consented) {
         // user chose browse-only — stop commit flow gracefully
         // show snackbar: "OTP ज़रूरी है ख़रीदारी के लिए"
         return;
       }
       await consentRepo.recordConsent(shopId, uid, 'v0.1');
     }
   - The consent is ONE-TIME PER UID — hasConsented returns true on all subsequent sessions

4. Write integration test: apps/customer_app/integration_test/dpdp_consent_test.dart
   - Pump widget tree to the commit screen
   - Assert: bottom sheet appears before OTP dialog
   - Tap "OTP Confirm करें" — assert consent doc exists in Firestore emulator
   - Tap "सिर्फ़ देखें" — assert OTP is NOT requested, user remains anonymous

=== PART B: marketing_site privacy + terms pages ===

NOTE: BaseLayout.astro fonts section has been changed by P1 (A4). DO NOT re-edit the fonts section.
Only add footer links — edit the footer region of BaseLayout.astro.

1. Check that P1 has already removed Google Fonts CDN from BaseLayout.astro. If not — STOP, P1 hasn't merged.

2. Create apps/marketing_site/src/pages/privacy.astro:
   - Layout: BaseLayout with title="Privacy Policy — Yugma Dukaan"
   - Content: render docs/legal/privacy-policy-v0.1.md as HTML
   - Use Astro's Markdown import or copy the content as prose HTML
   - Style: Mukta body font (now self-hosted from A4), 680px max-width, oxblood headings

3. Create apps/marketing_site/src/pages/terms.astro:
   - Same pattern for docs/legal/terms-of-service-v0.1.md

4. Add to apps/marketing_site/src/layouts/BaseLayout.astro footer section ONLY:
   - Links: Privacy Policy → /privacy | Terms of Service → /terms
   - Use Hindi labels: "गोपनीयता नीति | उपयोग की शर्तें"
   - Positioned in existing footer (check index.astro footer structure for the pattern)

5. Verify: cd apps/marketing_site && npm run build — confirms pages compile

=== PART C: shopkeeper_app privacy + terms links ===

1. Read apps/shopkeeper_app/lib/features/settings/settings_screen.dart
2. Add two tiles to the settings screen (at the bottom, below existing tiles):
   - "गोपनीयता नीति" (Privacy Policy) → url_launcher to https://sunil-trading-company.yugmalabs.ai/privacy
   - "उपयोग की शर्तें" (Terms of Service) → url_launcher to https://sunil-trading-company.yugmalabs.ai/terms
   - Check if url_launcher is in shopkeeper_app pubspec.yaml — add if missing
   - Label font: use the same pattern as existing labels in this screen (const AppStringsHi() — don't introduce LocaleResolver here, B24 handles that sweep)

=== PART D: Firestore rules + cross-tenant integrity test ===

1. Edit firestore.rules:
   Find the /shops/{shopId}/customers/{uid} match block.
   ADD inside it:
     match /consentLog/{ts} {
       allow create: if request.auth != null && request.auth.uid == uid;
       allow read: if isOperatorOfShop(shopId);
       allow update, delete: if false;
     }

   IMPORTANT: Verify the customer auth contract — request.auth.uid == uid for customer identity,
   NOT a shopId claim check (customers don't have shopId claims).

2. Add to firestore.indexes.json a composite index for consent lookups if needed.

3. Read tools/src/cross_tenant_integrity.test.ts — find the end of the file.
   NOTE: P2's A3 may have already added tests here. Check git log to see what A3 added.
   Add consentLog cross-tenant tests AFTER whatever A3 added:
   - shop_1 customer cannot read shop_2's consentLog docs
   - shop_1 customer can create their own consentLog doc
   - Operator of shop_1 can read shop_1 consentLog
   - Operator of shop_1 CANNOT read shop_2 consentLog

4. Run: cd tools && npm test (or check which runner handles the TS rules tests)

=== DONE CONDITION ===
- Branch feat/prod-readiness-A5-dpdp has commits for each part (A-D)
- Consent bottom sheet renders in customer_app
- Consent doc written to /shops/{shopId}/customers/{uid}/consentLog/{ts}
- Privacy + Terms pages exist in marketing site (npm run build clean)
- Shopkeeper settings has privacy/terms links
- firestore.rules has immutable consentLog rule
- Cross-tenant test covers consentLog isolation
- melos run test clean
- Google Fonts CDN NOT re-introduced in BaseLayout.astro

DO NOT merge or push. Leave for orchestrator.
DO NOT add new top-level Firestore collections.
DO NOT bypass AuthProvider for OTP request.
