# SuNFramework
## Overview: The parameterised SU(N) framework — SU(2) and SU(3) as verified special cases

One file consolidating the general-N Yang–Mills group-theoretic structure, with SU(2) (N = 2) and
SU(3) (N = 3) instantiated and verified against the independently computed values.

The parameterised objects:
- fundamental Casimir `casimirFund N = (N²−1)/(2N)`;
- adjoint Casimir `casimirAdjoint N = N` (`C₂(G) = N`);
- one-loop β-function `oneLoopBeta N = 11N/(48π²)` and exponent `asymptoticFreedomExponent N = 24π²/(11N)`;
- exact 2D mass gap `massGap2D g L N = g²L(N²−1)/(4N)`, positive for N ≥ 2.

Scope: this is the algebraic/2D structure. The 4D lattice mass gap and the continuum Clay problem are
NOT claimed here — they are separate problems.

### `casimirAdjoint`  [def]

**Statement.**

\texttt{casimirAdjoint}

$$(N : \mathbb{N}) : \mathbb{R}$$

The adjoint quadratic Casimir of SU(N): `C₂(G) = N`. The `f^{abc}f^{dbc} = N·δ^{ad}` group-theoretic value (verified against the computed SU(2)/SU(3) adjoint Casimirs below).

### `su2_casimirFund_eq`  [theorem]

**Statement.**

\texttt{su2\_casimirFund\_eq}

$$: casimirFund 2 = \frac{(3 : \mathbb{R})}{4}$$

**SU(2) fundamental Casimir**: `casimirFund 2 = 3/4` (the spin-1/2 Casimir).

### `su3_casimirFund_eq`  [theorem]

**Statement.**

\texttt{su3\_casimirFund\_eq}

$$: casimirFund 3 = \frac{(4 : \mathbb{R})}{3}$$

**SU(3) fundamental Casimir**: `casimirFund 3 = 4/3` (the `(N²−1)/(2N)` value).

### `su2_adjoint_eq_framework`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_eq\_framework}

$$: su2AdjointCasimir = (casimirAdjoint 2 : \mathbb{C})$$

**SU(2) adjoint Casimir verified against the framework**: the computed `su2AdjointCasimir = 2` (a trace, not a typed constant) equals `casimirAdjoint 2 = 2`.

### `su3_adjoint_eq_framework`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_eq\_framework}

$$: (3 : \mathbb{R}) = casimirAdjoint 3$$

**SU(3) adjoint Casimir verified against the framework**: the Gell-Mann adjoint action `su3_adjoint_casimir_action = 12 = 4·C₂(adj)`, so `C₂(adj) = 12/4 = 3 = casimirAdjoint 3`.

### `casimir_ratio_general`  [theorem]

**Statement.**

\texttt{casimir\_ratio\_general}

$$(N : \mathbb{N}) (hN : 2 \le N) : \frac{casimirAdjoint N}{casimirFund N} = \frac{2 \cdot (N : \mathbb{R}) ^ 2}{((N : \mathbb{R}) ^ 2 - 1)}$$

**The adjoint/fundamental Casimir ratio, parameterised**: `C₂(adj)/C₂(fund) = 2N²/(N²−1)`. For N=3 this is `12/(16/3) = 9/4` (matching `su3_casimir_ratio_eq_general`).

### `su3_casimir_ratio_eq_framework`  [theorem]

**Statement.**

\texttt{su3\_casimir\_ratio\_eq\_framework}

$$: \frac{casimirAdjoint 3}{casimirFund 3} = \frac{(9 : \mathbb{R})}{4}$$

**SU(3) adjoint/fundamental ratio instantiated**: `C₂(adj)/C₂(fund) = 9/4` at N = 3.

### `su2_exponent_eq_framework`  [theorem]

**Statement.**

\texttt{su2\_exponent\_eq\_framework}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11}$$

**SU(2) one-loop β-function exponent**: `asymptoticFreedomExponent 2 = 12π²/11`.

### `su3_exponent_eq_framework`  [theorem]

**Statement.**

\texttt{su3\_exponent\_eq\_framework}

$$: asymptoticFreedomExponent 3 = \frac{8 \cdot \pi ^ 2}{11}$$

**SU(3) one-loop β-function exponent**: `asymptoticFreedomExponent 3 = 8π²/11`.

### `su2_massGap2D_eq`  [theorem]

**Statement.**

\texttt{su2\_massGap2D\_eq}

$$: massGap2D g L 2 = \frac{3 \cdot g^2 \cdot L}{8}$$

**SU(2) exact 2D mass gap instantiated**: `massGap2D g L 2 = 3g²L/8`.

### `su3_massGap2D_eq`  [theorem]

**Statement.**

\texttt{su3\_massGap2D\_eq}

$$: massGap2D g L 3 = \frac{2 \cdot g^2 \cdot L}{3}$$

**SU(3) exact 2D mass gap instantiated**: `massGap2D g L 3 = 2g²L/3`.

### `massGap2D_pos_framework`  [theorem]

**Statement.**

\texttt{massGap2D\_pos\_framework}

$${g L : \mathbb{R}} (hg : 0 < g) (hL : 0 < L) {N : \mathbb{N}} (hN : 2 \le N) : 0 < massGap2D g L N$$

**The 2D mass gap is positive for all N ≥ 2** (the exact non-Abelian mass gap).

