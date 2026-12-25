# H-reconstruction — the Sextant capability for the hidden object H

This is the consolidated, honest ledger of the H-reconstruction programme (the "Rosetta Stone"
thread that started with the primes). It is the single entry point for the discipline
`h-reconstruction`; the raw claims live in `src/pacland/h_reconstruction.py` and are registered in
the Sextant `CATALOG` (`python -m pacland.sextant --list`).

## The three levels

```text
H₀  calibrated  —  SL₁(B) ≅ SU(2)          (kernel-checked, Lean)          → "quaternion-reconstruction"
H₁  operational —  5 marked presentations, deck group (Z/2)⁴,
                   H₁ = Z⁴⊕(Z/2)³, class-2 quotient 2²⁸,
                   shared pro-2 shadow (mod-2 LCS 7,21,85,365,1709)         → "h1-abelianization" … "mod2-lcs"
H∞  universal   —  OPEN                                                    → "universal-h"
```

## Verified facts (FORCED / exact or kernel-checked)

| claim | value | how |
|---|---|---|
| `h1-abelianization` | `H₁ = Z⁴ ⊕ (Z/2)³` (all five) | sympy Smith + GAP `AbelianInvariants` |
| `deck-group` | deck group `(Z/2)⁴`, 16 characters | 16 recovered character profiles |
| `class2-quotient` | class-2 quotient order `2²⁸` | GAP `EpimorphismPGroup(G,2,2)` |
| `mod2-lcs` | `(7, 21, 85, 365, 1709)` (all five) | GAP classes 1–5: `2⁷, 2²⁸, 2¹¹³, 2⁴⁷⁸, 2²¹⁸⁷` |
| `transporter` | `P_i ∈ GL(35,ℤ)`, det −1/+1/−1, composition verified | exact 35×35 integer matrices |
| `quaternion-reconstruction` | joint stabilizer = `SL₁(B) ≅ SU(2)` | Lean, kernel-checked |
| `g2-recovery` | octonion derivation algebra = `g₂` (14-dim, simple) | exact sympy (dim, perfect, centerless, Killing det ≠ 0) |
| `rh-erh-backbone` | ERH for Dedekind ζ covers `K = ℚ(√5,√13,√17,√29)` | **cited** (external Lean verification, not re-run) |

## The retraction (must be read)

§23.114 — the earlier **"two non-isomorphic components"** claim (§23.111–§23.113) was **retracted**.
The `x_i^p = 1` relations adjoin the *generators'* p-th powers, not the verbal subgroup `G^p`, so the
quotient was **not characteristic** and its order was a generating-set artifact, not a group
invariant. The correct computation (`EpimorphismPGroup`, the characteristic quotient) finds
**one shared pro-2 shadow** through class 5 — no divergence between `{−1,0,2}` and `{8,10}`.

## What is open

- **`universal-h`** — the unique identification (Level C) and the SU(2)↔2-group bridge are OPEN.
  The abelianization mismatch (`H₁ ≠ 0` vs SU(2) perfect) rules out a plain quotient; the bridge is
  the *deck-marking* hypothesis (continuous SU(2) → its 2-group shadow), not proven.
- **`bridge-object`** — the free class-2 nilpotent group over `Z⁴⊕(Z/2)³` matches the data, but the
  SU(2) link is conditional.
- **The 4th prime / 16-sector bijection** — the deck group is `(Z/2)⁴` (exact), the C2×C2 sub-case
  `(5/p),(13/p)` is verified, but the full `ℚ(√p₁,√p₂,√p₃,√p₄)` 16-character bijection needs the
  deck-action definition (not in the recovered JSON).

## Reproduce

```sh
cd pacland-proof && lake build                     # the Lean quaternionic reconstruction theorem
PYTHONPATH=src python3 -m pacland.sextant --list   # the H-reconstruction claims
PYTHONPATH=src python3 -m pacland.sextant mod2-lcs # any claim's verdict + certificate
```

GAP (the p-quotients): `scripts/h-reconstruction/results/reconstruction-engine/` and the
`nq-*.g` scripts — run `EpimorphismPGroup(G, 2, k)` for the characteristic class-k 2-quotients.
