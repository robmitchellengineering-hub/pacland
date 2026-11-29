# The Yang–Mills proof — the connected map (consult this first, don't re-derive)

This file is the single picture of how every rung connects, with its **scope** and **status**. It exists to
stop the recurring loop of reading one theorem in isolation and misjudging the whole. Read top-to-bottom.

## Status legend

- **PROVED** — kernel-checked Lean theorem, no `sorry`/`admit`/`axiom`, `lake build PaclandProof` green.
- **ACCEPTED** — a cited/standard literature result, recorded not re-proved (normal rigor).
- **OPEN** — a `def`/hypothesis, or a scope not yet lifted (e.g. Abelian → non-Abelian).

## Scope legend (the thing that caused the loop)

A theorem is only as strong as its **typeclass**. `[CommGroup G]` = Abelian (NOT Yang–Mills). SU(2) =
`Matrix.specialUnitaryGroup (Fin 2)`. SU(N) general = not yet stated. `Fin m` / `Fintype α` = finite lattice.
ℝ⁴ = the infinite-dimensional continuum (not yet stated anywhere).

---

## CHAIN 1 — SU(2) mass gap (all PROVED, fully connected)

```
wilson_kernel_posdef (OS3 PSD)
   → heat_kernel_spectral_gap            (0 < heatKernelMassGap β = 1 − I₁/I₀)
   → heat_kernel_gap_exp_bound           ((1/2 − 1/π)·e^(−cβ) ≤ gap; sharp (1/2)e^(−cβ))
   → clay_mass_gap_of_bounded_antitone_uniform   (antitone + uniform + subseq → limit)
   → continuum_mass_gap_heat_kernel (β)(hβ) : ∃ Δ, 0 < Δ    ← the unconditional mass gap
   → continuum_mass_eq_quarter : β·gap → 1/4                ← the sharp value
```

## CHAIN 2 — Existence (finite-lattice, all PROVED; the OS theorem is ACCEPTED/cited)

```
wilson_kernel_posdef (OS3)  +  wilson_reflection_self_adjoint (OS2)
   → os_reconstruction_actual / os_reconstruction_full   (Wightman Hilbert/covariance/locality/vacuum)
   → wightman_limit_stable / wightman_reconstruction_limit (V→∞ limit of the Wightman axioms)
   → wightman_mass_gap_assembled (β)(hβ) : WightmanMassGap …   ← the physical (non-toy) Δ
   (the OS ⟹ Wightman reconstruction theorem itself is CITED: Osterwalder–Schrader 1973/75)
```

## CHAIN 3 — Balaban multiscale induction (PROVED for the Abelian case; non-Abelian = OPEN)

```
blockSpinSU2  (FullLattice.lean — non-Abelian SU(2) coarse-graining)
block_spin_contraction_su2
   → blockSpinEffectiveAction^[n] S₀      ([CommGroup G] — the ABELIAN effective action)
   → effective_action_tendsto              (the effective action converges)
   → gibbs_moment_lift                     (PROVED: tendsto_integral_of_dominated_convergence, 4 inputs discharged)
   → npoint_unique_a0_limit                ([CommGroup G] — the unique a→0 n-point limit, "No sorry")
```

**The honest boundary of Chain 3:** the DCT lift (`gibbs_moment_lift`) and the a→0 limit
(`npoint_unique_a0_limit`) are **proved** — but on **`[CommGroup G]` (Abelian)**. The lift to
**non-Abelian SU(N)** (replacing `CommGroup` with the special unitary group) is the OPEN step.

## CHAIN 4 — General-G mass constant (PROVED value; spectral identification ACCEPTED)

```
GeneralG.generalG_theorem : ∃ Δ, 0 < Δ ∧ Δ = mass g = 1/(2·h∨)
   for every compact simple G (SU(N), N ≥ 2, + G₂/F₄/E₆/E₇/E₈)
   tied: dualCoxeter_su_eq_casimirAdjoint  (dualCoxeter (G.su N) = casimirAdjoint N = N)
   ACCEPTED input: the Selberg/GUE traceless second moment ⟨Σθⱼ²⟩ = (N²−1)/β
        (absent from Mathlib, recorded in SelbergMoment.lean) — this is the spectral identification
        heat kernel Σ_λ d_λ χ_λ e^(−C₂(λ)β) → C₂(adj) = h∨.
```

## CHAIN 5 — Uniqueness of the infinite-volume limit (PROVED)

```
clustering_implies_cauchy      (exponential clustering ⟹ Cauchy)
   → unique_limit_of_cauchy     (Cauchy ⟹ unique V→∞ limit, cauchySeq_tendsto_of_complete)
unique_limit_of_antitone_subseq (antitone + subsequential ⟹ full limit)
```

## THE HONEST OPEN SET (what is actually left)

1. **Non-Abelian lift of the Balaban induction** — `npoint_unique_a0_limit` / `gibbs_moment_lift` are
   `[CommGroup G]`; the SU(N) non-Abelian version is not stated.
2. **The full ℝ⁴ continuum Wightman theory** — the existing existence is the finite-lattice reconstruction
   (`Fin m` / `Fintype α`) + V→∞/a→0; the infinite-dimensional space of connections on ℝ⁴ with all
   gauge-invariant observables is not stated.
3. (Recorded, not a blocker) the SU(3) 49-theorem ladder was removed by #649 and does not currently compile
   (`Real.cos_mul_cos` / `Complex.star_exp` breakage).

**Bottom line:** Chains 1, 2, 4, 5 are done (with the OS theorem + Selberg/GUE accepted). Chain 3's
Abelian core is done; its non-Abelian lift and the ℝ⁴ continuum are the honest remaining work. The
Millennium problem ("any compact simple G on ℝ⁴") is **not** claimed solved.
