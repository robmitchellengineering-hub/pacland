# SUPERSEDED — corrections to this session's Rounds 2–4 (see PR #806)

26 December 2026 · superseding author: `research/h-marking-deficit-audit-dec26` (`MARKING-DEFICIT.md`)

PR #806's marking-deficit audit overturns four of the earlier claims recorded on this branch. They
are kept below for provenance, but must not be reused. The five-group word certificate, the calibrated
exchange replay and the incidence reconstruction are **unaffected**.

| This branch's file | claim | correction (MARKING-DEFICIT.md) |
|---|---|---|
| `complete_prime_dynamics.py`, `cross_prime_orders.py` | Legendre determinant character `(q/p)` fixes the PGL₂/PSL₂ class and the projective order | **false.** `diag(5,1) mod 13` has determinant character −1 but order 4; a nonsquare determinant does not force PGL₂, and the order is re-derived from the **eigenvalue ratio** `(1+2s)/(1−2s)`, not the determinant character. The orders 12/16/14 remain exact but are *calibrated*, not Legendre-determined. |
| `prime_marking.py` | 29 is the fourth prime | **too strong.** 29 is only the smallest of 96 admissible residue classes mod 4420 (61, 181, 269, 521, …); Dirichlet gives infinitely many. |
| `SIMULTANEOUS-MARKING.md` | the deck map breaks S₄ to S₃ (`bit3↔5` pinned) | **wrong symmetry.** the certified automorphism group induces the full S₄ on the four deck directions, transitive on all six unordered pairs, so **no** invariant pair-signature exists; all 24 coordinate bijections remain. The `bit3` asymmetry was a presentation-basis artifact, not an intrinsic invariant. |
| `height_constraint.py`, `HEIGHT.md` | norm 5 is intrinsic | **conditional.** prime-norm parity excludes the odd coset only under the unit-scalar assumption; minimal height is not derived. |

The corrected state (Round 7): the flat SU(2) family has dense image at `t = 2`, and the
three-row pattern (`u y = a v, x a = b v, x b = y u`) forces `t = 2` inside the family
(`three_row.py`, replayed here: PASS). The single remaining independent observation is whether
`q(−21) q(−1) ≐ q(−10) q(21)` projectively on independently-marked data. Universal H stays OPEN.
