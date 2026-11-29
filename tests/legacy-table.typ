#import "../extra.typ": tablex, hlinex, colspanx, rowspanx

#let merged = rowspanx(2, colspanx(2, fill: silver, [Merged]))
#assert.eq(merged.colspan, 2)
#assert.eq(merged.rowspan, 2)
#assert.eq(merged.fill, silver)
#tablex(
  columns: 3, auto-vlines: false,
  hlinex(y: 0), [Group], [Column], [Measure], hlinex(y: 1),
  merged, (), [10],
  (), (), [20], hlinex(),
)
