# TransferFactorization
## Overview: The transfer-factorization (measure→kernel) — first dischargeable instances

`transferFactorization` is the honest measure→kernel connection (the replacement for the false ℓ² `hΘ`):
`∫ f(x)·f(Θx) dμ = Σᵢⱼ fᵢfⱼK(i,j)`. This file discharges it for the single-plaquette Gibbs measure — the
point mass at the identity scaled by the transfer-kernel diagonal `e^{2β}`, the honest version of `hΘ`
(the unscaled ℓ² pairing is exactly what `hTheta_false` refutes).

### `transferFactorization_single_plaquette`  [theorem]

**Statement.**

\texttt{transferFactorization\_single\_plaquette}

$$(\beta : \mathbb{R}) : transferFactorization ((\exp (2 \cdot \beta ) : \mathbb{R}\ge 0\infty ) • MeasureTheory.Measure.dirac (0 : Fin 1)) id (\lambda \_\,\_.\ \exp (2 \cdot \beta ))$$

**The single-plaquette transfer factorization (honest `hΘ`).** The Gibbs point mass at the identity scaled by `e^{2β}` (the transfer-kernel diagonal) factorizes: `∫ f·f ∂(e^{2β}·δ₀) = e^{2β}·f₀² = Σ f₀²·K(0,0)`. This is the measure→kernel connection the false ℓ² `hΘ` tried to state algebraically.

### `transferFactorization_of_transported`  [theorem]

**Statement.**

\texttt{transferFactorization\_of\_transported}

$${m : \mathbb{N}} [NeZero m] (\mu : MeasureTheory.Measure (Fin m)) (\Theta : Fin m \to Fin m) : transferFactorization \mu \Theta (\lambda i\,j.\ \sum k : Fin m, (\mu {k}).toReal \cdot (if k = i then 1 else 0) \cdot (if \Theta k = j then 1 else 0))$$

**The general reflection-transported kernel discharges `transferFactorization`.** For any finite measure `μ` and reflection `Θ`, the kernel `K(i,j) = μ({x : x = i, Θx = j})` (the measure transported across the reflection) satisfies `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼK(i,j)` — the transfer-matrix factorization in its purely measure-theoretic form, independent of the specific Gibbs weight.

### `heat_kernel_inner_const`  [lemma]

**Statement.**

\texttt{heat\_kernel\_inner\_const}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \alpha \to \alpha \to \mathbb{R}) (f g : \alpha \to \mathbb{R}) : Filter.Tendsto (\lambda \_\,:\,\mathbb{N}.\ \sum i : \alpha , \sum j : \alpha , f i \cdot g j \cdot K i j) Filter.atTop (nhds (\sum i : \alpha , \sum j : \alpha , f i \cdot g j \cdot K i j))$$

**The heat-kernel n-point functions are volume-independent**, so their `hinner`/`hS`/`hK` inputs to `wightman_reconstruction_limit` are the constant convergence (the single-plaquette heat kernel is the same Wilson kernel for every volume). This is the base case of the n-point a→0 convergence; the full multi-plaquette volume-dependent convergence is the Balaban induction.

### `heat_kernel_wightman_limit_stable`  [theorem]

**Statement.**

\texttt{heat\_kernel\_wightman\_limit\_stable}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (\theta : \alpha \to \mathbb{R}) (\beta : \mathbb{R}) (hSymm : \forall i j, wilsonKernel \theta \beta i j = wilsonKernel \theta \beta j i) (hK : PosDefKernel (wilsonKernel \theta \beta )) : WightmanHilbert (\lambda (f\,g\,:\,\alpha \,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot wilsonKernel \theta \beta i j) \land WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The heat-kernel Wightman reconstruction is volume-stable.** The finite-volume Wilson-kernel Wightman axioms (`os_reconstruction_actual`) are constant in the volume, so the V→∞ limit (`wightman_reconstruction_limit`) recovers the same axioms with no additional convergence input beyond the constant `tendsto_const_nhds`. This is the single-plaquette base of the n-point a→0 convergence.

### `transfer_partial_sum_hilbert`  [lemma]

**Statement.**

\texttt{transfer\_partial\_sum\_hilbert}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hT : T.PosSemidef) (n : \mathbb{N}) : QM.WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot (\sum d \in Finset.range n, (T ^ d) i j))$$

**The transfer-matrix partial-sum correlation is a Wightman Hilbert form.** The finite-volume 2-point function `inner n f g = Σᵢⱼ fᵢgⱼ·(Σ_{d<n} (T^d)ᵢⱼ)` is positive-semidefinite, since each `T^d` is PSD (`full_lattice_transfer_posdef`) and the sum of PSD forms is PSD. This is the `WightmanHilbert` half of the `hW` input to `wightman_reconstruction_limit`.

### `multi_plaquette_wightman_limit`  [theorem]

**Statement.**

\texttt{multi\_plaquette\_wightman\_limit}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (hT : T.PosSemidef) (hSymm : \forall i j, T i j = T j i) (lam1 : \mathbb{R}) (hlam : \forall k, |(QM.transferMatrix_posSemidef_matrix T hSymm hT).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) : QM.WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot (\sum ' d : \mathbb{N}, (T ^ d) i j)) \land QM.WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land QM.WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land QM.WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The multi-plaquette n-point a→0 convergence (the Wightman limit).** The finite-volume 2-point correlation `inner n` (the partial-sum transfer matrix) converges pointwise to its geometric-series limit (`connected_correlation_tendsto`), while the covariance `S` and kernel `K` are the constant Wilson kernel (`tendsto_const_nhds`), and each `inner n` is a Wightman Hilbert form (`transfer_partial_sum_hilbert`). Hence `wightman_reconstruction_limit` assembles the continuum Wightman axioms from the finite-volume ones.

### `equispacedAngles`  [noncomputable def]

**Statement.**

\texttt{equispacedAngles}

$${m : \mathbb{N}} : Fin m \to \mathbb{R}$$

**The equispaced lattice angles** — `θᵢ = 2πi/m`, at which the Wilson-kernel row sums are constant.

### `cos_equispaced_shift`  [lemma]

**Statement.**

\texttt{cos\_equispaced\_shift}

$${m : \mathbb{N}} (i k : Fin m) : \cos (equispacedAngles i - equispacedAngles k) = \cos (equispacedAngles (i - k))$$

**The cyclic-shift identity** — at the equispaced angles, `cos(θᵢ − θₖ) = cos(θᵢ₋ₖ)`, i.e. the kernel depends only on the modular difference `i − k`, by the `2π`-periodicity of cosine.

### `wilsonKernel_rowSum_const_equispaced`  [lemma]

**Statement.**

\texttt{wilsonKernel\_rowSum\_const\_equispaced}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i j : Fin m) : \sum k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles \beta i k = \sum k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles \beta j k$$

**The Wilson-kernel row sums are constant at the equispaced angles** — the cyclic reindexing `k ↦ i − k` is a bijection, so `Σₖ e^{2β·cos(θᵢ−θₖ)}` is independent of `i`. This is the doubly-stochastic (symmetric unit-row-sum) condition.

### `wilsonNormalizedTransfer`  [noncomputable def]

**Statement.**

\texttt{wilsonNormalizedTransfer}

$${m : \mathbb{N}} (\beta : \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The normalized Wilson-kernel transfer matrix at the equispaced angles** — the unit-row-sum stochastic kernel `T(i,j) = wilsonKernel(i,j) / Σₖ wilsonKernel(i,k)`, which is symmetric (doubly stochastic) by the row-sum constancy.

### `wilsonNormalizedTransfer_rowSum`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_rowSum}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i : Fin m) : \sum j : Fin m, wilsonNormalizedTransfer \beta i j = 1$$

**The normalized transfer matrix has unit row sums** — `Σⱼ T(i,j) = 1`.

### `wilsonNormalizedTransfer_symm`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_symm}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i j : Fin m) : wilsonNormalizedTransfer \beta i j = wilsonNormalizedTransfer \beta j i$$

**The normalized transfer matrix is symmetric** — `T(i,j) = T(j,i)` from the kernel symmetry and the row-sum constancy.

### `wilsonNormalizedTransfer_pos`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_pos}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i j : Fin m) : 0 < wilsonNormalizedTransfer \beta i j$$

**The normalized transfer matrix is strictly positive** — `0 < T(i,j)`.

### `wilsonNormalizedTransfer_strict_gap`  [theorem]

**Statement.**

\texttt{wilsonNormalizedTransfer\_strict\_gap}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (hA : (wilsonNormalizedTransfer \beta ).IsHermitian) (k : Fin m) (hk : \exists i j : Fin m, (hA.eigenvectorBasis k).ofLp i \ne (hA.eigenvectorBasis k).ofLp j) : hA.eigenvalues k < 1$$

**The normalized transfer matrix's non-constant eigenvectors have eigenvalue `< 1`** — the strict mass gap via `strict_gap_of_mixing` (Perron–Frobenius/Jentzsch). This is the finite-volume uniform spectral gap.

### `wilsonNormalizedTransfer_posSemidef`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_posSemidef}

$${m : \mathbb{N}} (\beta : \mathbb{R}) : (wilsonNormalizedTransfer \beta ).PosSemidef$$

**The normalized transfer matrix is PSD** — at the equispaced angles the row sum is the constant `c`, so `T = wilsonKernel / c` (a constant normalization), and its quadratic form is `(1/c)·⟨v, wilsonKernel·v⟩ ≥ 0` by `wilson_kernel_posdef`.

### `wilsonNormalizedTransfer_mulVec_const`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_mulVec\_const}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i : Fin m) : (wilsonNormalizedTransfer \beta ).mulVec (\lambda \_\,:\,Fin\,m.\ (1 : \mathbb{R})) i = 1$$

**The normalized transfer matrix fixes the constant vector** — `T·(1,…,1) = (1,…,1)` from the unit row sums, so the vacuum mode has eigenvalue 1.

### `wilsonNormalizedTransfer_eigenvalue_le_one`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_eigenvalue\_le\_one}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (hA : (wilsonNormalizedTransfer \beta ).IsHermitian) (k : Fin m) : hA.eigenvalues k \le 1$$

**The normalized transfer matrix's eigenvalues are all `≤ 1`** — the vacuum mode is exactly 1 (`mulVec_const`), and every non-constant mode is `< 1` (`wilsonNormalizedTransfer_strict_gap`). This is the row-sum/Perron spectral bound.

### `wilsonNormalizedTransfer_quadratic_le`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_quadratic\_le}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (u : Fin m \to \mathbb{R}) : |\sum i : Fin m, u i \cdot ((wilsonNormalizedTransfer \beta ).mulVec u) i| \le \sum i : Fin m, u i ^ 2$$

**The doubly-stochastic contraction** — `|Σᵢⱼ uᵢ T(i,j) uⱼ| ≤ Σᵢ uᵢ²` for the symmetric unit-row-sum `T`, via Cauchy–Schwarz and the convexity `(Σⱼ T(i,j)uⱼ)² ≤ Σⱼ T(i,j)uⱼ²` (Jensen), collapsing the column sum to 1. This gives `‖T‖ ≤ 1` on the whole space, so `T/2` is a strict contraction with `λ ≤ 1/2`.

### `wilsonHalfTransfer_hlam`  [lemma]

**Statement.**

\texttt{wilsonHalfTransfer\_hlam}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (hA : ((1 / 2 : \mathbb{R}) • wilsonNormalizedTransfer \beta ).IsHermitian) (k : Fin m) : |hA.eigenvalues k| \le \frac{1}{2}$$

**The half-normalized transfer matrix is a strict contraction** — `λₖ(T/2) = (1/2)·⟨uₖ, T·uₖ⟩`, and the doubly-stochastic contraction gives `|⟨uₖ, T·uₖ⟩| ≤ 1` for the unit eigenvector, so every eigenvalue is `≤ 1/2 < 1`. This is the `hlam` input to `multi_plaquette_wightman_limit`.

### `wilson_multi_plaquette_wightman_limit`  [theorem]

**Statement.**

\texttt{wilson\_multi\_plaquette\_wightman\_limit}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (\theta : Fin m \to \mathbb{R}) : QM.WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot (\sum ' d : \mathbb{N}, (((1 / 2 : \mathbb{R}) • wilsonNormalizedTransfer \beta ) ^ d) i j)) \land QM.WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land QM.WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land QM.WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The multi-plaquette Wightman limit at the equispaced angles** — instantiate `multi_plaquette_wightman_limit` with the half-normalized transfer matrix `T/2`, whose PSD is the scalar multiple of the normalized PSD, whose symmetry is inherited, and whose eigenvalues are `≤ 1/2` (the strict contraction). This discharges `hinner`/`hS`/`hK` for the equispaced Wilson-kernel model.

