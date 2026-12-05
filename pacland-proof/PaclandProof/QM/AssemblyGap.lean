import Mathlib
import PaclandProof.QM.FullLattice
import PaclandProof.QM.GeneralGMassGap
import PaclandProof.QM.ConnectedNPoint
open MeasureTheory
open QM

/-- **The assembly gap — the mass-gap conjecture itself.**

The ONE thing that must still be PROVED (not defined, not cited) to satisfy the Clay problem: the
general-N heat-kernel spectral gap — the transfer matrix's first-excited/trivial eigenvalue ratio
`1 − a_adj/a_0` — equals the Casimir running mass `1 − e^(−h∨·e^(−cβ))` in the continuum limit.
Everything around it is proved (`asymptoticFreedomExponent_eq`, `npoint_unique_a0_limit`,
`suN_transfer_spectral_gap`, `anyG_spectral_gap`) or citable (Weyl/Peter–Weyl, Selberg). -/
def assemblyGap (n : ℕ) [NeZero n] (c β : ℝ) : Prop :=
  (1 - (∫ U : Matrix.specialUnitaryGroup (Fin n) ℂ,
        Real.exp (β * (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re) *
          ((‖Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)‖ ^ 2 - 1) / ((n : ℝ) ^ 2 - 1)) ∂(suNHaar n)) /
      (∫ U : Matrix.specialUnitaryGroup (Fin n) ℂ,
        Real.exp (β * (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re) ∂(suNHaar n)))
    = 1 - Real.exp (-((GeneralG.dualCoxeter (GeneralG.G.su n) : ℝ) * Real.exp (-c * β)))

/-- **The two proved sides of the assembly gap** — (1) the finite-lattice heat-kernel spectral gap is the
adjoint/trivial ratio (`suN_transfer_spectral_gap`), and (2) the Casimir running mass `1 − e^(−h∨·e^(−cβ))`
is positive (`anyG_spectral_gap`). The identification of the two (the `assemblyGap` itself) is the open
mass-gap conjecture. -/
theorem assembly_gap_two_sides (n : ℕ) [NeZero n] (hn : 2 ≤ n) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) :
    (∃ Δ : ℝ, 0 < Δ ∧ Δ = 1 - (∫ U : Matrix.specialUnitaryGroup (Fin n) ℂ,
        Real.exp (β * (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re) *
          ((‖Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)‖ ^ 2 - 1) / ((n : ℝ) ^ 2 - 1)) ∂(suNHaar n)) /
      (∫ U : Matrix.specialUnitaryGroup (Fin n) ℂ,
        Real.exp (β * (Matrix.trace (U : Matrix (Fin n) (Fin n) ℂ)).re) ∂(suNHaar n))) ∧
    0 < 1 - Real.exp (-((GeneralG.dualCoxeter (GeneralG.G.su n) : ℝ) * Real.exp (-c * β))) := by
  constructor
  · exact (suN_transfer_spectral_gap n hn β hβ).2
  · exact anyG_spectral_gap (GeneralG.G.su n) hn c β hc hβ
