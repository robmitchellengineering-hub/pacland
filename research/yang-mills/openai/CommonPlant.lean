import MeanPhase
import PlantAlgebra
import PlantBarycenter

/-! From the signed three-return form on the actual unselected Wilson table
to the selected public actor. The only estimate assumed is on the initial
three readings for all finite, common positive-time preparations. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE YM.OPE.Orbits YM.Nonperturbative YM.Boundary YM.EveryPhase
open YM.OS YM.Word MeasureTheory Filter
open scoped Topology NNReal InnerProductSpace BigOperators ComplexConjugate

variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order} {S : Table C.book}
variable (F : Final C p S) (L : Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

def chamberReturn (V : Chamber S timeAxis) (x : V.H) (n : ℕ) : ℝ :=
  (inner ℂ x (V.flow.E (tick n) x)).re

def chamberDrop (V : Chamber S timeAxis) (x : V.H) (n : ℕ) : ℝ :=
  chamberReturn V x n - chamberReturn V x (n+1)

theorem chamber_shape (V : Chamber S timeAxis) (x : V.H) (q : ℝ) (n : ℕ) :
    0 ≤ chamberDrop V x n ∧
    q * (chamberDrop V x (n+1) - q * chamberDrop V x n) ≤
      chamberDrop V x (n+2) - q * chamberDrop V x (n+1) := by
  let ν := V.flow.ℚmeasure.diagonal x
  letI : IsFiniteMeasure ν := V.flow.ℚmeasure.finite x
  have forward : ∀ᵐ y ∂ν, 0 ≤ y timeAxis := V.flow.bright x
  let s := fun y : E4 => Real.exp (-(y timeAxis))
  have eq (k : ℕ) : (fun y => s y ^ k) = boltz (tick k) := by
    funext y
    change Real.exp (-(y timeAxis)) ^ k = Real.exp (- (k : ℝ) * y timeAxis)
    rw [← Real.exp_nat_mul, mul_neg, neg_mul]
  refine heat_shape ν s ?_ ?_ (chamberDrop V x) ?_ q n
  · filter_upwards [forward] with y hy
    exact ⟨(Real.exp_pos _).le, Real.exp_le_one_iff.mpr (neg_nonpos.mpr hy)⟩
  · intro k
    rw [eq k]
    exact boltz_int ν forward _
  · intro k
    unfold chamberDrop chamberReturn
    rw [boltzmann, boltzmann, eq k, eq (k+1)]
    rfl

theorem shift_return (V : Chamber S timeAxis) (x : V.H) (n j : ℕ) :
    chamberReturn V (V.flow.E (tick n / 2) x) j = chamberReturn V x (n+j) := by
  exact congrArg Complex.re (plant_shift V.flow.E V.flow.time V.flow.swing x
    (tick n / 2) (tick j) (tick (n+j)) (plant_time_add tick (fun _ => rfl) n j))

/-- The unselected chamber has dense finite preparations. Extend at lag zero
before shifting, so no uniform approximation of phase-dependent states is used. -/
theorem chamber_all_lags (V : Chamber S timeAxis) (q : ℝ)
    (initial : ∀ b : Voice C.book timeAxis,
      chamberDrop V (V.GNS.stems b) 1 ≤ q * chamberDrop V (V.GNS.stems b) 0)
    (x : V.H) (n : ℕ) : chamberDrop V x (n+1) ≤ q * chamberDrop V x n := by
  have extend (y : V.H) : chamberDrop V y 1 ≤ q * chamberDrop V y 0 := by
    refine V.GNS.whole.induction_on y ?_ initial
    apply isClosed_le
    · unfold chamberDrop chamberReturn
      fun_prop
    · unfold chamberDrop chamberReturn
      fun_prop
  have h := extend (V.flow.E (tick n / 2) x)
  unfold chamberDrop at h ⊢
  simp only [shift_return, Nat.add_zero] at h
  exact h

def prepared {m : ℕ} (V : Chamber S timeAxis)
    (u : Fin m → Future C.book timeAxis) (c : Fin m → ℂ) : V.H :=
  ∑ a, c a • V.GNS.plant (u a)

/-- The signed table expression, in the exact order of the reflected pairs. -/
def tableReturn {m : ℕ} (u : Fin m → Future C.book timeAxis)
    (c : Fin m → ℂ) (n : ℕ) : ℝ :=
  (∑ a, ∑ b, star (c a) * c b * S.expect (pairWord (u a) (u b) (tick n))).re

theorem table_eq {m : ℕ} (u : Fin m → Future C.book timeAxis)
    (c : Fin m → ℂ) (n : ℕ) :
    tableReturn (S := S) u c n = chamberReturn F.α.room (prepared F.α.room u c) n := by
  unfold tableReturn chamberReturn prepared
  rw [plant_expand (fun a => F.α.room.GNS.plant (u a)) c (F.α.room.flow.E (tick n))]
  apply congrArg Complex.re
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  rw [← F.α.room.atBirth, F.α.room.GNS.measure]
  rfl

theorem prepared_cont {m : ℕ} (u : Fin m → Future C.book timeAxis)
    (c : Fin m → ℂ) (n : ℕ) : Continuous (commonReturn F L u c (tick n)) := by
  have he : commonReturn F L u c (tick n) = fun i =>
      ∑ a, ∑ b, star (c a) * c b * plantPair F L (u a) (u b) (tick n) i :=
    funext (commonReturn_expand F L u c (tick n))
  rw [he]
  exact continuous_finset_sum _ fun a _ => continuous_finset_sum _ fun b _ =>
    continuous_const.mul (plantPair_cont F L (u a) (u b) (tick n))

theorem prepared_mean {m : ℕ} (u : Fin m → Future C.book timeAxis)
    (c : Fin m → ℂ) (n : ℕ) :
    (∫ i, chamberReturn (L.chambers i) (prepared (L.chambers i) u c) n ∂F.α.space.μ) =
      chamberReturn F.α.room (prepared F.α.room u c) n := by
  letI := F.phase.phase.decomposition.normalized
  have hi := (prepared_cont F L u c n).integrable_of_hasCompactSupport
    (μ := F.α.space.μ) (HasCompactSupport.of_compactSpace _)
  exact (integral_re hi).trans
    ((congrArg Complex.re (commonReturn_mean F L u c (tick n))).trans (table_eq F u c n))

include L in
theorem common_plant_target
    (reg : WilsonRegularity (wilsonFamily C)) {order : ℕ → ℕ}
    (inc : StrictMono order) (h : (hierarchy F Q).Properties order)
    (M : ℝ) (hM : 0 < M)
    (bound : ∀ (m : ℕ) (u : Fin m → Future C.book timeAxis) (c : Fin m → ℂ),
      tableReturn (S := S) u c 1 - tableReturn (S := S) u c 2 ≤
        Real.exp (-M)^2 * (tableReturn (S := S) u c 0 - tableReturn (S := S) u c 1)) :
    Target g := by
  let q := Real.exp (-M)^2
  have hq : 0 < q := by unfold q; positivity
  have initial (b : Voice C.book timeAxis) :
      chamberDrop F.α.room (F.α.room.GNS.stems b) 1 ≤
        q * chamberDrop F.α.room (F.α.room.GNS.stems b) 0 := by
    let e := (Fintype.equivFin ↥b.support).symm
    let u := fun a => (e a).val
    let c := fun a => b (u a)
    have hb : F.α.room.GNS.stems b = prepared F.α.room u c := by
      rw [Kernel.Gram.stems, Finsupp.linearCombination_apply]
      unfold Finsupp.sum prepared
      rw [← Finset.sum_attach]
      exact Fintype.sum_equiv e.symm _ _ (fun a => by simp [c,u])
    rw [hb]
    have hh := bound _ u c
    simp_rw [table_eq F] at hh
    exact hh
  letI := F.phase.phase.decomposition.normalized
  letI := F.phase.phase.decomposition.support
  refine ⟨wilsonFamily C, reg, order, inc, hierarchy F Q, h, M, hM, ?_⟩
  apply exclude (hierarchy F Q) h M
  intro w ε he
  refine drop_small (reading (hierarchy F Q) w) M hM ?_ ε he
  intro n
  rw [reading_on_selected F L Q h, reading_on_selected F L Q h]
  let i := F.α.atPoint
  let V := L.chambers i
  let x := (L.J i) ((L.actors i).operators.vector w)
  have dense : chamberDrop V x (n+1) ≤ q * chamberDrop V x n := by
    refine V.GNS.whole.induction_on x ?_ ?_
    · apply isClosed_le <;> unfold chamberDrop chamberReturn <;> fun_prop
    intro b
    let e := (Fintype.equivFin ↥b.support).symm
    let u := fun a => (e a).val
    let c := fun a => b (u a)
    have hb : V.GNS.stems b = prepared V u c := by
      rw [Kernel.Gram.stems, Finsupp.linearCombination_apply]
      unfold Finsupp.sum prepared
      rw [← Finset.sum_attach]
      exact Fintype.sum_equiv e.symm _ _ (fun a => by simp [c,u])
    rw [hb]
    let D := fun k j => chamberDrop (L.chambers j) (prepared (L.chambers j) u c) k
    have hc (k : ℕ) : Continuous (fun j => chamberReturn (L.chambers j)
        (prepared (L.chambers j) u c) k) := by
      exact Complex.continuous_re.comp (prepared_cont F L u c k)
    have hm (k : ℕ) : (∫ j, D k j ∂F.α.space.μ) =
        chamberDrop F.α.room (prepared F.α.room u c) k := by
      unfold D chamberDrop
      rw [integral_sub ((hc k).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        ((hc (k+1)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)),
        prepared_mean F L, prepared_mean F L]
    exact phase_drop_transfer F.α.space.μ D q hq (fun k => (hc k).sub (hc (k+1)))
      (fun k j => (chamber_shape _ _ q k).1)
      (fun k j => (chamber_shape _ _ q k).2)
      (fun k => by rw [hm, hm]; exact chamber_all_lags _ q initial _ k) n i
  unfold phaseDrop phaseReturn YM.EveryPhase.bHeat
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.adjoint_inner_right]
  exact dense

#print axioms shift_return
#print axioms table_eq
#print axioms prepared_cont
#print axioms prepared_mean
#print axioms chamber_shape
#print axioms chamber_all_lags
#print axioms common_plant_target
end YangMills.Pacland
