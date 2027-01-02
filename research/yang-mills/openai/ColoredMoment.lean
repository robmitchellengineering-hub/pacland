import WilsonFold

noncomputable section
namespace YangMills.Pacland.WilsonAnimals.SiteMoment
open MeasureTheory Real
set_option autoImplicit false

-- A numerical Gram certificate permits enlarging both diagonal entries.
theorem two_atom {u v w : ℝ} (hu : 0 < u) (h : v^2 ≤ u*w) : Gram u v w := by
  let : MeasurableSpace Bool := ⊤
  let : MeasurableSingletonClass Bool := ⟨by intro; trivial⟩
  let f : Bool → ℝ := fun x => if x then √u else 0
  let g : Bool → ℝ := fun x => if x then v / √u else √(w - v^2/u)
  have hr := Real.sqrt_pos.mpr hu
  have hd : 0 ≤ w - v^2/u := sub_nonneg.mpr ((div_le_iff₀ hu).mpr (by linarith))
  refine ⟨Bool,_,Measure.count,f,g,Integrable.of_finite,Integrable.of_finite,
    Integrable.of_finite,?_,?_,?_⟩
  all_goals simp only [integral_count, Fintype.sum_bool, f, g, ite_true,
    Bool.false_eq_true, ite_false, zero_mul, add_zero]
  · rw [← sq, Real.sq_sqrt hu.le]
  · field_simp
  · rw [← sq, ← sq, div_pow, Real.sq_sqrt hu.le, Real.sq_sqrt hd]; ring

variable {L n : ℕ} [NeZero L]
local notation "P" => Pat (Face L)

theorem copy_mono {d s : P} (hd : d ⊆ s) (j : Fin 4) (p : ZMod L) (b : Bool) :
    copied j p d b ⊆ copied j p s b := by
  intro f hf
  exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, hd (Finset.mem_filter.mp hf).2⟩

-- s is the occupied support, d the deleted part, s \\ d the tilt.
theorem colored_spread (hL : L = 4*n) (Z : P → P → ℝ) {r a : ℝ}
    (hr : 0 < r) (ha : 0 ≤ a) (pos : ∀ s d, d ⊆ s → 0 < Z s d)
    (empty : Z ∅ ∅ = 1)
    (cuts : ∀ j p s d, d ⊆ s →
      Gram (Z (copied j p s true) (copied j p d true)) (Z s d)
        (Z (copied j p s false) (copied j p d false)))
    (full : ∀ s d, d ⊆ s → log (r^d.card * Z s d) ≤ a*(n:ℝ)^4)
    (s d : P) (hd : d ⊆ s) : r^d.card * Z s d ≤ (exp a)^s.card := by
  classical
  let Y (s d : P) := r^d.card * Z s d
  have pick (t : P) : ∃ e : P, e ⊆ t ∧ ∀ b : P, b ⊆ t → Y t b ≤ Y t e := by
    obtain ⟨e,he,hm⟩ := Finset.exists_max_image t.powerset (Y t)
      ⟨∅,Finset.mem_powerset.mpr (Finset.empty_subset _)⟩
    exact ⟨e,Finset.mem_powerset.mp he,fun b hb => hm b (Finset.mem_powerset.mpr hb)⟩
  choose E sub mx using pick
  let W (t : P) := Y t (E t)
  have yp (t e : P) (he : e ⊆ t) : 0 < Y t e := mul_pos (pow_pos hr _) (pos t e he)
  have wp (t : P) : 0 < W t := yp t _ (sub t)
  have we : W ∅ = 1 := by
    have he := Finset.subset_empty.mp (sub ∅)
    simp [W,Y,he,empty]
  have wg : FoldGram W := by
    intro j p t
    let e := E t
    have hs := copy_mono (sub t) j p
    have h := gram_sq (cuts j p t e (sub t)) (pos _ _ (hs true))
    apply two_atom (wp _)
    refine le_trans ?_ (mul_le_mul (mx _ _ (hs true)) (mx _ _ (hs false))
      (yp _ _ (hs false)).le (wp _).le)
    unfold W Y
    rw [mul_pow, mul_mul_mul_comm (r ^ _) _ (r ^ _) _, ← pow_add, sum_sizes,
      mul_comm 2, pow_mul]
    exact mul_le_mul_of_nonneg_left h (sq_nonneg _)
  exact (mx s d hd).trans (spread W (boxes_of_site (le_of_eq hL.symm)
    (site_from_fold hL wg)) wp we ha (fun t => full t _ (sub t)) s)

#print axioms two_atom
#print axioms copy_mono
#print axioms colored_spread
end YangMills.Pacland.WilsonAnimals.SiteMoment
