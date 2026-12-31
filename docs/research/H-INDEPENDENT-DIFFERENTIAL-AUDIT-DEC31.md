# Independent Instant differential audit — 31 December 2026

Scope: actual marked rank-35 H; no deployment or integral lift claim. Read H-MATHEMATICAL-INTEGRATION-DEC31.md and H-EXACT-DECK-DYADIC-JUMPS-DEC31.md first.

## Executed independent check
Fetched H-INFINITY-DECK-INTEGRAL-ACTIONS.json, H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json and H-JOINT-EXACT-DECK-MOD65536-DEC31.json from this branch. Independent JavaScript modular elimination over F101: construct deck character projectors by signed sum of the 16 deck matrices; select pivot columns; transform the alternating cubic into the character basis; form derivative rows for triples with character XOR 15 and columns for matrix units between equal characters. Observed character basis rank 35, centralizer dimension 81, 397 derivative rows, derivative rank 70, kernel dimension 11. Matches existing symmetry verifier. This is an independent finite-field check, not a new rational rank proof or a dyadic calculation. No native replay.

## Conditional mathematical reductions
For integral polynomial joint equations F, Taylor remainder at correction h is divisible by 2^(2v2(h)). If the exact differential has nonzero Smith valuations at most 2 and the residual belongs to its image, a residual of valuation n admits a correction of valuation at least n-2, giving next residual valuation at least 2n-4. Image membership and stable pivot bounds must be proved, not inferred from six finite jumps.

At an exact coherent S4 section, simultaneous conjugation by the deck-centralizing cubic Lie algebra gives infinitesimal deformations. Over Q2, H^1(S4,M)=0 by finite-group averaging; for a Z2 module positive-degree cohomology is annihilated by 8 (24 has valuation 3). These statements concern genuine module actions and do not prove correction of an approximate representation. The cubic and deck constraints must be incorporated into the deformation complex.

## Next executable obligation
Construct a 2-saturated integral basis of the 11-dimensional strict cubic Lie kernel using the existing symmetry verifier's rational kernel. Compute the simultaneous commutator map A -> ([A,P1],[A,P2],[A,P3]) on the stored exact deck representatives at modulus 65536. Report truncated Smith valuations and verify tangent membership at the witness precision. Do not use rational rank of approximate representatives as exact-solution rank. Compare with the nine free columns of the joint derivative; rank nine is a hypothesis, not a result. Then investigate quantitative group averaging and tensor-orbit correction with explicit residual bounds. Full integral reconstruction remains separate.

No new dyadic rank calculation, native Mac/Lean verification, or integral solution was completed in this session. The existing finite witnesses and classifications are unchanged.
