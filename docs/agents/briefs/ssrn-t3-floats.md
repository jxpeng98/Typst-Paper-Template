# Handoff brief: ssrn-t3-floats

Task: ssrn-t3-floats
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S7, §S8 and §S12. Leave out one rule in §S8: placing references before the appendix belongs to t4. The aim is classic figures, booktabs tables with `table-note`, styled references, and restrained theorem blocks without tablex. This resolves F5, F6 and the bibliography part of F9.

## Scope

- Allowed paths:
  - paper_template.typ
  - extra.typ and template/extra.typ (the two must stay byte-identical)
  - example.typ (only to replace its tablex table with a native table)
  - tests/**
  - scripts/check.sh (only to add document variants)
  - docs/agents/records/**
- Forbidden paths:
  - template/main.typ, example-brief.typ
  - README.md, CHANGELOG.md, typst.toml
  - screenshots/**, thumbnail.png, *.pdf, bib.bib
  - .github/**
  - update.py, release.sh, publishUpdate.sh, localUpdate.*
  - docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D9, especially D6 (no tablex, no package upgrades) and D7 (export `table-note`).
- New in this task:
  - `table-note`
  - `layout.table-style`, or an equivalent documented one-line opt-out
  - `layout.bibliography-pagebreak`
  - proposition, corollary and definition blocks
- The bibliography defaults are set rules, so explicit `bibliography(style:, title:)` arguments win.

## Constraints

- Build on t1 and t2 and leave their output unchanged.
- great-theorems 0.1.2 and rich-counters 0.2.2 are in the local package cache; read their sources there for the API.
- Booktabs rules must not double up when a user adds their own `table.hline`.
- Set rules inside `if {}` blocks and helpers are scoped to that block.
- Inspect your renders yourself. Save before/after PNGs of a table page, a figure page, the references and a theorem page to `.build/screens/ssrn-t3-floats/`.
- No commented-out code.

## Acceptance criteria

PLAN.md A1–A6, plus:
- Table captions sit on top and figure captions below, with bold labels.
- Floats are spaced as specified, and tables have three rules and no vertical rules.
- `table-note` renders below its table, and the plain-grid opt-out works.
- References use chicago-author-date by default, with spacing between entries; an explicit style still wins.
- Theorem blocks follow §S12, with no fills and with spacing around them.
- example.typ compiles without tablex.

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

- Decide routine matters within scope.
- For a scope, product or permission question, stop that item, continue the rest and list the question in the record.
- Stop at the iteration limit and record the remaining work.

## User approvals
