# LogSobolev
## Overview: The log-Sobolev ⟹ spectral-gap bridge (Bakry–Émery, finite form)

A log-Sobolev inequality `Ent(f²) ≤ C·Γ(f)` implies the Poincaré inequality `Var(f) ≤ (C/2)·Γ(f)`,
by linearizing around the constant `1 + εg` and taking `ε → 0`. This is the abstract bridge that
turns a Γ₂ ≥ κ·Γ curvature bound (whose Γ₂-calculus gives the log-Sobolev with `C = 2/κ`) into the
spectral gap `λ ≥ κ` of the Langevin generator.

### `entropy`  [def]

**Statement.**

\texttt{entropy}

$$(\mu : \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) : \mathbb{R}$$

The entropy of f with respect to the measure μ (μ ≥ 0, total 1): `Ent(f) = Σ μ f log f − (Σ μ f) log (Σ μ f)`.

### `variance`  [def]

**Statement.**

\texttt{variance}

$$(\mu : \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) : \mathbb{R}$$

The variance of f with respect to the measure μ: `Var(f) = Σ μ f² − (Σ μ f)²`.

### `LogSobolev`  [def]

**Statement.**

\texttt{LogSobolev}

$$(\mu : \alpha \to \mathbb{R}) (\Gamma : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (C : \mathbb{R}) : Prop$$

The log-Sobolev inequality: `Ent(f²) ≤ C·Σ μ Γ(f)` for all f.

### `Poincare`  [def]

**Statement.**

\texttt{Poincare}

$$(\mu : \alpha \to \mathbb{R}) (\Gamma : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (C' : \mathbb{R}) : Prop$$

The Poincaré inequality (the spectral gap): `Var(f) ≤ C'·Σ μ Γ(f)` for all f.

### `EntropyQuadraticAtOne`  [def]

**Statement.**

\texttt{EntropyQuadraticAtOne}

$$(\mu : \alpha \to \mathbb{R}) : Prop$$

The entropy's quadratic part at 1: `Ent((1+εg)²)/ε² → 2·Var(g)` as `ε → 0`.

### `logSobolev_implies_poincare`  [theorem]

**Statement.**

\texttt{logSobolev\_implies\_poincare}

$${\mu : \alpha \to \mathbb{R}} {\Gamma : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {C : \mathbb{R}} (h\Gamma lin : \forall g \varepsilon , \Gamma (\lambda x.\ 1 + \varepsilon \cdot g x) = \lambda x.\ \varepsilon ^ 2 \cdot \Gamma g x) (hEnt : EntropyQuadraticAtOne \mu ) (hLS : LogSobolev \mu \Gamma C) : Poincare \mu \Gamma (C / 2)$$

**The log-Sobolev ⟹ the Poincaré (the spectral gap)**: `Ent(f²) ≤ C·Γ(f)` gives `Var(g) ≤ (C/2)·Γ(g)` by the linearization `f = 1 + εg` and `ε → 0`.

