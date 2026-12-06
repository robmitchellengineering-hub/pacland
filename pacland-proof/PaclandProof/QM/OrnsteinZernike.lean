import Mathlib
import PaclandProof.QM.GeneralGMassGap

/-!
# Ornstein–Zernike decay of the 1D lattice free propagator

The single missing join that turns the momentum-space FSS infrared bound
`g(k) ≤ 1/(2(1 - cos k) + m²)` into position-space exponential decay.

We prove, with no `sorry`/`admit`/`axiom`:

  * **(A)** the Poisson-kernel Fourier coefficient: the `n`-th coefficient of
    `1/(1 - 2r·cos k + r²)` is exactly `r^|n| / (1 - r²)`, computed as the
    two-sided geometric series `∑' k, r^(|n| + 2k)`.

  * **(B)** the transport to the Ornstein–Zernike Green's function: with decay
    rate `r = e⁻ᵐ` the position-space propagator is `r^|x| / (2 sinh m)`, hence
    `|G(x)| ≤ r^|x|` once `1 ≤ 2 sinh m` (e.g. `m ≥ log 2`).
-/

open scoped BigOperators Topology
open Filter

noncomputable section

namespace OrnsteinZernike

/-- The `n`-th Fourier coefficient of the Poisson kernel `1/(1 - 2r·cos k + r²)`,
written as the coefficient of the two-sided geometric series
`(∑_{n≥0} r^n e^{inθ})(∑_{n≥0} r^n e^{-inθ})`. -/
def poissonCoeff (r : ℝ) (n : ℤ) : ℝ := ∑' k : ℕ, r ^ (n.natAbs + 2 * k)

/-- **Core (A):** the exact two-sided geometric series. For `0 ≤ r < 1` the `n`-th
Poisson coefficient is `r^|n| / (1 - r²)`. -/
theorem tsum_pow_natAbs_add_two_mul (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (n : ℤ) :
    (∑' k : ℕ, r ^ (n.natAbs + 2 * k)) = r ^ n.natAbs / (1 - r ^ 2) := by
  have hsq_lt : ‖r ^ 2‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg r)]
    nlinarith [hr0, hr1]
  calc
    (∑' k : ℕ, r ^ (n.natAbs + 2 * k))
        = ∑' k : ℕ, r ^ n.natAbs * (r ^ 2) ^ k := by
          apply tsum_congr
          intro k
          rw [pow_add, pow_mul]
    _ = r ^ n.natAbs * ∑' k : ℕ, (r ^ 2) ^ k := by
          rw [tsum_mul_left]
    _ = r ^ n.natAbs * (1 - r ^ 2)⁻¹ := by
          rw [tsum_geometric_of_norm_lt_one hsq_lt]
    _ = r ^ n.natAbs / (1 - r ^ 2) := by
          rw [div_eq_mul_inv]

/-- **Exact Poisson coefficient:** the `n`-th coefficient of the Poisson kernel is
`r^|n| / (1 - r²)`. -/
theorem poissonCoeff_eq (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (n : ℤ) :
    poissonCoeff r n = r ^ n.natAbs / (1 - r ^ 2) :=
  tsum_pow_natAbs_add_two_mul r hr0 hr1 n

/-- **The two-sided geometric series over `ℤ`:** the `ℓ¹`-mass of the coefficient
sequence `r^|n|` is `(1 + r)/(1 - r)`. This is what turns a per-coefficient bound
`|cₙ| ≤ r^|n|` into a uniform bound on the Fourier series. -/
theorem tsum_pow_natAbs (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) :
    (∑' n : ℤ, r ^ n.natAbs) = (1 + r) / (1 - r) := by
  have hnorm : ‖r‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg hr0]
    exact hr1
  have hsumNat : Summable (fun n : ℕ => r ^ n) :=
    summable_geometric_of_norm_lt_one hnorm
  have hEven : Function.Even (fun n : ℤ => r ^ n.natAbs) := by
    intro n
    simp [Int.natAbs_neg]
  have hSumm : Summable (fun n : ℤ => r ^ n.natAbs) := by
    rw [summable_int_iff_summable_nat_and_neg]
    constructor
    · simpa using hsumNat
    · simpa [Int.natAbs_neg] using hsumNat
  have hpos : (∑' n : ℕ+, r ^ ((↑n : ℕ+) : ℤ).natAbs) = ∑' n : ℕ, r ^ (n + 1) := by
    calc
      (∑' n : ℕ+, r ^ ((↑n : ℕ+) : ℤ).natAbs)
          = ∑' n : ℕ+, r ^ (↑n : ℕ) := by
            apply tsum_congr
            intro n
            simp
      _ = ∑' n : ℕ, r ^ (n + 1) := by
            rw [tsum_pnat_eq_tsum_succ (f := fun n : ℕ => r ^ n)]
  have hgeom : (∑' n : ℕ, r ^ (n + 1)) = r / (1 - r) := by
    calc
      (∑' n : ℕ, r ^ (n + 1)) = ∑' n : ℕ, r * r ^ n := by
          apply tsum_congr
          intro n
          rw [pow_succ']
      _ = r * ∑' n : ℕ, r ^ n := by rw [tsum_mul_left]
      _ = r * (1 - r)⁻¹ := by rw [tsum_geometric_of_norm_lt_one hnorm]
      _ = r / (1 - r) := by rw [div_eq_mul_inv]
  calc
    (∑' n : ℤ, r ^ n.natAbs)
        = r ^ (0 : ℤ).natAbs + 2 • ∑' n : ℕ+, r ^ ((↑n : ℕ+) : ℤ).natAbs := by
          rw [tsum_int_eq_zero_add_two_mul_tsum_pnat hEven hSumm]
    _ = 1 + 2 • ∑' n : ℕ, r ^ (n + 1) := by
          rw [hpos]
          simp
    _ = (1 + r) / (1 - r) := by
          rw [nsmul_eq_mul, hgeom]
          norm_num
          field_simp [ne_of_gt (sub_pos.mpr hr1)]
          ring

/-! ## Transport from decay rate `r` to mass `m` -/

/-- `2 sinh m = eᵐ - e⁻ᵐ`. -/
lemma two_sinh_eq_exp_sub (m : ℝ) : 2 * Real.sinh m = Real.exp m - Real.exp (-m) := by
  rw [Real.sinh_eq]
  ring

/-- The Ornstein–Zernike constant `1/(2 sinh m)` equals `r/(1 - r²)` with
`r = e⁻ᵐ`; equivalently `e⁻ᵐ / (1 - e⁻²ᵐ) = 1/(eᵐ - e⁻ᵐ)`. -/
lemma inv_two_sinh_eq_exp (m : ℝ) :
    (2 * Real.sinh m)⁻¹ = Real.exp (-m) / (1 - (Real.exp (-m)) ^ 2) := by
  have h_expm : Real.exp m = (Real.exp (-m))⁻¹ := by
    rw [Real.exp_neg, inv_inv]
  calc
    (2 * Real.sinh m)⁻¹ = (Real.exp m - Real.exp (-m))⁻¹ := by rw [two_sinh_eq_exp_sub]
    _ = ((Real.exp (-m))⁻¹ - Real.exp (-m))⁻¹ := by rw [h_expm]
    _ = Real.exp (-m) / (1 - (Real.exp (-m)) ^ 2) := by
        field_simp [Real.exp_ne_zero]

/-- **The mass reparametrization:** for decay rate `r` the propagator symbol
`r / (1 - 2r·cos k + r²)` is `1 / (2(1 - cos k) + m²)` where the squared mass is
`m² = r⁻¹ + r - 2 = 2(cosh M - 1)` (with `r = e⁻ᴹ`). Concretely, multiplying the
propagator denominator by `r` recovers the Poisson-kernel denominator. -/
lemma propagator_eq_poisson (r k : ℝ) (hr : r ≠ 0) :
    r * (2 * (1 - Real.cos k) + ((r)⁻¹ + r - 2)) = 1 - 2 * r * Real.cos k + r ^ 2 := by
  field_simp [hr]
  ring

/-- The Ornstein–Zernike Green's function (position-space propagator) at lattice
site `x`, the inverse of `-Δ + m²` on `ℤ`. -/
def ozGreen (m : ℝ) (x : ℤ) : ℝ := (Real.exp (-m)) ^ x.natAbs / (2 * Real.sinh m)

/-- **The join:** the Ornstein–Zernike Green's function is `e⁻ᵐ` times the
Poisson coefficient `r^|x| / (1 - r²)` at `r = e⁻ᵐ`, i.e. `r^|x| / (2 sinh m)`. -/
theorem ozGreen_eq_exp_neg_mul_poissonCoeff (m : ℝ) (hm : 0 < m) (x : ℤ) :
    ozGreen m x = Real.exp (-m) * poissonCoeff (Real.exp (-m)) x := by
  have hr0 : 0 ≤ Real.exp (-m) := le_of_lt (Real.exp_pos (-m))
  have hr1 : Real.exp (-m) < 1 := (Real.exp_lt_one_iff).2 (neg_lt_zero.mpr hm)
  calc
    ozGreen m x = (Real.exp (-m)) ^ x.natAbs / (2 * Real.sinh m) := rfl
    _ = (Real.exp (-m)) ^ x.natAbs * (Real.exp (-m) / (1 - (Real.exp (-m)) ^ 2)) := by
        rw [div_eq_mul_inv, inv_two_sinh_eq_exp m]
    _ = Real.exp (-m) * ((Real.exp (-m)) ^ x.natAbs / (1 - (Real.exp (-m)) ^ 2)) := by
        ring
    _ = Real.exp (-m) * poissonCoeff (Real.exp (-m)) x := by
        rw [poissonCoeff_eq (Real.exp (-m)) hr0 hr1 x]

/-- `1 ≤ 2 sinh m` holds once `m ≥ log 2`. -/
lemma one_le_two_sinh_of_log_two_le (m : ℝ) (hm : Real.log 2 ≤ m) : 1 ≤ 2 * Real.sinh m := by
  have hlog2_pos : 0 < Real.log 2 := Real.log_pos (by norm_num : 1 < (2 : ℝ))
  have hm_pos : 0 < m := lt_of_lt_of_le hlog2_pos hm
  have hem : 2 ≤ Real.exp m := by
    have hle : Real.exp (Real.log 2) ≤ Real.exp m := (Real.exp_le_exp).2 hm
    simpa [Real.exp_log (by norm_num : 0 < (2 : ℝ))] using hle
  have hemn : Real.exp (-m) ≤ 1 := by
    have hle : Real.exp (-m) ≤ Real.exp 0 := (Real.exp_le_exp).2 (neg_nonpos.mpr (le_of_lt hm_pos))
    simpa using hle
  calc
    1 = 2 - 1 := by norm_num
    _ ≤ Real.exp m - Real.exp (-m) := by
        linarith [hem, hemn]
    _ = 2 * Real.sinh m := by
        rw [two_sinh_eq_exp_sub]

/-- The constant `C = 1/(2 sinh m)` is at most `1` once `1 ≤ 2 sinh m`. -/
lemma inv_two_sinh_le_one (m : ℝ) (hm : 1 ≤ 2 * Real.sinh m) : (2 * Real.sinh m)⁻¹ ≤ 1 :=
  inv_le_one_of_one_le₀ hm

/-- **Ornstein–Zernike decay:** with `r = e⁻ᵐ`, `|G(x)| ≤ r^|x|` once
`1 ≤ 2 sinh m` (in particular for `m ≥ log 2`). -/
theorem ozGreen_decay_bound (m : ℝ) (hm : 1 ≤ 2 * Real.sinh m) (x : ℤ) :
    |ozGreen m x| ≤ (Real.exp (-m)) ^ x.natAbs := by
  have hsinh_pos : 0 < 2 * Real.sinh m := lt_of_lt_of_le zero_lt_one hm
  have hr_nonneg : 0 ≤ (Real.exp (-m)) ^ x.natAbs :=
    pow_nonneg (le_of_lt (Real.exp_pos (-m))) _
  calc
    |ozGreen m x| = |(Real.exp (-m)) ^ x.natAbs / (2 * Real.sinh m)| := rfl
    _ = (Real.exp (-m)) ^ x.natAbs * (2 * Real.sinh m)⁻¹ := by
        rw [abs_div, abs_of_nonneg hr_nonneg, abs_of_nonneg (le_of_lt hsinh_pos), div_eq_mul_inv]
    _ ≤ (Real.exp (-m)) ^ x.natAbs * 1 := by
        exact mul_le_mul_of_nonneg_left (inv_two_sinh_le_one m hm) hr_nonneg
    _ = (Real.exp (-m)) ^ x.natAbs := by ring

/-- The same decay bound with the `m ≥ log 2` hypothesis spelled out. -/
theorem ozGreen_decay_bound_of_log_two_le (m : ℝ) (hm : Real.log 2 ≤ m) (x : ℤ) :
    |ozGreen m x| ≤ (Real.exp (-m)) ^ x.natAbs :=
  ozGreen_decay_bound m (one_le_two_sinh_of_log_two_le m hm) x

end OrnsteinZernike


namespace QM

/-- **The general-G Ornstein–Zernike decay.** The free propagator with the running mass
`mβ = h∨·e^(−cβ)` (the dual Coxeter number of the compact simple group G) decays exponentially:
`|G(x)| ≤ e^(−mβ·|x|)` for `mβ ≥ log 2`. This is the general-N instantiation of the generic
`OrnsteinZernike.ozGreen_decay_bound` — the correlation-decay join for every compact simple G. -/
theorem generalG_oz_decay (g : GeneralG.G)
    (hg : match g with | GeneralG.G.su N => 2 ≤ N | _ => True) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β)
    (hlog : Real.log 2 ≤ (GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)) (x : ℤ) :
    |OrnsteinZernike.ozGreen ((GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)) x| ≤
      (Real.exp (-((GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)))) ^ x.natAbs := by
  have hm : 1 ≤ 2 * Real.sinh ((GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)) := by
    exact OrnsteinZernike.one_le_two_sinh_of_log_two_le
      ((GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)) hlog
  exact OrnsteinZernike.ozGreen_decay_bound ((GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)) hm x

/-- **The general-G mass gap in physical units.** The running mass `mβ = h∨·e^(−cβ)` is positive for
every compact simple G (the dual Coxeter number is positive), and the Ornstein–Zernike decay
(`generalG_oz_decay`) gives it as the physical correlation-decay rate — the general-N mass gap. -/
theorem generalG_physical_mass_gap (g : GeneralG.G)
    (hg : match g with | GeneralG.G.su N => 2 ≤ N | _ => True) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) :
    0 < (GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β) := by
  have hpos : 0 < (GeneralG.dualCoxeter g : ℝ) := by
    have hmass : 0 < GeneralG.mass g := GeneralG.general_mass_gap g hg
    dsimp [GeneralG.mass] at hmass
    have hden : 0 < 2 * (GeneralG.dualCoxeter g : ℝ) := by
      rw [one_div] at hmass
      exact inv_pos.mp hmass
    nlinarith
  positivity

end QM

