"""Implement the cocycle transport from the signed maps (-1 -> 0), building the 35x35 rational transport R."""
import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
idx = [-1,0,2,8,10]
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

# -1 -> 0, map A (deck [1,4,2,8])
perm = [0,6,14,19,22,17,1,15,16,20,24,11,18,21,2,7,8,5,12,3,9,13,4,23,10]  # source i -> target p(i)
neg_targets = {1,2,4,5,6,7,10,12,13,14,15,17,18,21,22,24}  # eps=-1 targets
deck_A = [1,4,2,8]  # M(e0),M(e1),M(e2),M(e3) as 4-bit chars

src = data[0]; tgt = data[1]
a_src = src['deck_images']; a_tgt = tgt['deck_images']

# build the deck map M as a 4x4 F2 matrix with columns deck_A
def char_to_vec(c): return [ (c>>b)&1 for b in range(4) ]
def vec_to_char(v): return sum((v[b]&1)<<b for b in range(4))
M_cols = [char_to_vec(c) for c in deck_A]  # column j = M(e_j)
def M_apply(c):
    # M acts on char c: c = sum c_j e_j -> sum c_j M(e_j)
    v = char_to_vec(c)
    out = [0,0,0,0]
    for j in range(4):
        if v[j]:
            for b in range(4):
                out[b] ^= M_cols[j][b]
    return vec_to_char(out)
def M_transpose_apply(c):
    # M^T c: (M^T c)_j = c . M(e_j)
    v = char_to_vec(c)
    out = [0,0,0,0]
    for j in range(4):
        out[j] = sum(v[b]*M_cols[j][b] for b in range(4)) % 2
    return vec_to_char(out)

# verify deck compatibility: a_tgt[p(i)] == M_apply(a_src[i]) for all i
compat = all(a_tgt[perm[i]] == M_apply(a_src[i]) for i in range(25))
print("deck compatibility (map A):", compat)
if not compat:
    bad = [(i, a_tgt[perm[i]], M_apply(a_src[i])) for i in range(25) if a_tgt[perm[i]] != M_apply(a_src[i])]
    print("  mismatches:", bad[:5])

# build the signed permutation matrix P_c on 25 generator coords, for a target character c.
# (f*u)_i = u_{p(i)} if eps=+1 else -(-1)^{c . a_tgt[p(i)]} u_{p(i)}
def build_Pc(c):
    Pc = s.zeros(25,25)
    for i in range(25):
        j = perm[i]
        if j in neg_targets:
            val = -((-1)**(bin(c & a_tgt[j]).count('1')%2))
        else:
            val = 1
        Pc[i,j] = val
    return Pc

# test: P_c is a signed permutation (one nonzero per row/col)
P0 = build_Pc(0)
print("P_0 signed permutation:", all(sum(1 for j in range(25) if P0[i,j]!=0)==1 for i in range(25)),
      "rows", "cols", all(sum(1 for i in range(25) if P0[i,j]!=0)==1 for j in range(25)))
print("P_0 det =", s.simplify(P0.det()))
