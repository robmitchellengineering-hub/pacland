"""Substitute block-0 solution + 32 forced zeros + R15, solve the remaining 13 active variables."""
import json, sympy as s
from collections import defaultdict

lift = json.load(open('results/target-2/lift.json'))
mons = [tuple(m) for m in lift['monomials']]
entries = [(e[0], e[1], s.Rational(e[2])) for e in lift['entries']]
rows = defaultdict(lambda: defaultdict(lambda: 0))
for i,j,v in entries: rows[i][mons[j]] = v

# Full substitution map on the 57 original basis indices.
# block-0 solution (from β-plane + normalization x3=x2+1): x0=-5/4, x1=0, x2=-3/4, x3=1/4
# forced zeros (32)
# R15: x49=x51=-x48, x54=x56=x48, x50=x52=x53=x55=0
subs = {}
subs[0] = s.Rational(-5,4); subs[1] = s.Rational(0); subs[2] = s.Rational(-3,4); subs[3] = s.Rational(1,4)
for k in [4,5,6,7,8,9,10,11,14,15,16,17,22,23,24,25,26,27,28,29,34,35,36,37,40,41,42,43,44,45,46,47]:
    subs[k] = s.Rational(0)
for k in [50,52,53,55]:
    subs[k] = s.Rational(0)
# x49, x51 = -x48 ; x54, x56 = x48 (leave x48 symbolic)

# Build the 157 equations with substitutions, keeping x48 and the 12 active vars symbolic.
# active vars: x12,x13,x18,x19,x20,x21,x30,x31,x32,x33,x38,x39,x48
def expr(i):
    if i in (49,51): return {(48,): s.Rational(-1)}  # -x48
    if i in (54,56): return {(48,): s.Rational(1)}   # x48
    if i in subs:
        v = subs[i]
        return {(): v} if v != 0 else {}
    return {(i,): s.Rational(1)}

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
        m=mul(expr(i),expr(j))
        for mm,cc in m.items(): poly[mm]+=v*cc
    poly={k:v for k,v in poly.items() if v}
    if poly: eqs.append(poly)
print("remaining equations (after block0 + forced zeros + R15):", len(eqs))
# collect the remaining variables
varset=set()
for f in eqs:
    for m in f.keys(): varset.add(m)
# variables are monomials of the form (i,) for linear, (i,j) for quadratic
lin_vars = sorted(v for v in varset if len(v)==1)
quad_vars = sorted(v for v in varset if len(v)==2)
print("remaining linear vars:", lin_vars)
print("remaining quadratic vars:", len(quad_vars))
print("all vars (should be the 13 active + x48):", sorted(set(v for v in lin_vars)))
# check how many distinct basis indices remain
indices = set()
for v in varset: indices.update(v)
print("distinct remaining basis indices:", sorted(indices))
