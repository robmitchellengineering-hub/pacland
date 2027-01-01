import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Tactic.Ring

set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open scoped NNReal InnerProductSpace

variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

theorem plant_time_add (t : ℕ → ℝ≥0) (ht : ∀ n, (t n : ℝ) = (n : ℝ))
    (n j : ℕ) : t n / 2 + (t j + t n / 2) = t (n+j) := by
  have h : t (n+j) = t n + t j := by
    apply NNReal.eq
    rw [NNReal.coe_add, ht, ht, ht, Nat.cast_add]
  rw [h]
  ring

theorem plant_shift (E : ℝ≥0 → H →L[ℂ] H)
    (time : ∀ t s, E (t+s) = (E t).comp (E s))
    (swing : ∀ t x y, inner ℂ (E t x) y = inner ℂ x (E t y))
    (x : H) (a b c : ℝ≥0) (ht : a+(b+a) = c) :
    inner ℂ (E a x) (E b (E a x)) = inner ℂ x (E c x) := by
  rw [swing, ← ht, time a (b+a), time b a]
  rfl

theorem plant_expand {m : ℕ} (p : Fin m → H) (c : Fin m → ℂ) (E : H →L[ℂ] H) :
    inner ℂ (∑ a, c a • p a) (E (∑ b, c b • p b)) =
      ∑ a, ∑ b, star (c a) * c b * inner ℂ (p a) (E (p b)) := by
  rw [map_sum, sum_inner]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [inner_sum]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [map_smul, inner_smul_left, inner_smul_right, mul_assoc]
  rfl

#print axioms plant_time_add
#print axioms plant_shift
#print axioms plant_expand
end YangMills.Pacland
