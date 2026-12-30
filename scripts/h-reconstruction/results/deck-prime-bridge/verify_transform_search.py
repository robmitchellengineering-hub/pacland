#!/usr/bin/env python3
"""Replay: automatic transform search recovers each planted nonlinear relation under its own transform."""
import math, random, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "src"))
from pacland.h_circuits import transform_search

random.seed(11)
base = {f"T{i}": float(1000 + 200*i + random.uniform(-20, 20)) for i in range(10)}
base["T2"] = base["T0"]*base["T1"]/base["T3"]            # multiplicative (4-term)
base["T6"] = math.sqrt(base["T4"]**2 + base["T5"]**2)    # sum-of-squares (3-term)
base["T9"] = 1/(1/base["T7"] + 1/base["T8"])             # reciprocal (3-term)
examples = []
for k in range(6):
    s = random.uniform(0.5, 2.0)
    examples.append({t: f"{base[t]*s*(1+random.uniform(-0.0005,0.0005)):.4f}(1)" for t in base})

res = transform_search(examples)
checks = [("log", ["T0","T1","T2","T3"], 4),
          ("square", ["T4","T5","T6"], 3),
          ("reciprocal", ["T7","T8","T9"], 3)]
for tname, target, arity in checks:
    found = any(set(r["coefficients"]) == set(target) and len(r["coefficients"]) == arity
                for r in res[tname]["rules"])
    assert found, f"{tname} failed to recover {target}"
    print(f"PASS {tname} recovers {sorted(target)}")
print("PASS transform search: multiplicative/sum-of-squares/reciprocal each under its own transform")
