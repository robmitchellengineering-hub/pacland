import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Comparison on the doubled probability space of a stationary update.
Only the equality of the marginal norms and the untouched slice are used. -/
noncomputable section
set_option autoImplicit false
namespace YangMills.Pacland.HGateForm
open scoped InnerProductSpace
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- X and X' are the observable before and after updating one slice. Y is its
unchanged time translate. The left side is the lazy update form. -/
theorem parallel_le_drop (X X' Y : E) (h : ‖X' - Y‖ = ‖X - Y‖)
    (hY : ‖Y‖ = ‖X‖) :
    ‖X - X'‖ ^ 2 / 4 ≤ 2 * (‖X‖ ^ 2 - inner ℝ X Y) := by
  have tri : ‖X - X'‖ ≤ ‖X - Y‖ + ‖Y - X'‖ := by
    simpa only [dist_eq_norm] using dist_triangle X Y X'
  rw [norm_sub_rev Y X',h] at tri
  have sq := pow_le_pow_left₀ (norm_nonneg _) tri 2
  have he := norm_sub_sq_real X Y
  rw [hY] at he
  nlinarith [sq]

/-- Hilbert-space version of the midpoint price inequality. -/
theorem midpoint (a b z : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hz : ‖z‖ = 1)
    (r : ℝ) (hr : 0 ≤ r) (he : r^2 = (1 + inner ℝ a b)/2) :
    2 * (1 - r) ≤ (1 - inner ℝ a z) + (1 - inner ℝ b z) := by
  have h := norm_add_sq_real a b
  rw [ha,hb] at h
  have hu : ‖a+b‖ ≤ 2*r := by
    apply (sq_le_sq₀ (norm_nonneg _) (by positivity : 0 ≤ 2*r)).mp
    nlinarith
  have ht := real_inner_le_norm (a+b) z
  rw [inner_add_left,hz,mul_one] at ht
  linarith

#print axioms parallel_le_drop
#print axioms midpoint

/-- Signed inverse proposals remove the entire linear Wilson increment.
At least one orientation lies below the common quadratic cap. -/
theorem inverse_pair {a b c : ℝ} (h : a+b ≤ 2*c) : a ≤ c ∨ b ≤ c := by
  by_contra! he
  linarith [he.1,he.2]

/-- Trace bound at one face after diagonalizing the proposal. -/
theorem one_face {ι : Type} [Fintype ι] (t u : ι → ℝ)
    (ht : ∀ i, t i ≤ 1) (hu : ∀ i, u i ≤ 1) :
    ∑ i, (1 - t i)*u i ≤ ∑ i, (1 - t i) := by
  exact Finset.sum_le_sum fun i _ =>
    mul_le_of_le_one_right (sub_nonneg.mpr (ht i)) (hu i)

#print axioms inverse_pair
#print axioms one_face
end YangMills.Pacland.HGateForm
