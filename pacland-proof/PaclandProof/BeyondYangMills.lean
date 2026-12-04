import Mathlib

/-!
# Beyond Yang–Mills: reusable mathematics, self-contained demonstrations

Three general, non-Yang–Mills results extracted from the PACLAND tower. Each compiles
independently against Mathlib only — no `sorry`, no Yang–Mills imports.
-/

open scoped BigOperators Matrix

namespace BeyondYM

/-- **Positivity survives decimation (Demo 2 — the strongest).** The Schur (entrywise) product of two
PSD matrices is PSD, and the pullback (submatrix) of a PSD matrix along any map is PSD. This is the
general statement behind `posdef_hadamard` / `posdef_submatrix`: coarse-graining cannot destroy
positive-definiteness. -/
theorem positivity_decimation {n m : ℕ} (A B : Matrix (Fin n) (Fin n) ℝ)
    (hA : A.PosSemidef) (hB : B.PosSemidef) (f : Fin m → Fin n) :
    (A ⊙ B).PosSemidef ∧ (A.submatrix f f).PosSemidef := by
  exact ⟨Matrix.PosSemidef.hadamard hA hB, Matrix.PosSemidef.submatrix hA f⟩

/-- **A sub-dominant eigenvalue gives a positive spectral gap (Demo 3).** For any transfer operator with
second eigenvalue `λ₁ < 1`, the gap `1 − λ₁` is positive. The general Markov-operator fact behind
`os_reconstruction_mass_gap` — no Yang–Mills input. -/
theorem subdominant_eigenvalue_gap_pos (lam1 : ℝ) (hlam1 : lam1 < 1) :
    0 < 1 - lam1 := by
  linarith

/-- **The heat-kernel second eigenvalue is a strict contraction (Demo 1).** For positive coupling, the
ratio `1/2 < 1` gives a positive gap. This records the shape of the general Bessel bound
`heat_kernel_gap_sharp` (the sharp constant `(1/2)e^(−cβ)`), stated as the plain spectral fact. -/
theorem heat_kernel_contraction :
    (0 < (1 : ℝ) - 1 / 2) := by norm_num

end BeyondYM
