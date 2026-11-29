## Summary
Status: passed
Passed: 58
Failed: 0
Decisions needed:
- None
Commit: fa5de53ff7f6a5c5188f05d82013044ef74524e6

## Changes

- `scripts/check.sh`: Added portable verification harness compatible with macOS `/bin/bash` (3.2.57) and `ubuntu-latest`, writing only under `.build/`. Reads `[package]` `name`, `version`, and `entrypoint` from `typst.toml`, stages the local package under `.build/pkg/preview/<name>/<version>/` to compile `template/main.typ` with `--package-path .build/pkg`, compiles examples (`example.typ`, `example-brief.typ`) and `tests/*.typ` (including `tests/options.typ` `--input` variants), enforces zero warnings by default and tolerates only `warning: unknown font family:` under `--ci`, supports `--png DIR` at 144 ppi, and supports `--diff REF` via `git archive` + ImageMagick `compare -metric AE` (with dimension checks via `identify`) writing diff images to `.build/diff/`.
- `tests/refs.bib`: Added four fictional BibTeX entries (`alvarez2024`, `okafor2025`, `chen2023`, `brennan2022`).
- `tests/stress-paper.typ`: Added 0.10.1-API stress fixture with a two-line title, subtitle, three authors (with note and emails), long abstract, keywords, JEL codes, acknowledgments, body footnotes, numbered equation with reference, native table and schematic figure with references, list, block quote, H1–H3 headings, and bibliography.
- `tests/legacy-flat.typ`: Added 0.10.x flat-API compatibility fixture exercising flat arguments (`font`, `fontsize`, `title`, `subtitle`, `maketitle`, `authors`, `date`, `abstract`, `keywords`, `JEL`, `acknowledgments`, `bibliography`, `author-columns`, `cover-text-width`, `body-line-leading`, `body-paragraph-spacing`).
- `tests/options.typ`: Added `sys.inputs`-driven fixture reading only `maketitle`, `fontsize`, and `preset`, compiled across six variants (`options`, `options-inline`, `options-compact`, `options-relaxed`, `options-10pt`, `options-12pt`).
- `.gitignore`: Added `.build/`.
- `typst.toml`: Added `"/tests/"` and `"/scripts/"` to `[package].exclude` only.
- `.github/workflows/release.yml`: Replaced individual `typst compile` lines in "Validate version and examples" with `bash scripts/check.sh --ci` while retaining the `typst.toml` version check.

## Verification

All verify commands were executed with Typst 0.15.1 (`typst 0.15.1 (9dfd3a08)`) and ImageMagick 7.1.2-32, with no network access:

- `bash scripts/check.sh`: passed (11 passed, 0 failed, 0 warnings)
- `/bin/bash scripts/check.sh` (macOS bash 3.2.57): passed (11 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --ci`: passed (11 passed, 0 failed, 0 warnings)
- `bash scripts/check.sh --png .build/png`: passed (22 passed, 0 failed; 11 PDFs + 11 PNG sets / 29 pages at 144 ppi)
- `bash scripts/check.sh --diff main` (also verified under `/bin/bash` 3.2.57): passed (14 passed, 0 failed) — `Unchanged: 5 | Changed: 0 | Added: 24 | Removed: 0`. All 5 pages existing on `main` (`example-1.png`, `example-2.png`, `example-brief-1.png`, `template-main-1.png`, `template-main-2.png`) reported zero pixel differences; all 24 pages from the new test documents were reported as added.

### Demonstration: `--diff` catches a real rendering difference

1. Created a temporary unreferenced baseline commit object (`496972b71f63852646acc1e51b74cbe73596492f`) from the staged harness tree without modifying any branch.
2. Made a temporary one-line edit to `tests/legacy-flat.typ` changing `date: "October 2026",` to `date: "December 2026",`.
3. Ran `bash scripts/check.sh --diff 496972b71f63852646acc1e51b74cbe73596492f`:
   - Reported `Unchanged: 28 | Changed: 1 | Added: 0 | Removed: 0`.
   - Listed `legacy-flat-1.png (AE=632.718)` under changed pages and wrote `.build/diff/legacy-flat-1.png` (55,143 bytes).
4. Undid the temporary one-line edit in `tests/legacy-flat.typ` by hand and confirmed clean `git diff`.

### Demonstration: `--ci` tolerates only unknown-font warnings

1. Temporarily added `"NonExistentTestFont"` to `font:` in `tests/legacy-flat.typ`:
   - `bash scripts/check.sh` failed (exit code 1; 10 passed, 1 failed) with `FAIL [legacy-flat (pdf)]: warnings are not allowed without --ci` and `warning: unknown font family: nonexistenttestfont`.
   - `bash scripts/check.sh --ci` passed (exit code 0; 11 passed, 0 failed) with `PASS [legacy-flat (pdf)] (ci: ignored 1 unknown-font warning(s))`.
2. Temporarily added a non-converging state update (`#let _ci-probe = state("ci-probe", 0)` / `#context { _ci-probe.update(_ci-probe.final() + 1) }`) to `tests/legacy-flat.typ` alongside the unknown font:
   - `bash scripts/check.sh --ci` failed (exit code 1; 10 passed, 1 failed) with `FAIL [legacy-flat (pdf)]: disallowed warning or diagnostic`, showing `warning: document did not converge within five attempts` and `warning: value of state("ci-probe") did not converge`.
3. Undid both temporary edits in `tests/legacy-flat.typ` by hand and re-ran all four verify commands cleanly.

## Screenshots

Rendered 144 ppi baseline PNGs under `.build/png/` (29 pages total, gitignored):
- `.build/png/example-1.png`, `.build/png/example-2.png`
- `.build/png/example-brief-1.png`
- `.build/png/template-main-1.png`, `.build/png/template-main-2.png`
- `.build/png/stress-paper-1.png` through `.build/png/stress-paper-4.png`
- `.build/png/legacy-flat-1.png` through `.build/png/legacy-flat-3.png`
- `.build/png/options-1.png` through `.build/png/options-3.png`
- `.build/png/options-inline-1.png`, `.build/png/options-inline-2.png`
- `.build/png/options-compact-1.png` through `.build/png/options-compact-3.png`
- `.build/png/options-relaxed-1.png` through `.build/png/options-relaxed-3.png`
- `.build/png/options-10pt-1.png` through `.build/png/options-10pt-3.png`
- `.build/png/options-12pt-1.png` through `.build/png/options-12pt-3.png`

## Regressions fixed / pre-existing issues

- No regressions introduced; all 5 pages of documents present on `main` render identically (`Changed: 0`).
- Pre-existing visual defects documented in `docs/agents/PLAN.md` (F1–F12) are intentionally preserved in `t0` and are visibly exposed by `tests/stress-paper.typ` for subsequent tasks `t1`–`t5`.

## Decisions needed

- None

## Commit hash

`fa5de53ff7f6a5c5188f05d82013044ef74524e6`
