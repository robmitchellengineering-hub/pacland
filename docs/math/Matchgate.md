# Matchgate
## Overview: The matchgate seed — the amplitude is a Pfaffian, hence a polynomial

Matchgates are classically simulable because their amplitudes are **Pfaffians** (sums over perfect
matchings) — equivalently, square roots of determinants — and a determinant is a polynomial in the
entries, computable in polynomial time. This file kernel-checks the seed of that correspondence:

1. the 2×2 Pfaffian (the single perfect-matching weight) squares to the determinant;
2. a 3×3 antisymmetric matrix has determinant **0** — odd dimension kills it, so the Pfaffian
   (and hence matchgates) is an even-dimensional object.

Together these are the even/odd split behind matchgate simulability. The 4×4 case (the exact
four-qubit amplitude) is the next rung.

### `pfaffian2`  [def]

**Statement.**

\texttt{pfaffian2}

$$(a : \mathbb{C}) : \mathbb{C}$$

The 2×2 Pfaffian of `[[0, a], [-a, 0]]` — the single perfect-matching weight.

### `pfaffian2_is_perfect_matching`  [theorem]

**Statement.**

\texttt{pfaffian2\_is\_perfect\_matching}

$$(a : \mathbb{C}) : pfaffian2 a = a$$

The 2×2 perfect-matching sum is the single weight `a`.

### `pfaffian2_sq_eq_det`  [theorem]

**Statement.**

\texttt{pfaffian2\_sq\_eq\_det}

$$(a : \mathbb{C}) : pfaffian2 a ^ 2 = Matrix.det !![0, a; -a, 0]$$

**Matchgate core (2×2).** The square of the Pfaffian equals the determinant — the seed that a matchgate amplitude is a Pfaffian, hence a polynomial, hence classically simulable.

### `det_fin_four`  [theorem]

**Statement.**

\texttt{det\_fin\_four}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0$$

The `Fin.succ` numeral lemmas missing from Mathlib (only 0→1 and 1→2 exist).

### `det_fin_four`  [theorem]

**Statement.**

\texttt{det\_fin\_four}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0$$

**The general 4×4 determinant** (in the general `Matrix (Fin 4)` form, so it applies to submatrix minors — the form Mathlib's `det_fin_three` has but `det_fin_four` was missing).

### `det_fin_five`  [theorem]

**Statement.**

\texttt{det\_fin\_five}

$$(A : Matrix (Fin 5) (Fin 5) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 - A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 + A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 + A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 + A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 - A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 - A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 - A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 + A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 + A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 - A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 + A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 - A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 - A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 - A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 + A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 + A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 + A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 - A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 - A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 + A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 - A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 + A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 + A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 + A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 - A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 - A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 - A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 + A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 + A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 - A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 + A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 - A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 - A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 - A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 + A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 + A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 + A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 - A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 - A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 + A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0 + A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 - A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 + A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 + A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 + A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 - A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 - A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 - A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 + A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 + A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 - A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0$$

The `Fin.succ` numeral lemmas missing from Mathlib, for the 5×5/6×6 rung.

### `det_fin_five`  [theorem]

**Statement.**

\texttt{det\_fin\_five}

$$(A : Matrix (Fin 5) (Fin 5) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 - A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 + A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 + A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 + A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 - A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 - A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 - A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 + A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 + A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 - A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 + A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 - A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 - A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 - A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 + A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 + A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 + A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 - A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 - A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 + A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 - A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 + A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 + A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 + A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 - A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 - A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 - A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 + A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 + A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 - A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 + A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 - A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 - A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 - A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 + A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 + A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 + A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 - A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 - A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 + A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0 + A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 - A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 + A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 + A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 + A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 - A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 - A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 - A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 + A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 + A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 - A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0$$

**The general 5×5 determinant** (in the general `Matrix (Fin 5)` form, so it applies to the 6×6 cofactor's 5×5 minors).

### `pfaffian6`  [def]

**Statement.**

\texttt{pfaffian6}

$$(a b c d e f g h i j k l m n o : \mathbb{C}) : \mathbb{C}$$

The 6×6 Pfaffian — the signed sum over the fifteen perfect matchings (the exact six-qubit matchgate amplitude).

### `pfaffian6_sq_eq_det`  [theorem]

**Statement.**

\texttt{pfaffian6\_sq\_eq\_det}

$$(a b c d e f g h i j k l m n o : \mathbb{C}) : pfaffian6 a b c d e f g h i j k l m n o ^ 2 = Matrix.det !![0, a, b, c, d, e; -a, 0, f, g, h, i; -b, -f, 0, j, k, l; -c, -g, -j, 0, m, n; -d, -h, -k, -m, 0, o; -e, -i, -l, -n, -o, 0]$$

**Matchgate core (6×6).** The square of the 6×6 Pfaffian equals the determinant of the 6×6 antisymmetric matrix — the exact six-qubit matchgate amplitude, the next even rung after the 4×4.

### `pfaffian`  [def]

**Statement.**

\texttt{pfaffian}

$$: (m : \mathbb{N}) \to Matrix (Fin (2 \cdot m)) (Fin (2 \cdot m)) \mathbb{C} \to \mathbb{C} | 0, \_ \Rightarrow 1 | m + 1, A \Rightarrow \sum j : Fin (2 \cdot m + 1), (-1 : \mathbb{C}) ^ (j : \mathbb{N}) \cdot A 0 (Fin.succ j) \cdot pfaffian m (A.submatrix (\lambda i.\ Fin.succAbove (Fin.succ j) (Fin.succ i)) (\lambda i.\ Fin.succAbove (Fin.succ j) (Fin.succ i))) /-- The 4\times 4 Pfaffian — the signed sum over the three perfect matchings (the exact four-qubit matchgate amplitude). -/ def pfaffian4 (a b c d e f : \mathbb{C}) : \mathbb{C}$$

**The recursive Pfaffian** (Laplace expansion along the first row), defined on even dimension `2 * m` by structural recursion on `m` — the general even-n object behind `pfaffian2`/ `pfaffian4`/`pfaffian6`. The `(m+1)`-step expands along row 0, removing rows/columns 0 and `j+1`.

### `pfaffian4`  [def]

**Statement.**

\texttt{pfaffian4}

$$(a b c d e f : \mathbb{C}) : \mathbb{C}$$

The 4×4 Pfaffian — the signed sum over the three perfect matchings (the exact four-qubit matchgate amplitude).

### `pfaffian4_sq_eq_det`  [theorem]

**Statement.**

\texttt{pfaffian4\_sq\_eq\_det}

$$(a b c d e f : \mathbb{C}) : pfaffian4 a b c d e f ^ 2 = Matrix.det !![0, a, b, c; -a, 0, d, e; -b, -d, 0, f; -c, -e, -f, 0]$$

**Matchgate core (4×4, the even companion).** The square of the Pfaffian equals the determinant of the 4×4 antisymmetric matrix — the exact four-qubit matchgate amplitude.

### `det_antisymm_sign`  [theorem]

**Statement.**

\texttt{det\_antisymm\_sign}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] (A : Matrix n n \mathbb{C}) (hA : Aᵀ = -A) : A.det = (-1 : \mathbb{C}) ^ Fintype.card n \cdot A.det$$

**The general sign theorem.** For any antisymmetric matrix over ℂ, `det A = (−1)ⁿ det A` — the single structural fact that unifies the whole even/odd split. Odd `n` forces `det = 0` (the corollary below); even `n` leaves `det` unchanged (and it is in fact a perfect square, Cayley).

### `det_antisymm_odd_eq_zero`  [theorem]

**Statement.**

\texttt{det\_antisymm\_odd\_eq\_zero}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] (A : Matrix n n \mathbb{C}) (hA : Aᵀ = -A) (hodd : Odd (Fintype.card n)) : A.det = 0$$

**The structural wall-move.** Any odd-dimensional antisymmetric matrix has determinant 0, proved *structurally* (no cofactor computation): `det A = det Aᵀ = det (−A) = (−1)ⁿ det A`, and for odd `n` this forces `det A = −det A`, hence `det A = 0`. This is the general theorem the 3×3 case instantiates, and it is *why* the Pfaffian (and matchgates) is an even-dimensional object.

### `det_three_antisymm_eq_zero`  [theorem]

**Statement.**

\texttt{det\_three\_antisymm\_eq\_zero}

$$(a b c : \mathbb{C}) : Matrix.det !![0, a, b; -a, 0, c; -b, -c, 0] = 0$$

**Odd dimension kills the determinant.** A 3×3 antisymmetric matrix has determinant 0 — the reason matchgates (Pfaffians) exist only on an *even* number of qubits. Combined with the 2×2 case (Pf² = det ≠ 0), this is the even/odd split: the Pfaffian is an even-dimensional object.

