## Summary
Status: passed
Passed: 93
Failed: 0
Decisions needed:
- None
Commit: e9050364abd823f7ae75c7327b70bd89581b0886

## Changes

- `paper_template.typ`:
  - **S4 / F1 / F3 / F7 / F12 (Cover title page)**:
    - Kept cover page unnumbered (`page(numbering: none)`) and body page numbering starting at 1, bottom centre, at `0.9B` via a custom `footer: context { ... }`.
    - Positioned cover title ~1/5 down the text area using `std.layout` + `measure` with footnote height reservation so `top-pad = min(0.2 * text-height, spare)` collapses smoothly to `0pt` before any cover content spills to a second page.
    - Scaled cover typography from `B` (preserving all flat and grouped overrides): title `1.6B` bold centred with balanced line breaks (`par(linebreaks: "optimized")`) within `85%` width; subtitle `1.15B` regular; author name `1.05B` bold, department/affiliation `0.95B` italic, email `0.9B` muted link (fixed `show link` color override on email links), row gap `1.2B`, gutter `2B`; vertical gaps `0.6B` (title→subtitle), `2B` (→authors), `1.6B` (→date), `2.4B` (→abstract), scaled by `compact`/`relaxed`.
    - Updated date line to `"This version: <date>"` at `0.95B` muted (fixing F12 hard-coded 11pt), and added optional `meta.draft-note` at `0.9B` italic muted directly below with zero gap when absent.
    - Fixed F1 by wrapping `render-frontmatter` in `align(center, block(width: text-width)[...])` (default `86%`), with `1B` bold centred `"Abstract"` label (fixing F12), `0.95B` single-spaced justified abstract text with no indent, and italic `"Keywords:"` / `"JEL Classification:"` labels in the same block. Removed stray whitespace before title/author footnote symbols.
  - **S5 (Inline title)**: Styled inline title (`1.45B` bold centred), author grid, date/draft note, and centered S4 abstract block with tighter inline gaps (`0.45B`, `1.2B`, `1.0B`, `1.4B`); page 1 numbered 1 at `0.9B`, cover/author footnotes use symbols and body footnotes restart at 1.
  - **S10 (PDF metadata)**: Added recursive `_plain-text`, `_clean-text`, and `_extract-keywords` helpers to populate `set document(title: ..., author: ..., keywords: ...)` with plain text and safely handle rich content (math, emphasis, smart quotes, line breaks, footnotes) without error.
- `tests/stress-paper.typ`: Expanded abstract to ~160 words and added a second author note (`Tariq Mansour`) so the 3-author cover exercises `*`, `†`, `‡` symbol footnotes alongside acknowledgments, keywords, and JEL codes.
- `tests/options.typ`: Added `sys.inputs` support for `draft-note` and `rich-meta` (rich-content title and keywords including `#emph`, `$alpha$`, `*strong*`, and smart quotes).
- `scripts/check.sh`: Added three `OPTIONS_VARIANTS` entries only (`options-draft`, `options-inline-draft`, `options-richmeta`).

## Verification

All verify commands were executed with Typst 0.15.1 (`typst 0.15.1 (9dfd3a08)`) and ImageMagick 7.1.2-32:

- `bash scripts/check.sh`: passed (18 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --ci`: passed (18 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --png .build/png`: passed (36 passed, 0 failed; 18 PDFs + 49 rendered PNG pages at 144 ppi)
- `bash scripts/check.sh --diff main`: passed (21 passed, 0 failed) — `Unchanged: 0 | Changed: 5 | Added: 44 | Removed: 0`
  - Changed pages vs `main` (all intended by t1 + t2): `example-1.png`, `example-2.png`, `example-brief-1.png`, `template-main-1.png`, `template-main-2.png`.
- **PDF metadata inspection** (XMP `<dc:title>`, `<dc:creator>`, `<pdf:Keywords>` verified directly in compiled PDFs):
  - `.build/pdf/stress-paper.pdf`: title `"Adaptive Capacity Allocation in Regional Freight Corridors and Multi-Hub Networks"`, creator `"Elena Navarro, Tariq Mansour, Hannah Lindholm"`, keywords `"freight corridors, slot allocation, network equilibrium, terminal congestion, schedule buffers"`.
  - `.build/pdf/options-richmeta.pdf`: compiled with zero errors/warnings; title `"Option Matrix Verification Manuscript"`, creator `"Clara Osei, David Kowalski"`, keywords `"layout options, α-rhythm, typography, \"quoted term\""`.
- **Overflow collapse verification**: Tested a temporary 310-word abstract cover (with subtitle, 3 authors, draft note, keywords, JEL, and 2 cover footnotes); top padding collapsed to `0pt` and the entire cover remained on a single page (2 pages total with body).
- **Visual inspection**: Verified centered abstract block, ~1/5 top positioning, S4 vertical gaps, muted email links, unnumbered cover / `0.9B` page 1 body footer, symbol cover footnotes (`*`, `†`, `‡`) and numeric body footnotes restarting at `1`, `draft-note` present (`options-draft-1.png`, `options-inline-draft-1.png`) vs absent with zero gap (`options-1.png`), inline layout (`example-brief-1.png`, `options-inline-1.png`), and unchanged t1 body typography (`stress-paper-2.png`).

## Screenshots

Before/after renders captured under `.build/screens/ssrn-t2-titlepage/` (before from `--diff main` reference render, after from working tree):
- Before (`main`):
  - `.build/screens/ssrn-t2-titlepage/before/example-1.png`
  - `.build/screens/ssrn-t2-titlepage/before/example-2.png`
  - `.build/screens/ssrn-t2-titlepage/before/example-brief-1.png`
  - `.build/screens/ssrn-t2-titlepage/before/template-main-1.png`
  - `.build/screens/ssrn-t2-titlepage/before/template-main-2.png`
- After (`optimize/2026-11`):
  - `.build/screens/ssrn-t2-titlepage/after/example-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/example-2.png`
  - `.build/screens/ssrn-t2-titlepage/after/example-brief-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/template-main-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/template-main-2.png`
  - `.build/screens/ssrn-t2-titlepage/after/stress-paper-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/stress-paper-2.png`
  - `.build/screens/ssrn-t2-titlepage/after/options-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/options-draft-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/options-inline-1.png`
  - `.build/screens/ssrn-t2-titlepage/after/options-inline-draft-1.png`

## Regressions fixed / pre-existing issues

- Resolved F1 (left-aligned cover abstract box), F3 (cover unnumbered, body starts at 1 at `0.9B`), F7 (crowded cover spacing and top placement), and F12 (hard-coded 11pt Abstract label and This Version date line).
- Fixed muted author email links being overridden to accent colour by document-level `show link: set text(fill: cfg.accent)`.
- Resolved `std.layout` parameter shadowing inside `paper(...)` and refined overflow top-padding collapse after initial `1fr`-ratio overflow testing left a small top gap before spilling `Keywords:` onto page 2.
- Intentionally deferred per plan: F5, F6, bibliography styling/placement (t3), and appendix / line numbers / running head (t4).

## Decisions needed

- None

## Commit hash

`e9050364abd823f7ae75c7327b70bd89581b0886`
