# NoCloning
## Overview: The no-cloning theorem — `v ↦ v⊗v` is not linear

A cloning machine would be a *linear* map `T : V → V⊗V` with `T v = v ⊗ v` for every `v`. But
`v ⊗ v` is *quadratic* in `v`, so no linear map realizes it: for the standard basis `e0, e1`,
linearity gives `T(e0+e1) = T e0 + T e1 = e0⊗e0 + e1⊗e1`, while cloning gives
`T(e0+e1) = (e0+e1)⊗(e0+e1) = e0⊗e0 + e0⊗e1 + e1⊗e0 + e1⊗e1`. Applying the functional
`x ↦ x 0 ⊗ x ↦ x 1` (then multiplication) sends the left side to 1 and the right to 0 —
a contradiction. Proven in the concrete case `V = Fin 2 → K`.

### `e0`  [def]

**Statement.**

\texttt{e0}

$$(K : \mathrm{Type}) [Zero K] [One K] : Fin 2 \to K$$

The standard basis vector `e0 = (1, 0)`.

### `e1`  [def]

**Statement.**

\texttt{e1}

$$(K : \mathrm{Type}) [Zero K] [One K] : Fin 2 \to K$$

The standard basis vector `e1 = (0, 1)`.

### `expand_sum_tmul`  [lemma]

**Statement.**

\texttt{expand\_sum\_tmul}

$$(K : \mathrm{Type}) [CommSemiring K] : (e0 K + e1 K) \otimes ₜ[K] (e0 K + e1 K) = e0 K \otimes ₜ[K] e0 K + e0 K \otimes ₜ[K] e1 K + e1 K \otimes ₜ[K] e0 K + e1 K \otimes ₜ[K] e1 K$$

The tensor `(e0+e1) ⊗ (e0+e1)` expands to the four basis tensors.

### `no_cloning`  [theorem]

**Statement.**

\texttt{no\_cloning}

$$(K : \mathrm{Type}) [Field K] : \neg \exists T : (Fin 2 \to K) \to _l [K] (Fin 2 \to K) \otimes [K] (Fin 2 \to K), \forall v, T v = v \otimes ₜ[K] v$$

**No-cloning.** No linear map `T : V → V⊗V` clones every vector.

