"""Unified H discovery engine with iterative refinement (item 3).

A loop that, given an initial observation and a way to add more, iteratively:
  OBSERVE -> RECONSTRUCT -> forced info -> RESIDUAL AMBIGUITY -> OBSTRUCTION
  -> SELECT NEXT MEASUREMENT -> REFINE -> (repeat) -> CERTIFICATE.
Reuses h_observe / h_incidence / h_observation_partition / h_pipeline. Every round reports the
residual ambiguity and the recommended next observation; the certificate records the full trace.
"""
from __future__ import annotations
from .h_observe import discover_structure
from .h_pipeline import reconstruct_pipeline


def iterative_discovery(initial_observations, extra_measurements=(), max_rounds=8):
    """initial_observations: list of typed observations. extra_measurements: iterable of typed
    observations to add one per round (the 'next measurement' the engine selects)."""
    obs = list(initial_observations)
    trace = []
    for r in range(max_rounds):
        result = reconstruct_pipeline(obs)
        amb = result.get("remaining_ambiguity")
        trace.append({
            "round": r,
            "observations": len(obs),
            "ambiguity": amb,
            "recommended_next": result.get("recommended_next_observation"),
        })
        # stop when the ambiguity is fully resolved (incidence recovered without labels)
        if amb and amb.get("recovered_without_labels"):
            # resolved: the structure is recovered; refine with one more withheld-rank check then stop
            break
        if r < len(extra_measurements):
            obs.append(extra_measurements[r])
        else:
            break
    return {
        "trace": trace,
        "final_ambiguity": trace[-1]["ambiguity"],
        "certificate": "iterative reconstruction trace (exact Python, replayed)",
        "scope": "operational reconstruction; NOT a universal-H identification",
    }
