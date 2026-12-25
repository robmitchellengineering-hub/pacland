import Mathlib
import PaclandProof.QM.RamanujanTransport
import PaclandProof.QM.HeatTransferDomination

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The H-machinery assembly (the domination route to the mass gap)

Composes the whole H-reconstruction transport into ONE theorem: the spectral lift
`heat_transfer_domination_spectral` (hH) + the Bourgain–Gamburd bound (hL) give the domination
(`heat_transfer_domination_operator`), which with the Ramanujan arithmetic Poincaré (hcoer) yields the
physical Poincaré gap via `poincare_of_ramanujan_gap_domination`.

The two OPEN inputs are now explicit named hypotheses: `hL` (the BG arithmetic expansion) and
`hcoer` (the Ramanujan expander Poincaré) — both cited arithmetic results, not assumed silently.
-/

noncomputable section

open scoped BigOperators
open QM

/-- **The H-machinery mass gap (the domination route, fully assembled).** If the heat-kernel form
dominates `b·min(k·E_C, 2·norm²)` (`hH`, proved by `heat_transfer_domination_spectral`), the arithmetic
form `E_a = Σμ·Γ_a` satisfies the BG bound `E_a ≤ min(k·E_C, 2·norm²)` (`hL`, cited), and the Ramanujan
arithmetic Poincaré holds (`hcoer`, cited), then `Poincare μ Γ_H (1/(κ·c_q))` — the physical mass gap
`κ·c_q` with `c_q = (√q−1)²/(q+1)`. This is the single assembly of the H-reconstruction: the gauge
Dirichlet form `Γ_H` (the physical Wilson form) satisfies a Poincaré gap, with the two cited arithmetic
inputs made explicit. -/
theorem h_machinery_mass_gap
    {α : Type*} [Fintype α] {μ : α → ℝ} {Γ_H Γ_a : (α → ℝ) → α → ℝ} {E_C norm2 : (α → ℝ) → ℝ} {κ k q : ℝ}
    (hκ : 0 < κ) (hk : 0 < k) (hq : 1 < q)
    (hH : ∀ f, κ * min (k * E_C f) (2 * norm2 f) ≤ ∑ x, μ x * Γ_H f x)
    (hL : ∀ f, (∑ x, μ x * Γ_a f x) ≤ min (k * E_C f) (2 * norm2 f))
    (hcoer : ∀ f, (Real.sqrt q - 1)^2 / (q + 1) * variance μ f ≤ ∑ x, μ x * Γ_a f x) :
    Poincare μ Γ_H (1 / (κ * ((Real.sqrt q - 1)^2 / (q + 1)))) := by
  have hdom : ∀ f, κ * (∑ x, μ x * Γ_a f x) ≤ ∑ x, μ x * Γ_H f x := by
    intro f
    exact heat_transfer_domination_operator
      (E_H := fun f => ∑ x, μ x * Γ_H f x)
      (E_L := fun f => ∑ x, μ x * Γ_a f x)
      (E_C := E_C) (norm2 := norm2) κ k (le_of_lt hκ) hH hL f
  exact poincare_of_ramanujan_gap_domination hκ hq hdom hcoer

end
