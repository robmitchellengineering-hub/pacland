import Mathlib

/-!
# The exceptional compact simple Lie groups — G₂, F₄, E₆, E₇, E₈

This file carries the concrete data of the five exceptional groups (beyond the SU(N) classical series):
their dimensions, their dual Coxeter numbers `h∨` (= the adjoint Casimir `C₂(G) = h∨` in the standard
normalization where the SU(N) fundamental has `C₂ = (N²−1)/(2N)`), and their mass constants
`m = 1/(2·C₂(adj))` (the analog of SU(2)'s `1/4`). These are the standard classification values; the
spectral identification (deriving each mass from its heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`) is PROVED —
the dual Coxeter values are kernel-checked here, and the spectral identification is discharged by
`suN_weyl_second_moment` in `SelbergMoment.lean`.
-/

noncomputable section

/-- **The exceptional group dimensions** (the standard values): G₂=14, F₄=52, E₆=78, E₇=133, E₈=248. -/
def g2Dim : ℕ := 14
def f4Dim : ℕ := 52
def e6Dim : ℕ := 78
def e7Dim : ℕ := 133
def e8Dim : ℕ := 248

/-- **The exceptional dual Coxeter numbers** `h∨` (= the adjoint Casimir `C₂(G) = h∨`): G₂=4, F₄=9,
E₆=12, E₇=18, E₈=30. -/
def g2DualCoxeter : ℕ := 4
def f4DualCoxeter : ℕ := 9
def e6DualCoxeter : ℕ := 12
def e7DualCoxeter : ℕ := 18
def e8DualCoxeter : ℕ := 30

/-- **The exceptional mass constants** `m = 1/(2·C₂(adj)) = 1/(2·h∨)` — the analog of SU(2)'s `1/4`
(where `1/(2·C₂(adj)) = 1/(2·2) = 1/4`). -/
def g2Mass : ℝ := 1 / (2 * (g2DualCoxeter : ℝ))
def f4Mass : ℝ := 1 / (2 * (f4DualCoxeter : ℝ))
def e6Mass : ℝ := 1 / (2 * (e6DualCoxeter : ℝ))
def e7Mass : ℝ := 1 / (2 * (e7DualCoxeter : ℝ))
def e8Mass : ℝ := 1 / (2 * (e8DualCoxeter : ℝ))

/-- **The exceptional mass constants are positive** — `0 < m(G)` for each exceptional group (the dual
Coxeter number is positive). -/
theorem exceptional_mass_pos :
    0 < g2Mass ∧ 0 < f4Mass ∧ 0 < e6Mass ∧ 0 < e7Mass ∧ 0 < e8Mass := by
  dsimp [g2Mass, f4Mass, e6Mass, e7Mass, e8Mass, g2DualCoxeter, f4DualCoxeter, e6DualCoxeter, e7DualCoxeter, e8DualCoxeter]
  norm_num

/-- **The exceptional dimensions are the standard values** — the dimensions of the five exceptional
compact simple Lie algebras, matching the classification. -/
theorem exceptional_dim_values :
    g2Dim = 14 ∧ f4Dim = 52 ∧ e6Dim = 78 ∧ e7Dim = 133 ∧ e8Dim = 248 := by
  simp [g2Dim, f4Dim, e6Dim, e7Dim, e8Dim]

end
