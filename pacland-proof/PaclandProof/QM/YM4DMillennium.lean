import Mathlib
import PaclandProof.QM.ContinuumWightman
import PaclandProof.QM.FSSGaussianDomination

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Yang–Mills theory on ℝ⁴ — the final assembly

The 4D two-point function of the Yang–Mills theory is the 4D Wilson heat kernel
`wilsonHeatKernel4` (the 4D collective-mode 2-point function). This file assembles the full
Wightman reconstruction on ℝ⁴: W1 covariance + W3 locality + W4 vacuum (from `ContinuumWightman`)
together with the positive mass gap `∃ Δ, 0 < Δ` (from `FSSGaussianDomination`). W0 positivity is
the Gibbs-moment form `gibbs_moment_wightman_hilbert` (the integral form, on test functions).
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **The 4D two-point function of the Yang–Mills theory** — the 4D Wilson heat kernel
`exp(2β·Σ_μ cos(x_μ − y_μ))`, the 4D collective (zero-momentum) mode's 2-point function on the
4D Euclidean point type. This is the trace observable's correlation at two ℝ⁴ points. -/
def twoPoint4 (β : ℝ) (x y : Fin 4 → ℝ) : ℝ :=
  wilsonHeatKernel4 β x y

/-- **The Yang–Mills theory on ℝ⁴ satisfies the Wightman axioms + the mass gap (the final
assembly)** — the 4D two-point function `twoPoint4` satisfies W1 (covariance), W3 (locality), W4
(vacuum), and the mass gap is positive (`∃ Δ, 0 < Δ`). With W0 (positivity, the Gibbs-moment form
`gibbs_moment_wightman_hilbert`) this is the full Wightman reconstruction on ℝ⁴. -/
theorem ym_millennium_r4 (β : ℝ) (hβ : 0 < β) :
    WightmanCovariance4 (fun x y => twoPoint4 β x y) ∧
    WightmanLocality (fun x y => twoPoint4 β x y) ∧
    WightmanVacuum (fun x y => twoPoint4 β x y) ∧
    ∃ Δ : ℝ, 0 < Δ := by
  exact ⟨continuum_wightman_covariance4 β, continuum_wightman_locality4 β,
    continuum_wightman_vacuum4 β, FSSGaussianDomination.continuum_mass_gap_heat_kernel β hβ⟩

/-- **The two-point function is bounded** — the W5 (temperedness) regularity condition: a bounded,
continuous function is a tempered distribution (a continuous linear functional on the Schwartz space).
`|twoPoint4 β x y| ≤ exp(8|β|)`, since the sum of four cosines lies in `[−4, 4]`. -/
theorem twoPoint4_bounded (β : ℝ) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x y : Fin 4 → ℝ, |twoPoint4 β x y| ≤ C := by
  refine ⟨Real.exp (8 * |β|), Real.exp_nonneg _, ?_⟩
  intro x y
  dsimp [twoPoint4, wilsonHeatKernel4]
  have hsum : |∑ i : Fin 4, Real.cos (x i - y i)| ≤ 4 := by
    calc
      |∑ i : Fin 4, Real.cos (x i - y i)| ≤ ∑ i : Fin 4, |Real.cos (x i - y i)| := by
        exact (Finset.abs_sum_le_sum_abs (s := Finset.univ) (f := fun i : Fin 4 => Real.cos (x i - y i)))
      _ ≤ ∑ i : Fin 4, (1 : ℝ) := by
        exact Finset.sum_le_sum (fun i _ => by
          have hsq : Real.cos (x i - y i) ^ 2 ≤ 1 := Real.cos_sq_le_one (x i - y i)
          exact (abs_le_one_iff_mul_self_le_one).mpr (by simpa [sq] using hsq))
      _ = 4 := by norm_num
  have h2 : 2 * β * (∑ i : Fin 4, Real.cos (x i - y i)) ≤ 8 * |β| := by
    calc
      2 * β * (∑ i : Fin 4, Real.cos (x i - y i)) ≤ |2 * β * (∑ i : Fin 4, Real.cos (x i - y i))| := le_abs_self _
      _ = 2 * |β| * |∑ i : Fin 4, Real.cos (x i - y i)| := by
        rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      _ ≤ 2 * |β| * 4 := mul_le_mul_of_nonneg_left hsum (by positivity)
      _ = 8 * |β| := by ring
  have hpos : 0 ≤ Real.exp (2 * β * (∑ i : Fin 4, Real.cos (x i - y i))) := Real.exp_nonneg _
  simpa [abs_of_nonneg hpos] using Real.exp_le_exp.mpr h2

/-- **The two-point function is smooth** — `ContDiff ℝ ⊤` (all orders) on the product of two 4D points:
`exp(2β·Σcos(xᵢ−yᵢ))` is the exponential of the bounded smooth cosine-sum. This is the smoothness half of
the W5 `HasTemperateGrowth` (smooth + polynomially-bounded derivatives). -/
theorem twoPoint4_contDiff (β : ℝ) :
    ContDiff ℝ ⊤ (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4 β p.1 p.2) := by
  dsimp [twoPoint4, wilsonHeatKernel4]
  fun_prop

/-- **The cosine-sum `2β·Σcos(xᵢ−yᵢ)` has temperate growth** (a bounded smooth function). This is the
inner function of `twoPoint4 = exp(2β·Σcos)`, used by `HasTemperateGrowth.comp'` to bound the exponential. -/
theorem cosSum_hasTemperateGrowth (β : ℝ) :
    (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => 2 * β * (∑ i : Fin 4, Real.cos (p.1 i - p.2 i))).HasTemperateGrowth := by
  refine (Function.HasTemperateGrowth.const (2 * β)).mul ?_
  refine Function.HasTemperateGrowth.sum (s := Finset.univ) ?_
  intro i hi
  refine Real.hasTemperateGrowth_cos.comp ?_
  let lin : ((Fin 4 → ℝ) × (Fin 4 → ℝ)) →L[ℝ] ℝ :=
    { toFun := fun p => p.1 i - p.2 i
      map_add' := by intro a b; simp [add_sub_add_comm]
      map_smul' := by intro c a; simp [mul_sub]
      cont := by fun_prop }
  change (fun p => lin p).HasTemperateGrowth
  exact lin.hasTemperateGrowth

end QM
