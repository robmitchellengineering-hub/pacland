# ReflectionPositivity
## Overview: The cosine kernel is positive-definite (the reflection-positivity input)

The SU(2) Wilson heat kernel is `exp(2β·cos θ)` on the diagonal torus `g = diag(e^{iθ}, e^{-iθ})`.
Its reflection positivity (OS3) is the statement that this kernel is positive-definite, and the
underlying fact is that the **cosine kernel** `cos(θ_i − θ_j)` is positive-definite (the rank-one
factorization `|Σ c_i e^{iθ_i}|² ≥ 0`). This file proves that real-form identity.

### `cos_kernel_posdef`  [theorem]

**Statement.**

\texttt{cos\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot \cos (\theta i - \theta j)$$

**The cosine kernel is positive-definite** (the reflection-positivity input): for any finite set of angles and real coefficients, `Σ_{i,j} c_i c_j · cos(θ_i − θ_j) ≥ 0`. This is the rank-one factorization `|Σ c_i e^{iθ_i}|² ≥ 0`, written in real form. It is the kernel whose exponential is the SU(2) Wilson heat kernel.

### `one_plus_cos_two_posdef`  [theorem]

**Statement.**

\texttt{one\_plus\_cos\_two\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot (1 + \cos (2 \cdot (\theta i - \theta j)))$$

**The `1 + cos(2·)` kernel is positive-definite** — the sum of the constant kernel `(Σ c)²` and the `cos(2·)` kernel `(Σ c cos 2θ)² + (Σ c sin 2θ)²`, both non-negative. No division, so the double-sum normalisation is cheap (it mirrors `cos_kernel_posdef`).

### `cos_sq_posdef`  [theorem]

**Statement.**

\texttt{cos\_sq\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot (\cos (\theta i - \theta j)) ^ 2$$

**cos² is positive-definite** — `cos²x = (1 + cos 2x)/2`, half of the already-proved `1 + cos(2·)` kernel.

### `cos_mul_cos_n`  [theorem]

**Statement.**

\texttt{cos\_mul\_cos\_n}

$$(\theta : \mathbb{R}) (n : \mathbb{R}) : \cos \theta \cdot \cos (n \cdot \theta ) = \frac{(\cos ((n + 1) \cdot \theta ) + \cos ((n - 1) \cdot \theta ))}{2}$$

**The product-to-sum identity** (real angle `n`, no `ℕ`-smul coercion): `cos θ · cos(nθ) = (cos((n+1)θ) + cos((n−1)θ))/2` — the building block of the Chebyshev recursion that expresses `cos^m` as a non-negative sum of `cos(k·)` kernels.

### `cos_cube_eq`  [theorem]

**Statement.**

\texttt{cos\_cube\_eq}

$$(\theta : \mathbb{R}) : \cos \theta ^ 3 = \frac{(3 \cdot \cos \theta + \cos (3 \cdot \theta ))}{4}$$

**cos³ = (3·cos θ + cos 3θ)/4** — the Chebyshev reduction for `n = 3`, from the product-to-sum.

### `cheb`  [noncomputable def]

**Statement.**

\texttt{cheb}

$$: \mathbb{N} \to \mathbb{N} \to \mathbb{R} | 0, 0 \Rightarrow 1 | 0, \_ \Rightarrow 0 | n + 1, 0 \Rightarrow cheb n 1 / 2 | n + 1, 1 \Rightarrow (2 \cdot cheb n 0 + cheb n 2) / 2 | n + 1, k + 2 \Rightarrow (cheb n (k + 1) + cheb n (k + 3)) / 2 /-- \cdot \cdot The Chebyshev coefficients are non-negative \cdot \cdot — the recursion averages non-negative values, so `0 \le cheb n k` for all `n, k`. -/ theorem cheb_nonneg (n k : \mathbb{N}) : 0 \le cheb n k$$

**The Chebyshev coefficients** — `cheb n k` is the coefficient of `cos(kθ)` in `cos^n(θ)`, defined by the recursion `cos^{n+1} = cos·cos^n` and the product-to-sum. All coefficients are `≥ 0` (proved next), which is what makes the Wilson heat kernel positive-definite.

### `cheb_nonneg`  [theorem]

**Statement.**

\texttt{cheb\_nonneg}

$$(n k : \mathbb{N}) : 0 \le cheb n k$$

**The Chebyshev coefficients are non-negative** — the recursion averages non-negative values, so `0 ≤ cheb n k` for all `n, k`.

### `cos_pow_rankone`  [theorem]

**Statement.**

\texttt{cos\_pow\_rankone}

$$(n : \mathbb{N}) (\theta i \theta j : \mathbb{R}) : \cos (\theta i - \theta j) ^ n = \sum m \in Finset.range (n + 1), (n.choose m : \mathbb{R}) \cdot (\cos \theta i ^ m \cdot \sin \theta i ^ (n - m)) \cdot (\cos \theta j ^ m \cdot \sin \theta j ^ (n - m))$$

**The binomial rank-one expansion** (the finite route, no Chebyshev reindexing): `cos(θᵢ−θⱼ)ⁿ = Σ_{m≤n} (n choose m)·fₘ(θᵢ)·fₘ(θⱼ)` with `fₘ(θ) = cosᵐθ·sinⁿ⁻ᵐθ` — the binomial theorem applied to `cos(θᵢ−θⱼ) = cos θᵢ·cos θⱼ + sin θᵢ·sin θⱼ`, a *finite* sum of rank-one kernels with positive coefficients.

### `rank_one_posdef`  [theorem]

**Statement.**

\texttt{rank\_one\_posdef}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (f : \alpha \to \mathbb{R}) (c : \alpha \to \mathbb{R}) : 0 \le \sum i : \alpha , \sum j : \alpha , c i \cdot c j \cdot (f i \cdot f j)$$

**The rank-one kernel is positive-definite**: `Σ cᵢ cⱼ fᵢ·fⱼ = (Σ cᵢ fᵢ)² ≥ 0`.

