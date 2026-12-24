import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Collective coercivity — joint separation of a family of PSD forms (recovered §6)

For a finite family of positive-semidefinite symmetric matrices `H i`, their kernels intersect in the
kernel of their sum: `ker (Σ i, H i) = ∩ i, ker (H i)`. Hence if the family *jointly separates* (the
joint kernel is `0`), the sum `Σ i, H i` has trivial kernel and is therefore coercive — the
finite-dimensional form of `Σ i, H i ≥ c·I` that collectively excludes low-energy modes no single
`H i` excludes alone.
-/

noncomputable section

open scoped Matrix

namespace PaclandProof

/-- **Joint-kernel lemma.** For a finite family of PSD matrices, the kernel of the sum is the
intersection of the kernels: `(Σ i, H i)·v = 0 ↔ ∀ i, (H i)·v = 0`. -/
theorem mulVec_sum_eq_zero_iff_of_posSemidef {ι n : Type*} [Fintype ι] [Fintype n] [DecidableEq ι]
    (H : ι → Matrix n n ℝ) (hH : ∀ i, (H i).PosSemidef) (v : n → ℝ) :
    (∑ i : ι, H i) *ᵥ v = 0 ↔ ∀ i : ι, (H i) *ᵥ v = 0 := by
  constructor
  · intro h
    have hsum_dot : v ⬝ᵥ ((∑ i : ι, H i) *ᵥ v) = ∑ i : ι, v ⬝ᵥ (H i) *ᵥ v := by
      rw [Matrix.sum_mulVec, dotProduct_sum]
    have hdot_zero : ∑ i : ι, v ⬝ᵥ (H i) *ᵥ v = 0 := by
      rw [← hsum_dot, h]
      simp
    intro i
    have hi_zero : v ⬝ᵥ (H i) *ᵥ v = 0 := by
      exact (Finset.sum_eq_zero_iff_of_nonneg
        (fun j _ => (hH j).dotProduct_mulVec_nonneg v)).mp hdot_zero i (Finset.mem_univ i)
    exact ((hH i).dotProduct_mulVec_zero_iff).mp hi_zero
  · intro h
    rw [Matrix.sum_mulVec]
    simp [h]

/-- **Collective coercivity.** If a finite PSD family `H i` jointly separates (only `v = 0` is killed
by every `H i`), then the sum `Σ i, H i` has trivial kernel — the collective form is coercive. This is
the finite-dimensional `Σ i, H i ≥ c·I` step that collectively excludes low-energy modes. -/
theorem collective_coercivity {ι n : Type*} [Fintype ι] [Fintype n] [DecidableEq ι]
    (H : ι → Matrix n n ℝ) (hH : ∀ i, (H i).PosSemidef)
    (hjoint : ∀ v : n → ℝ, (∀ i : ι, (H i) *ᵥ v = 0) → v = 0) :
    ∀ v : n → ℝ, (∑ i : ι, H i) *ᵥ v = 0 → v = 0 := by
  intro v hv
  have hall : ∀ i : ι, (H i) *ᵥ v = 0 :=
    (mulVec_sum_eq_zero_iff_of_posSemidef H hH v).mp hv
  exact hjoint v hall


/-- **R2 — positive definiteness from a trivial kernel.** A symmetric positive-semidefinite matrix
whose quadratic form has a trivial kernel is **positive definite**: for every nonzero `x`,
`0 < xᵀ S x`. This is the quantitative step of the collective coercivity — it turns the joint
separation (`collective_coercivity`) into the strict-positivity that a Poincaré/gap argument needs,
via Mathlib's `posDef_iff_posSemidef_and_mulVec_injective`. -/
theorem posDef_of_posSemidef_of_mulVec_injective {n : Type*} [Fintype n]
    (S : Matrix n n ℝ) (hPSD : S.PosSemidef)
    (hker : ∀ v : n → ℝ, S *ᵥ v = 0 → v = 0) :
    S.PosDef := by
  refine Matrix.posDef_iff_posSemidef_and_mulVec_injective.mpr ⟨hPSD, ?_⟩
  intro x y hxy
  have h : S *ᵥ (x - y) = 0 := by
    rw [Matrix.mulVec_sub, hxy, sub_self]
  have hxy0 : x - y = 0 := hker (x - y) h
  exact sub_eq_zero.mp hxy0

end PaclandProof
