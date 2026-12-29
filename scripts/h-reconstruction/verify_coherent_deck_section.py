"""Exact replay of an integral S4 deck section and its tensor boundary."""
import hashlib
import json
from itertools import product, permutations
from pathlib import Path
import sys
import numpy as np
import sympy as sp

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "src"))
from pacland.h_marking_glue import binary_transport_boundary, select_mask

DOCS = ROOT / "docs/research"
DIR = DOCS / "prime-observations"


def check(ok, message):
    if not ok:
        raise ValueError(message)


def mul(a, b):
    # Check the exact worst-case integer bound before using int64 BLAS.
    bound = a.shape[1] * int(np.max(np.abs(a))) * int(np.max(np.abs(b)))
    check(bound < 2**63, "integer product overflow")
    return a @ b


def arr(m):
    return np.array(m, dtype=np.int64)


def pm(p, q):
    return tuple(p[i] for i in q)


def replay():
    old = json.loads((DIR / "marking-glue.json").read_text())
    for path, sha in old["source_blobs"].items():
        b = (DOCS / path).read_bytes()
        check(hashlib.sha1(f"blob {len(b)}\0".encode() + b).hexdigest() == sha,
              "changed source " + path)
    A = arr(json.loads((DOCS / "H-INFINITY-DECK-INTEGRAL-ACTIONS.json").read_text())["actions"])
    cert = json.loads((DIR / "coherent-deck-section.json").read_text())
    gs = {tuple(t["permutation"]): arr(t["matrix"]) for t in cert["generators"]}
    I = tuple(range(4))
    eye = np.eye(35, dtype=np.int64)
    check(set(gs) == {(1,0,2,3), (0,2,1,3), (0,1,3,2)}, "incorrect generators")
    section = {I: eye}
    todo = [I]
    for p in todo:
        for g, M in gs.items():
            q = pm(p, g)
            N = mul(section[p], M)
            if q in section:
                check(np.array_equal(N, section[q]), "inconsistent section")
            else:
                section[q] = N
                todo.append(q)
    check(set(section) == set(permutations(range(4))), "incomplete section")
    for p, q in product(section, repeat=2):
        check(np.array_equal(mul(section[p], section[q]), section[pm(p,q)]), "S4 law")
    for p, M in section.items():
        check(abs(sp.Matrix(M.tolist()).det()) == 1, "nonunimodular section")
        for g in range(16):
            check(np.array_equal(mul(M,A[g]),mul(A[select_mask(g,p)],M)), "deck intertwining")
    prev = {tuple(t["permutation"]): arr(t["matrix"]) for t in old["integral"]["transports"]}
    # Explicit corrections C_p = new_p old_p^-1 are in the integral centralizer.
    inv = {}
    for p, M in prev.items():
        n = sp.Matrix(M.tolist()).inv()
        check(all(x.is_Integer for x in n), "nonintegral inverse")
        inv[p] = arr(n.tolist())
        C = mul(section[p], inv[p])
        check(all(np.array_equal(mul(C,a),mul(a,C)) for a in A), "correction outside centralizer")
    failures = 0
    for p,q in product(prev,repeat=2):
        D = mul(mul(prev[p],prev[q]),inv[pm(p,q)])
        check(all(np.array_equal(mul(D,a),mul(a,D)) for a in A), "defect outside centralizer")
        failures += not np.array_equal(D,eye)
    check(failures==529,"old section negative control")
    check(len({mul(a,M).tobytes() for a,M in product(A,section.values())})==384,
          "semidirect product not faithful")
    boundary = binary_transport_boundary([dict(permutation=p,matrix=M.tolist()) for p,M in sorted(section.items())])
    check(sum(b["preserves_binary_stabilizer"] for b in boundary)==1 and
          boundary[0]["preserves_binary_stabilizer"], "binary boundary changed")
    deck_boundary = binary_transport_boundary([dict(permutation=[g],matrix=a.tolist()) for g,a in enumerate(A)])
    check(all(b["preserves_binary_stabilizer"] for b in deck_boundary),
          "deck subgroup fails stabilizer normalization")
    # The normalizer is a subgroup. Since every A_g normalizes, A_g P_p
    # normalizes iff P_p does. Thus exactly 16 of the 384 normalize.
    print(json.dumps(dict(stabilizer_normalizer_intersection_order=16, section_size=len(section),composition_checks=576,
        deck_checks=384, old_nontrivial_defects=failures, centralizer_corrections=24,
        semidirect_image_order=384, binary_stabilizer_boundary=boundary),sort_keys=True))
    print("PASS coherent integral deck section, separate binary stabilizer failure")


if __name__ == "__main__":
    replay()
