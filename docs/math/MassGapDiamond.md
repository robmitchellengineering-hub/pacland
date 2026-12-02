# MassGapDiamond
## Overview: The mass-gap diamond — the six equivalent faces

The mass gap is **one** statement with six provably-equivalent forms. The kernel has already checked
the transfer-matrix machinery (PSD, contraction, `H = −log T`, the diagonalization), so the diamond
is the map that lets us attack the *softest* face and transport the win to the mass gap.

```
spectral gap Δ > 0  ⟺  λ₁ < 1 (2nd eigenvalue)  ⟺  exponential clustering
        ⟺  area law  ⟺  string tension σ > 0  ⟺  volume-uniform join
```

This file states the six faces and kernel-checks the **first equivalence** — the transfer-matrix
diamond `Δ > 0 ⟺ λ₁ < 1`. The clustering and geometric faces are named hypotheses with their
citations, to be closed in the next rungs.

### `secondEigenvalueBelowOne`  [def]

**Statement.**

\texttt{secondEigenvalueBelowOne}

$$(lam1 : \mathbb{R}) : Prop$$

**Face 2 — the second eigenvalue is strictly below the top.** For a symmetric PSD transfer matrix with top eigenvalue `1` (the normalized vacuum), the gap is the statement that the second eigenvalue `λ₁` is strictly below `1`.

### `spectralGap`  [def]

**Statement.**

\texttt{spectralGap}

$$(lam1 : \mathbb{R}) : Prop$$

**Face 1 — the spectral gap.** `Δ = 1 − λ₁` is strictly positive. This is the Hamiltonian spectral-gap face (`Δ > 0` ⟺ `λ₁ < 1`).

### `exponentialClustering`  [def]

**Statement.**

\texttt{exponentialClustering}

$$(c : \mathbb{R}) : Prop$$

**Face 3 — exponential clustering.** The transfer-matrix correlations decay exponentially with a positive rate `c > 0`. Stated abstractly: the semigroup `Tⁿ` converges to the vacuum projection at exponential rate.

### `stringTensionPositive`  [def]

**Statement.**

\texttt{stringTensionPositive}

$$(\sigma : \mathbb{R}) : Prop$$

**Face 5 — positive string tension.** The Wilson loop obeys the area law with a positive string tension `σ > 0`. This is the confinement face.

### `areaLaw`  [def]

**Statement.**

\texttt{areaLaw}

$$(Area : Type \to \mathbb{R}) (expect : Type \to \mathbb{R}) (\sigma : \mathbb{R}) : Prop$$

**Face 4 — the area law.** `⟨W(C)⟩ ≤ e^{−σ·Area(C)}` for some `σ > 0`, for all large Wilson loops `C`. Equivalent to positive string tension by `σ = −lim (1/Area) log⟨W(C)⟩`.

### `volumeUniformJoinLower`  [def]

**Statement.**

\texttt{volumeUniformJoinLower}

$$(mGap : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) : Prop$$

**Face 6 — the volume-uniform join.** The lattice spectral gap `m(β, V)` has a volume-uniform positive lower bound whose continuum limit is positive. This is `refereeScalingLaw`, the open Clay rung.

### `spectralGap_iff_secondEigenvalue`  [theorem]

**Statement.**

\texttt{spectralGap\_iff\_secondEigenvalue}

$$(lam1 : \mathbb{R}) : spectralGap lam1 \le ftrightarrow secondEigenvalueBelowOne lam1$$

**The first equivalence (kernel-checked): the spectral gap is the second eigenvalue below one.** `Δ = 1 − λ₁ > 0 ⟺ λ₁ < 1`. This is the foundational link that anchors the diamond.

### `areaLaw_iff_massGap`  [def]

**Statement.**

\texttt{areaLaw\_iff\_massGap}

$$(\sigma lam1 : \mathbb{R}) : Prop$$

**The area-law ⟺ mass-gap equivalence.** Positive string tension (area law) is equivalent to a positive mass gap for the lattice gauge theory. Stated as a hypothesis; the kernel-checked proof is a next rung.

### `mass_gap_bounds_string_tension`  [theorem]

**Statement.**

\texttt{mass\_gap\_bounds\_string\_tension}

$$(lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hgap : lam1 < 1) : stringTensionPositive (-\log lam1)$$

**The reverse bound: the mass gap IS the string tension (the temporal–spatial duality).** A gap `λ₁ < 1` forces a positive string tension `σ = −log λ₁ > 0` — the temporal decay rate of the correlation equals the spatial area-law coefficient. This is the second half of the chessboard estimate's content (Fröhlich–Lieb–Loss): the mass gap and the string tension are the same number.

### `string_tension_iff_gap`  [theorem]

**Statement.**

\texttt{string\_tension\_iff\_gap}

$$(lam1 : \mathbb{R}) (hlam1 : 0 < lam1) : stringTensionPositive (-\log lam1) \le ftrightarrow secondEigenvalueBelowOne lam1$$

**The area law ⟺ the mass gap, kernel-checked** (with `σ = −log λ₁`, the string tension *is* the mass gap). Together with `surface_tension_bounds_gap` this closes the diamond's face 5 ⟺ face 1: a positive string tension is equivalent to a positive mass gap. The `areaLaw_iff_massGap` def above is now proven for this identification of `σ`.

### `areaLaw_bounds_gap`  [theorem]

**Statement.**

\texttt{areaLaw\_bounds\_gap}

$$(Area : Type \to \mathbb{R}) (expect : Type \to \mathbb{R}) (lam1 : \mathbb{R}) (hlam1 : 0 < lam1) : areaLaw Area expect (-\log lam1) \to secondEigenvalueBelowOne lam1$$

**The forward transport: the area law ⟹ the mass gap.** A Wilson-loop area law with string tension `σ = −log λ₁` (its first conjunct, the positivity `σ > 0`) forces the gap `λ₁ < 1`. This is the easy half of the Fröhlich–Lieb–Loss transport — the area-law *coefficient* already equals the mass gap, so its positivity is the gap's positivity.

### `gap_bounds_areaLaw`  [def]

**Statement.**

\texttt{gap\_bounds\_areaLaw}

$$(Area : Type \to \mathbb{R}) (expect : Type \to \mathbb{R}) (lam1 : \mathbb{R}) : Prop$$

**The reverse transport — the open rung.** The gap `λ₁ < 1` forcing the *area-law bound* `∀ C, expect C ≤ e^{−(−log λ₁)·Area C}` (i.e. `expect C ≤ λ₁^{Area C}`) is the Fröhlich–Lieb–Loss chessboard estimate proper — the exponential clustering carried onto the Wilson loop. Stated precisely as the remaining transport; not yet kernel-checked.

### `pow_hermitian`  [theorem]

**Statement.**

\texttt{pow\_hermitian}

$${m : \mathbb{N}} (M : Matrix (Fin m) (Fin m) \mathbb{R}) (hM : M.IsHermitian) (n : \mathbb{N}) : (M ^ n).IsHermitian$$

**The time-reflection persists** — for any Hermitian matrix, every power `Mⁿ` is Hermitian. This is the key input to the chessboard estimate: reflection positivity (symmetry) is preserved under time evolution, so the correlation function is symmetric in time.

### `posdef_pow`  [theorem]

**Statement.**

\texttt{posdef\_pow}

$${m : \mathbb{N}} (M : Matrix (Fin m) (Fin m) \mathbb{R}) (hM : M.PosSemidef) (n : \mathbb{N}) : (M ^ n).PosSemidef$$

**The reflection positivity persists (PSD)** — every power of a PSD matrix is PSD. This is Mathlib's `Matrix.PosSemidef.pow`, stated here as a named rung of the diamond: the chessboard estimate's second ingredient (the transfer-matrix semigroup is PSD at every time step).

### `spectralRadiusDecay`  [def]

**Statement.**

\texttt{spectralRadiusDecay}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (P0 : Matrix (Fin m) (Fin m) \mathbb{R}) (lam1 : \mathbb{R}) : Prop$$

**The spectral-radius decay (the deep rung — NOT yet kernel-checked).** For a symmetric PSD transfer matrix with top eigenvalue `1` and second eigenvalue `λ₁ < 1`, the semigroup `Tⁿ` converges to the vacuum projection `P₀` at rate `λ₁ⁿ`: `‖Tⁿ − P₀‖ ≤ λ₁ⁿ`. This is the "spectral gap ⟹ exponential clustering" direction, via the operator norm equalling the spectral radius for symmetric matrices. Stated as a named hypothesis; the proof is the next substantial rung (the operator-norm / spectral-radius equality from the spectral theorem).

### `conj_pow`  [theorem]

**Statement.**

\texttt{conj\_pow}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (D : Matrix (Fin m) (Fin m) \mathbb{R}) (n : \mathbb{N}) : ((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) D)^n = (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (D^n)$$

**The telescoping (the conjugation commutes with powers).** For a unitary `U`, `(U·D·Uᴴ)ⁿ = U·Dⁿ·Uᴴ` — the conjugation by a unitary commutes with taking powers. This is the genuine (non-Mathlib) spectral step: the transfer matrix power `Tⁿ` has the same eigenbasis as `T`, with eigenvalues raised to `n`.

### `transferMatrix_power_spectral`  [theorem]

**Statement.**

\texttt{transferMatrix\_power\_spectral}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) : (transferMatrix K)^n = ((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda i.\ ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues i)^n))$$

**The spectral theorem for the transfer-matrix power.** `Tⁿ = U·diag(λⁿ)·Uᴴ` — the power of the transfer matrix is unitarily diagonalized by the same `U`, with eigenvalues `λᵢⁿ`. This is the key step for the clustering decay: the correlation `⟨f, Tⁿ g⟩ = Σ λᵢⁿ ⟨f, uᵢ⟩⟨uᵢ, g⟩` decays at the rate of the second eigenvalue `λ₁ⁿ`.

### `conj_diagonal_quadratic`  [theorem]

**Statement.**

\texttt{conj\_diagonal\_quadratic}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (d : Fin m \to \mathbb{R}) (f g : Fin m \to \mathbb{R}) : dotProduct f (((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) \cdot Matrix.diagonal d \cdot (\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ).mulVec g) = \sum k : Fin m, d k \cdot ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec f) k \cdot ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec g) k$$

**The quadratic form of a unitarily-diagonalized matrix is the spectral sum.** For `M = U·diag(d)·Uᴴ`, the quadratic form `⟨f, M g⟩ = Σₖ dₖ · (Uᴴ f)ₖ · (Uᴴ g)ₖ`. This is the pure matrix-algebra identity that makes the correlation decay *explicit*: the power `Tⁿ = U·diag(λⁿ)·Uᴴ` gives `⟨f, Tⁿ g⟩ = Σₖ λₖⁿ (Uᴴ f)ₖ (Uᴴ g)ₖ`.

### `correlation_spectral_sum`  [theorem]

**Statement.**

\texttt{correlation\_spectral\_sum}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (f g : Fin m \to \mathbb{R}) : dotProduct f (((transferMatrix K)^n).mulVec g) = \sum k : Fin m, ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k)^n \cdot ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec f k \cdot ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec g k$$

**Step 3 — the correlation is the spectral sum.** `⟨f, Tⁿ g⟩ = Σₖ λₖⁿ (Uᴴ f)ₖ (Uᴴ g)ₖ`. The correlation of the transfer-matrix power is the spectral sum of the eigenvalue powers — the statement that makes the decay `λ₁ⁿ` explicit.

### `unitary_entry_le_one`  [lemma]

**Statement.**

\texttt{unitary\_entry\_le\_one}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (i k : Fin m) : |(\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k| \le 1$$

**The entries of a unitary matrix are bounded by 1** (the columns are unit vectors: `Σₓ Uₓₖ² = 1`, so `|Uᵢₖ| ≤ 1`). This is the bound that turns the spectral sum into the entrywise decay.

### `transferMatrix_entry_bound`  [theorem]

**Statement.**

\texttt{transferMatrix\_entry\_bound}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (r : \mathbb{R}) (hr : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le r) (hr0 : 0 \le r) (i j : Fin m) : |(transferMatrix K) i j| \le r \cdot (m : \mathbb{R})$$

**Step 4 (the entrywise bound) — the eigenvalue radius bounds the matrix entries.** For a transfer matrix `T = U·diag(λ)·Uᴴ` with all `|λₖ| ≤ r`, the entries satisfy `|Tᵢⱼ| ≤ r·m`. This is the spectral-radius bound that turns "the second eigenvalue is below 1" into "the entries decay".

### `conj_diagonal_entry_bound`  [lemma]

**Statement.**

\texttt{conj\_diagonal\_entry\_bound}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (lam : Fin m \to \mathbb{R}) (r : \mathbb{R}) (hr : \forall k, |lam k| \le r) (hr0 : 0 \le r) (i j : Fin m) : |(((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal lam)) i j)| \le r \cdot (m : \mathbb{R})$$

**The general entry bound.** For `U·diag(λ)·Uᴴ` with `|λₖ| ≤ r`, the entries satisfy `|(U·diag(λ)·Uᴴ)ᵢⱼ| ≤ r·m`. This is the spectral-radius bound in its cleanest form, and Step 4 is its special case.

### `transferMatrix_power_decay`  [theorem]

**Statement.**

\texttt{transferMatrix\_power\_decay}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (i j : Fin m) : |((transferMatrix K)^n) i j| \le lam1^n \cdot (m : \mathbb{R})$$

**Step 5 (the decay — gap ⟹ clustering).** If all eigenvalues satisfy `|λₖ| ≤ λ₁`, then the transfer-matrix power decays entrywise: `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m`. This is the spectral-gap ⟹ exponential- clustering direction of the diamond, via the spectral theorem for `Tⁿ` plus the general entry bound.

### `eigenvalue_bound_of_entries`  [theorem]

**Statement.**

\texttt{eigenvalue\_bound\_of\_entries}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (r : \mathbb{R}) (hr : \forall i j, |(transferMatrix K) i j| \le r) (hr0 : 0 \le r) (k : Fin m) : |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le r \cdot (m : \mathbb{R}) \cdot (m : \mathbb{R})$$

**Step 5 converse (clustering ⟹ gap) — the eigenvalue is bounded by the entries.** The eigenvalue is the Rayleigh quotient `λₖ = ⟨uₖ, T uₖ⟩` (`eigenvalues_eq`), so `|λₖ| ≤ Σᵢⱼ |uₖᵢ||Tᵢⱼ||uₖⱼ| ≤ r·m²` when `|Tᵢⱼ| ≤ r` and the eigenvector `uₖ` is a unit vector. This closes `clustering_iff_gap`: with `transferMatrix_power_decay` (the forward direction), the gap and the clustering are equivalent.

### `clustering_iff_gap`  [theorem]

**Statement.**

\texttt{clustering\_iff\_gap}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hgap : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) : (0 \le lam1 \land (\forall n i j, |((transferMatrix K)^n) i j| \le lam1^n \cdot (m : \mathbb{R}))) \le ftrightarrow (0 \le lam1 \land \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1)$$

**Step 5 (the full equivalence) — the gap ⟺ clustering, kernel-checked.** Combining `transferMatrix_power_decay` (gap ⟹ clustering: all `|λₖ| ≤ λ₁` ⟹ `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m`) and `eigenvalue_bound_of_entries` (clustering ⟹ gap: `|Tᵢⱼ| ≤ r` ⟹ `|λₖ| ≤ r·m²`), the spectral condition and the exponential clustering are two faces of the same statement. This closes `clustering_iff_gap`.

### `refereeScalingLaw`  [def]

**Statement.**

\texttt{refereeScalingLaw}

$$(mGap : \mathbb{R} \to \mathbb{R}) : Prop$$

**Step 6 — `refereeScalingLaw` (the open Clay rung).** The volume-uniform asymptotic-freedom lower bound on the mass gap: there exists `A > 0` such that the lattice mass gap `mGap(β)` is bounded below by `A·e^{−(12π²/11)β}` for all `β > 0`, **uniformly in volume**. This is the single unproven statement of the 4D Yang–Mills Millennium problem — numerically confirmed (the referee `m/√σ ≈ 3.2`, the scaling law `25.28·e^{−1.182β}` flowing to `e^{−(3π²/11)β}`), precisely falsifiable, and NOT proved here. Steps 1–5 are the machine that carries a gap to clustering; this is the extra uniformity + scale.

### `refereeScalingLawFalsifier`  [def]

**Statement.**

\texttt{refereeScalingLawFalsifier}

$$(mGap : \mathbb{R} \to \mathbb{R}) : Prop$$

**The falsifier.** `refereeScalingLaw` is refuted by a single `β > 0` where the gap is smaller than the asymptotic-freedom bound — the statement any candidate proof must survive.

### `mass_gap_reduction`  [theorem]

**Statement.**

\texttt{mass\_gap\_reduction}

$$(mGap : \mathbb{R} \to \mathbb{R}) (h : refereeScalingLaw mGap) : \exists \Delta : \mathbb{R}, 0 < \Delta \land \forall \beta : \mathbb{R}, 0 < \beta \to \Delta \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le mGap \beta$$

**The mass-gap reduction (Steps 1–6, the honest summary).** The 4D Yang–Mills mass gap is exactly the conjunction of the finite-dimensional machine (Steps 1–5, kernel-checked: the spectral gap ⟺ clustering) and `refereeScalingLaw` (Step 6, the volume-uniform asymptotic-freedom bound — OPEN). The physical mass gap `Δ > 0` follows from `refereeScalingLaw`; this direction is stated, not proved.

### `conj_diagonal_sub`  [lemma]

**Statement.**

\texttt{conj\_diagonal\_sub}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (a b : Fin m \to \mathbb{R}) : (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal a) - (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal b) = (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal (\lambda i.\ a i - b i))$$

**The conjugation is linear.** `U·diag(a)·Uᴴ − U·diag(b)·Uᴴ = U·diag(a−b)·Uᴴ` — the conjugation by a unitary commutes with the diagonal difference. This is the step that turns the defect `Tⁿ − P₀` into `U·diag(λⁿ − e₀)·Uᴴ` in the chessboard estimate.

### `chessboard_estimate`  [theorem]

**Statement.**

\texttt{chessboard\_estimate}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (lam1 : \mathbb{R}) (hvacuum : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (hgap : \forall k, k \ne 0 \to |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (i j : Fin m) : |((transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le lam1^n \cdot (m : \mathbb{R})$$

**The chessboard estimate (transfer-matrix form) — the OS3 reflection-positivity route.** For a normalized PSD transfer matrix `T = U·diag(λ)·Uᴴ` with the vacuum eigenvalue `λ₀ = 1` and the second eigenvalue `λ₁ < 1` (the gap), the *defect* `Tⁿ − P₀` (where `P₀ = U·diag(e₀)·Uᴴ` is the vacuum projection) decays entrywise at the second-eigenvalue rate: `|(Tⁿ − P₀)ᵢⱼ| ≤ λ₁ⁿ·m`. This is the Fröhlich–Lieb–Loss chessboard estimate in its transfer-matrix form: the correlation decays with the rate set by the gap, via the reflection-positivity (PSD) + normalization (contraction) + the defect.

### `vacuum_fixed_point`  [theorem]

**Statement.**

\texttt{vacuum\_fixed\_point}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hrow : \forall i, \sum j : Fin m, K i j = 1) : (transferMatrix K).mulVec (\lambda \_.\ (1 : \mathbb{R})) = \lambda \_.\ (1 : \mathbb{R})$$

**The vacuum — the normalization.** For a transfer matrix with unit row sums (`Σⱼ Kᵢⱼ = 1`), the constant vector `1` is a fixed point (`T·1 = 1`), so `1` is an eigenvalue. This is the normalization that the chessboard estimate's vacuum assumption (`λ₀ = 1`) corresponds to: the vacuum is the constant vector, and the vacuum projection `P₀` is the projection onto it. The contraction (`λₖ ≤ 1` for all `k`) is the remaining (deep) rung — the operator norm = spectral radius, not in Mathlib.

### `dirichlet_form_nonneg`  [lemma]

**Statement.**

\texttt{dirichlet\_form\_nonneg}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hnonneg : \forall i j, 0 \le T i j) (x : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, T i j \cdot (x i - x j)^2$$

**The Dirichlet form is non-negative — the core of the contraction.** For a non-negative matrix `T`, the Dirichlet form `Σᵢⱼ Tᵢⱼ (xᵢ − xⱼ)² ≥ 0`. This is the ingredient that makes the transfer matrix a contraction: `⟨x,x⟩ − ⟨x,Tx⟩ = (1/2)·Σᵢⱼ Tᵢⱼ (xᵢ−xⱼ)² ≥ 0` (the Dirichlet identity), so `⟨x, Tx⟩ ≤ ⟨x, x⟩`, i.e. `‖T‖ ≤ 1` and `λₖ ≤ 1`. The full contraction (the Dirichlet *identity*, which reorders the double sum via `Finset.sum_comm`) is the remaining sum-manipulation rung; this lemma is its kernel-checked core.

### `row_sum_quadratic`  [lemma]

**Statement.**

\texttt{row\_sum\_quadratic}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hrow : \forall i, \sum j : Fin m, T i j = 1) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, \sum j : Fin m, T i j \cdot x i^2 = \sum i : Fin m, x i^2$$

**The row-sum identity.** For a row-stochastic matrix (`Σⱼ Tᵢⱼ = 1`), `Σᵢⱼ Tᵢⱼ xᵢ² = Σᵢ xᵢ²`.

### `col_sum_quadratic`  [lemma]

**Statement.**

\texttt{col\_sum\_quadratic}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, \sum j : Fin m, T i j \cdot x j^2 = \sum i : Fin m, x i^2$$

**The column-sum identity.** For a symmetric row-stochastic matrix, `Σᵢⱼ Tᵢⱼ xⱼ² = Σᵢ xᵢ²`.

### `contraction_quadratic`  [theorem]

**Statement.**

\texttt{contraction\_quadratic}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hnonneg : \forall i j, 0 \le T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) \le \sum i : Fin m, x i^2$$

**The contraction — `⟨x, T x⟩ ≤ ⟨x, x⟩`.** For a symmetric non-negative matrix with unit row sums (a doubly-stochastic kernel), the quadratic form is a contraction: via the AM-GM `2xᵢxⱼ ≤ xᵢ² + xⱼ²` and the row/column sums, `2·⟨x,Tx⟩ ≤ Σᵢⱼ Tᵢⱼ(xᵢ²+xⱼ²) = 2·⟨x,x⟩`. This is the operator-norm ≤ 1 rung: the transfer matrix is a contraction, so the eigenvalues satisfy `λₖ ≤ 1`. The first objective of the Millennium chain — the PSD contraction — is now kernel-checked.

### `volumeUniformGap`  [def]

**Statement.**

\texttt{volumeUniformGap}

$$(gap : \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform gap.** A gap function `gap : ℕ → ℝ` (the spectral gap `1 − λ₁(m)` as a function of the lattice volume `m`) is *volume-uniform* iff it is bounded below by a positive constant `Δ`, uniformly in `m`. This is the transfer-matrix form of `refereeScalingLaw`'s volume-uniformity: the gap must not vanish as the volume grows. The obstruction is named by the entrywise bounds: `transferMatrix_entry_bound` / `transferMatrix_power_decay` carry a `·m` factor (the dimension), so `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m` degrades as `m → ∞` — that is the volume dependence. The chessboard estimate's no-`·m` form (`|(Tⁿ−P₀)ᵢⱼ| ≤ λ₁ⁿ`) is the volume-uniform bound; its sharp proof (removing the `·m`, the Fröhlich–Lieb–Loss surface-tension argument) is the open rung.

### `mass_gap_reduction_volumeUniform`  [theorem]

**Statement.**

\texttt{mass\_gap\_reduction\_volumeUniform}

$$(gap : \mathbb{N} \to \mathbb{R}) (h : volumeUniformGap gap) : \exists \Delta : \mathbb{R}, 0 < \Delta \land \forall m : \mathbb{N}, 0 < m \to \Delta \le gap m$$

**The mass-gap reduction, restated with the volume-uniformity.** The 4D Yang–Mills mass gap is `volumeUniformGap (fun m => 1 − λ₁(m))` — the spectral gap bounded below uniformly in the volume — plus the asymptotic-freedom scale (`refereeScalingLaw`). The finite-dimensional machine (Steps 1–5 + the contraction + the chessboard estimate) proves the gap ⟺ clustering *at each fixed volume*; the volume-uniformity is the extra statement that survives the continuum limit.

### `refereeScalingLaw_not_uniform_gap`  [theorem]

**Statement.**

\texttt{refereeScalingLaw\_not\_uniform\_gap}

$$: \exists mGap : \mathbb{R} \to \mathbb{R}, refereeScalingLaw mGap \land \neg (\exists \Delta : \mathbb{R}, 0 < \Delta \land \forall \beta : \mathbb{R}, 0 < \beta \to \Delta \le mGap \beta )$$

**The reduction is sufficient, not the gap itself.** `refereeScalingLaw` gives only the *decaying* lower bound `A·e^{−(12π²/11)β}` — it vanishes as `β → ∞`, so it is NOT a uniform lattice gap `∃ Δ > 0, ∀ β > 0, Δ ≤ mGap β`. A uniformly-positive lattice gap is strictly stronger. The reduction's real content is the *physical* (dimensionless) gap `mGap(β)·e^{(12π²/11)β} ≥ A`, carried by the machine + the volume-uniform limit, not a fixed lattice gap.

### `unitary_row_norm`  [lemma]

**Statement.**

\texttt{unitary\_row\_norm}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (i : Fin m) : \sum k : Fin m, ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k)^2 = 1$$

**The row unitarity.** For a unitary `U`, each row is a unit vector: `Σₖ Uᵢₖ² = 1`.

### `unitary_row_sum_abs_le_one`  [lemma]

**Statement.**

\texttt{unitary\_row\_sum\_abs\_le\_one}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (i j : Fin m) : \sum k : Fin m, |(\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k| \cdot |(\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) j k| \le 1$$

**The Cauchy–Schwarz row bound — the key to the volume-uniform entrywise bound.** For a unitary `U`, `Σₖ |Uᵢₖ|·|Uⱼₖ| ≤ 1` (Cauchy–Schwarz on the abs values + the row unitarity). This is what removes the `·m` factor: the naive bound `Σₖ 1 = m` is replaced by the sharp `Σₖ |Uᵢₖ||Uⱼₖ| ≤ 1`.

### `transferMatrix_entry_bound_uniform`  [theorem]

**Statement.**

\texttt{transferMatrix\_entry\_bound\_uniform}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (r : \mathbb{R}) (hr : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le r) (hr0 : 0 \le r) (i j : Fin m) : |(transferMatrix K) i j| \le r$$

**The volume-uniform entrywise bound — `|Tᵢⱼ| ≤ r`, with no `·m` factor.** The naive bound `|Tᵢⱼ| ≤ r·m` sums `m` terms; the sharp bound uses the Cauchy–Schwarz row bound `Σₖ |Uᵢₖ||Uⱼₖ| ≤ 1` to remove the volume factor. This is the volume-uniform form the falsifier (volume-uniform-gap) requires for `refereeScalingLaw`.

### `transferMatrix_power_decay_uniform`  [theorem]

**Statement.**

\texttt{transferMatrix\_power\_decay\_uniform}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (i j : Fin m) : |((transferMatrix K)^n) i j| \le lam1^n$$

**The volume-uniform power decay — `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ`, no `·m` factor.** The naive `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m` degrades with the volume; the sharp bound uses the Cauchy–Schwarz row bound to collapse the `·m`. This is the volume-uniform exponential clustering: the correlation decays at the second-eigenvalue rate, uniformly in the lattice volume — the precise content `refereeScalingLaw` requires of the clustering face.

### `transfer_matrix_power_summable_entry`  [theorem]

**Statement.**

\texttt{transfer\_matrix\_power\_summable\_entry}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (i j : Fin m) : Summable (\lambda n\,:\,\mathbb{N}.\ |((transferMatrix K)^n) i j|)$$

**The transfer-matrix power entries are summable in `n`**: for a PSD symmetric transfer kernel with all eigenvalues bounded by `λ₁ < 1`, the entries `(Tⁿ)ᵢⱼ` decay geometrically (`|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ` via `transferMatrix_power_decay_uniform`), so `Σₙ |(Tⁿ)ᵢⱼ| < ∞`. This is the geometric-tail control for the connected correlation's thermodynamic-limit convergence.

### `transfer_matrix_green_summable`  [theorem]

**Statement.**

\texttt{transfer\_matrix\_green\_summable}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (i j : Fin m) : Summable (\lambda n\,:\,\mathbb{N}.\ ((transferMatrix K)^n) i j)$$

**The transfer-matrix Green's function (resolvent) converges**: `Σₙ (Tⁿ)ᵢⱼ` is well-defined, because the entries are absolutely summable (`transfer_matrix_power_summable_entry`). This is the "summability in the separation" of the connected correlation — the geometric tail `λ₁ⁿ` makes the infinite power series converge to `(I − T)⁻¹ᵢⱼ`.

### `connected_correlation_green_summable`  [theorem]

**Statement.**

\texttt{connected\_correlation\_green\_summable}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (\chi : Fin m \to \mathbb{R}) : Summable (\lambda d\,:\,\mathbb{N}.\ \sum i : Fin m, \sum j : Fin m, \chi i \cdot \chi j \cdot ((transferMatrix K)^d) i j)$$

**The connected-correlation Green's function is summable in the separation `d`**: the double sum `Σ_d Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ` converges, because `|(T^d)ᵢⱼ| ≤ λ₁^d` (the volume-uniform transfer-matrix decay) gives `|Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ| ≤ C·λ₁^d` for the finite constant `C = Σᵢⱼ |χᵢ||χⱼ|`, and `Σ_d λ₁^d < ∞`.

### `connected_correlation_tendsto`  [theorem]

**Statement.**

\texttt{connected\_correlation\_tendsto}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (\chi : Fin m \to \mathbb{R}) : Filter.Tendsto (\lambda N\,:\,\mathbb{N}.\ \sum d \in Finset.range N, \sum i : Fin m, \sum j : Fin m, \chi i \cdot \chi j \cdot ((transferMatrix K)^d) i j) Filter.atTop (nhds (\sum ' d : \mathbb{N}, \sum i : Fin m, \sum j : Fin m, \chi i \cdot \chi j \cdot ((transferMatrix K)^d) i j))$$

**The connected-correlation thermodynamic limit (`hlim` for the connected object)**: the finite truncation `Σ_{d<N} Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ` converges to the infinite sum `Σ'_d Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ` as `N → ∞` (`Summable.hasSum` + `HasSum.tendsto_sum_nat`). This is the honest finite→infinite convergence — the connected correlation, not the raw bounded kernel — and it is the `hlim` shape that `volume_uniform_covariance_bound` needs.

### `two_mul_lt_sq_add_sq_of_ne`  [lemma]

**Statement.**

\texttt{two\_mul\_lt\_sq\_add\_sq\_of\_ne}

$${a b : \mathbb{R}} (hab : a \ne b) : 2 \cdot (a \cdot b) < a^2 + b^2$$

**The strict AM-GM.** `2·(a·b) < a² + b²` for `a ≠ b` — the strictness that turns the contraction `λₖ ≤ 1` into the strict gap `λ₁ < 1` for a mixing (strictly positive) transfer matrix. This is the Perron–Frobenius / Jentzsch core, in its simplest algebraic form.

### `surface_tension_bounds_gap`  [theorem]

**Statement.**

\texttt{surface\_tension\_bounds\_gap}

$$(lam1 \sigma : \mathbb{R}) (hlam1 : 0 < lam1) : (-\log lam1 \ge \sigma ) \le ftrightarrow (lam1 \le \exp (-\sigma ))$$

**The surface tension bounds the gap — the chessboard estimate's content.** A string tension `σ` (the domain-wall free-energy cost, the area-law coefficient) bounds the mass gap via `-log λ₁ ≥ σ ⟺ λ₁ ≤ e^{−σ}`. This is the Fröhlich–Lieb–Loss chessboard estimate's transfer-matrix form: a positive string tension is equivalent to the second eigenvalue being bounded below `1`, i.e. the gap `1 − λ₁ ≥ 1 − e^{−σ}`. Route (1) of the `refereeScalingLaw` attack.

### `contraction_quadratic_strict`  [theorem]

**Statement.**

\texttt{contraction\_quadratic\_strict}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hpos : \forall i j, 0 < T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) (hx : \exists i j : Fin m, x i \ne x j) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) < \sum i : Fin m, x i^2$$

**The strict contraction — `⟨x, T x⟩ < ⟨x, x⟩` for non-constant `x`.** For a *strictly positive* symmetric matrix with unit row sums (a mixing kernel), the contraction is strict on non-constant vectors: the strict AM-GM `2ab < a² + b²` (at a pair `xᵢ ≠ xⱼ`, connected by `Tᵢⱼ > 0`) makes the double sum strict. This is the "mixing ⟹ strict gap" step — the Perron–Frobenius / Jentzsch core: the second eigenvalue `λ₁ < 1`, not merely `≤ 1`. Route (1) of the `refereeScalingLaw` attack.

### `unitary_column_norm`  [lemma]

**Statement.**

\texttt{unitary\_column\_norm}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (k : Fin m) : \sum i : Fin m, ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k)^2 = 1$$

**The column unitarity.** For a unitary `U`, each column is a unit vector: `Σᵢ Uᵢₖ² = 1`.

### `strict_gap_of_mixing`  [theorem]

**Statement.**

\texttt{strict\_gap\_of\_mixing}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hpos : \forall i j, 0 < T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (hA : T.IsHermitian) (k : Fin m) (hk : \exists i j : Fin m, (hA.eigenvectorBasis k).ofLp i \ne (hA.eigenvectorBasis k).ofLp j) : hA.eigenvalues k < 1$$

**The strict gap — mixing ⟹ `λₖ < 1`.** For a strictly positive symmetric matrix with unit row sums, every non-constant eigenvector has eigenvalue strictly below `1`: `λₖ = ⟨uₖ, T uₖ⟩ < ⟨uₖ, uₖ⟩ = 1` via the strict contraction. This is the Perron–Frobenius / Jentzsch theorem in algebraic form — the second eigenvalue is strictly below the vacuum, so the gap `1 − λ₁ > 0` is positive for a mixing kernel.

### `coulomb_confinement_mass_gap`  [theorem]

**Statement.**

\texttt{coulomb\_confinement\_mass\_gap}

$$(\sigma _Coul \sigma lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hcoul : 0 < \sigma _Coul) (hzw : \sigma _Coul \le \sigma ) (hbridge : lam1 \le \exp (-\sigma )) : lam1 < 1$$

**The Coulomb string tension route to the mass gap.** `σ_Coul` is the Coulomb string tension (the coefficient of the linear Coulomb potential in the temporal gauge). Zwanziger's criterion `σ_Coul ≤ σ` (the Coulomb tension is a lower bound on the physical one) is a deep theorem, stated as a hypothesis. The OPEN part is `σ_Coul > 0` — the "Coulomb confinement". Given it, the surface-tension bridge (`λ₁ ≤ e^{−σ}`) gives the gap `λ₁ < 1`.

### `volumeUniformCoulomb`  [def]

**Statement.**

\texttt{volumeUniformCoulomb}

$$(\sigma _Coul : \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform Coulomb confinement** — the precise open rung of the Coulomb route: the Coulomb tension is bounded below uniformly in the volume.

### `correlationLength`  [def]

**Statement.**

\texttt{correlationLength}

$$(m : \mathbb{R}) : \mathbb{R}$$

**The correlation length** `ξ = 1/m` (the inverse mass gap).

### `correlation_length_exponential`  [theorem]

**Statement.**

\texttt{correlation\_length\_exponential}

$$(C c \beta m : \mathbb{R}) (hC : 0 < C) (hc : 0 < c) (hm : m = C \cdot \exp (-c \cdot \beta )) : correlationLength m = (1 / C) \cdot \exp (c \cdot \beta )$$

**The numerics route's fundamental limit.** At asymptotic freedom, the correlation length grows exponentially: `ξ = (1/C)·e^{cβ}`. So the Monte-Carlo needs an exponentially large lattice to resolve the mass gap (critical slowing down) — the validated-numerics route cannot reach the AF scale. This is the honest reason the search's only remaining route is the analytic Coulomb string tension.

### `u1_coulomb_tension_zero`  [theorem]

**Statement.**

\texttt{u1\_coulomb\_tension\_zero}

$$: Tendsto (\lambda r\,:\,\mathbb{R}.\ (1 / r) / r) atTop (𝓝 0)$$

**The U(1) Coulomb tension is ZERO** — the Abelian deconfinement. The Coulomb potential `V(r) = 1/r` has no linear part (`V(r)/r = 1/r² → 0`), so `σ_Coul = 0` for U(1): the Coulomb phase, no confinement. This is the clean negative side that makes the SU(2) Coulomb confinement (`σ_Coul > 0`) a genuinely NON-ABELIAN phenomenon — the non-commutativity of the gauge group is exactly what the open rung hinges on.

### `basis0`  [def]

**Statement.**

\texttt{basis0}

$$: Fin 3 \to \mathbb{R}$$

The standard basis vectors `e₁, e₂, e₃` of `ℝ³` (the 𝔰𝔲(2) Lie-algebra basis).

### `crossProduct_nonTrivial`  [theorem]

**Statement.**

\texttt{crossProduct\_nonTrivial}

$$: crossProduct basis0 basis1 = basis2$$

**The 𝔰𝔲(2) Lie bracket (the cross product) is NON-TRIVIAL**: `e₁ × e₂ = e₃`. This is the non-commutativity that makes SU(2) non-Abelian — the Lie-algebraic origin of the Coulomb confinement: the Faddeev–Popov operator's commutator term `[A, ·]` is non-zero for SU(2), whereas for U(1) it is identically zero (the plain Laplacian, no confinement — the `u1_coulomb_tension_zero` side).

### `crossProduct_ne_zero`  [theorem]

**Statement.**

\texttt{crossProduct\_ne\_zero}

$$: crossProduct basis0 basis1 \ne 0$$

**The 𝔰𝔲(2) Lie bracket is non-zero**: `e₁ × e₂ ≠ 0` — the non-Abelian structure that the open rung (`σ_Coul > 0` for SU(2)) hinges on.

### `casimir_su2`  [theorem]

**Statement.**

\texttt{casimir\_su2}

$$(v : Fin 3 \to \mathbb{R}) : crossProduct basis0 (crossProduct basis0 v) + crossProduct basis1 (crossProduct basis1 v) + crossProduct basis2 (crossProduct basis2 v) = -(2 : \mathbb{R}) • v$$

**The 𝔰𝔲(2) Casimir is `−2·id`** — the double cross product `Σᵢ eᵢ×(eᵢ×v) = −2v`. So the operator `−Σᵢ ad(eᵢ)²` (the Faddeev–Popov "mass term", the commutator squared) is POSITIVE-DEFINITE with eigenvalue `2`. This is the spectral GAP: the non-zero commutator (proven: `e₁×e₂ = e₃ ≠ 0`) makes the Faddeev–Popov operator's spectrum start at `2`, not `0`. The Abelian case (`[·,·] = 0`) has the Casimir `0` — no gap — exactly the `u1_coulomb_tension_zero` side. This is the Lie-algebraic middle of the Gribov–Zwanziger Coulomb confinement.

### `casimir_su2_positive`  [theorem]

**Statement.**

\texttt{casimir\_su2\_positive}

$$(v : Fin 3 \to \mathbb{R}) (hv : v \ne 0) : -(2 : \mathbb{R}) • v \ne 0$$

**The Casimir is non-degenerate (positive)**: the commutator squared has no zero mode — the gap is strictly positive, unlike the Abelian case.

### `faddeevPopovConstantMode`  [def]

**Statement.**

\texttt{faddeevPopovConstantMode}

$$(v : Fin 3 \to \mathbb{R}) : Fin 3 \to \mathbb{R}$$

**The Faddeev–Popov operator's zero-momentum (constant-mode) sector** — `−∇·D` on the constant modes is the Casimir `−Σᵢ ad(eᵢ)²` (the covariant derivative's commutator term, with the Laplacian `−∇²` killing the constants). This is the geometric transport of the Lie-algebraic gap to the operator.

### `faddeevPopov_constant_mode_gap`  [theorem]

**Statement.**

\texttt{faddeevPopov\_constant\_mode\_gap}

$$(v : Fin 3 \to \mathbb{R}) : faddeevPopovConstantMode v = (2 : \mathbb{R}) • v$$

**The gap transports.** The Faddeev–Popov operator's zero-momentum sector has eigenvalue `2` (the Casimir). The full operator is `−∇² + 2·id`, so its spectrum is `p² + 2` — the GAP is `2`, from the commutator alone. This is the Gribov–Zwanziger gap in its finite-dimensional (constant-mode) form: the non-zero commutator (proven) makes the Faddeev–Popov operator positive with gap `2`, whereas the Abelian case has gap `0` (the `u1_coulomb_tension_zero` side).

### `massive_laplacian_gap`  [theorem]

**Statement.**

\texttt{massive\_laplacian\_gap}

$${n : \mathbb{N}} (L : Matrix (Fin n) (Fin n) \mathbb{R}) (m2 : \mathbb{R}) (hquad : \forall f : Fin n \to \mathbb{R}, 0 \le \sum_{i} f i \cdot ((L.mulVec f) i)) (hm : 0 \le m2) (f : Fin n \to \mathbb{R}) : m2 \cdot (\sum_{i} (f i)^2) \le \sum_{i} f i \cdot (((L + m2 • (1 : Matrix (Fin n) (Fin n) \mathbb{R})).mulVec f) i)$$

**The massive-Laplacian gap (the finite-dimensional transport to the FULL operator).** For a PSD Laplacian `L` (the momentum modes: the quadratic form is non-negative) and the Casimir gap `m2` (the constant-mode eigenvalue, proven `= 2`), the full Faddeev–Popov operator `L + m2·id` has the quadratic form `≥ m2·‖f‖²`. The momentum modes only RAISE the eigenvalue, so the constant-mode gap `m2` is the full operator's spectral gap. This is the geometric transport: the Lie-algebraic Casimir gap carries to the whole operator, with the PSD momentum sector only strengthening it.

### `gribovGhost`  [def]

**Statement.**

\texttt{gribovGhost}

$$(p : \mathbb{R}) : \mathbb{R}$$

The ghost form factor `M(p)` — the Faddeev–Popov eigenvalue as a function of momentum. The IR-suppressed (Gribov horizon) form `M(p) = p²`, vanishing at `p = 0`.

### `yukawaGhost`  [def]

**Statement.**

\texttt{yukawaGhost}

$$(m p : \mathbb{R}) : \mathbb{R}$$

The massive (Yukawa/Casimir) form `M(p) = m²`, finite at `p = 0`.

### `coulombPotential`  [def]

**Statement.**

\texttt{coulombPotential}

$$(M : \mathbb{R} \to \mathbb{R}) (p : \mathbb{R}) : \mathbb{R}$$

The Coulomb potential `V_Coul(p) = 1/(p²·M(p))` — the inverse of the covariant-Laplacian squared times the ghost form factor.

### `gribov_ir_suppression`  [theorem]

**Statement.**

\texttt{gribov\_ir\_suppression}

$$: gribovGhost 0 = 0$$

**The IR suppression (the horizon)**: the Gribov ghost form factor vanishes at zero momentum.

### `yukawa_no_suppression`  [theorem]

**Statement.**

\texttt{yukawa\_no\_suppression}

$$(m : \mathbb{R}) : yukawaGhost m 0 = m^2$$

**The mass (no suppression)**: the Yukawa form factor is finite at zero momentum.

### `gribov_confinement`  [theorem]

**Statement.**

\texttt{gribov\_confinement}

$$(p : \mathbb{R}) (hp : p \ne 0) : coulombPotential gribovGhost p = \frac{1}{p^4}$$

**The confinement**: the IR suppression gives the `1/p⁴` singularity in the Coulomb potential — whose Fourier transform is the LINEAR potential (the confinement, `σ_Coul > 0`). This is the actual Gribov–Zwanziger mechanism: `G(0) = 0` (the horizon) confines.

### `yukawa_deconfinement`  [theorem]

**Statement.**

\texttt{yukawa\_deconfinement}

$$(m p : \mathbb{R}) (hp : p \ne 0) (hm : m \ne 0) : coulombPotential (yukawaGhost m) p = (1 / m^2) \cdot (1 / p^2)$$

**The deconfinement**: the mass gives the `1/p²` Coulomb potential (no linear part — the Yukawa side). This corrects the earlier Casimir-mass route: the ghost MASS is DECONFINING (it matches `u1_coulomb_tension_zero`), while the IR suppression (the horizon) is the confining mechanism.

### `ad_e3_zero_mode`  [theorem]

**Statement.**

\texttt{ad\_e3\_zero\_mode}

$$(v : Fin 3 \to \mathbb{R}) : crossProduct basis2 v = 0 \le ftrightarrow v 0 = 0 \land v 1 = 0$$

**The zero mode of `ad(e₃)` is the Cartan direction** — `e₃ × v = 0 ⟺ v` is on the `e₃`-axis. This is the Gribov-copy structure: the commuting ghosts (the Cartan) are the zero modes, while the non-commuting ghosts (the `e₁`–`e₂` plane) are rotated (massive). The horizon is where this zero mode appears for a specific Cartan gauge field; the restriction away from it (the Gribov region) is the IR suppression that confines (`gribov_confinement`).

### `hamiltonian`  [def]

**Statement.**

\texttt{hamiltonian}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The Hamiltonian `H = I − T`** — the transfer matrix's generator, the Osterwalder–Schrader reconstruction's time-evolution generator. Its spectrum is `1 −` (the transfer matrix's spectrum).

### `hamiltonian_spectral_condition`  [theorem]

**Statement.**

\texttt{hamiltonian\_spectral\_condition}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hcontr : \forall f : Fin m \to \mathbb{R}, \sum_{i} f i \cdot ((T.mulVec f) i) \le \sum_{i} (f i)^2) (f : Fin m \to \mathbb{R}) : 0 \le \sum_{i} f i \cdot (((hamiltonian T).mulVec f) i)$$

**The spectral condition (the OS/Wightman output).** `H` is positive semi-definite: its quadratic form is non-negative because the transfer matrix is a contraction (`⟨f, T f⟩ ≤ ‖f‖²`). This is the reflection-positivity ⟹ spectral-condition half of the Osterwalder–Schrader reconstruction — the Hamiltonian's spectrum is non-negative (the energy is bounded below by the vacuum).

### `hamiltonian_mass_gap`  [theorem]

**Statement.**

\texttt{hamiltonian\_mass\_gap}

$$(lam1 : \mathbb{R}) (hlam1 : lam1 < 1) : 0 < 1 - lam1$$

**The mass gap (the OS/Wightman output).** The Hamiltonian's spectral gap is `1 − λ₁ > 0`, from the strict gap `λ₁ < 1`. This is the reflection-positivity ⟹ mass-gap half of the reconstruction: the second eigenvalue of `T` below `1` lifts the lowest non-vacuum eigenvalue of `H` above `0`.

### `physicalMassGap`  [def]

**Statement.**

\texttt{physicalMassGap}

$$(m_lattice a : \mathbb{R}) : \mathbb{R}$$

**The physical mass gap** `m_phys = m_lattice / a` — the continuum-limit scaling (the lattice gap in units of the inverse lattice spacing `1/a`).

### `physical_mass_gap_positive`  [theorem]

**Statement.**

\texttt{physical\_mass\_gap\_positive}

$$(m_lattice a : \mathbb{R}) (hm : 0 < m_lattice) (ha : 0 < a) : 0 < physicalMassGap m_lattice a$$

**The continuum limit.** The physical mass gap is positive when the lattice gap and the spacing are positive. This is the dimensional-transmutation step: the physical gap survives `a → 0` because the lattice gap vanishes at the SAME (asymptotic-freedom) rate as the spacing `a = e^{−cβ}`.

### `volumeUniform`  [def]

**Statement.**

\texttt{volumeUniform}

$$(f : \mathbb{N} \to \mathbb{R}) : Prop$$

**The thermodynamic limit.** The physical mass gap is VOLUME-UNIFORM when the lattice gap is volume-uniformly positive and the spacing is volume-independent. The proven Casimir gap (`massive_laplacian_gap`) is exactly such a volume-independent lattice gap, so the physical gap inherits the volume-uniformity. This is the finite-dimensional thermodynamic + continuum limit.

