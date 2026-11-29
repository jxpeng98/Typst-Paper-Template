## Summary
Status: passed
Passed: 78
Failed: 0
Decisions needed:
- None
Commit: ecafacbc7b31ca9488e20e7355ce0d9b13b994eb

## Changes

- `paper_template.typ`:
  - **S1 / D2 / D4 (Body text)**: Changed default body size `B` to `12pt` (keeping flat `fontsize` and grouped `theme.body-size`/`fontsize`/`font-size` overrides). Added `layout.paper` (default `"a4"`) and `layout.line-spacing` (`"single"`, `"onehalf"`, `"double"`, targeting ~1.30B, ~1.50B, ~2.00B baseline-to-baseline distance via measured `0.64em` / `0.84em` / `1.34em` leading; legacy `body-line-leading` still wins). Set default `body-first-line-indent` to `1.5em` (no indent after headings/blocks), `body-paragraph-spacing` equal to leading (zero extra gap between paragraphs, overridable by explicit `body-paragraph-spacing`), `lang: "en"` with `hyphenate: auto`, and single-spaced `par` rules on footnotes, `figure.caption`, `table`, and `std.bibliography` (abstract remains single-spaced via `render-frontmatter`).
  - **S2 / F8 (Headings)**: Switched heading numbering to `"1.1"` (no trailing dot), added a `0.6em` number-to-title gap via `show heading`, scaled heading sizes from `B` (`1.2B` bold / `1.05B` bold / `1.0B` regular italic), scaled above/below gaps from `B` (`2.0B/0.9B`, `1.6B/0.7B`, `1.3B/0.6B` in `default`, scaled by `compact`/`relaxed`), kept all headings sticky and non-hyphenated, defaulted `heading-font` to the resolved body font, and removed the hard-coded 14pt bibliography heading rule so bibliography inherits H1 styling.
  - **S3 / D3 / F4 (Mathematics)**: Added `default-math-font = ("STIX Two Math", "New Computer Modern Math")` overridable via `theme.math-font`, set display equation spacing to `0.8B` above and below, and added a `show ref` rule so equation references render `(1)` with no `"Equation"` supplement while remaining clickable links.
  - **S6 / F9 (Footnotes)**: Set footnote separator to `line(length: 30%, stroke: 0.5pt + cfg.rule)`, entry size to `0.83B`, single-spaced entries, and `0.5em` gap between entries.
  - **F3 (Cover numbering)**: Rendered cover page (`maketitle: true`) inside `page(numbering: none)[...]` followed by `counter(page).update(1)` so the cover is unnumbered and body pages start at 1. Left `render-title-block` / `render-frontmatter` (t2, including F12) untouched.
  - **S11 / F11 (Code quality)**: Removed duplicated `set math.equation`, `set footnote.entry`, `set par`, and `set text(spacing: ...)` rules, replaced no-op `columns(1, doc)` with `doc`, and simplified `resolve-paper-config` to accept one `flat` dictionary instead of 31 positional parameters.
- `tests/options.typ`: Added `sys.inputs` support for `line-spacing` (default `"single"`) and `paper` (default `"a4"`), plus a second body paragraph and multi-line caption/footnote to visually verify line-spacing isolation.
- `scripts/check.sh`: Added four `OPTIONS_VARIANTS` entries only (`options-single`, `options-onehalf`, `options-double`, `options-letter`).

## Verification

All verify commands were executed with Typst 0.15.1 (`typst 0.15.1 (9dfd3a08)`) and ImageMagick 7.1.2-32:

- `bash scripts/check.sh`: passed (15 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --ci`: passed (15 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --png .build/png`: passed (30 passed, 0 failed; 15 PDFs + 41 rendered PNG pages at 144 ppi)
- `bash scripts/check.sh --diff main`: passed (18 passed, 0 failed) — `Unchanged: 0 | Changed: 5 | Added: 36 | Removed: 0`
  - Changed pages vs `main` (all intended by S1–S3, S6, F3): `example-1.png`, `example-2.png`, `example-brief-1.png`, `template-main-1.png`, `template-main-2.png`.
- Visual & dimensional checks performed on rendered PNGs:
  - Baseline-to-baseline measured via Typst layout at 12pt Times New Roman: `0.64em` = 1.302B (`single`), `0.84em` = 1.502B (`onehalf`), `1.34em` = 2.002B (`double`).
  - Line length on `stress-paper-2.png` runs ~88–92 characters per line.
  - Paper dimensions verified via `magick identify`: `options-2.png` = `1191x1684` (A4 @ 144 ppi), `options-letter-2.png` = `1224x1584` (US Letter @ 144 ppi).
  - Verified visually: indented body paragraphs with zero extra gap, unindented first paragraphs after headings/blocks, `"1 Introduction"` / `"2.1 Network Primitives"` / italic `"2.1.1 Flow Balance and Delay Cost"`, STIX Two Math, `(1)` equation references, 30% 0.83B footnote rules, single-spaced footnotes/captions/tables/references in `options-onehalf` and `options-double`, and explicit flat values (`fontsize: 11pt`, `body-line-leading: 0.65em`, `body-paragraph-spacing: 0.55em`) preserved in `legacy-flat-2.png`.

## Screenshots

Before/after renders captured under `.build/screens/ssrn-t1-typography/` (before from `--diff main` reference render, after from working tree):
- Before (`main`):
  - `.build/screens/ssrn-t1-typography/before/example-1.png`
  - `.build/screens/ssrn-t1-typography/before/example-2.png`
  - `.build/screens/ssrn-t1-typography/before/example-brief-1.png`
  - `.build/screens/ssrn-t1-typography/before/template-main-1.png`
  - `.build/screens/ssrn-t1-typography/before/template-main-2.png`
- After (`optimize/2026-11`):
  - `.build/screens/ssrn-t1-typography/after/example-1.png`
  - `.build/screens/ssrn-t1-typography/after/example-2.png`
  - `.build/screens/ssrn-t1-typography/after/example-brief-1.png`
  - `.build/screens/ssrn-t1-typography/after/template-main-1.png`
  - `.build/screens/ssrn-t1-typography/after/template-main-2.png`
  - `.build/screens/ssrn-t1-typography/after/stress-paper-1.png`
  - `.build/screens/ssrn-t1-typography/after/stress-paper-2.png`
  - `.build/screens/ssrn-t1-typography/after/stress-paper-3.png`
  - `.build/screens/ssrn-t1-typography/after/stress-paper-4.png`
  - `.build/screens/ssrn-t1-typography/after/legacy-flat-2.png`
  - `.build/screens/ssrn-t1-typography/after/options-single-2.png`
  - `.build/screens/ssrn-t1-typography/after/options-onehalf-2.png`
  - `.build/screens/ssrn-t1-typography/after/options-double-2.png`
  - `.build/screens/ssrn-t1-typography/after/options-double-3.png`
  - `.build/screens/ssrn-t1-typography/after/options-letter-2.png`

## Regressions fixed / pre-existing issues

- Fixed F2 (indented body paragraphs with zero extra gap), F3 (unnumbered cover page, body starts at page 1), F4 (STIX Two Math with NCM Math fallback), F8 (B-scaled headings and non-dotted numbering), F9 (line length ~88–92 chars, 30% footnote rule, `(1)` equation references), and F11 (removed duplicated rules, `columns(1, doc)`, and 31-arg `resolve-paper-config`).
- Caught and resolved Typst parameter shadowing of `bibliography` inside `paper(...)` by using `show std.bibliography:`.
- Intentionally deferred per plan: F1, F7, F12 (title block, t2), F5, F6, bibliography spacing/placement (t3), and F10 appendix/line-numbers/running-head (t4).

## Decisions needed

- None

## Commit hash

`ecafacbc7b31ca9488e20e7355ce0d9b13b994eb`
