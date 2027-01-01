"""Positive prime-gate filters for real Wilson modes. All coefficients are rational.

Gate data from pacland.h_gate.GATES at 9e485f56, also usable on branches
without the arithmetic module. No finite-field order is used as a real angle.
"""
from fractions import Fraction as Q
from itertools import product

GATES = {5: (1, 2), 13: (3, 2), 17: (4, 1), 29: (5, 2)}
ONE = (Q(1), Q(0))


def mul(z, w):
    a, b = z
    c, d = w
    return (a*c-b*d, a*d+b*c)


def power(z, n):
    if n < 0:
        return power((z[0], -z[1]), -n)
    r = ONE
    while n:
        if n & 1:
            r = mul(r, z)
        n //= 2
        z = mul(z, z)
    return r


def squared_gate(q):
    a, b = GATES[q]
    return Q(a*a-b*b, q), Q(2*a*b, q)


def moment(rule, m):
    """Cosine coefficient for a symmetric rule, listed with both signs."""
    return sum(w * power(z, m)[0] for z, w in rule)


def pair(z, weight):
    return ((z, weight/2), ((z[0], -z[1]), weight/2))


def cubic_rule():
    """Eight points. Exact integration of modes -3 through 3 on a circle."""
    weights = {5: Q(375686125, 1073473536),
               13: Q(45026062783, 178637916160),
               17: Q(8080504447, 29800106160),
               29: Q(101544842779969614767, 800709511017842011904)}
    return tuple(node for q, w in weights.items()
                 for node in pair(power(squared_gate(q), 4 if q == 29 else 1), w))


def kill(m):
    """Return a gate norm, positive exponent and symmetric rule killing mode m."""
    if type(m) is not int or m < 1:
        raise ValueError("expected a positive frequency")
    bases = {q: power(squared_gate(q), m) for q in GATES}
    cursors = dict(bases)
    j = 1
    while True:
        c, q = min((z[0], q) for q, z in cursors.items())
        if c < 0:
            z = power(squared_gate(q), j)
            return q, j, ((ONE, -c/(1-c)),) + pair(z, 1/(1-c))
        j += 1
        cursors = {q: mul(z, bases[q]) for q, z in cursors.items()}


def band_rule(K):
    """Factored convolution. Keep the factors separate to avoid a 3^K list."""
    if type(K) is not int or K < 0:
        raise ValueError("expected a nonnegative degree")
    if K == 0:
        return ()
    return (cubic_rule(),) + tuple(kill(m)[2] for m in range(4, K+1))


def cubic_su2():
    """Two perpendicular circles, ordered product (a+bi)(c+dj)."""
    rule = cubic_rule()
    return tuple(((a*c, b*c, a*d, b*d), w*v)
                 for ((a, b), w), ((c, d), v) in product(rule, repeat=2))


def simulate_prime_filter():
    """Replay the real Fourier zeros without importing the SymPy ring test."""
    factors = band_rule(128)
    for i, rule in enumerate(factors):
        if any(w <= 0 or x*x+y*y != 1 or ((x, -y), w) not in rule
               for (x, y), w in rule) or moment(rule, 0) != 1:
            raise ArithmeticError("invalid gate weights or inverse pairing")
        for m in (range(1, 4) if i == 0 else (i+3,)):
            if moment(rule, m) != 0:
                raise ArithmeticError(f"nonzero Fourier response at mode {m}")
    return "128 positive frequencies and their negatives canceled exactly by four prime gates"

