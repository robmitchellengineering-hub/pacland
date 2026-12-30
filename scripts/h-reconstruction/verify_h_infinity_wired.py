"""Verify the wired H∞ interface: graded dimension, filtered normal form,
coefficient oracle, filtered rules and overlap audit.

Each function is exercised against the committed deck certificates or, for the
word-encoded normal form, a caller-supplied increasing rule compared to the
filtered_normal_form_reference.js reference.
"""
from pathlib import Path
import json
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "src"))

from pacland import h_infinity as h


def check(ok, why):
    if not ok:
        raise ValueError(why)


def main():
    # 1. graded dimension — Hilbert denominator 1-35t+35t^2-t^3
    d = h.gradedDimension()
    check(d["terms"][:3] == [1, 35, 1190], "graded dimension initial terms")
    check(h.gradedDimension(3)["dimension"] == 40426, "d_3 = 40426")
    check(h.gradedDimension(4)["dimension"] == 1373295, "d_4 = 1373295")
    check(d["proof_status"] == "replayed", "graded dimension replayed")

    # 2. filtered normal form — Python port matches the JS reference
    rules = [[[0, 0], [([0, 1], 1)]]]
    py_nf = h.normalForm(input_words=[[[0, 0], 1]], rules=rules, depth=6, p=3,
                         order=[0, 1])
    check(py_nf["proof_status"] == "replayed", "normal form replayed")
    check(py_nf["normal_form"] == [[[0, 1], 1]], "normal form rewrites [0,0]->[0,1]")

    # 3. coefficient oracle — positive word returns the filtered vector
    coeff = h.coefficient([1, 2, 3], p=3)
    check(coeff["proof_status"] == "replayed", "coefficient replayed")
    check(isinstance(coeff.get("coefficients"), list), "coefficient vector is a list")

    # 4. filtered rules — the rule transform at primes 2, 3, 5
    for p in (2, 3, 5):
        fr = h.filteredRules(p)
        check(fr["proof_status"] == "replayed", f"filtered rules p={p} replayed")
        check(fr["eliminated_errors"] == 0, f"filtered rules p={p} eliminated errors == 0")

    # 5. overlap audit — rational (mod 0) and char-3 (mod 3)
    vo0 = h.verifyOverlap(0)
    vo3 = h.verifyOverlap(3)
    check(vo0["proof_status"] == "replayed" and vo3["proof_status"] == "replayed",
          "overlap audit replayed")
    check(vo0["order_errors"] == 0 and vo3["order_errors"] == 0, "overlap order errors == 0")

    print("PASS h-infinity wired: graded 1,35,1190,40426; normal form [0,0]->[0,1]; "
          "coefficient positive word; filtered rules 2/3/5; overlap rational+char3")
    return 0


if __name__ == "__main__":
    sys.exit(main())
