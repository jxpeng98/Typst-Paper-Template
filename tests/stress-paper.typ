#import "../paper_template.typ": paper, appendix, table-note

#show: paper.with(
  meta: (
    title: [Adaptive Capacity Allocation in Regional Freight Corridors and Multi-Hub Networks],
    subtitle: [Pricing, schedule buffers, and terminal congestion in a stylized multi-hub system],
    authors: (
      (
        name: "Elena Navarro",
        department: "Department of Transport Systems",
        affiliation: "Alderbrook University",
        email: "elena.navarro@example.edu",
        note: "Corresponding author. All data, institutions, and empirical results in this test document are fictional.",
      ),
      (
        name: "Tariq Mansour",
        department: "School of Industrial Economics",
        affiliation: "Crestview Institute",
        email: "tariq.mansour@example.edu",
        note: "Research fellow, fictional Meridian Corridor Project.",
      ),
      (
        name: "Hannah Lindholm",
        department: "Center for Operations Analytics",
        affiliation: "Alderbrook University",
        email: "hannah.lindholm@example.edu",
      ),
    ),
    date: "November 2026",
    abstract: [
      Regional freight corridors routinely experience synchronized peak congestion
      when independent carriers schedule departures around identical terminal
      windows. Using a fictional multi-hub network equilibrium model calibrated
      to stylized corridor flows, we examine how adaptive slot reservations and
      modest schedule buffers jointly reduce yard queueing without reducing
      weekly throughput. Under baseline arrival volatility, reserving a quarter
      of peak terminal slots for contracted off-peak windows cuts median dwell
      time by nearly one third while holding total operating cost virtually
      unchanged. Sensitivity checks across alternative demand elasticities,
      vessel arrival bunching, and seasonal weather disruption profiles show
      that gains concentrate at transfer hubs where fixed inspection capacity
      creates steep delay externalities. Decomposing welfare effects across
      carrier size classes further indicates that smaller operators capture the
      largest reliability gains because they lack private buffer yards. Taken
      together, the results illustrate how simple, transparent scheduling rules
      can substitute for costly physical expansion during intermediate corridor
      planning horizons.
    ],
    keywords: [freight corridors, slot allocation, network equilibrium, terminal congestion, schedule buffers],
    JEL: [C61, L91, R41],
    acknowledgments: [
      We thank seminar participants at the fictional Meridian Workshop on
      Synthetic Logistics for helpful comments. No external funding or real
      operational records were used in preparing this test fixture.
    ],
    bibliography: bibliography("refs.bib"),
  ),
  layout: (
    maketitle: true,
    preset: "default",
  ),
)

= Introduction

Intermodal freight networks link maritime ports, inland rail yards, and
regional distribution centers through tightly coupled timetables. When carriers
independently optimize departure times, arrivals cluster around commercial
cutoffs and amplify terminal congestion @alvarez2024. Existing studies of
shared infrastructure document sharp nonlinearities once utilization crosses
an effective threshold @chen2023.

This paper studies an adaptive capacity allocation mechanism in a fictional
three-hub corridor. Each carrier selects departure windows subject to
published terminal tolls and reliability guarantees.#footnote[In the baseline
specification, tolls are rebated lump-sum to corridor participants so that the
comparison isolates reallocation rather than net fiscal transfers.] Rather than
modeling bespoke bilateral contracts, we restrict attention to posted rules
that a corridor authority can administer transparently @okafor2025.

= Model Framework

== Network Primitives

Consider a directed corridor graph with origin terminals, an intermediate
transfer hub, and destination depots. Let $q_t >= 0$ denote aggregate freight
volume dispatched in period $t$, and let $c(q_t)$ denote the convex congestion
cost incurred at the transfer hub.

=== Flow Balance and Delay Cost

Expected per-unit generalized cost under a slot buffer $b >= 0$ satisfies

$ G(q_t, b) = c_0 + alpha (q_t / K)^2 + beta max(0, q_t - K + b) $ <eq-cost>

where $K > 0$ is nominal hourly yard throughput, $alpha > 0$ captures smooth
queueing friction, and $beta > 0$ penalizes overflow beyond buffered capacity.
In equilibrium, carriers equalize the marginal cost implied by @eq-cost across
adjacent departure windows.

=== Policy Design Principles

The corridor authority evaluates candidate mechanisms against three criteria:

- Throughput preservation across the full weekly operating cycle.
- Predictable turnaround times for time-sensitive cargo classes.
- Administrative simplicity without requiring private carrier cost audits.

As summarized in prior synthetic operations work @brennan2022:

#quote(block: true)[
  A modest, pre-announced schedule buffer frequently outperforms reactive
  rerouting because downstream hubs can align labor shifts and equipment
  staging before congestion waves arrive.
]

= Quantitative Evaluation

We simulate ninety operating days across three stylized policies: open
arrival-order dispatch, fixed peak pricing, and adaptive slot reservation.
@tab-summary reports the headline operational indicators.#footnote[Each policy
is evaluated on identical synthetic weather and demand draws to remove Monte
Carlo sampling noise from cross-policy differences.]

#figure(
  kind: table,
  caption: [Stylized corridor performance across ninety simulated operating days.],
)[
  #table(
    columns: 4,
    align: (left, right, right, right),
    table.header([*Policy*], [*Median Dwell (min)*], [*On-Time Share*], [*Weekly Throughput*]),
    [Arrival order], [64], [78.2%], [100.0],
    [Fixed peak pricing], [49], [86.4%], [99.1],
    [Adaptive slot reserve], [43], [91.8%], [99.7],
  )
  #table-note[Notes: Fictional simulation across 90 operating days under identical demand and weather traces. Throughput is indexed to arrival-order baseline = 100.]
] <tab-summary>

The spatial footprint of the simulated corridor is illustrated schematically in
@fig-corridor. Congestion relief is largest at the central transfer hub, where
arrival smoothing prevents queue spillback onto inbound rail sidings.

#figure(
  box(
    width: 80%,
    inset: 12pt,
    stroke: 0.6pt + luma(140),
    grid(
      columns: (1fr, auto, 1fr, auto, 1fr),
      align: center + horizon,
      gutter: 8pt,
      rect(inset: 8pt, stroke: 0.6pt)[Origin Port],
      [$arrow.r$],
      rect(inset: 8pt, stroke: 0.8pt)[*Transfer Hub*],
      [$arrow.r$],
      rect(inset: 8pt, stroke: 0.6pt)[Inland Depots],
    ),
  ),
  caption: [Schematic representation of the fictional three-stage freight corridor.],
) <fig-corridor>

= Conclusion

Adaptive slot reservations lower simulated hub dwell times by nearly one third
relative to uncoordinated arrival-order dispatch, with virtually no loss in
aggregate throughput. The cost identity in @eq-cost and the numerical summary
in @tab-summary highlight that buffering peak waves before they reach the
transfer hub shown in @fig-corridor yields disproportionate reliability gains.
Robustness checks across alternative elasticities appear in @app-sensitivity
(see @tab-app-sens and @eq-app-delay), and baseline calibration parameters are
summarized in @app-calibration (@tab-app-calib).

#show: appendix

= Sensitivity Analysis <app-sensitivity>

This appendix reports auxiliary robustness checks referenced from the main
text. In @app-sensitivity and @app-elasticity, all figures, tables, and
equations follow section-letter numbering.

== Alternative Demand Elasticities <app-elasticity>

Under isoelastic carrier response with elasticity $eta > 0$, adjusted peak
arrival volume satisfies

$ tilde(q)_t = q_t (1 + tau_t)^(-eta) $ <eq-app-delay>

where $tau_t$ denotes the posted peak reservation surcharge. @tab-app-sens
summarizes simulated median dwell times evaluated via @eq-app-delay across
three elasticity regimes.

#figure(
  kind: table,
  caption: [Simulated median dwell times across alternative demand elasticities.],
)[
  #table(
    columns: 3,
    align: (left, right, right),
    table.header([*Elasticity ($eta$)*], [*Median Dwell (min)*], [*On-Time Share*]),
    [Low ($0.15$)], [46], [90.1%],
    [Baseline ($0.30$)], [43], [91.8%],
    [High ($0.50$)], [39], [93.6%],
  )
  #table-note[Notes: Fictional sensitivity runs holding corridor capacity fixed across ninety simulated days.]
] <tab-app-sens>

= Calibration Summary <app-calibration>

Counters reset in @app-calibration so auxiliary parameters start at `B1`
(@eq-app-calib and @tab-app-calib).

$ K_("eff") = K (1 - delta) $ <eq-app-calib>

#figure(
  table(
    columns: 3,
    align: (left, right, left),
    table.header([*Parameter*], [*Value*], [*Interpretation*]),
    [$K$], [120], [Nominal hourly yard throughput],
    [$delta$], [0.05], [Scheduled inspection downtime share],
  ),
  caption: [Baseline calibration constants for the fictional corridor simulation.],
) <tab-app-calib>
