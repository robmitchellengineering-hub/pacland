# START HERE — external Lean / H / Yang–Mills integration

Branch research/h-external-proof-integration-dec28, draft PR #812, implementation head 1871ce39d0f1585865709ae2cd8cee15989188e6 before this handoff. Read AGENTS.md and current tower ledgers. Do not redo completed H reconstruction or assume old gap summaries are authoritative.

## Read in order
1. docs/research/H-EXTERNAL-PROOF-INTEGRATION-DEC28.md
2. docs/research/EXTERNAL-LEAN-MAC-HANDOFF.md
3. docs/research/LEAN-EXPORT-CONTRACT.md
4. docs/H-OPERATIONS.md
5. PR #811 and latest Tower Index, Proof Map, REVIEW-MAP, including unmerged work.

## Implemented interfaces
- ingest.ingest_lean_repo: source scan only, tier 3.
- proof_evidence.assess_receipt / record_receipt: metadata validation and persistent evidence, never proof promotion.
- proof_import.import_manifest: environment-qualified declaration graph.
- proof_graph.dependency_closure: missing nodes and reported axioms.
- proof_bridge.compare_towers: ten YM correspondence obligations.
- proof_bridge.discriminate_bridges / solve_bridge_constraints: existing H choose/solve operations on explicit finite/rational models.

## Execute first
From repo root:
```sh
PYTHONPATH=src python3 -m unittest discover -s tests -p 'test_proof*.py'
PYTHONPATH=src python3 -m unittest discover -s tests -p 'test_external_adapters.py'
PYTHONPATH=src python3 -m unittest discover -s tests -p 'test_h_tools.py'
```
Check existing CI and fix failures before claiming completion. Earlier Lean run 52194082507 passed at 2f340bad; latest implementation runs 52194870096 and 52194870125 were in progress at handoff. These are PACLAND workflows, not external source replay.

## Local source is the priority
Locate the actual OpenAI existence checkout on Mac. Record pins and replay independently in isolated environment. Implement a version-specific Lean exporter using environment APIs, including constants in types and values and transitive axiom reports. Export actual roots and dependencies from both towers. No regex proof extraction or fabricated pins. Store raw artifacts with checksums and license attribution.

## First integration execution
Load two manifests using proof_import.import_manifest. Populate proof_bridge.compare_towers with actual qualified source/target IDs. A proposed bridge name alone is not proof. Use H choose only for independently specified candidate predictions and H solve only for justified rational linear constraints. Record exact assumptions and counterexamples. Compare against ordinary dependency search. Add a real end-to-end fixture and independent replay acceptance test.

## Completion gates
A. Local sources found and independently replayed.
B. Exact declaration exports and closure audited.
C. Five reported gap routes reconciled against actual existence witnesses.
D. Same interacting continuum theory identified by proved correspondence, including physical normalization and subsequence.
E. Final unconditional theorem type checked against Clay requirements.
F. Proof map, raw certificates, paper and registry agree.

Do not claim gates A–F are closed by this PR. Current code is candidate infrastructure only; no actual external Lean exporter, replay worker, verified promotion or corpus-based H experiment has been completed. Existing internal scans and generic contribution tier claims are separate legacy trust paths, not fixed by this PR. Existing stale external tier-1 records require explicit migration/re-ingestion. Keep branch isolated and update this ledger with evidence as work proceeds.
