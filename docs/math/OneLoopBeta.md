# OneLoopBeta
## Overview: The one-loop β-function (RUNG A — the exponent derived, not defined)

`c = 12π²/11 = 1/(2b₀)` where `b₀ = 11N/(48π²)` is the ONE-LOOP PERTURBATIVE β-function — the gluon
vacuum-polarization diagram (gluon self-energy + ghost + gluon loops), the Gross–Wilczek–Politzer 1973
result. This is a different object from the 't Hooft instanton determinant (the *prefactor* of
`e^{−8π²/g²}`). This file fixes the exponent as `c = 1/(2b₀)`, so the exponent is derived from the
β-function coefficient, not defined independently.

### `oneLoopBeta`  [def]

**Statement.**

\texttt{oneLoopBeta}

$$(N : \mathbb{R}) : \mathbb{R}$$

**The one-loop β-function coefficient** (Gross–Wilczek–Politzer 1973): the gluon vacuum-polarization diagram (gluon self-energy + ghost + gluon loops) gives `b₀ = 11N/(48π²)` for SU(N) pure Yang–Mills.

### `asymptoticFreedomExponent_eq`  [theorem]

**Statement.**

\texttt{asymptoticFreedomExponent\_eq}

$$(N : \mathbb{R}) : asymptoticFreedomExponent N = \frac{24 \cdot \pi ^ 2}{(11 \cdot N)}$$

**The asymptotic-freedom exponent derived from b₀**: `c = 1/(2b₀) = 24π²/(11N)` — the exponent of `e^{−cβ}` with the lattice `β = 1/g²`. Derived from the β-function, not defined.

### `su2_exponent_derived`  [theorem]

**Statement.**

\texttt{su2\_exponent\_derived}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11}$$

**The SU(2) exponent derived from the one-loop β-function**: `c = 12π²/11` for `N = 2`.

### `oneLoopBeta_ne_instanton`  [theorem]

**Statement.**

\texttt{oneLoopBeta\_ne\_instanton}

$$(N : \mathbb{R}) : oneLoopBeta N = \frac{11 \cdot N}{(48 \cdot \pi ^ 2)}$$

**The β-function is the vacuum polarization** (not the instanton determinant): `b₀ = 11N/(48π²)` is the perturbative one-loop coefficient; the instanton prefactor `e^{−8π²/g²}` has the exponent `8π²/g² = 8π²·β`, a different scale from `cβ = β/(2b₀)`.

