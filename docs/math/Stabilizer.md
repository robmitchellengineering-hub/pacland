# Stabilizer
## Overview: Gottesman–Knill (algebraic core) — the Clifford group normalizes the Pauli group

The boundary of what a classical computer can simulate. A **stabilizer state** on `n` qubits is the
unique `+1` eigenstate of `n` commuting Pauli operators; instead of `2ⁿ` amplitudes it is described
by `n` Pauli operators (a `2n`-bit tableau). The **Clifford gates** (Hadamard `H`, phase `S`, CNOT)
are exactly those that conjugate Pauli operators back into the Pauli group; therefore a stabilizer
state evolved by Clifford gates and measured in the Pauli basis stays a stabilizer state, and the
whole computation is classically simulable in polynomial time — this is the **Gottesman–Knill
theorem**. Here we kernel-check the algebraic core: the single-qubit Clifford relations (H and S
conjugate X, Y, Z back to ±X, ±Y, ±Z), which is the "normalizer" property.

Consequence for "a quantum computer on regular hardware": classical bits can run **exactly** the
Clifford/stabilizer class for free; anything beyond it (a non-Clifford gate like `T`, which creates
the entanglement outside the stabilizer class) costs `2ⁿ` to simulate — the free column (see
`QM.Entanglement`: LOCC cannot create entanglement).

### `pauliX`  [def]

**Statement.**

\texttt{pauliX}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

Pauli `X`.

### `pauliY`  [def]

**Statement.**

\texttt{pauliY}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

Pauli `Y`.

### `pauliZ`  [def]

**Statement.**

\texttt{pauliZ}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

Pauli `Z`.

### `had2`  [def]

**Statement.**

\texttt{had2}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

`√2` times the Hadamard gate (unnormalized, to keep the algebra rational).

### `phaseS`  [def]

**Statement.**

\texttt{phaseS}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The phase gate `S = diag(1, i)`.

### `phaseSdag`  [def]

**Statement.**

\texttt{phaseSdag}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The adjoint of the phase gate `S† = diag(1, -i)`.

### `hxh`  [theorem]

**Statement.**

\texttt{hxh}

$$: had2 \cdot pauliX \cdot had2 = 2 • pauliZ$$

`H X H = Z` (unnormalized: `(√2 H) X (√2 H) = 2 Z`). The Hadamard conjugates X to Z.

### `hzh`  [theorem]

**Statement.**

\texttt{hzh}

$$: had2 \cdot pauliZ \cdot had2 = 2 • pauliX$$

`H Z H = X`. The Hadamard conjugates Z to X.

### `hyh`  [theorem]

**Statement.**

\texttt{hyh}

$$: had2 \cdot pauliY \cdot had2 = (-2) • pauliY$$

`H Y H = -Y`. The Hadamard conjugates Y to −Y.

### `sxs`  [theorem]

**Statement.**

\texttt{sxs}

$$: phaseS \cdot pauliX \cdot phaseSdag = pauliY$$

`S X S† = Y`. The phase gate conjugates X to Y.

### `szs`  [theorem]

**Statement.**

\texttt{szs}

$$: phaseS \cdot pauliZ \cdot phaseSdag = pauliZ$$

`S Z S† = Z`. The phase gate fixes Z.

### `sys`  [theorem]

**Statement.**

\texttt{sys}

$$: phaseS \cdot pauliY \cdot phaseSdag = -pauliX$$

`S Y S† = -X`. The phase gate conjugates Y to −X.

### `clifford_normalizes_pauli`  [theorem]

**Statement.**

\texttt{clifford\_normalizes\_pauli}

$$: (had2 \cdot pauliX \cdot had2 = 2 • pauliZ) \land (had2 \cdot pauliZ \cdot had2 = 2 • pauliX) \land (had2 \cdot pauliY \cdot had2 = (-2) • pauliY) \land (phaseS \cdot pauliX \cdot phaseSdag = pauliY) \land (phaseS \cdot pauliZ \cdot phaseSdag = pauliZ) \land (phaseS \cdot pauliY \cdot phaseSdag = -pauliX)$$

**The Clifford group normalizes the Pauli group** (single-qubit core). Each of H and S maps every single-qubit Pauli `{X, Y, Z}` to `±X, ±Y, ±Z` — a Pauli up to sign/phase. This closure is the algebraic fact behind Gottesman–Knill: stabilizer states (defined by Pauli stabilizers) stay stabilizer states under Clifford evolution, so the class is classically simulable.

