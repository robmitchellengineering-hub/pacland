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
