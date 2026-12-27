# External anchor: H's prime dynamics is the Golden Gates construction

27 December 2026 · web research · sources: [Sarnak letter on Golden Gates](https://math.berkeley.edu/~zstier/sarnakletter.pdf), [Multi-Qubit Golden Gates (arXiv:2509.09047)](https://browse-export.arxiv.org/pdf/2509.09047), [Introduction to Shtukas and their moduli (Yun, arXiv:2411.10248)](https://ar5iv.labs.arxiv.org/html/2411.10248)

## The match

The H-reconstruction's prime dynamics is not an isolated arithmetic curiosity — it is the **Golden Gates**
construction of Sarnak and Parzanchevski, verbatim:

| H-reconstruction | Golden Gates |
|---|---|
| quaternion algebra `B = (−1,−1)` (Hamilton) | the quaternion algebra `B` (the "golden" one, localized at 5) |
| six norm-5 generators `1±2i, 1±2j, 1±2k` | the golden-gate generators (norm-5 elements of `B`) |
| `(5/p)` Legendre symbol selects `PGL₂` vs `PSL₂` | the Legendre symbol selects the two reduction classes |
| dense image in `SU(2)` | dense (Ramanujan-optimal) subgroup of `SU(2)` |
| orders 12/16/14 at 13/17/29 | the projective orders of the reduced golden gates |
| `ℤ[1/5]` localization | `D*(ℤ[1/5])` in the Sarnak letter |

The search result `D*(ℤ[1/5]) ⊂ PGL₂(ℝ₅) × (SU(2) × ℝ*)` is the exact arithmetic group: the golden
gate lives in the quaternion order localized at 5, and its reduction mod `p` lands in `PGL₂` or `PSL₂`
per `(5/p)`.

## Why this matters for "unravel the mysteries"

The Golden Gates theory was built for a concrete frontier problem: **optimal quantum gate synthesis**
(the Solovay–Kitaev theorem and its optimal, Ramanujan-expanding replacement). So H's prime dynamics is
*already* the arithmetic engine of an optimal single-qubit (and now multi-qubit) compiler. The "shadows"
that the H-reconstruction recovered are the **Frobenius reductions mod p**, i.e. the shtuka's Frobenius
structure — a bundle with Frobenius, whose moduli encodes Galois/Langlands data.

## The shtuka framing (Drinfeld, Yun, Lafforgue)

A **shtuka** = "bundle with Frobenius structure" (Drinfeld's FF-bundle), the function-field analog of
Shimura varieties/motives; its moduli stack drives the Langlands correspondence over function fields
(Drinfeld → Laumon–Rapoport–Stuhler → Lafforgue → V. Lafforgue's excursion operators). H's deck group
`(ℤ/2)⁴ = Gal(ℚ(√5,√13,√17,√29)/ℚ)` is the *Frobenius* side, and the recovered "shadows" are exactly
the Frobenius (mod-p) reductions — the shtuka's shadow data.

## Tentative identification (conjectural, not proved)

```text
the object   = the arithmetic quaternion algebra B = (−1,−1) over ℤ[1/5],
               with its Golden-Gates norm-prime generators (1±2i, 1±2j, 1±2k)
the shadows  = Frobenius reductions mod p  (Legendre (5/p) → PGL₂/PSL₂)
the payoff   = optimal SU(2) generation — quantum gate synthesis
```

This is a *candidate* external identification, consistent with every recovered shadow; it is not a
proof of uniqueness, and it does not by itself wire the filtered object `F̂ ⋊ ℚC` into the Golden
Gates/Langlands framework.

## Discovery (search engine, `golden_gate_search.py`)

Scanning primes `p ≡ 1 mod 4` up to 2000 (146 primes):

- **95 / 146 (65%) give maximal projective order** — `p−1` for `(5/p)=−1` (PGL₂), `(p−1)/2` for `(5/p)=+1` (PSL₂).
- The **order defect** `max/order` takes a discrete set: PGL₂ defects `{1,3,7,9,27}`, PSL₂ defects `{1,2,3,4,6,8,10,20,60}` — tied to the arithmetic of `p−1` and quadratic reciprocity.
- The golden gate is **generic (maximal order) for the majority of primes**, and the non-maximal primes are the arithmetic "special" ones — the analog of the Ramanujan/optimal condition in the Golden Gates theory.

This is a concrete, falsifiable prediction surface: for any new prime, H predicts the class, the exact
order, and whether it is maximal; the defect distribution is the arithmetic invariant to study next.

## Generic-order rule (residue class mod 40)

The *generic* (majority) projective order of the golden gate `1+2i` is determined by `p mod 40`:

```text
(5/p) = −1   p ≡ 13, 17, 33, 37 (mod 40)   →  PGL₂,  order = p−1        (maximal)
(5/p) = +1   p ≡  9, 29        (mod 40)    →  PSL₂,  order = (p−1)/2    (maximal)
(5/p) = +1   p ≡  1, 21        (mod 40)    →  PSL₂,  order = (p−1)/4    (defect 2)
```

The **non-generic** primes (higher defects `3,4,6,7,8,9,10,18,20,21,27,34,60`) are the arithmetic
"special" ones, governed by the full factorization of `p−1` and the 2-adic/`p`-adic structure of the
eigenvalue ratio `r = (−3+4s)/5`, `s² = −1`. So the clean, closed part is the mod-40 generic rule;
the defect refinement is the next number-theory theorem to extract.

Verified over all `146` primes `p ≡ 1 mod 4` up to 2000 (and 3000 in the correlation run).

## Defect conjecture (the index of the golden unit)

The eigenvalue ratio is the unit `r = (−3+4i)/5` (norm 1; the 3-4-5 rotation), a root of
`5x² + 6x + 5 = 0`. Its order mod `p` is the projective order, so the **defect `d = max/order` is the
index of `r` in the relevant cyclic group** — the arithmetic analog of the classical *index of the
golden ratio* `φ = (1+√5)/2` (Lucas/Fibonacci order).

Empirically (primes `p ≡ 1 mod 4`, `p ≤ 3000`):

- `PGL₂` (`(5/p)=−1`) defects `{1, 3, 7, 9, 27}` — defect `q` requires `q | p−1` and `r` to have
  order `(p−1)/q` (e.g. `p=73 → (p−1)/3`).
- `PSL₂` (`(5/p)=+1`) defects `{1, 2, 3, 4, 6, 7, 8, 10, 18, 20, 21, 34, 60}`; the 2-primary part
  `2,4,8` refines the generic `p ≡ 1,21 (mod 40)` family, but `v₂(p−1)` alone does **not** decide it
  (`41: v₂=3, d=2` vs `281: v₂=3, d=4`), so the index depends on `r` itself, not just `p−1`.

**Conjecture.** The defect of the golden unit `r = (−3+4i)/5` at `p` is the index of `r` in
`F_p* / (quadratic/4th-power structure)` — a "golden-unit index" problem in the same genus as the
golden-ratio index (Lucas sequences); the mod-40 generic rule is its first (closed) layer, and the
higher defects are governed by the factorization of `p−1` together with a Legendre-type symbol for
`r`. An exact theorem is open and is the natural target for the next Sextant engine.

## Exact identity: the golden unit is the squared golden gate (3-4-5)

The eigenvalue ratio is exactly (verified for every tested prime, an identity in `ℤ[i]`):

```text
r = (1+2s)/(1−2s) = (−3+4s)/5 = (1+2i)²/5        (s² = −1 mod p)
```

because `(1+2i)² = −3+4i` and `(1−2s)(−3+4s) = 5(1+2s)`. So the **projective order of the golden gate
`1+2i` is the order of the 3-4-5 Pythagorean unit `(−3+4i)/5`** — the rotation with
`cos θ = −3/5`, `sin θ = 4/5`, norm 1. The golden gate is the "half" of the Pythagorean rotation, and
the defect is the index of this Pythagorean unit — the `3-4-5` analog of the golden-ratio index.
