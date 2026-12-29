import A1Public
import PhaseSelector
import YM.EveryPhase.Decay

/-! Candidate specialization. The selector lives on the phase space.
The final estimate below is an INPUT about actual separated Wilson tests. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE YM.OPE.Orbits YM.Nonperturbative YM.Boundary YM.EveryPhase
open MeasureTheory Filter
open scoped NNReal InnerProductSpace Topology
variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

theorem phaseReturn_cont (w : List (S.Union × YangMills.TestFunction)) (n : ℕ) :
    Continuous (phaseReturn F L w n) := by
  cases n with
  | zero =>
    refine (Complex.continuous_re.comp (word_pair L w w)).congr ?_
    intro i
    rw [← actor_pair]
    let A := L.actors i
    let x := A.operators.vector w
    have hm : ((A.momentum.diagonal x).real Set.univ : ℂ) = inner ℂ x x := by
      rw [A.momentum.at_pair MeasurableSet.univ, A.momentum.all]
      rfl
    change (inner ℂ x x).re = ∫ k, boltz (tick 0) k ∂A.momentum.diagonal x
    rw [← hm]
    have ht : (tick 0 : ℝ) = 0 := by
      change (↑(0 : ℕ) : ℝ) = 0
      norm_num
    have hb : ∀ k : E4, boltz (tick 0) k = (1 : ℝ) := by
      intro k
      unfold boltz
      rw [ht]
      simp
    simp_rw [hb]
    simp [Measure.real, integral_const]
  | succ m =>
    have hp : 0 < tick (m+1) := by
      change (0 : ℝ) < ((m+1 : ℕ) : ℝ)
      positivity
    have hc := uniform_heat L [(1,w)] (tick (m+1)) hp
    refine (Complex.continuous_re.comp hc).congr ?_
    intro i
    have hw : stands (L.actors i).operators [(1,w)] = (L.actors i).operators.vector w := by
      rw [stands_cons, one_smul]
      simp only [stands, EveryPhase.operator, LinearMap.zero_apply, ZeroMemClass.coe_zero, add_zero]
    simp only [Function.comp_apply, hw, phaseReturn]

theorem phaseDrop_cont (w : List (S.Union × YangMills.TestFunction)) (n : ℕ) :
    Continuous (phaseDrop F L w n) :=
  (phaseReturn_cont F L w n).sub (phaseReturn_cont F L w (n+1))

theorem selected_limit {order : ℕ → ℕ} (h : (hierarchy F Q).Properties order)
    (w : Word (hierarchy F Q)) (n : ℕ) :
    Tendsto (selectMean F.α.space.μ F.α.atPoint (phaseDrop F L w n))
      atTop (𝓝 (reading (hierarchy F Q) w n)) := by
  haveI := F.phase.phase.decomposition.normalized
  haveI := F.phase.phase.decomposition.support
  rw [reading_on_selected F L Q h]
  exact selectMean_limit _ _ _ (phaseDrop_cont F L w n)

theorem identify_of_relative_error {order : ℕ → ℕ} (h : (hierarchy F Q).Properties order)
    (w : Word (hierarchy F Q)) (n : ℕ)
    (xs : ℕ → List (Term (wilsonFamily C))) (e : ℕ → ℝ) (he : Tendsto e atTop (𝓝 0))
    (approximation : ∀ᶠ j in atTop,
      let weight := fun i => tent F.α.atPoint j i ^ 2
      let mass := ∫ i, weight i ∂F.α.space.μ
      |averaged (hierarchy F Q) (xs j) * mass -
        (∫ i, weight i * phaseDrop F L w n i ∂F.α.space.μ)| ≤ e j * mass) :
    Tendsto (fun j => averaged (hierarchy F Q) (xs j))
      atTop (𝓝 (reading (hierarchy F Q) w n)) := by
  haveI := F.phase.phase.decomposition.normalized
  haveI := F.phase.phase.decomposition.support
  rw [reading_on_selected F L Q h]
  exact selectMean_transfer F.α.space.μ F.α.atPoint _ (phaseDrop_cont F L w n)
    (fun j => averaged (hierarchy F Q) (xs j)) e he approximation

#print axioms phaseReturn_cont
#print axioms selected_limit
#print axioms identify_of_relative_error
end YangMills.Pacland
