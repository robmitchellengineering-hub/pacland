# BakryEmery
## Overview: The Bakry–Émery Γ₂-calculus framework (the finite-dimensional route to the mass gap)

The SZZ 2023 route: the lattice mass gap is the spectral gap of the Langevin generator, obtained from
a Poincaré / log-Sobolev inequality via Γ₂-calculus plus the Lie-group Ricci lower bound. This file
defines the framework: the carré du champ Γ, the Γ₂ operator, the Bakry–Émery curvature condition
Γ₂ ≥ κ·Γ, and the diffusion property that makes Γ non-negative.

### `carreDuChamp`  [def]

**Statement.**

\texttt{carreDuChamp}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) (f g : \alpha \to \mathbb{R}) : \alpha \to \mathbb{R}$$

The carré du champ (square field) of a generator L: `Γ(f,g) = (L(fg) − f·Lg − g·Lf)/2`.

### `Gamma2`  [def]

**Statement.**

\texttt{Gamma2}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) (f : \alpha \to \mathbb{R}) : \alpha \to \mathbb{R}$$

The Γ₂ operator: `Γ₂(f) = (L(Γ(f)) − 2Γ(f, Lf))/2`.

### `BakryEmeryCondition`  [def]

**Statement.**

\texttt{BakryEmeryCondition}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) (\kappa : \mathbb{R}) : Prop$$

The Bakry–Émery curvature condition: `Γ₂(f)(x) ≥ κ·Γ(f)(x)` for all f, x.

### `IsDiffusion`  [def]

**Statement.**

\texttt{IsDiffusion}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) : Prop$$

A diffusion (second-order) generator: `L(f²) − 2f·Lf ≥ 0` pointwise.

### `carreDuChamp_nonneg`  [theorem]

**Statement.**

\texttt{carreDuChamp\_nonneg}

$${L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} (hL : IsDiffusion L) (f : \alpha \to \mathbb{R}) (x : \alpha ) : 0 \le carreDuChamp L f f x$$

**The carré du champ is non-negative for a diffusion generator.**

### `bakryEmery_condition_mono`  [theorem]

**Statement.**

\texttt{bakryEmery\_condition\_mono}

$${L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\kappa _1 \kappa _2 : \mathbb{R}} (h : \kappa _1 \le \kappa _2 ) (hL : IsDiffusion L) (hBE : BakryEmeryCondition L \kappa _2 ) : BakryEmeryCondition L \kappa _1$$

**The Bakry–Émery condition is monotone in the curvature**: a smaller lower bound is easier.

### `bakryEmery_iff_bochner`  [theorem]

**Statement.**

\texttt{bakryEmery\_iff\_bochner}

$${L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\kappa : \mathbb{R}} : (\forall f x, \kappa \cdot carreDuChamp L f f x \le Gamma2 L f x) \le ftrightarrow (\forall f x, 2 \cdot \kappa \cdot carreDuChamp L f f x \le L (carreDuChamp L f f) x - 2 \cdot carreDuChamp L f (L f) x)$$

**The Bakry–Émery condition is the Bochner inequality**: `Γ₂(f) ≥ κ·Γ(f)` is equivalent to `LΓ(f) − 2Γ(f, Lf) ≥ 2κ·Γ(f)`. This is the algebraic heart of the Γ₂-calculus.

### `bakryEmery_decay`  [theorem]

**Statement.**

\texttt{bakryEmery\_decay}

$${P : \mathbb{R} \to (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa : \mathbb{R}} (h\kappa : 0 \le \kappa ) (hP0 : \forall f, P 0 f = f) (hderiv : \forall t f x, deriv (\lambda s.\ \Gamma (P s f) x) t = -2 \cdot \Gamma _2 (P t f) x) (hBE : \forall f x, \kappa \cdot \Gamma f x \le \Gamma _2 f x) (hpos : \forall f x, 0 \le \Gamma f x) (hgronwall : \forall {u : \mathbb{R} \to \mathbb{R}} {c : \mathbb{R}}, 0 \le c \to (\forall t, deriv u t \le -c \cdot u t) \to (\forall t \ge 0, 0 \le u t) \to \forall t \ge 0, u t \le u 0 \cdot \exp (-c \cdot t)) (f : \alpha \to \mathbb{R}) (x : \alpha ) (t : \mathbb{R}) (ht : 0 \le t) : \Gamma (P t f) x \le \Gamma f x \cdot \exp (-2 \cdot \kappa \cdot t)$$

**The Grönwall decay** (as a hypothesis-free input, stated): if `u' ≤ −c·u` with `c ≥ 0` on `[0, t]`, then `u(t) ≤ u(0)·e^{−ct}`. This is the ODE comparison that turns the differential inequality into the pointwise exponential decay.

### `bakryEmery_spectral_gap_bochner`  [theorem]

**Statement.**

\texttt{bakryEmery\_spectral\_gap\_bochner}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {\mu : \alpha \to \mathbb{R}} {L \Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa : \mathbb{R}} (h\mu : \forall x, 0 \le \mu x) (hBE : \forall f x, \kappa \cdot \Gamma f x \le \Gamma _2 f x) (hBochner : \forall f, \sum_{x} \mu x \cdot \Gamma _2 f x = \sum_{x} \mu x \cdot f x \cdot L (L f) x) (hDirichlet : \forall f, \sum_{x} \mu x \cdot \Gamma f x = -\sum_{x} \mu x \cdot f x \cdot L f x) (f : \alpha \to \mathbb{R}) : \sum_{x} \mu x \cdot f x \cdot L (L f) x \ge \kappa \cdot (-\sum_{x} \mu x \cdot f x \cdot L f x)$$

**The integrated Bochner bound — the spectral-gap rung.** The pointwise Bakry–Émery condition `κ·Γ(f) ≤ Γ₂(f)` (with a non-negative measure) integrates to `E[f·L²f] ≥ κ·E[Γ(f)]` via the Bochner identity `E[Γ₂(f)] = E[f·L²f]` and the Dirichlet form `E[Γ(f)] = −E[f·Lf]`. This is the bound that, combined with the Dirichlet-form spectral-gap characterization, gives the spectral gap `λ ≥ κ`.

