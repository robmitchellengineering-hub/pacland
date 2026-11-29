import Mathlib
import PaclandProof.QM.FullLattice

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The non-Abelian block-spin holonomy (the ordered-product lift)

`BlockSpin.blockSpin` and its holonomy preservation are stated on `[CommGroup G]` via the `Finset.prod`
(which needs commutativity because a `Finset` is unordered). The non-Abelian SU(2) block-spin
`blockSpinSU2` uses the *ordered* product: the holonomy is the left-to-right product of the fine links,
which for a non-commutative group is a recursive product, not a `Finset.prod`. This file proves the
non-Abelian holonomy preservation — the ordered product of the `2n` fine links equals the ordered product
of the `n` coarse links — by associativity alone (no commutativity).
-/

noncomputable section

open scoped BigOperators

namespace QM

/-- The ordered (left-to-right) holonomy: `holonomy U n = U 0 · U 1 · … · U (n−1)`, with the multiplication
in the order the links appear (not a `Finset` sum/product, so it is valid for a non-commutative monoid). -/
def holonomy {G : Type*} [Monoid G] (U : ℕ → G) : ℕ → G
  | 0 => 1
  | (n + 1) => holonomy U n * U n

/-- **The non-Abelian block-spin preserves the ordered holonomy.** The ordered product of the `2n` fine
SU(2) links equals the ordered product of the `n` coarse links — `U0·U1·…·U(2n−1) =
(U0·U1)·(U2·U3)·…·(U(2n−2)·U(2n−1))` — by associativity of the (non-commutative) product. This is the
non-Abelian lift of `BlockSpin.blockSpin_preserves_holonomy`. -/
theorem blockSpinSU2_preserves_holonomy (U : ℕ → Matrix.specialUnitaryGroup (Fin 2) ℂ) (n : ℕ) :
    holonomy U (2 * n) = holonomy (blockSpinSU2 U) n := by
  induction' n with n ih
  · simp [holonomy]
  · rw [show 2 * (n + 1) = 2 * n + 2 by ring]
    rw [holonomy, holonomy, holonomy]
    rw [ih]
    rw [blockSpinSU2]
    rw [mul_assoc]

end QM
