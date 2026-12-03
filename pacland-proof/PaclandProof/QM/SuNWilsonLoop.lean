import Mathlib

/-!
# The Wilson-loop observable — the Elitzur correction (step 4 of the SU(N) adjoint ladder)

The gauge-invariant observable of lattice Yang–Mills is the **Wilson loop** — the trace of a CLOSED
holonomy (a plaquette or a larger loop) — not the trace of a single link, which is gauge-variant and
vanishes by Elitzur's theorem. This file kernel-checks the trace's cyclicity: conjugation by a group
element leaves the trace of a closed holonomy unchanged, so `Re Tr(U_p)` (the plaquette action, and
the adjoint character's `χ_adj = |χ_fund|² − 1` substrate) is gauge-invariant. This is what ties the
adjoint coefficient `c_adj` to a physical observable: the adjoint (the Wilson-loop sector) is the
gauge-invariant mass-gap pin, while the fundamental trace is killed by Elitzur.
-/

noncomputable section

namespace QM

/-- **The Wilson loop is gauge-invariant** — conjugation by a group element leaves the trace of a
closed holonomy unchanged (the trace is cyclic: `Tr(g·A·g⁻¹) = Tr(g⁻¹·g·A) = Tr A`). This is the
Elitzur correction made concrete: the gauge-invariant observable is the Wilson loop, not the
gauge-variant trace of a single link. -/
theorem wilson_loop_gauge_invariant (n : ℕ) (A g : Matrix (Fin n) (Fin n) ℂ) [Invertible g] :
    Matrix.trace (g * A * g⁻¹) = Matrix.trace A := by
  calc
    Matrix.trace (g * A * g⁻¹) = Matrix.trace ((g * A) * g⁻¹) := by rw [Matrix.mul_assoc]
    _ = Matrix.trace (g⁻¹ * (g * A)) := Matrix.trace_mul_comm _ _
    _ = Matrix.trace ((g⁻¹ * g) * A) := by rw [Matrix.mul_assoc]
    _ = Matrix.trace A := by simp

end QM
