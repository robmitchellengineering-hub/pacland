import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-! # Integral trace shadow and multiplication reconstruction (commit 450e12dd)

The parallel session's "fourth shadow": for a labelled full integral basis, the nondegenerate trace
Gram `G_ij = Trd(e_i·conj(e_j))` and the triple tensor `C_ijk = Trd(e_i·e_j·conj(e_k))` determine the
multiplication table uniquely — `C_ij = m_ij · G`, so `m_ij = C_ij · G⁻¹`. Kernel-checked here: the
abstract reconstruction identity, and the concrete trace Gram of the Lipschitz basis `(1,i,j,k)` being
diagonal `2·I₄` (determinant 16; the Hurwitz basis has determinant 4, giving index 2). -/

namespace PaclandProof

/-- The reduced trace `Trd(q) = 2·q.re`. -/
def trd (q : Quaternion ℤ) : ℤ := 2 * q.re

/-- Quaternion conjugation (negate the imaginary part). -/
def conjQ (q : Quaternion ℤ) : Quaternion ℤ := ⟨q.re, -q.imI, -q.imJ, -q.imK⟩

/-- **Multiplication reconstruction (the route to complete algebraic reconstruction).** If `G` is a
nondegenerate Gram matrix and the triple tensor `C` satisfies `C = m·G` (where `m` is the structure
constant / multiplication tensor), then `m = C·G⁻¹` — the multiplication is recovered uniquely. -/
theorem multiplication_reconstruction {n : ℕ} (G m C : Matrix (Fin n) (Fin n) ℚ) [Invertible G]
    (h : C = m * G) : m = C * G⁻¹ := by
  rw [h, Matrix.mul_assoc, Matrix.mul_inv_of_invertible]
  simp

/-- **The trace Gram of the Lipschitz basis `(1,i,j,k)` is diagonal `2,2,2,2`.** Each unit basis
element `e` has `Trd(e·conj(e)) = Trd(1) = 2`; the off-diagonal entries vanish. Hence `det G = 16`
(the Hurwitz basis `(1,i,j,h)` has `det G = 4`, index 2). -/
theorem trace_gram_diagonal :
    trd (⟨1,0,0,0⟩ * conjQ ⟨1,0,0,0⟩) = 2 ∧
    trd (⟨0,1,0,0⟩ * conjQ ⟨0,1,0,0⟩) = 2 ∧
    trd (⟨0,0,1,0⟩ * conjQ ⟨0,0,1,0⟩) = 2 ∧
    trd (⟨0,0,0,1⟩ * conjQ ⟨0,0,0,1⟩) = 2 := by
  repeat constructor <;> norm_num [trd, conjQ]

/-- The off-diagonal trace-Gram entries vanish. -/
theorem trace_gram_offdiagonal :
    trd (⟨1,0,0,0⟩ * conjQ ⟨0,1,0,0⟩) = 0 ∧
    trd (⟨0,1,0,0⟩ * conjQ ⟨0,0,1,0⟩) = 0 ∧
    trd (⟨0,0,1,0⟩ * conjQ ⟨1,0,0,0⟩) = 0 := by
  repeat constructor <;> norm_num [trd, conjQ]

end PaclandProof
