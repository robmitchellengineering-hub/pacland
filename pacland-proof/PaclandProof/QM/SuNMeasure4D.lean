import Mathlib

/-!
# The full 4D SU(N) lattice measure — rung 4 of the Weyl ladder

The lattice Yang–Mills measure assembles the pieces into one object::

    μ(dU) = (1/Z) · ∏_{links} dU · exp(β · Σ_{plaquettes} Re Tr U_p)

where `dU` is the normalised Haar measure on SU(N) and `U_p` the plaquette holonomy. On the
diagonal torus (the base the tower already works in), `Re Tr U_p = 2·cos θ_p`, so the action is
`S(θ) = Σ_p 2·cos θ_p`. This file kernel-checks the two facts that make the measure well-defined:
the action is bounded and the density `exp(β·S)` is strictly positive. The full-group generalisation
is the Weyl integration formula (`SuNWeylIntegral`) + the character expansion (`SuNCharacter`).
-/

open scoped BigOperators

noncomputable section

namespace QM

/-- The full-lattice Wilson action on the diagonal torus: `S(θ) = Σ_p 2·cos θ_p` (the `Re Tr U_p`
of each plaquette). This is `+Σ Re Tr` — the form that concentrates at the trivial connection. -/
def wilsonAction {m : ℕ} (θ : Fin m → ℝ) : ℝ :=
  ∑ p : Fin m, 2 * Real.cos (θ p)

/-- The lattice measure density `exp(β·S)` (the Gibbs weight; `1/Z` is the partition normalisation,
omitted here since it is the single global constant). -/
def latticeDensity (β : ℝ) {m : ℕ} (θ : Fin m → ℝ) : ℝ :=
  Real.exp (β * wilsonAction θ)

/-- **The density is strictly positive** — `exp(β·S) > 0` for every configuration, so the lattice
measure `exp(β·S)·∏dU` is a genuine (positive) measure, never zero or negative. -/
theorem latticeDensity_pos (β : ℝ) {m : ℕ} (θ : Fin m → ℝ) :
    0 < latticeDensity β θ := by
  exact Real.exp_pos _

/-- **The action is bounded** — `|S(θ)| ≤ 2m`, since `|2·cos θ_p| ≤ 2` termwise. This is the
per-plaquette oscillation bound that makes the partition function `Z = ∫ exp(β·S)` finite on the
compact torus (and on the compact group SU(N), via `Re Tr ∈ [−N, N]`). -/
theorem wilsonAction_bounded {m : ℕ} (θ : Fin m → ℝ) :
    |wilsonAction θ| ≤ 2 * (m : ℝ) := by
  rw [wilsonAction]
  calc
    |∑ p : Fin m, 2 * Real.cos (θ p)| ≤ ∑ p : Fin m, |2 * Real.cos (θ p)| := by
      exact (Finset.abs_sum_le_sum_abs (s := Finset.univ) (f := fun p : Fin m => 2 * Real.cos (θ p)))
    _ ≤ ∑ p : Fin m, 2 := by
      refine Finset.sum_le_sum ?_
      intro p _
      have hcos : |Real.cos (θ p)| ≤ 1 := Real.abs_cos_le_one (θ p)
      calc
        |2 * Real.cos (θ p)| = 2 * |Real.cos (θ p)| := by rw [abs_mul]; norm_num
        _ ≤ 2 * 1 := by gcongr
        _ = 2 := by norm_num
    _ = 2 * (m : ℝ) := by simp [Finset.sum_const, nsmul_eq_mul]; ring

end QM
