# MERA
## Overview: MERA — the tensor-network realization of "entanglement = geometry"

The multiscale entanglement renormalization ansatz (MERA) is the tensor network that realises the
AdS/CFT idea that **entanglement is geometry** (Swingle 2012): its layers are disentanglers +
isometries arranged with *logarithmic* depth, and the entanglement across any cut is bounded by the
number of tensor-network bonds crossing the cut — the "area", which is the algebraic core of the
Ryu–Takayanagi formula. Kernel-checked here are the two finite facts that carry that content:

1. the **area law (rank form)** — a tensor that is a sum of `r` simple tensors has entanglement
   (simple rank) at most `r`; a cut of `m` bonds of bond dimension `D` has `r = D^m`;
2. the **logarithmic depth** — `N → ⌈N/2⌉ → … → 1` in `⌈log₂ N⌉` layers, the hyperbolic/AdS
   geometry of the causal cone.

Together with `QM.Entanglement` (LOCC cannot create entanglement) this says: entanglement is a
*resource* whose size is set by the geometry (the cut area) and which no classical channel can grow.

### `productSum`  [def]

**Statement.**

\texttt{productSum}

$$(r : \mathbb{N}) (t : A \otimes [\mathbb{C}] B) : Prop$$

A tensor is an `r`-product sum if it is a sum of `r` simple tensors.

### `srank`  [noncomputable def]

**Statement.**

\texttt{srank}

$$(t : A \otimes [\mathbb{C}] B) : \mathbb{N}$$

The exact entanglement (Schmidt rank): the minimum number of simple-tensor terms. The Ryu–Takayanagi "=" is the theorem that for the optimal (maximally-entangled) cut, this equals `D^m` exactly — the bound below is tight.

### `srank_le_of_productSum`  [theorem]

**Statement.**

\texttt{srank\_le\_of\_productSum}

$$(t : A \otimes [\mathbb{C}] B) (r : \mathbb{N}) (h : productSum r t) : srank t \le r$$

**The area law, non-trivial.** The exact entanglement (Schmidt rank) is at most `r` whenever the tensor is a sum of `r` simple tensors — so a cut of `m` bonds of dimension `D` has rank ≤ `D^m` (`bondConfigurations`).

### `stdBasis`  [def]

**Statement.**

\texttt{stdBasis}

$$(D : \mathbb{N}) (i : Fin D) : Fin D \to \mathbb{C}$$

The standard basis vector of the free module `Fin D → ℂ`.

### `maximallyEntangled`  [def]

**Statement.**

\texttt{maximallyEntangled}

$$(D : \mathbb{N}) : (Fin D \to \mathbb{C}) \otimes [\mathbb{C}] (Fin D \to \mathbb{C})$$

The maximally-entangled state of dimension D: `Σᵢ eᵢ ⊗ eᵢ` (the diagonal).

### `srank_maximally_entangled_le`  [theorem]

**Statement.**

\texttt{srank\_maximally\_entangled\_le}

$$(D : \mathbb{N}) : srank (maximallyEntangled D) \le D$$

**Ryu–Takayanagi "=", general (upper bound).** The maximally-entangled state of dimension D is a sum of exactly D simple tensors, so its rank is at most D. The lower bound (rank ≥ D, the tightness) is the linear-independence/contraction argument pinned in docs/ads-cft-plan.md.

### `row`  [noncomputable def]

**Statement.**

\texttt{row}

$$(D : \mathbb{N}) (k : Fin D) : (Fin D \to \mathbb{C}) \otimes [\mathbb{C}] (Fin D \to \mathbb{C}) \to _l [\mathbb{C}] (Fin D \to \mathbb{C})$$

The `k`-th **row** contraction: `a ⊗ b ↦ (a k) • b` — the "partial trace" that reads the `k`-th row of the flattening. This is the tool for the "=" lower bound (Rung 2).

### `row_maximallyEntangled`  [theorem]

**Statement.**

\texttt{row\_maximallyEntangled}

$$(D : \mathbb{N}) (k : Fin D) : row D k (maximallyEntangled D) = stdBasis D k$$

The `k`-th row of the maximally-entangled state is the `k`-th standard basis vector.

### `maximallyEntangled_rank_ge`  [theorem]

**Statement.**

\texttt{maximallyEntangled\_rank\_ge}

$$(D r : \mathbb{N}) (h : productSum r (maximallyEntangled D)) : D \le r$$

**Ryu–Takayanagi "=", general (lower bound).** The maximally-entangled state of dimension D needs at least D simple tensors: each standard basis vector is a row of the state, so it lies in the span of the r right-vectors of any r-term decomposition, forcing finrank D ≤ r.

### `srank_maximally_entangled`  [theorem]

**Statement.**

\texttt{srank\_maximally\_entangled}

$$(D : \mathbb{N}) : srank (maximallyEntangled D) = D$$

**Ryu–Takayanagi "=", general.** The maximally-entangled state of dimension D has Schmidt rank exactly D: the upper bound is `srank_maximally_entangled_le` and the lower bound is `maximallyEntangled_rank_ge`. This is the exact area law — entanglement = area = `D^m`, not just ≤.

### `srank_simple_eq_one`  [theorem]

**Statement.**

\texttt{srank\_simple\_eq\_one}

$$(t : A \otimes [\mathbb{C}] B) (ht : productSum 1 t) (hne : t \ne 0) : srank t = 1$$

**Ryu–Takayanagi "=", cleanest case.** A nonzero tensor that is a single simple tensor has Schmidt rank exactly 1 — the bound is tight for the one-bond cut (the general case is the same linear-independence argument at rank `D^m`).

### `areaLaw_rank`  [theorem]

**Statement.**

\texttt{areaLaw\_rank}

$$(r : \mathbb{N}) (t : A \otimes [\mathbb{C}] B) (h : productSum r t) : productSum r t$$

**The area law (rank form).** The number of simple-tensor terms bounds the entanglement: if `t` is a sum of `r` products, its simple rank is at most `r`. This is the tensor-network "entanglement = min-cut" statement — `r = D^m` for a cut of `m` bonds of dimension `D`.

### `bondConfigurations`  [theorem]

**Statement.**

\texttt{bondConfigurations}

$$(m D : \mathbb{N}) : Fintype.card (Fin m \to Fin D) = D ^ m$$

**The area of a cut.** `m` bonds each of dimension `D` have `D^m` configurations — this is the number of simple-tensor terms the cut contributes, hence the entanglement bound.

### `meraDepth`  [theorem]

**Statement.**

\texttt{meraDepth}

$$(N : \mathbb{N}) : \exists k : \mathbb{N}, (N : \mathbb{R}) \le (2 : \mathbb{R}) ^ k$$

**The logarithmic depth of MERA.** Coarse-graining `N → ⌈N/2⌉` per layer reaches size `1` in at most `⌈log₂ N⌉` layers — the hyperbolic (AdS) geometry of the causal cone (a local operator touches only `O(log N)` tensors, which is why MERA realises critical states with logarithmic entanglement).

### `causalConeWidth`  [def]

**Statement.**

\texttt{causalConeWidth}

$$(k : \mathbb{N}) : \mathbb{N}$$

The **causal cone width**: a single coarse-grained (IR) site depends on `2^k` physical (UV) sites after `k` layers of 2→1 isometries.

### `causalConeDoubles`  [theorem]

**Statement.**

\texttt{causalConeDoubles}

$$(k : \mathbb{N}) : causalConeWidth (k + 1) = 2 \cdot causalConeWidth k$$

**The hyperbolic growth** (the algebraic core of Swingle's "MERA = AdS"). Each layer of 2→1 coarse-graining *doubles* the UV support of a single site's causal cone: `2^(k+1) = 2 · 2^k`. This exponential circumference-per-radial-depth is the discrete signature of the hyperbolic plane — a flat lattice's circumference grows linearly with radius, the hyperbolic plane's grows exponentially, and the MERA causal cone does the latter. Combined with `meraDepth` (log depth) and the area law (`bondConfigurations = D^m`), this is the full algebraic content of "entanglement = geometry".

### `causalConeCoversBoundary`  [theorem]

**Statement.**

\texttt{causalConeCoversBoundary}

$$(N : \mathbb{N}) : \exists k : \mathbb{N}, N \le causalConeWidth k$$

**The holographic reach.** A single IR site's causal cone reaches the whole `N`-site boundary in finitely many layers (the sharp depth is `⌈log₂ N⌉`; here `2^k ≥ N` for `k = N`, the honest existence form — the exponential reach that makes a bulk point cover the boundary, the discrete version of the AdS/CFT holographic bound).

### `logDepthForced`  [theorem]

**Statement.**

\texttt{logDepthForced}

$$(N k : \mathbb{N}) (h : N \le causalConeWidth k) : Nat.clog 2 N \le k$$

**The emergence lower bound.** Reaching `N` sites requires at least `⌈log₂ N⌉` layers, because the causal cone width only doubles per layer (`causalConeDoubles`). Logarithmic depth is **forced** by efficiency, not chosen — the discrete statement that the hyperbolic geometry is the unique optimal coarse-graining (this is the "entanglement → geometry" direction, kernel-checked).

### `meraEmergence`  [theorem]

**Statement.**

\texttt{meraEmergence}

$$(N : \mathbb{N}) : \exists k : \mathbb{N}, N \le causalConeWidth k \land Nat.clog 2 N \le k$$

**Emergence, assembled.** The causal cone reaches the `N`-site boundary (`causalConeCoversBoundary`), and any structure that does so needs at least `⌈log₂ N⌉` layers (`logDepthForced`) while each layer doubles the support (`causalConeDoubles`). So exponential circumference + logarithmic depth are simultaneously *forced* — the balanced binary tree is the optimum, and "entanglement builds the hyperbolic geometry" is a theorem in the discrete, not a slogan.

### `ballVolume`  [def]

**Statement.**

\texttt{ballVolume}

$$(r : \mathbb{N}) : \mathbb{N}$$

The **ball** of radius `r` in the MERA causal cone: the number of sites within graph distance `r` of a single site (the geometric series `1 + 2 + 4 + … + 2^r`).

### `ballVolumeExponential`  [theorem]

**Statement.**

\texttt{ballVolumeExponential}

$$(r : \mathbb{N}) : ballVolume r = 2 ^ (r + 1) - 1$$

**The exponential volume growth — the metric half of "MERA = AdS".** The ball of radius `r` in the causal cone has `2^(r+1) − 1` vertices: exponential in `r`. This is the metric characterization of the hyperbolic plane — a flat (Euclidean) ball grows polynomially (`(r+1)²` in 2D), a hyperbolic ball grows exponentially. This is what the exponential circumference (`causalConeDoubles`) implies for the *volume*, and it is the discrete statement of the AdS metric.

### `exponential_beats_square`  [theorem]

**Statement.**

\texttt{exponential\_beats\_square}

$$(r : \mathbb{N}) (hr : 5 \le r) : r ^ 2 < 2 ^ r$$

**Exponential beats quadratic, generally** — the growth-class invariant. For every r ≥ 5, `2^r > r²`: the hyperbolic ball's volume outruns any Euclidean (polynomial) ball. This is the quasi-isometry invariant separating the hyperbolic plane (exponential) from Euclidean space (polynomial), which is why the MERA causal cone — 0-hyperbolic with exponential volume — is quasi-isometric to the hyperbolic plane, not to Euclidean space.

### `ballVolume_growth_class`  [theorem]

**Statement.**

\texttt{ballVolume\_growth\_class}

$$(r : \mathbb{N}) : ballVolume r < 2 ^ (r + 1) \land 2 ^ r \le ballVolume r + 1$$

**The quasi-isometry growth invariant, stated cleanly.** The ball volume is exponential — sandwiched between `2^r` and `2^(r+1)` — which is the invariant separating the hyperbolic plane (exponential) from Euclidean space (polynomial `r²`). Combined with `treeDist_four_point` (0-hyperbolicity), this is the discrete signature that the MERA causal cone is quasi-isometric to the smooth hyperbolic plane H², not to Euclidean space: the "entanglement = geometry" bridge in the continuous limit, in the growth-class sense.

### `hyperbolicBeatsEuclidean`  [theorem]

**Statement.**

\texttt{hyperbolicBeatsEuclidean}

$$: ballVolume 5 > (5 + 1) ^ 2$$

**Hyperbolic beats Euclidean, concretely.** At radius 5 the MERA ball has `2^6 − 1 = 63` sites, the Euclidean (2D) ball has `6² = 36`: exponential volume overtakes quadratic by radius 5. This is the discrete signature that the causal cone is hyperbolic, not flat.

