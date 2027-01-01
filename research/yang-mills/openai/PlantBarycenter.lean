import A22Native
import YM.EveryPhase.Extension

/-! Common finite positive-time preparations, on the actual family
returned by Construction. No phase selector, no arbitrary fitted scalar. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open YM YM.Spec YM.OPE.Orbits YM.Nonperturbative YM.OS YM.Word
open MeasureTheory Filter
open scoped Topology NNReal InnerProductSpace BigOperators ComplexConjugate

variable {g : GaugeGroup} {C : Family g.core} {p : Extraction.Order}
variable {S : Table C.book} (F : Final C p S) (L : EveryPhase.Almanac F)
variable (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)

def pairWord {G : Gauge} {R : Register G} (u v : Future R timeAxis) (t : ℝ≥0) : R.Word :=
  reflect u.val timeAxis ++ (travel v t).val

theorem pairWord_distinct {G : Gauge} {R : Register G} (u v : Future R timeAxis) (t : ℝ≥0) :
    distinct (pairWord u v t) := twoSides u.property (travel v t).property

def plantPair (u v : Future C.book timeAxis) (t : ℝ≥0)
    (i : F.α.space.X) : ℂ :=
  inner ℂ ((L.chambers i).GNS.plant u)
    ((L.chambers i).flow.E t ((L.chambers i).GNS.plant v))

theorem plantPair_word (u v : Future C.book timeAxis) (t : ℝ≥0)
    (i : F.α.space.X) :
    plantPair F L u v t i = (F.α.ensemble i).expect (pairWord u v t) := by
  unfold plantPair
  rw [← (L.chambers i).atBirth, (L.chambers i).GNS.measure]
  rfl

theorem plantPair_cont (u v : Future C.book timeAxis) (t : ℝ≥0) :
    Continuous (plantPair F L u v t) := by
  let w := pairWord u v t
  have hw : distinct w := pairWord_distinct u v t
  have hword : plantPair F L u v t = fun i => (F.α.ensemble i).expect w :=
    funext fun i => plantPair_word F L u v t i
  rw [hword]
  have he : (fun i => (F.α.ensemble i).expect w) =
      fun i => F.α.space.character i (Ground.M F.α.unselected w hw) :=
    funext fun i => Cluster.track F.α.unselected w hw i (F.phase.phase.chosen i)
  change Continuous (fun i => (F.α.ensemble i).expect w)
  rw [he]
  exact F.phase.phase.decomposition.weak _

theorem plantPair_mean (u v : Future C.book timeAxis) (t : ℝ≥0) :
    (∫ i, plantPair F L u v t i ∂F.α.space.μ) = S.expect (pairWord u v t) := by
  simp_rw [plantPair_word F L u v t]
  exact F.α.space.barycenter _ F.phase.phase.decomposition F.phase.phase.chosen
    F.room.kernel.translations _ (pairWord_distinct u v t)

theorem plantPair_unselected (u v : Future C.book timeAxis) (t : ℝ≥0) :
    (∫ i, plantPair F L u v t i ∂F.α.space.μ) =
    inner ℂ (F.α.room.GNS.plant u) (F.α.room.flow.E t (F.α.room.GNS.plant v)) := by
  rw [plantPair_mean, ← F.α.room.atBirth, F.α.room.GNS.measure]
  rfl

/-- The same coefficients and words at every phase. -/
def commonReturn {m : ℕ} (u : Fin m → Future C.book timeAxis) (c : Fin m → ℂ)
    (t : ℝ≥0) (i : F.α.space.X) : ℂ :=
  inner ℂ (∑ a, c a • (L.chambers i).GNS.plant (u a))
    ((L.chambers i).flow.E t (∑ b, c b • (L.chambers i).GNS.plant (u b)))

theorem commonReturn_expand {m : ℕ} (u : Fin m → Future C.book timeAxis)
    (c : Fin m → ℂ) (t : ℝ≥0) (i : F.α.space.X) :
    commonReturn F L u c t i =
      ∑ a, ∑ b, star (c a) * c b * plantPair F L (u a) (u b) t i := by
  simp only [commonReturn, plantPair, map_sum, map_smul, inner_sum, sum_inner,
    inner_smul_left, inner_smul_right, Finset.mul_sum]
  rw [Finset.sum_comm]
  ring_nf
  simp [mul_comm]

theorem commonReturn_mean {m : ℕ} (u : Fin m → Future C.book timeAxis)
    (c : Fin m → ℂ) (t : ℝ≥0) :
    (∫ i, commonReturn F L u c t i ∂F.α.space.μ) =
      ∑ a, ∑ b, star (c a) * c b * S.expect (pairWord (u a) (u b) t) := by
  letI := F.phase.phase.decomposition.normalized
  let z := fun (a b : Fin m) (i : F.α.space.X) =>
    star (c a) * c b * plantPair F L (u a) (u b) t i
  have hz (a b : Fin m) : Integrable (z a b) F.α.space.μ :=
    (continuous_const.mul (plantPair_cont F L (u a) (u b) t)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  have hs (a : Fin m) : Integrable (fun i => ∑ b, z a b i) F.α.space.μ :=
    integrable_finset_sum _ (fun b _ => hz a b)
  simp_rw [commonReturn_expand]
  change (∫ i, ∑ a, ∑ b, z a b i ∂F.α.space.μ) = _
  rw [integral_finset_sum _ (fun a _ => hs a)]
  apply Finset.sum_congr rfl
  intro a _
  rw [integral_finset_sum _ (fun b _ => hz a b)]
  apply Finset.sum_congr rfl
  intro b _
  unfold z
  rw [integral_const_mul, plantPair_mean]

/-- Each coefficient of the common-return sum can be realized by the
existing separated smooth bump construction, with no train limit. -/
theorem plantPair_measurement (u v : Future C.book timeAxis) (t : ℝ≥0)
    (z : ℂ) :
    Tendsto (fun k => averaged (hierarchy F Q)
      [wordTerm (C := C) z (pairWord u v t) (pairWord_distinct u v t) k]) atTop
      (𝓝 ((z * (∫ i, plantPair F L u v t i ∂F.α.space.μ)).re)) := by
  rw [plantPair_mean]
  exact wordTerm_limit F Q z _ (pairWord_distinct u v t)

#print axioms plantPair_mean
#print axioms plantPair_unselected
#print axioms commonReturn_mean
#print axioms plantPair_measurement
end YangMills.Pacland
