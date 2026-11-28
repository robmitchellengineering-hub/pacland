# The real frontier — reconciled (2026-11-28)

**The lattice mass gap IS fully proved. The open half is the continuum (the thermodynamic + a→0 limit).**
Do NOT re-derive the lattice rungs — they are done.

## PROVED at the lattice (kernel-checked, no `sorry`)

- **Casimir gap = 2** (mechanism 1) — `casimir_su2`, `massive_laplacian_gap` (the finite-volume spectral gap).
- **Running coupling `c = 12π²/11`** (mechanism 2) — `determinant_gives_exponent`, `su2_exponent`.
- **The lattice mass gap, sharp** — `heatKernelMassGap = 1 − I₁(2β)/I₀(2β)` (Bessel.lean:559) with the
  irreducible-cubic bound `sharp_cubic_nonpos` → `sharp_gap_upper` → `β·gap → 1/4`
  (`physical_mass_tendsto_sharp`, BesselIntegral.lean). This is the single-plaquette spectral gap, the real
  lattice result.
- **OS reflection positivity / PSD chain** — `cos_pow_posdef` (binomial rank-one) → `wilson_kernel_posdef` →
  `heat_kernel_posdef`. (`cheb_expansion` was bypassed, not needed.)
- **The transport bridge** — `refereeScalingLaw_of_radius_bound` (RefereeScalingLaw.lean): radius bound ⟹
  the mass-gap scaling law. Closed.
- The transfer-matrix machinery, the linear FSS chain, the SU(2) character bounds.

## OPEN — the continuum half (the Clay existence)

1. **Mechanism 3 — the volume-uniform FSS for the SU(2) character** (`ym-volume-uniform-su2 = FREE`): the
   finite Casimir gap surviving the thermodynamic + continuum limit. This is the `transferFactorization` +
   `fssGaussianDomination` step — the *continuum* carry-through, not the lattice gap.
2. **The continuum (Balaban) existence** — the multiscale small/large-field recursion + the a→0 convergence
   of the full n-point Schwinger functions.

## Traps — stale/tautological, do NOT count

- `su2_mass_gap_join` (`refereeScalingLaw (2·e^(−cβ))` by `rfl`) — a stale tautology, NOT the lattice proof;
  the real lattice proof is the heat-kernel route above.
- Trivial transports (`:= h`), orbit-curvature `0=0` "theorems" — real-arithmetic, prove nothing.

## The honest bottom line

Lattice mass gap = proved (Casimir + running coupling + sharp `β·gap→1/4` heat-kernel gap + PSD). Continuum =
open (the volume-uniform FSS carry-through + the Balaban existence). Start at the continuum, not the lattice.
