#!/usr/bin/env bash
# =============================================================================
# generate_devanagari_subset.sh
# -----------------------------------------------------------------------------
# Subset the 5 Yugma Dukaan fonts to the minimum glyph coverage needed by
# strings_hi.dart + strings_en.dart, keeping the bundled payload under the
# PRD I6.9 AC #4 budget:
#
#   - Devanagari pair (Tiro Devanagari Hindi + Mukta):  â‰¤ 100 KB
#   - English + mono (Fraunces + EB Garamond + DM Mono): â‰¤  60 KB
#
# Per Brief Constraint 4 these 5 are the ONLY permitted fonts. Caveat,
# Inter, Roboto, Noto Sans Devanagari are forbidden as bundled assets
# (Noto is permitted ONLY as a runtime fallback when a glyph is missing
# from the subsetted bundle â€” see PRD I6.9 AC edge case #1).
#
# Per the "free features only" memory rule, all 5 fonts are from Google
# Fonts under Open Font License â€” zero cost, zero subscription. This
# script uses fonttools (BSD license) + curl â€” both free.
#
# -----------------------------------------------------------------------------
# PREREQUISITES
# -----------------------------------------------------------------------------
#
#   pip install fonttools brotli zopfli
#
# (brotli + zopfli enable woff2 / woff output â€” smaller than raw TTF.)
#
# -----------------------------------------------------------------------------
# USAGE
# -----------------------------------------------------------------------------
#
#   $ cd <project-root>
#   $ bash tools/generate_devanagari_subset.sh
#
# Outputs go to `assets/fonts/subset/` relative to the project root.
# The customer_app + shopkeeper_app pubspec.yaml files reference these
# paths under `flutter.fonts`.
#
# -----------------------------------------------------------------------------
# HOW IT WORKS
# -----------------------------------------------------------------------------
#
# 1. Download the current Google Fonts TTF for each of the 5 families.
# 2. Extract every Devanagari glyph actually used by strings_hi.dart via
#    a quick grep + sort | uniq pipeline.
# 3. Add the 200 most common Devanagari characters as a safety buffer
#    (listed in DEVANAGARI_COMMON_GLYPHS below).
# 4. Add the Latin Basic + Latin-1 Supplement ranges for English text.
# 5. Run pyftsubset with --text-file=... to produce woff2 output.
# 6. Report the final file sizes vs the PRD budget.
#
# -----------------------------------------------------------------------------
# NOTE on current Phase 1 state
# -----------------------------------------------------------------------------
#
# As of Phase 1.4 (2026-04-11), this script is shipped as the canonical
# pipeline but has NOT been run in CI. Running it once produces the
# subset font files which then get committed to `assets/fonts/subset/`.
# That "initial subset build" is a follow-up Phase 1.4.1 task that
# requires fonttools to be installed in the dev environment â€” see
# `docs/runbook/font-subset-build.md` for the one-time setup procedure.
#
# The Sprint 2 B1.1/B1.2 screens are the first consumers of these fonts.
# The initial subset must be built before those stories ship or the
# Devanagari strings will render in the system fallback font (ugly but
# not broken).
# =============================================================================

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Two output destinations:
#   - TTF goes into the lib_core package so Flutter's pubspec fonts: block
#     (declared in each app) can reach it via `packages/lib_core/...`.
#   - WOFF2 stays at the project-root mirror so the marketing site's A4
#     copy step (apps/marketing_site/public/fonts/) has a stable source.
OUT_DIR_TTF="$PROJECT_ROOT/packages/lib_core/assets/fonts/subset"
OUT_DIR_WOFF2="$PROJECT_ROOT/assets/fonts/subset"
OUT_DIR="$OUT_DIR_WOFF2" # back-compat var for log lines below
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$OUT_DIR_TTF" "$OUT_DIR_WOFF2"

# Pick a working Python interpreter. The Microsoft Store stub `python3` on
# Windows is not callable, so prefer `python` if available.
if command -v python >/dev/null 2>&1 && python -c "import fontTools" >/dev/null 2>&1; then
  PYBIN="python"
elif command -v python3 >/dev/null 2>&1 && python3 -c "import fontTools" >/dev/null 2>&1; then
  PYBIN="python3"
else
  echo "ERROR: no Python with fontTools found. Run: pip install fonttools brotli zopfli"
  exit 1
fi
echo "Using Python: $PYBIN ($($PYBIN --version))"

echo "============================================================"
echo "Yugma Dukaan font subset pipeline"
echo "Out: $OUT_DIR"
echo "============================================================"

# -----------------------------------------------------------------------------
# Font source URLs (Google Fonts direct TTF downloads)
# -----------------------------------------------------------------------------
# These are canonical Google Fonts repository raw URLs. If any URL 404s
# because Google moved the font, update the URL and the SHA (if tracked).

#
# Devanagari + DMMono only. Latin fonts (Fraunces, EB Garamond) live in
# the sibling `generate_latin_subset.sh` because they need a wider glyph
# range (Latin Basic + Extended-A) for arbitrary customer-name rendering.
# Note (2026-05-20): Mukta-Medium dropped (symmetric with Fraunces-Medium
# drop in generate_latin_subset.sh) to bring the Devanagari pair under the
# PRD I6.9 AC #4 100 KB budget. With all 3 Devanagari weights, the subset
# bottomed out at ~175 KB regardless of feature trimming â€” Devanagari's
# complex conjunct GSUB tables dominate the byte count. Code that uses
# FontWeight.w500 on Mukta falls back to faux-bold from Mukta-Regular.
# Visual penalty for Devanagari faux-bold is noticeable but accepted for
# the controlled demo pilot; revisit after pilot UX feedback.
declare -A FONT_URLS=(
  ["TiroDevanagariHindi-Regular"]="https://github.com/google/fonts/raw/main/ofl/tirodevanagarihindi/TiroDevanagariHindi-Regular.ttf"
  ["Mukta-Regular"]="https://github.com/google/fonts/raw/main/ofl/mukta/Mukta-Regular.ttf"
  ["DMMono-Regular"]="https://github.com/google/fonts/raw/main/ofl/dmmono/DMMono-Regular.ttf"
)

# -----------------------------------------------------------------------------
# Minimal Devanagari safety buffer (PRD I6.9 AC #4 budget compliance)
# -----------------------------------------------------------------------------
# The original 200-character safety buffer pushed the Devanagari pair past
# the 100 KB budget even after dropping Mukta-Medium and trimming layout
# features. To hit budget we narrow to the high-frequency Hindi base set:
# rare vowels, precomposed nukta consonants (Hindi composes these at runtime),
# rare matras, and mythic glyphs (banned by Brief Constraint 10) are dropped.
#
# If a new string later needs a dropped glyph, the Noto Sans Devanagari
# runtime fallback renders it per PRD I6.9 AC edge case #1. The auto-extract
# step above picks up every glyph actually used in current strings_hi.dart.
#
# IMPORTANT: glyphs in hardcoded strings OUTSIDE strings_hi.dart must be in
# this buffer explicitly â€” the auto-extract step won't catch them. Known
# hardcoded sources verified 2026-05-21:
#   - apps/customer_app/lib/features/auth/dpdp_consent_sheet.dart (DPDP notice)
#     uses à¤ž (U+091E) in "à¤µà¤¿à¤œà¥à¤žà¤¾à¤ªà¤¨"
#   - apps/marketing_site/src/pages/index.astro uses à¥ƒ (U+0943) in "à¤ªà¤‚à¤œà¥€à¤•à¥ƒà¤¤"
# If new hardcoded Hindi strings are added outside the locale files, scan them
# against this buffer and add any missing codepoints.

DEVANAGARI_COMMON_GLYPHS="à¤…à¤†à¤‡à¤ˆà¤‰à¤Šà¤à¤à¤“à¤”"  # 10 common vowels
DEVANAGARI_COMMON_GLYPHS+="à¤•à¤–à¤—à¤˜à¤šà¤›à¤œà¤à¤žà¤Ÿà¤ à¤¡à¤¢à¤¤à¤¥à¤¦à¤§à¤¨à¤ªà¤«à¤¬à¤­à¤®à¤¯à¤°à¤²à¤µà¤¶à¤·à¤¸à¤¹"  # 30 consonants (à¤ž added for hardcoded strings)
DEVANAGARI_COMMON_GLYPHS+="à¤¾à¤¿à¥€à¥à¥‚à¥ƒà¥‡à¥ˆà¥‹à¥Œà¥à¤‚à¤ƒ"  # 13 matras + marks (à¥ƒ added for hardcoded strings)
DEVANAGARI_COMMON_GLYPHS+="à¥¤à¥¥à¥¦à¥§à¥¨à¥©à¥ªà¥«à¥¬à¥­à¥®à¥¯"  # danda, double-danda, digits 0-9

# Latin basic + extended + common punctuation
LATIN_GLYPHS="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
LATIN_GLYPHS+="0123456789"
LATIN_GLYPHS+=".,;:?!\"'()[]{}<>-_/\\|@#%&*+=^~\`"
LATIN_GLYPHS+="â‚¹" # rupee sign â€” critical for prices

# -----------------------------------------------------------------------------
# Step 1 â€” Extract every glyph from strings_hi.dart + strings_en.dart
# -----------------------------------------------------------------------------

STRINGS_HI="$PROJECT_ROOT/packages/lib_core/lib/src/locale/strings_hi.dart"
STRINGS_EN="$PROJECT_ROOT/packages/lib_core/lib/src/locale/strings_en.dart"

if [[ ! -f "$STRINGS_HI" ]] || [[ ! -f "$STRINGS_EN" ]]; then
  echo "ERROR: strings_hi.dart or strings_en.dart not found â€” check paths."
  exit 1
fi

echo "Extracting glyphs from strings files..."
SOURCE_GLYPHS="$(cat "$STRINGS_HI" "$STRINGS_EN" | \
  "$PYBIN" -c "
import sys
sys.stdin.reconfigure(encoding='utf-8')
sys.stdout.reconfigure(encoding='utf-8')
chars = set()
for line in sys.stdin:
    for ch in line:
        if ord(ch) >= 32 and not ch.isspace():
            chars.add(ch)
print(''.join(sorted(chars)))
")"

GLYPH_FILE="$TMP_DIR/glyphs.txt"
printf '%s%s%s' "$SOURCE_GLYPHS" "$DEVANAGARI_COMMON_GLYPHS" "$LATIN_GLYPHS" \
  | "$PYBIN" -c "
import sys
sys.stdin.reconfigure(encoding='utf-8')
sys.stdout.reconfigure(encoding='utf-8')
chars = set(sys.stdin.read())
print(''.join(sorted(chars)), end='')
" > "$GLYPH_FILE"

GLYPH_COUNT="$("$PYBIN" -c "import sys; print(len(open(sys.argv[1], encoding='utf-8').read()))" "$GLYPH_FILE")"
echo "Total unique glyphs to subset: $GLYPH_COUNT"

# -----------------------------------------------------------------------------
# Step 2 â€” Download + subset each font
# -----------------------------------------------------------------------------

if ! command -v pyftsubset >/dev/null 2>&1; then
  echo "ERROR: pyftsubset not found. Run: pip install fonttools brotli zopfli"
  exit 1
fi

TOTAL_DEV_BYTES=0
TOTAL_EN_BYTES=0

# Emit BOTH .woff2 (for marketing-site self-hosting via @font-face) AND
# .ttf (for Flutter pubspec `fonts:` block â€” Flutter does not support
# woff2 in pubspec). The TTF carries the SAME glyph subset, so the
# bundle stays under PRD I6.9 AC #4 budget.
for font in "${!FONT_URLS[@]}"; do
  url="${FONT_URLS[$font]}"
  src_ttf="$TMP_DIR/${font}.ttf"
  out_woff2="$OUT_DIR_WOFF2/${font}.woff2"
  out_ttf="$OUT_DIR_TTF/${font}.ttf"

  echo ""
  echo "--- $font ---"
  echo "Downloading $url"
  if ! curl -sSL -o "$src_ttf" "$url"; then
    echo "FAILED to download $font â€” skipping"
    continue
  fi

  # Layout features kept: the Devanagari-specific OpenType shaping
  # features needed for correct conjunct + reph + nukta + halant rendering.
  # Plus kern/mark/ccmp for spacing. Generic features (calt, salt, dlig,
  # ssXX stylistic sets) are dropped â€” they aren't referenced by the
  # YugmaThemeExtension or any production widget, and dropping them
  # saves substantial bytes toward the PRD I6.9 AC #4 100 KB budget.
  # kern + locl dropped to recover ~3 KB after restoring à¤ž + à¥ƒ glyphs.
  # kern: Devanagari kerning is not critical for readability at app font sizes.
  # locl: locale-specific glyph variants not referenced by YugmaThemeExtension.
  # cjct: automatic Indic conjunct-consonant formation (à¤°à¤¦à¥à¤¦, à¤¡à¥à¤¯à¥‚à¤Ÿà¥€ etc.) â€” required.
  # dist: Tiro inter-element spacing â€” dropped. Adding dist pushes the pair to 104 KB
  #   (over budget). Spacing at pilot font sizes is acceptable without it; restore in
  #   Phase B if visual audit on Realme C21 flags spacing issues.
  DEVA_FEATURES="akhn,blwf,blws,half,haln,nukt,pres,psts,rkrf,rphf,abvs,abvm,blwm,pstf,vatu,cjct,mark,ccmp"

  # Subset â†’ woff2 (marketing site)
  pyftsubset "$src_ttf" \
    --text-file="$GLYPH_FILE" \
    --output-file="$out_woff2" \
    --flavor=woff2 \
    --with-zopfli \
    --no-hinting \
    --desubroutinize \
    --no-glyph-names \
    --drop-tables+=DSIG \
    --layout-features="$DEVA_FEATURES"

  # Subset â†’ TTF (Flutter pubspec). Same glyphs, no flavor flag = SFNT/TTF.
  pyftsubset "$src_ttf" \
    --text-file="$GLYPH_FILE" \
    --output-file="$out_ttf" \
    --no-hinting \
    --desubroutinize \
    --no-glyph-names \
    --drop-tables+=DSIG \
    --layout-features="$DEVA_FEATURES"

  size_woff2="$(stat -c '%s' "$out_woff2" 2>/dev/null || stat -f '%z' "$out_woff2")"
  size_ttf="$(stat -c '%s' "$out_ttf" 2>/dev/null || stat -f '%z' "$out_ttf")"
  printf 'Subset woff2: %s bytes (%s KB)\n' "$size_woff2" "$((size_woff2 / 1024))"
  printf 'Subset ttf:   %s bytes (%s KB)\n' "$size_ttf" "$((size_ttf / 1024))"

  # Budget tracked against woff2 (the bundle wire format for marketing).
  case "$font" in
    TiroDevanagariHindi-*|Mukta-*)
      TOTAL_DEV_BYTES=$((TOTAL_DEV_BYTES + size_woff2))
      ;;
    DMMono-*)
      TOTAL_EN_BYTES=$((TOTAL_EN_BYTES + size_woff2))
      ;;
  esac
done

# -----------------------------------------------------------------------------
# Step 3 â€” Report against PRD I6.9 AC #4 budget
# -----------------------------------------------------------------------------

echo ""
echo "============================================================"
echo "Budget check vs PRD I6.9 AC #4 (woff2 wire-format sizes):"
printf '  Devanagari pair (Tiro + Mukta-Regular): %s bytes (%s KB) â€” budget 102400 (100 KB)\n' \
  "$TOTAL_DEV_BYTES" "$((TOTAL_DEV_BYTES / 1024))"
printf '  DM Mono (numerals): %s bytes (%s KB) â€” informational\n' \
  "$TOTAL_EN_BYTES" "$((TOTAL_EN_BYTES / 1024))"

if [[ $TOTAL_DEV_BYTES -gt 102400 ]]; then
  echo "  WARNING: Devanagari pair exceeds 100 KB budget"
fi
echo "============================================================"
echo "Latin pair (Fraunces + EB Garamond) handled by generate_latin_subset.sh"
echo "============================================================"

echo ""
echo "Subset files written to: $OUT_DIR"
echo "  *.woff2 â€” for marketing-site @font-face self-hosting"
echo "  *.ttf   â€” for Flutter pubspec.yaml fonts: block"
echo "Commit these files to assets/fonts/subset/ and reference them"
echo "from apps/customer_app/pubspec.yaml + apps/shopkeeper_app/pubspec.yaml"
echo "under the flutter.fonts section."

