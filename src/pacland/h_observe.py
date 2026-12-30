"""Unified structure-discovery router.

A single entry point that ingests a typed observation and routes it to the right recovery engine,
returning a structured result with provenance. This is the capstone that makes the individual
engines (tensor stabiliser, tetrahedral incidence, quadratic/Eisenstein recovery) one instrument.
"""
from __future__ import annotations
from .h_tensor_stabilizer import stabilizer_of_cubic_tensor
from .h_incidence import recover_tetrahedral_incidence
from .h_quadratic import recover_quadratic_structure

_ENGINES = {
    "tensor": "tensor stabiliser (Lie-algebra symmetries of a cubic tensor)",
    "subset_ranks": "tetrahedral incidence recovery (K4 vertex/edge structure from subspace ranks)",
    "matrix": "quadratic-ring recovery (Eisenstein structure from an interaction matrix)",
    "finite_fibres": "finite fibre constraints and costed active gluing measurements",
}


def discover_structure(observation):
    """observation: {"type": <str>, "data": <...>, plus optional type-specific fields}."""
    if not isinstance(observation, dict) or "type" not in observation or "data" not in observation:
        return {"error": "observation must be {'type': ..., 'data': ...}", "provenance": "unknown"}
    t = observation["type"]
    if t == "finite_fibres":
        from .h_fibre_gluing import observe_fibres
        return {"engine": _ENGINES[t], "result": observe_fibres(**observation["data"])}
    if t == "tensor":
        r = stabilizer_of_cubic_tensor(observation["data"])
        return {"engine": _ENGINES[t], "result": r}
    if t == "subset_ranks":
        r = recover_tetrahedral_incidence(observation["data"], observation.get("edges"))
        return {"engine": _ENGINES[t], "result": r}
    if t == "matrix":
        r = recover_quadratic_structure(observation["data"], observation.get("denominator"))
        return {"engine": _ENGINES[t], "result": r}
    return {"error": f"unknown observation type {t!r}", "known": sorted(_ENGINES),
            "provenance": "rejected"}

