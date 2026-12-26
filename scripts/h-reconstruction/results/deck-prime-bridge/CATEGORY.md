# Category analysis — which object is H?

26 December 2026 · after THREE-OPEN.md · facts certified in FLAT-HOLONOMY.md / holonomy_kernel.py

## The object at hand

There is a discrete, finitely presented group `G` (presentation 0) and a deck map `δ : G → (ℤ/2)⁴`
plus a dense homomorphism `ρ : G → SU(2)`. The facts that constrain the category:

```text
(1)  ρ(G) is dense in SU(2);  ρ is dense even on ker δ;  ρ has an INFINITE kernel.
(2)  closure of (δ, ρ)(G)  =  (ℤ/2)⁴ × SU(2)          (full product)
(3)  G contains a free group F₄ (loops 1,10,14,18) mapping densely to SU(2)
(4)  H₁(G) = ℤ⁴ ⊕ (ℤ/2)³ ;  ordinary γ₂/γ₃ = ℤ³ ⊕ (ℤ/2)¹⁴
(5)  deck quotient D recovered intrinsically (16 b₁=0 characters, 640 twisted ranks)
```

## What G is NOT (ruled out by the facts)

- **Not an arithmetic lattice of SU(2).** Lattices in SU(2) are cocompact, with finite abelianization
  and an *injective* embedding; here `ρ` has an infinite kernel and `H₁(G)` has a free rank-4 part.
- **Not the algebraic group `SL₁(B)/ℚ`.** G is discrete/finitely presented; the algebraic group is a
  scheme whose real points are SU(2), not a single discrete group.
- **Not SU(2) itself.** The image `ρ(G)` is dense but `G ≠ ρ(G)` (the kernel is infinite).

## What G is a candidate for

**A — the pro-2 completion `Ĝ₂`.** The deck quotient D and the p-central increments
(7, 21, 85, 365, 1709) are profinite invariants; `Ĝ₂` is the canonical profinite object carrying them.
This is the most natural *profinite* candidate, and it is intrinsic (recovered from relators alone).

**B — a central extension of a dense subgroup of SU(2).** `ker ρ` is infinite and projects onto all
eight even deck masks; G is (at least morally) `ker ρ → G → ρ(G)` with `ρ(G)` dense in SU(2). The
precise extension class of `ker ρ` is the missing "full kernel" datum.

**C — the Tannakian / representation category.** The pair `(δ, ρ)` is a faithful-enough realization
into `(ℤ/2)⁴ × SU(2)`; the fibre functor over the deck is the "marking". If no single group is
unique, the honest object is the category of representations realizing `(δ, ρ)`.

## The deciding datum (what would settle the category)

The category is decided by the **faithfulness** of `(δ, ρ)`: is the map `G → (ℤ/2)⁴ × SU(2)`
injective?

- **If injective**, G *is* the dense subgroup of `(ℤ/2)⁴ × SU(2)` — the object is G itself (an
  arithmetic/geometric group realized in the compact product), and the category is settled.
- **If not injective**, the honest object is either the pro-2 completion `Ĝ₂` or the Tannakian
  category, and the kernel of `(δ, ρ)` is the missing piece.

`holonomy_kernel.py` shows `ρ` alone is *not* injective (witness `[-7,-14,20,1]`), but whether `(δ, ρ)`
jointly is injective is **not yet determined** — that single faithfulness test is the concrete
category decision, and it is exactly what the full-kernel argument (THREE-OPEN, Argument 3) must
supply.
