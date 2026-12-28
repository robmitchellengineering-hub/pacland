"""Tensor stabiliser reconstruction engine — the H cubic-tensor stabiliser Lie algebra.

Reads the authoritative certificates (docs/research/H-INFINITY-*.json) and exposes exact rational
Lie-algebra operations: stabiliser basis, structure/grading, derived and lower central series,
centres, semidirect decomposition. General-purpose: any tensor's stabiliser certificate with the
same schema is loadable, not only the H result.

Boundary: the 198-dimensional algebra is the stabiliser of H's cubic observation, NOT an
identification of H; Lie-algebra splitting is NOT the full algebraic group or its components.
"""
from __future__ import annotations
import json
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[2]
_DOCS = _ROOT / "docs" / "research"

_CERTS = {
    "stabilizer": "H-INFINITY-DECK-UNRESTRICTED-STABILIZER.json",
    "lcs": "H-INFINITY-NILPOTENT-LOWER-CENTRAL-EXACT.json",
    "centers": "H-INFINITY-STABILIZER-CENTERS-EXACT.json",
    "split": "H-INFINITY-FIVE-DIRECTION-SPLIT.json",
    "torus": "H-INFINITY-STABILIZER-DIAGONAL-TORUS.json",
    "derived_rank": "H-INFINITY-DERIVED-RANK-CORRECTION.json",
    "cartan": "H-INFINITY-CARTAN-SOLVABILITY-EXACT.json",
}


def _load(name: str) -> dict:
    p = _DOCS / _CERTS[name]
    if not p.exists():
        raise FileNotFoundError(f"certificate {_CERTS[name]} not found")
    return json.loads(p.read_text())


def stabilizer_dimension() -> dict:
    d = _load("stabilizer")
    errors = sum(g.get("errors", 0) for g in d.get("data", d.get("groups", []))) if isinstance(d, dict) else 0
    return {"dimension": d["dimension"], "errors": errors,
            "scope": "stabiliser of the cubic observation, not an identification of H"}


def lower_central_series() -> dict:
    d = _load("lcs")
    dims = d["dimensions"]
    graded = [dims[i] - dims[i + 1] for i in range(len(dims) - 1)]
    return {"series": dims, "graded_dimensions": graded,
            "nilpotency_class": len(dims) - 1, "checks": d["checks"]}


def centres() -> dict:
    d = _load("centers")
    return {"nilpotent_centre": d["totalN"], "full_centre": d["totalG"]}


def semidirect_decomposition() -> dict:
    d = _load("split")
    stab_dim = stabilizer_dimension()["dimension"]       # 198
    nilp = _load("derived_rank")["total"]                # 193 (derived nilpotent ideal)
    return {"decomposition": f"n_{nilp} ⋊ Q^{stab_dim - nilp}",
            "nilpotent_ideal_dim": nilp,
            "abelian_quotient_dim": stab_dim - nilp,
            "complement_gram_det": d["det"],
            "generator": d["generator"]}


def derived_rank() -> dict:
    d = _load("derived_rank")
    return {"p": d["p"], "ranks": d["ranks"], "total": d["total"], "previous_bug": d.get("previousBug")}


def cartan_solvability() -> dict:
    d = _load("cartan")
    return {k: d[k] for k in d if k in ("checks", "failures", "trace_identities", "errors")}


def summary() -> dict:
    return {
        "stabilizer": stabilizer_dimension(),
        "lower_central_series": lower_central_series(),
        "centres": centres(),
        "decomposition": semidirect_decomposition(),
        "derived_rank": derived_rank(),
        "boundary": "stabiliser of the cubic observation; not an identification of H; Lie splitting ≠ full group",
    }
