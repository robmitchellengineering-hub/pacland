# CayleyMatching
## Overview: Cayley step 3 — the matching side

A perfect matching on `Fin (2m)` is a fixed-point-free involution (already in
`CayleyGeneral` as `IsMatching`). Here we build the signed matching sum that the
Pfaffian is: the canonical matching sign ε (the crossing number) and the signed
matching term. The 2×2 base pins the convention: the single edge has sign `+1`.

### `matchingCrossings`  [def]

**Statement.**

\texttt{matchingCrossings}

$${m : \mathbb{N}} (\tau : Equiv.Perm (Fin (2 \cdot m))) : \mathbb{N}$$

The crossing number of a matching: pairs of upper representatives `i < j` with `j < τ i`.

### `matchingSign`  [def]

**Statement.**

\texttt{matchingSign}

$${m : \mathbb{N}} (\tau : Equiv.Perm (Fin (2 \cdot m))) (_hm : IsMatching \tau ) : \mathbb{Z}$$

The canonical matching sign: `(-1)^crossings`.

### `matchingTerm`  [def]

**Statement.**

\texttt{matchingTerm}

$${m : \mathbb{N}} (A : Matrix (Fin (2 \cdot m)) (Fin (2 \cdot m)) \mathbb{C}) (\tau : Equiv.Perm (Fin (2 \cdot m))) (hm : IsMatching \tau ) : \mathbb{C}$$

The signed matching term: `ε(τ) · ∏_{i < τ i} A(i, τ i)`.

### `matchingSign_eq_one_of_two`  [theorem]

**Statement.**

\texttt{matchingSign\_eq\_one\_of\_two}

$$: matchingSign (m$$

**2×2 base**: the single matching `{0, 1}` has canonical sign `+1`, pinning the convention (the Pfaffian of `[[0,a],[-a,0]]` is `+a`).

### `sigma4`  [def]

**Statement.**

\texttt{sigma4}

$$: Equiv.Perm (Fin 4)$$

The 4-cycle `(0 1 2 3)` and its even/odd-edge split: even edges `(0 1)(2 3)`, odd edges `(1 2)(3 0)`.

### `atomic4_weight`  [theorem]

**Statement.**

\texttt{atomic4\_weight}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) (hA : A.transpose = -A) : ((Equiv.Perm.sign sigma4 : \mathbb{Z}) : \mathbb{C}) \cdot (A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 0 3) = ((Equiv.Perm.sign evenEdges4 : \mathbb{Z}) : \mathbb{C}) \cdot (A 0 1 \cdot A 2 3) \cdot ((Equiv.Perm.sign oddEdges4 : \mathbb{Z}) : \mathbb{C}) \cdot (A 0 3 \cdot A 1 2)$$

**Atomic unit of the bijection (4-cycle):** the determinant term of an even cycle equals the product of the two matching terms — the sign and the antisymmetric weight balance exactly. This is the local identity the full even-cycle ↔ pair-of-matchings bijection glues together.

