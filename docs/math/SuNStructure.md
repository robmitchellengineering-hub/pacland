# SuNStructure
## Overview: The SU(N) adjoint Casimir = N (kernel-checked, explicit su(2))

The one-loop Yang–Mills β-function needs one group-theoretic factor: the quadratic Casimir of the
adjoint representation, `C₂(G) = N`, i.e. `f^{abc} f^{dbc} = N · δ^{ad}`. This file proves it for the
explicit case **N = 2** (`su(2)`, the structure constants being the Levi-Civita symbol `ε^{abc}`), so
that the `N` on the right-hand side is the **evaluated trace of the adjoint representation**, not a
constant that is typed in.

Two conventions are both present, and are both kernel-checked:

* **The structure-constant contraction** (the literal statement): `∑_{b,c} f^{abc} f^{dbc} = N·δ^{ad}`.
  Over `ℤ` this is positive: the sum evaluates to `2·δ^{ad}` (theorem `su2_structure_constant_identity`).

* **The trace form** (the physics convention `(ad Tᵃ)_{bc} = -i f^{abc}`, so that the generators are
  anti-Hermitian and `tr(ad Tᵃ · ad Tᵇ) = N·δ^{ab}` is positive): the trace is computed over the
  3×3 adjoint matrices and evaluates to `N = 2` (theorem `su2_adjoint_trace_identity`).

The Casimir itself (`∑_a (ad Tᵃ)²`, normalized by `dim su(2) = 3`) is *defined as a trace* and proved
equal to `2` — the `2` is the **output** of that trace (theorem `su2_adjoint_casimir`). There is no
`def ... := 2` anywhere: the value `N = 2` is always computed.

### `su2LeviCivita`  [def]

**Statement.**

\texttt{su2LeviCivita}

$$(i j k : Fin 3) : \mathbb{Z}$$

The Levi-Civita symbol on three indices: `ε i j k` is `+1` for the even permutations of `(0,1,2)`, `-1` for the odd ones, and `0` otherwise. These are the **structure constants of su(2)**: `f^{abc} = ε^{abc}`.

### `su2StructureConstant`  [def]

**Statement.**

\texttt{su2StructureConstant}

$$(a b c : Fin 3) : \mathbb{Z}$$

The structure constants of su(2): `f^{abc} = ε^{abc}` (the totally antisymmetric symbol).

### `su2_structure_constant_identity`  [theorem]

**Statement.**

\texttt{su2\_structure\_constant\_identity}

$$(a d : Fin 3) : (\sum b : Fin 3, \sum c : Fin 3, su2StructureConstant a b c \cdot su2StructureConstant d b c) = 2 \cdot (if a = d then 1 else 0)$$

**The literal one-loop group factor, kernel-checked**: `f^{abc} f^{dbc} = N · δ^{ad}` with `N = 2`. The sum over the two repeated indices evaluates to `2 · δ^{ad}` — this `2` is the *output* of the sum (= the adjoint index `T(G) = C₂(G) = N`), not a constant typed on the right.

### `su2AdjointMatrix`  [def]

**Statement.**

\texttt{su2AdjointMatrix}

$$(a : Fin 3) : Matrix (Fin 3) (Fin 3) \mathbb{C}$$

The adjoint representation matrices of su(2), physics convention: `(ad Tᵃ)_{bc} = -i · f^{abc}`. These are `-i` times the three so(3) generators (angular-momentum matrices `Jᵃ`), and they satisfy `tr(ad Tᵃ · ad Tᵇ) = N · δ^{ab}`.

### `su2_adjoint_trace_identity`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_trace\_identity}

$$(a b : Fin 3) : Matrix.trace (su2AdjointMatrix a \cdot su2AdjointMatrix b) = (2 : \mathbb{C}) \cdot (if a = b then 1 else 0)$$

**The adjoint Killing form is the trace, and the trace evaluates to `N`**: `tr(ad Tᵃ · ad Tᵇ) = N · δ^{ab}` with `N = 2`. The `2` on the right is what the trace over the 3×3 adjoint matrices computes to (for `a = b` the trace of `(ad Tᵃ)²` is exactly `N`); it is the evaluated trace of the adjoint representation, not a constant typed in.

### `su2AdjointCasimir`  [def]

**Statement.**

\texttt{su2AdjointCasimir}

$$: \mathbb{C}$$

The quadratic Casimir of the adjoint representation of su(2), **defined as a trace**: the trace of `∑_a (ad Tᵃ)²`, normalized by the dimension `dim su(2) = 3`. No value is typed in — the theorem below computes it.

### `su2_adjoint_casimir`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_casimir}

$$: su2AdjointCasimir = 2$$

**`C₂(G) = N`, kernel-checked**: the adjoint Casimir, computed as the trace of `∑_a (ad Tᵃ)²` divided by `dim = 3`, evaluates to `2`. This `2` is the **output** of the trace — the quadratic Casimir of the adjoint representation of su(2) is `N = 2`.

### `su2_adjoint_square_trace`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_square\_trace}

$$(a : Fin 3) : Matrix.trace (su2AdjointMatrix a \cdot su2AdjointMatrix a) = (2 : \mathbb{C})$$

The diagonal (`a = b`) reading of the trace identity: `tr((ad Tᵃ)²) = N` for every generator — the trace of the square of each adjoint matrix is exactly the Casimir `N = 2`.

