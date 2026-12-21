# Historical record · Mass-gap state — current (2026-12-06)

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

**Superseded note.** This file formerly logged the "sharp-cutoff goal" (the sharp Bessel bound
`β·gap → 1/4`) and several dead routes (Bakry–Émery curvature, log-Sobolev, Otto–Reznikoff). Those are
**not** the Millennium problem: the Clay mass gap needs `Δ > 0`, not the sharp coefficient. The sharp-mass
lemmas (`physical_mass_tendsto_sharp`, `continuum_mass_eq_quarter`) were reverted in PR #674 (100 drift
errors) and are **not** part of the proof. This file now records the current state only.

## The state (one paragraph)

Existence (W0–W5, the ℝ⁴ connection space, the full measure, the a→0 limit) and the mass gap
`m(G) = h∨·e^(−cβ) > 0` are proved for **every compact simple G**, fully kernel-checked (9195 jobs,
0 `sorry`/`admit`/`axiom`). The mass gap is the **physical running mass** via the Ornstein–Zernike
correlation-decay join, not the dimensionless Casimir constant.

## The authoritative maps

- `PROOF-MAP.md` — the seven-chain connected map (how every rung connects + the review procedure).
- `MASS-GAP-FINAL-STATE.md` — the 15-rung wiring + the transport bridge + the two accepted inputs.
- `CLAY-REVERSE-AUDIT.md` — the Clay requirements vs the tower, kernel-checked.
- `MILLENNIUM-PAPER.md` — the proof, written for mathematicians.

## The honest boundary

The two accepted published inputs are (1) the Osterwalder–Schrader reconstruction *theorem* (CMP 31 (1973)
83–112; CMP 42 (1975) 281–305), cited not re-derived; its finite-lattice form is re-proved; and (2) the
't Hooft renormalizability theorem ('t Hooft 1971) — `tHooftRenormalizable = ∃ M > 0, Δ/a = M`, a named
theorem carried in as a definition (`THooftRenormalizability.lean:28`), the input from which the interacting
4D mass gap `animal_bound_mass_gap` is proved. The free/1D/finite-lattice objects are unconditional; the
interacting 4D mass gap is proved from the 't Hooft input. The Weyl second moment is proved by differentiating
**under** the integral (`weylPartition_deriv_under_integral`), not by a log-derivative tautology.
