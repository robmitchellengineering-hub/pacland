# H shared reconciliation ledger — Dec 28
Read before new work. Supersedes round 4 as a development proposal; preserve earlier notes as research history, not independent implementations.

## Branches
Common base 2796d3322a37fdfc8c4b54074852f705038d987c (PR815). At reconciliation independent research/h-interval-validation-dec28 was 70 commits ahead of common base; research/h-multidimensional-dec28 four. Also compared research/h-nonlinear-spectra-dec28: overlapping curve/circuits experiments plus multi-prime gates, RH-status and Alpoge ledger. Do not overwrite either branch or merge main directly. Engineering session should reconcile overlapping files by PR.

## Reuse first
Independent branch docs/H-OPERATOR-CAPABILITIES-DEC28.md is existing inventory. Modules: h_spectral_reconstruction (finite atomic moments), h_spectral_ambiguity, h_word_reconstruction (rational self-adjoint cyclic), h_operator_pipeline, h_algebra_closure (rational matrix span), h_algebra_relations, h_marked_transport (rational similarity, exact determinant polynomial), h_cyclic_transport (metric/preparation), h_distinguishing_word, h_active_measurement, h_uncertain_measurement, h_constraint_compiler, h_discovery_pipeline, h_joint_coordinates (calibrated CRT), h_cyclic_active/alignment/coordinates/symbolic, h_erh_cyclic/miller/miller_reconstruct/miller_subgroup, h_cm_active_constraints/joint_certificate. h_tools integrates operator/spectral/measurement. Read source and tests before extension.
PR804-815 supply specialist integral gluing, filtered group, deck, signs, gate, seven-reading, discover, network, circuits and physical data validation. No duplicate implementation.
Nonlinear branch owns curve experiments and multi-prime gates; independent branch also contains curve work, so compare before integration. External theorem assumptions must remain scoped to verified statements; do not infer RH or universal H.

## Our lane
Round 1-2: general saturated integral intertwiner and modular obstruction, potential extension to existing rational transport; audit older specialist integral transporter first. Round 3: integral algebra closure and marked generator/unit criterion; rational closure already exists. Round 4: Hankel realization overlaps word reconstruction and distinguishing-word machinery; archive, do not implement another engine. General non-self-adjoint/multi-channel coverage remains to be audited against earlier branches, not presumed missing.
Only next candidate task: verify existing integral code and add missing generic lattice certification if absent. No duplicate CLI or API. Mixed torsion and unmarked equivalence are candidate gaps, not verified absences.

## Evidence
Read actual h_marked_transport, h_algebra_closure, h_joint_coordinates, h_constraint_compiler, h_word_reconstruction, h_spectral_reconstruction and existing inventory. Independent research/H-LOCAL-REPLAY-DEC28.md reports local prototype tests, not clean checkout; integrated CLI replay outstanding in that report. Our prototype not executed. No new Lean claim. File-list comparison is not full source audit. No merge performed.
## Mandatory preflight each round
Refresh branch comparisons, inventory and latest PRs; search exact feature and synonyms across relevant branch files; record existing source/test/certificate paths and pin; extend only demonstrated deficit. Record executed versus proposed tests, assumptions and limitations. If overlap, stop and reconcile. Engineering owns integration, research owns genuinely missing mathematics. Share this ledger with both sessions.