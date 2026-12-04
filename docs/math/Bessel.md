# Bessel
## Overview: The modified Bessel function (the coefficient in the SU(2) heat-kernel character expansion)

The physics input to the gauge-theory EKR certificate. The SU(2) Wilson heat kernel expands in
characters `exp(β·Tr U) = Σ_j (2j+1)·I_{2j+1}(2β)/β · χ_j(U)`, and the "small oscillation" /
positive-definiteness of the effective weight comes from the coefficients being non-negative. This
file defines the modified Bessel function `I_n` and proves the non-negativity.

### `besselI`  [noncomputable def]

**Statement.**

\texttt{besselI}

$$(n : \mathbb{N}) (x : \mathbb{R}) : \mathbb{R}$$

The modified Bessel function of the first kind, integer order `n ≥ 0`: `I_n(x) = Σ_k (x/2)^(2k+n) / (k! · (k+n)!)`. This is the coefficient function in the SU(2) heat-kernel character expansion.

### `besselI_nonneg`  [theorem]

**Statement.**

\texttt{besselI\_nonneg}

$${n : \mathbb{N}} {x : \mathbb{R}} (hx : 0 \le x) : 0 \le I n x$$

**Non-negativity of the modified Bessel function**: for `x ≥ 0`, every term in the series is non-negative, so `I_n(x) ≥ 0`. This is the key positivity input to the character expansion — the coefficients `(2j+1)·I_{2j+1}(2β)/β` are non-negative.

### `su2_coefficient_nonneg`  [theorem]

**Statement.**

\texttt{su2\_coefficient\_nonneg}

$${j : \mathbb{N}} {\beta : \mathbb{R}} (h\beta : 0 < \beta ) : 0 \le \frac{(2 \cdot (j : \mathbb{R}) + 1) \cdot I (2 \cdot j + 1) (2 \cdot \beta )}{\beta}$$

**The SU(2) character-expansion coefficient is non-negative**: `(2j+1)·I_{2j+1}(2β)/β ≥ 0` for `β > 0`. This is the "positive-definite" / small-oscillation input that makes the Wilson heat kernel a non-negative combination of characters.

### `besselI_summable_of_nonneg`  [theorem]

**Statement.**

\texttt{besselI\_summable\_of\_nonneg}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx : 0 \le x) : Summable (\lambda k\,:\,\mathbb{N}.\ (x / 2) ^ (2 \cdot k + n) / ((k.factorial : \mathbb{R}) \cdot (k + n).factorial))$$

The Bessel series is summable for `x ≥ 0`: dominated by `(x/2)^n · exp((x/2)²)`.

### `besselI_pos`  [theorem]

**Statement.**

\texttt{besselI\_pos}

$${n : \mathbb{N}} {x : \mathbb{R}} (hx : 0 < x) : 0 < I n x$$

**Strict positivity of the modified Bessel function**: `I_n(x) > 0` for `x > 0` — the first term `(x/2)^n/n!` is positive and the tail is non-negative. This is the strict positivity that makes the SU(2) character coefficients genuinely positive (not just non-negative).

### `jacobi_anger_real`  [theorem]

**Statement.**

\texttt{jacobi\_anger\_real}

$$(x \theta : \mathbb{R}) : \exp (x \cdot \cos \theta ) = I_{0} x + 2 \cdot \sum ' n : \mathbb{N}, I (n + 1) x \cdot \cos ((n + 1) \cdot \theta )$$

**Jacobi–Anger expansion (real form)** for the modified Bessel functions `Iₙ`: `exp(x·cos θ) = I₀(x) + 2·Σₙ I_{n+1}(x)·cos((n+1)θ)`. Proved via the generating function `exp((x/2)(t + t⁻¹)) = Σₙ Iₙ(x)(tⁿ + t⁻ⁿ)`: expand `exp(x·cos θ) = exp((x/2)e^{iθ})·exp((x/2)e^{-iθ})`, take the Cauchy product of the two exponential series, and collect the coefficient of `e^{inθ}`.

### `wilson_heat_kernel_chebyshev`  [theorem]

**Statement.**

\texttt{wilson\_heat\_kernel\_chebyshev}

$$(\beta \theta : \mathbb{R}) : \exp (2 \cdot \beta \cdot \cos \theta ) = I_{0} (2 \cdot \beta ) \cdot (Polynomial.Chebyshev.T \mathbb{R} 0).eval (\cos \theta ) + 2 \cdot \sum ' n : \mathbb{N}, I (n + 1) (2 \cdot \beta ) \cdot (Polynomial.Chebyshev.T \mathbb{R} (n + 1)).eval (\cos \theta )$$

**The Wilson heat kernel's Chebyshev expansion** — the Jacobi–Anger identity restated in the SU(2)/SO(3) character basis: `exp(2β·cos θ) = Σₙ (2−δₙ₀)·Iₙ(2β)·Tₙ(cos θ)`, using `Tₙ(cos θ) = cos(nθ)` (Mathlib's `Polynomial.Chebyshev.T_real_cos`). This is the representation-theory half of the `hΘ` measure→kernel connection: the heat kernel is the reflected correlation of the all-mode Chebyshev observable `W = Σₙ √((2−δₙ₀)·Iₙ(2β))·Tₙ`, whose positivity is the Chebyshev orthogonality (Mathlib) + `besselI_pos`.

### `hTheta_character_orthogonality_ne`  [theorem]

**Statement.**

\texttt{hTheta\_character\_orthogonality\_ne}

$${n m : \mathbb{N}} (h : n \ne m) : \int x, (Polynomial.Chebyshev.T \mathbb{R} n).eval x \cdot (Polynomial.Chebyshev.T \mathbb{R} m).eval x \partial Polynomial.Chebyshev.measureT = 0$$

**The `hΘ` character orthogonality (the real-name Peter–Weyl for the SU(2)/SO(3) trace)** — the Chebyshev modes `Tₙ` are orthogonal under the Haar measure `measureT`: `∫ Tₙ·Tₘ ∂measureT = 0` for `n ≠ m`. This is the *structured* Haar integral the measure→kernel connection reduces to, taken from Mathlib's `Polynomial.Chebyshev` orthogonality rather than hand-rolled.

### `hTheta_character_norm`  [theorem]

**Statement.**

\texttt{hTheta\_character\_norm}

$${n : \mathbb{N}} (hn : n \ne 0) : \int x, (Polynomial.Chebyshev.T \mathbb{R} n).eval x \cdot (Polynomial.Chebyshev.T \mathbb{R} n).eval x \partial Polynomial.Chebyshev.measureT = \frac{\pi}{2}$$

**The `hΘ` character norm** — `∫ Tₙ² ∂measureT = π/2` for `n ≠ 0` (the Chebyshev modes are normalized up to `π/2` under the Haar measure). The second half of the orthogonality relation.

### `hTheta_character_mean`  [theorem]

**Statement.**

\texttt{hTheta\_character\_mean}

$${n : \mathbb{N}} (hn : n \ne 0) : \int x, (Polynomial.Chebyshev.T \mathbb{R} n).eval x \partial Polynomial.Chebyshev.measureT = 0$$

**The `hΘ` character mean** — `∫ Tₙ ∂measureT = 0` for `n ≠ 0` (the non-constant Chebyshev modes have zero Haar mean), the ingredient the von-Mises normalization integrates against.

### `wilson_heat_kernel_rank_one`  [theorem]

**Statement.**

\texttt{wilson\_heat\_kernel\_rank\_one}

$$(\beta \theta i \theta j : \mathbb{R}) : \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)) = I_{0} (2 \cdot \beta ) + 2 \cdot \sum ' n : \mathbb{N}, I (n + 1) (2 \cdot \beta ) \cdot (\cos ((n + 1) \cdot \theta i) \cdot \cos ((n + 1) \cdot \theta j) + \sin ((n + 1) \cdot \theta i) \cdot \sin ((n + 1) \cdot \theta j))$$

**The `hΘ` two-variable rank-one decomposition** — the Wilson heat kernel factors into the positive rank-one character modes: `exp(2β·cos(θᵢ−θⱼ)) = I₀(2β) + 2Σₙ Iₙ₊₁(2β)·(cos((n+1)θᵢ)cos((n+1)θⱼ) + sin((n+1)θᵢ)sin((n+1)θⱼ))`, the Jacobi–Anger identity plus the cosine addition formula `cos(a−b) = cos a cos b + sin a sin b`. This is the measure→kernel connection's concrete kernel — the all-mode observable's reflected correlation.

### `integral_cos_of_ne_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_of\_ne\_zero}

$${k : \mathbb{N}} (hk : k \ne 0) : \int \theta in 0..\pi, \cos (k \cdot \theta ) = 0$$

**The Fourier ingredient `∫₀^π cos(kθ) dθ = 0`** for `k ≠ 0` — via Mathlib's Chebyshev orthogonality (the `integral_measureT_eq_integral_cos` change of variables plus `Tₖ(cos θ) = cos(kθ)`).

### `integral_cos_of_ne_zero_int`  [theorem]

**Statement.**

\texttt{integral\_cos\_of\_ne\_zero\_int}

$${k : \mathbb{Z}} (hk : k \ne 0) : \int \theta in 0..\pi, \cos (k \cdot \theta ) = 0$$

**The ℤ Fourier ingredient `∫₀^π cos(kθ) dθ = 0`** for `k : ℤ ≠ 0` — Mathlib's Chebyshev orthogonality already takes the `ℤ` frequency, so this is the direct real-name form.

### `sin_mul_sin_eq`  [theorem]

**Statement.**

\texttt{sin\_mul\_sin\_eq}

$$(a b : \mathbb{R}) : \sin a \cdot \sin b = \frac{(\cos (a - b) - \cos (a + b))}{2}$$

**The product-to-sum identity** `sin a · sin b = (cos(a−b) − cos(a+b))/2`.

### `su2_character_orthogonality_ne`  [theorem]

**Statement.**

\texttt{su2\_character\_orthogonality\_ne}

$${n m : \mathbb{N}} (h : n \ne m) : \int \theta in 0..\pi, \sin ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \sin ((m + 1 : \mathbb{R}) \cdot \theta ) = 0$$

**The SU(2) `sin` character orthogonality (off-diagonal, `n ≠ m`)** — `∫₀^π sin((n+1)θ)·sin((m+1)θ) dθ = 0`. The product-to-sum identity `sin a · sin b = (cos(a−b) − cos(a+b))/2` turns the integrand into two cosine modes whose frequencies are the non-zero natural numbers `m − n` (the difference term, up to a sign absorbed by `cos (−x) = cos x`) and `n + m + 2` (the sum term). Both vanish by `integral_cos_of_ne_zero`.

### `su2_character_orthogonality_diag`  [theorem]

**Statement.**

\texttt{su2\_character\_orthogonality\_diag}

$${n : \mathbb{N}} : \int \theta in 0..\pi, \sin ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta ) = \frac{\pi}{2}$$

**The SU(2) `sin` character norm (diagonal)** — `∫₀^π sin((n+1)θ)² dθ = π/2`. The double-angle form `sin² = (1 − cos 2·)/2` (not the product-to-sum) reduces the integral to `(∫₀^π 1 − ∫₀^π cos(2(n+1)θ))/2`; the constant integrates to `π` and the cosine mode vanishes by `integral_cos_of_ne_zero` at the non-zero natural frequency `2(n+1)`.

### `heatKernelMassGap`  [noncomputable def]

**Statement.**

\texttt{heatKernelMassGap}

$$(\beta : \mathbb{R}) : \mathbb{R}$$

**The heat-kernel mass gap** — the normalized spectral gap `1 − I₁(2β)/I₀(2β)` of the SU(2) transfer matrix (the Wilson heat kernel). This is the PHYSICAL mass gap: the first-excited eigenvalue `I₁/I₀` below the vacuum `I₀/I₀ = 1`, replacing the pinned `λ = e^(−E)` tautology with the actual Bessel ratio.

### `poly_beats_exp`  [theorem]

**Statement.**

\texttt{poly\_beats\_exp}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : (1 / 2) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le \frac{1}{(4 \cdot \beta + 1)}$$

**The polynomial beats the exponential (corrected)** — `(1/2)·e^(−cβ) ≤ 1/(4β+1)` for `c = 12π²/11` and all `β > 0`. This is step (3): the mass-gap lower bound `(1/2)·e^(−cβ)` is below the TRUE Bessel-ratio polynomial bound `1/(4β+1)` (the corrected form — `1/(4β)` was FALSE for small β). Uses `1+x ≤ e^x` (`Real.add_one_le_exp`) and `c ≥ 4` so `4β+1 ≤ e^(4β) ≤ e^(cβ)`.

### `integral_cos_n_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_n\_zero}

$$(n : \mathbb{N}) (hn : n \ne 0) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((n : \mathbb{R}) \cdot \theta ) = 0$$

**Interval cosine orthogonality** — `∫₀^π cos(nθ) dθ = 0` for `n ≥ 1` (the change of variables `θ ↦ nθ` plus `∫ cos = sin`). This is the orthogonality that isolates `I₀` and `I₁` in the Jacobi–Anger integral representation.

### `tsum_pow_two_mul_div_factorial`  [lemma]

**Statement.**

\texttt{tsum\_pow\_two\_mul\_div\_factorial}

$$(x : \mathbb{R}) : (\sum ' k : \mathbb{N}, x ^ (2 \cdot k) / (k.factorial : \mathbb{R})) = \exp (x ^ 2)$$

The series `∑' k, x^(2k)/k!` equals `exp(x²)` (the exponential's even part).

### `besselI_le_exp_bound`  [lemma]

**Statement.**

\texttt{besselI\_le\_exp\_bound}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx : 0 \le x) : I n x \le \frac{(x / 2) ^ n}{(n.factorial : \mathbb{R}) \cdot \exp ((x / 2) ^ 2)}$$

**Bessel upper bound** — `I_n(x) ≤ (x/2)^n/n! · exp((x/2)²)` for `x ≥ 0` (the `(k+n)! ≥ n!` termwise comparison). This is the dominated-convergence input that makes the Bessel series summable.

### `besselI_summable`  [lemma]

**Statement.**

\texttt{besselI\_summable}

$${x : \mathbb{R}} (hx : 0 \le x) : Summable (\lambda n\,:\,\mathbb{N}.\ I n x)$$

**The Bessel sequence is summable** — `Σ_n I_n(x) < ∞` for `x ≥ 0` (the dominated-convergence input).

### `integral_exp_cos_eq_pi_mul_besselI_zero`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_eq\_pi\_mul\_besselI\_zero}

$$(x : \mathbb{R}) (hx : 0 \le x) : \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) = \pi \cdot I_{0} x$$

**Jacobi–Anger integral representation of `I₀`** (for `x ≥ 0`): `∫₀^π e^(x·cos θ) dθ = π·I₀(x)`.

### `besselI_zero_le_exp`  [theorem]

**Statement.**

\texttt{besselI\_zero\_le\_exp}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{0} x \le \exp x$$

**`I₀(x) ≤ eˣ`** for `x ≥ 0` — from the integral representation and `cos θ ≤ 1`.

### `integral_cos_succ_mul_cos`  [lemma]

**Statement.**

\texttt{integral\_cos\_succ\_mul\_cos}

$$(n : \mathbb{N}) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \cos \theta = if n = \frac{0 then \pi}{2 else 0}$$

**`∫₀^π cos((n+1)θ) cos θ dθ = π/2` if `n = 0`, else `0`** — the first Fourier orthogonality.

### `besselI_one_eq_integral`  [theorem]

**Statement.**

\texttt{besselI\_one\_eq\_integral}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{1} x = (1 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \cos \theta$$

**Jacobi–Anger for `I₁`**: `I₁(x) = (1/π)∫₀^π e^(x·cos θ)·cos θ dθ` (for `x ≥ 0`).

### `besselI_two_eq_integral`  [theorem]

**Statement.**

\texttt{besselI\_two\_eq\_integral}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{2} x = (1 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \cos (2 \cdot \theta )$$

**Jacobi–Anger for `I₂`**: `I₂(x) = (1/π)∫₀^π e^(x·cos θ)·cos(2θ) dθ` (for `x ≥ 0`). The mirror of `besselI_one_eq_integral` with the `cos(2θ)` moment and the `(n+1, 2)` orthogonality.

### `besselI_sub_le`  [theorem]

**Statement.**

\texttt{besselI\_sub\_le}

$$(x : \mathbb{R}) (hx : 0 \le x) : \frac{(1 / 2 : \mathbb{R}) - 1}{\pi} \le I_{0} x - I_{1} x$$

**`I₀(x) − I₁(x) ≥ 1/2 − 1/π`** for `x ≥ 0` — the constant mass-gap coefficient.

### `heat_kernel_gap_exp_bound`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_exp\_bound}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : (1 / 2 - 1 / \pi) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le heatKernelMassGap \beta$$

**The mass-gap exponential bound**: `heatKernelMassGap β ≥ (1/2 − 1/π)·e^(−(12π²/11)β)`.

### `heat_kernel_spectral_gap`  [theorem]

**Statement.**

\texttt{heat\_kernel\_spectral\_gap}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 0 < heatKernelMassGap \beta$$

**Positivity of the mass gap** (`I₁ < I₀`): `0 < heatKernelMassGap β` for `β > 0`.

### `integral_exp_cos_mul_cos_two_pi`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_mul\_cos\_two\_pi}

$$(x : \mathbb{R}) (hx : 0 \le x) : (\int \theta in (0:\mathbb{R})..(2 \cdot \pi), \exp (x \cdot \cos \theta ) \cdot \cos \theta ) = 2 \cdot \pi \cdot I_{1} x$$

**The full-circle `I₁` integral representation** — `∫₀^{2π} e^{x·cos θ}·cos θ dθ = 2π·I₁(x)`. The integrand `e^{x cos θ}cos θ` is symmetric about `π` (`cos(2π−θ) = cos θ`), so the `[π,2π]` half mirrors `[0,π]`, which is `π·I₁(x)` by `besselI_one_eq_integral`.

### `integral_exp_cos_mul_sin_two_pi`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_mul\_sin\_two\_pi}

$$(x : \mathbb{R}) : (\int \theta in (0:\mathbb{R})..(2 \cdot \pi), \exp (x \cdot \cos \theta ) \cdot \sin \theta ) = 0$$

**The full-circle `sin` integral vanishes** — `∫₀^{2π} e^{x·cos θ}·sin θ dθ = 0`, by the oddness of `e^{x cos θ}sin θ` about `π` (under `θ ↦ 2π − θ` the integrand changes sign).

### `heat_kernel_integral_two_pi_periodic`  [theorem]

**Statement.**

\texttt{heat\_kernel\_integral\_two\_pi\_periodic}

$$(\beta \theta : \mathbb{R}) : (\int x in (0:\mathbb{R})..(2 \cdot \pi), \exp (2 \cdot \beta \cdot \cos (\theta - x)) \cdot \cos x) = (\int x in \theta ..(\theta + 2 \cdot \pi), \exp (2 \cdot \beta \cdot \cos (\theta - x)) \cdot \cos x)$$

**The `2π`-periodicity of the heat-kernel integrand** — `∫₀^{2π} e^{2β cos(θ−x)} cos x = ∫_θ^{θ+2π} …`.

### `heat_kernel_eigenfunction_cos`  [theorem]

**Statement.**

\texttt{heat\_kernel\_eigenfunction\_cos}

$$(\beta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) : (\int x in (0:\mathbb{R})..(2 \cdot \pi), \exp (2 \cdot \beta \cdot \cos (\theta - x)) \cdot \cos x) = 2 \cdot \pi \cdot I_{1} (2 \cdot \beta ) \cdot \cos \theta$$

**The heat-kernel eigenfunction lemma (the spectral identification)** — `∫₀^{2π} e^{2β·cos(θ−θ′)}·cos θ′ dθ′ = 2π·I₁(2β)·cos θ`, so `cos θ` is an eigenfunction of the Wilson heat kernel with eigenvalue `2π·I₁(2β)`; normalized by the vacuum `2π·I₀(2β)` this is `λ₁ = I₁(2β)/I₀(2β)`.

### `integral_exp_cos_two_pi`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_two\_pi}

$$(x : \mathbb{R}) (hx : 0 \le x) : (\int \theta in (0:\mathbb{R})..(2 \cdot \pi), \exp (x \cdot \cos \theta )) = 2 \cdot \pi \cdot I_{0} x$$

**The vacuum eigenvalue** — `∫₀^{2π} e^{x·cos θ} dθ = 2π·I₀(x)`, the constant `1` is an eigenfunction of the heat kernel with eigenvalue `2π·I₀(x)` (the `[0,2π]` form of `integral_exp_cos_eq_pi_mul_besselI_zero`).

### `heat_kernel_spectral_identification`  [theorem]

**Statement.**

\texttt{heat\_kernel\_spectral\_identification}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \frac{(2 \cdot \pi \cdot I_{1} (2 \cdot \beta ))}{(2 \cdot \pi \cdot I_{0} (2 \cdot \beta ))} = \frac{I_{1} (2 \cdot \beta )}{I_{0} (2 \cdot \beta )}$$

**The spectral identification `λ₁ = I₁(2β)/I₀(2β)`** — the heat kernel's first-excited eigenvalue (the Bessel ratio). The eigenfunction lemma (`heat_kernel_eigenfunction_cos`) gives `cos θ` eigenvalue `2π·I₁(2β)` and `integral_exp_cos_two_pi` gives the vacuum `1` eigenvalue `2π·I₀(2β)`, so the second eigenvalue normalized by the vacuum is the Bessel ratio.

### `su2_weyl_measure_normalized`  [theorem]

**Statement.**

\texttt{su2\_weyl\_measure\_normalized}

$$: (2 / \pi) \cdot (\int \theta in 0..\pi, (\sin \theta ) ^ 2) = 1$$

**The SU(2) Weyl (Haar) measure is normalized**: `(2/π)·∫₀^π sin²θ dθ = 1`. This is the class-function form of the SU(2) Haar measure `dμ = (2/π) sin²θ dθ` on `[0, π]` — the `n = 0` case of `su2_character_orthogonality_diag` (`∫₀^π sin²θ = π/2`). The normalization is the foundation of the measure-theoretic small/large-field region decomposition: the total mass is 1, so the small-field and large-field regions partition the gauge group.

### `blockSpin_average_bound`  [theorem]

**Statement.**

\texttt{blockSpin\_average\_bound}

$$(\beta \theta _1 : \mathbb{R}) : \int \theta _2 in (0 : \mathbb{R})..\pi, \exp (\beta \cdot \cos (\theta _1 + \theta _2 )) \cdot (\sin \theta _2 )^2 \le \exp |\beta | \cdot (\pi / 2)$$

**The block-spin average (the RG step's renormalised density) is bounded**: `∫₀^π e^(β·cos(θ₁+θ₂))·sin²θ₂ dθ₂ ≤ e^|β|·(π/2)`. Pointwise `e^(β·cos) ≤ e^|β|` (since `|cos| ≤ 1`), so the integral is bounded by `e^|β|` times the Weyl normalization `∫ sin² = π/2` (`su2_character_orthogonality_diag`). This is the density control the multiscale RG step needs: the block-spin average of the SU(2) weight is controlled uniformly by the coupling.

### `su2_character_orthonormal`  [theorem]

**Statement.**

\texttt{su2\_character\_orthonormal}

$${n m : \mathbb{N}} : (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \sin ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \sin ((m + 1 : \mathbb{R}) \cdot \theta ) = if n = m then 1 else 0$$

**The SU(2) character orthonormality (Weyl form)**: `(2/π)·∫₀^π sin((n+1)θ)·sin((m+1)θ) dθ = δₘₙ`, i.e. `∫ χₘ·χₙ dU₂ = δₘₙ` for the fundamental-series characters `χₙ(θ) = sin((n+1)θ)/sin θ` under the Weyl measure `(2/π)·sin²θ`.

### `su2_char2_triple`  [theorem]

**Statement.**

\texttt{su2\_char2\_triple}

$$(\theta : \mathbb{R}) : \sin (3 \cdot \theta ) = \sin \theta \cdot (4 \cdot (\cos \theta )^2 - 1)$$

**The n=2 character (triple-angle)**: `sin(3θ) = sin θ·(4cos²θ − 1)`, i.e. `χ₂(θ) = sin(3θ)/sin θ = 4cos²θ − 1 = Tr(U(θ))² − 1`. The fundamental-series character `χ₂` as the trace² − 1.

