"""Shared H certificate store — every exact result loadable by name with provenance.

Both the H reconstruction modules and SEXTANT read certificates through this store
so they never diverge on the bytes. A certificate is a committed JSON file under
``docs/research/`` (``H-*.json``); each may carry a ``source`` field recording its
generating commit.
"""
from __future__ import annotations

import json
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[2]
_CERT_DIR = _ROOT / "docs/research"


def _slug(s: str) -> str:
    return s.lower().replace("_", "-").replace(" ", "-")


def _certs() -> dict[str, Path]:
    return {p.stem: p for p in sorted(_CERT_DIR.glob("H-*.json"))}


def list_certificates() -> list[str]:
    """Sorted stems of every committed H certificate."""
    return sorted(_certs())


def load(name: str) -> dict:
    """Load a certificate by exact stem, or by a slugged fragment.

    Returns ``{"name", "path", "source", "data"}`` on success, or ``{"error": ...}``.
    Ambiguous fragments return the candidate list rather than guessing.
    """
    certs = _certs()
    if name in certs:
        path = certs[name]
    else:
        s = _slug(name)
        matches = [k for k in certs if s in _slug(k)]
        if not matches:
            return {"error": f"unknown certificate '{name}'",
                    "known": sorted(certs)}
        if len(matches) > 1:
            return {"error": f"ambiguous certificate '{name}'",
                    "matches": sorted(matches)}
        path = certs[matches[0]]
    data = json.loads(path.read_text())
    return {"name": path.stem, "path": str(path.relative_to(_ROOT)),
            "source": data.get("source"), "data": data}
