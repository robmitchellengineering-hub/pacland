"""Normalize derived generators by active character action functionals.
Coordinates are those of the corrected stabilizer certificates.
"""
import sympy as s

def normalize(D,chars):
    active=[]; rows=[]
    for c in sorted(set(chars)):
        if c==0:continue
        ix=[i for i,x in enumerate(chars) if x==c]
        M=s.Matrix.hstack(*[s.Matrix(list(N[ix,ix])) for N in D])
        if M.rank()==1:
            active.append(c);rows.append(M.rowspace()[0])
    L=s.Matrix.vstack(*rows)
    assert L.rows==L.cols==len(D)==6 and L.det()!=0
    inv=L.inv()
    N=[sum((D[k]*inv[k,j] for k in range(6)),s.zeros(D[0].rows)) for j in range(6)]
    for j,c in enumerate(active):
        ix=[i for i,x in enumerate(chars) if x==c]
        assert all((X[ix,ix]!=s.zeros(len(ix)))==(j==k) for k,X in enumerate(N))
    return active,N

def align_zero_sector(active,N,chars):
    """Normalize paired zero-sector images. Requires verified common source line quotient."""
    ix=[i for i,x in enumerate(chars) if x==0]
    for c in active:
        e=c^15
        if e not in active or c>e:continue
        j,k=active.index(c),active.index(e)
        A=s.Matrix(list(N[j][ix,ix])); B=s.Matrix(list(N[k][ix,ix]))
        assert A.rank()==1 and B.rank()==1
        q=next(i for i,x in enumerate(B) if x)
        scale=A[q]/B[q]
        assert scale!=0 and A==scale*B
        N[k]=scale*N[k]
    return N
