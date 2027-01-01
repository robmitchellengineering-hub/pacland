import Mathlib
import Covering

/-! Covering count (measure form) — the "ambient ball covering" estimate underlying
the ball estimate b ≤ B·L. The pairwise-disjoint open (ρ/2)-balls around a
ρ-separated finite set in a radius-R ball all lie in the (R+ρ/2)-ball, so
`|S| · vol(ball 0 (ρ/2)) ≤ vol(ball 0 (R+ρ/2))`. Translation invariance of `volume`
comes from `EuclideanSpace.volume_ball` being independent of the centre. -/
open MeasureTheory
open scoped BigOperators
namespace YangMills.Pacland.WilsonAnimals

theorem measure_card_mul_ball_le {d : ℕ} [NeZero d]
    (S : Finset (EuclideanSpace ℝ (Fin d))) (ρ R : ℝ)
    (hsep : ∀ x ∈ S, ∀ y ∈ S, x ≠ y → ρ ≤ dist x y)
    (hball : ∀ x ∈ S, dist 0 x ≤ R) :
    (S.card : ENNReal) * volume (Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (ρ/2))
      ≤ volume (Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (R + ρ/2)) := by
  have hv (x : EuclideanSpace ℝ (Fin d)) :
      volume (Metric.ball x (ρ/2)) = volume (Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (ρ/2)) := by
    rw [EuclideanSpace.volume_ball, EuclideanSpace.volume_ball]
  have hpd : Set.PairwiseDisjoint (S : Set (EuclideanSpace ℝ (Fin d)))
      (fun x : EuclideanSpace ℝ (Fin d) => Metric.ball x (ρ/2)) := by
    intro x hx y hy hxy
    exact ball_half_disjoint_of_separated (hsep x (by simpa using hx) y (by simpa using hy) hxy)
  have hm : ∀ b ∈ S, MeasurableSet (Metric.ball b (ρ/2)) := by
    intro b hb
    exact Metric.isOpen_ball.measurableSet
  have hsum : (∑ x ∈ S, volume (Metric.ball x (ρ/2))) =
      volume (⋃ x ∈ S, Metric.ball x (ρ/2)) := by
    exact (measure_biUnion_finset hpd hm).symm
  have hcontain : (⋃ x ∈ (S : Set (EuclideanSpace ℝ (Fin d))), Metric.ball x (ρ/2)) ⊆
      Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (R + ρ/2) := by
    intro z hz
    rcases Set.mem_iUnion₂.mp hz with ⟨x, hxS, hxz⟩
    have h0x : dist 0 x ≤ R := hball x (by simpa using hxS)
    have hzx : dist z x < ρ/2 := Metric.mem_ball.mp hxz
    have hx0 : dist x 0 ≤ R := by simpa [dist_comm] using h0x
    have hd : dist z 0 ≤ dist z x + dist x 0 := dist_triangle z x 0
    exact Metric.mem_ball.mpr (by nlinarith [hd, hzx, hx0])
  calc
    (S.card : ENNReal) * volume (Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (ρ/2))
        = ∑ x ∈ S, volume (Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (ρ/2)) := by simp
    _ = ∑ x ∈ S, volume (Metric.ball x (ρ/2)) := by
          refine Finset.sum_congr rfl (fun x hx => (hv x).symm)
    _ = volume (⋃ x ∈ S, Metric.ball x (ρ/2)) := hsum
    _ ≤ volume (Metric.ball (0 : EuclideanSpace ℝ (Fin d)) (R + ρ/2)) := by
          exact measure_mono hcontain

end YangMills.Pacland.WilsonAnimals
