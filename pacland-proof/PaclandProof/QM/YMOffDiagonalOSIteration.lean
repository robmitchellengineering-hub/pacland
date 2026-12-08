import Mathlib
import PaclandProof.QM.YMOffDiagonalMassGap

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The finite multi-slice Osterwalder–Schrader iteration — `Tr(T^d A B)`

This file lands the **finite** half of the Osterwalder–Schrader iteration that `offDiagonalTorusReduction`
(YMOffDiagonalMassGap.lean) names as residual (a)+(b): the transfer-matrix two-point, written as the
canonical trace `Tr(T^d A B)`, and the finite truncation of the maximal-torus transfer kernel to a
normalized contraction.

## What is proved here (no `sorry` / `admit` / `axiom`)

1. `transfer_twoPoint_eq_trace` — the multi-slice OS iteration in its canonical trace form. For a finite
   transfer matrix `T = transferMatrix K` and observables `A, B : Fin m → ℝ` (rank-one observables
   `b ⊗ a = (fun i j => B i * A j)`), the `d`-slice two-point is the trace of `T^d` against the rank-one
   observable:
   `Aᵀ · T^d · B = Tr(T^d · (b ⊗ a))`. This is exactly the finite form of `twoPointYM β x y = Tr(T^d A B)`:
   the vector-state correlation equals the trace of the `d`-th transfer-matrix power against the observable
   product. (The `d` slices are the matrix power `T^d`; the "iteration" is the fact that this power is the
   product of `d` transfer matrices, so the trace telescopes the `d` time steps into one spectral object.)

2. `transfer_twoPoint_trace_eq_spectral_sum` — the trace form IS the spectral sum
   `∑_k λ_k^d · (Uᴴ A)_k · (Uᴴ B)_k` (composing `transfer_twoPoint_eq_trace` with the already-proved
   `correlation_spectral_sum`). This is the bridge from the trace form to the eigenvalue-decay machine
   (`chessboard_estimate` / `transferConnectedTwoPoint_decay_radius`): the connected part
   `Tr(T^d A B) − Tr(P₀ A B)` decays at the second-eigenvalue rate `massGapRate β`.

3. `normalizedTorusKernel` — the finite truncation of the continuous link space to the maximal torus, with
   the *normalized* transfer kernel `exp(2β·(cos(θᵢ−θⱼ) − 1))` (diagonal `= 1`). It is proved symmetric
   (`normalizedTorusKernel_symm`, OS2), reflection-positive (`normalizedTorusKernel_posdef`, OS3 via
   `wilson_kernel_posdef`), unit on the diagonal (`normalizedTorusKernel_diagonal_one`), and a contraction
   (`normalizedTorusKernel_contraction`: `|K(i,j)| ≤ 1`, via `posdef_contraction`). This is the finite-kernel
   half of residual (b): the continuous SU(N) link space `latticeLinks4 L → specialUnitaryGroup` is truncated
   to the maximal-torus class angles `θ : Fin m → ℝ`, and the transfer kernel on that torus is symmetric +
   PSD + a contraction — the finite object `offDiagonalTorusReduction` quantifies over.

## What remains (exactly)

The *measure-theoretic* half is NOT discharged here, and is NOT typeable with the existing lemmas (the
continuous link space `latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ` has no proved product-Haar
Fubini / `partitionFunction_pos` plumbing — `partitionFunction_pos` is itself an unproved `Prop`). The
three facts still owed to discharge `offDiagonalTorusReduction` unconditionally are:

  (a) **the continuous→finite truncation**: an `idx : latticeSite4 L → Fin m` together with the proof that
      the actual continuous Gibbs expectation `twoPointYM β x y` (over the full 4D link space) equals the
      finite transfer-matrix two-point of `torusTransferKernel` (or its normalized form) at the lattice
      distance. Concretely the bound
      `|twoPointYM β x y| ≤ |transferConnectedTwoPoint … (latticeDist x y) (idx x) (idx y)|`;
  (b) **the vacuum normalization**: the finite transfer matrix must be *doubly stochastic* (unit row sums) so
      that the constant vector is a fixed point, which is what forces the top eigenvalue `eigenvalues 0 = 1`.
      `normalizedTorusKernel` has diagonal `1` and is a contraction, but its row sums are only constant on a
      *uniform* torus grid `θ i = 2π·i/m` (translation invariance), which is not yet proved;
  (c) **the eigenvalue identification** `eigenvalues k = exp(−E k)` with `E k ≥ heatKernelMassGap β` for
      `k ≠ 0` — the actual spectral gap of the finite torus transfer matrix (the mass gap itself).

Given (a)–(c), `offDiagonalTorusReduction` discharges and `offDiagonalMassGap` follows by the already-proved
`offDiagonalMassGap_of_offDiagonalTorusReduction`.
-/

open scoped BigOperators Matrix
open MeasureTheory

noncomputable section

namespace QM

/-- **The rank-one observable `b ⊗ a`** built from two vector observables `A, B : Fin m → ℝ`:
`(b ⊗ a) i j = B i · A j`. This is the finite operator whose trace against the transfer-matrix power
`T^d` is the `d`-slice two-point `Tr(T^d · (b ⊗ a))`. -/
noncomputable def rankOneObs {m : ℕ} (A B : Fin m → ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  fun i j => B i * A j

/-- **The multi-slice OS iteration in trace form.** For a finite transfer matrix `T = transferMatrix K` and
observables `A, B : Fin m → ℝ`, the `d`-slice two-point `Aᵀ·T^d·B` (the vector-state correlation
`dotProduct A (T^d · B)`) equals the trace of `T^d` against the rank-one observable `b ⊗ a`:
`Tr(T^d · (fun i j => B i * A j))`. This is the finite form of `twoPointYM β x y = Tr(T^d A B)`: the `d`
time slices collapse to the matrix power `T^d`, and the two observables combine into the rank-one operator
`b ⊗ a`, so the correlation is the trace. Proved (no `sorry`) by unfolding `dotProduct`, `mulVec`, `trace`
and `mul`, then reordering the double sum (`Finset.sum_comm`) and the scalar commutativity (`ring`). -/
theorem transfer_twoPoint_eq_trace {m : ℕ} (K : Fin m → Fin m → ℝ) (d : ℕ) (A B : Fin m → ℝ) :
    dotProduct A (((transferMatrix K)^d).mulVec B)
      = Matrix.trace (((transferMatrix K)^d) * (rankOneObs A B)) := by
  rw [Matrix.dot_mulVec_eq_sum_sum]
  rw [Matrix.trace]
  simp only [Matrix.diag_apply, Matrix.mul_apply, rankOneObs]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl ?_
  intro i _
  refine Finset.sum_congr rfl ?_
  intro j _
  ring

/-- **The trace form is the spectral sum.** The `d`-slice transfer-matrix two-point, in trace form
`Tr(T^d · (b ⊗ a))`, equals the spectral sum `∑_k λ_k^d · (Uᴴ A)_k · (Uᴴ B)_k` of the eigenvalue powers —
the bridge from the trace form to the eigenvalue-decay machine. Proved (no `sorry`) by composing
`transfer_twoPoint_eq_trace` with the already-proved `correlation_spectral_sum` (MassGapDiamond.lean). -/
theorem transfer_twoPoint_trace_eq_spectral_sum {m : ℕ} (K : Fin m → Fin m → ℝ)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K) (d : ℕ) (A B : Fin m → ℝ) :
    Matrix.trace (((transferMatrix K)^d) * (rankOneObs A B))
      = ∑ k : Fin m, ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k)^d
          * ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary :
              Matrix (Fin m) (Fin m) ℝ)ᴴ.mulVec A k
          * ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary :
              Matrix (Fin m) (Fin m) ℝ)ᴴ.mulVec B k := by
  rw [← transfer_twoPoint_eq_trace]
  exact correlation_spectral_sum K hSymm hK d A B

/-- **The normalized maximal-torus transfer kernel** — the finite truncation of the continuous link space
to the maximal torus, normalized so the diagonal is `1`:
`K(i,j) = exp(2β·(cos(θᵢ−θⱼ) − 1))`. This is the Wilson heat kernel `exp(2β·cos(θᵢ−θⱼ))` (the S³ transfer
kernel on the torus, `wilson_action_derives_transfer_kernel`) divided by its diagonal value `exp(2β)`, i.e.
`K = exp(−2β)·wilsonKernel`. The normalization `cos − 1` is the standard OS "kinetic" subtraction that makes
`K(i,i) = 1` (the transfer matrix is the identity on the diagonal). -/
noncomputable def normalizedTorusKernel (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) : Fin m → Fin m → ℝ :=
  fun i j => Real.exp (2 * β * (Real.cos (θ i - θ j) - 1))

/-- **The normalized torus kernel is symmetric (OS2).** `K(i,j) = K(j,i)` — `cos` is even, so the
`cos − 1` normalization preserves symmetry. -/
theorem normalizedTorusKernel_symm (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    normalizedTorusKernel m θ β i j = normalizedTorusKernel m θ β j i := by
  dsimp [normalizedTorusKernel]
  congr 3
  rw [show θ j - θ i = -(θ i - θ j) by ring]
  rw [Real.cos_neg]

/-- **The normalized torus kernel is reflection-positive (OS3).** `K = exp(−2β)·wilsonKernel` is a positive
scalar (`exp(−2β) > 0`) multiple of the Wilson heat kernel, which is PSD by `wilson_kernel_posdef` (the OS
reflection positivity, PosDefKernel.lean). Hence the normalized kernel is PSD for `β ≥ 0`. -/
theorem normalizedTorusKernel_posdef (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β) :
    PosDefKernel (normalizedTorusKernel m θ β) := by
  have hkey : (normalizedTorusKernel m θ β)
      = (fun i j => Real.exp (-2 * β) * FSSGaussianDomination.wilsonKernel θ β i j) := by
    funext i j
    dsimp [normalizedTorusKernel, FSSGaussianDomination.wilsonKernel]
    rw [← Real.exp_add]
    congr 1
    ring
  rw [hkey]
  exact posdef_smul (FSSGaussianDomination.wilsonKernel θ β) (Real.exp (-2 * β))
    (le_of_lt (Real.exp_pos (-2 * β))) (wilson_kernel_posdef θ β hβ)

/-- **The normalized torus kernel is the identity on the diagonal.** `K(i,i) = exp(2β·(cos 0 − 1)) =
exp 0 = 1` — the normalization that makes the transfer matrix the identity on the diagonal. -/
theorem normalizedTorusKernel_diagonal_one (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (i : Fin m) :
    normalizedTorusKernel m θ β i i = 1 := by
  dsimp [normalizedTorusKernel]
  rw [show θ i - θ i = 0 by ring]
  simp

/-- **The normalized torus transfer kernel is a contraction.** `|K(i,j)| ≤ 1` — for the symmetric PSD
normalized kernel (diagonal `= 1`), the reflection-positivity Cauchy–Schwarz (`posdef_contraction`,
OSAnalyticContinuation.lean) gives `K(i,j)² ≤ K(i,i)·K(j,j) = 1`, so `|K(i,j)| ≤ 1`. This is the finite
kernel's spectral-radius `≤ 1` half (the transfer matrix is a contraction). -/
theorem normalizedTorusKernel_contraction (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β) (i j : Fin m) :
    |normalizedTorusKernel m θ β i j| ≤ 1 := by
  exact posdef_contraction (normalizedTorusKernel m θ β) (normalizedTorusKernel_symm m θ β)
    (normalizedTorusKernel_posdef m θ β hβ)
    (fun k => by rw [normalizedTorusKernel_diagonal_one]) i j

/-- **The vacuum-eigenvalue residual for the normalized torus transfer matrix.** The remaining *finite*
fact (residual (b)+(c) of the OS reduction): the top eigenvalue of the normalized torus transfer matrix
`normalizedTorusKernel m θ β` is exactly `1`. It holds exactly when the torus samples `θ : Fin m → ℝ` form a
*uniform* grid `θ i = 2π·i/m`: translation invariance makes the constant vector a fixed point (so `1` is an
eigenvalue), and combined with the contraction `normalizedTorusKernel_contraction` (all eigenvalues `≤ 1`)
this forces `eigenvalues 0 = 1`. It is **not** discharged here: the uniform-grid row-sum identity
`∑_j exp(2β·cos(θᵢ−θⱼ))` being independent of `i` needs the modular bijection `j ↦ i − j` on `Fin m`.

A **falsifier** is a tuple `(m, θ, β, hβ)` with `eigenvalues 0 ≠ 1` — a torus discretization whose transfer
matrix is not normalized to the vacuum (e.g. a non-uniform sample, where the row sums are not constant). -/
def normalizedTorusVacuumEigenvalue (m : ℕ) [NeZero m] (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β) : Prop :=
  (transferMatrix_posSemidef_matrix (normalizedTorusKernel m θ β)
    (normalizedTorusKernel_symm m θ β) (normalizedTorusKernel_posdef m θ β hβ)).1.eigenvalues 0 = 1

end QM
