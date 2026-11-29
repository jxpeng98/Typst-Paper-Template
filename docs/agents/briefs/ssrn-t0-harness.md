# Handoff brief: ssrn-t0-harness

Task: ssrn-t0-harness
Strategy: single
max_iterations: 3

## Goal

Build the verification harness in docs/agents/PLAN.md §S14. Every later task uses it to compile, render and diff the whole package against `main`. The rendered output of existing documents must not change.

## Scope

- Allowed paths:
  - scripts/**
  - tests/**
  - .gitignore
  - typst.toml (only its `exclude` list)
  - .github/workflows/release.yml
  - docs/agents/records/**
- Forbidden paths:
  - paper_template.typ, extra.typ, template/**, example*.typ
  - README.md, CHANGELOG.md
  - screenshots/**, thumbnail.png, *.pdf
  - bib.bib
  - update.py, release.sh, publishUpdate.sh, localUpdate.*
  - docs/agents/PLAN.md, docs/agents/briefs/**, .agents/**

## Fixed decisions

PLAN.md D1–D9, and §S14 as written.

Tests use only the current 0.10.1 API; later tasks extend them. Create:
- tests/stress-paper.typ
- tests/legacy-flat.typ
- tests/options.typ, with `sys.inputs` for maketitle, fontsize and preset only
- a fictional tests/refs.bib

## Constraints

**General**
- Use Typst 0.15.1. There is no network, so use only packages already in the local cache.
- Typst warns about every unknown font family, even when the family sits inside a fallback list.

**check.sh**
- It runs from the repository root, on macOS bash 3.2 and on ubuntu-latest.
- It writes only under `.build/`.
- It reads the package name and version from typst.toml.
- It compiles the starter, whose import is `@preview/ssrn-scribe:0.10.1`, through the local package path recipe in §S14.

**Code hygiene**
- Keep the diff small: no commented-out code, and comments only where something is non-obvious.

## Acceptance criteria

- PLAN.md A1, A5 and A6.
- `bash scripts/check.sh --diff main` reports zero changed pages for documents that exist on `main`. The new test documents are reported as added.
- The record shows that `--diff` catches a real rendering difference. Demonstrate this with a temporary one-line edit to a test document, then undo the edit by hand.
- The record also shows that `--ci` tolerates only unknown-font warnings.
- The CI validate step runs `bash scripts/check.sh --ci` after the version check.

## Verify commands

- bash scripts/check.sh
- bash scripts/check.sh --ci
- bash scripts/check.sh --png .build/png
- bash scripts/check.sh --diff main

## Deliverables

- The record, at the Record path the relay gives, in the RECORD.md format.
- One commit on the current branch `optimize/2026-11`, carrying the relay trailers.
- Do not switch branches, push or tag.

## Decisions needed

Decide routine matters within scope. For a scope, product or permission question:
- stop that item
- continue with the rest
- list the question in the record

Stop at the iteration limit and record the remaining work.

## User approvals
