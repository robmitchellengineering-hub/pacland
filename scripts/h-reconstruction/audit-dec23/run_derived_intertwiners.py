"""Replay fixed-normalization intertwiner search on five saved certificates.
This is a restricted search, not an obstruction certificate.
"""
import json
from pathlib import Path
import sympy as s
from normalize_derived import normalize,align_zero_sector
from linear_intertwiner import intertwiner_space

def load(path):
    d=json.loads(path.read_text()); E=d['elementary']; n=35
    def mat(v):
        M=s.zeros(n)
        for (i,j),x in zip(E,v):M[i,j]=s.Rational(x)
        return M
    B=[mat(v) for v in d['basis']]
    flat=lambda M:s.Matrix([M[i,j] for i,j in E])
    D=[mat(v) for v in s.Matrix.hstack(*[flat(x*y-y*x) for x in B for y in B]).columnspace()]
    # Character dimensions from the corrected Fox audit, in character order.
    dims=[4]+[2]*14+[3]
    chars=[c for c,d in enumerate(dims) for _ in range(d)]
    assert len(chars)==n
    assert all(chars[i]==chars[j] for i,j in E)
    assert len(E)==sum(x*x for x in dims)
    active,N=normalize(D,chars)
    return chars,active,align_zero_sector(active,N,chars)

def run(root):
    src,act,N=load(root/'stabilizer--1.json')
    out=[]
    for i in [0,2,8,10]:
        tgt,act2,M=load(root/f'stabilizer-{i}.json')
        assert act==act2
        basis=intertwiner_space(N,M,src,tgt)
        # Deterministic bounded witness search; failure is inconclusive.
        import random
        rng=random.Random(23)
        witness=None
        for k in range(64):
            R=sum((rng.randint(-5,5)*X for X in basis),s.zeros(35))
            if R.det()!=0:
                witness=R;break
        out.append(dict(index=i,dimension=len(basis),basis=[[[str(x) for x in row] for row in X.tolist()] for X in basis],invertible_candidate=None if witness is None else [[str(x) for x in row] for row in witness.tolist()],status='derived_intertwiner_only' if witness is not None else 'inconclusive'))
    (root/'derived_intertwiner_candidates.json').write_text(json.dumps(out,indent=2))
if __name__=='__main__':run(Path(__file__).parent)
