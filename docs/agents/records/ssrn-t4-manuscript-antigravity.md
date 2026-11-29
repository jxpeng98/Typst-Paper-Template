## Summary
Status: passed
Passed: 133
Failed: 0
Decisions needed:
- None
Commit: 299149698138b990c7455badbe2a8908d00f36af

## Changes

- `paper_template.typ`:
  - **S9 (Appendix)**: Exported `appendix(pagebreak: true, doc)` usable as `#show: appendix` or `#show: appendix.with(pagebreak: false)`. Resets heading counter and sets `heading(numbering: "A.1", supplement: "Appendix")` so `@sec` renders `"Appendix A"` / `"Appendix A.1"`; resets table, image, raw figure, and equation counters at each level-1 appendix heading; numbers figures and tables `"A1"`, `"A2"`, `"B1"`, ... (`"Table A1"`) and equations `"(A1)"`, `"(B1)"`, ...; updated `show ref` using `_paper-in-appendix.at(el.location())` so forward references to appendix equations from the main body also render `"(A1)"` / `"(B1)"` accurately.
  - **S8 (References before appendix)**: Added `_paper-bib-config` and `_paper-appendix-placed-bib` states so when `meta.bibliography` is set and the body invokes `#show: appendix`, `meta.bibliography` renders once before the appendix (honouring `bibliography-pagebreak`), and the end-of-document bibliography is skipped. Unconditional state updates outside `context` ensure convergence with zero warnings.
  - **S10 (Line numbers & running head)**:
    - Added `layout.line-numbers` (default `false`): renders continuous left-margin line numbers at `0.75B` muted via `set par.line(..., numbering-scope: "document")` on body pages only, never on the cover page and never on page 1 in inline mode.
    - Added `meta.short-title` (default `none`): renders centred `0.85B` italic muted running head on body pages only, never on the cover page and never on page 1 in inline mode, keeping page numbers at the bottom centre (`0.9B`).
- `tests/stress-paper.typ`: Added forward cross-references to the appendix in Section 4 (`@app-sensitivity`, `@tab-app-sens`, `@eq-app-delay`, `@app-calibration`, `@tab-app-calib`) and a two-section `#show: appendix` (`A Sensitivity Analysis` with `A.1`, `(A1)`, `Table A1` + `table-note`; `B Calibration Summary` with `(B1)`, `Table B1`) verifying counter resets and single bibliography placement before the appendix.
- `tests/options.typ` & `scripts/check.sh`: Added `line-numbers` and `short-title` inputs and three `OPTIONS_VARIANTS` entries only (`options-linenumbers`, `options-shorttitle`, `options-inline-manuscript`).
- `tests/appendix-inline.typ`: Added test for `appendix.with(pagebreak: false)` with `meta.bibliography` in inline mode.

## Verification

All verify commands were executed with Typst 0.15.1 (`typst 0.15.1 (9dfd3a08)`) and ImageMagick 7.1.2-32:

- `bash scripts/check.sh`: passed (26 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --ci`: passed (26 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --png .build/png`: passed (52 passed, 0 failed; 26 PDFs + 68 rendered PNG pages at 144 ppi)
- `bash scripts/check.sh --diff main`: passed (29 passed, 0 failed) — `Unchanged: 0 | Changed: 5 | Added: 63 | Removed: 0`
  - All 5 pages existing on `main` (`example-1.png`, `example-2.png`, `example-brief-1.png`, `template-main-1.png`, `template-main-2.png`) had identical AE values to t3.
- **Zero-regression diff against t3 (`0353368`) with all new options off** (run immediately after `paper_template.typ` edits, before adding new tests):
  - `bash scripts/check.sh --diff 0353368`: passed (44 passed, 0 failed) — **`Unchanged: 58 | Changed: 0 | Added: 0 | Removed: 0`** across all 22 documents / 58 pages.
- **Visual inspection**:
  - `stress-paper-3.png`: forward refs render `"Appendix A (see Table A1 and (A1))"` and `"Appendix B (Table B1)"`.
  - `stress-paper-4.png`: `"References"` placed once on page 3 before the appendix, zero duplicate at end.
  - `stress-paper-5.png`: `"A Sensitivity Analysis"`, `"A.1 Alternative Demand Elasticities"`, `"(A1)"`, `"Table A1:"` with `table-note`, `"B Calibration Summary"`, `"(B1)"`, `"Table B1:"` (counters reset per appendix section).
  - `appendix-inline-1.png`: `appendix.with(pagebreak: false)` keeps `"1 Main Note"`, `"References"`, and `"A Auxiliary Derivation"` (`(A1)`) on page 1.
  - `options-linenumbers-1.png` / `-2.png` / `-3.png`: no line numbers on cover; continuous `0.75B` muted line numbers (`1..19`, `20..24`) on body pages.
  - `options-shorttitle-1.png` / `-2.png`: no running head on cover; centred `0.85B` italic muted `"Option Matrix Verification"` on body pages with page numbers at bottom centre.
  - `options-inline-manuscript-1.png` / `-2.png`: neither line numbers nor running head on page 1 in inline mode; both appear on page 2.

## Screenshots

Before/after renders captured under `.build/screens/ssrn-t4-manuscript/`:
- Before (options-off baseline):
  - `.build/screens/ssrn-t4-manuscript/before/options-2.png`
  - `.build/screens/ssrn-t4-manuscript/before/options-inline-1.png`
  - `.build/screens/ssrn-t4-manuscript/before/options-inline-2.png`
- After (`optimize/2026-11`):
  - `.build/screens/ssrn-t4-manuscript/after/stress-paper-3.png` (main body with forward appendix refs)
  - `.build/screens/ssrn-t4-manuscript/after/stress-paper-4.png` (references page placed before the appendix)
  - `.build/screens/ssrn-t4-manuscript/after/stress-paper-5.png` (appendix page with A/A.1, Table A1, (A1), B, Table B1, (B1))
  - `.build/screens/ssrn-t4-manuscript/after/appendix-inline-1.png` (`appendix.with(pagebreak: false)`)
  - `.build/screens/ssrn-t4-manuscript/after/options-linenumbers-1.png` (cover without line numbers)
  - `.build/screens/ssrn-t4-manuscript/after/options-linenumbers-2.png` (line-numbered body page 1)
  - `.build/screens/ssrn-t4-manuscript/after/options-linenumbers-3.png` (continuous line numbers on page 2)
  - `.build/screens/ssrn-t4-manuscript/after/options-shorttitle-1.png` (cover without running head)
  - `.build/screens/ssrn-t4-manuscript/after/options-shorttitle-2.png` (body page with running head)
  - `.build/screens/ssrn-t4-manuscript/after/options-inline-manuscript-1.png` (inline page 1 without line numbers or running head)
  - `.build/screens/ssrn-t4-manuscript/after/options-inline-manuscript-2.png` (inline page 2 with both line numbers and running head)

## Regressions fixed / pre-existing issues

- Resolved remaining items of F10 (appendix numbering and supplement, references before appendix, continuous line numbers, running head).
- Avoided parameter shadowing of `std.pagebreak` inside `appendix(pagebreak: true, doc)` and ensured forward equation references from main sections into the appendix resolve to `(A1)` / `(B1)` via `_paper-in-appendix.at(el.location())`.
- Zero regressions against t3 (`0353368`): 58/58 unchanged pages when new options are off.

## Decisions needed

- None

## Commit hash

`299149698138b990c7455badbe2a8908d00f36af`
