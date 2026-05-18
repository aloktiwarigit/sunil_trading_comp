#!/usr/bin/env bash
# Run Firestore + Storage rules tests via firebase emulators:exec
# so the emulator starts automatically and tests don't need ECONNREFUSED.
#
# Usage (from repo root or tools/):
#   ./tools/run_rules_tests.sh
#
# Requirements: firebase-tools installed globally (npm i -g firebase-tools)

set -euo pipefail

cd "$(dirname "$0")/.."  # repo root

firebase emulators:exec \
  --only firestore,storage \
  --project yugma-dukaan-rules-test \
  "cd tools && npm run test:rules -- --runInBand --testPathPattern='src/'"
