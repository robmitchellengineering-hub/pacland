# SuNMassGap
## Overview: The SU(N) 4D mass-gap lift (the general-N analog of the SU(2)/SU(3) spectral identification)

This file carries the general-N pieces of the Clay existence/mass-gap tail: the SU(N) Wilson action
(the real part of the fundamental character), its bound, and the fundamental character with its Weyl
denominator — the input for the general-N heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` and the N-dependent mass
constant m(N) (reducing to 1/4 at N=2 and the SU(3) value at N=3).

The SU(2)/SU(3) ladders are DONE (Su3Casimir.lean); this file lifts them, it does not re-derive them.

### `suNWilsonAction`  [def]

**Statement.**

\texttt{suNWilsonAction}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{R}$$

**The SU(N) Wilson action** — the real part of the fundamental character on the maximal torus: `Re χ_fund(θ) = Σ_j cos θ_j`. For N=2 this is `cos θ` (the SU(2) case) and for N=3 it is `cos θ₁+cos θ₂+cos(θ₁+θ₂)` under the traceless constraint `θ₃=−(θ₁+θ₂)`.

### `suN_wilson_action_le_N`  [lemma]

**Statement.**

\texttt{suN\_wilson\_action\_le\_N}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : suNWilsonAction N \theta \le N$$

**The SU(N) Wilson-action bound** — `Re χ_fund ≤ N` (each `cos θ_j ≤ 1`, N terms). The N-dimensional analog of the SU(3) `su3_wilson_action_le_three`.

### `suNCharFund`  [def]

**Statement.**

\texttt{suNCharFund}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{C}$$

**The SU(N) fundamental character** on the maximal torus: `χ_fund(θ) = Σ_j e^{iθ_j}` (the trace of the fundamental representation at the torus element `diag(e^{iθ_1},…,e^{iθ_N})`).

### `suNCharFund_re`  [lemma]

**Statement.**

\texttt{suNCharFund\_re}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (suNCharFund N \theta ).re = suNWilsonAction N \theta$$

**The SU(N) Wilson action is the real part of the fundamental character** — `Re χ_fund = Σ_j cos θ_j`.

### `suNWeylDenominator`  [def]

**Statement.**

\texttt{suNWeylDenominator}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{C}$$

**The SU(N) Weyl denominator** on the maximal torus: `Δ(θ) = ∏_{i<j} (e^{iθ_i} − e^{iθ_j})`. Its absolute square is the SU(N) measure factor `∏_{i<j} |e^{iθ_i} − e^{iθ_j}|²` that weights the spectral integrals (the N-dimensional analog of the SU(3) `su3WeylDenominator`).

### `su2_suNWilsonAction`  [lemma]

**Statement.**

\texttt{su2\_suNWilsonAction}

$$(\theta _0 \theta _1 : \mathbb{R}) : suNWilsonAction 2 (\lambda i.\ if i = 0 then \theta _0 else \theta _1 ) = \cos \theta _0 + \cos \theta _1$$

**The SU(2) Wilson action agrees with the single-angle case** — for N=2, `suNWilsonAction 2` is `cos θ₀ + cos θ₁` (the two eigenvalues, tracing the traceless `θ₁ = −θ₀` convention recovers `cos θ`).

### `suN_wilson_action_ge_neg_N`  [lemma]

**Statement.**

\texttt{suN\_wilson\_action\_ge\_neg\_N}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : -(N : \mathbb{R}) \le suNWilsonAction N \theta$$

**The SU(N) Wilson-action lower bound** — `−N ≤ Re χ_fund` (each `cos θ_j ≥ −1`, N terms).

### `suN_heat_kernel_bound`  [theorem]

**Statement.**

\texttt{suN\_heat\_kernel\_bound}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (\beta \cdot suNWilsonAction N \theta ) \le \exp (N \cdot \beta )$$

**The SU(N) heat-kernel bound** — `e^{β·Re χ_fund} ≤ e^{Nβ}` for `β ≥ 0` (the transfer kernel is bounded by the identity value). The N-dimensional analog of the SU(3) `su3_heat_kernel_bound`.

### `suN_heat_kernel_lower_bound`  [theorem]

**Statement.**

\texttt{suN\_heat\_kernel\_lower\_bound}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-N \cdot \beta ) \le \exp (\beta \cdot suNWilsonAction N \theta )$$

**The SU(N) heat-kernel lower bound** — `e^{−Nβ} ≤ e^{β·Re χ_fund}` for `β ≥ 0` (the kernel is at least the far-from-identity value). The N-dimensional analog of the SU(3) `su3_heat_kernel_lower_bound`.

### `suN_gap_identity`  [lemma]

**Statement.**

\texttt{suN\_gap\_identity}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (N : \mathbb{R}) - suNWilsonAction N \theta = \sum j : Fin N, (1 - \cos (\theta j))$$

**The SU(N) gap decomposition** — `N − Re χ_fund = Σ_j (1 − cos θ_j)` (each term is the local curvature near the identity — the input for the Laplace asymptotics of the heat kernel). The N-dimensional analog of the SU(3) `su3_gap_identity`.

### `suN_gap_integrand_nonneg`  [lemma]

**Statement.**

\texttt{suN\_gap\_integrand\_nonneg}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : 0 \le ((N : \mathbb{R}) - suNWilsonAction N \theta ) \cdot \exp (\beta \cdot suNWilsonAction N \theta ) \cdot \| suNWeylDenominator N \theta \| ^ 2$$

**The SU(N) spectral-gap integrand is pointwise non-negative** — `(N − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ 0` for `β ≥ 0` (each factor is non-negative). The N-dimensional analog of the SU(3) `su3_gap_integrand_nonneg` — the input for the spectral gap `N·c₀ − c_fund > 0`.

### `suN_gap_pointwise_lower`  [lemma]

**Statement.**

\texttt{suN\_gap\_pointwise\_lower}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-N \cdot \beta ) \cdot (((N : \mathbb{R}) - suNWilsonAction N \theta ) \cdot \| suNWeylDenominator N \theta \| ^ 2) \le ((N : \mathbb{R}) - suNWilsonAction N \theta ) \cdot \exp (\beta \cdot suNWilsonAction N \theta ) \cdot \| suNWeylDenominator N \theta \| ^ 2$$

**The SU(N) pointwise mass-gap lower inequality** — `e^{−Nβ}·(N − Re χ_fund)·|Δ|² ≤ (N − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` (the heat-kernel lower bound weighted by the non-negative gap factor). The N-dimensional analog of the pointwise step in the SU(3) `su3_gap_lower` — the input for `e^{−Nβ}·(volume) ≤ N·c₀ − c_fund`.

### `massConstant`  [noncomputable def]

**Statement.**

\texttt{massConstant}

$$(N : \mathbb{N}) : \mathbb{R}$$

**The SU(N) 4D mass constant** — the N-dependent analog of SU(2)'s `1/4`: `m(N) = 1/(2·C₂(adj)) = 1/(2N)` (the adjoint Casimir is the lowest non-trivial mode of the heat kernel, so the sharp mass is the `1/(2·C₂(adj))` value — for SU(2) this is `1/(2·2) = 1/4`). This is the *definitional form* of the mass constant; its derivation from the SU(N) heat-kernel asymptotics `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` is the remaining spectral-identification step (not over-claimed here).

### `massConstant_su2`  [theorem]

**Statement.**

\texttt{massConstant\_su2}

$$: massConstant 2 = \frac{(1 : \mathbb{R})}{4}$$

**The SU(2) mass constant is `1/4`** — `m(2) = 1/(2·2) = 1/4`, matching the sharp cutoff-independence `β·(1 − I₁/I₀) → 1/4` proved in the SU(2) ladder.

### `massConstant_su3`  [theorem]

**Statement.**

\texttt{massConstant\_su3}

$$: massConstant 3 = \frac{(1 : \mathbb{R})}{6}$$

**The SU(3) mass constant is `1/6`** — `m(3) = 1/(2·3) = 1/6` (the adjoint Casimir `C₂(adj) = 3`).

### `massConstant_pos`  [theorem]

**Statement.**

\texttt{massConstant\_pos}

$$(N : \mathbb{N}) (hN : 1 \le N) : 0 < massConstant N$$

**The SU(N) mass constant is positive for N ≥ 1** — `0 < m(N)` (the adjoint Casimir is positive).

### `fundDim`  [def]

**Statement.**

\texttt{fundDim}

$$(N : \mathbb{N}) : \mathbb{N}$$

**The SU(N) fundamental-representation dimension** — `d_fund = N` (the Weyl dimension formula `d_λ = ∏_{i<j} (λ_i − λ_j + j − i)/(j − i)` at the fundamental weight `(1,0,…,0)`).

### `adjointDim`  [def]

**Statement.**

\texttt{adjointDim}

$$(N : \mathbb{N}) : \mathbb{N}$$

**The SU(N) adjoint-representation dimension** — `d_adj = N²−1` (the Weyl dimension formula at the adjoint weight — the dimension of the Lie algebra `su(N)`).

### `fundDim_su2`  [theorem]

**Statement.**

\texttt{fundDim\_su2}

$$: fundDim 2 = 2$$

**The SU(2) dimensions** — `d_fund = 2` (spin-1/2) and `d_adj = 3` (spin-1).

### `adjointDim_su3`  [theorem]

**Statement.**

\texttt{adjointDim\_su3}

$$: adjointDim 3 = 8$$

**The SU(3) adjoint dimension** — `d_adj = 8` (the eight gluons).

### `adjointDim_eq`  [lemma]

**Statement.**

\texttt{adjointDim\_eq}

$$(N : \mathbb{N}) : adjointDim N = N \cdot N - 1$$

**The SU(N) adjoint dimension is the rank-1 gap multiplicity** — `d_adj = N²−1` is the number of non-trivial generators whose collective mode carries the mass gap (the `N²−1` in the heat-kernel coefficient). This names the multiplicity in `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`.

### `suNCharFund_at_identity`  [theorem]

**Statement.**

\texttt{suNCharFund\_at\_identity}

$$(N : \mathbb{N}) : suNCharFund N (\lambda \_.\ 0) = (N : \mathbb{C})$$

**The SU(N) fundamental character at the identity is N** — `χ_fund(0) = Σ_j 1 = N` (the trace of the identity in the fundamental representation, i.e. its dimension).

### `suNCharAdjoint`  [noncomputable def]

**Statement.**

\texttt{suNCharAdjoint}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{C}$$

**The SU(N) adjoint character** — `χ_adj = |χ_fund|² − 1` (the adjoint is the `N ⊗ N̄` tensor product minus the trivial representation, so its character is the fundamental's absolute square minus 1).

### `suNCharAdjoint_at_identity`  [theorem]

**Statement.**

\texttt{suNCharAdjoint\_at\_identity}

$$(N : \mathbb{N}) : suNCharAdjoint N (\lambda \_.\ 0) = (N : \mathbb{C}) ^ 2 - 1$$

**The SU(N) adjoint character at the identity is N²−1** — `χ_adj(0) = N²−1` (the adjoint dimension, the number of non-trivial generators). This is the Weyl character formula's value at the identity.

### `suNCharAdjoint_at_identity_nonneg`  [theorem]

**Statement.**

\texttt{suNCharAdjoint\_at\_identity\_nonneg}

$$(N : \mathbb{N}) (hN : 1 \le N) : 0 \le (N : \mathbb{R}) ^ 2 - 1$$

**The SU(N) adjoint character is real and non-negative at the identity** — `χ_adj(0) = N²−1 ≥ 0` for N ≥ 1 (the adjoint dimension).

### `one_sub_cos_le_sq`  [lemma]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq}

$$(\theta : \mathbb{R}) : 1 - \cos \theta \le \frac{\theta ^ 2}{2}$$

**The cosine quadratic upper bound** — `1 − cos θ ≤ θ²/2` (the local curvature input for the stationary-phase asymptotics of the heat kernel). Proof: `1 − cos θ = 2·sin²(θ/2) ≤ 2·(θ/2)² = θ²/2`.

### `suN_gap_quadratic_upper`  [lemma]

**Statement.**

\texttt{suN\_gap\_quadratic\_upper}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (N : \mathbb{R}) - suNWilsonAction N \theta \le \frac{(\sum j : Fin N, \theta j ^ 2)}{2}$$

**The SU(N) gap quadratic upper bound** — `N − Re χ_fund ≤ (Σ θ_j²)/2` (each `1 − cos θ_j ≤ θ_j²/2`, summed). This is the quadratic approximation of the gap near the identity, the input for the upper half of the stationary-phase asymptotics of the heat kernel.

### `sum_sq_sub`  [lemma]

**Statement.**

\texttt{sum\_sq\_sub}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (\sum i : Fin N, \sum j : Fin N, (\theta i - \theta j) ^ 2) = 2 \cdot (N : \mathbb{R}) \cdot (\sum j : Fin N, \theta j ^ 2) - 2 \cdot (\sum j : Fin N, \theta j) ^ 2$$

**The Vandermonde↔Casimir identity** — `Σ_{i,j} (θ_i − θ_j)² = 2N·Σ θ_j² − 2(Σ θ_j)²`. This is the algebraic core of the Weyl-measure second moment: the squared Vandermonde (summed) is the SU(N)-invariant quadratic form `N·Σθ² − (Σθ)²`, whose traceless (`Σθ=0`) value is `N·Σθ²` — the fundamental Casimir.

### `sum_sq_sub_traceless`  [lemma]

**Statement.**

\texttt{sum\_sq\_sub\_traceless}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) (h : \sum j : Fin N, \theta j = 0) : (\sum i : Fin N, \sum j : Fin N, (\theta i - \theta j) ^ 2) = 2 \cdot (N : \mathbb{R}) \cdot (\sum j : Fin N, \theta j ^ 2)$$

**The traceless Vandermonde form is the fundamental Casimir** — when `Σ θ_j = 0`, `Σ_{i,j} (θ_i − θ_j)² = 2N·Σ θ_j²` (the squared Vandermonde is `N` times the sum of squares, the fundamental Casimir's quadratic form).

### `card_pairs`  [lemma]

**Statement.**

\texttt{card\_pairs}

$$(N : \mathbb{N}) : 2 \cdot (\sum i : Fin N, \sum j : Fin N, (if i < j then (1 : \mathbb{N}) else 0)) = N \cdot (N - 1)$$

**The pair count** — `2·#{i<j} = N(N−1)` (the number of ordered pairs `i<j` in `Fin N` is `N(N−1)/2`). This is the degree of the squared Vandermonde `∏_{i<j}(θᵢ−θⱼ)²`, the input for the homogeneity argument of the Selberg second moment.

### `suNVandermondeSq`  [def]

**Statement.**

\texttt{suNVandermondeSq}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{R}$$

**The real squared Vandermonde** — `∏_{i<j} (θ_i − θ_j)²` (the near-identity form of the Weyl denominator's absolute square, the measure weight in the Selberg integral).

### `suNVandermondeSq_homogeneous`  [lemma]

**Statement.**

\texttt{suNVandermondeSq\_homogeneous}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) (t : \mathbb{R}) : suNVandermondeSq N (\lambda i.\ t \cdot \theta i) = t ^ (N \cdot (N - 1)) \cdot suNVandermondeSq N \theta$$

**The squared Vandermonde is homogeneous of degree `N(N−1)`** — scaling the angles by `t` scales `∏_{i<j}(θᵢ−θⱼ)²` by `t^(N(N−1))` (each of the `N(N−1)/2` factors contributes `t²`). This is the degree input for the homogeneity argument of the Selberg second moment.

### `integral_gaussian_moment`  [lemma]

**Statement.**

\texttt{integral\_gaussian\_moment}

$$(a b : \mathbb{R}) : \int x in a..b, (x ^ 2 - 1) \cdot \exp (-(x ^ 2) / 2) = (-b \cdot \exp (-(b ^ 2) / 2)) - (-a \cdot \exp (-(a ^ 2) / 2))$$

**The Gaussian second-moment identity** — `∫ (x²−1)·e^(−x²/2) dx = [−x·e^(−x²/2)]` on any interval (the fundamental theorem for `f x = −x·e^(−x²/2)`, whose derivative is `(x²−1)·e^(−x²/2)`). This is the 1D Gaussian moment: in the infinite-volume limit the boundary term vanishes, giving `∫ x²·e^(−x²/2) = ∫ e^(−x²/2)`, i.e. the ratio `1/β` that feeds the Selberg second moment.

### `massConstantWeyl`  [noncomputable def]

**Statement.**

\texttt{massConstantWeyl}

$$(N : \mathbb{N}) : \mathbb{R}$$

**The Weyl-weighted mass constant** — `m_Weyl(N) = d_adj/(2N) = (N²−1)/(2N)` = the fundamental Casimir (the actual transfer mass, the Weyl-measure normalization). This is the alternative to the unweighted `massConstant N = 1/(2N)`; the spectral identification (the Selberg second moment) decides which is the correct convention.

### `massConstantWeyl_eq`  [lemma]

**Statement.**

\texttt{massConstantWeyl\_eq}

$$(N : \mathbb{N}) (hN : 1 \le N) : massConstantWeyl N = \frac{((N : \mathbb{R}) ^ 2 - 1)}{(2 \cdot (N : \mathbb{R}))}$$

**The Weyl-weighted mass constant equals the fundamental Casimir** — `m_Weyl(N) = (N²−1)/(2N) = casimirFund N` (the SU(N) fundamental Casimir's standard value).

### `massConstantWeyl_vs_massConstant`  [lemma]

**Statement.**

\texttt{massConstantWeyl\_vs\_massConstant}

$$(N : \mathbb{N}) (hN : 1 \le N) : massConstantWeyl N = massConstant N \cdot ((N : \mathbb{R}) ^ 2 - 1)$$

**The two mass-constant conventions differ by the adjoint dimension** — `m_Weyl(N) = m(N)·(N²−1)` (the Weyl-weighted mass is the unweighted `1/(2N)` scaled by `d_adj = N²−1`). This records the normalization tension: at N=2, `m_Weyl = 1/4·3 = 3/4` while the goal's unweighted `m(2) = 1/4`.

### `massConstantWeyl_eq_casimirFund`  [lemma]

**Statement.**

\texttt{massConstantWeyl\_eq\_casimirFund}

$$(N : \mathbb{N}) (hN : 1 \le N) : massConstantWeyl N = casimirFund N$$

**The Weyl-weighted mass constant equals the fundamental Casimir** — `m_Weyl(N) = casimirFund N` (the SU(N) fundamental Casimir, `(N²−1)/(2N)`). This ties the general-N mass constant's Weyl-weighted form to the already-kernel-checked `casimirFund` (YMMassGap2D). The spectral identification (the Selberg/GUE traceless second moment) is what derives `m(N) = casimirFund N` from the heat kernel; this lemma records the equality of the two *definitional* forms, not the derivation.

### `vandermonde_degree_add_dim`  [lemma]

**Statement.**

\texttt{vandermonde\_degree\_add\_dim}

$$(N : \mathbb{N}) : N \cdot (N - 1) + (N - 1) = adjointDim N$$

**The scaling exponent of the Weyl partition is the adjoint dimension** — `N(N−1) + (N−1) = N²−1` (the squared-Vandermonde degree `N(N−1)` plus the `N−1` traceless Gaussian degrees = the adjoint dimension). This is the algebraic core of the scaling homogeneity `Z_N(β) = β^(−(N²−1)/2)·Z_N(1)` that yields `⟨Σθⱼ²⟩ = (N²−1)/β` by differentiating the log (no Selberg-table lookup).

### `adjointDim_eq_twoN_casimirFund`  [lemma]

**Statement.**

\texttt{adjointDim\_eq\_twoN\_casimirFund}

$$(N : \mathbb{N}) (hN : 1 \le N) : (adjointDim N : \mathbb{R}) = 2 \cdot (N : \mathbb{R}) \cdot casimirFund N$$

**The scaling exponent equals the fundamental Casimir times 2N** — `N²−1 = 2N·casimirFund N` (the adjoint dimension is `2N` times the fundamental Casimir `(N²−1)/(2N)`).

