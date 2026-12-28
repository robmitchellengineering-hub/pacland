# Recovering a conversion network from decimal columns

28 December 2026 · [Frozen protocol](NETWORK-PROTOCOL.md) ·
[Running the commands](../../../../docs/H-OPERATIONS.md)

The experiment uses the H planner and symbolic elimination on data
external to PACLAND. Given a complete ratio table with the labels replaced
by numbers, the program recovered the endpoints of all 56 conversions and
a square relation between two disjoint edges. The [learner](../../../../src/pacland/h_network.py)
and reading schedules were fixed at
[0331e567](https://github.com/robmitchellengineering-hub/pacland/commit/0331e5676ea8a961b0fdfabca6059daacc3db356)
before scoring the two later editions. The historical test was retrospective.
The learner had a structural assumption and access to other editions of
the same conversion system.

## Scores

| Target | Inputs | Withheld intervals overlapping | Copying 2014 intervals | Widest predicted interval, ppb | Jointly feasible |
| --- | ---: | ---: | ---: | ---: | --- |
| 2018 | 7 | 49 / 49 | 3 / 49 | 1.761 | yes |
| 2018 | 6 | 50 / 50 | 4 / 50 | 2.969 | yes |
| 2022 | 7 | 49 / 49 | 3 / 49 | 1.761 | yes |
| 2022 | 6 | 50 / 50 | 4 / 50 | 2.969 | yes |

Width is upper bound divided by lower bound minus one, in parts per
billion. An overlap compares two intervals, not two identical decimal
strings. Joint feasibility requires a single set of node scales satisfying
every printed interval and every selected equation at once. The two plans
reuse most of the same entries. These counts must not be added and reported
as independent predictions. Copying the last training edition is a simple
persistence control, not an optimized physics model.

## Where the square comes from

Write $r_{uv}=s_v/s_u$ for the numerical conversion factor from u to v.
Here the $s$ are positive, and the labels denote directed edges. After
removing reciprocal duplicates, there are 28 representative edges.
The solver found 57 signed products of three representatives compatible
with one across all training editions. Exactly 56 products were triangles.
The surplus equation on **label numbers** was

~~~math
r_{20}r_{42}=r_{28}.
~~~

The path using edges 20, 28 and 42 has the same endpoints as edge 46,
so $r_{46}=r_{20}r_{28}r_{42}=r_{28}^2$. This follows before attaching
names. The [name check](verify_network.py) recovers the following reading.

| Label | From | To | Known conversion in the indicated units |
| ---: | --- | --- | --- |
| 20 | kg | inverse metre | c/h |
| 28 | inverse metre | Hz | c |
| 42 | Hz | J | h |
| 46 | kg | J | c² |

Thus the extra identity recovers the existing mass–energy conversion
factor in the chosen units. The NIST table derives the factors from shared
physical definitions. The result does not derive relativity from unrelated
measurements. The special numerical equality can fail when units change.

For example, in the 2022 six-reading run label 28 is withheld.
Its recipe is $r_3 r_4 r_{17}/r_1$. The resulting interval lies inside
[299792457.771, 299792458.154]. The only integer it contains is 299792458.
Integrality is additional knowledge. The program returns the rational
bounds and does not round every prediction to an integer.

## Why the reconstruction works on these tables

1. **Reciprocal edges.** Use positive closed intervals. An exact terminating
   decimal is a singleton. For an ordinary decimal take half a last-place
   unit on either side. For an ellipsis take the printed prefix through
   one last-place unit above it. Check reciprocal overlap in every training
   table. Each edge has a unique partner. Intersect both descriptions of
   each representative, then test all sign choices of three distinct
   representatives up to simultaneous inversion.
2. **Incidence.** In a complete graph on n vertices every edge belongs
   to n−2 triangles. Two incident edges belong to exactly one common
   triangle. With one excess triple, every edge in that triple must have
   excess incidence. Exactly one triple qualifies here. For adjacent
   edges ab and ac, their common neighbours are bc and the other edges
   through a. Removing bc and restoring ab and ac yields the star of a.
   The code checks all stars, unique endpoints for every pair, orientation
   consistency around each triangle and the number of triangles. Choice
   of direction of the first edge leaves the global reversal convention.
3. **Degrees of freedom.** In logarithms the eight node scales have a
   common additive gauge. This gives seven independent variables. The
   surplus equation has a nonzero boundary on the nodes, reducing that
   count to six. Each full scalar ratio gives one linear constraint.
   These counts are lower bounds for recovery of arbitrary exact positive
   scales in the selected model. The [H planner](../../../../src/pacland/h_discovery.py)
   reaches both bounds. Elimination runs on formal exponent vectors.
   Substituting them back makes every active equation an identity in
   the inputs. Each reading occurs once with its net exponent, avoiding
   spurious interval widening from repeated use. These are conditional
   formulas. Independently supplied exact constants or a different model
   can change the count.
4. **Joint feasibility.** For each ratio range [l,h], impose the upper
   bound h on v/u and 1/l on u/v. Multiplicative shortest paths compute
   all implied upper bounds. A cycle product below one is a contradiction.
   Taking logs converts this to ordinary difference constraints, so the
   absence of a negative cycle suffices. The code compares rational
   products directly.
5. **One additional equation.** In log coordinates its boundary gives
   a balanced integer linear form L on node potentials. Maximizing L
   under the difference constraints has the dual of transporting unit
   supplies from negative to positive nodes. The incidence matrix is
   totally unimodular, so an integral optimum exists when bounded.
   Drop nonnegative cycles and replace paths by shortest paths. At most
   three units remain, so all matchings can be enumerated. A missing
   finite matching means that direction is unbounded. Test both L and
   −L. If neither maximum is negative then convexity gives a simultaneous
   solution with L = 0. This check matters even when all marginal
   intervals overlap.

The learner deliberately rejects nonunique reciprocal matches, unsupported
triangle counts, inconsistent orientations and schedules it cannot
certify. Finite rounding data can suggest additional identities. The
default uses only structural triangles. Opt in to the surplus rule
separately.

## Fault controls

The [audit](../../../../src/pacland/h_network_audit.py) removes readings
from a copy while infeasibility persists. It then tests every single
deletion in that irreducible conflict against the original full table.
A deletion outside the conflict leaves that conflict intact. The list of
single-deletion repairs is therefore exhaustive. A conflict is minimal
under inclusion, and its size need not be the smallest possible.

* In the 2022 table each of 56 separate synthetic factor-of-ten errors
  gave exactly the altered label as the sole successful deletion.
* The demo changes 299792458 to 299792459 in a copy. The audit returns
  only label 28.
* Scaling all kilogram conversions by ten in one direction and by one
  tenth in the other preserves every ordinary conversion. It violates
  the augmented model. No single deletion suffices. A model mismatch
  can therefore look different from one isolated transcription error.
* The [regression tests](../../../../tests/test_h_network.py) also cover
  multiple candidate deletions, two faults, an unrelated four-node
  example, validation isolation and a joint contradiction despite every
  marginal interval overlapping.

## Sources and reproduction

The [extractor](export_codata.py) reads the printed relationship values
from the CODATA tables in SciPy 1.17.0, module `scipy.constants._codata`.
The committed [training](../../../../docs/examples/h-codata-train.json)
and [test](../../../../docs/examples/h-codata-test.json) snapshots preserve
decimal places, ellipses and exact terminating values. The names are
aligned across years then shuffled using seed 813. The learner receives
no unit names. The archive uses the adjustment years, not release dates.
Only re-export requires SciPy. See the [NIST version history](https://physics.nist.gov/cuu/Reference/versioncon.shtml)
and the [2018](https://physics.nist.gov/cuu/pdf/factors_2018.pdf) and
[2022](https://physics.nist.gov/cuu/pdf/factors_2022.pdf) energy equivalents.
Rounding ranges describe printed central values. They are not confidence
intervals for true physical quantities and do not model CODATA covariances.

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo network
python3 -m pacland.sextant h demo network-audit
python3 -m pacland.sextant verify h-network
python3 scripts/h-reconstruction/results/deck-prime-bridge/verify_network.py --json
~~~

The experiment establishes a finite application of the planner and
elimination engine. It neither measures the H exchange rows or order
nor establishes the universal H object. The replay is Python with
exact rational arithmetic. No Lean proof is claimed.
