# TOWER INDEX — check this BEFORE proving anything (live, not stale docs)

The mass-gap / continuum chain. Grep these names in the QM files before writing any new theorem.

## Transfer matrix + exact weight (the "hΘ" honest form)
- transfer_inner_eq_quadratic   FSSGaussianDomination.lean:1366  ⟪T f, f⟫ = Σᵢⱼ fᵢfⱼ·wilsonKernel(i,j)
- transferMatrixCLM_symmetric   FSSGaussianDomination.lean:1349
- transfer_norm_monotone        FSSGaussianDomination.lean:1374  ‖T_V‖ ≤ ‖T_{V+1}‖
- gap_antitone_of_transfer_norm_monotone  FSSGaussianDomination.lean:1391  (hmono)
- transferKernel_eq_heat_kernel FullLattice.lean:365
- su2_effective_plaquette_weight BesselRecurrence.lean:1882
- wilson_kernel_posdef          PosDefKernel.lean:102
- transferFactorization         FSSGaussianDomination.lean:1020  (a DEF, not proved — use transfer_inner_eq_quadratic)

## Continuum carry-through (the conditional chain)
- continuum_mass_gap            FSSGaussianDomination.lean:1214  (needs huniform + hconv)
- continuum_mass_gap_of_uniform_antitone  FSSGaussianDomination.lean:1237  (needs hmono + hsubseq)
- clay_mass_gap_of_bounded_antitone_uniform  FSSGaussianDomination.lean:1425
- continuum_mass_gap_heat_kernel FSSGaussianDomination.lean:1441
- wightman_reconstruction_limit OSAxioms.lean:353
- os_reconstruction_actual      OSAnalyticContinuation.lean:186

## Mass gap (lattice + continuum)
- heat_kernel_gap_sharp         BesselIntegral.lean:943   (1/2)e^{−cβ} ≤ 1 − I₁/I₀
- heatKernelMassGap             Bessel.lean:559
- physical_mass_tendsto_sharp   BesselIntegral.lean:1814  β·gap → 1/4
- continuum_mass_gap_pos        BesselIntegral.lean:1899
- continuum_mass_eq_quarter     BesselIntegral.lean:1906
- full_lattice_mass_gap_uniform FullLattice.lean:97

## SU(3) layer (Su3Casimir.lean)
- su3_spectral_gap, su3_mass_gap_lower, su3_weyl_measure_normalized, su3_char_mean_weyl, su3_fierz

## General-N framework (SuNFramework.lean, YMMassGap2D.lean, OneLoopBeta.lean)
- casimirFund N = (N²−1)/(2N)   YMMassGap2D.lean:31
- massGap2D, massGap2D_pos      YMMassGap2D.lean
- oneLoopBeta N, asymptoticFreedomExponent N  OneLoopBeta.lean

## n-point a→0 convergence — LANDED (the cross-scale induction)
The iterated block-spin converges to the unique origin-localized continuum limit (0 sorry):
- `blockSpinEffectiveAction_pow` (RgFlow.lean:548) — the block-spin effective action iterated (the RG flow at scale n).
- `gibbs_moment_lift` (RgFlow.lean:862) — the Gibbs moment under the iterated block-spin.
- `npoint_unique_a0_limit` (RgFlow.lean:888) — `gibbsMoment (blockSpinEffectiveAction^[n] S₀) → gibbsMoment (S₀ ∘ originLocalize)` — the unique a→0 limit of the n-point functions.

## OS3-under-decimation — LANDED (round 90)
The reflection positivity survives one block-spin decimation, at both the abstract and Wilson-kernel level:
- `posdef_hadamard` (PosDefKernel.lean:153) — Schur product: entrywise product of symmetric PSD kernels is PSD.
- `posdef_submatrix` (:213) — reindexing/pullback under any map f preserves PSD (Matrix.PosSemidef.submatrix).
- `posdef_block` (:252) — block kernel K(f i)(f j)*K(g i)(g j) is PSD (block-spin decimation).
- `posdef_hadamardPow` (PosDefKernel.lean:265) — the iterated Schur product (the k-fold coarse kernel) stays reflection-positive at every scale.
- `wilson_block_posdef` (FSSGaussianDomination.lean:400) — the Wilson kernel's reflection positivity survives block-spin.
- `transferMatrix_posSemidef_matrix` (OSAnalyticContinuation.lean:150) — the PosDefKernel ↔ Matrix.PosSemidef bridge (the Finsupp-sum + IsHermitian rewrite).
- `eigenvalue_bound_of_entries` (MassGapDiamond.lean:297) — the spectral gap ↔ clustering equivalence via the matrix PSD eigenvalues.

## PENDING — integrate this map into the journey PDF
Once the ℝ⁴ continuum has fully landed (other session), fold the TOWER-INDEX — how to read it, what it
shows, and the 'check this before proving anything' workflow — into docs/MILLENNIUM-JOURNEY.md/PDF so the
companion paper carries the live map of the tower, not just the nine corrections.
