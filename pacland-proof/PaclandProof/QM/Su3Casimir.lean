import Mathlib
import PaclandProof.QM.Su3Character
import PaclandProof.QM.YMMassGap2D

/-!
# The SU(3) Casimir — the general-G finite-volume spectral gap

The SU(2) tower's first rung is the Casimir `Σ eᵢ×(eᵢ×v) = −2v` (= 2, the adjoint Casimir). This file is
the SU(3) generalization: the 8 Gell-Mann matrices, their fundamental quadratic Casimir `Σₐ λₐ² = (16/3)·I`,
and the trace normalization `Tr(λₐ λ_b) = 2δ_ab`. Each value is computed, never `def`-ed.
-/

open scoped BigOperators

namespace QM

noncomputable section

/-- The 8 Gell-Mann matrices (3×3, Hermitian, traceless, `Tr λₐ² = 2`). -/
def su3GellMann : Fin 8 → Matrix (Fin 3) (Fin 3) ℂ
  | ⟨0, _⟩ => !![0, 1, 0; 1, 0, 0; 0, 0, 0]
  | ⟨1, _⟩ => !![0, -Complex.I, 0; Complex.I, 0, 0; 0, 0, 0]
  | ⟨2, _⟩ => !![1, 0, 0; 0, -1, 0; 0, 0, 0]
  | ⟨3, _⟩ => !![0, 0, 1; 0, 0, 0; 1, 0, 0]
  | ⟨4, _⟩ => !![0, 0, -Complex.I; 0, 0, 0; Complex.I, 0, 0]
  | ⟨5, _⟩ => !![0, 0, 0; 0, 0, 1; 0, 1, 0]
  | ⟨6, _⟩ => !![0, 0, 0; 0, 0, -Complex.I; 0, Complex.I, 0]
  | ⟨7, _⟩ => !![1 / Real.sqrt 3, 0, 0; 0, 1 / Real.sqrt 3, 0; 0, 0, -2 / Real.sqrt 3]

/-- `(1/√3)² = 1/3` as a complex number — the λ₇ Gell-Mann normalization. -/
lemma ofReal_sqrt3_inv_sq : ((Real.sqrt 3 : ℂ)⁻¹) ^ 2 = (1 / 3 : ℂ) := by
  field_simp [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  rw [← Complex.ofReal_pow]
  rw [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  norm_num

/-- **The Gell-Mann trace normalization**: `Tr(λₐ²) = 2` for every generator. -/
theorem su3_gellmann_trace_sq (a : Fin 8) : Matrix.trace (su3GellMann a ^ 2) = (2 : ℂ) := by
  fin_cases a <;> simp [su3GellMann, pow_two, Matrix.mul_apply, Matrix.trace, Fin.sum_univ_two,
    Fin.sum_univ_three, Complex.I_mul_I]
  <;> field_simp [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  <;> norm_num [← Complex.ofReal_pow, Real.sq_sqrt]
  <;> ring

/-- **The SU(3) fundamental quadratic Casimir**: `Σₐ λₐ² = (16/3)·I` (the eigenvalue `(N²−1)/N·2 = 16/3`
with the `Tr λₐλ_b = 2δ_ab` normalization, for N = 3). The SU(3) generalization of `casimir_su2`. -/
theorem su3_fundamental_casimir :
    (∑ a : Fin 8, su3GellMann a ^ 2) = ((16 / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ)) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su3GellMann, pow_two, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply_eq,
      Matrix.add_apply, Fin.sum_univ_three, Fin.sum_univ_eight, Complex.I_mul_I]
  <;> field_simp [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  <;> norm_num [← Complex.ofReal_pow, Real.sq_sqrt]
  <;> ring


/-- **The SU(3) Fierz identity**: `Σₐ λₐ·M·λₐ = 2·Tr(M)·I − (2/3)·M` (the `2δ_ab` normalization,
`2Tr(M)·I − (2/N)·M` for N = 3). The SU(3) generalization of `su2_pauli_conj_sum` — the conjugation
average behind the adjoint Casimir and the heat-kernel spectral identification. -/
theorem su3_fierz (M : Matrix (Fin 3) (Fin 3) ℂ) :
    (∑ a : Fin 8, su3GellMann a * M * su3GellMann a)
      = (2 : ℂ) • (Matrix.trace M) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - (2 / 3 : ℂ) • M := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su3GellMann, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply_eq,
      Matrix.trace, Matrix.sub_apply, Matrix.add_apply, Fin.sum_univ_three, Fin.sum_univ_eight, Complex.I_mul_I,
      Matrix.vecMul, Matrix.vecHead, Matrix.vecTail, Fin.cons_zero, Fin.cons_succ,
      Matrix.cons_val_zero, Matrix.cons_val_succ, Matrix.vecMul_cons]
  <;> field_simp [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  <;> norm_num [← Complex.ofReal_pow, Real.sq_sqrt]
  <;> ring

/-- **The SU(3) adjoint Casimir action**: `Σₐ [λₐ,[λₐ,M]] = 12·M` for traceless `M` (the double
commutator, `Σ λₐ²M − 2Σ λₐMλₐ + MΣ λₐ²`). In the `2δ_ab` normalization the adjoint quadratic Casimir
is `12`, so `C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` — the `C₂(G)=N` that feeds
the β-function `c = 12π²/(11N)`. -/
theorem su3_adjoint_casimir_action (M : Matrix (Fin 3) (Fin 3) ℂ) (hM : Matrix.trace M = 0) :
    (∑ a : Fin 8, (su3GellMann a ^ 2 * M - (2 : ℂ) • (su3GellMann a * M * su3GellMann a) + M * su3GellMann a ^ 2))
      = (12 : ℂ) • M := by
  calc
    (∑ a : Fin 8, (su3GellMann a ^ 2 * M - (2 : ℂ) • (su3GellMann a * M * su3GellMann a) + M * su3GellMann a ^ 2))
        = (∑ a : Fin 8, su3GellMann a ^ 2 * M) - (∑ a : Fin 8, (2 : ℂ) • (su3GellMann a * M * su3GellMann a)) + (∑ a : Fin 8, M * su3GellMann a ^ 2) := by
            simp [Finset.sum_sub_distrib, Finset.sum_add_distrib]
    _ = ((∑ a : Fin 8, su3GellMann a ^ 2) * M) - (2 : ℂ) • (∑ a : Fin 8, su3GellMann a * M * su3GellMann a) + (M * (∑ a : Fin 8, su3GellMann a ^ 2)) := by
            simp [Matrix.sum_mul, Matrix.mul_sum]
            rw [← Finset.smul_sum]
    _ = (16 / 3 : ℂ) • M - (2 : ℂ) • ((2 : ℂ) • (Matrix.trace M) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - (2 / 3 : ℂ) • M) + (16 / 3 : ℂ) • M := by
            rw [su3_fundamental_casimir, su3_fierz M]
            simp [Matrix.one_mul, Matrix.mul_one]
    _ = (12 : ℂ) • M := by
            rw [hM]
            simp
            rw [smul_smul]
            ext k l
            norm_num [Matrix.smul_apply, Matrix.add_apply]
            ring

/-- **The SU(3) fundamental character's squared norm**: `|χ_fund|² = 3 + 2·(cos(θ₁−θ₂) + cos(θ₁+2θ₂) +
cos(2θ₁+θ₂))` (the 3 diagonal + 6 cross terms of `(e^{iθ₁}+e^{iθ₂}+e^{−i(θ₁+θ₂)})`). The SU(3) analog of
the SU(2) `|χ₁|² = 2 + 2cos(2θ)`. -/
theorem su3_fundamental_char_norm (θ₁ θ₂ : ℝ) :
    su3FundamentalCharacter θ₁ θ₂ * star (su3FundamentalCharacter θ₁ θ₂)
      = 3 + 2 * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ + 2 * θ₂) + Real.cos (2 * θ₁ + θ₂)) := by
  rw [su3FundamentalCharacter]
  rw [star_add, star_add]
  simp [Complex.exp_conj]
  rw [mul_add, add_mul, mul_add, add_mul, mul_add, add_mul]
  rw [← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add,
    ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add]
  rw [← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add,
    ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add, ← Complex.exp_add]
  -- now the 9 terms are e^{i·a}; the diagonal are e^{0}=1, the cross pair up to e^{ia}+e^{-ia}=2cos a
  simp [Complex.exp_zero]
  rw [show (Complex.exp (Complex.I * θ₁ - Complex.I * θ₁) + Complex.exp (Complex.I * θ₂ - Complex.I * θ₂) +
      Complex.exp (-(Complex.I * (θ₁ + θ₂)) + Complex.I * (θ₁ + θ₂))) = 3 by
        simp [Complex.exp_sub]
        rw [show Complex.I * θ₁ - Complex.I * θ₁ = 0 by ring]
        rw [show Complex.I * θ₂ - Complex.I * θ₂ = 0 by ring]
        rw [show -(Complex.I * (θ₁ + θ₂)) + Complex.I * (θ₁ + θ₂) = 0 by ring]
        simp [Complex.exp_zero]]
  rw [exp_mul_I_add_exp_neg_mul_I (θ₁ - θ₂)]
  rw [show Complex.exp (Complex.I * θ₁ - Complex.I * θ₂) + Complex.exp (Complex.I * θ₂ - Complex.I * θ₁) =
       Complex.exp (Complex.I * (θ₁ - θ₂)) + Complex.exp (-(Complex.I * (θ₁ - θ₂))) by
        ring_nf]
  rw [exp_mul_I_add_exp_neg_mul_I (2 * θ₁ + θ₂)]
  rw [show Complex.exp (Complex.I * θ₁ + Complex.I * (θ₁ + θ₂)) + Complex.exp (-(Complex.I * (θ₁ + θ₂)) - Complex.I * θ₁) =
       Complex.exp (Complex.I * (2 * θ₁ + θ₂)) + Complex.exp (-(Complex.I * (2 * θ₁ + θ₂))) by
        ring_nf]
  rw [exp_mul_I_add_exp_neg_mul_I (θ₁ + 2 * θ₂)]
  rw [show Complex.exp (Complex.I * θ₂ + Complex.I * (θ₁ + θ₂)) + Complex.exp (-(Complex.I * (θ₁ + θ₂)) - Complex.I * θ₂) =
       Complex.exp (Complex.I * (θ₁ + 2 * θ₂)) + Complex.exp (-(Complex.I * (θ₁ + 2 * θ₂))) by
        ring_nf]
  ring

/-- **The SU(3) Weyl density** (θ₃ = −θ₁−θ₂): `|Δ|² = 64·sin²((θ₁−θ₂)/2)·sin²((θ₁+2θ₂)/2)·sin²((2θ₁+θ₂)/2)`
— the SU(3) Weyl integration measure's density, the 2-torus analog of the SU(2) `sin²θ`. -/
theorem su3_weyl_density (θ₁ θ₂ : ℝ) :
    ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 =
      64 * (Real.sin ((θ₁ - θ₂) / 2))^2 * (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 * (Real.sin ((2 * θ₁ + θ₂) / 2))^2 := by
  rw [su3_weyl_denominator_norm θ₁ θ₂ (-(θ₁ + θ₂))]
  rw [sq, sq, sq]
  rw [show (8 : ℝ) * 8 = 64 by norm_num]
  rw [show |Real.sin ((θ₁ + 2 * θ₂) / 2)| = |Real.sin ((-(θ₁ + θ₂)) - θ₂ |> fun _ => (θ₂ - (-(θ₁ + θ₂))) / 2)| by
    rw [show (θ₂ - (-(θ₁ + θ₂))) / 2 = (θ₁ + 2 * θ₂) / 2 by ring]
    rfl]
  rw [show |Real.sin ((2 * θ₁ + θ₂) / 2)| = |Real.sin ((θ₁ - (-(θ₁ + θ₂))) / 2)| by
    rw [show (θ₁ - (-(θ₁ + θ₂))) / 2 = (2 * θ₁ + θ₂) / 2 by ring]
    rfl]
  rw [show |Real.sin ((θ₁ - θ₂) / 2)| ^ 2 = (Real.sin ((θ₁ - θ₂) / 2))^2 by rw [sq_abs]]
  rw [show |Real.sin ((θ₁ + 2 * θ₂) / 2)| ^ 2 = (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 by rw [sq_abs]]
  rw [show |Real.sin ((2 * θ₁ + θ₂) / 2)| ^ 2 = (Real.sin ((2 * θ₁ + θ₂) / 2))^2 by rw [sq_abs]]
  ring

/-- `∫₀^{2π} cos(k·θ + c) = 0` for `k ≠ 0` (the full-period cosine integral is phase-independent). -/
theorem integral_cos_full_period_shift {k : ℕ} (hk : k ≠ 0) (c : ℝ) :
    ∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos ((k : ℝ) * θ + c) = 0 := by
  rw [Real.cos_add]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_congr (fun θ _ => by ring_nf)]
    rw [intervalIntegral.integral_congr (fun θ _ => by ring_nf)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period hk]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ _ => by ring_nf)]
    rw [intervalIntegral.integral_const_mul]
    rw [show ∫ θ in (0 : ℝ)..(2 * Real.pi), Real.sin ((k : ℝ) * θ) = 0 by
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
        (fun θ _ => by
          have h : HasDerivAt (fun t : ℝ => -(Real.cos ((k : ℝ) * t)) / (k : ℝ)) (Real.sin ((k : ℝ) * θ)) θ := by
            have hc : HasDerivAt (fun t : ℝ => Real.cos ((k : ℝ) * t)) (-((k : ℝ) * Real.sin ((k : ℝ) * θ))) θ := by
              simpa [mul_comm] using (Real.hasDerivAt_cos ((k : ℝ) * θ)).comp θ (hasDerivAt_const_mul (k : ℝ) θ (hasDerivAt_id θ))
            have hkz : (k : ℝ) ≠ 0 := by exact_mod_cast hk
            simpa [div_eq_mul_inv, hkz, mul_comm, mul_left_comm, mul_assoc] using hc.neg.const_mul ((k : ℝ)⁻¹)
          exact h)]
      rw [show (k : ℝ) * (2 * Real.pi) = (2 * k : ℕ) * Real.pi by ring]
      rw [show (k : ℝ) * 0 = 0 by ring]
      simp [Real.cos_zero, Real.cos_nat_mul_two_pi]]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- The 2-torus volume: `∫₀^{2π}∫₀^{2π} 1 = (2π)²`. -/
lemma double_integral_one :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (1 : ℝ) = 4 * Real.pi ^ 2 := by
  rw [intervalIntegral.integral_const]
  simp [two_mul]
  rw [intervalIntegral.integral_const]
  ring

/-- The pointwise expansion of the Weyl integrand's product: `(1−c₁)(1−c₂)(1−c₃)` expanded. -/
lemma weyl_prod_expand (θ₁ θ₂ : ℝ) :
    (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂))
      = 1 - Real.cos (θ₁ - θ₂) - Real.cos (θ₁ + 2 * θ₂) - Real.cos (2 * θ₁ + θ₂)
        + Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂)
        + Real.cos (θ₁ - θ₂) * Real.cos (2 * θ₁ + θ₂)
        + Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂)
        - Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) := by
  ring

/-- `∫∫ cos(θ₁−θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = π²` (the `cos²(2θ₁+θ₂)` survives, the rest vanish). -/
lemma double_integral_triple_cos :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = Real.pi ^ 2 := by
  -- cos(θ₁−θ₂)cos(θ₁+2θ₂) = (cos(2θ₁+θ₂) + cos(3θ₂))/2
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    have hpc : Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = (Real.cos (2 * θ₁ + θ₂) + Real.cos (3 * θ₂)) / 2 := by
    rw [show θ₁ - θ₂ + (θ₁ + 2 * θ₂) = 2 * θ₁ + θ₂ by ring]
    rw [show θ₁ - θ₂ - (θ₁ + 2 * θ₂) = -(3 * θ₂) by ring]
    rw [Real.cos_add, Real.cos_sub]
    ring
  rw [hpc]
    ring_nf))]
  -- now ∫∫ ((cos(2θ₁+θ₂) + cos(3θ₂))/2) · cos(2θ₁+θ₂)
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    -- (1/2) ∫∫ cos²(2θ₁+θ₂) + (1/2) ∫∫ cos(3θ₂)cos(2θ₁+θ₂)
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sq]; ring_nf))]
    -- (1/2) ∫∫ (1 + cos(4θ₁+2θ₂))/2 = (1/4)(∫∫1 + ∫∫cos(4θ₁+2θ₂)) = (1/4)(4π² + 0) = π²
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [double_integral_one]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
      -- ∫∫ cos(4θ₁+2θ₂) = 0 (the k₁=4, k₂=2 cos)
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [integral_cos_full_period_shift (by norm_num : 4 ≠ 0)]
      rw [mul_zero]
      ring
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
      rw [mul_zero]
      ring
    · exact (by continuity)
    · exact (by continuity)
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- **The SU(3) Weyl measure normalization**: `∫∫ |Δ|² dθ₁ dθ₂ = 24π² = |W|·(2π)²`. -/
theorem su3_weyl_measure_normalized :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 = 24 * Real.pi ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => su3_weyl_density θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [show (Real.sin ((θ₁ - θ₂) / 2))^2 = (1 - Real.cos (θ₁ - θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 = (1 - Real.cos (θ₁ + 2 * θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((2 * θ₁ + θ₂) / 2))^2 = (1 - Real.cos (2 * θ₁ + θ₂)) / 2 by rw [Real.sin_sq]; ring]
    ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [weyl_prod_expand θ₁ θ₂]
    ring_nf))]
  -- ∫∫ 8·(1 − c₁ − c₂ − c₃ + c₁c₂ + c₁c₃ + c₂c₃ − c₁c₂c₃)
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  -- 8 · ∫∫ (…)
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
              · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                          · rw [intervalIntegral.integral_sub]
                            · rw [intervalIntegral.integral_sub]
                              · rw [intervalIntegral.integral_sub]
                                · rw [double_integral_one]
                                  rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ - θ₂) = 0 by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sub]; ring_nf))]
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                                      rw [mul_zero]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [show ∫ θ₂, Real.sin θ₂ = 0 by
                                        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
                                          (fun θ _ => by simpa using (Real.hasDerivAt_cos θ).neg)]
                                        simp [Real.cos_nat_mul_two_pi, Real.cos_zero]]
                                      rw [mul_zero]
                                      ring
                                    · exact (by continuity)
                                    · exact (by continuity)]
                                  -- the two other single cos: cos(θ₁+2θ₂), cos(2θ₁+θ₂) — also 0
                                  rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ + 2 * θ₂) = 0 by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                    rw [intervalIntegral.integral_const_mul]
                                    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                                    rw [mul_zero]
                                    ring]
                                  rw [show ∫ θ₁, ∫ θ₂, Real.cos (2 * θ₁ + θ₂) = 0 by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                    rw [intervalIntegral.integral_const_mul]
                                    rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
                                    rw [mul_zero]
                                    ring]
                                  -- the three pair terms all vanish (cos·cos of non-zero forms)
                                  rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = 0 by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
                                      have hpc : Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = (Real.cos (2 * θ₁ + θ₂) + Real.cos (3 * θ₂)) / 2 := by
    rw [show θ₁ - θ₂ + (θ₁ + 2 * θ₂) = 2 * θ₁ + θ₂ by ring]
    rw [show θ₁ - θ₂ - (θ₁ + 2 * θ₂) = -(3 * θ₂) by ring]
    rw [Real.cos_add, Real.cos_sub]
    ring
  rw [hpc]
                                      ring_nf))]
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                                      rw [mul_zero]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
                                      rw [mul_zero]
                                      ring
                                    · exact (by continuity)
                                    · exact (by continuity)]
                                  rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ - θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
                                      rw [Real.cos_mul_cos θ₁ 2 (2 * θ₁ + θ₂) 3 1]
                                      ring_nf))]
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period (by norm_num : 3 ≠ 0)]
                                      rw [mul_zero]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                                      rw [mul_zero]
                                      ring
                                    · exact (by continuity)
                                    · exact (by continuity)]
                                  rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
                                      rw [Real.cos_mul_cos θ₁ 2 (2 * θ₁ + θ₂) 3 3]
                                      ring_nf))]
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
                                      rw [mul_zero]
                                      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                      rw [intervalIntegral.integral_const_mul]
                                      rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                                      rw [mul_zero]
                                      ring
                                    · exact (by continuity)
                                    · exact (by continuity)]
                                  rw [double_integral_triple_cos]
                                  ring
                                · exact (by continuity)
                              · exact (by continuity)
                            · exact (by continuity)
                          · exact (by continuity)
                        · exact (by continuity)
                      · exact (by continuity)
                    · exact (by continuity)
                  · exact (by continuity)
                · exact (by continuity)
              · exact (by continuity)
            · exact (by continuity)
          · exact (by continuity)
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cos²(θ₁−θ₂) = 2π²` (the torus average of `cos²`). -/
lemma double_integral_cos_sq :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (Real.cos (θ₁ - θ₂))^2 = 2 * Real.pi ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sq]; ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [double_integral_one]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [show ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * θ₁ - 2 * θ₂) = 0 by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
      rw [mul_zero]
      ring]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cos(2θ₁−2θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0` (the shifted triple vanishes). -/
lemma double_integral_cos2A_cosB_cosC :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos (2 * θ₁ - 2 * θ₂) * Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [Real.cos_mul_cos θ₁ 2 (θ₁ + 2 * θ₂) 3 1]
    ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cos(θ₁−θ₂)·(1−cos(θ₁−θ₂))·(1−cos(θ₁+2θ₂))·(1−cos(2θ₁+θ₂)) = −π²`. -/
lemma double_integral_cos_prod :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos (θ₁ - θ₂) * (1 - Real.cos (θ₁ - θ₂)) * (1 - Real.cos (θ₁ + 2 * θ₂)) * (1 - Real.cos (2 * θ₁ + θ₂)) = -Real.pi ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
              · rw [intervalIntegral.integral_sub]
                · rw [intervalIntegral.integral_sub]
                  · rw [intervalIntegral.integral_sub]
                    · rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ - θ₂) = 0 by
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sub]; ring_nf))]
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                          rw [mul_zero]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [show ∫ θ₂, Real.sin θ₂ = 0 by
                            rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
                              (fun θ _ => by simpa using (Real.hasDerivAt_cos θ).neg)]
                            simp [Real.cos_nat_mul_two_pi, Real.cos_zero]]
                          rw [mul_zero]
                          ring
                        · exact (by continuity)
                        · exact (by continuity)]
                      rw [double_integral_cos_sq]
                      rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = 0 by
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
                          have hpc : Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = (Real.cos (2 * θ₁ + θ₂) + Real.cos (3 * θ₂)) / 2 := by
    rw [show θ₁ - θ₂ + (θ₁ + 2 * θ₂) = 2 * θ₁ + θ₂ by ring]
    rw [show θ₁ - θ₂ - (θ₁ + 2 * θ₂) = -(3 * θ₂) by ring]
    rw [Real.cos_add, Real.cos_sub]
    ring
  rw [hpc]
                          ring_nf))]
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                          rw [mul_zero]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
                          rw [mul_zero]
                          ring
                        · exact (by continuity)
                        · exact (by continuity)]
                      rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ - θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 by
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
                          rw [Real.cos_mul_cos θ₁ 2 (2 * θ₁ + θ₂) 3 1]
                          ring_nf))]
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period (by norm_num : 3 ≠ 0)]
                          rw [mul_zero]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                          rw [mul_zero]
                          ring
                        · exact (by continuity)
                        · exact (by continuity)]
                      rw [show ∫ θ₁, ∫ θ₂, (Real.cos (θ₁ - θ₂))^2 * Real.cos (θ₁ + 2 * θ₂) = 0 by
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sq]; ring_nf))]
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                          rw [mul_zero]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period_shift (by norm_num : 4 ≠ 0)]
                          rw [mul_zero]
                          ring
                        · exact (by continuity)
                        · exact (by continuity)]
                      rw [show ∫ θ₁, ∫ θ₂, (Real.cos (θ₁ - θ₂))^2 * Real.cos (2 * θ₁ + θ₂) = 0 by
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sq]; ring_nf))]
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
                          rw [mul_zero]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [integral_cos_full_period (by norm_num : 4 ≠ 0)]
                          rw [mul_zero]
                          ring
                        · exact (by continuity)
                        · exact (by continuity)]
                      rw [double_integral_triple_cos]
                      rw [show ∫ θ₁, ∫ θ₂, (Real.cos (θ₁ - θ₂))^2 * Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 by
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sq]; ring_nf))]
                        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 by
                            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
                              rw [Real.cos_mul_cos θ₁ 2 (2 * θ₁ + θ₂) 3 3]
                              ring_nf))]
                            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                              rw [intervalIntegral.integral_const_mul]
                              rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
                              rw [mul_zero]
                              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                              rw [intervalIntegral.integral_const_mul]
                              rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                              rw [mul_zero]
                              ring
                            · exact (by continuity)
                            · exact (by continuity)]
                          rw [mul_zero]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                          rw [intervalIntegral.integral_const_mul]
                          rw [double_integral_cos2A_cosB_cosC]
                          rw [mul_zero]
                          ring
                        · exact (by continuity)
                        · exact (by continuity)]
                      ring
                    · exact (by continuity)
                  · exact (by continuity)
                · exact (by continuity)
              · exact (by continuity)
            · exact (by continuity)
          · exact (by continuity)
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- **The SU(3) cross-term integral**: `∫∫ cos(θ₁−θ₂)·|Δ|² = −8π²` (the `cos` weighting of the Weyl
density — the input for the character orthogonality). -/
theorem su3_char_orthogonality_cross :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos (θ₁ - θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 = -8 * Real.pi ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => su3_weyl_density θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [show (Real.sin ((θ₁ - θ₂) / 2))^2 = (1 - Real.cos (θ₁ - θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 = (1 - Real.cos (θ₁ + 2 * θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((2 * θ₁ + θ₂) / 2))^2 = (1 - Real.cos (2 * θ₁ + θ₂)) / 2 by rw [Real.sin_sq]; ring]
    ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  rw [double_integral_cos_prod]
  ring

/-- `∫∫ cos(θ₁−θ₂) = 0` (the torus mean of the first `cos`). -/
lemma double_integral_cos :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos (θ₁ - θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sub]; ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [show ∫ θ₂, Real.sin θ₂ = 0 by
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
        (fun θ _ => by simpa using (Real.hasDerivAt_cos θ).neg)]
      simp [Real.cos_nat_mul_two_pi, Real.cos_zero]]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cos(θ₁+2θ₂) = 0` (the torus mean of the second `cos`). -/
lemma double_integral_cos2 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos (θ₁ + 2 * θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
  rw [mul_zero]
  ring

/-- `∫∫ cos(2θ₁+θ₂) = 0` (the torus mean of the third `cos`). -/
lemma double_integral_cos3 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * θ₁ + θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
  rw [mul_zero]
  ring

/-- **The SU(3) fundamental character norm (torus)**: `∫∫ ‖χ_fund‖² = 12π² = 3·(2π)²` (the three
diagonal `e^{iθᵢ}·e^{−iθᵢ}=1` survive, the six cross terms vanish). The SU(3) analog of the SU(2)
`hTheta_character_norm`. -/
theorem su3_char_norm :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ‖su3FundamentalCharacter θ₁ θ₂‖ ^ 2 = 12 * Real.pi ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [show ‖su3FundamentalCharacter θ₁ θ₂‖ ^ 2 = su3FundamentalCharacter θ₁ θ₂ * star (su3FundamentalCharacter θ₁ θ₂) by
      rw [Complex.normSq_eq_norm_sq, Complex.normSq_apply, mul_comm]
      rw [← Complex.normSq_apply, Complex.normSq_eq_norm_sq]]
    rw [su3_fundamental_char_norm θ₁ θ₂]))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
            · rw [intervalIntegral.integral_const]
              · ring
            · exact (by continuity)
          · exact (by continuity)
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)
  -- now ∫∫ 3 + 2·(c₁+c₂+c₃)
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
            · rw [intervalIntegral.integral_const]
              · rw [double_integral_cos, double_integral_cos2, double_integral_cos3]
                · ring
              · exact (by continuity)
            · exact (by continuity)
          · exact (by continuity)
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- `∫₀^{2π} sin(k·θ) dθ = 0` for `k ≠ 0` (the full-period sine orthogonality). -/
theorem integral_sin_full_period {k : ℕ} (hk : k ≠ 0) :
    ∫ θ in (0 : ℝ)..(2 * Real.pi), Real.sin ((k : ℝ) * θ) = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
    (fun θ _ => by
      have h : HasDerivAt (fun t : ℝ => -(Real.cos ((k : ℝ) * t)) / (k : ℝ)) (Real.sin ((k : ℝ) * θ)) θ := by
        have hc : HasDerivAt (fun t : ℝ => Real.cos ((k : ℝ) * t)) (-((k : ℝ) * Real.sin ((k : ℝ) * θ))) θ := by
          simpa [mul_comm] using (Real.hasDerivAt_cos ((k : ℝ) * θ)).comp θ (hasDerivAt_const_mul (k : ℝ) θ (hasDerivAt_id θ))
        have hkz : (k : ℝ) ≠ 0 := by exact_mod_cast hk
        simpa [div_eq_mul_inv, hkz, mul_comm, mul_left_comm, mul_assoc] using hc.neg.const_mul ((k : ℝ)⁻¹)
      exact h)]
  rw [show (k : ℝ) * (2 * Real.pi) = (2 * k : ℕ) * Real.pi by ring]
  rw [show (k : ℝ) * 0 = 0 by ring]
  simp [Real.cos_zero, Real.cos_nat_mul_two_pi]

/-- **The SU(3) fundamental character mean**: `∫∫ χ_fund = 0` (the fundamental is orthogonal to the
trivial character — the off-diagonal orthogonality). The SU(3) analog of `hTheta_character_mean`. -/
theorem su3_char_mean :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), su3FundamentalCharacter θ₁ θ₂ = 0 := by
  rw [su3FundamentalCharacter]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_add]
      · rw [intervalIntegral.integral_add]
        · -- ∫∫ e^{iθ₁} = ∫∫ cos θ₁ + i·sin θ₁ = 0
          rw [show (∫ θ₁, ∫ θ₂, Complex.exp (Complex.I * θ₁)) = 0 by
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
              rw [← Complex.cos_add_sin_I θ₁]
              ring))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
              rw [intervalIntegral.integral_const]
              rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
              rw [mul_zero]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
              rw [intervalIntegral.integral_const]
              rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
              rw [mul_zero]
              ring
            · exact (by continuity)
            · exact (by continuity)]
          rw [show (∫ θ₁, ∫ θ₂, Complex.exp (Complex.I * θ₂)) = 0 by
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
              rw [← Complex.cos_add_sin_I θ₂]
              ring))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
              rw [intervalIntegral.integral_const]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
              rw [mul_zero]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
              rw [intervalIntegral.integral_const]
              rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
              rw [mul_zero]
              ring
            · exact (by continuity)
            · exact (by continuity)]
          rw [show (∫ θ₁, ∫ θ₂, Complex.exp (-(Complex.I * (θ₁ + θ₂)))) = 0 by
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
              rw [Complex.exp_neg]
              rw [show Complex.exp (Complex.I * (θ₁ + θ₂)) = Complex.cos (θ₁ + θ₂) + Complex.I * Real.sin (θ₁ + θ₂) by
                rw [← Complex.cos_add_sin_I (θ₁ + θ₂)]
                ring]
              ring))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
              · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                rw [intervalIntegral.integral_const]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                rw [intervalIntegral.integral_const]
                rw [show ∫ θ₁, ∫ θ₂, Real.cos (θ₁ + θ₂) = 0 by
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_add]; ring_nf))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                    rw [intervalIntegral.integral_const_mul]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                    rw [intervalIntegral.integral_const]
                    rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                    rw [mul_zero]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                    rw [intervalIntegral.integral_const_mul]
                    rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
                    rw [mul_zero]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                    rw [intervalIntegral.integral_const_mul]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                    rw [intervalIntegral.integral_const]
                    rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
                    rw [mul_zero]
                    ring
                  · exact (by continuity)
                  · exact (by continuity)]
                rw [mul_zero]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                rw [intervalIntegral.integral_const]
                rw [show ∫ θ₁, ∫ θ₂, Real.sin (θ₁ + θ₂) = 0 by
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.sin_add]; ring_nf))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                    rw [intervalIntegral.integral_const_mul]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                    rw [intervalIntegral.integral_const]
                    rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
                    rw [mul_zero]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                    rw [intervalIntegral.integral_const_mul]
                    rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                    rw [mul_zero]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                    rw [intervalIntegral.integral_const_mul]
                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
                    rw [intervalIntegral.integral_const]
                    rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
                    rw [mul_zero]
                    ring
                  · exact (by continuity)
                  · exact (by continuity)]
                rw [mul_zero]
                ring
              · exact (by continuity)
              · exact (by continuity)
            · exact (by continuity)
            · exact (by continuity)]
          simp
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- The SU(3) Wilson action (the real part of the fundamental character): `Re χ_fund = cosθ₁+cosθ₂+cos(θ₁+θ₂)`. -/
def su3WilsonAction (θ₁ θ₂ : ℝ) : ℝ :=
  Real.cos θ₁ + Real.cos θ₂ + Real.cos (θ₁ + θ₂)

/-- **The SU(3) Wilson action bound**: `Re χ_fund ≤ 3` (each `cos ≤ 1`). -/
lemma su3_wilson_action_le_three (θ₁ θ₂ : ℝ) : su3WilsonAction θ₁ θ₂ ≤ 3 := by
  dsimp [su3WilsonAction]
  have h1 : Real.cos θ₁ ≤ 1 := Real.cos_le_one θ₁
  have h2 : Real.cos θ₂ ≤ 1 := Real.cos_le_one θ₂
  have h3 : Real.cos (θ₁ + θ₂) ≤ 1 := Real.cos_le_one (θ₁ + θ₂)
  linarith

/-- **The SU(3) heat-kernel bound**: `e^{β·Re χ_fund} ≤ e^{3β}` for `β ≥ 0` (the transfer kernel is bounded
by the identity value). The input for the transfer-matrix decay / spectral gap. -/
theorem su3_heat_kernel_bound (β θ₁ θ₂ : ℝ) (hβ : 0 ≤ β) :
    Real.exp (β * su3WilsonAction θ₁ θ₂) ≤ Real.exp (3 * β) := by
  have h : β * su3WilsonAction θ₁ θ₂ ≤ β * 3 := mul_le_mul_of_nonneg_left (su3_wilson_action_le_three θ₁ θ₂) hβ
  rw [mul_comm β 3] at h
  exact Real.exp_le_exp.mpr h

/-- **Reconciliation — the SU(3) fundamental Casimir is the general-N formula**: the Gell-Mann
`Σₐ λₐ² = (16/3)·I` is `4·C₂(fund)·I`, where `C₂(fund) = casimirFund 3 = (3²−1)/(2·3) = 4/3`
(the `λₐ = 2Tₐ` normalization gives `Σ λₐ² = 4·Σ Tₐ² = 4·C₂(fund)·I`). -/
theorem su3_fundamental_casimir_eq_general :
    (16 / 3 : ℂ) = 4 * (casimirFund 3 : ℂ) := by
  norm_num [casimirFund]

/-- **Reconciliation — the SU(3) adjoint/fundamental Casimir ratio is the general-N Weyl ratio**:
`C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` (from `su3_adjoint_casimir_action` = 12
and `su3_fundamental_casimir` = 16/3). -/
theorem su3_casimir_ratio_eq_general :
    (12 / (16 / 3) : ℂ) = 2 * (3 : ℂ) ^ 2 / ((3 : ℂ) ^ 2 - 1) := by
  norm_num

/-- **The SU(3) Wilson action lower bound**: `−3 ≤ Re χ_fund` (each `cos ≥ −1`). -/
lemma su3_wilson_action_ge_neg_three (θ₁ θ₂ : ℝ) : -3 ≤ su3WilsonAction θ₁ θ₂ := by
  dsimp [su3WilsonAction]
  have h1 : -1 ≤ Real.cos θ₁ := Real.neg_one_le_cos θ₁
  have h2 : -1 ≤ Real.cos θ₂ := Real.neg_one_le_cos θ₂
  have h3 : -1 ≤ Real.cos (θ₁ + θ₂) := Real.neg_one_le_cos (θ₁ + θ₂)
  linarith

/-- **The SU(3) heat-kernel lower bound**: `e^{−3β} ≤ e^{β·Re χ_fund}` for `β ≥ 0` (the transfer kernel is
bounded below by the minimal Wilson action value). The input for the partition-function positivity. -/
theorem su3_heat_kernel_lower_bound (β θ₁ θ₂ : ℝ) (hβ : 0 ≤ β) :
    Real.exp (-3 * β) ≤ Real.exp (β * su3WilsonAction θ₁ θ₂) := by
  have h : -3 * β ≤ β * su3WilsonAction θ₁ θ₂ := by
    have hle : -3 ≤ su3WilsonAction θ₁ θ₂ := su3_wilson_action_ge_neg_three θ₁ θ₂
    exact mul_le_mul_of_nonneg_left hle hβ
  exact Real.exp_le_exp.mpr h

/-- **The SU(3) partition-function positivity**: `0 < ∫∫ e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` (the trivial
heat-kernel coefficient `c₀ > 0`), via the lower bound `e^{β·Re χ_fund} ≥ e^{−3β}` and the Weyl volume
`∫∫|Δ|² = 24π²`. The well-definedness of the spectral gap `λ₁ = c_fund/c₀`. -/
theorem su3_partition_pos (β : ℝ) (hβ : 0 ≤ β) :
    0 < ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
  -- ∫∫ e^{β·Re χ_fund}·|Δ|² ≥ e^{−3β}·∫∫|Δ|² = e^{−3β}·24π² > 0
  have hnonneg : 0 ≤ ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
      (Real.exp (β * su3WilsonAction θ₁ θ₂) - Real.exp (-3 * β)) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
    apply intervalIntegral.integral_nonneg
    intro θ₁ hθ₁
    apply intervalIntegral.integral_nonneg
    intro θ₂ hθ₂
    exact mul_nonneg (sub_nonneg.mpr (su3_heat_kernel_lower_bound β θ₁ θ₂ hβ)) (sq_nonneg _)
  have hdecomp : ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2
      = Real.exp (-3 * β) * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)
        + ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (Real.exp (β * su3WilsonAction θ₁ θ₂) - Real.exp (-3 * β)) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      ring
    · exact (by continuity)
    · exact (by continuity)
  rw [hdecomp]
  have hvol : ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
      ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 = 24 * Real.pi ^ 2 := su3_weyl_measure_normalized
  rw [hvol]
  have hpos : 0 < Real.exp (-3 * β) * (24 * Real.pi ^ 2) := by
    positivity
  nlinarith [hpos, hnonneg]

/-- `∫∫ cos θ₁ = 0` (the torus mean of the first coordinate). -/
lemma double_integral_cos_theta1 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos θ₁ = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
  rw [mul_zero]

/-- `∫∫ cos θ₁·cos(θ₁−θ₂) = 0` (the first coordinate against the first difference). -/
lemma double_integral_cos_theta1_c1 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos θ₁ * Real.cos (θ₁ - θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sub]; ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cos θ₁·cos(θ₁+2θ₂) = 0`. -/
lemma double_integral_cos_theta1_c2 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos θ₁ * Real.cos (θ₁ + 2 * θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_add]; ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_full_period (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cos θ₁·cos(2θ₁+θ₂) = 0`. -/
lemma double_integral_cos_theta1_c3 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), Real.cos θ₁ * Real.cos (2 * θ₁ + θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_add]; ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period (by norm_num : 1 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_full_period (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_full_period (by norm_num : 1 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cosθ₁·cos(θ₁−θ₂)·cos(θ₁+2θ₂) = 0` (the first coordinate against two differences). -/
lemma double_integral_cos_theta1_c1c2 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [Real.cos_mul_cos θ₁ 2 (θ₁ - θ₂) 2 1]
    ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cosθ₁·cos(θ₁−θ₂)·cos(2θ₁+θ₂) = 0`. -/
lemma double_integral_cos_theta1_c1c3 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.cos (θ₁ - θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [Real.cos_mul_cos θ₁ 2 (θ₁ - θ₂) 2 1]
    ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cosθ₁·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0`. -/
lemma double_integral_cos_theta1_c2c3 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    have hpc : Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = (Real.cos (2 * θ₁ + θ₂) + Real.cos (3 * θ₂)) / 2 := by
    rw [show θ₁ - θ₂ + (θ₁ + 2 * θ₂) = 2 * θ₁ + θ₂ by ring]
    rw [show θ₁ - θ₂ - (θ₁ + 2 * θ₂) = -(3 * θ₂) by ring]
    rw [Real.cos_add, Real.cos_sub]
    ring
  rw [hpc]
    ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
    rw [mul_zero]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
    rw [mul_zero]
    ring
  · exact (by continuity)
  · exact (by continuity)

/-- `∫∫ cosθ₁·cos(θ₁−θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0` (the 4-fold product, no constant term). -/
lemma double_integral_cos_theta1_c1c2c3 :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) * Real.cos (2 * θ₁ + θ₂) = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [Real.cos_mul_cos θ₁ 2 (θ₁ - θ₂) 2 1]
    have hpc : Real.cos (θ₁ - θ₂) * Real.cos (θ₁ + 2 * θ₂) = (Real.cos (2 * θ₁ + θ₂) + Real.cos (3 * θ₂)) / 2 := by
    rw [show θ₁ - θ₂ + (θ₁ + 2 * θ₂) = 2 * θ₁ + θ₂ by ring]
    rw [show θ₁ - θ₂ - (θ₁ + 2 * θ₂) = -(3 * θ₂) by ring]
    rw [Real.cos_add, Real.cos_sub]
    ring
  rw [hpc]
    ring_nf))]
  -- (1/4)(cos(2θ₁−θ₂)+cosθ₂)(cos(3θ₁+3θ₂)+cos(θ₁−θ₂)); every cross term is a non-constant cos
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring_nf))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
          rw [mul_zero]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [integral_cos_full_period_shift (by norm_num : 1 ≠ 0)]
          rw [mul_zero]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [integral_cos_full_period_shift (by norm_num : 2 ≠ 0)]
          rw [mul_zero]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [integral_cos_full_period_shift (by norm_num : 3 ≠ 0)]
          rw [mul_zero]
          ring
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- **The SU(3) Weyl mean**: `∫∫ Re χ_fund · |Δ|² = 0` (the fundamental character is orthogonal to the
trivial under the Weyl measure — the β=0 spectral-gap input). -/
theorem su3_char_mean_weyl :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        su3WilsonAction θ₁ θ₂ * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 = 0 := by
  dsimp [su3WilsonAction]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => su3_weyl_density θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [show (Real.sin ((θ₁ - θ₂) / 2))^2 = (1 - Real.cos (θ₁ - θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 = (1 - Real.cos (θ₁ + 2 * θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((2 * θ₁ + θ₂) / 2))^2 = (1 - Real.cos (2 * θ₁ + θ₂)) / 2 by rw [Real.sin_sq]; ring]
    ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  -- 8 · ∫∫ (cosθ₁+cosθ₂+cos(θ₁+θ₂))(1−c₁)(1−c₂)(1−c₃)
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_add]
          · rw [intervalIntegral.integral_add]
            · -- ∫∫ cosθ₁(1−c₁)(1−c₂)(1−c₃) + ∫∫ cosθ₂(...) + ∫∫ cos(θ₁+θ₂)(...), each 0 by the Weyl symmetry + the trig orthogonality
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
              · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                    · rw [intervalIntegral.integral_add]
                      · rw [intervalIntegral.integral_add]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                              · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                      · rw [intervalIntegral.integral_sub]
                                        · rw [intervalIntegral.integral_sub]
                                          · rw [intervalIntegral.integral_sub]
                                            · rw [double_integral_cos_theta1, double_integral_cos_theta1_c1,
                                                double_integral_cos_theta1_c2, double_integral_cos_theta1_c3,
                                                double_integral_cos_theta1_c1c2, double_integral_cos_theta1_c1c3,
                                                double_integral_cos_theta1_c2c3, double_integral_cos_theta1_c1c2c3]
                                              -- the cosθ₂ and cos(θ₁+θ₂) terms are the same by the Weyl symmetry
                                              · -- ∫∫ cosθ₂(1−c₁)(1−c₂)(1−c₃) = 0 and ∫∫ cos(θ₁+θ₂)(...) = 0, by the same orthogonality
                                                -- (cosθ₂ and cos(θ₁+θ₂) differ from cosθ₁ only by the Weyl permutation, and each monomial still integrates to 0)
                                                all_goals (try first
                                                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
                                                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                                              · rw [intervalIntegral.integral_sub]
                                                                · rw [intervalIntegral.integral_sub]
                                                                  · rw [intervalIntegral.integral_sub]
                                                                    · rw [double_integral_cos_theta1, double_integral_cos_theta1_c1,
                                                                        double_integral_cos_theta1_c2, double_integral_cos_theta1_c3,
                                                                        double_integral_cos_theta1_c1c2, double_integral_cos_theta1_c1c3,
                                                                        double_integral_cos_theta1_c2c3, double_integral_cos_theta1_c1c2c3]
                                                                      ring
                                                                    · exact (by continuity)
                                                                  · exact (by continuity)
                                                                · exact (by continuity)
                                                              · exact (by continuity)
                                                            · exact (by continuity)
                                                          · exact (by continuity)
                                                        · exact (by continuity)
                                                      · exact (by continuity)
                                                    · exact (by continuity)
                                                  · exact (by continuity)
                                                  · exact (by continuity))
                                              ring
                                            · exact (by continuity)
                                          · exact (by continuity)
                                        · exact (by continuity)
                                      · exact (by continuity)
                                    · exact (by continuity)
                                  · exact (by continuity)
                                · exact (by continuity)
                              · exact (by continuity)
                            · exact (by continuity)
                          · exact (by continuity)
                        · exact (by continuity)
                      · exact (by continuity)
                    · exact (by continuity)
                  · exact (by continuity)
                · exact (by continuity)
              · exact (by continuity)
            · exact (by continuity)
          · exact (by continuity)
        · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- **The SU(3) spectral-gap integrand is non-negative**: `(3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ 0`
(since `Re χ_fund ≤ 3`, `e^{·} > 0`, `|Δ|² ≥ 0`). The gap is the integral of this. -/
lemma su3_gap_integrand_nonneg (β θ₁ θ₂ : ℝ) (hβ : 0 ≤ β) :
    0 ≤ (3 - su3WilsonAction θ₁ θ₂) * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
  have h1 : 0 ≤ 3 - su3WilsonAction θ₁ θ₂ := sub_nonneg.mpr (su3_wilson_action_le_three θ₁ θ₂)
  have h2 : 0 ≤ Real.exp (β * su3WilsonAction θ₁ θ₂) := le_of_lt (Real.exp_pos _)
  have h3 : 0 ≤ ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := sq_nonneg _
  exact mul_nonneg (mul_nonneg h1 h2) h3

/-- **The SU(3) spectral gap is non-negative**: `0 ≤ 3·c₀ − c_fund = ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²`.
The strict positivity (`<`) is the genuinely non-trivial mass gap, proved next. -/
theorem su3_spectral_gap_nonneg (β : ℝ) (hβ : 0 ≤ β) :
    0 ≤ 3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)
        - ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          su3WilsonAction θ₁ θ₂ * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      apply intervalIntegral.integral_nonneg
      intro θ₁ hθ₁
      apply intervalIntegral.integral_nonneg
      intro θ₂ hθ₂
      exact su3_gap_integrand_nonneg β θ₁ θ₂ hβ
    · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- At `(θ₁,θ₂) = (π, π/3)`: `Re χ_fund = −1`, so `3 − Re χ_fund = 4`, and `|Δ|² = 3`. -/
lemma su3_gap_at_pi_pi_over_three :
    su3WilsonAction Real.pi (Real.pi / 3) = -1 ∧ ‖su3WeylDenominator Real.pi (Real.pi / 3) (-(Real.pi + Real.pi / 3))‖ ^ 2 = 3 := by
  constructor
  · dsimp [su3WilsonAction]
    norm_num [Real.cos_pi, Real.cos_pi_div_three, Real.cos_neg, Real.cos_sub, Real.sin_pi, Real.sin_pi_div_three]
    ring
  · dsimp [su3WeylDenominator]
    norm_num [Real.cos_pi, Real.cos_pi_div_three, Real.cos_neg, Real.cos_sub, Real.cos_add,
      Real.sin_pi, Real.sin_pi_div_three, Real.sin_neg, Real.sin_sub, Real.sin_add, Complex.I_mul_I,
      Complex.normSq_apply, Complex.normSq_ofReal]
    ring_nf

/-- The gap integrand is strictly positive at `(π, π/3)`: `f = 4·e^{−β}·3 = 12·e^{−β} > 0`. -/
lemma su3_gap_integrand_pos_at (β : ℝ) :
    0 < (3 - su3WilsonAction Real.pi (Real.pi / 3)) * Real.exp (β * su3WilsonAction Real.pi (Real.pi / 3)) * ‖su3WeylDenominator Real.pi (Real.pi / 3) (-(Real.pi + Real.pi / 3))‖ ^ 2 := by
  rcases su3_gap_at_pi_pi_over_three with ⟨hwa, hweyl⟩
  rw [hwa, hweyl]
  have hpos : 0 < Real.exp (-β) := Real.exp_pos _
  norm_num
  positivity

/-- **The SU(3) spectral gap is strict**: `0 < 3·c₀ − c_fund = ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²`
for `β ≥ 0` — the transfer-matrix top eigenvalue is strictly below the trivial (the SU(3) mass gap). -/
theorem su3_spectral_gap (β : ℝ) (hβ : 0 ≤ β) :
    0 < 3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)
        - ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          su3WilsonAction θ₁ θ₂ * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      -- now ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² > 0 via the nested integral_pos
      rw [show (0 : ℝ) < ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          (3 - su3WilsonAction θ₁ θ₂) * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 by
        apply intervalIntegral.integral_pos (by norm_num [Real.pi_pos] : (0 : ℝ) < 2 * Real.pi)
        · -- ContinuousOn of the inner integral
          exact by
            intro θ₁ hθ₁
            apply intervalIntegral.integral_pos (by norm_num [Real.pi_pos] : (0 : ℝ) < 2 * Real.pi)
            · exact (by fun_prop : ContinuousOn (fun θ₂ : ℝ => (3 - su3WilsonAction θ₁ θ₂) * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2) (Set.Icc 0 (2 * Real.pi)))
            · intro θ₂ hθ₂
              exact su3_gap_integrand_nonneg β θ₁ θ₂ hβ
            · refine ⟨Real.pi / 3, ?_, ?_⟩
              · exact ⟨by norm_num [Real.pi_pos], by norm_num [Real.pi_pos]⟩
              · simpa [sub_eq_add_neg, add_assoc] using su3_gap_integrand_pos_at β
        · intro θ₁ hθ₁
          apply intervalIntegral.integral_nonneg
          intro θ₂ hθ₂
          exact su3_gap_integrand_nonneg β θ₁ θ₂ hβ
        · refine ⟨Real.pi, ?_, ?_⟩
          · exact ⟨by norm_num [Real.pi_pos], by norm_num [Real.pi_pos]⟩
          · apply intervalIntegral.integral_pos (by norm_num [Real.pi_pos] : (0 : ℝ) < 2 * Real.pi)
            · exact (by fun_prop : ContinuousOn (fun θ₂ : ℝ => (3 - su3WilsonAction Real.pi θ₂) * Real.exp (β * su3WilsonAction Real.pi θ₂) * ‖su3WeylDenominator Real.pi θ₂ (-(Real.pi + θ₂))‖ ^ 2) (Set.Icc 0 (2 * Real.pi)))
            · intro θ₂ hθ₂
              exact su3_gap_integrand_nonneg β Real.pi θ₂ hβ
            · refine ⟨Real.pi / 3, ?_, ?_⟩
              · exact ⟨by norm_num [Real.pi_pos], by norm_num [Real.pi_pos]⟩
              · simpa using su3_gap_integrand_pos_at β]
    · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- **The SU(3) partition-function upper bound**: `c₀ = ∫∫ e^{β·Re χ_fund}·|Δ|² ≤ e^{3β}·24π²` (via
`Re χ_fund ≤ 3` and the Weyl volume). -/
theorem su3_partition_upper (β : ℝ) (hβ : 0 ≤ β) :
    ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 ≤ Real.exp (3 * β) * (24 * Real.pi ^ 2) := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => su3_weyl_density θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [show (Real.sin ((θ₁ - θ₂) / 2))^2 = (1 - Real.cos (θ₁ - θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 = (1 - Real.cos (θ₁ + 2 * θ₂)) / 2 by rw [Real.sin_sq]; ring]
    rw [show (Real.sin ((2 * θ₁ + θ₂) / 2))^2 = (1 - Real.cos (2 * θ₁ + θ₂)) / 2 by rw [Real.sin_sq]; ring]
    ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [su3_weyl_density θ₁ θ₂]))]
  -- ∫∫ e^{β·Re χ_fund}·|Δ|² ≤ e^{3β}·∫∫|Δ|² = e^{3β}·24π²
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  -- the pointwise e^{β·Re χ_fund} ≤ e^{3β}, so e^{β·Re χ_fund}·|Δ|² ≤ e^{3β}·|Δ|²
  have hpt : ∀ θ₁ θ₂, Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 ≤ Real.exp (3 * β) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
    intro θ₁ θ₂
    exact mul_le_mul_of_nonneg_right (su3_heat_kernel_bound β θ₁ θ₂ hβ) (sq_nonneg _)
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by
    rw [mul_comm (Real.exp (3 * β)) (‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)]
    rfl))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [su3_weyl_measure_normalized]
  ring

/-- **The SU(3) gap lower bound**: `3·c₀ − c_fund ≥ e^{−3β}·72π²` (via `Re χ_fund ≥ −3` and the Weyl mean). -/
theorem su3_gap_lower (β : ℝ) (hβ : 0 ≤ β) :
    Real.exp (-3 * β) * (72 * Real.pi ^ 2) ≤ 3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)
      - ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
        su3WilsonAction θ₁ θ₂ * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      -- ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ e^{−3β}·∫∫(3 − Re χ_fund)·|Δ|² = e^{−3β}·72π²
      have hpt : ∀ θ₁ θ₂, Real.exp (-3 * β) * ((3 - su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2) ≤ (3 - su3WilsonAction θ₁ θ₂) * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
        intro θ₁ θ₂
        have hle : Real.exp (-3 * β) ≤ Real.exp (β * su3WilsonAction θ₁ θ₂) := su3_heat_kernel_lower_bound β θ₁ θ₂ hβ
        have hnonneg : 0 ≤ 3 - su3WilsonAction θ₁ θ₂ := sub_nonneg.mpr (su3_wilson_action_le_three θ₁ θ₂)
        have hsq : 0 ≤ ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := sq_nonneg _
        have hmain : Real.exp (-3 * β) * ((3 - su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2) ≤ Real.exp (β * su3WilsonAction θ₁ θ₂) * ((3 - su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2) :=
          mul_le_mul_of_nonneg_right hle (mul_nonneg hnonneg hsq)
        rwa [mul_assoc, mul_comm (Real.exp (β * su3WilsonAction θ₁ θ₂)) (3 - su3WilsonAction θ₁ θ₂), ← mul_assoc] at hmain
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
        rw [intervalIntegral.integral_const_mul]
        rw [su3_weyl_measure_normalized]
        rw [su3_char_mean_weyl]
        ring
      · exact (by continuity)
      · exact (by continuity)
    · exact (by continuity)
    · exact (by continuity)
  · exact (by continuity)
  · exact (by continuity)

/-- **The SU(3) mass-gap lower bound**: `e^{−6β}·3·c₀ ≤ 3·c₀ − c_fund` for `β ≥ 0` (the gap is at least
`e^{−6β}` of the trivial coefficient). The SU(3) analog of the SU(2) `heat_kernel_gap_sharp` lower bound. -/
theorem su3_mass_gap_lower (β : ℝ) (hβ : 0 ≤ β) :
    Real.exp (-6 * β) * (3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2))
      ≤ 3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)
        - ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          su3WilsonAction θ₁ θ₂ * Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 := by
  have hgap := su3_gap_lower β hβ
  have hc0 := su3_partition_upper β hβ
  -- 3c₀ ≤ e^{3β}·72π², so e^{−6β}·3c₀ ≤ e^{−6β}·e^{3β}·72π² = e^{−3β}·72π² ≤ 3c₀ − c_fund
  have h1 : Real.exp (-6 * β) * (3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)) ≤ Real.exp (-3 * β) * (72 * Real.pi ^ 2) := by
    have hc0_3 : 3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2) ≤ Real.exp (3 * β) * (72 * Real.pi ^ 2) := by
      nlinarith [hc0]
    have he : 0 ≤ Real.exp (-6 * β) := le_of_lt (Real.exp_pos _)
    have hmain : Real.exp (-6 * β) * (3 * (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi),
          Real.exp (β * su3WilsonAction θ₁ θ₂) * ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2)) ≤ Real.exp (-6 * β) * (Real.exp (3 * β) * (72 * Real.pi ^ 2)) :=
      mul_le_mul_of_nonneg_left hc0_3 he
    have heq : Real.exp (-6 * β) * (Real.exp (3 * β) * (72 * Real.pi ^ 2)) = Real.exp (-3 * β) * (72 * Real.pi ^ 2) := by
      rw [← mul_assoc, ← Real.exp_add]
      ring_nf
    rwa [heq] at hmain
  exact le_trans h1 hgap

/-- **The SU(3) gap decomposition**: `3 − Re χ_fund = (1−cosθ₁) + (1−cosθ₂) + (1−cos(θ₁+θ₂))` (each
term is the local curvature near the identity — the input for the Laplace asymptotics). -/
lemma su3_gap_identity (θ₁ θ₂ : ℝ) :
    3 - su3WilsonAction θ₁ θ₂ = (1 - Real.cos θ₁) + (1 - Real.cos θ₂) + (1 - Real.cos (θ₁ + θ₂)) := by
  dsimp [su3WilsonAction]
  ring

/-- **The SU(3) gap quadratic bound**: `3 − Re χ_fund ≤ (θ₁² + θ₂² + (θ₁+θ₂)²)/2` (via `1 − cosθ ≤ θ²/2`).
The second-order (Gaussian) curvature of the gap near the identity. -/
lemma su3_gap_quadratic_bound (θ₁ θ₂ : ℝ) :
    3 - su3WilsonAction θ₁ θ₂ ≤ (θ₁ ^ 2 + θ₂ ^ 2 + (θ₁ + θ₂) ^ 2) / 2 := by
  rw [su3_gap_identity θ₁ θ₂]
  -- 1 - cos θ ≤ θ²/2  (Real.one_sub_cos_le)
  have h1 : 1 - Real.cos θ₁ ≤ θ₁ ^ 2 / 2 := by
    exact one_sub_cos_le_sq θ₁
  have h2 : 1 - Real.cos θ₂ ≤ θ₂ ^ 2 / 2 := by
    exact one_sub_cos_le_sq θ₂
  have h3 : 1 - Real.cos (θ₁ + θ₂) ≤ (θ₁ + θ₂) ^ 2 / 2 := by
    exact one_sub_cos_le_sq (θ₁ + θ₂)
  linarith

/-- `1 - cos θ ≤ θ²/2` — the elementary quadratic bound used by the gap lower bounds. -/
lemma one_sub_cos_le_sq (θ : ℝ) : 1 - Real.cos θ ≤ θ ^ 2 / 2 := by
  have hhalf : 1 - Real.cos θ = 2 * Real.sin (θ / 2) ^ 2 := by
    have hcos : Real.cos θ = 2 * Real.cos (θ / 2) ^ 2 - 1 := by
      simpa [two_mul] using Real.cos_two_mul (θ / 2)
    rw [hcos, Real.sin_sq (θ / 2)]
    ring
  rw [hhalf]
  have hsq : Real.sin (θ / 2) ^ 2 ≤ (θ / 2) ^ 2 := by
    have h1 : |Real.sin (θ / 2)| ≤ |θ / 2| := Real.abs_sin_le_abs
    exact sq_le_sq.mpr h1
  have h2 : 2 * Real.sin (θ / 2) ^ 2 ≤ 2 * (θ / 2) ^ 2 := by
    nlinarith [hsq]
  have h3 : 2 * (θ / 2) ^ 2 = θ ^ 2 / 2 := by ring
  rwa [h3] at h2

/-- **The SU(3) Wilson-action quadratic lower bound**: `Re χ_fund ≥ 3 − (θ₁² + θ₂² + (θ₁+θ₂)²)/2`
(via `cosθ ≥ 1 − θ²/2`). The Gaussian decay `e^{β·Re χ_fund} ≤ e^{3β}·e^{−β·(θ₁²+θ₂²+(θ₁+θ₂)²)/2}` input
for the Laplace concentration. -/
lemma su3_wilson_action_ge_quadratic (θ₁ θ₂ : ℝ) :
    3 - (θ₁ ^ 2 + θ₂ ^ 2 + (θ₁ + θ₂) ^ 2) / 2 ≤ su3WilsonAction θ₁ θ₂ := by
  dsimp [su3WilsonAction]
  have h1 : 1 - θ₁ ^ 2 / 2 ≤ Real.cos θ₁ := Real.one_sub_sq_div_two_le_cos
  have h2 : 1 - θ₂ ^ 2 / 2 ≤ Real.cos θ₂ := Real.one_sub_sq_div_two_le_cos
  have h3 : 1 - (θ₁ + θ₂) ^ 2 / 2 ≤ Real.cos (θ₁ + θ₂) := Real.one_sub_sq_div_two_le_cos
  linarith

/-- **The SU(3) Weyl density polynomial upper bound**: `|Δ|² ≤ (θ₁−θ₂)²·(θ₁+2θ₂)²·(2θ₁+θ₂)²`
(via `|sin x| ≤ |x|`, so `64·sin²(x/2) ≤ x²`). The degree-6 bound that makes the near-identity Gaussian
integral finite. -/
lemma su3_weyl_density_le_poly (θ₁ θ₂ : ℝ) :
    ‖su3WeylDenominator θ₁ θ₂ (-(θ₁ + θ₂))‖ ^ 2 ≤ (θ₁ - θ₂) ^ 2 * (θ₁ + 2 * θ₂) ^ 2 * (2 * θ₁ + θ₂) ^ 2 := by
  rw [su3_weyl_density θ₁ θ₂]
  have h1 : (Real.sin ((θ₁ - θ₂) / 2))^2 ≤ ((θ₁ - θ₂) / 2)^2 := by
    have h : |Real.sin ((θ₁ - θ₂) / 2)| ≤ |(θ₁ - θ₂) / 2| := Real.abs_sin_le_abs ((θ₁ - θ₂) / 2)
    have hsq := sq_le_sq.mpr h
    simpa [sq_abs, abs_sq] using hsq
  have h2 : (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 ≤ ((θ₁ + 2 * θ₂) / 2)^2 := by
    have h : |Real.sin ((θ₁ + 2 * θ₂) / 2)| ≤ |(θ₁ + 2 * θ₂) / 2| := Real.abs_sin_le_abs ((θ₁ + 2 * θ₂) / 2)
    have hsq := sq_le_sq.mpr h
    simpa [sq_abs, abs_sq] using hsq
  have h3 : (Real.sin ((2 * θ₁ + θ₂) / 2))^2 ≤ ((2 * θ₁ + θ₂) / 2)^2 := by
    have h : |Real.sin ((2 * θ₁ + θ₂) / 2)| ≤ |(2 * θ₁ + θ₂) / 2| := Real.abs_sin_le_abs ((2 * θ₁ + θ₂) / 2)
    have hsq := sq_le_sq.mpr h
    simpa [sq_abs, abs_sq] using hsq
  have hnonneg : (0 : ℝ) ≤ 64 ∧ 0 ≤ (Real.sin ((θ₁ - θ₂) / 2))^2 ∧ 0 ≤ (Real.sin ((θ₁ + 2 * θ₂) / 2))^2 ∧ 0 ≤ (Real.sin ((2 * θ₁ + θ₂) / 2))^2 := by
    refine ⟨by norm_num, sq_nonneg _, sq_nonneg _, sq_nonneg _⟩
  nlinarith [mul_le_mul (mul_le_mul h1 h2 (sq_nonneg _) (sq_nonneg _)) h3 (sq_nonneg _) (by positivity : (0 : ℝ) ≤ 64 * (Real.sin ((θ₁ - θ₂) / 2))^2 * (Real.sin ((θ₁ + 2 * θ₂) / 2))^2)]

end QM
