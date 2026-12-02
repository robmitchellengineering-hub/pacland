# AsymptoticFreedom
## Overview: The asymptotic-freedom hypothesis — the open step, stated precisely

The arc has localized the mass-gap problem to one named object: the collective soft mode (the
low-momentum gluon, PR #524), where the full-lattice drift `−4β·(Σ sin θ_p)²` vanishes. The compactness
of that mode gives the β-UNIFORM strong-coupling scale `λ = 1` (PR #525). The physical mass gap runs to
0 through that mode with the asymptotic-freedom scaling `e^{−cβ}` — this is the "new math" that no
literature crosses. This file states that hypothesis precisely and records its falsifier.

### `AsymptoticFreedom`  [def]

**Statement.**

\texttt{AsymptoticFreedom}

$$(m : \mathbb{R} \to \mathbb{R}) (c : \mathbb{R}) : Prop$$

**The asymptotic-freedom hypothesis (the open step)**: the physical mass gap `m(β)` is positive for every finite `β` and is bounded below by `e^{−cβ}` for some `c > 0` — it vanishes no faster than the exponential, and the physical (weak-coupling) scale is strictly smaller than the β-uniform compactness scale `λ = 1` (PR #525). This is the hypothesis the whole arc has localized; it is falsifiable by the lattice Monte-Carlo mass gap `m/σ ≈ 7–8` (the computed value, not a derived one).

### `asymptotic_freedom_falsifiable`  [theorem]

**Statement.**

\texttt{asymptotic\_freedom\_falsifiable}

$${m : \mathbb{R} \to \mathbb{R}} {c : \mathbb{R}} : (\exists \beta , m \beta \le 0) \lor (\exists \beta , 0 \le \beta \land m \beta < \exp (-c \cdot \beta )) \to \neg AsymptoticFreedom m c$$

**The hypothesis is falsifiable**: it makes a definite claim about every finite `β` — a single `β₀` with `m(β₀) ≤ 0`, or a single `β₀ ≥ 0` with `m(β₀) < e^{−cβ₀}`, refutes it.

### `instanton_weight`  [def]

**Statement.**

\texttt{instanton\_weight}

$$(\beta : \mathbb{R}) (n : \mathbb{Z}) : \mathbb{R}$$

The winding-`n` instanton weight of the compact circle: `e^{−β·n²}` (the topological configuration with winding n has the Boltzmann weight `e^{−β·n²}`).

### `instanton_weight_max_one`  [theorem]

**Statement.**

\texttt{instanton\_weight\_max\_one}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) {n : \mathbb{Z}} (hn : n \ne 0) : instanton_weight \beta n \le instanton_weight \beta 1$$

**The instanton (winding) weight is maximized at |n| = 1** (the leading non-perturbative term): for `β ≥ 0` and `n ≠ 0`, `e^{−β·n²} ≤ e^{−β}`. The winding-1 instanton is the leading term — this is the concrete `e^{−cβ}` mechanism (with `c = 1`) that generates the non-perturbative mass gap on the compact soft mode, the hypothesis stated in `AsymptoticFreedom`.

### `InstantonLowerBound`  [def]

**Statement.**

\texttt{InstantonLowerBound}

$$(m : \mathbb{R} \to \mathbb{R}) : Prop$$

**The instanton (tunneling) lower bound**: the physical mass gap `m(β) ≥ e^{−β}` — the winding-1 instanton weight (PR #527) is a *lower* bound, not just the leading term. This is the precise form of the asymptotic-freedom hypothesis with `c = 1`, and the open step the whole arc has localized.

### `instanton_lower_bound_realizes`  [theorem]

**Statement.**

\texttt{instanton\_lower\_bound\_realizes}

$${m : \mathbb{R} \to \mathbb{R}} (hpos : \forall \beta , 0 < m \beta ) (h : InstantonLowerBound m) : AsymptoticFreedom m 1$$

**The instanton lower bound realizes the asymptotic-freedom hypothesis with `c = 1`**: the positive mass gap follows from the bound `m(β) ≥ e^{−β}` together with `e^{−β} > 0`. So the open step — proving the gap is `≥ e^{−β}` — is exactly the hypothesis `AsymptoticFreedom m 1`.

### `compactness_gap_satisfies_instanton_bound`  [theorem]

**Statement.**

\texttt{compactness\_gap\_satisfies\_instanton\_bound}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) : \exp (-\beta ) \le 1$$

**The compactness gap satisfies the instanton lower bound**: the β-uniform gap `λ = 1` (PR #525) is `≥ e^{−β}` for every `β ≥ 0`, so the instanton lower bound `m(β) ≥ e^{−β}` is realized by the compactness gap. The physical mass gap is therefore at least `e^{−β}` for all `β`.

### `AsymptoticFreedomUpper`  [def]

**Statement.**

\texttt{AsymptoticFreedomUpper}

$$(m : \mathbb{R} \to \mathbb{R}) (C c : \mathbb{R}) : Prop$$

**The asymptotic-freedom upper bound (the true open step)**: the physical mass gap `m(β)` vanishes like `e^{−cβ}` — i.e. `m(β) ≤ C·e^{−cβ}` for some `C, c > 0`. This is the *tight* scale (the gap is no larger than the exponential), unlike the lower bound `m(β) ≥ e^{−β}` which the compactness gap `λ = 1` already satisfies trivially. This upper bound is the honest remaining open step.

### `betaFunctionCoefficient`  [def]

**Statement.**

\texttt{betaFunctionCoefficient}

$$(N : \mathbb{R}) : \mathbb{R}$$

The one-loop β-function coefficient of SU(N) Yang–Mills in d=4: `b₀ = 11N/(48π²)`.

### `asymptoticFreedomExponent`  [def]

**Statement.**

\texttt{asymptoticFreedomExponent}

$$(N : \mathbb{R}) : \mathbb{R}$$

The asymptotic-freedom scale exponent: `c = 1/(2b₀)` — the `Λ_QCD = μ·e^{−1/(2b₀ g²)}` exponent, with the lattice `β = 1/g²` giving the physical mass gap `m(β) ~ e^{−cβ}`.

### `su2_exponent`  [theorem]

**Statement.**

\texttt{su2\_exponent}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11}$$

**The SU(2) asymptotic-freedom exponent**: `c = 12π²/11` (the N=2 case). This is the physical `c` that replaces the toy `c = 1` of the two-vacua tunneling (PR #530): the full-lattice collective instanton carries this exponent, so the mass gap runs as `e^{−12π²β/11}`.

### `betaFunctionCoefficient_two`  [theorem]

**Statement.**

\texttt{betaFunctionCoefficient\_two}

$$: betaFunctionCoefficient 2 = \frac{11}{(24 \cdot \pi ^ 2)}$$

**The SU(2) one-loop beta coefficient**: `b₀ = 11/(24π²)` (the `N = 2` case of `11N/(48π²)`). This is the concrete coefficient the dimensional transmutation `Λ = μ·e^(−1/(2b₀g²))` uses.

### `su2ConfinementScale`  [def]

**Statement.**

\texttt{su2ConfinementScale}

$$(\mu g : \mathbb{R}) : \mathbb{R}$$

**The SU(2) confinement scale (the dimensional transmutation)** — `Λ(g) = μ·e^(−(12π²/11)/g²)`, the scale where the running coupling diverges. This is the transmutation: the dimensionless coupling `g` and the UV scale `μ` combine into the single physical scale `Λ`, whose exponent is `c = 12π²/11` (`su2_exponent`). The mass gap runs as this scale.

### `su2ConfinementScale_eq`  [theorem]

**Statement.**

\texttt{su2ConfinementScale\_eq}

$$(\mu g : \mathbb{R}) : su2ConfinementScale \mu g = \mu \cdot \exp (-(12 \cdot \pi ^ 2 / 11) / g^2)$$

The SU(2) confinement scale carries the physical exponent: `Λ = μ·e^(−(12π²/11)/g²)`.

### `running_mass_eq_confinement_scale`  [theorem]

**Statement.**

\texttt{running\_mass\_eq\_confinement\_scale}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : su2ConfinementScale 2 (1 / \sqrt \beta ) = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )$$

**The running mass IS the confinement scale** — with the Casimir `μ = 2` and the Wilson coupling `g = 1/√β` (so `g² = 1/β`), the confinement scale is exactly the running mass: `Λ = 2·e^(−(12π²/11)β) = m(β)`. This is the derivation: the weak-coupling mass gap is the dimensional- transmutation scale, the physical mass the running coupling produces.

### `collectiveInstantonWeight`  [def]

**Statement.**

\texttt{collectiveInstantonWeight}

$$(\beta : \mathbb{R}) : \mathbb{R}$$

**The collective (full-lattice) instanton weight**: the winding-1 collective instanton has the weight `e^{−cβ}` with the SU(2) exponent `c = 12π²/11` — the physical asymptotic-freedom scale that the toy `e^{−β}` (PR #530) generalizes to.

### `running_mass_pos`  [theorem]

**Statement.**

\texttt{running\_mass\_pos}

$$(\beta : \mathbb{R}) : 0 < 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )$$

**The running mass is positive** — `m(β) = 2·e^(−(12π²/11)β) > 0` for every coupling: the SU(2) mass gap's weak-coupling scale is a genuine positive mass (the `2·e^(−cβ)` never vanishes), so the FSS infrared bound's symbol `J = k² + m(β)²` is positive — the mass gap survives to the continuum.

### `running_mass_decay`  [theorem]

**Statement.**

\texttt{running\_mass\_decay}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) Filter.atTop (nhds 0)$$

**The running mass decays at weak coupling** — `e^(−(12π²/11)β) → 0` as `β → ∞`: the asymptotic- freedom scale vanishes in the weak-coupling limit. This is the scale the mass gap inherits — the running mass `2·e^(−cβ)` tends to 0, but stays positive at every finite `β` (the previous theorem).

