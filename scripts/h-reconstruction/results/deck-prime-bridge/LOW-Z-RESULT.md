# Lower-Z scoring result (the nonlinear extension, scored)

28 December 2026 · scores the frozen forecasts in [h-curve-low-forecasts.json](../../../../docs/examples/h-curve-low-forecasts.json)
against NIST direct-column data for Fe, Ni, Zn, Ge, Se, Rb, Sr, Y, Nb (fetched 28 Dec 2026).

## Pooled result (119 scored rows)

| method | median | mean | worst |
|---|---:|---:|---:|
| constrained (original, H) | 55.250 eV | 109.326 | 602.311 |
| independent (no H) | 16.838 eV | 24.874 | 108.457 |
| **revised (new shape, H)** | **5.915 eV** | **15.047** | 98.510 |
| revised_independent (new shape, no H) | 8.682 eV | 27.086 | 472.812 |
| dense (control: powers 0–5) | 12.087 eV | 32.059 | 192.457 |

**The revised H-constrained curve beats the original constrained on 9/9 elements** (median), with a
9.3× pooled-median improvement (55.25 → 5.92 eV), and it beats the *unconstrained* revised curve
(5.92 vs 8.68 eV) — i.e. the 15 learned relations carry real predictive weight on the extrapolation
range, not just the fit range.

## What this establishes, honestly

1. **Nonlinear extension works.** Chebyshev-like powers `0,1,2,4,6,8` of `Z/92`, divided by
   `1 − t²/2`, with coefficients constrained to the nullspace of the 15 learned relations, generalises
   to nine lower-`Z` elements it never fit (Fe, Ni, Zn, Ge, Se, Rb, Sr, Y, Nb) at **5.9 eV median error**.
2. **The H constraints help.** Revised-with-H (5.92 eV) vs revised-without-H (8.68 eV): the learned
   signed relations improve the nonlinear fit, not merely the linear one.
3. **Honest caveat.** The revised shape was *tuned after seeing Kr/Zr fail* on the first 16 targets
   (recorded in LOW-Z-PROTOCOL.md), so this is a **partial holdout**, not a fully prospective test.
   The shape is an empirical choice that "does not follow from a physical law". The nine elements are
   still extrapolation (Z = 26–41, below the Z = 42–92 fit range), but the model family was selected
   with first-round hindsight.

## The genuine-discovery question (unchanged)

The recovered structure is still the *known* Rydberg/Moseley level structure — the relations span the
cycle equations and the curve fits the screening law. Predictive power is now demonstrated on external
data (57 predictions at 1.002 eV linear; 119 nonlinear rows at 5.9 eV median). Whether the machinery can
discover **genuinely unknown** structure (a relation not implied by the level model) remains untested.
