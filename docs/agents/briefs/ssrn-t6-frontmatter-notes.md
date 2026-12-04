# Handoff brief: ssrn-t6-frontmatter-notes

Task: ssrn-t6-frontmatter-notes
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S15 (findings F13–F14): a visible break between the abstract and the keyword lines, JEL at the normal line pitch, and table notes that take the table's width and sit close to it, with tests, documentation and regenerated previews.

## Scope

**Allowed paths**
- paper_template.typ
- tests/**
- README.md, CHANGELOG.md
- screenshots/paper-title.png, screenshots/paper-body.png, screenshots/paper-brief.png, thumbnail.png
- example.pdf, example-brief.pdf
- docs/agents/records/**

**Forbidden paths**
- example*.typ, extra.typ, extra.pdf, template/**, bib.bib
- typst.toml, scripts/**, .github/**
- update.py, release.sh, publishUpdate.sh, localUpdate.*
- docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D11. The public API does not change.
- Work on the tip of `optimize/2026-11`. aff4b4f is the render baseline for every comparison. The version stays 0.11.0.

## Constraints

**Cause of F13**
- `render-frontmatter` puts `v(section-gap, weak: true)` before the keywords and `v(0.5 * section-gap, weak: true)` before JEL.
- A weak `v` replaces the adjacent paragraph spacing even when it is smaller.
- The fix must give the §S15 pitches in all three presets.

**Table notes (suggested approach, not binding)**
- In the `figure.where(kind: table)` show rule, measure the table or tables in the figure body. Lay the body out in a centred block of that width, so notes inherit the table's width and left edge.
- Make the table's own spacing below yield to the note's `above: 0.5em`.
- Fall back to today's behaviour when no table is found.
- The result must converge without layout warnings.

**Visual review**
- Inspect your renders yourself.
- Save before/after PNGs to `.build/screens/ssrn-t6-frontmatter-notes/`:
  - example p1–p2 and example-brief p1
  - the stress-paper and theorems pages with notes
  - the starter page with its note
  - compact and relaxed front matter
- No commented-out code.

## Acceptance criteria

PLAN.md A1–A7, plus:
- The front-matter pitches match §S15 in all three presets. Record the values.
- Each note's left edge is within 0.5pt of its table's left edge, and its lines stay within the table width.
- The gap from the bottom rule to the note is ≈0.5em, ±1pt.
- Full-width tables and table figures without notes render unchanged.
- The new assertions pass, and so do `bash tests/check-diff.sh` and `bash tests/check-booktabs.sh`.
- The screenshots, thumbnail and PDFs match fresh renders.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff aff4b4f
- bash tests/check-diff.sh
- bash tests/check-booktabs.sh

## Deliverables

- The record at the relay Record path, in the RECORD.md format, with the measured values and screenshot paths.
- One commit on `optimize/2026-11` with the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question:
- stop that item
- continue the rest
- list the question in the record

Stop at the iteration limit and record the remaining work.

## User approvals
