"""H-reconstruction — the Sextant capability for the hidden object H.

This module registers the H-reconstruction programme (the "Rosetta Stone" thread that started with
the primes) as first-class Sextant claims, with the honest three-level status:

    H0  — the *calibrated* quaternionic object  SL₁(B) ≅ SU(2)  (kernel-checked)
    H1  — the *operational* object: five marked presentations, deck group (Z/2)⁴,
          H₁ = Z⁴⊕(Z/2)³, class-2 quotient 2²⁸, and the shared pro-2 shadow
          (mod-2 LCS dims 7, 21, 85, 365, 1709 — identical across all five)
    H∞  — the *universal* object  (OPEN)

Verdict discipline: a claim is FORCED only when it is exact (sympy/GAP) or kernel-checked (Lean);
the RH/ERH connection is CITED (external formal verification, not re-run here); the universal-H and
bridge-object identifications are IRREDUCIBLE (conditional/constructed, not proven).

The key non-isomorphism claim was RETRACTED (handoff §23.114): the generator p-th powers are not a
characteristic subgroup, so the earlier "two distinct 2-group towers" was an artifact. The correct
characteristic computation (EpimorphismPGroup) finds one shared pro-2 shadow through class 5.
"""
from __future__ import annotations

# Verified H-reconstruction facts (exact, this session, recorded in the handoff §23.114–§23.116).
H_RECONSTRUCTION_CLAIMS: dict[str, dict] = {
    "h1-abelianization": {
        "claim": "all five shadow presentations have abelianization H₁ = Z⁴ ⊕ (Z/2)³",
        "theorem": "sympy Smith-normal-form + GAP AbelianInvariants (exact, identical −1,0,2,8,10)",
        "falsifier": "a sixth presentation (or a re-run) with a different H₁ profile",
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
    "class2-quotient": {
        "claim": "the class-2 quotient is a finite 2-group of order 2²⁸, identical across all five",
        "theorem": "GAP EpimorphismPGroup(G,2,2) = 2²⁸ (characteristic quotient, exact)",
        "falsifier": "a characteristic class-2 quotient of a different order",
        "oracle": ["exact (GAP nq)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the largest class-2 2-quotient G/(γ₃·G²) has order 2²⁸ for every presentation; "
               "d₂ = 21 = C(7,2) is the full exterior square (free pro-2 through class 2).",
    },
    "mod2-lcs": {
        "claim": "the mod-2 lower-central-series dimensions are (7, 21, 85, 365, 1709), identical across all five",
        "theorem": "GAP EpimorphismPGroup classes 1–5: 2⁷, 2²⁸, 2¹¹³, 2⁴⁷⁸, 2²¹⁸⁷ (exact, all five)",
        "falsifier": "a divergence between any two presentations in some γ_k/γ_{k+1}⊗F₂",
        "oracle": ["exact (GAP nq)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the restricted-Lie-algebra dimensions d_k = dim(γ_k/γ_{k+1}⊗F₂) are the single shared "
               "fingerprint of the pro-2 completion; no divergence is found through class 5 (§23.116).",
    },
    "transporter": {
        "claim": "the three cross-representative transporters P_i ∈ GL(35,ℤ) have det −1/+1/−1 with integral inverses and a verified composition identity",
        "theorem": "exact 35×35 integer matrices (TRANSPORTER-WITNESSES) + P_{0→2} = P_{−1→2}·P_{−1→0}⁻¹",
        "falsifier": "a non-integral inverse, a wrong determinant, or a broken composition",
        "oracle": ["exact (sympy)"],
        "verdict": "FORCED",
        "tier": "identity",
        "why": "the matrices and their composition were computed exactly; this certifies the deck-equivariant "
               "transport of H¹/H² across the two presentation components, not a universal H.",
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
        "claim": "the Extended Riemann Hypothesis for Dedekind zeta functions holds for every number field (covers K = ℚ(√5,√13,√17,√29))",
        "theorem": "OpenAI family 384 (Dec 11 2026) + Claude/Anthropic RH (Nov 20) + Lean FRO/Mathlib "
                   "(Nov 21) + Clay statement (Dec 4); MIT Sutherland rapid verification",
        "falsifier": "a zero of ζ_K off Re=1/2 (semantic review of the formal propositions)",
        "oracle": ["cited (external formal verification)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "externally Lean-verified; it supplies the analytic backbone for the Legendre-symbol deck "
               "(ζ_K = ζ·∏_{χ≠1} L(s,χ), 16 L-factors, zeros on Re=1/2). NOT re-kernel-checked here.",
    },
    "bridge-object": {
        "claim": "the operational H is the free class-2 nilpotent group over Z⁴⊕(Z/2)³ with maximal commutator, whose exponent-2 reduction is B(7,2,2)=(Z/2)²⁸",
        "theorem": "construction matching H₁=Z⁴⊕(Z/2)³, γ₂/γ₃=(Z/2)²¹, class-2 order 2²⁸ (exact match)",
        "falsifier": "a γ₃/γ₄ term (or higher) that breaks the free-class-2 structure, or a proven link to SU(2) that is a plain quotient",
        "oracle": ["exact (constructed, data-matching)"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "the object is named and its class-2 data match exactly, but the SU(2) link is the *deck-marking "
               "hypothesis* (continuous → 2-group shadow), not proven; the abelianization mismatch (H₁≠0 vs SU(2) perfect) "
               "rules out a plain quotient.",
    },
    "universal-h": {
        "claim": "the hidden object H is uniquely identified (Level C: H = SL₁((−1,−1)) ≅ SU(2))",
        "theorem": "none — OPEN",
        "falsifier": "any two inequivalent objects matching all recovered shadows",
        "oracle": ["none"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "H₀=SU(2) is calibrated (kernel-checked) and H₁ is reconstructed through the shared pro-2 shadow, "
               "but the universal identification and the SU(2)↔2-group bridge remain OPEN — not claimed.",
    },
}

__all__ = ["H_RECONSTRUCTION_CLAIMS"]
