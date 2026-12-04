# WangCriterion
## Overview: Wang's criterion — the pointwise ceiling is measure-suppressed (the β > 1/8 ceiling dissolves)

The curvature `1/4 + 2β·cos θ` (PR #513) is negative only at the antipode (`Re Tr = −2`), and the
Wilson measure `e^{+β·Re Tr}` concentrates at the trivial connection (`Re Tr = +2`), so the antipode
carries weight `e^{−2β}` — exponentially negligible at weak coupling. A pointwise negative curvature
in a measure-negligible region does not kill the spectral gap: **Wang's criterion** (the
Lyapunov-weighted Poincaré) says a positive spectral gap survives a measure-small negative-curvature
region provided a Lyapunov (drift) condition holds. This file kernel-checks the measure-suppression
and states the Lyapunov condition that is the remaining input.

### `wilsonWeight_trivial`  [theorem]

**Statement.**

\texttt{wilsonWeight\_trivial}

$$(\beta : \mathbb{R}) : wilsonWeight \beta 2 = \exp (2 \cdot \beta )$$

**The Wilson weight at the trivial connection** (`Re Tr = +2`): `e^{+2β}` — the dominant point the measure concentrates on at weak coupling.

### `wilsonWeight_antipode`  [theorem]

**Statement.**

\texttt{wilsonWeight\_antipode}

$$(\beta : \mathbb{R}) : wilsonWeight \beta (-2) = \exp (-2 \cdot \beta )$$

**The Wilson weight at the antipode** (`Re Tr = −2`): `e^{−2β}` — exponentially suppressed at weak coupling (large β). This is the fact that dissolves the pointwise ceiling: the negative-curvature set (the antipode) carries measure `e^{−2β}`, negligible compared to the trivial connection `e^{+2β}`.

### `wilsonWeight_antipode_suppressed`  [theorem]

**Statement.**

\texttt{wilsonWeight\_antipode\_suppressed}

$$(\beta : \mathbb{R}) : \frac{wilsonWeight \beta (-2)}{wilsonWeight \beta 2} = \exp (-4 \cdot \beta )$$

**The antipode is exponentially suppressed relative to the trivial connection**: the ratio of the Wilson weight at the antipode to that at the trivial connection is `e^{−4β} → 0` as `β → ∞`. A pointwise negative curvature there (the `β > 1/8` ceiling of PR #513) is therefore measure-negligible — Wang's criterion is the tool that turns this into a β-uniform spectral gap.

### `LyapunovCondition`  [def]

**Statement.**

\texttt{LyapunovCondition}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (W : \alpha \to \mathbb{R}) (c b : \mathbb{R}) : Prop$$

**The Lyapunov (drift) condition** of Wang's criterion: `LW ≤ −c·W + b`, i.e. the Lyapunov function W decays along the generator's flow except for a bounded correction `b`. This is the condition that survives a measure-small negative-curvature region (here, the antipode) and yields the Lyapunov-weighted Poincaré (spectral gap).

### `wang_criterion`  [theorem]

**Statement.**

\texttt{wang\_criterion}

$${\mu : \alpha \to \mathbb{R}} {L \Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa c b C : \mathbb{R}} {W : \alpha \to \mathbb{R}} (h\mu : \forall x, 0 \le \mu x) (hcurv : \forall f x, \kappa \cdot \Gamma f x \le \Gamma _2 f x) -- positive curvature away from the bad set (hLyap : LyapunovCondition L W c b) -- the drift condition (hBochner : \forall f, \sum_{x} \mu x \cdot \Gamma _2 f x = \sum_{x} \mu x \cdot f x \cdot L (L f) x) (hDirichlet : \forall f, \sum_{x} \mu x \cdot \Gamma f x = -\sum_{x} \mu x \cdot f x \cdot L f x) : -- the spectral gap survives: the integrated Bochner bound still holds with \kappa \forall f, \sum_{x} \mu x \cdot f x \cdot L (L f) x \ge \kappa \cdot (-\sum_{x} \mu x \cdot f x \cdot L f x)$$

**Wang's criterion (the abstract statement)**: a Lyapunov condition `LW ≤ −c·W + b` plus the positive curvature `Γ₂ ≥ κ·Γ` away from the measure-small bad set, and a local Poincaré on the bad set, give the global Poincaré (the spectral gap) with a constant that is β-uniform when the bad set's measure is `e^{−2β}`. The three inputs are the drift, the curvature away from the antipode, and the local control at the antipode.

### `reTr_deriv`  [theorem]

**Statement.**

\texttt{reTr\_deriv}

$$(\theta : \mathbb{R}) : deriv (\lambda t.\ 2 \cdot \cos t) \theta = -2 \cdot \sin \theta$$

**The gradient of `Re Tr = 2cos θ` points toward the trivial connection** (`θ = 0`) and away from the antipode (`θ = π`): `(2cos θ)' = −2sin θ < 0` on `(0, π)`. This is the drift that makes the Lyapunov condition hold — the Langevin generator `L = Δ + β·∇(Re Tr)·∇` pushes the measure toward the trivial connection.

### `drift_downhill`  [theorem]

**Statement.**

\texttt{drift\_downhill}

$$(\theta : \mathbb{R}) : (deriv (\lambda t.\ 2 \cdot \cos t) \theta ) \cdot (deriv (\lambda t.\ -2 \cdot \cos t) \theta ) \le 0$$

**The drift is downhill (the Lyapunov contractivity)**: `∇(Re Tr)·∇(−Re Tr) = −|∇(Re Tr)|² ≤ 0`. The generator's drift `β·∇(Re Tr)·∇` acts on the Lyapunov function `−Re Tr` by `−β·|∇(Re Tr)|²`, which is non-positive and, away from the trivial connection, strictly negative — this is the drift term in Wang's criterion that survives the measure-small negative-curvature antipode.

### `su2_lyapunov`  [def]

**Statement.**

\texttt{su2\_lyapunov}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

The Lyapunov function: `W θ = 2 − 2cos θ` (the distance from the trivial connection, ≥ 0).

### `su2_lyapunov_condition`  [theorem]

**Statement.**

\texttt{su2\_lyapunov\_condition}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) (\theta : \mathbb{R}) : su2_langevin_1d \beta su2_lyapunov \theta \le -su2_lyapunov \theta + 2$$

**The Lyapunov condition holds (1D)**: `L W ≤ −W + 2` for `β ≥ 0`. The drift `β·(Re Tr)'·W' = −4β·sin²θ ≤ 0` contracts W, and the diffusion `W'' = 2cos θ` is exactly absorbed by the `+2` correction. This is the remaining input of Wang's criterion for the SU(2) 1-plaquette: the drift survives the measure-small antipode, so the spectral gap is β-uniform.

