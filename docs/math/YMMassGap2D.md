# YMMassGap2D
## Overview: The exact 2D SU(N) Yang–Mills mass gap (Migdal–Witten–Gross–Taylor)

2D Yang–Mills is exactly solvable: the heat-kernel / Migdal result gives the exact string tension
and mass gap in terms of the fundamental quadratic Casimir. This file records the **exact formulas**
(the algebraic core). The full heat-kernel *derivation* (via the Peter–Weyl decomposition of the
partition function) is the next, larger step.

Key facts (M1 of `docs/ym-mass-gap-plan.md`):
- fundamental Casimir `C₂ = (N²−1)/(2N)`;
- string tension `σ = g²(N²−1)/(4N)`;
- mass gap on a circle of circumference `L`: `m = g²L(N²−1)/(4N)`;
- the gap is strictly positive for N ≥ 2 — the exact non-Abelian mass gap, absent in the Abelian
  U(1) case.

### `casimirFund`  [def]

**Statement.**

\texttt{casimirFund}

$$(N : \mathbb{N}) : \mathbb{R}$$

The fundamental-representation quadratic Casimir of SU(N): `(N² − 1)/(2N)`.

### `stringTension`  [def]

**Statement.**

\texttt{stringTension}

$$(g : \mathbb{R}) (N : \mathbb{N}) : \mathbb{R}$$

The string tension of 2D SU(N) Yang–Mills (the exact Migdal/Witten result): `σ = g²·(N²−1)/(4N)`.

### `massGap2D`  [def]

**Statement.**

\texttt{massGap2D}

$$(g L : \mathbb{R}) (N : \mathbb{N}) : \mathbb{R}$$

The mass gap of 2D SU(N) Yang–Mills on a spatial circle of circumference `L`: `m = g²L·(N²−1)/(4N)` — the exact heat-kernel spectrum.

### `stringTension_su2`  [theorem]

**Statement.**

\texttt{stringTension\_su2}

$$(g : \mathbb{R}) : stringTension g 2 = \frac{3 \cdot g^2}{8}$$

**The exact 2D SU(2) string tension** is `3g²/8` (fundamental Casimir 3/4, halved).

### `massGap2D_pos`  [theorem]

**Statement.**

\texttt{massGap2D\_pos}

$${g L : \mathbb{R}} (hg : 0 < g) (hL : 0 < L) {N : \mathbb{N}} (hN : 2 \le N) : 0 < massGap2D g L N$$

**The 2D mass gap is positive** for nonzero coupling and N ≥ 2 — the exact non-Abelian mass gap is strictly positive, unlike the Abelian U(1) case (which has no such gap).

### `su2_casimir`  [def]

**Statement.**

\texttt{su2\_casimir}

$$(j : \mathbb{Q}) : \mathbb{Q}$$

The quadratic Casimir of the spin-j representation of SU(2): `j(j+1)`.

### `su2_energy`  [def]

**Statement.**

\texttt{su2\_energy}

$$(g L j : \mathbb{R}) : \mathbb{R}$$

The 2D SU(2) Yang–Mills Hamiltonian eigenvalues on the spin-j sector: `E_j = (g²L/2)·j(j+1)` — the heat-kernel spectrum (the Laplacian acts as the Casimir).

### `su2_mass_gap`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap}

$$(g L : \mathbb{R}) : su2_energy g L (1 / 2) - su2_energy g L 0 = \frac{3 \cdot g^2 \cdot L}{8}$$

**The exact 2D SU(2) mass gap** = `E_{1/2} − E_0` = `3g²L/8` — the fundamental Casimir 3/4, halved. This is the SU(2) case of `massGap2D g L 2`.

### `su2_energy_pos`  [theorem]

**Statement.**

\texttt{su2\_energy\_pos}

$${g L j : \mathbb{R}} (hg : 0 < g) (hL : 0 < L) (hj : 0 < j) : 0 < su2_energy g L j$$

The spin-j energy is positive for positive g, L and j > 0 (the Casimir j(j+1) > 0).

### `su2_mass_gap_eq_general`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap\_eq\_general}

$$(g L : \mathbb{R}) : \frac{3 \cdot g^2 \cdot L}{8} = massGap2D g L 2$$

The SU(2) spin-spectrum mass gap equals the general `massGap2D` formula at N = 2: both are `3g²L/8`.

### `wilsonLoop_area_law`  [theorem]

**Statement.**

\texttt{wilsonLoop\_area\_law}

$$(g A : \mathbb{R}) (N : \mathbb{N}) (hN : 1 \le N) : -\log (wilsonLoopFund g A N / (N : \mathbb{R})) = (g^2 \cdot A / 2) \cdot casimirFund N$$

**The area law / string tension**: the coefficient of area `A` in `−log(⟨W_F⟩/dim F)` is `g²C₂(F)/2` — the string tension is the fundamental Casimir (halved), the exact 2D result.

### `stringTension_eq_casimir`  [theorem]

**Statement.**

\texttt{stringTension\_eq\_casimir}

$$(g : \mathbb{R}) (N : \mathbb{N}) : \frac{g^2 \cdot casimirFund N}{2} = stringTension g N$$

The string tension from the Wilson-loop area law equals the general `stringTension` formula: `g²C₂(F)/2 = g²(N²−1)/(4N)`.

### `su2_dim_n`  [def]

**Statement.**

\texttt{su2\_dim\_n}

$$(n : \mathbb{N}) : \mathbb{N}$$

The spin-(n/2) dimension of SU(2): `n+1`.

### `su2_casimir_n_minimal`  [theorem]

**Statement.**

\texttt{su2\_casimir\_n\_minimal}

$${n : \mathbb{N}} (hn : 1 \le n) : \frac{(3 : \mathbb{Q})}{4} \le su2_casimir_n n$$

**The mass gap is the smallest positive Casimir**: for n ≥ 1 the Casimir `n(n+2)/4 ≥ 3/4`, attained at the fundamental (n=1). So the exact 2D SU(2) mass gap is the fundamental Casimir 3/4 (in units of g²A/2).

### `su2_casimir_n_one`  [theorem]

**Statement.**

\texttt{su2\_casimir\_n\_one}

$$: su2_casimir_n 1 = \frac{(3 : \mathbb{Q})}{4}$$

The fundamental (n=1) Casimir is exactly 3/4 — the value the mass gap attains.

### `su2_boltzmann_zero`  [theorem]

**Statement.**

\texttt{su2\_boltzmann\_zero}

$$(g A : \mathbb{R}) : su2_boltzmann g A 0 = 1$$

The vacuum (n = 0) has weight 1 — it is the ground state.

### `su2_boltzmann_fundamental_max`  [theorem]

**Statement.**

\texttt{su2\_boltzmann\_fundamental\_max}

$${g A : \mathbb{R}} (hA : 0 \le A) {n : \mathbb{N}} (hn : 1 \le n) : su2_boltzmann g A n \le su2_boltzmann g A 1$$

**The fundamental (n = 1) dominates the excited sectors**: for n ≥ 1, the Boltzmann weight is at most `exp(−3g²A/8)`. So the mass gap is exactly the fundamental's exponential — the smallest positive Casimir 3/4, halved. This is the Peter–Weyl / heat-kernel statement of the exact 2D mass gap.

### `su2_partition`  [def]

**Statement.**

\texttt{su2\_partition}

$$(t : \mathbb{R}) (n : \mathbb{N}) : \mathbb{R}$$

The truncated genus-0 SU(2) partition function (the Peter–Weyl sum over the spin-k/2 sectors): `Z = Σ_{k=0}^{n} (k+1)² · exp(−t·k(k+2)/4)`, with `t = g²A/2`. The dimension is (k+1)² and the heat-kernel weight is exp(−t·k(k+2)/4) (the Casimir k(k+2)/4).

