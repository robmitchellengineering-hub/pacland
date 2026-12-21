/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
module

public import Mathlib.Analysis.SpecialFunctions.Log.Basic
public import Mathlib.MeasureTheory.Integral.Bochner.Basic
public import Mathlib.MeasureTheory.Measure.WithDensity
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring

/-!
# The small oscillation of the Wilson heat-kernel weight

The physics input to the Dobrushin/EKR influence bound (the "small oscillation" certificate). For a
compact gauge group the plaquette trace `Re Tr(U_p)` lies in `[-n, n]`, so the Wilson weight
`exp(β·Re Tr)` has log-oscillation bounded by `2nβ`. This is the exact quantity the tensor-RG
certificate (`weightOscillation` / `influenceBoundTensor` in lgt) needs: at small β (strong coupling)
the oscillation is small, which is why the Dobrushin method works there and fails as β grows.
-/

@[expose] public section

open scoped BigOperators

noncomputable section

namespace QM

/-- The Wilson heat-kernel weight `exp(β·x)` for a real trace `x` (the `Re Tr(U_p)` of a plaquette). -/
def wilsonWeight (β x : ℝ) : ℝ := Real.exp (β * x)

/-- **The small oscillation of the Wilson weight**: for traces in `[-n, n]`, the log-ratio of the
weight at two points is bounded by `2nβ` — the "small oscillation" certificate that feeds the
Dobrushin/EKR influence bound. At small β (strong coupling) this oscillation is small. -/
theorem wilsonWeight_log_oscillation {β n x y : ℝ} (hβ : 0 ≤ β)
    (hx : |x| ≤ n) (hy : |y| ≤ n) :
    |Real.log (wilsonWeight β x / wilsonWeight β y)| ≤ 2 * n * β := by
  dsimp [wilsonWeight]
  have hxpos : Real.exp (β * x) ≠ 0 := ne_of_gt (Real.exp_pos _)
  have hypos : Real.exp (β * y) ≠ 0 := ne_of_gt (Real.exp_pos _)
  rw [Real.log_div hxpos hypos]
  rw [Real.log_exp, Real.log_exp]
  have hxy : |x - y| ≤ 2 * n := by
    have habs : |x + (-y)| ≤ |x| + |-y| := abs_add_le x (-y)
    have habs' : |x - y| ≤ |x| + |y| := by simpa [sub_eq_add_neg, abs_neg] using habs
    nlinarith [habs', hx, hy]
  have hmain : |β * x - β * y| ≤ 2 * n * β := by
    rw [← mul_sub]
    rw [abs_mul]
    rw [abs_of_nonneg hβ]
    nlinarith [mul_le_mul_of_nonneg_left hxy hβ]
  simpa [sub_eq_add_neg, mul_comm, mul_left_comm, mul_assoc] using hmain



-- Local expressions for the convention in YM/Gauge/MatrixGroup.lean and YM/Wilson/Law.lean.
-- Use the same link space, prior, faces and trace map on each side.
noncomputable def openaiPrice (repDim : ℝ) (x : ℝ) : ℝ := 1 - x / repDim
noncomputable def openaiBare (β repDim : ℝ) (x : ℝ) : ℝ := Real.exp (-β * openaiPrice repDim x)

/-- Single-face weight conversion. The constant cancels after normalisation. -/
theorem openaiBare_eq_wilsonWeight (β repDim x : ℝ) :
    openaiBare β repDim x = wilsonWeight β (x / repDim) * Real.exp (-β) := by
  dsimp [openaiBare, openaiPrice, wilsonWeight]
  rw [show -β * (1 - x / repDim) = β * (x / repDim) - β by ring]
  rw [Real.exp_sub]
  rw [div_eq_mul_inv, Real.exp_neg]

open scoped BigOperators

-- our unnormalized plaquette action: 1 - Re Tr U (wilsonPlaquette / wilsonPlaquetteN in FullLattice.lean)
noncomputable def ourPlaquette (x : ℝ) : ℝ := 1 - x

/-- **The plaquette bridge (proved):** our unnormalized `1 − Re Tr` equals OpenAI's `price` at the rescaled
trace, `repDim·(1 − Re Tr/repDim) − (repDim − 1)`. So our `wilsonPlaquette` and OpenAI's `price` are the same
object up to the representation-dimension normalization. -/
theorem ourPlaquette_eq_openaiPrice (repDim x : ℝ) (hrepDim : repDim ≠ 0) :
    ourPlaquette x = repDim * openaiPrice repDim x - (repDim - 1) := by
  dsimp [ourPlaquette, openaiPrice]
  field_simp [hrepDim]
  ring

/-- Affine conversion of the energy on a common set of faces. -/
theorem wilsonAction_eq_openaiEnergy {P : Type*} [Fintype P] (repDim : ℝ) (x : P → ℝ) (hrepDim : repDim ≠ 0) :
    (∑ p : P, ourPlaquette (x p)) = repDim * (∑ p : P, openaiPrice repDim (x p)) - (repDim - 1) * (Fintype.card P : ℝ) := by
  calc
    (∑ p : P, ourPlaquette (x p)) = ∑ p : P, (repDim * openaiPrice repDim (x p) - (repDim - 1)) := by
      apply Finset.sum_congr rfl; intro p hp; rw [ourPlaquette_eq_openaiPrice repDim (x p) hrepDim]
    _ = repDim * (∑ p : P, openaiPrice repDim (x p)) - (repDim - 1) * (Fintype.card P : ℝ) := by
      rw [Finset.sum_sub_distrib, Finset.mul_sum, Finset.sum_const, nsmul_eq_mul]
      rw [Finset.card_univ]
      ring

open MeasureTheory

/-- Density relative to a fixed prior. To interpret it as a probability law one
needs an integrable weight with positive integral, as for continuous real S on
compact link space with Haar probability. -/
def normalizedWilsonLaw {X : Type*} [MeasurableSpace X]
    (μ : Measure X) (S : X → ℝ) (β : ℝ) : Measure X :=
  μ.withDensity (fun u => ENNReal.ofReal
    (Real.exp (-β * S u) / ∫ v, Real.exp (-β * S v) ∂μ))

/-- The two normalised laws coincide on the same link space. All shared-link
dependence is retained in x. This says nothing about a choice of transfer. -/
theorem normalizedWilsonLaw_eq {P X : Type*} [Fintype P] [MeasurableSpace X]
    (μ : Measure X) (x : X → P → ℝ) (β d : ℝ) (hd : d ≠ 0) :
    normalizedWilsonLaw μ (fun u => ∑ p, ourPlaquette (x u p)) β =
    normalizedWilsonLaw μ (fun u => ∑ p, openaiPrice d (x u p)) (d * β) := by
  let c := Real.exp (β * ((d - 1) * (Fintype.card P : ℝ)))
  have scale (u : X) :
      Real.exp (-β * ∑ p, ourPlaquette (x u p)) =
        c * Real.exp (-(d * β) * ∑ p, openaiPrice d (x u p)) := by
    unfold c
    rw [wilsonAction_eq_openaiEnergy d (x u) hd, ← Real.exp_add]
    congr 1
    ring
  unfold normalizedWilsonLaw
  congr 1
  funext u
  simp_rw [scale, integral_const_mul, mul_div_mul_left _ _ (show c ≠ 0 from Real.exp_ne_zero _)]

end QM
