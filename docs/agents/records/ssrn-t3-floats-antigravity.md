## Summary
Status: passed
Passed: 113
Failed: 0
Decisions needed:
- None
Commit: 03533684f65e3c63d3ab8a91111932989a149681

## Changes

- `paper_template.typ`:
  - **S7 (Figures, captions, tables, and `table-note`)**:
    - Added `1.5B` vertical spacing above and below `table`, `image`, and `raw` figures (scoped by `kind` so `great-theorems` figures remain unaffected), positioned table captions on top and figure captions below, and formatted captions at `0.92B` single-spaced with bold `"Table 1:"` / `"Figure 1:"` labels and regular caption text.
    - Implemented default booktabs table styling (`stroke: none`, `inset: (x: 0.6em, y: 0.4em)`, `0.92B` single-spaced text, `0.8pt` top/bottom rules, `0.5pt` rule under header row, zero vertical rules) with `table.hline` inspection so user-provided horizontal rules never double up and single-row tables do not get duplicate midrules.
    - Added one-line plain-grid opt-out via either `layout.table-style: "plain"` or a user `set table(stroke: ...)` rule.
    - Exported `table-note(body)` rendering `0.85B`, left-aligned, single-spaced notes below a table inside its figure.
  - **S8 (Bibliography, excluding before-appendix placement for t4)**:
    - Added `set std.bibliography(style: "chicago-author-date", title: "References")` so explicit `bibliography(style:, title:)` arguments win for both `meta.bibliography` and manual `#bibliography(...)`.
    - Styled entries at `0.95B` single-spaced with `~0.6B` visual spacing between entries (`par.spacing` / `block.spacing` / `grid.row-gutter` set to `1.2B`) and preserved hanging indent from the style.
    - Added `layout.bibliography-pagebreak` (`auto | true | false`): defaults to pagebreak in cover mode (`maketitle: true`) and same-page continuation in inline mode (`maketitle: false`).
- `extra.typ` and `template/extra.typ` (byte-identical):
  - **S12 / F6**: Removed `tablex` import and commented-out `mitex` lines; kept `great-theorems:0.1.2`, `rich-counters:0.2.2`, `cetz:0.5.2`, `tablem:0.3.0`, `treemap`, `eq`, and `mathcounter` (updated `inherited_levels: 0` for sequential numbering `"1"`).
  - Implemented shared-counter `theorem`, `lemma`, `proposition`, `corollary` (bold `"Theorem 1 (Title)."` label, italic body), `definition` (bold label, upright body), `remark` (italic label, upright body, no fill or radius), and `proof` (italic `"Proof."` / `"Proof of <ref>."` label, upright body, right-aligned `$qed$` `∎`), each with `1em` (`1B`) spacing above and below and no background fills.
- `example.typ`: Replaced `#tablex(...)` with a native `#table(...)` only.
- `tests/stress-paper.typ`: Added `table-note` to `@tab-summary`.
- `tests/options.typ` & `scripts/check.sh`: Added `table-style` and `bibliography-pagebreak` inputs and `options-plain-table`, `options-bib-inline`, and `options-inline-bib-break` variants (`scripts/check.sh` changed only in `OPTIONS_VARIANTS`).
- `tests/theorems.typ`: Added test covering all theorem-like blocks (`definition`, `lemma`, `proposition`, `theorem`, `proof`, `corollary`, `remark`), user `table.hline` deduplication, `#set table(stroke: 0.5pt)` plain-grid opt-out, `table-note`, and explicit `#bibliography("refs.bib", style: "ieee", title: "Works Cited")` override.

## Verification

All verify commands were executed with Typst 0.15.1 (`typst 0.15.1 (9dfd3a08)`) and ImageMagick 7.1.2-32:

- `bash scripts/check.sh`: passed (22 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --ci`: passed (22 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --png .build/png`: passed (44 passed, 0 failed; 22 PDFs + 58 rendered PNG pages at 144 ppi)
- `bash scripts/check.sh --diff main`: passed (25 passed, 0 failed) — `Unchanged: 0 | Changed: 5 | Added: 53 | Removed: 0`
  - Changed pages vs `main`: `example-1.png`, `example-2.png`, `example-brief-1.png`, `template-main-1.png`, `template-main-2.png` (only `example-2.png` changed relative to t2, due to native booktabs table + S12 theorem/proof styling; `example-1.png`, `example-brief-1.png`, `template-main-1.png`, `template-main-2.png` had identical AE vs t2).
- Verified `cmp -s extra.typ template/extra.typ` (byte-identical).
- Visually inspected renders confirming: top table captions and bottom figure captions with bold labels (`stress-paper-3.png`), 3-rule booktabs with zero vertical rules and `table-note` below (`stress-paper-3.png`, `theorems-2.png`), no doubled rules with user `table.hline` (`theorems-2.png`), plain-grid opt-out via both `#set table(stroke: 0.5pt)` (`theorems-2.png`) and `layout.table-style: "plain"` (`options-plain-table-2.png`), Chicago author-date `"References"` with 0.6B inter-entry spacing (`stress-paper-4.png`, `options-bib-inline-2.png`), explicit `ieee` / `"Works Cited"` override (`theorems-2.png`), and S12 theorem/proof environments without fills (`example-2.png`, `theorems-1.png`).

## Screenshots

Before/after renders captured under `.build/screens/ssrn-t3-floats/` (before from `--diff main` reference render, after from working tree):
- Before (`main`):
  - `.build/screens/ssrn-t3-floats/before/example-2.png`
- After (`optimize/2026-11`):
  - `.build/screens/ssrn-t3-floats/after/example-2.png` (theorem, proof, and native booktabs table)
  - `.build/screens/ssrn-t3-floats/after/stress-paper-3.png` (booktabs table with `table-note` and figure)
  - `.build/screens/ssrn-t3-floats/after/stress-paper-4.png` (Chicago author-date references)
  - `.build/screens/ssrn-t3-floats/after/theorems-1.png` (all S12 theorem-like environments and proof)
  - `.build/screens/ssrn-t3-floats/after/theorems-2.png` (user `table.hline` dedup, `set table(stroke:)` plain opt-out, explicit `ieee` bibliography override)
  - `.build/screens/ssrn-t3-floats/after/options-plain-table-2.png` (`layout.table-style: "plain"`)
  - `.build/screens/ssrn-t3-floats/after/options-bib-inline-2.png` (`layout.bibliography-pagebreak: false`)

## Regressions fixed / pre-existing issues

- Resolved F5 (unstyled tables/figures), F6 (`remark` lime fill, zero theorem/proof spacing, deprecated `tablex` import), and the bibliography spacing/style portion of F9.
- Scoped `paper_template.typ` figure spacing/caption rules by `kind` so `great-theorems` internal figures are never centered or mis-spaced.
- Added minimum spacing `#h(0.5em)#h(1fr) $qed$` in `proof` after visual inspection of `theorems-1.png` showed a tight QED symbol when proof text ended near the right margin.
- Intentionally deferred per plan: placing references before `#show: appendix` (S8), appendix numbering (S9), line numbers and running head (S10) — all in t4.

## Decisions needed

- None

## Commit hash

`03533684f65e3c63d3ab8a91111932989a149681`
