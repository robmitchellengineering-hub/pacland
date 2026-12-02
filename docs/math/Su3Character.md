# Su3Character
## Overview: The SU(3) characters — the first rung of the general-G generalization

The SU(2) mass-gap proof rests on `su2_character j θ = sin((2j+1)θ)/sin θ` (the Chebyshev route) and
the Bessel heat kernel. For SU(3) the torus is two-dimensional (`diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`)
and the characters are complex. This file starts the SU(3) ladder: the fundamental character (the
trace), the adjoint character (`fund ⊗ anti-fund − trivial`), and their dimensions — the SU(3) analog
of the SU(2) character, the first step toward the general Weyl character formula.

### `su3FundamentalCharacter`  [def]

**Statement.**

\texttt{su3FundamentalCharacter}

$$(\theta _1 \theta _2 : \mathbb{R}) : \mathbb{C}$$

The SU(3) **fundamental character** — the trace of the 3×3 fundamental matrix, in the torus parametrization `diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`.

### `su3AdjointCharacter`  [def]

**Statement.**

\texttt{su3AdjointCharacter}

$$(\theta _1 \theta _2 : \mathbb{R}) : \mathbb{C}$$

The SU(3) **adjoint character** — `fund ⊗ anti-fund − trivial = |χ_fund|² − 1`. This is the character of the 8-dimensional adjoint representation (the roots of SU(3)).

### `su3_fundamental_char_dim`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_char\_dim}

$$: su3FundamentalCharacter 0 0 = 3$$

**The fundamental dimension**: the character at the identity is `dim 3 = 3`.

### `su3_adjoint_char_dim`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_char\_dim}

$$: su3AdjointCharacter 0 0 = 8$$

**The adjoint dimension**: the character at the identity is `dim SU(3) = 8`.

### `su3_exp_unit_norm`  [lemma]

**Statement.**

\texttt{su3\_exp\_unit\_norm}

$$(\theta : \mathbb{R}) : \| Complex.exp (Complex.I \cdot \theta )\| = 1$$

**The unit-norm torus exponential**: `‖e^{iθ}‖ = 1` (the SU(3) torus element lies on the unit circle).

### `su3_fundamental_char_bounded`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_char\_bounded}

$$(\theta _1 \theta _2 : \mathbb{R}) : \| su3FundamentalCharacter \theta _1 \theta _2 \| \le 3$$

**The SU(3) Weyl bound**: the fundamental character is bounded by its dimension `3` — `‖χ_(1,0)(θ₁,θ₂)‖ ≤ 3`. The SU(3) analog of the SU(2) `su2_character_weyl_bound`, the input that makes the heat-kernel character expansion well-behaved.

### `su3WeylDenominator`  [def]

**Statement.**

\texttt{su3WeylDenominator}

$$(\theta _1 \theta _2 \theta _3 : \mathbb{R}) : \mathbb{C}$$

The SU(3) **Weyl denominator** — the Vandermonde product over the three torus coordinates `Δ = (e^{iθ₁}−e^{iθ₂})(e^{iθ₂}−e^{iθ₃})(e^{iθ₁}−e^{iθ₃})`. This is the alternating function whose square gives the Weyl integration measure `|Δ|²`.

### `su3_weyl_denominator_antisymm`  [theorem]

**Statement.**

\texttt{su3\_weyl\_denominator\_antisymm}

$$(\theta _1 \theta _2 \theta _3 : \mathbb{R}) : su3WeylDenominator \theta _2 \theta _1 \theta _3 = -su3WeylDenominator \theta _1 \theta _2 \theta _3$$

**The Weyl denominator is alternating**: swapping two torus coordinates flips the sign. This is the defining property that makes `Δ` (and hence `|Δ|²`) the Weyl integration measure, the SU(3) analog of the SU(2) `sin θ` denominator changing sign under `θ ↦ −θ`.

### `exp_mul_I_sub_exp_neg_mul_I`  [lemma]

**Statement.**

\texttt{exp\_mul\_I\_sub\_exp\_neg\_mul\_I}

$$(b : \mathbb{R}) : Complex.exp ((b : \mathbb{C}) \cdot Complex.I) - Complex.exp (-((b : \mathbb{C}) \cdot Complex.I)) = 2 \cdot Complex.I \cdot (\sin b : \mathbb{C})$$

**`e^{ib} − e^{−ib} = 2i·sin b`** (the complex sine identity at a real argument, via Euler's formula).

### `abs_exp_sub_exp`  [lemma]

**Statement.**

\texttt{abs\_exp\_sub\_exp}

$$(\theta \varphi : \mathbb{R}) : \| Complex.exp (Complex.I \cdot \theta ) - Complex.exp (Complex.I \cdot \varphi )\| = 2 \cdot |\sin ((\theta - \varphi ) / 2)|$$

**`|e^{iθ} − e^{iφ}| = 2·|sin((θ−φ)/2)|`** — the Weyl denominator's building block, the SU(3) analog of the SU(2) `|e^{iθ}−1| = 2|sin(θ/2)|`.

### `su3_weyl_denominator_norm`  [theorem]

**Statement.**

\texttt{su3\_weyl\_denominator\_norm}

$$(\theta _1 \theta _2 \theta _3 : \mathbb{R}) : \| su3WeylDenominator \theta _1 \theta _2 \theta _3 \| = 8 \cdot |\sin ((\theta _1 - \theta _2 ) / 2)| \cdot |\sin ((\theta _2 - \theta _3 ) / 2)| \cdot |\sin ((\theta _1 - \theta _3 ) / 2)|$$

**The SU(3) Weyl denominator's modulus** — `‖Δ‖ = 8·|sin((θ₁−θ₂)/2)|·|sin((θ₂−θ₃)/2)|·|sin((θ₁−θ₃)/2)|`. This is the SU(3) Weyl integration measure's density `|Δ|²` (up to the squaring), the 2-torus analog of the SU(2) `|sin θ|`.

### `exp_mul_I_add_exp_neg_mul_I`  [lemma]

**Statement.**

\texttt{exp\_mul\_I\_add\_exp\_neg\_mul\_I}

$$(b : \mathbb{R}) : Complex.exp ((b : \mathbb{C}) \cdot Complex.I) + Complex.exp (-((b : \mathbb{C}) \cdot Complex.I)) = 2 \cdot (\cos b : \mathbb{C})$$

**`e^{ib} + e^{−ib} = 2·cos b`** (the complex cosine identity at a real argument, via Euler's formula).

### `su3_adjoint_char_real`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_char\_real}

$$(\theta _1 \theta _2 : \mathbb{R}) : (su3AdjointCharacter \theta _1 \theta _2 ).im = 0$$

**The SU(3) adjoint character is real** — `χ_adj = |χ_fund|² − 1 = normSq(χ_fund) − 1`, a real-valued class function (the trace of an SU(3) matrix is complex, but the adjoint's is real).

### `exp_I_mul_add_exp_neg_I_mul`  [lemma]

**Statement.**

\texttt{exp\_I\_mul\_add\_exp\_neg\_I\_mul}

$$(b : \mathbb{R}) : Complex.exp (Complex.I \cdot (b : \mathbb{C})) + Complex.exp (-(Complex.I \cdot (b : \mathbb{C}))) = 2 \cdot (\cos b : \mathbb{C})$$

**`e^{I·b} + e^{−I·b} = 2cos b`** — the cosine identity with `I` on the left (matching the torus exponents `I·θ`), the input for the SU(3) character's cosine form.

### `su2_character_recurrence`  [theorem]

**Statement.**

\texttt{su2\_character\_recurrence}

$$(n : \mathbb{N}) (\theta : \mathbb{R}) : \sin ((n + 2 : \mathbb{R}) \cdot \theta ) = 2 \cdot \cos \theta \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta ) - \sin ((n : \mathbb{R}) \cdot \theta )$$

**The SU(2) character recurrence (Chebyshev U)**: `sin((n+2)θ) = 2cos θ·sin((n+1)θ) − sin(nθ)`. The induction step SEXTANT's synthesis identified for the general Peter–Weyl convolution `∫χₙχₘ = δₘₙ·χₙ(A⁻¹B)/(n+1)` — it lifts the proved n=1,2 base cases to every n.

