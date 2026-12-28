"""Import reported declaration exports without granting proof status."""
from __future__ import annotations

import hashlib
import json
import re

from pacland.proof_graph import declaration_id, dependency_closure


def import_manifest(manifest: dict) -> dict:
    if manifest.get("schema") != 1:
        raise ValueError("unsupported manifest schema")
    env = manifest["environment"]
    for key in ("repository", "lean_version", "toolchain"):
        if not isinstance(env.get(key), str) or not env[key].strip():
            raise ValueError(f"missing environment {key}")
    for key in ("commit", "mathlib_commit"):
        if not re.fullmatch("[0-9a-f]{40}", str(env.get(key, ""))):
            raise ValueError(f"invalid environment {key}")
    fingerprint = hashlib.sha256(json.dumps(
        env, sort_keys=True, separators=(",", ":"), allow_nan=False
    ).encode()).hexdigest()
    nodes = {}
    for row in manifest["declarations"]:
        name = row["name"]
        if not isinstance(name, str) or not name.strip():
            raise ValueError("invalid declaration name")
        key = declaration_id(fingerprint, name)
        if key in nodes:
            raise ValueError(f"duplicate declaration: {name}")
        deps = row["dependencies"]
        if not isinstance(deps, list) or not all(isinstance(d, str) and d for d in deps):
            raise ValueError(f"invalid dependencies: {name}")
        statement = row["statement"]
        if not isinstance(statement, str) or not statement.strip():
            raise ValueError(f"missing statement: {name}")
        nodes[key] = {"name": name, "statement": statement,
                      "dependencies": [declaration_id(fingerprint, d) for d in deps],
                      "axioms": row.get("axioms")}
    roots = [declaration_id(fingerprint, name) for name in manifest["roots"]]
    return {"environment_id": fingerprint, "nodes": nodes, "roots": roots,
            "closure": dependency_closure(nodes, roots), "verified": False}
