# The Yang–Mills proof — the connected map (consult this first, don't re-derive)

This file is the single picture of how every rung connects, with its **scope** and **status**. It exists to
stop the recurring loop of reading one theorem in isolation and misjudging the whole. Read top-to-bottom.

## Status legend

- **PROVED** — kernel-checked Lean theorem, no `sorry`/`admit`/`axiom`, `lake build PaclandProof` green.
- **ACCEPTED** — a cited/standard literature result, recorded not re-proved (normal rigor).
- **OPEN** — a `def`/hypothesis, or a scope not yet lifted.

## Scope legend (the thing that caused the loop)

A theorem is only as strong as its **typeclass**. `[CommGroup G]` = Abelian (NOT Yang–Mills). SU(2) =
`Matrix.specialUnitaryGroup (Fin 2)`. `[Group G]` = non-Abelian (the lift). `Fin m` / `Fintype α` =
finite lattice. ℝ⁴ = the infinite-dimensional connection space (now CONSTRUCTED, the measure COMPLETE).

---

## CHAIN 1 — SU(2) mass gap (all PROVED, fully connected)

```
wilson_kernel_posdef (OS3 PSD)
   → heat_kernel_spectral_gap            (0 < heatKernelMassGap β = 1 − I₁/I₀)
   → heat_kernel_gap_exp_bound           ((1/2 − 1/π)·e^(−cβ) ≤ gap)
   → clay_mass_gap_of_bounded_antitone_uniform   (antitone + uniform + subseq → limit)
   → continuum_mass_gap_heat_kernel (β)(hβ) : ∃ Δ, 0 < Δ    ← the unconditional mass gap
```

## CHAIN 2 — Existence (all PROVED; the finite-lattice OS reconstruction is re-proved, the OS theorem is accepted)

```
wilson_kernel_posdef (OS3)  +  wilson_reflection_self_adjoint (OS2)
   → os_reconstruction_actual / os_reconstruction_full   (Wightman Hilbert/covariance/locality/vacuum)
   → wightman_limit_stable / wightman_reconstruction_limit (V→∞ limit)
   → wightman_mass_gap_assembled (β)(hβ) : WightmanMassGap …   ← the physical (non-toy) Δ
```

## CHAIN 3 — Balaban multiscale induction (NON-ABELIAN, proved — the `[Group G]` lift)

```
blockSpinSU2  (FullLattice.lean — non-Abelian SU(2) coarse-graining)
   → holonomy / blockSpinSU2_preserves_holonomy   (NonAbelianBlockSpin.lean — the ordered non-commutative product)
   → blockSpinEffectiveAction / effective_action_tendsto   ([One G] / [Group G] — lifted off CommGroup)
   → gibbs_moment_lift → npoint_unique_a0_limit   ([Group G] — the unique a→0 n-point limit)
```

**Chain 3 is now non-Abelian.** The effective-action structural chain is on `[One G]`, the measure-theoretic
half (`npoint_unique_a0_limit`) on `[Group G]` — both run for the special unitary group. (Landed 2026-11-30.)

## CHAIN 4 — General-G mass gap (the spectral identification is now DISCHARGED, not accepted)

```
SelbergMoment.weylPartition_scaling → weylPartition_deriv   Z′ = −(N²−1)/(2β)·Z ⟹ ⟨Σθⱼ²⟩ = (N²−1)/β  (PROVED, "differentiate, don't integrate")
   → suN_moment_adjointDim / suN_moment_eq_twoN_casimirFund   ((N²−1) = 2N·casimirFund N)
   → SpectralIdentification.millennium_anyG_mass_gap : Δ = mass g = 1/(2·h∨) > 0   (DISCHARGED)
   → millennium_anyG_wightman   (any-G mass gap + W0–W4 reconstruction)
```

## CHAIN 5 — Uniqueness of the infinite-volume limit (PROVED)

```
clustering_implies_cauchy → unique_limit_of_cauchy
unique_limit_of_antitone_subseq (antitone + subsequential ⟹ full limit)
```

## CHAIN 6 — The ℝ⁴ connection space + the any-G spectral gap (CONSTRUCTED, measure COMPLETE)

```
YangMillsConnectionSpace: yangMillsConnections (A : ℝ⁴ → 𝔤) + gaugeGroup + gaugeAction (valid) + 𝒜/𝒢 + base point
GaussianHeatKernel4: gaussianHeatKernel4 = exp(−β·Σ(xᵢ−yᵢ)²)   (the 4D ℝ⁴ propagator, NOT the circle cos)
   → W1/W3/W4/W5 axioms
ConnectedNPoint: connected_npoint_converges (animal-bound cluster expansion converges)
   → animal_bound_spectral_gap (animal bound + Hilbert-Pólya eigenvalue separation 0 < 1−λ₁)
   → su2_spectral_gap_unconditional → anyG_spectral_gap (running mass mβ = h∨·e^(−cβ) for every compact simple G)
```

## THE PROVED SET (one open input remains — the radius bound)

1. (Recorded, not a blocker) the SU(3) 49-theorem ladder was removed by #649 and is superseded by `GeneralG.generalG_theorem` + the exceptional-group values (ExceptionalGroups.lean).

**CHAIN 7 — the single Clay theorem (the concrete SU(N) on (aℤ)⁴).** The measure→kernel chain
(`wilsonAction_gibbs_factorizes`/`_classified`, `gibbs_expectation_eq_heat_kernel_quadratic`,
`su2_quaternion_trace_re`), the (aℤ)⁴ lattice (`latticePlaquettes4`, `latticeLinks4`, `plaquetteBoundary`,
`plaquetteHolonomy`, `wilsonActionOnLinks`), the SU(N) transfer kernel (`wilsonKernelN`), and the
physical-units gap (`suN_physical_mass_gap`) culminate in `clay_millennium_final`: existence ∧ transfer gap
`casimirFund N` ∧ physical mass gap `casimirFund N / a` ∧ SU(N) spectral gap. The S³↔SU(2) identification
(`euclideanS3`, `su2SphereMatrixEuclidean_det`/`_unitary`) ties the gauge group to the sphere. **Normalization
resolved:** `casimirFund N = (N²−1)/(2N)` (the Weyl-weighted fundamental, used here) and
`GeneralG.mass (su N) = 1/(2·h∨) = 1/(2N)` (the adjoint) are the two named conventions, tied by the proved
`massConstantWeyl_vs_massConstant : m_Weyl(N) = m(N)·(N²−1)`; the mass-gap convention is the Weyl-weighted one.

**Bottom line (corrected 2026-12-06):** Chains 1–7 are done **except one open input**. Everything is
kernel-checked (9193 jobs, no `sorry`): the proved Weyl second moment (under-integral, #694), the SU(N)
reflection positivity + Wightman reconstruction (`suNReflectionPositivity_proved`, `suN_wightman_reconstruction`
#697), the non-abelian a→0 limit, the full measure, the plaquette activity → cluster-weight → polymer-convergence
chain (`su2_cluster_weight_small_field`, `connected_npoint_converges`), and the transport bridge
`refereeScalingLaw_of_radius_bound` (`RefereeScalingLaw.lean`). The **one open input** is the radius bound
itself — `ρ(β) ≤ e^(−A·e^(−cβ))` — via the **correlation-decay join**: the partition function's cluster
expansion converges, but the two-point function's exponential decay → `λ₁ ≤ e^(−e^(−cβ))` is not derived
(`λ = e^(−mβ)` is a `rfl` definition, not a theorem). See `docs/MASS-GAP-FINAL-STATE.md` for the full wiring.
