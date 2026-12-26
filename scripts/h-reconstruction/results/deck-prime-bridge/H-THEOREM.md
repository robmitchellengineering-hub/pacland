# The H identification theorem — current status and the explicit maps

26 December 2026 • [README](README.md) • [current state](../../../../docs/research/H-RECONSTRUCTION-CURRENT-STATE.md)

This records the explicit maps between the three levels and the precise kernel statement, so the
final theorem has a fixed target. It does not claim universal identification.

## The three levels

| level | object | status |
|---|---|---|
| H₀ | calibrated quaternionic model `SL₁(B) = SU(2)`, `B = (−1,−1)`, order `O₀ = ℤ + 2ℤi + 2ℤj + 2ℤk` and even Clifford order `Cl⁺(Λ,−q)` | constructed (bridge.py), index-2 pair certified |
| H₁ | the operational group `G` — five presentations, ONE group via inverse free-word substitutions over the fixed `(ℤ/2)⁴` deck | certified (verify.py), `H₁ = ℤ⁴⊕(ℤ/2)³`, `γ₂/γ₃ = ℤ³⊕(ℤ/2)¹⁴` |
| H∞ | the universal object | OPEN |

## The explicit map `G → H₀` and its kernel

The map factors through the abelianization and the rational rotation space:

```text
G ──φ──▶ G_ab = ℤ⁴ ⊕ (ℤ/2)³ ──⊗ℚ──▶ ℚ⁴ = L ⊕ U ──proj──▶ U ──∧²≅so(3)──▶ SU(2)
```

- `L = ℚ·(1,1,1)` is the **sign line**, the radical of the alternating bracket (bridge.py: relation
  rank in `L∧U` is 3, and it vanishes on `∧²U`).
- `U` is the 3-dimensional **rotation space**; `∧²U` maps isomorphically to the rational commutator
  layer, and the bracket itself lands in a **separate central layer** (it is *not* the `su(2)` bracket).

Therefore the composite `G → SU(2)` is **not injective**. Its kernel contains:

```text
ker(G → SU(2))  ⊇  γ₂ · ⟨preimage of L⟩ · (ℤ/2)³
```

with `γ₂/γ₃ = ℤ³ ⊕ (ℤ/2)¹⁴` (infinite, ordinary lower-central layer) and the torsion `(ℤ/2)³` mapping
isomorphically onto the even-parity deck subspace. The kernel is therefore infinite; the discrete `G`
is **not** identified with the compact `SU(2)`.

## What the final theorem must decide (Step 8, open)

The candidate final object is **not** a plain quotient of `SU(2)` (the abelianization mismatch
`H₁ ≠ 0` vs `SU(2)` perfect rules this out). The admissible final identifications are, in order of
increasing strength:

1. **Arithmetic group** — `SL₁` of an order in `B = (−1,−1)` over a suitable ring (`O₀` or `Cl⁺`);
2. **Algebraic group** — `SL₁(B)` over `ℚ` (the rational form, whose real points are `SU(2)`);
3. **Profinite / pro-2 completion** — the shared pro-2 shadow (p-central increments 7, 21, 85, 365, 1709);
4. **Group scheme / representation category** — the Tannakian object realising the deck marking.

The exact domains, kernels, images and compatibility conditions between these remain to be stated and
certified. The single discriminating measurement that separates them is an **independently marked**
prime action (Step 5) — the Move^112/84/48 predictions — plus the **central sign** recovery (Step 7),
neither of which finite projective agreement settles.

## What is now pinned down (this round)

- **Prime dynamics are independent.** The Legendre symbols `(5/p)` fix the determinant class of
  `1+2i` (det 5), hence the orders 12, 16, 14 and the Move^112/84/48 → 3/4/7 isolation
  (`cross_prime_orders.py`) — a quadratic-reciprocity datum, not the quaternion table.
- **Height is intrinsic up to a minimization.** The six norm-5 generators are `1 + (minimal even-coset
  vector)` of `Λ = 2Z³ + Z(1,1,1)`; the even coset is the even Clifford algebra `B` (`HEIGHT.md`).
  The residual "minimal-norm" choice is the one still-imposed selection.
- **Central sign is the binary octahedral lift.** The presentation's S₄ action carries central-extension
  class `(b, p) = (1, 0)` = 2O (`CENTRAL-SIGN.md`), *calibrated* by `B = (−1,−1)`, not independently
  observed.

**The honest summary:** the reconstructed operational object `H₁ = G` is a discrete group; the
calibrated `H₀ = SL₁(B) = SU(2)` sits above it through a map with infinite kernel; the prime dynamics,
height and central sign are all *calibrated* or *independently-fixed-by-Legendre* pieces, but the
**universal identification `H∞`** — and the choice among the four candidate categories above — remains
**OPEN** pending an independently marked observation and a uniqueness argument.
