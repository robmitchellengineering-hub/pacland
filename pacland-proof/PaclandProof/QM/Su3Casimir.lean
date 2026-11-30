import Mathlib
import PaclandProof.QM.Su3Character
import PaclandProof.QM.YMMassGap2D

/-!
# The SU(3) Casimir — the general-G finite-volume spectral gap
-/

open scoped BigOperators

noncomputable section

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

/-- **The SU(3) fundamental quadratic Casimir**: `Σₐ λₐ² = (16/3)·I`. -/
theorem su3_fundamental_casimir :
    (∑ a : Fin 8, su3GellMann a ^ 2) = ((16 / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ)) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su3GellMann, pow_two, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply_eq,
      Matrix.add_apply, Fin.sum_univ_three, Fin.sum_univ_eight, Complex.I_mul_I]
  <;> field_simp [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  <;> norm_num [← Complex.ofReal_pow, Real.sq_sqrt]
  <;> ring

/-- **The SU(3) Fierz conjugation average**: `Σₐ λₐ·M·λₐ = 2·Tr(M)·I − (2/3)·M`. -/
theorem su3_fierz (M : Matrix (Fin 3) (Fin 3) ℂ) :
    (∑ a : Fin 8, su3GellMann a * M * su3GellMann a)
      = (2 : ℂ) • (Matrix.trace M) • (1 : Matrix (Fin 3) (Fin 3) ℂ) - (2 / 3 : ℂ) • M := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su3GellMann, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply_eq,
      Matrix.trace, Matrix.sub_apply, Matrix.add_apply, Fin.sum_univ_three, Fin.sum_univ_eight, Complex.I_mul_I,
      Matrix.vecMul, Matrix.vecMul_cons,
      Matrix.vecHead, Matrix.vecTail, Fin.cons_zero, Fin.cons_succ,
      Matrix.cons_val_zero, Matrix.cons_val_succ, Matrix.vecMul_empty]
  <;> field_simp [Real.sq_sqrt (by norm_num : 0 ≤ (3:ℝ))]
  <;> norm_num [← Complex.ofReal_pow, Real.sq_sqrt]
  <;> ring

/-- **The SU(3) adjoint Casimir action**: `Σₐ [λₐ,[λₐ,M]] = 12·M` for traceless `M`. -/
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

end QM
