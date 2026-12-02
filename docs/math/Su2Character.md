# Su2Character
## Overview: The SU(2) character and its Weyl bound

The character `χ_j` of the spin-j representation of SU(2), evaluated on the diagonal torus, is
`χ_j(θ) = sin((2j+1)θ)/sin θ`. Its Weyl bound `|sin((2j+1)θ)| ≤ (2j+1)·|sin θ|` (the character is
bounded by its dimension) is the "small oscillation" of the character — the input that makes the
heat-kernel character expansion `exp(β·Tr U) = Σ (2j+1)·I_{2j+1}(2β)/β·χ_j(U)` converge.

### `su2_character`  [def]

**Statement.**

\texttt{su2\_character}

$$(j : \mathbb{N}) (\theta : \mathbb{R}) : \mathbb{R}$$

The SU(2) character of the spin-j representation, evaluated on the diagonal torus `g = diag(e^{iθ}, e^{-iθ})`: `χ_j(θ) = sin((2j+1)θ)/sin θ` (the Weyl character formula).

### `su2_character_weyl_bound`  [theorem]

**Statement.**

\texttt{su2\_character\_weyl\_bound}

$$(j : \mathbb{N}) (\theta : \mathbb{R}) : |\sin ((2 \cdot (j : \mathbb{R}) + 1) \cdot \theta )| \le (2 \cdot (j : \mathbb{R}) + 1) \cdot |\sin \theta |$$

**The Weyl bound**: the SU(2) character is bounded by its dimension `2j+1` — `|sin((2j+1)θ)| ≤ (2j+1)·|sin θ|`. This is the "small oscillation" of the character, the input that makes the heat-kernel character expansion well-behaved.

### `wilson_weight_bound`  [theorem]

**Statement.**

\texttt{wilson\_weight\_bound}

$$(\beta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-\beta ) \le \exp (\beta \cdot \cos \theta ) \land \exp (\beta \cdot \cos \theta ) \le \exp \beta$$

**The single-plaquette Wilson weight is pinned in `[e^(−β), e^β]`** — the torus weight `e^(β·cos θ)` (the `Re Tr U = cos θ` diagonal) is bounded by its oscillation `cos θ ∈ [−1,1]`: `e^(−β) ≤ e^(β cos θ) ≤ e^β` for `β ≥ 0`. This is the measure-density bound that feeds the contraction's oscillation (`1 − e^(−2β)`) and the block-spin's coupling-dependence.

### `singlePlaquettePartition`  [noncomputable def]

**Statement.**

\texttt{singlePlaquettePartition}

$$(\beta : \mathbb{R}) : \mathbb{R}$$

**The single-plaquette partition function** — the SU(2) 1-plaquette measure's normalisation `Z(β) = ∫₀^π e^(β·cos θ)·sin²θ dθ` (the Weyl measure `sin²θ dθ` on the torus `θ ∈ [0,π]`, the `Re Tr U = cos θ` diagonal). This is the first concrete object of the Yang–Mills measure `μ_β`.

### `singlePlaquettePartition_pos`  [theorem]

**Statement.**

\texttt{singlePlaquettePartition\_pos}

$$(\beta : \mathbb{R}) : 0 < singlePlaquettePartition \beta$$

**The partition function is positive** — the integrand `e^(β cos θ)·sin²θ > 0` on the torus (positive at `θ = π/2`), so the measure's normalisation is non-degenerate: the SU(2) 1-plaquette measure is a genuine probability measure for every coupling `β`.

### `singlePlaquettePartition_le`  [theorem]

**Statement.**

\texttt{singlePlaquettePartition\_le}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : singlePlaquettePartition \beta \le \exp \beta \cdot (\pi / 2)$$

**The partition function is bounded by the free (uniform) weight** — `Z(β) ≤ e^β · π/2`, since `cos θ ≤ 1` gives `e^(β cos θ) ≤ e^β` and `∫₀^π sin²θ dθ = π/2`. This is the measure's normalisation bound that feeds the contraction: the renormalised weight is dominated by the free case, so the coupling's effect is a bounded factor `e^β`.

### `heat_kernel_gaussian_not_uniform`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gaussian\_not\_uniform}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (C : \mathbb{R}) : \neg (\forall \theta : \mathbb{R}, \exp (\beta \cdot \cos \theta ) \le C \cdot \exp (-\beta \cdot \theta ^2 / 2))$$

**FALSIFIER for mg-gd-001 (heat-kernel Gaussianization is not uniform)** — the SU(2) weight `e^(β·cos θ)` is NOT dominated by a Gaussian `C·e^(−βθ²/2)` uniformly in `θ`: the weight is bounded below by `e^(−β) > 0` (since `cos θ ≥ −1`), while the Gaussian tends to 0 as `θ → ∞`, so no constant `C` makes the domination hold for every `θ`. The heat-kernel Gaussian approximation is weak-coupling / small-θ only, not a uniform bound — the candidate is falsified as a *uniform* mechanism.

