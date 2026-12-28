# H multidimensional research — round 1 (2026-12-28)

Research lane only; engineering session owns CLI/API/site and integration. Base 2796d3322a37fdfc8c4b54074852f705038d987c (PR 815). Reconciled PRs 804,805,807,810,813,814,815 and H-OPERATIONS. Reuse solve, choose, discover, network and circuits; do not duplicate. Existing transporter certificates must be checked before implementation.

## Exact free-lattice alignment
For integer n-by-n operator pairs A_i,B_i, stack K_i=A_i^T⊗I-I⊗B_i using column vectorization. If UKV=D is Smith form with unimodular U,V and rank r, last n²-r columns of V give a saturated Z-basis of ker K. Reshape to P_j. All integral intertwiners are P(t)=sum t_j P_j. Isomorphism iff det P(t)=±1 for some integer t. Rational nullspace with separately cleared denominators is not necessarily saturated. See https://docs.gap-system.org/doc/ref/chap25.html.

## Exact rank-one decision
If kernel rank is one with primitive generator P0, det(tP0)=t^n det(P0). For n>0 an integral isomorphism exists iff |det P0|=1; all transporters then ±P0. Rank zero implies none. This is a scoped elementary result, not a novelty claim.

## Regression controls (analytic, not executed)
A1=B1=diag(1,0), A2=B2=[[0,1],[1,0]]: first kernel rank 2 (diagonal), second rank 1 (scalar I); ±I.
A1=B1=diag(1,0), A2=[[0,1],[1,0]], B2=[[0,2],[1/2,0]] is NOT an integer fixture; instead use A2=[[0,1],[2,0]], B2=[[0,2],[1,0]]. Intertwiner diag(2t,t), determinant 2t²; rational equivalence but no integral equivalence. Mod 2 every reduction of an integral intertwiner singular. Individual A2 and B2 are integrally similar by swap, but no simultaneous integral alignment with A1.
For higher rank enumerate coefficient vectors modulo m within budget. If no determinant congruent to +1 or -1 mod m, certify obstruction. Passing finitely many moduli does not establish global existence. Bounded search failure is unknown.

## Probe selection
For candidate extra paired operator C,D restrict map P -> PC-DP to current kernel basis; rank is exact linear deficit reduction, not count of isomorphisms. If actual target operator is unknown, rank score depends on hypothetical outcomes; use candidate-conditioned or worst-case scoring. Preserve gauge equivalence and distinguish ±P only when a marking does so.

## Next
Audit existing integral transporter code and certificates; implement only missing general reusable primitives. Extend to presented torsion modules via relation-preserving maps and inverse modulo relations, not determinant alone. Extend to multiplication tensor by P μ_A=μ_B(P⊗P), nonlinear. Keep proof, independent checker and mutation controls separate. No new Lean verification or executed tests in this round. No universal H identification claimed.
