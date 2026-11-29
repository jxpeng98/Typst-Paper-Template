# Handoff brief: ssrn-t5-release-docs

Task: ssrn-t5-release-docs
Strategy: single
max_iterations: 3

## Goal

Implement docs/agents/PLAN.md §S13 to prepare 0.11.0: the starter, the examples, the README, the CHANGELOG, the screenshots, the thumbnail and the tracked PDFs. This brings all F1–F12 fixes to users.

## Scope

**Allowed paths**
- template/** (new template/refs.bib)
- example.typ, example-brief.typ
- README.md, CHANGELOG.md
- typst.toml (version via update.py, `compiler` field)
- paper_template.typ (only the header block written by update.py, and minimal fixes for defects found while writing the docs; list each fix in the record)
- extra.typ and template/extra.typ (only such fixes; keep them identical)
- screenshots/*.png, thumbnail.png, example.pdf, example-brief.pdf
- tests/**
- docs/agents/records/**

**Forbidden paths**
- extra.pdf, bib.bib
- .github/**
- release.sh, publishUpdate.sh, localUpdate.*
- update.py (edits only; running it is allowed)
- docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

- PLAN.md D1–D9.
- Run `python3 update.py 0.11.0`, then add `compiler = "0.15.0"` under `[package]`.
- The starter imports `paper, appendix, table-note`. It uses `preset: "default"` and stays short.
- The README keeps its existing structure and adds the §S13 recipes.

## Constraints

**Content**
- Keep all sample content fictional.
- Screenshots:
  - use the same documents and pages as now
  - match the pixel sizes in §S13
  - render them with typst PNG export

**Starter check**
- check.sh compiles the starter against the 0.11.0 working tree through the local package path.
- It must pass both before and after the version bump.

**Visual review**
- Inspect your renders yourself.
- Save before/after PNGs of every regenerated screenshot to `.build/screens/ssrn-t5-release-docs/`.

## Acceptance criteria

PLAN.md A1–A6, plus:
- The starter, both examples and the README code blocks use only the 0.11.0 API. The README has no `density`, and no tablex.
- Every option added in t1–t4 is documented, with a recipe.
- The CHANGELOG has a 0.11.0 entry.
- The version is 0.11.0 everywhere update.py touches, plus the `compiler` field.
- The screenshots, thumbnail and tracked PDFs are regenerated from the final code.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record at the relay Record path, in the RECORD.md format, with screenshot paths.
- One commit on `optimize/2026-11` with the relay trailers.
- Do not switch branches, push, tag or publish.

## Decisions needed

- Decide routine matters within scope.
- For a scope, product or permission question, stop that item, continue the rest, and list the question in the record.
- Stop at the iteration limit and record the remaining work.

## User approvals
