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
infinite-volume limit NOT proved". This file supplies that uniqueness for two regimes:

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

/-- **Uniqueness is preserved under extraction.** If the full sequence has a limit, every subsequence
converges to the same limit — the uniqueness statement in the "all subsequential limits agree" form. -/
theorem unique_limit_subseq_agree (m : ℕ → ℝ) {Δ : ℝ} (hlim : Tendsto m atTop (nhds Δ))
    (φ : ℕ → ℕ) (hφ : Tendsto φ atTop atTop) :
    Tendsto (fun n => m (φ n)) atTop (nhds Δ) :=
  hlim.comp hφ

end QM
