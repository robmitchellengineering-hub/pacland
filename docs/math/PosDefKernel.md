# PosDefKernel
## Overview: Positive-definite kernels and their closure

The reflection positivity (OS3) of the Wilson heat kernel `exp(2β·cos θ)` is the statement that it is
a positive-definite kernel. The closure facts here — PSD is closed under addition and non-negative
scaling — are the machinery that lifts the cosine-kernel positive-definiteness (#500) to the
truncated heat kernel `Σ (2β)^n/n!·cos^n`.

### `PosDefKernel`  [def]

**Statement.**

\texttt{PosDefKernel}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \alpha \to \alpha \to \mathbb{R}) : Prop$$

A positive-definite kernel on a finite type: `Σ c_i c_j K(i,j) ≥ 0` for all coefficients.

### `posdef_add`  [theorem]

**Statement.**

\texttt{posdef\_add}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K L : \alpha \to \alpha \to \mathbb{R}) (hK : PosDefKernel K) (hL : PosDefKernel L) : PosDefKernel (\lambda a\,b.\ K a b + L a b)$$

**PSD is closed under addition**: the pointwise sum of two positive-definite kernels is PSD.

### `posdef_smul`  [theorem]

**Statement.**

\texttt{posdef\_smul}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \alpha \to \alpha \to \mathbb{R}) (w : \mathbb{R}) (hw : 0 \le w) (hK : PosDefKernel K) : PosDefKernel (\lambda a\,b.\ w \cdot K a b)$$

**PSD is closed under non-negative scaling**: `w·K` is PSD for `w ≥ 0`.

### `posdef_sum`  [theorem]

**Statement.**

\texttt{posdef\_sum}

$${\alpha \iota : \mathrm{Type}} [Fintype \alpha ] [Fintype \iota ] (K : \iota \to \alpha \to \alpha \to \mathbb{R}) (hK : \forall n, PosDefKernel (K n)) : PosDefKernel (\lambda i\,j.\ \sum_{n} K n i j)$$

**PSD is closed under finite sums**: the pointwise sum of a finite family of PSD kernels is PSD.

### `posdef_of_tendsto`  [theorem]

**Statement.**

\texttt{posdef\_of\_tendsto}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (h : \forall i j, Filter.Tendsto (\lambda n.\ K n i j) Filter.atTop (nhds (Klim i j))) (hK : \forall n, PosDefKernel (K n)) : PosDefKernel Klim$$

**PSD is closed under pointwise limits**: the pointwise limit of PSD kernels is PSD.

### `rank_one_posdef_kernel`  [theorem]

**Statement.**

\texttt{rank\_one\_posdef\_kernel}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (f : \alpha \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ f i \cdot f j)$$

**The rank-one kernel as a `PosDefKernel`** (from the direct `rank_one_posdef`).

### `cos_pow_posdef`  [theorem]

**Statement.**

\texttt{cos\_pow\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (n : \mathbb{N}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j)) ^ n)$$

**cos(θᵢ−θⱼ)ⁿ is positive-definite** — the binomial rank-one expansion (cos_pow_rankone), each term `(n choose k)·|Σ cᵢ fₖ(θᵢ)|² ≥ 0`, so the finite positive sum is PSD (posdef_sum/posdef_smul over the `Fin (n+1)`). The finite Fubini replaces the Chebyshev reindexing.

### `wilson_kernel_posdef`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : PosDefKernel (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The Wilson heat kernel is positive-definite** (the OS reflection positivity of the SU(2) Wilson measure): `exp(2β·cos(θᵢ−θⱼ))` is the pointwise limit of the exponential partial sums `Σ_{n<N} (2β)ⁿ/n!·cosⁿ(θᵢ−θⱼ)`, each PSD by `cos_pow_posdef` + `posdef_smul`, and the pointwise limit of PSD kernels is PSD (`posdef_of_tendsto`). The infinite sum is handled by the finite partial-sum limit, not a `tsum` reindexing.

### `volume_uniform_psd`  [theorem]

**Statement.**

\texttt{volume\_uniform\_psd}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (hK : \forall N, PosDefKernel (K N)) (hlim : \forall i j, Filter.Tendsto (\lambda N.\ K N i j) Filter.atTop (nhds (Klim i j))) : PosDefKernel Klim$$

**The volume-uniform FSS estimate (the kernel form, the thermodynamic-limit step).** If the finite-volume kernels are PSD (each volume) and converge pointwise to the infinite-volume kernel, then the infinite-volume kernel is PSD — the limit of PSD is PSD (`posdef_of_tendsto`). This is the volume-uniformity mechanism of the FSS: the finite-volume reflected correlations are PSD, and the thermodynamic limit preserves positivity.

### `posdef_hadamard`  [lemma]

**Statement.**

\texttt{posdef\_hadamard}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {K L : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hL : QM.PosDefKernel L) (hKsym : \forall i j, K i j = K j i) (hLsym : \forall i j, L i j = L j i) : QM.PosDefKernel (\lambda i\,j.\ K i j \cdot L i j)$$

**The Schur product theorem** — the entrywise product of two symmetric PSD kernels is PSD.

### `posdef_submatrix`  [lemma]

**Statement.**

\texttt{posdef\_submatrix}

$${\alpha \beta : \mathrm{Type}} [Fintype \alpha ] [Fintype \beta ] [DecidableEq \alpha ] [DecidableEq \beta ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (f : \beta \to \alpha ) : QM.PosDefKernel (\lambda i\,j.\ K (f i) (f j))$$

**The coarse-graining (reindexing) preserves PSD** — the pullback of a symmetric PSD kernel under any map `f : β → α` is PSD. This is the OS3-under-decimation fact: the coarse kernel `K (f i) (f j)` (where `f` collapses blocks of fine links into one coarse link) stays reflection-positive, via Mathlib's `Matrix.PosSemidef.submatrix`.

### `posdef_block`  [lemma]

**Statement.**

\texttt{posdef\_block}

$${\alpha \beta : \mathrm{Type}} [Fintype \alpha ] [Fintype \beta ] [DecidableEq \alpha ] [DecidableEq \beta ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (f g : \beta \to \alpha ) : QM.PosDefKernel (\lambda i\,j.\ K (f i) (f j) \cdot K (g i) (g j))$$

**The block-spin decimation preserves PSD** — the block kernel `K (f i) (f j) * K (g i) (g j)` (the coarse 2-point function pairing each coarse link with its two fine links `f i` and `g i`) is PSD when `K` is a symmetric PSD kernel. This is the OS3-under-decimation step: reflection positivity survives one block-spin decimation.

### `posdef_hadamardPow`  [lemma]

**Statement.**

\texttt{posdef\_hadamardPow}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (n : \mathbb{N}) : QM.PosDefKernel (\lambda i\,j.\ (K i j) ^ n)$$

**The Hadamard power is PSD** — the entrywise `n`-th power `(K i j)^n` of a symmetric PSD kernel is PSD. This is the iterated Schur product, the KEY input for the multiscale block-spin: the k-fold coarse kernel (whose entries are products of the fine kernel's entries) stays reflection-positive at every scale.

### `symm_iterate`  [lemma]

**Statement.**

\texttt{symm\_iterate}

$${\alpha : \mathrm{Type}} [DecidableEq \alpha ] {F : (\alpha \to \alpha \to \mathbb{R}) \to (\alpha \to \alpha \to \mathbb{R})} (hFsym : \forall {K : \alpha \to \alpha \to \mathbb{R}}, (\forall i j, K i j = K j i) \to \forall i j, (F K) i j = (F K) j i) {K : \alpha \to \alpha \to \mathbb{R}} (hKsym : \forall i j, K i j = K j i) (k : \mathbb{N}) : \forall i j, (F^[k] K) i j = (F^[k] K) j i$$

**Symmetry is closed under iteration** — if a kernel transform `F` preserves symmetry, every iterate `F^[k]` does.

### `posdef_iterate`  [lemma]

**Statement.**

\texttt{posdef\_iterate}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {F : (\alpha \to \alpha \to \mathbb{R}) \to (\alpha \to \alpha \to \mathbb{R})} (hF : \forall {K : \alpha \to \alpha \to \mathbb{R}}, QM.PosDefKernel K \to (\forall i j, K i j = K j i) \to QM.PosDefKernel (F K)) (hFsym : \forall {K : \alpha \to \alpha \to \mathbb{R}}, (\forall i j, K i j = K j i) \to \forall i j, (F K) i j = (F K) j i) {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (k : \mathbb{N}) : QM.PosDefKernel (F^[k] K)$$

**PSD is closed under iteration** — if a kernel transform `F` preserves PSD and symmetry, then every iterate `F^[k]` preserves them. This is the multiscale induction's closure step: the k-fold block-spin (still PSD and symmetric at every scale) follows from the one-step block-spin.

### `posdef_blockIterate`  [lemma]

**Statement.**

\texttt{posdef\_blockIterate}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (f g : \alpha \to \alpha ) (k : \mathbb{N}) : QM.PosDefKernel ((\lambda K\,:\,\alpha \,\to \,\alpha \,\to \,\mathbb{R}.\ \lambda i\,j.\ K (f i) (f j) \cdot K (g i) (g j))^[k] K)$$

**The k-fold block-spin preserves PSD** — iterating the block-spin transform (the block kernel `K (f i) (f j) * K (g i) (g j)`) any number of times stays PSD and symmetric. This is the multiscale induction instantiated: reflection positivity survives every block-spin decimation step.

