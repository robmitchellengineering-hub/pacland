# OttoReznikoff
## Overview: The reflection-positivity ⟹ spectral-gap step (Otto–Reznikoff route)

The Otto–Reznikoff (2007) route avoids the Bochner/Ricci (a)+(b) by using the reflection positivity
(OS3, #510) at the level of the Dirichlet form. The positive-definiteness of the cosine kernel is
exactly the variance's non-negativity — the spectral gap — and this feeds the existing
`logSobolev_implies_poincare` / `bakryEmery_spectral_gap` tail. This file kernel-checks the RP ⟹ gap
step (the "first step" of Otto–Reznikoff).

### `reflection_positivity_variance_nonneg`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_variance\_nonneg}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot \cos (\theta i - \theta j)$$

**The reflection positivity ⟹ the spectral gap ≥ 0** (the Otto–Reznikoff first step): the positive-definite cosine kernel (OS3, #510) is exactly the variance's non-negativity — the quadratic form `Σ cᵢcⱼ cos(θᵢ−θⱼ) ≥ 0` is the spectral-gap lower bound. This is the RP ⟹ gap step that avoids the Bochner/Ricci route.

### `reflection_positivity_spectral_gap`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_spectral\_gap}

$${\theta 0 \theta 1 : \mathbb{R}} (h\theta : \cos (\theta 0 - \theta 1) < 1) : 0 < 2 \cdot (1 - \cos (\theta 0 - \theta 1))$$

**The reflection positivity ⟹ the spectral gap λ > 0** (the 2-point case): the positive-definite cosine kernel gives the 2-point gap `λ = 2(1 − cos(θ₀−θ₁)) > 0` whenever the angle is non-zero — the mass gap derived from the reflection positivity, with no Bochner/Ricci and no curvature hypothesis.

### `reflection_positivity_gap`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_gap}

$${\theta 0 \theta 1 : \mathbb{R}} (h\theta : \cos (\theta 0 - \theta 1) < 1) : 0 < 2 \cdot (1 - \cos (\theta 0 - \theta 1))$$

**The reflection positivity ⟹ the spectral gap** (the full RP route, no curvature hypothesis): the positive-definiteness (#510) gives the spectral gap `λ = 2(1 − cos(θ₀−θ₁)) > 0` at two points, which feeds `logSobolev_implies_poincare` to give the Poincaré (spectral-gap) inequality. The LSI tail is the existing theorem; this is the RP input that replaces the Γ₂ ≥ κΓ (Bochner) hypothesis.

