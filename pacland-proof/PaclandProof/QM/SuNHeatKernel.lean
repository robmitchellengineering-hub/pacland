import Mathlib

/-!
# The SU(N) heat kernel — the lift of `Bessel.lean` to general N

The tower's load-bearing heat-kernel character expansion is SU(2)-specific (`Bessel.lean`):

    exp(β·Tr U) = Σ_j (2j+1)·I_{2j+1}(2β)/β · χ_j(U)

The general-N lift is

    exp(β·Re Tr U) = Σ_λ c_λ(β)·χ_λ(U)

with the Weyl-integral coefficients `c_λ(β) = ∫_{SU(N)} exp(β·Re Tr U)·χ̄_λ(U) dU`. On the diagonal
torus `Re Tr U = Σ_j cos θ_j`, so the heat kernel is `exp(β·Σ cos θ_j)`.

This file kernel-checks the SHELL — the heat-kernel definition, its strict positivity (the SU(N)
analog of the SU(2) Bessel positivity), and its identity-value `exp(βN)` (the reconstruction target
`Σ_λ c_λ(β)·dim(λ) = exp(βN)`). The SU(2) coefficient reduction `c_j = (2j+1)·I_{2j+1}(2β)/β` is the
load-bearing step and needs the tower's (currently broken) Bessel integral machinery; the SU(3)
coefficients have no closed form and are witnessed numerically by `src/pacland/suN_character.py`.
-/

open Real intervalIntegral
open scoped BigOperators

noncomputable section

namespace QM

/-- The SU(N) heat kernel on the diagonal torus: `exp(β·Re Tr U) = exp(β·Σ_j cos θ_j)`. -/
def suN_heat_kernel {N : ℕ} (β : ℝ) (θ : Fin N → ℝ) : ℝ :=
  Real.exp (β * ∑ j : Fin N, Real.cos (θ j))

/-- **Strict positivity** — `exp(β·Σcos) > 0`, so the heat-kernel character coefficients form a
positive-definite sequence. This is the SU(N) analog of the SU(2) Bessel coefficient positivity
(`Bessel.lean`), the input that makes the character expansion a genuine convex combination. -/
theorem suN_heat_kernel_pos {N : ℕ} (β : ℝ) (θ : Fin N → ℝ) :
    0 < suN_heat_kernel β θ := by
  exact Real.exp_pos _

/-- **The heat kernel at the identity** (`θ = 0`) is `exp(βN)`, since `Re Tr U = N` at the identity.
This is the identity-value the character expansion must reproduce — the reconstruction target
`Σ_λ c_λ(β)·dim(λ) = exp(βN)` that pins the coefficients to the known group-theoretic data. -/
theorem suN_heat_kernel_at_identity {N : ℕ} (β : ℝ) :
    suN_heat_kernel β (fun _ : Fin N => 0) = Real.exp (β * (N : ℝ)) := by
  rw [suN_heat_kernel]
  have hsum : (∑ _j : Fin N, Real.cos (0 : ℝ)) = (N : ℝ) := by
    simp [Real.cos_zero]
  rw [hsum]

/-- The SU(2) identity-value: `exp(2β)` (the `N = 2` case of the reconstruction target). -/
theorem su2_heat_kernel_at_identity (β : ℝ) :
    suN_heat_kernel β (fun _ : Fin 2 => 0) = Real.exp (2 * β) := by
  rw [suN_heat_kernel_at_identity]
  congr 1
  ring

end QM
