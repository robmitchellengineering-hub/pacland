"""Validate proof receipt metadata; never substitute metadata for kernel replay."""
from __future__ import annotations

import hashlib
import re

STANDARD_AXIOMS = frozenset({"propext", "Classical.choice", "Quot.sound"})


def statement_hash(statement: str) -> str:
    return hashlib.sha256(statement.encode("utf-8")).hexdigest()


def receipt_deficits(receipt: dict) -> list[str]:
    """Return missing or invalid metadata. Empty does NOT mean proof verified."""
    deficits = []
    for key in ("repository", "module", "declaration", "lean_version",
                "statement", "license"):
        if not isinstance(receipt.get(key), str) or not receipt[key].strip():
            deficits.append(key)
    for key in ("commit", "mathlib_commit"):
        if not re.fullmatch(r"[0-9a-f]{40}", str(receipt.get(key, ""))):
            deficits.append(key)
    statement = receipt.get("statement")
    if not isinstance(statement, str) or receipt.get("statement_sha256") != statement_hash(statement):
        deficits.append("statement_sha256")
    axioms = receipt.get("axioms")
    if not isinstance(axioms, list) or any(
        not isinstance(a, str) or a not in STANDARD_AXIOMS for a in axioms
    ):
        deficits.append("axioms")
    for key in ("dependency_manifest_sha256", "replay_log_sha256"):
        if not re.fullmatch(r"[0-9a-f]{64}", str(receipt.get(key, ""))):
            deficits.append(key)
    return deficits


def assess_receipt(receipt: dict) -> dict:
    """Fail closed: a self-reported receipt is not independent replay."""
    deficits = receipt_deficits(receipt)
    return {"status": "metadata_incomplete" if deficits else "awaiting_replay",
            "deficits": deficits, "tier": 3, "verified": False}


def record_receipt(receipt: dict) -> dict:
    """Store a candidate receipt separately from established properties.

    Content-addressed identity preserves competing statements and revisions.
    No caller-provided verification flag can promote this record.
    """
    import json
    from pacland import registry

    result = assess_receipt(receipt)
    canonical = json.dumps(receipt, sort_keys=True, separators=(",", ":"),
                           ensure_ascii=False, allow_nan=False)
    receipt_id = "lean-receipt:" + statement_hash(canonical)
    registry.add(registry.Entry(
        id=receipt_id, kind="evidence",
        payload={"receipt": json.loads(canonical), **result},
        provenance={"produced_by": "external", "method": "lean-receipt-metadata"}))
    return {"id": receipt_id, **result}
