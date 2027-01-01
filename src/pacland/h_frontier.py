"""The H reconstruction frontier — one view over the cross-synthesis.

Shows what is connected (modules + CLI + certificate store), what exact results are
committed, and what remains open. Used by ``sextant h frontier``.
"""
from __future__ import annotations

from .h_certificates import list_certificates, load


def frontier() -> dict:
    """Return the H frontier: connected machinery, certificates, open obligations."""
    certs = list_certificates()
    status = {}
    try:
        from . import h_infinity
        status = h_infinity.certificateStatus()
    except Exception:  # pragma: no cover - h_infinity optional
        status = {}

    nilpotent = load("nilpotent-envelope")
    permutation = {}
    try:
        from .h_permutation_model import run as permutation_model
        permutation = permutation_model()
    except Exception:  # pragma: no cover - sympy optional
        permutation = {}

    return {
        "cross_synthesis": {
            "modules": [
                "h_certificates", "h_permutation_model", "h_infinity",
                "h_reconstruction", "h_tools", "h_global_compatibility",
                "h_heat_moments (signed block Krylov tests and exact rank closure)",
                "h_normalized_jets (common-denominator differential cancellation)",
                "h_surface_weights (closed irreducible trace surface amplitudes)",
                "h_intertwiners (differentiated invariant projectors, metric/dual data)",
                "h_spin_network (sparse higher-valence trace and boundary contraction)",
                "h_character_channels (determinant-shift Young-diagram character moments)",
                "h_wilson_occupations (weighted center-pruned sums, centered jets and pair oracle)",
                "h_boundary_blocks (replica Gram compression, signed gluing and partial composition)",
                "h_adaptive_boundary (signed Loewner gains and vacuum-aware relative slack)",
                "h_conditional_interface (external-shared replica Gram and interface-only adaptive projection)",
                "h_reflection_band (same-cut centered score and physical polynomial/derivative residual bounds)",
                "h_weak_patch (exact Wilson fixed-patch tangent stiffness and topology controls)",
                "h_cubic_bridge (N_GL(S)=Stab(t) mod 2)",
                "h_deck (integral_lift_cut, involution_normalizer_exhaust, discover_actual_quotient)",
            ],
            "cli": "sextant h <op>  |  sextant verify <claim>",
            "certificate_store": "h_certificates.load(name)",
        },
        "certificate_count": len(certs),
        "certificates": certs,
        "nilpotent_envelope": nilpotent.get("data", {}).get("envelope"),
        "independent_permutation_model": permutation,
        "open_obligations": status.get("open", []),
        "replayed": status.get("replayed", []),
    }
