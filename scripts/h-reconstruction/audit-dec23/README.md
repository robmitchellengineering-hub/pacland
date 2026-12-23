# H reconstruction audit — 2026-12-23

Preserved full inputs, scripts and exact rational output from the research session. Candidate indices -1,0,2,8,10. The prior stabilizer nullities 22,22,22,25,22 are superseded: the corrected full target-character kernel and fixed constraint coordinates give rank 69 and nullity 12 for all five. H remains OPEN.

Reported exact results: H1=35, exterior square=595, cup image=35, kernel=560, commutant=81. Common Lie algebra Q^5 direct sum (Q acting by scalar on Q^6); derived dimension 6, centre 5. Derived action square-zero; joint image 9, fixed space 28. Reduced tensor N6 x (V/F)7 -> U9; active characters 3,5,6,9,10,12, paired by XOR 15. Full rational multiplication equivalence and integral gluing equivalence remain open. These are Python rational computations, not Lean proofs. Review and rerun before promoting claims.

Files: corrected_stabilizer.py, five stabilizer-*.json certificates, lie_audit.py/json, representation_audit.py/json, tensor_audit.py/json, PACLAND-recovered-presentations.json, PACLAND-group-ring-filter.json. Preserve original scripts and outputs; adjust input/output paths for checkout as needed. Next: construct full intertwiners, verify multiplication and integral gluing simultaneously, update Sextant capability results and authoritative proof map through reviewed PR. Do not use index 8 as a discriminator based on the superseded solver.

## Reproduction
From this directory, create `files/` and copy the two PACLAND input JSON files into it (the original solver expects that subdirectory). Run `python corrected_stabilizer.py`, `python lie_audit.py`, `python representation_audit.py`, `python tensor_audit.py` with SymPy installed. Preserve the committed output for comparison. No fresh checkout rerun or Lean build was performed during upload.

## Multiplication arrangement checkpoint
Full arrangement audit script and JSON are preserved. The output contains 338 subset ranks per candidate (1690 total). Reported matching rank profiles are necessary, not sufficient, for full multiplication equivalence. Next: explicit compatible intertwiners and integral gluing. Rerun on checkout before promotion.
