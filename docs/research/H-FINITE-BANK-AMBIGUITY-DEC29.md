# H — finite-bank ambiguity: UT4(F₂) determines B mod 4, not mod 8

29 December 2026 · branch `research/h-unification-discovery-dec29` · status: **verified** (exact certificate)

This closes the question left open in [master §104](H-RELATIONAL-RENORMALISATION-MASTER.md) and
[H-ABC-DECISION-DEC29 §5.1](H-ABC-DECISION-DEC29.md): *"For a smaller bank such as the single UT₄
map at k = 3, only the lower bound follows unless the bank also determines B modulo 8."*

## The answer

**UT₄(F₂) does NOT determine B modulo 8. It determines B modulo 4, and no more.**

Precisely, let `G` be the index-0 presentation (25 generators, 36 relators), `B : G → D∞ = Z⋊C₂`
the second infinite-dihedral reading (§64), and `U : G → UT₄(F₂)` the class-3 detector (§103).
Then

    B(ker U) = ⟨4⟩  =  { 4m : m ∈ Z }  ⊆  Z.

Equivalently the residual ambiguity of `B mod 2^r` under the single observation `U` is exactly
`2^(r-2)` for `r ≥ 2` — the **same** residual as the complete class-2 nilpotent family, even
though UT₄(F₂) has nilpotency class 3. The reflection bit of `B` is also determined: every
`g ∈ ker U` has `B(g)` a pure translation (reflection bit 0), so the ambiguity sits entirely in
the translation coordinate.

**Contrast.** The class-3 *dihedral* quotient `D₁₆` (rotation order 8) determines `B mod 8`
(residual `⟨8⟩ = 2^(r-3)`), which is why the *complete* class-3 family reaches `2^(r-3)`. Two
groups of the same nilpotency class have different detection capacity for the dihedral-translation
coordinate: **nilpotency class is not the measure — the specific quotient is.**

## Explicit witnesses

- `w₄ = g₅ g₆ g₅ g₁₆ g₅ g₆ g₅ g₁₆ = (g₅ g₆ g₅ g₁₆)²` satisfies `U(w₄)=1`, `A(w₄)=1`, `B(w₄)=4`.
- Its conjugate `w₁₂ = g₆ g₅ g₁₆ g₅ g₆ g₅ g₁₆ g₅` satisfies `B(w₁₂)=12`.
- `z₃ = [[c,g₇],g₇]` (with `c=[u,g₆]`, `u=(-7,-14,20,1)`) satisfies `B(z₃)=8` and is killed by
  `A`, `ρ`, and `U`; `z₃³` is additionally killed by every S₃ map (so `⟨8⟩ ⊆ B(ker of full bank)`).

The witnesses `w₄, w₁₂` generate the `⟨4⟩\⟨8⟩` coset of the ambiguity; `z₃` generates the `⟨8⟩`
part. Together `⟨w₄, z₃⟩` give `B-image = ⟨4⟩`.

## Proof sketch

1. **Lower bound** (`⟨4⟩ ⊆ B(ker U)`): the words `w₄`, `w₁₂` above are in `ker U` with
   `B ∈ {4, 12}`; the chain `zₖ₊₁ = [zₖ, g₇]` has `B(zₖ) = 2ᵏ` (doubling: for a translation `t`,
   `B([g,g₇]) = 2·B(g)`), so `z₃` (B=8) and `z₃³` (B=24≡8 mod 16) sit in `ker U`.
2. **Upper bound** (`B(ker U) ⊆ ⟨4⟩`): compute the image of `G` in the finite quotient
   `Q = (B mod 16) × (A mod 16) × UT₄(F₂)` (size 1024). The elements with `U`-coordinate
   identity have `B`-translation in `{0,4,8,12}` and **no other value** — in particular nothing
   with `B ≡ 2 mod 4`. Since `mod 16` is a quotient of `mod 2^r` for `r ≥ 4`, `B(ker U)` contains
   no element `≡ 2 mod 4`; hence `B(ker U) = ⟨4⟩`.

Both steps are exact (Python integers, GF(2) arithmetic for UT₄), no floating point.

## Certificate (reproduce)

```sh
cd scripts/h-reconstruction
python3.12 finite_bank_ambiguity.py
```

Output (deterministic JSON):

```json
{"ambiguity_of_A_UT4_mod16": [0, 4, 8, 12],
 "ambiguity_of_UT4_mod16":  [0, 4, 8, 12],
 "image_size_of_B16xA16xUT4": 1024,
 "s3_counts": [2316, 924, 522],
 "witness_B4":  {"B": 4,  "word": [5, 6, 5, 16, 5, 6, 5, 16]},
 "witness_B12": {"B": 12, "word": [6, 5, 16, 5, 6, 5, 16, 5]},
 "witness_chain_B_displacements": [2, 4, 8, 16, 32, 64, 128, 256],
 "witness_chain_UT4_codes": [56, 32, 0, 0, 0, 0, 0, 0],
 "z_k_in_A3_under_all_S3": [true, true, true, true, true, true, true, true]}
```

The script also re-checks the complete-family facts it builds on: all 36 relators vanish under
`A, B, ρ, UT₄`; the witness chain `B(zₖ)=2ᵏ` and `UT₄(c)=56`, `UT₄(w)=32` (matching §103); and the
2316/924/522 S₃ census with the `zₖ ∈ A₃` cube-invisibility property.

## Full-bank status (next question)

The **finite** bank `{A, ρ, all 2316 S₃ maps, UT₄(F₂)}` still has residual `⊇ ⟨8⟩` (witness `z₃³`).
Whether `ρ` and the S₃ maps close the gap from `⟨4⟩` to `⟨8⟩` is open: the explicit `⟨4⟩`-witnesses
`w₄, w₁₂` are detected by both `ρ` (non-scalar quaternion) and S₃ (876/2316 maps), but a different
representative of the `⟨4⟩\⟨8⟩` coset could still lie in the full joint kernel. This is the natural
next computation and is left as a precise follow-up (it needs `ρ`'s image, which is not obviously
finite, and the joint S₃ image, both of which are heavier than this certificate).

## Honest scope

This is a statement about the **actual** index-0 presentation `G` and the actual archived
`A, B, ρ, S₃, UT₄` maps — not a synthetic model. It does **not** claim anything about universal H
identification, faithfulness, or geometry; it is a sharp, exact statement about what the specific
class-3 observation UT₄(F₂) forces on the second dihedral reading. The `D₁₆` contrast is a
standard fact about the dihedral quotient (rotation order 8 ⇒ class 3), stated here for comparison.
