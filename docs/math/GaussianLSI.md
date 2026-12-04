# GaussianLSI
## Overview: The 1D Ornstein-Uhlenbeck carré du champ (the Gaussian curvature input)

For the OU generator `L f = f'' − x·f'` (the generator of the standard Gaussian), the carré du champ
is `Γ(f) = (f')²`. This file proves that computation against mathlib's `deriv` rules — the first
derivative computation in the Gaussian-LSI chain.

### `ouGenerator`  [def]

**Statement.**

\texttt{ouGenerator}

$$(f : \mathbb{R} \to \mathbb{R}) (x : \mathbb{R}) : \mathbb{R}$$

The Ornstein–Uhlenbeck generator of the standard Gaussian: `L f = f'' − x·f'`.

### `deriv_sq`  [lemma]

**Statement.**

\texttt{deriv\_sq}

$$(f : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (x : \mathbb{R}) : deriv (\lambda y.\ f y \cdot f y) x = 2 \cdot f x \cdot deriv f x$$

`(f·f)' = 2 f f'` (the product rule).

### `deriv_mul_deriv`  [lemma]

**Statement.**

\texttt{deriv\_mul\_deriv}

$$(f : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (hf' : Differentiable \mathbb{R} (deriv f)) (x : \mathbb{R}) : deriv (\lambda y.\ f y \cdot deriv f y) x = (deriv f x) ^ 2 + f x \cdot deriv (deriv f) x$$

`(f f')' = (f')² + f f''` (the product rule).

### `ou_carre_du_champ`  [theorem]

**Statement.**

\texttt{ou\_carre\_du\_champ}

$$(f : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (hf' : Differentiable \mathbb{R} (deriv f)) (x : \mathbb{R}) : carreDuChamp ouGenerator f f x = (deriv f x) ^ 2$$

**The carré du champ of the OU generator is `Γ(f) = (f')²`.** Proof: `Γ(f) = (L(f²) − 2f·Lf)/2`. Compute `L(f²) = 2(f')² + 2f f'' − 2x f f'` and `2f·Lf = 2f f'' − 2x f f'`, so the difference is `2(f')²`, and dividing by 2 gives `(f')²`.

### `ou_carre_du_champ_general`  [theorem]

**Statement.**

\texttt{ou\_carre\_du\_champ\_general}

$$(f g : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (hg : Differentiable \mathbb{R} g) (hf' : Differentiable \mathbb{R} (deriv f)) (hg' : Differentiable \mathbb{R} (deriv g)) (x : \mathbb{R}) : carreDuChamp ouGenerator f g x = deriv f x \cdot deriv g x$$

**The diffusion identity: `Γ(f,g) = f'·g'`** for the OU generator. A second-order diffusion `L f = a f'' + b f'` has carré du champ `Γ(f,g) = a f'·g'`; for the OU generator `a = 1`, so `Γ(f,g) = f'·g'`. Proof: `Γ = (L(fg) − f Lg − g Lf)/2`, and the second-derivative cross terms cancel, leaving `2 f' g'`.

