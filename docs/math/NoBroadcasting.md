# NoBroadcasting
## Overview: The no-broadcasting theorem — `M ↦ M⊗M` is not linear (mixed-state no-cloning)

The falsification rung that excludes broadcasting an unknown quantum *state* (density matrix).
No-cloning rules out copying a pure state `v ↦ v⊗v`; no-broadcasting is the same linearity
argument at the level of *operators*: a broadcasting machine would be a linear map
`T : End(V) → End(V)⊗End(V)` with `T M = M⊗M` for every operator `M`. But `M⊗M` is quadratic
in `M`, so no linear map realizes it — proven here concretely for `2×2` matrices, with the two
independent basis matrices `E₀₀ = [[1,0],[0,0]]` and `E₁₁ = [[0,0],[0,1]]` and the coordinate
functional `(ev₀₀ ⊗ ev₁₁)` separating the cross terms `E₀₀⊗E₁₁` from `E₁₁⊗E₀₀`.

### `E00`  [def]

**Statement.**

\texttt{E00}

$$(K : \mathrm{Type}) [Zero K] [One K] : Matrix (Fin 2) (Fin 2) K$$

The basis matrix `E₀₀ = [[1,0],[0,0]]`.

### `E11`  [def]

**Statement.**

\texttt{E11}

$$(K : \mathrm{Type}) [Zero K] [One K] : Matrix (Fin 2) (Fin 2) K$$

The basis matrix `E₁₁ = [[0,0],[0,1]]`.

### `ev00`  [def]

**Statement.**

\texttt{ev00}

$$(K : \mathrm{Type}) [CommRing K] : Matrix (Fin 2) (Fin 2) K \to _l [K] K where toFun M$$

The coordinate functional `M ↦ M 0 0`.

### `ev11`  [def]

**Statement.**

\texttt{ev11}

$$(K : \mathrm{Type}) [CommRing K] : Matrix (Fin 2) (Fin 2) K \to _l [K] K where toFun M$$

The coordinate functional `M ↦ M 1 1`.

### `broadcastFunctional`  [def]

**Statement.**

\texttt{broadcastFunctional}

$$(K : \mathrm{Type}) [CommRing K] : (Matrix (Fin 2) (Fin 2) K) \otimes [K] (Matrix (Fin 2) (Fin 2) K) \to _l [K] K$$

The separating functional `(ev00 ⊗ ev11)` followed by multiplication.

### `broadcastFunctional_tmul`  [lemma]

**Statement.**

\texttt{broadcastFunctional\_tmul}

$$(K : \mathrm{Type}) [CommRing K] (M N : Matrix (Fin 2) (Fin 2) K) : broadcastFunctional K (M \otimes ₜ[K] N) = M 0 0 \cdot N 1 1$$

`broadcastFunctional` on a simple tensor evaluates to `M 0 0 * N 1 1`.

### `no_broadcasting`  [theorem]

**Statement.**

\texttt{no\_broadcasting}

$$(K : \mathrm{Type}) [Field K] : \neg \exists T : Matrix (Fin 2) (Fin 2) K \to _l [K] (Matrix (Fin 2) (Fin 2) K) \otimes [K] (Matrix (Fin 2) (Fin 2) K), \forall M, T M = M \otimes ₜ[K] M$$

**No-broadcasting.** No linear map `T : End(V) → End(V)⊗End(V)` broadcasts every operator: `T M = M ⊗ M` for all `M` is impossible.

