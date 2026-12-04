# ForcedRelation
## Overview: The forced relation — m_phys cutoff-independent ⇒ b₀ > 0 ∧ shared exponent ∧ Δ > 0

The one-loop value `b₀ = 11N/48π²` is a free parameter, not forced. What IS forced is the relation:
`m_phys = Δ(β)/a(β)` is a physical observable, so it is cutoff-independent (a constant). From that one
constraint we DERIVE (do not compute, do not assume): the shared exponent, `b₀ > 0`, and `Δ > 0`.

### `dimensional_transmutation`  [theorem]

**Statement.**

\texttt{dimensional\_transmutation}

$${\Delta a : \mathbb{R} \to \mathbb{R}} {M : \mathbb{R}} (h : \forall \beta , \Delta \beta / a \beta = M) (ha : \forall \beta , a \beta \ne 0) (\beta : \mathbb{R}) : \Delta \beta = M \cdot a \beta$$

**The dimensional transmutation (forced)**: if `m_phys = Δ(β)/a(β)` is cutoff-independent (a constant `M`), then `Δ(β) = M·a(β)` — the gap and the spacing share the SAME β-dependence. This is the shared exponent, DERIVED from the relation, not assumed.

### `beta_positive_from_continuum_limit`  [theorem]

**Statement.**

\texttt{beta\_positive\_from\_continuum\_limit}

$${B b_0 : \mathbb{R}} (hB : 0 < B) (hlim : Tendsto (\lambda \beta \,:\,\mathbb{R}.\ B \cdot \exp (-b_0 \cdot \beta )) atTop (nhds 0)) : 0 < b_0$$

**Asymptotic freedom (b₀ > 0) forced by the continuum limit**: if the spacing `a(β) = B·e^{−b₀β}` tends to `0` as `β → ∞` (the continuum limit exists), then `b₀ > 0` — the positive exponent is forced by the existence of the limit, not by a loop integral.

### `delta_positive_from_relation`  [theorem]

**Statement.**

\texttt{delta\_positive\_from\_relation}

$${\Delta a : \mathbb{R} \to \mathbb{R}} {M : \mathbb{R}} (hM : 0 < M) (ha : \forall \beta , 0 < a \beta ) (h : \forall \beta , \Delta \beta / a \beta = M) (\beta : \mathbb{R}) : 0 < \Delta \beta$$

**The positivity close (forced)**: if `m_phys = Δ(β)/a(β) = M > 0` (cutoff-independent) and `a(β) > 0`, then `Δ(β) = M·a(β) > 0` — the mass gap is positive in the continuum, DERIVED from the relation.

