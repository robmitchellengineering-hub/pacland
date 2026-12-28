# Prime 23 — recovering a rotation group without its labels

Standalone experiment, 29 December 2026. Python 3.10+, standard library. No Lean proof is claimed.

## Replay

Run these commands in the extracted directory.

- `python3 experiment.py` regenerates results.json and the shuffled unlabelled.json adjacency list.
- `python3 test_replay.py` checks relabellings, weakened and damaged inputs, the additional edges, and an impossible observation.
- `python3 decode.py` gives the 33 additional edges from the three path observations below. To use a different set of positive pairs, pass a JSON array as a single argument, e.g. `python3 decode.py '[[[1,20,6],[1,6,20]]]'`. Coordinates must represent conic points. Output lists only additional edges common to all surviving placements. A zero count means inconsistent data.

The experiment uses the lattice and conic from [PACLAND's rotation model](https://github.com/robmitchellengineering-hub/pacland/blob/d338ca08da6fbbee50fa0821a0904e2e0448a457/scripts/h-reconstruction/results/deck-prime-bridge/CONIC.md). The binary columns are the mod-2 reduction of the [16 archived deck actions](https://github.com/robmitchellengineering-hub/pacland/blob/d338ca08da6fbbee50fa0821a0904e2e0448a457/docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json), with bit i encoding row i.

## Which information is needed?

Take the 24 projective points of x²+y²+z² = 0 over F₂₃. The full projective conic permits reparametrisation by fractional linear transformations. We use slopes of chords through one point, taking the tangent slope there. The replay enumerates all 12,144 invertible two-by-two matrices up to scalar in that parameter. Conjugating the recovered rotation action gives 506 distinct subgroups, all compatible with the bare conic. Thus an invariant choice of this particular subgroup from the bare conic is impossible. The count refers only to this projective orbit.

An extra measurement comes from L = 2Z³ + Z(1,1,1). For each point take a shortest nonzero lattice vector reducing to that projective line, modulo sign. A search by complete Euclidean balls gives a unique shortest direction per point, squared length 115, of shape (±3,±5,±9) in some order. The search uses no rotations. The conic normalisation and integral lattice are inputs.

Join each point to its three nearest distinct directions using absolute inner product. The three largest values are 111, 99 and 97, followed by 87. The neighbour relation is mutual. We discard weights, coordinates, signs and rotation labels. The resulting abstract graph has 24 vertices and 36 edges.

## Recovering the symmetry

The code in solve.py considers only adjacency and exhaustively enumerates graph automorphisms. Partial bijections must preserve both edges and nonedges. It finds precisely 24 automorphisms acting regularly. Conjugation on the four subgroups of order three gives all 24 permutations, hence an explicit S₄ action. Its involutions give six transpositions and three double transpositions. Restoring coordinates verifies equality as permutation sets with the signed-permutation projective action. Each half-turn's 12 exchanged pairs have concurrent chords, giving the nine axes. Normals of the four dependent triples of edge axes recover the body diagonals. All 64 subset ranks of the six edge axes match the binary ranks after subtracting one per plane, with 24 compatible labellings.

There is also a short argument for the graph result. Enumeration of cycles through edges yields three intrinsic classes, each a perfect matching. Each vertex has one edge in a square only, one in a hexagon only and one in both, counting just lengths four and six. A graph automorphism fixing one vertex must fix all its neighbours, then all vertices by connectedness. The 24 projective signed permutations already act transitively, proving the claim. One-neighbour and two-neighbour graphs have additional automorphisms. Three is minimal in this nested nearest-neighbour family.

## Minimum number of positive edge observations

This is a separate problem. Assume the conic points have coordinates and the hidden graph is a projective image of our template. Enumerate all 506 placements. A positive observation says that a specified unordered pair is an edge. It supplies no distance or ordering.

Every single true edge leaves 66 candidates. All 630 pairs of distinct true edges leave at least two. Among 7,140 triples of true edges, exactly 1,404 leave one. The four consecutive points

    (1,20,6)    (1,6,20)    (1,4,12)    (1,15,2)

supply three true edges in this order. The survivor counts are 506 → 66 → 6 → 1. This is the smallest possible positive witness in the stated model. It is a retrospective reconstruction within a known family. It is not a guarantee for three arbitrary queries or an independent prediction on new data.

For an ordered simple path A,B,C,D use homogeneous conic parameters and the cross-ratio [A,C][B,D]/([A,D][B,C]), where brackets denote two-by-two determinants. The convention matters. It is unchanged by reversing the path. The replay exhausts 144 such paths up to reversal.

| Cross-ratio mod 23 | Placements remaining |
|---|---:|
| 7, 10, 18 | 1 |
| 6, 19, 21 | 2 |
| 5 | 3 |

Every full three-edge star leaves two placements. Among simple paths, 48 paths of length 11 still leave two, but every one of the 22,320 paths of length 12 identifies its placement. Length here counts edges. These claims transfer to each candidate by projective symmetry. Shortest successful and shortest guaranteed are different questions.

The graph recovers the abstract group. The supplied projective coordinates enable axis recovery. The H lattice gives the observation rule. Neither uniqueness of the integral lattice from the graph nor identification of universal H follows.
