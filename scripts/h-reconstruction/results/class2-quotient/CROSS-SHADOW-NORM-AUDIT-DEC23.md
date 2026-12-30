# Cross-shadow norm audit — 2026-12-23
Supplement to existing H research, not a competing ledger. H remains open.
Replayed exact enumeration in JS: for m=5,7,8,9,16, p=5,7,2,3,2 respectively, enumerate a,b,c,d in [0,m), reject all divisible by p, count zeros of a²+b²+k(c²+d²) mod m for k=1,3.
Results (m,k=1,k=3): (5,144,144),(7,384,384),(8,0,768),(9,864,0),(16,0,6144).
Reproduction Python:
```python
from itertools import product
for m,p in [(5,5),(7,7),(8,2),(9,3),(16,2)]:
    print(m,*[sum(any(x%p for x in v) and (v[0]**2+v[1]**2+k*(v[2]**2+v[3]**2))%m==0 for v in product(range(m),repeat=4)) for k in (1,3)])
```
Exact proof: for Hamilton norm a primitive 2-adic zero has r odd coordinates, 1<=r<=4. Mod 4 forces r=4; then norm=4 mod 8, contradiction. For k=3 a 3-adic zero forces a,b divisible by 3 by mod 3; mod 9 then forces c,d divisible by 3. These are local anisotropy certificates. Finite nonzero counts alone do not prove local isotropy.
New interface: for a recovered unital four-dimensional central simple rational algebra, det(L_x)=Nrd(x)^2. More directly Nrd(x)=((tr L_x)^2-2 tr(L_x^2))/8, since reduced trace is half regular trace and degree-two Newton identity applies. Thus extract norm without polynomial square-root search. Verify dimension, unit, associativity, center and simplicity first; do not apply formula to arbitrary cup tensors. Rational basis changes preserve local isotropy, but primitive residue counts in different integral bases need not agree. Compare via certified rational norm isometry or local invariants, not raw counts alone.
Existing sources: research/h-integral-gluing-dec23 docs/research/h-reconstruction/PACLAND-H-External-Tensor-Evidence-DEC22.md and PACLAND-H-Brauer-Reconstruction-DEC22.md; research/h-derived-reconstruction-dec23 GALOIS-SPECTRAL-COMPARISON-AUDIT-DEC23.md. Hamilton ramifies at 2,infinity; B_3,infinity at 3,infinity. Both real norm-one groups SU(2). No marked geometric algebra extraction or independent cross-shadow map established. No Lean replay. Next recover actual associative algebra representation from geometric certificates, not assume cup product itself is quaternion multiplication.
