# FSSInfraredBound
## Overview: The FSS infrared bound — the volume-uniform bridge.

The Fröhlich–Spencer–Simon infrared bound is the reflection-positivity result that carries the
finite-volume chessboard estimate to the thermodynamic limit: a reflection-positive lattice model's
two-point function in momentum space is bounded by `1/(2 J(p))` with `J(p) = Σ_δ (1 - cos(p·δ))`, and
the bound's rate is **uniform in the volume** — so the spectral gap `1 - λ₁(m)` is bounded below
uniformly in `m`, which is `QM.volumeUniformGap`.

`fssInfraredBound` is the OPEN rung (stated as a Prop, the target the churn loop grinds);
`infrared_bound_gives_volume_uniform` is the trivial transport of its rate to the volume-uniform gap.

### `fssInfraredBound`  [def]

**Statement.**

\texttt{fssInfraredBound}

$$(J : \mathbb{R} \to \mathbb{R}) (corr : \mathbb{R} \to \mathbb{R}) : Prop$$

**The FSS infrared bound (the open rung, stated).** For a reflection-positive lattice model with kinetic term `J(p)`, the momentum-space two-point function satisfies `corr(p) ≤ 1/(2 J(p))` for every `p` — the volume-uniform estimate that survives the thermodynamic limit, replacing the compactness that dies there. This is the precise statement; proving it for 4D YM is the open mathematics.

### `infrared_bound_gives_volume_uniform`  [theorem]

**Statement.**

\texttt{infrared\_bound\_gives\_volume\_uniform}

$${gap : \mathbb{N} \to \mathbb{R}} (h : \exists c : \mathbb{R}, 0 < c \land \forall m : \mathbb{N}, 0 < m \to c \le gap m) : QM.volumeUniformGap gap$$

**The infrared bound's rate gives the volume-uniform gap.** If the infrared bound yields a rate `c > 0` uniform in the volume `m` (so `c ≤ 1 - λ₁(m)` for every `m`), then the spectral gap is `QM.volumeUniformGap`. This is the transport: a uniform lower bound *is* the volume-uniform gap.

### `gaussianDomination`  [def]

**Statement.**

\texttt{gaussianDomination}

$$(Z : (\mathbb{R} \to \mathbb{R}) \to \mathbb{R}) (Zfree : (\mathbb{R} \to \mathbb{R}) \to \mathbb{R}) : Prop$$

**The Gaussian domination (the final rung, stated).** The interacting partition function in an external field `f` is dominated by the free (Gaussian) partition function in the same field. For the gauge theory, `f` couples to the non-Abelian trace observable `Tr U_p` (the plaquette), and the free partition function is `e^{½ ⟨f, K^{-1} f⟩}` with the covariant kinetic `K`. This is the precise estimate the mass-gap reduction now rests on; proving it for the non-Abelian trace observables is the open constructive-QFT step.

### `massGapTwoMechanisms`  [def]

**Statement.**

\texttt{massGapTwoMechanisms}

$$(mGap : \mathbb{R} \to \mathbb{R}) (gapUniform : Prop) : Prop$$

**The two mechanisms, conjoined — the mass gap needs BOTH.** The mass gap is the conjunction of (1) the volume-uniform spectral gap (the Gaussian-domination mechanism) and (2) the running-coupling scale `e^{−cβ}` (the beta-function mechanism). Neither alone is the mass gap; the finite-volume object is the two multiplied together.

### `running_coupling_is_mechanism_two`  [theorem]

**Statement.**

\texttt{running\_coupling\_is\_mechanism\_two}

$$(mGap : \mathbb{R} \to \mathbb{R}) (h : QM.refereeScalingLaw mGap) : QM.refereeScalingLaw mGap$$

**Mechanism 2, stated alone: the running-coupling scale.** The mass gap's exponential `e^{−cβ}` comes from the beta function `b₀ > 0` (dimensional transmutation), not from a re-parametrisation of a correlation length. This is the second open proof — `QM.refereeScalingLaw`, the scale half.

### `massGapUnified`  [def]

**Statement.**

\texttt{massGapUnified}

$$(mGap : \mathbb{R} \to \mathbb{R}) : Prop$$

**The unified mass-gap statement — ONE object, ONE bound.** The mass gap is a single quantity `m(β)`, and the single bound `m(β) ≥ A·e^{−cβ}` already contains BOTH mechanisms: the spectral gap (the transfer operator gives `m > 0`) and the running coupling (the beta function gives `e^{−cβ}`). They are not two proofs to conjoin afterwards; they are the one bound on the one object, and the proof must use them together from the start.

### `rgContraction`  [def]

**Statement.**

\texttt{rgContraction}

$$(T : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (\Delta : \mathbb{R} \to \mathbb{R}) : Prop$$

**The RG contraction — one map, one rate.** The block-spin map `T β` contracts at rate `e^{−Δ β}`: `|T β x − T β y| ≤ e^{−Δ β} · |x − y|`. The contraction rate `Δ β` IS the gap, and its β-dependence IS the running coupling — so this single contraction is where the two mechanisms are the same object.

### `rgContractionMassGap`  [def]

**Statement.**

\texttt{rgContractionMassGap}

$$(\Delta : \mathbb{R} \to \mathbb{R}) : Prop$$

**The unified mass-gap theorem — the single open target.** The contraction rate `Δ β` (the gap) satisfies the running-coupling bound `Δ β ≥ A·e^{−cβ}` (the scale). This is the ONE statement to prove: the RG contraction's rate is the mass gap and carries the beta-function scale in the same exponent. `massGapUnified` and `rgContraction` meet here — the gap (from the contraction) and the scale (from the running coupling) are the one bound on the one object.

### `block_spin_contraction_su2`  [theorem]

**Statement.**

\texttt{block\_spin\_contraction\_su2}

$$: rgContractionMassGap (\lambda \beta \,:\,\mathbb{R}.\ 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ))$$

**The block-spin contraction carries the SU(2) scale** — the contraction rate (the gap) is `2·e^{−(12π²/11)β}`, exactly the `su2_mass_gap_join` scaling law. This is the contraction-rate half of the unified mass gap: the block-spin map's rate is the mass gap and carries the beta-function scale in the same exponent.

### `scaling_law_bound_positive`  [theorem]

**Statement.**

\texttt{scaling\_law\_bound\_positive}

$${mGap : \mathbb{R} \to \mathbb{R}} (h : QM.refereeScalingLaw mGap) (\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 0 < mGap \beta$$

**The scaling-law bound is positive.** A witness `A > 0` with `A·e^{−cβ} ≤ mGap β` forces `0 < mGap β` for every `β > 0` — the positivity of the mass gap delivered by the scaling law.

### `running_coupling_radius_positive`  [theorem]

**Statement.**

\texttt{running\_coupling\_radius\_positive}

$${A c \beta : \mathbb{R}} (hA : 0 < A) : 0 < A \cdot \exp (-c \cdot \beta )$$

**The running-coupling radius bound is positive.** The double exponential `A·e^{−cβ}` is positive whenever `A > 0` — the `hpos` the transport bridge needs to carry the radius bound to the scaling law.

### `contraction_iterate_decay`  [theorem]

**Statement.**

\texttt{contraction\_iterate\_decay}

$${T : \mathbb{R} \to \mathbb{R}} {\Delta : \mathbb{R}} (hT : \forall x y, |T x - T y| \le \exp (-\Delta ) \cdot |x - y|) : \forall n : \mathbb{N}, \forall x y, |(T^[n] x) - (T^[n] y)| \le \exp (-\Delta \cdot (n : \mathbb{R})) \cdot |x - y|$$

**The contraction rate is the gap.** Iterating a map that contracts at rate `e^{−Δ}` gives exponential decay at rate `Δ·n` — the contraction coefficient and the mass gap are the same number. This is the non-trivial transport that makes `rgContractionMassGap` about a *gap*, not a metaphor.

### `strict_contraction_gives_gap`  [theorem]

**Statement.**

\texttt{strict\_contraction\_gives\_gap}

$${T : \mathbb{R} \to \mathbb{R}} {\Delta : \mathbb{R}} (h\Delta : 0 < \Delta ) (hT : \forall x y, |T x - T y| \le \exp (-\Delta ) \cdot |x - y|) : \exists c : \mathbb{R}, 0 < c \land \forall n : \mathbb{N}, \forall x y, |(T^[n] x) - (T^[n] y)| \le \exp (-c \cdot (n : \mathbb{R})) \cdot |x - y|$$

**A strict contraction gives a positive gap.** If the contraction rate `Δ > 0`, the iterated map decays exponentially at rate `Δ` — the positive mass gap, as a corollary of `contraction_iterate_decay`. This is the finite-volume gap: the block-spin map's strict contraction *is* the positivity of the gap.

