"""384-state marking decoder (callable): the S4-invariant square/commutator signature.

Wraps marking_obstruction.operational(g, d): over the 16 deck fibres (8 elements each), the
commutator/square signature is S4-invariant across the six deck pairs. This is the marking-subgroup
(order 384) obstruction — how much of the marking is forced by the deck action vs residual.
"""
from __future__ import annotations
import json, sys
from pathlib import Path

_SCR = Path(__file__).resolve().parents[2] / "scripts" / "h-reconstruction"
_DECK = _SCR / "results" / "deck-prime-bridge"
_CL2 = _SCR / "results" / "class2-quotient"


def _load(index=0):
    gs = json.loads((_CL2 / "PACLAND-recovered-presentations.json").read_text())
    ds = json.loads((_CL2 / "PACLAND-group-ring-filter.json").read_text())
    g = next(x for x in gs if x["index"] == index)
    d = next(x for x in ds if x["index"] == index)
    return g, d


def marking_signature(index=0):
    """The operational S4-invariant marking signature for presentation `index`."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("marking_obstruction", _DECK / "marking_obstruction.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    g, d = _load(index)
    return {"index": index, "signature": mod.operational(g, d),
            "scope": "S4-invariant marking signature over the deck fibres; NOT a universal-H identification"}
