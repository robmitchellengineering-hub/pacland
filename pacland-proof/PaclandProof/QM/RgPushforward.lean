import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Exact RG pushforward (Wilson-gap handoff R37, finite-group core)

For a compact group, blocking a pair of fine links `(U0, U1)` into a coarse link `V = U0·U1` with
the redundant coordinate `w = U1` is a measure-preserving change of variables `(U0, U1) ↦ (V, w)`,
by Haar invariance and Fubini. The finite-group core (counting measure) is that the coordinate
change is a bijection, so every sum — in particular the partition function and coarse-observable
moments — is exactly invariant. This is the obstruction-free building block of multiscale
consistency; the cross-scale consistency of independently tuned finer measures (R38) is a *separate*
collective condition, not implied by the per-scale pushforward.
-/

noncomputable section

namespace PaclandProof

/-- **The RG coordinate change.** `(V, w) ↦ (V·w⁻¹, w)` is the inverse of the fine-to-coarse
blocking `(U0, U1) ↦ (U0·U1, U1)`; it is a bijection of `G × G`. -/
def rgCoordEquiv (G : Type*) [Group G] : (G × G) ≃ (G × G) where
  toFun p := (p.1 * p.2, p.2)
  invFun p := (p.1 * p.2⁻¹, p.2)
  left_inv := by
    intro p
    simp [mul_assoc]
  right_inv := by
    intro p
    simp [mul_assoc]

/-- **The fine-link sum is exactly the coarse-link sum (R37, partition-function equality).**
`∑_{(U0,U1)} f(U0, U1) = ∑_{(V,w)} f(V·w⁻¹, w)` — the blocked interaction integrated over the
redundant coordinate `w` reproduces the fine interaction, with no factorization assumption. -/
theorem rg_sum_invariant (G : Type*) [Group G] [Fintype G] [DecidableEq G]
    (f : G × G → ℝ) :
    (∑ p : G × G, f p) = ∑ p : G × G, f (p.1 * p.2⁻¹, p.2) := by
  symm
  simpa [rgCoordEquiv] using Equiv.sum_comp (rgCoordEquiv G).symm f

/-- **The partition function is invariant under the RG coordinate change.** Taking `f` to be the
exponentiated action `exp(-β·S)` gives equal fine and coarse partition functions (R37). -/
theorem rg_partition_equal (G : Type*) [Group G] [Fintype G] [DecidableEq G]
    (β : ℝ) (S : G × G → ℝ) :
    (∑ p : G × G, Real.exp (-β * S p)) =
      ∑ p : G × G, Real.exp (-β * S (p.1 * p.2⁻¹, p.2)) :=
  rg_sum_invariant G (fun p => Real.exp (-β * S p))

end PaclandProof
