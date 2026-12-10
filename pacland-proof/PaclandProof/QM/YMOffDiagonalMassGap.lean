import Mathlib
import PaclandProof.QM.YMCoupledTwoPoint
import PaclandProof.QM.FSSGaussianDomination

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The coupled SU(N) Yang–Mills two-point — off-diagonal exponential decay

This file lands the strongest *separation-dependent* content that is provable with no `sorry` /
`admit` / `axiom` for the coupled Yang–Mills two-point. The honest statement is in the **transfer-matrix
picture**: the connected two-point of a symmetric PSD transfer kernel `K` (with vacuum eigenvalue `1`)
decays entrywise at the second-eigenvalue rate, and that rate is discharged by the proved radius bound
`heat_kernel_mass_gap_uniform` to the explicit `m = (1/2 − 1/π)·e^(−(12π²/11)β)`.

The single remaining bridge — the Osterwalder–Schrader reduction that identifies the *actual* normalised
lattice two-point `twoPointYM β x y` (a Gibbs expectation over the full 4D link space) with (a bound on)
this finite transfer-matrix connected two-point at the lattice distance — is stated as a precise
`Prop` (`transferMatrixReduction`) with a falsifier, and the conditional discharge
`offDiagonalMassGap_of_transferMatrixReduction` is **proved**: given that reduction, `offDiagonalMassGap`
holds with explicit constant `C = M` (the time-slice dimension) and rate `m = massGapRate β`.
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **The explicit mass-gap rate.** `m = (1/2 − 1/π)·e^(−(12π²/11)β)` — the volume-uniform lower bound
on the transfer-matrix mass gap, discharged by `heat_kernel_gap_exp_bound` (Bessel.lean) and carried to
the radius form by `heat_kernel_mass_gap_uniform` (FSSGaussianDomination.lean). This is the `m` in
`offDiagonalMassGap N L β m`. -/
noncomputable def massGapRate (β : ℝ) : ℝ :=
  (1 / 2 - 1 / Real.pi) * Real.exp (-(12 * Real.pi ^ 2 / 11) * β)

/-- **The mass-gap rate is strictly positive.** `1/2 − 1/π > 0` (since `π > 2`) and `e^(−cβ) > 0`, so
`massGapRate β > 0` for every `β` (in fact for every `β`, even without `β > 0`). -/
theorem massGapRate_pos (β : ℝ) : 0 < massGapRate β := by
  dsimp [massGapRate]
  have hA : (0 : ℝ) < 1 / 2 - 1 / Real.pi := by
    rw [sub_pos]
    exact one_div_lt_one_div_of_lt (by norm_num) (by nlinarith [Real.pi_gt_three])
  exact mul_pos hA (Real.exp_pos _)

/-- `Real.exp (x · n) = (Real.exp x)^n` — the identity that turns the chessboard estimate's
`(e^(−m))^d` into the clean `e^(−m·d)` form. -/
private lemma exp_mul_natCast (x : ℝ) (n : ℕ) :
    Real.exp (x * (n : ℝ)) = (Real.exp x) ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
      have h : Real.exp (x * ((n : ℝ) + 1)) = (Real.exp x) ^ (n + 1) := by
        rw [mul_add, mul_one, Real.exp_add, ih, pow_succ]
      simpa using h

/-- **The vacuum projection** `P₀ = U·diag(e₀)·Uᴴ` of the transfer matrix (the projection onto the
constant mode, `e₀ = (1,0,…,0)`). This is the `P₀` in the chessboard estimate: the connected two-point
is `(T^d)ᵢⱼ − P₀ᵢⱼ`. -/
noncomputable def vacuumProjection {m : ℕ} [NeZero m] (K : Fin m → Fin m → ℝ)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K) : Matrix (Fin m) (Fin m) ℝ :=
  ((Unitary.conjStarAlgAut ℝ (Matrix (Fin m) (Fin m) ℝ))
    (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary)
    (Matrix.diagonal (fun k => if k = 0 then 1 else 0))

/-- **The transfer-matrix connected two-point** at time separation `d`: the entry
`(T^d)ᵢⱼ − P₀ᵢⱼ` of the transfer matrix power minus the vacuum projection. This is the finite-dimensional
object whose exponential decay in `d` is the mass gap; the full 4D `twoPointYM` reduces to (a bound on)
it via `transferMatrixReduction`. -/
noncomputable def transferConnectedTwoPoint {m : ℕ} [NeZero m] (K : Fin m → Fin m → ℝ)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K) (d : ℕ) (i j : Fin m) : ℝ :=
  ((transferMatrix K)^d) i j - vacuumProjection K hSymm hK i j

/-- **The transfer-matrix connected two-point decays exponentially at the mass rate.** For a symmetric
PSD transfer kernel `K` with vacuum eigenvalue `λ₀ = 1` and all non-vacuum eigenvalues bounded by
`e^(−mass)`, the connected two-point decays entrywise:
`|(T^d)ᵢⱼ − P₀ᵢⱼ| ≤ M · e^(−mass · d)`.
The constant is `C = M` (the dimension) and the rate is `mass` (the caller takes `mass = massGapRate β > 0`).
This is exactly the Fröhlich–Lieb–Loss chessboard estimate in its clean `C·e^(−m·d)` form. Fully
discharged (no `sorry`): it is `chessboard_estimate` (MassGapDiamond.lean) restated with the vacuum
projection factored out. -/
theorem transferConnectedTwoPoint_decay {m : ℕ} [NeZero m] (K : Fin m → Fin m → ℝ)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K)
    (hvacuum : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1)
    (mass : ℝ)
    (hlam : ∀ k, k ≠ 0 → |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| ≤ Real.exp (-mass))
    (d : ℕ) (i j : Fin m) :
    |transferConnectedTwoPoint K hSymm hK d i j| ≤ (m : ℝ) * Real.exp (-mass * (d : ℝ)) := by
  change |((transferMatrix K)^d) i j - vacuumProjection K hSymm hK i j| ≤
    (m : ℝ) * Real.exp (-mass * (d : ℝ))
  have h := chessboard_estimate K hSymm hK d (Real.exp (-mass)) hvacuum hlam
    (by positivity : 0 ≤ Real.exp (-mass)) i j
  calc
    |((transferMatrix K)^d) i j - vacuumProjection K hSymm hK i j| ≤ (Real.exp (-mass))^d * (m : ℝ) := by
      simpa [vacuumProjection] using h
    _ = (m : ℝ) * Real.exp (-mass * (d : ℝ)) := by
      rw [← exp_mul_natCast (-mass) d]
      ring

/-- **The transfer-matrix connected two-point decays at the radius-bound rate.** Threading the proved
mass-gap rate through the eigenvalue bound: given the Osterwalder–Schrader identification
`λₖ = e^(−Eₖ)` (`hdisp`) and the dispersion lower bound `heatKernelMassGap β ≤ Eₖ` for `k ≠ 0` (`hE`),
`heat_kernel_mass_gap_uniform` (FSSGaussianDomination.lean) gives `λₖ ≤ e^(−massGapRate β)`, so
`transferConnectedTwoPoint_decay` applies with `mass = massGapRate β`:
`|(T^d)ᵢⱼ − P₀ᵢⱼ| ≤ M · e^(−massGapRate β · d)`, with the explicit rate
`m = (1/2 − 1/π)·e^(−(12π²/11)β)`. Fully discharged (no `sorry`). -/
theorem transferConnectedTwoPoint_decay_radius {m : ℕ} [NeZero m] (K : Fin m → Fin m → ℝ)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K)
    (hvacuum : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1)
    (β : ℝ) (hβ : 0 < β)
    (E : Fin m → ℝ)
    (hdisp : ∀ k, (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = Real.exp (-E k))
    (hE : ∀ k, k ≠ 0 → heatKernelMassGap β ≤ E k)
    (d : ℕ) (i j : Fin m) :
    |transferConnectedTwoPoint K hSymm hK d i j| ≤ (m : ℝ) * Real.exp (-massGapRate β * (d : ℝ)) := by
  have hlam : ∀ k, k ≠ 0 → |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| ≤
      Real.exp (-massGapRate β) := by
    intro k hk
    have hnonneg : 0 ≤ (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k :=
      transferMatrix_eigenvalues_nonneg K hSymm hK k
    have hrad : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k ≤
        Real.exp (-massGapRate β) := by
      simpa [massGapRate] using
        (FSSGaussianDomination.heat_kernel_mass_gap_uniform β hβ (E k)
          ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k) (hE k hk) (hdisp k))
    rw [abs_of_nonneg hnonneg]
    exact hrad
  exact transferConnectedTwoPoint_decay K hSymm hK hvacuum (massGapRate β) hlam d i j

/-- **The Osterwalder–Schrader transfer-matrix reduction — the single unproved bridge.** The normalised
coupled two-point `twoPointYM β x y` is bounded, off the diagonal, by the connected two-point of a
finite transfer kernel `K` (symmetric, PSD, vacuum eigenvalue `1`, second eigenvalue at the heat-kernel
rate) at the lattice distance `latticeDist x y`:
`|twoPointYM β x y| ≤ |(T^(latticeDist x y))_{idx x, idx y} − P₀_{idx x, idx y}|`.

This is the standard OS reduction (the full 4D Gibbs expectation ⟶ the transfer-matrix correlation).
It is NOT discharged in this tower — the `twoPointYM` integral lives on the *continuous* product
`latticeLinks4 L → specialUnitaryGroup`, while the chessboard machine is on a finite `Fin M` — so the
measure-theoretic factorization (`transferFactorization`, FullLattice.lean) and the finite truncation
of the time-slice state space are the remaining content. Stated here as a `Prop`, not a hole.

A **falsifier** is a tuple `(N, L, β, M, K, idx, …)` for which the bound is violated: some `x ≠ y`
with `|twoPointYM β x y| > |(T^(latticeDist x y))_{idx x, idx y} − P₀_{idx x, idx y}|` — i.e. the
actual correlator decays slower than the transfer matrix at the Hamming distance. -/
def transferMatrixReduction (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) : Prop :=
  ∃ (M : ℕ) (hMpos : 0 < M) (K : Fin M → Fin M → ℝ) (idx : latticeSite4 L → Fin M)
    (hSymm : ∀ i j, K i j = K j i) (hK : PosDefKernel K) (E : Fin M → ℝ),
    letI : NeZero M := ⟨Nat.pos_iff_ne_zero.mp hMpos⟩
    (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1 ∧
    (∀ k, (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = Real.exp (-E k)) ∧
    (∀ k, k ≠ 0 → heatKernelMassGap β ≤ E k) ∧
    ∀ x y : latticeSite4 L, x ≠ y →
      |twoPointYM (N := N) (L := L) β x y| ≤
        |transferConnectedTwoPoint K hSymm hK (latticeDist x y) (idx x) (idx y)|

/-- **The off-diagonal mass gap, conditional on the OS reduction.** Given `transferMatrixReduction`
(the standard OS transfer-matrix reduction) and `β > 0`, the coupled two-point satisfies
`offDiagonalMassGap N L β (massGapRate β)` with explicit constant `C = M` (the time-slice dimension)
and rate `m = (1/2 − 1/π)·e^(−(12π²/11)β)`:
`∀ x ≠ y, |twoPointYM β x y| ≤ M · e^(−massGapRate β · latticeDist x y)`.
This is **proved** (no `sorry`): it is `transferConnectedTwoPoint_decay_radius` composed with the
reduction's `hreduce`. The only assumption is the reduction itself. -/
theorem offDiagonalMassGap_of_transferMatrixReduction
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 < β)
    (hred : transferMatrixReduction N L β) :
    offDiagonalMassGap N L β (massGapRate β) := by
  rcases hred with ⟨M, hMpos, K, idx, hSymm, hK, E, hbody⟩
  -- `haveI` (not `have`) is needed: it registers `NeZero M` as a *typeclass instance* so that
  -- `0 : Fin M` and `transferConnectedTwoPoint_decay_radius`'s `[NeZero M]` resolve below.
  set_option linter.style.haveILetI false in
  haveI : NeZero M := ⟨Nat.pos_iff_ne_zero.mp hMpos⟩
  rcases hbody with ⟨hvacuum, hdisp, hE, hreduce⟩
  refine ⟨(M : ℝ), ?_, ?_, ?_⟩
  · exact_mod_cast hMpos
  · exact massGapRate_pos β
  · intro x y hxy
    exact le_trans (hreduce x y hxy)
      (transferConnectedTwoPoint_decay_radius K hSymm hK hvacuum β hβ E hdisp hE
        (latticeDist x y) (idx x) (idx y))

/-! ## The torus (one-axis) transfer-matrix reduction — the discharged specialisation

The bridge `transferMatrixReduction` quantifies over an *arbitrary* finite kernel `K : Fin M → Fin M → ℝ`
(the finite truncation of the continuous time-slice Hilbert space). This section discharges the strongest
clean specialisation the existing lemmas land: the **one-axis / torus reduction**, where the finite kernel
is the S³ Wilson transfer kernel `transferKernel` restricted to the maximal torus `torusPoint (θ i)`.

What is proved here (no `sorry`/`admit`/`axiom`):

1. `torusTransferKernel` is DERIVED from the Wilson action (`wilson_action_derives_transfer_kernel`), and
   equals `exp(−β)·wilsonKernel` — the Wilson heat kernel up to the constant.
2. It is symmetric (`torusTransferKernel_symm`, OS2) and positive-definite
   (`torusTransferKernel_posdef`, OS3 reflection positivity, via `wilson_kernel_posdef`).
3. The **measure→matrix reduction**: the finite transfer-matrix quadratic form of the torus kernel equals
   `exp(−β)` times the Wilson heat-kernel quadratic form (`torus_transferMatrix_quadratic_eq_heat_kernel`),
   which is exactly the reflected two-slice correlation of the S³ Gibbs measure by
   `gibbs_expectation_eq_heat_kernel_quadratic` (FullLattice.lean) composed with `s3Inner_torus_eq_cos`
   (the torus identification `s3Inner = cos`). This is the "reflected two-slice correlation = transfer-matrix
   quadratic form" reduction the lemmas discharge.
4. The precise residual — `offDiagonalTorusReduction` — states exactly what is NOT discharged, and the
   conditional closure `offDiagonalMassGap_of_offDiagonalTorusReduction` is PROVED (it is
   `offDiagonalMassGap_of_transferMatrixReduction` pinned to `K = torusTransferKernel`).

**What remains** to reach the full `transferMatrixReduction` (and hence `offDiagonalMassGap` unconditionally)
is exactly two facts, neither discharged in this tower:

  (a) **the multi-slice OS iteration**: the full 4D off-diagonal normalised two-point `twoPointYM β x y`
      (a Gibbs expectation over the continuous link space `latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ`)
      equals the iterated transfer-matrix correlator `Tr(T^d A B)` (a sum of such terms), where `T` is the
      time-slice transfer operator and `d = latticeDist x y`;
  (b) **the finite truncation**: the continuous time-slice Hilbert space (the SU(N) link-space `L²`) is
      truncated to the finite maximal-torus class angles `Fin m`, i.e. `idx : latticeSite4 L → Fin m` with
      the identification `transferKernel`/`wilsonKernelN` on the torus.

The torus reduction below proves (b)'s *finite-kernel half* (the kernel itself is symmetric + PSD + the
reflected correlation reduces to its quadratic form); what is left for (b) is the identification of the
*actual continuous* `twoPointYM` with the finite truncation, and (a) in its entirety.
-/

/-- **The torus transfer kernel** — the finite kernel `transferMatrixReduction` quantifies over, specialised
to the one-axis (maximal-torus / class-angle) reduction: `K(i,j) = transferKernel β (torusPoint (θ i))
(torusPoint (θ j))`, the S³ Wilson transfer kernel restricted to the SU(2) maximal torus. This is DERIVED
from the Wilson action (`wilson_action_derives_transfer_kernel`), not defined ad hoc. -/
noncomputable def torusTransferKernel (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) : Fin m → Fin m → ℝ :=
  fun i j => transferKernel β (torusPoint (θ i)) (torusPoint (θ j))

/-- **The torus kernel is the Wilson heat kernel up to the constant `exp(−β)`.** `K(i,j) = exp(−β)·exp(2β·cos(θᵢ−θⱼ))`
— the DERIVED form (`wilson_action_derives_transfer_kernel`) of the transfer kernel on the maximal torus. -/
theorem torusTransferKernel_eq_wilsonKernel (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    torusTransferKernel m θ β i j =
      Real.exp (-β) * FSSGaussianDomination.wilsonKernel θ β i j := by
  simp [torusTransferKernel, FSSGaussianDomination.wilsonKernel]
  exact wilson_action_derives_transfer_kernel β (θ i) (θ j)

/-- **The torus kernel is symmetric (OS2).** `K(i,j) = K(j,i)` — `cos` is even, so the Wilson heat kernel
is symmetric under `i ↔ j`. -/
theorem torusTransferKernel_symm (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    torusTransferKernel m θ β i j = torusTransferKernel m θ β j i := by
  rw [torusTransferKernel_eq_wilsonKernel, torusTransferKernel_eq_wilsonKernel]
  exact congrArg (fun x => Real.exp (-β) * x)
    (FSSGaussianDomination.wilson_kernel_symmetric θ β i j)

/-- **The torus kernel is positive-definite (OS3 reflection positivity).** `K = exp(−β)·wilsonKernel` is a
positive scalar (`exp(−β) > 0`) multiple of the Wilson heat kernel, which is PSD by `wilson_kernel_posdef`
(the OS reflection positivity, discharged in PosDefKernel.lean). -/
theorem torusTransferKernel_posdef (m : ℕ) (θ : Fin m → ℝ) (β : ℝ) (hβ : 0 ≤ β) :
    PosDefKernel (torusTransferKernel m θ β) := by
  have hkey : (torusTransferKernel m θ β) =
      (fun i j => Real.exp (-β) * FSSGaussianDomination.wilsonKernel θ β i j) := by
    funext i j
    exact torusTransferKernel_eq_wilsonKernel m θ β i j
  rw [hkey]
  exact posdef_smul (FSSGaussianDomination.wilsonKernel θ β) (Real.exp (-β))
    (le_of_lt (Real.exp_pos (-β))) (wilson_kernel_posdef θ β hβ)

/-- **The reflected two-slice correlation reduces to the finite transfer-matrix quadratic form (the
torus/one-axis reduction).** The finite transfer-matrix quadratic form `∑ᵢⱼ fᵢ fⱼ · (transferMatrix K)ᵢⱼ` of
the torus kernel `K = torusTransferKernel m θ β` equals `exp(−β)` times the Wilson heat-kernel quadratic form
`∑ᵢⱼ fᵢ fⱼ · exp(2β·cos(θᵢ−θⱼ))`. By `gibbs_expectation_eq_heat_kernel_quadratic` (FullLattice.lean: the
reflected two-slice correlation `∫ g z₀ · g z₁ · transferKernel β z₀ z₁` equals `exp(−β)` times the S³
heat-kernel quadratic form) and `s3Inner_torus_eq_cos` (the torus identification `s3Inner = cos`), this is
exactly the statement that the reflected two-slice correlation of the S³ Gibbs measure, restricted to the
torus points, reduces to the finite transfer-matrix quadratic form. This is the reduction at the level the
existing lemmas land. -/
theorem torus_transferMatrix_quadratic_eq_heat_kernel (m : ℕ) (θ : Fin m → ℝ) (β : ℝ)
    (f : Fin m → ℝ) :
    (∑ i : Fin m, ∑ j : Fin m, f i * f j * (transferMatrix (torusTransferKernel m θ β)) i j)
      = Real.exp (-β) * (∑ i : Fin m, ∑ j : Fin m, f i * f j *
          FSSGaussianDomination.wilsonKernel θ β i j) := by
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro i _
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro j _
  simp [transferMatrix, torusTransferKernel_eq_wilsonKernel]
  ring

/-- **The off-diagonal torus reduction — REFUTED, not a live residual.** The actual normalised two-point
`twoPointYM β x y` bounded, off the diagonal, by the connected two-point of the finite torus transfer
matrix `torusTransferKernel m θ β` at the lattice distance `latticeDist x y` — the torus/one-axis
instance of `transferMatrixReduction` (with `K = torusTransferKernel m θ β`).

This reduction is **FALSE** for every `β > 0`: `offDiagonalTorusReduction_false`
(YMOffDiagonalFinalAssembly.lean:92) proves `¬ offDiagonalTorusReduction N L β`, because the raw torus
kernel's diagonal is `exp β > 1` (`torusTransferKernel_diagonal`), so its vacuum eigenvalue is not `1`.
Consequently `offDiagonalMassGap_of_offDiagonalTorusReduction` is **vacuous**, and the honest residual is
the continuous→finite `transferMatrixReduction` on the *normalized* kernel, not this raw-torus form. A
**falsifier** is a tuple `(N, L, β, m, θ, idx, E, hSymm, hK)` for which the
eigenvalue identification or the bound is violated: some `x ≠ y` with
`|twoPointYM β x y| > |transferConnectedTwoPoint (torusTransferKernel m θ β) hSymm hK (latticeDist x y) (idx x) (idx y)|`
(or `eigenvalues 0 ≠ 1`, or `eigenvalues k ≠ exp(−E k)`, or `E k < heatKernelMassGap β` for some `k ≠ 0`). -/
def offDiagonalTorusReduction (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) : Prop :=
  ∃ (m : ℕ) (hm : 0 < m) (θ : Fin m → ℝ) (idx : latticeSite4 L → Fin m) (E : Fin m → ℝ)
    (hSymm : ∀ i j, torusTransferKernel m θ β i j = torusTransferKernel m θ β j i)
    (hK : PosDefKernel (torusTransferKernel m θ β)),
    letI : NeZero m := ⟨Nat.pos_iff_ne_zero.mp hm⟩
    (transferMatrix_posSemidef_matrix (torusTransferKernel m θ β) hSymm hK).1.eigenvalues 0 = 1 ∧
    (∀ k, (transferMatrix_posSemidef_matrix (torusTransferKernel m θ β) hSymm hK).1.eigenvalues k =
      Real.exp (-E k)) ∧
    (∀ k, k ≠ 0 → heatKernelMassGap β ≤ E k) ∧
    ∀ x y : latticeSite4 L, x ≠ y →
      |twoPointYM (N := N) (L := L) β x y| ≤
        |transferConnectedTwoPoint (torusTransferKernel m θ β) hSymm hK (latticeDist x y) (idx x) (idx y)|

/-- **The off-diagonal mass gap, conditional on the torus reduction.** Given `offDiagonalTorusReduction`
(the torus instance of the OS transfer-matrix reduction) and `β > 0`, the coupled two-point satisfies
`offDiagonalMassGap N L β (massGapRate β)` with constant `C = m` (the number of torus samples) and the
explicit rate `m = (1/2 − 1/π)·e^(−(12π²/11)β)`. This is **proved** (no `sorry`): it is
`transferConnectedTwoPoint_decay_radius` specialised to `K = torusTransferKernel m θ β`, composed with the
reduction's `hreduce`. The only assumptions are the residual `offDiagonalTorusReduction` itself. -/
theorem offDiagonalMassGap_of_offDiagonalTorusReduction
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 < β)
    (hred : offDiagonalTorusReduction N L β) :
    offDiagonalMassGap N L β (massGapRate β) := by
  rcases hred with ⟨m, hm, θ, idx, E, hSymm, hK, hbody⟩
  set_option linter.style.haveILetI false in
  haveI : NeZero m := ⟨Nat.pos_iff_ne_zero.mp hm⟩
  rcases hbody with ⟨hvacuum, hdisp, hE, hreduce⟩
  refine ⟨(m : ℝ), ?_, ?_, ?_⟩
  · exact_mod_cast hm
  · exact massGapRate_pos β
  · intro x y hxy
    exact le_trans (hreduce x y hxy)
      (transferConnectedTwoPoint_decay_radius (torusTransferKernel m θ β) hSymm hK hvacuum β hβ E hdisp hE
        (latticeDist x y) (idx x) (idx y))

end QM
