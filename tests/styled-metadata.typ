#import "../paper_template.typ": paper

#show: paper.with(
  meta: (
    title: [#text(black)[Working] Paper],
    authors: ((name: [#text(black)[Dr. Jane] *Doe*],),),
    keywords: [#text(black)[transport], methods],
  ),
  layout: (maketitle: false),
)
#context {
  assert.eq(document.title.text, "Working Paper")
  assert.eq(document.author, ("Dr. Jane Doe",))
  assert.eq(document.keywords, ("transport", "methods"))
}
