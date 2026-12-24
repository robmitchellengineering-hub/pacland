import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell

# The transporter obstruction — the primitive-column lemma (Level C)

The integrality arm of the three-arm transporter obstruction, kernel-checked. If an
integer matrix `RZ` has **primitive columns** (each column admits an integer combination
summing to 1 — equivalently the column gcd is 1), and `T` is diagonal, then `RZ * T`
integral forces every diagonal entry of `T` to be an integer. Hence a diagonal `T` whose
determinant is `1/2` (forcing a non-integral diagonal entry) can never make `RZ * T`
integral — the pure-torus transporter is impossible.

This is the mass-gap "proof arm" applied to the transporter: exact, no `sorry`, no `axiom`.
-/

open Matrix
noncomputable section
namespace Transporter

/-- Multiplying on the right by a diagonal matrix collapses the product to a single term:
`(R * T) i j = R i j * T j j`. -/
lemma mul_diagonal_apply {n : ℕ} (R : Matrix (Fin n) (Fin n) ℚ)
    (T : Matrix (Fin n) (Fin n) ℚ) (hdiag : ∀ i j, i ≠ j → T i j = 0) (i j : Fin n) :
    (R * T) i j = R i j * T j j := by
  classical
  simp only [Matrix.mul_apply]
  rw [Finset.sum_eq_single j]
  · intro b _ hb
    rw [hdiag b j hb, mul_zero]
  · intro hj
    exfalso
    exact hj (Finset.mem_univ j)

/-- **The primitive-column lemma.** If every column of the integer matrix `RZ` admits an
integer combination summing to 1 (i.e. each column is primitive), and `T` is diagonal, then
`RZ * T` integral forces every diagonal entry of `T` to be an integer. -/
theorem integral_of_primitive_cols {n : ℕ} (RZ : Matrix (Fin n) (Fin n) ℤ)
    (T : Matrix (Fin n) (Fin n) ℚ) (hdiag : ∀ i j, i ≠ j → T i j = 0)
    (hprim : ∀ j, ∃ a : Fin n → ℤ, (∑ i, a i * RZ i j : ℤ) = 1)
    (hint : ∀ i j, ∃ z : ℤ, (z : ℚ) = (RZ.map (fun z => (z : ℚ)) * T) i j) :
    ∀ j, ∃ z : ℤ, (z : ℚ) = T j j := by
  classical
  intro j
  rcases hprim j with ⟨a, ha⟩
  have h_int_each : ∀ i, ∃ z : ℤ, (z : ℚ) = ((RZ i j : ℚ) * T j j) := by
    intro i
    rcases hint i j with ⟨z, hz⟩
    refine ⟨z, ?_⟩
    calc
      (z : ℚ) = (RZ.map (fun z => (z : ℚ)) * T) i j := hz
      _ = (RZ i j : ℚ) * T j j := mul_diagonal_apply (RZ.map (fun z => (z : ℚ))) T hdiag i j
  choose w hw using h_int_each
  refine ⟨∑ i, a i * w i, ?_⟩
  calc
    ((∑ i, a i * w i : ℤ) : ℚ)
        = ∑ i, ((a i : ℚ) * (w i : ℚ)) := by
          norm_num [Int.cast_sum, Int.cast_mul]
    _ = ∑ i, ((a i : ℚ) * ((RZ i j : ℚ) * T j j)) := by
          congr 1
          ext i
          rw [hw i]
    _ = (∑ i, (a i : ℚ) * (RZ i j : ℚ)) * T j j := by
          rw [Finset.sum_mul]
          congr 1
          ext i
          ring
    _ = ((∑ i, a i * RZ i j : ℤ) : ℚ) * T j j := by
          norm_num [Int.cast_sum, Int.cast_mul]
    _ = T j j := by
          rw [ha]
          norm_num

/-- **The transporter obstruction (integrality arm).** If `RZ` has primitive columns, `T` is
diagonal, and `T` has a non-integral diagonal entry, then `RZ * T` is not integral. -/
theorem not_integral_of_nonint_diag {n : ℕ} (RZ : Matrix (Fin n) (Fin n) ℤ)
    (T : Matrix (Fin n) (Fin n) ℚ) (hdiag : ∀ i j, i ≠ j → T i j = 0)
    (hprim : ∀ j, ∃ a : Fin n → ℤ, (∑ i, a i * RZ i j : ℤ) = 1)
    (h_nonint : ∃ j, ¬ ∃ z : ℤ, (z : ℚ) = T j j) :
    ¬ (∀ i j, ∃ z : ℤ, (z : ℚ) = (RZ.map (fun z => (z : ℚ)) * T) i j) := by
  intro hint
  rcases h_nonint with ⟨j, hj⟩
  have h_all_int : ∀ j, ∃ z : ℤ, (z : ℚ) = T j j :=
    integral_of_primitive_cols RZ T hdiag hprim hint
  exact hj (h_all_int j)

/-- A diagonal rational matrix whose determinant is `1/2` has a non-integral diagonal entry. -/
theorem det_half_has_nonint_diag {n : ℕ} [NeZero n] (T : Matrix (Fin n) (Fin n) ℚ)
    (hdiag : ∀ i j, i ≠ j → T i j = 0) (hdet : T.det = (1 / 2 : ℚ)) :
    ∃ j, ¬ ∃ z : ℤ, (z : ℚ) = T j j := by
  by_contra h
  push Not at h
  choose z hz using h
  have hT : T = Matrix.diagonal (fun i => T i i) := by
    ext i j
    by_cases hij : i = j
    · subst hij
      simp
    · simp [Matrix.diagonal_apply_ne, hij, hdiag i j hij]
  have hdet_prod : T.det = ∏ i, T i i := by
    rw [hT, Matrix.det_diagonal]
    simp
  have hdet_int : ∃ z : ℤ, (z : ℚ) = T.det := by
    refine ⟨∏ i, z i, ?_⟩
    rw [hdet_prod]
    norm_num [Int.cast_prod]
    congr 1
    ext i
    exact hz i
  rcases hdet_int with ⟨w, hw⟩
  have hcontr : (1 / 2 : ℚ) = (w : ℚ) := by
    rw [← hdet, hw]
  have hw2 : (1 : ℤ) = 2 * w := by
    have h1 : (1 : ℚ) = (2 : ℚ) * (w : ℚ) := by
      calc
        (1 : ℚ) = (2 : ℚ) * (1 / 2 : ℚ) := by norm_num
        _ = (2 : ℚ) * (w : ℚ) := by rw [hcontr]
    exact_mod_cast h1
  omega

end Transporter
