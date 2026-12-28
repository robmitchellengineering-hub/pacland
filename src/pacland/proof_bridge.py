"""Cross-tower obligation inventory; no automatic equivalence or proof promotion."""
from __future__ import annotations

YM_OBLIGATIONS = (
    "gauge_group", "wilson_action", "interacting_measure",
    "scaling_trajectory", "continuum_subsequence", "physical_gap",
    "hilbert_transport", "vacuum_sector", "nontriviality", "final_quantifiers",
)


def compare_towers(source: dict, target: dict, proposals: dict) -> dict:
    """Check candidate endpoint references and expose missing bridge obligations.

    A linked declaration is not a proof of correspondence. Every proposed
    bridge remains pending independent verification and statement review.
    """
    rows = []
    for obligation in YM_OBLIGATIONS:
        proposal = proposals.get(obligation, {})
        left, right = proposal.get("source"), proposal.get("target")
        deficits = []
        if left not in source["nodes"]:
            deficits.append("source_declaration")
        if right not in target["nodes"]:
            deficits.append("target_declaration")
        if not proposal.get("bridge_declaration"):
            deficits.append("bridge_declaration")
        rows.append({"obligation": obligation, "source": left, "target": right,
                     "bridge_declaration": proposal.get("bridge_declaration"),
                     "deficits": deficits,
                     "status": "incomplete" if deficits else "awaiting_bridge_review"})
    return {"obligations": rows, "verified": False,
            "incomplete": sum(bool(row["deficits"]) for row in rows)}


def discriminate_bridges(candidates: dict, observed: dict) -> dict:
    """Rank discriminating probes using H's existing finite candidate engine.

    Inputs are explicitly supplied predictions and observations, not inferred
    mathematical equivalences. Survivors are hypotheses, never verified bridges.
    """
    from pacland.h_tools import run
    result = run("choose", {"candidates": candidates, "observed": observed})
    return {"analysis": result, "verified": False,
            "scope": "supplied finite candidate family"}


def solve_bridge_constraints(matrix: list, rhs: list, targets: dict,
                             probes: dict | None = None) -> dict:
    """Use exact rational H constraint solving for explicitly encoded relations."""
    from pacland.h_tools import run
    result = run("solve", {"M": matrix, "b": rhs, "targets": targets,
                           "probes": probes or {}})
    return {"analysis": result, "verified": False,
            "scope": "supplied rational linear model"}
