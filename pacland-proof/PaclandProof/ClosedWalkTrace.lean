import Mathlib.Combinatorics.SimpleGraph.AdjMatrix

/-!
# The closed-walk theorem — `tr(Aⁿ)` counts the closed walks of length `n`

This is the trace form of mathlib's `SimpleGraph.adjMatrix_pow_apply_eq_card_walk`: each entry of the
`n`-th power of the adjacency matrix is the number of walks of length `n`, so the **trace** is the
number of **closed** walks of length `n`. This is the Lefschetz fixed-point theorem for the shift (the
finite-subshift avatar of Nikolaev's `|V(F₁)| = Σ (−1)ⁱ tr(Aᵢʳ)`) — and it is the "differentiate, not
integrate" route: the closed-walk count is read off the transfer matrix's trace, not summed over paths.
-/

namespace PaclandProof

/-- **The closed-walk theorem: `tr(Aⁿ)` = the number of closed walks of length `n`.** For a finite
simple graph `G`, the trace of the `n`-th power of the adjacency matrix is the total number of closed
walks `u → … → u` of length `n` (over all vertices `u`). One-line corollary of
`SimpleGraph.adjMatrix_pow_apply_eq_card_walk` (each entry = the walk count), summed over the diagonal. -/
theorem adjMatrix_pow_trace_eq_card_closed_walk {V : Type*} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (n : ℕ) :
    (G.adjMatrix ℕ ^ n).trace = ∑ u : V, Fintype.card { p : G.Walk u u | p.length = n } := by
  simp [Matrix.trace, Matrix.diag, SimpleGraph.adjMatrix_pow_apply_eq_card_walk]

end PaclandProof
