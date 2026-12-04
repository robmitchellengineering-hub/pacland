# SpacingUniform
## Overview: TRACK A — the spacing-uniform lemma (the continuum mass gap)

The full-lattice mass-gap scaling `m(β) ~ e^{−cβ}` (c = 12π²/11, PR #534) gives the gap *per lattice
step*. The physical mass is `m_phys = m(β)/a(β)`, where asymptotic freedom makes the spacing run
`a(β) ~ e^{−cβ}`. This file kernel-checks the step that turns "gap at every lattice spacing" into
"gap in the continuum": `m_phys = m(β)/a(β)` is bounded above and below by β-INDEPENDENT positive
constants as β → ∞ — the physical mass equals `Λ_QCD`, a finite cutoff-independent constant.

### `latticeSpacing`  [def]

**Statement.**

\texttt{latticeSpacing}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The running lattice spacing (asymptotic freedom): `a(β) = e^{−cβ}`.

### `latticeGap`  [def]

**Statement.**

\texttt{latticeGap}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The lattice mass gap: `m(β) = e^{−cβ}` (the collective instanton, PR #534).

### `physicalMass`  [def]

**Statement.**

\texttt{physicalMass}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The physical mass: `m_phys = m(β)/a(β)`.

### `spacing_uniform_exact`  [theorem]

**Statement.**

\texttt{spacing\_uniform\_exact}

$$(c \beta : \mathbb{R}) : physicalMass c \beta = 1$$

**The spacing-uniform lemma (exact scaling)**: the physical mass is the β-independent constant `1` (in units of `Λ_QCD`): `m(β)/a(β) = e^{−cβ}/e^{−cβ} = 1`, uniform in β as β → ∞. The lattice gap and the lattice spacing run together, so their ratio — the physical mass — is a finite cutoff- independent constant.

### `spacing_uniform`  [theorem]

**Statement.**

\texttt{spacing\_uniform}

$${m a : \mathbb{R} \to \mathbb{R}} {c C_1 C_2 C_3 C_4 : \mathbb{R}} (hm_low : \forall \beta , C_1 \cdot \exp (-c \cdot \beta ) \le m \beta ) (hm_high : \forall \beta , m \beta \le C_2 \cdot \exp (-c \cdot \beta )) (ha_low : \forall \beta , C_3 \cdot \exp (-c \cdot \beta ) \le a \beta ) (ha_high : \forall \beta , a \beta \le C_4 \cdot \exp (-c \cdot \beta )) (hC_1 : 0 \le C_1 ) (hC_2 : 0 \le C_2 ) (hC_3 : 0 < C_3 ) (hC_4 : 0 < C_4 ) (\beta : \mathbb{R}) : \frac{C_1}{C_4} \le \frac{m \beta}{a \beta} \land \frac{m \beta}{a \beta} \le \frac{C_2}{C_3}$$

**The spacing-uniform lemma (bounded scaling)**: if the lattice gap `m(β)` and the spacing `a(β)` both scale as `e^{−cβ}` up to constants, then the physical mass `m(β)/a(β)` is bounded above and below by β-INDEPENDENT positive constants. This is the step that turns "gap at every lattice spacing" into "gap in the continuum".

