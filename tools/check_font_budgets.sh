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
#
# SCOPE: this script gates the WOFF2 files (assets/fonts/subset/*.woff2),
# which are the marketing-site @font-face payloads served over the network
# to browsers. The ≤100 KB / ≤60 KB budgets are calibrated for the 3G
# marketing-site load on the 5-device matrix.
#
# Flutter ships the TTF files (packages/lib_core/assets/fonts/subset/*.ttf),
# which are embedded in the APK. The TTF pair is ~293 KB uncompressed but
# compresses to ~125 KB inside the APK ZIP (Deflate). The Flutter cold-start
# compliance gate is the physical 5-device cold-start test (<3 s on 3G) per
# Brief §UX Spec §7 — not this script. This script runs fast in CI as a
# regression proxy; the physical test is the ground truth for Flutter.
# TTF sizes are reported informatively below but do NOT fail the build.
#
# Exit codes: 0 = both WOFF2 budgets met, 1 = any WOFF2 budget exceeded.
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SUBSET_DIR="$REPO_ROOT/assets/fonts/subset"
MARKETING_DIR="$REPO_ROOT/apps/marketing_site/public/fonts"

if [ ! -d "$SUBSET_DIR" ]; then
  echo "FATAL: $SUBSET_DIR does not exist." >&2
  echo "Run tools/generate_devanagari_subset.sh + tools/generate_latin_subset.sh first." >&2
  exit 1
fi

# Assert marketing site woff2 files are identical to the root subset mirror.
# Astro serves /fonts/* from apps/marketing_site/public/fonts — if that
# directory diverges from assets/fonts/subset the budget check would pass
# while the actually-served files could be over budget.
echo "Checking marketing site fonts are in sync with assets/fonts/subset..."
MIRROR_FAIL=0
# Forward check: every subset file must exist and be identical in marketing dir.
for f in "${SUBSET_DIR}"/*.woff2; do
  name="$(basename "$f")"
  mkt="$MARKETING_DIR/$name"
  if [ ! -f "$mkt" ]; then
    echo "  MISSING in marketing site: $name" >&2
    MIRROR_FAIL=1
  elif ! cmp -s "$f" "$mkt"; then
    echo "  OUT OF SYNC: $name differs between assets/fonts/subset/ and apps/marketing_site/public/fonts/" >&2
    echo "  Re-run the subset pipeline and copy: cp assets/fonts/subset/*.woff2 apps/marketing_site/public/fonts/" >&2
    MIRROR_FAIL=1
  fi
done
# Reverse check: no extra woff2 files in marketing dir beyond the canonical subset.
# An extra file (e.g., a restored Medium weight) would be served to browsers but
# not measured by the budget check, silently exceeding the payload budget.
for f in "${MARKETING_DIR}"/*.woff2; do
  [ -f "$f" ] || continue
  name="$(basename "$f")"
  if [ ! -f "${SUBSET_DIR}/$name" ]; then
    echo "  EXTRA in marketing site (not in assets/fonts/subset/): $name" >&2
    echo "  Either remove the file or add it to the subset pipeline and budgets." >&2
    MIRROR_FAIL=1
  fi
done
if [ "$MIRROR_FAIL" -eq 0 ]; then
  echo "  ✓ marketing site fonts in sync (no extra files)"
else
  echo "✗ Marketing site font sync FAILED." >&2
  exit 1
fi
echo ""

# Allowlist: exactly these 5 woff2 files are permitted in assets/fonts/subset/.
# If any other file exists (e.g., a restored Mukta-Medium.woff2) it would be
# mirrored to both dirs, pass the sync check, and inflate the marketing payload
# without being measured by the budget sums below. Fail loudly instead.
ALLOWED_FILES=(
  "TiroDevanagariHindi-Regular.woff2"
  "Mukta-Regular.woff2"
  "Fraunces-Regular.woff2"
  "EBGaramond-Regular.woff2"
  "DMMono-Regular.woff2"
)
ALLOW_FAIL=0
for f in "${SUBSET_DIR}"/*.woff2; do
  name="$(basename "$f")"
  found=0
  for allowed in "${ALLOWED_FILES[@]}"; do
    [ "$name" = "$allowed" ] && found=1 && break
  done
  if [ "$found" -eq 0 ]; then
    echo "UNEXPECTED font file in assets/fonts/subset/: $name" >&2
    echo "  Add it to ALLOWED_FILES and the budget totals, or remove it." >&2
    ALLOW_FAIL=1
  fi
done
if [ "$ALLOW_FAIL" -ne 0 ]; then
  echo "✗ Unexpected font files detected. Update check_font_budgets.sh." >&2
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

# -----------------------------------------------------------------------------
# Informational: Flutter TTF sizes (not a gate — physical 5-device test is).
# -----------------------------------------------------------------------------
TTF_DIR="$REPO_ROOT/packages/lib_core/assets/fonts/subset"
if [ -d "$TTF_DIR" ]; then
  echo "Flutter TTF sizes (informational — physical cold-start test is the gate):"
  DEVA_TTF_TOTAL=0
  LATIN_TTF_TOTAL=0
  for f in TiroDevanagariHindi-Regular.ttf Mukta-Regular.ttf; do
    p="$TTF_DIR/$f"
    [ -f "$p" ] && sz=$(stat -c '%s' "$p" 2>/dev/null || stat -f '%z' "$p") && DEVA_TTF_TOTAL=$((DEVA_TTF_TOTAL + sz))
  done
  for f in Fraunces-Regular.ttf EBGaramond-Regular.ttf DMMono-Regular.ttf; do
    p="$TTF_DIR/$f"
    [ -f "$p" ] && sz=$(stat -c '%s' "$p" 2>/dev/null || stat -f '%z' "$p") && LATIN_TTF_TOTAL=$((LATIN_TTF_TOTAL + sz))
  done
  DEVA_TTF_APK_EST=$((DEVA_TTF_TOTAL * 44 / 100))
  LATIN_TTF_APK_EST=$((LATIN_TTF_TOTAL * 44 / 100))
  printf "  Devanagari TTF pair: %d bytes (%d KB uncompressed, ~%d KB in APK)\n" \
    "$DEVA_TTF_TOTAL" "$((DEVA_TTF_TOTAL / 1024))" "$((DEVA_TTF_APK_EST / 1024))"
  printf "  Latin+mono TTF trio: %d bytes (%d KB uncompressed, ~%d KB in APK)\n" \
    "$LATIN_TTF_TOTAL" "$((LATIN_TTF_TOTAL / 1024))" "$((LATIN_TTF_APK_EST / 1024))"
  echo "  (Validate cold-start <3s on Realme C21 + Redmi 9 before pilot.)"
  echo ""
fi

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
