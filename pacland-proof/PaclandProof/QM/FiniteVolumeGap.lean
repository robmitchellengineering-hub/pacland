import Mathlib
import PaclandProof.QM.Bessel

/-! Finite-volume → continuum thermodynamic limit (the real remaining seam).
Defines the uniform torus grid and the finite-volume normalized second eigenvalue
`λ₁(m)`, whose convergence to `I₁(2β)/I₀(2β)` (the continuum Bessel ratio, already
identified via `heat_kernel_eigenfunction_cos` + `integral_exp_cos_two_pi`) is the
Lüscher finite-size bound the reverse-audit flagged as un-wired. -/
open scoped BigOperators
noncomputable section
namespace QM

/-- The uniform m-point torus grid: `θ_j = 2π·j/m` for `j : Fin m`. -/
def torusGrid (m : ℕ) (i : Fin m) : ℝ := 2 * Real.pi * (i : ℝ) / (m : ℝ)

/-- The finite-volume normalized second eigenvalue: the cos-eigenvector Rayleigh quotient
at θ = 0 (the transfer `wilsonTransferMatrix` is translation-invariant/circulant, so the
eigenvalue is independent of the base point). -/
def finiteEigenvalue (m : ℕ) [NeZero m] (β : ℝ) : ℝ :=
  (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j)) * Real.cos (torusGrid m j))
    / (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j)))

/-- The target: the finite-volume normalized second eigenvalue converges to the continuum
Bessel ratio `I₁(2β)/I₀(2β)` (the thermodynamic limit). This is the Lüscher seam to close. -/
def finiteVolumeContinuumJoin (β : ℝ) : Prop :=
  Filter.Tendsto (fun m : ℕ => finiteEigenvalue (m + 1) β) Filter.atTop
    (nhds (besselI 1 (2 * β) / besselI 0 (2 * β)))

end QM
