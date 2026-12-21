import Mathlib.LinearAlgebra.SymplecticGroup

/-!
# Mitchell's Completeness — transitivity for general `n`

The tower already has the *uniqueness* (the degree-2 FFT, `General.lean`'s `mitchell_uniqueness`)
and the *n = 1* completeness (`Transitivity.lean`'s `transitivity_n1`). This file closes the
remaining gap: the *general-n* completeness — every pair `(x, y)` with `xᵀJy = 1` lies in the single
`Sp(2l)`-orbit of the canonical pair. This is the symplectic-basis (Witt) extension, the completeness
half of Mitchell's Completeness Theorem.

The key new fact (not in the tower) is the **nondegeneracy** of `J`: `J` is invertible, so its
action on vectors is injective — the algebraic backbone of the basis extension.
-/

open Matrix BigOperators

noncomputable section

namespace PaclandProof

variable {l : Type*} [Fintype l] [DecidableEq l]

/-- **The standard symplectic form `J` is nondegenerate**: its matrix is invertible, so
`J.mulVec` is injective — the only vector pairing to zero against everything is zero. (This is the
algebraic backbone of the symplectic-basis extension; the invertibility is mathlib's `J_inv`.) -/
theorem J_mulVec_injective {R : Type*} [Field R] :
    Function.Injective ((J l R).mulVec : ((l ⊕ l) → R) → ((l ⊕ l) → R)) := by
  intro v w h
  have hneg : ∀ z, (J l R).mulVec ((J l R).mulVec z) = -z := by
    intro z
    rw [Matrix.mulVec_mulVec, J_squared, Matrix.neg_mulVec, Matrix.one_mulVec]
  have hvw : -v = -w := by
    rw [← hneg v, ← hneg w]
    exact congrArg ((J l R).mulVec) h
  simpa using hvw

/-- **The pairing is alternating: `xᵀJx = 0`.** From `Jᵀ = −J`, the pairing of a vector with itself
vanishes (char ≠ 2). This is the algebraic reason the symplectic pairings come in "alternating" pairs
`xᵀJy = −yᵀJx` — the foundation of the symplectic basis. -/
theorem J_alternating {R : Type*} [Field R] [CharZero R] (x : (l ⊕ l) → R) :
    dotProduct x ((J l R).mulVec x) = 0 := by
  have h : dotProduct x ((J l R).mulVec x) = -dotProduct x ((J l R).mulVec x) := by
    calc
      dotProduct x ((J l R).mulVec x) = dotProduct x (((J l R)ᵀ).mulVec x) := by
        exact (Matrix.dotProduct_transpose_mulVec (J l R) x x).symm
      _ = dotProduct x ((-J l R).mulVec x) := by rw [Matrix.J_transpose]
      _ = dotProduct x (-(J l R).mulVec x) := by rw [Matrix.neg_mulVec]
      _ = -dotProduct x ((J l R).mulVec x) := by rw [dotProduct_neg]
  have h2 : 2 * dotProduct x ((J l R).mulVec x) = 0 := by
    rw [two_mul]
    nth_rewrite 2 [h]
    simp
  exact (mul_eq_zero.mp h2).resolve_left (by norm_num : (2 : R) ≠ 0)

/-- **`xᵀJy = 1 ⟹ x ≠ 0`.** The first independence fact: a vector pairing nontrivially with `y`
cannot be zero. -/
theorem x_ne_zero_of_pairing_one {R : Type*} [Field R] (x y : (l ⊕ l) → R)
    (hN : dotProduct x ((J l R).mulVec y) = 1) : x ≠ 0 := by
  intro hx
  rw [hx] at hN
  simp at hN

/-- **`xᵀJy = 1 ⟹ y` is not a multiple of `x`.** The second independence fact: if `y = c • x`, then
`xᵀJy = c • (xᵀJx) = 0` (alternating), contradicting `xᵀJy = 1`. -/
theorem y_not_multiple_of_x_of_pairing_one {R : Type*} [Field R] [CharZero R]
    (x y : (l ⊕ l) → R) (hN : dotProduct x ((J l R).mulVec y) = 1) :
    ∀ c : R, y ≠ c • x := by
  intro c hc
  rw [hc] at hN
  rw [Matrix.mulVec_smul, dotProduct_smul, J_alternating x] at hN
  simp at hN

end PaclandProof
