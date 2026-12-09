import Mathlib
import PaclandProof.QM.Bessel

noncomputable section

/-!
# The Bessel recurrence — algebraic heart (first sub-step of `bessel_ratio_mono`)

The modified Bessel functions satisfy `I₀(x) − I₂(x) = (2/x)·I₁(x)`. Its algebraic core is the
factorial identity `1/(k!)² − 1/((k−1)!(k+1)!) = 1/(k!(k+1)!)`, which makes the two series cancel
term-by-term. This file proves the identity and its term-wise corollary — the sub-steps that feed
the derivative `I₁′ = I₀ − I₁/x`, which feeds the monotonicity of `I₁/I₀` (the 1-link SU(2)
spectral gap in the coupling).
-/

namespace QM

/-- The factorial identity at the heart of the Bessel recurrence: for `k ≥ 1`,
`1/(k!)² − 1/((k−1)!(k+1)!) = 1/(k!(k+1)!)`. -/
lemma bessel_factorial_identity (k : ℕ) (hk : 1 ≤ k) :
    1 / ((k.factorial : ℝ)^2) - 1 / (((k - 1).factorial : ℝ) * (k + 1).factorial)
      = 1 / ((k.factorial : ℝ) * (k + 1).factorial) := by
  have h1 : ((k + 1).factorial : ℝ) = (k + 1 : ℝ) * (k.factorial : ℝ) := by
    rw [Nat.factorial_succ]
    norm_num
  have h2 : (k.factorial : ℝ) = (k : ℝ) * ((k - 1).factorial : ℝ) := by
    have hk' : k = (k - 1) + 1 := by omega
    rw [hk', Nat.factorial_succ]
    norm_num
  have hk0 : (k : ℝ) ≠ 0 := by
    exact_mod_cast (ne_of_gt (lt_of_lt_of_le zero_lt_one hk))
  have hk10 : (k + 1 : ℝ) ≠ 0 := by positivity
  rw [h1, h2]
  field_simp [hk0, hk10]
  ring

/-- The term-wise identity that telescopes the Bessel recurrence: for `k ≥ 1` and `x ≠ 0`,
`(x/2)^{2k}/(k!)² − (x/2)^{2k}/((k−1)!(k+1)!) = (2/x)·(x/2)^{2k+1}/(k!(k+1)!)`. -/
lemma bessel_term_identity (k : ℕ) (hk : 1 ≤ k) (x : ℝ) (hx : x ≠ 0) :
    (x / 2)^(2 * k) / ((k.factorial : ℝ)^2) - (x / 2)^(2 * k) / (((k - 1).factorial : ℝ) * (k + 1).factorial)
      = (2 / x) * ((x / 2)^(2 * k + 1) / ((k.factorial : ℝ) * (k + 1).factorial)) := by
  have hfac := bessel_factorial_identity k hk
  have hscal : (2 / x) * (x / 2)^(2 * k + 1) = (x / 2)^(2 * k) := by
    rw [pow_succ]
    field_simp [hx]
  calc
    (x / 2)^(2 * k) / ((k.factorial : ℝ)^2) - (x / 2)^(2 * k) / (((k - 1).factorial : ℝ) * (k + 1).factorial)
        = (x / 2)^(2 * k) * (1 / ((k.factorial : ℝ)^2) - 1 / (((k - 1).factorial : ℝ) * (k + 1).factorial)) := by ring
    _ = (x / 2)^(2 * k) * (1 / ((k.factorial : ℝ) * (k + 1).factorial)) := by rw [hfac]
    _ = (2 / x) * ((x / 2)^(2 * k + 1) / ((k.factorial : ℝ) * (k + 1).factorial)) := by
      rw [← hscal]
      ring

/-- **The telescoping sum** of the Bessel recurrence: the partial sums telescope term-by-term,
`Σ_{k<N} (A_{k+1} − B_k) = (2/x)·Σ_{k<N} C_{k+1}`, where each term is `bessel_term_identity`. This is
the sum-level identity that the finite recurrence `S₀ − S₂ = (2/x)·S₁ − E_N` assembles from. -/
lemma bessel_telescope_sum (N : ℕ) (x : ℝ) (hx : x ≠ 0) :
    Finset.sum (Finset.range N) (fun k =>
        (x / 2) ^ (2 * (k + 1)) / (((k + 1).factorial : ℝ)^2)
          - (x / 2) ^ (2 * k + 2) / ((k.factorial : ℝ) * (k + 2).factorial))
      = (2 / x) * Finset.sum (Finset.range N) (fun k =>
        (x / 2) ^ (2 * (k + 1) + 1) / (((k + 1).factorial : ℝ) * ((k + 1) + 1).factorial)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl ?_
    intro k _
    exact bessel_term_identity (k + 1) (by omega) x hx

/-- The partial sum of the modified Bessel series: `S_n(N, x) = Σ_{k=0}^N (x/2)^{2k+n}/(k!(k+n)!)`. -/
def besselPartial (n N : ℕ) (x : ℝ) : ℝ :=
  ∑ k ∈ Finset.range (N + 1), (x / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)

/-- **The finite Bessel recurrence**: `S₀(N) − S₂(N) = (2/x)·S₁(N) − (x/2)^{2N+2}/(N!(N+2)!)`.
The error term vanishes as N → ∞, giving `I₀ − I₂ = (2/x)·I₁`. -/
lemma bessel_recurrence_partial (N : ℕ) (x : ℝ) (hx : x ≠ 0) :
    besselPartial 0 N x - besselPartial 2 N x
      = (2 / x) * besselPartial 1 N x - (x / 2)^(2 * N + 2) / ((N.factorial : ℝ) * (N + 2).factorial) := by
  dsimp [besselPartial]
  rw [Finset.sum_range_succ', Finset.sum_range_succ, Finset.sum_range_succ']
  have hsub : Finset.sum (Finset.range N) (fun k => (x / 2) ^ (2 * (k + 1)) / (((k + 1).factorial : ℝ) * ((k + 1).factorial : ℝ)))
        - Finset.sum (Finset.range N) (fun k => (x / 2) ^ (2 * k + 2) / ((k.factorial : ℝ) * (k + 2).factorial))
      = (2 / x) * Finset.sum (Finset.range N) (fun k => (x / 2) ^ (2 * (k + 1) + 1) / (((k + 1).factorial : ℝ) * ((k + 1) + 1).factorial)) := by
    rw [← Finset.sum_sub_distrib]
    simpa only [pow_two] using bessel_telescope_sum N x hx
  have hA0 : (x / 2) ^ (2 * 0) / ((Nat.factorial 0 : ℝ) * (Nat.factorial 0 : ℝ)) = 1 := by norm_num
  have hC0 : (2 / x) * ((x / 2) ^ (2 * 0 + 1) / ((Nat.factorial 0 : ℝ) * (Nat.factorial 1 : ℝ))) = 1 := by
    field_simp [hx]
    ring
  rw [mul_add]
  nlinarith [hsub, hA0, hC0]

/-- The partial sums `besselPartial n N x` converge to the full Bessel function `besselI n x`
(for `x ≥ 0`, where the series is summable). This is the N → ∞ step that turns the finite
recurrence into the full recurrence. -/
lemma besselPartial_tendsto (n : ℕ) {x : ℝ} (hx : 0 ≤ x) :
    Filter.Tendsto (fun N : ℕ => besselPartial n N x) Filter.atTop (nhds (besselI n x)) := by
  dsimp [besselPartial]
  have hsum : Summable (fun k => (x / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)) :=
    besselI_summable_of_nonneg n hx
  have hhas : HasSum (fun k => (x / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)) (besselI n x) := by
    simpa [besselI] using (Summable.hasSum hsum)
  exact (HasSum.tendsto_sum_nat hhas).comp (Filter.tendsto_add_atTop_nat 1)

/-- **The full Bessel recurrence**: `I₀(x) − I₂(x) = (2/x)·I₁(x)` for `x > 0`. This is the N → ∞
limit of the finite recurrence `bessel_recurrence_partial`. -/
lemma bessel_recurrence {x : ℝ} (hx : 0 < x) :
    besselI 0 x - besselI 2 x = (2 / x) * besselI 1 x := by
  have hx0 : 0 ≤ x := le_of_lt hx
  have hconv0 : Filter.Tendsto (fun N : ℕ => besselPartial 0 N x) Filter.atTop (nhds (besselI 0 x)) :=
    besselPartial_tendsto 0 hx0
  have hconv2 : Filter.Tendsto (fun N : ℕ => besselPartial 2 N x) Filter.atTop (nhds (besselI 2 x)) :=
    besselPartial_tendsto 2 hx0
  have hconv1 : Filter.Tendsto (fun N : ℕ => besselPartial 1 N x) Filter.atTop (nhds (besselI 1 x)) :=
    besselPartial_tendsto 1 hx0
  have herr : Filter.Tendsto (fun N : ℕ => (x / 2)^(2 * N + 2) / ((N.factorial : ℝ) * (N + 2).factorial)) Filter.atTop (nhds 0) := by
    have hsum : Summable (fun k => (x / 2) ^ (2 * k + 2) / ((k.factorial : ℝ) * (k + 2).factorial)) :=
      besselI_summable_of_nonneg 2 hx0
    exact (Summable.tendsto_cofinite_zero hsum).mono_left Filter.atTop_le_cofinite
  have hlhs : Filter.Tendsto (fun N : ℕ => besselPartial 0 N x - besselPartial 2 N x) Filter.atTop (nhds (besselI 0 x - besselI 2 x)) :=
    hconv0.sub hconv2
  have hrhs : Filter.Tendsto (fun N : ℕ => besselPartial 0 N x - besselPartial 2 N x) Filter.atTop (nhds ((2 / x) * besselI 1 x)) := by
    have hxne : x ≠ 0 := ne_of_gt hx
    have hmul : Filter.Tendsto (fun N : ℕ => (2 / x) * besselPartial 1 N x) Filter.atTop (nhds ((2 / x) * besselI 1 x)) :=
      hconv1.const_mul (2 / x)
    have hsub : Filter.Tendsto (fun N : ℕ => (2 / x) * besselPartial 1 N x - (x / 2)^(2 * N + 2) / ((N.factorial : ℝ) * (N + 2).factorial)) Filter.atTop (nhds ((2 / x) * besselI 1 x - 0)) :=
      hmul.sub herr
    have hsub' : Filter.Tendsto (fun N : ℕ => (2 / x) * besselPartial 1 N x - (x / 2)^(2 * N + 2) / ((N.factorial : ℝ) * (N + 2).factorial)) Filter.atTop (nhds ((2 / x) * besselI 1 x)) := by
      simpa using hsub
    rw [show (fun N : ℕ => besselPartial 0 N x - besselPartial 2 N x)
          = (fun N : ℕ => (2 / x) * besselPartial 1 N x - (x / 2)^(2 * N + 2) / ((N.factorial : ℝ) * (N + 2).factorial)) by
      funext N
      exact bessel_recurrence_partial N x hxne]
    exact hsub'
  exact tendsto_nhds_unique hlhs hrhs

/-- **The modified Bessel functions are decreasing in order** (the ν = 1 case): `I₂(x) < I₀(x)`
for `x > 0`. Direct from the recurrence `I₀ − I₂ = (2/x)·I₁` and the positivity of `I₁`. This is the
non-triviality of the spectral gap: the next-to-leading eigenvalue `I₂` is strictly below the
leading `I₀`. -/
lemma besselI2_lt_besselI0 {x : ℝ} (hx : 0 < x) : besselI 2 x < besselI 0 x := by
  have hrec := bessel_recurrence hx
  have hI1 : 0 < besselI 1 x := besselI_pos hx
  have hpos : 0 < (2 / x) * besselI 1 x := mul_pos (div_pos two_pos hx) hI1
  rw [← hrec] at hpos
  linarith

/-- The derivative of the finite partial sum `besselPartial n N` at `x` — the term-by-term derivative
of the finite polynomial (derivative written with `(1/2)` last to match `HasDerivAt.pow`). This is the
finite step toward the derivative recurrence `I₀′ = I₁`, feeding the small-field activity bound. -/
lemma besselPartial_hasDerivAt (n N : ℕ) (x : ℝ) :
    HasDerivAt (fun y => besselPartial n N y)
      (∑ k ∈ Finset.range (N + 1), (2 * k + n : ℝ) * (x / 2)^(2 * k + n - 1) * (1 / 2) / ((k.factorial : ℝ) * (k + n).factorial)) x := by
  have hterm : ∀ k : ℕ, HasDerivAt (fun y : ℝ => (y / 2)^(2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial))
      ((2 * k + n : ℝ) * (x / 2)^(2 * k + n - 1) * (1 / 2) / ((k.factorial : ℝ) * (k + n).factorial)) x := by
    intro k
    have hlin : HasDerivAt (fun y : ℝ => y / 2) (1 / 2) x := by
      simpa using (hasDerivAt_id x).div_const 2
    have hpow : HasDerivAt (fun y : ℝ => (y / 2) ^ (2 * k + n)) ((2 * k + n : ℝ) * (x / 2) ^ (2 * k + n - 1) * (1 / 2)) x := by
      convert (hasDerivAt_pow (2 * k + n) (x / 2)).comp x hlin using 1
      · funext y
        rfl
      · norm_num
    exact hpow.div_const ((k.factorial : ℝ) * (k + n).factorial)
  induction N with
  | zero =>
      simp [besselPartial]
      simpa using hterm 0
  | succ N ih =>
      convert ih.add (hterm (N + 1)) using 1
      · ext y
        simp [besselPartial, Finset.sum_range_succ]
      · simp [Finset.sum_range_succ]

/-- **The order monotonicity for strong coupling**: `I₁ < I₀` when `β ≤ 2`. From `I₀ = I₂ + (2/β)I₁`
(the recurrence), `I₀ − I₁ = I₂ + (2/β − 1)I₁`, and for `β ≤ 2` the coefficient `2/β − 1 ≥ 0`, so the
difference is `≥ I₂ > 0`. Hence `I₁/I₀ < 1` and `E[z] = 1 − I₁/I₀ > 0` at strong coupling. The
weak-coupling (β > 2) half is PROVED by the Bessel asymptotics (`single_plaquette_radius_bound`,
Bessel.lean:1373). -/
lemma besselI1_lt_besselI0_of_le_two {β : ℝ} (hβ : 0 < β) (hβle : β ≤ 2) :
    besselI 1 β < besselI 0 β := by
  have hrec : besselI 0 β - besselI 2 β = (2 / β) * besselI 1 β := bessel_recurrence hβ
  have hI1 : 0 < besselI 1 β := besselI_pos hβ
  have hI2 : 0 < besselI 2 β := besselI_pos hβ
  have hcoef : 0 ≤ (2 / β) - 1 := by
    have h2β : 1 ≤ 2 / β := (one_le_div hβ).mpr hβle
    linarith
  have hdiff : 0 < besselI 0 β - besselI 1 β := by
    have hI0 : besselI 0 β = besselI 2 β + (2 / β) * besselI 1 β := by linarith
    have h : besselI 0 β - besselI 1 β = besselI 2 β + ((2 / β) - 1) * besselI 1 β := by
      rw [hI0]
      ring
    rw [h]
    have hnonneg : 0 ≤ ((2 / β) - 1) * besselI 1 β := mul_nonneg hcoef (le_of_lt hI1)
    linarith
  linarith

/-- The integrand factorization for the `I₁ > I₂` comparison: `cos θ − cos(2θ) = (1 − cos θ)(1 + 2 cos θ)`.
Since `1 − cos θ ≥ 0` always, the sign of the integrand is the sign of `1 + 2 cos θ`. -/
lemma cos_sub_cos_two_mul_eq {θ : ℝ} :
    Real.cos θ - Real.cos (2 * θ) = (1 - Real.cos θ) * (1 + 2 * Real.cos θ) := by
  rw [Real.cos_two_mul]
  ring

/-- The antiderivative of `cos (2·θ)`: `∫ θ in a..b, cos (2θ) = (sin (2b) − sin (2a)) / 2`. -/
lemma integral_cos_two_mul (a b : ℝ) :
    ∫ θ in a..b, Real.cos (2 * θ) = (Real.sin (2 * b) - Real.sin (2 * a)) / 2 := by
  have h := intervalIntegral.mul_integral_comp_mul_left (f := Real.cos) (c := 2) (a := a) (b := b)
  rw [integral_cos] at h
  linarith

/-- `∫₀^{π/2} (cos θ − cos(2θ)) dθ = 1` — the unweighted positive mass on `[0, π/2]`. -/
lemma integral_cos_sub_cos_two_on_pi_div_two :
    ∫ θ in (0 : ℝ)..(Real.pi / 2), (Real.cos θ - Real.cos (2 * θ)) = 1 := by
  rw [intervalIntegral.integral_sub]
  · rw [integral_cos, integral_cos_two_mul]
    have hπ : 2 * (Real.pi / 2) = Real.pi := by ring
    rw [hπ]
    norm_num [Real.sin_pi_div_two, Real.sin_pi]
  · exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos θ)).intervalIntegrable (0 : ℝ) (Real.pi / 2)
  · exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos (2 * θ))).intervalIntegrable (0 : ℝ) (Real.pi / 2)

/-- `∫_{π/2}^π (cos θ − cos(2θ)) dθ = −1` — the unweighted negative mass on `[π/2, π]`. -/
lemma integral_cos_sub_cos_two_on_pi_div_two_pi :
    ∫ θ in (Real.pi / 2)..Real.pi, (Real.cos θ - Real.cos (2 * θ)) = -1 := by
  rw [intervalIntegral.integral_sub]
  · rw [integral_cos, integral_cos_two_mul]
    have hπ : 2 * (Real.pi / 2) = Real.pi := by ring
    rw [hπ]
    norm_num [Real.sin_pi, Real.sin_two_pi, Real.sin_pi_div_two]
  · exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos θ)).intervalIntegrable (Real.pi / 2) Real.pi
  · exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos (2 * θ))).intervalIntegrable (Real.pi / 2) Real.pi

/-- On `[0, π/2]` (where `cos θ ≥ 0`) the weight `e^{x cos θ} ≥ 1`, so
`e^{x cos θ}(cos θ − cos 2θ) ≥ cos θ − cos 2θ`. -/
lemma exp_cos_mul_cos_sub_cos_two_ge_self_of_cos_nonneg {x : ℝ} (hx : 0 < x) {θ : ℝ}
    (hcos : 0 ≤ Real.cos θ) :
    Real.cos θ - Real.cos (2 * θ) ≤ Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
  have hxcos : 0 ≤ x * Real.cos θ := mul_nonneg (le_of_lt hx) hcos
  have hw : 1 ≤ Real.exp (x * Real.cos θ) := by simpa using (Real.one_le_exp hxcos)
  have hh : 0 ≤ Real.cos θ - Real.cos (2 * θ) := by
    rw [cos_sub_cos_two_mul_eq]
    exact mul_nonneg (by linarith [Real.cos_le_one θ]) (by linarith [hcos])
  simpa [one_mul] using
    (mul_le_mul_of_nonneg_right hw hh : (1 : ℝ) * (Real.cos θ - Real.cos (2 * θ)) ≤
      Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)))

/-- The monotone-weight rearrangement bound: for every `θ`,
`e^{-x/2}(cos θ − cos 2θ) ≤ e^{x cos θ}(cos θ − cos 2θ)`. The integrand `cos θ − cos 2θ =
(1 − cos θ)(1 + 2 cos θ)` has the sign of `cos θ + 1/2`, and `e^{x cos θ} − e^{-x/2}` also has the
sign of `cos θ + 1/2`, so the product `(e^{x cos θ} − e^{-x/2})(cos θ − cos 2θ)` is non-negative. -/
lemma exp_cos_mul_cos_sub_cos_two_ge_exp_neg_half_mul {x : ℝ} (hx : 0 < x) (θ : ℝ) :
    Real.exp (-x / 2) * (Real.cos θ - Real.cos (2 * θ)) ≤
      Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
  by_cases hc : -(1 / 2) ≤ Real.cos θ
  · have hxcos : -x / 2 ≤ x * Real.cos θ := by
      nlinarith [mul_le_mul_of_nonneg_right hc (le_of_lt hx)]
    have hw : Real.exp (-x / 2) ≤ Real.exp (x * Real.cos θ) := Real.exp_le_exp.mpr hxcos
    have hh : 0 ≤ Real.cos θ - Real.cos (2 * θ) := by
      rw [cos_sub_cos_two_mul_eq]
      exact mul_nonneg (by linarith [Real.cos_le_one θ]) (by linarith [hc])
    exact mul_le_mul_of_nonneg_right hw hh
  · have hc' : Real.cos θ ≤ -(1 / 2) := le_of_lt (lt_of_not_ge hc)
    have hxcos' : x * Real.cos θ ≤ -x / 2 := by
      nlinarith [mul_le_mul_of_nonneg_right hc' (le_of_lt hx)]
    have hw' : Real.exp (x * Real.cos θ) ≤ Real.exp (-x / 2) := Real.exp_le_exp.mpr hxcos'
    have hh' : Real.cos θ - Real.cos (2 * θ) ≤ 0 := by
      rw [cos_sub_cos_two_mul_eq]
      exact mul_nonpos_of_nonneg_of_nonpos (by linarith [Real.cos_le_one θ]) (by linarith [hc'])
    exact mul_le_mul_of_nonpos_right hw' hh'

/-- **Strict positivity of the `I₁ − I₂` integral**: `∫₀^π e^{x cos θ}(cos θ − cos 2θ) dθ > 0` for
`x > 0`. Split at `π/2`: on `[0, π/2]` the weight `e^{x cos θ} ≥ 1` and the integrand is `≥ 0`, giving
mass `≥ 1`; on `[π/2, π]` the rearrangement bound lowers the mass by `e^{-x/2} ∫(cos θ − cos 2θ) =
−e^{-x/2}`. The total is `≥ 1 − e^{-x/2} > 0`. -/
lemma integral_exp_cos_mul_cos_sub_cos_two_pos (x : ℝ) (hx : 0 < x) :
    0 < ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
  have hcont : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ))) := by
    fun_prop
  have hsplit : ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) =
      (∫ θ in (0 : ℝ)..(Real.pi / 2), Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ))) +
        (∫ θ in (Real.pi / 2)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ))) := by
    rw [intervalIntegral.integral_add_adjacent_intervals]
    · exact hcont.intervalIntegrable (0 : ℝ) (Real.pi / 2)
    · exact hcont.intervalIntegrable (Real.pi / 2) Real.pi
  have hfirst : 1 ≤ ∫ θ in (0 : ℝ)..(Real.pi / 2), Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
    have hmono : (∫ θ in (0 : ℝ)..(Real.pi / 2), (Real.cos θ - Real.cos (2 * θ))) ≤
        ∫ θ in (0 : ℝ)..(Real.pi / 2), Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
      refine intervalIntegral.integral_mono_on (by linarith [Real.pi_pos]) ?_ ?_ ?_
      · exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos θ - Real.cos (2 * θ))).intervalIntegrable (0 : ℝ) (Real.pi / 2)
      · exact hcont.intervalIntegrable (0 : ℝ) (Real.pi / 2)
      · intro θ hθ
        have hcos : 0 ≤ Real.cos θ :=
          Real.cos_nonneg_of_mem_Icc ⟨by linarith [hθ.1, Real.pi_pos], hθ.2⟩
        exact exp_cos_mul_cos_sub_cos_two_ge_self_of_cos_nonneg hx hcos
    rwa [integral_cos_sub_cos_two_on_pi_div_two] at hmono
  have hsecond : Real.exp (-x / 2) * (-1) ≤
      ∫ θ in (Real.pi / 2)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
    have hmono : (∫ θ in (Real.pi / 2)..Real.pi, Real.exp (-x / 2) * (Real.cos θ - Real.cos (2 * θ))) ≤
        ∫ θ in (Real.pi / 2)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
      refine intervalIntegral.integral_mono_on (by linarith [Real.pi_pos]) ?_ ?_ ?_
      · exact (by fun_prop : Continuous (fun θ : ℝ => Real.exp (-x / 2) * (Real.cos θ - Real.cos (2 * θ)))).intervalIntegrable (Real.pi / 2) Real.pi
      · exact hcont.intervalIntegrable (Real.pi / 2) Real.pi
      · intro θ hθ
        exact exp_cos_mul_cos_sub_cos_two_ge_exp_neg_half_mul hx θ
    have hmono' : Real.exp (-x / 2) * (∫ θ in (Real.pi / 2)..Real.pi, (Real.cos θ - Real.cos (2 * θ))) ≤
        ∫ θ in (Real.pi / 2)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
      rw [intervalIntegral.integral_const_mul] at hmono
      simpa using hmono
    rw [integral_cos_sub_cos_two_on_pi_div_two_pi] at hmono'
    simpa using hmono'
  rw [hsplit]
  have hlow : 0 < 1 + Real.exp (-x / 2) * (-1) := by
    have hneg : -x / 2 < 0 := by linarith [hx]
    have hlt : Real.exp (-x / 2) < 1 := by
      simpa using (Real.exp_lt_exp.mpr hneg : Real.exp (-x / 2) < Real.exp 0)
    nlinarith
  nlinarith [hfirst, hsecond, hlow]

/-- **`I₂(x) < I₁(x)` for `x > 0`** — the modified Bessel functions decrease in order. From the
Jacobi–Anger integrals `I₁ = (1/π)∫e^{x cos θ}cos θ` and `I₂ = (1/π)∫e^{x cos θ}cos(2θ)`, the
difference is `(1/π)∫e^{x cos θ}(cos θ − cos 2θ)`, which is strictly positive by
`integral_exp_cos_mul_cos_sub_cos_two_pos`. -/
lemma besselI2_lt_besselI1 {x : ℝ} (hx : 0 < x) : besselI 2 x < besselI 1 x := by
  have hx0 : 0 ≤ x := le_of_lt hx
  have hI1 := besselI_one_eq_integral x hx0
  have hI2 := besselI_two_eq_integral x hx0
  have hsub : besselI 1 x - besselI 2 x =
      (1 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) := by
    rw [hI1, hI2]
    rw [← mul_sub]
    rw [← intervalIntegral.integral_sub]
    · congr 1
      exact intervalIntegral.integral_congr (fun θ _ => by ring)
    · exact (by fun_prop : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos θ)).intervalIntegrable (0 : ℝ) Real.pi
    · exact (by fun_prop : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos (2 * θ))).intervalIntegrable (0 : ℝ) Real.pi
  have hpos : 0 < ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * (Real.cos θ - Real.cos (2 * θ)) :=
    integral_exp_cos_mul_cos_sub_cos_two_pos x hx
  have hpi : 0 < (1 / Real.pi : ℝ) := div_pos (by norm_num) Real.pi_pos
  have hmain : 0 < besselI 1 x - besselI 2 x := by
    rw [hsub]
    exact mul_pos hpi hpos
  linarith

end QM
