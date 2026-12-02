# BlockSpin
## Overview: M3 — the block-spin (coarse-graining) map

The second piece of the weak-coupling multiscale RG scaffolding. The block-spin map groups pairs of
fine links into a coarse link, and the key property is that it **preserves the total holonomy** — the
coarse field carries the same topological information as the fine field. This is the "decimation" step
that lets the multiscale RG integrate out the small-cell fluctuations while keeping the Wilson loop.

### `blockSpin`  [def]

**Statement.**

\texttt{blockSpin}

$$(U : \mathbb{N} \to G) (j : \mathbb{N}) : G$$

The block-spin (decimation) map: the coarse link `j` is the product of the two fine links `U (2j)` and `U (2j+1)`. This is the coarse-graining step of the multiscale RG.

### `blockSpin_preserves_holonomy`  [theorem]

**Statement.**

\texttt{blockSpin\_preserves\_holonomy}

$$(U : \mathbb{N} \to G) (n : \mathbb{N}) : (\prod i \in Finset.range (2 \cdot n), U i) = (\prod j \in Finset.range n, blockSpin U j)$$

**The block-spin preserves the total holonomy**: the product of `2n` fine links equals the product of `n` coarse links. The coarse field carries the same topological (holonomy) information.

### `blockSpin_lipschitz`  [theorem]

**Statement.**

\texttt{blockSpin\_lipschitz}

$${E : \mathrm{Type}} [SeminormedCommGroup E] (U V : \mathbb{N} \to E) (j : \mathbb{N}) : dist (blockSpin U j) (blockSpin V j) \le dist (U (2 \cdot j)) (V (2 \cdot j)) + dist (U (2 \cdot j + 1)) (V (2 \cdot j + 1))$$

**The block-spin map is 1-Lipschitz in the metric group** — the distance between two coarse links is bounded by the sum of the distances between the two fine links they are built from. This is the metric input that a contraction estimate for the decimation map starts from.

### `blockSpin_contracts_two`  [theorem]

**Statement.**

\texttt{blockSpin\_contracts\_two}

$${E : \mathrm{Type}} [SeminormedCommGroup E] (U V : \mathbb{N} \to E) (j : \mathbb{N}) (D : \mathbb{R}) (hU : dist (U (2 \cdot j)) (V (2 \cdot j)) \le D) (hV : dist (U (2 \cdot j + 1)) (V (2 \cdot j + 1)) \le D) : dist (blockSpin U j) (blockSpin V j) \le 2 \cdot D$$

**The block-spin contracts a uniform fine-field distance by `2`** — if the two fine links are each within `D` of each other, the coarse link is within `2D`. This is the coarse-graining contraction per step (the `2` is the number of links per block); the exponential `e^(−cβ)` rate is the further measure- concentration step, not this pointwise bound.

### `blockSpin_average_pos`  [theorem]

**Statement.**

\texttt{blockSpin\_average\_pos}

$$(\beta \theta _1 : \mathbb{R}) : 0 < \int \theta _2 in (0 : \mathbb{R})..\pi, \exp (\beta \cdot \cos (\theta _1 + \theta _2 )) \cdot (\sin \theta _2 )^2$$

**The block-spin RG average's weight is positive** — integrating the odd-link `θ₂` out of the single-plaquette weight `e^(β·cos(θ₁+θ₂))` (the `Re Tr U(2j)·U(2j+1) = cos(θ₁+θ₂)` torus diagonal) against the Weyl measure `sin²θ₂ dθ₂` stays strictly positive. This is the RG step's renormalised density — the block-spin average of `μ_β` is a genuine positive weight for every coupling.

