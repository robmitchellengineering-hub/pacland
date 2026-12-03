import Mathlib
import PaclandProof.QM.CayleyGeneral
import PaclandProof.QM.CayleyMatching

/-!
# The general Cayley identity `det A = (Pf A)²` — the final assembly

Assembling the already-landed ingredients (`CayleyGeneral`: the odd-cycle cancellation via
`reverseZeroCycle`; `CayleyMatching`: the matching structure) into `det A = (pfaffian m A)²` for every
even-dimensional antisymmetric matrix. Done incrementally, one lemma per rung:

1. `det_eq_sum_fixedPointFree` — the Leibniz sum restricts to fixed-point-free permutations (a fixed
   point contributes `A i i = 0`).
2. (odd-cycle cancellation) — fixed-point-free permutations with an odd cycle cancel in pairs via
   `reverseZeroCycle`.
3. (even-cycle ↔ matchings) — the remaining all-even-cycle permutations pair into matchings, squaring
   the sum.
4. `det_eq_pfaffian_sq` — the final assembly.
-/

open Matrix
open scoped BigOperators

noncomputable section

namespace QM

/-- **Step 1: fixed points vanish.** The determinant Leibniz sum (`det_apply'`) over all permutations
equals the sum over fixed-point-free permutations: a permutation with a fixed point `i` carries a factor
`A i i`, which is `0` by antisymmetry (`antisymm_diagonal_eq_zero`). -/
theorem det_eq_sum_fixedPointFree {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) (hA : A.transpose = -A) :
    Matrix.det A = ∑ σ : Equiv.Perm (Fin n), if (∀ i, σ i ≠ i) then ((Equiv.Perm.sign σ : ℤ) : ℂ) * ∏ i, A (σ i) i else 0 := by
  rw [Matrix.det_apply']
  apply Finset.sum_congr rfl
  intro σ hσ
  by_cases h : ∀ i, σ i ≠ i
  · simp [h]
  · have hfix : ∃ i, σ i = i := by
      simpa using not_forall.mp h
    rcases hfix with ⟨i, hi⟩
    have hii : A i i = 0 := antisymm_diagonal_eq_zero A hA i
    have hterm : (∏ x : Fin n, A (σ x) x) = 0 := by
      have hi' : A (σ i) i = 0 := by rw [hi, hii]
      exact Finset.prod_eq_zero (Finset.mem_univ i) hi'
    simp [h, hterm]

end QM
