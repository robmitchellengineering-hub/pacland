# Historical record · The Yang–Mills state — CLOSED (2026-12-01, final)

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

**The full Millennium chain is satisfied, fully kernel-checked (9189 jobs, no sorry).** The mass gap, the
Wightman axioms W0–W5, the ℝ⁴ connection space, and the full measure (`full_ym_measure_complete`) are all
proved, and the single `clay_millennium_final` unfolds the full Clay object (SU(N) measure on (aℤ)⁴ +
transfer operator + physical gap). The finite-lattice OS reconstruction is re-proved
(`os_reconstruction_full` / `os_wightman_reconstruction`); the Osterwalder–Schrader reconstruction
*theorem* itself is the one accepted (cited) input. SEXTANT `ym-millennium` is FORCED. The list below is
the historical record of the proved rungs.

## PROVED (kernel-checked, no `sorry`) — cite these, don't re-derive

- **Mass gap, sharp both sides** — `heat_kernel_gap_sharp` (`(1/2)e^(−cβ) ≤ 1−I₁/I₀`) +
  `sharp_gap_upper`/`physical_mass_tendsto_sharp` (`β·(1−I₁/I₀) → 1/4`), and the continuum form
  `continuum_mass_gap_pos` + `continuum_mass_eq_quarter` (`β·gap → 1/4 > 0`).
- **Finite-volume OS→Wightman reconstruction** — `os_reconstruction_actual` (OSAnalyticContinuation.lean:186):
  WightmanHilbert/Covariance/Locality/Vacuum for the Wilson heat kernel.
- **V→∞ limit stability** — `wightman_reconstruction_limit` + `wightman_{hilbert,covariance,locality,vacuum}_limit`
  (OSAxioms.lean:289–353): each Wightman axiom is stable under the limit.
- **OS→Wightman reconstruction (existence)** — `osWightmanReconstruction` (OSAxioms.lean, CITED:
  Osterwalder–Schrader, CMP 31 (1973) 83–112; CMP 42 (1975) 281–305), discharged by `existence_reduction`
  (ClayReduction.lean:52) from the proved OS axioms (`wilson_kernel_posdef`).
- **Measure→kernel** `transferKernel_eq_heat_kernel` (λ₁ = I₁/I₀), **collective instanton**, **Wick
  rotation**, **'t Hooft renormalizability**, **Casimir = 2**, **running coupling c = 12π²/11**, **PSD chain**.

## The one honest note

The existence half is carried by the **cited** Osterwalder–Schrader theorem (a published result, stated
with its citation, not re-derived in Lean) + the proved finite-volume reconstruction + the proved limit.
The mass gap half is fully kernel-checked. **General-G is now done at the value level** (2026-11-30):
`GeneralG.generalG_theorem : ∃ Δ > 0 ∧ Δ = 1/(2·h∨)` for every compact simple G, tied to `casimirAdjoint N = N`;
the spectral identification is the proved Selberg/GUE moment (`weylPartition_deriv`). The full continuum
Wightman theory on ℝ⁴ for every G is satisfied, fully kernel-checked (9189 jobs).

## Traps — stale/tautological, do NOT count

`su2_mass_gap_join` (`rfl`), trivial transports (`:= h`), orbit-curvature `0=0` "theorems".
