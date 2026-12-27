"""Sextant claims for the calibrated group, deck-marked presentations and open universal H.

See scripts/h-reconstruction/results/deck-prime-bridge for computational witnesses.
Only the explicitly cited Lean lemmas carry a kernel-check designation.
"""
from __future__ import annotations

from pathlib import Path
import subprocess
import sys

REPLAY_DIR = Path(__file__).resolve().parents[2] / "scripts/h-reconstruction/results/deck-prime-bridge"
REPLAYS = {
    "h-three-row": "three_row.py",
    "h-intrinsic-deck": "intrinsic_deck.py",
    "h-path-deck": "path_deck.py",
    "h-orbit-selection": "orbit_selection.py",
    "h-flat-holonomy": "complete_holonomy.py",
    "h-holonomy-kernel": "holonomy_kernel.py",
    "h-simultaneous-marking": "simultaneous_marking.py",
    "h-conic-lift": "compare_conic.py",
    "h-91-geometry": "geometry.py",
    "h-cross-prime-kernel": "compare_geometry.py",
    "h1-abelianization": "integral.py",
    "deck-group": "verify.py",
    "h-deck-isomorphism": "verify.py",
    "class2-quotient": "integral.py",
    "bridge-object": "integral.py",
    "h-rotation-lattice": "bridge.py",
    "h-prime-exchange": "exchange.py",
    "h-linear-deck": "exchange.py",
    "h-height-bound": "height_constraint.py",
    "h-prime-dynamics": "complete_prime_dynamics.py",
    "h-faithfulness": "joint_kernel.py",
    "h-central-lift": "direct_cubic_witness.py",
    "h-free-corank": "free_corank_certificate.py",
    "h-graded-free": "graded_rank_exact.py",
    "h-golden-gate": "golden_gate_predictor.py",
}


_EXPECTED = {
    "three_row.py": "PASS 24 calibrated witnesses, three unsigned exchange rows select t=2",
    "intrinsic_deck.py": "PASS characteristic deck quotient from unmarked GAP relations in all five groups",
    "path_deck.py": "PASS optimal three extra bits for ordered quaternion paths",
    "orbit_selection.py": "PASS 25 orbit pairs, five rational solutions, only t=2 with primitive nonreturn products",
    "complete_holonomy.py": "PASS flat holonomy, sign lifts, exchange completion and three negative controls",
    "holonomy_kernel.py": "PASS separating loop in the finite-slope chart gives t=0 or t=2",
    "simultaneous_marking.py": "PASS each high-count coordinate occurs six times under the 24 word lifts",
    "compare_conic.py": "PASS conic matches all 91 exchange frames and six moves",
    "geometry.py": "PASS all 24 loop permutations, shortest lengths 0/3/6/7",
    "compare_geometry.py": "PASS joint projective image 65119541760, kernel at 13 of size 29816640",
    "verify.py": "PASS three corrupted maps rejected",
    "integral.py": "PASS all five integral Smith profiles",
    "bridge.py": "PASS index 2 and closure of both orders",
    "exchange.py": "PASS all six projective actions and rotation intersections",
    "height_constraint.py": "The unit-scalar and least-prime-norm choices remain assumptions, not deck consequences.",
    "complete_prime_dynamics.py": "PASS determinant classes and ambient bounds; full generation requires exchange replay",
    "joint_kernel.py": "NONTRIVIAL joint-kernel element: True",
    "direct_cubic_witness.py": "36/36 relators pass. [C,Y] = W != 0 and [A^2,Y] = 0, A^4 = 0.",
    "free_corank_certificate.py": "35/35 binary planes excluded for lifts with coordinates lifting to Z/4.",
    "graded_rank_exact.py": "(19, 26, 27, 28) (11268, 1360) [3, 27, 162, 822] [13, 40, 121, 364] [3, 8, 18, 48]",
    "golden_gate_predictor.py": "RESULT: PASS all calibrated primes",
}


def replay(name: str) -> tuple[str, str]:
    """Run a fixed local checker. Missing evidence and execution errors remain unverified."""
    script = REPLAYS.get(name)
    if script is None or not (REPLAY_DIR / script).is_file():
        return "UNVERIFIED", "No local replay available for this claim"
    try:
        run = subprocess.run([sys.executable, str(REPLAY_DIR / script)], cwd=REPLAY_DIR,
                             capture_output=True, text=True, timeout=120)
    except (OSError, subprocess.TimeoutExpired) as exc:
        return "UNVERIFIED", str(exc)
    if run.returncode or not run.stdout.strip().endswith(_EXPECTED[script]):
        return "UNVERIFIED", (run.stderr.strip() or "Incomplete checker output")[-500:]
    return "REPLAYED", run.stdout.strip()


H_RECONSTRUCTION_CLAIMS: dict[str, dict] = {
    "h1-abelianization": {
        "claim": "all five shadow presentations have abelianization H₁ = Z⁴ ⊕ (Z/2)³",
        "theorem": "sympy Smith-normal-form + GAP AbelianInvariants (exact, identical −1,0,2,8,10)",
        "falsifier": "a different Smith profile on any of these five inputs",
        "oracle": ["exact (sympy)", "exact (GAP)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "both the sympy Fox/Jacobian reduction and GAP's AbelianInvariants return "
               "[0,0,0,0,2,2,2] = Z⁴⊕(Z/2)³ for every presentation; the free rank is 4, the 2-torsion is 3.",
    },
    "deck-group": {
        "claim": "the deck group is (Z/2)⁴, acting with 16 character sectors",
        "theorem": "16 recovered character profiles (char-0 b1=4, chars-1..14 b1=2, char-15 b1=3; total b1=35)",
        "falsifier": "a recovered profile set with other than 16 characters, or a deck action of order ≠ 16",
        "oracle": ["exact (recovered data)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the recovered group-ring data carries exactly 16 character profiles, the 16 irreducible "
               "characters of (Z/2)⁴; the quadratic-character model identifies them with 16 Legendre-symbol "
               "combinations (handoff § lines 184–206 verify the C2×C2 sub-case for (5/p),(13/p)).",
    },
    "h-deck-isomorphism": {
        "claim": "all five filtered groups are isomorphic over the fixed four-bit deck group",
        "theorem": "verify.py checks inverse free words, both normal closures, deck images and 576 S₄ products",
        "falsifier": "a failed relator, inverse, deck or composition check",
        "oracle": ["exact integer words and XOR"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "Changing the spanning tree allows word images. All functorial quotients transport.",
    },
    "class2-quotient": {
        "claim": "G/P₃ has order 2²⁸ for P₁=G, Pₙ₊₁=Pₙ²[Pₙ,G]",
        "theorem": "integral.py collects seven independent binary relations among 7 squares and 21 brackets",
        "falsifier": "any different collected relation rank",
        "oracle": ["exact lower 2-central collection"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The central layer has dimension 21. Killing every square instead gives order 2⁷.",
    },
    "mod2-lcs": {
        "claim": "reported lower 2-central increments (7,21,85,365,1709), higher orders pending replay",
        "theorem": "legacy key for GAP p-class order increments, handoff §23.116",
        "falsifier": "a different order in a fresh characteristic p-quotient calculation",
        "oracle": ["reported GAP runs"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "Only the first two sizes were rederived here. Ordinary γ₂/γ₃ has binary dimension 17.",
    },
    "h-rotation-lattice": {
        "claim": "the chosen S₄ action yields primitive lattice 2Z³ + Z(1,1,1) and Hamilton even Clifford algebra",
        "theorem": "bridge.py checks the rational action, radical, invariant metric, lattice and two orders",
        "falsifier": "a failed intertwiner, different invariant-form dimension or order index",
        "oracle": ["exact rational and integral linear algebra"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The even order has index two in the prime-5 order. Universal arithmetic identification is open.",
    },
    "h-conic-lift": {
        "claim": "the conic model at 13 gives the 91 frames and unique least-denominator rational rotations at denominator 5",
        "theorem": "compare_conic.py exhausts all 264 proper rotations through denominator five and exhibits higher lifts",
        "falsifier": "a smaller or tied rotation lift, or failure of the single conic alignment",
        "oracle": ["integer enumeration and projective permutations"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The result uses the normalized ternary coordinates and six-neighbour condition. Without minimization, norm 137 gives the same moves at 13.",
    },
    "h-91-geometry": {
        "claim": "the 91-space intersection graph has full automorphism group PGL₂(F₁₃) and recovers a unique six-move set per root under the stated conditions",
        "theorem": "geometry.py exhausts ordered anchor images and small root-stabilizer conjugacy orbits",
        "falsifier": "an additional automorphism or second invariant set of six moves giving six distinct other vertices at every vertex",
        "oracle": ["exact finite graph and permutation replay"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The graph reconstructs the 14 points and all four-pair spaces. Input adjacency comes from the calibrated model.",
    },
    "h-cross-prime-kernel": {
        "claim": "the joint 13,17,29 projective action of the six norm-5 generators has a kernel of order 29,816,640 on projection to 13",
        "theorem": "compare_geometry.py reconciles recovered moves and generates each supported PSL factor by explicit words",
        "falsifier": "a different support, subgroup order or determinant parity",
        "oracle": ["exact projective permutations in the calibrated model"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "Identical 91-space motion can coexist with distinct actions at 17 and trial prime 29.",
    },
    "h-prime-exchange": {
        "claim": "444 signed model rows agree and the four-pair stabilizer in the 2184-element action is the lifted S₄",
        "theorem": "exchange.py compares both output indices and signs and enumerates all 91 translates",
        "falsifier": "a differing exchange, stabilizer or transport product",
        "oracle": ["exact computation in the calibrated model"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The engine and export share the same quaternion model. Independent marked observations remain open.",
    },
    "h-linear-deck": {
        "claim": "an S₄-equivariant four-bit deck surjection from the tested binary exchange modules exists",
        "theorem": "exchange.py exhausts all equivariant maps with and without sign and optional prime 29",
        "falsifier": "a rank-four map satisfying the relations and all 24 symmetries",
        "oracle": ["exact binary elimination"],
        "verdict": "IMPOSSIBLE",
        "tier": "identity",
        "why": "Maximum rank one. The four-pair construction instead uses a moving subspace on 14 points.",
    },
    "transporter": {
        "claim": "the three within-family transporters P_i ∈ GL(35,ℤ) have det −1/+1/−1 with integral inverses and a verified composition identity",
        "theorem": "exact 35×35 integer matrices (TRANSPORTER-WITNESSES) + P_{0→2} = P_{−1→2}·P_{−1→0}⁻¹",
        "falsifier": "a non-integral inverse, a wrong determinant, or a broken composition",
        "oracle": ["exact (sympy)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the matrices and their composition were computed exactly; these matrix checks alone do not certify cup naturality.",
    },
    "quaternion-reconstruction": {
        "claim": "the joint stabilizer of (right-regular action + quaternionic norm) is SL₁(B) ≅ SU(2)",
        "theorem": "PaclandProof.JointStabilizerQuaternion: right_mul_commutant_is_left_mul + "
                   "normSq_eq_one_of_left_mul_preserves_normSq + joint_stabilizer_is_slOne (kernel-checked)",
        "falsifier": "a norm-1 left multiplication outside SU(2), or a commutant element that is not left multiplication",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the commutant of the right-regular action is left multiplication (T(b)=T(1)b), and "
               "norm-preservation forces N(T(1))=1; this is the calibrated H₀ = SL₁(B) ≅ SU(2), NOT the universal H.",
    },
    "g2-recovery": {
        "claim": "the octonion derivation (automorphism Lie) algebra is the 14-dimensional simple g₂",
        "theorem": "scripts/h-reconstruction/.../g2_octonion_recovery.py: dim=14, [g₂,g₂] rank 14 (perfect), "
                   "centre 0, Killing det ≠ 0 (non-degenerate ⇒ semisimple), 14-dim semisimple ⇒ g₂",
        "falsifier": "a 14-dimensional derivation algebra that is not simple, or a different dimension",
        "oracle": ["exact (sympy)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the derivation equations over the Cayley–Dickson octonions have a 14-dimensional nullspace whose "
               "Lie structure is perfect + centerless with non-degenerate Killing form — the exceptional g₂ recovered "
               "from octonion multiplication alone.",
    },
    "rh-erh-backbone": {
        "claim": "the reported external ERH input for the proposed field Q(√5,√13,√17,√29) remains unverified here",
        "theorem": "no arithmetic labelling follows from the reported analytic citation alone",
        "falsifier": "a zero off the critical line or a mismatch in the cited formal statement",
        "oracle": ["historical citation, unverified here"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "All 24 permutations lift. The exchange test treats 29 as a trial prime.",
    },
    "bridge-object": {
        "claim": "the operational class-two quotient is the unrestricted coproduct of four infinite and three order-two cyclic groups",
        "theorem": "integral.py computes γ₂/γ₃ = Z³ ⊕ (Z/2)¹⁴ for the five presentations",
        "falsifier": "a replay giving the coproduct profile Z⁶ ⊕ (Z/2)¹⁵",
        "oracle": ["exact integral collection and Smith form"],
        "verdict": "IMPOSSIBLE",
        "tier": "identity",
        "why": "The unrestricted model has six independent infinite commutators. The data give three.",
    },
    "h-height-bound": {
        "claim": "The minimum prime norm in the unit-scalar rotation-lattice family is five.",
        "theorem": "HEIGHT.md and height_constraint.py give the six shortest even directions",
        "falsifier": "a smaller prime norm in the specified family",
        "oracle": ["exact lattice enumeration"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "Odd vector coordinates give norm 4 modulo 8. Minimum height is an additional choice.",
    },
    "h-prime-dynamics": {
        "claim": "The six determinant characters agree with the reported exchange images.",
        "theorem": "complete_prime_dynamics.py checks the characters and ambient bounds",
        "falsifier": "a character differing from the reported determinant class",
        "oracle": ["exact Legendre symbols"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "Exact orders require the actual move. Full generation is checked by exchange.py.",
    },
    "h-central-sign": {
        "claim": "The pullback of the spin cover under the chosen rotation action is binary octahedral.",
        "theorem": "CENTRAL-SIGN.md and S4-FOUR-EXTENSION-DISCRIMINATOR",
        "falsifier": "a nonidentity rotational involution lifting to square +1 in SU(2)",
        "oracle": ["exact (discriminator)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "The spin extension of S4 and the sign lifts of G are separate problems.",
    },
    "h-simultaneous-marking": {

        "claim": "The high bit count moves to any coordinate under certified changes of generators.",
        "theorem": "simultaneous_marking.py tests all 24 substitutions",
        "falsifier": "a coordinate that cannot be made the high-count bit",
        "oracle": ["exact word substitution"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The stored generator counts cannot intrinsically pin prime 5.",
    },
    "h-three-row": {
        "claim": "Within the nondegenerate real tetrahedral edge family, the three-row pattern selects t=2 without prime labels.",
        "theorem": "THREE-ROW.md and three_row.py eliminate all competing real parameters",
        "falsifier": "another nondegenerate slope realizing the same unsigned equalities",
        "oracle": ["exact polynomial gcds and exchange incidence"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "The calibrated rows contain the pattern. An independent observation of the extra equality is still needed.",
    },
    "h-intrinsic-deck": {
        "claim": "The vanishing locus of sign-twisted first cohomology determines the four-bit quotient in all five presentations.",
        "theorem": "INTRINSIC-DECK.md and intrinsic_deck.py recover the characteristic deck kernel",
        "falsifier": "a different difference space or a mismatch with the stored quotient",
        "oracle": ["exact rational ranks and binary subspace enumeration"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "The affine zero set recovers the quotient. Choosing named coordinates needs additional structure.",
    },
    "h-path-deck": {
        "claim": "Given the running t=2 quaternion product, exactly three extra bits suffice to decode the deck from ordered edge steps.",
        "theorem": "INTRINSIC-DECK.md and path_deck.py verify the decoder and the characteristic 32-sheet cover",
        "falsifier": "an incorrectly decoded generator, a failed relation or fewer than eight required states",
        "oracle": ["exact quaternion arithmetic and opposite-edge components"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "The path retains the missing information. The endpoint alone still determines only parity.",
    },
    "h-orbit-selection": {
        "claim": "Within the rational finite-slope family, a complete exchange between disjoint orbit unions and primitive products on distinct directions within each orbit select t=2.",
        "theorem": "FLAT-HOLONOMY.md and orbit_selection.py exhaust 25 orbit pairs",
        "falsifier": "another rational solution passing both tests or a missing orbit pair",
        "oracle": ["polynomial gcds, rational roots and exact quaternion products"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "The grouping and norms emerge. The exchange and primitivity conditions still require independent justification.",
    },
    "h-flat-holonomy": {
        "claim": "The S4-equivariant rational edge model with primitive parity and unique 6 by 14 exchanges selects t=2.",
        "theorem": "FLAT-HOLONOMY.md and complete_holonomy.py reconstruct all 444 rows",
        "falsifier": "a second admissible rational slope, failed face identity or mismatched exchange",
        "oracle": ["exact polynomial and quaternion arithmetic"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "These explicit model hypotheses give a dense SU(2) image with four equivariant sign lifts.",
    },
    "h-holonomy-kernel": {
        "claim": "The kernel of the t=2 holonomy maps onto precisely the eight even deck masks.",
        "theorem": "holonomy_kernel.py verifies the norm character and the orbit of [-7,-14,20,1]",
        "falsifier": "an odd mask in the kernel or an even mask absent from the kernel image",
        "oracle": ["exact word and quaternion arithmetic"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "Deck parity is the exact common quotient of this representation and the four-bit deck.",
    },
    "h-faithfulness": {
        "claim": "the joint map (δ,ρ): G → (Z/2)⁴ × SU(2) is NOT injective — a nontrivial word has δ=0 and ρ=1",
        "theorem": "joint_kernel.py: the product of three orbit witnesses of [-7,-14,20,1] with deck masks 5⊕12⊕9=0 is a length-16 word with ρ=(1,0,0,0) and δ=0",
        "falsifier": "a proof that (δ,ρ) is injective (no joint-kernel word)",
        "oracle": ["exact word and quaternion arithmetic"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "G is not the embedded dense subgroup of (Z/2)⁴ × SU(2); the category is forced to the pro-2 completion or the Tannakian category.",
    },
    "h-uniqueness": {
        "claim": "H is determined up to exactly one ℤ/2 reflection (5↔17)(13↔29) within the flat equivariant model",
        "theorem": "UNIQUENESS.md: degenerate slopes t=−1 and t=(1±√5)/2 collapse scalar parts (out of the finite-slope chart); t=2 is the unique non-degenerate slope; marking_obstruction.py gives 24→12→2 bijections",
        "falsifier": "a second non-degenerate slope or a marking with no reflection",
        "oracle": ["exact polynomial gcds and deck bijections"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "one independent order measurement (12 at 13 vs 14 at 29) removes the reflection; universal uniqueness (no other object) remains open.",
    },
    "h-category": {
        "claim": "the category of H is the pro-2 completion Ĝ₂ or the Tannakian / representation category, not an arithmetic lattice or the algebraic group",
        "theorem": "CATEGORY.md: ρ not injective and H₁=ℤ⁴⊕(ℤ/2)³ rule out arithmetic lattice; G discrete rules out the algebraic group",
        "falsifier": "an injective realization of G in (Z/2)⁴ × SU(2)",
        "oracle": ["faithfulness (joint_kernel.py)"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "the choice between Ĝ₂ and the Tannakian category is not yet decided by any tested shadow.",
    },
    "h-central-lift": {
        "claim": "the radical (1,1,0,1) = linear class of generator 19 has NO central Malcev lift in degree three",
        "theorem": "direct_cubic_witness.py: [C,Y] = W ≠ 0 in a 7-dim algebra with A⁴ = 0, [A²,Y] = 0, 36/36 relators pass; CENTRAL-LIFT-RESULT.md: associative 12→13, primitive 3→4",
        "falsifier": "a degree-3 central lift of the radical commuting with all generators mod I⁴",
        "oracle": ["exact 324×80 rational matrix + one-commutator certificate"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "no element in the radical class commutes with all generators mod I⁴; a central Malcev lift is excluded.",
    },
    "h-free-corank": {
        "claim": "G has free corank one — every discrete free image is cyclic or trivial",
        "theorem": "free_corank_certificate.py: 35/35 binary planes excluded via ℤ/4 unitriangular target; FREE-CORANK-ONE.md",
        "falsifier": "an epimorphism of G onto a nonabelian free group",
        "oracle": ["exact Smith form + six parity constraints"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "six parity constraints force all minors to vanish mod 2, ruling out rank-2 lifts to the Heisenberg group over ℤ/4.",
    },
    "h-graded-free": {
        "claim": "gr(G)⊗ℚ = ℚ·c ⊕ Lie(X,Y,Z), the free Lie algebra on three generators plus a graded-central direction",
        "theorem": "graded_rank_exact.py: graded dims 4,3,8,18,48 through degree 5 (free-Lie bracket dims 3,8,18,48); H-FILTERED-IDENTIFICATION.md proves all-order freeness by Jacobi + centrality of c",
        "falsifier": "a nonzero Lie relation among X,Y,Z at any degree",
        "oracle": ["exact sparse degree-lex echelon reduction"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "graded freeness holds to all orders by the Jacobi identity; the filtered object is nonetheless semidirect, not direct.",
    },
    "h-non-inner-derivation": {
        "claim": "the radical C acts on F̂ by the non-inner derivation D = ½·ad(C²), so the filtered Lie algebra is F̂ ⋊ ℚC",
        "theorem": "NON-INNER-DERIVATION.md: D(g) = ½[g, C²] for g = X,Y,Z, with C² the symmetric non-Lie square; obstruction class in Der₂(F)/ad(F₂), dim 21",
        "falsifier": "a degree-2 Lie element b with ad(b) = D (an inner derivation)",
        "oracle": ["exact logarithmic coordinates + primitive rank 3→4"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "C² is not a Lie element, so D is not inner; the filtered object is the semidirect product, not a direct product.",
    },
    "h-golden-gate": {
        "claim": "H's prime dynamics is the Golden Gates construction: the golden gate 1+2i (norm 5) reduces mod p to PGL2 or PSL2 selected by the Legendre symbol (5/p), with a computable projective order",
        "theorem": "golden_gate_predictor.py: (5/p)=−1 ⇒ PGL2, +1 ⇒ PSL2; the eigenvalue ratio (1+2s)/(1−2s) mod p gives the exact projective order (12/16/14 at 13/17/29, then 36/10/52/15/24 at 37/41/53/61/73)",
        "falsifier": "a prime where the predicted class or order disagrees with the direct reduction",
        "oracle": ["exact Legendre symbols + modular eigenvalue ratio"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the determinant of the reduced golden gate is 5 mod p, so (5/p) selects PGL2 vs PSL2 and the ratio's order is exact — the Sarnak Golden Gates arithmetic (GOLDEN-GATES-ANCHOR.md).",
    },
    "universal-h": {
        "claim": "the hidden object H is uniquely identified (Level C: H = SL₁((−1,−1)) ≅ SU(2))",
        "theorem": "none — OPEN",
        "falsifier": "any two inequivalent objects matching all recovered shadows",
        "oracle": ["none"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "The five marked groups agree and the chosen action gives Hamilton quaternions, "
               "but identification of the measured prime dynamics and universal uniqueness remain open.",
    },
}

__all__ = ["H_RECONSTRUCTION_CLAIMS"]
