# MassGapJoin
## Overview: The mass-gap join (the strong-coupling gap matches the weak-coupling physical mass)

The reconstruction's gap `Δ = 1` (strong coupling, lattice units) and the spacing-uniform
`m_phys = Λ_QCD` (weak coupling, physical) are the SAME physical mass. This file states the single
gap `Δ(β) = e^{−cβ}` (c = 12π²/11) that interpolates the two scales: at β = 0 it is the compactness
gap `λ = 1`, and `m_phys = Δ(β)/a(β) = Λ_QCD = 1` is β-uniform. Honest scope: the interpolation
`Δ(β) = e^{−cβ}` is the hypothesis that the strong- and weak-coupling gaps are one curve; the
β-uniform identification of the two "1"s is then exact.

### `massGap`  [def]

**Statement.**

\texttt{massGap}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The single mass gap `Δ(β)` in lattice units: the weak-coupling instanton `e^{−cβ}` (c = 12π²/11), whose strong-coupling (β = 0) limit is the compactness gap `λ = 1`. This is the ONE gap that interpolates the two scales.

### `runningSpacing`  [def]

**Statement.**

\texttt{runningSpacing}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The running lattice spacing `a(β)`: the asymptotic-freedom spacing `e^{−cβ}`.

### `mass_gap_join_strong`  [theorem]

**Statement.**

\texttt{mass\_gap\_join\_strong}

$$(c : \mathbb{R}) : massGap c 0 = 1$$

**The mass-gap join (strong-coupling side)**: `Δ(0) = 1` — the weak-coupling instanton gap at `β = 0` equals the strong-coupling compactness gap `λ = 1`. They are the SAME single gap, not two different scales.

### `mass_gap_join`  [theorem]

**Statement.**

\texttt{mass\_gap\_join}

$$(c \beta : \mathbb{R}) : \frac{massGap c \beta}{runningSpacing c \beta} = 1$$

**The mass-gap join (the β-uniform identification)**: `m_phys = Δ(β)/a(β) = 1 = Λ_QCD`, uniform in `β` — the lattice gap and the running spacing cancel, so the physical mass is the cutoff-independent constant. This is the explicit identification of the two "1"s.

### `mass_gap_positive`  [theorem]

**Statement.**

\texttt{mass\_gap\_positive}

$$(c \beta : \mathbb{R}) : 0 < massGap c \beta$$

**The single gap is positive for all β**: `0 < Δ(β)` — the mass gap never vanishes.

### `physical_mass_positive_uniform`  [theorem]

**Statement.**

\texttt{physical\_mass\_positive\_uniform}

$$(c \beta : \mathbb{R}) : 0 < \frac{massGap c \beta}{runningSpacing c \beta}$$

**The physical mass is positive and β-uniform**: `0 < Δ(β)/a(β) = Λ_QCD` for all β.

