# Font subset build — one-time setup + rebuild procedure

This runbook describes how to run `tools/generate_devanagari_subset.sh` to
produce the bundled Devanagari + English + mono font files consumed by
`apps/customer_app` and `apps/shopkeeper_app`.

## Why

Per **Brief Constraint 4** the Yugma Dukaan font stack is exactly five
families, none of them substitutable:

| Role | Family | Source |
|---|---|---|
| Devanagari display | **Tiro Devanagari Hindi** | Google Fonts (OFL) |
| Devanagari body | **Mukta** (Regular + Medium) | Google Fonts (OFL) |
| English display | **Fraunces** (italic reserved for the B1.13 invoice signature) | Google Fonts (OFL) |
| English body | **EB Garamond** | Google Fonts (OFL) |
| Numerics / timestamps / prices | **DM Mono** | Google Fonts (OFL) |

Caveat, Inter, Roboto, and Noto Sans Devanagari are **forbidden as bundled
assets** per Brief Constraint 4. Noto is permitted as a *runtime fallback*
only (when a glyph is missing from the subsetted bundle — PRD I6.9 AC
edge case #1).

Per **PRD I6.9 AC #4** the bundled payload must fit inside:

- Devanagari pair (Tiro Devanagari Hindi + Mukta): **≤ 100 KB**
- English + mono (Fraunces + EB Garamond + DM Mono): **≤ 60 KB**

Subsetting is mandatory — shipping the full TTFs would blow both budgets
by 20-50× and hurt Tier-3 3G cold-start times in ways the Brief § UX
Spec §7 specifically prohibits.

Per the **free features only** memory rule, the entire pipeline is free:
all 5 fonts are Open Font License, `fonttools` is BSD, `curl` is free.
Zero subscriptions, zero API keys.

## One-time dev environment setup

Install `fonttools` with brotli + zopfli encoders (needed for woff2 output):

```bash
pip install fonttools brotli zopfli
```

Verify:

```bash
pyftsubset --help | head -3
# Expect: "usage: fonttools subset ..."
```

## Running the subset build

From the project root:

```bash
bash tools/generate_devanagari_subset.sh
```

Output files land in `assets/fonts/subset/` as `.woff2`:

```
assets/fonts/subset/
├── TiroDevanagariHindi-Regular.woff2
├── Mukta-Regular.woff2
├── Mukta-Medium.woff2
├── Fraunces-Regular.woff2
├── EBGaramond-Regular.woff2
└── DMMono-Regular.woff2
```

The script prints a budget check at the end:

```
Budget check vs PRD I6.9 AC #4:
  Devanagari pair: 87234 bytes (85 KB) — budget 102400 (100 KB)
  English + mono: 52110 bytes (50 KB) — budget 61440 (60 KB)
```

If either pair exceeds its budget, the script prints a `WARNING` line.
Investigate which glyphs are pulling the weight via:

```bash
pyftsubset --help-options
# --text-file= is what the script uses
# Experiment with smaller coverage if the budget is breached
```

## When to rerun

Rerun the script whenever `strings_hi.dart` or `strings_en.dart` gains a
new glyph not already covered by the 200-character Devanagari safety
buffer or the Latin basic coverage. The script auto-extracts glyphs from
both strings files on every run, so the source-of-truth is always current.

**CI integration (future):** a GitHub Actions workflow `ci-fonts.yml`
will re-run this script on every PR that touches `strings_*.dart` and
fail the build if the subsetted output differs from the committed
`assets/fonts/subset/` files. That CI wire-up is deferred until the
first successful local run produces the initial subset set.

## Wiring the subset files into the Flutter apps

After the script produces the output files, register them in
`apps/customer_app/pubspec.yaml` and `apps/shopkeeper_app/pubspec.yaml`
under `flutter.fonts`:

```yaml
flutter:
  fonts:
    - family: Tiro Devanagari Hindi
      fonts:
        - asset: ../../assets/fonts/subset/TiroDevanagariHindi-Regular.woff2
    - family: Mukta
      fonts:
        - asset: ../../assets/fonts/subset/Mukta-Regular.woff2
        # Mukta-Medium dropped per PRD I6.9 AC #4 budget — faux-bold from Regular.
    - family: Fraunces
      fonts:
        - asset: ../../assets/fonts/subset/Fraunces-Regular.woff2
    - family: EB Garamond
      fonts:
        - asset: ../../assets/fonts/subset/EBGaramond-Regular.woff2
    - family: DM Mono
      fonts:
        - asset: ../../assets/fonts/subset/DMMono-Regular.woff2
```

## State (2026-05-21) — P0-1 budget compliance + Codex review fixes

The subset pipeline has been run and the resulting font files are committed
to `assets/fonts/subset/`, `packages/lib_core/assets/fonts/subset/`, and
`apps/marketing_site/public/fonts/`.
Current measured sizes (woff2 wire-format):

| File | Bytes | KB |
|---|---|---|
| TiroDevanagariHindi-Regular.woff2 | 45,788 | 44 |
| Mukta-Regular.woff2 | 48,416 | 47 |
| **Devanagari pair total** | **94,204** | **91** (budget 100) |
| Fraunces-Regular.woff2 | 38,148 | 37 |
| EBGaramond-Regular.woff2 | 12,236 | 12 |
| DMMono-Regular.woff2 | 4,544 | 4 |
| **Latin + mono trio total** | **54,928** | **53** (budget 60) |

### Codex review round 1 fixes (2026-05-21)

Two glyphs were missing from the committed fonts — `ञ` (U+091E) and `ृ`
(U+0943) — because they appear in hardcoded strings outside `strings_hi.dart`
that the auto-extract step does not scan:
- `dpdp_consent_sheet.dart:47` — `विज्ञापन` requires `ञ`
- `apps/marketing_site/public/index.astro:122` — `GST पंजीकृत` requires `ृ`

Fix: both added to `DEVANAGARI_COMMON_GLYPHS` safety buffer in
`tools/generate_devanagari_subset.sh`. The `kern` and `locl` OpenType features
were simultaneously dropped (kerning not critical at app font sizes; no
locale-specific variants referenced by `YugmaThemeExtension`), recovering
~10 KB that offset the size increase from the 2 restored glyphs.

### Medium weights dropped (P0-1 trade-off)

To hit the budgets, `Mukta-Medium.woff2` and `Fraunces-Medium.woff2` were
dropped from the bundle. The fonts hit a structural floor in subsetting
(~38 KB per Fraunces weight, ~57 KB Mukta-Regular) that left no room for
both weights of either family.

Effect on rendering:
- `FontWeight.w500` with `Mukta` or `Fraunces` now falls back to faux-bold
  synthesis from the Regular weight at runtime.
- Latin script tolerates faux-bold well; Devanagari faux-bold is noticeable
  but accepted for the controlled Sunil pilot. Revisit after pilot UX
  feedback per `~/.claude/plans/this-project-is-ready-merry-sunrise.md` §3
  P2-1.

### CI enforcement

The budgets are now enforced in `.github/workflows/ci-flutter.yml` via
`tools/check_font_budgets.sh`. Any PR that pushes the woff2 totals over
the budget fails CI.

### Cold-start verification (deferred to physical-device test)

Cold-start time on the 5-device matrix (Realme C21, Redmi 9, Tecno Spark
9T, Galaxy M04, Lava Blaze 2 5G) on 3G must be confirmed <3s per Brief
§ UX Spec §7. The byte-budget compliance is necessary but not sufficient
— actual on-device measurement is a separate manual step that needs the
hardware. Track under `docs/runbook/hindi_design_capacity_verification.md`.

## Cleaning up

To remove the subset files and start over:

```bash
rm -rf assets/fonts/subset/
bash tools/generate_devanagari_subset.sh
```

The script is idempotent — rerunning produces identical output if the
source strings files haven't changed.
