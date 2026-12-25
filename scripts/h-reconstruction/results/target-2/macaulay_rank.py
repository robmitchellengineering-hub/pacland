"""Reproduce the Macaulay rank mod p (support-limited, clean Gaussian elimination)."""
import json, sympy as s
from collections import defaultdict
from itertools import combinations_with_replacement

lift = json.load(open('results/target-2/lift.json'))
mons = [tuple(m) for m in lift['monomials']]
entries = [(e[0], e[1], s.Rational(e[2])) for e in lift['entries']]
rows = defaultdict(lambda: defaultdict(lambda: s.S.Zero))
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

# Macaulay rows (originals + variable multiples)
Mrows = list(eqs)
for f in eqs:
    for k in range(48):
        g=defaultdict(lambda:0)
        for m,c in f.items():
            g[tuple(sorted(m+(k,)))]+=c
        g={k:v for k,v in g.items() if v}
        if g: Mrows.append(g)
print("Macaulay rows:", len(Mrows))

# collect support monomials
support=set()
for f in Mrows: support.update(f.keys())
print("support monomials:", len(support))
# restrict to degree<=3 (should all be)
support=[m for m in support if len(m)<=3]
print("support degree<=3:", len(support))
col_idx={m:k for k,m in enumerate(support)}

p=101
def to_mod(c):
    return (c % p)

# build rows as list of (col, val) sorted
rowlist=[]
for f in Mrows:
    d={}
    for m,c in f.items():
        cm = c % p
        if cm: d[col_idx[m]]=cm
    if d: rowlist.append(d)

# clean Gaussian elimination over GF(p)
def rank_gf(drows):
    piv={}  # col -> dict(row)
    for d in drows:
        # eliminate
        while d:
            col = min(d)
            if col in piv:
                pr = piv[col]
                f = d[col]
                for c2,v2 in pr.items():
                    if c2 in d:
                        d[c2] = (d[c2] - f*v2) % p
                d = {c:v for c,v in d.items() if v}
            else:
                break
        if not d: continue
        col = min(d)
        inv = pow(d[col], p-2, p)
        d = {c:(v*inv)%p for c,v in d.items() if v%p}
        piv[col] = d
    return piv
piv = rank_gf(rowlist)
print("rank mod", p, ":", len(piv))
deg2 = sum(1 for col in piv if len(support[col])<=2)
deg1 = sum(1 for col in piv if len(support[col])<=1)
print("degree<=2 pivots:", deg2, "degree<=1:", deg1)
