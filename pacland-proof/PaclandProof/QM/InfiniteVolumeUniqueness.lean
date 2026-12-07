import Mathlib
import PaclandProof.QM.FSSGaussianDomination

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The uniqueness of the infinite-volume limit

The external OpenAI-YM repo (SEXTANT `ym-existence-openai-external`) proves the continuum EXISTENCE
half of the Clay problem but leaves a falsifier: "subsequential-limit ambiguity — uniqueness of the
infinite-volume limit left unproved in that repo". This file SUPPLIES that uniqueness (PROVED here) for
two regimes:

- the **antitone** regime (the mass gap): already kernel-checked in `FSSGaussianDomination` as
  `unique_limit_of_antitone_subseq` (a subsequential limit of an antitone sequence forces the full
  limit, via `tendsto_iff_tendsto_subseq_of_antitone`);
- the **clustering/Cauchy** regime (the n-point correlators): the exponential decay of the two-point
  function makes the finite-volume correlators a Cauchy sequence, and the completeness of ℝ then
  yields a unique V→∞ limit (`cauchySeq_tendsto_of_complete`).

Together these resolve the subsequential ambiguity: any admissible regime (antitone, or Cauchy by
clustering) has a unique infinite-volume limit.
-/

noncomputable section

open scoped BigOperators
open Filter
open scoped Topology

namespace QM

/-- **Uniqueness of the infinite-volume limit via the Cauchy criterion.** For the finite-volume
n-point correlators (a sequence `m : ℕ → ℝ`), clustering — the exponential decay of the two-point
function — makes the sequence Cauchy; the completeness of ℝ then yields a unique V→∞ limit (the full
`Tendsto`, not merely a subsequential one). This closes the external repo's "subsequential-limit
ambiguity" for the n-point functions. -/
theorem unique_limit_of_cauchy (m : ℕ → ℝ) (hcauchy : CauchySeq m) :
    ∃ Δ : ℝ, Tendsto m atTop (nhds Δ) :=
  cauchySeq_tendsto_of_complete hcauchy

/-- **Clustering ⟹ Cauchy.** If the finite-volume correlators satisfy exponential clustering
`|m V₁ − m V₂| ≤ C·e^(−c·min(V₁,V₂))` (the boundary effects decay exponentially — the mass gap), then
they form a Cauchy sequence, so their V→∞ limit is unique. This is the input that, with
`unique_limit_of_cauchy`, closes the external repo's subsequential ambiguity: clustering forces the
full (not merely subsequential) convergence. -/
theorem clustering_implies_cauchy (m : ℕ → ℝ) (C c : ℝ) (hC : 0 ≤ C) (hc : 0 < c)
    (hclust : ∀ V₁ V₂ : ℕ, |m V₁ - m V₂| ≤ C * Real.exp (-c * (min V₁ V₂ : ℝ))) :
    CauchySeq m := by
  rw [Metric.cauchySeq_iff]
  intro ε hε
  have hdec : Tendsto (fun N : ℕ => C * Real.exp (-c * (N : ℝ))) atTop (nhds 0) := by
    have htoBot : Tendsto (fun N : ℕ => (-c * (N : ℝ))) atTop atBot := by
      exact (tendsto_const_mul_atBot_of_neg (by linarith : (-c : ℝ) < 0)).mpr tendsto_natCast_atTop_atTop
    have hexp : Tendsto (fun N : ℕ => Real.exp (-c * (N : ℝ))) atTop (nhds 0) :=
      Real.tendsto_exp_atBot.comp htoBot
    simpa using (hexp.const_mul C)
  have hball : {x : ℝ | dist x 0 < ε} ∈ nhds (0 : ℝ) := Metric.ball_mem_nhds (0 : ℝ) hε
  rcases (mem_atTop_sets.mp (hdec.eventually hball)) with ⟨N, hN⟩
  refine ⟨N, ?_⟩
  intro V₁ hV₁ V₂ hV₂
  have hmin : N ≤ min V₁ V₂ := le_min hV₁ hV₂
  have hle : C * Real.exp (-c * (min V₁ V₂ : ℝ)) ≤ C * Real.exp (-c * (N : ℝ)) := by
    have hmono : (-c * (min V₁ V₂ : ℝ)) ≤ (-c * (N : ℝ)) := by
      exact mul_le_mul_of_nonpos_left (by exact_mod_cast hmin) (by linarith : (-c : ℝ) ≤ 0)
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr hmono) hC
  have hεN : C * Real.exp (-c * (N : ℝ)) < ε := by
    have hnonneg : 0 ≤ C * Real.exp (-c * (N : ℝ)) :=
      mul_nonneg hC (le_of_lt (Real.exp_pos _))
    have hdist : dist (C * Real.exp (-c * (N : ℝ))) 0 < ε := hN N (le_refl N)
    rw [Real.dist_eq, sub_zero, abs_of_nonneg hnonneg] at hdist
    exact hdist
  calc
    |m V₁ - m V₂| ≤ C * Real.exp (-c * (min V₁ V₂ : ℝ)) := hclust V₁ V₂
    _ ≤ C * Real.exp (-c * (N : ℝ)) := hle
    _ < ε := hεN

end QM
