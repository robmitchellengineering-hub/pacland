"""1024-element S4 quotient (order-1024 D4^12 group with ten-bit normal form, relational §69).

Element = 10 bits: low 4 vertex bits (a_0..a_3), high 6 edge bits (b_12..b_34).
Product: vertex = a XOR c; edge = b XOR d XOR cross, cross edge(i,j) = a_j * c_i (a first, c second).
Generator codes (original order) from §69. Witness w = comm(comm(u,(6,)),(7,)) maps to code 640.
"""
from __future__ import annotations

EDGES = [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]   # 12,13,14,23,24,34 -> index 0..5
GEN_ORDER = [1,2,4,5,6,7,9,10,11,12,13,14,15,16,17,18,19,20,21,22,24,25,26,27,28]
GEN_CODES = [0,19,0,5,73,5,0,0,1,1,0,0,1,9,0,0,1,19,1,0,1,37,3,73,0]
CODES = dict(zip(GEN_ORDER, GEN_CODES))

def mul(a, b):
    v = (a & 0xF) ^ (b & 0xF)
    cross = 0
    for k, (i, j) in enumerate(EDGES):
        if ((a >> j) & 1) and ((b >> i) & 1):
            cross |= (1 << k)
    e = ((a >> 4) & 0x3F) ^ ((b >> 4) & 0x3F) ^ cross
    return v | (e << 4)

def inverse(a):
    # a^3 = a^-1 in this group (exponent 4, a^4 = 1)
    return mul(mul(a, a), a)

def eval_word(word):
    z = 0
    for x in word:
        c = CODES[abs(x)]
        z = mul(z, c if x > 0 else inverse(c))
    return z

def witness_code():
    """The joint-kernel witness (16-letter concatenation) -> 640 = 512+128 (central edges 34 and 23)."""
    u1 = (-7, -14, 20, 1)
    u2 = (-9, 5, 14, -26, 5, 10)
    u3 = (-22, -6, 1, 25, -6, 10)
    w = u1 + u2 + u3
    return eval_word(w), w

def negative_control_code():
    """The third-order commutator comm(comm(u,(6,)),(7,)) is KILLED (code 0) — the class-2 negative control."""
    import sys
    from pathlib import Path
    sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts" / "h-reconstruction"))
    from one_face_order_audit import inverse as word_inverse
    def comm(x, y):
        return list(x) + list(y) + list(word_inverse(x)) + list(word_inverse(y))
    u = (-7,-14,20,1)
    c = comm(u, (6,))
    return eval_word(comm(c, (7,)))
