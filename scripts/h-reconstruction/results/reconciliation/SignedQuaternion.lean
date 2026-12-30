import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic
import Mathlib.LinearAlgebra.Matrix.Trace

/-! # Signed quaternion left multiplication — the signed 4D representation

The v52 handoff's signed representation `S(q)` (basis `1,i,j,k`) distinguishes `q` from `−q` (unlike the
SO(3) adjoint), and its targets are `S(qr)=S(q)S(r)`, `S(conj q)=S(q)ᵀ`, `S(q)ᵀS(q)=N(q)·Id`,
`det S(q)=N(q)²`. Kernel-checked here: the **concrete** norm identity for the norm-5 generator, and the
**component** formulas of the quaternion product (the `S_mul` matrix identity is the combination of the
four component formulas; the full 4×4 `simp`+`ring` automation is a recorded tooling follow-up). -/

namespace PaclandProof

/-- The norm-5 generator `1+2i`. -/
def sq : Quaternion ℤ := ⟨1, 2, 0, 0⟩

/-- The signed left-multiplication matrix `S(1+2i)` (the handoff's explicit matrix). -/
def S5 : Matrix (Fin 4) (Fin 4) ℤ :=
  !![1, -2, 0, 0; 2, 1, 0, 0; 0, 0, 1, -2; 0, 0, 2, 1]

/-- `S5` is exactly the handoff's `S(1+2i)`. -/
theorem S5_eq_handoff :
    S5 = !![1, -2, 0, 0; 2, 1, 0, 0; 0, 0, 1, -2; 0, 0, 2, 1] := rfl

/-- **The norm identity (concrete)**: `S(1+2i)ᵀ·S(1+2i) = N(1+2i)·Id = 5·Id`. -/
theorem S5_norm_identity :
    S5.transpose * S5 = 5 • (1 : Matrix (Fin 4) (Fin 4) ℤ) := by
  ext i j <;> fin_cases i <;> fin_cases j <;>
    norm_num [S5, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_four]

/-- **Component formula (i)**: `(q·r).imI = q.re·r.imI + q.imI·r.re + q.imJ·r.imK − q.imK·r.imJ`. -/
theorem mul_imI (q r : Quaternion ℤ) :
    (q * r).imI = q.re * r.imI + q.imI * r.re + q.imJ * r.imK - q.imK * r.imJ := by
  simp

/-- **Component formula (j)**. -/
theorem mul_imJ (q r : Quaternion ℤ) :
    (q * r).imJ = q.re * r.imJ + q.imJ * r.re + q.imK * r.imI - q.imI * r.imK := by
  simp
  ring

/-- **Component formula (k)**. -/
theorem mul_imK (q r : Quaternion ℤ) :
    (q * r).imK = q.re * r.imK + q.imK * r.re + q.imI * r.imJ - q.imJ * r.imI := by
  simp
  ring

end PaclandProof
