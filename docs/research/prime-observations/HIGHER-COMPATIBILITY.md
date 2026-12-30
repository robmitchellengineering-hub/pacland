# Higher-order H compatibility: proper projections, Smith obstructions and active precision

29 December 2026. Builds on PR #818 and COMPATIBILITY.md.

## 1. Proper projection order is not a universal stopping rule

For the common minimum squared norm shell of a tuple of distinct primes,
write C for its finite set of full observations. Let J_a(C) be the natural
join of every a-coordinate projection, all taken from this **same** shell.
Then C is contained in J_(k-1)(C), which is contained in all lower-order joins.

Exact finite data (false tuples = joined minus genuine):

| Primary primes | Genuine | Pair false | Triple false | Four-way false | Five-way false |
|---|---:|---:|---:|---:|---:|
| 3,5,7,11 | 96 | 72 | 0 | — | — |
| 5,7,11,13 | 192 | 3456 | 24 | — | — |
| 7,11,13,17 | 576 | 12960 | 96 | — | — |
| 11,13,17,19 | 960 | 37632 | 384 | — | — |
| 13,17,19,23 | 1728 | 99072 | 432 | — | — |
| 17,19,23,29 | 2304 | 216576 | 120 | — | — |
| 19,23,29,31 | 5568 | 432192 | 2112 | — | — |
| 23,29,31,37 | 3264 | 552288 | 336 | — | — |
| 3,5,7,11,13 | 576 | 20160 | 840 | 0 | — |
| 5,7,11,13,17 | 1728 | 143424 | 2760 | 0 | — |
| 7,11,13,17,19 | 768 | 149376 | 96 | 0 | — |
| 11,13,17,19,23 | 3648 | 1286592 | 8160 | 48 | — |
| 3,5,7,11,13,17 | 2304 | 578304 | 57984 | 0 | 0 |
| 5,7,11,13,17,19 | 4608 | 2898432 | 197520 | 192 | 0 |

The four-prime and five-prime examples refute any claim that binary or
ternary compatibility suffices universally in the marked shell model.
The five-prime example even defeats **all four-prime projections**.
The two six-prime cases do not refute five-projection sufficiency.
No claim of unbounded necessary arity is made.

Each nonempty level in higher.json contains an explicit false tuple and
a witness primitive lift for every local projection, not merely cardinalities.

## 2. Discover measurements without enumerating every witness matrix

Suppose the observed tuple is false but joins locally, and let F_S be the
finite fibre of primitive directions that could have generated the projection
on scope S. The scopes cover all primary coordinates. Choose one witness
from every fibre. For any chosen primitive anchor u, the gcd D of the
coordinates of u cross v for all other chosen witness columns v equals the
second determinantal divisor of the whole column matrix.

Proof: modulo every positive integer m, vanishing of all anchor-relative
minors is equivalent to projective proportionality to u, by a unit pivot
modulo each prime power and CRT. That is equivalent to vanishing of every
minor. The two gcds have identical positive divisors (including the all-zero
case), hence are equal. A false tuple precludes all witnesses coinciding.

With current precision b, retain only local cross divisors divisible by b.
Start with D=0 for the anchor. For each remaining fibre update the possible
divisors by gcd(current, local). If x divides y, x can be discarded from the
existential survival profile: gcd(x,z) divides gcd(y,z) for every later z.
Zero dominates all divisors. This gives exact **divisibility-antichain
dynamic programming**, avoiding the direct product over all witness choices.
It preserves the possible surviving moduli, not counts of witness matrices.
It can still be expensive and does not imply polynomial-time complexity.

After taking the union over anchors, choose the smallest integer multiple
of b that divides none of the retained maximal positive D. This is the
exact least extending modulus under the selected cost metric. A genuine
tuple can use one common lift throughout and is never discarded.

## 3. The mod-45 rule also has a boundary

| Primary primes | Mod-45 pairwise false | Maximal determinant divisors | Least extending modulus |
|---|---:|---|---:|
| 23,29,31,37 | 24 | 90 | 135 |
| 3,5,7,11,13,17 | 624 | 90,180 | 135 |
| 5,7,11,13,17,19 | 720 | 90,180,630,900,3150 | 135 |

These are the only mod-45 binary join failures among the 14 cases above.
Mod 90 leaves them all. Higher precision mod 27 (with mod 5) closes each.
The finite claim is not that 135 is universally sufficient. Alternatively,
all four projections in the five-prime counterexample close with mod 3;
all triple projections in (5,7,11,13) close with mod 2. Those are exact
minimal repairs starting with no tag (mod 1).

## 4. Scope overlap: a non-enumerative sufficient guarantee

Let R bound squared Euclidean norms of primitive directions. Given two
scopes S,T whose witnesses have equal additional projective labels modulo m,
their cross product is divisible componentwise by

    w(S,T) = lcm(m, product of primary primes indexed by S intersect T).

If w(S,T)>R, the cross product must vanish since its Euclidean norm is
at most R. Thus the two primitive directions coincide up to sign.
Build a graph of scopes and keep edges with w>R. If it is connected,
all witness directions coincide, and as the scopes cover every coordinate
the reconstruction is genuine. This is a sufficient, not necessary, test.

A maximum spanning tree of the complete weighted scope graph maximizes
the minimum edge weight and gives a compact certificate: if its bottleneck
exceeds R, no false global tuple can survive. This uses overlap geometry
and a height bound without solving or enumerating every false tuple.
The argument extends to primitive integer vectors in any finite dimension
using wedge products and their Euclidean norm, in the fixed common frame.

The exact data-driven antichain selector and the conservative overlap-tree
guarantee are complementary. The first finds a minimal closure measurement
for the enumerated finite shell; the second supplies an a priori bound
for any compatible actual witnesses in a bounded-norm model.

## 5. Reproduction and Sextant

* `python scripts/h-reconstruction/verify_prime_higher.py`
* `PYTHONPATH=src python -m pacland.sextant h demo prime-higher`
* `PYTHONPATH=src python -m pacland.sextant h demo prime-hierarchy`
* `higher.json` — full hierarchy counts, local witnesses, minimality certificates.
* `higher_compatibility.py` — prefix join, anchor/divisor antichain,
  bounded scope-tree certificate; API supports 3–6 increasing odd primes,
  product <=2,000,000. Selector refuses if finite candidate limit exceeded.

Checks: independent complementary-facet join, independent direct CRT
Cartesian join, exhaustive cross-minor controls on seeded five-fibre
witness problems, concrete source-lift validity and mutation/minimality
tests. No Lean or external result is asserted. No general complexity class
separation, no full underlying universal H identification, and no inference
of retained tags from unlabelled projections.

Next: expose arbitrary scope families and measurement cost to the general H
constraint compiler; apply the same determinantal method to independent
integral observations rather than only the prime conic model.
