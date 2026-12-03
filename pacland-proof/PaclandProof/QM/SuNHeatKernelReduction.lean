import Mathlib
import PaclandProof.QM.BesselIntegral

/-!
# The SU(2) heat-kernel coefficient reduction — pinning `SuNHeatKernel` to the tower's Bessel

The general-N heat kernel `exp(β·Re Tr U)` has the character-expansion coefficient
`c_λ(β) = ∫_{SU(N)} exp(β·Re Tr U)·χ̄_λ(U) dU`. This file kernel-checks the **SU(2) trivial case**:

    c_0(β) = (2/π)·∫₀^π exp(2β·cos θ)·sin²θ dθ = I₁(2β)/β

via the tower's Weyl measure `(2/π)·sin²θ` and its Bessel `I₁` integral representation. This is the
`j = 0` slice of the full SU(2) reduction `c_j = (2j+1)·I_{2j+1}(2β)/β` — the anchor that pins the
general-N heat kernel to the already-proved Bessel tower.
-/

open Real intervalIntegral
open scoped BigOperators

noncomputable section

namespace QM

/-- **The SU(2) trivial heat-kernel coefficient**: `c_0(β) = I₁(2β)/β`.

`c_0(β) = (2/π)·∫ sin²θ·exp(2β·cos θ) dθ`, and `integral_sin_sq_exp_cos` turns the `sin²` into a
`cos` integral, which `integral_exp_cos_mul_cos_eq_besselI1` evaluates to `π·I₁(2β)`. -/
theorem su2_heat_coeff_trivial (β : ℝ) (hβ : β ≠ 0) :
    (2 / Real.pi) * (∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^2 * Real.exp ((2 * β) * Real.cos θ))
      = besselI 1 (2 * β) / β := by
  have hx : 2 * β ≠ 0 := mul_ne_zero (by norm_num) hβ
  have hsin : (∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ)^2 * Real.exp ((2 * β) * Real.cos θ))
      = (1 / (2 * β)) * (∫ θ in (0 : ℝ)..Real.pi, Real.cos θ * Real.exp ((2 * β) * Real.cos θ)) := by
    simpa using (integral_sin_sq_exp_cos (x := 2 * β) hx)
  rw [hsin]
  have hswap : (∫ θ in (0 : ℝ)..Real.pi, Real.cos θ * Real.exp ((2 * β) * Real.cos θ))
      = (∫ θ in (0 : ℝ)..Real.pi, Real.exp ((2 * β) * Real.cos θ) * Real.cos θ) := by
    apply intervalIntegral.integral_congr
    intro θ hθ
    simp [mul_comm]
  rw [hswap]
  rw [integral_exp_cos_mul_cos_eq_besselI1 (2 * β)]
  field_simp [hx, Real.pi_ne_zero]

end QM
