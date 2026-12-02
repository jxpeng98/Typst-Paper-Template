## Summary

Passed on Typst 0.15.1 against aff4b4f. Codex executed this handoff locally. The commit retains the relay trailer specified in PLAN.md A6.

## Changes

The gap after the abstract now adds to the abstract line pitch. Keywords and JEL use the same pitch as two abstract lines. A table note follows the rendered edges of the widest table in its figure. Measuring the edges in the table's own container preserves locally styled, fractional and offset tables. A figure without an identifiable table keeps the original note layout.

## Verification

- Strict and CI runs each passed 31 targets. PDF plus PNG passed 62 compile steps. The baseline comparison passed 61 compile steps across the two trees. The standalone diff-error and booktabs regressions both passed.
- All 30 pre-existing targets kept their page count. Of their 76 pages, 46 matched and 30 changed. The changed pages were example 1–2, example-brief 1, legacy-flat 1, all 19 options variants on page 1, stress-paper 1, 3 and 5, template-main 1–2 and theorems 1–2. The seven added pages belong to the assertion fixture.
- Both original examples from main compiled against the current template and helpers. The only changes to the temporary example sources were the local import paths.
- Fixture markers checked the abstract pitches with and without keywords, both edges of a narrow two-line note, a second consecutive note, the widest of two tables, full width, the no-table fallback and an offset table with locally set relative columns. The note block starts 6pt below the preceding benchmark table or note in the 12pt fixture. A full-width table with no note and a figure with a note but no native table each produced identical baseline and working-tree PNGs in isolated comparisons.

### Geometry

At a body size of 12pt, the baseline distances measured from the fixture markers were as follows, in points. With keywords omitted, the JEL line takes the first field's position.

| Preset | Abstract line pitch | Last abstract line to keywords | Keywords to JEL |
| --- | ---: | ---: | ---: |
| Compact | 13.94 | 20.53 | 13.93 |
| Default | 14.85 | 23.24 | 14.85 |
| Relaxed | 15.99 | 26.18 | 15.99 |

The visible gap from the bottom rule to the first ink in “Notes” measured 5.5pt across all three presets in the paper example. The same gap appeared in the starter, both stress-paper tables with notes and the theorem example. In each case, the text origin was 0.4pt inside the painted rule endpoint, the half-stroke overhang of the 0.8pt rule. The marker checks placed the left and right edges of the note exactly at the table's column boundaries to within 0.5pt.

## Screenshots

Before and after renders in `.build/screens/ssrn-t6-frontmatter-notes/` cover example pages 1–2, the brief, stress-paper pages 3 and 5, theorems page 2, starter page 2, and the compact and relaxed covers. The folder also contains the geometry log, isolated controls and the PDF review sheet.

The three 1191 × 1684 screenshots and the 1296 × 1833 thumbnail matched independent Typst renders pixel for pixel. Both tracked PDFs passed qpdf checks. All four pages of the paper and the single page of the brief matched independently compiled PDFs at 100 ppi and were inspected visually.

## Decisions needed

None.
