"""Exact arithmetic regression. Run with PYTHONPATH=src and SymPy."""
from fractions import Fraction as Q
from itertools import combinations_with_replacement
from math import prod

import sympy as sp
from pacland.h_wilson_cancellation import (
    GATES, band_rule, cubic_su2, kill, moment, power, squared_gate,
)


def check(p, name):
    if not p:
        raise ArithmeticError(name)


def filters():
    z = squared_gate(5)
    naive = tuple(sum(power(z, k)[i] for k in range(6))/6 for i in range(2))
    check(naive == (Q(451, 9375), Q(-418, 9375)), "real counterexample")
    print("Six-step complex residual:", naive)
    factors = band_rule(128)
    used = set()
    for i, rule in enumerate(factors):
        check(all(w > 0 for _, w in rule) and moment(rule, 0) == 1, "weights")
        check(all(((x, -y), w) in rule and x*x+y*y == 1 for (x, y), w in rule),
              "inverse pairs")
        for m in (range(1, 4) if i == 0 else (i+3,)):
            check(moment(rule, m) == 0, f"mode {m}")
            if m > 3:
                used.add(kill(m)[0])
    check(used == set(GATES), "gate coverage")
    print("128 modes killed exactly, norms", sorted(used))


def ring():
    rule = cubic_su2()
    check(all(sum(a*a for a in u) == 1 and w > 0 for u, w in rule), "nodes")
    moments = {}
    for n in range(4):
        for key in combinations_with_replacement(range(4), n):
            x = sum(w * prod(u[i] for i in key) for u, w in rule)
            expected = 1 if n == 0 else Q(1, 4) if n == 2 and key[0] == key[1] else 0
            check(x == expected, f"Haar moment {key}")
            moments[key] = x

    # w(x,y)=2+x.y on S^3. Matrix insertion of f=1+x_0 on a site.
    def mat(i, j, extra=()):
        key = tuple(sorted(tuple(k-1 for k in (i, j) if k) + extra))
        return (2 if i == 0 else 1) * moments[key]

    T = sp.Matrix(5, 5, lambda i,j: mat(int(i),int(j)))
    A = T + sp.Matrix(5, 5, lambda i,j: mat(int(i),int(j),(0,)))
    check(T == sp.diag(2, *([sp.Rational(1, 4)]*4)), "transfer")
    L = 8
    Z = (T**L).trace()
    mean = (A*T**(L-1)).trace()/Z
    check(mean == 1 and Z == 2**L + 4*sp.Rational(1,4)**L, "normalization")
    swap = sp.zeros(25)
    for i in range(5):
        for j in range(5):
            swap[5*i+j,5*j+i] = 1
    U = sp.kronecker_product(T,T)
    B = sp.kronecker_product(A,T) - sp.kronecker_product(T,A)
    check(swap*B == -B*swap and swap*U == U*swap, "parities")
    P = [(sp.eye(25)+s*swap)/2 for s in (1,-1)]
    values = []
    for n in (1,2,3):
        cov = (A*T**(n-1)*A*T**(L-n-1)).trace()/Z - mean**2
        arcs = [sp.trace(p*B*U**(n-1)*r*B*U**(L-n-1))/(2*Z**2)
                for p in P for r in P]
        check(arcs[0] == arcs[3] == 0, "same-sector term")
        check(sum(arcs) == cov and cov > 0 and all(a > 0 for a in arcs[1:3]),
              "signed covariance")
        exact = (2**(L-n)*sp.Rational(1,4)**n + 2**n*sp.Rational(1,4)**(L-n))/(4*Z)
        check(exact == cov, "two oriented arcs")
        print("lag", n, "covariance", cov, "even/even and odd/odd", arcs[0], arcs[3])
        values.append(cov)
    print("64 SU(2) nodes,", len(moments), "Haar moments, Z =", Z)
    print("finite ring (D2/D1) =", (values[1]-values[2])/(values[0]-values[1]))
    # Spectral resolution of the three uncentered returns. The inserted A
    # already includes a transfer, so each empty arc loses one power of T.
    for q in (sp.Rational(1, 10), sp.Rational(1, 8)):
        bad, total, upper = 0, 0, 0
        for i in range(5):
            for j in range(5):
                w = A[i,j]*A[j,i]*T[j,j]**(L-4)/Z
                x, y = T[i,i], T[j,j]
                term = w*(y-x)*(x-q*y)
                total += term
                if q*y < x < y and w > 0:
                    bad += 1
                    upper += w*(1-q)**2*y**2/4
                else:
                    check(term <= 0, "wrong sign outside band")
        check(total == values[1]-values[2]-q*(values[0]-values[1]), "signed return")
        check(total <= upper and bad == int(bool(q < sp.Rational(1,8))), "band")
        print("q =", q, "positive pairs =", bad, "signed residual =", total)


if __name__ == "__main__":
    filters()
    ring()
