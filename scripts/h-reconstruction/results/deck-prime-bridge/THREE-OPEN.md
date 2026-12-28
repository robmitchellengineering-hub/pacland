# The three closing arguments — precise open questions and what resolves each

26 December 2026 · after PR #806 replay (three_row, flat_holonomy, intrinsic_deck, marking_obstruction, holonomy_kernel)

The measurements are now down to two independent inputs (three-row scan, one order reading). This
doc records the **three mathematical arguments** those measurements do *not* settle, together with
the exact structural facts that constrain them. It is the honest "what remains" of Step 8.

## Structural facts (all certified, exact Python replays)

- `G` (presentation 0) contains a **free group F₄** on the four zero-deck-mask loops `1, 10, 14, 18`
  (each a norm-13 rotation of infinite order; axes nonparallel; dense circle powers).
- The homomorphism `ρ : G → SU(2)` is **dense** (closure of `(δ,ρ)(G)` is the full `(ℤ/2)⁴ × SU(2)`),
  and `ρ` has an **infinite kernel** (witness `[-7,-14,20,1]`, deck projection onto all eight even masks).
- `H₁(G) = ℤ⁴ ⊕ (ℤ/2)³`; ordinary `γ₂/γ₃ = ℤ³ ⊕ (ℤ/2)¹⁴`.
- `t = 2` is unique **inside** the flat equivariant family (three-row / primitive-product selection),
  but the classification "does not classify arbitrary representations of G or prove that the
  operational group forces those conditions" (FLAT-HOLONOMY.md).

## Argument 1 — the universal object (uniqueness)

**Question.** Is the flat family at `t=2` the *only* object matching the shadows, or do other
non-flat constructions (a different algebraic group, a group scheme, a central extension) reproduce
the same finite data?

**What's known.** `t=2` is unique within the *fixed* model (cell action, rotation convention, edge
model, orbit grouping). That is a conditional-uniqueness statement.

**What resolves it.** A proof that the operational group G *forces* the flat model — i.e. that any
equivariant dense homomorphism `G → SU(2)` with the prescribed deck behaviour is projectively the
flat family, hence `t=2`. No such forcing argument exists yet; the two observations don't supply one.

## Argument 2 — the category

**Question.** Is H an arithmetic group, an algebraic group, a pro-2 completion, or a group scheme /
Tannakian category?

**What's known (constrains the choice).**
- G is **not** an arithmetic lattice of SU(2): `ρ` is not injective and `H₁(G)` is not finite
  (lattices in SU(2) are cocompact, with finite abelianization).
- G is **not** the algebraic group `SL₁(B)/ℚ`: G is finitely presented/discrete, not algebraic.
- G **contains** a free rank-4 subgroup mapping densely to SU(2), and its `(δ,ρ)`-image is dense in
  `(ℤ/2)⁴ × SU(2)`.

**What resolves it.** Decide whether the correct object is (i) the **pro-2 completion** `Ĝ₂`
(p-central increments 7,21,85,365,1709; deck quotient D recovered intrinsically), (ii) a **central
extension** of a dense free subgroup of SU(2), or (iii) a **Tannakian/representation category** over
the deck. The dense `ρ` and the intrinsic D both point to the profinite/central-extension side, but
no theorem picks one.

## Argument 3 — the full kernel (faithfulness)

**Question.** What is `ker ρ` exactly? Is `ρ` faithful on any natural quotient of G?

**What's known.** `ker ρ` is infinite; one witness `[-7,-14,20,1]`; its deck orbit projects onto all
eight even masks; no shorter nontrivially-displaced projectively-trivial word exists (length ≤ 3).

**What resolves it.** The full structure of `ker ρ` — is it the normal closure of the witness (or its
orbit), what is its abelianization/rank, and is `ρ` faithful on `G / ⟨⟨witness⟩⟩`? The deck-fiber
product `32d8cc10` is a start; a complete `ker ρ` computation is still missing.

## Bottom line

The two observations finish the *measurements*; these three arguments finish the *theorem*. Until
Argument 1 is settled, the honest status remains: **operational H₁ = G identified, calibrated H₀ =
dense SU(2) at t=2 certified, universal H∞ OPEN.**
