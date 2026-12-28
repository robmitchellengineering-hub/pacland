# General finite-fibre gluing: transfer from prime observations to the integral H deck module

29 December 2026. Builds on #818 and #819 but does not depend on a prime-conic model.

## 1. Exact abstract problem

Let C be a supplied finite source candidate universe; each candidate has a
full exact observation row and predicted readings of named possible probes.
Let a family of observation scopes (arbitrary covering subsets, not necessarily
uniform arity) be available. Compile each projected value into its fibre of
source IDs.

For a prospective row x, let F_S(x) be the fibre of candidates matching x on
scope S. Local agreement says each F_S(x) is nonempty. Global agreement says
the intersection of all F_S(x) is nonempty. For a retained probe-label block B
of source candidates, a tagged tuple is locally accepted iff B intersects
each F_S(x). It is genuinely realizable iff B intersects their intersection.

This detects two different deficits:
* unlabelled false rows (not in the full observation table);
* false labelled rows (possibly a genuine row overall, but impossible with
  that retained label).

The second is important: refining a tag can create a false **labelled** row,
even if the underlying unlabelled row is genuine. The planner therefore
checks both, and does not infer impossibility from failure at the finest
label partition alone. The parity-labelled full binary cube is an explicit
mutation control: zero false unlabelled rows, eight false labelled rows.

## 2. Costed measurement selection

Each probe induces a partition of C. Collecting multiple probe labels is common
refinement. Different probe names producing the same partition are equivalent
for this task; retain the lowest-cost representative. Positive integer costs
are additive acquisition costs supplied by the caller.

Search the finite partition graph by increasing cumulative cost. Each edge
adds a probe refinement. A state is successful when **both** false counts
are zero; if identification is also requested, each realizable (row,label)
must arise from at most one source candidate. Dijkstra with a feasible upper
bound certifies a least-cost solution. A greedy feasible solution is only an
upper bound. Budget exhaustion is reported as feasible-not-certified-optimal
or unresolved, not optimal. Probe-bank insufficiency is either a monotone
obstruction surviving the full bank, or exhaustive partition search.

The model never fabricates a reading. Selected probe values must actually be
retained on the generating local observations. It is exact relative to the
supplied finite candidate universe; it does not establish completeness of
any inferred source model or a polynomial-time bound.

## 3. Independent transfer to actual integral deck actions

Source: H-INFINITY-DECK-INTEGRAL-ACTIONS.json (Git blob
ee5acdb250bf5822d31fc89c07579bbf93a56cfc). The sixteen 35×35 integral
matrices are stored as exact decimal strings and represent the marked deck
action. The replay checks all 256 integer products A_x A_y = A_(x xor y);
independent GF(2) row elimination checks the following observations.

For each of the 16 actions use the five coordinates
rank_F2(A_d - A_i), for i = 0,1,2,4,8. The last four anchors are the four
rank-10 differences from the identity, discovered from the source.

There are 12 distinct full rank profiles. Five deck actions (7,11,13,14,15)
share the all-16 profile. The rank profiles alone cannot identify deck actions.

| Available scopes | Genuine profiles | Unlabelled false | Minimum retained binary entries for strict gluing |
|---|---:|---:|---:|
| All pairs | 12 | 10 | 2 |
| All triples | 12 | 10 | 1 |
| All quadruples | 12 | 1 | 1 |

The false profile (10,16,16,16,16) has every proper maximal projection
realized, by actions 8,4,2,1 and the five all-16 actions respectively,
but no full source action matches it.

Probe bank: all 1225 matrix entries reduced modulo 2, each cost one.
804 entries are nonconstant; these give 264 distinct nontrivial partitions
(up to complement). All 1225 single-entry probes were independently checked:
at least two false pairwise profiles remain under any single bit, so two
are necessary for closure. The exact selected pair is (0,4),(4,15), using
zero-based row/column indexing. It leaves **zero** false rows and zero false
labelled rows, but genuine ambiguity remains.

For joint strict gluing and source identification, the selected three entries
are (0,0),(0,15),(1,25). Along with the complete **five-rank observation row**
these distinguish all 16 source actions. The five actions sharing one full
rank profile prove a two-bit lower bound (four labels cannot identify five
candidates); three bits suffice. No claim that three bits identify sixteen
actions by themselves is made. Costs exclude acquiring the existing rank
observations; it is a minimum over the named additional entry bank only.

This is transfer to the existing integral rank-35 deck-action model, not a
new proof of the entire H group or general cohomology comparison.

## 4. Other independent controls

* The (17,19,23) prime-conic problem is now an input to the same general
  compiler: 240 true, 432 false; one retained mod-5 projective probe closes it,
  independently replayed via the original prime-specific implementation.
* Unequal covering scopes and nonuniform costs compared to exhaustive
  measurement-subset enumeration.
* Complete finite bank with no separating probe gives an obstruction, not
  a fictitious unique result. State budget exhaustion is not promoted to
  optimality. Already retained probes are accounted for without new cost.
* Direct independent Cartesian joins check labelled as well as unlabelled
  closure, and all source action entries are used without synthetic insertion.

## 5. Sextant integration

- `h_constraint_compiler.compile_finite_fibres`: exact finite scope constraints
  beside the pre-existing polynomial compiler.
- `h_active_measurement.recommend_fibre_measurements`: exact costed partition
  refinement beside the existing word-based measurement advisor.
- `h_observe.discover_structure`: new typed route `finite_fibres`.
- `PYTHONPATH=src python -m pacland.sextant h demo fibre-gluing` (small control).
- `PYTHONPATH=src python -m pacland.sextant h demo deck-gluing` (actual deck source).
- `echo '{"arity":2,"identify":false}' | PYTHONPATH=src python -m pacland.sextant h deck-gluing -`
- `python scripts/h-reconstruction/verify_fibre_gluing.py`: exact replay with
  raw integral products and independent row ranks, direct joins and optimality.
- `fibre-gluing.json`: exact costs, choices, false-profile witness and control cases.

Next: compile finite integral marking / tensor transporter candidates and
observable products into this interface, using measured source data with
explicit completeness and unresolved stabilizer boundaries.
