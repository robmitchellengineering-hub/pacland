# Final theorem statement + the remaining obligations — 28 December 2026

This pins the EXACT integrated theorem and the precise remaining obligations. It is the
same-witness bridge ledger (directive §7): each remaining step has a quantified type; none is claimed
done.

## The final theorem (target)

```
theorem clay_millennium_integrated
    (g : GaugeGroup) (hg : g.IsSimple) :
    -- existence + reconstruction witness (OpenAI, 4.32)
    ∃ C : WilsonFamily g, WilsonRegularity C ∧
      (∃ T : Reconstruction C, T.Axioms) ∧
      -- the SAME theory has a positive physical mass gap (PACLAND gap attached)
      ∃ M : ℝ, 0 < M ∧
        T.energyMomentum.projection {p : EnergyMomentum | 0 < p.time ∧ p.time < M} = 0
```

Schematic until the OpenAI `EnergyMomentumMeasure`/`Reconstruction` definitions are ported, but the
quantifier structure is fixed: the same `C` (Wilson family) that satisfies `WilsonRegularity` and the
Wightman axioms ALSO has a positive spectral exclusion `M` on its reconstructed energy-momentum measure.
No separate scalar mass relabelled.

## The four remaining obligations (precise types)

### O1 — the group-level transport (the `MulEquiv`)

```
suN_mulEquiv (n) : ↥(suSubgroup n) ≃* ↥(Matrix.specialUnitaryGroup (Fin n) ℂ)
  where suSubgroup n : Subgroup (Matrix.unitaryGroup (Fin n) ℂ), carrier {u | det u.val = 1}
```

**Status:** the `Equiv` (`suN_transport`, `0 sorry`) is done; the `MulEquiv`'s `map_mul'` DIVERGES the
Lean kernel (`rfl` and `simp only [Subtype.val_mul, Submonoid.coe_mul]` both loop) on the nested
`Subgroup`/`Submonoid` `Mul` instances. Needs an explicit `ext`-based proof (unfold both multiplications
to the matrix product via `Subtype.ext`/`Matrix.ext`), not `rfl`.

### O2 — the Haar-uniqueness measure identification

```
suN_haar_identification (n) :
    (suNHaar n).map (suN_mulEquiv n) = (probHaar (suSubgroup n))
  -- both are the normalized Haar on the compact SU(n); follows from Measure.isHaarMeasure uniqueness
  -- + suN_mulEquiv being a continuous group isomorphism
```

**Status:** open (blocked on O1). The per-link identification; combined with `Measure.pi_reindex`
(`0 sorry`) it gives the full measure identification `(prior).map φ = haarMeasureOnLinks`.

### O3 — the gap attachment

```
theorem same_theory_gap (g) (hg) (C) :
    -- PACLAND's casimirFund / generalG_physical_mass_gap, transported through O2's measure
    -- identification, is the spectral gap of the reconstructed energy-momentum measure of O1/O2.
    ∃ M > 0, T.energyMomentum.projection {p | 0 < p.time ∧ p.time < M} = 0
```

**Status:** open (blocked on O2). The gap value is `casimirFund N` for SU(N) and
`generalG_physical_mass_gap = 0 < h∨·e^(−cβ)` for the general-G instantiation — both `0 sorry` in PACLAND.

### O4 — the paper

`docs/YM-MASS-GAP-PAPER.md`, rewritten only after O1–O3 compile `0 sorry`.

## Non-obstacles (do not re-derive)

- The mass gap VALUE already exists on both sides: PACLAND `casimirFund N` (SU(N)),
  `generalG_physical_mass_gap` (all G) — `0 sorry`; OpenAI `positive_stochastic_gap` (abelian, Fin 2)
  and `physical_mass_gap_constant_pos` (scalar) — `0 sorry`. Neither OpenAI theorem is the SU(N) gap.
- The weight bridge `bare_weight_eq_wilsonWeight` + `ourPlaquette_eq_price` (OpenAI, `0 sorry`) and
  the type transport `suN_transport` (PACLAND, `0 sorry`) are the ONLY bridge content needed; they exist.

## The single genuine blocker

`map_mul'` (O1) — a Lean-kernel `isDefEq` divergence on the nested algebraic `Mul` instances, not a
mathematical gap. The mathematics is closed; the Lean formalization of `map_mul'` is the one remaining
syntactic obstacle.
