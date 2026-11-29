#import "../paper_template.typ": paper

#let opt-maketitle = sys.inputs.at("maketitle", default: "true") == "true"
#let opt-fontsize-raw = sys.inputs.at("fontsize", default: none)
#let opt-fontsize = if opt-fontsize-raw == none { none } else { eval(opt-fontsize-raw) }
#let opt-preset = sys.inputs.at("preset", default: "default")
#let opt-line-spacing = sys.inputs.at("line-spacing", default: "single")
#let opt-paper = sys.inputs.at("paper", default: "a4")
#let opt-draft-note = if sys.inputs.at("draft-note", default: "false") == "true" {
  [Preliminary draft — comments welcome.]
} else {
  none
}
#let opt-rich-meta = sys.inputs.at("rich-meta", default: "false") == "true"
#let opt-table-style = sys.inputs.at("table-style", default: "booktabs")
#let opt-bib-break-raw = sys.inputs.at("bibliography-pagebreak", default: "auto")
#let opt-bib-break = if opt-bib-break-raw == "true" {
  true
} else if opt-bib-break-raw == "false" {
  false
} else {
  auto
}
#let opt-line-numbers = sys.inputs.at("line-numbers", default: "false") == "true"
#let opt-short-title = if sys.inputs.at("short-title", default: "false") == "true" {
  [Option Matrix Verification]
} else {
  none
}

#let theme-opts = if opt-fontsize != none {
  (body-size: opt-fontsize)
} else {
  (:)
}

#show: paper.with(
  meta: (
    title: if opt-rich-meta {
      [Option #emph[Matrix] Verification Manuscript]
    } else {
      [Option Matrix Verification Manuscript]
    },
    short-title: opt-short-title,
    subtitle: [Exercising maketitle, fontsize, and preset configurations],
    authors: (
      (
        name: "Clara Osei",
        department: "Department of Quantitative Methods",
        affiliation: "Bayside Polytechnic",
        email: "clara.osei@example.edu",
        note: "Corresponding author. Fictional manuscript for automated option checks.",
      ),
      (
        name: "David Kowalski",
        affiliation: "Bayside Polytechnic",
        email: "david.kowalski@example.edu",
      ),
    ),
    date: "November 2026",
    draft-note: opt-draft-note,
    abstract: [
      This fictional document tests runtime option variants supplied through
      `sys.inputs`. It varies title placement, body font size, and vertical
      rhythm presets while holding manuscript content fixed so visual diffs
      isolate configuration effects cleanly.
    ],
    keywords: if opt-rich-meta {
      [#emph[layout] options, $alpha$-rhythm, *typography*, "quoted term"]
    } else {
      [layout options, typography, presets, regression testing]
    },
    JEL: [C80],
    bibliography: bibliography("refs.bib"),
  ),
  theme: theme-opts,
  layout: (
    maketitle: opt-maketitle,
    preset: opt-preset,
    line-spacing: opt-line-spacing,
    paper: opt-paper,
    line-numbers: opt-line-numbers,
    table-style: opt-table-style,
    bibliography-pagebreak: opt-bib-break,
  ),
)

= Motivation

Manuscript templates serve distinct reading contexts, from compact working
briefs to relaxed referee copies. Evaluating option combinations against a
fixed fictional text confirms that spacing, typography, and title placement
behave consistently across settings @okafor2025.

In double-spaced or one-and-a-half-spaced submission drafts, body paragraphs
expand vertically to leave room for editorial annotations while keeping
first-line indentation crisp and leaving footnotes, captions, tables, and
references single-spaced.

== Analytical Specification

Consider a stylized linear response relating service output $y_i$ to capacity
input $z_i$:

$ y_i = gamma_0 + gamma_1 z_i + epsilon_i $ <eq-linear>

The slope parameter in @eq-linear summarizes marginal productivity in the
fictional benchmark.#footnote[All numeric figures and references in this test
fixture are synthetic, and this footnote intentionally spans two lines so
single-spaced footnote rendering can be verified in every line-spacing mode.]

= Summary Table

#figure(
  table(
    columns: 3,
    align: (left, right, right),
    table.header([*Scenario*], [*Mean Output*], [*Std. Dev.*]),
    [Baseline allocation across central terminals], [10.4], [1.2],
    [Expanded buffer across regional transfer hubs], [12.1], [1.4],
  ),
  caption: [Fictional summary statistics across two benchmark scenarios designed to verify single-spaced captions and table cells in every line-spacing mode.],
) <tab-opt>

As shown in @tab-opt and discussed in @chen2023, consistent vertical rhythm
keeps prose, formulas, and tables legible at every configured body size.
