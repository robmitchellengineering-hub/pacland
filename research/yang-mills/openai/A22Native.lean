import A2Phase
import A22Packets
import YM.Ground.Moments

/-! Native draft for replay after A1 and A2Phase. One monomial is a finite
train of whole words, with one complex coefficient, possibly containing 1/D.
No assertion of smallness, and no new axiom for the packet approximation. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE YM.OPE.Orbits YM.Nonperturbative YM.Boundary
open MeasureTheory Filter
open scoped Topology InnerProductSpace
variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : YM.EveryPhase.Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

def nativeData : PhaseData (hierarchy F Q) := fun w n => phaseDrop F L w n

/-- A2.2 for a specified family of lists. -/
def A22For (xs : Samples (hierarchy F Q)) : Prop :=
  RelativeApprox (hierarchy F Q) (nativeData F L Q) xs

theorem native_identify {order : ℕ → ℕ} (h : (hierarchy F Q).Properties order)
    (xs : Samples (hierarchy F Q)) (hr : A22For F L Q xs)
    (w : Word (hierarchy F Q)) (n : ℕ) :
    Tendsto (fun j => averaged (hierarchy F Q) (xs w n j))
      atTop (𝓝 (reading (hierarchy F Q) w n)) := by
  obtain ⟨e, he, hrel⟩ := hr w n
  exact identify_of_relative_error F L Q h w n (xs w n) e he hrel

structure Train {G : YM.Gauge} (R : YM.Register G) where
  cars : List (YM.OS.Ground.Car R)
  apart : YM.OS.Ground.line cars
  coeff : ℂ

def trainValue (a : Train C.book) : ℝ :=
  (a.coeff * (∫ i, F.α.space.character i
    (YM.OS.Ground.starU F.α.unselected (a.cars.map Prod.fst)) ∂F.α.space.μ)).re

/-- Freeze the bump family before using the kernel or the lag. -/
def wordTerm (c : ℂ) (u : C.book.Word) (hu : YM.Word.distinct u) (k : ℕ) :
    Term (wilsonFamily C) :=
  ⟨u.length, YM.Word.tokens u, c • (separated_points (YM.Word.positions u) hu).choose k⟩

def trainOrigin (a : Train C.book) (t : Term (wilsonFamily C)) : Prop :=
  ∃ (m : ℕ) (hm : YM.Word.distinct (YM.OS.Ground.all a.cars m)) (k : ℕ),
    t = wordTerm (C := C) a.coeff (YM.OS.Ground.all a.cars m) hm k

theorem wordTerm_limit (c : ℂ) (u : C.book.Word) (hu : YM.Word.distinct u) :
    Tendsto (fun k => averaged (hierarchy F Q) [wordTerm (C := C) c u hu k])
      atTop (𝓝 ((c * S.expect u).re)) := by
  let T := hierarchy F Q
  let v := YM.Word.tokens u
  let K := T.correlation none (T.project ∘ v)
  have he : Set.EqOn K (fun x => S.read x v) (WilsonFamily.separated u.length) := by
    intro x hx
    exact S.at_project S F.room.kernel.laws.toSymmetric (fun _ => le_rfl) hx v
  have hc : ContinuousOn K (WilsonFamily.separated u.length) :=
    (S.smooth_read F.room.kernel.smooth v).continuousOn.congr he
  have hl := (separated_points (YM.Word.positions u) hu).choose_spec K hc c
  rw [show K (YM.Word.positions u) = S.expect u from he hu] at hl
  simpa only [averaged, wordTerm, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    add_zero, Function.comp_def, K, T, v] using (Complex.continuous_re.tendsto _).comp hl

theorem train_term (a : Train C.book) :
    ∀ ε : ℝ, 0 < ε → ∃ t, trainOrigin (C := C) a t ∧
      |averaged (hierarchy F Q) [t] - trainValue F a| < ε := by
  obtain ⟨hd, ht⟩ := YM.OS.Ground.arcs F.α.unselected F.phase.phase.still F.room.kernel a.cars a.apart
  refine term_of_limits (hierarchy F Q) (trainOrigin (C := C) a) (trainValue F a)
    (fun m => (a.coeff * S.expect (YM.OS.Ground.all a.cars m)).re) ?_ ?_
  · unfold trainValue
    rw [F.phase.phase.decomposition.ground]
    exact (Complex.continuous_re.tendsto _).comp (ht.const_mul a.coeff)
  · filter_upwards [hd] with m hm
    exact ⟨wordTerm (C := C) a.coeff (YM.OS.Ground.all a.cars m) hm,
      fun k => ⟨m, hm, k, rfl⟩, wordTerm_limit F Q a.coeff (YM.OS.Ground.all a.cars m) hm⟩

/-- A sufficient remaining input. Use the integral of the actual character
product in trainValue. The coefficients inside a already include 1/D_j. -/
def PacketBudget (packets : Word (hierarchy F Q) → ℕ → ℕ → List (Train C.book)) : Prop :=
  ∀ w n, ∀ᶠ j : ℕ in atTop,
    |((packets w n j).map (trainValue F)).sum * selectorMass (hierarchy F Q) j -
      numerator (hierarchy F Q) (nativeData F L Q) w n j| ≤
      (1 / ((j : ℝ)+1)) * selectorMass (hierarchy F Q) j

theorem native_samples (packets : Word (hierarchy F Q) → ℕ → ℕ → List (Train C.book))
    (hp : PacketBudget F L Q packets) :
    ∃ xs : Samples (hierarchy F Q),
      (∀ w n j, List.Forall₂ (trainOrigin (C := C)) (packets w n j) (xs w n j)) ∧
      A22For F L Q xs := by
  letI : IsProbabilityMeasure (hierarchy F Q).phaseMeasure := F.phase.phase.decomposition.normalized
  letI : (hierarchy F Q).phaseMeasure.IsOpenPosMeasure := F.phase.phase.decomposition.support
  exact samples_of_packets (hierarchy F Q) (trainValue F) (trainOrigin (C := C))
    (train_term F Q) (nativeData F L Q) packets hp

#print axioms native_identify
#print axioms wordTerm_limit
#print axioms train_term
#print axioms native_samples
end YangMills.Pacland
