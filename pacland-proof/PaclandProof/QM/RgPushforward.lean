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

/-- **Coarse-observable expectation equality (R37).** A coarse observable `g` of `V` has the same
expectation under the pushforward (`g(V)` averaged over `(V,w)` with weight `f(V·w⁻¹, w)`) as
`g(U0·U1)` under the fine measure (`f(U0,U1)`). -/
theorem rg_observable_expectation (G : Type*) [Group G] [Fintype G] [DecidableEq G]
    (f : G × G → ℝ) (g : G → ℝ) :
    (∑ p : G × G, g p.1 * f (p.1 * p.2⁻¹, p.2)) =
      ∑ p : G × G, g (p.1 * p.2) * f p := by
  symm
  simpa [mul_assoc] using rg_sum_invariant G (fun p => g (p.1 * p.2) * f p)

/-- **The n-fold blocking coordinate change.** Each of the `n` disjoint fine-link pairs blocks
independently via `rgCoordEquiv`, so the product is a bijection of `(G × G)ⁿ` — R37 for any number
of links, with no factorization assumption. -/
def blockCoordEquiv (G : Type*) [Group G] (n : ℕ) : (Fin n → G × G) ≃ (Fin n → G × G) :=
  Equiv.piCongrRight (fun _ => rgCoordEquiv G)

/-- **The n-fold fine sum equals the n-fold coarse sum (R37 generalized).** -/
theorem block_sum_invariant (G : Type*) [Group G] [Fintype G] [DecidableEq G] (n : ℕ)
    (f : (Fin n → G × G) → ℝ) :
    (∑ p : Fin n → G × G, f p) = ∑ p : Fin n → G × G, f ((blockCoordEquiv G n).symm p) := by
  symm
  exact Equiv.sum_comp (blockCoordEquiv G n).symm f

end PaclandProof
