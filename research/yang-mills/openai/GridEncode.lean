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

/-- A point is within h of its own grid centre: `|u - h·⌊u/h⌋| < h`. This is the
cell-membership half of the grid encoding (each point is covered by the ρ-ball
centred at its floor code). -/
theorem abs_sub_mul_floor_lt {u h : ℝ} (hh : 0 < h) :
    |u - h * ⌊u / h⌋| < h := by
  have hf : u - h * ⌊u / h⌋ = h * Int.fract (u / h) := by
    rw [Int.fract]
    field_simp [hh.ne']
  rw [hf, abs_mul, abs_of_pos hh]
  have h0 : 0 ≤ Int.fract (u / h) := Int.fract_nonneg _
  have h1 : Int.fract (u / h) < 1 := Int.fract_lt_one _
  have habs : |Int.fract (u / h)| = Int.fract (u / h) := abs_of_nonneg h0
  rw [habs]
  nlinarith [h1, hh]

end YangMills.Pacland.WilsonAnimals
