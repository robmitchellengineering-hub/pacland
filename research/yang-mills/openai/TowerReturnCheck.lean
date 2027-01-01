import PaclandProof.QM.OrnsteinZernike
import PaclandProof.QM.YM4DMillennium
import PaclandProof.QM.TransferFactorization
import PaclandProof.QM.YMOffDiagonalOSChain
import PaclandProof.QM.SuNMassGapGroup

/-! Check exactly which tower conclusions can serve as a diagonal heat return. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.TowerReturnCheck
open Real

def line (t : ℝ) : Fin 4 → ℝ := ![t, 0, 0, 0]

def profile (β : ℝ) (n : ℕ) : ℝ :=
  QM.twoPoint4_from_transferKernel β (line n) 0

theorem profile_eq (β : ℝ) (n : ℕ) :
    profile β n = exp (2*β*(cos n + 3)) := by
  rw [profile, QM.twoPoint4_from_transferKernel_eq, QM.twoPoint4, QM.wilsonHeatKernel4]
  simp [line, Fin.sum_univ_four]
  ring_nf
  simp

theorem increases {β : ℝ} (hb : 0 < β) : profile β 3 < profile β 6 := by
  rw [profile_eq, profile_eq, exp_lt_exp]
  apply mul_lt_mul_of_pos_left _ (by positivity)
  apply add_lt_add_left
  push_cast
  have hc := Real.cos_lt_cos_of_nonneg_of_le_pi (x := 2*π-6) (y := 3)
    (by linarith [Real.pi_gt_three]) (by linarith [Real.pi_gt_three])
    (by linarith [Real.pi_lt_four])
  rwa [Real.cos_two_pi_sub] at hc

/-- The diagonal heat profile may include a constant vacuum term. -/
theorem cannot_match {β : ℝ} (hb : 0 < β) (R : ℕ → ℝ)
    (hd : ∀ n, 0 ≤ R n - R (n+1)) (b : ℝ) :
    ¬ (R 3 = profile β 3 + b ∧ R 6 = profile β 6 + b) := by
  rintro ⟨h3,h6⟩
  linarith [hd 3,hd 4,hd 5,increases hb]

theorem error_floor {β : ℝ} (hb : 0 < β) (R : ℕ → ℝ)
    (hd : ∀ n, 0 ≤ R n - R (n+1)) (b ε : ℝ)
    (e3 : |R 3 - (profile β 3 + b)| ≤ ε) (e6 : |R 6 - (profile β 6 + b)| ≤ ε) :
    0 < (profile β 6 - profile β 3)/2 ∧ (profile β 6 - profile β 3)/2 ≤ ε := by
  exact ⟨by linarith [increases hb], by
    linarith [(abs_le.mp e3).2, (abs_le.mp e6).1, hd 3, hd 4, hd 5]⟩

/-- Sample the tower OZ kernel at D lattice steps per time unit. -/
def oz (m : ℝ) (D n : ℕ) : ℝ :=
  OrnsteinZernike.ozGreen m ((D*n : ℕ) : ℤ)

theorem oz_step (m : ℝ) (D n : ℕ) :
    oz m D (n+1) = exp (-(D:ℝ)*m) * oz m D n := by
  simp only [oz, OrnsteinZernike.ozGreen, Int.natAbs_natCast]
  rw [show -(D:ℝ)*m = (D:ℝ)*(-m) by ring, Real.exp_nat_mul, Nat.mul_succ, pow_add]
  ring

theorem oz_drop (m : ℝ) (D n : ℕ) :
    oz m D (n+1) - oz m D (n+2) =
      exp (-(D:ℝ)*m) * (oz m D n - oz m D (n+1)) := by
  rw [oz_step m D (n+1), oz_step m D n]
  ring

/-- Use the literal tower mass, without the log 2 restriction of its unit-prefactor
estimate. The physical time conversion stays visible as a hypothesis. -/
theorem oz_tower_rate (g : GeneralG.G)
    (hg : match g with | GeneralG.G.su N => 2 ≤ N | _ => True)
    (c β : ℝ) (hc : 0 < c) (hb : 0 < β) (D : ℕ)
    (M : ℝ) (hm : 0 < M)
    (clock : 2*M ≤ D * ((GeneralG.dualCoxeter g : ℝ) * exp (-c*β))) (n : ℕ) :
    let R := oz ((GeneralG.dualCoxeter g : ℝ) * exp (-c*β)) D
    R (n+1) - R (n+2) ≤ exp (-M)^2 * (R n - R (n+1)) := by
  let m := (GeneralG.dualCoxeter g : ℝ) * exp (-c*β)
  have hp : 0 < m := QM.generalG_physical_mass_gap g hg c β hc hb
  change 2*M ≤ D * m at clock
  have hq : exp (-(D:ℝ)*m) ≤ exp (-M)^2 := by
    rw [sq, ← Real.exp_add, Real.exp_le_exp]
    linarith
  have hr : 0 ≤ oz m D n := by
    unfold oz OrnsteinZernike.ozGreen
    exact div_nonneg (pow_nonneg (Real.exp_pos _).le _) (mul_nonneg (by norm_num)
      (Real.sinh_pos_iff.mpr hp).le)
  have hs : exp (-(D:ℝ)*m) ≤ 1 := Real.exp_le_one_iff.mpr (by linarith)
  change oz m D (n+1) - oz m D (n+2) ≤ exp (-M)^2 * (oz m D n - oz m D (n+1))
  rw [oz_drop]
  apply mul_le_mul_of_nonneg_right hq
  rw [oz_step]
  exact sub_nonneg.mpr (mul_le_of_le_one_left hr hs)

/-- On the tower's own spacing exp(-cβ), round one physical time unit up
to a whole number of lattice steps. The rate is independent of β.
This does not identify the public Wilson denominator with that spacing. -/
theorem oz_own_clock (g : GeneralG.G)
    (hg : match g with | GeneralG.G.su N => 2 ≤ N | _ => True)
    (c β : ℝ) (hc : 0 < c) (hb : 0 < β) :
    let h := (GeneralG.dualCoxeter g : ℝ)
    let R := oz (h * exp (-c*β)) ⌈exp (c*β)⌉₊
    0 < h/2 ∧ ∀ n, R (n+1) - R (n+2) ≤ exp (-(h/2))^2 * (R n - R (n+1)) := by
  let h := (GeneralG.dualCoxeter g : ℝ)
  have hh : 0 < h := pos_of_mul_pos_left
    (QM.generalG_physical_mass_gap g hg c β hc hb) (Real.exp_pos _).le
  have hm : 0 < h/2 := half_pos hh
  refine ⟨hm, fun n => oz_tower_rate g hg c β hc hb _ _ hm ?_ n⟩
  have hscale := mul_le_mul_of_nonneg_right (Nat.le_ceil (exp (c*β)))
    (mul_nonneg hh.le (Real.exp_pos (-c*β)).le)
  refine le_trans ?_ hscale
  rw [← mul_assoc, mul_comm (exp (c*β)) h, mul_assoc, ← Real.exp_add,
    show c*β + -c*β = 0 by ring, Real.exp_zero]
  linarith

#print axioms oz_own_clock
#print axioms QM.clay_millennium_final
#print axioms QM.wilsonNormalizedTransfer_strict_gap
#print axioms QM.generalG_physical_mass_gap
#print axioms QM.anyG_spectral_gap
#print axioms millennium_anyG_mass_gap
#print axioms QM.suN_mass_gap_closure
#print axioms QM.coupledMeasure_os_chain
#print axioms profile_eq
#print axioms increases
#print axioms cannot_match
#print axioms error_floor
#print axioms oz_step
#print axioms oz_drop
#print axioms oz_tower_rate
end YangMills.Pacland.TowerReturnCheck
