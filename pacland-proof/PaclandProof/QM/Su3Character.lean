import Mathlib

/-!
# The SU(3) characters — the first rung of the general-G generalization

The SU(2) mass-gap proof rests on `su2_character j θ = sin((2j+1)θ)/sin θ` (the Chebyshev route) and
the Bessel heat kernel. For SU(3) the torus is two-dimensional (`diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`)
and the characters are complex. This file starts the SU(3) ladder: the fundamental character (the
trace), the adjoint character (`fund ⊗ anti-fund − trivial`), and their dimensions — the SU(3) analog
of the SU(2) character, the first step toward the general Weyl character formula.
-/

noncomputable section

namespace QM

open Complex

/-- The SU(3) **fundamental character** — the trace of the 3×3 fundamental matrix, in the torus
parametrization `diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`. -/
def su3FundamentalCharacter (θ₁ θ₂ : ℝ) : ℂ :=
  Complex.exp (Complex.I * θ₁) + Complex.exp (Complex.I * θ₂) + Complex.exp (-(Complex.I * (θ₁ + θ₂)))

/-- The SU(3) **adjoint character** — `fund ⊗ anti-fund − trivial = |χ_fund|² − 1`. This is the
character of the 8-dimensional adjoint representation (the roots of SU(3)). -/
def su3AdjointCharacter (θ₁ θ₂ : ℝ) : ℂ :=
  su3FundamentalCharacter θ₁ θ₂ * star (su3FundamentalCharacter θ₁ θ₂) - 1

/-- **The fundamental dimension**: the character at the identity is `dim 3 = 3`. -/
theorem su3_fundamental_char_dim : su3FundamentalCharacter 0 0 = 3 := by
  simp [su3FundamentalCharacter]
  norm_num

/-- **The adjoint dimension**: the character at the identity is `dim SU(3) = 8`. -/
theorem su3_adjoint_char_dim : su3AdjointCharacter 0 0 = 8 := by
  simp [su3AdjointCharacter, su3FundamentalCharacter]
  norm_num

/-- **The unit-norm torus exponential**: `‖e^{iθ}‖ = 1` (the SU(3) torus element lies on the unit
circle). -/
lemma su3_exp_unit_norm (θ : ℝ) : ‖Complex.exp (Complex.I * θ)‖ = 1 := by
  rw [mul_comm Complex.I (θ : ℂ)]
  exact Complex.norm_exp_ofReal_mul_I θ

/-- **The SU(3) Weyl bound**: the fundamental character is bounded by its dimension `3` —
`‖χ_(1,0)(θ₁,θ₂)‖ ≤ 3`. The SU(3) analog of the SU(2) `su2_character_weyl_bound`, the input that
makes the heat-kernel character expansion well-behaved. -/
theorem su3_fundamental_char_bounded (θ₁ θ₂ : ℝ) :
    ‖su3FundamentalCharacter θ₁ θ₂‖ ≤ 3 := by
  rw [su3FundamentalCharacter]
  let a : ℂ := Complex.exp (Complex.I * θ₁)
  let b : ℂ := Complex.exp (Complex.I * θ₂)
  let c : ℂ := Complex.exp (-(Complex.I * (θ₁ + θ₂)))
  have htri : ‖a + b + c‖ ≤ ‖a‖ + ‖b‖ + ‖c‖ := by
    nlinarith [norm_add_le a b, norm_add_le (a + b) c]
  have hna : ‖a‖ = 1 := su3_exp_unit_norm θ₁
  have hnb : ‖b‖ = 1 := su3_exp_unit_norm θ₂
  have hnc : ‖c‖ = 1 := by
    dsimp [c]
    rw [show -(Complex.I * (θ₁ + θ₂)) = Complex.I * (-(θ₁ + θ₂)) by ring_nf]
    simpa [Complex.ofReal_neg, Complex.ofReal_add] using su3_exp_unit_norm (-(θ₁ + θ₂))
  calc
    ‖su3FundamentalCharacter θ₁ θ₂‖ = ‖a + b + c‖ := by rfl
    _ ≤ ‖a‖ + ‖b‖ + ‖c‖ := htri
    _ = 3 := by rw [hna, hnb, hnc]; norm_num

end QM

end
