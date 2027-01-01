import Mathlib

/-! Real-frequency filters, two-copy exchange sectors and signed ratio stability. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.PrimeCancellation

def stay (c : ℝ) : ℝ := (-c) / (1-c)
def turn (c : ℝ) : ℝ := 1 / (2*(1-c))

theorem positive_filter {c : ℝ} (hc : c ≤ 0) :
    0 ≤ stay c ∧ 0 < turn c ∧ stay c + 2 * turn c = 1 := by
  have hd : 0 < 1-c := by linarith
  unfold stay turn
  refine ⟨div_nonneg (by linarith) hd.le, by positivity, ?_⟩
  field_simp
  ring

theorem kill_mode (z : ℂ) (hz : z.re ≤ 0) :
    (stay z.re : ℂ) + (turn z.re : ℂ) * (z + star z) = 0 := by
  have hd : 0 < 1-z.re := by linarith
  apply Complex.ext
  · simp [Complex.mul_re]
    unfold stay turn
    field_simp
    ring
  · simp [Complex.mul_im]

theorem kill_product {ι : Type} (s : Finset ι) (z : ι → ℂ) (c : ι → ℝ)
    {i : ι} (hi : i ∈ s) (he : c i = (z i).re) (hn : c i ≤ 0) :
    ∏ j ∈ s, ((stay (c j) : ℂ) + (turn (c j) : ℂ) * (z j + star (z j))) = 0 := by
  apply Finset.prod_eq_zero hi
  rw [he]
  exact kill_mode _ (he ▸ hn)

section
variable {E : Type} [AddCommGroup E] [Module ℝ E]
local notation "Op" => Module.End ℝ E

/-- A swap-odd insertion toggles the exchange sector, even after n transfer steps. -/
theorem toggle (S T F : Op) (ht : Commute S T) (hf : S*F = -(F*S))
    (n : ℕ) (s : ℝ) (x : E) (hx : S x = s • x) :
    S ((T^n) (F x)) = (-s) • ((T^n) (F x)) := by
  calc
    _ = (T^n) (S (F x)) := DFunLike.congr_fun (ht.pow_right n).eq (F x)
    _ = _ := by
      have h : S (F x) = -(F (S x)) := DFunLike.congr_fun hf x
      rw [h, hx, map_smul, map_neg, map_smul, neg_smul]

/-- Same-sector matrix elements vanish. No assumption on a spectral gap. -/
theorem same_sector_zero (S T F : Op) (ht : Commute S T) (hf : S*F = -(F*S))
    (n : ℕ) (s : ℝ) (hs : s ≠ 0) (x : E) (hx : S x = s • x)
    (l : E →ₗ[ℝ] ℝ) (hl : ∀ y, l (S y) = s * l y) :
    l ((T^n) (F x)) = 0 := by
  have e := hl ((T^n) (F x))
  rw [toggle S T F ht hf n s x hx, map_smul, smul_eq_mul] at e
  exact (mul_eq_zero.mp (show s * l ((T^n) (F x)) = 0 by linarith)).resolve_left hs
end

/-- Keep the signed numerator intact through the change of partition function. -/
theorem normalized_error {a b z w δ M : ℝ} (hz : 0 < z) (hw : 0 < w)
    (hab : |a-b| ≤ M * δ * z) (hzw : |z-w| ≤ δ*z)
    (hb : |b| ≤ M*w) (hm : 0 ≤ M) :
    |a/z - b/w| ≤ 2*M*δ := by
  have h : |b/w| ≤ M := by
    rw [abs_div, abs_of_pos hw]
    exact (div_le_iff₀ hw).mpr hb
  rw [show a/z - b/w = ((a-b)+(b/w)*(w-z))/z by field_simp; ring,
    abs_div, abs_of_pos hz]
  apply (div_le_iff₀ hz).mpr
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul, abs_sub_comm w]
  have h' := mul_le_mul h hzw (abs_nonneg _) hm
  linarith

#print axioms positive_filter
#print axioms kill_mode
#print axioms kill_product
#print axioms toggle
#print axioms same_sector_zero
#print axioms normalized_error

/-- Pair-average of four squared gate rotations of norms 5,13,17,29.
The last rotation is used four times. Each listed weight is for both signs. -/
def blend (f : ℚ → ℚ) : ℚ :=
    (375686125/1073473536) * f (-3/5)
  + (45026062783/178637916160) * f (5/13)
  + (8080504447/29800106160) * f (15/17)
  + (101544842779969614767/800709511017842011904) * f (-703919/707281)

theorem four_prime_filter :
    (8*(21/29:ℚ)^4 - 8*(21/29:ℚ)^2 + 1 = -703919/707281) ∧
    blend (fun _ => 1) = 1 ∧ blend id = 0 ∧
    blend (fun c => 2*c^2-1) = 0 ∧ blend (fun c => 4*c^3-3*c) = 0 := by
  norm_num [blend]

#print axioms four_prime_filter

/-- Each pair of transfer eigenvalues contributes three consecutive returns
w*y^2, w*x*y, w*x^2. No division by an eigenvalue is used. -/
theorem arc_factor (w x y q : ℝ) :
    (w*x*y - w*x^2) - q*(w*y^2 - w*x*y) = w*((y-x)*(x-q*y)) := by
  ring

theorem positive_arc_iff {x y q : ℝ} (hy : 0 ≤ y) (hq : q ≤ 1) :
    0 < (y-x)*(x-q*y) ↔ q*y < x ∧ x < y := by
  have h : q*y ≤ y := mul_le_of_le_one_left hy hq
  rw [mul_pos_iff]
  constructor
  · rintro (⟨a,b⟩ | ⟨a,b⟩)
    · exact ⟨by linarith, by linarith⟩
    · exfalso
      linarith
  · rintro ⟨a,b⟩
    exact Or.inl ⟨by linarith, by linarith⟩

theorem narrow_arc {x y q : ℝ} (hy : 0 ≤ y) (hq : q ≤ 1) :
    (y-x)*(x-q*y) ≤ if q*y < x ∧ x < y then (1-q)^2*y^2/4 else 0 := by
  split
  · nlinarith [sq_nonneg (2*x - (1+q)*y)]
  · exact le_of_not_gt (fun h => by
      have := (positive_arc_iff hy hq).mp h
      contradiction)

theorem signed_arc_bound {ι : Type} (s : Finset ι) (w x y : ι → ℝ) (q : ℝ)
    (h : ∀ i ∈ s, 0 ≤ w i) (hy : ∀ i ∈ s, 0 ≤ y i) (hq : q ≤ 1) :
    ((∑ i ∈ s, w i*x i*y i) - (∑ i ∈ s, w i*(x i)^2)) -
      q*((∑ i ∈ s, w i*(y i)^2) - (∑ i ∈ s, w i*x i*y i)) ≤
        ∑ i ∈ s, w i * (if q*y i < x i ∧ x i < y i then (1-q)^2*(y i)^2/4 else 0) := by
  rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib, Finset.mul_sum,
      ← Finset.sum_sub_distrib]
  refine Finset.sum_le_sum fun i hi => ?_
  rw [arc_factor]
  exact mul_le_mul_of_nonneg_left (narrow_arc (hy i hi) hq) (h i hi)

#print axioms arc_factor
#print axioms positive_arc_iff
#print axioms narrow_arc
#print axioms signed_arc_bound

/-- Pairs arbitrarily close to equal levels cost little even if they carry
macroscopic weight. This leaves only a closed interior strip to bound. -/
theorem outside_interior {x y q ε : ℝ} (hy : 0 ≤ y) (hq : q ≤ 1) (he : 0 ≤ ε)
    (ho : ¬ ((q+ε)*y ≤ x ∧ x ≤ (1-ε)*y)) :
    (y-x)*(x-q*y) ≤ ε*(1-q)*y^2 := by
  by_cases hp : 0 < (y-x)*(x-q*y)
  · obtain ⟨ha,hb⟩ := (positive_arc_iff hy hq).mp hp
    by_cases h : (q+ε)*y ≤ x
    · have h' : (1-ε)*y < x := lt_of_not_ge fun b => ho ⟨h,b⟩
      have := mul_le_mul (show y-x ≤ ε*y by linarith)
        (show x-q*y ≤ (1-q)*y by linarith) (by linarith) (by positivity)
      linarith
    · have := mul_le_mul (show y-x ≤ (1-q)*y by linarith)
        (show x-q*y ≤ ε*y by linarith) (by linarith)
        (mul_nonneg (sub_nonneg.mpr hq) hy)
      linarith
  · exact (not_lt.mp hp).trans (mul_nonneg (mul_nonneg he (sub_nonneg.mpr hq)) (sq_nonneg _))

#print axioms outside_interior
end YangMills.Pacland.PrimeCancellation
