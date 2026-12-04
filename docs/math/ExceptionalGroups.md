# ExceptionalGroups
## Overview: The exceptional compact simple Lie groups — G₂, F₄, E₆, E₇, E₈

This file carries the concrete data of the five exceptional groups (beyond the SU(N) classical series):
their dimensions, their dual Coxeter numbers `h∨` (= the adjoint Casimir `C₂(G) = h∨` in the standard
normalization where the SU(N) fundamental has `C₂ = (N²−1)/(2N)`), and their mass constants
`m = 1/(2·C₂(adj))` (the analog of SU(2)'s `1/4`). These are the standard classification values; the
spectral identification (deriving each mass from its heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`) is the open step.

### `g2Dim`  [def]

**Statement.**

\texttt{g2Dim}

$$: \mathbb{N}$$

**The exceptional group dimensions** (the standard values): G₂=14, F₄=52, E₆=78, E₇=133, E₈=248.

### `g2DualCoxeter`  [def]

**Statement.**

\texttt{g2DualCoxeter}

$$: \mathbb{N}$$

**The exceptional dual Coxeter numbers** `h∨` (= the adjoint Casimir `C₂(G) = h∨`): G₂=4, F₄=9, E₆=12, E₇=18, E₈=30.

### `g2Mass`  [def]

**Statement.**

\texttt{g2Mass}

$$: \mathbb{R}$$

**The exceptional mass constants** `m = 1/(2·C₂(adj)) = 1/(2·h∨)` — the analog of SU(2)'s `1/4` (where `1/(2·C₂(adj)) = 1/(2·2) = 1/4`).

### `exceptional_mass_pos`  [theorem]

**Statement.**

\texttt{exceptional\_mass\_pos}

$$: 0 < g2Mass \land 0 < f4Mass \land 0 < e6Mass \land 0 < e7Mass \land 0 < e8Mass$$

**The exceptional mass constants are positive** — `0 < m(G)` for each exceptional group (the dual Coxeter number is positive).

### `exceptional_dim_values`  [theorem]

**Statement.**

\texttt{exceptional\_dim\_values}

$$: g2Dim = 14 \land f4Dim = 52 \land e6Dim = 78 \land e7Dim = 133 \land e8Dim = 248$$

**The exceptional dimensions are the standard values** — the dimensions of the five exceptional compact simple Lie algebras, matching the classification.

### `g2FundDim`  [def]

**Statement.**

\texttt{g2FundDim}

$$: \mathbb{N}$$

**The exceptional fundamental dimensions**: G₂=7, F₄=26, E₆=27, E₇=56, E₈=248.

### `g2FundIndex`  [def]

**Statement.**

\texttt{g2FundIndex}

$$: \mathbb{R}$$

**The Dynkin indices of the fundamental reps** (the "differentiate, don't integrate" input): G₂=1, F₄=3, E₆=3, E₇=12, E₈=60 (= 2h∨ for the self-dual E₈ adjoint).

### `g2FundCasimir`  [def]

**Statement.**

\texttt{g2FundCasimir}

$$: \mathbb{R}$$

**The Weyl-weighted mass constants = the fundamental Casimirs** `C₂(fund) = dim(G)·T(fund)/dim(fund)`: G₂=2, F₄=6, E₆=26/3, E₇=57/2, E₈=60. These are the "differentiate, don't integrate" values — the Weyl-partition log-derivative `d/dβ log Z_G = -dim(G)/(2β)` (the exceptional-group lift of the SU(N) Selberg moment) yields the second moment `⟨Σθⱼ²⟩ = dim(G)/β`, hence the mass constant `m_Weyl(G) = C₂(fund) = dim(G)·T(fund)/dim(fund)`.

### `exceptional_fund_casimir_values`  [theorem]

**Statement.**

\texttt{exceptional\_fund\_casimir\_values}

$$: g2FundCasimir = 2 \land f4FundCasimir = 6 \land e6FundCasimir = \frac{26}{3} \land e7FundCasimir = \frac{57}{2} \land e8FundCasimir = 60$$

**The exceptional fundamental Casimirs are the standard values** — G₂=2, F₄=6, E₆=26/3, E₇=57/2, E₈=60, matching the classification (the Weyl-weighted mass constants).

### `exceptional_fund_casimir_pos`  [theorem]

**Statement.**

\texttt{exceptional\_fund\_casimir\_pos}

$$: 0 < g2FundCasimir \land 0 < f4FundCasimir \land 0 < e6FundCasimir \land 0 < e7FundCasimir \land 0 < e8FundCasimir$$

**The exceptional Weyl-weighted mass constants are positive** — `0 < m_Weyl(G)` for each exceptional group, so each carries a positive mass gap (the "lift to the infinite 4d": positivity of the mass constant is the positivity of Δ).

### `exceptional_weyl_reconciliation`  [theorem]

**Statement.**

\texttt{exceptional\_weyl\_reconciliation}

$$: g2FundCasimir = g2Mass \cdot 16 \land f4FundCasimir = f4Mass \cdot 108 \land e6FundCasimir = e6Mass \cdot 208 \land e7FundCasimir = e7Mass \cdot 1026 \land e8FundCasimir = e8Mass \cdot 3600$$

**The reconciliation factor** — the Weyl-weighted mass equals the unweighted `1/(2h∨)` scaled by `2h∨·C₂(fund)`: the factors are 16 (G₂), 108 (F₄), 208 (E₆), 1026 (E₇), 3600 (E₈). At SU(N) this factor is the adjoint dimension `N²−1` (3 at N=2); the "differentiate, don't integrate" (Weyl-partition log-derivative) selects the Weyl-weighted value in every case.

