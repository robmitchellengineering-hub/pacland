#!/usr/bin/env python3
"""Replay: the unified reconstruction pipeline (observe -> reconstruct -> ambiguity -> next)."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_pipeline import reconstruct_pipeline

lat = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json").read_text())
r = reconstruct_pipeline([{"type":"subset_ranks", "data": lat["subset"]}])
assert r["remaining_ambiguity"]["vertices_recovered"] == [0,1,2,3], r
assert r["remaining_ambiguity"]["recovered_without_labels"] is True
assert r["recommended_next_observation"] is not None
assert "NOT an identification of H" in r["scope"]
# reject malformed input
assert "error" in reconstruct_pipeline([])
print("PASS pipeline: observe -> reconstruct -> ambiguity -> next, provenance + honest scope, malformed rejected")
