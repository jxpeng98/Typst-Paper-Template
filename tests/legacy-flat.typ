#import "../paper_template.typ": paper

#show: paper.with(
  font: ("Times New Roman", "Libertinus Serif"),
  fontsize: 11pt,
  title: [Legacy Flat-Argument Compatibility Study],
  subtitle: [Verifying 0.10.x flat parameters in a fictional working paper],
  maketitle: true,
  authors: (
    (
      name: "Samira Patel",
      department: "Department of Applied Economics",
      affiliation: "Harborview College",
      email: "samira.patel@example.edu",
      note: "Corresponding author. Fictional test fixture for flat API compatibility.",
    ),
    (
      name: "Owen Gallagher",
      affiliation: "Harborview College",
      email: "owen.gallagher@example.edu",
    ),
  ),
  date: "October 2026",
  abstract: [
    This fictional manuscript exercises the flat top-level parameter interface
    introduced in ssrn-scribe 0.10.x. It passes title, authors, abstract,
    keywords, JEL codes, typography overrides, and bibliography directly as
    flat arguments rather than grouped dictionaries.
  ],
  keywords: [backward compatibility, flat API, working paper, synthetic test],
  JEL: [C88, D02],
  acknowledgments: [
    Prepared solely as an automated regression fixture using fictional data.
  ],
  bibliography: bibliography("refs.bib"),
  author-columns: 2,
  cover-text-width: 84%,
  body-line-leading: 0.65em,
  body-paragraph-spacing: 0.55em,
)

= Overview

Existing manuscripts written against the 0.10.x interface pass configuration
keys directly to `paper.with(...)`. Preserving these arguments guarantees that
archived working papers continue to compile without source edits @alvarez2024.

== Explicit Override Check

When a user supplies explicit typography parameters such as `fontsize: 11pt`
and `body-line-leading: 0.65em`, those settings must continue to take
precedence over template defaults.#footnote[This footnote verifies standard
body footnote numbering after cover-page symbol footnotes.]

$ U(x) = sum_(i=1)^n w_i log(1 + x_i) $ <eq-utility>

Under the benchmark specification in @eq-utility, equilibrium allocations
remain stable across modest perturbations @brennan2022.
