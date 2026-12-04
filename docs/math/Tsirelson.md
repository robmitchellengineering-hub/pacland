# Tsirelson
## Overview: The Tsirelson bound — quantum mechanics saturates `S = 2√2` (the "yes" side of Bell)

The CHSH local bound is `S ≤ 2`; the quantum strategy reaches `S = 2√2 > 2`. For the Bell state
`|Φ⁺⟩ = (|00⟩+|11⟩)/√2` and measurements `A₀ = σ_z, A₁ = σ_x, B₀ = (σ_z+σ_x)/√2,
B₁ = (σ_z−σ_x)/√2`, the four expectation values are `1/√2, 1/√2, 1/√2, −1/√2`, summing to
`4/√2 = 2√2`. The expectation formula is `⟨Φ⁺|A⊗B|Φ⁺⟩ = (1/2)(A₀₀B₀₀ + A₀₁B₀₁ + A₁₀B₁₀ + A₁₁B₁₁)`.
Here we factor the `1/√2` out of `B₀, B₁`, so the four inner expectations are integers.

### `paulX`  [def]

**Statement.**

\texttt{paulX}

$$: Matrix (Fin 2) (Fin 2) \mathbb{R}$$

The Pauli-X matrix.

### `paulZ`  [def]

**Statement.**

\texttt{paulZ}

$$: Matrix (Fin 2) (Fin 2) \mathbb{R}$$

The Pauli-Z matrix.

### `bell_expect`  [def]

**Statement.**

\texttt{bell\_expect}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{R}) : \mathbb{R}$$

The Bell-state expectation `⟨Φ⁺| A⊗B |Φ⁺⟩ = (1/2)(A₀₀B₀₀ + A₀₁B₀₁ + A₁₀B₁₀ + A₁₁B₁₁)`.

### `tsirelson_bound`  [theorem]

**Statement.**

\texttt{tsirelson\_bound}

$$: (1 / \sqrt 2) \cdot (bell_expect paulZ (paulZ + paulX) + bell_expect paulZ (paulZ - paulX) + bell_expect paulX (paulZ + paulX) - bell_expect paulX (paulZ - paulX)) = 2 \cdot \sqrt 2$$

**Tsirelson bound.** The quantum CHSH value is `2√2`.

### `chsh_quantum_violates_local`  [theorem]

**Statement.**

\texttt{chsh\_quantum\_violates\_local}

$$: (2 : \mathbb{R}) < (1 / \sqrt 2) \cdot (bell_expect paulZ (paulZ + paulX) + bell_expect paulZ (paulZ - paulX) + bell_expect paulX (paulZ + paulX) - bell_expect paulX (paulZ - paulX))$$

The quantum violation: the quantum CHSH value exceeds the local bound 2.

