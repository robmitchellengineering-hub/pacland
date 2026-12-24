import Mathlib

/-! # Hecke–Satake arithmetic coercivity — the Ramanujan gap avoids Sato–Tate

The exhausted scalar route read a *quantity* off the bare Frobenius spectrum; Sato–Tate says the
tempered phases accumulate at 0, so no such quantity is uniformly separated from 1. The Hecke–Satake
candidate supplies a **correspondence algebra** instead: for a `(q+1)`-regular Ramanujan graph the
normalised adjacency `M` has nontrivial upper spectral bound `2√q/(q+1)`, so `I−M` has gap
`(√q−1)²/(q+1) > 0` on the nontrivial sector. This gap comes from the correspondence geometry and
normalisation, and stays positive **even as the tempered Satake phases approach zero** — it does not
rely on arc separation. This file kernel-checks the two elementary reductions only; the Ramanujan
bound itself (Lubotzky–Phillips–Sarnak, `arXiv:math/0406217`) is a *cited* theorem, not proved here,
and the comparison to the actual centred Wilson sector is OPEN. -/

namespace PaclandProof

/-- The Ramanujan gap is positive for `q > 1`: `(√q − 1)²/(q + 1) > 0`. -/
theorem ramanujan_gap_pos {q : ℝ} (hq : 1 < q) : 0 < (Real.sqrt q - 1)^2 / (q + 1) := by
  have hs : 1 < Real.sqrt q := by
    rw [← Real.sqrt_one]
    exact Real.sqrt_lt_sqrt (by norm_num : 0 ≤ (1:ℝ)) hq
  have hnum : 0 < (Real.sqrt q - 1)^2 := sq_pos_of_pos (sub_pos.mpr hs)
  have hden : 0 < q + 1 := by nlinarith
  exact div_pos hnum hden

/-- The Ramanujan bound `|l| ≤ 2√q/(q+1)` on a nontrivial eigenvalue forces the gap
`1 − l ≥ (√q−1)²/(q+1)` — a lower bound independent of the specific phase `l`. This is the
arithmetic coercivity that survives the Sato–Tate accumulation of phases. -/
theorem gap_of_ramanujan_bound {q l : ℝ} (hq : 0 < q) (hl : |l| ≤ 2 * Real.sqrt q / (q + 1)) :
    (Real.sqrt q - 1)^2 / (q + 1) ≤ 1 - l := by
  have hl' : l ≤ 2 * Real.sqrt q / (q + 1) := le_trans (le_abs_self l) hl
  have hgap : (Real.sqrt q - 1)^2 / (q + 1) = 1 - 2 * Real.sqrt q / (q + 1) := by
    have hden : q + 1 ≠ 0 := by nlinarith
    field_simp [hden]
    nlinarith [Real.sq_sqrt hq.le]
  rw [hgap]
  linarith


/-- **R3 — the Ramanujan bound instantiates to a spectral gap for the Laplacian.** For a symmetric
matrix `M` (the normalised adjacency of a `(q+1)`-regular correspondence) whose nontrivial
eigenvalues obey the Ramanujan bound `|λ| ≤ 2√q/(q+1)`, the Laplacian `I − M` has spectral gap
`c_q = (√q−1)²/(q+1)` on the nontrivial sector: `c_q ≤ 1 − λ` for every nontrivial eigenvalue. This
is the arithmetic coercivity constant the transport bridge feeds as `hc`. -/
theorem ramanujan_spectral_gap {q : ℝ} {m : ℕ} [NeZero m] (M : Matrix (Fin m) (Fin m) ℝ)
    (hM : M.IsHermitian) (hq : 0 < q)
    (hbound : ∀ k : Fin m, k ≠ 0 → |hM.eigenvalues k| ≤ 2 * Real.sqrt q / (q + 1)) :
    ∀ k : Fin m, k ≠ 0 → (Real.sqrt q - 1)^2 / (q + 1) ≤ 1 - hM.eigenvalues k := by
  intro k hk
  exact gap_of_ramanujan_bound hq (hbound k hk)

/-- **R3 — the Ramanujan spectral gap is positive.** Under the same Ramanujan bound and `1 < q`, the
nontrivial eigenvalues of `I − M` are strictly positive: `0 < 1 − λ`. This is the concrete
`0 < c` the Poincaré/coercivity argument consumes — the arithmetic gap survives the Sato–Tate
phase accumulation. -/
theorem ramanujan_spectral_gap_pos {q : ℝ} {m : ℕ} [NeZero m] (M : Matrix (Fin m) (Fin m) ℝ)
    (hM : M.IsHermitian) (hq : 1 < q)
    (hbound : ∀ k : Fin m, k ≠ 0 → |hM.eigenvalues k| ≤ 2 * Real.sqrt q / (q + 1)) :
    ∀ k : Fin m, k ≠ 0 → 0 < 1 - hM.eigenvalues k := by
  intro k hk
  have hgap : (Real.sqrt q - 1)^2 / (q + 1) ≤ 1 - hM.eigenvalues k :=
    gap_of_ramanujan_bound (by nlinarith [hq] : 0 < q) (hbound k hk)
  have hpos : 0 < (Real.sqrt q - 1)^2 / (q + 1) := ramanujan_gap_pos hq
  nlinarith


/-- **R4 — the Ramanujan bound is a genuine expansion bound.** For `1 < q`, the nontrivial spectral
radius `ρ = 2√q/(q+1) < 1` — the correspondence is an expander (the normalized adjacency's
nontrivial spectrum is bounded strictly below `1`). This is the arithmetic form of the
Bourgain–Gamburd expansion: the gap `c_q = 1 − ρ` is the positive expansion constant. -/
theorem ramanujan_expansion {q : ℝ} (hq : 1 < q) : 2 * Real.sqrt q / (q + 1) < 1 := by
  have hs : 1 < Real.sqrt q := by
    rw [← Real.sqrt_one]
    exact Real.sqrt_lt_sqrt (by norm_num : 0 ≤ (1 : ℝ)) hq
  have hsq : 0 < (Real.sqrt q - 1) ^ 2 := sq_pos_of_pos (sub_pos.mpr hs)
  have hsq' : (Real.sqrt q - 1) ^ 2 = q + 1 - 2 * Real.sqrt q := by
    rw [sub_sq]
    have hsqrt : (Real.sqrt q) ^ 2 = q := Real.sq_sqrt (by nlinarith [hq] : 0 ≤ q)
    nlinarith
  have hlt : 2 * Real.sqrt q < q + 1 := by nlinarith [hsq, hsq']
  have hden : 0 < q + 1 := by nlinarith
  exact (div_lt_one hden).2 hlt

/-- **R4 — the Ramanujan correspondence is an expander with a positive spectral gap.** For `1 < q`,
a symmetric normalized adjacency whose nontrivial eigenvalues obey the Ramanujan bound is an
expander: `ρ = 2√q/(q+1) < 1` and every nontrivial Laplacian eigenvalue satisfies `0 < 1 − λ` with
the uniform gap `c_q = (√q−1)²/(q+1)`. -/
theorem ramanujan_expander {q : ℝ} {m : ℕ} [NeZero m] (M : Matrix (Fin m) (Fin m) ℝ)
    (hM : M.IsHermitian) (hq : 1 < q)
    (hbound : ∀ k : Fin m, k ≠ 0 → |hM.eigenvalues k| ≤ 2 * Real.sqrt q / (q + 1)) :
    (2 * Real.sqrt q / (q + 1) < 1) ∧
      (∀ k : Fin m, k ≠ 0 → 0 < 1 - hM.eigenvalues k) := by
  exact ⟨ramanujan_expansion hq, ramanujan_spectral_gap_pos M hM hq hbound⟩

end PaclandProof
