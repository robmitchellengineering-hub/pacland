# BesselRecurrence
## Overview: The Bessel recurrence — algebraic heart (first sub-step of `bessel_ratio_mono`)

The modified Bessel functions satisfy `I₀(x) − I₂(x) = (2/x)·I₁(x)`. Its algebraic core is the
factorial identity `1/(k!)² − 1/((k−1)!(k+1)!) = 1/(k!(k+1)!)`, which makes the two series cancel
term-by-term. This file proves the identity and its term-wise corollary — the sub-steps that feed
the derivative `I₁′ = I₀ − I₁/x`, which feeds the monotonicity of `I₁/I₀` (the 1-link SU(2)
spectral gap in the coupling).

### `bessel_factorial_identity`  [lemma]

**Statement.**

\texttt{bessel\_factorial\_identity}

$$(k : \mathbb{N}) (hk : 1 \le k) : \frac{1}{\frac{((k.factorial : \mathbb{R})^2) - 1}{(((k - 1).factorial : \mathbb{R}) \cdot (k + 1).factorial)}} = \frac{1}{((k.factorial : \mathbb{R}) \cdot (k + 1).factorial)}$$

The factorial identity at the heart of the Bessel recurrence: for `k ≥ 1`, `1/(k!)² − 1/((k−1)!(k+1)!) = 1/(k!(k+1)!)`.

### `bessel_term_identity`  [lemma]

**Statement.**

\texttt{bessel\_term\_identity}

$$(k : \mathbb{N}) (hk : 1 \le k) (x : \mathbb{R}) (hx : x \ne 0) : \frac{(x / 2)^(2 \cdot k)}{\frac{((k.factorial : \mathbb{R})^2) - (x / 2)^(2 \cdot k)}{(((k - 1).factorial : \mathbb{R}) \cdot (k + 1).factorial)}} = (2 / x) \cdot ((x / 2)^(2 \cdot k + 1) / ((k.factorial : \mathbb{R}) \cdot (k + 1).factorial))$$

The term-wise identity that telescopes the Bessel recurrence: for `k ≥ 1` and `x ≠ 0`, `(x/2)^{2k}/(k!)² − (x/2)^{2k}/((k−1)!(k+1)!) = (2/x)·(x/2)^{2k+1}/(k!(k+1)!)`.

### `bessel_telescope_sum`  [lemma]

**Statement.**

\texttt{bessel\_telescope\_sum}

$$(N : \mathbb{N}) (x : \mathbb{R}) (hx : x \ne 0) : Finset.sum (Finset.range N) (\lambda k.\ (x / 2) ^ (2 \cdot (k + 1)) / (((k + 1).factorial : \mathbb{R})^2) - (x / 2) ^ (2 \cdot k + 2) / ((k.factorial : \mathbb{R}) \cdot (k + 2).factorial)) = (2 / x) \cdot Finset.sum (Finset.range N) (\lambda k.\ (x / 2) ^ (2 \cdot (k + 1) + 1) / (((k + 1).factorial : \mathbb{R}) \cdot ((k + 1) + 1).factorial))$$

**The telescoping sum** of the Bessel recurrence: the partial sums telescope term-by-term, `Σ_{k<N} (A_{k+1} − B_k) = (2/x)·Σ_{k<N} C_{k+1}`, where each term is `bessel_term_identity`. This is the sum-level identity that the finite recurrence `S₀ − S₂ = (2/x)·S₁ − E_N` assembles from.

### `besselPartial`  [def]

**Statement.**

\texttt{besselPartial}

$$(n N : \mathbb{N}) (x : \mathbb{R}) : \mathbb{R}$$

The partial sum of the modified Bessel series: `S_n(N, x) = Σ_{k=0}^N (x/2)^{2k+n}/(k!(k+n)!)`.

### `bessel_recurrence_partial`  [lemma]

**Statement.**

\texttt{bessel\_recurrence\_partial}

$$(N : \mathbb{N}) (x : \mathbb{R}) (hx : x \ne 0) : besselPartial 0 N x - besselPartial 2 N x = \frac{(2 / x) \cdot besselPartial 1 N x - (x / 2)^(2 \cdot N + 2)}{((N.factorial : \mathbb{R}) \cdot (N + 2).factorial)}$$

**The finite Bessel recurrence**: `S₀(N) − S₂(N) = (2/x)·S₁(N) − (x/2)^{2N+2}/(N!(N+2)!)`. The error term vanishes as N → ∞, giving `I₀ − I₂ = (2/x)·I₁`.

### `besselPartial_tendsto`  [lemma]

**Statement.**

\texttt{besselPartial\_tendsto}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx : 0 \le x) : Filter.Tendsto (\lambda N\,:\,\mathbb{N}.\ besselPartial n N x) Filter.atTop (nhds (I n x))$$

The partial sums `besselPartial n N x` converge to the full Bessel function `besselI n x` (for `x ≥ 0`, where the series is summable). This is the N → ∞ step that turns the finite recurrence into the full recurrence.

### `bessel_recurrence`  [lemma]

**Statement.**

\texttt{bessel\_recurrence}

$${x : \mathbb{R}} (hx : 0 < x) : I_{0} x - I_{2} x = (2 / x) \cdot I_{1} x$$

**The full Bessel recurrence**: `I₀(x) − I₂(x) = (2/x)·I₁(x)` for `x > 0`. This is the N → ∞ limit of the finite recurrence `bessel_recurrence_partial`.

### `besselI2_lt_besselI0`  [lemma]

**Statement.**

\texttt{besselI2\_lt\_besselI0}

$${x : \mathbb{R}} (hx : 0 < x) : I_{2} x < I_{0} x$$

**The modified Bessel functions are decreasing in order** (the ν = 1 case): `I₂(x) < I₀(x)` for `x > 0`. Direct from the recurrence `I₀ − I₂ = (2/x)·I₁` and the positivity of `I₁`. This is the non-triviality of the spectral gap: the next-to-leading eigenvalue `I₂` is strictly below the leading `I₀`.

### `besselPartial_hasDerivAt`  [lemma]

**Statement.**

\texttt{besselPartial\_hasDerivAt}

$$(n N : \mathbb{N}) (x : \mathbb{R}) : HasDerivAt (\lambda y.\ besselPartial n N y) (\sum k \in Finset.range (N + 1), (2 \cdot k + n : \mathbb{R}) \cdot (x / 2)^(2 \cdot k + n - 1) \cdot (1 / 2) / ((k.factorial : \mathbb{R}) \cdot (k + n).factorial)) x$$

The derivative of the finite partial sum `besselPartial n N` at `x` — the term-by-term derivative of the finite polynomial (derivative written with `(1/2)` last to match `HasDerivAt.pow`). This is the finite step toward the derivative recurrence `I₀′ = I₁`, feeding the small-field activity bound.

### `besselI1_lt_besselI0_of_le_two`  [lemma]

**Statement.**

\texttt{besselI1\_lt\_besselI0\_of\_le\_two}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) (h\beta le : \beta \le 2) : I_{1} \beta < I_{0} \beta$$

**The order monotonicity for strong coupling**: `I₁ < I₀` when `β ≤ 2`. From `I₀ = I₂ + (2/β)I₁` (the recurrence), `I₀ − I₁ = I₂ + (2/β − 1)I₁`, and for `β ≤ 2` the coefficient `2/β − 1 ≥ 0`, so the difference is `≥ I₂ > 0`. Hence `I₁/I₀ < 1` and `E[z] = 1 − I₁/I₀ > 0` at strong coupling. The weak-coupling (β > 2) half needs the Bessel asymptotics (the open Clay step).

### `su2_weyl_integral_heat_kernel`  [theorem]

**Statement.**

\texttt{su2\_weyl\_integral\_heat\_kernel}

$$(x : \mathbb{R}) (hx : 0 < x) : \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot (\sin \theta )^2 = \frac{\pi \cdot I_{1} x}{x}$$

**The SU(2) Weyl integral of the heat kernel**: `∫₀^π e^(x·cos θ)·sin²θ dθ = π·I₁(x)/x` (for `x > 0`). This is the RG step's core identity — the block-spin average of the SU(2) weight at the trivial connection. Derivation: `sin²θ = (1 − cos 2θ)/2`, so the integral is `(1/2)(∫ e^(x·cos) − ∫ e^(x·cos)·cos 2θ) = (1/2)(π·I₀ − π·I₂)` (`integral_exp_cos_eq_pi_mul_besselI_zero`, `besselI_two_eq_integral`), and the recurrence `I₀ − I₂ = 2I₁/x` gives `π·I₁/x`.

### `blockSpin_partition_ge_one`  [theorem]

**Statement.**

\texttt{blockSpin\_partition\_ge\_one}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 1 \le \frac{2 \cdot I_{1} \beta}{\beta}$$

**The RG step's partition function is bounded below by `1`**: `1 ≤ 2·I₁(β)/β` for `β > 0`. The block-spin average at the trivial connection is `π·I₁(β)/β` (`su2_weyl_integral_heat_kernel`), and its normalization by the Weyl measure `π/2` gives the RG step's partition function `2·I₁(β)/β`, which is `≥ 1` by the leading-term bound `β/2 ≤ I₁(β)` (`besselI_one_ge_half_mul`). So the block-spin RG step does not shrink the measure below unit mass.

### `su2_cos_two_moment`  [theorem]

**Statement.**

\texttt{su2\_cos\_two\_moment}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos (2 \cdot \theta ) \cdot (\sin \theta )^2 = -(\pi / 4)$$

**The `cos(2θ)` Weyl moment**: `∫₀^π cos(2θ)·sin²θ dθ = −π/4`. Building block of the block-spin average's character convolution: `sin²θ = (1 − cos 2θ)/2` makes the moment `(1/2)(∫ cos 2θ − ∫ cos² 2θ) = (1/2)(0 − π/2)`.

### `integral_sin_nat`  [theorem]

**Statement.**

\texttt{integral\_sin\_nat}

$${n : \mathbb{N}} (hn : n \ne 0) : \int \theta in (0 : \mathbb{R})..\pi, \sin ((n : \mathbb{R}) \cdot \theta ) = \frac{(1 - (-1 : \mathbb{R}) ^ n)}{n}$$

**The basic sine integral**: `∫₀^π sin(n·θ) dθ = (1 − (−1)ⁿ)/n` for `n ≠ 0`. The antiderivative of `sin(n·θ)` is `−cos(n·θ)/n` (the chain rule), so the FTC gives `(cos 0 − cos(nπ))/n = (1 − (−1)ⁿ)/n`. Building block for the odd sine Weyl moments.

### `su2_sin_odd_moment`  [theorem]

**Statement.**

\texttt{su2\_sin\_odd\_moment}

$${m : \mathbb{N}} (hm : 1 \le m) : \int \theta in (0 : \mathbb{R})..\pi, \sin ((2 \cdot m + 1 : \mathbb{R}) \cdot \theta ) \cdot (\sin \theta )^2 = \frac{-4}{((2 \cdot m + 1 : \mathbb{R}) \cdot (2 \cdot m + 3) \cdot (2 \cdot m - 1))}$$

**The odd sine Weyl moment**: `∫₀^π sin((2m+1)θ)·sin²θ dθ = −4/((2m+1)(2m+3)(2m−1))` for `m ≥ 1`. Building block of the block-spin average's character convolution: `sin² = (1 − cos 2θ)/2` and the product-to-sum `sin·cos 2θ = (sin((2m+3)θ) + sin((2m−1)θ))/2` reduce it to the basic sine integrals (`integral_sin_nat`).

### `su2_cos_moment_ne_two`  [theorem]

**Statement.**

\texttt{su2\_cos\_moment\_ne\_two}

$${n : \mathbb{N}} (hn : n \ne 0) (hn2 : n \ne 2) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((n : \mathbb{R}) \cdot \theta ) \cdot (\sin \theta )^2 = 0$$

**The `cos(nθ)` Weyl moment vanishes for `n ≠ 0, 2`**: `∫₀^π cos(nθ)·sin²θ dθ = 0`. With `su2_cos_two_moment` (the `n = 2` value `−π/4`), this isolates the only nonzero cos moment — the block-spin average's character convolution has a single cosine term `−(π/2)·I₂(β)·cos(2θ₁)`.

### `integral_cos_succ_mul_cos_two_shift`  [theorem]

**Statement.**

\texttt{integral\_cos\_succ\_mul\_cos\_two\_shift}

$$(n : \mathbb{N}) (\theta _2 : \mathbb{R}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \cos ((n + 1 : \mathbb{R}) \cdot (\theta _1 + \theta _2 )) \cdot \cos (2 \cdot \theta _1 ) = \cos ((n + 1 : \mathbb{R}) \cdot \theta _2 ) \cdot (if n = 1 then \pi / 2 else 0) - \sin ((n + 1 : \mathbb{R}) \cdot \theta _2 ) \cdot ((1 - (-1 : \mathbb{R}) ^ (n + 3)) / (2 \cdot (n + 3)) + (1 - (-1 : \mathbb{R}) ^ (n - 1)) / (2 \cdot (n - 1)))$$

**The shifted `cos(2θ₁)` projection of a cosine mode**: `∫₀^π cos((n+1)(θ₁+θ₂))·cos(2θ₁) dθ₁ = cos((n+1)θ₂)·(π/2 if n=1 else 0) − sin((n+1)θ₂)·(1/(2(n+3))·(1−(−1)^{n+3}) + 1/(2(n−1))·(1−(−1)^{n−1}))`. The addition formula + `integral_cos_succ_mul_cos_two` (the cos part) + the product-to-sum + `integral_sin_nat` (the sin part). This is the termwise-integration primitive for the block-spin average's cosine projection.

### `bessel_factorial_identity_general`  [theorem]

**Statement.**

\texttt{bessel\_factorial\_identity\_general}

$$(k n : \mathbb{N}) (hk : 1 \le k) : \frac{1}{\frac{((k.factorial : \mathbb{R}) \cdot (k + n).factorial) - 1}{(((k - 1).factorial : \mathbb{R}) \cdot (k + n + 1).factorial)}} = \frac{(n + 1 : \mathbb{R})}{((k.factorial : \mathbb{R}) \cdot (k + n + 1).factorial)}$$

**The general Bessel factorial identity**: `1/(k!(k+n)!) − 1/((k−1)!(k+n+1)!) = (n+1)/(k!(k+n+1)!)`. The coefficient identity behind the general recurrence `Iₙ − Iₙ₊₂ = 2(n+1)Iₙ₊₁/x`.

### `bessel_recurrence_general`  [theorem]

**Statement.**

\texttt{bessel\_recurrence\_general}

$${n : \mathbb{N}} {x : \mathbb{R}} (hx : 0 < x) : I n x - I (n + 2) x = (2 \cdot (n + 1 : \mathbb{R}) / x) \cdot I (n + 1) x$$

**The general Bessel recurrence**: `Iₙ(x) − Iₙ₊₂(x) = (2(n+1)/x)·Iₙ₊₁(x)` for `x > 0`. The general `I_{ν−1} − I_{ν+1} = (2ν/x)I_ν` at `ν = n+1`, via the coefficient identity `bessel_factorial_identity_general`. This is the key identity for the SU(2) Weyl character formula.

### `integral_cos_succ_mul_cos_n`  [theorem]

**Statement.**

\texttt{integral\_cos\_succ\_mul\_cos\_n}

$$(k n : \mathbb{N}) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((k + 1 : \mathbb{R}) \cdot \theta ) \cdot \cos ((n : \mathbb{R}) \cdot \theta ) = (if k + 1 = n then \pi / 2 else 0)$$

**The general cosine orthogonality**: `∫₀^π cos((k+1)θ)·cos(nθ) dθ = π/2 if `k+1 = n` else 0`. The product-to-sum `cos·cos = (cos(sum) + cos(diff))/2` with `integral_cos_of_ne_zero_int` (the signed difference). This is the primitive for the general Jacobi–Anger moment `∫ e^(x·cos)·cos(n·) = π·Iₙ` and the Weyl character formula.

### `besselI_eq_integral_general`  [theorem]

**Statement.**

\texttt{besselI\_eq\_integral\_general}

$${n : \mathbb{N}} (x : \mathbb{R}) (hx : 0 \le x) (hn : 1 \le n) : I n x = (1 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \cos ((n : \mathbb{R}) \cdot \theta )$$

**The general Jacobi–Anger moment**: `besselI n x = (1/π)·∫₀^π e^(x·cos θ)·cos(nθ) dθ` for `n ≥ 1`. Mirrors `besselI_two_eq_integral` with `cos(nθ)` and the general orthogonality `integral_cos_succ_mul_cos_n`: the Jacobi–Anger expansion termwise-integrated against `cos(nθ)` leaves only the `k+1 = n` term (`tsum_eq_single (n−1)`), giving `π·Iₙ`. This is the moment identity that assembles the SU(2) Weyl character formula.

### `weyl_character_coefficient`  [theorem]

**Statement.**

\texttt{weyl\_character\_coefficient}

$${n : \mathbb{N}} (x : \mathbb{R}) (hx : 0 < x) (hn : 1 \le n) : (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \sin \theta \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta ) = \frac{2 \cdot (n + 1 : \mathbb{R}) \cdot I (n + 1) x}{x}$$

**The SU(2) Weyl character coefficient**: `(2/π)·∫₀^π e^(x·cos θ)·sin θ·sin((n+1)θ) dθ = 2(n+1)·Iₙ₊₁(x)/x`. The coefficient `cₙ` of the Weyl character formula `e^(x·cos θ)·sin θ = Σ cₙ·sin((n+1)θ)`: `sin θ·sin((n+1)θ) = (cos(nθ) − cos((n+2)θ))/2` + the general Jacobi–Anger moment (`besselI_eq_integral_general`) give `cₙ = Iₙ − Iₙ₊₂`, and `bessel_recurrence_general` turns this into `2(n+1)Iₙ₊₁/x`. This is the clean coupling-advance identity.

### `besselI_mul_succ_summable`  [theorem]

**Statement.**

\texttt{besselI\_mul\_succ\_summable}

$$(x : \mathbb{R}) (hx : 0 \le x) : Summable (\lambda n\,:\,\mathbb{N}.\ (n + 1 : \mathbb{R}) \cdot I (n + 1) x)$$

**The derivative series is summable**: `Summable (fun n => (n+1)·Iₙ₊₁(x))` for `x ≥ 0`. From the recurrence `(n+1)Iₙ₊₁ = (x/2)(Iₙ − Iₙ₊₂) ≤ (x/2)Iₙ` (since `Iₙ₊₂ ≥ 0`), so it is dominated by `(x/2)·Σ Iₙ`, which is summable (`besselI_summable`). This is the summability hypothesis of `hasDerivAt_tsum` — the key input for the Weyl character formula's termwise differentiation.

### `weyl_character_formula`  [theorem]

**Statement.**

\texttt{weyl\_character\_formula}

$$(x : \mathbb{R}) (hx : 0 < x) (\theta : \mathbb{R}) : \exp (x \cdot \cos \theta ) \cdot \sin \theta = \sum ' n : \mathbb{N}, (2 \cdot (n + 1 : \mathbb{R}) / x) \cdot I (n + 1) x \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta )$$

**The SU(2) Weyl character formula**: `e^(x·cos θ)·sin θ = Σₙ 2(n+1)Iₙ₊₁(x)/x · sin((n+1)θ)`. Termwise differentiation of the Jacobi–Anger expansion (`hasDerivAt_tsum` with `besselI_mul_succ_summable`) gives `−x·sin θ·e^(x·cos θ) = −2·Σ (n+1)Iₙ₊₁·sin((n+1)θ)`, so `sin θ·e^(x·cos θ) = (2/x)·Σ (n+1)Iₙ₊₁·sin((n+1)θ)`. This is the symmetric (class-function) character expansion of the SU(2) heat kernel — the block-spin average's clean coupling-advance identity.

### `su2_char_conv_one`  [theorem]

**Statement.**

\texttt{su2\_char\_conv\_one}

$$(\theta _A \theta _B : \mathbb{R}) : \int \theta _2 in (0 : \mathbb{R})..\pi, \cos (\theta _A + \theta _2 ) \cdot \cos (\theta _B + \theta _2 ) \cdot (\sin \theta _2 )^2 = (\pi / 4) \cdot \cos (\theta _A - \theta _B) - (\pi / 8) \cdot \cos (\theta _A + \theta _B)$$

**The torus-diagonal n=1 SU(2) character convolution**: `∫₀^π cos(θ_A+θ₂)·cos(θ_B+θ₂)·sin²θ₂ dθ₂ = (π/4)·cos(θ_A−θ_B) − (π/8)·cos(θ_A+θ_B)`. This is the single-link building block of the two-plaquette block-spin integration (the odd link's `cos` appears in two plaquettes); the `cos(θ_A+θ_B)` term is the torus-diagonal artifact that the full SU(2) φ-integration cancels.

### `cos_phi_orthogonality`  [theorem]

**Statement.**

\texttt{cos\_phi\_orthogonality}

$$(\varphi _A \varphi _B : \mathbb{R}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\varphi - \varphi _A) \cdot \cos (\varphi - \varphi _B) = \pi \cdot \cos (\varphi _A - \varphi _B)$$

**The φ-angle cosine orthogonality**: `∫₀^{2π} cos(φ−φ_A)·cos(φ−φ_B) dφ = π·cos(φ_A−φ_B)`. The product-to-sum `cos·cos = (cos(φ_A−φ_B) + cos(2φ−φ_A−φ_B))/2`, the constant integrates to `2π·cos(φ_A−φ_B)` and the full-period cosine vanishes. This is the φ-integration primitive for the full SU(2) character convolution (which cancels the torus-diagonal artifact).

### `su2_pseudoreality_scalar`  [theorem]

**Statement.**

\texttt{su2\_pseudoreality\_scalar}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \cos (2 \cdot \theta ) \cdot (\sin \theta )^2 = -(1 / 2)$$

**The SU(2) pseudoreality scalar**: `(2/π)·∫₀^π cos(2θ)·sin²θ dθ = −1/2`. This is the coefficient of the SU(2) identity `∫ V² dV = −I/2` (the fundamental rep's pseudoreality), since `Tr(V²) = 2cos(2θ)` and `∫ Tr(V²) dV = (2/π)∫ 2cos(2θ)sin²θ = −1`. The key ingredient for the n=1 character convolution `∫ χ₁(U₂A)χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2`.

### `su2_trace_sq_weyl_eq_neg_one`  [theorem]

**Statement.**

\texttt{su2\_trace\_sq\_weyl\_eq\_neg\_one}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, (2 \cdot \cos (2 \cdot \theta )) \cdot (\sin \theta )^2 = -1$$

**The trace form of the SU(2) pseudoreality**: `∫ Tr(V²) dV = −1` — the normalized Weyl integral of `Tr(V²) = 2cos(2θ)` is `(2/π)·2·∫₀^π cos(2θ)sin²θ = −1`. The scalar half of `∫ V² dV = −I/2` (the Schur lemma then gives the matrix form from this trace).

### `su2_trace_weyl_eq_zero`  [theorem]

**Statement.**

\texttt{su2\_trace\_weyl\_eq\_zero}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \cos \theta \cdot (\sin \theta )^2 = 0$$

**The scalar `∫ Tr(U₂) = 0`** (the `∫ U₂ dU₂ = 0` orthogonality's trace form): `(2/π)·∫₀^π cos θ·sin²θ = 0`. `Tr(U₂) = 2cos θ`, and the `cos θ` Weyl moment vanishes (`su2_cos_moment_ne_two n=1`). The scalar half of the Haar orthogonality `∫ U₂ dU₂ = 0` (the Schur lemma then gives the matrix form).

### `su2_cos_sq_weyl_moment`  [theorem]

**Statement.**

\texttt{su2\_cos\_sq\_weyl\_moment}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^2 = \frac{1}{4}$$

**The S³ moment `∫ x₀² = 1/4` in the Weyl form**: `(2/π)·∫₀^π cos²θ·sin²θ dθ = 1/4`. Via the product-to-sum `cos²·sin² = (1−cos(4θ))/8` and `∫ cos(4θ) = 0`. The key S³ moment that (with `∫ x₀xᵢ = 0`) gives the matrix pseudoreality `∫ V² dV = −I/2`.

### `integral_cos_full_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_full\_period\_zero}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \varphi = 0$$

**The full-period cosine integral**: `∫₀^{2π} cos φ dφ = 0` (the φ-integration primitive for the S³ odd moment `∫ x₀xᵢ = 0`, which kills the trace-zero part of the quaternion square).

### `integral_sin_full_period_zero`  [theorem]

**Statement.**

\texttt{integral\_sin\_full\_period\_zero}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \sin \varphi = 0$$

**The full-period sine integral**: `∫₀^{2π} sin φ dφ = 0` (the φ-integration primitive for the S³ odd moment `∫ x₀xᵢ = 0`).

### `integral_cos_mul_sin_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_mul\_sin\_zero}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos \theta \cdot \sin \theta = 0$$

**The θ₂ odd moment**: `∫₀^π cos θ·sin θ dθ = 0` (the odd-function FTC `[sin²θ/2]₀^π`). The θ₂-direction primitive for the S³ odd moment `∫ x₀xᵢ = 0` (which kills the trace-zero part `2ix₀(x⃗·σ⃗)` of the quaternion square).

### `su2_sq_scalar_weyl`  [theorem]

**Statement.**

\texttt{su2\_sq\_scalar\_weyl}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, ((\cos \theta )^2 - (\sin \theta )^2) \cdot (\sin \theta )^2 = -(1 / 2)$$

**The scalar part of the pseudoreality**: `(2/π)·∫₀^π (cos²θ − sin²θ)·sin²θ dθ = −1/2` — the Weyl integral of the quaternion square's scalar coefficient `x₀²−|x⃗|² = cos²θ−sin²θ = cos(2θ)`. This is the scalar coefficient of `∫ V² dV = −I/2` (the trace-zero part integrates to zero via the odd moments).

### `integral_sin_eq_two`  [theorem]

**Statement.**

\texttt{integral\_sin\_eq\_two}

$$: \int \theta in (0 : \mathbb{R})..\pi, \sin \theta = 2$$

**The S² area factor**: `∫₀^π sin θ dθ = 2` — the θ₂-direction normalization in the S³ spherical-coordinate round measure `dV = (2/π)·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ`.

### `su2_direction_moment_u1`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_u1}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta in (0 : \mathbb{R})..\pi, \cos \theta \cdot \sin \theta = 0$$

**The S² direction moment `∫ u₁ = 0`**: the u₁ = cos θ₂ direction function integrates to zero over S² (the θ₂ odd moment `∫ cos θ·sin θ = 0`, times the φ-period). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`.

### `su2_direction_moment_u2`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_u2}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^2 \cdot \cos \varphi = 0$$

**The S² direction moment `∫ u₂ = 0`**: the u₂ = sin θ₂·cos φ direction function integrates to zero (the full-period cos φ). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`.

### `su2_direction_moment_u3`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_u3}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^2 \cdot \sin \varphi = 0$$

**The S² direction moment `∫ u₃ = 0`**: the u₃ = sin θ₂·sin φ direction function integrates to zero (the full-period sin φ). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`.

### `su2_sq_scalar_nested`  [theorem]

**Statement.**

\texttt{su2\_sq\_scalar\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((\cos \theta _1 )^2 - (\sin \theta _1 )^2) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -\pi ^ 2$$

**The scalar part of the pseudoreality (nested)**: `∫₀^π∫₀^π∫₀^{2π} (cos²θ₁−sin²θ₁)·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ = −π²`. The θ₁ Weyl moment `−π/4` (`su2_sq_scalar_weyl`) × the θ₂ factor `2` (`integral_sin_eq_two`) × the φ factor `2π`. The scalar coefficient of the unnormalized matrix pseudoreality `∫ V² = −π²·I` (normalized: `−I/2`).

### `su2_odd_moment_u1_nested`  [theorem]

**Statement.**

\texttt{su2\_odd\_moment\_u1\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \sin \theta _1 \cdot \cos \theta _2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace-zero odd moment (u₁, nested)**: `∫∫∫ cos θ₁·sin θ₁·cos θ₂·sin²θ₁·sin θ₂ = 0` — the θ₂ odd moment kills the u₁ direction of the quaternion square's trace-zero part.

### `su2_odd_moment_u2_nested`  [theorem]

**Statement.**

\texttt{su2\_odd\_moment\_u2\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace-zero odd moment (u₂, nested)**: `∫∫∫ cos θ₁·sin θ₁·sin θ₂·cos φ·sin²θ₁·sin θ₂ = 0` — the full-period cos φ kills the u₂ direction.

### `su2_odd_moment_u3_nested`  [theorem]

**Statement.**

\texttt{su2\_odd\_moment\_u3\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace-zero odd moment (u₃, nested)**: `∫∫∫ cos θ₁·sin θ₁·sin θ₂·sin φ·sin²θ₁·sin θ₂ = 0` — the full-period sin φ kills the u₃ direction.

### `integral_add_const_sin_period`  [theorem]

**Statement.**

\texttt{integral\_add\_const\_sin\_period}

$$(A B : \mathbb{C}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (A + B \cdot (\sin \varphi : \mathbb{C})) = A \cdot (2 \cdot \pi : \mathbb{C})$$

**The φ-period helper**: `∫₀^{2π} (A + B·sin φ) dφ = A·2π` for constants `A B : ℂ` (the sin term's full-period integral vanishes). The clean φ-level linearity for the matrix pseudoreality's entry integral.

### `su2_sphere_sq_entry_00_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_00\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 0 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -(\pi ^ 2 : \mathbb{C})$$

**The matrix pseudoreality's `(0,0)` entry**: `∫∫∫ (V²)₀₀·sin²θ₁·sin θ₂ = −π²`. The trace-zero u₃ term's φ-integral vanishes (`integral_add_const_sin_period`), leaving the scalar coefficient (`su2_sq_scalar_nested`).

### `integral_add_const_cos_period`  [theorem]

**Statement.**

\texttt{integral\_add\_const\_cos\_period}

$$(A B : \mathbb{C}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (A + B \cdot (\cos \varphi : \mathbb{C})) = A \cdot (2 \cdot \pi : \mathbb{C})$$

**The φ-period helper (cosine)**: `∫₀^{2π} (A + B·cos φ) dφ = A·2π` for `A B : ℂ`.

### `su2_sphere_sq_entry_11_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_11\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 1 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -(\pi ^ 2 : \mathbb{C})$$

**The matrix pseudoreality's `(1,1)` entry**: `∫∫∫ (V²)₁₁·sin²θ₁·sin θ₂ = −π²` (symmetric to the `(0,0)` entry).

### `su2_sphere_sq_entry_01_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_01\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 1 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The matrix pseudoreality's `(0,1)` entry**: `∫∫∫ (V²)₀₁·sin²θ₁·sin θ₂ = 0` (the `cos φ` full-period and the `cos θ₂·sin θ₂` odd moment both vanish).

### `su2_sphere_sq_entry_10_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_10\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 0 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The matrix pseudoreality's `(1,0)` entry**: `∫∫∫ (V²)₁₀·sin²θ₁·sin θ₂ = 0` (symmetric to `(0,1)`).

### `su2_sphere_sq_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_integral}

$$: (\int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2SphereQuaternion \theta _1 \theta _2 \varphi )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 ) = -(\pi ^ 2 : \mathbb{C}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The SU(2) matrix pseudoreality (unnormalized)**: `∫∫∫ V²·sin²θ₁·sin θ₂ = −π²·I`. Since the normalized round measure is `(1/(2π²))·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ`, this is `∫ V² dV = −I/2`. All four entries assembled.

### `integral_cos_sq_sin`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot \sin \theta = \frac{2}{3}$$

**The direction moment `∫ cos²θ·sin θ = 2/3`**: the θ₂-integral for the S³ direction moment `∫ x₁² = 1/4` (FTC `[−cos³θ/3]₀^π`).

### `integral_sin_four`  [theorem]

**Statement.**

\texttt{integral\_sin\_four}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^4 = \frac{3 \cdot \pi}{8}$$

**The θ₁ moment `∫ sin⁴θ = 3π/8`**: the θ₁-integral for the S³ direction moment (via `sin² = (1−cos 2θ)/2`).

### `su2_direction_moment_x1_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_sq}

$$: (1 / (2 \cdot \pi ^ 2)) \cdot \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^2 \cdot (\cos \theta _2 )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{1}{4}$$

**The S³ direction moment `∫ x₁² = 1/4`**: the normalized S³ round-measure integral of `x₁² = sin²θ₁·cos²θ₂`. Via the product-separable Fubini: `(1/(2π²))·2π·(2/3)·(3π/8) = 1/4`. The diagonal direction moment for the general pseudoreality `∫U₂BU₂ = (B−Tr(B)I)/2`.

### `su2_direction_moment_x1x2_zero`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1x2\_zero}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot \cos \theta _2 \cdot (\sin \theta _2 )^2 \cdot \cos \varphi = 0$$

**The off-diagonal direction moments `∫ x₁x₂ = ∫ x₁x₃ = ∫ x₂x₃ = 0`**: the full-period cos/sin φ kills the cross-coordinate products. The off-diagonal half of `∫xᵢxⱼ = δᵢⱼ/4`.

### `su2_trace_conj_integral`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_integral}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -(\pi ^ 2 : \mathbb{C}) \cdot Matrix.trace B$$

**The trace form of the general pseudoreality (unnormalized)**: `∫∫∫ Tr(V·B·V)·sin²θ₁·sin θ₂ = −π²·Tr(B)`. The scalar coefficient `−π²·Tr(B)` (`su2_sq_scalar_nested`) plus the odd `2i·x₀·Tr(X·B)` terms (`0` via the direction moments). Normalized by `(1/(2π²))` this is `∫Tr(U₂BU₂) dU₂ = −Tr(B)/2`.

### `su2_x0_sq_nested`  [theorem]

**Statement.**

\texttt{su2\_x0\_sq\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{2}$$

**The unnormalized `∫x₀²` nested moment**: `∫∫∫ cos²θ₁·sin²θ₁·sin θ₂ = π²/2` (the φ factor `2π`, the θ₂ factor `2`, the θ₁ factor `π/8`). The scalar coefficient for the general pseudoreality `∫U₂BU₂ = (B−Tr(B)I)/2`.

### `su2_x0_sq_matrix`  [theorem]

**Statement.**

\texttt{su2\_x0\_sq\_matrix}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((\cos \theta _1 )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 ) • B = (\pi ^ 2 / 2) • B$$

**The scalar coefficient matrix integral**: `∫∫∫ x₀²·B·sin²θ₁·sin θ₂ = (π²/2)·B` (pull the constant matrix `B` out, use `su2_x0_sq_nested`).

### `su2_odd_conj_matrix`  [theorem]

**Statement.**

\texttt{su2\_odd\_conj\_matrix}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Complex.I • (\cos \theta _1 : \mathbb{C}) • (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B + B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ])) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The odd (anti-commutator) matrix integral**: `∫∫∫ i·x₀·(X·B + B·X)·sin²θ₁·sin θ₂ = 0` — the three odd direction moments `∫x₀xₐ = 0` kill it.

### `integral_cos_two_full_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_two\_full\_period\_zero}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos (2 \cdot \varphi ) = 0$$

`∫₀^{2π} cos (2·φ) = 0` (full-period).

### `integral_sin_cube`  [theorem]

**Statement.**

\texttt{integral\_sin\_cube}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^3 = \frac{4}{3}$$

`∫₀^π sin³θ = 4/3` (via `sin³ = sin·(1−cos²)`).

### `integral_cos_sq_full`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_full}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \varphi )^2 = \pi$$

`∫₀^{2π} cos²φ = π` (via `cos² = (1 + cos 2φ)/2`).

### `integral_sin_sq_full`  [theorem]

**Statement.**

\texttt{integral\_sin\_sq\_full}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \varphi )^2 = \pi$$

`∫₀^{2π} sin²φ = π` (via `sin² = (1 − cos 2φ)/2`).

### `su2_direction_moment_x1_sq_unnorm`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_sq\_unnorm}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot (\cos \theta _2 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{2}$$

**The unnormalized diagonal direction moments**: `∫∫∫ x₁²·sin²θ₁·sin θ₂ = π²/2` (the θ₁·θ₂·φ product).

### `su2_direction_moment_x2_sq_unnorm`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x2\_sq\_unnorm}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\cos \varphi )^2 = \frac{\pi ^ 2}{2}$$

**The unnormalized diagonal direction moment**: `∫∫∫ x₂²·sin²θ₁·sin θ₂ = π²/2`.

### `su2_direction_moment_x3_sq_unnorm`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x3\_sq\_unnorm}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\sin \varphi )^2 = \frac{\pi ^ 2}{2}$$

**The unnormalized diagonal direction moment**: `∫∫∫ x₃²·sin²θ₁·sin θ₂ = π²/2`.

### `su2_xbx_matrix`  [theorem]

**Statement.**

\texttt{su2\_xbx\_matrix}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 2) • (su2Pauli1 \cdot B \cdot su2Pauli1 + su2Pauli2 \cdot B \cdot su2Pauli2 + su2Pauli3 \cdot B \cdot su2Pauli3)$$

**The X·B·X direction-moment integral**: `∫∫∫ (X·B·X)·sin²θ₁·sin θ₂ = (π²/2)·Σₐ σₐ·B·σₐ` (the diagonal direction moments `∫xₐ² = π²/2` survive; the off-diagonal `∫xₐxᵦ = 0` vanish).

### `su2_conj_integral`  [theorem]

**Statement.**

\texttt{su2\_conj\_integral}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}))$$

**The full general pseudoreality (unnormalized)**: `∫∫∫ V·B·V·sin²θ₁·sin θ₂ = π²·(B − Tr(B)·I)`. Assembles `su2_conj_generic` + the three matrix integrals (`su2_x0_sq_matrix`, `su2_odd_conj_matrix`, `su2_xbx_matrix`) + the Pauli conjugation sum. Normalized by `(1/(2π²))` this is `∫U₂BU₂ dU₂ = (B−Tr(B)I)/2`.

### `integral_cos_two_half_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_two\_half\_period\_zero}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos (2 \cdot \theta ) = 0$$

`∫₀^π cos (2·θ) = 0` (half-period).

### `integral_sin_sq_half`  [theorem]

**Statement.**

\texttt{integral\_sin\_sq\_half}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^2 = \frac{\pi}{2}$$

`∫₀^π sin²θ = π/2`.

### `su2_volume_nested`  [theorem]

**Statement.**

\texttt{su2\_volume\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^2 \cdot \sin \theta _2 = 2 \cdot \pi ^ 2$$

**The S³ volume**: `∫∫∫ sin²θ₁·sin θ₂ = 2π²`.

### `su2_trace_conj_AB_integral`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_AB\_integral}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = Matrix.trace (A \cdot (\pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}))))$$

**The `∫ Tr(U₂AU₂B)` integral**: `∫∫∫ Tr(U₂AU₂B)·sin²θ₁·sin θ₂ = Tr(A·(π²·(B−Tr(B)I)))` — the trace cyclicity, the `Tr(A·)` linearity (via `ContinuousLinearMap.integral_comp_comm`), and `su2_conj_integral`.

### `su2_char_conv_n1`  [theorem]

**Statement.**

\texttt{su2\_char\_conv\_n1}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B)) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{Matrix.trace (A⁻^1 \cdot B)}{2}$$

**The n=1 character convolution**: `∫ χ₁(U₂A)·χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2` (normalized round measure), for `A ∈ SU(2)`. The clean coupling-advance primitive for the block-spin RG step.

### `su2_char_sq_moment`  [theorem]

**Statement.**

\texttt{su2\_char\_sq\_moment}

$$: (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ))^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 1$$

**The second character moment**: `∫ χ₁(U₂)² dU₂ = 1` — the normalized `L²` mass of the fundamental character. Corollary of `su2_char_conv_n1` with `A = B = I` (then `χ₁(I)/2 = 2/2 = 1`).

### `su2_coupling_advance_x2`  [theorem]

**Statement.**

\texttt{su2\_coupling\_advance\_x2}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) + (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A))^2 / 2 + (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B))^2 / 2) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{1 + Matrix.trace (A⁻^1 \cdot B)}{2}$$

**The coupling-advance x² coefficient**: `∫ (χ₁(U₂A)χ₁(U₂B) + χ₁(U₂A)²/2 + χ₁(U₂B)²/2) dU₂ = 1 + χ₁(A⁻¹B)/2`. The character-dependent part is `χ₁(A⁻¹B)/2`, i.e. the block-spin coupling advances `x′ = x²/2` (the effective plaquette weight `e^{x²/2·χ₁(A⁻¹B)}`). Via the n=1 convolution (`su2_char_conv_n1`) for the three pairs `(A,B)`, `(A,A)`, `(B,B)`.

### `su2_u2_first_moment_zero`  [theorem]

**Statement.**

\texttt{su2\_u2\_first\_moment\_zero}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The first moment `∫ U₂ dU₂ = 0`** (matrix form): `∫∫∫ su2SphereQuaternion·sin²θ₁·sin θ₂ = 0` — the `∫x₀ = 0` and `∫xᵢ = 0` first moments kill every entry. The x¹ coefficient of the effective plaquette weight vanishes.

### `su2_trace_first_moment_zero`  [theorem]

**Statement.**

\texttt{su2\_trace\_first\_moment\_zero}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace first moment** `∫ Tr(U₂A) dU₂ = 0`: the trace form of `∫ U₂ dU₂ = 0`.

### `su2_effective_plaquette_weight`  [theorem]

**Statement.**

\texttt{su2\_effective\_plaquette\_weight}

$$(x : \mathbb{R}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((1 : \mathbb{C}) + (x : \mathbb{C}) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A)) \cdot ((1 : \mathbb{C}) + (x : \mathbb{C}) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B)) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{1 + (x : \mathbb{C})^2}{2 \cdot Matrix.trace (A⁻^1 \cdot B)}$$

**The effective-plaquette weight** (linear approximation, exact): `∫ (1 + x·χ₁(U₂A))·(1 + x·χ₁(U₂B)) dU₂ = 1 + x²/2·χ₁(A⁻¹B)` — the two-plaquette average collapses to the coupling advance `x′ = x²/2`.

### `integral_cos_four_half_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_four\_half\_period\_zero}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos (4 \cdot \theta ) = 0$$

`∫₀^π cos(4·θ) = 0` (half-period).

### `integral_cos_sq_two_half`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_two\_half}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos (2 \cdot \theta ))^2 = \frac{\pi}{2}$$

`∫₀^π cos²(2θ) = π/2` (via `cos² = (1 + cos 4θ)/2`).

### `integral_cos_sq_sin_sq`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin\_sq}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^2 = \frac{\pi}{8}$$

`∫₀^π cos²θ·sin²θ = π/8` (via `cos²·sin² = (1 − cos²2θ)/4`).

### `integral_cos_four_sin_sq`  [theorem]

**Statement.**

\texttt{integral\_cos\_four\_sin\_sq}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^4 \cdot (\sin \theta )^2 = \frac{\pi}{16}$$

**The 4th-order x₀ moment**: `∫₀^π cos⁴θ·sin²θ = π/16` (via `2∫cos⁴sin² = ∫cos²sin² = π/8`).

### `integral_cos_sq_sin_four`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin\_four}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^4 = \frac{\pi}{16}$$

`∫₀^π cos²θ·sin⁴θ = π/16` (via `cos²sin²·(1−cos²)`).

### `su2_x0_four_nested`  [theorem]

**Statement.**

\texttt{su2\_x0\_four\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^4 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{4}$$

**The nested 4th-order x₀ moment**: `∫∫∫ cos⁴θ₁·sin²θ₁·sin θ₂ = π²/4` (the φ·θ₂·θ₁ product).

### `su2_direction_moment_x0_sq_x1_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x0\_sq\_x1\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^4 \cdot (\cos \theta _2 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{12}$$

**The cross moment `∫x₀²x₁²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·cos²θ₂·sin θ₂ = π²/12`.

### `su2_direction_moment_x0_sq_x2_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x0\_sq\_x2\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\cos \varphi )^2 = \frac{\pi ^ 2}{12}$$

**The cross moment `∫x₀²x₂²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·sin³θ₂·cos²φ = π²/12`.

### `su2_direction_moment_x0_sq_x3_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x0\_sq\_x3\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\sin \varphi )^2 = \frac{\pi ^ 2}{12}$$

**The cross moment `∫x₀²x₃²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·sin³θ₂·sin²φ = π²/12`.

### `su2_char_conv_torus_diag`  [theorem]

**Statement.**

\texttt{su2\_char\_conv\_torus\_diag}

$$(n : \mathbb{N}) (\theta _A \theta _B : \mathbb{R}) : \int \theta _2 in (0 : \mathbb{R})..\pi, \cos ((n + 1 : \mathbb{R}) \cdot (\theta _A + \theta _2 )) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\theta _B + \theta _2 )) \cdot (\sin \theta _2 )^2 = (\pi / 4) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\theta _A - \theta _B)) - (\pi / 8) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\theta _A + \theta _B))$$

**The n-th torus convolution (diagonal, `n = m`)**: `∫₀^π cos((n+1)(θ_A+θ₂))·cos((n+1)(θ_B+θ₂))·sin²θ₂ dθ₂ = (π/4)·cos((n+1)(θ_A−θ_B)) − (π/8)·cos((n+1)(θ_A+θ_B))`. Generalizes `su2_char_conv_one` (the n=0 `T₁`-mode case): the `cos((n+1)(θ_A−θ_B))` term is the n-th character of the loop `θ_A−θ_B`; the `cos((n+1)(θ_A+θ_B))` term is the torus-diagonal artifact that the full SU(2) φ-integration cancels.

### `su2_cos_phi_orthogonality_n`  [theorem]

**Statement.**

\texttt{su2\_cos\_phi\_orthogonality\_n}

$$(n : \mathbb{N}) (\varphi _A \varphi _B : \mathbb{R}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos ((n + 1 : \mathbb{R}) \cdot (\varphi - \varphi _A)) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\varphi - \varphi _B)) = \pi \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\varphi _A - \varphi _B))$$

**The n-th φ-angle cosine orthogonality**: `∫₀^{2π} cos((n+1)(φ−φ_A))·cos((n+1)(φ−φ_B)) dφ = π·cos((n+1)(φ_A−φ_B))`. Generalizes `cos_phi_orthogonality` (the n=0 case): the product-to-sum gives a constant (integrates to `2π·cos((n+1)(φ_A−φ_B))`) and a full-period cosine `cos(2(n+1)φ − C)` (vanishes).

### `su2_char2_sq_moment`  [theorem]

**Statement.**

\texttt{su2\_char2\_sq\_moment}

$$: (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ))^2 - 1)^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 1$$

**The n=2 character norm**: `∫ χ₂(U₂)² dU₂ = 1` (the character orthonormality for the adjoint rep). Via `χ₂ = Tr² − 1` and the 4th-order x₀ moment: `∫(Tr²−1)² = ∫(16cos⁴θ₁ − 8cos²θ₁ + 1) = 2π²`.

### `integral_sin_six`  [theorem]

**Statement.**

\texttt{integral\_sin\_six}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^6 = \frac{5 \cdot \pi}{16}$$

`∫₀^π sin⁶θ = 5π/16` (via `sin⁶ = sin⁴·(1−cos²)`).

### `integral_cos_four_sin`  [theorem]

**Statement.**

\texttt{integral\_cos\_four\_sin}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^4 \cdot \sin \theta = \frac{2}{5}$$

`∫₀^π cos⁴θ·sinθ = 2/5` (the antiderivative `−cos⁵θ/5`).

### `integral_cos_sq_sin_cube`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin\_cube}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^3 = \frac{4}{15}$$

`∫₀^π cos²θ·sin³θ = 4/15` (via `cos²sin³ = cos²sin·(1−cos²)`).

### `su2_direction_moment_x1_four`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_four}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^6 \cdot (\cos \theta _2 )^4 \cdot \sin \theta _2 = \frac{\pi ^ 2}{4}$$

**The 4th-order direction moment `∫x₁⁴`**: `∫∫∫ sin⁶θ₁·cos⁴θ₂·sin θ₂ = π²/4`.

### `su2_direction_moment_x1_sq_x2_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_sq\_x2\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^6 \cdot (\cos \theta _2 )^2 \cdot (\sin \theta _2 )^3 \cdot (\cos \varphi )^2 = \frac{\pi ^ 2}{12}$$

**The 4th-order cross direction moment `∫x₁²x₂²`**: `∫∫∫ sin⁶θ₁·cos²θ₂·sin³θ₂·cos²φ = π²/12`.

### `su2_char2_mean`  [theorem]

**Statement.**

\texttt{su2\_char2\_mean}

$$: (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ))^2 - 1) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The n=2 character mean**: `∫ χ₂(U₂) dU₂ = 0` (the adjoint character has zero Haar mean), via `χ₂ = Tr² − 1` and `∫Tr² = ∫1 = 1`. Generalizes `∫ χ₁ = 0`.

### `su2_conj_inv_integral`  [theorem]

**Statement.**

\texttt{su2\_conj\_inv\_integral}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2Quaternion (\cos \theta _1 ) ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2Quaternion (\cos \theta _1 ) ![-(\sin \theta _1 \cdot \cos \theta _2 ), -(\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi ), -(\sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi )]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \pi ^ 2 • (Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}))$$

**The conjugation average**: `∫∫∫ V·B·V⁻¹·sin²θ₁·sin θ₂ = π²·Tr(B)·I` (normalized: `∫U₂BU₂⁻¹ dU₂ = Tr(B)·I/2`). Via `su2_conj_inv_generic` (the `+i·c·(XB−BX)` odd term vanishes, the `+XBX` term gives `ΣᵢσᵢBσᵢ`).

### `su2_4link_term1`  [theorem]

**Statement.**

\texttt{su2\_4link\_term1}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^4 \cdot Matrix.trace (A \cdot B \cdot C) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 4) \cdot Matrix.trace (A \cdot B \cdot C)$$

**The 4-link term 1 (x₀⁴)**: `∫∫∫ cos⁴θ₁·Tr(A·B·C)·sin²θ₁·sin θ₂ = (π²/4)·Tr(A·B·C)`.

### `su2_4link_term5`  [theorem]

**Statement.**

\texttt{su2\_4link\_term5}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot A \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot C \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) • (Matrix.trace ((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C))$$

**The 4-link term 5 (4th-order)**: `∫∫∫ Tr(X·A·X·B·X·C·X)·sin²θ₁·sin θ₂ = (π²/12)·[the three 4-fold contractions]`. The `X = x⃗·σ⃗` 4th-order term of the 4-link.

### `su2_x0_sq_conj`  [theorem]

**Statement.**

\texttt{su2\_x0\_sq\_conj}

$$(M N : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot Matrix.trace (M \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot N \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) \cdot Matrix.trace (M \cdot ((2 : \mathbb{C}) • Matrix.trace N • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - N))$$

**The generic cross-moment contraction**: `∫ x₀²·Tr(M·X·N·X)·sin²θ₁·sin θ₂ = (π²/12)·Tr(M·(2Tr(N)·I−N))` (via `∫x₀²xᵢxⱼ = δᵢⱼ·(π²/12)` and `ΣᵢσᵢNσᵢ = 2Tr(N)I−N`). The building block for the 4-link's x₀² terms.

### `su2_4link_trace_integral`  [theorem]

**Statement.**

\texttt{su2\_4link\_trace\_integral}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot C \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) • (- (2 : \mathbb{C}) • Matrix.trace (A \cdot B \cdot (2 • Matrix.trace C • 1 - C)) - Matrix.trace (B \cdot (2 • Matrix.trace (C \cdot A) • 1 - C \cdot A)) - (2 : \mathbb{C}) • Matrix.trace (B \cdot C \cdot (2 • Matrix.trace A • 1 - A)) + Matrix.trace ((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C))$$

**The 4-link trace integral** `∫∫∫ Tr(U₂AU₂BU₂CU₂)·sin²θ₁·sin θ₂`: the SU(2) 4-point function, assembled from the five term-lemmas.

### `su2_4link_matrix5`  [theorem]

**Statement.**

\texttt{su2\_4link\_matrix5}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot A \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot C \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) • ((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C)$$

**The 4th-order matrix term** `∫∫∫ X·A·X·B·X·C·X·sin²θ₁·sin θ₂ = (π²/12)·[the three contractions]` (the matrix form; `su2_4link_term5` is its trace).

### `su2_4link4_trace_integral`  [theorem]

**Statement.**

\texttt{su2\_4link4\_trace\_integral}

$$(A B C D : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot C \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot D) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 4) • Matrix.trace (A \cdot B \cdot C \cdot D) - (\pi ^ 2 / 12) • (Matrix.trace ((D \cdot A \cdot B) \cdot (2 • Matrix.trace C • 1 - C)) + Matrix.trace ((A \cdot B) \cdot (2 • Matrix.trace (C \cdot D) • 1 - C \cdot D)) + Matrix.trace ((A \cdot B \cdot C) \cdot (2 • Matrix.trace D • 1 - D)) + Matrix.trace (B \cdot (2 • Matrix.trace (C \cdot D \cdot A) • 1 - C \cdot D \cdot A)) + Matrix.trace ((B \cdot C) \cdot (2 • Matrix.trace (D \cdot A) • 1 - D \cdot A)) + Matrix.trace (A \cdot (2 • Matrix.trace (B \cdot C \cdot D) • 1 - B \cdot C \cdot D))) + (\pi ^ 2 / 12) • Matrix.trace (((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C) \cdot D)$$

**The 4-matrix 4-link trace integral** `∫∫∫ Tr(U₂AU₂BU₂CU₂D)·sin²θ₁·sin θ₂` — the 4-matrix generalization.

### `su2_4link4_AA_BB`  [theorem]

**Statement.**

\texttt{su2\_4link4\_AA\_BB}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : su2_4link4_trace_integral A A B B = (\pi ^ 2 / 3) • (4 - Matrix.trace (A⁻^1 \cdot B)^2)$$

**The 4-link AABB specialization**: `su2_4link4_trace_integral A A B B = (π²/3)·(4 − Tr(A⁻¹B)²)` (for det 1). The algebraic core of the n=2 convolution, verified via Cayley–Hamilton + the trace identities.

### `su2_trace_conj_inv`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_inv}

$$(C D : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot C \cdot (su2SphereQuaternion \theta _1 \theta _2 \varphi )⁻^1 \cdot D) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \pi ^ 2 \cdot Matrix.trace C \cdot Matrix.trace D$$

**The conjugation-average trace**: `∫∫∫ Tr(V·C·V⁻¹·D)·sin²θ₁·sin θ₂ = π²·Tr(C)·Tr(D)` (the trace form of `su2_conj_inv_integral`).

### `su2_trace_fourth_moment`  [theorem]

**Statement.**

\texttt{su2\_trace\_fourth\_moment}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A))^2 \cdot (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B))^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (2 \cdot \pi ^ 2 / 3) • (2 + Matrix.trace (A⁻^1 \cdot B)^2)$$

**The 4th-order trace moment** `∫∫∫ Tr(U₂A)²·Tr(U₂B)²·sin²θ₁·sin θ₂ = (2π²/3)·(2 + Tr(A⁻¹B)²)` (det 1). The core of the n=2 convolution.

### `su2_char2_conv`  [theorem]

**Statement.**

\texttt{su2\_char2\_conv}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A))^2 - 1) \cdot ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B))^2 - 1) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{((Matrix.trace (A⁻^1 \cdot B))^2 - 1)}{3}$$

**The n=2 character convolution**: `∫ χ₂(U₂A)·χ₂(U₂B) dU₂ = χ₂(A⁻¹B)/3` (the SU(2) adjoint Peter–Weyl convolution, generalizing `su2_char_conv_n1`).

### `su2_char_fusion`  [theorem]

**Statement.**

\texttt{su2\_char\_fusion}

$$(n : \mathbb{N}) (\theta : \mathbb{R}) : 2 \cdot \cos \theta \cdot \sin ((n + 1) \cdot \theta ) = \sin ((n + 2) \cdot \theta ) + \sin (n \cdot \theta )$$

**The character fusion (Chebyshev recurrence)**: `2·cos θ·sin((n+1)θ) = sin((n+2)θ) + sin(nθ)` — the `2x·Uₙ(x) = Uₙ₊₁(x) + Uₙ₋₁(x)` recurrence behind the SU(2) Clebsch–Gordan `2⊗(n+1) = (n+2)⊕n`. The induction key for the general character convolution.

### `su2_chebyshev_phi_integral_2`  [theorem]

**Statement.**

\texttt{su2\_chebyshev\_phi\_integral\_2}

$$(a b : \mathbb{R}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (4 \cdot (a - b \cdot \cos \varphi )^2 - 1) = 2 \cdot \pi \cdot (4 \cdot a^2 - 1) + 4 \cdot \pi \cdot b^2$$

**The φ-integral of `U₂`**: `∫₀^{2π} U₂(a − b·cos φ) dφ = 2π·U₂(a) + 4π·b²` (the n=2 case of the Gegenbauer φ-reduction; the n≥2 term does NOT collapse to `2π·Uₙ(a)`).

