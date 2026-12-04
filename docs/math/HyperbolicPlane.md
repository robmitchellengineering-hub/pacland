# HyperbolicPlane
## Overview: The hyperbolic plane H² — the hyperboloid model

The target space for the "entanglement = geometry" bridge: the smooth hyperbolic plane, the
hyperboloid `-t² + x² + y² = -1` (upper sheet), with the Minkowski inner product and the hyperbolic
distance `d(p,q) = arcosh(−⟨p,q⟩_M)`. The MERA causal cone is quasi-isometric to this — the discrete
side (0-hyperbolicity `treeDist_four_point` + exponential volume `ballVolume_growth_class`) and the
growth-class invariance (`quasiIsometric_ball_image` + `quasiIsometric_coarse_injective`) are the
proof that the cone and H² are the same geometry up to bounded distortion.

### `Hyperboloid`  [def]

**Statement.**

\texttt{Hyperboloid}

$$: Type$$

The hyperboloid model of H²: points `(t, x, y)` on the upper sheet of `-t² + x² + y² = -1`.

### `minkowski`  [def]

**Statement.**

\texttt{minkowski}

$$(p q : \mathbb{R} \times \mathbb{R} \times \mathbb{R}) : \mathbb{R}$$

The Minkowski inner product `⟨p, q⟩_M = -t_p t_q + x_p x_q + y_p y_q`.

### `hyperbolicDist`  [noncomputable def]

**Statement.**

\texttt{hyperbolicDist}

$$(p q : Hyperboloid) : \mathbb{R}$$

The hyperbolic distance on the hyperboloid model: `d(p, q) = arcosh(−⟨p, q⟩_M)`.

### `pathAngle`  [noncomputable def]

**Statement.**

\texttt{pathAngle}

$$: List Bool \to \mathbb{R} | [] \Rightarrow 0 | b :: t \Rightarrow (if b then (1 : \mathbb{R}) else 0) / 2 + pathAngle t / 2 /-- \cdot \cdot The quasi-isometry map \cdot \cdot (Rung 1). A tree vertex `s` maps to a hyperboloid point at hyperbolic distance `|s|` from the base `(1,0,0)` and angle `pathAngle s` — the exponential/horocyclic embedding of the tree into H^2 . This is the map the QI inequalities (Rung 1's "done when") are about. -/ noncomputable def treeToH2 (s : List Bool) : Hyperboloid$$

The angle of a tree path — its binary expansion in `[0,1)`, computed recursively.

### `treeToH2`  [noncomputable def]

**Statement.**

\texttt{treeToH2}

$$(s : List Bool) : Hyperboloid$$

**The quasi-isometry map** (Rung 1). A tree vertex `s` maps to a hyperboloid point at hyperbolic distance `|s|` from the base `(1,0,0)` and angle `pathAngle s` — the exponential/horocyclic embedding of the tree into H². This is the map the QI inequalities (Rung 1's "done when") are about.

### `treeToH2_depth`  [theorem]

**Statement.**

\texttt{treeToH2\_depth}

$$(s : List Bool) : hyperbolicDist (treeToH2 []) (treeToH2 s) = (\log 2) \cdot (s.length : \mathbb{R})$$

**The map is radially isometric** (the first QI inequality's core). The hyperbolic distance from the root to a vertex is exactly its depth `|s|` — the map encodes the tree's radial coordinate as the hyperbolic distance from the base point.

### `treeToH2_depth_inj`  [theorem]

**Statement.**

\texttt{treeToH2\_depth\_inj}

$$(s t : List Bool) (h : s.length \ne t.length) : treeToH2 s \ne treeToH2 t$$

**The map is injective in depth.** Vertices at different depths map to different hyperboloid points — the radial coordinate (proven isometric by `treeToH2_depth`) separates them. This is the "coarse injectivity in the radial direction" the quasi-isometry needs.

### `pathAngle_nonneg`  [theorem]

**Statement.**

\texttt{pathAngle\_nonneg}

$$(s : List Bool) : 0 \le pathAngle s$$

The angle of any tree path is nonnegative.

### `pathAngle_lt_one`  [theorem]

**Statement.**

\texttt{pathAngle\_lt\_one}

$$(s : List Bool) : pathAngle s < 1$$

The angle of any tree path is strictly less than 1 — the binary expansion never wraps.

### `pathAngle_inj`  [theorem]

**Statement.**

\texttt{pathAngle\_inj}

$${s t : List Bool} (h : pathAngle s = pathAngle t) (hl : s.length = t.length) : s = t$$

**Coarse injectivity, angular.** Two tree paths of the same depth have the same angle only if they are the same path — distinct branches map to distinct angles.

### `minkowski_treeToH2`  [theorem]

**Statement.**

\texttt{minkowski\_treeToH2}

$$(s t : List Bool) : minkowski (treeToH2 s).1 (treeToH2 t).1 = -(\cosh ((\log 2) \cdot (s.length : \mathbb{R}))) \cdot \cosh ((\log 2) \cdot (t.length : \mathbb{R})) + (\sinh ((\log 2) \cdot (s.length : \mathbb{R}))) \cdot \sinh ((\log 2) \cdot (t.length : \mathbb{R})) \cdot \cos (2 \cdot \pi \cdot (pathAngle s - pathAngle t))$$

The Minkowski product of two tree images: `-cosh r₁ cosh r₂ + sinh r₁ sinh r₂ cos(θs - θt)`.

### `hyperbolicDist_le_add`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_le\_add}

$$(s t : List Bool) : hyperbolicDist (treeToH2 s) (treeToH2 t) \le (\log 2) \cdot ((s.length : \mathbb{R}) + (t.length : \mathbb{R}))$$

**The diameter bound** (the upper half of the QI distortion): the hyperbolic distance between two tree images is at most the sum of their depths — the coarse `hyperbolicDist ≤ |s| + |t|` bound.

### `pathAngle_append_false`  [theorem]

**Statement.**

\texttt{pathAngle\_append\_false}

$$(p : List Bool) : pathAngle (p ++ [false]) = pathAngle p$$

Appending a `false` bit does not change the angle — the trailing zero has weight 0.

### `hyperbolicDist_falseChild`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_falseChild}

$$(p : List Bool) : hyperbolicDist (treeToH2 (p ++ [false])) (treeToH2 p) = \log 2$$

**The false-child edge is purely radial** — a parent and its `false`-child (same angle) are at exactly `ln 2` hyperbolic distance. This is the *edge lower bound* of the quasi-isometry: each tree edge maps to a segment of length at least `ln 2`, so the map cannot collapse the tree.

### `hyperbolicDist_ge_radial`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_ge\_radial}

$$(s t : List Bool) (h : t.length \le s.length) : (\log 2) \cdot ((s.length : \mathbb{R}) - (t.length : \mathbb{R})) \le hyperbolicDist (treeToH2 s) (treeToH2 t)$$

**The radial lower bound.** The hyperbolic distance between two tree images is at least the radial difference `ln2 · (|s| − |t|)` (when `|s| ≥ |t|`) — the angular part can only *add* distance. For a parent–child edge this gives `≥ ln 2`, the coarse-injectivity core of the quasi-isometry.

### `sinh_le_exp`  [theorem]

**Statement.**

\texttt{sinh\_le\_exp}

$${r : \mathbb{R}} (hr : 0 \le r) : \sinh r \le \exp r$$

`sinh r ≤ exp r` for `r ≥ 0`.

### `one_sub_cos_le_sq_div_two`  [theorem]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq\_div\_two}

$${x : \mathbb{R}} (hx : 0 \le x) : 1 - \cos x \le \frac{x ^ 2}{2}$$

`1 - cos x ≤ x²/2` for `x ≥ 0`.

### `pathAngle_append_true`  [theorem]

**Statement.**

\texttt{pathAngle\_append\_true}

$$(p : List Bool) : pathAngle (p ++ [true]) = \frac{pathAngle p + (1 : \mathbb{R})}{2 ^ (p.length + 1)}$$

Appending a `true` bit adds `1/2^(|p|+1)` to the angle — the true-child's angular swing.

### `sinh_ln2_mul_le_two_pow`  [theorem]

**Statement.**

\texttt{sinh\_ln2\_mul\_le\_two\_pow}

$$(d : \mathbb{N}) : \sinh (\log 2 \cdot (d : \mathbb{R})) \le (2 : \mathbb{R}) ^ d$$

`sinh(ln2 · d) ≤ 2^d` — the radial coordinate is bounded by the tree's exponential growth.

### `pathAngle_append_sub`  [theorem]

**Statement.**

\texttt{pathAngle\_append\_sub}

$$(p : List Bool) (b : Bool) : pathAngle (p ++ [b]) - pathAngle p = \frac{(if b then (1 : \mathbb{R}) else 0)}{2 ^ (p ++ [b]).length}$$

The angle difference of a parent–child step: `b · 1/2^(|p|+1)`.

### `hyperbolicDist_edge_le`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_edge\_le}

$$(p : List Bool) (b : Bool) : hyperbolicDist (treeToH2 (p ++ [b])) (treeToH2 p) \le Real.arcosh (\cosh (\log 2) + 2 \cdot \pi ^ 2)$$

**The edge upper bound** of the quasi-isometry: a parent–child edge maps to a segment of hyperbolic length at most `arcosh(cosh(ln 2) + 2π²)`. The radial piece is exactly `ln 2` (the `cosh` difference of the two radii), and the angular swing of a single bit contributes at most `2π²`. Together with `hyperbolicDist_falseChild` this bounds the distortion of one tree edge.

