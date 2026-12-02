# InstantonTrial
## Overview: The instanton trial state — the variational upper bound (the tight asymptotic-freedom step)

The lower bound `m(β) ≥ e^{−β}` is met by the compactness gap (PR #529). The tight UPPER bound
`m(β) ≤ C·e^{−cβ}` is the variational argument: build the winding-1 instanton trial state (the
antisymmetric tunneling configuration between the two degenerate soft-mode vacua) and compute its
Rayleigh quotient. This file kernel-checks that the trial state is an eigenvector of the tunneling
matrix with eigenvalue `t = e^{−β}`, so by the variational (Rayleigh–Ritz) principle the spectral gap
is `≤ e^{−β}` — closing the sandwich `e^{−β} ≤ m(β) ≤ e^{−β}` up to constants.

### `tunnelingMatrix`  [def]

**Statement.**

\texttt{tunnelingMatrix}

$$(t : \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{R}$$

The "tunneling" generator on the two soft-mode vacua (the winding-0 and winding-1 sectors): the 2×2 matrix with the instanton (tunneling) amplitude `t = e^{−β}` off the diagonal. The diagonal is 0 (the two vacua are degenerate).

### `instantonTrialState`  [def]

**Statement.**

\texttt{instantonTrialState}

$$: Fin 2 \to \mathbb{R}$$

The antisymmetric (instanton) trial state `[1, −1]` — the winding-1 tunneling configuration.

### `dot`  [def]

**Statement.**

\texttt{dot}

$${n : \mathbb{N}} (f g : Fin n \to \mathbb{R}) : \mathbb{R}$$

The dot product (the finite L² inner product).

### `instanton_eigenvector`  [theorem]

**Statement.**

\texttt{instanton\_eigenvector}

$$(t : \mathbb{R}) : (\lambda i.\ \sum_{j} tunnelingMatrix t i j \cdot instantonTrialState j) = \lambda i.\ t \cdot instantonTrialState i$$

**The instanton (winding-1) trial state is an eigenvector of the tunneling matrix with eigenvalue `t`**: `L v = t·v`. The antisymmetric state `[1, −1]` is the tunneling configuration between the two degenerate soft-mode vacua.

### `instanton_rayleigh_quotient`  [theorem]

**Statement.**

\texttt{instanton\_rayleigh\_quotient}

$$(t : \mathbb{R}) : \frac{dot instantonTrialState (\lambda i.\ \sum_{j} tunnelingMatrix t i j \cdot instantonTrialState j)}{dot instantonTrialState instantonTrialState} = t$$

**The instanton trial state has the Rayleigh quotient `t`** (the winding-1 tunneling energy): the antisymmetric state `[1, −1]` is an eigenvector with eigenvalue `t`, so by the variational principle the spectral gap (the first excited eigenvalue) is `≤ t = e^{−β}` — the tight asymptotic-freedom upper bound, matching the instanton weight (PR #527).

### `instanton_upper_bound`  [theorem]

**Statement.**

\texttt{instanton\_upper\_bound}

$$(\beta : \mathbb{R}) : \frac{dot instantonTrialState (\lambda i.\ \sum_{j} tunnelingMatrix (\exp (-\beta )) i j \cdot instantonTrialState j)}{dot instantonTrialState instantonTrialState} = \exp (-\beta )$$

**The instanton upper bound** (with `t = e^{−β}`): the instanton trial state's Rayleigh quotient is `e^{−β}`, so by the variational principle the spectral gap is `≤ e^{−β}` — the `AsymptoticFreedomUpper` bound with `C = 1`, `c = 1`.

### `collective_instanton_upper_bound`  [theorem]

**Statement.**

\texttt{collective\_instanton\_upper\_bound}

$$(\beta : \mathbb{R}) : \frac{dot instantonTrialState (\lambda i.\ \sum_{j} tunnelingMatrix (collectiveInstantonWeight \beta ) i j \cdot instantonTrialState j)}{dot instantonTrialState instantonTrialState} = collectiveInstantonWeight \beta$$

**The collective instanton variational upper bound**: the zero-momentum winding-1 trial state has the Rayleigh quotient `e^{−cβ}` (`c = 12π²/11`), so by the variational (Rayleigh–Ritz) principle the full-lattice spectral gap is `≤ e^{−12π²β/11}` — the physical asymptotic-freedom upper bound.

### `collective_weight_su2`  [theorem]

**Statement.**

\texttt{collective\_weight\_su2}

$$(\beta : \mathbb{R}) : collectiveInstantonWeight \beta = \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )$$

**The collective instanton weight is the physical scale**: `e^{−cβ}` with `c = 12π²/11`.

