# UI Quality Bar — Yugma Dukaan

> Hindi-first, Tier-2/3 North India. Target: Sunil-bhaiya and wedding families from Harringtonganj market, Ayodhya. NOT a generic SaaS product.

## Design principles (from UX Spec v1.1 + frontend-design-bundle v1.1)

1. **भरोसा first** — shopkeeper face/identity is the hero of every customer-facing screen, not the product catalog.
2. **Hindi is the default language** — every string must exist in `strings_hi.dart` before `strings_en.dart`.
3. **Touch > navigation** — no deep menus; every key action within 2 taps.
4. **Devanagari readability at small sizes** — Tiro Devanagari Hindi for display, Mukta for body. Never Noto Sans Devanagari, Inter, or Roboto.
5. **Offline-graceful** — `YugmaConnectivityBanner` on every screen; skeleton cards while loading.
6. **Show, don't sutra** — real UI states, real data. No motivational quotes, no mythic copy.

## Typography (locked — do not deviate)

| Use | Font | Token |
|---|---|---|
| Devanagari display (Hindi headings) | Tiro Devanagari Hindi | `YugmaFonts.devaDisplay` |
| Devanagari body (Hindi body text) | Mukta | `YugmaFonts.devaBody` |
| English display | Fraunces | `YugmaFonts.enDisplay` |
| English body | EB Garamond | `YugmaFonts.enBody` |
| Numerals / amounts | DM Mono | `YugmaFonts.mono` |

Font payload constraints: ≤100KB Devanagari pair, ≤60KB English pair. Enforced by `tools/generate_devanagari_subset.sh`.

## Color rules

| Color | Token | Where it may appear |
|---|---|---|
| Oxblood `#7B1F1F` | `YugmaColors.commit` | EXACTLY 3 surfaces: commit button, payment success, udhaar acceptance |
| Primary (shop accent) | `YugmaColors.primary` / `ShopThemeTokens.shopAccent` | Branding, active states |
| Background | `YugmaColors.background` | All scaffold backgrounds |
| Text secondary | `YugmaColors.textSecondary` | Captions, supporting text |

Using oxblood anywhere outside the 3 sanctioned surfaces is a code-review block.

## Screen state requirements (every screen must handle all 4)

| State | Requirement |
|---|---|
| Loading | `YugmaSkeletonCard` — never a blank white screen |
| Empty | `YugmaEmptyState` with Hindi copy + actionable next step |
| Error | `YugmaErrorBanner` — recoverable with retry; never raw exception text |
| Loaded | Production-quality layout with actual data |

## Mobile UI expectations

- Cold start <3s on reference devices (Realme C21, Redmi 9, Tecno Spark 9T, Samsung M04, Lava Blaze 2 5G)
- All 5 reference devices must pass Devanagari rendering before release
- `ShopkeeperPresenceDock` persists as bottom dock on every customer-facing screen
- Fade + subtle slide transitions (`YugmaMotion.standard`, 300ms) — no jarring cuts
- Haptic feedback on primary actions (`HapticFeedback.lightImpact()`)
- Offline banner surfaced immediately on connectivity loss
- No English-only error text shown to users in Hindi locale

## Shopkeeper dashboard expectations

- Role-gated sections: inventory + chat visible to `bhaiya` + `beta`; udhaar to `bhaiya` + `munshi`
- Today's task card is always the top card — actionable, Hindi copy
- Analytics dashboard shows monthly metrics with delta arrows and 7-day bar chart
- NPS survey appears bi-weekly with 7-day snooze — never blocks dashboard
- Media spend tile shows Cloudinary % usage with 50/80/100% color thresholds

## Forbidden patterns (automatic review block)

| Anti-pattern | Why |
|---|---|
| Any of the forbidden vocabulary (see CLAUDE.md §3) | Domain integrity + RBI compliance |
| English strings on user-facing copy without Hindi equivalent | Hindi-first principle |
| Oxblood outside the 3 sanctioned surfaces | Brand integrity |
| Blank screen during loading | User trust |
| `FirebaseAuth` called directly from screens | Adapter bypass |
| `dahej` enum value reintroduced | Removed in commits `99d319c`, `c72cf1f` |
| Noto Sans Devanagari / Inter / Roboto | Typography lock |
| Generic SaaS polish (cards with generic icons, English-first layouts) | Wrong audience |
| Decision Circle as required schema | DC is a feature flag, not a schema foundation |

## Component library (lib_core shared components)

| Component | Path |
|---|---|
| `BharosaLanding` | `components/bharosa_landing/` |
| `ShortlistScreen`, `SkuDetailCard`, `CuratedShortlistCard` | `components/browse/` |
| `ChatBubble`, `PriceProposalBubble`, `ChatScreen` | `components/chat/` |
| `VoiceNotePlayer` | `components/voice_note_player.dart` |
| `YugmaAlertDialog`, `YugmaConnectivityBanner`, `YugmaEmptyState`, `YugmaErrorBanner`, `YugmaSkeletonCard` | `components/yugma_*.dart` |
