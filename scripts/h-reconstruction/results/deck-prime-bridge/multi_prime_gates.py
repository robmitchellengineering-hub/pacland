#!/usr/bin/env python3
"""Multi-prime golden gates — the 4q/8q quartic law for all four H primes."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "src"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from golden_gate_search import legendre, primes_upto, sqrt_minus_one
from pacland.h_gate import gate


def main():
    # the four golden gates: quartic modulus 4q (odd a) or 8q (even a)
    expected_modulus = {5: 20, 13: 52, 17: 136, 29: 116}
    ps = [p for p in primes_upto(800) if p > 5 and legendre(-1, p) == 1]
    for q, m in expected_modulus.items():
        classes = {}
        for p in ps:
            if p == q:
                continue
            r = gate(p, q)
            assert r["prediction"]["quartic_modulus"] == m, (q, r["prediction"])
            s = r["prediction"]["quartic_symbol"]
            res = p % m
            assert res not in classes or classes[res] == s, (q, p, res, s, classes[res])
            classes[res] = s
        print(f"PASS norm {q}: quartic symbol determined by p mod {m} ({len(classes)} residue classes, {len(ps)} primes)")
    # the norm-17 gate (4+i) is the even-a exceptional case: modulus 8q not 4q
    assert expected_modulus[17] == 8 * 17
    print("PASS norm 17 is the 2-adically exceptional gate (even a -> 8q)")


if __name__ == "__main__":
    main()
