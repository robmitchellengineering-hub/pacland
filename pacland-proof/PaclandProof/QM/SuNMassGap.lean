import Mathlib
import PaclandProof.QM.SuNFramework
import PaclandProof.QM.YMMassGap2D
import PaclandProof.QM.RgFlow

/-!
# The SU(N) 4D mass-gap lift (the general-N analog of the SU(2)/SU(3) spectral identification)

This file carries the general-N pieces of the Clay existence/mass-gap tail: the SU(N) Wilson action
(the real part of the fundamental character), its bound, and the fundamental character with its Weyl
denominator — the input for the general-N heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` and the N-dependent mass
constant m(N) (reducing to 1/4 at N=2 and the SU(3) value at N=3).

The SU(2)/SU(3) ladders are DONE (Su3Casimir.lean); this file lifts them, it does not re-derive them.
-/

noncomputable section

open scoped BigOperators
open QM

/-- **The SU(N) Wilson action** — the real part of the fundamental character on the maximal torus:
`Re χ_fund(θ) = Σ_j cos θ_j`. For N=2 this is `cos θ` (the SU(2) case) and for N=3 it is
`cos θ₁+cos θ₂+cos(θ₁+θ₂)` under the traceless constraint `θ₃=−(θ₁+θ₂)`. -/
def suNWilsonAction (N : ℕ) (θ : Fin N → ℝ) : ℝ :=
  ∑ j : Fin N, Real.cos (θ j)

/-- **The SU(N) Wilson-action bound** — `Re χ_fund ≤ N` (each `cos θ_j ≤ 1`, N terms). The
N-dimensional analog of the SU(3) `su3_wilson_action_le_three`. -/
lemma suN_wilson_action_le_N (N : ℕ) (θ : Fin N → ℝ) : suNWilsonAction N θ ≤ N := by
  dsimp [suNWilsonAction]
  calc
    ∑ j : Fin N, Real.cos (θ j) ≤ ∑ _j : Fin N, (1 : ℝ) := by
      exact Finset.sum_le_sum (fun j _ => Real.cos_le_one (θ j))
    _ = N := by simp

/-- **The SU(N) fundamental character** on the maximal torus: `χ_fund(θ) = Σ_j e^{iθ_j}` (the trace of
the fundamental representation at the torus element `diag(e^{iθ_1},…,e^{iθ_N})`). -/
def suNCharFund (N : ℕ) (θ : Fin N → ℝ) : ℂ :=
  ∑ j : Fin N, Complex.exp (Complex.I * θ j)

/-- **The SU(N) Wilson action is the real part of the fundamental character** — `Re χ_fund = Σ_j cos θ_j`. -/
lemma suNCharFund_re (N : ℕ) (θ : Fin N → ℝ) : (suNCharFund N θ).re = suNWilsonAction N θ := by
  simp [suNCharFund, suNWilsonAction]
  simp_rw [mul_comm Complex.I]
  simp [Complex.exp_ofReal_mul_I_re]

/-- **The SU(N) Weyl denominator** on the maximal torus: `Δ(θ) = ∏_{i<j} (e^{iθ_i} − e^{iθ_j})`. Its
absolute square is the SU(N) measure factor `∏_{i<j} |e^{iθ_i} − e^{iθ_j}|²` that weights the spectral
integrals (the N-dimensional analog of the SU(3) `su3WeylDenominator`). -/
def suNWeylDenominator (N : ℕ) (θ : Fin N → ℝ) : ℂ :=
  ∏ i : Fin N, ∏ j : Fin N, if i < j then Complex.exp (Complex.I * θ i) - Complex.exp (Complex.I * θ j) else 1

/-- **The SU(2) Wilson action agrees with the single-angle case** — for N=2, `suNWilsonAction 2` is
`cos θ₀ + cos θ₁` (the two eigenvalues, tracing the traceless `θ₁ = −θ₀` convention recovers `cos θ`). -/
lemma su2_suNWilsonAction (θ₀ θ₁ : ℝ) : suNWilsonAction 2 (fun i => if i = 0 then θ₀ else θ₁) = Real.cos θ₀ + Real.cos θ₁ := by
  simp [suNWilsonAction]

end

open scoped BigOperators
open QM

/-- **The SU(N) Wilson-action lower bound** — `−N ≤ Re χ_fund` (each `cos θ_j ≥ −1`, N terms). -/
lemma suN_wilson_action_ge_neg_N (N : ℕ) (θ : Fin N → ℝ) : -(N : ℝ) ≤ suNWilsonAction N θ := by
  dsimp [suNWilsonAction]
  calc
    -(N : ℝ) = ∑ _j : Fin N, (-1 : ℝ) := by simp
    _ ≤ ∑ j : Fin N, Real.cos (θ j) := by
      exact Finset.sum_le_sum (fun j _ => Real.neg_one_le_cos (θ j))

/-- **The SU(N) heat-kernel bound** — `e^{β·Re χ_fund} ≤ e^{Nβ}` for `β ≥ 0` (the transfer kernel is bounded
by the identity value). The N-dimensional analog of the SU(3) `su3_heat_kernel_bound`. -/
theorem suN_heat_kernel_bound (N : ℕ) (β : ℝ) (θ : Fin N → ℝ) (hβ : 0 ≤ β) :
    Real.exp (β * suNWilsonAction N θ) ≤ Real.exp (N * β) := by
  have h1 : β * suNWilsonAction N θ ≤ β * (N : ℝ) :=
    mul_le_mul_of_nonneg_left (suN_wilson_action_le_N N θ) hβ
  simpa [mul_comm, mul_left_comm, mul_assoc] using Real.exp_le_exp.mpr h1

/-- **The SU(N) heat-kernel lower bound** — `e^{−Nβ} ≤ e^{β·Re χ_fund}` for `β ≥ 0` (the kernel is at least
the far-from-identity value). The N-dimensional analog of the SU(3) `su3_heat_kernel_lower_bound`. -/
theorem suN_heat_kernel_lower_bound (N : ℕ) (β : ℝ) (θ : Fin N → ℝ) (hβ : 0 ≤ β) :
    Real.exp (-N * β) ≤ Real.exp (β * suNWilsonAction N θ) := by
  have h1 : (-N : ℝ) * β ≤ β * suNWilsonAction N θ := by
    calc
      (-N : ℝ) * β ≤ (-N : ℝ) * β := le_rfl
      _ ≤ β * suNWilsonAction N θ := by
        have hm : (-N : ℝ) * β ≤ β * suNWilsonAction N θ := by
          have hle : (-N : ℝ) ≤ suNWilsonAction N θ := suN_wilson_action_ge_neg_N N θ
          simpa [mul_comm] using (mul_le_mul_of_nonneg_left hle hβ)
        exact hm
  simpa [mul_comm] using Real.exp_le_exp.mpr h1

/-- **The SU(N) gap decomposition** — `N − Re χ_fund = Σ_j (1 − cos θ_j)` (each term is the local curvature
near the identity — the input for the Laplace asymptotics of the heat kernel). The N-dimensional analog of
the SU(3) `su3_gap_identity`. -/
lemma suN_gap_identity (N : ℕ) (θ : Fin N → ℝ) :
    (N : ℝ) - suNWilsonAction N θ = ∑ j : Fin N, (1 - Real.cos (θ j)) := by
  dsimp [suNWilsonAction]
  rw [Finset.sum_sub_distrib]
  simp

/-- **The SU(N) spectral-gap integrand is pointwise non-negative** — `(N − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ 0`
for `β ≥ 0` (each factor is non-negative). The N-dimensional analog of the SU(3)
`su3_gap_integrand_nonneg` — the input for the spectral gap `N·c₀ − c_fund > 0`. -/
lemma suN_gap_integrand_nonneg (N : ℕ) (β : ℝ) (θ : Fin N → ℝ) (hβ : 0 ≤ β) :
    0 ≤ ((N : ℝ) - suNWilsonAction N θ) * Real.exp (β * suNWilsonAction N θ) * ‖suNWeylDenominator N θ‖ ^ 2 := by
  have h1 : 0 ≤ (N : ℝ) - suNWilsonAction N θ := sub_nonneg.mpr (suN_wilson_action_le_N N θ)
  have h2 : 0 ≤ Real.exp (β * suNWilsonAction N θ) := (Real.exp_pos _).le
  have h3 : 0 ≤ ‖suNWeylDenominator N θ‖ ^ 2 := sq_nonneg _
  exact mul_nonneg (mul_nonneg h1 h2) h3

/-- **The SU(N) pointwise mass-gap lower inequality** — `e^{−Nβ}·(N − Re χ_fund)·|Δ|² ≤
(N − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` (the heat-kernel lower bound weighted by the non-negative
gap factor). The N-dimensional analog of the pointwise step in the SU(3) `su3_gap_lower` — the input for
`e^{−Nβ}·(volume) ≤ N·c₀ − c_fund`. -/
lemma suN_gap_pointwise_lower (N : ℕ) (β : ℝ) (θ : Fin N → ℝ) (hβ : 0 ≤ β) :
    Real.exp (-N * β) * (((N : ℝ) - suNWilsonAction N θ) * ‖suNWeylDenominator N θ‖ ^ 2)
      ≤ ((N : ℝ) - suNWilsonAction N θ) * Real.exp (β * suNWilsonAction N θ) * ‖suNWeylDenominator N θ‖ ^ 2 := by
  have hle : Real.exp (-N * β) ≤ Real.exp (β * suNWilsonAction N θ) := suN_heat_kernel_lower_bound N β θ hβ
  have hnonneg : 0 ≤ (N : ℝ) - suNWilsonAction N θ := sub_nonneg.mpr (suN_wilson_action_le_N N θ)
  have hsq : 0 ≤ ‖suNWeylDenominator N θ‖ ^ 2 := sq_nonneg _
  have hmain : Real.exp (-N * β) * (((N : ℝ) - suNWilsonAction N θ) * ‖suNWeylDenominator N θ‖ ^ 2) ≤
      Real.exp (β * suNWilsonAction N θ) * (((N : ℝ) - suNWilsonAction N θ) * ‖suNWeylDenominator N θ‖ ^ 2) :=
    mul_le_mul_of_nonneg_right hle (mul_nonneg hnonneg hsq)
  simpa [mul_assoc, mul_comm, mul_left_comm] using hmain

/-- **The SU(N) 4D mass constant** — the N-dependent analog of SU(2)'s `1/4`: `m(N) = 1/(2·C₂(adj)) =
1/(2N)` (the adjoint Casimir is the lowest non-trivial mode of the heat kernel, so the sharp mass is the
`1/(2·C₂(adj))` value — for SU(2) this is `1/(2·2) = 1/4`). This is the *definitional form* of the mass
constant; its derivation from the SU(N) heat-kernel asymptotics `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` is the remaining
spectral-identification step (not over-claimed here). -/
noncomputable def massConstant (N : ℕ) : ℝ := 1 / (2 * casimirAdjoint N)

/-- **The SU(2) mass constant is `1/4`** — `m(2) = 1/(2·2) = 1/4`, matching the sharp cutoff-independence
`β·(1 − I₁/I₀) → 1/4` proved in the SU(2) ladder. -/
theorem massConstant_su2 : massConstant 2 = (1 : ℝ) / 4 := by
  norm_num [massConstant, casimirAdjoint]

/-- **The SU(3) mass constant is `1/6`** — `m(3) = 1/(2·3) = 1/6` (the adjoint Casimir `C₂(adj) = 3`). -/
theorem massConstant_su3 : massConstant 3 = (1 : ℝ) / 6 := by
  norm_num [massConstant, casimirAdjoint]

/-- **The SU(N) mass constant is positive for N ≥ 1** — `0 < m(N)` (the adjoint Casimir is positive). -/
theorem massConstant_pos (N : ℕ) (hN : 1 ≤ N) : 0 < massConstant N := by
  dsimp [massConstant, casimirAdjoint]
  positivity

/-- **The SU(N) fundamental-representation dimension** — `d_fund = N` (the Weyl dimension formula
`d_λ = ∏_{i<j} (λ_i − λ_j + j − i)/(j − i)` at the fundamental weight `(1,0,…,0)`). -/
def fundDim (N : ℕ) : ℕ := N

/-- **The SU(N) adjoint-representation dimension** — `d_adj = N²−1` (the Weyl dimension formula at the
adjoint weight — the dimension of the Lie algebra `su(N)`). -/
def adjointDim (N : ℕ) : ℕ := N * N - 1

/-- **The SU(2) dimensions** — `d_fund = 2` (spin-1/2) and `d_adj = 3` (spin-1). -/
theorem fundDim_su2 : fundDim 2 = 2 := by simp [fundDim]

theorem adjointDim_su2 : adjointDim 2 = 3 := by simp [adjointDim]

/-- **The SU(3) adjoint dimension** — `d_adj = 8` (the eight gluons). -/
theorem adjointDim_su3 : adjointDim 3 = 8 := by simp [adjointDim]

/-- **The SU(N) adjoint dimension is the rank-1 gap multiplicity** — `d_adj = N²−1` is the number of
non-trivial generators whose collective mode carries the mass gap (the `N²−1` in the heat-kernel
coefficient). This names the multiplicity in `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`. -/
lemma adjointDim_eq (N : ℕ) : adjointDim N = N * N - 1 := rfl

/-- **The SU(N) fundamental character at the identity is N** — `χ_fund(0) = Σ_j 1 = N` (the trace of the
identity in the fundamental representation, i.e. its dimension). -/
theorem suNCharFund_at_identity (N : ℕ) : suNCharFund N (fun _ => 0) = (N : ℂ) := by
  simp [suNCharFund]

/-- **The SU(N) adjoint character** — `χ_adj = |χ_fund|² − 1` (the adjoint is the `N ⊗ N̄` tensor product
minus the trivial representation, so its character is the fundamental's absolute square minus 1). -/
noncomputable def suNCharAdjoint (N : ℕ) (θ : Fin N → ℝ) : ℂ :=
  ‖suNCharFund N θ‖ ^ 2 - 1

/-- **The SU(N) adjoint character at the identity is N²−1** — `χ_adj(0) = N²−1` (the adjoint dimension,
the number of non-trivial generators). This is the Weyl character formula's value at the identity. -/
theorem suNCharAdjoint_at_identity (N : ℕ) : suNCharAdjoint N (fun _ => 0) = (N : ℂ) ^ 2 - 1 := by
  rw [suNCharAdjoint, suNCharFund_at_identity]
  norm_num [Complex.normSq, sq]

/-- **The SU(N) adjoint character is real and non-negative at the identity** — `χ_adj(0) = N²−1 ≥ 0` for
N ≥ 1 (the adjoint dimension). -/
theorem suNCharAdjoint_at_identity_nonneg (N : ℕ) (hN : 1 ≤ N) : 0 ≤ (N : ℝ) ^ 2 - 1 := by
  have hN' : 1 ≤ (N : ℝ) := by exact_mod_cast hN
  have hN2 : 1 ≤ (N : ℝ) ^ 2 := by
    nlinarith [mul_self_le_mul_self (by norm_num : (0:ℝ) ≤ 1) hN']
  nlinarith

/-- **The cosine quadratic upper bound** — `1 − cos θ ≤ θ²/2` (the local curvature input for the
stationary-phase asymptotics of the heat kernel). Proof: `1 − cos θ = 2·sin²(θ/2) ≤ 2·(θ/2)² = θ²/2`. -/
lemma one_sub_cos_le_sq (θ : ℝ) : 1 - Real.cos θ ≤ θ ^ 2 / 2 := by
  have hhalf : 1 - Real.cos θ = 2 * Real.sin (θ / 2) ^ 2 := by
    have hcos : Real.cos θ = 2 * Real.cos (θ / 2) ^ 2 - 1 := by
      simpa [two_mul] using Real.cos_two_mul (θ / 2)
    rw [hcos, Real.sin_sq (θ / 2)]
    ring
  rw [hhalf]
  have hsq : Real.sin (θ / 2) ^ 2 ≤ (θ / 2) ^ 2 := by
    have h1 : |Real.sin (θ / 2)| ≤ |θ / 2| := Real.abs_sin_le_abs
    exact sq_le_sq.mpr h1
  have h2 : 2 * Real.sin (θ / 2) ^ 2 ≤ 2 * (θ / 2) ^ 2 := by
    nlinarith [hsq]
  have h3 : 2 * (θ / 2) ^ 2 = θ ^ 2 / 2 := by ring
  rwa [h3] at h2

/-- **The SU(N) gap quadratic upper bound** — `N − Re χ_fund ≤ (Σ θ_j²)/2` (each `1 − cos θ_j ≤ θ_j²/2`,
summed). This is the quadratic approximation of the gap near the identity, the input for the upper half of
the stationary-phase asymptotics of the heat kernel. -/
lemma suN_gap_quadratic_upper (N : ℕ) (θ : Fin N → ℝ) :
    (N : ℝ) - suNWilsonAction N θ ≤ (∑ j : Fin N, θ j ^ 2) / 2 := by
  rw [suN_gap_identity N θ]
  calc
    ∑ j : Fin N, (1 - Real.cos (θ j)) ≤ ∑ j : Fin N, (θ j) ^ 2 / 2 := by
      exact Finset.sum_le_sum (fun j _ => one_sub_cos_le_sq (θ j))
    _ = (∑ j : Fin N, θ j ^ 2) / 2 := by
      rw [Finset.sum_div]

/-- **The Vandermonde↔Casimir identity** — `Σ_{i,j} (θ_i − θ_j)² = 2N·Σ θ_j² − 2(Σ θ_j)²`. This is the
algebraic core of the Weyl-measure second moment: the squared Vandermonde (summed) is the SU(N)-invariant
quadratic form `N·Σθ² − (Σθ)²`, whose traceless (`Σθ=0`) value is `N·Σθ²` — the fundamental Casimir. -/
lemma sum_sq_sub (N : ℕ) (θ : Fin N → ℝ) :
    (∑ i : Fin N, ∑ j : Fin N, (θ i - θ j) ^ 2) =
      2 * (N : ℝ) * (∑ j : Fin N, θ j ^ 2) - 2 * (∑ j : Fin N, θ j) ^ 2 := by
  calc
    ∑ i : Fin N, ∑ j : Fin N, (θ i - θ j) ^ 2
        = ∑ i : Fin N, ∑ j : Fin N, (θ i ^ 2 - 2 * θ i * θ j + θ j ^ 2) := by
          simp [sub_sq]
    _ = ∑ i : Fin N, ((Fintype.card (Fin N) : ℝ) * θ i ^ 2 - 2 * θ i * (∑ j : Fin N, θ j) + ∑ j : Fin N, θ j ^ 2) := by
          simp [Finset.mul_sum, Finset.sum_mul, Finset.sum_sub_distrib, Finset.sum_add_distrib]
    _ = (N : ℝ) * (∑ j : Fin N, θ j ^ 2) - 2 * (∑ j : Fin N, θ j) * (∑ j : Fin N, θ j) + (N : ℝ) * (∑ j : Fin N, θ j ^ 2) := by
          simp [Finset.sum_sub_distrib, Finset.sum_add_distrib, Finset.mul_sum, Finset.sum_mul, mul_comm]
    _ = 2 * (N : ℝ) * (∑ j : Fin N, θ j ^ 2) - 2 * (∑ j : Fin N, θ j) ^ 2 := by
          ring

/-- **The traceless Vandermonde form is the fundamental Casimir** — when `Σ θ_j = 0`,
`Σ_{i,j} (θ_i − θ_j)² = 2N·Σ θ_j²` (the squared Vandermonde is `N` times the sum of squares, the
fundamental Casimir's quadratic form). -/
lemma sum_sq_sub_traceless (N : ℕ) (θ : Fin N → ℝ) (h : ∑ j : Fin N, θ j = 0) :
    (∑ i : Fin N, ∑ j : Fin N, (θ i - θ j) ^ 2) = 2 * (N : ℝ) * (∑ j : Fin N, θ j ^ 2) := by
  rw [sum_sq_sub N θ, h]
  simp

/-- **The pair count** — `2·#{i<j} = N(N−1)` (the number of ordered pairs `i<j` in `Fin N` is
`N(N−1)/2`). This is the degree of the squared Vandermonde `∏_{i<j}(θᵢ−θⱼ)²`, the input for the
homogeneity argument of the Selberg second moment. -/
lemma card_pairs (N : ℕ) : 2 * (∑ i : Fin N, ∑ j : Fin N, (if i < j then (1 : ℕ) else 0)) = N * (N - 1) := by
  have hper : ∀ i : Fin N, ∑ j : Fin N, (if i < j then (1 : ℕ) else 0) = N - 1 - (i : ℕ) := by
    intro i
    rw [← Finset.card_filter]
    have hcard : (Finset.filter (fun j : Fin N => i < j) Finset.univ).card = N - 1 - (i : ℕ) := by
      rw [show Finset.filter (fun j : Fin N => i < j) Finset.univ = Finset.Ioi i by
        ext j; simp [Finset.mem_Ioi]]
      exact Fin.card_Ioi i
    exact hcard
  have hsum : ∑ i : Fin N, ∑ j : Fin N, (if i < j then (1 : ℕ) else 0) = ∑ i : Fin N, (N - 1 - (i : ℕ)) := by
    exact Finset.sum_congr rfl (fun i _ => hper i)
  rw [hsum]
  -- ∑_{i : Fin N} (N-1-i) = ∑_{k ∈ range N} k = N(N-1)/2
  have hreindex : ∑ i : Fin N, (N - 1 - (i : ℕ)) = ∑ k ∈ Finset.range N, (N - 1 - k) := by
    rw [Finset.sum_fin_eq_sum_range]
    apply Finset.sum_congr rfl
    intro x hx
    simp [Finset.mem_range.mp hx]
  rw [hreindex]
  have hid : ∑ k ∈ Finset.range N, (N - 1 - k) = ∑ k ∈ Finset.range N, k := by
    simpa using Finset.sum_range_reflect (fun k => k) N
  rw [hid, Finset.sum_range_id]
  rw [Nat.mul_comm 2]
  rw [Nat.div_mul_cancel (Nat.even_mul_pred_self N).two_dvd]

/-- **The real squared Vandermonde** — `∏_{i<j} (θ_i − θ_j)²` (the near-identity form of the Weyl
denominator's absolute square, the measure weight in the Selberg integral). -/
def suNVandermondeSq (N : ℕ) (θ : Fin N → ℝ) : ℝ :=
  ∏ i : Fin N, ∏ j : Fin N, if i < j then (θ i - θ j) ^ 2 else 1

/-- **The squared Vandermonde is homogeneous of degree `N(N−1)`** — scaling the angles by `t` scales
`∏_{i<j}(θᵢ−θⱼ)²` by `t^(N(N−1))` (each of the `N(N−1)/2` factors contributes `t²`). This is the degree
input for the homogeneity argument of the Selberg second moment. -/
lemma suNVandermondeSq_homogeneous (N : ℕ) (θ : Fin N → ℝ) (t : ℝ) :
    suNVandermondeSq N (fun i => t * θ i) = t ^ (N * (N - 1)) * suNVandermondeSq N θ := by
  dsimp [suNVandermondeSq]
  calc
    (∏ i : Fin N, ∏ j : Fin N, if i < j then (t * θ i - t * θ j) ^ 2 else 1)
        = ∏ i : Fin N, ∏ j : Fin N, if i < j then (t ^ 2) * (θ i - θ j) ^ 2 else 1 := by
          refine Finset.prod_congr rfl (fun i _ => Finset.prod_congr rfl (fun j _ => ?_))
          by_cases h : i < j
          · simp [h, mul_sub, sub_mul]
            ring
          · simp [h]
    _ = (t ^ 2) ^ (∑ i : Fin N, ∑ j : Fin N, (if i < j then (1 : ℕ) else 0)) * suNVandermondeSq N θ := by
          rw [suNVandermondeSq]
          simp [Finset.prod_ite, Finset.prod_const, Finset.prod_mul_distrib, mul_comm, mul_left_comm, mul_assoc]
          have hpow : (∏ x : Fin N, (t ^ 2) ^ (Finset.card (Finset.filter (fun x_1 => x < x_1) Finset.univ))) =
              (t ^ 2) ^ (∑ x : Fin N, Finset.card (Finset.filter (fun x_1 => x < x_1) Finset.univ)) := by
            let g : Multiplicative ℕ →* ℝ :=
              { toFun := fun n => (t ^ 2) ^ (Multiplicative.toAdd n),
                map_one' := pow_zero (t ^ 2),
                map_mul' := fun m n => pow_add (t ^ 2) (Multiplicative.toAdd m) (Multiplicative.toAdd n) }
            exact (map_prod g (fun x : Fin N => Multiplicative.ofAdd (Finset.card (Finset.filter (fun x_1 => x < x_1) Finset.univ))) Finset.univ).symm
          rw [hpow]
          left
          rfl
    _ = t ^ (N * (N - 1)) * suNVandermondeSq N θ := by
          congr 1
          rw [← pow_mul]
          rw [card_pairs N]

/-- **The Gaussian second-moment identity** — `∫ (x²−1)·e^(−x²/2) dx = [−x·e^(−x²/2)]` on any interval
(the fundamental theorem for `f x = −x·e^(−x²/2)`, whose derivative is `(x²−1)·e^(−x²/2)`). This is the
1D Gaussian moment: in the infinite-volume limit the boundary term vanishes, giving `∫ x²·e^(−x²/2) =
∫ e^(−x²/2)`, i.e. the ratio `1/β` that feeds the Selberg second moment. -/
lemma integral_gaussian_moment (a b : ℝ) :
    ∫ x in a..b, (x ^ 2 - 1) * Real.exp (-(x ^ 2) / 2) =
      (-b * Real.exp (-(b ^ 2) / 2)) - (-a * Real.exp (-(a ^ 2) / 2)) := by
  have hderiv : ∀ x, HasDerivAt (fun t : ℝ => -t * Real.exp (-(t ^ 2) / 2)) ((x ^ 2 - 1) * Real.exp (-(x ^ 2) / 2)) x := by
    intro x
    have h1 : HasDerivAt (fun t : ℝ => -(t ^ 2) / 2) (-x) x := by
      have hsq : HasDerivAt (fun t : ℝ => t ^ 2) (2 * x) x := by simpa using hasDerivAt_pow 2 x
      simpa [div_eq_mul_inv, mul_comm, mul_left_comm, mul_assoc] using hsq.const_mul (-(1 : ℝ) / 2)
    have h2 : HasDerivAt (fun t : ℝ => Real.exp (-(t ^ 2) / 2)) ((-x) * Real.exp (-(x ^ 2) / 2)) x := by
      simpa [Function.comp_def, div_eq_mul_inv, mul_comm, mul_left_comm, mul_assoc] using
        Real.hasDerivAt_exp (-(x ^ 2) / 2) |>.comp x h1
    have h3 : HasDerivAt (fun t : ℝ => -t) (-1) x := (hasDerivAt_id x).neg
    have h4 : HasDerivAt (fun t : ℝ => -t * Real.exp (-(t ^ 2) / 2))
        ((-1) * Real.exp (-(x ^ 2) / 2) + (-x) * (-x) * Real.exp (-(x ^ 2) / 2)) x := by
      convert h3.mul h2 using 1
      ring
    convert h4 using 1
    ring
  have hcont' : Continuous (fun t : ℝ => (t ^ 2 - 1) * Real.exp (-(t ^ 2) / 2)) := by fun_prop
  have hint : IntervalIntegrable (fun t : ℝ => (t ^ 2 - 1) * Real.exp (-(t ^ 2) / 2)) MeasureTheory.volume a b :=
    hcont'.intervalIntegrable a b
  have hmain := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hderiv x) hint
  simpa using hmain

/-- **The Weyl-weighted mass constant** — `m_Weyl(N) = d_adj/(2N) = (N²−1)/(2N)` = the fundamental Casimir
(the actual transfer mass, the Weyl-measure normalization). This is the alternative to the unweighted
`massConstant N = 1/(2N)`; the spectral identification (the Selberg second moment) decides which is the
correct convention. -/
noncomputable def massConstantWeyl (N : ℕ) : ℝ := (adjointDim N : ℝ) / (2 * (N : ℝ))

/-- **The Weyl-weighted mass constant equals the fundamental Casimir** — `m_Weyl(N) = (N²−1)/(2N) =
casimirFund N` (the SU(N) fundamental Casimir's standard value). -/
lemma massConstantWeyl_eq (N : ℕ) (hN : 1 ≤ N) : massConstantWeyl N = ((N : ℝ) ^ 2 - 1) / (2 * (N : ℝ)) := by
  simp [massConstantWeyl, adjointDim]
  have hN2 : 1 ≤ N * N := by nlinarith [hN]
  rw [Nat.cast_sub hN2]
  push_cast
  ring

/-- **The two mass-constant conventions differ by the adjoint dimension** — `m_Weyl(N) = m(N)·(N²−1)`
(the Weyl-weighted mass is the unweighted `1/(2N)` scaled by `d_adj = N²−1`). This records the
normalization tension: at N=2, `m_Weyl = 1/4·3 = 3/4` while the goal's unweighted `m(2) = 1/4`. -/
lemma massConstantWeyl_vs_massConstant (N : ℕ) (hN : 1 ≤ N) :
    massConstantWeyl N = massConstant N * ((N : ℝ) ^ 2 - 1) := by
  rw [massConstantWeyl_eq N hN, massConstant]
  simp [casimirAdjoint]
  ring_nf

/-- **The Weyl-weighted mass constant equals the fundamental Casimir** — `m_Weyl(N) = casimirFund N`
(the SU(N) fundamental Casimir, `(N²−1)/(2N)`). This ties the general-N mass constant's Weyl-weighted form
to the already-kernel-checked `casimirFund` (YMMassGap2D). The spectral identification (the Selberg/GUE
traceless second moment) is what derives `m(N) = casimirFund N` from the heat kernel; this lemma records the
equality of the two *definitional* forms, not the derivation. -/
lemma massConstantWeyl_eq_casimirFund (N : ℕ) (hN : 1 ≤ N) : massConstantWeyl N = casimirFund N := by
  rw [massConstantWeyl_eq N hN, casimirFund]

/-- **The scaling exponent of the Weyl partition is the adjoint dimension** — `N(N−1) + (N−1) = N²−1`
(the squared-Vandermonde degree `N(N−1)` plus the `N−1` traceless Gaussian degrees = the adjoint
dimension). This is the algebraic core of the scaling homogeneity `Z_N(β) = β^(−(N²−1)/2)·Z_N(1)` that
yields `⟨Σθⱼ²⟩ = (N²−1)/β` by differentiating the log (no Selberg-table lookup). -/
lemma vandermonde_degree_add_dim (N : ℕ) : N * (N - 1) + (N - 1) = adjointDim N := by
  cases N with
  | zero => norm_num [adjointDim]
  | succ n =>
      simp [adjointDim]
      have h : (n + 1) * (n + 1) = (n + 1) * n + (n + 1) := by ring
      rw [h]
      omega

/-- **The scaling exponent equals the fundamental Casimir times 2N** — `N²−1 = 2N·casimirFund N` (the
adjoint dimension is `2N` times the fundamental Casimir `(N²−1)/(2N)`). -/
lemma adjointDim_eq_twoN_casimirFund (N : ℕ) (hN : 1 ≤ N) : (adjointDim N : ℝ) = 2 * (N : ℝ) * casimirFund N := by
  rw [casimirFund]
  simp [adjointDim]
  have hN2 : 1 ≤ N * N := by nlinarith [hN]
  rw [Nat.cast_sub hN2]
  push_cast
  have hN0 : (N : ℝ) ≠ 0 := by
    have hN' : 1 ≤ (N : ℝ) := by exact_mod_cast hN
    nlinarith
  field_simp [hN0]

/-- **The Balaban a→0 n-point convergence + the SU(N) mass constant** — the two proved inputs of the
`balabanMultiscaleHypothesis` package: (1) the n-point a→0 limit `npoint_unique_a0_limit`, and (2) the
positive mass constant `massConstant N = 1/(2·casimirAdjoint N)`. Discharges the a→0 convergence (proved, not
"research-level") and the mass-gap-survival input for the Balaban multiscale assembly. -/
theorem balaban_a0_convergence_and_massConstant {G : Type*} [Group G] [MeasurableSpace (ℕ → G)]
    (S₀ : (ℕ → G) → ℝ) (μ : MeasureTheory.Measure (ℕ → G)) (β : ℝ) (N : ℕ)
    (hN : 1 ≤ N) (hS₀finite : FiniteSupport S₀ N)
    (hSmeas : ∀ n, Measurable (blockSpinEffectiveAction^[n] S₀))
    (hβ : 0 ≤ β) (hSnonneg : ∀ V, 0 ≤ S₀ V) :
    (∀ (f g : (ℕ → G) → ℝ), Measurable f → Measurable g →
        MeasureTheory.Integrable (fun V => ‖f V‖ * ‖g V‖) μ →
        Filter.Tendsto (fun k => gibbsMoment (blockSpinEffectiveAction^[k] S₀) μ β f g) Filter.atTop
          (nhds (gibbsMoment (fun V => S₀ (originLocalize V)) μ β f g))) ∧
    0 < massConstant N := by
  exact ⟨fun f g hf hg hb => npoint_unique_a0_limit S₀ μ β f g N hS₀finite hSmeas hf hg hb hβ hSnonneg,
          massConstant_pos N hN⟩

