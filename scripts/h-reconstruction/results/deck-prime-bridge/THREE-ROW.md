# Three exchange rows distinguish the real parameter

26 December 2026 · [Exact calculation](three_row.py) · [Standalone observation scanner](row_probe.py) · [Family derivation](FLAT-HOLONOMY.md) · [Deck and norm characters](INTRINSIC-DECK.md)

## Test to run on independent data

An unsigned row [x,y,a,v] says xy = av projectively. The first and last symbols belong to the small colour A and the middle two belong to B. Keep one consistent labelling across rows. Look for three distinct A symbols x,u,v and three distinct B symbols y,a,b such that

    u y = a v
    x a = b v
    x b = y u

This pattern forces t=2 within the real edge family below. It needs no numerical prime, height, parity convention, norm measurement, inverse labels or complete table. The three rows can be found under arbitrary independent renamings of the two colours.

The stored example uses [x,u,v,y,a,b] = [0,2,1,10,18,14]. Its input format is

    {"rows":[[2,10,18,1],[0,18,14,1],[0,14,10,2]]}

Run `python3 row_probe.py observations.json` here. The scanner needs only the standard library. Supply only A-by-B observations and use disjoint integer or string IDs. It reports witnesses in the order above. A negative scan of a partial table is inconclusive. The scanner checks the pattern, not the provenance, the family hypotheses or realizability of arbitrary input.

There are 24 witnesses in the stored core. PACLAND's [table](marked_exchanges.json) is generated from its quaternion model. This verifies the comparison internally. No independent operational measurement is claimed.

## Scope and real-parameter proof

Use the fixed tetrahedral rotation action, reversal convention and strict edge equivariance of the flat construction. In its seed order, A comes from 11, B from 1 and 4, and C from 2. Assume respectively 6, 14 and 12 distinct projective labels before adding any directions. These colours correspond to the six-edge, ten-edge and four three-edge classes of [opposition](INTRINSIC-DECK.md). They refer to edge directions, not based group generators.

Each seed and its reverse give distinct directions under those counts. Its scalar and vector parts are therefore nonzero. This puts all four seeds in the finite-slope chart. The Gröbner calculation in flat_holonomy.py applies over the reals and recovers the parameter t. Values 0, 1, −1 and the roots of t²−t−1 either collapse a pair or leave the chart. There is no rationality restriction here.

The two ordered directions x,u are either perpendicular or opposite. The checker verifies that the actual 24 symmetries have orbits of sizes 24 and 6 on these cases. Choose representatives (−21,−15) and (−21,21) as signed edge numbers. Exhaust v among the other four A labels and all ordered distinct y,a,b among the fourteen B labels. The three equations imply

    x x u y = y u v v.

For each equality take all six two-column minors of the quaternion numerators. Their simultaneous vanishing is equivalent to projective equality because neither column vanishes. Compute their polynomial gcd over Q, first for the combined equation and then with each separate row. A gcd of zero imposes no condition. Branches with only excluded factors can be dropped. This leaves one normalized tuple

    (x,u,v,y,a,b) = (−21,−15,21,17,−1,−10).

The first and third rows are identities for every t. They are cyclic or reversed forms of squares 28 and 25 in presentation 0, using one-based indices and identifying equal directions. The middle equality is the sole additional test

    q(−21) q(−1) = q(−10) q(21)   projectively.

Its minors have monic gcd t(t−2)(t+1). The sole admissible value is 2. This is a direction equality. The four symbols in the extra test need not form a composable loop of the original cell complex. It is not an additional relator of G.

## Why the number of exchanges is insufficient

Separately assume a complete A-by-B exchange, meaning that the 84 ordered products are distinct and the reverse products give the identical projective set. Compare the one product for edges 11 and 1 against every possible reverse. None of the 84 polynomial gcds vanishes identically. The real roots of their factors are exhausted by

    t, t−1, t+1, t−2, t−3, t+1/2, t²−3, t²−2t−1, t²−t−1.

The code evaluates the complete product sets in the exact quotient fields. Irreducible quadratic factors test both conjugates because projective identities use rational polynomials. This leaves five real values for this fixed grouping. The earlier [25-pair search](orbit_selection.py) varied the grouping over rational slopes, so its five cases answer a different question.

For a full completion keep A and B fixed, add six directions to C, require all three colours disjoint and closed under inversion without fixed points, and require unique exchange for all three pairs. For each of the five real slopes exactly 24 products in AC are missing from CA. Each missing product m requires an added direction m d⁻¹ for some d in A. Count the distinct missing products that each possible added direction can cover. Pure imaginary directions are their own projective inverses and cannot be used.

| Parameter | Maximum covered per usable direction | Full completion | Three-row witnesses |
|---|---:|---|---:|
| −√3, +√3 | 1 | impossible | 0 |
| −1/2 | 1 | impossible | 0 |
| 2 | 4 | unique | 24 |
| 3 | 4 | unique | 0 |

Where the maximum is four, exactly six directions attain it. All six are forced by the count. The checker verifies the completed tables of 84, 108 and 252 exchanges directly. Thus t=3 is a concrete rival even with 444 unsigned exchanges and the same prime-labelled norm parities as t=2.

## Two different minimum observation counts

Only positive unsigned rows and their symbol equalities within each colour are counted. No signs, inverse relation, negative answers or known directions are supplied. For a pair of distinct rows, record the first occurrence index of each of the four A slots and separately each of the four B slots. This is a complete invariant under independent relabelling of the two sets of IDs.

* With the core alone every one of the 40 patterns at t=2 occurs also at t=3 or −1/2. Each rival satisfies the complete core condition. Thus a single row or a pair cannot isolate 2 under these rules, while the displayed triple does.
* With independently guaranteed full completion, only 2 and 3 remain. Their one-row patterns agree. The only two-row pattern at 2 absent at 3 is xy = av and va = yx with x distinct from v and y distinct from a. For instance use [0,18,14,1] and [1,14,18,0]. The scanner reports these under `swap_rows_requiring_full_completion`. The same swap exists at −1/2, so the extra guarantee matters.

These results are conditional on the specified edge model. They do not establish uniqueness of universal H. To replay the exact calculation run `python3 three_row.py` with Python 3.10+ and SymPy 1.14, assertions enabled. No Lean verification is claimed.
