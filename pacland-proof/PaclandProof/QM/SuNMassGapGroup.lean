import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.LinearAlgebra.UnitaryGroup
import PaclandProof.QM.SuNCharacter
import PaclandProof.QM.SuNWilsonLoop

/-!
# The SU(N) adjoint mass gap — the group-side spectral separation (steps 2–3)

The strict bound `c_adj < (N²−1)·c_0` (equivalently `a_adj < a_0`) is elementary on the GROUP side:
the adjoint character `χ_adj(U) = ‖Tr U‖² − 1` is bounded by `dim_adj = N²−1`, with equality iff `U` is
central (a scalar), and `K(U) = exp(β·Re Tr U) > 0` pointwise. This file kernel-checks the two
pointwise rungs — the trace bound `‖Tr U‖ ≤ n` for a unitary, and the weak adjoint-character bound
`‖Tr U‖² − 1 ≤ n² − 1`. The STRICT eigenvalue separation `a_adj < a_0` is the integral of these over the
Haar measure with the center-measure-zero strictness (the next rung). The Wilson-loop rung
(`wilson_loop_gauge_invariant`) is what ties `χ_adj` to the physical gauge-invariant observable.
-/

open scoped BigOperators Matrix

namespace QM

noncomputable section

/-- **The trace of a unitary is bounded by the dimension** — `‖Tr U‖ ≤ n`, the triangle inequality on
the n unit-modulus diagonal entries (`entry_norm_bound_of_unitary`). First rung of the elementary
mass-gap bound. -/
theorem trace_norm_le_card_of_unitary {n : ℕ} (U : Matrix (Fin n) (Fin n) ℂ)
    (hU : U ∈ Matrix.unitaryGroup (Fin n) ℂ) :
    ‖Matrix.trace U‖ ≤ (n : ℝ) := by
  calc
    ‖Matrix.trace U‖ = ‖∑ i : Fin n, U i i‖ := by simp [Matrix.trace]
    _ ≤ ∑ i : Fin n, ‖U i i‖ := norm_sum_le _ _
    _ ≤ ∑ i : Fin n, (1 : ℝ) := by
        refine Finset.sum_le_sum ?_
        intro i _
        exact entry_norm_bound_of_unitary hU i i
    _ = (n : ℝ) := by simp

/-- **The SU(N) adjoint character is bounded by its dimension** — `χ_adj(U) = ‖Tr U‖² − 1 ≤ n² − 1`,
from the trace bound `‖Tr U‖ ≤ n`. This is the WEAK half of the mass-gap bound; the STRICT half is
`χ_adj < n²−1` off the finite center (equality iff `U` is a scalar), and `K > 0` then gives
`a_adj < a_0` by the strict integral inequality. -/
theorem suN_adjoint_character_le_dimension {n : ℕ} (U : Matrix (Fin n) (Fin n) ℂ)
    (hU : U ∈ Matrix.unitaryGroup (Fin n) ℂ) :
    ‖Matrix.trace U‖ ^ 2 - 1 ≤ (n : ℝ) ^ 2 - 1 := by
  have htr : ‖Matrix.trace U‖ ≤ (n : ℝ) := trace_norm_le_card_of_unitary U hU
  have hsq : ‖Matrix.trace U‖ ^ 2 ≤ (n : ℝ) ^ 2 := by
    rw [sq_le_sq]
    rw [abs_of_nonneg (norm_nonneg _), abs_of_nonneg (by positivity : 0 ≤ (n : ℝ))]
    exact htr
  linarith

end
end QM
