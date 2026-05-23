#!/usr/bin/env bash
# =============================================================================
# lint_forbidden_copy.sh — production-source forbidden-vocabulary linter.
#
# Enforces ADR-010 (no udhaar lending vocab), UX Spec §5.6 (banned tone words),
# Brief Constraint 10 (no mythic / Sanskritized vocabulary), and the SAD enum
# drift cleanup (no `dahej` — removed in commits 99d319c, c72cf1f).
#
# Why this lint exists:
#   - firestore.rules already blocks banned FIELD names in data writes.
#   - packages/lib_core/test/locale/strings_test.dart already scans the
#     `AppStringsHi` / `AppStringsEn` getters at unit-test time.
#   - But hardcoded widget strings, Astro pages, Cloud Function templates,
#     SMS bodies, and identifier names are NOT covered by either.
#   - This lint closes that gap, mechanically, in CI.
#
# Scope (production source ONLY):
#   apps/customer_app/lib, apps/shopkeeper_app/lib
#   packages/lib_core/lib
#   functions/src
#   apps/marketing_site/src
#
# Excluded automatically (recursive dir excludes):
#   test, tests, build, .dart_tool, node_modules, dist
#   Generated files: *.g.dart, *.freezed.dart, *.gr.dart
#
# Allowlist mechanisms:
#   1. Per-line: append `LINT-FORBIDDEN-ALLOW: <reason>` on the same line
#      (works for Dart, TS, Astro, HTML — anywhere a comment fits).
#   2. Per-file: terms.astro and privacy.astro are exempt from English
#      lending vocab ONLY (legal disclosure context). Mythic + Devanagari
#      lending vocab are still enforced on those pages.
#   3. Single-line comments (// in Dart/TS, <!-- in Astro/HTML, * for block-
#     comment continuation lines) are skipped.
#
# Limitations:
#   - Does NOT understand multi-line /* ... */ block comments. If a banned
#     term appears in such a block, it will be flagged. Use the per-line
#     LINT-FORBIDDEN-ALLOW escape or convert to // comments.
#
# Env overrides (used by the test harness):
#   LINT_SCAN_DIRS   — colon-separated list of dirs to scan.
#   LINT_LEGAL_PAGES — colon-separated list of files exempt from English
#                      lending-vocab category.
#
# Engine: POSIX grep (GNU grep on Ubuntu CI runners + Git Bash on Windows).
# No external dependencies beyond bash + grep + standard coreutils.
#
# Exit codes: 0 = clean, 1 = violations found.
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

# -----------------------------------------------------------------------------
# Scan scope
# -----------------------------------------------------------------------------

DEFAULT_SCAN_DIRS=(
  "apps/customer_app/lib"
  "apps/shopkeeper_app/lib"
  "packages/lib_core/lib"
  "functions/src"
  "apps/marketing_site/src"
)

if [ -n "${LINT_SCAN_DIRS:-}" ]; then
  IFS=':' read -r -a SCAN_DIRS <<< "$LINT_SCAN_DIRS"
else
  SCAN_DIRS=("${DEFAULT_SCAN_DIRS[@]}")
fi

EXISTING_DIRS=()
for d in "${SCAN_DIRS[@]}"; do
  if [ -d "$d" ]; then
    EXISTING_DIRS+=("$d")
  fi
done

if [ "${#EXISTING_DIRS[@]}" -eq 0 ]; then
  echo "WARN: no scan dirs exist — nothing to lint." >&2
  exit 0
fi

# -----------------------------------------------------------------------------
# Legal-disclosure allowlist (English lending vocab ONLY)
# -----------------------------------------------------------------------------

DEFAULT_LEGAL_PAGES=(
  "apps/marketing_site/src/pages/terms.astro"
  "apps/marketing_site/src/pages/privacy.astro"
)

if [ -n "${LINT_LEGAL_PAGES:-}" ]; then
  IFS=':' read -r -a LEGAL_PAGES <<< "$LINT_LEGAL_PAGES"
else
  LEGAL_PAGES=("${DEFAULT_LEGAL_PAGES[@]}")
fi

is_legal_page() {
  local needle="$1"
  for p in "${LEGAL_PAGES[@]}"; do
    if [ "$p" = "$needle" ]; then
      return 0
    fi
  done
  return 1
}

# -----------------------------------------------------------------------------
# Banned vocabulary
# -----------------------------------------------------------------------------

# Hindi udhaar lending — literal Devanagari substring match.
# Source: UX Spec §5.6 + ADR-010 + strings_test.dart `forbiddenHiUdhaar`.
# Includes BOTH `क़िस्त` (with nukta) and `किस्त` (without nukta) — the
# existing unit test only covered the first form.
HI_UDHAAR=(
  "ब्याज"
  "ब्याज दर"
  "देय तिथि"
  "देय"
  "जुर्माना"
  "लेट फीस"
  "ऋण"
  "उधारी"
  "कर्ज़"
  "डिफ़ॉल्ट"
  "वसूली"
  "क़िस्त"
  "किस्त"
  "क़िस्त बंदी"
  "भुगतान विफल"
)

# Mythic / Sanskritized — Brief Constraint 10 + UX Spec §5.6.
# `मंगल` re-added: no `मंगलवार` (Tuesday) exists in production source as of
# 2026-05-21. If a future string legitimately uses `मंगलवार`, add
# // LINT-FORBIDDEN-ALLOW: मंगलवार is Tuesday (day of week), not mythic copy
HI_MYTHIC=(
  "शुभ"
  "मंगल"
  "मंगलमय"
  "मंदिर"
  "धर्म"
  "धार्मिक"
  "पूज्य"
  "आशीर्वाद"
  "तीर्थ"
  "तीर्थयात्री"
  "स्वागतम्"
  "उत्पाद"
  "गुणवत्ता"
  "श्रेष्ठ"
  "सर्वोत्तम"
)

# English camelCase/PascalCase identifiers — case-insensitive, fixed (substring).
# fixed-icase catches all case variants: interestRate, InterestRate, INTERESTRATE,
# DueDate, dueDate, LateFee, lateFee etc. Includes exact ADR-010 patterns AND
# camelCase merges of multi-word banned phrases:
#   late fee → lateFee, past due → pastDue, payment failed → paymentFailed.
# NOT exempt on legal pages.
EN_IDENTIFIERS=(
  "interestRate"
  "overdueFee"
  "dueDate"
  "lendingTerms"
  "borrowerObligation"
  "defaultStatus"
  "collectionAttempt"
  "dahej"
  "lateFee"
  "pastDue"
  "paymentFailed"
  "interest_rate"
  "overdue_fee"
  "due_date"
  "lending_terms"
  "borrower_obligation"
  "default_status"
  "collection_attempt"
  "late_fee"
  "past_due"
  "payment_failed"
)

# Compound camelCase/PascalCase identifier patterns for lending roots.
# Uses regex mode: `(root)[A-Z_]` catches prefix compounds (interestAmount,
# loanTotal, penaltyFee); `[a-z](Root)` catches mid/suffix compounds
# (totalLoan, customerInterest). This regex approach matches compound
# identifiers WITHOUT matching standalone prose words (which are followed by
# spaces/punctuation, not A-Z). Therefore these scans are NOT exempt on legal
# pages — `loanAmount` in Astro frontmatter fails, but "not a loan product"
# (standalone `loan` followed by space) does NOT match and is correctly caught
# + exempted by the EN_LENDING word-boundary scan.
# Multi-word compound gaps (lateFeeAmount, PaymentFailedReason) need explicit
# EN_IDENTIFIERS entries; grep regex can't match camelCase-merged multi-words.
EN_IDENTIFIER_COMPOUND_PATTERNS=(
  "(interest)[A-Z_]|[a-z](Interest)|(Interest)[A-Za-z_]|(INTEREST)_[A-Z]|_[A-Z]*(INTEREST)|_(interest)"
  "(loan)[A-Z_]|[a-z](Loan)|(Loan)[A-Za-z_]|(LOAN)_[A-Z]|_[A-Z]*(LOAN)|_(loan)"
  "(penalty)[A-Z_]|[a-z](Penalty)|(Penalty)[A-Za-z_]|(PENALTY)_[A-Z]|_[A-Z]*(PENALTY)|_(penalty)"
  "(debt)[A-Z_]|[a-z](Debt)|(Debt)[A-Za-z_]|(DEBT)_[A-Z]|_[A-Z]*(DEBT)|_(debt)"
  "(installment)[A-Z_]|[a-z](Installment)|(Installment)[A-Za-z_]|(INSTALLMENT)_[A-Z]|_[A-Z]*(INSTALLMENT)|_(installment)"
  "(defaulter)[A-Z_]|[a-z](Defaulter)|(Defaulter)[A-Za-z_]|(DEFAULTER)_[A-Z]|_[A-Z]*(DEFAULTER)|_(defaulter)"
  "(overdue)[A-Z_]|[a-z](Overdue)|(Overdue)[A-Za-z_]|(OVERDUE)_[A-Z]|_[A-Z]*(OVERDUE)|_(overdue)"
  "(lending)[A-Z_]|[a-z](Lending)|(Lending)[A-Za-z_]|(LENDING)_[A-Z]|_[A-Z]*(LENDING)|_(lending)"
  "(lender)[A-Z_]|[a-z](Lender)|(Lender)[A-Za-z_]|(LENDER)_[A-Z]|_[A-Z]*(LENDER)|_(lender)"
)

# English standalone words — case-insensitive, word-boundary match.
# Exempt on LEGAL_PAGES (terms.astro, privacy.astro) only.
# Kept in parity with strings_test.dart `forbiddenEnUdhaar` (ADR-010).
# Explicit plural forms added for terms where `-w` would miss them in UI copy.
# Omissions with rationale (not false-positive risks for UI copy):
#   `credit`     — CSS class names (.footer-credit) + Cloudinary quota refs
#   `collection` — Firestore .collection() API (69 files)
#   `recovery`   — auth/disaster-recovery code (7 files)
EN_LENDING=(
  "interest"
  "interest rate"
  "interest rates"
  "due date"
  "due dates"
  "overdue"
  "past due"
  "late fee"
  "late fees"
  "penalty"
  "penalties"
  "loan"
  "loans"
  "lending"
  "lender"
  "defaulter"
  "defaulters"
  "installment"
  "installments"
  "emi"
  "payment failed"
  "debt"
  "debts"
)

# -----------------------------------------------------------------------------
# Scan engine (POSIX grep)
# -----------------------------------------------------------------------------

FAIL=0
TOTAL_HITS=0

# Common grep args: recursive, line numbers, exclude generated + test dirs.
COMMON_GREP_ARGS=(
  -rn
  --exclude-dir=test
  --exclude-dir=tests
  --exclude-dir=build
  --exclude-dir=.dart_tool
  --exclude-dir=node_modules
  --exclude-dir=dist
  --exclude-dir=.git
  --exclude='*.g.dart'
  --exclude='*.freezed.dart'
  --exclude='*.gr.dart'
)

# filter_hits — drop allowlisted, commented, and (optionally) legal-page lines.
# Args: $1 = category id used for legal-page filtering.
# Reads grep output from stdin (path:linenum:content), writes filtered to stdout.
filter_hits() {
  local category="$1"
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    # GNU grep -rn format: path:linenum:content. Split on the first two colons.
    local file
    file="${line%%:*}"
    local rest="${line#*:}"
    local content="${rest#*:}"

    # Per-line allowlist
    case "$content" in
      *LINT-FORBIDDEN-ALLOW*) continue ;;
    esac

    # Strip leading whitespace
    local trimmed="${content#"${content%%[![:space:]]*}"}"

    # Skip Dart/TS // single-line comments and Astro/HTML <!-- comments.
    # Block-comment continuations (* text) are NOT skipped: a multiline
    # Dart/TS string with a bullet `* loan options` would be silently dropped
    # if we exempted `* ` lines, and context-tracking in bash is impractical.
    # Legitimate mentions of forbidden terms inside block comments should use
    # the // LINT-FORBIDDEN-ALLOW: <reason> escape hatch.
    case "$trimmed" in
      "//"*|"<!--"*) continue ;;
    esac

    # Legal-page exemption for en-lending ONLY (word-boundary prose scan).
    # en-lending-compound uses regex that only matches camelCase/PascalCase
    # identifier shapes — it will NOT match standalone prose words followed
    # by spaces, so no legal-page exemption needed for it.
    # en-identifier (exact ADR-010 patterns) is not exempt either.
    if [[ "$category" = "en-lending" ]] && is_legal_page "$file"; then
      continue
    fi

    echo "$line"
  done
}

# scan — runs one grep pass and reports filtered hits.
# Args: $1 = label, $2 = mode (fixed|word|word-icase), $3 = pattern,
#       $4 = category id
scan() {
  local label="$1"
  local mode="$2"
  local pattern="$3"
  local category="$4"

  local mode_args=()
  case "$mode" in
    fixed)       mode_args=(-F) ;;
    fixed-icase) mode_args=(-F -i) ;;
    word)        mode_args=(-w) ;;
    word-icase)  mode_args=(-w -i) ;;
    regex)       mode_args=(-E) ;;
    regex-icase) mode_args=(-E -i) ;;
    *)
      echo "FATAL: unknown scan mode '$mode'" >&2
      exit 2
      ;;
  esac

  local raw
  raw=$(grep "${COMMON_GREP_ARGS[@]}" "${mode_args[@]}" -e "$pattern" "${EXISTING_DIRS[@]}" 2>/dev/null || true)

  if [ -z "$raw" ]; then
    return 0
  fi

  local filtered
  filtered=$(printf '%s\n' "$raw" | filter_hits "$category")

  if [ -z "$filtered" ]; then
    return 0
  fi

  local count
  count=$(printf '%s\n' "$filtered" | grep -c '^' || true)
  TOTAL_HITS=$((TOTAL_HITS + count))
  FAIL=1

  echo "❌ FORBIDDEN [$label] \"$pattern\" — $count hit(s):"
  printf '%s\n' "$filtered" | sed 's/^/   /'
  echo ""
}

# -----------------------------------------------------------------------------
# Run scans
# -----------------------------------------------------------------------------

echo "Linting for forbidden vocabulary (ADR-010 / UX Spec §5.6 / Constraint 10)..."
echo "Scope: ${EXISTING_DIRS[*]}"
echo ""

for term in "${HI_UDHAAR[@]}"; do
  scan "hi-udhaar" fixed "$term" "hi-udhaar"
done

for term in "${HI_MYTHIC[@]}"; do
  scan "hi-mythic" fixed "$term" "hi-mythic"
done

for term in "${EN_IDENTIFIERS[@]}"; do
  # fixed-icase: case-insensitive substring so `dueDate` also matches DueDate,
  # dueDateIso, DUEDATE, InterestRate, interestRateBps etc.
  scan "en-identifier" fixed-icase "$term" "en-identifier"
done

for pattern in "${EN_IDENTIFIER_COMPOUND_PATTERNS[@]}"; do
  # regex mode — catches camelCase/PascalCase compounds (interestAmount,
  # totalLoan, penaltyFee, DebtBalance) WITHOUT matching standalone prose
  # words (followed by spaces/punct). NOT exempt on legal pages.
  scan "en-lending-compound" regex "$pattern" "en-lending-compound"
done

for term in "${EN_LENDING[@]}"; do
  scan "en-lending" word-icase "$term" "en-lending"
done

# -----------------------------------------------------------------------------
# Verdict
# -----------------------------------------------------------------------------

if [ "$FAIL" -eq 0 ]; then
  echo "✓ Forbidden-vocabulary lint PASSED — no banned terms in production source."
  exit 0
fi

echo ""
echo "✗ Forbidden-vocabulary lint FAILED — $TOTAL_HITS violation(s)."
echo "  References: CLAUDE.md §3, ADR-010, UX Spec §5.6, Brief Constraint 10."
echo "  To exempt a legitimate line: append \"// LINT-FORBIDDEN-ALLOW: <reason>\"."
exit 1
