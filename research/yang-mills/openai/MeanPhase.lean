import ConstructedReadings
import OrderedDefect
import A2Phase
import PhaseConvex
import HeatShape

/- The only decay input below is on the unweighted phase mean, at all lags.
   Phase positivity and the second difference are proved from the actor. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE YM.OPE.Orbits YM.Nonperturbative YM.Boundary YM.EveryPhase
open MeasureTheory Filter
open scoped NNReal InnerProductSpace Topology
variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

theorem actor_drop_shape (w : List (S.Union × YangMills.TestFunction))
    (q : ℝ) (n : ℕ) (i : F.α.space.X) :
    0 ≤ phaseDrop F L w n i ∧
    q * (phaseDrop F L w (n+1) i - q * phaseDrop F L w n i) ≤
      phaseDrop F L w (n+2) i - q * phaseDrop F L w (n+1) i := by
  let x := (L.actors i).operators.vector w
  let ν := (L.actors i).momentum.diagonal x
  letI : IsFiniteMeasure ν := (L.actors i).momentum.finite x
  have forward : ∀ᵐ y ∂ν, 0 ≤ y timeAxis :=
    (cave (L.cores i) x).mono fun y hy => ((Mink.cone_self _).mp hy).1
  let s := fun y : E4 => Real.exp (-(y timeAxis))
  have eq (k : ℕ) : (fun y => s y ^ k) = boltz (tick k) := by
    funext y
    change Real.exp (-(y timeAxis)) ^ k = Real.exp (- (k : ℝ) * y timeAxis)
    rw [← Real.exp_nat_mul, mul_neg, neg_mul]
  refine heat_shape ν s ?_ ?_ (fun k => phaseDrop F L w k i) ?_ q n
  · filter_upwards [forward] with y hy
    exact ⟨(Real.exp_pos _).le, Real.exp_le_one_iff.mpr (neg_nonpos.mpr hy)⟩
  · intro k
    rw [eq k]
    exact boltz_int ν forward _
  · intro k
    unfold phaseDrop
    rw [← actor_pair F L w k i, ← actor_pair F L w (k+1) i, eq k, eq (k+1)]
    rfl

theorem mean_phase_target
    (reg : WilsonRegularity (wilsonFamily C)) {order : ℕ → ℕ}
    (inc : StrictMono order) (h : (hierarchy F Q).Properties order)
    (M : ℝ) (hM : 0 < M)
    (avg : ∀ (w : Word (hierarchy F Q)) (n : ℕ),
      (∫ i, phaseDrop F L w (n+1) i ∂F.α.space.μ) ≤
        Real.exp (-M)^2 * ∫ i, phaseDrop F L w n i ∂F.α.space.μ) :
    Target g := by
  haveI := F.phase.phase.decomposition.normalized
  haveI := F.phase.phase.decomposition.support
  refine ⟨wilsonFamily C, reg, order, inc, hierarchy F Q, h, M, hM, ?_⟩
  apply exclude (hierarchy F Q) h M
  intro w ε he
  refine drop_small (reading (hierarchy F Q) w) M hM ?_ ε he
  intro n
  rw [reading_on_selected F L Q h, reading_on_selected F L Q h]
  exact phase_drop_transfer F.α.space.μ (phaseDrop F L w) (Real.exp (-M)^2)
    (by positivity) (phaseDrop_cont F L w)
    (fun j i => (actor_drop_shape F L w (Real.exp (-M)^2) j i).1)
    (fun j i => (actor_drop_shape F L w (Real.exp (-M)^2) j i).2)
    (avg w) n F.α.atPoint

#print axioms actor_drop_shape
#print axioms mean_phase_target
end YangMills.Pacland
