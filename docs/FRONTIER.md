# The real frontier — verified against the proof bodies, not the docs (2026-11-28)

**The "lattice mass gap proved" claim is OVER-CLAIMED.** Read the actual theorem bodies below. The physical
SU(2) lattice mass gap is NOT proved; what is proved is the finite-volume Casimir, the PSD chain, and the
HEAT-KERNEL MODEL's mass gap `1 − I₁/I₀` (a single-plaquette Bessel ratio), NOT the physical mass.

## VERIFIED classification (proof body checked)

### REAL — actual math, kernel-checked, about the right quantity
- **Casimir = 2** (`casimir_su2`, MassGapDiamond.lean:929): `Σᵢ eᵢ×(eᵢ×v) = −2v` by `fin_cases; ring`.
  This is mechanism 1, the FINITE-VOLUME spectral gap.
- **OS reflection positivity / PSD chain** (`cos_pow_posdef` PosDefKernel.lean:82 via the binomial rank-one
  `cos_pow_rankone`; `wilson_kernel_posdef` :102; `heat_kernel_posdef` CosPowers.lean:396). `cheb_expansion`
  is BYPASSED, not open.
- **Sharp heat-kernel asymptotics** (`sharp_cubic_nonpos` BesselIntegral.lean:1733, `sharp_gap_upper` :1788,
  `physical_mass_tendsto_sharp` :1814): `β·(1 − I₁(2β)/I₀(2β)) → 1/4`. REAL — but this is the HEAT-KERNEL
  mass gap `heatKernelMassGap = 1 − I₁/I₀` (Bessel.lean:559), a MODEL, NOT the physical mass.

### CONDITIONAL / MODEL — real proof, but about an INPUT or DEFINED quantity, not the physical mass
- **Running coupling c** (`determinant_gives_exponent`, HeatKernel.lean:32): `∏ pᵢ = exp(cβ)` given
  `Σ log pᵢ = cβ` — the exponent c is an INPUT hypothesis, not derived from the SU(2) heat kernel.
- **`su2_mass_gap_uniform`** (FSSGaussianDomination.lean:1163): a true conditional on the DEFINITION
  `mβ = 2·e^(−cβ)` (hypothesis `hmβ`), not the physical spectral gap.
- **`physical_mass_gap_positive`** (MassGapDiamond.lean:1062): `0 < m_lattice/a` by `div_pos` — about the
  defined `physicalMassGap = m/a`, a re-label, not the physical mass.
- **`wightman_mass_gap_assembled`** (FSSGaussianDomination.lean:1465): assembles the Wightman gap for
  `heatKernelMassGap` (the Bessel model), not the physical mass.

### TAUTOLOGY — proof-shaped, proves nothing (do NOT count as progress)
- **`su2_mass_gap_join`** (FSSGaussianDomination.lean:260): `refereeScalingLaw (fun β => 2·e^(−cβ))` by
  `intro β hβ; rfl` — DEFINES the mass `m(β):=2·e^(−cβ)` and proves the scaling law by reflexivity. This is
  the "A=1/2" claim; it is a tautology, not a proof.
- Trivial transports `infrared_bound_gives_volume_uniform`, `running_coupling_is_mechanism_two`,
  `mass_gap_reduction*` — each `:= h` (hypothesis = conclusion).
- Orbit-curvature "theorems" (`connection_space_flat := 0=0`, `orbit_spectral_gap_derived := ∃κ>0` κ=1, …).

### OPEN — the real Clay rungs
1. **Mechanism 3 — the volume-uniform FSS for the PHYSICAL SU(2) trace.** `transferFactorization`
   (FSSGaussianDomination.lean:1020, a `def`) + `fssGaussianDomination`/`gaussianDominationStatement` (bare
   `def`). This is the physical mass gap: the finite Casimir gap 2 surviving the thermodynamic + continuum
   limit. `ym-volume-uniform-su2 = FREE`. The ℓ² site/angle `hΘ` is FALSE (`hTheta_false` :993).
2. **The continuum (Balaban) existence** — the multiscale small/large-field recursion + a→0 convergence of
   the full n-point Schwinger functions. The open Clay existence half (OpenAI's attempt is subsequential only).

## Honest bottom line

The lattice mass gap is **not** proved. Proved: the finite-volume Casimir (mech 1), the PSD chain, the
heat-kernel MODEL's sharp `β·gap→1/4`, and (conditionally) the running coupling. NOT proved: the physical
mass gap (mechanism 3, the volume-uniform FSS) and the continuum. The "A=1/2" (`su2_mass_gap_join`) and the
"sharp gap" (`heatKernelMassGap`) are about the wrong quantity (a definition / a single-plaquette model), not
the physical SU(2) lattice YM mass.
