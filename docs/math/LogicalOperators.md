# LogicalOperators
## Overview: The bulk→boundary isometry — the algebraic core (logical-operator validity)

A stabilizer code on `n` qubits encodes one logical qubit exactly when its **logical operators**
`X_L`, `Z_L` form a Pauli algebra on the code space: they square to the identity, **anticommute**,
and each **commutes with every code stabilizer**. That is the stabilizer form of "the encoding
`E : ℂ² → (ℂ²)^⊗n` is an isometry" — the map that takes the bulk qubit to the boundary is well
defined and preserves the algebra, so it is the HaPPY **bulk→boundary isometry** (for the single
tile / the 5-qubit `[[5,1,3]]` code).

This file kernel-checks exactly those facts. The full matrix statement (`E†E = I`) and the
entanglement-wedge / complementary-recovery direction build on this; they live one layer up (the
n-qubit matrix / density-matrix layer), and this is the algebraic floor they stand on.

### `popcount`  [def]

**Statement.**

\texttt{popcount}

$$(n : Nat) : Nat$$

Popcount of a bitmask (reuses the `Nat.digits` base-2 expansion).

### `commutes`  [def]

**Statement.**

\texttt{commutes}

$$(p q : Pauli6) : Bool$$

Two Pauli strings **commute** iff the symplectic overlap `|X_p ∩ Z_q| + |Z_p ∩ X_q|` is even (up to the ignored phase).

### `anticommutes`  [def]

**Statement.**

\texttt{anticommutes}

$$(p q : Pauli6) : Bool$$

Two Pauli strings **anticommute** iff they do not commute.

### `logicalX`  [def]

**Statement.**

\texttt{logicalX}

$$: Pauli6$$

The logical `X` operator `X_L = X X X X X` (qubit 5 — the reference — untouched).

### `logicalZ`  [def]

**Statement.**

\texttt{logicalZ}

$$: Pauli6$$

The logical `Z` operator `Z_L = Z Z Z Z Z`.

### `logicalX_sq`  [theorem]

**Statement.**

\texttt{logicalX\_sq}

$$: pMul logicalX logicalX = (0, 0)$$

`X_L` squares to the identity.

### `logicalZ_sq`  [theorem]

**Statement.**

\texttt{logicalZ\_sq}

$$: pMul logicalZ logicalZ = (0, 0)$$

`Z_L` squares to the identity.

### `logicalXZ_anticommute`  [theorem]

**Statement.**

\texttt{logicalXZ\_anticommute}

$$: anticommutes logicalX logicalZ = true$$

**The code encodes one qubit.** `X_L` and `Z_L` anticommute — the single logical qubit's Pauli algebra.

### `logical_commute_with_stabilizers`  [theorem]

**Statement.**

\texttt{logical\_commute\_with\_stabilizers}

$$: codeGens.all (\lambda g.\ commutes logicalX g \&\& commutes logicalZ g) = true$$

**The logical operators live in the normalizer.** Each of `X_L`, `Z_L` commutes with every one of the four code stabilizers, so the code space is preserved by the encoded Pauli algebra — the stabilizer form of "the encoding isometry is well defined on the code space".

