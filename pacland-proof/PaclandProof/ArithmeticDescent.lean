import Mathlib.Data.Complex.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.Tactic

/-! # Arithmetic–representation connection (item 6): quaternion descent over Q(i)

For `B = (−1,−1)` over `Q` with splitting field `Q(i)`, the matrix generators
`I = diag(i,−i)` and `J = [[0,1],[−1,0]]` satisfy `I² = J² = −1`, `IJ = −JI`, and the conjugation
descent `J·I·J⁻¹ = −I` realises complex conjugation `σ(i) = −i` projectively (via `J`, which is fixed
by `σ`). The obstruction cocycle is `c(σ,σ) = J·σ(J) = J² = −1`; its nontriviality in
`H²(Gal(Q(i)/Q), Q(i)ˣ) ≅ Qˣ/N(Q(i)ˣ)` follows because `−1` is not a norm from `Q(i)` (a sum of two
rational squares is nonnegative). This is the connecting map `H¹(K,PGLₙ) → H²(K,Gₘ)`: a projective
representation descends to a genuine one iff its cocycle is a coboundary (a norm). -/

namespace PaclandProof

open Matrix

/-- The generator `I = diag(i,−i)` over `ℂ`. -/
def Igen : Matrix (Fin 2) (Fin 2) ℂ := !![Complex.I, 0; 0, -Complex.I]

/-- The generator `J = [[0,1],[−1,0]]` (real entries, fixed by complex conjugation). -/
def Jgen : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; -1, 0]

/-- `I² = −1`. -/
theorem Igen_sq_neg_one : Igen * Igen = -1 := by
  ext i j <;> fin_cases i <;> fin_cases j <;> norm_num [Igen, Matrix.mul_apply, Matrix.neg_apply]

/-- `J² = −1`. -/
theorem Jgen_sq_neg_one : Jgen * Jgen = -1 := by
  ext i j <;> fin_cases i <;> fin_cases j <;> norm_num [Jgen, Matrix.mul_apply, Matrix.neg_apply]

/-- `IJ = −JI` (the quaternion anti-commutation). -/
theorem IJ_anticommute : Igen * Jgen = -(Jgen * Igen) := by
  ext i j <;> fin_cases i <;> fin_cases j <;> norm_num [Igen, Jgen, Matrix.mul_apply, Matrix.neg_apply]

/-- `J·I·J = I`, so `J·I·J⁻¹ = −I` (since `J⁻¹ = −J`): `J` conjugates `I` to its Galois conjugate
`−I`, realising complex conjugation projectively. -/
theorem descent_JIJ : Jgen * Igen * Jgen = Igen := by
  ext i j <;> fin_cases i <;> fin_cases j <;> norm_num [Igen, Jgen, Matrix.mul_apply]

/-- **The norm obstruction.** `−1` is not a norm from `Q(i)`: no rational `a,b` have `a²+b² = −1`
(since `a²+b² ≥ 0`). Hence the cocycle `c(σ,σ) = −1` is NOT a coboundary — the projective descent is
genuinely obstructed. -/
theorem neg_one_not_norm_from_Q_i (a b : ℚ) : a ^ 2 + b ^ 2 ≠ -1 := by
  nlinarith [sq_nonneg a, sq_nonneg b]

end PaclandProof
