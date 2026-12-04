# CHSH
## Overview: Bell's theorem — the CHSH inequality (the locality no-go)

The falsification rung that excludes *local* hidden variables. Alice has two measurement
settings `a0, a1`, Bob two `b0, b1`, each with outcome ±1. A local hidden-variable theory
assigns a definite value to each, so the CHSH correlation

    S = a0·b0 + a0·b1 + a1·b0 − a1·b1

must satisfy `S ≤ 2`. Quantum mechanics saturates `S = 2√2` (the Tsirelson bound), so
locality is falsified. Here we kernel-check the forced half: **no local assignment can
exceed 2** — both the deterministic ±1 case (by case analysis, `S = ±2`) and the general
local-realism case `|a|, |b| ≤ 1` (by the sharp two-point bound `|x+y| + |x−y| ≤ 2`).

### `chsh`  [def]

**Statement.**

\texttt{chsh}

$$(a0 a1 b0 b1 : \mathbb{R}) : \mathbb{R}$$

The CHSH correlation value.

### `chsh_local_bound`  [theorem]

**Statement.**

\texttt{chsh\_local\_bound}

$$(a0 a1 b0 b1 : \mathbb{R}) (ha0 : a0 = 1 \lor a0 = -1) (ha1 : a1 = 1 \lor a1 = -1) (hb0 : b0 = 1 \lor b0 = -1) (hb1 : b1 = 1 \lor b1 = -1) : chsh a0 a1 b0 b1 \le 2$$

**CHSH inequality (local bound).** For deterministic ±1 local hidden variables, `S ≤ 2`.

### `abs_add_abs_sub_le_two`  [lemma]

**Statement.**

\texttt{abs\_add\_abs\_sub\_le\_two}

$${x y : \mathbb{R}} (hx : |x| \le 1) (hy : |y| \le 1) : |x + y| + |x - y| \le 2$$

`|x+y| + |x-y| ≤ 2` for `|x|, |y| ≤ 1` (the sharp two-point bound).

### `chsh_local_bound_general`  [theorem]

**Statement.**

\texttt{chsh\_local\_bound\_general}

$$(a0 a1 b0 b1 : \mathbb{R}) (ha0 : |a0| \le 1) (ha1 : |a1| \le 1) (hb0 : |b0| \le 1) (hb1 : |b1| \le 1) : chsh a0 a1 b0 b1 \le 2$$

**CHSH inequality (general / local-realism bound).** For `|a|, |b| ≤ 1`, `S ≤ 2`.

