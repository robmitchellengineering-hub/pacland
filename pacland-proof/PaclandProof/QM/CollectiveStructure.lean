import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Collective structure detection — the higher-order obstruction (QUATERNION-INTERMEDIATE-ORDERS-DEC22)

The instrument: local/pairwise compatibility does not recover collective structure. Concrete core: the
tuple `(0,0,0,2)` over `ℤ⁴` has all entries of common parity (every *pair* agrees), yet its coordinate
sum `2` is not divisible by `4` — so the collective condition `Σ vᵢ ≡ 0 (mod 4)` is invisible to every
pairwise "same parity" test. This is the algebraic form of the collective obstruction (§30) that the
`γ ≥ 6(aM*)²` input (collective coercivity across colours/times) must overcome.
-/

noncomputable section

namespace PaclandProof

/-- **Higher-order obstruction: pairwise parity does not force collective `sum ≡ 0 (mod 4)`.** The
vector `(0,0,0,2) : ℤ⁴` has all entries even (pairwise common parity), but its sum `2` is not divisible
by `4`. Hence pairwise compatibility is strictly weaker than the collective (mod-4) constraint. -/
theorem collective_obstruction_counterexample :
    (∀ i j : Fin 4, (![0, 0, 0, 2] : Fin 4 → ℤ) i % 2 = (![0, 0, 0, 2] : Fin 4 → ℤ) j % 2) ∧
      ¬ (4 ∣ ∑ i : Fin 4, (![0, 0, 0, 2] : Fin 4 → ℤ) i) := by
  constructor
  · intro i j
    fin_cases i <;> fin_cases j <;> norm_num
  · intro h
    norm_num [Fin.sum_univ_four] at h

/-- **Submodularity union bound (the many-shadow telescoping).** For a monotone submodular set
function `r` (diminishing returns: adding an element to a larger set gains no more than to a smaller
set), the gain of adding the whole finite set `O` to `S` is at most the sum of the individual marginal
gains `r(insert j S) − r S`. This is the core telescoping inequality behind the greedy
`(1 − 1/e)`-rank approximation. -/
theorem submodular_union_bound {ι : Type*} [DecidableEq ι]
    (r : Finset ι → ℝ) (hr0 : r ∅ = 0)
    (hsub : ∀ ⦃S T⦄, S ⊆ T → ∀ j, r (insert j T) - r T ≤ r (insert j S) - r S)
    (S O : Finset ι) :
    r (O ∪ S) - r S ≤ ∑ j ∈ O, (r (insert j S) - r S) := by
  classical
  induction O using Finset.induction_on with
  | empty => simp
  | insert a O haO ih =>
      have hsub_a : r (insert a (O ∪ S)) - r (O ∪ S) ≤ r (insert a S) - r S :=
        hsub (by simp) a
      calc
        r (insert a O ∪ S) - r S = r (insert a (O ∪ S)) - r S := by
          simp
        _ = (r (insert a (O ∪ S)) - r (O ∪ S)) + (r (O ∪ S) - r S) := by ring
        _ ≤ (r (insert a S) - r S) + (r (O ∪ S) - r S) := by nlinarith [hsub_a]
        _ ≤ (r (insert a S) - r S) + (∑ j ∈ O, (r (insert j S) - r S)) := by
          nlinarith [ih]
        _ = ∑ j ∈ insert a O, (r (insert j S) - r S) := by
          rw [Finset.sum_insert haO, add_comm]

/-- **Average (pigeonhole) lemma.** If `a ≤ Σ_{j∈O} f j` over a nonempty finite set, then some
`j ∈ O` attains at least the average `a / |O|`. -/
theorem exists_ge_average {ι : Type*} [DecidableEq ι] {O : Finset ι} (f : ι → ℝ) {a : ℝ}
    (hO : O.Nonempty) (h : a ≤ ∑ j ∈ O, f j) :
    ∃ j ∈ O, a / (O.card : ℝ) ≤ f j := by
  classical
  obtain ⟨j, hj, hjmax⟩ := Finset.exists_max_image O f hO
  refine ⟨j, hj, ?_⟩
  have hfj : (∑ k ∈ O, f k) / (O.card : ℝ) ≤ f j := by
    have hle : ∑ k ∈ O, f k ≤ (O.card : ℝ) * f j := by
      calc
        ∑ k ∈ O, f k ≤ ∑ k ∈ O, f j := Finset.sum_le_sum (fun k hk => hjmax k hk)
        _ = (O.card : ℝ) * f j := by simp [nsmul_eq_mul]
    have hcard : 0 < (O.card : ℝ) := Nat.cast_pos.mpr (Finset.card_pos.mpr hO)
    exact (div_le_iff₀ hcard).mpr (by nlinarith [hle])
  have havg : a / (O.card : ℝ) ≤ (∑ k ∈ O, f k) / (O.card : ℝ) := by
    exact div_le_div_of_nonneg_right h (Nat.cast_nonneg _)
  linarith

/-- **Greedy one-step gain.** For a monotone submodular `r`, some `j ∈ O` has marginal gain at least
`(r O − r S) / |O|` — the core step of the greedy `(1−1/e)` approximation. -/
theorem greedy_one_step {ι : Type*} [DecidableEq ι]
    (r : Finset ι → ℝ) (hr0 : r ∅ = 0)
    (hmono : ∀ ⦃S T⦄, S ⊆ T → r S ≤ r T)
    (hsub : ∀ ⦃S T⦄, S ⊆ T → ∀ j, r (insert j T) - r T ≤ r (insert j S) - r S)
    (S O : Finset ι) (hO : O.Nonempty) :
    ∃ j ∈ O, (r O - r S) / (O.card : ℝ) ≤ r (insert j S) - r S := by
  have hunion : r (O ∪ S) - r S ≤ ∑ j ∈ O, (r (insert j S) - r S) :=
    submodular_union_bound r hr0 hsub S O
  have hmono' : r O ≤ r (O ∪ S) := hmono (by simp)
  have h : r O - r S ≤ ∑ j ∈ O, (r (insert j S) - r S) := by nlinarith [hmono', hunion]
  exact exists_ge_average (fun j => r (insert j S) - r S) hO h

/-- **Greedy contraction.** If `S'` is a greedy step from `S` (every `j ∈ O` gains no more than the
step `r S' − r S`) and `|O| ≤ k`, then `r O − r S ≤ k·(r S' − r S)` — the multiplied form of
`r O − r S' ≤ (1−1/k)(r O − r S)`, the induction step of the greedy `(1−1/e)` bound. -/
theorem greedy_contraction {ι : Type*} [DecidableEq ι]
    (r : Finset ι → ℝ)
    (hmono : ∀ ⦃S T⦄, S ⊆ T → r S ≤ r T)
    (hsub : ∀ ⦃S T⦄, S ⊆ T → ∀ j, r (insert j T) - r T ≤ r (insert j S) - r S)
    {k : ℕ} {S S' O : Finset ι} (hS'sub : S ⊆ S') (hOcard : O.card ≤ k)
    (hmax : ∀ j' ∈ O, r (insert j' S) - r S ≤ r S' - r S) :
    r O - r S ≤ (k : ℝ) * (r S' - r S) := by
  have h1 : r O - r S ≤ ∑ j ∈ O, (r (insert j S) - r S) := by
    have hunion : r (O ∪ S) - r S ≤ ∑ j ∈ O, (r (insert j S) - r S) :=
      submodular_union_bound r (by simp) hsub S O
    have hmono' : r O ≤ r (O ∪ S) := hmono (by simp)
    nlinarith [hmono', hunion]
  have h2 : ∑ j ∈ O, (r (insert j S) - r S) ≤ (O.card : ℝ) * (r S' - r S) := by
    have hle : ∑ j ∈ O, (r (insert j S) - r S) ≤ ∑ j ∈ O, (r S' - r S) :=
      Finset.sum_le_sum (fun j hj => hmax j hj)
    have hconst : ∑ j ∈ O, (r S' - r S) = (O.card : ℝ) * (r S' - r S) := by
      simp [nsmul_eq_mul]
    rwa [hconst] at hle
  have h3 : (O.card : ℝ) * (r S' - r S) ≤ (k : ℝ) * (r S' - r S) := by
    have hgain : 0 ≤ r S' - r S := by
      have hmonoS' : r S ≤ r S' := hmono hS'sub
      nlinarith
    have hcast : (O.card : ℝ) ≤ (k : ℝ) := Nat.cast_le.mpr hOcard
    nlinarith [hcast, hgain]
  nlinarith [h1, h2, h3]

end PaclandProof
