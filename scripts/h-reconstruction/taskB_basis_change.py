import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def char_basis(d,f):
    """Return the 16 character-sector bases B[c] (each a list of 25-dim vectors) and mult."""
    a=d['deck_images']; gs=d['generators']
    B=[];mult=[]
    for c in range(16):
        A=s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in f['fox']])
        cob=s.Matrix([sign(c,t)-1 for t in a])
        ns=A.nullspace(); basis=[] if c==0 else [cob]; keep=[]
        for v in ns:
            if s.Matrix.hstack(*(basis+[v])).rank()>len(basis): basis.append(v); keep.append(v)
        B.append(keep); mult.append(len(keep))
    return B, mult

# extract char bases for -1 and 8 (same deck action)
B_ref, mult = char_basis(data[0], fox[0])
B_8, mult8 = char_basis(data[[-1,0,2,8,10].index(8)], fox[[-1,0,2,8,10].index(8)])

print("=== basis change R_c = (B_ref[c])^+ B_i[c] per block (for -1 -> 8) ===")
Rc = {}
for c in range(16):
    Br = s.Matrix.hstack(*B_ref[c])  # 25 x mult[c]
    Bi = s.Matrix.hstack(*B_8[c])    # 25 x mult[c]
    # solve Br Rc = Bi (exact): Rc = (Br^T Br)^-1 Br^T Bi, but check exactness
    # Since Br and Bi span the same subspace, use the pseudo-inverse via solve
    Rc[c] = Br.solve(Bi) if mult[c] > 0 else s.Matrix([])
    # verify exactness
    if mult[c] > 0:
        err = (Br * Rc[c] - Bi).applyfunc(s.simplify)
        exact = err == s.zeros(25, mult[c])
        print(f"  block {c} (dim {mult[c]}): change-of-basis exact? {exact}, det = {s.simplify(Rc[c].det()) if mult[c]>0 and Rc[c].is_square else 'N/A'}")
