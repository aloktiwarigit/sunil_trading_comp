OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e0985-1598-7150-af99-2852c0446c2a
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 --stat; git diff f016764d054ce2c8a700c5bd0e3507361cf030c9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1518ms:
 .gitignore                                         |   5 +
 .../lib/features/orders/order_detail_screen.dart   |   1 +
 .../lib/features/orders/order_list_screen.dart     |   3 +-
 .../lib/features/project/draft_controller.dart     |  12 +-
 .../lib/features/shop/deactivation_banner.dart     |   1 +
 .../features/udhaar/customer_udhaar_screen.dart    |   1 +
 apps/customer_app/lib/routes/router.dart           |  13 +-
 apps/marketing_site/src/layouts/BaseLayout.astro   |   9 +
 apps/marketing_site/src/lib/fetch_shop_content.ts  |  60 +--
 apps/marketing_site/src/pages/index.astro          | 489 ++++++++++++++++++++-
 apps/shopkeeper_app/android/app/build.gradle.kts   |   2 +-
 .../android/app/google-services.json               | 102 ++++-
 .../lib/features/curation/curation_screen.dart     | 286 ++++++++----
 .../dashboard/analytics_dashboard_screen.dart      |   1 +
 .../lib/features/dashboard/home_dashboard.dart     |   5 +-
 .../lib/features/inventory/create_sku_screen.dart  |   1 +
 .../lib/features/inventory/edit_sku_screen.dart    | 121 ++++-
 .../inventory/golden_hour_capture_screen.dart      |   1 +
 .../features/inventory/inventory_list_screen.dart  | 136 ++++--
 .../features/orders/active_projects_screen.dart    |   1 +
 .../features/presence/presence_toggle_screen.dart  | 298 +++++++------
 .../lib/features/settings/settings_screen.dart     |  59 +--
 .../lib/features/udhaar/udhaar_list_screen.dart    |   1 +
 .../features/voice/greeting_management_screen.dart | 221 +++++-----
 apps/shopkeeper_app/lib/routes/router.dart         |  10 +-
 apps/shopkeeper_app/test/widget_test.dart          |  33 ++
 .../P1-typography-invoice-marketing-fonts.md       | 103 +++++
 .../P2-backend-ops-DC-fix-backup-paging.md         | 127 ++++++
 .../P3-infra-seed-launcher-ci.md                   |  94 ++++
 .../P4-docs-legal-threat-model.md                  |  95 ++++
 .../P5-dpdp-consent-surface.md                     | 152 +++++++
 docs/prod-readiness-sessions/README.md             |  70 +++
 docs/production-readiness-review-2026-05-06.md     | 325 ++++++++++++++
 firestore.rules                                    |  14 +-
 packages/lib_core/lib/src/locale/strings_base.dart |   2 +-
 packages/lib_core/lib/src/locale/strings_hi.dart   |   2 +-
 review_1_landing.png                               | Bin 323996 -> 0 bytes
 review_2_shortlist.png                             | Bin 78425 -> 0 bytes
 review_3_budget.png                                | Bin 78425 -> 0 bytes
 review_4_fixed.png                                 | Bin 368411 -> 0 bytes
 review_5_material.png                              | Bin 403391 -> 0 bytes
 review_landing_check.png                           | Bin 324365 -> 0 bytes
 screenshot.png                                     | Bin 145189 -> 0 bytes
 screenshot2.png                                    | Bin 52524 -> 0 bytes
 screenshot_after_reinstall.png                     | Bin 331275 -> 0 bytes
 screenshot_cart_error.png                          | Bin 54184 -> 0 bytes
 screenshot_check.png                               | Bin 196873 -> 0 bytes
 screenshot_clean_build.png                         | Bin 62121 -> 0 bytes
 screenshot_column_body.png                         | Bin 47260 -> 0 bytes
 screenshot_column_loaded.png                       | Bin 65105 -> 0 bytes
 screenshot_current.png                             | Bin 54271 -> 0 bytes
 screenshot_final.png                               | Bin 45954 -> 0 bytes
 screenshot_fixed.png                               | Bin 134962 -> 0 bytes
 screenshot_fixed_layout.png                        | Bin 64609 -> 0 bytes
 screenshot_fresh_install.png                       | Bin 166532 -> 0 bytes
 screenshot_loaded.png                              | Bin 145665 -> 0 bytes
 screenshot_loaded_final.png                        | Bin 64221 -> 0 bytes
 screenshot_moto_deploy.png                         | Bin 55957 -> 0 bytes
 screenshot_moto_fixed.png                          | Bin 54946 -> 0 bytes
 screenshot_moto_g.png                              | Bin 64421 -> 0 bytes
 screenshot_moto_now.png                            | Bin 62528 -> 0 bytes
 screenshot_new_layout.png                          | Bin 46275 -> 0 bytes
 screenshot_now.png                                 | Bin 145160 -> 0 bytes
 screenshot_reseeded.png                            | Bin 146047 -> 0 bytes
 screenshot_seeded.png                              | Bin 97408 -> 0 bytes
 screenshot_theme_fixed.png                         | Bin 62583 -> 0 bytes
 screenshot_with_data.png                           | Bin 64680 -> 0 bytes
 67 files changed, 2378 insertions(+), 478 deletions(-)
diff --git a/.gitignore b/.gitignore
index fe56b0d..4057eae 100644
--- a/.gitignore
+++ b/.gitignore
@@ -123,3 +123,8 @@ snap_*.png
 docs/reviews/.*.log
 docs/reviews/.codex-*.txt
 docs/reviews/.phase-*.log
+
+# Codex review worktree scratch — UI screenshot dumps, logcat tails, package
+# dumps captured during local Codex review runs. Evidence that matters lives
+# in docs/reviews/codex-phase-*.md (committed); this dir is throwaway.
+.codex-review/
diff --git a/apps/customer_app/lib/features/orders/order_detail_screen.dart b/apps/customer_app/lib/features/orders/order_detail_screen.dart
index d9b2cbe..0ee9218 100644
--- a/apps/customer_app/lib/features/orders/order_detail_screen.dart
+++ b/apps/customer_app/lib/features/orders/order_detail_screen.dart
@@ -102,6 +102,7 @@ class OrderDetailScreen extends ConsumerWidget {
           strings.ordersTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
diff --git a/apps/customer_app/lib/features/orders/order_list_screen.dart b/apps/customer_app/lib/features/orders/order_list_screen.dart
index 3991ad9..a276363 100644
--- a/apps/customer_app/lib/features/orders/order_list_screen.dart
+++ b/apps/customer_app/lib/features/orders/order_list_screen.dart
@@ -77,6 +77,7 @@ class OrderListScreen extends ConsumerWidget {
           strings.ordersTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
@@ -182,7 +183,7 @@ class _OrderCard extends StatelessWidget {
             Row(
               children: [
                 Text(
-                  'â‚¹${formatInr(project.totalAmount)}',
+                  '\u20B9${formatInr(project.totalAmount)}',
                   style: theme.monoNumeral.copyWith(
                     fontSize: YugmaTypeScale.bodyLarge,
                     fontWeight: FontWeight.w700,
diff --git a/apps/customer_app/lib/features/project/draft_controller.dart b/apps/customer_app/lib/features/project/draft_controller.dart
index 2008476..dee2d93 100644
--- a/apps/customer_app/lib/features/project/draft_controller.dart
+++ b/apps/customer_app/lib/features/project/draft_controller.dart
@@ -123,8 +123,7 @@ class DraftController extends AsyncNotifier<DraftState> {
   ///
   /// C3.2 Edge #1: optimistic UI — state updates before Firestore write.
   Future<bool> addSku(InventorySku sku) async {
-    final current = state.valueOrNull;
-    if (current == null) return false;
+    final current = await _currentOrBuild();
 
     // Check if SKU is already in the draft.
     final alreadyExists =
@@ -258,6 +257,15 @@ class DraftController extends AsyncNotifier<DraftState> {
   // Private helpers
   // ---------------------------------------------------------------------------
 
+  Future<DraftState> _currentOrBuild() async {
+    final current = state.valueOrNull;
+    if (current != null) return current;
+
+    final loaded = await build();
+    state = AsyncData(loaded);
+    return loaded;
+  }
+
   Future<void> _createDraftProject(List<LineItem> items) async {
     final authProvider = ref.read(authProviderInstanceProvider);
     final user = authProvider.currentUser;
diff --git a/apps/customer_app/lib/features/shop/deactivation_banner.dart b/apps/customer_app/lib/features/shop/deactivation_banner.dart
index 19265e2..9f2ba1c 100644
--- a/apps/customer_app/lib/features/shop/deactivation_banner.dart
+++ b/apps/customer_app/lib/features/shop/deactivation_banner.dart
@@ -143,6 +143,7 @@ class DeactivationFaqScreen extends StatelessWidget {
           strings.shopDeactivationFaqTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
diff --git a/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dart b/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dart
index 26b2bf9..5b815e7 100644
--- a/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dart
+++ b/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dart
@@ -63,6 +63,7 @@ class CustomerUdhaarScreen extends ConsumerWidget {
           style: TextStyle(
             fontFamily: theme.fontFamilyDevanagariDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
diff --git a/apps/customer_app/lib/routes/router.dart b/apps/customer_app/lib/routes/router.dart
index 53a1d6f..ec4d41a 100644
--- a/apps/customer_app/lib/routes/router.dart
+++ b/apps/customer_app/lib/routes/router.dart
@@ -250,11 +250,12 @@ final routerProvider = Provider<GoRouter>((ref) {
                   shellRef.watch(onboardingControllerProvider);
               final data = shellOnboarding.valueOrNull;
               if (data == null) return child;
-              return Material(
-                color: Colors.transparent,
-                child: Column(
+              return Scaffold(
+                backgroundColor: Colors.transparent,
+                body: child,
+                bottomNavigationBar: Column(
+                  mainAxisSize: MainAxisSize.min,
                   children: [
-                    Expanded(child: child),
                     ShopkeeperPresenceDock(
                       onVoiceNote: () {},
                       strings: data.strings,
@@ -262,6 +263,10 @@ final routerProvider = Provider<GoRouter>((ref) {
                       onOrdersTap: () => context.go('/orders'),
                       onUdhaarTap: () => context.go('/udhaar'),
                     ),
+                    Container(
+                      height: 56,
+                      color: context.yugmaTheme.shopSurface,
+                    ),
                   ],
                 ),
               );
diff --git a/apps/marketing_site/src/layouts/BaseLayout.astro b/apps/marketing_site/src/layouts/BaseLayout.astro
index 81cec1f..c92fb76 100644
--- a/apps/marketing_site/src/layouts/BaseLayout.astro
+++ b/apps/marketing_site/src/layouts/BaseLayout.astro
@@ -141,6 +141,7 @@ const { title, description = '' } = Astro.props;
 
       html {
         scroll-behavior: smooth;
+        max-width: 100%;
       }
 
       body {
@@ -149,6 +150,8 @@ const { title, description = '' } = Astro.props;
         color: var(--color-text-primary);
         line-height: 1.6;
         -webkit-font-smoothing: antialiased;
+        max-width: 100%;
+        overflow-x: hidden;
       }
 
       a {
@@ -177,6 +180,10 @@ const { title, description = '' } = Astro.props;
         border: none;
         transition: all 0.2s ease;
         text-decoration: none;
+        max-width: 100%;
+        text-align: center;
+        white-space: normal;
+        overflow-wrap: anywhere;
       }
 
       .btn:hover { opacity: 0.92; transform: translateY(-1px); }
@@ -218,8 +225,10 @@ const { title, description = '' } = Astro.props;
       }
 
       .section-inner {
+        width: 100%;
         max-width: 900px;
         margin: 0 auto;
+        min-width: 0;
       }
 
       .section-title {
diff --git a/apps/marketing_site/src/lib/fetch_shop_content.ts b/apps/marketing_site/src/lib/fetch_shop_content.ts
index b173786..baa69db 100644
--- a/apps/marketing_site/src/lib/fetch_shop_content.ts
+++ b/apps/marketing_site/src/lib/fetch_shop_content.ts
@@ -66,46 +66,46 @@ const FALLBACK_SHOP: ShopContent = {
   greetingVoiceNoteUrl: '',
   curatedPreview: [
     {
-      skuId: 'placeholder-godrej-2d',
-      nameDevanagari: 'गोदरेज स्टील अलमारी (2 दरवाज़ा)',
-      nameEnglish: 'Godrej Steel Almirah — 2 Door',
-      priceInr: 14500,
-      thumbnailUrl: '',
+      skuId: 'godrej-slimline-2door-locker',
+      nameDevanagari: 'गोदरेज स्लिमलाइन 2 दरवाज़े लॉकर वाली',
+      nameEnglish: 'Godrej Slimline 2-Door with Locker',
+      priceInr: 24190,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
     },
     {
-      skuId: 'placeholder-godrej-4d',
-      nameDevanagari: 'गोदरेज स्टील अलमारी (4 दरवाज़ा)',
-      nameEnglish: 'Godrej Steel Almirah — 4 Door',
-      priceInr: 28000,
-      thumbnailUrl: '',
+      skuId: 'godrej-interio-aceline-6door',
+      nameDevanagari: 'गोदरेज एलाइन 6 दरवाज़े प्रीमियम',
+      nameEnglish: 'Godrej Interio Aceline 6-Door Premium',
+      priceInr: 35999,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/o/1/l/no-carbon-steel-900-66-slim00242f-brown-godrej-interio-1950-original-imahfw7gjsxmeahw.jpeg',
     },
     {
-      skuId: 'placeholder-triveni',
-      nameDevanagari: 'त्रिवेणी लोहे की अलमारी',
-      nameEnglish: 'Triveni Iron Almirah',
-      priceInr: 11000,
-      thumbnailUrl: '',
+      skuId: 'godrej-slimline-3door-mirror',
+      nameDevanagari: 'गोदरेज 3 दरवाज़े आईना वाली अलमारी',
+      nameEnglish: 'Godrej Interio Slimline 3-Door with Mirror',
+      priceInr: 29990,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/x/6/o/no-carbon-steel-900-78-30161803sd00983-red-godrej-interio-1985-original-imahfw7edzpcvyzh.jpeg',
     },
     {
-      skuId: 'placeholder-local-single',
-      nameDevanagari: 'लोकल लोहे की अलमारी (सिंगल)',
-      nameEnglish: 'Local Iron Almirah — Single',
-      priceInr: 6500,
-      thumbnailUrl: '',
+      skuId: 'godrej-storease-2door-compact',
+      nameDevanagari: 'गोदरेज स्टोरईज़ 2 दरवाज़े कॉम्पैक्ट',
+      nameEnglish: 'Godrej StorEase 2-Door Compact',
+      priceInr: 12790,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
     },
     {
-      skuId: 'placeholder-local-double',
-      nameDevanagari: 'लोकल लोहे की अलमारी (डबल)',
-      nameEnglish: 'Local Iron Almirah — Double',
-      priceInr: 12000,
-      thumbnailUrl: '',
+      skuId: 'budget-single-door-steel',
+      nameDevanagari: 'बजट सिंगल दरवाज़ा स्टील अलमारी',
+      nameEnglish: 'Budget Single-Door Steel Almirah',
+      priceInr: 5841,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/y/k/5/no-carbon-steel-914-25-48-30161803sd01749-grey-godrej-interio-original-imahk7f7pgytksbr.jpeg',
     },
     {
-      skuId: 'placeholder-dressing',
-      nameDevanagari: 'लोहे की ड्रेसिंग टेबल',
-      nameEnglish: 'Iron Dressing Table',
-      priceInr: 5500,
-      thumbnailUrl: '',
+      skuId: 'godrej-heavy-duty-locker',
+      nameDevanagari: 'गोदरेज हैवी ड्यूटी लॉकर अलमारी',
+      nameEnglish: 'Godrej Storofix Heavy Duty Locker',
+      priceInr: 10990,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/d/0/m/no-carbon-steel-90-71-3-slim00782-green-godrej-interio-195-body-original-imahk7f7qatd2ejf.jpeg',
     },
   ],
   primaryColor: '#1B3A4B',
diff --git a/apps/marketing_site/src/pages/index.astro b/apps/marketing_site/src/pages/index.astro
index 0e17fc2..e0fdb95 100644
--- a/apps/marketing_site/src/pages/index.astro
+++ b/apps/marketing_site/src/pages/index.astro
@@ -32,12 +32,35 @@ const appUrl = 'https://play.google.com/store/apps/details?id=com.suniltrading.a
 const hasVoiceNote = shop.greetingVoiceNoteUrl.length > 0;
 const hasFacePhoto = shop.shopkeeperFaceUrl.length > 0;
 const hasCatalog = shop.curatedPreview.length > 0;
+const heroSku = shop.curatedPreview.find((sku) => sku.thumbnailUrl.length > 0) ?? shop.curatedPreview[0] ?? null;
+const startingPrice = hasCatalog
+  ? Math.min(...shop.curatedPreview.map((sku) => sku.priceInr))
+  : 0;
+const heroProofs = [
+  { value: '50+', label: 'डिज़ाइन' },
+  { value: '2 दिन', label: 'लोकल डिलीवरी' },
+  { value: 'ब्रांड', label: 'वारंटी' },
+  { value: startingPrice > 0 ? `₹${startingPrice.toLocaleString('en-IN')}` : '₹₹', label: 'से शुरू' },
+];
+const servicePromises = [
+  { title: 'घर तक डिलीवरी', desc: 'अयोध्या और आसपास डिलीवरी सहायता' },
+  { title: 'फिटिंग सहायता', desc: 'सेटअप, लॉक और शेल्फ़ समझाकर' },
+  { title: 'ब्रांड वारंटी', desc: 'Godrej और भरोसेमंद मॉडल' },
+  { title: 'WhatsApp भाव', desc: 'फ़ोटो भेजिए, तुरंत सही सलाह' },
+];
+const catalogChips = ['2 Door', '3 Door', 'Mirror', 'Locker', 'Budget', 'Premium'];
+const skuLabels = ['Best pick', 'Premium', 'Mirror', 'Compact', 'Budget', 'Locker'];
+const skuMeta = ['ब्रांड वारंटी', 'डिलीवरी सहायता', 'स्टॉक पूछिए'];
 
 // Build WhatsApp URL per SKU
 function skuWhatsApp(skuName: string): string {
   return `${whatsappBase}?text=${encodeURIComponent(`नमस्ते ${shop.ownerName}, मुझे ${skuName} के बारे में जानना है`)}`;
 }
 
+function skuLabel(index: number): string {
+  return skuLabels[index % skuLabels.length];
+}
+
 // Group SKUs by occasion for tabbed display
 const occasions = [
   { id: 'shaadi', label: 'शादी के लिए', labelEn: 'Wedding' },
@@ -54,9 +77,11 @@ const occasions = [
   <header class="hero">
     <div class="hero-bg-pattern"></div>
     <div class="hero-content">
+      <div class="hero-inner">
+        <div class="hero-copy">
       <!-- Bhaiya's face -->
-      <div class="hero-photo-wrap">
-        {hasFacePhoto ? (
+      {hasFacePhoto && (
+        <div class="hero-photo-wrap">
           <img
             src={shop.shopkeeperFaceUrl}
             alt={shop.ownerName}
@@ -65,19 +90,24 @@ const occasions = [
             height="140"
             loading="eager"
           />
-        ) : (
-          <div class="hero-photo-fallback">
-            <span class="hero-initials">{shop.brandName.charAt(0)}</span>
-          </div>
-        )}
-        <div class="hero-photo-ring"></div>
-      </div>
+          <div class="hero-photo-ring"></div>
+        </div>
+      )}
 
       <h1 class="hero-name">{shop.brandName}</h1>
       <p class="hero-name-en">{shop.brandNameEnglish}</p>
 
       <p class="hero-tagline">{shop.taglineDevanagari}</p>
 
+      <div class="hero-proof-grid" aria-label="Shop highlights">
+        {heroProofs.map((proof) => (
+          <div class="hero-proof">
+            <strong>{proof.value}</strong>
+            <span>{proof.label}</span>
+          </div>
+        ))}
+      </div>
+
       <!-- Trust badges inline -->
       <div class="hero-badges">
         <span class="badge">
@@ -116,9 +146,62 @@ const occasions = [
           दुकान ऐप खोलिए
         </a>
       </div>
+        </div>
+
+        {heroSku && (
+          <div class="hero-showcase" aria-label="Featured almirah">
+            <div class="hero-showcase-card">
+              {heroSku.thumbnailUrl ? (
+                <img
+                  src={heroSku.thumbnailUrl}
+                  alt={heroSku.nameDevanagari}
+                  class="hero-showcase-image"
+                  width="520"
+                  height="390"
+                  loading="eager"
+                  decoding="async"
+                />
+              ) : (
+                <div class="hero-showcase-placeholder">
+                  <svg class="sku-almirah-svg" viewBox="0 0 80 96" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">
+                    <rect x="6" y="4" width="68" height="78" rx="3"/>
+                    <line x1="40" y1="4" x2="40" y2="82"/>
+                    <line x1="6" y1="26" x2="40" y2="26"/>
+                    <line x1="40" y1="26" x2="74" y2="26"/>
+                    <circle cx="33" cy="46" r="3.5"/>
+                    <circle cx="47" cy="46" r="3.5"/>
+                    <line x1="16" y1="82" x2="16" y2="92"/>
+                    <line x1="64" y1="82" x2="64" y2="92"/>
+                  </svg>
+                </div>
+              )}
+              <div class="hero-showcase-body">
+                <span class="hero-showcase-kicker">भैया की पसंद</span>
+                <strong class="hero-showcase-name">{heroSku.nameDevanagari}</strong>
+                <span class="hero-showcase-price">₹{heroSku.priceInr.toLocaleString('en-IN')}</span>
+              </div>
+            </div>
+            <p class="hero-showcase-note">फ़ोटो, दाम और WhatsApp पूछताछ एक ही जगह</p>
+          </div>
+        )}
+      </div>
     </div>
   </header>
 
+  <section class="assurance-strip" aria-label="Shop services">
+    <div class="assurance-inner">
+      {servicePromises.map((promise) => (
+        <div class="assurance-item">
+          <span class="assurance-mark" aria-hidden="true"></span>
+          <div>
+            <strong>{promise.title}</strong>
+            <span>{promise.desc}</span>
+          </div>
+        </div>
+      ))}
+    </div>
+  </section>
+
   <!-- ═══════════════════════════════════════════════════════
        §2 भरोसा (TRUST) — Why this shop, why 23 years
        ═══════════════════════════════════════════════════════ -->
@@ -175,11 +258,24 @@ const occasions = [
       <p class="section-subtitle">Hand-picked by Sunil-bhaiya for every occasion</p>
       <hr class="brass-divider" />
 
+      <div class="catalog-toolbar" aria-label="Catalog filters">
+        <div class="catalog-count">
+          <strong>{shop.curatedPreview.length}</strong>
+          <span>ताज़ा मॉडल चुने गए</span>
+        </div>
+        <div class="catalog-chips">
+          {catalogChips.map((chip) => (
+            <a href="#catalog" class="catalog-chip">{chip}</a>
+          ))}
+        </div>
+      </div>
+
       {hasCatalog ? (
         <div class="catalog-grid">
-          {shop.curatedPreview.map((sku: SkuPreview) => (
+          {shop.curatedPreview.map((sku: SkuPreview, index: number) => (
             <div class="sku-card">
               <div class="sku-photo-wrap">
+                <span class="sku-badge">{skuLabel(index)}</span>
                 {sku.thumbnailUrl ? (
                   <img
                     src={sku.thumbnailUrl}
@@ -207,7 +303,15 @@ const occasions = [
               <div class="sku-body">
                 <h3 class="sku-name">{sku.nameDevanagari}</h3>
                 <p class="sku-name-en">{sku.nameEnglish}</p>
-                <p class="sku-price">₹{sku.priceInr.toLocaleString('en-IN')}</p>
+                <div class="sku-price-row">
+                  <span class="sku-price-label">आज का भाव</span>
+                  <p class="sku-price">₹{sku.priceInr.toLocaleString('en-IN')}</p>
+                </div>
+                <div class="sku-meta">
+                  {skuMeta.map((meta) => (
+                    <span>{meta}</span>
+                  ))}
+                </div>
                 <a
                   href={skuWhatsApp(sku.nameDevanagari)}
                   class="btn btn-whatsapp sku-cta"
@@ -373,10 +477,24 @@ const occasions = [
 
   .hero-content {
     position: relative;
-    max-width: 600px;
+    max-width: 1100px;
     margin: 0 auto;
   }
 
+  .hero-inner {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s8);
+    align-items: center;
+  }
+
+  .hero-copy {
+    width: 100%;
+    max-width: 620px;
+    margin: 0 auto;
+    min-width: 0;
+  }
+
   /* Face photo with brass ring */
   .hero-photo-wrap {
     position: relative;
@@ -420,6 +538,89 @@ const occasions = [
     pointer-events: none;
   }
 
+  .hero-showcase {
+    width: 100%;
+    max-width: min(430px, 100%);
+    margin: 0 auto;
+    color: var(--color-text-primary);
+    min-width: 0;
+  }
+
+  .hero-showcase-card {
+    display: grid;
+    grid-template-columns: minmax(128px, 42%) minmax(0, 1fr);
+    overflow: hidden;
+    border: 1px solid rgba(212, 165, 71, 0.48);
+    border-radius: 12px;
+    background: var(--color-surface);
+    box-shadow: 0 18px 50px rgba(0, 0, 0, 0.22);
+    text-align: left;
+    min-width: 0;
+  }
+
+  .hero-showcase-image,
+  .hero-showcase-placeholder {
+    width: 100%;
+    max-width: 100%;
+    height: 100%;
+    min-height: 164px;
+    background: #EFE4D0;
+    min-width: 0;
+  }
+
+  .hero-showcase-image {
+    display: block;
+    object-fit: cover;
+  }
+
+  .hero-showcase-placeholder {
+    display: flex;
+    align-items: center;
+    justify-content: center;
+    color: var(--color-primary);
+  }
+
+  .hero-showcase-body {
+    display: flex;
+    flex-direction: column;
+    justify-content: center;
+    min-width: 0;
+    max-width: 100%;
+    padding: var(--s4);
+  }
+
+  .hero-showcase-kicker {
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    font-weight: 700;
+    color: var(--color-primary);
+    margin-bottom: var(--s2);
+  }
+
+  .hero-showcase-name {
+    font-family: var(--font-deva-body);
+    font-size: 1rem;
+    line-height: 1.35;
+    color: var(--color-text-primary);
+    margin-bottom: var(--s2);
+    overflow-wrap: anywhere;
+  }
+
+  .hero-showcase-price {
+    font-family: var(--font-mono);
+    font-size: 1.1rem;
+    font-weight: 700;
+    color: var(--color-accent);
+  }
+
+  .hero-showcase-note {
+    font-family: var(--font-deva-body);
+    font-size: 0.86rem;
+    color: rgba(250, 243, 231, 0.72);
+    margin-top: var(--s3);
+    text-align: center;
+  }
+
   .hero-name {
     font-family: var(--font-deva-display);
     font-size: 2.5rem;
@@ -445,6 +646,38 @@ const occasions = [
     line-height: 1.5;
   }
 
+  .hero-proof-grid {
+    display: grid;
+    grid-template-columns: repeat(2, minmax(0, 1fr));
+    gap: var(--s2);
+    margin-bottom: var(--s5);
+  }
+
+  .hero-proof {
+    padding: var(--s3);
+    border: 1px solid rgba(212, 165, 71, 0.22);
+    border-radius: 8px;
+    background: rgba(255, 255, 255, 0.06);
+    text-align: left;
+    min-width: 0;
+  }
+
+  .hero-proof strong {
+    display: block;
+    font-family: var(--font-mono);
+    font-size: 1rem;
+    line-height: 1.2;
+    color: var(--color-accent-glow);
+  }
+
+  .hero-proof span {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    color: rgba(250, 243, 231, 0.74);
+    line-height: 1.35;
+  }
+
   /* Trust badges */
   .hero-badges {
     display: flex;
@@ -513,11 +746,12 @@ const occasions = [
     flex-direction: column;
     gap: var(--s3);
     align-items: center;
+    width: 100%;
   }
 
   .hero-cta {
     width: 100%;
-    max-width: 320px;
+    max-width: min(320px, 100%);
     font-size: 1rem;
   }
 
@@ -536,6 +770,70 @@ const occasions = [
     flex-shrink: 0;
   }
 
+  .assurance-strip {
+    background: #FFF8EA;
+    border-bottom: 1px solid var(--color-divider-solid);
+    padding: var(--s4);
+  }
+
+  .assurance-inner {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s3);
+    width: 100%;
+    max-width: 1100px;
+    margin: 0 auto;
+  }
+
+  .assurance-item {
+    display: grid;
+    grid-template-columns: 34px minmax(0, 1fr);
+    gap: var(--s3);
+    align-items: center;
+    padding: var(--s3);
+    border: 1px solid rgba(107, 52, 16, 0.10);
+    border-radius: 8px;
+    background: rgba(255, 250, 240, 0.82);
+    text-align: left;
+  }
+
+  .assurance-mark {
+    width: 34px;
+    height: 34px;
+    border-radius: 8px;
+    background:
+      linear-gradient(135deg, rgba(184, 134, 11, 0.22), rgba(107, 52, 16, 0.10));
+    position: relative;
+  }
+
+  .assurance-mark::after {
+    content: "";
+    position: absolute;
+    left: 11px;
+    top: 8px;
+    width: 9px;
+    height: 15px;
+    border: solid var(--color-primary);
+    border-width: 0 2px 2px 0;
+    transform: rotate(42deg);
+  }
+
+  .assurance-item strong {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.95rem;
+    color: var(--color-primary);
+    line-height: 1.25;
+  }
+
+  .assurance-item span {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.8rem;
+    color: var(--color-text-muted);
+    line-height: 1.35;
+  }
+
   /* ================================================================
    * §2 TRUST SECTION
    * ================================================================ */
@@ -557,6 +855,7 @@ const occasions = [
     border: 1px solid var(--color-divider-solid);
     box-shadow: var(--shadow-card);
     transition: box-shadow 0.2s;
+    min-width: 0;
   }
 
   .trust-card:hover {
@@ -593,6 +892,7 @@ const occasions = [
     font-size: 0.9rem;
     color: var(--color-text-secondary);
     line-height: 1.5;
+    overflow-wrap: anywhere;
   }
 
   /* ================================================================
@@ -602,6 +902,61 @@ const occasions = [
     text-align: center;
   }
 
+  .catalog-toolbar {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s4);
+    align-items: center;
+    margin-bottom: var(--s6);
+    text-align: left;
+  }
+
+  .catalog-count {
+    display: inline-flex;
+    align-items: baseline;
+    gap: var(--s2);
+    color: var(--color-text-secondary);
+    font-family: var(--font-deva-body);
+  }
+
+  .catalog-count strong {
+    font-family: var(--font-mono);
+    font-size: 1.4rem;
+    color: var(--color-primary);
+  }
+
+  .catalog-count span {
+    font-size: 0.92rem;
+  }
+
+  .catalog-chips {
+    display: flex;
+    gap: var(--s2);
+    overflow-x: auto;
+    padding-bottom: var(--s1);
+    scrollbar-width: none;
+  }
+
+  .catalog-chips::-webkit-scrollbar {
+    display: none;
+  }
+
+  .catalog-chip {
+    flex: 0 0 auto;
+    min-height: 36px;
+    display: inline-flex;
+    align-items: center;
+    justify-content: center;
+    padding: var(--s2) var(--s4);
+    border: 1px solid var(--color-divider-solid);
+    border-radius: 999px;
+    background: var(--color-surface);
+    color: var(--color-text-secondary);
+    font-family: var(--font-en-body);
+    font-size: 0.9rem;
+    box-shadow: 0 1px 4px rgba(74, 35, 8, 0.06);
+  }
+
   .catalog-grid {
     display: grid;
     grid-template-columns: 1fr;
@@ -619,6 +974,7 @@ const occasions = [
     transition: box-shadow 0.25s, transform 0.25s;
     display: flex;
     flex-direction: column;
+    min-width: 0;
   }
 
   .sku-card:hover {
@@ -631,6 +987,21 @@ const occasions = [
     overflow: hidden;
   }
 
+  .sku-badge {
+    position: absolute;
+    z-index: 1;
+    left: var(--s3);
+    top: var(--s3);
+    padding: 4px 10px;
+    border-radius: 999px;
+    background: rgba(31, 22, 17, 0.78);
+    color: #fff;
+    font-family: var(--font-en-body);
+    font-size: 0.78rem;
+    line-height: 1;
+    backdrop-filter: blur(4px);
+  }
+
   .sku-photo {
     width: 100%;
     aspect-ratio: 4/3;
@@ -665,6 +1036,7 @@ const occasions = [
     flex: 1;
     display: flex;
     flex-direction: column;
+    min-width: 0;
   }
 
   .sku-name {
@@ -673,6 +1045,7 @@ const occasions = [
     font-weight: 700;
     color: var(--color-text-primary);
     margin-bottom: var(--s1);
+    overflow-wrap: anywhere;
   }
 
   .sku-name-en {
@@ -680,19 +1053,55 @@ const occasions = [
     font-size: 0.85rem;
     color: var(--color-text-muted);
     margin-bottom: var(--s2);
+    overflow-wrap: anywhere;
   }
 
   .sku-price {
     font-family: var(--font-mono);
-    font-size: 1.15rem;
+    font-size: 1.25rem;
     font-weight: 600;
     color: var(--color-accent);
+    margin-bottom: 0;
+  }
+
+  .sku-price-row {
+    display: flex;
+    align-items: baseline;
+    justify-content: space-between;
+    gap: var(--s2);
     margin-bottom: var(--s3);
   }
 
+  .sku-price-label {
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    color: var(--color-text-muted);
+  }
+
+  .sku-meta {
+    display: flex;
+    flex-wrap: wrap;
+    gap: var(--s2);
+    margin-bottom: var(--s4);
+  }
+
+  .sku-meta span {
+    display: inline-flex;
+    align-items: center;
+    min-height: 26px;
+    padding: 2px 8px;
+    border-radius: 6px;
+    background: rgba(184, 134, 11, 0.10);
+    color: var(--color-text-secondary);
+    font-family: var(--font-deva-body);
+    font-size: 0.76rem;
+    line-height: 1.2;
+  }
+
   .sku-cta {
     margin-top: auto;
     width: 100%;
+    align-self: stretch;
     font-size: 0.9rem;
     min-height: 44px;
     border-radius: 8px;
@@ -939,21 +1348,71 @@ const occasions = [
   @media (min-width: 768px) {
     .hero {
       padding: var(--s16) var(--s8) var(--s12);
+      text-align: left;
+    }
+
+    .hero-inner {
+      grid-template-columns: minmax(0, 0.95fr) minmax(320px, 0.72fr);
+      gap: var(--s12);
+    }
+
+    .hero-copy {
+      margin: 0;
     }
 
     .hero-name {
       font-size: 3.25rem;
     }
 
+    .hero-badges {
+      justify-content: flex-start;
+    }
+
+    .hero-proof-grid {
+      grid-template-columns: repeat(4, minmax(0, 1fr));
+    }
+
     .hero-ctas {
       flex-direction: row;
-      justify-content: center;
+      justify-content: flex-start;
+    }
+
+    .hero-showcase {
+      max-width: 420px;
+      margin: 0;
+    }
+
+    .hero-showcase-card {
+      grid-template-columns: 1fr;
+    }
+
+    .hero-showcase-image,
+    .hero-showcase-placeholder {
+      height: 310px;
+      min-height: 310px;
+    }
+
+    .hero-showcase-note {
+      text-align: left;
+    }
+
+    .assurance-inner {
+      grid-template-columns: repeat(4, minmax(0, 1fr));
     }
 
     .trust-grid {
       grid-template-columns: repeat(3, 1fr);
     }
 
+    .catalog-toolbar {
+      grid-template-columns: auto minmax(0, 1fr);
+      text-align: left;
+    }
+
+    .catalog-chips {
+      justify-content: flex-end;
+    }
+
     .catalog-grid {
       grid-template-columns: repeat(2, 1fr);
     }
diff --git a/apps/shopkeeper_app/android/app/build.gradle.kts b/apps/shopkeeper_app/android/app/build.gradle.kts
index 384da25..6e5c071 100644
--- a/apps/shopkeeper_app/android/app/build.gradle.kts
+++ b/apps/shopkeeper_app/android/app/build.gradle.kts
@@ -11,7 +11,7 @@ plugins {
 android {
     namespace = "com.yugmalabs.shopkeeper_app"
     compileSdk = flutter.compileSdkVersion
-    ndkVersion = flutter.ndkVersion
+    ndkVersion = "28.2.13676358"
 
     compileOptions {
         sourceCompatibility = JavaVersion.VERSION_11
diff --git a/apps/shopkeeper_app/android/app/google-services.json b/apps/shopkeeper_app/android/app/google-services.json
index 0701a4a..1df0d6e 100644
--- a/apps/shopkeeper_app/android/app/google-services.json
+++ b/apps/shopkeeper_app/android/app/google-services.json
@@ -5,6 +5,42 @@
     "storage_bucket": "yugma-dukaan-dev.firebasestorage.app"
   },
   "client": [
+    {
+      "client_info": {
+        "mobilesdk_app_id": "1:934939527575:android:d078974109f3774198dcd2",
+        "android_client_info": {
+          "package_name": "com.suniltrading.app"
+        }
+      },
+      "oauth_client": [
+        {
+          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+          "client_type": 3
+        }
+      ],
+      "api_key": [
+        {
+          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
+        }
+      ],
+      "services": {
+        "appinvite_service": {
+          "other_platform_oauth_client": [
+            {
+              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+              "client_type": 3
+            },
+            {
+              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
+              "client_type": 2,
+              "ios_info": {
+                "bundle_id": "com.yugmalabs.shopkeeperApp"
+              }
+            }
+          ]
+        }
+      }
+    },
     {
       "client_info": {
         "mobilesdk_app_id": "1:934939527575:android:f6700e7b887be9c298dcd2",
@@ -12,7 +48,28 @@
           "package_name": "com.yugmalabs.customer_app"
         }
       },
-      "oauth_client": [],
+      "oauth_client": [
+        {
+          "client_id": "934939527575-obm208fd3ti72p9v5klgtj7opniskkv5.apps.googleusercontent.com",
+          "client_type": 1,
+          "android_info": {
+            "package_name": "com.yugmalabs.customer_app",
+            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
+          }
+        },
+        {
+          "client_id": "934939527575-v6rtmp8vrmg71lh9tp1q9vcneapfvvch.apps.googleusercontent.com",
+          "client_type": 1,
+          "android_info": {
+            "package_name": "com.yugmalabs.customer_app",
+            "certificate_hash": "ca357730b28fa16deab11eec676e1ad19600d1e4"
+          }
+        },
+        {
+          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+          "client_type": 3
+        }
+      ],
       "api_key": [
         {
           "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
@@ -20,7 +77,19 @@
       ],
       "services": {
         "appinvite_service": {
-          "other_platform_oauth_client": []
+          "other_platform_oauth_client": [
+            {
+              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+              "client_type": 3
+            },
+            {
+              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
+              "client_type": 2,
+              "ios_info": {
+                "bundle_id": "com.yugmalabs.shopkeeperApp"
+              }
+            }
+          ]
         }
       }
     },
@@ -31,7 +100,20 @@
           "package_name": "com.yugmalabs.shopkeeper_app"
         }
       },
-      "oauth_client": [],
+      "oauth_client": [
+        {
+          "client_id": "934939527575-mlq36chrhfid7qunqs60ug2dqmi2n6js.apps.googleusercontent.com",
+          "client_type": 1,
+          "android_info": {
+            "package_name": "com.yugmalabs.shopkeeper_app",
+            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
+          }
+        },
+        {
+          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+          "client_type": 3
+        }
+      ],
       "api_key": [
         {
           "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
@@ -39,7 +121,19 @@
       ],
       "services": {
         "appinvite_service": {
-          "other_platform_oauth_client": []
+          "other_platform_oauth_client": [
+            {
+              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+              "client_type": 3
+            },
+            {
+              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
+              "client_type": 2,
+              "ios_info": {
+                "bundle_id": "com.yugmalabs.shopkeeperApp"
+              }
+            }
+          ]
         }
       }
     }
diff --git a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
index 9ab6e3a..9c31ef1 100644
--- a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
+++ b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
@@ -35,6 +35,15 @@ String _occasionLabel(String key, AppStrings strings) => switch (key) {
       _ => key,
     };
 
+String _occasionTitleEnglish(String key) => switch (key) {
+      'shaadi' => 'For weddings',
+      'naya_ghar' => 'For new homes',
+      'beti_ka_ghar' => "For daughter's new home",
+      'replacement' => 'To replace the old one',
+      'budget' => 'Budget-friendly picks',
+      _ => key,
+    };
+
 /// Provider for all shortlists in the shop.
 final shortlistsProvider =
     StreamProvider.autoDispose<Map<String, List<String>>>((ref) {
@@ -49,9 +58,10 @@ final shortlistsProvider =
       .map((snap) {
     final result = <String, List<String>>{};
     for (final doc in snap.docs) {
-      final skuIds = List<String>.from(
-        doc.data()['skuIds'] as List? ?? <String>[],
-      );
+      final data = doc.data();
+      final rawSkuIds =
+          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
+      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
       result[doc.id] = skuIds;
     }
     return result;
@@ -127,6 +137,7 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
         bottom: TabBar(
@@ -176,26 +187,28 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           }).toList(),
         ),
       ),
-      body: shortlistsAsync.when(
-        loading: () => Center(
-          child: CircularProgressIndicator(color: YugmaColors.primary),
+      body: SafeArea(
+        child: shortlistsAsync.when(
+          loading: () => Center(
+            child: CircularProgressIndicator(color: YugmaColors.primary),
+          ),
+          error: (err, _) => Center(child: Text(err.toString())),
+          data: (shortlists) {
+            final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
+            return TabBarView(
+              controller: _tabController,
+              children: _occasionKeys.map((occasionTag) {
+                final skuIds = shortlists[occasionTag] ?? <String>[];
+                return _OccasionTab(
+                  occasionTag: occasionTag,
+                  skuIds: skuIds,
+                  allInventory: inventory,
+                  strings: strings,
+                );
+              }).toList(),
+            );
+          },
         ),
-        error: (err, _) => Center(child: Text(err.toString())),
-        data: (shortlists) {
-          final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
-          return TabBarView(
-            controller: _tabController,
-            children: _occasionKeys.map((occasionTag) {
-              final skuIds = shortlists[occasionTag] ?? <String>[];
-              return _OccasionTab(
-                occasionTag: occasionTag,
-                skuIds: skuIds,
-                allInventory: inventory,
-                strings: strings,
-              );
-            }).toList(),
-          );
-        },
       ),
     );
   }
@@ -244,7 +257,7 @@ class _OccasionTab extends ConsumerWidget {
                     if (newIndex > oldIndex) newIndex--;
                     final item = updated.removeAt(oldIndex);
                     updated.insert(newIndex, item);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   itemBuilder: (ctx, i) {
                     final sku = allInventory
@@ -263,7 +276,7 @@ class _OccasionTab extends ConsumerWidget {
                       // AC #5: long-press or swipe to remove
                       onDismissed: (_) {
                         final updated = List<String>.from(skuIds)..removeAt(i);
-                        _saveOrder(ref, updated);
+                        _saveOrder(context, ref, updated);
                       },
                       child: Container(
                         margin: const EdgeInsets.only(bottom: YugmaSpacing.s1),
@@ -275,29 +288,61 @@ class _OccasionTab extends ConsumerWidget {
                         ),
                         child: Row(
                           children: [
-                            // AC #6: drag handle
-                            Icon(Icons.drag_handle,
-                                color: YugmaColors.textMuted, size: 20),
+                            _SkuPhoto(sku: sku),
                             const SizedBox(width: YugmaSpacing.s2),
                             Expanded(
-                              child: Text(
-                                sku?.nameDevanagari ?? skuIds[i],
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.devaBody,
-                                  fontSize: YugmaTypeScale.body,
-                                  color: YugmaColors.textPrimary,
-                                ),
+                              child: Column(
+                                crossAxisAlignment: CrossAxisAlignment.start,
+                                children: [
+                                  Text(
+                                    sku?.nameDevanagari ?? skuIds[i],
+                                    maxLines: 2,
+                                    overflow: TextOverflow.ellipsis,
+                                    style: TextStyle(
+                                      fontFamily: YugmaFonts.devaBody,
+                                      fontSize: YugmaTypeScale.body,
+                                      color: YugmaColors.textPrimary,
+                                      fontWeight: FontWeight.w600,
+                                    ),
+                                  ),
+                                  if (sku?.name.isNotEmpty == true &&
+                                      sku!.name != sku.nameDevanagari)
+                                    Padding(
+                                      padding: const EdgeInsets.only(top: 2),
+                                      child: Text(
+                                        sku.name,
+                                        maxLines: 1,
+                                        overflow: TextOverflow.ellipsis,
+                                        style: TextStyle(
+                                          fontFamily: YugmaFonts.enBody,
+                                          fontSize: YugmaTypeScale.caption,
+                                          color: YugmaColors.textMuted,
+                                        ),
+                                      ),
+                                    ),
+                                ],
                               ),
                             ),
+                            const SizedBox(width: YugmaSpacing.s2),
                             if (sku != null)
-                              Text(
-                                '₹${sku.basePrice}',
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.mono,
-                                  fontSize: YugmaTypeScale.caption,
-                                  color: YugmaColors.textSecondary,
+                              SizedBox(
+                                width: 76,
+                                child: Text(
+                                  '₹${formatInr(sku.basePrice)}',
+                                  maxLines: 1,
+                                  overflow: TextOverflow.ellipsis,
+                                  textAlign: TextAlign.end,
+                                  style: TextStyle(
+                                    fontFamily: YugmaFonts.mono,
+                                    fontSize: YugmaTypeScale.caption,
+                                    color: YugmaColors.textSecondary,
+                                  ),
                                 ),
                               ),
+                            const SizedBox(width: YugmaSpacing.s1),
+                            // AC #6: drag handle
+                            Icon(Icons.drag_handle,
+                                color: YugmaColors.textMuted, size: 20),
                           ],
                         ),
                       ),
@@ -308,7 +353,7 @@ class _OccasionTab extends ConsumerWidget {
         // AC #4: "Add from inventory" horizontal scroll
         if (available.isNotEmpty)
           Container(
-            height: 80,
+            height: 138,
             decoration: BoxDecoration(
               color: YugmaColors.surface,
               border: Border(
@@ -326,38 +371,47 @@ class _OccasionTab extends ConsumerWidget {
                 return InkWell(
                   onTap: () {
                     final updated = List<String>.from(skuIds)..add(sku.skuId);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   borderRadius: BorderRadius.circular(YugmaRadius.md),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s2),
-                    decoration: BoxDecoration(
-                      border: Border.all(color: YugmaColors.divider),
-                      borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    ),
-                    child: Column(
-                      mainAxisAlignment: MainAxisAlignment.center,
-                      children: [
-                        Text(
-                          sku.nameDevanagari,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                  child: SizedBox(
+                    width: 132,
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s2),
+                      decoration: BoxDecoration(
+                        border: Border.all(color: YugmaColors.divider),
+                        borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      ),
+                      child: Column(
+                        mainAxisAlignment: MainAxisAlignment.center,
+                        crossAxisAlignment: CrossAxisAlignment.stretch,
+                        children: [
+                          Center(child: _SkuPhoto(sku: sku)),
+                          const SizedBox(height: YugmaSpacing.s1),
+                          Text(
+                            sku.nameDevanagari,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                              fontWeight: FontWeight.w600,
+                            ),
+                            maxLines: 1,
+                            overflow: TextOverflow.ellipsis,
                           ),
-                          maxLines: 1,
-                          overflow: TextOverflow.ellipsis,
-                        ),
-                        Text(
-                          strings.curationAddButton,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: 10,
-                            color: YugmaColors.primary,
-                            fontWeight: FontWeight.w600,
+                          Text(
+                            strings.curationAddButton,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: 10,
+                              color: YugmaColors.primary,
+                              fontWeight: FontWeight.w600,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
                 );
@@ -369,17 +423,95 @@ class _OccasionTab extends ConsumerWidget {
   }
 
   /// AC #7: auto-save on every change.
-  void _saveOrder(WidgetRef ref, List<String> updatedSkuIds) {
+  Future<void> _saveOrder(
+    BuildContext context,
+    WidgetRef ref,
+    List<String> updatedSkuIds,
+  ) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    FirebaseFirestore.instance
+    final docRef = FirebaseFirestore.instance
         .collection('shops')
         .doc(shopId)
         .collection('curatedShortlists')
-        .doc(occasionTag)
-        .set(<String, dynamic>{
-      'occasionTag': occasionTag,
-      'skuIds': updatedSkuIds,
-      'updatedAt': FieldValue.serverTimestamp(),
-    }, SetOptions(merge: true));
+        .doc(occasionTag);
+
+    try {
+      final existing = await docRef.get();
+      final payload = <String, dynamic>{
+        'shortlistId': occasionTag,
+        'shopId': shopId,
+        'occasionTag': occasionTag,
+        'occasion': occasionTag,
+        'titleDevanagari': _occasionLabel(occasionTag, strings),
+        'titleEnglish': _occasionTitleEnglish(occasionTag),
+        'skuIdsInOrder': updatedSkuIds,
+        'isActive': true,
+        'updatedAt': FieldValue.serverTimestamp(),
+      };
+      if (!existing.exists) {
+        payload['createdAt'] = FieldValue.serverTimestamp();
+      }
+
+      await docRef.set(payload, SetOptions(merge: true));
+    } catch (e) {
+      if (context.mounted) {
+        ScaffoldMessenger.of(context).showSnackBar(
+          SnackBar(content: Text(e.toString())),
+        );
+      }
+    }
+  }
+}
+
+class _SkuPhoto extends StatelessWidget {
+  const _SkuPhoto({required this.sku});
+
+  final InventorySku? sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl = sku != null && sku!.fallbackPhotoUrls.isNotEmpty
+        ? sku!.fallbackPhotoUrls.first
+        : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.sm),
+      child: Container(
+        width: 48,
+        height: 58,
+        decoration: BoxDecoration(
+          color: YugmaColors.background,
+          border: Border.all(color: YugmaColors.divider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                Icons.inventory_2_outlined,
+                color: YugmaColors.textMuted,
+                size: 22,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: YugmaColors.textMuted,
+                  size: 22,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 16,
+                      height: 16,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: YugmaColors.primary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
   }
 }
diff --git a/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart b/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
index 2f8749d..f7b5033 100644
--- a/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
+++ b/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
@@ -88,6 +88,7 @@ class AnalyticsDashboardScreen extends ConsumerWidget {
           strings.opsDashboardTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
index cb99195..5d0b4af 100644
--- a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
+++ b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
@@ -65,8 +65,8 @@ final _openUdhaarCountProvider = StreamProvider<int>((ref) {
   return FirebaseFirestore.instance
       .collection('shops')
       .doc(shopId)
-      .collection('udhaar')
-      .where('status', isEqualTo: 'unpaid')
+      .collection('udhaarLedger')
+      .where('runningBalance', isGreaterThan: 0)
       .snapshots()
       .map((snap) => snap.docs.length);
 });
@@ -91,6 +91,7 @@ class HomeDashboard extends ConsumerWidget {
           strings.opsDashboardTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
         actions: [
diff --git a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
index cdac959..01e914f 100644
--- a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
@@ -117,6 +117,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
index 9a275b3..b19a2a5 100644
--- a/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
@@ -68,7 +68,7 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
     _loaded = true;
     _basePriceController.text = sku.basePrice.toString();
     _floorPriceController.text = sku.negotiableDownTo.toString();
-    _stockCountController.text = (sku.stockCount ?? 0).toString();
+    _stockCountController.text = sku.stockCount?.toString() ?? '';
     _descriptionController.text = sku.description;
     _inStock = sku.inStock;
   }
@@ -87,28 +87,31 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: _skuStream,
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-          final raw = snapshot.data!.data()!;
-          final sku = InventorySku.fromJson(<String, dynamic>{
-            ...raw,
-            'skuId': widget.skuId,
-            'createdAt': _normalizeTimestamp(raw['createdAt']),
-            'updatedAt': _normalizeTimestamp(raw['updatedAt']),
-          });
-          _populateFromSku(sku);
-
-          return _buildForm(context, sku, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: _skuStream,
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+            final raw = snapshot.data!.data()!;
+            final sku = InventorySku.fromJson(<String, dynamic>{
+              ...raw,
+              'skuId': widget.skuId,
+              'createdAt': _normalizeTimestamp(raw['createdAt']),
+              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
+            });
+            _populateFromSku(sku);
+
+            return _buildForm(context, sku, strings);
+          },
+        ),
       ),
     );
   }
@@ -132,12 +135,23 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
           const SizedBox(height: YugmaSpacing.s1),
           Text(
             sku.name,
+            maxLines: 2,
+            overflow: TextOverflow.ellipsis,
             style: TextStyle(
               fontFamily: YugmaFonts.enBody,
               fontSize: YugmaTypeScale.caption,
               color: YugmaColors.textSecondary,
             ),
           ),
+          const SizedBox(height: YugmaSpacing.s4),
+
+          _SkuPhotoPanel(
+            sku: sku,
+            onCapture: () => context.push(
+              '/golden-hour/${sku.skuId}?name=${Uri.encodeComponent(sku.nameDevanagari)}',
+            ),
+            strings: strings,
+          ),
           const SizedBox(height: YugmaSpacing.s6),
 
           // Base price
@@ -476,6 +490,73 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
   }
 }
 
+/// Product image preview so the operator can verify the exact SKU being edited.
+class _SkuPhotoPanel extends StatelessWidget {
+  const _SkuPhotoPanel({
+    required this.sku,
+    required this.onCapture,
+    required this.strings,
+  });
+
+  final InventorySku sku;
+  final VoidCallback onCapture;
+  final AppStrings strings;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl =
+        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
+
+    return Column(
+      crossAxisAlignment: CrossAxisAlignment.stretch,
+      children: [
+        ClipRRect(
+          borderRadius: BorderRadius.circular(YugmaRadius.md),
+          child: Container(
+            height: 220,
+            color: YugmaColors.surface,
+            child: imageUrl == null
+                ? Icon(
+                    sku.hasGoldenHourPhoto
+                        ? Icons.photo_camera_outlined
+                        : Icons.inventory_2_outlined,
+                    color: YugmaColors.textMuted,
+                    size: 48,
+                  )
+                : Image.network(
+                    imageUrl,
+                    fit: BoxFit.cover,
+                    errorBuilder: (_, __, ___) => Icon(
+                      Icons.inventory_2_outlined,
+                      color: YugmaColors.textMuted,
+                      size: 48,
+                    ),
+                  ),
+          ),
+        ),
+        const SizedBox(height: YugmaSpacing.s2),
+        OutlinedButton.icon(
+          onPressed: onCapture,
+          icon: const Icon(Icons.camera_alt_outlined),
+          label: Text(strings.skuGoldenHourPhotoButton),
+          style: OutlinedButton.styleFrom(
+            foregroundColor: YugmaColors.accent,
+            side: BorderSide(color: YugmaColors.accent),
+            textStyle: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.body,
+              fontWeight: FontWeight.w600,
+            ),
+            shape: RoundedRectangleBorder(
+              borderRadius: BorderRadius.circular(YugmaRadius.md),
+            ),
+          ),
+        ),
+      ],
+    );
+  }
+}
+
 /// Small stock +/- button.
 class _StockButton extends StatelessWidget {
   const _StockButton({required this.icon, required this.onTap});
diff --git a/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart b/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
index 004a326..dceb925 100644
--- a/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
@@ -59,6 +59,7 @@ class _GoldenHourCaptureScreenState
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart b/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
index e9cc5b1..bf7402b 100644
--- a/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
@@ -89,6 +89,7 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
@@ -235,6 +236,61 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
   }
 }
 
+/// Visual product cue for fast stock recognition in the ops list.
+class _SkuThumbnail extends StatelessWidget {
+  const _SkuThumbnail({required this.sku});
+
+  final InventorySku sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl =
+        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.md),
+      child: Container(
+        width: 66,
+        height: 84,
+        decoration: BoxDecoration(
+          color: YugmaColors.surface,
+          border: Border.all(color: YugmaColors.divider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                sku.hasGoldenHourPhoto
+                    ? Icons.photo_camera_outlined
+                    : Icons.inventory_2_outlined,
+                color: YugmaColors.textMuted,
+                size: 28,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: YugmaColors.textMuted,
+                  size: 28,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 18,
+                      height: 18,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: YugmaColors.primary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
+  }
+}
+
 /// Single SKU list tile — shows name, category, price, stock status.
 class _SkuListTile extends StatelessWidget {
   const _SkuListTile({required this.sku});
@@ -251,6 +307,8 @@ class _SkuListTile extends StatelessWidget {
       child: Row(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
+          _SkuThumbnail(sku: sku),
+          const SizedBox(width: YugmaSpacing.s3),
           // SKU info
           Expanded(
             child: Column(
@@ -259,6 +317,8 @@ class _SkuListTile extends StatelessWidget {
                 // Devanagari name
                 Text(
                   sku.nameDevanagari,
+                  maxLines: 2,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
                     fontFamily: YugmaFonts.devaBody,
                     fontSize: YugmaTypeScale.bodyLarge,
@@ -271,6 +331,8 @@ class _SkuListTile extends StatelessWidget {
                     padding: const EdgeInsets.only(top: YugmaSpacing.s1),
                     child: Text(
                       sku.name,
+                      maxLines: 2,
+                      overflow: TextOverflow.ellipsis,
                       style: TextStyle(
                         fontFamily: YugmaFonts.enBody,
                         fontSize: YugmaTypeScale.bodySmall,
@@ -282,6 +344,8 @@ class _SkuListTile extends StatelessWidget {
                 // Category + material
                 Text(
                   '${_categoryLabel(sku.category)} · ${_materialLabel(sku.material)}',
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
                     fontFamily: YugmaFonts.enBody,
                     fontSize: YugmaTypeScale.caption,
@@ -291,43 +355,51 @@ class _SkuListTile extends StatelessWidget {
               ],
             ),
           ),
+          const SizedBox(width: YugmaSpacing.s2),
           // Price + stock badge
-          Column(
-            crossAxisAlignment: CrossAxisAlignment.end,
-            children: [
-              Text(
-                '\u20b9${formatInr(sku.basePrice)}',
-                style: TextStyle(
-                  fontFamily: YugmaFonts.mono,
-                  fontSize: YugmaTypeScale.bodyLarge,
-                  color: YugmaColors.primary,
-                  fontWeight: FontWeight.w600,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s1),
-              Container(
-                padding: const EdgeInsets.symmetric(
-                  horizontal: YugmaSpacing.s2,
-                  vertical: YugmaSpacing.s1,
-                ),
-                decoration: BoxDecoration(
-                  color: sku.inStock
-                      ? YugmaColors.success.withValues(alpha: 0.12)
-                      : YugmaColors.error.withValues(alpha: 0.12),
-                  borderRadius: BorderRadius.circular(YugmaRadius.sm),
-                ),
-                child: Text(
-                  sku.inStock ? 'स्टॉक में' : 'खत्म',
+          SizedBox(
+            width: 76,
+            child: Column(
+              crossAxisAlignment: CrossAxisAlignment.end,
+              children: [
+                Text(
+                  '\u20b9${formatInr(sku.basePrice)}',
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
-                    fontFamily: YugmaFonts.enBody,
-                    fontSize: YugmaTypeScale.label,
-                    color:
-                        sku.inStock ? YugmaColors.success : YugmaColors.error,
+                    fontFamily: YugmaFonts.mono,
+                    fontSize: YugmaTypeScale.bodyLarge,
+                    color: YugmaColors.primary,
                     fontWeight: FontWeight.w600,
                   ),
                 ),
-              ),
-            ],
+                const SizedBox(height: YugmaSpacing.s1),
+                Container(
+                  padding: const EdgeInsets.symmetric(
+                    horizontal: YugmaSpacing.s2,
+                    vertical: YugmaSpacing.s1,
+                  ),
+                  decoration: BoxDecoration(
+                    color: sku.inStock
+                        ? YugmaColors.success.withValues(alpha: 0.12)
+                        : YugmaColors.error.withValues(alpha: 0.12),
+                    borderRadius: BorderRadius.circular(YugmaRadius.sm),
+                  ),
+                  child: Text(
+                    sku.inStock ? 'स्टॉक में' : 'खत्म',
+                    maxLines: 1,
+                    overflow: TextOverflow.ellipsis,
+                    style: TextStyle(
+                      fontFamily: YugmaFonts.enBody,
+                      fontSize: YugmaTypeScale.label,
+                      color:
+                          sku.inStock ? YugmaColors.success : YugmaColors.error,
+                      fontWeight: FontWeight.w600,
+                    ),
+                  ),
+                ),
+              ],
+            ),
           ),
         ],
       ),
diff --git a/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart b/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
index ae9ecef..b13c47e 100644
--- a/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
+++ b/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
@@ -63,6 +63,7 @@ class _ActiveProjectsScreenState extends ConsumerState<ActiveProjectsScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
index 29bccc9..602b5cb 100644
--- a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
+++ b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
@@ -72,173 +72,179 @@ class _PresenceToggleScreenState extends ConsumerState<PresenceToggleScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: Padding(
-        padding: const EdgeInsets.all(YugmaSpacing.s4),
-        child: Column(
-          crossAxisAlignment: CrossAxisAlignment.start,
-          children: [
-            // Status options
-            ...PresenceStatus.values.map((status) {
-              final isSelected = _selected == status;
-              return Padding(
-                padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
-                child: InkWell(
-                  onTap: () => setState(() => _selected = status),
-                  borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s4),
-                    decoration: BoxDecoration(
-                      color: isSelected
-                          ? YugmaColors.primary.withValues(alpha: 0.08)
-                          : YugmaColors.surface,
-                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                      border: Border.all(
+      body: SafeArea(
+        child: Padding(
+          padding: const EdgeInsets.all(YugmaSpacing.s4),
+          child: Column(
+            crossAxisAlignment: CrossAxisAlignment.start,
+            children: [
+              // Status options
+              ...PresenceStatus.values.map((status) {
+                final isSelected = _selected == status;
+                return Padding(
+                  padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
+                  child: InkWell(
+                    onTap: () => setState(() => _selected = status),
+                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s4),
+                      decoration: BoxDecoration(
                         color: isSelected
-                            ? YugmaColors.primary
-                            : YugmaColors.divider,
-                        width: isSelected ? 2 : 1,
+                            ? YugmaColors.primary.withValues(alpha: 0.08)
+                            : YugmaColors.surface,
+                        borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                        border: Border.all(
+                          color: isSelected
+                              ? YugmaColors.primary
+                              : YugmaColors.divider,
+                          width: isSelected ? 2 : 1,
+                        ),
                       ),
-                    ),
-                    child: Row(
-                      children: [
-                        Icon(status.icon, color: YugmaColors.primary, size: 24),
-                        const SizedBox(width: YugmaSpacing.s3),
-                        Text(
-                          status.label(strings),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.body,
-                            fontWeight:
-                                isSelected ? FontWeight.w700 : FontWeight.w500,
-                            color: YugmaColors.textPrimary,
+                      child: Row(
+                        children: [
+                          Icon(status.icon,
+                              color: YugmaColors.primary, size: 24),
+                          const SizedBox(width: YugmaSpacing.s3),
+                          Text(
+                            status.label(strings),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.body,
+                              fontWeight: isSelected
+                                  ? FontWeight.w700
+                                  : FontWeight.w500,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
-                ),
-              );
-            }),
+                );
+              }),
 
-            // Return time (for away/atEvent)
-            if (_selected != PresenceStatus.available) ...[
-              const SizedBox(height: YugmaSpacing.s2),
-              TextField(
-                controller: _returnTimeController,
-                decoration: InputDecoration(
-                  labelText: strings.presenceReturnTimePrompt,
-                  labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
-                  hintText: strings.presenceReturnTimeDefault,
-                  border: OutlineInputBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Return time (for away/atEvent)
+              if (_selected != PresenceStatus.available) ...[
+                const SizedBox(height: YugmaSpacing.s2),
+                TextField(
+                  controller: _returnTimeController,
+                  decoration: InputDecoration(
+                    labelText: strings.presenceReturnTimePrompt,
+                    labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
+                    hintText: strings.presenceReturnTimeDefault,
+                    border: OutlineInputBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
+                  ),
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
                   ),
                 ),
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                ),
-              ),
-            ],
+              ],
 
-            // B-10: absence voice note (away / atEvent only)
-            if (_selected == PresenceStatus.away ||
-                _selected == PresenceStatus.atEvent) ...[
-              const SizedBox(height: YugmaSpacing.s3),
-              Text(
-                strings.presenceVoicePrompt,
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                  fontWeight: FontWeight.w600,
-                  color: YugmaColors.textPrimary,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s2),
-              if (_absenceVoiceNoteBytes != null)
-                Container(
-                  padding: const EdgeInsets.all(YugmaSpacing.s3),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.primary.withValues(alpha: 0.08),
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    border: Border.all(color: YugmaColors.primary),
+              // B-10: absence voice note (away / atEvent only)
+              if (_selected == PresenceStatus.away ||
+                  _selected == PresenceStatus.atEvent) ...[
+                const SizedBox(height: YugmaSpacing.s3),
+                Text(
+                  strings.presenceVoicePrompt,
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
+                    fontWeight: FontWeight.w600,
+                    color: YugmaColors.textPrimary,
                   ),
-                  child: Row(
-                    children: [
-                      Icon(Icons.check_circle,
-                          color: YugmaColors.primary, size: 20),
-                      const SizedBox(width: YugmaSpacing.s2),
-                      Expanded(
-                        child: Text(
-                          strings
-                              .presenceVoiceRecorded(_absenceVoiceNoteDuration),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                ),
+                const SizedBox(height: YugmaSpacing.s2),
+                if (_absenceVoiceNoteBytes != null)
+                  Container(
+                    padding: const EdgeInsets.all(YugmaSpacing.s3),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.primary.withValues(alpha: 0.08),
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      border: Border.all(color: YugmaColors.primary),
+                    ),
+                    child: Row(
+                      children: [
+                        Icon(Icons.check_circle,
+                            color: YugmaColors.primary, size: 20),
+                        const SizedBox(width: YugmaSpacing.s2),
+                        Expanded(
+                          child: Text(
+                            strings.presenceVoiceRecorded(
+                                _absenceVoiceNoteDuration),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
                         ),
-                      ),
-                      IconButton(
-                        onPressed: () => setState(() {
-                          _absenceVoiceNoteBytes = null;
-                          _absenceVoiceNoteDuration = 0;
-                        }),
-                        icon: Icon(Icons.close,
-                            color: YugmaColors.textMuted, size: 20),
-                        tooltip: strings.presenceRemoveVoice,
-                      ),
-                    ],
+                        IconButton(
+                          onPressed: () => setState(() {
+                            _absenceVoiceNoteBytes = null;
+                            _absenceVoiceNoteDuration = 0;
+                          }),
+                          icon: Icon(Icons.close,
+                              color: YugmaColors.textMuted, size: 20),
+                          tooltip: strings.presenceRemoveVoice,
+                        ),
+                      ],
+                    ),
+                  )
+                else
+                  VoiceRecorderWidget(
+                    onSend: (result) {
+                      setState(() {
+                        _absenceVoiceNoteBytes =
+                            Uint8List.fromList(result.bytes);
+                        _absenceVoiceNoteDuration = result.durationSeconds;
+                      });
+                    },
+                    onCancel: () {
+                      // Nothing to do — widget stays in place
+                    },
                   ),
-                )
-              else
-                VoiceRecorderWidget(
-                  onSend: (result) {
-                    setState(() {
-                      _absenceVoiceNoteBytes = Uint8List.fromList(result.bytes);
-                      _absenceVoiceNoteDuration = result.durationSeconds;
-                    });
-                  },
-                  onCancel: () {
-                    // Nothing to do — widget stays in place
-                  },
-                ),
-            ],
+              ],
 
-            const Spacer(),
+              const Spacer(),
 
-            // Save button
-            SizedBox(
-              width: double.infinity,
-              height: YugmaSpacing.s12,
-              child: ElevatedButton(
-                onPressed: _saving ? null : _save,
-                style: ElevatedButton.styleFrom(
-                  backgroundColor: YugmaColors.primary,
-                  foregroundColor: YugmaColors.textOnPrimary,
-                  textStyle: TextStyle(
-                    fontFamily: YugmaFonts.devaBody,
-                    fontWeight: FontWeight.w600,
-                  ),
-                  shape: RoundedRectangleBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Save button
+              SizedBox(
+                width: double.infinity,
+                height: YugmaSpacing.s12,
+                child: ElevatedButton(
+                  onPressed: _saving ? null : _save,
+                  style: ElevatedButton.styleFrom(
+                    backgroundColor: YugmaColors.primary,
+                    foregroundColor: YugmaColors.textOnPrimary,
+                    textStyle: TextStyle(
+                      fontFamily: YugmaFonts.devaBody,
+                      fontWeight: FontWeight.w600,
+                    ),
+                    shape: RoundedRectangleBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
                   ),
+                  child: _saving
+                      ? SizedBox(
+                          width: 24,
+                          height: 24,
+                          child: CircularProgressIndicator(
+                            strokeWidth: 2,
+                            color: YugmaColors.textOnPrimary,
+                          ),
+                        )
+                      : Text(strings.presenceUpdateButton),
                 ),
-                child: _saving
-                    ? SizedBox(
-                        width: 24,
-                        height: 24,
-                        child: CircularProgressIndicator(
-                          strokeWidth: 2,
-                          color: YugmaColors.textOnPrimary,
-                        ),
-                      )
-                    : Text(strings.presenceUpdateButton),
               ),
-            ),
-          ],
+            ],
+          ),
         ),
       ),
     );
diff --git a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
index 91fd62a..03dd55c 100644
--- a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
+++ b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
@@ -21,7 +21,8 @@ import 'package:url_launcher/url_launcher.dart';
 import '../auth/auth_controller.dart';
 
 // A5 / DPDP: privacy + terms URLs hosted on the marketing site.
-const String _kPrivacyUrl = 'https://sunil-trading-company.yugmalabs.ai/privacy';
+const String _kPrivacyUrl =
+    'https://sunil-trading-company.yugmalabs.ai/privacy';
 const String _kTermsUrl = 'https://sunil-trading-company.yugmalabs.ai/terms';
 
 /// S4.12 — Settings screen (bhaiya only).
@@ -79,34 +80,37 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-
-          final raw = snapshot.data!.data()!;
-          // Normalize updatedAt timestamp
-          if (raw['updatedAt'] is Timestamp) {
-            raw['updatedAt'] =
-                (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
-          }
-          final tokens = ShopThemeTokens.fromJson(raw);
-          _populateFromTokens(tokens);
-
-          return _buildSettings(context, tokens, shopId, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+
+            final raw = snapshot.data!.data()!;
+            // Normalize updatedAt timestamp
+            if (raw['updatedAt'] is Timestamp) {
+              raw['updatedAt'] =
+                  (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
+            }
+            final tokens = ShopThemeTokens.fromJson(raw);
+            _populateFromTokens(tokens);
+
+            return _buildSettings(context, tokens, shopId, strings);
+          },
+        ),
       ),
     );
   }
@@ -258,7 +262,8 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
     final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
     if (!ok && mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
-        const SnackBar(content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
+        const SnackBar(
+            content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
       );
     }
   }
diff --git a/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart b/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
index b8c27d6..71bd157 100644
--- a/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
+++ b/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
@@ -88,6 +88,7 @@ class _UdhaarListScreenState extends ConsumerState<UdhaarListScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
         actions: [
diff --git a/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart b/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
index 975bef9..624ca14 100644
--- a/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
+++ b/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
@@ -39,97 +39,131 @@ class GreetingManagementScreen extends ConsumerWidget {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
 
-          final raw = snapshot.data!.data()!;
-          final currentVoiceNoteId =
-              raw['greetingVoiceNoteId'] as String? ?? '';
-          final version = (raw['version'] as num?)?.toInt() ?? 1;
-
-          return SingleChildScrollView(
-            padding: const EdgeInsets.all(YugmaSpacing.s4),
-            child: Column(
-              crossAxisAlignment: CrossAxisAlignment.start,
-              children: [
-                // Current greeting info
-                Container(
-                  width: double.infinity,
-                  padding: const EdgeInsets.all(YugmaSpacing.s4),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.surface,
-                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                    boxShadow: YugmaShadows.card,
+            final raw = snapshot.data!.data()!;
+            final currentVoiceNoteId =
+                raw['greetingVoiceNoteId'] as String? ?? '';
+            final version = (raw['version'] as num?)?.toInt() ?? 1;
+
+            return SingleChildScrollView(
+              padding: const EdgeInsets.all(YugmaSpacing.s4),
+              child: Column(
+                crossAxisAlignment: CrossAxisAlignment.start,
+                children: [
+                  // Current greeting info
+                  Container(
+                    width: double.infinity,
+                    padding: const EdgeInsets.all(YugmaSpacing.s4),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.surface,
+                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                      boxShadow: YugmaShadows.card,
+                    ),
+                    child: Column(
+                      children: [
+                        Icon(
+                          Icons.record_voice_over,
+                          color: YugmaColors.primary,
+                          size: 48,
+                        ),
+                        const SizedBox(height: YugmaSpacing.s2),
+                        Text(
+                          'मौजूदा स्वागत संदेश',
+                          style: TextStyle(
+                            fontFamily: YugmaFonts.devaBody,
+                            fontSize: YugmaTypeScale.bodyLarge,
+                            fontWeight: FontWeight.w700,
+                            color: YugmaColors.textPrimary,
+                          ),
+                        ),
+                        const SizedBox(height: YugmaSpacing.s1),
+                        Text(
+                          currentVoiceNoteId.isEmpty
+                              ? 'कोई संदेश नहीं'
+                              : 'ID: ${currentVoiceNoteId.length > 10 ? '...${currentVoiceNoteId.substring(currentVoiceNoteId.length - 10)}' : currentVoiceNoteId}',
+                          style: TextStyle(
+                            fontFamily: YugmaFonts.mono,
+                            fontSize: YugmaTypeScale.caption,
+                            color: YugmaColors.textMuted,
+                          ),
+                        ),
+                      ],
+                    ),
                   ),
-                  child: Column(
-                    children: [
-                      Icon(
-                        Icons.record_voice_over,
-                        color: YugmaColors.primary,
-                        size: 48,
-                      ),
-                      const SizedBox(height: YugmaSpacing.s2),
-                      Text(
-                        'मौजूदा स्वागत संदेश',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.devaBody,
-                          fontSize: YugmaTypeScale.bodyLarge,
-                          fontWeight: FontWeight.w700,
-                          color: YugmaColors.textPrimary,
+                  // B-11: playback of current greeting
+                  if (currentVoiceNoteId.isNotEmpty) ...[
+                    const SizedBox(height: YugmaSpacing.s4),
+                    _GreetingPlaybackCard(
+                      shopId: shopId,
+                      voiceNoteId: currentVoiceNoteId,
+                    ),
+                  ],
+
+                  // B-11: reset to default
+                  if (currentVoiceNoteId.isNotEmpty) ...[
+                    const SizedBox(height: YugmaSpacing.s3),
+                    SizedBox(
+                      width: double.infinity,
+                      height: YugmaSpacing.s12,
+                      child: OutlinedButton(
+                        onPressed: () => _confirmReset(
+                          context,
+                          shopId,
+                          version,
                         ),
-                      ),
-                      const SizedBox(height: YugmaSpacing.s1),
-                      Text(
-                        currentVoiceNoteId.isEmpty
-                            ? 'कोई संदेश नहीं'
-                            : 'ID: ${currentVoiceNoteId.length > 10 ? '...${currentVoiceNoteId.substring(currentVoiceNoteId.length - 10)}' : currentVoiceNoteId}',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.mono,
-                          fontSize: YugmaTypeScale.caption,
-                          color: YugmaColors.textMuted,
+                        style: OutlinedButton.styleFrom(
+                          foregroundColor: YugmaColors.commit,
+                          side: BorderSide(color: YugmaColors.commit),
+                          textStyle: TextStyle(
+                            fontFamily: YugmaFonts.devaBody,
+                            fontSize: YugmaTypeScale.body,
+                            fontWeight: FontWeight.w600,
+                          ),
+                          shape: RoundedRectangleBorder(
+                            borderRadius: BorderRadius.circular(YugmaRadius.md),
+                          ),
                         ),
+                        child: const Text('पहले वाला वापस लाएँ'),
                       ),
-                    ],
-                  ),
-                ),
-                // B-11: playback of current greeting
-                if (currentVoiceNoteId.isNotEmpty) ...[
+                    ),
+                  ],
+
                   const SizedBox(height: YugmaSpacing.s4),
-                  _GreetingPlaybackCard(
-                    shopId: shopId,
-                    voiceNoteId: currentVoiceNoteId,
-                  ),
-                ],
 
-                // B-11: reset to default
-                if (currentVoiceNoteId.isNotEmpty) ...[
-                  const SizedBox(height: YugmaSpacing.s3),
+                  // AC #2: Replace button → opens voice recorder
                   SizedBox(
                     width: double.infinity,
                     height: YugmaSpacing.s12,
-                    child: OutlinedButton(
-                      onPressed: () => _confirmReset(
+                    child: ElevatedButton.icon(
+                      onPressed: () => _showRecorder(
                         context,
+                        ref,
                         shopId,
                         version,
                       ),
-                      style: OutlinedButton.styleFrom(
-                        foregroundColor: YugmaColors.commit,
-                        side: BorderSide(color: YugmaColors.commit),
+                      icon: const Icon(Icons.mic, size: 20),
+                      label: const Text('नया संदेश रिकॉर्ड कीजिए'),
+                      style: ElevatedButton.styleFrom(
+                        backgroundColor: YugmaColors.primary,
+                        foregroundColor: YugmaColors.textOnPrimary,
                         textStyle: TextStyle(
                           fontFamily: YugmaFonts.devaBody,
                           fontSize: YugmaTypeScale.body,
@@ -139,44 +173,13 @@ class GreetingManagementScreen extends ConsumerWidget {
                           borderRadius: BorderRadius.circular(YugmaRadius.md),
                         ),
                       ),
-                      child: const Text('पहले वाला वापस लाएँ'),
                     ),
                   ),
                 ],
-
-                const SizedBox(height: YugmaSpacing.s4),
-
-                // AC #2: Replace button → opens voice recorder
-                SizedBox(
-                  width: double.infinity,
-                  height: YugmaSpacing.s12,
-                  child: ElevatedButton.icon(
-                    onPressed: () => _showRecorder(
-                      context,
-                      ref,
-                      shopId,
-                      version,
-                    ),
-                    icon: const Icon(Icons.mic, size: 20),
-                    label: const Text('नया संदेश रिकॉर्ड कीजिए'),
-                    style: ElevatedButton.styleFrom(
-                      backgroundColor: YugmaColors.primary,
-                      foregroundColor: YugmaColors.textOnPrimary,
-                      textStyle: TextStyle(
-                        fontFamily: YugmaFonts.devaBody,
-                        fontSize: YugmaTypeScale.body,
-                        fontWeight: FontWeight.w600,
-                      ),
-                      shape: RoundedRectangleBorder(
-                        borderRadius: BorderRadius.circular(YugmaRadius.md),
-                      ),
-                    ),
-                  ),
-                ),
-              ],
-            ),
-          );
-        },
+              ),
+            );
+          },
+        ),
       ),
     );
   }
diff --git a/apps/shopkeeper_app/lib/routes/router.dart b/apps/shopkeeper_app/lib/routes/router.dart
index c3910e5..692f8f4 100644
--- a/apps/shopkeeper_app/lib/routes/router.dart
+++ b/apps/shopkeeper_app/lib/routes/router.dart
@@ -39,18 +39,22 @@ import '../features/udhaar/udhaar_list_screen.dart';
 import '../features/voice/greeting_management_screen.dart';
 
 final shopkeeperRouterProvider = Provider<GoRouter>((ref) {
+  final authAsync = ref.watch(opsAuthControllerProvider);
+
   return GoRouter(
     initialLocation: '/',
     redirect: (context, state) {
-      final authAsync = ref.read(opsAuthControllerProvider);
-      final authState = authAsync.value;
+      final authState = authAsync.valueOrNull;
+      final isOnSignIn = state.matchedLocation == '/sign-in';
 
       // Still loading — stay on splash.
       if (authAsync.isLoading || authState == null) {
+        if (authAsync.hasError) {
+          return isOnSignIn ? null : '/sign-in';
+        }
         return state.matchedLocation == '/' ? null : '/';
       }
 
-      final isOnSignIn = state.matchedLocation == '/sign-in';
       final isOnHome = state.matchedLocation == '/home';
 
       switch (authState.status) {
diff --git a/apps/shopkeeper_app/test/widget_test.dart b/apps/shopkeeper_app/test/widget_test.dart
index 937b3aa..7787ba3 100644
--- a/apps/shopkeeper_app/test/widget_test.dart
+++ b/apps/shopkeeper_app/test/widget_test.dart
@@ -12,6 +12,7 @@ import 'package:shopkeeper_app/features/auth/sign_in_screen.dart';
 import 'package:shopkeeper_app/features/dashboard/todays_task_card.dart';
 import 'package:shopkeeper_app/features/dashboard/todays_task_seed.dart';
 import 'package:shopkeeper_app/features/dashboard/home_dashboard.dart';
+import 'package:shopkeeper_app/routes/router.dart';
 
 /// Mirrors `app.dart`'s production theme so widgets that read
 /// `context.yugmaTheme` (HomeDashboard et al.) can build inside tests.
@@ -351,6 +352,38 @@ void main() {
     });
   });
 
+  group('Shopkeeper router', () {
+    testWidgets('redirects boot splash to sign-in after auth resolves',
+        (tester) async {
+      await tester.pumpWidget(
+        ProviderScope(
+          overrides: [
+            opsAuthControllerProvider.overrideWith(
+              () => _FakeOpsAuthController(OpsAuthState.signedOut),
+            ),
+          ],
+          child: Consumer(
+            builder: (context, ref, _) {
+              final router = ref.watch(shopkeeperRouterProvider);
+              return MaterialApp.router(
+                theme: _testTheme(),
+                routerConfig: router,
+              );
+            },
+          ),
+        ),
+      );
+
+      await tester.pumpAndSettle(
+        const Duration(milliseconds: 50),
+        EnginePhase.sendSemanticsUpdate,
+        const Duration(seconds: 2),
+      );
+
+      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
+    });
+  });
+
   group('TodaysTaskCard widget', () {
     testWidgets('renders day 1 task with correct text', (tester) async {
       final joinedAt = DateTime.now(); // Day 1
diff --git a/docs/prod-readiness-sessions/P1-typography-invoice-marketing-fonts.md b/docs/prod-readiness-sessions/P1-typography-invoice-marketing-fonts.md
new file mode 100644
index 0000000..c3d6826
--- /dev/null
+++ b/docs/prod-readiness-sessions/P1-typography-invoice-marketing-fonts.md
@@ -0,0 +1,103 @@
+You are implementing Phase A (P0) production readiness for Yugma Dukaan.
+Branch off from main into a worktree using /superpowers:using-git-worktrees.
+Branch name: feat/prod-readiness-A1-typography
+
+CONTEXT (read these files before starting):
+- C:\Alok\Business Projects\Almira-Project\CLAUDE.md — project non-negotiables
+- C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md §15 P1.A (fonts drift)
+- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A1, A2, A4 (your implementation blueprint)
+
+MODEL: Opus 4.7 (execution tier for this project per CLAUDE.md project memory)
+
+AUTONOMY INSTRUCTION: Implement autonomously following the plan recommendations exactly.
+If you hit a non-obvious design decision or anything that feels risky, run:
+  codex exec "<your question here>"
+before proceeding. Do not guess on architecture decisions — validate with Codex first.
+
+YOUR SCOPE — implement EXACTLY these 3 gates in order:
+
+=== GATE A1: Font subsetting + pubspec bundling ===
+
+Current state: assets/fonts/subset/ has Tiro + Mukta×2 + DMMono but NO Fraunces or EB Garamond.
+No fonts: block exists in any pubspec.yaml.
+
+Work:
+1. Read tools/generate_devanagari_subset.sh to understand the existing pattern.
+2. Create tools/generate_latin_subset.sh that subsets Fraunces and EB Garamond:
+   - Source: download Fraunces + EB Garamond TTF from Google Fonts static URLs (or use pyftsubset on locally available files)
+   - Glyph set: basic Latin (U+0020–U+007E) + extended Latin (U+0080–U+024F) + common punctuation
+   - Output: assets/fonts/subset/Fraunces-Regular.woff2, Fraunces-Medium.woff2, EBGaramond-Regular.woff2
+   - Target budget: ≤30KB per file
+   - Verify budget check (mirror the existing budget check in generate_devanagari_subset.sh)
+3. Run the existing generate_devanagari_subset.sh to regenerate the 4 Devanagari subsets (they already exist but confirm they're current)
+4. Add fonts: block to apps/customer_app/pubspec.yaml (under flutter:) declaring all 5 families:
+   - Tiro Devanagari Hindi: assets/fonts/subset/TiroDevanagariHindi-Regular.woff2 — but pubspec needs TTF for Flutter, not woff2. IMPORTANT: for Flutter font bundling you need the TTF, not woff2. Either:
+     (a) run the subsetter to also emit TTF format (preferred), OR
+     (b) source the original TTF files and subset them to TTF
+     Ask Codex: "For Flutter pubspec fonts: block, should we bundle the full-glyph TTF or a subset TTF? What are the tradeoffs?"
+5. Same fonts: block in apps/shopkeeper_app/pubspec.yaml
+6. Add a golden screenshot test: apps/customer_app/test/golden/typography_smoke_test.dart
+   - Renders a Widget with each font family + Devanagari text from AppStringsHi
+   - Asserts no fallback to Roboto (check via Theme.of(context).textTheme)
+7. Run: melos run test (confirm existing tests still pass)
+
+TDD: Write the golden test first (red), then add fonts: block (green), then refactor.
+Commit A1: "feat(A1): bundle Tiro/Mukta/Fraunces/EBGaramond/DMMono — make typography stack real"
+
+=== GATE A2: Invoice PDF Hindi rendering ===
+
+Current state: apps/customer_app/lib/features/orders/order_detail_screen.dart:423-432 uses pw.Font.helvetica() with explicit TODO(F021).
+
+Work:
+1. Read order_detail_screen.dart around line 423 to understand the InvoiceTemplate call site.
+2. Create assets/fonts/full/ directory. Drop full-glyph TTF files there (not subset — pdf package needs complete glyph coverage):
+   - TiroDevanagariHindi-Regular.ttf
+   - Mukta-Regular.ttf
+   - Fraunces-Regular.ttf (for headings/English)
+   - EBGaramond-Regular.ttf (for body English)
+3. Add assets/fonts/full/*.ttf to apps/customer_app/pubspec.yaml assets list (separate from fonts: block — these are raw assets, not Flutter font declarations)
+4. In order_detail_screen.dart (or InvoiceTemplate if it's a separate file), replace pw.Font.helvetica() with:
+   - Load fonts via rootBundle.load('assets/fonts/full/TiroDevanagariHindi-Regular.ttf')
+   - Use pw.ThemeData.withFont(base: devaFont, bold: devaFont) for Hindi runs
+   - Use Mukta for body, EBGaramond for English sections
+5. Write a widget test in test/features/orders/invoice_template_test.dart asserting:
+   - pw.Font instances are not pw.Font.helvetica() (negative assertion)
+   - PDF generation completes without throwing (integration-style, mock rootBundle if needed)
+6. Run: flutter test apps/customer_app/
+
+TDD: test first (red on helvetica check), then replace font loading (green).
+Commit A2: "feat(A2): fix invoice PDF Devanagari rendering — bundle TTF fonts for pdf package"
+
+=== GATE A4: Marketing site self-host fonts ===
+
+Depends on: A1 woff2 files existing in assets/fonts/subset/
+
+Work:
+1. Copy woff2 files to apps/marketing_site/public/fonts/:
+   - TiroDevanagariHindi-Regular.woff2
+   - Mukta-Regular.woff2, Mukta-Medium.woff2
+   - Fraunces-Regular.woff2 (from A1)
+   - EBGaramond-Regular.woff2 (from A1)
+2. Edit apps/marketing_site/src/layouts/BaseLayout.astro:26-31:
+   - REMOVE the <link rel="preconnect" href="https://fonts.googleapis.com"> and sibling preconnect
+   - REMOVE the <link href="https://fonts.googleapis.com/css2?..." rel="stylesheet">
+   - REPLACE with a <style> block containing @font-face rules pointing to /fonts/*.woff2 with font-display: swap
+3. Add to .github/workflows/marketing-ci.yml a step after build:
+   - name: Verify no external font CDN
+   - run: "! grep -r 'fonts.googleapis.com\|fonts.gstatic.com' apps/marketing_site/dist/"
+4. Local test: cd apps/marketing_site && npm run build && npm run preview
+   - Confirm zero network requests to fonts.googleapis.com in DevTools
+5. Run: npm run build in apps/marketing_site/ to confirm clean build
+
+Commit A4: "feat(A4): self-host fonts on marketing site — remove Google Fonts CDN (DPDP + Constraint 4)"
+
+=== DONE CONDITION ===
+- All 3 gate commits on branch feat/prod-readiness-A1-typography
+- melos run test passes
+- flutter test apps/customer_app/ passes
+- cd apps/marketing_site && npm run build completes without error
+- grep for "fonts.googleapis.com" in marketing_site/dist/ returns empty
+- Report any issues or Codex consultations back to the orchestration session
+
+DO NOT merge or push. Leave the branch for the orchestrator to review + merge.
+DO NOT touch: firestore.rules, functions/, apps/shopkeeper_app/lib/features/ (except pubspec), BaseLayout.astro footer (A5 will handle it)
diff --git a/docs/prod-readiness-sessions/P2-backend-ops-DC-fix-backup-paging.md b/docs/prod-readiness-sessions/P2-backend-ops-DC-fix-backup-paging.md
new file mode 100644
index 0000000..53fffa9
--- /dev/null
+++ b/docs/prod-readiness-sessions/P2-backend-ops-DC-fix-backup-paging.md
@@ -0,0 +1,127 @@
+You are implementing Phase A (P0) production readiness for Yugma Dukaan — backend stream.
+Branch off from main into a worktree: feat/prod-readiness-A2-backend
+
+CONTEXT (read these files first):
+- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
+- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A3, A9, A11
+
+MODEL: Opus 4.7
+
+AUTONOMY INSTRUCTION: Implement autonomously. If any design decision is non-obvious,
+run: codex exec "<question>" before proceeding. Never guess on Firebase/security architecture.
+
+CRITICAL PROJECT INVARIANTS (never break these):
+- All Firestore writes must include shopId field (multi-tenant isolation)
+- All new Cloud Functions: region 'asia-south1', Node 22, retryCount=0 on schedulers
+- No new top-level Firestore collections (subcollections under /shops/{shopId}/... or /system/)
+- All new functions exported from functions/src/index.ts (handle this centrally — don't conflict)
+
+=== GATE A3: Decision Circle path split-brain (HIGH severity bug fix) ===
+
+Bug: functions/src/join_decision_circle.ts:209,212 writes to .collection('decisionCircle')
+(camelCase singular). All other code uses 'decision_circles' (snake_case plural, matches
+firestore.rules:920). This is a ghost collection write on the legacy phone-collision merge path.
+
+Fix:
+1. Read functions/src/join_decision_circle.ts lines 200-235 to understand the full context.
+2. Change line 209: .collection('decisionCircle') → .collection('decision_circles')
+3. Change line 212: .collection('decisionCircle') → .collection('decision_circles')
+4. Read functions/test/join_decision_circle.test.ts (existing tests)
+5. Add test: "legacy phone collision merge writes to canonical decision_circles path"
+   - Set up emulator harness following hmac_join_token.test.ts pattern
+   - Call joinDecisionCircle with no tokenPayload (legacy path)
+   - Assert write lands at /shops/{shopId}/decision_circles/{uid}, NOT /decisionCircle/{uid}
+6. Read tools/src/cross_tenant_integrity.test.ts lines 1-100 to understand harness pattern
+7. Add a contract test in cross_tenant_integrity.test.ts:
+   - Synthetic shop_1 legacy DC merge path writes ONLY to shops/shop_1/decision_circles
+   - Cross-tenant denial: shop_2 operator cannot read shop_1's decision_circles
+
+TDD: test first (red: assert collection path), fix line 209/212 (green), run npm test.
+Commit A3: "fix(A3): resolve decision_circles path split-brain in join_decision_circle.ts"
+
+=== GATE A9: Firestore daily backup CF + DR runbook ===
+
+Work:
+1. Read functions/src/multi_tenant_audit.ts and aggregate_cost_attribution.ts to understand
+   the onSchedule + Admin SDK pattern used in this codebase. Mirror it exactly.
+
+2. Create functions/src/firestore_backup.ts:
+   - onSchedule('0 4 * * *', { timeZone: 'Asia/Kolkata', region: 'asia-south1', retryCount: 0, memory: '256MiB' })
+   - Handler: export from Admin SDK firestore().settings({...}) then admin.firestore().exportDocuments(...)
+     BUT: note that Cloud Firestore Admin SDK exportDocuments is NOT a direct method on admin.firestore().
+     The correct API is via the Firestore Admin REST API or via gcloud SDK.
+     BEFORE implementing, run: codex exec "What is the correct way to trigger Firestore export from a Cloud Function Gen 2 Node 22? Is it admin.firestore().exportDocuments(), google-cloud/firestore v7 DatastoreAdminClient, or gcloud REST? Show me the correct TypeScript code."
+   - Output prefix: gs://yugma-dukaan-{env}-firestore-backups/{YYYY-MM-DD}
+   - On success: write audit row to /system/firestore_backups/history/{auto} with { completedAt, outputUri, durationMs, exportedByUid: 'system_firestore_backup' }
+   - On failure: logger.error with full error, write /system/firestore_backups/history/{auto} with { failedAt, error }
+
+3. Add to functions/src/index.ts: export { firestoreBackup } from './firestore_backup.js';
+   (This is the ONLY file in this stream that modifies index.ts — other streams don't touch it.)
+
+4. Create functions/test/firestore_backup.test.ts:
+   - Mock the Admin SDK export call
+   - Assert: on success, /system/firestore_backups/history/{auto} doc has correct shape
+   - Assert: on failure, error is logged and failure doc written
+
+5. Create docs/runbook/disaster_recovery.md following the EXACT section structure of
+   docs/runbook/kill_switch_response.md (Trigger → Severity → Containment → Diagnosis → Resolution → Communication → Post-mortem)
+   Content: RTO=4h, RPO=24h, restore drill steps using gcloud firestore import, test project recommendation
+
+6. Append to docs/runbook/staging-setup.md:
+   "Step 5.6: Provision Firestore backup GCS bucket per environment"
+   Include: gsutil mb command, lifecycle.json (delete after 30 days), IAM binding for Cloud Functions SA
+
+7. Run: cd functions && npm test
+
+TDD: test first (mock exports, assert /system/ write), implement (green), run npm test.
+Commit A9: "feat(A9): daily Firestore backup CF + DR runbook + RTO/RPO — drift §15.2.X"
+
+=== GATE A11: multiTenantAudit alert paging ===
+
+Current state: multi_tenant_audit.ts violations only logger.error(). Nobody is paged.
+
+Work:
+1. Read functions/src/multi_tenant_audit.ts fully — understand where it writes summary doc.
+2. Read functions/src/shop_deactivation_sweep.ts — understand FCM token discovery pattern.
+3. Read functions/src/kill_switch.ts — understand how it writes to featureFlags/runtime.
+
+4. Create functions/src/lib/breach_notifier.ts:
+   - exportable function sendBreachAlert(violations: AuditViolation[], shopIds: string[]): Promise<void>
+   - Step 1: collect operator FCM tokens from /shops/{shopId}/operators (fcmToken field)
+   - Step 2: send FCM multicast via admin.messaging().sendMulticast({
+       tokens: [...],
+       notification: { title: 'Yugma Dukaan: Cross-tenant breach detected', body: `${violations.length} violations found` },
+       data: { type: 'breach_alert', date: new Date().toISOString() }
+     })
+   - Step 3: write /system/breach_alerts/{auto} with { violationCount, violations: [...], sentAt, tokensSent }
+   - Token discovery failures: log warn, continue (same pattern as deactivation sweep)
+
+5. Modify functions/src/multi_tenant_audit.ts:
+   - After writing summary doc, if flaggedCount > 0: call sendBreachAlert(violations, shopIds)
+   - After sending, check: if flaggedCount > 10: write kill-switch flag to ALL active shops:
+     firestore batch: for each shopId, set /shops/{shopId}/featureFlags/runtime { firestoreWritesBlocked: true, updatedByUid: 'system_multi_tenant_audit', updatedAt: serverTimestamp() }
+     (mirror kill_switch.ts:1-80 exact pattern)
+
+6. Create/extend functions/test/multi_tenant_audit.test.ts:
+   - Emulator test: seed a cross-tenant violation (doc with wrong shopId)
+   - Mock sendBreachAlert
+   - Assert: breach_alerts doc written when flaggedCount > 0
+   - Assert: kill-switch write when flaggedCount > 10 (use mock returning 11 violations)
+
+7. Verify docs/runbook/multi_tenant_breach_response.md now matches the FCM/email path.
+   Update if stale (it was written before the paging code existed).
+
+8. Run: cd functions && npm test
+
+TDD for each function.
+Commit A11: "feat(A11): wire multiTenantAudit breach alerting — FCM page + auto kill-switch"
+
+=== DONE CONDITION ===
+- Branch feat/prod-readiness-A2-backend has 3 commits
+- cd functions && npm test passes (all tests green including new ones)
+- No new top-level Firestore collections introduced
+- All new functions exported from index.ts once cleanly
+- Codex consulted on any non-obvious API choice (especially A9 export API)
+
+DO NOT touch: pubspec.yaml files, apps/ dart files, BaseLayout.astro, firestore.rules (A5 handles that), any CI workflow files (P3 handles those except A3's test file addition)
+DO NOT merge or push. Leave for orchestrator.
diff --git a/docs/prod-readiness-sessions/P3-infra-seed-launcher-ci.md b/docs/prod-readiness-sessions/P3-infra-seed-launcher-ci.md
new file mode 100644
index 0000000..a9553f2
--- /dev/null
+++ b/docs/prod-readiness-sessions/P3-infra-seed-launcher-ci.md
@@ -0,0 +1,94 @@
+You are implementing Phase A (P0) production readiness for Yugma Dukaan — infrastructure stream.
+Branch off from main into a worktree: feat/prod-readiness-A3-infra
+
+CONTEXT:
+- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
+- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A6, A7, A12
+
+MODEL: Opus 4.7
+
+AUTONOMY INSTRUCTION: Implement autonomously. Use codex exec for any non-obvious decision.
+These are mostly mechanical/safe gates. A6 seed script must NOT write to prod (dry-run only by default).
+
+=== GATE A6: Production catalog seed script ===
+
+Problem: yugma-dukaan-prod has 0 inventory, 0 curatedShortlists, 0 theme docs.
+Must be seeded from dev before pilot.
+
+Work:
+1. Read tools/src/seed_synthetic_shop_0.ts fully — understand the seeder pattern.
+2. Read .github/workflows/deploy-production.yml — understand the workflow_dispatch + confirmation gate pattern.
+
+3. Create tools/src/seed_prod_catalog.ts:
+   - CLI args: --src-env (dev|staging), --dest-env (prod|staging), --shop-id, --dry-run (default: true), --commit (enables actual write)
+   - Collections to copy: inventory, curatedShortlists, theme, voiceNotes (metadata only — no binary audio), golden_hour_photos (metadata only)
+   - PII scrubbing: SKIP any doc where fields contain: customerPhone, customerName, customerUid (not operator), any field matching /phone|name|uid|email/ with non-system values
+   - Dry-run mode: write to /sandbox/{shopId}/{collection} in dest env (not actual /shops/{shopId})
+   - Commit mode: write to /shops/{shopId}/{collection} in dest env (gated by --commit flag)
+   - Preserve doc IDs, normalize timestamps to serverTimestamp()
+   - Output: clear log of docs copied/skipped/scrubbed
+
+4. Add to tools/package.json scripts: "seed-prod-catalog": "ts-node src/seed_prod_catalog.ts"
+
+5. Create .github/workflows/seed-prod-catalog.yml:
+   - trigger: workflow_dispatch only
+   - inputs: confirm (must equal 'SEED-PROD'), shop_id, src_env
+   - uses FIREBASE_PRODUCTION_SA_KEY secret (mirror deploy-production.yml pattern exactly)
+   - runs: npm run seed-prod-catalog -- --shop-id ${{ inputs.shop_id }} --src-env ${{ inputs.src_env }} --dest-env prod --commit
+   - NOTE: the --commit flag is ONLY set when the workflow runs (never by default in script)
+
+6. Create docs/runbook/prod_catalog_seed.md following kill_switch_response.md section structure:
+   - Trigger: "Product team has approved seeding dev catalog content to prod"
+   - Containment: "Dry-run first (workflow without --commit), review output"
+   - Resolution: "After dry-run review, run with --commit via GitHub Actions workflow_dispatch"
+   - Post-mortem: N/A (routine op); log to /system/catalog_seed_log/{auto}
+
+7. Add audit logging to seed_prod_catalog.ts:
+   - On commit run: write to /system/catalog_seed_log/{auto} with { seedId, shopId, srcEnv, destEnv, docsSeeded, docsSkipped, seededByUid: 'system_catalog_seeder', seededAt: serverTimestamp() }
+
+8. Verify: npx tsc --noEmit in tools/ to confirm TypeScript compiles.
+   DO NOT actually run the seeder against prod.
+
+Commit A6: "feat(A6): prod catalog seed script + workflow_dispatch gate + runbook"
+
+=== GATE A7: Shopkeeper launcher branding ===
+
+Trivial fix.
+
+Work:
+1. Read apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
+2. Change android:label="shopkeeper_app" → android:label="Yugma Dukaan Ops"
+3. Read apps/customer_app/android/app/src/main/AndroidManifest.xml
+4. Verify android:label is already "Yugma Dukaan" or correct branded name. Fix if not.
+
+Commit A7: "fix(A7): shopkeeper launcher label → 'Yugma Dukaan Ops' (Play Store branding)"
+
+=== GATE A12: Secret verification in deploy-production.yml ===
+
+Work:
+1. Read .github/workflows/deploy-production.yml fully.
+2. Create functions/required_secrets.json: { "secrets": ["JOIN_TOKEN_HMAC_SECRET"] }
+3. Add a step to deploy-production.yml BEFORE the functions deploy step:
+   - name: "Verify required Cloud Function secrets are set"
+   - run: |
+       SECRETS=$(cat functions/required_secrets.json | node -e "const d=require('fs').readFileSync(0,'utf8'); JSON.parse(d).secrets.forEach(s=>process.stdout.write(s+'\n'))")
+       for SECRET in $SECRETS; do
+         echo "Checking $SECRET..."
+         firebase functions:secrets:access "$SECRET" --project production --json > /dev/null 2>&1 || { echo "FATAL: $SECRET is not set in yugma-dukaan-prod. Run: firebase functions:secrets:set $SECRET --project production"; exit 1; }
+       done
+       echo "All required secrets verified."
+
+   IMPORTANT: The step needs the GOOGLE_APPLICATION_CREDENTIALS from the SA key setup earlier in the workflow. It must run AFTER the auth step, before the deploy step.
+
+4. Add a comment explaining the required_secrets.json pattern for future additions.
+
+Commit A12: "feat(A12): verify required CF secrets on every production deploy"
+
+=== DONE CONDITION ===
+- Branch feat/prod-readiness-A3-infra has 3 commits
+- tsc --noEmit passes in tools/
+- No actual prod writes performed
+- Workflow file is syntactically valid (test with: act --dry-run if available, or manual YAML lint)
+
+DO NOT touch: functions/src/*.ts (except required_secrets.json new file), any pubspec.yaml, dart files, BaseLayout.astro
+DO NOT merge or push. Leave for orchestrator.
diff --git a/docs/prod-readiness-sessions/P4-docs-legal-threat-model.md b/docs/prod-readiness-sessions/P4-docs-legal-threat-model.md
new file mode 100644
index 0000000..ab9e517
--- /dev/null
+++ b/docs/prod-readiness-sessions/P4-docs-legal-threat-model.md
@@ -0,0 +1,95 @@
+You are implementing Phase A (P0) production readiness for Yugma Dukaan — documentation stream.
+Branch off from main into a worktree: feat/prod-readiness-A4-docs
+
+CONTEXT:
+- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
+- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A8, A10
+- C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md §12 (Security & compliance)
+- C:\Alok\Business Projects\Almira-Project\docs\legal\dpdp-consent-notice-v0.1.md
+- C:\Alok\Business Projects\Almira-Project\docs\legal\privacy-policy-v0.1.md
+- C:\Alok\Business Projects\Almira-Project\docs\legal\shopkeeper-play-store-listing-v0.2.md
+
+MODEL: Opus 4.7
+
+AUTONOMY INSTRUCTION: Implement autonomously. For security threat model, run:
+codex exec "Review this STRIDE threat model for a Firebase multi-tenant mobile commerce app..."
+to validate your threat analysis before writing. Don't guess on security posture.
+
+=== GATE A8: Legal + Play Store metadata ===
+
+Work (read the docs before editing — these are real legal documents):
+1. Read docs/legal/privacy-policy-v0.1.md in full
+2. Fill placeholders with the following values (approved by project owner):
+   - Effective date: 2026-05-06 (today — v0.1 ships pending Phase B lawyer review)
+   - Registered address: [Leave as "[Yugma Labs registered address — to be filled by founder]"]
+   - Contact email: data-privacy@yugmalabs.ai
+   - Website: https://yugmalabs.ai
+   - Lawyer review status: "v0.1 — pending formal legal review before Phase B play store open beta"
+   - Privacy policy hosted at: https://sunil-trading-company.yugmalabs.ai/privacy (once A5 marketing routes land)
+
+3. Read docs/legal/shopkeeper-play-store-listing-v0.2.md in full
+4. Fill these fields:
+   - Support email: support@yugmalabs.ai
+   - Website: https://yugmalabs.ai
+   - Privacy policy URL: https://sunil-trading-company.yugmalabs.ai/privacy
+   - Reviewer access: "App requires Google Sign-In with a pre-approved operator account. Demo credentials: [REDACTED — to be provided separately to Play reviewer via Play Console reviewer instructions field. Do not commit credentials to git.]"
+   - Data Safety answers: populate from dpdp-consent-notice-v0.1.md §Data Safety Form (lines 78-94) — the table is already filled, just copy to the listing doc in a Play-Console-compatible format
+   - Screenshots placeholder: "To be captured from prod-seeded data after A6 completes"
+   - App icon: "Yugma Dukaan Ops — oxblood #7B1F1F background, brass 'य' Tiro Devanagari lettermark — to be produced by designer"
+   - Feature graphic: "1024×500 — Workshop Almanac aesthetic — to be produced by designer"
+
+5. Add a [PENDING] section at bottom of shopkeeper-play-store-listing-v0.2.md listing what still needs human action before Play submission.
+
+Commit A8: "docs(A8): fill legal + Play Store listing metadata — data-privacy contact, privacy URL, Data Safety"
+
+=== GATE A10: Threat model (STRIDE-by-asset) ===
+
+Before writing, run:
+codex exec "I'm writing a STRIDE threat model for Yugma Dukaan — a Firebase multi-tenant mobile commerce platform for wedding furniture in India. Assets: Firebase Auth tokens (anon + phone + Google), Firestore per-shop data (scoped by shopId), HMAC join tokens for Decision Circle deep links, Cloudinary API keys for catalog images, FCM tokens, voice notes in Firebase Storage, golden hour photos in Cloudinary, payment intent data (UPI reference only — no card data), kill-switch flags in Firestore, operator custom claims (shopId + role). Security controls: App Check on all callables, HMAC-SHA256 join tokens with 7-day TTL, multi-tenant isolation in firestore.rules by shopId field, RBI-guardrail forbidden vocabulary enforcement, Triple Zero rule predicate, weekly cross-tenant audit every Sunday. Can you validate my threat surface and flag anything I'm missing before I write the STRIDE matrix?"
+
+Then create docs/threat-model.md with these sections:
+
+# Yugma Dukaan — Threat Model
+## 1. Asset Inventory
+[Table: asset | custodian | classification | location]
+Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
+
+## 2. Trust Boundaries
+[C4-style diagram referencing architecture-source-of-truth.md §3-4]
+Boundaries: client (Flutter app) | Firebase Functions boundary | Firestore (multi-tenant rules layer) | Cloudinary | SMS gateway (phone OTP) | wa.me (whatsapp)
+
+## 3. STRIDE Matrix
+[Table: asset | S | T | R | I | D | E | current mitigation | residual risk]
+Cover each asset from §1. For each STRIDE category: "current mitigation" (what's in place) + "residual risk" (what remains).
+Reference specific controls: App Check, HMAC, firestore.rules, kill-switch, multi-tenant audit.
+
+## 4. Top 5 Residual Risks
+[Numbered list — highest-severity unmitigated risks]
+Expected top risks based on architecture:
+- Customer phone number in chat threads (operator-visible, immutable, no deletion path yet)
+- No DPDP consent log cross-verification (consent_repo not yet wired — A5 fixes this, note as pending)
+- Admin SDK bypass of firestore.rules in Cloud Functions (accepted: CF runs as service account with verified input validation)
+- HMAC secret rotation procedure not automated (manual, risks split between environments)
+- Single region (asia-south1) — outage = full outage (documented acceptance, RTO=4h)
+
+## 5. Compensating Controls Summary
+[Table: control | coverage | gaps]
+Controls: App Check, HMAC join token, kill-switch, multi-tenant audit, Triple Zero rule predicate, TLS everywhere, per-shop Crashlytics tagging
+
+## 6. Open Follow-ups
+[List of items that will be patched in Phase B/C]
+Include: iOS bundle ID verification, signupNewOperator claims scoping, PostHog data minimization, DPDP consent verification cross-check
+
+Then update docs/architecture-source-of-truth.md §12.1: add a link to threat-model.md.
+
+Commit A10: "docs(A10): STRIDE threat model — assets, trust boundaries, residual risks, compensating controls"
+
+=== DONE CONDITION ===
+- Branch feat/prod-readiness-A4-docs has 2 commits
+- Privacy policy v0.1 has no blank [PLACEHOLDER] fields that are fillable by engineering
+- Threat model covers all 11 assets with STRIDE analysis
+- Codex consulted on threat surface before writing
+
+DO NOT touch: any code files (*.dart, *.ts, *.astro), pubspec.yaml, workflows, firestore.rules
+DO NOT commit actual reviewer credentials or keystore passwords to git
+DO NOT merge or push. Leave for orchestrator.
diff --git a/docs/prod-readiness-sessions/P5-dpdp-consent-surface.md b/docs/prod-readiness-sessions/P5-dpdp-consent-surface.md
new file mode 100644
index 0000000..25c50b9
--- /dev/null
+++ b/docs/prod-readiness-sessions/P5-dpdp-consent-surface.md
@@ -0,0 +1,152 @@
+You are implementing Phase A (P0) production readiness for Yugma Dukaan — DPDP consent stream.
+
+⚠️  PREREQUISITE CHECK — do this before anything else:
+   grep -r "Fraunces" apps/marketing_site/public/fonts/
+   If that returns empty → P1 (typography session) hasn't merged yet. STOP and report back.
+   Also verify: git log --oneline -5 should show "fix(A3): resolve decision_circles path split-brain"
+   If A3 isn't merged → P2 (backend session) hasn't merged. STOP and report back.
+
+Branch off from main into a worktree: feat/prod-readiness-A5-dpdp
+
+CONTEXT:
+- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
+- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gate A5
+- C:\Alok\Business Projects\Almira-Project\docs\legal\dpdp-consent-notice-v0.1.md — READ THIS IN FULL
+  (it has the bilingual consent copy + implementation spec at lines 63-74)
+- C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md §9 (auth cross-cutting)
+
+MODEL: Opus 4.7
+
+AUTONOMY INSTRUCTION: Implement autonomously. For anything touching auth or Firestore rules,
+run: codex exec "<question>" before proceeding. Auth + consent is high-blast-radius.
+
+CRITICAL: Customer auth contract (from project memory):
+- Customers (anon + phone) NEVER get shopId claim — only operators do
+- Rules must use Map.get('claim', null) + document-field identity, never dot-access claims
+- Anonymous auth already enabled for browse; OTP only at commit moment
+
+=== GATE A5: DPDP consent surface (three-app rollout) ===
+
+Before implementing, read and understand:
+1. apps/customer_app/lib/features/auth/otp_screen.dart (or wherever OTP is triggered — search for AuthProvider.requestOtp or similar)
+2. apps/customer_app/lib/features/project/draft_controller.dart (where commit flow starts)
+3. packages/lib_core/lib/src/adapters/auth_provider.dart (interface and AuthTier enum)
+4. firestore.rules — understand existing customers/{uid} document structure
+
+Then ask Codex before building the consent gate:
+codex exec "In a Flutter app using Riverpod where anonymous auth is always active and phone OTP is only requested at the 'commit' moment (C3.4), what is the cleanest pattern for a DPDP consent gate — show or skip bottom sheet based on a Firestore-persisted consent log? Should I use a Riverpod AsyncNotifier, a simple Riverpod FutureProvider, or a one-shot initState check? The consent log is at /shops/{shopId}/customers/{uid}/consentLog/{timestamp}."
+
+=== PART A: customer_app consent sheet and gate ===
+
+1. Create apps/customer_app/lib/features/auth/consent_repo.dart:
+   - Method: Future<bool> hasConsented(String shopId, String uid)
+     → queries /shops/{shopId}/customers/{uid}/consentLog (get latest doc, check if exists)
+   - Method: Future<void> recordConsent(String shopId, String uid, String version)
+     → writes /shops/{shopId}/customers/{uid}/consentLog/{timestamp}: { version, noticeHash: sha256(noticeText), locale: 'hi', consentedAt: serverTimestamp() }
+   - The /customers/{uid} document may or may not exist yet — use set with merge
+   - DO NOT call FirebaseFirestore.instance directly — go through existing Firestore access pattern in the codebase (check how other repos do it in lib_core)
+
+2. Create apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart:
+   - showDpdpConsentSheet(BuildContext context, WidgetRef ref) → Future<bool>
+   - Uses showModalBottomSheet (NOT Navigator.push — per implementation spec)
+   - NOT dismissable by tapping outside (isDismissible: false) — user must choose
+   - Content from docs/legal/dpdp-consent-notice-v0.1.md lines 38-59 (Hindi text)
+   - Font: Mukta 13sp, color #666666 (per spec lines 67-70)
+   - Max height: 60% of screen height (scrollable if needed)
+   - Primary CTA: "OTP Confirm करें" → returns true (consent given)
+   - Secondary CTA: "सिर्फ़ देखें" (Browse only) → returns false (no consent, stay anon)
+   - Footer links to privacy policy URL: https://sunil-trading-company.yugmalabs.ai/privacy
+   - Uses Riverpod ref to read consentRepo
+
+3. Find where OTP is requested (search for the phone OTP trigger in the commit flow):
+   - It should be somewhere in draft_controller.dart or a screen that calls AuthProvider.requestOtp
+   - Insert consent gate BEFORE the OTP request:
+     if (!await consentRepo.hasConsented(shopId, uid)) {
+       final consented = await showDpdpConsentSheet(context, ref);
+       if (!consented) {
+         // user chose browse-only — stop commit flow gracefully
+         // show snackbar: "OTP ज़रूरी है ख़रीदारी के लिए"
+         return;
+       }
+       await consentRepo.recordConsent(shopId, uid, 'v0.1');
+     }
+   - The consent is ONE-TIME PER UID — hasConsented returns true on all subsequent sessions
+
+4. Write integration test: apps/customer_app/integration_test/dpdp_consent_test.dart
+   - Pump widget tree to the commit screen
+   - Assert: bottom sheet appears before OTP dialog
+   - Tap "OTP Confirm करें" — assert consent doc exists in Firestore emulator
+   - Tap "सिर्फ़ देखें" — assert OTP is NOT requested, user remains anonymous
+
+=== PART B: marketing_site privacy + terms pages ===
+
+NOTE: BaseLayout.astro fonts section has been changed by P1 (A4). DO NOT re-edit the fonts section.
+Only add footer links — edit the footer region of BaseLayout.astro.
+
+1. Check that P1 has already removed Google Fonts CDN from BaseLayout.astro. If not — STOP, P1 hasn't merged.
+
+2. Create apps/marketing_site/src/pages/privacy.astro:
+   - Layout: BaseLayout with title="Privacy Policy — Yugma Dukaan"
+   - Content: render docs/legal/privacy-policy-v0.1.md as HTML
+   - Use Astro's Markdown import or copy the content as prose HTML
+   - Style: Mukta body font (now self-hosted from A4), 680px max-width, oxblood headings
+
+3. Create apps/marketing_site/src/pages/terms.astro:
+   - Same pattern for docs/legal/terms-of-service-v0.1.md
+
+4. Add to apps/marketing_site/src/layouts/BaseLayout.astro footer section ONLY:
+   - Links: Privacy Policy → /privacy | Terms of Service → /terms
+   - Use Hindi labels: "गोपनीयता नीति | उपयोग की शर्तें"
+   - Positioned in existing footer (check index.astro footer structure for the pattern)
+
+5. Verify: cd apps/marketing_site && npm run build — confirms pages compile
+
+=== PART C: shopkeeper_app privacy + terms links ===
+
+1. Read apps/shopkeeper_app/lib/features/settings/settings_screen.dart
+2. Add two tiles to the settings screen (at the bottom, below existing tiles):
+   - "गोपनीयता नीति" (Privacy Policy) → url_launcher to https://sunil-trading-company.yugmalabs.ai/privacy
+   - "उपयोग की शर्तें" (Terms of Service) → url_launcher to https://sunil-trading-company.yugmalabs.ai/terms
+   - Check if url_launcher is in shopkeeper_app pubspec.yaml — add if missing
+   - Label font: use the same pattern as existing labels in this screen (const AppStringsHi() — don't introduce LocaleResolver here, B24 handles that sweep)
+
+=== PART D: Firestore rules + cross-tenant integrity test ===
+
+1. Edit firestore.rules:
+   Find the /shops/{shopId}/customers/{uid} match block.
+   ADD inside it:
+     match /consentLog/{ts} {
+       allow create: if request.auth != null && request.auth.uid == uid;
+       allow read: if isOperatorOfShop(shopId);
+       allow update, delete: if false;
+     }
+
+   IMPORTANT: Verify the customer auth contract — request.auth.uid == uid for customer identity,
+   NOT a shopId claim check (customers don't have shopId claims).
+
+2. Add to firestore.indexes.json a composite index for consent lookups if needed.
+
+3. Read tools/src/cross_tenant_integrity.test.ts — find the end of the file.
+   NOTE: P2's A3 may have already added tests here. Check git log to see what A3 added.
+   Add consentLog cross-tenant tests AFTER whatever A3 added:
+   - shop_1 customer cannot read shop_2's consentLog docs
+   - shop_1 customer can create their own consentLog doc
+   - Operator of shop_1 can read shop_1 consentLog
+   - Operator of shop_1 CANNOT read shop_2 consentLog
+
+4. Run: cd tools && npm test (or check which runner handles the TS rules tests)
+
+=== DONE CONDITION ===
+- Branch feat/prod-readiness-A5-dpdp has commits for each part (A-D)
+- Consent bottom sheet renders in customer_app
+- Consent doc written to /shops/{shopId}/customers/{uid}/consentLog/{ts}
+- Privacy + Terms pages exist in marketing site (npm run build clean)
+- Shopkeeper settings has privacy/terms links
+- firestore.rules has immutable consentLog rule
+- Cross-tenant test covers consentLog isolation
+- melos run test clean
+- Google Fonts CDN NOT re-introduced in BaseLayout.astro
+
+DO NOT merge or push. Leave for orchestrator.
+DO NOT add new top-level Firestore collections.
+DO NOT bypass AuthProvider for OTP request.
diff --git a/docs/prod-readiness-sessions/README.md b/docs/prod-readiness-sessions/README.md
new file mode 100644
index 0000000..3894d3a
--- /dev/null
+++ b/docs/prod-readiness-sessions/README.md
@@ -0,0 +1,70 @@
+# Production Readiness — Parallel Session Prompts
+
+Paste each file's contents into a new Claude Code session (Opus 4.7).
+P1–P4 start simultaneously. P5 starts only after P1+P2 are merged to main.
+
+## Parallel (start all at once)
+
+| File | Branch | Gates | Effort | Touches |
+|---|---|---|---|---|
+| P1-typography-invoice-marketing-fonts.md | feat/prod-readiness-A1-typography | A1+A2+A4 | ~4 days | pubspec, assets/fonts, order_detail_screen, BaseLayout.astro fonts section |
+| P2-backend-ops-DC-fix-backup-paging.md | feat/prod-readiness-A2-backend | A3+A9+A11 | ~2 days | functions/src, functions/test, docs/runbook |
+| P3-infra-seed-launcher-ci.md | feat/prod-readiness-A3-infra | A6+A7+A12 | ~1.5 days | tools/src, AndroidManifest.xml, deploy-production.yml |
+| P4-docs-legal-threat-model.md | feat/prod-readiness-A4-docs | A8+A10 | ~2 days | docs/legal, docs/threat-model.md |
+
+## Sequential (after P1+P2 merge)
+
+| File | Branch | Gates | Effort | Touches |
+|---|---|---|---|---|
+| P5-dpdp-consent-surface.md | feat/prod-readiness-A5-dpdp | A5 | ~2 days | auth screens, firestore.rules, marketing pages, shopkeeper settings |
+
+## Status
+
+| Session | Status | Commits | Branch base | Notes |
+|---|---|---|---|---|
+| P4 (docs) | ✅ DONE | e758fc0, 62c375c | feat/package-rename ⚠️ | cherry-pick onto main — do NOT merge branch directly |
+| P3 (infra) | ✅ DONE | f29abb5, 5ccda46, 72ec7e0 | main | worktree at .claude/worktrees/feat-prod-readiness-A3-infra |
+| P1 (typography) | ✅ DONE | d64ea7f, f444282, eeee57c | main ✅ | normal merge; worktree at .claude/worktrees/feat-prod-readiness-A1-typography |
+| P2 (backend) | ✅ DONE | abff1df, d59740b, b1a4b32 | feat/package-rename ⚠️ | cherry-pick onto main; branch auto-named worktree-feat-prod-readiness-A2-backend; worktree at .claude/worktrees/feat-prod-readiness-A2-backend |
+| P5 (DPDP) | 🟢 UNBLOCKED — trigger now | — | start after merging P1+P2 | paste P5-dpdp-consent-surface.md into new Opus session |
+
+## Merge order
+
+```
+# P4 — cherry-pick only (branched off feat/package-rename, not main)
+git checkout main
+git cherry-pick e758fc0   # A8 — legal + Play Store metadata
+git cherry-pick 62c375c   # A10 — threat model
+
+# P3 — normal merge (branched off main, no overlap)
+git merge feat/prod-readiness-A3-infra
+
+# P2, P1 — when their sessions complete
+git merge feat/prod-readiness-A2-backend
+git merge feat/prod-readiness-A1-typography  # pubspecs + fonts last
+
+# P5 — after P1+P2 merged
+git merge feat/prod-readiness-A5-dpdp
+
+codex review --base main                  # authoritative gate before pilot
+```
+
+## What needs you (not the agent)
+
+- **Before P3 seed workflow can run:** provision `FIREBASE_DEV_SA_KEY` and `FIREBASE_STAGING_SA_KEY` secrets in GitHub Actions (P3 A6 needs separate SAs per Firebase project per Five Truths)
+- **Before feat/package-rename merges to main:** confirm its commits are clean (package ID rename + shopkeeper hardening — already on current working branch)
+- Visual font QA on Realme C21 / Redmi 9 after P1 merges
+- Prod catalog dry-run review before triggering seed-prod-catalog with --commit (A6 also requires `YUGMA_ALLOW_PROD_COMMIT=1` env var — set only in workflow, not CLI)
+- Support email + demo Play reviewer account (P4 leaves these as [to be provided separately])
+- Codex review run after all 5 sessions merge
+- App icon + feature graphic (1024×500) — designer asset, flagged in P4
+
+## Design decisions logged by agents (for orchestrator awareness)
+
+**P3 (A6):** Seed script needs 2 extra SA keys (FIREBASE_DEV_SA_KEY, FIREBASE_STAGING_SA_KEY) — IAM is per-project, single SA can't cross projects. Belt-and-braces: YUGMA_ALLOW_PROD_COMMIT=1 env var required in addition to --commit. Uses `tsc && node dist/` (not ts-node — not in devDependencies). Audit log path: /system/catalog_seed_log/runs/{seedId} under existing SEC006 rule. A12 secret check placed before ALL deploys (not just functions), so missing secret aborts before any partial state lands.
+
+**P4 (A10):** Codex (gpt-5.5) flagged 6 extra vectors beyond the prompt — server-side secrets bundle, custom-claims drift, account-linking takeover, SIM swap, Cloudinary EXIF, Storage path-guessing — all incorporated into threat model §3/§4/§6.
+
+**P2 (A3+A9+A11):** A3 — 7 new tests including mock that records collection-name accesses + 3 rules contract tests asserting legacy `decisionCircle` ghost path is default-denied. A9 — used `v1.FirestoreAdminClient.exportDocuments()` (Codex confirmed 2026 idiomatic path; data-plane Firestore client has no exportDocuments method); quarterly drill cadence in DR runbook. A11 — per-token send loop (not multicast) for FCM; audit row at /system/breach_alerts/history/{auto}; auto kill-switch flip >10 violations mirrors kill_switch.ts exactly. Tests: 107/107 pass (+19 from 88 baseline).
+
+**P1 (A1+A2+A4):** ⚠️ ARCHITECTURE DEVIATION — fonts moved to `packages/lib_core/assets/fonts/` (not project-root assets/). Flutter's rootBundle.load() silently rejects parent-relative paths; Codex confirmed package idiom is correct; both apps inherit fonts via lib_core dep. Project-root `assets/fonts/subset/*.woff2` preserved for marketing site only. ⚠️ BUDGET DEVIATION — Devanagari pair is 210 KB (was ≤100 KB target). Previous subsets met budget by dropping GSUB/GPOS tables, causing silent conjunct rendering breakage. Tables restored; 210 KB is correct. PRD I6.9 AC #4 budget needs revision. ⚠️ KNOWN GAP — Mukta TTF lacks U+20B9 (₹); PDF invoice falls back silently; fix by routing rupee glyph through DM Mono in Phase B. Tests: 36/36 customer_app, 74/74 shopkeeper_app, 379/379 lib_core. Marketing build clean, zero Google Fonts CDN refs.
diff --git a/docs/production-readiness-review-2026-05-06.md b/docs/production-readiness-review-2026-05-06.md
new file mode 100644
index 0000000..1f1e007
--- /dev/null
+++ b/docs/production-readiness-review-2026-05-06.md
@@ -0,0 +1,325 @@
+# Production Readiness Review - 2026-05-06
+
+**Scope:** Yugma Dukaan customer and shopkeeper Android apps, Firebase prod backend, Play Store readiness.  
+**Repo:** `c:\Alok\Business Projects\Almira-Project`  
+**Target production Firebase project:** `yugma-dukaan-prod`  
+**Review stance:** Not a public-production go yet. Android closed testing is close after the blockers below are resolved.
+
+## Executive Decision
+
+**Recommendation:** Do not submit public production yet.
+
+The Android release build path is mostly healthy, and both production Android Firebase apps are registered with the current package names. The remaining blockers are release polish, production data readiness, legal/store metadata, and environment metadata hygiene.
+
+## Blockers
+
+### 1. Production Catalog Is Empty
+
+Android builds currently point to `yugma-dukaan-prod`, but prod `sunil-trading-company` has no customer-visible catalog data.
+
+Observed prod counts:
+
+| Collection | Total | Active |
+|---|---:|---:|
+| `inventory` | 0 | 0 |
+| `curatedShortlists` | 0 | 0 |
+| `theme` | 0 | n/a |
+| `operators` | 2 | n/a |
+| `featureFlags` | 0 | n/a |
+| `voiceNotes` | 0 | n/a |
+| `golden_hour_photos` | 0 | n/a |
+
+Dev has the working catalog:
+
+| Collection | Total | Active |
+|---|---:|---:|
+| `inventory` | 6 | 6 |
+| `curatedShortlists` | 5 | 5 |
+| `theme` | 1 | n/a |
+
+Impact:
+
+- Customer app will not show the catalog in prod.
+- Shopkeeper inventory correctly shows the empty-state text.
+- Play Store screenshots cannot be captured from realistic prod data.
+
+Required before production:
+
+- Seed prod-safe `inventory`, `curatedShortlists`, and `theme/current`.
+- Use only public-safe catalog/photo data.
+- Re-test customer browse and shopkeeper inventory against prod after seeding.
+
+### 2. Shopkeeper Launcher Label Is Not Branded
+
+File: `apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml`
+
+Current:
+
+```xml
+android:label="shopkeeper_app"
+```
+
+Expected:
+
+```xml
+android:label="Yugma Dukaan Ops"
+```
+
+Impact:
+
+- Device launcher and Play review install will show `shopkeeper_app`.
+- This looks unfinished for production and closed testing.
+
+### 3. Legal And Play Store Submission Fields Are Incomplete
+
+Play Store listing draft:
+
+- `docs/legal/shopkeeper-play-store-listing-v0.2.md`
+
+Open fields:
+
+- Support email.
+- Website.
+- Public privacy policy URL.
+- Reviewer login / app access instructions.
+- Final Data Safety answers.
+- Screenshots.
+- App icon.
+- Feature graphic.
+
+Privacy policy draft:
+
+- `docs/legal/privacy-policy-v0.1.md`
+
+Open fields:
+
+- Effective date.
+- Registered address.
+- Contact email.
+- Lawyer review/approval.
+- Public HTTPS hosting.
+
+Impact:
+
+- Play Console submission cannot be completed cleanly.
+- Review may fail if app access instructions are missing, because the shopkeeper app requires Google sign-in and an approved operator record.
+
+## High Priority Findings
+
+### 4. FlutterFire Metadata Is Inconsistent
+
+Actual Android config files currently point to prod and match the registered prod apps.
+
+But per-app FlutterFire metadata still points to old dev app IDs:
+
+- `apps/shopkeeper_app/firebase.json`
+- `apps/customer_app/firebase.json`
+
+Risk:
+
+- A future `flutterfire configure` or config regeneration can overwrite the working prod Android config with stale dev package/app IDs.
+- Dev still does not have Android apps registered for the new package names:
+  - `ai.yugmalabs.dukaan`
+  - `ai.yugmalabs.dukaan.ops`
+
+Required:
+
+- Decide the environment strategy:
+  - separate dev/prod config files or flavors, or
+  - one prod-only release branch config.
+- Register new package names in `yugma-dukaan-dev` if dev builds are still expected.
+- Regenerate/commit consistent FlutterFire metadata.
+
+### 5. iOS Is Not Production Ready
+
+Both apps still point iOS Firebase options at dev:
+
+- `apps/shopkeeper_app/lib/firebase_options.dart`
+- `apps/customer_app/lib/firebase_options.dart`
+
+Firebase prod currently has no registered iOS apps.
+
+Impact:
+
+- Android-only release is acceptable.
+- iOS production release is not ready.
+
+Required if iOS is in scope:
+
+- Register prod iOS apps.
+- Download/regenerate iOS Firebase config.
+- Validate bundle IDs.
+- Build/sign iOS through the release pipeline.
+
+### 6. App Versions Need Release Bump
+
+Current versions:
+
+| App | Current version |
+|---|---|
+| Shopkeeper | `0.1.0+1` |
+| Customer | `0.2.0+2` |
+
+Files:
+
+- `apps/shopkeeper_app/pubspec.yaml`
+- `apps/customer_app/pubspec.yaml`
+
+Required:
+
+- Bump versions before Play upload.
+- Align Play release notes with the version bump.
+
+## Medium Priority Findings
+
+### 7. Shopkeeper Launcher Icons Need Production Polish
+
+Shopkeeper launcher icon files are very small/default-looking compared with customer icons.
+
+Required:
+
+- Provide final branded launcher icons.
+- Provide Play Store 512 x 512 app icon.
+- Provide 1024 x 500 feature graphic.
+
+### 8. Screenshots Need Seeded Prod-Safe Data
+
+Recommended screenshot set:
+
+1. Customer catalog browse with seeded SKUs.
+2. Customer item detail.
+3. Customer shortlist/curation.
+4. Shopkeeper dashboard.
+5. Shopkeeper inventory list.
+6. Shopkeeper presence/settings.
+
+Rules:
+
+- Do not expose real customer phone numbers, addresses, names, private notes, or order data.
+- Use prod-safe seeded demo content.
+
+## Verified Ready Items
+
+### Android Firebase Registration
+
+Production Android apps exist and match current package names.
+
+| App | Package | Firebase prod app ID | Status |
+|---|---|---|---|
+| Customer | `ai.yugmalabs.dukaan` | `1:1066843618613:android:8ccf1b6e793194e927e07c` | Active |
+| Shopkeeper | `ai.yugmalabs.dukaan.ops` | `1:1066843618613:android:070562deae6db91c27e07c` | Active |
+
+Registered SHA-1 hashes include the local release signing certificate and debug certificate:
+
+- Release SHA-1: `34248e2ac5fe39990f2e19f76ca279975d2ba123`
+- Debug SHA-1: `3df23e55392522dfc549d75e69c7c5aec5d2b8fa`
+
+### Android Release Builds
+
+Both current Android release AAB builds succeeded.
+
+| App | Artifact | Approx size | Verification |
+|---|---|---:|---|
+| Shopkeeper | `apps/shopkeeper_app/build/app/outputs/bundle/release/app-release.aab` | 46.1 MB | `jarsigner` verified |
+| Customer | `apps/customer_app/build/app/outputs/bundle/release/app-release.aab` | 48.1 MB | `jarsigner` verified |
+
+Shopkeeper release APK also built and verified:
+
+- `apps/shopkeeper_app/build/app/outputs/flutter-apk/app-release.apk`
+- Approx size: 53.3 MB
+- `apksigner verify` passed.
+
+Note:
+
+- `jarsigner` warns that the local certificate is self-signed and has no timestamp. That is normal for a local Android upload key path. Confirm Play App Signing/upload-key setup before final Play upload.
+
+### Firebase Backend
+
+Production Functions are active in `asia-south1`, including:
+
+- `generateWaMeLink`
+- `joinDecisionCircle`
+- `provisionNewShop`
+- `triggerMarketingRebuild`
+- `updateMessagePreview`
+- scheduled monitors/sweeps
+
+HMAC-backed callable Functions have `JOIN_TOKEN_HMAC_SECRET` configured.
+
+### Firestore Indexes
+
+Production composite indexes are ready, including the inventory index required by shopkeeper inventory:
+
+```text
+inventory: isActive ASC, createdAt DESC
+```
+
+### Test And Build Gates Already Run In This Stabilization Session
+
+Previously verified in this session:
+
+- `apps/shopkeeper_app` tests: `84 passed`, `3 skipped`.
+- `packages/lib_core` tests: `384 passed`, `13 skipped`.
+- Firestore rules test file: `192 passed`.
+- `dart pub global run melos run analyze`: passed.
+- `git diff --check`: passed.
+- Shopkeeper debug APK build: passed.
+- Shopkeeper release APK/AAB builds: passed.
+- Customer release AAB build: passed.
+
+## Recommended Release Plan
+
+### Step 1 - Small Code/Config Patch
+
+- Change shopkeeper Android label to `Yugma Dukaan Ops`.
+- Bump app versions.
+- Update or deliberately document FlutterFire metadata strategy.
+- Confirm final launcher icons.
+
+### Step 2 - Prod Data Seed
+
+- Dry-run copy from dev to prod for:
+  - `shops/sunil-trading-company/inventory`
+  - `shops/sunil-trading-company/curatedShortlists`
+  - `shops/sunil-trading-company/theme/current`
+- Write only after approval.
+- Verify prod counts after write.
+- Smoke test customer browse and shopkeeper inventory against prod.
+
+### Step 3 - Play Console Prep
+
+- Finalize public privacy policy URL.
+- Fill support email and website.
+- Complete Data Safety form using the implemented Firebase/Cloudinary behavior.
+- Provide reviewer app access instructions or demo account.
+- Upload app icon, feature graphic, and screenshots.
+
+### Step 4 - Closed Testing
+
+- Upload AABs to internal/closed testing first.
+- Install from Play track, not local APK.
+- Verify:
+  - Google sign-in works.
+  - Operator role resolves.
+  - Inventory loads seeded prod data.
+  - Customer catalog loads seeded prod data.
+  - App Check/Firebase access does not reject Play-installed builds.
+
+### Step 5 - Public Production Decision
+
+Only move beyond closed testing after:
+
+- Prod catalog/theme seeded and verified.
+- Legal/privacy policy finalized and publicly hosted.
+- Store listing assets approved.
+- Play-installed build smoke-tested.
+- No raw Firebase/rules/index errors visible in user flows.
+
+## Current Go/No-Go
+
+| Target | Status |
+|---|---|
+| Android local release build | Go |
+| Android closed testing upload | Go after label/version/listing fields are fixed |
+| Android public production | No-go until prod data, legal, assets, and Play-installed smoke are complete |
+| iOS production | No-go |
diff --git a/firestore.rules b/firestore.rules
index f2bb9f8..a4b7359 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -751,9 +751,17 @@ service cloud.firestore {
         // in their shop via isShopOperator (which checks the shopId token claim).
         // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
         // able to read shop A's threads before this fix.
-        allow read: if isSignedIn()
-                    && (resource.data.customerUid == request.auth.uid
-                        || isShopOperator(shopId));
+        allow get: if isSignedIn()
+                   && (
+                     (exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
+                      && (resource.data.customerUid == request.auth.uid
+                          || isShopOperator(shopId)))
+                     ||
+                     (!exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
+                      && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(threadId))
+                      && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(threadId)).data.customerUid == request.auth.uid)
+                   );
+        allow list: if isSignedIn() && isShopOperator(shopId);
 
         // Create: thread owner must be the caller; cross-shop callers blocked.
         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
diff --git a/packages/lib_core/lib/src/locale/strings_base.dart b/packages/lib_core/lib/src/locale/strings_base.dart
index 10bd847..92694ef 100644
--- a/packages/lib_core/lib/src/locale/strings_base.dart
+++ b/packages/lib_core/lib/src/locale/strings_base.dart
@@ -1094,7 +1094,7 @@ abstract class AppStrings {
   // §40 — Shopkeeper Inventory Voice
   // =========================================================================
 
-  /// Voice note button label: "🎤 आवाज़ नोट"
+  /// Voice note button label: "आवाज़ नोट"
   String get voiceNoteButtonLabel;
 
   /// Voice note attached snackbar: "आवाज़ नोट जुड़ गया"
diff --git a/packages/lib_core/lib/src/locale/strings_hi.dart b/packages/lib_core/lib/src/locale/strings_hi.dart
index 1f00447..8f0eb58 100644
--- a/packages/lib_core/lib/src/locale/strings_hi.dart
+++ b/packages/lib_core/lib/src/locale/strings_hi.dart
@@ -1001,7 +1001,7 @@ class AppStringsHi extends AppStrings {
   // ---- §40 Shopkeeper Inventory Voice ----
 
   @override
-  String get voiceNoteButtonLabel => '🎤 आवाज़ नोट';
+  String get voiceNoteButtonLabel => 'आवाज़ नोट';
 
   @override
   String get voiceNoteAttached => 'आवाज़ नोट जुड़ गया';
diff --git a/review_1_landing.png b/review_1_landing.png
deleted file mode 100644
index 3448a07..0000000
Binary files a/review_1_landing.png and /dev/null differ
diff --git a/review_2_shortlist.png b/review_2_shortlist.png
deleted file mode 100644
index 19fc897..0000000
Binary files a/review_2_shortlist.png and /dev/null differ
diff --git a/review_3_budget.png b/review_3_budget.png
deleted file mode 100644
index 19fc897..0000000
Binary files a/review_3_budget.png and /dev/null differ
diff --git a/review_4_fixed.png b/review_4_fixed.png
deleted file mode 100644
index 7e869e2..0000000
Binary files a/review_4_fixed.png and /dev/null differ
diff --git a/review_5_material.png b/review_5_material.png
deleted file mode 100644
index 9448b2a..0000000
Binary files a/review_5_material.png and /dev/null differ
diff --git a/review_landing_check.png b/review_landing_check.png
deleted file mode 100644
index ee9a5cf..0000000
Binary files a/review_landing_check.png and /dev/null differ
diff --git a/screenshot.png b/screenshot.png
deleted file mode 100644
index f271f1b..0000000
Binary files a/screenshot.png and /dev/null differ
diff --git a/screenshot2.png b/screenshot2.png
deleted file mode 100644
index 861e78f..0000000
Binary files a/screenshot2.png and /dev/null differ
diff --git a/screenshot_after_reinstall.png b/screenshot_after_reinstall.png
deleted file mode 100644
index 27c6d6a..0000000
Binary files a/screenshot_after_reinstall.png and /dev/null differ
diff --git a/screenshot_cart_error.png b/screenshot_cart_error.png
deleted file mode 100644
index cf459a5..0000000
Binary files a/screenshot_cart_error.png and /dev/null differ
diff --git a/screenshot_check.png b/screenshot_check.png
deleted file mode 100644
index 38a3fb6..0000000
Binary files a/screenshot_check.png and /dev/null differ
diff --git a/screenshot_clean_build.png b/screenshot_clean_build.png
deleted file mode 100644
index 64825f0..0000000
Binary files a/screenshot_clean_build.png and /dev/null differ
diff --git a/screenshot_column_body.png b/screenshot_column_body.png
deleted file mode 100644
index 4837f85..0000000
Binary files a/screenshot_column_body.png and /dev/null differ
diff --git a/screenshot_column_loaded.png b/screenshot_column_loaded.png
deleted file mode 100644
index 12f70df..0000000
Binary files a/screenshot_column_loaded.png and /dev/null differ
diff --git a/screenshot_current.png b/screenshot_current.png
deleted file mode 100644
index 4a0fdf4..0000000
Binary files a/screenshot_current.png and /dev/null differ
diff --git a/screenshot_final.png b/screenshot_final.png
deleted file mode 100644
index 0f29331..0000000
Binary files a/screenshot_final.png and /dev/null differ
diff --git a/screenshot_fixed.png b/screenshot_fixed.png
deleted file mode 100644
index e85989a..0000000
Binary files a/screenshot_fixed.png and /dev/null differ
diff --git a/screenshot_fixed_layout.png b/screenshot_fixed_layout.png
deleted file mode 100644
index 9bbe611..0000000
Binary files a/screenshot_fixed_layout.png and /dev/null differ
diff --git a/screenshot_fresh_install.png b/screenshot_fresh_install.png
deleted file mode 100644
index b7b690a..0000000
Binary files a/screenshot_fresh_install.png and /dev/null differ
diff --git a/screenshot_loaded.png b/screenshot_loaded.png
deleted file mode 100644
index e5d4abe..0000000
Binary files a/screenshot_loaded.png and /dev/null differ
diff --git a/screenshot_loaded_final.png b/screenshot_loaded_final.png
deleted file mode 100644
index 2fe028f..0000000
Binary files a/screenshot_loaded_final.png and /dev/null differ
diff --git a/screenshot_moto_deploy.png b/screenshot_moto_deploy.png
deleted file mode 100644
index 7e03a83..0000000
Binary files a/screenshot_moto_deploy.png and /dev/null differ
diff --git a/screenshot_moto_fixed.png b/screenshot_moto_fixed.png
deleted file mode 100644
index 4a81be0..0000000
Binary files a/screenshot_moto_fixed.png and /dev/null differ
diff --git a/screenshot_moto_g.png b/screenshot_moto_g.png
deleted file mode 100644
index e95f349..0000000
Binary files a/screenshot_moto_g.png and /dev/null differ
diff --git a/screenshot_moto_now.png b/screenshot_moto_now.png
deleted file mode 100644
index 6a812b0..0000000
Binary files a/screenshot_moto_now.png and /dev/null differ
diff --git a/screenshot_new_layout.png b/screenshot_new_layout.png
deleted file mode 100644
index bf3eacb..0000000
Binary files a/screenshot_new_layout.png and /dev/null differ
diff --git a/screenshot_now.png b/screenshot_now.png
deleted file mode 100644
index c4205dc..0000000
Binary files a/screenshot_now.png and /dev/null differ
diff --git a/screenshot_reseeded.png b/screenshot_reseeded.png
deleted file mode 100644
index d2f51f6..0000000
Binary files a/screenshot_reseeded.png and /dev/null differ
diff --git a/screenshot_seeded.png b/screenshot_seeded.png
deleted file mode 100644
index 58976b0..0000000
Binary files a/screenshot_seeded.png and /dev/null differ
diff --git a/screenshot_theme_fixed.png b/screenshot_theme_fixed.png
deleted file mode 100644
index 4dd5054..0000000
Binary files a/screenshot_theme_fixed.png and /dev/null differ
diff --git a/screenshot_with_data.png b/screenshot_with_data.png
deleted file mode 100644
index a3c7d42..0000000
Binary files a/screenshot_with_data.png and /dev/null differ
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of 'apps/marketing_site/src/layouts/BaseLayout.astro', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'apps/marketing_site/src/lib/fetch_shop_content.ts', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'apps/marketing_site/src/pages/index.astro', LF will be replaced by CRLF the next time Git touches it
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of 'apps/marketing_site/src/layouts/BaseLayout.astro', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'apps/marketing_site/src/lib/fetch_shop_content.ts', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'apps/marketing_site/src/pages/index.astro', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --name-status f016764d054ce2c8a700c5bd0e3507361cf030c9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 743ms:
M	.gitignore
M	apps/customer_app/lib/features/orders/order_detail_screen.dart
M	apps/customer_app/lib/features/orders/order_list_screen.dart
M	apps/customer_app/lib/features/project/draft_controller.dart
M	apps/customer_app/lib/features/shop/deactivation_banner.dart
M	apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dart
M	apps/customer_app/lib/routes/router.dart
M	apps/marketing_site/src/layouts/BaseLayout.astro
M	apps/marketing_site/src/lib/fetch_shop_content.ts
M	apps/marketing_site/src/pages/index.astro
M	apps/shopkeeper_app/android/app/build.gradle.kts
M	apps/shopkeeper_app/android/app/google-services.json
M	apps/shopkeeper_app/lib/features/curation/curation_screen.dart
M	apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
M	apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
M	apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
M	apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
M	apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
M	apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
M	apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
M	apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
M	apps/shopkeeper_app/lib/features/settings/settings_screen.dart
M	apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
M	apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
M	apps/shopkeeper_app/lib/routes/router.dart
M	apps/shopkeeper_app/test/widget_test.dart
A	docs/prod-readiness-sessions/P1-typography-invoice-marketing-fonts.md
A	docs/prod-readiness-sessions/P2-backend-ops-DC-fix-backup-paging.md
A	docs/prod-readiness-sessions/P3-infra-seed-launcher-ci.md
A	docs/prod-readiness-sessions/P4-docs-legal-threat-model.md
A	docs/prod-readiness-sessions/P5-dpdp-consent-surface.md
A	docs/prod-readiness-sessions/README.md
A	docs/production-readiness-review-2026-05-06.md
M	firestore.rules
M	packages/lib_core/lib/src/locale/strings_base.dart
M	packages/lib_core/lib/src/locale/strings_hi.dart
D	review_1_landing.png
D	review_2_shortlist.png
D	review_3_budget.png
D	review_4_fixed.png
D	review_5_material.png
D	review_landing_check.png
D	screenshot.png
D	screenshot2.png
D	screenshot_after_reinstall.png
D	screenshot_cart_error.png
D	screenshot_check.png
D	screenshot_clean_build.png
D	screenshot_column_body.png
D	screenshot_column_loaded.png
D	screenshot_current.png
D	screenshot_final.png
D	screenshot_fixed.png
D	screenshot_fixed_layout.png
D	screenshot_fresh_install.png
D	screenshot_loaded.png
D	screenshot_loaded_final.png
D	screenshot_moto_deploy.png
D	screenshot_moto_fixed.png
D	screenshot_moto_g.png
D	screenshot_moto_now.png
D	screenshot_new_layout.png
D	screenshot_now.png
D	screenshot_reseeded.png
D	screenshot_seeded.png
D	screenshot_theme_fixed.png
D	screenshot_with_data.png
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of 'apps/marketing_site/src/layouts/BaseLayout.astro', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'apps/marketing_site/src/lib/fetch_shop_content.ts', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'apps/marketing_site/src/pages/index.astro', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/customer_app/lib/features/project/draft_controller.dart; Get-Content -Path apps/customer_app/lib/features/project/draft_controller.dart -TotalCount 360' in C:\Alok\Business Projects\Almira-Project
 succeeded in 814ms:
diff --git a/apps/customer_app/lib/features/project/draft_controller.dart b/apps/customer_app/lib/features/project/draft_controller.dart
index 2008476..dee2d93 100644
--- a/apps/customer_app/lib/features/project/draft_controller.dart
+++ b/apps/customer_app/lib/features/project/draft_controller.dart
@@ -123,8 +123,7 @@ class DraftController extends AsyncNotifier<DraftState> {
   ///
   /// C3.2 Edge #1: optimistic UI — state updates before Firestore write.
   Future<bool> addSku(InventorySku sku) async {
-    final current = state.valueOrNull;
-    if (current == null) return false;
+    final current = await _currentOrBuild();
 
     // Check if SKU is already in the draft.
     final alreadyExists =
@@ -258,6 +257,15 @@ class DraftController extends AsyncNotifier<DraftState> {
   // Private helpers
   // ---------------------------------------------------------------------------
 
+  Future<DraftState> _currentOrBuild() async {
+    final current = state.valueOrNull;
+    if (current != null) return current;
+
+    final loaded = await build();
+    state = AsyncData(loaded);
+    return loaded;
+  }
+
   Future<void> _createDraftProject(List<LineItem> items) async {
     final authProvider = ref.read(authProviderInstanceProvider);
     final user = authProvider.currentUser;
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
    debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
    late final QuerySnapshot<Map<String, dynamic>> query;
    try {
      query = await firestore
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .where('customerUid', isEqualTo: user.uid)
          .where('state', isEqualTo: 'draft')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
      debugPrint('[DRAFT] query succeeded, docs=${query.docs.length}');
    } catch (e, st) {
      debugPrint('[DRAFT] query FAILED: $e');
      debugPrint('[DRAFT] stack: $st');
      rethrow;
    }

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final raw = doc.data();
      final project = Project.fromJson(<String, dynamic>{
        ...raw,
        'projectId': doc.id,
        'createdAt': _normalizeTimestamp(raw['createdAt']),
        'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        'committedAt': _normalizeTimestamp(raw['committedAt']),
        'paidAt': _normalizeTimestamp(raw['paidAt']),
        'deliveredAt': _normalizeTimestamp(raw['deliveredAt']),
      });
      return DraftState(
        project: project,
        lineItems: project.lineItems,
      );
    }

    return const DraftState(project: null, lineItems: []);
  }

  /// Add a SKU to the draft. Creates the Project document if it doesn't
  /// exist yet. Returns true if the item was added (false if already present).
  ///
  /// C3.2 Edge #1: optimistic UI â€” state updates before Firestore write.
  Future<bool> addSku(InventorySku sku) async {
    final current = await _currentOrBuild();

    // Check if SKU is already in the draft.
    final alreadyExists =
        current.lineItems.any((item) => item.skuId == sku.skuId);
    if (alreadyExists) return false;

    final newItem = LineItem(
      lineItemId: _generateId(),
      skuId: sku.skuId,
      skuName: sku.nameDevanagari,
      quantity: 1,
      unitPriceInr: sku.basePrice,
    );

    final updatedItems = [...current.lineItems, newItem];

    // Optimistic update: show the new item immediately.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    if (current.project == null) {
      // Create a new draft project.
      await _createDraftProject(updatedItems);
    } else {
      // Update the existing draft with the new line item.
      await _updateDraftLineItems(current.project!.projectId, updatedItems);
    }

    return true;
  }

  /// Remove a line item from the draft by lineItemId.
  ///
  /// C3.2 AC #5: removing the last line item deletes the entire Project
  /// document and resets draft state.
  Future<void> removeLineItem(String lineItemId) async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;

    final updatedItems =
        current.lineItems.where((i) => i.lineItemId != lineItemId).toList();

    if (updatedItems.isEmpty) {
      // AC #5 â€” last item removed: delete entire Project document.
      // CR #4: delete first, then reset state. If delete fails, state
      // stays intact so the user doesn't end up with an orphaned project.
      try {
        await _deleteProject(current.project!.projectId);
        state = const AsyncData(DraftState(project: null, lineItems: []));
      } catch (_) {
        // Delete failed â€” restore the original state so the user can retry.
        state = AsyncData(current);
      }
      return;
    }

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    await _updateDraftLineItems(current.project!.projectId, updatedItems);
  }

  /// Update the quantity of a line item.
  Future<void> updateQuantity(String lineItemId, int newQuantity) async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;
    if (newQuantity < 1) return;

    final updatedItems = current.lineItems.map((item) {
      if (item.lineItemId == lineItemId) {
        return LineItem(
          lineItemId: item.lineItemId,
          skuId: item.skuId,
          skuName: item.skuName,
          quantity: newQuantity,
          unitPriceInr: item.unitPriceInr,
          notes: item.notes,
          finalPrice: item.finalPrice, // CR #5: preserve negotiated price
        );
      }
      return item;
    }).toList();

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    await _updateDraftLineItems(current.project!.projectId, updatedItems);
  }

  /// Re-insert a previously removed line item (undo action from swipe dismiss).
  ///
  /// C3.2 AC #2: supports the undo snackbar. If the project was deleted
  /// (last-item removal), this re-creates the draft project.
  Future<void> undoRemoveLineItem(LineItem item) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedItems = [...current.lineItems, item];

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    if (current.project == null) {
      // The project was deleted (AC #5 triggered) â€” re-create it.
      await _createDraftProject(updatedItems);
    } else {
      await _updateDraftLineItems(current.project!.projectId, updatedItems);
    }
  }

  /// Cancel the draft project entirely (draft -> cancelled).
  Future<void> cancelDraft() async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final projectRepo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    await projectRepo.applyCustomerCancelPatch(
      current.project!.projectId,
      const ProjectCustomerCancelPatch(),
    );

    // Reset draft state.
    state = const AsyncData(DraftState(project: null, lineItems: []));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<DraftState> _currentOrBuild() async {
    final current = state.valueOrNull;
    if (current != null) return current;

    final loaded = await build();
    state = AsyncData(loaded);
    return loaded;
  }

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
  /// removed. Transaction-backed state check ensures only drafts are deleted.
  Future<void> _deleteProject(String projectId) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );
    await repo.deleteDraft(projectId);
  }

  /// Generate a Firestore-friendly unique ID.
  static String _generateId() {
    return FirebaseFirestore.instance.collection('_').doc().id;
  }

  /// Normalize Firestore Timestamp â†’ ISO8601 string for Freezed fromJson.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"Future<.*createDraft|createDraft\\(\" -n packages apps | Select-Object -First 50" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1217ms:
packages\lib_core\test\repositories\project_repo_test.dart:782:      final id = await repo.createDraft(
packages\lib_core\test\repositories\project_repo_test.dart:806:      final id = await repo.createDraft(
packages\lib_core\test\repositories\project_repo_test.dart:870:      final id = await repo.createDraft(
packages\lib_core\lib\src\repositories\project_repo.dart:552:  Future<String> createDraft({
apps\customer_app\lib\features\project\draft_controller.dart:269:  Future<void> _createDraftProject(List<LineItem> items) async {
apps\customer_app\lib\features\project\draft_controller.dart:280:    final projectId = await repo.createDraft(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/repositories/project_repo.dart -TotalCount 650 | Select-Object -Skip 520 -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 879ms:
      }
      var totalAmount = 0;
      for (final raw in rawItems) {
        final item = raw as Map<String, dynamic>;
        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
        totalAmount += qty * price;
      }
      if (totalAmount <= 0) {
        throw ProjectRepoException(
          'zero-amount',
          'Cannot commit a Project with totalAmount=$totalAmount',
        );
      }

      final map = patch.toFirestoreMap(totalAmount: totalAmount);
      map['committedAt'] = FieldValue.serverTimestamp();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer commit patch applied: projectId=$projectId');
  }

  // ---------------------------------------------------------------------------
  // Phase 2 new methods â€” all callsites that were previously direct writes.
  // ---------------------------------------------------------------------------

  /// Creates a new draft Project document.
  ///
  /// Called only from customer_app via DraftController._createDraftProject.
  /// Returns the generated projectId (also stored as a field in the document).
  Future<String> createDraft({
    required String customerUid,
    required List<LineItem> items,
  }) async {
    final projectId = _firestore.collection('_').doc().id;
    final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
    final data = <String, dynamic>{
      'projectId': projectId,
      'shopId': _shopIdProvider.shopId,
      'customerId': customerUid,
      'customerUid': customerUid,
      'state': 'draft',
      'totalAmount': totalAmount,
      'amountReceivedByShop': 0,
      'lineItemsCount': items.length,
      'lineItems': items.map((e) => e.toJson()).toList(),
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await _projectsCollection().doc(projectId).set(data);
    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
    return projectId;
  }

  /// Updates lineItems and totalAmount on a draft Project.
  ///
  /// Transaction-backed: verifies the document exists and state == 'draft'
  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
  /// Does NOT write lineItemsCount (not in the customer update allowlist).
  Future<void> applyCustomerDraftLineItemPatch(
    String projectId,
    List<LineItem> items,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft') {
        throw ProjectRepoException(
          'invalid-state',
          'applyCustomerDraftLineItemPatch requires draft, got $currentState',
        );
      }
      final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
      txn.update(ref, <String, dynamic>{
        'lineItems': items.map((e) => e.toJson()).toList(),
        // C3.2 AC #3: keep denormalized count in sync so downstream
        // consumers (e.g. CommsChannelWhatsApp.openConversation) can
        // read item count without fetching the full lineItems array.
        'lineItemsCount': items.length,
        'totalAmount': totalAmount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info(
      'applyCustomerDraftLineItemPatch: projectId=$projectId '
      'items=${items.length}',
    );
  }

  /// Deletes a draft Project (state must be 'draft').
  ///
  /// Transaction-backed: verifies the document exists and state == 'draft'
  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
  Future<void> deleteDraft(String projectId) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft') {
        throw ProjectRepoException(
          'invalid-state',
          'deleteDraft requires draft, got $currentState',
        );
      }
      txn.delete(ref);
    });
    _log.info('deleteDraft: projectId=$projectId');
  }

  /// Accepts a shopkeeper price proposal on one line item.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "chatThreads|decision_circles|chat" apps packages firebase firestore.rules -n' in C:\Alok\Business Projects\Almira-Project
2026-05-08T21:36:59.118163Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.9 seconds
Output:
firestore.rules:70:    // were blocked from creating new drafts, chat threads, and decision
firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
firestore.rules:285:      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
firestore.rules:636:                        // shopkeeper_chat_screen.dart client write was removed
firestore.rules:729:                              // shopkeeper_chat_screen.dart; this
firestore.rules:743:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
firestore.rules:744:      // 1:1 chat per project (threadId == projectId).
firestore.rules:748:      match /chatThreads/{threadId} {
firestore.rules:756:                     (exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
firestore.rules:760:                     (!exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
firestore.rules:781:        // `unreadCountForShopkeeper` per chat_thread.dart:25.
firestore.rules:816:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
firestore.rules:826:                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:836:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:843:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:975:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
firestore.rules:980:      match /decision_circles/{dcId} {
packages\lib_core\README.md:21:    │   ├── chat_thread.dart         # Sunil-bhaiya Ka Kamra thread
packages\lib_core\README.md:22:    │   ├── chat_thread_patch.dart   # Partition discipline
packages\lib_core\README.md:32:    │   ├── chat_thread_repo.dart
packages\lib_core\lib\lib_core.dart:65:export 'src/models/chat_thread.dart';
packages\lib_core\lib\lib_core.dart:77:export 'src/models/chat_thread_patch.dart';
packages\lib_core\lib\lib_core.dart:83:export 'src/repositories/chat_thread_repo.dart';
packages\lib_core\lib\lib_core.dart:96:export 'src/components/chat/chat_barrel.dart';
packages\lib_core\test\components\chat_bubble_test.dart:12://   8. No oxblood commit color in chat bubbles (binding rule #7)
packages\lib_core\test\components\chat_bubble_test.dart:19:import 'package:lib_core/src/components/chat/chat_bubble.dart';
packages\lib_core\test\components\chat_bubble_test.dart:268:    testWidgets('no oxblood commit color in chat bubble (binding rule #7)',
packages\lib_core\test\components\chat_bubble_test.dart:310:        reason: 'Oxblood commit color must not appear in chat widgets',
packages\lib_core\test\components\chat_bubble_test.dart:358:  group('AppStrings new chat keys', () {
packages\lib_core\test\components\chat_bubble_test.dart:359:    test('Hindi strings have all required chat keys', () {
packages\lib_core\test\components\chat_bubble_test.dart:363:      expect(hi.chatSenderYou, 'आप');
packages\lib_core\test\components\chat_bubble_test.dart:364:      expect(hi.chatSenderBhaiya, 'सुनील भैया');
packages\lib_core\test\components\chat_bubble_test.dart:366:        hi.chatThreadTitleWithOrder('A3F'),
packages\lib_core\test\components\chat_bubble_test.dart:369:      expect(hi.chatSendButton, 'भेजिए');
packages\lib_core\test\components\chat_bubble_test.dart:370:      expect(hi.chatMessagePending, 'भेज रहे हैं...');
packages\lib_core\test\components\chat_bubble_test.dart:373:    test('English strings have all required chat keys', () {
packages\lib_core\test\components\chat_bubble_test.dart:377:      expect(en.chatSenderYou, 'You');
packages\lib_core\test\components\chat_bubble_test.dart:378:      expect(en.chatSenderBhaiya, 'Sunil-bhaiya');
packages\lib_core\test\components\chat_bubble_test.dart:380:        en.chatThreadTitleWithOrder('A3F'),
packages\lib_core\test\components\chat_bubble_test.dart:383:      expect(en.chatSendButton, 'Send');
packages\lib_core\test\components\chat_bubble_test.dart:384:      expect(en.chatMessagePending, 'Sending...');
packages\lib_core\test\components\chat_bubble_test.dart:430:        hi.chatSenderYou,
packages\lib_core\test\components\chat_bubble_test.dart:431:        hi.chatSenderBhaiya,
packages\lib_core\test\components\chat_bubble_test.dart:432:        hi.chatThreadTitleWithOrder('X'),
packages\lib_core\test\components\chat_bubble_test.dart:433:        hi.chatSendButton,
packages\lib_core\test\components\chat_bubble_test.dart:434:        hi.chatMessagePending,
packages\lib_core\test\components\chat_bubble_test.dart:439:        en.chatSenderYou,
packages\lib_core\test\components\chat_bubble_test.dart:440:        en.chatSenderBhaiya,
packages\lib_core\test\components\chat_bubble_test.dart:441:        en.chatThreadTitleWithOrder('X'),
packages\lib_core\test\components\chat_bubble_test.dart:442:        en.chatSendButton,
packages\lib_core\test\components\chat_bubble_test.dart:443:        en.chatMessagePending,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:104:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:133:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:190:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:235:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:311:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:353:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:409:      // is the core real-time-chat invariant callers depend on.
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:417:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:471:              'chat UI',
apps\shopkeeper_app\lib\routes\router.dart:29:import '../features/chat/shopkeeper_chat_screen.dart';
apps\shopkeeper_app\lib\routes\router.dart:117:              // S4.8 — Shopkeeper chat
apps\shopkeeper_app\lib\routes\router.dart:119:                path: 'chat',
packages\lib_core\lib\src\adapters\auth_provider.dart:189:///   3. Run any state migration (Decision Circle / Project draft / chat
packages\lib_core\lib\src\adapters\auth_provider.dart:276:  /// Circle membership, and chat history survive the upgrade (SAD §4 Flow 1).
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:59:    /// Used in the Shopkeeper Presence Dock + chat thread sender label.
packages\lib_core\lib\src\models\project.dart:123:    /// System-owned. Short preview of the most recent chat message for
packages\lib_core\lib\src\models\voice_note.dart:6:// SKU detail, B1.7 chat reply, B1.8 greeting update, B1.10 away banner)
packages\lib_core\lib\src\models\voice_note.dart:26:  /// Attached to a Project — shopkeeper's voice reply in a Project chat
packages\lib_core\lib\src\models\voice_note.dart:33:  /// this customer (stored in customer_memory). Not a chat message.
packages\lib_core\lib\src\models\chat_thread_patch.dart:15:part 'chat_thread_patch.freezed.dart';
packages\lib_core\lib\src\models\operator.dart:33:///     capture, day-to-day chat replies. ~60% of daily ops volume.
packages\lib_core\lib\src\models\project_patch.dart:22:// The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:20://      to migrate Decision Circle membership + Project drafts + chat
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:265:      // chat thread participation via the joinDecisionCircle Cloud
packages\lib_core\lib\src\models\message.dart:2:// Message — Freezed model for chat messages in the Sunil-bhaiya Ka Kamra
packages\lib_core\lib\src\models\message.dart:4://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
packages\lib_core\lib\src\models\message.dart:24:  /// Played inline in the chat UI via the bundled VoiceNotePlayer widget.
packages\lib_core\lib\src\models\message.dart:62:  /// native, handles inventory entry, photo capture, day-to-day chat
packages\lib_core\lib\src\models\message.dart:113:    /// Stored so the chat UI can render the waveform without fetching the
packages\lib_core\lib\src\models\line_item.dart:21:    /// in the chat thread. When set, this overrides [unitPriceInr] for
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:34:/// Shared voice recorder widget. Used by B1.6 (SKU) and B1.7 (chat).
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.
packages\lib_core\lib\src\adapters\comms_channel.dart:6:// (Firestore real-time chat, the "Sunil-bhaiya Ka Kamra" thread) can be
packages\lib_core\lib\src\adapters\comms_channel.dart:8:// or chat screen code.
packages\lib_core\lib\src\adapters\comms_channel.dart:18://   - FirestoreConversationHandle → navigate to in-app chat screen
packages\lib_core\lib\src\adapters\comms_channel.dart:22:// eats Firestore chat in production, flipping the `comms_channel_strategy`
packages\lib_core\lib\src\adapters\comms_channel.dart:36:/// decide whether to render in-app chat or launch an external URL.
packages\lib_core\lib\src\adapters\comms_channel.dart:52:/// In-app Firestore chat handle — the default backend. The UI layer opens
packages\lib_core\lib\src\adapters\comms_channel.dart:53:/// the bundled chat screen and calls [CommsChannel.sendText] /
packages\lib_core\lib\src\adapters\comms_channel.dart:163:  /// the concrete type to branch between in-app chat and external launcher.
packages\lib_core\lib\src\adapters\comms_channel.dart:172:  /// `shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:5://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  /// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:49:  /// Note: the deployed Firestore rules use `chatThreads` (camelCase) per
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:51:  /// permission-denied once rules are deployed for chat.
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:        .collection('chatThreads')
packages\lib_core\lib\src\adapters\comms_channel_factory.dart:26:  /// Default — in-app Firestore real-time chat (the Sunil-bhaiya Ka Kamra
packages\lib_core\lib\src\adapters\comms_channel_factory.dart:31:  /// Activated when in-app chat loses to WhatsApp habituation (measured in
packages\lib_core\lib\src\repositories\voice_note_repo.dart:16://   - PRD B1.7 (shopkeeper records voice note in Project chat)
packages\lib_core\lib\src\adapters\media_store.dart:25:/// (inline playback in chat + SKU detail) is distinct from catalog browsing.
packages\lib_core\lib\src\adapters\media_store.dart:231:  /// playback in the customer app chat screen and SKU detail screen.
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:6:// scenario is: WhatsApp "eats" the in-app Firestore chat (customers
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:8:// the bundled chat screen), at which point Yugma Dukaan pivots to treat
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:9:// its ops app as a WhatsApp-orchestration overlay instead of a chat app.
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:94:    // user action (tap to open external chat), not a background listener.
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:11:import '../models/chat_thread.dart';
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:12:import '../models/chat_thread_patch.dart';
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:29:      .collection('chatThreads');
apps\marketing_site\src\pages\privacy.astro:60:      <h3>2.4 Voice notes in chat</h3>
apps\marketing_site\src\pages\privacy.astro:61:      <p>If you send a voice note in the chat, the audio file is stored in Firebase Storage (Google Cloud, <code>asia-south1</code> region, India). It is accessible only to you and the shopkeeper you are chatting with. It is not shared with third parties.</p>
packages\lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — Freezed model for /shops/{shopId}/chatThreads/{threadId}.
packages\lib_core\lib\src\models\chat_thread.dart:9:part 'chat_thread.freezed.dart';
packages\lib_core\lib\src\models\chat_thread.dart:10:part 'chat_thread.g.dart';
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:6://          chat preview, action buttons
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:9://   AC #4: Chat thread expand opens full chat (S4.8)
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:101:/// Provider for chat preview messages (last 10).
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:104:final chatPreviewProvider =
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:166:    final chatAsync = ref.watch(chatPreviewProvider(projectId));
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:198:          return _buildDetail(context, ref, project, chatAsync, strings);
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:208:    AsyncValue<List<Message>> chatAsync,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:233:          chatAsync.when(
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:241:                    strings.chatPreviewHeader(messages.length),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:480:          strings.chatInputPlaceholder,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:502:          // "Open full chat" button
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:505:            onTap: () => context.push('/orders/$projectId/chat'),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:542:            onPressed: () => context.push('/orders/$projectId/chat'),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:543:            icon: const Icon(Icons.chat_bubble_outline, size: 20),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1229:        isCustomer ? strings.chatSenderYou : strings.chatSenderBhaiya;
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:20:import 'package:lib_core/src/models/chat_thread_patch.dart'
packages\lib_core\test\cross_tenant_integrity_test.dart:25:import 'package:lib_core/src/models/chat_thread.dart';
packages\lib_core\lib\src\locale\strings_hi.dart:142:  String get chatThreadTitle => 'सुनील भैया का कमरा';
packages\lib_core\lib\src\locale\strings_hi.dart:145:  String get chatInputPlaceholder => 'यहाँ संदेश लिखिए...';
packages\lib_core\lib\src\locale\strings_hi.dart:150:  String chatThreadTitleWithOrder(String suffix) =>
packages\lib_core\lib\src\locale\strings_hi.dart:160:  String get chatSenderYou => 'आप';
packages\lib_core\lib\src\locale\strings_hi.dart:163:  String get chatSenderBhaiya => 'सुनील भैया';
packages\lib_core\lib\src\locale\strings_hi.dart:166:  String get chatSendButton => 'भेजिए';
packages\lib_core\lib\src\locale\strings_hi.dart:169:  String get chatMessagePending => 'भेज रहे हैं...';
packages\lib_core\lib\src\locale\strings_hi.dart:568:  String chatPreviewHeader(int count) => 'बातचीत ($count)';
packages\lib_core\lib\src\locale\strings_hi.dart:578:  // ---- §20 S4.8 Shopkeeper chat reply ----
packages\lib_core\lib\src\locale\strings_en.dart:136:  String get chatThreadTitle => "Sunil-bhaiya's room";
packages\lib_core\lib\src\locale\strings_en.dart:139:  String get chatInputPlaceholder => 'Type your message here…';
packages\lib_core\lib\src\locale\strings_en.dart:144:  String chatThreadTitleWithOrder(String suffix) =>
packages\lib_core\lib\src\locale\strings_en.dart:154:  String get chatSenderYou => 'You';
packages\lib_core\lib\src\locale\strings_en.dart:157:  String get chatSenderBhaiya => 'Sunil-bhaiya';
packages\lib_core\lib\src\locale\strings_en.dart:160:  String get chatSendButton => 'Send';
packages\lib_core\lib\src\locale\strings_en.dart:163:  String get chatMessagePending => 'Sending...';
packages\lib_core\lib\src\locale\strings_en.dart:564:  String chatPreviewHeader(int count) => 'Chat ($count)';
packages\lib_core\lib\src\locale\strings_en.dart:574:  // ---- §20 S4.8 Shopkeeper chat reply ----
apps\shopkeeper_app\lib\features\dashboard\todays_task_seed.dart:46:/// Week 3 (Days 15-21): Customer interaction — chat, orders.
apps\shopkeeper_app\lib\features\dashboard\todays_task_seed.dart:152:      subtitleEn: 'Send a message in the chat thread',
packages\lib_core\lib\src\locale\strings_base.dart:178:  /// Title of the Sunil-bhaiya Ka Kamra chat thread.
packages\lib_core\lib\src\locale\strings_base.dart:179:  String get chatThreadTitle;
packages\lib_core\lib\src\locale\strings_base.dart:182:  String get chatInputPlaceholder;
packages\lib_core\lib\src\locale\strings_base.dart:190:  String chatThreadTitleWithOrder(String suffix);
packages\lib_core\lib\src\locale\strings_base.dart:199:  String get chatSenderYou;
packages\lib_core\lib\src\locale\strings_base.dart:202:  String get chatSenderBhaiya;
packages\lib_core\lib\src\locale\strings_base.dart:205:  String get chatSendButton;
packages\lib_core\lib\src\locale\strings_base.dart:208:  String get chatMessagePending;
packages\lib_core\lib\src\locale\strings_base.dart:606:  String chatPreviewHeader(int count);
packages\lib_core\lib\src\locale\strings_base.dart:621:  // §20 — S4.8 Shopkeeper chat reply (Sprint 8)
packages\lib_core\lib\src\locale\strings_base.dart:624:  /// "Propose price" button label in shopkeeper chat.
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:9:// chat unread count, udhaar summary, presence toggle, analytics tile.
apps\shopkeeper_app\lib\app.dart:5:// Real ops screens (inventory, orders, chat, udhaar, settings, absence/
apps\shopkeeper_app\lib\features\auth\role_gate.dart:9://   - beta: inventory, orders, chat, curation; no operator management/theme
apps\shopkeeper_app\lib\features\auth\role_gate.dart:10://   - munshi: orders read-only, udhaar, payments; no inventory, no chat
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:21:import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:26:/// Shopkeeper-side chat screen.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:38:    final chatAsync = ref.watch(shopkeeperChatControllerProvider(projectId));
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:56:    final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:58:    return chatAsync.when(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:75:      data: (chatState) {
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:77:        for (final msg in chatState.messages) {
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:79:              chatState.pendingMessageIds.contains(msg.messageId)
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:94:                  messages: chatState.messages,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:96:                  isLoadingOlder: chatState.isLoadingOlder,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:242:            // Step 3: Create chat Message with type voiceNote.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:243:            // B1.7 AC #4: message doc in chat thread.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:262:            // fields directly. The CF also updates the chatThread doc and
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:2:// ShopkeeperChatController — Riverpod controller for shopkeeper-side chat.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:24:/// State for the shopkeeper chat screen.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:101:    // on chat open. The Phase 7a updateMessagePreview Cloud Function
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:102:    // increments `chatThreads/{threadId}.unreadCountForShopkeeper` on
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:109:    // change in flight) does NOT block the chat from opening. The next
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:112:      final chatThreadRepo = ChatThreadRepo(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:116:      await chatThreadRepo.applyOperatorPatch(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:117:        arg, // projectId == threadId per PRD P2.4 (1:1 chat per project)
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:121:      // Never block chat open. Log via the package logger if it surfaces;
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:122:      // operator can re-open the chat to retry.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:124:      print('shopkeeper_chat_controller: unread reset failed: $e\n$stack');
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:170:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:238:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:280:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:314:        .collection('chatThreads')
packages\lib_core\lib\src\feature_flags\feature_flags.dart:37:  /// In-app chat (Sunil-bhaiya Ka Kamra). Feature-flagged per R13.
packages\lib_core\lib\src\feature_flags\feature_flags.dart:39:  static const String inAppChatEnabled = 'in_app_chat_enabled';
packages\lib_core\test\locale\strings_test.dart:67:    'chatThreadTitle': s.chatThreadTitle,
packages\lib_core\test\locale\strings_test.dart:68:    'chatInputPlaceholder': s.chatInputPlaceholder,
packages\lib_core\test\locale\strings_test.dart:71:    'chatThreadTitleWithOrder': s.chatThreadTitleWithOrder('abc123'),
packages\lib_core\test\locale\strings_test.dart:74:    'chatSenderYou': s.chatSenderYou,
packages\lib_core\test\locale\strings_test.dart:75:    'chatSenderBhaiya': s.chatSenderBhaiya,
packages\lib_core\test\locale\strings_test.dart:76:    'chatSendButton': s.chatSendButton,
packages\lib_core\test\locale\strings_test.dart:77:    'chatMessagePending': s.chatMessagePending,
packages\lib_core\test\locale\strings_test.dart:200:    'chatPreviewHeader(5)': s.chatPreviewHeader(5),
packages\lib_core\test\locale\strings_test.dart:206:    // ---- §20 S4.8 Shopkeeper chat reply ----
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:62:    /// in-app chat) may be triggered during a live customer session and
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:2:// PriceProposalBubble — renders a shopkeeper price proposal in the chat.
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:8://   AC #6: history preserved in the chat thread (messages are immutable)
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:19://   - Oxblood MUST NOT appear (binding rule #7 — chat zone)
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:30:/// Renders a price proposal message bubble in the chat.
packages\lib_core\lib\src\components\chat\chat_screen.dart:2:// ChatScreen — the full "Sunil-bhaiya Ka Kamra" chat screen.
packages\lib_core\lib\src\components\chat\chat_screen.dart:28:import 'package:lib_core/src/components/chat/chat_bubble.dart';
packages\lib_core\lib\src\components\chat\chat_screen.dart:43:/// The full chat screen with message list + input bar.
packages\lib_core\lib\src\components\chat\chat_screen.dart:49:  /// Create the chat screen.
packages\lib_core\lib\src\components\chat\chat_screen.dart:221:          widget.strings.chatInputPlaceholder,
packages\lib_core\lib\src\components\chat\chat_screen.dart:307:                  hintText: widget.strings.chatInputPlaceholder,
packages\lib_core\lib\src\components\chat\chat_barrel.dart:4://   import 'package:lib_core/src/components/chat/chat_barrel.dart';
packages\lib_core\lib\src\components\chat\chat_barrel.dart:6:export 'chat_bubble.dart';
packages\lib_core\lib\src\components\chat\chat_barrel.dart:7:export 'chat_screen.dart';
packages\lib_core\lib\src\components\chat\chat_bubble.dart:2:// ChatBubble — balance-scale layout chat message bubble.
packages\lib_core\lib\src\components\chat\chat_bubble.dart:17://   - Oxblood commit color MUST NOT appear in chat widgets (rule #7)
packages\lib_core\lib\src\components\chat\chat_bubble.dart:28:import 'package:lib_core/src/components/chat/price_proposal_bubble.dart';
packages\lib_core\lib\src\components\chat\chat_bubble.dart:42:/// A single chat bubble in the balance-scale layout.
packages\lib_core\lib\src\components\chat\chat_bubble.dart:47:  /// Create a chat bubble.
packages\lib_core\lib\src\components\chat\chat_bubble.dart:165:    final senderLabel = isCustomer ? strings.chatSenderYou : _shopkeeperLabel;
packages\lib_core\lib\src\components\chat\chat_bubble.dart:239:        return strings.chatSenderBhaiya;
packages\lib_core\lib\src\components\chat\chat_bubble.dart:241:        return strings.chatSenderYou;
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:549:                  icon: Icon(Icons.chat_bubble_outline_rounded,
apps\customer_app\lib\routes\router.dart:18://   /project/:id/chat       → CustomerChatScreen + dock
apps\customer_app\lib\routes\router.dart:36:import 'package:customer_app/features/chat/customer_chat_screen.dart';
apps\customer_app\lib\routes\router.dart:293:                    // Navigate to chat once a draft project exists.
apps\customer_app\lib\routes\router.dart:298:                      context.push('/project/$projectId/chat');
apps\customer_app\lib\routes\router.dart:591:                              context.push('/project/$projectId/chat');
apps\customer_app\lib\routes\router.dart:611:            path: '/project/:id/chat',
apps\customer_app\lib\features\chat\voice_playback_controller.dart:2:// VoicePlaybackController — P2.6: voice note playback in chat.
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:17:/// When the customer views a chat thread, marks all unread messages as read
apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:64:/// Provider for marking messages read when chat opens.
apps\customer_app\lib\features\chat\customer_chat_screen.dart:15:import 'package:customer_app/features/chat/chat_controller.dart';
apps\customer_app\lib\features\chat\customer_chat_screen.dart:16:import 'package:customer_app/features/chat/read_tracking_controller.dart';
apps\customer_app\lib\features\chat\customer_chat_screen.dart:24:/// Customer-side chat screen — wraps [ChatScreen] from lib_core with
apps\customer_app\lib\features\chat\customer_chat_screen.dart:27:  /// Create the customer chat screen.
apps\customer_app\lib\features\chat\customer_chat_screen.dart:34:  /// The project this chat thread is attached to.
apps\customer_app\lib\features\chat\customer_chat_screen.dart:52:    final chatAsync = ref.watch(chatControllerProvider(widget.projectId));
apps\customer_app\lib\features\chat\customer_chat_screen.dart:73:    final threadTitle = widget.strings.chatThreadTitleWithOrder(orderSuffix);
apps\customer_app\lib\features\chat\customer_chat_screen.dart:75:    return chatAsync.when(
apps\customer_app\lib\features\chat\customer_chat_screen.dart:96:      data: (chatState) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:100:        if (!_hasMarkedRead && chatState.messages.isNotEmpty) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:106:                  messages: chatState.messages,
apps\customer_app\lib\features\chat\customer_chat_screen.dart:113:        for (final msg in chatState.messages) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:114:          if (chatState.pendingMessageIds.contains(msg.messageId)) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:125:        for (final msg in chatState.messages) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:143:          messages: chatState.messages,
apps\customer_app\lib\features\chat\customer_chat_screen.dart:145:          isLoadingOlder: chatState.isLoadingOlder,
apps\customer_app\lib\features\chat\customer_chat_screen.dart:148:                .read(chatControllerProvider(widget.projectId).notifier)
apps\customer_app\lib\features\chat\customer_chat_screen.dart:153:                .read(chatControllerProvider(widget.projectId).notifier)
apps\customer_app\lib\features\chat\customer_chat_screen.dart:160:                .read(chatControllerProvider(widget.projectId).notifier)
apps\customer_app\lib\features\chat\chat_controller.dart:2:// ChatController — Riverpod controller for the customer-side chat.
apps\customer_app\lib\features\chat\chat_controller.dart:30:/// State for the chat screen.
apps\customer_app\lib\features\chat\chat_controller.dart:73:final chatControllerProvider =
apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:122:      // Create the chat thread document.
apps\customer_app\lib\features\chat\chat_controller.dart:147:    final chatThreadRepo = ChatThreadRepo(
apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')
apps\customer_app\lib\features\project\draft_controller.dart:292:          .collection('decision_circles')
apps\customer_app\lib\features\project\draft_list_screen.dart:36:  /// Called when user taps "talk to bhaiya" to open chat.
rg: firebase: The system cannot find the file specified. (os error 2)

 exited 1 in 897ms:
firestore.rules:70:    // were blocked from creating new drafts, chat threads, and decision
firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
firestore.rules:285:      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
firestore.rules:636:                        // shopkeeper_chat_screen.dart client write was removed
firestore.rules:729:                              // shopkeeper_chat_screen.dart; this
firestore.rules:743:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
firestore.rules:744:      // 1:1 chat per project (threadId == projectId).
firestore.rules:748:      match /chatThreads/{threadId} {
firestore.rules:756:                     (exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
firestore.rules:760:                     (!exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
firestore.rules:781:        // `unreadCountForShopkeeper` per chat_thread.dart:25.
firestore.rules:816:        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
firestore.rules:826:                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:836:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:843:                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
firestore.rules:975:      // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
firestore.rules:980:      match /decision_circles/{dcId} {
packages\lib_core\README.md:21:    │   ├── chat_thread.dart         # Sunil-bhaiya Ka Kamra thread
packages\lib_core\README.md:22:    │   ├── chat_thread_patch.dart   # Partition discipline
packages\lib_core\README.md:32:    │   ├── chat_thread_repo.dart
packages\lib_core\lib\lib_core.dart:65:export 'src/models/chat_thread.dart';
packages\lib_core\lib\lib_core.dart:77:export 'src/models/chat_thread_patch.dart';
packages\lib_core\lib\lib_core.dart:83:export 'src/repositories/chat_thread_repo.dart';
packages\lib_core\lib\lib_core.dart:96:export 'src/components/chat/chat_barrel.dart';
packages\lib_core\test\components\chat_bubble_test.dart:12://   8. No oxblood commit color in chat bubbles (binding rule #7)
packages\lib_core\test\components\chat_bubble_test.dart:19:import 'package:lib_core/src/components/chat/chat_bubble.dart';
packages\lib_core\test\components\chat_bubble_test.dart:268:    testWidgets('no oxblood commit color in chat bubble (binding rule #7)',
packages\lib_core\test\components\chat_bubble_test.dart:310:        reason: 'Oxblood commit color must not appear in chat widgets',
packages\lib_core\test\components\chat_bubble_test.dart:358:  group('AppStrings new chat keys', () {
packages\lib_core\test\components\chat_bubble_test.dart:359:    test('Hindi strings have all required chat keys', () {
packages\lib_core\test\components\chat_bubble_test.dart:363:      expect(hi.chatSenderYou, 'आप');
packages\lib_core\test\components\chat_bubble_test.dart:364:      expect(hi.chatSenderBhaiya, 'सुनील भैया');
packages\lib_core\test\components\chat_bubble_test.dart:366:        hi.chatThreadTitleWithOrder('A3F'),
packages\lib_core\test\components\chat_bubble_test.dart:369:      expect(hi.chatSendButton, 'भेजिए');
packages\lib_core\test\components\chat_bubble_test.dart:370:      expect(hi.chatMessagePending, 'भेज रहे हैं...');
packages\lib_core\test\components\chat_bubble_test.dart:373:    test('English strings have all required chat keys', () {
packages\lib_core\test\components\chat_bubble_test.dart:377:      expect(en.chatSenderYou, 'You');
packages\lib_core\test\components\chat_bubble_test.dart:378:      expect(en.chatSenderBhaiya, 'Sunil-bhaiya');
packages\lib_core\test\components\chat_bubble_test.dart:380:        en.chatThreadTitleWithOrder('A3F'),
packages\lib_core\test\components\chat_bubble_test.dart:383:      expect(en.chatSendButton, 'Send');
packages\lib_core\test\components\chat_bubble_test.dart:384:      expect(en.chatMessagePending, 'Sending...');
packages\lib_core\test\components\chat_bubble_test.dart:430:        hi.chatSenderYou,
packages\lib_core\test\components\chat_bubble_test.dart:431:        hi.chatSenderBhaiya,
packages\lib_core\test\components\chat_bubble_test.dart:432:        hi.chatThreadTitleWithOrder('X'),
packages\lib_core\test\components\chat_bubble_test.dart:433:        hi.chatSendButton,
packages\lib_core\test\components\chat_bubble_test.dart:434:        hi.chatMessagePending,
packages\lib_core\test\components\chat_bubble_test.dart:439:        en.chatSenderYou,
packages\lib_core\test\components\chat_bubble_test.dart:440:        en.chatSenderBhaiya,
packages\lib_core\test\components\chat_bubble_test.dart:441:        en.chatThreadTitleWithOrder('X'),
packages\lib_core\test\components\chat_bubble_test.dart:442:        en.chatSendButton,
packages\lib_core\test\components\chat_bubble_test.dart:443:        en.chatMessagePending,
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:104:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:133:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:190:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:235:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:311:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:353:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:409:      // is the core real-time-chat invariant callers depend on.
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:417:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:471:              'chat UI',
apps\shopkeeper_app\lib\routes\router.dart:29:import '../features/chat/shopkeeper_chat_screen.dart';
apps\shopkeeper_app\lib\routes\router.dart:117:              // S4.8 — Shopkeeper chat
apps\shopkeeper_app\lib\routes\router.dart:119:                path: 'chat',
packages\lib_core\lib\src\adapters\auth_provider.dart:189:///   3. Run any state migration (Decision Circle / Project draft / chat
packages\lib_core\lib\src\adapters\auth_provider.dart:276:  /// Circle membership, and chat history survive the upgrade (SAD §4 Flow 1).
packages\lib_core\lib\src\theme\shop_theme_tokens.dart:59:    /// Used in the Shopkeeper Presence Dock + chat thread sender label.
packages\lib_core\lib\src\models\project.dart:123:    /// System-owned. Short preview of the most recent chat message for
packages\lib_core\lib\src\models\voice_note.dart:6:// SKU detail, B1.7 chat reply, B1.8 greeting update, B1.10 away banner)
packages\lib_core\lib\src\models\voice_note.dart:26:  /// Attached to a Project — shopkeeper's voice reply in a Project chat
packages\lib_core\lib\src\models\voice_note.dart:33:  /// this customer (stored in customer_memory). Not a chat message.
packages\lib_core\lib\src\models\chat_thread_patch.dart:15:part 'chat_thread_patch.freezed.dart';
packages\lib_core\lib\src\models\operator.dart:33:///     capture, day-to-day chat replies. ~60% of daily ops volume.
packages\lib_core\lib\src\models\project_patch.dart:22:// The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:20://      to migrate Decision Circle membership + Project drafts + chat
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:265:      // chat thread participation via the joinDecisionCircle Cloud
packages\lib_core\lib\src\models\message.dart:2:// Message — Freezed model for chat messages in the Sunil-bhaiya Ka Kamra
packages\lib_core\lib\src\models\message.dart:4://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
packages\lib_core\lib\src\models\message.dart:24:  /// Played inline in the chat UI via the bundled VoiceNotePlayer widget.
packages\lib_core\lib\src\models\message.dart:62:  /// native, handles inventory entry, photo capture, day-to-day chat
packages\lib_core\lib\src\models\message.dart:113:    /// Stored so the chat UI can render the waveform without fetching the
packages\lib_core\lib\src\models\line_item.dart:21:    /// in the chat thread. When set, this overrides [unitPriceInr] for
apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:34:/// Shared voice recorder widget. Used by B1.6 (SKU) and B1.7 (chat).
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.
packages\lib_core\lib\src\adapters\comms_channel.dart:6:// (Firestore real-time chat, the "Sunil-bhaiya Ka Kamra" thread) can be
packages\lib_core\lib\src\adapters\comms_channel.dart:8:// or chat screen code.
packages\lib_core\lib\src\adapters\comms_channel.dart:18://   - FirestoreConversationHandle → navigate to in-app chat screen
packages\lib_core\lib\src\adapters\comms_channel.dart:22:// eats Firestore chat in production, flipping the `comms_channel_strategy`
packages\lib_core\lib\src\adapters\comms_channel.dart:36:/// decide whether to render in-app chat or launch an external URL.
packages\lib_core\lib\src\adapters\comms_channel.dart:52:/// In-app Firestore chat handle — the default backend. The UI layer opens
packages\lib_core\lib\src\adapters\comms_channel.dart:53:/// the bundled chat screen and calls [CommsChannel.sendText] /
packages\lib_core\lib\src\adapters\comms_channel.dart:163:  /// the concrete type to branch between in-app chat and external launcher.
packages\lib_core\lib\src\adapters\comms_channel.dart:172:  /// `shops/{shopId}/chatThreads/{projectId}/messages/{messageId}` and
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:5://   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:48:  /// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:49:  /// Note: the deployed Firestore rules use `chatThreads` (camelCase) per
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:51:  /// permission-denied once rules are deployed for chat.
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:        .collection('chatThreads')
packages\lib_core\lib\src\adapters\comms_channel_factory.dart:26:  /// Default — in-app Firestore real-time chat (the Sunil-bhaiya Ka Kamra
packages\lib_core\lib\src\adapters\comms_channel_factory.dart:31:  /// Activated when in-app chat loses to WhatsApp habituation (measured in
packages\lib_core\lib\src\repositories\voice_note_repo.dart:16://   - PRD B1.7 (shopkeeper records voice note in Project chat)
packages\lib_core\lib\src\adapters\media_store.dart:25:/// (inline playback in chat + SKU detail) is distinct from catalog browsing.
packages\lib_core\lib\src\adapters\media_store.dart:231:  /// playback in the customer app chat screen and SKU detail screen.
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:6:// scenario is: WhatsApp "eats" the in-app Firestore chat (customers
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:8:// the bundled chat screen), at which point Yugma Dukaan pivots to treat
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:9:// its ops app as a WhatsApp-orchestration overlay instead of a chat app.
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:94:    // user action (tap to open external chat), not a background listener.
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:11:import '../models/chat_thread.dart';
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:12:import '../models/chat_thread_patch.dart';
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:29:      .collection('chatThreads');
apps\marketing_site\src\pages\privacy.astro:60:      <h3>2.4 Voice notes in chat</h3>
apps\marketing_site\src\pages\privacy.astro:61:      <p>If you send a voice note in the chat, the audio file is stored in Firebase Storage (Google Cloud, <code>asia-south1</code> region, India). It is accessible only to you and the shopkeeper you are chatting with. It is not shared with third parties.</p>
packages\lib_core\lib\src\models\chat_thread.dart:2:// ChatThread — Freezed model for /shops/{shopId}/chatThreads/{threadId}.
packages\lib_core\lib\src\models\chat_thread.dart:9:part 'chat_thread.freezed.dart';
packages\lib_core\lib\src\models\chat_thread.dart:10:part 'chat_thread.g.dart';
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:6://          chat preview, action buttons
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:9://   AC #4: Chat thread expand opens full chat (S4.8)
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:101:/// Provider for chat preview messages (last 10).
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:104:final chatPreviewProvider =
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:166:    final chatAsync = ref.watch(chatPreviewProvider(projectId));
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:198:          return _buildDetail(context, ref, project, chatAsync, strings);
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:208:    AsyncValue<List<Message>> chatAsync,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:233:          chatAsync.when(
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:241:                    strings.chatPreviewHeader(messages.length),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:480:          strings.chatInputPlaceholder,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:502:          // "Open full chat" button
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:505:            onTap: () => context.push('/orders/$projectId/chat'),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:542:            onPressed: () => context.push('/orders/$projectId/chat'),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:543:            icon: const Icon(Icons.chat_bubble_outline, size: 20),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1229:        isCustomer ? strings.chatSenderYou : strings.chatSenderBhaiya;
packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:20:import 'package:lib_core/src/models/chat_thread_patch.dart'
packages\lib_core\test\cross_tenant_integrity_test.dart:25:import 'package:lib_core/src/models/chat_thread.dart';
packages\lib_core\lib\src\locale\strings_hi.dart:142:  String get chatThreadTitle => 'सुनील भैया का कमरा';
packages\lib_core\lib\src\locale\strings_hi.dart:145:  String get chatInputPlaceholder => 'यहाँ संदेश लिखिए...';
packages\lib_core\lib\src\locale\strings_hi.dart:150:  String chatThreadTitleWithOrder(String suffix) =>
packages\lib_core\lib\src\locale\strings_hi.dart:160:  String get chatSenderYou => 'आप';
packages\lib_core\lib\src\locale\strings_hi.dart:163:  String get chatSenderBhaiya => 'सुनील भैया';
packages\lib_core\lib\src\locale\strings_hi.dart:166:  String get chatSendButton => 'भेजिए';
packages\lib_core\lib\src\locale\strings_hi.dart:169:  String get chatMessagePending => 'भेज रहे हैं...';
packages\lib_core\lib\src\locale\strings_hi.dart:568:  String chatPreviewHeader(int count) => 'बातचीत ($count)';
packages\lib_core\lib\src\locale\strings_hi.dart:578:  // ---- §20 S4.8 Shopkeeper chat reply ----
packages\lib_core\lib\src\locale\strings_en.dart:136:  String get chatThreadTitle => "Sunil-bhaiya's room";
packages\lib_core\lib\src\locale\strings_en.dart:139:  String get chatInputPlaceholder => 'Type your message here…';
packages\lib_core\lib\src\locale\strings_en.dart:144:  String chatThreadTitleWithOrder(String suffix) =>
packages\lib_core\lib\src\locale\strings_en.dart:154:  String get chatSenderYou => 'You';
packages\lib_core\lib\src\locale\strings_en.dart:157:  String get chatSenderBhaiya => 'Sunil-bhaiya';
packages\lib_core\lib\src\locale\strings_en.dart:160:  String get chatSendButton => 'Send';
packages\lib_core\lib\src\locale\strings_en.dart:163:  String get chatMessagePending => 'Sending...';
packages\lib_core\lib\src\locale\strings_en.dart:564:  String chatPreviewHeader(int count) => 'Chat ($count)';
packages\lib_core\lib\src\locale\strings_en.dart:574:  // ---- §20 S4.8 Shopkeeper chat reply ----
apps\shopkeeper_app\lib\features\dashboard\todays_task_seed.dart:46:/// Week 3 (Days 15-21): Customer interaction — chat, orders.
apps\shopkeeper_app\lib\features\dashboard\todays_task_seed.dart:152:      subtitleEn: 'Send a message in the chat thread',
packages\lib_core\lib\src\locale\strings_base.dart:178:  /// Title of the Sunil-bhaiya Ka Kamra chat thread.
packages\lib_core\lib\src\locale\strings_base.dart:179:  String get chatThreadTitle;
packages\lib_core\lib\src\locale\strings_base.dart:182:  String get chatInputPlaceholder;
packages\lib_core\lib\src\locale\strings_base.dart:190:  String chatThreadTitleWithOrder(String suffix);
packages\lib_core\lib\src\locale\strings_base.dart:199:  String get chatSenderYou;
packages\lib_core\lib\src\locale\strings_base.dart:202:  String get chatSenderBhaiya;
packages\lib_core\lib\src\locale\strings_base.dart:205:  String get chatSendButton;
packages\lib_core\lib\src\locale\strings_base.dart:208:  String get chatMessagePending;
packages\lib_core\lib\src\locale\strings_base.dart:606:  String chatPreviewHeader(int count);
packages\lib_core\lib\src\locale\strings_base.dart:621:  // §20 — S4.8 Shopkeeper chat reply (Sprint 8)
packages\lib_core\lib\src\locale\strings_base.dart:624:  /// "Propose price" button label in shopkeeper chat.
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:9:// chat unread count, udhaar summary, presence toggle, analytics tile.
apps\shopkeeper_app\lib\app.dart:5:// Real ops screens (inventory, orders, chat, udhaar, settings, absence/
apps\shopkeeper_app\lib\features\auth\role_gate.dart:9://   - beta: inventory, orders, chat, curation; no operator management/theme
apps\shopkeeper_app\lib\features\auth\role_gate.dart:10://   - munshi: orders read-only, udhaar, payments; no inventory, no chat
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:21:import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:26:/// Shopkeeper-side chat screen.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:38:    final chatAsync = ref.watch(shopkeeperChatControllerProvider(projectId));
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:56:    final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:58:    return chatAsync.when(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:75:      data: (chatState) {
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:77:        for (final msg in chatState.messages) {
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:79:              chatState.pendingMessageIds.contains(msg.messageId)
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:94:                  messages: chatState.messages,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:96:                  isLoadingOlder: chatState.isLoadingOlder,
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:242:            // Step 3: Create chat Message with type voiceNote.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:243:            // B1.7 AC #4: message doc in chat thread.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:262:            // fields directly. The CF also updates the chatThread doc and
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:2:// ShopkeeperChatController — Riverpod controller for shopkeeper-side chat.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:24:/// State for the shopkeeper chat screen.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:101:    // on chat open. The Phase 7a updateMessagePreview Cloud Function
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:102:    // increments `chatThreads/{threadId}.unreadCountForShopkeeper` on
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:109:    // change in flight) does NOT block the chat from opening. The next
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:112:      final chatThreadRepo = ChatThreadRepo(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:116:      await chatThreadRepo.applyOperatorPatch(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:117:        arg, // projectId == threadId per PRD P2.4 (1:1 chat per project)
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:121:      // Never block chat open. Log via the package logger if it surfaces;
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:122:      // operator can re-open the chat to retry.
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:124:      print('shopkeeper_chat_controller: unread reset failed: $e\n$stack');
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:170:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:238:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:280:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:314:        .collection('chatThreads')
packages\lib_core\lib\src\feature_flags\feature_flags.dart:37:  /// In-app chat (Sunil-bhaiya Ka Kamra). Feature-flagged per R13.
packages\lib_core\lib\src\feature_flags\feature_flags.dart:39:  static const String inAppChatEnabled = 'in_app_chat_enabled';
packages\lib_core\test\locale\strings_test.dart:67:    'chatThreadTitle': s.chatThreadTitle,
packages\lib_core\test\locale\strings_test.dart:68:    'chatInputPlaceholder': s.chatInputPlaceholder,
packages\lib_core\test\locale\strings_test.dart:71:    'chatThreadTitleWithOrder': s.chatThreadTitleWithOrder('abc123'),
packages\lib_core\test\locale\strings_test.dart:74:    'chatSenderYou': s.chatSenderYou,
packages\lib_core\test\locale\strings_test.dart:75:    'chatSenderBhaiya': s.chatSenderBhaiya,
packages\lib_core\test\locale\strings_test.dart:76:    'chatSendButton': s.chatSendButton,
packages\lib_core\test\locale\strings_test.dart:77:    'chatMessagePending': s.chatMessagePending,
packages\lib_core\test\locale\strings_test.dart:200:    'chatPreviewHeader(5)': s.chatPreviewHeader(5),
packages\lib_core\test\locale\strings_test.dart:206:    // ---- §20 S4.8 Shopkeeper chat reply ----
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:62:    /// in-app chat) may be triggered during a live customer session and
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:2:// PriceProposalBubble — renders a shopkeeper price proposal in the chat.
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:8://   AC #6: history preserved in the chat thread (messages are immutable)
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:19://   - Oxblood MUST NOT appear (binding rule #7 — chat zone)
packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart:30:/// Renders a price proposal message bubble in the chat.
packages\lib_core\lib\src\components\chat\chat_screen.dart:2:// ChatScreen — the full "Sunil-bhaiya Ka Kamra" chat screen.
packages\lib_core\lib\src\components\chat\chat_screen.dart:28:import 'package:lib_core/src/components/chat/chat_bubble.dart';
packages\lib_core\lib\src\components\chat\chat_screen.dart:43:/// The full chat screen with message list + input bar.
packages\lib_core\lib\src\components\chat\chat_screen.dart:49:  /// Create the chat screen.
packages\lib_core\lib\src\components\chat\chat_screen.dart:221:          widget.strings.chatInputPlaceholder,
packages\lib_core\lib\src\components\chat\chat_screen.dart:307:                  hintText: widget.strings.chatInputPlaceholder,
packages\lib_core\lib\src\components\chat\chat_barrel.dart:4://   import 'package:lib_core/src/components/chat/chat_barrel.dart';
packages\lib_core\lib\src\components\chat\chat_barrel.dart:6:export 'chat_bubble.dart';
packages\lib_core\lib\src\components\chat\chat_barrel.dart:7:export 'chat_screen.dart';
packages\lib_core\lib\src\components\chat\chat_bubble.dart:2:// ChatBubble — balance-scale layout chat message bubble.
packages\lib_core\lib\src\components\chat\chat_bubble.dart:17://   - Oxblood commit color MUST NOT appear in chat widgets (rule #7)
packages\lib_core\lib\src\components\chat\chat_bubble.dart:28:import 'package:lib_core/src/components/chat/price_proposal_bubble.dart';
packages\lib_core\lib\src\components\chat\chat_bubble.dart:42:/// A single chat bubble in the balance-scale layout.
packages\lib_core\lib\src\components\chat\chat_bubble.dart:47:  /// Create a chat bubble.
packages\lib_core\lib\src\components\chat\chat_bubble.dart:165:    final senderLabel = isCustomer ? strings.chatSenderYou : _shopkeeperLabel;
packages\lib_core\lib\src\components\chat\chat_bubble.dart:239:        return strings.chatSenderBhaiya;
packages\lib_core\lib\src\components\chat\chat_bubble.dart:241:        return strings.chatSenderYou;
packages\lib_core\lib\src\components\browse\sku_detail_card.dart:549:                  icon: Icon(Icons.chat_bubble_outline_rounded,
apps\customer_app\lib\routes\router.dart:18://   /project/:id/chat       → CustomerChatScreen + dock
apps\customer_app\lib\routes\router.dart:36:import 'package:customer_app/features/chat/customer_chat_screen.dart';
apps\customer_app\lib\routes\router.dart:293:                    // Navigate to chat once a draft project exists.
apps\customer_app\lib\routes\router.dart:298:                      context.push('/project/$projectId/chat');
apps\customer_app\lib\routes\router.dart:591:                              context.push('/project/$projectId/chat');
apps\customer_app\lib\routes\router.dart:611:            path: '/project/:id/chat',
apps\customer_app\lib\features\chat\voice_playback_controller.dart:2:// VoicePlaybackController — P2.6: voice note playback in chat.
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:17:/// When the customer views a chat thread, marks all unread messages as read
apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:64:/// Provider for marking messages read when chat opens.
apps\customer_app\lib\features\chat\customer_chat_screen.dart:15:import 'package:customer_app/features/chat/chat_controller.dart';
apps\customer_app\lib\features\chat\customer_chat_screen.dart:16:import 'package:customer_app/features/chat/read_tracking_controller.dart';
apps\customer_app\lib\features\chat\customer_chat_screen.dart:24:/// Customer-side chat screen — wraps [ChatScreen] from lib_core with
apps\customer_app\lib\features\chat\customer_chat_screen.dart:27:  /// Create the customer chat screen.
apps\customer_app\lib\features\chat\customer_chat_screen.dart:34:  /// The project this chat thread is attached to.
apps\customer_app\lib\features\chat\customer_chat_screen.dart:52:    final chatAsync = ref.watch(chatControllerProvider(widget.projectId));
apps\customer_app\lib\features\chat\customer_chat_screen.dart:73:    final threadTitle = widget.strings.chatThreadTitleWithOrder(orderSuffix);
apps\customer_app\lib\features\chat\customer_chat_screen.dart:75:    return chatAsync.when(
apps\customer_app\lib\features\chat\customer_chat_screen.dart:96:      data: (chatState) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:100:        if (!_hasMarkedRead && chatState.messages.isNotEmpty) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:106:                  messages: chatState.messages,
apps\customer_app\lib\features\chat\customer_chat_screen.dart:113:        for (final msg in chatState.messages) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:114:          if (chatState.pendingMessageIds.contains(msg.messageId)) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:125:        for (final msg in chatState.messages) {
apps\customer_app\lib\features\chat\customer_chat_screen.dart:143:          messages: chatState.messages,
apps\customer_app\lib\features\chat\customer_chat_screen.dart:145:          isLoadingOlder: chatState.isLoadingOlder,
apps\customer_app\lib\features\chat\customer_chat_screen.dart:148:                .read(chatControllerProvider(widget.projectId).notifier)
apps\customer_app\lib\features\chat\customer_chat_screen.dart:153:                .read(chatControllerProvider(widget.projectId).notifier)
apps\customer_app\lib\features\chat\customer_chat_screen.dart:160:                .read(chatControllerProvider(widget.projectId).notifier)
apps\customer_app\lib\features\chat\chat_controller.dart:2:// ChatController — Riverpod controller for the customer-side chat.
apps\customer_app\lib\features\chat\chat_controller.dart:30:/// State for the chat screen.
apps\customer_app\lib\features\chat\chat_controller.dart:73:final chatControllerProvider =
apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:122:      // Create the chat thread document.
apps\customer_app\lib\features\chat\chat_controller.dart:147:    final chatThreadRepo = ChatThreadRepo(
apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')
apps\customer_app\lib\features\project\draft_controller.dart:292:          .collection('decision_circles')
apps\customer_app\lib\features\project\draft_list_screen.dart:36:  /// Called when user taps "talk to bhaiya" to open chat.
rg: firebase: The system cannot find the file specified. (os error 2)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/chat/chat_controller.dart -TotalCount 520' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1132ms:
// =============================================================================
// ChatController â€” Riverpod controller for the customer-side chat.
//
// Responsibilities:
//   1. Ensure ChatThread document exists for the project (create if missing)
//   2. Listen to real-time Firestore message stream (P2.4 AC #8)
//   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
//   4. Paginate older messages â€” limit(20), infinite scroll (P2.4 AC #4)
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadParticipantPatch ONLY
//   - Message documents are written directly (immutable after create per SAD Â§6)
//
// Per P2.5 AC #4:
//   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
//   - These are system-owned fields â€” in v1 the Cloud Function handles them.
//     The controller writes the Message only; the Cloud Function triggers
//     on new messages to update the Project and ChatThread system fields.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

/// State for the chat screen.
class ChatState {
  const ChatState({
    required this.messages,
    required this.pendingMessageIds,
    required this.thread,
    this.isLoadingOlder = false,
    this.hasOlderMessages = true,
  });

  /// All messages currently visible, ordered oldest-to-newest.
  final List<Message> messages;

  /// Message IDs that are pending Firestore confirmation (optimistic UI).
  final Set<String> pendingMessageIds;

  /// The ChatThread document, or null if not yet created.
  final ChatThread? thread;

  /// True while fetching older messages for pagination.
  final bool isLoadingOlder;

  /// False once we've loaded all messages (no more pagination).
  final bool hasOlderMessages;

  ChatState copyWith({
    List<Message>? messages,
    Set<String>? pendingMessageIds,
    ChatThread? thread,
    bool? isLoadingOlder,
    bool? hasOlderMessages,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
      thread: thread ?? this.thread,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
    );
  }
}

/// Family provider â€” one controller per projectId.
final chatControllerProvider =
    AsyncNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  ChatController.new,
);

class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
  static final Logger _log = Logger('ChatController');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;

  /// CR #2: lock to prevent double-tap on Accept button.
  bool _acceptingProposal = false;

  String get _projectId => arg;

  @override
  Future<ChatState> build(String arg) async {
    ref.onDispose(() {
      _messagesSub?.cancel();
    });

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      return const ChatState(
        messages: [],
        pendingMessageIds: {},
        thread: null,
      );
    }

    // Ensure ChatThread exists (create if missing).
    final threadRef = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId);

    final threadSnap = await threadRef.get();
    ChatThread? thread;

    if (threadSnap.exists) {
      thread = ChatThread.fromJson(<String, dynamic>{
        ...threadSnap.data()!,
        'threadId': _projectId,
      });
    } else {
      // Create the chat thread document.
      final threadData = <String, dynamic>{
        'threadId': _projectId,
        'shopId': shopId,
        'projectId': _projectId,
        'customerUid': user.uid,
        'customerDisplayName': user.displayName ?? '',
        'participantUids': [user.uid],
        'createdAt': FieldValue.serverTimestamp(),
        'unreadCountForCustomer': 0,
        'unreadCountForShopkeeper': 0,
      };
      await threadRef.set(threadData);
      thread = ChatThread(
        threadId: _projectId,
        shopId: shopId,
        projectId: _projectId,
        customerUid: user.uid,
        customerDisplayName: user.displayName ?? '',
        participantUids: [user.uid],
        createdAt: DateTime.now(),
      );
    }

    // Reset customer unread count on open.
    final chatThreadRepo = ChatThreadRepo(
      firestore: firestore,
      shopIdProvider: ShopIdProvider(shopId),
    );
    await chatThreadRepo.applyParticipantPatch(
      _projectId,
      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
    );

    // Start listening to messages in real-time.
    _startMessageListener(firestore, shopId);

    // Fetch initial batch of messages.
    final initialMessages = await _fetchMessages(firestore, shopId);

    return ChatState(
      messages: initialMessages,
      pendingMessageIds: const {},
      thread: thread,
      hasOlderMessages: initialMessages.length >= 20,
    );
  }

  /// Send a text message with optimistic UI.
  Future<void> sendText(String text) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    // Optimistic message â€” appears immediately with pending status.
    final optimisticMessage = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: MessageAuthorRole.customer,
      type: MessageType.text,
      sentAt: now,
      textBody: text,
    );

    // Update state optimistically.
    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimisticMessage],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    // Write to Firestore.
    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': 'customer',
        'type': 'text',
        'sentAt': FieldValue.serverTimestamp(),
        'textBody': text,
        'readByUids': <String>[],
      });

      // Mark as delivered â€” remove from pending.
      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
    } catch (_) {
      // On failure, the optimistic message stays with pending status.
      // The real-time listener will eventually reconcile if the write
      // succeeds on retry. For now, the clock icon remains visible.
    }
  }

  /// C3.3: Accept a price proposal.
  ///
  /// 1. Reads the proposal message to get proposedPrice + lineItemId
  /// 2. Updates the target LineItem's finalPrice in the Project document
  /// 3. Recomputes totalAmount atomically
  /// 4. Sends a system message confirming acceptance
  ///
  /// The write to lineItems + totalAmount is a direct Firestore update
  /// (same pattern as DraftController._updateDraftLineItems) â€” security rules
  /// allow customer writes to these fields when state in ['draft', 'negotiating'].
  ///
  /// CR #1: wrapped in try/catch for error handling.
  /// CR #2: double-tap guard via _acceptingProposal lock.
  /// CR #6: system message uses AppStrings (locale-resolved) + INR formatting.
  /// CR #8: invalidates draftControllerProvider after success.
  /// CR #9: aborts if target lineItemId not found in project.
  Future<void> acceptPriceProposal(String messageId) async {
    // CR #2: prevent double-tap.
    if (_acceptingProposal) return;
    _acceptingProposal = true;

    try {
      final current = state.valueOrNull;
      if (current == null) return;

      // Find the proposal message.
      final proposalMsg = current.messages
          .where((m) => m.messageId == messageId && m.isPriceProposal)
          .firstOrNull;
      if (proposalMsg == null) return;

      final proposedPrice = proposalMsg.proposedPrice!;
      final targetLineItemId = proposalMsg.lineItemId!;

      final shopId = ref.read(shopIdProviderProvider).shopId;
      final firestore = FirebaseFirestore.instance;
      final authProvider = ref.read(authProviderInstanceProvider);
      final user = authProvider.currentUser;
      if (user == null) return;

      final projectRef = firestore
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(_projectId);

      // Atomic update: read line items, set finalPrice, recompute total.
      var lineItemNotFound = false;
      await firestore.runTransaction((txn) async {
        final snap = await txn.get(projectRef);
        if (!snap.exists) return;

        final data = snap.data()!;
        final currentState = data['state'] as String?;

        // Only allow acceptance in draft or negotiating state.
        if (currentState != 'draft' && currentState != 'negotiating') return;

        final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
        final updatedItems = <Map<String, dynamic>>[];
        String? skuName;
        var totalAmount = 0;
        var lineItemFound = false;

        for (final raw in rawItems) {
          final item = Map<String, dynamic>.from(raw as Map);
          if (item['lineItemId'] == targetLineItemId) {
            item['finalPrice'] = proposedPrice;
            skuName = item['skuName'] as String?;
            lineItemFound = true;
          }
          // Recompute using finalPrice if set, otherwise unitPriceInr.
          final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
              (item['unitPriceInr'] as num?)?.toInt() ??
              0;
          final qty = (item['quantity'] as num?)?.toInt() ?? 1;
          totalAmount += effectivePrice * qty;
          updatedItems.add(item);
        }

        // CR #9: abort if the target line item was not found (e.g., removed).
        if (!lineItemFound) {
          _log.warning(
            'acceptPriceProposal: lineItemId=$targetLineItemId not found '
            'in project=$_projectId â€” aborting',
          );
          lineItemNotFound = true;
          return;
        }

        txn.update(projectRef, {
          'lineItems': updatedItems,
          'totalAmount': totalAmount,
          'state': 'negotiating',
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Send a system message confirming the acceptance (AC #6).
        // CR #6: use locale-resolved string with INR formatting.
        final sysMsgRef = firestore
            .collection('shops')
            .doc(shopId)
            .collection('chatThreads')
            .doc(_projectId)
            .collection('messages')
            .doc();

        txn.set(sysMsgRef, {
          'messageId': sysMsgRef.id,
          'shopId': shopId,
          'threadId': _projectId,
          'projectId': _projectId,
          'authorUid': user.uid,
          'authorRole': 'system',
          'type': 'system',
          'sentAt': FieldValue.serverTimestamp(),
          // Hindi source-of-truth for system messages (persisted in Firestore,
          // not locale-switched at render time).
          'textBody':
              'â‚¹${formatInr(proposedPrice)} à¤ªà¤° ${skuName ?? ''} à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†',
          'readByUids': <String>[],
        });
      });

      // Surface error to UI if the line item was removed while proposal
      // was pending (race condition between shopkeeper and customer).
      if (lineItemNotFound) {
        _log.warning('acceptPriceProposal: surfacing lineItemNotFound to UI');
        throw Exception('lineItemNotFound:$targetLineItemId');
      }

      // CR #8: invalidate draft controller so isAccepted updates.
      ref.invalidate(draftControllerProvider);

      _log.info('price proposal accepted: messageId=$messageId');
    } catch (e) {
      // CR #1: log the error. The Accept button remains enabled so the user
      // can retry. Emit a warning-level log for Crashlytics breadcrumbs.
      _log.warning('acceptPriceProposal failed: $e');
      Observability.crashlytics.log('acceptPriceProposal failed: $e');
    } finally {
      _acceptingProposal = false;
    }
  }

  /// Load older messages (pagination â€” infinite scroll upward).
  Future<void> loadOlderMessages() async {
    final current = state.valueOrNull;
    if (current == null ||
        current.isLoadingOlder ||
        !current.hasOlderMessages) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingOlder: true));

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final oldestMessage =
        current.messages.isNotEmpty ? current.messages.first : null;

    Query<Map<String, dynamic>> query = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20);

    if (oldestMessage != null) {
      query = query.startAfter([oldestMessage.sentAt.toIso8601String()]);
    }

    final snap = await query.get();
    final olderMessages = snap.docs.map((doc) {
      return Message.fromJson(<String, dynamic>{
        ...doc.data(),
        'messageId': doc.id,
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    final merged = [...olderMessages, ...current.messages];

    state = AsyncData(current.copyWith(
      messages: merged,
      isLoadingOlder: false,
      hasOlderMessages: snap.docs.length >= 20,
    ));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<Message>> _fetchMessages(
    FirebaseFirestore firestore,
    String shopId,
  ) async {
    final snap = await firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20)
        .get();

    final messages = snap.docs.map((doc) {
      return Message.fromJson(<String, dynamic>{
        ...doc.data(),
        'messageId': doc.id,
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return messages;
  }

  void _startMessageListener(
    FirebaseFirestore firestore,
    String shopId,
  ) {
    _messagesSub?.cancel();
    _messagesSub = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt')
        .limitToLast(20)
        .snapshots()
        .listen((snap) {
      final messages = snap.docs.map((doc) {
        return Message.fromJson(<String, dynamic>{
          ...doc.data(),
          'messageId': doc.id,
        });
      }).toList();

      final current = state.valueOrNull;
      if (current == null) return;

      // Reconcile: keep older messages from pagination, update recent 20.
      final olderMessages = current.messages
          .where((m) =>
              !messages.any((rm) => rm.messageId == m.messageId) &&
              !current.pendingMessageIds.contains(m.messageId))
          .toList();

      // Remove confirmed messages from pending set.
      final confirmedIds = messages.map((m) => m.messageId).toSet();
      final newPending = current.pendingMessageIds
          .where((id) => !confirmedIds.contains(id))
          .toSet();

      // Keep pending optimistic messages that haven't been confirmed yet.
      final pendingMessages = current.messages
          .where((m) => newPending.contains(m.messageId))
          .toList();

      final merged = [...olderMessages, ...messages, ...pendingMessages];

      state = AsyncData(current.copyWith(
        messages: merged,
        pendingMessageIds: newPending,
      ));
    });
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules -TotalCount 860 | Select-Object -Skip 720 -First 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1028ms:
                              'updatedAt'
                              // Phase 7c: lastMessagePreview / lastMessageAt
                              // REMOVED from the operator allowlist. Those
                              // fields are now system-owned and written
                              // exclusively by the updateMessagePreview
                              // Cloud Function via the Admin SDK (which
                              // bypasses rules). PR 7a added the CF; PR 7b
                              // removed the last client-side write in
                              // shopkeeper_chat_screen.dart; this
                              // tightening locks the rule layer to match
                              // the new client trust surface.
                            ]))
                      );

        // Customers can delete their own DRAFT projects (removing last item).
        // Non-draft projects are never deleted (audit trail requirement).
        allow delete: if isSignedIn()
                      && resource.data.customerUid == request.auth.uid
                      && resource.data.state == 'draft';
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
      // 1:1 chat per project (threadId == projectId).
      // Metadata doc: participantUids, unread counts, last message preview.
      // ---------------------------------------------------------------------

      match /chatThreads/{threadId} {
        // Read: customer reads their own thread via customerUid match (works for
        // anonymous users who have no shopId claim); operators read all threads
        // in their shop via isShopOperator (which checks the shopId token claim).
        // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
        // able to read shop A's threads before this fix.
        allow get: if isSignedIn()
                   && (
                     (exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
                      && (resource.data.customerUid == request.auth.uid
                          || isShopOperator(shopId)))
                     ||
                     (!exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
                      && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(threadId))
                      && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(threadId)).data.customerUid == request.auth.uid)
                   );
        allow list: if isSignedIn() && isShopOperator(shopId);

        // Create: thread owner must be the caller; cross-shop callers blocked.
        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && shopIsWritable(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && callerShopMatchesOrUnset(shopId);

        // Update: participants may update metadata fields only â€” split
        // by actor so each side can only mutate its OWN unread counter.
        // shopId / customerUid / threadId are ownership fields â€” never
        // in any branch's allowlist.
        //
        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
        // (phantom â€” no model attribute, no callers) to the canonical
        // `unreadCountForShopkeeper` per chat_thread.dart:25.
        //
        // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
        // shared allowlist let the thread customer write
        // `unreadCountForShopkeeper` (the operator-owned counter), which
        // would have allowed customers to spoof / clear the shopkeeper
        // unread badge. Now:
        //   - customer (resource.data.customerUid == auth.uid)
        //     may write only `unreadCountForCustomer` + the preview
        //     metadata fields.
        //   - shop operator may write only `unreadCountForShopkeeper`
        //     + the preview metadata fields.
        // The CF (Admin SDK) bypasses rules and writes both sides as
        // designed.
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && (
                        // Customer branch â€” owns unreadCountForCustomer.
                        (resource.data.customerUid == request.auth.uid
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              'unreadCountForCustomer',
                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                            ]))
                        ||
                        // Operator branch â€” owns unreadCountForShopkeeper.
                        (isShopOperator(shopId)
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              'unreadCountForShopkeeper',
                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                            ]))
                      );

        allow delete: if false;

        // -----------------------------------------------------------------
        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
        // Messages are immutable after create â€” only readByUids can update.
        // -----------------------------------------------------------------

        match /messages/{messageId} {
          // Read: look up the parent thread's customerUid to allow the thread
          // owner (including anonymous users who have no shopId claim) and
          // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
          allow read: if isSignedIn()
                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                          || isShopOperator(shopId));

          // Create: only the thread's customerUid or a shop operator may post.
          // authorUid must match the caller. shopIsWritable prevents writes
          // into deactivated shops. The get() on the parent thread verifies
          // membership without a separate collection lookup.
          allow create: if isSignedIn()
                        && shopIsWritable(shopId)
                        && request.resource.data.authorUid == request.auth.uid
                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId));

          // Update: ONLY readByUids (read-tracking). Caller must be the thread
          // owner or a shop operator â€” same membership check as create.
          allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId))
                        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);

          // Messages are immutable â€” never delete.
          allow delete: if false;
        }
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
      // Customer profile doc created during anonymous auth, upgraded on
      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
      // ---------------------------------------------------------------------

      match /customers/{customerId} {
        // Read: self (customer reads own doc) OR operator (for customer info
        // display in project detail, memory, etc.).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules -TotalCount 130' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1255ms:
rules_version = '2';

// =============================================================================
// Yugma Dukaan â€” Firestore Security Rules
// Per-shop scoping enforced on every read and write.
// Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
// against this file on every PR â€” see ADR-012, R9.
//
// Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
// Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
// =============================================================================

service cloud.firestore {
  match /databases/{database}/documents {

    // -------------------------------------------------------------------------
    // Helper functions
    // -------------------------------------------------------------------------

    function isSignedIn() {
      return request.auth != null;
    }

    function isAnonymous() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
    }

    function isPhoneVerified() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
    }

    function isGoogleSignedIn() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
    }

    // Phase 5B: defensive read of the shopId custom claim.
    //
    // Firestore rules `Map.foo` member-access THROWS when the key is absent
    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
    // /projects create rule is documented as allowing them. Returning null
    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
    // anonymous users instead of erroring and forcing the rule into deny.
    // No behavior change for authenticated callers (operator + phone-OTP).
    function callerShopId() {
      return request.auth.token.get('shopId', null);
    }

    function callerRole() {
      return request.auth.token.role;
    }

    // True when the caller's shopId claim matches the target shopId, OR the
    // caller is a customer (anonymous OR phone-verified) without a shopId
    // claim. Customers are the documented missing-claim path: only operators
    // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
    // provisionNewShop / signupNewOperator. Customers â€” both anonymous
    // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
    // they identify themselves via `customerUid == auth.uid` on the document
    // itself, enforced by the per-collection rules above this layer.
    //
    // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
    // gate the null-claim branch on isAnonymous(), closing the cross-tenant
    // pollution path for non-anonymous-non-customer signed-in users.
    //
    // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
    // without a claim. A returning customer who completed phone-OTP has
    // sign_in_provider='phone' but still no shopId claim (no auth-flow
    // code path issues one for customer UIDs); without this branch they
    // were blocked from creating new drafts, chat threads, and decision
    // circles. Google-signed callers without a shopId claim remain
    // rejected â€” operators must have their claim provisioned before they
    // reach a write rule.
    function callerShopMatchesOrUnset(shopId) {
      return callerShopId() == shopId
          || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
    }

    function isShopMember(shopId) {
      return isSignedIn() && callerShopId() == shopId;
    }

    function isShopOperator(shopId) {
      return isShopMember(shopId) && isGoogleSignedIn() &&
        (callerRole() == 'bhaiya'
         || callerRole() == 'beta'
         || callerRole() == 'munshi');
    }

    // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
    // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
    // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
    // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
    // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
    // with the same canonical names.

    function hasShopId(data) {
      return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
    }

    function shopIdMatches(shopId) {
      return hasShopId(request.resource.data)
          && request.resource.data.shopId == shopId;
    }

    // App Check enforcement: callable Cloud Functions enforce it via
    // `enforceAppCheck: true` in their onCall options (functions/src/
    // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
    // Storage, App Check enforcement must be toggled on in the Firebase
    // Console (Project Settings â†’ App Check); the rule layer additionally
    // gates writes via the shopId token claim issued through auth flows.

    // -------------------------------------------------------------------------
    // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
    // -------------------------------------------------------------------------
    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
    // Reads continue so customers/operators can access their data during the
    // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
    // mutations while the shop is not active, including scoped deletion at
    // retention expiry. Every allow create/update/delete below AND-gates on
    // this helper per the non-optional I6.4 acceptance criterion.

    function shopIsWritable(shopId) {
      return exists(/databases/$(database)/documents/shops/$(shopId))
          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
    }

    // -------------------------------------------------------------------------
    // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
    // -------------------------------------------------------------------------

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/android/app/build.gradle.kts apps/shopkeeper_app/android/app/google-services.json; Get-Content apps/shopkeeper_app/android/app/build.gradle.kts -Raw; Get-Content apps/shopkeeper_app/android/app/google-services.json -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 795ms:
diff --git a/apps/shopkeeper_app/android/app/build.gradle.kts b/apps/shopkeeper_app/android/app/build.gradle.kts
index 384da25..6e5c071 100644
--- a/apps/shopkeeper_app/android/app/build.gradle.kts
+++ b/apps/shopkeeper_app/android/app/build.gradle.kts
@@ -11,7 +11,7 @@ plugins {
 android {
     namespace = "com.yugmalabs.shopkeeper_app"
     compileSdk = flutter.compileSdkVersion
-    ndkVersion = flutter.ndkVersion
+    ndkVersion = "28.2.13676358"
 
     compileOptions {
         sourceCompatibility = JavaVersion.VERSION_11
diff --git a/apps/shopkeeper_app/android/app/google-services.json b/apps/shopkeeper_app/android/app/google-services.json
index 0701a4a..1df0d6e 100644
--- a/apps/shopkeeper_app/android/app/google-services.json
+++ b/apps/shopkeeper_app/android/app/google-services.json
@@ -5,6 +5,42 @@
     "storage_bucket": "yugma-dukaan-dev.firebasestorage.app"
   },
   "client": [
+    {
+      "client_info": {
+        "mobilesdk_app_id": "1:934939527575:android:d078974109f3774198dcd2",
+        "android_client_info": {
+          "package_name": "com.suniltrading.app"
+        }
+      },
+      "oauth_client": [
+        {
+          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+          "client_type": 3
+        }
+      ],
+      "api_key": [
+        {
+          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
+        }
+      ],
+      "services": {
+        "appinvite_service": {
+          "other_platform_oauth_client": [
+            {
+              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+              "client_type": 3
+            },
+            {
+              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
+              "client_type": 2,
+              "ios_info": {
+                "bundle_id": "com.yugmalabs.shopkeeperApp"
+              }
+            }
+          ]
+        }
+      }
+    },
     {
       "client_info": {
         "mobilesdk_app_id": "1:934939527575:android:f6700e7b887be9c298dcd2",
@@ -12,7 +48,28 @@
           "package_name": "com.yugmalabs.customer_app"
         }
       },
-      "oauth_client": [],
+      "oauth_client": [
+        {
+          "client_id": "934939527575-obm208fd3ti72p9v5klgtj7opniskkv5.apps.googleusercontent.com",
+          "client_type": 1,
+          "android_info": {
+            "package_name": "com.yugmalabs.customer_app",
+            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
+          }
+        },
+        {
+          "client_id": "934939527575-v6rtmp8vrmg71lh9tp1q9vcneapfvvch.apps.googleusercontent.com",
+          "client_type": 1,
+          "android_info": {
+            "package_name": "com.yugmalabs.customer_app",
+            "certificate_hash": "ca357730b28fa16deab11eec676e1ad19600d1e4"
+          }
+        },
+        {
+          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+          "client_type": 3
+        }
+      ],
       "api_key": [
         {
           "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
@@ -20,7 +77,19 @@
       ],
       "services": {
         "appinvite_service": {
-          "other_platform_oauth_client": []
+          "other_platform_oauth_client": [
+            {
+              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+              "client_type": 3
+            },
+            {
+              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
+              "client_type": 2,
+              "ios_info": {
+                "bundle_id": "com.yugmalabs.shopkeeperApp"
+              }
+            }
+          ]
         }
       }
     },
@@ -31,7 +100,20 @@
           "package_name": "com.yugmalabs.shopkeeper_app"
         }
       },
-      "oauth_client": [],
+      "oauth_client": [
+        {
+          "client_id": "934939527575-mlq36chrhfid7qunqs60ug2dqmi2n6js.apps.googleusercontent.com",
+          "client_type": 1,
+          "android_info": {
+            "package_name": "com.yugmalabs.shopkeeper_app",
+            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
+          }
+        },
+        {
+          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+          "client_type": 3
+        }
+      ],
       "api_key": [
         {
           "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
@@ -39,7 +121,19 @@
       ],
       "services": {
         "appinvite_service": {
-          "other_platform_oauth_client": []
+          "other_platform_oauth_client": [
+            {
+              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
+              "client_type": 3
+            },
+            {
+              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
+              "client_type": 2,
+              "ios_info": {
+                "bundle_id": "com.yugmalabs.shopkeeperApp"
+              }
+            }
+          ]
         }
       }
     }
plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.yugmalabs.shopkeeper_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.yugmalabs.shopkeeper_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23 // Firebase Auth 23.x requires API 23+
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

{
  "project_info": {
    "project_number": "934939527575",
    "project_id": "yugma-dukaan-dev",
    "storage_bucket": "yugma-dukaan-dev.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:934939527575:android:d078974109f3774198dcd2",
        "android_client_info": {
          "package_name": "com.suniltrading.app"
        }
      },
      "oauth_client": [
        {
          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
          "client_type": 3
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": [
            {
              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
              "client_type": 3
            },
            {
              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
              "client_type": 2,
              "ios_info": {
                "bundle_id": "com.yugmalabs.shopkeeperApp"
              }
            }
          ]
        }
      }
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:934939527575:android:f6700e7b887be9c298dcd2",
        "android_client_info": {
          "package_name": "com.yugmalabs.customer_app"
        }
      },
      "oauth_client": [
        {
          "client_id": "934939527575-obm208fd3ti72p9v5klgtj7opniskkv5.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.yugmalabs.customer_app",
            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
          }
        },
        {
          "client_id": "934939527575-v6rtmp8vrmg71lh9tp1q9vcneapfvvch.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.yugmalabs.customer_app",
            "certificate_hash": "ca357730b28fa16deab11eec676e1ad19600d1e4"
          }
        },
        {
          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
          "client_type": 3
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": [
            {
              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
              "client_type": 3
            },
            {
              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
              "client_type": 2,
              "ios_info": {
                "bundle_id": "com.yugmalabs.shopkeeperApp"
              }
            }
          ]
        }
      }
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:934939527575:android:4d1d0fcee98640ae98dcd2",
        "android_client_info": {
          "package_name": "com.yugmalabs.shopkeeper_app"
        }
      },
      "oauth_client": [
        {
          "client_id": "934939527575-mlq36chrhfid7qunqs60ug2dqmi2n6js.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.yugmalabs.shopkeeper_app",
            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
          }
        },
        {
          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
          "client_type": 3
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": [
            {
              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
              "client_type": 3
            },
            {
              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
              "client_type": 2,
              "ios_info": {
                "bundle_id": "com.yugmalabs.shopkeeperApp"
              }
            }
          ]
        }
      }
    }
  ],
  "configuration_version": "1"
}
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml -Raw; Get-Content apps/customer_app/android/app/build.gradle.kts -Raw; Get-Content apps/customer_app/android/app/google-services.json -TotalCount 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1532ms:
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:label="Yugma Dukaan Ops"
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

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.suniltrading.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.suniltrading.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23 // Firebase Auth 23.x requires API 23+
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Release signing is configured only when key.properties exists locally.
    // CI smoke-builds run --debug so this block is skipped on CI.
    if (keystorePropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Only apply release signing config when the keystore is available.
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

flutter {
    source = "../.."
}

{
  "project_info": {
    "project_number": "934939527575",
    "project_id": "yugma-dukaan-dev",
    "storage_bucket": "yugma-dukaan-dev.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:934939527575:android:d078974109f3774198dcd2",
        "android_client_info": {
          "package_name": "com.suniltrading.app"
        }
      },
      "oauth_client": [
        {
          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
          "client_type": 3
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": [
            {
              "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
              "client_type": 3
            },
            {
              "client_id": "934939527575-28ef7om9pgns3ec9m52kjbfvjq1mgt7v.apps.googleusercontent.com",
              "client_type": 2,
              "ios_info": {
                "bundle_id": "com.yugmalabs.shopkeeperApp"
              }
            }
          ]
        }
      }
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:934939527575:android:f6700e7b887be9c298dcd2",
        "android_client_info": {
          "package_name": "com.yugmalabs.customer_app"
        }
      },
      "oauth_client": [
        {
          "client_id": "934939527575-obm208fd3ti72p9v5klgtj7opniskkv5.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.yugmalabs.customer_app",
            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
          }
        },
        {
          "client_id": "934939527575-v6rtmp8vrmg71lh9tp1q9vcneapfvvch.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "com.yugmalabs.customer_app",
            "certificate_hash": "ca357730b28fa16deab11eec676e1ad19600d1e4"
          }
        },
        {
          "client_id": "934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com",
          "client_type": 3
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": [

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/curation/curation_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 917ms:
diff --git a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
index 9ab6e3a..9c31ef1 100644
--- a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
+++ b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
@@ -35,6 +35,15 @@ String _occasionLabel(String key, AppStrings strings) => switch (key) {
       _ => key,
     };
 
+String _occasionTitleEnglish(String key) => switch (key) {
+      'shaadi' => 'For weddings',
+      'naya_ghar' => 'For new homes',
+      'beti_ka_ghar' => "For daughter's new home",
+      'replacement' => 'To replace the old one',
+      'budget' => 'Budget-friendly picks',
+      _ => key,
+    };
+
 /// Provider for all shortlists in the shop.
 final shortlistsProvider =
     StreamProvider.autoDispose<Map<String, List<String>>>((ref) {
@@ -49,9 +58,10 @@ final shortlistsProvider =
       .map((snap) {
     final result = <String, List<String>>{};
     for (final doc in snap.docs) {
-      final skuIds = List<String>.from(
-        doc.data()['skuIds'] as List? ?? <String>[],
-      );
+      final data = doc.data();
+      final rawSkuIds =
+          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
+      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
       result[doc.id] = skuIds;
     }
     return result;
@@ -127,6 +137,7 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
         bottom: TabBar(
@@ -176,26 +187,28 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           }).toList(),
         ),
       ),
-      body: shortlistsAsync.when(
-        loading: () => Center(
-          child: CircularProgressIndicator(color: YugmaColors.primary),
+      body: SafeArea(
+        child: shortlistsAsync.when(
+          loading: () => Center(
+            child: CircularProgressIndicator(color: YugmaColors.primary),
+          ),
+          error: (err, _) => Center(child: Text(err.toString())),
+          data: (shortlists) {
+            final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
+            return TabBarView(
+              controller: _tabController,
+              children: _occasionKeys.map((occasionTag) {
+                final skuIds = shortlists[occasionTag] ?? <String>[];
+                return _OccasionTab(
+                  occasionTag: occasionTag,
+                  skuIds: skuIds,
+                  allInventory: inventory,
+                  strings: strings,
+                );
+              }).toList(),
+            );
+          },
         ),
-        error: (err, _) => Center(child: Text(err.toString())),
-        data: (shortlists) {
-          final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
-          return TabBarView(
-            controller: _tabController,
-            children: _occasionKeys.map((occasionTag) {
-              final skuIds = shortlists[occasionTag] ?? <String>[];
-              return _OccasionTab(
-                occasionTag: occasionTag,
-                skuIds: skuIds,
-                allInventory: inventory,
-                strings: strings,
-              );
-            }).toList(),
-          );
-        },
       ),
     );
   }
@@ -244,7 +257,7 @@ class _OccasionTab extends ConsumerWidget {
                     if (newIndex > oldIndex) newIndex--;
                     final item = updated.removeAt(oldIndex);
                     updated.insert(newIndex, item);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   itemBuilder: (ctx, i) {
                     final sku = allInventory
@@ -263,7 +276,7 @@ class _OccasionTab extends ConsumerWidget {
                       // AC #5: long-press or swipe to remove
                       onDismissed: (_) {
                         final updated = List<String>.from(skuIds)..removeAt(i);
-                        _saveOrder(ref, updated);
+                        _saveOrder(context, ref, updated);
                       },
                       child: Container(
                         margin: const EdgeInsets.only(bottom: YugmaSpacing.s1),
@@ -275,29 +288,61 @@ class _OccasionTab extends ConsumerWidget {
                         ),
                         child: Row(
                           children: [
-                            // AC #6: drag handle
-                            Icon(Icons.drag_handle,
-                                color: YugmaColors.textMuted, size: 20),
+                            _SkuPhoto(sku: sku),
                             const SizedBox(width: YugmaSpacing.s2),
                             Expanded(
-                              child: Text(
-                                sku?.nameDevanagari ?? skuIds[i],
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.devaBody,
-                                  fontSize: YugmaTypeScale.body,
-                                  color: YugmaColors.textPrimary,
-                                ),
+                              child: Column(
+                                crossAxisAlignment: CrossAxisAlignment.start,
+                                children: [
+                                  Text(
+                                    sku?.nameDevanagari ?? skuIds[i],
+                                    maxLines: 2,
+                                    overflow: TextOverflow.ellipsis,
+                                    style: TextStyle(
+                                      fontFamily: YugmaFonts.devaBody,
+                                      fontSize: YugmaTypeScale.body,
+                                      color: YugmaColors.textPrimary,
+                                      fontWeight: FontWeight.w600,
+                                    ),
+                                  ),
+                                  if (sku?.name.isNotEmpty == true &&
+                                      sku!.name != sku.nameDevanagari)
+                                    Padding(
+                                      padding: const EdgeInsets.only(top: 2),
+                                      child: Text(
+                                        sku.name,
+                                        maxLines: 1,
+                                        overflow: TextOverflow.ellipsis,
+                                        style: TextStyle(
+                                          fontFamily: YugmaFonts.enBody,
+                                          fontSize: YugmaTypeScale.caption,
+                                          color: YugmaColors.textMuted,
+                                        ),
+                                      ),
+                                    ),
+                                ],
                               ),
                             ),
+                            const SizedBox(width: YugmaSpacing.s2),
                             if (sku != null)
-                              Text(
-                                '₹${sku.basePrice}',
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.mono,
-                                  fontSize: YugmaTypeScale.caption,
-                                  color: YugmaColors.textSecondary,
+                              SizedBox(
+                                width: 76,
+                                child: Text(
+                                  '₹${formatInr(sku.basePrice)}',
+                                  maxLines: 1,
+                                  overflow: TextOverflow.ellipsis,
+                                  textAlign: TextAlign.end,
+                                  style: TextStyle(
+                                    fontFamily: YugmaFonts.mono,
+                                    fontSize: YugmaTypeScale.caption,
+                                    color: YugmaColors.textSecondary,
+                                  ),
                                 ),
                               ),
+                            const SizedBox(width: YugmaSpacing.s1),
+                            // AC #6: drag handle
+                            Icon(Icons.drag_handle,
+                                color: YugmaColors.textMuted, size: 20),
                           ],
                         ),
                       ),
@@ -308,7 +353,7 @@ class _OccasionTab extends ConsumerWidget {
         // AC #4: "Add from inventory" horizontal scroll
         if (available.isNotEmpty)
           Container(
-            height: 80,
+            height: 138,
             decoration: BoxDecoration(
               color: YugmaColors.surface,
               border: Border(
@@ -326,38 +371,47 @@ class _OccasionTab extends ConsumerWidget {
                 return InkWell(
                   onTap: () {
                     final updated = List<String>.from(skuIds)..add(sku.skuId);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   borderRadius: BorderRadius.circular(YugmaRadius.md),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s2),
-                    decoration: BoxDecoration(
-                      border: Border.all(color: YugmaColors.divider),
-                      borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    ),
-                    child: Column(
-                      mainAxisAlignment: MainAxisAlignment.center,
-                      children: [
-                        Text(
-                          sku.nameDevanagari,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                  child: SizedBox(
+                    width: 132,
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s2),
+                      decoration: BoxDecoration(
+                        border: Border.all(color: YugmaColors.divider),
+                        borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      ),
+                      child: Column(
+                        mainAxisAlignment: MainAxisAlignment.center,
+                        crossAxisAlignment: CrossAxisAlignment.stretch,
+                        children: [
+                          Center(child: _SkuPhoto(sku: sku)),
+                          const SizedBox(height: YugmaSpacing.s1),
+                          Text(
+                            sku.nameDevanagari,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                              fontWeight: FontWeight.w600,
+                            ),
+                            maxLines: 1,
+                            overflow: TextOverflow.ellipsis,
                           ),
-                          maxLines: 1,
-                          overflow: TextOverflow.ellipsis,
-                        ),
-                        Text(
-                          strings.curationAddButton,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: 10,
-                            color: YugmaColors.primary,
-                            fontWeight: FontWeight.w600,
+                          Text(
+                            strings.curationAddButton,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: 10,
+                              color: YugmaColors.primary,
+                              fontWeight: FontWeight.w600,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
                 );
@@ -369,17 +423,95 @@ class _OccasionTab extends ConsumerWidget {
   }
 
   /// AC #7: auto-save on every change.
-  void _saveOrder(WidgetRef ref, List<String> updatedSkuIds) {
+  Future<void> _saveOrder(
+    BuildContext context,
+    WidgetRef ref,
+    List<String> updatedSkuIds,
+  ) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    FirebaseFirestore.instance
+    final docRef = FirebaseFirestore.instance
         .collection('shops')
         .doc(shopId)
         .collection('curatedShortlists')
-        .doc(occasionTag)
-        .set(<String, dynamic>{
-      'occasionTag': occasionTag,
-      'skuIds': updatedSkuIds,
-      'updatedAt': FieldValue.serverTimestamp(),
-    }, SetOptions(merge: true));
+        .doc(occasionTag);
+
+    try {
+      final existing = await docRef.get();
+      final payload = <String, dynamic>{
+        'shortlistId': occasionTag,
+        'shopId': shopId,
+        'occasionTag': occasionTag,
+        'occasion': occasionTag,
+        'titleDevanagari': _occasionLabel(occasionTag, strings),
+        'titleEnglish': _occasionTitleEnglish(occasionTag),
+        'skuIdsInOrder': updatedSkuIds,
+        'isActive': true,
+        'updatedAt': FieldValue.serverTimestamp(),
+      };
+      if (!existing.exists) {
+        payload['createdAt'] = FieldValue.serverTimestamp();
+      }
+
+      await docRef.set(payload, SetOptions(merge: true));
+    } catch (e) {
+      if (context.mounted) {
+        ScaffoldMessenger.of(context).showSnackBar(
+          SnackBar(content: Text(e.toString())),
+        );
+      }
+    }
+  }
+}
+
+class _SkuPhoto extends StatelessWidget {
+  const _SkuPhoto({required this.sku});
+
+  final InventorySku? sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl = sku != null && sku!.fallbackPhotoUrls.isNotEmpty
+        ? sku!.fallbackPhotoUrls.first
+        : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.sm),
+      child: Container(
+        width: 48,
+        height: 58,
+        decoration: BoxDecoration(
+          color: YugmaColors.background,
+          border: Border.all(color: YugmaColors.divider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                Icons.inventory_2_outlined,
+                color: YugmaColors.textMuted,
+                size: 22,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: YugmaColors.textMuted,
+                  size: 22,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 16,
+                      height: 16,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: YugmaColors.primary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
   }
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "curatedShortlists|skuIdsInOrder|skuIds" -n apps packages | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 882ms:
packages\lib_core\test\components\browse_test.dart:83:  List<String> skuIds = const ['sku-1', 'sku-2'],
packages\lib_core\test\components\browse_test.dart:91:    skuIdsInOrder: skuIds,
packages\lib_core\test\components\browse_test.dart:313:            shortlist: _testShortlist(skuIds: []),
packages\lib_core\test\components\browse_test.dart:332:            shortlist: _testShortlist(skuIds: ['sku-1']),
packages\lib_core\test\components\browse_test.dart:350:              shortlist: _testShortlist(occasion: occasion, skuIds: []),
packages\lib_core\test\models\sprint3_models_test.dart:222:        skuIdsInOrder: const <String>['sku_a', 'sku_b', 'sku_c', 'sku_d'],
packages\lib_core\test\models\sprint3_models_test.dart:232:        restored.skuIdsInOrder,
packages\lib_core\test\models\sprint3_models_test.dart:270:            skuIdsInOrder: List.generate(count, (i) => 'sku_$i'),
apps\marketing_site\src\lib\fetch_shop_content.ts:10://   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
apps\marketing_site\src\lib\fetch_shop_content.ts:206:      .collection('curatedShortlists')
apps\marketing_site\src\lib\fetch_shop_content.ts:214:      const skuIds = (shortlist.skuIdsInOrder as string[]).slice(0, 6);
apps\marketing_site\src\lib\fetch_shop_content.ts:216:      for (const skuId of skuIds) {
apps\customer_app\lib\routes\router.dart:128:                      .watch(curatedShortlistsPreviewProvider)
apps\customer_app\lib\routes\router.dart:174:                  ref.invalidate(curatedShortlistsPreviewProvider);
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
apps\customer_app\lib\features\browse\shortlist_providers.dart:43:final curatedShortlistsPreviewProvider =
apps\customer_app\lib\features\browse\shortlist_providers.dart:53:      skuCount: s.skuIdsInOrder.length,
apps\customer_app\lib\features\browse\shortlist_providers.dart:89:  final skus = await skuRepo.getByIds(shortlist.skuIdsInOrder);
apps\customer_app\lib\features\browse\shortlist_providers.dart:93:  return shortlist.skuIdsInOrder
packages\lib_core\test\repositories\sprint3_repos_test.dart:257:          skuIdsInOrder: skus,
packages\lib_core\test\repositories\sprint3_repos_test.dart:281:        fetched.skuIdsInOrder,
packages\lib_core\test\repositories\sprint3_repos_test.dart:319:        fetched!.skuIdsInOrder,
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
packages\lib_core\test\repositories\sprint3_repos_test.dart:414:        'skuIdsInOrder': <String>[],
packages\lib_core\lib\src\models\curated_shortlist.dart:2:// CuratedShortlist — Freezed model for /shops/{shopId}/curatedShortlists/{id}.
packages\lib_core\lib\src\models\curated_shortlist.dart:53:/// The `skuIdsInOrder` field is the load-bearing state — the shopkeeper's
packages\lib_core\lib\src\models\curated_shortlist.dart:78:    @Default(<String>[]) List<String> skuIdsInOrder,
packages\lib_core\lib\src\models\curated_shortlist.dart:96:  bool get isCurated => skuIdsInOrder.isNotEmpty;
packages\lib_core\lib\src\models\curated_shortlist.dart:101:  bool get atFiniteCap => skuIdsInOrder.length >= 6;
packages\lib_core\lib\src\components\browse\shortlist_screen.dart:32:  /// Resolved SKU models for each ID in [shortlist.skuIdsInOrder].
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:56:      .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:63:          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:64:      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:65:      result[doc.id] = skuIds;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:201:                final skuIds = shortlists[occasionTag] ?? <String>[];
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:204:                  skuIds: skuIds,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:221:    required this.skuIds,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:227:  final List<String> skuIds;
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:233:    final inShortlist = skuIds.toSet();
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:241:          child: skuIds.isEmpty
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:254:                  itemCount: skuIds.length,
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:256:                    final updated = List<String>.from(skuIds);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:264:                        .where((s) => s.skuId == skuIds[i])
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:267:                      key: ValueKey(skuIds[i]),
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:278:                        final updated = List<String>.from(skuIds)..removeAt(i);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:298:                                    sku?.nameDevanagari ?? skuIds[i],
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:373:                    final updated = List<String>.from(skuIds)..add(sku.skuId);
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:435:        .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:447:        'skuIdsInOrder': updatedSkuIds,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "curatedShortlists|skuIdsInOrder|curated" -n firestore.rules packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1457ms:
firestore.rules:225:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
firestore.rules:302:      // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
firestore.rules:311:      //       check on `request.resource.data.skuIdsInOrder` which is
firestore.rules:316:      match /curatedShortlists/{shortlistId} {
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:2:// CuratedShortlistRepo — /shops/{shopId}/curatedShortlists/{shortlistId}.
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:9:// 6 SKUs per shortlist) and the SKU order is shopkeeper-curated. This
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:18:import '../models/curated_shortlist.dart';
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:55:      .collection('curatedShortlists');
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:117:  /// duplicate SKU IDs in the skuIdsInOrder array. A duplicate would render
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:131:    if (shortlist.skuIdsInOrder.length > finiteCap) {
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:134:        'CuratedShortlist.skuIdsInOrder exceeds finite cap of $finiteCap '
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:135:            'per UX Spec §4.3 — got ${shortlist.skuIdsInOrder.length}',
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:138:    if (shortlist.skuIdsInOrder.toSet().length !=
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:139:        shortlist.skuIdsInOrder.length) {
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:142:        'CuratedShortlist.skuIdsInOrder contains duplicate SKU IDs — '
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:153:        'skuCount=${shortlist.skuIdsInOrder.length}',
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:165:  /// reorder. Writes the new `skuIdsInOrder` array in a single set() so
packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart:194:          'skuIdsInOrder': newOrder,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules -TotalCount 360 | Select-Object -Skip 290 -First 80; Get-Content packages/lib_core/lib/src/repositories/curated_shortlist_repo.dart -TotalCount 230' in C:\Alok\Business Projects\Almira-Project
 succeeded in 998ms:
      match /voiceNotes/{voiceNoteId} {
        allow read: if isSignedIn();
        allow create, update: if isShopOperator(shopId)
                              && callerRole() != 'munshi'
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        // Voice notes are append-only per SAD Â§5 â€” no delete path.
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
      // Phase 1.9 add.
      // ---------------------------------------------------------------------
      // Read: public to any shop member â€” customers browse shortlists on
      //       B1.4.
      // Write: operator-only (bhaiya + beta can curate; munshi cannot).
      //       Finite cap of 6 per UX Spec Â§4.3 is enforced in the Dart
      //       CuratedShortlistRepo, not here â€” the rule layer doesn't know
      //       about the SKU count invariant (would require a list-length
      //       check on `request.resource.data.skuIdsInOrder` which is
      //       possible but adds rule complexity). Defense-in-depth via
      //       repo + security rule would require a future `hasAtMost(6)`
      //       helper; queued as Phase 2+ refinement.

      match /curatedShortlists/{shortlistId} {
        allow read: if isSignedIn();
        allow create, update: if isShopOperator(shopId)
                              && callerRole() != 'munshi'
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        // Soft-delete via `isActive: false` update â€” hard delete forbidden.
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/cost_attribution/{month} â€” WS6.3 MediaSpendTile source
      // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
      // Read: operator only â€” cost data is internal to the shop.
      // Write: Cloud Function only (admin SDK bypasses rules).
      // ---------------------------------------------------------------------

      match /cost_attribution/{month} {
        allow read: if isShopOperator(shopId);
        allow write: if false;
      }

      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
      // can assert the forbidden-field guard works from day one. Writes
      // freeze automatically when shopLifecycle != 'active' per ADR-013.
      match /udhaarLedger/{ledgerId} {
        // Read: operator sees all; customer sees only own ledgers.
        allow read: if isSignedIn()
                    && (isShopOperator(shopId)
                        || resource.data.customerId == request.auth.uid);
        allow create: if isShopOperator(shopId)
                      && shopIdMatches(shopId)
                      && !hasForbiddenUdhaarFields(request.resource.data)
                      && shopIsWritable(shopId);
        // Update: operator only + forbidden vocabulary + RBI reminder caps.
        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
        // reminderCadenceDays must be 7â€“30 per PRD S4.10 AC #9.
        // DI005 fix: guard checks with field existence to avoid null comparison
        // failures on ledgers created without these optional fields.
        allow update: if isShopOperator(shopId)
                      && shopIdMatches(shopId)
                      && !hasForbiddenUdhaarFields(request.resource.data)
                      && shopIsWritable(shopId)
                      && (!('reminderCountLifetime' in request.resource.data)
                          || request.resource.data.reminderCountLifetime <= 3)
// =============================================================================
// CuratedShortlistRepo â€” /shops/{shopId}/curatedShortlists/{shortlistId}.
//
// Consumed by:
//   - PRD B1.4 (customer reads the 6 occasion shortlists)
//   - PRD B1.12 (shopkeeper one-tap curation UI)
//
// Per UX Spec v1.1 Â§4.3 + PRD B1.4 AC #2 the shortlists are finite (max
// 6 SKUs per shortlist) and the SKU order is shopkeeper-curated. This
// repo provides a `reorderSkus` method that writes the new order
// atomically so drag-to-reorder in B1.12 never leaves a half-applied
// state.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/curated_shortlist.dart';
import '../shop_id_provider.dart';

/// Normalized exceptions thrown by CuratedShortlistRepo.
class CuratedShortlistRepoException implements Exception {
  /// Wrap a code + message.
  const CuratedShortlistRepoException(this.code, this.message);

  /// Stable error code.
  final String code;

  /// Human-readable message.
  final String message;
  @override
  String toString() => 'CuratedShortlistRepoException($code): $message';
}

/// Repository for CuratedShortlist documents.
class CuratedShortlistRepo {
  /// Construct with Firestore + shopIdProvider.
  CuratedShortlistRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('CuratedShortlistRepo');

  /// Max SKUs per shortlist per UX Spec v1.1 Â§4.3. Enforced client-side
  /// as a defense-in-depth check above the security rule.
  static const int finiteCap = 6;

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('curatedShortlists');

  /// Fetch one shortlist by ID.
  Future<CuratedShortlist?> getById(String shortlistId) async {
    try {
      final snap = await _collection().doc(shortlistId).get();
      if (!snap.exists) return null;
      final raw = snap.data()!;
      return CuratedShortlist.fromJson(<String, dynamic>{
        ...raw,
        'shortlistId': shortlistId,
        'createdAt': _normalizeTimestamp(raw['createdAt']),
        'updatedAt': _normalizeTimestamp(raw['updatedAt']),
      });
    } on FirebaseException catch (e) {
      throw CuratedShortlistRepoException(
        e.code,
        'Failed to read shortlist $shortlistId: ${e.message ?? e.code}',
      );
    }
  }

  /// Stream one shortlist for real-time updates â€” used by B1.4 so the
  /// customer sees the shopkeeper's mid-session drag-to-reorder live.
  Stream<CuratedShortlist?> watchById(String shortlistId) =>
      _collection().doc(shortlistId).snapshots().map((snap) {
        if (!snap.exists) return null;
        final raw = snap.data()!;
        return CuratedShortlist.fromJson(<String, dynamic>{
          ...raw,
          'shortlistId': shortlistId,
          'createdAt': _normalizeTimestamp(raw['createdAt']),
          'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        });
      });

  /// List every active shortlist for the current shop. Used by B1.12
  /// curation UI to render all 6 occasion tabs in one screen.
  /// **Read budget:** up to 6 reads (one per shortlist).
  Future<List<CuratedShortlist>> listAll() async {
    try {
      final snap = await _collection().where('isActive', isEqualTo: true).get();
      return snap.docs.map((doc) {
        final raw = doc.data();
        return CuratedShortlist.fromJson(<String, dynamic>{
          ...raw,
          'shortlistId': doc.id,
          'createdAt': _normalizeTimestamp(raw['createdAt']),
          'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        });
      }).toList();
    } on FirebaseException catch (e) {
      throw CuratedShortlistRepoException(
        e.code,
        'Failed to list shortlists: ${e.message ?? e.code}',
      );
    }
  }

  /// Create or fully replace a shortlist. Operator-only at rule layer.
  ///
  /// **Phase 1.9 code review cleanup (Agent B finding #3):** also rejects
  /// duplicate SKU IDs in the skuIdsInOrder array. A duplicate would render
  /// the same almirah twice in B1.4 which is a UX bug even if the drag-to-
  /// reorder UI in B1.12 happens to produce it. This is defense-in-depth
  /// above any UI-layer guard.
  ///
  /// **Phase 1.9 code review cleanup (Agent B finding #4 â€” design clarification):**
  /// this method does NOT validate that the referenced SKU IDs exist in the
  /// `inventory` collection. Dangling-ref handling is a B1.4-side concern per
  /// PRD B1.4 edge case #3: "SKU is removed from inventory but still in the
  /// shortlist: filter out at read time". The customer app resolves the
  /// shortlist â†’ SKU list via InventorySkuRepo.getByIds then filters. The
  /// shopkeeper's curation intent is preserved even when a SKU is softly
  /// deleted after curation.
  Future<void> upsert(CuratedShortlist shortlist) async {
    if (shortlist.skuIdsInOrder.length > finiteCap) {
      throw CuratedShortlistRepoException(
        'finite-cap-exceeded',
        'CuratedShortlist.skuIdsInOrder exceeds finite cap of $finiteCap '
            'per UX Spec Â§4.3 â€” got ${shortlist.skuIdsInOrder.length}',
      );
    }
    if (shortlist.skuIdsInOrder.toSet().length !=
        shortlist.skuIdsInOrder.length) {
      throw const CuratedShortlistRepoException(
        'duplicate-sku-ids',
        'CuratedShortlist.skuIdsInOrder contains duplicate SKU IDs â€” '
            'the B1.4 shortlist would render the same almirah twice',
      );
    }
    try {
      await _collection().doc(shortlist.shortlistId).set(<String, dynamic>{
        ...shortlist.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _log.info(
        'shortlist upserted: id=${shortlist.shortlistId} '
        'skuCount=${shortlist.skuIdsInOrder.length}',
      );
    } on FirebaseException catch (e) {
      throw CuratedShortlistRepoException(
        e.code,
        'Failed to upsert shortlist ${shortlist.shortlistId}: '
        '${e.message ?? e.code}',
      );
    }
  }

  /// Atomic reorder of SKUs within a shortlist â€” used by B1.12 drag-to-
  /// reorder. Writes the new `skuIdsInOrder` array in a single set() so
  /// the customer-side watcher sees the reorder as one update, not as a
  /// partial add + delete sequence.
  ///
  /// **Phase 1.9 code review cleanup (Agent B finding #3):** also rejects
  /// duplicate SKU IDs. The B1.12 drag handler shouldn't produce duplicates
  /// under normal operation, but a misfiring handler (or a test that
  /// exercises the flow with bad data) could. Rejecting at the repo layer
  /// prevents a shortlist from ever rendering the same almirah twice.
  Future<void> reorderSkus(
    String shortlistId,
    List<String> newOrder,
  ) async {
    if (newOrder.length > finiteCap) {
      throw CuratedShortlistRepoException(
        'finite-cap-exceeded',
        'reorderSkus would exceed finite cap of $finiteCap â€” got ${newOrder.length}',
      );
    }
    if (newOrder.toSet().length != newOrder.length) {
      throw const CuratedShortlistRepoException(
        'duplicate-sku-ids',
        'reorderSkus received duplicate SKU IDs â€” the B1.4 shortlist '
            'would render the same almirah twice',
      );
    }
    try {
      await _collection().doc(shortlistId).set(
        <String, dynamic>{
          'skuIdsInOrder': newOrder,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      _log.info('shortlist reorder: id=$shortlistId count=${newOrder.length}');
    } on FirebaseException catch (e) {
      throw CuratedShortlistRepoException(
        e.code,
        'Failed to reorder shortlist $shortlistId: ${e.message ?? e.code}',
      );
    }
  }

  /// Normalize Firestore Timestamp â†’ ISO8601.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 842ms:
diff --git a/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
index 9a275b3..b19a2a5 100644
--- a/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
@@ -68,7 +68,7 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
     _loaded = true;
     _basePriceController.text = sku.basePrice.toString();
     _floorPriceController.text = sku.negotiableDownTo.toString();
-    _stockCountController.text = (sku.stockCount ?? 0).toString();
+    _stockCountController.text = sku.stockCount?.toString() ?? '';
     _descriptionController.text = sku.description;
     _inStock = sku.inStock;
   }
@@ -87,28 +87,31 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: _skuStream,
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-          final raw = snapshot.data!.data()!;
-          final sku = InventorySku.fromJson(<String, dynamic>{
-            ...raw,
-            'skuId': widget.skuId,
-            'createdAt': _normalizeTimestamp(raw['createdAt']),
-            'updatedAt': _normalizeTimestamp(raw['updatedAt']),
-          });
-          _populateFromSku(sku);
-
-          return _buildForm(context, sku, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: _skuStream,
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+            final raw = snapshot.data!.data()!;
+            final sku = InventorySku.fromJson(<String, dynamic>{
+              ...raw,
+              'skuId': widget.skuId,
+              'createdAt': _normalizeTimestamp(raw['createdAt']),
+              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
+            });
+            _populateFromSku(sku);
+
+            return _buildForm(context, sku, strings);
+          },
+        ),
       ),
     );
   }
@@ -132,12 +135,23 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
           const SizedBox(height: YugmaSpacing.s1),
           Text(
             sku.name,
+            maxLines: 2,
+            overflow: TextOverflow.ellipsis,
             style: TextStyle(
               fontFamily: YugmaFonts.enBody,
               fontSize: YugmaTypeScale.caption,
               color: YugmaColors.textSecondary,
             ),
           ),
+          const SizedBox(height: YugmaSpacing.s4),
+
+          _SkuPhotoPanel(
+            sku: sku,
+            onCapture: () => context.push(
+              '/golden-hour/${sku.skuId}?name=${Uri.encodeComponent(sku.nameDevanagari)}',
+            ),
+            strings: strings,
+          ),
           const SizedBox(height: YugmaSpacing.s6),
 
           // Base price
@@ -476,6 +490,73 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
   }
 }
 
+/// Product image preview so the operator can verify the exact SKU being edited.
+class _SkuPhotoPanel extends StatelessWidget {
+  const _SkuPhotoPanel({
+    required this.sku,
+    required this.onCapture,
+    required this.strings,
+  });
+
+  final InventorySku sku;
+  final VoidCallback onCapture;
+  final AppStrings strings;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl =
+        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
+
+    return Column(
+      crossAxisAlignment: CrossAxisAlignment.stretch,
+      children: [
+        ClipRRect(
+          borderRadius: BorderRadius.circular(YugmaRadius.md),
+          child: Container(
+            height: 220,
+            color: YugmaColors.surface,
+            child: imageUrl == null
+                ? Icon(
+                    sku.hasGoldenHourPhoto
+                        ? Icons.photo_camera_outlined
+                        : Icons.inventory_2_outlined,
+                    color: YugmaColors.textMuted,
+                    size: 48,
+                  )
+                : Image.network(
+                    imageUrl,
+                    fit: BoxFit.cover,
+                    errorBuilder: (_, __, ___) => Icon(
+                      Icons.inventory_2_outlined,
+                      color: YugmaColors.textMuted,
+                      size: 48,
+                    ),
+                  ),
+          ),
+        ),
+        const SizedBox(height: YugmaSpacing.s2),
+        OutlinedButton.icon(
+          onPressed: onCapture,
+          icon: const Icon(Icons.camera_alt_outlined),
+          label: Text(strings.skuGoldenHourPhotoButton),
+          style: OutlinedButton.styleFrom(
+            foregroundColor: YugmaColors.accent,
+            side: BorderSide(color: YugmaColors.accent),
+            textStyle: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.body,
+              fontWeight: FontWeight.w600,
+            ),
+            shape: RoundedRectangleBorder(
+              borderRadius: BorderRadius.circular(YugmaRadius.md),
+            ),
+          ),
+        ),
+      ],
+    );
+  }
+}
+
 /// Small stock +/- button.
 class _StockButton extends StatelessWidget {
   const _StockButton({required this.icon, required this.onTap});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart -TotalCount 530' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1022ms:
// =============================================================================
// EditSkuScreen â€” S4.4 edit existing SKU price, stock, and description.
//
// Per S4.4:
//   AC #1: Tap SKU â†’ detail view with editable fields
//   AC #2: Save on tap
//   AC #4: Quick stock +/- buttons without opening full edit
//
// Edge cases:
//   #1: SKU in active draft â€” snapshot preserved, new price for future drafts
//   #3: Non-bhaiya operator tries delete â€” blocked (not exposed in this screen)
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import '../../main.dart';
import '../auth/auth_controller.dart';
import '../voice/voice_recorder_widget.dart';

/// Edit SKU screen â€” opens from inventory list tap.
class EditSkuScreen extends ConsumerStatefulWidget {
  const EditSkuScreen({super.key, required this.skuId});
  final String skuId;

  @override
  ConsumerState<EditSkuScreen> createState() => _EditSkuScreenState();
}

class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
  final _basePriceController = TextEditingController();
  final _floorPriceController = TextEditingController();
  final _stockCountController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _inStock = true;
  bool _saving = false;
  bool _loaded = false;

  // CR #10: create stream once in initState to avoid re-subscription on rebuild.
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _skuStream;

  @override
  void initState() {
    super.initState();
    final shopId = ref.read(shopIdProviderProvider).shopId;
    _skuStream = FirebaseFirestore.instance
        .collection('shops')
        .doc(shopId)
        .collection('inventory')
        .doc(widget.skuId)
        .snapshots();
  }

  @override
  void dispose() {
    _basePriceController.dispose();
    _floorPriceController.dispose();
    _stockCountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _populateFromSku(InventorySku sku) {
    if (_loaded) return;
    _loaded = true;
    _basePriceController.text = sku.basePrice.toString();
    _floorPriceController.text = sku.negotiableDownTo.toString();
    _stockCountController.text = sku.stockCount?.toString() ?? '';
    _descriptionController.text = sku.description;
    _inStock = sku.inStock;
  }

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();

    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          strings.editSkuTitle,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
            color: YugmaColors.textOnPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _skuStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return Center(
                child: CircularProgressIndicator(color: YugmaColors.primary),
              );
            }
            final raw = snapshot.data!.data()!;
            final sku = InventorySku.fromJson(<String, dynamic>{
              ...raw,
              'skuId': widget.skuId,
              'createdAt': _normalizeTimestamp(raw['createdAt']),
              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
            });
            _populateFromSku(sku);

            return _buildForm(context, sku, strings);
          },
        ),
      ),
    );
  }

  Widget _buildForm(
      BuildContext context, InventorySku sku, AppStrings strings) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SKU name (read-only)
          Text(
            sku.nameDevanagari,
            style: TextStyle(
              fontFamily: YugmaFonts.devaDisplay,
              fontSize: YugmaTypeScale.h2,
              color: YugmaColors.textPrimary,
            ),
          ),
          const SizedBox(height: YugmaSpacing.s1),
          Text(
            sku.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: YugmaFonts.enBody,
              fontSize: YugmaTypeScale.caption,
              color: YugmaColors.textSecondary,
            ),
          ),
          const SizedBox(height: YugmaSpacing.s4),

          _SkuPhotoPanel(
            sku: sku,
            onCapture: () => context.push(
              '/golden-hour/${sku.skuId}?name=${Uri.encodeComponent(sku.nameDevanagari)}',
            ),
            strings: strings,
          ),
          const SizedBox(height: YugmaSpacing.s6),

          // Base price
          _buildField(strings.skuBasePriceLabel, _basePriceController,
              keyboardType: TextInputType.number),
          const SizedBox(height: YugmaSpacing.s4),

          // Negotiable floor
          _buildField(strings.skuNegotiableFloorLabel, _floorPriceController,
              keyboardType: TextInputType.number),
          const SizedBox(height: YugmaSpacing.s4),

          // Stock toggle + quick adjust (AC #4)
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.skuInStockLabel,
                  style: TextStyle(
                    fontFamily: YugmaFonts.devaBody,
                    fontSize: YugmaTypeScale.body,
                    color: YugmaColors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: _inStock,
                activeColor: YugmaColors.primary,
                onChanged: (v) => setState(() => _inStock = v),
              ),
            ],
          ),
          const SizedBox(height: YugmaSpacing.s2),

          // Stock count with +/- buttons (AC #4)
          Row(
            children: [
              Text(
                strings.skuStockAdjustLabel,
                style: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  color: YugmaColors.textPrimary,
                ),
              ),
              const Spacer(),
              _StockButton(
                icon: Icons.remove,
                onTap: () {
                  final current = int.tryParse(_stockCountController.text) ?? 0;
                  if (current > 0) {
                    setState(() {
                      _stockCountController.text = (current - 1).toString();
                    });
                  }
                },
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: YugmaSpacing.s3),
                child: SizedBox(
                  width: 60,
                  child: TextField(
                    controller: _stockCountController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      fontFamily: YugmaFonts.mono,
                      fontSize: YugmaTypeScale.bodyLarge,
                    ),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: YugmaSpacing.s2,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(YugmaRadius.md),
                      ),
                    ),
                  ),
                ),
              ),
              _StockButton(
                icon: Icons.add,
                onTap: () {
                  final current = int.tryParse(_stockCountController.text) ?? 0;
                  setState(() {
                    _stockCountController.text = (current + 1).toString();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: YugmaSpacing.s4),

          // Description
          _buildField(
            strings.skuDescriptionLabel,
            _descriptionController,
            maxLines: 3,
          ),
          const SizedBox(height: YugmaSpacing.s4),

          // B1.6 AC #1: Voice note recording button
          SizedBox(
            height: YugmaSpacing.s12,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showVoiceRecorder(context, sku, strings),
              icon: const Icon(Icons.mic, size: 20),
              label: Text(strings.voiceNoteButtonLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor: YugmaColors.accent,
                side: BorderSide(color: YugmaColors.accent),
                textStyle: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
              ),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s6),

          // Save button
          SizedBox(
            height: YugmaSpacing.s12,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : () => _handleSave(sku, strings),
              style: ElevatedButton.styleFrom(
                backgroundColor: YugmaColors.primary,
                foregroundColor: YugmaColors.textOnPrimary,
                disabledBackgroundColor: YugmaColors.divider,
                textStyle: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
              ),
              child: _saving
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: YugmaColors.textOnPrimary,
                      ),
                    )
                  : Text(strings.skuSaveChangesButton),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: YugmaFonts.devaBody,
            fontSize: YugmaTypeScale.body,
            color: YugmaColors.textSecondary,
          ),
        ),
        const SizedBox(height: YugmaSpacing.s1),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: TextStyle(
            fontFamily: YugmaFonts.devaBody,
            fontSize: YugmaTypeScale.body,
          ),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YugmaRadius.md),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YugmaRadius.md),
              borderSide: BorderSide(color: YugmaColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  /// B1.6 AC #1â€“6: open voice recorder, upload to Storage, create VoiceNote doc.
  void _showVoiceRecorder(
    BuildContext context,
    InventorySku sku,
    AppStrings strings,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: YugmaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YugmaRadius.lg),
        ),
      ),
      builder: (ctx) => VoiceRecorderWidget(
        onCancel: () => Navigator.of(ctx).pop(),
        onSend: (result) async {
          Navigator.of(ctx).pop();

          final shopId = ref.read(shopIdProviderProvider).shopId;
          final authState = ref.read(opsAuthControllerProvider).value;
          final op = authState?.operator;
          if (op == null) return;

          final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';

          // Step 1: Upload audio via MediaStore adapter.
          try {
            // Upload via shared MediaStore provider.
            final mediaStore = ref.read(mediaStoreProvider);
            await mediaStore.uploadVoiceNote(
              bytes: result.bytes,
              shopId: shopId,
              voiceNoteId: voiceNoteId,
            );

            // Step 2: Create VoiceNote metadata doc.
            final repo = VoiceNoteRepo(
              firestore: FirebaseFirestore.instance,
              shopIdProvider: ShopIdProvider(shopId),
            );
            await repo.create(VoiceNote(
              voiceNoteId: voiceNoteId,
              shopId: shopId,
              authorUid: op.uid,
              authorRole: op.isBhaiya
                  ? VoiceNoteAuthorRole.bhaiya
                  : VoiceNoteAuthorRole.beta,
              durationSeconds: result.durationSeconds,
              audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
              audioSizeBytes: result.bytes.length,
              attachmentType: VoiceNoteAttachment.sku,
              attachmentRefId: sku.skuId,
              recordedAt: DateTime.now(),
            ));

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.voiceNoteAttached)),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.toString())),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _handleSave(InventorySku sku, AppStrings strings) async {
    final basePrice = int.tryParse(_basePriceController.text.trim()) ?? 0;
    final floorPrice = int.tryParse(_floorPriceController.text.trim()) ?? 0;
    final stockCount = int.tryParse(_stockCountController.text.trim());

    // CR #5: validate before save â€” basePrice > 0, floorPrice <= basePrice.
    if (basePrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.validationPricePositive)),
      );
      return;
    }
    if (floorPrice > basePrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.validationFloorExceedsBase)),
      );
      return;
    }

    setState(() => _saving = true);

    final updated = sku.copyWith(
      basePrice: basePrice,
      negotiableDownTo: floorPrice,
      inStock: _inStock,
      stockCount: stockCount,
      description: _descriptionController.text.trim(),
    );

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final repo = InventorySkuRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    try {
      await repo.upsert(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.skuChangesSaved)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}

/// Product image preview so the operator can verify the exact SKU being edited.
class _SkuPhotoPanel extends StatelessWidget {
  const _SkuPhotoPanel({
    required this.sku,
    required this.onCapture,
    required this.strings,
  });

  final InventorySku sku;
  final VoidCallback onCapture;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(YugmaRadius.md),
          child: Container(
            height: 220,
            color: YugmaColors.surface,
            child: imageUrl == null
                ? Icon(
                    sku.hasGoldenHourPhoto
                        ? Icons.photo_camera_outlined
                        : Icons.inventory_2_outlined,
                    color: YugmaColors.textMuted,
                    size: 48,
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.inventory_2_outlined,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/inventory_sku.dart -TotalCount 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 756ms:
// =============================================================================
// InventorySku â€” Freezed model for /shops/{shopId}/inventory/{skuId}.
//
// Schema per SAD Â§5 InventorySku entity. Each almirah SKU has name (both
// Devanagari and English), category, material, dimensions, base price with
// a "negotiable down to" floor the shopkeeper never exposes to customers,
// Golden Hour photo refs + working-light fallback URLs, voice note refs,
// and occasion tags for curated shortlist membership.
//
// Consumed by PRD B1.4 (curated shortlists read via SKU IDs), B1.5 (SKU
// detail), S4.3 (ops inventory create), S4.4 (ops inventory edit), S4.5
// (Golden Hour photo attach), B1.6 (voice note attach).
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'inventory_sku.freezed.dart';
part 'inventory_sku.g.dart';

/// Category of almirah / wardrobe / storage furniture. Domain-grounded
/// (NOT generic product categories) â€” matches the actual product range
/// of an Ayodhya almirah shop per Brief Â§7 + Shopkeeper Onboarding
/// Playbook Â§2 catalog breakdown.
enum SkuCategory {
  /// Traditional steel almirah (Godrej-style, brass lock).
  @JsonValue('steel_almirah')
  steelAlmirah,

  /// Wooden wardrobe â€” typically sheesham, teak, or mango wood.
  @JsonValue('wooden_wardrobe')
  woodenWardrobe,

  /// Modular / knock-down wardrobes (laminate or ply construction).
  @JsonValue('modular')
  modular,

  /// Dressing table (common adjacent purchase in wedding shortlists).
  @JsonValue('dressing')
  dressing,

  /// Side cabinet / night stand (bedroom-set adjacency).
  @JsonValue('side_cabinet')
  sideCabinet,
}

/// Material type. Affects durability claims + price positioning.
enum SkuMaterial {
  /// Steel sheet construction â€” traditional Godrej-style almirah.
  @JsonValue('steel')
  steel,

  /// Solid sheesham (Indian rosewood) â€” heavy, durable, higher price.
  @JsonValue('wood_sheesham')
  woodSheesham,

  /// Solid teak â€” premium wood, highest price tier.
  @JsonValue('wood_teak')
  woodTeak,

  /// Ply / laminate construction â€” modular, lighter, budget-friendly.
  @JsonValue('ply_laminate')
  plyLaminate,
}

/// Dimensions in centimeters. Indian market uses cm, not inches.
@freezed
class SkuDimensions with _$SkuDimensions {
  /// Create dimensions. All three values are required so the customer
  /// app can render a clean "152 Ã— 92 Ã— 51 cm" format without null-checks.
  const factory SkuDimensions({
    required int heightCm,
    required int widthCm,
    required int depthCm,
  }) = _SkuDimensions;

  /// JSON round-trip for Firestore serialization.
  factory SkuDimensions.fromJson(Map<String, dynamic> json) =>
      _$SkuDimensionsFromJson(json);
}

/// The inventory SKU document.
@freezed
class InventorySku with _$InventorySku {
  /// Construct an InventorySku.
  const factory InventorySku({
    required String skuId,
    required String shopId,

    /// Primary display name (English or Hindi, shopkeeper's choice â€” the
    /// Devanagari variant lives in [nameDevanagari]).
    required String name,

    /// Devanagari name â€” the source-of-truth per Brief Constraint 4 + the
    /// shopkeeper's own naming. Customer app shows THIS as the dominant
    /// label; [name] is the fallback for the English toggle.
    required String nameDevanagari,

    /// Short description â€” 1 line, plain, shopkeeper's register. Never
    /// marketing copy ("à¤¶à¥à¤°à¥‡à¤·à¥à¤  / à¤¸à¤°à¥à¤µà¥‹à¤¤à¥à¤¤à¤® / à¤—à¥à¤£à¤µà¤¤à¥à¤¤à¤¾" forbidden per Constraint 10).
    @Default('') String description,
    required SkuCategory category,
    required SkuMaterial material,
    required SkuDimensions dimensions,

    /// Base price in INR rupees (paise omitted â€” v1 almirahs are round
    /// rupees at this market's price point).
    required int basePrice,

    /// The lowest price the shopkeeper will negotiate to. NEVER shown to
    /// the customer directly â€” this is a shopkeeper-only field consumed
    /// by the C3.3 discount approval flow and by the S4.12 Settings.
    required int negotiableDownTo,

    /// Human-readable stock status. v1 uses a simple bool; v1.5 can add
    /// reservation / hold semantics.
    @Default(true) bool inStock,

    /// Integer count, or null if the shopkeeper doesn't track quantities.
    int? stockCount,

    /// Golden Hour photo IDs (refs into the `goldenHourPhotos` sub-
    /// collection). Ordered â€” index 0 is the hero photo for this SKU.
    @Default(<String>[]) List<String> goldenHourPhotoIds,

    /// Working-light fallback photo URLs (used before Golden Hour photos
    /// exist for a newly-added SKU, or when the customer taps
    /// `à¤…à¤¸à¤²à¥€ à¤°à¥‚à¤ª à¤¦à¤¿à¤–à¤¾à¤‡à¤` to see the unfiltered shop-light version).
    @Default(<String>[]) List<String> fallbackPhotoUrls,

    /// Voice note IDs (refs into the `voiceNotes` collection). Ordered â€”
    /// index 0 is the primary voice note played inline in B1.5 SKU detail.
    @Default(<String>[]) List<String> voiceNoteIds,

    /// Occasion tags determining which curated shortlists this SKU
    /// belongs to. Values map to [ShortlistOccasion] in
    /// `curated_shortlist.dart`. Example: `['shaadi', 'beti_ka_ghar']` means
    /// this SKU appears in both the wedding and daughter's-new-home shortlists.
    @Default(<String>[]) List<String> occasionTags,
    required DateTime createdAt,
    DateTime? updatedAt,

    /// Soft-delete flag. Per PRD PQ-D locked answer, v1 never hard-deletes
    /// SKUs â€” removed SKUs are marked inactive so past Project line-items
    /// still resolve.
    @Default(true) bool isActive,
  }) = _InventorySku;

  /// JSON round-trip for Firestore serialization.
  factory InventorySku.fromJson(Map<String, dynamic> json) =>
      _$InventorySkuFromJson(json);

  const InventorySku._();

  /// True iff the SKU has at least one Golden Hour photo captured. When
  /// false, the B1.5 UI shows a "à¤œà¤²à¥à¤¦ à¤¹à¥€ à¤…à¤¸à¤²à¥€ à¤°à¥‚à¤ª" (real form coming soon)
  /// badge on the working-light fallback.
  bool get hasGoldenHourPhoto => goldenHourPhotoIds.isNotEmpty;

  /// True iff the SKU has at least one voice note attached. When false,
  /// the B1.5 "à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾ is is almirah ke baare mein..." section is
  /// suppressed rather than rendered with a placeholder.
  bool get hasVoiceNote => voiceNoteIds.isNotEmpty;
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart -TotalCount 280; rg "goldenHourPhotoIds|fallbackPhotoUrls|golden_hour" -n apps/shopkeeper_app packages/lib_core | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 872ms:
// =============================================================================
// GoldenHourCaptureScreen â€” S4.5: golden hour photo capture for SKUs.
//
// AC #1: from SKU detail, button opens device camera
// AC #2: raking light guide overlay (placeholder in v1)
// AC #3: preview with save options
// AC #4: upload to Cloudinary via MediaStore
// AC #5: GoldenHourPhoto Firestore doc created
// AC #6: SKU goldenHourPhotoIds updated
// AC #7: customer sees on next view
// =============================================================================

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lib_core/lib_core.dart';

import '../../main.dart';

/// S4.5 â€” Golden Hour photo capture screen.
///
/// Opens the device camera, captures a photo, uploads via MediaStore,
/// creates a GoldenHourPhoto doc, and updates the SKU's photo array.
class GoldenHourCaptureScreen extends ConsumerStatefulWidget {
  const GoldenHourCaptureScreen({
    super.key,
    required this.skuId,
    required this.skuName,
  });

  final String skuId;
  final String skuName;

  @override
  ConsumerState<GoldenHourCaptureScreen> createState() =>
      _GoldenHourCaptureScreenState();
}

class _GoldenHourCaptureScreenState
    extends ConsumerState<GoldenHourCaptureScreen> {
  Uint8List? _capturedBytes;
  bool _uploading = false;
  String _selectedTier = 'hero'; // 'hero' or 'working'
  // F012/SU003 fix: use AppStrings instead of hardcoded Devanagari.
  final AppStrings _strings = const AppStringsHi();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          _strings.goldenHourTitle,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
            color: YugmaColors.textOnPrimary,
          ),
        ),
      ),
      body: _capturedBytes == null ? _buildCaptureView() : _buildPreview(),
    );
  }

  Widget _buildCaptureView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // AC #2: raking light guide placeholder
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              border: Border.all(
                color: YugmaColors.accent.withValues(alpha: 0.5),
                width: 2,
              ),
              borderRadius: BorderRadius.circular(YugmaRadius.lg),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.wb_sunny_outlined,
                  color: YugmaColors.accent,
                  size: 48,
                ),
                const SizedBox(height: YugmaSpacing.s2),
                Text(
                  _strings.goldenHourLightGuide,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: YugmaFonts.devaBody,
                    fontSize: YugmaTypeScale.caption,
                    color: YugmaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: YugmaSpacing.s1),
                Text(
                  widget.skuName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: YugmaFonts.devaBody,
                    fontSize: YugmaTypeScale.body,
                    fontWeight: FontWeight.w600,
                    color: YugmaColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: YugmaSpacing.s8),
          // Camera button â€” uses image_picker pattern but simplified
          // to just pick from gallery for now (camera requires platform config)
          SizedBox(
            width: 80,
            height: 80,
            child: ElevatedButton(
              onPressed: _capturePhoto,
              style: ElevatedButton.styleFrom(
                backgroundColor: YugmaColors.primary,
                shape: const CircleBorder(),
              ),
              child: Icon(
                Icons.camera_alt,
                color: YugmaColors.textOnPrimary,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s2),
          Text(
            _strings.goldenHourCaptureButton,
            style: TextStyle(
              fontFamily: YugmaFonts.devaBody,
              fontSize: YugmaTypeScale.caption,
              color: YugmaColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  /// Capture a photo using the device camera via image_picker.
  Future<void> _capturePhoto() async {
    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (photo == null) return; // User cancelled camera.

    final bytes = await photo.readAsBytes();
    setState(() {
      _capturedBytes = bytes;
    });
  }

  Widget _buildPreview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(YugmaSpacing.s4),
      child: Column(
        children: [
          // Photo preview
          Container(
            width: double.infinity,
            height: 300,
            decoration: BoxDecoration(
              color: YugmaColors.divider,
              borderRadius: BorderRadius.circular(YugmaRadius.lg),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(YugmaRadius.lg),
              child: Image.memory(
                _capturedBytes!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 300,
              ),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s4),

          // AC #3: tier selection
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  selected: _selectedTier == 'hero',
                  label: Text(
                    _strings.goldenHourHeroLabel,
                    style: TextStyle(fontFamily: YugmaFonts.devaBody),
                  ),
                  selectedColor: YugmaColors.primary.withValues(alpha: 0.15),
                  onSelected: (_) => setState(() => _selectedTier = 'hero'),
                ),
              ),
              const SizedBox(width: YugmaSpacing.s2),
              Expanded(
                child: ChoiceChip(
                  selected: _selectedTier == 'working',
                  label: Text(
                    _strings.goldenHourWorkingLabel,
                    style: TextStyle(fontFamily: YugmaFonts.devaBody),
                  ),
                  selectedColor: YugmaColors.primary.withValues(alpha: 0.15),
                  onSelected: (_) => setState(() => _selectedTier = 'working'),
                ),
              ),
            ],
          ),
          const SizedBox(height: YugmaSpacing.s4),

          // Save + retake buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _capturedBytes = null),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: YugmaColors.textSecondary,
                  ),
                  child: Text(
                    _strings.goldenHourRetake,
                    style: TextStyle(fontFamily: YugmaFonts.devaBody),
                  ),
                ),
              ),
              const SizedBox(width: YugmaSpacing.s2),
              Expanded(
                child: ElevatedButton(
                  onPressed: _uploading ? null : _upload,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: YugmaColors.primary,
                    foregroundColor: YugmaColors.textOnPrimary,
                    textStyle: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: _uploading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: YugmaColors.textOnPrimary,
                          ),
                        )
                      : Text(_strings.goldenHourSave),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _upload() async {
    if (_capturedBytes == null) return;
    setState(() => _uploading = true);

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final photoId = 'gh_${DateTime.now().millisecondsSinceEpoch}';

    try {
      // AC #4: upload to Cloudinary via shared MediaStore provider
      final mediaStore = ref.read(mediaStoreProvider);
      await mediaStore.uploadCatalogImage(
packages/lib_core\test\components\browse_test.dart:18:import 'package:lib_core/src/components/browse/golden_hour_photo_view.dart';
packages/lib_core\test\components\browse_test.dart:57:  List<String> goldenHourPhotoIds = const [],
packages/lib_core\test\components\browse_test.dart:58:  List<String> fallbackPhotoUrls = const [],
packages/lib_core\test\components\browse_test.dart:75:    goldenHourPhotoIds: goldenHourPhotoIds,
packages/lib_core\test\components\browse_test.dart:76:    fallbackPhotoUrls: fallbackPhotoUrls,
apps/shopkeeper_app\test\inventory_test.dart:316:      expect(sku.goldenHourPhotoIds, isEmpty);
packages/lib_core\test\models\sprint3_models_test.dart:200:        goldenHourPhotoIds: const <String>['ghp_01'],
packages/lib_core\lib\src\components\browse\sku_detail_card.dart:60:    for (final url in widget.sku.fallbackPhotoUrls) {
packages/lib_core\lib\src\components\browse\shortlist_screen.dart:87:          thumbnailUrl: sku.goldenHourPhotoIds.isNotEmpty
packages/lib_core\lib\src\components\browse\shortlist_screen.dart:89:              : (sku.fallbackPhotoUrls.isNotEmpty
packages/lib_core\lib\src\components\browse\shortlist_screen.dart:90:                  ? sku.fallbackPhotoUrls.first
apps/shopkeeper_app\lib\routes\router.dart:31:import '../features/inventory/golden_hour_capture_screen.dart';
packages/lib_core\lib\src\components\browse\browse_barrel.dart:6:export 'golden_hour_photo_view.dart';
packages/lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:269:                final imageUrl = product.fallbackPhotoUrls.isNotEmpty
packages/lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:270:                    ? product.fallbackPhotoUrls.first
packages/lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1089:    final imageUrl = product.fallbackPhotoUrls.isNotEmpty
packages/lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:1090:        ? product.fallbackPhotoUrls.first
packages/lib_core\lib\src\repositories\inventory_sku_repo.dart:13://   - PRD S4.5 (Golden Hour photo attach — updates goldenHourPhotoIds)
apps/shopkeeper_app\lib\features\curation\curation_screen.dart:473:    final imageUrl = sku != null && sku!.fallbackPhotoUrls.isNotEmpty
apps/shopkeeper_app\lib\features\curation\curation_screen.dart:474:        ? sku!.fallbackPhotoUrls.first
packages/lib_core\lib\src\feature_flags\feature_flags.dart:45:  static const String goldenHourPhotoEnabled = 'golden_hour_photo_enabled';
apps/shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:248:        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
apps/shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:9:// AC #6: SKU goldenHourPhotoIds updated
apps/shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:291:          .collection('golden_hour_photos')
apps/shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:302:      // AC #6: append to SKU's goldenHourPhotoIds
apps/shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:309:        'goldenHourPhotoIds': FieldValue.arrayUnion([photoId]),
apps/shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:508:        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
packages/lib_core\lib\src\models\inventory_sku.dart:123:    @Default(<String>[]) List<String> goldenHourPhotoIds,
packages/lib_core\lib\src\models\inventory_sku.dart:128:    @Default(<String>[]) List<String> fallbackPhotoUrls,
packages/lib_core\lib\src\models\inventory_sku.dart:157:  bool get hasGoldenHourPhoto => goldenHourPhotoIds.isNotEmpty;
packages/lib_core\lib\src\adapters\media_store.dart:32:  /// `shops/{shopId}/golden_hour_photos/{photoId}` per SAD §5. Consumed by
apps/shopkeeper_app\lib\features\inventory\create_sku_screen.dart:27:import 'golden_hour_capture_screen.dart';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart -TotalCount 360 | Select-Object -Skip 260 -First 90; Get-Content packages/lib_core/lib/src/components/browse/shortlist_screen.dart -TotalCount 130' in C:\Alok\Business Projects\Almira-Project
 succeeded in 828ms:
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _upload() async {
    if (_capturedBytes == null) return;
    setState(() => _uploading = true);

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final photoId = 'gh_${DateTime.now().millisecondsSinceEpoch}';

    try {
      // AC #4: upload to Cloudinary via shared MediaStore provider
      final mediaStore = ref.read(mediaStoreProvider);
      await mediaStore.uploadCatalogImage(
        bytes: _capturedBytes!,
        shopId: shopId,
        type: CatalogMediaType.goldenHour,
        metadata: {'photoId': photoId, 'skuId': widget.skuId},
      );

      // AC #5: create GoldenHourPhoto Firestore doc
      await FirebaseFirestore.instance
          .collection('shops')
          .doc(shopId)
          .collection('golden_hour_photos')
          .doc(photoId)
          .set(<String, dynamic>{
        'photoId': photoId,
        'shopId': shopId,
        'skuId': widget.skuId,
        'tier': _selectedTier,
        'capturedAt': FieldValue.serverTimestamp(),
        'sizeBytes': _capturedBytes!.length,
      });

      // AC #6: append to SKU's goldenHourPhotoIds
      await FirebaseFirestore.instance
          .collection('shops')
          .doc(shopId)
          .collection('inventory')
          .doc(widget.skuId)
          .set(<String, dynamic>{
        'goldenHourPhotoIds': FieldValue.arrayUnion([photoId]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Golden Hour à¤«à¤¼à¥‹à¤Ÿà¥‹ à¤¸à¤¹à¥‡à¤œà¤¾ à¤—à¤¯à¤¾')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }
}
// =============================================================================
// ShortlistScreen â€” vertical scroll of EXACTLY 6 SKU cards for a curated
// shortlist occasion.
//
// Per PRD B1.4 AC #2: finite, NOT paginated. The list is EXACTLY 6 cards
// maximum â€” the finiteness IS the feature.
//
// Per PRD B1.4 AC #5: if the shortlist is empty (shopkeeper hasn't curated
// yet), renders the "Sunil-bhaiya ne abhi tak nahi chuna" empty state.
//
// All strings come from AppStrings via parameters â€” no hardcoded Devanagari.
// All colors via context.yugmaTheme per ADR-003.
// =============================================================================

import 'package:flutter/material.dart';

import '../../locale/strings_base.dart';
import '../../models/curated_shortlist.dart';
import '../../models/inventory_sku.dart';
import '../../theme/tokens.dart';
import '../../theme/yugma_theme_extension.dart';
import 'curated_shortlist_card.dart';

/// Vertical scroll screen showing the SKU cards in a curated shortlist.
///
/// The screen title comes from the [shortlist]'s occasion title. The body
/// is either a list of [CuratedShortlistCard]s or an empty-state message.
class ShortlistScreen extends StatelessWidget {
  /// The curated shortlist metadata (occasion, title, SKU IDs).
  final CuratedShortlist shortlist;

  /// Resolved SKU models for each ID in [shortlist.skuIdsInOrder].
  /// Must be in the same order as the shortlist. Entries that failed to
  /// resolve should be omitted (the card count may be < 6).
  final List<InventorySku> skus;

  /// Locale-resolved strings for all labels.
  final AppStrings strings;

  /// Called when the user taps a SKU card. Receives the tapped SKU.
  final ValueChanged<InventorySku>? onSkuTap;

  const ShortlistScreen({
    super.key,
    required this.shortlist,
    required this.skus,
    required this.strings,
    this.onSkuTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;

    return Scaffold(
      backgroundColor: theme.shopBackground,
      appBar: AppBar(
        backgroundColor: theme.shopBackground,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.shopPrimary),
        title: Text(
          _shortlistTitle(shortlist.occasion),
          style: theme.h2Deva,
        ),
      ),
      body:
          shortlist.isCurated ? _buildSkuList(theme) : _buildEmptyState(theme),
    );
  }

  Widget _buildSkuList(YugmaThemeExtension theme) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: YugmaSpacing.s4),
      itemCount: skus.length,
      itemBuilder: (context, index) {
        final sku = skus[index];
        return CuratedShortlistCard(
          nameDevanagari: sku.nameDevanagari,
          nameEnglish: sku.name,
          materialLabel: _materialLabel(sku.material),
          dimensionsLabel:
              '${sku.dimensions.heightCm} \u00D7 ${sku.dimensions.widthCm} \u00D7 ${sku.dimensions.depthCm} cm',
          priceInr: sku.basePrice,
          negotiable: sku.negotiableDownTo < sku.basePrice,
          negotiableLabel: strings.skuNegotiableLabel,
          topPickBadgeLabel: strings.skuTopPickBadge,
          thumbnailUrl: sku.goldenHourPhotoIds.isNotEmpty
              ? null // Photo URL resolution is done at the consuming app level
              : (sku.fallbackPhotoUrls.isNotEmpty
                  ? sku.fallbackPhotoUrls.first
                  : null),
          isShopkeepersTopPick:
              true, // All cards in a curated shortlist get the badge per B1.4 AC #4
          description: sku.description,
          onTap: () => onSkuTap?.call(sku),
        );
      },
    );
  }

  Widget _buildEmptyState(YugmaThemeExtension theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(YugmaSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: theme.shopTextMuted,
            ),
            const SizedBox(height: YugmaSpacing.s4),
            Text(
              strings.emptyShortlistNotYetCurated,
              style: theme.bodyDeva.copyWith(color: theme.shopTextMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Resolve the shortlist title from AppStrings based on the occasion.
  String _shortlistTitle(ShortlistOccasion occasion) {
    switch (occasion) {
      case ShortlistOccasion.shaadi:
        return strings.shortlistTitleShaadi;
      case ShortlistOccasion.nayaGhar:

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "uploadCatalogImage" -n packages apps | Select-Object -First 100; Get-Content packages/lib_core/lib/src/adapters/media_store.dart -TotalCount 340' in C:\Alok\Business Projects\Almira-Project
 succeeded in 778ms:
packages\lib_core\test\adapters\media_store_r2_test.dart:18:    test('uploadCatalogImage throws UnimplementedError', () {
packages\lib_core\test\adapters\media_store_r2_test.dart:20:        () => adapter.uploadCatalogImage(
packages\lib_core\test\adapters\media_store_default_test.dart:6://   - uploadCatalogImage: kill-switch short-circuit + notYetWired Phase 1 state
packages\lib_core\test\adapters\media_store_default_test.dart:92:    // uploadCatalogImage — Phase 1 notYetWired + kill-switch
packages\lib_core\test\adapters\media_store_default_test.dart:95:    group('uploadCatalogImage', () {
packages\lib_core\test\adapters\media_store_default_test.dart:102:            adapter.uploadCatalogImage(
packages\lib_core\test\adapters\media_store_default_test.dart:128:            killedAdapter.uploadCatalogImage(
packages\lib_core\test\adapters\media_store_default_test.dart:158:            await killedAdapter.uploadCatalogImage(
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:46:    /// Consumed by `MediaStoreCloudinaryFirebase.uploadCatalogImage`.
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:138:  /// Synchronous probe used by `MediaStoreCloudinaryFirebase.uploadCatalogImage`.
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:280:      await mediaStore.uploadCatalogImage(
packages\lib_core\lib\src\adapters\media_store_r2.dart:38:  Future<CatalogUploadResult> uploadCatalogImage({
packages\lib_core\lib\src\adapters\media_store_r2.dart:44:      _unimplemented('uploadCatalogImage');
packages\lib_core\lib\src\adapters\media_store.dart:126:  /// Phase 1 (Sprint 2 prep) returns this from `uploadCatalogImage`. Real
packages\lib_core\lib\src\adapters\media_store.dart:188:  Future<CatalogUploadResult> uploadCatalogImage({
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:69:  Future<CatalogUploadResult> uploadCatalogImage({
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:80:        'uploadCatalogImage blocked: kill-switch active (shop=$shopId)',
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:113:      _log.info('uploadCatalogImage: stored in Firebase Storage ($path)');
packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:122:      _log.severe('uploadCatalogImage failed: $e');
packages\lib_core\lib\src\adapters\media_store_factory.dart:57:  /// acceptable in Phase 1 because `uploadCatalogImage` throws `notYetWired`
packages\lib_core\lib\src\adapters\media_store_factory.dart:62:  /// the default implementation short-circuits `uploadCatalogImage` on kill-switch
// =============================================================================
// MediaStore â€” The second of the Three Adapters (R3 mitigation per ADR-006).
//
// Abstracts catalog image storage + voice note audio storage so the
// Cloudinary-to-Cloudflare-R2 migration path (SAD ADR-014, activated at
// shop #20+) does not require rewriting image-rendering code.
//
// Default implementation pairs:
//   - Cloudinary Free tier (25 credits/month) for catalog images
//   - Firebase Storage for voice notes (Firebase Storage free tier is generous)
//
// See SAD Â§1 "Three Adapters" paragraph for the architectural contract.
// See PRD I6.6 for the acceptance criteria this interface satisfies.
// See SAD Â§5 GoldenHourPhoto + VoiceNote entities for the Firestore shapes
// that hold references to what this adapter stores.
// =============================================================================

/// The category of catalog media being uploaded. Drives the Cloudinary
/// public_id naming convention and any per-category transformation defaults.
///
/// Note: voice notes are NOT a catalog media type â€” they have their own
/// dedicated `uploadVoiceNote` / `getVoiceNoteUrl` methods because their
/// storage backend (Firebase Storage) is different from catalog images
/// (Cloudinary) in the default implementation, and their access pattern
/// (inline playback in chat + SKU detail) is distinct from catalog browsing.
enum CatalogMediaType {
  /// Main photo for an InventorySku (the "hero" image shown in the curated
  /// shortlist card). Consumed by B1.4 / B1.5.
  skuPrimary,

  /// A raking-light "golden hour" photo for an SKU. References stored in
  /// `shops/{shopId}/golden_hour_photos/{photoId}` per SAD Â§5. Consumed by
  /// B1.5 via the `à¤…à¤¸à¤²à¥€ à¤°à¥‚à¤ª à¤¦à¤¿à¤–à¤¾à¤‡à¤` toggle.
  goldenHour,

  /// The shopkeeper's face photo shown on `BharosaLanding` (B1.2) and the
  /// marketing site hero (M5.1). Stored against `ShopThemeTokens.shopkeeperFaceUrl`.
  ///
  /// **D4 note:** in the current implementation of B1.2, if no face photo
  /// has been uploaded (consent pending), the landing renders the
  /// Devanagari-initial-circle fallback defined in the frontend-design-bundle.
  /// Upload is a pure config swap â€” no code change â€” when consent lands.
  shopkeeperFace,

  /// The shop's logo. Stored against `ShopThemeTokens.logoUrl`.
  shopLogo,

  /// Generic shop branding asset (banner, promotional image). Rarely used
  /// in v1; placeholder for v1.5 promotional engine.
  branding,
}

/// Result of a successful catalog image upload. Immutable â€” all fields are
/// `final`.
///
/// The [publicId] is what callers store in Firestore (on `GoldenHourPhoto`,
/// `ShopThemeTokens`, etc.). The [url] is a ready-to-render URL at the
/// default transformation (`q_auto,f_auto`); for custom transformations use
/// [MediaStore.getCatalogUrl] with the stored publicId.
class CatalogUploadResult {
  /// Create a result record. `publicId` and `url` are required; the
  /// dimension and size fields are best-effort (not every backend reports them).
  const CatalogUploadResult({
    required this.publicId,
    required this.url,
    this.width,
    this.height,
    this.sizeBytes,
  });

  /// Backend-specific stable identifier. For Cloudinary: the `public_id`
  /// (e.g., `shops/sunil-trading-company/catalog/sku_primary/abc123`).
  /// For R2: an equivalent object key.
  final String publicId;

  /// Default-transformation URL ready to hand to `Image.network`.
  final String url;

  /// Image width in pixels, if the backend reported it. Callers can use
  /// this for aspect-ratio placeholders to avoid layout shift on first paint.
  final int? width;

  /// Image height in pixels, if the backend reported it.
  final int? height;

  /// Uploaded size in bytes, for cost telemetry (S4.16 depends on this
  /// field â€” see PRD S4.16 AC for the counter-increment side effect).
  final int? sizeBytes;

  @override
  String toString() => 'CatalogUploadResult(publicId: $publicId, url: $url)';
}

/// Normalized error codes for MediaStore operations. Every implementation
/// MUST map its native errors to one of these so screens can route on a
/// stable enum instead of catching backend-specific exceptions.
enum MediaStoreErrorCode {
  /// The upload request reached the backend but the backend rejected it
  /// (bad file type, corrupt payload, validation failure).
  uploadFailed,

  /// The requested publicId / voice note id does not exist in the backend.
  notFound,

  /// Cloudinary 25-credit/month ceiling reached OR Firebase Storage 5 GB
  /// ceiling reached OR `mediaCostMonitor` Cloud Function (SAD Â§7 Function 7)
  /// has tripped its warning threshold. Callers should surface a friendly
  /// "cannot upload right now" message and queue the bytes for retry.
  quotaExhausted,

  /// Network failure â€” no connectivity, timeout, DNS, or transient HTTP error.
  network,

  /// App Check / Firestore rule rejected the caller. Indicates either a
  /// real auth bug or a tampered client.
  unauthorized,

  /// The `cloudinary_uploads_blocked` kill-switch flag is currently true
  /// (set by `killSwitchOnBudgetAlert` Cloud Function per SAD Â§7 Function 1).
  /// Upload is refused client-side BEFORE any network call, honoring PRD
  /// I6.7 AC #7 (<5s propagation from Firestore listener). Caller should
  /// surface a "à¤…à¤­à¥€ upload à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹ à¤°à¤¹à¤¾" message and NOT retry automatically.
  killSwitchActive,

  /// The signed-upload Cloud Function for Cloudinary is not yet deployed.
  /// Phase 1 (Sprint 2 prep) returns this from `uploadCatalogImage`. Real
  /// signed upload lands in Sprint 2 alongside B1.2 when the Cloud Function
  /// deploys. Voice note uploads via Firebase Storage are NOT affected â€”
  /// they work from Phase 1.
  notYetWired,

  /// Underlying provider rejected the request for a reason we don't model.
  unknown,
}

/// Normalized exception thrown by MediaStore implementations.
class MediaStoreException implements Exception {
  /// Wrap a normalized error code and a human-readable message. The optional
  /// [cause] is the underlying backend exception for debugging / Crashlytics.
  const MediaStoreException(this.code, this.message, [this.cause]);

  /// Normalized error code callers can route on.
  final MediaStoreErrorCode code;

  /// Human-readable error description.
  final String message;

  /// Underlying backend exception (Firebase Storage, Cloudinary, etc.).
  final Object? cause;

  @override
  String toString() => 'MediaStoreException($code): $message';
}

/// The adapter interface itself.
///
/// Every implementation MUST honor these contracts:
///
///   1. Every method takes `shopId` as an explicit parameter â€” there is no
///      ambient shop state. This is non-negotiable for PRD Standing Rule 7
///      (Cloud Storage paths are shop-scoped) and for the cross-tenant
///      integrity test.
///   2. [getCatalogUrl] is a pure function â€” no network IO, no caching,
///      no ambient state. It just builds a URL from a publicId.
///   3. [uploadVoiceNote] uses the exact path convention
///      `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
///      per PRD I6.6 AC #6 and the locked Q2 decision.
///   4. Errors are normalized to [MediaStoreException] â€” implementations
///      MUST NOT leak backend-specific exceptions (`FirebaseException`,
///      Cloudinary HTTP errors, etc.) to callers.
///   5. Kill-switch flags (`cloudinary_uploads_blocked`) are checked BEFORE
///      any network call, so the <5s propagation budget in PRD I6.7 AC #7
///      is met without needing a retry.
abstract class MediaStore {
  /// Upload a catalog image.
  ///
  /// Returns a [CatalogUploadResult] whose [CatalogUploadResult.publicId]
  /// the caller stores in Firestore (on `GoldenHourPhoto`, `ShopThemeTokens`,
  /// or `InventorySku`) as the reference to this upload.
  ///
  /// May throw [MediaStoreException] with codes:
  ///   - [MediaStoreErrorCode.killSwitchActive] â€” `cloudinary_uploads_blocked` is true
  ///   - [MediaStoreErrorCode.quotaExhausted] â€” Cloudinary credits exhausted
  ///   - [MediaStoreErrorCode.network]
  ///   - [MediaStoreErrorCode.uploadFailed]
  ///   - [MediaStoreErrorCode.notYetWired] â€” Phase 1 default implementation
  ///     returns this until Sprint 2 deploys the signed-upload Cloud Function
  Future<CatalogUploadResult> uploadCatalogImage({
    required List<int> bytes,
    required String shopId,
    required CatalogMediaType type,
    Map<String, String>? metadata,
  });

  /// Build a transformation URL for a previously-uploaded catalog image.
  ///
  /// This is a pure function â€” no network IO. Implementations map
  /// [transform] to their backend's transformation syntax:
  ///
  ///   - Cloudinary: the string is embedded verbatim (e.g., `"q_auto,f_auto,w_400"`)
  ///   - R2: mapped to R2-equivalent query parameters where possible
  ///
  /// Passing `null` returns the default-transformation URL (equivalent to
  /// `"q_auto,f_auto"` under Cloudinary).
  String getCatalogUrl(String publicId, {String? transform});

  /// Upload a voice note audio file to shop-scoped Cloud Storage.
  ///
  /// Path contract (PRD I6.6 AC #6 + PRD Standing Rule 7 + locked Q2):
  ///   `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
  ///
  /// The [voiceNoteId] is the same ID used for the Firestore VoiceNote
  /// document under `shops/{shopId}/voice_notes/{voiceNoteId}` per SAD Â§5.
  /// Caller is responsible for generating the ID (ULID convention: `vn_<ulid>`).
  ///
  /// May throw [MediaStoreException] with codes:
  ///   - [MediaStoreErrorCode.network]
  ///   - [MediaStoreErrorCode.unauthorized] â€” Storage rule rejection
  ///   - [MediaStoreErrorCode.quotaExhausted] â€” Firebase Storage 5 GB ceiling
  ///   - [MediaStoreErrorCode.uploadFailed]
  Future<void> uploadVoiceNote({
    required List<int> bytes,
    required String shopId,
    required String voiceNoteId,
  });

  /// Get a download URL for a previously-uploaded voice note.
  ///
  /// The default implementation uses Firebase Storage's `getDownloadURL()`
  /// which returns a long-lived public URL appropriate for inline audio
  /// playback in the customer app chat screen and SKU detail screen.
  ///
  /// May throw [MediaStoreException] with codes:
  ///   - [MediaStoreErrorCode.notFound] â€” voice note doesn't exist
  ///   - [MediaStoreErrorCode.network]
  ///   - [MediaStoreErrorCode.unauthorized]
  Future<String> getVoiceNoteUrl({
    required String shopId,
    required String voiceNoteId,
  });
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 666ms:
diff --git a/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart b/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
index e9cc5b1..bf7402b 100644
--- a/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
@@ -89,6 +89,7 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
@@ -235,6 +236,61 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
   }
 }
 
+/// Visual product cue for fast stock recognition in the ops list.
+class _SkuThumbnail extends StatelessWidget {
+  const _SkuThumbnail({required this.sku});
+
+  final InventorySku sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl =
+        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.md),
+      child: Container(
+        width: 66,
+        height: 84,
+        decoration: BoxDecoration(
+          color: YugmaColors.surface,
+          border: Border.all(color: YugmaColors.divider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                sku.hasGoldenHourPhoto
+                    ? Icons.photo_camera_outlined
+                    : Icons.inventory_2_outlined,
+                color: YugmaColors.textMuted,
+                size: 28,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: YugmaColors.textMuted,
+                  size: 28,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 18,
+                      height: 18,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: YugmaColors.primary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
+  }
+}
+
 /// Single SKU list tile — shows name, category, price, stock status.
 class _SkuListTile extends StatelessWidget {
   const _SkuListTile({required this.sku});
@@ -251,6 +307,8 @@ class _SkuListTile extends StatelessWidget {
       child: Row(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
+          _SkuThumbnail(sku: sku),
+          const SizedBox(width: YugmaSpacing.s3),
           // SKU info
           Expanded(
             child: Column(
@@ -259,6 +317,8 @@ class _SkuListTile extends StatelessWidget {
                 // Devanagari name
                 Text(
                   sku.nameDevanagari,
+                  maxLines: 2,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
                     fontFamily: YugmaFonts.devaBody,
                     fontSize: YugmaTypeScale.bodyLarge,
@@ -271,6 +331,8 @@ class _SkuListTile extends StatelessWidget {
                     padding: const EdgeInsets.only(top: YugmaSpacing.s1),
                     child: Text(
                       sku.name,
+                      maxLines: 2,
+                      overflow: TextOverflow.ellipsis,
                       style: TextStyle(
                         fontFamily: YugmaFonts.enBody,
                         fontSize: YugmaTypeScale.bodySmall,
@@ -282,6 +344,8 @@ class _SkuListTile extends StatelessWidget {
                 // Category + material
                 Text(
                   '${_categoryLabel(sku.category)} · ${_materialLabel(sku.material)}',
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
                     fontFamily: YugmaFonts.enBody,
                     fontSize: YugmaTypeScale.caption,
@@ -291,43 +355,51 @@ class _SkuListTile extends StatelessWidget {
               ],
             ),
           ),
+          const SizedBox(width: YugmaSpacing.s2),
           // Price + stock badge
-          Column(
-            crossAxisAlignment: CrossAxisAlignment.end,
-            children: [
-              Text(
-                '\u20b9${formatInr(sku.basePrice)}',
-                style: TextStyle(
-                  fontFamily: YugmaFonts.mono,
-                  fontSize: YugmaTypeScale.bodyLarge,
-                  color: YugmaColors.primary,
-                  fontWeight: FontWeight.w600,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s1),
-              Container(
-                padding: const EdgeInsets.symmetric(
-                  horizontal: YugmaSpacing.s2,
-                  vertical: YugmaSpacing.s1,
-                ),
-                decoration: BoxDecoration(
-                  color: sku.inStock
-                      ? YugmaColors.success.withValues(alpha: 0.12)
-                      : YugmaColors.error.withValues(alpha: 0.12),
-                  borderRadius: BorderRadius.circular(YugmaRadius.sm),
-                ),
-                child: Text(
-                  sku.inStock ? 'स्टॉक में' : 'खत्म',
+          SizedBox(
+            width: 76,
+            child: Column(
+              crossAxisAlignment: CrossAxisAlignment.end,
+              children: [
+                Text(
+                  '\u20b9${formatInr(sku.basePrice)}',
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
-                    fontFamily: YugmaFonts.enBody,
-                    fontSize: YugmaTypeScale.label,
-                    color:
-                        sku.inStock ? YugmaColors.success : YugmaColors.error,
+                    fontFamily: YugmaFonts.mono,
+                    fontSize: YugmaTypeScale.bodyLarge,
+                    color: YugmaColors.primary,
                     fontWeight: FontWeight.w600,
                   ),
                 ),
-              ),
-            ],
+                const SizedBox(height: YugmaSpacing.s1),
+                Container(
+                  padding: const EdgeInsets.symmetric(
+                    horizontal: YugmaSpacing.s2,
+                    vertical: YugmaSpacing.s1,
+                  ),
+                  decoration: BoxDecoration(
+                    color: sku.inStock
+                        ? YugmaColors.success.withValues(alpha: 0.12)
+                        : YugmaColors.error.withValues(alpha: 0.12),
+                    borderRadius: BorderRadius.circular(YugmaRadius.sm),
+                  ),
+                  child: Text(
+                    sku.inStock ? 'स्टॉक में' : 'खत्म',
+                    maxLines: 1,
+                    overflow: TextOverflow.ellipsis,
+                    style: TextStyle(
+                      fontFamily: YugmaFonts.enBody,
+                      fontSize: YugmaTypeScale.label,
+                      color:
+                          sku.inStock ? YugmaColors.success : YugmaColors.error,
+                      fontWeight: FontWeight.w600,
+                    ),
+                  ),
+                ),
+              ],
+            ),
           ),
         ],
       ),
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 636ms:
// =============================================================================
// InventoryListScreen â€” S4.3 inventory list with + FAB.
//
// Simple list of the shop's inventory SKUs with a FloatingActionButton to
// navigate to the SKU creation form. Real-time listener via Firestore
// snapshots ensures the customer sees new SKUs on next refresh (AC #4).
//
// The list is scoped to the shop via ShopIdProvider and streams all active
// SKUs. For v1 this is the full catalog (typical Ayodhya almirah shop has
// 20-60 SKUs â€” well within memory).
//
// Binding rules:
//   - ALL strings via AppStrings
//   - ALL theme via YugmaColors/YugmaFonts
//   - Indian number formatting for prices
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

/// Riverpod provider that streams the shop's inventory as a real-time list.
final inventoryListProvider =
    StreamProvider.autoDispose<List<InventorySku>>((ref) {
  final shopIdProvider = ref.watch(shopIdProviderProvider);
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('shops')
      .doc(shopIdProvider.shopId)
      .collection('inventory')
      .where('isActive', isEqualTo: true)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) {
            final raw = doc.data();
            return InventorySku.fromJson(<String, dynamic>{
              ...raw,
              'skuId': doc.id,
              'createdAt': _normalizeTimestamp(raw['createdAt']),
              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
            });
          }).toList());
});

/// Normalize Firestore Timestamp to ISO8601 string for Freezed parsing.
Object? _normalizeTimestamp(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is DateTime) return value.toIso8601String();
  return value;
}

/// The inventory list screen â€” shows all active SKUs with a + FAB.
class InventoryListScreen extends ConsumerStatefulWidget {
  const InventoryListScreen({super.key});

  @override
  ConsumerState<InventoryListScreen> createState() =>
      _InventoryListScreenState();
}

class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
  String _searchQuery = '';

  List<InventorySku> _filterSkus(List<InventorySku> skus) {
    if (_searchQuery.isEmpty) return skus;
    final q = _searchQuery.toLowerCase();
    return skus.where((sku) {
      return sku.nameDevanagari.toLowerCase().contains(q) ||
          sku.name.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();
    final inventoryAsync = ref.watch(inventoryListProvider);

    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          strings.inventoryTitle,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
            color: YugmaColors.textOnPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/inventory/create'),
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        tooltip: strings.createSkuButton,
        child: const Icon(Icons.add),
      ),
      body: inventoryAsync.when(
        loading: () => const YugmaListSkeleton(),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(YugmaSpacing.s4),
            child: Text(
              error.toString(),
              style: TextStyle(
                fontFamily: YugmaFonts.enBody,
                fontSize: YugmaTypeScale.body,
                color: YugmaColors.error,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (skus) {
          if (skus.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(YugmaSpacing.s8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: YugmaColors.textMuted,
                    ),
                    const SizedBox(height: YugmaSpacing.s4),
                    Text(
                      strings.inventoryEmpty,
                      style: TextStyle(
                        fontFamily: YugmaFonts.devaBody,
                        fontSize: YugmaTypeScale.body,
                        color: YugmaColors.textMuted,
                        height: YugmaLineHeights.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final filtered = _filterSkus(skus);

          return Column(
            children: [
              // Search field
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  YugmaSpacing.s4,
                  YugmaSpacing.s3,
                  YugmaSpacing.s4,
                  YugmaSpacing.s1,
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(
                    fontFamily: YugmaFonts.devaBody,
                    fontSize: YugmaTypeScale.body,
                    color: YugmaColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'à¤–à¥‹à¤œà¥‡à¤‚...',
                    hintStyle: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontSize: YugmaTypeScale.body,
                      color: YugmaColors.textMuted,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: YugmaColors.textMuted,
                    ),
                    filled: true,
                    fillColor: YugmaColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: YugmaSpacing.s4,
                      vertical: YugmaSpacing.s2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                      borderSide: BorderSide(color: YugmaColors.divider),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                      borderSide: BorderSide(color: YugmaColors.divider),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(YugmaRadius.md),
                      borderSide: BorderSide(color: YugmaColors.primary),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: YugmaColors.accent,
                  backgroundColor: YugmaColors.surface,
                  onRefresh: () async {
                    ref.invalidate(inventoryListProvider);
                    await Future<void>.delayed(
                        const Duration(milliseconds: 500));
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.only(
                      top: YugmaSpacing.s4,
                      bottom: YugmaSpacing.s16, // space for FAB
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: YugmaColors.divider,
                      indent: YugmaSpacing.s4,
                      endIndent: YugmaSpacing.s4,
                    ),
                    itemBuilder: (context, index) {
                      final sku = filtered[index];
                      return GestureDetector(
                        onTap: () => context.push('/inventory/${sku.skuId}'),
                        child: _SkuListTile(sku: sku),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Visual product cue for fast stock recognition in the ops list.
class _SkuThumbnail extends StatelessWidget {
  const _SkuThumbnail({required this.sku});

  final InventorySku sku;

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(YugmaRadius.md),
      child: Container(
        width: 66,
        height: 84,
        decoration: BoxDecoration(
          color: YugmaColors.surface,
          border: Border.all(color: YugmaColors.divider),
        ),
        child: imageUrl == null
            ? Icon(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 611ms:
diff --git a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
index 29bccc9..602b5cb 100644
--- a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
+++ b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
@@ -72,173 +72,179 @@ class _PresenceToggleScreenState extends ConsumerState<PresenceToggleScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: Padding(
-        padding: const EdgeInsets.all(YugmaSpacing.s4),
-        child: Column(
-          crossAxisAlignment: CrossAxisAlignment.start,
-          children: [
-            // Status options
-            ...PresenceStatus.values.map((status) {
-              final isSelected = _selected == status;
-              return Padding(
-                padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
-                child: InkWell(
-                  onTap: () => setState(() => _selected = status),
-                  borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s4),
-                    decoration: BoxDecoration(
-                      color: isSelected
-                          ? YugmaColors.primary.withValues(alpha: 0.08)
-                          : YugmaColors.surface,
-                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                      border: Border.all(
+      body: SafeArea(
+        child: Padding(
+          padding: const EdgeInsets.all(YugmaSpacing.s4),
+          child: Column(
+            crossAxisAlignment: CrossAxisAlignment.start,
+            children: [
+              // Status options
+              ...PresenceStatus.values.map((status) {
+                final isSelected = _selected == status;
+                return Padding(
+                  padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
+                  child: InkWell(
+                    onTap: () => setState(() => _selected = status),
+                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s4),
+                      decoration: BoxDecoration(
                         color: isSelected
-                            ? YugmaColors.primary
-                            : YugmaColors.divider,
-                        width: isSelected ? 2 : 1,
+                            ? YugmaColors.primary.withValues(alpha: 0.08)
+                            : YugmaColors.surface,
+                        borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                        border: Border.all(
+                          color: isSelected
+                              ? YugmaColors.primary
+                              : YugmaColors.divider,
+                          width: isSelected ? 2 : 1,
+                        ),
                       ),
-                    ),
-                    child: Row(
-                      children: [
-                        Icon(status.icon, color: YugmaColors.primary, size: 24),
-                        const SizedBox(width: YugmaSpacing.s3),
-                        Text(
-                          status.label(strings),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.body,
-                            fontWeight:
-                                isSelected ? FontWeight.w700 : FontWeight.w500,
-                            color: YugmaColors.textPrimary,
+                      child: Row(
+                        children: [
+                          Icon(status.icon,
+                              color: YugmaColors.primary, size: 24),
+                          const SizedBox(width: YugmaSpacing.s3),
+                          Text(
+                            status.label(strings),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.body,
+                              fontWeight: isSelected
+                                  ? FontWeight.w700
+                                  : FontWeight.w500,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
-                ),
-              );
-            }),
+                );
+              }),
 
-            // Return time (for away/atEvent)
-            if (_selected != PresenceStatus.available) ...[
-              const SizedBox(height: YugmaSpacing.s2),
-              TextField(
-                controller: _returnTimeController,
-                decoration: InputDecoration(
-                  labelText: strings.presenceReturnTimePrompt,
-                  labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
-                  hintText: strings.presenceReturnTimeDefault,
-                  border: OutlineInputBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Return time (for away/atEvent)
+              if (_selected != PresenceStatus.available) ...[
+                const SizedBox(height: YugmaSpacing.s2),
+                TextField(
+                  controller: _returnTimeController,
+                  decoration: InputDecoration(
+                    labelText: strings.presenceReturnTimePrompt,
+                    labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
+                    hintText: strings.presenceReturnTimeDefault,
+                    border: OutlineInputBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
+                  ),
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
                   ),
                 ),
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                ),
-              ),
-            ],
+              ],
 
-            // B-10: absence voice note (away / atEvent only)
-            if (_selected == PresenceStatus.away ||
-                _selected == PresenceStatus.atEvent) ...[
-              const SizedBox(height: YugmaSpacing.s3),
-              Text(
-                strings.presenceVoicePrompt,
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                  fontWeight: FontWeight.w600,
-                  color: YugmaColors.textPrimary,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s2),
-              if (_absenceVoiceNoteBytes != null)
-                Container(
-                  padding: const EdgeInsets.all(YugmaSpacing.s3),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.primary.withValues(alpha: 0.08),
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    border: Border.all(color: YugmaColors.primary),
+              // B-10: absence voice note (away / atEvent only)
+              if (_selected == PresenceStatus.away ||
+                  _selected == PresenceStatus.atEvent) ...[
+                const SizedBox(height: YugmaSpacing.s3),
+                Text(
+                  strings.presenceVoicePrompt,
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
+                    fontWeight: FontWeight.w600,
+                    color: YugmaColors.textPrimary,
                   ),
-                  child: Row(
-                    children: [
-                      Icon(Icons.check_circle,
-                          color: YugmaColors.primary, size: 20),
-                      const SizedBox(width: YugmaSpacing.s2),
-                      Expanded(
-                        child: Text(
-                          strings
-                              .presenceVoiceRecorded(_absenceVoiceNoteDuration),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                ),
+                const SizedBox(height: YugmaSpacing.s2),
+                if (_absenceVoiceNoteBytes != null)
+                  Container(
+                    padding: const EdgeInsets.all(YugmaSpacing.s3),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.primary.withValues(alpha: 0.08),
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      border: Border.all(color: YugmaColors.primary),
+                    ),
+                    child: Row(
+                      children: [
+                        Icon(Icons.check_circle,
+                            color: YugmaColors.primary, size: 20),
+                        const SizedBox(width: YugmaSpacing.s2),
+                        Expanded(
+                          child: Text(
+                            strings.presenceVoiceRecorded(
+                                _absenceVoiceNoteDuration),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
                         ),
-                      ),
-                      IconButton(
-                        onPressed: () => setState(() {
-                          _absenceVoiceNoteBytes = null;
-                          _absenceVoiceNoteDuration = 0;
-                        }),
-                        icon: Icon(Icons.close,
-                            color: YugmaColors.textMuted, size: 20),
-                        tooltip: strings.presenceRemoveVoice,
-                      ),
-                    ],
+                        IconButton(
+                          onPressed: () => setState(() {
+                            _absenceVoiceNoteBytes = null;
+                            _absenceVoiceNoteDuration = 0;
+                          }),
+                          icon: Icon(Icons.close,
+                              color: YugmaColors.textMuted, size: 20),
+                          tooltip: strings.presenceRemoveVoice,
+                        ),
+                      ],
+                    ),
+                  )
+                else
+                  VoiceRecorderWidget(
+                    onSend: (result) {
+                      setState(() {
+                        _absenceVoiceNoteBytes =
+                            Uint8List.fromList(result.bytes);
+                        _absenceVoiceNoteDuration = result.durationSeconds;
+                      });
+                    },
+                    onCancel: () {
+                      // Nothing to do — widget stays in place
+                    },
                   ),
-                )
-              else
-                VoiceRecorderWidget(
-                  onSend: (result) {
-                    setState(() {
-                      _absenceVoiceNoteBytes = Uint8List.fromList(result.bytes);
-                      _absenceVoiceNoteDuration = result.durationSeconds;
-                    });
-                  },
-                  onCancel: () {
-                    // Nothing to do — widget stays in place
-                  },
-                ),
-            ],
+              ],
 
-            const Spacer(),
+              const Spacer(),
 
-            // Save button
-            SizedBox(
-              width: double.infinity,
-              height: YugmaSpacing.s12,
-              child: ElevatedButton(
-                onPressed: _saving ? null : _save,
-                style: ElevatedButton.styleFrom(
-                  backgroundColor: YugmaColors.primary,
-                  foregroundColor: YugmaColors.textOnPrimary,
-                  textStyle: TextStyle(
-                    fontFamily: YugmaFonts.devaBody,
-                    fontWeight: FontWeight.w600,
-                  ),
-                  shape: RoundedRectangleBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Save button
+              SizedBox(
+                width: double.infinity,
+                height: YugmaSpacing.s12,
+                child: ElevatedButton(
+                  onPressed: _saving ? null : _save,
+                  style: ElevatedButton.styleFrom(
+                    backgroundColor: YugmaColors.primary,
+                    foregroundColor: YugmaColors.textOnPrimary,
+                    textStyle: TextStyle(
+                      fontFamily: YugmaFonts.devaBody,
+                      fontWeight: FontWeight.w600,
+                    ),
+                    shape: RoundedRectangleBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
                   ),
+                  child: _saving
+                      ? SizedBox(
+                          width: 24,
+                          height: 24,
+                          child: CircularProgressIndicator(
+                            strokeWidth: 2,
+                            color: YugmaColors.textOnPrimary,
+                          ),
+                        )
+                      : Text(strings.presenceUpdateButton),
                 ),
-                child: _saving
-                    ? SizedBox(
-                        width: 24,
-                        height: 24,
-                        child: CircularProgressIndicator(
-                          strokeWidth: 2,
-                          color: YugmaColors.textOnPrimary,
-                        ),
-                      )
-                    : Text(strings.presenceUpdateButton),
               ),
-            ),
-          ],
+            ],
+          ),
         ),
       ),
     );
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 574ms:
diff --git a/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart b/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
index 975bef9..624ca14 100644
--- a/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
+++ b/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
@@ -39,97 +39,131 @@ class GreetingManagementScreen extends ConsumerWidget {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
 
-          final raw = snapshot.data!.data()!;
-          final currentVoiceNoteId =
-              raw['greetingVoiceNoteId'] as String? ?? '';
-          final version = (raw['version'] as num?)?.toInt() ?? 1;
-
-          return SingleChildScrollView(
-            padding: const EdgeInsets.all(YugmaSpacing.s4),
-            child: Column(
-              crossAxisAlignment: CrossAxisAlignment.start,
-              children: [
-                // Current greeting info
-                Container(
-                  width: double.infinity,
-                  padding: const EdgeInsets.all(YugmaSpacing.s4),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.surface,
-                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                    boxShadow: YugmaShadows.card,
+            final raw = snapshot.data!.data()!;
+            final currentVoiceNoteId =
+                raw['greetingVoiceNoteId'] as String? ?? '';
+            final version = (raw['version'] as num?)?.toInt() ?? 1;
+
+            return SingleChildScrollView(
+              padding: const EdgeInsets.all(YugmaSpacing.s4),
+              child: Column(
+                crossAxisAlignment: CrossAxisAlignment.start,
+                children: [
+                  // Current greeting info
+                  Container(
+                    width: double.infinity,
+                    padding: const EdgeInsets.all(YugmaSpacing.s4),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.surface,
+                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                      boxShadow: YugmaShadows.card,
+                    ),
+                    child: Column(
+                      children: [
+                        Icon(
+                          Icons.record_voice_over,
+                          color: YugmaColors.primary,
+                          size: 48,
+                        ),
+                        const SizedBox(height: YugmaSpacing.s2),
+                        Text(
+                          'मौजूदा स्वागत संदेश',
+                          style: TextStyle(
+                            fontFamily: YugmaFonts.devaBody,
+                            fontSize: YugmaTypeScale.bodyLarge,
+                            fontWeight: FontWeight.w700,
+                            color: YugmaColors.textPrimary,
+                          ),
+                        ),
+                        const SizedBox(height: YugmaSpacing.s1),
+                        Text(
+                          currentVoiceNoteId.isEmpty
+                              ? 'कोई संदेश नहीं'
+                              : 'ID: ${currentVoiceNoteId.length > 10 ? '...${currentVoiceNoteId.substring(currentVoiceNoteId.length - 10)}' : currentVoiceNoteId}',
+                          style: TextStyle(
+                            fontFamily: YugmaFonts.mono,
+                            fontSize: YugmaTypeScale.caption,
+                            color: YugmaColors.textMuted,
+                          ),
+                        ),
+                      ],
+                    ),
                   ),
-                  child: Column(
-                    children: [
-                      Icon(
-                        Icons.record_voice_over,
-                        color: YugmaColors.primary,
-                        size: 48,
-                      ),
-                      const SizedBox(height: YugmaSpacing.s2),
-                      Text(
-                        'मौजूदा स्वागत संदेश',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.devaBody,
-                          fontSize: YugmaTypeScale.bodyLarge,
-                          fontWeight: FontWeight.w700,
-                          color: YugmaColors.textPrimary,
+                  // B-11: playback of current greeting
+                  if (currentVoiceNoteId.isNotEmpty) ...[
+                    const SizedBox(height: YugmaSpacing.s4),
+                    _GreetingPlaybackCard(
+                      shopId: shopId,
+                      voiceNoteId: currentVoiceNoteId,
+                    ),
+                  ],
+
+                  // B-11: reset to default
+                  if (currentVoiceNoteId.isNotEmpty) ...[
+                    const SizedBox(height: YugmaSpacing.s3),
+                    SizedBox(
+                      width: double.infinity,
+                      height: YugmaSpacing.s12,
+                      child: OutlinedButton(
+                        onPressed: () => _confirmReset(
+                          context,
+                          shopId,
+                          version,
                         ),
-                      ),
-                      const SizedBox(height: YugmaSpacing.s1),
-                      Text(
-                        currentVoiceNoteId.isEmpty
-                            ? 'कोई संदेश नहीं'
-                            : 'ID: ${currentVoiceNoteId.length > 10 ? '...${currentVoiceNoteId.substring(currentVoiceNoteId.length - 10)}' : currentVoiceNoteId}',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.mono,
-                          fontSize: YugmaTypeScale.caption,
-                          color: YugmaColors.textMuted,
+                        style: OutlinedButton.styleFrom(
+                          foregroundColor: YugmaColors.commit,
+                          side: BorderSide(color: YugmaColors.commit),
+                          textStyle: TextStyle(
+                            fontFamily: YugmaFonts.devaBody,
+                            fontSize: YugmaTypeScale.body,
+                            fontWeight: FontWeight.w600,
+                          ),
+                          shape: RoundedRectangleBorder(
+                            borderRadius: BorderRadius.circular(YugmaRadius.md),
+                          ),
                         ),
+                        child: const Text('पहले वाला वापस लाएँ'),
                       ),
-                    ],
-                  ),
-                ),
-                // B-11: playback of current greeting
-                if (currentVoiceNoteId.isNotEmpty) ...[
+                    ),
+                  ],
+
                   const SizedBox(height: YugmaSpacing.s4),
-                  _GreetingPlaybackCard(
-                    shopId: shopId,
-                    voiceNoteId: currentVoiceNoteId,
-                  ),
-                ],
 
-                // B-11: reset to default
-                if (currentVoiceNoteId.isNotEmpty) ...[
-                  const SizedBox(height: YugmaSpacing.s3),
+                  // AC #2: Replace button → opens voice recorder
                   SizedBox(
                     width: double.infinity,
                     height: YugmaSpacing.s12,
-                    child: OutlinedButton(
-                      onPressed: () => _confirmReset(
+                    child: ElevatedButton.icon(
+                      onPressed: () => _showRecorder(
                         context,
+                        ref,
                         shopId,
                         version,
                       ),
-                      style: OutlinedButton.styleFrom(
-                        foregroundColor: YugmaColors.commit,
-                        side: BorderSide(color: YugmaColors.commit),
+                      icon: const Icon(Icons.mic, size: 20),
+                      label: const Text('नया संदेश रिकॉर्ड कीजिए'),
+                      style: ElevatedButton.styleFrom(
+                        backgroundColor: YugmaColors.primary,
+                        foregroundColor: YugmaColors.textOnPrimary,
                         textStyle: TextStyle(
                           fontFamily: YugmaFonts.devaBody,
                           fontSize: YugmaTypeScale.body,
@@ -139,44 +173,13 @@ class GreetingManagementScreen extends ConsumerWidget {
                           borderRadius: BorderRadius.circular(YugmaRadius.md),
                         ),
                       ),
-                      child: const Text('पहले वाला वापस लाएँ'),
                     ),
                   ),
                 ],
-
-                const SizedBox(height: YugmaSpacing.s4),
-
-                // AC #2: Replace button → opens voice recorder
-                SizedBox(
-                  width: double.infinity,
-                  height: YugmaSpacing.s12,
-                  child: ElevatedButton.icon(
-                    onPressed: () => _showRecorder(
-                      context,
-                      ref,
-                      shopId,
-                      version,
-                    ),
-                    icon: const Icon(Icons.mic, size: 20),
-                    label: const Text('नया संदेश रिकॉर्ड कीजिए'),
-                    style: ElevatedButton.styleFrom(
-                      backgroundColor: YugmaColors.primary,
-                      foregroundColor: YugmaColors.textOnPrimary,
-                      textStyle: TextStyle(
-                        fontFamily: YugmaFonts.devaBody,
-                        fontSize: YugmaTypeScale.body,
-                        fontWeight: FontWeight.w600,
-                      ),
-                      shape: RoundedRectangleBorder(
-                        borderRadius: BorderRadius.circular(YugmaRadius.md),
-                      ),
-                    ),
-                  ),
-                ),
-              ],
-            ),
-          );
-        },
+              ),
+            );
+          },
+        ),
       ),
     );
   }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/settings/settings_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 651ms:
diff --git a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
index 91fd62a..03dd55c 100644
--- a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
+++ b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
@@ -21,7 +21,8 @@ import 'package:url_launcher/url_launcher.dart';
 import '../auth/auth_controller.dart';
 
 // A5 / DPDP: privacy + terms URLs hosted on the marketing site.
-const String _kPrivacyUrl = 'https://sunil-trading-company.yugmalabs.ai/privacy';
+const String _kPrivacyUrl =
+    'https://sunil-trading-company.yugmalabs.ai/privacy';
 const String _kTermsUrl = 'https://sunil-trading-company.yugmalabs.ai/terms';
 
 /// S4.12 — Settings screen (bhaiya only).
@@ -79,34 +80,37 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-
-          final raw = snapshot.data!.data()!;
-          // Normalize updatedAt timestamp
-          if (raw['updatedAt'] is Timestamp) {
-            raw['updatedAt'] =
-                (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
-          }
-          final tokens = ShopThemeTokens.fromJson(raw);
-          _populateFromTokens(tokens);
-
-          return _buildSettings(context, tokens, shopId, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+
+            final raw = snapshot.data!.data()!;
+            // Normalize updatedAt timestamp
+            if (raw['updatedAt'] is Timestamp) {
+              raw['updatedAt'] =
+                  (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
+            }
+            final tokens = ShopThemeTokens.fromJson(raw);
+            _populateFromTokens(tokens);
+
+            return _buildSettings(context, tokens, shopId, strings);
+          },
+        ),
       ),
     );
   }
@@ -258,7 +262,8 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
     final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
     if (!ok && mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
-        const SnackBar(content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
+        const SnackBar(
+            content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
       );
     }
   }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/routes/router.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1039ms:
diff --git a/apps/shopkeeper_app/lib/routes/router.dart b/apps/shopkeeper_app/lib/routes/router.dart
index c3910e5..692f8f4 100644
--- a/apps/shopkeeper_app/lib/routes/router.dart
+++ b/apps/shopkeeper_app/lib/routes/router.dart
@@ -39,18 +39,22 @@ import '../features/udhaar/udhaar_list_screen.dart';
 import '../features/voice/greeting_management_screen.dart';
 
 final shopkeeperRouterProvider = Provider<GoRouter>((ref) {
+  final authAsync = ref.watch(opsAuthControllerProvider);
+
   return GoRouter(
     initialLocation: '/',
     redirect: (context, state) {
-      final authAsync = ref.read(opsAuthControllerProvider);
-      final authState = authAsync.value;
+      final authState = authAsync.valueOrNull;
+      final isOnSignIn = state.matchedLocation == '/sign-in';
 
       // Still loading — stay on splash.
       if (authAsync.isLoading || authState == null) {
+        if (authAsync.hasError) {
+          return isOnSignIn ? null : '/sign-in';
+        }
         return state.matchedLocation == '/' ? null : '/';
       }
 
-      final isOnSignIn = state.matchedLocation == '/sign-in';
       final isOnHome = state.matchedLocation == '/home';
 
       switch (authState.status) {
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/routes/router.dart -TotalCount 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 688ms:
// =============================================================================
// Shopkeeper app router â€” GoRouter with auth-based routing.
//
// Flow per S4.1:
//   / (boot splash) â†’ /sign-in (if not authenticated) â†’ /home (dashboard)
//
// S4.3 additions:
//   /inventory â†’ inventory list with + FAB
//   /inventory/create â†’ SKU creation form
//
// The router watches the OpsAuthController state and redirects accordingly:
//   - loading â†’ boot splash
//   - signedOut / unauthorized / permissionRevoked â†’ sign-in screen
//   - authorized â†’ home dashboard
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/dashboard/analytics_dashboard_screen.dart';
import '../features/dashboard/home_dashboard.dart';
import '../features/inventory/create_sku_screen.dart';
import '../features/inventory/edit_sku_screen.dart';
import '../features/inventory/inventory_list_screen.dart';
import '../features/chat/shopkeeper_chat_screen.dart';
import '../features/curation/curation_screen.dart';
import '../features/inventory/golden_hour_capture_screen.dart';
import '../features/presence/presence_toggle_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/shop_deactivation_screen.dart';
import '../features/orders/active_projects_screen.dart';
import '../features/orders/project_detail_screen.dart';
import '../features/udhaar/udhaar_detail_screen.dart';
import '../features/udhaar/udhaar_list_screen.dart';
import '../features/voice/greeting_management_screen.dart';

final shopkeeperRouterProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(opsAuthControllerProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authState = authAsync.valueOrNull;
      final isOnSignIn = state.matchedLocation == '/sign-in';

      // Still loading â€” stay on splash.
      if (authAsync.isLoading || authState == null) {
        if (authAsync.hasError) {
          return isOnSignIn ? null : '/sign-in';
        }
        return state.matchedLocation == '/' ? null : '/';
      }

      final isOnHome = state.matchedLocation == '/home';

      switch (authState.status) {
        case OpsAuthStatus.loading:
          return state.matchedLocation == '/' ? null : '/';

        case OpsAuthStatus.signedOut:
        case OpsAuthStatus.unauthorized:
        case OpsAuthStatus.permissionRevoked:
          return isOnSignIn ? null : '/sign-in';

        case OpsAuthStatus.authorized:
          // Allow navigation to sub-routes when authorized.
          if (isOnHome ||
              state.matchedLocation.startsWith('/inventory') ||
              state.matchedLocation.startsWith('/orders') ||
              state.matchedLocation.startsWith('/udhaar') ||
              state.matchedLocation.startsWith('/dashboard') ||
              state.matchedLocation.startsWith('/greeting') ||
              state.matchedLocation.startsWith('/curation') ||
              state.matchedLocation.startsWith('/golden-hour') ||
              state.matchedLocation.startsWith('/settings') ||
              state.matchedLocation.startsWith('/deactivate') ||
              state.matchedLocation.startsWith('/presence')) {
            return null;
          }
          return '/home';
      }
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const _OpsBootSplash(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const OpsSignInScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeDashboard(),
      ),
      // S4.6 â€” Active projects / orders list
      GoRoute(
        path: '/orders',
        builder: (context, state) => const ActiveProjectsScreen(),
        routes: <RouteBase>[
          // S4.7 â€” Project detail
          GoRoute(
            path: ':projectId',
            builder: (context, state) {
              final projectId = state.pathParameters['projectId'];
              if (projectId == null) {
                return const Scaffold(
                    body: Center(child: Text('Missing route parameter')));
              }
              return ProjectDetailScreen(projectId: projectId);
            },
            routes: <RouteBase>[
              // S4.8 â€” Shopkeeper chat
              GoRoute(
                path: 'chat',
                builder: (context, state) {
                  final projectId = state.pathParameters['projectId'];
                  if (projectId == null) {
                    return const Scaffold(
                        body: Center(child: Text('Missing route parameter')));
                  }
                  return ShopkeeperChatScreen(projectId: projectId);
                },
              ),
            ],
          ),
        ],
      ),
      // S4.11 â€” Analytics dashboard
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const AnalyticsDashboardScreen(),
      ),
      // S4.12 â€” Settings (bhaiya only)
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      // B1.9 â€” Presence status toggle
      GoRoute(
        path: '/presence',
        builder: (context, state) => const PresenceToggleScreen(),
      ),
      // S4.19 â€” Shop deactivation flow
      GoRoute(
        path: '/deactivate',
        builder: (context, state) => const ShopDeactivationScreen(),
      ),
      // S4.5 â€” Golden Hour photo capture
      GoRoute(
        path: '/golden-hour/:skuId',
        builder: (context, state) {
          final skuId = state.pathParameters['skuId'];
          if (skuId == null) {
            return const Scaffold(
                body: Center(child: Text('Missing route parameter')));
          }
          return GoldenHourCaptureScreen(
            skuId: skuId,
            skuName: state.uri.queryParameters['name'] ?? '',
          );
        },
      ),
      // B1.12 â€” Curation screen
      GoRoute(
        path: '/curation',
        builder: (context, state) => const CurationScreen(),
      ),
      // B1.8 â€” Greeting voice note management (bhaiya only)
      GoRoute(
        path: '/greeting',
        builder: (context, state) => const GreetingManagementScreen(),
      ),
      // S4.10 â€” Udhaar ledger management
      GoRoute(
        path: '/udhaar',
        builder: (context, state) => const UdhaarListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: ':ledgerId',
            builder: (context, state) {
              final ledgerId = state.pathParameters['ledgerId'];
              if (ledgerId == null) {
                return const Scaffold(
                    body: Center(child: Text('Missing route parameter')));
              }
              return UdhaarDetailScreen(ledgerId: ledgerId);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/inventory',
        builder: (context, state) => const InventoryListScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'create',
            builder: (context, state) => const CreateSkuScreen(),
          ),
          // S4.4 â€” Edit existing SKU
          GoRoute(
            path: ':skuId',
            builder: (context, state) {
              final skuId = state.pathParameters['skuId'];
              if (skuId == null) {
                return const Scaffold(
                    body: Center(child: Text('Missing route parameter')));
              }
              return EditSkuScreen(skuId: skuId);
            },
          ),
        ],
      ),
    ],
  );
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/app.dart -Raw; Get-Content apps/shopkeeper_app/lib/features/auth/auth_controller.dart -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 789ms:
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(shopkeeperRouterProvider);
    final tokens = ref.watch(shopThemeProvider).valueOrNull;

    return MaterialApp.router(
      title: 'Sunil Trading Company â€” Ops',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(tokens),
      routerConfig: router,
    );
  }

  ThemeData _buildTheme(ShopThemeTokens? tokens) {
    final resolvedTokens =
        tokens ?? ShopThemeTokens.sunilTradingCompanyDefault();
    final yugmaExt = YugmaThemeExtension.fromTokens(resolvedTokens);

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6B3410), // Workshop Almanac sheesham
        brightness: Brightness.light,
      ),
      extensions: <ThemeExtension<dynamic>>[yugmaExt],
    );
  }
}

// =============================================================================
// AuthController â€” Riverpod AsyncNotifier for the shopkeeper ops app.
//
// Flow: Google sign-in --> load Operator doc --> determine role --> signal
// ready or unauthorized per S4.1 ACs #1-6.
//
// Edge cases:
//   - No network: cached operator doc allows offline read-only access
//   - Operator doc deleted while signed in: permission-denied
//   - Multiple Google accounts: standard account picker via AuthProvider
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../main.dart';

/// The resolved auth state for the ops app.
enum OpsAuthStatus {
  /// Not yet determined â€” splash screen should be showing.
  loading,

  /// No Google session â€” show the sign-in screen.
  signedOut,

  /// Google session exists but no operator doc found.
  unauthorized,

  /// Operator doc found and valid â€” grant scoped access.
  authorized,

  /// Operator doc was deleted while signed in.
  permissionRevoked,
}

/// Holds the operator's resolved state after sign-in.
class OpsAuthState {
  const OpsAuthState({
    required this.status,
    this.user,
    this.operator,
  });

  final OpsAuthStatus status;
  final AppUser? user;
  final Operator? operator;

  /// Factory for the initial loading state.
  static const loading = OpsAuthState(status: OpsAuthStatus.loading);

  /// Factory for signed-out state.
  static const signedOut = OpsAuthState(status: OpsAuthStatus.signedOut);
}

/// Auth controller provider for the ops app.
final opsAuthControllerProvider =
    AsyncNotifierProvider<OpsAuthController, OpsAuthState>(
  OpsAuthController.new,
);

/// The ops auth controller. Manages:
/// 1. Google sign-in via AuthProvider
/// 2. Operator doc lookup via OperatorRepo
/// 3. Reactive operator doc watching (deletion detection)
/// 4. Sign-out with local storage cleanup
class OpsAuthController extends AsyncNotifier<OpsAuthState> {
  static final Logger _log = Logger('OpsAuthController');

  StreamSubscription<Operator?>? _operatorWatchSub;

  @override
  Future<OpsAuthState> build() async {
    // Clean up operator watch when provider is disposed.
    ref.onDispose(() {
      _operatorWatchSub?.cancel();
    });

    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final currentUser = authProvider.currentUser;

    if (currentUser == null ||
        currentUser.tier == AuthTier.signedOut ||
        currentUser.isAnonymous) {
      return OpsAuthState.signedOut;
    }

    // User has a persisted Google session â€” check operator doc.
    return _resolveOperator(currentUser);
  }

  /// Trigger the Google sign-in flow and resolve operator status.
  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final authProvider = ref.read(shopkeeperAuthProviderInstance);
      final user = await authProvider.signInWithGoogle();
      return _resolveOperator(user);
    });
  }

  /// Sign out: cancel watches, clear local storage, reset state.
  Future<void> signOut() async {
    _operatorWatchSub?.cancel();
    _operatorWatchSub = null;

    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    await authProvider.signOut();

    // Clear any cached operator/task data from local storage.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    state = const AsyncValue.data(OpsAuthState.signedOut);
  }

  /// Look up the operator doc and start watching for live changes.
  /// Role is resolved from ID-token claims (matching Firestore rule layer);
  /// the Operator doc provides displayName, email, joinedAt, permissions.
  Future<OpsAuthState> _resolveOperator(AppUser user) async {
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final shopIdProvider = ref.read(shopIdProviderProvider);
    final firestore = FirebaseFirestore.instance;
    final operatorRepo = OperatorRepo(
      firestore: firestore,
      shopIdProvider: shopIdProvider,
    );

    // Resolve role from token claims â€” this is what Firestore security rules
    // see on `request.auth.token.role`, so it is the authoritative source.
    final claims = await authProvider.getTokenClaims(forceRefresh: true);
    final roleStr = claims['role'] as String? ?? '';
    final role = OperatorRole.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () {
        _log.warning(
          'token claim "role" missing or unrecognised '
          '(got: "$roleStr") for uid=${user.uid} â€” falling back to beta',
        );
        return OperatorRole.beta;
      },
    );

    try {
      final op = await operatorRepo.getByUid(user.uid);

      if (op == null) {
        _log.info('operator doc not found for uid=${user.uid} â€” unauthorized');
        return OpsAuthState(
          status: OpsAuthStatus.unauthorized,
          user: user,
        );
      }

      _log.info(
        'operator resolved: uid=${user.uid} role=${role.name} (from claims)',
      );

      // Touch lastActiveAt for burnout telemetry (non-blocking).
      unawaited(operatorRepo.touchLastActive(user.uid));

      // Start watching the operator doc for live deletions / role changes.
      _startOperatorWatch(operatorRepo, user.uid);

      return OpsAuthState(
        status: OpsAuthStatus.authorized,
        user: user,
        // Role from token claims; rest (displayName, email, joinedAt,
        // permissions) from the Operator doc.
        operator: op.copyWith(role: role),
      );
    } on OperatorRepoException catch (e) {
      if (e.code == 'permission-denied') {
        return OpsAuthState(
          status: OpsAuthStatus.permissionRevoked,
          user: user,
        );
      }
      rethrow;
    }
  }

  /// Watch the operator doc for live deletions. If the doc disappears
  /// while the user is signed in, transition to permissionRevoked.
  void _startOperatorWatch(OperatorRepo repo, String uid) {
    _operatorWatchSub?.cancel();
    _operatorWatchSub = repo.watchByUid(uid).listen(
      (op) {
        if (op == null) {
          _log.warning('operator doc deleted for uid=$uid â€” revoking access');
          state = AsyncValue.data(
            OpsAuthState(
              status: OpsAuthStatus.permissionRevoked,
              user: state.value?.user,
            ),
          );
        }
      },
      onError: (Object error) {
        _log.warning('operator watch error for uid=$uid: $error');
        if (error is FirebaseException && error.code == 'permission-denied') {
          state = AsyncValue.data(
            OpsAuthState(
              status: OpsAuthStatus.permissionRevoked,
              user: state.value?.user,
            ),
          );
        }
      },
    );
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/customer_app/lib/routes/router.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 731ms:
diff --git a/apps/customer_app/lib/routes/router.dart b/apps/customer_app/lib/routes/router.dart
index 53a1d6f..ec4d41a 100644
--- a/apps/customer_app/lib/routes/router.dart
+++ b/apps/customer_app/lib/routes/router.dart
@@ -250,11 +250,12 @@ final routerProvider = Provider<GoRouter>((ref) {
                   shellRef.watch(onboardingControllerProvider);
               final data = shellOnboarding.valueOrNull;
               if (data == null) return child;
-              return Material(
-                color: Colors.transparent,
-                child: Column(
+              return Scaffold(
+                backgroundColor: Colors.transparent,
+                body: child,
+                bottomNavigationBar: Column(
+                  mainAxisSize: MainAxisSize.min,
                   children: [
-                    Expanded(child: child),
                     ShopkeeperPresenceDock(
                       onVoiceNote: () {},
                       strings: data.strings,
@@ -262,6 +263,10 @@ final routerProvider = Provider<GoRouter>((ref) {
                       onOrdersTap: () => context.go('/orders'),
                       onUdhaarTap: () => context.go('/udhaar'),
                     ),
+                    Container(
+                      height: 56,
+                      color: context.yugmaTheme.shopSurface,
+                    ),
                   ],
                 ),
               );
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/routes/router.dart -TotalCount 340' in C:\Alok\Business Projects\Almira-Project
 succeeded in 796ms:
// =============================================================================
// Customer app router â€” GoRouter with onboarding-gated splash â†’ landing.
//
// B1.1 AC #7: "No OTP screen, no 'create account' screen, no 'welcome aboard'
// screen â€” the first screen IS the shopkeeper."
//
// B-2: ShopkeeperPresenceDock persists on EVERY customer-facing screen.
//   - BharosaLanding embeds the dock in its own body (bharosa_landing.dart).
//   - All other routes are wrapped in a ShellRoute that provides the dock
//     as bottomNavigationBar via a shared Scaffold shell.
//
// Route structure:
//   /                       â†’ Splash (while onboarding loads) â†’ redirects to /landing
//   /landing                â†’ BharosaLanding (dock built-in)
//   /draft                  â†’ DraftListScreen + dock
//   /project/:id/commit     â†’ CommitScreen + dock
//   /project/:id/payment    â†’ PaymentScreen + dock
//   /project/:id/chat       â†’ CustomerChatScreen + dock
//   /orders                 â†’ OrderListScreen + dock
//   /orders/:id             â†’ OrderDetailScreen + dock
//   /deactivation-faq       â†’ DeactivationFaqScreen + dock
//   /udhaar                 â†’ CustomerUdhaarScreen + dock
//   /shortlist/:tag         â†’ ShortlistScreen + dock
//   /sku/:skuId             â†’ SkuDetailCard + dock
//
// Deep link handling (B1.1 edge cases #3, #4):
//   /project/:projectId â†’ bypass landing, go to Project view (future sprint)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import 'package:customer_app/features/chat/customer_chat_screen.dart';
import 'package:customer_app/features/onboarding/onboarding_controller.dart';
import 'package:customer_app/features/onboarding/splash_screen.dart';
import 'package:customer_app/features/orders/order_detail_screen.dart';
import 'package:customer_app/features/orders/order_list_screen.dart';
import 'package:customer_app/features/shop/deactivation_banner.dart';
import 'package:customer_app/features/shop/presence_banner.dart';
import 'package:customer_app/features/project/commit_screen.dart';
import 'package:customer_app/features/browse/shortlist_providers.dart';
import 'package:customer_app/features/udhaar/customer_udhaar_screen.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/features/project/draft_list_screen.dart';
import 'package:customer_app/features/project/payment_screen.dart';

/// Wraps a child widget in a fade + subtle slide page transition.
/// Uses YugmaMotion tokens for duration and curve.
CustomTransitionPage<void> _buildTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: YugmaMotion.standard,
          )),
          child: child,
        ),
      );
    },
    transitionDuration: YugmaMotion.normal,
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final onboarding = ref.watch(onboardingControllerProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // WS1.8: guard against unresolved shopId (empty string).
      // TenantResolver always returns a non-empty shopId (falls back to
      // flagshipShopId), so this only fires if the provider override was
      // accidentally skipped or set to ''.
      final shopId = ref.read(shopIdProviderProvider).shopId;
      if (shopId.isEmpty && state.matchedLocation != '/unresolved-shop') {
        return '/unresolved-shop';
      }

      final isLoading = onboarding.isLoading;
      final hasError = onboarding.hasError;
      final isReady = !isLoading && !hasError && onboarding.hasValue;
      final isOnSplash = state.matchedLocation == '/';
      final isOnLanding = state.matchedLocation == '/landing';

      // Guard: block navigation to /landing before data is ready
      // (code review blocker #2 â€” prevents deeplink bypass)
      if (!isReady && isOnLanding) return '/';

      // While loading or error, stay on splash
      if (!isReady && isOnSplash) return null;

      // Once loaded, redirect splash â†’ landing
      if (isReady && isOnSplash) return '/landing';

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/landing',
        builder: (context, state) {
          final data = onboarding.valueOrNull;
          if (data == null) {
            // Should not happen due to redirect, but defensive
            return const SplashScreen();
          }

          return Consumer(
            builder: (ctx, innerRef, _) {
              final previews = innerRef
                      .watch(curatedShortlistsPreviewProvider)
                      .valueOrNull ??
                  const [];

              // Featured products for carousel + grid.
              final featuredProducts =
                  innerRef.watch(allActiveSkusProvider).valueOrNull ?? const [];

              // C3.12: Build deactivation banner if shop is not active.
              final lifecycle = data.shop.shopLifecycle;
              Widget? deactivationBanner;
              if (lifecycle != ShopLifecycle.active) {
                deactivationBanner = DeactivationBanner(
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
                onOrdersTap: () => context.push('/orders'),
                onUdhaarTap: () => context.push('/udhaar'),
                shopLifecycle: lifecycle.name,
                dpdpRetentionUntil: data.shop.dpdpRetentionUntil,
                onDeactivationFaqTap: () => context.push('/deactivation-faq'),
                presenceStatus: 'available',
                presenceMessage: '',
                deactivationBanner: deactivationBanner,
                presenceBanner: presenceBanner,
                featuredProducts: featuredProducts,
                onProductTap: (skuId) => context.push('/sku/$skuId'),
              );
            },
          );
        },
      ),
      // WS1.8: ShopId unresolved error screen â€” shown only if the
      // ProviderScope override was misconfigured (shopId == '').
      // In normal operation TenantResolver always supplies a non-empty shopId.
      GoRoute(
        path: '/unresolved-shop',
        builder: (context, state) => const Scaffold(
          backgroundColor: YugmaColors.background,
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.store_mall_directory_outlined,
                    size: 64,
                    color: YugmaColors.textSecondary,
                  ),
                  SizedBox(height: 24),
                  Text(
                    'à¤¦à¥à¤•à¤¾à¤¨ à¤¨à¤¹à¥€à¤‚ à¤®à¤¿à¤²à¥€',
                    style: TextStyle(
                      fontFamily: YugmaFonts.devaDisplay,
                      fontSize: 22,
                      color: YugmaColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Shop could not be resolved.\nPlease re-open via the shop link.',
                    style: TextStyle(
                      fontFamily: YugmaFonts.enBody,
                      fontSize: 14,
                      color: YugmaColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      // ShellRoute â€” wraps ALL non-splash/non-landing routes with
      // the ShopkeeperPresenceDock as bottomNavigationBar (B-2).
      // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      ShellRoute(
        builder: (context, state, child) {
          return Consumer(
            builder: (ctx, shellRef, _) {
              final shellOnboarding =
                  shellRef.watch(onboardingControllerProvider);
              final data = shellOnboarding.valueOrNull;
              if (data == null) return child;
              return Scaffold(
                backgroundColor: Colors.transparent,
                body: child,
                bottomNavigationBar: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShopkeeperPresenceDock(
                      onVoiceNote: () {},
                      strings: data.strings,
                      onMyListTap: () => context.go('/draft'),
                      onOrdersTap: () => context.go('/orders'),
                      onUdhaarTap: () => context.go('/udhaar'),
                    ),
                    Container(
                      height: 56,
                      color: context.yugmaTheme.shopSurface,
                    ),
                  ],
                ),
              );
            },
          );
        },
        routes: <RouteBase>[
          // C3.1 â€” "My List" draft screen
          GoRoute(
            path: '/draft',
            pageBuilder: (context, state) {
              final data = onboarding.valueOrNull;
              if (data == null) {
                return _buildTransitionPage(
                    key: state.pageKey, child: const SplashScreen());
              }

              return _buildTransitionPage(
                key: state.pageKey,
                child: DraftListScreen(
                  strings: data.strings,
                  onBrowse: () => context.go('/landing'),
                  onTalkToBhaiya: () {
                    // Navigate to chat once a draft project exists.
                    final draftState =
                        ref.read(draftControllerProvider).valueOrNull;
                    final projectId = draftState?.projectId;
                    if (projectId != null) {
                      context.push('/project/$projectId/chat');
                    }
                  },
                  onCommit: () {
                    // C3.4 â€” Navigate to commit flow.
                    final draftState =
                        ref.read(draftControllerProvider).valueOrNull;
                    final projectId = draftState?.projectId;
                    if (projectId != null) {
                      context.push('/project/$projectId/commit');
                    }
                  },
                ),
              );
            },
          ),
          // C3.4 â€” Commit flow screen
          GoRoute(
            path: '/project/:id/commit',
            pageBuilder: (context, state) {
              final data = onboarding.valueOrNull;
              if (data == null) {
                return _buildTransitionPage(
                    key: state.pageKey, child: const SplashScreen());
              }

              final projectId = state.pathParameters['id'];
              if (projectId == null) {
                return _buildTransitionPage(
                  key: state.pageKey,
                  child: const Center(child: Text('Missing route parameter')),
                );
              }

              return _buildTransitionPage(
                key: state.pageKey,
                child: CommitScreen(
                  projectId: projectId,
                  strings: data.strings,
                ),
              );
            },
          ),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/test/widget_test.dart; Get-Content apps/shopkeeper_app/test/widget_test.dart -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 886ms:
diff --git a/apps/shopkeeper_app/test/widget_test.dart b/apps/shopkeeper_app/test/widget_test.dart
index 937b3aa..7787ba3 100644
--- a/apps/shopkeeper_app/test/widget_test.dart
+++ b/apps/shopkeeper_app/test/widget_test.dart
@@ -12,6 +12,7 @@ import 'package:shopkeeper_app/features/auth/sign_in_screen.dart';
 import 'package:shopkeeper_app/features/dashboard/todays_task_card.dart';
 import 'package:shopkeeper_app/features/dashboard/todays_task_seed.dart';
 import 'package:shopkeeper_app/features/dashboard/home_dashboard.dart';
+import 'package:shopkeeper_app/routes/router.dart';
 
 /// Mirrors `app.dart`'s production theme so widgets that read
 /// `context.yugmaTheme` (HomeDashboard et al.) can build inside tests.
@@ -351,6 +352,38 @@ void main() {
     });
   });
 
+  group('Shopkeeper router', () {
+    testWidgets('redirects boot splash to sign-in after auth resolves',
+        (tester) async {
+      await tester.pumpWidget(
+        ProviderScope(
+          overrides: [
+            opsAuthControllerProvider.overrideWith(
+              () => _FakeOpsAuthController(OpsAuthState.signedOut),
+            ),
+          ],
+          child: Consumer(
+            builder: (context, ref, _) {
+              final router = ref.watch(shopkeeperRouterProvider);
+              return MaterialApp.router(
+                theme: _testTheme(),
+                routerConfig: router,
+              );
+            },
+          ),
+        ),
+      );
+
+      await tester.pumpAndSettle(
+        const Duration(milliseconds: 50),
+        EnginePhase.sendSemanticsUpdate,
+        const Duration(seconds: 2),
+      );
+
+      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
+    });
+  });
+
   group('TodaysTaskCard widget', () {
     testWidgets('renders day 1 task with correct text', (tester) async {
       final joinedAt = DateTime.now(); // Day 1
// =============================================================================
// shopkeeper_app tests â€” Sprint 3 S4.1 + S4.13 verification.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'package:shopkeeper_app/features/auth/auth_controller.dart';
import 'package:shopkeeper_app/features/auth/sign_in_screen.dart';
import 'package:shopkeeper_app/features/dashboard/todays_task_card.dart';
import 'package:shopkeeper_app/features/dashboard/todays_task_seed.dart';
import 'package:shopkeeper_app/features/dashboard/home_dashboard.dart';
import 'package:shopkeeper_app/routes/router.dart';

/// Mirrors `app.dart`'s production theme so widgets that read
/// `context.yugmaTheme` (HomeDashboard et al.) can build inside tests.
ThemeData _testTheme() => ThemeData(
      extensions: <ThemeExtension<dynamic>>[
        YugmaThemeExtension.fromTokens(
          ShopThemeTokens.sunilTradingCompanyDefault(),
        ),
      ],
    );

void main() {
  group('OpsAuthState', () {
    test('loading factory has correct status', () {
      expect(OpsAuthState.loading.status, OpsAuthStatus.loading);
      expect(OpsAuthState.loading.user, isNull);
      expect(OpsAuthState.loading.operator, isNull);
    });

    test('signedOut factory has correct status', () {
      expect(OpsAuthState.signedOut.status, OpsAuthStatus.signedOut);
      expect(OpsAuthState.signedOut.user, isNull);
    });

    test('authorized state holds operator', () {
      final op = Operator(
        uid: 'test-uid',
        shopId: 'sunil-trading-company',
        role: OperatorRole.bhaiya,
        displayName: 'Test Bhaiya',
        email: 'test@example.com',
        joinedAt: DateTime(2026, 3, 12),
      );
      final state = OpsAuthState(
        status: OpsAuthStatus.authorized,
        user: const AppUser(
          uid: 'test-uid',
          tier: AuthTier.googleOperator,
          isAnonymous: false,
          isPhoneVerified: false,
          email: 'test@example.com',
        ),
        operator: op,
      );
      expect(state.status, OpsAuthStatus.authorized);
      expect(state.operator?.role, OperatorRole.bhaiya);
      expect(state.operator?.isBhaiya, isTrue);
    });
  });

  group('TodaysTaskSeed', () {
    test('ramp sequence has exactly 30 entries', () {
      expect(TodaysTaskSeed.rampSequence.length, 30);
    });

    test('weekly rotation has exactly 7 entries', () {
      expect(TodaysTaskSeed.weeklyRotation.length, 7);
    });

    test('ramp sequence day numbers are 1-30 in order', () {
      for (var i = 0; i < 30; i++) {
        expect(TodaysTaskSeed.rampSequence[i].day, i + 1);
      }
    });

    test('every task has non-empty titleHi and subtitleEn', () {
      for (final task in TodaysTaskSeed.rampSequence) {
        expect(task.titleHi, isNotEmpty, reason: 'Day ${task.day} titleHi');
        expect(task.subtitleEn, isNotEmpty,
            reason: 'Day ${task.day} subtitleEn');
      }
      for (final task in TodaysTaskSeed.weeklyRotation) {
        expect(task.titleHi, isNotEmpty);
        expect(task.subtitleEn, isNotEmpty);
      }
    });

    test('every task has positive estimatedMinutes', () {
      for (final task in TodaysTaskSeed.rampSequence) {
        expect(task.estimatedMinutes, greaterThan(0),
            reason: 'Day ${task.day}');
      }
      for (final task in TodaysTaskSeed.weeklyRotation) {
        expect(task.estimatedMinutes, greaterThan(0));
      }
    });

    test('taskForDay returns correct ramp entry for days 1-30', () {
      for (var d = 1; d <= 30; d++) {
        final task = TodaysTaskSeed.taskForDay(d);
        expect(task.day, d);
      }
    });

    test('taskForDay returns rotation entry for days > 30', () {
      // Day 31 â†’ weeklyRotation[0]
      final day31 = TodaysTaskSeed.taskForDay(31);
      expect(day31.titleHi, TodaysTaskSeed.weeklyRotation[0].titleHi);

      // Day 37 â†’ weeklyRotation[6]
      final day37 = TodaysTaskSeed.taskForDay(37);
      expect(day37.titleHi, TodaysTaskSeed.weeklyRotation[6].titleHi);

      // Day 38 â†’ cycles back to weeklyRotation[0]
      final day38 = TodaysTaskSeed.taskForDay(38);
      expect(day38.titleHi, TodaysTaskSeed.weeklyRotation[0].titleHi);
    });

    test('isCelebrationDay is true only for day 30', () {
      expect(TodaysTaskSeed.isCelebrationDay(29), isFalse);
      expect(TodaysTaskSeed.isCelebrationDay(30), isTrue);
      expect(TodaysTaskSeed.isCelebrationDay(31), isFalse);
    });

    test('no forbidden udhaar vocabulary in any task', () {
      const forbidden = [
        'interest',
        'loan',
        'penalty',
        'due date',
        'overdue',
        'default',
        'collection',
        'recovery',
        'installment',
        'EMI',
        'à¤¬à¥à¤¯à¤¾à¤œ',
        'à¤‹à¤£',
        'à¤œà¥à¤°à¥à¤®à¤¾à¤¨à¤¾',
        'à¤¦à¥‡à¤¯ à¤¤à¤¿à¤¥à¤¿',
        'à¤•à¤¼à¤¿à¤¸à¥à¤¤',
      ];
      for (final task in [
        ...TodaysTaskSeed.rampSequence,
        ...TodaysTaskSeed.weeklyRotation,
      ]) {
        for (final word in forbidden) {
          expect(
            task.titleHi.toLowerCase().contains(word.toLowerCase()),
            isFalse,
            reason: 'Forbidden "$word" in titleHi: ${task.titleHi}',
          );
          expect(
            task.subtitleEn.toLowerCase().contains(word.toLowerCase()),
            isFalse,
            reason: 'Forbidden "$word" in subtitleEn: ${task.subtitleEn}',
          );
        }
      }
    });

    test('no forbidden mythic vocabulary in any task', () {
      const forbidden = [
        'à¤¶à¥à¤­',
        'à¤®à¤‚à¤—à¤²',
        'à¤®à¤‚à¤¦à¤¿à¤°',
        'à¤§à¤°à¥à¤®',
        'à¤¤à¥€à¤°à¥à¤¥',
        'à¤¸à¥à¤µà¤¾à¤—à¤¤à¤®à¥',
        'à¤‰à¤¤à¥à¤ªà¤¾à¤¦',
        'à¤—à¥à¤£à¤µà¤¤à¥à¤¤à¤¾',
        'à¤¶à¥à¤°à¥‡à¤·à¥à¤ ',
      ];
      for (final task in [
        ...TodaysTaskSeed.rampSequence,
        ...TodaysTaskSeed.weeklyRotation,
      ]) {
        for (final word in forbidden) {
          expect(
            task.titleHi.contains(word),
            isFalse,
            reason: 'Forbidden "$word" in titleHi: ${task.titleHi}',
          );
        }
      }
    });
  });

  group('AppStrings â€” Sprint 3 ops strings', () {
    test('Hindi ops strings are non-empty', () {
      const hi = AppStringsHi();
      expect(hi.signInWithGoogle, isNotEmpty);
      expect(hi.todaysTaskTitle, isNotEmpty);
      expect(hi.todaysTaskDone, isNotEmpty);
      expect(hi.todaysTaskDismiss, isNotEmpty);
      expect(hi.todaysTaskMinutes(10), contains('10'));
      expect(hi.signOutLabel, isNotEmpty);
      expect(hi.opsDashboardTitle, isNotEmpty);
      expect(hi.todaysTaskDay30Celebration, isNotEmpty);
      expect(hi.opsPermissionRevoked, isNotEmpty);
    });

    test('English ops strings are non-empty', () {
      const en = AppStringsEn();
      expect(en.signInWithGoogle, isNotEmpty);
      expect(en.todaysTaskTitle, isNotEmpty);
      expect(en.todaysTaskDone, isNotEmpty);
      expect(en.todaysTaskDismiss, isNotEmpty);
      expect(en.todaysTaskMinutes(10), contains('10'));
      expect(en.signOutLabel, isNotEmpty);
      expect(en.opsDashboardTitle, isNotEmpty);
      expect(en.todaysTaskDay30Celebration, isNotEmpty);
      expect(en.opsPermissionRevoked, isNotEmpty);
    });

    test('opsAppNotAuthorized already exists and is valid', () {
      const hi = AppStringsHi();
      const en = AppStringsEn();
      // Updated in Phase 7 post-deploy: message now explains the brief
      // provisioning window rather than simply saying "not authorized".
      // Both strings still reference Yugma Labs and are non-empty.
      expect(hi.opsAppNotAuthorized, isNotEmpty);
      expect(en.opsAppNotAuthorized, isNotEmpty);
      expect(hi.opsAppNotAuthorized, contains('Yugma'));
      expect(en.opsAppNotAuthorized, contains('Yugma'));
    });

    test('Hindi todaysTaskMinutes formats correctly', () {
      const hi = AppStringsHi();
      expect(hi.todaysTaskMinutes(5), '5 à¤®à¤¿à¤¨à¤Ÿ');
      expect(hi.todaysTaskMinutes(15), '15 à¤®à¤¿à¤¨à¤Ÿ');
    });

    test('English todaysTaskMinutes formats correctly', () {
      const en = AppStringsEn();
      expect(en.todaysTaskMinutes(5), '5 min');
      expect(en.todaysTaskMinutes(15), '15 min');
    });

    test('no forbidden udhaar vocab in new ops strings', () {
      const forbidden = [
        'interest',
        'loan',
        'penalty',
        'due date',
        'à¤¬à¥à¤¯à¤¾à¤œ',
        'à¤‹à¤£',
        'à¤œà¥à¤°à¥à¤®à¤¾à¤¨à¤¾',
      ];
      const hi = AppStringsHi();
      const en = AppStringsEn();

      final hiStrings = [
        hi.signInWithGoogle,
        hi.todaysTaskTitle,
        hi.todaysTaskDone,
        hi.todaysTaskDismiss,
        hi.signOutLabel,
        hi.opsDashboardTitle,
        hi.todaysTaskDay30Celebration,
        hi.opsPermissionRevoked,
      ];
      final enStrings = [
        en.signInWithGoogle,
        en.todaysTaskTitle,
        en.todaysTaskDone,
        en.todaysTaskDismiss,
        en.signOutLabel,
        en.opsDashboardTitle,
        en.todaysTaskDay30Celebration,
        en.opsPermissionRevoked,
      ];

      for (final s in [...hiStrings, ...enStrings]) {
        for (final word in forbidden) {
          expect(
            s.toLowerCase().contains(word.toLowerCase()),
            isFalse,
            reason: 'Forbidden "$word" found in: $s',
          );
        }
      }
    });
  });

  group('OpsSignInScreen widget', () {
    testWidgets('renders sign-in button with correct text', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opsAuthControllerProvider.overrideWith(
              () => _FakeOpsAuthController(OpsAuthState.signedOut),
            ),
          ],
          child: const MaterialApp(home: OpsSignInScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
      expect(find.text(const AppStringsHi().shopDisplayName), findsOneWidget);
    });

    testWidgets('shows unauthorized banner when status is unauthorized',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opsAuthControllerProvider.overrideWith(
              () => _FakeOpsAuthController(
                const OpsAuthState(status: OpsAuthStatus.unauthorized),
              ),
            ),
          ],
          child: const MaterialApp(home: OpsSignInScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(const AppStringsHi().opsAppNotAuthorized),
        findsOneWidget,
      );
    });

    testWidgets(
        'shows permission-revoked banner when status is permissionRevoked',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opsAuthControllerProvider.overrideWith(
              () => _FakeOpsAuthController(
                const OpsAuthState(status: OpsAuthStatus.permissionRevoked),
              ),
            ),
          ],
          child: const MaterialApp(home: OpsSignInScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(const AppStringsHi().opsPermissionRevoked),
        findsOneWidget,
      );
    });
  });

  group('Shopkeeper router', () {
    testWidgets('redirects boot splash to sign-in after auth resolves',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opsAuthControllerProvider.overrideWith(
              () => _FakeOpsAuthController(OpsAuthState.signedOut),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final router = ref.watch(shopkeeperRouterProvider);
              return MaterialApp.router(
                theme: _testTheme(),
                routerConfig: router,
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle(
        const Duration(milliseconds: 50),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 2),
      );

      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
    });
  });

  group('TodaysTaskCard widget', () {
    testWidgets('renders day 1 task with correct text', (tester) async {
      final joinedAt = DateTime.now(); // Day 1

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TodaysTaskCard(operatorJoinedAt: joinedAt),
            ),
          ),
        ),
      );

      // Title
      expect(find.text(const AppStringsHi().todaysTaskTitle), findsOneWidget);
      // Done button
      expect(find.text(const AppStringsHi().todaysTaskDone), findsOneWidget);
      // Day 1 task text
      expect(
        find.text(TodaysTaskSeed.rampSequence[0].titleHi),
        findsOneWidget,
      );
      expect(
        find.text(TodaysTaskSeed.rampSequence[0].subtitleEn),
        findsOneWidget,
      );
    });

    testWidgets('done button marks task as complete', (tester) async {
      final joinedAt = DateTime.now();

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TodaysTaskCard(operatorJoinedAt: joinedAt),
            ),
          ),
        ),
      );

      // Tap done
      await tester.tap(find.text(const AppStringsHi().todaysTaskDone));
      await tester.pump();

      // Should show completed state
      expect(
        find.text('${const AppStringsHi().todaysTaskDone}!'),
        findsOneWidget,
      );
    });

    testWidgets('long press shows dismiss dialog', (tester) async {
      final joinedAt = DateTime.now();

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TodaysTaskCard(operatorJoinedAt: joinedAt),
            ),
          ),
        ),
      );

      // Long press the card
      await tester.longPress(find.byType(TodaysTaskCard));
      await tester.pumpAndSettle();

      // Dismiss dialog should appear
      expect(
        find.text(const AppStringsHi().todaysTaskDismiss),
        findsWidgets, // appears in dialog content + button
      );
    });

    testWidgets('dismissed card hides', (tester) async {
      final joinedAt = DateTime.now();

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TodaysTaskCard(operatorJoinedAt: joinedAt),
            ),
          ),
        ),
      );

      // Long press to show dialog
      await tester.longPress(find.byType(TodaysTaskCard));
      await tester.pumpAndSettle();

      // Find the dismiss button in the dialog actions (the second one)
      final dismissButtons = find.text(const AppStringsHi().todaysTaskDismiss);
      // Tap the last dismiss button (the action button, not dialog content)
      await tester.tap(dismissButtons.last);
      await tester.pumpAndSettle();

      // Card should be gone
      expect(find.text(const AppStringsHi().todaysTaskTitle), findsNothing);
    });

    testWidgets('day 30 shows celebration banner', (tester) async {
      // Join date 29 days ago â†’ day 30.
      final joinedAt = DateTime.now().subtract(const Duration(days: 29));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: TodaysTaskCard(operatorJoinedAt: joinedAt),
            ),
          ),
        ),
      );

      expect(
        find.text(const AppStringsHi().todaysTaskDay30Celebration),
        findsOneWidget,
      );
    });
  });

  group('HomeDashboard widget', () {
    testWidgets(
      'renders dashboard with sign-out menu',
      (tester) async {
        final testOperator = Operator(
          uid: 'test-uid',
          shopId: 'sunil-trading-company',
          role: OperatorRole.bhaiya,
          displayName: 'Test Bhaiya',
          email: 'test@test.com',
          joinedAt: DateTime.now(),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              opsAuthControllerProvider.overrideWith(
                () => _FakeOpsAuthController(
                  OpsAuthState(
                    status: OpsAuthStatus.authorized,
                    user: const AppUser(
                      uid: 'test-uid',
                      tier: AuthTier.googleOperator,
                      isAnonymous: false,
                      isPhoneVerified: false,
                    ),
                    operator: testOperator,
                  ),
                ),
              ),
            ],
            child:
                MaterialApp(theme: _testTheme(), home: const HomeDashboard()),
          ),
        );
        await tester.pumpAndSettle();

        // Dashboard title
        expect(
          find.text(const AppStringsHi().opsDashboardTitle),
          findsOneWidget,
        );

        // Operator name + role
        expect(find.text('Test Bhaiya (bhaiya)'), findsOneWidget);

        // Inventory section (S4.3 â€” now live, uses Hindi label)
        expect(find.text(const AppStringsHi().inventoryTitle), findsOneWidget);
        // Remaining placeholder sections
        expect(find.text('Orders'), findsOneWidget);
        expect(find.text('Chat'), findsOneWidget);
        expect(find.text('Udhaar'), findsOneWidget);
      },
      // Task #20: HomeDashboard embeds MediaSpendTile which reads
      // FirebaseFirestore.instance directly (not injectable via Riverpod).
      // Needs provider refactor before these tests can pass.
      skip: true,
    );
  });

  group('Operator model domain naming', () {
    test('roles use canonical bhaiya/beta/munshi naming', () {
      expect(OperatorRole.values.map((r) => r.name).toList(),
          containsAll(['bhaiya', 'beta', 'munshi']));
    });

    test('roles do NOT use forbidden shopkeeper/son names', () {
      final roleNames = OperatorRole.values.map((r) => r.name).toList();
      expect(roleNames, isNot(contains('shopkeeper')));
      expect(roleNames, isNot(contains('son')));
    });
  });
}

/// Fake OpsAuthController for widget tests that returns a fixed state
/// without touching Firebase.
class _FakeOpsAuthController extends OpsAuthController {
  _FakeOpsAuthController(this._fixedState);

  final OpsAuthState _fixedState;

  @override
  Future<OpsAuthState> build() async => _fixedState;

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signOut() async {}
}

warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/src/pages/index.astro -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 688ms:
---
// =============================================================================
// Sunil Trading Company â€” Full Marketing Site
//
// Design: Workshop Almanac v1.1 / Artisan Industrial
// "A digital bazaar shopfront â€” warm, honest, Devanagari-first."
//
// Sections:
//   1. Hero â€” bhaiya's face, name, tagline, voice, trust badges
//   2. à¤­à¤°à¥‹à¤¸à¤¾ (Trust) â€” 23 years, GST, market presence
//   3. Catalog â€” occasion-tabbed product grid with WhatsApp CTAs
//   4. About â€” Sunil-bhaiya's story
//   5. CTA band â€” WhatsApp + app
//   6. Footer â€” address, hours, links
//
// Constraints: <100KB HTML+CSS, 5 Google Fonts, mobile-first 3G,
//              pure static Astro, no JS framework.
// =============================================================================

import BaseLayout from '../layouts/BaseLayout.astro';
import { fetchShopContent } from '../lib/fetch_shop_content';
import type { SkuPreview } from '../lib/fetch_shop_content';

const shopId = import.meta.env.SHOP_ID ?? process.env.SHOP_ID ?? 'sunil-trading-company';
const shop = await fetchShopContent(shopId);

const yearsInBusiness = new Date().getFullYear() - shop.establishedYear;
const whatsappBase = `https://wa.me/${shop.whatsappNumberE164.replace('+', '')}`;
const whatsappUrl = `${whatsappBase}?text=${encodeURIComponent(`à¤¨à¤®à¤¸à¥à¤¤à¥‡ ${shop.ownerName}, à¤®à¥à¤à¥‡ à¤…à¤²à¤®à¤¾à¤°à¥€ à¤¦à¥‡à¤–à¤¨à¥€ à¤¹à¥ˆ`)}`;
// TODO: update to com.yugmadukaan.app before first Play Store upload (pending WS2 decision)
const appUrl = 'https://play.google.com/store/apps/details?id=com.suniltrading.app';
const hasVoiceNote = shop.greetingVoiceNoteUrl.length > 0;
const hasFacePhoto = shop.shopkeeperFaceUrl.length > 0;
const hasCatalog = shop.curatedPreview.length > 0;
const heroSku = shop.curatedPreview.find((sku) => sku.thumbnailUrl.length > 0) ?? shop.curatedPreview[0] ?? null;
const startingPrice = hasCatalog
  ? Math.min(...shop.curatedPreview.map((sku) => sku.priceInr))
  : 0;
const heroProofs = [
  { value: '50+', label: 'à¤¡à¤¿à¤œà¤¼à¤¾à¤‡à¤¨' },
  { value: '2 à¤¦à¤¿à¤¨', label: 'à¤²à¥‹à¤•à¤² à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€' },
  { value: 'à¤¬à¥à¤°à¤¾à¤‚à¤¡', label: 'à¤µà¤¾à¤°à¤‚à¤Ÿà¥€' },
  { value: startingPrice > 0 ? `â‚¹${startingPrice.toLocaleString('en-IN')}` : 'â‚¹â‚¹', label: 'à¤¸à¥‡ à¤¶à¥à¤°à¥‚' },
];
const servicePromises = [
  { title: 'à¤˜à¤° à¤¤à¤• à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€', desc: 'à¤…à¤¯à¥‹à¤§à¥à¤¯à¤¾ à¤”à¤° à¤†à¤¸à¤ªà¤¾à¤¸ à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¸à¤¹à¤¾à¤¯à¤¤à¤¾' },
  { title: 'à¤«à¤¿à¤Ÿà¤¿à¤‚à¤— à¤¸à¤¹à¤¾à¤¯à¤¤à¤¾', desc: 'à¤¸à¥‡à¤Ÿà¤…à¤ª, à¤²à¥‰à¤• à¤”à¤° à¤¶à¥‡à¤²à¥à¤«à¤¼ à¤¸à¤®à¤à¤¾à¤•à¤°' },
  { title: 'à¤¬à¥à¤°à¤¾à¤‚à¤¡ à¤µà¤¾à¤°à¤‚à¤Ÿà¥€', desc: 'Godrej à¤”à¤° à¤­à¤°à¥‹à¤¸à¥‡à¤®à¤‚à¤¦ à¤®à¥‰à¤¡à¤²' },
  { title: 'WhatsApp à¤­à¤¾à¤µ', desc: 'à¤«à¤¼à¥‹à¤Ÿà¥‹ à¤­à¥‡à¤œà¤¿à¤, à¤¤à¥à¤°à¤‚à¤¤ à¤¸à¤¹à¥€ à¤¸à¤²à¤¾à¤¹' },
];
const catalogChips = ['2 Door', '3 Door', 'Mirror', 'Locker', 'Budget', 'Premium'];
const skuLabels = ['Best pick', 'Premium', 'Mirror', 'Compact', 'Budget', 'Locker'];
const skuMeta = ['à¤¬à¥à¤°à¤¾à¤‚à¤¡ à¤µà¤¾à¤°à¤‚à¤Ÿà¥€', 'à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¸à¤¹à¤¾à¤¯à¤¤à¤¾', 'à¤¸à¥à¤Ÿà¥‰à¤• à¤ªà¥‚à¤›à¤¿à¤'];

// Build WhatsApp URL per SKU
function skuWhatsApp(skuName: string): string {
  return `${whatsappBase}?text=${encodeURIComponent(`à¤¨à¤®à¤¸à¥à¤¤à¥‡ ${shop.ownerName}, à¤®à¥à¤à¥‡ ${skuName} à¤•à¥‡ à¤¬à¤¾à¤°à¥‡ à¤®à¥‡à¤‚ à¤œà¤¾à¤¨à¤¨à¤¾ à¤¹à¥ˆ`)}`;
}

function skuLabel(index: number): string {
  return skuLabels[index % skuLabels.length];
}

// Group SKUs by occasion for tabbed display
const occasions = [
  { id: 'shaadi', label: 'à¤¶à¤¾à¤¦à¥€ à¤•à¥‡ à¤²à¤¿à¤', labelEn: 'Wedding' },
  { id: 'naya-ghar', label: 'à¤¨à¤ à¤˜à¤° à¤•à¥‡ à¤²à¤¿à¤', labelEn: 'New Home' },
  { id: 'budget', label: 'à¤¬à¤œà¤Ÿ à¤®à¥‡à¤‚', labelEn: 'Budget-Friendly' },
];
---

<BaseLayout title={`${shop.brandName} â€” ${shop.brandNameEnglish}`} description={shop.taglineDevanagari}>

  <!-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
       Â§1 HERO â€” The digital shopfront entrance
       â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â• -->
  <header class="hero">
    <div class="hero-bg-pattern"></div>
    <div class="hero-content">
      <div class="hero-inner">
        <div class="hero-copy">
      <!-- Bhaiya's face -->
      {hasFacePhoto && (
        <div class="hero-photo-wrap">
          <img
            src={shop.shopkeeperFaceUrl}
            alt={shop.ownerName}
            class="hero-photo"
            width="140"
            height="140"
            loading="eager"
          />
          <div class="hero-photo-ring"></div>
        </div>
      )}

      <h1 class="hero-name">{shop.brandName}</h1>
      <p class="hero-name-en">{shop.brandNameEnglish}</p>

      <p class="hero-tagline">{shop.taglineDevanagari}</p>

      <div class="hero-proof-grid" aria-label="Shop highlights">
        {heroProofs.map((proof) => (
          <div class="hero-proof">
            <strong>{proof.value}</strong>
            <span>{proof.label}</span>
          </div>
        ))}
      </div>

      <!-- Trust badges inline -->
      <div class="hero-badges">
        <span class="badge">
          <span class="badge-icon">ðŸª</span>
          {yearsInBusiness} à¤¸à¤¾à¤²
        </span>
        <span class="badge-dot">Â·</span>
        <span class="badge">{shop.marketArea}</span>
        {shop.gstNumber && (
          <>
            <span class="badge-dot">Â·</span>
            <span class="badge badge-gst">GST à¤ªà¤‚à¤œà¥€à¤•à¥ƒà¤¤</span>
          </>
        )}
      </div>

      <!-- Voice greeting -->
      {hasVoiceNote && (
        <div class="hero-voice">
          <audio id="greetingAudio" preload="auto">
            <source src={shop.greetingVoiceNoteUrl} type="audio/mp4" />
          </audio>
          <button class="btn-voice" id="voiceBtn" onclick="toggleVoice()">
            <span class="voice-wave">ðŸŽ¤</span> {shop.ownerName} à¤•à¥€ à¤†à¤µà¤¾à¤œà¤¼ à¤¸à¥à¤¨à¤¿à¤
          </button>
        </div>
      )}

      <!-- Primary CTA -->
      <div class="hero-ctas">
        <a href={whatsappUrl} class="btn btn-whatsapp hero-cta" target="_blank" rel="noopener">
          <svg class="wa-icon" viewBox="0 0 24 24" width="20" height="20" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/></svg>
          {shop.ownerName} à¤¸à¥‡ à¤¬à¤¾à¤¤ à¤•à¥€à¤œà¤¿à¤
        </a>
        <a href={appUrl} class="btn btn-outline hero-cta hero-cta-app" target="_blank" rel="noopener">
          à¤¦à¥à¤•à¤¾à¤¨ à¤à¤ª à¤–à¥‹à¤²à¤¿à¤
        </a>
      </div>
        </div>

        {heroSku && (
          <div class="hero-showcase" aria-label="Featured almirah">
            <div class="hero-showcase-card">
              {heroSku.thumbnailUrl ? (
                <img
                  src={heroSku.thumbnailUrl}
                  alt={heroSku.nameDevanagari}
                  class="hero-showcase-image"
                  width="520"
                  height="390"
                  loading="eager"
                  decoding="async"
                />
              ) : (
                <div class="hero-showcase-placeholder">
                  <svg class="sku-almirah-svg" viewBox="0 0 80 96" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="6" y="4" width="68" height="78" rx="3"/>
                    <line x1="40" y1="4" x2="40" y2="82"/>
                    <line x1="6" y1="26" x2="40" y2="26"/>
                    <line x1="40" y1="26" x2="74" y2="26"/>
                    <circle cx="33" cy="46" r="3.5"/>
                    <circle cx="47" cy="46" r="3.5"/>
                    <line x1="16" y1="82" x2="16" y2="92"/>
                    <line x1="64" y1="82" x2="64" y2="92"/>
                  </svg>
                </div>
              )}
              <div class="hero-showcase-body">
                <span class="hero-showcase-kicker">à¤­à¥ˆà¤¯à¤¾ à¤•à¥€ à¤ªà¤¸à¤‚à¤¦</span>
                <strong class="hero-showcase-name">{heroSku.nameDevanagari}</strong>
                <span class="hero-showcase-price">â‚¹{heroSku.priceInr.toLocaleString('en-IN')}</span>
              </div>
            </div>
            <p class="hero-showcase-note">à¤«à¤¼à¥‹à¤Ÿà¥‹, à¤¦à¤¾à¤® à¤”à¤° WhatsApp à¤ªà¥‚à¤›à¤¤à¤¾à¤› à¤à¤• à¤¹à¥€ à¤œà¤—à¤¹</p>
          </div>
        )}
      </div>
    </div>
  </header>

  <section class="assurance-strip" aria-label="Shop services">
    <div class="assurance-inner">
      {servicePromises.map((promise) => (
        <div class="assurance-item">
          <span class="assurance-mark" aria-hidden="true"></span>
          <div>
            <strong>{promise.title}</strong>
            <span>{promise.desc}</span>
          </div>
        </div>
      ))}
    </div>
  </section>

  <!-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
       Â§2 à¤­à¤°à¥‹à¤¸à¤¾ (TRUST) â€” Why this shop, why 23 years
       â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â• -->
  <section class="section trust-section">
    <div class="section-inner">
      <h2 class="section-title">à¤­à¤°à¥‹à¤¸à¥‡ à¤•à¥€ à¤¦à¥à¤•à¤¾à¤¨</h2>
      <p class="section-subtitle">A shop built on trust, not advertising</p>
      <hr class="brass-divider" />

      <div class="trust-grid">
        <div class="trust-card">
          <span class="trust-icon">
            <svg viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
              <path d="M8 21L12 11h24l4 10"/>
              <path d="M6 21h36v19a2 2 0 01-2 2H8a2 2 0 01-2-2V21z"/>
              <path d="M16 42V31a2 2 0 012-2h12a2 2 0 012 2v11"/>
            </svg>
          </span>
          <h3 class="trust-title">{yearsInBusiness} à¤¸à¤¾à¤² à¤•à¤¾ à¤…à¤¨à¥à¤­à¤µ</h3>
          <p class="trust-desc">{shop.establishedYear} à¤¸à¥‡ à¤¹à¥ˆà¤°à¤¿à¤‚à¤—à¤Ÿà¤¨à¤—à¤‚à¤œ à¤¬à¤¾à¤œà¤¼à¤¾à¤° à¤®à¥‡à¤‚ â€” à¤ªà¤¿à¤¤à¤¾ à¤œà¥€ à¤•à¥‡ à¤œà¤¼à¤®à¤¾à¤¨à¥‡ à¤¸à¥‡ à¤†à¤ªà¤•à¥€ à¤¸à¥‡à¤µà¤¾ à¤®à¥‡à¤‚</p>
        </div>
        <div class="trust-card">
          <span class="trust-icon">
            <svg viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
              <path d="M6 23L24 9l18 14"/>
              <path d="M10 23v17a2 2 0 002 2h24a2 2 0 002-2V23"/>
              <path d="M18 42V31h12v11"/>
              <path d="M20 18c0-2.2 1.8-4 4-4s4 1.8 4 4-1.8 4-4 4-4-1.8-4-4z"/>
            </svg>
          </span>
          <h3 class="trust-title">à¤ªà¥‚à¤°à¥‡ à¤ªà¤°à¤¿à¤µà¤¾à¤° à¤•à¥€ à¤ªà¤¸à¤‚à¤¦</h3>
          <p class="trust-desc">à¤¶à¤¾à¤¦à¥€ à¤¹à¥‹, à¤¨à¤¯à¤¾ à¤˜à¤° à¤¹à¥‹, à¤¯à¤¾ à¤ªà¥à¤°à¤¾à¤¨à¥€ à¤…à¤²à¤®à¤¾à¤°à¥€ à¤¬à¤¦à¤²à¤¨à¥€ à¤¹à¥‹ â€” à¤¹à¤° à¤œà¤¼à¤°à¥‚à¤°à¤¤ à¤•à¥‡ à¤²à¤¿à¤ à¤¸à¤¹à¥€ à¤¸à¤²à¤¾à¤¹</p>
        </div>
        <div class="trust-card">
          <span class="trust-icon">
            <svg viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
              <path d="M8 8h32a2 2 0 012 2v20a2 2 0 01-2 2H28l-6 8-6-8H8a2 2 0 01-2-2V10a2 2 0 012-2z"/>
              <path d="M15 23l5 5 13-13"/>
            </svg>
          </span>
          <h3 class="trust-title">à¤¸à¥€à¤§à¥€ à¤¬à¤¾à¤¤, à¤¸à¤¹à¥€ à¤¦à¤¾à¤®</h3>
          <p class="trust-desc">à¤•à¥‹à¤ˆ à¤›à¥à¤ªà¥€ à¤¬à¤¾à¤¤ à¤¨à¤¹à¥€à¤‚ â€” à¤œà¥‹ à¤¦à¤¾à¤® à¤¬à¤¤à¤¾à¤à¤à¤—à¥‡, à¤µà¤¹à¥€ à¤…à¤‚à¤¤à¤¿à¤®à¥¤ WhatsApp à¤ªà¤° à¤­à¥€ à¤ªà¥‚à¤› à¤¸à¤•à¤¤à¥‡ à¤¹à¥ˆà¤‚</p>
        </div>
      </div>
    </div>
  </section>

  <!-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
       Â§3 CATALOG â€” Products by occasion
       â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â• -->
  <section class="section catalog-section" id="catalog">
    <div class="section-inner">
      <h2 class="section-title">à¤­à¥ˆà¤¯à¤¾ à¤•à¥€ à¤ªà¤¸à¤‚à¤¦</h2>
      <p class="section-subtitle">Hand-picked by Sunil-bhaiya for every occasion</p>
      <hr class="brass-divider" />

      <div class="catalog-toolbar" aria-label="Catalog filters">
        <div class="catalog-count">
          <strong>{shop.curatedPreview.length}</strong>
          <span>à¤¤à¤¾à¤œà¤¼à¤¾ à¤®à¥‰à¤¡à¤² à¤šà¥à¤¨à¥‡ à¤—à¤</span>
        </div>
        <div class="catalog-chips">
          {catalogChips.map((chip) => (
            <a href="#catalog" class="catalog-chip">{chip}</a>
          ))}
        </div>
      </div>

      {hasCatalog ? (
        <div class="catalog-grid">
          {shop.curatedPreview.map((sku: SkuPreview, index: number) => (
            <div class="sku-card">
              <div class="sku-photo-wrap">
                <span class="sku-badge">{skuLabel(index)}</span>
                {sku.thumbnailUrl ? (
                  <img
                    src={sku.thumbnailUrl}
                    alt={sku.nameDevanagari}
                    class="sku-photo"
                    width="400"
                    height="300"
                    loading="lazy"
                  />
                ) : (
                  <div class="sku-photo-placeholder">
                    <svg class="sku-almirah-svg" viewBox="0 0 80 96" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">
                      <rect x="6" y="4" width="68" height="78" rx="3"/>
                      <line x1="40" y1="4" x2="40" y2="82"/>
                      <line x1="6" y1="26" x2="40" y2="26"/>
                      <line x1="40" y1="26" x2="74" y2="26"/>
                      <circle cx="33" cy="46" r="3.5"/>
                      <circle cx="47" cy="46" r="3.5"/>
                      <line x1="16" y1="82" x2="16" y2="92"/>
                      <line x1="64" y1="82" x2="64" y2="92"/>
                    </svg>
                  </div>
                )}
              </div>
              <div class="sku-body">
                <h3 class="sku-name">{sku.nameDevanagari}</h3>
                <p class="sku-name-en">{sku.nameEnglish}</p>
                <div class="sku-price-row">
                  <span class="sku-price-label">à¤†à¤œ à¤•à¤¾ à¤­à¤¾à¤µ</span>
                  <p class="sku-price">â‚¹{sku.priceInr.toLocaleString('en-IN')}</p>
                </div>
                <div class="sku-meta">
                  {skuMeta.map((meta) => (
                    <span>{meta}</span>
                  ))}
                </div>
                <a
                  href={skuWhatsApp(sku.nameDevanagari)}
                  class="btn btn-whatsapp sku-cta"
                  target="_blank"
                  rel="noopener"
                >
                  à¤­à¥ˆà¤¯à¤¾ à¤¸à¥‡ à¤ªà¥‚à¤›à¤¿à¤
                </a>
              </div>
            </div>
          ))}
        </div>
      ) : (
        <div class="catalog-empty">
          <span class="catalog-empty-icon">ðŸ—„ï¸</span>
          <p class="catalog-empty-text">à¤œà¤²à¥à¤¦ à¤¹à¥€ â€” à¤­à¥ˆà¤¯à¤¾ à¤…à¤ªà¤¨à¥€ à¤ªà¤¸à¤‚à¤¦ à¤šà¥à¤¨ à¤°à¤¹à¥‡ à¤¹à¥ˆà¤‚</p>
        </div>
      )}

      <!-- Full catalog CTA -->
      <div class="catalog-cta-wrap">
        <a href={appUrl} class="btn btn-accent catalog-cta" target="_blank" rel="noopener">
          à¤ªà¥‚à¤°à¤¾ à¤•à¥ˆà¤Ÿà¤²à¥‰à¤— à¤¦à¥‡à¤–à¤¿à¤ â†’
        </a>
        <p class="catalog-cta-note">à¤à¤ª à¤®à¥‡à¤‚ 50+ à¤…à¤²à¤®à¤¾à¤°à¤¿à¤¯à¤¾à¤, à¤¸à¤­à¥€ à¤•à¥€ à¤«à¤¼à¥‹à¤Ÿà¥‹ à¤”à¤° à¤¦à¤¾à¤®</p>
      </div>
    </div>
  </section>

  <!-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
       Â§4 ABOUT â€” Sunil-bhaiya's story
       â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â• -->
  <section class="section about-section">
    <div class="section-inner">
      <h2 class="section-title">à¤¹à¤®à¤¾à¤°à¥€ à¤¦à¥à¤•à¤¾à¤¨ à¤•à¥€ à¤•à¤¹à¤¾à¤¨à¥€</h2>
      <p class="section-subtitle">The story of our shop</p>
      <hr class="brass-divider" />

      <div class="about-content">
        <div class="about-text">
          <p class="about-para">
            {shop.ownerName} {shop.establishedYear} à¤¸à¥‡ {shop.marketArea} à¤®à¥‡à¤‚ à¤…à¤²à¤®à¤¾à¤°à¥€ à¤¬à¥‡à¤š à¤°à¤¹à¥‡ à¤¹à¥ˆà¤‚à¥¤
            à¤ªà¤¹à¤²à¥‡ à¤ªà¤¿à¤¤à¤¾ à¤œà¥€ à¤•à¥‡ à¤¸à¤¾à¤¥ à¤¶à¥à¤°à¥‚ à¤•à¤¿à¤¯à¤¾, à¤…à¤¬ à¤…à¤ªà¤¨à¥‡ à¤¬à¥‡à¤Ÿà¥‡ à¤•à¥‡ à¤¸à¤¾à¤¥ à¤®à¤¿à¤²à¤•à¤° à¤¦à¥à¤•à¤¾à¤¨ à¤šà¤²à¤¾à¤¤à¥‡ à¤¹à¥ˆà¤‚à¥¤
          </p>
          <p class="about-para">
            à¤—à¥‹à¤¦à¤°à¥‡à¤œ, à¤¤à¥à¤°à¤¿à¤µà¥‡à¤£à¥€, à¤”à¤° à¤²à¥‹à¤•à¤² â€” à¤¹à¤° à¤¬à¤œà¤Ÿ à¤”à¤° à¤œà¤¼à¤°à¥‚à¤°à¤¤ à¤•à¥‡ à¤¹à¤¿à¤¸à¤¾à¤¬ à¤¸à¥‡ à¤…à¤²à¤®à¤¾à¤°à¥€ à¤®à¤¿à¤²à¥‡à¤—à¥€à¥¤
            à¤­à¥ˆà¤¯à¤¾ à¤•à¥€ à¤–à¤¾à¤¸à¤¿à¤¯à¤¤: à¤¸à¤¹à¥€ à¤¸à¤²à¤¾à¤¹ à¤”à¤° à¤‡à¤®à¤¾à¤¨à¤¦à¤¾à¤° à¤¦à¤¾à¤®à¥¤ à¤•à¥‹à¤ˆ à¤œà¤¼à¤¬à¤°à¤¦à¤¸à¥à¤¤à¥€ à¤¨à¤¹à¥€à¤‚, à¤•à¥‹à¤ˆ à¤à¥‚à¤ à¤¾ à¤µà¤¾à¤¦à¤¾ à¤¨à¤¹à¥€à¤‚à¥¤
          </p>
          <p class="about-para about-highlight">
            "à¤œà¥‹ à¤—à¥à¤°à¤¾à¤¹à¤• à¤à¤• à¤¬à¤¾à¤° à¤†à¤¤à¤¾ à¤¹à¥ˆ, à¤µà¥‹ à¤…à¤—à¤²à¥€ à¤¬à¤¾à¤° à¤­à¥€ à¤¯à¤¹à¥€à¤‚ à¤†à¤¤à¤¾ à¤¹à¥ˆ" â€” à¤¯à¤¹à¥€ à¤¹à¤®à¤¾à¤°à¤¾ à¤­à¤°à¥‹à¤¸à¤¾ à¤¹à¥ˆà¥¤
          </p>
        </div>
        <div class="about-stats">
          <div class="stat">
            <span class="stat-number">{yearsInBusiness}+</span>
            <span class="stat-label">à¤¸à¤¾à¤² à¤•à¤¾ à¤…à¤¨à¥à¤­à¤µ</span>
          </div>
          <div class="stat">
            <span class="stat-number">3</span>
            <span class="stat-label">à¤¬à¥à¤°à¤¾à¤‚à¤¡ à¤‰à¤ªà¤²à¤¬à¥à¤§</span>
          </div>
          <div class="stat">
            <span class="stat-number">{shop.marketArea}</span>
            <span class="stat-label">à¤¬à¤¾à¤œà¤¼à¤¾à¤°, {shop.city}</span>
          </div>
        </div>
      </div>
    </div>
  </section>

  <!-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
       Â§5 CTA BAND â€” Final conversion strip
       â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â• -->
  <section class="cta-band">
    <div class="section-inner cta-band-inner">
      <h2 class="cta-band-title">à¤…à¤²à¤®à¤¾à¤°à¥€ à¤šà¤¾à¤¹à¤¿à¤? à¤…à¤­à¥€ à¤¬à¤¾à¤¤ à¤•à¥€à¤œà¤¿à¤</h2>
      <p class="cta-band-sub">WhatsApp à¤ªà¤° à¤®à¥ˆà¤¸à¥‡à¤œ à¤•à¥€à¤œà¤¿à¤ à¤¯à¤¾ à¤«à¤¼à¥‹à¤¨ à¤•à¥€à¤œà¤¿à¤ â€” à¤­à¥ˆà¤¯à¤¾ à¤¤à¥à¤°à¤‚à¤¤ à¤œà¤µà¤¾à¤¬ à¤¦à¥‡à¤‚à¤—à¥‡</p>
      <div class="cta-band-buttons">
        <a href={whatsappUrl} class="btn btn-whatsapp cta-band-btn" target="_blank" rel="noopener">
          <svg class="wa-icon" viewBox="0 0 24 24" width="18" height="18" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/></svg>
          WhatsApp à¤ªà¤° à¤®à¥ˆà¤¸à¥‡à¤œ à¤•à¥€à¤œà¤¿à¤
        </a>
        <a href={`tel:${shop.whatsappNumberE164}`} class="btn btn-outline cta-band-btn cta-band-phone" target="_blank" rel="noopener">
          ðŸ“ž à¤«à¤¼à¥‹à¤¨ à¤•à¥€à¤œà¤¿à¤
        </a>
      </div>
    </div>
  </section>

  <!-- â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
       Â§6 FOOTER
       â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â• -->
  <footer class="site-footer">
    <div class="section-inner footer-inner">
      <div class="footer-brand">
        <h3 class="footer-shop-name">{shop.brandName}</h3>
        <p class="footer-shop-name-en">{shop.brandNameEnglish}</p>
      </div>

      <div class="footer-grid">
        <div class="footer-col">
          <h4 class="footer-col-title">à¤ªà¤¤à¤¾</h4>
          <p class="footer-text">{shop.marketArea}, {shop.city}</p>
          <a href="https://maps.google.com/?q=Harringtonganj+Ayodhya" target="_blank" rel="noopener" class="footer-link">
            ðŸ“ à¤¨à¤•à¥à¤¶à¤¾ à¤¦à¥‡à¤–à¤¿à¤
          </a>
        </div>
        <div class="footer-col">
          <h4 class="footer-col-title">à¤¸à¤®à¤¯</h4>
          <p class="footer-text">à¤¸à¥‹à¤®à¤µà¤¾à¤°â€“à¤¶à¤¨à¤¿à¤µà¤¾à¤°</p>
          <p class="footer-text">à¤¸à¥à¤¬à¤¹ 10 à¤¬à¤œà¥‡ â€“ à¤¶à¤¾à¤® 8 à¤¬à¤œà¥‡</p>
          <p class="footer-text footer-sunday">à¤°à¤µà¤¿à¤µà¤¾à¤° à¤¬à¤‚à¤¦</p>
        </div>
        <div class="footer-col">
          <h4 class="footer-col-title">à¤¸à¤‚à¤ªà¤°à¥à¤•</h4>
          <a href={`tel:${shop.whatsappNumberE164}`} class="footer-link">ðŸ“ž à¤«à¤¼à¥‹à¤¨ à¤•à¥€à¤œà¤¿à¤</a>
          <a href={whatsappUrl} target="_blank" rel="noopener" class="footer-link">ðŸ’¬ WhatsApp</a>
          <a href="/visit" class="footer-link">ðŸª à¤¦à¥à¤•à¤¾à¤¨ à¤†à¤‡à¤</a>
        </div>
      </div>

      <hr class="brass-divider" />
      <p class="footer-credit">
        <span class="footer-credit-text">Powered by</span>
        <span class="footer-credit-brand">Yugma Labs</span>
      </p>
    </div>
  </footer>
</BaseLayout>

<style>
  /* ================================================================
   * Â§1 HERO
   * ================================================================ */
  .hero {
    position: relative;
    background: linear-gradient(
      160deg,
      var(--color-primary) 0%,
      var(--color-primary-deep) 60%,
      #2A1005 100%
    );
    color: var(--color-text-on-primary);
    padding: var(--s12) var(--s4) var(--s10);
    text-align: center;
    overflow: hidden;
  }

  /* Subtle diagonal pattern overlay */
  .hero-bg-pattern {
    position: absolute;
    inset: 0;
    opacity: 0.04;
    background-image: repeating-linear-gradient(
      45deg,
      transparent,
      transparent 20px,
      rgba(255,255,255,0.1) 20px,
      rgba(255,255,255,0.1) 21px
    );
    pointer-events: none;
  }

  .hero-content {
    position: relative;
    max-width: 1100px;
    margin: 0 auto;
  }

  .hero-inner {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s8);
    align-items: center;
  }

  .hero-copy {
    width: 100%;
    max-width: 620px;
    margin: 0 auto;
    min-width: 0;
  }

  /* Face photo with brass ring */
  .hero-photo-wrap {
    position: relative;
    display: inline-block;
    margin-bottom: var(--s6);
  }

  .hero-photo {
    width: 140px;
    height: 140px;
    border-radius: 50%;
    object-fit: cover;
    border: 4px solid var(--color-accent);
    box-shadow: var(--shadow-hero);
  }

  .hero-photo-fallback {
    width: 140px;
    height: 140px;
    border-radius: 50%;
    background: linear-gradient(135deg, var(--color-secondary), var(--color-primary));
    display: inline-flex;
    align-items: center;
    justify-content: center;
    border: 4px solid var(--color-accent);
    box-shadow: var(--shadow-hero);
  }

  .hero-initials {
    font-family: var(--font-deva-display);
    font-size: 3.5rem;
    color: var(--color-text-on-primary);
  }

  .hero-photo-ring {
    position: absolute;
    inset: -6px;
    border-radius: 50%;
    border: 2px solid var(--color-accent-glow);
    opacity: 0.4;
    pointer-events: none;
  }

  .hero-showcase {
    width: 100%;
    max-width: min(430px, 100%);
    margin: 0 auto;
    color: var(--color-text-primary);
    min-width: 0;
  }

  .hero-showcase-card {
    display: grid;
    grid-template-columns: minmax(128px, 42%) minmax(0, 1fr);
    overflow: hidden;
    border: 1px solid rgba(212, 165, 71, 0.48);
    border-radius: 12px;
    background: var(--color-surface);
    box-shadow: 0 18px 50px rgba(0, 0, 0, 0.22);
    text-align: left;
    min-width: 0;
  }

  .hero-showcase-image,
  .hero-showcase-placeholder {
    width: 100%;
    max-width: 100%;
    height: 100%;
    min-height: 164px;
    background: #EFE4D0;
    min-width: 0;
  }

  .hero-showcase-image {
    display: block;
    object-fit: cover;
  }

  .hero-showcase-placeholder {
    display: flex;
    align-items: center;
    justify-content: center;
    color: var(--color-primary);
  }

  .hero-showcase-body {
    display: flex;
    flex-direction: column;
    justify-content: center;
    min-width: 0;
    max-width: 100%;
    padding: var(--s4);
  }

  .hero-showcase-kicker {
    font-family: var(--font-deva-body);
    font-size: 0.78rem;
    font-weight: 700;
    color: var(--color-primary);
    margin-bottom: var(--s2);
  }

  .hero-showcase-name {
    font-family: var(--font-deva-body);
    font-size: 1rem;
    line-height: 1.35;
    color: var(--color-text-primary);
    margin-bottom: var(--s2);
    overflow-wrap: anywhere;
  }

  .hero-showcase-price {
    font-family: var(--font-mono);
    font-size: 1.1rem;
    font-weight: 700;
    color: var(--color-accent);
  }

  .hero-showcase-note {
    font-family: var(--font-deva-body);
    font-size: 0.86rem;
    color: rgba(250, 243, 231, 0.72);
    margin-top: var(--s3);
    text-align: center;
  }

  .hero-name {
    font-family: var(--font-deva-display);
    font-size: 2.5rem;
    font-weight: 400;
    line-height: 1.15;
    margin-bottom: var(--s1);
  }

  .hero-name-en {
    font-family: var(--font-en-display);
    font-size: 1rem;
    font-weight: 400;
    font-style: italic;
    opacity: 0.7;
    margin-bottom: var(--s4);
  }

  .hero-tagline {
    font-family: var(--font-deva-body);
    font-size: 1.15rem;
    opacity: 0.85;
    margin-bottom: var(--s5);
    line-height: 1.5;
  }

  .hero-proof-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: var(--s2);
    margin-bottom: var(--s5);
  }

  .hero-proof {
    padding: var(--s3);
    border: 1px solid rgba(212, 165, 71, 0.22);
    border-radius: 8px;
    background: rgba(255, 255, 255, 0.06);
    text-align: left;
    min-width: 0;
  }

  .hero-proof strong {
    display: block;
    font-family: var(--font-mono);
    font-size: 1rem;
    line-height: 1.2;
    color: var(--color-accent-glow);
  }

  .hero-proof span {
    display: block;
    font-family: var(--font-deva-body);
    font-size: 0.78rem;
    color: rgba(250, 243, 231, 0.74);
    line-height: 1.35;
  }

  /* Trust badges */
  .hero-badges {
    display: flex;
    align-items: center;
    justify-content: center;
    flex-wrap: wrap;
    gap: var(--s1);
    font-family: var(--font-deva-body);
    font-size: 0.85rem;
    opacity: 0.75;
    margin-bottom: var(--s6);
  }

  .badge {
    display: inline-flex;
    align-items: center;
    gap: var(--s1);
  }

  .badge-gst {
    background: rgba(184, 134, 11, 0.25);
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 0.8rem;
  }

  .badge-dot {
    opacity: 0.5;
    margin: 0 var(--s1);
  }

  /* Voice greeting */
  .hero-voice {
    margin-bottom: var(--s6);
  }

  .btn-voice {
    font-family: var(--font-deva-body);
    font-size: 0.9rem;
    font-weight: 600;
    background: rgba(255, 255, 255, 0.12);
    border: 1px solid rgba(255, 255, 255, 0.25);
    color: var(--color-text-on-primary);
    padding: var(--s2) var(--s5);
    border-radius: 24px;
    cursor: pointer;
    transition: all 0.2s;
    display: inline-flex;
    align-items: center;
    gap: var(--s2);
  }

  .btn-voice:hover {
    background: rgba(255, 255, 255, 0.22);
    border-color: rgba(255, 255, 255, 0.4);
  }

  .btn-voice.playing {
    background: var(--color-accent);
    border-color: var(--color-accent);
  }

  /* Hero CTAs */
  .hero-ctas {
    display: flex;
    flex-direction: column;
    gap: var(--s3);
    align-items: center;
    width: 100%;
  }

  .hero-cta {
    width: 100%;
    max-width: min(320px, 100%);
    font-size: 1rem;
  }

  .hero-cta-app {
    border-color: rgba(255, 255, 255, 0.4);
    color: var(--color-text-on-primary);
  }

  .hero-cta-app:hover {
    background: rgba(255, 255, 255, 0.12);
    border-color: var(--color-text-on-primary);
    color: var(--color-text-on-primary);
  }

  .wa-icon {
    flex-shrink: 0;
  }

  .assurance-strip {
    background: #FFF8EA;
    border-bottom: 1px solid var(--color-divider-solid);
    padding: var(--s4);
  }

  .assurance-inner {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s3);
    width: 100%;
    max-width: 1100px;
    margin: 0 auto;
  }

  .assurance-item {
    display: grid;
    grid-template-columns: 34px minmax(0, 1fr);
    gap: var(--s3);
    align-items: center;
    padding: var(--s3);
    border: 1px solid rgba(107, 52, 16, 0.10);
    border-radius: 8px;
    background: rgba(255, 250, 240, 0.82);
    text-align: left;
  }

  .assurance-mark {
    width: 34px;
    height: 34px;
    border-radius: 8px;
    background:
      linear-gradient(135deg, rgba(184, 134, 11, 0.22), rgba(107, 52, 16, 0.10));
    position: relative;
  }

  .assurance-mark::after {
    content: "";
    position: absolute;
    left: 11px;
    top: 8px;
    width: 9px;
    height: 15px;
    border: solid var(--color-primary);
    border-width: 0 2px 2px 0;
    transform: rotate(42deg);
  }

  .assurance-item strong {
    display: block;
    font-family: var(--font-deva-body);
    font-size: 0.95rem;
    color: var(--color-primary);
    line-height: 1.25;
  }

  .assurance-item span {
    display: block;
    font-family: var(--font-deva-body);
    font-size: 0.8rem;
    color: var(--color-text-muted);
    line-height: 1.35;
  }

  /* ================================================================
   * Â§2 TRUST SECTION
   * ================================================================ */
  .trust-section {
    background: var(--color-bg-warmer);
    text-align: center;
  }

  .trust-grid {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s4);
  }

  .trust-card {
    background: var(--color-surface);
    border-radius: 12px;
    padding: var(--s6) var(--s4);
    border: 1px solid var(--color-divider-solid);
    box-shadow: var(--shadow-card);
    transition: box-shadow 0.2s;
    min-width: 0;
  }

  .trust-card:hover {
    box-shadow: var(--shadow-card-hover);
  }

  .trust-icon {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 56px;
    height: 56px;
    border-radius: 14px;
    background: linear-gradient(135deg, rgba(107,52,16,0.08) 0%, rgba(184,134,11,0.10) 100%);
    margin: 0 auto var(--s4);
    color: var(--color-primary);
  }

  .trust-icon svg {
    width: 30px;
    height: 30px;
  }

  .trust-title {
    font-family: var(--font-deva-body);
    font-size: 1.1rem;
    font-weight: 700;
    color: var(--color-primary);
    margin-bottom: var(--s2);
  }

  .trust-desc {
    font-family: var(--font-deva-body);
    font-size: 0.9rem;
    color: var(--color-text-secondary);
    line-height: 1.5;
    overflow-wrap: anywhere;
  }

  /* ================================================================
   * Â§3 CATALOG
   * ================================================================ */
  .catalog-section {
    text-align: center;
  }

  .catalog-toolbar {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s4);
    align-items: center;
    margin-bottom: var(--s6);
    text-align: left;
  }

  .catalog-count {
    display: inline-flex;
    align-items: baseline;
    gap: var(--s2);
    color: var(--color-text-secondary);
    font-family: var(--font-deva-body);
  }

  .catalog-count strong {
    font-family: var(--font-mono);
    font-size: 1.4rem;
    color: var(--color-primary);
  }

  .catalog-count span {
    font-size: 0.92rem;
  }

  .catalog-chips {
    display: flex;
    gap: var(--s2);
    overflow-x: auto;
    padding-bottom: var(--s1);
    scrollbar-width: none;
  }

  .catalog-chips::-webkit-scrollbar {
    display: none;
  }

  .catalog-chip {
    flex: 0 0 auto;
    min-height: 36px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: var(--s2) var(--s4);
    border: 1px solid var(--color-divider-solid);
    border-radius: 999px;
    background: var(--color-surface);
    color: var(--color-text-secondary);
    font-family: var(--font-en-body);
    font-size: 0.9rem;
    box-shadow: 0 1px 4px rgba(74, 35, 8, 0.06);
  }

  .catalog-grid {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s5);
    margin-bottom: var(--s8);
    text-align: left;
  }

  .sku-card {
    background: var(--color-surface);
    border-radius: 12px;
    overflow: hidden;
    border: 1px solid var(--color-divider-solid);
    box-shadow: var(--shadow-card);
    transition: box-shadow 0.25s, transform 0.25s;
    display: flex;
    flex-direction: column;
    min-width: 0;
  }

  .sku-card:hover {
    box-shadow: var(--shadow-card-hover);
    transform: translateY(-2px);
  }

  .sku-photo-wrap {
    position: relative;
    overflow: hidden;
  }

  .sku-badge {
    position: absolute;
    z-index: 1;
    left: var(--s3);
    top: var(--s3);
    padding: 4px 10px;
    border-radius: 999px;
    background: rgba(31, 22, 17, 0.78);
    color: #fff;
    font-family: var(--font-en-body);
    font-size: 0.78rem;
    line-height: 1;
    backdrop-filter: blur(4px);
  }

  .sku-photo {
    width: 100%;
    aspect-ratio: 4/3;
    object-fit: cover;
    display: block;
  }

  .sku-photo-placeholder {
    width: 100%;
    aspect-ratio: 4/3;
    background: linear-gradient(
      150deg,
      #EFE4D0 0%,
      #E0CFB4 60%,
      #D4C09A 100%
    );
    display: flex;
    align-items: center;
    justify-content: center;
  }

  .sku-almirah-svg {
    width: 56px;
    height: 68px;
    color: var(--color-primary);
    opacity: 0.45;
    stroke-width: 2.2;
  }

  .sku-body {
    padding: var(--s4);
    flex: 1;
    display: flex;
    flex-direction: column;
    min-width: 0;
  }

  .sku-name {
    font-family: var(--font-deva-body);
    font-size: 1.05rem;
    font-weight: 700;
    color: var(--color-text-primary);
    margin-bottom: var(--s1);
    overflow-wrap: anywhere;
  }

  .sku-name-en {
    font-family: var(--font-en-body);
    font-size: 0.85rem;
    color: var(--color-text-muted);
    margin-bottom: var(--s2);
    overflow-wrap: anywhere;
  }

  .sku-price {
    font-family: var(--font-mono);
    font-size: 1.25rem;
    font-weight: 600;
    color: var(--color-accent);
    margin-bottom: 0;
  }

  .sku-price-row {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: var(--s2);
    margin-bottom: var(--s3);
  }

  .sku-price-label {
    font-family: var(--font-deva-body);
    font-size: 0.78rem;
    color: var(--color-text-muted);
  }

  .sku-meta {
    display: flex;
    flex-wrap: wrap;
    gap: var(--s2);
    margin-bottom: var(--s4);
  }

  .sku-meta span {
    display: inline-flex;
    align-items: center;
    min-height: 26px;
    padding: 2px 8px;
    border-radius: 6px;
    background: rgba(184, 134, 11, 0.10);
    color: var(--color-text-secondary);
    font-family: var(--font-deva-body);
    font-size: 0.76rem;
    line-height: 1.2;
  }

  .sku-cta {
    margin-top: auto;
    width: 100%;
    align-self: stretch;
    font-size: 0.9rem;
    min-height: 44px;
    border-radius: 8px;
  }

  /* Empty state */
  .catalog-empty {
    padding: var(--s12) var(--s4);
    text-align: center;
    border: 2px dashed var(--color-divider-solid);
    border-radius: 16px;
    margin-bottom: var(--s8);
  }

  .catalog-empty-icon {
    font-size: 3rem;
    display: block;
    margin-bottom: var(--s3);
    opacity: 0.4;
  }

  .catalog-empty-text {
    font-family: var(--font-deva-body);
    font-size: 1rem;
    color: var(--color-text-muted);
  }

  /* Catalog CTA */
  .catalog-cta-wrap {
    text-align: center;
  }

  .catalog-cta {
    font-size: 1.05rem;
    padding: var(--s3) var(--s8);
  }

  .catalog-cta-note {
    font-family: var(--font-deva-body);
    font-size: 0.85rem;
    color: var(--color-text-muted);
    margin-top: var(--s3);
  }

  /* ================================================================
   * Â§4 ABOUT
   * ================================================================ */
  .about-section {
    background: var(--color-bg-warmer);
  }

  .about-content {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s8);
  }

  .about-para {
    font-family: var(--font-deva-body);
    font-size: 1rem;
    color: var(--color-text-secondary);
    line-height: 1.7;
    margin-bottom: var(--s4);
  }

  .about-highlight {
    font-family: var(--font-deva-display);
    font-size: 1.15rem;
    color: var(--color-primary);
    font-style: italic;
    border-left: 3px solid var(--color-accent);
    padding-left: var(--s4);
    margin-top: var(--s4);
  }

  .about-stats {
    display: grid;
    grid-template-columns: 1fr 1fr 1fr;
    gap: var(--s3);
    text-align: center;
  }

  .stat {
    background: var(--color-surface);
    border-radius: 12px;
    padding: var(--s4) var(--s2);
    border: 1px solid var(--color-divider-solid);
  }

  .stat-number {
    display: block;
    font-family: var(--font-mono);
    font-size: 1.5rem;
    font-weight: 700;
    color: var(--color-primary);
    margin-bottom: var(--s1);
  }

  .stat-label {
    font-family: var(--font-deva-body);
    font-size: 0.75rem;
    color: var(--color-text-muted);
  }

  /* ================================================================
   * Â§5 CTA BAND
   * ================================================================ */
  .cta-band {
    background: var(--color-primary);
    color: var(--color-text-on-primary);
    padding: var(--s10) var(--s4);
    text-align: center;
  }

  .cta-band-title {
    font-family: var(--font-deva-display);
    font-size: 1.75rem;
    font-weight: 400;
    margin-bottom: var(--s2);
  }

  .cta-band-sub {
    font-family: var(--font-deva-body);
    font-size: 0.95rem;
    opacity: 0.8;
    margin-bottom: var(--s6);
  }

  .cta-band-buttons {
    display: flex;
    flex-direction: column;
    gap: var(--s3);
    align-items: center;
  }

  .cta-band-btn {
    width: 100%;
    max-width: 320px;
  }

  .cta-band-phone {
    border-color: rgba(255,255,255,0.4);
    color: var(--color-text-on-primary);
  }

  .cta-band-phone:hover {
    background: rgba(255,255,255,0.12);
    border-color: #fff;
    color: #fff;
  }

  /* ================================================================
   * Â§6 FOOTER
   * ================================================================ */
  .site-footer {
    background: var(--color-primary-deep);
    color: var(--color-text-on-primary);
    padding: var(--s10) var(--s4) var(--s6);
  }

  .footer-brand {
    text-align: center;
    margin-bottom: var(--s8);
  }

  .footer-shop-name {
    font-family: var(--font-deva-display);
    font-size: 1.5rem;
    font-weight: 400;
  }

  .footer-shop-name-en {
    font-family: var(--font-en-display);
    font-size: 0.85rem;
    font-style: italic;
    opacity: 0.6;
  }

  .footer-grid {
    display: grid;
    grid-template-columns: 1fr;
    gap: var(--s6);
    margin-bottom: var(--s6);
  }

  .footer-col-title {
    font-family: var(--font-deva-body);
    font-size: 0.8rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    color: var(--color-accent);
    margin-bottom: var(--s2);
  }

  .footer-text {
    font-family: var(--font-deva-body);
    font-size: 0.9rem;
    opacity: 0.8;
    line-height: 1.5;
  }

  .footer-sunday {
    color: var(--color-accent);
    font-weight: 600;
    opacity: 1;
  }

  .footer-link {
    font-family: var(--font-deva-body);
    font-size: 0.9rem;
    color: var(--color-accent-glow);
    display: block;
    padding: var(--s1) 0;
    transition: color 0.15s;
  }

  .footer-link:hover {
    color: #fff;
  }

  .footer-credit {
    text-align: center;
    margin-top: var(--s4);
  }

  .footer-credit-text {
    font-family: var(--font-en-body);
    font-size: 0.75rem;
    opacity: 0.4;
  }

  .footer-credit-brand {
    font-family: var(--font-en-display);
    font-size: 0.8rem;
    opacity: 0.5;
    font-style: italic;
    margin-left: var(--s1);
  }

  /* ================================================================
   * RESPONSIVE â€” Desktop (768px+)
   * ================================================================ */
  @media (min-width: 768px) {
    .hero {
      padding: var(--s16) var(--s8) var(--s12);
      text-align: left;
    }

    .hero-inner {
      grid-template-columns: minmax(0, 0.95fr) minmax(320px, 0.72fr);
      gap: var(--s12);
    }

    .hero-copy {
      margin: 0;
    }

    .hero-name {
      font-size: 3.25rem;
    }

    .hero-badges {
      justify-content: flex-start;
    }

    .hero-proof-grid {
      grid-template-columns: repeat(4, minmax(0, 1fr));
    }

    .hero-ctas {
      flex-direction: row;
      justify-content: flex-start;
    }

    .hero-showcase {
      max-width: 420px;
      margin: 0;
    }

    .hero-showcase-card {
      grid-template-columns: 1fr;
    }

    .hero-showcase-image,
    .hero-showcase-placeholder {
      height: 310px;
      min-height: 310px;
    }

    .hero-showcase-note {
      text-align: left;
    }

    .assurance-inner {
      grid-template-columns: repeat(4, minmax(0, 1fr));
    }

    .trust-grid {
      grid-template-columns: repeat(3, 1fr);
    }

    .catalog-toolbar {
      grid-template-columns: auto minmax(0, 1fr);
      text-align: left;
    }

    .catalog-chips {
      justify-content: flex-end;
    }

    .catalog-grid {
      grid-template-columns: repeat(2, 1fr);
    }

    .about-content {
      grid-template-columns: 2fr 1fr;
      align-items: start;
    }

    .cta-band-title {
      font-size: 2.25rem;
    }

    .cta-band-buttons {
      flex-direction: row;
      justify-content: center;
    }

    .footer-grid {
      grid-template-columns: repeat(3, 1fr);
    }
  }

  @media (min-width: 1024px) {
    .catalog-grid {
      grid-template-columns: repeat(3, 1fr);
    }
  }
</style>

<script define:vars={{ skuData: JSON.stringify(shop.curatedPreview), ownerName: shop.ownerName }}>
  const skus = JSON.parse(skuData);
  const voiceBtnLabel = 'ðŸŽ¤ ' + ownerName + ' à¤•à¥€ à¤†à¤µà¤¾à¤œà¤¼ à¤¸à¥à¤¨à¤¿à¤';

  function toggleVoice() {
    const audio = document.getElementById('greetingAudio');
    const btn = document.getElementById('voiceBtn');
    if (!audio || !btn) return;

    if (audio.paused) {
      audio.play().then(() => {
        btn.classList.add('playing');
        btn.textContent = 'ðŸ”Š à¤¬à¤‚à¤¦ à¤•à¥€à¤œà¤¿à¤';
      }).catch(() => {});
    } else {
      audio.pause();
      audio.currentTime = 0;
      btn.classList.remove('playing');
      btn.textContent = voiceBtnLabel;
    }

    audio.addEventListener('ended', () => {
      btn.classList.remove('playing');
      btn.textContent = voiceBtnLabel;
    }, { once: true });
  }

  window.toggleVoice = toggleVoice;
</script>


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=3 f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/marketing_site/src/pages/index.astro > $env:TEMP'"\\index.diff; (Get-Item "'$env:TEMP'"\\index.diff).Length; Get-Content "'$env:TEMP'"\\index.diff -TotalCount 500" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1112ms:
38202
diff --git a/apps/marketing_site/src/pages/index.astro b/apps/marketing_site/src/pages/index.astro
index 0e17fc2..e0fdb95 100644
--- a/apps/marketing_site/src/pages/index.astro
+++ b/apps/marketing_site/src/pages/index.astro
@@ -32,12 +32,35 @@ const appUrl = 'https://play.google.com/store/apps/details?id=com.suniltrading.a
 const hasVoiceNote = shop.greetingVoiceNoteUrl.length > 0;
 const hasFacePhoto = shop.shopkeeperFaceUrl.length > 0;
 const hasCatalog = shop.curatedPreview.length > 0;
+const heroSku = shop.curatedPreview.find((sku) => sku.thumbnailUrl.length > 0) ?? shop.curatedPreview[0] ?? null;
+const startingPrice = hasCatalog
+  ? Math.min(...shop.curatedPreview.map((sku) => sku.priceInr))
+  : 0;
+const heroProofs = [
+  { value: '50+', label: 'डिज़ाइन' },
+  { value: '2 दिन', label: 'लोकल डिलीवरी' },
+  { value: 'ब्रांड', label: 'वारंटी' },
+  { value: startingPrice > 0 ? `₹${startingPrice.toLocaleString('en-IN')}` : '₹₹', label: 'से शुरू' },
+];
+const servicePromises = [
+  { title: 'घर तक डिलीवरी', desc: 'अयोध्या और आसपास डिलीवरी सहायता' },
+  { title: 'फिटिंग सहायता', desc: 'सेटअप, लॉक और शेल्फ़ समझाकर' },
+  { title: 'ब्रांड वारंटी', desc: 'Godrej और भरोसेमंद मॉडल' },
+  { title: 'WhatsApp भाव', desc: 'फ़ोटो भेजिए, तुरंत सही सलाह' },
+];
+const catalogChips = ['2 Door', '3 Door', 'Mirror', 'Locker', 'Budget', 'Premium'];
+const skuLabels = ['Best pick', 'Premium', 'Mirror', 'Compact', 'Budget', 'Locker'];
+const skuMeta = ['ब्रांड वारंटी', 'डिलीवरी सहायता', 'स्टॉक पूछिए'];
 
 // Build WhatsApp URL per SKU
 function skuWhatsApp(skuName: string): string {
   return `${whatsappBase}?text=${encodeURIComponent(`नमस्ते ${shop.ownerName}, मुझे ${skuName} के बारे में जानना है`)}`;
 }
 
+function skuLabel(index: number): string {
+  return skuLabels[index % skuLabels.length];
+}
+
 // Group SKUs by occasion for tabbed display
 const occasions = [
   { id: 'shaadi', label: 'शादी के लिए', labelEn: 'Wedding' },
@@ -54,9 +77,11 @@ const occasions = [
   <header class="hero">
     <div class="hero-bg-pattern"></div>
     <div class="hero-content">
+      <div class="hero-inner">
+        <div class="hero-copy">
       <!-- Bhaiya's face -->
-      <div class="hero-photo-wrap">
-        {hasFacePhoto ? (
+      {hasFacePhoto && (
+        <div class="hero-photo-wrap">
           <img
             src={shop.shopkeeperFaceUrl}
             alt={shop.ownerName}
@@ -65,19 +90,24 @@ const occasions = [
             height="140"
             loading="eager"
           />
-        ) : (
-          <div class="hero-photo-fallback">
-            <span class="hero-initials">{shop.brandName.charAt(0)}</span>
-          </div>
-        )}
-        <div class="hero-photo-ring"></div>
-      </div>
+          <div class="hero-photo-ring"></div>
+        </div>
+      )}
 
       <h1 class="hero-name">{shop.brandName}</h1>
       <p class="hero-name-en">{shop.brandNameEnglish}</p>
 
       <p class="hero-tagline">{shop.taglineDevanagari}</p>
 
+      <div class="hero-proof-grid" aria-label="Shop highlights">
+        {heroProofs.map((proof) => (
+          <div class="hero-proof">
+            <strong>{proof.value}</strong>
+            <span>{proof.label}</span>
+          </div>
+        ))}
+      </div>
+
       <!-- Trust badges inline -->
       <div class="hero-badges">
         <span class="badge">
@@ -116,9 +146,62 @@ const occasions = [
           दुकान ऐप खोलिए
         </a>
       </div>
+        </div>
+
+        {heroSku && (
+          <div class="hero-showcase" aria-label="Featured almirah">
+            <div class="hero-showcase-card">
+              {heroSku.thumbnailUrl ? (
+                <img
+                  src={heroSku.thumbnailUrl}
+                  alt={heroSku.nameDevanagari}
+                  class="hero-showcase-image"
+                  width="520"
+                  height="390"
+                  loading="eager"
+                  decoding="async"
+                />
+              ) : (
+                <div class="hero-showcase-placeholder">
+                  <svg class="sku-almirah-svg" viewBox="0 0 80 96" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">
+                    <rect x="6" y="4" width="68" height="78" rx="3"/>
+                    <line x1="40" y1="4" x2="40" y2="82"/>
+                    <line x1="6" y1="26" x2="40" y2="26"/>
+                    <line x1="40" y1="26" x2="74" y2="26"/>
+                    <circle cx="33" cy="46" r="3.5"/>
+                    <circle cx="47" cy="46" r="3.5"/>
+                    <line x1="16" y1="82" x2="16" y2="92"/>
+                    <line x1="64" y1="82" x2="64" y2="92"/>
+                  </svg>
+                </div>
+              )}
+              <div class="hero-showcase-body">
+                <span class="hero-showcase-kicker">भैया की पसंद</span>
+                <strong class="hero-showcase-name">{heroSku.nameDevanagari}</strong>
+                <span class="hero-showcase-price">₹{heroSku.priceInr.toLocaleString('en-IN')}</span>
+              </div>
+            </div>
+            <p class="hero-showcase-note">फ़ोटो, दाम और WhatsApp पूछताछ एक ही जगह</p>
+          </div>
+        )}
+      </div>
     </div>
   </header>
 
+  <section class="assurance-strip" aria-label="Shop services">
+    <div class="assurance-inner">
+      {servicePromises.map((promise) => (
+        <div class="assurance-item">
+          <span class="assurance-mark" aria-hidden="true"></span>
+          <div>
+            <strong>{promise.title}</strong>
+            <span>{promise.desc}</span>
+          </div>
+        </div>
+      ))}
+    </div>
+  </section>
+
   <!-- ═══════════════════════════════════════════════════════
        §2 भरोसा (TRUST) — Why this shop, why 23 years
        ═══════════════════════════════════════════════════════ -->
@@ -175,11 +258,24 @@ const occasions = [
       <p class="section-subtitle">Hand-picked by Sunil-bhaiya for every occasion</p>
       <hr class="brass-divider" />
 
+      <div class="catalog-toolbar" aria-label="Catalog filters">
+        <div class="catalog-count">
+          <strong>{shop.curatedPreview.length}</strong>
+          <span>ताज़ा मॉडल चुने गए</span>
+        </div>
+        <div class="catalog-chips">
+          {catalogChips.map((chip) => (
+            <a href="#catalog" class="catalog-chip">{chip}</a>
+          ))}
+        </div>
+      </div>
+
       {hasCatalog ? (
         <div class="catalog-grid">
-          {shop.curatedPreview.map((sku: SkuPreview) => (
+          {shop.curatedPreview.map((sku: SkuPreview, index: number) => (
             <div class="sku-card">
               <div class="sku-photo-wrap">
+                <span class="sku-badge">{skuLabel(index)}</span>
                 {sku.thumbnailUrl ? (
                   <img
                     src={sku.thumbnailUrl}
@@ -207,7 +303,15 @@ const occasions = [
               <div class="sku-body">
                 <h3 class="sku-name">{sku.nameDevanagari}</h3>
                 <p class="sku-name-en">{sku.nameEnglish}</p>
-                <p class="sku-price">₹{sku.priceInr.toLocaleString('en-IN')}</p>
+                <div class="sku-price-row">
+                  <span class="sku-price-label">आज का भाव</span>
+                  <p class="sku-price">₹{sku.priceInr.toLocaleString('en-IN')}</p>
+                </div>
+                <div class="sku-meta">
+                  {skuMeta.map((meta) => (
+                    <span>{meta}</span>
+                  ))}
+                </div>
                 <a
                   href={skuWhatsApp(sku.nameDevanagari)}
                   class="btn btn-whatsapp sku-cta"
@@ -373,10 +477,24 @@ const occasions = [
 
   .hero-content {
     position: relative;
-    max-width: 600px;
+    max-width: 1100px;
     margin: 0 auto;
   }
 
+  .hero-inner {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s8);
+    align-items: center;
+  }
+
+  .hero-copy {
+    width: 100%;
+    max-width: 620px;
+    margin: 0 auto;
+    min-width: 0;
+  }
+
   /* Face photo with brass ring */
   .hero-photo-wrap {
     position: relative;
@@ -420,6 +538,89 @@ const occasions = [
     pointer-events: none;
   }
 
+  .hero-showcase {
+    width: 100%;
+    max-width: min(430px, 100%);
+    margin: 0 auto;
+    color: var(--color-text-primary);
+    min-width: 0;
+  }
+
+  .hero-showcase-card {
+    display: grid;
+    grid-template-columns: minmax(128px, 42%) minmax(0, 1fr);
+    overflow: hidden;
+    border: 1px solid rgba(212, 165, 71, 0.48);
+    border-radius: 12px;
+    background: var(--color-surface);
+    box-shadow: 0 18px 50px rgba(0, 0, 0, 0.22);
+    text-align: left;
+    min-width: 0;
+  }
+
+  .hero-showcase-image,
+  .hero-showcase-placeholder {
+    width: 100%;
+    max-width: 100%;
+    height: 100%;
+    min-height: 164px;
+    background: #EFE4D0;
+    min-width: 0;
+  }
+
+  .hero-showcase-image {
+    display: block;
+    object-fit: cover;
+  }
+
+  .hero-showcase-placeholder {
+    display: flex;
+    align-items: center;
+    justify-content: center;
+    color: var(--color-primary);
+  }
+
+  .hero-showcase-body {
+    display: flex;
+    flex-direction: column;
+    justify-content: center;
+    min-width: 0;
+    max-width: 100%;
+    padding: var(--s4);
+  }
+
+  .hero-showcase-kicker {
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    font-weight: 700;
+    color: var(--color-primary);
+    margin-bottom: var(--s2);
+  }
+
+  .hero-showcase-name {
+    font-family: var(--font-deva-body);
+    font-size: 1rem;
+    line-height: 1.35;
+    color: var(--color-text-primary);
+    margin-bottom: var(--s2);
+    overflow-wrap: anywhere;
+  }
+
+  .hero-showcase-price {
+    font-family: var(--font-mono);
+    font-size: 1.1rem;
+    font-weight: 700;
+    color: var(--color-accent);
+  }
+
+  .hero-showcase-note {
+    font-family: var(--font-deva-body);
+    font-size: 0.86rem;
+    color: rgba(250, 243, 231, 0.72);
+    margin-top: var(--s3);
+    text-align: center;
+  }
+
   .hero-name {
     font-family: var(--font-deva-display);
     font-size: 2.5rem;
@@ -445,6 +646,38 @@ const occasions = [
     line-height: 1.5;
   }
 
+  .hero-proof-grid {
+    display: grid;
+    grid-template-columns: repeat(2, minmax(0, 1fr));
+    gap: var(--s2);
+    margin-bottom: var(--s5);
+  }
+
+  .hero-proof {
+    padding: var(--s3);
+    border: 1px solid rgba(212, 165, 71, 0.22);
+    border-radius: 8px;
+    background: rgba(255, 255, 255, 0.06);
+    text-align: left;
+    min-width: 0;
+  }
+
+  .hero-proof strong {
+    display: block;
+    font-family: var(--font-mono);
+    font-size: 1rem;
+    line-height: 1.2;
+    color: var(--color-accent-glow);
+  }
+
+  .hero-proof span {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    color: rgba(250, 243, 231, 0.74);
+    line-height: 1.35;
+  }
+
   /* Trust badges */
   .hero-badges {
     display: flex;
@@ -513,11 +746,12 @@ const occasions = [
     flex-direction: column;
     gap: var(--s3);
     align-items: center;
+    width: 100%;
   }
 
   .hero-cta {
     width: 100%;
-    max-width: 320px;
+    max-width: min(320px, 100%);
     font-size: 1rem;
   }
 
@@ -536,6 +770,70 @@ const occasions = [
     flex-shrink: 0;
   }
 
+  .assurance-strip {
+    background: #FFF8EA;
+    border-bottom: 1px solid var(--color-divider-solid);
+    padding: var(--s4);
+  }
+
+  .assurance-inner {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s3);
+    width: 100%;
+    max-width: 1100px;
+    margin: 0 auto;
+  }
+
+  .assurance-item {
+    display: grid;
+    grid-template-columns: 34px minmax(0, 1fr);
+    gap: var(--s3);
+    align-items: center;
+    padding: var(--s3);
+    border: 1px solid rgba(107, 52, 16, 0.10);
+    border-radius: 8px;
+    background: rgba(255, 250, 240, 0.82);
+    text-align: left;
+  }
+
+  .assurance-mark {
+    width: 34px;
+    height: 34px;
+    border-radius: 8px;
+    background:
+      linear-gradient(135deg, rgba(184, 134, 11, 0.22), rgba(107, 52, 16, 0.10));
+    position: relative;
+  }
+
+  .assurance-mark::after {
+    content: "";
+    position: absolute;
+    left: 11px;
+    top: 8px;
+    width: 9px;
+    height: 15px;
+    border: solid var(--color-primary);
+    border-width: 0 2px 2px 0;
+    transform: rotate(42deg);
+  }
+
+  .assurance-item strong {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.95rem;
+    color: var(--color-primary);
+    line-height: 1.25;
+  }
+
+  .assurance-item span {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.8rem;
+    color: var(--color-text-muted);
+    line-height: 1.35;
+  }
+
   /* ================================================================
    * §2 TRUST SECTION
    * ================================================================ */
@@ -557,6 +855,7 @@ const occasions = [
     border: 1px solid var(--color-divider-solid);
     box-shadow: var(--shadow-card);
     transition: box-shadow 0.2s;
+    min-width: 0;
   }
 
   .trust-card:hover {
@@ -593,6 +892,7 @@ const occasions = [
     font-size: 0.9rem;
     color: var(--color-text-secondary);
     line-height: 1.5;
+    overflow-wrap: anywhere;
   }
 
   /* ================================================================
@@ -602,6 +902,61 @@ const occasions = [
     text-align: center;
   }
 
+  .catalog-toolbar {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s4);
+    align-items: center;
+    margin-bottom: var(--s6);
+    text-align: left;
+  }
+
+  .catalog-count {
+    display: inline-flex;
+    align-items: baseline;
+    gap: var(--s2);
+    color: var(--color-text-secondary);
+    font-family: var(--font-deva-body);
+  }
+
+  .catalog-count strong {
+    font-family: var(--font-mono);
+    font-size: 1.4rem;
+    color: var(--color-primary);
+  }
+
+  .catalog-count span {
+    font-size: 0.92rem;
+  }
+
+  .catalog-chips {
+    display: flex;
+    gap: var(--s2);
+    overflow-x: auto;
+    padding-bottom: var(--s1);
+    scrollbar-width: none;
+  }
+
+  .catalog-chips::-webkit-scrollbar {
+    display: none;
+  }
+
+  .catalog-chip {
+    flex: 0 0 auto;
+    min-height: 36px;
+    display: inline-flex;
+    align-items: center;
+    justify-content: center;
+    padding: var(--s2) var(--s4);
+    border: 1px solid var(--color-divider-solid);
+    border-radius: 999px;
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of 'apps/marketing_site/src/pages/index.astro', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content $env:TEMP'"\\index.diff -TotalCount 1000 | Select-Object -Skip 500 -First 500" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2098ms:
+    background: var(--color-surface);
+    color: var(--color-text-secondary);
+    font-family: var(--font-en-body);
+    font-size: 0.9rem;
+    box-shadow: 0 1px 4px rgba(74, 35, 8, 0.06);
+  }
+
   .catalog-grid {
     display: grid;
     grid-template-columns: 1fr;
@@ -619,6 +974,7 @@ const occasions = [
     transition: box-shadow 0.25s, transform 0.25s;
     display: flex;
     flex-direction: column;
+    min-width: 0;
   }
 
   .sku-card:hover {
@@ -631,6 +987,21 @@ const occasions = [
     overflow: hidden;
   }
 
+  .sku-badge {
+    position: absolute;
+    z-index: 1;
+    left: var(--s3);
+    top: var(--s3);
+    padding: 4px 10px;
+    border-radius: 999px;
+    background: rgba(31, 22, 17, 0.78);
+    color: #fff;
+    font-family: var(--font-en-body);
+    font-size: 0.78rem;
+    line-height: 1;
+    backdrop-filter: blur(4px);
+  }
+
   .sku-photo {
     width: 100%;
     aspect-ratio: 4/3;
@@ -665,6 +1036,7 @@ const occasions = [
     flex: 1;
     display: flex;
     flex-direction: column;
+    min-width: 0;
   }
 
   .sku-name {
@@ -673,6 +1045,7 @@ const occasions = [
     font-weight: 700;
     color: var(--color-text-primary);
     margin-bottom: var(--s1);
+    overflow-wrap: anywhere;
   }
 
   .sku-name-en {
@@ -680,19 +1053,55 @@ const occasions = [
     font-size: 0.85rem;
     color: var(--color-text-muted);
     margin-bottom: var(--s2);
+    overflow-wrap: anywhere;
   }
 
   .sku-price {
     font-family: var(--font-mono);
-    font-size: 1.15rem;
+    font-size: 1.25rem;
     font-weight: 600;
     color: var(--color-accent);
+    margin-bottom: 0;
+  }
+
+  .sku-price-row {
+    display: flex;
+    align-items: baseline;
+    justify-content: space-between;
+    gap: var(--s2);
     margin-bottom: var(--s3);
   }
 
+  .sku-price-label {
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    color: var(--color-text-muted);
+  }
+
+  .sku-meta {
+    display: flex;
+    flex-wrap: wrap;
+    gap: var(--s2);
+    margin-bottom: var(--s4);
+  }
+
+  .sku-meta span {
+    display: inline-flex;
+    align-items: center;
+    min-height: 26px;
+    padding: 2px 8px;
+    border-radius: 6px;
+    background: rgba(184, 134, 11, 0.10);
+    color: var(--color-text-secondary);
+    font-family: var(--font-deva-body);
+    font-size: 0.76rem;
+    line-height: 1.2;
+  }
+
   .sku-cta {
     margin-top: auto;
     width: 100%;
+    align-self: stretch;
     font-size: 0.9rem;
     min-height: 44px;
     border-radius: 8px;
@@ -939,21 +1348,71 @@ const occasions = [
   @media (min-width: 768px) {
     .hero {
       padding: var(--s16) var(--s8) var(--s12);
+      text-align: left;
+    }
+
+    .hero-inner {
+      grid-template-columns: minmax(0, 0.95fr) minmax(320px, 0.72fr);
+      gap: var(--s12);
+    }
+
+    .hero-copy {
+      margin: 0;
     }
 
     .hero-name {
       font-size: 3.25rem;
     }
 
+    .hero-badges {
+      justify-content: flex-start;
+    }
+
+    .hero-proof-grid {
+      grid-template-columns: repeat(4, minmax(0, 1fr));
+    }
+
     .hero-ctas {
       flex-direction: row;
-      justify-content: center;
+      justify-content: flex-start;
+    }
+
+    .hero-showcase {
+      max-width: 420px;
+      margin: 0;
+    }
+
+    .hero-showcase-card {
+      grid-template-columns: 1fr;
+    }
+
+    .hero-showcase-image,
+    .hero-showcase-placeholder {
+      height: 310px;
+      min-height: 310px;
+    }
+
+    .hero-showcase-note {
+      text-align: left;
+    }
+
+    .assurance-inner {
+      grid-template-columns: repeat(4, minmax(0, 1fr));
     }
 
     .trust-grid {
       grid-template-columns: repeat(3, 1fr);
     }
 
+    .catalog-toolbar {
+      grid-template-columns: auto minmax(0, 1fr);
+      text-align: left;
+    }
+
+    .catalog-chips {
+      justify-content: flex-end;
+    }
+
     .catalog-grid {
       grid-template-columns: repeat(2, 1fr);
     }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/src/lib/fetch_shop_content.ts -Raw; git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/marketing_site/src/lib/fetch_shop_content.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1617ms:
// =============================================================================
// fetch_shop_content.ts â€” Build-time Firestore content fetch (M5.3 + M5.5).
//
// Per ADR-011 + SAD Â§10 Q4: this runs during `astro build`, NOT in the
// browser. Output is baked into static HTML. Zero runtime Firestore reads.
//
// Security: uses Firebase admin SDK with a READ-ONLY service account scoped to:
//   - shops/{shopId}/theme/current
//   - shops/{shopId}/voice_notes/{greetingVoiceNoteId}
//   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
//
// Credential: FIREBASE_MARKETING_READONLY_SA_JSON env var (GitHub Actions
// secret). Local dev falls back to hardcoded flagship shop data â€” no
// credentials needed for `astro dev`.
//
// Adapted from: _bmad-output/planning-artifacts/frontend-design-bundle/
//               marketing-site/fetch_shop_content.ts
// =============================================================================

// â”€â”€â”€ Types matching ShopThemeTokens schema â”€â”€â”€

export interface ShopContent {
  shopId: string;
  brandName: string;
  brandNameEnglish: string;
  ownerName: string;
  taglineDevanagari: string;
  taglineEnglish: string;
  city: string;
  marketArea: string;
  establishedYear: number;
  whatsappNumberE164: string;
  upiVpa: string;
  gstNumber: string | null;
  shopkeeperFaceUrl: string;
  greetingVoiceNoteUrl: string;
  curatedPreview: SkuPreview[];
  primaryColor: string;
  accentColor: string;
}

export interface SkuPreview {
  skuId: string;
  nameDevanagari: string;
  nameEnglish: string;
  priceInr: number;
  thumbnailUrl: string;
}

// â”€â”€â”€ Hardcoded fallback for local dev (no Firebase creds) â”€â”€â”€

const FALLBACK_SHOP: ShopContent = {
  shopId: 'sunil-trading-company',
  brandName: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
  brandNameEnglish: 'Sunil Trading Company',
  ownerName: 'à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾',
  taglineDevanagari: 'à¤¹à¥ˆà¤°à¤¿à¤‚à¤—à¤Ÿà¤¨à¤—à¤‚à¤œ, à¤…à¤¯à¥‹à¤§à¥à¤¯à¤¾ à¤•à¥€ à¤­à¤°à¥‹à¤¸à¥‡à¤®à¤‚à¤¦ à¤…à¤²à¤®à¤¾à¤°à¥€ à¤¦à¥à¤•à¤¾à¤¨',
  taglineEnglish: 'The trusted almirah shop in Harringtonganj, Ayodhya',
  city: 'à¤…à¤¯à¥‹à¤§à¥à¤¯à¤¾',
  marketArea: 'à¤¹à¥ˆà¤°à¤¿à¤‚à¤—à¤Ÿà¤¨à¤—à¤‚à¤œ à¤¬à¤¾à¤œà¤¼à¤¾à¤°',
  establishedYear: 2003,
  whatsappNumberE164: '+919876543210',
  upiVpa: 'sunil@oksbi',
  gstNumber: 'GST: 09AXXXX1234X1ZX',
  shopkeeperFaceUrl: '',
  greetingVoiceNoteUrl: '',
  curatedPreview: [
    {
      skuId: 'godrej-slimline-2door-locker',
      nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤²à¤¿à¤®à¤²à¤¾à¤‡à¤¨ 2 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤²à¥‰à¤•à¤° à¤µà¤¾à¤²à¥€',
      nameEnglish: 'Godrej Slimline 2-Door with Locker',
      priceInr: 24190,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
    },
    {
      skuId: 'godrej-interio-aceline-6door',
      nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤à¤²à¤¾à¤‡à¤¨ 6 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤ªà¥à¤°à¥€à¤®à¤¿à¤¯à¤®',
      nameEnglish: 'Godrej Interio Aceline 6-Door Premium',
      priceInr: 35999,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/o/1/l/no-carbon-steel-900-66-slim00242f-brown-godrej-interio-1950-original-imahfw7gjsxmeahw.jpeg',
    },
    {
      skuId: 'godrej-slimline-3door-mirror',
      nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ 3 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤†à¤ˆà¤¨à¤¾ à¤µà¤¾à¤²à¥€ à¤…à¤²à¤®à¤¾à¤°à¥€',
      nameEnglish: 'Godrej Interio Slimline 3-Door with Mirror',
      priceInr: 29990,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/x/6/o/no-carbon-steel-900-78-30161803sd00983-red-godrej-interio-1985-original-imahfw7edzpcvyzh.jpeg',
    },
    {
      skuId: 'godrej-storease-2door-compact',
      nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤Ÿà¥‹à¤°à¤ˆà¤œà¤¼ 2 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤•à¥‰à¤®à¥à¤ªà¥ˆà¤•à¥à¤Ÿ',
      nameEnglish: 'Godrej StorEase 2-Door Compact',
      priceInr: 12790,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
    },
    {
      skuId: 'budget-single-door-steel',
      nameDevanagari: 'à¤¬à¤œà¤Ÿ à¤¸à¤¿à¤‚à¤—à¤² à¤¦à¤°à¤µà¤¾à¤œà¤¼à¤¾ à¤¸à¥à¤Ÿà¥€à¤² à¤…à¤²à¤®à¤¾à¤°à¥€',
      nameEnglish: 'Budget Single-Door Steel Almirah',
      priceInr: 5841,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/y/k/5/no-carbon-steel-914-25-48-30161803sd01749-grey-godrej-interio-original-imahk7f7pgytksbr.jpeg',
    },
    {
      skuId: 'godrej-heavy-duty-locker',
      nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¹à¥ˆà¤µà¥€ à¤¡à¥à¤¯à¥‚à¤Ÿà¥€ à¤²à¥‰à¤•à¤° à¤…à¤²à¤®à¤¾à¤°à¥€',
      nameEnglish: 'Godrej Storofix Heavy Duty Locker',
      priceInr: 10990,
      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/d/0/m/no-carbon-steel-90-71-3-slim00782-green-godrej-interio-195-body-original-imahk7f7qatd2ejf.jpeg',
    },
  ],
  primaryColor: '#1B3A4B',
  accentColor: '#B8860B',
};

// â”€â”€â”€ Main fetch function â”€â”€â”€

/**
 * Fetches shop content from Firestore at build time. Falls back to hardcoded
 * data when credentials are unavailable (local dev, CI without secrets).
 *
 * M5.3 ACs:
 *   #1: Top 6 SKUs from most recent curated shortlist baked at build time
 *   #2: Each preview shows Golden Hour photo, Devanagari name, price
 *   #4: "à¤ªà¥‚à¤°à¤¾ à¤•à¥ˆà¤Ÿà¤²à¥‰à¤— à¤¦à¥‡à¤–à¤¿à¤" CTA links into customer app
 */
export async function fetchShopContent(
  shopId: string,
): Promise<ShopContent> {
  const saJson = import.meta.env.FIREBASE_MARKETING_READONLY_SA_JSON
    ?? process.env.FIREBASE_MARKETING_READONLY_SA_JSON
    ?? '';

  if (!saJson) {
    console.warn(
      '[fetch_shop_content] No FIREBASE_MARKETING_READONLY_SA_JSON â€” using fallback data.',
    );
    return { ...FALLBACK_SHOP, shopId };
  }

  // Dynamic import to avoid bundling firebase-admin in the static output.
  // Astro tree-shakes server-only imports from the client bundle.
  const { initializeApp, cert, getApps } = await import('firebase-admin/app');
  const { getFirestore } = await import('firebase-admin/firestore');
  const { getStorage } = await import('firebase-admin/storage');

  // Initialize admin SDK once
  const serviceAccount = JSON.parse(saJson);
  const app =
    getApps().length > 0
      ? getApps()[0]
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
            thumbnailUrl: sku.fallbackPhotoUrls?.[0] ?? '',
          });
        }
      }
    }
  } catch (e) {
    console.warn(
      `[fetch_shop_content] Shortlist fetch failed for ${shopId}:`,
      e,
    );
  }

  // M5.3 Edge #1: No curated shortlist â†’ empty array (template shows "à¤œà¤²à¥à¤¦ à¤¹à¥€")

  return {
    shopId: theme.shopId ?? shopId,
    brandName: theme.brandName ?? FALLBACK_SHOP.brandName,
    brandNameEnglish: theme.brandNameEnglish ?? FALLBACK_SHOP.brandNameEnglish,
    ownerName: theme.ownerName ?? FALLBACK_SHOP.ownerName,
    taglineDevanagari:
      theme.taglineDevanagari ?? FALLBACK_SHOP.taglineDevanagari,
    taglineEnglish: theme.taglineEnglish ?? FALLBACK_SHOP.taglineEnglish,
    city: theme.city ?? FALLBACK_SHOP.city,
    marketArea: theme.marketArea ?? FALLBACK_SHOP.marketArea,
    establishedYear: theme.establishedYear ?? FALLBACK_SHOP.establishedYear,
    whatsappNumberE164:
      theme.whatsappNumberE164 ?? FALLBACK_SHOP.whatsappNumberE164,
    upiVpa: theme.upiVpa ?? FALLBACK_SHOP.upiVpa,
    gstNumber: theme.gstNumber ?? null,
    shopkeeperFaceUrl: theme.shopkeeperFaceUrl ?? '',
    greetingVoiceNoteUrl,
    curatedPreview,
    primaryColor: theme.primaryColorHex ?? FALLBACK_SHOP.primaryColor,
    accentColor: theme.accentColorHex ?? FALLBACK_SHOP.accentColor,
  };
}

diff --git a/apps/marketing_site/src/lib/fetch_shop_content.ts b/apps/marketing_site/src/lib/fetch_shop_content.ts
index b173786..baa69db 100644
--- a/apps/marketing_site/src/lib/fetch_shop_content.ts
+++ b/apps/marketing_site/src/lib/fetch_shop_content.ts
@@ -66,46 +66,46 @@ const FALLBACK_SHOP: ShopContent = {
   greetingVoiceNoteUrl: '',
   curatedPreview: [
     {
-      skuId: 'placeholder-godrej-2d',
-      nameDevanagari: 'गोदरेज स्टील अलमारी (2 दरवाज़ा)',
-      nameEnglish: 'Godrej Steel Almirah — 2 Door',
-      priceInr: 14500,
-      thumbnailUrl: '',
+      skuId: 'godrej-slimline-2door-locker',
+      nameDevanagari: 'गोदरेज स्लिमलाइन 2 दरवाज़े लॉकर वाली',
+      nameEnglish: 'Godrej Slimline 2-Door with Locker',
+      priceInr: 24190,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
     },
     {
-      skuId: 'placeholder-godrej-4d',
-      nameDevanagari: 'गोदरेज स्टील अलमारी (4 दरवाज़ा)',
-      nameEnglish: 'Godrej Steel Almirah — 4 Door',
-      priceInr: 28000,
-      thumbnailUrl: '',
+      skuId: 'godrej-interio-aceline-6door',
+      nameDevanagari: 'गोदरेज एलाइन 6 दरवाज़े प्रीमियम',
+      nameEnglish: 'Godrej Interio Aceline 6-Door Premium',
+      priceInr: 35999,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/o/1/l/no-carbon-steel-900-66-slim00242f-brown-godrej-interio-1950-original-imahfw7gjsxmeahw.jpeg',
     },
     {
-      skuId: 'placeholder-triveni',
-      nameDevanagari: 'त्रिवेणी लोहे की अलमारी',
-      nameEnglish: 'Triveni Iron Almirah',
-      priceInr: 11000,
-      thumbnailUrl: '',
+      skuId: 'godrej-slimline-3door-mirror',
+      nameDevanagari: 'गोदरेज 3 दरवाज़े आईना वाली अलमारी',
+      nameEnglish: 'Godrej Interio Slimline 3-Door with Mirror',
+      priceInr: 29990,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/x/6/o/no-carbon-steel-900-78-30161803sd00983-red-godrej-interio-1985-original-imahfw7edzpcvyzh.jpeg',
     },
     {
-      skuId: 'placeholder-local-single',
-      nameDevanagari: 'लोकल लोहे की अलमारी (सिंगल)',
-      nameEnglish: 'Local Iron Almirah — Single',
-      priceInr: 6500,
-      thumbnailUrl: '',
+      skuId: 'godrej-storease-2door-compact',
+      nameDevanagari: 'गोदरेज स्टोरईज़ 2 दरवाज़े कॉम्पैक्ट',
+      nameEnglish: 'Godrej StorEase 2-Door Compact',
+      priceInr: 12790,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
     },
     {
-      skuId: 'placeholder-local-double',
-      nameDevanagari: 'लोकल लोहे की अलमारी (डबल)',
-      nameEnglish: 'Local Iron Almirah — Double',
-      priceInr: 12000,
-      thumbnailUrl: '',
+      skuId: 'budget-single-door-steel',
+      nameDevanagari: 'बजट सिंगल दरवाज़ा स्टील अलमारी',
+      nameEnglish: 'Budget Single-Door Steel Almirah',
+      priceInr: 5841,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/y/k/5/no-carbon-steel-914-25-48-30161803sd01749-grey-godrej-interio-original-imahk7f7pgytksbr.jpeg',
     },
     {
-      skuId: 'placeholder-dressing',
-      nameDevanagari: 'लोहे की ड्रेसिंग टेबल',
-      nameEnglish: 'Iron Dressing Table',
-      priceInr: 5500,
-      thumbnailUrl: '',
+      skuId: 'godrej-heavy-duty-locker',
+      nameDevanagari: 'गोदरेज हैवी ड्यूटी लॉकर अलमारी',
+      nameEnglish: 'Godrej Storofix Heavy Duty Locker',
+      priceInr: 10990,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/d/0/m/no-carbon-steel-90-71-3-slim00782-green-godrej-interio-195-body-original-imahk7f7qatd2ejf.jpeg',
     },
   ],
   primaryColor: '#1B3A4B',
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of 'apps/marketing_site/src/lib/fetch_shop_content.ts', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff f016764d054ce2c8a700c5bd0e3507361cf030c9 -- apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1219ms:
diff --git a/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart b/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
index 2f8749d..f7b5033 100644
--- a/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
+++ b/apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart
@@ -88,6 +88,7 @@ class AnalyticsDashboardScreen extends ConsumerWidget {
           strings.opsDashboardTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
index cb99195..5d0b4af 100644
--- a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
+++ b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
@@ -65,8 +65,8 @@ final _openUdhaarCountProvider = StreamProvider<int>((ref) {
   return FirebaseFirestore.instance
       .collection('shops')
       .doc(shopId)
-      .collection('udhaar')
-      .where('status', isEqualTo: 'unpaid')
+      .collection('udhaarLedger')
+      .where('runningBalance', isGreaterThan: 0)
       .snapshots()
       .map((snap) => snap.docs.length);
 });
@@ -91,6 +91,7 @@ class HomeDashboard extends ConsumerWidget {
           strings.opsDashboardTitle,
           style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
         actions: [
diff --git a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
index cdac959..01e914f 100644
--- a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
@@ -117,6 +117,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart b/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
index 004a326..dceb925 100644
--- a/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart
@@ -59,6 +59,7 @@ class _GoldenHourCaptureScreenState
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart b/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
index ae9ecef..b13c47e 100644
--- a/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
+++ b/apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart
@@ -63,6 +63,7 @@ class _ActiveProjectsScreenState extends ConsumerState<ActiveProjectsScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
diff --git a/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart b/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
index b8c27d6..71bd157 100644
--- a/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
+++ b/apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart
@@ -88,6 +88,7 @@ class _UdhaarListScreenState extends ConsumerState<UdhaarListScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
         actions: [
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"udhaarLedger|collection\\('udhaar'\\)|collection\\(\\\"udhaar\\\"|runningBalance|status.*unpaid\" -n apps packages firestore.rules functions docs | Select-Object -First 300" in C:\Alok\Business Projects\Almira-Project
2026-05-08T21:39:43.502436Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.8 seconds
Output:
rg: regex parse error:
    (?:udhaarLedger|collection\('udhaar'\)|collection\(\)
    ^
error: unclosed group

 exited 1 in 826ms:
rg: regex parse error:
    (?:udhaarLedger|collection\('udhaar'\)|collection\(\)
    ^
error: unclosed group

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"udhaarLedger|runningBalance|collection\\('udhaar'|status.*unpaid\" -n apps packages firestore.rules functions docs | Select-Object -First 300" in C:\Alok\Business Projects\Almira-Project
2026-05-08T21:39:47.185213Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.9 seconds
Total output lines: 300
Output:
firestore.rules:338:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
firestore.rules:341:      match /udhaarLedger/{ledgerId} {
firestore.rules:381:        // Uses shopIdMatches() helper for consistency with udhaarLedger
firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
firestore.rules:716:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\architecture-source-of-truth.md:103:5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\architecture-source-of-truth.md:451:  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\architecture-source-of-truth.md:533:        int runningBalance
docs\architecture-source-of-truth.md:637:| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\architecture-source-of-truth.md:638:| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\architecture-source-of-truth.md:939:    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\architecture-source-of-truth.md:943:    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\architecture-source-of-truth.md:1137:1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\threat-model.md:204:| **T** | Operator under-records `amountReceivedByShop` to embezzle | Triple Zero predicate forces `amountReceivedByShop == totalAmount` on close; udhaar split paths require explicit `udhaarLedger` row whose closed-amount + paid-amount must reconcile | Internal-fraud detection beyond rule predicates is out-of-scope; pilot scale = founder-visible |
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-20260428-1937-pass.md:378:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1937-pass.md:726:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1937-pass.md:808:+        int runningBalance
docs\reviews\codex-20260428-1937-pass.md:912:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1937-pass.md:913:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1937-pass.md:1214:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1937-pass.md:1218:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1937-pass.md:1412:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1937-pass.md:2090:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1937-pass.md:2109:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1937-pass.md:3150:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:4169:-  'udhaarLedger',
docs\reviews\codex-20260428-1937-pass.md:4174:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1937-pass.md:4221:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1937-pass.md:4631:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:5816:-  'udhaarLedger',
docs\reviews\codex-20260428-1937-pass.md:5821:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1937-pass.md:5868:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1937-pass.md:6200:    .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:6366:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1937-pass.md:7187:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-20260428-1937-pass.md:7190:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-1937-pass.md:7230:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-1937-pass.md:8552:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1937-pass.md:8560:packages/lib_core/lib/src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1937-pass.md:8619:          .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:8642:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1937-pass.md:8648:    required int runningBalance,
docs\reviews\codex-20260428-1937-pass.md:8672:        'runningBalance': runningBalance,
docs\reviews\codex-20260428-1937-pass.md:8682:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-20260428-1937-pass.md:8691:  /// Record a partial payment. Decrements `runningBalance` atomically.
docs\reviews\codex-20260428-1937-pass.md:8711:      final currentBalance = (data['runningBalance'] as num?)?.toInt() ?? 0;
docs\reviews\codex-20260428-1937-pass.md:8730:        'runningBalance': newBalance,
docs\reviews\codex-20260428-1937-pass.md:9657:tools/src\cross_tenant_integrity.test.ts:205:        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:78:- `decision_circles`, `udhaarLedger`, chat threads — untouched.
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:993:The guard rejects two attack vectors on the generic patch: (a) state transitions to `paid`/`closed` (must go through typed mark-paid / close), and (b) any direct write of money-settlement fields — `amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod` — outside the typed methods. Settlement fields are only legitimately written atomically with the typed paid/close transactions; allowing the generic patch to set them silently re-opens audit-trail gaps. The generic patch retains: state transitions to `delivering`, customer-info fields (`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), the `lineItems`/`totalAmount` revert paths, and `committedAt`/`deliveredAt` timestamps used outside the typed methods, plus the Phase 2 `lastMessagePreview`/`lastMessageAt` transitional write (which goes through `applyOperatorPatch`-equivalent set, not through this method directly).
docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1000:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-20260428-1933-clean.md:373:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1933-clean.md:721:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1933-clean.md:803:+        int runningBalance
docs\reviews\codex-20260428-1933-clean.md:907:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1933-clean.md:908:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1933-clean.md:1209:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1933-clean.md:1213:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1933-clean.md:1407:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1933-clean.md:2085:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1933-clean.md:2104:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1933-clean.md:3145:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1933-clean.md:4153:-  'udhaarLedger',
docs\reviews\codex-20260428-1933-clean.md:4158:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1933-clean.md:4205:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1933-clean.md:4969:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1933-clean.md:6384:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1933-clean.md:6406:packages\lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1933-clean.md:6417:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1933-clean.md:6439:packages\lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1933-clean.md:6506:_bmad-output/planning-artifacts\session-handoff-phase-2-ready.md:277:- Canonical Firestore collections: **camelCase** (`chatThreads`, `featureFlags`, `udhaarLedger`, `customerMemory`, etc.)
docs\reviews\codex-20260428-1933-clean.md:7629:115-    .collection('udhaarLedger');
docs\reviews\codex-20260428-1933-clean.md:7640:272-            .collection('udhaarLedger')
docs\runbook\shop_deactivation_full_lifecycle.md:86:- Customer FCM tokens land on `udhaarLedger` docs (`customerFcmToken` field) — only customers with open udhaar receive the first notification
docs\reviews\codex-20260428-1919-final.md:369:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1919-final.md:717:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1919-final.md:799:+        int runningBalance
docs\reviews\codex-20260428-1919-final.md:903:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1919-final.md:904:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1919-final.md:1205:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1919-final.md:1209:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1919-final.md:1403:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1919-final.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1919-final.md:2100:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1919-final.md:3141:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:4121:-  'udhaarLedger',
docs\reviews\codex-20260428-1919-final.md:4126:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1919-final.md:4173:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1919-final.md:5182:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-20260428-1919-final.md:5185:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-1919-final.md:5225:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-1919-final.md:5664:    .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:5821:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1919-final.md:6962:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1919-final.md:7385:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1919-final.md:7406:packages/lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1919-final.md:7449:          .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:7472:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1919-final.md:7478:    required int runningBalance,
docs\reviews\codex-20260428-1919-final.md:7502:        'runningBalance': runningBalance,
docs\reviews\codex-20260428-1919-final.md:7512:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-20260428-1919-final.md:7521:  /// Record a partial payment. Decrements `runningBalance` atomically.
docs\reviews\codex-20260428-1919-final.md:7541:      final currentBalance = (data['runningBalance'] as num?)?.toInt() ?? 0;
docs\reviews\codex-20260428-1919-final.md:7560:        'runningBalance': newBalance,
docs\reviews\codex-20260428-1919-final.md:7710:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:7913:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1919-final.md:7998:packages/lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
functions\test\multi_tenant_audit.test.ts:176:  subcollectionViolations.set(`${shopId}::udhaarLedger`, docs);
functions\test\multi_tenant_audit.test.ts:231:        subcollection: 'udhaarLedger',
docs\reviews\codex-20260428-1857-rerun.md:369:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1857-rerun.md:717:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1857-rerun.md:799:+        int runningBalance
docs\reviews\codex-20260428-1857-rerun.md:903:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1857-rerun.md:904:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1857-rerun.md:1205:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1857-rerun.md:1209:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1857-rerun.md:1403:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1857-rerun.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1857-rerun.md:2100:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1857-rerun.md:3140:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:4095:-  'udhaarLedger',
docs\reviews\codex-20260428-1857-rerun.md:4100:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1857-rerun.md:4147:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1857-rerun.md:5061:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:7012:    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:7166:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:7366…1168 tokens truncated…udhaarLedger')
docs\reviews\codex-20260428-1806.md:3783:-  'udhaarLedger',
docs\reviews\codex-20260428-1806.md:3788:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1806.md:3835:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1806.md:4924:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1806.md:5694:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-20260428-1806.md:5697:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-1806.md:5737:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-1806.md:7539:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-1806.md:7884:tools\src\cross_tenant_integrity.test.ts:216:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
functions\test\breach_notifier.test.ts:104:  subcollection: 'udhaarLedger',
docs\reviews\codex-phase-5a-r4.md:1191:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-phase-5a-r4.md:1194:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-phase-5a-r4.md:1234:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-phase-5a-r4.md:1457:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-5a-r4.md:2143:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:415:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
docs\reviews\codex-phase-5a-r4.md:2155:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
docs\reviews\codex-phase-5a-r4.md:2158:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:558:    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
docs\reviews\codex-phase-5a-r4.md:3533:        .collection('udhaarLedger')
docs\reviews\codex-phase-5a-r4.md:3539:          runningBalance: 10000,
functions\src\shop_deactivation_sweep.ts:115:    .collection('udhaarLedger')
functions\src\shop_deactivation_sweep.ts:287:            .collection('udhaarLedger')
functions\src\send_udhaar_reminder.ts:4:// Scheduled daily at 09:00 IST. Scans all shops' udhaarLedger subcollections
functions\src\send_udhaar_reminder.ts:64:    // Process each shop's udhaarLedger subcollection.
functions\src\send_udhaar_reminder.ts:73:          .collection('udhaarLedger')
docs\reviews\codex-phase-5a-r3.md:1324:  firestore.rules:301:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
docs\reviews\codex-phase-5a-r3.md:1327:  firestore.rules:304:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-phase-5a-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 77383)
docs\reviews\codex-phase-5a-r2.md:910:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-phase-5a-r2.md:913:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-phase-5a-r2.md:953:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-phase-5a-r2.md:1177:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-5a-r2.md:1998:        .collection('udhaarLedger')
docs\reviews\codex-phase-5a-r2.md:2004:          runningBalance: 10000,
functions\src\multi_tenant_audit.ts:39:  'udhaarLedger',
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:11:// Edge #1: 50+ ledgers → paginated, sorted by runningBalance desc
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:33:      .where('udhaarLedgerId', isEqualTo: ledger.ledgerId)
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:44:/// Provider for all udhaar ledgers in the shop, sorted by runningBalance desc.
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:45:final udhaarLedgersProvider =
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:53:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:54:      .orderBy('runningBalance', descending: true)
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:79:    final ledgersAsync = ref.watch(udhaarLedgersProvider);
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:144:              ref.invalidate(udhaarLedgersProvider);
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:237:                  '₹${formatInr(ledger.runningBalance)}',
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:22:final _udhaarLedgerRepoProvider = Provider<UdhaarLedgerRepo>((ref) {
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:32:  final repo = ref.read(_udhaarLedgerRepoProvider);
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:149:      (sum, l) => sum + l.runningBalance,
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:254:                '₹${formatInr(ledger.runningBalance)}',
packages\lib_core\test\locale\strings_test.dart:232:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:34:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:128:                  '₹${formatInr(ledger.runningBalance)}',
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:159:                      strings.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:378:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-2016-p0final4.md:726:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-2016-p0final4.md:808:+        int runningBalance
docs\reviews\codex-20260428-2016-p0final4.md:912:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-2016-p0final4.md:913:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-2016-p0final4.md:1214:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-2016-p0final4.md:1218:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-2016-p0final4.md:1412:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-2016-p0final4.md:2090:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-2016-p0final4.md:2109:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-2016-p0final4.md:3339:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:4418:-  'udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:4423:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-2016-p0final4.md:4470:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-2016-p0final4.md:5472:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:6354:-  'udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:6359:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-2016-p0final4.md:6406:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-2016-p0final4.md:8676:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "customerFcmToken|fcmToken|udhaarLedger|closedAt|shopDeactivationSweep|shopLifecycle|dpdpRetentionUntil" functions src packages apps firestore.rules tools .' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-2016-p0final4.md:8684:firestore.rules:284:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
docs\reviews\codex-20260428-2016-p0final4.md:8686:firestore.rules:287:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-2016-p0final4.md:8687:firestore.rules:327:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-2016-p0final4.md:8691:tools\src\cross_tenant_integrity.test.ts:84:        .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8693:tools\src\cross_tenant_integrity.test.ts:161:const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-2016-p0final4.md:8694:tools\src\cross_tenant_integrity.test.ts:205:        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-2016-p0final4.md:8695:tools\src\cross_tenant_integrity.test.ts:216:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
docs\reviews\codex-20260428-2016-p0final4.md:8696:tools\src\cross_tenant_integrity.test.ts:222:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8697:tools\src\cross_tenant_integrity.test.ts:288:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8698:tools\src\cross_tenant_integrity.test.ts:306:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8699:tools\src\cross_tenant_integrity.test.ts:339:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:8700:tools\src\cross_tenant_integrity.test.ts:348:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8701:tools\src\cross_tenant_integrity.test.ts:359:    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
docs\reviews\codex-20260428-2016-p0final4.md:8702:tools\src\cross_tenant_integrity.test.ts:366:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8705:tools\src\cross_tenant_integrity.test.ts:411:  // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`
docs\reviews\codex-20260428-2016-p0final4.md:8706:tools\src\cross_tenant_integrity.test.ts:444:              .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8707:tools\src\cross_tenant_integrity.test.ts:466:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8708:tools\src\cross_tenant_integrity.test.ts:484:      'customer cannot write to udhaarLedger at all (ADR-010 ' +
docs\reviews\codex-20260428-2016-p0final4.md:8709:tools\src\cross_tenant_integrity.test.ts:492:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8720:tools\src\seed_synthetic_shop_0.ts:260:  // 12. /shops/{shopId}/udhaarLedger/{ledgerId}  (accounting mirror, ADR-010)
docs\reviews\codex-20260428-2016-p0final4.md:8721:tools\src\seed_synthetic_shop_0.ts:265:  batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
docs\reviews\codex-20260428-2016-p0final4.md:8728:functions\src\shop_deactivation_sweep.ts:115:    .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8741:functions\src\shop_deactivation_sweep.ts:287:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8753:functions\src\send_udhaar_reminder.ts:4:// Scheduled daily at 09:00 IST. Scans all shops' udhaarLedger subcollections
docs\reviews\codex-20260428-2016-p0final4.md:8755:functions\src\send_udhaar_reminder.ts:64:    // Process each shop's udhaarLedger subcollection.
docs\reviews\codex-20260428-2016-p0final4.md:8756:functions\src\send_udhaar_reminder.ts:73:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8761:functions\src\multi_tenant_audit.ts:23:  'udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:8763:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs\reviews\codex-20260428-2016-p0final4.md:8764:.\CONTRIBUTING.md:49:- `UdhaarLedgerOperatorPatch` — operator writes only (customers have READ access but NEVER write per ADR-010). Fields: `runningBalance`, `acknowledgedAt`, `closedAt`, `reminderOptInByBhaiya`, `reminderCadenceDays`
docs\reviews\codex-20260428-2016-p0final4.md:8765:packages\lib_core\test\locale\strings_test.dart:231:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:8766:packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:39:          .collection('udhaarLedger');
docs\reviews\codex-20260428-2016-p0final4.md:8767:packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:62:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-2016-p0final4.md:8768:packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:102:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-20260428-2016-p0final4.md:8780:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:238:    // as a conservative estimate. TODO: read runningBalance from udhaarLedger
docs\reviews\codex-20260428-2016-p0final4.md:8781:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-2016-p0final4.md:8782:.\packages\lib_core\test\locale\strings_test.dart:231:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:8783:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-2016-p0final4.md:8784:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:33:      .where('udhaarLedgerId', isEqualTo: ledger.ledgerId)
docs\reviews\codex-20260428-2016-p0final4.md:8785:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:45:final udhaarLedgersProvider =
docs\reviews\codex-20260428-2016-p0final4.md:8786:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:53:      .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8787:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:79:    final ledgersAsync = ref.watch(udhaarLedgersProvider);
docs\reviews\codex-20260428-2016-p0final4.md:8788:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:141:              ref.invalidate(udhaarLedgersProvider);
docs\reviews\codex-20260428-2016-p0final4.md:8789:packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8790:packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8791:packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8792:packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8793:packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
docs\reviews\codex-20260428-2016-p0final4.md:8794:apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:34:      .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8796:apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:159:                      strings.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:8797:.\packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8798:.\packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8799:.\packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8800:.\packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8801:.\packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
docs\reviews\codex-20260428-2016-p0final4.md:8810:packages\lib_core\lib\src\models\udhaar_ledger.dart:2:// UdhaarLedger — Freezed model for /shops/{shopId}/udhaarLedger/{ledgerId}.
docs\reviews\codex-20260428-2016-p0final4.md:8812:packages\lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-2016-p0final4.md:8824:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:606:        if (project.udhaarLedgerId != null) ...[
docs\reviews\codex-20260428-2016-p0final4.md:8825:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:634:            project.udhaarLedgerId == null) ...[
docs\reviews\codex-20260428-2016-p0final4.md:8828:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1056:                    ledgerId: project.udhaarLedgerId!,
docs\reviews\codex-20260428-2016-p0final4.md:8830:packages\lib_core\lib\src\models\project_patch.dart:223:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8832:packages\lib_core\lib\src\models\project_patch.dart:250:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-20260428-2016-p0final4.md:8837:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2016-p0final4.md:8839:packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8840:packages\lib_core\lib\src\locale\strings_hi.dart:632:  String get udhaarLedgerClosed => 'उधार खाता बंद — बाकी शून्य';
docs\reviews\codex-20260428-2016-p0final4.md:8841:packages\lib_core\lib\src\locale\strings_en.dart:624:  String get udhaarLedgerClosed => 'Udhaar khaata closed — balance zero';
docs\reviews\codex-20260428-2016-p0final4.md:8845:packages\lib_core\lib\src\locale\strings_base.dart:696:  String get udhaarLedgerClosed;
docs\reviews\codex-20260428-2016-p0final4.md:8861:.\docs\reviews\codex-20260428-1937-pass.md:8552:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-2016-p0final4.md:8869:.\docs\reviews\codex-20260428-1937-pass.md:8560:packages/lib_core/lib/src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-2016-p0final4.md:8886:.\docs\reviews\codex-20260428-1937-pass.md:8619:          .collection('udhaarLedger');

 exited 1 in 929ms:
firestore.rules:338:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
firestore.rules:341:      match /udhaarLedger/{ledgerId} {
firestore.rules:381:        // Uses shopIdMatches() helper for consistency with udhaarLedger
firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
firestore.rules:716:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\architecture-source-of-truth.md:103:5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\architecture-source-of-truth.md:451:  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\architecture-source-of-truth.md:533:        int runningBalance
docs\architecture-source-of-truth.md:637:| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\architecture-source-of-truth.md:638:| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\architecture-source-of-truth.md:939:    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\architecture-source-of-truth.md:943:    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\architecture-source-of-truth.md:1137:1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\threat-model.md:20:| A3 | **Firestore per-shop data** — `/shops/{shopId}/{projects, customers, udhaarLedger, operators, chatThreads, inventory, curatedShortlists, voiceNotes, golden_hour_photos, decision_circles, …}` | Firebase Firestore (`asia-south1`) | PII + business records (DPDP "personal data" + transaction records) | Firestore native | Multi-tenant `firestore.rules` (executable schema); admin SDK in Cloud Functions |
docs\threat-model.md:204:| **T** | Operator under-records `amountReceivedByShop` to embezzle | Triple Zero predicate forces `amountReceivedByShop == totalAmount` on close; udhaar split paths require explicit `udhaarLedger` row whose closed-amount + paid-amount must reconcile | Internal-fraud detection beyond rule predicates is out-of-scope; pilot scale = founder-visible |
docs\prod-readiness-sessions\P4-docs-legal-threat-model.md:55:Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-20260428-1937-pass.md:378:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1937-pass.md:726:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1937-pass.md:808:+        int runningBalance
docs\reviews\codex-20260428-1937-pass.md:912:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1937-pass.md:913:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1937-pass.md:1214:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1937-pass.md:1218:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1937-pass.md:1412:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1937-pass.md:2090:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1937-pass.md:2109:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1937-pass.md:3150:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:4169:-  'udhaarLedger',
docs\reviews\codex-20260428-1937-pass.md:4174:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1937-pass.md:4221:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1937-pass.md:4631:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:5816:-  'udhaarLedger',
docs\reviews\codex-20260428-1937-pass.md:5821:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1937-pass.md:5868:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1937-pass.md:6200:    .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:6366:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1937-pass.md:7187:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-20260428-1937-pass.md:7190:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-1937-pass.md:7230:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-1937-pass.md:8552:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1937-pass.md:8560:packages/lib_core/lib/src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1937-pass.md:8619:          .collection('udhaarLedger');
docs\reviews\codex-20260428-1937-pass.md:8642:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1937-pass.md:8648:    required int runningBalance,
docs\reviews\codex-20260428-1937-pass.md:8672:        'runningBalance': runningBalance,
docs\reviews\codex-20260428-1937-pass.md:8682:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-20260428-1937-pass.md:8691:  /// Record a partial payment. Decrements `runningBalance` atomically.
docs\reviews\codex-20260428-1937-pass.md:8711:      final currentBalance = (data['runningBalance'] as num?)?.toInt() ?? 0;
docs\reviews\codex-20260428-1937-pass.md:8730:        'runningBalance': newBalance,
docs\reviews\codex-20260428-1937-pass.md:9657:tools/src\cross_tenant_integrity.test.ts:205:        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:78:- `decision_circles`, `udhaarLedger`, chat threads — untouched.
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:993:The guard rejects two attack vectors on the generic patch: (a) state transitions to `paid`/`closed` (must go through typed mark-paid / close), and (b) any direct write of money-settlement fields — `amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod` — outside the typed methods. Settlement fields are only legitimately written atomically with the typed paid/close transactions; allowing the generic patch to set them silently re-opens audit-trail gaps. The generic patch retains: state transitions to `delivering`, customer-info fields (`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), the `lineItems`/`totalAmount` revert paths, and `committedAt`/`deliveredAt` timestamps used outside the typed methods, plus the Phase 2 `lastMessagePreview`/`lastMessageAt` transitional write (which goes through `applyOperatorPatch`-equivalent set, not through this method directly).
docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1000:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-20260428-1933-clean.md:373:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1933-clean.md:721:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1933-clean.md:803:+        int runningBalance
docs\reviews\codex-20260428-1933-clean.md:907:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1933-clean.md:908:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1933-clean.md:1209:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1933-clean.md:1213:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1933-clean.md:1407:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1933-clean.md:2085:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1933-clean.md:2104:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1933-clean.md:3145:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1933-clean.md:4153:-  'udhaarLedger',
docs\reviews\codex-20260428-1933-clean.md:4158:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1933-clean.md:4205:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1933-clean.md:4969:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1933-clean.md:6384:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1933-clean.md:6406:packages\lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1933-clean.md:6417:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1933-clean.md:6439:packages\lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1933-clean.md:6506:_bmad-output/planning-artifacts\session-handoff-phase-2-ready.md:277:- Canonical Firestore collections: **camelCase** (`chatThreads`, `featureFlags`, `udhaarLedger`, `customerMemory`, etc.)
docs\reviews\codex-20260428-1933-clean.md:7629:115-    .collection('udhaarLedger');
docs\reviews\codex-20260428-1933-clean.md:7640:272-            .collection('udhaarLedger')
docs\runbook\shop_deactivation_full_lifecycle.md:86:- Customer FCM tokens land on `udhaarLedger` docs (`customerFcmToken` field) — only customers with open udhaar receive the first notification
docs\reviews\codex-20260428-1919-final.md:369:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1919-final.md:717:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1919-final.md:799:+        int runningBalance
docs\reviews\codex-20260428-1919-final.md:903:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1919-final.md:904:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1919-final.md:1205:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1919-final.md:1209:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1919-final.md:1403:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1919-final.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1919-final.md:2100:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1919-final.md:3141:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:4121:-  'udhaarLedger',
docs\reviews\codex-20260428-1919-final.md:4126:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1919-final.md:4173:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1919-final.md:5182:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-20260428-1919-final.md:5185:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-1919-final.md:5225:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-1919-final.md:5664:    .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:5821:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1919-final.md:6962:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1919-final.md:7385:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1919-final.md:7406:packages/lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-1919-final.md:7449:          .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:7472:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1919-final.md:7478:    required int runningBalance,
docs\reviews\codex-20260428-1919-final.md:7502:        'runningBalance': runningBalance,
docs\reviews\codex-20260428-1919-final.md:7512:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-20260428-1919-final.md:7521:  /// Record a partial payment. Decrements `runningBalance` atomically.
docs\reviews\codex-20260428-1919-final.md:7541:      final currentBalance = (data['runningBalance'] as num?)?.toInt() ?? 0;
docs\reviews\codex-20260428-1919-final.md:7560:        'runningBalance': newBalance,
docs\reviews\codex-20260428-1919-final.md:7710:+    .collection('udhaarLedger');
docs\reviews\codex-20260428-1919-final.md:7913:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-1919-final.md:7998:packages/lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
functions\test\multi_tenant_audit.test.ts:176:  subcollectionViolations.set(`${shopId}::udhaarLedger`, docs);
functions\test\multi_tenant_audit.test.ts:231:        subcollection: 'udhaarLedger',
docs\reviews\codex-20260428-1857-rerun.md:369:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1857-rerun.md:717:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1857-rerun.md:799:+        int runningBalance
docs\reviews\codex-20260428-1857-rerun.md:903:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1857-rerun.md:904:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1857-rerun.md:1205:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1857-rerun.md:1209:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1857-rerun.md:1403:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1857-rerun.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1857-rerun.md:2100:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1857-rerun.md:3140:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:4095:-  'udhaarLedger',
docs\reviews\codex-20260428-1857-rerun.md:4100:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1857-rerun.md:4147:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1857-rerun.md:5061:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:7012:    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:7166:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:7366:// Scheduled daily at 09:00 IST. Scans all shops' udhaarLedger subcollections
docs\reviews\codex-20260428-1857-rerun.md:7426:    // Process each shop's udhaarLedger subcollection.
docs\reviews\codex-20260428-1857-rerun.md:7435:          .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:8148:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:8845:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1857-rerun.md:8969:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1857-rerun.md:9033:    String? udhaarLedgerId,
docs\reviews\codex-20260428-1857-rerun.md:9169:_bmad-output/planning-artifacts/solution-architecture.md-893-  udhaarLedgerId: "ud_<ulid>" | null,
docs\reviews\codex-20260428-1857-rerun.md:9292:_bmad-output/planning-artifacts/solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-1857-rerun.md:9496:284-      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
docs\reviews\codex-20260428-1857-rerun.md:9884:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"collectCustomerFcmTokens|udhaarLedger\\)\" functions/src/shop_deactivation_sweep.ts" in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-1857-rerun.md:9891:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n -C 5 "collectCustomerFcmTokens|customerFcmToken|udhaarLedger" functions/src/shop_deactivation_sweep.ts' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-1857-rerun.md:9907:114:    .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:9923:268:            .collection('udhaarLedger')
docs\reviews\codex-20260428-1857-rerun.md:10135:  `collectCustomerFcmTokens()` reads every document in `udhaarLedger`, and Phase 1 calls it after only the open ledgers were frozen. If a shop has historical closed ledgers, those former customers will still receive the new "settle any open transactions soon" notification even though they have nothing outstanding. This bug only appears during `deactivating -> purgeScheduled`, but it will send false payment reminders to the wrong audience.
docs\reviews\codex-20260428-1857-rerun.md:10147:  `collectCustomerFcmTokens()` reads every document in `udhaarLedger`, and Phase 1 calls it after only the open ledgers were frozen. If a shop has historical closed ledgers, those former customers will still receive the new "settle any open transactions soon" notification even though they have nothing outstanding. This bug only appears during `deactivating -> purgeScheduled`, but it will send false payment reminders to the wrong audience.
docs\runbook\multi_tenant_breach_response.md:68:  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\runbook\multi_tenant_breach_response.md:87:collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1806.md:369:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-1806.md:717:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-1806.md:799:+        int runningBalance
docs\reviews\codex-20260428-1806.md:903:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-1806.md:904:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-1806.md:1205:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-1806.md:1209:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-1806.md:1403:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-1806.md:2081:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-1806.md:2100:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-1806.md:3072:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1806.md:3783:-  'udhaarLedger',
docs\reviews\codex-20260428-1806.md:3788:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-1806.md:3835:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-1806.md:4924:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-1806.md:5694:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-20260428-1806.md:5697:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-1806.md:5737:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-1806.md:7539:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-1806.md:7884:tools\src\cross_tenant_integrity.test.ts:216:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
functions\test\breach_notifier.test.ts:104:  subcollection: 'udhaarLedger',
docs\reviews\codex-phase-5a-r4.md:1191:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-phase-5a-r4.md:1194:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-phase-5a-r4.md:1234:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-phase-5a-r4.md:1457:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-5a-r4.md:2143:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:415:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
docs\reviews\codex-phase-5a-r4.md:2155:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
docs\reviews\codex-phase-5a-r4.md:2158:C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:558:    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
docs\reviews\codex-phase-5a-r4.md:3533:        .collection('udhaarLedger')
docs\reviews\codex-phase-5a-r4.md:3539:          runningBalance: 10000,
functions\src\shop_deactivation_sweep.ts:115:    .collection('udhaarLedger')
functions\src\shop_deactivation_sweep.ts:287:            .collection('udhaarLedger')
functions\src\send_udhaar_reminder.ts:4:// Scheduled daily at 09:00 IST. Scans all shops' udhaarLedger subcollections
functions\src\send_udhaar_reminder.ts:64:    // Process each shop's udhaarLedger subcollection.
functions\src\send_udhaar_reminder.ts:73:          .collection('udhaarLedger')
docs\reviews\codex-phase-5a-r3.md:1324:  firestore.rules:301:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
docs\reviews\codex-phase-5a-r3.md:1327:  firestore.rules:304:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-phase-5a-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 77383)
docs\reviews\codex-phase-5a-r2.md:910:      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
docs\reviews\codex-phase-5a-r2.md:913:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-phase-5a-r2.md:953:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-phase-5a-r2.md:1177:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-5a-r2.md:1998:        .collection('udhaarLedger')
docs\reviews\codex-phase-5a-r2.md:2004:          runningBalance: 10000,
functions\src\multi_tenant_audit.ts:39:  'udhaarLedger',
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:11:// Edge #1: 50+ ledgers → paginated, sorted by runningBalance desc
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:33:      .where('udhaarLedgerId', isEqualTo: ledger.ledgerId)
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:44:/// Provider for all udhaar ledgers in the shop, sorted by runningBalance desc.
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:45:final udhaarLedgersProvider =
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:53:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:54:      .orderBy('runningBalance', descending: true)
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:79:    final ledgersAsync = ref.watch(udhaarLedgersProvider);
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:144:              ref.invalidate(udhaarLedgersProvider);
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:237:                  '₹${formatInr(ledger.runningBalance)}',
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:22:final _udhaarLedgerRepoProvider = Provider<UdhaarLedgerRepo>((ref) {
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:32:  final repo = ref.read(_udhaarLedgerRepoProvider);
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:149:      (sum, l) => sum + l.runningBalance,
apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:254:                '₹${formatInr(ledger.runningBalance)}',
packages\lib_core\test\locale\strings_test.dart:232:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:34:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:128:                  '₹${formatInr(ledger.runningBalance)}',
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:159:                      strings.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:378:+5. **Udhaar khaata is an accounting mirror.** Allowed fields: `recordedAmount`, `acknowledgedAt`, `partialPaymentReferences[]`, `runningBalance`, `closedAt`, `notes`. Forbidden field names (will not exist anywhere): `interest`, `interestRate`, `overdueFee`, `dueDate`, `lendingTerms`, `borrowerObligation`, `defaultStatus`, `collectionAttempt` (ADR-010).
docs\reviews\codex-20260428-2016-p0final4.md:726:+  ├── udhaarLedger/{ledgerId}                    forbidden-vocab guarded
docs\reviews\codex-20260428-2016-p0final4.md:808:+        int runningBalance
docs\reviews\codex-20260428-2016-p0final4.md:912:+| 5 | `udhaarLedger` | `reminderOptInByBhaiya ASC, closedAt ASC` | `sendUdhaarReminder` query |
docs\reviews\codex-20260428-2016-p0final4.md:913:+| 6 | `udhaarLedger` | `closedAt ASC, runningBalance DESC` | "Open ledgers by balance" |
docs\reviews\codex-20260428-2016-p0final4.md:1214:+    Bhaiya->>SApp: Open udhaarLedger entry, toggle "याद दिलाऊँ?"
docs\reviews\codex-20260428-2016-p0final4.md:1218:+    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
docs\reviews\codex-20260428-2016-p0final4.md:1412:+1. **Firestore rule** — `hasForbiddenUdhaarFields()` rejects 8 English field names on `udhaarLedger` create + update (lines 112–123, 289–307).
docs\reviews\codex-20260428-2016-p0final4.md:2090:+  --collection-ids=projects,customers,udhaarLedger,chatThreads \
docs\reviews\codex-20260428-2016-p0final4.md:2109:+collection group: projects (or customers, udhaarLedger, etc.)
docs\reviews\codex-20260428-2016-p0final4.md:3339:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:4418:-  'udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:4423:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-2016-p0final4.md:4470:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-2016-p0final4.md:5472:+    .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:6354:-  'udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:6359:+const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-2016-p0final4.md:6406:+        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-2016-p0final4.md:8676:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "customerFcmToken|fcmToken|udhaarLedger|closedAt|shopDeactivationSweep|shopLifecycle|dpdpRetentionUntil" functions src packages apps firestore.rules tools .' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-2016-p0final4.md:8684:firestore.rules:284:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
docs\reviews\codex-20260428-2016-p0final4.md:8686:firestore.rules:287:      match /udhaarLedger/{ledgerId} {
docs\reviews\codex-20260428-2016-p0final4.md:8687:firestore.rules:327:        // Uses shopIdMatches() helper for consistency with udhaarLedger
docs\reviews\codex-20260428-2016-p0final4.md:8691:tools\src\cross_tenant_integrity.test.ts:84:        .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8693:tools\src\cross_tenant_integrity.test.ts:161:const PRIVATE_SUB_COLLECTIONS = ['udhaarLedger', 'feedback'];
docs\reviews\codex-20260428-2016-p0final4.md:8694:tools\src\cross_tenant_integrity.test.ts:205:        // sub-collections (customers/, customer_memory/, udhaarLedger/)
docs\reviews\codex-20260428-2016-p0final4.md:8695:tools\src\cross_tenant_integrity.test.ts:216:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
docs\reviews\codex-20260428-2016-p0final4.md:8696:tools\src\cross_tenant_integrity.test.ts:222:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8697:tools\src\cross_tenant_integrity.test.ts:288:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8698:tools\src\cross_tenant_integrity.test.ts:306:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8699:tools\src\cross_tenant_integrity.test.ts:339:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:8700:tools\src\cross_tenant_integrity.test.ts:348:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8701:tools\src\cross_tenant_integrity.test.ts:359:    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
docs\reviews\codex-20260428-2016-p0final4.md:8702:tools\src\cross_tenant_integrity.test.ts:366:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8705:tools\src\cross_tenant_integrity.test.ts:411:  // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`
docs\reviews\codex-20260428-2016-p0final4.md:8706:tools\src\cross_tenant_integrity.test.ts:444:              .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8707:tools\src\cross_tenant_integrity.test.ts:466:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8708:tools\src\cross_tenant_integrity.test.ts:484:      'customer cannot write to udhaarLedger at all (ADR-010 ' +
docs\reviews\codex-20260428-2016-p0final4.md:8709:tools\src\cross_tenant_integrity.test.ts:492:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8720:tools\src\seed_synthetic_shop_0.ts:260:  // 12. /shops/{shopId}/udhaarLedger/{ledgerId}  (accounting mirror, ADR-010)
docs\reviews\codex-20260428-2016-p0final4.md:8721:tools\src\seed_synthetic_shop_0.ts:265:  batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
docs\reviews\codex-20260428-2016-p0final4.md:8728:functions\src\shop_deactivation_sweep.ts:115:    .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8741:functions\src\shop_deactivation_sweep.ts:287:            .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8753:functions\src\send_udhaar_reminder.ts:4:// Scheduled daily at 09:00 IST. Scans all shops' udhaarLedger subcollections
docs\reviews\codex-20260428-2016-p0final4.md:8755:functions\src\send_udhaar_reminder.ts:64:    // Process each shop's udhaarLedger subcollection.
docs\reviews\codex-20260428-2016-p0final4.md:8756:functions\src\send_udhaar_reminder.ts:73:          .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8761:functions\src\multi_tenant_audit.ts:23:  'udhaarLedger',
docs\reviews\codex-20260428-2016-p0final4.md:8763:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs\reviews\codex-20260428-2016-p0final4.md:8764:.\CONTRIBUTING.md:49:- `UdhaarLedgerOperatorPatch` — operator writes only (customers have READ access but NEVER write per ADR-010). Fields: `runningBalance`, `acknowledgedAt`, `closedAt`, `reminderOptInByBhaiya`, `reminderCadenceDays`
docs\reviews\codex-20260428-2016-p0final4.md:8765:packages\lib_core\test\locale\strings_test.dart:231:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:8766:packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:39:          .collection('udhaarLedger');
docs\reviews\codex-20260428-2016-p0final4.md:8767:packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:62:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-2016-p0final4.md:8768:packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:102:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-20260428-2016-p0final4.md:8780:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:238:    // as a conservative estimate. TODO: read runningBalance from udhaarLedger
docs\reviews\codex-20260428-2016-p0final4.md:8781:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-2016-p0final4.md:8782:.\packages\lib_core\test\locale\strings_test.dart:231:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:8783:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-2016-p0final4.md:8784:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:33:      .where('udhaarLedgerId', isEqualTo: ledger.ledgerId)
docs\reviews\codex-20260428-2016-p0final4.md:8785:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:45:final udhaarLedgersProvider =
docs\reviews\codex-20260428-2016-p0final4.md:8786:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:53:      .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8787:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:79:    final ledgersAsync = ref.watch(udhaarLedgersProvider);
docs\reviews\codex-20260428-2016-p0final4.md:8788:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:141:              ref.invalidate(udhaarLedgersProvider);
docs\reviews\codex-20260428-2016-p0final4.md:8789:packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8790:packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8791:packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8792:packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8793:packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
docs\reviews\codex-20260428-2016-p0final4.md:8794:apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:34:      .collection('udhaarLedger')
docs\reviews\codex-20260428-2016-p0final4.md:8796:apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:159:                      strings.udhaarLedgerClosed,
docs\reviews\codex-20260428-2016-p0final4.md:8797:.\packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8798:.\packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8799:.\packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8800:.\packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8801:.\packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
docs\reviews\codex-20260428-2016-p0final4.md:8810:packages\lib_core\lib\src\models\udhaar_ledger.dart:2:// UdhaarLedger — Freezed model for /shops/{shopId}/udhaarLedger/{ledgerId}.
docs\reviews\codex-20260428-2016-p0final4.md:8812:packages\lib_core\lib\src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-2016-p0final4.md:8824:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:606:        if (project.udhaarLedgerId != null) ...[
docs\reviews\codex-20260428-2016-p0final4.md:8825:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:634:            project.udhaarLedgerId == null) ...[
docs\reviews\codex-20260428-2016-p0final4.md:8828:apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1056:                    ledgerId: project.udhaarLedgerId!,
docs\reviews\codex-20260428-2016-p0final4.md:8830:packages\lib_core\lib\src\models\project_patch.dart:223:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8832:packages\lib_core\lib\src\models\project_patch.dart:250:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-20260428-2016-p0final4.md:8837:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2016-p0final4.md:8839:packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
docs\reviews\codex-20260428-2016-p0final4.md:8840:packages\lib_core\lib\src\locale\strings_hi.dart:632:  String get udhaarLedgerClosed => 'उधार खाता बंद — बाकी शून्य';
docs\reviews\codex-20260428-2016-p0final4.md:8841:packages\lib_core\lib\src\locale\strings_en.dart:624:  String get udhaarLedgerClosed => 'Udhaar khaata closed — balance zero';
docs\reviews\codex-20260428-2016-p0final4.md:8845:packages\lib_core\lib\src\locale\strings_base.dart:696:  String get udhaarLedgerClosed;
docs\reviews\codex-20260428-2016-p0final4.md:8861:.\docs\reviews\codex-20260428-1937-pass.md:8552:apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:4:// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
docs\reviews\codex-20260428-2016-p0final4.md:8869:.\docs\reviews\codex-20260428-1937-pass.md:8560:packages/lib_core/lib/src\models\udhaar_ledger.dart:73:  bool get isClosed => closedAt != null || runningBalance == 0;
docs\reviews\codex-20260428-2016-p0final4.md:8886:.\docs\reviews\codex-20260428-1937-pass.md:8619:          .collection('udhaarLedger');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/repositories/udhaar_ledger_repo.dart -TotalCount 250; Get-Content apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart -TotalCount 340' in C:\Alok\Business Projects\Almira-Project
 succeeded in 928ms:
// =============================================================================
// UdhaarLedgerRepo â€” operator-write-only per ADR-010 + Standing Rule 11.
//
// Customers have read access only. There is no customer patch class and
// no customer write method here. Reminders are system-written by the
// `sendUdhaarReminder` Cloud Function (Fn 3), not by client code.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/udhaar_ledger.dart';
import '../models/udhaar_ledger_patch.dart';
import '../shop_id_provider.dart';

class UdhaarLedgerRepoException implements Exception {
  const UdhaarLedgerRepoException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'UdhaarLedgerRepoException($code): $message';
}

class UdhaarLedgerRepo {
  UdhaarLedgerRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('UdhaarLedgerRepo');

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('udhaarLedger');

  Future<UdhaarLedger?> getById(String ledgerId) async {
    final snap = await _collection().doc(ledgerId).get();
    if (!snap.exists) return null;
    return UdhaarLedger.fromJson(<String, dynamic>{
      ...snap.data()!,
      'ledgerId': ledgerId,
    });
  }

  Stream<List<UdhaarLedger>> watchByCustomer(String customerId) => _collection()
      .where('customerId', isEqualTo: customerId)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => UdhaarLedger.fromJson(<String, dynamic>{
                ...d.data(),
                'ledgerId': d.id,
              }))
          .toList());

  /// Create a new udhaar ledger entry. Operator-only. Links the ledger
  /// to the project by setting `Project.udhaarLedgerId` in the same
  /// Firestore transaction (C3.8 AC #5 + #6).
  Future<String> createLedger({
    required String projectId,
    required String customerId,
    required int recordedAmount,
    required int runningBalance,
  }) async {
    final ledgerRef = _collection().doc();
    final projectRef = _firestore
        .collection('shops')
        .doc(_shopIdProvider.shopId)
        .collection('projects')
        .doc(projectId);

    await _firestore.runTransaction((txn) async {
      final projectSnap = await txn.get(projectRef);
      if (!projectSnap.exists) {
        throw UdhaarLedgerRepoException(
          'project-not-found',
          'Project $projectId does not exist',
        );
      }

      // Create the ledger document.
      txn.set(ledgerRef, {
        'ledgerId': ledgerRef.id,
        'shopId': _shopIdProvider.shopId,
        'customerId': customerId,
        'recordedAmount': recordedAmount,
        'runningBalance': runningBalance,
        'partialPaymentReferences': <String>[],
        'reminderOptInByBhaiya': false,
        'reminderCountLifetime': 0,
        'reminderCadenceDays': 14,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Link to the project.
      txn.update(projectRef, {
        'udhaarLedgerId': ledgerRef.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    _log.info('udhaar ledger created: ${ledgerRef.id} for project=$projectId');
    return ledgerRef.id;
  }

  /// Record a partial payment. Decrements `runningBalance` atomically.
  /// If balance reaches 0, sets `closedAt`. (C3.9 AC #4 + #5)
  Future<void> recordPayment({
    required String ledgerId,
    required int amount,
    required String method,
    String? notes,
  }) async {
    final ref = _collection().doc(ledgerId);

    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw UdhaarLedgerRepoException(
          'not-found',
          'Ledger $ledgerId does not exist',
        );
      }

      final data = snap.data()!;
      final currentBalance = (data['runningBalance'] as num?)?.toInt() ?? 0;

      // C3.9 Edge #1: reject overpayment.
      if (amount > currentBalance) {
        throw UdhaarLedgerRepoException(
          'overpayment',
          'Payment $amount exceeds balance $currentBalance',
        );
      }

      final newBalance = currentBalance - amount;
      final paymentId = _firestore.collection('_').doc().id;

      // Append payment reference.
      final refs =
          List<String>.from(data['partialPaymentReferences'] as List? ?? []);
      refs.add(paymentId);

      final update = <String, dynamic>{
        'runningBalance': newBalance,
        'partialPaymentReferences': refs,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // C3.9 AC #5: close ledger when balance reaches 0.
      if (newBalance == 0) {
        update['closedAt'] = FieldValue.serverTimestamp();
      }

      txn.update(ref, update);

      _log.info(
        'payment recorded: ledger=$ledgerId amount=$amount '
        'newBalance=$newBalance paymentId=$paymentId',
      );
    });
  }

  /// Operator-only write path. Customers have no write access to this
  /// collection per ADR-010. The Firestore rule layer will reject any
  /// write attempt from a non-operator auth context regardless.
  Future<void> applyOperatorPatch(
    String ledgerId,
    UdhaarLedgerOperatorPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(ledgerId).set(map, SetOptions(merge: true));
    _log.info('operator patch applied: ledgerId=$ledgerId');
  }
}
// =============================================================================
// UdhaarListScreen â€” S4.10 AC #1â€“2, #5: all open udhaar ledgers.
//
// AC #1: list of open ledgers (closedAt == null AND runningBalance > 0)
// AC #2: card shows customer name, recorded amount, running balance,
//        last payment date, days since opening
// AC #5: closed ledgers filterable separately
// AC #6: NO lending vocabulary anywhere
// AC #7: reminder opt-in toggle per card
// AC #8: reminder count badge per card
// Edge #1: 50+ ledgers â†’ paginated, sorted by runningBalance desc
// Edge #3: beta role â†’ tab hidden (handled by router/dashboard)
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

/// Resolves a customer display name from the project linked to a ledger.
/// Falls back to the raw customerId if no project is found.
final udhaarCustomerNameProvider = FutureProvider.autoDispose
    .family<String, UdhaarLedger>((ref, ledger) async {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  // Look up the project that references this udhaar ledger.
  final snap = await firestore
      .collection('shops')
      .doc(shopId)
      .collection('projects')
      .where('udhaarLedgerId', isEqualTo: ledger.ledgerId)
      .limit(1)
      .get();

  if (snap.docs.isNotEmpty) {
    final name = snap.docs.first.data()['customerDisplayName'] as String?;
    if (name != null && name.isNotEmpty) return name;
  }
  return ledger.customerId;
});

/// Provider for all udhaar ledgers in the shop, sorted by runningBalance desc.
final udhaarLedgersProvider =
    StreamProvider.autoDispose<List<UdhaarLedger>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  return firestore
      .collection('shops')
      .doc(shopId)
      .collection('udhaarLedger')
      .orderBy('runningBalance', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) {
            final raw = doc.data();
            return UdhaarLedger.fromJson(<String, dynamic>{
              ...raw,
              'ledgerId': doc.id,
            });
          }).toList());
});

/// S4.10 â€” Udhaar ledger list screen.
class UdhaarListScreen extends ConsumerStatefulWidget {
  const UdhaarListScreen({super.key});

  @override
  ConsumerState<UdhaarListScreen> createState() => _UdhaarListScreenState();
}

class _UdhaarListScreenState extends ConsumerState<UdhaarListScreen> {
  bool _showClosed = false;

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();
    final ledgersAsync = ref.watch(udhaarLedgersProvider);

    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          strings.udhaarScreenTitle,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
            color: YugmaColors.textOnPrimary,
          ),
        ),
        actions: [
          // AC #5: toggle open/closed
          TextButton(
            onPressed: () => setState(() => _showClosed = !_showClosed),
            child: Text(
              _showClosed
                  ? strings.shopUdhaarToggleOpen
                  : strings.shopUdhaarToggleClosed,
              style: TextStyle(
                fontFamily: YugmaFonts.devaBody,
                color: YugmaColors.textOnPrimary,
              ),
            ),
          ),
        ],
      ),
      body: ledgersAsync.when(
        loading: () => const YugmaListSkeleton(),
        error: (err, _) => Center(
          child: Text(err.toString(),
              style: TextStyle(fontFamily: YugmaFonts.devaBody)),
        ),
        data: (ledgers) {
          final filtered = ledgers
              .where((l) => _showClosed ? l.isClosed : !l.isClosed)
              .toList();

          if (filtered.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(YugmaSpacing.s8),
                child: Text(
                  _showClosed
                      ? strings.shopUdhaarNoClosed
                      : strings.shopUdhaarNoOpen,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: YugmaFonts.devaBody,
                    fontSize: YugmaTypeScale.body,
                    color: YugmaColors.textMuted,
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: YugmaColors.accent,
            backgroundColor: YugmaColors.surface,
            onRefresh: () async {
              ref.invalidate(udhaarLedgersProvider);
              await Future<void>.delayed(const Duration(milliseconds: 500));
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(YugmaSpacing.s4),
              itemCount: filtered.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: YugmaSpacing.s2),
              itemBuilder: (ctx, i) => _UdhaarCard(
                ledger: filtered[i],
                strings: strings,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// S4.10 AC #2: Udhaar ledger card.
class _UdhaarCard extends ConsumerWidget {
  const _UdhaarCard({required this.ledger, required this.strings});

  final UdhaarLedger ledger;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daysSinceOpen = ledger.acknowledgedAt != null
        ? DateTime.now().difference(ledger.acknowledgedAt!).inDays
        : 0;

    return InkWell(
      onTap: () => context.push('/udhaar/${ledger.ledgerId}'),
      borderRadius: BorderRadius.circular(YugmaRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(YugmaSpacing.s4),
        decoration: BoxDecoration(
          color: YugmaColors.surface,
          borderRadius: BorderRadius.circular(YugmaRadius.lg),
          boxShadow: YugmaShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Consumer(
                    builder: (context, ref, _) {
                      final nameAsync =
                          ref.watch(udhaarCustomerNameProvider(ledger));
                      return Text(
                        nameAsync.valueOrNull ?? ledger.customerId,
                        style: TextStyle(
                          fontFamily: YugmaFonts.devaBody,
                          fontSize: YugmaTypeScale.body,
                          fontWeight: FontWeight.w600,
                          color: YugmaColors.textPrimary,
                        ),
                      );
                    },
                  ),
                ),
                // AC #8: reminder count badge
                if (ledger.reminderOptInByBhaiya)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: YugmaSpacing.s2,
                      vertical: YugmaSpacing.s1,
                    ),
                    decoration: BoxDecoration(
                      color: YugmaColors.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(YugmaRadius.sm),
                    ),
                    child: Text(
                      strings.udhaarReminderCountBadge(
                          ledger.reminderCountLifetime),
                      style: TextStyle(
                        fontFamily: YugmaFonts.devaBody,
                        fontSize: YugmaTypeScale.caption,
                        color: YugmaColors.accent,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: YugmaSpacing.s2),
            Row(
              children: [
                // Running balance
                Text(
                  'â‚¹${formatInr(ledger.runningBalance)}',
                  style: TextStyle(
                    fontFamily: YugmaFonts.mono,
                    fontSize: YugmaTypeScale.bodyLarge,
                    fontWeight: FontWeight.w700,
                    color: ledger.isClosed
                        ? YugmaColors.textMuted
                        : YugmaColors.accent,
                  ),
                ),
                const SizedBox(width: YugmaSpacing.s2),
                Text(
                  '/ â‚¹${formatInr(ledger.recordedAmount)}',
                  style: TextStyle(
                    fontFamily: YugmaFonts.mono,
                    fontSize: YugmaTypeScale.caption,
                    color: YugmaColors.textSecondary,
                  ),
                ),
                const Spacer(),
                if (daysSinceOpen > 0)
                  Text(
                    '$daysSinceOpen à¤¦à¤¿à¤¨',
                    style: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontSize: YugmaTypeScale.caption,
                      color: YugmaColors.textMuted,
                    ),
                  ),
              ],
            ),
            // AC #7: reminder opt-in toggle (only for open ledgers)
            if (!ledger.isClosed) ...[
              const SizedBox(height: YugmaSpacing.s2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.udhaarReminderOptInPrompt,
                      style: TextStyle(
                        fontFamily: YugmaFonts.devaBody,
                        fontSize: YugmaTypeScale.caption,
                        color: YugmaColors.textSecondary,
                      ),
                    ),
                  ),
                  Switch(
                    value: ledger.reminderOptInByBhaiya,
                    activeColor: YugmaColors.primary,
                    onChanged: (value) async {
                      final repo = UdhaarLedgerRepo(
                        firestore: FirebaseFirestore.instance,
                        shopIdProvider: ShopIdProvider(
                          ref.read(shopIdProviderProvider).shopId,
                        ),
                      );
                      await repo.applyOperatorPatch(
                        ledger.ledgerId,
                        UdhaarLedgerOperatorPatch(
                          reminderOptInByBhaiya: value,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/curated_shortlist.dart -TotalCount 140; Get-Content packages/lib_core/lib/src/models/curated_shortlist.g.dart -TotalCount 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 760ms:
// =============================================================================
// CuratedShortlist â€” Freezed model for /shops/{shopId}/curatedShortlists/{id}.
//
// Schema per SAD Â§5 CuratedShortlist entity + PRD B1.4 + UX Spec v1.1 Â§4.3.
//
// "Sunil-bhaiya ki pasand" â€” the shopkeeper hand-picks a FINITE set of
// SKUs (max 6 per occasion per UX Spec Â§4.3 pushback) for each of six
// occasion categories. The customer browses these instead of an infinite
// product grid. The finiteness IS the feature.
//
// Consumed by:
//   - PRD B1.4 (customer-side shortlist render)
//   - PRD B1.12 (shopkeeper-side "remote control for the finger" curation)
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'curated_shortlist.freezed.dart';
part 'curated_shortlist.g.dart';

/// The 6 occasion categories the customer browses by. Mirrors PRD B1.4
/// AC #1 + UX Spec v1.1 Â§5.5 rows #3-5. Domain-grounded naming â€” NOT
/// generic "category_1..6" or "collection_a/b/c".
enum ShortlistOccasion {
  /// à¤¶à¤¾à¤¦à¥€ à¤•à¥‡ à¤²à¤¿à¤ â€” for a wedding (highest volume driver per Brief Persona A).
  @JsonValue('shaadi')
  shaadi,

  /// à¤¨à¤ à¤˜à¤° à¤•à¥‡ à¤²à¤¿à¤ â€” for the new home (Persona B: new homeowner).
  @JsonValue('naya_ghar')
  nayaGhar,

  /// à¤¬à¥‡à¤Ÿà¥€ à¤•à¤¾ à¤¨à¤¯à¤¾ à¤˜à¤° â€” for daughter's new home.
  @JsonValue('beti_ka_ghar')
  betiKaGhar,

  /// à¤ªà¥à¤°à¤¾à¤¨à¤¾ à¤¬à¤¦à¤²à¤¨à¥‡ à¤•à¥‡ à¤²à¤¿à¤ â€” to replace the old one (Persona C: replacement
  /// buyer). Honest framing per Maya's reframe.
  @JsonValue('replacement')
  replacement,

  /// à¤¬à¤œà¤Ÿ à¤•à¥‡ à¤…à¤¨à¥à¤¸à¤¾à¤° â€” budget-friendly picks. Never called "cheap" / "à¤¸à¤¸à¥à¤¤à¤¾".
  @JsonValue('budget')
  budget,

  /// à¤²à¥‡à¤¡à¥€à¤œ à¤•à¥‡ à¤²à¤¿à¤ â€” for female customers / their specific preferences.
  @JsonValue('ladies')
  ladies,
}

/// The curated shortlist document.
///
/// The `skuIdsInOrder` field is the load-bearing state â€” the shopkeeper's
/// ORDER matters. Drag-to-reorder in S4.12 / B1.12 writes the new order
/// back, and the customer sees SKUs in exactly the order the shopkeeper
/// intended (not alphabetized, not sorted by price).
@freezed
class CuratedShortlist with _$CuratedShortlist {
  /// Construct a curated shortlist.
  const factory CuratedShortlist({
    required String shortlistId,
    required String shopId,
    required ShortlistOccasion occasion,

    /// Devanagari title per UX Spec Â§5.5 #3-5. Source-of-truth language.
    required String titleDevanagari,

    /// English title for the toggle locale. Mirrors the Devanagari.
    required String titleEnglish,

    /// Short description â€” 1 line, shopkeeper's register.
    @Default('') String description,

    /// SKU IDs in shopkeeper-curated order. Per PRD B1.4 AC #2 + UX Spec
    /// Â§4.3, the customer sees exactly these SKUs in this order. No
    /// pagination, no "load more" â€” the list is finite by design. Max
    /// 6 per UX Spec Â§4.3.
    @Default(<String>[]) List<String> skuIdsInOrder,
    required DateTime createdAt,
    DateTime? updatedAt,

    /// Soft-active flag. A shortlist can exist but be hidden from the
    /// customer (e.g., during seasonal re-curation).
    @Default(true) bool isActive,
  }) = _CuratedShortlist;

  /// JSON round-trip for Firestore serialization.
  factory CuratedShortlist.fromJson(Map<String, dynamic> json) =>
      _$CuratedShortlistFromJson(json);

  const CuratedShortlist._();

  /// True iff this shortlist has been curated with at least one SKU.
  /// Empty shortlists render the "à¤…à¤­à¥€ à¤¤à¤• à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾ à¤¨à¥‡ à¤‡à¤¸à¤®à¥‡à¤‚ à¤•à¥à¤› à¤¨à¤¹à¥€à¤‚ à¤šà¥à¤¨à¤¾"
  /// empty state per UX Spec Â§5.5 #27.
  bool get isCurated => skuIdsInOrder.isNotEmpty;

  /// True iff this shortlist has hit the 6-SKU finite cap from UX Spec Â§4.3.
  /// The shopkeeper curation UI (PRD B1.12) uses this to decide whether
  /// to show the "add from inventory" affordance.
  bool get atFiniteCap => skuIdsInOrder.length >= 6;
}
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'curated_shortlist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CuratedShortlistImpl _$$CuratedShortlistImplFromJson(
        Map<String, dynamic> json) =>
    _$CuratedShortlistImpl(
      shortlistId: json['shortlistId'] as String,
      shopId: json['shopId'] as String,
      occasion: $enumDecode(_$ShortlistOccasionEnumMap, json['occasion']),
      titleDevanagari: json['titleDevanagari'] as String,
      titleEnglish: json['titleEnglish'] as String,
      description: json['description'] as String? ?? '',
      skuIdsInOrder: (json['skuIdsInOrder'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$$CuratedShortlistImplToJson(
        _$CuratedShortlistImpl instance) =>
    <String, dynamic>{
      'shortlistId': instance.shortlistId,
      'shopId': instance.shopId,
      'occasion': _$ShortlistOccasionEnumMap[instance.occasion]!,
      'titleDevanagari': instance.titleDevanagari,
      'titleEnglish': instance.titleEnglish,
      'description': instance.description,
      'skuIdsInOrder': instance.skuIdsInOrder,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'isActive': instance.isActive,
    };

const _$ShortlistOccasionEnumMap = {
  ShortlistOccasion.shaadi: 'shaadi',
  ShortlistOccasion.nayaGhar: 'naya_ghar',
  ShortlistOccasion.betiKaGhar: 'beti_ka_ghar',
  ShortlistOccasion.replacement: 'replacement',
  ShortlistOccasion.budget: 'budget',
  ShortlistOccasion.ladies: 'ladies',
};

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/browse/shortlist_providers.dart -TotalCount 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1600ms:
// =============================================================================
// Shortlist providers â€” Riverpod providers for B1.4 curated catalog browsing.
//
// Per PRD B1.4:
//   AC #1: 6 named occasion shortlists displayed on landing
//   AC #2: Each contains EXACTLY 6 SKU cards (finite, shopkeeper-curated)
//   AC #3: Customer taps shortlist tile â†’ full shortlist screen
//   AC #4: Customer taps SKU card â†’ full SKU detail screen
//
// Data flow:
//   BharosaLanding (preview tiles) â†’ ShortlistScreen â†’ SkuDetailCard
//
// All Firestore reads are scoped by shopId via lib_core repos.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

// ---------------------------------------------------------------------------
// Repo providers â€” scoped by shopId
// ---------------------------------------------------------------------------

final _curatedShortlistRepoProvider = Provider<CuratedShortlistRepo>((ref) {
  return CuratedShortlistRepo(
    firestore: FirebaseFirestore.instance,
    shopIdProvider: ref.read(shopIdProviderProvider),
  );
});

final _inventorySkuRepoProvider = Provider<InventorySkuRepo>((ref) {
  return InventorySkuRepo(
    firestore: FirebaseFirestore.instance,
    shopIdProvider: ref.read(shopIdProviderProvider),
  );
});

// ---------------------------------------------------------------------------
// Preview provider â€” used by BharosaLanding to show shortlist tiles.
// Returns list of CuratedShortlistPreview for the horizontal scroll.
// ---------------------------------------------------------------------------

final curatedShortlistsPreviewProvider =
    FutureProvider<List<CuratedShortlistPreview>>((ref) async {
  final repo = ref.read(_curatedShortlistRepoProvider);
  final shortlists = await repo.listAll();

  // Map to the preview model used by BharosaLanding.
  return shortlists.map((s) {
    return CuratedShortlistPreview(
      occasionTag: s.occasion.name,
      occasionLabel: s.titleDevanagari,
      skuCount: s.skuIdsInOrder.length,
    );
  }).toList();
});

// ---------------------------------------------------------------------------
// Full shortlist provider â€” used by ShortlistScreen.
// Family provider keyed by occasion tag (e.g., "shaadi", "naya_ghar").
// ---------------------------------------------------------------------------

final curatedShortlistByOccasionProvider =
    FutureProvider.family<CuratedShortlist?, String>((ref, occasionTag) async {
  final repo = ref.read(_curatedShortlistRepoProvider);
  final allShortlists = await repo.listAll();

  // Find the shortlist matching the occasion tag.
  return allShortlists.cast<CuratedShortlist?>().firstWhere(
        (s) => s!.occasion.name == occasionTag,
        orElse: () => null,
      );
});

// ---------------------------------------------------------------------------
// SKU list provider â€” resolves SKU IDs from a shortlist to full models.
// Family provider keyed by occasion tag.
// Uses InventorySkuRepo.getByIds (capped at 6 per shortlist, well within
// the Firestore whereIn limit of 10).
// ---------------------------------------------------------------------------

final shortlistSkusProvider =
    FutureProvider.family<List<InventorySku>, String>((ref, occasionTag) async {
  final shortlist =
      await ref.watch(curatedShortlistByOccasionProvider(occasionTag).future);
  if (shortlist == null) return const [];

  final skuRepo = ref.read(_inventorySkuRepoProvider);
  final skus = await skuRepo.getByIds(shortlist.skuIdsInOrder);

  // Preserve shopkeeper-curated order (getByIds may return unordered).
  final skuMap = {for (final s in skus) s.skuId: s};
  return shortlist.skuIdsInOrder
      .where((id) => skuMap.containsKey(id))
      .map((id) => skuMap[id]!)
      .toList();
});

// ---------------------------------------------------------------------------
// All active SKUs provider â€” used by BharosaLanding for featured products
// carousel and top-selling grid. Returns all in-stock SKUs sorted by price
// descending (premium items first â€” aspirational).
// ---------------------------------------------------------------------------

final allActiveSkusProvider = FutureProvider<List<InventorySku>>((ref) async {
  final repo = ref.read(_inventorySkuRepoProvider);
  final skus = await repo.listAll();
  final active = skus.where((s) => s.isActive && s.inStock).toList()
    ..sort((a, b) => b.basePrice.compareTo(a.basePrice));
  return active;
});

// ---------------------------------------------------------------------------
// Individual SKU provider â€” used by SkuDetailCard route.
// Stream for real-time updates when shopkeeper edits SKU details.
// ---------------------------------------------------------------------------

final skuByIdProvider =
    StreamProvider.family<InventorySku?, String>((ref, skuId) {
  final repo = ref.read(_inventorySkuRepoProvider);
  return repo.watchById(skuId);
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/shopkeeper_app/lib/features/curation/curation_screen.dart'; "'$i=1; Get-Content $p | ForEach-Object { if($i -ge 438 -and $i -le 455){ '"'{0,4}: {1}' -f "'$i,$_}; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1074ms:
 438:     try {
 439:       final existing = await docRef.get();
 440:       final payload = <String, dynamic>{
 441:         'shortlistId': occasionTag,
 442:         'shopId': shopId,
 443:         'occasionTag': occasionTag,
 444:         'occasion': occasionTag,
 445:         'titleDevanagari': _occasionLabel(occasionTag, strings),
 446:         'titleEnglish': _occasionTitleEnglish(occasionTag),
 447:         'skuIdsInOrder': updatedSkuIds,
 448:         'isActive': true,
 449:         'updatedAt': FieldValue.serverTimestamp(),
 450:       };
 451:       if (!existing.exists) {
 452:         payload['createdAt'] = FieldValue.serverTimestamp();
 453:       }
 454: 
 455:       await docRef.set(payload, SetOptions(merge: true));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/curation/curation_screen.dart -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 700ms:
// =============================================================================
// CurationScreen â€” B1.12: "Remote control for the finger" curation UX.
//
// AC #1: single screen titled "à¤®à¥‡à¤°à¥€ à¤ªà¤¸à¤‚à¤¦"
// AC #2: six tabs for occasion shortlists
// AC #3: vertical drag-to-reorder list per tab
// AC #4: "add from inventory" horizontal scroll below
// AC #5: long-press to remove
// AC #6: drag handle for reorder
// AC #7: auto-save on every change
// AC #8: badge showing count per tab
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

/// The 6 occasion shortlist keys per B1.4 + B1.12.
const _occasionKeys = <String>[
  'shaadi',
  'naya_ghar',
  'beti_ka_ghar',
  'replacement',
  'budget',
];

/// D-2: Resolve occasion label from AppStrings.
String _occasionLabel(String key, AppStrings strings) => switch (key) {
      'shaadi' => strings.shortlistTitleShaadi,
      'naya_ghar' => strings.shortlistTitleNayaGhar,
      'beti_ka_ghar' => strings.shortlistTitleBetiKaGhar,
      'replacement' => strings.shortlistTitlePuranaBadlne,
      'budget' => strings.shortlistTitleBudget,
      _ => key,
    };

String _occasionTitleEnglish(String key) => switch (key) {
      'shaadi' => 'For weddings',
      'naya_ghar' => 'For new homes',
      'beti_ka_ghar' => "For daughter's new home",
      'replacement' => 'To replace the old one',
      'budget' => 'Budget-friendly picks',
      _ => key,
    };

/// Provider for all shortlists in the shop.
final shortlistsProvider =
    StreamProvider.autoDispose<Map<String, List<String>>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  return firestore
      .collection('shops')
      .doc(shopId)
      .collection('curatedShortlists')
      .snapshots()
      .map((snap) {
    final result = <String, List<String>>{};
    for (final doc in snap.docs) {
      final data = doc.data();
      final rawSkuIds =
          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
      result[doc.id] = skuIds;
    }
    return result;
  });
});

/// Provider for all inventory SKUs (for the "add" section).
final allInventoryProvider =
    StreamProvider.autoDispose<List<InventorySku>>((ref) {
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  return firestore
      .collection('shops')
      .doc(shopId)
      .collection('inventory')
      .snapshots()
      .map((snap) => snap.docs.map((doc) {
            final raw = doc.data();
            return InventorySku.fromJson(<String, dynamic>{
              ...raw,
              'skuId': doc.id,
              'createdAt': _normalizeTimestamp(raw['createdAt']),
              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
            });
          }).toList());
});

Object? _normalizeTimestamp(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is DateTime) return value.toIso8601String();
  return value;
}

/// B1.12 â€” Curation screen.
class CurationScreen extends ConsumerStatefulWidget {
  const CurationScreen({super.key});

  @override
  ConsumerState<CurationScreen> createState() => _CurationScreenState();
}

class _CurationScreenState extends ConsumerState<CurationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _occasionKeys.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();
    final shortlistsAsync = ref.watch(shortlistsProvider);
    final inventoryAsync = ref.watch(allInventoryProvider);

    return Scaffold(
      backgroundColor: YugmaColors.background,
      appBar: AppBar(
        backgroundColor: YugmaColors.primary,
        foregroundColor: YugmaColors.textOnPrimary,
        title: Text(
          strings.curationMyPicks,
          style: TextStyle(
            fontFamily: YugmaFonts.devaDisplay,
            fontSize: YugmaTypeScale.h3,
            color: YugmaColors.textOnPrimary,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: YugmaColors.textOnPrimary,
          labelColor: YugmaColors.textOnPrimary,
          unselectedLabelColor:
              YugmaColors.textOnPrimary.withValues(alpha: 0.6),
          labelStyle: TextStyle(
            fontFamily: YugmaFonts.devaBody,
            fontSize: YugmaTypeScale.caption,
            fontWeight: FontWeight.w600,
          ),
          tabs: _occasionKeys.map((key) {
            final count = shortlistsAsync.valueOrNull?[key]?.length ?? 0;
            return Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_occasionLabel(key, strings)),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    // AC #8: badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: YugmaColors.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontFamily: YugmaFonts.mono,
                          fontSize: 10,
                          color: YugmaColors.textOnPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: SafeArea(
        child: shortlistsAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: YugmaColors.primary),
          ),
          error: (err, _) => Center(child: Text(err.toString())),
          data: (shortlists) {
            final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
            return TabBarView(
              controller: _tabController,
              children: _occasionKeys.map((occasionTag) {
                final skuIds = shortlists[occasionTag] ?? <String>[];
                return _OccasionTab(
                  occasionTag: occasionTag,
                  skuIds: skuIds,
                  allInventory: inventory,
                  strings: strings,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

/// A single occasion tab â€” shows the shortlist + "add from inventory".
class _OccasionTab extends ConsumerWidget {
  const _OccasionTab({
    required this.occasionTag,
    required this.skuIds,
    required this.allInventory,
    required this.strings,
  });

  final String occasionTag;
  final List<String> skuIds;
  final List<InventorySku> allInventory;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inShortlist = skuIds.toSet();
    final available =
        allInventory.where((sku) => !inShortlist.contains(sku.skuId)).toList();

    return Column(
      children: [
        // AC #3: reorderable list
        Expanded(
          child: skuIds.isEmpty
              ? Center(
                  child: Text(
                    strings.curationEmptyPrompt,
                    style: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontSize: YugmaTypeScale.body,
                      color: YugmaColors.textMuted,
                    ),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(YugmaSpacing.s2),
                  itemCount: skuIds.length,
                  onReorder: (oldIndex, newIndex) {
                    final updated = List<String>.from(skuIds);
                    if (newIndex > oldIndex) newIndex--;
                    final item = updated.removeAt(oldIndex);
                    updated.insert(newIndex, item);
                    _saveOrder(context, ref, updated);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"ChatThreadRepo|watchById\\(|getById\\(.*chat|chatThreadRepo\" -n apps packages | Select-Object -First 200; Get-Content packages/lib_core/lib/src/repositories/chat_thread_repo.dart -TotalCount 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 849ms:
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:7:// The thread is assumed to exist (created via ChatThreadRepo in Sprint 4
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:73:    // via ChatThreadRepo (Sprint 4 P2.4).
packages\lib_core\lib\src\adapters\comms_channel.dart:97:  /// caller forgot to create the thread via ChatThreadRepo before sending.
packages\lib_core\lib\src\adapters\comms_channel.dart:146:///      That is the caller's job via [ChatThreadRepo] — Sprint 4 P2.4 adds
packages\lib_core\lib\src\adapters\comms_channel.dart:173:  /// updates the parent thread's system fields via [ChatThreadRepo].
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:112:      final chatThreadRepo = ChatThreadRepo(
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:116:      await chatThreadRepo.applyOperatorPatch(
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:2:// ChatThreadRepo — same partition discipline as ProjectRepo.
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:15:class ChatThreadRepo {
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:16:  ChatThreadRepo({
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:24:  static final Logger _log = Logger('ChatThreadRepo');
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:40:  Stream<ChatThread?> watchById(String threadId) =>
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:79:  Stream<CuratedShortlist?> watchById(String shortlistId) =>
packages\lib_core\lib\src\repositories\project_repo.dart:95:  Stream<Project?> watchById(String projectId) =>
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:97:  Stream<InventorySku?> watchById(String skuId) =>
apps\customer_app\lib\features\browse\shortlist_providers.dart:121:  return repo.watchById(skuId);
apps\customer_app\lib\features\chat\chat_controller.dart:147:    final chatThreadRepo = ChatThreadRepo(
apps\customer_app\lib\features\chat\chat_controller.dart:151:    await chatThreadRepo.applyParticipantPatch(
// =============================================================================
// ChatThreadRepo â€” same partition discipline as ProjectRepo.
//
// Per PRD Standing Rule 11: participant (customer) / operator / system.
// See `project_repo.dart` for the design rationale.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/chat_thread.dart';
import '../models/chat_thread_patch.dart';
import '../shop_id_provider.dart';

class ChatThreadRepo {
  ChatThreadRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('ChatThreadRepo');

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('chatThreads');

  Future<ChatThread?> getById(String threadId) async {
    final snap = await _collection().doc(threadId).get();
    if (!snap.exists) return null;
    return ChatThread.fromJson(<String, dynamic>{
      ...snap.data()!,
      'threadId': threadId,
    });
  }

  Stream<ChatThread?> watchById(String threadId) =>
      _collection().doc(threadId).snapshots().map((snap) {
        if (!snap.exists) return null;
        return ChatThread.fromJson(<String, dynamic>{
          ...snap.data()!,
          'threadId': threadId,
        });
      });

  Future<void> applyParticipantPatch(
    String threadId,
    ChatThreadParticipantPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(threadId).set(map, SetOptions(merge: true));
    _log.info('participant patch applied: threadId=$threadId');
  }

  Future<void> applyOperatorPatch(
    String threadId,
    ChatThreadOperatorPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(threadId).set(map, SetOptions(merge: true));
    _log.info('operator patch applied: threadId=$threadId');
  }

  Future<void> applySystemPatch(
    String threadId,
    ChatThreadSystemPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(threadId).set(map, SetOptions(merge: true));
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart -TotalCount 330' in C:\Alok\Business Projects\Almira-Project
 succeeded in 750ms:
// =============================================================================
// HomeDashboard â€” the ops app home screen.
//
// S4.13 AC #1: Ops app home dashboard has prominent "Aaj ka kaam" card at top.
// S4.1 AC #6: Sign-out option accessible from this screen.
//
// Sprint 3 scope: TodaysTaskCard + placeholder sections for future stories.
// Future stories (S4.x) will add: inventory summary, pending orders,
// chat unread count, udhaar summary, presence toggle, analytics tile.
//
// Per binding rules:
//   - ALL strings via AppStrings
//   - ALL theme via YugmaColors/YugmaFonts
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_core/lib_core.dart';

import '../auth/auth_controller.dart';
import '../auth/role_gate.dart';
import '../presence/presence_toggle_screen.dart';
import 'media_spend_tile.dart';
import 'nps_card.dart';
import 'todays_task_card.dart';

// ---------------------------------------------------------------------------
// SU006: Dashboard count badge providers (Firestore-backed)
// ---------------------------------------------------------------------------

/// Streams the shop's current presence status from Firestore.
final _shopPresenceProvider = StreamProvider<PresenceStatus>((ref) {
  final shopId = ref.read(shopIdProviderProvider).shopId;
  return FirebaseFirestore.instance
      .collection('shops')
      .doc(shopId)
      .snapshots()
      .map((snap) {
    final data = snap.data();
    final raw = data?['presenceStatus'] as String? ?? 'available';
    return PresenceStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => PresenceStatus.available,
    );
  });
});

/// Streams the count of orders with status != 'delivered' for this shop.
final _pendingOrdersCountProvider = StreamProvider<int>((ref) {
  final shopId = ref.read(shopIdProviderProvider).shopId;
  return FirebaseFirestore.instance
      .collection('shops')
      .doc(shopId)
      .collection('projects')
      .where('status', isNotEqualTo: 'delivered')
      .snapshots()
      .map((snap) => snap.docs.length);
});

/// Streams the count of open udhaar entries (unpaid) for this shop.
final _openUdhaarCountProvider = StreamProvider<int>((ref) {
  final shopId = ref.read(shopIdProviderProvider).shopId;
  return FirebaseFirestore.instance
      .collection('shops')
      .doc(shopId)
      .collection('udhaarLedger')
      .where('runningBalance', isGreaterThan: 0)
      .snapshots()
      .map((snap) => snap.docs.length);
});

/// The ops app home dashboard â€” the primary screen after successful auth.
class HomeDashboard extends ConsumerWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.yugmaTheme;
    final authState = ref.watch(opsAuthControllerProvider);
    final strings = const AppStringsHi();
    final operator = authState.value?.operator;

    return Scaffold(
      backgroundColor: theme.shopBackground,
      appBar: AppBar(
        backgroundColor: theme.shopPrimary,
        foregroundColor: theme.shopTextOnPrimary,
        title: Text(
          strings.opsDashboardTitle,
          style: theme.h2Deva.copyWith(
            fontSize: YugmaTypeScale.h3,
            color: theme.shopTextOnPrimary,
          ),
        ),
        actions: [
          // Sign-out (S4.1 AC #6)
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: theme.shopTextOnPrimary,
            ),
            color: theme.shopSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(YugmaRadius.md),
            ),
            onSelected: (value) {
              if (value == 'sign_out') {
                ref.read(opsAuthControllerProvider.notifier).signOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'sign_out',
                child: Text(
                  strings.signOutLabel,
                  style: theme.bodyDeva.copyWith(
                    color: theme.shopTextPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(top: YugmaSpacing.s4),
          children: [
            // SU007: Shop presence status indicator
            _PresenceStatusBanner(strings: strings),

            // Operator greeting
            if (operator != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: YugmaSpacing.s5,
                  vertical: YugmaSpacing.s2,
                ),
                child: Text(
                  '${operator.displayName} (${operator.role.name})',
                  style: theme.bodyDeva.copyWith(
                    fontSize: YugmaTypeScale.bodyLarge,
                    color: theme.shopTextSecondary,
                  ),
                ),
              ),

            // â”€â”€ S4.13: Today's task card (prominent at top) â”€â”€
            if (operator != null)
              TodaysTaskCard(
                operatorJoinedAt: operator.joinedAt,
              ),

            // â”€â”€ S4.17: NPS survey card (non-intrusive, bi-weekly) â”€â”€
            const NpsCard(),

            const SizedBox(height: YugmaSpacing.s4),

            // â”€â”€ S4.3: Inventory section â€” bhaiya + beta only â”€â”€
            // S4.2 AC #2: munshi cannot see inventory
            RoleSetGate(
              allowedRoles: const {OperatorRole.bhaiya, OperatorRole.beta},
              child: const _InventorySection(),
            ),
            // â”€â”€ S4.6: Orders section â€” all roles â”€â”€
            const _OrdersSection(),
            // â”€â”€ S4.11: Dashboard section â€” all roles â”€â”€
            const _DashboardSection(),
            // â”€â”€ B1.12: Curation section â€” bhaiya + beta â”€â”€
            RoleSetGate(
              allowedRoles: const {OperatorRole.bhaiya, OperatorRole.beta},
              child: const _CurationSection(),
            ),
            // â”€â”€ S4.12: Settings â€” bhaiya only â”€â”€
            BhaiyaOnlyGate(
              child: const _SettingsSection(),
            ),
            // â”€â”€ S4.16: Media spend tile â€” bhaiya only â”€â”€
            BhaiyaOnlyGate(
              child: const MediaSpendTile(),
            ),
            // â”€â”€ S4.10: Udhaar section â€” bhaiya + munshi only â”€â”€
            // S4.2 AC #2: beta cannot access udhaar
            RoleSetGate(
              allowedRoles: const {OperatorRole.bhaiya, OperatorRole.munshi},
              child: const _UdhaarSection(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inventory section â€” tappable card that navigates to /inventory.
/// Replaces the placeholder after S4.3 implementation.
class _InventorySection extends StatelessWidget {
  const _InventorySection();

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;
    final strings = const AppStringsHi();

    return GestureDetector(
      onTap: () => context.push('/inventory'),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: YugmaSpacing.s4,
          vertical: YugmaSpacing.s2,
        ),
        padding: const EdgeInsets.all(YugmaSpacing.s5),
        decoration: BoxDecoration(
          color: theme.shopSurface,
          borderRadius: BorderRadius.circular(YugmaRadius.lg),
          border: Border.all(
            color: theme.shopPrimary.withValues(alpha: 0.2),
          ),
          boxShadow: YugmaShadows.card,
        ),
        child: Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              color: theme.shopPrimary,
              size: 24,
            ),
            const SizedBox(width: YugmaSpacing.s3),
            Text(
              strings.inventoryTitle,
              style: theme.bodyDeva.copyWith(
                color: theme.shopTextPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: theme.shopTextMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Orders section â€” tappable card that navigates to /orders (S4.6).
/// SU006: shows pending order count badge.
class _OrdersSection extends ConsumerWidget {
  const _OrdersSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.yugmaTheme;
    final strings = const AppStringsHi();
    final pendingCount =
        ref.watch(_pendingOrdersCountProvider).valueOrNull ?? 0;

    return GestureDetector(
      onTap: () => context.push('/orders'),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: YugmaSpacing.s4,
          vertical: YugmaSpacing.s2,
        ),
        padding: const EdgeInsets.all(YugmaSpacing.s5),
        decoration: BoxDecoration(
          color: theme.shopSurface,
          borderRadius: BorderRadius.circular(YugmaRadius.lg),
          border: Border.all(
            color: theme.shopPrimary.withValues(alpha: 0.2),
          ),
          boxShadow: YugmaShadows.card,
        ),
        child: Row(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              color: theme.shopPrimary,
              size: 24,
            ),
            const SizedBox(width: YugmaSpacing.s3),
            Text(
              strings.ordersTitle,
              style: theme.bodyDeva.copyWith(
                color: theme.shopTextPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (pendingCount > 0)
              _CountBadge(count: pendingCount, theme: theme),
            Icon(
              Icons.chevron_right,
              color: theme.shopTextMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// B1.12 â€” Curation section.
class _CurationSection extends StatelessWidget {
  const _CurationSection();

  @override
  Widget build(BuildContext context) {
    final strings = const AppStringsHi();
    final theme = context.yugmaTheme;
    return GestureDetector(
      onTap: () => context.push('/curation'),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: YugmaSpacing.s4,
          vertical: YugmaSpacing.s2,
        ),
        padding: const EdgeInsets.all(YugmaSpacing.s5),
        decoration: BoxDecoration(
          color: theme.shopSurface,
          borderRadius: BorderRadius.circular(YugmaRadius.lg),
          border: Border.all(
            color: theme.shopPrimary.withValues(alpha: 0.2),
          ),
          boxShadow: YugmaShadows.card,
        ),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$p='"'apps/customer_app/lib/features/project/draft_controller.dart'; "'$i=1; Get-Content $p | ForEach-Object { if($i -ge 120 -and $i -le 270){ '"'{0,4}: {1}' -f "'$i,$_}; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 689ms:
 120: 
 121:   /// Add a SKU to the draft. Creates the Project document if it doesn't
 122:   /// exist yet. Returns true if the item was added (false if already present).
 123:   ///
 124:   /// C3.2 Edge #1: optimistic UI â€” state updates before Firestore write.
 125:   Future<bool> addSku(InventorySku sku) async {
 126:     final current = await _currentOrBuild();
 127: 
 128:     // Check if SKU is already in the draft.
 129:     final alreadyExists =
 130:         current.lineItems.any((item) => item.skuId == sku.skuId);
 131:     if (alreadyExists) return false;
 132: 
 133:     final newItem = LineItem(
 134:       lineItemId: _generateId(),
 135:       skuId: sku.skuId,
 136:       skuName: sku.nameDevanagari,
 137:       quantity: 1,
 138:       unitPriceInr: sku.basePrice,
 139:     );
 140: 
 141:     final updatedItems = [...current.lineItems, newItem];
 142: 
 143:     // Optimistic update: show the new item immediately.
 144:     state = AsyncData(current.copyWith(lineItems: updatedItems));
 145: 
 146:     if (current.project == null) {
 147:       // Create a new draft project.
 148:       await _createDraftProject(updatedItems);
 149:     } else {
 150:       // Update the existing draft with the new line item.
 151:       await _updateDraftLineItems(current.project!.projectId, updatedItems);
 152:     }
 153: 
 154:     return true;
 155:   }
 156: 
 157:   /// Remove a line item from the draft by lineItemId.
 158:   ///
 159:   /// C3.2 AC #5: removing the last line item deletes the entire Project
 160:   /// document and resets draft state.
 161:   Future<void> removeLineItem(String lineItemId) async {
 162:     final current = state.valueOrNull;
 163:     if (current == null || current.project == null) return;
 164: 
 165:     final updatedItems =
 166:         current.lineItems.where((i) => i.lineItemId != lineItemId).toList();
 167: 
 168:     if (updatedItems.isEmpty) {
 169:       // AC #5 â€” last item removed: delete entire Project document.
 170:       // CR #4: delete first, then reset state. If delete fails, state
 171:       // stays intact so the user doesn't end up with an orphaned project.
 172:       try {
 173:         await _deleteProject(current.project!.projectId);
 174:         state = const AsyncData(DraftState(project: null, lineItems: []));
 175:       } catch (_) {
 176:         // Delete failed â€” restore the original state so the user can retry.
 177:         state = AsyncData(current);
 178:       }
 179:       return;
 180:     }
 181: 
 182:     // Optimistic update.
 183:     state = AsyncData(current.copyWith(lineItems: updatedItems));
 184: 
 185:     await _updateDraftLineItems(current.project!.projectId, updatedItems);
 186:   }
 187: 
 188:   /// Update the quantity of a line item.
 189:   Future<void> updateQuantity(String lineItemId, int newQuantity) async {
 190:     final current = state.valueOrNull;
 191:     if (current == null || current.project == null) return;
 192:     if (newQuantity < 1) return;
 193: 
 194:     final updatedItems = current.lineItems.map((item) {
 195:       if (item.lineItemId == lineItemId) {
 196:         return LineItem(
 197:           lineItemId: item.lineItemId,
 198:           skuId: item.skuId,
 199:           skuName: item.skuName,
 200:           quantity: newQuantity,
 201:           unitPriceInr: item.unitPriceInr,
 202:           notes: item.notes,
 203:           finalPrice: item.finalPrice, // CR #5: preserve negotiated price
 204:         );
 205:       }
 206:       return item;
 207:     }).toList();
 208: 
 209:     // Optimistic update.
 210:     state = AsyncData(current.copyWith(lineItems: updatedItems));
 211: 
 212:     await _updateDraftLineItems(current.project!.projectId, updatedItems);
 213:   }
 214: 
 215:   /// Re-insert a previously removed line item (undo action from swipe dismiss).
 216:   ///
 217:   /// C3.2 AC #2: supports the undo snackbar. If the project was deleted
 218:   /// (last-item removal), this re-creates the draft project.
 219:   Future<void> undoRemoveLineItem(LineItem item) async {
 220:     final current = state.valueOrNull;
 221:     if (current == null) return;
 222: 
 223:     final updatedItems = [...current.lineItems, item];
 224: 
 225:     // Optimistic update.
 226:     state = AsyncData(current.copyWith(lineItems: updatedItems));
 227: 
 228:     if (current.project == null) {
 229:       // The project was deleted (AC #5 triggered) â€” re-create it.
 230:       await _createDraftProject(updatedItems);
 231:     } else {
 232:       await _updateDraftLineItems(current.project!.projectId, updatedItems);
 233:     }
 234:   }
 235: 
 236:   /// Cancel the draft project entirely (draft -> cancelled).
 237:   Future<void> cancelDraft() async {
 238:     final current = state.valueOrNull;
 239:     if (current == null || current.project == null) return;
 240: 
 241:     final shopId = ref.read(shopIdProviderProvider).shopId;
 242:     final projectRepo = ProjectRepo(
 243:       firestore: FirebaseFirestore.instance,
 244:       shopIdProvider: ShopIdProvider(shopId),
 245:     );
 246: 
 247:     await projectRepo.applyCustomerCancelPatch(
 248:       current.project!.projectId,
 249:       const ProjectCustomerCancelPatch(),
 250:     );
 251: 
 252:     // Reset draft state.
 253:     state = const AsyncData(DraftState(project: null, lineItems: []));
 254:   }
 255: 
 256:   // ---------------------------------------------------------------------------
 257:   // Private helpers
 258:   // ---------------------------------------------------------------------------
 259: 
 260:   Future<DraftState> _currentOrBuild() async {
 261:     final current = state.valueOrNull;
 262:     if (current != null) return current;
 263: 
 264:     final loaded = await build();
 265:     state = AsyncData(loaded);
 266:     return loaded;
 267:   }
 268: 
 269:   Future<void> _createDraftProject(List<LineItem> items) async {
 270:     final authProvider = ref.read(authProviderInstanceProvider);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "class ShopkeeperPresenceDock|ShopkeeperPresenceDock" -n packages apps | Select-Object -First 100; Get-Content packages/lib_core/lib/src/components/shopkeeper_presence_dock.dart -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
2026-05-08T21:41:30.085270Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1 seconds
Output:
packages\lib_core\test\components\bharosa_landing_test.dart:11://   7. ShopkeeperPresenceDock renders owner name + status
packages\lib_core\test\components\bharosa_landing_test.dart:250:  // 5. ShopkeeperPresenceDock
packages\lib_core\test\components\bharosa_landing_test.dart:253:  group('ShopkeeperPresenceDock', () {
packages\lib_core\test\components\bharosa_landing_test.dart:257:          body: ShopkeeperPresenceDock(
packages\lib_core\test\components\bharosa_landing_test.dart:273:          body: ShopkeeperPresenceDock(
apps\customer_app\lib\routes\router.dart:7:// B-2: ShopkeeperPresenceDock persists on EVERY customer-facing screen.
apps\customer_app\lib\routes\router.dart:243:      // the ShopkeeperPresenceDock as bottomNavigationBar (B-2).
apps\customer_app\lib\routes\router.dart:259:                    ShopkeeperPresenceDock(
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:231:              ShopkeeperPresenceDock(
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_face_frame.dart:3:// Used in: BharosaHero, ShopkeeperPresenceDock, splash screen.
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:20:class ShopkeeperPresenceDock extends StatelessWidget {
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:36:  const ShopkeeperPresenceDock({
Get-Content : Cannot find path 'C:\Alok\Business 
Projects\Almira-Project\packages\lib_core\lib\src\components\shopkeeper_presence_dock.dart' because it does not exist.
At line:2 char:103
+ ... -First 100; Get-Content packages/lib_core/lib/src/components/shopkeep ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...sence_dock.dart:String) [Get-Content], ItemNotFoundEx 
   ception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.GetContentCommand
 

 exited 1 in 1048ms:
packages\lib_core\test\components\bharosa_landing_test.dart:11://   7. ShopkeeperPresenceDock renders owner name + status
packages\lib_core\test\components\bharosa_landing_test.dart:250:  // 5. ShopkeeperPresenceDock
packages\lib_core\test\components\bharosa_landing_test.dart:253:  group('ShopkeeperPresenceDock', () {
packages\lib_core\test\components\bharosa_landing_test.dart:257:          body: ShopkeeperPresenceDock(
packages\lib_core\test\components\bharosa_landing_test.dart:273:          body: ShopkeeperPresenceDock(
apps\customer_app\lib\routes\router.dart:7:// B-2: ShopkeeperPresenceDock persists on EVERY customer-facing screen.
apps\customer_app\lib\routes\router.dart:243:      // the ShopkeeperPresenceDock as bottomNavigationBar (B-2).
apps\customer_app\lib\routes\router.dart:259:                    ShopkeeperPresenceDock(
packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:231:              ShopkeeperPresenceDock(
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_face_frame.dart:3:// Used in: BharosaHero, ShopkeeperPresenceDock, splash screen.
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:20:class ShopkeeperPresenceDock extends StatelessWidget {
packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:36:  const ShopkeeperPresenceDock({
Get-Content : Cannot find path 'C:\Alok\Business 
Projects\Almira-Project\packages\lib_core\lib\src\components\shopkeeper_presence_dock.dart' because it does not exist.
At line:2 char:103
+ ... -First 100; Get-Content packages/lib_core/lib/src/components/shopkeep ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...sence_dock.dart:String) [Get-Content], ItemNotFoundEx 
   ception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.GetContentCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 711ms:
// Shopkeeper Presence Dock â€” replaces bottom-tab navigation.
//
// Per design rationale: bottom-tab nav demotes the shopkeeper to "just
// another item in the catalog." The dock makes Sunil-bhaiya structurally
// inescapable on every screen â€” Brief Â§3 + Â§4.3.
//
// Maps to PRD B1.2 AC #5. Persists on EVERY customer-facing screen.
// Contains: face frame (44dp), name, presence status, voice-note play.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../locale/strings_base.dart';
import '../../theme/tokens.dart';
import '../../theme/yugma_theme_extension.dart';
import 'shopkeeper_face_frame.dart';

/// Top-anchored presence dock with shopkeeper avatar, name, status,
/// and quick voice-note play button.
class ShopkeeperPresenceDock extends StatelessWidget {
  /// Called when the voice note quick-play button is tapped.
  final VoidCallback onVoiceNote;

  /// Called when the "My List" (draft) navigation target is tapped.
  final VoidCallback? onMyListTap;

  /// Called when the "My Orders" navigation target is tapped.
  final VoidCallback? onOrdersTap;

  /// Called when the "Udhaar" navigation target is tapped.
  final VoidCallback? onUdhaarTap;

  /// Locale strings for status labels.
  final AppStrings strings;

  const ShopkeeperPresenceDock({
    super.key,
    required this.onVoiceNote,
    required this.strings,
    this.onMyListTap,
    this.onOrdersTap,
    this.onUdhaarTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.yugmaTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: YugmaSpacing.s4,
        vertical: YugmaSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: theme.shopSurface,
        border: Border(
          top: BorderSide(color: theme.shopDivider, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shopAccent.withValues(alpha: 0.15),
            blurRadius: 0,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Mini face frame with status dot
          Stack(
            children: [
              const ShopkeeperFaceFrame(size: 44),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D5C2A), // success green
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.shopSurface,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: YugmaSpacing.s3),
          // Name + status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  theme.ownerName,
                  style: TextStyle(
                    fontFamily: theme.fontFamilyDevanagariDisplay,
                    fontSize: theme.isElderTier ? 19 : 17,
                    color: theme.shopPrimary,
                    height: YugmaLineHeights.tight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.presenceStatusAvailable,
                  style: TextStyle(
                    fontFamily: theme.fontFamilyDevanagariBody,
                    fontSize: theme.isElderTier ? 13 : 12,
                    color: theme.shopTextMuted,
                  ),
                ),
              ],
            ),
          ),
          // Navigation targets â€” "My List" and "My Orders"
          if (onMyListTap != null)
            _DockNavButton(
              icon: Icons.list_alt_rounded,
              onTap: onMyListTap!,
              theme: theme,
            ),
          if (onOrdersTap != null)
            _DockNavButton(
              icon: Icons.receipt_long_rounded,
              onTap: onOrdersTap!,
              theme: theme,
            ),
          if (onUdhaarTap != null)
            _DockNavButton(
              icon: Icons.account_balance_wallet_outlined,
              onTap: onUdhaarTap!,
              theme: theme,
            ),
          if (onMyListTap != null || onOrdersTap != null || onUdhaarTap != null)
            const SizedBox(width: YugmaSpacing.s2),
          // Voice note quick-play button
          Material(
            color: theme.shopAccent,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                HapticFeedback.lightImpact();
                onVoiceNote();
              },
              child: SizedBox(
                width: theme.tapTargetMin * 0.83,
                height: theme.tapTargetMin * 0.83,
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: theme.shopPrimaryDeep,
                  size: theme.isElderTier ? 22 : 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact icon button for dock navigation targets.
class _DockNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final YugmaThemeExtension theme;

  const _DockNavButton({
    required this.icon,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final size = theme.tapTargetMin * 0.83;
    return Padding(
      padding: const EdgeInsets.only(right: YugmaSpacing.s1),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: theme.shopTextSecondary,
            size: theme.isElderTier ? 22 : 18,
          ),
        ),
      ),
    );
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter --version; flutter analyze' in C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app
2026-05-08T21:43:44.124928Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.6 seconds
Output:
command timed out after 120628 milliseconds

 exited 124 in 120628ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart -TotalCount 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1592ms:
// =============================================================================
// PresenceToggleScreen â€” B1.9 AC #3: shopkeeper toggles presence status.
//
// 4 states: available / away / busy_with_customer / at_event
// Each has a Devanagari message + optional return time.
// B1.10 AC #4: record away voice note from here.
// =============================================================================

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import '../../main.dart';
import '../voice/voice_recorder_widget.dart';

/// Presence status options per B1.9 AC #1.
enum PresenceStatus {
  available(Icons.storefront),
  away(Icons.directions_walk),
  busyWithCustomer(Icons.people),
  atEvent(Icons.celebration);

  const PresenceStatus(this.icon);
  final IconData icon;

  /// Resolve the display label from AppStrings (D-2 locale-aware).
  String label(AppStrings strings) => switch (this) {
        available => strings.presenceAtShop,
        away => strings.presenceAway,
        busyWithCustomer => strings.presenceBusyWithCustomer,
        atEvent => strings.presenceAtEvent,
      };
}

/// B1.9 â€” Presence status toggle screen.
class PresenceToggleScreen extends ConsumerStatefulWidget {
  const PresenceToggleScreen({super.key});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/auth/role_gate.dart -TotalCount 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1476ms:
// =============================================================================
// RoleGate â€” S4.2: role-based UI gating for the shopkeeper ops app.
//
// Wraps any widget and shows/hides it based on the current operator's
// permissions. Uses the Operator from OpsAuthState.
//
// AC #2: UI rendered conditionally based on role.
//   - bhaiya: full access
//   - beta: inventory, orders, chat, curation; no operator management/theme
//   - munshi: orders read-only, udhaar, payments; no inventory, no chat
// AC edge #3: role changes mid-session â†’ refreshes on next screen mount.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'auth_controller.dart';

/// Current operator provider â€” derived from auth state.
/// Returns null if not signed in or not authorized.
final currentOperatorProvider = Provider<Operator?>((ref) {
  final authAsync = ref.watch(opsAuthControllerProvider);
  return authAsync.valueOrNull?.operator;
});

/// Whether the current operator has a specific permission.
/// Returns false if not signed in.
bool hasPermission(Operator? op, OperatorPermission permission) {
  if (op == null) return false;
  return switch (permission) {
    OperatorPermission.editInventory => op.permissions.canEditInventory,
    OperatorPermission.approveDiscounts => op.permissions.canApproveDiscounts,
    OperatorPermission.recordUdhaar => op.permissions.canRecordUdhaar,
    OperatorPermission.deleteOrders => op.permissions.canDeleteOrders,
    OperatorPermission.manageOperators => op.permissions.canManageOperators,
  };
}

/// Permission enum for type-safe gating.
enum OperatorPermission {
  editInventory,
  approveDiscounts,
  recordUdhaar,
  deleteOrders,
  manageOperators,
}

/// Widget that shows its child only if the current operator has the
/// required permission. Shows [fallback] (or nothing) otherwise.
class RoleGate extends ConsumerWidget {
  const RoleGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  final OperatorPermission permission;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = ref.watch(currentOperatorProvider);
    if (hasPermission(op, permission)) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget that shows its child only if the current operator has
/// the bhaiya role. Used for bhaiya-exclusive screens.
class BhaiyaOnlyGate extends ConsumerWidget {
  const BhaiyaOnlyGate({
    super.key,
    required this.child,
    this.fallback,
  });

  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = ref.watch(currentOperatorProvider);
    if (op?.isBhaiya == true) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget that shows its child only if the current operator's role
/// is in the allowed set.
class RoleSetGate extends ConsumerWidget {
  const RoleSetGate({
    super.key,
    required this.allowedRoles,
    required this.child,
    this.fallback,
  });

  final Set<OperatorRole> allowedRoles;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = ref.watch(currentOperatorProvider);
    if (op != null && allowedRoles.contains(op.role)) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/src/layouts/BaseLayout.astro -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2624ms:
---
// Base layout for all marketing pages.
// Per M5.1 AC #2: <100KB initial bundle including subset Devanagari font.
// Per Constraint 4: 5 fonts only â€” Tiro Devanagari Hindi, Mukta, Fraunces,
// EB Garamond, DM Mono.
//
// Design system: Workshop Almanac v1.1
// Aesthetic: Artisan Industrial â€” warm family shopkeeper meets honest iron.
interface Props {
  title: string;
  description?: string;
}

const { title, description = '' } = Astro.props;
---

<!doctype html>
<html lang="hi">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="description" content={description} />
    <title>{title}</title>

    <!--
      Self-hosted Constraint 4 fonts (DPDP Â§6: no third-party fetch leaks
      visitor IP to Google Fonts CDN). Subset woff2 files are generated
      by tools/generate_devanagari_subset.sh + tools/generate_latin_subset.sh
      and copied to public/fonts/ at A4 time. Long-lived cache headers are
      set in firebase.json so the browser revalidates only when the file
      hash changes.
    -->
    <style is:global>
      @font-face {
        font-family: 'Tiro Devanagari Hindi';
        font-style: normal;
        font-weight: 400;
        font-display: swap;
        src: url('/fonts/TiroDevanagariHindi-Regular.woff2') format('woff2');
      }
      @font-face {
        font-family: 'Mukta';
        font-style: normal;
        font-weight: 400;
        font-display: swap;
        src: url('/fonts/Mukta-Regular.woff2') format('woff2');
      }
      @font-face {
        font-family: 'Mukta';
        font-style: normal;
        font-weight: 500;
        font-display: swap;
        src: url('/fonts/Mukta-Medium.woff2') format('woff2');
      }
      @font-face {
        font-family: 'Fraunces';
        font-style: normal;
        font-weight: 400;
        font-display: swap;
        src: url('/fonts/Fraunces-Regular.woff2') format('woff2');
      }
      @font-face {
        font-family: 'Fraunces';
        font-style: normal;
        font-weight: 500;
        font-display: swap;
        src: url('/fonts/Fraunces-Medium.woff2') format('woff2');
      }
      @font-face {
        font-family: 'EB Garamond';
        font-style: normal;
        font-weight: 400;
        font-display: swap;
        src: url('/fonts/EBGaramond-Regular.woff2') format('woff2');
      }
      @font-face {
        font-family: 'DM Mono';
        font-style: normal;
        font-weight: 400;
        font-display: swap;
        src: url('/fonts/DMMono-Regular.woff2') format('woff2');
      }
    </style>

    <style is:global>
      /* ================================================================
       * Yugma Dukaan Marketing â€” Workshop Almanac Design System
       *
       * Aesthetic: Artisan Industrial
       * "A hand-bound 1960s North Indian shop ledger meets polished
       *  sheesham wood, with the honest weight of iron and steel."
       * ================================================================ */

      :root {
        /* â”€â”€ Workshop Almanac Color Tokens (ADR-003) â”€â”€ */
        --color-primary: #6B3410;
        --color-primary-deep: #4A2308;
        --color-secondary: #8B4513;
        --color-accent: #B8860B;
        --color-accent-glow: #D4A547;
        --color-background: #FAF3E7;
        --color-bg-warmer: #F5EBD7;
        --color-surface: #FFFAF0;
        --color-text-primary: #1F1611;
        --color-text-secondary: #5C4A3A;
        --color-text-muted: #8B7A6B;
        --color-text-on-primary: #FAF3E7;
        --color-divider: rgba(107, 52, 16, 0.12);
        --color-divider-solid: #E8DFD2;

        /* â”€â”€ Font families (Constraint 4: 5 only) â”€â”€ */
        --font-deva-display: 'Tiro Devanagari Hindi', serif;
        --font-deva-body: 'Mukta', sans-serif;
        --font-en-display: 'Fraunces', serif;
        --font-en-body: 'EB Garamond', serif;
        --font-mono: 'DM Mono', monospace;

        /* â”€â”€ Spacing â”€â”€ */
        --s1: 4px;
        --s2: 8px;
        --s3: 12px;
        --s4: 16px;
        --s5: 20px;
        --s6: 24px;
        --s8: 32px;
        --s10: 40px;
        --s12: 48px;
        --s16: 64px;

        /* â”€â”€ Shadows (warm, never gray) â”€â”€ */
        --shadow-card: 0 2px 8px rgba(74, 35, 8, 0.10);
        --shadow-card-hover: 0 4px 16px rgba(74, 35, 8, 0.18);
        --shadow-hero: 0 4px 24px rgba(0, 0, 0, 0.3);
      }

      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }

      html {
        scroll-behavior: smooth;
        max-width: 100%;
      }

      body {
        font-family: var(--font-deva-body);
        background-color: var(--color-background);
        color: var(--color-text-primary);
        line-height: 1.6;
        -webkit-font-smoothing: antialiased;
        max-width: 100%;
        overflow-x: hidden;
      }

      a {
        color: var(--color-primary);
        text-decoration: none;
      }

      img {
        max-width: 100%;
        height: auto;
      }

      /* â”€â”€ Button system (48px min touch target) â”€â”€ */
      .btn {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: var(--s2);
        min-height: 48px;
        padding: var(--s3) var(--s6);
        border-radius: 8px;
        font-family: var(--font-deva-body);
        font-size: 1rem;
        font-weight: 600;
        cursor: pointer;
        border: none;
        transition: all 0.2s ease;
        text-decoration: none;
        max-width: 100%;
        text-align: center;
        white-space: normal;
        overflow-wrap: anywhere;
      }

      .btn:hover { opacity: 0.92; transform: translateY(-1px); }
      .btn:active { transform: translateY(0); }

      .btn-primary {
        background-color: var(--color-primary);
        color: var(--color-text-on-primary);
      }

      .btn-accent {
        background-color: var(--color-accent);
        color: var(--color-text-on-primary);
      }

      .btn-outline {
        background-color: transparent;
        border: 2px solid var(--color-primary);
        color: var(--color-primary);
      }

      .btn-outline:hover {
        background-color: var(--color-primary);
        color: var(--color-text-on-primary);
      }

      .btn-whatsapp {
        background-color: #25D366;
        color: #fff;
      }

      .btn-whatsapp:hover {
        background-color: #1DA851;
      }

      /* â”€â”€ Section system â”€â”€ */
      .section {
        padding: var(--s12) var(--s4);
      }

      .section-inner {
        width: 100%;
        max-width: 900px;
        margin: 0 auto;
        min-width: 0;
      }

      .section-title {
        font-family: var(--font-deva-display);
        font-size: 1.75rem;
        font-weight: 400;
        color: var(--color-text-primary);
        margin-bottom: var(--s2);
      }

      .section-subtitle {
        font-family: var(--font-en-display);
        font-size: 0.9rem;
        font-weight: 400;
        font-style: italic;
        color: var(--color-text-muted);
        margin-bottom: var(--s8);
      }

      /* â”€â”€ Brass divider â”€â”€ */
      .brass-divider {
        width: 60px;
        height: 2px;
        background: linear-gradient(90deg, var(--color-accent), var(--color-accent-glow), var(--color-accent));
        margin: var(--s6) auto;
        border: none;
      }

      /* â”€â”€ Responsive â”€â”€ */

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/udhaar_ledger_patch.dart -TotalCount 180; Get-Content firestore.rules -TotalCount 380 | Select-Object -Skip 338 -First 45' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1358ms:
// =============================================================================
// UdhaarLedger patches â€” partition discipline for UdhaarLedger writes.
//
// Per PRD Standing Rule 11: UdhaarLedger is operator-write-only from the
// client side. Customers have read access but NEVER write. This is
// consistent with the ADR-010 posture that udhaar is a shopkeeper-initiated
// accounting mirror, not a customer-facing lending instrument.
//
// So there is only ONE client-side patch class: `UdhaarLedgerOperatorPatch`.
// The `UdhaarLedgerSystemPatch` is used by the `sendUdhaarReminder` Cloud
// Function (Fn 3) to increment `reminderCountLifetime` safely.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'udhaar_ledger_patch.freezed.dart';

/// Operator-owned writes on an udhaar ledger entry.
///
/// Forbidden fields (ADR-010, rule-enforced): interest, interestRate,
/// overdueFee, dueDate, lendingTerms, borrowerObligation, defaultStatus,
/// collectionAttempt. Attempting to include any of these in the Firestore
/// payload will be rejected at the rule layer â€” the client-side type
/// system simply doesn't expose them.
@freezed
class UdhaarLedgerOperatorPatch with _$UdhaarLedgerOperatorPatch {
  const factory UdhaarLedgerOperatorPatch({
    int? runningBalance,
    DateTime? acknowledgedAt,
    DateTime? closedAt,
    bool? reminderOptInByBhaiya,
    int? reminderCadenceDays,
  }) = _UdhaarLedgerOperatorPatch;

  const UdhaarLedgerOperatorPatch._();

  /// Converts to a Firestore-ready map.
  ///
  /// Throws [ArgumentError] if `reminderCadenceDays` is outside [7, 30]
  /// per PRD S4.10 AC #9.
  Map<String, Object?> toFirestoreMap() {
    if (reminderCadenceDays != null) {
      if (reminderCadenceDays! < 7 || reminderCadenceDays! > 30) {
        throw ArgumentError(
          'reminderCadenceDays must be in [7, 30], got $reminderCadenceDays',
        );
      }
    }

    final out = <String, Object?>{};
    if (runningBalance != null) out['runningBalance'] = runningBalance;
    if (acknowledgedAt != null) out['acknowledgedAt'] = acknowledgedAt;
    if (closedAt != null) out['closedAt'] = closedAt;
    if (reminderOptInByBhaiya != null) {
      out['reminderOptInByBhaiya'] = reminderOptInByBhaiya;
    }
    if (reminderCadenceDays != null) {
      out['reminderCadenceDays'] = reminderCadenceDays;
    }
    return out;
  }
}

/// System-owned writes â€” used by the `sendUdhaarReminder` Cloud Function
/// (SAD Â§7 Fn 3) to increment `reminderCountLifetime` after successfully
/// dispatching a reminder. Not exposed to any client app.
@freezed
class UdhaarLedgerSystemPatch with _$UdhaarLedgerSystemPatch {
  const factory UdhaarLedgerSystemPatch({
    int? reminderCountLifetime,
    DateTime? lastReminderAt,
  }) = _UdhaarLedgerSystemPatch;

  const UdhaarLedgerSystemPatch._();

  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (reminderCountLifetime != null) {
      if (reminderCountLifetime! > 3) {
        throw ArgumentError(
          'reminderCountLifetime is capped at 3 per S4.10 AC #8, '
          'got $reminderCountLifetime',
        );
      }
      out['reminderCountLifetime'] = reminderCountLifetime;
    }
    if (lastReminderAt != null) out['lastReminderAt'] = lastReminderAt;
    return out;
  }
}
      // can assert the forbidden-field guard works from day one. Writes
      // freeze automatically when shopLifecycle != 'active' per ADR-013.
      match /udhaarLedger/{ledgerId} {
        // Read: operator sees all; customer sees only own ledgers.
        allow read: if isSignedIn()
                    && (isShopOperator(shopId)
                        || resource.data.customerId == request.auth.uid);
        allow create: if isShopOperator(shopId)
                      && shopIdMatches(shopId)
                      && !hasForbiddenUdhaarFields(request.resource.data)
                      && shopIsWritable(shopId);
        // Update: operator only + forbidden vocabulary + RBI reminder caps.
        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
        // reminderCadenceDays must be 7â€“30 per PRD S4.10 AC #9.
        // DI005 fix: guard checks with field existence to avoid null comparison
        // failures on ledgers created without these optional fields.
        allow update: if isShopOperator(shopId)
                      && shopIdMatches(shopId)
                      && !hasForbiddenUdhaarFields(request.resource.data)
                      && shopIsWritable(shopId)
                      && (!('reminderCountLifetime' in request.resource.data)
                          || request.resource.data.reminderCountLifetime <= 3)
                      && (!('reminderCadenceDays' in request.resource.data)
                          || (request.resource.data.reminderCadenceDays >= 7
                              && request.resource.data.reminderCadenceDays <= 30));
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // v1.0.4 patch â€” feedback sub-collection (SAD Â§6 + S4.17 NPS + burnout)
      // ---------------------------------------------------------------------
      // Customers create their own customer_nps / customer_csat documents.
      // Operators create their own shopkeeper_burnout_self_report /
      // shopkeeper_usage_sample documents. All feedback is immutable after
      // create â€” no update, no delete. Reads: operators see everything in
      // their shop; customers see only their own submissions.

      match /feedback/{feedbackId} {
        allow read: if isSignedIn()
                    && (isShopOperator(shopId)
                        || (resource.data.authorUid == request.auth.uid
                            && resource.data.authorRole == 'customer'));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart -TotalCount 380' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1521ms:
// =============================================================================
// ShopkeeperChatController â€” Riverpod controller for shopkeeper-side chat.
//
// Per S4.8:
//   AC #1: Chat screen with text input + voice note button (voice deferred)
//   AC #2: Text messages sent as authorRole: "bhaiya" (or beta/munshi)
//   AC #4: Price proposal sending for a specific line item
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadOperatorPatch ONLY
//   - Message documents written directly (immutable after create per SAD Â§6)
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'package:shopkeeper_app/features/auth/role_gate.dart';
import 'package:shopkeeper_app/main.dart';

/// State for the shopkeeper chat screen.
class ShopkeeperChatState {
  const ShopkeeperChatState({
    required this.messages,
    required this.pendingMessageIds,
    this.isLoadingOlder = false,
    this.hasOlderMessages = true,
  });

  final List<Message> messages;
  final Set<String> pendingMessageIds;
  final bool isLoadingOlder;
  final bool hasOlderMessages;

  ShopkeeperChatState copyWith({
    List<Message>? messages,
    Set<String>? pendingMessageIds,
    bool? isLoadingOlder,
    bool? hasOlderMessages,
  }) {
    return ShopkeeperChatState(
      messages: messages ?? this.messages,
      pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
    );
  }
}

/// Family provider â€” one controller per projectId.
final shopkeeperChatControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ShopkeeperChatController, ShopkeeperChatState, String>(
  ShopkeeperChatController.new,
);

class ShopkeeperChatController
    extends AutoDisposeFamilyAsyncNotifier<ShopkeeperChatState, String> {
  static final Logger _log = Logger('ShopkeeperChatController');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;

  String get _projectId => arg;

  /// Map operator role to message author role.
  /// Falls back to bhaiya if operator data is unavailable (defensive).
  MessageAuthorRole get _authorRole {
    final op = ref.read(currentOperatorProvider);
    if (op == null) return MessageAuthorRole.bhaiya;
    return switch (op.role) {
      OperatorRole.bhaiya => MessageAuthorRole.bhaiya,
      OperatorRole.beta => MessageAuthorRole.beta,
      OperatorRole.munshi => MessageAuthorRole.munshi,
    };
  }

  /// String representation for Firestore document writes.
  String get _authorRoleString {
    final op = ref.read(currentOperatorProvider);
    if (op == null) return 'bhaiya';
    return op.role.name; // 'bhaiya', 'beta', 'munshi' â€” matches @JsonValue
  }

  @override
  Future<ShopkeeperChatState> build(String arg) async {
    ref.onDispose(() {
      _messagesSub?.cancel();
    });

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    // Start real-time listener.
    _startMessageListener(firestore, shopId);

    // Fetch initial messages.
    final messages = await _fetchMessages(firestore, shopId);

    // Phase 7a r6 (Codex r6 #1): reset the shopkeeper-side unread counter
    // on chat open. The Phase 7a updateMessagePreview Cloud Function
    // increments `chatThreads/{threadId}.unreadCountForShopkeeper` on
    // customer messages; without this reset the badge grows unboundedly
    // because the counter is never cleared anywhere else. Symmetric with
    // the customer-side reset that ChatScreen drives via
    // ChatThreadParticipantPatch(unreadCountForCustomer: 0).
    //
    // Wrapped in try/catch so a transient failure (network blip, rule
    // change in flight) does NOT block the chat from opening. The next
    // open attempt is idempotent and will succeed.
    try {
      final chatThreadRepo = ChatThreadRepo(
        firestore: firestore,
        shopIdProvider: ref.read(shopIdProviderProvider),
      );
      await chatThreadRepo.applyOperatorPatch(
        arg, // projectId == threadId per PRD P2.4 (1:1 chat per project)
        const ChatThreadOperatorPatch(unreadCountForShopkeeper: 0),
      );
    } catch (e, stack) {
      // Never block chat open. Log via the package logger if it surfaces;
      // operator can re-open the chat to retry.
      // ignore: avoid_print
      print('shopkeeper_chat_controller: unread reset failed: $e\n$stack');
    }

    return ShopkeeperChatState(
      messages: messages,
      pendingMessageIds: const {},
      hasOlderMessages: messages.length >= 20,
    );
  }

  /// Send a text message as shopkeeper (bhaiya role).
  Future<void> sendText(String text) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final user = authProvider.currentUser;
    if (user == null) return;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    // Optimistic message.
    final optimistic = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: _authorRole,
      type: MessageType.text,
      sentAt: now,
      textBody: text,
    );

    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimistic],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': _authorRoleString,
        'type': 'text',
        'sentAt': FieldValue.serverTimestamp(),
        'textBody': text,
        'readByUids': <String>[],
      });

      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
    } catch (e) {
      _log.warning('sendText failed: $e');
    }
  }

  /// Send a price proposal for a specific line item (C3.3 AC #2 + S4.8 AC #4).
  Future<void> sendPriceProposal({
    required String lineItemId,
    required int proposedPrice,
    required String skuName,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final user = authProvider.currentUser;
    if (user == null) return;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    final optimistic = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: _authorRole,
      type: MessageType.priceProposal,
      sentAt: now,
      proposedPrice: proposedPrice,
      lineItemId: lineItemId,
    );

    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimistic],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': _authorRoleString,
        'type': 'price_proposal',
        'sentAt': FieldValue.serverTimestamp(),
        'proposedPrice': proposedPrice,
        'lineItemId': lineItemId,
        'readByUids': <String>[],
      });

      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
      _log.info(
          'price proposal sent: lineItem=$lineItemId price=$proposedPrice');
    } catch (e) {
      _log.warning('sendPriceProposal failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<Message>> _fetchMessages(
    FirebaseFirestore firestore,
    String shopId,
  ) async {
    final snap = await firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20)
        .get();

    return snap.docs.map((doc) {
      final raw = doc.data();
      return Message.fromJson(<String, dynamic>{
        ...raw,
        'messageId': doc.id,
        'sentAt': _normalizeTimestamp(raw['sentAt']),
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  /// CR #1: normalize Firestore Timestamp â†’ ISO8601 for Freezed.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }

  void _startMessageListener(
    FirebaseFirestore firestore,
    String shopId,
  ) {
    _messagesSub?.cancel();
    _messagesSub = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt')
        .limitToLast(20)
        .snapshots()
        .listen((snap) {
      final messages = snap.docs.map((doc) {
        final raw = doc.data();
        return Message.fromJson(<String, dynamic>{
          ...raw,
          'messageId': doc.id,
          'sentAt': _normalizeTimestamp(raw['sentAt']),
        });
      }).toList();

      final current = state.valueOrNull;
      if (current == null) return;

      final confirmedIds = messages.map((m) => m.messageId).toSet();
      final newPending = current.pendingMessageIds
          .where((id) => !confirmedIds.contains(id))
          .toSet();
      final pendingMessages = current.messages
          .where((m) => newPending.contains(m.messageId))
          .toList();

      state = AsyncData(current.copyWith(
        messages: [...messages, ...pendingMessages],
        pendingMessageIds: newPending,
      ));
    });
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/pubspec.yaml -TotalCount 120; Get-Content apps/customer_app/pubspec.yaml -TotalCount 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1416ms:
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
  # Constraint 4 fonts declared in packages/lib_core/pubspec.yaml.
  # See customer_app/pubspec.yaml for Phase B font-namespace sweep note.

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports
  # the Element2 API introduced in analyzer 7.x.
  analyzer_plugin: ^0.13.0
  # Pin record to 5.1.2 to prevent pub upgrading to a version whose
  # platform interface adds startStream â€” record_linux@0.7.2 (the latest)
  # doesn't implement it, causing Dart compile errors even on Android builds.
  record: 5.1.2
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
  # Constraint 4 fonts are declared in packages/lib_core/pubspec.yaml.
  # YugmaThemeExtension TextStyle getters use package: 'lib_core' and cover
  # all primary display surfaces. Direct TextStyle usages elsewhere must also
  # specify package: 'lib_core' â€” Phase B sweep item (see docs/reviews/
  # codex-phase-A-prod-readiness-r15.md P2-2).

dependency_overrides:
  # analyzer_plugin 0.12.x is incompatible with analyzer 7.6.0
  # (used by CI runner Flutter 3.41.8). Force 0.13.x which supports

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"addSku\\(|draftControllerProvider\" -n apps/customer_app packages/lib_core | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1561ms:
apps/customer_app\test\features\auth\dpdp_consent_test.dart:114:          draftControllerProvider.overrideWith(_StubDraftController.new),
apps/customer_app\test\features\auth\dpdp_consent_test.dart:323:  Future<bool> addSku(InventorySku sku) async => false;
apps/customer_app\lib\routes\router.dart:295:                        ref.read(draftControllerProvider).valueOrNull;
apps/customer_app\lib\routes\router.dart:304:                        ref.read(draftControllerProvider).valueOrNull;
apps/customer_app\lib\routes\router.dart:578:                                .read(draftControllerProvider.notifier)
apps/customer_app\lib\routes\router.dart:579:                                .addSku(sku);
apps/customer_app\lib\routes\router.dart:587:                                .read(draftControllerProvider)
apps/customer_app\lib\routes\router.dart:594:                                  .read(draftControllerProvider.notifier)
apps/customer_app\lib\routes\router.dart:595:                                  .addSku(sku);
apps/customer_app\lib\features\chat\chat_controller.dart:254:  /// CR #8: invalidates draftControllerProvider after success.
apps/customer_app\lib\features\chat\chat_controller.dart:372:      ref.invalidate(draftControllerProvider);
apps/customer_app\lib\features\chat\customer_chat_screen.dart:122:        final draftState = ref.watch(draftControllerProvider).valueOrNull;
apps/customer_app\lib\features\project\commit_screen.dart:154:    final draftAsync = ref.watch(draftControllerProvider);
apps/customer_app\lib\features\project\draft_controller.dart:62:final draftControllerProvider =
apps/customer_app\lib\features\project\draft_controller.dart:125:  Future<bool> addSku(InventorySku sku) async {
apps/customer_app\lib\features\project\draft_list_screen.dart:45:    final draftAsync = ref.watch(draftControllerProvider);
apps/customer_app\lib\features\project\draft_list_screen.dart:166:                      .read(draftControllerProvider.notifier)
apps/customer_app\lib\features\project\draft_list_screen.dart:181:                              .read(draftControllerProvider.notifier)
apps/customer_app\lib\features\project\draft_list_screen.dart:194:                        .read(draftControllerProvider.notifier)
apps/customer_app\lib\features\project\draft_list_screen.dart:237:                        .read(draftControllerProvider.notifier)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/routes/router.dart -TotalCount 640 | Select-Object -Skip 540 -First 80; Get-Content apps/customer_app/lib/features/project/draft_list_screen.dart -TotalCount 270 | Select-Object -Skip 150 -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1601ms:
                key: state.pageKey,
                child: Consumer(
                  builder: (ctx, innerRef, _) {
                    final skuAsync = innerRef.watch(skuByIdProvider(skuId));
                    final theme = context.yugmaTheme;

                    return skuAsync.when(
                      loading: () => Center(
                        child: CircularProgressIndicator(
                          color: theme.shopAccent,
                        ),
                      ),
                      error: (e, _) => Center(child: Text('$e')),
                      data: (sku) {
                        if (sku == null) {
                          return Center(
                            child: Text(
                              data.strings.emptyShortlistNotYetCurated,
                              style: theme.bodyDeva,
                            ),
                          );
                        }
                        final goldenHourUrl = sku.fallbackPhotoUrls.isNotEmpty
                            ? sku.fallbackPhotoUrls.first
                            : '';
                        final workingUrl = sku.fallbackPhotoUrls.length > 1
                            ? sku.fallbackPhotoUrls[1]
                            : null;

                        return SkuDetailCard(
                          sku: sku,
                          strings: data.strings,
                          goldenHourPhotoUrl: goldenHourUrl,
                          workingLightPhotoUrl: workingUrl,
                          onAddToList: () async {
                            HapticFeedback.lightImpact();
                            await innerRef
                                .read(draftControllerProvider.notifier)
                                .addSku(sku);
                            if (context.mounted) {
                              context.push('/draft');
                            }
                          },
                          onTalkToBhaiya: () async {
                            HapticFeedback.lightImpact();
                            final draft = innerRef
                                .read(draftControllerProvider)
                                .valueOrNull;
                            final projectId = draft?.projectId;
                            if (projectId != null) {
                              context.push('/project/$projectId/chat');
                            } else {
                              await innerRef
                                  .read(draftControllerProvider.notifier)
                                  .addSku(sku);
                              if (context.mounted) {
                                context.push('/draft');
                              }
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
          // P2.4 + P2.5 â€” Chat thread screen
          GoRoute(
            path: '/project/:id/chat',
            pageBuilder: (context, state) {
              final data = onboarding.valueOrNull;
              if (data == null) {
                return _buildTransitionPage(
                    key: state.pageKey, child: const SplashScreen());
              }

              final projectId = state.pathParameters['id'];
              if (projectId == null) {
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: YugmaSpacing.s4),
                  color: theme.shopCommit.withValues(alpha: 0.15),
                  child: Icon(
                    Icons.delete_outline,
                    color: theme.shopCommit,
                    semanticLabel: 'Remove item',
                  ),
                ),
                onDismissed: (_) {
                  HapticFeedback.mediumImpact();
                  final removedItem = item;
                  ref
                      .read(draftControllerProvider.notifier)
                      .removeLineItem(removedItem.lineItemId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        strings.draftItemRemoved(removedItem.skuName),
                      ),
                      action: SnackBarAction(
                        label: strings.draftUndoRemove,
                        onPressed: () {
                          // Re-add the removed item via addSku is not
                          // perfect (generates new lineItemId), but
                          // preserves the undo UX. A full undo would
                          // require caching the old state.
                          ref
                              .read(draftControllerProvider.notifier)
                              .undoRemoveLineItem(removedItem);
                        },
                      ),
                    ),
                  );
                },
                child: _DraftLineItemTile(
                  item: item,
                  theme: theme,
                  strings: strings,
                  onRemove: () {
                    ref
                        .read(draftControllerProvider.notifier)
                        .removeLineItem(item.lineItemId);
                  },
                  onQuantityChanged: (qty) async {
                    // C3.2 Edge #3: qty > 10 confirmation prompt.
                    if (qty > 10) {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(
                            strings.draftQtyHighTitle,
                            style: theme.h2Deva,
                          ),
                          content: Text(
                            strings.draftQtyHighBody(qty, item.skuName),
                            style: theme.bodyDeva,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text(
                                strings.draftQtyHighCancel,
                                style: TextStyle(
                                  fontFamily: theme.fontFamilyDevanagariBody,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text(
                                strings.draftQtyHighConfirm,
                                style: TextStyle(
                                  fontFamily: theme.fontFamilyDevanagariBody,
                                  color: theme.shopPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true) return;
                    }
                    ref
                        .read(draftControllerProvider.notifier)
                        .updateQuantity(item.lineItemId, qty);
                  },
                ),
              );
            },
          ),
        ),
        // Bottom action bar
        _buildBottomBar(context, ref, theme, draftState),
      ],
    );
  }


codex
The patch introduces data/state races in draft creation and can activate legacy shortlist documents without required schema fields, breaking customer catalog reads. These are user-visible correctness issues that should be fixed before merging.

Full review comments:

- [P2] Avoid rebuilding draft state inside addSku — C:/Alok/Business Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart:264-265
  When `addSku` is invoked before `draftControllerProvider` has finished its initial load (the SKU detail route only reads the notifier, so this can happen on a cold tap), this calls `build()` a second time instead of awaiting the provider's in-flight future. That duplicate/stale load can race with the Riverpod-owned build or with another quick tap, so both calls can see `project == null` and create separate draft projects, or the original build can overwrite the state set by `_createDraftProject`. Serialize/await the existing initialization before adding.

- [P2] Backfill createdAt when upgrading shortlist docs — C:/Alok/Business Projects/Almira-Project/apps/shopkeeper_app/lib/features/curation/curation_screen.dart:451-453
  For shortlist documents that already exist from the previous save path, `createdAt` is absent because the old payload only wrote `occasionTag`, `skuIds`, and `updatedAt`. This branch now marks those existing docs `isActive: true` but does not add `createdAt`, so the customer app's `CuratedShortlistRepo.listAll()` starts returning them and then `CuratedShortlist.fromJson` throws on the missing required `createdAt`. Treat an existing doc with no `createdAt` like a new doc when building this payload.
2026-05-08T21:46:36.815744Z ERROR codex_core::session: failed to record rollout items: thread 019e0985-17b0-7773-91ed-425503010cd2 not found
2026-05-08T21:46:37.441613Z ERROR codex_core::session: failed to record rollout items: thread 019e0985-1598-7150-af99-2852c0446c2a not found
The patch introduces data/state races in draft creation and can activate legacy shortlist documents without required schema fields, breaking customer catalog reads. These are user-visible correctness issues that should be fixed before merging.

Full review comments:

- [P2] Avoid rebuilding draft state inside addSku — C:/Alok/Business Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart:264-265
  When `addSku` is invoked before `draftControllerProvider` has finished its initial load (the SKU detail route only reads the notifier, so this can happen on a cold tap), this calls `build()` a second time instead of awaiting the provider's in-flight future. That duplicate/stale load can race with the Riverpod-owned build or with another quick tap, so both calls can see `project == null` and create separate draft projects, or the original build can overwrite the state set by `_createDraftProject`. Serialize/await the existing initialization before adding.

- [P2] Backfill createdAt when upgrading shortlist docs — C:/Alok/Business Projects/Almira-Project/apps/shopkeeper_app/lib/features/curation/curation_screen.dart:451-453
  For shortlist documents that already exist from the previous save path, `createdAt` is absent because the old payload only wrote `occasionTag`, `skuIds`, and `updatedAt`. This branch now marks those existing docs `isActive: true` but does not add `createdAt`, so the customer app's `CuratedShortlistRepo.listAll()` starts returning them and then `CuratedShortlist.fromJson` throws on the missing required `createdAt`. Treat an existing doc with no `createdAt` like a new doc when building this payload.
