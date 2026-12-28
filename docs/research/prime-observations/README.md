# Prime observations in Sextant

29 December 2026 · Finite experiments in the marked PACLAND rotation lattice

The three historical studies and the new joint test share one implementation under [pacland.h_primes](../../../src/pacland/h_primes). Replays read the original integral deck matrices and regenerate archived data in a temporary directory. A mismatch fails the check. The [interactive page](../../../web/h-primes.html) computes pair formulas in the browser and shows the archived prime-23 and three-prime results separately.

## Run it

From a checkout with Python 3.10+ and the PACLAND dependencies installed, use these commands.

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo prime-orbits
python3 -m pacland.sextant h demo prime23
python3 -m pacland.sextant h demo prime-pair
python3 -m pacland.sextant h demo prime-triple
python3 -m pacland.sextant h demo prime-tags
echo '{"p":73}' | python3 -m pacland.sextant h prime-orbits -
echo '{"p":109,"q":127}' | python3 -m pacland.sextant h prime-pair -
echo '{"primes":[5,7,11]}' | python3 -m pacland.sextant h prime-triple -
echo '{"pairs":[[[1,20,6],[1,6,20]]]}' | python3 -m pacland.sextant h prime23 -
~~~

The same requests work with a JSON input file instead of stdin or via Python using `pacland.h_tools.run(task, payload)`.

| Operation | Input and output | Evidence |
|---|---|---|
| prime-orbits | Odd prime p ≤ 100003. Exact orbit sizes, applicable axes, binary match counts and cross products. | [304 primes and all 64 subset ranks](conics/README.md) |
| prime23 | Array of positive observed pairs on the conic. Returns placement count and additional edges common to all surviving placements. | [506 placements and unlabelled graph](prime23/README.md) |
| prime-pair | Odd primes p < q < 2p up to 100003. Tests the cube criterion at squared length pq. Reports shared edge blocks for eligible twins. Full minimum shell computed when pq ≤ 4000000, otherwise null. | [Twin and close pairs](pairs/README.md) |
| prime-triple | Increasing odd primes, product ≤ 1000000. Compares all triples from the first admissible common squared norm with the join of their pair projections. Returns one extra triple and three pair witnesses when available. | [Triple calculation](joint.json) |
| prime-tags | Empty input object. Fits and evaluates shape labels on the fixed 17,19,23 shell. | [Labels and lower bound](joint.json) |

The minimum-shell routine tests multiples one through five of the prime product. Any failure to find a lift in this range is reported as inconclusive. These bounds keep the interactive computations finite.

## A three-prime obstruction

For primes 17, 19 and 23, the product is 7429. The first three multiples are 5, 2 and 7 modulo 8. None can be the squared length of three integers of the same parity. The fourth multiple, 29716, is attained.

Reduce every vector of this squared length projectively at the three primes, excluding zero reductions. There are 240 distinct triples. Drop one coordinate in turn to obtain three tables with 144, 240 and 144 pairs. Recombining the tables on equal points yields 672 possible triples. Of these, 432 have no common vector on this shell.

For example take the points (0,1,4), (1,1,6), (1,19,11), in that order. These three vectors each have squared length 29716.

| Pair witnessed | Vector |
|---|---|
| 17 and 19 | (68,144,66) |
| 17 and 23 | (68,96,−126) |
| 19 and 23 | (130,−60,96) |

No vector at that length realises all three points. The replay independently exhausts a signed coordinate box and checks the full table. All pair tables in this study are projections of the same shell. Using the minimum for each individual pair would define a different experiment.

## Why three shape labels suffice and two fail

Retain a label on every pair from the vector that generated it. Join only rows with identical labels, then forget the label. A shape is the sorted triple of absolute coordinates. There are ten shapes. The replay searches partitions of these shapes and scores spurious output triples after dropping labels.

| Label | Shapes |
|---|---|
| A | (12,94,144), (36,112,126), (66,68,144), (94,96,108) |
| B | (14,36,168), (30,96,140), (32,66,156) |
| C | (14,72,156), (60,96,130), (68,96,126) |

These three labels give exactly 240 triples. For the lower bound, focus on (14,72,156). If it shares a label with any one of (12,94,144), (14,36,168) or (32,66,156), that pair of shapes alone produces 24 false triples. With two labels those three other shapes must all share the opposite label. Putting them together also produces 24 false triples. Adding shapes to a label cannot remove a false triple. Exhausting all 512 binary splits up to colour exchange gives a best error count of 48.

An alternative label records the projective direction of half the vector modulo another prime. Modulo 2 or 3 leaves 120 extras here. Modulo 5 eliminates all extras using 15 different labels. These auxiliary directions need not lie on the conic of the auxiliary prime.

The three-label minimum applies to shape-constant labels fitted to this shell. Such labels are additional observed information. The original three pair tables alone cannot provide the missing data. This experiment does not prove uniqueness of H or rule out longer common lifts. No Lean check is claimed.

## Verification

~~~sh
PYTHONPATH=src python3 -m pacland.sextant verify h-prime-triples
python3 -O scripts/h-reconstruction/verify_prime_observations.py
PYTHONPATH=src python3 -m unittest discover -s tests -p test_h_prime_observations.py
node scripts/h-reconstruction/test_prime_web.mjs
~~~

The shared replay also backs h-prime-orbits, h-prime23, h-prime-pairs and h-binary-dependency. In the recovered edge labelling the binary star relations span the cut space of K4. They are not the cycle space in those same labels. For instance a star has four vertices of odd degree. The checker derives the three independent dependencies directly from the deck matrices. Graph relabellings, corrupted adjacency, inconsistent observations, generic planes and invalid prime inputs have separate controls.

## Why the six-plane rank rule holds

The replay finds one dependency on each vertex star. Both stars meeting an edge select the same nonzero vector on that edge. In these six selected binary lines, a sum of stars therefore has support exactly the cut between the chosen vertices and their complement. Since K4 is connected, the star map from four binary vertex labels has kernel the constant labels. This gives three independent relations. The full kernel has dimension 12 − 9 = 3, so these account for every relation.

A cut is supported inside an edge subset S exactly when the vertex labels are constant on each connected component of the graph with S deleted. Counting isolated vertices, write c for the number of those components. Modding out by the constant labelling leaves c − 1 relations. Thus

    rank(S) = 2 |S| − c(K4 minus S) + 1.

In particular, deleting any four edges leaves two components, giving rank seven. The six selected vectors represent the cographic matroid of K4. The remaining six independent dimensions contribute one per edge. Run `sextant h demo incidence` or `sextant verify h-rank-function`. Tests exercise all 720 edge labellings and a corrupted four-edge rank.

## Does the direction label transfer?

The [18-window comparison](windows.json) takes every three consecutive odd primes from 3 through 73. It records the number of spurious triples after retaining a common auxiliary direction on each pair. Divide by the gcd of the coordinates before projective reduction and keep every generating lift. The direction need not lie on the auxiliary conic. No shape partition is fitted here.

| Moduli for the direction | Windows with zero spurious triples |
|---|---:|
| 2 | 0 / 18 |
| 3 | 3 / 18 |
| 5 | 7 / 18 |
| 2 and 3 | 5 / 18 |
| 2 and 5 | 8 / 18 |
| 3 and 5 | 16 / 18 |

The two failures with 3 and 5 are (29,31,37) with 96 extras and (67,71,73) with 48. The windows overlap. They include the original (17,19,23) case and two small windows containing 3 or 5. Restricting the 3-and-5 test to the 16 windows disjoint from those auxiliary primes leaves 14 exact recoveries. These are descriptive finite counts. They do not estimate a universal success probability.

~~~sh
echo '{"primes":[29,31,37],"tags":[3,5]}' | PYTHONPATH=src python3 -m pacland.sextant h prime-triple -
~~~

The optional tags array takes one to four distinct primes. The output reports any overlap with the input primes, the number of additional accepted triples, and an example when the label fails. Tags must be retained during observation. They cannot be deduced from the unlabelled pair tables alone.
