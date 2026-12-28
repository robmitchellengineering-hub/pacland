"""Projective orders of the golden gates. See GOLDEN-GATE-MOD20.md, MULTI-PRIME-GATES.md."""
from math import isqrt

UNITS = {"1": (1, 0), "-1": (-1, 0), "i": (0, 1), "-i": (0, -1)}

# The norm-5 quartic symbol by p mod 20 (kept for verify_gate_mod20.py and the proved law).
SYMBOL = {1: "1", 3: "-i", 7: "i", 9: "-1",
          11: "-1", 13: "-i", 17: "i", 19: "1"}

# The four H primes and their golden gates g = a+bi of norm q = a^2+b^2.
# Quartic modulus is 4q for odd a, 8q for even a (MULTI-PRIME-GATES.md).
GATES = {5: (1, 2), 13: (3, 2), 17: (4, 1), 29: (5, 2)}


def _power(pair, exponent, p):
    """Power in F_p[i] with i²=-1, also valid in the split product ring."""
    a, b = pair
    x, y = 1, 0
    while exponent:
        if exponent & 1:
            x, y = (x*a - y*b) % p, (x*b + y*a) % p
        a, b = (a*a - b*b) % p, (2*a*b) % p
        exponent >>= 1
    return x, y


def gate(p, q=5):
    """Separate the residue-only prediction from direct projective iteration.

    q selects the golden gate g=a+bi of norm q (default the norm-5 gate 1+2i).
    """
    if (type(p) is not int or not 3 <= p <= 1_000_000 or p == q
            or any(p % k == 0 for k in range(2, isqrt(p) + 1))):
        raise ValueError("expected an odd prime other than the norm, at most 1000000")
    if q not in GATES:
        raise ValueError(f"gate norm {q} not in the four H primes {sorted(GATES)}")
    a, b = GATES[q]
    split = p % 4 == 1
    n = p - 1 if split else p + 1
    modulus = (8 if a % 2 == 0 else 4) * q

    # eigenvalue ratio r = (a+bi)^2/q = (a^2-b^2 + 2abi)/q
    inv = pow((a*a + b*b) % p, -1, p)
    ratio = ((a*a - b*b) % p * inv % p, (2*a*b) % p * inv % p)
    actual = _power(ratio, n // 4, p)
    symbol = {(1, 0): "1", (p-1, 0): "-1", (0, 1): "i", (0, p-1): "-i"}[tuple(x % p for x in actual)]
    bound = n if symbol in ("i", "-i") else n // 2
    even = symbol == "1"
    prediction = dict(norm=q, gate=[a, b], quartic_modulus=modulus, residue=p % modulus,
                      quartic_symbol=symbol, fourth_power=even,
                      order_divides=n // 4 if even else bound,
                      defect_parity="even" if even else "odd")

    # Count the first scalar return of (a+bi)^k (tracking the ratio directly).
    x, y = 1, 0
    for k in range(1, n + 1):
        x, y = (a*x - b*y) % p, (b*x + a*y) % p
        if y == 0:
            break
    if y or not x or bound % k or (bound // k % 2 == 0) != even:
        raise ArithmeticError("projective order disagrees with the law")
    defect = bound // k

    # Higher-primary defect profile: for each prime t | N, test whether the
    # ratio r is a t-th power (r^(N/t) == 1  <=>  t | defect).
    def prime_divisors(m):
        qs, d = [], 2
        while d * d <= m:
            if m % d == 0:
                qs.append(d)
                while m % d == 0:
                    m //= d
            d += 1
        if m > 1:
            qs.append(m)
        return qs

    characters = {}
    for t in prime_divisors(n):
        if t == 2:
            continue
        u, v = _power(ratio, n // t, p)
        characters[t] = (u == 1 and v == 0)

    return dict(p=p, norm=q, gate=[a, b], residue=p % modulus,
                torus="split" if split else "nonsplit",
                torus_size=n, reference_order=bound, prediction=prediction,
                computed=dict(symbol_pair=list(actual), order=k,
                              squared_gate_order=k // 2 if k % 2 == 0 else k,
                              defect=defect, first_scalar=x,
                              defect_profile=characters),
                scope="fixed move a+bi, model calculation only")
