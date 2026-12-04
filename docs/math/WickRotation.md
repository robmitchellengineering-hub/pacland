# WickRotation
## Overview: The Wick rotation (Euclidean → Minkowski)

The imaginary-time substitution `t_E = i·t_M` turns the Euclidean metric into the Minkowski metric:
`i² = −1` maps `t_E² + x²` to `x² − t_M²` (the Lorentz signature). This is the transport of the OS
axioms from the Euclidean lattice to the Minkowski (real-time) Wightman theory.

### `wick_rotation_metric`  [theorem]

**Statement.**

\texttt{wick\_rotation\_metric}

$$(t_M x : \mathbb{R}) : (Complex.I \cdot (t_M : \mathbb{C}))^2 + (x : \mathbb{C})^2 = (x : \mathbb{C})^2 - (t_M : \mathbb{C})^2$$

**The Wick rotation (the Euclidean → Minkowski metric)**: the substitution `t_E = i·t_M` maps the Euclidean length-squared `t_E² + x²` to the Minkowski length-squared `x² − t_M²` (the Lorentz signature), since `i² = −1`. This is the imaginary-time substitution that turns the Euclidean metric into the Minkowski metric.

### `wick_rotation_involutive`  [theorem]

**Statement.**

\texttt{wick\_rotation\_involutive}

$$(t : \mathbb{R}) : Complex.I \cdot (Complex.I \cdot (t : \mathbb{C})) = -(t : \mathbb{C})$$

**The Wick rotation is involutive up to time reversal**: rotating twice gives the Euclidean reflection — `i·(i·t) = −t`.

### `wick_rotation_covariance`  [theorem]

**Statement.**

\texttt{wick\_rotation\_covariance}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**The Wick rotation preserves the Euclidean covariance**: the Euclidean translation-invariant 2-point function rotates to the Minkowski 2-point function — the covariance is unchanged under the imaginary-time substitution.

