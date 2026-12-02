# WilsonOscillation
## Overview: The small oscillation of the Wilson heat-kernel weight

The physics input to the Dobrushin/EKR influence bound (the "small oscillation" certificate). For a
compact gauge group the plaquette trace `Re Tr(U_p)` lies in `[-n, n]`, so the Wilson weight
`exp(β·Re Tr)` has log-oscillation bounded by `2nβ`. This is the exact quantity the tensor-RG
certificate (`weightOscillation` / `influenceBoundTensor` in lgt) needs: at small β (strong coupling)
the oscillation is small, which is why the Dobrushin method works there and fails as β grows.

### `wilsonWeight`  [def]

**Statement.**

\texttt{wilsonWeight}

$$(\beta x : \mathbb{R}) : \mathbb{R}$$

The Wilson heat-kernel weight `exp(β·x)` for a real trace `x` (the `Re Tr(U_p)` of a plaquette).

### `wilsonWeight_log_oscillation`  [theorem]

**Statement.**

\texttt{wilsonWeight\_log\_oscillation}

$${\beta n x y : \mathbb{R}} (h\beta : 0 \le \beta ) (hx : |x| \le n) (hy : |y| \le n) : |\log (wilsonWeight \beta x / wilsonWeight \beta y)| \le 2 \cdot n \cdot \beta$$

**The small oscillation of the Wilson weight**: for traces in `[-n, n]`, the log-ratio of the weight at two points is bounded by `2nβ` — the "small oscillation" certificate that feeds the Dobrushin/EKR influence bound. At small β (strong coupling) this oscillation is small.

