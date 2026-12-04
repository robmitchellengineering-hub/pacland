# CosPowers
## Overview: Powers of the cosine kernel are positive-definite (the multi-angle input)

The Wilson heat kernel `exp(2β·cos θ)` is a power series in the cosine kernel. This file proves the
building blocks: the constant kernel, the doubled-angle cosine kernel, the square, and the product of
two cosine kernels are all positive-definite. Together with the closure facts (#501), this lifts the
cosine-kernel positivity (#500) toward the full heat kernel.

### `cos_mul_cos`  [theorem]

**Statement.**

\texttt{cos\_mul\_cos}

$$(a b : \mathbb{R}) : \cos a \cdot \cos b = \frac{(\cos (a + b) + \cos (a - b))}{2}$$

The product-to-sum identity: `cos a · cos b = (cos(a+b) + cos(a−b))/2`.

### `const_kernel_posdef`  [theorem]

**Statement.**

\texttt{const\_kernel\_posdef}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] : PosDefKernel (\lambda \_\,\_\,:\,\alpha .\ (1 : \mathbb{R}))$$

The constant kernel is positive-definite: `Σ c_i c_j = (Σ c_i)² ≥ 0`.

### `cos_double_posdef`  [theorem]

**Statement.**

\texttt{cos\_double\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ \cos (2 \cdot (\theta i - \theta j)))$$

The cosine kernel with a doubled angle is positive-definite (via #500).

### `cos_sq_kernel_posdef`  [theorem]

**Statement.**

\texttt{cos\_sq\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^2)$$

**The square of the cosine kernel is positive-definite** — the double-angle turns `cos²` into the positive combination `(1 + cos(2θ))/2`.

### `cos_product_posdef`  [theorem]

**Statement.**

\texttt{cos\_product\_posdef}

$${m : \mathbb{N}} (\theta \varphi : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ \cos (\theta i - \theta j) \cdot \cos (\varphi i - \varphi j))$$

**The pointwise product of two cosine kernels is positive-definite**: the product-to-sum turns `cos(θ_i−θ_j)·cos(φ_i−φ_j)` into the positive combination of two cosine kernels.

### `heat_kernel_truncated_posdef`  [theorem]

**Statement.**

\texttt{heat\_kernel\_truncated\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : PosDefKernel (\lambda i\,j.\ (1 : \mathbb{R}) + (2 \cdot \beta ) \cdot \cos (\theta i - \theta j) + ((2 \cdot \beta )^2 / 2) \cdot (\cos (\theta i - \theta j))^2)$$

**The truncated Wilson heat kernel is positive-definite** (the OS3 reflection positivity, first three terms): `1 + 2β·cos + 2β²·cos²` is PSD for `β ≥ 0`, as a non-negative combination of the positive-definite constant, cosine, and cosine-squared kernels.

### `cos_scaled_posdef`  [theorem]

**Statement.**

\texttt{cos\_scaled\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (k : \mathbb{N}) : PosDefKernel (\lambda i\,j.\ \cos ((k : \mathbb{R}) \cdot (\theta i - \theta j)))$$

The scaled cosine kernel `cos(k·(θ_i−θ_j))` is positive-definite (via #500).

### `cos_cube_expansion`  [theorem]

**Statement.**

\texttt{cos\_cube\_expansion}

$$(\theta : \mathbb{R}) : (\cos \theta )^3 = \frac{(3 \cdot \cos \theta + \cos (3 \cdot \theta ))}{4}$$

The triple-angle expansion: `cos³(θ) = (3cos θ + cos 3θ)/4`.

### `cos_cube_posdef`  [theorem]

**Statement.**

\texttt{cos\_cube\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^3)$$

**The cube of the cosine kernel is positive-definite** — the triple-angle turns `cos³` into the positive combination `(3cos θ + cos 3θ)/4`.

### `cos_four_expansion`  [theorem]

**Statement.**

\texttt{cos\_four\_expansion}

$$(\theta : \mathbb{R}) : (\cos \theta )^4 = \frac{(3 + 4 \cdot \cos (2 \cdot \theta ) + \cos (4 \cdot \theta ))}{8}$$

The quadruple-angle expansion: `cos⁴(θ) = (3 + 4cos 2θ + cos 4θ)/8`.

### `cos_four_posdef`  [theorem]

**Statement.**

\texttt{cos\_four\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^4)$$

**The fourth power of the cosine kernel is positive-definite** — the quadruple-angle turns `cos⁴` into the positive combination `(3 + 4cos 2θ + cos 4θ)/8`.

### `heat_kernel_truncated_posdef_gen`  [theorem]

**Statement.**

\texttt{heat\_kernel\_truncated\_posdef\_gen}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (N : \mathbb{N}) (hcos : \forall n, PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^n)) : PosDefKernel (\lambda i\,j.\ \sum n : Fin (N+1), ((2 \cdot \beta )^(n.1) / (n.1.factorial : \mathbb{R})) \cdot (\cos (\theta i - \theta j))^(n.1))$$

**The general truncated Wilson heat kernel is positive-definite** (first N+1 terms): `Σ_{n=0}^{N} (2β)^n/n!·cos^n` is PSD for `β ≥ 0`, a non-negative combination of the PSD `cos^n`.

### `real_exp_eq_tsum`  [theorem]

**Statement.**

\texttt{real\_exp\_eq\_tsum}

$$(x : \mathbb{R}) : \exp x = \sum ' n : \frac{\mathbb{N}, x^n}{(n.factorial : \mathbb{R})}$$

`Real.exp x = ∑' n, x^n/n!` (the Taylor series, via `NormedSpace.exp_eq_tsum`).

### `heat_kernel_posdef_of_cos_pow`  [theorem]

**Statement.**

\texttt{heat\_kernel\_posdef\_of\_cos\_pow}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (hcos : \forall n, PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^n)) : PosDefKernel (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The full Wilson heat kernel is positive-definite** (OS3), parametric in the `cos^n` PSD.

### `cos_mul_cos_nat`  [theorem]

**Statement.**

\texttt{cos\_mul\_cos\_nat}

$$(m : \mathbb{N}) (\theta : \mathbb{R}) : \cos (((m + 1 : \mathbb{N}) : \mathbb{R}) \cdot \theta ) \cdot \cos \theta = \frac{(\cos (((m + 2 : \mathbb{N}) : \mathbb{R}) \cdot \theta ) + \cos ((m : \mathbb{R}) \cdot \theta ))}{2}$$

The recurrence `cos((m+1)θ)·cos θ = (cos((m+2)θ) + cos(mθ))/2` for `m : ℕ`.

### `IsPosCosComb`  [def]

**Statement.**

\texttt{IsPosCosComb}

$$(n : \mathbb{N}) (f : \mathbb{R} \to \mathbb{R}) : Prop$$

A function is a non-negative combination of the cosines `cos(m·θ)` for `m ≤ n`.

### `isPosCosComb_one`  [theorem]

**Statement.**

\texttt{isPosCosComb\_one}

$$: IsPosCosComb 1 (\lambda \theta .\ \cos \theta )$$

The base case: `cos θ` is itself a positive cosine combination (`n = 1`).

### `posdef_finset_sum`  [theorem]

**Statement.**

\texttt{posdef\_finset\_sum}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] {\iota : \mathrm{Type}} (s : Finset \iota ) (K : \iota \to \alpha \to \alpha \to \mathbb{R}) (w : \iota \to \mathbb{R}) (hw : \forall i, 0 \le w i) (hK : \forall i, PosDefKernel (K i)) : PosDefKernel (\lambda a\,b.\ \sum i \in s, w i \cdot K i a b)$$

PSD is closed under finite non-negative combinations.

### `cos_summand_split`  [lemma]

**Statement.**

\texttt{cos\_summand\_split}

$$(a : \mathbb{N} \to \mathbb{R}) (\theta : \mathbb{R}) (m : \mathbb{N}) : a (m + 1) \cdot ((\cos (((m + 2 : \mathbb{N}) : \mathbb{R}) \cdot \theta ) + \cos ((m : \mathbb{R}) \cdot \theta )) / 2) = (1 / 2) \cdot (a (m + 1) \cdot \cos (((m + 2 : \mathbb{N}) : \mathbb{R}) \cdot \theta )) + (1 / 2) \cdot (a (m + 1) \cdot \cos ((m : \mathbb{R}) \cdot \theta ))$$

Splitting a scaled sum of cosines: `a·((cos X + cos Y)/2) = (1/2)·a·cos X + (1/2)·a·cos Y`.

### `isPosCosComb_step`  [theorem]

**Statement.**

\texttt{isPosCosComb\_step}

$${n : \mathbb{N}} {f : \mathbb{R} \to \mathbb{R}} (h : IsPosCosComb n f) : IsPosCosComb (n + 1) (\lambda \theta .\ f \theta \cdot \cos \theta )$$

The induction step: if `f` is a positive cosine combination, so is `f · cos`.

### `isPosCosComb_all`  [theorem]

**Statement.**

\texttt{isPosCosComb\_all}

$$(n : \mathbb{N}) : IsPosCosComb n (\lambda \theta .\ (\cos \theta ) ^ n)$$

Every power of the cosine is a positive cosine combination.

### `heat_kernel_posdef`  [theorem]

**Statement.**

\texttt{heat\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : PosDefKernel (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The full Wilson heat kernel is positive-definite** (the OS3 reflection positivity of the SU(2) Wilson measure): `exp(2β·cos(θ_i−θ_j))` is PSD for `β ≥ 0`. This is the complete theorem — the general `cos^n` PSD feeds the assembly `heat_kernel_posdef_of_cos_pow`, with no hypotheses left.

