# The deck action inside the prime exchanges

26 December 2026 • [Generator isomorphisms and lattice calculation](README.md)

**The lifted S₄ is exactly the stabilizer of a four-dimensional space inside a 13-dimensional binary exchange module.** The four labels move together under prime exchanges. There is no four-dimensional quotient of this module compatible with all the moves.

Run `python3 exchange.py` from this directory with Python 3.10+ and SymPy 1.14. This reruns the word and lattice checks first. The checks use the pinned presentations, PACLAND's operational engine and the stored web export. The latter two derive from the same Hamilton model. Their agreement tests consistency. Independent prime observations remain necessary to establish a common arithmetic origin.

## One labelling across all three primes

Enumerate positive-real elements of norms 5, 13, 17 in the recovered order O₀. The result is 6, 14 and 18 elements respectively. With a single coordinate convention, use multiplication of pairs of Gaussian integers to index all reverse products with signs. Reject duplicate factorizations. Compare both output indices and the sign to the engine for every row. The exported edges separately check input indices and signs.

| Input norms | Exchanges | Positive | Negative |
|---|---:|---:|---:|
| 5, 13 | 84 | 36 | 48 |
| 5, 17 | 108 | 60 | 48 |
| 13, 17 | 252 | 204 | 48 |
| 5, 29 | 180 | 132 | 48 |
| 13, 29 | 420 | 276 | 144 |
| 17, 29 | 540 | 396 | 144 |

The first 444 rows match PACLAND. The last 1,140 are model predictions with 29 as a trial prime. Every exchange commutes with all 24 rotations, including the sign. No fourth prime is selected by this test.

## Two different linear tests

Let D be the four-bit permutation representation of S₄. On presentation 0, equivariant homomorphisms to D are determined by one binary character fixed by a coordinate stabilizer. The other three coordinates follow by transport. We solve for every such character and check all relators and all 24 permutations for every resulting map. There are eight maps, four onto. The four surjections agree modulo the all-ones line. Exactly one has weight at most two on every displayed generator of presentation 0. It matches the stored deck map. This sparsity test uses this particular generating set. The action itself was selected using the deck data.

Now linearize the arithmetic exchanges over F₂ with one basis vector per element. Impose a+b+c+d=0 for ab=±cd. In the signed version add an invariant variable z on negative rows. This gives the following exhaustive counts.

| Primes | Sign variable | Dimension | Rank 0 maps to D | Rank 1 | Higher rank |
|---|---|---:|---:|---:|---:|
| 5,13,17 | no | 6 | 1 | 7 | 0 |
| 5,13,17 | yes | 7 | 1 | 15 | 0 |
| 5,13,17,29 | no | 7 | 1 | 15 | 0 |
| 5,13,17,29 | yes | 8 | 1 | 31 | 0 |

Even a subquotient cannot give D with this action. For each double transposition t the rank of t−1 is one on these modules and two on D. Rank cannot increase under restriction to an invariant subspace followed by quotient. This obstruction applies to the specified linearization. It leaves open other actions, nonlinear constructions and additional measurements.

## A positive construction on the fourteen points

The four unoriented shortest axes of the normalized lattice are represented by the four sign triples with product +1. Each v gives a pair {1+2v, 1−2v} on the norm-13 shell. The four disjoint pair indicators span a copy of D. All 24 rotations permute these four pairs by exactly the stored deck permutations. This identifies the *action* without assigning individual primes to deck bits.

For each of the six norm-5 generators a, take the first output c of ab=±cd as a permutation of the 14 choices of b. The six permutations generate a group K of order 2,184, acting sharply transitively on ordered triples of distinct points. A single pair sweeps over all 91 unordered pairs, whose indicators span the 13-dimensional even-weight space E. Of its 8,191 nonzero vectors, only the all-ones vector spans a proper submodule under K. Every other vector spans E under K. This rules out a fixed four-dimensional K-submodule or quotient of E.

The four pairs *together* have 91 translates. Their stabilizer inside K equals the 24 rotations already obtained from the word action. Because the four supports are disjoint, the weight-two words of their span are exactly the four pairs. Thus the stabilizer of the subspace equals the stabilizer of the collection of pairs. Relative to one copy there are 66 copies with zero intersection, 24 with one-dimensional intersection and the copy itself. The two occurrences of 91 count different sets.

## Transport and next test

Take the ordered right action of K on points. For each translated collection F choose the lexicographically first representative r taking the original collection to F. A move m determines the next representative r' and a unique h in the stabilizer with r m = h r'. This gives a local permutation of the four coordinates. Composition follows by cancellation of the intermediate representative. The replay checks all 91 × 6 × 6 = 3,276 two-step paths. Changing representatives changes the local labelling.

The next discriminating observation is an independently specified prime action on the recovered presentation or its cover. Predict its change of collection and the induced deck permutation around closed paths, then compare up to one simultaneous change of labels. Retain central sign data separately. The current calculation does not show that any such measured action coincides with this construction. Universal H remains open.

## Identifying the six finite permutation groups

The norm-5 action on the fourteen norm-13 elements is PGL₂(F₁₃). Its order is 2,184. The index-two subgroup PSL₂(F₁₃) has order 1,092. Likewise, the norm-5 action on the norm-17 shell is PGL₂(F₁₇). This corrects the PSL naming in the early summary of §23.35.

For each target prime p choose u with u² = −1 in Fₚ. Use the matrix with rows (a+ub, c+ud) and (−c+ud, a−ub) for the quaternion (a,b,c,d). Its determinant is the reduced norm. Each element of norm p reduces to a nonzero rank-one matrix. Its column space labels a point of the projective line. The replay verifies that the p+1 elements label distinct points. A generator of another prime norm acts on these lines by its invertible matrix. Right multiplication by an invertible matrix leaves the column space unchanged. The central sign cancels as well. This gives an explicit labelling of each exchange action, checked on every input.

| Acting norm | Target | Group | Order | Rotations in group |
|---|---|---|---:|---:|
| 5 | 13 | PGL₂ | 2,184 | 24 |
| 5 | 17 | PGL₂ | 4,896 | 24 |
| 13 | 17 | PSL₂ | 2,448 | 24 |
| 5 | 29 | PSL₂ | 12,180 | 12 |
| 13 | 29 | PSL₂ | 12,180 | 12 |
| 17 | 29 | PGL₂ | 24,360 | 24 |

The matrix action places the generated permutations in PGL₂. Counting ordered independent columns and dividing by p−1 scalar choices gives order p(p²−1). Square determinant classes form the subgroup PSL₂ of half that order. In each case exhaustive generation reaches the corresponding bound, so equality follows. Intersections are checked by comparing permutations of the same labelled points.

On the trial 29 shell, both 5 and 13 have square determinant, so combining them still gives only PSL₂. The 17 moves alone recover all of PGL₂ and all 24 rotations. This provides a test of a proposed marked 29 action. It cannot determine whether 29 is the correct fourth prime.
