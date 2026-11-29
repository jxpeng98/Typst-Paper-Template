#import "../paper_template.typ": paper, table-note
#import "../extra.typ": *

#show: great-theorems-init

#show: paper.with(
  meta: (
    title: [Theorem Environments, Table Overrides, and Explicit Bibliography Style],
    subtitle: [Verifying S7, S8, and S12 in a fictional working paper],
    authors: (
      (
        name: "Miriam Solis",
        department: "Department of Mathematical Economics",
        affiliation: "Southgate University",
        email: "miriam.solis@example.edu",
      ),
    ),
    date: "November 2026",
    abstract: [
      This fictional test document verifies shared numbering across theorem,
      lemma, proposition, corollary, definition, and remark environments,
      restrained proof formatting, booktabs deduplication with user-provided
      horizontal rules, plain-grid opt-out via `set table(stroke: ...)`, and
      explicit bibliography style and title overrides.
    ],
    keywords: [theorems, booktabs, table notes, bibliography overrides],
  ),
  layout: (
    maketitle: false,
  ),
)

= Analytical Results

We collect the formal definitions and propositions for our stylized corridor
allocation mechanism @alvarez2024.

#definition(title: "Feasible Schedule")[
  A schedule $x = (x_1, dots, x_T)$ is feasible if $x_t >= 0$ for every period
  $t$ and $sum_(t=1)^T x_t = Q$.
] <def-sched>

#lemma[
  Under strictly convex congestion costs, any optimal schedule equalizes
  marginal delay across active periods.
] <lem-eq>

#proposition(title: "Buffered Monotonicity")[
  Increasing the reserved off-peak slot share weakly reduces peak terminal
  queue length whenever baseline arrival variance is strictly positive.
] <prop-mono>

#theorem(title: "Existence and Uniqueness")[
  For every positive demand level $Q > 0$, there exists a unique feasible
  equilibrium schedule minimizing aggregate corridor delay.
] <thm-exist>

#proof(of: <thm-exist>)[
  The feasible set in @def-sched is compact and convex. By @lem-eq and
  @prop-mono, the continuous strictly convex objective attains a unique
  minimizer on this set.
]

#corollary[
  The equilibrium toll vector supporting the unique schedule in @thm-exist is
  strictly positive during peak windows.
]

#remark[
  All environments share a single sequential counter without shaded fills or
  borders, matching classic working-paper typography @chen2023.
]

= Table Rule Verification

@tab-custom confirms that explicit `table.hline` entries do not double up with
default booktabs rules, while @tab-plain demonstrates the one-line plain-grid
opt-out via `#set table(stroke: 0.5pt)`.

#figure(
  kind: table,
  caption: [Booktabs table with explicit user horizontal rules and table note.],
)[
  #table(
    columns: 3,
    align: (left, right, right),
    table.hline(stroke: 0.8pt),
    table.header([*Regime*], [*Mean Delay*], [*Share*]),
    table.hline(stroke: 0.5pt),
    [Unbuffered], [41.2], [62%],
    [Buffered], [29.8], [38%],
    table.hline(stroke: 0.8pt),
  )
  #table-note[Notes: Fictional values verifying that user `table.hline` rules do not duplicate default booktabs strokes.]
] <tab-custom>

#[
  #set table(stroke: 0.5pt)
  #figure(
    table(
      columns: 3,
      align: (left, right, right),
      table.header([*Regime*], [*Mean Delay*], [*Share*]),
      [Unbuffered], [41.2], [62%],
      [Buffered], [29.8], [38%],
    ),
    caption: [Plain-grid opt-out via a single `set table(stroke: 0.5pt)` rule.],
  ) <tab-plain>
]

#bibliography("refs.bib", style: "ieee", title: "Works Cited")
