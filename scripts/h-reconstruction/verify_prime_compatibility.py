"""Independent direct-join replay of the exact obstruction certificates."""
import json
from itertools import combinations
from math import isqrt, gcd
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "src"))
from pacland.h_primes import compatibility as c, joint, run
from pacland.h_primes.twins import prime, project

ARCHIVE = ROOT / "docs/research/prime-observations/compatibility.json"


def check(ok, why):
    if not ok:
        raise ValueError(why)


def independent_box(primes, n):
    """Coordinate box, no sorted shapes or simultaneous sign assumption."""
    rows = set()
    for x in range(-isqrt(n), isqrt(n)+1):
        for y in range(-isqrt(n-x*x), isqrt(n-x*x)+1):
            if (x-y) % 2:
                continue
            z = isqrt(n-x*x-y*y)
            if z*z != n-x*x-y*y or (x-z) % 2:
                continue
            for zz in {z, -z}:
                v = (x, y, zz)
                row = tuple(project(v, p) for p in primes)
                if None not in row:
                    rows.add((row, c.primitive(v)))
    return {(row, u if next(x for x in u if x)>0 else tuple(-x for x in u))
            for row,u in rows}


def replay():
    ps = [p for p in range(3, 102, 2) if prime(p)]
    results = []
    for primes in zip(ps, ps[1:], ps[2:]):
        result = c.discover(primes)
        n = result["squared_norm"]
        check(len(c.direct_join(primes, n, 15)) == result["base_extra"], "base join mismatch")
        check(not c.direct_join(primes, n, result["selected_modulus"]), "discovered join failed")
        check(not c.direct_join(primes, n, 45), "mod-45 transfer failed")
        for entry in result["rejected"]:
            rejected = c.direct_join(primes, n, entry["modulus"])
            check(len(rejected)==entry["extra"] and entry["example"] in rejected,
                  "minimality counterexample did not replay")
        results.append(result)
    failures = [(r["primes"], r["base_extra"], r["selected_modulus"])
                for r in results if r["base_extra"]]
    check(failures == [([29,31,37],96,45), ([67,71,73],48,30), ([89,97,101],120,30)],
          "transfer controls changed")
    for r in results:
        if not r["base_extra"]:
            continue
        ps, n = r["primes"], r["squared_norm"]
        actual = set()
        for v in joint.directions(n):
            obs = tuple(project(v,p) for p in ps)
            if None not in obs:
                actual.add((obs,c.primitive(v)))
        check(actual == independent_box(ps,n), "independent coordinate box mismatch")
    # All pair-table information remains, but mutating the winning precision back
    # to the base must fail on each obstruction. Verify prime-power labels too.
    check(c.projective_label((1,1,1), 9) != c.projective_label((1,4,1), 9)
          and c.projective_label((1,1,1), 3) == c.projective_label((1,4,1), 3),
          "prime-power precision check")
    check(c.projective_label((2,3,5), 30) == c.projective_label((14,21,35), 30),
          "CRT label must work even with no single global unit coordinate")
    check(run("prime-compatibility", {"primes":[29,31,37]}) == results[8],
          "dispatcher mismatch")
    return results


if __name__ == "__main__":
    result = replay()
    if "--generate" in sys.argv:
        ARCHIVE.write_text(json.dumps(result, indent=2) + "\n")
    check(json.loads(json.dumps(result)) == json.loads(ARCHIVE.read_text()),
          "certificate archive mismatch")
    print("PASS prime compatibility: 23 windows, 3 obstructions, 45 closes all, minimal extensions replayed")
