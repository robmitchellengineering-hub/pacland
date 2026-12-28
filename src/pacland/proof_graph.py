"""Candidate dependency graph. Edges are reported, not kernel-certified."""
from __future__ import annotations

from collections import deque


def dependency_closure(nodes: dict[str, dict], roots: list[str]) -> dict:
    """Traverse exact declaration IDs; report unresolved edges and axiom claims.

    IDs must be environment-qualified by the exporter. Never join short names.
    Cycles terminate; missing dependencies remain explicit.
    """
    seen, missing, axioms, unknown_axioms = set(), set(), set(), set()
    queue = deque(roots)
    while queue:
        key = queue.popleft()
        if key in seen:
            continue
        seen.add(key)
        if key not in nodes:
            missing.add(key)
            continue
        node = nodes[key]
        deps = node.get("dependencies")
        if not isinstance(deps, list) or not all(isinstance(d, str) for d in deps):
            raise ValueError(f"invalid dependency export: {key}")
        queue.extend(deps)
        ax = node.get("axioms")
        if not isinstance(ax, list) or not all(isinstance(a, str) for a in ax):
            unknown_axioms.add(key)
        else:
            axioms.update(ax)
    return {"reachable": sorted(seen - missing), "missing": sorted(missing),
            "reported_axioms": sorted(axioms), "unknown_axioms": sorted(unknown_axioms),
            "verified": False}


def declaration_id(environment: str, qualified_name: str) -> str:
    """Length-prefixed identity prevents delimiter and short-name collisions."""
    if not environment or not qualified_name:
        raise ValueError("environment and qualified declaration required")
    return f"{len(environment)}:{environment}{qualified_name}"
