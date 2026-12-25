import Mathlib

/-! # Relational reconstruction — mixed words distinguish the observable algebra

The v8 handoff §12.4, §13.2, §13.9: individual power traces are INSUFFICIENT to identify an operator
algebra; mixed words (traces of products) are required. The concrete model is the two pairs
`(A, A)` and `(A, B)` with `A = diag(1,−1)` and `B = [[0,1],[1,0]]`: they have IDENTICAL individual
spectra and power traces, yet generate DIFFERENT algebras (`ℂ⊕ℂ` vs `M₂(ℂ)`), because the mixed word
`A·B` carries the anticommutation `A·B = −B·A` that `A·A` does not. This is the "relation-first"
criterion: recover the object from compatible observations, not from a single trace. -/

namespace PaclandProof

/-- The two probes: `A = diag(1,−1)` (the diagonal reflection) and `B = [[0,1],[1,0]]` (the swap). -/
def probeA : Matrix (Fin 2) (Fin 2) ℤ := !![1, 0; 0, -1]
def probeB : Matrix (Fin 2) (Fin 2) ℤ := !![0, 1; 1, 0]

/-- Identical individual traces: `tr A = tr B = 0`. -/
theorem trace_A_eq_trace_B : probeA.trace = probeB.trace := by
  norm_num [probeA, probeB, Matrix.trace, Fin.sum_univ_two]

/-- Identical squared traces: `tr A² = tr B² = 2`. -/
theorem trace_A2_eq_trace_B2 : (probeA * probeA).trace = (probeB * probeB).trace := by
  norm_num [probeA, probeB, Matrix.trace, Fin.sum_univ_two]

/-- **Mixed words distinguish:** `tr(A·A) = 2` but `tr(A·B) = 0` — the mixed word `A·B` carries
information invisible to the individual power traces. -/
theorem mixed_word_distinguishes : (probeA * probeA).trace = 2 ∧ (probeA * probeB).trace = 0 := by
  norm_num [probeA, probeB, Matrix.trace, Fin.sum_univ_two]

/-- The extra relation: `A` and `B` anticommute (`A·B = −B·A`), which is what the mixed word detects
and what distinguishes `(A,B)` (generating `M₂`) from `(A,A)` (generating `ℂ⊕ℂ`). -/
theorem anticommute : probeA * probeB = -(probeB * probeA) := by
  ext i j <;> fin_cases i <;> fin_cases j <;>
    norm_num [probeA, probeB, Matrix.mul_apply, Fin.sum_univ_two]

end PaclandProof
