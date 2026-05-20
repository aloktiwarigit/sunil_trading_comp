#!/usr/bin/env bash
# =============================================================================
# check_font_budgets.sh — enforce PRD I6.9 AC #4 font subset budgets in CI.
#
# Measures the on-disk byte size of the bundled font subset files and exits
# non-zero if either budget is exceeded:
#
#   - Devanagari pair (Tiro Devanagari Hindi + Mukta-Regular): ≤ 102_400 bytes
#   - Latin + mono trio (Fraunces-Regular + EBGaramond-Regular + DMMono):
#     ≤ 61_440 bytes
#
# Budget rationale (Brief v1.4 §8 Constraint 4 + PRD I6.9 AC #4): shipping
# uncompressed font assets blows past Tier-3 3G cold-start time on the 5-
# device matrix (Realme C21, Redmi 9, Tecno Spark 9T, Galaxy M04, Lava
# Blaze 2 5G). The subset pipeline (tools/generate_devanagari_subset.sh +
# tools/generate_latin_subset.sh) produces these files; this script gates
# their committed sizes against the spec.
#
# Notes on the budget cut:
#   - Mukta-Medium and Fraunces-Medium were dropped from the bundle to
#     hit the budget. FontWeight.w500 with either family falls back to
#     faux-bold synthesis from Regular per pubspec.yaml comments.
#   - The measured wire format is WOFF2 (assets/fonts/subset/*.woff2),
#     which is what the marketing site serves via @font-face. The Flutter
#     pubspec uses TTF (packages/lib_core/assets/fonts/subset/*.ttf) —
#     these compress similarly under APK ZIP, so WOFF2 is the right proxy.
#
# Exit codes: 0 = both budgets met, 1 = any budget exceeded.
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SUBSET_DIR="$REPO_ROOT/assets/fonts/subset"

if [ ! -d "$SUBSET_DIR" ]; then
  echo "FATAL: $SUBSET_DIR does not exist." >&2
  echo "Run tools/generate_devanagari_subset.sh + tools/generate_latin_subset.sh first." >&2
  exit 1
fi

DEVA_BUDGET=102400   # 100 KB
LATIN_BUDGET=61440   # 60 KB

DEVA_FILES=(
  "TiroDevanagariHindi-Regular.woff2"
  "Mukta-Regular.woff2"
)

LATIN_FILES=(
  "Fraunces-Regular.woff2"
  "EBGaramond-Regular.woff2"
  "DMMono-Regular.woff2"
)

# Sum byte sizes of a list of files in $SUBSET_DIR.
# Args: $@ = file basenames. Echoes total bytes.
sum_sizes() {
  local total=0
  for f in "$@"; do
    local path="$SUBSET_DIR/$f"
    if [ ! -f "$path" ]; then
      echo "MISSING: $path" >&2
      return 2
    fi
    local size
    size=$(stat -c '%s' "$path" 2>/dev/null || stat -f '%z' "$path")
    total=$((total + size))
  done
  echo "$total"
}

FAIL=0

echo "Font subset budget check (PRD I6.9 AC #4):"
echo ""

DEVA_TOTAL=$(sum_sizes "${DEVA_FILES[@]}") || { echo "FATAL: Devanagari files missing"; exit 1; }
echo "  Devanagari pair (${DEVA_FILES[*]}):"
printf "    %d bytes (%d KB) vs budget %d bytes (%d KB)\n" \
  "$DEVA_TOTAL" "$((DEVA_TOTAL / 1024))" "$DEVA_BUDGET" "$((DEVA_BUDGET / 1024))"
if [ "$DEVA_TOTAL" -gt "$DEVA_BUDGET" ]; then
  echo "    ❌ OVER BUDGET by $((DEVA_TOTAL - DEVA_BUDGET)) bytes"
  FAIL=1
else
  echo "    ✓ within budget"
fi
echo ""

LATIN_TOTAL=$(sum_sizes "${LATIN_FILES[@]}") || { echo "FATAL: Latin files missing"; exit 1; }
echo "  Latin + mono trio (${LATIN_FILES[*]}):"
printf "    %d bytes (%d KB) vs budget %d bytes (%d KB)\n" \
  "$LATIN_TOTAL" "$((LATIN_TOTAL / 1024))" "$LATIN_BUDGET" "$((LATIN_BUDGET / 1024))"
if [ "$LATIN_TOTAL" -gt "$LATIN_BUDGET" ]; then
  echo "    ❌ OVER BUDGET by $((LATIN_TOTAL - LATIN_BUDGET)) bytes"
  FAIL=1
else
  echo "    ✓ within budget"
fi
echo ""

if [ "$FAIL" -eq 0 ]; then
  echo "✓ Font budgets PASSED."
  exit 0
fi

echo "✗ Font budgets FAILED."
echo "  Re-run the subset pipeline:"
echo "    bash tools/generate_devanagari_subset.sh"
echo "    bash tools/generate_latin_subset.sh"
echo "  If the scripts can't get the bundle under budget, the spec itself"
echo "  may need revisiting (Mukta-Medium / Fraunces-Medium were already"
echo "  dropped). Update PRD I6.9 AC #4 and font-subset-build.md if so."
exit 1
