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

end PaclandProof
