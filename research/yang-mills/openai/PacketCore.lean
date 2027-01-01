import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.Topology.PartitionOfUnity
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Tactic.Linarith

/-! Uniform approximation by positive polynomial weights on finite preparations.
The target is used to choose an open cover. No value of the target is a coefficient. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packet
open MeasureTheory Topology
variable {X W B : Type} [MetricSpace X] [CompactSpace X]

def mono (χ : W → C(X,ℂ)) (l : List W) : C(X,ℂ) := (l.map χ).prod
def val (χ : W → C(X,ℂ)) (a : ℂ × List W) : C(X,ℂ) := a.1 • mono χ a.2
abbrev Poly (W : Type) := List (ℂ × List W)
def ev (χ : W → C(X,ℂ)) (p : Poly W) : C(X,ℂ) := (p.map (val χ)).sum

theorem expand (χ : W → C(X,ℂ)) (adj : ∀ w, ∃ v, χ v = star (χ w))
    {f : C(X,ℂ)} (hf : f ∈ StarAlgebra.adjoin ℂ (Set.range χ)) :
    ∃ p, ev χ p = f := by
  classical
  induction hf using StarAlgebra.adjoin_induction with
  | mem x hx =>
    obtain ⟨w,rfl⟩ := hx
    exact ⟨[(1,[w])], by simp [ev,val,mono]⟩
  | algebraMap r =>
    refine ⟨[(r,[])], ?_⟩
    simp [ev,val,mono,Algebra.smul_def]
  | add _ _ _ _ hf hg =>
    obtain ⟨p,rfl⟩ := hf
    obtain ⟨q,rfl⟩ := hg
    exact ⟨p ++ q, by simp [ev]⟩
  | mul _ _ hx hy hf hg =>
    clear hx hy
    obtain ⟨p,rfl⟩ := hf
    obtain ⟨q,rfl⟩ := hg
    induction p with
    | nil => exact ⟨[], by simp [ev]⟩
    | cons a p ih =>
      obtain ⟨t,ht⟩ := ih
      let m := fun b : ℂ × List W => (a.1*b.1, a.2 ++ b.2)
      have h : val χ ∘ m = fun b => val χ a * val χ b := by
        funext b
        simp [m,val,mono,smul_smul,mul_comm a.1 b.1]
      refine ⟨q.map m ++ t, ?_⟩
      change (List.map _ _).sum = _
      rw [List.map_append, List.sum_append, List.map_map,h,List.sum_map_mul_left]
      change val χ a * ev χ q + ev χ t = _
      rw [ht]; simp [ev,add_mul]
  | star _ hx hf =>
    clear hx
    obtain ⟨p,rfl⟩ := hf
    choose v hv using adj
    have hs (l : List W) : mono χ (l.map v) = star (mono χ l) := by
      induction l with
      | nil => simp [mono]
      | cons a l ih =>
        simp only [mono,List.map_cons,List.prod_cons,star_mul] at *
        rw [hv,ih,mul_comm]
    induction p with
    | nil => exact ⟨[], by simp [ev]⟩
    | cons a l ih =>
      obtain ⟨p,hp⟩ := ih
      refine ⟨(star a.1,a.2.map v)::p, ?_⟩
      change val χ _ + ev χ p = star (val χ a + ev χ l)
      rw [hp,star_add]
      simp [val,hs,star_smul]

theorem poly_dense (χ : W → C(X,ℂ)) (adj : ∀ w, ∃ v, χ v = star (χ w))
    (sep : ∀ x y : X, x ≠ y → ∃ w, χ w x ≠ χ w y) : DenseRange (ev χ) := by
  let A := StarAlgebra.adjoin ℂ (Set.range χ)
  have hs : A.SeparatesPoints := by
    intro x y h
    obtain ⟨w,hw⟩ := sep x y h
    exact ⟨χ w, ⟨χ w, StarAlgebra.subset_adjoin ℂ _ ⟨w,rfl⟩,rfl⟩,hw⟩
  intro f
  apply closure_mono (s := (A : Set C(X,ℂ))) (fun _ h => expand χ adj h)
  change f ∈ A.topologicalClosure
  rw [ContinuousMap.starSubalgebra_topologicalClosure_eq_top_of_separatesPoints A hs]
  trivial

def patch {ι : Type} [Fintype ι] (H : ι → C(X,ℂ)) (p : ι → C(X,ℂ)) : C(X,ℂ) :=
  ∑ i, star (p i) * p i * H i

theorem patch_near (χ : W → C(X,ℂ)) (adj : ∀ w, ∃ v, χ v = star (χ w))
    (sep : ∀ x y : X, x ≠ y → ∃ w, χ w x ≠ χ w y)
    {ι : Type} [Fintype ι] (H : ι → C(X,ℂ)) (r : ι → C(X,ℂ)) {ε : ℝ} (he : 0 < ε) :
    ∃ p : ι → Poly W, ‖patch H (fun i => ev χ (p i)) - patch H r‖ < ε := by
  have hd : DenseRange (fun p : ι → Poly W => fun i => ev χ (p i)) :=
    DenseRange.piMap (f := fun _ : ι => ev χ) (fun _ => poly_dense χ adj sep)
  have hc : Continuous (patch H) := by
    unfold patch
    exact continuous_finset_sum _ fun i _ =>
      (((continuous_apply i).star.mul (continuous_apply i)).mul continuous_const)
  exact hd.exists_mem_open (s := {p | ‖patch H p - patch H r‖ < ε})
    (isOpen_lt (hc.sub continuous_const).norm continuous_const) ⟨r,by simp [he]⟩

#print axioms poly_dense
#print axioms patch_near

theorem local_mix (H : B → C(X,ℂ)) (d : X → ℝ) (hd : Continuous d)
    {δ : ℝ} (hit : ∀ x, ∃ b, |(H b x).re - d x| < δ) :
    ∃ (s : Finset B) (r : s → C(X,ℝ)), (∀ i x, 0 ≤ r i x) ∧
      ∀ x, |(∑ i, r i x * (H i.val x).re) - d x| ≤ δ := by
  classical
  let U := fun b => {x | |(H b x).re - d x| < δ}
  have ho (b) : IsOpen (U b) :=
    isOpen_lt (((Complex.continuous_re.comp (H b).continuous).sub hd).abs) continuous_const
  obtain ⟨s,hs⟩ := isCompact_univ.elim_finite_subcover U ho
    (fun x _ => Set.mem_iUnion.mpr (hit x))
  have cover : Set.univ ⊆ ⋃ i : s, U i.val := by
    intro x hx
    obtain ⟨i,hi,h⟩ := Set.mem_iUnion₂.mp (hs hx)
    exact Set.mem_iUnion.mpr ⟨⟨i,hi⟩,h⟩
  obtain ⟨r,hr⟩ := PartitionOfUnity.exists_isSubordinate isClosed_univ
    (fun i : s => U i.val) (fun i => ho _) cover
  refine ⟨s,fun i => r i,r.nonneg,?_⟩
  intro x
  have one : ∑ i, r i x = 1 := by
    simpa only [finsum_eq_sum_of_fintype] using r.sum_eq_one (Set.mem_univ x)
  have eq : (∑ i, r i x * (H i.val x).re) - d x =
      ∑ i, r i x * ((H i.val x).re - d x) := by
    simp only [mul_sub,Finset.sum_sub_distrib,← Finset.sum_mul,one,one_mul]
  rw [eq]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  calc
    _ ≤ ∑ i, r i x * δ := by
      apply Finset.sum_le_sum
      intro i _
      rw [abs_mul,abs_of_nonneg (r.nonneg i x)]
      by_cases hz : r i x = 0
      · simp [hz]
      have hx : |(H i.val x).re - d x| < δ :=
        hr i (subset_tsupport _ (Function.mem_support.mpr hz))
      exact mul_le_mul_of_nonneg_left hx.le (r.nonneg i x)
    _ = δ := by rw [← Finset.sum_mul,one,one_mul]

variable [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ]

theorem weighted_budget (χ : W → C(X,ℂ)) (adj : ∀ w, ∃ v, χ v = star (χ w))
    (sep : ∀ x y : X, x ≠ y → ∃ w, χ w x ≠ χ w y)
    (H : B → C(X,ℂ)) (d : X → ℝ) (hd : Continuous d)
    (w : X → ℝ) (hw : Continuous w) (pos : ∀ x, 0 ≤ w x)
    (mass : 0 < ∫ x, w x ∂μ) (ε : ℝ) (he : 0 < ε)
    (hit : ∀ x, ∃ b, |(H b x).re - d x| < ε/2) :
    ∃ (s : Finset B) (p : s → Poly W),
      let P := patch (fun i : s => H i.val) (fun i => ev χ (p i))
      |(∫ x, (P x).re ∂μ) - (∫ x, w x * d x ∂μ)| ≤ ε * ∫ x, w x ∂μ := by
  classical
  obtain ⟨s,r,hr,hclose⟩ := local_mix H d hd hit
  let f := fun i : s => H i.val
  let u : s → C(X,ℂ) := fun i =>
    ⟨fun x => ↑(Real.sqrt (w x * r i x)), Complex.continuous_ofReal.comp (hw.mul (r i).continuous).sqrt⟩
  have hu (x) : (patch f u x).re = w x * ∑ i, r i x * (H i.val x).re := by
    rw [patch,ContinuousMap.sum_apply,Complex.re_sum,Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    change (star ((Real.sqrt (w x * r i x) : ℝ) : ℂ) *
      ↑(Real.sqrt (w x * r i x)) * H i.val x).re = _
    rw [Complex.star_def,Complex.conj_ofReal,← Complex.ofReal_mul,Real.mul_self_sqrt
      (mul_nonneg (pos x) (hr i x))]
    simp [Complex.mul_re,mul_assoc]
  let η := ε/2 * ∫ x, w x ∂μ
  obtain ⟨p,hp⟩ := patch_near χ adj sep f u (show 0 < η from mul_pos (half_pos he) mass)
  let P := patch f (fun i => ev χ (p i))
  refine ⟨s,p,?_⟩
  change |(∫ x, (P x).re ∂μ) - _| ≤ _
  have hi (g : X → ℝ) (hg : Continuous g) : Integrable g μ :=
    hg.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hwi := hi w hw
  rw [← integral_sub (hi (fun x => (P x).re) (Complex.continuous_re.comp P.continuous)) (hi (fun x => w x * d x) (hw.mul hd)), ← Real.norm_eq_abs]
  refine (norm_integral_le_of_norm_le (g := fun x => η + w x * (ε/2)) ((integrable_const η).add (hwi.mul_const (ε/2))) ?_).trans ?_
  swap
  · rw [integral_add (integrable_const η) (hwi.mul_const (ε/2)),integral_const,
      integral_mul_const]
    simp [η]
    <;> linarith
  · filter_upwards with x
    rw [Real.norm_eq_abs]
    apply (abs_sub_le _ (patch f u x).re _).trans
    apply add_le_add
    · exact (Complex.abs_re_le_norm (P x - patch f u x)).trans
        (((P - patch f u).norm_coe_le_norm x).trans hp.le)
    · rw [hu,← mul_sub,abs_mul,abs_of_nonneg (pos x)]
      exact mul_le_mul_of_nonneg_left (hclose x) (pos x)

#print axioms weighted_budget
end YangMills.Pacland.Packet
