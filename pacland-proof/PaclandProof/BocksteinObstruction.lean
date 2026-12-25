import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Matrix.Basic

/-! # Prime-power lifting obstruction — the Bockstein dual certificate (§58–59)

The v46 handover's predictive-control target: **explicit obstruction maps** that explain *why* an
individual modular invariant fails to lift to higher prime powers, rather than merely counting them.
The classical tool is the Bockstein/connecting homomorphism: for an integer constraint `M` and a mod-p
solution `v` (`M·v = p·b`), the obstruction is `β(v) = [b] ∈ coker(M mod p)`; it vanishes iff `v`
lifts to `ker(M mod p²)`. A **dual certificate** `y` with `yᵀM = 0` and `y·b ≠ 0` proves the lift is
impossible. Kernel-checked here over `ZMod p` (the image-obstruction half; the mod-p² lifting half is
the §58 Smith-normal-form statement, cited). Also kernel-checked: the adjoint action of the norm-5
generator `q = 1+2i` — `v ↦ q·v·q̄` has matrix `A = [[5,0,0],[0,−3,−4],[0,4,−3]]` on `(i,j,k)`, the
exact matrix used in `prime_obstruction.py`. -/

namespace PaclandProof

/-- The norm-5 generator `q = 1+2i` and its conjugate. -/
def genQ : Quaternion ℤ := ⟨1, 2, 0, 0⟩
def genQc : Quaternion ℤ := ⟨1, -2, 0, 0⟩

/-- **The adjoint action** `v ↦ q·v·q̄` on the imaginary basis `(i,j,k)` gives the columns of the
matrix `A = [[5,0,0],[0,−3,−4],[0,4,−3]]` (§55; the exact matrix of `prime_obstruction.py`). -/
theorem adjoint_columns :
    (genQ * ⟨0,1,0,0⟩ * genQc = ⟨0,5,0,0⟩) ∧
    (genQ * ⟨0,0,1,0⟩ * genQc = ⟨0,0,-3,4⟩) ∧
    (genQ * ⟨0,0,0,1⟩ * genQc = ⟨0,0,-4,-3⟩) := by
  refine ⟨?_, ?_, ?_⟩
  · ext <;> norm_num [genQ, genQc]
  · ext <;> norm_num [genQ, genQc]
  · ext <;> norm_num [genQ, genQc]

/-- **The Bockstein dual certificate (§59).** If `yᵀM = 0` (left kernel) and `y·b ≠ 0` over `ZMod p`,
then `b` is not in the image of `M` — so a mod-p invariant whose obstruction is `b` cannot be in the
image, hence does not lift. The proof is the identity `y·(M·w) = (yᵀM)·w`
(`Matrix.dotProduct_mulVec`): `y·b = y·(M·w) = (yᵀM)·w = 0`, contradicting `y·b ≠ 0`. -/
theorem dual_certificate_obstructs {m n : ℕ} (p : ℕ) [Fact p.Prime]
    (M : Matrix (Fin m) (Fin n) (ZMod p)) (b : Fin m → ZMod p) (y : Fin m → ZMod p)
    (hyM : Matrix.vecMul y M = 0)
    (hyb : y ⬝ᵥ b ≠ 0) :
    ¬ ∃ w : Fin n → ZMod p, M.mulVec w = b := by
  rintro ⟨w, hw⟩
  have h0 : y ⬝ᵥ b = 0 := by
    calc
      y ⬝ᵥ b = y ⬝ᵥ (M.mulVec w) := by rw [hw]
      _ = (Matrix.vecMul y M) ⬝ᵥ w := by rw [Matrix.dotProduct_mulVec]
      _ = 0 ⬝ᵥ w := by rw [hyM]
      _ = 0 := by simp
  exact hyb h0

end PaclandProof
