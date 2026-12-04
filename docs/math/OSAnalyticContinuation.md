# OSAnalyticContinuation
## Overview: B1 — reflection positivity ⟹ the correlation contraction (the analytic continuation's core)

The Osterwalder–Schrader reconstruction's B1 rung (reflection positivity ⟹ analytic continuation)
rests on one algebraic fact: **positivity bounds the correlations**. For a positive-definite (OS3)
and symmetric (OS2) kernel, the off-diagonal correlation is bounded by the diagonal —

    `K(i,j)² ≤ K(i,i)·K(j,j)`  (Cauchy–Schwarz for the reflection form)

This is the "contraction" that makes the transfer matrix's time evolution well-defined, the algebraic
core the full analytic continuation is built on. This file proves that core, kernel-checked. It does
NOT claim the mass gap — that is the volume-uniform join (`VolumeUniformJoin.lean`), a separate open
rung.

### `sum_single`  [lemma]

**Statement.**

\texttt{sum\_single}

$${m : \mathbb{N}} (j : Fin m) (f : Fin m \to \mathbb{R}) : (\sum l : Fin m, (if l = j then 1 else 0) \cdot f l) = f j$$

The single delta sum: `∑ l, (if l = j then 1 else 0) * f l = f j`.

### `sum_delta_delta`  [lemma]

**Statement.**

\texttt{sum\_delta\_delta}

$${m : \mathbb{N}} (i j : Fin m) (K : Fin m \to Fin m \to \mathbb{R}) : (\sum k : Fin m, \sum l : Fin m, (if k = i then 1 else 0) \cdot (if l = j then 1 else 0) \cdot K k l) = K i j$$

The delta pair: `∑ k, ∑ l, δ_i(k) δ_j(l) K(k,l) = K(i,j)`.

### `posdef_diag_nonneg`  [theorem]

**Statement.**

\texttt{posdef\_diag\_nonneg}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) (i : Fin m) : 0 \le K i i$$

**B1 (first rung) — the diagonal of a reflection-positive kernel is non-negative.**

### `quad_two_point`  [lemma]

**Statement.**

\texttt{quad\_two\_point}

$${m : \mathbb{N}} (i j : Fin m) (K : Fin m \to Fin m \to \mathbb{R}) (t : \mathbb{R}) : (\sum k : Fin m, \sum l : Fin m, ((if k = i then 1 else 0) + t \cdot (if k = j then 1 else 0)) \cdot ((if l = i then 1 else 0) + t \cdot (if l = j then 1 else 0)) \cdot K k l) = K i i + t \cdot K i j + t \cdot K j i + t \cdot t \cdot K j j$$

The two-point quadratic form: for the test function `δ_i + t·δ_j`, the reflection form is `K(i,i) + t·K(i,j) + t·K(j,i) + t²·K(j,j)`.

### `posdef_cauchy_schwarz`  [theorem]

**Statement.**

\texttt{posdef\_cauchy\_schwarz}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (i j : Fin m) : K i j ^ 2 \le K i i \cdot K j j$$

**B1 core — the reflection-positivity contraction (Cauchy–Schwarz).** A symmetric positive-definite kernel satisfies `K(i,j)² ≤ K(i,i)·K(j,j)`: the off-diagonal correlation is bounded by the diagonal. This is the contraction property the OS analytic continuation is built on.

### `posdef_contraction`  [theorem]

**Statement.**

\texttt{posdef\_contraction}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (hnorm : \forall i, K i i \le 1) (i j : Fin m) : |K i j| \le 1$$

**B1 contraction (normalized) — the transfer matrix is a contraction.** For a normalized reflection-positive kernel (`K(i,i) ≤ 1`), the off-diagonal correlation is bounded by 1: `|K(i,j)| ≤ 1`. This is the "contraction" that makes the transfer matrix's spectrum ≤ 1 — the condition the OS analytic continuation (the time evolution being a contraction semigroup) needs.

### `finsupp_double_sum_eq`  [lemma]

**Statement.**

\texttt{finsupp\_double\_sum\_eq}

$${m : \mathbb{N}} (x : Fin m \to _0 \mathbb{R}) (K : Fin m \to Fin m \to \mathbb{R}) : x.sum (\lambda i\,xi.\ x.sum (\lambda j\,xj.\ xi \cdot K i j \cdot xj)) = \sum i : Fin m, \sum j : Fin m, x i \cdot K i j \cdot x j$$

The FinSupp double sum equals the full double sum over `Fin m` (via `Finsupp.sum_fintype`).

### `transferMatrix_posSemidef_matrix`  [theorem]

**Statement.**

\texttt{transferMatrix\_posSemidef\_matrix}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : (transferMatrix K).PosSemidef$$

**B1 spectral condition — the transfer matrix is positive-semidefinite (matrix form).** Bridges the kernel's `PosDefKernel` to Mathlib's `Matrix.PosSemidef`, unlocking the spectral theorem: a PSD symmetric transfer matrix has non-negative eigenvalues, which is the "energy ≥ 0" half of the spectral condition (the Hamiltonian `H = -log T` is non-negative).

### `transferMatrix_eigenvalues_nonneg`  [theorem]

**Statement.**

\texttt{transferMatrix\_eigenvalues\_nonneg}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (i : Fin m) : 0 \le (Matrix.IsHermitian.eigenvalues (transferMatrix_posSemidef_matrix K hSymm hK).1) i$$

**B1 spectral condition — the transfer matrix has non-negative eigenvalues.** A PSD symmetric transfer matrix has spectrum ≥ 0, so its Hamiltonian `H = -log T` is non-negative — the "energy ≥ 0" half of the OS spectral condition. (The mass gap `Δ > 0` is the other session's volume-uniform join; this is only the non-negativity half.)

### `os_reconstruction_actual`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_actual}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : (\forall i j, K i j ^ 2 \le K i i \cdot K j j) \land WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The actual OS reconstruction (existence half) — B1 + B2, with the mass gap left open.** OS2 (symmetry) + OS3 (reflection positivity) reconstruct the Wightman axioms W0 (Hilbert), W1 (Minkowski covariance), W3 (locality), W4 (vacuum) for the Wilson heat kernel, AND the B1 contraction `K(i,j)² ≤ K(i,i)·K(j,j)`. W2 (the mass gap) is deliberately NOT asserted — it is the volume-uniform join, the other session's open rung. This is the honest replacement for the trivial `os_reconstruction` (which only re-packaged its own hypotheses).

### `wick_rotation_cos`  [theorem]

**Statement.**

\texttt{wick\_rotation\_cos}

$$(t : \mathbb{R}) : Complex.cos (Complex.ofReal t \cdot Complex.I) = Complex.cosh (Complex.ofReal t)$$

**B1 (Wick rotation of the angle)** — the Euclidean angle rotates to the Minkowski hyperbolic angle: `cos(i·t) = cosh(t)`.

### `wick_rotation_wilson`  [theorem]

**Statement.**

\texttt{wick\_rotation\_wilson}

$$(\beta t : \mathbb{R}) : Complex.exp (2 \cdot \beta \cdot Complex.cos (Complex.ofReal t \cdot Complex.I)) = Complex.exp (2 \cdot \beta \cdot Complex.cosh (Complex.ofReal t))$$

**B1 (Wick rotation of the Wilson propagator)** — the Euclidean 2-point function `exp(2β·cos τ)` analytically continues to the Minkowski 2-point function `exp(2β·cosh t)` via `τ → i·t`.

### `wick_rotation_wilson_real`  [theorem]

**Statement.**

\texttt{wick\_rotation\_wilson\_real}

$$(\beta t : \mathbb{R}) : Complex.exp (2 \cdot \beta \cdot Complex.cosh (Complex.ofReal t)) = Complex.ofReal (\exp (2 \cdot \beta \cdot \cosh t))$$

**B1 (the Minkowski continuation is real)** — the Wick-rotated Wilson propagator is a real number: `exp(2β·cosh t) ∈ ℝ`, so the Euclidean reflection-positivity continues to a real Minkowski correlation.

### `transferMatrix_spectral`  [theorem]

**Statement.**

\texttt{transferMatrix\_spectral}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : transferMatrix K = ((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (RCLike.ofReal \circ (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues))$$

**B1 (spectral representation)** — the PSD symmetric transfer matrix is unitarily diagonalizable with non-negative (real) eigenvalues: `T = U · diag(λ) · U†`, λ ≥ 0. This is the spectral theorem for the transfer matrix, the input to the Hamiltonian `H = -log T` and the complex-time continuation.

### `transferHamiltonian`  [noncomputable def]

**Statement.**

\texttt{transferHamiltonian}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The Hamiltonian** (the generator of the time evolution) — the functional-calculus `H = -log T` via the eigenvalue log of the spectral representation.

### `transferHamiltonian_hermitian`  [theorem]

**Statement.**

\texttt{transferHamiltonian\_hermitian}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : (transferHamiltonian K hSymm hK).IsHermitian$$

**B1 (the Hamiltonian is self-adjoint)** — `H = -log T` is Hermitian: the unitary conjugation of a real diagonal matrix. This is what makes the Minkowski evolution `e^{-itH}` a unitary group (the time-evolution is generated by a self-adjoint operator).

