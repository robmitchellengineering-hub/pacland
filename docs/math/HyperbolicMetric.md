# HyperbolicMetric
## Overview: The hyperbolic metric on the hyperboloid model of H² — the triangle inequality

Proves the **triangle inequality**

```
hyperbolicDist p r ≤ hyperbolicDist p q + hyperbolicDist q r
```

for the hyperbolic distance `d(p,q) = arcosh(−⟨p,q⟩_M)`.

The hyperboloid model (`Hyperboloid`, `minkowski`, `hyperbolicDist`) is imported from
`PaclandProof.QM.HyperbolicPlane` (namespace `QM`, `open QM` below) — this file no longer carries a
private copy. The triangle inequality is proven on the *shared* `QM.hyperbolicDist`, so it composes
directly with the edge bounds in `HyperbolicPlane.lean`.

## The proof (reversed Cauchy–Schwarz + Gram determinant)

1. **Reversed Cauchy–Schwarz** (`neg_minkowski_ge_one`): for two points on the upper hyperboloid,
   `-⟨p,q⟩_M ≥ 1`, so every `arcosh` input is `≥ 1`.
2. **Gram determinant** (`gram_det_le_zero`): for three points the Gram determinant of the
   Minkowski inner product satisfies `A² + B² + C² + 2ABC ≤ 1` where `A = ⟨p,q⟩`, `B = ⟨q,r⟩`,
   `C = ⟨p,r⟩` — because it equals `-det[p q r]² ≤ 0`.
3. **Cosh-form reverse triangle** (`cosh_triangle_from_gram`): with `a = -A`, `b = -B`, `c = -C`
   this is `a² + b² + c² - 2abc ≤ 1`, which by completing the square is
   `(c - ab)² ≤ (a²-1)(b²-1)`, giving `c ≤ ab + √(a²-1)√(b²-1)`.
4. **`arcosh` monotonicity** (`arcosh_triangle`): `√(a²-1) = sinh(arcosh a)`, so the bound is
   `cosh(arcosh c) ≤ cosh(arcosh a + arcosh b)`, and `cosh` is strictly monotone on `[0, ∞)`.

No `sorry`/`axiom`/`admit`; everything is kernel-checked.

### `minkowski_self`  [lemma]

**Statement.**

\texttt{minkowski\_self}

$$(p : Hyperboloid) : minkowski p.1 p.1 = -1$$

The Minkowski self-product of a hyperboloid point is `-1`.

### `hyperboloid_t_ge_one`  [lemma]

**Statement.**

\texttt{hyperboloid\_t\_ge\_one}

$$(p : Hyperboloid) : 1 \le p.1.1$$

The `t`-coordinate of a hyperboloid point is `≥ 1`.

### `neg_minkowski_ge_one`  [lemma]

**Statement.**

\texttt{neg\_minkowski\_ge\_one}

$$(p q : Hyperboloid) : 1 \le -minkowski p.1 q.1$$

**Reversed Cauchy-Schwarz** for the Minkowski product: for two points on the upper hyperboloid, `-⟨p,q⟩_M ≥ 1`.

### `tripleDet`  [def]

**Statement.**

\texttt{tripleDet}

$$(u v w : \mathbb{R} \times \mathbb{R} \times \mathbb{R}) : \mathbb{R}$$

The signed volume `det[u v w]` of three vectors in `ℝ³`.

### `gram_det_eq_neg_det_sq`  [lemma]

**Statement.**

\texttt{gram\_det\_eq\_neg\_det\_sq}

$$(u v w : \mathbb{R} \times \mathbb{R} \times \mathbb{R}) : minkowski u u \cdot minkowski v v \cdot minkowski w w + 2 \cdot minkowski u v \cdot minkowski v w \cdot minkowski u w - minkowski u u \cdot minkowski v w ^ 2 - minkowski v v \cdot minkowski u w ^ 2 - minkowski w w \cdot minkowski u v ^ 2 = -(tripleDet u v w) ^ 2$$

**Gram determinant identity**: the Gram determinant of three vectors in Minkowski space equals `-det[u v w]²`. This is the algebraic core of the hyperbolic triangle inequality.

### `gram_det_le_zero`  [lemma]

**Statement.**

\texttt{gram\_det\_le\_zero}

$$(p q r : Hyperboloid) : minkowski p.1 q.1 ^ 2 + minkowski q.1 r.1 ^ 2 + minkowski p.1 r.1 ^ 2 + 2 \cdot minkowski p.1 q.1 \cdot minkowski q.1 r.1 \cdot minkowski p.1 r.1 \le 1$$

For three points on the hyperboloid, `A² + B² + C² + 2ABC ≤ 1` where `A = ⟨p,q⟩`, `B = ⟨q,r⟩`, `C = ⟨p,r⟩`.

### `cosh_triangle_from_gram`  [lemma]

**Statement.**

\texttt{cosh\_triangle\_from\_gram}

$${a b c : \mathbb{R}} (ha : 1 \le a) (hgram : a ^ 2 + b ^ 2 + c ^ 2 - 2 \cdot a \cdot b \cdot c \le 1) : c \le a \cdot b + \sqrt (a ^ 2 - 1) \cdot \sqrt (b ^ 2 - 1)$$

From the Gram determinant bound and `a ≥ 1`, the reversed triangle inequality in cosh form: `c ≤ ab + √(a²−1)√(b²−1)`.

### `arcosh_triangle`  [lemma]

**Statement.**

\texttt{arcosh\_triangle}

$${a b c : \mathbb{R}} (ha : 1 \le a) (hb : 1 \le b) (hc : 1 \le c) (h : c \le a \cdot b + \sqrt (a ^ 2 - 1) \cdot \sqrt (b ^ 2 - 1)) : Real.arcosh c \le Real.arcosh a + Real.arcosh b$$

From the cosh-form bound, the triangle inequality for `arcosh`.

### `hyperbolic_triangle_of_gram`  [lemma]

**Statement.**

\texttt{hyperbolic\_triangle\_of\_gram}

$${a b c : \mathbb{R}} (ha : 1 \le a) (hb : 1 \le b) (hc : 1 \le c) (hgram : a ^ 2 + b ^ 2 + c ^ 2 - 2 \cdot a \cdot b \cdot c \le 1) : Real.arcosh c \le Real.arcosh a + Real.arcosh b$$

The full derivation: Gram bound + reversed Cauchy-Schwarz give the triangle inequality in `arcosh` form.

### `hyperbolicDist_triangle`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_triangle}

$$(p q r : Hyperboloid) : hyperbolicDist p r \le hyperbolicDist p q + hyperbolicDist q r$$

**The triangle inequality for the hyperboloid distance.** `d(p, r) ≤ d(p, q) + d(q, r)` for all points of H².

