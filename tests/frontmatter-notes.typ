// Compare baselines within each paper, so the assertions also exercise the font metrics.
#import "../paper_template.typ": paper, table-note

#let mark(id) = box(width: 0pt, height: 0pt)[#metadata(none)#label(id)]
#let pos(id) = query(label(id)).first().location().position()
#let close(a, b, tolerance) = assert(calc.abs(a - b) <= tolerance,
  message: "expected " + repr(a) + " within " + repr(tolerance) + " of " + repr(b))

#for (preset, gap) in (("compact", 6.6pt), ("default", 8.4pt), ("relaxed", 10.2pt)) {
  for with-keywords in (true, false) {
    let id = preset + if with-keywords { "-both-" } else { "-jel-" }
    pagebreak(weak: true)
    paper(
      meta: (
        title: [Front matter],
        abstract: [#mark(id + "first")First abstract line.\ #mark(id + "last")Last abstract line.],
        keywords: if with-keywords { [#mark(id + "kw")research methods] },
        JEL: [#mark(id + "jel")C61],
      ),
      layout: (preset: preset, maketitle: false),
      context {
        let pitch = pos(id + "last").y - pos(id + "first").y
        let first-field = if with-keywords { "kw" } else { "jel" }
        close(pos(id + first-field).y - pos(id + "last").y, pitch + gap, 1pt)
        if with-keywords { close(pos(id + "jel").y - pos(id + "kw").y, pitch, 0.5pt) }
      },
    )
  }
}

#pagebreak()
#show: paper.with(meta: (title: [Table notes]), layout: (maketitle: false))

#let test-table(id, width) = table(
  columns: (width,), inset: 0pt,
  [#mark(id + "-left")Policy#h(1fr)#mark(id + "-right")],
)
#let note(id) = table-note[
  #place(top + right, mark(id + "-right"))
  #mark(id + "-left")Notes: Estimates for the fictional sample of facilities.#mark(id + "-end")
]

#figure(kind: table, caption: [Two notes.])[
  #test-table("narrow", 132pt)
  #note("first")
  #note("second")
]
#figure(kind: table, caption: [Use the widest table.])[
  #test-table("wide", 64%)
  #test-table("small", 76pt)
  #note("widest")
]
#figure(kind: table, caption: [Full width.])[
  #test-table("full", 1fr)
  #note("full-note")
]
#figure(kind: table, caption: [Table only.], test-table("bare", 132pt))
#figure(kind: table, caption: [No native table.])[
  Simulated output.
  #note("fallback")
]

#figure(kind: table, caption: [Offset table with local column settings.])[
  #align(right, block(width: 67%)[
    #set table(columns: (51%,))
    #align(left, table(inset: 0pt, [#mark("offset-left")Policy#h(1fr)#mark("offset-right")]))
  ])
  #note("offset-note")
]

#context {
  for (table-id, note-id) in (
    ("narrow", "first"), ("narrow", "second"), ("wide", "widest"),
    ("offset", "offset-note"), ("full", "full-note"), ("full", "fallback"),
  ) {
    for side in ("-left", "-right") {
      close(pos(table-id + side).x, pos(note-id + side).x, 0.5pt)
    }
  }
  let note-size = 0.85 * 12pt
  let pitch = measure(text(note-size)[Ag]).height + 0.64 * note-size
  close(pos("first-end").y - pos("first-left").y, pitch, 0.5pt)
  close(pos("first-right").y - pos("narrow-left").y, 0.5 * 12pt, 0.5pt)
  close(pos("second-right").y - pos("first-end").y, 0.5 * 12pt, 0.5pt)
  close(pos("first-left").x, pos("bare-left").x, 0.5pt)
}
