# Working with H in Sextant

[Prime observations and joint reconstruction](research/prime-observations/README.md) · 29 December 2026. Run `PYTHONPATH=src python3 -m pacland.sextant h demo prime-triple` for the 17, 19, 23 obstruction and `h demo prime-tags` for its minimum shape labelling. The finite replays cover special primes, the graph at 23, twin pairs and triple consistency.

Use this from a PACLAND checkout with Python 3.10+, the project dependencies
including SymPy, and assertions enabled. The path calculations use the scripts
and certificates in the repository. Keep them alongside the source tree.

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo recover
python3 -m pacland.sextant h demo identify
python3 -m pacland.sextant h demo compare
~~~

## Predict sparse additive data and check level differences

~~~sh
python3 -m pacland.sextant h demo circuits
python3 -m pacland.sextant h demo balance
python3 -m pacland.sextant verify h-xray
~~~

The first demo learns numerical relations from experimental spectra
and deliberately shows the withheld Dy L2M5 miss. The second checks
all eligible Dy readings against the level model. The [trial report](../scripts/h-reconstruction/results/deck-prime-bridge/XRAY-RESULT.md)
distinguishes the original score from that later diagnostic.

For a new problem use `h circuits -` or pass a JSON file. The following
example learns a sum, then predicts a missing value.

~~~json
{
  "examples": [
    {"a":"13(0)","b":"30(0)","c":"43(1)"},
    {"a":"45(0)","b":"19(0)","c":"64(1)"},
    {"a":"22(0)","b":"51(0)","c":"73(1)"},
    {"a":"12(0)","b":"37(0)","c":"49(1)"}
  ],
  "available":["a","b","c"],
  "observed":{"a":"10(1)","b":"50(1)"},
  "validation":{"c":"61(1)"}
}
~~~

* Use common labels and units. `"12.40(15)"` means 12.40 with radius
  0.15. Missing training entries can be omitted. The search covers
  sums with coefficients ±1 on three or four distinct columns, up to
  40 columns with sufficient training support. Defaults are
  `min_support=4` and `multiple=3`.
* Supply the target label list as `available` without its readings first.
  The routine returns `measure`, `recipes` and unsupported `excluded`
  labels. The plan minimizes the number of coordinate readings given
  the learned linear equations. The equations themselves are hypotheses.
* Supply requested readings in `observed`. Optional `validation` is
  limited to predicted entries. A complete prediction can fail validation.
  Each radius is propagated by absolute coefficients. No probabilistic
  confidence level is implied.

For a known difference graph use `h balance -` with, for example,

~~~json
{
  "endpoints":{"x":["A","B"],"y":["B","C"],"z":["A","C"]},
  "table":{"x":"5(1)","y":"3(1)"},
  "multiple":1,
  "query":"z"
}
~~~

The order of each pair means first level minus second. The example
returns the tight interval [6,10]. A null range means the endpoints
are disconnected. Omit `query` and include `"z":"12(0)"` in `table`
to obtain a contradictory cycle. If no single deletion restores
compatibility the solver lists all successful pairs. This diagnostic
does not modify the readings.

## Recover a ratio network and find bad readings

~~~sh
python3 -m pacland.sextant h network docs/examples/h-codata-train.json
python3 -m pacland.sextant h demo network
python3 -m pacland.sextant h demo network-audit
python3 -m pacland.sextant verify h-network
~~~

The first command learns a seven-reading plan. The second demonstrates the
optional six-reading plan on the 2022 energy table. The third locates a
one-digit transcription error in a copy. See the [protocol, results and
limitations](../scripts/h-reconstruction/results/deck-prime-bridge/NETWORK-RESULT.md).
The two commands also accept JSON files or stdin. Reuse a demo's `input`
object to start.

**For your own tables** use one column per directed conversion between
every distinct pair of 4 to 12 nodes. Keep the same numerical column
identifiers across tables. The solver infers endpoints and direction up
to renaming and simultaneous reversal. Use `h discover` for more general
group equations.

1. Put one or more complete training tables in `examples`. Each table is
   keyed by consecutive strings from `"1"` to `"n(n-1)"` using the actual
   numerical count. Supply positive decimal strings. `"1.20"` means
   rounded to the nearest hundredth, `"1.20..."` truncated and `"=1.20"`
   exact. Preserve trailing zeroes. Scientific notation such as
   `"1.20...e-5"` works. The bounds account for printing precision alone.
2. Run `h network` without target data. Inspect `measure`, `arcs`,
   `extra` and `candidate_powers`. By default the plan uses only the
   network. Switch on `"use_extra":true` to assume the additional
   equation transfers. This changes the requested labels. The learner
   rejects ambiguous pairings and supports at most one surplus triple.
3. Add `observed` with the requested values in a new table. Predictions
   are inclusive pairs of exact rational bounds. A recipe entry
   `[i,k]` means raise reading i to exponent k and multiply it into the
   result. With partial readings only computable labels are returned.
4. Optionally add disjoint `validation` values. Read `validation.status`
   for compatibility. Top-level `complete` only means the requested
   readings were provided. A failed joint check can expose a contradiction
   even if all the individual bounds overlap.
5. To diagnose an existing table, run `h network-audit` with `examples`,
   `table` and optional `use_extra`. Any subset of columns can be audited.
   On failure `conflict` gives one inconsistent subset and
   `single_deletions` lists all single removals that restore consistency.
   An empty list means no one deletion suffices. Check the model and
   units before changing data. The command never edits the input.

## Learn relations and predict new values

~~~sh
python3 -m pacland.sextant h demo discover
python3 -m pacland.sextant h discover docs/examples/h-transfer.json
~~~

The first command uses three complete examples of affine maps to learn
equations. It predicts three missing maps in a fourth example. The
[second input](examples/h-transfer.json) learns equations from quaternion
values and a parity character. Seven observed permutations then predict
18 others. Remove `binary_characters` to see the failed control. The
unfiltered rules contradict the observed values after propagation.

For a new problem, copy a demo's `input` object. Use the same label
meanings across all examples and the new target.

* Set `labels` to distinct positive integers. Tables use the corresponding
  string keys. Supply complete tables in `examples`, explicit signed words
  in `relations`, or both. A word asserts that the ordered product equals
  the identity. Negative labels denote inverses. Each absolute label can
  occur once per word. Products act on the rightmost argument first.
* Choose `kind` for the target. An affine value `[a,b]` means x ↦ ax+b,
  with nonzero a. Use integers or quoted fractions. A permutation lists
  the zero-based images and requires `size`. A quaternion is a signed,
  nonzero integer numerator in scalar-first order. For different training
  and target types, set `training_kind` and, for permutations, `training_size`.
* Optionally supply `binary_characters`, each a complete assignment of a
  bit per label. Use a known additive invariant modulo two. A failed
  character excludes a learned rule or rejects an explicit rule.
* Omit `observed` to get an initial plan. Then supply any known target
  values there and rerun. `plan.measure` suggests remaining direct
  readings. `derivation` records the recipe and one-based relation number
  for each prediction. `validation` is a disjoint target table used only
  for scoring. A complete prediction can still fail validation.
* Learning checks lengths 2 through `max_length` (default 4, maximum 4).
  More than 200,000 product matches aborts the search. Refine the
  examples or restrict the label set. `search_budget` bounds planning
  states (default 2,000). `minimum_for_elimination` only concerns repeated
  steps with one unknown in a relation. The binary basis describes
  parity freedoms. Interpreting these as actual sign flips requires a
  central involution in the target.

Rules learned from examples require independent checks. The
[certificate for these five markings](../scripts/h-reconstruction/results/deck-prime-bridge/RELATION-DISCOVERY.md)
does not certify other tables.

## Try six readings and a sign

~~~sh
echo '{"presentation":0}' | python3 -m pacland.sextant h six -
python3 -m pacland.sextant h demo six
~~~

The first command gives the required labels. They vary by presentation.
Place all six full signed quaternion numerators in `readings`. Use the
same fixed frame and label convention throughout. Omit `trace` initially.

* For `ambiguous`, inspect the two alternatives on the three unresolved
  labels. Measure the sign of the scalar part of the ordered product
  `trace_word` independently. Resubmit the same readings with, for
  example, `"trace":{"word":[5],"sign":-1}`. The sign can be −1, 0 or 1.
  A zero trace cannot distinguish opposite completions.
* For `more_data_needed`, supply the full quaternion for
  `full_reading_label` in `seventh` alongside the original six. This also
  works instead of measuring a trace in the ambiguous case.
* For `inconsistent`, check the frame, labels and readings. This mode
  assumes exact values. Use the guarded schedule below for error handling.
* On recovery the solver checks all 180 faces. Set `all_images` to true
  to return all five tables. The default returns only the starting table.

The seventh observation is essential. In the five archived cases only
one bit of it is needed. These six labels differ from the common
seven-label schedule below.

## Reconstruct the five marked representations

Choose **one** starting presentation from −1, 0, 2, 8 or 10. Supply
exact signed quaternion numerators for labels 1, 4, 6, 7, 11, 20 and 26
in the same frame. The labels are common to all five presentations.
Their values depend on the starting presentation. The command recovers
the other 18, transports the assignment to the four other markings and
checks 180 relations. [See the proof and error guarantees](../scripts/h-reconstruction/results/deck-prime-bridge/SEVEN-READING-RECOVERY.md).

Request an empty measurement plan before collecting readings.

~~~sh
echo '{"presentation":0,"mode":"guarded"}' | python3 -m pacland.sextant h recover -
~~~

The result lists `measurement_words`, missing keys and the next key.
Each check must be independently read from its listed **ordered word**.
Computing a check from the same potentially erroneous readings removes
the redundancy. Choose the mode before collecting data.

| Mode | Readings | Promise for exact group values |
| --- | ---: | --- |
| exact | 7 | Reconstruct when every reading is correct |
| detect | 8 | Reject a single wrong reading |
| correct | 11 | Recover from one wrong reading |
| guarded | 12 | Recover from one wrong reading and reject two |

Use four integers for each nonzero numerator. Positive rescaling is
allowed. A minus sign changes the group element. These guarantees cover
whole-reading errors within the stated limits. They do not cover
floating-point noise or a mistaken shared coordinate frame.

This example predicts a word in another presentation. The optional
validation reading is scored after prediction and never sent to the
reconstruction worker.

~~~sh
python3 -m pacland.sextant h recover - <<'JSON'
{
  "presentation":0,
  "readings":{
    "1":[-1,2,-2,2], "4":[595,354,174,-354], "6":[31,50,10,14],
    "7":[9,0,-8,-12], "11":[-7,20,20,16], "20":[9,12,-8,0],
    "26":[47,-38,-10,-2]
  },
  "queries":{"other":{"presentation":10,"word":[19]}},
  "validation":{"other":[25,-4,-8,20]},
  "analyze":true
}
JSON
~~~

Expect `recovered`, the predicted numerator [25,−4,−8,20], and
`validation.status` equal to `matched`. An incorrect validation value gives
`contradicted` without refitting. The `derivation` lists each reconstructed
generator, the one-based face used and the replacement word. Set
`all_images` to true to return every marking. With `analyze` enabled, the
output also lists compatible equivariant slope-2 lifts and any squared-axis
factorizations of predicted quaternions. This is a downstream comparison.

For a worked repair, use the [guarded input](examples/h-guarded.json).

~~~sh
python3 -m pacland.sextant h recover docs/examples/h-guarded.json
~~~

Here label 11 was deliberately replaced by the identity. The expected
`correction.replacement` is [−7,20,20,16]. A second corruption should
give `inconsistent`. The example data is synthetic and calibrated.

## Which signed lift fits my observations?

~~~sh
python3 -m pacland.sextant h demo signs
echo '{"observations":[{"word":[19],"trace_sign":1},{"word":[1],"trace_sign":-1}]}' | python3 -m pacland.sextant h signs -
~~~

These readings are examples. The four equivariant lifts of the slope-2
projective model agree on every squared gate. With a positive signed trace
on generator 19, the reference and `chi5+chi13` remain. Generator 1 then
separates them. A negative trace selects the reference. A positive trace
selects `chi5+chi13`. [The proof and all four sign pairs](../scripts/h-reconstruction/results/deck-prime-bridge/GATE-SIGN-ACTION.md)
explain exactly which symmetry assumption is used.

* Supply `observations` as a list. Each entry contains a presentation-0
  `word` and either `trace_sign` (−1, 0, 1) or `quaternion` (a signed
  integer numerator in the reference frame). A trace sign is invariant
  under conjugation. An unsigned rotation alone gives no sign.
* Optional `probe` is another presentation word whose predictions you
  want to inspect. The output includes survivors, a minimum list of
  additional independent generator signs, and the next predicted outcomes.
* Set `equivariant` to false to start from all 128 twists. In this mode
  the additional hexadecimal labels encode the bits flipped relative to
  the reference, with bit zero on the first generator in `mask_bit_order`.
  Inconsistency is reported if no lift fits the readings.

## Evaluate the filtered action in squared gate coordinates

~~~sh
python3 -m pacland.sextant h demo gate-action
echo '{"degree":4,"axis":"I","word":[26]}' | python3 -m pacland.sextant h gate-action -
~~~

I,J,K are the logarithms of the three based paths [21,−19], [−12,24],
[11,15]. `gate-action` returns the nonzero rational tensor coefficients
of [C,I], [C,J], [C,K], optionally restricted to one axis, through
degree 1–7. If you supply a presentation-0 word it also returns its
rightmost C power and the expansion exp(L)−1 in these coordinates.
The original `action` and `gates` commands retain their X,Y,Z conventions.
For example the J path has C power 2 in the old chart and 0 in the new.

## Norm-five gate calculations

~~~sh
python3 -m pacland.sextant h demo gate
python3 -m pacland.sextant h demo gates
echo '{"quaternion":[113,-384,384,288],"degree":2}' | python3 -m pacland.sextant h gates -
~~~

* `gate` takes an odd prime p other than 5 through 1,000,000. The [mod-20
  law](../scripts/h-reconstruction/results/deck-prime-bridge/GOLDEN-GATE-MOD20.md)
  predicts the quartic symbol and defect parity. Direct iteration supplies the
  full projective order and its value after squaring.
* `gates` evaluates a word in the [three squared axes](../scripts/h-reconstruction/results/deck-prime-bridge/SQUARED-GATE-PATHS.md)
  or decodes a nonzero integer quaternion numerator. Signed letters 1, 2, 3
  refer to squared i, j, k gates. Here they are distinct from presentation
  labels. The inverse example returns [1,2,−1,−2], the based path, and
  filtered coordinates in the original X,Y,Z chart. For a negative central
  sign the reported path realizes the opposite quaternion. The result then
  says `projective_only`. An outside result concerns this subgroup alone.

## Which path fits my readings?

Three candidates are the forward path [10,12,14], the reverse ordering
[14,12,10] and the empty path. Given deck value 8, Sextant discards the empty
path. It computes the following projections using presentation 0.

| Reading | Forward | Reverse ordering |
| --- | --- | --- |
| Deck | 8 | 8 |
| Reduced free product | [3] | [3] |
| Slope 2 | [3,6,6,2] | [3,6,6,2] |
| Slope 3 | [98,−18,54,39] | [98,54,−18,39] |

Only slope 3 separates the remaining paths among these four projections.
For a simulated second reading, run the following command.

~~~sh
python3 -m pacland.sextant h identify - <<'JSON'
{"words":{"forward":[10,12,14],"reverse":[14,12,10],"empty":[]},
 "observed":{"deck":8,"slope_3":[98,-18,54,39]}}
JSON
~~~

The result is unique within this list, with survivor `forward`. When using
measured data supply the actual readings in the same coordinates. A suggested
projection may be unavailable to your instrument. With conflicting readings
the result is `inconsistent`. With several survivors and no remaining separating
projection it is `indistinguishable`. Neither result establishes a universal claim.

To check the paths directly, `demo compare` also finds a degree-two difference
in the rational filtered model. Its first tensor is −2XZ + 2YZ + 2ZX − 2ZY.
Distinct images prove the paths differ. A proof by free cancellation and short
relation moves returns `equal`. If neither test decides the question the answer
is `undetermined`, even when all computed projections agree.

## Inputs and outputs

Run `python3 -m pacland.sextant h demo NAME` for any operation below.
Edit the printed `input` object and pass that object alone in place of the demo
using `python3 -m pacland.sextant h NAME input.json` or use `-` for stdin.
The result is JSON. Invalid inputs and execution errors have exit code 2.
Inconsistent evidence is a successful calculation with its own status.

| Operation | JSON fields | Result |
| --- | --- | --- |
| recover | presentation, mode, readings, queries, validation, analyze, all_images | Measurement plan, corrections, images, predictions and checks |
| signs | optional observations, probe, equivariant | Compatible lifts and additional signed readings |
| gate-action | optional degree, axis, word | Derivation and word evaluation in I,J,K |
| gate | p | Residue prediction, scalar return, squared order and defect |
| gates | word or quaternion, optional degree | Reduced squared-axis word, presentation path and filtered evaluation |
| identify | words (name to path), optional observed | Predictions, survivors, ranked projections and outcomes |
| compare | left, right, optional degree | Equality evidence or separating images, leading filtered difference |
| action | optional degree, optional axis X, Y or Z | Nonzero rational tensor coefficients of D through that degree |
| scan | rows of four identifiers in small, large, large, small order | Three-row witnesses and swap warnings |
| order | permutation as zero-based images of 0,1,… | Cycles, exact order and orders after powers 112, 84 and 48 |
| solve | M, b, optional named targets and probes | Solutions, determined properties, counterexamples and next rows |
| choose | candidates mapping names to predictions, optional observed | Surviving candidates and ranked observations |
| boolean | n, degree, samples and optional queries | Boolean polynomial and predictions, missing probes or failed checks |

### Mathematical conventions

* A path is an array of signed generator labels 1–28, excluding 3, 8, 23.
  Negative labels mean inverse. The empty array is the identity. Reading keys
  are `deck` (0–15), `free_product` (reduced letters 0–3), `slope_2` and
  `slope_3` (primitive signed integer quaternions in scalar, i, j, k order).
* The action uses C,X,Y,Z = logarithms of 19,26,27,28. D(g) = [C,g] on
  the completed free ideal. The CLI accepts degree 1–7, default 3. Coefficients
  are strings and omitted terms are zero within the truncation. Tensor words
  denote associative products. Each run checks the 36 relators. Degree 7
  produces thousands of terms. Redirect output to a file for reuse.
  See [the paper argument](../scripts/h-reconstruction/results/deck-prime-bridge/ALL-ORDER-ACTION.md)
  and [the cubic test](../scripts/h-reconstruction/results/deck-prime-bridge/NON-INNER-DERIVATION.md).
* The two observation tools process supplied data. An absent pattern in
  partial rows does not rule out a completion. The order of an action is the
  least common multiple of its cycle lengths. The order demo uses synthetic
  cycles of lengths 4 and 3. A match to 12 or 14 alone cannot identify the
  source or prove an independent marking. Preserve provenance, the definition
  of the move, and the domain alongside the readings.
* The last three operations apply more widely when a problem has the
  required model. For Mc=b use integers or quoted fractions. The demo finds
  the total 13 despite ambiguity in individual coordinates. Row weights
  certify the answer. Two solutions give differences 10 and 8, so measuring
  the first coordinate would resolve that target. The probe plan is greedy.
* For `choose` give every candidate the same probe keys and scalar values
  (integers, strings or booleans). Ranking minimizes the worst surviving
  count and then expected survivors under a uniform prior. For `boolean`
  map n-bit strings to 0 or 1. Supply every string of weight at most the
  degree bound. Extra samples test the assumption. Predictions require this
  bound, with n ≤ 128 and at most 16,384 design coefficients.

## Use from Python

~~~python
from pacland.h_tools import run

print(run("solve", {"M":[[1,1]], "b":[10],
                    "targets":{"sum":[1,1], "gap":[1,-1]},
                    "probes":{"first":[1,0]}}))
print(run("compare", {"left":[17,19], "right":[19,17]}))
~~~

## Replay

~~~sh
PYTHONPATH=src python3 -m unittest discover -s tests -p 'test_h_tools.py'
PYTHONPATH=src python3 -m pacland.sextant verify h-non-inner-derivation
~~~

These operations concern the [specified models](research/H-RECONSTRUCTION-CURRENT-STATE.md).
Recovering an arbitrary source from finite observations remains open. The
examples do not provide the independent three-row or order measurements.

## Signed heat moments, differential normalization and trace surfaces (1 Jan)
```sh
python3 -m pacland.sextant h demo heat-moments
python3 -m pacland.sextant h demo normalized-jets
python3 -m pacland.sextant h demo surface-weights
python3 -m pacland.sextant verify h-heat-moments
python3 -m pacland.sextant verify h-normalized-jets
python3 -m pacland.sextant verify h-wilson-cube-jets
python3 -m pacland.sextant verify h-surface-weights
```
These commands accept explicit source JSON through stdin or a file. Reuse
the demo input shape. Heat moments accepts Hermitian rational returns and
externally bounded entry errors, and gives exact signed preparation
witnesses; all-lag certificates require actual heat moments and exact
flatness. Normalized jets divides common partition-function derivatives
using subset convolution; surface weights glues paired oriented edges
and returns the exact irreducible trace coefficient. For proofs, controls,
scope and the Yang–Mills connection see
[H-HEAT-DIFFERENTIAL-JAN01.md](research/H-HEAT-DIFFERENTIAL-JAN01.md).

## Higher-valence invariant projectors and Wilson word networks (1 Jan)
```sh
python3 -m pacland.sextant h demo intertwiner
python3 -m pacland.sextant h demo spin-network
python3 -O -m pacland.sextant verify h-intertwiners
python3 -O -m pacland.sextant verify h-spin-network
python3 -O -m pacland.sextant verify h-coupled-wilson-jets
```
Projector inputs include signed forward/inverse labelled matrix entries,
built-in defining SU(n) or supplied exact compact-group actions with optional
invariant metric and components. Spin-network contracts defining SU(n)
open/closed signed words, with fixed corner labels for boundary sources.
Character moments are optional intertwiner modes. Exact work limits fail
closed. See [API, proofs and controls](research/H-INTERTWINER-WILSON-JAN01.md).

## Weighted Wilson occupations and finite pair oracle (1 Jan)
```sh
python3 -m pacland.sextant h demo character-channel
python3 -m pacland.sextant h demo wilson-occupations
python3 -m pacland.sextant h demo occupation-tail
python3 -O -m pacland.sextant verify h-wilson-occupations
python3 -O -m pacland.sextant verify h-finite-pair-oracle
```
Defining SU(n) exact character powers via determinant-shift Young diagrams;
center-pruned factorial Taylor networks and common-normalized centered
derivatives; rational positive total-occupation cutoff and derivative
uncertainties. FinitePairOracle supplies explicitly mapped opaque source
pairs to the Mac bridge with coefficient-weighted errors. See
[proof, input contract and scope](research/H-WILSON-OCCUPATIONS-JAN01.md).

## Boundary reconstruction and signed block compression (1 January)
```sh
python3 -m pacland.sextant h demo boundary-block
python3 -m pacland.sextant h boundary-block input.json
python3 -O -m pacland.sextant verify h-boundary-blocks
python3 -O -m pacland.sextant verify h-block-composition
```
Modes project (finite weighted boundary Gram/moments/replica norms),
compress (supplied complex rational Gram data), glue (signed scalar
quadratic residuals), heat-glue (entire preparation bank), compose
(disjoint product interfaces and retained coarse coefficients).
[Mathematics, inputs and verified controls](research/H-BOUNDARY-BLOCKS-JAN01.md).

## Adaptive signed boundary and conditional interface projection (1 Jan)
```sh
python3 -m pacland.sextant h demo adaptive-boundary
python3 -m pacland.sextant h demo conditional-interface
python3 -O -m pacland.sextant verify h-adaptive-boundary
python3 -O -m pacland.sextant verify h-conditional-interface
```
Adaptive relative-slack (vacuum-aware pencil), adaptive (targeted exact
Loewner gains), adaptive-blocks (fixed full-law cutoff penalty). Conditional
measure retains external functions, conditional reconstructs the interface
norm, choose targets the signed outward residual. See
[API, proofs and scope](research/H-ADAPTIVE-INTERFACE-JAN01.md).

## Reflection-cut physical polynomial and derivative bands
```sh
python3 -m pacland.sextant h demo reflection-band
python3 -m pacland.sextant h reflection-band input.json
python3 -O -m pacland.sextant verify h-reflection-band
```
Modes band, rooted-derivative-band, score. Complete boundary degree
and normalized signed projection residual at physical mesh, conditional
rooted RAW marked derivative projection tail, vacuum-centered one-sided
reflection score. See [actual Wilson cut proof and scope](research/H-REFLECTION-PHYSICAL-BAND-JAN01.md).

## Fixed-patch weak-coupling Wilson transfer geometry
```sh
python3 -m pacland.sextant h demo weak-patch
python3 -m pacland.sextant h weak-patch input.json
python3 -O -m pacland.sextant verify h-weak-patch
```
Graph/spanning-tree signed incidence, flatness certificate, exact
curl stiffness bracket, and open-box Gaussian soft-mode bound.
[Fixed-patch theorem and nonuniformity scope](research/H-WEAK-PATCH-JAN01.md).
