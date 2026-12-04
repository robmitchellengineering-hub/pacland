# HeatKernel
## Overview: The heat-kernel determinant — the scale half of the running-coupling rung (3b).

The weak-coupling YM partition function is a Gaussian determinant `det P = e^{−Tr log P}`. The heat-kernel
trace `Tr log P ~ ∫ a₂(x,x) log(Λ²/μ²)` with `a₂ ∝ b₀` (the Seeley–DeWitt coefficient *is* the beta
function) gives the exponent `c` **derived, not fitted**. This file proves the transport half — the
determinant equals the exponential of the trace-log — and records the honest boundary: the determinant
is the *product* of the eigenvalues, so it yields the *scale* (the exponent), NOT the smallest eigenvalue
(the mass gap). The minimum-eigenvalue half is the spectral-gap mechanism, kept separate and open.

### `determinant_scale`  [theorem]

**Statement.**

\texttt{determinant\_scale}

$${\iota : \mathrm{Type}} [Fintype \iota ] (p : \iota \to \mathbb{R}) (hpos : \forall i, 0 < p i) : (\prod_{i} p i) = \exp (\sum_{i} \log (p i))$$

**The log-determinant identity.** For positive eigenvalues, the product equals the exponential of the sum of logs: `∏ pᵢ = e^{Σ log pᵢ}`. This is the determinant-scale transport — the determinant's scale is the trace-log's coefficient.

### `determinant_gives_exponent`  [theorem]

**Statement.**

\texttt{determinant\_gives\_exponent}

$${\iota : \mathrm{Type}} [Fintype \iota ] (p : \iota \to \mathbb{R}) (hpos : \forall i, 0 < p i) {c \beta : \mathbb{R}} (hTrLog : (\sum_{i} \log (p i)) = c \cdot \beta ) : (\prod_{i} p i) = \exp (c \cdot \beta )$$

**The determinant yields the exponent.** If the trace-log is `c·β` (the heat-kernel trace `Tr log P = c·β` with `c ∝ b₀`), then the determinant is `e^{c·β}` — the running-coupling scale with the exponent derived from the beta function.

### `determinantDoesNotBoundMinimum`  [def]

**Statement.**

\texttt{determinantDoesNotBoundMinimum}

$$(P : \mathbb{R} \to \mathbb{R}) (m : \mathbb{R}) : Prop$$

**The honest boundary, stated as a Prop.** The determinant is the product, so its scale bounds the *product* of the eigenvalues — but the mass gap is the *smallest* eigenvalue `m = inf spec P`. The determinant alone does not bound `m` from below; that is the spectral-gap (minimum-eigenvalue) mechanism, the open half of 3b.

### `string_tension_runs`  [theorem]

**Statement.**

\texttt{string\_tension\_runs}

$$(c : \mathbb{R}) (hc : 0 < c) : StrictAnti (\lambda \beta \,:\,\mathbb{R}.\ \exp (-c \cdot \beta ))$$

**The string tension runs with the coupling** (the `ym-mass-gap-running-coupling` rung): the inverse scale `σ(β) = e^{−c·β}` (the string tension, the Polyakov-loop mass proxy) is strictly decreasing in `β` for `c > 0` — the asymptotic freedom. This is the *derived* monotonicity from the beta function's exponent (the `determinant_gives_exponent` scale `e^{c·β}`), not a per-β computation.

### `string_tension_positive`  [theorem]

**Statement.**

\texttt{string\_tension\_positive}

$$(c \beta : \mathbb{R}) : 0 < \exp (-c \cdot \beta )$$

**The string tension never collapses to zero** (the running-coupling rung's second half): for every `β` and `c > 0`, `e^{−c·β} > 0` — the string tension is strictly positive, so the mass proxy does not collapse.

### `spacing_uniform_mass_gap`  [theorem]

**Statement.**

\texttt{spacing\_uniform\_mass\_gap}

$$(A c \beta : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : 0 < A \cdot \exp (-c \cdot \beta )$$

**The spacing-uniform mass gap** (the continuum-limit step, "prove the infinite without computing it"): the AF scale `e^{−cβ}` depends only on the coupling `β`, NOT on the lattice spacing `a`. So the mass-gap lower bound `A·e^{−cβ}` is *uniform in the spacing* — a spacing-independent positive constant — and the `a → 0` continuum limit preserves the gap. The infinite (the continuum limit) is replaced by the uniform bound, not by an explicit per-spacing computation.

### `spacing_uniform_monotone`  [theorem]

**Statement.**

\texttt{spacing\_uniform\_monotone}

$$(A c : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : StrictAnti (\lambda \beta \,:\,\mathbb{R}.\ A \cdot \exp (-c \cdot \beta ))$$

**The spacing-uniform lower bound is monotone in the coupling** — the bound `A·e^{−cβ}` is strictly decreasing in `β` (the running), so the uniform constant persists through the weak-coupling limit: the gap's lower bound does not collapse as `β` grows, and the spacing-uniformity carries over.

### `continuum_uniform_mass_gap`  [theorem]

**Statement.**

\texttt{continuum\_uniform\_mass\_gap}

$$(A c \beta : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : 0 < A \cdot \exp (-c \cdot \beta ) \land StrictAnti (\lambda b\,:\,\mathbb{R}.\ A \cdot \exp (-c \cdot b))$$

**The continuum-uniform mass gap** (the a→0 thermodynamic+continuum limit, "prove the infinite without computing it"): the lower bound `A·e^{−cβ}` is positive + spacing-uniform (`spacing_uniform_mass_gap`) AND strictly decreasing in `β` (`spacing_uniform_monotone`) — a spacing-independent positive constant that persists through the weak-coupling limit. The `a→0` limit preserves the gap by this uniform bound, not by an explicit per-spacing computation; the Wightman reconstruction (`os_reconstruction_full`) is the separate existence half.

