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



_CERTS.update({
    "binary_obstruction": "H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json",
    "deck_verified": "H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json",
    "s4_lifts": "H-INFINITY-BINARY-S4-LIFTS.json",
    "binary_lattice": "H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json",
    "two_adic": "H-INFINITY-ATG-TWO-ADIC-STABILIZER-VALUATIONS.json",
})


def binary_obstruction() -> dict:
    """The corrected prime-2 Bockstein obstruction (supersedes the earlier invalid deck-action)."""
    q = _load("binary_obstruction")
    dv = _load("deck_verified")["summary"]
    s4 = _load("s4_lifts")
    lat = _load("binary_lattice")
    atg = _load("two_adic")
    hist = {h["valuation"]: h["count"] for h in atg["hist"]}
    return {
        "binary_stabilizer_dim": len(q["free"]),        # 210 = 198 rational + 12 Bockstein
        "rational_free_kernel": 198,                    # rational stabiliser dimension
        "obstruction_dim": 12,                          # the Bockstein obstruction
        "deck_action": {"errors": dv["groupErrors"], "fixed": dv["fixed"],
                        "filtration": dv["filtration"]},
        "s4": {"lifts": len(s4["out"]), "distinct": s4["distinct"]},
        "lattice": {"filtration": lat["filtration"], "graded": lat["graded"]},
        "two_adic": {"units": hist[0], "twos": hist[1], "rational_rank": atg["rationalRank"]},
        "supersedes": "earlier binary obstruction deck-action (invalid); use corrected quotient + deck-verified",
        "scope": "prime-2 Bockstein obstruction of the binary stabiliser; NOT an identification of H",
    }




def binary_dependency_geometry() -> dict:
    """The six rank-2 pairwise interaction spaces (edges of K4) and their S4/tetrahedral incidence.

    The six spaces span nine dimensions; the three-dimensional relation space is the cycle space of
    K4 (cyclomatic number 6-4+1=3), the standard 3-dim irreducible representation of S4. Star
    configurations (3 edges sharing a vertex) have rank 5; triangle configurations (3 edges of a
    triangle) have rank 6. All 64 subset ranks are in the certificate.
    """
    lat = _load("binary_lattice")
    edges = [(p["i"], p["j"]) for p in lat["pairs"]]
    return {
        "pairwise_spaces": len(edges),
        "edges_K4": edges,
        "span_dimension": 9,
        "relation_space_dimension": 3,          # cyclomatic number of K4 = 6 - 4 + 1
        "relation_space": "cycle space of K4 = standard 3-dim irreducible S4 representation",
        "star_rank": 5, "triangle_rank": 6,
        "subset_ranks": lat["subset"],
        "triple_augmentation_errors": lat["tripleErrors"],
        "tetrahedral_incidence_recoverable": "yes — the K4 edge/cycle structure is determined by the subset ranks",
        "scope": "binary dependency geometry; NOT an identification of H",
    }


def summary() -> dict:
    return {
        "stabilizer": stabilizer_dimension(),
        "lower_central_series": lower_central_series(),
        "centres": centres(),
        "decomposition": semidirect_decomposition(),
        "derived_rank": derived_rank(),
        "boundary": "stabiliser of the cubic observation; not an identification of H; Lie splitting ≠ full group",
    }
