# Mermin
## Overview: The Mermin–Peres magic square — a finite Kochen–Specker-type contextuality proof

A concrete finite certificate that no non-contextual ±1 assignment to quantum observables is
possible. The nine two-qubit Pauli observables

    σx⊗I   I⊗σx   σx⊗σx
    I⊗σy   σy⊗I   σy⊗σy
    σx⊗σy  σy⊗σx  σz⊗σz

are arranged so that the three observables in each row and each column commute, and their
products are `+I₄` for every row and the first two columns, but `−I₄` for the last column. A
non-contextual ±1 value assignment would then have product `+1` computed along rows and `−1`
computed along columns over the *same* nine values — impossible. Here we kernel-check the
matrix products that force the contradiction.

### `σx`  [def]

**Statement.**

\texttt{σx}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The Pauli-σx matrix (complex).

### `σy`  [def]

**Statement.**

\texttt{σy}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The Pauli-σy matrix (complex).

### `σz`  [def]

**Statement.**

\texttt{σz}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The Pauli-σz matrix (complex).

### `id2`  [def]

**Statement.**

\texttt{id2}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The 2×2 identity.

### `kron`  [def]

**Statement.**

\texttt{kron}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C}$$

The Kronecker product of two 2×2 matrices (a 4×4 matrix indexed by `Fin 2 × Fin 2`).

### `kron_mul`  [lemma]

**Statement.**

\texttt{kron\_mul}

$$(A B C D : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (kron A B) \cdot (kron C D) = kron (A \cdot C) (B \cdot D)$$

`(A⊗B)(C⊗D) = (AC)⊗(BD)`.

### `kron_smul`  [lemma]

**Statement.**

\texttt{kron\_smul}

$$(c d : \mathbb{C}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : kron (c • A) (d • B) = (c \cdot d) • kron A B$$

Scalars factor out of the Kronecker product.

### `kron_i_neg_i`  [lemma]

**Statement.**

\texttt{kron\_i\_neg\_i}

$$: kron (Complex.I • id2) (-(Complex.I • id2)) = kron id2 id2$$

`kron (i I₂) (-(i I₂)) = I₄`.

### `σx_sq`  [lemma]

**Statement.**

\texttt{σx\_sq}

$$: \sigma x \cdot \sigma x = id2$$

Each Pauli matrix squares to the identity.

### `σxσyσz`  [lemma]

**Statement.**

\texttt{σxσyσz}

$$: \sigma x \cdot \sigma y \cdot \sigma z = Complex.I • id2$$

`σx σy σz = i I`.

### `σyσxσz`  [lemma]

**Statement.**

\texttt{σyσxσz}

$$: \sigma y \cdot \sigma x \cdot \sigma z = -Complex.I • id2$$

`σy σx σz = -i I`.

### `mermin`  [def]

**Statement.**

\texttt{mermin}

$$: Fin 3 \to Fin 3 \to Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C} | 0, 0 \Rightarrow kron \sigma x id2 | 0, 1 \Rightarrow kron id2 \sigma x | 0, 2 \Rightarrow kron \sigma x \sigma x | 1, 0 \Rightarrow kron id2 \sigma y | 1, 1 \Rightarrow kron \sigma y id2 | 1, 2 \Rightarrow kron \sigma y \sigma y | 2, 0 \Rightarrow kron \sigma x \sigma y | 2, 1 \Rightarrow kron \sigma y \sigma x | 2, 2 \Rightarrow kron \sigma z \sigma z /-- The identity 4\times 4 (as `kron id2 id2`). -/ def id4 : Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C}$$

The nine Mermin observables.

### `id4`  [def]

**Statement.**

\texttt{id4}

$$: Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C}$$

The identity 4×4 (as `kron id2 id2`).

### `mermin_row_products`  [lemma]

**Statement.**

\texttt{mermin\_row\_products}

$$: (mermin 0 0 \cdot mermin 0 1 \cdot mermin 0 2 = id4) \land (mermin 1 0 \cdot mermin 1 1 \cdot mermin 1 2 = id4) \land (mermin 2 0 \cdot mermin 2 1 \cdot mermin 2 2 = id4)$$

**Mermin square.** Row products are `+I₄`; the last column product is `−I₄`, the first two `+I₄`.

### `mermin_no_value_assignment`  [theorem]

**Statement.**

\texttt{mermin\_no\_value\_assignment}

$$: \neg \exists v : Fin 3 \to Fin 3 \to \mathbb{C}, (\forall i j, v i j = 1 \lor v i j = -1) \land (\forall i, v i 0 \cdot v i 1 \cdot v i 2 = 1) \land (v 0 0 \cdot v 1 0 \cdot v 2 0 = 1) \land (v 0 1 \cdot v 1 1 \cdot v 2 1 = 1) \land (v 0 2 \cdot v 1 2 \cdot v 2 2 = -1)$$

The Mermin contradiction: no ±1 assignment `v` to the nine observables is consistent with both the row and column products.

