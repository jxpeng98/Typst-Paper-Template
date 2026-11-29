# Handoff brief: ssrn-t4-manuscript

Task: ssrn-t4-manuscript
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md:
- §S9, the appendix
- the last rule of §S8: references go before the appendix when `meta.bibliography` is set
- from §S10, line numbers and the running head

This resolves the remaining items of F10.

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

- PLAN.md D1–D9.
- Public export: `appendix`, used as `#show: appendix` or `appendix.with(pagebreak: false)`.
- New options: `layout.line-numbers` and `meta.short-title`.
- A document has only one bibliography. When the appendix places it first, the end-of-document copy must not render.

## Constraints

- Build on t1–t3 and leave their output unchanged when the new options are off.
- Line numbers and the running head never appear on the cover, or on page 1 in inline mode.
- Appendix numbering:
  - figures and tables restart in each appendix section ("Table A1")
  - equations render "(A1)"
  - `@label` on an appendix section renders "Appendix A"
- State used to place the bibliography must converge without layout warnings.
- Set rules inside `if {}` blocks and helpers are scoped to that block.
- Inspect your renders yourself, and save before/after PNGs to `.build/screens/ssrn-t4-manuscript/`:
  - an appendix page
  - a line-numbered page
  - a page with the running head
  - the reference page placed before the appendix
- No commented-out code.

## Acceptance criteria

PLAN.md A1–A6, plus:
- tests/stress-paper.typ gains an appendix with a section, a table, an equation and cross-references, and renders correctly.
- tests/options.typ gains `line-numbers` and `short-title` inputs, and each variant renders correctly.
- With all new options off, `--diff` against the t3 commit (`HEAD` before your change) shows no change.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record at the relay Record path, in the RECORD.md format, with screenshot paths.
- One commit on `optimize/2026-11` with the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question, stop that item, continue the rest and list the question in the record. Stop at the iteration limit and record the remaining work.

## User approvals
