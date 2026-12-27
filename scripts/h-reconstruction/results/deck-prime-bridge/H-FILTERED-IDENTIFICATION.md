# H filtered identification — the complete statement

27 December 2026 · synthesis of CENTRAL-LIFT-RESULT, FREE-CORANK-ONE, NON-INNER-DERIVATION, GRADED-DEGREE-6

This is the closing theorem for the filtered/continuous object of the H-reconstruction. Every
numerical clause is an exact replay; the all-order statement is a Jacobi-identity deduction.

## Theorem (filtered identification of H)

Let `G` be the operational group (presentation 0, the one group behind the five marked shadows),
`gr(G)⊗ℚ` its rational graded Lie algebra, and `F̂` the Malcev completion of the free Lie algebra
`F = Lie(X,Y,Z)` on three generators.

1. **Graded.** `gr(G)⊗ℚ = ℚ·c ⊕ F`, with `c` a graded-central direction. Because `[c, ·] = 0` in
   degree two, the Jacobi identity gives `[c, [a,b]] = [[c,a],b] + [a,[c,b]] = 0` for every bracket,
   so `c` is central in *every* degree and the `X,Y,Z`-subalgebra is free. Hence

   ```text
   dim gr_n(G)⊗ℚ = 4, 3, 8, 18, 48, 116, 312, …   (1 + free-Lie-on-3-generators), ALL degrees
   ```

   — a *proof*, not a finite computation (the degree-6/7 replays merely confirm it).

2. **Filtered.** The filtered Lie algebra is the semidirect product **`F̂ ⋊ ℚC`**, where `C` acts
   by the non-inner degree-2 derivation `D = ½ · ad(C²)` (`C²` the symmetric, non-Lie square), with
   obstruction class in `Der₂(F)/ad(F₂)` (dimension 21). This is *not* a direct product: a central
   lift would discard `D`. No central Malcev lift exists (associative rank 12→13, primitive 3→4).

3. **Discrete.** `G` has free corank one — every discrete free image is cyclic or trivial (ℤ/4
   unitriangular certificate), and no free pro-2 quotient of rank ≥ 2 exists.

## The one-line identification

```text
H (filtered)  =  F̂ ⋊ ℚC,    gr(H)⊗ℚ = ℚ·c ⊕ Lie(X,Y,Z),
                 C acting by the non-inner derivation D = ½·ad(C²),
                 free corank one, no central split.
```

The single invariant that pins the object — the thing a direct-product or central-lift model gets
wrong — is the **non-inner cubic derivation `D = ½·ad(C²)`**.

## What this still does NOT settle

- **Universal H∞.** These are statements about the reconstructed group's filtered structure, not a
  proof that no *other* object matches the finite shadows. Still classified underdetermined.
- **The two independent measurements** (three-row scan, order 12-vs-14) — external, unchanged.
- **The SU(2) bridge** (`SL₁(B) → SU(2)`, prime-5 generators → det 5) is the continuous-core wiring;
  it does not constrain the deck/prime layer addressed here.
