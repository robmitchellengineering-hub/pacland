# Three shared generators for the rational and quaternion calculations

28 December 2026 · Presentation 0 · calibrated slope 2 · paper argument with Python checks

[Follow-up calculation](GATE-SIGN-ACTION.md) identifies the index-two character, computes the derivation on the squared logarithms and checks the change of coordinates through degree seven.

## A common subgroup

Use the tree and signs in [flat_holonomy.py](flat_holonomy.py). Write C,X,Y,Z
for the logarithms of 19,26,27,28 in [the rational model](ALL-ORDER-ACTION.md).
A signed label is an oriented based generator. Negative means inverse.

| Letter | Based path | Primitive quaternion numerator | Degree-one logarithm |
| --- | --- | --- | --- |
| 1 | [21,−19] | −3+4i | Y−Z |
| 2 | [−12,24] | −3+4j | 2C−2X+Y−2Z |
| 3 | [11,15] | −3+4k | Z |

The three primitive numerators have norm 25 and are divided by 5 in SU(2).
They are exactly the squares of the normalized norm-five axes. All three
paths vanish in both the four-bit deck and the four-involution free product.
The tree edges cancel in each path. For example 21 and 19 expand to
[21,23,3] and [19,23,3]. Inverting the second cancels their common tail,
leaving two copies of the raw quaternion 1+2i.

The individual gate has a genuine obstruction in this marking.
[The earlier holonomy replay](flat_holonomy.py) gives equal norm parities at
5 and 17 on every generator. These parities add under multiplication and
survive removal of common factors, which divides the norm by a square.
A single axis of norm 5 violates that equality, even projectively. Thus a
raw edge and a based loop must be distinguished. The order k of the raw
gate in [the mod-20 calculation](GOLDEN-GATE-MOD20.md) becomes k/gcd(k,2)
on its square. This refers to the reduced primitive quaternion. At primes
where a tree factor is singular one must cancel over the rationals first.
No reduction of the entire representation at a bad prime is assumed.

## An exact word algorithm on this subgroup

Reduce the integer Hamilton algebra modulo 5. Send i to diag(2,−2) and
j to the matrix with rows (0,1) and (−1,0), and send k to their product.
These satisfy the quaternion rules. The images of 1,i,j,k are independent
and determinant equals norm. Each signed squared letter has nonzero rank
one. The product of two letters vanishes modulo 5 exactly for inverse
neighbors. In fact their scalar product term is 9 on different axes,
9−16 on repeated equal letters and 9+16 on inverse neighbors, and the
inverse product is the scalar 25.

A product of rank-one matrices is nonzero whenever all adjacent products
are nonzero. Write each matrix as a column times a row and multiply the
intervening nonzero scalars. Thus every nonempty freely reduced word is
nonzero modulo 5. Its norm is 25 to its length. A scalar with that norm
would vanish modulo 5. This proves projective freeness, hence also
freeness of the three based paths. The same argument shows every reduced
product is primitive, since only 5 could divide all four coordinates.

For a primitive target q, a first letter a must satisfy that conjugate(a) q
is divisible coordinatewise by 25. There is at most one such letter.
Indeed, for two distinct possible letters a,b, both conjugates would
annihilate the nonzero matrix of q modulo 5. Their kernels are the image
lines of a and b. Those lines are distinct since conjugate(a) b is nonzero
modulo 5. If there is a letter, strip it by dividing conjugate(a) q by 25.
The norm drops by a factor 25. Reject a nonintegral step, inverse neighbors,
or a terminal value other than ±1. Reversing these equations proves
sufficiency. The residual sign is reported separately. A negative sign
gives projective membership only, since no nonempty reduced word is scalar.
This handles the sign of a supplied target without choosing an external
marking or resolving a general sign ambiguity.

## Where the filtered action enters

Let L₁,L₂,L₃ be the logarithms of the three paths in the rational completion M.
Modulo C their degree-one rows in X,Y,Z form the matrix

~~~text
 0   1  −1
−2   1  −2
 0   0   1
~~~

Its determinant is 2. Assuming the graded theorem of ALL-ORDER-ACTION,
the map from the completed free Lie algebra on three letters to M taking
them to the L's is injective. On degree one the projection is invertible
over ℚ. On each degree at least two the central direction disappears from
brackets, so the graded map is exactly the free Lie change of basis and
is bijective there. A nonzero series has a first nonzero degree, proving
injectivity. Successive lifting by degree and completeness recover every
element with degree-one part in the indicated span.

In particular the image is the closed ideal given by the kernel of the
linear functional taking the sum of the C and X coordinates of degree one.
The functional kills brackets and takes value 1 on C. This gives another
semidirect presentation of M with complement ℚC and free generators the
three loop logarithms. Here the second logarithm has C component 2.
Transport the derivation by evaluating [C,Lⱼ] and expanding it in this
new ideal degree by degree. The old X,Y,Z coefficients cannot simply be
renamed. The determinant gives no invertible integral or mod-two change of
basis.

The discrete subgroup also injects into this rational model. In the
completed tensor algebra on three formal letters, send the three free
generators to their exponentials. For a nonempty reduced word collect
successive powers on a common axis into runs. The coefficient of the
monomial with one letter per run is the product of the signed nonzero run
exponents. Omitting any run leaves too few runs, so no other terms contribute.
Together with the Lie injection and BCH this proves faithfulness there.
The argument concerns all formal degrees. A fixed truncation can miss words.

There is no implied homomorphism from the entire rational completion to
SU(2). In fact each finite nilpotent quotient misses some word detected by
the quaternion image, since the shared free subgroup has nontrivial
commutators at arbitrary depth. The older free-corank-one result concerns
free **quotients** of the full group and is compatible with this subgroup.

## Run it

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant verify h-gate-paths
python3 -m pacland.sextant h demo gates
echo '{"quaternion":[113,-384,384,288],"degree":2}' | python3 -m pacland.sextant h gates -
~~~

The inverse example recovers [1,2,−1,−2]. Its first filtered difference is
2[X,Y]−2[X,Z]−[Y,Z]. The [checker](gate_paths.py) tests 25 norm parities,
the projection table, the three paths and both signs of all 937 reduced
words of lengths zero through four. These checks support the paper argument.
They do not establish arbitrary-source uniqueness or a Lean theorem.
