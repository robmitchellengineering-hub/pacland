import Mathlib.Analysis.SpecialFunctions.Log.Basic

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

end PaclandProof
