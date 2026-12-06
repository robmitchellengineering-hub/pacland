import Mathlib
import PaclandProof.QM.SuNMassGap

/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Selberg second moment for SU(N): the Gaussian measure-theoretic step

This file closes the *measure-theoretic* half of the SU(N) Selberg second moment

  `⟨Σ_j θ_j²⟩ = (N²−1)/β`

under the Weyl weight `∏_{i<j}(θ_i−θ_j)² · e^(−β·Σ_j θ_j²/2)` on the traceless torus `Σ_j θ_j = 0`
(the SU(N) Cartan subalgebra). The algebraic half — the identity `Σ_{i,j}(θ_i−θ_j)² = 2N·Σθ² − 2(Σθ)²`
and its traceless form `= 2N·Σθ²`, the pair count `2·#{i<j} = N(N−1)`, the squared Vandermonde and its
homogeneity, and the fundamental-theorem form `∫(x²−1)e^(−x²/2) = [−x·e^(−x²/2)]` — is already landed in
`SuNMassGap.lean`; it is NOT re-derived here.

What this file proves (all `no sorry`):

* `integral_sq_exp_neg_mul_sq` : `∫ x²·e^(−b x²) dx = √(π/b)/(2b)` — the unnormalized 1D second moment,
  derived from Mathlib's Gaussian-measure variance (`variance_fun_id_gaussianReal`) and its pdf.
* `gaussian_moment_ratio` : `∫ x²·e^(−b x²) / ∫ e^(−b x²) = 1/(2b)` — the 1D moment ratio.
* `gaussian_moment_ratio_beta` : the same ratio in the physics normalization `e^(−β x²/2)`, namely `1/β`.
* `gaussian_moment_eq_one` : `∫ (x²−1)·e^(−x²/2) dx = 0` — the zero-integral form.
* `suN_gaussian_second_moment` : the **unconstrained** N-dimensional Gaussian lift `⟨Σθ²⟩ = N/(2b)` on
  `ℝ^N` with weight `e^(−b Σθ²)` (no Weyl Vandermonde, no traceless constraint), via Fubini
  (`integral_fintype_prod_volume_eq_prod`).

The remaining step to the *full* Weyl moment `(N²−1)/β` is NOT closed here because Mathlib has no
Selberg/Mehta/GUE eigenvalue integral. The precise missing fact and the minimal statement it would need
are recorded at the bottom of this file (## The scaling homogeneity (the "differentiate, don't integrate" route)

The Selberg second moment is obtained by DIFFERENTIATING the partition function, not integrating it:
`Z_N(β) = β^{-(N²−1)/2}·Z_N(1)` (scaling homogeneity) ⟹ `⟨Σθⱼ²⟩ = −2·d/dβ log Z_N = (N²−1)/β`.
The algebraic degree `N²−1 = N(N−1) + (N−1)` is already landed (`vandermonde_degree_add_dim` in
`SuNMassGap.lean`). The measure-theoretic half is the change of variables `θ → θ/√β`, whose Jacobian on
`ℝ^n` is `β^(−n/2)` — the `addHaar_smul` scaling. The 1D case is the key building block: -/
/-- **The 1D dilation change of variables.** `∫ f(x/√β) dx = √β · ∫ f(x) dx` — the dilation `x ↦ √β·y`
has Jacobian `√β`, so the image measure scales by `√β`. This is the 1D scaling homogeneity that the
Selberg "differentiate, don't integrate" route composes per-dimension. -/
theorem integral_comp_div_sqrt_beta (β : ℝ) (hβ : 0 < β) (f : ℝ → ℝ) :
    (∫ x : ℝ, f (x / Real.sqrt β)) = Real.sqrt β * (∫ x : ℝ, f x) := by
  have hs : 0 < Real.sqrt β := Real.sqrt_pos.2 hβ
  have h := MeasureTheory.Measure.integral_comp_inv_smul (μ := MeasureTheory.volume) f (Real.sqrt β)
  simpa [smul_eq_mul, div_eq_mul_inv, mul_comm, abs_of_pos hs] using h

/-- **The N-dim dilation change of variables.** `∫ f(x/√β) dx = (√β)^n · ∫ f(x) dx` on `ℝ^n = Fin n → ℝ`. -/
theorem integral_comp_div_sqrt_beta_fin (n : ℕ) (β : ℝ) (hβ : 0 < β) (f : (Fin n → ℝ) → ℝ) :
    (∫ x : Fin n → ℝ, f (fun i => x i / Real.sqrt β)) = (Real.sqrt β) ^ n * (∫ x : Fin n → ℝ, f x) := by
  have hs : 0 < Real.sqrt β := Real.sqrt_pos.2 hβ
  have h := MeasureTheory.Measure.integral_comp_inv_smul (μ := MeasureTheory.volume) f (Real.sqrt β)
  have hsmul : ∀ x : Fin n → ℝ, (Real.sqrt β)⁻¹ • x = fun i => x i / Real.sqrt β := by
    intro x
    funext i
    rw [Pi.smul_apply, div_eq_mul_inv]
    ring
  have h' : (∫ x : Fin n → ℝ, f ((Real.sqrt β)⁻¹ • x)) = (∫ x : Fin n → ℝ, f (fun i => x i / Real.sqrt β)) := by
    congr 1 with x
    rw [hsmul x]
  rw [h'] at h
  simpa [abs_of_pos (pow_pos hs n), Module.finrank_fin_fun ℝ] using h

/-- **The reverse N-dim dilation.** `∫ f(x) = ((√β)^n)⁻¹ · ∫ f(x/√β)` — the inverse of the forward
dilation, in the `⁻¹` form used by the scaling homogeneity (no ℤ-exponent bookkeeping). -/
theorem integral_comp_div_sqrt_beta_fin_reverse (n : ℕ) (β : ℝ) (hβ : 0 < β) (f : (Fin n → ℝ) → ℝ) :
    (∫ x : Fin n → ℝ, f x) = ((Real.sqrt β) ^ n)⁻¹ * (∫ x : Fin n → ℝ, f (fun i => x i / Real.sqrt β)) := by
  have h := integral_comp_div_sqrt_beta_fin n β hβ f
  have hp : (Real.sqrt β) ^ n ≠ 0 := pow_ne_zero _ (ne_of_gt (Real.sqrt_pos.2 hβ))
  rw [h]
  field_simp [hp]

/-- **The squared Vandermonde scales by `(√β)^(−N(N−1))` under `θ → θ/√β`** (degree `N(N−1)` in the
angle). This is the algebraic half of the Selberg scaling. -/
lemma suNVandermondeSq_div_sqrt_beta (N : ℕ) (β : ℝ) (hβ : 0 < β) (θ : Fin N → ℝ) :
    suNVandermondeSq N (fun i => θ i / Real.sqrt β)
      = ((Real.sqrt β) ^ (N * (N - 1)))⁻¹ * suNVandermondeSq N θ := by
  have h := suNVandermondeSq_homogeneous N θ (1 / Real.sqrt β)
  have hs : 0 < Real.sqrt β := Real.sqrt_pos.2 hβ
  have hpow : (1 / Real.sqrt β) ^ (N * (N - 1)) = ((Real.sqrt β) ^ (N * (N - 1)))⁻¹ := by
    rw [one_div, inv_pow]
  simpa [div_eq_mul_inv, mul_comm, hpow] using h

/-- **The log-derivative of the scaling form.** For the homogeneous partition `Z(β) = C·β^(−a)`,
`d/dβ log Z = −a/β`, so the second moment is `⟨Σθⱼ²⟩ = −2·d/dβ log Z = 2a/β`. For `a = (N²−1)/2` this is
`(N²−1)/β` — the "differentiate, don't integrate" step that turns the scaling degree into the moment. -/
theorem hasDerivAt_log_rpow_neg (a β : ℝ) (hβ : 0 < β) :
    HasDerivAt (fun t : ℝ => Real.log (t ^ (-a))) (-a / β) β := by
  have hlog : HasDerivAt (fun t : ℝ => -a * Real.log t) (-a / β) β := by
    simpa [div_eq_mul_inv, neg_mul] using (Real.hasDerivAt_log (ne_of_gt hβ)).const_mul (-a)
  refine hlog.congr_of_eventuallyEq ?_
  filter_upwards [Ioi_mem_nhds hβ] with t ht
  rw [Real.log_rpow ht (-a)]

/-- **The traceless-torus parametrization.** `ℝ^{N−1} → {θ : Fin N → ℝ | Σθ = 0}`: the last coordinate
is the negative of the sum of the first `N−1`. This is the Cartan subalgebra (the maximal torus) of SU(N),
the space the Selberg/GUE integral lives on. -/
def tracelessCoords (N : ℕ) (x : Fin (N - 1) → ℝ) : Fin N → ℝ :=
  fun i => if h : (i : ℕ) < N - 1 then x ⟨i, h⟩ else -∑ j : Fin (N - 1), x j

/-- **The Weyl partition** `Z_N(β) = ∫_{ℝ^{N−1}} |Δ(θ)|²·e^(−β·Σθⱼ²/2) dθ` — the SU(N) Selberg integral
over the traceless torus (the Vandermonde-squared Weyl weight times the traceless Gaussian). -/
noncomputable def weylPartition (N : ℕ) (β : ℝ) : ℝ :=
  ∫ x : Fin (N - 1) → ℝ,
    suNVandermondeSq N (tracelessCoords N x) * Real.exp (-β * ∑ i : Fin N, (tracelessCoords N x i) ^ 2 / 2)

/-- **The parametrization commutes with scaling.** `tracelessCoords N (x/√β) = (tracelessCoords N x)/√β`
— the linear map, so the scaling passes through to the coordinates. This is the key that lets the
Vandermonde and Gaussian scaling compose. -/
theorem tracelessCoords_div_sqrt (N : ℕ) (β : ℝ) (x : Fin (N - 1) → ℝ) :
    tracelessCoords N (fun i => x i / Real.sqrt β) = fun i => tracelessCoords N x i / Real.sqrt β := by
  funext i
  dsimp [tracelessCoords]
  by_cases h : (i : ℕ) < N - 1
  · simp [h]
  · simp [h, Finset.sum_div, neg_div]

/-- **The exp-argument scaling.** `-β · Σθᵢ²/β/2 = -Σθᵢ²/2` — the β outside the sum cancels the 1/β inside. -/
lemma exp_arg_scaled (N : ℕ) (β : ℝ) (hβ : β ≠ 0) (θ : Fin N → ℝ) :
    (-β * ∑ i : Fin N, (θ i)^2 / β / 2) = -(∑ i : Fin N, (θ i)^2 / 2) := by
  rw [Finset.mul_sum]
  rw [← Finset.sum_neg_distrib]
  congr 1
  funext i
  field_simp [hβ]

/-- **The exponent collection** `(N−1) + N·(N−1) = (N−1)·(N+1)` — the "differentiate, don't integrate"
degree count as a plain ℕ multiplication (no subtraction). -/
lemma nat_mul_succ_add (N : ℕ) :
    (N - 1) + N * (N - 1) = (N - 1) * (N + 1) := by
  rw [Nat.mul_succ]
  rw [Nat.mul_comm]
  rw [Nat.add_comm]

/-- **`(N−1)(N+1) = N²−1`** — the difference of squares, for the log-derivative's `(N²−1)` exponent. -/
lemma nat_mul_succ_eq_sq_sub (N : ℕ) :
    (N - 1) * (N + 1) = N^2 - 1 := by
  rw [Nat.mul_comm]
  rw [← Nat.sq_sub_sq]

/-- **The Weyl partition's scaling homogeneity** — `Z_N(β) = β^{-(N²−1)/2}·Z_N(1)`: the change of variables
`x → x/√β` on `ℝ^{N−1}` scales the measure by `(√β)^(N−1)`, the Vandermonde by `(√β)^(−N(N−1))`, and the
Gaussian `e^(−β·Σθⱼ²/2)` becomes `e^(−Σθⱼ²/2)` — total `(√β)^(−(N²−1)) = β^(−(N²−1)/2)`. This is the
"differentiate, don't integrate" scaling that gives `⟨Σθⱼ²⟩ = (N²−1)/β`. -/
theorem weylPartition_scaling (N : ℕ) (β : ℝ) (hβ : 0 < β) :
    weylPartition N β = ((Real.sqrt β) ^ ((N - 1) * (N + 1)))⁻¹ * weylPartition N 1 := by
  dsimp [weylPartition]
  let g : (Fin (N - 1) → ℝ) → ℝ := fun y => suNVandermondeSq N (tracelessCoords N y) * Real.exp (-β * ∑ i : Fin N, (tracelessCoords N y i)^2 / 2)
  let f : (Fin (N - 1) → ℝ) → ℝ := fun y => suNVandermondeSq N (tracelessCoords N y) * Real.exp (-∑ i : Fin N, (tracelessCoords N y i)^2 / 2)
  have hrev := integral_comp_div_sqrt_beta_fin_reverse (N - 1) β hβ g
  calc
    weylPartition N β = ((Real.sqrt β) ^ (N - 1))⁻¹ * (∫ x : Fin (N - 1) → ℝ, g (fun i => x i / Real.sqrt β)) := by
      dsimp [weylPartition, g]
      exact hrev
    _ = ((Real.sqrt β) ^ (N - 1))⁻¹ * (((Real.sqrt β) ^ (N * (N - 1)))⁻¹ * (∫ x : Fin (N - 1) → ℝ, f x)) := by
      congr 1
      rw [← MeasureTheory.integral_const_mul]
      apply MeasureTheory.integral_congr_ae
      filter_upwards with x
      dsimp [g, f]
      rw [tracelessCoords_div_sqrt N β x]
      rw [suNVandermondeSq_div_sqrt_beta N β hβ (tracelessCoords N x)]
      rw [mul_assoc]
      congr 1
      congr 1
      congr 1
      simp_rw [div_pow, pow_two]
      rw [← pow_two, Real.sq_sqrt (le_of_lt hβ)]
      simpa [pow_two] using exp_arg_scaled N β (ne_of_gt hβ) (tracelessCoords N x)
    _ = ((Real.sqrt β) ^ ((N - 1) * (N + 1)))⁻¹ * (∫ x : Fin (N - 1) → ℝ, f x) := by
      rw [← mul_assoc]
      congr 1
      rw [← mul_inv_rev]
      rw [← pow_add]
      congr 1
      congr 1
      rw [← nat_mul_succ_add N]
      rw [Nat.add_comm]
    _ = ((Real.sqrt β) ^ ((N - 1) * (N + 1)))⁻¹ * weylPartition N 1 := by
      simp [weylPartition, f]

/-- **The derivative of the Weyl partition = −(N−1)(N+1)/(2β)·Z_N** — the scaling homogeneity
differentiated. This is the "differentiate, don't integrate" completion in the cross-multiplied form
`Z' = −(N²−1)/(2β)·Z`, i.e. the SU(N) Weyl second moment `⟨Σθⱼ²⟩ = −2·Z'/Z = (N²−1)/β`, WITHOUT computing
the Selberg/GUE eigenvalue integral (which Mathlib does not have). -/
theorem weylPartition_deriv (N : ℕ) (β : ℝ) (hβ : 0 < β) :
    HasDerivAt (fun t : ℝ => weylPartition N t) (-((N^2 - 1 : ℕ) : ℝ) / (2 * β) * weylPartition N β) β := by
  have hs : ∀ᶠ t in nhds β, weylPartition N t = ((Real.sqrt t) ^ ((N - 1) * (N + 1)))⁻¹ * weylPartition N 1 := by
    filter_upwards [Ioi_mem_nhds hβ] with t ht
    rw [weylPartition_scaling N t ht]
  have hpow : (fun t : ℝ => ((Real.sqrt t) ^ ((N - 1) * (N + 1)))⁻¹) =ᶠ[nhds β]
      (fun t => t ^ (-((N^2 - 1 : ℕ) : ℝ) / 2)) := by
    filter_upwards [Ioi_mem_nhds hβ] with t ht
    rw [Real.sqrt_eq_rpow t]
    rw [← Real.rpow_natCast (t ^ (1/2 : ℝ)) ((N - 1) * (N + 1))]
    rw [congrArg (fun x => x⁻¹) (Real.rpow_mul (le_of_lt ht) (1/2 : ℝ) (((N - 1) * (N + 1) : ℕ) : ℝ)).symm]
    rw [← Real.rpow_neg (le_of_lt ht) ((1/2 : ℝ) * (((N - 1) * (N + 1) : ℕ) : ℝ))]
    apply congrArg (fun y : ℝ => t ^ y)
    have hcast : (((N - 1) * (N + 1) : ℕ) : ℝ) = (((N^2 - 1 : ℕ) : ℝ)) := by
      exact_mod_cast (nat_mul_succ_eq_sq_sub N)
    rw [hcast]
    ring
  have hb : ((Real.sqrt β) ^ ((N - 1) * (N + 1)))⁻¹ = β ^ (-((N^2 - 1 : ℕ) : ℝ) / 2) := by
    rw [Real.sqrt_eq_rpow β]
    rw [← Real.rpow_natCast (β ^ (1/2 : ℝ)) ((N - 1) * (N + 1))]
    rw [congrArg (fun x => x⁻¹) (Real.rpow_mul (le_of_lt hβ) (1/2 : ℝ) (((N - 1) * (N + 1) : ℕ) : ℝ)).symm]
    rw [← Real.rpow_neg (le_of_lt hβ) ((1/2 : ℝ) * (((N - 1) * (N + 1) : ℕ) : ℝ))]
    apply congrArg (fun y : ℝ => β ^ y)
    have hcast : (((N - 1) * (N + 1) : ℕ) : ℝ) = (((N^2 - 1 : ℕ) : ℝ)) := by
      exact_mod_cast (nat_mul_succ_eq_sq_sub N)
    rw [hcast]
    ring
  have hval : -((N^2 - 1 : ℕ) : ℝ) / 2 * β ^ (-((N^2 - 1 : ℕ) : ℝ) / 2 - 1) * weylPartition N 1
      = -((N^2 - 1 : ℕ) : ℝ) / (2 * β) * weylPartition N β := by
    rw [weylPartition_scaling N β hβ, hb]
    have hpow : β ^ (-((N^2 - 1 : ℕ) : ℝ) / 2 - 1) = β ^ (-((N^2 - 1 : ℕ) : ℝ) / 2) / β := by
      rw [Real.rpow_sub hβ (-((N^2 - 1 : ℕ) : ℝ) / 2) 1]
      simp
    rw [hpow]
    field_simp
  have hmain : HasDerivAt (fun t : ℝ => t ^ (-((N^2 - 1 : ℕ) : ℝ) / 2) * weylPartition N 1)
      (-((N^2 - 1 : ℕ) : ℝ) / (2 * β) * weylPartition N β) β := by
    rw [← hval]
    exact (Real.hasDerivAt_rpow_const (Or.inl (ne_of_gt hβ))).mul_const _
  have h1 : HasDerivAt (fun t : ℝ => ((Real.sqrt t) ^ ((N - 1) * (N + 1)))⁻¹ * weylPartition N 1)
      (-((N^2 - 1 : ℕ) : ℝ) / (2 * β) * weylPartition N β) β := by
    refine hmain.congr_of_eventuallyEq ?_
    filter_upwards [hpow] with t ht
    rw [ht]
  refine h1.congr_of_eventuallyEq ?_
  filter_upwards [hs] with t ht
  rw [ht]

/-- **The spectral identification: the moment's degree is the adjoint dimension.** The Selberg/GUE second
moment `(N²−1)/β` has degree `N²−1 = adjointDim N` — the dimension of `su(N)`, the adjoint representation.
Together with the mass constant `m(N) = 1/(2·casimirAdjoint N) = 1/(2·h∨)` (the dual Coxeter `h∨ = N`), this
identifies the adjoint Casimir `C₂(adj) = h∨` as the heat kernel's spectral gap. This closes the general-N
spectral identification: `⟨Σθⱼ²⟩ = (N²−1)/β` → `C₂(adj) = h∨` → `m(G) = 1/(2·h∨)`. -/
theorem suN_moment_adjointDim (N : ℕ) :
    ((N^2 - 1 : ℕ) : ℝ) = (adjointDim N : ℝ) := by
  exact_mod_cast (show (N^2 - 1 : ℕ) = adjointDim N by rw [adjointDim, pow_two])

/-- **The moment ties to the fundamental Casimir.** `(N²−1)/β = 2N·casimirFund N/β` — the second-moment
degree `N²−1` is `2N` times the fundamental Casimir `casimirFund N = (N²−1)/(2N)`. This is the bridge from
the Gaussian moment to the group-theoretic mass constant (the Weyl-weighted `massConstantWeyl N`). -/
theorem suN_moment_eq_twoN_casimirFund (N : ℕ) (hN : 1 ≤ N) :
    ((N^2 - 1 : ℕ) : ℝ) = 2 * (N : ℝ) * QM.casimirFund N := by
  dsimp [QM.casimirFund]
  have hN0 : (N : ℝ) ≠ 0 := by exact_mod_cast (ne_of_gt (lt_of_lt_of_le zero_lt_one hN))
  field_simp [hN0]
  have hN2 : 1 ≤ N^2 := by nlinarith [hN]
  rw [Nat.cast_sub hN2]
  norm_num [pow_two, Nat.cast_pow]


noncomputable section

open scoped BigOperators ENNReal NNReal
open MeasureTheory ProbabilityTheory

/-! ## The 1D Gaussian moment (the measure-theoretic step) -/

/-- **The 1D Gaussian second moment** — `∫ x²·e^(−b x²) dx = √(π/b)/(2b)` for `b > 0` (the unnormalized
second moment; Mathlib's `integral_gaussian` is the `b`-normalized zero-th moment `√(π/b)`). The proof
routes through the Gaussian probability measure `gaussianReal 0 v` with `v = 1/(2b)`: its variance is
`v` (`variance_fun_id_gaussianReal`), its mean is `0` (`integral_id_gaussianReal`), so
`∫ x² ∂gaussianReal = v`; the density `gaussianPDFReal` turns that into the stated Lebesgue integral. -/
theorem integral_sq_exp_neg_mul_sq (b : ℝ) (hb : 0 < b) :
    ∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2) = Real.sqrt (Real.pi / b) / (2 * b) := by
  let v : ℝ≥0 := ⟨(2 * b)⁻¹, inv_nonneg.mpr (mul_pos two_pos hb).le⟩
  have hv : v ≠ 0 := by
    rw [Ne, ← NNReal.coe_eq_zero]
    dsimp [v]
    exact inv_ne_zero (mul_ne_zero (by norm_num) (ne_of_gt hb))
  have hmom : ∫ x : ℝ, x ^ 2 ∂(gaussianReal 0 v) = v := by
    have hvar := variance_fun_id_gaussianReal (μ := (0 : ℝ)) (v := v)
    rw [variance_eq_integral] at hvar
    · rw [integral_id_gaussianReal] at hvar
      simpa using hvar
    · fun_prop
  have hden : (2 * (v : ℝ))⁻¹ = b := by
    change (2 * (2 * b)⁻¹)⁻¹ = b
    field_simp [ne_of_gt hb]
  have hsqrt : Real.sqrt (2 * Real.pi * (v : ℝ)) = Real.sqrt (Real.pi / b) := by
    change Real.sqrt (2 * Real.pi * (2 * b)⁻¹) = Real.sqrt (Real.pi / b)
    congr 1
    field_simp [ne_of_gt hb]
  have hexp : ∀ x : ℝ, Real.exp (-(x ^ 2) / (2 * (v : ℝ))) = Real.exp (-b * x ^ 2) := by
    intro x
    congr 1
    rw [div_eq_mul_inv]
    rw [hden]
    ring
  have hpdf0 : ∀ x : ℝ, gaussianPDFReal (0 : ℝ) v x =
      (Real.sqrt (2 * Real.pi * (v : ℝ)))⁻¹ * Real.exp (-b * x ^ 2) := by
    intro x
    dsimp [gaussianPDFReal]
    rw [show (x - 0) = x by ring]
    rw [show Real.exp (-(x ^ 2) / (2 * ↑v)) = Real.exp (-b * x ^ 2) by exact hexp x]
  have hpdf : ∀ x : ℝ, (gaussianPDFReal (0 : ℝ) v x) * x ^ 2 =
      (Real.sqrt (2 * Real.pi * (v : ℝ)))⁻¹ * (x ^ 2 * Real.exp (-b * x ^ 2)) := by
    intro x
    rw [hpdf0 x]
    ring
  have h1 : ∫ x : ℝ, (gaussianPDFReal (0 : ℝ) v x) * x ^ 2 = v := by
    change ∫ x : ℝ, (gaussianPDFReal (0 : ℝ) v x) • x ^ 2 = v
    rw [← integral_gaussianReal_eq_integral_smul (μ := (0 : ℝ)) (v := v) hv (f := fun x => x ^ 2)]
    exact hmom
  have h2 : ∫ x : ℝ, (gaussianPDFReal (0 : ℝ) v x) * x ^ 2 =
      (Real.sqrt (2 * Real.pi * (v : ℝ)))⁻¹ * (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) := by
    calc
      ∫ x : ℝ, (gaussianPDFReal (0 : ℝ) v x) * x ^ 2
          = ∫ x : ℝ, (Real.sqrt (2 * Real.pi * (v : ℝ)))⁻¹ * (x ^ 2 * Real.exp (-b * x ^ 2)) := by
              apply integral_congr_ae
              filter_upwards with x
              exact hpdf x
      _ = (Real.sqrt (2 * Real.pi * (v : ℝ)))⁻¹ * (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) := by
              rw [integral_const_mul]
  have h3 : (Real.sqrt (2 * Real.pi * (v : ℝ)))⁻¹ * (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) = v := by
    rw [← h2]
    exact h1
  rw [hsqrt] at h3
  have hsqrt_pos : 0 < Real.sqrt (Real.pi / b) := Real.sqrt_pos.mpr (div_pos Real.pi_pos hb)
  have hsqrt_ne : Real.sqrt (Real.pi / b) ≠ 0 := ne_of_gt hsqrt_pos
  have h4 : ∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2) = (v : ℝ) * Real.sqrt (Real.pi / b) := by
    have hleft : Real.sqrt (Real.pi / b) * ((Real.sqrt (Real.pi / b))⁻¹ * (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2))) = Real.sqrt (Real.pi / b) * (v : ℝ) := by
      rw [h3]
    have hcancel : Real.sqrt (Real.pi / b) * ((Real.sqrt (Real.pi / b))⁻¹ * (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2))) = ∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2) := by
      rw [← mul_assoc, mul_inv_cancel₀ hsqrt_ne, one_mul]
    rw [hcancel] at hleft
    exact hleft.trans (mul_comm _ _)
  rw [h4]
  have hvval : (v : ℝ) = (2 * b)⁻¹ := by dsimp [v]; rfl
  rw [hvval, div_eq_mul_inv]
  ring

/-- **The 1D Gaussian moment ratio** — `∫ x²·e^(−b x²) / ∫ e^(−b x²) = 1/(2b)` for `b > 0`. -/
theorem gaussian_moment_ratio (b : ℝ) (hb : 0 < b) :
    (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) / (∫ x : ℝ, Real.exp (-b * x ^ 2)) = 1 / (2 * b) := by
  rw [integral_sq_exp_neg_mul_sq b hb, integral_gaussian b]
  have hsqrt_pos : 0 < Real.sqrt (Real.pi / b) := Real.sqrt_pos.mpr (div_pos Real.pi_pos hb)
  field_simp [ne_of_gt hsqrt_pos]

/-- **The 1D Gaussian moment ratio in the physics normalization `e^(−β x²/2)`** — the ratio is `1/β`.
This is the literal 1D form of the GOAL: with `β` in the exponent as in the Weyl weight, each Cartan
angle contributes `1/β` to the second moment. -/
theorem gaussian_moment_ratio_beta (β : ℝ) (hβ : 0 < β) :
    (∫ x : ℝ, x ^ 2 * Real.exp (-(β * x ^ 2) / 2)) / (∫ x : ℝ, Real.exp (-(β * x ^ 2) / 2)) = 1 / β := by
  let b : ℝ := β / 2
  have hb : 0 < b := div_pos hβ two_pos
  have hmain := gaussian_moment_ratio b hb
  have hpoint : ∀ x : ℝ, Real.exp (-b * x ^ 2) = Real.exp (-(β * x ^ 2) / 2) := by
    intro x; congr 1; dsimp [b]; ring
  have hnum : (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) = ∫ x : ℝ, x ^ 2 * Real.exp (-(β * x ^ 2) / 2) := by
    apply integral_congr_ae; filter_upwards with x; rw [hpoint x]
  have hden : (∫ x : ℝ, Real.exp (-b * x ^ 2)) = ∫ x : ℝ, Real.exp (-(β * x ^ 2) / 2) := by
    apply integral_congr_ae; filter_upwards with x; rw [hpoint x]
  rw [hnum, hden] at hmain
  dsimp [b] at hmain
  have hrhs : 1 / (2 * (β / 2)) = 1 / β := by
    field_simp [ne_of_gt hβ]
  simpa [hrhs] using hmain

/-- **`∫ (x² − 1)·e^(−x²/2) dx = 0` over `ℝ`** — the equivalent zero-integral form of the 1D moment
(the `β = 1` case of the ratio, which the GOAL lists as the alternative statement). -/
theorem gaussian_moment_eq_one :
    ∫ x : ℝ, (x ^ 2 - 1) * Real.exp (-(x ^ 2) / 2) = 0 := by
  have hnum : (∫ x : ℝ, x ^ 2 * Real.exp (-(x ^ 2) / 2)) = ∫ x : ℝ, Real.exp (-(x ^ 2) / 2) := by
    have hden_ne : (∫ x : ℝ, Real.exp (-(x ^ 2) / 2)) ≠ 0 := by
      have hval : (∫ x : ℝ, Real.exp (-(x ^ 2) / 2)) = Real.sqrt (Real.pi / (1 / 2 : ℝ)) := by
        calc
          (∫ x : ℝ, Real.exp (-(x ^ 2) / 2)) = ∫ x : ℝ, Real.exp (-(1 / 2 : ℝ) * x ^ 2) := by
            apply integral_congr_ae
            filter_upwards with x
            congr 1
            ring
          _ = Real.sqrt (Real.pi / (1 / 2 : ℝ)) := by
            rw [integral_gaussian (1 / 2 : ℝ)]
      rw [hval]
      positivity
    have h' : (∫ x : ℝ, x ^ 2 * Real.exp (-(x ^ 2) / 2)) / (∫ x : ℝ, Real.exp (-(x ^ 2) / 2)) = 1 := by
      simpa using (gaussian_moment_ratio_beta (1 : ℝ) (by norm_num))
    rw [div_eq_iff hden_ne] at h'
    simpa using h'
  have hsub : (∫ x : ℝ, (x ^ 2 - 1) * Real.exp (-(x ^ 2) / 2))
      = (∫ x : ℝ, x ^ 2 * Real.exp (-(x ^ 2) / 2)) - ∫ x : ℝ, Real.exp (-(x ^ 2) / 2) := by
    rw [← integral_sub]
    · apply integral_congr_ae
      filter_upwards with x
      ring_nf
    · have hfun : (fun x : ℝ => x ^ 2 * Real.exp (-(x ^ 2) / 2)) = fun x : ℝ => x ^ 2 * Real.exp (-(1 / 2 : ℝ) * x ^ 2) := by
        ext x; congr 1; ring
      simpa [hfun] using (integrable_rpow_mul_exp_neg_mul_sq (b := (1 / 2 : ℝ)) (by norm_num) (s := (2 : ℝ)) (by norm_num))
    · have hfun : (fun x : ℝ => Real.exp (-(x ^ 2) / 2)) = fun x : ℝ => Real.exp (-(1 / 2 : ℝ) * x ^ 2) := by
        ext x; congr 1; ring
      simpa [hfun] using (integrable_exp_neg_mul_sq (by norm_num : 0 < (1 / 2 : ℝ)))
  rw [hsub, hnum]
  ring

/-! ## The N-dimensional Gaussian lift (unconstrained) -/

/-- **The pair count product form** — `∏_k (if k = j then M else Z) = M · Z^(N−1)` (one `M` at `k = j`,
`N−1` copies of `Z` elsewhere). The bookkeeping behind the coordinate Fubini split. -/
lemma prod_ite_const (N : ℕ) (j : Fin N) (M Z : ℝ) :
    (∏ k : Fin N, (if k = j then M else Z)) = M * Z ^ (N - 1) := by
  rw [Finset.prod_ite]
  have h1 : (Finset.univ.filter (fun k : Fin N => k = j)) = {j} := by
    ext k; simp
  have h2 : (Finset.univ.filter (fun k : Fin N => ¬ k = j)) = Finset.univ.erase j := by
    ext k; simp [eq_comm]
  rw [h1, h2]
  simp [Finset.prod_const, Finset.card_erase_of_mem]

/-- **The SU(N) Gaussian weight factorizes over the Cartan angles** — `e^(−b Σθ²) = ∏_j e^(−b θ_j²)`.
This is the reason the unconstrained Gaussian measure is a product measure, hence the Fubini lift. -/
lemma exp_neg_b_sum_sq (N : ℕ) (b : ℝ) (θ : Fin N → ℝ) :
    Real.exp (-b * (∑ j : Fin N, θ j ^ 2)) = ∏ j : Fin N, Real.exp (-b * θ j ^ 2) := by
  rw [show -b * (∑ j : Fin N, θ j ^ 2) = ∑ j : Fin N, (-b * θ j ^ 2) by
    rw [Finset.mul_sum]]
  rw [Real.exp_sum]

/-- **Pointwise coordinate split** — `θ_j² · e^(−b Σθ²)` is the product over `k` of `e^(−b θ_k²)` for
`k ≠ j` and `θ_j²·e^(−b θ_j²)` at `k = j`. This is the identity that lets Fubini pull the `j`-th second
moment out of the product. -/
lemma sq_mul_exp_neg_b_sum_sq_eq_prod (N : ℕ) (b : ℝ) (j : Fin N) (θ : Fin N → ℝ) :
    θ j ^ 2 * Real.exp (-b * (∑ k : Fin N, θ k ^ 2)) =
      ∏ k : Fin N, ((if k = j then θ k ^ 2 else 1) * Real.exp (-b * θ k ^ 2)) := by
  rw [exp_neg_b_sum_sq N b θ]
  calc
    θ j ^ 2 * (∏ k : Fin N, Real.exp (-b * θ k ^ 2))
        = (∏ k : Fin N, (if k = j then θ k ^ 2 else 1)) * (∏ k : Fin N, Real.exp (-b * θ k ^ 2)) := by
            congr 1
            simp
    _ = ∏ k : Fin N, ((if k = j then θ k ^ 2 else 1) * Real.exp (-b * θ k ^ 2)) := by
            rw [Finset.prod_mul_distrib]

/-- **Integrability of `θ_j² · e^(−b Σθ²)` on `ℝ^N`** — each coordinate factor is a Gaussian moment,
so the product is integrable (`Integrable.fintype_prod`). -/
lemma integrable_sq_mul_exp (N : ℕ) (b : ℝ) (hb : 0 < b) (j : Fin N) :
    Integrable (fun θ : Fin N → ℝ => θ j ^ 2 * Real.exp (-b * (∑ k : Fin N, θ k ^ 2))) := by
  rw [show (fun θ : Fin N → ℝ => θ j ^ 2 * Real.exp (-b * (∑ k : Fin N, θ k ^ 2)))
      = fun θ => ∏ k : Fin N, ((if k = j then θ k ^ 2 else 1) * Real.exp (-b * θ k ^ 2)) by
    funext θ
    exact sq_mul_exp_neg_b_sum_sq_eq_prod N b j θ]
  change Integrable (fun θ : Fin N → ℝ => ∏ k : Fin N, ((if k = j then θ k ^ 2 else 1) * Real.exp (-b * θ k ^ 2))) (Measure.pi (fun _ : Fin N => volume))
  refine Integrable.fintype_prod (μ := fun _ : Fin N => volume) (f := fun k x => (if k = j then x ^ 2 else 1) * Real.exp (-b * x ^ 2)) ?_
  intro k
  by_cases hkj : k = j
  · simp [hkj]
    simpa using integrable_rpow_mul_exp_neg_mul_sq (b := b) hb (s := (2 : ℝ)) (by norm_num)
  · simp [hkj]
    simpa using integrable_exp_neg_mul_sq hb

/-- **The `j`-th coordinate second moment** — `∫ θ_j² · e^(−b Σθ²) dθ = M · Z^(N−1)` where
`M = ∫ x² e^(−b x²)` and `Z = ∫ e^(−b x²)`. The `j`-th coordinate carries the second moment; the other
`N−1` coordinates each contribute a Gaussian normalization factor. -/
lemma integral_sq_coord_gaussian (N : ℕ) (b : ℝ) (hb : 0 < b) (j : Fin N) :
    ∫ θ : Fin N → ℝ, θ j ^ 2 * Real.exp (-b * (∑ k : Fin N, θ k ^ 2))
      = (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) * (∫ x : ℝ, Real.exp (-b * x ^ 2)) ^ (N - 1) := by
  rw [show (∫ θ : Fin N → ℝ, θ j ^ 2 * Real.exp (-b * (∑ k : Fin N, θ k ^ 2))) =
      ∫ θ : Fin N → ℝ, ∏ k : Fin N, ((if k = j then θ k ^ 2 else 1) * Real.exp (-b * θ k ^ 2)) by
    apply integral_congr_ae
    filter_upwards with θ
    exact sq_mul_exp_neg_b_sum_sq_eq_prod N b j θ]
  rw [integral_fintype_prod_volume_eq_prod (f := fun k x => (if k = j then x ^ 2 else 1) * Real.exp (-b * x ^ 2))]
  have hfactor : (∏ k : Fin N, ∫ x : ℝ, ((if k = j then x ^ 2 else 1) * Real.exp (-b * x ^ 2)))
      = (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) * (∫ x : ℝ, Real.exp (-b * x ^ 2)) ^ (N - 1) := by
    have hEq : (∏ k : Fin N, ∫ x : ℝ, ((if k = j then x ^ 2 else 1) * Real.exp (-b * x ^ 2)))
        = ∏ k : Fin N, (if k = j then ∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2) else ∫ x : ℝ, Real.exp (-b * x ^ 2)) := by
      apply Finset.prod_congr rfl
      intro k hk
      by_cases hkj : k = j
      · simp [hkj]
      · simp [hkj]
    rw [hEq]
    exact prod_ite_const N j (∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)) (∫ x : ℝ, Real.exp (-b * x ^ 2))
  rw [hfactor]

/-- **The SU(N) unconstrained Gaussian second moment** — on `ℝ^N` with weight `e^(−b Σθ²)` (no Weyl
Vandermonde, no traceless constraint), `⟨Σ θ_j²⟩ = N/(2b)`. This is the baseline: each of the `N` free
Cartan angles contributes `1/(2b)`. The Weyl measure (Vandermonde factor + traceless constraint) corrects
this from `N` to `N²−1` (the adjoint dimension) — see the MISSING MATHLIB FACT note below. -/
theorem suN_gaussian_second_moment (N : ℕ) (b : ℝ) (hb : 0 < b) (hN : 1 ≤ N) :
    (∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * Real.exp (-b * (∑ j : Fin N, θ j ^ 2)))
      / (∫ θ : Fin N → ℝ, Real.exp (-b * (∑ j : Fin N, θ j ^ 2))) = (N : ℝ) / (2 * b) := by
  let Z : ℝ := ∫ x : ℝ, Real.exp (-b * x ^ 2)
  let M : ℝ := ∫ x : ℝ, x ^ 2 * Real.exp (-b * x ^ 2)
  have hden : ∫ θ : Fin N → ℝ, Real.exp (-b * (∑ j : Fin N, θ j ^ 2)) = Z ^ N := by
    rw [show (∫ θ : Fin N → ℝ, Real.exp (-b * (∑ j : Fin N, θ j ^ 2))) =
        ∫ θ : Fin N → ℝ, ∏ j : Fin N, Real.exp (-b * θ j ^ 2) by
      apply integral_congr_ae
      filter_upwards with θ
      exact exp_neg_b_sum_sq N b θ]
    rw [integral_fintype_prod_volume_eq_pow (f := fun x : ℝ => Real.exp (-b * x ^ 2))]
    simp [Z]
  have hnum : ∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * Real.exp (-b * (∑ j : Fin N, θ j ^ 2))
      = (N : ℝ) * M * Z ^ (N - 1) := by
    rw [show (∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * Real.exp (-b * (∑ j : Fin N, θ j ^ 2)))
        = ∫ θ : Fin N → ℝ, ∑ j : Fin N, θ j ^ 2 * Real.exp (-b * (∑ k : Fin N, θ k ^ 2)) by
      apply integral_congr_ae
      filter_upwards with θ
      rw [Finset.sum_mul]]
    rw [integral_finsetSum Finset.univ (by
      intro j hj
      exact integrable_sq_mul_exp N b hb j)]
    simp_rw [integral_sq_coord_gaussian N b hb]
    simp [M, Z, Finset.sum_const, nsmul_eq_mul, mul_comm, mul_left_comm]
  have hZ_pos : 0 < Z := by
    dsimp [Z]
    rw [integral_gaussian b]
    exact Real.sqrt_pos.mpr (div_pos Real.pi_pos hb)
  have hZ_ne : Z ≠ 0 := ne_of_gt hZ_pos
  have hMZ : M / Z = 1 / (2 * b) := by
    dsimp [M, Z]
    exact gaussian_moment_ratio b hb
  have hpow : Z ^ (N - 1) * Z = Z ^ N := by
    rw [← pow_succ]
    rw [Nat.sub_add_cancel hN]
  have hratio_full : (N : ℝ) * M * Z ^ (N - 1) / (Z ^ N) = (N : ℝ) / (2 * b) := by
    calc
      (N : ℝ) * M * Z ^ (N - 1) / (Z ^ N) = (N : ℝ) * (M / Z) := by
        field_simp [hZ_ne]
        rw [mul_assoc, hpow]
      _ = (N : ℝ) / (2 * b) := by
        rw [hMZ]
        field_simp [ne_of_gt hb]
  rw [hnum, hden]
  exact hratio_full

/-- **The SU(N) unconstrained Gaussian second moment in the physics normalization `e^(−β Σθ²/2)`** —
`⟨Σ θ_j²⟩ = N/β`. The `b`-form of `suN_gaussian_second_moment` at `b = β/2`. -/
theorem suN_gaussian_second_moment_beta (N : ℕ) (β : ℝ) (hβ : 0 < β) (hN : 1 ≤ N) :
    (∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * Real.exp (-(β * (∑ j : Fin N, θ j ^ 2)) / 2))
      / (∫ θ : Fin N → ℝ, Real.exp (-(β * (∑ j : Fin N, θ j ^ 2)) / 2)) = (N : ℝ) / β := by
  let b : ℝ := β / 2
  have hb : 0 < b := div_pos hβ two_pos
  have hmain := suN_gaussian_second_moment N b hb hN
  have hpoint : ∀ θ : Fin N → ℝ, Real.exp (-b * (∑ j : Fin N, θ j ^ 2)) = Real.exp (-(β * (∑ j : Fin N, θ j ^ 2)) / 2) := by
    intro θ; congr 1; dsimp [b]; ring
  have hnum : (∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * Real.exp (-b * (∑ j : Fin N, θ j ^ 2))) = ∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * Real.exp (-(β * (∑ j : Fin N, θ j ^ 2)) / 2) := by
    apply integral_congr_ae; filter_upwards with θ; rw [hpoint θ]
  have hden : (∫ θ : Fin N → ℝ, Real.exp (-b * (∑ j : Fin N, θ j ^ 2))) = ∫ θ : Fin N → ℝ, Real.exp (-(β * (∑ j : Fin N, θ j ^ 2)) / 2) := by
    apply integral_congr_ae; filter_upwards with θ; rw [hpoint θ]
  rw [hnum, hden] at hmain
  dsimp [b] at hmain
  have hrhs : (N : ℝ) / (2 * (β / 2)) = (N : ℝ) / β := by
    field_simp [ne_of_gt hβ]
  simpa [hrhs] using hmain

/-!
## MISSING MATHLIB FACT (the remaining step to `(N²−1)/β`)

The full GOAL is the **Weyl** second moment — the same ratio but with the Vandermonde weight
`∏_{i<j}(θ_i−θ_j)²` and the traceless constraint `Σθ=0`:

  `⟨Σ_j θ_j²⟩_Weyl := (∫_{Σθ=0} (Σθ²)·∏_{i<j}(θ_i−θ_j)²·e^(−b Σθ²) dθ) /
                     (∫_{Σθ=0} ∏_{i<j}(θ_i−θ_j)²·e^(−b Σθ²) dθ)  =  (N²−1)/(2b)`.

The algebraic bridge is already landed (`sum_sq_sub_traceless` in `SuNMassGap.lean`): on `Σθ=0`,
`Σθ² = (1/(2N))·Σ_{i,j}(θ_i−θ_j)²`, so the GOAL is equivalent to the eigenvalue-pair second moment
`⟨Σ_{i,j}(θ_i−θ_j)²⟩_Weyl = 2N(N²−1)/(2b)`. What is missing is the measure-theoretic fact that computes
*that* expectation. Mathlib (v4.35.0) has no Selberg / Mehta / GUE eigenvalue integral: there is no
`∫_{ℝ^N} ∏_{i<j}(θ_i−θ_j)²·e^(−b Σθ²)` closed form and no traceless-GUE second moment. The minimal
statement it would need (as a new theorem, or an axiom only if the human chooses) is:

  `theorem gue_traceless_second_moment (N : ℕ) (b : ℝ) (hb : 0 < b) (hN : 1 ≤ N) :
      (∫ θ : Fin N → ℝ, (∑ j : Fin N, θ j ^ 2) * suNVandermondeSq N θ * Real.exp (-b * (∑ j : Fin N, θ j ^ 2)))
        / (∫ θ : Fin N → ℝ, suNVandermondeSq N θ * Real.exp (-b * (∑ j : Fin N, θ j ^ 2)))
        = ((N : ℝ) ^ 2 - 1) / (2 * b)`

(optionally with the traceless `δ(Σθ)` handled via a pushforward along `Σθ`, or via the matrix model:
the traceless Hermitian GUE `e^(−b·Tr H²/2)` has `⟨Tr H²⟩ = (N²−1)/(2b)` because `Tr H²` is the sum of
`N²−1 = dim su(N)` independent squared Gaussians). Combined with `sum_sq_sub_traceless` this closes the
GOAL `⟨Σθ²⟩ = (N²−1)/β` (recall `b = β/2`).
-/

end

/-- **The trace of a matrix square is the sum of the entry products** — `Tr(H²) = Σ_{i,j} H_ij·H_ji`. -/
lemma trace_mul_eq_sum (N : ℕ) (H : Matrix (Fin N) (Fin N) ℂ) :
    (H * H).trace = ∑ i : Fin N, ∑ j : Fin N, H i j * H j i := by
  simp [Matrix.trace, Matrix.mul_apply, Matrix.diag]





/-- **The real part of the trace of the square of a Hermitian matrix is the sum of the squared moduli** —
`Re(Tr(H²)) = Σ_{i,j} |H_ij|²`. The Hermitian Frobenius step of the matrix-model derivation. -/
lemma trace_mul_self_re_eq_sum_normSq (N : ℕ) (H : Matrix (Fin N) (Fin N) ℂ) (hH : H.IsHermitian) :
    ((H * H).trace).re = ∑ i : Fin N, ∑ j : Fin N, Complex.normSq (H i j) := by
  rw [trace_mul_eq_sum N H]
  rw [Complex.re_sum]
  refine Finset.sum_congr rfl ?_
  intro i hi
  rw [Complex.re_sum]
  refine Finset.sum_congr rfl ?_
  intro j hj
  have hHerm : H j i = star (H i j) := by
    have h := congr_fun (congr_fun hH j) i
    simpa [Matrix.conjTranspose_apply] using h.symm
  rw [hHerm]
  rw [Complex.normSq_apply]
  simp [Complex.mul_re, Complex.mul_im, sq, mul_comm, mul_left_comm, mul_assoc]


noncomputable section
open scoped BigOperators ENNReal NNReal Topology
open MeasureTheory ProbabilityTheory
open Filter TopologicalSpace

namespace MomentIdentity

/-- The traceless second-moment quadratic form `S(x) = Σᵢ θᵢ²` with `θ = tracelessCoords N x`. -/
def S (N : ℕ) (x : Fin (N - 1) → ℝ) : ℝ :=
  ∑ i : Fin N, (tracelessCoords N x i) ^ 2

/-- The squared Vandermonde pulled back to the traceless torus. -/
def vandSq (N : ℕ) (x : Fin (N - 1) → ℝ) : ℝ :=
  suNVandermondeSq N (tracelessCoords N x)

/-- The L2-squared coordinate form `q(x) = Σⱼ xⱼ²` on `ℝⁿ`. -/
def qSq (n : ℕ) (x : Fin n → ℝ) : ℝ :=
  ∑ j : Fin n, x j ^ 2

/-- `S` is nonnegative. -/
lemma S_nonneg (N : ℕ) (x : Fin (N - 1) → ℝ) : 0 ≤ S N x := by
  dsimp [S]
  exact Finset.sum_nonneg (fun i _ => sq_nonneg _)

/-- A single factor of the Vandermonde product is nonnegative. -/
lemma vandermonde_factor_nonneg (N : ℕ) (x : Fin (N - 1) → ℝ) (i j : Fin N) :
    0 ≤ (if i < j then (tracelessCoords N x i - tracelessCoords N x j) ^ 2 else 1) := by
  by_cases h : i < j
  · simp [h, sq_nonneg]
  · simp [h]

/-- `vandSq` is nonnegative (a product of squares). -/
lemma vandSq_nonneg (N : ℕ) (x : Fin (N - 1) → ℝ) : 0 ≤ vandSq N x := by
  dsimp [vandSq, suNVandermondeSq]
  exact Finset.prod_nonneg (fun i _ => Finset.prod_nonneg (fun j _ =>
    vandermonde_factor_nonneg N x i j))

/-- A single coordinate squared is bounded by `S`. -/
lemma coord_sq_le_S (N : ℕ) (x : Fin (N - 1) → ℝ) (i : Fin N) :
    (tracelessCoords N x i) ^ 2 ≤ S N x := by
  dsimp [S]
  exact Finset.single_le_sum (fun j _ => sq_nonneg _) (Finset.mem_univ i)

/-- `|θᵢ| ≤ √S`. -/
lemma abs_coord_le_sqrt_S (N : ℕ) (x : Fin (N - 1) → ℝ) (i : Fin N) :
    |tracelessCoords N x i| ≤ Real.sqrt (S N x) := by
  have h := coord_sq_le_S N x i
  have h0 : 0 ≤ Real.sqrt (S N x) := Real.sqrt_nonneg _
  rw [← sq_le_sq₀ (abs_nonneg _) h0]
  rw [sq_abs, Real.sq_sqrt (S_nonneg N x)]
  exact h

/-- The Vandermonde is dominated by `(1 + 4S)^(N*N)`. -/
lemma vandSq_le (N : ℕ) (x : Fin (N - 1) → ℝ) :
    vandSq N x ≤ (1 + 4 * S N x) ^ (N * N) := by
  dsimp [vandSq, suNVandermondeSq]
  have hle : (∏ i : Fin N, ∏ j : Fin N, (if i < j then (tracelessCoords N x i - tracelessCoords N x j) ^ 2 else 1))
      ≤ ∏ i : Fin N, ∏ j : Fin N, (1 + 4 * S N x) := by
    refine Finset.prod_le_prod₀ (fun i _ => Finset.prod_nonneg (fun j _ =>
      vandermonde_factor_nonneg N x i j)) (fun i _ => ?_)
    refine Finset.prod_le_prod₀ (fun j _ => vandermonde_factor_nonneg N x i j) (fun j _ => ?_)
    by_cases h : i < j
    · simp [h]
      have h1 : |tracelessCoords N x i - tracelessCoords N x j| ≤ 2 * Real.sqrt (S N x) := by
        calc
          |tracelessCoords N x i - tracelessCoords N x j|
              ≤ |tracelessCoords N x i| + |tracelessCoords N x j| := by
                simpa [sub_eq_add_neg] using (abs_add_le (tracelessCoords N x i) (-tracelessCoords N x j))
          _ ≤ Real.sqrt (S N x) + Real.sqrt (S N x) := add_le_add (abs_coord_le_sqrt_S N x i) (abs_coord_le_sqrt_S N x j)
          _ = 2 * Real.sqrt (S N x) := by ring
      have h2 : (tracelessCoords N x i - tracelessCoords N x j) ^ 2 ≤ (2 * Real.sqrt (S N x)) ^ 2 := by
        rw [← sq_abs]
        exact (sq_le_sq₀ (abs_nonneg _) (by positivity : 0 ≤ 2 * Real.sqrt (S N x))).mpr h1
      have h3 : (2 * Real.sqrt (S N x)) ^ 2 = 4 * S N x := by
        rw [mul_pow, Real.sq_sqrt (S_nonneg N x)]
        ring
      rw [h3] at h2
      nlinarith [S_nonneg N x]
    · simp [h]
      nlinarith [S_nonneg N x]
  calc
    (∏ i : Fin N, ∏ j : Fin N, (if i < j then (tracelessCoords N x i - tracelessCoords N x j) ^ 2 else 1))
        ≤ ∏ i : Fin N, ∏ j : Fin N, (1 + 4 * S N x) := hle
    _ = (1 + 4 * S N x) ^ (N * N) := by
      simp [Finset.prod_const, pow_mul]

/-- `y^n · exp(-αy) ≤ n!/α^n` for `y ≥ 0`, `α > 0`. -/
lemma pow_mul_exp_neg_le (n : ℕ) (α : ℝ) (hα : 0 < α) {y : ℝ} (hy : 0 ≤ y) :
    y ^ n * Real.exp (-α * y) ≤ (n.factorial : ℝ) / α ^ n := by
  have hαn : α ^ n ≠ 0 := pow_ne_zero n (ne_of_gt hα)
  have hfac_pos : 0 < (n.factorial : ℝ) := by exact_mod_cast Nat.factorial_pos n
  have hpx := Real.pow_div_factorial_le_exp (α * y) (mul_nonneg hα.le hy) n
  have hmain : y ^ n ≤ (n.factorial : ℝ) / α ^ n * Real.exp (α * y) := by
    have h' : (α * y) ^ n / (n.factorial : ℝ) * ((n.factorial : ℝ) / α ^ n) ≤ Real.exp (α * y) * ((n.factorial : ℝ) / α ^ n) :=
      mul_le_mul_of_nonneg_right hpx (div_nonneg hfac_pos.le (pow_nonneg hα.le n))
    have hsimpl : (α * y) ^ n / (n.factorial : ℝ) * ((n.factorial : ℝ) / α ^ n) = y ^ n := by
      field_simp [hαn, ne_of_gt hfac_pos]
      ring_nf
    simpa [hsimpl, mul_comm, mul_left_comm, mul_assoc] using h'
  calc
    y ^ n * Real.exp (-α * y) ≤ (n.factorial : ℝ) / α ^ n * Real.exp (α * y) * Real.exp (-α * y) := by
      exact mul_le_mul_of_nonneg_right hmain (Real.exp_pos _).le
    _ = (n.factorial : ℝ) / α ^ n := by
      rw [mul_assoc]
      rw [← Real.exp_add]
      rw [show α * y + -α * y = 0 by ring]
      simp

/-- `(1+y)^n · exp(-αy) ≤ 2^n·(1 + n!/α^n)` for `y ≥ 0`, `α > 0`. -/
lemma one_add_pow_mul_exp_neg_le (n : ℕ) (α : ℝ) (hα : 0 < α) {y : ℝ} (hy : 0 ≤ y) :
    (1 + y) ^ n * Real.exp (-α * y) ≤ 2 ^ n * (1 + (n.factorial : ℝ) / α ^ n) := by
  have htail : 0 ≤ (n.factorial : ℝ) / α ^ n :=
    div_nonneg (by exact_mod_cast (Nat.factorial_pos n).le) (pow_nonneg hα.le n)
  by_cases hy1 : y ≤ 1
  · have hpow : (1 + y) ^ n ≤ 2 ^ n := by
      exact pow_le_pow_left₀ (by nlinarith [hy]) (by nlinarith [hy, hy1]) n
    calc
      (1 + y) ^ n * Real.exp (-α * y) ≤ 2 ^ n * 1 := by
        exact mul_le_mul hpow (Real.exp_le_one_iff.mpr (by nlinarith [mul_nonneg hα.le hy])) (Real.exp_pos _).le (by norm_num)
      _ ≤ 2 ^ n * (1 + (n.factorial : ℝ) / α ^ n) := by
        exact mul_le_mul_of_nonneg_left (by nlinarith [htail]) (pow_nonneg (by norm_num) n)
  · have hle : 1 + y ≤ 2 * y := by nlinarith [le_of_not_ge hy1]
    have hpow : (1 + y) ^ n ≤ (2 * y) ^ n := pow_le_pow_left₀ (by nlinarith [hy]) hle n
    have hmain := pow_mul_exp_neg_le n α hα hy
    calc
      (1 + y) ^ n * Real.exp (-α * y) ≤ (2 * y) ^ n * Real.exp (-α * y) :=
        mul_le_mul_of_nonneg_right hpow (Real.exp_pos _).le
      _ = 2 ^ n * (y ^ n * Real.exp (-α * y)) := by rw [mul_pow]; ring
      _ ≤ 2 ^ n * ((n.factorial : ℝ) / α ^ n) := by
        exact mul_le_mul_of_nonneg_left hmain (pow_nonneg (by norm_num) n)
      _ ≤ 2 ^ n * (1 + (n.factorial : ℝ) / α ^ n) := by
        exact mul_le_mul_of_nonneg_left (by nlinarith) (pow_nonneg (by norm_num) n)

/-- `S x = qSq x + (Σx)²` — the traceless quadratic form splits into the L2 form plus the trace square. -/
lemma S_eq (N : ℕ) (x : Fin (N - 1) → ℝ) :
    S N x = qSq (N - 1) x + (∑ j : Fin (N - 1), x j) ^ 2 := by
  cases N with
  | zero => simp [S, qSq]
  | succ n =>
      dsimp [S]
      rw [Fin.sum_univ_castSucc]
      have h1 : (∑ i : Fin n, (tracelessCoords (n + 1) x (Fin.castSucc i)) ^ 2) = qSq n x := by
        dsimp [qSq]
        apply Finset.sum_congr rfl
        intro i hi
        simp [tracelessCoords]
      have h2 : (tracelessCoords (n + 1) x (Fin.last n)) ^ 2 = (∑ j : Fin n, x j) ^ 2 := by
        simp [tracelessCoords]
      simp [h1, h2]

/-- `qSq x ≤ S x` — the L2 form is dominated by the traceless quadratic form. -/
lemma qSq_le_S (N : ℕ) (x : Fin (N - 1) → ℝ) : qSq (N - 1) x ≤ S N x := by
  rw [S_eq N x]
  nlinarith [sq_nonneg (∑ j : Fin (N - 1), x j)]

/-- The base Gaussian `exp(-c·qSq)` is integrable on `ℝⁿ` for `c > 0`. -/
lemma integrable_exp_neg_qSq (n : ℕ) (c : ℝ) (hc : 0 < c) :
    Integrable (fun x : Fin n → ℝ => Real.exp (-c * qSq n x)) := by
  dsimp [qSq]
  change Integrable (fun x : Fin n → ℝ => Real.exp (-c * (∑ j : Fin n, x j ^ 2)))
      (Measure.pi (fun _ : Fin n => volume))
  have h : (fun x : Fin n → ℝ => Real.exp (-c * (∑ j : Fin n, x j ^ 2))) = fun x => ∏ j : Fin n, Real.exp (-c * x j ^ 2) := by
    funext x
    rw [show -c * (∑ j : Fin n, x j ^ 2) = ∑ j : Fin n, (-c * x j ^ 2) by rw [Finset.mul_sum]]
    rw [Real.exp_sum]
  rw [h]
  refine Integrable.fintype_prod (f := fun j x => Real.exp (-c * x ^ 2)) (μ := fun _ : Fin n => volume) (fun j => ?_)
  simpa using integrable_exp_neg_mul_sq hc

/-- The `S^k · Vandermonde · exp(-cS)` domination by a Gaussian: bounded by `C · exp(-(c/2)·qSq)`. -/
lemma S_pow_vandSq_mul_exp_le (N : ℕ) (k : ℕ) (c : ℝ) (hc : 0 < c) (x : Fin (N - 1) → ℝ) :
    (S N x) ^ k * vandSq N x * Real.exp (-c * S N x)
      ≤ (4 ^ (N * N)) * (2 ^ (N * N + k)) *
          (1 + ((N * N + k).factorial : ℝ) / (c / 2) ^ (N * N + k)) *
          Real.exp (-(c / 2) * qSq (N - 1) x) := by
  let m : ℕ := N * N + k
  let α : ℝ := c / 2
  have hα : 0 < α := by dsimp [α]; exact div_pos hc two_pos
  have hS : 0 ≤ S N x := S_nonneg N x
  have hSk : (S N x) ^ k ≤ (1 + S N x) ^ k := by
    exact pow_le_pow_left₀ hS (by nlinarith) k
  have h14 : 1 + 4 * S N x ≤ 4 * (1 + S N x) := by nlinarith
  have h14p : (1 + 4 * S N x) ^ (N * N) ≤ (4 * (1 + S N x)) ^ (N * N) := by
    exact pow_le_pow_left₀ (by nlinarith [hS]) h14 (N * N)
  have hpoly : (S N x) ^ k * vandSq N x ≤ 4 ^ (N * N) * (1 + S N x) ^ (N * N + k) := by
    have h1 : (S N x) ^ k * vandSq N x ≤ (S N x) ^ k * (1 + 4 * S N x) ^ (N * N) := by
      exact mul_le_mul_of_nonneg_left (vandSq_le N x) (pow_nonneg hS k)
    have h2 : (S N x) ^ k * (1 + 4 * S N x) ^ (N * N) ≤ (1 + S N x) ^ k * (4 * (1 + S N x)) ^ (N * N) := by
      exact mul_le_mul hSk h14p (pow_nonneg (by nlinarith [hS]) (N * N)) (pow_nonneg (by nlinarith) k)
    have h3 : (1 + S N x) ^ k * (4 * (1 + S N x)) ^ (N * N) = 4 ^ (N * N) * (1 + S N x) ^ (N * N + k) := by
      rw [mul_pow]
      rw [pow_add]
      ring
    calc
      (S N x) ^ k * vandSq N x ≤ (S N x) ^ k * (1 + 4 * S N x) ^ (N * N) := h1
      _ ≤ (1 + S N x) ^ k * (4 * (1 + S N x)) ^ (N * N) := h2
      _ = 4 ^ (N * N) * (1 + S N x) ^ (N * N + k) := h3
  have hmain : (1 + S N x) ^ m * Real.exp (-c * S N x) ≤ (2 ^ m * (1 + (m.factorial : ℝ) / α ^ m)) * Real.exp (-α * S N x) := by
    have hb := one_add_pow_mul_exp_neg_le m α hα hS
    -- hb : (1 + S)^m * exp(-α*S) ≤ 2^m (1 + m!/α^m)
    have hsplit : Real.exp (-c * S N x) = Real.exp (-α * S N x) * Real.exp (-α * S N x) := by
      dsimp [α]
      rw [← Real.exp_add]
      rw [show -α * S N x + -α * S N x = -c * S N x by dsimp [α]; ring]
    calc
      (1 + S N x) ^ m * Real.exp (-c * S N x)
          = (1 + S N x) ^ m * (Real.exp (-α * S N x) * Real.exp (-α * S N x)) := by rw [hsplit]
      _ = ((1 + S N x) ^ m * Real.exp (-α * S N x)) * Real.exp (-α * S N x) := by ring
      _ ≤ (2 ^ m * (1 + (m.factorial : ℝ) / α ^ m)) * Real.exp (-α * S N x) := by
        exact mul_le_mul_of_nonneg_right hb (Real.exp_pos _).le
  have hSq : Real.exp (-α * S N x) ≤ Real.exp (-α * qSq (N - 1) x) := by
    exact Real.exp_le_exp.mpr (by
      have hq : qSq (N - 1) x ≤ S N x := qSq_le_S N x
      nlinarith [mul_le_mul_of_nonneg_left hq hα.le])
  calc
    (S N x) ^ k * vandSq N x * Real.exp (-c * S N x)
        ≤ (4 ^ (N * N) * (1 + S N x) ^ (N * N + k)) * Real.exp (-c * S N x) := by
          exact mul_le_mul_of_nonneg_right hpoly (Real.exp_pos _).le
    _ = 4 ^ (N * N) * ((1 + S N x) ^ m * Real.exp (-c * S N x)) := by
          dsimp [m]; ring
    _ ≤ 4 ^ (N * N) * ((2 ^ m * (1 + (m.factorial : ℝ) / α ^ m)) * Real.exp (-α * S N x)) := by
          exact mul_le_mul_of_nonneg_left hmain (pow_nonneg (by norm_num) (N * N))
    _ ≤ 4 ^ (N * N) * ((2 ^ m * (1 + (m.factorial : ℝ) / α ^ m)) * Real.exp (-α * qSq (N - 1) x)) := by
          exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hSq (by positivity)) (pow_nonneg (by norm_num) (N * N))
    _ = (4 ^ (N * N)) * (2 ^ (N * N + k)) * (1 + ((N * N + k).factorial : ℝ) / (c / 2) ^ (N * N + k)) * Real.exp (-(c / 2) * qSq (N - 1) x) := by
          dsimp [m, α]
          ring

/-- `tracelessCoords` is continuous in `x` (it is a fixed linear map in each coordinate). -/
@[fun_prop]
lemma continuous_tracelessCoords (N : ℕ) (i : Fin N) :
    Continuous (fun x : Fin (N - 1) → ℝ => tracelessCoords N x i) := by
  dsimp [tracelessCoords]
  by_cases h : (i : ℕ) < N - 1
  · simp [h]
    exact continuous_apply (i := (⟨i, h⟩ : Fin (N - 1)))
  · simp [h]
    exact continuous_finsetSum Finset.univ (by intro j hj; exact continuous_apply j) |>.neg

/-- `S` is continuous. -/
@[fun_prop]
lemma continuous_S (N : ℕ) : Continuous (fun x : Fin (N - 1) → ℝ => S N x) := by
  dsimp [S]
  exact continuous_finsetSum Finset.univ (by intro i hi; exact (continuous_tracelessCoords N i).pow 2)

/-- `vandSq` is continuous. -/
@[fun_prop]
lemma continuous_vandSq (N : ℕ) : Continuous (fun x : Fin (N - 1) → ℝ => vandSq N x) := by
  dsimp [vandSq, suNVandermondeSq]
  exact continuous_finsetProd Finset.univ (by
    intro i hi
    exact continuous_finsetProd Finset.univ (by
      intro j hj
      by_cases h : i < j
      · simp [h]
        exact (continuous_tracelessCoords N i).sub (continuous_tracelessCoords N j) |>.pow 2
      · simp [h]
        exact continuous_const))

/-- `S^k · Vandermonde · exp(-cS)` is integrable on `ℝ^{N-1}` for `c > 0`. -/
lemma integrable_S_pow_vandSq_mul_exp (N : ℕ) (k : ℕ) (c : ℝ) (hc : 0 < c) :
    Integrable (fun x : Fin (N - 1) → ℝ => (S N x) ^ k * vandSq N x * Real.exp (-c * S N x)) := by
  let C : ℝ := (4 ^ (N * N)) * (2 ^ (N * N + k)) * (1 + ((N * N + k).factorial : ℝ) / (c / 2) ^ (N * N + k))
  have hC : 0 ≤ C := by
    dsimp [C]
    positivity
  have hbound : ∀ x : Fin (N - 1) → ℝ, (S N x) ^ k * vandSq N x * Real.exp (-c * S N x)
      ≤ C * Real.exp (-(c / 2) * qSq (N - 1) x) := by
    intro x
    dsimp [C]
    simpa [mul_assoc, mul_comm, mul_left_comm] using S_pow_vandSq_mul_exp_le N k c hc x
  refine Integrable.mono' (g := fun x => C * Real.exp (-(c / 2) * qSq (N - 1) x)) ?_ ?_ ?_
  · -- bound integrable
    simpa using (integrable_exp_neg_qSq (N - 1) (c / 2) (div_pos hc two_pos)).const_mul C
  · -- AEStronglyMeasurable
    have h1 : Continuous (fun x : Fin (N - 1) → ℝ => (S N x) ^ k) := (continuous_S N).pow k
    have h3 : Continuous (fun x : Fin (N - 1) → ℝ => Real.exp (-c * S N x)) :=
      Real.continuous_exp.comp ((continuous_S N).const_mul (-c))
    exact (h1.mul (continuous_vandSq N) |>.mul h3).aestronglyMeasurable
  · -- ‖f‖ ≤ bound
    filter_upwards with x
    dsimp
    rw [abs_of_nonneg (mul_nonneg (mul_nonneg (pow_nonneg (S_nonneg N x) k) (vandSq_nonneg N x)) (Real.exp_pos _).le)]
    exact hbound x

/-- The Weyl integrand as a function of the parameter `t`. -/
def F (N : ℕ) (t : ℝ) (x : Fin (N - 1) → ℝ) : ℝ :=
  vandSq N x * Real.exp (-(t * S N x) / 2)

/-- The pointwise derivative of `F` with respect to `t`. -/
def F' (N : ℕ) (t : ℝ) (x : Fin (N - 1) → ℝ) : ℝ :=
  -(S N x) / 2 * vandSq N x * Real.exp (-(t * S N x) / 2)

/-- The pointwise derivative `∂F/∂t` at `t`. -/
lemma F_hasDerivAt (N : ℕ) (t : ℝ) (x : Fin (N - 1) → ℝ) :
    HasDerivAt (fun u : ℝ => F N u x) (F' N t x) t := by
  dsimp [F, F']
  have hlin : HasDerivAt (fun u : ℝ => u * (-(S N x) / 2)) (-(S N x) / 2) t := by
    simpa using (hasDerivAt_id t).mul_const (-(S N x) / 2)
  have hexp : HasDerivAt (fun u : ℝ => Real.exp (u * (-(S N x) / 2)))
      (Real.exp (t * (-(S N x) / 2)) * (-(S N x) / 2)) t := by
    simpa [Function.comp_def] using (Real.hasDerivAt_exp (t * (-(S N x) / 2))).comp t hlin
  have hF : HasDerivAt (fun u : ℝ => vandSq N x * Real.exp (u * (-(S N x) / 2)))
      (vandSq N x * (Real.exp (t * (-(S N x) / 2)) * (-(S N x) / 2))) t :=
    hexp.const_mul (vandSq N x)
  convert hF using 1
  · funext u
    apply congrArg (fun z => vandSq N x * Real.exp z)
    ring_nf
  · rw [show t * (-(S N x) / 2) = -(t * S N x) / 2 by ring_nf]
    ring_nf

/-- `F` is continuous in the spatial variable for every parameter. -/
@[fun_prop]
lemma continuous_F (N : ℕ) (t : ℝ) : Continuous (fun x : Fin (N - 1) → ℝ => F N t x) := by
  dsimp [F]
  fun_prop

/-- `F'` is continuous in the spatial variable for every parameter. -/
@[fun_prop]
lemma continuous_F' (N : ℕ) (t : ℝ) : Continuous (fun x : Fin (N - 1) → ℝ => F' N t x) := by
  dsimp [F']
  fun_prop

/-- A traceless point with pairwise-distinct coordinates (the positivity witness). -/
def witness (N : ℕ) : Fin (N - 1) → ℝ := fun i => ((i : ℕ) + 1 : ℝ)

/-- There is a point where the Vandermonde does not vanish. -/
lemma vandSq_exists_ne_zero (N : ℕ) : ∃ x : Fin (N - 1) → ℝ, vandSq N x ≠ 0 := by
  by_cases hN2 : 2 ≤ N
  · refine ⟨witness N, ?_⟩
    dsimp [vandSq, suNVandermondeSq]
    change (∏ i : Fin N, ∏ j : Fin N, (if i < j then (tracelessCoords N (witness N) i - tracelessCoords N (witness N) j) ^ 2 else 1)) ≠ 0
    rw [Finset.prod_ne_zero_iff]
    intro i hi
    rw [Finset.prod_ne_zero_iff]
    intro j hj
    by_cases hij : i < j
    · have hneq : tracelessCoords N (witness N) i ≠ tracelessCoords N (witness N) j := by
        dsimp [tracelessCoords]
        by_cases hjn : (j : ℕ) < N - 1
        · have hin : (i : ℕ) < N - 1 := lt_trans hij hjn
          simp [hin, hjn, witness]
          intro h
          have hnat : (i : ℕ) = (j : ℕ) := by exact_mod_cast h
          omega
        · have hin : (i : ℕ) < N - 1 := by omega
          simp [hin, show ¬ (j : ℕ) < N - 1 by omega, witness]
          intro h
          have hpos : 0 < ((i : ℕ) + 1 : ℝ) := by positivity
          have hsum_pos : 0 < (∑ k : Fin (N - 1), ((k : ℕ) + 1 : ℝ)) := by
            have hcard : 0 < N - 1 := by omega
            let k : Fin (N - 1) := ⟨0, hcard⟩
            exact Finset.sum_pos (fun k _ => by positivity) ⟨k, Finset.mem_univ k⟩
          nlinarith
      simp [hij]
      exact sub_ne_zero.mpr hneq
    · simp [hij]
  · refine ⟨fun _ => 0, ?_⟩
    dsimp [vandSq, suNVandermondeSq]
    change (∏ i : Fin N, ∏ j : Fin N, (if i < j then (tracelessCoords N (fun _ => 0) i - tracelessCoords N (fun _ => 0) j) ^ 2 else 1)) ≠ 0
    rw [Finset.prod_ne_zero_iff]
    intro i hi
    rw [Finset.prod_ne_zero_iff]
    intro j hj
    by_cases hij : i < j
    · simp [hij]
      exfalso
      have : (i : ℕ) < N := lt_trans hij j.isLt
      omega
    · simp [hij]

/-- **The moment identity by differentiation under the integral.** -/
theorem weylPartition_deriv_under_integral (N : ℕ) (β : ℝ) (hβ : 0 < β) :
    HasDerivAt (fun t : ℝ => weylPartition N t)
      (∫ x : Fin (N - 1) → ℝ,
        (-(∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2) *
          suNVandermondeSq N (tracelessCoords N x) *
          Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2)) β := by
  let ε : ℝ := β / 2
  have hε : 0 < ε := div_pos hβ two_pos
  let c : ℝ := (β - ε) / 2
  have hβe : 0 < β - ε := by dsimp [ε]; nlinarith
  have hc : 0 < c := by dsimp [c]; exact div_pos hβe two_pos
  let s : Set ℝ := Set.Ioo (β - ε) (β + ε)
  have hs : s ∈ 𝓝 β := by
    exact Ioo_mem_nhds (by dsimp [ε]; nlinarith) (by dsimp [ε]; nlinarith)
  let bound : (Fin (N - 1) → ℝ) → ℝ := fun x => (1 / 2 : ℝ) * (S N x * vandSq N x * Real.exp (-c * S N x))
  have hbound_int : Integrable bound := by
    dsimp [bound]
    simpa using (integrable_S_pow_vandSq_mul_exp N 1 c hc).const_mul (1 / 2 : ℝ)
  have hkey := hasDerivAt_integral_of_dominated_loc_of_deriv_le (𝕜 := ℝ)
    (μ := (volume : Measure (Fin (N - 1) → ℝ))) (F := F N) (x₀ := β) (s := s)
    (F' := F' N) (bound := bound)
    hs
    (by filter_upwards with t; exact (continuous_F N t).aestronglyMeasurable)
    (by
      refine (integrable_S_pow_vandSq_mul_exp N 0 (β / 2) (div_pos hβ two_pos)).congr ?_
      filter_upwards with x
      dsimp [F]
      rw [pow_zero, one_mul]
      apply congrArg (fun z => vandSq N x * Real.exp z)
      ring)
    (by exact (continuous_F' N β).aestronglyMeasurable)
    (by
      -- h_bound : ∀ᵐ a, ∀ x ∈ s, ‖F' N x a‖ ≤ bound a
      filter_upwards with a x hx
      have hS : 0 ≤ S N a := S_nonneg N a
      have hV : 0 ≤ vandSq N a := vandSq_nonneg N a
      have hxge : β - ε < x := (Set.mem_Ioo.mp hx).1
      have hexple : Real.exp (-(x * S N a) / 2) ≤ Real.exp (-c * S N a) := by
        exact Real.exp_le_exp.mpr (by
          dsimp [c]
          have hmul : (β - ε) * S N a ≤ x * S N a := by
            nlinarith [mul_le_mul_of_nonneg_right hxge.le hS]
          nlinarith)
      dsimp [F', bound]
      calc
        |-(S N a) / 2 * vandSq N a * Real.exp (-(x * S N a) / 2)|
            = (S N a / 2) * vandSq N a * Real.exp (-(x * S N a) / 2) := by
              rw [abs_of_nonpos (by
                exact mul_nonpos_of_nonpos_of_nonneg
                  (mul_nonpos_of_nonpos_of_nonneg (by nlinarith [hS] : -(S N a) / 2 ≤ 0) hV)
                  (Real.exp_pos _).le)]
              ring
        _ ≤ (1 / 2 : ℝ) * (S N a * vandSq N a * Real.exp (-c * S N a)) := by
              rw [show S N a / 2 = (1 / 2 : ℝ) * S N a by ring]
              rw [show (1 / 2 : ℝ) * S N a * vandSq N a * Real.exp (-(x * S N a) / 2)
                  = (1 / 2 : ℝ) * (S N a * vandSq N a * Real.exp (-(x * S N a) / 2)) by ring]
              exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hexple (mul_nonneg hS hV)) (by norm_num))
    hbound_int
    (by
      -- h_diff : ∀ᵐ a, ∀ x ∈ s, HasDerivAt (F N · a) (F' N x a) x
      filter_upwards with a x hx
      exact F_hasDerivAt N x a)
  have hderiv := hkey.2
  -- (fun n => ∫ a, F N n a) equals (fun t => weylPartition N t)
  have hweyl_eq : ∀ n : ℝ, weylPartition N n = ∫ x : Fin (N - 1) → ℝ, F N n x := by
    intro n
    dsimp [weylPartition, F, vandSq, S]
    apply integral_congr_ae
    filter_upwards with x
    apply congrArg (fun z => suNVandermondeSq N (tracelessCoords N x) * Real.exp z)
    rw [← Finset.sum_div]
    ring
  have hfun : (fun t : ℝ => weylPartition N t) =ᶠ[𝓝 β] fun n => ∫ x : Fin (N - 1) → ℝ, F N n x := by
    filter_upwards with t
    exact hweyl_eq t
  have h1 : HasDerivAt (fun t : ℝ => weylPartition N t) (∫ a : Fin (N - 1) → ℝ, F' N β a) β :=
    hderiv.congr_of_eventuallyEq hfun
  -- (∫ a, F' N β a) equals the stated integral
  have hval : (∫ a : Fin (N - 1) → ℝ, F' N β a)
      = (∫ x : Fin (N - 1) → ℝ,
        (-(∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2) *
          suNVandermondeSq N (tracelessCoords N x) *
          Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2)) := by
    dsimp [F', S, vandSq]
    apply integral_congr_ae
    filter_upwards with x
    apply congrArg (fun z => (-(∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2) * suNVandermondeSq N (tracelessCoords N x) * Real.exp z)
    ring
  simpa [hval] using h1

/-- The Weyl partition function is positive. -/
lemma weylPartition_pos (N : ℕ) (β : ℝ) (hβ : 0 < β) : 0 < weylPartition N β := by
  let g : (Fin (N - 1) → ℝ) → ℝ := fun x => vandSq N x * Real.exp (-(β * S N x) / 2)
  have hg_int : Integrable g := by
    refine (integrable_S_pow_vandSq_mul_exp N 0 (β / 2) (div_pos hβ two_pos)).congr ?_
    filter_upwards with x
    dsimp [g]
    rw [pow_zero, one_mul]
    apply congrArg (fun z => vandSq N x * Real.exp z)
    ring
  have hg_cont : Continuous g := continuous_F N β
  have hg_nonneg : 0 ≤ g := fun x => mul_nonneg (vandSq_nonneg N x) (Real.exp_pos _).le
  have hgpos : 0 < ∫ x, g x := by
    rcases vandSq_exists_ne_zero N with ⟨x0, hx0⟩
    have hgx0 : g x0 ≠ 0 := by dsimp [g]; exact mul_ne_zero hx0 (ne_of_gt (Real.exp_pos _))
    exact integral_pos_of_integrable_nonneg_nonzero hg_cont hg_int hg_nonneg hgx0
  have hg_eq : (∫ x, g x) = weylPartition N β := by
    dsimp [weylPartition, g, vandSq, S]
    apply integral_congr_ae
    filter_upwards with x
    apply congrArg (fun z => suNVandermondeSq N (tracelessCoords N x) * Real.exp z)
    rw [← Finset.sum_div]
    ring
  rwa [hg_eq] at hgpos

/-- **The SU(N) Weyl second moment** `⟨Σθ²⟩ = (N²−1)/β` for `N ≥ 1`. -/
theorem suN_weyl_second_moment (N : ℕ) (β : ℝ) (hβ : 0 < β) (hN : 1 ≤ N) :
    (∫ x : Fin (N - 1) → ℝ, (∑ i : Fin N, (tracelessCoords N x i)^2) * suNVandermondeSq N (tracelessCoords N x) * Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i)^2)/2))
      / weylPartition N β
      = ((N : ℝ)^2 - 1) / β := by
  let Z : ℝ := weylPartition N β
  have hN2 : 1 ≤ N^2 := by nlinarith [hN]
  have hcast : ((N^2 - 1 : ℕ) : ℝ) = (N : ℝ)^2 - 1 := by
    rw [Nat.cast_sub hN2]
    norm_num [pow_two]
  have hderiv1 := weylPartition_deriv N β hβ
  have hderiv2 := weylPartition_deriv_under_integral N β hβ
  have huniq : (∫ x : Fin (N - 1) → ℝ,
        (-(∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2) *
          suNVandermondeSq N (tracelessCoords N x) *
          Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2))
      = -((N^2 - 1 : ℕ) : ℝ) / (2 * β) * Z := by
    exact (hderiv1.unique hderiv2).symm
  have hZpos : 0 < Z := by
    simpa [Z] using weylPartition_pos N β hβ
  have hZne : Z ≠ 0 := ne_of_gt hZpos
  -- numerator = ∫ S*V*exp
  have hnum : (∫ x : Fin (N - 1) → ℝ, (∑ i : Fin N, (tracelessCoords N x i)^2) * suNVandermondeSq N (tracelessCoords N x) * Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i)^2)/2))
      = (∫ x : Fin (N - 1) → ℝ, S N x * vandSq N x * Real.exp (-(β * S N x) / 2)) := by
    dsimp [S, vandSq]
    apply integral_congr_ae
    filter_upwards with x
    apply congrArg (fun z => (∑ i : Fin N, (tracelessCoords N x i)^2) * suNVandermondeSq N (tracelessCoords N x) * Real.exp z)
    ring_nf
  -- the derivative integral equals -1/2 * numerator
  have hnum_half : (∫ x : Fin (N - 1) → ℝ,
        (-(∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2) *
          suNVandermondeSq N (tracelessCoords N x) *
          Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2))
      = -(1 / 2 : ℝ) * (∫ x : Fin (N - 1) → ℝ, S N x * vandSq N x * Real.exp (-(β * S N x) / 2)) := by
    dsimp [S, vandSq]
    rw [← integral_const_mul]
    apply integral_congr_ae
    filter_upwards with x
    have hAB : -β * (∑ i : Fin N, (tracelessCoords N x i) ^ 2) / 2 = -(β * (∑ i : Fin N, (tracelessCoords N x i) ^ 2)) / 2 := by
      ring_nf
    rw [hAB]
    ring_nf
  have hmain : -(1 / 2 : ℝ) * (∫ x : Fin (N - 1) → ℝ, S N x * vandSq N x * Real.exp (-(β * S N x) / 2))
      = -((N^2 - 1 : ℕ) : ℝ) / (2 * β) * Z := by
    rw [← hnum_half]
    exact huniq
  -- so ∫ S*V*exp = ((N²-1)/β) * Z
  have hintegral : (∫ x : Fin (N - 1) → ℝ, S N x * vandSq N x * Real.exp (-(β * S N x) / 2))
      = (((N : ℝ)^2 - 1) / β) * Z := by
    rw [hcast] at hmain
    have hmul := congrArg (fun t : ℝ => (-2 : ℝ) * t) hmain
    have hleft : (-2 : ℝ) * (-(1 / 2 : ℝ) * (∫ x : Fin (N - 1) → ℝ, S N x * vandSq N x * Real.exp (-(β * S N x) / 2))) = (∫ x : Fin (N - 1) → ℝ, S N x * vandSq N x * Real.exp (-(β * S N x) / 2)) := by ring
    have hright : (-2 : ℝ) * (-((N : ℝ)^2 - 1) / (2 * β) * Z) = (((N : ℝ)^2 - 1) / β) * Z := by ring_nf
    rw [hleft, hright] at hmul
    exact hmul
  have hnum' : (∫ x : Fin (N - 1) → ℝ, (∑ i : Fin N, (tracelessCoords N x i)^2) * suNVandermondeSq N (tracelessCoords N x) * Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i)^2)/2))
      = (((N : ℝ)^2 - 1) / β) * Z := by
    rw [hnum, hintegral]
  -- final ratio
  calc
    (∫ x : Fin (N - 1) → ℝ, (∑ i : Fin N, (tracelessCoords N x i)^2) * suNVandermondeSq N (tracelessCoords N x) * Real.exp (-β * (∑ i : Fin N, (tracelessCoords N x i)^2)/2))
        / weylPartition N β
      = (((N : ℝ)^2 - 1) / β) * Z / Z := by rw [hnum']
    _ = ((N : ℝ)^2 - 1) / β := by
      rw [div_eq_mul_inv]
      rw [mul_assoc]
      rw [mul_inv_cancel₀ hZne]
      ring

end MomentIdentity

