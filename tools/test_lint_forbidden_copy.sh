#!/usr/bin/env bash
# =============================================================================
# test_lint_forbidden_copy.sh — TDD harness for tools/lint_forbidden_copy.sh.
#
# Validates that the lint script:
#   1. Exits 0 on a clean fixture directory.
#   2. Exits 1 when any banned term is present in a scanned file.
#   3. Honors the per-line `LINT-FORBIDDEN-ALLOW:` allowlist comment.
#   4. Skips Dart/TS single-line comments (// ...).
#   5. Treats files under **/test/** as out-of-scope (test fixtures may
#      reference banned terms to verify rejection paths).
#   6. Allows the legal-disclosure pages (terms.astro, privacy.astro) to
#      reference English lending vocab in disclosure context.
#
# Approach: write tiny fixtures to a tmp dir mirroring the repo layout,
# invoke the lint script with SCAN_DIRS override (env var), assert exit
# codes + that violation messages name the planted file.
#
# Exit codes: 0 = all assertions pass, 1 = any assertion failed.
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LINT="$REPO_ROOT/tools/lint_forbidden_copy.sh"

if [ ! -x "$LINT" ]; then
  echo "FATAL: $LINT does not exist or is not executable"
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

FAIL=0

assert_exit() {
  local expected="$1"
  local description="$2"
  shift 2
  local actual=0
  "$@" >"$TMP/lint.out" 2>&1 || actual=$?
  if [ "$actual" -ne "$expected" ]; then
    echo "❌ FAIL: $description"
    echo "   expected exit $expected, got $actual"
    echo "   output:"
    sed 's/^/     /' < "$TMP/lint.out"
    FAIL=1
  else
    echo "✓ PASS: $description (exit $actual)"
  fi
}

assert_output_contains() {
  local needle="$1"
  local description="$2"
  if grep -qF "$needle" "$TMP/lint.out"; then
    echo "✓ PASS: $description"
  else
    echo "❌ FAIL: $description — needle '$needle' not in lint output"
    sed 's/^/     /' < "$TMP/lint.out"
    FAIL=1
  fi
}

reset_fixtures() {
  rm -rf "$TMP/fixtures"
  mkdir -p "$TMP/fixtures/lib"
  mkdir -p "$TMP/fixtures/test"
  mkdir -p "$TMP/fixtures/marketing/pages"
}

# -----------------------------------------------------------------------------
# Test 1 — clean fixture exits 0
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/clean.dart" <<'EOF'
class CleanStrings {
  String get hello => 'नमस्ते जी, स्वागत है';
  String get goodbye => 'फिर मिलेंगे';
}
EOF

assert_exit 0 "clean fixture passes" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 2 — Hindi udhaar lending vocab in Dart string FAILS
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/bad_hi_udhaar.dart" <<'EOF'
class BadStrings {
  String get greetingText => 'ब्याज दर 12%';
}
EOF

assert_exit 1 "Hindi udhaar 'ब्याज' triggers failure" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"
assert_output_contains "bad_hi_udhaar.dart" \
  "violation output names the offending file"

# -----------------------------------------------------------------------------
# Test 3 — किस्त (without nukta) ALSO triggers — closes the existing test gap
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/bad_kisht.dart" <<'EOF'
class BadKisht {
  String partial(int n) => '\$n किस्त चुकाई';
}
EOF

assert_exit 1 "Hindi 'किस्त' (no nukta) triggers failure" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 4 — mythic vocab fails
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/bad_mythic.dart" <<'EOF'
class BadMythic {
  String get welcome => 'स्वागतम् जी';
}
EOF

assert_exit 1 "Mythic 'स्वागतम्' triggers failure" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 5 — camelCase identifier (interestRate) fails
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/bad_identifier.dart" <<'EOF'
class BadIdentifier {
  double interestRate = 0.0;
}
EOF

assert_exit 1 "Identifier 'interestRate' triggers failure" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 6 — dahej (removed enum) fails
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/bad_dahej.dart" <<'EOF'
enum Occasion { shaadi, dahej, nayaGhar }
EOF

assert_exit 1 "Identifier 'dahej' triggers failure" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 7 — line comment is skipped (developer can reference banned term in comment)
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/comment.dart" <<'EOF'
class CommentOnly {
  // This class avoids the word ब्याज (interest) per ADR-010.
  String get hello => 'नमस्ते';
}
EOF

assert_exit 0 "banned term in // comment is allowed" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 8 — per-line LINT-FORBIDDEN-ALLOW escape hatch works
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/lib/allow.dart" <<'EOF'
class AllowOnce {
  String get unavoidableLegal => 'interest'; // LINT-FORBIDDEN-ALLOW: legal-disclosure test
}
EOF

assert_exit 0 "LINT-FORBIDDEN-ALLOW comment exempts the line" \
  env LINT_SCAN_DIRS="$TMP/fixtures/lib" "$LINT"

# -----------------------------------------------------------------------------
# Test 9 — files under test/ are out of scope
# -----------------------------------------------------------------------------

reset_fixtures
cat > "$TMP/fixtures/test/fixture_bad.dart" <<'EOF'
void main() {
  expect(strings.contains('ब्याज'), isFalse);
}
EOF

assert_exit 0 "test/ directory is out of scope" \
  env LINT_SCAN_DIRS="$TMP/fixtures" "$LINT"

# -----------------------------------------------------------------------------
# Test 10 — legal disclosure pages allowed to use English lending vocab
# -----------------------------------------------------------------------------

reset_fixtures
mkdir -p "$TMP/fixtures/marketing/pages"
cat > "$TMP/fixtures/marketing/pages/terms.astro" <<'EOF'
<p>Does not charge interest (technically enforced at the platform layer).</p>
EOF

# Set the legal-allowlist override to the fixture path so the lint
# recognizes it as a permitted legal-disclosure file.
assert_exit 0 "terms.astro allowed to use 'interest' in disclosure" \
  env LINT_SCAN_DIRS="$TMP/fixtures/marketing" \
      LINT_LEGAL_PAGES="$TMP/fixtures/marketing/pages/terms.astro" \
      "$LINT"

# -----------------------------------------------------------------------------
# Test 11 — but legal pages still fail on Devanagari banned vocab
# -----------------------------------------------------------------------------

reset_fixtures
mkdir -p "$TMP/fixtures/marketing/pages"
cat > "$TMP/fixtures/marketing/pages/terms.astro" <<'EOF'
<p>हमारी सेवा शुभ है।</p>
EOF

assert_exit 1 "legal page NOT allowed to use mythic Devanagari" \
  env LINT_SCAN_DIRS="$TMP/fixtures/marketing" \
      LINT_LEGAL_PAGES="$TMP/fixtures/marketing/pages/terms.astro" \
      "$LINT"

# -----------------------------------------------------------------------------
# Verdict
# -----------------------------------------------------------------------------

echo ""
if [ "$FAIL" -eq 0 ]; then
  echo "✓ ALL lint tests passed."
  exit 0
else
  echo "✗ Some lint tests FAILED."
  exit 1
fi
