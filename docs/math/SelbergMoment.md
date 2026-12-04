# SelbergMoment
## Overview: The Selberg second moment for SU(N): the Gaussian measure-theoretic step

This file closes the *measure-theoretic* half of the SU(N) Selberg second moment

  `⟨Σ_j θ_j²⟩ = (N²−1)/β`

under the Weyl weight `∏_{i<j}(θ_i−θ_j)² · e^(−β·Σ_j θ_j²/2)` on the traceless torus `Σ_j θ_j = 0`
(the SU(N) Cartan subalgebra). The algebraic half — the identity `Σ_{i,j}(θ_i−θ_j)² = 2N·Σθ² − 2(Σθ)²`
and its traceless form `= 2N·Σθ²`, the pair count `2·#{i<j} = N(N−1)`, the squared Vandermonde and its
homogeneity, and the fundamental-theorem form `∫(x²−1)e^(−x²/2) = [−x·e^(−x²/2)]` — is already landed in
`SuNMassGap.lean`; it is NOT re-derived here.

What this file proves (all `no sorry`):

* `integral_sq_exp_neg_mul_sq` : `∫ x²·e^(−b x²) dx = √(π/b)/(2b)` — the unnormalized 1D second moment,
  derived from Mathlib's Gaussian-measure variance (`variance_fun_id_gaussianReal`) and its pdf.
* `gaussian_moment_ratio` : `∫ x²·e^(−b x²) / ∫ e^(−b x²) = 1/(2b)` — the 1D moment ratio.
* `gaussian_moment_ratio_beta` : the same ratio in the physics normalization `e^(−β x²/2)`, namely `1/β`.
* `gaussian_moment_eq_one` : `∫ (x²−1)·e^(−x²/2) dx = 0` — the zero-integral form.
* `suN_gaussian_second_moment` : the **unconstrained** N-dimensional Gaussian lift `⟨Σθ²⟩ = N/(2b)` on
  `ℝ^N` with weight `e^(−b Σθ²)` (no Weyl Vandermonde, no traceless constraint), via Fubini
  (`integral_fintype_prod_volume_eq_prod`).

The remaining step to the *full* Weyl moment `(N²−1)/β` is NOT closed here because Mathlib has no
Selberg/Mehta/GUE eigenvalue integral. The precise missing fact and the minimal statement it would need
are recorded at the bottom of this file (`-- MISSING MATHLIB FACT`).

### `integral_sq_exp_neg_mul_sq`  [theorem]

**Statement.**

\texttt{integral\_sq\_exp\_neg\_mul\_sq}

$$(b : \mathbb{R}) (hb : 0 < b) : \int x : \mathbb{R}, x ^ 2 \cdot \exp (-b \cdot x ^ 2) = \frac{\sqrt (\pi / b)}{(2 \cdot b)}$$

**The 1D Gaussian second moment** — `∫ x²·e^(−b x²) dx = √(π/b)/(2b)` for `b > 0` (the unnormalized second moment; Mathlib's `integral_gaussian` is the `b`-normalized zero-th moment `√(π/b)`). The proof routes through the Gaussian probability measure `gaussianReal 0 v` with `v = 1/(2b)`: its variance is `v` (`variance_fun_id_gaussianReal`), its mean is `0` (`integral_id_gaussianReal`), so `∫ x² ∂gaussianReal = v`; the density `gaussianPDFReal` turns that into the stated Lebesgue integral.

### `gaussian_moment_ratio`  [theorem]

**Statement.**

\texttt{gaussian\_moment\_ratio}

$$(b : \mathbb{R}) (hb : 0 < b) : \frac{(\int x : \mathbb{R}, x ^ 2 \cdot \exp (-b \cdot x ^ 2))}{(\int x : \mathbb{R}, \exp (-b \cdot x ^ 2))} = \frac{1}{(2 \cdot b)}$$

**The 1D Gaussian moment ratio** — `∫ x²·e^(−b x²) / ∫ e^(−b x²) = 1/(2b)` for `b > 0`.

### `gaussian_moment_ratio_beta`  [theorem]

**Statement.**

\texttt{gaussian\_moment\_ratio\_beta}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \frac{(\int x : \mathbb{R}, x ^ 2 \cdot \exp (-(\beta \cdot x ^ 2) / 2))}{(\int x : \mathbb{R}, \exp (-(\beta \cdot x ^ 2) / 2))} = \frac{1}{\beta}$$

**The 1D Gaussian moment ratio in the physics normalization `e^(−β x²/2)`** — the ratio is `1/β`. This is the literal 1D form of the GOAL: with `β` in the exponent as in the Weyl weight, each Cartan angle contributes `1/β` to the second moment.

### `gaussian_moment_eq_one`  [theorem]

**Statement.**

\texttt{gaussian\_moment\_eq\_one}

$$: \int x : \mathbb{R}, (x ^ 2 - 1) \cdot \exp (-(x ^ 2) / 2) = 0$$

**`∫ (x² − 1)·e^(−x²/2) dx = 0` over `ℝ`** — the equivalent zero-integral form of the 1D moment (the `β = 1` case of the ratio, which the GOAL lists as the alternative statement).

### `prod_ite_const`  [lemma]

**Statement.**

\texttt{prod\_ite\_const}

$$(N : \mathbb{N}) (j : Fin N) (M Z : \mathbb{R}) : (\prod k : Fin N, (if k = j then M else Z)) = M \cdot Z ^ (N - 1)$$

**The pair count product form** — `∏_k (if k = j then M else Z) = M · Z^(N−1)` (one `M` at `k = j`, `N−1` copies of `Z` elsewhere). The bookkeeping behind the coordinate Fubini split.

### `exp_neg_b_sum_sq`  [lemma]

**Statement.**

\texttt{exp\_neg\_b\_sum\_sq}

$$(N : \mathbb{N}) (b : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) : \exp (-b \cdot (\sum j : Fin N, \theta j ^ 2)) = \prod j : Fin N, \exp (-b \cdot \theta j ^ 2)$$

**The SU(N) Gaussian weight factorizes over the Cartan angles** — `e^(−b Σθ²) = ∏_j e^(−b θ_j²)`. This is the reason the unconstrained Gaussian measure is a product measure, hence the Fubini lift.

### `sq_mul_exp_neg_b_sum_sq_eq_prod`  [lemma]

**Statement.**

\texttt{sq\_mul\_exp\_neg\_b\_sum\_sq\_eq\_prod}

$$(N : \mathbb{N}) (b : \mathbb{R}) (j : Fin N) (\theta : Fin N \to \mathbb{R}) : \theta j ^ 2 \cdot \exp (-b \cdot (\sum k : Fin N, \theta k ^ 2)) = \prod k : Fin N, ((if k = j then \theta k ^ 2 else 1) \cdot \exp (-b \cdot \theta k ^ 2))$$

**Pointwise coordinate split** — `θ_j² · e^(−b Σθ²)` is the product over `k` of `e^(−b θ_k²)` for `k ≠ j` and `θ_j²·e^(−b θ_j²)` at `k = j`. This is the identity that lets Fubini pull the `j`-th second moment out of the product.

### `integrable_sq_mul_exp`  [lemma]

**Statement.**

\texttt{integrable\_sq\_mul\_exp}

$$(N : \mathbb{N}) (b : \mathbb{R}) (hb : 0 < b) (j : Fin N) : Integrable (\lambda \theta \,:\,Fin\,N\,\to \,\mathbb{R}.\ \theta j ^ 2 \cdot \exp (-b \cdot (\sum k : Fin N, \theta k ^ 2)))$$

**Integrability of `θ_j² · e^(−b Σθ²)` on `ℝ^N`** — each coordinate factor is a Gaussian moment, so the product is integrable (`Integrable.fintype_prod`).

### `integral_sq_coord_gaussian`  [lemma]

**Statement.**

\texttt{integral\_sq\_coord\_gaussian}

$$(N : \mathbb{N}) (b : \mathbb{R}) (hb : 0 < b) (j : Fin N) : \int \theta : Fin N \to \mathbb{R}, \theta j ^ 2 \cdot \exp (-b \cdot (\sum k : Fin N, \theta k ^ 2)) = (\int x : \mathbb{R}, x ^ 2 \cdot \exp (-b \cdot x ^ 2)) \cdot (\int x : \mathbb{R}, \exp (-b \cdot x ^ 2)) ^ (N - 1)$$

**The `j`-th coordinate second moment** — `∫ θ_j² · e^(−b Σθ²) dθ = M · Z^(N−1)` where `M = ∫ x² e^(−b x²)` and `Z = ∫ e^(−b x²)`. The `j`-th coordinate carries the second moment; the other `N−1` coordinates each contribute a Gaussian normalization factor.

### `suN_gaussian_second_moment`  [theorem]

**Statement.**

\texttt{suN\_gaussian\_second\_moment}

$$(N : \mathbb{N}) (b : \mathbb{R}) (hb : 0 < b) (hN : 1 \le N) : \frac{(\int \theta : Fin N \to \mathbb{R}, (\sum j : Fin N, \theta j ^ 2) \cdot \exp (-b \cdot (\sum j : Fin N, \theta j ^ 2)))}{(\int \theta : Fin N \to \mathbb{R}, \exp (-b \cdot (\sum j : Fin N, \theta j ^ 2)))} = \frac{(N : \mathbb{R})}{(2 \cdot b)}$$

**The SU(N) unconstrained Gaussian second moment** — on `ℝ^N` with weight `e^(−b Σθ²)` (no Weyl Vandermonde, no traceless constraint), `⟨Σ θ_j²⟩ = N/(2b)`. This is the baseline: each of the `N` free Cartan angles contributes `1/(2b)`. The Weyl measure (Vandermonde factor + traceless constraint) corrects this from `N` to `N²−1` (the adjoint dimension) — see the MISSING MATHLIB FACT note below.

### `suN_gaussian_second_moment_beta`  [theorem]

**Statement.**

\texttt{suN\_gaussian\_second\_moment\_beta}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (h\beta : 0 < \beta ) (hN : 1 \le N) : \frac{(\int \theta : Fin N \to \mathbb{R}, (\sum j : Fin N, \theta j ^ 2) \cdot \exp (-(\beta \cdot (\sum j : Fin N, \theta j ^ 2)) / 2))}{(\int \theta : Fin N \to \mathbb{R}, \exp (-(\beta \cdot (\sum j : Fin N, \theta j ^ 2)) / 2))} = \frac{(N : \mathbb{R})}{\beta}$$

**The SU(N) unconstrained Gaussian second moment in the physics normalization `e^(−β Σθ²/2)`** — `⟨Σ θ_j²⟩ = N/β`. The `b`-form of `suN_gaussian_second_moment` at `b = β/2`.

### `trace_mul_eq_sum`  [lemma]

**Statement.**

\texttt{trace\_mul\_eq\_sum}

$$(N : \mathbb{N}) (H : Matrix (Fin N) (Fin N) \mathbb{C}) : (H \cdot H).trace = \sum i : Fin N, \sum j : Fin N, H i j \cdot H j i$$

**The trace of a matrix square is the sum of the entry products** — `Tr(H²) = Σ_{i,j} H_ij·H_ji`.

### `trace_mul_self_re_eq_sum_normSq`  [lemma]

**Statement.**

\texttt{trace\_mul\_self\_re\_eq\_sum\_normSq}

$$(N : \mathbb{N}) (H : Matrix (Fin N) (Fin N) \mathbb{C}) (hH : H.IsHermitian) : ((H \cdot H).trace).re = \sum i : Fin N, \sum j : Fin N, Complex.normSq (H i j)$$

**The real part of the trace of the square of a Hermitian matrix is the sum of the squared moduli** — `Re(Tr(H²)) = Σ_{i,j} |H_ij|²`. The Hermitian Frobenius step of the matrix-model derivation.

