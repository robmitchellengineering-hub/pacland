# TreeDensity
## Overview: Quasi-surjectivity of the tree-to-H² map (the density half of the quasi-isometry)

Proves the *quasi-surjectivity* rung: every hyperboloid point is within a bounded hyperbolic distance
of the tree's image.

The hyperboloid model (`Hyperboloid`, `minkowski`, `hyperbolicDist`, `pathAngle`, `treeToH2`) is
imported from `PaclandProof.QM.HyperbolicPlane` (namespace `QM`, `open QM` below) — this file no
longer carries a private copy. The argument is dyadic density. A point
`(cosh r, sinh r · cos θ, sinh r · sin θ)` is approximated by a vertex at depth `d` with
`ln 2 · d ≈ r` (radial error ≤ `ln 2`) and angle `2π · k/2^d ≈ θ` (angular error ≤ `2π/2^d`, since
dyadic rationals are dense in `[0, 1)`). The hyperbolic distance then satisfies
`d ≤ arcosh(cosh(ln 2) + 4π²)`, a constant. The proof uses the parametrisation of the hyperboloid via
`Complex.arg`, the `ℕ`-floor density lemmas, and the identity
`cosh r cosh r' − sinh r sinh r' cos Δ = cosh(r − r') + sinh r sinh r' (1 − cos Δ)`.

### `h2point`  [noncomputable def]

**Statement.**

\texttt{h2point}

$$(r \theta : \mathbb{R}) : Hyperboloid$$

A hyperboloid point in `(r, θ)` coordinates — `(cosh r, sinh r · cos θ, sinh r · sin θ)`.

### `treeToH2_eq_h2point`  [lemma]

**Statement.**

\texttt{treeToH2\_eq\_h2point}

$$(s : List Bool) : treeToH2 s = h2point ((\log 2) \cdot (s.length : \mathbb{R})) (2 \cdot \pi \cdot pathAngle s)$$

`treeToH2 s` is exactly `h2point (ln 2 · |s|) (2π · pathAngle s)`.

### `hyperbolicDist_h2point`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_h2point}

$$(r r' \theta \theta ' : \mathbb{R}) : hyperbolicDist (h2point r \theta ) (h2point r' \theta ') = Real.arcosh (\cosh r \cdot \cosh r' - \sinh r \cdot \sinh r' \cdot \cos (\theta - \theta '))$$

The hyperbolic distance between two `(r, θ)`-coordinates: `arcosh(cosh r cosh r' − sinh r sinh r' cos(θ − θ'))`.

### `hyperbolicDist_comm`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_comm}

$$(p q : Hyperboloid) : hyperbolicDist p q = hyperbolicDist q p$$

The hyperbolic distance is symmetric (the Minkowski product is).

### `hyperboloid_param`  [lemma]

**Statement.**

\texttt{hyperboloid\_param}

$$(p : Hyperboloid) : \exists r \theta , 0 \le r \land \theta \in Set.Ico 0 (2 \cdot \pi) \land p.1.1 = \cosh r \land p.1.2.1 = \sinh r \cdot \cos \theta \land p.1.2.2 = \sinh r \cdot \sin \theta$$

**Parametrisation.** Every hyperboloid point is `(cosh r, sinh r · cos θ, sinh r · sin θ)` for a radius `r ≥ 0` and an angle `θ ∈ [0, 2π)`. The angle is `Complex.arg` of `x + y·I` (reduced into `[0, 2π)`), the radius is `arcosh t`.

### `exp_ln2_mul_eq_two_pow`  [lemma]

**Statement.**

\texttt{exp\_ln2\_mul\_eq\_two\_pow}

$$(d : \mathbb{N}) : \exp ((\log 2) \cdot (d : \mathbb{R})) = (2 : \mathbb{R}) ^ d$$

`exp (ln 2 · d) = 2^d`.

### `one_sub_cos_le_sq_div_two_general`  [lemma]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq\_div\_two\_general}

$$(x : \mathbb{R}) : 1 - \cos x \le \frac{x ^ 2}{2}$$

`1 - cos x ≤ x²/2` for all real `x`.

### `radial_approx`  [lemma]

**Statement.**

\texttt{radial\_approx}

$$(r : \mathbb{R}) (hr : 0 \le r) : \exists d : \mathbb{N}, |r - (\log 2) \cdot (d : \mathbb{R})| \le \log 2$$

**Radial density.** Every radius `r ≥ 0` is within `ln 2` of some `ln 2 · d`.

### `dyadic_approx`  [lemma]

**Statement.**

\texttt{dyadic\_approx}

$$(x : \mathbb{R}) (hx0 : 0 \le x) (hx1 : x < 1) (d : \mathbb{N}) : \exists k : \mathbb{N}, k < 2 ^ d \land \frac{|x - (k : \mathbb{R})}{(2 ^ d : \mathbb{R})|} \le \frac{1}{(2 ^ d : \mathbb{R})}$$

**Dyadic density in angle.** For `x ∈ [0, 1)` and any depth `d`, some `k < 2^d` has `|x - k/2^d| ≤ 1/2^d`.

### `dyadicBits`  [def]

**Statement.**

\texttt{dyadicBits}

$$: \mathbb{N} \to \mathbb{N} \to List Bool | 0, \_ \Rightarrow [] | d + 1, k \Rightarrow decide (k / 2 ^ d = 1) :: dyadicBits d (k \% 2 ^ d) lemma dyadicBits_length (d k : \mathbb{N}) : (dyadicBits d k).length = d$$

The length-`d` binary expansion of `k` (most-significant bit first), so that `pathAngle (dyadicBits d k) = k / 2^d` when `k < 2^d`.

### `dyadicBits_exists`  [lemma]

**Statement.**

\texttt{dyadicBits\_exists}

$$(d k : \mathbb{N}) (hk : k < 2 ^ d) : \exists s : List Bool, s.length = d \land pathAngle s = \frac{(k : \mathbb{R})}{(2 ^ d : \mathbb{R})}$$

Every `k < 2^d` is realised as the angle of a length-`d` tree path.

### `hyperbolicDist_bound_of_approx`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_bound\_of\_approx}

$$(r \theta \theta ' : \mathbb{R}) (d : \mathbb{N}) (hr : 0 \le r) (hrdiff : |r - (\log 2) \cdot (d : \mathbb{R})| \le \log 2) (hthdiff : |\theta - \theta '| \le 2 \cdot \pi / (2 ^ d : \mathbb{R})) : hyperbolicDist (h2point r \theta ) (h2point ((\log 2) \cdot (d : \mathbb{R})) \theta ') \le Real.arcosh (\cosh (\log 2) + 4 \cdot \pi ^ 2)$$

**The distance bound from coordinate approximation.** If a point `(r, θ)` is radially within `ln 2` of `(ln 2 · d, θ')` and angularly within `2π/2^d`, then its hyperbolic distance to `(ln 2 · d, θ')` is at most the constant `arcosh(cosh(ln 2) + 4π²)`.

### `treeToH2_quasiSurjective`  [theorem]

**Statement.**

\texttt{treeToH2\_quasiSurjective}

$$: \exists R : \mathbb{R}, \forall p : Hyperboloid, \exists s : List Bool, hyperbolicDist (treeToH2 s) p \le R$$

**Quasi-surjectivity.** Every hyperboloid point is within the constant `arcosh(cosh(ln 2) + 4π²)` of the tree's image.

### `edgeBound`  [noncomputable def]

**Statement.**

\texttt{edgeBound}

$$: \mathbb{R}$$

The edge upper-bound constant of the tree→H² embedding: `arcosh(cosh(ln 2) + 2π²)` — the largest hyperbolic length of a single parent–child edge (`hyperbolicDist_edge_le`).

### `hyperbolicDist_self`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_self}

$$(p : Hyperboloid) : hyperbolicDist p p = 0$$

The hyperbolic distance from a point to itself is zero.

### `treeToH2_append_dist_le`  [lemma]

**Statement.**

\texttt{treeToH2\_append\_dist\_le}

$$(s r : List Bool) : hyperbolicDist (treeToH2 (s ++ r)) (treeToH2 s) \le edgeBound \cdot (r.length : \mathbb{R})$$

**Edge-chain upper bound.** Appending a suffix `r` to a tree path moves its image by at most `edgeBound` per appended bit: the hyperbolic distance from `treeToH2 s` to `treeToH2 (s ++ r)` is at most `edgeBound · r.length`. This is the chaining lemma behind the coarse-Lipschitz (upper) half of the quasi-isometry.

### `hyperbolicDist_le_edge_mul_treeDistR`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_le\_edge\_mul\_treeDistR}

$$(s t : List Bool) : hyperbolicDist (treeToH2 s) (treeToH2 t) \le edgeBound \cdot treeDistR s t$$

**Coarse Lipschitz (the true upper half of the quasi-isometry).** The hyperbolic distance of two tree images is at most `edgeBound` times the tree distance: the tree path from `s` to `t` passes through the lowest common ancestor (depth `commonPrefixLength s t`), and each of its `treeDist s t` edges contributes at most `edgeBound`.

### `treeToH2_coarseLipschitz`  [theorem]

**Statement.**

\texttt{treeToH2\_coarseLipschitz}

$$: \exists E : \mathbb{R}, \forall s t : List Bool, hyperbolicDist (treeToH2 s) (treeToH2 t) \le E \cdot treeDistR s t$$

**The map is coarsely Lipschitz.** The (true) upper bound packaged as an existential: there is a constant `E = edgeBound` with `hyperbolicDist (treeToH2 s) (treeToH2 t) ≤ E · treeDistR s t`.

### `antipodalS`  [def]

**Statement.**

\texttt{antipodalS}

$$(k : \mathbb{N}) : List Bool$$

The "true, then all-false" branch vertex `[true, false, …, false]` (length `k + 1`); its `pathAngle` is exactly `1/2` (`0.1000…₂`).

### `antipodalT`  [def]

**Statement.**

\texttt{antipodalT}

$$(k : \mathbb{N}) : List Bool$$

The "false, then all-true" branch vertex `[false, true, …, true]` (length `k + 1`); its `pathAngle` is `1/2 − 2^−(k+1)` (`0.0111…₂`), approaching `1/2` from below.

### `treeDist_antipodal`  [lemma]

**Statement.**

\texttt{treeDist\_antipodal}

$$(k : \mathbb{N}) : treeDist (antipodalS k) (antipodalT k) = 2 \cdot (k + 1)$$

The two antipodal branch vertices of the same depth have tree distance `2(k+1)`.

### `hyperbolicDist_antipodal_bounded`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_antipodal\_bounded}

$$(k : \mathbb{N}) : hyperbolicDist (treeToH2 (antipodalS k)) (treeToH2 (antipodalT k)) \le Real.arcosh (\cosh (\log 2) + 4 \cdot \pi ^ 2)$$

**The collapse.** The images of the two antipodal branch vertices are within the constant `arcosh(cosh(ln 2) + 4π²)` of each other, uniformly in `k` — they are the *same* radius and an angle `2π · 2^−(k+1)` apart, so `hyperbolicDist_bound_of_approx` (radial error `0`, angular error `2π/2^(k+1)`) applies.

### `treeDistR_antipodal_unbounded`  [lemma]

**Statement.**

\texttt{treeDistR\_antipodal\_unbounded}

$$(B : \mathbb{R}) : \exists k : \mathbb{N}, B < treeDistR (antipodalS k) (antipodalT k)$$

The tree distance of the antipodal pair is unbounded as a function of the additive constant.

### `treeToH2_not_coarsely_injective`  [theorem]

**Statement.**

\texttt{treeToH2\_not\_coarsely\_injective}

$$: \neg \exists K C : \mathbb{R}, 0 < K \land \forall s t : List Bool, treeDistR s t \le K \cdot hyperbolicDist (treeToH2 s) (treeToH2 t) + C$$

**`treeToH2` is not coarsely injective.** No constants `K, C` make `treeDistR s t ≤ K · hyperbolicDist (treeToH2 s) (treeToH2 t) + C` hold for all `s, t`: along the antipodal family the left side is `2(k+1) → ∞` while the right side stays bounded (the hyperbolic distance is `≤ arcosh(cosh(ln 2) + 4π²)`).

### `treeToH2_not_quasiIsometric`  [theorem]

**Statement.**

\texttt{treeToH2\_not\_quasiIsometric}

$$: \neg quasiIsometricReal treeDistR hyperbolicDist treeToH2$$

**`treeToH2` is not a quasi-isometry.** It is coarsely Lipschitz (`treeToH2_coarseLipschitz`) and coarsely surjective (`treeToH2_quasiSurjective`), but not coarsely injective (`treeToH2_not_coarsely_injective`), so `quasiIsometricReal treeDistR hyperbolicDist treeToH2` is false.

