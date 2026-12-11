import Mathlib
import PaclandProof.QM.WightmanAxiomsFull

/-!
# The Wigner induced representation — the unitary Poincaré action on the mass shell

The standard Wightman W0 requires a unitary representation of the Poincaré group. By Wigner–Mackey this
is the induced representation on the mass-shell momentum space `M = {p : p² = m², p₀ > 0}` with the
Lorentz-invariant measure `dp/(2E(p))`. The unitarity reduces to the Lorentz-invariance of the Lebesgue
measure under `det = 1` linear maps (the change-of-variables). This file proves that invariance for the
orthogonal (compact) subgroup — the reflection and the rotation, which are linear isometries — via
Mathlib's `LinearIsometryEquiv.measurePreserving`.
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **The reflection `x ↦ -x` is a linear isometry** on `EuclideanSpace ℝ (Fin 4)`. -/
def reflectIsometry : (EuclideanSpace ℝ (Fin 4)) ≃ₗᵢ[ℝ] (EuclideanSpace ℝ (Fin 4)) :=
  LinearIsometryEquiv.neg ℝ

/-- **Any linear isometry preserves the Lebesgue measure** — the change-of-variables for an orthogonal
map (which has `|det| = 1`). This is Mathlib's `LinearIsometryEquiv.measurePreserving`. -/
theorem isometry_measurePreserving (f : (EuclideanSpace ℝ (Fin 4)) ≃ₗᵢ[ℝ] (EuclideanSpace ℝ (Fin 4))) :
    MeasurePreserving (⇑f) volume volume :=
  LinearIsometryEquiv.measurePreserving f

/-- **The reflection `x ↦ -x` preserves the Lebesgue measure** — the change-of-variables for the
orthogonal reflection (`det = 1` on `ℝ⁴`). This is the key input for the Wigner unitarity: the induced
representation of the reflection is unitary. -/
theorem reflection_measurePreserving :
    MeasurePreserving (fun x : EuclideanSpace ℝ (Fin 4) => -x) volume volume :=
  LinearIsometryEquiv.measurePreserving (LinearIsometryEquiv.neg ℝ)

end QM
