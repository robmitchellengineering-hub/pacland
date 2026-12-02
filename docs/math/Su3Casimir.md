# Su3Casimir
## Overview: The SU(3) Casimir — the general-G finite-volume spectral gap

The SU(2) tower's first rung is the Casimir `Σ eᵢ×(eᵢ×v) = −2v` (= 2, the adjoint Casimir). This file is
the SU(3) generalization: the 8 Gell-Mann matrices, their fundamental quadratic Casimir `Σₐ λₐ² = (16/3)·I`,
and the trace normalization `Tr(λₐ λ_b) = 2δ_ab`. Each value is computed, never `def`-ed.

### `su3GellMann`  [def]

**Statement.**

\texttt{su3GellMann}

$$: Fin 8 \to Matrix (Fin 3) (Fin 3) \mathbb{C} | \langle 0, _\rangle \Rightarrow !![0, 1, 0; 1, 0, 0; 0, 0, 0] | \langle 1, _\rangle \Rightarrow !![0, -Complex.I, 0; Complex.I, 0, 0; 0, 0, 0] | \langle 2, _\rangle \Rightarrow !![1, 0, 0; 0, -1, 0; 0, 0, 0] | \langle 3, _\rangle \Rightarrow !![0, 0, 1; 0, 0, 0; 1, 0, 0] | \langle 4, _\rangle \Rightarrow !![0, 0, -Complex.I; 0, 0, 0; Complex.I, 0, 0] | \langle 5, _\rangle \Rightarrow !![0, 0, 0; 0, 0, 1; 0, 1, 0] | \langle 6, _\rangle \Rightarrow !![0, 0, 0; 0, 0, -Complex.I; 0, Complex.I, 0] | \langle 7, _\rangle \Rightarrow !![1 / \sqrt 3, 0, 0; 0, 1 / \sqrt 3, 0; 0, 0, -2 / \sqrt 3] /-- `(1/√3)^2 = 1/3` as a complex number — the \lambda ₇ Gell-Mann normalization. -/ lemma ofReal_sqrt3_inv_sq : ((\sqrt 3 : \mathbb{C})⁻^1 ) ^ 2 = (1 / 3 : \mathbb{C})$$

The 8 Gell-Mann matrices (3×3, Hermitian, traceless, `Tr λₐ² = 2`).

### `ofReal_sqrt3_inv_sq`  [lemma]

**Statement.**

\texttt{ofReal\_sqrt3\_inv\_sq}

$$: ((\sqrt 3 : \mathbb{C})⁻^1 ) ^ 2 = (1 / 3 : \mathbb{C})$$

`(1/√3)² = 1/3` as a complex number — the λ₇ Gell-Mann normalization.

### `su3_gellmann_trace_sq`  [theorem]

**Statement.**

\texttt{su3\_gellmann\_trace\_sq}

$$(a : Fin 8) : Matrix.trace (su3GellMann a ^ 2) = (2 : \mathbb{C})$$

**The Gell-Mann trace normalization**: `Tr(λₐ²) = 2` for every generator.

### `su3_fundamental_casimir`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_casimir}

$$: (\sum a : Fin 8, su3GellMann a ^ 2) = ((16 / 3 : \mathbb{C}) • (1 : Matrix (Fin 3) (Fin 3) \mathbb{C}))$$

**The SU(3) fundamental quadratic Casimir**: `Σₐ λₐ² = (16/3)·I` (the eigenvalue `(N²−1)/N·2 = 16/3` with the `Tr λₐλ_b = 2δ_ab` normalization, for N = 3). The SU(3) generalization of `casimir_su2`.

### `su3_fierz`  [theorem]

**Statement.**

\texttt{su3\_fierz}

$$(M : Matrix (Fin 3) (Fin 3) \mathbb{C}) : (\sum a : Fin 8, su3GellMann a \cdot M \cdot su3GellMann a) = (2 : \mathbb{C}) • (Matrix.trace M) • (1 : Matrix (Fin 3) (Fin 3) \mathbb{C}) - (2 / 3 : \mathbb{C}) • M$$

**The SU(3) Fierz identity**: `Σₐ λₐ·M·λₐ = 2·Tr(M)·I − (2/3)·M` (the `2δ_ab` normalization, `2Tr(M)·I − (2/N)·M` for N = 3). The SU(3) generalization of `su2_pauli_conj_sum` — the conjugation average behind the adjoint Casimir and the heat-kernel spectral identification.

### `su3_adjoint_casimir_action`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_casimir\_action}

$$(M : Matrix (Fin 3) (Fin 3) \mathbb{C}) (hM : Matrix.trace M = 0) : (\sum a : Fin 8, (su3GellMann a ^ 2 \cdot M - (2 : \mathbb{C}) • (su3GellMann a \cdot M \cdot su3GellMann a) + M \cdot su3GellMann a ^ 2)) = (12 : \mathbb{C}) • M$$

**The SU(3) adjoint Casimir action**: `Σₐ [λₐ,[λₐ,M]] = 12·M` for traceless `M` (the double commutator, `Σ λₐ²M − 2Σ λₐMλₐ + MΣ λₐ²`). In the `2δ_ab` normalization the adjoint quadratic Casimir is `12`, so `C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` — the `C₂(G)=N` that feeds the β-function `c = 12π²/(11N)`.

### `su3_fundamental_char_norm`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_char\_norm}

$$(\theta _1 \theta _2 : \mathbb{R}) : su3FundamentalCharacter \theta _1 \theta _2 \cdot star (su3FundamentalCharacter \theta _1 \theta _2 ) = 3 + 2 \cdot (\cos (\theta _1 - \theta _2 ) + \cos (\theta _1 + 2 \cdot \theta _2 ) + \cos (2 \cdot \theta _1 + \theta _2 ))$$

**The SU(3) fundamental character's squared norm**: `|χ_fund|² = 3 + 2·(cos(θ₁−θ₂) + cos(θ₁+2θ₂) + cos(2θ₁+θ₂))` (the 3 diagonal + 6 cross terms of `(e^{iθ₁}+e^{iθ₂}+e^{−i(θ₁+θ₂)})`). The SU(3) analog of the SU(2) `|χ₁|² = 2 + 2cos(2θ)`.

### `su3_weyl_density`  [theorem]

**Statement.**

\texttt{su3\_weyl\_density}

$$(\theta _1 \theta _2 : \mathbb{R}) : \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = 64 \cdot (\sin ((\theta _1 - \theta _2 ) / 2))^2 \cdot (\sin ((\theta _1 + 2 \cdot \theta _2 ) / 2))^2 \cdot (\sin ((2 \cdot \theta _1 + \theta _2 ) / 2))^2$$

**The SU(3) Weyl density** (θ₃ = −θ₁−θ₂): `|Δ|² = 64·sin²((θ₁−θ₂)/2)·sin²((θ₁+2θ₂)/2)·sin²((2θ₁+θ₂)/2)` — the SU(3) Weyl integration measure's density, the 2-torus analog of the SU(2) `sin²θ`.

### `integral_cos_full_period_shift`  [theorem]

**Statement.**

\texttt{integral\_cos\_full\_period\_shift}

$${k : \mathbb{N}} (hk : k \ne 0) (c : \mathbb{R}) : \int \theta in (0 : \mathbb{R})..(2 \cdot \pi), \cos ((k : \mathbb{R}) \cdot \theta + c) = 0$$

`∫₀^{2π} cos(k·θ + c) = 0` for `k ≠ 0` (the full-period cosine integral is phase-independent).

### `double_integral_one`  [lemma]

**Statement.**

\texttt{double\_integral\_one}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), (1 : \mathbb{R}) = 4 \cdot \pi ^ 2$$

The 2-torus volume: `∫₀^{2π}∫₀^{2π} 1 = (2π)²`.

### `weyl_prod_expand`  [lemma]

**Statement.**

\texttt{weyl\_prod\_expand}

$$(\theta _1 \theta _2 : \mathbb{R}) : (1 - \cos (\theta _1 - \theta _2 )) \cdot (1 - \cos (\theta _1 + 2 \cdot \theta _2 )) \cdot (1 - \cos (2 \cdot \theta _1 + \theta _2 )) = 1 - \cos (\theta _1 - \theta _2 ) - \cos (\theta _1 + 2 \cdot \theta _2 ) - \cos (2 \cdot \theta _1 + \theta _2 ) + \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) + \cos (\theta _1 - \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) + \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) - \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 )$$

The pointwise expansion of the Weyl integrand's product: `(1−c₁)(1−c₂)(1−c₃)` expanded.

### `double_integral_triple_cos`  [lemma]

**Statement.**

\texttt{double\_integral\_triple\_cos}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = \pi ^ 2$$

`∫∫ cos(θ₁−θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = π²` (the `cos²(2θ₁+θ₂)` survives, the rest vanish).

### `su3_weyl_measure_normalized`  [theorem]

**Statement.**

\texttt{su3\_weyl\_measure\_normalized}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = 24 \cdot \pi ^ 2$$

**The SU(3) Weyl measure normalization**: `∫∫ |Δ|² dθ₁ dθ₂ = 24π² = |W|·(2π)²`.

### `double_integral_cos_sq`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), (\cos (\theta _1 - \theta _2 ))^2 = 2 \cdot \pi ^ 2$$

`∫∫ cos²(θ₁−θ₂) = 2π²` (the torus average of `cos²`).

### `double_integral_cos2A_cosB_cosC`  [lemma]

**Statement.**

\texttt{double\_integral\_cos2A\_cosB\_cosC}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (2 \cdot \theta _1 - 2 \cdot \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cos(2θ₁−2θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0` (the shifted triple vanishes).

### `double_integral_cos_prod`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_prod}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) \cdot (1 - \cos (\theta _1 - \theta _2 )) \cdot (1 - \cos (\theta _1 + 2 \cdot \theta _2 )) \cdot (1 - \cos (2 \cdot \theta _1 + \theta _2 )) = -\pi ^ 2$$

`∫∫ cos(θ₁−θ₂)·(1−cos(θ₁−θ₂))·(1−cos(θ₁+2θ₂))·(1−cos(2θ₁+θ₂)) = −π²`.

### `su3_char_orthogonality_cross`  [theorem]

**Statement.**

\texttt{su3\_char\_orthogonality\_cross}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = -8 \cdot \pi ^ 2$$

**The SU(3) cross-term integral**: `∫∫ cos(θ₁−θ₂)·|Δ|² = −8π²` (the `cos` weighting of the Weyl density — the input for the character orthogonality).

### `double_integral_cos`  [lemma]

**Statement.**

\texttt{double\_integral\_cos}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) = 0$$

`∫∫ cos(θ₁−θ₂) = 0` (the torus mean of the first `cos`).

### `double_integral_cos2`  [lemma]

**Statement.**

\texttt{double\_integral\_cos2}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 + 2 \cdot \theta _2 ) = 0$$

`∫∫ cos(θ₁+2θ₂) = 0` (the torus mean of the second `cos`).

### `double_integral_cos3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cos(2θ₁+θ₂) = 0` (the torus mean of the third `cos`).

### `su3_char_norm`  [theorem]

**Statement.**

\texttt{su3\_char\_norm}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \| su3FundamentalCharacter \theta _1 \theta _2 \| ^ 2 = 12 \cdot \pi ^ 2$$

**The SU(3) fundamental character norm (torus)**: `∫∫ ‖χ_fund‖² = 12π² = 3·(2π)²` (the three diagonal `e^{iθᵢ}·e^{−iθᵢ}=1` survive, the six cross terms vanish). The SU(3) analog of the SU(2) `hTheta_character_norm`.

### `integral_sin_full_period`  [theorem]

**Statement.**

\texttt{integral\_sin\_full\_period}

$${k : \mathbb{N}} (hk : k \ne 0) : \int \theta in (0 : \mathbb{R})..(2 \cdot \pi), \sin ((k : \mathbb{R}) \cdot \theta ) = 0$$

`∫₀^{2π} sin(k·θ) dθ = 0` for `k ≠ 0` (the full-period sine orthogonality).

### `su3_char_mean`  [theorem]

**Statement.**

\texttt{su3\_char\_mean}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3FundamentalCharacter \theta _1 \theta _2 = 0$$

**The SU(3) fundamental character mean**: `∫∫ χ_fund = 0` (the fundamental is orthogonal to the trivial character — the off-diagonal orthogonality). The SU(3) analog of `hTheta_character_mean`.

### `su3WilsonAction`  [def]

**Statement.**

\texttt{su3WilsonAction}

$$(\theta _1 \theta _2 : \mathbb{R}) : \mathbb{R}$$

The SU(3) Wilson action (the real part of the fundamental character): `Re χ_fund = cosθ₁+cosθ₂+cos(θ₁+θ₂)`.

### `su3_wilson_action_le_three`  [lemma]

**Statement.**

\texttt{su3\_wilson\_action\_le\_three}

$$(\theta _1 \theta _2 : \mathbb{R}) : su3WilsonAction \theta _1 \theta _2 \le 3$$

**The SU(3) Wilson action bound**: `Re χ_fund ≤ 3` (each `cos ≤ 1`).

### `su3_heat_kernel_bound`  [theorem]

**Statement.**

\texttt{su3\_heat\_kernel\_bound}

$$(\beta \theta _1 \theta _2 : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \le \exp (3 \cdot \beta )$$

**The SU(3) heat-kernel bound**: `e^{β·Re χ_fund} ≤ e^{3β}` for `β ≥ 0` (the transfer kernel is bounded by the identity value). The input for the transfer-matrix decay / spectral gap.

### `su3_fundamental_casimir_eq_general`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_casimir\_eq\_general}

$$: (16 / 3 : \mathbb{C}) = 4 \cdot (casimirFund 3 : \mathbb{C})$$

**Reconciliation — the SU(3) fundamental Casimir is the general-N formula**: the Gell-Mann `Σₐ λₐ² = (16/3)·I` is `4·C₂(fund)·I`, where `C₂(fund) = casimirFund 3 = (3²−1)/(2·3) = 4/3` (the `λₐ = 2Tₐ` normalization gives `Σ λₐ² = 4·Σ Tₐ² = 4·C₂(fund)·I`).

### `su3_casimir_ratio_eq_general`  [theorem]

**Statement.**

\texttt{su3\_casimir\_ratio\_eq\_general}

$$: (12 / (16 / 3) : \mathbb{C}) = \frac{2 \cdot (3 : \mathbb{C}) ^ 2}{((3 : \mathbb{C}) ^ 2 - 1)}$$

**Reconciliation — the SU(3) adjoint/fundamental Casimir ratio is the general-N Weyl ratio**: `C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` (from `su3_adjoint_casimir_action` = 12 and `su3_fundamental_casimir` = 16/3).

### `su3_wilson_action_ge_neg_three`  [lemma]

**Statement.**

\texttt{su3\_wilson\_action\_ge\_neg\_three}

$$(\theta _1 \theta _2 : \mathbb{R}) : -3 \le su3WilsonAction \theta _1 \theta _2$$

**The SU(3) Wilson action lower bound**: `−3 ≤ Re χ_fund` (each `cos ≥ −1`).

### `su3_heat_kernel_lower_bound`  [theorem]

**Statement.**

\texttt{su3\_heat\_kernel\_lower\_bound}

$$(\beta \theta _1 \theta _2 : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-3 \cdot \beta ) \le \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 )$$

**The SU(3) heat-kernel lower bound**: `e^{−3β} ≤ e^{β·Re χ_fund}` for `β ≥ 0` (the transfer kernel is bounded below by the minimal Wilson action value). The input for the partition-function positivity.

### `su3_partition_pos`  [theorem]

**Statement.**

\texttt{su3\_partition\_pos}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 < \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) partition-function positivity**: `0 < ∫∫ e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` (the trivial heat-kernel coefficient `c₀ > 0`), via the lower bound `e^{β·Re χ_fund} ≥ e^{−3β}` and the Weyl volume `∫∫|Δ|² = 24π²`. The well-definedness of the spectral gap `λ₁ = c_fund/c₀`.

### `double_integral_cos_theta1`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 = 0$$

`∫∫ cos θ₁ = 0` (the torus mean of the first coordinate).

### `double_integral_cos_theta1_c1`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) = 0$$

`∫∫ cos θ₁·cos(θ₁−θ₂) = 0` (the first coordinate against the first difference).

### `double_integral_cos_theta1_c2`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c2}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) = 0$$

`∫∫ cos θ₁·cos(θ₁+2θ₂) = 0`.

### `double_integral_cos_theta1_c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cos θ₁·cos(2θ₁+θ₂) = 0`.

### `double_integral_cos_theta1_c1c2`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1c2}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁−θ₂)·cos(θ₁+2θ₂) = 0` (the first coordinate against two differences).

### `double_integral_cos_theta1_c1c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁−θ₂)·cos(2θ₁+θ₂) = 0`.

### `double_integral_cos_theta1_c2c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c2c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0`.

### `double_integral_cos_theta1_c1c2c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1c2c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁−θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0` (the 4-fold product, no constant term).

### `su3_char_mean_weyl`  [theorem]

**Statement.**

\texttt{su3\_char\_mean\_weyl}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = 0$$

**The SU(3) Weyl mean**: `∫∫ Re χ_fund · |Δ|² = 0` (the fundamental character is orthogonal to the trivial under the Weyl measure — the β=0 spectral-gap input).

### `su3_gap_integrand_nonneg`  [lemma]

**Statement.**

\texttt{su3\_gap\_integrand\_nonneg}

$$(\beta \theta _1 \theta _2 : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 \le (3 - su3WilsonAction \theta _1 \theta _2 ) \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) spectral-gap integrand is non-negative**: `(3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ 0` (since `Re χ_fund ≤ 3`, `e^{·} > 0`, `|Δ|² ≥ 0`). The gap is the integral of this.

### `su3_spectral_gap_nonneg`  [theorem]

**Statement.**

\texttt{su3\_spectral\_gap\_nonneg}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 \le 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) spectral gap is non-negative**: `0 ≤ 3·c₀ − c_fund = ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²`. The strict positivity (`<`) is the genuinely non-trivial mass gap, proved next.

### `su3_gap_at_pi_pi_over_three`  [lemma]

**Statement.**

\texttt{su3\_gap\_at\_pi\_pi\_over\_three}

$$: su3WilsonAction \pi (\pi / 3) = -1 \land \| su3WeylDenominator \pi (\pi / 3) (-(\pi + \pi / 3))\| ^ 2 = 3$$

At `(θ₁,θ₂) = (π, π/3)`: `Re χ_fund = −1`, so `3 − Re χ_fund = 4`, and `|Δ|² = 3`.

### `su3_gap_integrand_pos_at`  [lemma]

**Statement.**

\texttt{su3\_gap\_integrand\_pos\_at}

$$(\beta : \mathbb{R}) : 0 < (3 - su3WilsonAction \pi (\pi / 3)) \cdot \exp (\beta \cdot su3WilsonAction \pi (\pi / 3)) \cdot \| su3WeylDenominator \pi (\pi / 3) (-(\pi + \pi / 3))\| ^ 2$$

The gap integrand is strictly positive at `(π, π/3)`: `f = 4·e^{−β}·3 = 12·e^{−β} > 0`.

### `su3_spectral_gap`  [theorem]

**Statement.**

\texttt{su3\_spectral\_gap}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 < 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) spectral gap is strict**: `0 < 3·c₀ − c_fund = ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` — the transfer-matrix top eigenvalue is strictly below the trivial (the SU(3) mass gap).

### `su3_partition_upper`  [theorem]

**Statement.**

\texttt{su3\_partition\_upper}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 \le \exp (3 \cdot \beta ) \cdot (24 \cdot \pi ^ 2)$$

**The SU(3) partition-function upper bound**: `c₀ = ∫∫ e^{β·Re χ_fund}·|Δ|² ≤ e^{3β}·24π²` (via `Re χ_fund ≤ 3` and the Weyl volume).

### `su3_gap_lower`  [theorem]

**Statement.**

\texttt{su3\_gap\_lower}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-3 \cdot \beta ) \cdot (72 \cdot \pi ^ 2) \le 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) gap lower bound**: `3·c₀ − c_fund ≥ e^{−3β}·72π²` (via `Re χ_fund ≥ −3` and the Weyl mean).

### `su3_mass_gap_lower`  [theorem]

**Statement.**

\texttt{su3\_mass\_gap\_lower}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-6 \cdot \beta ) \cdot (3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2)) \le 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) mass-gap lower bound**: `e^{−6β}·3·c₀ ≤ 3·c₀ − c_fund` for `β ≥ 0` (the gap is at least `e^{−6β}` of the trivial coefficient). The SU(3) analog of the SU(2) `heat_kernel_gap_sharp` lower bound.

### `su3_gap_identity`  [lemma]

**Statement.**

\texttt{su3\_gap\_identity}

$$(\theta _1 \theta _2 : \mathbb{R}) : 3 - su3WilsonAction \theta _1 \theta _2 = (1 - \cos \theta _1 ) + (1 - \cos \theta _2 ) + (1 - \cos (\theta _1 + \theta _2 ))$$

**The SU(3) gap decomposition**: `3 − Re χ_fund = (1−cosθ₁) + (1−cosθ₂) + (1−cos(θ₁+θ₂))` (each term is the local curvature near the identity — the input for the Laplace asymptotics).

### `su3_gap_quadratic_bound`  [lemma]

**Statement.**

\texttt{su3\_gap\_quadratic\_bound}

$$(\theta _1 \theta _2 : \mathbb{R}) : 3 - su3WilsonAction \theta _1 \theta _2 \le \frac{(\theta _1 ^ 2 + \theta _2 ^ 2 + (\theta _1 + \theta _2 ) ^ 2)}{2}$$

**The SU(3) gap quadratic bound**: `3 − Re χ_fund ≤ (θ₁² + θ₂² + (θ₁+θ₂)²)/2` (via `1 − cosθ ≤ θ²/2`). The second-order (Gaussian) curvature of the gap near the identity.

### `one_sub_cos_le_sq`  [lemma]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq}

$$(\theta : \mathbb{R}) : 1 - \cos \theta \le \frac{\theta ^ 2}{2}$$

`1 - cos θ ≤ θ²/2` — the elementary quadratic bound used by the gap lower bounds.

### `su3_wilson_action_ge_quadratic`  [lemma]

**Statement.**

\texttt{su3\_wilson\_action\_ge\_quadratic}

$$(\theta _1 \theta _2 : \mathbb{R}) : \frac{3 - (\theta _1 ^ 2 + \theta _2 ^ 2 + (\theta _1 + \theta _2 ) ^ 2)}{2} \le su3WilsonAction \theta _1 \theta _2$$

**The SU(3) Wilson-action quadratic lower bound**: `Re χ_fund ≥ 3 − (θ₁² + θ₂² + (θ₁+θ₂)²)/2` (via `cosθ ≥ 1 − θ²/2`). The Gaussian decay `e^{β·Re χ_fund} ≤ e^{3β}·e^{−β·(θ₁²+θ₂²+(θ₁+θ₂)²)/2}` input for the Laplace concentration.

### `su3_weyl_density_le_poly`  [lemma]

**Statement.**

\texttt{su3\_weyl\_density\_le\_poly}

$$(\theta _1 \theta _2 : \mathbb{R}) : \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 \le (\theta _1 - \theta _2 ) ^ 2 \cdot (\theta _1 + 2 \cdot \theta _2 ) ^ 2 \cdot (2 \cdot \theta _1 + \theta _2 ) ^ 2$$

**The SU(3) Weyl density polynomial upper bound**: `|Δ|² ≤ (θ₁−θ₂)²·(θ₁+2θ₂)²·(2θ₁+θ₂)²` (via `|sin x| ≤ |x|`, so `64·sin²(x/2) ≤ x²`). The degree-6 bound that makes the near-identity Gaussian integral finite.

