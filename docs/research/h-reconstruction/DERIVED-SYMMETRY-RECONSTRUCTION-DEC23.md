# Derived symmetry reconstruction — 2026-12-23

Base 610e8ccd3156137a60f7b1a5e6ef8fe5d9114be4 (feat/joint-reconstruction). Source scripts/h-reconstruction/group-extract.json and stabilizer-result-v2.json. Original matrices preserved in branch. Replay: python scripts/h-reconstruction/verify_derived_reconstruction.py (SymPy). New replay script not executed in Python here; equivalent exact rank and product computations executed in session.

## Results
Corrected stabilizer rank 69, nullity 12 for all -1,0,2,8,10; old rank 59/56 results superseded. Stored reference Lie algebra centre dimension 5, derived dimension 6 (reported, not independently recomputed). Six 35x35 derived matrices N_j independent (exact rank 6). All 36 ordered products N_j N_k vanish (computed, entries dyadic). U(t)=I+sum t_j N_j satisfies U(s)U(t)=U(s+t), inverse U(-t), determinant 1. If generators are verified derivations of cup kernel, these are tensor automorphisms. No assertion of full group coverage.

I=sum im N_j has dimension 9; F=intersection ker N_j has dimension 28. I subset F subset V (35), successive dimensions 9,19,7. Active sectors 0,3,5,6,9,10,12; image ranks 3,1,1,1,1,1,1; common kernel codim 1 in each. All other sectors fixed. Observation ranks same as image ranks in this instance. All 127 nonempty active subsets checked. Minimum four sectors, exactly eight sets: [0,3,5,6], [0,3,5,9], [0,3,6,10], [0,3,9,10], [0,5,6,12], [0,5,9,12], [0,6,10,12], [0,9,10,12].

## Explicit decoder
Nontrivial sectors 3,5,6,9,10,12 expose t1,...,t6 respectively as upper-right entries of U-I. Trivial block A=(U-I)_0 (zero-based indices): a=-(A00+A10)=t1+t2+t5+t6; b=A00-A10=t3+t4; c=A30=t2+t5. Thus paired sums t1+t6=a-c, t2+t5=c, t3+t4=b. Observe sector 0 plus one from each pair (3,12),(5,10),(6,9) to recover all six parameters. These are character observations within one reference, not four independent presentations or proof of universal H.

## Transporter implications
For fixed rational intertwiner R and compatible lattice bases B_i, P(t)=B_i^-1 R U(t) B_ref is affine and det P(t)=det P(0). Check determinant once per fixed complement; solve integrality over the correct rational parameter domain. Integer-only search requires a justified parameter lattice. Existing transporter.py conflates Smith computation exceptions with infeasibility and bounded determinant search cannot certify global obstruction. Distinguish witness, certified obstruction, search exhausted, computation failed. Do not overwrite concurrent code.

## Next execution
Extract target generators, compare intrinsic filtrations and coupling maps after character alignment; verify full cup kernel and marked deck action for explicit rational R_i; reconcile edge/HNF lattice bases into character coordinates modulo coboundaries; solve arithmetic transporter including torus and disconnected components. Export all four R_i and P_i and exact logs. Follow research/h-reconstruction-audit-dec23 execution handoff. H remains OPEN. No Lean build or target equivalence claimed. Update existing registry after verification; no competing proof ledger.
