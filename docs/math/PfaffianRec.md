# PfaffianRec

### `pfaffian_sq_eq_det_2`  [theorem]

**Statement.**

\texttt{pfaffian\_sq\_eq\_det\_2}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h00 : A 0 0 = 0) (h11 : A 1 1 = 0) (h10 : A 1 0 = -A 0 1) : pfaffian 1 A ^ 2 = A.det$$

The m=1 base of the general induction: for an antisymmetric 2×2 matrix, the square of the recursive Pfaffian equals the determinant — `pfaffian 1 A ^ 2 = A.det`, using the recursion (not the explicit `pfaffian2` form).

### `pfaffian_sq_eq_det_4`  [theorem]

**Statement.**

\texttt{pfaffian\_sq\_eq\_det\_4}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) (h00 : A 0 0 = 0) (h11 : A 1 1 = 0) (h22 : A 2 2 = 0) (h33 : A 3 3 = 0) (h10 : A 1 0 = -A 0 1) (h20 : A 2 0 = -A 0 2) (h30 : A 3 0 = -A 0 3) (h21 : A 2 1 = -A 1 2) (h31 : A 3 1 = -A 1 3) (h32 : A 3 2 = -A 2 3) : pfaffian 2 A ^ 2 = A.det$$

The m=2 base of the general induction: for an antisymmetric 4×4 matrix, the square of the recursive Pfaffian equals the determinant — `pfaffian 2 A ^ 2 = A.det`, using the recursion (not the explicit `pfaffian4` form).

### `pfaffian_transform_2`  [theorem]

**Statement.**

\texttt{pfaffian\_transform\_2}

$$(P A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h00 : A 0 0 = 0) (h11 : A 1 1 = 0) (h10 : A 1 0 = -A 0 1) : pfaffian 1 (P \cdot A \cdot Pᵀ) = P.det \cdot pfaffian 1 A$$

The Pfaffian's transformation law at 2×2: `Pf(P A Pᵀ) = det(P) · Pf(A)`. This is the key lemma for the normal-form proof of the general Cayley identity (every antisymmetric matrix is congruent to the standard symplectic form, and this is how the Pfaffian transforms under that congruence).

