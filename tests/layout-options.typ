// Verify layout extensions and table cell breakability without breaking backwards compatibility.
#import "../paper_template.typ": paper

#show: paper.with(
  meta: (title: none),
  theme: (lang: "en", region: "GB"),
  layout: (
    maketitle: false,
    body-start-gap: 0pt,
    body-first-line-indent: 0em,
    heading-numbering: none,
    figure-spacing: 0.9em,
    header: context {
      set text(size: 0.85em)
      align(right, emph[Custom Running Header — Page #here().page()])
    },
  ),
)

// Literal top-level page rule right after paper.with(...) must not insert a blank page 1.
#set page(paper: "us-letter")

= First Heading on Page One

Paragraph one verifies zero-indent spacing protection and British English locale.

Paragraph two follows with automatic inter-paragraph spacing.

#context {
  assert(calc.abs(page.width - 8.5in) < 0.01pt, message: "post-paper set page width")
  assert.eq(query(heading.where(level: 1)).first().location().page(), 1, message: "no blank page 1")
  assert.eq(text.lang, "en")
  assert.eq(text.region, "GB")
  assert.eq(heading.numbering, none)
  assert(par.spacing > par.leading, message: "zero-indent spacing guard")
}

// Push a multi-line table row across the bottom of page 1 to verify table.cell(breakable: false).
#v(7.0in)

#table(
  columns: (4cm, 1fr),
  table.header([*Item*], [*Description*]),
  [Row 1 #metadata(none)<r1>], [Short introductory row that remains on the first page.],
  [Row 2 #metadata(none)<r2-start>], [
    Multi-line table cell content designed to exceed the small vertical space
    remaining on the first page. With breakable disabled on table cells, this
    entire second row must move cleanly onto the second page rather than
    splitting mid-row across the page break. Additional words ensure the cell
    spans well over four lines when placed near the page boundary.#metadata(none)<r2-end>
  ],
)

#context {
  let p1 = query(<r1>).first().location().page()
  let p2a = query(<r2-start>).first().location().page()
  let p2b = query(<r2-end>).first().location().page()
  assert.eq(p1, 1, message: "row 1 stays on page 1")
  assert.eq(p2a, 2, message: "row 2 moves to page 2 intact")
  assert.eq(p2b, 2, message: "row 2 ends on page 2 without splitting")
}
