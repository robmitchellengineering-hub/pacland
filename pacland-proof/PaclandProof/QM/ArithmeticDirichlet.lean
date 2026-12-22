import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The arithmetic Dirichlet operator (v6(2) §16.2)

For a family of unitary Frobenius operators `F_p`, the arithmetic Dirichlet operator
`L = Σ_p w_p(2I − F_p − F_p*)` is positive with kernel the joint-invariant sector, because
`2I − F − F* = (I−F)*(I−F)` for unitary `F`, so `⟨v,Lv⟩ = Σ_p w_p ‖(I−F_p)v‖² ≥ 0`.

This file kernel-checks the core matrix identity. The sum form over `p` and the kernel
characterisation (kernel = joint-invariant sector) follow from the same identity.
-/

noncomputable section

namespace PaclandProof

/-- **The Dirichlet identity**: for a unitary `F` (`Fᴴ·F = 1`), the form `2I − F − Fᴴ` equals
`(I−F)ᴴ(I−F)`, so its quadratic form is `‖(I−F)v‖² ≥ 0`. This is why the arithmetic Dirichlet
operator `Σ_p w_p(2I − F_p − F_p*)` is positive with kernel the invariant sector. -/
theorem dirichlet_form_eq {n : Type*} [Fintype n] [DecidableEq n]
    (F : Matrix n n ℂ) (hF : Matrix.conjTranspose F * F = 1) :
    Matrix.conjTranspose (1 - F) * (1 - F) + F + Matrix.conjTranspose F = (1 : Matrix n n ℂ) + 1 := by
  rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_one]
  calc
    (1 - Matrix.conjTranspose F) * (1 - F) + F + Matrix.conjTranspose F
        = (1 - F - Matrix.conjTranspose F + Matrix.conjTranspose F * F) + F + Matrix.conjTranspose F := by
            noncomm_ring
    _ = (1 - F - Matrix.conjTranspose F + 1) + F + Matrix.conjTranspose F := by rw [hF]
    _ = (1 : Matrix n n ℂ) + 1 := by noncomm_ring

end PaclandProof
