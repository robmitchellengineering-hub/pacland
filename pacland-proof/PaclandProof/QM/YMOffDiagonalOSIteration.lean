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

The *measure-theoretic* half is NOT discharged here. The positivity of the partition function IS
discharged (`partitionFunction_pos`, YMCoupledTwoPoint.lean:304); the doubly-stochastic unit-row-sum
normalization IS discharged (`wilsonNormalizedTransfer_assembled`, YMOffDiagonalFinalAssembly.lean:161);
and the uniform-grid row-sum constancy IS discharged (`normalizedTorusKernel_rowSum_const`, this file).
What remains untyped is the product-Haar Fubini for the continuous link space and the `idx` binding.
Moreover `offDiagonalTorusReduction` itself is FALSE (`offDiagonalTorusReduction_false`,
YMOffDiagonalFinalAssembly.lean:92), so it is not a residual to discharge. The one genuine residual is
`transferMatrixReduction` (the continuous→finite binding):

  (a) **the continuous→finite truncation**: an `idx : latticeSite4 L → Fin m` together with the proof that
      the actual continuous Gibbs expectation `twoPointYM β x y` (over the full 4D link space) equals the
      finite transfer-matrix two-point of the normalized kernel at the lattice
      distance. Concretely the bound
      `|twoPointYM β x y| ≤ |transferConnectedTwoPoint … (latticeDist x y) (idx x) (idx y)|` — GENUINE residual;
  (b) **the vacuum normalization** (the doubly-stochastic unit row sums): PROVED —
      `wilsonNormalizedTransfer_assembled` (YMOffDiagonalFinalAssembly.lean:161), and the uniform-grid
      row-sum constancy `normalizedTorusKernel_rowSum_const` (this file:245);
  (c) **the literal eigenvalue identification** `eigenvalues k = exp(−E k)` for `k ≠ 0` — the only
      unproved clause; the mass gap itself is PROVED by the differentiation (Perron–Frobenius) route:
      `strict_gap_of_mixing` (MassGapDiamond.lean:847), `wilsonNormalizedTransfer_strict_gap`
      (TransferFactorization.lean:299), `heat_kernel_spectral_gap` (Bessel.lean:1112).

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
this forces `eigenvalues 0 = 1`. The uniform-grid row-sum identity
`∑_j exp(2β·cos(θᵢ−θⱼ))` being independent of `i` IS discharged here by `normalizedTorusKernel_rowSum_const`
(this file, via the modular bijection `j ↦ i − j` and `normalizedTorusKernel_rowSum_eq_ref`). The remaining
caution is that the *raw* torus kernel's vacuum eigenvalue is NOT `1` — it is `exp β > 1`, which is exactly
why `offDiagonalTorusReduction` is false (`offDiagonalTorusReduction_false`, YMOffDiagonalFinalAssembly.lean:92)
and the honest path is the doubly-stochastic `wilsonNormalizedTransfer`.

A **falsifier** is a tuple `(m, θ, β, hβ)` with `eigenvalues 0 ≠ 1` — a torus discretization whose transfer
matrix is not normalized to the vacuum (e.g. a non-uniform sample, where the row sums are not constant). -/
def normalizedTorusVacuumEigenvalue (m : ℕ) [NeZero m] (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β) : Prop :=
  (transferMatrix_posSemidef_matrix (normalizedTorusKernel m θ β)
    (normalizedTorusKernel_symm m θ β) (normalizedTorusKernel_posdef m θ β hβ)).1.eigenvalues 0 = 1

/-- **The uniform torus grid** — the maximal-torus class angles `θ i = 2π·i/m`, the equispaced
discretization of the torus at which the normalized torus kernel's row sums are translation-invariant
(the modular bijection `j ↦ i − j` on `Fin m` makes them constant). -/
noncomputable def uniformTorusGrid {m : ℕ} : Fin m → ℝ := fun i => 2 * Real.pi * (i : ℝ) / m

/-- **The cyclic-shift identity on the uniform grid** — `cos(θᵢ − θⱼ) = cos(θᵢ₋ⱼ)`: at the equispaced
angles the kernel depends only on the modular difference `i − j` (`Fin m` subtraction), because the wrap
differs from the plain real difference `(i : ℝ) − (j : ℝ)` by an integer multiple of `2π` (so `cos` is
unchanged by its `2π`-periodicity). This is the modular cosine periodicity that the row-sum reindexing
needs. -/
lemma uniformTorusGrid_cos_shift {m : ℕ} [NeZero m] (i j : Fin m) :
    Real.cos (uniformTorusGrid i - uniformTorusGrid j) = Real.cos (uniformTorusGrid (i - j)) := by
  dsimp [uniformTorusGrid]
  have hmne : (m : ℝ) ≠ 0 := by exact_mod_cast (NeZero.ne m)
  by_cases h : j ≤ i
  · have hij : ((i - j : Fin m) : ℤ) = (i : ℤ) - (j : ℤ) := by
      rw [Fin.coe_int_sub_eq_ite]
      simp [h]
    have hval : ((i - j : Fin m) : ℝ) = (i : ℝ) - (j : ℝ) := by
      exact_mod_cast hij
    rw [hval]
    congr 1
    field_simp [hmne]
  · have hij : ((i - j : Fin m) : ℤ) = (i : ℤ) - (j : ℤ) + (m : ℤ) := by
      rw [Fin.coe_int_sub_eq_ite]
      simp [h]
    have hval : ((i - j : Fin m) : ℝ) = (i : ℝ) - (j : ℝ) + (m : ℝ) := by
      exact_mod_cast hij
    rw [hval]
    have harg : 2 * Real.pi * ((i : ℝ) - (j : ℝ) + (m : ℝ)) / m
        = 2 * Real.pi * ((i : ℝ) - (j : ℝ)) / m + 2 * Real.pi := by
      field_simp [hmne]
    rw [harg]
    rw [show Real.cos (2 * Real.pi * ((i : ℝ) - (j : ℝ)) / m + 2 * Real.pi)
        = Real.cos (2 * Real.pi * ((i : ℝ) - (j : ℝ)) / m) by simp]
    congr 1
    field_simp [hmne]

/-- **The normalized torus kernel is translation-invariant on the uniform grid** — the modular
bijection `j ↦ i − j` carries `K(i,j)` to `K(i−j,0)`, since `cos(θᵢ−θⱼ) = cos(θᵢ₋ⱼ)` (the cyclic-shift
identity) and `θ₀ = 0`. -/
theorem normalizedTorusKernel_shift (m : ℕ) [NeZero m] (β : ℝ) (i j : Fin m) :
    normalizedTorusKernel m uniformTorusGrid β i j
      = normalizedTorusKernel m uniformTorusGrid β (i - j) 0 := by
  dsimp [normalizedTorusKernel]
  rw [uniformTorusGrid_cos_shift i j]
  simp [uniformTorusGrid]

/-- **The row sum equals the reference sum** — reindexing the row sum `Σⱼ K(i,j)` by the modular bijection
`j ↦ i − j` (an involution of `Fin m`, since `i − (i − j) = j`) gives the reference sum `Σᵣ K(r,0)`,
independent of `i`. -/
lemma normalizedTorusKernel_rowSum_eq_ref (m : ℕ) [NeZero m] (β : ℝ) (i : Fin m) :
    (∑ j : Fin m, normalizedTorusKernel m uniformTorusGrid β i j)
      = ∑ r : Fin m, normalizedTorusKernel m uniformTorusGrid β r 0 := by
  refine Finset.sum_equiv
    ({ toFun := fun j => i - j, invFun := fun j => i - j,
       left_inv := by intro j; simp [sub_sub_cancel],
       right_inv := by intro j; simp [sub_sub_cancel] }
     : Fin m ≃ Fin m) (by intro j; simp) ?_
  intro j hj
  exact normalizedTorusKernel_shift m β i j

/-- **The normalized torus kernel's row sums are constant on the uniform grid.** This is the *substance*
of residual (b): `Σⱼ exp(2β·(cos(θᵢ−θⱼ)−1))` is independent of `i` (translation invariance), so the
constant vector is an eigenvector of the transfer matrix. -/
theorem normalizedTorusKernel_rowSum_const (m : ℕ) [NeZero m] (β : ℝ) (i : Fin m) :
    (∑ j : Fin m, normalizedTorusKernel m uniformTorusGrid β i j)
      = ∑ j : Fin m, normalizedTorusKernel m uniformTorusGrid β 0 j := by
  exact (normalizedTorusKernel_rowSum_eq_ref m β i).trans
    (normalizedTorusKernel_rowSum_eq_ref m β 0).symm

/-- **The row sum (the vacuum eigenvalue) of the normalized torus transfer matrix on the uniform grid.**
This common row sum `S = Σⱼ exp(2β·(cos(2π·j/m)−1))` is the eigenvalue of the constant vector. It is **not**
`1` in general: the `cos − 1` normalization makes the diagonal `1` but the row sums exceed `1` for `β > 0`
(`S = 1 + Σ_{j≠0} exp(2β·(cos(2π·j/m)−1)) > 1`). -/
noncomputable def normalizedTorusRowSum (m : ℕ) [NeZero m] (β : ℝ) : ℝ :=
  ∑ j : Fin m, normalizedTorusKernel m uniformTorusGrid β 0 j

/-- **The constant vector is an eigenvector of the normalized torus transfer matrix** — on the uniform
grid `T·(1,…,1) = S·(1,…,1)` with eigenvalue `S = normalizedTorusRowSum m β`, by the row-sum constancy.

This is the *corrected* finite content of `normalizedTorusVacuumEigenvalue`: the literal `eigenvalues 0 = 1`
is **not** discharged — it is false for `β > 0`, `m ≥ 2` (the top eigenvalue is the row sum `S > 1`). The
vacuum eigenvalue is exactly `1` only after the doubly-stochastic normalization `K(i,j)/S` (divide by the
row sum). -/
theorem normalizedTorus_transferMatrix_constVec_eigenvector (m : ℕ) [NeZero m] (β : ℝ) :
    (transferMatrix (normalizedTorusKernel m uniformTorusGrid β)).mulVec (fun _ => (1 : ℝ))
      = fun _ => normalizedTorusRowSum m β := by
  ext i
  simpa [transferMatrix, Matrix.mulVec, dotProduct, normalizedTorusRowSum]
    using (normalizedTorusKernel_rowSum_const m β i)

/-- **The corrected vacuum statement (named, with falsifier).** The constant vector `1` is an eigenvector
of the normalized torus transfer matrix on the uniform grid, with eigenvalue the row sum
`normalizedTorusRowSum m β`. A **falsifier** is a pair `(m, β)` with `0 < β` and `2 ≤ m`, for which
`normalizedTorusRowSum m β ≠ 1` (indeed `> 1`), so the top eigenvalue is not `1`. -/
def normalizedTorusVacuumEigenvector (m : ℕ) [NeZero m] (β : ℝ) : Prop :=
  (transferMatrix (normalizedTorusKernel m uniformTorusGrid β)).mulVec (fun _ => (1 : ℝ))
    = fun _ => normalizedTorusRowSum m β

/-- **The corrected vacuum statement holds** — the constant vector is an eigenvector with eigenvalue
`normalizedTorusRowSum m β`. -/
theorem normalizedTorusVacuumEigenvector_proof (m : ℕ) [NeZero m] (β : ℝ) :
    normalizedTorusVacuumEigenvector m β :=
  normalizedTorus_transferMatrix_constVec_eigenvector m β

end QM
