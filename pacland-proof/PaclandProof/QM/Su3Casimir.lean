import Mathlib
import PaclandProof.QM.Su3Character

/-!
# The SU(3) Casimir — the general-G finite-volume spectral gap

The SU(2) tower's first rung is the Casimir `Σ eᵢ×(eᵢ×v) = −2v` (= 2, the adjoint Casimir). This file is
the SU(3) generalization: the 8 Gell-Mann matrices, their fundamental quadratic Casimir `Σₐ λₐ² = (16/3)·I`,
and the trace normalization `Tr(λₐ λ_b) = 2δ_ab`. Each value is computed, never `def`-ed.
-/

open scoped BigOperators

namespace QM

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

/-- **The Gell-Mann trace normalization**: `Tr(λₐ²) = 2` for every generator. -/
theorem su3_gellmann_trace_sq (a : Fin 8) : Matrix.trace (su3GellMann a ^ 2) = (2 : ℂ) := by
  fin_cases a <;> simp [su3GellMann, pow_two, Matrix.mul_apply, Matrix.trace, Fin.sum_univ_two,
    Fin.sum_univ_three, complex_I_sq]
  <;> ring

/-- **The SU(3) fundamental quadratic Casimir**: `Σₐ λₐ² = (16/3)·I` (the eigenvalue `(N²−1)/N·2 = 16/3`
with the `Tr λₐλ_b = 2δ_ab` normalization, for N = 3). The SU(3) generalization of `casimir_su2`. -/
theorem su3_fundamental_casimir :
    (∑ a : Fin 8, su3GellMann a ^ 2) = ((16 / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ)) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su3GellMann, pow_two, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply_eq,
      Matrix.add_apply, Fin.sum_univ_three, Fin.sum_univ_eight, complex_I_sq]
  <;> norm_num [complex_I_sq]
  <;> ring

end QM

/-- **The SU(3) Fierz identity**: `Σₐ λₐ·M·λₐ = 2·Tr(M)·I − (2/3)·M` (the `2δ_ab` normalization,
`2Tr(M)·I − (2/N)·M` for N = 3). The SU(3) generalization of `su2_pauli_conj_sum` — the conjugation
average behind the adjoint Casimir and the heat-kernel spectral identification. -/
theorem su3_fierz (M : Matrix (Fin 3) (Fin 3) ℂ) :
    (∑ a : Fin 8, su3GellMann a * M * su3GellMann a)
      = (2 : ℂ) • Matrix.trace M • (1 : Matrix (Fin 3) (Fin 3) ℂ) - (2 / 3 : ℂ) • M := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su3GellMann, Matrix.mul_apply, Matrix.smul_apply, smul_eq_mul, Matrix.one_apply_eq,
      Matrix.trace, Matrix.sub_apply, Matrix.add_apply, Fin.sum_univ_three, Fin.sum_univ_eight, complex_I_sq]
  <;> ring_nf
  <;> norm_num [complex_I_sq]
  <;> ring

/-- **The SU(3) adjoint Casimir action**: `Σₐ [λₐ,[λₐ,M]] = 12·M` for traceless `M` (the double
commutator, `Σ λₐ²M − 2Σ λₐMλₐ + MΣ λₐ²`). In the `2δ_ab` normalization the adjoint quadratic Casimir
is `12`, so `C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` — the `C₂(G)=N` that feeds
the β-function `c = 12π²/(11N)`. -/
theorem su3_adjoint_casimir_action (M : Matrix (Fin 3) (Fin 3) ℂ) (hM : Matrix.trace M = 0) :
    (∑ a : Fin 8, (su3GellMann a ^ 2 * M - 2 • (su3GellMann a * M * su3GellMann a) + M * su3GellMann a ^ 2))
      = (12 : ℂ) • M := by
  calc
    (∑ a : Fin 8, (su3GellMann a ^ 2 * M - 2 • (su3GellMann a * M * su3GellMann a) + M * su3GellMann a ^ 2))
        = (∑ a : Fin 8, su3GellMann a ^ 2 * M) - (∑ a : Fin 8, 2 • (su3GellMann a * M * su3GellMann a)) + (∑ a : Fin 8, M * su3GellMann a ^ 2) := by
            simp [Finset.sum_sub_distrib, Finset.sum_add_distrib]
    _ = ((∑ a : Fin 8, su3GellMann a ^ 2) * M) - 2 • (∑ a : Fin 8, su3GellMann a * M * su3GellMann a) + (M * (∑ a : Fin 8, su3GellMann a ^ 2)) := by
            simp [Matrix.sum_mul, Matrix.mul_sum, Finset.sum_smul, smul_eq_mul]
    _ = (16 / 3 : ℂ) • M - 2 • ((2 : ℂ) • Matrix.trace M • (1 : Matrix (Fin 3) (Fin 3) ℂ) - (2 / 3 : ℂ) • M) + (16 / 3 : ℂ) • M := by
            rw [su3_fundamental_casimir, su3_fierz M]
            simp [Matrix.one_mul, Matrix.mul_one]
    _ = (12 : ℂ) • M := by
            rw [hM]
            simp [Matrix.sub_smul, Matrix.smul_smul]
            ring

/-- **The SU(3) fundamental character's squared norm**: `|χ_fund|² = 3 + 2·(cos(θ₁−θ₂) + cos(θ₁+2θ₂) +
cos(2θ₁+θ₂))` (the 3 diagonal + 6 cross terms of `(e^{iθ₁}+e^{iθ₂}+e^{−i(θ₁+θ₂)})`). The SU(3) analog of
the SU(2) `|χ₁|² = 2 + 2cos(2θ)`. -/
theorem su3_fundamental_char_norm (θ₁ θ₂ : ℝ) :
    su3FundamentalCharacter θ₁ θ₂ * star (su3FundamentalCharacter θ₁ θ₂)
      = 3 + 2 * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ + 2 * θ₂) + Real.cos (2 * θ₁ + θ₂)) := by
  rw [su3FundamentalCharacter]
  rw [star_add, star_add]
  rw [Complex.star_exp, Complex.star_exp, Complex.star_exp]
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
