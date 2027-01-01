import Mathlib

/-! Covering facts for the ball-covering estimate (b ≤ B·L) in the spanning-tree
lower bound. A ρ-separated set has pairwise-disjoint open (ρ/2)-balls, which is
the disjointness used to bound the number of ρ-separated points by volume. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.WilsonAnimals

/-- If two points are at distance ≥ ρ, their open (ρ/2)-balls are disjoint. -/
theorem ball_half_disjoint_of_separated {X : Type*} [MetricSpace X]
    {x y : X} {ρ : ℝ} (h : ρ ≤ dist x y) :
    Disjoint (Metric.ball x (ρ/2)) (Metric.ball y (ρ/2)) := by
  rw [Set.disjoint_left]
  intro z hz hz'
  have hx : dist z x < ρ/2 := Metric.mem_ball.mp hz
  have hy : dist z y < ρ/2 := Metric.mem_ball.mp hz'
  have ht : dist x y ≤ dist x z + dist z y := dist_triangle x z y
  have hx' : dist x z < ρ/2 := by simpa [dist_comm] using hx
  nlinarith

/-- A ρ-separated set S: its points' open (ρ/2)-balls are pairwise disjoint. -/
theorem balls_half_pairwise_disjoint {X : Type*} [MetricSpace X] (ρ : ℝ)
    (S : Set X) (hsep : ∀ x ∈ S, ∀ y ∈ S, x ≠ y → ρ ≤ dist x y) :
    ∀ x ∈ S, ∀ y ∈ S, x ≠ y → Disjoint (Metric.ball x (ρ/2)) (Metric.ball y (ρ/2)) := by
  intro x hx y hy hxy
  exact ball_half_disjoint_of_separated (hsep x hx y hy hxy)

end YangMills.Pacland.WilsonAnimals
