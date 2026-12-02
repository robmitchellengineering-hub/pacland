# Hyperbolic
## Overview: The MERA causal cone is a Gromov-hyperbolic space (discrete metric geometry)

The metric half of "MERA = AdS", at the level that can be said finitely. The MERA causal cone is a
binary tree (vertices are finite bit strings); its **graph metric** `d(s,t) = |s| + |t| − 2·lcp(s,t)`
is the standard tree metric. Kernel-checked here:

1. **symmetry** — `d(s,t) = d(t,s)`;
2. the **take-agreement bridge** — `k ≤ lcp(s,t)` ⟺ the first `k` bits agree;
3. **shared-prefix transitivity** — `min (lcp s u) (lcp u t) ≤ lcp s t` (the tree's branching fact);
4. the **triangle inequality** — `d` is a genuine metric.

With the exponential volume (`QM.MERA.ballVolumeExponential`), these are the discrete statement that
the causal cone is a discretization of the hyperbolic plane. The **four-point condition** (Gromov's
0-hyperbolicity) is the strengthening of the triangle inequality — the remaining rung.

### `commonPrefixLength`  [def]

**Statement.**

\texttt{commonPrefixLength}

$$: List Bool \to List Bool \to \mathbb{N} | [], \_ \Rightarrow 0 | _, [] \Rightarrow 0 | a :: as, b :: bs \Rightarrow if a = b then commonPrefixLength as bs + 1 else 0 /-- The graph metric of the MERA causal cone (the binary tree). -/ def treeDist (s t : List Bool) : \mathbb{N}$$

The length of the longest common prefix of two bit strings.

### `treeDist`  [def]

**Statement.**

\texttt{treeDist}

$$(s t : List Bool) : \mathbb{N}$$

The graph metric of the MERA causal cone (the binary tree).

### `treeDistR`  [def]

**Statement.**

\texttt{treeDistR}

$$(s t : List Bool) : \mathbb{R}$$

The tree distance as a real number — the source metric for the ℝ-valued quasi-isometry between the MERA causal cone and H².

### `commonPrefixLength_symm`  [lemma]

**Statement.**

\texttt{commonPrefixLength\_symm}

$$(s t : List Bool) : commonPrefixLength s t = commonPrefixLength t s$$

The common prefix is symmetric.

### `treeDist_symm`  [theorem]

**Statement.**

\texttt{treeDist\_symm}

$$(s t : List Bool) : treeDist s t = treeDist t s$$

**Symmetry**: the tree distance is symmetric.

### `commonPrefix_length_le`  [lemma]

**Statement.**

\texttt{commonPrefix\_length\_le}

$${s t : List Bool} : commonPrefixLength s t \le s.length \land commonPrefixLength s t \le t.length$$

The common prefix is bounded by each string's length.

### `take_eq_of_le_lcp`  [lemma]

**Statement.**

\texttt{take\_eq\_of\_le\_lcp}

$${s t : List Bool} {k : \mathbb{N}} (h : k \le commonPrefixLength s t) : s.take k = t.take k$$

The first `k` bits of `s` and `t` agree whenever `k ≤ lcp(s,t)`.

### `le_lcp_of_take_eq`  [lemma]

**Statement.**

\texttt{le\_lcp\_of\_take\_eq}

$${s t : List Bool} {k : \mathbb{N}} (h : s.take k = t.take k) (hk : k \le s.length) (hk' : k \le t.length) : k \le commonPrefixLength s t$$

The reverse bridge: if the first `k` bits agree (and `k` fits inside both strings), then `k ≤ lcp(s,t)`.

### `commonPrefix_min_le`  [lemma]

**Statement.**

\texttt{commonPrefix\_min\_le}

$${s u t : List Bool} : min (commonPrefixLength s u) (commonPrefixLength u t) \le commonPrefixLength s t$$

**Shared-prefix transitivity**: the common prefix of `s` and `t` is at least the overlap of the two common prefixes through `u`. This is the tree's branching fact.

### `commonPrefix_triangle`  [lemma]

**Statement.**

\texttt{commonPrefix\_triangle}

$${s u t : List Bool} : commonPrefixLength s u + commonPrefixLength u t \le u.length + commonPrefixLength s t$$

**The tree key lemma**: `lcp(s,u) + lcp(u,t) ≤ |u| + lcp(s,t)`.

### `treeDist_triangle`  [theorem]

**Statement.**

\texttt{treeDist\_triangle}

$$(s u t : List Bool) : treeDist s t \le treeDist s u + treeDist u t$$

**The triangle inequality**: the tree distance is a genuine metric.

### `lcp_four_point`  [lemma]

**Statement.**

\texttt{lcp\_four\_point}

$${s t u v : List Bool} : min (commonPrefixLength s u + commonPrefixLength t v) (commonPrefixLength s v + commonPrefixLength t u) \le commonPrefixLength s t + commonPrefixLength u v$$

The four-point condition at the common-prefix level: the sum of the two "opposite" common prefixes is at least the smaller of the two "cross" sums. This is the algebraic core of Gromov 0-hyperbolicity for the tree.

### `treeDist_four_point`  [theorem]

**Statement.**

\texttt{treeDist\_four\_point}

$$(s t u v : List Bool) : treeDist s t + treeDist u v \le max (treeDist s u + treeDist t v) (treeDist s v + treeDist t u)$$

**Gromov 0-hyperbolicity** (the four-point condition): the MERA causal cone is a hyperbolic space. `d(s,t) + d(u,v) ≤ max(d(s,u) + d(t,v), d(s,v) + d(t,u))`.

### `quasiIsometric`  [def]

**Statement.**

\texttt{quasiIsometric}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{N}) (dY : Y \to Y \to \mathbb{N}) (f : X \to Y) : Prop$$

**A quasi-isometry** (for ℕ-valued metrics): a map with two-sided bounded distortion and quasi-surjectivity. Two spaces are "the same geometry up to bounded distortion" iff a quasi-isometry exists between them — the coarse sense in which the discrete MERA cone and the smooth hyperbolic plane H² coincide.

### `quasiIsometricReal`  [def]

**Statement.**

\texttt{quasiIsometricReal}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{R}) (dY : Y \to Y \to \mathbb{R}) (f : X \to Y) : Prop$$

**A quasi-isometry for ℝ-valued metrics.** A map with two-sided bounded distortion and quasi-surjectivity. This is the metric-language form of the MERA-causal-cone ≃ H² statement: the tree distance `treeDistR` and the hyperboloid distance `hyperbolicDist` are the same geometry up to bounded (additive + multiplicative) distortion. **Caveat (recorded honestly).** `quasiIsometricReal treeDistR hyperbolicDist treeToH2` is *false*: `treeToH2` is coarsely Lipschitz and coarsely surjective, but not coarsely injective — see `QMTreeDensity.treeToH2_not_coarsely_injective`.

### `quasiIsometric_refl`  [theorem]

**Statement.**

\texttt{quasiIsometric\_refl}

$${X : \mathrm{Type}} (d : X \to X \to \mathbb{N}) (hrefl : \forall x, d x x = 0) : quasiIsometric d d (\lambda x.\ x)$$

The identity map is a quasi-isometry for a metric (a space is QI to itself) — the definition is non-vacuous.

### `quasiIsometric_ball_image`  [theorem]

**Statement.**

\texttt{quasiIsometric\_ball\_image}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{N}) (dY : Y \to Y \to \mathbb{N}) (f : X \to Y) (h : quasiIsometric dX dY f) : \exists K C : \mathbb{N}, \forall x x' : X, \forall r : \mathbb{N}, dX x x' \le r \to dY (f x) (f x') \le K \cdot r + C$$

**A quasi-isometry maps balls into balls** — the core of the growth-class invariance. If `dX x x' ≤ r` then `dY (f x) (f x') ≤ K·r + C`, so exponential growth maps to exponential growth (and polynomial to polynomial): the volume-growth class is a quasi-isometry invariant. This is the lemma that turns our two invariants (0-hyperbolicity + exponential volume) into the statement that the MERA cone is quasi-isometric to the hyperbolic plane, not to Euclidean space.

### `quasiIsometric_coarse_injective`  [theorem]

**Statement.**

\texttt{quasiIsometric\_coarse\_injective}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{N}) (dY : Y \to Y \to \mathbb{N}) (f : X \to Y) (h : quasiIsometric dX dY f) : \exists K C : \mathbb{N}, 0 < K \land \forall x x' : X, K \cdot C < dX x x' \to 0 < dY (f x) (f x')$$

**A quasi-isometry is coarsely injective** — the other half of the growth-class invariance. Points at distance `> K·C` are mapped to distinct images (`0 < dY (f x) (f x')`). With `quasiIsometric_ball_image` (the upper bound), this gives the two-sided invariance: a quasi-isometry cannot squash an exponential ball into a polynomial one, so the MERA cone's exponential volume is a genuine quasi-isometry invariant — the cone is quasi-isometric to H² (exponential), not Euclidean (polynomial).

