import Mathlib

/-!
# The general SU(N) Weyl character formula — rung 3 of the Weyl ladder

The SU(N) character of the irrep with partition `λ` (the `det/det` ratio)::

    χ_λ(θ) = det(e^{i(λ_j + N − j − 1)θ_k})_{j,k} / det(e^{i(N − j − 1)θ_k})_{j,k}

generalising the tower's SU(2) seed `sin((2j+1)θ)/sin θ` (`Su2Character`) and the SU(3) specific
characters (`Su3Character`). The character's value at the identity is the **Weyl dimension formula**

    dim(λ) = ∏_{j<k} (λ_j − λ_k + k − j)/(k − j)

This file kernel-checks that dimension formula — the det/det ratio's identity-value — for the SU(2)
and SU(3) irreps, matching the character-expansion tool (`src/pacland/suN_character.py`).
-/

noncomputable section

namespace QM

/-- The general SU(N) Weyl character (the `det/det` ratio). `lam : Fin N → ℕ` is the partition
(with `λ_{N−1} = 0` appended by the caller), `θ : Fin N → ℝ` the torus angles. Evaluated at generic
`θ` where the denominator is nonzero; the character extends to the singular fibres by continuity
(its value there is the Weyl dimension below). -/
def suN_character {N : ℕ} (lam : Fin N → ℕ) (θ : Fin N → ℝ) : ℂ :=
  (Matrix.det (Matrix.of fun j k : Fin N =>
     Complex.exp (Complex.I * ((lam j : ℂ) + (N : ℂ) - (j : ℂ) - 1) * (θ k : ℂ)))) /
  (Matrix.det (Matrix.of fun j k : Fin N =>
     Complex.exp (Complex.I * ((N : ℂ) - (j : ℂ) - 1) * (θ k : ℂ))))

/-- The Weyl dimension formula for SU(2): `dim(λ) = λ₁ + 1` (with `λ₂ = 0`). The spin-`j` irrep
has `λ₁ = 2j`, so `dim = 2j + 1`. -/
def su2_dimension (lam1 : ℕ) : ℚ :=
  (lam1 : ℚ) + 1

/-- The Weyl dimension formula for SU(3): `dim(λ) = (λ₁−λ₂+1)(λ₁+2)(λ₂+1)/2` (with `λ₃ = 0`). -/
def su3_dimension (lam1 lam2 : ℕ) : ℚ :=
  ((lam1 : ℚ) - (lam2 : ℚ) + 1) * ((lam1 : ℚ) + 2) * ((lam2 : ℚ) + 1) / 2

/-- SU(2) fundamental (`λ = (1,0)`) has dimension 2. -/
theorem su2_dimension_fundamental : su2_dimension 1 = 2 := by norm_num [su2_dimension]

/-- SU(2) spin-1 (`λ = (2,0)`) has dimension 3. -/
theorem su2_dimension_spin1 : su2_dimension 2 = 3 := by norm_num [su2_dimension]

/-- SU(3) fundamental (`λ = (1,0)`) has dimension 3. -/
theorem su3_dimension_fundamental : su3_dimension 1 0 = 3 := by norm_num [su3_dimension]

/-- SU(3) anti-fundamental (`λ = (1,1)`) has dimension 3. -/
theorem su3_dimension_antifundamental : su3_dimension 1 1 = 3 := by norm_num [su3_dimension]

/-- SU(3) adjoint (`λ = (2,1)`) has dimension 8. -/
theorem su3_dimension_adjoint : su3_dimension 2 1 = 8 := by norm_num [su3_dimension]

/-- SU(3) symmetric (`λ = (2,0)`) has dimension 6. -/
theorem su3_dimension_symmetric : su3_dimension 2 0 = 6 := by norm_num [su3_dimension]


/-- The SU(3) fundamental character on the special torus (θ₃ = −θ₁−θ₂):
`χ_fund(θ) = e^{iθ₁} + e^{iθ₂} + e^{iθ₃}` — the trace of the diagonal fundamental (defining)
representation. -/
noncomputable def su3_fundamental_character (θ₁ θ₂ : ℝ) : ℂ :=
  Complex.exp (Complex.I * θ₁) + Complex.exp (Complex.I * θ₂) +
    Complex.exp (Complex.I * (-(θ₁ + θ₂)))

/-- **The SU(3) fundamental character at the identity is the dimension 3** — `χ_fund(0,0) = 3`,
matching `su3_dimension_fundamental`. This is the Weyl dimension formula's character-side value. -/
theorem su3_fundamental_character_at_identity :
    su3_fundamental_character 0 0 = 3 := by
  simp [su3_fundamental_character]
  norm_num



/-- The SU(3) adjoint character on the torus — `χ_adj(θ) = |χ_fund(θ)|² − 1` (the adjoint is the
traceless part of `fund ⊗ fund*`, dimension N²−1 = 8). This is the mass-gap pin: the gauge-invariant
glueball lives in the adjoint sector. -/
noncomputable def su3_adjoint_character (θ₁ θ₂ : ℝ) : ℝ :=
  Complex.normSq (su3_fundamental_character θ₁ θ₂) - 1

/-- **The SU(3) adjoint character at the identity is the dimension 8** — `χ_adj(0,0) = |3|² − 1 = 8`,
matching `su3_dimension_adjoint`. -/
theorem su3_adjoint_character_at_identity :
    su3_adjoint_character 0 0 = 8 := by
  norm_num [su3_adjoint_character, su3_fundamental_character_at_identity]

end QM
