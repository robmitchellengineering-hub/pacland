import json, sympy as s, numpy as np
from collections import defaultdict

lift = json.load(open('results/target-2/lift.json'))
mons = [tuple(m) for m in lift['monomials']]
entries = [(e[0], e[1], s.Rational(e[2])) for e in lift['entries']]
rows = defaultdict(lambda: defaultdict(lambda: 0))
for i,j,v in entries:
    rows[i][mons[j]] = v

free = [i for i in range(57) if i not in (3, 49,50,51,52,53,54,55,56)]
free_idx = {v:k for k,v in enumerate(free)}
def var_expr(i):
    if i in (50,52,53,55): return {}
    if i == 3: return { (free_idx[2],): 1, (): 1 }
    if i in (49,51): return { (free_idx[48],): -1 }
    if i in (54,56): return { (free_idx[48],): 1 }
    return { (free_idx[i],): 1 }
def mul(e1,e2):
    out=defaultdict(lambda:0)
    for m1,c1 in e1.items():
        for m2,c2 in e2.items():
            out[tuple(sorted(m1+m2))]+=c1*c2
    return {k:v for k,v in out.items() if v}
eqs=[]
for ri,rd in rows.items():
    poly=defaultdict(lambda:0)
    for (i,j),v in rd.items():
        m=mul(var_expr(i),var_expr(j))
        for mm,cc in m.items(): poly[mm]+=v*cc
    poly={k:v for k,v in poly.items() if v}
    if poly: eqs.append(poly)
print("equations:", len(eqs))
Mrows = list(eqs)
for f in eqs:
    for k in range(48):
        g=defaultdict(lambda:0)
        for m,c in f.items(): g[tuple(sorted(m+(k,)))]+=c
        g={k:v for k,v in g.items() if v}
        if g: Mrows.append(g)
print("Macaulay rows:", len(Mrows))
support=set()
for f in Mrows: support.update(f.keys())
support=sorted([m for m in support if len(m)<=3])
print("support:", len(support))
col_idx={m:k for k,m in enumerate(support)}
p=101
A = np.zeros((len(Mrows), len(support)), dtype=np.int16)
def modc(c):
    c = s.Rational(c)
    return (c.p * pow(c.q, -1, p)) % p if c.q != 1 else c.p % p
for r,f in enumerate(Mrows):
    for m,c in f.items():
        A[r, col_idx[m]] = modc(c)
print("matrix:", A.shape)
# Gaussian elimination over GF(101), column by column
rA, cA = A.shape
rank = 0
piv_cols = []
for col in range(cA):
    # find pivot row (nonzero in this column below current rank)
    nz = np.nonzero(A[rank:, col])[0]
    if len(nz) == 0: continue
    piv_row = rank + nz[0]
    # swap
    A[[rank, piv_row]] = A[[piv_row, rank]]
    # normalize pivot
    inv = pow(int(A[rank,col]), p-2, p)
    A[rank] = (A[rank] * inv) % p
    # eliminate below
    for r2 in range(rank+1, rA):
        if A[r2, col]:
            A[r2] = (A[r2] - A[r2,col]*A[rank]) % p
    rank += 1
    piv_cols.append(col)
print("rank mod", p, ":", rank)
deg2 = sum(1 for c in piv_cols if len(support[c])<=2)
deg1 = sum(1 for c in piv_cols if len(support[c])<=1)
print("degree<=2 pivots:", deg2, "degree<=1:", deg1)
