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

/-- The SU(3) **Weyl denominator** — the Vandermonde product over the three torus coordinates
`Δ = (e^{iθ₁}−e^{iθ₂})(e^{iθ₂}−e^{iθ₃})(e^{iθ₁}−e^{iθ₃})`. This is the alternating function whose square
gives the Weyl integration measure `|Δ|²`. -/
def su3WeylDenominator (θ₁ θ₂ θ₃ : ℝ) : ℂ :=
  (Complex.exp (Complex.I * θ₁) - Complex.exp (Complex.I * θ₂)) *
  (Complex.exp (Complex.I * θ₂) - Complex.exp (Complex.I * θ₃)) *
  (Complex.exp (Complex.I * θ₁) - Complex.exp (Complex.I * θ₃))

/-- **The Weyl denominator is alternating**: swapping two torus coordinates flips the sign. This is
the defining property that makes `Δ` (and hence `|Δ|²`) the Weyl integration measure, the SU(3) analog
of the SU(2) `sin θ` denominator changing sign under `θ ↦ −θ`. -/
theorem su3_weyl_denominator_antisymm (θ₁ θ₂ θ₃ : ℝ) :
    su3WeylDenominator θ₂ θ₁ θ₃ = -su3WeylDenominator θ₁ θ₂ θ₃ := by
  dsimp [su3WeylDenominator]
  ring

/-- **`e^{ib} − e^{−ib} = 2i·sin b`** (the complex sine identity at a real argument, via Euler's formula). -/
lemma exp_mul_I_sub_exp_neg_mul_I (b : ℝ) :
    Complex.exp ((b : ℂ) * Complex.I) - Complex.exp (-((b : ℂ) * Complex.I)) = 2 * Complex.I * (Real.sin b : ℂ) := by
  rw [← Complex.cos_add_sin_I (b : ℂ)]
  rw [show -((b : ℂ) * Complex.I) = (-(b : ℂ)) * Complex.I by ring]
  rw [← Complex.cos_sub_sin_I (b : ℂ)]
  simp
  ring

/-- **`|e^{iθ} − e^{iφ}| = 2·|sin((θ−φ)/2)|`** — the Weyl denominator's building block, the SU(3) analog
of the SU(2) `|e^{iθ}−1| = 2|sin(θ/2)|`. -/
lemma abs_exp_sub_exp (θ φ : ℝ) :
    ‖Complex.exp (Complex.I * θ) - Complex.exp (Complex.I * φ)‖ = 2 * |Real.sin ((θ - φ) / 2)| := by
  let a : ℝ := (θ + φ) / 2
  let b : ℝ := (θ - φ) / 2
  have hθ : θ = a + b := by dsimp [a, b]; ring
  have hφ : φ = a - b := by dsimp [a, b]; ring
  have hfac : Complex.exp (Complex.I * θ) - Complex.exp (Complex.I * φ)
      = Complex.exp (Complex.I * a) * (Complex.exp (Complex.I * b) - Complex.exp (-(Complex.I * b))) := by
    rw [hθ, hφ]
    push_cast
    rw [mul_add, mul_sub]
    rw [Complex.exp_add]
    rw [Complex.exp_sub, Complex.exp_neg]
    ring
  rw [hfac]
  rw [norm_mul]
  rw [su3_exp_unit_norm a, one_mul]
  rw [show Complex.exp (Complex.I * b) - Complex.exp (-(Complex.I * b)) = Complex.exp ((b : ℂ) * Complex.I) - Complex.exp (-((b : ℂ) * Complex.I)) by ring_nf]
  rw [exp_mul_I_sub_exp_neg_mul_I b]
  rw [norm_mul]
  rw [show ‖(2 : ℂ) * Complex.I‖ = 2 by norm_num [Complex.norm_I]]
  have hnorm : ‖(Real.sin b : ℂ)‖ = |Real.sin b| := by
    have hsq : ‖(Real.sin b : ℂ)‖ ^ 2 = (Real.sin b) ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_ofReal]
      simp [pow_two]
    have hsq2 : ‖(Real.sin b : ℂ)‖ ^ 2 = |Real.sin b| ^ 2 := by
      rw [hsq, sq_abs (Real.sin b)]
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq2 with h | h
    · exact h
    · have hz : 0 ≤ ‖(Real.sin b : ℂ)‖ := norm_nonneg _
      have hx : 0 ≤ |Real.sin b| := abs_nonneg _
      nlinarith
  rw [hnorm]

/-- **The SU(3) Weyl denominator's modulus** — `‖Δ‖ = 8·|sin((θ₁−θ₂)/2)|·|sin((θ₂−θ₃)/2)|·|sin((θ₁−θ₃)/2)|`.
This is the SU(3) Weyl integration measure's density `|Δ|²` (up to the squaring), the 2-torus analog of
the SU(2) `|sin θ|`. -/
theorem su3_weyl_denominator_norm (θ₁ θ₂ θ₃ : ℝ) :
    ‖su3WeylDenominator θ₁ θ₂ θ₃‖ =
      8 * |Real.sin ((θ₁ - θ₂) / 2)| * |Real.sin ((θ₂ - θ₃) / 2)| * |Real.sin ((θ₁ - θ₃) / 2)| := by
  rw [su3WeylDenominator]
  rw [norm_mul, norm_mul]
  rw [abs_exp_sub_exp θ₁ θ₂, abs_exp_sub_exp θ₂ θ₃, abs_exp_sub_exp θ₁ θ₃]
  ring

/-- **`e^{ib} + e^{−ib} = 2·cos b`** (the complex cosine identity at a real argument, via Euler's formula). -/
lemma exp_mul_I_add_exp_neg_mul_I (b : ℝ) :
    Complex.exp ((b : ℂ) * Complex.I) + Complex.exp (-((b : ℂ) * Complex.I)) = 2 * (Real.cos b : ℂ) := by
  rw [← Complex.cos_add_sin_I (b : ℂ)]
  rw [show -((b : ℂ) * Complex.I) = (-(b : ℂ)) * Complex.I by ring]
  rw [← Complex.cos_sub_sin_I (b : ℂ)]
  simp
  ring

/-- **The SU(3) adjoint character is real** — `χ_adj = |χ_fund|² − 1 = normSq(χ_fund) − 1`, a real-valued
class function (the trace of an SU(3) matrix is complex, but the adjoint's is real). -/
theorem su3_adjoint_char_real (θ₁ θ₂ : ℝ) :
    (su3AdjointCharacter θ₁ θ₂).im = 0 := by
  dsimp [su3AdjointCharacter]
  simp [Complex.normSq_apply]
  ring

/-- **`e^{I·b} + e^{−I·b} = 2cos b`** — the cosine identity with `I` on the left (matching the torus
exponents `I·θ`), the input for the SU(3) character's cosine form. -/
lemma exp_I_mul_add_exp_neg_I_mul (b : ℝ) :
    Complex.exp (Complex.I * (b : ℂ)) + Complex.exp (-(Complex.I * (b : ℂ))) = 2 * (Real.cos b : ℂ) := by
  rw [mul_comm Complex.I (b : ℂ)]
  exact exp_mul_I_add_exp_neg_mul_I b

/-- **The SU(2) character recurrence (Chebyshev U)**: `sin((n+2)θ) = 2cos θ·sin((n+1)θ) − sin(nθ)`.
The induction step SEXTANT's synthesis identified for the general Peter–Weyl convolution
`∫χₙχₘ = δₘₙ·χₙ(A⁻¹B)/(n+1)` — it lifts the proved n=1,2 base cases to every n. -/
theorem su2_character_recurrence (n : ℕ) (θ : ℝ) :
    Real.sin ((n + 2 : ℝ) * θ) = 2 * Real.cos θ * Real.sin ((n + 1 : ℝ) * θ) - Real.sin ((n : ℝ) * θ) := by
  have h1 : (n + 2 : ℝ) * θ = (n + 1 : ℝ) * θ + θ := by ring
  rw [h1]
  rw [Real.sin_add]
  have h2 : (n : ℝ) * θ = (n + 1 : ℝ) * θ - θ := by ring
  rw [h2]
  rw [Real.sin_sub]
  ring

end QM

end
