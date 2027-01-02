import YM.Gauge.MatrixGroup
import Mathlib.Algebra.Order.Chebyshev

/-! Bulk-Bianchi cube transport — the two mathematical cores.
`chord_prod_le_sum` is the chord telescoping; with the Cauchy–Schwarz
`(Σaᵢ)² ≤ n·Σaᵢ²` (mathlib `sq_sum_le_card_mul_sum_sq`) these give the exact
all-group inequality `X_f ≤ 5·Σ_{other five} X_g` of the dense-bulk repair. The
remaining (combinatorial) step is the specific cube gauge-transport word identity
`δ(1,∏bᵢ) ≤ δ(1,∏tᵢ) + Σᵢ δ(bᵢ,tᵢ)` mapping each term to one other-cube face. -/
set_option autoImplicit false
set_option maxHeartbeats 2000000
noncomputable section
namespace YangMills.Pacland.WilsonAnimals
open scoped Matrix.Norms.Frobenius

variable (G : YM.Gauge)

/-- Iterated chord triangle: the chord of an ordered product is ≤ the sum of the
factor chords. This is the telescoping core of the cube transport. -/
theorem chord_prod_le_sum (l : List G.El) :
    G.chord l.prod ≤ (l.map (fun x => G.chord x)).sum := by
  induction l with
  | nil => simp
  | cons a l ih =>
      rw [List.prod_cons, List.map_cons, List.sum_cons]
      exact le_trans (G.chord_triangle a l.prod) (add_le_add (le_refl (G.chord a)) ih)

/-- Cauchy–Schwarz for a 5-term square (the cube has one top face + four sides):
`(a₀+…+a₄)² ≤ 5·(a₀²+…+a₄²)`. Directly `sq_sum_le_card_mul_sum_sq` on `Fin 5`. -/
theorem sq_sum_five_le (a : Fin 5 → ℝ) :
    (∑ i : Fin 5, a i) ^ 2 ≤ 5 * ∑ i : Fin 5, (a i) ^ 2 := by
  simpa using (sq_sum_le_card_mul_sum_sq (s := (Finset.univ : Finset (Fin 5))) (f := a))

/-- Abstract bulk-Bianchi inequality: if `chord u ≤ Σᵢ chord(vᵢ)` (telescoping) then
`price u ≤ n·Σᵢ price(vᵢ)` (Cauchy–Schwarz + `chord² = 2·price`). This is the analytic
content of `X_f ≤ 5·Σ X_g`; the cube word supplies the `vᵢ` = the five other faces. -/
theorem price_le_card_mul_sum_price {n : ℕ} (u : G.El) (v : Fin n → G.El)
    (h : G.chord u ≤ ∑ i : Fin n, G.chord (v i)) :
    G.price u ≤ (n : ℝ) * ∑ i : Fin n, G.price (v i) := by
  have hsq : G.chord u ^ 2 ≤ (∑ i : Fin n, G.chord (v i)) ^ 2 := by
    exact sq_le_sq.mpr (by
      rw [abs_of_nonneg (G.chord_nonneg u)]
      rw [abs_of_nonneg (Finset.sum_nonneg (fun i _ => G.chord_nonneg (v i)))]
      exact h)
  have hcs : (∑ i : Fin n, G.chord (v i)) ^ 2 ≤ (n : ℝ) * ∑ i : Fin n, G.chord (v i) ^ 2 := by
    simpa using (sq_sum_le_card_mul_sum_sq (s := (Finset.univ : Finset (Fin n))) (f := fun i => G.chord (v i)))
  have hmain : G.chord u ^ 2 ≤ (n : ℝ) * ∑ i : Fin n, G.chord (v i) ^ 2 := le_trans hsq hcs
  rw [G.chord_price u] at hmain
  have hsum : ∑ i : Fin n, G.chord (v i) ^ 2 = 2 * ∑ i : Fin n, G.price (v i) := by
    calc
      ∑ i : Fin n, G.chord (v i) ^ 2 = ∑ i : Fin n, 2 * G.price (v i) := by
        refine Finset.sum_congr rfl ?_
        intro i _
        exact G.chord_price (v i)
      _ = 2 * ∑ i : Fin n, G.price (v i) := by rw [Finset.mul_sum]
  rw [hsum] at hmain
  nlinarith

end YangMills.Pacland.WilsonAnimals
