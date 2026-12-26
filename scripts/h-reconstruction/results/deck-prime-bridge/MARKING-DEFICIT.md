# Marking-deficit audit — 26 December 2026

Based on PR #805 head `4895380f86bdf4c76a65bbbf4de5117b68f7a1b6`. This addendum supersedes the overstrong claims in the ledger Rounds 2–3 and the height note. It does not overturn the five-group word certificate, the calibrated quaternion exchange replay, or the incidence reconstruction.

## 1. Exact operational symmetry obstruction

The existing verifier checks 180 GAP relators, 72,000 Fox coefficients, the 20 ordered distinct group maps, five identity controls, all 24 permutation lifts, all 576 free-word compositions and three corrupted-map controls.

Let D be the four distinguished deck basis directions, and let A be the subgroup of automorphisms of the presentation certified to induce S4 on D. If a pair signature F({u,v}) is intrinsic to the deck-marked group in the sense that it is invariant under A, then F is constant: S4 is transitive on the six unordered distinct pairs. The same argument applies to ordered distinct pairs. Hence an invariant simple graph on D with that symmetry has either no edges or all six edges. It cannot be a path on four vertices. This is an exact obstruction, not a failure of the choice of pairwise invariant.

The full Galois marking is not inferred from an abstract isomorphism with (Z/2)^4. An isomorphism can be changed by coordinate permutations (or by GL(4,2) if even the set of four directions is not part of the structure).

### Independent finite computation

`marking_obstruction.py` replays the original pinned word certificate, then independently eliminates generators occurring exactly once in a relation (checking deck images at every elimination), collects the reduced relators in the free lower 2-central class-two quotient, and takes the binary relation quotient. All five have seven generators and a central relation space of rank seven in 28 free square/commutator coordinates. In each of the 16 deck fibers of G/P2 there are eight elements. For each of the six pairs of coordinate fibers, all 64 pairs are tested.

| Invariant | All 30 presentation/pair comparisons |
|---|---:|
| Distinct commutator values | 48 |
| Zero commutators | 0 of 64 |
| Rank of span of commutator values | 8 |
| Multiplicities among commutator values | 36 singletons, 8 doubles, 4 triples |
| Distinct square values per fiber | 8 |
| Distinct joint (square, square, commutator) tuples | 64 |
| Rank of joint central span | 12 |

The computation is an exact Python certificate, not a Lean theorem. The symmetry argument excludes every invariant pair signature, not merely these measured ones.

## 2. Exact deficit of the Legendre marking

For (5,13,17,29), nonsquare edges are 13--5--17--29. This graph is P4, whose automorphism group is order two (identity and (13 29)(5 17)). With four distinguished but unlabelled operational directions, there are 24 bijections and 12 possible paths. If an independently supplied operational path is known, exactly two bijections remain. Fixing the image of *any one* vertex then kills the reflection. Without that independent path all 24 bijections remain. The sign matrix is arithmetic data for *chosen primes*, not an independently observed deck relation.

The 4th-prime condition p = 1 mod 4, (p/5) = (p/13) = +1, (p/17) = -1 gives precisely 2*6*8 = 96 residue classes modulo 4420 by CRT (the script enumerates all 96). The first ten prime solutions are:

29, 61, 181, 269, 521, 601, 641, 809, 881, 1049.

29 is the smallest candidate above 17 satisfying these conditions, not uniquely selected by them. Dirichlet's theorem also gives infinitely many primes in each admissible class (standard external theorem; not formalized here). This count does not assert that any alternative reproduces the entire signed exchange or other operational data.

## 3. Determinant character versus dynamics

The implication "(5/p)=-1 => projective order p-1" is false: diag(5,1) modulo 13 has determinant character -1 and order four. A nonsquare determinant also does not prove the generated subgroup is PGL2. A square determinant only proves membership in PSL2.

For the *specified calibrated* generator 1+2i, diagonalize using s^2=-1 modulo p. The projective ratio (1+2s)/(1-2s) gives:
 
| p | s | Ratio | Exact order |
|---|---:|---:|---:|
| 13 | 5 | 6 | 12 |
| 17 | 4 | 6 | 16 |
| 29 | 12 | 9 | 14 |

The isolation signatures (3,1,1), (1,4,1), (1,1,7) for powers 112,84,48 follow. All six determinant characters agree with the reported permutation images; full generation still needs the existing explicit exchange replay. These are calibrated predictions, not independent presentation-derived observations. The three arithmetic scripts now report their actual scope.

## 4. Height correction

The odd coset of the *three-dimensional rotation lattice* is not the sign/radical line of the four-dimensional rational abelianization. The latter has already been quotiented out in bridge.py. All eight shortest odd vectors are in the rotation space. For the extra assumption of a unit scalar part 1, an odd vector has q(v) = 3 mod 8, so N(1+v) = 4 mod 8 and cannot be prime. The even coset allows prime norms 1 mod 4, whose least possible value is five. This is a valid conditional shell selection, without confusing the rotation lattice with the Clifford order. By the index-two formula in README.md, the generators 1+2i etc. are in O0, not in the integral even Clifford order itself.

The Hamilton algebra over Q splits at all odd primes, not only primes 1 mod 4; the latter condition splits x^2+1, not the quaternion algebra. Also 11-4i is not 1+v for a pure imaginary v; its scalar part is 11. Nevertheless even in the unit-scalar subclass, 1+(2+2mk)i with m=13*17*29 and k>=1 has exactly the same reductions at the three targets. Thus finite reductions cannot force the height of an individual axis rotation even in that subclass. No claim that these alternatives satisfy all signed exchanges or primitive norm data.

## 5. Next operational experiment

Do not compute more S4-invariant deck pair statistics: the obstruction rules out that plan at every depth. Find an *additional* marked operation not preserved by the full lifted S4. Candidate sources: a labelled arithmetic correspondence on the presentation cover, a specified external valuation/Frobenius action with independently proven comparison map, or a marked closed-path transport. First compute its stabilizer in the 24 certified word automorphisms. Then compute the actual prime graph from it and test for P4; if successful, distinguish the two markings by any one independent vertex label. Compare full marked permutations and central extensions, not determinant classes alone.

In particular the certified S4 word action is a split subgroup of Aut(G). Its rotation image cannot lift homomorphically to the binary octahedral group with the same projection: a nontrivial rotational involution has quaternion lifts of order four, whereas its certified word lift has order two. Recovering the binary central sign requires separate extension data. This does not exclude a central extension of the operational group or a different arithmetic realization.

Universal H, actual prime labelling, independent bridge and unconstrained rational lift uniqueness remain OPEN.

## Reproduction

From the repository root, ordinary Python 3.10+:

```sh
cd scripts/h-reconstruction/results/deck-prime-bridge
python3 marking_obstruction.py
python3 cross_prime_orders.py
python3 complete_prime_dynamics.py
python3 prime_marking.py
```

The first script checks the pinned data hashes through verify.py. The remaining tests use standard-library modular arithmetic.
