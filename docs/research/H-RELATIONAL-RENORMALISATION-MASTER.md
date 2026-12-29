# H — Relational renormalisation and emergent geometry
Living master research document · 2026-12-29 · research/h-relational-geometry-dec29

## 0. Continuity protocol
This is the single entry point for the next sessions on this research direction. Append dated rounds with exact source paths, commit IDs, assumptions, results, falsifiers, and next action. Preserve negative results. Read this document, the two companion notes below, the latest H reconciliation and capability registry, and AGENTS.md before doing work. Check active branches before duplicating work. Keep separate branch/PR; no direct main edits. Do not promote numerical evidence or a reference to a Lean theorem. Update this ledger after every substantive round. The goal is operational H and predictive relational discovery, not theorem count or visual resemblance.

## 1. Origin and philosophy
Robert's motivating connection is the existing PACLAND MERA entanglement work: geometry can emerge from relationships. The proposed ingredients are the Poincaré disc, its three-dimensional hyperbolic extension, prime 2, prime 5, and joint observations at 17,19,23. Preserve each role until ablation establishes redundancy. The relation-first motive idea is that coherent relationships may reveal structure invisible in isolated observations. Compare object-first, law-first and relation-first hypotheses rather than assume a universal motive exists.
PACLAND's constraint-first principle is “relations never values”: ask for constraints, counts and deficits. Apply FORCED/FREE/IMPOSSIBLE only relative to explicit assumptions. The universal physical interpretation is a research programme, not established by the finite sector theorems alone.

## 2. Existing source of truth and reconciliation
- docs/TOE.md; docs/constraint-first-toe-status.md; docs/papers/paper4-constraint-first-unification.md (DOI 10.5281/zenodo.24030942); paper/mitchells-principle.tex; AGENTS.md.
- pacland-proof/PaclandProof/QM/{MERA,Hyperbolic,HyperbolicPlane,SternBrocot}.lean.
- docs/research/SEXTANT-H-COMPLEXITY-ARITHMETIC-COHOMOLOGY-HANDOFF.md on research/h-sextant-integration-dec28; H-CAPABILITY-REGISTRY.md; SEXTANT-CAPABILITY-DEPENDENCY-GRAPH.json; docs/research/prime-observations/README.md.
- Existing relation-first motive handoff section 13 (PACLAND-Motive-Rosetta-Skeleton-Key-Handoff, library versions); Yoneda, Tannaka, Gelfand, GNS, OS, categorical logic. Exact joint kernel is intersection of individual kernels. These reconstruction theorems have distinct hypotheses and equivalences.
- Companion notes H-RELATIONAL-GEOMETRY-DEC29.md (commit 10e624cc2fa3723aec70ab2031e544b4930794f6) and H-RELATIONAL-LITERATURE-DEC29.md (50f5a77c4b9d3e69e63cca9512d8101083d6a247). Read both in full; they retain details and references.
- H handoff reports 27 capabilities, including mixed words, constraint compiler, active measurement, tensor stabiliser, binary obstruction, tetrahedral incidence, cross-shadow alignment, integral reconstruction and prime observations. Universal level C remains open. Golden Gates are fixed checks, not discovery. No established VP≠VNP proof in repository per audit. Do not assume external release semantic claims.

## 3. Existing exact reusable mathematics
MERA.lean: srank_le_of_productSum, srank_maximally_entangled (rank D for diagonal state), bondConfigurations (D^m), logDepthForced (clog 2 N <= k under N <= 2^k), causalConeDoubles, ballVolumeExponential (2^(r+1)-1). These support capacity and scale bounds, not arbitrary-state entropy equality or unique optimal network geometry. meraDepth/meraEmergence give existence and lower bound, not sharp attainment as stated.
SternBrocot.lean actually uses Calkin–Wilf steps L(a,b)=(a,a+b), R(a,b)=(a+b,b), determinant one. rational_coprime, rational_injective, rational_existsUnique establish finite word bijection with positive reduced rationals. This does not identify the infinite tree boundary with a circle. Regular tree boundary is Cantor; H2 boundary is circle; no quasi-isometry onto H2. Parabolic powers R^n have word distance n but hyperbolic displacement O(log n), a concrete falsifier of the naive orbit map. Preserve valid finite proofs; audit geometry claims separately. Consider Farey tessellation with horizontal adjacency or relative/cusped geometry instead.
Hamilton B=(-1,-1)_Q ramified at 2 and infinity, split at odd primes. Hilbert reciprocity already in tower. SU2 maximal compact in SL2(C), H3=SL2(C)/SU2; compact action fixes a point, cannot distinguish a word already killed by SU2. H2 totally geodesic in H3. Any extra lift needs independent construction. Gaussian splitting: 5,17 split; 19,23 inert; 2 ramified. SL2(F5) abstract binary icosahedral; no canonical marked lift implied.
Odd-prime character design rows 5,17,19,23, columns 1,(-1/p),(2/p),product: [1,1,-1,-1];[1,1,1,1];[1,-1,-1,1];[1,-1,1,-1]. M^T M=4I; saturated design only, test held-out primes. Prime 5 observation differs from norm-5 gate (bad reduction at 5). Prime 2 residue tree differs from division quaternion local building.

## 4. Benchmark and research deficit
17/19/23 shell squared norm 29716: 240 true triples T, 672 pairwise join J, 432 false. Auxiliary projective mod2 direction leaves 120; mod5 leaves zero on this shell. (3,5) tags pass 16/18 windows; unresolved (29,31,37) 96 false, (67,71,73) 48 false. Tags are supplied from lifts, not discovered from unlabelled pair tables. T and J have identical pair projections: universal recovery from pair tables alone is impossible without additional model assumptions or observations. Existing shape tags and tetrahedral rank formula already done; reuse. Track false positives AND false negatives, candidate count, residual kernel rank, information loss and held-out performance.

## 5. External literature to import
Full links in companion literature note. Priority:
1. Heydeman–Marcolli–Saberi–Stoica, Tensor networks, p-adic fields, and algebraic curves, arXiv:1605.07639. Bruhat–Tits trees, boundary P1(Qp), scale, arithmetic holography.
2. Marcolli, Holographic codes on Bruhat–Tits buildings and Drinfeld symmetric spaces (2020). Higher rank, arithmetic physics.
3. Czech et al., Integral geometry and holography; Tensor networks from kinematic space. Conditional mutual information, geodesic space, MERA.
4. Abramsky–Brandenburger, arXiv:1102.0264; Abramsky–Mansfield–Barbosa, arXiv:1111.3620. Local-global sections and cohomological obstructions (not complete in general).
5. p-adic CFT tensor networks and Wilson line networks (DOIs in companion note). Model-specific correlation reconstruction; not a YM proof.
Literature triage only; read theorem statements and hypotheses before implementation.

## 6. Research sequence (ordered)
A. Reconcile current branch and existing implementations; locate all geometry, number geometry, reciprocity, cohomology and MERA claims in tower; audit theorem types and exact assumptions.
B. Reproduce existing prime shell benchmark with h_primes; define relational hypergraph and presheaf of admissible lifts; separate supplied tags, pair-only features, explicit shell constraints and independent measurements.
C. Exact relation tensor T(x,y,z) and flattenings; compare T and J ranks, support, conditional mutual information under explicit uniform distributions; derive cut capacity via existing rank lemmas. Classical entropy is not quantum entanglement. Include XOR/parity negative control and matched random controls.
D. Use Calkin–Wilf L/R words as a common marked arithmetic probe; reduce modulo 2^k and odd primes, compare mixed words, kernels and transport. Do not identify with existing H generators without proof. Investigate Farey graph/tessellation and arithmetic buildings. Distinguish rooted p-ary residue tree from (p+1)-regular Bruhat–Tits tree.
E. Construct relational metric from justified data; test four-point hyperbolicity, growth, boundary topology, distortion, dimension 2 vs 3, and matched null models. Do not assume hyperbolicity. Use geometry as a predictive feature only with held-out data and no hidden lift leakage.
F. Investigate prime2 Bockstein/filtration and higher 2-adic lifts, prime5 independent roles, 17/19/23 joint constraints. Ablate each channel; evaluate two unresolved windows and held-out windows. Use h_constraint_compiler, h_observe, h_active_measurement, h_word_reconstruction and existing tensor/cohomology machinery.
G. Derive a structure-preserving cross-realisation correspondence if evidence supports it; test existing joint-kernel witnesses. A lift factoring through existing SU2 cannot improve faithfulness. Record deficit or impossibility if no separation.
H. Integrate only replayed results into Sextant registry with exact evidence, independent failure-mode checks and Lean where applicable.

## 7. Session ledger
2026-12-29 round 1: reconciled current H handoff, derived four-character design and pair-projection non-identifiability argument, committed companion geometry note.
Round 2: external literature triage, committed companion literature note.
Round 3: read TOE.md, paper4 and actual MERA/SternBrocot source; identified exact reusable theorems and scoped geometry/entropy overclaims. Consolidated here.
Current status: research direction and elementary arguments recorded; no new numerical replay or Lean build in these rounds. No universal H identification. No registry changes.
NEXT ACTION: A/B reconciliation and reproduce benchmark, then C exact relation tensor comparison. Record actual code paths, outputs, and commits here before moving to D. Keep this file current across sessions.
