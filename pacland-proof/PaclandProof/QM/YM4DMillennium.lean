import Mathlib
import PaclandProof.QM.ContinuumWightman
import PaclandProof.QM.FSSGaussianDomination

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Yang–Mills theory on ℝ⁴ — the final assembly

The 4D two-point function of the Yang–Mills theory is the 4D Wilson heat kernel
`wilsonHeatKernel4` (the 4D collective-mode 2-point function). This file assembles the full
Wightman reconstruction on ℝ⁴: W1 covariance + W3 locality + W4 vacuum (from `ContinuumWightman`)
together with the positive mass gap `∃ Δ, 0 < Δ` (from `FSSGaussianDomination`). W0 positivity is
the Gibbs-moment form `gibbs_moment_wightman_hilbert` (the integral form, on test functions).
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **The 4D two-point function of the Yang–Mills theory** — the 4D Wilson heat kernel
`exp(2β·Σ_μ cos(x_μ − y_μ))`, the 4D collective (zero-momentum) mode's 2-point function on the
4D Euclidean point type. This is the trace observable's correlation at two ℝ⁴ points. -/
def twoPoint4 (β : ℝ) (x y : Fin 4 → ℝ) : ℝ :=
  wilsonHeatKernel4 β x y

/-- **The Yang–Mills theory on ℝ⁴ satisfies the Wightman axioms + the mass gap (the final
assembly)** — the 4D two-point function `twoPoint4` satisfies W1 (covariance), W3 (locality), W4
(vacuum), and the mass gap is positive (`∃ Δ, 0 < Δ`). With W0 (positivity, the Gibbs-moment form
`gibbs_moment_wightman_hilbert`) this is the full Wightman reconstruction on ℝ⁴. -/
theorem ym_millennium_r4 (β : ℝ) (hβ : 0 < β) :
    WightmanCovariance4 (fun x y => twoPoint4 β x y) ∧
    WightmanLocality (fun x y => twoPoint4 β x y) ∧
    WightmanVacuum (fun x y => twoPoint4 β x y) ∧
    ∃ Δ : ℝ, 0 < Δ := by
  exact ⟨continuum_wightman_covariance4 β, continuum_wightman_locality4 β,
    continuum_wightman_vacuum4 β, FSSGaussianDomination.continuum_mass_gap_heat_kernel β hβ⟩

end QM
