# Exact global-compatibility measurement discovery

29 December 2026. Continuation of the three-prime experiment and PR #817 handoff.
This is a finite marked rotation-lattice result, with an elementary general
integral criterion. It does not assume RH or any Millennium-problem result.

## 1. Source of the obstruction

Let the candidate shell in L = 2Z³ + Z(1,1,1) be the first nonempty
admissible shell searched by joint.minimum (multipliers 1 through 5 of
the product of the primary primes). Keep all witnesses, not one per tuple.
Divide each by its coordinate gcd and keep its direction modulo simultaneous
sign. Primary reductions are defined because all original lifts are nonzero
modulo each input prime.

For a false triple (a,b,c), take u in the (a,b) fibre, v in the (a,c)
fibre, w in the (b,c) fibre. No two can be the same primitive direction:
their two pair observations would already cover all three coordinates.
Let A be the integer matrix with columns u,v,w and let D be the gcd of
all its 2×2 minors. Thus D is positive and is the second determinantal
divisor (the first is 1 by primitive columns). In Smith normal form the
second invariant factor is D. Explicitly it is the gcd of the components
of u×v, u×w and v×w.

**Exact criterion.** For any positive integer modulus m the three directions
have the same projective label over Z/mZ iff m divides D. A projective label
here means a unimodular vector modulo multiplication by a unit, not
normalization of an arbitrary nonunit pivot.

Proof: equality up to units makes all 2×2 minors zero mod m. Conversely,
work modulo each prime power dividing m. Some coordinate of u is a unit,
so vanishing of the minors forces v and w to be multiples of u; primitivity
forces these multiples to be units. CRT combines the proportionalities.
For m=1 the tag is trivial and the criterion is vacuous.

Therefore a false tuple survives precisely when *some* witness triangle's
D is divisible by m. A genuine tuple always survives because its original
lift supplies all three pairs with identical tags. This is a complete
criterion for the finite shell, not a statistical correlation.

## 2. Discover the next measurement instead of guessing gates

For an existing common modulus m0, retain all D divisible by m0, taking
their quotients D/m0. The smallest integer k >= 1 dividing none of those
quotients is exactly the least multiple m0*k which eliminates every false
tuple. Every rejected k has at least one explicit false tuple and divisor.
The metric is modulus size, not computational time or a general measurement
cost. The algorithm uses the enumerated source model to design additional
measurements; the labels must be observed/retained from actual generating
lifts, not fabricated from unlabelled binary projections.

A universal finite-shell termination guarantee follows from
||u×v|| <= ||u|| ||v|| <= R, where R bounds every squared primitive norm.
Some cross product is nonzero, so D <= R. In particular m > R always
separates different primitive directions. For a false triangle any pair of
witnesses shares a primary prime p. Its nonzero cross product is divisible
by lcm(m,p), hence lcm(m,p) > R for even one of these pairs is enough to
exclude false triangles. This bound is conservative.

For arbitrary dimensional primitive columns replace cross products by
2×2 minors. For k primary observations, a collection of witnesses for
every pair determines the tuple whenever all witnesses share a single
primitive direction. A false tuple must therefore have rank >= 2 in its
witness matrix; the same determinantal-divisor criterion applies to all
its columns. With norm bound R, m > R again enforces equality of directions.
This is a general sufficient bound, not a claim of bounded arity or an
efficient implementation of the higher-order join. It does not imply a
polynomial-time algorithm in the bit-length of the primary primes.

## 3. Results

23 consecutive odd-prime triples through 101, all genuine triples retained.
The previous 18-window run stopped at 73. The added windows expose one more
failure of the fixed mod-15 label.

| Primary triple | Genuine | False before tags | False mod 15 | Surviving D (tuple counts) | Least multiple of 15 |
|---|---:|---:|---:|---|---:|
| 29,31,37 | 672 | 2448 | 96 | 30 (48), 60 (48) | 45 |
| 67,71,73 | 5664 | 116376 | 48 | 15 (48) | 30 |
| 89,97,101 | 2568 | 10344 | 120 | 15 (120) | 30 |

Counts in the D column count distinct (false tuple,D) pairs, not all
possible witness triples. The other 20 windows already close at 15.
Modulus 45 (prime-power precision 9, alongside 5) closes all 23.
Forty further seeded triples drawn from odd primes through 101 also
closed at 45 in a separate direct-label control; this is not a proof
that 45 works for all triples.

The 29-window explains why *adding prime 2* alone does not solve the
problem: all its surviving D are even. The 67- and 89-windows are different:
their obstructions have D=15, so adding 2 is sufficient there. The extra
3-adic digit at precision 9 separates all three examples. The general
algorithm does not rely on a predetermined preference for 3, 5, or 2.

## 4. Sextant integration and reproducibility

- `src/pacland/h_primes/compatibility.py`: exact profiles, residual check,
  measurement selection, CRT projective direct replay.
- `PYTHONPATH=src python -m pacland.sextant h demo prime-compatibility`
- `echo '{"primes":[67,71,73],"base_modulus":15}' | PYTHONPATH=src python -m pacland.sextant h prime-compatibility -`
- `python scripts/h-reconstruction/verify_prime_compatibility.py`
- `compatibility.json`: 23-window results with rejected smaller moduli and
  concrete false tuples. Replay checks each of them by direct prime-power
  normalization and pair joins, and independently enumerates coordinate boxes
  for all three failing windows. This is a Python exact-integer certificate,
  not a kernel-checked Lean theorem.

## 5. Implications and next frontier

This is an operational form of integral gluing: rank-one compatibility after
reduction is controlled by the second Smith invariant, so the obstruction
selects precision. It is related to the existing H Smith-normal-form and
active-measurement approach, but is not a proof that the arithmetic motif,
the full universal H, and these finite shells are identical. It is not a
new primality test or a P vs NP / VP vs VNP result.

Next: implement the general multi-column criterion for four or more
primary observations, measure pairwise versus triplewise joins, and give
the H constraint compiler an explicit finite fibre and measurement-cost
interface. Then test independent H observations besides the conic model.
