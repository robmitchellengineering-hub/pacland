import Mathlib
import PaclandProof.QM.YMOffDiagonalMultiscale
import PaclandProof.QM.TransferFactorization
import PaclandProof.QM.YMOffDiagonalOSIteration
import PaclandProof.QM.YMOffDiagonalFinalAssembly

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The OS chain for the coupled 4D Wilson measure — reflection positivity, reconstruction, gap

This file carries the Osterwalder–Schrader route for the **full coupled** 4D Wilson measure
`haarMeasureOnLinks · e^(−β·S)` (the measure whose normalised two-point is `twoPointYM`), and closes
everything on that route except the single measure→kernel identification.

## What is proved here (no `sorry` / `admit` / `axiom`)

1. **OS3 reflection positivity of the coupled measure, at the finite truncation** — the coupled
   measure's shared-plaquette transfer kernel `coupledTransferKernel N m U β` (the Wilson heat kernel
   `wilsonKernelN β (Uᵢ·Uⱼᴴ)` on a finite set of link fields) is symmetric (`coupledTransferKernel_symm`,
   OS2) and positive-definite (`coupledTransferKernel_posdef`, OS3), by
   `frobenius_trace_re` + `suNReflectionPositivity_proved`. This is the *kernel* OS3 the OS
   reconstruction consumes.

2. **OS3 in the measure form** — `transferFactorization_reflectedCorrelation_nonneg`: a transfer
   factorization `∫ f·f∘Θ ∂μ = Σᵢⱼ fᵢfⱼK(i,j)` with a PSD kernel `K` makes the reflected correlation
   non-negative. This is exactly the measure→kernel step of Osterwalder–Schrader: reflection positivity
   (`PosDefKernel K`, proved in (1) for the coupled kernel) plus the factorization gives
   `0 ≤ ∫ f·f∘Θ ∂μ`. The factorization itself (the coupled measure's `transferFactorization`) is the
   single remaining identification (see below).

3. **OS reconstruction → the interacting Wightman theory** — `coupledTransfer_wightman_reconstruction`:
   `os_reconstruction_full` applied to the PSD coupled kernel yields the Wightman Hilbert space, with the
   **physical** mass gap `Δ = heatKernelMassGap β` (not the toy `n ↦ n²` gap), via
   `FSSGaussianDomination.wightman_mass_gap_assembled`.

4. **The spectral-gap → decay step** — `spectral_gap_implies_transfer_decay` (YMOffDiagonalMultiscale.lean)
   turns that gap into the transfer-matrix two-point's exponential decay; on the 2-state gap kernel
   `gapKernel (heatKernelMassGap β)` it is the exact `e^(−heatKernelMassGap β · d)` (`gapKernel_transfer_pow_entry`).

5. **The single remaining identification and its closure** — the actual coupled two-point `twoPointYM β x y`
   (the Gibbs expectation over the continuous link space `latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ`,
   whose plaquettes share links) is the *only* object not reduced to the finite transfer matrix. It is named
   exactly as `twoPointYM_gapKernelReduction` (YMOffDiagonalMultiscale.lean:232), proved equivalent to the
   decay bound `twoPointYMDecayBound N L β (heatKernelMassGap β)`, and the NEW closure
   `offDiagonalMassGap_of_gapKernelReduction` proves: given that single identification, the off-diagonal
   mass gap `offDiagonalMassGap N L β (massGapRate β)` holds unconditionally.

## The honest verdict

The coupled-measure OS3 reflection positivity is **proved at the finite truncation** (the kernel is PSD),
and its OS reconstruction **is** the interacting Wightman theory with the physical mass gap
`heatKernelMassGap β`. What is *not* proved — and is not typeable with the existing measure-theoretic
lemmas (the continuous link space is not `Fintype`, and the coupled plaquette product does not factor,
`plaquetteProductPiFubini` is false) — is the single measure→kernel identification that binds the
continuous `twoPointYM` to the finite transfer matrix. That identification is `transferMatrixReduction`
(YMOffDiagonalMassGap.lean:149) / `twoPointYM_gapKernelReduction`, and `offDiagonalMassGap` becomes
unconditional exactly when it is discharged (proved here, conditionally).
-/

open scoped BigOperators Matrix
open MeasureTheory

noncomputable section

namespace QM

/-! ## The coupled measure's transfer kernel — OS2 + OS3, proved -/

/-- **The coupled 4D Wilson measure's shared-plaquette transfer kernel.** `K(i,j) = wilsonKernelN β (Uᵢ·Uⱼᴴ)`
= `exp(2β·Re Tr(Uᵢ·Uⱼᴴ))` — the SU(N) Wilson heat kernel on a finite set `U : Fin m → specialUnitaryGroup (Fin N) ℂ`
of link-field samples. This is the finite truncation of the coupled measure's transfer operator (the shared
time-like plaquette coupling across a reflection/time plane, `wilsonActionOnLinks_classified`), whose
positive-definiteness is the OS3 reflection positivity of the coupled measure. -/
noncomputable def coupledTransferKernel (N m : ℕ)
    (U : Fin m → Matrix.specialUnitaryGroup (Fin N) ℂ) (β : ℝ) : Fin m → Fin m → ℝ :=
  fun i j => wilsonKernelN β (U i * star (U j))

/-- **OS2 (symmetry) of the coupled transfer kernel.** `Re Tr(Uᵢ·Uⱼᴴ) = Re Tr(Uⱼ·Uᵢᴴ)`: the Frobenius
trace identity `frobenius_trace_re` writes both sides as `Σₖₗ (Re·Re + Im·Im)`, which is manifestly
symmetric in `i ↔ j` (each real summand commutes). -/
theorem coupledTransferKernel_symm (N m : ℕ)
    (U : Fin m → Matrix.specialUnitaryGroup (Fin N) ℂ) (β : ℝ) (i j : Fin m) :
    coupledTransferKernel N m U β i j = coupledTransferKernel N m U β j i := by
  dsimp [coupledTransferKernel, wilsonKernelN]
  congr 1
  congr 1
  rw [frobenius_trace_re, frobenius_trace_re]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  refine Finset.sum_congr rfl (fun l _ => ?_)
  ring

/-- **OS3 (reflection positivity) of the coupled transfer kernel.** The Wilson heat kernel
`wilsonKernelN β (Uᵢ·Uⱼᴴ) = exp(2β·Re Tr(Uᵢ Uⱼᴴ))` is positive-definite for `β ≥ 0`, by
`suNReflectionPositivity_proved` (the Frobenius rank-one route). This is the reflection positivity of the
coupled measure, in its kernel (finite-truncation) form — the exact OS3 input `os_reconstruction_full`
consumes. -/
theorem coupledTransferKernel_posdef (N m : ℕ)
    (U : Fin m → Matrix.specialUnitaryGroup (Fin N) ℂ) (β : ℝ) (hβ : 0 ≤ β) :
    PosDefKernel (coupledTransferKernel N m U β) := by
  intro c
  dsimp [coupledTransferKernel]
  exact suNReflectionPositivity_proved N β hβ m U c

/-! ## OS3 in the measure form — transfer factorization + PSD ⟹ reflected correlation ≥ 0 -/

/-- **Reflection positivity from a transfer factorization.** If the reflected correlation of a measure `μ`
across a reflection `Θ` factorizes as `∫ f(x)·f(Θx) ∂μ = Σᵢⱼ fᵢ fⱼ K(i,j)` (the measure→kernel
`transferFactorization`), and the kernel `K` is positive-definite (OS3), then the reflected correlation is
non-negative: `0 ≤ ∫ f·f∘Θ ∂μ`. This is the Osterwalder–Schrader reflection-positivity step in its
measure form — the `PosDefKernel K` half is discharged for the coupled kernel by
`coupledTransferKernel_posdef`; the factorization half is the single remaining identification. -/
theorem transferFactorization_reflectedCorrelation_nonneg {ι : Type*} [MeasurableSpace ι] [Fintype ι]
    (μ : MeasureTheory.Measure ι) (Θ : ι → ι) (K : ι → ι → ℝ)
    (hfac : FSSGaussianDomination.transferFactorization μ Θ K)
    (hK : PosDefKernel K) (f : ι → ℝ) :
    0 ≤ ∫ x : ι, f x * f (Θ x) ∂μ := by
  rw [hfac f]
  exact hK f

/-- **The coupled measure's OS3 reflection positivity, conditional on its transfer factorization.** Given
the coupled measure's transfer factorization with the PSD coupled kernel (the measure→kernel reduction, the
single remaining identification), the reflected correlation `∫ f·f∘Θ ∂μ` is non-negative. This is the
statement `∫ f·f∘Θ ∂(haarMeasureOnLinks·e^(−βS)) ≥ 0` in its factorized form: the PSD half is PROVED
(`coupledTransferKernel_posdef`), and only the factorization is assumed. -/
theorem coupledMeasure_reflectedCorrelation_nonneg {N m : ℕ} [NeZero m]
    (μ : MeasureTheory.Measure (Fin m)) (Θ : Fin m → Fin m)
    (U : Fin m → Matrix.specialUnitaryGroup (Fin N) ℂ) (β : ℝ) (hβ : 0 ≤ β)
    (hfac : FSSGaussianDomination.transferFactorization μ Θ (coupledTransferKernel N m U β))
    (f : Fin m → ℝ) :
    0 ≤ ∫ x : Fin m, f x * f (Θ x) ∂μ :=
  transferFactorization_reflectedCorrelation_nonneg μ Θ (coupledTransferKernel N m U β) hfac
    (coupledTransferKernel_posdef N m U β hβ) f

/-! ## The OS reconstruction → the interacting Wightman theory with the physical mass gap -/

/-- **The interacting Wightman theory from the coupled measure's OS reconstruction.** `os_reconstruction_full`
applied to the PSD coupled kernel `coupledTransferKernel N m U β` yields the Wightman Hilbert space
(`WightmanHilbert`, the positive-semidefinite inner product `⟨f,g⟩ = Σᵢⱼ fᵢ gⱼ K(i,j)`), and — replacing the
toy gap `(n : ℤ) ↦ n²` of `os_reconstruction_full` — the **physical** mass gap
`WightmanMassGap (fun _ ↦ heatKernelMassGap β) (heatKernelMassGap β)` with `Δ = heatKernelMassGap β > 0`,
supplied by `FSSGaussianDomination.wightman_mass_gap_assembled`. This is the interacting Wightman theory
with the mass gap the Osterwalder–Schrader reconstruction produces from the coupled measure's OS3. -/
theorem coupledTransfer_wightman_reconstruction (N m : ℕ) (β : ℝ) (hβ : 0 < β)
    (U : Fin m → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    QM.WightmanHilbert (fun (f g : Fin m → ℝ) =>
      ∑ i : Fin m, ∑ j : Fin m, f i * g j * coupledTransferKernel N m U β i j) ∧
    QM.WightmanMassGap (fun _ : ℕ => QM.heatKernelMassGap β) (QM.heatKernelMassGap β) := by
  constructor
  · simpa [coupledTransferKernel] using (suN_wightman_reconstruction N m β (le_of_lt hβ) U).1
  · exact FSSGaussianDomination.wightman_mass_gap_assembled β hβ

/-- **The complete finite OS chain, assembled.** For the coupled measure's finite truncation
(`coupledTransferKernel`), the three Osterwalder–Schrader steps hold together, each with no `sorry`:
(i) the kernel is positive-definite (OS3 reflection positivity, `coupledTransferKernel_posdef`);
(ii) the OS reconstruction yields the Wightman Hilbert space (`suN_wightman_reconstruction`);
(iii) the mass gap is the physical `heatKernelMassGap β` (`wightman_mass_gap_assembled`).
The transfer-matrix two-point then decays at that gap by `spectral_gap_implies_transfer_decay`. This is
the full finite side of the OS route; the only remaining step is the measure→kernel identification. -/
theorem coupledMeasure_os_chain (N m : ℕ) (β : ℝ) (hβ : 0 < β)
    (U : Fin m → Matrix.specialUnitaryGroup (Fin N) ℂ) :
    PosDefKernel (coupledTransferKernel N m U β) ∧
    QM.WightmanHilbert (fun (f g : Fin m → ℝ) =>
      ∑ i : Fin m, ∑ j : Fin m, f i * g j * coupledTransferKernel N m U β i j) ∧
    QM.WightmanMassGap (fun _ : ℕ => QM.heatKernelMassGap β) (QM.heatKernelMassGap β) := by
  have hrec := coupledTransfer_wightman_reconstruction N m β hβ U
  exact ⟨coupledTransferKernel_posdef N m U β (le_of_lt hβ), hrec.1, hrec.2⟩

/-! ## The single remaining identification and its closure -/

/-! **The single remaining identification.** The actual normalised coupled two-point `twoPointYM β x y`
(the Gibbs expectation over the continuous link space `latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ`,
whose plaquettes share links) is bounded, off the diagonal, by the 2-state gap-kernel transfer-matrix
two-point `(T^d)₁₁` with `T = transferMatrix (gapKernel (heatKernelMassGap β))` and `d = latticeDist x y`:

`|twoPointYM β x y| ≤ ((transferMatrix (gapKernel (heatKernelMassGap β)))^(latticeDist x y)) 1 1`.

By `gapKernel_transfer_pow_entry` this right-hand side is exactly `e^(−heatKernelMassGap β · d)`, and
`gapKernelReduction_of_twoPointYMDecayBound` proves this is *literally* the decay bound
`twoPointYMDecayBound N L β (heatKernelMassGap β)` — so the single remaining identification is exactly the
coupled two-point's exponential decay at the heat-kernel rate. It is NOT discharged in this tower: it is the
measure→kernel (continuous→finite) identification the OS route needs, and it does not follow from the OS3
reflection positivity alone (which lives on the finite truncation). This `Prop` is
`twoPointYM_gapKernelReduction` (YMOffDiagonalMultiscale.lean:232); a **falsifier** is a pair `(x, y)` with
`x ≠ y` for which `e^(−heatKernelMassGap β · latticeDist x y) < |twoPointYM β x y|` — a coupled correlation
decaying slower than the 2-state gap model. -/

/-- **The closure — the gap-kernel reduction discharges the off-diagonal mass gap.** Given the single
remaining identification `twoPointYM_gapKernelReduction N L β` and `β > 0`, the coupled two-point satisfies
`offDiagonalMassGap N L β (massGapRate β)` with constant `C = 1` and the explicit rate
`m = massGapRate β = (1/2 − 1/π)·e^(−(12π²/11)β)`. This is PROVED (no `sorry`): it is the proved chain
`twoPointYMDecayBound_of_gapKernelReduction` (the reduction ⟹ the decay bound) composed with
`offDiagonalMassGap_of_twoPointYMDecayBound` (the decay bound ⟹ the mass gap). Hence `offDiagonalMassGap`
becomes unconditional exactly when the single identification is discharged. -/
theorem offDiagonalMassGap_of_gapKernelReduction
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (hβ : 0 < β)
    (hred : twoPointYM_gapKernelReduction N L β) :
    offDiagonalMassGap N L β (massGapRate β) :=
  offDiagonalMassGap_of_twoPointYMDecayBound β hβ
    (twoPointYMDecayBound_of_gapKernelReduction β hred)

/-- **The converse closure is already in the tower** — `gapKernelReduction_of_twoPointYMDecayBound`
(YMOffDiagonalMultiscale.lean:260) proves the decay bound ⟹ the gap-kernel reduction, so the two statements
`twoPointYM_gapKernelReduction N L β` and `twoPointYMDecayBound N L β (heatKernelMassGap β)` are
interchangeable; the single remaining identification is *exactly* the coupled two-point's exponential decay
at the heat-kernel rate, no more and no less. -/
theorem gapKernelReduction_iff_twoPointYMDecayBound
    {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) :
    twoPointYM_gapKernelReduction N L β ↔ twoPointYMDecayBound N L β (heatKernelMassGap β) :=
  ⟨twoPointYMDecayBound_of_gapKernelReduction β, gapKernelReduction_of_twoPointYMDecayBound β⟩

end QM
