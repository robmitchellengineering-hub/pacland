# Uniqueness status — H is pinned up to one ℤ/2 reflection

26 December 2026 · after `joint_kernel.py` (faithfulness = not injective), `flat_holonomy.py`, `marking_obstruction.py`

## Within the flat family: t = 2 is unique (verified)

The flat family scalar parts are `1+t−t²` (edge 1), `1+t` (edges 2, 4), `1` (edge 11). The
finite-slope chart is where all four are nonzero; the **degenerate slopes** (where a scalar
vanishes, collapsing an edge out of the chart) are exactly

```text
t = −1          (edges 2, 4 collapse: scalar 1+t = 0)
t = (1±√5)/2    (edge 1 collapses: scalar 1+t−t² = 0)
```

These are *not* among the five real core slopes `{−√3, +√3, −1/2, 2, 3}` from the exchange
classification, and the three-row pattern + exchange closure + primitive parity select `t = 2`
uniquely (flat_holonomy.py / three_row.py). So **inside the fixed equivariant model, `t = 2` is the
unique non-degenerate slope** matching the shadows.

## Across deck markings: one ℤ/2 reflection

`marking_obstruction.py` gives 24 permutations → 12 paths → 2 isomorphisms for the Legendre path
`13—5—17—29`; the residual automorphism is the reflection `(5↔17)(13↔29)`. So the four deck
directions are determined only up to this one reflection.

## Honest conclusion

```text
H  is determined up to exactly one ℤ/2 reflection (5↔17, 13↔29).
```

The reflection is broken by **one** independent order measurement (12 at 13 vs 14 at 29), which is
the "C" measurement. What this *does not* prove — and what remains genuinely open — is the
**universal** uniqueness: that no *other* object (a different group, a non-flat representation, a
group scheme) reproduces every tested shadow. The directive's warning stands: agreement of all
tested shadows is **not** a proof of universal uniqueness.
