OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5d7-fbe4-7e73-9743-e2a6652886d8
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 375ms:
diff --git a/.remember/remember.md b/.remember/remember.md
index 2358bf5..68f5fb1 100644
--- a/.remember/remember.md
+++ b/.remember/remember.md
@@ -1,3 +1,17 @@
+# .remember Index
+
+## Compact memory layer (created 2026-04-29)
+
+| File | What it contains |
+|---|---|
+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI workflows, Cloud Functions |
+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, shopkeeper app, marketing site; remaining 5 stories |
+| [ui-quality-bar.md](ui-quality-bar.md) | Typography lock, color rules, screen-state requirements, anti-patterns |
+| [recovery-status.md](recovery-status.md) | Build/test/visual health, integration risks, priority fixes before prod |
+| [ai-workflow.md](ai-workflow.md) | Session protocol, vertical-slice-first, story execution, Codex gate, skill-creation criteria |
+
+---
+
 # Handoff
 
 ## State
diff --git a/firestore.rules b/firestore.rules
index 937ca06..6db7902 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -33,8 +33,17 @@ service cloud.firestore {
       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
     }
 
+    // Phase 5B: defensive read of the shopId custom claim.
+    //
+    // Firestore rules `Map.foo` member-access THROWS when the key is absent
+    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
+    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
+    // /projects create rule is documented as allowing them. Returning null
+    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
+    // anonymous users instead of erroring and forcing the rule into deny.
+    // No behavior change for authenticated callers (operator + phone-OTP).
     function callerShopId() {
-      return request.auth.token.shopId;
+      return request.auth.token.get('shopId', null);
     }
 
     function callerRole() {
@@ -401,11 +410,40 @@ service cloud.firestore {
         // authenticated users from another shop are blocked.
         // shopIsWritable intentionally omitted to avoid an extra read that
         // can fail for anonymous users who lack the shopId claim.
+        //
+        // Phase 5B hardening (PR #4):
+        //   1. customerId == auth.uid   — closes the customerUid/customerId
+        //      mismatch attack via REST API where one identity field bypassed
+        //      the partition check while the other tagged the doc to a victim.
+        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
+        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
+        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
+        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
+        //      upiTransactionId cannot be pre-set at create — they belong to
+        //      operator-update or system-patch flows.
+        //   3. amountReceivedByShop IS allowed at create but constrained to
+        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
+        //      non-zero value at create is money-state pre-pollution and is
+        //      rejected; the Triple Zero invariant remains enforced at the
+        //      paid/closed state transitions in `allow update` below.
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && callerShopMatchesOrUnset(shopId)
                       && request.resource.data.customerUid == request.auth.uid
-                      && request.resource.data.state == 'draft';
+                      && request.resource.data.customerId == request.auth.uid
+                      && request.resource.data.state == 'draft'
+                      && (
+                        !('amountReceivedByShop' in request.resource.data)
+                        || request.resource.data.amountReceivedByShop == 0
+                      )
+                      && request.resource.data.keys().hasOnly([
+                           'projectId', 'shopId', 'customerUid', 'customerId',
+                           'state', 'totalAmount', 'amountReceivedByShop',
+                           'lineItems', 'lineItemsCount',
+                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
+                           'occasion', 'customerDisplayName', 'customerPhone',
+                           'createdAt', 'updatedAt'
+                         ]);
 
         // Update: partitioned by identity + state machine + field restriction.
         // SEC004 fix: customer updates are now field-restricted via
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..bf579b0 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1170,6 +1170,139 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
       );
     });
+
+    // -------------------------------------------------------------------------
+    // Phase 5B — /projects create identity + money-state allowlist
+    //
+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
+    // pre-pollution, settlement-field pre-set) and two green-path tests
+    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
+    // body — guards against the rule accidentally rejecting the live customer
+    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
+    // -------------------------------------------------------------------------
+
+    test('Phase 5B — project create rejects customerId mismatch', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p1').set({
+          projectId: 'p1',
+          shopId: 'shop_1',
+          customerUid: 'alice', // matches caller
+          customerId: 'mallory', // does NOT match caller — should be rejected
+          state: 'draft',
+          totalAmount: 0,
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
+      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
+      // (it is part of the existing ProjectRepo.createDraft body) but
+      // constrains the value to == 0. Any non-zero value at create is
+      // money-state pre-pollution.
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p2').set({
+          projectId: 'p2',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
+      // Guards against accidentally tightening the rule to exclude
+      // amountReceivedByShop entirely, which would break the existing
+      // ProjectRepo.createDraft body (which writes 0).
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p2b').set({
+          projectId: 'p2b',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0, // explicitly 0 — must be allowed
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create rejects pre-set paidAt', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p3').set({
+          projectId: 'p3',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          paidAt: new Date(), // settlement field — should be rejected at create
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
+      // Mirrors the EXACT body that ProjectRepo.createDraft writes
+      // (apps/customer_app + packages/lib_core project_repo.dart). If this
+      // test fails, customer draft creation is broken in production.
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p4').set({
+          projectId: 'p4',
+          shopId: 'shop_1',
+          customerId: 'alice',
+          customerUid: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
   });
 
   describe('Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle', () => {
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules -TotalCount 520 | ForEach-Object -Begin {$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 405ms:
1	rules_version = '2';
2	
3	// =============================================================================
4	// Yugma Dukaan â€” Firestore Security Rules
5	// Per-shop scoping enforced on every read and write.
6	// Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
7	// against this file on every PR â€” see ADR-012, R9.
8	//
9	// Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
10	// Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
11	// =============================================================================
12	
13	service cloud.firestore {
14	  match /databases/{database}/documents {
15	
16	    // -------------------------------------------------------------------------
17	    // Helper functions
18	    // -------------------------------------------------------------------------
19	
20	    function isSignedIn() {
21	      return request.auth != null;
22	    }
23	
24	    function isAnonymous() {
25	      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
26	    }
27	
28	    function isPhoneVerified() {
29	      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
30	    }
31	
32	    function isGoogleSignedIn() {
33	      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
34	    }
35	
36	    // Phase 5B: defensive read of the shopId custom claim.
37	    //
38	    // Firestore rules `Map.foo` member-access THROWS when the key is absent
39	    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
40	    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
41	    // /projects create rule is documented as allowing them. Returning null
42	    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
43	    // anonymous users instead of erroring and forcing the rule into deny.
44	    // No behavior change for authenticated callers (operator + phone-OTP).
45	    function callerShopId() {
46	      return request.auth.token.get('shopId', null);
47	    }
48	
49	    function callerRole() {
50	      return request.auth.token.role;
51	    }
52	
53	    // True when the caller either has no shopId claim (anonymous pre-OTP) or
54	    // their claim matches the target shopId. Prevents authenticated users from
55	    // a different shop writing into this shop's namespace.
56	    function callerShopMatchesOrUnset(shopId) {
57	      return callerShopId() == null || callerShopId() == shopId;
58	    }
59	
60	    function isShopMember(shopId) {
61	      return isSignedIn() && callerShopId() == shopId;
62	    }
63	
64	    function isShopOperator(shopId) {
65	      return isShopMember(shopId) && isGoogleSignedIn() &&
66	        (callerRole() == 'bhaiya'
67	         || callerRole() == 'beta'
68	         || callerRole() == 'munshi');
69	    }
70	
71	    // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
72	    // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
73	    // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
74	    // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
75	    // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
76	    // with the same canonical names.
77	
78	    function hasShopId(data) {
79	      return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
80	    }
81	
82	    function shopIdMatches(shopId) {
83	      return hasShopId(request.resource.data)
84	          && request.resource.data.shopId == shopId;
85	    }
86	
87	    // App Check enforcement: callable Cloud Functions enforce it via
88	    // `enforceAppCheck: true` in their onCall options (functions/src/
89	    // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
90	    // Storage, App Check enforcement must be toggled on in the Firebase
91	    // Console (Project Settings â†’ App Check); the rule layer additionally
92	    // gates writes via the shopId token claim issued through auth flows.
93	
94	    // -------------------------------------------------------------------------
95	    // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
96	    // -------------------------------------------------------------------------
97	    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
98	    // Reads continue so customers/operators can access their data during the
99	    // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
100	    // mutations while the shop is not active, including scoped deletion at
101	    // retention expiry. Every allow create/update/delete below AND-gates on
102	    // this helper per the non-optional I6.4 acceptance criterion.
103	
104	    function shopIsWritable(shopId) {
105	      return exists(/databases/$(database)/documents/shops/$(shopId))
106	          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
107	    }
108	
109	    // -------------------------------------------------------------------------
110	    // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
111	    // -------------------------------------------------------------------------
112	
113	    function isOperatorOf(shopId) {
114	      return isShopOperator(shopId);
115	    }
116	
117	    function isCustomerOf(shopId) {
118	      return isShopMember(shopId)
119	          && (isAnonymous() || isPhoneVerified());
120	    }
121	
122	    // Yugma Labs platform admin â€” issued only via Admin SDK to Yugma engineers.
123	    // Never issued to shop-level operators (bhaiya/beta/munshi).
124	    // Required for cross-shop audit reads at /system/*.
125	    function isYugmaAdmin() {
126	      return isSignedIn() && request.auth.token.yugmaAdmin == true;
127	    }
128	
129	    // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
130	    // actually needs to distinguish bhaiya from other operator roles
131	    // (currently isShopOperator covers all 3 roles uniformly). Add in
132	    // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.
133	
134	    // -------------------------------------------------------------------------
135	    // Forbidden vocabulary on Udhaar Ledger (ADR-010, RBI-defensive)
136	    // -------------------------------------------------------------------------
137	
138	    function hasForbiddenUdhaarFields(data) {
139	      return data.keys().hasAny([
140	        'interest',
141	        'interestRate',
142	        'overdueFee',
143	        'dueDate',
144	        'lendingTerms',
145	        'borrowerObligation',
146	        'defaultStatus',
147	        'collectionAttempt'
148	      ]);
149	    }
150	
151	    // -------------------------------------------------------------------------
152	    // Catch-all default deny (REQUIRED â€” every collection must be explicit)
153	    // -------------------------------------------------------------------------
154	
155	    match /{document=**} {
156	      allow read, write: if false;
157	    }
158	
159	    // -------------------------------------------------------------------------
160	    // /shops/{shopId} â€” Shop document
161	    // Read: any signed-in user (including anonymous customers).
162	    // Anonymous users don't have shopId custom claims, but they need read
163	    // access for onboarding (B1.1) and browsing (B1.4/B1.5).
164	    // -------------------------------------------------------------------------
165	
166	    match /shops/{shopId} {
167	      allow read: if isSignedIn();
168	      allow create: if false; // shops are created server-side via admin SDK
169	      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
170	      allow delete: if false;
171	
172	      // ---------------------------------------------------------------------
173	      // /shops/{shopId}/theme/{docId} â€” ShopThemeTokens current doc
174	      // Read by customer app at onboarding, written by shopkeeper settings.
175	      // ---------------------------------------------------------------------
176	
177	      match /theme/{themeDocId} {
178	        allow read: if isSignedIn();
179	        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
180	      }
181	
182	      // ---------------------------------------------------------------------
183	      // /shops/{shopId}/featureFlags/{flagId} â€” Remote Config mirror
184	      // ---------------------------------------------------------------------
185	
186	      match /featureFlags/{flagId} {
187	        allow read: if isSignedIn();
188	        allow write: if false; // managed via Remote Config console only
189	      }
190	
191	      // ---------------------------------------------------------------------
192	      // Sub-collections expand in Sprints 2â€“6 as stories ship:
193	      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
194	      //
195	      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
196	      // shared models repos target these four sub-collections:
197	      //   inventory/, operators/, voiceNotes/, curatedShortlists/
198	      // Each needs an explicit match clause â€” otherwise they fall through
199	      // to the catch-all `allow read, write: if false` at line 122-124 and
200	      // every repo call fails with permission-denied at runtime. Baseline
201	      // rules below honor the documented access model; per-story stories
202	      // (B1.4, B1.5, B1.6, B1.12, S4.1, S4.3, S4.4, S4.5) may refine.
203	      // ---------------------------------------------------------------------
204	
205	      // ---------------------------------------------------------------------
206	      // /shops/{shopId}/operators/{uid} â€” per PRD S4.1 + S4.2.
207	      // Phase 1.9 add.
208	      // ---------------------------------------------------------------------
209	      // Read: any signed-in operator of the shop (they may need to see
210	      //       other operators' roles for the S4.12 Settings list).
211	      // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD Â§5 permissions).
212	      // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
213	      // for the very first operator (PRD PQ-C locked answer).
214	
215	      match /operators/{operatorUid} {
216	        allow read: if isShopOperator(shopId);
217	        allow create, update: if isShopOperator(shopId)
218	                              && callerRole() == 'bhaiya'
219	                              && shopIdMatches(shopId)
220	                              && shopIsWritable(shopId);
221	        // Self-delete forbidden â€” enforces the "can't remove yourself as
222	        // bhaiya" posture in SAD Â§6 rule table. Bhaiya can delete OTHER
223	        // operators but not their own doc.
224	        allow delete: if isShopOperator(shopId)
225	                      && callerRole() == 'bhaiya'
226	                      && request.auth.uid != operatorUid
227	                      && shopIsWritable(shopId);
228	      }
229	
230	      // ---------------------------------------------------------------------
231	      // /shops/{shopId}/inventory/{skuId} â€” per PRD B1.4/B1.5/S4.3/S4.4/S4.5.
232	      // Phase 1.9 add.
233	      // ---------------------------------------------------------------------
234	      // Read: public to any shop member (customer + operator) â€” SKUs are
235	      //       the catalog and must be visible to the customer app without
236	      //       extra auth gates.
237	      // Write: operator-only. B1.5 AC #7 notes `negotiableDownTo` is
238	      //       operator-only â€” the rule permits the field (the model has
239	      //       it) but customer reads never surface it in UI because the
240	      //       customer_app layer filters at render time.
241	
242	      match /inventory/{skuId} {
243	        allow read: if isSignedIn();
244	        allow create, update: if isShopOperator(shopId)
245	                              && shopIdMatches(shopId)
246	                              && shopIsWritable(shopId);
247	        // Soft-delete only per PRD PQ-D â€” `isActive: false` via update.
248	        // Hard-delete forbidden in v1.
249	        allow delete: if false;
250	      }
251	
252	      // ---------------------------------------------------------------------
253	      // /shops/{shopId}/voiceNotes/{voiceNoteId} â€” per PRD B1.6/B1.7/B1.8/B1.10.
254	      // Phase 1.9 add.
255	      // ---------------------------------------------------------------------
256	      // Read: public to any shop member â€” customers hear voice notes
257	      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
258	      //       B1.10 away banner. The audio file itself is in Cloud Storage
259	      //       and is governed by storage.rules (Sprint 3+ delta).
260	      // Write: operator-only. Only bhaiya + beta record voice notes per
261	      //       VoiceNoteAuthorRole enum. Munshi cannot.
262	
263	      match /voiceNotes/{voiceNoteId} {
264	        allow read: if isSignedIn();
265	        allow create, update: if isShopOperator(shopId)
266	                              && callerRole() != 'munshi'
267	                              && shopIdMatches(shopId)
268	                              && shopIsWritable(shopId);
269	        // Voice notes are append-only per SAD Â§5 â€” no delete path.
270	        allow delete: if false;
271	      }
272	
273	      // ---------------------------------------------------------------------
274	      // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
275	      // Phase 1.9 add.
276	      // ---------------------------------------------------------------------
277	      // Read: public to any shop member â€” customers browse shortlists on
278	      //       B1.4.
279	      // Write: operator-only (bhaiya + beta can curate; munshi cannot).
280	      //       Finite cap of 6 per UX Spec Â§4.3 is enforced in the Dart
281	      //       CuratedShortlistRepo, not here â€” the rule layer doesn't know
282	      //       about the SKU count invariant (would require a list-length
283	      //       check on `request.resource.data.skuIdsInOrder` which is
284	      //       possible but adds rule complexity). Defense-in-depth via
285	      //       repo + security rule would require a future `hasAtMost(6)`
286	      //       helper; queued as Phase 2+ refinement.
287	
288	      match /curatedShortlists/{shortlistId} {
289	        allow read: if isSignedIn();
290	        allow create, update: if isShopOperator(shopId)
291	                              && callerRole() != 'munshi'
292	                              && shopIdMatches(shopId)
293	                              && shopIsWritable(shopId);
294	        // Soft-delete via `isActive: false` update â€” hard delete forbidden.
295	        allow delete: if false;
296	      }
297	
298	      // ---------------------------------------------------------------------
299	      // /shops/{shopId}/cost_attribution/{month} â€” WS6.3 MediaSpendTile source
300	      // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
301	      // Read: operator only â€” cost data is internal to the shop.
302	      // Write: Cloud Function only (admin SDK bypasses rules).
303	      // ---------------------------------------------------------------------
304	
305	      match /cost_attribution/{month} {
306	        allow read: if isShopOperator(shopId);
307	        allow write: if false;
308	      }
309	
310	      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
311	      // can assert the forbidden-field guard works from day one. Writes
312	      // freeze automatically when shopLifecycle != 'active' per ADR-013.
313	      match /udhaarLedger/{ledgerId} {
314	        // Read: operator sees all; customer sees only own ledgers.
315	        allow read: if isSignedIn()
316	                    && (isShopOperator(shopId)
317	                        || resource.data.customerId == request.auth.uid);
318	        allow create: if isShopOperator(shopId)
319	                      && shopIdMatches(shopId)
320	                      && !hasForbiddenUdhaarFields(request.resource.data)
321	                      && shopIsWritable(shopId);
322	        // Update: operator only + forbidden vocabulary + RBI reminder caps.
323	        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
324	        // reminderCadenceDays must be 7â€“30 per PRD S4.10 AC #9.
325	        // DI005 fix: guard checks with field existence to avoid null comparison
326	        // failures on ledgers created without these optional fields.
327	        allow update: if isShopOperator(shopId)
328	                      && shopIdMatches(shopId)
329	                      && !hasForbiddenUdhaarFields(request.resource.data)
330	                      && shopIsWritable(shopId)
331	                      && (!('reminderCountLifetime' in request.resource.data)
332	                          || request.resource.data.reminderCountLifetime <= 3)
333	                      && (!('reminderCadenceDays' in request.resource.data)
334	                          || (request.resource.data.reminderCadenceDays >= 7
335	                              && request.resource.data.reminderCadenceDays <= 30));
336	        allow delete: if false;
337	      }
338	
339	      // ---------------------------------------------------------------------
340	      // v1.0.4 patch â€” feedback sub-collection (SAD Â§6 + S4.17 NPS + burnout)
341	      // ---------------------------------------------------------------------
342	      // Customers create their own customer_nps / customer_csat documents.
343	      // Operators create their own shopkeeper_burnout_self_report /
344	      // shopkeeper_usage_sample documents. All feedback is immutable after
345	      // create â€” no update, no delete. Reads: operators see everything in
346	      // their shop; customers see only their own submissions.
347	
348	      match /feedback/{feedbackId} {
349	        allow read: if isSignedIn()
350	                    && (isShopOperator(shopId)
351	                        || (resource.data.authorUid == request.auth.uid
352	                            && resource.data.authorRole == 'customer'));
353	        // Uses shopIdMatches() helper for consistency with udhaarLedger
354	        // rule. Sprint 2.3 cleanup per code review finding Agent A ðŸŸ¡ #1.
355	        allow create: if isSignedIn()
356	                      && shopIdMatches(shopId)
357	                      && request.resource.data.authorUid == request.auth.uid
358	                      && shopIsWritable(shopId)
359	                      && (
360	                           (request.resource.data.type in ['customer_nps', 'customer_csat']
361	                            && isCustomerOf(shopId))
362	                           ||
363	                           (request.resource.data.type in ['shopkeeper_burnout_self_report', 'shopkeeper_usage_sample']
364	                            && isOperatorOf(shopId))
365	                         );
366	        allow update, delete: if false;
367	      }
368	
369	      // =====================================================================
370	      // Sprint A â€” 5 missing collection rules (per deep architecture review)
371	      // Without these, all Project, Chat, Customer, Memory, and Decision
372	      // Circle writes fall through to the catch-all deny and fail with
373	      // permission-denied at runtime.
374	      // =====================================================================
375	
376	      // ---------------------------------------------------------------------
377	      // State-machine helper for Project transitions (SAD Â§9 + PRD C3.x)
378	      // ---------------------------------------------------------------------
379	
380	      function isValidProjectStateTransition(fromState, toState) {
381	        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
382	            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
383	            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 'draft'])
384	            || (fromState == 'paid' && toState in ['delivering', 'closed'])
385	            || (fromState == 'delivering' && toState in ['closed'])
386	            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
387	      }
388	
389	      // ---------------------------------------------------------------------
390	      // /shops/{shopId}/projects/{projectId} â€” per PRD C3.1â€“C3.12, SAD Â§9
391	      // Core commerce collection: project lifecycle from draft to closed.
392	      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
393	      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
394	      // classes + CI import audit. At the rule layer we enforce:
395	      //   1. Identity: who is writing (customer vs operator)
396	      //   2. State machine: which transitions are valid for each role
397	      //   3. shopId scoping + lifecycle freeze
398	      // ---------------------------------------------------------------------
399	
400	      match /projects/{projectId} {
401	        // Read: customer sees only own projects; operator sees all.
402	        // BE002 fix: restrict customer reads to their own projects to
403	        // prevent PII leakage (phone, VPA, name) of other customers.
404	        allow read: if isSignedIn()
405	                    && (resource.data.customerUid == request.auth.uid
406	                        || isShopOperator(shopId));
407	
408	        // Create: customer creates draft. Anonymous or phone-verified.
409	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
410	        // authenticated users from another shop are blocked.
411	        // shopIsWritable intentionally omitted to avoid an extra read that
412	        // can fail for anonymous users who lack the shopId claim.
413	        //
414	        // Phase 5B hardening (PR #4):
415	        //   1. customerId == auth.uid   â€” closes the customerUid/customerId
416	        //      mismatch attack via REST API where one identity field bypassed
417	        //      the partition check while the other tagged the doc to a victim.
418	        //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
419	        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
420	        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
421	        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
422	        //      upiTransactionId cannot be pre-set at create â€” they belong to
423	        //      operator-update or system-patch flows.
424	        //   3. amountReceivedByShop IS allowed at create but constrained to
425	        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
426	        //      non-zero value at create is money-state pre-pollution and is
427	        //      rejected; the Triple Zero invariant remains enforced at the
428	        //      paid/closed state transitions in `allow update` below.
429	        allow create: if isSignedIn()
430	                      && shopIdMatches(shopId)
431	                      && callerShopMatchesOrUnset(shopId)
432	                      && request.resource.data.customerUid == request.auth.uid
433	                      && request.resource.data.customerId == request.auth.uid
434	                      && request.resource.data.state == 'draft'
435	                      && (
436	                        !('amountReceivedByShop' in request.resource.data)
437	                        || request.resource.data.amountReceivedByShop == 0
438	                      )
439	                      && request.resource.data.keys().hasOnly([
440	                           'projectId', 'shopId', 'customerUid', 'customerId',
441	                           'state', 'totalAmount', 'amountReceivedByShop',
442	                           'lineItems', 'lineItemsCount',
443	                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
444	                           'occasion', 'customerDisplayName', 'customerPhone',
445	                           'createdAt', 'updatedAt'
446	                         ]);
447	
448	        // Update: partitioned by identity + state machine + field restriction.
449	        // SEC004 fix: customer updates are now field-restricted via
450	        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
451	        // typed-patch classes. Without this, a malicious client could set
452	        // totalAmount: 0 via the Firebase REST API.
453	        //
454	        // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
455	        // Whenever a project transitions into (or remains in) `closed`,
456	        // amountReceivedByShop MUST equal totalAmount. The Dart typed
457	        // patches enforce this client-side; this rule blocks REST clients
458	        // that bypass them. Earlier states (draft, negotiating) are
459	        // allowed to have the values diverge transiently.
460	        // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
461	        // Whenever a project transitions into (or remains in) `paid` or
462	        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
463	        // typed patches enforce this client-side; this rule blocks REST
464	        // clients that bypass them. Earlier states (draft, negotiating,
465	        // committed, awaiting_verification) are allowed to have the values
466	        // diverge transiently.
467	        allow update: if isSignedIn()
468	                      && shopIsWritable(shopId)
469	                      && (
470	                        !(request.resource.data.state in ['paid', 'closed'])
471	                        || request.resource.data.amountReceivedByShop
472	                             == request.resource.data.totalAmount
473	                      )
474	                      && (
475	                        // --- Customer updates ---
476	                        // Customer can update ONLY customer-partition fields.
477	                        // Field allowlist enforces the partition discipline at
478	                        // the security-rule layer, not just the Dart layer.
479	                        (resource.data.customerUid == request.auth.uid
480	                         && (
481	                           // Customer same-state writes â€” three sub-branches.
482	                           (request.resource.data.state == resource.data.state
483	                            && (
484	                              // (a) General metadata: allowed in any state.
485	                              //     customerVpa is NOT here â€” it travels with
486	                              //     the awaiting_verification UPI claim only.
487	                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
488	                                'occasion', 'unreadCountForCustomer',
489	                                'updatedAt', 'customerDisplayName',
490	                                'customerPhone'
491	                              ])
492	                              ||
493	                              // (b) Draft-only commerce fields: lineItems + totalAmount.
494	                              (resource.data.state == 'draft'
495	                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
496	                                    'lineItems', 'totalAmount', 'updatedAt'
497	                                  ]))
498	                              ||
499	                              // (c) Phase 3 COD same-state branch: customer
500	                              //     self-tags COD on a committed project.
501	                              //     Stays in committed; only paymentMethod
502	                              //     flips, and only to 'cod'. Mirrors the
503	                              //     Dart applyCustomerCodPatch surface.
504	                              (resource.data.state == 'committed'
505	                               && request.resource.data.paymentMethod == 'cod'
506	                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
507	                                    'paymentMethod', 'updatedAt'
508	                                  ]))
509	                            ))
510	                           ||
511	                           // State transitions: each target gets its own branch
512	                           // with a narrow hasOnly allowlist mirroring the
513	                           // corresponding Dart typed patch. Phase 3: customer
514	                           // can NEVER write paid, delivering, or closed.
515	
516	                           // (1) Price acceptance â€” draft|negotiating â†’
517	                           //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
518	                           //     which writes state='negotiating' from EITHER
519	                           //     draft OR negotiating (subsequent re-propose).
520	                           //     Uses an explicit source-state check rather

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Skip 520 -First 360 | ForEach-Object -Begin {$i=521} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
521	                           //     than the global state-machine helper, because
522	                           //     the helper intentionally does not include
523	                           //     negotiating â†’ negotiating.
524	                           (request.resource.data.state == 'negotiating'
525	                            && resource.data.state in ['draft', 'negotiating']
526	                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
527	                                 'state', 'lineItems', 'totalAmount', 'updatedAt'
528	                               ]))
529	                           ||
530	                           // (2) Commit â€” draft|negotiating â†’ committed.
531	                           //     Mirrors applyCustomerCommitPatch (computes
532	                           //     totalAmount from server-side line items).
533	                           //     Excludes lineItems (server-authoritative),
534	                           //     paymentMethod, customerVpa,
535	                           //     amountReceivedByShop, paidAt.
536	                           (request.resource.data.state == 'committed'
537	                            && isValidProjectStateTransition(
538	                                 resource.data.state,
539	                                 request.resource.data.state
540	                               )
541	                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
542	                                 'state', 'totalAmount',
543	                                 'customerPhone', 'committedAt',
544	                                 'customerDisplayName', 'updatedAt'
545	                               ]))
546	                           ||
547	                           // (3) UPI / bank-transfer claim â€” committed â†’
548	                           //     awaiting_verification. Mirrors
549	                           //     applyCustomerPaymentPatch (UPI) +
550	                           //     applyCustomerBankTransferPatch.
551	                           //     paymentMethod must be in {upi,bank_transfer};
552	                           //     cod has its own same-state branch above.
553	                           (request.resource.data.state == 'awaiting_verification'
554	                            && isValidProjectStateTransition(
555	                                 resource.data.state,
556	                                 request.resource.data.state
557	                               )
558	                            && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
559	                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
560	                                 'state', 'paymentMethod', 'customerVpa', 'updatedAt'
561	                               ]))
562	                           ||
563	                           // (4) Cancel â€” anything reachable â†’ cancelled.
564	                           //     Mirrors applyCustomerCancelPatch.
565	                           //     Dart writes only {state: 'cancelled'} + repo
566	                           //     adds updatedAt. No audit fields today.
567	                           (request.resource.data.state == 'cancelled'
568	                            && isValidProjectStateTransition(
569	                                 resource.data.state,
570	                                 request.resource.data.state
571	                               )
572	                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
573	                                 'state', 'updatedAt'
574	                               ]))
575	                         ))
576	                        ||
577	                        // --- Operator updates ---
578	                        // Allowed fields: ProjectOperatorPatch + revert fields +
579	                        // transitional last-message-preview fields (Phase 3 CF target).
580	                        // Identity fields (projectId, customerId, shopId, customerUid) frozen.
581	                        //
582	                        // lastMessagePreview / lastMessageAt: written client-side by
583	                        // shopkeeper_chat_screen.dart after voice-note send until Phase 3
584	                        // routes this to a Cloud Function.
585	                        //
586	                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
587	                        // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
588	                        (isShopOperator(shopId)
589	                         && request.resource.data.shopId == resource.data.shopId
590	                         && request.resource.data.customerUid == resource.data.customerUid
591	                         && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
592	                         && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
593	                         && (
594	                           request.resource.data.state == resource.data.state
595	                           || isValidProjectStateTransition(
596	                                resource.data.state,
597	                                request.resource.data.state
598	                              )
599	                         )
600	                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
601	                              // ProjectOperatorPatch fields
602	                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
603	                              'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
604	                              'customerDisplayName', 'customerPhone', 'customerVpa',
605	                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
606	                              'unreadCountForShopkeeper',
607	                              // ProjectOperatorRevertPatch audit fields
608	                              'revertedByUid', 'revertReason',
609	                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
610	                              'updatedAt',
611	                              // Phase 3 migration targets: voice-note preview written client-side
612	                              'lastMessagePreview', 'lastMessageAt'
613	                            ]))
614	                      );
615	
616	        // Customers can delete their own DRAFT projects (removing last item).
617	        // Non-draft projects are never deleted (audit trail requirement).
618	        allow delete: if isSignedIn()
619	                      && resource.data.customerUid == request.auth.uid
620	                      && resource.data.state == 'draft';
621	      }
622	
623	      // ---------------------------------------------------------------------
624	      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
625	      // 1:1 chat per project (threadId == projectId).
626	      // Metadata doc: participantUids, unread counts, last message preview.
627	      // ---------------------------------------------------------------------
628	
629	      match /chatThreads/{threadId} {
630	        // Read: customer reads their own thread via customerUid match (works for
631	        // anonymous users who have no shopId claim); operators read all threads
632	        // in their shop via isShopOperator (which checks the shopId token claim).
633	        // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
634	        // able to read shop A's threads before this fix.
635	        allow read: if isSignedIn()
636	                    && (resource.data.customerUid == request.auth.uid
637	                        || isShopOperator(shopId));
638	
639	        // Create: thread owner must be the caller; cross-shop callers blocked.
640	        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
641	        allow create: if isSignedIn()
642	                      && shopIdMatches(shopId)
643	                      && shopIsWritable(shopId)
644	                      && request.resource.data.customerUid == request.auth.uid
645	                      && callerShopMatchesOrUnset(shopId);
646	
647	        // Update: participants may update metadata fields only.
648	        // shopId/customerUid/threadId are ownership fields â€” not in allowlist.
649	        allow update: if isSignedIn()
650	                      && shopIsWritable(shopId)
651	                      && (resource.data.customerUid == request.auth.uid
652	                          || isShopOperator(shopId))
653	                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
654	                           'unreadCountForCustomer', 'unreadCountForOperator',
655	                           'lastMessagePreview', 'lastMessageAt', 'updatedAt'
656	                         ]);
657	
658	        allow delete: if false;
659	
660	        // -----------------------------------------------------------------
661	        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
662	        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
663	        // Messages are immutable after create â€” only readByUids can update.
664	        // -----------------------------------------------------------------
665	
666	        match /messages/{messageId} {
667	          // Read: look up the parent thread's customerUid to allow the thread
668	          // owner (including anonymous users who have no shopId claim) and
669	          // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
670	          allow read: if isSignedIn()
671	                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
672	                          || isShopOperator(shopId));
673	
674	          // Create: only the thread's customerUid or a shop operator may post.
675	          // authorUid must match the caller. shopIsWritable prevents writes
676	          // into deactivated shops. The get() on the parent thread verifies
677	          // membership without a separate collection lookup.
678	          allow create: if isSignedIn()
679	                        && shopIsWritable(shopId)
680	                        && request.resource.data.authorUid == request.auth.uid
681	                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
682	                            || isShopOperator(shopId));
683	
684	          // Update: ONLY readByUids (read-tracking). Caller must be the thread
685	          // owner or a shop operator â€” same membership check as create.
686	          allow update: if isSignedIn()
687	                        && shopIsWritable(shopId)
688	                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
689	                            || isShopOperator(shopId))
690	                        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
691	
692	          // Messages are immutable â€” never delete.
693	          allow delete: if false;
694	        }
695	      }
696	
697	      // ---------------------------------------------------------------------
698	      // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
699	      // Customer profile doc created during anonymous auth, upgraded on
700	      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
701	      // ---------------------------------------------------------------------
702	
703	      match /customers/{customerId} {
704	        // Read: self (customer reads own doc) OR operator (for customer info
705	        // display in project detail, memory, etc.).
706	        allow read: if isSignedIn()
707	                    && (request.auth.uid == customerId
708	                        || isShopOperator(shopId));
709	
710	        // Create: customer creates own doc during onboarding.
711	        // CustomerRepo.createAnonymous() is idempotent via transaction.
712	        allow create: if isSignedIn()
713	                      && shopIdMatches(shopId)
714	                      && request.resource.data.customerId == request.auth.uid
715	                      && shopIsWritable(shopId);
716	
717	        // Update: partitioned into customer-self and operator branches.
718	        // shopId and customerId are ownership fields â€” immutable after create.
719	        // isPhoneVerified and previousProjectIds are CF-only fields: they must
720	        // never be set by clients (Admin SDK from Cloud Functions is the only
721	        // authorised writer for those fields).
722	        allow update: if isSignedIn()
723	                      && shopIsWritable(shopId)
724	                      && request.resource.data.shopId == resource.data.shopId
725	                      && request.resource.data.customerId == resource.data.customerId
726	                      && (
727	                        // Customer self-update: safe profile fields only
728	                        (request.auth.uid == customerId
729	                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
730	                              'displayName', 'updatedAt'
731	                            ]))
732	                        ||
733	                        // Operator update: display name + timestamp
734	                        (isShopOperator(shopId)
735	                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
736	                              'displayName', 'updatedAt'
737	                            ]))
738	                      );
739	
740	        allow delete: if false;
741	      }
742	
743	      // ---------------------------------------------------------------------
744	      // /shops/{shopId}/customer_memory/{uid} â€” per PRD B1.11, S4.9
745	      // Private shopkeeper notes about each customer. NEVER readable by
746	      // the customer â€” this is the shopkeeper's private relationship context.
747	      // ---------------------------------------------------------------------
748	
749	      match /customer_memory/{uid} {
750	        // Read: operator ONLY. Customer must never see these notes.
751	        allow read: if isShopOperator(shopId);
752	
753	        // Write: operator only (bhaiya + beta can write; munshi can read
754	        // via isShopOperator but the UI role-gates write to bhaiya/beta).
755	        allow create, update: if isShopOperator(shopId)
756	                              && shopIdMatches(shopId)
757	                              && shopIsWritable(shopId);
758	
759	        allow delete: if false;
760	      }
761	
762	      // ---------------------------------------------------------------------
763	      // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
764	      // Optional (feature-flagged). Auto-created on first draft if enabled.
765	      // Removable without affecting Project (PRD P2.1 design note).
766	      // ---------------------------------------------------------------------
767	
768	      match /decision_circles/{dcId} {
769	        // Read: any member of this shop (shopId token claim must match).
770	        // DCs are a post-OTP feature; anonymous users (no shopId claim) do
771	        // not need DC reads. isShopMember covers both phone-verified customers
772	        // and operators, while blocking cross-tenant reads.
773	        // WS5.2: replaced bare isSignedIn() â€” any signed-in user of shop B
774	        // was able to read shop A's decision circles before this fix.
775	        allow read: if isShopMember(shopId);
776	
777	        // Create: authenticated users whose shopId claim matches (or is unset
778	        // for anonymous pre-OTP customers who haven't received a claim yet).
779	        allow create: if isSignedIn()
780	                      && shopIdMatches(shopId)
781	                      && shopIsWritable(shopId)
782	                      && callerShopMatchesOrUnset(shopId);
783	
784	        // Update: post-OTP shop members only (isShopMember checks claim).
785	        // shopId/creatorUid/dcId are ownership fields â€” not in allowlist.
786	        allow update: if isSignedIn()
787	                      && shopIdMatches(shopId)
788	                      && shopIsWritable(shopId)
789	                      && isShopMember(shopId)
790	                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
791	                           'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
792	                         ]);
793	
794	        allow delete: if false;
795	      }
796	
797	      // ---------------------------------------------------------------------
798	      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
799	      // Metadata for Golden Hour photo captures. Actual files in Cloudinary.
800	      // ---------------------------------------------------------------------
801	
802	      match /golden_hour_photos/{photoId} {
803	        allow read: if isSignedIn();
804	        allow create, update: if isShopOperator(shopId)
805	                              && shopIdMatches(shopId)
806	                              && shopIsWritable(shopId);
807	        allow delete: if false;
808	      }
809	
810	      // ---------------------------------------------------------------------
811	      // /shops/{shopId}/telemetry/{docId} â€” per PRD S4.16
812	      // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
813	      // ---------------------------------------------------------------------
814	
815	      match /telemetry/{docId} {
816	        allow read: if isShopOperator(shopId);
817	        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
818	      }
819	
820	      // ---------------------------------------------------------------------
821	      // /shops/{shopId}/today_tasks/{taskId} â€” per PRD S4.13
822	      // Per-operator daily task completion tracking.
823	      // ---------------------------------------------------------------------
824	
825	      match /today_tasks/{taskId} {
826	        allow read: if isShopOperator(shopId);
827	        allow create, update: if isShopOperator(shopId)
828	                              && shopIsWritable(shopId);
829	        allow delete: if false;
830	      }
831	    }
832	
833	    // -------------------------------------------------------------------------
834	    // /system/{docId} â€” Audit trail and system state (SEC006 fix)
835	    // Written exclusively by Cloud Functions via Admin SDK.
836	    // Readable by bhaiya for operational visibility (admin dashboard).
837	    // -------------------------------------------------------------------------
838	
839	    match /system/{docId} {
840	      allow read: if isYugmaAdmin();
841	      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
842	
843	      match /{subcollection=**} {
844	        allow read: if isYugmaAdmin();
845	        allow write: if false;
846	      }
847	    }
848	
849	    // -------------------------------------------------------------------------
850	    // /operators/{uid} â€” Shopkeeper / son / munshi mapping
851	    // Created by signupNewOperator Cloud Function only.
852	    // -------------------------------------------------------------------------
853	
854	    match /operators/{uid} {
855	      allow read: if isSignedIn() && request.auth.uid == uid;
856	      allow write: if false;
857	    }
858	  }
859	}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show c813a32453633c2625564cc97cd4287d98e4e090:firestore.rules | Select-Object -Skip 390 -First 80 | ForEach-Object -Begin {$i=391} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:21:01.183044Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
391	      match /projects/{projectId} {
392	        // Read: customer sees only own projects; operator sees all.
393	        // BE002 fix: restrict customer reads to their own projects to
394	        // prevent PII leakage (phone, VPA, name) of other customers.
395	        allow read: if isSignedIn()
396	                    && (resource.data.customerUid == request.auth.uid
397	                        || isShopOperator(shopId));
398	
399	        // Create: customer creates draft. Anonymous or phone-verified.
400	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
401	        // authenticated users from another shop are blocked.
402	        // shopIsWritable intentionally omitted to avoid an extra read that
403	        // can fail for anonymous users who lack the shopId claim.
404	        allow create: if isSignedIn()
405	                      && shopIdMatches(shopId)
406	                      && callerShopMatchesOrUnset(shopId)
407	                      && request.resource.data.customerUid == request.auth.uid
408	                      && request.resource.data.state == 'draft';
409	
410	        // Update: partitioned by identity + state machine + field restriction.
411	        // SEC004 fix: customer updates are now field-restricted via
412	        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
413	        // typed-patch classes. Without this, a malicious client could set
414	        // totalAmount: 0 via the Firebase REST API.
415	        //
416	        // §15.1.B Triple Zero invariant — the close-state predicate.
417	        // Whenever a project transitions into (or remains in) `closed`,
418	        // amountReceivedByShop MUST equal totalAmount. The Dart typed
419	        // patches enforce this client-side; this rule blocks REST clients
420	        // that bypass them. Earlier states (draft, negotiating) are
421	        // allowed to have the values diverge transiently.
422	        // §15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
423	        // Whenever a project transitions into (or remains in) `paid` or
424	        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
425	        // typed patches enforce this client-side; this rule blocks REST
426	        // clients that bypass them. Earlier states (draft, negotiating,
427	        // committed, awaiting_verification) are allowed to have the values
428	        // diverge transiently.
429	        allow update: if isSignedIn()
430	                      && shopIsWritable(shopId)
431	                      && (
432	                        !(request.resource.data.state in ['paid', 'closed'])
433	                        || request.resource.data.amountReceivedByShop
434	                             == request.resource.data.totalAmount
435	                      )
436	                      && (
437	                        // --- Customer updates ---
438	                        // Customer can update ONLY customer-partition fields.
439	                        // Field allowlist enforces the partition discipline at
440	                        // the security-rule layer, not just the Dart layer.
441	                        (resource.data.customerUid == request.auth.uid
442	                         && (
443	                           // Customer same-state writes — three sub-branches.
444	                           (request.resource.data.state == resource.data.state
445	                            && (
446	                              // (a) General metadata: allowed in any state.
447	                              //     customerVpa is NOT here — it travels with
448	                              //     the awaiting_verification UPI claim only.
449	                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
450	                                'occasion', 'unreadCountForCustomer',
451	                                'updatedAt', 'customerDisplayName',
452	                                'customerPhone'
453	                              ])
454	                              ||
455	                              // (b) Draft-only commerce fields: lineItems + totalAmount.
456	                              (resource.data.state == 'draft'
457	                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
458	                                    'lineItems', 'totalAmount', 'updatedAt'
459	                                  ]))
460	                              ||
461	                              // (c) Phase 3 COD same-state branch: customer
462	                              //     self-tags COD on a committed project.
463	                              //     Stays in committed; only paymentMethod
464	                              //     flips, and only to 'cod'. Mirrors the
465	                              //     Dart applyCustomerCodPatch surface.
466	                              (resource.data.state == 'committed'
467	                               && request.resource.data.paymentMethod == 'cod'
468	                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
469	                                    'paymentMethod', 'updatedAt'
470	                                  ]))

 exited 1 in 423ms:
391	      match /projects/{projectId} {
392	        // Read: customer sees only own projects; operator sees all.
393	        // BE002 fix: restrict customer reads to their own projects to
394	        // prevent PII leakage (phone, VPA, name) of other customers.
395	        allow read: if isSignedIn()
396	                    && (resource.data.customerUid == request.auth.uid
397	                        || isShopOperator(shopId));
398	
399	        // Create: customer creates draft. Anonymous or phone-verified.
400	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
401	        // authenticated users from another shop are blocked.
402	        // shopIsWritable intentionally omitted to avoid an extra read that
403	        // can fail for anonymous users who lack the shopId claim.
404	        allow create: if isSignedIn()
405	                      && shopIdMatches(shopId)
406	                      && callerShopMatchesOrUnset(shopId)
407	                      && request.resource.data.customerUid == request.auth.uid
408	                      && request.resource.data.state == 'draft';
409	
410	        // Update: partitioned by identity + state machine + field restriction.
411	        // SEC004 fix: customer updates are now field-restricted via
412	        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
413	        // typed-patch classes. Without this, a malicious client could set
414	        // totalAmount: 0 via the Firebase REST API.
415	        //
416	        // §15.1.B Triple Zero invariant — the close-state predicate.
417	        // Whenever a project transitions into (or remains in) `closed`,
418	        // amountReceivedByShop MUST equal totalAmount. The Dart typed
419	        // patches enforce this client-side; this rule blocks REST clients
420	        // that bypass them. Earlier states (draft, negotiating) are
421	        // allowed to have the values diverge transiently.
422	        // §15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
423	        // Whenever a project transitions into (or remains in) `paid` or
424	        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
425	        // typed patches enforce this client-side; this rule blocks REST
426	        // clients that bypass them. Earlier states (draft, negotiating,
427	        // committed, awaiting_verification) are allowed to have the values
428	        // diverge transiently.
429	        allow update: if isSignedIn()
430	                      && shopIsWritable(shopId)
431	                      && (
432	                        !(request.resource.data.state in ['paid', 'closed'])
433	                        || request.resource.data.amountReceivedByShop
434	                             == request.resource.data.totalAmount
435	                      )
436	                      && (
437	                        // --- Customer updates ---
438	                        // Customer can update ONLY customer-partition fields.
439	                        // Field allowlist enforces the partition discipline at
440	                        // the security-rule layer, not just the Dart layer.
441	                        (resource.data.customerUid == request.auth.uid
442	                         && (
443	                           // Customer same-state writes — three sub-branches.
444	                           (request.resource.data.state == resource.data.state
445	                            && (
446	                              // (a) General metadata: allowed in any state.
447	                              //     customerVpa is NOT here — it travels with
448	                              //     the awaiting_verification UPI claim only.
449	                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
450	                                'occasion', 'unreadCountForCustomer',
451	                                'updatedAt', 'customerDisplayName',
452	                                'customerPhone'
453	                              ])
454	                              ||
455	                              // (b) Draft-only commerce fields: lineItems + totalAmount.
456	                              (resource.data.state == 'draft'
457	                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
458	                                    'lineItems', 'totalAmount', 'updatedAt'
459	                                  ]))
460	                              ||
461	                              // (c) Phase 3 COD same-state branch: customer
462	                              //     self-tags COD on a committed project.
463	                              //     Stays in committed; only paymentMethod
464	                              //     flips, and only to 'cod'. Mirrors the
465	                              //     Dart applyCustomerCodPatch surface.
466	                              (resource.data.state == 'committed'
467	                               && request.resource.data.paymentMethod == 'cod'
468	                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
469	                                    'paymentMethod', 'updatedAt'
470	                                  ]))

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Filter *project_repo*.dart | Select-Object -ExpandProperty FullName' in C:\Alok\Business Projects\Almira-Project
 succeeded in 3131ms:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -First 240 | ForEach-Object -Begin {"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
1	// =============================================================================
2	// ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
3	//
4	// Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes
5	// partition-scoped typed write methods â€” there is no generic
6	// `updateProject(Map<String, dynamic>)` method. Static analysis enforces
7	// that nowhere in the codebase does a Firestore `.update({...})` call target
8	// the `projects` path.
9	//
10	// Typed partition-write methods:
11	//   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   â€” customer_app
12	//   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   â€” shopkeeper_app
13	//   3. applySystemPatch(projectId, ProjectSystemPatch)       â€” Cloud Functions
14	//
15	// Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
16	//   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)
17	//      â€” the one customer cross-partition mutation: draft â†’ cancelled.
18	//      Gated by a security rule on `resource.data.state == 'draft'`.
19	//      Wrapped in a Firestore transaction that re-verifies server-side.
20	//
21	// **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly
22	// three write methods". The spirit of the rule is "no generic Map-based
23	// update method that defeats partition enforcement" â€” and that spirit is
24	// fully preserved here (every method takes a typed patch, no Maps). The
25	// 4th method covers the explicit PRD edge case #1 and is itself typed.
26	// The count discrepancy is acknowledged as a Sprint 2.1 code-review
27	// clarification â€” see queued PRD patch note to bump AC #2 wording from
28	// "exactly three" to "exactly three partition writes + one typed
29	// cross-partition cancel for edge case #1".
30	//
31	// Partition enforcement:
32	//   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch
33	//   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
34	//   Cloud Functions import only ProjectSystemPatch
35	//
36	// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.
37	// =============================================================================
38	
39	import 'package:cloud_firestore/cloud_firestore.dart';
40	import 'package:logging/logging.dart';
41	
42	import '../models/line_item.dart';
43	import '../models/project.dart';
44	import '../models/project_patch.dart';
45	import '../services/read_budget_meter.dart';
46	import '../shop_id_provider.dart';
47	
48	/// Exceptions thrown when a patch violates a runtime invariant that the type
49	/// system couldn't catch (e.g. transaction failure, cross-partition attempt
50	/// from a reflection-based code path, forbidden state transition).
51	class ProjectRepoException implements Exception {
52	  const ProjectRepoException(this.code, this.message);
53	  final String code;
54	  final String message;
55	  @override
56	  String toString() => 'ProjectRepoException($code): $message';
57	}
58	
59	/// The Project repository.
60	///
61	/// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The
62	/// `shopId` is resolved from the provider at every write so there is no
63	/// risk of a repository instance leaking between tenants in the test suite.
64	class ProjectRepo {
65	  ProjectRepo({
66	    required FirebaseFirestore firestore,
67	    required ShopIdProvider shopIdProvider,
68	    ReadBudgetMeter? meter,
69	  })  : _firestore = firestore,
70	        _shopIdProvider = shopIdProvider,
71	        _meter = meter;
72	
73	  final FirebaseFirestore _firestore;
74	  final ShopIdProvider _shopIdProvider;
75	  final ReadBudgetMeter? _meter;
76	  static final Logger _log = Logger('ProjectRepo');
77	
78	  CollectionReference<Map<String, dynamic>> _projectsCollection() => _firestore
79	      .collection('shops')
80	      .doc(_shopIdProvider.shopId)
81	      .collection('projects');
82	
83	  /// Read a single Project document.
84	  Future<Project?> getById(String projectId) async {
85	    _meter?.trackRead();
86	    final snap = await _projectsCollection().doc(projectId).get();
87	    if (!snap.exists) return null;
88	    return Project.fromJson(<String, dynamic>{
89	      ...snap.data()!,
90	      'projectId': projectId,
91	    });
92	  }
93	
94	  /// Stream a Project document for reactive reads.
95	  Stream<Project?> watchById(String projectId) =>
96	      _projectsCollection().doc(projectId).snapshots().map((snap) {
97	        if (!snap.exists) return null;
98	        return Project.fromJson(<String, dynamic>{
99	          ...snap.data()!,
100	          'projectId': projectId,
101	        });
102	      });
103	
104	  // ---------------------------------------------------------------------------
105	  // The three â€” and only three â€” write methods.
106	  // ---------------------------------------------------------------------------
107	
108	  /// Customer-owned field writes. Called only from `customer_app`.
109	  Future<void> applyCustomerPatch(
110	    String projectId,
111	    ProjectCustomerPatch patch,
112	  ) async {
113	    final map = patch.toFirestoreMap();
114	    if (map.isEmpty) {
115	      _log.fine(
116	          'applyCustomerPatch(projectId=$projectId) with empty patch â€” skipping');
117	      return;
118	    }
119	    map['updatedAt'] = FieldValue.serverTimestamp();
120	    await _projectsCollection()
121	        .doc(projectId)
122	        .set(map, SetOptions(merge: true));
123	    _log.info(
124	        'customer patch applied: projectId=$projectId fields=${map.keys.toList()}');
125	  }
126	
127	  /// Operator-owned field writes. Called only from `shopkeeper_app`.
128	  Future<void> applyOperatorPatch(
129	    String projectId,
130	    ProjectOperatorPatch patch,
131	  ) async {
132	    // Phase 3 (2026-04-30): state-transitions to `paid` and `closed` must go
133	    // through the typed transactional patches that enforce Triple Zero
134	    // atomically. The generic patch is for non-money state moves (e.g.
135	    // paid â†’ delivering), customer-info fields, the revert path, and the
136	    // Phase 2 transitional last-message-preview write.
137	    if (patch.state == ProjectState.paid ||
138	        patch.state == ProjectState.closed) {
139	      throw ProjectRepoException(
140	        'use-typed-method',
141	        'state=${patch.state!.name} requires '
142	            'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
143	      );
144	    }
145	    // Phase 3: settlement fields can only be written atomically by the
146	    // typed mark-paid / close transactions. Catching them here closes the
147	    // attack vector where a generic patch silently sets paidAt or
148	    // amountReceivedByShop without the matching state move + Triple Zero
149	    // re-check. The typed methods build their Firestore maps directly via
150	    // txn.set(...), so they bypass this guard by construction.
151	    if (patch.amountReceivedByShop != null ||
152	        patch.paidAt != null ||
153	        patch.closedAt != null ||
154	        patch.paymentMethod != null) {
155	      throw const ProjectRepoException(
156	        'use-typed-method',
157	        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
158	            'paymentMethod) require applyOperatorMarkPaidPatch / '
159	            'applyOperatorClosePatch',
160	      );
161	    }
162	    final map = patch.toFirestoreMap();
163	    if (map.isEmpty) {
164	      _log.fine(
165	          'applyOperatorPatch(projectId=$projectId) with empty patch â€” skipping');
166	      return;
167	    }
168	    map['updatedAt'] = FieldValue.serverTimestamp();
169	    await _projectsCollection()
170	        .doc(projectId)
171	        .set(map, SetOptions(merge: true));
172	    _log.info(
173	        'operator patch applied: projectId=$projectId fields=${map.keys.toList()}');
174	  }
175	
176	  /// System-owned field writes. Called only from Cloud Functions.
177	  Future<void> applySystemPatch(
178	    String projectId,
179	    ProjectSystemPatch patch,
180	  ) async {
181	    final map = patch.toFirestoreMap();
182	    if (map.isEmpty) return;
183	    map['updatedAt'] = FieldValue.serverTimestamp();
184	    await _projectsCollection()
185	        .doc(projectId)
186	        .set(map, SetOptions(merge: true));
187	  }
188	
189	  /// Operator's typed payment confirmation. Phase 3 (2026-04-30): the only
190	  /// repo path that can move a project to `paid`. Atomically writes
191	  /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
192	  /// paymentMethod=arg.
193	  ///
194	  /// Throws ProjectRepoException with codes:
195	  ///   - 'not-found': project does not exist
196	  ///   - 'invalid-state-transition': source state â‰  committed/awaiting_verification
197	  ///   - 'invalid-payment-method': method not in {cash, upi, cod, bank_transfer}
198	  ///   - 'zero-amount': totalAmount â‰¤ 0
199	  Future<void> applyOperatorMarkPaidPatch(
200	    String projectId,
201	    ProjectOperatorMarkPaidPatch patch,
202	  ) async {
203	    if (!patch.hasValidMethod) {
204	      throw ProjectRepoException(
205	        'invalid-payment-method',
206	        'paymentMethod=${patch.paymentMethod} is not in '
207	            '{cash, upi, cod, bank_transfer}',
208	      );
209	    }
210	    final ref = _projectsCollection().doc(projectId);
211	    await _firestore.runTransaction((txn) async {
212	      final snap = await txn.get(ref);
213	      if (!snap.exists) {
214	        throw const ProjectRepoException(
215	          'not-found',
216	          'Project does not exist',
217	        );
218	      }
219	      final data = snap.data()!;
220	      final currentState = data['state'] as String?;
221	      if (currentState != 'committed' &&
222	          currentState != 'awaiting_verification') {
223	        throw ProjectRepoException(
224	          'invalid-state-transition',
225	          'Cannot mark paid in state $currentState â€” '
226	              'only committed or awaiting_verification allowed',
227	        );
228	      }
229	      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
230	      if (totalAmount <= 0) {
231	        throw ProjectRepoException(
232	          'zero-amount',
233	          'Cannot mark paid with totalAmount=$totalAmount',
234	        );
235	      }
236	      final map = patch.toFirestoreMap(totalAmount: totalAmount);
237	      map['paidAt'] = FieldValue.serverTimestamp();
238	      map['updatedAt'] = FieldValue.serverTimestamp();
239	      txn.set(ref, map, SetOptions(merge: true));
240	    });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -Skip 240 -First 240 | ForEach-Object -Begin {"'$i=241} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 427ms:
241	    _log.info('operator mark-paid: projectId=$projectId '
242	        'method=${patch.paymentMethod}');
243	  }
244	
245	  /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
246	  /// Triple Zero invariant transactionally before writing closedAt. Replaces
247	  /// the generic applyOperatorPatch(state: closed) callsite.
248	  ///
249	  /// Throws ProjectRepoException with codes:
250	  ///   - 'not-found': project does not exist
251	  ///   - 'invalid-state-transition': source state â‰  paid/delivering
252	  ///   - 'triple-zero-violation': amountReceivedByShop â‰  totalAmount
253	  Future<void> applyOperatorClosePatch(
254	    String projectId,
255	    ProjectOperatorClosePatch patch,
256	  ) async {
257	    final ref = _projectsCollection().doc(projectId);
258	    await _firestore.runTransaction((txn) async {
259	      final snap = await txn.get(ref);
260	      if (!snap.exists) {
261	        throw const ProjectRepoException('not-found', 'Project does not exist');
262	      }
263	      final data = snap.data()!;
264	      final currentState = data['state'] as String?;
265	      if (currentState != 'paid' && currentState != 'delivering') {
266	        throw ProjectRepoException(
267	          'invalid-state-transition',
268	          'Cannot close in state $currentState â€” '
269	              'only paid or delivering allowed',
270	        );
271	      }
272	      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
273	      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
274	      if (received != totalAmount) {
275	        throw ProjectRepoException(
276	          'triple-zero-violation',
277	          'Cannot close: amountReceivedByShop ($received) '
278	              '!= totalAmount ($totalAmount)',
279	        );
280	      }
281	      final map = patch.toFirestoreMap();
282	      map['closedAt'] = FieldValue.serverTimestamp();
283	      // Back-fill deliveredAt if the operator closed a paid (not delivering)
284	      // project â€” i.e. the customer picked up at the shop without a
285	      // separate delivery leg.
286	      if (data['deliveredAt'] == null) {
287	        map['deliveredAt'] = FieldValue.serverTimestamp();
288	      }
289	      map['updatedAt'] = FieldValue.serverTimestamp();
290	      txn.set(ref, map, SetOptions(merge: true));
291	    });
292	    _log.info('operator close: projectId=$projectId');
293	  }
294	
295	  /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
296	  /// `committed`; the operator advances state when cash is collected at
297	  /// delivery via `applyOperatorMarkPaidPatch` (committed â†’ paid).
298	  Future<void> applyCustomerCodPatch(
299	    String projectId,
300	    ProjectCustomerCodPatch patch,
301	  ) async {
302	    final ref = _projectsCollection().doc(projectId);
303	    await _firestore.runTransaction((txn) async {
304	      final snap = await txn.get(ref);
305	      if (!snap.exists) {
306	        throw const ProjectRepoException('not-found', 'Project does not exist');
307	      }
308	      final currentState = snap.data()!['state'] as String?;
309	      if (currentState != 'committed') {
310	        throw ProjectRepoException(
311	          'invalid-state-transition',
312	          'Cannot select COD in state $currentState â€” only committed allowed',
313	        );
314	      }
315	      final map = patch.toFirestoreMap();
316	      map['updatedAt'] = FieldValue.serverTimestamp();
317	      txn.set(ref, map, SetOptions(merge: true));
318	    });
319	    _log.info('customer COD tag applied (state stays committed): $projectId');
320	  }
321	
322	  /// Typed customer cross-partition bank transfer â€” committed â†’ awaiting_verification
323	  /// per C3.7. The shopkeeper must manually verify and move to `paid`.
324	  Future<void> applyCustomerBankTransferPatch(
325	    String projectId,
326	    ProjectCustomerBankTransferPatch patch,
327	  ) async {
328	    final ref = _projectsCollection().doc(projectId);
329	    await _firestore.runTransaction((txn) async {
330	      final snap = await txn.get(ref);
331	      if (!snap.exists) {
332	        throw const ProjectRepoException('not-found', 'Project does not exist');
333	      }
334	      final currentState = snap.data()!['state'] as String?;
335	      if (currentState != 'committed') {
336	        throw ProjectRepoException(
337	          'invalid-state-transition',
338	          'Cannot select bank transfer in state $currentState â€” only committed',
339	        );
340	      }
341	      final map = patch.toFirestoreMap();
342	      map['updatedAt'] = FieldValue.serverTimestamp();
343	      txn.set(ref, map, SetOptions(merge: true));
344	    });
345	    _log.info('customer bank transfer patch applied: projectId=$projectId');
346	  }
347	
348	  /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
349	  /// transitions `committed â†’ awaiting_verification` (NOT paid). The operator
350	  /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
351	  /// project moves to `paid`.
352	  ///
353	  /// Future PSP path: a Cloud Function with App Check + signed receipt
354	  /// verification will write `state: paid` via `applySystemPatch`. That path
355	  /// does not exist yet; until it does, every customer claim is just a claim.
356	  Future<void> applyCustomerPaymentPatch(
357	    String projectId,
358	    ProjectCustomerPaymentPatch patch,
359	  ) async {
360	    final ref = _projectsCollection().doc(projectId);
361	    await _firestore.runTransaction((txn) async {
362	      final snap = await txn.get(ref);
363	      if (!snap.exists) {
364	        throw const ProjectRepoException(
365	          'not-found',
366	          'Project does not exist',
367	        );
368	      }
369	      final currentState = snap.data()!['state'] as String?;
370	      if (currentState != 'committed') {
371	        throw ProjectRepoException(
372	          'invalid-state-transition',
373	          'Cannot claim UPI payment in state $currentState â€” '
374	              'only committed can transition to awaiting_verification',
375	        );
376	      }
377	      final map = patch.toFirestoreMap();
378	      map['updatedAt'] = FieldValue.serverTimestamp();
379	      // Note: NO paidAt write here â€” payment is not confirmed yet.
380	      txn.set(ref, map, SetOptions(merge: true));
381	    });
382	    _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
383	  }
384	
385	  /// Typed customer cross-partition commit â€” the draft/negotiating â†’ committed
386	  /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:
387	  /// the customer writes operator-partition fields for this one gated
388	  /// transition. Security rules enforce `state in ['draft', 'negotiating']
389	  /// && request.auth.uid == resource.data.customerUid`.
390	  ///
391	  /// The transaction:
392	  ///   1. Reads the current Project snapshot
393	  ///   2. Asserts state is 'draft' or 'negotiating'
394	  ///   3. Computes totalAmount from sum(lineItems[].quantity * unitPriceInr)
395	  ///   4. Sets state = 'committed' + committedAt + customerPhone/DisplayName
396	  ///
397	  /// **Phase 3 (2026-04-30):** the commit deliberately does NOT set
398	  /// `amountReceivedByShop`. The field stays at 0 from creation through
399	  /// commit; only `applyOperatorMarkPaidPatch` (run by an authenticated
400	  /// operator) flips it to `totalAmount`. Pre-setting here would disarm
401	  /// the Triple Zero invariant on every later checkpoint â€” do not
402	  /// reintroduce. See `docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
403	  /// audit finding F1.
404	  ///
405	  /// Throws [ProjectRepoException] if the precondition fails.
406	  Future<void> applyCustomerCommitPatch(
407	    String projectId,
408	    ProjectCustomerCommitPatch patch,
409	  ) async {
410	    final ref = _projectsCollection().doc(projectId);
411	    await _firestore.runTransaction((txn) async {
412	      final snap = await txn.get(ref);
413	      if (!snap.exists) {
414	        throw const ProjectRepoException(
415	          'not-found',
416	          'Project does not exist',
417	        );
418	      }
419	      final data = snap.data()!;
420	      final currentState = data['state'] as String?;
421	      if (currentState != 'draft' && currentState != 'negotiating') {
422	        throw ProjectRepoException(
423	          'invalid-state-transition',
424	          'Cannot commit Project in state $currentState â€” '
425	              'only draft or negotiating can transition to committed',
426	        );
427	      }
428	
429	      // Compute totalAmount from server-side line items (authoritative).
430	      final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
431	      if (rawItems.isEmpty) {
432	        throw const ProjectRepoException(
433	          'empty-cart',
434	          'Cannot commit a Project with no line items',
435	        );
436	      }
437	      var totalAmount = 0;
438	      for (final raw in rawItems) {
439	        final item = raw as Map<String, dynamic>;
440	        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
441	        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
442	        totalAmount += qty * price;
443	      }
444	      if (totalAmount <= 0) {
445	        throw ProjectRepoException(
446	          'zero-amount',
447	          'Cannot commit a Project with totalAmount=$totalAmount',
448	        );
449	      }
450	
451	      final map = patch.toFirestoreMap(totalAmount: totalAmount);
452	      map['committedAt'] = FieldValue.serverTimestamp();
453	      map['updatedAt'] = FieldValue.serverTimestamp();
454	      txn.set(ref, map, SetOptions(merge: true));
455	    });
456	    _log.info('customer commit patch applied: projectId=$projectId');
457	  }
458	
459	  // ---------------------------------------------------------------------------
460	  // Phase 2 new methods â€” all callsites that were previously direct writes.
461	  // ---------------------------------------------------------------------------
462	
463	  /// Creates a new draft Project document.
464	  ///
465	  /// Called only from customer_app via DraftController._createDraftProject.
466	  /// Returns the generated projectId (also stored as a field in the document).
467	  Future<String> createDraft({
468	    required String customerUid,
469	    required List<LineItem> items,
470	  }) async {
471	    final projectId = _firestore.collection('_').doc().id;
472	    final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
473	    final data = <String, dynamic>{
474	      'projectId': projectId,
475	      'shopId': _shopIdProvider.shopId,
476	      'customerId': customerUid,
477	      'customerUid': customerUid,
478	      'state': 'draft',
479	      'totalAmount': totalAmount,
480	      'amountReceivedByShop': 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -Skip 472 -First 80 | ForEach-Object -Begin {"'$i=473} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:
473	    final data = <String, dynamic>{
474	      'projectId': projectId,
475	      'shopId': _shopIdProvider.shopId,
476	      'customerId': customerUid,
477	      'customerUid': customerUid,
478	      'state': 'draft',
479	      'totalAmount': totalAmount,
480	      'amountReceivedByShop': 0,
481	      'lineItemsCount': items.length,
482	      'lineItems': items.map((e) => e.toJson()).toList(),
483	      'unreadCountForCustomer': 0,
484	      'unreadCountForShopkeeper': 0,
485	      'createdAt': FieldValue.serverTimestamp(),
486	      'updatedAt': FieldValue.serverTimestamp(),
487	    };
488	    await _projectsCollection().doc(projectId).set(data);
489	    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
490	    return projectId;
491	  }
492	
493	  /// Updates lineItems and totalAmount on a draft Project.
494	  ///
495	  /// Transaction-backed: verifies the document exists and state == 'draft'
496	  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
497	  /// Does NOT write lineItemsCount (not in the customer update allowlist).
498	  Future<void> applyCustomerDraftLineItemPatch(
499	    String projectId,
500	    List<LineItem> items,
501	  ) async {
502	    final ref = _projectsCollection().doc(projectId);
503	    await _firestore.runTransaction((txn) async {
504	      final snap = await txn.get(ref);
505	      if (!snap.exists) {
506	        throw const ProjectRepoException('not-found', 'Project does not exist');
507	      }
508	      final currentState = snap.data()!['state'] as String?;
509	      if (currentState != 'draft') {
510	        throw ProjectRepoException(
511	          'invalid-state',
512	          'applyCustomerDraftLineItemPatch requires draft, got $currentState',
513	        );
514	      }
515	      final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
516	      txn.update(ref, <String, dynamic>{
517	        'lineItems': items.map((e) => e.toJson()).toList(),
518	        'totalAmount': totalAmount,
519	        'updatedAt': FieldValue.serverTimestamp(),
520	      });
521	    });
522	    _log.info(
523	      'applyCustomerDraftLineItemPatch: projectId=$projectId '
524	      'items=${items.length}',
525	    );
526	  }
527	
528	  /// Deletes a draft Project (state must be 'draft').
529	  ///
530	  /// Transaction-backed: verifies the document exists and state == 'draft'
531	  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
532	  Future<void> deleteDraft(String projectId) async {
533	    final ref = _projectsCollection().doc(projectId);
534	    await _firestore.runTransaction((txn) async {
535	      final snap = await txn.get(ref);
536	      if (!snap.exists) {
537	        throw const ProjectRepoException('not-found', 'Project does not exist');
538	      }
539	      final currentState = snap.data()!['state'] as String?;
540	      if (currentState != 'draft') {
541	        throw ProjectRepoException(
542	          'invalid-state',
543	          'deleteDraft requires draft, got $currentState',
544	        );
545	      }
546	      txn.delete(ref);
547	    });
548	    _log.info('deleteDraft: projectId=$projectId');
549	  }
550	
551	  /// Accepts a shopkeeper price proposal on one line item.
552	  ///

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\models\\project.dart | Select-Object -First 260 | ForEach-Object -Begin {"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
1	// =============================================================================
2	// Project â€” Freezed model for /shops/{shopId}/projects/{projectId}.
3	//
4	// Schema per SAD v1.0.4 Â§5, Project section, with Â§9 v1.0.4 field-partition
5	// table annotations. Every field is tagged with its partition owner in the
6	// doc comment so the sealed-union patches in `project_patch.dart` stay in
7	// sync without drift.
8	// =============================================================================
9	
10	import 'package:freezed_annotation/freezed_annotation.dart';
11	
12	import 'line_item.dart';
13	
14	part 'project.freezed.dart';
15	part 'project.g.dart';
16	
17	/// Project state machine â€” owned by operator (cannot be written by customer
18	/// except for the special `draft â†’ cancelled` transition, gated by rule).
19	enum ProjectState {
20	  @JsonValue('draft')
21	  draft,
22	
23	  @JsonValue('negotiating')
24	  negotiating,
25	
26	  @JsonValue('committed')
27	  committed,
28	
29	  @JsonValue('paid')
30	  paid,
31	
32	  @JsonValue('delivering')
33	  delivering,
34	
35	  @JsonValue('closed')
36	  closed,
37	
38	  @JsonValue('awaiting_verification')
39	  awaitingVerification,
40	
41	  @JsonValue('cancelled')
42	  cancelled,
43	}
44	
45	/// The Project document.
46	///
47	/// Field partition (SAD Â§9 v1.0.4):
48	///   Customer-owned: `occasion`, `unreadCountForCustomer`
49	///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
50	///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,
51	///                   `closedAt`, `customerDisplayName`, `customerPhone`,
52	///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
53	///                   `unreadCountForShopkeeper`
54	///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
55	///                   (Cloud Function writes only)
56	///
57	/// Enforcement is at compile-time via the three sealed-union patch classes
58	/// in `project_patch.dart`. Repository methods accept ONLY typed patches,
59	/// never `Map<String, dynamic>`. See PRD Standing Rule 11.
60	@freezed
61	class Project with _$Project {
62	  const factory Project({
63	    // ---- Identity ----
64	    required String projectId,
65	    required String shopId,
66	    required String customerId,
67	    required String customerUid,
68	
69	    // ---- Customer-owned fields (SAD Â§9 partition) ----
70	
71	    /// Customer-owned. Set at Project creation, immutable thereafter.
72	    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.
73	    String? occasion,
74	
75	    /// Customer-owned. Reset to 0 on open by the customer.
76	    @Default(0) int unreadCountForCustomer,
77	
78	    // ---- Operator-owned fields (SAD Â§9 partition) ----
79	
80	    /// Operator-owned. State machine transitions are gated by security rules
81	    /// (special-cased `draft â†’ cancelled` by customer is allowed via
82	    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
83	    @Default(ProjectState.draft) ProjectState state,
84	
85	    /// Operator-owned. Negotiated total in INR (paise omitted for v1 â€”
86	    /// almirah prices are round rupees at this scale).
87	    @Default(0) int totalAmount,
88	
89	    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**
90	    /// must equal `totalAmount` at the `paid` state. Customer cannot write.
91	    /// Enforced at CI by cross-tenant integrity test.
92	    @Default(0) int amountReceivedByShop,
93	
94	    /// Operator-owned. Denormalized line items for offline reads.
95	    @Default(<LineItem>[]) List<LineItem> lineItems,
96	
97	    /// Operator-owned. Set when customer enters phone OTP at commit.
98	    DateTime? committedAt,
99	    DateTime? paidAt,
100	    DateTime? deliveredAt,
101	    DateTime? closedAt,
102	
103	    /// Operator-owned. Read from customer_memory or UPI intent return.
104	    String? customerDisplayName,
105	    String? customerPhone,
106	    String? customerVpa,
107	
108	    /// Operator-owned. Links to the Pariwar pillar (feature-flagged).
109	    String? decisionCircleId,
110	
111	    /// Operator-owned. Payment method chosen by customer at checkout.
112	    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
113	    String? paymentMethod,
114	
115	    /// Operator-owned. Links to the ADR-010 accounting mirror.
116	    String? udhaarLedgerId,
117	
118	    /// Operator-owned. Reset to 0 on open by any operator.
119	    @Default(0) int unreadCountForShopkeeper,
120	
121	    // ---- System-owned fields (Cloud Function writes only) ----
122	
123	    /// System-owned. Short preview of the most recent chat message for
124	    /// Project list rendering without an extra read.
125	    String? lastMessagePreview,
126	
127	    /// System-owned. Monotonically advances via transactional get + set in
128	    /// the new-message Cloud Function (SAD Â§9 invariant #3).
129	    DateTime? lastMessageAt,
130	
131	    /// System-owned. Server timestamp on every write regardless of actor.
132	    DateTime? updatedAt,
133	
134	    // ---- Timestamps (immutable after create) ----
135	    required DateTime createdAt,
136	  }) = _Project;
137	
138	  factory Project.fromJson(Map<String, dynamic> json) =>
139	      _$ProjectFromJson(json);
140	
141	  const Project._();
142	
143	  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
144	  /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).
145	  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
146	}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"projects[/']|collection\\('projects'|collection\\(\\\"projects\\\"|ProjectRepo\\(|createDraft\\(\" -n ." in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:21:48.663929Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.3 seconds
Output:
rg: regex parse error:
    (?:projects[/']|collection\('projects'|collection\(\)
    ^
error: unclosed group

 exited 1 in 335ms:
rg: regex parse error:
    (?:projects[/']|collection\('projects'|collection\(\)
    ^
error: unclosed group

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"collection\\(['\\\"]projects['\\\"]\\)|createDraft\\(\" -n" in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:21:57.333127Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
The string is missing the terminator: '.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

 exited 1 in 367ms:
The string is missing the terminator: '.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : TerminatorExpectedAtEndOfString
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg 'collection\\([\"'']projects[\"'']\\)|createDraft\\(' -n" in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:22:06.116844Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 378ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "createDraft" -n' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:22:08.718523Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 392ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Location; Get-ChildItem -Name | Select-Object -First 20; Select-String -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart -Pattern createDraft" in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:

Path                                    
----                                    
C:\Alok\Business Projects\Almira-Project
.claude
.dart_tool
.firebase
.github
.idea
.remember
.serena
.tmp-xdg
apps
assets
docs
functions
packages
tools
_bmad
_bmad-output
.codex-review-passed
.firebaserc
.gitignore
analysis_options.yaml

IgnoreCase : True
LineNumber : 465
Line       :   /// Called only from customer_app via DraftController._createDraftProject.
Filename   : project_repo.dart
Path       : C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart
Pattern    : createDraft
Context    : 
Matches    : {0}


IgnoreCase : True
LineNumber : 467
Line       :   Future<String> createDraft({
Filename   : project_repo.dart
Path       : C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart
Pattern    : createDraft
Context    : 
Matches    : {0}


IgnoreCase : True
LineNumber : 489
Line       :     _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
Filename   : project_repo.dart
Path       : C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart
Pattern    : createDraft
Context    : 
Matches    : {0}




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "createDraft"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 380ms:
apps/customer_app/lib/features/project/draft_controller.dart:149:      await _createDraftProject(updatedItems);
apps/customer_app/lib/features/project/draft_controller.dart:231:      await _createDraftProject(updatedItems);
apps/customer_app/lib/features/project/draft_controller.dart:261:  Future<void> _createDraftProject(List<LineItem> items) async {
docs/reviews/codex-20260428-1919-final.md:9102:      await _createDraftProject(updatedItems);
docs/reviews/codex-20260428-1919-final.md:9184:      await _createDraftProject(updatedItems);
docs/reviews/codex-20260428-1919-final.md:9214:  Future<void> _createDraftProject(List<LineItem> items) async {
firestore.rules:425:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
packages/lib_core/lib/src/repositories/project_repo.dart:465:  /// Called only from customer_app via DraftController._createDraftProject.
packages/lib_core/lib/src/repositories/project_repo.dart:467:  Future<String> createDraft({
packages/lib_core/lib/src/repositories/project_repo.dart:489:    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
packages/lib_core/test/repositories/project_repo_test.dart:128:      // field stays at whatever createDraft seeded (0). The Triple Zero
packages/lib_core/test/repositories/project_repo_test.dart:748:  // Phase 2 new methods: createDraft, applyCustomerDraftLineItemPatch,
packages/lib_core/test/repositories/project_repo_test.dart:766:    // createDraft
packages/lib_core/test/repositories/project_repo_test.dart:769:    test('createDraft stores document with correct fields', () async {
packages/lib_core/test/repositories/project_repo_test.dart:770:      final id = await repo.createDraft(
packages/lib_core/test/repositories/project_repo_test.dart:793:      final id = await repo.createDraft(
packages/lib_core/test/repositories/project_repo_test.dart:856:      final id = await repo.createDraft(
tools/src/cross_tenant_integrity.test.ts:1179:    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
tools/src/cross_tenant_integrity.test.ts:1206:      // (it is part of the existing ProjectRepo.createDraft body) but
tools/src/cross_tenant_integrity.test.ts:1232:    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
tools/src/cross_tenant_integrity.test.ts:1235:      // ProjectRepo.createDraft body (which writes 0).
tools/src/cross_tenant_integrity.test.ts:1280:    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
tools/src/cross_tenant_integrity.test.ts:1281:      // Mirrors the EXACT body that ProjectRepo.createDraft writes

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\project\\draft_controller.dart | Select-Object -Skip 240 -First 80 | ForEach-Object -Begin {"'$i=241} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 444ms:
241	
242	    final shopId = ref.read(shopIdProviderProvider).shopId;
243	    final projectRepo = ProjectRepo(
244	      firestore: FirebaseFirestore.instance,
245	      shopIdProvider: ShopIdProvider(shopId),
246	    );
247	
248	    await projectRepo.applyCustomerCancelPatch(
249	      current.project!.projectId,
250	      const ProjectCustomerCancelPatch(),
251	    );
252	
253	    // Reset draft state.
254	    state = const AsyncData(DraftState(project: null, lineItems: []));
255	  }
256	
257	  // ---------------------------------------------------------------------------
258	  // Private helpers
259	  // ---------------------------------------------------------------------------
260	
261	  Future<void> _createDraftProject(List<LineItem> items) async {
262	    final authProvider = ref.read(authProviderInstanceProvider);
263	    final user = authProvider.currentUser;
264	    if (user == null) return;
265	
266	    final shopId = ref.read(shopIdProviderProvider).shopId;
267	    final firestore = FirebaseFirestore.instance;
268	
269	    final projectId = _generateId();
270	    final now = DateTime.now();
271	
272	    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.
273	    final totalAmount = items.fold<int>(
274	      0,
275	      (sum, item) => sum + item.lineTotalInr,
276	    );
277	    final projectData = <String, dynamic>{
278	      'projectId': projectId,
279	      'shopId': shopId,
280	      'customerId': user.uid,
281	      'customerUid': user.uid,
282	      'state': 'draft',
283	      'totalAmount': totalAmount,
284	      'amountReceivedByShop': 0,
285	      'lineItemsCount': items.length,
286	      'lineItems': items.map((e) => e.toJson()).toList(),
287	      'unreadCountForCustomer': 0,
288	      'unreadCountForShopkeeper': 0,
289	      'createdAt': FieldValue.serverTimestamp(),
290	      'updatedAt': FieldValue.serverTimestamp(),
291	    };
292	
293	    await firestore
294	        .collection('shops')
295	        .doc(shopId)
296	        .collection('projects')
297	        .doc(projectId)
298	        .set(projectData);
299	
300	    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
301	    // decisionCircleEnabled is a Remote Config flag (default: true).
302	    // Check via FirebaseRemoteConfig.instance.
303	    final dcEnabled = FirebaseRemoteConfig.instance
304	        .getBool(FeatureFlags.decisionCircleEnabled);
305	    if (dcEnabled) {
306	      await firestore
307	          .collection('shops')
308	          .doc(shopId)
309	          .collection('decision_circles')
310	          .doc(projectId)
311	          .set(<String, dynamic>{
312	        'projectId': projectId,
313	        'shopId': shopId,
314	        'primaryCustomerUid': user.uid,
315	        'participants': [
316	          {
317	            'sessionId': user.uid,
318	            'personaLabel': 'à¤®à¥ˆà¤‚',
319	            'lastSeenAt': FieldValue.serverTimestamp(),
320	          },

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\project\\draft_controller.dart | Select-Object -Skip 320 -First 80 | ForEach-Object -Begin {"'$i=321} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
321	        ],
322	        'createdAt': FieldValue.serverTimestamp(),
323	      });
324	    }
325	
326	    final project = Project(
327	      projectId: projectId,
328	      shopId: shopId,
329	      customerId: user.uid,
330	      customerUid: user.uid,
331	      state: ProjectState.draft,
332	      lineItems: items,
333	      createdAt: now,
334	    );
335	
336	    state = AsyncData(DraftState(project: project, lineItems: items));
337	  }
338	
339	  Future<void> _updateDraftLineItems(
340	    String projectId,
341	    List<LineItem> items,
342	  ) async {
343	    final shopId = ref.read(shopIdProviderProvider).shopId;
344	    final firestore = FirebaseFirestore.instance;
345	
346	    // Line items are operator-owned per the partition table. However, in the
347	    // draft state, the customer is building their list. The security rules
348	    // allow customer writes to lineItems when state == 'draft'. We write
349	    // directly because ProjectCustomerPatch does not include lineItems
350	    // (correct partition discipline). The security rule gates this.
351	    //
352	    // C3.2 AC #3: recompute lineItemsCount + totalAmount on every edit.
353	    final totalAmount = items.fold<int>(
354	      0,
355	      (sum, item) => sum + item.lineTotalInr,
356	    );
357	    await firestore
358	        .collection('shops')
359	        .doc(shopId)
360	        .collection('projects')
361	        .doc(projectId)
362	        .update({
363	      'lineItems': items.map((e) => e.toJson()).toList(),
364	      'lineItemsCount': items.length,
365	      'totalAmount': totalAmount,
366	      'updatedAt': FieldValue.serverTimestamp(),
367	    });
368	
369	    final current = state.valueOrNull;
370	    if (current != null && current.project != null) {
371	      state = AsyncData(current.copyWith(lineItems: items));
372	    }
373	  }
374	
375	  /// C3.2 AC #5: delete the Project document when the last line item is
376	  /// removed. The security rule allows customer delete when state == 'draft'.
377	  Future<void> _deleteProject(String projectId) async {
378	    final shopId = ref.read(shopIdProviderProvider).shopId;
379	    final firestore = FirebaseFirestore.instance;
380	
381	    await firestore
382	        .collection('shops')
383	        .doc(shopId)
384	        .collection('projects')
385	        .doc(projectId)
386	        .delete();
387	  }
388	
389	  /// Generate a Firestore-friendly unique ID.
390	  static String _generateId() {
391	    return FirebaseFirestore.instance.collection('_').doc().id;
392	  }
393	
394	  /// Normalize Firestore Timestamp â†’ ISO8601 string for Freezed fromJson.
395	  static Object? _normalizeTimestamp(Object? value) {
396	    if (value == null) return null;
397	    if (value is Timestamp) return value.toDate().toIso8601String();
398	    if (value is DateTime) return value.toIso8601String();
399	    return value;
400	  }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "callerShopMatchesOrUnset" -- firestore.rules docs tools apps packages functions' in C:\Alok\Business Projects\Almira-Project
 succeeded in 378ms:
firestore.rules:42:    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
firestore.rules:56:    function callerShopMatchesOrUnset(shopId) {
firestore.rules:409:        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
firestore.rules:431:                      && callerShopMatchesOrUnset(shopId)
firestore.rules:640:        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
firestore.rules:645:                      && callerShopMatchesOrUnset(shopId);
firestore.rules:782:                      && callerShopMatchesOrUnset(shopId);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -First 220 | ForEach-Object -Begin {"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 458ms:
1	// =============================================================================
2	// cross_tenant_integrity.test.ts
3	//
4	// THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
5	//
6	// Runs the actual `firestore.rules` file against the Firebase emulator and
7	// asserts that:
8	//   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
9	//   2. A shop_1 operator CANNOT write to any shop_0 collection
10	//   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
11	//   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
12	//      (interest, dueDate, overdueFee, etc. â€” ADR-010)
13	//   5. Anonymous users are scoped correctly
14	//
15	// NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
16	//   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
17	//   FakeFirebaseFirestore does NOT actually enforce security rules â€” it
18	//   simulates the data layer only. This TS test is therefore the actual rules
19	//   enforcement test (uses @firebase/rules-unit-testing against a live
20	//   emulator). The Dart-side counterpart instead validates SHAPE invariants
21	//   (every model has a shopId field) â€” complementary, not duplicate.
22	//
23	// Run: cd tools && npm run test:rules
24	// CI:  .github/workflows/ci-cross-tenant-test.yml
25	// =============================================================================
26	
27	import {
28	  assertFails,
29	  assertSucceeds,
30	  initializeTestEnvironment,
31	  RulesTestEnvironment,
32	} from '@firebase/rules-unit-testing';
33	import { readFileSync } from 'fs';
34	import { resolve } from 'path';
35	
36	const PROJECT_ID = 'yugma-dukaan-rules-test';
37	const RULES_PATH = resolve(__dirname, '../../firestore.rules');
38	
39	let testEnv: RulesTestEnvironment;
40	
41	beforeAll(async () => {
42	  testEnv = await initializeTestEnvironment({
43	    projectId: PROJECT_ID,
44	    firestore: {
45	      rules: readFileSync(RULES_PATH, 'utf8'),
46	      host: '127.0.0.1',
47	      port: 8080,
48	    },
49	  });
50	});
51	
52	afterAll(async () => {
53	  await testEnv.cleanup();
54	});
55	
56	beforeEach(async () => {
57	  await testEnv.clearFirestore();
58	
59	  // Seed shop_0 and shop_1 with one document of every entity type via the
60	  // privileged "withSecurityRulesDisabled" context.
61	  await testEnv.withSecurityRulesDisabled(async (ctx) => {
62	    const db = ctx.firestore();
63	
64	    for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
65	      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
66	      await db.collection('shops').doc(shopId).set({
67	        shopId,
68	        brandName: `Synthetic Shop ${shopId}`,
69	        ownerUid: `op-${shopId}-owner`,
70	        shopLifecycle: 'active',
71	        shopLifecycleChangedAt: new Date(),
72	      });
73	
74	      await db
75	        .collection('shops')
76	        .doc(shopId)
77	        .collection('theme')
78	        .doc('current')
79	        .set({ shopId, primaryColor: '#000', version: 1 });
80	
81	      await db
82	        .collection('shops')
83	        .doc(shopId)
84	        .collection('udhaarLedger')
85	        .doc('udh-1')
86	        .set({
87	          shopId,
88	          customerId: 'cust-1',
89	          recordedAmount: 10000,
90	          runningBalance: 10000,
91	          // SAD v1.0.4 RBI guardrail fields
92	          reminderOptInByBhaiya: false,
93	          reminderCountLifetime: 0,
94	          reminderCadenceDays: 14,
95	        });
96	
97	      // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout).
98	      await db
99	        .collection('shops')
100	        .doc(shopId)
101	        .collection('feedback')
102	        .doc('fb-seed-nps')
103	        .set({
104	          feedbackId: 'fb-seed-nps',
105	          shopId,
106	          type: 'customer_nps',
107	          authorUid: `cust-${shopId}-uid`,
108	          authorRole: 'customer',
109	          score: 9,
110	          createdAt: new Date(),
111	        });
112	
113	      await db.collection('operators').doc(`op-${shopId}-owner`).set({
114	        uid: `op-${shopId}-owner`,
115	        shopId,
116	        // Canonical role per Dart enum (bhaiya/beta/munshi). The
117	        // firestore.rules `isShopOperator` helper expects these names â€”
118	        // earlier 'shopkeeper' value was stale (drift Â§15.2.C resolved
119	        // on the rule side; the test seed lagged).
120	        role: 'bhaiya',
121	      });
122	
123	      // WS5.1 seed â€” chatThread for cross-tenant isolation tests.
124	      await db
125	        .collection('shops')
126	        .doc(shopId)
127	        .collection('chatThreads')
128	        .doc('thread-p1')
129	        .set({
130	          shopId,
131	          threadId: 'thread-p1',
132	          customerUid: `cust-${shopId}-uid`,
133	          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
134	          unreadCountForCustomer: 0,
135	          unreadCountForOperator: 1,
136	          lastMessagePreview: 'à¤¨à¤®à¤¸à¥à¤¤à¥‡',
137	          createdAt: new Date(),
138	        });
139	
140	      // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
141	      await db
142	        .collection('shops')
143	        .doc(shopId)
144	        .collection('decision_circles')
145	        .doc('dc-p1')
146	        .set({
147	          shopId,
148	          dcId: 'dc-p1',
149	          creatorUid: `cust-${shopId}-uid`,
150	          personas: [],
151	          createdAt: new Date(),
152	        });
153	
154	      // WS5.5 seeds â€” additional subcollections for expanded cross-tenant coverage.
155	
156	      await db
157	        .collection('shops')
158	        .doc(shopId)
159	        .collection('projects')
160	        .doc('proj-seed')
161	        .set({
162	          shopId,
163	          projectId: 'proj-seed',
164	          customerId: `cust-${shopId}-uid`,
165	          customerUid: `cust-${shopId}-uid`,
166	          state: 'draft',
167	          totalAmount: 25000,
168	          amountReceivedByShop: 0,
169	          lineItems: [],
170	          createdAt: new Date(),
171	        });
172	
173	      await db
174	        .collection('shops')
175	        .doc(shopId)
176	        .collection('customers')
177	        .doc(`cust-${shopId}-uid`)
178	        .set({
179	          shopId,
180	          customerId: `cust-${shopId}-uid`,
181	          isPhoneVerified: false,
182	          previousProjectIds: [],
183	          createdAt: new Date(),
184	        });
185	
186	      await db
187	        .collection('shops')
188	        .doc(shopId)
189	        .collection('customer_memory')
190	        .doc(`cust-${shopId}-uid`)
191	        .set({
192	          shopId,
193	          uid: `cust-${shopId}-uid`,
194	          notes: 'Test note',
195	          updatedAt: new Date(),
196	        });
197	
198	      await db
199	        .collection('shops')
200	        .doc(shopId)
201	        .collection('inventory')
202	        .doc('sku-seed')
203	        .set({
204	          shopId,
205	          skuId: 'sku-seed',
206	          nameHindi: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
207	          isActive: true,
208	          createdAt: new Date(),
209	        });
210	
211	      await db
212	        .collection('shops')
213	        .doc(shopId)
214	        .collection('voiceNotes')
215	        .doc('vn-seed')
216	        .set({
217	          shopId,
218	          voiceNoteId: 'vn-seed',
219	          authorUid: `op-${shopId}-owner`,
220	          storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 220 -First 260 | ForEach-Object -Begin {"'$i=221} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 452ms:
221	          createdAt: new Date(),
222	        });
223	
224	      await db
225	        .collection('shops')
226	        .doc(shopId)
227	        .collection('curatedShortlists')
228	        .doc('cs-seed')
229	        .set({
230	          shopId,
231	          shortlistId: 'cs-seed',
232	          occasion: 'shaadi',
233	          skuIdsInOrder: [],
234	          isActive: true,
235	          createdAt: new Date(),
236	        });
237	
238	      await db
239	        .collection('shops')
240	        .doc(shopId)
241	        .collection('golden_hour_photos')
242	        .doc('gh-seed')
243	        .set({
244	          shopId,
245	          photoId: 'gh-seed',
246	          operatorUid: `op-${shopId}-owner`,
247	          cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
248	          createdAt: new Date(),
249	        });
250	
251	      await db
252	        .collection('shops')
253	        .doc(shopId)
254	        .collection('telemetry')
255	        .doc('media-seed')
256	        .set({
257	          shopId,
258	          period: '2026-04',
259	          voiceNoteMinutes: 0,
260	          imageCount: 0,
261	          updatedAt: new Date(),
262	        });
263	
264	      await db
265	        .collection('shops')
266	        .doc(shopId)
267	        .collection('today_tasks')
268	        .doc('task-seed')
269	        .set({
270	          shopId,
271	          taskId: 'task-seed',
272	          operatorUid: `op-${shopId}-owner`,
273	          completed: false,
274	          createdAt: new Date(),
275	        });
276	
277	      // /shops/{shopId}/operators â€” shop-scoped subcollection (distinct from
278	      // the top-level /operators/{uid} collection seeded above).
279	      await db
280	        .collection('shops')
281	        .doc(shopId)
282	        .collection('operators')
283	        .doc(`op-${shopId}-owner`)
284	        .set({
285	          uid: `op-${shopId}-owner`,
286	          shopId,
287	          role: 'bhaiya',
288	        });
289	    }
290	
291	    // WS5.3 seed â€” global system doc. Written via Admin SDK (rules-disabled)
292	    // to mirror how Cloud Functions write it. Client reads are gated by
293	    // isYugmaAdmin() â€” shop operators and customers must never reach this.
294	    await db.collection('system').doc('audit_results').set({
295	      createdAt: new Date(),
296	      summary: { flagged: 0, checked: 0 },
297	    });
298	  });
299	});
300	
301	// -----------------------------------------------------------------------------
302	// Helpers
303	// -----------------------------------------------------------------------------
304	
305	function ctxAsShopOperator(shopId: string) {
306	  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
307	    shopId,
308	    // Canonical role per Dart enum + rule helper (drift Â§15.2.C).
309	    role: 'bhaiya',
310	    firebase: { sign_in_provider: 'google.com' },
311	  });
312	}
313	
314	function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
315	  return testEnv.authenticatedContext(uid, {
316	    shopId,
317	    firebase: { sign_in_provider: 'phone' },
318	  });
319	}
320	
321	async function setShopLifecycle(
322	  shopId: string,
323	  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
324	): Promise<void> {
325	  await testEnv.withSecurityRulesDisabled(async (ctx) => {
326	    await ctx
327	      .firestore()
328	      .collection('shops')
329	      .doc(shopId)
330	      .update({ shopLifecycle: lifecycle });
331	  });
332	}
333	
334	// Sub-collections under /shops/{shopId} that contain PII / shop-private
335	// data and must NOT be readable across tenants.
336	// WS5.5: expanded from 4 to 10 â€” covers all shop-scoped subcollections
337	// whose read rules gate on isShopOperator/isShopMember/isCustomerOf rather
338	// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
339	// golden_hour_photos all use isSignedIn() and are intentionally public.
340	const PRIVATE_SUB_COLLECTIONS = [
341	  'udhaarLedger',
342	  'feedback',
343	  'projects',
344	  'customers',
345	  'customer_memory',
346	  'chatThreads',
347	  'decision_circles',
348	  'telemetry',
349	  'today_tasks',
350	  'operators',
351	];
352	
353	// Sub-collections that are intentionally readable by any signed-in user
354	// (the marketing site + customer apps need them for branding, catalog
355	// browsing, and runtime flags). Cross-tenant read here is DESIGN, not a leak.
356	// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
357	// â€” all use `allow read: if isSignedIn()`.
358	const PUBLIC_SUB_COLLECTIONS = [
359	  'theme',
360	  'featureFlags',
361	  'inventory',
362	  'voiceNotes',
363	  'curatedShortlists',
364	  'golden_hour_photos',
365	];
366	
367	// -----------------------------------------------------------------------------
368	// Test cases â€” PRD I6.4 ACs #5â€“#7
369	// -----------------------------------------------------------------------------
370	
371	describe('Cross-tenant integrity (rules.test)', () => {
372	  // ---- AC #5: cross-tenant READ rejection ----
373	
374	  describe('shop_1 operator â†’ shop_0 reads', () => {
375	    test.each(PRIVATE_SUB_COLLECTIONS)(
376	      'shop_1 operator cannot read /shops/shop_0/%s (private)',
377	      async (collection) => {
378	        const db = ctxAsShopOperator('shop_1').firestore();
379	        await assertFails(
380	          db.collection('shops').doc('shop_0').collection(collection).get(),
381	        );
382	      },
383	    );
384	
385	    test.each(PUBLIC_SUB_COLLECTIONS)(
386	      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
387	      async (collection) => {
388	        // Theme + feature-flag mirrors are intentionally signed-in-readable
389	        // so the marketing site and customer apps can render any shop's
390	        // branding without per-shop auth. Cross-tenant READ here is design,
391	        // not a leak â€” write paths remain shop-scoped (see operator write
392	        // rejection tests below).
393	        const db = ctxAsShopOperator('shop_1').firestore();
394	        await assertSucceeds(
395	          db.collection('shops').doc('shop_0').collection(collection).get(),
396	        );
397	      },
398	    );
399	
400	    test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',
401	      async () => {
402	        // The shop doc itself (brandName, ownerUid, lifecycle) is public
403	        // for marketing site discovery. PII lives under shop-scoped
404	        // sub-collections (customers/, customer_memory/, udhaarLedger/)
405	        // which are tenant-private â€” see PRIVATE_SUB_COLLECTIONS tests.
406	        const db = ctxAsShopOperator('shop_1').firestore();
407	        await assertSucceeds(db.collection('shops').doc('shop_0').get());
408	      },
409	    );
410	  });
411	
412	  // ---- AC #6: cross-tenant WRITE rejection ----
413	
414	  describe('shop_1 operator â†’ shop_0 writes', () => {
415	    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
416	      const db = ctxAsShopOperator('shop_1').firestore();
417	      await assertFails(
418	        db
419	          .collection('shops')
420	          .doc('shop_0')
421	          .collection('udhaarLedger')
422	          .add({
423	            shopId: 'shop_0',
424	            customerId: 'malicious',
425	            recordedAmount: 999,
426	            runningBalance: 999,
427	          }),
428	      );
429	    });
430	
431	    test('shop_1 operator cannot update shop_0/theme/current', async () => {
432	      const db = ctxAsShopOperator('shop_1').firestore();
433	      await assertFails(
434	        db
435	          .collection('shops')
436	          .doc('shop_0')
437	          .collection('theme')
438	          .doc('current')
439	          .update({ primaryColor: '#FF0000' }),
440	      );
441	    });
442	  });
443	
444	  // ---- Sanity: same-shop reads/writes succeed (no false positives) ----
445	
446	  describe('shop_1 operator â†’ shop_1 reads (must succeed)', () => {
447	    test('shop_1 operator can read /shops/shop_1', async () => {
448	      const db = ctxAsShopOperator('shop_1').firestore();
449	      await assertSucceeds(db.collection('shops').doc('shop_1').get());
450	    });
451	
452	    test('shop_1 operator can read /shops/shop_1/theme/current', async () => {
453	      const db = ctxAsShopOperator('shop_1').firestore();
454	      await assertSucceeds(
455	        db
456	          .collection('shops')
457	          .doc('shop_1')
458	          .collection('theme')
459	          .doc('current')
460	          .get(),
461	      );
462	    });
463	  });
464	
465	  // ---- AC #7: udhaar forbidden vocabulary (ADR-010) ----
466	
467	  describe('udhaar ledger forbidden vocabulary (ADR-010)', () => {
468	    const FORBIDDEN_FIELDS = [
469	      'interest',
470	      'interestRate',
471	      'overdueFee',
472	      'dueDate',
473	      'lendingTerms',
474	      'borrowerObligation',
475	      'defaultStatus',
476	      'collectionAttempt',
477	    ];
478	
479	    test.each(FORBIDDEN_FIELDS)(
480	      'rejects udhaar write containing forbidden field: %s',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\package.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat c813a32453633c2625564cc97cd4287d98e4e090; git diff --name-only c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
 .remember/remember.md                    |  14 ++++
 firestore.rules                          |  42 +++++++++-
 snap_now2.png                            | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts | 133 +++++++++++++++++++++++++++++++
 4 files changed, 187 insertions(+), 2 deletions(-)
.remember/remember.md
firestore.rules
snap_now2.png
tools/src/cross_tenant_integrity.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"collection('projects')\" -- \"*.dart\" \"*.ts\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
apps/customer_app/lib/features/chat/chat_controller.dart:283:          .collection('projects')
apps/customer_app/lib/features/orders/order_detail_screen.dart:42:      .collection('projects')
apps/customer_app/lib/features/orders/order_list_screen.dart:40:      .collection('projects')
apps/customer_app/lib/features/project/draft_controller.dart:87:          .collection('projects')
apps/customer_app/lib/features/project/draft_controller.dart:296:        .collection('projects')
apps/customer_app/lib/features/project/draft_controller.dart:360:        .collection('projects')
apps/customer_app/lib/features/project/draft_controller.dart:384:        .collection('projects')
apps/customer_app/test/features/project/payment_controller_test.dart:35:        firestore.collection('shops').doc(_shopId).collection('projects');
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:266:                .collection('projects')
apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart:37:      .collection('projects')
apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart:56:      .collection('projects')
apps/shopkeeper_app/lib/features/orders/active_projects_controller.dart:45:      .collection('projects')
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:88:      .collection('projects')
apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart:32:      .collection('projects')
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:50:      .collection('projects')
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:118:          .collection('projects')
functions/src/join_decision_circle.ts:249:          .collection('projects')
functions/src/shop_deactivation_sweep.ts:251:            .collection('projects')
packages/lib_core/lib/src/repositories/project_repo.dart:81:      .collection('projects');
packages/lib_core/lib/src/repositories/udhaar_ledger_repo.dart:72:        .collection('projects')
packages/lib_core/test/cross_tenant_integrity_test.dart:300:            .collection('projects')
packages/lib_core/test/cross_tenant_integrity_test.dart:321:            .collection('projects')
packages/lib_core/test/repositories/project_repo_test.dart:34:        firestore.collection('shops').doc(shopId).collection('projects');
tools/src/cross_tenant_integrity.test.ts:159:        .collection('projects')
tools/src/cross_tenant_integrity.test.ts:738:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:761:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:779:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:794:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:814:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1138:        db.collection('shops').doc('shop_0').collection('projects').add({
tools/src/cross_tenant_integrity.test.ts:1156:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1168:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1743:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1768:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1787:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1806:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1825:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1848:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1860:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1875:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1887:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1899:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1918:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1930:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1950:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:1986:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2012:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2027:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2044:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2059:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2078:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2093:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2109:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2130:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2149:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2167:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2184:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2207:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2229:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2257:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2273:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2290:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2312:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2333:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2354:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2373:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2394:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2415:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2437:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2462:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2481:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2500:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2519:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2539:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2559:          .collection('projects')
tools/src/cross_tenant_integrity.test.ts:2579:          .collection('projects')
tools/src/seed_synthetic_shop_0.ts:187:  batch.set(shopRef.collection('projects').doc('proj-1'), {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "Google|signInWith|sign_in_provider|anonymous|phone" -- apps functions packages | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:24:23.765596Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 399ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "signIn" -- apps packages functions | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 392ms:
apps/customer_app/lib/features/onboarding/onboarding_controller.dart:79:      user = await authProvider.signInAnonymous();
apps/shopkeeper_app/lib/features/auth/auth_controller.dart:97:  Future<void> signInWithGoogle() async {
apps/shopkeeper_app/lib/features/auth/auth_controller.dart:102:      final user = await authProvider.signInWithGoogle();
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:83:                      .signInWithGoogle();
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:211:                strings.signInWithGoogle,
apps/shopkeeper_app/test/inventory_test.dart:769:  Future<void> signInWithGoogle() async {}
apps/shopkeeper_app/test/widget_test.dart:196:      expect(hi.signInWithGoogle, isNotEmpty);
apps/shopkeeper_app/test/widget_test.dart:209:      expect(en.signInWithGoogle, isNotEmpty);
apps/shopkeeper_app/test/widget_test.dart:253:        hi.signInWithGoogle,
apps/shopkeeper_app/test/widget_test.dart:263:        en.signInWithGoogle,
apps/shopkeeper_app/test/widget_test.dart:299:      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
apps/shopkeeper_app/test/widget_test.dart:559:  Future<void> signInWithGoogle() async {}
packages/lib_core/lib/src/adapters/auth_provider.dart:206:/// the failed-link exception and call `signInWithCredential` with it —
packages/lib_core/lib/src/adapters/auth_provider.dart:240:///   2. [signInAnonymous] is idempotent — calling it on an already-anonymous
packages/lib_core/lib/src/adapters/auth_provider.dart:258:  Future<AppUser> signInAnonymous();
packages/lib_core/lib/src/adapters/auth_provider.dart:286:  Future<AppUser> signInWithGoogle();
packages/lib_core/lib/src/adapters/auth_provider_email_magic_link.dart:31:  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
packages/lib_core/lib/src/adapters/auth_provider_email_magic_link.dart:64:  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:58:  Future<AppUser> signInAnonymous() async {
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:66:      final cred = await _auth.signInAnonymously();
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:196:        // call signInWithCredential with it, which signs into the
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:211:            final signInResult = await _auth.signInWithCredential(recovered);
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:212:            final destUser = signInResult.user;
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:216:                'collision recovery signInWithCredential returned null user',
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:231:              'collision recovery signInWithCredential failed: '
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:244:      final cred = await _auth.signInWithCredential(credential);
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:249:          'signInWithCredential returned null user',
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:265:  Future<AppUser> signInWithGoogle() async {
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:271:      googleUser = await _googleSignIn.signIn();
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:273:      _log.severe('GoogleSignIn.signIn() failed: $e\n$st');
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:312:      final cred = await _auth.signInWithCredential(credential);
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:317:          'Google signInWithCredential returned null user',
packages/lib_core/lib/src/adapters/auth_provider_msg91.dart:44:  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
packages/lib_core/lib/src/adapters/auth_provider_msg91.dart:75:  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
packages/lib_core/lib/src/adapters/auth_provider_upi_only.dart:32:  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
packages/lib_core/lib/src/adapters/auth_provider_upi_only.dart:58:  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
packages/lib_core/lib/src/locale/strings_base.dart:536:  String get signInWithGoogle;
packages/lib_core/lib/src/locale/strings_en.dart:474:  String get signInWithGoogle => 'Sign in with Google';
packages/lib_core/lib/src/locale/strings_hi.dart:477:  String get signInWithGoogle => 'Google से sign in कीजिए';
packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart:254:      // e.credential + signInWithCredential. The exception carries the
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:5://   - signInAnonymous (idempotent + first-call)
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:32:    // signInAnonymous
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:35:    group('signInAnonymous', () {
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:37:        final user = await provider.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:46:        final first = await provider.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:47:        final second = await provider.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:55:        final user = await provider.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:72:        await provider.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:91:          await provider.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:134:    // signInWithGoogle
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:137:    group('signInWithGoogle', () {
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:143:            provider.signInWithGoogle(),
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:6://   2. Delegate signInAnonymous + signInWithGoogle + signOut to a wrapped
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:45:        'signInAnonymous delegates to the firebase wrapper', // skip: platform plugin not available in CI test env
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:47:      final user = await stub.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:72:      await stub.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:90:        'signInAnonymous delegates', // skip: platform plugin not available in CI test env
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:92:      final user = await stub.signInAnonymous();
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:132:        'signInAnonymous delegates', // skip: platform plugin not available in CI test env
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:134:      final user = await stub.signInAnonymous();
packages/lib_core/test/locale/strings_test.dart:162:    'signInWithGoogle': s.signInWithGoogle,
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:60:/// via signInWithCredential(e.credential).
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:92:  Future<AppUser> signInAnonymous() async {
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:93:    final cred = await _anonymousMockAuth.signInAnonymously();
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:117:    // signInWithCredential to sign into the existing dest UID, and
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:136:  Future<AppUser> signInWithGoogle() {
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:171:  Future<AppUser> signInAnonymous() async {
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:204:  Future<AppUser> signInWithGoogle() => throw UnimplementedError();
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:239:      final user = await authProvider.signInAnonymous();
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:299:      final anonUser = await authProvider.signInAnonymous();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\shopkeeper_app\\lib\\features\\auth\\auth_controller.dart | Select-Object -First 160 | ForEach-Object -Begin {"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 418ms:
1	// =============================================================================
2	// AuthController â€” Riverpod AsyncNotifier for the shopkeeper ops app.
3	//
4	// Flow: Google sign-in --> load Operator doc --> determine role --> signal
5	// ready or unauthorized per S4.1 ACs #1-6.
6	//
7	// Edge cases:
8	//   - No network: cached operator doc allows offline read-only access
9	//   - Operator doc deleted while signed in: permission-denied
10	//   - Multiple Google accounts: standard account picker via AuthProvider
11	// =============================================================================
12	
13	import 'dart:async';
14	
15	import 'package:cloud_firestore/cloud_firestore.dart';
16	import 'package:flutter_riverpod/flutter_riverpod.dart';
17	import 'package:lib_core/lib_core.dart';
18	import 'package:logging/logging.dart';
19	import 'package:shared_preferences/shared_preferences.dart';
20	
21	import '../../main.dart';
22	
23	/// The resolved auth state for the ops app.
24	enum OpsAuthStatus {
25	  /// Not yet determined â€” splash screen should be showing.
26	  loading,
27	
28	  /// No Google session â€” show the sign-in screen.
29	  signedOut,
30	
31	  /// Google session exists but no operator doc found.
32	  unauthorized,
33	
34	  /// Operator doc found and valid â€” grant scoped access.
35	  authorized,
36	
37	  /// Operator doc was deleted while signed in.
38	  permissionRevoked,
39	}
40	
41	/// Holds the operator's resolved state after sign-in.
42	class OpsAuthState {
43	  const OpsAuthState({
44	    required this.status,
45	    this.user,
46	    this.operator,
47	  });
48	
49	  final OpsAuthStatus status;
50	  final AppUser? user;
51	  final Operator? operator;
52	
53	  /// Factory for the initial loading state.
54	  static const loading = OpsAuthState(status: OpsAuthStatus.loading);
55	
56	  /// Factory for signed-out state.
57	  static const signedOut = OpsAuthState(status: OpsAuthStatus.signedOut);
58	}
59	
60	/// Auth controller provider for the ops app.
61	final opsAuthControllerProvider =
62	    AsyncNotifierProvider<OpsAuthController, OpsAuthState>(
63	  OpsAuthController.new,
64	);
65	
66	/// The ops auth controller. Manages:
67	/// 1. Google sign-in via AuthProvider
68	/// 2. Operator doc lookup via OperatorRepo
69	/// 3. Reactive operator doc watching (deletion detection)
70	/// 4. Sign-out with local storage cleanup
71	class OpsAuthController extends AsyncNotifier<OpsAuthState> {
72	  static final Logger _log = Logger('OpsAuthController');
73	
74	  StreamSubscription<Operator?>? _operatorWatchSub;
75	
76	  @override
77	  Future<OpsAuthState> build() async {
78	    // Clean up operator watch when provider is disposed.
79	    ref.onDispose(() {
80	      _operatorWatchSub?.cancel();
81	    });
82	
83	    final authProvider = ref.read(shopkeeperAuthProviderInstance);
84	    final currentUser = authProvider.currentUser;
85	
86	    if (currentUser == null ||
87	        currentUser.tier == AuthTier.signedOut ||
88	        currentUser.isAnonymous) {
89	      return OpsAuthState.signedOut;
90	    }
91	
92	    // User has a persisted Google session â€” check operator doc.
93	    return _resolveOperator(currentUser);
94	  }
95	
96	  /// Trigger the Google sign-in flow and resolve operator status.
97	  Future<void> signInWithGoogle() async {
98	    state = const AsyncValue.loading();
99	
100	    state = await AsyncValue.guard(() async {
101	      final authProvider = ref.read(shopkeeperAuthProviderInstance);
102	      final user = await authProvider.signInWithGoogle();
103	      return _resolveOperator(user);
104	    });
105	  }
106	
107	  /// Sign out: cancel watches, clear local storage, reset state.
108	  Future<void> signOut() async {
109	    _operatorWatchSub?.cancel();
110	    _operatorWatchSub = null;
111	
112	    final authProvider = ref.read(shopkeeperAuthProviderInstance);
113	    await authProvider.signOut();
114	
115	    // Clear any cached operator/task data from local storage.
116	    final prefs = await SharedPreferences.getInstance();
117	    await prefs.clear();
118	
119	    state = const AsyncValue.data(OpsAuthState.signedOut);
120	  }
121	
122	  /// Look up the operator doc and start watching for live changes.
123	  /// Role is resolved from ID-token claims (matching Firestore rule layer);
124	  /// the Operator doc provides displayName, email, joinedAt, permissions.
125	  Future<OpsAuthState> _resolveOperator(AppUser user) async {
126	    final authProvider = ref.read(shopkeeperAuthProviderInstance);
127	    final shopIdProvider = ref.read(shopIdProviderProvider);
128	    final firestore = FirebaseFirestore.instance;
129	    final operatorRepo = OperatorRepo(
130	      firestore: firestore,
131	      shopIdProvider: shopIdProvider,
132	    );
133	
134	    // Resolve role from token claims â€” this is what Firestore security rules
135	    // see on `request.auth.token.role`, so it is the authoritative source.
136	    final claims = await authProvider.getTokenClaims(forceRefresh: true);
137	    final roleStr = claims['role'] as String? ?? '';
138	    final role = OperatorRole.values.firstWhere(
139	      (r) => r.name == roleStr,
140	      orElse: () {
141	        _log.warning(
142	          'token claim "role" missing or unrecognised '
143	          '(got: "$roleStr") for uid=${user.uid} â€” falling back to beta',
144	        );
145	        return OperatorRole.beta;
146	      },
147	    );
148	
149	    try {
150	      final op = await operatorRepo.getByUid(user.uid);
151	
152	      if (op == null) {
153	        _log.info('operator doc not found for uid=${user.uid} â€” unauthorized');
154	        return OpsAuthState(
155	          status: OpsAuthStatus.unauthorized,
156	          user: user,
157	        );
158	      }
159	
160	      _log.info(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\shopkeeper_app\\lib\\features\\auth\\auth_controller.dart | Select-Object -Skip 160 -First 140 | ForEach-Object -Begin {"'$i=161} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
161	        'operator resolved: uid=${user.uid} role=${role.name} (from claims)',
162	      );
163	
164	      // Touch lastActiveAt for burnout telemetry (non-blocking).
165	      unawaited(operatorRepo.touchLastActive(user.uid));
166	
167	      // Start watching the operator doc for live deletions / role changes.
168	      _startOperatorWatch(operatorRepo, user.uid);
169	
170	      return OpsAuthState(
171	        status: OpsAuthStatus.authorized,
172	        user: user,
173	        // Role from token claims; rest (displayName, email, joinedAt,
174	        // permissions) from the Operator doc.
175	        operator: op.copyWith(role: role),
176	      );
177	    } on OperatorRepoException catch (e) {
178	      if (e.code == 'permission-denied') {
179	        return OpsAuthState(
180	          status: OpsAuthStatus.permissionRevoked,
181	          user: user,
182	        );
183	      }
184	      rethrow;
185	    }
186	  }
187	
188	  /// Watch the operator doc for live deletions. If the doc disappears
189	  /// while the user is signed in, transition to permissionRevoked.
190	  void _startOperatorWatch(OperatorRepo repo, String uid) {
191	    _operatorWatchSub?.cancel();
192	    _operatorWatchSub = repo.watchByUid(uid).listen(
193	      (op) {
194	        if (op == null) {
195	          _log.warning('operator doc deleted for uid=$uid â€” revoking access');
196	          state = AsyncValue.data(
197	            OpsAuthState(
198	              status: OpsAuthStatus.permissionRevoked,
199	              user: state.value?.user,
200	            ),
201	          );
202	        }
203	      },
204	      onError: (Object error) {
205	        _log.warning('operator watch error for uid=$uid: $error');
206	        if (error is FirebaseException && error.code == 'permission-denied') {
207	          state = AsyncValue.data(
208	            OpsAuthState(
209	              status: OpsAuthStatus.permissionRevoked,
210	              user: state.value?.user,
211	            ),
212	          );
213	        }
214	      },
215	    );
216	  }
217	}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\operator_repo.dart | Select-Object -First 200 | ForEach-Object -Begin {"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 418ms:
1	// =============================================================================
2	// OperatorRepo â€” read + write access to /shops/{shopId}/operators/{uid}.
3	//
4	// Scoped by ShopIdProvider. Writes are bhaiya-only at the rule layer
5	// (firestore.rules enforces isOperatorOf + role check); this repo does
6	// NOT duplicate the rule check client-side â€” it lets the rule reject
7	// unauthorized writes with the normalized exception surface.
8	//
9	// Consumed by:
10	//   - PRD S4.1 (Shopkeeper Google sign-in â€” first-time Operator read)
11	//   - PRD S4.2 (Multi-operator role-based access â€” read/write by bhaiya)
12	//   - PRD S4.12 (Shop settings â€” operator list management)
13	// =============================================================================
14	
15	import 'package:cloud_firestore/cloud_firestore.dart';
16	import 'package:logging/logging.dart';
17	
18	import '../models/operator.dart';
19	import '../shop_id_provider.dart';
20	
21	/// Normalized exceptions thrown by OperatorRepo.
22	class OperatorRepoException implements Exception {
23	  /// Wrap a code + message for UI-layer routing.
24	  const OperatorRepoException(this.code, this.message);
25	
26	  /// Stable code â€” matches FirebaseException codes where possible.
27	  final String code;
28	
29	  /// Human-readable message.
30	  final String message;
31	  @override
32	  String toString() => 'OperatorRepoException($code): $message';
33	}
34	
35	/// Repository for Operator documents.
36	class OperatorRepo {
37	  /// Construct with a Firestore instance + a ShopIdProvider that resolves
38	  /// the current tenant at call time.
39	  OperatorRepo({
40	    required FirebaseFirestore firestore,
41	    required ShopIdProvider shopIdProvider,
42	  })  : _firestore = firestore,
43	        _shopIdProvider = shopIdProvider;
44	
45	  final FirebaseFirestore _firestore;
46	  final ShopIdProvider _shopIdProvider;
47	  static final Logger _log = Logger('OperatorRepo');
48	
49	  CollectionReference<Map<String, dynamic>> _collection() => _firestore
50	      .collection('shops')
51	      .doc(_shopIdProvider.shopId)
52	      .collection('operators');
53	
54	  /// Read one Operator by Google UID.
55	  Future<Operator?> getByUid(String uid) async {
56	    try {
57	      final snap = await _collection().doc(uid).get();
58	      if (!snap.exists) return null;
59	      return Operator.fromJson(<String, dynamic>{
60	        ...snap.data()!,
61	        'uid': uid,
62	        'joinedAt': _normalizeTimestamp(snap.data()!['joinedAt']),
63	        'lastActiveAt': _normalizeTimestamp(snap.data()!['lastActiveAt']),
64	      });
65	    } on FirebaseException catch (e) {
66	      throw OperatorRepoException(
67	        e.code,
68	        'Failed to read operator $uid: ${e.message ?? e.code}',
69	      );
70	    }
71	  }
72	
73	  /// Stream one Operator doc. Used by the ops-app sign-in flow to
74	  /// reactively respond to role changes (e.g., bhaiya removes beta).
75	  Stream<Operator?> watchByUid(String uid) =>
76	      _collection().doc(uid).snapshots().map((snap) {
77	        if (!snap.exists) return null;
78	        final raw = snap.data()!;
79	        return Operator.fromJson(<String, dynamic>{
80	          ...raw,
81	          'uid': uid,
82	          'joinedAt': _normalizeTimestamp(raw['joinedAt']),
83	          'lastActiveAt': _normalizeTimestamp(raw['lastActiveAt']),
84	        });
85	      });
86	
87	  /// List all operators for the current shop. Used by S4.12 Settings.
88	  /// Returns an unordered list â€” UI sorts by role + displayName as needed.
89	  Future<List<Operator>> listAll() async {
90	    try {
91	      final snap = await _collection().get();
92	      return snap.docs.map((doc) {
93	        final raw = doc.data();
94	        return Operator.fromJson(<String, dynamic>{
95	          ...raw,
96	          'uid': doc.id,
97	          'joinedAt': _normalizeTimestamp(raw['joinedAt']),
98	          'lastActiveAt': _normalizeTimestamp(raw['lastActiveAt']),
99	        });
100	      }).toList();
101	    } on FirebaseException catch (e) {
102	      throw OperatorRepoException(
103	        e.code,
104	        'Failed to list operators: ${e.message ?? e.code}',
105	      );
106	    }
107	  }
108	
109	  /// Create a new Operator document. Called ONLY by the bhaiya via
110	  /// S4.12 Settings â†’ "Add operator" flow, OR by the initial shop
111	  /// onboarding manual Operator creation per PRD PQ-C locked answer
112	  /// (Yugma Labs ops creates the first Operator doc).
113	  Future<void> create(Operator operator) async {
114	    try {
115	      await _collection().doc(operator.uid).set(<String, dynamic>{
116	        ...operator.toJson(),
117	        'joinedAt': FieldValue.serverTimestamp(),
118	      });
119	      _log.info(
120	        'operator created: uid=${operator.uid} role=${operator.role.name}',
121	      );
122	    } on FirebaseException catch (e) {
123	      throw OperatorRepoException(
124	        e.code,
125	        'Failed to create operator ${operator.uid}: ${e.message ?? e.code}',
126	      );
127	    }
128	  }
129	
130	  /// Update the `lastActiveAt` timestamp for an operator. Called on every
131	  /// ops-app cold launch + periodically during active sessions to feed
132	  /// the S4.17 burnout telemetry (Brief R1 mitigation).
133	  Future<void> touchLastActive(String uid) async {
134	    try {
135	      await _collection().doc(uid).set(
136	        <String, dynamic>{'lastActiveAt': FieldValue.serverTimestamp()},
137	        SetOptions(merge: true),
138	      );
139	    } on FirebaseException catch (e) {
140	      _log.warning(
141	        'touchLastActive failed for uid=$uid: ${e.code} ${e.message}',
142	      );
143	      // Swallow â€” telemetry failures must not block the sign-in flow.
144	    }
145	  }
146	
147	  /// Normalize Firestore Timestamp â†’ ISO8601 for Freezed JSON round-trip.
148	  static Object? _normalizeTimestamp(Object? value) {
149	    if (value == null) return null;
150	    if (value is Timestamp) return value.toDate().toIso8601String();
151	    if (value is DateTime) return value.toIso8601String();
152	    return value;
153	  }
154	}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 700 -First 130 | ForEach-Object -Begin {"'$i=701} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
701	
702	    test(
703	      'theme/current writes are operator-only (customer partition rejection)',
704	      async () => {
705	        const db = ctxAsCustomer('shop_1').firestore();
706	        await assertFails(
707	          db
708	            .collection('shops')
709	            .doc('shop_1')
710	            .collection('theme')
711	            .doc('current')
712	            .update({ primaryColor: '#FFFFFF' }),
713	        );
714	      },
715	    );
716	  });
717	
718	  // -------------------------------------------------------------------------
719	  // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout)
720	  // -------------------------------------------------------------------------
721	
722	  // -------------------------------------------------------------------------
723	  // Â§15.1.B Triple Zero invariant â€” server-side rule enforcement
724	  // -------------------------------------------------------------------------
725	
726	  describe('Triple Zero invariant at project close (Â§15.1.B)', () => {
727	    async function seedProjectInDelivering(
728	      shopId: string,
729	      projectId: string,
730	      totalAmount: number,
731	      amountReceivedByShop: number,
732	    ): Promise<void> {
733	      await testEnv.withSecurityRulesDisabled(async (ctx) => {
734	        await ctx
735	          .firestore()
736	          .collection('shops')
737	          .doc(shopId)
738	          .collection('projects')
739	          .doc(projectId)
740	          .set({
741	            shopId,
742	            projectId,
743	            customerId: `cust-${shopId}-uid`,
744	            customerUid: `cust-${shopId}-uid`,
745	            state: 'delivering',
746	            totalAmount,
747	            amountReceivedByShop,
748	            lineItems: [],
749	            createdAt: new Date(),
750	          });
751	      });
752	    }
753	
754	    test('operator close with matched Triple Zero succeeds', async () => {
755	      await seedProjectInDelivering('shop_1', 'p-tz-ok', 25000, 25000);
756	      const db = ctxAsShopOperator('shop_1').firestore();
757	      await assertSucceeds(
758	        db
759	          .collection('shops')
760	          .doc('shop_1')
761	          .collection('projects')
762	          .doc('p-tz-ok')
763	          .update({ state: 'closed', updatedAt: new Date() }),
764	      );
765	    });
766	
767	    test('operator close with mismatched amounts is REJECTED', async () => {
768	      await seedProjectInDelivering('shop_1', 'p-tz-bad', 25000, 24000);
769	      const db = ctxAsShopOperator('shop_1').firestore();
770	      // The threat model: a REST client bypassing the Dart typed patches
771	      // tries to close while the shop received less than totalAmount.
772	      // Dart-side `Project.zeroCommissionSatisfied` would catch this in
773	      // the in-process patch path; this assertion proves the rule layer
774	      // catches it independently.
775	      await assertFails(
776	        db
777	          .collection('shops')
778	          .doc('shop_1')
779	          .collection('projects')
780	          .doc('p-tz-bad')
781	          .update({ state: 'closed', updatedAt: new Date() }),
782	      );
783	    });
784	
785	    test('operator close where mismatch is repaired in same write succeeds', async () => {
786	      await seedProjectInDelivering('shop_1', 'p-tz-fix', 25000, 24000);
787	      const db = ctxAsShopOperator('shop_1').firestore();
788	      // Same write that closes also corrects amountReceivedByShop to
789	      // match totalAmount â†’ invariant satisfied at write time.
790	      await assertSucceeds(
791	        db
792	          .collection('shops')
793	          .doc('shop_1')
794	          .collection('projects')
795	          .doc('p-tz-fix')
796	          .update({
797	            state: 'closed',
798	            amountReceivedByShop: 25000,
799	            updatedAt: new Date(),
800	          }),
801	      );
802	    });
803	
804	    test('non-close state transitions still allow transient mismatch', async () => {
805	      // Earlier states (draft â†’ negotiating, etc.) are allowed to have
806	      // amountReceivedByShop != totalAmount. The invariant is only
807	      // enforced AT close.
808	      await seedProjectInDelivering('shop_1', 'p-tz-draft', 25000, 0);
809	      const db = ctxAsShopOperator('shop_1').firestore();
810	      await assertSucceeds(
811	        db
812	          .collection('shops')
813	          .doc('shop_1')
814	          .collection('projects')
815	          .doc('p-tz-draft')
816	          .update({ totalAmount: 26000, updatedAt: new Date() }),
817	      );
818	    });
819	  });
820	
821	  describe('feedback collection (S4.17, SAD v1.0.4)', () => {
822	    test('shop_1 operator cannot read shop_0 feedback (cross-tenant)', async () => {
823	      const db = ctxAsShopOperator('shop_1').firestore();
824	      await assertFails(
825	        db.collection('shops').doc('shop_0').collection('feedback').get(),
826	      );
827	    });
828	
829	    test('shop_1 operator can read own shop_1 feedback', async () => {
830	      const db = ctxAsShopOperator('shop_1').firestore();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 1110 -First 80 | ForEach-Object -Begin {"'$i=1111} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
1111	      'shop_2 operator cannot read /shops/shop_1/%s',
1112	      async (collection) => {
1113	        const db = ctxAsShopOperator('shop_2').firestore();
1114	        await assertFails(
1115	          db.collection('shops').doc('shop_1').collection(collection).get(),
1116	        );
1117	      },
1118	    );
1119	
1120	    test('shop_2 operator can read own /shops/shop_2 doc (no false positive)', async () => {
1121	      const db = ctxAsShopOperator('shop_2').firestore();
1122	      await assertSucceeds(db.collection('shops').doc('shop_2').get());
1123	    });
1124	  });
1125	
1126	  // -------------------------------------------------------------------------
1127	  // Phase 1 â€” cross-tenant write hardening
1128	  // These tests are RED against the pre-Phase-1 rules. Each asserts a write
1129	  // that must be denied but was previously allowed due to missing guards.
1130	  // -------------------------------------------------------------------------
1131	
1132	  describe('Phase 1 â€” projects: cross-tenant create + ownership immutability', () => {
1133	    test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
1134	      // shop_1 op has shopId:'shop_1' claim â€” they must not be able to write
1135	      // into another shop's projects namespace even by setting shopId in data.
1136	      const db = ctxAsShopOperator('shop_1').firestore();
1137	      await assertFails(
1138	        db.collection('shops').doc('shop_0').collection('projects').add({
1139	          shopId: 'shop_0',
1140	          customerUid: 'op-shop_1-owner',
1141	          state: 'draft',
1142	          totalAmount: 0,
1143	          amountReceivedByShop: 0,
1144	          lineItems: [],
1145	          createdAt: new Date(),
1146	        }),
1147	      );
1148	    });
1149	
1150	    test('operator cannot mutate shopId on own project (ownership immutability)', async () => {
1151	      const db = ctxAsShopOperator('shop_0').firestore();
1152	      await assertFails(
1153	        db
1154	          .collection('shops')
1155	          .doc('shop_0')
1156	          .collection('projects')
1157	          .doc('proj-seed')
1158	          .update({ shopId: 'shop_1', updatedAt: new Date() }),
1159	      );
1160	    });
1161	
1162	    test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
1163	      const db = ctxAsShopOperator('shop_0').firestore();
1164	      await assertFails(
1165	        db
1166	          .collection('shops')
1167	          .doc('shop_0')
1168	          .collection('projects')
1169	          .doc('proj-seed')
1170	          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
1171	      );
1172	    });
1173	
1174	    // -------------------------------------------------------------------------
1175	    // Phase 5B â€” /projects create identity + money-state allowlist
1176	    //
1177	    // Adds three negative tests (customerId mismatch, amountReceivedByShop
1178	    // pre-pollution, settlement-field pre-set) and two green-path tests
1179	    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
1180	    // body â€” guards against the rule accidentally rejecting the live customer
1181	    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
1182	    // -------------------------------------------------------------------------
1183	
1184	    test('Phase 5B â€” project create rejects customerId mismatch', async () => {
1185	      const ctx = testEnv.authenticatedContext('alice', {
1186	        firebase: { sign_in_provider: 'anonymous' },
1187	      });
1188	      const db = ctx.firestore();
1189	      await assertFails(
1190	        db.doc('shops/shop_1/projects/p1').set({

codex
The patch fixes anonymous missing-claim reads but broadens the missing-shopId path to every signed-in provider. That creates a cross-tenant write/pollution path for non-anonymous users without a shopId claim.

Review comment:

- [P1] Restrict missing shopId claims to anonymous callers — C:\Alok\Business Projects\Almira-Project\firestore.rules:46-46
  When a signed-in non-anonymous token lacks the `shopId` custom claim (for example before claims are issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as allowed. That lets such users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by setting the document `shopId` to the path; the unset-claim bypass should be limited to `sign_in_provider == 'anonymous'` if it is only for pre-OTP customers.
2026-05-01T23:25:55.176313Z ERROR codex_core::session: failed to record rollout items: thread 019de5d7-fc7c-7120-bae1-bda2f7053245 not found
2026-05-01T23:25:55.233844Z ERROR codex_core::session: failed to record rollout items: thread 019de5d7-fbe4-7e73-9743-e2a6652886d8 not found
The patch fixes anonymous missing-claim reads but broadens the missing-shopId path to every signed-in provider. That creates a cross-tenant write/pollution path for non-anonymous users without a shopId claim.

Review comment:

- [P1] Restrict missing shopId claims to anonymous callers — C:\Alok\Business Projects\Almira-Project\firestore.rules:46-46
  When a signed-in non-anonymous token lacks the `shopId` custom claim (for example before claims are issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as allowed. That lets such users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by setting the document `shopId` to the path; the unset-claim bypass should be limited to `sign_in_provider == 'anonymous'` if it is only for pre-OTP customers.
