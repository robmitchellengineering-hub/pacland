# FareyTree
## Overview: The Farey tree — the corrected map of the binary tree into H²

The Stern-Brocot encoding (`SternBrocot.lean`) proves the tree's boundary is the **circle** (the
positive rationals ∪ {∞}), not the Cantor set — this is the fix for the binary-expansion angle's
`0.0111… = 0.1000…` collapse. This file defines the corresponding map: the tree maps to the upper
half-plane ℍ by the PSL(2,ℤ) **Möbius orbit** of `i` under the word `L`/`R` — the Farey
tessellation's dual graph. The full quasi-isometry `tree ≃ H²` is the **Švarc–Milnor lemma**
(PSL(2,ℤ) acts cocompactly on ℍ), cited here, not re-proven — like Weyl's FFT.

### `L`  [noncomputable def]

**Statement.**

\texttt{L}

$$(z : \mathbb{C}) : \mathbb{C}$$

The left mediant generator `L(z) = z/(z+1)`.

### `R`  [noncomputable def]

**Statement.**

\texttt{R}

$$(z : \mathbb{C}) : \mathbb{C}$$

The right mediant generator `R(z) = z + 1`.

### `gen`  [noncomputable def]

**Statement.**

\texttt{gen}

$$: Bool \to (\mathbb{C} \to \mathbb{C}) | false \Rightarrow L | true \Rightarrow R /-- The word action: the path's Möbius map, first bit applied first (foldl). -/ noncomputable def word : List Bool \to (\mathbb{C} \to \mathbb{C})$$

The generator of the path step: `false ↦ L`, `true ↦ R`.

### `word`  [noncomputable def]

**Statement.**

\texttt{word}

$$: List Bool \to (\mathbb{C} \to \mathbb{C})$$

The word action: the path's Möbius map, first bit applied first (foldl).

### `fareyPoint`  [noncomputable def]

**Statement.**

\texttt{fareyPoint}

$$(s : List Bool) : \mathbb{C}$$

The Farey point of a path: the orbit of `i` under the word.

### `fareyPoint_nil`  [theorem]

**Statement.**

\texttt{fareyPoint\_nil}

$$: fareyPoint [] = Complex.I$$

The base point is the root's image.

### `R_im`  [theorem]

**Statement.**

\texttt{R\_im}

$$(z : \mathbb{C}) : (Farey.R z).im = z.im$$

The generator `R` (z ↦ z+1) preserves the imaginary part, hence maps the upper half-plane to itself — the first ingredient for the Švarc–Milnor orbit map (the group must act on ℍ). Mathlib's `UpperHalfPlane.isometry_real_vadd` then gives that it is an isometry.

### `R_eq_add_one`  [theorem]

**Statement.**

\texttt{R\_eq\_add\_one}

$$(z : \mathbb{C}) : Farey.R z = z + 1$$

`R` is the real translation by 1 — the map that Mathlib's `isometry_real_vadd 1` knows is an isometry of the hyperbolic metric on the upper half-plane.

