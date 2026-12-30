# The loop criterion forces the family and one reversal selects its member

27 December 2026 · [Symbolic certificate](loop_forcing.py) · [Fixed-angle enumeration](SIX-DIRECTIONS.md) · [Family](FLAT-HOLONOMY.md)

## The theorem

Take **any** homomorphism ρ from operational presentation 0 to SU(2). Write c(w) = tr(ρ(w))²/4. The following conditions characterize, up to conjugacy and a central sign character, precisely the real family ρₜ for finite t outside {0,1,−1}.

* On the three based loops X = [11,15], Y = [19,−21], Z = [−12,24], the values of c coincide and lie strictly between 0 and 1.
* For each of (X,Y), (X,Z), (Y,Z), write the pair as (P,Q) and require c(PQ) = c(PQ⁻¹).

Here brackets list successive letters. **No common angle is prescribed.** Within this entire class

    ρ([10,12,14]) = ±ρ([14,12,10])   ⇔   ρ is conjugate to χρ₂ for some sign character χ.

In fact the sign between these two products is positive. Thus the comparison selects the projective representation without assuming equivariance of any edge or a rational, integral, dense or locally close representation. The same argument classifies exactly the representations with the first regularity condition whose projective character is invariant under the 24 certified substitutions. This last invariance is a property of the observations, not automatic from the group having symmetries.

## Proof

### 1. Identify a frame and the signs

Use unit Hamilton quaternions. Let a and b be the scalar parts of two loop values, u and v their vectors. The difference of the two squared scalar parts for the product and the product with the second factor inverted is −4ab(u·v). Since ab ≠ 0, the two measurements agree exactly when the vectors are perpendicular. The three imaginary vectors therefore form an orthogonal frame with the same nonzero length.

The raw square complex has four vertices. Collapse the three old tree edges to pass to the based presentation, or lift a representation back to the graph with identity on the tree. The program checks the following sign computation from the original 36 words. Form their binary edge-incidence matrix with 28 columns. Its rank is 18. Assigning signs on the edges with positive product on every face realizes precisely the even sign changes on X,Y,Z. This is checked by solving the eight augmented systems. Each assignment restricts to a central character on based loops. Consequently one can change signs so all three scalars are the same number a, taking its sign to be the product of the three original signs.

Set |t| = √((1−a)/(1+a)). Then t is finite, nonzero and different from ±1. Choose its sign to match the ordered orientation of the three vectors. A proper rotation, hence an SU(2) conjugation, now identifies the ordered loops with

    (1−t² + 2tk)/U,    (1−t² − 2ti)/U,    (1−t² + 2tj)/U,    U = 1+t².

These are exactly the loop values in the known family. For each outer vertex there are two outgoing edges from the centre, paired as (11,−15), (19,21), (−12,−24). The product of the first edge and the inverse of the second is the corresponding based loop. At each outer vertex choose gauge so that the first value agrees with the family. The second then agrees as a signed unit quaternion. This fixes the set A of six edges.

### 2. The remaining equations are linear

Write F = (1+t−t²)²+3t² and V = (1+t)²+2t². All of U, F and V are strictly positive on the real line. The known family uses numerator squared norms U on A, F on

    C = {1,4,8,10,13,14,17,18,23,28},

and V on the four triples (2,20,26), (6,16,27), (5,7,25), (3,9,22). The certificate verifies the 36 signed face identities as polynomial identities before using the family as a comparison solution. These norms are properties of the comparison solution. The unknowns range over the full unit sphere.

First solve for C, then for each triple. On a face x a y b = 1 with known letters a,b and unknown x,y, the signed equation is y = a⁻¹ x⁻¹ b⁻¹. Each known pair has a common numerator squared norm d in {U,F}. Thus on the four real coordinates of the unknown unit quaternions the equation has matrix T/d with TᵀT = d²I. Inversion on a negative letter is linear conjugation. Along a spanning tree of opposite-edge adjacency every value is an orthogonal image P/q of the root unit vector. For a remaining edge joining paths P/q and R/s the root must lie in the kernel of sTP−dqR. All denominators are positive.

Stack these four-row equations as M. The root is the smallest edge label in the component. To reproduce the row order, visit the 36 stored faces in order, cyclically rotating one step when necessary so the first letter is unknown. Repeatedly take the first remaining edge joining a reached vertex to an unreached vertex, transposing T if traversed backwards. Keep the other edges in stored order. The following zero-based 3 × 3 minors are polynomial identities.

| Root | Rows | Columns | Determinant |
|---:|---|---|---|
| 1 | 4,5,10 | 0,1,2 | −256 t⁵(t−1)³(t+1)³ U¹⁴ |
| 2 | 4,5,6 | 0,1,2 | −8 t² U² F² |
| 6 | 4,5,6 | 0,1,2 | −8 t² U² F² |
| 5 | 4,5,7 | 0,1,3 | −8 t² U² F² |
| 3 | 4,5,7 | 0,1,2 | 8 t² U² F⁸ |

Each matrix kills the comparison root and has rank at least three. Hence its real kernel is exactly the comparison line. A unit vector on this line has two choices. The whole component changes by a common sign. Flipping all letters of any one such component is a flat sign assignment because every face contains zero or two of them. Correct C first, then apply the four remaining calculations. Restricting the accumulated signs to based loops proves ρ is conjugate to χρₜ.

Conversely, the displayed loop values give the stated conditions for every allowed t, and central signs do not affect c. The 24 certified substitutions act on (X,Y,Z) as all proper signed permutations, with a minus meaning inversion. This is verified on based words before evaluating a representation. In particular invariance gives the equalities by flipping two axes while keeping the required third one fixed. Conversely the family is equivariant up to rotation by its construction, so its projective character is invariant. This proves the symmetry formulation.

### 3. Select the member

Use the relative word s = [10,12,14,−10,−12,−14]. Its based expansion is [10,−3,12,14,−10,−12,3,−14]. No sign character changes s. On multiplying the polynomial numerators the three imaginary coordinates have monic gcd

    t²(t−2)(t+1)².

Their simultaneous real zeros are exactly the roots of that gcd. Regularity excludes 0 and −1, leaving 2. The scalar numerator at 2 is positive. Thus the two products agree even as signed quaternions. ∎

## What this settles

The representation is now forced by a small set of **relations among marked traces** and one path comparison. The recovered G and deck alone still admit other representations. For example t = 3 satisfies all the regular loop symmetries and fails the reversal. The reversal is an extra observation, not a relator of G. The theorem gives no classification at c = 0 or 1, makes no assertion that every representation has the loop symmetries, and says nothing about an absolute source in a larger category. All four deck triples still have the same primitive norm 17 at t = 2.

For an independent test, keep generator numbering and the path product convention fixed. Measure on a source independent of the constructed family. Compare the three c values, the three pairs of mixed c values and the two projective products. The equations are exact. Numerical proximity alone is insufficient.

Replay from this directory with Python 3.10+ and SymPy using `python3 verify.py` and `python3 loop_forcing.py`. The argument uses exact polynomial arithmetic and a paper proof. The certificate has not been formalized in Lean.
