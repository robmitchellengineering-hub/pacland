# The mod-20 law for the norm-five move

28 December 2026 · Paper proof and exact polynomial replay

## What the residue determines

Let p be any odd prime other than 5. Work in an algebraic closure of F_p.
Choose i with i² = −1, put g = 1+2i and set

~~~text
r = (1+2i)/(1−2i) = (−3+4i)/5.
~~~

The projective order k of the quaternion gate 1+2i is the order of the
eigenvalue ratio r. Indeed the two eigenvalues are distinct and nonzero.
Changing the root interchanges them. This inverts r and simultaneously
reverses i throughout the formulas.

For p ≡ 1 mod 4 take the cyclic group F_p* of order N=p−1. For p ≡ 3
mod 4 take the norm-one subgroup of F_(p²)* of order N=p+1. In the latter
case Frobenius interchanges the eigenvalues, so r lies in this subgroup.
In either case 4 divides N.

Define the reference order B as N for nonsquares in this cyclic group
and N/2 for squares. The defect d=B/k is an integer. Here is the complete
quartic symbol, with no generic-prime qualification.

| p mod 20 | Torus | r^(N/4) | B | d |
| --- | --- | --- | --- | --- |
| 1 | split | 1 | N/2 | even |
| 9 | split | −1 | N/2 | odd |
| 13 | split | −i | N | odd |
| 17 | split | i | N | odd |
| 3 | nonsplit | −i | N | odd |
| 7 | nonsplit | i | N | odd |
| 11 | nonsplit | −1 | N/2 | odd |
| 19 | nonsplit | 1 | N/2 | even |

**The defect is even exactly at p ≡ ±1 mod 20.** On PACLAND's original
split domain this reduces to p ≡ 1 mod 20. Equivalently, r is a fourth
power in the specified torus exactly in the even rows. For nonsplit p this
must be tested inside the torus.

## Proof by fifth roots of unity

This proves the required special reciprocity identity directly. It needs
no choice of a primary Gaussian prime. Let z be a primitive fifth root of
unity, and define

~~~text
A = z − z⁴,             B₀ = z² − z³,
D = z + z⁴ − z² − z³,   T = A + i B₀,   U = A − i B₀.
~~~

Expand using 1+z+z²+z³+z⁴=0 and i²=−1. One gets

~~~text
D² = 5,        TU = −5,        T² = −(1+2i)D,
T⁴ = 5(−3+4i) = 25r.
~~~

In particular T and D are nonzero. Let c be the quartic character of p
modulo 5, taking values 1,i,−i,−1 on 1,2,3,4 respectively. Sending z to
z^p permutes the four terms of T. On D it gives D^p=c²D. Consequently
5^((p−1)/2) = D^(p−1) = c². On T the same permutation, accounting also
for i^p, gives the two cases below.

* **Split.** Frobenius fixes i, so T^p=c⁻¹T. Then
  r^((p−1)/4) = T^(p−1)/5^((p−1)/2) = c⁻¹/c² = c.
* **Nonsplit.** Frobenius negates i, so T^p=cU. Then
  r^((p+1)/4) = T^(p+1)/5^((p+1)/2) = −5c/(5c²) = −c⁻¹.

This gives the eight rows. To see the defect statement, write r=h^a for
a generator h of the cyclic torus. Then N/k=gcd(a,N). If the quartic
symbol is ±i, a is odd and B=N. For −1, a is 2 modulo 4 and B=N/2.
For 1, a is divisible by four and B=N/2. Thus d has exactly the stated
parity. This also proves the index interpretation directly.

## Limits and reproducibility

The law gives k dividing N/4 in the even rows and exactly the full
2-part of B in all odd rows. It does not specify k in general.

| p | p mod 20 | N | k | d |
| --- | --- | --- | --- | --- |
| 13 | 13 | 12 | 12 | 1 |
| 73 | 13 | 72 | 24 | 3 |
| 41 | 1 | 40 | 10 | 2 |
| 241 | 1 | 240 | 30 | 4 |
| 401 | 1 | 400 | 25 | 8 |

Even the last three primes agree modulo 40. No density or maximal-order
theorem follows from this table. The order of a squared gate is k/gcd(k,2).
See [the three based paths](SQUARED-GATE-PATHS.md) for the distinction.

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant verify h-gate-mod20
python3 -m pacland.sextant h demo gate
echo '{"p":19}' | python3 -m pacland.sextant h gate -
~~~

[The checker](verify_gate_mod20.py) reduces the displayed identities and
Frobenius substitutions symbolically over the integers modulo the two
defining polynomials. It also checks all 1,227 admissible primes through
10,000 by direct scalar return and compares split orders with the earlier
eigenvalue program. [The command](../../../../src/pacland/h_gate.py) accepts
primes through 1,000,000 to bound the direct iteration. The proof has no
such cutoff. These are model calculations. Neither an external observation
nor Lean verification is claimed.

## The quartic law is the unique congruence layer

The mod-20 quartic law is congruence-determined (proved via fifth roots of unity). The **cubic**
and higher characters are **not**: there is no modulus `m` such that `p mod m` determines whether the
golden unit `r` is a cube — the same residue class contains both (e.g. `p ≡ 1 mod 12` holds for both
`37` (not a cube) and `157` (a cube)). The cubic character depends on the Eisenstein factorization of
`p` (`p = ππ̄` in `ℤ[ω]`), so it is governed by **cubic reciprocity**, not a congruence. The
higher-primary defect profile in `gate(p)` is therefore *computed*, and only its 2-primary part is the
proved mod-20 theorem. A cubic/septic reciprocity law is the open step to make the full defect profile
predictable without iteration.
