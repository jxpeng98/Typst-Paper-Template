# Handoff brief: ssrn-t1-typography

Task: ssrn-t1-typography
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S1–§S3, §S6 and §S11. The target is the body of a classic 12pt Times working paper: indented paragraphs, scaled headings, STIX math, short footnote rule, and clean template code. This resolves F2–F4, F8, F11 and the footnote and line-length parts of F9.

## Scope

- Allowed paths:
  - paper_template.typ
  - tests/**
  - scripts/check.sh (only to add document variants)
  - docs/agents/records/**
- Forbidden paths:
  - extra.typ, template/**, example*.typ
  - README.md, CHANGELOG.md, typst.toml
  - screenshots/**, thumbnail.png, *.pdf, bib.bib
  - .github/**
  - update.py, release.sh, publishUpdate.sh, localUpdate.*
  - docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D9, especially D2 (12pt), D3 (fonts), D4 (paragraph indent) and D5 (non-breaking API).
- New options in this task:
  - `layout.line-spacing`
  - `layout.paper`
  - `theme.math-font`

## Constraints

**Scope boundaries**
- Leave the title block (t2), floats and bibliography (t3), and the appendix (t4) alone. Scale their sizes with B only where removing the hard-coded values requires it.
- F12 is t2's job.

**Typst behaviour**
- In Typst 0.15.1, `set` and `show` rules inside `if {}`, helper functions or `context` apply only to that block. Keep document-wide rules in `paper()` itself.
- Unknown font families trigger warnings.

**API compatibility**
- Every legacy flat argument and every grouped key keeps its behaviour.
- `body-line-leading`, `body-paragraph-spacing` and `body-first-line-indent` still override the new defaults.

**Visual check**
- Inspect your renders yourself.
- Save before/after PNGs of the key pages to `.build/screens/ssrn-t1-typography/`, taking "before" from the `--diff main` reference render.

**Code hygiene**
- No commented-out code.

## Acceptance criteria

PLAN.md A1–A6, plus:
- Body pages:
  - paragraphs are indented, with no gap between them
  - baseline distance is about 1.3B
  - lines run about 85–92 characters
- Headings render as "1 Introduction" and "1.1 …" at the S2 sizes.
- Math is set in STIX Two Math, and equation references read "(1)".
- Footnotes have a 30% rule and are set at 0.83B.
- tests/options.typ variants for `line-spacing` single, onehalf and double, and for `paper` us-letter, compile and look correct.
- tests/legacy-flat.typ still honours explicit flat values.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record, at the Record path the relay gives, in the RECORD.md format, listing the screenshot paths.
- One commit on the current branch `optimize/2026-11`, carrying the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question, stop that item, continue the rest and list the question in the record. Stop at the iteration limit and record the remaining work.

## User approvals
