# External Lean integration — Mac handoff

## Objective
Use the locally available OpenAI Yang–Mills existence source as the first real external corpus for Sextant PR #812. Preserve its original toolchain. Do not port or replace proofs until the exact source and target theorem interfaces are reconciled.

## Local inventory
Locate the source using the Mac session's existing worktrees and project records. Record repository origin, commit, dirty status, lean-toolchain, lake-manifest.json, license, source paths and build commands. Do not silently substitute a different release. Keep local paths out of public artifacts if sensitive.

PACLAND references github.com/yang-mills-group/OpenAI-YM-20261028, Solution.lean / YangMills.jointExistence and Construction.lean / YangMills.constructed. These are leads, not independently replayed evidence. Reported Lean 4.32.0 must be checked against the actual local checkout.

## Replay
Use a separate clean checkout and isolated build environment; review external build scripts before execution. Build from source with the pinned dependencies. Export exact elaborated types, fully qualified names, transitive axiom closures and declaration dependency edges. Record actual logs and SHA-256 hashes. Do not promote metadata alone. Check for sorryAx and nonstandard axioms. Preserve raw exports and toolchain identity. A pretty-printed type hash is a version-bound fingerprint, not a cross-version equivalence proof.

## Reconciliation
Read current Tower Index, Proof Map, REVIEW-MAP and PR #811 before choosing a gap route. Include unmerged branches. For each of the five reported gap routes identify actual theorem type, assumptions, physical normalization, measure, transfer operator, volume and spacing sequence, and continuum observable. Match against the existence theorem's actual witnesses, not names or prose.

Required bridge obligations:
1. Same compact simple gauge group and Wilson action conventions.
2. Same interacting finite-volume measures or proved comparison.
3. Same scaling trajectory and selected continuum subsequence.
4. Uniform positive physical spectral bound on that trajectory.
5. Transfer of decay/spectral estimate to the reconstructed physical Hilbert space, including vacuum sector and nontriviality.
6. Exact final quantifiers and Wightman requirements.

Subsequential existence is sufficient if the gap estimate holds along the very same subsequence; do not impose uniqueness gratuitously. Scalar or heat-kernel certificates alone do not identify the interacting continuum theory.

## H experiment
Use existing h_tools solve/choose/compare only for explicitly encoded constraints and candidate discrimination. Record typed bridges and counterexamples. Do not interpret matching invariants as proof of equivalence. Start with one real theorem dependency subgraph, then one verified bridge. Compare against ordinary dependency search.

## Deliverables
- Source inventory and clean replay log.
- Exact theorem/dependency export and receipt records using proof_evidence.py.
- Cross-tower obligation matrix with source and target declarations, status and evidence.
- Minimal checked bridge or precise residual theorem.
- Updated proof map and PR, with tests and reproducible commands.

PR #812 currently contains metadata validation and storage only, not independent verification. Existing external scan now returns tier 3 candidates. Do not claim the full Clay result until the actual bridge and final theorem are established. Work on isolated branches; do not merge main without review.
