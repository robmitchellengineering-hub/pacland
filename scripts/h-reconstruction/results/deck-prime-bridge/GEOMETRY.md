# Recovering the 91 spaces from their intersections

**Finite reconstruction result.** For the graph in [intersections.json](intersections.json), the full automorphism group is PGL₂(F₁₃). The graph determines a 14-point action and one collection of four disjoint pairs at each vertex, up to relabelling. After choosing a vertex, exactly one set of six automorphisms is invariant under conjugation by its stabilizer and sends every vertex to six distinct other vertices. This set agrees with the norm-5 moves for the original base vertex.

The graph was obtained from the [calibrated exchange model](EXCHANGES.md). Removing the labels tests recoverability from incidence alone. It supplies no independent observations of prime dynamics.

## Replay

Run in this directory with Python 3.10+ and assertions enabled.

```sh
python3 geometry.py
python3 check_relabelling.py
python3 compare_geometry.py
```

The first two programs use only the standard library. The comparison uses the checked-out PACLAND sources, the pinned inputs and SymPy 1.14. Each JSON row gives the zero-based neighbours of one vertex. Row 0 designates the original collection. Adjacency means a nonzero intersection. No intersection weights, moves, point coordinates or quaternion labels are in the file.

## Automorphism proof

1. Mark one vertex and repeatedly split colour classes by neighbour counts in every colour. This intrinsic partition has sizes 1, 4, 6, 8, 12, 12, 24, 24.
2. Choose a second vertex for which the ordered two-anchor partition becomes discrete. An automorphism must preserve the canonical colours when anchors are mapped in order. A putative image of this pair determines at most one automorphism. Across the 91 first-anchor choices there are exactly 2,184 possible image pairs. The checker constructs a permutation for each and tests every edge. All pass. In particular the stabilizer has order 24.
3. Conjugation on the fourteen subgroups of order 13 gives a faithful action. Choose one such subgroup, label its point by infinity and use a generator to number the other 13 cyclically. The program compares the entire induced permutation set against all normalized fractional linear transformations. Equality identifies the group as PGL₂(F₁₃) in explicit coordinates.
4. Each vertex stabilizer has orbits of sizes 6 and 8 on these points. In the octet each point stabilizer fixes just two octet points. This gives the four pairs intrinsically. Their binary indicators regenerate the four-dimensional space. Across all 4,095 distinct unordered vertex pairs, 3,003 intersections are zero and the remaining lines split into 546 of weight two and 546 of weight six. Every intersection reproduces the supplied adjacency.

Three shuffled labellings reproduce the transported group and moves. Three degree-preserving edge switches fail the certificate.

## Which moves are forced?

An invariant set under the chosen stabilizer is a union of conjugation orbits. The orbits of size at most six have sizes 1, 3, 4 and six copies of 6. All but one have a fixed point or a collision somewhere among the 91 vertices. Such a defect persists in any larger union. The surviving six form an inverse-closed set that generates all 2,184 permutations. The six-neighbour condition is an explicit model assumption. The graph has degree 24. The six moves need not follow intersection edges.

Breadth-first search on group elements, retaining the whole permutation instead of just the current vertex, gives these minimum word lengths for returns to the chosen vertex.

| Permutation of the four pairs | Number | Shortest length |
|---|---:|---:|
| Identity | 1 | 0 |
| Four-cycle | 6 | 3 |
| Double transposition | 3 | 6 |
| Three-cycle | 8 | 6 |
| Transposition | 6 | 7 |

Each move cubed gives a four-cycle. The comparison matches all six moves and all 24 returns against the original shell permutations and the stored word automorphisms under one alignment. This is a finite permutation comparison. The central sign and an infinite lift are separate questions.

## A cross-prime test with explicit words

In the joint projective model the orders of a single norm-5 move at 13, 17 and trial 29 are 12, 16 and 14. Raise each of three independent axis moves to the indicated power and include conjugates by those three moves. Each resulting generator is the identity on the other two coordinates. The computed sizes reach the full PSL₂ bounds because every exponent is even and each generator has square determinant class.

| Supported prime | Power | Subgroup order |
|---|---:|---:|
| 13 | 112 | 1,092 |
| 17 | 84 | 2,448 |
| 29 | 48 | 12,180 |

This rederives the joint size recorded in handoff §23.35 and supplies independent-factor witnesses. Norm 5 is nonsquare at 13 and 17 and square at 29. Thus determinant parity adds exactly one common factor of two. The image has order 65,119,541,760. Projection to 13 has kernel PSL₂(F₁₇) × PSL₂(F₂₉) of order 29,816,640. This is the kernel inside the finite joint image.

A concrete next observation is a repeated move on independently marked data. Its 84th power fixes the entire 91-space action and the trial 29 shell, with order four at 17. Its 48th power fixes the 91-space action and the 17 shell, with order seven at trial 29. The 112th power has order three at 13 alone. Compare these on one simultaneous marking. They discriminate lifts invisible in the 91 spaces. They do not establish that 29 is the fourth prime or that there is a unique universal H.
