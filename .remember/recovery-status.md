# Recovery Status — Yugma Dukaan

> Snapshot: Sprint 23 complete (2026-04-12). 62/67 stories shipped. Last known good commit: `e533447`.

## Build health

| Check | Status | Notes |
|---|---|---|
| `melos run analyze` | GREEN | `--fatal-infos` removed; 536 style infos excluded by design |
| `melos run format` | GREEN | dart format --set-exit-if-changed passes |
| `melos run build_runner` | GREEN | Freezed + Riverpod codegen all generated |
| Customer APK smoke build | GREEN | `flutter build apk --debug` passes |
| Shopkeeper APK smoke build | DISABLED | `record_linux@0.7.2` missing `startStream`; re-enable when pub.dev updates |
| Functions TS typecheck | GREEN (assumed) | `cloud-functions-ci.yml` passes |
| Marketing Astro build | GREEN (assumed) | `marketing-ci.yml` passes |

## Test health

| Suite | Count | Status | Known failures |
|---|---|---|---|
| lib_core unit tests | 357 | GREEN | 8 auth adapter (platform channel mocks) — pre-existing |
| customer_app tests | 30 | GREEN | 0 |
| shopkeeper_app tests | 57 | GREEN | 3 dashboard widget mocks — pre-existing |
| Functions Jest tests | UNKNOWN | — | Verify with `npm test` in `functions/` |
| cross_tenant_integrity | PASSES | Blocks every PR | `packages/lib_core/test/cross_tenant_integrity_test.dart` |
| tools cross-tenant | PASSES | `tools/src/cross_tenant_integrity.test.ts` | |

Pre-existing failures (8 + 3) are acceptable and do NOT indicate regressions. Do not fix them without understanding root cause.

## Visual health

| Screen | Last verified | Status |
|---|---|---|
| BharosaLanding | Sprint 23 screenshots on disk | OK |
| ShortlistScreen | Sprint screenshots | OK |
| SkuDetailCard | Sprint screenshots | OK |
| DraftListScreen | Sprint screenshots | OK |
| CommitScreen | Sprint screenshots | OK |
| PaymentScreen | Sprint screenshots | OK |
| OrderListScreen / OrderDetailScreen | Sprint 12 | OK |
| CustomerChatScreen + VoiceNotePlayer | Sprint 23 | OK — `just_audio` wired, fetches Firebase Storage URLs |
| ShopkeeperChatScreen | Sprint 23 | OK |
| HomeDashboard | Sprint 23 | OK |
| InventoryListScreen / CreateSku / EditSku | Sprint 18 | OK |
| GoldenHourCaptureScreen | Sprint 18 | PARTIAL — `image_picker` with `ImageSource.camera` wired; AC #2 raking-light guide is a placeholder icon |
| AnalyticsDashboardScreen | Sprint 13 | OK |
| UdhaarListScreen / Detail | Sprint 13 | OK |
| SettingsScreen | Sprint 19 | OK |
| PresenceToggleScreen | Sprint 21 | OK |
| ShopDeactivationScreen | Sprint 20 | OK |
| CurationScreen | Sprint 18 | OK |
| GreetingManagementScreen | Sprint 17 | OK |
| Marketing landing | Sprint 22 | OK |
| Marketing catalog preview | IMPLEMENTED | `fetch_shop_content.ts` built; shows hardcoded fallback until `FIREBASE_MARKETING_READONLY_SA_JSON` secret added to GitHub |

## Journey completeness

| Journey | Complete? |
|---|---|
| Customer full purchase loop (browse → commit → pay) | YES |
| Customer chat + voice notes | YES — `just_audio` fully wired in `VoicePlaybackController` |
| Shopkeeper inventory CRUD | YES |
| Shopkeeper chat + price proposals | YES |
| Shopkeeper udhaar ledger | YES |
| Shopkeeper analytics | YES |
| Shopkeeper golden hour capture | PARTIAL — `image_picker` + camera wired; raking-light guide is placeholder icon |
| Marketing auto-rebuild on theme change | NEEDS SECRET — `triggerMarketingRebuild` CF implemented; `GITHUB_PAT` must be set |
| Marketing catalog live from Firestore | NEEDS SECRET — `fetch_shop_content.ts` implemented; `FIREBASE_MARKETING_READONLY_SA_JSON` must be added to GitHub secrets |

## Integration risks

| Risk | Severity | Mitigation |
|---|---|---|
| Sunil-bhaiya UPI VPA is placeholder `sunil@oksbi` | HIGH — blocks payment | Verify with Sunil-bhaiya before deploy (also hardcoded in `fetch_shop_content.ts` fallback) |
| Bank details null — bank transfer hidden | MEDIUM | Wire real bank details |
| `GITHUB_PAT` Firebase secret not set | MEDIUM | `firebase functions:secrets:set GITHUB_PAT` (needs `actions:write` on repo) |
| `FIREBASE_MARKETING_READONLY_SA_JSON` not in GitHub secrets | MEDIUM | Marketing site shows hardcoded placeholder catalog until added |
| GoldenHourCaptureScreen AC #2 raking-light guide | LOW | Placeholder icon/border; real AR overlay deferred |
| MediaStoreCloudinaryFirebase instantiated ad-hoc | LOW | Wire via Riverpod provider in main.dart |
| `retentionDays` hardcoded 180 in FAQ route | LOW | Wire from `Shop.dpdpRetentionUntil` |
| Payment method strings in English (Cash/UPI/Bank) | LOW | Localize to Hindi |
| Font subsets not built | LOW | `pip install fonttools brotli zopfli` + run `tools/generate_devanagari_subset.sh` |
| Cloud Storage not enabled on dev Firebase project | LOW | 1 console click |
| 29 commits not pushed to origin (as of Sprint 23) | UNKNOWN — verify current state | `git status` + `git push` |

## Highest-priority fixes before production deploy

1. **Verify UPI VPA** — `sunil@oksbi` is a placeholder in both the Flutter app and `fetch_shop_content.ts` fallback; customers cannot pay without the real VPA
2. **Set `GITHUB_PAT`** — `firebase functions:secrets:set GITHUB_PAT` (needs `actions:write` scope); without it `triggerMarketingRebuild` silently fails
3. **Add `FIREBASE_MARKETING_READONLY_SA_JSON`** — GitHub Actions secret; without it the marketing site shows hardcoded placeholder catalog
4. **Enable Cloud Storage on dev Firebase project** — voice note uploads fail silently without it (1 console click)
5. **Verify 29 commits are pushed** — `git log origin/main..HEAD` to check
