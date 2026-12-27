# Golden Gates and the calibrated quaternion model

**28 December update.** See [the exact mod-20 law](GOLDEN-GATE-MOD20.md)
and [the shared squared-axis subgroup](SQUARED-GATE-PATHS.md). The
identification established here concerns the arithmetic generators and the
specified subgroup. The wider Langlands interpretation below is speculative.

27 December 2026 · web research · sources: [Sarnak letter on Golden Gates](https://math.berkeley.edu/~zstier/sarnakletter.pdf), [Multi-Qubit Golden Gates (arXiv:2509.09047)](https://browse-export.arxiv.org/pdf/2509.09047), [Introduction to Shtukas and their moduli (Yun, arXiv:2411.10248)](https://ar5iv.labs.arxiv.org/html/2411.10248)

## The match

The following correspondences motivate the comparison with the Golden Gates construction.

| H-reconstruction | Golden Gates |
|---|---|
| quaternion algebra `B = (−1,−1)` (Hamilton) | the quaternion algebra `B` (the "golden" one, localized at 5) |
| six norm-5 generators `1±2i, 1±2j, 1±2k` | the golden-gate generators (norm-5 elements of `B`) |
| `(5/p)` Legendre symbol selects `PGL₂` vs `PSL₂` | the determinant character distinguishes two cosets, with generation checked separately |
| dense image in `SU(2)` | density, with optimality requiring a separate argument |
| orders 12/16/14 at 13/17/29 | the projective orders of the reduced golden gates |
| `ℤ[1/5]` localization | `D*(ℤ[1/5])` in the Sarnak letter |

The search result `D*(ℤ[1/5]) ⊂ PGL₂(ℚ₅) × (SU(2) × ℝ*)` is the exact arithmetic group: the golden
gate lives in the quaternion order localized at 5, and its reduction mod `p` lands in `PGL₂` or `PSL₂`
per `(5/p)`.

## Scope of the comparison

The norm-five axes match the single-qubit gate set up to normalization and
orientation. The based paths realize their squares. Density alone gives no
optimal synthesis result. The connection to Frobenius and shtukas remains
a research hypothesis. No equivalence of categories or unique universal
source is established by this arithmetic match.

## Tentative identification (conjectural, not proved)

```text
the object   = the arithmetic quaternion algebra B = (−1,−1) over ℤ[1/5],
               with its Golden-Gates norm-prime generators (1±2i, 1±2j, 1±2k)
the shadows  = Frobenius reductions mod p  (Legendre (5/p) → PGL₂/PSL₂)
application  = investigate synthesis with this generator set
```

This is a *candidate* external identification, consistent with every recovered shadow; it is not a
proof of uniqueness, and it does not by itself wire the filtered object `F̂ ⋊ ℚC` into the Golden
Gates/Langlands framework.

## Discovery (search engine, `golden_gate_search.py`)

Scanning primes `p ≡ 1 mod 4` up to 2000 (146 primes):

- **95 / 146 (65%) give maximal projective order** — `p−1` for `(5/p)=−1` (PGL₂), `(p−1)/2` for `(5/p)=+1` (PSL₂).
- The **order defect** `max/order` takes a discrete set: PGL₂ defects `{1,3,7,9,27}`, PSL₂ defects `{1,2,3,4,6,8,10,20,60}` — tied to the arithmetic of `p−1` and quadratic reciprocity.
- In this finite sample the golden gate has maximal order for the majority of primes, and the non-maximal primes are the arithmetic "special" ones — the analog of the Ramanujan/optimal condition in the Golden Gates theory.

## Exact replacement for the earlier generic-order conjecture

The proved rule for p ≡ 1 mod 4 and p ≠ 5 concerns **defect parity**.
The defect is even exactly at p ≡ 1 mod 20. The [proof](GOLDEN-GATE-MOD20.md)
also treats nonsplit primes. The index description follows by cyclic group
arithmetic. Neither maximal order nor the entire defect follows from the
residue. For example 41, 241 and 401 are all 1 modulo 40, with defects
2, 4 and 8. The distribution of higher defects remains a separate question.

## Exact identity: the golden unit is the squared golden gate (3-4-5)

The eigenvalue ratio is exactly (verified for every tested prime, an identity in ℤ[i,1/5]):

```text
r = (1+2s)/(1−2s) = (−3+4s)/5 = (1+2i)²/5        (s² = −1 mod p)
```

because `(1+2i)² = −3+4i` and `(1−2s)(−3+4s) = 5(1+2s)`. So the **projective order of the golden gate
`1+2i` is the order of the 3-4-5 Pythagorean unit `(−3+4i)/5`** — the rotation with
`cos θ = −3/5`, `sin θ = 4/5`, norm 1. The golden gate is the "half" of the Pythagorean rotation, and
the defect is the index of this Pythagorean unit — the `3-4-5` analog of the golden-ratio index.
