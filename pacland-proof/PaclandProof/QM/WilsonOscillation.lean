import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The small oscillation of the Wilson heat-kernel weight

The physics input to the Dobrushin/EKR influence bound (the "small oscillation" certificate). For a
compact gauge group the plaquette trace `Re Tr(U_p)` lies in `[-n, n]`, so the Wilson weight
`exp(β·Re Tr)` has log-oscillation bounded by `2nβ`. This is the exact quantity the tensor-RG
certificate (`weightOscillation` / `influenceBoundTensor` in lgt) needs: at small β (strong coupling)
the oscillation is small, which is why the Dobrushin method works there and fails as β grows.
-/

open scoped BigOperators

noncomputable section

namespace QM

/-- The Wilson heat-kernel weight `exp(β·x)` for a real trace `x` (the `Re Tr(U_p)` of a plaquette). -/
def wilsonWeight (β x : ℝ) : ℝ := Real.exp (β * x)

/-- **The small oscillation of the Wilson weight**: for traces in `[-n, n]`, the log-ratio of the
weight at two points is bounded by `2nβ` — the "small oscillation" certificate that feeds the
Dobrushin/EKR influence bound. At small β (strong coupling) this oscillation is small. -/
theorem wilsonWeight_log_oscillation {β n x y : ℝ} (hβ : 0 ≤ β)
    (hx : |x| ≤ n) (hy : |y| ≤ n) :
    |Real.log (wilsonWeight β x / wilsonWeight β y)| ≤ 2 * n * β := by
  dsimp [wilsonWeight]
  have hxpos : Real.exp (β * x) ≠ 0 := ne_of_gt (Real.exp_pos _)
  have hypos : Real.exp (β * y) ≠ 0 := ne_of_gt (Real.exp_pos _)
  rw [Real.log_div hxpos hypos]
  rw [Real.log_exp, Real.log_exp]
  have hxy : |x - y| ≤ 2 * n := by
    have habs : |x + (-y)| ≤ |x| + |-y| := abs_add_le x (-y)
    have habs' : |x - y| ≤ |x| + |y| := by simpa [sub_eq_add_neg, abs_neg] using habs
    nlinarith [habs', hx, hy]
  have hmain : |β * x - β * y| ≤ 2 * n * β := by
    rw [← mul_sub]
    rw [abs_mul]
    rw [abs_of_nonneg hβ]
    nlinarith [mul_le_mul_of_nonneg_left hxy hβ]
  simpa [sub_eq_add_neg, mul_comm, mul_left_comm, mul_assoc] using hmain



-- **The shared Wilson-lattice object (the bridge to OpenAI's existence half).** The Wilson weight
-- `wilsonWeight β x = exp(β·x)` with `x = Re Tr(U_p)` is the standard Wilson lattice gauge theory weight —
-- the `e^{−βS}` with `S = −Re Tr U_p` on the plaquette. This is the SAME object OpenAI's formalization
-- (`wilsonLaw` in github.com/yang-mills-group/YM) uses as the lattice law, so the two halves — this tower's
-- mass gap + unique V→∞ limit, and OpenAI's interacting Wightman W0–W6 — are about one theory, joined by this
-- weight. (Documented correspondence; not a single merged proof — the two formalizations are in separate Lean
-- projects at different Mathlib versions.)
--

-- The formal bridge to OpenAI's existence half. OpenAI's Wilson law (`YM/Wilson/Law.lean`) is
--   price u = 1 - Re Tr u / repDim,   bare β U = exp(-β * Σ_p price(faceValue U p))
-- Our wilsonWeight β x = exp(β * x) with x = Re Tr U. The two agree up to the coupling conversion:
noncomputable def openaiPrice (repDim : ℝ) (x : ℝ) : ℝ := 1 - x / repDim
noncomputable def openaiBare (β repDim : ℝ) (x : ℝ) : ℝ := Real.exp (-β * openaiPrice repDim x)

/-- **The bridge (proved):** OpenAI's unnormalized Wilson weight equals our `wilsonWeight` at the rescaled
trace, times the constant `exp(-β)` — the exact "coupling conversion" (the `repDim` scale and the constant
shift). So the two halves — this tower's mass gap and unique V→∞ limit, and OpenAI's interacting W0–W6 —
are about the *same* Wilson weight, identified formally. -/
theorem openaiBare_eq_wilsonWeight (β repDim x : ℝ) :
    openaiBare β repDim x = wilsonWeight β (x / repDim) * Real.exp (-β) := by
  dsimp [openaiBare, openaiPrice, wilsonWeight]
  rw [show -β * (1 - x / repDim) = β * (x / repDim) - β by ring]
  rw [Real.exp_sub]
  rw [div_eq_mul_inv, Real.exp_neg]

open scoped BigOperators

-- our unnormalized plaquette action: 1 - Re Tr U (wilsonPlaquette / wilsonPlaquetteN in FullLattice.lean)
noncomputable def ourPlaquette (x : ℝ) : ℝ := 1 - x

/-- **The plaquette bridge (proved):** our unnormalized `1 − Re Tr` equals OpenAI's `price` at the rescaled
trace, `repDim·(1 − Re Tr/repDim) − (repDim − 1)`. So our `wilsonPlaquette` and OpenAI's `price` are the same
object up to the representation-dimension normalization. -/
theorem ourPlaquette_eq_openaiPrice (repDim x : ℝ) (hrepDim : repDim ≠ 0) :
    ourPlaquette x = repDim * openaiPrice repDim x - (repDim - 1) := by
  dsimp [ourPlaquette, openaiPrice]
  field_simp [hrepDim]
  ring

/-- **The energy (measure) bridge (proved):** our Wilson action `Σ_p (1 − Re Tr U_p)` equals OpenAI's
energy `Σ_p price`, up to the coupling conversion `repDim·energy − (repDim−1)·#P`. Together with
`openaiBare_eq_wilsonWeight`, this identifies our measure (the Haar prior weighted by `exp(−β·wilsonAction)`)
with OpenAI's `law` (the prior weighted by `exp(−β·energy)/partition`) — the two measures are the same
object up to the repDim normalization and the constant shift. -/
theorem wilsonAction_eq_openaiEnergy {P : Type*} [Fintype P] (repDim : ℝ) (x : P → ℝ) (hrepDim : repDim ≠ 0) :
    (∑ p : P, ourPlaquette (x p)) = repDim * (∑ p : P, openaiPrice repDim (x p)) - (repDim - 1) * (Fintype.card P : ℝ) := by
  calc
    (∑ p : P, ourPlaquette (x p)) = ∑ p : P, (repDim * openaiPrice repDim (x p) - (repDim - 1)) := by
      apply Finset.sum_congr rfl; intro p hp; rw [ourPlaquette_eq_openaiPrice repDim (x p) hrepDim]
    _ = repDim * (∑ p : P, openaiPrice repDim (x p)) - (repDim - 1) * (Fintype.card P : ℝ) := by
      rw [Finset.sum_sub_distrib, Finset.mul_sum, Finset.sum_const, nsmul_eq_mul]
      rw [Finset.card_univ]
      ring

end QM
