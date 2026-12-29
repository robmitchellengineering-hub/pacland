# Round 7 — exact Haar cancellation on the interacting Wilson source

29 December 2026. This follows the actual SU(2) diagnostic requested in
the H-SOURCE-PLAN-DEC29 ledger on integration/ym-rooted-decay-dec29.
The native Round 6 work remains on the critical path. This result is
mathematical and exact-arithmetic evidence, not a continuum gap proof.

## General compact-group support lemma (mathematical proof)

Let E be a finite set of oriented plaquettes, each using four distinct links,
with product probability Haar on all links of a compact group G. Let
w_p(U_p)>0 be bounded measurable weights, e.g. the actual Wilson weight.
For each active set V, write P_V = (product of w_p over V) Haar / Z(V).
Take a finite family of bounded integrable sources f_l with fixed coefficients
c_l and protect the union K of their link supports. Put
F(V) = sum_l c_l E_{P_V}(f_l). Fix a frozen set B of interactions, and invert
on the remaining interactions X disjoint from B:

    W_B(X) = sum_{Y subset X} (-1)^(|X|-|Y|) F(B union Y).

Assume an unmarked p in X has a link e outside K used only by p among B union X.
For any Y subset X excluding p, the unnormalized numerator and denominator
with p switched on can be integrated in e first. The ordered plaquette word
in e is A e^(±1) C, with A,C depending only on the other links. Bi-invariance
and inversion of probability Haar give

    integral w_p(A e^(±1) C) de = integral w_p(g) dg = k_p > 0.

The sources and other weights do not depend on e. Thus both numerator
and denominator acquire exactly k_p and F(B union Y union {p}) = F(B union Y).
Toggle pairing in the signed subset sum gives W_B(X)=0.

This proof also applies to a normalized covariance (take f_A, f_B, f_A f_B
as separate inserted numerators before forming the covariance), and to the
actual three-return combination once its finite Wilson tests are identified.
All three source link supports must be protected. No factorization of the
remaining interacting weight has been asserted. The lemma requires product
Haar at the fine scale; a blocked base or additional constraint involving e
must be included in its incidence test. Do not use this on an edge traversed
more than once by p.

For two marked single-face trace sources with the two marked weights frozen,
if a marked face has a free link relative to all other active plaquettes and
the other source, integrate this link in its numerator and denominator.
Its normalized expectation is constant independent of the other source.
The covariance is zero for every subset of that active set. Hence a
potentially nonzero frozen covariance coefficient requires every active
link to occur in at least two active faces (and requires connectivity, since
disjoint components factor). The criterion is necessary only.

## Exact non-Abelian Wilson cube

Take the six oriented faces of the boundary of one open three-dimensional
cube, 12 links, probability SU(2) Haar. No surrounding plaquettes are active.
Use exp(b Tr U) rather than normalized trace; b is the coefficient of the
unnormalized fundamental trace. Translate the upstream convention before use.
Mark two opposite faces A,B, carrying Tr U_A, Tr U_B.

Write a_j(b) for the coefficient of the irreducible character chi_j
(dimension j+1) in exp(b chi_1), and b_j=a'_j. Fusion gives
chi_1 chi_j=chi_(j-1)+chi_(j+1), with chi_(-1)=0. The series converges
absolutely uniformly since the Taylor expansion has nonnegative character
coefficients with total dimension-weighted sum exp(2b) for b>=0.

For a finite character-polynomial tuple, contract the cube as a cellulation
of S^2. Gauge-fix a primal spanning tree; the complementary edges form a
dual spanning tree. Each leaf integration uses Schur orthogonality
integral chi_j(A u) chi_k(u^-1 B) du = delta_jk chi_j(AB)/(j+1).
There are five such edge contractions, leaving chi_j(1)=j+1. The total
dimension factor is (j+1)^(-4). Uniform approximation extends the result
to the true exponential. Thus at equal b,

    Z = sum_j a_j^6 / (j+1)^4
    Z_A = Z_B = sum_j b_j a_j^5 / (j+1)^4
    Z_AB = sum_j b_j^2 a_j^4 / (j+1)^4
    Cov = Z_AB/Z - (Z_A/Z)^2.

For b>0 this is exactly the variance of b_j/a_j under the positive weights
a_j^6/((j+1)^4 Z). Equivalently it is the mixed derivative of log Z
with respect to the two marked couplings. For b near zero,
a_0=1+O(b²), a_1=b+O(b³), and the first nontrivial closed contribution
has character j=1. For the two marked b derivatives this gives
Cov=b^4/16+O(b^6). Uniform Taylor convergence justifies local coefficient
extraction. If any of the four unmarked weights is inactive, a constant
character on that face forces the common j=0. Covariance is then zero.
Thus in the frozen support inversion only the full four-face complement
contributes. This is the actual SU(2) Wilson-weight analogue of the earlier
finite Z2 cube cancellation, not a stochastic approximation.

## Executed exact arithmetic and certification

- su2_cube_sources.py computes Taylor character coefficients using Fraction,
  compares sequential central Haar convolution with the full spin sum,
  checks all 15 proper complement subsets, and checks the spin-variance
  identity for the polynomial model. It bounds the true exponential
  uniformly on [-2b,2b] by a rational Taylor geometric tail. With K=80,
  the individual insertion errors include factors 2 for one trace and
  4 for two traces. Exact rational interval arithmetic then encloses the
  normalized covariance. The Haar integration identity is the mathematical
  argument above; the script does not independently integrate 12 link
  variables or kernel-check Schur orthogonality.
- su2_cube_sources.json records six verified enclosures for b=0.01,0.1,0.5,1,2,4.
- wilson_free_edge_support.py enumerates all possible frozen covariance
  supports on one open unit 4-cell (24 square faces, 32 edges). Marks span
  axes 0,1, at axis 3=0, with axis 2=0 and 1. Constraint propagation excludes
  a degree-one edge and detached components.
- wilson_free_edge_brute.cpp independently loops over all 2^24 face masks
  (2^22 with both marks). Its masks are generated from the Python incidence
  convention and its enumeration logic is independent. Counts agreed
  at every size: 2,270 no-free-edge supports, 2,268 also connected, out of
  4,194,304 switch settings. Only one size-six support survives, the cube.
  Some surviving sets branch at edges and need not be manifold surfaces.

Replay from this directory:
    python3 su2_cube_sources.py > /tmp/su2.json
    diff -u su2_cube_sources.json /tmp/su2.json
    python3 wilson_free_edge_support.py > /tmp/edge.json
    diff -u wilson_free_edge_support.json /tmp/edge.json
    g++ -std=c++20 -O3 wilson_free_edge_brute.cpp -o /tmp/ym-edge
    /tmp/ym-edge

## Integration requirement

Use the support identity on the exact finite reflected words from
PlantBarycenter.lean at all three lags. Look up actual source link incidence
through the upstream Wilson slots, not just a schematic plaquette model.
Aggregate normalized signed terms before absolute values. Free-edge pruning
can reduce the support catalogue before computing weights or applying rooted
tail bounds. The surviving per-size absolute-weight sum still requires a
uniform estimate along the actual calibrated trajectory, including its
large-field complement, periodic wraparound, and physical lag. No small
coupling convergence bound is being extrapolated to the ultraviolet.
The cube has fixed diameter and no physical transfer limit. The 4-cell count
alone implies no weight estimate or all-volume counting law.

Mac: complete native Rounds 4–6. Use the exact cancellation lemma on the
actual source arrays if available in the H/source expansion machinery.
Search for a verified normalized aggregate over the surviving supports and
return the first coefficient class without a controlled weight. Keep the
same witness and physical clock. Do not replace the integrated problem by
the cube or by a strong-coupling test.
