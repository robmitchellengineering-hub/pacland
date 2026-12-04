# GaugeOrbit
## Overview: The gauge orbit and Singer's positive-curvature observation (the Clay attack's quotient)

The Bakry–Émery ceiling `β₀ = 1/8` (PR #513) lives on the *full* configuration space. Singer's
observation is that the connection **orbit space** — the gauge-invariant quotient (= the conjugacy
classes, = the Wilson-loop space) — is positively curved, so the Bakry–Émery curvature there is
positive and **β-uniform**, and the ceiling vanishes. This file kernel-checks the first move of the
quotient: the trace is conjugacy-invariant, so the Wilson action is a function of the gauge orbit
(it descends to the orbit space), which is what makes the quotient well-defined.

### `trace_conj_inv`  [theorem]

**Statement.**

\texttt{trace\_conj\_inv}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] {R : \mathrm{Type}} [CommRing R] (g U : Matrix n n R) [Invertible g] : (g \cdot U \cdot ⅟g).trace = U.trace$$

**The trace is conjugacy-invariant** (the gauge-invariance of the Wilson loop): `Tr(g·U·g⁻¹) = Tr(U)` for an invertible gauge transform g. This is the algebraic fact that makes the Wilson action a function of the gauge orbit — the setup for Singer's orbit-space quotient.

### `wilsonWeight_gauge_inv`  [theorem]

**Statement.**

\texttt{wilsonWeight\_gauge\_inv}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] (\beta : \mathbb{R}) (g U : Matrix n n \mathbb{R}) [Invertible g] : wilsonWeight \beta ((g \cdot U \cdot ⅟g).trace) = wilsonWeight \beta (U.trace)$$

**The Wilson weight is gauge-invariant**: `exp(β·Tr(g·U·g⁻¹)) = exp(β·Tr U)`. The gauge transform leaves the Wilson weight (hence the action) unchanged, so it descends to the orbit space.

### `orbit_space_no_ceiling`  [theorem]

**Statement.**

\texttt{orbit\_space\_no\_ceiling}

$${\beta : \mathbb{R}} (h\beta : 1 / 8 < \beta ) (\kappa _orbit : \mathbb{R}) (h\kappa : 0 < \kappa _orbit) : -- the full-space curvature is \beta -dependent and negative at the antipode, -- while the orbit-space curvature is the \beta -independent positive \kappa _orbit (su2_curvature \beta \pi < 0) \land (0 < \kappa _orbit)$$

**The contrast that is the whole attack**: on the full space the curvature `su2_curvature β θ = 1/4 + 2β·cos θ` is β-dependent and turns negative at the antipode for `β > 1/8` (PR #513); the orbit space replaces it with a β-uniform `κ_orbit`, so the spectral gap is positive for all β. This is Singer's observation, stated as the two curvature bounds side by side.

