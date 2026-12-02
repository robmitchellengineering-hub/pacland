# YMMassGap
## Overview: The Yang–Mills mass gap — the Dobrushin-ceiling regime gap, kernel-checked

The `lgt` formalization (Douglas + Rajasekaran) proves the lattice YM mass gap at strong
coupling via the Dobrushin method, with rate `m = (−log α)/2`, where
`α = c · (1 − exp(−4nβ))` (c = maxNeighbors d, n = rank). The bound is valid only for
`α < 1`; the ceiling is where `α → 1`.

This file kernel-checks the **negative direction** of the regime gap: the mass-gap rate
`m(α) = (−log α)/2` tends to `0` as `α → 1`. So the strong-coupling bound gives *zero* rate
at the ceiling and cannot be spacing-uniform — the continuum limit (which needs a uniformly
positive mass) is a genuinely different regime. This turns the "regime gap" from a claim
into a theorem.

### `alphaAt`  [def]

**Statement.**

\texttt{alphaAt}

$$(c n \beta : \mathbb{R}) : \mathbb{R}$$

The Dobrushin parameter `α(β) = c·(1 − exp(−4nβ))` — the `lgt` `dobrushinAlpha` formula, abstracted over the constants c = maxNeighbors d and n = rank.

### `ceilingBeta`  [def]

**Statement.**

\texttt{ceilingBeta}

$$(c n : \mathbb{R}) : \mathbb{R}$$

The Dobrushin ceiling: the β where `α(β) = 1`.

### `massRate`  [def]

**Statement.**

\texttt{massRate}

$$(\alpha : \mathbb{R}) : \mathbb{R}$$

The mass-gap rate of the `lgt` bound, as a function of the Dobrushin parameter α.

### `massRate_tendsto_zero`  [theorem]

**Statement.**

\texttt{massRate\_tendsto\_zero}

$$: Tendsto massRate (nhds (1 : \mathbb{R})) (nhds 0)$$

**The regime gap (negative direction).** The mass-gap rate vanishes as α → 1: at the Dobrushin ceiling the strong-coupling bound gives rate 0, so it cannot be spacing-uniform.

### `alphaAt_ceiling_eq_one`  [theorem]

**Statement.**

\texttt{alphaAt\_ceiling\_eq\_one}

$${c n : \mathbb{R}} (hc : 1 < c) (hn : n \ne 0) : alphaAt c n (ceilingBeta c n) = 1$$

**The ceiling is exactly where α = 1.** At β = ceilingBeta c n the Dobrushin parameter reaches 1, so the mass rate `m = (−log α)/2` is exactly 0 there.

### `massRate_neg_of_one_lt`  [theorem]

**Statement.**

\texttt{massRate\_neg\_of\_one\_lt}

$${\alpha : \mathbb{R}} (h : 1 < \alpha ) : massRate \alpha < 0$$

**Past the ceiling (α > 1) the Dobrushin mass rate is negative** — the bound is vacuous there, so the strong-coupling proof cannot be "extended" across the ceiling. This is the falsifier that refutes "the Dobrushin bound extends past the ceiling".

### `confinementScale`  [def]

**Statement.**

\texttt{confinementScale}

$$(b_0 \mu g : \mathbb{R}) : \mathbb{R}$$

The confinement scale of pure Yang-Mills via dimensional transmutation: `Λ(g) = μ · exp(−1/(2b₀g²))`, where g is the free gauge coupling and b₀ the one-loop beta coefficient. This is the mass-gap *scale* — a free parameter, not a prediction.

### `confinementScale_mono_of_coupling`  [theorem]

**Statement.**

\texttt{confinementScale\_mono\_of\_coupling}

$${b_0 \mu g_1 g_2 : \mathbb{R}} (hb_0 : 0 < b_0 ) (h\mu : 0 < \mu ) (h_1 : 0 < g_1 ) (h_2 : 0 < g_2 ) (h : g_1 < g_2 ) : confinementScale b_0 \mu g_1 < confinementScale b_0 \mu g_2$$

**The mass gap is a value, not a relation (dimensional transmutation).** The confinement scale is strictly increasing in the free coupling g (for g > 0), so different couplings give different scales: no dimensionless constant fixes Λ, and the mass-gap scale is a free input — exactly the constraint-first "relations, never values" for the YM mass gap.

### `massRate_pos`  [theorem]

**Statement.**

\texttt{massRate\_pos}

$${\alpha : \mathbb{R}} (h\alpha 0 : 0 < \alpha ) (h\alpha 1 : \alpha < 1) : 0 < massRate \alpha$$

The Dobrushin mass-gap rate is positive below the ceiling (0 < α < 1): the strong-coupling bound gives a genuine (but non-uniform) positive mass. Combined with `massRate_tendsto_zero`, this is the precise M3 obstruction: the rate is positive yet vanishes at the ceiling.

### `influenceBound`  [def]

**Statement.**

\texttt{influenceBound}

$$(n \beta : \mathbb{R}) : \mathbb{R}$$

The Dobrushin influence bound from the Wilson weight's oscillation: `1 − exp(−2nβ)`. This is the exact `influenceBoundTensor` quantity (lgt) for the gauge theory — the oscillation `2nβ` feeds it, and it tends to 1 as β → ∞.

### `influenceBound_tendsto_one`  [theorem]

**Statement.**

\texttt{influenceBound\_tendsto\_one}

$$(n : \mathbb{R}) (hn : 0 < n) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ influenceBound n \beta ) atTop (nhds 1)$$

**The weak-coupling obstruction (kernel-checked):** the Dobrushin influence bound tends to 1 as β → ∞, so the contraction parameter `maxDeg · influenceBound` eventually exceeds 1 — the Dobrushin method *cannot* give a mass gap at weak coupling. This is precisely why the EKR tensor RG (the Balaban program) is required there.

### `influenceBound_mono`  [theorem]

**Statement.**

\texttt{influenceBound\_mono}

$${n \beta _1 \beta _2 : \mathbb{R}} (hn : 0 \le n) (h : \beta _1 \le \beta _2 ) : influenceBound n \beta _1 \le influenceBound n \beta _2$$

The influence bound is monotone in β: as the coupling grows (weak coupling), the influence bound grows toward 1, so the Dobrushin condition degrades monotonically.

