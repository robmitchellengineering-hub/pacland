# H in the rational filtered model

28 December 2026 · presentation 0

Let M denote the rational Malcev Lie algebra, C,X,Y,Z the logarithms of
generators 19,26,27,28, and F the free Lie algebra on X,Y,Z. The paper
argument in [ALL-ORDER-ACTION](ALL-ORDER-ACTION.md) gives

- M = F̂ ⋊ ℚC, with D = ad(C) restricted to F̂.
- gr(M) = ℚc ⊕ F with c central in degree one.
- The dimensions through degree seven are 4, 3, 8, 18, 48, 116, 312.

## What proves freeness

Jacobi propagates graded centrality. This alone permits extra relations in
X,Y,Z and gives only an upper bound on their dimensions. The reverse map in
§3 of the paper supplies the missing direction.

The twelve cube identities remove the last twelve equations degree by degree
over ℚ. The relevant determinant is 16. The exponent minor of determinant −32
eliminates 21 generator logarithms. The remaining quadratic block has determinant
2 and solves for the three brackets with C up to higher order. The resulting
recursion improves agreement by one degree. Its unique fixed point defines the
action on the completed free algebra. Substitution back into M gives the inverse
on the generators, excluding additional relations. This uses rational completion.

## What can be computed

[The leading term](NON-INNER-DERIVATION.md) of D is non-inner on the free ideal.
The coefficient of the tensor word XXZ in D₂(Y) is one. The full derivation
includes higher terms. [h_action.py](h_action.py) solves degree by degree, tests
Lie membership and evaluates all 36 relators at the requested precision.
The [Sextant guide](../../../../docs/H-OPERATIONS.md) gives commands for
coefficients and word comparisons. Finite Python checks support the paper
argument. No Lean verification of the all-order argument is claimed.

## Separate questions

The [free corank certificate](FREE-CORANK-ONE.md) concerns discrete free images
and free pro-2 quotients. The calculation over ℚ gives no discrete embedding or
general equality algorithm. Arbitrary-source uniqueness remains open. External
three-row and order 12 versus 14 readings are still required for the corresponding
independent checks. Generating examples from the calibration cannot supply them.
