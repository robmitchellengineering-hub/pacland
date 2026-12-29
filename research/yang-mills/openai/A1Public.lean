import A1Native
import PublicReading

set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE YM.OPE.Orbits YM.Nonperturbative YM.Boundary
variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : YM.EveryPhase.Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

theorem heat_on_selected (w : Word (hierarchy F Q)) (n : ℕ) :
    heatReturn (hierarchy F Q) w n = phaseReturn F L w n F.α.atPoint :=
  hierarchy_pair F L Q w n

def phaseDrop (w : List (S.Union × YangMills.TestFunction)) (n : ℕ)
    (i : F.α.space.X) : ℝ :=
  phaseReturn F L w n i - phaseReturn F L w (n+1) i

theorem reading_on_selected {order : ℕ → ℕ} (h : (hierarchy F Q).Properties order)
    (w : Word (hierarchy F Q)) (n : ℕ) :
    reading (hierarchy F Q) w n = phaseDrop F L w n F.α.atPoint := by
  exact (reading_eq_heat_sub _ h w n).trans
    (congrArg₂ (fun a b : ℝ => a - b)
      (heat_on_selected F L Q w n) (heat_on_selected F L Q w (n+1)))

#print axioms heat_on_selected
#print axioms reading_on_selected
end YangMills.Pacland
