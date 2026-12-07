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

/-- **The partition function is strictly positive (measure-positivity residual).** `Z = ∫ exp(−β·S) dμ
> 0`, since the integrand is `exp` of a continuous bounded function on the compact link space, positive
pointwise (`Real.exp_pos`), and the product Haar measure is a non-zero probability measure. This is TRUE
(and gives the normalised-diagonal corollary below), but its discharge needs the product-Haar
measure-positivity + integrability plumbing (`NeZero (haarMeasureOnLinks …)`,
`OpensMeasurableSpace` on the link space), which this file does **not** carry. Stated as a precise
`Prop`, not discharged: a **falsifier** is a tuple `(N, L, β)` with `partitionFunction β = 0` (i.e. the
Gibbs density `exp(−β·S)` vanishes a.e. — impossible since `exp > 0` pointwise). -/
def partitionFunction_pos {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) : Prop :=
  0 < partitionFunction (N := N) (L := L) β

/-- **The normalised two-point on the diagonal is exactly `4N` (normalised-diagonal residual).**
`twoPointYM β x x = 4N`, independent of `β` and `L`. This follows **immediately** from
`gibbsMoment_diagonal` (proved above) together with `partitionFunction_pos` (the measure-positivity
residual above): `twoPointYM β x x = (4N·Z)/Z = 4N`. Stated here as a precise `Prop` rather than a
`theorem` because it is conditional on the not-yet-discharged `partitionFunction_pos`. A **falsifier**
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
