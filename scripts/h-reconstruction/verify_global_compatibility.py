"""Independent replay of the general global-compatibility measurement selector.

The prime-conic selectors are replayed by ``verify_prime_compatibility.py`` and
``verify_prime_higher.py``. This verifier exercises ``h_global_compatibility``
on INDEPENDENT integral observations — arbitrary primitive vectors in Z^3 and
Z^4 (not the marked conic shell) — and checks the exact Smith /
second-determinantal-divisor criterion end to end, the arbitrary-dimension
2x2-minor generalisation, and malformed-input controls.
"""
from collections import defaultdict
from math import gcd
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "src"))

from pacland.h_global_compatibility import discover_measurement, joined_rows
from pacland.h_primes.compatibility import primitive, projective_label, cross, minors
from pacland.h_primes.higher_compatibility import witness_divisors


def surviving_false(lifts, coordinate_moduli, scopes, modulus):
    """Direct replay: a false tuple survives iff some witness matrix has a
    second determinantal divisor divisible by ``modulus``."""
    fibres = {s: defaultdict(set) for s in scopes}
    genuine = set()
    for v in lifts:
        v = primitive(v)
        row = tuple(projective_label(v, m) for m in coordinate_moduli)
        genuine.add(row)
        for s in scopes:
            fibres[s][tuple(row[i] for i in s)].add(v)
    realisable = joined_rows(fibres, scopes, len(coordinate_moduli))
    out = []
    for r in sorted({r for r in realisable if r not in genuine}):
        ds = witness_divisors([fibres[s][tuple(r[i] for i in s)] for s in scopes],
                              modulus)
        if ds:
            out.append(r)
    return out


def model_3d():
    # CRT triangle: u == v (mod 2), u == w (mod 3), v == w (mod 5), but no lift
    # realises the full triple (the CRT solution (1,12,0) is deliberately absent),
    # so the joined triple is a guaranteed false tuple.
    lifts = [(1, 0, 0), (1, 2, 0), (1, -3, 0)]
    return lifts, [2, 3, 5], [(0, 1), (0, 2), (1, 2)]


def model_4d():
    # Same triangle in dimension 4 with a shared mod-7 residue and an odd w so
    # that none of u, v, w realises the full quadruple (the CRT solution is
    # excluded): u==v (mod 2), u==w (mod 3), v==w (mod 5), u==v==w (mod 7).
    lifts = [(1, 0, 0, 0), (1, 56, 0, 0), (1, 21, 0, 0)]
    return lifts, [2, 3, 5, 7], [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]


def main():
    lifts3, mods3, scopes3 = model_3d()
    d3 = discover_measurement(lifts3, mods3, scopes3, base_modulus=1)
    assert d3["untagged_extra"] > 0, "3D model must contain false tuples"
    assert d3["chosen_extra"] == 0, "chosen modulus must close the 3D model"
    assert surviving_false(lifts3, mods3, scopes3, d3["chosen_modulus"]) == []
    for rej in d3["rejected"]:
        assert rej["extra"] > 0, "every rejected modulus must leave a survivor"

    lifts4, mods4, scopes4 = model_4d()
    d4 = discover_measurement(lifts4, mods4, scopes4, base_modulus=1)
    assert d4["untagged_extra"] > 0, "4D model must contain false tuples"
    assert d4["chosen_extra"] == 0, "chosen modulus must close the 4D model"
    assert surviving_false(lifts4, mods4, scopes4, d4["chosen_modulus"]) == []

    # arbitrary-dimension minors reduce to the 3d cross gcd (sign-invariant)
    u, v = (1, 2, 3), (4, 5, 6)
    assert gcd(*minors(u, v)) == gcd(*cross(u, v))

    # controls
    for bad_args, exc in [
        (dict(lifts=[], coordinate_moduli=mods3, scopes=scopes3), ValueError),
        (dict(lifts=lifts3, coordinate_moduli=mods3, scopes=[(0, 1)]), ValueError),
        (dict(lifts=lifts3, coordinate_moduli=[3, 1, 7], scopes=scopes3), ValueError),
        (dict(lifts=lifts3, coordinate_moduli=mods3, scopes=[(0, 3)]), ValueError),
    ]:
        try:
            discover_measurement(**bad_args)
            raise SystemExit("malformed input must fail")
        except exc:
            pass

    print(f"PASS global compatibility: 3D non-conic {d3['genuine']} genuine / "
          f"{d3['untagged_extra']} false -> mod {d3['chosen_modulus']}; "
          f"4D {d4['genuine']} genuine / {d4['untagged_extra']} false -> mod "
          f"{d4['chosen_modulus']}; minors==cross; controls")
    return 0


if __name__ == "__main__":
    sys.exit(main())
