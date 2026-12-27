# The radical has no central lift in degree three

27 December 2026 · PACLAND H reconstruction · presentation 0 only

This executes [the augmentation test](CENTRAL-LIFT-AUGMENTATION-TEST.md) and resolves the [other session's rank discrepancy](https://github.com/robmitchellengineering-hub/pacland/blob/5f205f451801164f8c4a5e97a24919b5b4eabb94/scripts/h-reconstruction/results/deck-prime-bridge/CENTRAL-LIFT-STATUS.md). The [full 324 × 80 matrix](central_lift_exact.json), [rational replay](central_lift_exact.py) and [small independent certificate](direct_cubic_witness.py) are included. All ranks here are over the rationals.

## Result

For the ordered increments of generators 24, 26, 27, 28 the radical is **(1, 1, 0, 1)**. It is the linear class of generator 19. Write I for the augmentation ideal. No element in this class commutes with all generators modulo I⁴. This excludes a central lift in the rational Malcev Lie algebra, since any such lift has to commute in this truncated representation.

| Calculation | Rank | Augmented rank |
| --- | ---: | ---: |
| Degree-two relations | 3 | |
| Combined relations through degree three | 27 | |
| All sixteen associative quadratic corrections | 12 | 13 |
| Three primitive bracket corrections in logarithmic coordinates | 3 | 4 |

The same two inconsistencies hold with the pivot relators selected in reverse order, and with free labels (19,4,6,7) or (19,26,27,28). The degree-two and degree-three quotient dimensions are 13 and 40. Comparing different choices checks ranks. Matrix entries depend on the choice.

## Why the raw quadratic rank really is 16

Use [the original presentation](../class2-quotient/PACLAND-recovered-presentations.json) at index 0, erasing the tree edges 3, 8, 23. Let E be the 36 × 25 exponent matrix. Its rank is 21. Write each increment as its linear image plus an unknown quadratic part U and higher terms. The degree-two equations have the form

    raw + E U = 0.

The raw ordered second Fox coefficients include the diagonal term from inverse letters. Substituting linear images alone gives rank 16. Those equations still contain the freedom to change 21 pivot images. Only combinations annihilating E on the left constrain the four remaining variables. A basis K of the left kernel gives rank(K raw) = 3. The projected rows are antisymmetric. Their span agrees exactly with the three-dimensional span obtained by solving for the pivot images. Adding further ideal rows to the raw rank-16 matrix could never decrease its rank.

The replay chooses 21 independent relators and solves for 21 pivot increments, one homogeneous degree at a time. The same invertible exponent minor multiplies the unknowns at every step. This is exact elimination in the truncated algebra, since any higher-degree term containing a new degree-n correction first contributes above degree n. In the quotient by the selected relations the pivot values are forced by this recursion. Conversely the constructed substitutions kill those relations, leaving precisely the other residuals to impose.

## Matrix and witness conventions

The JSON uses zero-based indices. Coefficients are integers or exact fraction strings. Columns list monomials in increasing degree and lexicographic order. For each relator in source order the nine rows are the residual through degree three, four left multiples and four right multiples, truncated through degree three. The 21 eliminated relators still have their zero rows. Quotient coordinates are nonpivot columns after reduction by the row RREF.

Each correction column stacks the normal forms of its four commutators in free-label order. The right-hand side is the negative of the corresponding uncorrected column. The associative basis is the first 16 monomials. The primitive base is the radical combination of log(1+X), with quadratic term −X²/2 on each selected log. Corrections are brackets of the last three variables in pair order. The saved witnesses annihilate the correction columns on the listed rows but pair with the right-hand side to −1/2 and 1/2 respectively.

## A proof using just one commutator

Change free labels to (19,26,27,28) and call their increments C,X,Y,Z. The functional

    coefficient(CY) + coefficient(CZ)/2 + coefficient(XXZ)

annihilates the entire relation matrix in these coordinates. It takes value 1 on [C,Y] and zero on [b,Y] for every quadratic b. Cubic corrections cannot contribute through degree three. The functional is recorded separately in the JSON because the main matrix uses different labels.

There is a direct check independent of all row reduction. Use a seven-dimensional nonunital algebra A with basis C,X,Y,Z,U,V,W and the following nonzero products only.

    XX = U     XZ = V     XV = UZ = W     CY = W     CZ = W/2

The independent verifier checks associativity on all basis triples and evaluates the original 36 relators in 1+A using its table of 25 generator images. Here A⁴ = 0, [A²,Y] = 0 and [C,Y] = W ≠ 0. Hence no higher correction can make this class central. The same argument works with log(1+C) and log(1+Y).

## Consequence for the rank-three strategy

A map with rank-three linear part to a free group of rank three or its rational prounipotent completion would send the radical to zero in degree one. Indeed, its image would commute in degree two with the entire target degree one, where the bracket is the exterior product.

In the truncated source, X,Y,Z then map to a basis in target degree one. Their eight independent degree-three Lie brackets map isomorphically to the eight free target brackets, and likewise for the three degree-two brackets. For the source upper bound, commutators with C vanish in degree two, hence Jacobi eliminates C from all longer graded brackets. The target free bracket dimensions also follow by expanding the nested brackets in the tensor algebra.

Correct log(1+C) by a linear combination of the three degree-two brackets to make its image vanish through degree two. Its commutators with the generators already start in degree three and now map to zero through that degree. Injectivity on degree-three brackets forces them to vanish there in the source. This contradicts the one-commutator certificate. This closes the [rank-three strategy](ALL-ORDER-FREENESS-CRITERION.md) even for a formal map. It leaves all-order graded freeness undecided.

## Replay

Run in this directory with Python 3.10+ and SymPy (tested on 1.14). The small certificate uses only the standard library. Keep assertions enabled.

~~~sh
python central_lift_exact.py > /tmp/central-lift-replay.json
cmp central_lift_exact.json /tmp/central-lift-replay.json
python direct_cubic_witness.py
~~~

These are exact computations with a mathematical argument. No Lean verification or identification of the full underlying H is claimed.
