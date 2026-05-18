You are implementing Phase A (P0) production readiness for Yugma Dukaan.
Branch off from main into a worktree using /superpowers:using-git-worktrees.
Branch name: feat/prod-readiness-A1-typography

CONTEXT (read these files before starting):
- C:\Alok\Business Projects\Almira-Project\CLAUDE.md — project non-negotiables
- C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md §15 P1.A (fonts drift)
- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A1, A2, A4 (your implementation blueprint)

MODEL: Opus 4.7 (execution tier for this project per CLAUDE.md project memory)

AUTONOMY INSTRUCTION: Implement autonomously following the plan recommendations exactly.
If you hit a non-obvious design decision or anything that feels risky, run:
  codex exec "<your question here>"
before proceeding. Do not guess on architecture decisions — validate with Codex first.

YOUR SCOPE — implement EXACTLY these 3 gates in order:

=== GATE A1: Font subsetting + pubspec bundling ===

Current state: assets/fonts/subset/ has Tiro + Mukta×2 + DMMono but NO Fraunces or EB Garamond.
No fonts: block exists in any pubspec.yaml.

Work:
1. Read tools/generate_devanagari_subset.sh to understand the existing pattern.
2. Create tools/generate_latin_subset.sh that subsets Fraunces and EB Garamond:
   - Source: download Fraunces + EB Garamond TTF from Google Fonts static URLs (or use pyftsubset on locally available files)
   - Glyph set: basic Latin (U+0020–U+007E) + extended Latin (U+0080–U+024F) + common punctuation
   - Output: assets/fonts/subset/Fraunces-Regular.woff2, Fraunces-Medium.woff2, EBGaramond-Regular.woff2
   - Target budget: ≤30KB per file
   - Verify budget check (mirror the existing budget check in generate_devanagari_subset.sh)
3. Run the existing generate_devanagari_subset.sh to regenerate the 4 Devanagari subsets (they already exist but confirm they're current)
4. Add fonts: block to apps/customer_app/pubspec.yaml (under flutter:) declaring all 5 families:
   - Tiro Devanagari Hindi: assets/fonts/subset/TiroDevanagariHindi-Regular.woff2 — but pubspec needs TTF for Flutter, not woff2. IMPORTANT: for Flutter font bundling you need the TTF, not woff2. Either:
     (a) run the subsetter to also emit TTF format (preferred), OR
     (b) source the original TTF files and subset them to TTF
     Ask Codex: "For Flutter pubspec fonts: block, should we bundle the full-glyph TTF or a subset TTF? What are the tradeoffs?"
5. Same fonts: block in apps/shopkeeper_app/pubspec.yaml
6. Add a golden screenshot test: apps/customer_app/test/golden/typography_smoke_test.dart
   - Renders a Widget with each font family + Devanagari text from AppStringsHi
   - Asserts no fallback to Roboto (check via Theme.of(context).textTheme)
7. Run: melos run test (confirm existing tests still pass)

TDD: Write the golden test first (red), then add fonts: block (green), then refactor.
Commit A1: "feat(A1): bundle Tiro/Mukta/Fraunces/EBGaramond/DMMono — make typography stack real"

=== GATE A2: Invoice PDF Hindi rendering ===

Current state: apps/customer_app/lib/features/orders/order_detail_screen.dart:423-432 uses pw.Font.helvetica() with explicit TODO(F021).

Work:
1. Read order_detail_screen.dart around line 423 to understand the InvoiceTemplate call site.
2. Create assets/fonts/full/ directory. Drop full-glyph TTF files there (not subset — pdf package needs complete glyph coverage):
   - TiroDevanagariHindi-Regular.ttf
   - Mukta-Regular.ttf
   - Fraunces-Regular.ttf (for headings/English)
   - EBGaramond-Regular.ttf (for body English)
3. Add assets/fonts/full/*.ttf to apps/customer_app/pubspec.yaml assets list (separate from fonts: block — these are raw assets, not Flutter font declarations)
4. In order_detail_screen.dart (or InvoiceTemplate if it's a separate file), replace pw.Font.helvetica() with:
   - Load fonts via rootBundle.load('assets/fonts/full/TiroDevanagariHindi-Regular.ttf')
   - Use pw.ThemeData.withFont(base: devaFont, bold: devaFont) for Hindi runs
   - Use Mukta for body, EBGaramond for English sections
5. Write a widget test in test/features/orders/invoice_template_test.dart asserting:
   - pw.Font instances are not pw.Font.helvetica() (negative assertion)
   - PDF generation completes without throwing (integration-style, mock rootBundle if needed)
6. Run: flutter test apps/customer_app/

TDD: test first (red on helvetica check), then replace font loading (green).
Commit A2: "feat(A2): fix invoice PDF Devanagari rendering — bundle TTF fonts for pdf package"

=== GATE A4: Marketing site self-host fonts ===

Depends on: A1 woff2 files existing in assets/fonts/subset/

Work:
1. Copy woff2 files to apps/marketing_site/public/fonts/:
   - TiroDevanagariHindi-Regular.woff2
   - Mukta-Regular.woff2, Mukta-Medium.woff2
   - Fraunces-Regular.woff2 (from A1)
   - EBGaramond-Regular.woff2 (from A1)
2. Edit apps/marketing_site/src/layouts/BaseLayout.astro:26-31:
   - REMOVE the <link rel="preconnect" href="https://fonts.googleapis.com"> and sibling preconnect
   - REMOVE the <link href="https://fonts.googleapis.com/css2?..." rel="stylesheet">
   - REPLACE with a <style> block containing @font-face rules pointing to /fonts/*.woff2 with font-display: swap
3. Add to .github/workflows/marketing-ci.yml a step after build:
   - name: Verify no external font CDN
   - run: "! grep -r 'fonts.googleapis.com\|fonts.gstatic.com' apps/marketing_site/dist/"
4. Local test: cd apps/marketing_site && npm run build && npm run preview
   - Confirm zero network requests to fonts.googleapis.com in DevTools
5. Run: npm run build in apps/marketing_site/ to confirm clean build

Commit A4: "feat(A4): self-host fonts on marketing site — remove Google Fonts CDN (DPDP + Constraint 4)"

=== DONE CONDITION ===
- All 3 gate commits on branch feat/prod-readiness-A1-typography
- melos run test passes
- flutter test apps/customer_app/ passes
- cd apps/marketing_site && npm run build completes without error
- grep for "fonts.googleapis.com" in marketing_site/dist/ returns empty
- Report any issues or Codex consultations back to the orchestration session

DO NOT merge or push. Leave the branch for the orchestrator to review + merge.
DO NOT touch: firestore.rules, functions/, apps/shopkeeper_app/lib/features/ (except pubspec), BaseLayout.astro footer (A5 will handle it)
