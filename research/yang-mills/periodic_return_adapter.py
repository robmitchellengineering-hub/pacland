"""Exact periodic mixed-return adapter. Finite controls, not continuum proof."""
from fractions import Fraction as Q
from return_gram_certificate import psd

def mul(a,b):
    n=len(a)
    return [[sum(a[i][k]*b[k][j] for k in range(n))
             for j in range(n)] for i in range(n)]

def periodic_returns(t, obs, period, lags):
    """R_l[i,j]=Tr(T^(L-l) O_i T^l O_j)/Tr(T^L), diagonal real O."""
    n=len(t)
    if not n or period<1 or any(len(row)!=n for row in t):
        raise ValueError("invalid transfer")
    if any(len(o)!=n for o in obs):
        raise ValueError("invalid observable")
    powers=[[[Q(i==j) for j in range(n)] for i in range(n)]]
    t=[[Q(x) for x in row] for row in t]
    for _ in range(period):
        powers.append(mul(powers[-1],t))
    z=sum(powers[period][i][i] for i in range(n))
    if z<=0:
        raise ValueError("nonpositive partition")
    out=[]
    for lag in lags:
        if not 0<=lag<=period:
            raise ValueError("invalid lag")
        a,b=powers[period-lag],powers[lag]
        out.append([[sum(a[x][y]*b[y][x]*Q(u[y])*Q(v[x])
                         for x in range(n) for y in range(n))/z
                     for v in obs] for u in obs])
    return out

def signed_deficit_test(returns,q):
    """Test periodic q F(h)-F(h+1) >= 0, not stationary D²>=cD."""
    q=Q(q)
    if not 0<q<1 or len(returns)!=4:
        raise ValueError("four consecutive returns and 0<q<1 required")
    n=len(returns[0])
    f,g=[[[returns[k][i][j]-2*returns[k+1][i][j]+returns[k+2][i][j]
           for j in range(n)] for i in range(n)] for k in (0,1)]
    return {"periodic_finite_span_pass":psd([[q*f[i][j]-g[i][j]
                      for j in range(n)] for i in range(n)]),
            "continuum_certified":False}

if __name__=="__main__":
    t=[[2,1],[1,2]]
    obs=[[1,-1],[1,1]]
    rs=periodic_returns(t,obs,20,range(2,6))
    assert signed_deficit_test(rs,Q(1,2))["periodic_finite_span_pass"]
    assert not signed_deficit_test(rs,Q(1,5))["periodic_finite_span_pass"]
