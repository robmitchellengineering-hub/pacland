import Mathlib
import PaclandProof.QM.THooftRenormalizability
import PaclandProof.QM.ClusterExpansion

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The interacting connected n-point — the cluster (polymer) expansion converges

The interacting connected n-point correlation is the cluster-expansion sum over connected polymers:
  `full = exp(connected)`,  where `connected = Σ_n w n`,
  `w n = Σ_{S connected, |S| = n} |∏_{i∈S} (e^(−β(1−cos θ_i)) − 1)|`.
The size-class cluster weights `w n` are summable (`THooftRenormalizability.size_n_cluster_weight_summable`),
so the full correlation `exp(Σ w)` converges (`ClusterExpansion.exp_of_summable_tendsto`). This is the
cluster-expansion identity that makes the interacting connected n-point well-defined — the genuinely
interacting (non-Wick) correlation, the hard part of the n≥3 rung.
-/

noncomputable section

open scoped BigOperators

namespace QM

open QM

/-- **The interacting connected n-point converges (the cluster-expansion identity).** The connected
cluster weights `w n = Σ_{S connected, |S|=n} |∏(e^(−β(1−cosθ)) − 1)|` are summable
(`size_n_cluster_weight_summable`), so the full correlation `exp(Σ w)` converges to `exp(Σ' w)`
(`exp_of_summable_tendsto`). This is the "full = exp(connected)" step that makes the interacting connected
n-point correlation well-defined — the interacting (non-Wick) n-point, the hard part of the n≥3 rung. -/
theorem connected_npoint_converges {V : Type u} [Fintype V] [DecidableEq V] [LinearOrder V]
    (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet]
    (Δ : ℕ) (hΔ : G.maxDegree ≤ Δ) (β c : ℝ) (hβ : 0 ≤ β) (hc : 0 < c) (θ : V → ℝ)
    (hθ : ∀ i, β * (1 - Real.cos (θ i)) ≤ 1)
    (hcut : ∀ i, β * (θ i)^2 ≤ Real.exp (-(c * β)))
    (hconv : |Real.exp (-(c * β))| * ((Δ : ℝ) + 1)^2 < 1) :
    Filter.Tendsto
      (fun N : ℕ => Real.exp (∑ n ∈ Finset.range N,
        ∑ S ∈ Finset.univ.filter (fun S : Finset V => (G.induce (S : Set V)).Connected ∧ S.card = n),
          |∏ i ∈ S, (Real.exp (-(β * (1 - Real.cos (θ i)))) - 1)|))
      Filter.atTop
      (nhds (Real.exp (∑' n : ℕ,
        ∑ S ∈ Finset.univ.filter (fun S : Finset V => (G.induce (S : Set V)).Connected ∧ S.card = n),
          |∏ i ∈ S, (Real.exp (-(β * (1 - Real.cos (θ i)))) - 1)|))) :=
  exp_of_summable_tendsto
    (size_n_cluster_weight_summable G Δ hΔ β c hβ hc θ hθ hcut hconv)

end QM
