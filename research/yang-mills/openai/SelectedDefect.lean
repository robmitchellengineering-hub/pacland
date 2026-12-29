import ConstructedReadings
import OrderedDefect

/- Conditional adapter for one constructed witness. The two convergence
   premises and the physical estimate must refer to the same signed data. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE.Orbits YM.Nonperturbative Filter Topology
variable {g : GaugeGroup} {C : YM.Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : EveryPhase.Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

theorem selected_target_of_defect
    (reg : WilsonRegularity (wilsonFamily C)) {order : ℕ → ℕ}
    (inc : StrictMono order) (h : (hierarchy F Q).Properties order)
    (M : ℝ) (hM : 0 < M)
    (a : Word (hierarchy F Q) → ℕ → ℕ → ℕ → ℝ)
    (b : Word (hierarchy F Q) → ℕ → ℕ → ℝ)
    (mesh : ∀ w n, ∀ᶠ j in atTop, Tendsto (a w n j) atTop (𝓝 (b w n j)))
    (volume : ∀ w n, Tendsto (b w n) atTop
      (𝓝 (phaseDrop F L w (n+1) F.α.atPoint -
        Real.exp (-M)^2 * phaseDrop F L w n F.α.atPoint)))
    (bound : ∀ w n, ∀ ε : ℝ, 0 < ε →
      ∃ᶠ j in atTop, ∃ᶠ k in atTop, a w n j k ≤ ε) :
    Target g := by
  refine ⟨wilsonFamily C, reg, order, inc, hierarchy F Q, h, M, hM, ?_⟩
  apply exclude (hierarchy F Q) h M
  intro w ε he
  refine drop_small (reading (hierarchy F Q) w) M hM ?_ ε he
  intro n
  rw [reading_on_selected F L Q h, reading_on_selected F L Q h]
  exact sub_nonpos.mp (ordered_defect (a w n) (b w n) (mesh w n) (volume w n) (bound w n))

#print axioms selected_target_of_defect
end YangMills.Pacland
