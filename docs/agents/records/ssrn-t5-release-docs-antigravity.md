## Summary
Status: passed
Passed: 133
Failed: 0
Decisions needed:
- None
Commit: 9d97e308e2f0984a2ffeafaa21f04c15b7360e77

## Changes

- `template/refs.bib`: Added two fictional BibTeX entries (`keller2024`, `morales2025`).
- `template/main.typ`: Updated starter to `#import "@preview/ssrn-scribe:0.11.0": paper, appendix, table-note`, switched from `density` to `preset: "default"`, dropped redundant `theme` lines, and demonstrated a citation + footnote, numbered equation with reference (`@eq-main`), booktabs table with `table-note` and reference (`@tab-results`), `meta.bibliography: bibliography("refs.bib")`, and a one-section appendix (`#show: appendix`).
- `example.typ`: Updated to the 0.11.0 API (default 12pt body size, `preset: "default"`, no redundant `theme`), added a native booktabs table with `table-note` and reference (`@tab-sim`), added a `proposition` alongside `theorem` and `proof`, and cited `template/refs.bib` via `meta.bibliography`.
- `example-brief.typ`: Updated to inline mode (`layout: (maketitle: false)`) with default 0.11.0 settings (dropped `density` and redundant `theme`).
- `README.md`: Preserved existing structure, removed all references to `density` and `tablex`, updated defaults and options tables for all t1–t4 options (`body-size: 12pt`, `theme.math-font`, `layout.paper`, `layout.line-spacing`, `layout.line-numbers`, `layout.table-style`, `layout.bibliography-pagebreak`, `meta.draft-note`, `meta.short-title`, `table-note`, `appendix`, PDF metadata), added all §S13 recipes (double spacing, line numbers, running head, draft note, US Letter, appendix & references before appendix, table notes & plain tables, math font override), added missing-font troubleshooting, and documented `scripts/check.sh` for local development.
- `CHANGELOG.md`: Added `## [0.11.0] - 2026-11-29` release notes covering all F1–F12 fixes and new features.
- `typst.toml` & `paper_template.typ`: Ran `python3 update.py 0.11.0` (updating `typst.toml`, `paper_template.typ` header block only, `template/main.typ`, and all 4 `@preview/ssrn-scribe:` references in `README.md`), restored the multi-symbol import in `template/main.typ` (note: `update.py` only regex-matches `: paper\n` and prepended a duplicate import line), and added `compiler = "0.15.0"` under `[package]` in `typst.toml`. No logic changes were needed in `paper_template.typ` or `extra.typ`.
- `screenshots/paper-title.png`, `screenshots/paper-body.png`, `screenshots/paper-brief.png`, `thumbnail.png`, `example.pdf`, `example-brief.pdf`: Regenerated all tracked assets from the final 0.11.0 code via Typst PDF/PNG export.

## Verification

All verify commands were executed with Typst 0.15.1 (`typst 0.15.1 (9dfd3a08)`) and ImageMagick 7.1.2-32:

- **Pre-version-bump check** (`0.10.1` with updated starter/examples/docs):
  - `bash scripts/check.sh`: passed (26 passed, 0 failed, 0 warnings)
- **Post-version-bump checks** (`0.11.0` after `python3 update.py 0.11.0` + `compiler = "0.15.0"`):
  - `bash scripts/check.sh`: passed (26 passed, 0 failed, 0 warnings; starter compiled via `.build/pkg/preview/ssrn-scribe/0.11.0/`)
  - `bash scripts/check.sh --ci`: passed (26 passed, 0 failed, 0 warnings)
  - `bash scripts/check.sh --png .build/png`: passed (52 passed, 0 failed; 26 PDFs + 72 rendered PNG pages at 144 ppi)
  - `bash scripts/check.sh --diff main`: passed (29 passed, 0 failed) — `Unchanged: 0 | Changed: 5 | Added: 67 | Removed: 0`
- **Asset dimensions verified via `magick identify`**:
  - `screenshots/paper-title.png`: `1191x1684` (144 ppi, `example.typ` page 1)
  - `screenshots/paper-body.png`: `1191x1684` (144 ppi, `example.typ` page 2)
  - `screenshots/paper-brief.png`: `1191x1684` (144 ppi, `example-brief.typ` page 1)
  - `thumbnail.png`: `1296x1833` (156.755 ppi, `example.typ` page 1 — matches prior dimensions)
- **API & version hygiene check**: Verified zero matches for `density`, `tablex`, or `0.10.1` across `README.md`, `template/main.typ`, `example.typ`, and `example-brief.typ`; verified `paper_template.typ` changed only in the header block written by `update.py`.
- **Visual inspection**: Inspected `screenshots/paper-title.png`, `screenshots/paper-body.png`, `screenshots/paper-brief.png`, `thumbnail.png`, and `template-main-1.png` through `template-main-4.png` — confirmed all F1–F12 improvements render cleanly.

## Screenshots

Before/after renders of every regenerated tracked screenshot and thumbnail saved under `.build/screens/ssrn-t5-release-docs/`:
- Before (`0.10.1` tracked assets):
  - `.build/screens/ssrn-t5-release-docs/before/paper-title.png`
  - `.build/screens/ssrn-t5-release-docs/before/paper-body.png`
  - `.build/screens/ssrn-t5-release-docs/before/paper-brief.png`
  - `.build/screens/ssrn-t5-release-docs/before/thumbnail.png`
- After (`0.11.0` regenerated assets):
  - `.build/screens/ssrn-t5-release-docs/after/paper-title.png`
  - `.build/screens/ssrn-t5-release-docs/after/paper-body.png`
  - `.build/screens/ssrn-t5-release-docs/after/paper-brief.png`
  - `.build/screens/ssrn-t5-release-docs/after/thumbnail.png`
- Tracked assets updated in repository:
  - `screenshots/paper-title.png`
  - `screenshots/paper-body.png`
  - `screenshots/paper-brief.png`
  - `thumbnail.png`
  - `example.pdf`
  - `example-brief.pdf`

## Regressions fixed / pre-existing issues

- All audit findings F1–F12 are resolved and reflected in the 0.11.0 starter, examples, README, CHANGELOG, screenshots, thumbnail, and tracked PDFs.
- Note on `update.py` (unmodified per D8): `update.py`'s `update_main()` regex matches only `#import "@preview/ssrn-scribe:...": paper\n`, so running `python3 update.py 0.11.0` prepended a duplicate `paper`-only import above the multi-symbol import in `template/main.typ`; this was cleaned up in `template/main.typ` immediately after running `update.py`.

## Decisions needed

- None

## Commit hash

`9d97e308e2f0984a2ffeafaa21f04c15b7360e77`
