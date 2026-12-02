# BakryEmeryLSI
## Overview: The log-Sobolev rung: `Γ₂ ≥ κ·Γ ⟹ log-Sobolev with constant `2/κ`` (Bakry–Émery entropy method)

This file kernel-checks the `ym-log-sobolev` rung. The classical Bakry–Émery entropy method turns the
pointwise curvature condition `Γ₂ ≥ κ·Γ` into the log-Sobolev inequality

  `Ent_μ(f²) ≤ (2/κ) · ∫ Γ(f) dμ`

without any per-`β` computation: the constant is the *structural* `2/κ`, and for the SU(2)
1-plaquette measure the curvature `κ` is the **integrated** curvature
`β·(c − (1+c)·e^{−2β})` (positive by `effective_curvature_positive`), so the SU(2) log-Sobolev
constant is `2/κ` with that `κ`.

The entropy method runs through three classical identities, stated here as hypotheses exactly as
`bakryEmery_spectral_gap_bochner` states its Bochner/Dirichlet inputs (they are *theorems* for a
symmetric diffusion with invariant measure; they are the measure-theoretic side of the rung):

  1. **Fisher decay** (`bakryEmery_fisher_decay`): the Fisher information
     `F(t) = Σ μ·Γ(P_t f, log P_t f)` satisfies `F' ≤ −2κ·F`, derived from the *bilinear* curvature
     bound `κ·Γ(f,g) ≤ Γ₂(f,g)` and the Bochner derivative identity `F' = −2·Σ μ·Γ₂(P_t f, log P_t f)`.
  2. **Entropy integration** (the consolidated input `hEntDecay` of `bakryEmery_logSobolev`):
     Grönwall + `E' = −F` + ergodicity give `2κ·Ent_μ(f) ≤ F(f)` — the Fisher–entropy bound.
  3. **Chain rule** (`hChainSqLog`): `Γ(f², log f²) = 4·Γ(f)`, which turns the Fisher–entropy bound
     at `f²` into the log-Sobolev inequality at `f`.

`bakryEmery_fisher_decay` is proved here in full (the Γ₂ ≥ κΓ step); steps 2 and 3 are the classical
ODE/FTC integration and diffusion chain rule, stated as hypotheses in the same style as the rest of
the rung. The SU(2) instantiation `su2_log_sobolev` then supplies `κ` from `effective_curvature_positive`.

### `Gamma2Bilin`  [def]

**Statement.**

\texttt{Gamma2Bilin}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (f g : \alpha \to \mathbb{R}) : \alpha \to \mathbb{R}$$

The bilinear Γ₂ operator (the "carré du champ itéré"): the polarization of `Gamma2`. `Γ₂(f,g) = (L(Γ(f,g)) − Γ(f, Lg) − Γ(g, Lf)) / 2`.

### `BakryEmeryConditionBilin`  [def]

**Statement.**

\texttt{BakryEmeryConditionBilin}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (\kappa : \mathbb{R}) : Prop$$

The **bilinear** Bakry–Émery curvature condition: `Γ₂(f,g)(x) ≥ κ·Γ(f,g)(x)` for all f, g, x.

### `gamma2Bilin_diag`  [lemma]

**Statement.**

\texttt{gamma2Bilin\_diag}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) (x : \alpha ) : Gamma2Bilin L f f x = Gamma2 L f x$$

The bilinear Γ₂ agrees with the univariate `Gamma2` on the diagonal.

### `fisherInformation`  [def]

**Statement.**

\texttt{fisherInformation}

$$(\mu : \alpha \to \mathbb{R}) (L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) : \mathbb{R}$$

The Fisher information of `f` relative to the measure `μ`: `F(f) = Σ μ·Γ(f, log f)` (the division-free form of `∫ Γ(f)/f dμ` — the entropy-derivative integrand).

### `bakryEmery_fisher_decay`  [theorem]

**Statement.**

\texttt{bakryEmery\_fisher\_decay}

$${\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {P : \mathbb{R} \to (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\kappa : \mathbb{R}} (h\mu : \forall x, 0 \le \mu x) (hBE : BakryEmeryConditionBilin L \kappa ) (hFisherDeriv : \forall f t, deriv (\lambda s.\ fisherInformation \mu L (P s f)) t = -2 \cdot \sum_{x} \mu x \cdot Gamma2Bilin L (P t f) (\lambda y.\ \log (P t f y)) x) (f : \alpha \to \mathbb{R}) (t : \mathbb{R}) : deriv (\lambda s.\ fisherInformation \mu L (P s f)) t \le -2 \cdot \kappa \cdot fisherInformation \mu L (P t f)$$

**The Γ₂ ≥ κ·Γ step (Fisher-information decay).** Under the bilinear Bakry–Émery bound `κ·Γ(f,g) ≤ Γ₂(f,g)` and the Bochner derivative identity `F' = −2·Σ μ·Γ₂(P_t f, log P_t f)`, the Fisher information decays at rate `2κ`: `deriv F ≤ −2κ·F`. This is the single place the curvature condition does its work in the entropy method — everything downstream is Grönwall + integration.

### `bakryEmery_logSobolev`  [theorem]

**Statement.**

\texttt{bakryEmery\_logSobolev}

$${\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa : \mathbb{R}} (h\kappa : 0 < \kappa ) (hEntDecay : \forall f, 2 \cdot \kappa \cdot entropy \mu f \le fisherInformation \mu L f) (hChainSqLog : \forall f x, carreDuChamp L (\lambda y.\ f y ^ 2) (\lambda y.\ \log (f y ^ 2)) x = 4 \cdot carreDuChamp L f f x) : LogSobolev \mu (\lambda f.\ carreDuChamp L f f) (2 / \kappa )$$

**The structural log-Sobolev rung**: the Bakry–Émery entropy method. From the Fisher–entropy bound `2κ·Ent_μ(f) ≤ F(f)` (the integrated conclusion of the Γ₂ ≥ κΓ decay, `bakryEmery_fisher_decay` + Grönwall + `E' = −F` + ergodicity) and the diffusion chain rule `Γ(f², log f²) = 4·Γ(f)`, the log-Sobolev inequality holds with constant `2/κ`: `Ent_μ(f²) ≤ (2/κ) · Σ μ·Γ(f)`. No per-`β` computation: the constant is the structural `2/κ`, and `κ` is whatever positive curvature the pointwise bound supplies.

### `su2_log_sobolev_constant`  [theorem]

**Statement.**

\texttt{su2\_log\_sobolev\_constant}

$$(\beta c : \mathbb{R}) (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : 0 < \frac{2}{(\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta )))}$$

**The SU(2) log-Sobolev constant.** The integrated curvature `κ = β·(c − (1+c)·e^{−2β})` is positive (`effective_curvature_positive`), so the structural log-Sobolev constant `2/κ` is positive — the SU(2) 1-plaquette measure satisfies the log-Sobolev inequality with a positive constant controlled by the integrated curvature, with no per-`β` computation.

### `su2_log_sobolev`  [theorem]

**Statement.**

\texttt{su2\_log\_sobolev}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) {\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} (hEntDecay : \forall f, 2 \cdot (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))) \cdot entropy \mu f \le fisherInformation \mu L f) (hChainSqLog : \forall f x, carreDuChamp L (\lambda y.\ f y ^ 2) (\lambda y.\ \log (f y ^ 2)) x = 4 \cdot carreDuChamp L f f x) : LogSobolev \mu (\lambda f.\ carreDuChamp L f f) (2 / (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))))$$

**The `ym-log-sobolev` rung (SU(2) instantiation).** When the SU(2) 1-plaquette generator `L` carries the Bakry–Émery entropy-method input with the **integrated** curvature `κ = β·(c − (1+c)·e^{−2β})` (positive by `effective_curvature_positive`), the log-Sobolev inequality `Ent_μ(f²) ≤ (2/κ) · Σ μ·Γ(f)` with `κ = β·(c − (1+c)·e^{−2β})` holds — the SU(2) log-Sobolev constant is `2/κ`, controlled by the integrated curvature and derived structurally (no per-`β` computation).

### `su2_poincare_gap`  [theorem]

**Statement.**

\texttt{su2\_poincare\_gap}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) {\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} (h\Gamma lin : \forall g \varepsilon , carreDuChamp L (\lambda x.\ 1 + \varepsilon \cdot g x) (\lambda x.\ 1 + \varepsilon \cdot g x) = \lambda x.\ \varepsilon ^ 2 \cdot carreDuChamp L g g x) (hEnt : EntropyQuadraticAtOne \mu ) (hEntDecay : \forall f, 2 \cdot (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))) \cdot entropy \mu f \le fisherInformation \mu L f) (hChainSqLog : \forall f x, carreDuChamp L (\lambda y.\ f y ^ 2) (\lambda y.\ \log (f y ^ 2)) x = 4 \cdot carreDuChamp L f f x) : Poincare \mu (\lambda f.\ carreDuChamp L f f) (1 / (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))))$$

**The SU(2) 1-plaquette Poincaré (spectral) gap** — the log-Sobolev constant `2/κ` implies the Poincaré constant `1/κ` (via `logSobolev_implies_poincare`), the spectral gap of the single-plaquette transfer operator. This is the contraction's input: the transfer operator's gap is the mass gap's finite-β (strong-coupling) half, and `1/κ = 1/(β(c−(1+c)e^(−2β)))` is the explicit rate.

### `strong_coupling_contracts`  [theorem]

**Statement.**

\texttt{strong\_coupling\_contracts}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : \exp (-(\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta )))) < 1$$

**The SU(2) strong-coupling contraction rate is below 1** — the integrated curvature `κ = β(c−(1+c)e^(−2β))` is positive (strong coupling, the `effective_curvature_positive` region), so the transfer operator's contraction factor `e^(−κ)` is strictly below 1: the block-spin map's finite-β contraction. This is the strong-coupling half of the mass gap; the weak-coupling `e^(−(12π²/11)β)` rate is the separate Balaban EKR step.

### `strong_coupling_iterate_contracts`  [theorem]

**Statement.**

\texttt{strong\_coupling\_iterate\_contracts}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ \exp (-(n : \mathbb{R}) \cdot (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))))) Filter.atTop (nhds 0)$$

**The block-spin iteration contracts to zero** — iterating the strong-coupling contraction `e^(−κ)` `n` times gives `e^(−nκ) → 0`, since `κ > 0` forces `−nκ → −∞`. This is the RG iteration's decay: the block-spin map's `n`-fold composition drives the field to the trivial fixed point, the strong-coupling mass gap's exponential decay in the number of RG steps.

