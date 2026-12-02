# CayleyGeneral

### `antisymm_diagonal_eq_zero`  [theorem]

**Statement.**

\texttt{antisymm\_diagonal\_eq\_zero}

$${n : \mathbb{N}} (A : Matrix (Fin n) (Fin n) \mathbb{C}) (hA : A.transpose = -A) (i : Fin n) : A i i = 0$$

The diagonal of an antisymmetric matrix vanishes: `Aᵀ = -A` implies `A i i = 0`. This is step 1 of the general Cayley identity `det A = (Pf A)²` (issue #431) — the ingredient that makes every fixed-point term in the Leibniz sum vanish.

### `prod_support_apply_inv_eq_neg_pow`  [theorem]

**Statement.**

\texttt{prod\_support\_apply\_inv\_eq\_neg\_pow}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin m)) (A : Matrix (Fin m) (Fin m) \mathbb{C}) (hA : A.transpose = -A) : (\prod i \in \sigma .support, A (\sigma ⁻^1 i) i) = ((-1 : \mathbb{C}) ^ \sigma .support.card) \cdot \prod i \in \sigma .support, A (\sigma i) i$$

Step 2 (ingredient 1): reversing all cycles of a permutation negates the antisymmetric product over its support by `(-1)^(#σ.support)`. Reindex `∏ i, A (σ⁻¹ i) i` by the bijection `σ⁻¹` (which permutes `σ.support`), turning the `A (σ⁻¹ i) i` factor into `A j (σ j)`; then antisymmetry `A j i = -A i j` negates each factor. This is the algebra behind "reversing an odd cycle negates the product": when `σ` is a single cycle its support *is* the cycle, so the exponent `#σ.support` is exactly the cycle length.

### `prod_support_apply_eq_neg_inv_of_odd`  [theorem]

**Statement.**

\texttt{prod\_support\_apply\_eq\_neg\_inv\_of\_odd}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin m)) (A : Matrix (Fin m) (Fin m) \mathbb{C}) (hA : A.transpose = -A) (hodd : Odd \sigma .support.card) : (\prod i \in \sigma .support, A (\sigma i) i) = - (\prod i \in \sigma .support, A (\sigma ⁻^1 i) i)$$

Step 2 (ingredient 1, odd case): when the support (equivalently, for a cycle, the cycle length) has odd cardinality, `(-1)^(#σ.support) = -1`, so reversing the cycles negates the product.

### `prod_support_apply_eq_neg_inv_of_odd_cycle`  [theorem]

**Statement.**

\texttt{prod\_support\_apply\_eq\_neg\_inv\_of\_odd\_cycle}

$${m : \mathbb{N}} (c : Equiv.Perm (Fin m)) (hc : c.IsCycle) (A : Matrix (Fin m) (Fin m) \mathbb{C}) (hA : A.transpose = -A) (hodd : Odd c.support.card) : (\prod i \in c.support, A (c i) i) = - (\prod i \in c.support, A (c⁻^1 i) i)$$

Step 2 (single-cycle form): for a single odd-length cycle `c`, reversing the cycle negates the antisymmetric product over its support. The `IsCycle` hypothesis is carried to match the intended pairing (its twin is `c⁻¹`); the identity itself holds for any permutation.

### `sign_inv_eq_sign`  [theorem]

**Statement.**

\texttt{sign\_inv\_eq\_sign}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin m)) : (Equiv.Perm.sign \sigma ⁻^1 : \mathbb{Z}) = Equiv.Perm.sign \sigma$$

Step 2 (ingredient 2): reversing a permutation does not change its sign, so the "reverse-one-odd-cycle" twin keeps the same sign while negating the product — the two Leibniz terms cancel. For a single cycle the twin is `σ⁻¹`; in general the twin reverses exactly one odd cycle and has the same cycle type, hence the same sign via `Equiv.Perm.sign_of_cycleType`.

### `sign_fixedPointFree_involution`  [theorem]

**Statement.**

\texttt{sign\_fixedPointFree\_involution}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin (2 \cdot m))) (hinv : \sigma ^ 2 = 1) (hfree : \forall i, \sigma i \ne i) : (Equiv.Perm.sign \sigma : \mathbb{Z}) = (-1 : \mathbb{Z}) ^ m$$

Step 3 (ingredient): the sign of a fixed-point-free involution on `Fin (2m)` — a perfect matching, i.e. a product of `m` disjoint transpositions — is `(-1)^m`. This is the sign carried by each matching in the signed matching sum that defines the Pfaffian.

### `prod_mul_disjoint_support`  [theorem]

**Statement.**

\texttt{prod\_mul\_disjoint\_support}

$$(\sigma \tau : Equiv.Perm (Fin n)) (h : \sigma .Disjoint \tau ) (A : Matrix (Fin n) (Fin n) \mathbb{C}) : (\prod i \in \sigma .support, A ((\sigma \cdot \tau ) i) i) = \prod i \in \sigma .support, A (\sigma i) i$$

Step 2 final (ingredient): for a disjoint product `σ * τ`, the permutation `τ` fixes `σ.support`, so the product over `σ.support` is unaffected by `τ`. This is the factorization that lets the odd-cycle reversal (which only touches one cycle) act independently on one factor.

### `prod_mul_disjoint_support_full`  [theorem]

**Statement.**

\texttt{prod\_mul\_disjoint\_support\_full}

$$(\sigma \tau : Equiv.Perm (Fin n)) (h : \sigma .Disjoint \tau ) (A : Matrix (Fin n) (Fin n) \mathbb{C}) : (\prod i \in (\sigma \cdot \tau ).support, A ((\sigma \cdot \tau ) i) i) = (\prod i \in \sigma .support, A (\sigma i) i) \cdot (\prod i \in \tau .support, A (\tau i) i)$$

Step 2 final: the Leibniz product over the support of a disjoint product factors as the product over the two cycle supports. This is the factorization behind "reversing one odd cycle negates only that cycle's factor".

### `twin_sign_eq_product_neg`  [theorem]

**Statement.**

\texttt{twin\_sign\_eq\_product\_neg}

$$(c \tau : Equiv.Perm (Fin n)) (hdisj : c.Disjoint \tau ) (A : Matrix (Fin n) (Fin n) \mathbb{C}) (hA : A.transpose = -A) (hodd : Odd c.support.card) : ((Equiv.Perm.sign (c⁻^1 \cdot \tau ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in (c⁻^1 \cdot \tau ).support, A ((c⁻^1 \cdot \tau ) i) i) = - (((Equiv.Perm.sign (c \cdot \tau ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in (c \cdot \tau ).support, A ((c \cdot \tau ) i) i))$$

Step 2 final (the pairing): reversing one odd cycle `c` inside a disjoint product `c * τ` keeps the sign but negates the Leibniz product over the support, so the two terms cancel in the determinant sum. This is the odd-cycle cancellation.

### `sign_odd_cycle_eq_one`  [theorem]

**Statement.**

\texttt{sign\_odd\_cycle\_eq\_one}

$${m : \mathbb{N}} (c : Equiv.Perm (Fin m)) (hc : c.IsCycle) (hodd : Odd c.support.card) : (Equiv.Perm.sign c : \mathbb{Z}) = 1$$

Step 2 final (ingredient): an odd-length cycle has sign +1 — `IsCycle.sign` gives `-(-1)^#support`, and for odd support that is `-(-1) = 1`. Combined with `sign_inv_eq_sign`, this is why the reverse-twin keeps the same sign.

### `reverseZeroCycle`  [def]

**Statement.**

\texttt{reverseZeroCycle}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) : Equiv.Perm (Fin (n + 1))$$

Step 2 final: reverse the cycle of `σ` containing `0` — the odd-cycle-cancellation involution. `φ σ = c⁻¹ * σ * c⁻¹`? No: if `σ = c * τ` with `c = σ.cycleOf 0` and `τ` disjoint, the twin that reverses `c` is `c⁻¹ * τ = c⁻² * σ` (since `τ = c⁻¹ * σ`). This is the pairing used to cancel the odd-cycle terms.

### `reverseZeroCycle_cycleOf_zero`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_cycleOf\_zero}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (h0 : \sigma 0 \ne 0) : (reverseZeroCycle \sigma ).cycleOf 0 = (\sigma .cycleOf 0)⁻^1$$

The cycle of `0` in `reverseZeroCycle σ` is the inverse of the cycle of `0` in `σ`.

### `reverseZeroCycle_involution`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_involution}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (h0 : \sigma 0 \ne 0) : reverseZeroCycle (reverseZeroCycle \sigma ) = \sigma$$

`reverseZeroCycle` is an involution (on permutations that move `0`).

### `reverseZeroCycle_term_neg`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_term\_neg}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (A : Matrix (Fin (n + 1)) (Fin (n + 1)) \mathbb{C}) (hA : A.transpose = -A) (h0 : \sigma 0 \ne 0) (hodd : Odd (\sigma .cycleOf 0).support.card) : ((Equiv.Perm.sign (reverseZeroCycle \sigma ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in (reverseZeroCycle \sigma ).support, A ((reverseZeroCycle \sigma ) i) i) = - (((Equiv.Perm.sign \sigma : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in \sigma .support, A (\sigma i) i))$$

Reversing the cycle of `0` negates the Leibniz term (over the support), so the two terms cancel in the determinant sum. This wires the involution into the odd-cycle cancellation.

### `prod_univ_eq_prod_support`  [theorem]

**Statement.**

\texttt{prod\_univ\_eq\_prod\_support}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin n)) (A : Matrix (Fin n) (Fin n) \mathbb{C}) (hfree : \forall i, \sigma i \ne i) : (\prod i : Fin n, A (\sigma i) i) = \prod i \in \sigma .support, A (\sigma i) i$$

For a fixed-point-free permutation, the Leibniz product over all of `Fin n` equals the product over the support — the bridge from the determinant's `∏ i` to the support-based odd-cycle lemmas.

### `reverseZeroCycle_support`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_support}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (h0 : \sigma 0 \ne 0) : (reverseZeroCycle \sigma ).support = \sigma .support$$

`reverseZeroCycle` preserves the support (reversing a cycle keeps the same moved points).

### `reverseZeroCycle_term_neg_univ`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_term\_neg\_univ}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (A : Matrix (Fin (n + 1)) (Fin (n + 1)) \mathbb{C}) (hA : A.transpose = -A) (h0 : \sigma 0 \ne 0) (hfree : \forall i, \sigma i \ne i) (hodd : Odd (\sigma .cycleOf 0).support.card) : ((Equiv.Perm.sign (reverseZeroCycle \sigma ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i : Fin (n + 1), A ((reverseZeroCycle \sigma ) i) i) = - (((Equiv.Perm.sign \sigma : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i : Fin (n + 1), A (\sigma i) i))$$

The full (univ) term-negation: the determinant term of `reverseZeroCycle σ` is the negative of `σ`'s, for fixed-point-free `σ` with an odd cycle of `0`.

### `matchingUpperSupport`  [def]

**Statement.**

\texttt{matchingUpperSupport}

$${n : \mathbb{N}} (\tau : Equiv.Perm (Fin n)) : Finset (Fin n)$$

The upper half of a matching: the indices `i` with `i < τ i` (one representative per edge).

### `matchingUpperSupport_card`  [theorem]

**Statement.**

\texttt{matchingUpperSupport\_card}

$${n : \mathbb{N}} (\tau : Equiv.Perm (Fin n)) (hm : IsMatching \tau ) : matchingUpperSupport \tau = \tau .support.filter (\lambda i.\ i < \tau i)$$

A fixed-point-free involution has a nonempty upper support: every moved point pairs with a distinct partner, and exactly one of each pair is the upper representative.

