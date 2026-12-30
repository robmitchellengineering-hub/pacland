# Exhaustive obstruction to the two prescribed integral coherent S4 sections
30 December; branch research/h-sample-normalizer-audit-dec30, base 43246dd43ba2150ecee829acd988d07d3ccced15. Prior cut 6214d51f0ebcc63874077b955d8ce7f2cc086927.

## Result and scope
For each adjacent transposition, **no integral involutory deck transporter can normalize S and induce either stored prescribed quotient matrix**, namely the fixed-subgroup replacement (prime-observations/bockstein-fixed-section.json, PR #825) or the later tensor-compatible quotient candidate (H-TENSOR-COHERENT-QUOTIENT-DEC30.json, originalCoordinateGenerators). Consequently neither specified quotient action is the reduction of a coherent integral S4 section satisfying these conditions. This does not exclude other quotient actions, nonintegral lifts, or a normalizer that does not preserve K; nor does it identify universal H.

## Completeness of the search
The saturated integral lattice and characteristic flags yield 72-dimensional binary spaces. The character block map has six-dimensional image; eight patterns are invertible, four obey the necessary character-block involution relation. Every actual integral involution lies in one of these four affine fibers, each dimension 66. For differences F between lifts with the same block pattern, all integral character blocks are even. Products of three differences vanish modulo 2 since R(2X)(2Y)(2Z)R^-1=2RXYZT (T=4R^-1 integral). The exact product span has dimension 36 and both multiplications by F on it vanish, independently tested.

For a candidate P=P0+sum c_i F_i, the square residual is
P0^2+I + sum c_i(P0 F_i+F_i P0+F_i^2) + sum_{i<j} c_i c_j(F_i F_j+F_j F_i).
Projecting by the span of cross terms yields necessary affine linear equations. Solve exactly, replace P0 and F by the affine solution, and repeat. No solutions are discarded except by necessary equations. All twelve fibers follow 66 -> 54 -> 42, cross ranks 22 -> 4 -> 4. Then impose the analogous polynomial membership for P s P using the corrected free-coordinate residual on S. For an actual involution this equals conjugation by P. Thirty selected basis tests give 42 -> 12 for every branch. This only gives an affine superset until exhaustive replay.

## Exhaustive verification
For each of the twelve 12-bit affine spaces, enumerate all 4096 masks; check actual P^2=I, all 210 stabilizer basis membership residuals, and both prescribed 12-dimensional Q actions on all basis vectors. Row convention is the one stored in the certificates. Results:
- 4096/4096 involutions per branch (49,152 total).
- 512/4096 full stabilizer normalizers per branch (2,048 per transposition, 6,144 across three). These are counts **within the necessary characteristic flag and integral reduction spaces**, not all arbitrary GL(35,F2) normalizers. They may fail preservation of K; preservation of K alone has not yet been counted.
- 0 for either prescribed Q matrix in every branch. Therefore neither prescribed coherent integral section exists. No relation tests across generators needed to reject the two named sections, since each generator is already impossible.
- Independently reconjugate one surviving normalizer per branch and check all 210 membership conditions; archived example matrices retained. Exact polynomial elimination and exhaustive enumeration, no floating point.

Replay: python scripts/h-reconstruction/involution_normalizer_exhaust.py. Cloud shell exit 0. Code SHA-256 00a6376d2f930f1851130cb1295639b66bd735369bef4a444a8c96e6d583c35d. Full pretty-printed local result SHA-256 ace462f3a45ec19fc9dd8b8f9cbf3088960a69aedec77b62bcc285b940e19ec7; committed JSON compacted without changing values. Algorithm commit 695b328d4a62c6cc5cdf3c7c4885e7ff6fd314a7; certificate 038ddb0c670a55fdf75b108d446bc2928d3419a3. Native Mac and independent implementation replay pending. Next: count which of the 2,048 normalizers per generator preserve K, compute all actually induced quotient matrices, then test whether any coherent replacement exists. Do not search the two excluded prescribed sections again. No universal H, exact integral lift or actual cubic tensor preservation claimed.
