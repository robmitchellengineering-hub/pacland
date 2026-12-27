# Central lift augmentation test — status (computation attempted, not complete)

27 December 2026 · in response to `CENTRAL-LIFT-AUGMENTATION-TEST.md` (commit `5ff8100e`)

## Verified

- **Abelianization** (exact, SymPy): relator exponent matrix `E` is `36 × 25`, rank **21**,
  so `H₁ = ℤ⁴ ⊕ (ℤ/2)³` with **free rank 4** — matches the known result. The four free linear
  variables = a basis of `nullspace(E)` (the rational abelianization `ℚ⁴`).

## Key structural identification

The spec's `324 × 80` relation matrix is the **two-sided ideal**, not the raw relators:

```text
80  = 16 (deg-2 ℚ⁴⊗ℚ⁴) + 64 (deg-3 ℚ⁴⊗ℚ⁴⊗ℚ⁴)
324 = 36 relators × 9   = 36 × (1 deg-2 part + 4 left × + 4 right × deg-3 multiples)
```

## What the raw Magnus expansion gives (and why it's insufficient)

Using the "1+X" Magnus embedding over the 25 based generators, then reducing to the 4 free
variables, the **raw** relator degree-2 parts give `R2` of rank **16** (full). That would make the
degree-2 quotient trivial and the radical all of `ℚ⁴` (4-dim) — **contradicting** `γ₂/γ₃ ⊗ ℚ = ℚ³`.

**Diagnosis.** The raw relator quadratic part `Σ ε_p ε_q X_p X_q` carries a *symmetric* component
(the square of the linear part). That symmetric component is killed only by the **two-sided ideal**
(the square of the abelianization relations `Σ ε X`, which vanish exactly because relators sit in
`γ₂`). Restricting to the antisymmetric part `Λ²ℚ⁴` (6-dim) does not by itself recover the 3-dim
quotient either, because the ideal closure (left/right monomial multiples) is what enforces the
correct `γ₂/γ₃` structure.

## Remaining work (the actual computation)

Construct the **full two-sided ideal through degree 3** over `ℚ`:

1. each relator's degree-2 and degree-3 part (raw Magnus), **plus**
2. the left/right degree-1 multiples `X_i·(deg-2 part)` and `(deg-2 part)·X_i`, **plus**
3. the abelianization-relations squared (which strip the symmetric component).

Then `R` (324 × 80) has the correct rank, the degree-2 commutator map `[·,·] : ℚ⁴ → Λ²ℚ⁴` mod
`R` has a **unique radical line** `c`, and the augmentation rank test
`rank(correction) vs rank([correction | −commutator])` decides the central Malcev lift.

This is a self-contained exact-rational SymPy computation; the ideal-closure step is the one
piece still to be implemented.
