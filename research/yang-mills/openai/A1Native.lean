import HierarchyBridge
import YM.EveryPhase.Projection

/-! Candidate native A1. This stage has no PACLAND dependencies.
Keep the scalar integral outside the dependent change of actor. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE YM.OPE.Orbits YM.Nonperturbative YM.Boundary
open MeasureTheory
open scoped NNReal InnerProductSpace

#check YangMills.vector_eq
#check YM.EveryPhase.bHeat_pair
#check YM.EveryPhase.Almanac.baseR

def tick (n : ℕ) : ℝ≥0 := ⟨(n : ℝ), Nat.cast_nonneg n⟩

def actorMoment {G : YM.Gauge} {R : YM.Register G} {S : YM.Table R}
    (A : YM.Boundary.Wightman S) (w : List (S.Union × YangMills.TestFunction)) (n : ℕ) : ℝ :=
  ∫ p, YM.EveryPhase.boltz (tick n) p ∂A.momentum.diagonal (A.operators.vector w)

variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : YM.EveryPhase.Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

def phaseReturn (w : List (S.Union × YangMills.TestFunction)) (n : ℕ)
    (i : F.α.space.X) : ℝ :=
  let x := (L.actors i).operators.vector w
  (inner ℂ x (YM.EveryPhase.bHeat (L.J i) (tick n) x)).re

theorem actor_pair (w : List (S.Union × YangMills.TestFunction)) (n : ℕ)
    (i : F.α.space.X) :
    actorMoment (L.actors i) w n = phaseReturn F L w n i := by
  have hp := YM.EveryPhase.bHeat_pair (L.links i) (L.cores i) (tick n)
    ((L.actors i).operators.vector w)
  exact congrArg Complex.re hp.symm

theorem selected_pair (w : List (S.Union × YangMills.TestFunction)) (n : ℕ) :
    actorMoment F.action w n = phaseReturn F L w n F.α.atPoint := by
  calc
    actorMoment F.action w n = actorMoment (L.actors F.α.atPoint) w n :=
      congrArg (fun A => actorMoment A w n) L.baseR.symm
    _ = _ := actor_pair F L w n F.α.atPoint

/-- Raw public formula. The clock, fields and measure reduce by definition
except for the public-to-native word equality vector_eq. -/
theorem hierarchy_pair (w : List (S.Union × YangMills.TestFunction)) (n : ℕ) :
    (∫ k, Real.exp (-(n : ℝ) * YangMills.time k)
      ∂(hierarchy F Q).theory.energyMomentum.diagonal
        (((hierarchy F Q).theory.fields.vector w).1)) =
      phaseReturn F L w n F.α.atPoint := by
  refine Eq.trans ?_ (selected_pair F L w n)
  exact congrArg (fun x : F.action.operators.H =>
    ∫ k, YM.EveryPhase.boltz (tick n) k ∂F.action.momentum.diagonal x)
    (YangMills.vector_eq F.action w)

#print axioms actor_pair
#print axioms selected_pair
#print axioms hierarchy_pair
end YangMills.Pacland
