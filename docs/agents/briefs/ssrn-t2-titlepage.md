# Handoff brief: ssrn-t2-titlepage

Task: ssrn-t2-titlepage
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S4 and §S5, F12 and the PDF metadata from §S10, so that the cover page and the inline title read as a balanced, classic SSRN front page. This resolves F1, F3, F7 and F12.

## Scope

- Allowed paths:
  - paper_template.typ
  - tests/**
  - scripts/check.sh, only to add document variants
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
- New option in this task: `meta.draft-note`.
- The cover stays unnumbered, and body numbering starts at 1.
- Author-column logic and all existing cover and inline sizing arguments keep working as overrides.

## Constraints

- Build on the t1 body typography and do not change it.
- Test the cover with:
  - a long two-line title
  - three authors with notes and emails
  - a 160-word abstract with keywords, JEL and acknowledgments
- If the cover overflows, the top padding collapses before anything moves to a second page.
- Set rules inside `if {}` blocks and helpers are scoped to that block.
- Inspect your renders yourself. Save before/after PNGs of the cover, the inline first page and body page 1 to `.build/screens/ssrn-t2-titlepage/`.
- Leave no commented-out code.

## Acceptance criteria

PLAN.md A1–A6, plus:
- The abstract block is centred.
- The title starts about one fifth of the way down the page, and the gaps follow S4.
- The cover has no page number, and the first body page is numbered 1.
- Cover footnotes use symbols, and body footnotes restart at 1.
- The draft note renders when given and leaves no gap when absent.
- Inline mode follows S5.
- The PDF title, author and keywords are set, and rich-content keywords cause no error.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record, at the relay Record path in the RECORD.md format, with screenshot paths.
- One commit on `optimize/2026-11` with the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question, stop that item, continue the rest and list the question in the record. Stop at the iteration limit and record the remaining work.

## User approvals
