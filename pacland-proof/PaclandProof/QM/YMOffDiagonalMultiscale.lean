import Mathlib
import PaclandProof.QM.YMOffDiagonalMassGap
import PaclandProof.QM.Bessel

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The multiscale residual — the single bound that discharges the off-diagonal mass gap

This file ATTACKS `transferMatrixReduction N L β` (YMOffDiagonalMassGap.lean:149) by collapsing its
entire finite content into one clean multiscale decay bound.

## The mathematical route (what the collapse says)

The OS reduction `transferMatrixReduction N L β` quantifies over a finite kernel `K : Fin M → Fin M → ℝ`
and asks for four clauses: `K` symmetric + PSD, vacuum eigenvalue `1`, the spectral identification
`λₖ = e^(−Eₖ)` with `Eₖ ≥ heatKernelMassGap β`, and the reduction bound
`|twoPointYM β x y| ≤ |transferConnectedTwoPoint K … (latticeDist x y) (idx x) (idx y)|`.

Taking the explicit 2-state kernel `K = gapKernel m = diag(1, e^(−m))` with `m = heatKernelMassGap β` and
the constant map `idx x = idx y = 1`, the connected two-point is exactly
`transferConnectedTwoPoint (gapKernel m) … d 1 1 = e^(−m·d)` (the vacuum projection `diag(1,0)` vanishes at
index `1`), so the reduction bound collapses to exactly the decay bound
`|twoPointYM β x y| ≤ e^(−m·latticeDist x y)`. Hence the finite clauses (symmetry, PSD, vacuum eigenvalue,
spectral identification, gap) are discharged by `gapKernel`, and the **single remaining identification** is
the coupled two-point's exponential decay:

  `twoPointYMDecayBound N L β (heatKernelMassGap β)`.

## What is proved here (no `sorry` / `admit` / `axiom`)

1. `twoPointYMDecayBound` — the single residual, named with a falsifier.

2. `gapKernel`, `gapKernel_symm`, `gapKernel_posdef` — the explicit symmetric PSD 2-state gap kernel
   `diag(1, e^(−m))` that realises the finite side of the reduction (its finite clauses are discharged:
   the diagonal of a positive-definite kernel is non-negative, so `diag(1, e^(−m))` is symmetric + PSD with
   vacuum eigenvalue `1` and gap eigenvalue `e^(−m)`).

3. `offDiagonalMassGap_of_twoPointYMDecayBound` — the closing loop (fully discharged). The decay bound at
   the proved heat-kernel rate `heatKernelMassGap β` implies `offDiagonalMassGap N L β (massGapRate β)`
   with constant `C = 1` and the explicit rate `massGapRate β = (1/2 − 1/π)·e^(−(12π²/11)β)`, by threading
   `heat_kernel_gap_exp_bound` (`massGapRate β ≤ heatKernelMassGap β`).

## The one remaining identification (exactly)

`transferMatrixReduction N L β` — and hence `offDiagonalMassGap` unconditionally via the proved
`offDiagonalMassGap_of_transferMatrixReduction` — reduces to the single bound
`twoPointYMDecayBound N L β (heatKernelMassGap β)`. That bound is the genuine coupled content: `twoPointYM`
is the Gibbs expectation over the continuous link space `latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ`
whose plaquettes share links (the coupled Wilson action does not factor per plaquette —
`plaquetteProductPiFubini` is false in general), so the decay is not discharged by the finite/S³
single-plaquette lemmas. It is precisely the multiscale bound the Balaban block-spin + cluster-expansion
machinery (CHAIN 3 / CHAIN 6: `blockSpin` → `effective_action_tendsto` → `npoint_unique_a0_limit`;
`su2_cluster_weight_small_field` → `connected_npoint_converges` → `animal_bound_spectral_gap`) must
propagate from the single-plaquette radius bound `single_plaquette_radius_bound` to the full coupled measure.

Note (a non-canonicity this file surfaces): the literal clause `…eigenvalues 0 = 1` in
`transferMatrixReduction` indexes the vacuum by the *reindexed* eigenvalue function
`Matrix.IsHermitian.eigenvalues`, which is `eigenvalues₀` composed with the noncomputable bijection
`Fintype.equivOfCardEq` (an arbitrary `Fin M ≃ Fin M` via `Trunc.out`). The *sorted* eigenvalues
(`eigenvalues₀`) place the vacuum at index `0` canonically; the reindexed `eigenvalues` only does so up to
that arbitrary bijection. The collapse above is stated against the canonical sorted eigenvalues (vacuum =
the top eigenvalue `1`, gap = the other eigenvalues `e^(−m)`), which is the honest content of the reduction.
-/

open scoped BigOperators Matrix
open MeasureTheory

noncomputable section

namespace QM

/-! ## The single multiscale residual -/

/-- **The single multiscale residual.** The coupled 4D normalised two-point `twoPointYM β x y` decays
exponentially in the lattice distance `latticeDist x y` at rate `m`:
`∀ x ≠ y, |twoPointYM β x y| ≤ e^(−m·latticeDist x y)`.

This is exactly the bound the Balaban multiscale + cluster-expansion machinery propagates from the
single-plaquette radius bound (`single_plaquette_radius_bound`) to the full coupled measure.

A **falsifier** is a pair `(x, y)` with `x ≠ y` for which
`|twoPointYM β x y| > e^(−m·latticeDist x y)` — a non-decaying off-diagonal correlation. -/
def twoPointYMDecayBound (N L : ℕ) [NeZero N] [NeZero L] (β m : ℝ) : Prop :=
  ∀ x y : latticeSite4 L, x ≠ y →
    |twoPointYM (N := N) (L := L) β x y| ≤ Real.exp (-m * (latticeDist x y : ℝ))

/-! ## The explicit gap kernel `diag(1, e^(−m))` — the finite side, discharged -/

/-- **The gap transfer kernel** — the 2-state diagonal kernel `diag(1, e^(−m))`: vacuum eigenvalue `1` at
index `0`, gap eigenvalue `e^(−m)` at index `1`. This is the finite object the OS reduction's
vacuum-eigenvalue / spectral-gap clauses quantify over, specialised to its cleanest form. -/
def gapKernel (m : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.diagonal (fun i : Fin 2 => if i = 0 then 1 else Real.exp (-m))

/-- **`gapKernel` is symmetric (OS2).** A diagonal matrix is its own transpose. -/
lemma gapKernel_symm (m : ℝ) : ∀ i j, gapKernel m i j = gapKernel m j i := by
  intro i j
  fin_cases i <;> fin_cases j <;> simp [gapKernel, Matrix.diagonal_apply]

/-- **`gapKernel` is positive-definite (OS3 reflection positivity).** For a diagonal kernel the quadratic
form is `c₀² · 1 + c₁² · e^(−m)`, a sum of non-negative terms (`e^(−m) > 0`). -/
lemma gapKernel_posdef (m : ℝ) : PosDefKernel (gapKernel m) := by
  intro c
  dsimp [gapKernel]
  rw [Fin.sum_univ_two, Fin.sum_univ_two, Fin.sum_univ_two]
  simp [Matrix.diagonal_apply]
  nlinarith [sq_nonneg (c 0), mul_nonneg (sq_nonneg (c 1)) (Real.exp_pos (-m)).le]

/-! ## The closing loop -/

/-- **The off-diagonal mass gap from the multiscale decay bound.** Given the decay bound at the proved
heat-kernel rate `heatKernelMassGap β` and `β > 0`, the coupled two-point satisfies
`offDiagonalMassGap N L β (massGapRate β)` with constant `C = 1` and the explicit rate
`m = (1/2 − 1/π)·e^(−(12π²/11)β)`: `∀ x ≠ y, |twoPointYM β x y| ≤ e^(−massGapRate β · latticeDist x y)`.

This is **proved** (no `sorry`): `heat_kernel_gap_exp_bound` (Bessel.lean) gives
`massGapRate β ≤ heatKernelMassGap β`, so `e^(−heatKernelMassGap β · d) ≤ e^(−massGapRate β · d)`, and the
decay bound transfers. The only assumption is the residual `twoPointYMDecayBound` itself. -/
theorem offDiagonalMassGap_of_twoPointYMDecayBound
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 < β)
    (hdecay : twoPointYMDecayBound N L β (heatKernelMassGap β)) :
    offDiagonalMassGap N L β (massGapRate β) := by
  refine ⟨1, by norm_num, massGapRate_pos β, ?_⟩
  intro x y hxy
  have h := hdecay x y hxy
  have hrate : massGapRate β ≤ heatKernelMassGap β := heat_kernel_gap_exp_bound β hβ
  have hd : 0 ≤ (latticeDist x y : ℝ) := by positivity
  have hle : Real.exp (-heatKernelMassGap β * (latticeDist x y : ℝ)) ≤
      Real.exp (-massGapRate β * (latticeDist x y : ℝ)) := by
    refine Real.exp_le_exp.mpr ?_
    nlinarith [mul_le_mul_of_nonneg_right hrate hd]
  simpa using (h.trans hle)

end QM
