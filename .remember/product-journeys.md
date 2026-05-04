# Product Journeys — Yugma Dukaan

> 62/67 stories shipped (Sprint 23, 2026-04-12). 5 remaining. No admin web app exists — shopkeeper_app is the ops surface.

## Customer App Journeys

| Journey | Story IDs | Key screens | Evidence |
|---|---|---|---|
| Splash → Landing | B1.1 | `SplashScreen` → `BharosaLanding` | `router.dart` redirect chain |
| Browse SKUs | B1.4, B1.5 | `ShortlistScreen`, `SkuDetailCard` | `shortlist_providers.dart`, `browse/` components |
| Add to draft (My List) | C3.1, C3.2 | `DraftListScreen` | `draft_controller.dart` |
| Chat with bhaiya | P2.4, P2.5 | `CustomerChatScreen` | `chat_controller.dart`, `chat_bubble.dart` |
| Accept price proposal | C3.3 | `PriceProposalBubble` in chat | `price_proposal_bubble.dart` |
| Commit with OTP | C3.4 | `CommitScreen` | `commit_controller.dart` |
| Pay (UPI/COD/Bank) | C3.5–C3.7 | `PaymentScreen` | `payment_controller.dart`, UPI intent builder |
| Udhaar khaata accept | C3.8, C3.9 | `CustomerUdhaarScreen` | `customer_udhaar_screen.dart` |
| Track order timeline | C3.10 | `OrderListScreen`, `OrderDetailScreen` | state timeline widget |
| Delivery confirmation | C3.11 | `OrderDetailScreen` | server timestamp on closedAt |
| Deactivation FAQ | C3.12 | `DeactivationBanner`, `DeactivationFaqScreen` | `deactivation_banner.dart` |
| Persona toggle | P2.2 | `PersonaToggle` (7 options) | `persona_toggle.dart` |
| Elder UI tier | P2.3 | Large-text mode | `elder_tier_provider.dart`, `large_text_toggle.dart` |
| Voice note playback | P2.6 | Chat messages | `voice_playback_controller.dart` — fully wired with `just_audio`; fetches Firebase Storage URL then plays |
| Read receipt tracking | P2.7 | Chat bubbles | `read_tracking_controller.dart` |
| Large text toggle | P2.8 | Everywhere | `large_text_toggle.dart` |

## Shopkeeper App Journeys

| Journey | Story IDs | Key screens | Evidence |
|---|---|---|---|
| Sign in (Google) | S4.1 | `OpsSignInScreen` | `auth_controller.dart`, `sign_in_screen.dart` |
| Today's task card | S4.13 | `HomeDashboard` | `todays_task_card.dart`, `todays_task_seed.dart` |
| Inventory management | S4.3, S4.4 | `InventoryListScreen`, `CreateSkuScreen`, `EditSkuScreen` | `create_sku_controller.dart` |
| Golden Hour capture | S4.5 | `GoldenHourCaptureScreen` | `image_picker` with `ImageSource.camera` wired; AC #2 "raking light guide" is a placeholder icon/border |
| Active orders | S4.6, S4.7 | `ActiveProjectsScreen`, `ProjectDetailScreen` | `active_projects_controller.dart` |
| Chat + price proposals | S4.8, B1.7 | `ShopkeeperChatScreen` | `shopkeeper_chat_controller.dart` |
| Customer memory edit | S4.9 | `ProjectDetailScreen` bottom sheet | `CustomerMemoryRepo` |
| Udhaar ledger | S4.10 | `UdhaarListScreen`, `UdhaarDetailScreen` | RBI guardrails enforced |
| Analytics dashboard | S4.11 | `AnalyticsDashboardScreen` | monthly metrics + bar chart |
| Settings | S4.12 | `SettingsScreen` | writes ShopThemeTokens |
| Multi-operator roles | S4.2 | `RoleGate`, `BhaiyaOnlyGate`, `RoleSetGate` | `role_gate.dart` |
| NPS survey | S4.17 | `NpsCard` on dashboard | bi-weekly, 7-day snooze |
| Media spend tile | S4.16 | `HomeDashboard` | `media_spend_tile.dart` |
| Curation (shortlists) | B1.12 | `CurationScreen` | 6-tab drag-to-reorder |
| Greeting voice note | B1.8 | `GreetingManagementScreen` | record + replace, bumps theme version |
| SKU voice note | B1.6 | `EditSkuScreen` | `VoiceRecorderWidget` |
| Presence toggle | B1.9, B1.10 | `PresenceToggleScreen` | 4-state with return time |
| Shop deactivation | S4.19 | `ShopDeactivationScreen` | 3-tap dignified flow |

## Marketing Site Journeys (Astro)

| Journey | Status |
|---|---|
| Static brand landing page | Implemented |
| Greeting voice audio player | Shipped (M5.2) — `<audio>` element + play/pause |
| Catalog preview from Firestore | **IMPLEMENTED** — `fetch_shop_content.ts` fetches Firestore at Astro build time. Needs `FIREBASE_MARKETING_READONLY_SA_JSON` GitHub secret; falls back to hardcoded placeholder data without it. |
| Auto-rebuild on theme change | **IMPLEMENTED** — `triggerMarketingRebuild` CF fully written; triggers `marketing-ci.yml` via GitHub Actions API. Needs `GITHUB_PAT` Firebase secret (`firebase functions:secrets:set GITHUB_PAT`). |

## Remaining 5 Stories

| Story | Blocked on | Notes |
|---|---|---|
| M5.5 Build trigger automation | GITHUB_PAT secret | CF is implemented; `firebase functions:secrets:set GITHUB_PAT` needed |
| M5.3 Catalog preview public | FIREBASE_MARKETING_READONLY_SA_JSON secret | `fetch_shop_content.ts` is implemented; needs GitHub secret for production |
| S4.18 Repeat customer event | I6.10 (not in 67-story set) | May be deferred |
| E1 retrospective | — | Optional |
| E4 retrospective | — | Optional |

## Occasion enum (actual code — `curated_shortlist.dart`)

`ShortlistOccasion`: `shaadi | nayaGhar | betiKaGhar | replacement | budget | ladies`
Note: CLAUDE.md §6 glossary lists `gents` — **it does not exist in code**. `betiKaGhar` is the sixth value.

## UNKNOWNs

- Sunil-bhaiya real UPI VPA and bank details — placeholder `sunil@oksbi` in code
- I6.10 analytics infrastructure — not in 67-story set; S4.18 depends on it
- Whether 29 commits from Sprint 23 have been pushed to origin (check with `git log origin/main..HEAD`)
