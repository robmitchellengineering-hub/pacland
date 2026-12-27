# The non-inner derivation D, explicitly

27 December 2026 · presentation 0, free labels (C,X,Y,Z) = (19,26,27,28)

The radical `C = 19` has no central lift; its filtered action on the free three-generator Lie
algebra is the degree-2 derivation `D = ad(log C)` restricted to `X,Y,Z`. In logarithmic
coordinates `log C = C − C²/2`, the degree-3 component is computed exactly:

```text
D(X) = [log C, X]₃ = ½ (X·C² − C²·X) = ½ [X, C²]
D(Y) = ½ [Y, C²]
D(Z) = ½ [Z, C²]
```

i.e. **`D = ½ · ad(C²)`**, where `C² = C·C` is the *symmetric* square of the radical — an
associative (non-Lie) degree-2 element, not a bracket. This is exactly why D is **non-inner**:
the inner derivations are `ad(b)` for Lie elements `b ∈ L₂ = span{[X,Y],[X,Z],[Y,Z]}`, and `C²`
is not in `L₂`. The obstruction class in `Der₂(F)/ad(F₂)` (dimension 21) is therefore nonzero,
matching the primitive rank jump `3 → 4` in `CENTRAL-LIFT-RESULT.md`.

Consequence: the filtered Lie algebra is genuinely the **semidirect product `F̂ ⋊ ℚC`**, with
`[C, g] = ½[g, C²]` at the leading (cubic) order, and no change of `C` by a degree-2 element
removes this (that would only add an inner derivation). A direct product `F̂ × ℚC` discards this
datum.
