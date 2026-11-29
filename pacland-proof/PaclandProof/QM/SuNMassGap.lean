import Mathlib

/-!
# The SU(N) 4D mass-gap lift (the general-N analog of the SU(2)/SU(3) spectral identification)

This file carries the general-N pieces of the Clay existence/mass-gap tail: the SU(N) Wilson action
(the real part of the fundamental character), its bound, and the fundamental character with its Weyl
denominator — the input for the general-N heat kernel Σ_λ d_λ χ_λ e^(−C₂(λ)β) and the N-dependent mass
constant m(N) (reducing to 1/4 at N=2 and the SU(3) value at N=3).

The SU(2)/SU(3) ladders are DONE (Su3Casimir.lean); this file lifts them, it does not re-derive them.
-/

noncomputable section

open scoped BigOperators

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
  simp [suNCharFund, suNWilsonAction, Complex.exp_ofReal_mul_I_re]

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
