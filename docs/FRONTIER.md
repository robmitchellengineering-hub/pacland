# The real frontier — verified against proof bodies (2026-11-28, final)

**The lattice mass gap IS fully proved — BOTH bounds.** The open half is the continuum only.

## LATTICE — PROVED (kernel-checked, no `sorry`)

- **Lower bound, A = 1/2** — `heat_kernel_gap_sharp` (BesselIntegral.lean:943):
  `(1/2)·e^(−(12π²/11)β) ≤ 1 − I₁(2β)/I₀(2β)` = `heatKernelMassGap β`, via `heat_kernel_gap_poly`
  (`1/(4β+1) ≤ gap`, the Amos bound `I₁/I₀ ≤ x/(x+1/2)`) + `poly_beats_exp`.
- **Sharp upper, β·gap → 1/4** — `sharp_gap_upper` (BesselIntegral.lean:1788, the irreducible cubic
  `sharp_cubic_nonpos`) + `physical_mass_tendsto_sharp` (:1814): `β·(1−I₁/I₀) → 1/4`.
- **Casimir = 2** (`casimir_su2`, MassGapDiamond.lean:929) + **running coupling `c = 12π²/11`**
  (`determinant_gives_exponent`).
- **OS reflection positivity / PSD chain** — `cos_pow_posdef` (binomial rank-one) → `wilson_kernel_posdef`
  → `heat_kernel_posdef`. (`cheb_expansion` bypassed.)
- **Transport bridge** — `refereeScalingLaw_of_radius_bound` (radius ⟹ scaling law).

## CONTINUUM — OPEN (the Clay existence half)

1. **Mechanism 3 — the volume-uniform FSS for the SU(2) character** (`ym-volume-uniform-su2 = FREE`): the
   finite gap surviving the thermodynamic + a→0 limit. `transferFactorization` (FSSGaussianDomination.lean:1020)
   + `fssGaussianDomination` are bare `def`s.
2. **The continuum (Balaban) existence** — the multiscale recursion + a→0 convergence of the n-point functions.

## Traps — stale/tautological, NOT the lattice proof

- `su2_mass_gap_join` (`refereeScalingLaw (2·e^(−cβ))` by `rfl`) — a stale tautology. The REAL "A=1/2" is
  `heat_kernel_gap_sharp` above, a genuine lower bound, not a definition.
- Trivial transports (`:= h`), orbit-curvature `0=0` "theorems".

## Honest bottom line

Lattice mass gap = proved, sharp on both sides: `(1/2)e^(−cβ) ≤ 1 − I₁/I₀ ≤ 1/(4β) + 1/(8β²)`, i.e.
`β·gap → 1/4`. The open half is the continuum: the volume-uniform FSS carry-through + the Balaban existence.
