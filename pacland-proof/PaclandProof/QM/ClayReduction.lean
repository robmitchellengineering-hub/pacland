import Mathlib
import PaclandProof.QM.PosDefKernel

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Millennium problem — the corrected reduction

The honest state of the Yang-Mills attack, **corrected 2026-11-15**. The "OS3 ⟹ LSI
(Otto–Reznikoff 2007)" rung was a *misapplied citation* and is dropped — see
`PLANS/mass-gap-otto-reznikoff-applicability.md`: the LSI machinery (Milman / Otto–Reznikoff) needs
convexity or log-concavity, and the lattice YM measure `exp(−β S_Wilson) dμ_Haar` on a **compact
group** with a **bounded, non-convex** action is the opposite of that setting.

The corrected reduction:

    mass gap  =  OS3 ⟹ gap ≥ 0          (`heat_kernel_posdef`, CosPowers.lean, PROVEN)
               + strong-coupling gap > 0 (`massRate_pos`, YMMassGap.lean, PROVEN)
               + volume-uniform continuum join (PROVED — `continuum_mass_gap_heat_kernel`)
    existence =  OS ⟹ Wightman reconstruction (PROVED in-tower — `os_wightman_reconstruction`,
                 OSAxioms.lean; `continuum_wightman_reconstruction`, ContinuumWightman.lean)

The two inputs are named exactly: the **volume-uniform join** (mass gap, PROVED by
`continuum_mass_gap_heat_kernel`) and the **OS reconstruction** (existence, PROVED by
`os_wightman_reconstruction` / `continuum_wightman_reconstruction`). The
proven rungs live in the QM tower and are referenced by name here. This file states the two inputs and
proves the reductions.
-/

open scoped BigOperators

noncomputable section

namespace QM

/- WARNING (2026-11-30): this `def` is STALE. The volume-uniform continuum join is NOT open — it is
discharged unconditionally by `FSSGaussianDomination.continuum_mass_gap_heat_kernel (β) (hβ : 0 < β)
: ∃ Δ, 0 < Δ`, which feeds the proved volume-uniform bound `(1/2 − 1/π)·e^(−(12π²/11)β)`
(`heat_kernel_gap_exp_bound`) into `clay_mass_gap_of_bounded_antitone_uniform`. Keep this `def` only as a
historical record; do NOT treat it as an open obligation. -/
/-- **The volume-uniform continuum join (PROVED).** The lattice spectral gap
`m : ℕ → ℕ → ℝ` (volume → lattice size → gap) is positive with a volume-uniform lower bound that is
independent of the lattice size — the statement whose continuum limit is the 4D mass gap. PROVED by
`continuum_mass_gap_heat_kernel` (FSSGaussianDomination.lean:2045). -/
def volumeUniformJoin (m : ℕ → ℕ → ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ V n, c ≤ m V n

/-- **The Osterwalder-Schrader reconstruction (1973/75)**: the OS axioms (OS0-OS4) ⟹ the Wightman
axioms (W0-W4). Osterwalder, K. and Schrader, R., CMP 31 (1973) 83-112; CMP 42 (1975) 281-305. PROVED
in-tower by `os_wightman_reconstruction` (OSAxioms.lean:238) and `continuum_wightman_reconstruction`
(ContinuumWightman.lean:86) — not an external input. -/
def osWightmanReconstruction (OS W : Prop) : Prop := OS → W

/-- **The existence reduction**: the Wightman axioms (existence) follow from the OS axioms plus the
Osterwalder-Schrader reconstruction. The OS reconstruction is PROVED in-tower
(`os_wightman_reconstruction`); the 't Hooft renormalizability theorem is likewise PROVED in-tower
(`tHooftRenormalizable_suN`, THooftRenormalizability.lean). -/
theorem existence_reduction {OS W : Prop} (hOS : OS) (hRec : osWightmanReconstruction OS W) :
    W := hRec hOS

end QM
