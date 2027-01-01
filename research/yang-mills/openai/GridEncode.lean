import Mathlib

/-! Grid-encoding diameter fact (the last counting piece of the GLN discrete
grid covering): two reals with the same floor `⌊·/h⌋` lie in the same length-h
cell, so differ by < h. Together with `sqrt_sum_sq_le_sqrt_mul` this gives the
code-fibre diameter ≤ √d·h ≤ ρ for h = ρ/d. -/
namespace YangMills.Pacland.WilsonAnimals

theorem abs_lt_of_floor_eq {a b h : ℝ} (hh : 0 < h) :
    ⌊a / h⌋ = ⌊b / h⌋ → |a - b| < h := by
  intro hfloor
  have hx : a / h < (⌊b / h⌋ : ℝ) + 1 := by
    simpa [hfloor] using Int.lt_floor_add_one (a / h)
  have ha : (⌊b / h⌋ : ℝ) ≤ a / h := by
    simpa [hfloor] using Int.floor_le (a / h)
  have hb : (⌊b / h⌋ : ℝ) ≤ b / h := Int.floor_le _
  have hy : b / h < (⌊b / h⌋ : ℝ) + 1 := Int.lt_floor_add_one _
  have hd : |a / h - b / h| < 1 := by
    rw [abs_lt]
    constructor <;> nlinarith
  have hrel : |a - b| = |a / h - b / h| * h := by
    have heq : a - b = (a / h - b / h) * h := by field_simp [hh.ne']
    rw [heq, abs_mul, abs_of_pos hh]
  nlinarith

end YangMills.Pacland.WilsonAnimals
