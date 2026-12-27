"""Exact polynomial checks for GOLDEN-GATE-MOD20.md and bounded regression."""
from pathlib import Path
import sys

from sympy import groebner, primerange, symbols

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "src"))
from pacland.h_gate import SYMBOL, UNITS, gate
from golden_gate_predictor import golden_gate


def check_identities():
    # Work over Z, with formal i and a primitive fifth root z.
    i,z = symbols("i z")
    ring = groebner([i**2+1, 1+z+z**2+z**3+z**4], i,z, domain="ZZ")

    def check(expression):
        if ring.reduce(expression.expand())[1] != 0:
            raise ArithmeticError(f"nonzero polynomial remainder for {expression}")

    a,b = z-z**4, z**2-z**3
    d = z+z**4-z**2-z**3
    t,u = a+i*b, a-i*b
    check(d**2-5)
    check(t*u+5)
    check(t**2+(1+2*i)*d)
    check(t**4-5*(-3+4*i))
    chi = {1:1, 2:i, 3:-i, 4:-1}
    if set(SYMBOL) != {1,3,7,9,11,13,17,19}:
        raise ArithmeticError("incomplete residue table")
    for residue,unit in SYMBOL.items():
        q = residue%5
        c = chi[q]
        e = 1 if residue%4 == 1 else -1
        frob = {z:z**q, i:e*i}
        check(d.xreplace(frob)-c**2*d)
        check(t.xreplace(frob)-(c**3*t if e==1 else c*u))
        x,y = UNITS[unit]
        check(x+y*i-(c if e==1 else -c**3))


def main():
    check_identities()
    count = 0
    for p in primerange(3,10001):
        if p == 5:
            continue
        result = gate(p)
        if p%4 == 1:
            # Independent split calculation by a modular eigenvalue ratio.
            if result["computed"]["order"] != golden_gate(p)[2]:
                raise ArithmeticError(f"order mismatch at {p}")
        count += 1
    if count != 1227:
        raise ArithmeticError("unexpected prime count")
    print("PASS cyclotomic identities, eight residue classes and 1227 prime checks through 10000")


if __name__ == "__main__":
    main()
