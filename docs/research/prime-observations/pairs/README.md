# Twin primes in the PACLAND rotation lattice

29 December 2026 · Mathematical note and reproducible finite checks

## Experiment

Use [PACLAND's normalized rotation lattice](https://github.com/robmitchellengineering-hub/pacland/blob/d338ca08da6fbbee50fa0821a0904e2e0448a457/scripts/h-reconstruction/results/deck-prime-bridge/CONIC.md), L = 2Z³ + Z(1,1,1). Its vectors have three coordinates of the same parity. At an odd prime r observe projective points on x²+y²+z² = 0 over F_r. Link two such points at distinct primes p < q when one vector in L reduces to those two points. Both reductions must be nonzero. Count v and −v once. This simultaneous measurement is an experimental choice. It uses a common integral coordinate frame.

Write N for the squared Euclidean length. Necessarily pq divides N. We distinguish the whole smallest admissible shell from specific links at N = pq. A missing link at this length does not preclude longer ones.

For r > 3 the 24 proper signed permutations have exceptional orbits of size 6 (one coordinate zero), 8 (one signed coordinate sum zero) and 12 (two coordinates equal up to sign), respectively when −1, −3, −2 are squares mod r. In each case the points lie on perpendicular planes to 3, 4, 6 axes respectively. Each plane contributes two points when the negative axis norm is square. Every other orbit has size 24. The terms face, vertex and edge refer to these directions of cube symmetry.

## First result — smallest common squared norm

For twins p,q=p+2 the minimum is pq if p is 1 mod 4 and 5pq if p is 3 mod 4.

In the first case pq is 3 mod 8. By the [three-square theorem](https://isa-afp.org/entries/Three_Squares.html) it has a representation and all coordinates must be odd. Squarefreeness excludes zero reduction. In the second case pq is 7 mod 8, impossible for three squares. The multipliers 2 and 3 give residues 6 and 5, impossible for L. Multiplier 4 would give all even coordinates and division by two would return to the impossible pq. Multiplier 5 gives 3 mod 8 and works as above. The only nonsquarefree exception in this case is (3,5), where (1,5,7) works and (5,5,5) is inadmissible. This argument also applies to other pairs with the same product residues, subject to checking nonzero reductions.

## Second result — exact cube incidence criterion

Take any odd primes 3 < p < q < 2p. Ask only for links at N = pq from a face point at p to a vertex point at q. There are 24 distinct links forming the face–vertex incidence graph of a cube precisely when

    p = t² + s²,     q = t² + 3s²,     s odd, t even, both positive.

Otherwise there are zero links of this type. Thus the gap must be twice an odd square. For twin primes this reduces to p−1 = t². The test assumes the two numbers are already prime.

**Necessity.** All coordinates must be odd. One coordinate vanishes modulo p, so after choosing signs and order it is p, since sqrt(pq) < 2p. Write the vector as (p,y,z). Then y²+z² = p(q−p). The right observation implies that a signed sum is a multiple of q. It is odd, hence nonzero, and its absolute value is at most sqrt(3pq) < 2q. With the first coordinate positive, the sum cannot be −q since |y|+|z| ≤ sqrt(2p(q−p)) < p+q. Absorb the signs into y,z to get y+z=q−p. Write h=(q−p)/2. Then

    ((y−z)/2)² = h(p−h).

The two positive factors are coprime since p is prime and h < p. Thus h=s², p−h=t². The coordinates y,z = s² ± st must be odd, forcing s odd and t even.

**Sufficiency.** The vector (p,s²+st,s²−st) has squared length pq and coordinate sum q. Sign changes and permutations give all solutions. Neither reduction can vanish. The three absolute coordinates are nonzero and distinct since t>s and y²+z² < p². There are 24 directions modulo simultaneous sign.

**Incidence.** A face point has a cyclic stabiliser of order four and a vertex point has one of order three. Their joint stabiliser is trivial, so the 24 directions give 24 distinct pairs, transitive under the signed rotations. The three coordinate positions of the zero determine three pairs of opposite faces. At each vertex the order-three stabiliser cycles these positions, giving one face from each pair. All eight choices occur. Indeed diagonal sign changes flip any two face choices, and a coordinate transposition reverses the cyclic order and flips all three choices, up to permuting positions. To see the latter, label each face by the ratio of its two nonzero entries in cyclic order, one of the two square roots of −1. Reversing the order inverts that ratio, changing its sign. Odd permutations are projectively represented by their negatives. This verifies cube incidence. The script independently reconstructs the opposite pairs from disjoint neighbourhoods.

## Third result — six common pairs of edge directions

For twins p ≡ 17 mod 24, q ≡ 19 mod 24, the 12-point orbits are present on both sides. At N=pq, every link incident to either 12-point orbit lies in six disjoint complete 2-by-2 blocks. Each block corresponds to one plane of the form xᵢ = ±xⱼ.

Indeed the sum or difference of two odd coordinates is even, with magnitude ≤ sqrt(2pq) < 2p. If it vanishes modulo either prime it vanishes integrally, proving equality of the plane labels. For a fixed plane the norm equation is x²+2y²=pq. Both primes admit two roots of −2 by their residues modulo 8. Each choice of one root at each prime gives a projective pair. To see that every combination lifts, use R=Z[√−2]. This ring is Euclidean for the norm x²+2y² since rounding each rational coefficient of a quotient gives remainder ratio at most 1/4+2/4 < 1. With chosen roots r_p,r_q, the map x+y√−2 ↦ (x−r_p y, x−r_q y) modulo p,q is onto by the Chinese remainder theorem. Its kernel is a principal ideal of index pq. Multiplication by a generator has determinant x²+2y², hence that generator solves the equation with both prescribed ratios. The norm is 3 mod 8, so x and y are both odd. Thus each plane gives exactly four links. Distinct planes cannot share a conic point for these primes.

For (17,19) the three sorted absolute shapes in the minimum shell are (3,5,17), (7,7,15) and (9,11,11). The first gives the cube and the last two give the six blocks. These account for all 48 links. Larger pairs can have more links outside the tested subsets.

## Reproduce and interpret

Run `python3 twins.py` then `python3 edge_pairs.py` in the extracted directory with Python 3.10+ and no dependencies. Tests use integer arithmetic. No Lean verification or novelty claim.

- twins.csv covers every twin with the smaller prime ≤ 100,000. The cube test enumerates y²+z² = p(q−p) and checks the signed sum at q without using the square criterion in the search. Each row reports the predicted minimum squared norm. Only rows through p=2,000 contain full shell enumeration and coverage. Blank values mean unmeasured.
- close_pairs.csv exhausts odd primes 5 ≤ p ≤ 301 and p < q < 2p. It enumerates the full norm-pq shell, including empty shells, and checks the independent targeted scan and incidence criterion. These controls overlap the twin set.
- examples.json records selected complete minimum shells. The cube flag refers to the specific face-to-vertex test at norm pq. results.json gives totals.
- six_blocks.csv checks all qualifying twins through the same 100,000 bound via the binary quadratic form x²+2y². For p ≤ 2,000 its edges are also checked against full enumeration. Block labels require the same integral frame on both sides.

The calculation classifies observations of given prime pairs within the normalized model. It does not prove that infinitely many pairs exist, or establish a unique identification of H.
