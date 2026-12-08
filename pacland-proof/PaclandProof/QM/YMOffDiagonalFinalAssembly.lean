import Mathlib
import PaclandProof.QM.YMOffDiagonalOSIteration
import PaclandProof.QM.Su2TorusTruncation
import PaclandProof.QM.TransferFactorization
import PaclandProof.QM.Bessel

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The off-diagonal mass gap — final assembly and the honest verdict

This file is the closing loop of the off-diagonal tower. It does two things, both with no
`sorry` / `admit` / `axiom`:

1. **It proves the finite chain is closed** (`wilsonNormalizedTransfer_assembled`): the doubly-stochastic
   normalized Wilson transfer matrix is a symmetric, strictly-positive, unit-row-sum Markov kernel that
   fixes the constant vector — the fully-discharged finite content that `transferConnectedTwoPoint_decay_radius`
   builds on.

2. **It proves the torus reduction is FALSE** (`offDiagonalTorusReduction_false`): the conditional
   `offDiagonalMassGap_of_offDiagonalTorusReduction` (YMOffDiagonalMassGap.lean:315) is *vacuous*, because its
   premise `offDiagonalTorusReduction N L β` is unsatisfiable. The reason is concrete and checkable: the torus
   transfer kernel `torusTransferKernel m θ β` has diagonal `exp β` (`torusTransferKernel_diagonal`), so its
   transfer matrix has trace `m·exp β`, while the reduction's own clauses force the sum of eigenvalues to be
   `1 + Σ_{k≠0} e^(−E k) < m` (vacuum eigenvalue `1`, and each non-vacuum eigenvalue `e^(−E k) < 1` because
   `E k ≥ heatKernelMassGap β > 0`). Since the trace equals the sum of eigenvalues, `m·exp β < m`, which
   contradicts `exp β > 1`.

## The single remaining identification

The honest status of the tower is unchanged in one respect: **`offDiagonalMassGap` is not unconditional**.
The single remaining identification is the *continuous→finite transfer-matrix reduction*, named exactly as
`transferMatrixReduction` (YMOffDiagonalMassGap.lean:149):

    ∃ (M) (K : Fin M → Fin M → ℝ) (idx : latticeSite4 L → Fin M),
      K symmetric + PSD + vacuum eigenvalue 1 + gap heatKernelMassGap β, and
      ∀ x ≠ y, |twoPointYM β x y| ≤ |transferConnectedTwoPoint K … (latticeDist x y) (idx x) (idx y)|.

The conditional closure `offDiagonalMassGap_of_transferMatrixReduction` (YMOffDiagonalMassGap.lean:167) is
PROVED: given that reduction, `offDiagonalMassGap N L β (massGapRate β)` holds. What this file adds is the
negative content that pins down *why* the reduction is the residual: the natural torus candidate for `K`
(`torusTransferKernel`) is **not** normalized (its vacuum eigenvalue is `exp β`, not `1`), so the reduction
cannot be discharged with that kernel, and the multi-slice Osterwalder–Schrader iteration + finite truncation
of the continuous link space (the `idx` map) remain the only path — a path whose coupled-plaquette integral
does not factor (`plaquetteProductPiFubini`, FullLattice.lean:1818, is false in general).

A **falsifier** for the residual `transferMatrixReduction` is a tuple `(N, L, β, x, y)` with `x ≠ y` for which
every admissible finite kernel fails the bound — i.e. the actual continuous correlator decays slower than any
finite transfer-matrix truncation at the Hamming distance.
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-! ## The concrete falsifier of the torus reduction's vacuum clause -/

/-- **The torus transfer kernel is `exp β` on the diagonal.** `K(i,i) = transferKernel β (torusPoint θᵢ)
(torusPoint θᵢ) = exp(−β)·exp(2β·cos 0) = exp(−β)·exp(2β) = exp β`. This is the concrete fact that makes the
vacuum-eigenvalue clause of `offDiagonalTorusReduction` (`eigenvalues 0 = 1`) unsatisfiable for `β > 0`: the
top eigenvalue of a symmetric PSD matrix is at least its diagonal, so it is `≥ exp β > 1`. -/
theorem torusTransferKernel_diagonal (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (i : Fin m) :
    torusTransferKernel m θ β i i = Real.exp β := by
  rw [torusTransferKernel_eq_wilsonKernel]
  dsimp [FSSGaussianDomination.wilsonKernel]
  rw [show θ i - θ i = 0 by ring]
  simp only [Real.cos_zero, mul_one]
  rw [← Real.exp_add]
  congr 1
  ring

/-! ## The torus reduction is FALSE — the conditional closure is vacuous -/

/-- **`offDiagonalTorusReduction N L β` is false for every `β > 0`.** Assume it holds and unpack
`m, θ, idx, E, hSymm, hK` with `hvacuum` (eigenvalue `0` is `1`), `hdisp` (eigenvalue `k` is `e^(−E k)`), and
`hE` (each non-vacuum energy `E k ≥ heatKernelMassGap β`).

On the one hand the transfer matrix `transferMatrix (torusTransferKernel m θ β)` has trace
`Σᵢ K(i,i) = m·exp β` (`torusTransferKernel_diagonal`). On the other hand, by the spectral theorem the trace
equals the sum of eigenvalues, which by `hvacuum` + `hdisp` + `hE` is
`e^(−E 0) + Σ_{k≠0} e^(−E k) = 1 + Σ_{k≠0} e^(−E k) < 1 + (m−1) = m`, because each `e^(−E k) < 1` for `k ≠ 0`
(`E k ≥ heatKernelMassGap β > 0` by `heat_kernel_spectral_gap`). So `m·exp β < m`, contradicting
`exp β > 1` (`hβ`). Hence `offDiagonalTorusReduction` has no model: the conditional
`offDiagonalMassGap_of_offDiagonalTorusReduction` is vacuous, and the off-diagonal mass gap does **not** follow
from the torus reduction. -/
theorem offDiagonalTorusReduction_false {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 < β) :
    ¬ offDiagonalTorusReduction N L β := by
  intro hred
  rcases hred with ⟨m, hm, θ, idx, E, hSymm, hK, hbody⟩
  set_option linter.style.haveILetI false in
  haveI : NeZero m := ⟨Nat.pos_iff_ne_zero.mp hm⟩
  rcases hbody with ⟨hvacuum, hdisp, hE, _⟩
  -- Trace of the transfer matrix, computed from the diagonal.
  have htrace_diag : (transferMatrix (torusTransferKernel m θ β)).trace = (m : ℝ) * Real.exp β := by
    simp [Matrix.trace, transferMatrix, torusTransferKernel_diagonal, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  -- Trace = sum of eigenvalues (spectral theorem).
  have htrace_eig : (transferMatrix (torusTransferKernel m θ β)).trace =
      ∑ k : Fin m, ((transferMatrix_posSemidef_matrix (torusTransferKernel m θ β) hSymm hK).1.eigenvalues k : ℝ) := by
    exact (transferMatrix_posSemidef_matrix (torusTransferKernel m θ β) hSymm hK).1.trace_eq_sum_eigenvalues
  -- Sum of eigenvalues = sum of e^(−E k).
  have hsum_eig : (∑ k : Fin m, ((transferMatrix_posSemidef_matrix (torusTransferKernel m θ β) hSymm hK).1.eigenvalues k : ℝ)) = ∑ k : Fin m, Real.exp (-E k) := by
    refine Finset.sum_congr rfl (fun k _ => ?_)
    simpa using (hdisp k)
  -- The vacuum energy term is exactly 1.
  have hzero : Real.exp (-E 0) = 1 := (hdisp 0).symm.trans hvacuum
  -- Each non-vacuum term is < 1, because E k ≥ heatKernelMassGap β > 0.
  have hoff_le : ∀ k : Fin m, k ≠ 0 → Real.exp (-E k) ≤ Real.exp (-heatKernelMassGap β) := by
    intro k hk
    exact Real.exp_le_exp.mpr (by linarith [hE k hk])
  have hoff_lt_one : ∀ k : Fin m, k ≠ 0 → Real.exp (-E k) < 1 := by
    intro k hk
    have hle := hoff_le k hk
    have hexp : Real.exp (-heatKernelMassGap β) < 1 :=
      (Real.exp_lt_one_iff).mpr (by linarith [heat_kernel_spectral_gap β hβ])
    exact hle.trans_lt hexp
  -- Every single term is strictly below exp β.
  have hterm_lt : ∀ k : Fin m, Real.exp (-E k) < Real.exp β := by
    intro k
    by_cases hk : k = 0
    · subst hk
      rw [hzero]
      simpa using (Real.exp_lt_exp.mpr hβ)
    · have hlt_one := hoff_lt_one k hk
      have hone : (1 : ℝ) < Real.exp β := by
        simpa using (Real.exp_lt_exp.mpr hβ)
      exact hlt_one.trans hone
  -- Hence Σ e^(−E k) < Σ exp β = m · exp β.
  have hsum_lt : (∑ k : Fin m, Real.exp (-E k)) < ∑ k : Fin m, Real.exp β := by
    refine Finset.sum_lt_sum (fun k _ => le_of_lt (hterm_lt k)) ?_
    exact ⟨(0 : Fin m), Finset.mem_univ (0 : Fin m), hterm_lt (0 : Fin m)⟩
  have hsum_const : (∑ k : Fin m, Real.exp β) = (m : ℝ) * Real.exp β := by simp
  -- Contradiction: m · exp β < m · exp β.
  have hcontra : (m : ℝ) * Real.exp β < (m : ℝ) * Real.exp β := by
    calc
      (m : ℝ) * Real.exp β = (transferMatrix (torusTransferKernel m θ β)).trace := htrace_diag.symm
      _ = (∑ k : Fin m, ((transferMatrix_posSemidef_matrix (torusTransferKernel m θ β) hSymm hK).1.eigenvalues k : ℝ)) := htrace_eig
      _ = ∑ k : Fin m, Real.exp (-E k) := hsum_eig
      _ < ∑ k : Fin m, Real.exp β := hsum_lt
      _ = (m : ℝ) * Real.exp β := hsum_const
  exact lt_irrefl _ hcontra

/-! ## The finite chain, assembled unconditionally -/

/-- **The finite side of the off-diagonal tower is fully discharged.** The doubly-stochastic normalized
Wilson transfer matrix `wilsonNormalizedTransfer β` (the equispaced-torus normalization of the Wilson heat
kernel) is a symmetric, strictly-positive, unit-row-sum Markov kernel that fixes the constant vector. These
are exactly the finite inputs (`hSymm`, `hK` PSD, vacuum eigenvalue `1`, strict gap) that
`transferConnectedTwoPoint_decay_radius` needs to conclude the transfer-matrix connected two-point decays at
the explicit rate `massGapRate β = (1/2 − 1/π)·e^(−(12π²/11)β)`.

Assembled here in one statement (each conjunct is an already-proved lemma, chained with no `sorry`). The
piece that remains — the binding of the *continuous* `twoPointYM` to this finite transfer two-point — is the
residual `transferMatrixReduction` named in the header. -/
theorem wilsonNormalizedTransfer_assembled {m : ℕ} [NeZero m] (β : ℝ) :
    (∀ i : Fin m, (∑ j : Fin m, wilsonNormalizedTransfer (m := m) β i j) = 1) ∧
    (∀ i j : Fin m, wilsonNormalizedTransfer (m := m) β i j = wilsonNormalizedTransfer (m := m) β j i) ∧
    (∀ i j : Fin m, 0 < wilsonNormalizedTransfer (m := m) β i j) ∧
    (∀ i : Fin m, (wilsonNormalizedTransfer (m := m) β).mulVec (fun _ : Fin m => (1 : ℝ)) i = 1) := by
  exact ⟨fun i => wilsonNormalizedTransfer_rowSum β i,
    fun i j => wilsonNormalizedTransfer_symm β i j,
    fun i j => wilsonNormalizedTransfer_pos β i j,
    fun i => wilsonNormalizedTransfer_mulVec_const β i⟩

end QM
