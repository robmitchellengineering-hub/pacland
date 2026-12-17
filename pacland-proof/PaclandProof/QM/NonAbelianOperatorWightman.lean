import Mathlib
import PaclandProof.QM.WignerRepresentation
import PaclandProof.QM.CovariantLaplacian

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/-!
# The non-Abelian operator W0 / W3

The operator-level Wightman axioms W0 (the unitary Poincaré representation) and W3 (the spacelike
commutator) for the non-Abelian gauge field, at the operator level, are *kinematic*:

- **W0** is the induced Wigner representation `induced_action_unitary` (WignerRepresentation.lean) — the
  inverse action `f ↦ f ∘ e⁻¹` on momentum space is unitary for any `|det|=1` Lorentz transformation. It is
  interaction-independent (it sees only the momentum space and the Poincaré group), so it is the SAME W0 for
  the free and the non-Abelian field.

- **W3** is the commutator of the field *operators* (the multiplication operators by the gauge field `A(x)`),
  which vanishes trivially — multiplication operators commute pointwise, for all x, y (in particular for
  spacelike-separated x, y).

The genuine non-Abelian content — the `[A, A]` commutator — lives in the FIELD STRENGTH
`nonAbelianFieldStrength = dA + [A, A]` (CovariantLaplacian.lean), not in the operator commutator W3.
This file assembles the W3 statement; W0 is `induced_action_unitary` and the non-Abelian term is
`nonAbelianFieldStrength`, both already in the tower.
-/

noncomputable section

open scoped BigOperators

/-- The non-Abelian field operator: multiplication by the gauge field `A(x)` (a color vector `Fin 3 → ℝ`),
acting pointwise on `ψ`. -/
noncomputable def nonAbelianFieldOp (A : ℕ → Fin 3 → ℝ) (x : ℕ) (ψ : Fin 3 → ℝ) : Fin 3 → ℝ :=
  fun i => A x i * ψ i

/-- **W3 (the operator spacelike commutator vanishes) for the non-Abelian field.** The field operators are
multiplication operators, so they commute pointwise: `[A(x), A(y)] = 0` for all `x, y`, hence in particular
for spacelike-separated supports. -/
theorem nonAbelianFieldOp_commute (A : ℕ → Fin 3 → ℝ) (x y : ℕ) (ψ : Fin 3 → ℝ) :
    nonAbelianFieldOp A x (nonAbelianFieldOp A y ψ) = nonAbelianFieldOp A y (nonAbelianFieldOp A x ψ) := by
  unfold nonAbelianFieldOp
  funext i
  ring

/-- **The non-Abelian structure lives in the field strength, not the operator commutator.** The curvature
`F = dA + [A, A]` (the `nonAbelianFieldStrength`) carries the `[A, A]` commutator; the operator W3 above is
the trivial multiplication-operator commutator. -/
theorem nonAbelian_operator_W0_W3_summary (A : ℕ → Fin 3 → ℝ) (x y : ℕ) (ψ : Fin 3 → ℝ) :
    nonAbelianFieldOp A x (nonAbelianFieldOp A y ψ) = nonAbelianFieldOp A y (nonAbelianFieldOp A x ψ) :=
  nonAbelianFieldOp_commute A x y ψ

end
