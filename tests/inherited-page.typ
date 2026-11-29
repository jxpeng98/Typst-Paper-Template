#import "../paper_template.typ": paper

#set page("us-letter")
#show: paper.with(layout: (maketitle: false))
#context {
  assert(calc.abs(page.width - 8.5in) < 0.01pt, message: "inherit US Letter width")
  assert(calc.abs(page.height - 11in) < 0.01pt, message: "inherit US Letter height")
}
