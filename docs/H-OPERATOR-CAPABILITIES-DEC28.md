# Operational H: operator discovery integration

Branch: research/h-interval-validation-dec28. Integration pin: 5983050d71e8bfc9554af734c99ccdbe7281e7a6.

## Capability inventory
- h_constraint_compiler, h_discovery_pipeline: bounded transform library, empirical candidates, exact symbolic solving under supplied relations.
- h_spectral_reconstruction: exact finite atomic moments under supplied rank; not arbitrary spectral measure.
- h_spectral_ambiguity: finite moment nonuniqueness witnesses.
- h_word_reconstruction, h_operator_pipeline: real rational self-adjoint cyclic finite model; independent word validation.
- h_algebra_relations, h_algebra_closure: identities and multiplication within supplied finite representation.
- h_marked_transport: rational simultaneous similarity, not integral transport.
- h_cyclic_transport: marked preparation and metric preserving cyclic transport.
- h_distinguishing_word: shortest separating word for finite exact linear models.
- h_active_measurement: ranking over generated pairwise witnesses, not global experiment optimum.
- h_uncertain_measurement: interval separation per cost.
- h_tools: operator, spectral, measurement JSON operations.

## Replay
Run python -m pacland.sextant h demo operator, spectral, measurement separately. Run each module's controls and scripts/verify_h_word_reconstruction.py. Record actual stdout, exit status, environment and commit. Do not treat presence of a test as evidence of execution. CLI integration has not been executed in this round.

## Integration gates
1. Reconcile latest research/h-nonlinear-spectra-dec28 and PR812 before merging.
2. Run positive, negative and malformed-input controls; validate exact input contracts.
3. Use actual arithmetic action matrices and Yang-Mills mixed-return data with source pins and independent holdouts. Do not conflate periodic and stationary returns.
4. Preserve object identity, marking, metric, state and normalization. No finite observation alone certifies universal H or continuum gap.
5. Expose verified operations in Sextant UI only after replay. No new FORCED or Lean claims until supported.

See research/H-YM-OPERATOR-INTEGRATION-DEC28.md for physical comparison boundaries.
