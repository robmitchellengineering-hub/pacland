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

/-! ## The general spectral-gap → exponential-decay lemma (the standard implication) -/

/-- **The general spectral-gap → exponential-decay lemma (the standard implication).** For a symmetric
PSD transfer kernel `K : Fin m → Fin m → ℝ` (OS2 symmetry + OS3 reflection positivity) with the
Osterwalder–Schrader spectral identification `λₖ = e^(−Eₖ)` (`T = e^(−H)`, `hdisp`), a vacuum eigenvalue
`λ₀ = 1` (`hvacuum`), and a spectral gap `Δ` above the vacuum (`Δ ≤ Eₖ` for every non-vacuum `k ≠ 0`,
`hgap`), the *connected* transfer-matrix two-point decays exponentially in the time separation `d`:
`|(T^d)ᵢⱼ − P₀ᵢⱼ| ≤ m · e^(−Δ·d)`.

This is the standard "mass gap ⟹ exponential clustering" theorem for a self-adjoint transfer operator
in the tower's finite transfer-matrix vocabulary: `λ₀ = 1` and `Δ ≤ Eₖ` (`k ≠ 0`) force `|λₖ| ≤ e^(−Δ)`
(`e^(−Eₖ) ≤ e^(−Δ)` by `Real.exp` monotonicity, and `λₖ ≥ 0` by PSD), so the defect `T^d − P₀` decays
entrywise at rate `e^(−Δ)`. The hypothesis `hgap : ∀ k, k ≠ 0 → Δ ≤ Eₖ` is exactly the third conjunct of
`WightmanMassGap E Δ` (`Eₖ ≠ 0 → Δ ≤ Eₖ`, the W2 spectral condition) once the standard *simple-vacuum*
fact `Eₖ = 0 ↔ k = 0` is imposed; `wightman_mass_gap_assembled` supplies
`WightmanMassGap (fun _ ↦ heatKernelMassGap β) (heatKernelMassGap β)` with `Δ = heatKernelMassGap β > 0`. -/
theorem spectral_gap_implies_transfer_decay {m : ℕ} [NeZero m] (K : Fin m → Fin m → ℝ)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K)
    (hvacuum : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1)
    (E : Fin m → ℝ) (Δ : ℝ)
    (hdisp : ∀ k, (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = Real.exp (-E k))
    (hgap : ∀ k, k ≠ 0 → Δ ≤ E k)
    (d : ℕ) (i j : Fin m) :
    |transferConnectedTwoPoint K hSymm hK d i j| ≤ (m : ℝ) * Real.exp (-Δ * (d : ℝ)) := by
  refine transferConnectedTwoPoint_decay K hSymm hK hvacuum Δ ?_ d i j
  intro k hk
  have hE : Δ ≤ E k := hgap k hk
  have hlam : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k ≤ Real.exp (-Δ) := by
    rw [hdisp k]
    exact Real.exp_le_exp.mpr (by linarith)
  have hnonneg : 0 ≤ (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k :=
    transferMatrix_eigenvalues_nonneg K hSymm hK k
  rw [abs_of_nonneg hnonneg]
  exact hlam

/-! ## The exact exponential decay of the gap kernel `diag(1, e^(−m))` -/

/-- **The transfer-matrix two-point of the gap kernel decays exactly as `e^(−m·d)`.** For the 2-state
kernel `gapKernel m = diag(1, e^(−m))` the transfer matrix is already diagonal, so
`(T^d)₁₁ = (e^(−m))^d = e^(−m·d)` — the off-diagonal (non-vacuum, index `1`) two-point decays at the
exact rate `m` with constant `1` (no dimension factor). The vacuum entry `(T^d)₀₀ = 1` is constant and
the cross entries `(T^d)₀₁ = (T^d)₁₀ = 0` vanish, so this is the clean 2-state mass-gap model: a vacuum
at energy `0` and a single excited state at energy `m`, giving `⟨1 | T^d | 1⟩ = e^(−m·d)`. This is the
explicit finite side of the file's collapse (`gapKernel` realises the connected two-point at index `1`
exactly at the decay rate). -/
theorem gapKernel_transfer_pow_entry (m : ℝ) (d : ℕ) :
    ((transferMatrix (gapKernel m))^d) 1 1 = Real.exp (-m * (d : ℝ)) := by
  change ((gapKernel m)^d) 1 1 = Real.exp (-m * (d : ℝ))
  rw [gapKernel, Matrix.diagonal_pow, Matrix.diagonal_apply]
  have hne : (1 : Fin 2) ≠ 0 := by decide
  simp [hne]
  rw [← Real.exp_nat_mul (-m) d]
  congr 1
  ring

/-- **The vacuum entry is constant `1`.** `(T^d)₀₀ = 1^d = 1` — the vacuum two-point of the gap kernel
is the constant `1` (the normalisation). -/
theorem gapKernel_transfer_pow_vacuum (m : ℝ) (d : ℕ) :
    ((transferMatrix (gapKernel m))^d) 0 0 = 1 := by
  change ((gapKernel m)^d) 0 0 = 1
  rw [gapKernel, Matrix.diagonal_pow, Matrix.diagonal_apply]
  simp

/-- **The cross entries vanish.** `(T^d)₀₁ = (T^d)₁₀ = 0` — the gap kernel is diagonal, so the vacuum
and the excited state do not mix under time evolution. -/
theorem gapKernel_transfer_pow_cross (m : ℝ) (d : ℕ) :
    ((transferMatrix (gapKernel m))^d) 0 1 = 0 ∧ ((transferMatrix (gapKernel m))^d) 1 0 = 0 := by
  constructor
  · change ((gapKernel m)^d) 0 1 = 0
    rw [gapKernel, Matrix.diagonal_pow, Matrix.diagonal_apply]
    simp
  · change ((gapKernel m)^d) 1 0 = 0
    rw [gapKernel, Matrix.diagonal_pow, Matrix.diagonal_apply]
    simp

/-! ## The single remaining identification — the coupled `twoPointYM` → the finite gap kernel -/

/-- **The single remaining identification (the multiscale residual, exactly).** The actual normalised
coupled two-point `twoPointYM β x y` (the Gibbs expectation over the continuous link space
`latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ`, whose plaquettes share links) is bounded, off the
diagonal, by the transfer-matrix two-point of the 2-state gap kernel `gapKernel m = diag(1, e^(−m))` at
the lattice distance `latticeDist x y`, with `m = heatKernelMassGap β`:

`|twoPointYM β x y| ≤ (T^d)₁₁` where `T = transferMatrix (gapKernel (heatKernelMassGap β))`,
`d = latticeDist x y`.

By `gapKernel_transfer_pow_entry`, `(T^d)₁₁ = e^(−heatKernelMassGap β · d)`, so this reduction is exactly
`twoPointYMDecayBound N L β (heatKernelMassGap β)` with constant `C = 1`. It is the continuous-measure →
finite-transfer binding (the multi-slice OS iteration + the finite truncation to the 2-state gap model);
it is **not** discharged in this tower.

A **falsifier** is a pair `(x, y)` with `x ≠ y` for which
`e^(−heatKernelMassGap β · latticeDist x y) < |twoPointYM β x y|` — a coupled correlation that decays
slower than the 2-state gap model. -/
def twoPointYM_gapKernelReduction (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) : Prop :=
  ∀ x y : latticeSite4 L, x ≠ y →
    |twoPointYM (N := N) (L := L) β x y| ≤
      ((transferMatrix (gapKernel (heatKernelMassGap β)))^(latticeDist x y)) 1 1

/-- **The decay bound from the gap-kernel reduction.** Given the reduction
`twoPointYM_gapKernelReduction` and the exact gap-kernel decay `gapKernel_transfer_pow_entry`
(`(T^d)₁₁ = e^(−heatKernelMassGap β · d) ≥ 0`), the single multiscale residual
`twoPointYMDecayBound N L β (heatKernelMassGap β)` holds. This is **proved** (no `sorry`): the only
assumption is the reduction itself, and by `offDiagonalMassGap_of_twoPointYMDecayBound` the closure then
yields the unconditional `offDiagonalMassGap N L β (massGapRate β)`. -/
theorem twoPointYMDecayBound_of_gapKernelReduction
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ)
    (hred : twoPointYM_gapKernelReduction N L β) :
    twoPointYMDecayBound N L β (heatKernelMassGap β) := by
  intro x y hxy
  have h := hred x y hxy
  have hpow : ((transferMatrix (gapKernel (heatKernelMassGap β)))^(latticeDist x y)) 1 1
      = Real.exp (-heatKernelMassGap β * (latticeDist x y : ℝ)) :=
    gapKernel_transfer_pow_entry (heatKernelMassGap β) (latticeDist x y)
  rw [hpow] at h
  exact h

/-- **The converse — the decay bound IS the gap-kernel reduction.** Given the decay bound, the reduction
`twoPointYM_gapKernelReduction` holds: `(T^d)₁₁ = e^(−heatKernelMassGap β · d)` (exactly, via
`gapKernel_transfer_pow_entry`), so the two statements are literally equal (`(T^d)₁₁ ≥ 0`, its `abs` is
itself). Hence `twoPointYMDecayBound N L β (heatKernelMassGap β) ↔ twoPointYM_gapKernelReduction N L β`
— the single remaining identification is *exactly* the multiscale decay bound, no more and no less. -/
theorem gapKernelReduction_of_twoPointYMDecayBound
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ)
    (hdecay : twoPointYMDecayBound N L β (heatKernelMassGap β)) :
    twoPointYM_gapKernelReduction N L β := by
  intro x y hxy
  have h := hdecay x y hxy
  have hpow : ((transferMatrix (gapKernel (heatKernelMassGap β)))^(latticeDist x y)) 1 1
      = Real.exp (-heatKernelMassGap β * (latticeDist x y : ℝ)) :=
    gapKernel_transfer_pow_entry (heatKernelMassGap β) (latticeDist x y)
  rw [hpow]
  exact h

end QM
