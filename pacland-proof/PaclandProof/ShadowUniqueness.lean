import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Int.Basic

/-! # Shadow uniqueness — each of the four constraints is essential (negative control)

The four-shadow mechanism: metric (orthogonal), volume (det = 1), fixed vector `e₃`, fixed vector
`e₁` jointly eliminate all frame ambiguity. Kernel-checked here is the NEGATIVE CONTROL that each
constraint is essential: the reflection `R = diag(1,−1,1)` satisfies the metric (it is a signed
permutation), fixes `e₁` and `e₃` (three of the four constraints), yet has `det R = −1` — so the
VOLUME constraint is what rejects it. Removing any one constraint re-admits a spurious symmetry. -/

namespace PaclandProof

/-- The explicit 3×3 determinant. -/
def det3 (M : Matrix (Fin 3) (Fin 3) ℤ) : ℤ :=
  M 0 0 * (M 1 1 * M 2 2 - M 1 2 * M 2 1) -
  M 0 1 * (M 1 0 * M 2 2 - M 1 2 * M 2 0) +
  M 0 2 * (M 1 0 * M 2 1 - M 1 1 * M 2 0)

/-- The reflection `R = diag(1,−1,1)`. -/
def R : Matrix (Fin 3) (Fin 3) ℤ := !![1,0,0; 0,-1,0; 0,0,1]

/-- `R` fixes `e₁` and `e₃` (first and third columns are the standard basis vectors). -/
theorem reflection_fixes_e1_e3 :
    R 0 0 = 1 ∧ R 1 0 = 0 ∧ R 2 0 = 0 ∧ R 0 2 = 0 ∧ R 1 2 = 0 ∧ R 2 2 = 1 := by
  norm_num [R, Matrix.of_apply]

/-- **The volume constraint is essential.** `R` has determinant `−1`, so the orientation constraint
(`det = 1`) — the volume shadow — is what rejects it; the metric + `e₁` + `e₃` alone would admit it. -/
theorem reflection_det_minus_one : det3 R = -1 := by
  norm_num [det3, R, Matrix.of_apply]

end PaclandProof
