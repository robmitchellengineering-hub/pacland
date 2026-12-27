# Working with H in Sextant

Use this from a PACLAND checkout with Python 3.10+, the project dependencies
including SymPy, and assertions enabled. The path calculations use the scripts
and certificates in the repository. Keep them alongside the source tree.

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo recover
python3 -m pacland.sextant h demo identify
python3 -m pacland.sextant h demo compare
~~~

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
