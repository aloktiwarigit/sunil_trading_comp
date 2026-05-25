#!/usr/bin/env bash
# =============================================================================
# generate_latin_subset.sh
# -----------------------------------------------------------------------------
# Subset Fraunces and EB Garamond to a wider Latin glyph range than the
# Devanagari script uses. Per the project's font strategy:
#
#   - generate_devanagari_subset.sh handles Tiro + Mukta + DM Mono with a
#     narrow glyph set scraped from strings_*.dart.
#   - THIS script handles Fraunces + EB Garamond (English display + body)
#     with the FULL Latin Basic + Latin-1 Supplement + Latin Extended-A
#     range, so customer-name rendering survives anything a Latin script
#     can throw at it (diacritics, eastern European names, etc.).
#
# Per PRD I6.9 AC #4 budget the Latin trio (Fraunces R + Fraunces M +
# EB Garamond R) must fit â‰¤ 60 KB combined as woff2. With â‰¤ 30 KB per
# file we have a comfortable margin.
#
# Per Brief Constraint 4 these are the ONLY permitted English fonts.
# All sourced from Google Fonts under Open Font License â€” zero cost.
#
# Outputs (woff2 + ttf, both formats, same glyph subset):
#   - assets/fonts/subset/Fraunces-Regular.woff2     + .ttf
#   - assets/fonts/subset/Fraunces-Medium.woff2      + .ttf
#   - assets/fonts/subset/EBGaramond-Regular.woff2   + .ttf
#
# -----------------------------------------------------------------------------
# PREREQUISITES
# -----------------------------------------------------------------------------
#
#   pip install fonttools brotli zopfli
#
# -----------------------------------------------------------------------------
# USAGE
# -----------------------------------------------------------------------------
#
#   $ cd <project-root>
#   $ bash tools/generate_latin_subset.sh
#
# =============================================================================

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Mirror destinations â€” see generate_devanagari_subset.sh header.
OUT_DIR_TTF="$PROJECT_ROOT/packages/lib_core/assets/fonts/subset"
OUT_DIR_WOFF2="$PROJECT_ROOT/assets/fonts/subset"
OUT_DIR="$OUT_DIR_WOFF2"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$OUT_DIR_TTF" "$OUT_DIR_WOFF2"

# Pick a working Python interpreter.
if command -v python >/dev/null 2>&1 && python -c "import fontTools" >/dev/null 2>&1; then
  PYBIN="python"
elif command -v python3 >/dev/null 2>&1 && python3 -c "import fontTools" >/dev/null 2>&1; then
  PYBIN="python3"
else
  echo "ERROR: no Python with fontTools found. Run: pip install fonttools brotli zopfli"
  exit 1
fi

if ! command -v pyftsubset >/dev/null 2>&1; then
  echo "ERROR: pyftsubset not found. Run: pip install fonttools brotli zopfli"
  exit 1
fi

echo "============================================================"
echo "Yugma Dukaan Latin font subset pipeline (Fraunces + EBGaramond)"
echo "Out: $OUT_DIR"
echo "Python: $PYBIN ($($PYBIN --version))"
echo "============================================================"

# -----------------------------------------------------------------------------
# Source URLs â€” Google Fonts upstream variable TTF
# -----------------------------------------------------------------------------
# Fraunces and EB Garamond are shipped as variable fonts only â€” no static/
# folder exists in the upstream repo. We pin the axis values per output
# (wght=400 for Regular, wght=500 for Medium) via pyftsubset --variations
# below. Other Fraunces axes (SOFT, WONK, opsz) are pinned to defaults.
# Note (2026-05-20): Fraunces-Medium dropped to meet the PRD I6.9 AC #4
# 60 KB budget for the Latin trio. Fraunces glyph outlines hit a structural
# floor of ~38 KB per weight after aggressive subsetting, and shipping both
# weights pushed the trio to 87 KB (43 % over budget). Code that uses
# FontWeight.w500 with the Fraunces family now falls back to synthesized
# faux-bold from Fraunces-Regular â€” acceptable visual quality for the
# Latin script (Latin tolerates faux-bold well), and Fraunces is only used
# on occasional English sub-headings in this Hindi-first app. To restore
# real Medium, the budget itself would need to relax to ~90 KB.
declare -A FONT_URLS=(
  ["Fraunces-Regular"]="https://github.com/google/fonts/raw/main/ofl/fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf"
  ["EBGaramond-Regular"]="https://github.com/google/fonts/raw/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf"
)

# Per-instance variation pinning. Each entry is a comma-separated list
# of axis=value assignments passed to pyftsubset --variations. Other
# axes are dropped (instanced at their defaults) implicitly.
declare -A FONT_VARIATIONS=(
  ["Fraunces-Regular"]="wght=400"
  ["EBGaramond-Regular"]="wght=400"
)

# -----------------------------------------------------------------------------
# Glyph range â€” narrow Latin coverage for the demo furniture market
# -----------------------------------------------------------------------------
# The customer base is Hindi-first North Indian families. English names are
# typed in basic ASCII (Ravi, Priya, Suresh). European diacritics (MÃ¼ller,
# SÃ¸ren, Åucja) are not in scope; if they ever are, the system fallback
# font (Noto Sans) will handle them per PRD I6.9 AC edge case #1.
#
# Cutting from the original wide range (Latin-1 Supplement + Extended-A +
# full currency block) to this narrow set drops each subset from ~80 KB
# to ~15-20 KB â€” required to meet the 60 KB combined budget on PRD I6.9
# AC #4 (was failing at ~222 KB).
#
#   U+0020 â€“ U+007E  Basic Latin (printable ASCII â€” covers all Indian
#                    English names and standard punctuation)
#   U+00B7           Â· middle-dot (separator used in strings_hi/en.dart
#                    e.g. "X à¤¸à¤¾à¤² Â· 2003 à¤¸à¥‡", "N items Â· #orderId")
#   U+2013           â€“ en-dash (used in date ranges)
#   U+2014           â€” em-dash (used in section breaks)
#   U+2018, U+2019   â€˜ â€™ curly single quotes (typographic)
#   U+201C, U+201D   â€œ â€ curly double quotes (typographic)
#   U+2026           â€¦ ellipsis
#   U+20B9           â‚¹ rupee â€” required for prices

UNICODES="U+0020-007E,U+00B7,U+2013,U+2014,U+2018,U+2019,U+201C,U+201D,U+2026,U+20B9"

# -----------------------------------------------------------------------------
# Subset each font â†’ woff2 + ttf
# -----------------------------------------------------------------------------

TOTAL_BYTES=0
PER_FILE_BUDGET=$((30 * 1024))   # 30 KB per file (woff2)

declare -A SRC_CACHE=()  # cache downloads (Fraunces R + M share source)

for font in "${!FONT_URLS[@]}"; do
  url="${FONT_URLS[$font]}"
  src_var="$TMP_DIR/${font}.src.ttf"
  src_static="$TMP_DIR/${font}.static.ttf"
  out_woff2="$OUT_DIR_WOFF2/${font}.woff2"
  out_ttf="$OUT_DIR_TTF/${font}.ttf"

  echo ""
  echo "--- $font ---"

  # Cache by URL â€” Fraunces R and Fraunces M share the same upstream file.
  cache_key="$(echo "$url" | sha1sum | awk '{print $1}')"
  if [[ -n "${SRC_CACHE[$cache_key]:-}" ]]; then
    cp "${SRC_CACHE[$cache_key]}" "$src_var"
    echo "Reusing cached download for $font"
  else
    echo "Downloading $url"
    if ! curl -sSL -o "$src_var" "$url"; then
      echo "FAILED to download $font â€” skipping"
      continue
    fi
    SRC_CACHE[$cache_key]="$src_var"
  fi

  # Step 1 â€” instance variable font to a static at the chosen axis values.
  # Convert FONT_VARIATIONS comma-separated `wght=400,opsz=12` to space-
  # separated args for varLib.instancer.
  variations="${FONT_VARIATIONS[$font]}"
  IFS=',' read -ra var_parts <<< "$variations"
  "$PYBIN" -m fontTools.varLib.instancer \
    -o "$src_static" \
    "$src_var" \
    "${var_parts[@]}" >/dev/null

  # Layout features kept: kerning only. The English fonts ship with
  # discretionary ligatures, swash variants, stylistic alternates,
  # contextual alternates, etc. None are referenced by YugmaThemeExtension
  # or any production widget. Standard ligatures (fi, fl) are nice-to-have
  # but not required for legibility â€” dropped to hit the 60 KB budget.
  LAYOUT_FEATURES="kern"

  # Step 2a â€” subset â†’ woff2 (marketing-site @font-face).
  pyftsubset "$src_static" \
    --unicodes="$UNICODES" \
    --output-file="$out_woff2" \
    --flavor=woff2 \
    --with-zopfli \
    --no-hinting \
    --desubroutinize \
    --no-glyph-names \
    --drop-tables+=DSIG \
    --layout-features="$LAYOUT_FEATURES"

  # Step 2b â€” subset â†’ ttf (Flutter pubspec).
  pyftsubset "$src_static" \
    --unicodes="$UNICODES" \
    --output-file="$out_ttf" \
    --no-hinting \
    --desubroutinize \
    --no-glyph-names \
    --drop-tables+=DSIG \
    --layout-features="$LAYOUT_FEATURES"

  size_woff2="$(stat -c '%s' "$out_woff2" 2>/dev/null || stat -f '%z' "$out_woff2")"
  size_ttf="$(stat -c '%s' "$out_ttf" 2>/dev/null || stat -f '%z' "$out_ttf")"
  printf 'Subset woff2: %s bytes (%s KB)\n' "$size_woff2" "$((size_woff2 / 1024))"
  printf 'Subset ttf:   %s bytes (%s KB)\n' "$size_ttf" "$((size_ttf / 1024))"

  if [[ $size_woff2 -gt $PER_FILE_BUDGET ]]; then
    printf '  WARNING: %s.woff2 exceeds per-file 30 KB budget\n' "$font"
  fi

  TOTAL_BYTES=$((TOTAL_BYTES + size_woff2))
done

# -----------------------------------------------------------------------------
# Budget check vs PRD I6.9 AC #4
# -----------------------------------------------------------------------------

echo ""
echo "============================================================"
echo "Budget check vs PRD I6.9 AC #4 (Latin trio woff2):"
printf '  Fraunces + EB Garamond combined: %s bytes (%s KB) â€” budget 61440 (60 KB)\n' \
  "$TOTAL_BYTES" "$((TOTAL_BYTES / 1024))"
if [[ $TOTAL_BYTES -gt 61440 ]]; then
  echo "  WARNING: Latin trio exceeds 60 KB budget"
fi
echo "============================================================"

echo ""
echo "Latin subset files written to: $OUT_DIR"
echo "  *.woff2 â€” for marketing-site @font-face self-hosting"
echo "  *.ttf   â€” for Flutter pubspec.yaml fonts: block"

