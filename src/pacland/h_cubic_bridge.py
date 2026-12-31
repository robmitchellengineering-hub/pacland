"""The normalizer = cubic-stabilizer bridge, as an importable module.

Module form of scripts/h-reconstruction/verify_cubic_normalizer_bridge_dec31.py.
On the actual marked binary cubic t and the 210-dim stabilizer S it verifies
S = LieStab(t) and dim(Λ³V*)^S = 1, hence N_GL(35,F2)(S) = Stab_GL(35,F2)(t).
Binary (mod 2) only; no integral lift claim.
"""
from __future__ import annotations

import itertools
import json
import time
from pathlib import Path

_D = Path(__file__).resolve().parents[2] / "docs" / "research"


def _read(p):
    return json.loads((_D / p).read_text())


def _bits(x):
    while x:
        b = x & -x
        yield b.bit_length() - 1
        x ^= b


def _comb(vs, x):
    z = 0
    for i in _bits(x):
        z ^= vs[i]
    return z


def _pack(v):
    return sum((int(x) & 1) << i for i, x in enumerate(v))


def _rows(x):
    return [(x >> (35 * i)) & ((1 << 35) - 1) for i in range(35)]


def _flat(a):
    return sum(x << (35 * i) for i, x in enumerate(a))


def _cols(P):
    return [sum((r >> i & 1) << j for j, r in enumerate(P)) for i in range(35)]


def _mul(a, b):
    return [_comb(b, r) for r in a]


def _rank(vs):
    p = {}
    for x in vs:
        while x:
            i = x.bit_length() - 1
            if i in p:
                x ^= p[i]
            else:
                p[i] = x
                break
    return len(p)


def _check(x, m):
    if not x:
        raise ValueError(m)


def run(direct: bool = False) -> dict:
    """Verify the bridge and return the exact measurements."""
    start = time.perf_counter()
    triples = list(itertools.combinations(range(35), 3))
    N = len(triples)
    idx = {p: i for i, p in enumerate(triples)}
    raw = _read("H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json")["tensor"]
    canonical = {}
    for key, v in raw:
        p = tuple(map(int, key.split(",")))
        _check(len(set(p)) == 3, "repeated tensor index")
        sign = (-1) ** (sum(p[a] > p[b] for a in range(3) for b in range(a + 1, 3)) % 2)
        k = tuple(sorted(p))
        z = sign * v
        _check(k not in canonical or canonical[k] == z, "alternation")
        canonical[k] = z
    tensor = sum(1 << idx[k] for k, v in canonical.items() if v & 1)
    _check(tensor != 0, "zero tensor")
    T = [[0] * 35 for _ in range(35)]
    B = [[[0] * 35 for _ in range(35)] for _ in range(35)]
    for k, v in idx.items():
        for i, j, l in itertools.permutations(k):
            B[i][j][l] = 1 << v
            if tensor >> v & 1:
                T[i][j] |= 1 << l
    data = _read("H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json")
    S = [_pack(v) for v in data["basis"]]
    eq = []
    for i, j, k in triples:
        r = (sum(1 << (35 * a + i) for a in _bits(T[j][k]))
             ^ sum(1 << (35 * a + j) for a in _bits(T[i][k]))
             ^ sum(1 << (35 * a + k) for a in _bits(T[i][j])))
        eq.append(r)
    _check(_rank(eq) == 1015 and _rank(S) == 210, "Lie dimension")
    _check(not any((x & r).bit_count() & 1 for x in S for r in eq), "Lie mismatch")
    piv = {}
    count = 0
    for count, X in enumerate(sorted(S, key=int.bit_count), 1):
        C = [[j for j in range(35) if X >> (35 * j + i) & 1] for i in range(35)]
        for i, j, k in triples:
            r = 0
            for a in C[i]:
                r ^= B[a][j][k]
            for a in C[j]:
                r ^= B[i][a][k]
            for a in C[k]:
                r ^= B[i][j][a]
            _check(not (r & tensor).bit_count() & 1, "fixed tensor mismatch")
            while r:
                j = r.bit_length() - 1
                if j in piv:
                    r ^= piv[j]
                else:
                    piv[j] = r
                    break
        if len(piv) == N - 1:
            break
    _check(len(piv) == N - 1, "fixed space not certified one-dimensional")
    result = dict(
        cube_nonzero_terms=tensor.bit_count(), cube_dimension=N,
        lie_dimension=210, lie_equation_rank=1015, fixed_space_rank=len(piv),
        fixed_space_dimension=N - len(piv), basis_maps_used_for_rank=count,
        seconds=round(time.perf_counter() - start, 3),
    )
    I = [1 << i for i in range(35)]

    def test(P):
        _check(_mul(P, P) == I, "not involution")
        C = _cols(P)
        for i in range(35):
            v = [_comb([T[a][b] for a in range(35)], C[i]) for b in range(35)]
            for j in range(i + 1, 35):
                if _comb(v, C[j]) != _comb(P, T[i][j]):
                    return False
        return True

    deck = [list(map(_pack, a)) for a in _read("H-INFINITY-DECK-INTEGRAL-ACTIONS.json")["actions"]]
    _check(len(deck) == 16 and all(test(P) for P in deck), "deck tensor control")
    co = _read("H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json")
    Ps = co["verifiedWitness"]["generators"]
    Qs = co["verifiedWitness"]["quotient_columns"]
    qmask = [sum((int(v) & 1) << f for v, f in zip(row, data["free"])) for row in data["Q"]]

    def qvec(x):
        return sum(((r & x).bit_count() & 1) << i for i, r in enumerate(qmask))

    for P, Q in zip(Ps, Qs):
        _check(test(P), "witness cube")
        for a in S:
            y = _flat(_mul(_mul(P, _rows(a)), P))
            c = sum(((y >> f) & 1) << i for i, f in enumerate(data["free"]))
            _check(_comb(S, c) == y and qvec(y) == _comb(Q, qvec(a)), "witness S/Q")
    result.update(dict(
        deck_cubic_checks=16, witness_cubic_checks=len(Ps),
        direct_S_Q_checks=len(Ps) * len(S),
        inherited_coherent_sections=co["ambient"]["coherent_triples"],
        scope="binary cube only; inherited complete family and coherence certificate",
    ))
    if direct:
        direct_results = []
        for g in _read("H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json"):
            passed = total = 0
            for b in g["branches"]:
                e = b["exhaustion"]
                O = int(e["affine_origin"])
                F = list(map(int, e["affine_basis"]))
                for a in e["actions"]:
                    for m in a["masks"]:
                        total += 1
                        passed += int(test(_rows(O ^ _comb(F, m))))
            _check(total == passed == 2048, "candidate cubic")
            direct_results.append(dict(permutation=g["p"], candidates=total, passed=passed))
        result["direct_candidate_checks"] = direct_results
    return result
