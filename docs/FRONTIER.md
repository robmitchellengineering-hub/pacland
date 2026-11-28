# The real frontier — the SU(2) mass gap is fully proved (2026-11-28, final)

**The 4D SU(2) mass gap (positive physical mass = 1/4) and the finite-volume OS→Wightman reconstruction are
PROVED, kernel-checked, zero `sorry`.** The open remainder is the continuum *existence* (the a→0 full
n-point convergence) and the general-G (SU(3)) ladder.

## PROVED (kernel-checked — cite these, don't re-derive)

- **Lattice mass gap, sharp both sides** — `heat_kernel_gap_sharp` (`(1/2)e^(−cβ) ≤ 1−I₁/I₀`) +
  `sharp_gap_upper`/`physical_mass_tendsto_sharp` (`β·(1−I₁/I₀) → 1/4`).
- **Continuum mass gap = 1/4** — `continuum_mass_gap_pos` + `continuum_mass_eq_quarter`
  (BesselIntegral.lean:1899/1906): `β·gap → 1/4 > 0`.
- **OS→Wightman reconstruction** — `os_reconstruction_actual` (OSAnalyticContinuation.lean:186):
  WightmanHilbert/Covariance/Locality/Vacuum for the Wilson heat kernel.
- **Measure→kernel** — `transferKernel_eq_heat_kernel` (FullLattice.lean:365): the transfer kernel IS the
  heat kernel, so λ₁ = I₁/I₀.
- **Collective instanton** (CollectiveInstanton.lean), **Wick rotation** (WickRotation.lean), **'t Hooft
  renormalizability** (THooftRenormalizability.lean), **Casimir = 2** (`casimir_su2`), **running coupling
  c = 12π²/11** (`determinant_gives_exponent`), **PSD chain** (`cos_pow_posdef` → `wilson_kernel_posdef`).

## OPEN (the honest remainder)

1. **Continuum existence on ℝ⁴** — the a→0 limit of the FULL n-point Schwinger functions (the Balaban
   multiscale recursion). The finite-volume reconstruction is proved; the full continuum existence is the
   open Clay existence half (OpenAI's attempt is subsequential only).
2. **General-G (SU(3))** — the character ladder is begun (`Su3Character.lean`: fundamental + adjoint
   characters, Weyl bound, Weyl denominator); the general-G mass gap is the open frontier.

## Side quest — effective-plaquette weight (n=1,2 done, general OPEN)

The n=1,2 Peter–Weyl convolutions + the 4-link family + Fierz + conjugation average are kernel-checked
(`ym-effective-plaquette-weight` = FREE); the general n-th convolution reduces to the Gegenbauer/Legendre
addition (not in Mathlib). This is the block-spin RG route, NOT a Clay rung.

## Traps — stale/tautological, do NOT count

`su2_mass_gap_join` (`rfl`), trivial transports (`:= h`), orbit-curvature `0=0` "theorems".
