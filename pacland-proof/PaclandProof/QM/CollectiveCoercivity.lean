import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Collective coercivity — joint separation of a family of PSD forms (recovered §6)

For a finite family of positive-semidefinite symmetric matrices `Hᵢ`, their kernels intersect in the
kernel of their sum: `ker(Σᵢ Hᵢ) = ∩ᵢ ker Hᵢ`. Hence if the family *jointly separates* (the joint
kernel is `0`), the sum `Σᵢ Hᵢ` has trivial kernel and is therefore coercive — the finite-dimensional
form of `Σᵢ Hᵢ ≥ c·I` that collectively excludes low-energy modes no single `Hᵢ` excludes alone.
-/

noncomputable section

namespace PaclandProof

/-- **Joint-kernel lemma.** For a finite family of PSD matrices, the kernel of the sum is the
intersection of the kernels: `(Σᵢ Hᵢ)·v = 0 ↔ ∀ᵢ, Hᵢ·v = 0`. -/
theorem mulVec_sum_eq_zero_iff_of_posSemidef {ι n : Type*} [Fintype ι] [Fintype n] [DecidableEq ι]
    (H : ι → Matrix n n ℝ) (hH : ∀ i, (H i).PosSemidef) (v : n → ℝ) :
    (∑ i : ι, H i) *ᵥ v = 0 ↔ ∀ i : ι, (H i) *ᵥ v = 0 := by
  constructor
  · intro h
    have hsum_dot : v ⬝ᵥ ((∑ i : ι, H i) *ᵥ v) = ∑ i : ι, v ⬝ᵥ (H i) *ᵥ v := by
      rw [sum_mulVec, dotProduct_sum]
    have hdot_zero : ∑ i : ι, v ⬝ᵥ (H i) *ᵥ v = 0 := by
      rw [← hsum_dot, h]
      simp
    intro i
    have hi_nonneg : 0 ≤ v ⬝ᵥ (H i) *ᵥ v := (hH i).dotProduct_mulVec_nonneg v
    have hi_zero : v ⬝ᵥ (H i) *ᵥ v = 0 := by
      exact (Finset.sum_eq_zero_iff_of_nonneg
        (fun j _ => (hH j).dotProduct_mulVec_nonneg v)).mp hdot_zero i (Finset.mem_univ i)
    exact (Matrix.dotProduct_mulVec_zero_iff (hH i)).mp hi_zero
  · intro h
    rw [sum_mulVec]
    simp [h]

/-- **Collective coercivity.** If a finite PSD family `Hᵢ` jointly separates (only `v = 0` is killed
by every `Hᵢ`), then the sum `Σᵢ Hᵢ` has trivial kernel — the collective form is coercive. This is the
finite-dimensional `Σᵢ Hᵢ ≥ c·I` step that collectively excludes low-energy modes. -/
theorem collective_coercivity {ι n : Type*} [Fintype ι] [Fintype n] [DecidableEq ι]
    (H : ι → Matrix n n ℝ) (hH : ∀ i, (H i).PosSemidef)
    (hjoint : ∀ v : n → ℝ, (∀ i : ι, (H i) *ᵥ v = 0) → v = 0) :
    ∀ v : n → ℝ, (∑ i : ι, H i) *ᵥ v = 0 → v = 0 := by
  intro v hv
  have hall : ∀ i : ι, (H i) *ᵥ v = 0 :=
    (mulVec_sum_eq_zero_iff_of_posSemidef H hH v).mp hv
  exact hjoint v hall

end PaclandProof
