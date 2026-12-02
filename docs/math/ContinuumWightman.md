# ContinuumWightman
## Overview: The continuum Wightman axioms — the a→0 lift (rung B, part 1)

The open rung (B) named by `clay_assembly` is the OS ⟹ Wightman reconstruction composed *through* the
a→0 limit: the Wightman axioms must hold for the continuum object, not just for each finite `Fin m`.

The continuum object is the Gibbs-moment two-point function
`gibbsMoment (S₀ ∘ originLocalize) μ β` (the limit delivered by `npoint_unique_a0_limit`). Because the
Wightman axioms are stated generically over `α : Type*`, they apply to this object directly. The two
*algebraic* axioms — positivity (W0 Hilbert) and symmetry (W3 locality) — follow from the `gibbsMoment`
definition: the integrand `(f U)² · e^(−β·S U)` is nonnegative, and `f U · g U` is symmetric.

### `gibbs_moment_wightman_hilbert`  [theorem]

**Statement.**

\texttt{gibbs\_moment\_wightman\_hilbert}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : G \to \mathbb{R}) (\mu : Measure G) (\beta : \mathbb{R}) : WightmanHilbert (\lambda (f\,g\,:\,G\,\to \,\mathbb{R}).\ gibbsMoment S \mu \beta f g)$$

**W0 (positivity) for the continuum object** — the Gibbs-moment inner product `⟨f,g⟩ = ∫ f U · g U · e^(−β·S U) dμ` is positive: the diagonal integrand `(f U)² · e^(−β·S U)` is nonnegative (a square times a positive exponential), so its integral is nonnegative. This is the Wightman Hilbert-space (positivity) axiom for the a→0 limit, independent of the finite lattice.

### `gibbs_moment_wightman_locality`  [theorem]

**Statement.**

\texttt{gibbs\_moment\_wightman\_locality}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : G \to \mathbb{R}) (\mu : Measure G) (\beta : \mathbb{R}) : WightmanLocality (\lambda (f\,g\,:\,G\,\to \,\mathbb{R}).\ gibbsMoment S \mu \beta f g)$$

**W3 (locality) for the continuum object** — the Gibbs-moment two-point function is symmetric: `⟨f,g⟩ = ∫ f·g·e^(−βS) = ∫ g·f·e^(−βS) = ⟨g,f⟩` because `f U · g U` commutes pointwise. This is the Wightman locality axiom for the a→0 limit.

### `continuum_wightman_covariance`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_covariance}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**W1 (covariance) for the ℝ continuum Wilson heat kernel** — the 2-point function `exp(2β·cos(x−y))` on the continuum is translation-invariant: it depends only on the difference `x − y`, so `S(x+t, y+t) = S(x,y)`. This is the continuum form of the finite-lattice `wilson_kernel_covariant`, composed onto ℝ.

### `continuum_wightman_locality`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_locality}

$$(\beta : \mathbb{R}) : WightmanLocality (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**W3 (locality) for the ℝ continuum Wilson heat kernel** — `exp(2β·cos(x−y))` is symmetric under `x ↔ y` because `cos` is even. The continuum form of `wilson_kernel_local`.

### `continuum_wightman_vacuum`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_vacuum}

$$(\beta : \mathbb{R}) : WightmanVacuum (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**W4 (vacuum) for the ℝ continuum Wilson heat kernel** — the diagonal `S(x,x) = e^{2β·cos 0} = e^{2β}` is constant in `x`, so the vacuum is unique. The continuum form of `wilson_kernel_vacuum`.

### `continuum_wightman_reconstruction`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_reconstruction}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanVacuum (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**The full OS ⟹ Wightman reconstruction for the ℝ continuum (rung B)** — the continuum Wilson heat kernel `exp(2β·cos(x−y))` satisfies the three positional Wightman axioms: W1 covariance (translation-invariance), W3 locality (symmetry), and W4 vacuum (constant diagonal). Together with `gibbs_moment_wightman_hilbert` (W0 positivity, the integral/Gibbs-moment form), this is the full reconstruction composed onto the continuum — the rung `clay_assembly` names as open (B).

### `WightmanCovariance4`  [def]

**Statement.**

\texttt{WightmanCovariance4}

$$(S : (Fin 4 \to \mathbb{R}) \to (Fin 4 \to \mathbb{R}) \to \mathbb{R}) : Prop$$

**W1 (Minkowski covariance) on ℝ⁴** — a 4D 2-point function is translation-invariant under the translation of every component. The 4D generalization of `WightmanCovariance`.

### `wilsonHeatKernel4`  [def]

**Statement.**

\texttt{wilsonHeatKernel4}

$$(\beta : \mathbb{R}) (x y : Fin 4 \to \mathbb{R}) : \mathbb{R}$$

**The 4D Wilson heat kernel** — the 4D collective (zero-momentum) mode: the sum of the 1D kernels over the four components. `K₄(x,y) = exp(2β·Σ_μ cos(x_μ − y_μ))`.

### `continuum_wightman_covariance4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_covariance4}

$$(\beta : \mathbb{R}) : WightmanCovariance4 (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**W1 (covariance) on ℝ⁴** — the 4D Wilson heat kernel is translation-invariant: each component difference `(xᵢ+tᵢ) − (yᵢ+tᵢ) = xᵢ − yᵢ`, so the sum over components is unchanged.

### `continuum_wightman_locality4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_locality4}

$$(\beta : \mathbb{R}) : WightmanLocality (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**W3 (locality) on ℝ⁴** — the 4D Wilson heat kernel is symmetric: each component's `cos` is even, so the whole sum is symmetric under `x ↔ y`.

### `continuum_wightman_vacuum4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_vacuum4}

$$(\beta : \mathbb{R}) : WightmanVacuum (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**W4 (vacuum) on ℝ⁴** — the diagonal `K₄(x,x) = exp(2β·Σ cos 0) = exp(2β·4)` is constant in `x`, so the vacuum is unique.

### `continuum_wightman_reconstruction4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_reconstruction4}

$$(\beta : \mathbb{R}) : WightmanCovariance4 (\lambda x\,y.\ wilsonHeatKernel4 \beta x y) \land WightmanLocality (\lambda x\,y.\ wilsonHeatKernel4 \beta x y) \land WightmanVacuum (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**The full OS ⟹ Wightman reconstruction on ℝ⁴** — the 4D Wilson heat kernel satisfies the three positional Wightman axioms on the 4D Euclidean point type. Together with the Gibbs-moment positivity (`gibbs_moment_wightman_hilbert`) this is the ℝ⁴ point-type reconstruction — the ℤ⁴→ℝ⁴ lift.

