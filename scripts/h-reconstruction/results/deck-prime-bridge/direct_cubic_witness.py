"""Small independent certificate. Only Python's standard library is needed."""
import json
from fractions import Fraction as Q
from pathlib import Path

# Coordinates of g-1 in (C, X, Y, Z, U, V, W), with V and W entries doubled.
TABLE = {
    1: (-2, 1, 0, 1, 0, -1, 0), 2: (0, 1, 0, 1, 0, -2, 1),
    4: (2, 1, 0, 0, 0, -1, 1), 5: (0, 1, -1, 1, 0, 0, 0),
    6: (2, -1, 1, -2, 1, 5, -5), 7: (0, 0, 0, -1, 0, 1, -1),
    9: (2, -1, 0, -1, 1, 3, -5), 10: (0, 1, -1, 2, 0, -1, 1),
    11: (-1, 0, 0, 1, 0, -2, 1), 12: (-1, 1, -1, 1, 0, -1, 1),
    13: (0, 0, -1, 1, 0, -2, 2), 14: (-2, 1, -1, 1, 0, -1, 2),
    15: (1, 0, 0, 0, 0, 0, 0), 16: (2, -1, 1, -2, 1, 5, -5),
    17: (4, -1, 1, -2, 1, 5, -4), 18: (0, -1, 0, 0, 1, 1, -2),
    19: (1, 0, 0, 0, 0, 0, 0), 20: (0, 0, 1, -1, 0, 1, -1),
    21: (1, 0, 1, -1, 0, 0, 1), 22: (-2, 1, -1, 1, 0, -1, 2),
    24: (1, -1, 0, -1, 1, 3, -4), 25: (0, 1, 0, 0, 0, -2, 1),
    26: (0, 1, 0, 0, 0, 0, 0), 27: (0, 0, 1, 0, 0, 0, 0),
    28: (0, 0, 0, 1, 0, 0, 0)
}
ZERO = (0,)*7
BASIS = [tuple(int(i == j) for i in range(7)) for j in range(7)]


def mul(a, b):
    c, x, _, _, u, _, _ = a
    _, t, y, z, _, v, _ = b
    return (0, 0, 0, 0, x*t, x*z, c*y + Q(c*z, 2) + x*v + u*z)


def unit_product(a, b):
    return tuple(x+y+z for x, y, z in zip(a, b, mul(a, b)))


def check():
    source = Path(__file__).resolve().parent.parent / 'class2-quotient'
    g = next(p for p in json.loads((source / 'PACLAND-recovered-presentations.json').read_text())
             if p['index'] == 0)
    assert sorted(TABLE) == g['generators'] and len(g['words']) == 36
    for a in BASIS:
        for b in BASIS:
            for d in BASIS:
                assert mul(mul(a, b), d) == mul(a, mul(b, d))
                assert mul(mul(a, b), d)[:6] == ZERO[:6]
    C, X, Y, Z, U, V, W = BASIS
    assert all(mul(W, a) == mul(a, W) == ZERO for a in BASIS)
    assert all(mul(a, Y) == mul(Y, a) == ZERO for a in (U, V, W))
    assert mul(C, Y) == W and mul(Y, C) == ZERO
    images = {k: row[:5] + (Q(row[5], 2), Q(row[6], 2)) for k, row in TABLE.items()}
    assert [images[i] for i in (19, 26, 27, 28)] == BASIS[:4]
    images.update({3: ZERO, 8: ZERO, 23: ZERO})
    for k, a in list(images.items()):
        aa = mul(a, a)
        images[-k] = tuple(-x+y-z for x, y, z in zip(a, aa, mul(aa, a)))
        assert unit_product(a, images[-k]) == unit_product(images[-k], a) == ZERO
    for word in g['words']:
        r = ZERO
        for letter in word:
            r = unit_product(r, images[letter])
        assert r == ZERO, (word, r)
    print('36/36 relators pass. [C,Y] = W != 0 and [A^2,Y] = 0, A^4 = 0.')


if __name__ == '__main__':
    check()
