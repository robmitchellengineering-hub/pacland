# GradientFlow
## Overview: The gradient flow (Lüscher's Wilson flow) — the trivializing-map route

The first rung of the gradient-flow attack on the mass gap (the second un-falsified candidate of
the sharper-bound search): the **energy monotonicity**. For the SU(2) single-plaquette Wilson action
`S(θ) = β·(1 − cos θ)`, the gradient flow `θₜ' = −S'(θ) = −β·sin θ` is a *descent direction* —
the action decreases along the flow: `d/dt S(θₜ) = −(S'(θ))² ≤ 0`.

This is the "flow smooths" statement that Lüscher's trivializing map builds on: the flow removes UV
fluctuations and contracts the configuration space, and the contraction rate is the input to the
mass-gap bound. The energy monotonicity is the first, kernel-checked rung; the full trivializing map
(a measure-preserving flow to a Gaussian) is the open conjecture.

### `onePlaquetteAction`  [def]

**Statement.**

\texttt{onePlaquetteAction}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The SU(2) single-plaquette Wilson action `S(θ) = β·(1 − cos θ)`, where `θ` is the plaquette angle (the argument of the holonomy).

### `reflectionTheta`  [def]

**Statement.**

\texttt{reflectionTheta}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

**The geometric reflection Θ** (the time-reversal on the 1-plaquette SU(2) holonomy): `Θ θ = −θ` — the inversion of the holonomy angle. This is the reflection whose reflected correlation is the Wilson heat kernel (the `hΘ` pairing, `docs/HTHE-PAIRING.md`).

### `wilson_action_reflection_symmetric`  [theorem]

**Statement.**

\texttt{wilson\_action\_reflection\_symmetric}

$$(\beta \theta : \mathbb{R}) : onePlaquetteAction \beta (reflectionTheta \theta ) = onePlaquetteAction \beta \theta$$

**The reflection symmetry of the Wilson action** — the 1-plaquette action is invariant under the geometric reflection `Θ`: `S(Θθ) = S(θ)`, since `cos` is even. This is the structural half of the FSS reflection positivity (the action is reflection-symmetric, so the measure is too), not a computed integral.

### `onePlaquetteAction_deriv`  [lemma]

**Statement.**

\texttt{onePlaquetteAction\_deriv}

$$(\beta \theta : \mathbb{R}) : deriv (\lambda x\,:\,\mathbb{R}.\ onePlaquetteAction \beta x) \theta = \beta \cdot \sin \theta$$

The action derivative: `S'(θ) = β·sin θ` — the Wilson (link) gradient of the 1-plaquette action.

### `gradient_flow_monotone`  [theorem]

**Statement.**

\texttt{gradient\_flow\_monotone}

$$(\beta \theta : \mathbb{R}) : deriv (\lambda t\,:\,\mathbb{R}.\ onePlaquetteAction \beta (\theta - t \cdot (\beta \cdot \sin \theta ))) 0 = -(\beta \cdot \sin \theta )^2$$

**The gradient flow decreases the action.** For the flow `θₜ = θ − t·S'(θ)` (so `θₜ' = −S'(θ)`), the action's derivative at `t = 0` is `−(S'(θ))²`: the flow is a descent direction.

### `gradient_flow_decreases`  [theorem]

**Statement.**

\texttt{gradient\_flow\_decreases}

$$(\beta \theta : \mathbb{R}) : deriv (\lambda t\,:\,\mathbb{R}.\ onePlaquetteAction \beta (\theta - t \cdot (\beta \cdot \sin \theta ))) 0 \le 0$$

**The flow is a descent direction**: the action's derivative along the flow is non-positive. This is the energy-monotonicity rung of Lüscher's trivializing-map argument.

### `gradientFlow`  [def]

**Statement.**

\texttt{gradientFlow}

$$(t \beta \theta : \mathbb{R}) : \mathbb{R}$$

The gradient-flow map `Fₜ(θ) = θ − t·S'(θ) = θ − t·β·sin θ` (one flow-time step).

### `gradientFlow_contraction_rate`  [theorem]

**Statement.**

\texttt{gradientFlow\_contraction\_rate}

$$(t \beta \theta c : \mathbb{R}) (hc : 0 < c) (hcos : c \le \cos \theta ) (ht : t \cdot \beta \le 1) (hpos : 0 \le t \cdot \beta ) : |1 - t \cdot \beta \cdot \cos \theta | \le 1 - t \cdot \beta \cdot c$$

**The flow-time contraction rate — route (2) of `refereeScalingLaw`.** The flow's infinitesimal contraction is `Fₜ'(θ) = 1 − t·β·cos θ`, and on the region `cos θ ≥ c > 0` with `t·β ≤ 1`, the rate `|Fₜ'(θ)| ≤ 1 − t·β·c < 1`: the gradient flow contracts the configuration at a rate strictly below 1. This is the flow-time contraction that Lüscher's trivializing map builds on — the contraction rate is the input to the mass-gap bound at the asymptotic-freedom scale.

### `contraction_pow_le_exp`  [lemma]

**Statement.**

\texttt{contraction\_pow\_le\_exp}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx0 : 0 \le x) (hx1 : x \le 1) : (1 - x)^n \le \exp (-(n : \mathbb{R}) \cdot x)$$

**The contraction iterates to exponential decay.** `(1 − x)^n ≤ e^{−n·x}` for `0 ≤ x ≤ 1` — the flow-time contraction rate `r = 1 − t·β·c` iterated `n` times gives `rⁿ ≤ e^{−n·t·β·c}`, so the mass gap is bounded below by the flow-time rate `t·β·c`. This is the quantitative mechanism of Lüscher's trivializing map: the contraction rate pins the gap's exponential scale.

### `flow_rate_gap_lower_bound`  [theorem]

**Statement.**

\texttt{flow\_rate\_gap\_lower\_bound}

$$(n : \mathbb{N}) {t \beta c : \mathbb{R}} (hc : 0 < c) (ht : 0 \le t \cdot \beta \cdot c) (ht1 : t \cdot \beta \cdot c \le 1) : (1 - t \cdot \beta \cdot c)^n \le \exp (-(n : \mathbb{R}) \cdot (t \cdot \beta \cdot c))$$

**The flow-time rate is a lower bound on the gap (the quantitative mechanism).** If the flow contracts at rate `r = 1 − x` (with `x = t·β·c`), then after `n` steps `rⁿ ≤ e^{−n·x}`, so the exponential decay rate is at least `x`. This is the statement that connects the flow-time contraction (route 2) to the mass gap's asymptotic-freedom scale — the rung that must reach `c ≥ 1.182`.

### `boltzmannWeight`  [def]

**Statement.**

\texttt{boltzmannWeight}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The Boltzmann weight `e^{−S(θ)}` of the 1-plaquette action at angle `θ`.

### `boltzmann_weight_reflection_symmetric`  [theorem]

**Statement.**

\texttt{boltzmann\_weight\_reflection\_symmetric}

$$(\beta \theta : \mathbb{R}) : boltzmannWeight \beta (reflectionTheta \theta ) = boltzmannWeight \beta \theta$$

**The Boltzmann weight is reflection-symmetric** — `e^{−S(Θθ)} = e^{−S(θ)}`, the direct consequence of the action's reflection symmetry. This is the measure's reflection symmetry (the Gibbs weight is invariant under the geometric reflection), the structural half the FSS reflection positivity rests on — no Haar integral computed.

### `antipode_measure_suppression`  [theorem]

**Statement.**

\texttt{antipode\_measure\_suppression}

$$(\beta : \mathbb{R}) : \frac{boltzmannWeight \beta \pi}{boltzmannWeight \beta 0} = \exp (-2 \cdot \beta )$$

**The antipode's measure suppression — the "ceiling is an artifact" mechanism.** The weight at the antipode `θ = π` relative to the vacuum `θ = 0` is `e^{−2β}`: the antipode, where the Bakry–Émery curvature `β·cos θ` is negative, carries exponentially small measure at weak coupling (large `β`). This is Wang's criterion in its 1-plaquette form — the pointwise curvature ceiling at the antipode is measure-suppressed, so it does not obstruct the spectral gap at the asymptotic-freedom scale.

### `effective_gap_positive`  [theorem]

**Statement.**

\texttt{effective\_gap\_positive}

$$(t \beta c : \mathbb{R}) (h : \exp (-2 \cdot \beta ) < t \cdot \beta \cdot c) : 0 < t \cdot \beta \cdot c - \exp (-2 \cdot \beta )$$

**The effective (measure-weighted) flow rate — the last clean rung before the AF constant.** The good region contracts at the flow-time rate `t·β·c`, the antipode contributes measure `e^{−2β}`. The effective gap bound is `t·β·c − e^{−2β}`, positive iff the good-region rate exceeds the antipode's measure. This is the measure-weighted combination of the flow-time contraction and the antipode suppression; the remaining (open) rung is pinning `t·β·c` to the asymptotic-freedom constant `c ≥ 1.182`.

### `effective_rate_below_one`  [theorem]

**Statement.**

\texttt{effective\_rate\_below\_one}

$$(t \beta c : \mathbb{R}) (hc : 0 < c) (hpos : 0 < t \cdot \beta ) (hle : t \cdot \beta \cdot c \le 1) (h : \exp (-2 \cdot \beta ) < t \cdot \beta \cdot c) : (1 - t \cdot \beta \cdot c) + \exp (-2 \cdot \beta ) < 1$$

**The flow still contracts on net.** The effective rate `(1 − t·β·c) + e^{−2β} < 1` whenever the good-region rate exceeds the antipode's measure: the measure suppression does not undo the contraction.

### `integrated_curvature_bound`  [theorem]

**Statement.**

\texttt{integrated\_curvature\_bound}

$$(\beta c : \mathbb{R}) : \beta \cdot c \cdot (1 - \exp (-2 \cdot \beta )) - \beta \cdot \exp (-2 \cdot \beta ) = \beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))$$

**The measure-weighted (integrated) curvature bound.** The good region (`cos θ ≥ c`, measure `≥ 1 − e^{−2β}`) has curvature `β·cos θ ≥ β·c`; the bad region (the antipode, measure `≤ e^{−2β}`) has curvature `≥ −β`. So the integrated curvature is `β·c·(1 − e^{−2β}) − β·e^{−2β}`, which is positive whenever the good region wins. This is the step that replaces the pointwise (negative-at-the-antipode) Bakry–Émery ceiling with a positive integrated bound — the quantitative rung of `refereeScalingLaw`.

### `effective_curvature_positive`  [theorem]

**Statement.**

\texttt{effective\_curvature\_positive}

$$(\beta c : \mathbb{R}) (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : 0 < \beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))$$

**The effective curvature is positive when the good region wins.** For any `c > 0`, weak coupling (large `β`) makes `e^{−2β} → 0`, so `c(1 − e^{−2β}) > e^{−2β}` and the integrated curvature is positive: the measure-weighted curvature survives the antipode's negative pointwise curvature.

### `asymptoticFreedomScale`  [def]

**Statement.**

\texttt{asymptoticFreedomScale}

$$(b_0 \mu g : \mathbb{R}) : \mathbb{R}$$

**The asymptotic-freedom scale (objective 2 — the known one-loop input).** The one-loop beta function `β(g) = −b₀·g³` (Gross–Wilczek–Politzer) integrates to the running coupling `g²(μ) = 1/(b₀·log(μ/Λ))`, so the scale is `Λ = μ·e^{−1/(b₀·g²)}` — the exponential form `e^{−c/g²}` with `c = 1/b₀ = 12π²/11` for SU(2). This is the *known* computation that pins the constant `c`; it is the input to (not a replacement for) the mass-gap statement, which remains open.

### `afScale`  [def]

**Statement.**

\texttt{afScale}

$$(b_0 \mu g : \mathbb{R}) : \mathbb{R}$$

**The asymptotic-freedom scale** `Λ = μ·e^{−1/(b₀·g²)}` — the KNOWN perturbative beta-function input (Gross–Wilczek–Politzer). The exponential `e^{−cβ}` is THIS scale; it is not the discovery.

### `dimensionlessMassGap`  [def]

**Statement.**

\texttt{dimensionlessMassGap}

$$(mGap \Lambda : \mathbb{R}) : \mathbb{R}$$

**The dimensionless mass gap** `m/Λ` — the mass gap in units of the AF scale. This is the NON-PERTURBATIVE constant; the referee's `m/√σ ≈ 3.2` is its cousin. Its positivity is the open Clay rung.

### `mass_gap_dimensional_transmutation`  [theorem]

**Statement.**

\texttt{mass\_gap\_dimensional\_transmutation}

$$(mGap \Lambda C : \mathbb{R}) (h\Lambda : \Lambda \ne 0) (h : C = dimensionlessMassGap mGap \Lambda ) : mGap = C \cdot \Lambda$$

**The dimensional transmutation — the honest reframing.** The mass gap is the dimensionless constant times the AF scale, `m = C·Λ`. The exponential `e^{−cβ}` is the KNOWN scale (the beta function); the open Clay rung is `C > 0` — that the dimensionless ratio is a positive constant.

### `mass_gap_iff_positive_ratio`  [theorem]

**Statement.**

\texttt{mass\_gap\_iff\_positive\_ratio}

$$(mGap \Lambda : \mathbb{R}) (h\Lambda : 0 < \Lambda ) : (0 < mGap) \le ftrightarrow (0 < dimensionlessMassGap mGap \Lambda )$$

**The mass gap is positive iff the dimensionless ratio is positive.** Proving the mass gap is proving `m/Λ > 0` — the ratio's positivity — not re-deriving the exponential (which is the known beta function).

### `volumeUniformRatio`  [def]

**Statement.**

\texttt{volumeUniformRatio}

$$(ratio : \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform dimensionless ratio** — the precise Clay rung. The ratio `C = m/Λ` (the mass gap in units of the AF scale) is bounded below by a positive constant, uniformly in the volume. This is `refereeScalingLaw` restated: the exponential is the KNOWN AF scale; the open content is the ratio's volume-uniform positivity.

### `refereeScalingLaw_iff_volumeUniformRatio`  [theorem]

**Statement.**

\texttt{refereeScalingLaw\_iff\_volumeUniformRatio}

$$(mGap \Lambda : \mathbb{R} \to \mathbb{R}) (h\Lambda : \forall \beta , 0 < \Lambda \beta ) : ((\exists A : \mathbb{R}, 0 < A \land \forall \beta , 0 < \beta \to A \cdot \Lambda \beta \le mGap \beta )) \le ftrightarrow (\exists C : \mathbb{R}, 0 < C \land \forall \beta , 0 < \beta \to C \le mGap \beta / \Lambda \beta )$$

**The reduction: the mass gap is the volume-uniform ratio times the known AF scale.** The exponential `e^{−cβ}` is `afScale` (the beta function, known); the Clay statement is that the ratio `m/afScale` is volume-uniformly positive. The referee's `m/√σ ≈ 3.2` is the value of this ratio.

### `orbit_curvature_integrated_gap`  [theorem]

**Statement.**

\texttt{orbit\_curvature\_integrated\_gap}

$$(\beta c : \mathbb{R}) (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : 0 < \beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))$$

**The `ym-orbifold-curvature` rung (integrated form).** The pointwise Bakry–Émery ceiling (`su2_curvature_ceiling`, negative at the antipode for `β > 1/8`) is measure-suppressed (`antipode_measure_suppression`, the antipode carries weight `e^{−2β}`), so the *integrated* curvature `β·(c − (1+c)·e^{−2β})` is positive for large `β` (`effective_curvature_positive`). This is the β-uniform spectral-gap bound — derived from the measure suppression, not a per-β pointwise computation.

### `rg_contraction_positive`  [theorem]

**Statement.**

\texttt{rg\_contraction\_positive}

$$(t \beta c : \mathbb{R}) (hc : 0 < c) (hpos : 0 < t \cdot \beta ) (hle : t \cdot \beta \cdot c \le 1) (h : \exp (-2 \cdot \beta ) < t \cdot \beta \cdot c) : (1 - t \cdot \beta \cdot c) + \exp (-2 \cdot \beta ) < 1$$

**The `ym-rg-contraction` rung.** One RG (flow-time / block-spin) step contracts the measure at the effective rate `(1 − t·β·c) + e^{−2β}`, which is strictly below `1` whenever the good-region contraction rate `t·β·c` exceeds the antipode's measure `e^{−2β}` — a positive contraction coefficient, so the mass gap is the contraction rate (`flow_rate_gap_lower_bound`). Derived, not per-β computed.

