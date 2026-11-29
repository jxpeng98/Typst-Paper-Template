#import "../paper_template.typ": paper, appendix

#show: paper.with(
  meta: (
    title: [Inline Appendix Continuation Check],
    short-title: [Inline Appendix Check],
    authors: (
      (
        name: "Nadia Okafor",
        affiliation: "Westfield College",
        email: "nadia.okafor@example.edu",
      ),
    ),
    date: "November 2026",
    abstract: [
      This fictional test verifies `appendix.with(pagebreak: false)` so that
      both references and the appendix continue on the current page when
      desired.
    ],
    bibliography: bibliography("refs.bib"),
  ),
  layout: (
    maketitle: false,
  ),
)

= Main Note

As established in @alvarez2024, auxiliary derivations appear in @app-notes
(@eq-inline-app).

#show: appendix.with(pagebreak: false)

= Auxiliary Derivation <app-notes>

$ s = 1 + r $ <eq-inline-app>

The identity in @eq-inline-app concludes @app-notes without forcing an extra
page break.
