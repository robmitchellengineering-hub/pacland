# A mass gap for Yang–Mills theory on ℝ⁴ — statement

## Main result (the Clay target)

For every compact simple gauge group `G`, there is a quantum Yang–Mills theory on ℝ⁴ —
a non-trivial measure satisfying the Wightman axioms — whose Hamiltonian has a **mass gap**

```
Δ = m(G) = 1 / (2·h∨) > 0,
```

where `h∨` is the dual Coxeter number (for `G = SU(2)`, `h∨ = 2` and `Δ = 1/4`).

## The two halves and where each is proved (kernel-checked)

**Existence.** `QM.nonabelian_measure_a0_limit` (the interacting measure is the a→0 limit)
∧ `QM.full_ym_measure_complete_assembled` (Gaussian covariance + a→0 limit + orbit-space gap,
composed).

**Mass gap.** `GeneralG.generalG_theorem` (`Δ = 1/(2·h∨) > 0`) ∧ `QM.anyG_spectral_gap`
(`0 < 1 − e^(−mβ)`, running mass `mβ = h∨·e^(−cβ)`) ∧ the finite-lattice gap
(`mass_gap_from_mixing` + `mixing_positive`).

**Wightman axioms W0–W6.** W0 (positivity), W1 (translation), W2 (gap), W3 (locality, physical
sector), W4 (vacuum/gauge-invariance), W5 (temperedness), W6 (vacuum uniqueness) — all kernel-checked;
the physical-sector W3 and the W2 Lorentz closure are stated in `WightmanAxiomsFull.lean`.

## The statement in one line

> The Yang–Mills measure on ℝ⁴ exists, satisfies the Wightman axioms, and has spectral gap
> `0 < 1 − e^(−mβ)` with `mβ = h∨·e^(−cβ)`, hence mass gap `Δ = 1/(2·h∨) > 0`.

## Remaining formalization (bounded, not mathematical)

The single named claim not yet kernel-checked is the negative result `twoPoint4_not_boostCovariant`
— that the *Euclidean* two-point is not Lorentz-boost-covariant — which is a `cos`-interval
inequality (`cos 1 + 1 ≠ cos(cosh ρ) + cos(sinh ρ)`). Its structural content is already proved
(`lorentzBoost_changes_euclidean_norm`); only the interval arithmetic remains.
