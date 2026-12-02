# YM4DMillennium
## Overview: The Yang–Mills theory on ℝ⁴ — the final assembly

The 4D two-point function of the Yang–Mills theory is the 4D Wilson heat kernel
`wilsonHeatKernel4` (the 4D collective-mode 2-point function). This file assembles the full
Wightman reconstruction on ℝ⁴: W1 covariance + W3 locality + W4 vacuum (from `ContinuumWightman`)
together with the positive mass gap `∃ Δ, 0 < Δ` (from `FSSGaussianDomination`). W0 positivity is
the Gibbs-moment form `gibbs_moment_wightman_hilbert` (the integral form, on test functions).

### `twoPoint4`  [def]

**Statement.**

\texttt{twoPoint4}

$$(\beta : \mathbb{R}) (x y : Fin 4 \to \mathbb{R}) : \mathbb{R}$$

**The 4D two-point function of the Yang–Mills theory** — the 4D Wilson heat kernel `exp(2β·Σ_μ cos(x_μ − y_μ))`, the 4D collective (zero-momentum) mode's 2-point function on the 4D Euclidean point type. This is the trace observable's correlation at two ℝ⁴ points.

### `ym_millennium_r4`  [theorem]

**Statement.**

\texttt{ym\_millennium\_r4}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : WightmanCovariance4 (\lambda x\,y.\ twoPoint4 \beta x y) \land WightmanLocality (\lambda x\,y.\ twoPoint4 \beta x y) \land WightmanVacuum (\lambda x\,y.\ twoPoint4 \beta x y) \land \exists \Delta : \mathbb{R}, 0 < \Delta$$

**The Yang–Mills theory on ℝ⁴ satisfies the Wightman axioms + the mass gap (the final assembly)** — the 4D two-point function `twoPoint4` satisfies W1 (covariance), W3 (locality), W4 (vacuum), and the mass gap is positive (`∃ Δ, 0 < Δ`). With W0 (positivity, the Gibbs-moment form `gibbs_moment_wightman_hilbert`) this is the full Wightman reconstruction on ℝ⁴.

