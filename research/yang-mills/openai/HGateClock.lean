import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Clock arithmetic for the defining SU(2) Wilson law. The logarithmic
acceptance estimate is a mathematical input, separate from this file. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.HGateClock
open Filter Topology

def slope : ℝ := 11 / (3 * Real.pi ^ 2)
def cost (u : ℝ) := 6 * (1 - Real.sqrt ((1 + u)/2))

theorem raw_axis : 1 < slope * cost (-3/5) := by
  have h : Real.sqrt ((1 + (-3:ℝ)/5)/2) < 1/2 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  unfold slope cost
  rw [div_mul_eq_mul_div,lt_div_iff₀ (by positivity)]
  nlinarith [Real.pi_lt_d2,Real.pi_pos]

theorem composed_axis : slope * cost (-7/25) < 1 := by
  have h : (3:ℝ)/5 ≤ Real.sqrt ((1 + (-7:ℝ)/25)/2) :=
    (Real.le_sqrt (by norm_num) (by norm_num)).mpr (by norm_num)
  unfold slope cost
  rw [div_mul_eq_mul_div,div_lt_iff₀ (by positivity)]
  nlinarith [Real.pi_gt_three]

theorem tower_scale : slope * (12 * Real.pi ^ 2 / 11) = 4 := by
  unfold slope
  field_simp
  ring

theorem operational_scale : slope * (1182/1000) < 1 := by
  unfold slope
  rw [div_mul_eq_mul_div,div_lt_iff₀ (by positivity)]
  nlinarith [Real.pi_gt_three]

variable {D β A : ℕ → ℝ} {r : ℝ}

theorem scaled_log
    (hd : Tendsto D atTop atTop) (hb : Tendsto (fun n => β n / Real.log (D n)) atTop (𝓝 slope))
    (hp : ∀ᶠ n in atTop, 0 < β n ∧ 0 < A n)
    (ha : Tendsto (fun n => Real.log (A n) / β n) atTop (𝓝 (-r))) :
    Tendsto (fun n => Real.log (D n * A n) / Real.log (D n)) atTop (𝓝 (1 - slope * r)) := by
  have t := (tendsto_const_nhds (x := (1:ℝ))).add (hb.mul ha)
  rw [mul_neg,← sub_eq_add_neg] at t
  apply t.congr'
  filter_upwards [hd.eventually (eventually_gt_atTop 1),hp] with n hn h
  have hD : 0 < D n := zero_lt_one.trans hn
  have hL := Real.log_pos hn
  have hB := h.1
  rw [Real.log_mul hD.ne' h.2.ne']
  field_simp

theorem scaled_zero (hd : Tendsto D atTop atTop)
    (hb : Tendsto (fun n => β n / Real.log (D n)) atTop (𝓝 slope))
    (hp : ∀ᶠ n in atTop, 0 < β n ∧ 0 < A n)
    (ha : Tendsto (fun n => Real.log (A n) / β n) atTop (𝓝 (-r)))
    (hr : 1 < slope * r) : Tendsto (fun n => D n * A n) atTop (𝓝 0) := by
  let c := (1 - slope * r)/2
  have hc : c < 0 := by unfold c; linarith
  have hl := (scaled_log hd hb hp ha).eventually
    (gt_mem_nhds (show 1 - slope * r < c by unfold c; linarith))
  have ht : Tendsto (fun n => Real.log (D n * A n)) atTop atBot := by
    refine tendsto_atBot.2 fun b => ?_
    have t := (Real.tendsto_log_atTop.comp hd).const_mul_atTop_of_neg hc
    filter_upwards [hl,t.eventually (eventually_le_atBot b),
      hd.eventually (eventually_gt_atTop 1)] with n h1 h2 h3
    exact ((div_lt_iff₀ (Real.log_pos h3)).mp h1).le.trans h2
  apply (Real.tendsto_exp_atBot.comp ht).congr'
  filter_upwards [hd.eventually (eventually_gt_atTop 0),hp] with n hn h
  exact Real.exp_log (mul_pos hn h.2)

theorem scaled_infinite (hd : Tendsto D atTop atTop)
    (hb : Tendsto (fun n => β n / Real.log (D n)) atTop (𝓝 slope))
    (hp : ∀ᶠ n in atTop, 0 < β n ∧ 0 < A n)
    (ha : Tendsto (fun n => Real.log (A n) / β n) atTop (𝓝 (-r)))
    (hr : slope * r < 1) : Tendsto (fun n => D n * A n) atTop atTop := by
  let c := (1 - slope * r)/2
  have hc : 0 < c := by unfold c; linarith
  have hl := (scaled_log hd hb hp ha).eventually
    (lt_mem_nhds (show c < 1 - slope * r by unfold c; linarith))
  have ht : Tendsto (fun n => Real.log (D n * A n)) atTop atTop := by
    refine tendsto_atTop.2 fun b => ?_
    have t := (Real.tendsto_log_atTop.comp hd).const_mul_atTop hc
    filter_upwards [hl,t.eventually (eventually_ge_atTop b),
      hd.eventually (eventually_gt_atTop 1)] with n h1 h2 h3
    exact h2.trans ((lt_div_iff₀ (Real.log_pos h3)).mp h1).le
  apply (Real.tendsto_exp_atTop.comp ht).congr'
  filter_upwards [hd.eventually (eventually_gt_atTop 0),hp] with n hn h
  exact Real.exp_log (mul_pos hn h.2)

#print axioms raw_axis
#print axioms composed_axis
#print axioms tower_scale
#print axioms operational_scale
#print axioms scaled_log
#print axioms scaled_zero
#print axioms scaled_infinite
end YangMills.Pacland.HGateClock
