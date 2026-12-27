# Recovery from seven signed word readings

28 December 2026 · Exact marked group representations · Paper proof with executable checks

## Result

The same labels **1, 4, 6, 7, 11, 20, 26** generate each of the five
presentations −1, 0, 2, 8 and 10. Given the images of these seven labels
in one marked presentation, the defining relations determine the other
18 images. [The certified changes of presentation](README.md) then give
all 25 generator images in each of the other four markings.

This is a statement about reconstructing a homomorphism out of a specified
group. It gives no identification of an arbitrary source from seven
unlabelled measurements. A reading here means an exact signed group
element, with consistent generator labels, order, normalization and frame.
A trace, a sign bit, an axis, or a projective class alone does not meet
that requirement. The implementation handles integer quaternion numerators
q representing q/√N(q) in SU(2). Positive scale is immaterial. Negating a
numerator changes its reading.

## Why seven suffice and fewer cannot guarantee recovery

For each of the 36 tree-collapsed faces, check whether exactly one letter
occurrence is unknown. Cyclically rotate that letter to the front. For
a face g W=1 set g=W⁻¹. For g⁻¹ W=1 set g=W. Each substitution uses
only known labels and their inverses. In all five presentations this
eliminates 18 distinct unknowns from the same initial seven labels.
[The checker](verify_recover_h.py) verifies that every recipe is a cyclic
rotation of a face or its inverse and that every dependency has already
been established. This part works in any target group.

After reconstruction the command checks the relations, transports to
presentation 0 by precomposition with the forward word map, and pulls
back to each target by its backward map. It verifies both the round trips
and all 180 faces. With exact readings these checks decide existence as
well as uniqueness. If the computed assignment fails a face, no assignment
with those seven exact readings satisfies the presentation.

Each binary exponent matrix has 25 columns and rank 18. Consequently
there are 2⁷ homomorphisms to the central signs {±1}. This proves the
minimum number of group generators is seven. For any fixed SU(2)
representation the 128 central twists are distinct. On a single fixed
word they give at most two values. Six word evaluations cannot separate
them, even with adaptive word selection in the error-free case.
Additional assumptions such as equivariance can reduce the required
information. This lower bound is for arbitrary signed representations.

## Redundancy for exact symbol errors

All plans start with the seven individual generators. Read the following
extra products **independently** in the stated order. Recomputing them
from a possibly corrupted seed array supplies no evidence against an error.

| Mode | Total | Extra readings | Guarantee |
| --- | ---: | --- | --- |
| exact | 7 | none | Recovery on clean data |
| detect | 8 | one product [1,4,6,7,11,20,26] | Reject any one wrong reading |
| correct | 11 | first four products below | Correct any one wrong reading |
| guarded | 12 | all five products below | Correct any one and reject any two |

| Key | Ordered word in correct and guarded modes |
| --- | --- |
| check1 | [7,4,1,11] |
| check2 | [1,20,6,7] |
| check3 | [4,26,6,7] |
| check4 | [20,26,11] |
| check5 | [4,1,20,6,26,11] |

A fault replaces one complete reading by a different group element.
Changing a positive scale alone has no effect. An absent reading is reported
as missing. No numerical tolerance, independence of random noise or
approximate equality is assumed. Beyond the stated error radius a wrong
assignment can be consistent. In particular a sign flip on one of the
seven seeds always extends to some central twist, since the seven seed
rows complete the binary relation matrix to full rank.

### Distance proof allowing noncommuting inputs

Treat each check as an equation between the ordered product and a further
coordinate representing its measured output. If two valid measurement
vectors differ in exactly one position in a check equation, cancellation
contradicts the equation. For detect the sole equation contains all
eight positions. For correct the seven data columns have four-bit incidence
masks 3,5,6,7,9,10,12, taking check1 as the low bit. The four check output
columns are the four unit masks. They are nonzero and distinct, so every
one- or two-position difference meets some equation exactly once.
Distance is at least three.

For guarded, the fifth row makes the seven data masks 19,21,22,7,25,26,28.
The five check positions again have unit masks. For three differences
the singleton argument covers all but seven triples. In each exception
there is an equation containing the entire triple and a second equation
containing exactly two of it. The two common factors occur consecutively
in the same order in both equations. Cancel unchanged factors in the
second equation to see that the two-factor product is unchanged. In the
first equation only the third factor could then have changed, which is
impossible. The checker exhausts all supports of size at most three and
verifies the ordered adjacency for all seven exceptions. This proves
distance at least four without commuting any factors.

A single substitution violates precisely its incident checks. Their
indices locate the bad position. For a corrupted factor x in the product
A x B = q the replacement is A⁻¹ q B⁻¹. For a corrupted check output
recompute the product. Require that the candidate differs at exactly the
reported position and satisfies the entire presentation. At distance
four a vector with exactly two errors cannot lie within distance one
of any valid vector. This proves rejection in guarded mode.

### Fixed-layout lower bounds

On the 128 sign twists, any fixed list of n words gives a binary code
of length n. Detecting one error requires distance two, hence deleting
one coordinate must still leave at least seven bits. For one correction
the radius-one balls must be disjoint, requiring 128(1+n) ≤ 2ⁿ. This
fails at n=10 and below. For simultaneous single correction and double
rejection the distance must be at least four, since distance three would
produce an input at distance one from one vector and two from another.
Puncturing one coordinate leaves distance at least three, requiring
n−1 ≥ 11. The four layouts attain their bounds for fixed word probes.

## What was withheld

The checker gives the reconstruction function exactly seven seed images
from one presentation and no archived answers. It compares the 18 remaining
images in that presentation and 100 in the other four against
[the existing archive](flat_holonomy.json). All 118 match from each start.
The 590 comparisons reuse a shared calibration across five runs. They are
internal consistency tests, not independent observations of nature.

Separately, the checker constructs other representations by multiplying
raw tree edges at slopes 3, −2 and 7 after a change of frame. In a further
40 reproducible trials it varies the slope, conjugates the coordinates,
applies a binary sign twist and injects a noncentral substitution into
one guarded reading. Each trial must locate the fault and recover every
generator. Across the five archive starts the fault suite also tests 40
single detections, 115 single corrections and 330 double rejections.

The optional CLI validation object stays outside the reconstruction worker.
A mismatch is returned as a contradiction with the frozen predictions.
Validation is only a meaningful holdout when the values were genuinely
withheld by the caller. The optional analysis stage compares the completed
image against the slope-2 equivariant lifts and tries to factor predicted
quaternions in the three squared axes. A quaternion match alone does not
prove equality of paths in the source group.

## Replay

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo recover
python3 -m pacland.sextant verify h-seven-readings
python3 -m unittest discover -s tests -p 'test_h_recover.py'
~~~

See [the operations guide](../../../../docs/H-OPERATIONS.md) for input
examples and [the implementation](recover_h.py) for the elimination and
transport steps. No new Lean verification is claimed.
