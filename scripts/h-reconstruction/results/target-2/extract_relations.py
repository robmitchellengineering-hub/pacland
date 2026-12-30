"""Extract the 371 degree<=2 consequences and mine forced products/factorisations."""
import json, sympy as s, numpy as np
from collections import defaultdict

lift = json.load(open('results/target-2/lift.json'))
mons = [tuple(m) for m in lift['monomials']]
entries = [(e[0], e[1], s.Rational(e[2])) for e in lift['entries']]
rows = defaultdict(lambda: defaultdict(lambda: 0))
for i,j,v in entries: rows[i][mons[j]] = v
free = [i for i in range(57) if i not in (3, 49,50,51,52,53,54,55,56)]
free_idx = {v:k for k,v in enumerate(free)}
# reverse map: free var k -> original basis index
inv_free = {k:v for v,k in free_idx.items()}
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
Mrows=list(eqs)
for f in eqs:
    for k in range(48):
        g=defaultdict(lambda:0)
        for m,c in f.items(): g[tuple(sorted(m+(k,)))]+=c
        g={k:v for k,v in g.items() if v}
        if g: Mrows.append(g)
support=sorted({m for f in Mrows for m in f})
ci={m:k for k,m in enumerate(support)}
p=101
def modc(c):
    c=s.Rational(c); return (c.p*pow(c.q,-1,p))%p if c.q!=1 else c.p%p
A=np.zeros((len(Mrows),len(support)),dtype=np.int16)
for r,f in enumerate(Mrows):
    for m,c in f.items(): A[r,ci[m]]=modc(c)
# elimination keeping pivot rows (RREF basis)
rA,cA=A.shape; rank=0; piv={}
for col in range(cA):
    nz=np.nonzero(A[rank:,col])[0]
    if len(nz)==0: continue
    pr=rank+nz[0]; A[[rank,pr]]=A[[pr,rank]]
    inv=pow(int(A[rank,col]),p-2,p); A[rank]=(A[rank]*inv)%p
    # eliminate from ALL other rows (full RREF) to get clean pivot rows
    for r2 in range(rA):
        if r2!=rank and A[r2,col]:
            A[r2]=(A[r2]-A[r2,col]*A[rank])%p
    rank+=1; piv[col]=rank-1
print("rank:", rank)

# extract degree<=2 pivot rows (the 371 consequences)
deg2_cols=[c for c in sorted(piv) if len(support[c])<=2]
print("degree<=2 pivots:", len(deg2_cols))
# for each, reconstruct the polynomial: pivot row = monomial + sum(other monomials)
relations=[]
for col in deg2_cols:
    r = piv[col]
    terms=[]
    for c in range(cA):
        v = int(A[r,c])
        if v:
            m = support[c]
            # map monomial to original basis indices
            mono = tuple(inv_free[k] for k in m)
            terms.append((mono, v))
    relations.append(terms)
# analyze: find single-term (pure monomial) and two-term (product) relations
print("\n=== degree<=2 relations (371), analyzing structure ===")
monomial_count = 0
product_count = 0
for terms in relations:
    if len(terms)==1:
        monomial_count += 1
    elif len(terms)==2 and all(len(t)==2 for t,_ in terms):
        product_count += 1
print("pure monomials:", monomial_count, "| pure products (2 quadratic terms):", product_count)

# print the pure monomials and short relations
print("\n=== short relations (<=3 terms) ===")
for terms in sorted(relations, key=len):
    if len(terms)<=3:
        desc = " + ".join(f"{v}*x{m}" if len(m)>0 else str(v) for m,v in terms)
        print(f"  [{len(terms)} terms] {desc}")
