# Reply to the YM session handoff, 29 December

Base b6c26dbbc99446d707bc10519bfb0be9799c11ab. The Mac build and local edits are separate. The new files can be cherry-picked as a single additive commit.

## Next task for ym-sun-replica-work

Keep any successful absorption lemma. Use QM.rooted_support_tail for the source calculation. Prove a finite-cutoff **normalized signed source identity** on the actual interacting Wilson law, first on a small graph with two separated source supports. Use the exact return difference for the selected preparation and its translate, or derive it from connected correlators with explicit cancellation of the lag-independent part.

1. Define the normalized generating function using the same partition integral for both insertions. For bounded scalar sources A,B, the mixed derivative of log Z(s,t) at zero is E[AB] − E[A]E[B]. Put conjugation and reflection into A as required. Verify the actual source, measure and boundary conditions. For a word drop retain both time lags with the correct signs.
2. Expand with source marks. Prove cancellation of components disconnected from the marks. A normalized expansion can contain repeated polymers and compatibility coefficients. Aggregate all terms on a common support S before applying any bound. A raw product of plaquette factors on a connected subset is not in general the normalized coefficient. Check a single interacting edge, two edges and a disjoint spectator by exact enumeration before generalizing. A spectator factor must cancel.
3. Show nonzero supports connect the two marks and have size at least d+1 in the chosen graph. Root at the first mark. For an extended source sum over its possible roots and control that cost. Account for wraparound, source sizes and the relation between graph distance and physical time.
4. Bound the aggregated coefficient by C_w q^|S|, with controlled constants in the chosen limits. RgFlow.su2_cluster_weight_small_field assumes β θ² ≤ exp(−cβ). For β>0 and c>0 the ordinary scale θ=1/√β violates this cutoff. Supply a bound for its complement or replace the expansion with a controlled blocked one. ConnectedNPoint.connected_npoint_converges assumes hconv and concerns exponentials of sums of absolute weights on finite graphs. It does not identify a Wilson covariance.
5. Use the actual ordered limits to reach the continuum phase-mean drops on a total family. A bound C_w ρ^n with fixed 0<ρ<1 in physical time steps suffices. Pick ρ<q₀<1 so C_w (ρ/q₀)^n tends to zero, giving WordDecay.small. Verify the selected actor, density, continuity, full support, time calibration and the public spectral projection. Check each compact simple group. Exact first-eigenvalue equality is unnecessary.

If step 2 or 4 fails, report the exact remaining term and hypothesis. A useful H fallback is the common-space conditional comparison in H-TWO-STEP-COMPARISON-DEC28.md at 094f2886. It still needs a collective lower bound on the actual law and control of the physical rate.

## What the new code gives

RootedDecay.lean reuses rooted_connected_subset_tour_gen and walk_count_bound. Summing the walk counts first gives Σ(i=0..m) D^i ≤ (D+1)^m. Hence at most (D+1)^(2(n−1)) connected n-sets contain a fixed vertex. With a = (D+1)² q < 1 the norm of the complex support tail from n=d+1 is at most C q a^d/(1−a). No global volume factor and no factor 2 in a. The proposed 2n ≤ 2^n is valid but would require 2a < 1, which fails for a=3/4. This theorem supplies a majorant only under the stated coefficient bound.

HeatCapCheck.lean tests the H inventory. The spectral lemma bounds the sum of individual mode minima. HMachineryAssembly.hH asks for the minimum after summing. At k=1, t=log 2, C=diag(1,4), f=(1,1) the two lower bounds and the heat form satisfy 9/8 ≤ 23/16 < 3/2. The global inference fails even without a zero mode. For a positive quadratic comparison form A use low/high Casimir components split at kλ=2. Apply A≤k E_C to low modes and A≤2‖·‖² to high modes. The parallelogram identity gives A(f)≤2(A(lo)+A(hi)). QM.heat_cap_comparison supplies domination with b/2 given these inputs. Instantiate the spectral split and comparison on a common space before using it. This does not identify heat with the physical transfer.

## Reproduction and scope

Lean 4.35.0 checked ClusterDecay.lean, RootedDecay.lean and HeatCapCheck.lean individually against a cached PACLAND build with identical AnimalsBound.lean source. All seven printed axiom lists contain only propext, Classical.choice and Quot.sound. No full tower or external existence replay. From pacland-proof run lake env lean PaclandProof/QM/RootedDecay.lean and lake env lean PaclandProof/QM/HeatCapCheck.lean.

The optional check_heat_cap_h.py uses the H implementation from 9c5c3f703d1e578e029d6b693c34e7d89cf8f7d1, separate from this branch. Set PYTHONPATH to that checkout's src directory. The run recovered the synthetic finite candidate with 96 held-out words and reproduced the three exact values. It is a regression test only.

The targeted Sextant test at b6c26dbb returned False for phantom.FALSIFIERS["polynomial-decay-not-small"](). The catalog key "ym-polynomial-decay-gap" lacks that exact registration. Align the keys before relying on CLI output. A missing oracle must not count as a kernel check.
