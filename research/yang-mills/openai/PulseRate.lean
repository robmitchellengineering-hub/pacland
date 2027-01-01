import PulseMean

/-! Cubic decay from the adaptive finite array. Work in the positive-drop
case and use a normalized cube-root variable y with D=M/y^3. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packing

theorem decay_step {x : ℝ} (hx : 0 ≤ x) (hx' : x ≤ 1) :
    x/4 ≤ drop x/2 := by
  linarith [pulse_cap hx le_rfl hx']

theorem choose_size {D M y : ℝ} (hD : 0 < D) (hy : 1 ≤ y)
    (eq : M = D*y^3) :
    ∃ m : ℕ, 0 < (m:ℝ) ∧ (m:ℝ) ≤ 5*y ∧ 32*M ≤ (m:ℝ)^3 * D := by
  let k := ⌈4*y⌉₊
  have hk : 4*y ≤ (k:ℝ) := Nat.le_ceil _
  have hlt : (k:ℝ) < 4*y+1 := Nat.ceil_lt_add_one (by linarith)
  refine ⟨k,by linarith,by linarith,?_⟩
  have hc := pow_le_pow_left₀ (show (0:ℝ) ≤ 4*y by linarith) hk 3
  have hp : 0 < y := by linarith
  rw [eq]
  nlinarith only [mul_le_mul_of_nonneg_right hc hD.le,show 0 ≤ D*y^3 by positivity]

theorem gain {r m y : ℝ} (hr : 1 ≤ r) (hm : 1 ≤ m)
    (hmy : m ≤ 5*y) :
    1/(160*r*y) ≤ drop (1/(8*r*m))/2 := by
  have hr' : 0 < r := by linarith
  have hm' : 0 < m := by linarith
  have h : 1 ≤ 8*r*m := by nlinarith
  have hle : 1/(8*r*m) ≤ 1 := (div_le_iff₀ (by positivity)).mpr (by linarith)
  apply le_trans _ (decay_step (by positivity) hle)
  have hy : 0 < y := by linarith
  field_simp
  all_goals nlinarith

theorem advance {x y r : ℝ} (hx : 0 < x) (hy : 0 < y) (hr : 0 < r)
    (h : 1/y^3 ≤ (1-1/(160*r*x))*(1/x^3)) :
    x + 1/(480*r) ≤ y := by
  have ht : 0 < 160*r*x := by positivity
  have he : (160*r*x)*x^3 ≤ (160*r*x-1)*y^3 := by
    field_simp at h
    linarith
  have hxy : x ≤ y := by
    by_contra! bad
    have hh := pow_le_pow_left₀ hy.le bad.le 3
    nlinarith only [he,mul_le_mul_of_nonneg_left hh ht.le,show 0 < y^3 by positivity]
  have a : x^2 + x*y + y^2 ≤ 3*y^2 := by nlinarith
  have b : 160*r*x*(y^3-x^3) ≤ 480*r*y^3*(y-x) := by
    calc
      _ = 160*r*x*(y-x)*(x^2+x*y+y^2) := by ring
      _ ≤ 160*r*x*(y-x)*(3*y^2) :=
        mul_le_mul_of_nonneg_left a (mul_nonneg ht.le (sub_nonneg.mpr hxy))
      _ ≤ _ := by
        nlinarith only [mul_nonneg (show 0 ≤ 480*r*y^2 by positivity) (sq_nonneg (y-x))]
  have hstep : 1 ≤ 480*r*(y-x) := by
    apply le_of_mul_le_mul_right _ (show 0 < y^3 by positivity)
    linarith
  exact (le_sub_iff_add_le'.mp ((div_le_iff₀ (by positivity : 0 < 480*r)).mpr (by linarith)))


/-- Iterate the adaptive contraction in the variable y = (M/D)^(1/3).
The bound for a vanishing initial measure is immediate separately. -/
theorem cubic (y : ℕ → ℝ) (r : ℝ) (hr : 1 ≤ r) (hy : ∀ n, 1 ≤ y n)
    (step : ∀ n m : ℕ, 1 ≤ (m:ℝ) → 32 ≤ (m:ℝ)^3 * (1 / y n ^ 3) →
      1 / y (n+1)^3 ≤ (1 - drop (1/(8*r*m))/2) * (1 / y n ^ 3)) (n : ℕ) :
    1 / y n ^ 3 ≤ 1 / (1 + (n:ℝ)/(480*r))^3 := by
  have hr' : 0 < r := by linarith
  have hy' (k) : 0 < y k := lt_of_lt_of_le zero_lt_one (hy k)
  have inc (k : ℕ) : y k + 1/(480*r) ≤ y (k+1) := by
    have pos := hy' k
    obtain ⟨m,hm,hm',hc⟩ := choose_size (D := 1 / y k ^ 3) (M := 1)
      (by positivity) (hy k) (by field_simp)
    have h1 : 1 ≤ (m:ℝ) := by exact_mod_cast (show 1 ≤ m from Nat.one_le_iff_ne_zero.mpr
      (by intro hz; simp [hz] at hm))
    apply advance pos (hy' _) hr'
    apply (step k m h1 (by linarith)).trans
    exact mul_le_mul_of_nonneg_right (sub_le_sub_left (gain hr h1 hm') _) (by positivity)
  have low : 1 + (n:ℝ)/(480*r) ≤ y n := by
    induction n with
    | zero => simpa using hy 0
    | succ k ih =>
      rw [Nat.cast_succ,add_div]
      linarith [inc k]
  exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_left₀ (by positivity) low 3)

#print axioms cubic
#print axioms decay_step
#print axioms choose_size
#print axioms gain
#print axioms advance
end YangMills.Pacland.Packing
