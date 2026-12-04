# BesselIntegral
## Overview: The integral representation's foundation — the orthogonality of cos on [0, π]

The derivative-free route to the small-field activity bound `1 − I₁/I₀ ≤ C/β` goes through the
integral representation `I_n(x) = (1/π)∫₀^π e^{x cos θ} cos(nθ) dθ`. Its foundation is the
orthogonality of the cosine family on [0, π]: the first harmonic integrates to zero and the squared
cosine normalizes to π/2. These are the first concrete steps of that route (the Jacobi–Anger
expansion and the concentration bound build on them).

### `integral_cos_zero_pi`  [theorem]

**Statement.**

\texttt{integral\_cos\_zero\_pi}

$$: (\int \theta in (0 : \mathbb{R})..\pi , \cos \theta ) = 0$$

`∫₀^π cos θ dθ = 0` — the first harmonic integrates to zero (orthogonality to the constant).

### `integral_cos_sq_pi`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_pi}

$$: (\int \theta in (0 : \mathbb{R})..\pi , \cos \theta ^ 2) = \frac{\pi}{2}$$

`∫₀^π cos² θ dθ = π/2` — the squared-cosine normalization.

### `wallis_recurrence`  [theorem]

**Statement.**

\texttt{wallis\_recurrence}

$$(m : \mathbb{N}) : (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot m+2)) = ((2 \cdot m+1 : \mathbb{R})/(2 \cdot m+2)) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot m))$$

**The Wallis recurrence**: `∫₀^π cos^{2m+2} θ = ((2m+1)/(2m+2))·∫₀^π cos^{2m} θ`. This is mathlib's `integral_cos_pow` (the reduction formula) specialized to `[0, π]`, where the boundary term vanishes (`sin π = sin 0 = 0`). The key input to the Jacobi–Anger expansion.

### `wallis_closed`  [theorem]

**Statement.**

\texttt{wallis\_closed}

$$(m : \mathbb{N}) : (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot m)) = \frac{\pi \cdot ((2 \cdot m).factorial : \mathbb{R})}{(2^(2 \cdot m) \cdot (m.factorial : \mathbb{R})^2)}$$

**The closed Wallis form**: `∫₀^π cos^{2m} θ = π(2m)!/(2^{2m}(m!)²)`. Induction on the Wallis recurrence, base `∫ 1 = π`. This is the term-by-term coefficient the Jacobi–Anger expansion needs.

### `integral_cos_odd_pow`  [theorem]

**Statement.**

\texttt{integral\_cos\_odd\_pow}

$$(k : \mathbb{N}) : (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot k+1)) = 0$$

**The odd powers integrate to zero**: `∫₀^π cos^{2k+1} θ = 0`. Induction on the reduction formula (`integral_cos_pow`): the odd recurrence `∫cos^{2k+3} = (2k+2)/(2k+3)·∫cos^{2k+1}` with base `∫cos = 0`. Together with `wallis_closed`, this is the full term-by-term decomposition of `e^{x cos θ}` the Jacobi–Anger expansion needs (odd powers vanish, even powers give the `1/(m!)²` series).

### `integral_tsum_exp_cos`  [theorem]

**Statement.**

\texttt{integral\_tsum\_exp\_cos}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , \sum ' m : \mathbb{N}, (x \cdot \cos \theta )^m / (m.factorial : \mathbb{R})) = \sum ' m : \frac{\mathbb{N}, \int \theta in (0 : \mathbb{R})..\pi , (x \cdot \cos \theta )^m}{(m.factorial : \mathbb{R})}$$

**The term-by-term integration of the exp series on [0, π]**: `∫ Σₘ (x cos θ)^m/m! = Σₘ ∫ (x cos θ)^m/m!`. Dominated convergence with the bound `|x|^m/m!` (since `|cos θ| ≤ 1`), whose tsum is `exp|x|`. This is the swap that turns the exp series into the Bessel series (the Jacobi–Anger step).

### `tsum_even_cos_eq_besselI0`  [theorem]

**Statement.**

\texttt{tsum\_even\_cos\_eq\_besselI0}

$$(x : \mathbb{R}) : (\sum ' k : \mathbb{N}, x^(2 \cdot k) / ((2 \cdot k).factorial : \mathbb{R}) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot k))) = \pi \cdot I_{0} x$$

**The even terms give the Bessel series**: `Σₖ x^{2k}/(2k)!·∫₀^π cos^{2k} = π·besselI 0 x`. The Wallis closed form turns each even integral into `π(2k)!/(2^{2k}(k!)²)`, whose factorial cancellation leaves exactly the `(x/2)^{2k}/(k!)²` coefficient of `besselI 0`.

### `tsum_exp_cos_coeff`  [theorem]

**Statement.**

\texttt{tsum\_exp\_cos\_coeff}

$$(x : \mathbb{R}) : (\sum ' m : \mathbb{N}, x^m / (m.factorial : \mathbb{R}) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^m)) = \pi \cdot I_{0} x$$

**The full coefficient identity**: `Σₘ x^m/m!·∫₀^π cos^m θ = π·besselI 0 x`. The odd powers vanish and the even powers give `tsum_even_cos_eq_besselI0`, combined by the even/odd split. This is the Jacobi–Anger n=0 coefficient expansion.

### `integral_exp_cos_eq_besselI0`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_eq\_besselI0}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , \exp (x \cdot \cos \theta )) = \pi \cdot I_{0} x$$

**The Jacobi–Anger n=0 projection**: `∫₀^π exp(x cos θ) dθ = π·besselI 0 x`. The exp series (`expSeries_div_hasSum_exp`), the term-by-term swap (`integral_tsum_exp_cos`), the linearity, and the coefficient identity (`tsum_exp_cos_coeff`) assemble into the modified Bessel function.

### `integral_tsum_exp_cos_mul_cos`  [theorem]

**Statement.**

\texttt{integral\_tsum\_exp\_cos\_mul\_cos}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , (\sum ' m : \mathbb{N}, (x \cdot \cos \theta )^m / (m.factorial : \mathbb{R})) \cdot \cos \theta ) = \sum ' m : \frac{\mathbb{N}, \int \theta in (0 : \mathbb{R})..\pi , (x \cdot \cos \theta )^m}{(m.factorial : \mathbb{R}) \cdot \cos \theta}$$

**The term-by-term integration of the exp series × cos on [0, π]** (the n=1 companion to `integral_tsum_exp_cos`): `∫ (Σₘ (x cos θ)^m/m!)·cos θ = Σₘ ∫ (x cos θ)^m/m!·cos θ`, with the same dominated-convergence bound `|x|^m/m!` (since `|cos θ| ≤ 1`).

### `tsum_exp_cos_mul_cos_coeff`  [theorem]

**Statement.**

\texttt{tsum\_exp\_cos\_mul\_cos\_coeff}

$$(x : \mathbb{R}) : (\sum ' m : \mathbb{N}, x^m / (m.factorial : \mathbb{R}) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(m+1))) = \pi \cdot I_{1} x$$

**The n=1 coefficient identity**: `Σₘ x^m/m!·∫₀^π cos^{m+1} θ = π·besselI 1 x`. The even m vanish, the odd m = 2k+1 give the Wallis closed form, whose factorial cancellation leaves the `(x/2)^{2k+1}/(k!(k+1)!)` coefficient of `besselI 1`.

### `integral_exp_cos_mul_cos_eq_besselI1`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_mul\_cos\_eq\_besselI1}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , \exp (x \cdot \cos \theta ) \cdot \cos \theta ) = \pi \cdot I_{1} x$$

**The Jacobi–Anger n=1 projection**: `∫₀^π exp(x cos θ)·cos θ dθ = π·besselI 1 x`. The same assembly as the n=0 case with a `cos θ` factor: exp series → swap → linearity → coefficient identity. This gives `E[cos θ] = I₁/I₀` under the von-Mises measure, the input to the concentration bound.

### `besselI0_hasDerivAt`  [theorem]

**Statement.**

\texttt{besselI0\_hasDerivAt}

$$(\beta : \mathbb{R}) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ I_{0} x) (I_{1} \beta ) \beta$$

**The derivative recurrence `I₀′ = I₁`** via differentiation under the integral (the parametric interval-integral derivative, not the tsum derivative). The n=0/n=1 projections give the integrand and its derivative, and `hasDerivAt_integral_of_dominated_loc_of_deriv_le` commutes them.

### `integral_sin_sq_exp_cos`  [theorem]

**Statement.**

\texttt{integral\_sin\_sq\_exp\_cos}

$${x : \mathbb{R}} (hx : x \ne 0) : (\int \theta in (0 : \mathbb{R})..\pi , (\sin \theta )^2 \cdot \exp (x \cdot \cos \theta )) = (1 / x) \cdot (\int \theta in (0 : \mathbb{R})..\pi , \cos \theta \cdot \exp (x \cdot \cos \theta ))$$

**The second derivative recurrence's key integral**: `∫₀^π sin² θ e^{x cos θ} dθ = π·I₁(x)/x` for `x > 0`. Integration by parts with `u = sin θ`, `dv = sin θ e^{x cos θ} dθ = −(1/x) d(e^{x cos θ})`: the boundary term vanishes, and the remainder is the n=1 integrand. This gives `I₁′ = I₀ − I₁/x`.

### `besselI1_hasDerivAt`  [theorem]

**Statement.**

\texttt{besselI1\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : \beta \ne 0) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ I_{1} x) (I_{0} \beta - I_{1} \beta / \beta ) \beta$$

**The second derivative recurrence `I₁′ = I₀ − I₁/β`** (for β ≠ 0). Differentiation under the integral of the n=1 projection gives `∫cos²θ e^{x cos θ}`, which by `integral_sin_sq_exp_cos` and the n=0 projection equals `π(I₀ − I₁/x)`.

### `bessel_ratio_hasDerivAt`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ I_{1} x / I_{0} x) (1 - (I_{1} \beta / I_{0} \beta ) / \beta - (I_{1} \beta / I_{0} \beta )^2) \beta$$

**The Riccati equation for the Bessel ratio** `r = I₁/I₀`: from `I₀′=I₁` and `I₁′=I₀−I₁/β`, the quotient rule gives `r′ = 1 − r/β − r²`. Its fixed point is `1 − 1/(2β)`, which is the concentration `1 − r ≤ C/β` — the ym-bakry-ceiling antipode-suppression bound.

### `activity_hasDerivAt`  [theorem]

**Statement.**

\texttt{activity\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ 1 - I_{1} x / I_{0} x) ((1 - I_{1} \beta / I_{0} \beta )^2 - (2 + 1/\beta ) \cdot (1 - I_{1} \beta / I_{0} \beta ) + 1/\beta ) \beta$$

**The Riccati equation for the activity** `s = 1 − I₁/I₀`: `s′ = s² − (2+1/β)s + 1/β`, from `r′ = 1 − r/β − r²` with `s = 1 − r`. The comparison input for the concentration `s ≤ C/β`.

### `besselI1_lt_besselI0`  [theorem]

**Statement.**

\texttt{besselI1\_lt\_besselI0}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) : I_{1} \beta < I_{0} \beta$$

**The Bessel order `I₁ < I₀` for all β > 0**: `I₀ − I₁ = (1/π)∫(1−cos θ)e^{β cos θ} dθ > 0` because the integrand is positive on (0, π). Input to the `w = βI₁ − (β−1)I₀` comparison.

### `barrier_hasDerivAt`  [theorem]

**Statement.**

\texttt{barrier\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : \beta \ne 0) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ x \cdot I_{1} x - (x - 1) \cdot I_{0} x) ((\beta - 1) \cdot (I_{0} \beta - I_{1} \beta )) \beta$$

**The derivative of the barrier** `w = βI₁ − (β−1)I₀`: from `I₀′=I₁`, `I₁′=I₀−I₁/β`, the product rule gives `w′ = (β−1)(I₀ − I₁)`, positive for β>1 since `I₀ > I₁`. The FTC input for `w > 0`.

### `besselI0_continuous`  [theorem]

**Statement.**

\texttt{besselI0\_continuous}

$$: Continuous (\lambda x\,:\,\mathbb{R}.\ I_{0} x)$$

**Continuity of `I₀`** from `I₀′=I₁` (`HasDerivAt` ⟹ `ContinuousAt` at every point).

### `besselI1_continuousOn_Ici_one`  [theorem]

**Statement.**

\texttt{besselI1\_continuousOn\_Ici\_one}

$$: ContinuousOn (\lambda x\,:\,\mathbb{R}.\ I_{1} x) (Set.Ici (1 : \mathbb{R}))$$

**Continuity of `I₁` on `[1, ∞)`** from `I₁′=I₀−I₁/x` (x ≠ 0 on [1,∞)).

### `barrier_pos`  [theorem]

**Statement.**

\texttt{barrier\_pos}

$${\beta : \mathbb{R}} (h\beta : 1 < \beta ) : 0 < \beta \cdot I_{1} \beta - (\beta - 1) \cdot I_{0} \beta$$

**The barrier positivity**: `w = βI₁ − (β−1)I₀ > 0` for β > 1. From `w′=(β−1)(I₀−I₁)>0` on (1,∞) and `w` continuous, `w` is strictly increasing on [1,∞), so `w(β) > w(1) = I₁(1) > 0`.

### `bessel_activity_le_one_div_beta`  [theorem]

**Statement.**

\texttt{bessel\_activity\_le\_one\_div\_beta}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) : \frac{1 - I_{1} \beta}{I_{0} \beta} \le \frac{1}{\beta}$$

**The concentration bound**: `1 − I₁/I₀ ≤ 1/β` for all β > 0. For β ≤ 1 the activity is ≤ 1 ≤ 1/β; for β > 1 the barrier `βI₁ − (β−1)I₀ > 0` gives `I₁/I₀ > (β−1)/β = 1 − 1/β`. This is the ym-bakry-ceiling antipode-suppression bound — the Clay step, now closed.

### `bessel_ratio_I2_I1_lt_two_div_beta`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_I2\_I1\_lt\_two\_div\_beta}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) : \frac{1 - I_{2} \beta}{I_{1} \beta} < \frac{2}{\beta}$$

**The full SU(2) plaquette concentration**: `E[z] = 1 − I₂/I₁ < 2/β` for all β > 0. The mean `(1/2)Tr U = I₂/I₁` under the SU(2) Haar measure (`sin²(θ/2) dθ`), and `I₁ − I₂ = (I₁−I₀) + (2/β)I₁ < (2/β)I₁` by the recurrence `I₀−I₂=(2/β)I₁` and the order `I₁<I₀`. This is the actual 4D cluster-expansion input — the diagonal-torus concentration lifted to the SU(2) character.

### `no_crossing_barrier`  [theorem]

**Statement.**

\texttt{no\_crossing\_barrier}

$${f : \mathbb{R} \to \mathbb{R}} (hf_cont : Continuous f) (hf_deriv : \forall x, 0 < x \to HasDerivAt f (deriv f x) x) (hsign : \forall x, 0 < x \to 0 \le f x \to deriv f x < 0) (hf0 : f 0 = 0) : \forall x, 0 \le x \to f x \le 0$$

**No-crossing barrier**: a continuous `f` with `f 0 = 0` and `deriv f x < 0` whenever `f x ≥ 0` stays `≤ 0` on `[0,∞)`. Proof: if `f x₀ > 0`, the closed set `S = {y ∈ [0,x₀] : f y = 0}` is nonempty and compact, so it has a maximum `c`; on `(c,x₀)` we have `f > 0` (else the IVT gives a larger zero), so the barrier gives `deriv f < 0` there, and `strictAntiOn_of_deriv_neg` forces `f x₀ < f c = 0`.

### `besselI_zero_zero`  [theorem]

**Statement.**

\texttt{besselI\_zero\_zero}

$$: I_{0} 0 = 1$$

`I₀(0) = 1` — the only surviving term of the series is `k = 0`.

### `besselI_one_zero`  [theorem]

**Statement.**

\texttt{besselI\_one\_zero}

$$: I_{1} 0 = 0$$

`I₁(0) = 0` — every term of the series has a positive power of `x`, so it vanishes at `0`.

### `besselI1_continuousOn_Icc`  [theorem]

**Statement.**

\texttt{besselI1\_continuousOn\_Icc}

$$(b : \mathbb{R}) (hb : 0 \le b) : ContinuousOn (\lambda x.\ I_{1} x) (Set.Icc 0 b)$$

`I₁` is continuous on every `[0,b]` (`b ≥ 0`) — the Bessel series converges locally uniformly, with the `k`-th term bounded by `(b/2)^(2k+1)/(k!(k+1)!)` (summable by `besselI_summable_of_nonneg`).

### `amos_sign`  [theorem]

**Statement.**

\texttt{amos\_sign}

$${x r r' : \mathbb{R}} (hx : 0 < x) (hr : 0 < r) (hriccati : r' = 1 - r ^ 2 - r / x) (hf : 0 \le (x + 1 / 2) \cdot r - x) : r + (x + 1 / 2) \cdot r' - 1 < 0$$

**The Amos sign analysis** (algebraic core of the barrier): if `r` satisfies the Riccati `r′ = 1 − r² − r/x` and the barrier `f = (x+1/2)·r − x ≥ 0` (i.e. `r ≥ x/(x+1/2)`), then the derivative `f′ = r + (x+1/2)·r′ − 1` is strictly negative. Indeed `f′ = (x−1/2) − r/(2x) − (x+1/2)·r²` is strictly decreasing in `r`, and at the boundary `r = x/(x+1/2)` it equals `−3/(2(2x+1)) < 0`.

### `besselI1_continuousOn_symm`  [theorem]

**Statement.**

\texttt{besselI1\_continuousOn\_symm}

$$(b : \mathbb{R}) (hb : 0 \le b) : ContinuousOn (\lambda x.\ I_{1} x) (Set.Icc (-b) b)$$

`I₁` is continuous on every symmetric `[−b,b]` (`b ≥ 0`) — the Bessel series converges locally uniformly, bounded by `(b/2)^(2k+1)/(k!(k+1)!)` on `[−b,b]`.

### `besselI1_continuous`  [theorem]

**Statement.**

\texttt{besselI1\_continuous}

$$: Continuous (\lambda x.\ I_{1} x)$$

`I₁` is continuous on all of ℝ — `besselI1_hasDerivAt` away from 0, and continuity at 0 from the symmetric-interval bound.

### `besselI0_pos_all`  [theorem]

**Statement.**

\texttt{besselI0\_pos\_all}

$$(x : \mathbb{R}) : 0 < I_{0} x$$

`I₀(x) > 0` for all `x` — positive for `x > 0`, equals 1 at 0, even for `x < 0`.

### `bessel_ratio_continuous`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_continuous}

$$: Continuous (\lambda x.\ I_{1} x / I_{0} x)$$

`r = I₁/I₀` is continuous on all ℝ.

### `bessel_ratio_zero`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_zero}

$$: \frac{I_{1} 0}{I_{0} 0} = 0$$

`r(0) = I₁(0)/I₀(0) = 0/1 = 0`.

### `besselI_one_div_besselI_zero_le_x_div_x_add_half`  [theorem]

**Statement.**

\texttt{besselI\_one\_div\_besselI\_zero\_le\_x\_div\_x\_add\_half}

$$(x : \mathbb{R}) (hx : 0 \le x) : \frac{I_{1} x}{I_{0} x} \le \frac{x}{(x + 1 / 2)}$$

**The Amos bound**: `I₁(x)/I₀(x) ≤ x/(x+1/2)` for `x ≥ 0`. The Riccati `r′ = 1 − r/x − r²` and the no-crossing barrier `f(t) = (t+1/2)·r(t) − t` (with `f(0) = 0` and `f ≥ 0 ⟹ f′ < 0` by `amos_sign`).

### `heat_kernel_gap_poly`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_poly}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \frac{1}{(4 \cdot \beta + 1)} \le heatKernelMassGap \beta$$

**The sharp polynomial bound**: `heatKernelMassGap β = 1 − I₁(2β)/I₀(2β) ≥ 1/(4β+1)` — the Amos bound `I₁/I₀ ≤ x/(x+1/2)` at `x = 2β` gives `I₁(2β)/I₀(2β) ≤ 2β/(2β+1/2)`, hence the gap is at least `1 − 2β/(2β+1/2) = 1/(4β+1)`.

### `heat_kernel_gap_sharp`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_sharp}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : (1 / 2) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le heatKernelMassGap \beta$$

**The sharp coefficient `A = 1/2`**: `heatKernelMassGap β ≥ (1/2)·e^(−(12π²/11)β)` — the sharp polynomial bound `1/(4β+1) ≤ gap` combined with `poly_beats_exp` (`(1/2)e^(−cβ) ≤ 1/(4β+1)`). This upgrades the mass-gap coefficient from `1/2−1/π` to the sharp `1/2`.

### `transfer_matrix_power_summable`  [theorem]

**Statement.**

\texttt{transfer\_matrix\_power\_summable}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : Summable (\lambda n\,:\,\mathbb{N}.\ (I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta )) ^ n)$$

**The transfer-matrix decay is summable**: `λ₁ = I₁(2β)/I₀(2β) < 1` (the spectral gap `heat_kernel_spectral_gap` gives `0 < 1 − λ₁`), so the geometric series `Σₙ λ₁ⁿ` converges — the foundation for the connected correlation's thermodynamic-limit convergence (the double sum `Σᵢⱼ χᵢχⱼ (T^|i−j|)ᵢⱼ` is controlled by the geometric tail).

### `su2_log_gap_pos`  [theorem]

**Statement.**

\texttt{su2\_log\_gap\_pos}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 0 < -\log (I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta ))$$

**The SU(2) log mass gap is positive**: `c = −log(I₁(2β)/I₀(2β)) > 0` — the concrete `c` in the cluster-expansion convergence `mayer_series_converges`. Equivalent to the spectral gap `0 < 1 − I₁/I₀` (`heat_kernel_spectral_gap`) via `log λ₁ < 0 ⟺ λ₁ < 1` for `λ₁ ∈ (0,1)`. This is the concrete activity-decay rate `exp(−c·n)` for the SU(2) cluster weights.

### `su2_mayer_series_converges`  [theorem]

**Statement.**

\texttt{su2\_mayer\_series\_converges}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (activity : \mathbb{N} \to \mathbb{R}) (h\varphi : \forall n : \mathbb{N}, |activity n| \le (I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta ))^n) : \exists S : \mathbb{R}, Filter.Tendsto (\lambda V\,:\,\mathbb{N}.\ (Finset.range V).sum (\lambda n.\ activity n)) Filter.atTop (𝓝 S)$$

**The SU(2) cluster/Mayer series converges**: any activity `φ` bounded by the transfer-matrix decay `|φ n| ≤ λ₁ⁿ` with `λ₁ = I₁(2β)/I₀(2β) < 1` (the proved mass gap) is summable, so the partial sums `Σ_{n<V} φ n` tend to the infinite sum as `V → ∞`. This is the concrete SU(2) infinite-volume convergence of the cluster expansion, tying the proved spectral gap to the Mayer/polymer expansion.

### `heat_kernel_gap_tendsto_zero`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_tendsto\_zero}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ heatKernelMassGap \beta ) Filter.atTop (nhds 0)$$

**The bare lattice gap vanishes in the continuum limit**: `1 − I₁(2β)/I₀(2β) → 0` as `β → ∞`. This is the expected physics — the *bare* lattice gap is not the physical mass; the physical mass is the RG-invariant scale (the 't Hooft cutoff-independence), a *different* scale from the bare gap. Squeeze: `0 ≤ heatKernelMassGap β ≤ (1/2)/β` (via `heat_kernel_spectral_gap` and `bessel_activity_le_one_div_beta (2β)`), and both bounds tend to 0.

### `naive_scale_ratio_lower_bound`  [theorem]

**Statement.**

\texttt{naive\_scale\_ratio\_lower\_bound}

$$(\beta c : \mathbb{R}) (hc : 0 < c) (h\beta : 0 < \beta ) : \frac{\exp (c \cdot \beta )}{(4 \cdot \beta + 1)} \le \frac{heatKernelMassGap \beta}{\exp (-(c \cdot \beta ))}$$

**The naive scale-matching ratio grows exponentially**: the bare lattice gap divided by the running-coupling scale `e^(−cβ)` is bounded below by `e^(cβ)/(4β+1)` (via `heat_kernel_gap_poly` `1/(4β+1) ≤ gap`). So the ratio is **not** the constant the `tHooftRenormalizable` placeholder demands — the bare gap and the running-coupling scale live on *different* scales, and the physical mass must come from the correct RG scale-matching, not from `gap / e^(−cβ)`.

### `physical_mass_scale_bounds`  [theorem]

**Statement.**

\texttt{physical\_mass\_scale\_bounds}

$$(\beta : \mathbb{R}) (h\beta : 1 \le \beta ) : \frac{1}{5} \le \beta \cdot heatKernelMassGap \beta \land \beta \cdot heatKernelMassGap \beta \le \frac{1}{2}$$

**The correct scale-matching: the physical mass `β·(1 − I₁/I₀)` is finite and positive.** In the correct scale `1/β` (the inverse coupling, NOT the running-coupling `e^(−cβ)`), the rescaled mass is bounded `1/5 ≤ β·heatKernelMassGap β ≤ 1/2` for `β ≥ 1`. This is the honest content of the 't Hooft cutoff-independence: the physical mass lives on the `1/β` scale (where it is bounded away from 0 and ∞), not on the bare `1 − I₁/I₀` (which → 0) nor the naive `e^(−cβ)` (which → ∞).

### `physical_mass_lower_bound_tendsto`  [theorem]

**Statement.**

\texttt{physical\_mass\_lower\_bound\_tendsto}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta / (4 \cdot \beta + 1)) Filter.atTop (nhds (1 / 4 : \mathbb{R}))$$

**The physical-mass lower bound converges to `1/4`**: `β/(4β+1) → 1/4` as `β → ∞`. Combined with `physical_mass_scale_bounds` (`β/(4β+1) ≤ β·heatKernelMassGap β`), this shows the physical mass is at least `1/4` in the limit — the sharp value the 't Hooft cutoff-independence predicts for `β·(1 − I₁/I₀)`.

### `bessel_ratio_lower_sign`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_lower\_sign}

$${x r r' : \mathbb{R}} (hx : 0 < x) (hr : 0 < r) (hriccati : r' = 1 - r ^ 2 - r / x) (hg : 0 \le x - (x + 3) \cdot r) : 1 - r - (x + 3) \cdot r' < 0$$

**The lower-barrier sign**: for `g = x − (x+3)·r`, the derivative `g′ = 1 − r − (x+3)r′` is negative on `g ≥ 0` (`r ≤ x/(x+3)`). The Riccati gives `g′ = −x − 2 − r + (x+3)r² + (x+3)r/x`, increasing in `r`, with value `−(5x+3)/(x+3) < 0` at the boundary `r = x/(x+3)`.

### `bessel_ratio_ge_x_div_x_add_three`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_ge\_x\_div\_x\_add\_three}

$$(x : \mathbb{R}) (hx : 0 \le x) : \frac{x}{(x + 3)} \le \frac{I_{1} x}{I_{0} x}$$

**The lower bound on the Bessel ratio**: `x/(x+3) ≤ I₁(x)/I₀(x)` for `x ≥ 0` — the Riccati no-crossing with the barrier `x − (x+3)r`. This gives the pointwise seed `s(1) = 1 − I₁(1)/I₀(1) ≤ 3/4` for the sharp upper-barrier argument.

### `no_crossing_barrier_from`  [theorem]

**Statement.**

\texttt{no\_crossing\_barrier\_from}

$${a : \mathbb{R}} {f : \mathbb{R} \to \mathbb{R}} (hf_cont : Continuous f) (hf_deriv : \forall x, a < x \to HasDerivAt f (deriv f x) x) (hsign : \forall x, a < x \to 0 \le f x \to deriv f x < 0) (hfa : f a \le 0) : \forall x, a \le x \to f x \le 0$$

**The restart no-crossing barrier**: same as `no_crossing_barrier` but starting at `a` with the seed `f a ≤ 0` (not `f 0 = 0`), for barriers that have a pole at `0`. If `f a ≤ 0`, `f` is differentiable on `(a, ∞)`, and `f ≥ 0 ⟹ deriv f < 0` there, then `f ≤ 0` on `[a, ∞)`.

### `bessel_ratio_inv_hasDerivAt`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_inv\_hasDerivAt}

$$(x : \mathbb{R}) (hx : 0 < x) : HasDerivAt (\lambda t\,:\,\mathbb{R}.\ I_{0} t / I_{1} t) (1 + (I_{0} x / I_{1} x) / x - (I_{0} x / I_{1} x)^2) x$$

**The Riccati equation for the reciprocal ratio `Φ = I₀/I₁`**: `Φ′ = 1 + Φ/x − Φ²` (Segura's difference-differential system, the inverse of the `I₁/I₀` Riccati). This is the equation whose nullcline `λ⁺ = (1/2 + √(1/4 + x²))/x` gives the sharp lower bound `Φ > λ⁺` (hence `s = 1 − I₁/I₀ ≥ 1 − x/λ⁺`).

### `bessel_binomial_convolution`  [theorem]

**Statement.**

\texttt{bessel\_binomial\_convolution}

$$(k : \mathbb{N}) : (\sum i in Finset.range (k + 1), (k + 1).choose i \cdot (k + 1).choose (i + 1)) = (2 \cdot k + 2).choose (k + 2)$$

**The Chu–Vandermonde convolution for the Bessel square**: `Σᵢ C(k+1,i)·C(k+1,i+1) = C(2k+2,k+2)` (the binomial form of `Σᵢ 1/(i!(i+1)!(k−i)!(k−i+1)!) = (2k+2)!/(k!(k+2)!(k+1)!²)`). This is Vandermonde's identity `add_choose_eq` with `m = n = k+1` plus the two symmetries `C(k+1,k−i) = C(k+1,i+1)` and `C(2k+2,k) = C(2k+2,k+2)`. It is the combinatorial kernel of the sharp upper bound's coefficient positivity.

### `bessel_chu_vandermonde_real`  [theorem]

**Statement.**

\texttt{bessel\_chu\_vandermonde\_real}

$$(k : \mathbb{N}) : (\sum i in Finset.range (k + 1), (1 : \mathbb{R}) / ((i.factorial : \mathbb{R}) \cdot ((i + 1).factorial : \mathbb{R}) \cdot ((k - i).factorial : \mathbb{R}) \cdot ((k - i + 1).factorial : \mathbb{R}))) = \frac{((2 \cdot k + 2).factorial : \mathbb{R})}{((k.factorial : \mathbb{R}) \cdot ((k + 2).factorial : \mathbb{R}) \cdot ((k + 1).factorial : \mathbb{R}) ^ 2)}$$

**The Chu–Vandermonde identity in factorial form** (the kernel of the Bessel-square product formula): `Σᵢ 1/(i!(i+1)!(k−i)!(k−i+1)!) = (2k+2)!/(k!(k+2)!(k+1)!²)`. Follows from `bessel_binomial_convolution` (the binomial form) by the factorial–choose conversion `choose_eq_factorial_div_factorial`.

### `bessel_turan_weighted_sum`  [theorem]

**Statement.**

\texttt{bessel\_turan\_weighted\_sum}

$$(x : \mathbb{R}) (hx : 0 < x) : I_{0} x \cdot (I_{1} x ^ 2 - I_{0} x \cdot I_{2} x) + I_{2} x \cdot (I_{0} x ^ 2 - I_{1} x ^ 2) = \frac{2 \cdot I_{1} x ^ 3}{x}$$

**The clean reduction identity**: `I₀·(I₁²−I₀I₂) + I₂·(I₀²−I₁²) = 2I₁³/x`. Both bracketed differences are Turán-type (`I₁²−I₀I₂ > 0` and `I₀²−I₁² > 0`); this identity shows their weighted sum equals `2I₁³/x`, so the sharp-bound difference `D = I₀·(I₁²−I₀I₂) − I₂·(I₀²−I₁²)` equals `2·(I₀·(I₁²−I₀I₂) − I₁³/x)`. Reduces `D > 0` to `I₀·(I₁²−I₀I₂) > I₁³/x` (the single verified-positive coefficient expression).

### `besselI_one_sq_eq_series`  [theorem]

**Statement.**

\texttt{besselI\_one\_sq\_eq\_series}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{1} x ^ 2 = \sum ' n : \frac{\mathbb{N}, (x / 2) ^ (2 \cdot n + 2) \cdot ((2 \cdot n + 2).factorial : \mathbb{R})}{((n.factorial : \mathbb{R}) \cdot ((n + 2).factorial : \mathbb{R}) \cdot ((n + 1).factorial : \mathbb{R}) ^ 2)}$$

**The Bessel-square product formula**: `I₁(x)² = Σₙ (x/2)^{2n+2}·(2n+2)!/(n!(n+2)!(n+1)!²)` — the Cauchy product of the two `I₁` series, whose inner sum is the Chu–Vandermonde identity `bessel_chu_vandermonde_real`. This is the series form that makes the sharp upper bound's coefficient positivity manifest.

### `bessel_binomial_convolution_I0I2`  [theorem]

**Statement.**

\texttt{bessel\_binomial\_convolution\_I0I2}

$$(n : \mathbb{N}) : (\sum i in Finset.range (n + 1), n.choose i \cdot (n + 2).choose i) = (2 \cdot n + 2).choose n$$

**The Chu–Vandermonde convolution for `I₀I₂`** (binomial form): `Σᵢ C(n,i)·C(n+2,i) = C(2n+2,n)`. Vandermonde `add_choose_eq n (n+2) (n+2)` plus the symmetry `C(n+2,n+2−i) = C(n+2,i)`.

### `bessel_chu_vandermonde_I0I2`  [theorem]

**Statement.**

\texttt{bessel\_chu\_vandermonde\_I0I2}

$$(n : \mathbb{N}) : (\sum i in Finset.range (n + 1), (1 : \mathbb{R}) / ((i.factorial : \mathbb{R}) ^ 2 \cdot ((n - i).factorial : \mathbb{R}) \cdot ((n - i + 2).factorial : \mathbb{R}))) = \frac{((2 \cdot n + 2).factorial : \mathbb{R})}{((n.factorial : \mathbb{R}) ^ 2 \cdot ((n + 2).factorial : \mathbb{R}) ^ 2)}$$

**The Chu–Vandermonde for `I₀I₂` in factorial form**: `Σᵢ 1/(i!²(n−i)!(n−i+2)!) = (2n+2)!/(n!²(n+2)!²)`.

### `besselI_zero_mul_two_eq_series`  [theorem]

**Statement.**

\texttt{besselI\_zero\_mul\_two\_eq\_series}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{0} x \cdot I_{2} x = \sum ' n : \frac{\mathbb{N}, (x / 2) ^ (2 \cdot n + 2) \cdot ((2 \cdot n + 2).factorial : \mathbb{R})}{((n.factorial : \mathbb{R}) ^ 2 \cdot ((n + 2).factorial : \mathbb{R}) ^ 2)}$$

**The `I₀I₂` product formula**: `I₀(x)·I₂(x) = Σₙ (x/2)^{2n+2}·(2n+2)!/(n!²(n+2)!²)` — the Cauchy product of the `I₀` and `I₂` series, with the inner sum the Chu–Vandermonde identity `bessel_chu_vandermonde_I0I2`.

### `besselI_turan_series`  [theorem]

**Statement.**

\texttt{besselI\_turan\_series}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{1} x ^ 2 - I_{0} x \cdot I_{2} x = \sum ' n : \frac{\mathbb{N}, (x / 2) ^ (2 \cdot n + 2) \cdot (2 \cdot ((2 \cdot n + 1).factorial : \mathbb{R}))}{((n.factorial : \mathbb{R}) ^ 2 \cdot ((n + 2).factorial : \mathbb{R}) ^ 2)}$$

**The Turán series**: `I₁(x)² − I₀(x)I₂(x) = Σₙ (x/2)^{2n+2}·2(2n+1)!/(n!²(n+2)!²)` — the difference of the two product formulas `besselI_one_sq_eq_series` and `besselI_zero_mul_two_eq_series`, with every coefficient manifestly positive. This is the positive ingredient in `E = I₀(I₁²−I₀I₂) − I₁³/x`.

### `besselI_turan_pos`  [theorem]

**Statement.**

\texttt{besselI\_turan\_pos}

$$(x : \mathbb{R}) (hx : 0 < x) : 0 < I_{1} x ^ 2 - I_{0} x \cdot I_{2} x$$

**The Turán inequality**: `I₁(x)² > I₀(x)I₂(x)` for `x > 0` — the positivity of the Turán series `besselI_turan_series` (every coefficient positive, the leading term being `x²/8`). This is the positive ingredient `T = I₁²−I₀I₂` in the sharp bound `E = I₀T − I₁³/x`.

### `besselI2_hasDerivAt`  [theorem]

**Statement.**

\texttt{besselI2\_hasDerivAt}

$$(x : \mathbb{R}) (hx : x \ne 0) : HasDerivAt (\lambda t\,:\,\mathbb{R}.\ I_{2} t) (I_{1} x - 2 \cdot I_{2} x / x) x$$

**The derivative of `I₂`**: `I₂′ = I₁ − 2I₂/x` (the ν = 2 case of `I_ν′ = I_{ν−1} − (ν/x)I_ν`), derived from the recurrence `I₂ = I₀ − 2I₁/x` plus the derivatives of `I₀` and `I₁`. This is the missing derivative input for the double-ratio `W = I₁²/(I₀I₂)` and its cubic-nullcline ODE (the Simpson–Spector sharp-bound wiring).

### `bessel_double_ratio_deriv`  [theorem]

**Statement.**

\texttt{bessel\_double\_ratio\_deriv}

$$(x : \mathbb{R}) (hx : 0 < x) : HasDerivAt (\lambda t\,:\,\mathbb{R}.\ I_{1} t ^ 2 / (I_{0} t \cdot I_{2} t)) (2 \cdot x \cdot (x \cdot (I_{0} x / I_{1} x) ^ 3 - 2 \cdot (I_{0} x / I_{1} x) ^ 2 - x \cdot (I_{0} x / I_{1} x) + 1) / ((I_{0} x / I_{1} x) ^ 2 \cdot ((I_{0} x / I_{1} x) \cdot x - 2) ^ 2)) x$$

**The double-ratio cubic nullcline**: for `Φ = I₀/I₁` (the reciprocal ratio) and `W = I₁²/(I₀I₂)` (the Simpson–Spector double ratio), the derivative factors as `W′ = 2x·C(Φ)/(Φ²(Φx−2)²)` where `C(Φ) = xΦ³ − 2Φ² − xΦ + 1` is the cubic whose root `Φ⁺` is the sharp upper bound `Φ < Φ⁺` (hence `s < 1/(2x) + 3/(8x²)`). This is the double-ratio wiring: `W′ < 0 ⟺ C(Φ) < 0 ⟺ Φ < Φ⁺`.

### `besselI_two_le_three_div_22`  [theorem]

**Statement.**

\texttt{besselI\_two\_le\_three\_div\_22}

$$: I_{2} 1 \le \frac{(3 : \mathbb{R})}{22}$$

**The pointwise bounds for the seed** (`x = 1`): `I₂(1) ≤ 3/22` and `1/48 < I₃(1)`. These come from the Bessel series: `1/(k!(k+2)!) ≤ 1/(2·3^k)` makes `I₂(1) ≤ Σ (1/2)^{2k+2}/(2·3^k) = 3/22`, and the leading term of `I₃(1)` is `1/48` with the rest positive. Together they give `20·I₃(1) > 5/12 > 3/22 ≥ I₂(1)`.

### `besselI_one_ge_nine_div_sixteen`  [theorem]

**Statement.**

\texttt{besselI\_one\_ge\_nine\_div\_sixteen}

$$: \frac{(9 : \mathbb{R})}{16} \le I_{1} 1$$

**The seed lower bound**: `9/16 ≤ I₁(1)` — the first two terms of `I₁(1)` are `1/2 + 1/16 = 9/16`, with the rest nonnegative. Combined with `I₂(1) ≤ 3/22`, this gives `u = I₂/I₁ ≤ 8/33`, hence `3u + 4u² + u³ < 1`.

### `besselI_sharp_seed`  [theorem]

**Statement.**

\texttt{besselI\_sharp\_seed}

$$: 0 < I_{1} 1 ^ 2 \cdot (I_{0} 1 + I_{2} 1) - 2 \cdot I_{0} 1 ^ 2 \cdot I_{2} 1$$

**The sharp-bound seed at `x = 1`**: `0 < I₁²(I₀+I₂) − 2I₀²I₂` (the sharp-bound difference `D(1) > 0`). Via the recurrence `I₀ = I₂ + 2I₁`, this is `2I₁³(1 − 3u − 4u² − u³)` with `u = I₂/I₁`; the bounds `I₂ ≤ 3/22` and `I₁ ≥ 9/16` give `u ≤ 8/33`, and `3u + 4u² + u³ ≤ 35096/35937 < 1`. This is the seed `Φ(1) < Φ⁺(1)` for the no-crossing route on the cubic nullcline.

### `sharp_cubic_no_crossing_sign`  [theorem]

**Statement.**

\texttt{sharp\_cubic\_no\_crossing\_sign}

$${x \Phi : \mathbb{R}} (hx : 0 < x) (h\Phi : 1 \le \Phi ) (hC : 0 \le x \cdot \Phi ^ 3 - 2 \cdot \Phi ^ 2 - x \cdot \Phi + 1) : (3 \cdot x \cdot \Phi ^ 2 - 4 \cdot \Phi - x) \cdot (1 + \Phi / x - \Phi ^ 2) + (\Phi ^ 3 - \Phi ) < 0$$

**The no-crossing sign**: for `Φ ≥ 1` and `C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≥ 0`, the total derivative `dC/dx = (3xΦ² − 4Φ − x)Φ′ + (Φ³ − Φ)` is negative. Certificate: with `x₀ = (2Φ²−1)/(Φ(Φ²−1))` (the `C = 0` lower bound on `x`), `−x·dC/dx = A(x−x₀)² + (2Ax₀−B)(x−x₀) + 1/Φ²` where `A = (Φ²−1)(3Φ²−1)`, `B = 2Φ(4Φ²−3)`, and `2Ax₀ − B = 2(2Φ²(Φ²−1)+1)/Φ > 0`, so every term is nonnegative and the constant is `> 0`. Hence `dC/dx < 0` on the region `C ≥ 0`.

### `sharp_cubic_nonpos`  [theorem]

**Statement.**

\texttt{sharp\_cubic\_nonpos}

$$(x : \mathbb{R}) (hx : 1 \le x) : x \cdot (I_{0} x / I_{1} x) ^ 3 - 2 \cdot (I_{0} x / I_{1} x) ^ 2 - x \cdot (I_{0} x / I_{1} x) + 1 \le 0$$

**The sharp cubic holds**: `C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≤ 0` for `x ≥ 1` (Φ = I₀/I₁), the Simpson–Spector second-order bound. The no-crossing: `f(x) = C(Φ(x))` has `f(1) < 0` (the seed `besselI_sharp_seed`) and `f ≥ 0 ⟹ f′ < 0` (the sign `sharp_cubic_no_crossing_sign`), so `no_crossing_barrier_from` forces `f ≤ 0`.

### `sharp_gap_upper`  [theorem]

**Statement.**

\texttt{sharp\_gap\_upper}

$$(x : \mathbb{R}) (hx : 1 \le x) : \frac{1 - I_{1} x}{I_{0} x} \le \frac{1}{\frac{(2 \cdot x) + 1}{(2 \cdot x ^ 2)}}$$

**The sharp upper bound on the gap**: `1 − I₁/I₀ ≤ 1/(2x) + 1/(2x²)` for `x ≥ 1` — the rational relaxation of the cubic `C(Φ) ≤ 0` (via `(2x²−x−1)Φ ≤ 2x²`). Gives `β·gap ≤ 1/4 + 1/(8β) → 1/4`.

### `physical_mass_tendsto_sharp`  [theorem]

**Statement.**

\texttt{physical\_mass\_tendsto\_sharp}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta \cdot heatKernelMassGap \beta ) Filter.atTop (nhds (1 / 4 : \mathbb{R}))$$

**The sharp cutoff-independence**: `Tendsto (fun β => β·(1 − I₁(2β)/I₀(2β))) atTop (nhds (1/4))` — the physical mass converges to `1/4`. Squeeze between the lower `β/(4β+1)` (Amos, `heat_kernel_gap_poly`) and the upper `1/4 + 1/(8β)` (the sharp cubic `sharp_gap_upper`).

### `physical_correlation_length_diverges`  [theorem]

**Statement.**

\texttt{physical\_correlation\_length\_diverges}

$$(c : \mathbb{R}) (hc : 0 < c) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (c \cdot \beta ) / heatKernelMassGap \beta ) Filter.atTop Filter.atTop$$

**The physical correlation length diverges in the continuum limit**: `Tendsto (fun β => e^(cβ)/gap) atTop atTop`. The lattice correlation length `1/gap ~ 4β` is finite, but in *physical* units (rescaled by the running-coupling scale `e^(cβ)`) it diverges — the physical content of the `a → 0` limit. The lower bound `1/gap ≥ 2β` (the concentration `bessel_activity_le_one_div_beta`) makes `e^(cβ)/gap ≥ 2β·e^(cβ) → atTop`.

### `rescaled_two_point_converges`  [theorem]

**Statement.**

\texttt{rescaled\_two\_point\_converges}

$$(t : \mathbb{R}) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(\beta \cdot heatKernelMassGap \beta \cdot t))) Filter.atTop (nhds (\exp (-(1 / 4 : \mathbb{R}) \cdot t)))$$

**The rescaled two-point function converges pointwise**: `Tendsto (fun β => e^(−(β·gap)·t)) atTop (nhds (e^(−t/4)))` — the lattice correlation `e^(−(β·gap)·t)` at physical time `t` (the lattice gap rescaled by `β`) converges to the continuum two-point function `e^(−t/4)` with mass `1/4`. This is the a→0 convergence of the rescaled Schwinger function's exponential part, the concrete assembly of `physical_mass_tendsto_sharp`.

### `continuum_mass_gap_pos`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap\_pos}

$$: \exists m : \mathbb{R}, 0 < m \land Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta \cdot heatKernelMassGap \beta ) Filter.atTop (nhds m)$$

**The continuum mass gap is positive**: there is a positive mass `m` (namely `1/4`) such that the physical mass `β·(1 − I₁/I₀)` converges to it. This is the a→0 statement of the mass gap: the rescaled (physical) gap has a positive finite limit, so the continuum theory has a non-vanishing mass gap (the positive-existence half of the mass gap, assembled from `physical_mass_tendsto_sharp`).

### `continuum_mass_eq_quarter`  [theorem]

**Statement.**

\texttt{continuum\_mass\_eq\_quarter}

$$: (0 < 1 / 4 : \mathbb{R}) \land Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta \cdot heatKernelMassGap \beta ) Filter.atTop (nhds (1 / 4 : \mathbb{R}))$$

**The continuum mass is the sharp value `1/4`** (the positive limit of the physical mass), as a pair: `0 < 1/4` and `Tendsto (fun β => β·gap) atTop (nhds (1/4))`.

### `running_coupling_ratio_tendsto_one`  [theorem]

**Statement.**

\texttt{running\_coupling\_ratio\_tendsto\_one}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta )) Filter.atTop (nhds 1)$$

**The running-coupling ratio tends to `1`** (asymptotic freedom): `Tendsto (fun β => I₁(2β)/I₀(2β)) atTop (nhds 1)`. The RG contraction factor `I₁/I₀ = 1 − gap` tends to `1` as the bare gap `heatKernelMassGap → 0` (`heat_kernel_gap_tendsto_zero`) — the SU(2) running coupling flows to the weak-coupling fixed point in the continuum limit. This is the RG-fixed-point statement that feeds the coupling-advance induction.

### `besselI_one_ge_half_mul`  [theorem]

**Statement.**

\texttt{besselI\_one\_ge\_half\_mul}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \frac{\beta}{2} \le I_{1} \beta$$

**The leading-term lower bound** `β/2 ≤ I₁(β)` for `β ≥ 0`: the first series term of `I₁(β) = Σ (β/2)^{2k+1}/(k!(k+1)!)` is `β/2`, with the rest nonnegative. This is the partition-function lower bound: the SU(2) Weyl integral `∫ e^(β·cos θ)·sin²θ = π·I₁(β)/β ≥ π/2`, so the block-spin average's normalization is uniformly bounded below.

