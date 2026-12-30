# H mathematical integration — actual cubic/normalizer bridge, 31 December 2026

User directive: mathematics should constrain mathematics, not operate as independent silos. Work against common marked objects and exact correspondences. This is actual H, not another synthetic experiment. Isolated branch research/h-math-integration-dec31, base 52394c84730907bf60f00ca3bd7e49ea7df6f85e (sample-normalizer research). Code: scripts/h-reconstruction/verify_cubic_normalizer_bridge_dec31.py @ 57cf4a71b0b0df4b31be24cb928c31f00e151618. No integration/deployment change.

## Newly established link

Let V=F2^35 in the stored marking, t in Λ³V* be the reduction of H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json, and S the 210-dimensional stored binary stabilizer in H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json. The integral cubic file lists three signed representatives per nonzero alternating triple; reconstruct its remaining permutations using alternation and verify every supplied sign. Nonzero binary support: 874 of 6545 coordinates.

1. Directly form the Lie action equations on t: for every triple i<j<k, t(X e_i,e_j,e_k)+t(e_i,X e_j,e_k)+t(e_i,e_j,X e_k)=0. Rank 1015 of 1225 variables. All 210 independent stored S basis matrices satisfy them. Thus S=LieStab(t) in these same coordinates, not an analogy.
2. Reverse reconstruction: let y range over every alternating trilinear form (6545 unknowns). Impose y(X e_i,e_j,e_k)+y(e_i,X e_j,e_k)+y(e_i,e_j,X e_k)=0 for every X∈S. Exact GF2 row elimination reaches rank 6544 after 197 sparse-first basis maps. The independently checked nonzero t is in the kernel for all S, so fixed space (Λ³V*)^S=F2 t exactly.
3. If P∈GL(V) normalizes S, for s∈S, s acting on P* t is the pullback of (P s P^-1) acting on t, hence zero. Therefore P* t lies in F2 t and is nonzero; F2 has only one nonzero scalar, so P* t=t. Conversely any P preserving t normalizes its derivative stabilizer S. Hence **N_GL(35,F2)(S)=Stab_GL(35,F2)(t)** exactly.

This proves that binary normalizer preservation and actual marked binary cubic preservation are equivalent here. It is not a general Lie stabilizer-to-tensor theorem: the invariant-line certificate is essential. It does not imply preservation of the integral cubic by arbitrary integral lifts.

## Actual consequence and checks

Existing source H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json and H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json certified 6144 involutory rank-35 normalizers in the recovered saturated integral-reduction families (2048 per adjacent generator), 16 quotient-compatible triples and 262144 coherent sections (not all GL35 candidates). The new theorem implies EVERY one of those sections preserves the actual cubic mod 2, without any new normalizer search or compatibility enumeration. A separate direct calculation tested all 2048+2048+2048 candidate matrices against the alternating form: all passed. The existing coherence count is inherited, not recomputed. The standalone replay defaults to theorem plus 16 deck positive controls, 3 coherent witness cube checks and 630 original S/Q checks; --direct also implements the full candidate test. Exact arithmetic Python -O exit0. Default rank/invariant computation 6.841 sec local fixture. No native Mac or Lean execution claimed.

Remaining: actual common integral coherent unimodular transporter preserving the integral cubic (and all stronger structures), not binary normalization or binary tensor preservation. Need use saturated 81-dimensional integral lattice, gluing, dyadic higher precision and actual odd-prime tensor controls jointly on same marked candidates. Odd-prime rank controls are not the independent conic observations; a map linking markings is required before they can constrain this object. Do not redo prior excluded prescribed quotient sections. A common integral coherent lift, not just reductions or a deck-only integral section, must be verified.

## Mathematical integration architecture (not a new disconnected API)

Existing H constraint compiler, global compatibility, reconstruction, spectral/moment/operator, prime, tensor and active-measurement machinery should operate on explicit marked objects with morphisms. A result becomes usable by a different mathematical sector through an exact map and a verified relation, not a shared name.

Use the following chain on each target:
- presentation → word laws, quotients/filtrations, actual marked generator maps;
- quotient/lattice → exact prime reductions and gluing, with reduction/lift obstruction;
- representation → spectral/word/commutator/cup/tensor invariants when paired by an explicit map;
- tensor invariant → stabilizer, normalizer, characteristic flags and precise allowed action;
- observation bank → joint kernel and target image, identify unresolved directions and minimal valid extra observations;
- transfer survivors back to original presentation/integral tensor, check all relators and commuting diagrams, then proof tower for theorem hypotheses only.

Constrain one original variable system through every verified observation, retaining shared variable identities and lift fibers; apply compatibility at intersections and across cycles. Never equate distinct shadows simply because orders/dimensions agree. No automatic equality between H∞, finite 1024 quotient, rank-35 lattice or prime-conic data; preserve provenance and domain. This example illustrates bidirectional information flow: integral cube defines S, S reconstructs cube, and all binary normalizer/coherence results now transfer back to the cube. Continue the same pattern rather than additional toy silos.
