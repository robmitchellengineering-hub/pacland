import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Dual tests for the physical three-return defect. Work over the reals
(realify complex L²). X,Y are conditional expectations on the two posts.
J is a boundary function, so pairing it with an interior field needs no
conditional density. The existence of a uniform witness is NOT assumed
in the identity or derived by the finite-dimensional test. -/
noncomputable section
set_option autoImplicit false
namespace YangMills.Pacland.HGateSeam
open scoped InnerProductSpace
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

def score (A B J : E) := 2 * inner ℝ J (A - B) - ‖J‖^2

theorem defect (A B X Y J : E)
    (h : inner ℝ J (A - B) = inner ℝ J (X - Y)) :
    (‖X‖^2 - inner ℝ X Y) - (inner ℝ X Y - ‖Y‖^2) =
      score A B J + ‖J - (X - Y)‖^2 := by
  unfold score
  rw [h,norm_sub_sq_real J,norm_sub_sq_real X]
  ring

theorem witness (A B X Y J : E) (q err : ℝ)
    (h : inner ℝ J (A - B) = inner ℝ J (X - Y))
    (w : (1-q) * (‖X‖^2 - inner ℝ X Y) ≤ score A B J + err) :
    inner ℝ X Y - ‖Y‖^2 ≤ q * (‖X‖^2 - inner ℝ X Y) + err := by
  linarith [defect A B X Y J h, sq_nonneg ‖J - (X - Y)‖]

theorem approx (A B X Y J : E) (q err : ℝ)
    (h : inner ℝ J (A - B) = inner ℝ J (X - Y))
    (good : inner ℝ X Y - ‖Y‖^2 ≤ q * (‖X‖^2 - inner ℝ X Y))
    (close : ‖J - (X - Y)‖^2 ≤ err) :
    (1-q) * (‖X‖^2 - inner ℝ X Y) ≤ score A B J + err := by
  linarith [defect A B X Y J h]

#print axioms defect
#print axioms witness
#print axioms approx
end YangMills.Pacland.HGateSeam
