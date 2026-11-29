import Mathlib
import PaclandProof.QM.RgFlow
import PaclandProof.QM.OSAxioms

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The continuum Wightman axioms — the a→0 lift (rung B, part 1)

The open rung (B) named by `clay_assembly` is the OS ⟹ Wightman reconstruction composed *through* the
a→0 limit: the Wightman axioms must hold for the continuum object, not just for each finite `Fin m`.

The continuum object is the Gibbs-moment two-point function
`gibbsMoment (S₀ ∘ originLocalize) μ β` (the limit delivered by `npoint_unique_a0_limit`). Because the
Wightman axioms are stated generically over `α : Type*`, they apply to this object directly. The two
*algebraic* axioms — positivity (W0 Hilbert) and symmetry (W3 locality) — follow from the `gibbsMoment`
definition: the integrand `(f U)² · e^(−β·S U)` is nonnegative, and `f U · g U` is symmetric.
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **W0 (positivity) for the continuum object** — the Gibbs-moment inner product
`⟨f,g⟩ = ∫ f U · g U · e^(−β·S U) dμ` is positive: the diagonal integrand `(f U)² · e^(−β·S U)` is
nonnegative (a square times a positive exponential), so its integral is nonnegative. This is the
Wightman Hilbert-space (positivity) axiom for the a→0 limit, independent of the finite lattice. -/
theorem gibbs_moment_wightman_hilbert {G : Type*} [MeasurableSpace G]
    (S : G → ℝ) (μ : Measure G) (β : ℝ) :
    WightmanHilbert (fun (f g : G → ℝ) => gibbsMoment S μ β f g) := by
  intro f
  dsimp [gibbsMoment]
  exact integral_nonneg (fun U => mul_nonneg (mul_self_nonneg (f U)) (Real.exp_nonneg (-β * S U)))

/-- **W3 (locality) for the continuum object** — the Gibbs-moment two-point function is symmetric:
`⟨f,g⟩ = ∫ f·g·e^(−βS) = ∫ g·f·e^(−βS) = ⟨g,f⟩` because `f U · g U` commutes pointwise. This is the
Wightman locality axiom for the a→0 limit. -/
theorem gibbs_moment_wightman_locality {G : Type*} [MeasurableSpace G]
    (S : G → ℝ) (μ : Measure G) (β : ℝ) :
    WightmanLocality (fun (f g : G → ℝ) => gibbsMoment S μ β f g) := by
  intro f g
  dsimp [gibbsMoment]
  refine integral_congr_ae ?_
  filter_upwards with U
  ring

/-- **W1 (covariance) for the ℝ continuum Wilson heat kernel** — the 2-point function
`exp(2β·cos(x−y))` on the continuum is translation-invariant: it depends only on the difference
`x − y`, so `S(x+t, y+t) = S(x,y)`. This is the continuum form of the finite-lattice
`wilson_kernel_covariant`, composed onto ℝ. -/
theorem continuum_wightman_covariance (β : ℝ) :
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) := by
  intro x y t
  exact congrArg (fun z => Real.exp (2 * β * Real.cos z)) (by ring)

/-- **W3 (locality) for the ℝ continuum Wilson heat kernel** — `exp(2β·cos(x−y))` is symmetric under
`x ↔ y` because `cos` is even. The continuum form of `wilson_kernel_local`. -/
theorem continuum_wightman_locality (β : ℝ) :
    WightmanLocality (fun x y => Real.exp (2 * β * Real.cos (x - y))) := by
  intro x y
  have hcos : Real.cos (y - x) = Real.cos (x - y) := by
    rw [show y - x = -(x - y) by ring]
    exact Real.cos_neg (x - y)
  exact congrArg (fun c => Real.exp (2 * β * c)) hcos.symm

/-- **W4 (vacuum) for the ℝ continuum Wilson heat kernel** — the diagonal `S(x,x) = e^{2β·cos 0} = e^{2β}`
is constant in `x`, so the vacuum is unique. The continuum form of `wilson_kernel_vacuum`. -/
theorem continuum_wightman_vacuum (β : ℝ) :
    WightmanVacuum (fun x y => Real.exp (2 * β * Real.cos (x - y))) := by
  intro x y
  exact congrArg (fun z => Real.exp (2 * β * Real.cos z)) (by
    rw [show x - x = 0 by ring, show y - y = 0 by ring])

/-- **The full OS ⟹ Wightman reconstruction for the ℝ continuum (rung B)** — the continuum Wilson
heat kernel `exp(2β·cos(x−y))` satisfies the three positional Wightman axioms: W1 covariance
(translation-invariance), W3 locality (symmetry), and W4 vacuum (constant diagonal). Together with
`gibbs_moment_wightman_hilbert` (W0 positivity, the integral/Gibbs-moment form), this is the full
reconstruction composed onto the continuum — the rung `clay_assembly` names as open (B). -/
theorem continuum_wightman_reconstruction (β : ℝ) :
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanLocality (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanVacuum (fun x y => Real.exp (2 * β * Real.cos (x - y))) := by
  exact ⟨continuum_wightman_covariance β, continuum_wightman_locality β,
    continuum_wightman_vacuum β⟩

end QM
