# Project plan: ssrn-scribe 0.11.0

## Goal

Make ssrn-scribe produce a polished, classic working paper by default (title page, body, floats, references), fix the defects found in the 2026-11-29 audit, and add the manuscript options SSRN authors need, while every 0.10.x document keeps compiling.

Work happens on the local branch `optimize/2026-11` (base `main` @ 2b96378). Typst 0.15.1 is the reference compiler. Agents never push, tag or publish.

Round 2 (2026-12-02): a style review found two spacing defects. §S15 fixes the keyword and JEL spacing under the abstract and the placement of table notes (findings F13–F14, task ssrn-t6-frontmatter-notes), and the result folds into the unreleased 0.11.0.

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
| F13 | The keyword lines are not set off from the abstract. At B = 12pt the last abstract line → "Keywords:" baseline distance is 16.3pt against a 14.8pt abstract line pitch, and "Keywords:" → "JEL Classification:" is 11.5pt, tighter than the abstract's own lines. A weak `v` replaces the adjacent paragraph spacing even when it is smaller | `render-frontmatter` 275-285 (aff4b4f) |
| F14 | Table notes look detached. Under a centred table narrower than the text, the note starts at the text margin, and it sits about 17pt below the bottom rule (caption to table is about 5pt) because the table's block spacing overrides the note's `above: 0.5em` | `table-note` 552-562, table figure rules 787-792 (aff4b4f) |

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
- D10 Round 2 folds into the unreleased 0.11.0 (no tag exists). Do not change the version; amend the 0.11.0 CHANGELOG entry.
- D11 Round 2 changes no public API. `table-note(body)` keeps its signature, the exports stay `paper`, `appendix` and `table-note`, and no option or preset key is added. `frontmatter-gap` keeps its preset values but now adds to the line pitch instead of replacing the paragraph spacing.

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

### S15 Keywords, JEL and table notes (F13–F14, round 2)

**Keywords and JEL**
- `frontmatter-gap` becomes extra space on top of the normal line pitch. The baseline distance from the last abstract line to "Keywords:" (or to "JEL Classification:" when there are no keywords) equals the abstract line pitch plus `frontmatter-gap`, ±1pt. The preset values stay: compact 0.55B, default 0.7B, relaxed 0.85B.
- From "Keywords:" to "JEL Classification:" the baseline distance equals the abstract line pitch, ±0.5pt, so the two lines read like consecutive abstract lines.
- The "Abstract" label, the abstract text and the rest of the cover and inline layouts stay unchanged.
- Reference values at B = 12pt with the default preset, measured at 150 ppi:

| Distance | Now | Target |
| --- | --- | --- |
| abstract line pitch | ≈14.8pt | unchanged |
| last abstract line → "Keywords:" | ≈16.3pt | ≈23.2pt |
| "Keywords:" → "JEL Classification:" | ≈11.5pt | ≈14.8pt |

**Table notes**
- Inside a `figure(kind: table)`, `table-note` text starts at the table's left edge and wraps at its right edge. With several tables in one figure, use the widest. When no table can be identified, keep today's full-width behaviour.
- The visible gap from the bottom rule to the top of the first note line is about 0.5em of the note text (≈5pt at B = 12pt), ±1pt, close to the caption-to-table gap. Today it is about 17pt.
- These stay unchanged:
  - full-width tables
  - caption position and spacing, and the 1.5B figure spacing
  - booktabs rules
  - the note's 0.85B size, leading and left alignment
  - the 0.5em gap between consecutive notes
  - the `table-note(body)` call

**Tests**
- Add an assertion fixture under tests/. The harness compiles every tests/*.typ. It covers:
  - the front-matter pitches in all three presets
  - a narrow table with a two-line note
  - a full-width table with a note
  - a figure with two notes
  - a table figure without a note
- Use metadata markers in fixture content where Typst exposes positions. Measure the rest on the renders and record the numbers.

**Documentation**
- README, "Add table notes or restore plain grid tables": one sentence saying that a note takes the table's width and starts at its left edge.
- CHANGELOG: add the keyword/JEL spacing and the table-note placement to the 0.11.0 entry.
- Regenerate, from the same sources and sizes as §S13:
  - screenshots/paper-title.png (example page 1), paper-body.png (example page 2) and paper-brief.png (example-brief page 1), at 1191×1684 and 144 ppi
  - thumbnail.png at 1296×1833, from example page 1
  - the tracked example.pdf and example-brief.pdf
- extra.pdf is out of scope.

## Tasks

| ID | Owner | Strategy | Status |
| --- | --- | --- | --- |
| ssrn-t0-harness | antigravity | single | accepted |
| ssrn-t1-typography | antigravity | single | accepted |
| ssrn-t2-titlepage | antigravity | single | accepted |
| ssrn-t3-floats | antigravity | single | accepted |
| ssrn-t4-manuscript | antigravity | single | accepted |
| ssrn-t5-release-docs | antigravity | single | accepted |
| ssrn-t6-frontmatter-notes | antigravity | single | accepted |

Spec coverage:

| Task | Spec |
| --- | --- |
| t0 | S14 |
| t1 | S1–S3, S6, S11 (title-block sizes from F12 are left to t2) |
| t2 | S4, S5, F12, the PDF metadata from S10 |
| t3 | S7, S8 (except placing references before the appendix), S12 |
| t4 | S9, the S8 rule for references before the appendix, line numbers and running head from S10 |
| t5 | S13 |
| t6 | S15: code, tests and documentation (round 2, render baseline aff4b4f) |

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
- A7 Round 2 (ssrn-t6-frontmatter-notes): A2 compares against aff4b4f instead of `main`. The measured pitches, note positions and gaps match §S15 in the default, compact and relaxed presets.

## Handoff log

Record the task, run ID, record path and accept or reject decision.
When accepting, add `- Accepted commit: <full git commit hash>` on its own line.

- 2026-11-29 planned: ssrn-t0-harness → ssrn-t1-typography → ssrn-t2-titlepage → ssrn-t3-floats → ssrn-t4-manuscript → ssrn-t5-release-docs, queued for Antigravity (single, each task `--after` the previous one, base a fresh branch commit). Records: docs/agents/records/<task>-antigravity.md. Accept gate pending.

### Acceptance on 2026-11-29

The original harness run stopped during Antigravity toolbox construction. Both failed session databases identify the Qiongli orchestration tool. Its parameter schema contains a control-character range written with Unicode escapes that the Antigravity regex validator rejected. The retry used the original briefs and Antigravity’s native sandbox in a clean local clone, with the unrelated plugin temporarily disabled. Each task started after its predecessor produced its commit and record.

- ssrn-t0-harness accepted with the final checks below. Run `54471ccfa24340e7b6ba915914f04c3a`, [agent record](records/ssrn-t0-harness-antigravity.md).
- Accepted commit: fa5de53ff7f6a5c5188f05d82013044ef74524e6
- ssrn-t1-typography accepted with the final checks below. Run `9d30f145078d4ff3be3e96ab3db51754`, [agent record](records/ssrn-t1-typography-antigravity.md).
- Accepted commit: ecafacbc7b31ca9488e20e7355ce0d9b13b994eb
- ssrn-t2-titlepage accepted with the final checks below. Run `2c8be1c946fc449c899a07a4fc9e9d17`, [agent record](records/ssrn-t2-titlepage-antigravity.md).
- Accepted commit: e9050364abd823f7ae75c7327b70bd89581b0886
- ssrn-t3-floats accepted with the final checks below. Run `f55048b0204b4dfda261305ee2c9473e`, [agent record](records/ssrn-t3-floats-antigravity.md).
- Accepted commit: 03533684f65e3c63d3ab8a91111932989a149681
- ssrn-t4-manuscript accepted with the final checks below. Run `4e00705055734f6a9a51dac160ab46f4`, [agent record](records/ssrn-t4-manuscript-antigravity.md).
- Accepted commit: 299149698138b990c7455badbe2a8908d00f36af
- ssrn-t5-release-docs accepted with the final checks below. Run `30c42cf268b643139968c119117d3f61`, [agent record](records/ssrn-t5-release-docs-antigravity.md).
- Accepted commit: 9d97e308e2f0984a2ffeafaa21f04c15b7360e77

#### Final verification against S1–S14

Tested on macOS with Typst 0.15.1. All six Antigravity commits above are on the local optimization branch. Independent fixes and regression tests are in `6ce87d396bb44a535af84645116ec5ac6b977571`.

| Item | Result | Verification |
| --- | --- | --- |
| S1 Body text | Pass | At 12pt the three baseline distances measured 15.63, 18.03 and 24.03pt. Paragraph indent measured 18pt. The default renders on A4, the outer US Letter test renders at 612 × 792pt and the explicit paper option sets the requested size. The legacy flat configuration compiles. |
| S2 Headings | Pass | H1–H3 use 1.2B, 1.05B and 1B with sticky blocks, the configured spacing and no trailing dot. The stress paper shows the three levels. The bibliography takes the unnumbered H1 style. |
| S3 Mathematics | Pass | STIX Two Math is embedded in the measured PDFs. The display and linked body reference show (1). Forward references to appendix equations use the target section letter. |
| S4 Title page | Pass | Inspected the title and stress-paper renders for the centred abstract, author grid, title position and symbolic notes. The dedicated cover has no printed number, the next page starts at 1 and body footnotes restart at 1. The long three-author fixture compiles without warnings. |
| S5 Inline title | Pass | The short example fits on one numbered page with title, authors, date, abstract and body. A separate two-page fixture confirms the optional draft note on page one and the running head from page two. |
| S6 Footnotes | Pass | The separator is 30% of the text area at 0.5pt, with 0.83B entries and a 0.5em entry gap. The measured footnote baseline stays at 12.97pt in all three body spacing modes. |
| S7 Figures and tables | Pass | Verified caption positions, table notes, booktabs and the plain-grid override against the stress and theorem renders. Supplying only the outer horizontal rules now leaves the default header rule in place. Rendering this table with implicit and explicit header rules produced identical PNGs. |
| S8 Bibliography | Pass | Cover and inline probes each produced exactly one References section before the appendix. The page-break variants compile, and the theorem fixture uses its explicit IEEE style and Works Cited title. The default bibliography has single-spaced entries with the extra inter-entry gap. |
| S9 Appendix | Pass | The stress paper shows A, A.1 and B, with Table A1/B1 and (A1)/(B1). A separate PDF resolves forward to Figure B1, (B1) and Appendix B, then back to Figure A1, (A1) and Appendix A. The inline appendix fixture keeps the body, references and appendix on one page. |
| S10 Manuscript options | Pass | Cover and inline probes verified running heads and draft notes, and the option renders cover continuous body line numbers. PDF metadata from styled text reads Working Paper, Dr. Jane Doe and both keywords. The rich-content variant compiles without warnings. |
| S11 Code quality | Pass | Reviewed the implementation against F8, F11 and F12. The configuration receives one dictionary for the flat arguments, duplicate rules and the one-column wrapper are removed, and sizes scale with B. Both original main examples compile against the final code. |
| S12 Optional helpers | Pass for the specified names and fixtures | The two helper files are byte-identical. They retain the four required package versions, with no deprecated table package import. In the theorem fixture six environments share numbers 1–6, with distinct labels and a proof end mark. The four legacy table exports work in the original paper example and in a combined row/column span test with empty placeholders. |
| S13 Starter and release materials | Pass | The starter imports all three symbols from 0.11.0 and compiles against the staged working tree, with two fictional bibliography entries. All 17 README Typst snippets compile in context. Three 1191 × 1684 screenshots and the 1296 × 1833 thumbnail have zero differing pixels against fresh renders. Both tracked PDFs pass qpdf checks and all five pages match fresh renders at 100 ppi. |
| S14 Harness | Pass | Strict, CI and CI without system fonts each passed 30/30. PDF and PNG mode passed 60/60 and produced 76 PNG pages. The main comparison passed 33/33 with 5 changed, 71 added and 0 removed pages. The harness rejects compiler errors and non-font warnings in CI. Its new end-to-end regression distinguishes ImageMagick exit codes 0, 1 and 2. CI also runs the partial-booktabs rendering regression. |

#### Acceptance evidence and limits

- The four requested regressions each failed independently on the Antigravity release commit before repair. Use `bash scripts/check.sh` for [styled metadata](../../tests/styled-metadata.typ), [inherited page size](../../tests/inherited-page.typ) and [older table helpers](../../tests/legacy-table.typ). Use `bash tests/check-diff.sh` for the [comparison error cases](../../tests/check-diff.sh). The [partial booktabs check](../../tests/check-booktabs.sh) compares two native renders byte for byte.
- The five changed pages against main are example pages 1–2, the brief’s single page and starter pages 1–2. The additional pages come from extended examples, the starter and test fixtures. All 72 pages that already existed at the Antigravity release commit match its renders pixel for pixel after the corrections. The four new fixtures account for the remaining four pages. Before/after evidence is under `.build/screens/<task>/`. The five original pages also match the t0 baseline at AE 0.
- Existing projects with package-specific callbacks or custom layout from the old third-party table engine can retain their original local extra.typ. The native compatibility checks cover the four former exports, the shipped 0.10.x examples, spans and rules. They do not establish equivalence to every third-party callback.
- D8 freezes update.py. Its import matcher accepts a line importing only paper. A trial 0.11.1 bump in a disposable copy left the old multi-symbol import behind. At a future bump, reconcile the starter to a single import of paper, appendix and table-note from the new version. The accepted 0.11.0 starter has exactly one such import. The protected release scripts were unchanged.
- Antigravity’s Qiongli plugin was re-enabled after the runs. A separate `agy plugin list --json` read returned `enabled: true`. This verifies the restored setting. The upstream tool-schema incompatibility was not changed.
- The workflow’s validation commands were exercised locally, including with system fonts disabled. No hosted release run, tag or publication was performed.

### Round 2 (2026-12-02)

- Accepted `ssrn-t6-frontmatter-notes` on 2026-12-02. Codex completed the [brief](briefs/ssrn-t6-frontmatter-notes.md) locally. Strict and CI checks each passed all 31 targets. All 30 targets from `aff4b4f` kept their page counts. The visible gap from the bottom table rule to the first note measured 5.5pt in all three presets. See the [acceptance record](records/ssrn-t6-frontmatter-notes-antigravity.md) for abstract, keyword and JEL baseline measurements and table-note alignment checks.
- Accepted commit: c01c533bf921c9661c010384c42fd8c2b476e2b7
