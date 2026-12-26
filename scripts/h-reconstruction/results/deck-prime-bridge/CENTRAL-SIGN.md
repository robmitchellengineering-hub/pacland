# Central signs and the infinite lift

26 December 2026 • [H theorem](H-THEOREM.md) • [discriminator](../class2-quotient/S4-FOUR-EXTENSION-DISCRIMINATOR-DEC24.json)

## The four central extensions

`H²(S₄, ℤ/2) = (ℤ/2)²` gives four central extensions of the rotation group S₄ by {±1}, classified
by the discriminator as two bits `(b, p)`:

| (b, p) | even involution square (3 double transpositions) | odd involution square (6 transpositions) | name |
|---|---|---|---|
| (0, 0) | +1 +1 +1 | +1 +1 +1 +1 +1 +1 | trivial `S₄ × ℤ/2` |
| (0, 1) | +1 +1 +1 | −1 −1 −1 −1 −1 −1 | — |
| (1, 0) | −1 −1 −1 | −1 −1 −1 −1 −1 −1 | **binary octahedral 2O** |
| (1, 1) | −1 −1 −1 | +1 +1 +1 +1 +1 +1 | — |

(`oddSquare = evenSquare ⊕ parity`: the parity cocycle flips the sign on odd elements.)

## The presentation's class is the binary octahedral lift

The reconstructed arithmetic object is the even Clifford algebra `B = (−1,−1)` (README §3), whose
generators satisfy `i² = j² = k² = −1`. Hence:

- the **even** involutions (double transpositions) lift to `±i, ±j, ±k` — order 4, square **−1** (`b = 1`);
- the **odd** involutions (transpositions) lift to 180° rotations, unit quaternions of order 4 — square **−1** (`p = 0`).

So the presentation's S₄ action carries central-extension class **`(b, p) = (1, 0)` = binary
octahedral 2O** (order 48, the standard lift of S₄ = O into SU(2)).

**Honest caveat (unchanged).** This class is **calibrated**, not independently observed: it is fixed
by the *choice* of `B = (−1,−1)` in the model. The ordinary rotation module factors through S₄, so
pulling it back along any of the four extensions gives identical operators
(`GEOMETRIC-CENTRAL-SIGN-OBSERVABILITY-DEC24.json`); the presentation alone does not select `(1,0)`.

## The infinite lift and its kernel

The full map `G → SU(2)` factors `G → G_ab = ℤ⁴ ⊕ (ℤ/2)³ → ℚ⁴ = L ⊕ U → U → SU(2)` (H-THEOREM.md),
so its kernel is infinite:

```text
ker(G → SU(2)) = γ₂ · ⟨preimage of L⟩ · (ℤ/2)³,   γ₂/γ₃ = ℤ³ ⊕ (ℤ/2)¹⁴
```

The central sign {±1} ⊂ SU(2) is the *finite* part of this picture (the kernel of SU(2) → SO(3)),
and it is the calibrated binary-octahedral lift above. The *infinite* part (γ₂, the free rank-3
commutator layer) is the genuinely non-compact content — it is what keeps the discrete G from being
identified with the compact SU(2).
