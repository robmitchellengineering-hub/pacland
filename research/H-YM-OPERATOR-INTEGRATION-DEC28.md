# H integration: recovered Yang–Mills operator machinery
Source pin: 094f28864a9fc8d893e47131fda89315a1f05c0b.
Read research/yang-mills/UNIFIED-RECONCILIATION-DEC28.md, return_gram_certificate.py, periodic_return_adapter.py at that pin before implementing.
Reuse exact rational PSD and finite return certification; do not duplicate.
## Integration contract
- Scalar discovery: h_circuits, h_constraint_compiler, h_discovery_pipeline (integration tests pending).
- Operator discovery: mixed returns R_n, Hankel matrices, support localizers, exact PSD.
- Keep stationary returns and periodic returns distinct; require explicit object identity, measure, normalization, clock, preparation, error bounds.
- Finite PSD success is not continuum coverage or universal H identification.
- PR812 pin 9b9fef14670f0a2c0b6e5dd4a9231d06901ad067: inspect proof_import, proof_graph, proof_evidence, proof_bridge, h_tools before new integration.
## Next executable test
Construct two positive diagonal contractions with identical first k moments on a chosen preparation but different support; use exact rational Vandermonde nullspace and positive weights. Verify that finite observations cannot exclude a hidden slow mode. Then add a distinguishing moment and certify the difference. Use recovered PSD implementation for Hankel/localizer tests. Test original scripts unchanged first.
## Status
Source inspection only. No Lean build, no execution of recovered scripts, no verified bridge. Comparison to main reports 40 commits and 19 added files; exact 32-commit subline not isolated.
