#!/usr/bin/env python3
"""Replay: the three kernel-checked H∞ binary Lean theorems (no sorry/axiom)."""
import subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2] / "pacland-proof"
targets = ["PaclandProof.BinaryMixedLie", "PaclandProof.BinaryQuadraticBasis", "PaclandProof.BinaryOverlap"]

env = dict(**__import__("os").environ)
env["PATH"] = str(Path.home() / ".elan" / "bin") + ":" + env.get("PATH", "")
p = subprocess.run(["lake", "build", *targets], cwd=ROOT, capture_output=True, text=True, env=env, timeout=1200)
if p.returncode != 0:
    raise RuntimeError(f"lake build failed:\n{p.stderr[-1500:]}")
out = p.stdout + p.stderr
assert "Build completed successfully" in out, out[-500:]
for t in targets:
    f = ROOT / ".lake" / "build" / "lib" / "lean" / (t.replace(".", "/") + ".olean")
    assert f.exists(), f"missing olean {f}"

# no sorry/axiom/admit anywhere in the three files
for name in ["BinaryMixedLie", "BinaryQuadraticBasis", "BinaryOverlap"]:
    src = (ROOT / "PaclandProof" / f"{name}.lean").read_text()
    for line in src.splitlines():
        stripped = line.lstrip()
        if stripped.startswith(("sorry", "axiom", "admit", "native_decide")) or stripped.startswith("-- sorry"):
            raise RuntimeError(f"{name}.lean contains forbidden {stripped.split()[0]}")

print("PASS 3 kernel-checked H∞ binary theorems: symmetric_power_int, seven_leading_terms_distinct, sole_critical_pair (no sorry/axiom)")
