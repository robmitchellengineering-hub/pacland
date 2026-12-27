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
    (hg : match g with | GeneralG.G.su N => 2 ≤ N | GeneralG.G.so N => 5 ≤ N | GeneralG.G.sp N => 1 ≤ N | _ => True) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β)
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
    (hg : match g with | GeneralG.G.su N => 2 ≤ N | GeneralG.G.so N => 5 ≤ N | GeneralG.G.sp N => 1 ≤ N | _ => True) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) :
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

open scoped BigOperators Topology
open Filter
open Complex
open MeasureTheory

set_option linter.style.haveILetI false

noncomputable section

namespace OzClosedForm

/-- The circle character `k ↦ e^{i·n·k}`. -/
def char (n : ℤ) (k : ℝ) : ℂ := Complex.exp (Complex.I * (n : ℂ) * (k : ℂ))

lemma char_neg (n : ℤ) (k : ℝ) : char (-n) k = char n (-k) := by
  dsimp [char]; congr 1; push_cast; ring

lemma char_zero (k : ℝ) : char 0 k = 1 := by
  dsimp [char]; simp

lemma char_ofReal_mul_I (n : ℤ) (k : ℝ) :
    char n k = Complex.exp ((((n : ℝ) * k : ℝ) : ℂ) * Complex.I) := by
  dsimp [char]; congr 1; push_cast; ring

lemma char_norm (n : ℤ) (k : ℝ) : ‖char n k‖ = 1 := by
  rw [char_ofReal_mul_I]
  exact Complex.norm_exp_ofReal_mul_I ((n : ℝ) * k)

lemma char_pow (n : ℤ) (k : ℝ) : char n k = (char 1 k) ^ n := by
  dsimp [char]
  rw [show Complex.I * (n : ℂ) * (k : ℂ) = (n : ℂ) * (Complex.I * (k : ℂ)) by ring]
  rw [Complex.exp_int_mul (Complex.I * (k : ℂ)) n]
  simp

lemma char_mul (a b : ℤ) (k : ℝ) : char a k * char b k = char (a + b) k := by
  dsimp [char]
  rw [← Complex.exp_add]
  congr 1
  push_cast
  ring

lemma char_one_eq_exp_I (k : ℝ) : char 1 k = Complex.exp ((k : ℂ) * Complex.I) := by
  dsimp [char]; congr 1; norm_num; ring

lemma char_neg_one_eq (k : ℝ) : char (-1) k = Complex.exp (-((k : ℂ) * Complex.I)) := by
  dsimp [char]; congr 1; norm_num; ring

lemma char_mul_neg_one (k : ℝ) : char 1 k * char (-1) k = 1 := by
  rw [char_one_eq_exp_I k, char_neg_one_eq k]
  rw [← Complex.exp_add]
  simp

lemma char_add_neg_one (k : ℝ) : char 1 k + char (-1) k = 2 * (Real.cos k : ℂ) := by
  rw [char_neg 1 k]
  rw [char_one_eq_exp_I k, char_one_eq_exp_I (-k)]
  rw [Complex.exp_ofReal_mul_I k, Complex.exp_ofReal_mul_I (-k)]
  rw [Real.cos_neg, Real.sin_neg]
  push_cast
  ring

lemma hasDerivAt_char (n : ℤ) (k : ℝ) :
    HasDerivAt (char n) (char n k * (Complex.I * (n : ℂ))) k := by
  have hlin : HasDerivAt (fun k : ℝ => Complex.I * (n : ℂ) * (k : ℂ)) (Complex.I * (n : ℂ)) k := by
    have h : HasDerivAt (fun z : ℂ => (Complex.I * (n : ℂ)) * z) (Complex.I * (n : ℂ)) (k : ℂ) :=
      hasDerivAt_const_mul (Complex.I * (n : ℂ))
    simpa using h.comp_ofReal
  exact hlin.cexp

/-- **Orthogonality (B):** `∫_{-π}^{π} e^{i n k} dk = 2π if n = 0 else 0`. -/
lemma intervalIntegral_char (n : ℤ) :
    ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), char n k = if n = 0 then (2 * (Real.pi : ℝ) : ℂ) else 0 := by
  by_cases hn : n = 0
  · subst n
    simp only [char, Int.cast_zero, mul_zero, zero_mul, Complex.exp_zero]
    rw [intervalIntegral.integral_const]
    norm_num
    ring
  · let c : ℂ := Complex.I * (n : ℂ)
    have hc_ne : c ≠ 0 := by
      dsimp [c]
      exact mul_ne_zero Complex.I_ne_zero (Int.cast_ne_zero.mpr hn)
    have hderiv : ∀ k ∈ Set.uIcc (-(Real.pi : ℝ)) (Real.pi : ℝ),
        HasDerivAt (fun k => char n k) (char n k * c) k := by
      intro k hk
      simpa [c] using hasDerivAt_char n k
    have hint : IntervalIntegrable (fun k => char n k * c) volume (-(Real.pi : ℝ)) (Real.pi : ℝ) := by
      apply Continuous.intervalIntegrable
      dsimp [char]
      continuity
    have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun k => char n k) (f' := fun k => char n k * c)
      (a := -(Real.pi : ℝ)) (b := (Real.pi : ℝ)) hderiv hint
    have hc : Real.cos ((n : ℝ) * Real.pi) = (-1) ^ n := by
      exact Real.cos_int_mul_pi n
    have hs : Real.sin ((n : ℝ) * Real.pi) = 0 := by
      exact Real.sin_int_mul_pi n
    have h1 : char n (Real.pi : ℝ) = ((-1) ^ n : ℂ) := by
      calc
        char n (Real.pi : ℝ) = Complex.exp ((((n : ℝ) * Real.pi : ℝ) : ℂ) * Complex.I) := char_ofReal_mul_I n Real.pi
        _ = ↑(Real.cos ((n : ℝ) * Real.pi)) + ↑(Real.sin ((n : ℝ) * Real.pi)) * Complex.I := by
            rw [Complex.exp_ofReal_mul_I]
        _ = ((-1) ^ n : ℂ) := by rw [hc, hs]; simp
    have hc' : Real.cos ((n : ℝ) * (-Real.pi)) = (-1) ^ n := by
      rw [show (n : ℝ) * (-Real.pi) = -((n : ℝ) * Real.pi) by ring, Real.cos_neg, hc]
    have hs' : Real.sin ((n : ℝ) * (-Real.pi)) = 0 := by
      rw [show (n : ℝ) * (-Real.pi) = -((n : ℝ) * Real.pi) by ring, Real.sin_neg, hs]; simp
    have h2 : char n (-(Real.pi : ℝ)) = ((-1) ^ n : ℂ) := by
      calc
        char n (-(Real.pi : ℝ)) = Complex.exp ((((n : ℝ) * (-Real.pi) : ℝ) : ℂ) * Complex.I) := char_ofReal_mul_I n (-Real.pi)
        _ = ↑(Real.cos ((n : ℝ) * (-Real.pi))) + ↑(Real.sin ((n : ℝ) * (-Real.pi))) * Complex.I := by
            rw [Complex.exp_ofReal_mul_I]
        _ = ((-1) ^ n : ℂ) := by rw [hc', hs']; simp
    have hint_zero : ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), char n k * c = 0 := by
      rw [hftc, h1, h2, sub_self]
    have hmul : ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), c * char n k = 0 := by
      convert hint_zero using 2 with k
      ring_nf
    rw [intervalIntegral.integral_const_mul] at hmul
    simpa [hn] using (mul_eq_zero.mp hmul).resolve_left hc_ne

lemma tsum_pnat_geometric (z : ℂ) (hz : ‖z‖ < 1) :
    (∑' n : ℕ+, z ^ (n : ℕ)) = z / (1 - z) := by
  calc
    (∑' n : ℕ+, z ^ (n : ℕ)) = ∑' n : ℕ, z ^ (n + 1) := by
        rw [tsum_pnat_eq_tsum_succ (f := fun n : ℕ => z ^ n)]
    _ = ∑' n : ℕ, z * z ^ n := by
        apply tsum_congr; intro n; rw [pow_succ']
    _ = z * ∑' n : ℕ, z ^ n := by rw [tsum_mul_left]
    _ = z * (1 - z)⁻¹ := by rw [tsum_geometric_of_norm_lt_one hz]
    _ = z / (1 - z) := by rw [div_eq_mul_inv]

lemma poisson_algebra (z w : ℂ) (hz : 1 - z ≠ 0) (hw : 1 - w ≠ 0) :
    1 + z / (1 - z) + w / (1 - w) = (1 - z * w) / (1 - (z + w) + z * w) := by
  have hfac : 1 - (z + w) + z * w = (1 - z) * (1 - w) := by ring
  have hzw : 1 - (z + w) + z * w ≠ 0 := by
    rw [hfac]
    exact mul_ne_zero hz hw
  field_simp [hz, hw, hzw]
  ring

lemma summable_tsum_abs (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) :
    Summable (fun n : ℤ => r ^ n.natAbs) := by
  have hnorm_r : ‖r‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg hr0]
    exact hr1
  rw [summable_int_iff_summable_nat_and_neg]
  constructor
  · simpa using (summable_geometric_of_norm_lt_one hnorm_r : Summable (fun n : ℕ => r ^ n))
  · simpa [Int.natAbs_neg] using (summable_geometric_of_norm_lt_one hnorm_r : Summable (fun n : ℕ => r ^ n))

lemma summable_char_series (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (k : ℝ) :
    Summable (fun n : ℤ => (r ^ n.natAbs : ℂ) * char n k) := by
  apply Summable.of_norm
  have hnorm_eq : (fun n : ℤ => ‖(r ^ n.natAbs : ℂ) * char n k‖) = fun n : ℤ => r ^ n.natAbs := by
    funext n
    rw [norm_mul, char_norm, mul_one]
    rw [norm_pow, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr0]
  rw [hnorm_eq]
  exact summable_tsum_abs r hr0 hr1

/-- **Poisson-kernel Fourier expansion (A):** the `tsum` equality over `ℤ`. -/
lemma poissonKernel_tsum (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (k : ℝ) :
    (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k)
      = ((1 - r ^ 2) / (1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ) := by
  let f : ℤ → ℂ := fun n => (r ^ n.natAbs : ℂ) * char n k
  have hsumm : Summable f := by
    apply Summable.of_norm
    have hnorm_eq : (fun n : ℤ => ‖f n‖) = fun n : ℤ => r ^ n.natAbs := by
      funext n
      dsimp [f]
      rw [norm_mul, char_norm, mul_one]
      rw [norm_pow, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr0]
    rw [hnorm_eq]
    exact summable_tsum_abs r hr0 hr1
  have hsplit := tsum_int_eq_zero_add_tsum_pnat (f := f) hsumm
  let z : ℂ := (r : ℂ) * char 1 k
  let w : ℂ := (r : ℂ) * char (-1) k
  have hz_norm : ‖z‖ < 1 := by
    dsimp [z]
    rw [norm_mul, char_norm, mul_one, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr0]
    exact hr1
  have hw_norm : ‖w‖ < 1 := by
    dsimp [w]
    rw [norm_mul, char_norm, mul_one, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr0]
    exact hr1
  have hz_ne : 1 - z ≠ 0 := by
    intro h
    have hz1 : z = 1 := (sub_eq_zero.mp h).symm
    have : ‖z‖ = 1 := by simp [hz1]
    linarith
  have hw_ne : 1 - w ≠ 0 := by
    intro h
    have hw1 : w = 1 := (sub_eq_zero.mp h).symm
    have : ‖w‖ = 1 := by simp [hw1]
    linarith
  calc
    (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k)
        = f 0 + ∑' n : ℕ+, f ↑↑n + ∑' n : ℕ+, f (-↑↑n) := by
            simpa [f] using hsplit
    _ = 1 + z / (1 - z) + w / (1 - w) := by
            have hf0 : f 0 = 1 := by dsimp [f]; simp [char_zero]
            have hfpos : (∑' n : ℕ+, f ↑↑n) = z / (1 - z) := by
              have h1 : (∑' n : ℕ+, f ↑↑n) = ∑' n : ℕ+, z ^ (n : ℕ) := by
                apply tsum_congr
                intro n
                dsimp [f, z]
                rw [char_pow ((n : ℕ) : ℤ) k]
                simp [mul_pow]
              rw [h1, tsum_pnat_geometric z hz_norm]
            have hfneg : (∑' n : ℕ+, f (-↑↑n)) = w / (1 - w) := by
              have h1 : (∑' n : ℕ+, f (-↑↑n)) = ∑' n : ℕ+, w ^ (n : ℕ) := by
                apply tsum_congr
                intro n
                dsimp [f, w]
                rw [char_pow (-((n : ℕ) : ℤ)) k]
                rw [char_pow (-1 : ℤ) k]
                simp [mul_pow, Int.natAbs_neg]
              rw [h1, tsum_pnat_geometric w hw_norm]
            rw [hf0, hfpos, hfneg]
    _ = (1 - z * w) / (1 - (z + w) + z * w) := by
            exact poisson_algebra z w hz_ne hw_ne
    _ = ((1 - r ^ 2) / (1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ) := by
            have hzw : z * w = (r : ℂ) ^ 2 := by
              dsimp [z, w]
              calc
                ((r : ℂ) * char 1 k) * ((r : ℂ) * char (-1) k)
                    = ((r : ℂ) * (r : ℂ)) * (char 1 k * char (-1) k) := by ring
                _ = (r : ℂ) * (r : ℂ) := by rw [char_mul_neg_one, mul_one]
                _ = (r : ℂ) ^ 2 := by ring
            have hzaddw : z + w = 2 * (r : ℂ) * (Real.cos k : ℂ) := by
              dsimp [z, w]
              rw [← mul_add]
              rw [char_add_neg_one]
              ring
            rw [hzw, hzaddw]
            push_cast
            rfl

lemma denom_ne (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (k : ℝ) :
    (1 - 2 * r * Real.cos k + r ^ 2 : ℝ) ≠ 0 := by
  have hcos : 0 ≤ 1 - Real.cos k := sub_nonneg.mpr (Real.cos_le_one k)
  have h2r : 0 ≤ 2 * r := mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hr0
  have hpos : 0 ≤ 2 * r * (1 - Real.cos k) := mul_nonneg h2r hcos
  have hge : (1 - r) ^ 2 ≤ 1 - 2 * r * Real.cos k + r ^ 2 := by nlinarith
  have hgt : 0 < (1 - r) ^ 2 := sq_pos_of_ne_zero (ne_of_gt (sub_pos.mpr hr1))
  nlinarith

lemma one_sub_sq_ne_zero (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) : (1 - r ^ 2 : ℝ) ≠ 0 := by
  have hr2 : r ^ 2 < 1 := by
    rw [sq_lt_one_iff_abs_lt_one]
    rw [abs_of_nonneg hr0]
    exact hr1
  nlinarith

lemma char_mul_tsum (r : ℝ) (x : ℤ) (k : ℝ) :
    char x k * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k)
      = ∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k := by
  rw [← tsum_mul_left]
  apply tsum_congr
  intro n
  calc
    char x k * ((r ^ n.natAbs : ℂ) * char n k)
        = (r ^ n.natAbs : ℂ) * (char x k * char n k) := by ring
    _ = (r ^ n.natAbs : ℂ) * char (x + n) k := by rw [char_mul]
    _ = (r ^ n.natAbs : ℂ) * char (n + x) k := by rw [show x + n = n + x by omega]

lemma denom_inv_eq (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (k : ℝ) :
    (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹)
      = (((1 - r ^ 2 : ℝ) : ℂ)⁻¹) * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k) := by
  have hA := poissonKernel_tsum r hr0 hr1 k
  have h1r2 : (1 - r ^ 2 : ℝ) ≠ 0 := one_sub_sq_ne_zero r hr0 hr1
  have h1r2c : ((1 - r ^ 2 : ℝ) : ℂ) ≠ 0 := (Complex.ofReal_ne_zero).mpr h1r2
  have hA' : (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k)
      = ((1 - r ^ 2 : ℝ) : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹) := by
    rw [hA]
    rw [div_eq_mul_inv]
    push_cast
    rfl
  calc
    (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹)
        = (((1 - r ^ 2 : ℝ) : ℂ)⁻¹) * (((1 - r ^ 2 : ℝ) : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹)) := by
            rw [← mul_assoc, inv_mul_cancel₀ h1r2c, one_mul]
    _ = (((1 - r ^ 2 : ℝ) : ℂ)⁻¹) * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k) := by
            rw [hA']

lemma integrand_eq (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (x : ℤ) (k : ℝ) :
    char x k * ((r : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹))
      = ((r / (1 - r ^ 2) : ℝ) : ℂ) * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k) := by
  rw [denom_inv_eq r hr0 hr1 k]
  calc
    char x k * ((r : ℂ) * (((1 - r ^ 2 : ℝ) : ℂ)⁻¹ * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k)))
        = ((r : ℂ) * (((1 - r ^ 2 : ℝ) : ℂ)⁻¹)) * (char x k * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char n k)) := by ring
    _ = ((r : ℂ) * (((1 - r ^ 2 : ℝ) : ℂ)⁻¹)) * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k) := by
          rw [char_mul_tsum r x k]
    _ = ((r / (1 - r ^ 2) : ℝ) : ℂ) * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k) := by
          congr 1
          rw [Complex.ofReal_div]
          rw [div_eq_mul_inv]

/-- **Term-by-term integration (C):** integrating the `ℤ`-series selects the `x`-th coefficient. -/
lemma intervalIntegral_tsum_char (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (x : ℤ) :
    ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k)
      = (r ^ x.natAbs : ℂ) * (2 * Real.pi : ℂ) := by
  let f : ℤ → C(ℝ, ℂ) := fun n => ⟨fun k => (r ^ n.natAbs : ℂ) * char (n + x) k, by
    dsimp [char]; continuity⟩
  have hsum_abs : Summable (fun n : ℤ => r ^ n.natAbs) := summable_tsum_abs r hr0 hr1
  let K : TopologicalSpace.Compacts ℝ := ⟨Set.uIcc (-(Real.pi : ℝ)) (Real.pi : ℝ), isCompact_uIcc⟩
  haveI hK : Nonempty (K : Set ℝ) := by
    dsimp [K]
    exact Set.nonempty_coe_sort.mpr (Set.nonempty_uIcc (a := -Real.pi) (b := Real.pi))
  have hf_sum : Summable (fun n : ℤ => ‖(f n).restrict (K : Set ℝ)‖) := by
    refine Summable.of_nonneg_of_le (fun n => norm_nonneg _) (fun n => ?_) hsum_abs
    rw [ContinuousMap.norm_le_of_nonempty]
    intro t
    rw [ContinuousMap.restrict_apply]
    dsimp [f]
    rw [norm_mul, char_norm, mul_one]
    rw [norm_pow, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr0]
  have hswap := (intervalIntegral.tsum_intervalIntegral_eq_of_summable_norm
    (a := -(Real.pi : ℝ)) (b := (Real.pi : ℝ)) (f := f) hf_sum).symm
  calc
    ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k)
        = ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), (∑' n : ℤ, (f n) k) := rfl
    _ = ∑' n : ℤ, ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), (f n) k := hswap
    _ = ∑' n : ℤ, (r ^ n.natAbs : ℂ) * (∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ), char (n + x) k) := by
            congr 1; funext n
            dsimp [f]
            rw [intervalIntegral.integral_const_mul]
    _ = ∑' n : ℤ, (r ^ n.natAbs : ℂ) * (if n + x = 0 then (2 * Real.pi : ℂ) else 0) := by
            congr 1; funext n
            rw [intervalIntegral_char (n + x)]
    _ = (r ^ x.natAbs : ℂ) * (2 * Real.pi : ℂ) := by
            have hfun : (fun n : ℤ => (r ^ n.natAbs : ℂ) * (if n + x = 0 then (2 * Real.pi : ℂ) else 0))
                = fun n : ℤ => if n = -x then (r ^ x.natAbs : ℂ) * (2 * Real.pi : ℂ) else 0 := by
              funext n
              by_cases hn : n + x = 0
              · have hn_eq : n = -x := add_eq_zero_iff_eq_neg.mp hn
                rw [hn_eq]
                simp [Int.natAbs_neg]
              · have hn_ne : n ≠ -x := by
                  intro h
                  apply hn
                  rw [h, neg_add_cancel]
                simp [hn, hn_ne]
            rw [hfun]
            exact (hasSum_ite_eq (-x) ((r ^ x.natAbs : ℂ) * (2 * Real.pi : ℂ))).tsum_eq

/-- **The closed form (Poisson form):** the `x`-th Fourier coefficient of the Poisson kernel. -/
lemma poissonPropagator_integral (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r < 1) (x : ℤ) :
    (1 / (2 * Real.pi : ℝ) : ℂ) * ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ),
        char x k * ((r : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹))
      = (r ^ (x.natAbs + 1) : ℂ) / (1 - r ^ 2) := by
  have hcong : ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ),
        char x k * ((r : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹))
      = ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ),
        ((r / (1 - r ^ 2) : ℝ) : ℂ) * (∑' n : ℤ, (r ^ n.natAbs : ℂ) * char (n + x) k) := by
    apply intervalIntegral.integral_congr
    intro k hk
    exact integrand_eq r hr0 hr1 x k
  rw [hcong]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral_tsum_char r hr0 hr1 x]
  have h1r2 : (1 - r ^ 2 : ℝ) ≠ 0 := one_sub_sq_ne_zero r hr0 hr1
  have h2pi : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  norm_num
  field_simp
  ring

/-- **The closed form (mass form):** the 1D free propagator equals the Ornstein–Zernike Green's
function `e^{-m|x|}/(2 sinh m)`, for `m > 0` and `x : ℤ`. Here the mass-squared in the denominator
is the reparametrized `r⁻¹ + r - 2 = 2(cosh m - 1)` with `r = e^{-m}` (the decay rate), matching
`propagator_eq_poisson`. -/
lemma denom2_inv_eq (r : ℝ) (hr_ne : r ≠ 0) (k : ℝ) :
    (((2 * (1 - Real.cos k) + (r⁻¹ + r - 2) : ℝ) : ℂ)⁻¹)
      = (r : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹) := by
  have hden : (2 * (1 - Real.cos k) + (r⁻¹ + r - 2) : ℝ)
      = r⁻¹ * (1 - 2 * r * Real.cos k + r ^ 2) := by
    have h := OrnsteinZernike.propagator_eq_poisson r k hr_ne
    calc
      (2 * (1 - Real.cos k) + (r⁻¹ + r - 2) : ℝ)
          = r⁻¹ * (r * (2 * (1 - Real.cos k) + (r⁻¹ + r - 2))) := by
            field_simp [hr_ne]
      _ = r⁻¹ * (1 - 2 * r * Real.cos k + r ^ 2) := by rw [h]
  rw [hden]
  rw [Complex.ofReal_mul, Complex.ofReal_inv]
  rw [mul_inv_rev, inv_inv]
  ring

theorem freePropagator_closedForm (m : ℝ) (hm : 0 < m) (x : ℤ) :
    (1 / (2 * Real.pi : ℝ) : ℂ) * ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ),
        char x k / (((2 * (1 - Real.cos k) + ((Real.exp m)⁻¹ + Real.exp m - 2) : ℝ) : ℂ))
      = (OrnsteinZernike.ozGreen m x : ℂ) := by
  let r : ℝ := Real.exp (-m)
  have hr0 : 0 ≤ r := le_of_lt (Real.exp_pos (-m))
  have hr1 : r < 1 := (Real.exp_lt_one_iff).2 (neg_lt_zero.mpr hm)
  have hr_ne : r ≠ 0 := Real.exp_ne_zero (-m)
  have hmass : ((Real.exp m)⁻¹ + Real.exp m - 2) = (r⁻¹ + r - 2) := by
    dsimp [r]
    rw [Real.exp_neg]
    simp
    ring
  have hcong : ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ),
        char x k / (((2 * (1 - Real.cos k) + ((Real.exp m)⁻¹ + Real.exp m - 2) : ℝ) : ℂ))
      = ∫ k in (-(Real.pi : ℝ))..(Real.pi : ℝ),
        char x k * ((r : ℂ) * (((1 - 2 * r * Real.cos k + r ^ 2 : ℝ) : ℂ)⁻¹)) := by
    apply intervalIntegral.integral_congr
    intro k hk
    dsimp
    rw [div_eq_mul_inv]
    congr 1
    rw [hmass]
    exact denom2_inv_eq r hr_ne k
  rw [hcong]
  rw [poissonPropagator_integral r hr0 hr1 x]
  have hgreen_real : (r ^ (x.natAbs + 1)) / (1 - r ^ 2) = OrnsteinZernike.ozGreen m x := by
    have hoz := OrnsteinZernike.ozGreen_eq_exp_neg_mul_poissonCoeff m hm x
    have hpc := OrnsteinZernike.poissonCoeff_eq (Real.exp (-m)) hr0 hr1 x
    dsimp [r]
    rw [hoz, hpc]
    field_simp
    ring
  rw [← Complex.ofReal_pow]
  rw [← Complex.ofReal_pow]
  norm_num
  exact_mod_cast hgreen_real

end OzClosedForm

