import PacketCompiler
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Finsupp.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FunProp

/-! Three interface proofs for the native hierarchy. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packet
open MeasureTheory Topology Filter
open scoped InnerProductSpace

section Algebra
variable {A : Type} [TopologicalSpace A] [Semiring A] [StarRing A] [Algebra ℂ A]
    [StarModule ℂ A] [IsSemitopologicalSemiring A] [ContinuousStar A]

/-- Evaluation at the generating slots separates continuous characters of the
closed generated star algebra. No extension of a character to the ambient ring. -/
theorem sep_slots (s : Set A)
    (x y : (StarAlgebra.adjoin ℂ s).topologicalClosure →⋆ₐ[ℂ] ℂ)
    (cx : Continuous x) (cy : Continuous y)
    (h : ∀ a (ha : a ∈ s), x ⟨a,StarSubalgebra.le_topologicalClosure _
        (StarAlgebra.subset_adjoin ℂ s ha)⟩ =
      y ⟨a,StarSubalgebra.le_topologicalClosure _ (StarAlgebra.subset_adjoin ℂ s ha)⟩) :
    x = y := by
  let R := StarAlgebra.adjoin ℂ s
  let inc : R →⋆ₐ[ℂ] R.topologicalClosure :=
    StarSubalgebra.inclusion (StarSubalgebra.le_topologicalClosure R)
  have hi : DenseRange inc := by
    intro a
    rw [closure_subtype]
    apply closure_mono (s := (R : Set A)) _ a.property
    intro b hb
    exact ⟨inc ⟨b,hb⟩,⟨⟨b,hb⟩,rfl⟩,rfl⟩
  apply DFunLike.coe_injective
  apply hi.equalizer cx cy
  funext a
  change (x.comp inc) a = (y.comp inc) a
  have gen (z : A) (hz : z ∈ R) :
      (x.comp inc) ⟨z,hz⟩ = (y.comp inc) ⟨z,hz⟩ := by
    induction hz using StarAlgebra.adjoin_induction with
    | mem z hz => exact h z hz
    | algebraMap r =>
      change (x.comp inc) (algebraMap ℂ R r) = (y.comp inc) (algebraMap ℂ R r)
      rw [AlgHomClass.commutes,AlgHomClass.commutes]
    | add a b ha hb ia ib =>
      change (x.comp inc) (⟨a,ha⟩ + ⟨b,hb⟩ : R) = (y.comp inc) (⟨a,ha⟩ + ⟨b,hb⟩ : R)
      rw [map_add,map_add,ia,ib]
    | mul a b ha hb ia ib =>
      change (x.comp inc) (⟨a,ha⟩ * ⟨b,hb⟩ : R) = (y.comp inc) (⟨a,ha⟩ * ⟨b,hb⟩ : R)
      rw [map_mul,map_mul,ia,ib]
    | star a ha ia =>
      change (x.comp inc) (star (⟨a,ha⟩ : R)) = (y.comp inc) (star (⟨a,ha⟩ : R))
      rw [map_star,map_star,ia]
  exact gen a a.property

/-- Separate points through an arbitrary indexing of the generators. Keep
the dependent elimination and the character algebra abstract here. -/
theorem sep_indexed {I W : Type} (s : Set A)
    (letter : W → (StarAlgebra.adjoin ℂ s).topologicalClosure)
    (cover : ∀ a ∈ s, ∃ w, (letter w).val = a)
    (χ : I → (StarAlgebra.adjoin ℂ s).topologicalClosure →⋆ₐ[ℂ] ℂ)
    (inj : Function.Injective χ) (cont : ∀ i, Continuous (χ i))
    (i j : I) (hne : i ≠ j) :
    ∃ w, χ i (letter w) ≠ χ j (letter w) := by
  classical
  refine Classical.byContradiction fun h => hne (inj (sep_slots s
    (χ i) (χ j) (cont i) (cont j) ?_))
  intro a ha
  obtain ⟨w, hw⟩ := cover a ha
  have eq : letter w = ⟨a,StarSubalgebra.le_topologicalClosure _
      (StarAlgebra.subset_adjoin ℂ s ha)⟩ := Subtype.ext hw
  exact eq ▸ (show χ i (letter w) = χ j (letter w) from
    Classical.byContradiction fun ne => h ⟨w,ne⟩)

#print axioms sep_indexed
end Algebra

section Cars
variable {W : Type}
abbrev Path := ℕ → EuclideanSpace ℝ (Fin 4)
def road (r : ℕ) : Path :=
  fun m => ((r:ℝ) * m) • EuclideanSpace.single (Fin.last 3) 1
def ride (r : ℕ) : List W → List (W × Path)
  | [] => []
  | a :: l => (a,road r) :: ride (r+1) l
theorem ride_fst (r : ℕ) (l : List W) : (ride r l).map Prod.fst = l := by
  induction l generalizing r <;> simp [ride, *]
theorem ride_line (r : ℕ) (l : List W) :
    (ride r l).Pairwise (fun a b => Tendsto
      (fun m => (b.2 m - a.2 m) (Fin.last 3)) atTop atTop) := by
  have h (k : ℕ) (q : List W) : ∀ a ∈ ride k q, ∃ j, k ≤ j ∧ a.2 = road j := by
    induction q generalizing k with
    | nil => simp [ride]
    | cons a l ih =>
      intro z hz
      rcases List.mem_cons.mp hz with rfl|hz
      · exact ⟨k,le_rfl,rfl⟩
      obtain ⟨j,hle,hj⟩ := ih (k+1) z hz
      exact ⟨j,Nat.le_trans (Nat.le_succ _) hle,hj⟩
  induction l generalizing r with
  | nil => simp [ride]
  | cons a l ih =>
    refine List.pairwise_cons.mpr ⟨?_,ih (r+1)⟩
    intro z hz
    obtain ⟨j,hj,eq⟩ := h (r+1) l z hz
    have hp : (0:ℝ) < j - (r:ℝ) := sub_pos.mpr (by exact_mod_cast (show r < j from hj))
    have ht := tendsto_natCast_atTop_atTop.const_mul_atTop hp
    apply ht.congr'
    filter_upwards with m
    simp [eq,road,sub_mul]
end Cars

#print axioms sep_slots
#print axioms ride_line

section Prep
variable {U W X K : Type} [MetricSpace X] [CompactSpace X]
  [NormedAddCommGroup K] [InnerProductSpace ℂ K]
  (χ : W → C(X,ℂ)) (pair : U → U → ℕ → W) (n : ℕ)

/-- For a single phase, approximate the same vector at both lags. -/
theorem hit_dense (x : X) (plant : U → K)
    (dense : DenseRange (Finsupp.linearCombination ℂ plant))
    (E : ℕ → K →L[ℂ] K)
    (hpair : ∀ u v j, χ (pair u v j) x = inner ℂ (plant u) (E j (plant v)))
    (y : K) (ε : ℝ) (he : 0 < ε) :
    ∃ b, |(ev χ (diff pair n b) x).re -
      ((inner ℂ y (E n y)).re - (inner ℂ y (E (n+1) y)).re)| < ε := by
  classical
  let D := fun z : K => (inner ℂ z (E n z)).re - (inner ℂ z (E (n+1) z)).re
  have hc : Continuous D := by
    unfold D
    exact (Complex.continuous_re.comp (continuous_id.inner (𝕜 := ℂ) (E n).continuous)).sub
      (Complex.continuous_re.comp (continuous_id.inner (𝕜 := ℂ) (E (n+1)).continuous))
  obtain ⟨a,ha⟩ := dense.exists_mem_open (s := {z | |D z - D y| < ε})
    (isOpen_lt (hc.sub continuous_const).abs continuous_const) ⟨y,by simp [he]⟩
  let e := (Fintype.equivFin ↥a.support).symm
  let b : Prep U := ⟨_,fun i => (e i).val,fun i => a (e i).val⟩
  have hb : Finsupp.linearCombination ℂ plant a = ∑ i, b.c i • plant (b.u i) := by
    rw [Finsupp.linearCombination_apply]
    unfold Finsupp.sum
    rw [← Finset.sum_attach]
    exact Fintype.sum_equiv e.symm _ _ (fun i => by simp [b])
  have eq (j : ℕ) :
      (∑ i, ∑ k, star (b.c i) * b.c k * χ (pair (b.u i) (b.u k) j) x) =
      inner ℂ (Finsupp.linearCombination ℂ plant a) (E j (Finsupp.linearCombination ℂ plant a)) := by
    rw [hb]
    rw [sum_inner]
    simp only [hpair,map_sum,map_smul,inner_sum,inner_smul_left,inner_smul_right]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun k _ => ?_
    rw [mul_comm _ (b.c k),mul_assoc]
    rfl
  refine ⟨b,?_⟩
  rw [ev_diff,eq,eq,Complex.sub_re]
  exact ha

#print axioms hit_dense
end Prep
end YangMills.Pacland.Packet
