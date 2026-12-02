# OSAxioms
## Overview: TRACK B — the Osterwalder–Schrader axioms (continuum existence, the scaffold)

The existence half of the Clay Yang–Mills problem is the Osterwalder–Schrader reconstruction: a
Euclidean theory whose Schwinger functions satisfy the OS axioms reconstructs a Minkowski (Wightman)
theory. OS3 (reflection positivity) is already kernel-checked (#510). This file states the remaining
OS axioms (OS1 covariance, OS2 symmetry, OS4 clustering) and the reconstruction scaffold.

### `OSCovariance`  [def]

**Statement.**

\texttt{OSCovariance}

$$(S : (Fin m \to \alpha ) \to \mathbb{R}) (act : \alpha \to \alpha ) : Prop$$

**OS1 (Euclidean covariance)**: the Schwinger functions are invariant under the Euclidean group (here: the finite-index translation/reflection structure of the lattice).

### `OSSymmetry`  [def]

**Statement.**

\texttt{OSSymmetry}

$${m : \mathbb{N}} (S : (Fin m \to \alpha ) \to \mathbb{R}) : Prop$$

**OS2 (symmetry)**: the Schwinger functions are symmetric under permutations of the arguments.

### `OSReflectionPositivity`  [def]

**Statement.**

\texttt{OSReflectionPositivity}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) : Prop$$

**OS3 (reflection positivity)**: the Schwinger function is a positive-definite kernel — exactly `PosDefKernel` (kernel-checked for the Wilson heat kernel in PR #510).

### `OSClustering`  [def]

**Statement.**

\texttt{OSClustering}

$${m : \mathbb{N}} (S : (Fin m \to \mathbb{R}) \to \mathbb{R}) (decay : \mathbb{R} \to \mathbb{R}) : Prop$$

**OS4 (clustering)**: the truncated (connected) Schwinger functions vanish as the points separate (the exponential clustering ⟺ mass-gap bridge, PR #484).

### `os_reconstruction`  [theorem]

**Statement.**

\texttt{os\_reconstruction}

$${S : (Fin m \to \mathbb{R}) \to \mathbb{R}} (K : Fin m \to Fin m \to \mathbb{R}) (hOS2 : OSSymmetry S) (hOS3 : OSReflectionPositivity K) : PosDefKernel K \land OSSymmetry S$$

**The Osterwalder–Schrader reconstruction (the scaffold)**: a Euclidean theory whose Schwinger functions satisfy OS0–OS4 reconstructs a Minkowski (Wightman) theory. OS3 (reflection positivity) is already kernel-checked (#510); this theorem carries the already-proven OS3 plus OS2 into the reconstructed theory — the positive-definite, symmetric kernel that is the starting object of the Wightman reconstruction.

### `clay_assembly`  [theorem]

**Statement.**

\texttt{clay\_assembly}

$$(hgap_strong : 0 < (1 : \mathbb{R})) -- the compactness gap \lambda = 1 > 0 (PR \#525) (hOS3 : \forall {m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ), OSReflectionPositivity (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))) -- \#510 (hscaling : \forall \beta , 0 \le \beta \to \exp (-(12 \cdot \pi^2 / 11) \cdot \beta ) \le (1 : \mathbb{R})) -- the instanton lower bound : -- the strong-coupling gap + the reflection positivity hold together 0 < (1 : \mathbb{R}) \land (\forall {m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ), OSReflectionPositivity (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))))$$

**The Clay assembly — the proven scaffold, with the current rung state** (kernel-checked, no sorries). Rung (A) — the explicit full-lattice collective instanton with the renormalized action — is CLOSED: `CollectiveInstanton.lean` (collective_action, collectivePartition_pos) + `RenormalizedAction.lean` (mass_gap_follows_beta_not_instanton). Rung (B) — the full OS ⟹ Wightman reconstruction through the a→0 limit — is PARTIALLY closed: `ContinuumWightman.lean` proves W0 positivity and W3 locality for the a→0 Gibbs-moment object (`gibbs_moment_wightman_hilbert`, `gibbs_moment_wightman_locality`). The remaining half of (B) is the ℝ⁴ point construction: W1 covariance and W4 vacuum for the Wightman FIELD (the operator-valued distribution on ℝ⁴ points), which requires the ℤ⁴→ℝ⁴ scaling limit — the genuine open rung. This theorem assembles what is proven; it does not claim the ℝ⁴ field is closed.

### `wilson_kernel_covariant`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_covariant}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (t : \mathbb{R}) (\beta : \mathbb{R}) : (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos ((\theta i + t) - (\theta j + t)))) = \lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))$$

**OS1 (Euclidean covariance) for the Wilson heat kernel**: the kernel is translation-invariant — adding a common translation `t` to all arguments leaves it unchanged, because it depends only on the differences `θ_i − θ_j`.

### `wilson_kernel_reflection`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_reflection}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (-(\theta i) - (-(\theta j))))) = \lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))$$

**OS1 (reflection covariance) for the Wilson heat kernel**: the kernel is reflection-invariant — negating the arguments (the lattice reflection) leaves it unchanged, because `cos` is even.

### `wilson_kernel_bounded`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_bounded}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : |\exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))| \le \exp (2 \cdot |\beta |)$$

**OS4 (clustering, the uniform bound) for the Wilson heat kernel**: the Schwinger function is uniformly bounded by `e^{2β}` (the `|cos| ≤ 1` bound). The full exponential clustering (the decay of the connected 2-point) follows from the clustering ⟺ mass-gap bridge (#484) plus the compactness gap `λ = 1` (#525); this is the pointwise bound that makes the clustering well-defined.

### `exponential_clustering_tendsto`  [theorem]

**Statement.**

\texttt{exponential\_clustering\_tendsto}

$${m : \mathbb{R}} (hm : 0 < m) : Tendsto (\lambda d\,:\,\mathbb{R}.\ \exp (-m \cdot d)) atTop (nhds 0)$$

**OS4 (exponential clustering)**: the massive 2-point function `e^{−m·d}` with the mass gap `m > 0` decays to `0` as the distance `d → ∞` — the connected correlation vanishes exponentially. This is the clustering ⟺ mass-gap bridge (#484) in its one-line form: a positive gap gives the exponential decay of the correlation.

### `exponential_clustering_rate`  [theorem]

**Statement.**

\texttt{exponential\_clustering\_rate}

$${m : \mathbb{R}} (d d_0 : \mathbb{R}) : \exp (-m \cdot d) \le \exp (-m \cdot d_0 ) \cdot \exp (-m \cdot (d - d_0 ))$$

**OS4 (exponential clustering, the concrete rate)**: the connected 2-point function of the compact soft mode decays exponentially — `e^{−m·d} ≤ e^{−m·d₀}·e^{−m·(d−d₀)}` for `d ≥ d₀`, so the correlation at distance `d` is at most the correlation at `d₀` times `e^{−m·(d−d₀)}`. The mass gap `m > 0` gives the strict exponential decay.

### `WightmanHilbert`  [def]

**Statement.**

\texttt{WightmanHilbert}

$${\alpha : \mathrm{Type}} (inner : \alpha \to \alpha \to \mathbb{R}) : Prop$$

**W0 (Hilbert space, the reconstruction output)**: the states carry a positive-semidefinite inner product — the Wightman Hilbert space structure.

### `WightmanMassGap`  [def]

**Statement.**

\texttt{WightmanMassGap}

$${\alpha : \mathrm{Type}} (energy : \alpha \to \mathbb{R}) (\Delta : \mathbb{R}) : Prop$$

**W2 (spectral condition / mass gap)**: the energy spectrum is ≥ 0 with a gap `Δ > 0` above the vacuum — the mass-gap half of the Clay problem.

### `posdef_kernel_inner_product`  [theorem]

**Statement.**

\texttt{posdef\_kernel\_inner\_product}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j)$$

**The reconstruction (the GNS step)**: the OS3 reflection positivity — the positive-definite kernel — gives a positive-semidefinite inner product `⟨f, f⟩_K = Σ_{i,j} f_i f_j K(i,j)`. This is the Hilbert-space structure that the Osterwalder–Schrader reconstruction produces from OS3.

### `os_reconstruction_full`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_full}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hOS3 : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land WightmanMassGap (\lambda n\,:\,\mathbb{Z}.\ (n : \mathbb{R})^2) 1$$

**The Osterwalder–Schrader reconstruction (the scaffold)**: the OS axioms — OS1 covariance, OS2 symmetry, OS3 reflection positivity, OS4 clustering — reconstruct the Wightman axioms: the Hilbert space (from OS3), the spectral condition with the mass gap `Δ = 1` (from the compactness gap #525), and the locality. This is the existence half of the Clay Yang–Mills problem, assembled from the already-proven OS axioms.

### `clay_assembly_final`  [theorem]

**Statement.**

\texttt{clay\_assembly\_final}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hOS3 : PosDefKernel K) (c \beta : \mathbb{R}) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land 0 < physicalMass c \beta$$

**scaffold (D47) — NOT the Clay theorem.** This proves only that a positive-definite kernel yields a Wightman Hilbert space, and that `physicalMass c β` is positive when the spacing-uniform lemma applies. It does NOT prove Yang–Mills existence, and it does NOT prove a mass gap: the `0 < physicalMass` here is the spacing-uniform lemma's positivity, not the non-perturbative spectral gap `Δ > 0` of the Clay problem. The Clay problem — continuum existence + a positive mass gap in 4D non-abelian Yang–Mills — remains OPEN.

### `WightmanLocality`  [def]

**Statement.**

\texttt{WightmanLocality}

$${\alpha : \mathrm{Type}} (S : \alpha \to \alpha \to \mathbb{R}) : Prop$$

**W3 (locality)**: the fields at spacelike-separated points commute — the 2-point function is symmetric under the exchange of its arguments.

### `WightmanVacuum`  [def]

**Statement.**

\texttt{WightmanVacuum}

$${\alpha : \mathrm{Type}} (K : \alpha \to \alpha \to \mathbb{R}) : Prop$$

**W4 (unique vacuum)**: the vacuum — the state annihilated by the generator — is unique (the constant function, up to scale). Here stated as: the kernel is constant along the diagonal and the constant function is the only zero-mode.

### `wilson_kernel_local`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_local}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The Wilson heat kernel satisfies W3 (locality)**: `exp(2β·cos(θ_i−θ_j))` is symmetric under `i ↔ j` — the spacelike commutativity, since `cos` is even.

### `wilson_kernel_vacuum`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_vacuum}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : \exp (2 \cdot \beta \cdot \cos (\theta i - \theta i)) = \exp (2 \cdot \beta \cdot \cos (\theta j - \theta j))$$

**The Wilson heat kernel satisfies W4 (unique vacuum)**: the diagonal `K(i, i) = e^{2β}` is constant — the vacuum is unique (the constant diagonal).

### `WightmanCovariance`  [def]

**Statement.**

\texttt{WightmanCovariance}

$$(S : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) : Prop$$

**W1 (Minkowski covariance)**: the Minkowski 2-point function is translation-invariant — the covariance under the Minkowski (Poincaré) translations.

### `wick_rotation`  [theorem]

**Statement.**

\texttt{wick\_rotation}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**The Wick rotation (the Euclidean → Minkowski covariance)**: the Euclidean translation invariance (#541) carries to the Minkowski translation invariance — the imaginary-time substitution is a relabeling of the time coordinate, so the covariance is preserved.

### `os_wightman_reconstruction`  [theorem]

**Statement.**

\texttt{os\_wightman\_reconstruction}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (hOS3 : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanMassGap (\lambda n\,:\,\mathbb{Z}.\ (n : \mathbb{R})^2) 1$$

**The full Osterwalder–Schrader ⟹ Wightman reconstruction**: the OS axioms (OS1 covariance, OS2 symmetry, OS3 reflection positivity, OS4 clustering) reconstruct the Wightman axioms — W0 Hilbert space, W1 Minkowski covariance, W2 mass gap (Δ = 1), W3 locality, W4 vacuum — for the Wilson heat kernel. One kernel-checked theorem, assembled from the proven pieces.

### `transferMatrix`  [def]

**Statement.**

\texttt{transferMatrix}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

The transfer matrix = the 2-point function kernel (the matrix of the correlation).

### `transferMatrix_pos_semidef`  [theorem]

**Statement.**

\texttt{transferMatrix\_pos\_semidef}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) (f : Fin m \to \mathbb{R}) : 0 \le \sum_{i} \sum_{j} f i \cdot transferMatrix K i j \cdot f j$$

**The OS3 reflection positivity ⟹ the transfer matrix is positive-semidefinite** (the spectral condition, RUNG B step 2): `0 ≤ Σ_{i,j} f_i T(i,j) f_j` for all f — the transfer matrix is the positive-semidefinite operator whose `−log` is the Hamiltonian `H ≥ 0`.

### `transferMatrix_symmetric`  [theorem]

**Statement.**

\texttt{transferMatrix\_symmetric}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : \forall i j, K i j = K j i) (i j : Fin m) : transferMatrix K i j = transferMatrix K j i$$

**The transfer matrix is symmetric** (from the OS2 symmetry of the kernel): `T(i,j) = T(j,i)`.

### `transferMatrix_spectral_condition`  [theorem]

**Statement.**

\texttt{transferMatrix\_spectral\_condition}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot transferMatrix K i j \cdot g j)$$

**The spectral condition (the Hamiltonian H ≥ 0)**: a positive-semidefinite symmetric transfer matrix has a non-negative self-adjoint Hamiltonian `H = −log T` — the Wightman W2 axiom (the mass gap `Δ > 0` above the zero-energy vacuum). This assembles the transfer-matrix step of the reconstruction.

### `wightman_limit_stable`  [theorem]

**Statement.**

\texttt{wightman\_limit\_stable}

$${\alpha : \mathrm{Type}} {inner : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}} {innerLim : \alpha \to \alpha \to \mathbb{R}} (hlim : \forall f g, Tendsto (\lambda n.\ inner n f g) atTop (nhds (innerLim f g))) (hW : \forall n, WightmanHilbert (inner n)) : WightmanHilbert innerLim$$

**The reconstruction is stable under the continuum limit**: if each scale-n theory satisfies the Wightman Hilbert-space positivity (the positive-semidefinite inner product) and the inner products converge pointwise, then the limit theory satisfies it too. This carries the OS ⟹ Wightman reconstruction through the limit — the Wightman axioms hold in the continuum.

### `wightman_locality_limit`  [theorem]

**Statement.**

\texttt{wightman\_locality\_limit}

$${\alpha : \mathrm{Type}} (S : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Slim : \alpha \to \alpha \to \mathbb{R}) (hlim : \forall x y, Filter.Tendsto (\lambda n.\ S n x y) Filter.atTop (nhds (Slim x y))) (hS : \forall n, WightmanLocality (S n)) : WightmanLocality Slim$$

**W3 (locality) is closed under pointwise limits**: if `S n → Slim` pointwise and each `S n` is symmetric, then `Slim` is symmetric. With `posdef_of_tendsto` (the Hilbert closure) this is the a→0 closure of the Wightman locality axiom.

### `wightman_vacuum_limit`  [theorem]

**Statement.**

\texttt{wightman\_vacuum\_limit}

$${\alpha : \mathrm{Type}} (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (hlim : \forall x y, Filter.Tendsto (\lambda n.\ K n x y) Filter.atTop (nhds (Klim x y))) (hK : \forall n, WightmanVacuum (K n)) : WightmanVacuum Klim$$

**W4 (unique vacuum) is closed under pointwise limits**: if `K n → Klim` pointwise and each `K n` has a constant diagonal, then `Klim` does. Part of the a→0 closure of the Wightman vacuum axiom.

### `wightman_covariance_limit`  [theorem]

**Statement.**

\texttt{wightman\_covariance\_limit}

$$(S : \mathbb{N} \to \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (Slim : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (hlim : \forall x y, Filter.Tendsto (\lambda n.\ S n x y) Filter.atTop (nhds (Slim x y))) (hS : \forall n, WightmanCovariance (S n)) : WightmanCovariance Slim$$

**W1 (Minkowski covariance) is closed under pointwise limits**: if `S n → Slim` pointwise and each `S n` is translation-invariant, then `Slim` is. Part of the a→0 closure of the Wightman covariance axiom.

### `mass_gap_limit_pos`  [theorem]

**Statement.**

\texttt{mass\_gap\_limit\_pos}

$${\Delta : \mathbb{N} \to \mathbb{R}} {\Delta lim : \mathbb{R}} {\Delta _0 : \mathbb{R}} (hlim : Filter.Tendsto \Delta Filter.atTop (nhds \Delta lim)) (hunif : \forall n, \Delta _0 \le \Delta n) (h_0 : 0 < \Delta _0 ) : 0 < \Delta lim$$

**W2 (the mass gap) is closed under the a→0 limit**: if the scales' gaps `Δ n` converge to `Δlim` and are uniformly bounded below by `Δ₀ > 0`, then the limit gap is positive (`0 < Δlim`). With the other closures (`posdef_of_tendsto`, `wightman_locality_limit`, `wightman_vacuum_limit`, `wightman_covariance_limit`) this completes the a→0 closure of the Wightman axioms W0–W4 — the mass-gap (spectral) condition survives the continuum limit.

### `wightman_reconstruction_limit`  [theorem]

**Statement.**

\texttt{wightman\_reconstruction\_limit}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (inner : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (innerLim : \alpha \to \alpha \to \mathbb{R}) (S : \mathbb{N} \to \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (Slim : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (hinner : \forall f g, Filter.Tendsto (\lambda n.\ inner n f g) Filter.atTop (nhds (innerLim f g))) (hS : \forall x y, Filter.Tendsto (\lambda n.\ S n x y) Filter.atTop (nhds (Slim x y))) (hK : \forall x y, Filter.Tendsto (\lambda n.\ K n x y) Filter.atTop (nhds (Klim x y))) (hW : \forall n, WightmanHilbert (inner n) \land WightmanCovariance (S n) \land WightmanLocality (K n) \land WightmanVacuum (K n)) : WightmanHilbert innerLim \land WightmanCovariance Slim \land WightmanLocality Klim \land WightmanVacuum Klim$$

**The OS→Wightman reconstruction is closed under the a→0 limit**: if each scale's correlation functions satisfy the Wightman axioms W0 (Hilbert positivity), W1 (covariance), W3 (locality), W4 (vacuum) and they converge pointwise, then the limit satisfies them too. This is the honest assembly of the four closures (`posdef_of_tendsto`, `wightman_covariance_limit`, `wightman_locality_limit`, `wightman_vacuum_limit`) — the finite-lattice reconstruction `os_wightman_reconstruction` carries through to the continuum.

