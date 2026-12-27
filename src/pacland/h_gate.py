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
    return dict(p=p, residue=p%20, torus="split" if split else "nonsplit",
                torus_size=n, reference_order=bound, prediction=prediction,
                computed=dict(symbol_pair=list(actual), order=k, squared_gate_order=k//2 if k%2==0 else k, defect=bound//k,
                              first_scalar=x),
                scope="fixed move 1+2i, model calculation only")
