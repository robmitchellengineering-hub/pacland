import Mathlib
import PaclandProof.QM.Bessel

/-!
# The cosine orthogonality + the general-n Bessel integral

The general-j SU(2) heat-kernel coefficient `c_j = (2j+1)·I_{2j+1}(2β)/β` needs the general-n Bessel
integral `∫₀^π exp(x·cos θ)·cos(nθ) dθ = π·Iₙ(x)`, which needs the cosine orthogonality
`∫₀^π cos(mθ)·cos(nθ) dθ = (π/2)·δ_{mn}`. This file kernel-checks both: the orthogonality (the
generalization of `Bessel.integral_cos_succ_mul_cos_two`) and the general-n integral (the
generalization of `Bessel.besselI_two_eq_integral`).
-/

open Real intervalIntegral
open scoped BigOperators

set_option maxHeartbeats 1600000

noncomputable section

namespace QM

/-- **The cosine orthogonality on `[0, π]`**: `∫₀^π cos(mθ)·cos(nθ) dθ = (π/2)·δ_{mn}` for
`m, n ≥ 1`. The product-to-sum `2·cos(mθ)cos(nθ) = cos((m+n)θ) + cos((m−n)θ)` splits it into two
integer-multiple cosines, both vanishing (`integral_cos_n_zero` for the natural `m+n`, and
`integral_cos_of_ne_zero_int` for the integer `m−n`) unless `m = n`. -/
theorem integral_cos_mul_cos (m N : ℕ) (hm : 0 < m) (hN : 0 < N) :
    (∫ θ in (0 : ℝ)..Real.pi, Real.cos ((m : ℝ) * θ) * Real.cos ((N : ℝ) * θ))
      = if m = N then Real.pi / 2 else 0 := by
  have hprod : ∀ θ : ℝ, Real.cos ((m : ℝ) * θ) * Real.cos ((N : ℝ) * θ) =
      (Real.cos (((m + N : ℕ) : ℝ) * θ) + Real.cos (((m : ℤ) - (N : ℤ)) * θ)) / 2 := by
    intro θ
    have h1 : Real.cos (((m + N : ℕ) : ℝ) * θ) =
        Real.cos ((m : ℝ) * θ) * Real.cos ((N : ℝ) * θ) - Real.sin ((m : ℝ) * θ) * Real.sin ((N : ℝ) * θ) := by
      rw [show (((m + N : ℕ) : ℝ) * θ) = (m : ℝ) * θ + (N : ℝ) * θ by push_cast; ring]
      exact Real.cos_add ((m : ℝ) * θ) ((N : ℝ) * θ)
    have h2 : Real.cos (((m : ℤ) - (N : ℤ)) * θ) =
        Real.cos ((m : ℝ) * θ) * Real.cos ((N : ℝ) * θ) + Real.sin ((m : ℝ) * θ) * Real.sin ((N : ℝ) * θ) := by
      rw [show (((m : ℤ) - (N : ℤ) : ℝ) * θ) = (m : ℝ) * θ - (N : ℝ) * θ by
        norm_num
        push_cast
        ring]
      exact Real.cos_sub ((m : ℝ) * θ) ((N : ℝ) * θ)
    nlinarith
  simp_rw [hprod]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
  · by_cases hmn : m = N
    · subst N
      have hc : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((m + m : ℕ) : ℝ) * θ) = 0 := by
        simpa using integral_cos_n_zero (m + m) (by omega)
      have hconst : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((m : ℤ) - (m : ℤ)) * θ) = Real.pi := by
        simp
      rw [if_pos rfl, hc, hconst]
      norm_num
    · have hplus : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((m + N : ℕ) : ℝ) * θ) = 0 := by
        simpa using integral_cos_n_zero (m + N) (by omega)
      have hz : (m : ℤ) - (N : ℤ) ≠ 0 := by
        intro h
        have hmN : (m : ℤ) = (N : ℤ) := by omega
        exact hmn (by exact_mod_cast hmN)
      rw [if_neg hmn, hplus]
      simpa using integral_cos_of_ne_zero_int (k := (m : ℤ) - (N : ℤ)) hz
  · exact (Real.continuous_cos.comp (continuous_const.mul continuous_id)).intervalIntegrable (0 : ℝ) Real.pi
  · exact (Real.continuous_cos.comp (continuous_const.mul continuous_id)).intervalIntegrable (0 : ℝ) Real.pi

/-- **The general-n Bessel integral**: `Iₙ(x) = (1/π)·∫₀^π exp(x·cos θ)·cos(nθ) dθ` for `n ≥ 1`.

The direct generalization of `Bessel.besselI_two_eq_integral` from `n = 2` to general `n`: the
Jacobi–Anger expansion + `intervalIntegral.tsum_intervalIntegral_eq_of_summable_norm` (justified by
`besselI_summable`) + the cosine orthogonality `integral_cos_mul_cos` isolate the single `Iₙ` term. -/
theorem besselI_n_eq_integral (N : ℕ) (hN : 0 < N) (x : ℝ) (hx : 0 ≤ x) :
    besselI N x = (1 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos ((N : ℝ) * θ) := by
  let g : ℕ → C(ℝ, ℝ) := fun m => ⟨fun θ => besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ) * Real.cos ((N : ℝ) * θ), by
    exact (continuous_const.mul (Real.continuous_cos.comp (continuous_const.mul continuous_id))).mul
      (Real.continuous_cos.comp (continuous_const.mul continuous_id))⟩
  have hg_sum : Summable (fun m => ‖(g m).restrict (⟨Set.uIcc (0 : ℝ) Real.pi, isCompact_uIcc⟩ : TopologicalSpace.Compacts ℝ)‖) := by
    refine Summable.of_nonneg_of_le (fun m => ?_) (fun m => ?_) (by simpa [Nat.succ_eq_add_one] using (besselI_summable hx).comp_injective Nat.succ_injective)
    · apply norm_nonneg
    · exact (ContinuousMap.norm_le ((g m).restrict (⟨Set.uIcc (0 : ℝ) Real.pi, isCompact_uIcc⟩ : TopologicalSpace.Compacts ℝ)) (C := besselI (m + 1) x) (besselI_nonneg (n := m + 1) hx)).mpr (fun θ => by
        dsimp [g]
        have h1 : ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)‖ ≤ besselI (m + 1) x := by
          calc ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)‖
              ≤ besselI (m + 1) x * ‖Real.cos ((m + 1 : ℝ) * θ)‖ := by
                  simpa [Real.norm_of_nonneg (besselI_nonneg (n := m + 1) hx)] using (norm_mul_le (besselI (m + 1) x) (Real.cos ((m + 1 : ℝ) * θ)))
              _ ≤ besselI (m + 1) x := by
                  rw [Real.norm_eq_abs]
                  exact (mul_le_mul_of_nonneg_left (Real.abs_cos_le_one ((m + 1 : ℝ) * θ)) (besselI_nonneg (n := m + 1) hx)).trans_eq (by ring)
        have h2 : ‖Real.cos ((N : ℝ) * θ)‖ ≤ 1 := by
          rw [Real.norm_eq_abs]
          exact Real.abs_cos_le_one ((N : ℝ) * θ)
        calc ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ) * Real.cos ((N : ℝ) * θ)‖
            = ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)‖ * ‖Real.cos ((N : ℝ) * θ)‖ := norm_mul _ _
            _ ≤ besselI (m + 1) x * 1 := mul_le_mul h1 h2 (norm_nonneg _) (besselI_nonneg (n := m + 1) hx)
            _ = besselI (m + 1) x := by ring)
  have hsumg : Summable g := by
    refine ContinuousMap.summable_of_locally_summable_norm (F := g) (fun K => ?_)
    refine Summable.of_nonneg_of_le (fun m => norm_nonneg _) (fun m => ?_) ((besselI_summable hx).comp_injective Nat.succ_injective)
    · exact (ContinuousMap.norm_le ((g m).restrict K) (C := besselI (m + 1) x) (besselI_nonneg (n := m + 1) hx)).mpr (fun θ => by
        dsimp [g]
        have h1 : ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)‖ ≤ besselI (m + 1) x := by
          calc ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)‖
              ≤ besselI (m + 1) x * ‖Real.cos ((m + 1 : ℝ) * θ)‖ := by
                  simpa [Real.norm_of_nonneg (besselI_nonneg (n := m + 1) hx)] using (norm_mul_le (besselI (m + 1) x) (Real.cos ((m + 1 : ℝ) * θ)))
              _ ≤ besselI (m + 1) x := by
                  rw [Real.norm_eq_abs]
                  exact (mul_le_mul_of_nonneg_left (Real.abs_cos_le_one ((m + 1 : ℝ) * θ)) (besselI_nonneg (n := m + 1) hx)).trans_eq (by ring)
        have h2 : ‖Real.cos ((N : ℝ) * θ)‖ ≤ 1 := by
          rw [Real.norm_eq_abs]
          exact Real.abs_cos_le_one ((N : ℝ) * θ)
        calc ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ) * Real.cos ((N : ℝ) * θ)‖
            = ‖besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)‖ * ‖Real.cos ((N : ℝ) * θ)‖ := norm_mul _ _
            _ ≤ besselI (m + 1) x * 1 := mul_le_mul h1 h2 (norm_nonneg _) (besselI_nonneg (n := m + 1) hx)
            _ = besselI (m + 1) x := by ring)
  have hgtsum : ∀ θ : ℝ, (∑' m, g m) θ = ∑' m, (g m) θ := fun θ =>
    (hsumg.hasSum.map (g := @ContinuousMap.evalCLM ℝ _ ℝ ℝ _ _ _ _ _ _ θ) (hg := (@ContinuousMap.evalCLM ℝ _ ℝ ℝ _ _ _ _ _ _ θ).cont)).tsum_eq.symm
  have hgint : IntervalIntegrable (fun θ => (2 * ∑' m : ℕ, besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)) * Real.cos ((N : ℝ) * θ)) MeasureTheory.volume (0 : ℝ) Real.pi := by
    refine ⟨?_, ?_⟩
    · refine MeasureTheory.IntegrableOn.congr_fun (((2 : ℝ) • (∑' m, g m)).continuous.intervalIntegrable (μ := MeasureTheory.volume) (0 : ℝ) Real.pi).1 ?_ measurableSet_Ioc
      intro θ hθ
      rw [ContinuousMap.smul_apply, smul_eq_mul]
      rw [hgtsum θ]
      dsimp [g]
      conv_rhs => rw [mul_assoc]
      rw [← tsum_mul_right]
    · refine MeasureTheory.IntegrableOn.congr_fun (((2 : ℝ) • (∑' m, g m)).continuous.intervalIntegrable (μ := MeasureTheory.volume) (0 : ℝ) Real.pi).2 ?_ measurableSet_Ioc
      intro θ hθ
      rw [ContinuousMap.smul_apply, smul_eq_mul]
      rw [hgtsum θ]
      dsimp [g]
      conv_rhs => rw [mul_assoc]
      rw [← tsum_mul_right]
  have hmain : (∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos ((N : ℝ) * θ)) = Real.pi * besselI N x := by
    simp_rw [jacobi_anger_real]
    simp_rw [show (∀ θ : ℝ, (besselI 0 x + 2 * ∑' m : ℕ, besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)) * Real.cos ((N : ℝ) * θ) =
        besselI 0 x * Real.cos ((N : ℝ) * θ) + (2 * ∑' m : ℕ, besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)) * Real.cos ((N : ℝ) * θ)) from fun θ => add_mul (a := besselI 0 x) (b := 2 * ∑' m : ℕ, besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)) (c := Real.cos ((N : ℝ) * θ))]
    rw [intervalIntegral.integral_add]
    · have hI0 : (∫ θ in (0 : ℝ)..Real.pi, besselI 0 x * Real.cos ((N : ℝ) * θ)) = 0 := by
        rw [intervalIntegral.integral_const_mul]
        have hc : ∫ θ in (0 : ℝ)..Real.pi, Real.cos ((N : ℝ) * θ) = 0 := by
          simpa using integral_cos_n_zero N (by omega)
        rw [hc]
        simp
      have htail : (∫ θ in (0 : ℝ)..Real.pi, (2 * ∑' m : ℕ, besselI (m + 1) x * Real.cos ((m + 1 : ℝ) * θ)) * Real.cos ((N : ℝ) * θ)) = Real.pi * besselI N x := by
        simp_rw [mul_assoc]
        simp_rw [← tsum_mul_right]
        change (∫ θ in (0 : ℝ)..Real.pi, (2 * ∑' m : ℕ, (g m) θ)) = Real.pi * besselI N x
        rw [intervalIntegral.integral_const_mul]
        have ht := @intervalIntegral.tsum_intervalIntegral_eq_of_summable_norm ℕ ℝ _ _ (0 : ℝ) Real.pi _ g hg_sum
        rw [← ht]
        have hterm : ∀ m : ℕ, (∫ θ in (0 : ℝ)..Real.pi, (g m) θ) = besselI (m + 1) x * (if m + 1 = N then Real.pi / 2 else 0) := by
          intro m
          dsimp [g]
          simp_rw [mul_assoc]
          rw [intervalIntegral.integral_const_mul]
          have hInt : (∫ θ in (0 : ℝ)..Real.pi, Real.cos ((m + 1 : ℝ) * θ) * Real.cos ((N : ℝ) * θ)) = if m + 1 = N then Real.pi / 2 else 0 := by
            simpa [Nat.cast_add, Nat.cast_one] using integral_cos_mul_cos (m + 1) N (by omega) hN
          rw [hInt]
        simp_rw [hterm]
        rw [tsum_eq_single (N - 1)]
        · have hNsub : N - 1 + 1 = N := Nat.succ_pred_eq_of_pos hN
          rw [show besselI (((N - 1 : ℕ) + 1 : ℕ)) x = besselI N x by rw [hNsub]]
          rw [hNsub]
          norm_num [Nat.cast_one]
          field_simp [show (2 : ℝ) ≠ 0 by norm_num]
        · intro b hb
          have hbN : b + 1 ≠ N := by omega
          simp [hbN]
      rw [hI0, htail, zero_add]
    · exact ((continuous_const : Continuous (fun _ : ℝ => besselI 0 x)).mul (Real.continuous_cos.comp (continuous_const.mul continuous_id))).intervalIntegrable (μ := MeasureTheory.volume) (0 : ℝ) Real.pi
    · exact hgint
  have hπ : Real.pi ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  rw [hmain]
  field_simp [hπ]

end QM
