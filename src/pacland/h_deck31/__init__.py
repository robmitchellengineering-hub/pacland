"""The Dec-31 mathematical-integration pipeline, importable.

Module-ized from scripts/h-reconstruction/*_dec31.py: the exact mod 4/8/16/64/2^16
deck-lattice reconstruction and the cubic-normalizer bridge. Requires Python >= 3.10
(int.bit_count) and sympy + numpy.
"""
from __future__ import annotations

import importlib

_STAGES = {
    "mod8": "h_exact_finite_mod8_dec31",
    "deck-lattice": "h_integral_deck_lattice_dec31",
    "deck-finite-lift": "h_exact_deck_finite_lift_dec31",
    "deck-poly16": "h_exact_deck_poly16_dec31",
    "dyadic-jump": "h_exact_dyadic_jump_dec31",
    "gauge-differential": "h_gauge_differential_dec31",
    "previous-fibre": "h_full_previous_fibre_dec31",
    "quadratic-reconstruct": "h_quadratic_reconstruct_dec31",
    "cubic-bridge": "verify_cubic_normalizer_bridge_dec31",
    "quadratic-section": "verify_h_exact_quadratic_section_dec31",
    "symmetry-orbits": "verify_h_symmetry_orbits_dec31",
    "joint-coherent-mod4": "verify_joint_coherent_mod4_dec31",
    "joint-coherent-mod8": "verify_joint_coherent_mod8_dec31",
    "joint-coherent-dyadic": "verify_joint_coherent_dyadic_dec31",
    "joint-mod4-lift": "verify_joint_mod4_lift_dec31",
    "joint-mod8-obstruction": "verify_joint_mod8_differential_obstruction_dec31",
    "odd-prime-tangent": "verify_odd_prime_joint_tangent_dec31",
}


def stages() -> list[str]:
    return sorted(_STAGES)


def run_stage(name: str) -> dict:
    """Run a pipeline stage by name (imports the module, then calls main/run if present)."""
    mod = _STAGES.get(name)
    if mod is None:
        return {"error": f"unknown stage '{name}'", "stages": stages()}
    m = importlib.import_module(f"pacland.h_deck31.{mod}")
    for fn in ("main", "run"):
        if hasattr(m, fn):
            out = m.__dict__[fn]()
            return out if out is not None else {"stage": name, "module": mod,
                                                 "ran": True, "note": "printed to stdout (no return value)"}
    return {"stage": name, "module": mod, "ran": "on-import (module-level computation)"}
