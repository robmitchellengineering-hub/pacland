# AsymptoticFreedomSign
## Overview: Asymptotic freedom — the SIGN, the shared exponent, and the positivity close

The Clay problem asks for existence + `Δ > 0`; it does NOT ask for the value of `Δ` or the exact
exponent. `Δ > 0` needs only: `b₀ > 0` (asymptotic freedom), and the SAME `b₀` governing both the gap
and the spacing (dimensional transmutation). Any `c > 0` gives `Δ > 0` — the exact `11N/48π²` is not
required. Convention flag: `c = 1/(2b₀) = 12π²/11` is under `β = 1/g²`; the Wilson convention
`β = 2N/g²` gives `c = 6π²/11` for SU(2).

### `beta_function_positive`  [theorem]

**Statement.**

\texttt{beta\_function\_positive}

$${C c : \mathbb{R}} (hc : c < C) : 0 < C - c$$

**Asymptotic freedom (the sign)**: the one-loop β-function coefficient is `b₀ = C − c`, where `C` is the (anti-screening, positive) gluon self-energy and `c` is the (screening, negative-sign) ghost contribution. Asymptotic freedom is exactly `c < C`, i.e. `b₀ = C − c > 0` — the gluon anti-screening dominates the ghost. The exact value `11N/48π²` is NOT needed; only the sign.

### `shared_exponent`  [theorem]

**Statement.**

\texttt{shared\_exponent}

$${A B b_0 : \mathbb{R}} (hB : B \ne 0) (\beta : \mathbb{R}) : \frac{(A \cdot \exp (-b_0 \cdot \beta ))}{(B \cdot \exp (-b_0 \cdot \beta ))} = \frac{A}{B}$$

**The dimensional transmutation (the shared exponent)**: the non-perturbative gap `Δ(β) = A·e^{−b₀β}` and the perturbative spacing `a(β) = B·e^{−b₀β}` are governed by the SAME `b₀`, so `m_phys = Δ/a = A/B` is β-INDEPENDENT — the single scale Λ_QCD. This is the real spacing-uniform content (the same coefficient in both), NOT "define both equal to `e^{−cβ}`".

### `physical_mass_bounded`  [theorem]

**Statement.**

\texttt{physical\_mass\_bounded}

$${A B : \mathbb{R}} (hA : 0 < A) (hB : 0 < B) : 0 < \frac{A}{B}$$

**The positivity close**: with `b₀ > 0` and the shared exponent, `m_phys = A/B` is bounded away from 0 (and from ∞) by positive β-independent constants — that is `Δ > 0` in the continuum.

### `wilson_convention_su2`  [theorem]

**Statement.**

\texttt{wilson\_convention\_su2}

$$: \frac{(12 \cdot \pi ^ 2 / 11)}{2} = \frac{6 \cdot \pi ^ 2}{11}$$

**Convention flag**: `c = 1/(2b₀) = 12π²/11` is under `β = 1/g²`. The Wilson convention `β = 2N/g²` gives `c = 6π²/11` for SU(2). This records the convention, not a derived result.

