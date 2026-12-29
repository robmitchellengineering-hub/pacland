"""Exact obstruction to the archived Bockstein action and a corrected quotient section."""
from itertools import product, permutations
from pathlib import Path
import hashlib
import json
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / "docs/research"
DIR = DOCS / "prime-observations"
I = tuple(range(4))
SOURCES = {
    "H-INFINITY-DECK-INTEGRAL-ACTIONS.json": "ee5acdb250bf5822d31fc89c07579bbf93a56cfc",
    "H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json": "7643d3f1c5044f9503bfcbbe87e721d43afb7a80",
    "H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json": "11930338117ecc8492da33ad9fbf61b94e879920",
    "H-INFINITY-BINARY-S4-LIFTS.json": "2633bf24b5f1aa1c9df37178365c662b88ab81d8",
}


def check(ok, message):
    if not ok:
        raise ValueError(message)


def mat(a):
    return np.array(a, dtype=np.int64) % 2


def word(row):
    return int.from_bytes(np.packbits(row.astype(np.uint8), bitorder="little").tobytes(), "little")


def pivots(rows):
    result = {}
    for x in rows:
        while x:
            j = x.bit_length() - 1
            if j in result:
                x ^= result[j]
            else:
                result[j] = x
                break
    return result


def bits(x, n):
    return [(x >> i) & 1 for i in range(n)]


def basis(rows, n):
    return np.array([bits(x, n) for x in pivots(map(word, rows)).values()], dtype=np.int64).reshape(-1, n)


def null(rows, n):
    p = pivots(rows)
    out = []
    for j in range(n):
        if j in p:
            continue
        x = 1 << j
        for i in sorted(p):
            if (x & p[i]).bit_count() % 2:
                x ^= 1 << i
        out.append(bits(x, n))
    return np.array(out, dtype=np.int64).reshape(-1, n)


def equal(U, V):
    return len(U) == len(V) == len(basis(np.vstack((U, V)), 12))


def pm(p, q):
    return tuple(p[i] for i in q)


def mask(g, p):
    return sum(((g >> i) & 1) << p[i] for i in range(4))


def close(gens):
    eye = np.eye(12, dtype=np.int64)
    out = {I: eye}
    todo = [I]
    for p in todo:
        for g, M in gens.items():
            q = pm(p, g)
            X = out[p] @ M % 2
            if q in out:
                check(np.array_equal(out[q], X), "inconsistent quotient section")
            else:
                out[q] = X
                todo.append(q)
    check(set(out) == set(permutations(range(4))), "incomplete S4 section")
    return out


def replay():
    for name, sha in SOURCES.items():
        data = (DOCS / name).read_bytes()
        check(hashlib.sha1(f"blob {len(data)}\0".encode()+data).hexdigest() == sha, "source changed: " + name)
    A = mat(json.loads((DOCS / "H-INFINITY-DECK-INTEGRAL-ACTIONS.json").read_text())["actions"])
    q = json.loads((DOCS / "H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json").read_text())
    Q = mat(q["Q"])
    S = mat(q["basis"]).reshape(210,35,35)
    free = q["free"]
    SF = S.reshape(210,-1)
    check(np.array_equal(SF[:,free], np.eye(210,dtype=np.int64)), "wrong coordinate convention")
    check(len(basis(Q,210)) == 12, "Q not surjective")
    deck = {v["mask"]:mat(v["M"]) for v in json.loads((DOCS / "H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json").read_text())["results"]}
    olddata = json.loads((DOCS / "H-INFINITY-BINARY-S4-LIFTS.json").read_text())
    check("columns" in olddata["convention"], "old matrix orientation")
    old = {tuple(v["p"]):mat(v["M"]).T for v in olddata["out"]}
    constraints = {}
    for g in range(16):
        conjugates=(A[g]@S@A[g]%2).reshape(210,-1)
        C=conjugates[:,free]
        check(np.array_equal(C@SF%2,conjugates),"deck fails to preserve stabilizer")
        check(np.array_equal(Q@C.T%2,deck[g]@Q%2),"deck Q convention")
        constraints[g]=list(pivots(map(word,(C^np.eye(210,dtype=np.int64)).T)).values())
    groups = [frozenset([0])]
    seen = set(groups)
    for H in groups:
        for g in range(16):
            J = H | frozenset(h^g for h in H)
            if J not in seen:
                seen.add(J)
                groups.append(J)
    check(len(groups)==67,"subgroup census")
    fixed = {}
    for H in groups:
        N=null([r for g in H for r in constraints[g]],210)
        fixed[H]=basis(N@Q.T%2,12)
    check([len(fixed[frozenset([0,g])]) for g in range(16)] ==
          [12,7,7,4,7,4,4,4,7,4,4,4,4,4,4,4],"cyclic fixed image dimensions")
    def checks(P):
        check(all(np.array_equal(P[p]@P[q]%2,P[pm(p,q)]) for p,q in product(P,repeat=2)),
              "S4 law")
        check(all(np.array_equal(P[p]@deck[g]%2,deck[mask(g,p)]@P[p]%2)
                  for p,g in product(P,range(16))),"deck semidirect law")
    checks(old)
    cyclic = [frozenset([0,g]) for g in range(16)]
    failures = {p:[sorted(H) for H in cyclic if not equal(basis(fixed[H]@M.T%2,12),
                    fixed[frozenset(mask(g,p) for g in H)])] for p,M in old.items()}
    check({p for p,v in failures.items() if not v}=={I},"archived section boundary changed")
    # explicit obstruction for adjacent transposition swapping bit 0 and bit 1
    v=mat([0,1,1,0,0,0,0,1,1,0,1,0])
    w=mat([1,1,1,0,0,0,1,1,1,1,0,1])
    n=mat([1,0,0,0,1,0,0,0,1,0,1,1])
    check(len(basis(np.vstack((fixed[frozenset([0,1])],v)),12))==7,"source witness not fixed image")
    check(np.array_equal(old[(1,0,2,3)]@v%2,w),"wrong witness image")
    check(not np.any(fixed[frozenset([0,2])]@n%2) and int(n@w%2)==1,"wrong dual obstruction")
    cert=json.loads((DIR/"bockstein-fixed-section.json").read_text())
    gens={tuple(v["permutation"]):mat(v["matrix"]) for v in cert["generators"]}
    section=close(gens)
    checks(section)
    check(all(equal(basis(fixed[H]@M.T%2,12),fixed[frozenset(mask(g,p) for g in H)])
              for p,M in section.items() for H in groups),"corrected section fails projected fixed subgroup")
    order=len({(deck[g]@M%2).tobytes() for g,M in product(range(16),section.values())})
    check(order==384,"corrected semidirect image not faithful")
    print(json.dumps(dict(archived_nonidentity_obstructed=23,explicit_witness=v.tolist(),
        image=w.tolist(),annihilator=n.tolist(),deck_subgroups=len(groups),
        corrected_section_order=len(section),corrected_semidirect_order=order,
        fixed_subgroup_covariance_checks=24*len(groups)),sort_keys=True))
    print("PASS: archived prescribed action cannot lift; corrected quotient section passes fixed-subgroup tests")


if __name__ == "__main__":
    replay()
