# PBR
## Overview: PBR (Pusey–Barrett–Rudolph) — the ψ-epistemic no-go, finite form

The falsification rung that excludes *ψ-epistemic* interpretations (where a quantum state is a
probability distribution over some ontic state, so distinct but non-orthogonal states overlap).
The finite form is the key **independence lemma**: for two distinct non-orthogonal pure states,
the four two-copy states `|ψᵢ⟩⊗|ψⱼ⟩` are **linearly independent** — so a measurement exists that
distinguishes them, contradicting the overlap of any ψ-epistemic model.

Here we take `|ψ₀⟩ = |0⟩` and `|ψ₁⟩ = |0⟩+|1⟩` (unnormalised; the argument is scale-invariant).
The four two-copy states are the columns of the upper-triangular matrix

    1 1 1 1
    0 1 0 1
    0 0 1 1
    0 0 0 1

and their linear independence is kernel-checked by the triangular back-substitution: the
bottom coordinate forces `c₃ = 0`, then `c₂ = 0`, `c₁ = 0`, `c₀ = 0`.

### `pbr_matrix`  [def]

**Statement.**

\texttt{pbr\_matrix}

$$: Matrix (Fin 4) (Fin 4) \mathbb{R}$$

The four two-copy states as columns.

### `pbr_col`  [def]

**Statement.**

\texttt{pbr\_col}

$$(j : Fin 4) : Fin 4 \to \mathbb{R}$$

The `j`-th two-copy state as a vector.

### `pbr_two_copy_independent`  [theorem]

**Statement.**

\texttt{pbr\_two\_copy\_independent}

$$: LinearIndependent \mathbb{R} pbr_col$$

**PBR independence.** The four two-copy states `|ψᵢ⟩⊗|ψⱼ⟩` are linearly independent.

