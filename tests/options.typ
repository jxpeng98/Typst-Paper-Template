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
#let opt-first-line-indent-raw = sys.inputs.at("first-line-indent", default: none)
#let opt-first-line-indent = if opt-first-line-indent-raw == none { none } else { eval(opt-first-line-indent-raw) }
#let opt-heading-numbering-raw = sys.inputs.at("heading-numbering", default: "default")
#let opt-header-raw = sys.inputs.at("header", default: "auto")
#let opt-body-start-gap-raw = sys.inputs.at("body-start-gap", default: none)
#let opt-body-start-gap = if opt-body-start-gap-raw == none { none } else { eval(opt-body-start-gap-raw) }
#let opt-post-page = sys.inputs.at("post-page", default: "false") == "true"
#let opt-lang = sys.inputs.at("lang", default: none)
#let opt-region = sys.inputs.at("region", default: none)
#let opt-narrow-table = sys.inputs.at("narrow-table", default: "false") == "true"

#let theme-opts = if opt-fontsize != none {
  (body-size: opt-fontsize)
} else {
  (:)
}

#let meta-opts = if opt-post-page {
  (
    title: none,
    authors: (),
    bibliography: bibliography("refs.bib"),
  )
} else {
  (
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
  )
}
#let meta-opts = if opt-lang != none { meta-opts + (lang: opt-lang) } else { meta-opts }
#let meta-opts = if opt-region != none { meta-opts + (region: opt-region) } else { meta-opts }

#let layout-opts = (
  maketitle: opt-maketitle,
  preset: opt-preset,
  line-spacing: opt-line-spacing,
  paper: opt-paper,
  line-numbers: opt-line-numbers,
  table-style: opt-table-style,
  bibliography-pagebreak: opt-bib-break,
)
#let layout-opts = if opt-first-line-indent != none {
  layout-opts + (body-first-line-indent: opt-first-line-indent)
} else {
  layout-opts
}
#let layout-opts = if opt-heading-numbering-raw != "default" {
  layout-opts + (heading-numbering: if opt-heading-numbering-raw == "none" { none } else { opt-heading-numbering-raw })
} else {
  layout-opts
}
#let layout-opts = if opt-header-raw == "none" {
  layout-opts + (header: none)
} else if opt-header-raw == "custom" {
  layout-opts + (header: context {
    set text(size: 0.85em)
    grid(columns: (1fr, auto), [Option Matrix], align(right, emph[Page #here().page()]))
  })
} else {
  layout-opts
}
#let layout-opts = if opt-body-start-gap != none {
  layout-opts + (body-start-gap: opt-body-start-gap)
} else {
  layout-opts
}

#show: paper.with(
  meta: meta-opts,
  theme: theme-opts,
  layout: layout-opts,
)

#show: doc => if opt-post-page {
  set page(margin: 2.2cm)
  doc
} else {
  doc
}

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

#if opt-narrow-table [
  #figure(
    table(
      columns: (5.2cm, 4.2cm, 3.2cm),
      align: (left, left, right),
      table.header([*Corridor Segment*], [*Scheduling Condition*], [*Score*]),
      [Internationalisation and regionalisation schedules across northern transfer facilities],
      [Unjustified narrow cell wrapping with hyphenation under British English conventions #context { assert.eq(par.justify, false) }],
      [94.2],
      [Consolidation of sub-regional distribution hubs under uniform operating rules],
      [Short phrases stay evenly spaced without stretched inter-word gaps],
      [88.7],
    ),
    caption: [Narrow-column table verifying unjustified cell paragraphs and regional hyphenation.],
  ) <tab-narrow>
]

#if opt-first-line-indent != none or opt-heading-numbering-raw != "default" or opt-post-page or opt-lang != none or opt-region != none {
  context {
    if opt-first-line-indent == 0em {
      assert(par.spacing > par.leading, message: "expected extra paragraph spacing when indent is 0em")
    }
    if opt-heading-numbering-raw == "none" {
      assert.eq(heading.numbering, none)
    } else if opt-heading-numbering-raw != "default" {
      assert.eq(heading.numbering, opt-heading-numbering-raw)
    }
    if opt-post-page {
      let first-heading = query(heading.where(level: 1)).first()
      assert.eq(first-heading.location().page(), 1, message: "expected no blank page 1 after post-paper set page")
      assert.eq(page.margin, 2.2cm, message: "expected post-paper page margin")
    }
    if opt-lang != none {
      assert.eq(text.lang, opt-lang)
    }
    if opt-region != none {
      assert.eq(text.region, opt-region)
    }
  }
}
