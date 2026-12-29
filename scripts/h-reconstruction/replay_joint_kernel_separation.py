#!/usr/bin/env python3
"""Standalone independent certificate: the actual H joint-kernel separation.

Recovers the archived witness (three orbit words, deck masks 5/9/12 XOR 0) from the master doc
§60, then INDEPENDENTLY recomputes with exact integer arithmetic:
  1. full binary abelianization (delta): rank of the 36 relator parity vectors = 18, dim 7,
     witness residual 0  ->  delta(w) = 0;
  2. signed quaternion (rho): every relator evaluates to a positive scalar (normalised SU(2)),
     witness evaluates to a positive scalar  ->  rho(w) = 1;
  3. degree-2 truncated noncommutative Magnus (mu2): ambient augmentation dim 650, two-sided
     relator ideal rank 601, quotient 49, witness residual NONZERO.
Therefore ker(delta, rho, mu2) ⊊ ker(delta, rho) — a strict improvement of the operational H
representation. No group-identification claim.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
DECK = HERE / "results" / "deck-prime-bridge"
CL2 = HERE / "results" / "class2-quotient"

pres = json.loads((CL2 / "PACLAND-recovered-presentations.json").read_text())
p = next(x for x in pres if x.get("index") == 0)
GENS = p["generators"]                 # 25 generators
TREE = {3, 8, 23}                      # deleted tree labels (not in the generator set)
RELATORS = [[x for x in w if abs(x) not in TREE] for w in p["words"]]   # 36 filtered face relators
deck_images = p["deck_images"]         # 25 masks
masks = dict(zip(GENS, deck_images))
gen_index = {g: i for i, g in enumerate(GENS)}
n = len(GENS)                          # 25

q = json.loads((DECK / "flat_holonomy.json").read_text())
QIM = {int(k): tuple(int(x) for x in v) for k, v in q["images"]["0"].items()}

def mask_of(word):
    m = 0
    for x in word:
        m ^= masks[abs(x)]
    return m

def free_reduce(word):
    red = []
    for x in word:
        if red and red[-1] == -x:
            red.pop()
        else:
            red.append(x)
    return red

def quat_mul(a, b):
    a1,a2,a3,a4 = a; b1,b2,b3,b4 = b
    return (a1*b1-a2*b2-a3*b3-a4*b4, a1*b2+a2*b1+a3*b4-a4*b3,
            a1*b3-a2*b4+a3*b1+a4*b2, a1*b4+a2*b3-a3*b2+a4*b1)

def quat_conj(a):
    return (a[0], -a[1], -a[2], -a[3])

def quat_word(w):
    z = (1,0,0,0)
    for x in w:
        qq = QIM[abs(x)]
        z = quat_mul(z, qq if x > 0 else quat_conj(qq))
    return z

def is_pos_scalar(qq):
    return qq[1] == 0 and qq[2] == 0 and qq[3] == 0 and qq[0] > 0

# ---- recover the witness (archived triple, masks 5/9/12 XOR 0) ----
triple = [[-7,-14,20,1], [-9,5,14,-26,5,10], [-22,-6,1,25,-6,10]]
ms = [mask_of(w) for w in triple]
assert ms[0] ^ ms[1] ^ ms[2] == 0, ms
witness = free_reduce(sum((list(w) for w in triple), []))
assert len(witness) == 16, (len(witness), witness)
print(f"witness (len {len(witness)}): {witness}")
print(f"masks {ms} XOR 0; delta(witness) = {mask_of(witness)}")

# ---- 1. binary abelianization (delta) ----
def parity_vector(word):
    v = 0
    for x in word:
        v ^= (1 << gen_index[abs(x)])
    return v
rel_par = [parity_vector(w) for w in RELATORS]
# GF(2) rank via bitwise elimination
def gf2_rank(vecs):
    basis = {}
    for v in vecs:
        x = v
        while x:
            p = x.bit_length() - 1
            if p in basis:
                x ^= basis[p]
            else:
                basis[p] = x
                break
    return len(basis)
rank_abelian = gf2_rank(rel_par)
assert rank_abelian == 18, rank_abelian
# witness parity must lie in the span of the relator parity vectors (residual 0 after elimination)
basis_ab = {}
for v in rel_par:
    x = v
    while x:
        p = x.bit_length() - 1
        if p in basis_ab:
            x ^= basis_ab[p]
        else:
            basis_ab[p] = x
            break
w_ab = parity_vector(witness)
x = w_ab
while x:
    p = x.bit_length() - 1
    if p in basis_ab:
        x ^= basis_ab[p]
    else:
        break
assert x == 0, (hex(w_ab), hex(x))
print(f"abelianization: relator parity rank {rank_abelian}, quotient dim {n - rank_abelian}, witness residual 0 (in the span)")

# ---- 2. signed quaternion (rho) ----
for w in RELATORS:
    v = quat_word(w)
    assert is_pos_scalar(v), (w, v)
v_w = quat_word(witness)
assert is_pos_scalar(v_w), v_w
print(f"quaternion: all 36 relators positive scalar; rho(witness) = {v_w}")

# ---- 3. degree-2 truncated noncommutative Magnus (mu2) ----
def lin(i):   return 1 << i
def quad(i,j): return 1 << (n + i*n + j)

def expand(w):
    L = 0; Q = 0
    for x in w:
        i = gen_index[abs(x)]
        lf = lin(i); qf = quad(i, i) if x < 0 else 0
        newL = lf | L
        newQ = qf | Q
        a = L; b = lf
        while a:
            pa = a.bit_length() - 1; bb = b
            while bb:
                pb = bb.bit_length() - 1
                newQ ^= quad(pa, pb)
                bb ^= (1 << pb)
            a ^= (1 << pa)
        L = newL; Q = newQ
    return L | Q

rel_vec = [expand(w) for w in RELATORS]
ideal = list(rel_vec)
for v in rel_vec:
    Lp = v & ((1 << n) - 1)
    for i in range(n):
        out = 0; a = Lp
        while a:
            j = a.bit_length() - 1; out ^= quad(i, j); a ^= (1 << j)
        ideal.append(out)
        out = 0; a = Lp
        while a:
            j = a.bit_length() - 1; out ^= quad(j, i); a ^= (1 << j)
        ideal.append(out)

basis = {}
for v in ideal:
    x = v
    while x:
        pp = x.bit_length() - 1
        if pp in basis:
            x ^= basis[pp]
        else:
            basis[pp] = x
            break
rank_ideal = len(basis)
ambient = n + n*n
assert ambient == 650, ambient
assert rank_ideal == 601, rank_ideal
quotient = ambient - rank_ideal
assert quotient == 49, quotient
wv = expand(witness)
x = wv
while x:
    pp = x.bit_length() - 1
    if pp in basis:
        x ^= basis[pp]
    else:
        break
assert x != 0, "witness vanished in the ideal"
print(f"Magnus deg-2: ambient {ambient}, ideal rank {rank_ideal}, quotient {quotient}, witness residual {hex(x)} (nonzero)")

print("\nPASS joint-kernel separation (fully independently reproduced):")
print("  delta(w) = 0   (deck masks 5,9,12 XOR 0)")
print("  rho(w)   = 1   (signed quaternion " + str(v_w) + ", positive scalar)")
print("  binary abelianization: relator parity rank 18, quotient dim 7, witness in the kernel")
print("  degree-2 Magnus: ideal rank 601, quotient 49, witness residual nonzero")
print("  => ker(delta, rho, mu2) ⊊ ker(delta, rho) — the second-order Magnus strictly refines the")
print("     joint kernel (delta, rho). No universal-H claim.")
