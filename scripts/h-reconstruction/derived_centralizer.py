"""Exact centralizer for fixed derived generator identification."""
import json
from pathlib import Path
import sympy as s
d=json.loads(Path(__file__).with_name("group-extract.json").read_text())
N=[s.Matrix(m).applyfunc(s.Rational) for m in d["derived_mats"]]
E=[]
a=0
for n in d["mult"]:
    E.extend((i,j) for i in range(a,a+n) for j in range(a,a+n))
    a+=n
L=s.Matrix([[(M[b,j] if i==a else 0)-(M[i,a] if j==b else 0) for a,b in E] for M in N for i,j in E])
assert L.shape==(486,81)
assert L.rank()==24
basis=L.nullspace()
assert len(basis)==57
print(json.dumps({"rank":24,"dimension":57,"coordinates":E,"basis":[list(map(str,v)) for v in basis]}))
# Independent exact integer elimination in session gave rank 24.
# Sector dimensions: trivial 4 (scalar on image and quotient plus 3 shears);
# six active 2D blocks: 2 each; eight inactive 2D blocks: 4 each;
# final inactive 3D block: 9. Total 4+12+32+9=57.
# Fixed identification only; not full normalizer or cup stabilizer.
# Python replay not executed in session.
