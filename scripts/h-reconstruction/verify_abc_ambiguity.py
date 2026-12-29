#!/usr/bin/env python3
"""Replay: the exact infinite-dihedral remaining-ambiguity count 2^(r-k)."""
import json, subprocess, sys
out = subprocess.run([sys.executable, "scripts/h-reconstruction/abc_observation_audit.py"],
                     capture_output=True, text=True, cwd=".").stdout.strip()
d = json.loads(out)
lifts = {int(k): v for k, v in d["lifts_mod_256"].items()}
r = 8  # mod 256 = 2^8
assert all(lifts[k] == 2**(r-k) for k in lifts), lifts
assert d["s3"][0] == 2316 and d["s3"][2] == 522, d["s3"]
assert d["quaternion"]["degenerate"] == 2, d["quaternion"]
print(f"PASS abc ambiguity: lifts_mod_256 {lifts} = 2^(8-k) (2^(r-k) for 2<=k<=r); s3 2316 valid / 522 detect w; quaternion 2 degenerate")
