# H identification theorem — the assembled closing statement

26 December 2026 · assembled from the certified replays (each step names its checker)

This is the Step-8 theorem the programme was driving toward. Every clause is an exact Python replay
(no Lean check; provenance per line). Universal `H∞` stays OPEN and is stated as such.

## Inputs

The five marked presentations `{−1, 0, 2, 8, 10}` over the four-bit deck `(ℤ/2)⁴`.

## Theorem

**1. Operational uniqueness.** The five presentations are one group `G` via inverse free-word
substitutions, certified across all 576 `S₄` products (`verify.py`, `integral.py`). The deck quotient
`D` is recovered from the relators alone: the 16 rational characters with `b₁=0` form an affine
four-space whose difference space is `D`, invariant under every automorphism (`intrinsic_deck.py`,
640 twisted ranks).

**2. Arithmetic realization.** There is an explicit flat, `S₄`-equivariant family `ρₜ : G → SU(2)`
(`flat_holonomy.py`, 600 equivariance + 180 relator + 125 norm-parity checks). For every non-degenerate
`t` the image is dense, even on `ker δ`; the closure of `(δ,ρₜ)(G)` is the full `(ℤ/2)⁴ × SU(2)`.
The degenerate slopes `t = −1` and `t = (1±√5)/2` collapse an edge scalar to zero and leave the
finite-slope chart. The three unsigned exchange rows `uy=av, xa=bv, xb=yu` force `t = 2`
(`three_row.py`, `row_probe.py`).

**3. Faithfulness (negative).** The joint map `(δ,ρ₂) : G → (ℤ/2)⁴ × SU(2)` is **not injective**:
the product of the three orbit witnesses of `[−7,−14,20,1]` with deck masks `5⊕12⊕9 = 0` is a
nontrivial word with `ρ = (1,0,0,0)` and `δ = 0` (`joint_kernel.py`).

**4. Uniqueness up to equivalence.** `H` is determined up to exactly the deck reflection
`(5↔17)(13↔29)` (`marking_obstruction.py`: 24 → 12 → 2 bijections; `UNIQUENESS.md`). One independent
order measurement (12 at 13 vs 14 at 29) removes the reflection.

## Conclusion (conditional identification)

```text
H  =  the operational group G,  with its dense realization ρ₂ : G → SU(2),
      determined up to the deck reflection (5↔17)(13↔29).
Category: pro-2 completion Ĝ₂  or  the Tannakian / representation category over the deck
          (forced by the failure of faithfulness, CATEGORY.md).
Equivalence: the single ℤ/2 reflection above.
```

## What remains honestly OPEN

- **Universal `H∞`.** No tested shadow proves that a *different* object (another group, a non-flat
  representation, a group scheme) cannot reproduce every shadow. This is the **underdetermined** wall:
  the deliverable is the ambiguity (the reflection) and the two measurements that would remove it,
  not a proof of absolute uniqueness.
- **Two independent measurements.** the three-row projective check `q(−21)q(−1) ≐ q(−10)q(21)`
  (certifies `t=2` externally) and one order reading (breaks the reflection). Both need
  independently-marked data; the stored 24 witnesses are oracle-generated, not independent.
