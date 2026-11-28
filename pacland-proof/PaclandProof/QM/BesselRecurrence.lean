import Mathlib
import PaclandProof.QM.Bessel
import PaclandProof.QM.FullLattice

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
weak-coupling (β > 2) half needs the Bessel asymptotics (the open Clay step). -/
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

/-- **The SU(2) Weyl integral of the heat kernel**: `∫₀^π e^(x·cos θ)·sin²θ dθ = π·I₁(x)/x` (for `x > 0`).
This is the RG step's core identity — the block-spin average of the SU(2) weight at the trivial connection.
Derivation: `sin²θ = (1 − cos 2θ)/2`, so the integral is `(1/2)(∫ e^(x·cos) − ∫ e^(x·cos)·cos 2θ) =
(1/2)(π·I₀ − π·I₂)` (`integral_exp_cos_eq_pi_mul_besselI_zero`, `besselI_two_eq_integral`), and the recurrence
`I₀ − I₂ = 2I₁/x` gives `π·I₁/x`. -/
theorem su2_weyl_integral_heat_kernel (x : ℝ) (hx : 0 < x) :
    ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * (Real.sin θ)^2 = Real.pi * besselI 1 x / x := by
  have hx' : 0 ≤ x := le_of_lt hx
  have hI0 := integral_exp_cos_eq_pi_mul_besselI_zero x hx'
  have hI2 := besselI_two_eq_integral x hx'
  have hI2int : ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos (2 * θ) = Real.pi * besselI 2 x := by
    have h := congrArg (fun t : ℝ => Real.pi * t) hI2
    field_simp [ne_of_gt Real.pi_pos] at h
    exact h.symm
  have hsin2 : ∀ θ : ℝ, (Real.sin θ)^2 = (1 - Real.cos (2 * θ)) / 2 := by
    intro θ
    rw [Real.sin_sq_eq_half_sub]
    ring_nf
  have hmain : ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * (Real.sin θ)^2
      = (Real.pi * besselI 0 x - Real.pi * besselI 2 x) / 2 := by
    have hcongr : (fun θ : ℝ => Real.exp (x * Real.cos θ) * (Real.sin θ)^2)
        = fun θ : ℝ => (Real.exp (x * Real.cos θ) - Real.exp (x * Real.cos θ) * Real.cos (2 * θ)) / 2 := by
      funext θ
      rw [hsin2 θ]
      ring
    rw [hcongr]
    rw [intervalIntegral.integral_div]
    rw [intervalIntegral.integral_sub]
    · rw [hI0, hI2int]
    · exact (by continuity : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ))).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos (2 * θ))).intervalIntegrable 0 Real.pi
  rw [hmain]
  have hfactor : (Real.pi * besselI 0 x - Real.pi * besselI 2 x) / 2 = Real.pi * (besselI 0 x - besselI 2 x) / 2 := by ring
  rw [hfactor]
  rw [bessel_recurrence hx]
  field_simp [ne_of_gt hx]
  ring

/-- **The RG step's partition function is bounded below by `1`**: `1 ≤ 2·I₁(β)/β` for `β > 0`. The block-spin
average at the trivial connection is `π·I₁(β)/β` (`su2_weyl_integral_heat_kernel`), and its normalization by the
Weyl measure `π/2` gives the RG step's partition function `2·I₁(β)/β`, which is `≥ 1` by the leading-term bound
`β/2 ≤ I₁(β)` (`besselI_one_ge_half_mul`). So the block-spin RG step does not shrink the measure below unit mass. -/
theorem blockSpin_partition_ge_one (β : ℝ) (hβ : 0 < β) :
    1 ≤ 2 * besselI 1 β / β := by
  have hlb : β / 2 ≤ besselI 1 β := besselI_one_ge_half_mul β (le_of_lt hβ)
  rw [le_div_iff₀ hβ]
  nlinarith [hlb]

/-- **The `cos(2θ)` Weyl moment**: `∫₀^π cos(2θ)·sin²θ dθ = −π/4`. Building block of the block-spin average's
character convolution: `sin²θ = (1 − cos 2θ)/2` makes the moment `(1/2)(∫ cos 2θ − ∫ cos² 2θ) = (1/2)(0 − π/2)`. -/
theorem su2_cos_two_moment :
    ∫ θ in (0 : ℝ)..Real.pi, Real.cos (2 * θ) * (Real.sin θ)^2 = -(Real.pi / 4) := by
  have hsin2 : ∀ θ : ℝ, (Real.sin θ)^2 = (1 - Real.cos (2 * θ)) / 2 := by
    intro θ
    rw [Real.sin_sq_eq_half_sub]
    ring_nf
  have hcongr : (fun θ : ℝ => Real.cos (2 * θ) * (Real.sin θ)^2)
      = fun θ : ℝ => (Real.cos (2 * θ) - Real.cos (2 * θ) ^ 2) / 2 := by
    funext θ
    rw [hsin2 θ]
    ring
  have hcos2 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (2 * θ) = 0 := by
    rw [intervalIntegral.integral_congr (fun θ _ => by rw [show 2 * θ = ((2 : ℕ) : ℝ) * θ by norm_num])]
    exact integral_cos_of_ne_zero (by norm_num : (2 : ℕ) ≠ 0)
  have hcos2sq : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (2 * θ) ^ 2 = Real.pi / 2 := by
    have hcos2sq_form : ∀ θ : ℝ, Real.cos (2 * θ) ^ 2 = (1 + Real.cos (4 * θ)) / 2 := by
      intro θ
      rw [Real.cos_sq_eq_half_add]
      ring_nf
    rw [intervalIntegral.integral_congr (fun θ _ => hcos2sq_form θ)]
    rw [intervalIntegral.integral_div]
    rw [intervalIntegral.integral_add]
    · rw [intervalIntegral.integral_const]
      have hcos4 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (4 * θ) = 0 := by
        rw [intervalIntegral.integral_congr (fun θ _ => by rw [show 4 * θ = ((4 : ℕ) : ℝ) * θ by norm_num])]
        exact integral_cos_of_ne_zero (by norm_num : (4 : ℕ) ≠ 0)
      rw [hcos4]
      norm_num
    · exact (by continuity : Continuous (fun _ : ℝ => (1 : ℝ))).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (4 * θ))).intervalIntegrable 0 Real.pi
  rw [hcongr]
  rw [intervalIntegral.integral_div]
  rw [intervalIntegral.integral_sub]
  · rw [hcos2, hcos2sq]
    norm_num
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (2 * θ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (2 * θ) ^ 2)).intervalIntegrable 0 Real.pi

/-- **The basic sine integral**: `∫₀^π sin(n·θ) dθ = (1 − (−1)ⁿ)/n` for `n ≠ 0`. The antiderivative of
`sin(n·θ)` is `−cos(n·θ)/n` (the chain rule), so the FTC gives `(cos 0 − cos(nπ))/n = (1 − (−1)ⁿ)/n`.
Building block for the odd sine Weyl moments. -/
theorem integral_sin_nat {n : ℕ} (hn : n ≠ 0) :
    ∫ θ in (0 : ℝ)..Real.pi, Real.sin ((n : ℝ) * θ) = (1 - (-1 : ℝ) ^ n) / n := by
  let f : ℝ → ℝ := fun t => -Real.cos ((n : ℝ) * t) / (n : ℝ)
  have hderiv : ∀ θ : ℝ, HasDerivAt f (Real.sin ((n : ℝ) * θ)) θ := by
    intro θ
    have hcos : HasDerivAt (fun t : ℝ => Real.cos ((n : ℝ) * t)) (-((n : ℝ) * Real.sin ((n : ℝ) * θ))) θ := by
      simpa [mul_comm] using (Real.hasDerivAt_cos ((n : ℝ) * θ)).comp θ (hasDerivAt_const_mul (n : ℝ) θ (hasDerivAt_id θ))
    have hneg := hcos.const_mul (-(1 / (n : ℝ)))
    convert hneg using 1
    · ext t
      dsimp [f]
      ring
    · ring_nf
      rw [show (n : ℝ) ≠ 0 by exact_mod_cast hn]
      ring
  have hcont : ContinuousOn f (Set.Icc (0 : ℝ) Real.pi) := by
    exact (by continuity : Continuous f).continuousOn
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) hcont (fun θ hθ => hderiv θ)]
  dsimp [f]
  have hcos0 : Real.cos ((n : ℝ) * 0) = 1 := by norm_num
  have hcospi : Real.cos ((n : ℝ) * Real.pi) = (-1 : ℝ) ^ n := by
    rw [Real.cos_nat_mul_pi]
  rw [hcos0, hcospi]
  field_simp [show (n : ℝ) ≠ 0 by exact_mod_cast hn]
  ring

/-- **The odd sine Weyl moment**: `∫₀^π sin((2m+1)θ)·sin²θ dθ = −4/((2m+1)(2m+3)(2m−1))` for `m ≥ 1`.
Building block of the block-spin average's character convolution: `sin² = (1 − cos 2θ)/2` and the product-to-sum
`sin·cos 2θ = (sin((2m+3)θ) + sin((2m−1)θ))/2` reduce it to the basic sine integrals (`integral_sin_nat`). -/
theorem su2_sin_odd_moment {m : ℕ} (hm : 1 ≤ m) :
    ∫ θ in (0 : ℝ)..Real.pi, Real.sin ((2 * m + 1 : ℝ) * θ) * (Real.sin θ)^2
      = -4 / ((2 * m + 1 : ℝ) * (2 * m + 3) * (2 * m - 1)) := by
  have hsin2 : ∀ θ : ℝ, (Real.sin θ)^2 = (1 - Real.cos (2 * θ)) / 2 := by
    intro θ
    rw [Real.sin_sq_eq_half_sub]
    ring_nf
  have hcongr : (fun θ : ℝ => Real.sin ((2 * m + 1 : ℝ) * θ) * (Real.sin θ)^2)
      = fun θ : ℝ => (Real.sin ((2 * m + 1 : ℝ) * θ) - Real.sin ((2 * m + 1 : ℝ) * θ) * Real.cos (2 * θ)) / 2 := by
    funext θ
    rw [hsin2 θ]
    ring
  have hsin1 : ∫ θ in (0 : ℝ)..Real.pi, Real.sin ((2 * m + 1 : ℝ) * θ) = 2 / (2 * m + 1 : ℝ) := by
    have h := integral_sin_nat (n := 2 * m + 1) (by omega)
    have hneg : (-1 : ℝ) ^ (2 * m + 1) = -1 := by
      exact neg_one_pow_eq_neg_one_iff.mpr (by omega : Odd (2 * m + 1))
    simpa [hneg] using h
  have hsincos : ∫ θ in (0 : ℝ)..Real.pi, Real.sin ((2 * m + 1 : ℝ) * θ) * Real.cos (2 * θ)
      = 1 / (2 * m + 3 : ℝ) + 1 / (2 * m - 1 : ℝ) := by
    have hprod : ∀ θ : ℝ, Real.sin ((2 * m + 1 : ℝ) * θ) * Real.cos (2 * θ)
        = (Real.sin ((2 * m + 3 : ℝ) * θ) + Real.sin ((2 * m - 1 : ℝ) * θ)) / 2 := by
      intro θ
      have hsum : Real.sin ((2 * m + 1 : ℝ) * θ + 2 * θ) + Real.sin ((2 * m + 1 : ℝ) * θ - 2 * θ)
          = 2 * (Real.sin ((2 * m + 1 : ℝ) * θ) * Real.cos (2 * θ)) := by
        nlinarith [Real.sin_add ((2 * m + 1 : ℝ) * θ) (2 * θ), Real.sin_sub ((2 * m + 1 : ℝ) * θ) (2 * θ)]
      have harg1 : (2 * m + 1 : ℝ) * θ + 2 * θ = (2 * m + 3 : ℝ) * θ := by ring
      have harg2 : (2 * m + 1 : ℝ) * θ - 2 * θ = (2 * m - 1 : ℝ) * θ := by ring
      rw [harg1, harg2] at hsum
      nlinarith [hsum]
    have h3 : ∫ θ in (0 : ℝ)..Real.pi, Real.sin ((2 * m + 3 : ℝ) * θ) = 2 / (2 * m + 3 : ℝ) := by
      have h := integral_sin_nat (n := 2 * m + 3) (by omega)
      have hneg : (-1 : ℝ) ^ (2 * m + 3) = -1 := by
        exact neg_one_pow_eq_neg_one_iff.mpr (by omega : Odd (2 * m + 3))
      simpa [hneg] using h
    have h1 : ∫ θ in (0 : ℝ)..Real.pi, Real.sin ((2 * m - 1 : ℝ) * θ) = 2 / (2 * m - 1 : ℝ) := by
      have h := integral_sin_nat (n := 2 * m - 1) (by omega : 2 * m - 1 ≠ 0)
      have hneg : (-1 : ℝ) ^ (2 * m - 1) = -1 := by
        exact neg_one_pow_eq_neg_one_iff.mpr (by omega : Odd (2 * m - 1))
      simpa [hneg] using h
    rw [intervalIntegral.integral_congr (fun θ _ => hprod θ)]
    rw [intervalIntegral.integral_div]
    rw [intervalIntegral.integral_add]
    · rw [h3, h1]
      ring
    · exact (by continuity : Continuous (fun θ : ℝ => Real.sin ((2 * m + 3 : ℝ) * θ))).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => Real.sin ((2 * m - 1 : ℝ) * θ))).intervalIntegrable 0 Real.pi
  rw [hcongr]
  rw [intervalIntegral.integral_div]
  rw [intervalIntegral.integral_sub]
  · rw [hsin1, hsincos]
    field_simp [show (2 * m + 1 : ℝ) ≠ 0 by positivity, show (2 * m + 3 : ℝ) ≠ 0 by positivity, show (2 * m - 1 : ℝ) ≠ 0 by nlinarith [hm]]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => Real.sin ((2 * m + 1 : ℝ) * θ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.sin ((2 * m + 1 : ℝ) * θ) * Real.cos (2 * θ))).intervalIntegrable 0 Real.pi
/-- **The `cos(nθ)` Weyl moment vanishes for `n ≠ 0, 2`**: `∫₀^π cos(nθ)·sin²θ dθ = 0`. With `su2_cos_two_moment`
(the `n = 2` value `−π/4`), this isolates the only nonzero cos moment — the block-spin average's character
convolution has a single cosine term `−(π/2)·I₂(β)·cos(2θ₁)`. -/
theorem su2_cos_moment_ne_two {n : ℕ} (hn : n ≠ 0) (hn2 : n ≠ 2) :
    ∫ θ in (0 : ℝ)..Real.pi, Real.cos ((n : ℝ) * θ) * (Real.sin θ)^2 = 0 := by
  have hsin2 : ∀ θ : ℝ, (Real.sin θ)^2 = (1 - Real.cos (2 * θ)) / 2 := by
    intro θ
    rw [Real.sin_sq_eq_half_sub]
    ring_nf
  have hcongr : (fun θ : ℝ => Real.cos ((n : ℝ) * θ) * (Real.sin θ)^2)
      = fun θ : ℝ => (Real.cos ((n : ℝ) * θ) - Real.cos ((n : ℝ) * θ) * Real.cos (2 * θ)) / 2 := by
    funext θ
    rw [hsin2 θ]
    ring
  have hcosn : ∫ θ in (0 : ℝ)..Real.pi, Real.cos ((n : ℝ) * θ) = 0 :=
    integral_cos_of_ne_zero hn
  have hcosncos2 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos ((n : ℝ) * θ) * Real.cos (2 * θ) = 0 := by
    have hprod : ∀ θ : ℝ, Real.cos ((n : ℝ) * θ) * Real.cos (2 * θ)
        = (Real.cos (((n + 2 : ℕ) : ℝ) * θ) + Real.cos (((n - 2 : ℕ) : ℝ) * θ)) / 2 := by
      intro θ
      have hsum : Real.cos ((n : ℝ) * θ + 2 * θ) + Real.cos ((n : ℝ) * θ - 2 * θ)
          = 2 * (Real.cos ((n : ℝ) * θ) * Real.cos (2 * θ)) := by
        nlinarith [Real.cos_add ((n : ℝ) * θ) (2 * θ), Real.cos_sub ((n : ℝ) * θ) (2 * θ)]
      have harg1 : (n : ℝ) * θ + 2 * θ = ((n + 2 : ℕ) : ℝ) * θ := by
        norm_num [Nat.cast_add]; ring
      have harg2 : (n : ℝ) * θ - 2 * θ = ((n - 2 : ℕ) : ℝ) * θ := by
        norm_num [Nat.cast_sub (by omega : 2 ≤ n)]; ring
      rw [harg1, harg2] at hsum
      nlinarith [hsum]
    rw [intervalIntegral.integral_congr (fun θ _ => hprod θ)]
    rw [intervalIntegral.integral_div]
    rw [intervalIntegral.integral_add]
    · have hn2' : n + 2 ≠ 0 := by omega
      have hn0' : n - 2 ≠ 0 := by omega
      rw [integral_cos_of_ne_zero hn2', integral_cos_of_ne_zero hn0']
      norm_num
    · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (((n + 2 : ℕ) : ℝ) * θ))).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (((n - 2 : ℕ) : ℝ) * θ))).intervalIntegrable 0 Real.pi
  rw [hcongr]
  rw [intervalIntegral.integral_div]
  rw [intervalIntegral.integral_sub]
  · rw [hcosn, hcosncos2]
    norm_num
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos ((n : ℝ) * θ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos ((n : ℝ) * θ) * Real.cos (2 * θ))).intervalIntegrable 0 Real.pi

/-- **The shifted `cos(2θ₁)` projection of a cosine mode**: `∫₀^π cos((n+1)(θ₁+θ₂))·cos(2θ₁) dθ₁ =
cos((n+1)θ₂)·(π/2 if n=1 else 0) − sin((n+1)θ₂)·(1/(2(n+3))·(1−(−1)^{n+3}) + 1/(2(n−1))·(1−(−1)^{n−1}))`.
The addition formula + `integral_cos_succ_mul_cos_two` (the cos part) + the product-to-sum + `integral_sin_nat`
(the sin part). This is the termwise-integration primitive for the block-spin average's cosine projection. -/
theorem integral_cos_succ_mul_cos_two_shift (n : ℕ) (θ₂ : ℝ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, Real.cos ((n + 1 : ℝ) * (θ₁ + θ₂)) * Real.cos (2 * θ₁)
      = Real.cos ((n + 1 : ℝ) * θ₂) * (if n = 1 then Real.pi / 2 else 0)
        - Real.sin ((n + 1 : ℝ) * θ₂) * ((1 - (-1 : ℝ) ^ (n + 3)) / (2 * (n + 3)) + (1 - (-1 : ℝ) ^ (n - 1)) / (2 * (n - 1))) := by
  have hadd : ∀ θ₁ : ℝ, Real.cos ((n + 1 : ℝ) * (θ₁ + θ₂))
      = Real.cos ((n + 1 : ℝ) * θ₁) * Real.cos ((n + 1 : ℝ) * θ₂) - Real.sin ((n + 1 : ℝ) * θ₁) * Real.sin ((n + 1 : ℝ) * θ₂) := by
    intro θ₁
    rw [mul_add]
    exact Real.cos_add ((n + 1 : ℝ) * θ₁) ((n + 1 : ℝ) * θ₂)
  have hcongr : (fun θ₁ : ℝ => Real.cos ((n + 1 : ℝ) * (θ₁ + θ₂)) * Real.cos (2 * θ₁))
      = fun θ₁ : ℝ => Real.cos ((n + 1 : ℝ) * θ₁) * Real.cos ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁)
          - Real.sin ((n + 1 : ℝ) * θ₁) * Real.sin ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁) := by
    funext θ₁
    rw [hadd θ₁]
    ring
  have hcos : ∫ θ₁ in (0 : ℝ)..Real.pi, Real.cos ((n + 1 : ℝ) * θ₁) * Real.cos ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁)
      = Real.cos ((n + 1 : ℝ) * θ₂) * (if n = 1 then Real.pi / 2 else 0) := by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => by ring : ∀ θ₁, Real.cos ((n + 1 : ℝ) * θ₁) * Real.cos ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁) = Real.cos ((n + 1 : ℝ) * θ₂) * (Real.cos ((n + 1 : ℝ) * θ₁) * Real.cos (2 * θ₁)))]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_succ_mul_cos_two n]
  have hsin : ∫ θ₁ in (0 : ℝ)..Real.pi, Real.sin ((n + 1 : ℝ) * θ₁) * Real.sin ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁)
      = Real.sin ((n + 1 : ℝ) * θ₂) * ((1 - (-1 : ℝ) ^ (n + 3)) / (2 * (n + 3)) + (1 - (-1 : ℝ) ^ (n - 1)) / (2 * (n - 1))) := by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => by ring : ∀ θ₁, Real.sin ((n + 1 : ℝ) * θ₁) * Real.sin ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁) = Real.sin ((n + 1 : ℝ) * θ₂) * (Real.sin ((n + 1 : ℝ) * θ₁) * Real.cos (2 * θ₁)))]
    rw [intervalIntegral.integral_const_mul]
    -- ∫ sin((n+1)θ)cos(2θ) = 1/2(∫sin((n+3)θ) + ∫sin((n−1)θ))
    have hprod : ∀ θ : ℝ, Real.sin ((n + 1 : ℝ) * θ) * Real.cos (2 * θ)
        = (Real.sin ((n + 3 : ℝ) * θ) + Real.sin ((n - 1 : ℝ) * θ)) / 2 := by
      intro θ
      have hsum : Real.sin ((n + 1 : ℝ) * θ + 2 * θ) + Real.sin ((n + 1 : ℝ) * θ - 2 * θ)
          = 2 * (Real.sin ((n + 1 : ℝ) * θ) * Real.cos (2 * θ)) := by
        nlinarith [Real.sin_add ((n + 1 : ℝ) * θ) (2 * θ), Real.sin_sub ((n + 1 : ℝ) * θ) (2 * θ)]
      have harg1 : (n + 1 : ℝ) * θ + 2 * θ = (n + 3 : ℝ) * θ := by ring
      have harg2 : (n + 1 : ℝ) * θ - 2 * θ = ((n : ℤ) - 1 : ℝ) * θ := by norm_num; ring
      rw [harg1] at hsum
      rw [show (n + 1 : ℝ) * θ - 2 * θ = ((n : ℝ) - 1) * θ by ring] at hsum
      nlinarith [hsum]
    rw [intervalIntegral.integral_congr (fun θ _ => hprod θ)]
    rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
    · have h3 := integral_sin_nat (n := n + 3) (by omega)
      have hn1 := integral_sin_nat (n := n - 1) (by omega : n - 1 ≠ 0)
      rw [h3, hn1]
      ring
    · exact (by continuity : Continuous (fun θ : ℝ => Real.sin ((n + 3 : ℝ) * θ))).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => Real.sin (((n : ℝ) - 1) * θ))).intervalIntegrable 0 Real.pi
  rw [hcongr]
  rw [intervalIntegral.integral_sub]
  · rw [hcos, hsin]
    ring
  · exact (by continuity : Continuous (fun θ₁ : ℝ => Real.cos ((n + 1 : ℝ) * θ₁) * Real.cos ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₁ : ℝ => Real.sin ((n + 1 : ℝ) * θ₁) * Real.sin ((n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₁))).intervalIntegrable 0 Real.pi

/-- **The general Bessel factorial identity**: `1/(k!(k+n)!) − 1/((k−1)!(k+n+1)!) = (n+1)/(k!(k+n+1)!)`. The
coefficient identity behind the general recurrence `Iₙ − Iₙ₊₂ = 2(n+1)Iₙ₊₁/x`. -/
theorem bessel_factorial_identity_general (k n : ℕ) (hk : 1 ≤ k) :
    1 / ((k.factorial : ℝ) * (k + n).factorial) - 1 / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)
      = (n + 1 : ℝ) / ((k.factorial : ℝ) * (k + n + 1).factorial) := by
  have hkfac : (k.factorial : ℝ) = k * (k - 1).factorial := by
    norm_num [Nat.factorial_succ]
  have hknn : ((k + n + 1).factorial : ℝ) = (k + n + 1) * (k + n).factorial := by
    norm_num [Nat.factorial_succ]
  have hden : (k.factorial : ℝ) * (k + n + 1).factorial ≠ 0 := by positivity
  have hden2 : ((k - 1).factorial : ℝ) * (k + n + 1).factorial ≠ 0 := by positivity
  field_simp [hden, hden2]
  rw [hkfac, hknn]
  nlinarith [show (0 : ℝ) < (k - 1).factorial by positivity, show (0 : ℝ) < (k + n).factorial by positivity]

/-- **The general Bessel recurrence**: `Iₙ(x) − Iₙ₊₂(x) = (2(n+1)/x)·Iₙ₊₁(x)` for `x > 0`. The general
`I_{ν−1} − I_{ν+1} = (2ν/x)I_ν` at `ν = n+1`, via the coefficient identity `bessel_factorial_identity_general`.
This is the key identity for the SU(2) Weyl character formula. -/
theorem bessel_recurrence_general {n : ℕ} {x : ℝ} (hx : 0 < x) :
    besselI n x - besselI (n + 2) x = (2 * (n + 1 : ℝ) / x) * besselI (n + 1) x := by
  have hxne : x ≠ 0 := ne_of_gt hx
  let a : ℕ → ℝ := fun k => (x / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)
  let b : ℕ → ℝ := fun k => (x / 2) ^ (2 * k + n + 2) / ((k.factorial : ℝ) * (k + n + 2).factorial)
  have hIn : besselI n x = ∑' k, a k := by dsimp [besselI, a]
  have hIn2 : besselI (n + 2) x = ∑' k, b k := by dsimp [besselI, b]
  have ha : Summable a := by dsimp [a]; simpa using besselI_summable_of_nonneg n (le_of_lt hx)
  have hb : Summable b := by dsimp [b]; simpa using besselI_summable_of_nonneg (n + 2) (le_of_lt hx)
  rw [hIn, hIn2, ← tsum_sub]
  · -- the difference telescopes: a_k − b_k re-indexed
    have hreindex : (∑' k : ℕ, b k) = (∑' k : ℕ, (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)) := by
      -- shift b by 1: b_k = c_{k+1} where c_j = (x/2)^{2j+n}/((j−1)!(j+n+1)!)
      have hshift : (∑' k : ℕ, b k) = (∑' k : ℕ, (fun j : ℕ => (x / 2) ^ (2 * j + n) / (((j - 1).factorial : ℝ) * (j + n + 1).factorial)) (k + 1)) := by
        apply tsum_congr
        intro k
        dsimp [b]
        congr 1
        · rw [show 2 * (k + 1) + n = 2 * k + n + 2 by ring]
        · congr 1 <;> ring
      rw [hshift]
      -- re-index: sum over k of c_{k+1} = sum over j of c_j (with c_0 = 0)
      have hsum : (∑' k : ℕ, (fun j : ℕ => (x / 2) ^ (2 * j + n) / (((j - 1).factorial : ℝ) * (j + n + 1).factorial)) (k + 1))
          = (∑' k : ℕ, (if k = 0 then 0 else (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial))) := by
        rw [← tsum_eq_add_tsum_ite (b := fun k : ℕ => (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)) (0 : ℕ)]
        · apply tsum_congr
          intro k
          by_cases hk : k = 0
          · subst k; norm_num
          · simp [hk]
        · -- summable of the shifted sequence
          exact hb.comp_injective (Nat.succ_injective)
      rw [hsum]
      -- the k=0 term of the if is 0, so the sum over k is the sum over k≥1 of c_k
      have hif0 : (fun k : ℕ => if k = 0 then 0 else (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)) 0 = 0 := by simp
      -- ∑' (if k=0 then 0 else c_k) = ∑' c_k (where c_0 is the if, but it equals 0 anyway)
      rfl
    -- now: ∑' a_k − ∑' b_k = ∑' (a_k − c_k)
    rw [hreindex]
    have hsumsub : (∑' k : ℕ, a k) - (∑' k : ℕ, (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial))
        = ∑' k : ℕ, (a k - (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)) := by
      rw [← tsum_sub]
      rfl
      -- summable of the shifted sequence
      · exact hb.comp_injective (Nat.succ_injective)
    rw [hsumsub]
    -- a_k − c_k = (2(n+1)/x)·(x/2)^{2k+n+1}/(k!(k+n+1)!)
    have hterm : ∀ k, a k - (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)
        = (2 * (n + 1 : ℝ) / x) * ((x / 2) ^ (2 * k + n + 1) / ((k.factorial : ℝ) * (k + n + 1).factorial)) := by
      intro k
      dsimp [a]
      by_cases hk : k = 0
      · subst k
        norm_num
        ring
      · have hfac := bessel_factorial_identity_general k n (by omega : 1 ≤ k)
        -- a_k − c_k = (x/2)^{2k+n}·(1/(k!(k+n)!) − 1/((k−1)!(k+n+1)!))
        have hpow : (x / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)
            - (x / 2) ^ (2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)
            = (x / 2) ^ (2 * k + n) * ((n + 1 : ℝ) / ((k.factorial : ℝ) * (k + n + 1).factorial)) := by
          rw [← div_sub_div_same]
          rw [hfac]
        rw [hpow]
        -- (x/2)^{2k+n}·((n+1)/(k!(k+n+1)!)) = (2(n+1)/x)·(x/2)^{2k+n+1}/(k!(k+n+1)!)
        field_simp [hxne]
        rw [show (x / 2) ^ (2 * k + n + 1) = (x / 2) * (x / 2) ^ (2 * k + n) by rw [pow_succ]]
        ring
    simp_rw [hterm]
    -- (2(n+1)/x)·Σ (x/2)^{2k+n+1}/(k!(k+n+1)!) = (2(n+1)/x)·I_{n+1}
    rw [← tsum_mul_left]
    have hIn1 : (∑' k : ℕ, (x / 2) ^ (2 * k + n + 1) / ((k.factorial : ℝ) * (k + n + 1).factorial)) = besselI (n + 1) x := by
      dsimp [besselI]
      congr 1
      ext k
      congr 1 <;> ring
    rw [hIn1]
  · exact ha.sub hb

/-- **The general cosine orthogonality**: `∫₀^π cos((k+1)θ)·cos(nθ) dθ = π/2 if `k+1 = n` else 0`. The
product-to-sum `cos·cos = (cos(sum) + cos(diff))/2` with `integral_cos_of_ne_zero_int` (the signed difference).
This is the primitive for the general Jacobi–Anger moment `∫ e^(x·cos)·cos(n·) = π·Iₙ` and the Weyl character formula. -/
theorem integral_cos_succ_mul_cos_n (k n : ℕ) :
    ∫ θ in (0 : ℝ)..Real.pi, Real.cos ((k + 1 : ℝ) * θ) * Real.cos ((n : ℝ) * θ)
      = (if k + 1 = n then Real.pi / 2 else 0) := by
  have hprod : ∀ θ : ℝ, Real.cos ((k + 1 : ℝ) * θ) * Real.cos ((n : ℝ) * θ)
      = (Real.cos (((k + 1 + n : ℕ) : ℝ) * θ) + Real.cos (((k + 1 : ℤ) - n) * θ)) / 2 := by
    intro θ
    have hsum : Real.cos ((k + 1 : ℝ) * θ + (n : ℝ) * θ) + Real.cos ((k + 1 : ℝ) * θ - (n : ℝ) * θ)
        = 2 * (Real.cos ((k + 1 : ℝ) * θ) * Real.cos ((n : ℝ) * θ)) := by
      nlinarith [Real.cos_add ((k + 1 : ℝ) * θ) (n : ℝ) * θ, Real.cos_sub ((k + 1 : ℝ) * θ) ((n : ℝ) * θ)]
    have harg1 : (k + 1 : ℝ) * θ + (n : ℝ) * θ = ((k + 1 + n : ℕ) : ℝ) * θ := by
      norm_num [Nat.cast_add]; ring
    have harg2 : (k + 1 : ℝ) * θ - (n : ℝ) * θ = (((k + 1 : ℤ) - n) : ℝ) * θ := by
      norm_num [Int.cast_sub]; ring
    rw [harg1, harg2] at hsum
    nlinarith [hsum]
  rw [intervalIntegral.integral_congr (fun θ _ => hprod θ)]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
  · have hsumzero : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((k + 1 + n : ℕ) : ℝ) * θ) = 0 :=
      integral_cos_of_ne_zero (k + 1 + n) (by omega : k + 1 + n ≠ 0)
    have hdiff : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((k + 1 : ℤ) - n) * θ) = (if k + 1 = n then Real.pi else 0) := by
      by_cases hkn : (k : ℤ) + 1 = (n : ℤ)
      · have hkn_nat : k + 1 = n := by omega
        subst n
        rw [show (k + 1 : ℤ) - (k + 1) = 0 by omega]
        rw [intervalIntegral.integral_congr (fun θ _ => by norm_num)]
        rw [intervalIntegral.integral_const]
        norm_num
      · have hne : (k + 1 : ℤ) - n ≠ 0 := by omega
        rw [if_neg (by omega : k + 1 ≠ n)]
        simpa using integral_cos_of_ne_zero_int (k + 1 : ℤ) n hne
    rw [hsumzero, hdiff]
    by_cases hkn : k + 1 = n
    · simp [hkn]
    · simp [hkn]
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (((k + 1 + n : ℕ) : ℝ) * θ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (((k + 1 : ℤ) - n) * θ))).intervalIntegrable 0 Real.pi

/-- **The general Jacobi–Anger moment**: `besselI n x = (1/π)·∫₀^π e^(x·cos θ)·cos(nθ) dθ` for `n ≥ 1`.
Mirrors `besselI_two_eq_integral` with `cos(nθ)` and the general orthogonality `integral_cos_succ_mul_cos_n`:
the Jacobi–Anger expansion termwise-integrated against `cos(nθ)` leaves only the `k+1 = n` term
(`tsum_eq_single (n−1)`), giving `π·Iₙ`. This is the moment identity that assembles the SU(2) Weyl character formula. -/
theorem besselI_eq_integral_general {n : ℕ} (x : ℝ) (hx : 0 ≤ x) (hn : 1 ≤ n) :
    besselI n x = (1 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos ((n : ℝ) * θ) := by
  let g : ℕ → C(ℝ, ℝ) := fun k => ⟨fun θ => besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ) * Real.cos ((n : ℝ) * θ), by
    exact (continuous_const.mul (Real.continuous_cos.comp (continuous_const.mul continuous_id))).mul
      (Real.continuous_cos.comp (continuous_const.mul continuous_id))⟩
  have hg_sum : Summable (fun k => ‖(g k).restrict (⟨Set.uIcc (0 : ℝ) Real.pi, isCompact_uIcc⟩ : TopologicalSpace.Compacts ℝ)‖) := by
    refine Summable.of_nonneg_of_le (fun k => ?_) (fun k => ?_) (by simpa [Nat.succ_eq_add_one] using (besselI_summable hx).comp_injective Nat.succ_injective)
    · apply norm_nonneg
    · exact (ContinuousMap.norm_le ((g k).restrict (⟨Set.uIcc (0 : ℝ) Real.pi, isCompact_uIcc⟩ : TopologicalSpace.Compacts ℝ)) (C := besselI (k + 1) x) (besselI_nonneg (n := k + 1) hx)).mpr (fun θ => by
        dsimp [g]
        have h1 : ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)‖ ≤ besselI (k + 1) x := by
          calc ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)‖
              ≤ besselI (k + 1) x * ‖Real.cos ((k + 1 : ℝ) * θ)‖ := by
                  simpa [Real.norm_of_nonneg (besselI_nonneg (n := k + 1) hx)] using (norm_mul_le (besselI (k + 1) x) (Real.cos ((k + 1 : ℝ) * θ)))
              _ ≤ besselI (k + 1) x := by
                  rw [Real.norm_eq_abs]
                  exact (mul_le_mul_of_nonneg_left (Real.abs_cos_le_one ((k + 1 : ℝ) * θ)) (besselI_nonneg (n := k + 1) hx)).trans_eq (by ring)
        have h2 : ‖Real.cos ((n : ℝ) * θ)‖ ≤ 1 := by
          rw [Real.norm_eq_abs]
          exact Real.abs_cos_le_one ((n : ℝ) * θ)
        calc ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ) * Real.cos ((n : ℝ) * θ)‖
            = ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)‖ * ‖Real.cos ((n : ℝ) * θ)‖ := norm_mul _ _
            _ ≤ besselI (k + 1) x * 1 := mul_le_mul h1 h2 (norm_nonneg _) (besselI_nonneg (n := k + 1) hx)
            _ = besselI (k + 1) x := by ring)
  have hsumg : Summable g := by
    refine ContinuousMap.summable_of_locally_summable_norm (F := g) (fun K => ?_)
    refine Summable.of_nonneg_of_le (fun k => norm_nonneg _) (fun k => ?_) ((besselI_summable hx).comp_injective Nat.succ_injective)
    · exact (ContinuousMap.norm_le ((g k).restrict K) (C := besselI (k + 1) x) (besselI_nonneg (n := k + 1) hx)).mpr (fun θ => by
        dsimp [g]
        have h1 : ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)‖ ≤ besselI (k + 1) x := by
          calc ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)‖
              ≤ besselI (k + 1) x * ‖Real.cos ((k + 1 : ℝ) * θ)‖ := by
                  simpa [Real.norm_of_nonneg (besselI_nonneg (n := k + 1) hx)] using (norm_mul_le (besselI (k + 1) x) (Real.cos ((k + 1 : ℝ) * θ)))
              _ ≤ besselI (k + 1) x := by
                  rw [Real.norm_eq_abs]
                  exact (mul_le_mul_of_nonneg_left (Real.abs_cos_le_one ((k + 1 : ℝ) * θ)) (besselI_nonneg (n := k + 1) hx)).trans_eq (by ring)
        have h2 : ‖Real.cos ((n : ℝ) * θ)‖ ≤ 1 := by
          rw [Real.norm_eq_abs]
          exact Real.abs_cos_le_one ((n : ℝ) * θ)
        calc ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ) * Real.cos ((n : ℝ) * θ)‖
            = ‖besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)‖ * ‖Real.cos ((n : ℝ) * θ)‖ := norm_mul _ _
            _ ≤ besselI (k + 1) x * 1 := mul_le_mul h1 h2 (norm_nonneg _) (besselI_nonneg (n := k + 1) hx)
            _ = besselI (k + 1) x := by ring)
  have hgtsum : ∀ θ : ℝ, (∑' k, g k) θ = ∑' k, (g k) θ := fun θ =>
    (hsumg.hasSum.map (g := @ContinuousMap.evalCLM ℝ _ ℝ ℝ _ _ _ _ _ _ θ) (hg := (@ContinuousMap.evalCLM ℝ _ ℝ ℝ _ _ _ _ _ _ θ).cont)).tsum_eq.symm
  have hgint : IntervalIntegrable (fun θ => (2 * ∑' k : ℕ, besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)) * Real.cos ((n : ℝ) * θ)) MeasureTheory.volume (0 : ℝ) Real.pi := by
    refine ⟨?_, ?_⟩
    · refine MeasureTheory.IntegrableOn.congr_fun (((2 : ℝ) • (∑' k, g k)).continuous.intervalIntegrable (μ := MeasureTheory.volume) (0 : ℝ) Real.pi).1 ?_ measurableSet_Ioc
      intro θ hθ
      rw [ContinuousMap.smul_apply, smul_eq_mul]
      rw [hgtsum θ]
      dsimp [g]
      conv_rhs => rw [mul_assoc]
      rw [← tsum_mul_right]
    · refine MeasureTheory.IntegrableOn.congr_fun (((2 : ℝ) • (∑' k, g k)).continuous.intervalIntegrable (μ := MeasureTheory.volume) (0 : ℝ) Real.pi).2 ?_ measurableSet_Ioc
      intro θ hθ
      rw [ContinuousMap.smul_apply, smul_eq_mul]
      rw [hgtsum θ]
      dsimp [g]
      conv_rhs => rw [mul_assoc]
      rw [← tsum_mul_right]
  have hmain : (∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos ((n : ℝ) * θ)) = Real.pi * besselI n x := by
    simp_rw [jacobi_anger_real]
    simp_rw [show (∀ θ : ℝ, (besselI 0 x + 2 * ∑' k : ℕ, besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)) * Real.cos ((n : ℝ) * θ) =
        besselI 0 x * Real.cos ((n : ℝ) * θ) + (2 * ∑' k : ℕ, besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)) * Real.cos ((n : ℝ) * θ)) from fun θ => add_mul (a := besselI 0 x) (b := 2 * ∑' k : ℕ, besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)) (c := Real.cos ((n : ℝ) * θ))]
    rw [intervalIntegral.integral_add]
    · have hI0 : (∫ θ in (0 : ℝ)..Real.pi, besselI 0 x * Real.cos ((n : ℝ) * θ)) = 0 := by
        rw [intervalIntegral.integral_const_mul]
        rw [integral_cos_of_ne_zero n (by omega : n ≠ 0)]
        simp
      have htail : (∫ θ in (0 : ℝ)..Real.pi, (2 * ∑' k : ℕ, besselI (k + 1) x * Real.cos ((k + 1 : ℝ) * θ)) * Real.cos ((n : ℝ) * θ)) = Real.pi * besselI n x := by
        simp_rw [mul_assoc]
        simp_rw [← tsum_mul_right]
        change (∫ θ in (0 : ℝ)..Real.pi, (2 * ∑' k : ℕ, (g k) θ)) = Real.pi * besselI n x
        rw [intervalIntegral.integral_const_mul]
        have ht := @intervalIntegral.tsum_intervalIntegral_eq_of_summable_norm ℕ ℝ _ _ (0 : ℝ) Real.pi _ g hg_sum
        rw [← ht]
        have hterm : ∀ k : ℕ, (∫ θ in (0 : ℝ)..Real.pi, (g k) θ) = besselI (k + 1) x * (if k + 1 = n then Real.pi / 2 else 0) := by
          intro k
          dsimp [g]
          simp_rw [mul_assoc]
          rw [intervalIntegral.integral_const_mul]
          rw [integral_cos_succ_mul_cos_n k n]
        simp_rw [hterm]
        rw [tsum_eq_single (n - 1)]
        · rw [show (n - 1) + 1 = n by omega]
          rw [if_pos rfl]
          norm_num [Nat.cast_one]
          ring
        · intro b hb
          have hne : b + 1 ≠ n := by omega
          rw [if_neg hne]
          simp
      rw [hI0, htail, zero_add]
    · exact ((continuous_const : Continuous (fun _ : ℝ => besselI 0 x)).mul (Real.continuous_cos.comp (continuous_const.mul continuous_id))).intervalIntegrable (μ := MeasureTheory.volume) (0 : ℝ) Real.pi
    · exact hgint
  have hπ : Real.pi ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  rw [hmain]
  field_simp [hπ]
/-- **The SU(2) Weyl character coefficient**: `(2/π)·∫₀^π e^(x·cos θ)·sin θ·sin((n+1)θ) dθ = 2(n+1)·Iₙ₊₁(x)/x`.
The coefficient `cₙ` of the Weyl character formula `e^(x·cos θ)·sin θ = Σ cₙ·sin((n+1)θ)`: `sin θ·sin((n+1)θ) =
(cos(nθ) − cos((n+2)θ))/2` + the general Jacobi–Anger moment (`besselI_eq_integral_general`) give `cₙ = Iₙ − Iₙ₊₂`,
and `bessel_recurrence_general` turns this into `2(n+1)Iₙ₊₁/x`. This is the clean coupling-advance identity. -/
theorem weyl_character_coefficient {n : ℕ} (x : ℝ) (hx : 0 < x) (hn : 1 ≤ n) :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.sin θ * Real.sin ((n + 1 : ℝ) * θ)
      = 2 * (n + 1 : ℝ) * besselI (n + 1) x / x := by
  have hprod : ∀ θ : ℝ, Real.sin θ * Real.sin ((n + 1 : ℝ) * θ)
      = (Real.cos ((n : ℝ) * θ) - Real.cos ((n + 2 : ℝ) * θ)) / 2 := by
    intro θ
    have hsub : Real.cos (θ - (n + 1 : ℝ) * θ) - Real.cos (θ + (n + 1 : ℝ) * θ)
        = 2 * (Real.sin θ * Real.sin ((n + 1 : ℝ) * θ)) := by
      nlinarith [Real.cos_sub θ ((n + 1 : ℝ) * θ), Real.cos_add θ ((n + 1 : ℝ) * θ)]
    have harg1 : θ - (n + 1 : ℝ) * θ = -((n : ℝ) * θ) := by ring
    have harg2 : θ + (n + 1 : ℝ) * θ = (n + 2 : ℝ) * θ := by ring
    rw [harg1, harg2] at hsub
    rw [Real.cos_neg ((n : ℝ) * θ)] at hsub
    nlinarith [hsub]
  have hcongr : (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.sin θ * Real.sin ((n + 1 : ℝ) * θ))
      = fun θ : ℝ => (Real.exp (x * Real.cos θ) * Real.cos ((n : ℝ) * θ) - Real.exp (x * Real.cos θ) * Real.cos ((n + 2 : ℝ) * θ)) / 2 := by
    funext θ
    rw [hprod θ]
    ring
  have hIn : ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos ((n : ℝ) * θ) = Real.pi * besselI n x := by
    have h := besselI_eq_integral_general (n := n) x (le_of_lt hx) hn
    have hπ : Real.pi ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    field_simp [hπ] at h
    exact h.symm
  have hIn2 : ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos ((n + 2 : ℝ) * θ) = Real.pi * besselI (n + 2) x := by
    have h := besselI_eq_integral_general (n := n + 2) x (le_of_lt hx) (by omega)
    have hπ : Real.pi ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    field_simp [hπ] at h
    exact h.symm
  rw [hcongr]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_sub]
  · rw [hIn, hIn2]
    have hrec := bessel_recurrence_general (n := n) (x := x) hx
    rw [hrec]
    field_simp [ne_of_gt hx]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos ((n : ℝ) * θ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos ((n + 2 : ℝ) * θ))).intervalIntegrable 0 Real.pi

/-- **The derivative series is summable**: `Summable (fun n => (n+1)·Iₙ₊₁(x))` for `x ≥ 0`. From the recurrence
`(n+1)Iₙ₊₁ = (x/2)(Iₙ − Iₙ₊₂) ≤ (x/2)Iₙ` (since `Iₙ₊₂ ≥ 0`), so it is dominated by `(x/2)·Σ Iₙ`, which is summable
(`besselI_summable`). This is the summability hypothesis of `hasDerivAt_tsum` — the key input for the Weyl
character formula's termwise differentiation. -/
theorem besselI_mul_succ_summable (x : ℝ) (hx : 0 ≤ x) :
    Summable (fun n : ℕ => (n + 1 : ℝ) * besselI (n + 1) x) := by
  by_cases hx0 : x = 0
  · subst x
    have hzero : ∀ n, (n + 1 : ℝ) * besselI (n + 1) 0 = 0 := by
      intro n
      have hI : besselI (n + 1) 0 = 0 := by
        dsimp [besselI]
        have h : (fun m : ℕ => (0 / 2 : ℝ) ^ (2 * m + (n + 1)) / ((m.factorial : ℝ) * (m + (n + 1)).factorial)) = fun _ => 0 := by
          funext m
          rw [zero_div]
          rw [zero_pow (by omega : 2 * m + (n + 1) ≠ 0)]
          simp
        rw [h]
        exact tsum_zero
      rw [hI]
      ring
    simpa [hzero] using (summable_zero : Summable (fun _ : ℕ => (0 : ℝ)))
  · have hxpos : 0 < x := lt_of_le_of_ne hx (Ne.symm hx0)
    have hle : ∀ n, (n + 1 : ℝ) * besselI (n + 1) x ≤ (x / 2) * besselI n x := by
      intro n
      have hrec := bessel_recurrence_general (n := n) (x := x) hxpos
      have hnonneg : 0 ≤ besselI (n + 2) x := besselI_nonneg (n := n + 2) hx
      have hsub : besselI n x - besselI (n + 2) x ≤ besselI n x := by nlinarith [hnonneg]
      calc
        (n + 1 : ℝ) * besselI (n + 1) x = (x / 2) * (besselI n x - besselI (n + 2) x) := by
          rw [← hrec]
          ring
        _ ≤ (x / 2) * besselI n x := mul_le_mul_of_nonneg_left hsub (by positivity)
    exact Summable.of_nonneg_of_le (fun n => by positivity) hle ((besselI_summable hx).const_mul (x / 2))

/-- **The SU(2) Weyl character formula**: `e^(x·cos θ)·sin θ = Σₙ 2(n+1)Iₙ₊₁(x)/x · sin((n+1)θ)`. Termwise
differentiation of the Jacobi–Anger expansion (`hasDerivAt_tsum` with `besselI_mul_succ_summable`) gives
`−x·sin θ·e^(x·cos θ) = −2·Σ (n+1)Iₙ₊₁·sin((n+1)θ)`, so `sin θ·e^(x·cos θ) = (2/x)·Σ (n+1)Iₙ₊₁·sin((n+1)θ)`. This
is the symmetric (class-function) character expansion of the SU(2) heat kernel — the block-spin average's clean
coupling-advance identity. -/
theorem weyl_character_formula (x : ℝ) (hx : 0 < x) (θ : ℝ) :
    Real.exp (x * Real.cos θ) * Real.sin θ = ∑' n : ℕ, (2 * (n + 1 : ℝ) / x) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * θ) := by
  have htsum : HasDerivAt (fun z : ℝ => ∑' n : ℕ, besselI (n + 1) x * Real.cos ((n + 1 : ℝ) * z))
      (∑' n : ℕ, -((n + 1 : ℝ) * besselI (n + 1) x) * Real.sin ((n + 1 : ℝ) * z)) θ := by
    refine hasDerivAt_tsum (u := fun n => (n + 1 : ℝ) * besselI (n + 1) x) (besselI_mul_succ_summable x (le_of_lt hx)) ?_ ?_ ?_ θ
    · intro n y
      have hcos : HasDerivAt (fun z : ℝ => Real.cos ((n + 1 : ℝ) * z)) (-((n + 1 : ℝ) * Real.sin ((n + 1 : ℝ) * y))) y := by
        simpa [mul_comm] using (Real.hasDerivAt_cos ((n + 1 : ℝ) * y)).comp y (hasDerivAt_const_mul (n + 1 : ℝ) y (hasDerivAt_id y))
      exact hcos.const_mul (besselI (n + 1) x)
    · intro n y
      have hnonneg : 0 ≤ (n + 1 : ℝ) * besselI (n + 1) x := mul_nonneg (by positivity) (besselI_nonneg (n := n + 1) (le_of_lt hx))
      rw [Real.norm_eq_abs]
      have h : |-(n + 1 : ℝ) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * y)| ≤ (n + 1 : ℝ) * besselI (n + 1) x := by
        calc |-(n + 1 : ℝ) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * y)|
            = |(n + 1 : ℝ) * besselI (n + 1) x| * |Real.sin ((n + 1 : ℝ) * y)| := by rw [abs_mul, abs_neg]
            _ ≤ (n + 1 : ℝ) * besselI (n + 1) x * 1 := mul_le_mul (le_of_eq (abs_of_nonneg hnonneg)) (Real.abs_sin_le_one ((n + 1 : ℝ) * y)) (abs_nonneg _) hnonneg
            _ = (n + 1 : ℝ) * besselI (n + 1) x := by ring
      exact h
    · exact (besselI_summable (le_of_lt hx)).comp_injective Nat.succ_injective
  have hexp : HasDerivAt (fun z : ℝ => Real.exp (x * Real.cos z)) (-(x * Real.sin θ) * Real.exp (x * Real.cos θ)) θ := by
    have hcos : HasDerivAt (fun z : ℝ => x * Real.cos z) (-(x * Real.sin θ)) θ := by
      simpa [mul_comm] using (Real.hasDerivAt_cos θ).const_mul x
    exact (Real.hasDerivAt_exp (x * Real.cos θ)).comp θ hcos
  have hderivR : HasDerivAt (fun z : ℝ => besselI 0 x + 2 * ∑' n : ℕ, besselI (n + 1) x * Real.cos ((n + 1 : ℝ) * z))
      (-2 * ∑' n : ℕ, (n + 1 : ℝ) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * θ)) θ := by
    have hsum := htsum.const_mul 2
    have hconst : HasDerivAt (fun z : ℝ => besselI 0 x) 0 θ := hasDerivAt_const θ (besselI 0 x)
    have hsum' : HasDerivAt (fun z : ℝ => 2 * ∑' n : ℕ, besselI (n + 1) x * Real.cos ((n + 1 : ℝ) * z))
        (2 * ∑' n : ℕ, -((n + 1 : ℝ) * besselI (n + 1) x) * Real.sin ((n + 1 : ℝ) * z)) θ := by
      simpa using (htsum.const_mul 2)
    convert hconst.add hsum' using 1
    · ext z
      ring
    · rw [← tsum_mul_left, ← tsum_mul_left]
      congr 1
      ext n
      ring
  have hderiv_eq : -(x * Real.sin θ) * Real.exp (x * Real.cos θ) = -2 * ∑' n : ℕ, (n + 1 : ℝ) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * θ) := by
    have hfuneq : (fun z : ℝ => Real.exp (x * Real.cos z)) = fun z : ℝ => besselI 0 x + 2 * ∑' n : ℕ, besselI (n + 1) x * Real.cos ((n + 1 : ℝ) * z) := by
      funext z
      exact jacobi_anger_real x z
    exact (hexp.congr_of_eventuallyEq (Filter.Eventually.of_forall (fun z => congr_fun hfuneq z))).deriv.trans hderivR.deriv.symm
  -- -(x sin θ) e^{x cos θ} = -2∑ (n+1)I_{n+1} sin((n+1)θ)
  have hpos : x * Real.sin θ * Real.exp (x * Real.cos θ) = 2 * ∑' n : ℕ, (n + 1 : ℝ) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * θ) := by
    nlinarith [hderiv_eq]
  -- sin θ e^{x cos θ} = (2/x)∑ (n+1)I_{n+1} sin((n+1)θ) = ∑ (2(n+1)/x) I_{n+1} sin
  rw [← hpos]
  ring_nf
  rw [mul_comm (x * Real.sin θ) (Real.exp (x * Real.cos θ))]
  -- actually need: (x sin θ) e = x·(sin θ e), so sin θ e = (1/x)(x sin θ e)
  have hmain : Real.exp (x * Real.cos θ) * Real.sin θ = (2 / x) * ∑' n : ℕ, (n + 1 : ℝ) * besselI (n + 1) x * Real.sin ((n + 1 : ℝ) * θ) := by
    rw [mul_comm]
    have hxsin : x * Real.sin θ * Real.exp (x * Real.cos θ) = x * (Real.exp (x * Real.cos θ) * Real.sin θ) := by ring
    rw [hxsin] at hpos
    nlinarith [hpos]
  rw [hmain]
  rw [← tsum_mul_left]
  congr 1
  ext n
  ring

/-- **The torus-diagonal n=1 SU(2) character convolution**: `∫₀^π cos(θ_A+θ₂)·cos(θ_B+θ₂)·sin²θ₂ dθ₂ =
(π/4)·cos(θ_A−θ_B) − (π/8)·cos(θ_A+θ_B)`. This is the single-link building block of the two-plaquette block-spin
integration (the odd link's `cos` appears in two plaquettes); the `cos(θ_A+θ_B)` term is the torus-diagonal
artifact that the full SU(2) φ-integration cancels. -/
theorem su2_char_conv_one (θ_A θ_B : ℝ) :
    ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (θ_A + θ₂) * Real.cos (θ_B + θ₂) * (Real.sin θ₂)^2
      = (Real.pi / 4) * Real.cos (θ_A - θ_B) - (Real.pi / 8) * Real.cos (θ_A + θ_B) := by
  have hprod : ∀ θ₂ : ℝ, Real.cos (θ_A + θ₂) * Real.cos (θ_B + θ₂)
      = (Real.cos (θ_A - θ_B) + Real.cos (θ_A + θ_B + 2 * θ₂)) / 2 := by
    intro θ₂
    have hsum : Real.cos ((θ_A + θ₂) + (θ_B + θ₂)) + Real.cos ((θ_A + θ₂) - (θ_B + θ₂))
        = 2 * (Real.cos (θ_A + θ₂) * Real.cos (θ_B + θ₂)) := by
      nlinarith [Real.cos_add (θ_A + θ₂) (θ_B + θ₂), Real.cos_sub (θ_A + θ₂) (θ_B + θ₂)]
    have harg1 : (θ_A + θ₂) + (θ_B + θ₂) = θ_A + θ_B + 2 * θ₂ := by ring
    have harg2 : (θ_A + θ₂) - (θ_B + θ₂) = θ_A - θ_B := by ring
    rw [harg1, harg2] at hsum
    nlinarith [hsum]
  have hcongr : (fun θ₂ : ℝ => Real.cos (θ_A + θ₂) * Real.cos (θ_B + θ₂) * (Real.sin θ₂)^2)
      = fun θ₂ : ℝ => (Real.cos (θ_A - θ_B) + Real.cos (θ_A + θ_B + 2 * θ₂)) / 2 * (Real.sin θ₂)^2 := by
    funext θ₂
    rw [hprod θ₂]
  rw [hcongr]
  rw [intervalIntegral.integral_congr (fun θ₂ _ => by ring : ∀ θ₂, (Real.cos (θ_A - θ_B) + Real.cos (θ_A + θ_B + 2 * θ₂)) / 2 * (Real.sin θ₂)^2 = (Real.cos (θ_A - θ_B) * (Real.sin θ₂)^2 + Real.cos (θ_A + θ_B + 2 * θ₂) * (Real.sin θ₂)^2) / 2)]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
  · have hconst : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (θ_A - θ_B) * (Real.sin θ₂)^2 = Real.cos (θ_A - θ_B) * (Real.pi / 2) := by
      rw [intervalIntegral.integral_const_mul]
      have hnorm : ∫ θ₂ in (0 : ℝ)..Real.pi, (Real.sin θ₂)^2 = Real.pi / 2 := by
        simpa using su2_character_orthogonality_diag (n := 0)
      rw [hnorm]
    have hcos2 : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (θ_A + θ_B + 2 * θ₂) * (Real.sin θ₂)^2
        = Real.cos (θ_A + θ_B) * (-(Real.pi / 4)) := by
      have hdecomp : ∀ θ₂, Real.cos (θ_A + θ_B + 2 * θ₂) = Real.cos (θ_A + θ_B) * Real.cos (2 * θ₂) - Real.sin (θ_A + θ_B) * Real.sin (2 * θ₂) := by
        intro θ₂
        exact Real.cos_add (θ_A + θ_B) (2 * θ₂)
      rw [intervalIntegral.integral_congr (fun θ₂ _ => hdecomp θ₂)]
      rw [intervalIntegral.integral_congr (fun θ₂ _ => by ring : ∀ θ₂, (Real.cos (θ_A + θ_B) * Real.cos (2 * θ₂) - Real.sin (θ_A + θ_B) * Real.sin (2 * θ₂)) * (Real.sin θ₂)^2 = Real.cos (θ_A + θ_B) * (Real.cos (2 * θ₂) * (Real.sin θ₂)^2) - Real.sin (θ_A + θ_B) * (Real.sin (2 * θ₂) * (Real.sin θ₂)^2))]
      rw [intervalIntegral.integral_sub]
      · rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
        rw [su2_cos_two_moment]
        have hsin2 : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * θ₂) * (Real.sin θ₂)^2 = 0 := by
          -- ∫ sin(2θ) sin²θ = 0 (n=2 even)
          have hprod2 : ∀ θ₂, Real.sin (2 * θ₂) * (Real.sin θ₂)^2 = (Real.sin (2 * θ₂) - Real.sin (2 * θ₂) * Real.cos (2 * θ₂)) / 2 := by
            intro θ₂
            rw [Real.sin_sq_eq_half_sub]
            ring_nf
          rw [intervalIntegral.integral_congr (fun θ₂ _ => hprod2 θ₂)]
          rw [intervalIntegral.integral_div, intervalIntegral.integral_sub]
          · have hsin : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * θ₂) = 0 := by
              simpa using integral_sin_nat (n := 2) (by norm_num)
            have hsincos : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * θ₂) * Real.cos (2 * θ₂) = 0 := by
              rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.sin_mul_cos_eq_half_sin_two_mul])]
              -- ∫ sin(4θ)/2 = 0
              rw [intervalIntegral.integral_div]
              have h4 : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (4 * θ₂) = 0 := by
                simpa using integral_sin_nat (n := 4) (by norm_num)
              rw [h4]; norm_num
            rw [hsin, hsincos]; norm_num
          · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (2 * θ₂))).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (2 * θ₂) * Real.cos (2 * θ₂))).intervalIntegrable 0 Real.pi
        rw [hsin2]
        ring
      · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (θ_A + θ_B) * (Real.cos (2 * θ₂) * (Real.sin θ₂)^2))).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (θ_A + θ_B) * (Real.sin (2 * θ₂) * (Real.sin θ₂)^2))).intervalIntegrable 0 Real.pi
    rw [hconst, hcos2]
    ring
  · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (θ_A - θ_B) * (Real.sin θ₂)^2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (θ_A + θ_B + 2 * θ₂) * (Real.sin θ₂)^2)).intervalIntegrable 0 Real.pi

/-- **The φ-angle cosine orthogonality**: `∫₀^{2π} cos(φ−φ_A)·cos(φ−φ_B) dφ = π·cos(φ_A−φ_B)`. The product-to-sum
`cos·cos = (cos(φ_A−φ_B) + cos(2φ−φ_A−φ_B))/2`, the constant integrates to `2π·cos(φ_A−φ_B)` and the full-period
cosine vanishes. This is the φ-integration primitive for the full SU(2) character convolution (which cancels the
torus-diagonal artifact). -/
theorem cos_phi_orthogonality (φ_A φ_B : ℝ) :
    ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos (φ - φ_A) * Real.cos (φ - φ_B) = Real.pi * Real.cos (φ_A - φ_B) := by
  have hprod : ∀ φ : ℝ, Real.cos (φ - φ_A) * Real.cos (φ - φ_B)
      = (Real.cos (φ_A - φ_B) + Real.cos (2 * φ - φ_A - φ_B)) / 2 := by
    intro φ
    have hsum : Real.cos ((φ - φ_A) + (φ - φ_B)) + Real.cos ((φ - φ_A) - (φ - φ_B))
        = 2 * (Real.cos (φ - φ_A) * Real.cos (φ - φ_B)) := by
      nlinarith [Real.cos_add (φ - φ_A) (φ - φ_B), Real.cos_sub (φ - φ_A) (φ - φ_B)]
    have harg1 : (φ - φ_A) + (φ - φ_B) = 2 * φ - φ_A - φ_B := by ring
    have harg2 : (φ - φ_A) - (φ - φ_B) = φ_B - φ_A := by ring
    rw [harg1, harg2] at hsum
    rw [Real.cos_neg (φ_A - φ_B)] at hsum
    have hneg : φ_B - φ_A = -(φ_A - φ_B) := by ring
    rw [hneg, Real.cos_neg] at hsum
    nlinarith [hsum]
  rw [intervalIntegral.integral_congr (fun φ _ => hprod φ)]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
  · have hconst : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos (φ_A - φ_B) = 2 * Real.pi * Real.cos (φ_A - φ_B) := by
      rw [intervalIntegral.integral_const]
      ring
    have hcos2 : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * φ - φ_A - φ_B) = 0 := by
      -- full-period cosine: antiderivative sin(2φ−φ_A−φ_B)/2
      have hderiv : ∀ φ : ℝ, HasDerivAt (fun t : ℝ => Real.sin (2 * t - φ_A - φ_B) / 2) (Real.cos (2 * φ - φ_A - φ_B)) φ := by
        intro φ
        have hsin : HasDerivAt (fun t : ℝ => Real.sin (2 * t - φ_A - φ_B)) (2 * Real.cos (2 * φ - φ_A - φ_B)) φ := by
          have hlin : HasDerivAt (fun t : ℝ => 2 * t - φ_A - φ_B) 2 φ := by
            simpa using ((hasDerivAt_const_mul 2 φ (hasDerivAt_id φ)).sub (hasDerivAt_const φ (φ_A + φ_B)))
          exact (Real.hasDerivAt_sin (2 * φ - φ_A - φ_B)).comp φ hlin
        simpa using hsin.const_mul (1 / 2)
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity) (fun φ hφ => hderiv φ)]
      have hπ : Real.sin (2 * (2 * Real.pi) - φ_A - φ_B) = Real.sin (2 * 0 - φ_A - φ_B) := by
        -- sin(4π − c) = sin(−c), since sin is 2π-periodic
        rw [show 2 * (2 * Real.pi) - φ_A - φ_B = (-φ_A - φ_B) + 4 * Real.pi by ring]
        rw [Real.sin_add_int_mul_two_pi 2]
        rw [show 2 * 0 - φ_A - φ_B = -φ_A - φ_B by ring]
      field_simp
      ring_nf
      exact sub_eq_zero.mpr (congrArg (fun x => x / 2) hπ)
    rw [hconst, hcos2]
    field_simp [show (2 : ℝ) ≠ 0 by norm_num]
    ring
  · exact (by continuity : Continuous (fun _ : ℝ => Real.cos (φ_A - φ_B))).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => Real.cos (2 * φ - φ_A - φ_B))).intervalIntegrable 0 (2 * Real.pi)

/-- **The SU(2) pseudoreality scalar**: `(2/π)·∫₀^π cos(2θ)·sin²θ dθ = −1/2`. This is the coefficient of the
SU(2) identity `∫ V² dV = −I/2` (the fundamental rep's pseudoreality), since `Tr(V²) = 2cos(2θ)` and
`∫ Tr(V²) dV = (2/π)∫ 2cos(2θ)sin²θ = −1`. The key ingredient for the n=1 character convolution
`∫ χ₁(U₂A)χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2`. -/
theorem su2_pseudoreality_scalar :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.cos (2 * θ) * (Real.sin θ)^2 = -(1 / 2) := by
  rw [su2_cos_two_moment]
  field_simp [Real.pi_ne_zero]
  ring

/-- **The trace form of the SU(2) pseudoreality**: `∫ Tr(V²) dV = −1` — the normalized Weyl integral of
`Tr(V²) = 2cos(2θ)` is `(2/π)·2·∫₀^π cos(2θ)sin²θ = −1`. The scalar half of `∫ V² dV = −I/2` (the Schur lemma
then gives the matrix form from this trace). -/
theorem su2_trace_sq_weyl_eq_neg_one :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, (2 * Real.cos (2 * θ)) * (Real.sin θ)^2 = -1 := by
  rw [su2_cos_two_moment]
  field_simp [Real.pi_ne_zero]
  ring

/-- **The scalar `∫ Tr(U₂) = 0`** (the `∫ U₂ dU₂ = 0` orthogonality's trace form): `(2/π)·∫₀^π cos θ·sin²θ = 0`.
`Tr(U₂) = 2cos θ`, and the `cos θ` Weyl moment vanishes (`su2_cos_moment_ne_two n=1`). The scalar half of the
Haar orthogonality `∫ U₂ dU₂ = 0` (the Schur lemma then gives the matrix form). -/
theorem su2_trace_weyl_eq_zero :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.cos θ * (Real.sin θ)^2 = 0 := by
  rw [su2_cos_moment_ne_two (n := 1) (by norm_num) (by norm_num)]
  norm_num

/-- **The S³ moment `∫ x₀² = 1/4` in the Weyl form**: `(2/π)·∫₀^π cos²θ·sin²θ dθ = 1/4`. Via the product-to-sum
`cos²·sin² = (1−cos(4θ))/8` and `∫ cos(4θ) = 0`. The key S³ moment that (with `∫ x₀xᵢ = 0`) gives the matrix
pseudoreality `∫ V² dV = −I/2`. -/
theorem su2_cos_sq_weyl_moment :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^2 * (Real.sin θ)^2 = 1 / 4 := by
  have hprod : ∀ θ : ℝ, (Real.cos θ)^2 * (Real.sin θ)^2 = (1 - Real.cos (4 * θ)) / 8 := by
    intro θ
    rw [Real.cos_sq_eq_half_add, Real.sin_sq_eq_half_sub]
    rw [show 4 * θ = 2 * (2 * θ) by ring]
    rw [Real.cos_two_mul]
    ring
  rw [intervalIntegral.integral_congr (fun θ _ => hprod θ)]
  rw [intervalIntegral.integral_div]
  rw [intervalIntegral.integral_const, intervalIntegral.integral_sub]
  · have hcos4 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (4 * θ) = 0 := by
      simpa using integral_cos_of_ne_zero (n := 4) (by norm_num)
    rw [hcos4]
    field_simp [Real.pi_ne_zero]
    ring
  · exact (by continuity : Continuous (fun _ : ℝ => (1 : ℝ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (4 * θ))).intervalIntegrable 0 Real.pi

/-- **The full-period cosine integral**: `∫₀^{2π} cos φ dφ = 0` (the φ-integration primitive for the S³ odd
moment `∫ x₀xᵢ = 0`, which kills the trace-zero part of the quaternion square). -/
theorem integral_cos_full_period_zero : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos φ = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
    (fun φ _ => Real.hasDerivAt_sin φ)]
  rw [Real.sin_periodic 1]
  ring

/-- **The full-period sine integral**: `∫₀^{2π} sin φ dφ = 0` (the φ-integration primitive for the S³ odd
moment `∫ x₀xᵢ = 0`). -/
theorem integral_sin_full_period_zero : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.sin φ = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
    (fun φ _ => (Real.hasDerivAt_cos φ).neg)]
  rw [Real.cos_periodic 1]
  ring

/-- **The θ₂ odd moment**: `∫₀^π cos θ·sin θ dθ = 0` (the odd-function FTC `[sin²θ/2]₀^π`). The θ₂-direction
primitive for the S³ odd moment `∫ x₀xᵢ = 0` (which kills the trace-zero part `2ix₀(x⃗·σ⃗)` of the quaternion
square). -/
theorem integral_cos_mul_sin_zero : ∫ θ in (0 : ℝ)..Real.pi, Real.cos θ * Real.sin θ = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) (by continuity)
    (fun θ _ => by
      -- d/dθ (sin²θ/2) = cos θ · sin θ
      have h : HasDerivAt (fun t : ℝ => (Real.sin t)^2 / 2) (Real.cos θ * Real.sin θ) θ := by
        have hsin : HasDerivAt (fun t : ℝ => (Real.sin t)^2) (2 * Real.sin θ * Real.cos θ) θ := by
          simpa [pow_two] using (Real.hasDerivAt_sin θ).mul (Real.hasDerivAt_sin θ)
        simpa [pow_two, mul_assoc, mul_comm, mul_left_comm] using hsin.const_mul (1 / 2)
      exact h)]
  rw [Real.sin_pi, Real.sin_zero]
  ring

/-- **The scalar part of the pseudoreality**: `(2/π)·∫₀^π (cos²θ − sin²θ)·sin²θ dθ = −1/2` — the Weyl integral of
the quaternion square's scalar coefficient `x₀²−|x⃗|² = cos²θ−sin²θ = cos(2θ)`. This is the scalar coefficient of
`∫ V² dV = −I/2` (the trace-zero part integrates to zero via the odd moments). -/
theorem su2_sq_scalar_weyl :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, ((Real.cos θ)^2 - (Real.sin θ)^2) * (Real.sin θ)^2 = -(1 / 2) := by
  rw [intervalIntegral.integral_congr (fun θ _ => by rw [Real.cos_sq_sub_sin_sq])]
  rw [su2_cos_two_moment]
  field_simp [Real.pi_ne_zero]
  ring

/-- **The S² area factor**: `∫₀^π sin θ dθ = 2` — the θ₂-direction normalization in the S³ spherical-coordinate
round measure `dV = (2/π)·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ`. -/
theorem integral_sin_eq_two : ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ = 2 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) (by continuity)
    (fun θ _ => (Real.hasDerivAt_cos θ).neg)]
  rw [Real.cos_pi, Real.cos_zero]
  norm_num

/-- **The S² direction moment `∫ u₁ = 0`**: the u₁ = cos θ₂ direction function integrates to zero over S² (the
θ₂ odd moment `∫ cos θ·sin θ = 0`, times the φ-period). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`. -/
theorem su2_direction_moment_u1 : ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi, Real.cos θ * Real.sin θ = 0 := by
  rw [intervalIntegral.integral_congr (fun φ _ => integral_cos_mul_sin_zero)]
  simp

/-- **The S² direction moment `∫ u₂ = 0`**: the u₂ = sin θ₂·cos φ direction function integrates to zero (the
full-period cos φ). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`. -/
theorem su2_direction_moment_u2 : ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^2 * Real.cos φ = 0 := by
  rw [intervalIntegral.integral_congr (fun φ _ => by rw [intervalIntegral.integral_const_mul]; simp)]
  rw [intervalIntegral.integral_congr (fun φ _ => by rw [integral_cos_full_period_zero]; norm_num)]
  simp

/-- **The S² direction moment `∫ u₃ = 0`**: the u₃ = sin θ₂·sin φ direction function integrates to zero (the
full-period sin φ). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`. -/
theorem su2_direction_moment_u3 : ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^2 * Real.sin φ = 0 := by
  rw [intervalIntegral.integral_congr (fun φ _ => by rw [intervalIntegral.integral_const_mul]; simp)]
  rw [intervalIntegral.integral_congr (fun φ _ => by rw [integral_sin_full_period_zero]; norm_num)]
  simp

/-- **The scalar part of the pseudoreality (nested)**: `∫₀^π∫₀^π∫₀^{2π} (cos²θ₁−sin²θ₁)·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ = −π²`.
The θ₁ Weyl moment `−π/4` (`su2_sq_scalar_weyl`) × the θ₂ factor `2` (`integral_sin_eq_two`) × the φ factor `2π`.
The scalar coefficient of the unnormalized matrix pseudoreality `∫ V² = −π²·I` (normalized: `−I/2`). -/
theorem su2_sq_scalar_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Real.cos θ₁)^2 - (Real.sin θ₁)^2) * (Real.sin θ₁)^2 * Real.sin θ₂ = -Real.pi ^ 2 := by
  -- the φ-integral is constant: ∫_0^{2π} dφ = 2π
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ((Real.cos θ₁)^2 - (Real.sin θ₁)^2) * (Real.sin θ₁)^2 * Real.sin θ₂
        = ((Real.cos θ₁)^2 - (Real.sin θ₁)^2) * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) := by
    intro θ₁ θ₂
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_const]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  -- ∫ θ₂, (cos²−sin²)sin² sin θ₂ · 2π = (cos²−sin²)sin² · 2π · 2
  have hθ₂ : ∀ θ₁, ∫ θ₂ in (0 : ℝ)..Real.pi,
      ((Real.cos θ₁)^2 - (Real.sin θ₁)^2) * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi)
        = ((Real.cos θ₁)^2 - (Real.sin θ₁)^2) * (Real.sin θ₁)^2 * (4 * Real.pi) := by
    intro θ₁
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_eq_two]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => hθ₂ θ₁)]
  -- ∫ θ₁, (cos²−sin²)sin² · 4π = 4π · (−π/4) = −π²
  rw [intervalIntegral.integral_const_mul]
  rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ((Real.cos θ₁)^2 - (Real.sin θ₁)^2) * (Real.sin θ₁)^2 = -(Real.pi / 4) by
    -- (2/π)∫ = −1/2, so ∫ = −π/4
    have h := su2_sq_scalar_weyl
    -- h : (2/π) · ∫ = −1/2
    field_simp at h
    linarith]
  ring

/-- **The trace-zero odd moment (u₁, nested)**: `∫∫∫ cos θ₁·sin θ₁·cos θ₂·sin²θ₁·sin θ₂ = 0` — the θ₂ odd moment
kills the u₁ direction of the quaternion square's trace-zero part. -/
theorem su2_odd_moment_u1_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.sin θ₁ * Real.cos θ₂ * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      Real.cos θ₁ * Real.sin θ₁ * Real.cos θ₂ * (Real.sin θ₁)^2 * Real.sin θ₂
        = Real.cos θ₁ * Real.sin θ₁ * Real.cos θ₂ * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) := by
    intro θ₁ θ₂
    rw [intervalIntegral.integral_const]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  have hθ₂ : ∀ θ₁, ∫ θ₂ in (0 : ℝ)..Real.pi,
      Real.cos θ₁ * Real.sin θ₁ * Real.cos θ₂ * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) = 0 := by
    intro θ₁
    rw [intervalIntegral.integral_const_mul]
    rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos θ₂ * Real.sin θ₂ = 0 by exact integral_cos_mul_sin_zero]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => hθ₂ θ₁)]
  simp

/-- **The trace-zero odd moment (u₂, nested)**: `∫∫∫ cos θ₁·sin θ₁·sin θ₂·cos φ·sin²θ₁·sin θ₂ = 0` — the full-period
cos φ kills the u₂ direction. -/
theorem su2_odd_moment_u2_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.sin θ₁ * Real.sin θ₂ * Real.cos φ * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      Real.cos θ₁ * Real.sin θ₁ * Real.sin θ₂ * Real.cos φ * (Real.sin θ₁)^2 * Real.sin θ₂
        = Real.cos θ₁ * Real.sin θ₁ * (Real.sin θ₂)^2 * (Real.sin θ₁)^2 * ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos φ := by
    intro θ₁ θ₂
    rw [intervalIntegral.integral_const_mul]
    ring_nf
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [integral_cos_full_period_zero]; simp))]
  simp

/-- **The trace-zero odd moment (u₃, nested)**: `∫∫∫ cos θ₁·sin θ₁·sin θ₂·sin φ·sin²θ₁·sin θ₂ = 0` — the full-period
sin φ kills the u₃ direction. -/
theorem su2_odd_moment_u3_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Real.cos θ₁ * Real.sin θ₁ * Real.sin θ₂ * Real.sin φ * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      Real.cos θ₁ * Real.sin θ₁ * Real.sin θ₂ * Real.sin φ * (Real.sin θ₁)^2 * Real.sin θ₂
        = Real.cos θ₁ * Real.sin θ₁ * (Real.sin θ₂)^2 * (Real.sin θ₁)^2 * ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.sin φ := by
    intro θ₁ θ₂
    rw [intervalIntegral.integral_const_mul]
    ring_nf
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by rw [integral_sin_full_period_zero]; simp))]
  simp

/-- **The φ-period helper**: `∫₀^{2π} (A + B·sin φ) dφ = A·2π` for constants `A B : ℂ` (the sin term's full-period
integral vanishes). The clean φ-level linearity for the matrix pseudoreality's entry integral. -/
theorem integral_add_const_sin_period (A B : ℂ) :
    ∫ φ in (0 : ℝ)..(2 * Real.pi), (A + B * (Real.sin φ : ℂ)) = A * (2 * Real.pi : ℂ) := by
  rw [intervalIntegral.integral_add]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_ofReal]
    rw [integral_sin_full_period_zero]
    simp
  · exact (by continuity : Continuous (fun _ : ℝ => A)).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => B * (Real.sin φ : ℂ))).intervalIntegrable 0 (2 * Real.pi)

/-- **The matrix pseudoreality's `(0,0)` entry**: `∫∫∫ (V²)₀₀·sin²θ₁·sin θ₂ = −π²`. The trace-zero u₃ term's
φ-integral vanishes (`integral_add_const_sin_period`), leaving the scalar coefficient (`su2_sq_scalar_nested`). -/
theorem su2_sphere_sq_entry_00_integral :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 0 0 * (Real.sin θ₁)^2 * Real.sin θ₂ = -(Real.pi ^ 2 : ℂ) := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ((su2SphereQuaternion θ₁ θ₂ φ)^2) 0 0 * (Real.sin θ₁)^2 * Real.sin θ₂
        = (((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) := by
    intro θ₁ θ₂
    have hpoint : ∀ φ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 0 0 * (Real.sin θ₁)^2 * Real.sin θ₂
          = ((((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)
            + ((2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.sin θ₂ : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂) * (Real.sin φ : ℂ) := by
      intro φ hφin
      rw [su2_sphere_sq_entry_00 θ₁ θ₂ φ]
      ring_nf
      simp [Complex.ofReal_mul]
      ring
    rw [intervalIntegral.integral_congr hpoint]
    rw [integral_add_const_sin_period]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_congr (fun θ₂ _ => by
      rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
      rw [integral_sin_eq_two]
      ring)]
    rw [intervalIntegral.integral_const_mul]
    rw [su2_sq_scalar_nested]
    ring)]

/-- **The φ-period helper (cosine)**: `∫₀^{2π} (A + B·cos φ) dφ = A·2π` for `A B : ℂ`. -/
theorem integral_add_const_cos_period (A B : ℂ) :
    ∫ φ in (0 : ℝ)..(2 * Real.pi), (A + B * (Real.cos φ : ℂ)) = A * (2 * Real.pi : ℂ) := by
  rw [intervalIntegral.integral_add]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_ofReal]
    rw [integral_cos_full_period_zero]
    simp
  · exact (by continuity : Continuous (fun _ : ℝ => A)).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => B * (Real.cos φ : ℂ))).intervalIntegrable 0 (2 * Real.pi)

/-- **The matrix pseudoreality's `(1,1)` entry**: `∫∫∫ (V²)₁₁·sin²θ₁·sin θ₂ = −π²` (symmetric to the `(0,0)` entry). -/
theorem su2_sphere_sq_entry_11_integral :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 1 1 * (Real.sin θ₁)^2 * Real.sin θ₂ = -(Real.pi ^ 2 : ℂ) := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ((su2SphereQuaternion θ₁ θ₂ φ)^2) 1 1 * (Real.sin θ₁)^2 * Real.sin θ₂
        = (((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) := by
    intro θ₁ θ₂
    have hpoint : ∀ φ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 1 1 * (Real.sin θ₁)^2 * Real.sin θ₂
          = ((((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)
            + (-(2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.sin θ₂ : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂) * (Real.sin φ : ℂ) := by
      intro φ hφin
      rw [su2_sphere_sq_entry_11 θ₁ θ₂ φ]
      ring_nf
      simp [Complex.ofReal_mul]
      ring
    rw [intervalIntegral.integral_congr hpoint]
    rw [integral_add_const_sin_period]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_congr (fun θ₂ _ => by
      rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
      rw [integral_sin_eq_two]
      ring)]
    rw [intervalIntegral.integral_const_mul]
    rw [su2_sq_scalar_nested]
    ring)]

/-- **The matrix pseudoreality's `(0,1)` entry**: `∫∫∫ (V²)₀₁·sin²θ₁·sin θ₂ = 0` (the `cos φ` full-period and the
`cos θ₂·sin θ₂` odd moment both vanish). -/
theorem su2_sphere_sq_entry_01_integral :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 0 1 * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ((su2SphereQuaternion θ₁ θ₂ φ)^2) 0 1 * (Real.sin θ₁)^2 * Real.sin θ₂
        = (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * ((Real.sin θ₁ * Real.cos θ₂ : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) := by
    intro θ₁ θ₂
    have hpoint : ∀ φ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 0 1 * (Real.sin θ₁)^2 * Real.sin θ₂
          = ((2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * ((Real.sin θ₁ * Real.cos θ₂ : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)
            + ((2 : ℂ) * (Real.cos θ₁ : ℂ) * ((Real.sin θ₁ * Real.sin θ₂ : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂) * (Real.cos φ : ℂ) := by
      intro φ hφin
      rw [su2_sphere_sq_entry_01 θ₁ θ₂ φ]
      ring_nf
      simp [Complex.ofReal_mul]
      ring
    rw [intervalIntegral.integral_congr hpoint]
    rw [integral_add_const_cos_period]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_congr (fun θ₂ _ => by
      rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
      rw [integral_cos_mul_sin_zero]
      ring)]
    simp)]

/-- **The matrix pseudoreality's `(1,0)` entry**: `∫∫∫ (V²)₁₀·sin²θ₁·sin θ₂ = 0` (symmetric to `(0,1)`). -/
theorem su2_sphere_sq_entry_10_integral :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 1 0 * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  have hφ : ∀ θ₁ θ₂, ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ((su2SphereQuaternion θ₁ θ₂ φ)^2) 1 0 * (Real.sin θ₁)^2 * Real.sin θ₂
        = (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * ((Real.sin θ₁ * Real.cos θ₂ : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ * (2 * Real.pi) := by
    intro θ₁ θ₂
    have hpoint : ∀ φ ∈ Set.uIcc (0 : ℝ) (2 * Real.pi),
        ((su2SphereQuaternion θ₁ θ₂ φ)^2) 1 0 * (Real.sin θ₁)^2 * Real.sin θ₂
          = ((2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * ((Real.sin θ₁ * Real.cos θ₂ : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)
            + (-(2 : ℂ) * (Real.cos θ₁ : ℂ) * ((Real.sin θ₁ * Real.sin θ₂ : ℝ) : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂) * (Real.cos φ : ℂ) := by
      intro φ hφin
      rw [su2_sphere_sq_entry_10 θ₁ θ₂ φ]
      ring_nf
      simp [Complex.ofReal_mul]
      ring
    rw [intervalIntegral.integral_congr hpoint]
    rw [integral_add_const_cos_period]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => hφ θ₁ θ₂))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_congr (fun θ₂ _ => by
      rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
      rw [integral_cos_mul_sin_zero]
      ring)]
    simp)]

/-- **The SU(2) matrix pseudoreality (unnormalized)**: `∫∫∫ V²·sin²θ₁·sin θ₂ = −π²·I`. Since the normalized round
measure is `(1/(2π²))·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ`, this is `∫ V² dV = −I/2`. All four entries assembled. -/
theorem su2_sphere_sq_integral :
    (∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2SphereQuaternion θ₁ θ₂ φ)^2 * (Real.sin θ₁)^2 * Real.sin θ₂)
      = -(Real.pi ^ 2 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [intervalIntegral.integral_apply, smul_eq_mul, Matrix.one_apply_eq]
  · exact su2_sphere_sq_entry_00_integral
  · exact su2_sphere_sq_entry_01_integral
  · exact su2_sphere_sq_entry_10_integral
  · exact su2_sphere_sq_entry_11_integral

/-- **The direction moment `∫ cos²θ·sin θ = 2/3`**: the θ₂-integral for the S³ direction moment `∫ x₁² = 1/4`
(FTC `[−cos³θ/3]₀^π`). -/
theorem integral_cos_sq_sin : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^2 * Real.sin θ = 2 / 3 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) (by continuity)
    (fun θ _ => by
      have h : HasDerivAt (fun t : ℝ => -(Real.cos t)^3 / 3) ((Real.cos θ)^2 * Real.sin θ) θ := by
        have hcos : HasDerivAt (fun t : ℝ => (Real.cos t)^3) (3 * (Real.cos θ)^2 * (-Real.sin θ)) θ := by
          simpa [pow_two] using (Real.hasDerivAt_cos θ).pow 3
        simpa [pow_two, pow_succ, mul_assoc, mul_comm, mul_left_comm] using hcos.const_mul (-(1 / 3))
      exact h)]
  rw [Real.cos_pi, Real.cos_zero]
  norm_num

/-- **The θ₁ moment `∫ sin⁴θ = 3π/8`**: the θ₁-integral for the S³ direction moment (via `sin² = (1−cos 2θ)/2`). -/
theorem integral_sin_four : ∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^4 = 3 * Real.pi / 8 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by rw [Real.sin_sq_eq_half_sub]; ring_nf)]
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [show (1 - Real.cos (2 * θ)) ^ 2 / 4 = (1 / 4) - (1 / 2) * Real.cos (2 * θ) + (1 / 4) * (Real.cos (2 * θ))^2 by ring_nf])]
  rw [intervalIntegral.integral_congr (fun θ _ => by rw [Real.cos_sq_eq_half_add]; ring_nf)]
  rw [intervalIntegral.integral_add, intervalIntegral.integral_add, intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    have hcos2 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (2 * θ) = 0 := by
      simpa using integral_cos_of_ne_zero (n := 2) (by norm_num)
    have hcos4 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (4 * θ) = 0 := by
      simpa using integral_cos_of_ne_zero (n := 4) (by norm_num)
    rw [hcos2, hcos4]
    field_simp [Real.pi_ne_zero]
    ring
  · exact (by continuity : Continuous (fun _ : ℝ => (1 / 4 : ℝ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (1 / 4 : ℝ) * Real.cos (4 * θ))).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (1 / 2 : ℝ) * Real.cos (2 * θ))).intervalIntegrable 0 Real.pi

/-- **The S³ direction moment `∫ x₁² = 1/4`**: the normalized S³ round-measure integral of `x₁² = sin²θ₁·cos²θ₂`.
Via the product-separable Fubini: `(1/(2π²))·2π·(2/3)·(3π/8) = 1/4`. The diagonal direction moment for the general
pseudoreality `∫U₂BU₂ = (B−Tr(B)I)/2`. -/
theorem su2_direction_moment_x1_sq :
    (1 / (2 * Real.pi ^ 2)) * ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^2 * (Real.cos θ₂)^2 * (Real.sin θ₁)^2 * Real.sin θ₂ = 1 / 4 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    rw [integral_cos_sq_sin]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_four]
  field_simp [Real.pi_ne_zero]
  ring

/-- **The off-diagonal direction moments `∫ x₁x₂ = ∫ x₁x₃ = ∫ x₂x₃ = 0`**: the full-period cos/sin φ kills the
cross-coordinate products. The off-diagonal half of `∫xᵢxⱼ = δᵢⱼ/4`. -/
theorem su2_direction_moment_x1x2_zero :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^4 * Real.cos θ₂ * (Real.sin θ₂)^2 * Real.cos φ = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_congr (fun φ _ => by rw [integral_cos_full_period_zero]; simp)))]

theorem su2_direction_moment_x1x3_zero :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^4 * Real.cos θ₂ * (Real.sin θ₂)^2 * Real.sin φ = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_congr (fun φ _ => by rw [integral_sin_full_period_zero]; simp)))]

theorem su2_direction_moment_x2x3_zero :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^4 * (Real.sin θ₂)^3 * Real.cos φ * Real.sin φ = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_congr (fun φ _ => by
      have h : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos φ * Real.sin φ = 0 := by
        rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
          (fun φ _ => by
            have hsin : HasDerivAt (fun t : ℝ => (Real.sin t)^2 / 2) (Real.cos φ * Real.sin φ) φ := by
              simpa [pow_two] using (Real.hasDerivAt_sin φ).mul (Real.hasDerivAt_sin φ) |>.const_mul (1 / 2)
            exact hsin)]
        rw [Real.sin_periodic 1, Real.sin_zero]
        ring
      rw [h]; simp)))]

/-- **The trace form of the general pseudoreality (unnormalized)**: `∫∫∫ Tr(V·B·V)·sin²θ₁·sin θ₂ = −π²·Tr(B)`.
The scalar coefficient `−π²·Tr(B)` (`su2_sq_scalar_nested`) plus the odd `2i·x₀·Tr(X·B)` terms (`0` via the direction
moments). Normalized by `(1/(2π²))` this is `∫Tr(U₂BU₂) dU₂ = −Tr(B)/2`. -/
theorem su2_trace_conj_integral (B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B * su2SphereQuaternion θ₁ θ₂ φ) * (Real.sin θ₁)^2 * Real.sin θ₂
      = -(Real.pi ^ 2 : ℂ) * Matrix.trace B := by
  have hpoint : ∀ θ₁ θ₂ φ, Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B * su2SphereQuaternion θ₁ θ₂ φ) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * Matrix.trace B * (Real.sin θ₁)^2 * Real.sin θ₂
        + (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * Matrix.trace (su2Pauli1 * B) + (Real.sin θ₂ * Real.cos φ : ℝ) * Matrix.trace (su2Pauli2 * B) + (Real.sin θ₂ * Real.sin φ : ℝ) * Matrix.trace (su2Pauli3 * B)) * (Real.sin θ₁)^2 * Real.sin θ₂ := by
    intro θ₁ θ₂ φ
    unfold su2SphereQuaternion
    rw [su2_quaternion_conj_trace]
    rw [su2_pauli_vec_trace_mul]
    rw [su2_sphere_norm_sq θ₁ θ₂ φ]
    ring_nf
    simp [Complex.ofReal_mul, Complex.ofReal_add]
    ring
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => hpoint θ₁ θ₂ φ)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_add))]
  · -- scalar + odd at the φ level
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
      intervalIntegral.integral_const_mul))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
    · rw [intervalIntegral.integral_add]
      · congr 1
        · exact su2_sq_scalar_nested
        · -- 2i·cos·sin·(cos θ₂·Tr(σ₁·B) + sin θ₂ cos φ·Tr(σ₂·B) + sin θ₂ sin φ·Tr(σ₃·B))·sin²θ₁ sin θ₂ = 0
          rw [show (fun θ₁ => ∫ θ₂, ∫ φ, (2:ℂ)·I·(cos:ℂ)·(sin:ℂ)·((cos θ₂:ℂ)·Tr(σ₁·B) + (sin θ₂ cos φ:ℝ)·Tr(σ₂·B) + (sin θ₂ sin φ:ℝ)·Tr(σ₃·B))·(sin θ₁)^2·sin θ₂) = fun θ₁ => (2:ℂ)·I·Tr(σ₁·B)·(cos θ₁:ℂ)·(sin θ₁:ℂ)·(sin θ₁)^2·∫ θ₂, ∫ φ, cos θ₂·sin θ₂ + (2:ℂ)·I·Tr(σ₂·B)·(cos θ₁:ℂ)·(sin θ₁:ℂ)·(sin θ₁)^2·∫ θ₂, ∫ φ, (sin θ₂)^2·cos φ + (2:ℂ)·I·Tr(σ₃·B)·(cos θ₁:ℂ)·(sin θ₁:ℂ)·(sin θ₁)^2·∫ θ₂, ∫ φ, (sin θ₂)^2·sin φ by
            funext θ₁; congr 1; funext θ₂; congr 1; funext φ; ring_nf]
          rw [show (fun θ₁ => (2:ℂ)·I·Tr(σ₁·B)·(cos θ₁:ℂ)·(sin θ₁:ℂ)·(sin θ₁)^2·∫ θ₂, ∫ φ, cos θ₂·sin θ₂ + (2:ℂ)·I·Tr(σ₂·B)·(cos θ₁:ℂ)·(sin θ₁:ℂ)·(sin θ₁)^2·∫ θ₂, ∫ φ, (sin θ₂)^2·cos φ + (2:ℂ)·I·Tr(σ₃·B)·(cos θ₁:ℂ)·(sin θ₁:ℂ)·(sin θ₁)^2·∫ θ₂, ∫ φ, (sin θ₂)^2·sin φ) = fun θ₁ => 0 by
            funext θ₁; rw [su2_direction_moment_u1]; rw [su2_direction_moment_u2]; rw [su2_direction_moment_u3]; ring]
          simp
      · exact (by continuity : Continuous (fun θ₁ : ℝ => (((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * Matrix.trace B * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₁ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * Matrix.trace B * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * Matrix.trace (su2Pauli1 * B)) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (((Real.cos θ₁)^2 - (Real.sin θ₁)^2 : ℝ) : ℂ) * Matrix.trace B * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * Matrix.trace (su2Pauli1 * B) + (Real.sin θ₂ * Real.cos φ : ℝ) * Matrix.trace (su2Pauli2 * B) + (Real.sin θ₂ * Real.sin φ : ℝ) * Matrix.trace (su2Pauli3 * B)) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The unnormalized `∫x₀²` nested moment**: `∫∫∫ cos²θ₁·sin²θ₁·sin θ₂ = π²/2` (the φ factor `2π`, the θ₂ factor
`2`, the θ₁ factor `π/8`). The scalar coefficient for the general pseudoreality `∫U₂BU₂ = (B−Tr(B)I)/2`. -/
theorem su2_x0_sq_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^2 * (Real.sin θ₁)^2 * Real.sin θ₂ = Real.pi ^ 2 / 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_eq_two]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, (Real.cos θ₁)^2 * (Real.sin θ₁)^2 = Real.pi / 8 by
    have h := su2_cos_sq_weyl_moment
    field_simp at h
    linarith]
  field_simp [Real.pi_ne_zero]
  ring

/-- **The scalar coefficient matrix integral**: `∫∫∫ x₀²·B·sin²θ₁·sin θ₂ = (π²/2)·B` (pull the constant matrix `B`
out, use `su2_x0_sq_nested`). -/
theorem su2_x0_sq_matrix (B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Real.cos θ₁)^2 * (Real.sin θ₁)^2 * Real.sin θ₂) • B = (Real.pi ^ 2 / 2) • B := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  rw [su2_x0_sq_nested]

/-- **The odd (anti-commutator) matrix integral**: `∫∫∫ i·x₀·(X·B + B·X)·sin²θ₁·sin θ₂ = 0` — the three odd
direction moments `∫x₀xₐ = 0` kill it. -/
theorem su2_odd_conj_matrix (B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B + B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ])) * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [intervalIntegral.integral_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
        intervalIntegral.integral_congr (fun φ _ => by
          rw [su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply_right]
          simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two]
          ring)))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  <;> rw [intervalIntegral.integral_add]
  <;> simp [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  <;> rw [su2_odd_moment_u1_nested]
  <;> rw [su2_odd_moment_u2_nested]
  <;> rw [su2_odd_moment_u3_nested]
  <;> ring

/-- `∫₀^{2π} cos (2·φ) = 0` (full-period). -/
theorem integral_cos_two_full_period_zero : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * φ) = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity)
    (fun φ _ => by
      have h : HasDerivAt (fun t : ℝ => Real.sin (2 * t) / 2) (Real.cos (2 * φ)) φ := by
        simpa using ((Real.hasDerivAt_sin (2 * φ)).comp φ (hasDerivAt_const_mul 2 φ (hasDerivAt_id φ))).const_mul (1 / 2)
      simpa [one_div] using h)]
  rw [Real.sin_periodic 2, Real.sin_zero]
  ring

/-- `∫₀^π sin³θ = 4/3` (via `sin³ = sin·(1−cos²)`). -/
theorem integral_sin_cube : ∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^3 = 4 / 3 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [show (Real.sin θ)^3 = Real.sin θ * (Real.sin θ)^2 by ring]
    rw [Real.sin_sq]
    ring)]
  rw [intervalIntegral.integral_sub]
  · rw [integral_sin_eq_two, integral_cos_sq_sin]
    norm_num
  · exact (by continuity : Continuous (fun θ : ℝ => Real.sin θ)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.sin θ * (Real.cos θ)^2)).intervalIntegrable 0 Real.pi

/-- `∫₀^{2π} cos²φ = π` (via `cos² = (1 + cos 2φ)/2`). -/
theorem integral_cos_sq_full : ∫ φ in (0 : ℝ)..(2 * Real.pi), (Real.cos φ)^2 = Real.pi := by
  rw [intervalIntegral.integral_congr (fun φ _ => by rw [Real.cos_sq]; ring)]
  rw [intervalIntegral.integral_add]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_two_full_period_zero]
    ring
  · exact (by continuity : Continuous (fun φ : ℝ => (1 : ℝ) / 2)).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => Real.cos (2 * φ) / 2)).intervalIntegrable 0 (2 * Real.pi)

/-- `∫₀^{2π} sin²φ = π` (via `sin² = (1 − cos 2φ)/2`). -/
theorem integral_sin_sq_full : ∫ φ in (0 : ℝ)..(2 * Real.pi), (Real.sin φ)^2 = Real.pi := by
  rw [intervalIntegral.integral_congr (fun φ _ => by rw [Real.sin_sq]; ring)]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_two_full_period_zero]
    ring
  · exact (by continuity : Continuous (fun φ : ℝ => (1 : ℝ) / 2)).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => Real.cos (2 * φ) / 2)).intervalIntegrable 0 (2 * Real.pi)

/-- **The unnormalized diagonal direction moments**: `∫∫∫ x₁²·sin²θ₁·sin θ₂ = π²/2` (the θ₁·θ₂·φ product). -/
theorem su2_direction_moment_x1_sq_unnorm :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂ = Real.pi ^ 2 / 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_eq_two]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_sq_sin, integral_sin_four]
  norm_num [Real.pi_pos]
  ring

/-- **The unnormalized diagonal direction moment**: `∫∫∫ x₂²·sin²θ₁·sin θ₂ = π²/2`. -/
theorem su2_direction_moment_x2_sq_unnorm :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^4 * (Real.sin θ₂)^3 * (Real.cos φ)^2 = Real.pi ^ 2 / 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_cube]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_four, integral_cos_sq_full]
  norm_num [Real.pi_pos]
  ring

/-- **The unnormalized diagonal direction moment**: `∫∫∫ x₃²·sin²θ₁·sin θ₂ = π²/2`. -/
theorem su2_direction_moment_x3_sq_unnorm :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^4 * (Real.sin θ₂)^3 * (Real.sin φ)^2 = Real.pi ^ 2 / 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_cube]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_four, integral_sin_sq_full]
  norm_num [Real.pi_pos]
  ring

/-- **The X·B·X direction-moment integral**: `∫∫∫ (X·B·X)·sin²θ₁·sin θ₂ = (π²/2)·Σₐ σₐ·B·σₐ` (the diagonal
direction moments `∫xₐ² = π²/2` survive; the off-diagonal `∫xₐxᵦ = 0` vanish). -/
theorem su2_xbx_matrix (B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (Real.pi ^ 2 / 2) • (su2Pauli1 * B * su2Pauli1 + su2Pauli2 * B * su2Pauli2 + su2Pauli3 * B * su2Pauli3) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [intervalIntegral.integral_apply, Matrix.mul_apply, su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two, smul_eq_mul, complex_I_sq]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> rw [intervalIntegral.integral_add]
  <;> simp [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  <;> rw [su2_direction_moment_x1_sq_unnorm]
  <;> rw [su2_direction_moment_x2_sq_unnorm]
  <;> rw [su2_direction_moment_x3_sq_unnorm]
  <;> rw [su2_direction_moment_x1x2_zero]
  <;> rw [su2_direction_moment_x1x3_zero]
  <;> rw [su2_direction_moment_x2x3_zero]
  <;> ring

/-- **The full general pseudoreality (unnormalized)**: `∫∫∫ V·B·V·sin²θ₁·sin θ₂ = π²·(B − Tr(B)·I)`. Assembles
`su2_conj_generic` + the three matrix integrals (`su2_x0_sq_matrix`, `su2_odd_conj_matrix`, `su2_xbx_matrix`) + the
Pauli conjugation sum. Normalized by `(1/(2π²))` this is `∫U₂BU₂ dU₂ = (B−Tr(B)I)/2`. -/
theorem su2_conj_integral (B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2SphereQuaternion θ₁ θ₂ φ * B * su2SphereQuaternion θ₁ θ₂ φ) * (Real.sin θ₁)^2 * Real.sin θ₂
      = Real.pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)) := by
  unfold su2SphereQuaternion
  calc
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Real.cos θ₁ : ℂ) ^ 2 • B + Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B + B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) - su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂ := by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
        intervalIntegral.integral_congr (fun φ _ => by
          congr 1
          exact su2_conj_generic (Real.cos θ₁ : ℂ) (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) B)))]
    _ = (Real.pi ^ 2 / 2) • B + 0 - (Real.pi ^ 2 / 2) • (su2Pauli1 * B * su2Pauli1 + su2Pauli2 * B * su2Pauli2 + su2Pauli3 * B * su2Pauli3) := by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_sub))]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
          · rw [intervalIntegral.integral_add]
            · congr 1
              · rw [su2_x0_sq_matrix]
              · congr 1
                · exact su2_odd_conj_matrix B
                · exact su2_xbx_matrix B
            · exact (by continuity : Continuous (fun θ₁ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₁ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B + B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ])) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B + B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ])) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B + B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) - su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B + B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) - su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    _ = Real.pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)) := by
      rw [su2_pauli_conj_sum]
      ext i j
      fin_cases i <;> fin_cases j <;> simp [Matrix.sub_apply, Matrix.smul_apply, Matrix.trace, Matrix.one_apply_eq]
      <;> ring

/-- `∫₀^π cos (2·θ) = 0` (half-period). -/
theorem integral_cos_two_half_period_zero : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (2 * θ) = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) (by continuity)
    (fun θ _ => by
      have h : HasDerivAt (fun t : ℝ => Real.sin (2 * t) / 2) (Real.cos (2 * θ)) θ := by
        simpa using ((Real.hasDerivAt_sin (2 * θ)).comp θ (hasDerivAt_const_mul 2 θ (hasDerivAt_id θ))).const_mul (1 / 2)
      simpa [one_div] using h)]
  rw [show Real.sin (2 * Real.pi) = 0 by simpa using (Real.sin_periodic 1 0)]
  rw [Real.sin_zero]
  ring

/-- `∫₀^π sin²θ = π/2`. -/
theorem integral_sin_sq_half : ∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^2 = Real.pi / 2 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by rw [Real.sin_sq]; ring)]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_two_half_period_zero]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => (1 : ℝ) / 2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (2 * θ) / 2)).intervalIntegrable 0 Real.pi

/-- **The S³ volume**: `∫∫∫ sin²θ₁·sin θ₂ = 2π²`. -/
theorem su2_volume_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^2 * Real.sin θ₂ = 2 * Real.pi ^ 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_eq_two]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_sq_half]
  ring

/-- **The `∫ Tr(U₂AU₂B)` integral**: `∫∫∫ Tr(U₂AU₂B)·sin²θ₁·sin θ₂ = Tr(A·(π²·(B−Tr(B)I)))` — the trace
cyclicity, the `Tr(A·)` linearity (via `ContinuousLinearMap.integral_comp_comm`), and `su2_conj_integral`. -/
theorem su2_trace_conj_AB_integral (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B) * (Real.sin θ₁)^2 * Real.sin θ₂
      = Matrix.trace (A * (Real.pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)))) := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_congr (fun φ _ => by
      rw [Matrix.mul_assoc]
      rw [Matrix.trace_mul_comm]
      ring)))]
  -- now the integrand is Tr(A·(U₂BU₂))·(sin²θ₁ sin θ₂); pull Tr(A·) out
  rw [← ContinuousLinearMap.integral_comp_comm]
  · -- the outer θ₁ integral: pull Tr(A·) out again
    rw [← ContinuousLinearMap.integral_comp_comm]
    · rw [← ContinuousLinearMap.integral_comp_comm]
      · rw [su2_conj_integral B]
        simp [Matrix.trace_smul, Matrix.trace_sub, Matrix.trace_one, Matrix.mul_smul, Matrix.mul_sub]
        ring
      · exact (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)
    · exact (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)
  · exact (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)

/-- **The n=1 character convolution**: `∫ χ₁(U₂A)·χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2` (normalized round measure), for
`A ∈ SU(2)`. The clean coupling-advance primitive for the block-spin RG step. -/
theorem su2_char_conv_n1 (A B : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.det = 1) :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A) * Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B)) * (Real.sin θ₁)^2 * Real.sin θ₂
      = Matrix.trace (A⁻¹ * B) / 2 := by
  calc
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A) * Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B)) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B) + Matrix.trace (A⁻¹ * B)) * (Real.sin θ₁)^2 * Real.sin θ₂ := by
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
            intervalIntegral.integral_congr (fun φ _ => by rw [su2_trace_conv_identity θ₁ θ₂ φ A B hA])))]
    _ = (1 / (2 * Real.pi ^ 2) : ℂ) • (∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B) * (Real.sin θ₁)^2 * Real.sin θ₂
        + ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (A⁻¹ * B) * (Real.sin θ₁)^2 * Real.sin θ₂) := by
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
            · rw [intervalIntegral.integral_add]
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (A⁻¹ * B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (A⁻¹ * B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    _ = (1 / (2 * Real.pi ^ 2) : ℂ) • (Matrix.trace (A * (Real.pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)))) + Matrix.trace (A⁻¹ * B) * (2 * Real.pi ^ 2)) := by
          rw [su2_trace_conj_AB_integral A B]
          congr 1
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [su2_volume_nested]
    _ = Matrix.trace (A⁻¹ * B) / 2 := by
          rw [show Matrix.trace (A * (Real.pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)))) = Real.pi ^ 2 * (Matrix.trace (A * B) - Matrix.trace A * Matrix.trace B) by
            simp [Matrix.trace_smul, Matrix.trace_sub, Matrix.mul_smul, Matrix.mul_sub, Matrix.trace_mul, Matrix.trace_one, Matrix.mul_one]
            ring]
          rw [show Matrix.trace (A * B) - Matrix.trace A * Matrix.trace B = -Matrix.trace (A⁻¹ * B) by
            have h := su2_trace_identity A B hA
            linarith]
          field_simp [Real.pi_ne_zero]
          ring

/-- **The second character moment**: `∫ χ₁(U₂)² dU₂ = 1` — the normalized `L²` mass of the fundamental character.
Corollary of `su2_char_conv_n1` with `A = B = I` (then `χ₁(I)/2 = 2/2 = 1`). -/
theorem su2_char_sq_moment :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ))^2 * (Real.sin θ₁)^2 * Real.sin θ₂ = 1 := by
  simpa [Matrix.mul_one, Matrix.trace_one, inv_one] using su2_char_conv_n1 1 1 (by simp)

/-- **The coupling-advance x² coefficient**: `∫ (χ₁(U₂A)χ₁(U₂B) + χ₁(U₂A)²/2 + χ₁(U₂B)²/2) dU₂ = 1 + χ₁(A⁻¹B)/2`.
The character-dependent part is `χ₁(A⁻¹B)/2`, i.e. the block-spin coupling advances `x′ = x²/2` (the effective
plaquette weight `e^{x²/2·χ₁(A⁻¹B)}`). Via the n=1 convolution (`su2_char_conv_n1`) for the three pairs `(A,B)`,
`(A,A)`, `(B,B)`. -/
theorem su2_coupling_advance_x2 (A B : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.det = 1) (hB : B.det = 1) :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A) * Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B)
          + (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A))^2 / 2 + (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B))^2 / 2) * (Real.sin θ₁)^2 * Real.sin θ₂
      = 1 + Matrix.trace (A⁻¹ * B) / 2 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  rw [intervalIntegral.integral_add]
  rw [intervalIntegral.integral_add]
  rw [su2_char_conv_n1 A B hA]
  rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁, ∫ θ₂, ∫ φ, ((Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A))^2 / 2) * (sin θ₁)^2 * sin θ₂ = (1 / 2) * (1 : ℂ) by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [smul_smul]
    rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁, ∫ θ₂, ∫ φ, (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A))^2 * (sin θ₁)^2 * sin θ₂ = 1 by
      simpa [Matrix.mul_one, Matrix.trace_one, inv_one] using su2_char_conv_n1 A A hA]
    ring]
  rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁, ∫ θ₂, ∫ φ, ((Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B))^2 / 2) * (sin θ₁)^2 * sin θ₂ = (1 / 2) * (1 : ℂ) by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_const_mul]
    rw [smul_smul]
    rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁, ∫ θ₂, ∫ φ, (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B))^2 * (sin θ₁)^2 * sin θ₂ = 1 by
      simpa [Matrix.mul_one, Matrix.trace_one, inv_one] using su2_char_conv_n1 B B hB]
    ring]
  ring

/-- **The first moment `∫ U₂ dU₂ = 0`** (matrix form): `∫∫∫ su2SphereQuaternion·sin²θ₁·sin θ₂ = 0` — the `∫x₀ = 0`
and `∫xᵢ = 0` first moments kill every entry. The x¹ coefficient of the effective plaquette weight vanishes. -/
theorem su2_u2_first_moment_zero :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2SphereQuaternion θ₁ θ₂ φ) * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [intervalIntegral.integral_apply, Matrix.smul_apply, smul_eq_mul, su2SphereQuaternion, su2Quaternion, Matrix.add_apply, su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two, Complex.ofReal_mul]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  <;> rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  <;> rw [intervalIntegral.integral_add]
  <;> simp [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  <;> rw [su2_trace_weyl_eq_zero]
  <;> rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.sin θ₁ * Real.cos θ₂ * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => by rw [integral_cos_mul_sin_zero]; ring)]
    simp]
  <;> rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.sin θ₁ * Real.sin θ₂ * Real.cos φ * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => by rw [integral_cos_full_period_zero]; ring)]
    simp]
  <;> rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.sin θ₁ * Real.sin θ₂ * Real.sin φ * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 by
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
    rw [intervalIntegral.integral_congr (fun θ₁ _ => by rw [integral_sin_full_period_zero]; ring)]
    simp]
  <;> ring

/-- **The trace first moment** `∫ Tr(U₂A) dU₂ = 0`: the trace form of `∫ U₂ dU₂ = 0`. -/
theorem su2_trace_first_moment_zero (A : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A) * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_congr (fun φ _ => by
      rw [Matrix.trace_mul_comm]
      ring)))]
  rw [← ContinuousLinearMap.integral_comp_comm]
  · rw [← ContinuousLinearMap.integral_comp_comm]
    · rw [← ContinuousLinearMap.integral_comp_comm]
      · rw [su2_u2_first_moment_zero]
        simp
      · exact (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)
    · exact (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)
  · exact (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)

/-- **The effective-plaquette weight** (linear approximation, exact): `∫ (1 + x·χ₁(U₂A))·(1 + x·χ₁(U₂B)) dU₂ =
1 + x²/2·χ₁(A⁻¹B)` — the two-plaquette average collapses to the coupling advance `x′ = x²/2`. -/
theorem su2_effective_plaquette_weight (x : ℝ) (A B : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.det = 1) :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((1 : ℂ) + (x : ℂ) * Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A)) * ((1 : ℂ) + (x : ℂ) * Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B)) * (Real.sin θ₁)^2 * Real.sin θ₂
      = 1 + (x : ℂ)^2 / 2 * Matrix.trace (A⁻¹ * B) := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
  rw [intervalIntegral.integral_add]
  rw [intervalIntegral.integral_add]
  · -- the three terms: ∫1, ∫x(χ₁+χ₁'), ∫x²χ₁χ₁'
    rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁, ∫ θ₂, ∫ φ, (1 : ℂ) * (sin θ₁)^2 * sin θ₂ = 1 by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [su2_volume_nested]
      norm_num [Real.pi_ne_zero]
      ring]
    rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁, ∫ θ₂, ∫ φ, ((x : ℂ) * (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A) + Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B))) * (sin θ₁)^2 * sin θ₂ = 0 by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      rw [intervalIntegral.integral_add]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
      rw [intervalIntegral.integral_const_mul]
      rw [su2_trace_first_moment_zero A, su2_trace_first_moment_zero B]
      ring]
    rw [su2_char_conv_n1 A B hA]
    ring
  · exact (by continuity : Continuous (fun θ₁ : ℝ => (1 : ℂ) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₁ : ℝ => (x : ℂ) * (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A) + Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B)) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi

/-- `∫₀^π cos(4·θ) = 0` (half-period). -/
theorem integral_cos_four_half_period_zero : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (4 * θ) = 0 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) (by continuity)
    (fun θ _ => by
      have h : HasDerivAt (fun t : ℝ => Real.sin (4 * t) / 4) (Real.cos (4 * θ)) θ := by
        simpa using ((Real.hasDerivAt_sin (4 * θ)).comp θ (hasDerivAt_const_mul 4 θ (hasDerivAt_id θ))).const_mul (1 / 4)
      simpa [one_div] using h)]
  rw [show Real.sin (4 * Real.pi) = 0 by simpa using (Real.sin_periodic 2 0)]
  rw [Real.sin_zero]
  ring

/-- `∫₀^π cos²(2θ) = π/2` (via `cos² = (1 + cos 4θ)/2`). -/
theorem integral_cos_sq_two_half : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos (2 * θ))^2 = Real.pi / 2 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by rw [Real.cos_sq]; ring)]
  rw [intervalIntegral.integral_add]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_four_half_period_zero]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => (1 : ℝ) / 2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (4 * θ) / 2)).intervalIntegrable 0 Real.pi

/-- `∫₀^π cos²θ·sin²θ = π/8` (via `cos²·sin² = (1 − cos²2θ)/4`). -/
theorem integral_cos_sq_sin_sq : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^2 * (Real.sin θ)^2 = Real.pi / 8 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [Real.cos_sq, Real.sin_sq]
    ring_nf
    rw [Real.cos_sq]] )]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_const]
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_sq_two_half]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => (1 : ℝ) / 4)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos (2 * θ))^2 / 4)).intervalIntegrable 0 Real.pi

/-- **The 4th-order x₀ moment**: `∫₀^π cos⁴θ·sin²θ = π/16` (via `2∫cos⁴sin² = ∫cos²sin² = π/8`). -/
theorem integral_cos_four_sin_sq : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^4 * (Real.sin θ)^2 = Real.pi / 16 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [show (Real.cos θ)^4 = (Real.cos θ)^2 * (Real.cos θ)^2 by ring]
    ring)]
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [Real.sin_sq]
    ring)]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_congr (fun θ _ => by
      rw [show (Real.cos θ)^2 = 1 - (Real.sin θ)^2 by rw [Real.sin_sq]; ring]
      ring)]
    rw [intervalIntegral.integral_sub]
    · rw [show ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^2 = Real.pi / 2 by
        rw [intervalIntegral.integral_congr (fun θ _ => by rw [Real.cos_sq]; ring)]
        rw [intervalIntegral.integral_add]
        · rw [intervalIntegral.integral_const]
          rw [intervalIntegral.integral_const_mul]
          rw [integral_cos_two_half_period_zero]
          ring
        · exact (by continuity : Continuous (fun θ : ℝ => (1 : ℝ) / 2)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ : ℝ => Real.cos (2 * θ) / 2)).intervalIntegrable 0 Real.pi]
      rw [integral_cos_sq_sin_sq]
      ring
    · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^2)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^2 * (Real.sin θ)^2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^4 * (Real.sin θ)^2)).intervalIntegrable 0 Real.pi

/-- `∫₀^π cos²θ·sin⁴θ = π/16` (via `cos²sin²·(1−cos²)`). -/
theorem integral_cos_sq_sin_four : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^2 * (Real.sin θ)^4 = Real.pi / 16 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [show (Real.sin θ)^4 = (Real.sin θ)^2 * (Real.sin θ)^2 by ring]
    rw [Real.sin_sq]
    ring)]
  rw [intervalIntegral.integral_sub]
  · rw [integral_cos_sq_sin_sq, integral_cos_four_sin_sq]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^2 * (Real.sin θ)^2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^4 * (Real.sin θ)^2)).intervalIntegrable 0 Real.pi

/-- **The nested 4th-order x₀ moment**: `∫∫∫ cos⁴θ₁·sin²θ₁·sin θ₂ = π²/4` (the φ·θ₂·θ₁ product). -/
theorem su2_x0_four_nested :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^4 * (Real.sin θ₁)^2 * Real.sin θ₂ = Real.pi ^ 2 / 4 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_eq_two]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_four_sin_sq]
  ring

/-- **The cross moment `∫x₀²x₁²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·cos²θ₂·sin θ₂ = π²/12`. -/
theorem su2_direction_moment_x0_sq_x1_sq :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂ = Real.pi ^ 2 / 12 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_sq_sin]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_sq_sin_four]
  ring

/-- **The cross moment `∫x₀²x₂²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·sin³θ₂·cos²φ = π²/12`. -/
theorem su2_direction_moment_x0_sq_x2_sq :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.sin θ₂)^3 * (Real.cos φ)^2 = Real.pi ^ 2 / 12 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_cube]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_sq_sin_four, integral_cos_sq_full]
  ring

/-- **The cross moment `∫x₀²x₃²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·sin³θ₂·sin²φ = π²/12`. -/
theorem su2_direction_moment_x0_sq_x3_sq :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.sin θ₂)^3 * (Real.sin φ)^2 = Real.pi ^ 2 / 12 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_sin_cube]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_cos_sq_sin_four, integral_sin_sq_full]
  ring

/-- **The n-th torus convolution (diagonal, `n = m`)**: `∫₀^π cos((n+1)(θ_A+θ₂))·cos((n+1)(θ_B+θ₂))·sin²θ₂ dθ₂
= (π/4)·cos((n+1)(θ_A−θ_B)) − (π/8)·cos((n+1)(θ_A+θ_B))`. Generalizes `su2_char_conv_one` (the n=0 `T₁`-mode case):
the `cos((n+1)(θ_A−θ_B))` term is the n-th character of the loop `θ_A−θ_B`; the `cos((n+1)(θ_A+θ_B))` term is the
torus-diagonal artifact that the full SU(2) φ-integration cancels. -/
theorem su2_char_conv_torus_diag (n : ℕ) (θ_A θ_B : ℝ) :
    ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos ((n + 1 : ℝ) * (θ_A + θ₂)) * Real.cos ((n + 1 : ℝ) * (θ_B + θ₂)) * (Real.sin θ₂)^2
      = (Real.pi / 4) * Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) - (Real.pi / 8) * Real.cos ((n + 1 : ℝ) * (θ_A + θ_B)) := by
  have hprod : ∀ θ₂ : ℝ, Real.cos ((n + 1 : ℝ) * (θ_A + θ₂)) * Real.cos ((n + 1 : ℝ) * (θ_B + θ₂))
      = (Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) + Real.cos ((n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂)) / 2 := by
    intro θ₂
    have hsum : Real.cos ((n + 1 : ℝ) * (θ_A + θ₂) + (n + 1 : ℝ) * (θ_B + θ₂)) + Real.cos ((n + 1 : ℝ) * (θ_A + θ₂) - (n + 1 : ℝ) * (θ_B + θ₂))
        = 2 * (Real.cos ((n + 1 : ℝ) * (θ_A + θ₂)) * Real.cos ((n + 1 : ℝ) * (θ_B + θ₂))) := by
      nlinarith [Real.cos_add ((n + 1 : ℝ) * (θ_A + θ₂)) ((n + 1 : ℝ) * (θ_B + θ₂)), Real.cos_sub ((n + 1 : ℝ) * (θ_A + θ₂)) ((n + 1 : ℝ) * (θ_B + θ₂))]
    have harg1 : (n + 1 : ℝ) * (θ_A + θ₂) + (n + 1 : ℝ) * (θ_B + θ₂) = (n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂ := by ring
    have harg2 : (n + 1 : ℝ) * (θ_A + θ₂) - (n + 1 : ℝ) * (θ_B + θ₂) = (n + 1 : ℝ) * (θ_A - θ_B) := by ring
    rw [harg1, harg2] at hsum
    nlinarith [hsum]
  rw [intervalIntegral.integral_congr (fun θ₂ _ => hprod θ₂)]
  rw [intervalIntegral.integral_congr (fun θ₂ _ => by ring : ∀ θ₂, (Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) + Real.cos ((n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂)) / 2 * (Real.sin θ₂)^2 = (Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) * (Real.sin θ₂)^2 + Real.cos ((n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2) / 2)]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
  · have hconst : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) * (Real.sin θ₂)^2 = Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) * (Real.pi / 2) := by
      rw [intervalIntegral.integral_const_mul]
      have hnorm : ∫ θ₂ in (0 : ℝ)..Real.pi, (Real.sin θ₂)^2 = Real.pi / 2 := by
        simpa using su2_character_orthogonality_diag (n := 0)
      rw [hnorm]
    have hcos2 : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos ((n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2
        = Real.cos ((n + 1 : ℝ) * (θ_A + θ_B)) * (-(Real.pi / 4)) := by
      have hdecomp : ∀ θ₂, Real.cos ((n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂) = Real.cos ((n + 1 : ℝ) * (θ_A + θ_B)) * Real.cos (2 * (n + 1 : ℝ) * θ₂) - Real.sin ((n + 1 : ℝ) * (θ_A + θ_B)) * Real.sin (2 * (n + 1 : ℝ) * θ₂) := by
        intro θ₂
        exact Real.cos_add ((n + 1 : ℝ) * (θ_A + θ_B)) (2 * (n + 1 : ℝ) * θ₂)
      rw [intervalIntegral.integral_congr (fun θ₂ _ => hdecomp θ₂)]
      rw [intervalIntegral.integral_congr (fun θ₂ _ => by ring : ∀ θ₂, (Real.cos ((n + 1 : ℝ) * (θ_A + θ_B)) * Real.cos (2 * (n + 1 : ℝ) * θ₂) - Real.sin ((n + 1 : ℝ) * (θ_A + θ_B)) * Real.sin (2 * (n + 1 : ℝ) * θ₂)) * (Real.sin θ₂)^2 = Real.cos ((n + 1 : ℝ) * (θ_A + θ_B)) * (Real.cos (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2) - Real.sin ((n + 1 : ℝ) * (θ_A + θ_B)) * (Real.sin (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2))]
      rw [intervalIntegral.integral_sub]
      · rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
        have hcos_mom : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2 = -(Real.pi / 4) := by
          by_cases hn : n = 0
          · subst hn
            norm_num
            rw [show (fun θ₂ : ℝ => Real.cos (2 * θ₂) * (Real.sin θ₂)^2) = fun θ₂ => Real.cos (2 * θ₂) * (1 - Real.cos (2 * θ₂)) / 2 by
              funext θ₂; rw [Real.sin_sq_eq_half_sub]; ring_nf]
            rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.sin_sq_eq_half_sub]; ring_nf)]
            rw [intervalIntegral.integral_div, intervalIntegral.integral_sub]
            · rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (2 * θ₂) = 0 by simpa using integral_cos_of_ne_zero (k := 2) (by norm_num)]
              rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, (Real.cos (2 * θ₂))^2 = Real.pi / 2 by
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_sq]; ring)]
                rw [intervalIntegral.integral_add]
                · rw [intervalIntegral.integral_const]; rw [intervalIntegral.integral_const_mul]; rw [integral_cos_four_half_period_zero]; ring
                · exact (by continuity : Continuous (fun θ₂ : ℝ => (1 : ℝ) / 2)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (4 * θ₂) / 2)).intervalIntegrable 0 Real.pi]
              ring
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (2 * θ₂))).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos (2 * θ₂))^2)).intervalIntegrable 0 Real.pi
          · rw [show (fun θ₂ : ℝ => Real.cos (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2) = fun θ₂ => Real.cos (2 * (n + 1 : ℝ) * θ₂) * (1 - Real.cos (2 * θ₂)) / 2 by
              funext θ₂; rw [Real.sin_sq_eq_half_sub]; ring_nf]
            rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.sin_sq_eq_half_sub]; ring_nf)]
            rw [intervalIntegral.integral_div, intervalIntegral.integral_sub]
            · have hc : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (2 * (n + 1 : ℝ) * θ₂) = 0 := by
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [show 2 * (n + 1 : ℝ) * θ₂ = ((2 * (n + 1) : ℕ) : ℝ) * θ₂ by norm_num [Nat.cast_mul, Nat.cast_add]; ring])]
                exact integral_cos_of_ne_zero (k := 2 * (n + 1)) (by omega : 2 * (n + 1) ≠ 0)
              have hcc : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (2 * (n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₂) = 0 := by
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.cos_mul_cos_eq_half_add]; ring)]
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [show 2 * (n + 1 : ℝ) * θ₂ + 2 * θ₂ = ((2 * (n + 1) + 2 : ℕ) : ℝ) * θ₂ by norm_num [Nat.cast_mul, Nat.cast_add]; ring]; rw [show 2 * (n + 1 : ℝ) * θ₂ - 2 * θ₂ = ((2 * (n + 1) - 2 : ℕ) : ℝ) * θ₂ by have hn' : (1 : ℕ) ≤ n := by omega; norm_num [Nat.cast_sub hn', Nat.cast_mul, Nat.cast_add]; ring])]
                rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
                · rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (((2 * (n + 1) + 2 : ℕ) : ℝ) * θ₂) = 0 by exact integral_cos_of_ne_zero (k := 2 * (n + 1) + 2) (by omega)]
                  rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.cos (((2 * (n + 1) - 2 : ℕ) : ℝ) * θ₂) = 0 by exact integral_cos_of_ne_zero (k := 2 * (n + 1) - 2) (by omega : 2 * (n + 1) - 2 ≠ 0)]
                  norm_num
                · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (((2 * (n + 1) + 2 : ℕ) : ℝ) * θ₂))).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (((2 * (n + 1) - 2 : ℕ) : ℝ) * θ₂))).intervalIntegrable 0 Real.pi
              rw [hc, hcc]
              norm_num
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (2 * (n + 1 : ℝ) * θ₂))).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos (2 * (n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₂))).intervalIntegrable 0 Real.pi
        rw [hcos_mom]
        have hsin2 : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2 = 0 := by
          by_cases hn : n = 0
          · subst hn
            norm_num
            rw [show (fun θ₂ : ℝ => Real.sin (2 * θ₂) * (Real.sin θ₂)^2) = fun θ₂ => (Real.sin (2 * θ₂) - Real.sin (2 * θ₂) * Real.cos (2 * θ₂)) / 2 by
              funext θ₂; rw [Real.sin_sq_eq_half_sub]; ring_nf]
            rw [intervalIntegral.integral_div, intervalIntegral.integral_sub]
            · rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * θ₂) = 0 by simpa using integral_sin_nat (n := 2) (by norm_num)]
              rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * θ₂) * Real.cos (2 * θ₂) = 0 by
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.sin_mul_cos_eq_half_sin_two_mul])]
                rw [intervalIntegral.integral_div]
                rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (4 * θ₂) = 0 by simpa using integral_sin_nat (n := 4) (by norm_num)]
                norm_num]
              norm_num
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (2 * θ₂))).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (2 * θ₂) * Real.cos (2 * θ₂))).intervalIntegrable 0 Real.pi
          · rw [show (fun θ₂ : ℝ => Real.sin (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2) = fun θ₂ => (Real.sin (2 * (n + 1 : ℝ) * θ₂) - Real.sin (2 * (n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₂)) / 2 by
              funext θ₂; rw [Real.sin_sq_eq_half_sub]; ring_nf]
            rw [intervalIntegral.integral_div, intervalIntegral.integral_sub]
            · have hs : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * (n + 1 : ℝ) * θ₂) = 0 := by
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [show 2 * (n + 1 : ℝ) * θ₂ = ((2 * (n + 1) : ℕ) : ℝ) * θ₂ by norm_num [Nat.cast_mul, Nat.cast_add]; ring])]
                simpa using integral_sin_nat (n := 2 * (n + 1)) (by omega : 2 * (n + 1) ≠ 0)
              have hsc : ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * (n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₂) = 0 := by
                rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [Real.sin_mul_cos_eq_half_sin_two_mul]])]
                rw [intervalIntegral.integral_div]
                rw [show ∫ θ₂ in (0 : ℝ)..Real.pi, Real.sin (2 * (2 * (n + 1 : ℝ) * θ₂)) = 0 by
                  rw [intervalIntegral.integral_congr (fun θ₂ _ => by rw [show 2 * (2 * (n + 1 : ℝ) * θ₂) = ((4 * (n + 1) : ℕ) : ℝ) * θ₂ by norm_num [Nat.cast_mul, Nat.cast_add]; ring])]
                  simpa using integral_sin_nat (n := 4 * (n + 1)) (by omega : 4 * (n + 1) ≠ 0)]
                norm_num
              rw [hs, hsc]
              norm_num
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (2 * (n + 1 : ℝ) * θ₂))).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin (2 * (n + 1 : ℝ) * θ₂) * Real.cos (2 * θ₂))).intervalIntegrable 0 Real.pi
        rw [hsin2]
        ring
      · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos ((n + 1 : ℝ) * (θ_A + θ_B)) * (Real.cos (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2))).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.sin ((n + 1 : ℝ) * (θ_A + θ_B)) * (Real.sin (2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2))).intervalIntegrable 0 Real.pi
    rw [hconst, hcos2]
    ring
  · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos ((n + 1 : ℝ) * (θ_A - θ_B)) * (Real.sin θ₂)^2)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => Real.cos ((n + 1 : ℝ) * (θ_A + θ_B) + 2 * (n + 1 : ℝ) * θ₂) * (Real.sin θ₂)^2)).intervalIntegrable 0 Real.pi

/-- **The n-th φ-angle cosine orthogonality**: `∫₀^{2π} cos((n+1)(φ−φ_A))·cos((n+1)(φ−φ_B)) dφ =
π·cos((n+1)(φ_A−φ_B))`. Generalizes `cos_phi_orthogonality` (the n=0 case): the product-to-sum gives a constant
(integrates to `2π·cos((n+1)(φ_A−φ_B))`) and a full-period cosine `cos(2(n+1)φ − C)` (vanishes). -/
theorem su2_cos_phi_orthogonality_n (n : ℕ) (φ_A φ_B : ℝ) :
    ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos ((n + 1 : ℝ) * (φ - φ_A)) * Real.cos ((n + 1 : ℝ) * (φ - φ_B)) = Real.pi * Real.cos ((n + 1 : ℝ) * (φ_A - φ_B)) := by
  have hprod : ∀ φ : ℝ, Real.cos ((n + 1 : ℝ) * (φ - φ_A)) * Real.cos ((n + 1 : ℝ) * (φ - φ_B))
      = (Real.cos ((n + 1 : ℝ) * (φ_A - φ_B)) + Real.cos (2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B))) / 2 := by
    intro φ
    have hsum : Real.cos ((n + 1 : ℝ) * (φ - φ_A) + (n + 1 : ℝ) * (φ - φ_B)) + Real.cos ((n + 1 : ℝ) * (φ - φ_A) - (n + 1 : ℝ) * (φ - φ_B))
        = 2 * (Real.cos ((n + 1 : ℝ) * (φ - φ_A)) * Real.cos ((n + 1 : ℝ) * (φ - φ_B))) := by
      nlinarith [Real.cos_add ((n + 1 : ℝ) * (φ - φ_A)) ((n + 1 : ℝ) * (φ - φ_B)), Real.cos_sub ((n + 1 : ℝ) * (φ - φ_A)) ((n + 1 : ℝ) * (φ - φ_B))]
    have harg1 : (n + 1 : ℝ) * (φ - φ_A) + (n + 1 : ℝ) * (φ - φ_B) = 2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B) := by ring
    have harg2 : (n + 1 : ℝ) * (φ - φ_A) - (n + 1 : ℝ) * (φ - φ_B) = (n + 1 : ℝ) * (φ_B - φ_A) := by ring
    rw [harg1, harg2] at hsum
    rw [show (n + 1 : ℝ) * (φ_B - φ_A) = -((n + 1 : ℝ) * (φ_A - φ_B)) by ring] at hsum
    rw [Real.cos_neg] at hsum
    nlinarith [hsum]
  rw [intervalIntegral.integral_congr (fun φ _ => hprod φ)]
  rw [intervalIntegral.integral_div, intervalIntegral.integral_add]
  · have hconst : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos ((n + 1 : ℝ) * (φ_A - φ_B)) = 2 * Real.pi * Real.cos ((n + 1 : ℝ) * (φ_A - φ_B)) := by
      rw [intervalIntegral.integral_const]
      ring
    have hcos2 : ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B)) = 0 := by
      have hderiv : ∀ φ : ℝ, HasDerivAt (fun t : ℝ => Real.sin (2 * (n + 1 : ℝ) * t - (n + 1 : ℝ) * (φ_A + φ_B)) / (2 * (n + 1 : ℝ))) (Real.cos (2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B))) φ := by
        intro φ
        have hsin : HasDerivAt (fun t : ℝ => Real.sin (2 * (n + 1 : ℝ) * t - (n + 1 : ℝ) * (φ_A + φ_B))) (2 * (n + 1 : ℝ) * Real.cos (2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B))) φ := by
          have hlin : HasDerivAt (fun t : ℝ => 2 * (n + 1 : ℝ) * t - (n + 1 : ℝ) * (φ_A + φ_B)) (2 * (n + 1 : ℝ)) φ := by
            simpa using ((hasDerivAt_const_mul (2 * (n + 1 : ℝ)) φ (hasDerivAt_id φ)).sub (hasDerivAt_const φ ((n + 1 : ℝ) * (φ_A + φ_B))))
          exact (Real.hasDerivAt_sin (2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B))).comp φ hlin
        have hnz : 2 * (n + 1 : ℝ) ≠ 0 := by norm_num [show (n : ℝ) + 1 ≠ 0 by positivity]
        simpa [div_eq_mul_inv, mul_assoc, hnz] using hsin.const_mul (1 / (2 * (n + 1 : ℝ)))
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (by nlinarith [Real.pi_pos]) (by continuity) (fun φ hφ => hderiv φ)]
      have hper : Real.sin (2 * (n + 1 : ℝ) * (2 * Real.pi) - (n + 1 : ℝ) * (φ_A + φ_B)) = Real.sin (2 * (n + 1 : ℝ) * 0 - (n + 1 : ℝ) * (φ_A + φ_B)) := by
        rw [show 2 * (n + 1 : ℝ) * (2 * Real.pi) - (n + 1 : ℝ) * (φ_A + φ_B) = (-((n + 1 : ℝ) * (φ_A + φ_B))) + (4 * (n + 1) : ℕ) * Real.pi by ring]
        rw [Real.sin_add_int_mul_two_pi (4 * (n + 1))]
        rw [show 2 * (n + 1 : ℝ) * 0 - (n + 1 : ℝ) * (φ_A + φ_B) = -((n + 1 : ℝ) * (φ_A + φ_B)) by ring]
      rw [hper]
      ring
    rw [hconst, hcos2]
    ring
  · exact (by continuity : Continuous (fun φ : ℝ => Real.cos ((n + 1 : ℝ) * (φ_A - φ_B)))).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => Real.cos (2 * (n + 1 : ℝ) * φ - (n + 1 : ℝ) * (φ_A + φ_B)))).intervalIntegrable 0 (2 * Real.pi)

/-- **The n=2 character norm**: `∫ χ₂(U₂)² dU₂ = 1` (the character orthonormality for the adjoint rep). Via
`χ₂ = Tr² − 1` and the 4th-order x₀ moment: `∫(Tr²−1)² = ∫(16cos⁴θ₁ − 8cos²θ₁ + 1) = 2π²`. -/
theorem su2_char2_sq_moment :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ))^2 - 1)^2 * (Real.sin θ₁)^2 * Real.sin θ₂ = 1 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
    rw [su2_sphere_trace θ₁ θ₂ φ]
    norm_num
    ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_sub))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_sub))]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
      · rw [intervalIntegral.integral_sub]
        · rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • (16 * (Real.pi ^ 2 / 4) - 8 * (Real.pi ^ 2 / 2) + 2 * Real.pi ^ 2) = 1 by norm_num [Real.pi_ne_zero]; ring]
          rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), 16 * (Real.cos θ₁)^4 * (Real.sin θ₁)^2 * Real.sin θ₂ = 16 * (Real.pi ^ 2 / 4) by
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
            rw [intervalIntegral.integral_const_mul]
            rw [su2_x0_four_nested]
            ring]
          rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), 8 * (Real.cos θ₁)^2 * (Real.sin θ₁)^2 * Real.sin θ₂ = 8 * (Real.pi ^ 2 / 2) by
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
            rw [intervalIntegral.integral_const_mul]
            rw [su2_x0_sq_nested]
            ring]
          rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), (1 : ℝ) * (Real.sin θ₁)^2 * Real.sin θ₂ = 2 * Real.pi ^ 2 by
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
            rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
            rw [intervalIntegral.integral_const_mul]
            rw [su2_volume_nested]
            norm_num]
        · exact (by continuity : Continuous (fun θ₁ : ℝ => 16 * (Real.cos θ₁)^4 * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₁ : ℝ => 8 * (Real.cos θ₁)^2 * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => 16 * (Real.cos θ₁)^4 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => 8 * (Real.cos θ₁)^2 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => 16 * (Real.cos θ₁)^4 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (1 : ℝ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => 16 * (Real.cos θ₁)^4 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (8 * (Real.cos θ₁)^2 + (1 : ℝ)) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- `∫₀^π sin⁶θ = 5π/16` (via `sin⁶ = sin⁴·(1−cos²)`). -/
theorem integral_sin_six : ∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^6 = 5 * Real.pi / 16 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [show (Real.sin θ)^6 = (Real.sin θ)^4 * (1 - (Real.cos θ)^2) by
      rw [show (Real.sin θ)^6 = (Real.sin θ)^4 * (Real.sin θ)^2 by ring]
      rw [Real.sin_sq]
      ring])]
  rw [intervalIntegral.integral_sub]
  · rw [integral_sin_four, integral_cos_sq_sin_four]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.sin θ)^4)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^2 * (Real.sin θ)^4)).intervalIntegrable 0 Real.pi

/-- `∫₀^π cos⁴θ·sinθ = 2/5` (the antiderivative `−cos⁵θ/5`). -/
theorem integral_cos_four_sin : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^4 * Real.sin θ = 2 / 5 := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) (by continuity)
    (fun θ _ => by
      have h : HasDerivAt (fun t : ℝ => - (Real.cos t)^5 / 5) ((Real.cos θ)^4 * Real.sin θ) θ := by
        have hcos : HasDerivAt (fun t : ℝ => (Real.cos t)^5) (5 * (Real.cos θ)^4 * (-Real.sin θ)) θ := by
          simpa using ((Real.hasDerivAt_cos θ).pow 5).const_mul 1
        convert hcos.neg.const_mul (1 / 5) using 1
        · ring
        · ring
      exact h)]
  norm_num [Real.cos_zero, Real.cos_pi]

/-- `∫₀^π cos²θ·sin³θ = 4/15` (via `cos²sin³ = cos²sin·(1−cos²)`). -/
theorem integral_cos_sq_sin_cube : ∫ θ in (0 : ℝ)..Real.pi, (Real.cos θ)^2 * (Real.sin θ)^3 = 4 / 15 := by
  rw [intervalIntegral.integral_congr (fun θ _ => by
    rw [show (Real.sin θ)^3 = (Real.sin θ) * (1 - (Real.cos θ)^2) by
      rw [show (Real.sin θ)^3 = (Real.sin θ) * (Real.sin θ)^2 by ring]
      rw [Real.sin_sq]
      ring])]
  rw [intervalIntegral.integral_sub]
  · rw [integral_cos_sq_sin, integral_cos_four_sin]
    ring
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^2 * Real.sin θ)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ : ℝ => (Real.cos θ)^4 * Real.sin θ)).intervalIntegrable 0 Real.pi

/-- **The 4th-order direction moment `∫x₁⁴`**: `∫∫∫ sin⁶θ₁·cos⁴θ₂·sin θ₂ = π²/4`. -/
theorem su2_direction_moment_x1_four :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂ = Real.pi ^ 2 / 4 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_four_sin]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_six]
  ring

/-- **The 4th-order cross direction moment `∫x₁²x₂²`**: `∫∫∫ sin⁶θ₁·cos²θ₂·sin³θ₂·cos²φ = π²/12`. -/
theorem su2_direction_moment_x1_sq_x2_sq :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.sin θ₁)^6 * (Real.cos θ₂)^2 * (Real.sin θ₂)^3 * (Real.cos φ)^2 = Real.pi ^ 2 / 12 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
    intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => by ring))]
  rw [intervalIntegral.integral_const_mul]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => by
    rw [intervalIntegral.integral_const_mul]
    rw [integral_cos_sq_sin_cube]
    ring)]
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_six, integral_cos_sq_full]
  ring

/-- **The n=2 character mean**: `∫ χ₂(U₂) dU₂ = 0` (the adjoint character has zero Haar mean), via
`χ₂ = Tr² − 1` and `∫Tr² = ∫1 = 1`. Generalizes `∫ χ₁ = 0`. -/
theorem su2_char2_mean :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ))^2 - 1) * (Real.sin θ₁)^2 * Real.sin θ₂ = 0 := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_sub))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
    · rw [intervalIntegral.integral_sub]
      · rw [su2_char_sq_moment]
        rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), (1 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ = 1 by
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
          rw [intervalIntegral.integral_const_mul]
          rw [su2_volume_nested]
          norm_num [Real.pi_ne_zero]
          ring]
        ring
      · exact (by continuity : Continuous (fun θ₁ : ℝ => (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ))^2 * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₁ : ℝ => (1 : ℂ) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ))^2 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (1 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ))^2 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (1 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The conjugation average**: `∫∫∫ V·B·V⁻¹·sin²θ₁·sin θ₂ = π²·Tr(B)·I` (normalized: `∫U₂BU₂⁻¹ dU₂ =
Tr(B)·I/2`). Via `su2_conj_inv_generic` (the `+i·c·(XB−BX)` odd term vanishes, the `+XBX` term gives `ΣᵢσᵢBσᵢ`). -/
theorem su2_conj_inv_integral (B : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2Quaternion (Real.cos θ₁) ![-(Real.sin θ₁ * Real.cos θ₂), -(Real.sin θ₁ * Real.sin θ₂ * Real.cos φ), -(Real.sin θ₁ * Real.sin θ₂ * Real.sin φ)]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = Real.pi ^ 2 • (Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)) := by
  calc
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2Quaternion (Real.cos θ₁) ![-(Real.sin θ₁ * Real.cos θ₂), -(Real.sin θ₁ * Real.sin θ₂ * Real.cos φ), -(Real.sin θ₁ * Real.sin θ₂ * Real.sin φ)]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Real.cos θ₁ : ℂ) ^ 2 • B + Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B - B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) + su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂ := by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ =>
        intervalIntegral.integral_congr (fun φ _ => by
          have hneg : su2Quaternion (Real.cos θ₁) ![-(Real.sin θ₁ * Real.cos θ₂), -(Real.sin θ₁ * Real.sin θ₂ * Real.cos φ), -(Real.sin θ₁ * Real.sin θ₂ * Real.sin φ)] = (Real.cos θ₁ : ℂ) • 1 - Complex.I • su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] := by
            unfold su2Quaternion
            congr 1
            · simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two]
            · simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two]
              ext i j; fin_cases i <;> fin_cases j <;> simp [Matrix.add_apply, Matrix.smul_apply, smul_eq_mul, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two] <;> ring
          rw [hneg]
          congr 1
          exact su2_conj_inv_generic (Real.cos θ₁ : ℂ) (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) B)))]
    _ = (Real.pi ^ 2 / 2) • B + 0 + (Real.pi ^ 2 / 2) • (su2Pauli1 * B * su2Pauli1 + su2Pauli2 * B * su2Pauli2 + su2Pauli3 * B * su2Pauli3) := by
      rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
          · rw [intervalIntegral.integral_add]
            · congr 1
              · rw [su2_x0_sq_matrix]
              · congr 1
                · -- odd term = 0
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
                    rw [su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply_right]
                    simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two]
                    ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                          · rw [intervalIntegral.integral_add]
                            · rw [intervalIntegral.integral_add]
                              · rw [intervalIntegral.integral_add]
                                · simp [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                                · rw [su2_odd_moment_u1_nested]
                                  · rw [su2_odd_moment_u2_nested]
                                    · rw [su2_odd_moment_u3_nested]
                                      · ring
                                · exact (by continuity : Continuous (fun θ₁ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
                                · exact (by continuity : Continuous (fun θ₁ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.cos θ₂ : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * (Real.cos θ₂ : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (su2Pauli1 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.sin θ₂ * Real.cos φ : ℝ) * (su2Pauli2 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (su2Pauli1 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.sin θ₂ * Real.sin φ : ℝ) * (su2Pauli3 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (su2Pauli1 * B) i j + (Real.sin θ₂ * Real.cos φ : ℝ) * (su2Pauli2 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.sin θ₂ * Real.sin φ : ℝ) * (su2Pauli3 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (su2Pauli1 * B) i j + (Real.sin θ₂ * Real.cos φ : ℝ) * (su2Pauli2 * B) i j + (Real.sin θ₂ * Real.sin φ : ℝ) * (su2Pauli3 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (B * su2Pauli1) i j + (Real.sin θ₂ * Real.cos φ : ℝ) * (B * su2Pauli2) i j + (Real.sin θ₂ * Real.sin φ : ℝ) * (B * su2Pauli3) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (su2Pauli1 * B) i j + (Real.sin θ₂ * Real.cos φ : ℝ) * (su2Pauli2 * B) i j + (Real.sin θ₂ * Real.sin φ : ℝ) * (su2Pauli3 * B) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Complex.I * (Real.cos θ₁ : ℂ) * (Real.sin θ₁ : ℂ) * ((Real.cos θ₂ : ℂ) * (B * su2Pauli1) i j + (Real.sin θ₂ * Real.cos φ : ℝ) * (B * su2Pauli2) i j + (Real.sin θ₂ * Real.sin φ : ℝ) * (B * su2Pauli3) i j) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact su2_xbx_matrix B
            · exact (by continuity : Continuous (fun θ₁ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₁ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B - B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ])) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B - B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) + su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B - B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) + su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => ((Real.cos θ₁ : ℂ) ^ 2 • B) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Complex.I • (Real.cos θ₁ : ℂ) • (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B - B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) + su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    _ = Real.pi ^ 2 • (Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) ℂ)) := by
      rw [su2_pauli_conj_sum]
      ext i j
      fin_cases i <;> fin_cases j <;> simp [Matrix.add_apply, Matrix.smul_apply, Matrix.one_apply_eq, Matrix.trace]
      <;> ring

/-- **The 4-link term 1 (x₀⁴)**: `∫∫∫ cos⁴θ₁·Tr(A·B·C)·sin²θ₁·sin θ₂ = (π²/4)·Tr(A·B·C)`. -/
theorem su2_4link_term1 (A B C : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂ = (Real.pi ^ 2 / 4) * Matrix.trace (A * B * C) := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
  rw [intervalIntegral.integral_const_mul]
  rw [su2_x0_four_nested]
  ring

/-- **The 4-link term 5 (4th-order)**: `∫∫∫ Tr(X·A·X·B·X·C·X)·sin²θ₁·sin θ₂ = (π²/12)·[the three 4-fold
contractions]`. The `X = x⃗·σ⃗` 4th-order term of the 4-link. -/
theorem su2_4link_term5 (A B C : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * C * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (Real.pi ^ 2 / 12) • (Matrix.trace ((2 • Matrix.trace A • 1 - A) * B * (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C)) := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
    rw [su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply]
    rw [Matrix.trace_add, Matrix.trace_add, Matrix.trace_add]
    rw [Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul]
    simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two, Fin.sum_univ_three, complex_I_sq]
    ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
      · rw [intervalIntegral.integral_add]
        · rw [intervalIntegral.integral_add]
          · rw [intervalIntegral.integral_add]
            · -- the 9 diagonal + 18 off-diagonal xᵢxⱼxₖxₗ terms; the 3 contractions survive
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [su2_direction_moment_x1_four]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [su2_direction_moment_x1_sq_x2_sq]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [su2_direction_moment_x1_sq_x2_sq]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
              rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
              rw [intervalIntegral.integral_const_mul]
              rw [su2_direction_moment_x1_four]
              -- now the 3 contractions via the 4-fold lemmas
              rw [show (su2Pauli1 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli1 + su2Pauli1 * A * su2Pauli2 * B * su2Pauli1 * C * su2Pauli2 + su2Pauli1 * A * su2Pauli3 * B * su2Pauli1 * C * su2Pauli3 + su2Pauli2 * A * su2Pauli1 * B * su2Pauli2 * C * su2Pauli1 + su2Pauli2 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli2 + su2Pauli2 * A * su2Pauli3 * B * su2Pauli2 * C * su2Pauli3 + su2Pauli3 * A * su2Pauli1 * B * su2Pauli3 * C * su2Pauli1 + su2Pauli3 * A * su2Pauli2 * B * su2Pauli3 * C * su2Pauli2 + su2Pauli3 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli3) = su2_pauli_conj_sum_four A B C by rfl]
              rw [show (su2Pauli1 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli1 + su2Pauli1 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli1 + su2Pauli1 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli1 + su2Pauli2 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli2 + su2Pauli2 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli2 + su2Pauli2 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli2 + su2Pauli3 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli3 + su2Pauli3 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli3 + su2Pauli3 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli3) = su2_pauli_conj_sum_four_cross A B C by rfl]
              ring
            · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.sin θ₁)^4 * (Real.cos θ₂)^4 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.sin θ₁)^4 * (Real.cos θ₂)^4 * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The generic cross-moment contraction**: `∫ x₀²·Tr(M·X·N·X)·sin²θ₁·sin θ₂ = (π²/12)·Tr(M·(2Tr(N)·I−N))` (via
`∫x₀²xᵢxⱼ = δᵢⱼ·(π²/12)` and `ΣᵢσᵢNσᵢ = 2Tr(N)I−N`). The building block for the 4-link's x₀² terms. -/
theorem su2_x0_sq_conj (M N : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Real.cos θ₁)^2 * Matrix.trace (M * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * N * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (Real.pi ^ 2 / 12) * Matrix.trace (M * ((2 : ℂ) • Matrix.trace N • (1 : Matrix (Fin 2) (Fin 2) ℂ) - N)) := by
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
    rw [su2_pauli_vec_mul_apply_right]
    rw [su2_pauli_vec_mul_apply]
    simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_three, Matrix.mul_apply, Matrix.vecMul, Matrix.vecHead, Matrix.vecTail, Fin.sum_univ_two, complex_I_sq]
    ring)))]
  -- now the integrand is a sum of x₀²·xᵢxⱼ·(constant); the δᵢⱼ diagonal survives
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
            · rw [intervalIntegral.integral_add]
              · rw [intervalIntegral.integral_add]
                · rw [intervalIntegral.integral_add]
                  · simp [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                  · rw [su2_direction_moment_x0_sq_x1_sq]
                    · rw [su2_direction_moment_x0_sq_x2_sq]
                      · rw [su2_direction_moment_x0_sq_x3_sq]
                        · rw [su2_pauli_conj_sum]
                          · ext a e; fin_cases a <;> fin_cases e <;> simp [Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply_eq, Matrix.mul_apply, Matrix.vecMul, Matrix.vecHead, Matrix.vecTail, Fin.sum_univ_two, Matrix.trace, smul_eq_mul] <;> ring_nf <;> simp [complex_I_sq] <;> ring
                  · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * (Real.cos θ₂)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The 4-link trace integral** `∫∫∫ Tr(U₂AU₂BU₂CU₂)·sin²θ₁·sin θ₂`: the SU(2) 4-point function, assembled from
the five term-lemmas. -/
theorem su2_4link_trace_integral (A B C : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B * su2SphereQuaternion θ₁ θ₂ φ * C * su2SphereQuaternion θ₁ θ₂ φ) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (Real.pi ^ 2 / 12) • (- (2 : ℂ) • Matrix.trace (A * B * (2 • Matrix.trace C • 1 - C)) - Matrix.trace (B * (2 • Matrix.trace (C * A) • 1 - C * A)) - (2 : ℂ) • Matrix.trace (B * C * (2 • Matrix.trace A • 1 - A)) + Matrix.trace ((2 • Matrix.trace A • 1 - A) * B * (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C)) := by
  unfold su2SphereQuaternion
  calc
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * C * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace ((su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * B * (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * C * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ])) * (Real.sin θ₁)^2 * Real.sin θ₂ := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
          rw [Matrix.trace_mul_comm]
          ring)))]
    _ = (Real.pi ^ 2 / 12) • (- (2 : ℂ) • Matrix.trace (A * B * (2 • Matrix.trace C • 1 - C)) - Matrix.trace (B * (2 • Matrix.trace (C * A) • 1 - C * A)) - (2 : ℂ) • Matrix.trace (B * C * (2 • Matrix.trace A • 1 - A)) + Matrix.trace ((2 • Matrix.trace A • 1 - A) * B * (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C)) := by
        -- the five-term assembly
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
          have hA := su2_quaternion_conj (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] A
          have hC := su2_quaternion_conj (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] C
          rw [hA, hC]
          rw [Matrix.trace_add, Matrix.trace_add, Matrix.trace_sub, Matrix.trace_sub]
          rw [Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul]
          simp [smul_eq_mul, Matrix.mul_add, Matrix.add_mul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul]
          ring)))]
        -- now split into the five terms via integral_add
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
              · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_add]
                          · rw [intervalIntegral.integral_add]
                            · rw [intervalIntegral.integral_add]
                              · rw [intervalIntegral.integral_add]
                                · -- the five terms
                                  rw [su2_4link_term1 A B C]
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, -(Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (sin θ₁)^2 * sin θ₂ = -(π²/12) * Tr(A*B*(2Tr(C)I−C)) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                                    rw [intervalIntegral.integral_neg]
                                    rw [su2_x0_sq_conj (A * B) C]
                                    ring]
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, -(Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..])) * (sin θ₁)^2 * sin θ₂ = -(π²/4) * Tr(A*B*C) - (π²/12) * Tr(A*B*(2Tr(C)I−C)) - (π²/12) * Tr(B*(2Tr(CA)I−CA)) - (π²/12) * Tr(BC*(2Tr(A)I−A)) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
                                      rw [Matrix.add_mul, Matrix.mul_add]
                                      ring)))]
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                          · rw [intervalIntegral.integral_add]
                                            · rw [intervalIntegral.integral_add]
                                              · rw [intervalIntegral.integral_add]
                                                · rw [intervalIntegral.integral_neg]
                                                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                  · rw [su2_x0_sq_conj (A * B) C]
                                                  · rw [intervalIntegral.integral_neg]
                                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                    · rw [su2_x0_sq_conj B (C * A)]
                                                    · rw [intervalIntegral.integral_neg]
                                                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                      · rw [su2_x0_sq_conj (B * C) A]
                                                      · rw [intervalIntegral.integral_neg]
                                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [← Matrix.mul_assoc, su2_pauli_sq]; simp; ring)))]
                                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                                                        · rw [intervalIntegral.integral_const_mul]
                                                  · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                                  · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, -(Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C) * (sin θ₁)^2 * sin θ₂ = -(π²/12) * Tr(BC*(2Tr(A)I−A)) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                                    rw [intervalIntegral.integral_neg]
                                    rw [su2_x0_sq_conj (B * C) A]
                                    ring]
                                  rw [su2_4link_term5 A B C]
                                  ring
                                · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
                                · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..])) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                        · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..])) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..])) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..]) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..])) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The 4th-order matrix term** `∫∫∫ X·A·X·B·X·C·X·sin²θ₁·sin θ₂ = (π²/12)·[the three contractions]` (the
matrix form; `su2_4link_term5` is its trace). -/
theorem su2_4link_matrix5 (A B C : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * C * su2PauliVec ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (Real.pi ^ 2 / 12) • ((2 • Matrix.trace A • 1 - A) * B * (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C) := by
  ext a e
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
    rw [su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply, su2_pauli_vec_mul_apply]
    simp [su2PauliVec, su2Pauli1, su2Pauli2, su2Pauli3, Fin.sum_univ_two, Fin.sum_univ_three, complex_I_sq]
    ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_add]
          · rw [intervalIntegral.integral_add]
            · rw [intervalIntegral.integral_add]
              · -- the 9 diagonal + off-diagonal terms; 3 contractions survive
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [su2_direction_moment_x1_four]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [su2_direction_moment_x1_sq_x2_sq]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [su2_direction_moment_x1_sq_x2_sq]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [su2_direction_moment_x1_four]
                rw [show (su2Pauli1 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli1 + su2Pauli1 * A * su2Pauli2 * B * su2Pauli1 * C * su2Pauli2 + su2Pauli1 * A * su2Pauli3 * B * su2Pauli1 * C * su2Pauli3 + su2Pauli2 * A * su2Pauli1 * B * su2Pauli2 * C * su2Pauli1 + su2Pauli2 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli2 + su2Pauli2 * A * su2Pauli3 * B * su2Pauli2 * C * su2Pauli3 + su2Pauli3 * A * su2Pauli1 * B * su2Pauli3 * C * su2Pauli1 + su2Pauli3 * A * su2Pauli2 * B * su2Pauli3 * C * su2Pauli2 + su2Pauli3 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli3) = su2_pauli_conj_sum_four A B C by rfl]
                rw [show (su2Pauli1 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli1 + su2Pauli1 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli1 + su2Pauli1 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli1 + su2Pauli2 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli2 + su2Pauli2 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli2 + su2Pauli2 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli2 + su2Pauli3 * A * su2Pauli1 * B * su2Pauli1 * C * su2Pauli3 + su2Pauli3 * A * su2Pauli2 * B * su2Pauli2 * C * su2Pauli3 + su2Pauli3 * A * su2Pauli3 * B * su2Pauli3 * C * su2Pauli3) = su2_pauli_conj_sum_four_cross A B C by rfl]
                simp [Matrix.add_apply, Matrix.smul_apply, Matrix.mul_apply, Matrix.sub_apply, Matrix.one_apply_eq, Matrix.trace, Fin.sum_univ_two, smul_eq_mul]
                ring
              · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.sin θ₁)^6 * (Real.cos θ₂)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The 4-matrix 4-link trace integral** `∫∫∫ Tr(U₂AU₂BU₂CU₂D)·sin²θ₁·sin θ₂` — the 4-matrix generalization. -/
theorem su2_4link4_trace_integral (A B C D : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A * su2SphereQuaternion θ₁ θ₂ φ * B * su2SphereQuaternion θ₁ θ₂ φ * C * su2SphereQuaternion θ₁ θ₂ φ * D) * (Real.sin θ₁)^2 * Real.sin θ₂
      = (Real.pi ^ 2 / 4) • Matrix.trace (A * B * C * D)
        - (Real.pi ^ 2 / 12) • (Matrix.trace ((D * A * B) * (2 • Matrix.trace C • 1 - C)) + Matrix.trace ((A * B) * (2 • Matrix.trace (C * D) • 1 - C * D)) + Matrix.trace ((A * B * C) * (2 • Matrix.trace D • 1 - D)) + Matrix.trace (B * (2 • Matrix.trace (C * D * A) • 1 - C * D * A)) + Matrix.trace ((B * C) * (2 • Matrix.trace (D * A) • 1 - D * A)) + Matrix.trace (A * (2 • Matrix.trace (B * C * D) • 1 - B * C * D)))
        + (Real.pi ^ 2 / 12) • Matrix.trace (((2 • Matrix.trace A • 1 - A) * B * (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C) * D) := by
  unfold su2SphereQuaternion
  calc
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * C * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * D) * (Real.sin θ₁)^2 * Real.sin θ₂
      = ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace ((su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * B * (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * C * su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ]) * D) * (Real.sin θ₁)^2 * Real.sin θ₂ := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
          rw [Matrix.trace_mul_comm]
          ring)))]
    _ = (Real.pi ^ 2 / 4) • Matrix.trace (A * B * C * D) - (Real.pi ^ 2 / 12) • (Matrix.trace ((D * A * B) * (2 • Matrix.trace C • 1 - C)) + Matrix.trace ((A * B) * (2 • Matrix.trace (C * D) • 1 - C * D)) + Matrix.trace ((A * B * C) * (2 • Matrix.trace D • 1 - D)) + Matrix.trace (B * (2 • Matrix.trace (C * D * A) • 1 - C * D * A)) + Matrix.trace ((B * C) * (2 • Matrix.trace (D * A) • 1 - D * A)) + Matrix.trace (A * (2 • Matrix.trace (B * C * D) • 1 - B * C * D))) + (Real.pi ^ 2 / 12) • Matrix.trace (((2 • Matrix.trace A • 1 - A) * B * (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C) * D) := by
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
          have hA := su2_quaternion_conj (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] A
          have hC := su2_quaternion_conj (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] C
          rw [hA, hC]
          rw [Matrix.trace_add, Matrix.trace_add, Matrix.trace_sub, Matrix.trace_sub]
          rw [Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul, Matrix.trace_smul]
          simp [smul_eq_mul, Matrix.mul_add, Matrix.add_mul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul]
          ring)))]
        rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
          · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
            · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
              · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                        · rw [intervalIntegral.integral_add]
                          · rw [intervalIntegral.integral_add]
                            · rw [intervalIntegral.integral_add]
                              · rw [intervalIntegral.integral_add]
                                · -- term1 + the x₀² terms + the 4th-order
                                  rw [su2_4link_term1 A B (C * D)]
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, -(Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..]) * D) * (sin θ₁)^2 * sin θ₂ = -(π²/12) * (Tr((A*B)*(2Tr(C*D)I−C*D)) + Tr((A*B*C)*(2Tr(D)I−D)) + Tr(B*(2Tr(C*D*A)I−C*D*A)) + Tr((B*C)*(2Tr(D*A)I−D*A))) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
                                      rw [Matrix.add_mul, Matrix.mul_add]
                                      ring)))]
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                                          · rw [intervalIntegral.integral_add]
                                            · rw [intervalIntegral.integral_add]
                                              · rw [intervalIntegral.integral_add]
                                                · rw [intervalIntegral.integral_neg]
                                                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                  · rw [su2_x0_sq_conj (A * B) (C * D)]
                                                  · rw [intervalIntegral.integral_neg]
                                                    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                    · rw [su2_x0_sq_conj (A * B * C) D]
                                                    · rw [intervalIntegral.integral_neg]
                                                      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                      · rw [su2_x0_sq_conj B (C * D * A)]
                                                      · rw [intervalIntegral.integral_neg]
                                                        · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                                        · rw [su2_x0_sq_conj (B * C) (D * A)]
                                                        · ring
                                                  · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                                  · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * (Real.sin θ₁)^4 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, -(Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C * D) * (sin θ₁)^2 * sin θ₂ = -(π²/12) * Tr((D*A*B)*(2Tr(C)I−C)) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                    rw [intervalIntegral.integral_neg]
                                    rw [su2_x0_sq_conj (D * A * B) C]
                                    ring]
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, -(Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (sin θ₁)^2 * sin θ₂ = -(π²/12) * Tr(A*(2Tr(B*C*D)I−B*C*D)) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                    rw [intervalIntegral.integral_neg]
                                    rw [su2_x0_sq_conj A (B * C * D)]
                                    ring]
                                  rw [show ∫ θ₁, ∫ θ₂, ∫ φ, Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (sin θ₁)^2 * sin θ₂ = (π²/12) * Tr(((2Tr(A)I−A)*B*(2Tr(C)I−C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C) * D) by
                                    rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [Matrix.mul_assoc]; ring)))]
                                    rw [su2_4link_matrix5 A B C]
                                    simp [Matrix.mul_add, Matrix.add_mul, Matrix.mul_smul, Matrix.smul_mul]
                                    ring]
                                  ring
                                · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
                                · exact (by continuity : Continuous (fun θ₁ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2)).intervalIntegrable 0 Real.pi
                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..]) * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                        · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..]) * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..]) * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2PauliVec ![..] * A * su2PauliVec ![..] * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace (A * B * su2PauliVec ![..] * C * su2PauliVec ![..] * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^4 * Matrix.trace (A * B * C * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Real.cos θ₁)^2 * Matrix.trace ((su2PauliVec ![..] * A + A * su2PauliVec ![..]) * B * (su2PauliVec ![..] * C + C * su2PauliVec ![..]) * D) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The 4-link AABB specialization**: `su2_4link4_trace_integral A A B B = (π²/3)·(4 − Tr(A⁻¹B)²)` (for det 1).
The algebraic core of the n=2 convolution, verified via Cayley–Hamilton + the trace identities. -/
theorem su2_4link4_AA_BB (A B : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.det = 1) (hB : B.det = 1) :
    su2_4link4_trace_integral A A B B = (Real.pi ^ 2 / 3) • (4 - Matrix.trace (A⁻¹ * B)^2) := by
  rw [su2_4link4_trace_integral A A B B]
  rw [su2_pauli_conj_sum_four A A B, su2_pauli_conj_sum_four_cross A A B]
  rw [su2_cayley_hamilton A hA, su2_cayley_hamilton B hB]
  rw [su2_trace_sq_mul A B hA, su2_trace_sq_mul B A hB]
  rw [su2_trace_sq_eq_trace_sq_add_two A hA, su2_trace_sq_eq_trace_sq_add_two B hB]
  rw [su2_trace_inv_mul A B hA]
  simp [Matrix.trace_add, Matrix.trace_sub, Matrix.trace_smul, Matrix.trace_mul_comm, Matrix.trace_one, smul_eq_mul, Matrix.mul_add, Matrix.add_mul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul]
  ring

/-- **The conjugation-average trace**: `∫∫∫ Tr(V·C·V⁻¹·D)·sin²θ₁·sin θ₂ = π²·Tr(C)·Tr(D)` (the trace form of
`su2_conj_inv_integral`). -/
theorem su2_trace_conj_inv (C D : Matrix (Fin 2) (Fin 2) ℂ) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * C * (su2SphereQuaternion θ₁ θ₂ φ)⁻¹ * D) * (Real.sin θ₁)^2 * Real.sin θ₂
      = Real.pi ^ 2 * Matrix.trace C * Matrix.trace D := by
  unfold su2SphereQuaternion
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
    rw [Matrix.trace_mul_comm]
    ring)))]
  rw [← ContinuousLinearMap.integral_comp_comm (f := fun θ₁ => ∫ θ₂, ∫ φ, (su2Quaternion (cos θ₁) ![..] * C * (su2Quaternion (cos θ₁) ![..])⁻¹ * D) * (sin θ₁)^2 * sin θ₂) (by fun_prop : ContinuousLinearMap (Matrix (Fin 2) (Fin 2) ℂ) ℂ)]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [su2_conj_inv_integral C]
  simp [Matrix.trace_smul, Matrix.trace_mul_comm, Matrix.trace_one, smul_eq_mul]
  ring

/-- **The 4th-order trace moment** `∫∫∫ Tr(U₂A)²·Tr(U₂B)²·sin²θ₁·sin θ₂ = (2π²/3)·(2 + Tr(A⁻¹B)²)` (det 1).
The core of the n=2 convolution. -/
theorem su2_trace_fourth_moment (A B : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.det = 1) (hB : B.det = 1) :
    ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A))^2 * (Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B))^2 * (Real.sin θ₁)^2 * Real.sin θ₂
      = (2 * Real.pi ^ 2 / 3) • (2 + Matrix.trace (A⁻¹ * B)^2) := by
  unfold su2SphereQuaternion
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
    rw [su2_trace_sq_eq_trace_sq_add_two (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * A) (by rw [Matrix.det_mul, su2_sphere_det_one, hA]; norm_num)]
    rw [su2_trace_sq_eq_trace_sq_add_two (su2Quaternion (Real.cos θ₁) ![Real.sin θ₁ * Real.cos θ₂, Real.sin θ₁ * Real.sin θ₂ * Real.cos φ, Real.sin θ₁ * Real.sin θ₂ * Real.sin φ] * B) (by rw [Matrix.det_mul, su2_sphere_det_one, hB]; norm_num)]
    ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
      · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
        · rw [intervalIntegral.integral_add]
          · rw [intervalIntegral.integral_add]
            · rw [intervalIntegral.integral_add]
              · -- ∫ Tr(U₂AU₂A)Tr(U₂BU₂B) + 2∫Tr(U₂AU₂A) + 2∫Tr(U₂BU₂B) + 4∫1
                rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * sin θ₂ = π² * Tr(A⁻¹B)^2 + (π²/3) • (4 - Tr(A⁻¹B)^2) by
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
                    rw [su2_trace_identity (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) (by rw [Matrix.det_mul, Matrix.det_mul, su2_sphere_det_one, su2_sphere_det_one, hA, hA]; norm_num)]
                    ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_add))]
                  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_add)]
                    · rw [intervalIntegral.integral_add]
                      · rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * sin θ₂ = (π²/3) • (4 - Tr(A⁻¹B)^2) by
                          rw [su2_4link4_trace_integral A A B B]
                          rw [su2_4link4_AA_BB A B hA hB]]
                        rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), Matrix.trace ((su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A)⁻¹ * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * sin θ₂ = π² * Tr(A⁻¹B)^2 by
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by
                            rw [Matrix.mul_inv_rev, Matrix.mul_inv_rev]
                            rw [show (su2Quaternion (cos θ₁) ![..] * A)⁻¹ = A⁻¹ * (su2Quaternion (cos θ₁) ![..])⁻¹ by rw [Matrix.mul_inv_rev]]
                            rw [Matrix.mul_assoc, Matrix.mul_assoc, Matrix.mul_assoc]
                            rw [show (su2Quaternion (cos θ₁) ![..])⁻¹ * (su2Quaternion (cos θ₁) ![..]) = 1 by rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (by rw [su2_sphere_det_one]; norm_num))]]
                            rw [Matrix.mul_one]
                            ring)))]
                          rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                          rw [su2_trace_conj_inv (B * A⁻¹) (A⁻¹ * B)]
                          rw [Matrix.trace_mul_comm]
                          ring
                        rw [show (π²/3) • (4 - Tr(A⁻¹B)^2) + π² * Tr(A⁻¹B)^2 = π² * Tr(A⁻¹B)^2 + (π²/3) • (4 - Tr(A⁻¹B)^2) by ring]
                        rfl
                      · exact (by continuity : Continuous (fun θ₁ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2)).intervalIntegrable 0 Real.pi
                      · exact (by continuity : Continuous (fun θ₁ : ℝ => Matrix.trace ((su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A)⁻¹ * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                    · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace ((su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A)⁻¹ * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                  · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace ((su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A)⁻¹ * su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
                rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * (sin θ₁)^2 * sin θ₂ = -4 * Real.pi ^ 2 by
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [su2_quaternion_sq_trace]; simp [su2_pauli_sq]; ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                  rw [intervalIntegral.integral_const_mul]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                  rw [intervalIntegral.integral_const_mul]
                  rw [su2_volume_nested]
                  rw [su2_sq_scalar_nested]
                  ring]
                rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * sin θ₂ = -4 * Real.pi ^ 2 by
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by rw [su2_quaternion_sq_trace]; simp [su2_pauli_sq]; ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                  rw [intervalIntegral.integral_const_mul]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                  rw [intervalIntegral.integral_const_mul]
                  rw [su2_volume_nested]
                  rw [su2_sq_scalar_nested]
                  ring]
                rw [show ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), (4 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ = 8 * Real.pi ^ 2 by
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                  rw [intervalIntegral.integral_const_mul]
                  rw [su2_volume_nested]
                  ring]
                ring
              · exact (by continuity : Continuous (fun θ₁ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2)).intervalIntegrable 0 Real.pi
              · exact (by continuity : Continuous (fun θ₁ : ℝ => (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * (sin θ₁)^2)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (4 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (2 : ℂ) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => Matrix.trace (su2Quaternion (cos θ₁) ![..] * A * su2Quaternion (cos θ₁) ![..] * A) * Matrix.trace (su2Quaternion (cos θ₁) ![..] * B * su2Quaternion (cos θ₁) ![..] * B) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (4 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The n=2 character convolution**: `∫ χ₂(U₂A)·χ₂(U₂B) dU₂ = χ₂(A⁻¹B)/3` (the SU(2) adjoint Peter–Weyl
convolution, generalizing `su2_char_conv_n1`). -/
theorem su2_char2_conv (A B : Matrix (Fin 2) (Fin 2) ℂ) (hA : A.det = 1) (hB : B.det = 1) :
    (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ((Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * A))^2 - 1) * ((Matrix.trace (su2SphereQuaternion θ₁ θ₂ φ * B))^2 - 1) * (Real.sin θ₁)^2 * Real.sin θ₂
      = ((Matrix.trace (A⁻¹ * B))^2 - 1) / 3 := by
  unfold su2SphereQuaternion
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
  rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_sub))]
  · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_sub))]
    · rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_sub)]
      · rw [intervalIntegral.integral_sub]
        · rw [intervalIntegral.integral_sub]
          · rw [intervalIntegral.integral_add]
            · rw [su2_char_conv_n1 A A hA]
              rw [show Matrix.trace (A⁻¹ * A) / 2 = 1 by rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (by rw [hA]; norm_num))]; rw [su2_trace_one]; norm_num]
              rw [su2_char_conv_n1 B B hB]
              rw [show Matrix.trace (B⁻¹ * B) / 2 = 1 by rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (by rw [hB]; norm_num))]; rw [su2_trace_one]; norm_num]
              rw [show (1 / (2 * Real.pi ^ 2) : ℂ) • ∫ θ₁ in (0 : ℝ)..Real.pi, ∫ θ₂ in (0 : ℝ)..Real.pi, ∫ φ in (0 : ℝ)..(2 * Real.pi), (1 : ℂ) * (Real.sin θ₁)^2 * Real.sin θ₂ = 1 by
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_congr (fun φ _ => by ring)))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_congr (fun θ₂ _ => intervalIntegral.integral_const_mul))]
                rw [intervalIntegral.integral_congr (fun θ₁ _ => intervalIntegral.integral_const_mul)]
                rw [intervalIntegral.integral_const_mul]
                rw [su2_volume_nested]
                norm_num [Real.pi_ne_zero]
                ring]
              rw [su2_trace_fourth_moment A B hA hB]
              norm_num [Real.pi_ne_zero]
              ring
            · exact (by continuity : Continuous (fun θ₁ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2)).intervalIntegrable 0 Real.pi
            · exact (by continuity : Continuous (fun θ₁ : ℝ => (1 : ℂ) * (sin θ₁)^2)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
          · exact (by continuity : Continuous (fun θ₂ : ℝ => (1 : ℂ) * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
        · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
      · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
    · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (Matrix.trace (su2Quaternion (cos θ₁) ![..] * B))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi
  · exact (by continuity : Continuous (fun θ₂ : ℝ => (Matrix.trace (su2Quaternion (cos θ₁) ![..] * A))^2 * (sin θ₁)^2 * Real.sin θ₂)).intervalIntegrable 0 Real.pi

/-- **The character fusion (Chebyshev recurrence)**: `2·cos θ·sin((n+1)θ) = sin((n+2)θ) + sin(nθ)` — the
`2x·Uₙ(x) = Uₙ₊₁(x) + Uₙ₋₁(x)` recurrence behind the SU(2) Clebsch–Gordan `2⊗(n+1) = (n+2)⊕n`. The induction key for
the general character convolution. -/
theorem su2_char_fusion (n : ℕ) (θ : ℝ) :
    2 * Real.cos θ * Real.sin ((n + 1) * θ) = Real.sin ((n + 2) * θ) + Real.sin (n * θ) := by
  rw [show (n + 2) * θ = (n + 1) * θ + θ by ring]
  rw [show n * θ = (n + 1) * θ - θ by ring]
  rw [Real.sin_add, Real.sin_sub]
  ring

/-- **The φ-integral of `U₂`**: `∫₀^{2π} U₂(a − b·cos φ) dφ = 2π·U₂(a) + 4π·b²` (the n=2 case of the Gegenbauer
φ-reduction; the n≥2 term does NOT collapse to `2π·Uₙ(a)`). -/
theorem su2_chebyshev_phi_integral_2 (a b : ℝ) :
    ∫ φ in (0 : ℝ)..(2 * Real.pi), (4 * (a - b * Real.cos φ)^2 - 1) = 2 * Real.pi * (4 * a^2 - 1) + 4 * Real.pi * b^2 := by
  rw [intervalIntegral.integral_congr (fun φ _ => by ring)]
  rw [intervalIntegral.integral_sub, intervalIntegral.integral_add, intervalIntegral.integral_add]
  · rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_const, intervalIntegral.integral_const, integral_cos_sq_full]
    ring
  · exact (by continuity : Continuous (fun φ : ℝ => 4 * a^2)).intervalIntegrable 0 (2 * Real.pi)
  · exact (by continuity : Continuous (fun φ : ℝ => 4 * (-2 * a * b * Real.cos φ) + 4 * (b * Real.cos φ)^2)).intervalIntegrable 0 (2 * Real.pi)


