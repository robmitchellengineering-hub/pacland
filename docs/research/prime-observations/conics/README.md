# What Fermat and safe primes show in the H rotation geometry

29 December 2026 · Standalone research note and exact finite replay

The conic used for PACLAND's prime-13 reconstruction also explains why 11 and 17 exhibit six pairs, why 23 has no exceptional orbit, and why 19 is a useful joint test. An integral comparison preserves the six directions at prime 2.

## Reproduce

Unzip into one directory and run `python3 check.py` with Python 3.10 or later. No network or third-party packages are needed. The script regenerates `orbits.csv` (counts of orbits of each size) and `checks.json` (subspace ranks, selected alignments, the binary map and joint checks). It tests all odd primes through 2,000, plus 8,191 and 65,537. The family column is descriptive and plays no role in computing orbits.

The calculation uses two PACLAND inputs from [d338ca08](https://github.com/robmitchellengineering-hub/pacland/tree/d338ca08da6fbbee50fa0821a0904e2e0448a457).

- [CONIC.md](https://github.com/robmitchellengineering-hub/pacland/blob/d338ca08da6fbbee50fa0821a0904e2e0448a457/scripts/h-reconstruction/results/deck-prime-bridge/CONIC.md) supplies the normalized lattice and rotation model.
- [Integral deck actions](https://github.com/robmitchellengineering-hub/pacland/blob/d338ca08da6fbbee50fa0821a0904e2e0448a457/docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json) supply the 16 matrices. The included deck_mod2.json stores each column as an integer whose bit i is row i reduced modulo 2. To reproduce it from the original JSON use `python3 extract.py original.json`. The supplied copy suffices for all tests. The construction of the integral matrices from the original presentation is upstream.

## Orbit rule and proof

Use the determinant-one signed permutations of three coordinates, a group of order 24, acting on projective points of x²+y²+z² = 0 over F_p. For p > 3, the conic has p+1 points. Indeed the squares and the negatives of one plus the squares each have (p+1)/2 elements, so they intersect. Lines through one resulting conic point parametrize the conic, with the tangent corresponding to that point.

Each nonidentity rotation lies on one of three kinds of axis. There are three coordinate axes of squared length 1, four body diagonals of squared length 3 and six axes of type (1,±1,0) of squared length 2. Their rotations contribute 3×3 + 4×2 + 6×1 = 23 nonidentity elements. For p > 3 all axes are nonisotropic. Each has a perpendicular plane on which the isotropic lines occur as a pair precisely when minus the axis norm is a square. To see this, diagonalize the plane as (a,b). Its determinant ab has the same square class as the axis norm, and the isotropy condition is that −ab be square. The rotations about that axis preserve each of these lines individually, since an isometry interchanging them has determinant −1 on the plane. These are exactly their fixed conic points.

No fixed line is shared between distinct axes. The cross product of two distinct axes in the list has squared norm among 1, 2, 3, 4, 6, 8, all nonzero for p > 3. Each type of axis is transitive under the signed rotations. The orbit-stabilizer count therefore gives the following complete classification.

| Type | Axis count | Square test | Residues giving this orbit | Orbit size |
|---|---:|---|---|---:|
| Coordinate | 3 | −1 | 1 mod 4 | 6 |
| Body diagonal | 4 | −3 | 1 mod 3 | 8 |
| Two nonzero coordinates | 6 | −2 | 1 or 3 mod 8 | 12 |

Each qualifying exceptional orbit occurs once. All remaining points form free orbits of size 24. The residue tests follow from quadratic reciprocity and its supplementary laws. At 3 direct enumeration gives one orbit of four. At 2 the conic degenerates and the binary calculation below uses a lattice instead.

## What distinguishes the families

- A Fermat prime 2^(2^n)+1 with n ≥ 2 is 1 mod 8 and 2 mod 3, hence 17 mod 24. It has the 6 and 12 orbits. The two small exceptions are 3 and 5.
- For safe p = 2q+1 > 7 with q prime, q is odd and exceeds 3. Hence p is 3 mod 4 and 2 mod 3. This gives 11 or 23 mod 24. The former has the 12 orbit alone among exceptional orbits. The latter has only free orbits. The exceptions are 5 and 7. The sample includes 37 safe primes, split 17 and 18 in the two large classes plus the exceptions.
- Every Mersenne prime 2^r−1 > 3 has r odd and at least 3. It is 7 mod 24 and shows the 8 orbit alone among exceptional orbits.
- More generally the exceptional profile depends only on the prime modulo 24. Controls such as 41 (same exceptional profile as 17) and 71 (same as 23) show the limitation. No primality test or uniqueness claim follows.

References for the family examples are [MathWorld](https://mathworld.wolfram.com/FermatPrime.html) and [OEIS A005385](https://oeis.org/A005385). The script checks the sample by trial division.

## The joint test at 19

Group the points of an 8 or 12 orbit by equality of their stabilisers. In each pair the cross product of the two projective points recovers their common axis. At 19 both orbits occur and together exhaust the conic. This is the smallest such prime. At 73 all three exceptional types coexist.

Take representatives b₀,…,b₃ of the four body lines (1,±1,±1). The six projective cross products of distinct b's are exactly the six axes recovered from the other orbit. Changing representatives has no effect on the lines. Proper rotations preserve the cross product, so the map commutes with the rotation action. The replay checks all 24 rotations on each of six pairs in all 67 joint cases. This comparison is internal to the common rotation model. Relating different primes uses that shared integral frame.

## What survives at 2

In the normalized rotation lattice L = 2Z³ + Z(1,1,1), the body vectors generate L. Three of them have determinant of absolute value 4, equal to the lattice index. The integer half-cross-products rᵢⱼ = (bᵢ × bⱼ)/2 are six directions of type (±1,±1,0), up to permutation. They generate D₃ = {(x,y,z) in Z³ with x+y+z even}. For example the six include up to sign (1,−1,0), (0,1,−1) and (0,1,1), which have determinant of absolute value 2. Consequently the exterior square of L maps isomorphically onto D₃ by the half-cross-product.

Reduction in ambient coordinates sends these six roots to just three vectors. In D₃/2D₃, use the basis (1,−1,0), (0,1,−1), (0,0,2). The coordinates of (x,y,z) are x, x+y, (x+y+z)/2. Reducing these coordinates preserves six distinct nonzero vectors. The missing seventh nonzero vector has coordinates (0,0,1).

For the deck comparison, take the four rank-10 differences Nᵢ = Dᵢ−I from the 15 nonidentity actions on F₂³⁵. Put Uᵢⱼ = image(NᵢNⱼ). These six planes span dimension 9. Among their 20 triples precisely four triples admit nonzero choices with sum zero. Each triple has one such choice. Its two occurrences on each edge agree, selecting a distinguished vector in each plane. The six selected vectors span dimension three.

In the lexicographic ordering of the four directions used by the replay, a linear map from D₃/2D₃ to this subspace sends the three basis elements to the packed vectors 21961585970, 12116296409 and 10369577472. The program checks additivity on all 64 input pairs, injectivity and all six prescribed images. It tries all 720 bijections and finds 24 compatible ones. This explains why the incidence determines the comparison up to a permutation of four vertices.

For every subset S of the six edges, the sum of its binary planes has dimension |S| plus the rank of its corresponding odd-prime axes. For the odd side, pairs of distinct directions have rank two. A triple has rank two precisely for the four stars about the body directions, since the other determinants are ±2. All larger sets have rank three. On the binary side the replay checks all 64 cases. Of 304 odd primes tested, 145 have the 12 orbit and all 145 give 24 valid matches out of 720.

## Limit and next experiment

This is an isomorphism of six marked vectors after choosing a labelling. It does not identify the entire 35-dimensional representation or prove a unique lift to H. The 24 alternatives could be tested against actual induced actions from presentation automorphisms, using a fixed external marking. Compute those actions independently, then check equivariance of the displayed map for each generator and report all surviving alignments. This note and script are an elementary argument and a finite computation. No Lean verification is claimed.
