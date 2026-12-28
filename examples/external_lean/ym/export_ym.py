#!/usr/bin/env python3
"""Run the independent OpenAI YM exporter and emit a proof_import manifest.

Usage:
    PYTHONPATH=src python3 examples/external_lean/ym/export_ym.py \
        /Users/mac/Documents/ym-openai/submissions/openai-20261028/submission [--out manifest.json]

This is the REAL exporter path (Lean 4.32 environment API), not a regex scan. It
copies ExportDecl.lean into the submission, runs `lake env lean ExportDecl.lean`,
parses the EXPORT_ lines, and emits a manifest JSON accepted by
`pacland.proof_import.import_manifest`.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path


def run_exporter(submission: Path) -> str:
    exporter_src = Path(__file__).resolve().parent / "ExportDecl.lean"
    target = submission / "ExportDecl.lean"
    target.write_text(exporter_src.read_text())
    env = dict(**__import__("os").environ)
    env["PATH"] = env.get("PATH", "") + ":" + str(Path.home() / ".elan" / "bin")
    proc = subprocess.run(
        ["lake", "env", "lean", "ExportDecl.lean"],
        cwd=submission, capture_output=True, text=True, env=env, timeout=1800,
    )
    if proc.returncode != 0:
        raise RuntimeError(
            f"exporter failed (exit {proc.returncode}):\n{proc.stderr[-2000:]}"
        )
    return proc.stderr + "\n" + proc.stdout  # logInfo goes to stderr


def parse(lines: str) -> list[dict]:
    decls: dict[str, dict] = {}
    for line in lines.splitlines():
        m = re.match(r"EXPORT_(\w+) (.+)$", line.strip())
        if not m:
            continue
        kind, rest = m.group(1), m.group(2)
        if kind == "NAME":
            decls[rest] = {"name": rest, "dependencies": [], "axioms": []}
        elif kind == "TYPE":
            decls[list(decls)[-1]]["statement"] = rest
        elif kind == "DEPS":
            decls[list(decls)[-1]]["dependencies"] = json.loads(rest)
        elif kind == "AXIOMS":
            decls[list(decls)[-1]]["axioms"] = json.loads(rest)
    return list(decls.values())


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("submission", type=Path)
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--repository", default="github.com/yang-mills-group/OpenAI-YM-20261028")
    ap.add_argument("--mathlib-commit", default="81a5d257c8e410db227a6665ed08f64fea08e997")
    ap.add_argument("--lean-version", default="4.32.0")
    args = ap.parse_args()

    sub = args.submission
    # git commit
    commit = subprocess.run(
        ["git", "rev-parse", "HEAD"], cwd=sub, capture_output=True, text=True
    ).stdout.strip()[:40]

    raw = run_exporter(sub)
    decls = parse(raw)
    manifest = {
        "schema": 1,
        "environment": {
            "repository": args.repository,
            "commit": commit,
            "mathlib_commit": args.mathlib_commit,
            "lean_version": args.lean_version,
            "toolchain": f"leanprover/lean4:v{args.lean_version}",
        },
        "roots": ["YangMills.jointExistence", "YangMills.constructed"],
        "declarations": decls,
    }
    out = args.out or Path("ym_manifest.json")
    out.write_text(json.dumps(manifest, indent=2))
    print(f"wrote {out} ({len(decls)} declarations)")
    for d in decls:
        print(f"  {d['name']}: deps={len(d.get('dependencies', []))} axioms={d.get('axioms')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
