import Mathlib

/-! Grid-covering core (the measure half of the GLN discrete ball estimate
`Haar(ball(1,R)) ≤ (2⌈Rd/ρ⌉+1)^d · p`, which replaces the ambient volume argument).
A finite set of closed ρ-balls covering the space, each of measure ≤ p, bounds the
total measure by |S|·p. The counting half (the code-fiber cover `hcover` and the
uniform ball mass `hball` from Haar invariance) is supplied by the caller. -/
open MeasureTheory
open scoped BigOperators
namespace YangMills.Pacland.WilsonAnimals

theorem measure_le_card_mul_of_ball_cover {X : Type*} [PseudoMetricSpace X]
    [MeasurableSpace X] [OpensMeasurableSpace X]
    (μ : Measure X) (S : Finset X) (ρ : ℝ) (p : ENNReal)
    (hcover : ∀ x, ∃ s ∈ S, dist x s ≤ ρ)
    (hball : ∀ s ∈ S, μ (Metric.closedBall s ρ) ≤ p) :
    μ Set.univ ≤ (S.card : ENNReal) * p := by
  have hsub : Set.univ ⊆ ⋃ s ∈ S, Metric.closedBall s ρ := by
    intro x hx
    rcases hcover x with ⟨s, hs, hd⟩
    exact Set.mem_iUnion₂.mpr ⟨s, hs, hd⟩
  calc
    μ Set.univ ≤ μ (⋃ s ∈ S, Metric.closedBall s ρ) := measure_mono hsub
    _ ≤ ∑ s ∈ S, μ (Metric.closedBall s ρ) := by
          exact measure_biUnion_finset_le _ _
    _ ≤ ∑ s ∈ S, p := by
          exact Finset.sum_le_sum (fun s hs => hball s hs)
    _ = (S.card : ENNReal) * p := by simp

end YangMills.Pacland.WilsonAnimals
