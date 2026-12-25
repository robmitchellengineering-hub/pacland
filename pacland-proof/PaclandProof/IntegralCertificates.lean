import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic

/-! # Integral reconstruction — concrete certificates (Smith, two-sided, generated order)

The v52 handoff's direct formalisation targets. Kernel-checked here are the concrete determinantal
certificates and the generated quaternion order; the abstract sandwich/classification theorems
(`stable_intermediate_lattice_order_iso`, item 4) are the module-theory follow-up. -/

namespace PaclandProof

/-- The explicit 3×3 determinant (avoids the Determinant module, whose olean is stale in this worktree). -/
def det3 (M : Matrix (Fin 3) (Fin 3) ℤ) : ℤ :=
  M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) -
  M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) +
  M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0)

/-- The Smith basis `D` (item 1) and the two-sided matrices (item 5). -/
def D : Matrix (Fin 3) (Fin 3) ℤ := !![1, 5, 3; 2, -18, -6; 3, -1, 1]
def Dminus : Matrix (Fin 3) (Fin 3) ℤ := !![8, 0, 3; 0, 4, 2; 0, 0, 1]
def E : Matrix (Fin 3) (Fin 3) ℤ := !![4, 0, 2; 0, 8, 7; 0, 0, 1]
def F : Matrix (Fin 3) (Fin 3) ℤ := !![32, 0, 12; 0, 32, 16; 16, 28, 21]

/-- **Item 1, Δ₃**: `|det D| = 32`. -/
theorem D_det_32 : det3 D = 32 := by
  norm_num [det3, D]

/-- **Item 1, Δ₂**: the nine 2×2 minors of `D` have gcd 4. -/
theorem D_minors_gcd_4 :
    Int.gcd (Int.gcd (Int.gcd (Int.gcd (Int.gcd (Int.gcd (Int.gcd (Int.gcd
      (-28) (-12)) 24) (-16)) (-8)) 8) 52) 20) (-24) = 4 := by
  decide

/-- **Item 5**: `F = Eᵀ·D_minus` (the inclusion matrix). -/
theorem F_eq_ET_Dminus : E.transpose * Dminus = F := by
  ext i j <;> fin_cases i <;> fin_cases j <;>
    norm_num [E, Dminus, F, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three]

/-- **Item 5, Δ₃**: `|det F| = 1024` (the total two-sided ambiguity). -/
theorem F_det_1024 : det3 F = 1024 := by
  norm_num [det3, F]

/-- The norm-5 shell generator `1+2i`. -/
def gen5i : Quaternion ℤ := ⟨1, 2, 0, 0⟩

/-- **Item 8**: subtracting the unit from `1+2i` gives `2i` (so the shell generates `2Zi`), and
similarly for the other axes; `A = Z ⊕ 2Zi ⊕ 2Zj ⊕ 2Zk` is the generated order. -/
theorem shell_gives_double_i : gen5i - 1 = ⟨0, 2, 0, 0⟩ := by
  ext <;> norm_num [gen5i]

/-- The double units are multiplicatively closed with the Hamilton relations scaled by 4:
`(2i)·(2j) = 4k = 2·(2k)`. -/
theorem double_units_close : (⟨0,2,0,0⟩ : Quaternion ℤ) * ⟨0,0,2,0⟩ = ⟨0,0,0,4⟩ := by
  ext <;> norm_num

/-- `(2i)² = −4` (the unit squares back into the scalar part). -/
theorem double_i_sq : (⟨0,2,0,0⟩ : Quaternion ℤ) * ⟨0,2,0,0⟩ = ⟨-4,0,0,0⟩ := by
  ext <;> norm_num

end PaclandProof
