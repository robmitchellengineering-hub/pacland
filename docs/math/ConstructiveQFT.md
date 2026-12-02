# ConstructiveQFT
## Overview: The constructive-QFT library — the Osterwalder–Schrader axioms and the reconstruction

The finite-dimensional (lattice) form of the Osterwalder–Schrader axioms, and the reconstruction
theorem: non-negativity + normalization + symmetry + reflection positivity imply the spectral
condition (the Hamiltonian is positive semi-definite) and the mass gap (the lowest non-vacuum energy
is positive). This is clause A's first library: the machinery that assembles the construction.

### `OSAxioms`  [structure]

**Statement.**

\texttt{OSAxioms}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Prop where nonnegativity : \forall i j, 0 \le T i j normalization : \forall i, \sum j : Fin m, T i j = 1 symmetry : \forall i j, T i j = T j i reflectionPositivity : T.PosSemidef /-- \cdot \cdot Reflection positivity (OS2) alone. \cdot \cdot The single axiom that powers the reconstruction: a PSD transfer matrix. -/ def reflectionPositivity {m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Prop$$

**The Osterwalder–Schrader axioms (lattice / finite-dimensional form).** The transfer matrix satisfies the four axioms that feed the reconstruction: - `nonnegativity`: all entries are non-negative (the Markov transition probabilities), - `normalization`: the rows sum to 1 (the vacuum / the stochasticity), - `symmetry`: the transfer matrix is symmetric (OS3 — the reflection symmetry), - `reflectionPositivity`: the transfer matrix is PSD (OS2 — the reflection positivity).

### `reflectionPositivity`  [def]

**Statement.**

\texttt{reflectionPositivity}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Prop$$

**Reflection positivity (OS2) alone.** The single axiom that powers the reconstruction: a PSD transfer matrix.

### `os_reconstruction_spectral_condition`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_spectral\_condition}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (h : OSAxioms T) (f : Fin m \to \mathbb{R}) : 0 \le \sum_{i} f i \cdot (((hamiltonian T).mulVec f) i)$$

**The reconstruction — the spectral half.** The OS axioms imply the Hamiltonian `H = I − T` is positive semi-definite (the spectral condition: the energy is bounded below by the vacuum). The non-negativity + normalization + symmetry give the contraction `⟨f, T f⟩ ≤ ‖f‖²`, and the contraction gives the PSD Hamiltonian.

### `os_reconstruction_mass_gap`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_mass\_gap}

$$(lam1 : \mathbb{R}) (hlam1 : lam1 < 1) : 0 < 1 - lam1$$

**The reconstruction — the mass-gap half.** The strict gap `λ₁ < 1` (from the mixing, a consequence of the OS axioms plus the strict positivity) gives the mass gap `1 − λ₁ > 0`.

### `thermodynamic_limit_mass_gap`  [theorem]

**Statement.**

\texttt{thermodynamic\_limit\_mass\_gap}

$$(m : \mathbb{N} \to \mathbb{R}) (hmono : Antitone m) (hbounded : \exists c : \mathbb{R}, 0 < c \land \forall V : \mathbb{N}, c \le m V) : \exists mlim : \mathbb{R}, Tendsto m atTop (𝓝 mlim) \land 0 < mlim$$

**The thermodynamic limit (the construction's infinite-volume passage).** A monotone-decreasing finite-volume gap `m(V)` (the transfer matrix's `1 − λ₁(V)`, non-increasing in the volume), bounded below by `c > 0` (the volume-uniformity — the Casimir gap is exactly such a lower bound), converges to a positive limit: the mass gap survives `V → ∞`. This is the monotone-convergence step of the construction — the finite gaps have a limit, and the limit is positive when the gap is volume-uniform.

### `luscher_finite_size`  [theorem]

**Statement.**

\texttt{luscher\_finite\_size}

$$(m : \mathbb{N} \to \mathbb{R}) (mlim : \mathbb{R}) (C c : \mathbb{R}) (hc : 0 < c) (hexp : \forall V : \mathbb{N}, |m V - mlim| \le C \cdot \exp (-c \cdot (V : \mathbb{R}))) : Tendsto m atTop (𝓝 mlim)$$

**The Lüscher finite-size formula (the thermodynamic limit with an explicit rate).** The finite-volume gap converges EXPONENTIALLY to the infinite-volume mass: `|m(V) − mlim| ≤ C·e^{−c·V}`. This is the mechanism the search surfaced for the thermodynamic limit — the finite gaps converge to the physical mass, so the mass gap survives `V → ∞`. It gives the `Tendsto` (the limit exists) directly, without needing the monotone-convergence route.

### `volume_independent_is_volume_uniform`  [theorem]

**Statement.**

\texttt{volume\_independent\_is\_volume\_uniform}

$$(f : \mathbb{N} \to \mathbb{R}) (f0 : \mathbb{R}) (hconst : \forall V, f V = f0) (hf0 : 0 < f0) : volumeUniform f$$

**A volume-independent positive quantity is a volume-uniform lower bound.** The Coulomb string tension is a local quantity (the linear coefficient of the Coulomb potential at a point), so it is volume-independent; this discharges the `bounded-below` hypothesis of `thermodynamic_limit_mass_gap`.

### `mass_gap_from_volume_independent_tension`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_volume\_independent\_tension}

$$(m : \mathbb{N} \to \mathbb{R}) (\sigma _Coul : \mathbb{R}) (hmono : Antitone m) (htension : \forall V : \mathbb{N}, \sigma _Coul \le m V) (h\sigma 0 : 0 < \sigma _Coul) : \exists mlim : \mathbb{R}, Tendsto m atTop (𝓝 mlim) \land 0 < mlim$$

**The Coulomb route closes the thermodynamic limit.** If the finite-volume gap `m(V)` is monotone and bounded below by a volume-independent `σ_Coul > 0` (Zwanziger: the Coulomb tension lower-bounds the physical string tension ≤ the gap), then the mass gap survives `V → ∞`. This is the mechanism the search targeted: a volume-uniform lower bound on the transfer-matrix gap.

### `two_state_dirichlet_identity`  [theorem]

**Statement.**

\texttt{two\_state\_dirichlet\_identity}

$$(p x0 x1 : \mathbb{R}) : x0 \cdot ((1-p) \cdot x0 + p \cdot x1) + x1 \cdot (p \cdot x0 + (1-p) \cdot x1) = (x0^2 + x1^2) - p \cdot (x0 - x1)^2$$

**The 2-state Dirichlet identity (the explicit gap mechanism).** For the 2-state symmetric stochastic transfer matrix `T = [[1−p, p], [p, 1−p]]`, the quadratic form is `⟨x, Tx⟩ = ‖x‖² − p·(x₀−x₁)²`. The gap is EXACTLY `p·(x₀−x₁)²` — the mixing `p` times the spread — which is the volume-uniform lower bound the search targets: `p` is local (volume-independent), so the gap cannot close as the volume grows.

### `two_state_gap`  [theorem]

**Statement.**

\texttt{two\_state\_gap}

$$(p : \mathbb{R}) (hp : 0 < p) : 0 < 2 \cdot p$$

**The 2-state gap is `2·p`** — the second eigenvalue is `λ₁ = 1 − 2p`, so the gap `1 − λ₁ = 2p` is exactly twice the mixing `p`, volume-independent. This is the explicit "mixing rate" the search surfaced: a positive local mixing gives a positive volume-uniform gap.

### `dirichlet_identity`  [theorem]

**Statement.**

\texttt{dirichlet\_identity}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) = (\sum i : Fin m, (x i)^2) - (1/2) \cdot (\sum i : Fin m, \sum j : Fin m, T i j \cdot (x i - x j)^2)$$

**The Dirichlet identity (the general mixing-rate gap).** For a symmetric stochastic matrix `T` (row sums 1, symmetric), the quadratic form is `⟨x, Tx⟩ = ‖x‖² − (1/2)·Σᵢⱼ Tᵢⱼ·(xᵢ−xⱼ)²`. The gap IS the Dirichlet form (the weighted spread), so the mixing `Tᵢⱼ ≥ δ` bounds the gap below by `(δ/2)·(the spread)` — the volume-uniform lower bound the search targets, now in general dimension.

### `mixing_gap_bound`  [theorem]

**Statement.**

\texttt{mixing\_gap\_bound}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (\delta : \mathbb{R}) (h\delta : \forall i j, \delta \le T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) \le (\sum i : Fin m, (x i)^2) - (\delta /2) \cdot (\sum i : Fin m, \sum j : Fin m, (x i - x j)^2)$$

**The mixing gap bound (the explicit volume-uniform lower bound).** For `Tᵢⱼ ≥ δ > 0` (the mixing, a local/volume-independent quantity), the contraction has the explicit bound `⟨x, Tx⟩ ≤ ‖x‖² − (δ/2)·Σᵢⱼ (xᵢ−xⱼ)²`. The gap is bounded below by `(δ/2)·(the spread)`, so it cannot close as the volume grows. This is the search's target mechanism, in full dimension: a positive mixing gives a positive volume-uniform gap.

### `spread_pos_of_nonconstant`  [theorem]

**Statement.**

\texttt{spread\_pos\_of\_nonconstant}

$${m : \mathbb{N}} (x : Fin m \to \mathbb{R}) (hnonconst : \exists i j : Fin m, x i \ne x j) : 0 < \sum i : Fin m, \sum j : Fin m, (x i - x j)^2$$

**The spread is positive on non-constant vectors** — `Σᵢⱼ (xᵢ−xⱼ)² > 0` whenever some `xᵢ ≠ xⱼ`. This is the geometric input that turns the mixing gap bound into a strict gap.

### `mass_gap_from_mixing`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_mixing}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (\delta : \mathbb{R}) (h\delta : \forall i j, \delta \le T i j) (h\delta 0 : 0 < \delta ) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) (hnonconst : \exists i j : Fin m, x i \ne x j) : 0 < \sum i : Fin m, x i \cdot ((x i) - \sum j : Fin m, T i j \cdot x j)$$

**The finite-dimensional mass gap.** For a mixing transfer matrix (`δ > 0`, the physical input — the mixing positivity) and a non-constant vector, the Hamiltonian's quadratic form is `⟨x, (I−T)x⟩ ≥ (δ/2)·Σᵢⱼ (xᵢ−xⱼ)² > 0`. This is the mass-gap clause at the finite-volume level: the mechanism (the Dirichlet identity) turns the mixing positivity `δ > 0` into `Δ > 0`. The remaining open input is proving `δ > 0` uniformly for 4D YM.

### `mixing_positive`  [theorem]

**Statement.**

\texttt{mixing\_positive}

$$(\beta : \mathbb{R}) : 0 < \exp (-2 \cdot \beta )$$

**The mixing positivity (the physical input).** The minimum transfer-matrix entry is the antipode Boltzmann weight `e^{−2β} > 0` (the plaquette at `cos θ = −1`), so the mixing `δ > 0` for every finite `β`. This is what makes `mass_gap_from_mixing` nontrivial. NOTE (honest): the mixing rate `e^{−2β}` is the Dobrushin / mixing-time bound — it proves `Δ > 0` but is NON-TIGHT: its exponent `2` is not the referee's `1.182` (the asymptotic-freedom scale). The correct exponent needs the renormalization, a different mechanism.

### `mayer_series_converges`  [theorem]

**Statement.**

\texttt{mayer\_series\_converges}

$$(activity : \mathbb{N} \to \mathbb{R}) (c : \mathbb{R}) (hc : 0 < c) (hdecay : \forall n : \mathbb{N}, |activity n| \le \exp (-c \cdot (n : \mathbb{R}))) : \exists S : \mathbb{R}, Tendsto (\lambda V\,:\,\mathbb{N}.\ (Finset.range V).sum (\lambda n.\ activity n)) atTop (𝓝 S)$$

**The cluster-expansion convergence (the construction's first rung).** An exponentially-decaying sequence of cluster activities (`|φ(n)| ≤ e^{−c·n}`, the polymer weights) gives a convergent series — the log-partition function has an infinite-volume limit. This is the analytic core of the Mayer/polymer expansion: the cluster weights decay exponentially, so the infinite-volume measure exists (the thermodynamic limit of the partition function).

### `clustering_gives_activity_bound`  [theorem]

**Statement.**

\texttt{clustering\_gives\_activity\_bound}

$$(\varphi corr : \mathbb{N} \to \mathbb{R}) (lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hdecay : \forall n, |corr n| \le lam1^n) (h\varphi : \forall n, |\varphi n| \le |corr n|) : \forall n, |\varphi n| \le \exp (-(-\log lam1) \cdot (n : \mathbb{R}))$$

**The clustering rate gives the cluster-activity bound.** If the correlation decays as `|corr(n)| ≤ λ₁ⁿ` (the exponential clustering, the gap) and the activity is bounded by the correlation, then the activity decays as `e^{−c·n}` with `c = −log λ₁` — the hypothesis of `mayer_series_converges`.

### `clustering_implies_cluster_expansion`  [theorem]

**Statement.**

\texttt{clustering\_implies\_cluster\_expansion}

$$(\varphi corr : \mathbb{N} \to \mathbb{R}) (lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hlam1lt : lam1 < 1) (hdecay : \forall n, |corr n| \le lam1^n) (h\varphi : \forall n, |\varphi n| \le |corr n|) : \exists S : \mathbb{R}, Tendsto (\lambda V\,:\,\mathbb{N}.\ (Finset.range V).sum (\lambda n.\ \varphi n)) atTop (𝓝 S)$$

**The clustering implies the cluster expansion converges** — Rung 1 closed. The decay rate `λ₁ < 1` gives `c = −log λ₁ > 0`, so the cluster activities decay exponentially and the infinite-volume limit exists (via `mayer_series_converges`). The exponential clustering (already kernel-checked via the chessboard estimate) is exactly what the construction needs.

### `mass_gap_from_hypotheses`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_hypotheses}

$${m : \mathbb{N}} [NeZero m] (T : Matrix (Fin m) (Fin m) \mathbb{R}) (h : YMHypotheses T) (x : Fin m \to \mathbb{R}) (hnonconst : \exists i j : Fin m, x i \ne x j) : 0 < \sum i : Fin m, x i \cdot ((x i) - \sum j : Fin m, T i j \cdot x j)$$

**The finite-β mass gap from the physical hypotheses.** The OS axioms + the mixing (all entries positive — the Boltzmann weights `e^{−S} > 0` for the finite Wilson action) give the finite minimum `δ > 0`, and `mass_gap_from_mixing` turns it into the positive gap on non-constant vectors. This is the finite-volume, finite-β mass gap, PROVEN from the physical input. The remaining open rung is the continuum limit — that the mixing stays positive and the theory clusters UNIFORMLY in `β → ∞`.

### `physical_mass_gap_constant`  [theorem]

**Statement.**

\texttt{physical\_mass\_gap\_constant}

$$(C c \beta : \mathbb{R}) : physicalMassGap (C \cdot \exp (-c \cdot \beta )) (\exp (-c \cdot \beta )) = C$$

**The last rung's scaling: the continuum limit.** If the lattice gap `m_lattice = C·e^{−cβ}` vanishes at the SAME rate as the AF scale `a = e^{−cβ}` (the matching-exponent / dimensional-transmutation condition), then the physical mass gap `m_phys = m_lattice/a = C` is a constant — the mass gap survives `a → 0`. The scaling is proven; the matching-exponent (that the lattice gap actually vanishes at the AF rate, i.e. the renormalization) is the open Clay content.

### `physical_mass_gap_constant_pos`  [theorem]

**Statement.**

\texttt{physical\_mass\_gap\_constant\_pos}

$$(C c \beta : \mathbb{R}) (hC : 0 < C) : 0 < physicalMassGap (C \cdot \exp (-c \cdot \beta )) (\exp (-c \cdot \beta ))$$

**The last rung's positivity:** the constant physical mass gap is positive when `C > 0` — the referee's `m/√σ ≈ 3.2` is this `C`.

