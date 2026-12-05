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

/-- **The running mass's two-sided Taylor** — `x/2 ≤ 1 − e^(−x) ≤ x` for `0 ≤ x ≤ 1`.
For the Casimir running mass `1 − e^(−h∨·e^(−cβ))` this sandwiches it between `h∨·e^(−cβ)/2` and
`h∨·e^(−cβ)` (the weak-coupling/continuum-limit regime `h∨·e^(−cβ) ≤ 1`). A building block for the
assembly-gap identification. -/
theorem one_sub_exp_neg_le (x : ℝ) :
    1 - Real.exp (-x) ≤ x := by
  have h : 1 - x ≤ Real.exp (-x) := Real.one_sub_le_exp_neg x
  linarith

/-- The lower Taylor half `x/2 ≤ 1 − e^(−x)` for `0 ≤ x ≤ 1` (via `e^(−x) ≤ 1/(1+x) ≤ 1 − x/2`). -/
theorem one_sub_exp_neg_ge_half (x : ℝ) (hx0 : 0 ≤ x) (hx1 : x ≤ 1) :
    x / 2 ≤ 1 - Real.exp (-x) := by
  have hpos : 0 < 1 + x := by nlinarith
  have h_exp_le_inv : Real.exp (-x) ≤ (1 + x)⁻¹ := by
    rw [Real.exp_neg]
    exact (inv_le_inv₀ (Real.exp_pos x) hpos).mpr (by simpa [add_comm] using Real.add_one_le_exp x)
  have h_inv_le : (1 + x)⁻¹ ≤ 1 - x / 2 := by
    rw [inv_eq_one_div]
    field_simp [hpos.ne']
    nlinarith [sq_nonneg x, hx1]
  have h_exp_le : Real.exp (-x) ≤ 1 - x / 2 := h_exp_le_inv.trans h_inv_le
  linarith

theorem su2_confinement_scale_separation (β : ℝ) (hβ : 0 < β) :
    Real.exp (-(12 * Real.pi ^ 2 / 11) * β) ≤ 1 / β := by
  let c : ℝ := 12 * Real.pi ^ 2 / 11
  have hc : 1 ≤ c := by
    dsimp [c]
    nlinarith [Real.pi_gt_three]
  have h_exp_le : Real.exp (-c * β) ≤ (c * β)⁻¹ := by
    have hpos : 0 < c * β := by dsimp [c]; positivity
    rw [show -c * β = -(c * β) by ring]
    rw [Real.exp_neg]
    rw [inv_le_inv₀ (Real.exp_pos (c * β)) hpos]
    have h1 : c * β ≤ Real.exp (c * β) := by
      have h : c * β + 1 ≤ Real.exp (c * β) := by simpa [add_comm] using Real.add_one_le_exp (c * β)
      exact le_trans (le_add_of_nonneg_right (by nlinarith)) h
    exact h1
  have h_inv_le : (c * β)⁻¹ ≤ β⁻¹ := by
    rw [inv_le_inv₀ (by dsimp [c]; positivity) hβ]
    nlinarith [hc, hβ]
  simpa [c, one_div, mul_comm] using h_exp_le.trans h_inv_le

