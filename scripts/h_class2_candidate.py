"""Candidate universal marked class-two group; not a shadow identification."""
from itertools import combinations

PAIRS = tuple(combinations(range(7), 2))
ZERO = (0,) * 28

def normalize(x, binary=False):
    if len(x) != 28:
        raise ValueError("expected 28 coordinates")
    return tuple(v % 2 if binary or (k >= 4 and k < 7) or
                 (k >= 7 and PAIRS[k-7][1] >= 4) else v
                 for k, v in enumerate(x))

def multiply(x, y, binary=False):
    x, y = normalize(x, binary), normalize(y, binary)
    return normalize(tuple(x[i]+y[i] for i in range(7)) +
        tuple(x[7+k]+y[7+k]+x[j]*y[i]
              for k,(i,j) in enumerate(PAIRS)), binary)

def inverse(x, binary=False):
    x = normalize(x, binary)
    return normalize(tuple(-v for v in x[:7]) +
        tuple(-x[7+k]+x[j]*x[i] for k,(i,j) in enumerate(PAIRS)), binary)

def commutator(x, y, binary=False):
    return multiply(multiply(multiply(inverse(x,binary),inverse(y,binary),binary),
                             x,binary),y,binary)

def generator(i):
    if not 0 <= i < 7:
        raise ValueError("generator index")
    return tuple(int(k == i) for k in range(28))

def self_test():
    from random import Random
    rng = Random(26)
    for binary in (False, True):
        for _ in range(1000):
            x,y,z = [normalize(tuple(rng.randrange(-20,21) for _ in range(28)),binary)
                     for _ in range(3)]
            assert multiply(multiply(x,y,binary),z,binary) == multiply(x,multiply(y,z,binary),binary)
            assert multiply(x,inverse(x,binary),binary) == ZERO
            assert commutator(commutator(x,y,binary),z,binary) == ZERO
            assert normalize(multiply(x,y,binary),True) == multiply(x,y,True)
        for i,j in PAIRS:
            assert commutator(generator(i),generator(j),binary) != ZERO
    x = multiply(generator(0),generator(1),True)
    assert multiply(x,x,True) != ZERO
    assert multiply(multiply(x,x,True),multiply(x,x,True),True) == ZERO

if __name__ == "__main__":
    self_test()
    print("candidate class-two checks passed")
