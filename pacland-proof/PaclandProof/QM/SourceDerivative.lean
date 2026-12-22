import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Observable-source derivative bounds (Wilson-gap handoff R25–R28)

The physical-distance weighted source expansion (R27). The core: the weighted row norm
`‖L‖_M = sup_x Σ_y exp(M·d(x,y))·L(x,y)` is submultiplicative, so a uniform `‖L‖_M ≤ r < 1` forces the
geometric clustering `Σ_n L^n(x,y) ≤ exp(−M·d(x,y))·r/(1−r)`, giving the source covariance bound
`|Cov| ≤ A_w·exp(−M·dist(A,B))`. This file kernel-checks the scalar weight's triangle inequality; the
submultiplicativity and the geometric sum are the next rungs.
-/

noncomputable section

namespace PaclandProof

/-- **The physical-distance weight obeys a multiplicative triangle inequality.** For `M ≥ 0` and
`d` a metric (here just `d(x,z) ≤ d(x,y) + d(y,z)`), `exp(M·d(x,z)) ≤ exp(M·d(x,y))·exp(M·d(y,z))`
— the scalar fact that makes the weighted row norm submultiplicative (R27). -/
theorem exp_weight_triangle {M d₁ d₂ d₃ : ℝ} (hM : 0 ≤ M) (hd : d₁ ≤ d₂ + d₃) :
    Real.exp (M * d₁) ≤ Real.exp (M * d₂) * Real.exp (M * d₃) := by
  have hle : M * d₁ ≤ M * d₂ + M * d₃ := by
    have h1 : M * d₁ ≤ M * (d₂ + d₃) := mul_le_mul_of_nonneg_left hd hM
    nlinarith [h1]
  have hexp : Real.exp (M * d₁) ≤ Real.exp (M * d₂ + M * d₃) := Real.exp_le_exp.mpr hle
  rwa [Real.exp_add] at hexp

/-- **The geometric tail.** For `0 ≤ r < 1`, `Σ_{n≥1} r^n = r/(1−r)` — the closed form of the
clustering majorant's geometric sum (R27). -/
theorem geometric_tail_closed_form {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) :
    ∑' n : ℕ, r ^ (n + 1) = r / (1 - r) := by
  have h : ‖r‖ < 1 := by
    rw [Real.norm_of_nonneg hr0]
    exact hr1
  calc
    ∑' n : ℕ, r ^ (n + 1) = r * ∑' n : ℕ, r ^ n := by
      rw [← tsum_mul_left]
      refine tsum_congr fun n => ?_
      rw [pow_succ, mul_comm]
    _ = r * (1 - r)⁻¹ := by rw [tsum_geometric_of_norm_lt_one h]
    _ = r / (1 - r) := by rw [div_eq_mul_inv]

/-- **Weighted row-norm submultiplicativity (R27).** For nonnegative `L₁, L₂` and a metric `d`
(triangle inequality), with weighted row-norm bounds `N₁, N₂` (i.e. `∀ x, Σ_y exp(M·d(x,y))·L₁(x,y) ≤ N₁`
and `∀ y, Σ_z exp(M·d(y,z))·L₂(y,z) ≤ N₂`), the product's weighted row norm is bounded by `N₁·N₂`:
`∀ x, Σ_z exp(M·d(x,z))·(L₁L₂)(x,z) ≤ N₁·N₂`. -/
theorem weighted_norm_submultiplicative {ι : Type*} [Fintype ι] [Nonempty ι] [DecidableEq ι]
    (M : ℝ) (hM : 0 ≤ M) (d : ι → ι → ℝ)
    (hd : ∀ x y z, d x z ≤ d x y + d y z)
    (L1 L2 : ι → ι → ℝ) (hL1 : ∀ x y, 0 ≤ L1 x y) (hL2 : ∀ x y, 0 ≤ L2 x y)
    (N1 N2 : ℝ)
    (hN1 : ∀ x, ∑ y, Real.exp (M * d x y) * L1 x y ≤ N1)
    (hN2 : ∀ y, ∑ z, Real.exp (M * d y z) * L2 y z ≤ N2) :
    ∀ x, ∑ z, Real.exp (M * d x z) * (∑ y, L1 x y * L2 y z) ≤ N1 * N2 := by
  have hN2_nonneg : 0 ≤ N2 := by
    let y0 : ι := Classical.arbitrary ι
    exact le_trans
      (Finset.sum_nonneg (fun z _ => mul_nonneg (Real.exp_pos _).le (hL2 y0 z)))
      (hN2 y0)
  intro x
  calc
    ∑ z, Real.exp (M * d x z) * (∑ y, L1 x y * L2 y z)
        = ∑ z, ∑ y, Real.exp (M * d x z) * (L1 x y * L2 y z) := by
          simp [Finset.mul_sum]
    _ ≤ ∑ z, ∑ y, (Real.exp (M * d x y) * Real.exp (M * d y z)) * (L1 x y * L2 y z) := by
          refine Finset.sum_le_sum (fun z _ => ?_)
          refine Finset.sum_le_sum (fun y _ => ?_)
          have hw := exp_weight_triangle hM (hd x y z)
          exact mul_le_mul_of_nonneg_right hw (mul_nonneg (hL1 x y) (hL2 y z))
    _ = ∑ y, Real.exp (M * d x y) * L1 x y * (∑ z, Real.exp (M * d y z) * L2 y z) := by
          rw [Finset.sum_comm]
          simp [Finset.mul_sum, Finset.sum_mul, mul_assoc, mul_left_comm, mul_comm]
    _ ≤ ∑ y, Real.exp (M * d x y) * L1 x y * N2 := by
          refine Finset.sum_le_sum (fun y _ => ?_)
          exact mul_le_mul_of_nonneg_left (hN2 y)
            (mul_nonneg (Real.exp_pos _).le (hL1 x y))
    _ = N2 * (∑ y, Real.exp (M * d x y) * L1 x y) := by
          simp [Finset.mul_sum, mul_assoc, mul_comm]
    _ ≤ N2 * N1 := by
          exact mul_le_mul_of_nonneg_left (hN1 x) hN2_nonneg
    _ = N1 * N2 := by ring

/-- **Weighted one-step decay (R27).** If the weighted row norm is bounded by `r` (here
`exp(M·d(x,y))·L(x,y) ≤ r` for a single entry, which follows from `‖L‖_M ≤ r`), then
`L(x,y) ≤ exp(−M·d(x,y))·r` — the single-step physical-distance decay. Multiplying `exp(−M·d)` cancels
the weight, giving the `qⁿ`-type decay the ordered-deficit reading needs. -/
theorem weighted_step_decay {M dxy Lxy r : ℝ} (hM : 0 ≤ M) (hdxy : 0 ≤ dxy) (hLxy : 0 ≤ Lxy)
    (h : Real.exp (M * dxy) * Lxy ≤ r) :
    Lxy ≤ Real.exp (-(M * dxy)) * r := by
  have hexp_pos : 0 ≤ Real.exp (-(M * dxy)) := (Real.exp_pos _).le
  have h1 : Real.exp (-(M * dxy)) * (Real.exp (M * dxy) * Lxy) ≤
      Real.exp (-(M * dxy)) * r := mul_le_mul_of_nonneg_left h hexp_pos
  have h2 : Real.exp (-(M * dxy)) * Real.exp (M * dxy) = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  nlinarith [h1, h2, hLxy]

/-- **Source derivative, first moment (R26).** For a finite source expansion, the derivative at `s = 0`
of `Σᵢ μᵢ·exp(s·Fᵢ)` is `Σᵢ μᵢ·Fᵢ` — the source derivative equals the mean. This is the first half of
the cumulant identity: the mixed second derivative of `log` then gives the covariance. -/
theorem source_derivative_mean {ι : Type*} [Fintype ι]
    (μ F : ι → ℝ) :
    HasDerivAt (fun s : ℝ => ∑ i, μ i * Real.exp (s * F i)) (∑ i, μ i * F i) 0 := by
  have h_term : ∀ i : ι, HasDerivAt (fun s : ℝ => μ i * Real.exp (s * F i)) (μ i * F i) (0 : ℝ) := by
    intro i
    have h_inner : HasDerivAt (fun s : ℝ => s * F i) (F i) 0 := by
      simpa using (hasDerivAt_id (0 : ℝ)).mul_const (F i)
    have h_exp : HasDerivAt (fun s : ℝ => Real.exp (s * F i)) (F i) 0 := by
      change HasDerivAt (Real.exp ∘ fun s : ℝ => s * F i) (F i) 0
      simpa [zero_mul, Real.exp_zero] using
        HasDerivAt.comp (0 : ℝ) (Real.hasDerivAt_exp (0 * F i)) h_inner
    exact h_exp.const_mul (μ i)
  convert HasDerivAt.sum (fun i (_ : i ∈ (Finset.univ : Finset ι)) => h_term i) using 1
  · ext s
    simp [Finset.sum_apply]

/-- **Source derivative, second moment (R26).** The derivative at `s = 0` of `Σᵢ μᵢ·Fᵢ·exp(s·Fᵢ)`
(the derivative of the derivative) is `Σᵢ μᵢ·Fᵢ²` — the source's second moment. Together with the
first moment this gives the variance `E[F²] − E[F]²`, and by polarization the covariance. -/
theorem source_derivative_second_moment {ι : Type*} [Fintype ι]
    (μ F : ι → ℝ) :
    HasDerivAt (fun s : ℝ => ∑ i, μ i * F i * Real.exp (s * F i)) (∑ i, μ i * (F i) ^ 2) 0 := by
  have h_term : ∀ i : ι, HasDerivAt (fun s : ℝ => μ i * F i * Real.exp (s * F i))
      (μ i * (F i) ^ 2) (0 : ℝ) := by
    intro i
    have h_inner : HasDerivAt (fun s : ℝ => s * F i) (F i) 0 := by
      simpa using (hasDerivAt_id (0 : ℝ)).mul_const (F i)
    have h_exp : HasDerivAt (fun s : ℝ => Real.exp (s * F i)) (F i) 0 := by
      change HasDerivAt (Real.exp ∘ fun s : ℝ => s * F i) (F i) 0
      simpa [zero_mul, Real.exp_zero] using
        HasDerivAt.comp (0 : ℝ) (Real.hasDerivAt_exp (0 * F i)) h_inner
    simpa [mul_assoc, pow_two] using h_exp.const_mul (μ i * F i)
  convert HasDerivAt.sum (fun i (_ : i ∈ (Finset.univ : Finset ι)) => h_term i) using 1
  · ext s
    simp [Finset.sum_apply]

/-- **The covariance (finite probability).** `Cov(F,G) = E[FG] − E[F]E[G]` — the connected second
moment that the mixed source derivative `∂²log E[exp(sF+tG)]/∂s∂t` equals. -/
def covariance {ι : Type*} [Fintype ι] (μ F G : ι → ℝ) : ℝ :=
  (∑ i, μ i * F i * G i) - (∑ i, μ i * F i) * (∑ i, μ i * G i)

/-- **Covariance polarization (R26).** `4·Cov(F,G) = Var(F+G) − Var(F−G)` — the algebraic identity
that recovers the mixed second moment from the two diagonal second moments, which are the source's
second derivatives. -/
theorem covariance_polarization {ι : Type*} [Fintype ι]
    (μ F G : ι → ℝ) :
    4 * covariance μ F G
      = covariance μ (fun i => F i + G i) (fun i => F i + G i)
        - covariance μ (fun i => F i - G i) (fun i => F i - G i) := by
  unfold covariance
  have h1 : (∑ i, μ i * ((F i + G i) * (F i + G i))) =
      (∑ i, μ i * (F i) ^ 2) + 2 * (∑ i, μ i * F i * G i) + (∑ i, μ i * (G i) ^ 2) := by
    ring_nf
    simp [Finset.sum_add_distrib, Finset.sum_mul]
    abel
  have h2 : (∑ i, μ i * ((F i - G i) * (F i - G i))) =
      (∑ i, μ i * (F i) ^ 2) - 2 * (∑ i, μ i * F i * G i) + (∑ i, μ i * (G i) ^ 2) := by
    ring_nf
    simp [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_mul]
    abel
  have h3 : (∑ i, μ i * (F i + G i)) = (∑ i, μ i * F i) + (∑ i, μ i * G i) := by
    simp [Finset.sum_add_distrib, mul_add]
  have h4 : (∑ i, μ i * (F i - G i)) = (∑ i, μ i * F i) - (∑ i, μ i * G i) := by
    simp [Finset.sum_sub_distrib, mul_sub]
  simp only [mul_assoc]
  rw [h1, h2, h3, h4]
  ring

/-- **Two-step decay (R27, path-sum core).** If each of two consecutive steps satisfies the weighted
bound `exp(M·d)·L ≤ r`, then the two-step product decays as `L₁·L₂ ≤ exp(−M·(d₁+d₂))·r²` — the
telescoping that, summed over paths, gives `Σ Lⁿ ≤ exp(−M·d)·r/(1−r)`. -/
theorem two_step_decay {M d₁ d₂ L₁ L₂ r : ℝ} (hL₁ : 0 ≤ L₁) (hL₂ : 0 ≤ L₂) (hr : 0 ≤ r)
    (h1 : Real.exp (M * d₁) * L₁ ≤ r) (h2 : Real.exp (M * d₂) * L₂ ≤ r) :
    L₁ * L₂ ≤ Real.exp (-(M * (d₁ + d₂))) * r ^ 2 := by
  have he₁ : 0 ≤ Real.exp (M * d₁) := (Real.exp_pos _).le
  have he₂ : 0 ≤ Real.exp (M * d₂) := (Real.exp_pos _).le
  have hmul : (Real.exp (M * d₁) * L₁) * (Real.exp (M * d₂) * L₂) ≤ r * r :=
    mul_le_mul h1 h2 (mul_nonneg he₂ hL₂) hr
  have hle : Real.exp (M * d₁) * Real.exp (M * d₂) * (L₁ * L₂) ≤ r ^ 2 := by
    nlinarith [hmul]
  have hexp_sum : Real.exp (M * d₁) * Real.exp (M * d₂) = Real.exp (M * (d₁ + d₂)) := by
    rw [← Real.exp_add]
    congr 1
    ring
  have hle' : Real.exp (M * (d₁ + d₂)) * (L₁ * L₂) ≤ r ^ 2 := by
    rwa [hexp_sum] at hle
  have he_neg : 0 ≤ Real.exp (-(M * (d₁ + d₂))) := (Real.exp_pos _).le
  have hfinal : Real.exp (-(M * (d₁ + d₂))) *
      (Real.exp (M * (d₁ + d₂)) * (L₁ * L₂)) ≤
      Real.exp (-(M * (d₁ + d₂))) * r ^ 2 := mul_le_mul_of_nonneg_left hle' he_neg
  have hcancel : Real.exp (-(M * (d₁ + d₂))) * Real.exp (M * (d₁ + d₂)) = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  calc
    L₁ * L₂ = Real.exp (-(M * (d₁ + d₂))) * Real.exp (M * (d₁ + d₂)) * (L₁ * L₂) := by
      rw [hcancel]
      ring
    _ = Real.exp (-(M * (d₁ + d₂))) * (Real.exp (M * (d₁ + d₂)) * (L₁ * L₂)) := by ring
    _ ≤ Real.exp (-(M * (d₁ + d₂))) * r ^ 2 := hfinal

/-- **The n-step kernel power (recursive).** `powKernel L 0 = identity`, `powKernel L (n+1) x z =
Σ_y powKernel L n x y · L y z` — the matrix power of the transfer kernel. -/
def powKernel {ι : Type*} [Fintype ι] [DecidableEq ι] (L : ι → ι → ℝ) (n : ℕ) (x z : ι) : ℝ :=
  match n with
  | 0 => if x = z then 1 else 0
  | n + 1 => ∑ y, powKernel L n x y * L y z

/-- **The matrix power of a nonnegative kernel is nonnegative.** -/
theorem powKernel_nonneg {ι : Type*} [Fintype ι] [DecidableEq ι]
    {L : ι → ι → ℝ} (hL : ∀ x y, 0 ≤ L x y) :
    ∀ n x y, 0 ≤ powKernel L n x y := by
  intro n
  induction n with
  | zero =>
      intro x y
      by_cases hxy : x = y <;> simp [powKernel, hxy]
  | succ n ih =>
      intro x y
      simp [powKernel]
      exact Finset.sum_nonneg (fun z _ => mul_nonneg (ih x z) (hL z y))

/-- **The weighted row norm of the n-step power is `≤ r^n` (R27, geometric consequence).** By the
submultiplicativity iterated: `‖Lⁿ‖_M ≤ ‖L‖_Mⁿ ≤ rⁿ`. -/
theorem powKernel_row_norm_le {ι : Type*} [Fintype ι] [Nonempty ι] [DecidableEq ι]
    {M r : ℝ} (hM : 0 ≤ M) (hr : 0 ≤ r)
    {d : ι → ι → ℝ} (hd_refl : ∀ x, d x x = 0) (hd : ∀ x y z, d x z ≤ d x y + d y z)
    {L : ι → ι → ℝ} (hL : ∀ x y, 0 ≤ L x y)
    (hstep : ∀ x, ∑ y, Real.exp (M * d x y) * L x y ≤ r) :
    ∀ n x, ∑ y, Real.exp (M * d x y) * powKernel L n x y ≤ r ^ n := by
  intro n
  induction n with
  | zero =>
      intro x
      simp [powKernel, hd_refl x]
  | succ n ih =>
      intro x
      have hsub := weighted_norm_submultiplicative M hM d hd (powKernel L n) L
        (powKernel_nonneg hL n) hL (r ^ n) r
        (fun z => ih z) hstep
      simpa [powKernel, pow_succ, mul_comm] using hsub x

/-- **The pointwise n-step decay (R27).** `exp(M·d(x,y))·Lⁿ(x,y) ≤ rⁿ` — a single summand of the
weighted row norm. Hence `Lⁿ(x,y) ≤ exp(−M·d(x,y))·rⁿ`. -/
theorem powKernel_weighted_decay {ι : Type*} [Fintype ι] [Nonempty ι] [DecidableEq ι]
    {M r : ℝ} (hM : 0 ≤ M) (hr : 0 ≤ r)
    {d : ι → ι → ℝ} (hd_refl : ∀ x, d x x = 0) (hd : ∀ x y z, d x z ≤ d x y + d y z)
    {L : ι → ι → ℝ} (hL : ∀ x y, 0 ≤ L x y)
    (hstep : ∀ x, ∑ y, Real.exp (M * d x y) * L x y ≤ r) :
    ∀ n x y, Real.exp (M * d x y) * powKernel L n x y ≤ r ^ n := by
  intro n x y
  have hrow := powKernel_row_norm_le hM hr hd_refl hd hL hstep n x
  have hpt : Real.exp (M * d x y) * powKernel L n x y ≤
      ∑ w, Real.exp (M * d x w) * powKernel L n x w := by
    exact Finset.single_le_sum (f := fun w => Real.exp (M * d x w) * powKernel L n x w)
      (fun w _ => mul_nonneg (Real.exp_pos _).le (powKernel_nonneg hL n x w))
      (Finset.mem_univ y)
  exact le_trans hpt hrow

/-- **The unweighted n-step decay (R27, geometric consequence).** `Lⁿ(x,y) ≤ exp(−M·d(x,y))·rⁿ` —
the physical-diameter clustering of the n-step kernel power. -/
theorem powKernel_decay {ι : Type*} [Fintype ι] [Nonempty ι] [DecidableEq ι]
    {M r : ℝ} (hM : 0 ≤ M) (hr : 0 ≤ r)
    {d : ι → ι → ℝ} (hd_refl : ∀ x, d x x = 0) (hd : ∀ x y z, d x z ≤ d x y + d y z)
    {L : ι → ι → ℝ} (hL : ∀ x y, 0 ≤ L x y)
    (hstep : ∀ x, ∑ y, Real.exp (M * d x y) * L x y ≤ r) :
    ∀ n x y, powKernel L n x y ≤ Real.exp (-(M * d x y)) * r ^ n := by
  intro n x y
  have hpt := powKernel_weighted_decay hM hr hd_refl hd hL hstep n x y
  have hexp_pos : 0 ≤ Real.exp (-(M * d x y)) := (Real.exp_pos _).le
  have h1 : Real.exp (-(M * d x y)) * (Real.exp (M * d x y) * powKernel L n x y) ≤
      Real.exp (-(M * d x y)) * r ^ n := mul_le_mul_of_nonneg_left hpt hexp_pos
  have hcancel : Real.exp (-(M * d x y)) * Real.exp (M * d x y) = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  calc
    powKernel L n x y = Real.exp (-(M * d x y)) * Real.exp (M * d x y) * powKernel L n x y := by
      rw [hcancel]
      ring
    _ = Real.exp (-(M * d x y)) * (Real.exp (M * d x y) * powKernel L n x y) := by ring
    _ ≤ Real.exp (-(M * d x y)) * r ^ n := h1

end PaclandProof
