# Project plan: ssrn-scribe 0.11.0

## Goal

Make ssrn-scribe produce a polished, classic working paper by default (title page, body, floats, references), fix the defects found in the 2026-11-29 audit, and add the manuscript options SSRN authors need, while every 0.10.x document keeps compiling.

Work happens on the local branch `optimize/2026-11` (base `main` @ 2b96378). Typst 0.15.1 is the reference compiler. Agents never push, tag or publish.

## Audit findings

| ID | Finding | Where (base commit) |
| --- | --- | --- |
| F1 | Cover abstract block is left-aligned: `set align(center)` inside an `if {}` block is scoped to that block, and `render-frontmatter` returns a fixed-width `box` | paper_template.typ:357-361, 181 |
| F2 | Body paragraphs are indistinguishable: first-line indent 0, paragraph spacing 0.55em ≈ leading 0.62em | paper_template.typ:75-76, 327 |
| F3 | The cover page is numbered 1 and the body starts on page 2 | paper_template.typ:526 |
| F4 | Math is set in New Computer Modern Math beside a Times body | no math font rule |
| F5 | Figures and tables are unstyled: full cell grid, table captions below, no space around floats | no figure/table rules |
| F6 | extra.typ: `remark` uses `fill: lime`; theorem/proof blocks touch the surrounding text; tablex (deprecated) is imported | extra.typ, template/extra.typ |
| F7 | The cover crowds into the top half; gaps between title, authors, date and abstract are tight | render-title-block |
| F8 | Heading sizes are hard-coded to 14/12/11pt and ignore `fontsize` (H3 is smaller than a 12pt body); numbering "1." has a trailing dot | paper_template.typ:553-587 |
| F9 | About 100 characters per line at 11pt; full-width footnote separator; no space between bibliography entries; equation references read "Equation 1" | — |
| F10 | Missing: line-spacing modes, line numbers, appendix numbering, running head, draft note, paper size | — |
| F11 | Duplicated rules (equation numbering twice, footnote separator twice, `set par` twice), a no-op `columns(1, doc)`, 31 positional arguments threaded into `resolve-paper-config`; the starter uses the legacy alias `density: "balanced"` | paper_template.typ:516/554, 533/546, 589/598, 596 |
| F12 | Hard-coded 11pt for the "Abstract" label and the "This Version" line | paper_template.typ:193, 409 |

## Decisions

- D1 Visual direction: classic monochrome Times. Refine typography only. No colour accents.
- D2 Default body size B = 12pt (was 11pt). `fontsize` and `theme.body-size` still override it.
- D3 The body font stays ("Times New Roman", "Libertinus Serif"). The math font is ("STIX Two Math", "New Computer Modern Math"), overridable with the new `theme.math-font`. Do not add font families that are missing on this Mac, because Typst warns about every unknown family.
- D4 Paragraphs have a 1.5em first-line indent, with no indent after headings and blocks, and no extra space between paragraphs.
- D5 The API stays non-breaking. Every 0.10.x flat argument and grouped key keeps working, and explicit user values beat new defaults. The release is version 0.11.0.
- D6 No new package dependencies. Remove tablex. Keep great-theorems 0.1.2, rich-counters 0.2.2, cetz 0.5.2 and tablem 0.3.0. There is no network, so do not upgrade packages.
- D7 The public names exported from paper_template.typ are `paper`, `appendix` and `table-note`.
- D8 `update.py` may be run but not edited. Do not touch `release.sh`, `publishUpdate.sh`, `localUpdate.*` or the gitignored repo-root `bib.bib`.
- D9 All sample content stays fictional.

## Design specification

B is the body size. Sizes are multiples of B so they scale with `fontsize`. The rhythm presets (`compact`, `default`, `relaxed`) scale the vertical gaps; the values below are for `default`.

### S1 Body text

- Paper defaults to A4 with 2.54cm margins, both unchanged. The new `layout.paper` accepts any Typst paper name and defaults to "a4".
- The new `layout.line-spacing` takes "single" (default), "onehalf" or "double". These target a baseline-to-baseline distance of about 1.3B, 1.5B and 2.0B. The legacy `body-line-leading` still wins when given. Footnotes, captions, tables, the abstract and the references stay single-spaced in every mode.
- Paragraphs follow D4: paragraph spacing equals the leading, text is justified, and hyphenation is on (lang "en").
- Lines run about 85–92 characters at the default settings.

### S2 Headings

- Numbering is "1", "1.1", "1.1.1" with no trailing dot. The gap between number and title is about 0.6em.
- Sizes:
  - H1: 1.2B bold
  - H2: 1.05B bold
  - H3: 1B italic
- Space above/below each level:
  - H1: about 2.0B / 0.9B
  - H2: about 1.6B / 0.7B
  - H3: about 1.3B / 0.6B
- All headings are sticky. The heading font follows `theme.heading-font`, which defaults to the body font.
- The bibliography heading is unnumbered and styled like H1.

### S3 Mathematics

- The math font follows D3.
- Display equations are numbered "(1)" at the right.
- References to equations render "(1)" with no "Equation" supplement and remain links.
- Display equations get about 0.8B of space above and below.

### S4 Title page (`maketitle: true`)

**Page and position**
- The title page is unnumbered. Body numbering starts at 1 on the next page, bottom centre, at 0.9B.
- The title begins about one fifth of the way down the text area. If the page overflows, this top padding collapses first.
- Vertical gaps:
  - title to subtitle: 0.6B
  - to the authors: 2B
  - to the date: 1.6B
  - to the abstract: 2.4B

**Title and authors**
- The title is 1.6B bold and centred, with balanced line breaks within about 85% of the text width. The subtitle is 1.15B regular.
- Authors keep the existing 1–3 column logic:
  - name: 1.05B bold
  - department and affiliation: 0.95B italic
  - email: 0.9B muted link
  - row gap 1.2B, gutter 2B

**Date and draft note**
- The date line reads "This version: <date>" at 0.95B, muted.
- The optional new `meta.draft-note` (content) sits on the next line at 0.9B italic.

**Abstract**
- A truly centred block (fixes F1) with width `cover-text-width`, default 86%.
- The "Abstract" label is centred, bold, 1B.
- The text is 0.95B, single-spaced, justified, with no indent.
- "Keywords:" and "JEL Classification:" follow in the same block, with italic labels.

**Footnotes**
- Cover footnotes (acknowledgments on the title, author notes) use symbols (*, †, ‡ …). Body footnotes restart at 1.

### S5 Inline title (`maketitle: false`)

- The title block sits on page 1, which is numbered 1. It contains:
  - the title, 1.45B bold, centred
  - the author grid
  - the date and draft note
  - the S4 abstract block, with tighter gaps
- The body follows directly. Footnotes behave as in S4.

### S6 Footnotes

- The separator is a 0.5pt rule, about 30% of the text width, in the rule colour.
- Entries are 0.83B, single-spaced, with about 0.5em between entries.

### S7 Figures and tables

**Figures and captions**
- Figures get about 1.5B of space above and below, with the content centred.
- Captions are 0.92B. The supplement and number are bold ("Table 1:", "Figure 1:") and the caption text is regular.
- Table captions go on top; figure captions go below.

**Default table style (booktabs)**
- No vertical rules.
- 0.8pt rules at the top and bottom, and a 0.5pt rule under the header row.
- Cell inset about (x: 0.6em, y: 0.4em); table text 0.92B.
- Users can restore a plain grid with one documented setting: a `set table(...)` rule or `layout.table-style: "plain"`.

**Table notes**
- The new `table-note(body)` puts note text below a table inside its figure, at 0.85B, left-aligned and single-spaced.

### S8 Bibliography

**Defaults**
- Set rules supply style "chicago-author-date" and title "References", so explicit arguments still win.
- They apply both to `meta.bibliography` and to a manual `#bibliography(...)` in the body.

**Entries**
- Single-spaced, 0.95B, with about 0.6B between entries. Hanging indent comes from the style.

**Placement**
- `meta.bibliography` starts on a new page in cover mode and continues on the same page in inline mode.
- The new `layout.bibliography-pagebreak` (auto | true | false) overrides this.
- If the body calls `#show: appendix` while `meta.bibliography` is set, the references are placed once, before the appendix. Otherwise they go at the end.

### S9 Appendix

`#show: appendix` starts a new page by default; `appendix.with(pagebreak: false)` keeps it on the current page. It then:
- resets the heading counter and numbers headings "A", "A.1"
- sets the heading supplement to "Appendix", so `@sec` renders "Appendix A"
- numbers figures and tables "A1", "A2", resetting in each appendix section ("Table A1")
- numbers equations "(A1)"

### S10 Manuscript options

- `layout.line-numbers: true` numbers lines on body pages only, never the cover. Numbers go in the left margin at 0.75B, muted, and run continuously.
- `meta.short-title` (content) adds a running head on body pages, centred, 0.85B, italic and muted. It never appears on the cover, or on page 1 in inline mode. Page numbers stay at the bottom centre.
- PDF metadata:
  - title and authors, as plain text
  - keywords, when `meta.keywords` is a string or plain-text content
  - rich content must never cause an error

### S11 Code quality

- Remove the F11 duplicates and `columns(1, doc)`. Derive heading, label and date sizes from B (fixes F8 and F12).
- Simplify the plumbing of `resolve-paper-config`, for example by passing the legacy flat arguments as one dictionary. Existing arguments must behave exactly as before.
- Comment only non-obvious Typst scoping rules. Leave no commented-out code.

### S12 extra.typ

The root and template copies stay identical.
- Remove the tablex import and keep the other imports.
- Theorem-like blocks share one counter:
  - theorem, lemma, proposition, corollary: bold label "Theorem 1 (Title).", italic body
  - definition, remark: upright body; the remark label is italic, with no fill or radius
  - proof: "Proof." italic label, upright body, ∎ right-aligned at the end
- Every block gets about 1B of space above and below. No block has a background fill.
- Keep `eq`, `treemap` and every existing name.

### S13 Starter, examples, documentation

**Starter (template/main.typ)**
- Imports `paper, appendix, table-note` from `@preview/ssrn-scribe:<version>`.
- Uses `preset: "default"` instead of `density`, and drops the redundant theme lines.
- Shows, in a few lines each:
  - a citation and a footnote
  - a numbered equation with a reference
  - a table with `table-note`
  - `meta.bibliography` using a new `template/refs.bib` with two fictional entries
  - a one-section appendix

**Examples**
- example.typ: a native table (no tablex) with a note and a reference; a theorem, proposition and proof; citations from `template/refs.bib`; the default body size.
- example-brief.typ: an inline title with default settings.

**Documentation**
- README:
  - new defaults and options
  - recipes: double spacing for submission, line numbers, appendix, running head, draft note, US Letter, plain tables, references before the appendix
  - troubleshooting for missing-font warnings
  - local development with `scripts/check.sh`
- CHANGELOG: an `## [0.11.0] - <date>` entry.

**Assets and version**
- Regenerate screenshots/paper-title.png, paper-body.png and paper-brief.png (1191×1684, 144 ppi), thumbnail.png at its current size, and the tracked example.pdf and example-brief.pdf.
- Run `python3 update.py 0.11.0`, then add `compiler = "0.15.0"` to `[package]` in typst.toml.

### S14 Verification harness

`scripts/check.sh` is a bash script that needs only typst, plus ImageMagick `magick` for `--diff`.

**Compile mode (default)**
- Compiles every document to `.build/pdf/`:
  - the examples
  - `tests/*.typ`, including their listed `--input` variants
  - the template starter
- The starter compiles against the working tree: copy the entrypoint, typst.toml and template/ to `.build/pkg/preview/ssrn-scribe/<version>/`, then pass `--package-path .build/pkg`.
- Fails on any error. Also fails on any warning, unless `--ci` is given; `--ci` tolerates only `unknown font family` warnings.

**Options**
- `--png DIR` also renders every page to `DIR/<doc>-<page>.png` at 144 ppi.
- `--diff REF`:
  - renders REF (exported with `git archive` into `.build/ref/`) and the working tree
  - compares the pages with `magick compare -metric AE`
  - writes diff images to `.build/diff/`
  - prints changed, added and removed pages
  - never touches tracked files

**Repository changes**
- Add `.build/` to .gitignore, and `/tests/` and `/scripts/` to the typst.toml `exclude`.

**Tests (tracked bib files only; the repo-root `bib.bib` is gitignored)**
- `tests/stress-paper.typ`:
  - a two-line title, a subtitle, and three authors with a note and an email
  - a long abstract, keywords, JEL and acknowledgments
  - body footnotes, an equation with a reference, and a table and a figure with references
  - a list, a quote, and H1–H3 headings
  - a bibliography; the appendix is added later
- `tests/legacy-flat.typ`: the 0.10 flat API.
- `tests/options.typ`: driven by `sys.inputs`; check.sh compiles several variants.

**CI**
- In `.github/workflows/release.yml`, the "Validate version and examples" step keeps the version check and replaces the individual compile lines with `bash scripts/check.sh --ci`.

## Tasks

| ID | Owner | Strategy | Status |
| --- | --- | --- | --- |
| ssrn-t0-harness | antigravity | single | queued |
| ssrn-t1-typography | antigravity | single | queued |
| ssrn-t2-titlepage | antigravity | single | queued |
| ssrn-t3-floats | antigravity | single | queued |
| ssrn-t4-manuscript | antigravity | single | queued |
| ssrn-t5-release-docs | antigravity | single | queued |

Spec coverage:

| Task | Spec |
| --- | --- |
| t0 | S14 |
| t1 | S1–S3, S6, S11 (title-block sizes from F12 are left to t2) |
| t2 | S4, S5, F12, the PDF metadata from S10 |
| t3 | S7, S8 (except placing references before the appendix), S12 |
| t4 | S9, the S8 rule for references before the appendix, line numbers and running head from S10 |
| t5 | S13 |

Tasks run in order. Each one starts from the previous task's commit.

## Acceptance criteria

- A1 `bash scripts/check.sh` passes with zero warnings, and `bash scripts/check.sh --ci` passes.
- A2 `bash scripts/check.sh --diff main` changes only the pages the task intends to change. The record lists them, with before/after PNGs under `.build/screens/<task>/`.
- A3 Every 0.10.x document still compiles: `tests/legacy-flat.typ`, and the examples as they are on `main`. Explicit user values still win over new defaults.
- A4 Every spec item of the task is met and visible in the screenshots. F1–F12 are resolved by the end of t5.
- A5 Diff hygiene:
  - only allowed paths change
  - no duplicated rules, dead code or commented-out code
  - no new dependencies
- A6 Each task makes one commit on `optimize/2026-11`, with the trailers `Agent: antigravity` and `Task: <id>`.

## Handoff log

Record the task, run ID, record path and accept or reject decision.
When accepting, add `- Accepted commit: <full git commit hash>` on its own line.

- 2026-11-29 planned: ssrn-t0-harness → ssrn-t1-typography → ssrn-t2-titlepage → ssrn-t3-floats → ssrn-t4-manuscript → ssrn-t5-release-docs, queued for Antigravity (single, each task `--after` the previous one, base a fresh branch commit). Records: docs/agents/records/<task>-antigravity.md. Accept gate pending.
