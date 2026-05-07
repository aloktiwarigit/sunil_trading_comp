#!/usr/bin/env bash
# =============================================================================
# download_full_fonts.sh
# -----------------------------------------------------------------------------
# Download UNSUBSETTED full-glyph TTF copies of the Constraint 4 fonts to
# assets/fonts/full/. These are loaded by the `pdf` package via
# rootBundle.load() at invoice generation time (A2) — invoices may contain
# arbitrary customer names, so the font must carry full glyph coverage and
# can NOT be the narrow subset we ship with Flutter UI.
#
# Variable upstream fonts (Fraunces, EB Garamond) are instanced at the
# Regular weight (wght=400) so the output is a single-style static TTF.
#
# Outputs:
#   - assets/fonts/full/TiroDevanagariHindi-Regular.ttf
#   - assets/fonts/full/Mukta-Regular.ttf
#   - assets/fonts/full/Fraunces-Regular.ttf
#   - assets/fonts/full/EBGaramond-Regular.ttf
#   - assets/fonts/full/DMMono-Regular.ttf
#
# -----------------------------------------------------------------------------
# USAGE
# -----------------------------------------------------------------------------
#
#   $ bash tools/download_full_fonts.sh
#
# =============================================================================

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Full-glyph TTFs live inside the lib_core package so both apps consume
# them via Flutter's `packages/lib_core/...` namespace (rootBundle works).
OUT_DIR="$PROJECT_ROOT/packages/lib_core/assets/fonts/full"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$OUT_DIR"

# Pick a working Python interpreter (for varLib.instancer on variable fonts).
if command -v python >/dev/null 2>&1 && python -c "import fontTools" >/dev/null 2>&1; then
  PYBIN="python"
elif command -v python3 >/dev/null 2>&1 && python3 -c "import fontTools" >/dev/null 2>&1; then
  PYBIN="python3"
else
  echo "ERROR: no Python with fontTools found. Run: pip install fonttools brotli zopfli"
  exit 1
fi

echo "============================================================"
echo "Yugma Dukaan full-glyph font download (PDF use)"
echo "Out: $OUT_DIR"
echo "============================================================"

# Static-source fonts — copy as-is.
declare -A STATIC_FONTS=(
  ["TiroDevanagariHindi-Regular"]="https://github.com/google/fonts/raw/main/ofl/tirodevanagarihindi/TiroDevanagariHindi-Regular.ttf"
  ["Mukta-Regular"]="https://github.com/google/fonts/raw/main/ofl/mukta/Mukta-Regular.ttf"
  ["DMMono-Regular"]="https://github.com/google/fonts/raw/main/ofl/dmmono/DMMono-Regular.ttf"
)

# Variable-source fonts — instance to Regular weight (wght=400).
declare -A VARIABLE_FONTS=(
  ["Fraunces-Regular"]="https://github.com/google/fonts/raw/main/ofl/fraunces/Fraunces%5BSOFT%2CWONK%2Copsz%2Cwght%5D.ttf"
  ["EBGaramond-Regular"]="https://github.com/google/fonts/raw/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf"
)

for font in "${!STATIC_FONTS[@]}"; do
  url="${STATIC_FONTS[$font]}"
  out="$OUT_DIR/${font}.ttf"
  echo ""
  echo "--- $font (static) ---"
  if ! curl -sSL -o "$out" "$url"; then
    echo "FAILED to download $font — skipping"
    continue
  fi
  size="$(stat -c '%s' "$out" 2>/dev/null || stat -f '%z' "$out")"
  printf 'Full TTF: %s bytes (%s KB)\n' "$size" "$((size / 1024))"
done

for font in "${!VARIABLE_FONTS[@]}"; do
  url="${VARIABLE_FONTS[$font]}"
  src_var="$TMP_DIR/${font}.var.ttf"
  out="$OUT_DIR/${font}.ttf"
  echo ""
  echo "--- $font (variable, instancing wght=400) ---"
  if ! curl -sSL -o "$src_var" "$url"; then
    echo "FAILED to download $font — skipping"
    continue
  fi
  "$PYBIN" -m fontTools.varLib.instancer \
    -o "$out" \
    "$src_var" \
    "wght=400" >/dev/null
  size="$(stat -c '%s' "$out" 2>/dev/null || stat -f '%z' "$out")"
  printf 'Static TTF: %s bytes (%s KB)\n' "$size" "$((size / 1024))"
done

echo ""
echo "============================================================"
echo "Full-glyph TTFs ready at: $OUT_DIR"
echo "Loaded at runtime via rootBundle.load() for invoice PDF generation."
echo "============================================================"
