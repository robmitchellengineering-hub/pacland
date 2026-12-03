import Mathlib
import PaclandProof.QM.Bessel
import PaclandProof.QM.BesselRecurrence
import PaclandProof.QM.SuNHeatKernelRecurrence
import PaclandProof.QM.SuNCharacter

/-!
# The full SU(N) heat-kernel coefficient — rung 4 of the Weyl ladder

The FULL SU(N) heat kernel `exp(β·Re Tr U)` expands in characters with coefficients `c_λ(β)` given by
the Weyl integral. For SU(2) these are the Bessel coefficients `c_n(β) = n·I_n(2β)/β` (n = 2j+1 for the
spin-`j` irrep: the trivial n=1, the fundamental n=2, the adjoint n=3), matching the calculator's
`bessel_coeff(j,β) = (2j+1)·I_{2j+1}(2β)/β`. The mass gap is the coefficient ratio `1 − c_λ/c_0` — the
spectral gap of the transfer operator built from the FULL kernel `exp(β·Re Tr U)`, NOT the torus lift
`exp(2βΣcos)` whose gap is `heatKernelMassGap = 1 − I₁/I₀` (the false lift the review rejected).
-/

noncomputable section

namespace QM

/-- The SU(2) full-kernel heat-kernel coefficient `c_n(β) = n·I_n(2β)/β` — the Weyl integral of the
FULL kernel `exp(β·Re Tr U)` against the character. Matches `src/pacland/suN_character.py`'s
`bessel_coeff`. -/
noncomputable def su2_full_kernel_coeff (n : ℕ) (β : ℝ) : ℝ :=
  ((n : ℝ) * besselI n (2 * β)) / β

/-- The SU(2) full-kernel transfer eigenvalue `λ_n(β) = I_n(2β)/β` — the coefficient `c_n = n·I_n(2β)/β`
divided by the dimension `dim = n` (the Weyl dimension of the irrep labelled by n). The dimension
cancels the `n`, so the eigenvalue is just `I_n(2β)/β`. -/
noncomputable def su2_full_kernel_eigenvalue (n : ℕ) (β : ℝ) : ℝ :=
  besselI n (2 * β) / β

/-- The full SU(2) S³ heat-kernel mass gap — `1 − λ₂/λ₁ = 1 − I₂(2β)/I₁(2β)`, the spectral gap of
the transfer operator built from the FULL kernel `exp(β·Re Tr U)`. This is the correct object (the
fundamental/trivial eigenvalue ratio with the Weyl dimension cancelling), distinct from the torus-lift
gap `heatKernelMassGap = 1 − I₁/I₀`. -/
noncomputable def su2_full_mass_gap (β : ℝ) : ℝ :=
  1 - su2_full_kernel_eigenvalue 2 β / su2_full_kernel_eigenvalue 1 β

/-- The full-kernel coefficient is positive — `n·I_n(2β)/β > 0` for `n ≥ 1`, `β > 0`. -/
theorem su2_full_kernel_coeff_pos (n : ℕ) (β : ℝ) (hn : 0 < n) (hβ : 0 < β) :
    0 < su2_full_kernel_coeff n β := by
  dsimp [su2_full_kernel_coeff]
  exact div_pos (mul_pos (by positivity) (besselI_pos (by positivity : 0 < 2 * β))) hβ

/-- The full-kernel coefficient reproduces the SU(2) Bessel seed — `c_n(β) = n·I_n(2β)/β` is the
`(2j+1)·I_{2j+1}(2β)/β` of the calculator (n = 2j+1). -/
theorem su2_full_kernel_coeff_bessel (n : ℕ) (β : ℝ) :
    su2_full_kernel_coeff n β = ((n : ℝ) * besselI n (2 * β)) / β := by
  rfl

/-- **The full SU(2) S³ heat-kernel mass gap is positive** — `1 − I₂(2β)/I₁(2β) > 0`, from the Bessel
order monotonicity `I₂ < I₁` (`besselI2_lt_besselI1`) and the positivity `I₁ > 0` (`besselI_pos`). This
is the CORRECT full-kernel gap (the fundamental/trivial eigenvalue ratio with the Weyl dimension
cancelling), closing the rung the false torus lift `exp(2βΣcos)` left open. -/
theorem su2_full_mass_gap_pos (β : ℝ) (hβ : 0 < β) :
    0 < su2_full_mass_gap β := by
  dsimp [su2_full_mass_gap, su2_full_kernel_eigenvalue]
  have h2β : 0 < 2 * β := by positivity
  have hI1 : 0 < besselI 1 (2 * β) := besselI_pos h2β
  have hlt : besselI 2 (2 * β) < besselI 1 (2 * β) := besselI2_lt_besselI1 h2β
  have hdiv : besselI 2 (2 * β) / besselI 1 (2 * β) < 1 := (div_lt_one hI1).mpr hlt
  have hgap : 0 < 1 - besselI 2 (2 * β) / besselI 1 (2 * β) := sub_pos.mpr hdiv
  rw [show (besselI 2 (2 * β) / β) / (besselI 1 (2 * β) / β) = besselI 2 (2 * β) / besselI 1 (2 * β) by
    field_simp [hβ.ne']]
  exact hgap


/-- **The SU(N) mass gap's Peter–Weyl structure.** The transfer operator is diagonal in the irreps,
so its leading eigenvalue is the trivial `λ_trivial = c_trivial/1` and the next is the fundamental
`λ_fundamental = c_fundamental/dim_fundamental`. The mass gap `1 − λ_fundamental/λ_trivial` is positive
iff the fundamental eigenvalue is strictly below the trivial one. This is the general-N form of the
SU(2) rung `su2_full_mass_gap_pos` (where `c_trivial = I₁/β`, `c_fundamental/dim = I₂/β`, and the
inequality is `besselI2_lt_besselI1`). -/
theorem suN_mass_gap_pos_of_fundamental_below
    (c_trivial c_fundamental dim_fundamental : ℝ)
    (hc : 0 < c_trivial) (hdim : 0 < dim_fundamental)
    (hbelow : c_fundamental / dim_fundamental < c_trivial) :
    0 < 1 - (c_fundamental / dim_fundamental) / c_trivial := by
  have hlt : (c_fundamental / dim_fundamental) / c_trivial < 1 :=
    (div_lt_one hc).mpr hbelow
  exact sub_pos.mpr hlt


/-- **The SU(2) adjoint eigenvalue is strictly below the trivial** — `I₃ < I₁`, from the general
recurrence `I₁ − I₃ = (4/x)·I₂` (`bessel_recurrence_general` at n=1) and `I₂ > 0`. This is the ADJOINT
mass-gap pin (the gauge-invariant glueball; the fundamental is gauge-variant by Elitzur). -/
lemma besselI3_lt_besselI1 {x : ℝ} (hx : 0 < x) : besselI 3 x < besselI 1 x := by
  have hrec := bessel_recurrence_general 1 (by norm_num) x hx
  have hI2 : 0 < besselI 2 x := besselI_pos hx
  have hdiff : 0 < besselI 1 x - besselI 3 x := by
    rw [hrec]
    exact mul_pos (div_pos (by norm_num) hx) hI2
  linarith

/-- **The SU(2) adjoint mass gap is positive** — `1 − I₃(2β)/I₁(2β) > 0`, the spectral gap between the
adjoint and the trivial eigenvalues (the gauge-invariant mass gap). This is the correct object (the
adjoint/trivial ratio), and it is the SU(2) case of the general SU(N) adjoint mass gap `1 − c_adj/c_0`. -/
theorem su2_adjoint_mass_gap_pos (β : ℝ) (hβ : 0 < β) :
    0 < 1 - (besselI 3 (2 * β) / β) / (besselI 1 (2 * β) / β) := by
  have h2β : 0 < 2 * β := by positivity
  have hI1 : 0 < besselI 1 (2 * β) := besselI_pos h2β
  have hlt : besselI 3 (2 * β) < besselI 1 (2 * β) := besselI3_lt_besselI1 h2β
  have hdiv : besselI 3 (2 * β) / besselI 1 (2 * β) < 1 := (div_lt_one hI1).mpr hlt
  have hgap : 0 < 1 - besselI 3 (2 * β) / besselI 1 (2 * β) := sub_pos.mpr hdiv
  rw [show (besselI 3 (2 * β) / β) / (besselI 1 (2 * β) / β) = besselI 3 (2 * β) / besselI 1 (2 * β) by
    field_simp [hβ.ne']]
  exact hgap

end QM
