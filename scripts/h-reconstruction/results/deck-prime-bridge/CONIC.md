# From the rotation lattice to 91 spaces

**Result.** The standard ternary form with the selected prime 13 recovers the entire family of 91 four-pair spaces without reading the quaternion exchange table. Under the six distinct moves condition in [GEOMETRY.md](GEOMETRY.md), each recovered move has a unique rational proper rotation of least denominator in the recovered orthogonal coordinates. The six minima have denominator 5. They coincide with conjugation by 1 ± 2i, 1 ± 2j and 1 ± 2k.

The minimization is an extra selection rule. Removing it gives explicit alternatives, even with several projective reductions fixed. The result concerns rotation lifts, not uniqueness of a universal group or recovery of central signs.

## Replay

Run `python3 conic.py` with Python 3.10+ for the standalone ternary calculation. Run `python3 compare_conic.py` with SymPy 1.14 for the comparison against the presentation-derived lattice and all six shell moves and 91 frames. The standalone route takes the normalized lattice model as given. The comparison imports the original engine only after completing the standalone construction.

## Construction and checks

1. In the normalized orthogonal coordinates the lattice is 2Z³ + Z(1,1,1), with determinant 4. Its six norm-four vectors determine the three axes up to signed permutations. At odd primes it reduces onto the whole ternary space. Use the projective isotropic lines of x²+y²+z² over F₁₃. The 24 determinant-one signed permutations have orbits of sizes six and eight. On the octet each point stabilizer fixes a unique partner.
2. Act on those four pairs using reductions of **all** rational proper rotations of denominators 1, 2 and 3. The generated permutation group has order 2,184 and the pair collection has 91 translates. The full automorphism group computed from their binary intersections agrees exactly. The 13 input is explicit. The small-prime orbit checks are controls, not a deduction that nature must use 13.
3. Select the unique invariant set of six moves under conjugation by the base stabilizer, requiring six distinct other images at every vertex. No choice of norm-5 generator enters this search. The standard split matrix over F₁₃ maps a pure isotropic vector to its image line. This single alignment reconciles the entire family with the norm-13 shell.
4. For a rotation of least denominator d, the first two scaled rows x,y are orthogonal integral vectors of squared length d². Its third scaled row must be (x × y)/d. Require integrality and gcd one with d after including all nine entries. This exhausts SO₃(Q) at each tested denominator. Since d is invertible mod 13, reduction on projective lines uses just the numerator matrix.

| Least denominator | Rotations | Matches among the six moves |
|---:|---:|---:|
| 1 | 24 | 0 |
| 2 | 0 | 0 |
| 3 | 96 | 0 |
| 4 | 0 | 0 |
| 5 | 144 | 6 |

The six matches have distinct reductions. In the moving coordinate plane their cosine is −3/5 and sine is ±4/5.

## How to distinguish alternative lifts

For a fixed oriented axis consider primitive positive-real a+bi with a odd and b even, allowing signed b. Substitute the other two axes as well. At each odd test prime require invertible norm and the same projective action with the same marking as 1+2i. The split matrix representation is faithful modulo scalars, so this is equivalent to b ≡ 2a mod p. In particular 11−4i is proportional to 1+2i mod 13.

| Target | 1+2i, norm 5 | 11−4i, norm 137 |
|---|---|---|
| 13 | two fixed points and a 12-cycle | same action |
| 17 | two fixed points and a 16-cycle | two fixed points and two 8-cycles |
| 29 | two fixed points and two 14-cycles | two fixed points and a 28-cycle |

An independent order measurement at 17 separates this pair. The following larger witnesses show why a finite projective agreement alone cannot select a unique unbounded lift.

| Simultaneously fixed targets | First other primitive axial representative | Squared norm |
|---|---|---:|
| 13 | 11−4i | 137 |
| 13,17 | 177−88i | 39,073 |
| 13,17,29 | 5127−2564i | 32,860,225 |

Here “first” means least norm in the stated primitive axial class with one common orientation. The larger norms need not be prime. These are alternatives to individual marked rotations, without any claim to reproduce the full signed exchange system, norm data or shell counts.

For the product m of the target primes, even b forces b−2a to be a multiple of 2m. The zero multiple gives only the primitive original. The identity 5(a²+b²) = (b−2a)² + (a+2b)² excludes multiples of absolute value at least 4m below each listed bound. The replay checks the two remaining cases b=2a±2m over all positive odd a up to the square root of the displayed norm. In general a=1 and b=2+2mk already give infinitely many matching reductions for any fixed finite list of these primes.

**Next independent input.** Derive an upper bound on primitive norm or denominator from measured geometry, or measure the marked rational rotation itself. A bound below 137 would isolate the norm-5 choice inside the primitive axial class at 13. If the six prime-5 elements are supplied as calibrated data, that choice is already fixed. The problem then concerns the justification of the common arithmetic origin.
