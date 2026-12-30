"""Linear intertwiner space for a FIXED identification of derived generators.
Not a complete tensor isomorphism search: generator identifications may vary.
"""
import sympy as s

def intertwiner_space(source,target,source_chars,target_chars,character_map=None):
    n=len(source_chars); m=len(target_chars)
    assert n==m and len(source)==len(target)
    character_map=character_map or {c:c for c in source_chars}
    coords=[(i,j) for i in range(n) for j in range(n)
            if target_chars[i]==character_map[source_chars[j]]]
    cols=[]
    for i,j in coords:
        E=s.zeros(n); E[i,j]=1
        cols.append(s.Matrix([v for X,Y in zip(source,target) for v in E*X-Y*E]))
    A=s.Matrix.hstack(*cols)
    out=[]
    for v in A.nullspace():
        R=s.zeros(n)
        for (i,j),x in zip(coords,v):R[i,j]=x
        assert all(R*X==Y*R for X,Y in zip(source,target))
        out.append(R)
    return out

def determinant_polynomial(basis):
    if not basis:return s.Integer(0),()
    x=s.symbols('r:'+str(len(basis)))
    R=sum((a*M for a,M in zip(x,basis)),s.zeros(basis[0].rows))
    return R.det(method='domain-ge'),x

if __name__=='__main__':
    N=s.Matrix([[0,1],[0,0]])
    B=intertwiner_space([N],[2*N],[0,0],[0,0])
    assert len(B)==2
    f,x=determinant_polynomial(B)
    assert f!=0
    print('linear intertwiner smoke test passed')
