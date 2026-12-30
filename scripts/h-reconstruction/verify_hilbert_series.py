#!/usr/bin/env python3
"""Replay: H∞ binary Hilbert series (proof-spine target 10), exact algebraic arithmetic."""
import sympy as sp
from sympy import sqrt, mobius, divisors

alpha = 3 + 2 * sqrt(2)
beta = 3 - 2 * sqrt(2)

def l_n(n):
    return sp.simplify(sum(mobius(d) * (1 + alpha**(n//d) + beta**(n//d)) for d in divisors(n)) / n)

b = {2: sp.simplify(l_n(2) + 7)}
for n in range(3, 9):
    b[n] = sp.simplify(l_n(n))
h = {1: 7}
for n in range(2, 9):
    h[n] = sp.simplify(sum(b[j] for j in range(2, n + 1)))

predicted = [7, 21, 85, 365, 1709, 8205, 40845, 207165]
actual = [int(h[n]) for n in range(1, 9)]
assert actual == predicted, (actual, predicted)
print("PASS Hilbert series: h1..h8 =", actual)
print("PASS b_n (n=2..8) =", [int(b[n]) for n in range(2, 9)])
