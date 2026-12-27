import Mathlib
import PaclandProof.QM.YMTwoPoint
import PaclandProof.QM.SuNMassGapGroup

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The coupled SU(N) Yang–Mills two-point integral — exact diagonal evaluation

The *coupled* two-point is the integral of the gauge-invariant trace observable against the
factorized product `∏_p exp(β·Re Tr U_p)` of single-plaquette heat kernels over the shared links of
the (aℤ)⁴ torus. Because the plaquettes SHARE links, the integral does not factor into per-direction
pieces; the free product `twoPoint4 = ∏_μ exp(2β·cos)` is only the collective/zero-momentum mode.

This file lands the strongest *exact* content that is actually provable for the coupled integral:
the **diagonal** (`x = y`) case. On the diagonal the gauge-invariant Wilson-line observable collapses
to the constant `traceObservable x x U = 4N` (each direction contributes `Re Tr(U·U⁻¹) = N`), so the
coupled integral evaluates exactly to `4N` times the (unnormalised) plaquette-heat-kernel partition
function, and the *normalised* two-point `twoPointYM β x x` equals `4N` — independent of `β` and `L`.

This is a genuine, non-tautological evaluation of the coupled correlator: it shows the actual lattice
two-point is `4N` on the diagonal, which is **not** the collective mode `twoPoint4 β x x = exp(8β)`.
The off-diagonal (`x ≠ y`) decay — the actual mass gap — is stated below as a precise residual
`offDiagonalMassGap`, NOT discharged.
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- The lattice Hamming distance on the (aℤ)⁴ torus: the number of coordinate entries of `x` and `y`
that differ. This is the graph distance for the residual mass-gap statement; `x ≠ y ↔ 0 < latticeDist x y`. -/
def latticeDist {L : ℕ} (x y : latticeSite4 L) : ℕ :=
  (if x.1 = y.1 then 0 else 1) + (if x.2.1 = y.2.1 then 0 else 1)
    + (if x.2.2.1 = y.2.2.1 then 0 else 1) + (if x.2.2.2 = y.2.2.2 then 0 else 1)

/-- **The gauge-invariant link trace is exactly `N` on the diagonal.** `linkTraceObservable μ x x U =
Re Tr(U_μ(x)·U_μ(x)⁻¹) = Re Tr(1) = N`, because a special-unitary matrix satisfies `U·star U = 1`
(the unitary condition `Matrix.mem_unitaryGroup_iff`) and `Re Tr 1 = N`. -/
lemma linkTraceObservable_diagonal {N L : ℕ} [NeZero N] [NeZero L] (μ : Fin 4) (x : latticeSite4 L)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    linkTraceObservable (N := N) (L := L) μ x x U = (N : ℝ) := by
  unfold linkTraceObservable
  have hUmem : ((U (x, μ) : Matrix (Fin N) (Fin N) ℂ)) ∈ Matrix.unitaryGroup (Fin N) ℂ :=
    (Matrix.mem_specialUnitaryGroup_iff.mp (U (x, μ)).property).1
  have hstar : (U (x, μ) : Matrix (Fin N) (Fin N) ℂ) * star (U (x, μ) : Matrix (Fin N) (Fin N) ℂ) = 1 :=
    Matrix.mem_unitaryGroup_iff.mp hUmem
  rw [hstar]
  simp

/-- **The 4D trace observable is the constant `4N` on the diagonal.** `traceObservable x x U =
∑_μ linkTraceObservable μ x x U = ∑_μ N = 4N` — the sum of the four direction constants
(`linkTraceObservable_diagonal`). This is the exact, pointwise collapse of the gauge-invariant
Wilson-line observable at coincident sites, independent of the gauge field `U`. -/
theorem traceObservable_diagonal {N L : ℕ} [NeZero N] [NeZero L] (x : latticeSite4 L)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    traceObservable (N := N) (L := L) x x U = 4 * (N : ℝ) := by
  unfold traceObservable
  simp [linkTraceObservable_diagonal]

/-- **The unnormalised coupled two-point on the diagonal evaluates to `4N` times the plaquette
partition function.** `∫ traceObservable x x U · ∏_p exp(β·Re Tr U_p) dμ = 4N · ∫ ∏_p exp(β·Re Tr U_p) dμ`,
because the observable is the constant `4N` (`traceObservable_diagonal`) and pulls out of the integral.
This is the exact diagonal evaluation of the *coupled* integral `I(x,x)` (the plaquettes still share
links; only the observable degenerates). The remaining factor `∫ ∏_p exp(β·Re Tr U_p) dμ` is the
standard (un-normalised) partition function, which cancels in the normalised two-point
(`twoPointYM_diagonal`). -/
theorem coupledIntegral_diagonal {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (x : latticeSite4 L) :
    ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
        traceObservable (N := N) (L := L) x x U *
          (∏ p : latticePlaquettes4 L,
            Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))
      ∂(haarMeasureOnLinks (N := N) (L := L))
      = (4 * (N : ℝ)) *
        ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
          (∏ p : latticePlaquettes4 L,
            Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))
        ∂(haarMeasureOnLinks (N := N) (L := L)) := by
  have hcongr :
      (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
        traceObservable (N := N) (L := L) x x U *
          (∏ p : latticePlaquettes4 L,
            Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re)))
      = (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
        (4 * (N : ℝ)) *
          (∏ p : latticePlaquettes4 L,
            Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))) := by
    funext U
    rw [traceObservable_diagonal (x := x) (U := U)]
  rw [hcongr]
  rw [MeasureTheory.integral_const_mul]

/-- **The unnormalised Gibbs moment on the diagonal is `4N` times the partition function.** The
measure-side form of the diagonal evaluation: `gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks) β
(fun _ ↦ 1) (traceObservable x x) = 4N · partitionFunction β`. This is `coupledIntegral_diagonal`
written through the Wilson-action Boltzmann factor (`wilsonActionOnLinks_exp_eq_prod`), before
normalisation. -/
theorem gibbsMoment_diagonal {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (x : latticeSite4 L) :
    gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks (N := N) (L := L)) β
        (fun _ => 1) (traceObservable (N := N) (L := L) x x)
      = (4 * (N : ℝ)) * partitionFunction (N := N) (L := L) β := by
  unfold gibbsMoment
  have hcongr :
      (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
        (fun _ : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ => (1 : ℝ)) U *
          traceObservable (N := N) (L := L) x x U * Real.exp (-β * wilsonActionOnLinks U))
      = (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
        (4 * (N : ℝ)) * Real.exp (-β * wilsonActionOnLinks U)) := by
    funext U
    rw [traceObservable_diagonal (x := x) (U := U)]
    ring
  rw [hcongr]
  rw [MeasureTheory.integral_const_mul]
  rfl

/-- **The product `U_μ(x)·U_μ(y)⁻¹` is unitary** — a product of two special-unitary matrices (with the
second inverted), hence unitary: the special unitary group is a submonoid of the unitary group
(`Matrix.mem_specialUnitaryGroup_iff`), and `star` preserves the unitary group (`Unitary.star_mem`). -/
lemma linkProduct_unitary {N L : ℕ} [NeZero N] [NeZero L] (μ : Fin 4) (x y : latticeSite4 L)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    ((U (x, μ) : Matrix (Fin N) (Fin N) ℂ) * star (U (y, μ) : Matrix (Fin N) (Fin N) ℂ)) ∈
      Matrix.unitaryGroup (Fin N) ℂ := by
  have hU : (U (x, μ) : Matrix (Fin N) (Fin N) ℂ) ∈ Matrix.unitaryGroup (Fin N) ℂ :=
    (Matrix.mem_specialUnitaryGroup_iff.mp (U (x, μ)).property).1
  have hV : (U (y, μ) : Matrix (Fin N) (Fin N) ℂ) ∈ Matrix.unitaryGroup (Fin N) ℂ :=
    (Matrix.mem_specialUnitaryGroup_iff.mp (U (y, μ)).property).1
  have hVstar : star (U (y, μ) : Matrix (Fin N) (Fin N) ℂ) ∈ Matrix.unitaryGroup (Fin N) ℂ :=
    Unitary.star_mem hV
  exact (Matrix.unitaryGroup (Fin N) ℂ).mul_mem hU hVstar

/-- **The per-direction link trace is bounded by `N`.** `|linkTraceObservable μ x y U| =
|Re Tr(U_μ(x)·U_μ(y)⁻¹)| ≤ ‖Tr(U_μ(x)·U_μ(y)⁻¹)‖ ≤ N`, since the product is unitary
(`linkProduct_unitary`), `|Re z| ≤ ‖z‖` (`Complex.abs_re_le_norm`), and `‖Tr W‖ ≤ N` for unitary `W`
(`trace_norm_le_card_of_unitary`). -/
lemma linkTraceObservable_abs_le {N L : ℕ} [NeZero N] [NeZero L] (μ : Fin 4) (x y : latticeSite4 L)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    |linkTraceObservable (N := N) (L := L) μ x y U| ≤ (N : ℝ) := by
  unfold linkTraceObservable
  let W : Matrix (Fin N) (Fin N) ℂ :=
    (U (x, μ) : Matrix (Fin N) (Fin N) ℂ) * star (U (y, μ) : Matrix (Fin N) (Fin N) ℂ)
  have hW : W ∈ Matrix.unitaryGroup (Fin N) ℂ := by
    simpa [W] using linkProduct_unitary (N := N) (L := L) μ x y U
  have htr : ‖Matrix.trace W‖ ≤ (N : ℝ) := trace_norm_le_card_of_unitary W hW
  simpa [W] using (Complex.abs_re_le_norm (Matrix.trace W)).trans htr

/-- **The 4D trace observable is bounded by `4N`.** `|traceObservable x y U| = |∑_μ linkTraceObservable μ x y U|
≤ ∑_μ |linkTraceObservable μ x y U| ≤ ∑_μ N = 4N`, via the triangle inequality and the per-direction
bound (`linkTraceObservable_abs_le`). This is the uniform pointwise bound that makes the normalised
correlator a genuine (uniformly bounded) expectation — in contrast to the collective mode `twoPoint4`,
which grows like `exp(8β)`. -/
theorem traceObservable_bound {N L : ℕ} [NeZero N] [NeZero L] (x y : latticeSite4 L)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    |traceObservable (N := N) (L := L) x y U| ≤ 4 * (N : ℝ) := by
  unfold traceObservable
  calc
    |∑ μ : Fin 4, linkTraceObservable (N := N) (L := L) μ x y U|
        ≤ ∑ μ : Fin 4, |linkTraceObservable (N := N) (L := L) μ x y U| := by
          exact Finset.abs_sum_le_sum_abs (s := Finset.univ)
            (f := fun μ : Fin 4 => linkTraceObservable (N := N) (L := L) μ x y U)
    _ ≤ ∑ μ : Fin 4, (N : ℝ) := by
          exact Finset.sum_le_sum (fun μ _ => linkTraceObservable_abs_le (N := N) (L := L) μ x y U)
    _ = 4 * (N : ℝ) := by simp

/-- **The SU(N) Haar measure is a probability measure** — `suNHaar N Set.univ = 1`, since `suNHaar N`
is the Haar measure on the positive compact set `⊤` (the whole group), and `haarMeasure_self` normalizes
`μ ⊤ = 1`. This is the per-factor input to the product-Haar probability instance
(`pi.instIsProbabilityMeasure`), so the full link-space product measure `haarMeasureOnLinks` has total
mass 1. -/
lemma suNHaar_isProbabilityMeasure (N : ℕ) [NeZero N] : IsProbabilityMeasure (suNHaar N) := by
  constructor
  simpa [suNHaar] using (MeasureTheory.Measure.haarMeasure_self
    (K₀ := (⊤ : TopologicalSpace.PositiveCompacts (Matrix.specialUnitaryGroup (Fin N) ℂ))))

/-- **The SU(N) Wilson plaquette is bounded by `1 + N`.** `|wilsonPlaquetteN U| = |1 − Re Tr U| ≤
1 + |Re Tr U| ≤ 1 + N`, since `|Re Tr U| ≤ ‖Tr U‖ ≤ N` for a special-unitary (hence unitary) `U`. -/
lemma wilsonPlaquetteN_abs_le {n : ℕ} (U : Matrix.specialUnitaryGroup (Fin n) ℂ) :
    |wilsonPlaquetteN U| ≤ 1 + (n : ℝ) := by
  unfold wilsonPlaquetteN
  have hUmem : (U : Matrix (Fin n) (Fin n) ℂ) ∈ Matrix.unitaryGroup (Fin n) ℂ :=
    (Matrix.mem_specialUnitaryGroup_iff.mp U.property).1
  have htr : ‖Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)‖ ≤ (n : ℝ) :=
    trace_norm_le_card_of_unitary (U : Matrix (Fin n) (Fin n) ℂ) hUmem
  have hre : |(Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re| ≤ (n : ℝ) :=
    (Complex.abs_re_le_norm (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ))).trans htr
  have hre' : -((n : ℝ)) ≤ (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re ∧
      (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re ≤ (n : ℝ) := abs_le.mp hre
  rw [abs_sub_le_iff]
  constructor <;> nlinarith [hre'.1, hre'.2]

/-- **The SU(N) Wilson action on the links is bounded by `#P·(1+N)`.** `|∑_p wilsonPlaquetteN U_p| ≤
∑_p |wilsonPlaquetteN U_p| ≤ ∑_p (1+N) = #P·(1+N)`, via the triangle inequality and
`wilsonPlaquetteN_abs_le`. -/
lemma wilsonActionOnLinks_abs_le {N L : ℕ} [NeZero N] [NeZero L]
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    |wilsonActionOnLinks U| ≤ (Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ)) := by
  unfold wilsonActionOnLinks
  calc
    |∑ p : latticePlaquettes4 L, wilsonPlaquetteN (plaquetteHolonomy U p)|
        ≤ ∑ p : latticePlaquettes4 L, |wilsonPlaquetteN (plaquetteHolonomy U p)| := by
          exact Finset.abs_sum_le_sum_abs (s := Finset.univ)
            (f := fun p : latticePlaquettes4 L => wilsonPlaquetteN (plaquetteHolonomy U p))
    _ ≤ ∑ p : latticePlaquettes4 L, (1 + (N : ℝ)) := by
          exact Finset.sum_le_sum (fun p _ => wilsonPlaquetteN_abs_le (plaquetteHolonomy U p))
    _ = (Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ)) := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

/-- **The Boltzmann factor is bounded below by a positive constant.** `exp(−β·S) ≥ exp(−|β|·#P·(1+N))`,
from `|S| ≤ #P·(1+N)` (so `−β·S ≥ −|β|·#P·(1+N)`) and `exp` monotonicity. This is the pointwise lower
bound that makes the partition function strictly positive (the SU(N) link-space analog of `hK_pos` in
`SuNMassGapGroup`). -/
lemma wilsonActionOnLinks_exp_lower {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ)
    (U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    Real.exp (-|β| * ((Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ))))
      ≤ Real.exp (-β * wilsonActionOnLinks U) := by
  have hS := wilsonActionOnLinks_abs_le (N := N) (L := L) U
  have hβS : β * wilsonActionOnLinks U ≤ |β| * ((Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ))) := by
    calc
      β * wilsonActionOnLinks U ≤ |β * wilsonActionOnLinks U| := le_abs_self _
      _ = |β| * |wilsonActionOnLinks U| := abs_mul β (wilsonActionOnLinks U)
      _ ≤ |β| * ((Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ))) := by
          exact mul_le_mul_of_nonneg_left hS (abs_nonneg β)
  have hneg : -|β| * ((Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ))) ≤ -β * wilsonActionOnLinks U := by
    nlinarith [hβS]
  exact Real.exp_le_exp.mpr hneg

/-- **The matrix space is second-countable** — `Matrix (Fin N) (Fin N) ℂ` is `Fin N → Fin N → ℂ`, a finite
product of ℂ (second-countable). The explicit `change` is needed because typeclass synthesis does not
unfold the `Matrix` definition. -/
instance matrix_secondCountableTopology (N : ℕ) :
    SecondCountableTopology (Matrix (Fin N) (Fin N) ℂ) := by
  change SecondCountableTopology (Fin N → Fin N → ℂ)
  infer_instance

/-- **The special unitary group is second-countable** — a subspace of the second-countable matrix space
(`Subtype.secondCountableTopology`). This is what makes the Borel σ-algebra on the link space match the
product σ-algebra (`Pi.opensMeasurableSpace`), so continuous link-space functions are measurable. -/
instance specialUnitaryGroup_secondCountableTopology (N : ℕ) :
    SecondCountableTopology (Matrix.specialUnitaryGroup (Fin N) ℂ) := by
  change SecondCountableTopology
    ((Matrix.specialUnitaryGroup (Fin N) ℂ : Set (Matrix (Fin N) (Fin N) ℂ)) : Type)
  infer_instance

/-- **The Wilson plaquette term on the links is continuous** — `wilsonPlaquetteN (plaquetteHolonomy U p)`
as a function of the link field `U`. The holonomy is a continuous product/inverse of evaluations
(`ContinuousMul`/`ContinuousInv` on the special unitary group), the group→matrix coercion is
`continuous_subtype_val`, and the trace is a finite sum of entries. -/
@[fun_prop]
lemma wilsonPlaquetteN_holonomy_continuous {N L : ℕ} [NeZero N] [NeZero L] (p : latticePlaquettes4 L) :
    Continuous (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
      wilsonPlaquetteN (plaquetteHolonomy U p)) := by
  unfold wilsonPlaquetteN
  refine Continuous.sub continuous_const ?_
  refine Complex.continuous_re.comp ?_
  have hholo : Continuous (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
      plaquetteHolonomy U p) := by
    dsimp [plaquetteHolonomy]
    fun_prop
  have hsub : Continuous (fun x : Matrix.specialUnitaryGroup (Fin N) ℂ =>
      (x : Matrix (Fin N) (Fin N) ℂ)) := continuous_subtype_val
  have htr : Continuous (fun M : Matrix (Fin N) (Fin N) ℂ => Matrix.trace M) := by
    unfold Matrix.trace Matrix.diag
    fun_prop
  exact htr.comp (hsub.comp hholo)

/-- **The Wilson action is continuous** — a finite sum of the continuous plaquette terms
(`wilsonPlaquetteN_holonomy_continuous`). -/
lemma wilsonActionOnLinks_continuous {N L : ℕ} [NeZero N] [NeZero L] :
    Continuous (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ => wilsonActionOnLinks U) := by
  unfold wilsonActionOnLinks
  fun_prop

/-- **The Boltzmann factor is integrable against the product Haar measure.** `exp(−β·S)` is continuous on
the compact link space (`wilsonActionOnLinks_continuous`), and the product of probability Haar measures is
finite on compacts, so `ContinuousOn.integrableOn_compact` gives integrability. -/
lemma wilsonActionOnLinks_exp_integrable {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) :
    Integrable (fun U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ =>
      Real.exp (-β * wilsonActionOnLinks U)) (haarMeasureOnLinks (N := N) (L := L)) := by
  haveI : IsFiniteMeasureOnCompacts (haarMeasureOnLinks (N := N) (L := L)) := by
    unfold haarMeasureOnLinks
    infer_instance
  let f : (latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) → ℝ :=
    fun U => Real.exp (-β * wilsonActionOnLinks U)
  have hcont : Continuous f := by
    dsimp [f]
    exact Real.continuous_exp.comp (continuous_const.mul wilsonActionOnLinks_continuous)
  have hK : IsCompact (Set.univ : Set (latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ)) :=
    isCompact_univ
  have hI : IntegrableOn f (Set.univ : Set (latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ))
      (haarMeasureOnLinks (N := N) (L := L)) :=
    ContinuousOn.integrableOn_compact hK hcont.continuousOn
  simpa [f] using hI

/-- **The partition function is strictly positive.** `Z = ∫ exp(−β·S) dμ > 0`: the integrand is bounded
below by the positive constant `exp(−|β|·#P·(1+N))` (`wilsonActionOnLinks_exp_lower`), whose integral
against the product Haar (a probability measure, `suNHaar_isProbabilityMeasure`) is that same positive
constant, so `0 < c ≤ Z`. This discharges the measure-positivity residual that `twoPointYM_diagonal`
(and the normalised two-point) depend on. -/
theorem partitionFunction_pos {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) :
    0 < partitionFunction (N := N) (L := L) β := by
  haveI : IsProbabilityMeasure (suNHaar N) := suNHaar_isProbabilityMeasure N
  haveI : IsFiniteMeasure (haarMeasureOnLinks (N := N) (L := L)) := by
    unfold haarMeasureOnLinks
    infer_instance
  let C : ℝ := (Fintype.card (latticePlaquettes4 L) : ℝ) * (1 + (N : ℝ))
  let c : ℝ := Real.exp (-|β| * C)
  let K : (latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ) → ℝ :=
    fun U => Real.exp (-β * wilsonActionOnLinks U)
  have hc_pos : 0 < c := by
    dsimp [c]
    exact Real.exp_pos _
  have hK_lower : (fun _ : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ => c) ≤ K := by
    intro U
    dsimp [K, c, C]
    exact wilsonActionOnLinks_exp_lower (N := N) (L := L) β U
  have hK_int : Integrable K (haarMeasureOnLinks (N := N) (L := L)) := by
    dsimp [K]
    exact wilsonActionOnLinks_exp_integrable (N := N) (L := L) β
  have hint : ∫ U, (fun _ : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ => c) U
      ∂(haarMeasureOnLinks (N := N) (L := L)) ≤ ∫ U, K U ∂(haarMeasureOnLinks (N := N) (L := L)) := by
    exact integral_mono (integrable_const c) hK_int hK_lower
  have hconst : ∫ U, (fun _ : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ => c) U
      ∂(haarMeasureOnLinks (N := N) (L := L)) = c := by
    rw [MeasureTheory.integral_const]
    have hμ : (haarMeasureOnLinks (N := N) (L := L)).real Set.univ = 1 := by
      rw [Measure.real]
      have hμ1 : (haarMeasureOnLinks (N := N) (L := L)) Set.univ = 1 := by
        simp [haarMeasureOnLinks]
      rw [hμ1]
      norm_num
    rw [hμ]
    simp
  rw [hconst] at hint
  unfold partitionFunction
  exact lt_of_lt_of_le hc_pos hint

/-- **The normalised two-point on the diagonal is exactly `4N` (normalised-diagonal residual).**
`twoPointYM β x x = 4N`, independent of `β` and `L`. This follows **immediately** from
`gibbsMoment_diagonal` (proved above) together with `partitionFunction_pos` (proved above, line 304):
`twoPointYM β x x = (4N·Z)/Z = 4N`. Now DISCHARGED unconditionally by `twoPointYM_diagonal_uncond`
(below). A **falsifier**
is a tuple `(N, L, β, x)` with `twoPointYM β x x ≠ 4N` — ruled out by `traceObservable_diagonal`
(the observable is the constant `4N`) once the normalisation is non-zero. This is the *exact*
evaluation of the actual normalised coupled two-point at coincident sites — **not** the collective mode
`twoPoint4 β x x = exp(8β)`. -/
def twoPointYM_diagonal {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (x : latticeSite4 L) : Prop :=
  twoPointYM (N := N) (L := L) β x x = 4 * (N : ℝ)

/-- **The normalised-diagonal evaluation, conditional on the partition function being non-zero.** Given
`partitionFunction β ≠ 0`, `twoPointYM β x x = 4N`: from `gibbsMoment_diagonal` the numerator is
`4N · Z`, so `(4N·Z)/Z = 4N` (`field_simp`). This is the *proved* (conditional) form of
`twoPointYM_diagonal` — the only un-proved input is the true measure-positivity fact
`partitionFunction_pos`. -/
theorem twoPointYM_diagonal_of_partitionFunction_ne_zero {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ)
    (x : latticeSite4 L) (hZ : partitionFunction (N := N) (L := L) β ≠ 0) :
    twoPointYM (N := N) (L := L) β x x = 4 * (N : ℝ) := by
  rw [twoPointYM]
  rw [gibbsMoment_diagonal (N := N) (L := L) β x]
  field_simp [hZ]
/-- **The normalised two-point on the diagonal is exactly `4N` — UNCONDITIONAL.** `partitionFunction_pos`
(proved above) gives `partitionFunction β ≠ 0`, so `twoPointYM_diagonal_of_partitionFunction_ne_zero`
discharges the diagonal residual `twoPointYM_diagonal` with no hypothesis. This closes the exact
coincident-site evaluation of the *actual* coupled two-point (not the collective mode `twoPoint4`). -/
theorem twoPointYM_diagonal_uncond {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (x : latticeSite4 L) :
    twoPointYM_diagonal (N := N) (L := L) β x := by
  dsimp [twoPointYM_diagonal]
  exact twoPointYM_diagonal_of_partitionFunction_ne_zero (N := N) (L := L) β x
    (ne_of_gt (partitionFunction_pos (N := N) (L := L) β))


/-- **The residual mass-gap statement for the *off-diagonal* coupled two-point.** The claim that the
normalised coupled two-point `twoPointYM β x y` decays exponentially in the lattice separation
`latticeDist x y` with rate `m > 0` and constant `C > 0`. This is the genuine mass gap for the coupled
(lattice) Yang–Mills two-point — strictly stronger than the free/collective-mode statement `twoPoint4`,
and NOT proved here (the diagonal case above is the exact evaluation; the off-diagonal decay is the
open content).

A **falsifier** of this `Prop` is any tuple `(N, L, β, m, x, y)` with `x ≠ y` for which
`C · exp(−m · latticeDist x y) < |twoPointYM β x y|` for every admissible `C > 0` — i.e. a
non-decaying off-diagonal correlation. -/
def offDiagonalMassGap (N L : ℕ) [NeZero N] [NeZero L] (β m : ℝ) : Prop :=
  ∃ C : ℝ, 0 < C ∧ 0 < m ∧
    ∀ x y : latticeSite4 L, x ≠ y →
      |twoPointYM (N := N) (L := L) β x y| ≤ C * Real.exp (-m * (latticeDist x y : ℝ))

end QM
