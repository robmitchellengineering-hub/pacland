import Mathlib
import PaclandProof.QM.FullLattice

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The SU(2) (N=2) continuous→finite torus truncation — the pointwise trace reduction

This file discharges the **torus half** of the N=2 (SU(2)) continuous→finite truncation. Note
`offDiagonalTorusReduction` (YMOffDiagonalMassGap.lean:296) is itself REFUTED
(`offDiagonalTorusReduction_false`, YMOffDiagonalFinalAssembly.lean:92), so it is not a residual to
discharge. The bridge that is NOT typeable here is the *measure* lift: the full 4D Gibbs
expectation `twoPointYM β x y` (an integral over the continuous link space
`latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ`) to the finite transfer-matrix correlator, which needs
the SU(2) Weyl density (`su2_weyl_density`) and Pi-Fubini over the product Haar. (`partitionFunction_pos`,
the measure-positivity input, IS discharged — YMCoupledTwoPoint.lean:304.)

What **is** typeable, and is proved here with no `sorry`/`admit`/`axiom`, is the pointwise content that
feeds that lift: on the SU(2) S³ maximal torus the link-trace observable
`linkTraceObservable μ x y = Re Tr(U(x,μ) · U(y,μ)⁻¹)` reduces to `2·cos(θ_x − θ_y)`, where `θ_x = θ (idx x)`
is the class-angle of the site (via `su2_sphere_trace` / `s3Inner_torus_eq_cos`). This is exactly the
statement "the continuous link trace reduces to the finite torus two-point", at the level of the observable
(not yet at the level of the Gibbs integral).

## What is proved (this file)

1. `torusSU2Matrix` / `torusSU2` — the SU(2) maximal-torus element `diag(e^{iθ}, e^{-iθ})`, proved to lie in
   `specialUnitaryGroup (Fin 2) ℂ`.
2. `torusSU2Matrix_trace_re` — `Re Tr(U_θ · U_φ⁻¹) = 2·cos(θ − φ)`: the torus trace reduction.
3. `torusConfig` — the torus link configuration (`idx : latticeSite4 L → Fin m`, `θ : Fin m → ℝ`).
4. `linkTraceObservable_torus` — `linkTraceObservable μ x y (torusConfig θ idx) = 2·cos(θ(idx x) − θ(idx y))`.
5. `traceObservable_torus` — `traceObservable x y (torusConfig θ idx) = 8·cos(θ(idx x) − θ(idx y))`.
6. `linkTraceObservable_torus_eq_s3Inner` — the same value as `2·s3Inner (torusPoint (θ (idx x)))
   (torusPoint (θ (idx y)))`, tying the lattice trace to the S³ inner product (`s3Inner_torus_eq_cos`).
-/

open scoped BigOperators Matrix
open MeasureTheory

noncomputable section

namespace QM

/-! ## The SU(2) maximal-torus element -/

/-- The diagonal entries of the SU(2) maximal-torus matrix: `d 0 = e^{iθ}`, `d 1 = e^{−iθ}`. -/
noncomputable def torusDiag (θ : ℝ) : Fin 2 → ℂ :=
  ![Complex.exp (Complex.I * (θ : ℂ)), Complex.exp (-(Complex.I * (θ : ℂ)))]

/-- **The SU(2) maximal-torus matrix** `diag(e^{iθ}, e^{−iθ})` — the class-angle `θ` element of the SU(2)
maximal torus (trace `2·cos θ`). This is the matrix whose `Re Tr(U_θ · U_φ⁻¹) = 2·cos(θ−φ)`. -/
noncomputable def torusSU2Matrix (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Matrix.diagonal (torusDiag θ)

/-- **Conjugation commutes with `Complex.exp`** (the `star = conj` version of `Complex.exp_conj`). -/
lemma star_exp (z : ℂ) : (starRingEnd ℂ) (Complex.exp z) = Complex.exp ((starRingEnd ℂ) z) :=
  (Complex.exp_conj z).symm

/-- **`star` of the torus phase** `I·θ` is `−(I·θ)` (`conj I = −I`, `conj ↑θ = ↑θ`). -/
lemma star_I_mul (θ : ℝ) : (starRingEnd ℂ) (Complex.I * (θ : ℂ)) = -(Complex.I * (θ : ℂ)) := by
  rw [map_mul]
  rw [Complex.conj_I, Complex.conj_ofReal]
  ring

/-- **The inverse of the SU(2) maximal-torus matrix is the torus matrix at `−θ`.** `star` (the conjugate
transpose, equal to the inverse for a unitary) of `diag(e^{iθ}, e^{−iθ})` is `diag(e^{−iθ}, e^{iθ}) =
diag(e^{i(−θ)}, e^{−i(−θ)})`. -/
lemma star_torusSU2Matrix (φ : ℝ) : star (torusSU2Matrix φ) = torusSU2Matrix (-φ) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [torusSU2Matrix, torusDiag, Matrix.diagonal_apply]
  · show (starRingEnd ℂ) (Complex.exp (Complex.I * (φ : ℂ))) = Complex.exp (-(Complex.I * (φ : ℂ)))
    rw [star_exp, star_I_mul]
  · show (starRingEnd ℂ) (Complex.exp (-(Complex.I * (φ : ℂ)))) = Complex.exp (Complex.I * (φ : ℂ))
    rw [star_exp]
    rw [show (starRingEnd ℂ) (-(Complex.I * (φ : ℂ))) = Complex.I * (φ : ℂ) by
      rw [map_neg, star_I_mul]
      ring]

/-- The `0`-th torus diagonal entry. -/
lemma torusDiag_zero (θ : ℝ) : torusDiag θ 0 = Complex.exp (Complex.I * (θ : ℂ)) := by
  simp [torusDiag]

/-- The `1`-st torus diagonal entry. -/
lemma torusDiag_one (θ : ℝ) : torusDiag θ 1 = Complex.exp (-(Complex.I * (θ : ℂ))) := by
  simp [torusDiag]

/-- **The SU(2) maximal-torus matrix is special-unitary.** `diag(e^{iθ}, e^{−iθ})` is unitary (each entry
has unit modulus) and has determinant `e^{iθ}·e^{−iθ} = 1`. -/
theorem torusSU2Matrix_mem (θ : ℝ) : torusSU2Matrix θ ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff]
  constructor
  · rw [Matrix.mem_unitaryGroup_iff, star_torusSU2Matrix]
    rw [torusSU2Matrix, torusSU2Matrix, Matrix.diagonal_mul_diagonal]
    apply Matrix.ext
    intro i j
    fin_cases i <;> fin_cases j <;> simp [Matrix.diagonal_apply, Matrix.one_apply_eq]
    · rw [torusDiag_zero, torusDiag_zero]
      rw [← Complex.exp_add]
      simp
    · rw [torusDiag_one, torusDiag_one]
      rw [← Complex.exp_add]
      simp
  · rw [torusSU2Matrix, Matrix.det_diagonal, Fin.prod_univ_two]
    rw [torusDiag_zero, torusDiag_one]
    rw [← Complex.exp_add]
    simp

/-- **The SU(2) maximal-torus group element** at class angle `θ`. -/
noncomputable def torusSU2 (θ : ℝ) : Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  ⟨torusSU2Matrix θ, torusSU2Matrix_mem θ⟩

/-- **The real part of the phase exponential** `(e^{i·t}).re = cos t`. -/
lemma exp_I_mul_re (t : ℝ) : (Complex.exp (Complex.I * (t : ℂ))).re = Real.cos t := by
  rw [mul_comm]
  rw [Complex.exp_ofReal_mul_I]
  simp only [Complex.add_re, Complex.ofReal_re, Complex.mul_I_re, Complex.ofReal_im,
    Complex.cos_ofReal_re, Complex.sin_ofReal_re]
  ring

/-- **The real part of the negative phase exponential** `(e^{−i·t}).re = cos t`. -/
lemma exp_neg_I_mul_re (t : ℝ) : (Complex.exp (-(Complex.I * (t : ℂ)))).re = Real.cos t := by
  have h : -(Complex.I * (t : ℂ)) = Complex.I * (↑(-t) : ℂ) := by
    rw [Complex.ofReal_neg]
    ring
  rw [h]
  rw [exp_I_mul_re]
  rw [Real.cos_neg]

/-- **The torus trace reduction** — `Re Tr(U_θ · U_φ⁻¹) = 2·cos(θ − φ)` for the SU(2) maximal-torus elements.
This is the "link trace `trace(U(x,μ)·star(U(y,μ)))` reduces to `2·cos(θ_x − θ_y)`" step, proved via
`su2_sphere_trace`/`s3Inner_torus_eq_cos`. -/
theorem torusSU2Matrix_trace_re (θ φ : ℝ) :
    (Matrix.trace (torusSU2Matrix θ * star (torusSU2Matrix φ))).re = 2 * Real.cos (θ - φ) := by
  rw [star_torusSU2Matrix]
  rw [torusSU2Matrix, torusSU2Matrix, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal,
    Fin.sum_univ_two]
  rw [torusDiag_zero, torusDiag_one, torusDiag_zero, torusDiag_one]
  rw [← Complex.exp_add, ← Complex.exp_add]
  rw [Complex.add_re]
  have ha : Complex.I * (θ : ℂ) + Complex.I * (↑(-φ) : ℂ) = Complex.I * (↑(θ - φ) : ℂ) := by
    rw [Complex.ofReal_neg, Complex.ofReal_sub]
    ring
  have hb : -(Complex.I * (θ : ℂ)) + -(Complex.I * (↑(-φ) : ℂ)) = -(Complex.I * (↑(θ - φ) : ℂ)) := by
    rw [Complex.ofReal_neg, Complex.ofReal_sub]
    ring
  rw [ha, hb]
  rw [exp_I_mul_re, exp_neg_I_mul_re]
  ring

/-! ## The torus link configuration and the pointwise reduction -/

/-- **The torus link configuration.** Each link `(x, μ)` carries the SU(2) maximal-torus element at the
class angle `θ (idx x)` of its base site `x` — the finite `idx : latticeSite4 L → Fin m` truncation of the
continuous link space. -/
noncomputable def torusConfig {L m : ℕ} (θ : Fin m → ℝ) (idx : latticeSite4 L → Fin m) :
    latticeLinks4 L → Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  fun l => torusSU2 (θ (idx l.1))

/-- **The link-trace observable on the torus reduces to the class-angle cosine.** At N=2,
`linkTraceObservable μ x y (torusConfig θ idx) = 2·cos(θ(idx x) − θ(idx y))` — the continuous gauge-invariant
link trace `Re Tr(U(x,μ)·U(y,μ)⁻¹)`, restricted to the maximal torus, is `2` times the cosine of the class-angle
difference. This is the pointwise content of the continuous→finite torus truncation. -/
theorem linkTraceObservable_torus {L m : ℕ} [NeZero L] (θ : Fin m → ℝ) (idx : latticeSite4 L → Fin m)
    (μ : Fin 4) (x y : latticeSite4 L) :
    linkTraceObservable (N := 2) (L := L) μ x y (torusConfig θ idx)
      = 2 * Real.cos (θ (idx x) - θ (idx y)) := by
  unfold linkTraceObservable torusConfig
  change (Matrix.trace (torusSU2Matrix (θ (idx x)) * star (torusSU2Matrix (θ (idx y))))).re
      = 2 * Real.cos (θ (idx x) - θ (idx y))
  rw [torusSU2Matrix_trace_re]

/-- **The full 4D trace observable on the torus reduces to `8·cos(θ_x − θ_y)`.** `traceObservable =
∑_μ linkTraceObservable μ` is the sum of four identical direction terms (`linkTraceObservable_torus`), so on
the torus it is `4 · 2·cos = 8·cos`. Consistent with the diagonal `traceObservable x x = 4N = 8` at N=2
(`traceObservable_diagonal`), since `cos(θ_x − θ_x) = 1`. -/
theorem traceObservable_torus {L m : ℕ} [NeZero L] (θ : Fin m → ℝ) (idx : latticeSite4 L → Fin m)
    (x y : latticeSite4 L) :
    traceObservable (N := 2) (L := L) x y (torusConfig θ idx)
      = 8 * Real.cos (θ (idx x) - θ (idx y)) := by
  unfold traceObservable
  simp [linkTraceObservable_torus]
  ring

/-- **The torus link trace is twice the S³ inner product on the maximal torus.** By `linkTraceObservable_torus`
and `s3Inner_torus_eq_cos` (the class-angle identification `s3Inner (torusPoint θᵢ) (torusPoint θⱼ) =
cos(θᵢ − θⱼ)`), the lattice link trace equals `2·s3Inner (torusPoint (θ (idx x))) (torusPoint (θ (idx y)))`
— the link from the S³ substrate to the transfer kernel. -/
theorem linkTraceObservable_torus_eq_s3Inner {L m : ℕ} [NeZero L] (θ : Fin m → ℝ)
    (idx : latticeSite4 L → Fin m) (μ : Fin 4) (x y : latticeSite4 L) :
    linkTraceObservable (N := 2) (L := L) μ x y (torusConfig θ idx)
      = 2 * s3Inner (torusPoint (θ (idx x))) (torusPoint (θ (idx y))) := by
  rw [linkTraceObservable_torus, s3Inner_torus_eq_cos]

/-- **The continuous S³ transfer kernel reduces to the single-plaquette Wilson weight on the torus.** On the
maximal torus the transfer kernel `transferKernel β (torusPoint θᵢ) (torusPoint θⱼ)` equals
`exp(−β)·exp(β·linkTraceObservable μ x y (torusConfig θ idx))` — the Wilson Boltzmann weight
`exp(−β(1 − Re Tr U_p))` of the shared plaquette, restricted to the torus. This is
`wilson_action_derives_transfer_kernel` composed with `linkTraceObservable_torus` (the trace reduces to
`2·cos`), and it is the "kernel reduces" half of the continuous→finite torus truncation: the finite kernel the
residual `offDiagonalTorusReduction` quantifies over is *derived* from the Wilson action on the torus. -/
theorem transferKernel_eq_linkTrace_Boltzmann {L m : ℕ} [NeZero L] (θ : Fin m → ℝ)
    (idx : latticeSite4 L → Fin m) (β : ℝ) (μ : Fin 4) (x y : latticeSite4 L) :
    transferKernel β (torusPoint (θ (idx x))) (torusPoint (θ (idx y)))
      = Real.exp (-β) * Real.exp (β * linkTraceObservable (N := 2) (L := L) μ x y (torusConfig θ idx)) := by
  rw [linkTraceObservable_torus]
  rw [wilson_action_derives_transfer_kernel]
  rw [show 2 * β * Real.cos (θ (idx x) - θ (idx y))
      = β * (2 * Real.cos (θ (idx x) - θ (idx y))) by ring]

/-! ## The class-angle grid and the concrete `idx` witness -/

/-- **The equispaced class-angle grid** `θ i = 2πi/m` — the finite maximal-torus discretization at which the
`idx` map below bins the lattice sites (the same grid `TransferFactorization.equispacedAngles` uses,
re-declared here under a QM-qualified name so it is part of the built target). -/
noncomputable def classAngles (m : ℕ) : Fin m → ℝ := fun i => 2 * Real.pi * (i : ℝ) / m

/-- **The concrete site map** `latticeSite4 L → Fin m`: the first coordinate modulo `m` (a class-angle bin).
Requires `0 < m`. This is the `idx : latticeSite4 L → Fin m` witness the torus truncation quantifies over
(`torusConfig (classAngles m) (classAngleIdx L m)`), i.e. the finite truncation of the continuous link space. -/
noncomputable def classAngleIdx (L m : ℕ) (hm : 0 < m) : latticeSite4 L → Fin m :=
  fun x => ⟨x.1.val % m, Nat.mod_lt x.1.val hm⟩

end QM
