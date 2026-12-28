# From the 36 squares to a dense quaternion representation

26 December 2026 · [Source checker](flat_holonomy.py) · [Numerators](flat_holonomy.json) · [Completion](complete_holonomy.py) · [Kernel checker](holonomy_kernel.py)

## Result and scope

Write G for operational presentation 0 and δ for its four-bit deck map. There is an explicit nonabelian homomorphism ρ from G to the unit Hamilton quaternions SU(2). It is equivariant for the 24 certified substitutions and their chosen tetrahedral rotation action. Its image is dense, even on ker δ. It has an infinite kernel. Its projective rational directions recover all three calibrated colours after exchange completion. The construction transports through the verified word maps to each of the other four presentations.

The square equations allow a real parameter. Both uniqueness results below concern **projective edge values in a fixed equivariant model**. The first uses primitive parity and a prescribed exchange pair. The second derives the pair using an exchange condition and a test of primitive products. Both impose extra assumptions on rational solutions. No measured fourth prime is used. This leaves the universal object, the full kernel and an independent justification of the completion conditions open.

## From cells to axes

Use the uncollapsed words of presentation 0, with signed edge indices. The four ordered tetrahedral columns are (1,1,1), (1,−1,−1), (−1,1,−1), (−1,−1,1). A deck permutation acts on the columns by an orthogonal matrix M. Use det(M) M on the three imaginary coordinates and fix the scalar. These are quaternion algebra automorphisms.

The code reconstructs the raw cell symmetries by inverse-edge and face incidence using discover.py. Their based substitutions match the 24 checked word lifts. Signed edge orbits have representatives 1, 2, 11, 4 up to reversal, with respectively 8, 24, 12, 12 directed edges including reversals. Each representative's stabilizer fixes a one-dimensional imaginary subspace. Transport the primitive spanning vectors below, negating the imaginary part on reversal. The checker confirms consistency of every assignment.

| Representative | Primitive axis v | Numerator (scalar, vector) | Squared norm |
|---|---|---|---|
| 1 | (1,−1,1) | (1+t−t², t v) | F |
| 2 | (0,−1,1) | (1+t, t v) | B |
| 11 | (0,0,1) | (1, t v) | C |
| 4 | (0,1,0) | (1+t, t(t−1) v) | F |

Here F = t⁴−2t³+2t²+2t+1, B = 3t²+2t+1 and C = 1+t². All are strictly positive for real t by the sum-of-squares expressions above. Divide each edge numerator by its positive Euclidean length. Reversal now gives the inverse. Over the polynomial ring the 36 ordered face products are exactly 12 copies each of FB, BC and FC, with zero vector part. Thus every normalized face product is +1, including its central sign.

For each generator take the original tree path from vertex 3 to its source, its edge and the return path from its target. This is the tree convention in discover.tree. Based loop products cancel the tree contributions and respect every collapsed relation. The 25 resulting quaternions therefore give a homomorphism. At t=2 the checker also directly verifies all 600 generator equivariances and all 180 signed relator products on five presentations. In the JSON, each integer tuple q represents q divided by the positive square root of its norm. Preserve the scalar sign in this file.

## Which t is selected?

For any strictly equivariant edge assignment the stabilizers force the axes above. Work projectively in the chart with all four real parts nonzero. Write a,b,c,d for the imaginary slopes in seed order. Equate the first two factors in a square projectively with the conjugate product of the last two. The 2-by-2 minors of the quaternion columns vanish. Three face representatives suffice by symmetry. Exact Gröbner reduction over Q gives

    (1+c)b = c
    (1+c)d = c(c−1)
    (1+c−c²)a = c.

In this chart c cannot equal −1 and 1+c−c² cannot vanish. Setting t=c recovers the displayed family up to projective equivalence. The all-face computation proves sufficiency and supplies continuous signed representatives.

For the following conditional selection, require rational slopes and primitive representatives in the parity class with odd scalar and even vector coordinates. This puts every edge in the chart. Also require the six directions of orbit 11 and the fourteen directions of orbits 1 and 4 together to admit 84 distinct projective products, with the same set in either order. These sets are specified by orbit labels, without any numerical choice of prime.

Consider just the product for edges 11 and 1. For each of the 84 possible reverse products take the polynomial gcd of the six minors. No gcd is identically zero. Their union of rational roots is {−1, −1/2, 0, 1, 2, 3}. The test then checks both product sets exactly.

| t | 84 distinct and closed | Primitive parity on all edges |
|---|---|---|
| −1 | no | no |
| −1/2 | yes | no |
| 0 | no | yes |
| 1 | no | no |
| 2 | yes | yes |
| 3 | yes | no |

Thus **t=2 is unique under these conditions**, without a minimum-height assumption. Closure alone admits two other rational slopes. This classification fixes the cell action, rotation convention, edge model and orbit grouping. It does not classify arbitrary representations of G or prove that the operational group forces those conditions.

## Selecting the grouping without prescribing colours

[Exhaustive checker](orbit_selection.py) · [Sextant guide](../../../../docs/h-reconstruction-sextant.md)

Keep the fixed rotation action and the rational finite-slope family. Drop both the prescribed grouping and the parity assumption. Consider these two conditions.

1. **Complete exchange.** Some two nonempty disjoint unions of the four seed orbits have exactly as many distinct projective products as ordered pairs of labels, and reversing the order gives the same set. Count one label for each distinct oriented axis vector per orbit before specialising. Multiple edges giving the same vector within one orbit supply one label. This fixes the required product count even at a degenerate slope.
2. **Primitive products.** In each seed orbit, take the primitive integer representatives q(x) of its labels. For any two different labels x and y, the four coordinates of conjugate(q(x)) q(y) have gcd 1. Changing the sign of either representative leaves the gcd unchanged. This is an arithmetic condition on edge directions, irrespective of whether the edges form a path.

The orbit sizes after removing repeated vectors are 8, 12, 6, 6 for seeds 1, 2, 11, 4. Each orbit goes to the left, right or neither. Excluding either side empty and forgetting the order gives (3⁴ − 2·2⁴ + 1)/2 = 25 pairs. For each pair the code finds a forward product for which every candidate reverse match has a nonzero polynomial gcd of its minors. Any rational solution must occur among the rational roots of one of those gcds. The checker evaluates the full product sets at every candidate. This is a finite exhaustion with no bound on denominators. The five passing cases are below. The last column counts ordered violations of condition 2 among 248 pairs across the four orbits.

| Seed sets | t | Distinct primitive norms across all orbits | Violations |
|---|---|---|---|
| {2} and {11} | −3 | 10, 22, 37, 148 | 98 |
| {2} and {11} | −2 | 5, 9, 37 | 24 |
| {11} and {1,4} | −1/2 | 3, 5, 13 | 24 |
| {11} and {1,4} | 2 | 5, 13, 17 | 0 |
| {11} and {1,4} | 3 | 10, 13, 34, 52 | 98 |

For example, at −2 and −1/2 the pair of signed edges (−25,5) gives content 3. At ±3 the pair (−18,−14) gives content 4. Thus **both t=2 and the 6 by 14 grouping follow under these two conditions**. No prime, norm bound, parity convention or grouping is supplied. This also shows why allowing any grouping while retaining parity alone would leave −2. The primitive test was chosen after inspecting alternatives. Its ability to discriminate here does not establish that independent observations require it.

## Completing the arithmetic data

At t=2 the three norm polynomials give 13, 17 and 5. Ignoring central signs gives 6, 14 and 12 distinct directions for norms 5, 13 and 17. To complete the last shell, for each of the 72 products ab with norms 5 and 17, test the six possible norm-5 right factors d. The primitive direction of ab conjugate(d) has norm 17 for exactly one choice. This adds the six directions 1±4i, 1±4j, 1±4k, each with four witnesses. The enlarged sets give exactly 84+108+252 = 444 unique exchanges.

Only after this construction does complete_holonomy.py compare against the stored exchange rows and the PACLAND engine. All 38 primitive positive-real representatives and all 444 rows agree, including 144 negative signs in that convention. The original geometry and the arithmetic calibration may share provenance. Agreement checks consistency and reconstructibility. It supplies no independent experimental measurement.

## A free subgroup and the closure

The four loops 1, 10, 14, 18 have zero deck mask and norm-13 numerators. Reduce the Hamilton algebra modulo 13 via i ↦ diag(5,−5), j ↦ [[0,1],[−1,0]], k ↦ ij. These satisfy the defining relations and, together with 1, form a basis of the matrix algebra. The determinant equals quaternion norm. Each of the eight oriented letters has nonzero rank one. The checker verifies all 64 products vanish modulo 13 precisely for adjacent inverse letters. A rank-one matrix is a column times a row, so a longer product is nonzero whenever each intervening row-column pairing is nonzero. Thus a nonempty reduced word has nonzero reduction. Its determinant is zero modulo 13, hence it cannot even be scalar. These loops generate a free group of rank four in the projective image and in G.

For a direct density proof take loops 1 and 10. Each has scalar part −1/√13. Its square has twice its scalar part equal to −22/13. For an element of finite order this number would be a rational algebraic integer, hence an integer, by adding a root of unity to its inverse. Both rotations therefore have infinite order. Powers are dense in the respective quaternion circles by irrational rotation. Their axes are nonparallel. Conjugating the second circle by an element of the first gives a third linearly independent tangent direction, by rotating through a quarter turn about the first axis. Multiplication of the three circles has invertible differential at the identity. The closure contains an open neighbourhood and thus all of the connected group SU(2). In particular the topological closure of (δ,ρ)(G) is the full product of the deck group and SU(2).

## What the kernel forgets

Let K be ker ρ and let E consist of the eight even-parity masks. For an image element, choose a rational quaternion numerator and take the parity of the p-adic valuation of its norm. Changing rational scale alters the valuation by an even integer. Norm multiplicativity gives a character χ_p. On every generator in every presentation,

    χ₅ ρ = χ₁₇ ρ = parity δ.

Thus δ(K) lies in E. For the reverse inclusion, the word w = [−7,−14,20,1] in presentation 0 has mask 5 and maps to +1. The two products [−7,−14] and [−1,−20] have identical primitive numerator (−49,10,34,−10). The S₄ orbit has all six weight-two masks, spanning E. Hence **δ(K) = E**. The word pairs nontrivially with rational abelianization and has infinite order. Its orbit spans rank three there. The checker excludes all shorter freely reduced words with nonzero mask and scalar holonomy in this generating set.

Consequently the actual joint image is exactly the fiber product

    {(m,h) in (F₂)⁴ × ρ(G) | parity(m) = χ₅(h)}.

Indeed any lift of h can be multiplied by a kernel element to realize precisely that parity coset. The same result holds projectively. The character χ₁₃ is independent of δ, as shown by the full five-bit span. The abstract parity constraint disappears on taking the ordinary topological closure. No full four-coordinate deck decoder from this single quaternion image can exist.

For this fixed projective representation, every SU(2) lift differs by a sign character of G. The mod-two exponent matrix has rank 18 on 25 generators, giving 128 choices. Adding all word-action invariance constraints raises the rank to 23. The four equivariant lifts are precisely the twists generated by χ₅ and χ₁₃. This concerns lifts of G. The binary octahedral cover of the rotation symmetry S₄ is a separate extension.

## One test for future observations

The based word w above expands to [−7,3,−14,20,3,1] before tree collapse. The monic gcd of its three imaginary polynomials is t(t−2)(t+1)². In the finite-slope chart, scalar holonomy of this one loop therefore selects t=2 among nontrivial members, with t=0 giving the trivial projective family. This supplies a concrete test for an independently marked observation. Its vanishing in the selected representation alone cannot justify selecting that representation.

## Reproduction

From the repository root with Python 3.10+ and SymPy 1.14, assertions enabled, run

    cd scripts/h-reconstruction/results/deck-prime-bridge
    python3 orbit_selection.py
    python3 complete_holonomy.py
    python3 holonomy_kernel.py
    python3 flat_holonomy.py --export | tail -1 | cmp - flat_holonomy.json

These are exact Python checks and mathematical arguments. The Lean tower has not checked this result.
