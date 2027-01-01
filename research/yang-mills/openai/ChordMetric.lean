import PublicWilson
import YM.Gauge.MatrixGroup

/-! Opaque chord-metric abstraction for the spanning-tree lower bound.

The raw `YM.Gauge.chord`/`price` definitions unfold to Frobenius norms and
traces of a 4-fold `Matrix (Fin r) (Fin r) ℂ` product, so any tactic that does
`whnf` on a face plaquette times out. Proving the triangle step here — with
`chord`/`price` as opaque variables carrying only `triangle`, `inv`, `nonneg`
and `price = chord²/2` — avoids that blowup entirely, then `face_price_le_sum_chords`
instantiates it on the actual Wilson plaquette. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.WilsonAnimals
open MeasureTheory

/-- Pure metric fact: price of a 4-fold group product is at most half the
square of the sum of the four link chords. `chord` is a variable, never
unfolded, so this elaborates fast. -/
theorem price_prod_four_le {G : Type*} [Group G]
    (chord : G → ℝ) (price : G → ℝ)
    (h_triangle : ∀ u v, chord (u * v) ≤ chord u + chord v)
    (h_inv : ∀ u, chord u⁻¹ = chord u)
    (h_nonneg : ∀ u, 0 ≤ chord u)
    (h_price : ∀ u, price u = chord u ^ 2 / 2)
    (a b c d : G) :
    price (a * (b * (c⁻¹ * d⁻¹))) ≤
      ((chord a + chord b) + (chord c + chord d)) ^ 2 / 2 := by
  have htri : chord (a * (b * (c⁻¹ * d⁻¹))) ≤ chord a + chord b + chord c + chord d := by
    have h1 := h_triangle a (b * (c⁻¹ * d⁻¹))
    have h2 := h_triangle b (c⁻¹ * d⁻¹)
    have h3 := h_triangle c⁻¹ d⁻¹
    have h3' : chord (c⁻¹ * d⁻¹) ≤ chord c + chord d := by
      simpa [h_inv c, h_inv d] using h3
    nlinarith
  rw [h_price (a * (b * (c⁻¹ * d⁻¹)))]
  have hn : 0 ≤ chord (a * (b * (c⁻¹ * d⁻¹))) := h_nonneg _
  have hs : 0 ≤ chord a + chord b + chord c + chord d := by
    nlinarith [h_nonneg a, h_nonneg b, h_nonneg c, h_nonneg d]
  nlinarith

variable (g : GaugeGroup)

def core : YM.Gauge := ⟨g.n, g.image, g.imageClosed⟩

/-- Concrete triangle-inequality step of the spanning-tree lower bound:
`price(plaquette) ≤ (Σ link chords)²/2`. Four links in the ρ-ball
(`chord ≤ √(2/β)`) give `price ≤ 16/β`. -/
theorem face_price_le_sum_chords (l : ℕ+) (U : Configuration g l) (x : Site l) (i j : Axis) :
    (core g).price (plaquette U x i j) ≤
      (((core g).chord (U (x,i)) + (core g).chord (U (x + Pi.single i 1, j))) +
        ((core g).chord (U (x + Pi.single j 1, i)) + (core g).chord (U (x,j)))) ^ 2 / 2 := by
  exact (price_prod_four_le (core g).chord (core g).price
    (core g).chord_triangle (core g).chord_inv (core g).chord_nonneg
    (fun u => by rw [(core g).chord_price u]; ring)
    (U (x,i)) (U (x + Pi.single i 1, j)) (U (x + Pi.single j 1, i)) (U (x,j)))

/-- Energy bound used in the spanning-tree lower bound: four links with
chord ≤ c give face price ≤ 8 c². With c = √(2/β) (the ρ-ball radius) this is
`price ≤ 16/β`. -/
theorem face_price_le_8_mul_sq (l : ℕ+) (U : Configuration g l) (x : Site l) (i j : Axis)
    (c : ℝ) (hc : 0 ≤ c)
    (h1 : (core g).chord (U (x,i)) ≤ c)
    (h2 : (core g).chord (U (x + Pi.single i 1, j)) ≤ c)
    (h3 : (core g).chord (U (x + Pi.single j 1, i)) ≤ c)
    (h4 : (core g).chord (U (x,j)) ≤ c) :
    (core g).price (plaquette U x i j) ≤ 8 * c ^ 2 := by
  have hn1 : 0 ≤ (core g).chord (U (x,i)) := (core g).chord_nonneg _
  have hn2 : 0 ≤ (core g).chord (U (x + Pi.single i 1, j)) := (core g).chord_nonneg _
  have hn3 : 0 ≤ (core g).chord (U (x + Pi.single j 1, i)) := (core g).chord_nonneg _
  have hn4 : 0 ≤ (core g).chord (U (x,j)) := (core g).chord_nonneg _
  have h := face_price_le_sum_chords g l U x i j
  nlinarith

end YangMills.Pacland.WilsonAnimals
