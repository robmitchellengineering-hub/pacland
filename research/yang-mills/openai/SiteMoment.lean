import WilsonAnimals

/-! Site reflection dissemination for the actual WilsonAnimals.Moment interface.
The inputs are a full tilt, cut factorizations, and embedded finite boxes.
No Schatten classes, single-face moment bound or independence assumption. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.WilsonAnimals.SiteMoment
open MeasureTheory Real
variable {V : Type} [Fintype V] [DecidableEq V]
abbrev Pat (V : Type) := Finset V

/-- A common boundary with the two open halves already integrated.
The shared boundary density can go into the measure or its square root
can be included in both factors. -/
def Gram (u v w : ℝ) : Prop :=
  ∃ (B : Type) (_inst : MeasurableSpace B) (ν : Measure B) (f g : B → ℝ),
    Integrable (fun x => f x * f x) ν ∧ Integrable (fun x => f x * g x) ν ∧
    Integrable (fun x => g x * g x) ν ∧
    u = (∫ x, f x * f x ∂ν) ∧ v = (∫ x, f x * g x ∂ν) ∧ w = (∫ x, g x * g x ∂ν)

theorem gram_sq {u v w : ℝ} (h : Gram u v w) (hu : 0 < u) : v^2 ≤ u*w := by
  obtain ⟨B,inst,ν,f,g,hf,hfg,hg,rfl,rfl,rfl⟩ := h
  let a := ∫ x, f x * f x ∂ν
  let b := ∫ x, f x * g x ∂ν
  let c := ∫ x, g x * g x ∂ν
  have e : 0 ≤ ∫ x, b^2 * (f x*f x) - (2*a*b) * (f x*g x) + a^2 * (g x*g x) ∂ν := by
    apply integral_nonneg
    intro x
    dsimp
    nlinarith [sq_nonneg (b*f x - a*g x)]
  erw [integral_add ((hf.const_mul (b^2)).sub (hfg.const_mul (2*a*b))) (hg.const_mul (a^2)),
    integral_sub (hf.const_mul _) (hfg.const_mul _), integral_const_mul,
    integral_const_mul, integral_const_mul] at e
  change 0 ≤ b^2*a - 2*a*b*b + a^2*c at e
  change b^2 ≤ a*c
  apply le_of_mul_le_mul_left _ (show 0 < a from hu)
  linarith

variable (Z : Pat V → ℝ)
def score (a : ℝ) (s : Pat V) : ℝ := log (Z s) - a * s.card

/-- s is reflected to t and u by copying its two respective sides. -/
def Copy (s t : Pat V) : Prop :=
  ∃ u : Pat V, t.card + u.card = 2*s.card ∧ Gram (Z t) (Z s) (Z u)

omit [Fintype V] [DecidableEq V] in
theorem maximize_copy (pos : ∀ s, 0 < Z s) {s t : Pat V} (h : Copy Z s t)
    {a : ℝ} (mx : ∀ u, score Z a u ≤ score Z a s) :
    ∀ u, score Z a u ≤ score Z a t := by
  obtain ⟨r,hr,hg⟩ := h
  have he := Real.log_le_log (pow_pos (pos s) 2) (gram_sq hg (pos t))
  rw [Real.log_pow, Real.log_mul (pos t).ne' (pos r).ne'] at he
  norm_num at he
  have hc : (t.card:ℝ) + r.card = 2*s.card := by exact_mod_cast hr
  intro u
  have h1 := mx u
  have h2 := mx r
  unfold score at *
  linarith [congrArg (fun x : ℝ => a*x) hc]

/-- Local geometry only. In each coordinate, one reflection fills layer k+1
from k while retaining layers 0 through k. No cardinal estimate is assumed. -/
structure Box (n : ℕ) (r : V) where
  point : (Fin 4 → Fin n) ↪ V
  base : ∀ i, (∀ j, (i j).val = 0) → point i = r
  grow : ∀ (s : Pat V) (j : Fin 4) (k : ℕ), k+1 < n →
    ∃ t, Copy Z s t ∧ ∀ i : Fin 4 → Fin n, (i j).val ≤ k+1 →
      ∃ l : Fin 4 → Fin n, (l j).val ≤ k ∧
        (∀ d, d ≠ j → l d = i d) ∧ (point l ∈ s → point i ∈ t)

omit [Fintype V] [DecidableEq V] in
theorem fill {n : ℕ} {r : V} (b : Box Z n r) (pos : ∀ s, 0 < Z s)
    (a : ℝ) (s : Pat V) (mem : r ∈ s) (mx : ∀ u, score Z a u ≤ score Z a s)
    (A : Finset (Fin 4)) :
    ∃ t, (∀ u, score Z a u ≤ score Z a t) ∧
      ∀ i : Fin 4 → Fin n, (∀ d, d ∉ A → (i d).val = 0) → b.point i ∈ t := by
  induction A using Finset.induction_on with
  | empty =>
    refine ⟨s,mx,fun i hi => ?_⟩
    rw [b.base i (fun d => hi d (by simp))]
    exact mem
  | @insert j A hj ih =>
    have aux (k : ℕ) (hk : k < n) :
        ∃ t, (∀ u, score Z a u ≤ score Z a t) ∧
          ∀ i : Fin 4 → Fin n, (i j).val ≤ k →
            (∀ d, d ∉ insert j A → (i d).val = 0) → b.point i ∈ t := by
      induction k with
      | zero =>
        obtain ⟨t,h1,h2⟩ := ih
        refine ⟨t,h1,fun i hi h => h2 i (fun d hd => ?_)⟩
        by_cases he : d = j
        · subst d; omega
        exact h d (by simp [he,hd])
      | succ k hprev =>
        obtain ⟨t,h1,h2⟩ := hprev (by omega)
        obtain ⟨u,hu,fg⟩ := b.grow t j k hk
        refine ⟨u,maximize_copy Z pos hu h1,fun i hi h => ?_⟩
        obtain ⟨l,hl,hl',hm⟩ := fg i hi
        apply hm
        apply h2 l hl
        intro d hd
        rw [hl' d (fun e => hd (by simp [e]))]
        exact h d hd
    by_cases hn : n = 0
    · exact ⟨s,mx,fun i => False.elim (by have := (i j).isLt; omega)⟩
    obtain ⟨t,h1,h2⟩ := aux (n-1) (by omega)
    exact ⟨t,h1,fun i => h2 i (by have := (i j).isLt; omega)⟩

omit [DecidableEq V] in
theorem spread {n : ℕ} (boxes : ∀ r, Nonempty (Box Z n r)) (pos : ∀ s, 0 < Z s)
    (empty : Z ∅ = 1) {a : ℝ} (ha : 0 ≤ a)
    (full : ∀ s, log (Z s) ≤ a * (n:ℝ)^4) (s : Pat V) :
    Z s ≤ (exp a)^s.card := by
  classical
  obtain ⟨t,_,h⟩ := Finset.exists_max_image Finset.univ (score Z a) Finset.univ_nonempty
  have mx : ∀ u, score Z a u ≤ score Z a t := fun u => h u (Finset.mem_univ u)
  have bound : score Z a s ≤ 0 := by
    rcases t.eq_empty_or_nonempty with et|⟨r,hr⟩
    · exact (mx s).trans (by simp [et,score,empty])
    obtain ⟨b⟩ := boxes r
    obtain ⟨u,hu,hfill⟩ := fill Z b pos a t hr mx Finset.univ
    have hsub : Finset.univ.map b.point ⊆ u := by
      intro v hv
      obtain ⟨i,_,rfl⟩ := Finset.mem_map.mp hv
      exact hfill i (by simp)
    have hc := Finset.card_le_card hsub
    simp at hc
    have hh : (n:ℝ)^4 ≤ u.card := by exact_mod_cast hc
    exact (hu s).trans (sub_nonpos.mpr ((full u).trans (mul_le_mul_of_nonneg_left hh ha)))
  rw [← Real.exp_nat_mul, ← Real.log_le_iff_le_exp (pos s), mul_comm]
  exact sub_nonpos.mp bound

variable {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
  (X : V → Ω → ℝ)

def mgf (s : Pat V) := ∫ x, weight X s x ∂μ

omit [DecidableEq V] in
theorem from_total {n : ℕ} (boxes : ∀ r, Nonempty (Box (mgf μ X) n r))
    (hm : ∀ v, Measurable (X v)) (hx : ∀ v x, 0 ≤ X v x)
    (hf : ∀ s, Integrable (weight X s) μ) {a : ℝ} (ha : 0 ≤ a)
    (total : log (mgf μ X Finset.univ) ≤ a * (n:ℝ)^4) :
    Moment μ X (exp a) := by
  classical
  have pos (s : Pat V) : 0 < mgf μ X s := by
    have h : (∫ _ : Ω, (1:ℝ) ∂μ) ≤ mgf μ X s := by
      refine integral_mono (integrable_const _) (hf s) fun x => ?_
      exact Real.one_le_exp_iff.mpr (div_nonneg (Finset.sum_nonneg fun i _ => hx i x) (by norm_num))
    simpa using lt_of_lt_of_le (show (0:ℝ) < ∫ _ : Ω, (1:ℝ) ∂μ by simp) h
  refine ⟨hm,hf,spread (mgf μ X) boxes pos (by simp [mgf,weight]) ha (fun s => ?_)⟩
  refine le_trans (Real.log_le_log (pos s) ?_) total
  refine integral_mono (hf s) (hf _) fun x => Real.exp_le_exp.mpr ?_
  exact div_le_div_of_nonneg_right
    (Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ s)
      (fun i _ _ => hx i x)) (by norm_num)

/-- The full tilt needs only the two partition estimates. b denotes the
negative log of the one-link ball mass. B bounds b/L. -/
theorem total_cost {L B A b z t : ℝ} (hL : 1 ≤ L) (hB : 0 ≤ B) (hA : 0 ≤ A)
    (hb : b ≤ B * L)
    (lower : -96*L^4 - (3*L^4+1)*b ≤ z)
    (upper : t ≤ 3*(L^4-L^3)*(A-b)) :
    t - z ≤ (96+3*A+4*B)*L^4 := by
  have hl : 0 ≤ L := by linarith
  have hp : L ≤ L^4 := by simpa using pow_le_pow_right₀ hL (show 1 ≤ (4:ℕ) by decide)
  have h := mul_le_mul_of_nonneg_left hb (show 0 ≤ 3*L^3+1 by positivity)
  linarith [mul_le_mul_of_nonneg_left hp hB, show 0 ≤ A*L^3 by positivity]


abbrev Dir := {p : Fin 4 × Fin 4 // p.1 < p.2}
abbrev Site (L : ℕ) := Fin 4 → ZMod L
abbrev Face (L : ℕ) := Site L × Dir

def stride (p : Dir) (j : Fin 4) : ℕ :=
  if j = p.1.1 ∨ j = p.1.2 then 1 else 2

variable {L n : ℕ} [NeZero L]

def grid (r : Face L) (i : Fin 4 → Fin n) : Face L :=
  (fun j => r.1 j + ((stride r.2 j * (i j).val : ℕ) : ZMod L), r.2)

omit [NeZero L] in
theorem grid_inj (r : Face L) (hL : 4*n ≤ L) :
    Function.Injective (grid (n := n) r) := by
  intro i l h
  funext j
  have he := congrArg (fun z : Face L => z.1 j) h
  simp only [grid, add_right_inj] at he
  have small (v : Fin n) : stride r.2 j * v.val < L := by
    unfold stride
    split <;> omega
  have hh := congrArg ZMod.val he
  rw [ZMod.val_natCast_of_lt (small _), ZMod.val_natCast_of_lt (small _)] at hh
  apply Fin.ext
  unfold stride at hh
  split at hh <;> omega

/-- Retain the chosen side and copy its last layer into the next.
The center of a plaquette in direction j is either at a site or half a
step beyond a site. Choose the reflecting site between the two centers. -/
def SiteCopies (Z₀ : Pat (Face L) → ℝ) (n : ℕ) : Prop :=
  ∀ (s : Pat (Face L)) (p : Dir) (j : Fin 4) (o : ZMod L) (k : ℕ), k+1 < n →
    ∃ t, Copy Z₀ s t ∧ ∀ (x : Site L) (i : ℕ), i ≤ k+1 →
      (Function.update x j (o + ((stride p j * min i k : ℕ) : ZMod L)), p) ∈ s →
      (Function.update x j (o + ((stride p j * i : ℕ) : ZMod L)), p) ∈ t

omit [NeZero L] in
theorem boxes_of_site {Z₀ : Pat (Face L) → ℝ} (hL : 4*n ≤ L) (hs : SiteCopies Z₀ n)
    (r : Face L) : Nonempty (Box Z₀ n r) := by
  refine ⟨⟨⟨grid r,grid_inj r hL⟩, ?_, ?_⟩⟩
  · intro i hi
    change grid r i = r
    simp [grid, hi]
  intro s j k hk
  obtain ⟨t,hc,ht⟩ := hs s r.2 j (r.1 j) k hk
  refine ⟨t,hc,fun i hi => ?_⟩
  let m : Fin n := ⟨min (i j).val k, by omega⟩
  let l := Function.update i j m
  refine ⟨l, ?_, ?_, ?_⟩
  · simp [l,m]
  · intro d hd
    exact Function.update_of_ne hd _ _
  · intro h
    change grid r l ∈ s at h
    change grid r i ∈ t
    have e : Function.update (grid r i).1 j
        (r.1 j + ((stride r.2 j * min (i j).val k : ℕ) : ZMod L)) = (grid r l).1 := by
      funext d
      by_cases hd : d=j
      · subst d; simp [grid,l,m]
      · simp [grid,l,hd]
    specialize ht (grid r i).1 (i j).val hi
    rw [e] at ht
    have hout := ht h
    change (Function.update (grid r i).1 j ((grid r i).1 j), r.2) ∈ t at hout
    rw [Function.update_eq_self] at hout
    exact hout

/-- From the product prior in a site cut to the boundary Gram matrix.
The integrands can already include the normalization split between halves. -/
theorem product_gram {B H : Type} [MeasurableSpace B] [MeasurableSpace H]
    (ν : Measure B) (ρ : Measure H) [IsFiniteMeasure ν] [IsFiniteMeasure ρ]
    (f g : B → H → ℝ) (u v w : ℝ)
    (hff : Integrable (fun z : B × H × H => f z.1 z.2.1 * f z.1 z.2.2) (ν.prod (ρ.prod ρ)))
    (hfg : Integrable (fun z : B × H × H => f z.1 z.2.1 * g z.1 z.2.2) (ν.prod (ρ.prod ρ)))
    (hgg : Integrable (fun z : B × H × H => g z.1 z.2.1 * g z.1 z.2.2) (ν.prod (ρ.prod ρ)))
    (hu : u = ∫ z : B × H × H, f z.1 z.2.1 * f z.1 z.2.2 ∂ν.prod (ρ.prod ρ))
    (hv : v = ∫ z : B × H × H, f z.1 z.2.1 * g z.1 z.2.2 ∂ν.prod (ρ.prod ρ))
    (hw : w = ∫ z : B × H × H, g z.1 z.2.1 * g z.1 z.2.2 ∂ν.prod (ρ.prod ρ)) :
    Gram u v w := by
  have aux (a b : B → H → ℝ)
      (h : Integrable (fun z : B × H × H => a z.1 z.2.1 * b z.1 z.2.2) (ν.prod (ρ.prod ρ))) :
      Integrable (fun x => (∫ y, a x y ∂ρ) * (∫ y, b x y ∂ρ)) ν ∧
      (∫ z : B × H × H, a z.1 z.2.1 * b z.1 z.2.2 ∂ν.prod (ρ.prod ρ)) =
        ∫ x, (∫ y, a x y ∂ρ) * (∫ y, b x y ∂ρ) ∂ν := by
    constructor
    · simpa only [integral_prod_mul] using h.integral_prod_left
    · rw [integral_prod _ h]
      exact integral_congr_ae (ae_of_all _ fun x => integral_prod_mul (a x) (b x))
  exact ⟨B,_,ν,(fun x => ∫ y, f x y ∂ρ),(fun x => ∫ y, g x y ∂ρ),
    (aux _ _ hff).1,(aux _ _ hfg).1,(aux _ _ hgg).1,
    hu.trans (aux _ _ hff).2,hv.trans (aux _ _ hfg).2,hw.trans (aux _ _ hgg).2⟩

theorem of_site_cuts (Y : Face L → Ω → ℝ)
    (hL : L = 4*n) (hs : SiteCopies (mgf μ Y) n)
    (hm : ∀ v, Measurable (Y v)) (hx : ∀ v x, 0 ≤ Y v x)
    (hf : ∀ s, Integrable (weight Y s) μ) {A B b z t : ℝ}
    (ha : 0 ≤ A) (hb : 0 ≤ B) (hbL : b ≤ B * L)
    (lower : -96*(L:ℝ)^4 - (3*(L:ℝ)^4+1)*b ≤ z)
    (upper : t ≤ 3*((L:ℝ)^4-(L:ℝ)^3)*(A-b))
    (ratio : log (mgf μ Y Finset.univ) = t-z) :
    Moment μ Y (exp (256*(96+3*A+4*B))) := by
  refine from_total μ Y (boxes_of_site (le_of_eq hL.symm) hs) hm hx hf (by positivity) ?_
  rw [ratio]
  have hl : (1:ℝ) ≤ L := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr (NeZero.ne L)
  have eq : (L:ℝ) = 4*n := by exact_mod_cast hL
  refine (total_cost hl hb ha hbL lower upper).trans ?_
  rw [eq]
  exact le_of_eq (by ring)

#print axioms gram_sq
#print axioms maximize_copy
#print axioms fill
#print axioms spread
#print axioms from_total
#print axioms total_cost
#print axioms grid_inj
#print axioms boxes_of_site
#print axioms product_gram
#print axioms of_site_cuts
end YangMills.Pacland.WilsonAnimals.SiteMoment
