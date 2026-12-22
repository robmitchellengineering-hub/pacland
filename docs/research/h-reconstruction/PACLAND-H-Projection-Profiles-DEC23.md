# Character projection profiles

Executed 696 projections per dataset (16 singles, 120 pairs, 560 triples), 3480 total. All ten pairwise dataset comparisons have zero differences. This is a necessary invariant only, not integral equivalence. Intersection profiles and higher subsets remain untested. No Lean build.

Replay alongside extracted gluing JSON certificates:
```python
import json,itertools,sympy as s
from sympy.matrices.normalforms import hermite_normal_form,smith_normal_form
from sympy.polys.domains import ZZ
P={}
for i in [-1,0,2,8,10]:
 d=json.load(open(f'gluing-{i}.json'))
 A=4*s.Matrix(d['M']).applyfunc(s.Rational).inv()*s.Matrix(d['B']).applyfunc(s.Rational)
 assert all(x.q==1 for x in A)
 A=A.applyfunc(int)
 blocks=[];p=0
 for n in d['sizes']:
  blocks.append(list(range(p,p+n)));p+=n
 profiles={}
 for k in [1,2,3]:
  for S in itertools.combinations(range(16),k):
   rows=sum([blocks[j] for j in S],[])
   H=hermite_normal_form(A[rows,:]); D=smith_normal_form(H,domain=ZZ)
   profiles[S]=tuple(sorted(abs(int(D[j,j])) for j in range(len(rows))))
 P[i]=profiles
assert all(P[i]==P[-1] for i in P)
```
