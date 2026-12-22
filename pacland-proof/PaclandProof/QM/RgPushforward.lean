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

/-- **The finite-group block-spin effective action** — the counting-measure (finite-group) instance of
`RgFlow.blockSpinPairEffectiveAction`: `S'(V) = −log Σ_w exp(−β·S(V·w⁻¹, w))`, the honest Gibbs
pushforward with the `∫ dμ` replaced by the finite sum. -/
noncomputable def blockSpinPairEffectiveActionFinite {G : Type*} [Group G] [Fintype G] [DecidableEq G]
    (S : G → G → ℝ) (β : ℝ) : G → ℝ :=
  fun V => -Real.log (∑ w : G, Real.exp (-β * S (V * w⁻¹) w))

/-- **Exponentiating the effective action recovers the fiber mass.** `exp(−S'(V)) = Σ_w exp(−β·S(V·w⁻¹, w))`
— the `−log` in the effective action is exactly inverted by `exp`. -/
theorem blockSpinPairEffectiveActionFinite_exp {G : Type*} [Group G] [Fintype G] [DecidableEq G]
    [Nonempty G] (S : G → G → ℝ) (β : ℝ) (V : G) :
    Real.exp (-(blockSpinPairEffectiveActionFinite S β V)) =
      ∑ w : G, Real.exp (-β * S (V * w⁻¹) w) := by
  unfold blockSpinPairEffectiveActionFinite
  have hpos : 0 < ∑ w : G, Real.exp (-β * S (V * w⁻¹) w) :=
    Finset.sum_pos (fun w _ => Real.exp_pos _) Finset.univ_nonempty
  rw [neg_neg]
  exact Real.exp_log hpos

/-- **The finite-group partition-function equality via the Gibbs pushforward (R37).** The fine
partition function `Σ_{(U0,U1)} exp(−β·S(U0,U1))` equals the coarse partition function
`Σ_V exp(−S'(V))` where `S' = blockSpinPairEffectiveActionFinite` — the exact RG step, matching
`RgFlow.blockSpinPairEffectiveAction` on the counting measure. -/
theorem finite_partition_equal (G : Type*) [Group G] [Fintype G] [DecidableEq G] [Nonempty G]
    (S : G → G → ℝ) (β : ℝ) :
    (∑ p : G × G, Real.exp (-β * S p.1 p.2)) =
      ∑ V : G, Real.exp (-(blockSpinPairEffectiveActionFinite S β V)) := by
  calc
    (∑ p : G × G, Real.exp (-β * S p.1 p.2))
        = ∑ p : G × G, Real.exp (-β * S (p.1 * p.2⁻¹) p.2) := by
          exact rg_sum_invariant G (fun p => Real.exp (-β * S p.1 p.2))
    _ = ∑ V : G, ∑ w : G, Real.exp (-β * S (V * w⁻¹) w) := by
          rw [Finset.sum_product]
    _ = ∑ V : G, Real.exp (-(blockSpinPairEffectiveActionFinite S β V)) := by
          refine Finset.sum_congr rfl (fun V _ => ?_)
          rw [blockSpinPairEffectiveActionFinite_exp G S β V]

/-- **The single-pair symbolic lift (S∘section).** The canonical section `σ(V) = (V, 1)` — this is the
per-pair restriction of `RgFlow.blockSpinEffectiveAction`: S evaluated at the section, NOT the Gibbs
fiber integral. The two constructions genuinely differ. -/
def blockSpinSymbolicSingle {G : Type*} [One G] (S : G → G → ℝ) : G → ℝ :=
  fun V => S V 1

@[simp] theorem blockSpinSymbolicSingle_apply {G : Type*} [One G] (S : G → G → ℝ) (V : G) :
    blockSpinSymbolicSingle S V = S V 1 := rfl

/-- **The obstruction falsifier: the symbolic lift is NOT the Gibbs pushforward (R36).** On any
2-element group, the constant action `S ≡ 1` gives symbolic value `S(1,1) = 1`, while the Gibbs
pushforward is `−log Σ_w exp(0) = −log 2 ≠ 1`. So `blockSpinEffectiveAction` (S∘section) and the
honest fiber integral disagree — the induced interaction is real, not absorbed by the section. -/
theorem symbolic_ne_gibbs_constant (G : Type*) [Group G] [Fintype G] [DecidableEq G] [Nonempty G]
    (hcard : Fintype.card G = 2) :
    blockSpinSymbolicSingle (fun _ _ => (1 : ℝ)) (1 : G) ≠
      blockSpinPairEffectiveActionFinite (fun _ _ => (1 : ℝ)) 0 (1 : G) := by
  have hRHS : blockSpinPairEffectiveActionFinite (fun _ _ => (1 : ℝ)) 0 (1 : G) = -Real.log 2 := by
    unfold blockSpinPairEffectiveActionFinite
    have hsum : (∑ w : G, Real.exp (-(0 : ℝ) * (1 : ℝ))) = (2 : ℝ) := by
      have h : (∑ w : G, Real.exp (-(0 : ℝ) * (1 : ℝ))) = ∑ w : G, (1 : ℝ) := by
        refine Finset.sum_congr rfl (fun w _ => ?_)
        simp [Real.exp_zero]
      rw [h, Finset.sum_const, nsmul_eq_mul]
      simp [hcard]
    rw [hsum]
    simp
  intro h
  have h' : (1 : ℝ) = -Real.log 2 := by
    simpa [blockSpinSymbolicSingle, hRHS] using h
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num : (1 : ℝ) < 2)
  have hlt : -Real.log 2 < (1 : ℝ) := by
    have : -Real.log 2 < 0 := neg_neg_of_pos hlog
    linarith
  rw [← h'] at hlt
  exact (lt_irrefl (1 : ℝ)) hlt

end PaclandProof
