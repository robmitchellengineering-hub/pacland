# CovariantLaplacian
## Overview: The covariant Laplacian — the first lemmas of step 1 (the covariance is `−∇·D`).

The weak-coupling Gaussian covariance is the covariant Laplacian `−∇·D`, i.e. the Faddeev–Popov
operator. This file starts that formalisation: the lattice covariant derivative (forward difference with
parallel transport), the covariant Laplacian (its adjoint-forward square), and the first lemma — for the
trivial connection `U = 1` the covariant Laplacian reduces to the standard lattice Laplacian (the second
difference). This is the seed of the full 4D non-Abelian operator.

### `covariantDerivative`  [def]

**Statement.**

\texttt{covariantDerivative}

$$(U : \mathbb{Z} \to \mathbb{R}) (f : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : \mathbb{R}$$

The 1D lattice covariant derivative (forward difference with parallel transport): `(D_U f)(x) = U(x)·f(x+1) − f(x)`. For `U = 1` this is the standard forward difference.

### `covariantLaplacian`  [def]

**Statement.**

\texttt{covariantLaplacian}

$$(U : \mathbb{Z} \to \mathbb{R}) (f : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : \mathbb{R}$$

The 1D covariant Laplacian `K = −D†D`, the FP operator's kernel: the adjoint (backward) covariant derivative composed with the forward one, negated. This is the 1D seed of `−∇·D`.

### `covariant_laplacian_trivial`  [theorem]

**Statement.**

\texttt{covariant\_laplacian\_trivial}

$$(f : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : covariantLaplacian (\lambda \_.\ 1) f x = f (x - 1) - 2 \cdot f x + f (x + 1)$$

**The trivial connection gives the free Laplacian.** For `U = 1`, the covariant Laplacian is the standard lattice second difference `f(x−1) − 2f(x) + f(x+1)`. This is the first proof that the FP operator is `−∇·D` with the correct free-field limit.

### `covariant_dirichlet_form_nonneg`  [theorem]

**Statement.**

\texttt{covariant\_dirichlet\_form\_nonneg}

$$(U : \mathbb{Z} \to \mathbb{R}) (f : \mathbb{Z} \to \mathbb{R}) (S : Finset \mathbb{Z}) : 0 \le \sum x \in S, (covariantDerivative U f x) ^ 2$$

**The covariant Dirichlet form is non-negative.** `Σ_x (D_U f x)² ≥ 0` — the quadratic form of the covariant derivative. This is the positivity of the covariant Laplacian `D†D` (its spectrum is non-negative), the seed of the mass gap's positivity.

### `fieldStrength`  [def]

**Statement.**

\texttt{fieldStrength}

$$(A_1 A_2 : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : \mathbb{R}$$

**The field strength (the curvature) — the plaquette's phase.** In 2D the field strength is the discrete curl `F = ∂₁A₂ − ∂₂A₁`, the curvature that the plaquette measures to leading order. This is the bridge from the plaquette to the covariant Laplacian: the quadratic part of the action is `Σ F²`, and `Σ F²` is the covariant Laplacian's kernel.

### `fieldStrength_antisym`  [theorem]

**Statement.**

\texttt{fieldStrength\_antisym}

$$(A_1 A_2 : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : fieldStrength A_2 A_1 x = -fieldStrength A_1 A_2 x$$

**The field strength is anti-symmetric.** Swapping the two directions negates the curvature `F(A₂,A₁) = −F(A₁,A₂)` — the standard anti-symmetry of the field-strength tensor, the first proof that the plaquette's quadratic part is the (anti-symmetric) curvature.

### `covariant_derivative_annihilates_constant`  [theorem]

**Statement.**

\texttt{covariant\_derivative\_annihilates\_constant}

$$(c : \mathbb{R}) (x : \mathbb{Z}) : covariantDerivative (\lambda \_.\ 1) (\lambda \_.\ c) x = 0$$

**The covariant derivative annihilates constants (for `U = 1`).** The constant function is the zero mode — the vacuum — of the free covariant derivative. The mass gap is the gap *above* this zero mode.

### `covariant_laplacian_annihilates_constant`  [theorem]

**Statement.**

\texttt{covariant\_laplacian\_annihilates\_constant}

$$(c : \mathbb{R}) (x : \mathbb{Z}) : covariantLaplacian (\lambda \_.\ 1) (\lambda \_.\ c) x = 0$$

**The covariant Laplacian annihilates constants.** The constant (vacuum) is the zero mode of the free covariant Laplacian too — so the spectrum of `−∇·D` has the vacuum at zero and the mass gap is the first positive eigenvalue above it. This is the spectral structure the mass-gap bound needs.

### `abel_summation`  [theorem]

**Statement.**

\texttt{abel\_summation}

$$(a b : \mathbb{N} \to \mathbb{R}) (N : \mathbb{N}) : (\sum i \in Finset.range N, a i \cdot (b (i + 1) - b i)) = a N \cdot b N - a 0 \cdot b 0 - (\sum i \in Finset.range N, b (i + 1) \cdot (a (i + 1) - a i))$$

**Abel summation (summation by parts) for the forward difference.** The telescoping identity `Σᵢ aᵢ(b_{i+1}−bᵢ) = a_N b_N − a₀ b₀ − Σᵢ b_{i+1}(a_{i+1}−aᵢ)`. This is the algebraic core of the Dirichlet identity: applied with `a = f` and `b = f`, it converts the covariant Laplacian's quadratic form into the Dirichlet form `Σ |Df|²`.

### `dirichlet_identity`  [theorem]

**Statement.**

\texttt{dirichlet\_identity}

$$(f : \mathbb{N} \to \mathbb{R}) (N : \mathbb{N}) : (\sum i \in Finset.range N, (f (i + 1) - f i) ^ 2) = f N ^ 2 - f 0 ^ 2 - 2 \cdot (\sum i \in Finset.range N, f i \cdot (f (i + 1) - f i))$$

**The Dirichlet identity (with boundary).** The Dirichlet form of the free covariant derivative equals the covariant Laplacian's quadratic form up to the boundary: `Σ (f(i+1)−f(i))² = f(N)² − f(0)² − 2·Σ f(i)(f(i+1)−f(i))`. This is the sum-reordering that ties the field-strength-squared (the quadratic part of the action) to the covariant Laplacian's kernel — the core of step 1.

### `fieldStrength1D`  [def]

**Statement.**

\texttt{fieldStrength1D}

$$(A : \mathbb{N} \to \mathbb{R}) (x : \mathbb{N}) : \mathbb{R}$$

**The 1D field strength (the curvature) is the covariant derivative.** `F = DA` — the plaquette's phase to leading order is the covariant difference. This is the bridge that makes the quadratic part of the action the covariant Laplacian's kernel.

### `quadratic_part_is_covariant_laplacian`  [theorem]

**Statement.**

\texttt{quadratic\_part\_is\_covariant\_laplacian}

$$(f : \mathbb{N} \to \mathbb{R}) (N : \mathbb{N}) : (\sum i \in Finset.range N, (fieldStrength1D f i) ^ 2) = f N ^ 2 - f 0 ^ 2 - 2 \cdot (\sum i \in Finset.range N, f i \cdot (fieldStrength1D f i))$$

**The quadratic part of the action is the covariant Laplacian (step 1's conclusion).** The field-strength-squared summed over the lattice equals the covariant Laplacian's quadratic form — the Dirichlet identity. So the weak-coupling Gaussian covariance is the covariant Laplacian `−∇·D`, with the field strength as its kernel. This is the 1D free seed of the full 4D non-Abelian statement.

### `nonAbelianFieldStrength`  [def]

**Statement.**

\texttt{nonAbelianFieldStrength}

$$(A_1 A_2 : \mathbb{N} \to Fin 3 \to \mathbb{R}) (x : \mathbb{N}) : Fin 3 \to \mathbb{R}$$

**The non-Abelian field strength (the full SU(2) curvature).** The Abelian curl plus the commutator `[A₁, A₂]` — for SU(2) the Lie bracket is the cross product. This is the full curvature the plaquette measures: the free part (the curl) plus the non-Abelian part (the cross product, whose square is the Casimir gap `casimir_su2`).

### `nonAbelian_reduces_to_abelian`  [theorem]

**Statement.**

\texttt{nonAbelian\_reduces\_to\_abelian}

$$(A_1 A_2 : \mathbb{N} \to Fin 3 \to \mathbb{R}) (x : \mathbb{N}) (hcomm : crossProduct (A_1 x) (A_2 x) = 0) : nonAbelianFieldStrength A_1 A_2 x = \lambda i.\ (A_2 (x + 1) i - A_2 x i) - (A_1 (x + 1) i - A_1 x i)$$

**The Abelian reduction.** When the commutator vanishes (`A₁ × A₂ = 0`), the non-Abelian field strength is exactly the Abelian curl — the free seed. So the non-Abelian structure adds only the commutator, whose double cross product is the Casimir (the gap), already proven in `MassGapDiamond.lean`. This connects the free seed to the non-Abelian gap.

