#import "../paper_template.typ": paper

#show: paper.with(layout: (maketitle: false))
#let ink = rgb("#111111")
#let middle = if sys.inputs.at("middle", default: "implicit") == "explicit" {
  (table.hline(stroke: 0.5pt + ink),)
} else {
  ()
}

#table(
  columns: 2,
  table.hline(stroke: 0.8pt + ink),
  table.header([Header], [Value]),
  ..middle,
  [Row], [10],
  table.hline(stroke: 0.8pt + ink),
)
