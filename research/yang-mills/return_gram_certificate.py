"""Exact finite-span return certificate; never certifies continuum coverage."""
from fractions import Fraction as F

def psd(m):
    """Exact symmetric rational PSD test by Schur complements."""
    a = [[F(x) for x in row] for row in m]
    n = len(a)
    if any(len(row) != n for row in a):
        raise ValueError("square matrix required")
    if any(a[i][j] != a[j][i] for i in range(n) for j in range(n)):
        raise ValueError("symmetric matrix required")
    while a:
        p = a[0][0]
        if p < 0:
            return False
        if p == 0:
            if any(a[0][1:]):
                return False
            a = [row[1:] for row in a[1:]]
        else:
            a = [[a[i][j]-a[i][0]*a[0][j]/p
                  for j in range(1,len(a))] for i in range(1,len(a))]
    return True

def certify(r0,r1,r2,c,eps_a=0,eps_b=0):
    """Real rational mixed returns; errors relative to exact R0.
    Caller must establish physical provenance and error bounds separately.
    """
    c,ea,eb=map(F,(c,eps_a,eps_b))
    if not 0<c<1 or min(ea,eb)<0:
        raise ValueError("invalid threshold or error")
    n=len(r0)
    if not n or any(len(r)!=n or any(len(row)!=n for row in r)
                    for r in (r0,r1,r2)):
        raise ValueError("nonempty equal square matrices required")
    g,h,k=([[F(x) for x in row] for row in r] for r in (r0,r1,r2))
    a=[[g[i][j]-h[i][j] for j in range(n)] for i in range(n)]
    b=[[g[i][j]-2*h[i][j]+k[i][j] for j in range(n)] for i in range(n)]
    margin=[[b[i][j]-c*a[i][j]-(eb+c*ea)*g[i][j]
             for j in range(n)] for i in range(n)]
    return {"finite_span_pass":psd(g) and psd(margin),
            "threshold":str(c),"continuum_certified":False}

if __name__ == "__main__":
    assert certify([[1,0],[0,1]],[[1,0],[0,F(1,2)]],
                   [[1,0],[0,F(1,4)]],F(1,2))["finite_span_pass"]
    assert not certify([[1]],[[F(99,100)]],[[F(9801,10000)]],
                       F(1,2))["finite_span_pass"]
    assert not psd([[0,1],[1,0]])
    assert psd([[1,1],[1,1]])
