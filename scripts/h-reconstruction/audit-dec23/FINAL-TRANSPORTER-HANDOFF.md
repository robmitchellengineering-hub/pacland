# Final arithmetic transporter execution handoff

Status: H OPEN. Reported rational convergence, diagonal certification and quaternionic bridge require checking their actual certificates. The remaining simultaneous integral transporter problem must retain the full group, not a restricted block ansatz.

## Recover inputs
For each index -1,0,2,8,10 recover exact 35x35 lattice basis B_i in the same character coordinates as the cup tensors, full cup kernel K_i (595x560 or sector blocks), marked action matrices, and explicit rational intertwiner R_i from reference -1. Locate lift_gluing.py and its full outputs in the active build session. They were not found at scripts/h-reconstruction/lift_gluing.py on the inspected refs. Commit these inputs with provenance before running. Check rank, basis conventions, inverse and wedge signs. Separate independent lattice and rational equivalences from joint equivalence.

## Reproduce
Run corrected_stabilizer.py, lie_audit.py, representation_audit.py, tensor_audit.py and arrangement audits. Verify raw Fox data, 12-dimensional Lie algebra, derived dimension 6, center dimension 5, all derived matrix products zero. Do not use superseded nullities 22/25. Inspect generated results against actual output, not stored claims.

## Full group
Compute algebraic stabilizer of K with marked action conditions; derive connected group and components. Lie solvability alone does not prove the full group solvable or split. For derived basis N_j verify all products zero and verify I+sum u_j N_j preserves K symbolically (including quadratic wedge terms). Determine complementary group parameters and any finite components; prove coverage of parameterization or state its limits.

## Fixed-complement solver
For each complementary T and rational intertwiner R, set C0=B_i^-1 R T B_ref and Cj=B_i^-1 R T N_j B_ref. Use unipotent_transporter.py to solve C0+sum u_j Cj integral with determinant ±1. This is an exact affine rational subspace/integer lattice intersection problem. The current script is UNTESTED. Test installed SymPy smith_normal_decomp API, full/zero rank cases, rectangular matrices, rational denominators, positive/negative examples. The dense 1225-dimensional Smith transform may be expensive: alternatively choose six independent rows of A, parameterize their integer entries, and reduce remaining rows to modular linear constraints in at most six integer variables. Validate final matrices independently. Failure for fixed T is not global obstruction.

## Efficient six-variable congruence route
Flatten C0=b and Cj columns A. Choose independent columns of A and pivot rows I with invertible square A_I. Set t=z_I integer, u=A_I^-1(t-b_I). Then z=b-A A_I^-1 b_I+A A_I^-1 t. Clear each row denominator d_k; solve integer congruences m_k t = -c_k mod d_k using incremental lattice coset intersection or Hermite/Smith normal form. Keep coset representative and basis. This avoids constructing a 1225x1225 unimodular transform. Verify witness against original matrices. Handle rank zero separately.

## Complementary arithmetic
Derive determinant constraints, torus character valuations and local congruences from actual group equations. Prove finite bounds or use complete arithmetic algorithm; dimension 12 is not a finite search bound. Include disconnected components. Record unresolved equations if incomplete. Never infer global obstruction from timeout or modular success.

## Acceptance
For each i verify exact P_i and inverse, B_i^-1 P_i B_ref integral determinant ±1, full wedge kernel equality, marked actions, and quaternionic bridge compatibility where required. Store complete matrices, input hashes, solver version, independent verifier output. Four witnesses certify equivalence within the five candidates. Global uniqueness needs exhaustiveness. If obstruction, certify across all complementary elements/components.

## Integration
Extend existing operational_reconstruction.py capabilities, avoid hardcoded results, add generic affine-lattice solver and solvable-group transporter interface. Unit tests, replayable inputs, checkpoint/resume. Update authoritative Proof Map and registry only with verified claims. Isolated branch, PR review, no main overwrite.
