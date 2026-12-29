# Prime-2 marking code and rank-35 integral deck gluing

29 December 2026. Scope: the stored integral deck action and corrected
binary quotient; no universal H identification or new Lean claim.

## Quotient marking

The stored 16 deck actions and 24 S4 lifts generate 384 distinct
matrices on the 12-dimensional binary quotient. The S4 source is
column-oriented, the deck source row-oriented. Replay checks the
S4 law and the semidirect relation. Exhausting all 4096 vectors finds
the largest one-vector orbit is 192; 46 pairs of basis vectors have
a full 384-element joint orbit.

Zero-based coordinates: observe e10 and e11. On the image of e10,
measure parity masks 1,64,256,512,1024,40,2056,152 (bits encode output
coordinates). On the image of e11, measure parity mask 38.
The first eight readings distinguish all 192 possible e10 images;
the last separates each two-element fibre. This gives 384 valid
9-bit codes and 128 invalid codes. Nine is optimal since 2^8 < 384.
This is an optimal fixed binary parity observation map for this
finite action group, not a measurement theorem for all of H.

## Integral gluing

Write A_g for the stored integral 35-dimensional action of (Z/2)^4.
The scaled character projector E_c = sum_g (-1)^(c dot g) A_g
has integral image containing 16 times the full character lattice.
Saturating at 2 yields the primitive character basis, since the
saturation index divides a power of 2. Concatenate these bases as R.
Character dimensions are (4,2,...,2,3). Its Smith invariants are
1^10, 2^16, 4^9, hence the index is 2^34 and exponent is four.
Put T=4 R^-1. A block map X sending character c to sigma(c) is
integral on the original lattice iff R X T = 0 modulo four.
The canonical block-identity maps for all 23 nonidentity vertex
permutations have denominator four; do not use them as integer maps.

For each sigma the 1225-by-81 congruence matrix has 50 unit pivots,
and the reductions mod 2 of mod-4 solutions have dimension six.
Eight of the 64 reductions are invertible on every character block.
Lift a valid solution mod 4 using the unit pivots, then each
GL(d,Z/4) block via elementary integer row operations to GL(d,Z).
The result P=R X T/4 has det +/-1 and intertwines all 16 actions.
All 24 permutation witnesses are explicit. The replay also uses a
reversed elimination order and checks every exact intertwining law.

## Crucial negative controls

The independent representatives are NOT a coherent S4 section:
529 of 576 pair products differ from the selected representative for
their product. This is not a proof that no coherent section exists.

Even more importantly, every selected nonidentity witness fails
conjugation preservation of the stored 210-dimensional binary
stabiliser. Each has an explicit first failing basis index; only
the identity passes. Thus these are deck-module transports, NOT
cubic-tensor transports, and cannot be identified with the existing
binary S4 lifts. The failure is a property of the selected
representatives, not a nonexistence theorem for all possible lifts.

Next: constrain the mod-4 block solution space by preservation of the
binary stabiliser and prescribed action on corrected Q, then impose
actual cubic-tensor identities and coherent section/group laws.
A successful quotient action alone must not be promoted to an
integral tensor lift.

## Operational integration

- `prime2-marking`: orbit census, code masks.
- `prime2-marking-decode`: payload {"bits":[nine integers 0/1]} in
  the documented order. Rejects inconsistent code words.
- `prime2-integral-marking`: payload {"permutation":[1,0,2,3]}
  yields the exact integral deck transporter, block residue solution,
  and binary-stabiliser test. Empty payload yields group-wide summary.
- Registry claim `h-prime2-marking`, certificate tier, scoped FORCED.
- `python scripts/h-reconstruction/verify_marking_glue.py` replays
  source checksums, codebook, 24 integral matrices and negative controls
  against `marking-glue.json`.

## Subsequent research — coherent integral deck section

[Coherent deck section](COHERENT-DECK-SECTION.md) closes the deck-module
coherence question using three explicit integral generators. The section
satisfies all 576 composition laws and 384 deck intertwining laws.
The binary cubic stabilizer is preserved only by the deck subgroup of
the new order-384 integral group. Tensor-preserving corrections remain open.
