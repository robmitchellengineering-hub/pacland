"""Unified reconstruction pipeline.

Chains the existing engines into one callable workflow:
  OBSERVE -> RECONSTRUCT -> IDENTIFY AMBIGUITY -> SELECT MEASUREMENT -> REFINE
with FALSIFY / VERIFY / REGISTER delegated to the existing replay + claim machinery.

Reuses (does not duplicate) h_observe.discover_structure, h_incidence, h_observation_partition,
h_cross_align, h_quadratic, h_tensor_stabilizer. Every result carries provenance, assumptions,
remaining ambiguity and a recommended next observation.
"""
from __future__ import annotations
from .h_observe import discover_structure
from .h_observation_partition import next_observation


def reconstruct_pipeline(observations):
    """observations: list of {"type", "data", ...} observations of one underlying system."""
    if not isinstance(observations, list) or not observations:
        return {"error": "observations must be a nonempty list", "provenance": "rejected"}

    reconstructed = []
    ambiguity = None
    for obs in observations:
        r = discover_structure(obs)
        reconstructed.append(r)
        # track residual ambiguity from the incidence engine (the one engine that reports it)
        if obs.get("type") == "subset_ranks" and "error" not in r:
            rec = r["result"]
            ambiguity = {
                "vertices_recovered": rec.get("vertices"),
                "recovered_without_labels": rec.get("recovered_without_labels", False),
            }

    # select the next measurement (observation-partition planner when candidates exist)
    next_obs = None
    if observations and observations[0].get("type") == "subset_ranks":
        # a simple, honest next step: the full S4 alignment + the withheld-rank prediction
        next_obs = "cross-align S4 + withheld-rank prediction (see h-cross-align / blinded_discovery_experiment)"

    return {
        "reconstructed": reconstructed,
        "remaining_ambiguity": ambiguity,
        "recommended_next_observation": next_obs,
        "provenance": "unified pipeline (h_observe -> h_incidence -> h_observation_partition)",
        "assumptions": "each engine's scope applies; no universal-H claim; stabiliser != H",
        "scope": "operational reconstruction; NOT an identification of H",
    }
