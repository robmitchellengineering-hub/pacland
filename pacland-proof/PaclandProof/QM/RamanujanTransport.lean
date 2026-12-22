import Mathlib
import PaclandProof.QM.QuadraticFormDomination
import PaclandProof.HeckeCoercivity

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Ramanujan-gap instance of the transport (rung 4)

Composes the two research arms: the other arm's concrete arithmetic coercivity
`c_q = (√q−1)²/(q+1) > 0` (`PaclandProof.ramanujan_gap_pos`, #746) is fed as the `c` input of the
abstract one-sided domination transport (`QM.poincare_of_quadratic_form_domination`, #747).

The result is conditional — the domination `κ·E_a ≤ E_H` and the arithmetic Poincaré
`c_q·Var ≤ E_a` are hypotheses, not results: the physical comparison `b(a)` and the continuum
transport remain OPEN (rule 67). This is the *named connective* between the arms, not a proof of H.
-/

noncomputable section

namespace QM

variable {α : Type*} [Fintype α]

/-- **The Ramanujan-gap transport (rung 4).** If the gauge Dirichlet form `Γ_H` dominates the
arithmetic form `Γ_a` by `κ > 0` and `Γ_a` satisfies the Ramanujan arithmetic Poincaré
`c_q·Var ≤ E_a` with `c_q = (√q−1)²/(q+1)` (whose positivity is `PaclandProof.ramanujan_gap_pos`),
then `Γ_H` satisfies `Poincare μ Γ_H (1/(κ·c_q))`. This is the concrete arithmetic coercivity (#746)
composed through the abstract domination transport (#747). -/
theorem poincare_of_ramanujan_gap_domination
    {μ : α → ℝ} {Γ_H Γ_a : (α → ℝ) → α → ℝ} {κ q : ℝ}
    (hκ : 0 < κ) (hq : 1 < q)
    (hdom : ∀ f, κ * (∑ x, μ x * Γ_a f x) ≤ ∑ x, μ x * Γ_H f x)
    (hcoer : ∀ f, (Real.sqrt q - 1)^2 / (q + 1) * variance μ f ≤ ∑ x, μ x * Γ_a f x) :
    Poincare μ Γ_H (1 / (κ * ((Real.sqrt q - 1)^2 / (q + 1)))) :=
  poincare_of_quadratic_form_domination hκ (PaclandProof.ramanujan_gap_pos hq) hdom hcoer

end QM
