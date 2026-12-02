# SternBrocot
## Overview: The Stern-Brocot tree — the fix for the QI map's boundary collapse

The binary-expansion angle `pathAngle s = Σ sᵢ · 2⁻ⁱ⁻¹` used by `treeToH2` in
`PaclandProof/QM/HyperbolicPlane.lean` is **not** a quasi-isometry: its boundary is the Cantor set,
and it has the dyadic collapse `0.0111…₂ = 0.1000…₂` — two far-apart branches converge to the same
angle. This file is the fix: the **Stern-Brocot** encoding of the same binary tree, in which a path
maps to a *rational* `p/q` by the mediant rule, and the boundary is `ℚ ∪ {∞}` — the circle — with no
collapse.

The map is exactly the **Calkin–Wilf tree**: root `1/1`; a node `p/q` has left child `p/(p+q)` and
right child `(p+q)/q`. Every positive rational appears *exactly once*, in lowest terms. The three
facts proven here are the ones that make it the fix:

* **reduced** — `rational_coprime` / `rational_reduced`: every Stern-Brocot rational is in lowest
  terms;
* **injective** — `rational_injective`: the binary-expansion collapse is eliminated — distinct paths
  give distinct rationals, in fact even across different depths (so *a fortiori* at equal depth);
* **boundary = circle** — `rational_existsUnique`: every positive reduced rational is hit by exactly
  one path, a bijection between the tree and the positive rationals (the circle).

Follow-up (not attempted here): define the corrected map to H². A path `s` carries a word
`word(s) = s₁ ⋯ sₙ` in the generators `L(z) = z/(z+1)` and `R(z) = z+1` (PSL(2,ℤ)); the rational
`rational s` is exactly `word(s) · ∞`, and the vertex `s` maps into H² via the Möbius orbit
`word(s) · i`. Proving that this map is a quasi-isometry (the Švarc–Milnor step) is the follow-up;
this file supplies the boundary bijection that the binary expansion lacked.

### `step`  [def]

**Statement.**

\texttt{step}

$$: Bool \to \mathbb{N} \times \mathbb{N} \to \mathbb{N} \times \mathbb{N} | false, pq \Rightarrow (pq.1, pq.1 + pq.2) | true, pq \Rightarrow (pq.1 + pq.2, pq.2) /-- The Stern-Brocot rational of a tree path. The empty path is the root `1/1`; for `b :: t` the head bit `b` is applied \cdot on top of \cdot the tail, i.e. `rational = List.foldr step (1,1)` (a path is read right-to-left as a descent from the root). This is definitionally the mediant fold `let (p, q)$$

One Stern-Brocot mediant step: `true` is the right child `(p+q)/q`, `false` is the left child `p/(p+q)`.

### `rational`  [def]

**Statement.**

\texttt{rational}

$$: List Bool \to \mathbb{N} \times \mathbb{N} | [] \Rightarrow (1, 1) | b :: t \Rightarrow step b (rational t) /-! \#\#\# The defining examples -/ example : rational [false] = (1, 2)$$

The Stern-Brocot rational of a tree path. The empty path is the root `1/1`; for `b :: t` the head bit `b` is applied *on top of* the tail, i.e. `rational = List.foldr step (1,1)` (a path is read right-to-left as a descent from the root). This is definitionally the mediant fold `let (p, q) := rational t in if b then (p + q, q) else (p, p + q)`.

### `rational_pos`  [theorem]

**Statement.**

\texttt{rational\_pos}

$$(s : List Bool) : 0 < (rational s).1 \land 0 < (rational s).2$$

Every Stern-Brocot rational is strictly positive in both coordinates.

### `rational_true_gt`  [theorem]

**Statement.**

\texttt{rational\_true\_gt}

$$(t : List Bool) : (rational (true :: t)).1 > (rational (true :: t)).2$$

The `true` child always has numerator greater than denominator.

### `rational_false_lt`  [theorem]

**Statement.**

\texttt{rational\_false\_lt}

$$(t : List Bool) : (rational (false :: t)).1 < (rational (false :: t)).2$$

The `false` child always has numerator less than denominator.

### `rational_coprime`  [theorem]

**Statement.**

\texttt{rational\_coprime}

$$(s : List Bool) : Nat.Coprime (rational s).1 (rational s).2$$

**Reduced.** Every Stern-Brocot rational is in lowest terms: `gcd p q = 1` for `rational s = (p, q)`. The mediant step preserves coprimality (`gcd p q = gcd p (p+q) = gcd (p+q) q`).

### `rational_reduced`  [theorem]

**Statement.**

\texttt{rational\_reduced}

$${s : List Bool} {p q : \mathbb{N}} (h : rational s = (p, q)) : Nat.Coprime p q$$

**Reduced** (explicit form): if a path hits `(p, q)` then `p` and `q` are coprime.

### `rational_cons_ne_root`  [theorem]

**Statement.**

\texttt{rational\_cons\_ne\_root}

$$(b : Bool) (t : List Bool) : rational (b :: t) \ne (1, 1)$$

A nonempty path never maps to the root `(1, 1)`.

### `rational_cons_inj`  [theorem]

**Statement.**

\texttt{rational\_cons\_inj}

$$(b c : Bool) {s t : List Bool} (h : rational (b :: s) = rational (c :: t)) : b = c \land rational s = rational t$$

Peeling one step: if `rational (b :: s) = rational (c :: t)` then `b = c` (the child direction is determined by whether the value is greater or less than `1`) and the parents agree. This is the Euclidean-algorithm inverse of the mediant rule.

### `rational_injective`  [theorem]

**Statement.**

\texttt{rational\_injective}

$${s t : List Bool} (h : rational s = rational t) : s = t$$

**Injective.** Distinct paths give distinct rationals — the collapse `0.0111…₂ = 0.1000…₂` of the binary expansion is eliminated. (Stronger than the same-length statement: it holds across all depths, since the Stern-Brocot / Calkin–Wilf tree hits each positive rational at most once.)

### `rational_injective_of_same_length`  [theorem]

**Statement.**

\texttt{rational\_injective\_of\_same\_length}

$${s t : List Bool} (h : rational s = rational t) (_hl : s.length = t.length) : s = t$$

**Injective at equal depth** (the property that directly rules out the dyadic collapse).

### `rational_surjective`  [theorem]

**Statement.**

\texttt{rational\_surjective}

$$(p q : \mathbb{N}) (hp : 0 < p) (hq : 0 < q) (hcop : Nat.Coprime p q) : \exists s : List Bool, rational s = (p, q)$$

**Surjective.** Every positive reduced rational `p/q` is the Stern-Brocot rational of some path, via the Euclidean algorithm / continued-fraction descent.

### `rational_existsUnique`  [theorem]

**Statement.**

\texttt{rational\_existsUnique}

$$(p q : \mathbb{N}) (hp : 0 < p) (hq : 0 < q) (hcop : Nat.Coprime p q) : \exists ! s : List Bool, rational s = (p, q)$$

**Boundary = circle, exactly once.** Every positive reduced rational `p/q` is the Stern-Brocot rational of *exactly one* path. The boundary of the tree is therefore the positive rationals (the circle / projective line over ℚ), not the Cantor set — this is the fix for the QI map's collapse.

