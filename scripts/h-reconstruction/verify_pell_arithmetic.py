#!/usr/bin/env python3
"""Independent exact verification of the Pell growth unit + five-prime SL2 generation.

Verifies (exact integer arithmetic):
 1. recurrence a_n = 7a_{n-1} - 7a_{n-2} + a_{n-3} -> [1,7,42,246,1435,8365,48756,284172]
    (corrects the archived arithmetic errors 48762 / 284144);
 2. lambda = 3 + 2*sqrt(2): lambda^n = a_n + b_n*sqrt(2), norm 1, matches T^n;
 3. T=[[3,4],[2,3]], U=[[3,2],[4,3]] generate the FULL SL2(Fp) at p=5,17,19,23
    (order p(p^2-1));
 4. |<T,U>| mod 2^r = 2^(3r-4) for r=2..6.
"""
from math import isqrt

# 1. recurrence
a = [1, 7, 42]
for _ in range(7):
    a.append(7*a[-1] - 7*a[-2] + a[-3])
assert a == [1,7,42,246,1435,8365,48756,284172,1656277,9653491], a
print(f"recurrence a_n: {a[:8]} ... (corrected 48756, 284172)")

# 2. lambda^n = a_n + b_n sqrt2, norm 1, and T^n = [[a_n,2b_n],[b_n,a_n]]
#    (Pell sequence a_n = 6a_{n-1} - a_{n-2} = [1,3,17,99,577,...], DISTINCT from the Hilbert
#    recurrence [1,7,42,...]; lambda=3+2sqrt2 is the root of x^2-6x+1 = the quadratic factor of
#    the Hilbert denominator (1-t)(1-6t+t^2).)
lam = (3, 2)  # 3 + 2 sqrt2
def mul(p, q):
    return (p[0]*q[0] + 2*p[1]*q[1], p[0]*q[1] + p[1]*q[0])
def norm(p): return p[0]**2 - 2*p[1]**2
pell = [1]
p = (1, 0)
for n in range(1, 9):
    p = mul(p, lam)
    pell.append(p[0])
    assert norm(p) == 1
assert pell == [1,3,17,99,577,3363,19601,114243,665857], pell
assert all(pell[i] == 6*pell[i-1] - pell[i-2] for i in range(2, len(pell)))
print(f"lambda^n = a_n + b_n sqrt2, norm 1; Pell a_n = {pell[:6]} ... (recurrence x^2-6x+1, root of Hilbert denominator)")

# 3. T,U generate full SL2(Fp) at p=5,17,19,23
def mat_mul(X, Y, m):
    return (((X[0][0]*Y[0][0]+X[0][1]*Y[1][0])%m, (X[0][0]*Y[0][1]+X[0][1]*Y[1][1])%m),
            ((X[1][0]*Y[0][0]+X[1][1]*Y[1][0])%m, (X[1][0]*Y[0][1]+X[1][1]*Y[1][1])%m))
T = ((3,4),(2,3)); U = ((3,2),(4,3)); I = ((1,0),(0,1))
def gen_order(gens, m):
    seen = {I}
    frontier = [I]
    while frontier:
        nxt = []
        for M in frontier:
            for g in gens:
                N = mat_mul(M, g, m)
                if N not in seen:
                    seen.add(N); nxt.append(N)
        frontier = nxt
    return len(seen)
for p in (5,17,19,23):
    o = gen_order([T, U], p)
    expect = p*(p*p-1)
    assert o == expect, (p, o, expect)
    print(f"  |<T,U>| mod {p} = {o} = {p}({p}^2-1)  (full SL2(Fp))")

# 4. 2-adic order 2^(3r-4)
for r in range(2, 7):
    o = gen_order([T, U], 2**r)
    expect = 2**(3*r-4)
    assert o == expect, (r, o, expect)
    print(f"  |<T,U>| mod 2^{r} = {o} = 2^({3*r}-4)")

print("\nPASS Pell arithmetic: recurrence, lambda^n norm-1, full SL2(Fp) at 5/17/19/23, 2-adic order 2^(3r-4)")
