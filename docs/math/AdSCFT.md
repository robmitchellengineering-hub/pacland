# AdSCFT
## Overview: AdS/CFT — the symmetry dictionary (Job 3, piece 1)

The first kernel-checkable piece of the duality: the **Möbius group** `PSL(2,ℝ)` is simultaneously
the conformal symmetry of the boundary (the circle / real line) and the isometry group of the bulk
hyperbolic plane `H²`. This file starts that piece: the Möbius action of `SL(2,ℝ)` on the boundary,
the first object of the dictionary.

### `mobius`  [noncomputable def]

**Statement.**

\texttt{mobius}

$$(g : Matrix.SpecialLinearGroup (Fin 2) \mathbb{R}) (z : \mathbb{R}) : \mathbb{R}$$

The Möbius transformation of `z` by `g = [[a,b],[c,d]] ∈ SL(2,ℝ)`: `z ↦ (a z + b)/(c z + d)`. This is the conformal symmetry of the boundary — the CFT side of the AdS/CFT dictionary.

### `mobius_one`  [theorem]

**Statement.**

\texttt{mobius\_one}

$$(z : \mathbb{R}) : mobius (1 : Matrix.SpecialLinearGroup (Fin 2) \mathbb{R}) z = z$$

The composition of Möbius transformations matches matrix multiplication up to the group law — the Möbius transformations form a group (the boundary conformal group), which is the symmetry side of the dictionary matching the bulk isometry group of H².

