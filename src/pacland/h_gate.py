"""Projective orders of the fixed norm-five move. See GOLDEN-GATE-MOD20.md."""
from math import isqrt

# The symbol is r^(N/4) in the basis 1,i, with r=(-3+4i)/5.
# For split primes either root of -1 can be used consistently on both sides.
SYMBOL = {1: "1", 3: "-i", 7: "i", 9: "-1",
          11: "-1", 13: "-i", 17: "i", 19: "1"}
UNITS = {"1": (1, 0), "-1": (-1, 0), "i": (0, 1), "-i": (0, -1)}


def _power(pair, exponent, p):
    """Power in F_p[i] with i²=-1, also valid in the split product ring."""
    a,b = pair
    x,y = 1,0
    while exponent:
        if exponent & 1:
            x,y = (x*a-y*b)%p, (x*b+y*a)%p
        a,b = (a*a-b*b)%p, (2*a*b)%p
        exponent >>= 1
    return x,y


def gate(p):
    """Separate the residue-only prediction from direct projective iteration."""
    if (type(p) is not int or not 3 <= p <= 1_000_000 or p == 5
            or any(p % k == 0 for k in range(2,isqrt(p)+1))):
        raise ValueError("expected an odd prime other than 5, at most 1000000")
    split = p%4 == 1
    n = p-1 if split else p+1
    symbol = SYMBOL[p%20]
    bound = n if symbol in ("i","-i") else n//2
    even = symbol == "1"
    prediction = dict(quartic_symbol=symbol, fourth_power=even,
                      order_divides=n//4 if even else bound,
                      defect_parity="even" if even else "odd")
    inv = pow(5,-1,p)
    actual = _power((-3*inv,4*inv),n//4,p)
    if actual != tuple(x%p for x in UNITS[symbol]):
        raise ArithmeticError("quartic prediction failed")

    # Count the first scalar return of (1+2i)^k without using the
    # predicted coset, quartic value, or a choice of square root.
    x,y = 1,0
    for k in range(1,n+1):
        x,y = (x-2*y)%p, (2*x+y)%p
        if y == 0:
            break
    if y or not x or bound%k or (bound//k%2 == 0) != even:
        raise ArithmeticError("projective order disagrees with the law")
    defect = bound // k

    # Higher-primary defect profile: for each prime q | N, test whether the
    # gate's ratio r is a q-th power (r^(N/q) == 1  <=>  q | defect).
    # The 2-primary part is the proved quartic law; q>2 is computed, not a law.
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
    for q in prime_divisors(n):
        if q == 2:
            continue  # the 2-primary part is the proved quartic symbol
        # r = (-3+4i)/5, its q-th-power character is r^(N/q)
        e = n // q
        a, b = ((-3 * pow(5, -1, p)) % p, (4 * pow(5, -1, p)) % p)
        u, v = 1, 0
        while e:
            if e & 1:
                u, v = (u*a - v*b) % p, (u*b + v*a) % p
            a, b = (a*a - b*b) % p, (2*a*b) % p
            e >>= 1
        characters[q] = (u == 1 and v == 0)  # True => q | defect

    return dict(p=p, residue=p%20, torus="split" if split else "nonsplit",
                torus_size=n, reference_order=bound, prediction=prediction,
                computed=dict(symbol_pair=list(actual), order=k, squared_gate_order=k//2 if k%2==0 else k, defect=defect,
                              first_scalar=x, defect_profile=characters),
                scope="fixed move 1+2i, model calculation only")
