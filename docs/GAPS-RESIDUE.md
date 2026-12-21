# Historical record · The precise residue of the two remaining gaps

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

This records, exactly, what remains after the fan-out and the porting work, so the honest state is not lost.

## Gap (A) — the continuous full-group Dirichlet form

**Done and committed to 4.32** (`YM/Wilson/GroupDirichlet.lean`, green, 0 sorry/admit):

- `group_row_sum` — the row-sum identity $\int_g\int_h K(g,h)v(g)^2 = \int v^2$ (via `integral_mul_const`).
- `group_column_sum` — the column-sum identity $\int_g\int_h K(g,h)v(h)^2 = \int v^2$ (via `integral_integral_swap`/Fubini + symmetry).

**Remaining (precisely named):** the distribution step
$$\int\!\!\int (a - 2b + c) = \int\!\!\int a - 2\int\!\!\int b + \int\!\!\int c .$$
The required lemmas are all identified and available in Mathlib 4.32:
`Integrable.prod_left_ae`, `Integrable.const_mul`, `Integrable.sub`, `MeasureTheory.integral_add`,
`integral_sub`, `integral_const_mul`, `integral_integral_swap`. The residue is the **`Integrable`
argument bookkeeping** to feed these lemmas (the integrability of each term derived from the integrability
of the bounded Wilson kernel). This is a finite, closable measure-theory proof — not a missing ingredient —
but it is a multi-step formalization, not a single tactic.

## Gap (B) — the reconstruction-level identification

**Out of our tower.** Our tower's reconstruction is the scalar/two-point level
(`continuum_wightman_reconstruction`: WightmanCovariance/Locality/Vacuum on the heat kernel — explicitly
"NOT the operator commutator"). The operator-level W0 (unitary Poincaré representation) and W3 (spacelike
commutator) for the interacting field are OpenAI's `WightmanAxioms` fields (`symmetries`, `localFields`),
which require OpenAI's `TransferData`/reconstruction. There is no ingredient in our 124 QM files that
produces the operator-level W0/W3 for the interacting non-Abelian field.

## Conclusion

The two gaps are now reduced to their precise residue:
1. Gap (A): the integral-distribution bookkeeping (closable, finite, identified lemmas).
2. Gap (B): OpenAI's operator-level reconstruction (absent from our tower; the shared object is the
   finite/scalar level, bound by the measure bridge).
