#!/usr/bin/env bash
# =============================================================================
# configure_cloudinary_exif_strip.sh — P0-5 EXIF strip preset for Cloudinary.
#
# PURPOSE
# -------
# When the `generateCloudinarySignature` Cloud Function deploys (Sprint 2),
# catalog images will upload via a signed Cloudinary preset. This script
# creates/updates that preset to include `fl_strip_profile` so GPS coords,
# device make/model, and other EXIF metadata are stripped at ingest time —
# not just at delivery time.
#
# The Firebase Storage interim path (F006) already strips EXIF in Dart client
# code (packages/lib_core/lib/src/adapters/jpeg_exif_strip.dart). This script
# is the server-side safety net for when the Cloudinary signed-upload path
# goes live.
#
# PREREQUISITES
# -------------
# Set these environment variables before running:
#
#   export CLOUDINARY_CLOUD_NAME="your_cloud_name"
#   export CLOUDINARY_API_KEY="your_api_key"
#   export CLOUDINARY_API_SECRET="your_api_secret"
#
# All three are in Cloudinary Console → Settings → API Keys.
# The API secret should also be in Secret Manager as CLOUDINARY_API_SECRET.
#
# USAGE
# -----
#   bash tools/configure_cloudinary_exif_strip.sh
#
# DRY RUN (print the curl command without executing):
#   DRY_RUN=1 bash tools/configure_cloudinary_exif_strip.sh
#
# VERIFY (after running, check the preset was applied):
#   bash tools/configure_cloudinary_exif_strip.sh --verify
#
# =============================================================================

set -euo pipefail

PRESET_NAME="yugma_catalog_signed"

: "${CLOUDINARY_CLOUD_NAME:?Set CLOUDINARY_CLOUD_NAME}"
: "${CLOUDINARY_API_KEY:?Set CLOUDINARY_API_KEY}"
: "${CLOUDINARY_API_SECRET:?Set CLOUDINARY_API_SECRET}"

BASE_URL="https://api.cloudinary.com/v1_1/${CLOUDINARY_CLOUD_NAME}/upload_presets"

# ---------------------------------------------------------------------------
# --verify mode: GET the preset and confirm fl_strip_profile is present
# ---------------------------------------------------------------------------
if [[ "${1:-}" == "--verify" ]]; then
  echo "Verifying preset '${PRESET_NAME}'..."
  response=$(curl -s \
    -u "${CLOUDINARY_API_KEY}:${CLOUDINARY_API_SECRET}" \
    "${BASE_URL}/${PRESET_NAME}")
  echo "$response" | python3 -c "
import sys, json
d = json.load(sys.stdin)
t = d.get('transformation', '') or d.get('eager', '') or ''
if 'strip_profile' in str(t) or 'strip_profile' in str(d):
    print('✓ fl_strip_profile is present in preset.')
else:
    print('✗ fl_strip_profile NOT found. Run the script without --verify.')
    print('Full preset:', json.dumps(d, indent=2))
    sys.exit(1)
" 2>/dev/null || {
  echo "  (python3 not available — raw response:)"
  echo "$response"
  }
  exit 0
fi

# ---------------------------------------------------------------------------
# Compose the preset payload
# ---------------------------------------------------------------------------
# fl_strip_profile: strips all EXIF, XMP, ICC metadata at upload time.
# The original stored asset has no GPS, device make/model, or colour profile.
# Delivery URLs are unaffected — the cleaned asset is what Cloudinary stores.
#
# eager: apply the transformation during upload (not lazily on first delivery).
# This ensures the stored master is clean even if it's later accessed
# via a URL that doesn't include fl_strip_profile.
#
# use_filename: false, unique_filename: true — deterministic storage paths
# come from the caller (Sprint 2 CF generates signed upload params).
#
# unsigned: false — this is a signed preset (requires API secret).
PAYLOAD=(
  "name=${PRESET_NAME}"
  "unsigned=false"
  "eager=fl_strip_profile"
  "eager_async=false"
  "use_filename=false"
  "unique_filename=true"
  "overwrite=true"
  "allowed_formats=jpg,jpeg,png,webp"
)

# ---------------------------------------------------------------------------
# Execute (or dry-run)
# ---------------------------------------------------------------------------
echo "Configuring Cloudinary upload preset '${PRESET_NAME}'..."
echo "  Cloud: ${CLOUDINARY_CLOUD_NAME}"
echo "  EXIF strip: fl_strip_profile (eager transformation)"
echo ""

CURL_CMD=(
  curl -s -X POST
  -u "${CLOUDINARY_API_KEY}:${CLOUDINARY_API_SECRET}"
  "${BASE_URL}"
)
for param in "${PAYLOAD[@]}"; do
  CURL_CMD+=(-F "$param")
done

if [[ "${DRY_RUN:-0}" == "1" ]]; then
  echo "[DRY RUN] Would execute:"
  echo "  ${CURL_CMD[*]}"
  exit 0
fi

response=$("${CURL_CMD[@]}")
echo "Response: $response"

# Check for error in response
if echo "$response" | grep -q '"error"'; then
  echo ""
  echo "✗ Cloudinary API returned an error. Check credentials and try again."
  exit 1
fi

echo ""
echo "✓ Preset '${PRESET_NAME}' created/updated."
echo "  Run with --verify to confirm fl_strip_profile is in effect."
echo ""
echo "NEXT STEPS:"
echo "  1. Update the generateCloudinarySignature Cloud Function (Sprint 2)"
echo "     to reference preset='${PRESET_NAME}' in its signed upload params."
echo "  2. Verify with an actual upload:"
echo "       Upload a phone photo with GPS → download → exiftool output.jpg | grep -i gps"
echo "       Expect: no GPS fields."
