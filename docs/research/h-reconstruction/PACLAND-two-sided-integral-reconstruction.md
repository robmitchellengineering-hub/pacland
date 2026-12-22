# Coordination: two-sided integral reconstruction

Read alongside the original v52 handoff and operational reconstruction extension, particularly v52 §§58–59 and the other session's §23.10. Preserve existing ledgers. H remains OPEN.

## Existing results
The operational extension reports exact rational Hankel reconstruction in the rank-three norm-5 model. The cyclic lattice has index 32 (Smith factors 1,4,8); additional calibrated integral seeds reduce the index to 4 and then 1. This recovers the rotation lattice in the controlled model, not the quaternion order or universal object. At prime 5 only cleared operators are integral.

## New elementary reduction
Let V be a finite-dimensional rational vector space with reconstructed cleared operators B_i, integral seeds beta_j and integral observation functionals alpha_j. Assume the unknown full lattice L is stable under B_i, contains the seeds, and the functionals are integral on L. Define

- L_minus = sum over words w and seeds j of Z B_w beta_j.
- L_plus = {x in V : alpha_j B_w x belongs to Z for all j,w}.

Then L_minus is contained in L, which is contained in L_plus. Both bounds are stable under the operators. Full rational reachability and observability imply both bounds are full lattices: the lower bound contains a rational basis, and the upper bound is contained in the dual lattice of a rational basis of observation rows. Thus Q = L_plus/L_minus is finite. Candidate stable intermediate lattices correspond exactly to subgroups of Q invariant under the induced operators. If Q is trivial the lattice is uniquely determined. Otherwise primary decomposition localizes the ambiguity to primes dividing |Q|.

Compute the lower bound by HNF closure of the seed columns and the upper bound by dualizing the HNF closure of the observation rows under right multiplication. Under the stated assumptions these ascending chains terminate because they lie in full lattices. Smith normal form of the inclusion gives Q. Labelled local observations can constrain candidate subgroups; Smith factors or Bockstein dimensions alone need not distinguish embeddings.

## Next experiments
1. Compute L_plus in the rank-three norm-5 model using exact rational arithmetic and dual HNF.
2. Compute Q and its induced cleared-generator actions.
3. Enumerate invariant intermediate lattices and determine which labelled local observations distinguish them.
4. Seek a minimal separating family of calibrated observation channels.
5. Extend to signed four-dimensional quaternion algebra; recover and verify integral multiplication, unit, conjugation and norm. The adjoint representation loses central sign information and recovering a rotation lattice does not establish a quaternion order.
6. Record residual ambiguity and identify observations required to eliminate it. Keep expanding operations invariant under the residual ambiguity.

Status: elementary reduction derived, new observable-lattice experiment not executed, no Lean check or GitHub edits. Existing experiments are reported in the accompanying original documents. No universal object identification or physical comparison is claimed.