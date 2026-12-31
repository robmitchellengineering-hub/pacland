# H exact deck-lattice differential jumps — 31 Dec 2026

Actual rank-35 marked H cubic and deck action. Continues complete scoped mod8 classification @ 9f91af3a. New positive lifts through 2^16=65536, exact integral deck covariance, exact finite counts over specified lower reductions. No full integral S4/tensor lift, no unbounded p-adic proof, no external performance comparison or native Sextant deployment.

## Mod16 unrestricted finite lifts
For each of 10 original positive mod8 witnesses, vary the entire fibre over its fixed mod4 reduction. Corrections of size4 square into 16, so next obstruction is affine. All ten fibres excluded (49/50 previous dim; deck rank31; remaining18/19; inconsistent affine augmented rank). This does not exclude other compatible mod4 bases. Orbit7: search 8 deterministic compatible mod4 bases (not exhaustive), eighth succeeds. Fully verified mod16 witness H-JOINT-COHERENT-MOD16-DEC31.json @879ecbda; that fixed mod4 reduction has exactly 2^62 unrestricted finite mod16 lifts. Next direct full fibre over its mod8 base fails at32.

## Exact integral deck parameterization (new mathematical bridge)
From integral deck character projectors and rational character bases, each adjacent permutation has rational intertwiner space rank81. Start with primitive integer matrix-unit lifts in 81-dimensional rational space; repeatedly replace a column involved in a mod2 dependence by half of the integral relation. rank81 mod2 after 45 replacements per generator. Every basis matrix directly satisfies exact integral deck covariance. This is 2-saturated, not claimed odd-saturated: if a rational combination belongs to the integral 2-adic lattice, independent mod2 columns preclude a coefficient with negative 2-adic valuation. Thus its integer-coefficient reductions exhaust the reductions of actual integral deck intertwiners at every 2-power. May be strictly fewer than finite deck-only solutions. All 10 earlier mod8 witnesses admit exact deck lifts modulo4; the unrestricted mod16 particular fails exact deck lift at digit4 for all 3 generators. Do not conflate finite and exact deck constraints.

Use 3*81=243 coordinates rather than 3*1225=3675. Deck is now an exact identity throughout. The combined strict cubic / six Coxeter derivative in the exact-deck coordinates has rank225/243 and kernel18 for the tested orbit7 binary section (unrestricted finite tangent49). The exact-deck mod8 classification over this binary section yields 8192 compatible mod4 bases and 2^31 lifts to8. No claim of all binary sections in exact-deck version.

## Complete exact-deck mod16 fibre classification of orbit7 binary section
Low mod4 compatible fibre affine dimension13; high mod8 correction fibre dimension18. Construct q8(v,w) = q4_base + 2 B(v) + 4 C(v) + 4 K(w); integer representatives for Boolean polynomial coefficients, C degree<=2, all points solve cubic/group mod8 preserving exact deck. Weighted valuation: any monomial of total weighted degree>=4 vanishes mod16. Thus complete mod16 obstruction after dividing by8 includes v degree<=3 and w degree<=1 with at most one v times w. Evaluate all such coefficients, compress their span without losing zeros. All cubic and mixed low/high coefficients cancel, span rank9. Enumerate 2^13 low bases with exact linear elimination over 18 high bits: 7680 inconsistent rank5, 512 consistent rank5. 512*2^13=2^22 mod8 bases lift, each 2^18 mod16 corrections. Total 2^40=1099511627776 exact-deck mod16 lifts for this ONE fixed binary section. Verified witness H-EXACT-DECK-MOD16-CLASSIFICATION-DEC31.json @08998552. Packaged h_exact_deck_poly16_dec31.py replay exit0 with same complete count. Advance to mod32 with a fixed mod8 base: 2^31 lifts; next particular full previous fibre to64 over fixed mod16 base fails.

## Multi-bit valuation jump (operational ring solver)
For a fixed valid mod-m exact-deck section P, target t a power of two with m|t and t|m², every exact-deck lift is P+mX for X in the 243-coordinate lattice, modulo t/m. All polynomial nonlinear terms in mX are multiples of m² and vanish mod t: solve exact linear Taylor congruence over Z/(t/m) for strict cubic and six Coxeter relations. 26985 rows (3*6545 cube +6*1225 group), 243 variables. Build finite difference columns (exact derivative modulo t/m), diagonalize with invertible row/column operations: minimal 2-valuation pivot, unit normalization, exact division for elimination, track column transformation. Counts multiply pivot divisor sizes and free variable factors; inconsistent row/divisibility is certified obstruction. Independent brute-force count/witness tests on 80 small systems over mod2,4,8,16 exit0.

Actual successful jumps, each over its specified fixed lower section (not over all binary sections):
| fixed modulus | target modulus | count |
|---:|---:|---:|
|8|64|2^40|
|16|256|2^49|
|32|1024|2^58|
|64|4096|2^67|
|128|16384|2^76|
|256|65536|2^85|
Every jump had ring diagonal pivots 225 ones, 5 twos, 4 fours, 9 free columns; observed count (t/m)^9*2^13. This is a verified finite pattern at these six jumps, not a theorem for all future precisions or an integral solution. Fixed residues are nested at the stated base moduli, not necessarily compatible at the full previous targets. Final 2^85=38685626227668133590597632 lifts above the chosen mod256 exact-deck base. Direct verifier confirms highest witness: 24 section elements, 576 products, 384 deck covariance, 24 cube, 384 distinct semidirect matrices, 630 S/Q checks; generator matrices satisfy deck covariance exactly over Z. Exact cube and group laws only modulo65536. Packaged jump replay from highest witness fixed256->65536 exit0 same count.

## Artifacts and reproduction
- h_integral_deck_lattice_dec31.py @f25e8294
- h_exact_deck_finite_lift_dec31.py @4c4133c3
- h_exact_deck_poly16_dec31.py @69225ca4, run with H-JOINT-COHERENT-MOD16-DEC31.json and optional --output
- h_exact_dyadic_jump_dec31.py @a1c2952a, bounded target<=65536; accepts exact-deck witness, fixed modulus, target, optional --output
- h_full_previous_fibre_dec31.py @89bbb726, reusable previous-fibre affine step
- verify_joint_coherent_dyadic_dec31.py @1e130373, direct witness verifier (accepts modulus<=65536).
- H-JOINT-EXACT-DECK-MOD64-DEC31.json @b6f3fb91, exact-deck 64 witness.
- H-JOINT-EXACT-DECK-MOD65536-DEC31.json @56e3d4a9, highest exact-deck witness.

All Python -O calculations and independent direct witness verification passed; packaged polynomial and jump modes rerun. Full finite mod16 classification only within one exact-deck binary section, not whole recovered bank; no native Mac/Lean changes. Subsequent work should avoid repeating modulus levels: extend safe arithmetic, test larger jumps, investigate stable diagonal structure and certified convergence or rational/integral reconstruction with explicit bounds. Finite p-adic precision alone is not a proof of an integral section. Keep exact deck lattice, cubic, and quotient marking linked; exploit odd-prime controls before local-to-global claims.
