# MajoranaGap
## Overview: The Majorana mass gap — a zero mode exists iff the mass matrix is singular

A system of Majorana fermions has an antisymmetric mass matrix `M`. Its "mass gap" is the
smallest mass in the spectrum; the system has a **zero mode** (a massless Majorana, the
topological edge of the spectrum) exactly when `M` has a nonzero null vector.

This is the linear-algebra core of the mass gap:

1. `gapped_iff_det_ne_zero` — the system is gapped (the mass map is injective) iff `det M ≠ 0`;
2. `hasZeroMode_iff_not_injective` — a zero mode exists iff the mass map is not injective;
3. `hasZeroMode_iff_det_eq_zero` — the Majorana zero-mode criterion: a zero mode exists iff
   `det M = 0`.

Together with the Cayley identity `det M = (Pf M)²` (the `QM` matching route), criterion 3 is
the standard fact that a Majorana zero mode exists iff the Pfaffian vanishes — the reason the
Pfaffian detects topological superconductivity. The `Pf` connection is stated here once
`det = Pf²` is closed.

### `hasZeroMode`  [def]

**Statement.**

\texttt{hasZeroMode}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : Prop$$

A Majorana zero mode: a nonzero vector annihilated by the mass matrix.

### `gapped_iff_det_ne_zero`  [theorem]

**Statement.**

\texttt{gapped\_iff\_det\_ne\_zero}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : Function.Injective M.mulVec \le ftrightarrow M.det \ne 0$$

The system is gapped (the mass map is injective) iff `det M ≠ 0`.

### `hasZeroMode_iff_not_injective`  [theorem]

**Statement.**

\texttt{hasZeroMode\_iff\_not\_injective}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : hasZeroMode M \le ftrightarrow \neg Function.Injective M.mulVec$$

A zero mode exists iff the mass map is not injective.

### `hasZeroMode_iff_det_eq_zero`  [theorem]

**Statement.**

\texttt{hasZeroMode\_iff\_det\_eq\_zero}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : hasZeroMode M \le ftrightarrow M.det = 0$$

The Majorana zero-mode criterion: a zero mode exists iff `det M = 0`.

