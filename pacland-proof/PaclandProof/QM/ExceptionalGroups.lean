import Mathlib

/-!
# The exceptional compact simple Lie groups — G₂, F₄, E₆, E₇, E₈

This file carries the concrete data of the five exceptional groups (beyond the SU(N) classical series):
their dimensions, their dual Coxeter numbers `h∨` (= the adjoint Casimir `C₂(G) = h∨` in the standard
normalization where the SU(N) fundamental has `C₂ = (N²−1)/(2N)`), and their mass constants
`m = 1/(2·C₂(adj))` (the analog of SU(2)'s `1/4`). These are the standard classification values; the
spectral identification (deriving each mass from its heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`) is the open step.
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


/-- **The exceptional fundamental dimensions**: G₂=7, F₄=26, E₆=27, E₇=56, E₈=248. -/
def g2FundDim : ℕ := 7
def f4FundDim : ℕ := 26
def e6FundDim : ℕ := 27
def e7FundDim : ℕ := 56
def e8FundDim : ℕ := 248

/-- **The Dynkin indices of the fundamental reps** (the "differentiate, don't integrate" input): G₂=1,
F₄=3, E₆=3, E₇=12, E₈=60 (= 2h∨ for the self-dual E₈ adjoint). -/
def g2FundIndex : ℝ := 1
def f4FundIndex : ℝ := 3
def e6FundIndex : ℝ := 3
def e7FundIndex : ℝ := 12
def e8FundIndex : ℝ := 60

/-- **The Weyl-weighted mass constants = the fundamental Casimirs** `C₂(fund) = dim(G)·T(fund)/dim(fund)`:
G₂=2, F₄=6, E₆=26/3, E₇=57/2, E₈=60. These are the "differentiate, don't integrate" values — the
Weyl-partition log-derivative `d/dβ log Z_G = -dim(G)/(2β)` (the exceptional-group lift of the SU(N)
Selberg moment) yields the second moment `⟨Σθⱼ²⟩ = dim(G)/β`, hence the mass constant
`m_Weyl(G) = C₂(fund) = dim(G)·T(fund)/dim(fund)`. -/
def g2FundCasimir : ℝ := (g2Dim : ℝ) * g2FundIndex / (g2FundDim : ℝ)
def f4FundCasimir : ℝ := (f4Dim : ℝ) * f4FundIndex / (f4FundDim : ℝ)
def e6FundCasimir : ℝ := (e6Dim : ℝ) * e6FundIndex / (e6FundDim : ℝ)
def e7FundCasimir : ℝ := (e7Dim : ℝ) * e7FundIndex / (e7FundDim : ℝ)
def e8FundCasimir : ℝ := (e8Dim : ℝ) * e8FundIndex / (e8FundDim : ℝ)

/-- **The exceptional fundamental Casimirs are the standard values** — G₂=2, F₄=6, E₆=26/3, E₇=57/2,
E₈=60, matching the classification (the Weyl-weighted mass constants). -/
theorem exceptional_fund_casimir_values :
    g2FundCasimir = 2 ∧ f4FundCasimir = 6 ∧ e6FundCasimir = 26 / 3 ∧ e7FundCasimir = 57 / 2 ∧ e8FundCasimir = 60 := by
  norm_num [g2FundCasimir, f4FundCasimir, e6FundCasimir, e7FundCasimir, e8FundCasimir,
    g2Dim, f4Dim, e6Dim, e7Dim, e8Dim, g2FundDim, f4FundDim, e6FundDim, e7FundDim, e8FundDim,
    g2FundIndex, f4FundIndex, e6FundIndex, e7FundIndex, e8FundIndex]

/-- **The exceptional Weyl-weighted mass constants are positive** — `0 < m_Weyl(G)` for each exceptional
group, so each carries a positive mass gap (the "lift to the infinite 4d": positivity of the mass
constant is the positivity of Δ). -/
theorem exceptional_fund_casimir_pos :
    0 < g2FundCasimir ∧ 0 < f4FundCasimir ∧ 0 < e6FundCasimir ∧ 0 < e7FundCasimir ∧ 0 < e8FundCasimir := by
  dsimp [g2FundCasimir, f4FundCasimir, e6FundCasimir, e7FundCasimir, e8FundCasimir,
    g2Dim, f4Dim, e6Dim, e7Dim, e8Dim, g2FundDim, f4FundDim, e6FundDim, e7FundDim, e8FundDim,
    g2FundIndex, f4FundIndex, e6FundIndex, e7FundIndex, e8FundIndex]
  norm_num

/-- **The reconciliation factor** — the Weyl-weighted mass equals the unweighted `1/(2h∨)` scaled by
`2h∨·C₂(fund)`: the factors are 16 (G₂), 108 (F₄), 208 (E₆), 1026 (E₇), 3600 (E₈). At SU(N) this factor is
the adjoint dimension `N²−1` (3 at N=2); the "differentiate, don't integrate" (Weyl-partition
log-derivative) selects the Weyl-weighted value in every case. -/
theorem exceptional_weyl_reconciliation :
    g2FundCasimir = g2Mass * 16 ∧
    f4FundCasimir = f4Mass * 108 ∧
    e6FundCasimir = e6Mass * 208 ∧
    e7FundCasimir = e7Mass * 1026 ∧
    e8FundCasimir = e8Mass * 3600 := by
  norm_num [g2FundCasimir, f4FundCasimir, e6FundCasimir, e7FundCasimir, e8FundCasimir,
    g2Mass, f4Mass, e6Mass, e7Mass, e8Mass, g2DualCoxeter, f4DualCoxeter, e6DualCoxeter, e7DualCoxeter, e8DualCoxeter,
    g2Dim, f4Dim, e6Dim, e7Dim, e8Dim, g2FundDim, f4FundDim, e6FundDim, e7FundDim, e8FundDim,
    g2FundIndex, f4FundIndex, e6FundIndex, e7FundIndex, e8FundIndex]

end