# All finite rational slope jets have abelianization rank three

Continuation of GENERIC-SLOPE-KERNEL.md and generic_slope_jets.py.
The previous exact first-order calculation gives rank three (e.g. rows for
generators 1, 4, 5 have nonzero determinant). The source rational
abelianization has rank four.

## Theorem (paper derivation)
Let U be the formal unit quaternion group congruent to 1 mod t over Q[[t]],
and U_n its t-adic filtration. Let B be the image of G in U and B_n its
image in U/U_(n+1). For every n>=1, H_1(B_n,Q) has dimension exactly 3.

Proof: write V=Im(H_Q), with bracket [a,b]=2 a cross b.
The leading coefficient of a commutator of elements with leading terms
t^i a and t^j b is t^(i+j)[a,b] modulo t^(i+j+1).
The degree-one leading coefficients of B span V over Q.
By induction, the degree-k leading coefficients of length-k iterated
commutators span V for every k>=2, since [V,V]=V.
For k>=2 these commutators belong to [B,B].
In the finite quotient, every element in B_n with zero first coefficient
has a positive power whose degree-two coefficient can be cancelled by
products of commutators: clear rational denominators in the spanning
relation. Repeat at degrees 3 through n. This shows its image in the
abelianization is torsion. Conversely the first coefficient is a
homomorphism to Q^3 with rank-three image. Tensoring the abelianization
with Q gives the assertion.

## Consequences
* No finite Taylor truncation can recover the fourth independent rational
  abelianization direction, even though individual words in that direction
  can have nonzero higher coefficients.
* The missing dimension is not a numerical precision issue. Increasing
  jet order cannot fix it at the level of rational abelianization.
* This does NOT prove that the full generic representation has a kernel.
  The powers and commutator corrections depend on truncation order;
  their formal limit need not be a finite group word.
* The generic quotient can have a larger abstract abelianization than its
  finite jet quotients. Do not infer rank three for the generic quotient.

## Remedy: independent character
Let E be the relator exponent matrix and J the 25x3 first-order matrix
from generic_slope_jets.py. Choose an integral column chi in ker(E)
outside col_Q(J), by rational nullspace and clearing denominators.
Then (chi, first coefficient) has rank four on H_1(G,Q).
Add chi as an independent observable to the generic slope and deck map.
This restores the missing rational abelianization dimension, not full
group faithfulness. Compare the resulting kernel with the independent
free-product quotient pi already constructed in DECK-ORIGIN-AND-KERNEL.md.

Status: exact algebraic proof conditional on the previously computed
rank-three first jet; no new Lean check. Next compute explicit chi and
test whether it adds information beyond pi.
