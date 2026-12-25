import Mathlib
import PaclandProof.QM.LogSobolev

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The weaker skeleton-key contract — quadratic-form domination transports a gap (§16.3)

This is the abstract form of the v6(2) §16.3 mechanism: a mass gap can be transported from the
arithmetic side to the gauge side **without** requiring the two theories to be equivalent.

Setup (in the tower's finite-measure language of `QM.LogSobolev`): `Γ_H` is the gauge Dirichlet
form (the Wilson transfer energy), `Γ_a` is the arithmetic Dirichlet form (the Frobenius energy),
and `variance μ f` is the excited-sector norm² (the projection off the constant vacuum).

- **Domination** `E_H ≥ κ·E_a`: the gauge form dominates the arithmetic form by a factor `κ > 0`.
- **Arithmetic coercivity** `E_a ≥ c·Var`: the arithmetic form already satisfies a Poincaré gap
  `c > 0`.

Then the gauge form satisfies `Poincare μ Γ_H (1/(κ·c))` — a spectral gap `κ·c` — by the spectral
theorem, with **no identification** of `Γ_H` and `Γ_a` and no claim that the two generators coincide.
This is exactly the "weaker skeleton-key contract" of §16.3: one-sided domination + independent
arithmetic coercivity, rather than full equivalence.
-/

open scoped BigOperators

noncomputable section

namespace QM

variable {α : Type*} [Fintype α]

/-- **Quadratic-form domination ⟹ spectral gap (the §16.3 weaker skeleton-key contract).**

If the gauge Dirichlet form `Γ_H` dominates the arithmetic form `Γ_a` by `κ > 0`
(`κ · E_a(f) ≤ E_H(f)` for every `f`), and the arithmetic form independently satisfies a Poincaré
gap `c > 0` (`c · Var(f) ≤ E_a(f)`), then the gauge form satisfies `Poincare μ Γ_H (1/(κ·c))`,
i.e. `Var(f) ≤ (1/(κ·c)) · E_H(f)` — a spectral gap `κ·c` on the excited sector.

No equality of `Γ_H` and `Γ_a` (and no identification of their generators) is assumed: this is the
one-sided domination transport of §16.3, not the full common-generator H. -/
theorem poincare_of_quadratic_form_domination
    {μ : α → ℝ} {Γ_H Γ_a : (α → ℝ) → α → ℝ} {κ c : ℝ}
    (hκ : 0 < κ) (hc : 0 < c)
    (hdom : ∀ f, κ * (∑ x, μ x * Γ_a f x) ≤ ∑ x, μ x * Γ_H f x)
    (hcoer : ∀ f, c * variance μ f ≤ ∑ x, μ x * Γ_a f x) :
    Poincare μ Γ_H (1 / (κ * c)) := by
  intro f
  have hA : c * variance μ f ≤ ∑ x, μ x * Γ_a f x := hcoer f
  have hB : κ * (∑ x, μ x * Γ_a f x) ≤ ∑ x, μ x * Γ_H f x := hdom f
  have hκc : 0 < κ * c := mul_pos hκ hc
  -- Compose: κ · (c · Var) ≤ κ · E_a ≤ E_H.
  have hprod : κ * c * variance μ f ≤ ∑ x, μ x * Γ_H f x := by
    calc
      κ * c * variance μ f = κ * (c * variance μ f) := by ring
      _ ≤ κ * (∑ x, μ x * Γ_a f x) := mul_le_mul_of_nonneg_left hA (le_of_lt hκ)
      _ ≤ ∑ x, μ x * Γ_H f x := hB
  -- Divide out the positive `κ·c`: Var ≤ E_H / (κ·c).
  have hfin : variance μ f ≤ (∑ x, μ x * Γ_H f x) / (κ * c) := by
    rw [le_div_iff₀ hκc]
    nlinarith [hprod]
  -- `E_H / (κ·c) = (1/(κ·c)) · E_H` by field arithmetic; close the goal.
  have hdiv : (∑ x, μ x * Γ_H f x) / (κ * c) = (1 / (κ * c)) * ∑ x, μ x * Γ_H f x := by
    field_simp [hκc.ne']
  rw [← hdiv]
  exact hfin

end QM
