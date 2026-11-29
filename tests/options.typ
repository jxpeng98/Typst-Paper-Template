#import "../paper_template.typ": paper

#let opt-maketitle = sys.inputs.at("maketitle", default: "true") == "true"
#let opt-fontsize-raw = sys.inputs.at("fontsize", default: none)
#let opt-fontsize = if opt-fontsize-raw == none { none } else { eval(opt-fontsize-raw) }
#let opt-preset = sys.inputs.at("preset", default: "default")

#let theme-opts = if opt-fontsize != none {
  (body-size: opt-fontsize)
} else {
  (:)
}

#show: paper.with(
  meta: (
    title: [Option Matrix Verification Manuscript],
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
    abstract: [
      This fictional document tests runtime option variants supplied through
      `sys.inputs`. It varies title placement, body font size, and vertical
      rhythm presets while holding manuscript content fixed so visual diffs
      isolate configuration effects cleanly.
    ],
    keywords: [layout options, typography, presets, regression testing],
    JEL: [C80],
    bibliography: bibliography("refs.bib"),
  ),
  theme: theme-opts,
  layout: (
    maketitle: opt-maketitle,
    preset: opt-preset,
  ),
)

= Motivation

Manuscript templates serve distinct reading contexts, from compact working
briefs to relaxed referee copies. Evaluating option combinations against a
fixed fictional text confirms that spacing, typography, and title placement
behave consistently across settings @okafor2025.

== Analytical Specification

Consider a stylized linear response relating service output $y_i$ to capacity
input $z_i$:

$ y_i = gamma_0 + gamma_1 z_i + epsilon_i $ <eq-linear>

The slope parameter in @eq-linear summarizes marginal productivity in the
fictional benchmark.#footnote[All numeric figures and references in this test
fixture are synthetic.]

= Summary Table

#figure(
  table(
    columns: 3,
    align: (left, right, right),
    table.header([*Scenario*], [*Mean Output*], [*Std. Dev.*]),
    [Baseline], [10.4], [1.2],
    [Expanded], [12.1], [1.4],
  ),
  caption: [Fictional summary statistics across two benchmark scenarios.],
) <tab-opt>

As shown in @tab-opt and discussed in @chen2023, consistent vertical rhythm
keeps prose, formulas, and tables legible at every configured body size.
