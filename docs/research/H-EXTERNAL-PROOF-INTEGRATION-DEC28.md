# H / Sextant external proof integration — 2026-12-28

Base: PR #810, 741e9c3b3626b81b4ca7432b82eadb09ad1b6907. Do not merge or modify other sessions' branches. This is a research integration ledger, not a claim of a new Lean theorem.

## Reuse first
Read docs/H-OPERATIONS.md and docs/research/H-RECONSTRUCTION-CURRENT-STATE.md. PRs #805–810 contain filtered transports, signs, seven-reading recovery and guarded reconstruction. Reuse h_tools.run("solve"/"choose"/"compare") where their input models apply. The archive is internally calibrated; universal H and independent observations remain open.

Existing external ingestion is demonstrated by tests/test_external_adapters.py and examples/external_lean/Geology.lean. The latter uses theorem names with statement True and is scanned, not compiled. A tier-1 registry property from that adapter must NOT be interpreted as proof verification. Audit the adapter before extending it; preserve compatibility while separating discovery from verified evidence.

## Source inventory
- https://github.com/prove2me/formalpedia : Apache-2.0 snapshot, 2026-11-27, Mathlib c5ea00351c28, Lean v4.30.0, 16240 theorems, 4721 definitions, 93172 edges. Pin exact commit before import.
- https://github.com/merely-true/merely-true : candidate source; unofficial build report https://huggingface.co/datasets/MoteMath/lean-builds-merely-true-merely-true pins f4ff319d4622f410e001ebab016c4e7d23f9cd97, Lean v4.29.0, 41 modules, 809 declarations audited. Rebuild source; do not execute cached binaries.
- https://github.com/facebookresearch/atlas-lean : gap-free variant and broader candidate corpus; distinguish these.
- https://github.com/google-deepmind/formal-papers : PaperLib megatheorems can be axiom-backed; track transitive dependencies explicitly.
- https://leanverified.com/ : external receipts; bind exact declaration, statement, commit and toolchain.
- https://leanprover-community.github.io/did_you_prove_it.html : verification baseline.
The user's name “Probably True” has not yet been resolved to a specific upstream project.

## Required record
Source URL, commit SHA, license, author attribution, Lean and Mathlib pins, module, fully qualified declaration, elaborated type, type hash, definition closure, dependency edges, axiom closure, build/replay evidence, statement-fidelity review and bridge status. Unknown fields stay unknown. Keep environments isolated; never treat a name match as a type equivalence.

## First experiment
Use Formalpedia dependency edges as a candidate graph, not proof of structural equivalence. Select group representation, kernel, quotient, character and finite-field declarations. Freeze a held-out set before extracting candidate relations. Build typed adapters to H's existing constraint/observation operations. Test on independent source data, not on the calibrated quaternion archive alone. For each proposed transport require a Lean theorem connecting the actual source and target definitions, and audit its axioms. Record failed transports and explicit counterexamples. Compare against a baseline using dependency search alone.

## Acceptance gates
1. Source inventory and license/pin checks.
2. Clean source build or independent replay and standard-axiom closure for named declarations.
3. Exact type/definition fidelity; a theorem of True cannot certify a substantive claim.
4. Proved bridge, with all hypotheses instantiated; no inference from shared invariant alone.
5. Held-out prediction with independent evidence and a replayable certificate.

Next implementation: inspect existing ingestion and registry schema, add a separate evidence record and fail-closed promotion gate, then import a small pinned corpus and run mutation tests (wrong statement, wrong commit, extra axiom, missing bridge). No Lean build, corpus import or independent H observation performed in this round.
