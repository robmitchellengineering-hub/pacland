"""Exact square-free differential jets of normalized interacting readings.

For marked couplings each bit denotes one derivative; mixed derivatives use
distinct marks. A numerator and its common partition function must be from
the same law, mark order, cutoff and base point. No estimates or observations
are synthesized here.
"""
from fractions import Fraction as Q


def _r(x):
    if type(x) not in (int,str):
        raise ValueError("use exact integers or quoted fractions")
    try:
        return Q(x)
    except (ValueError,ZeroDivisionError) as exc:
        raise ValueError("invalid rational") from exc


def subsets(mask):
    sub=mask
    while True:
        yield sub
        if not sub:
            break
        sub=(sub-1)&mask


def product(a,b):
    return [sum(a[t]*b[m^t] for t in subsets(m)) for m in range(len(a))]


def divide(n,z):
    out=[Q(0)]*len(z)
    # Finite triangular solve in the square-free multivariate jet algebra.
    for m in range(len(z)):
        out[m]=(n[m]-sum(z[t]*out[m^t] for t in subsets(m) if t))/z[0]
    if product(z,out)!=n:
        raise ArithmeticError("jet division replay failed")
    return out


def normalize(marks, denominator, numerators, q=None, returns=None):
    """Input arrays indexed by subset bitmask; entry 0 is the value at the
    base point. Others are mixed partial derivatives, once in each mark.
    Arbitrary named scalar channels can represent matrix entries.
    Optionally output signed q*(R0-R1)-(R1-R2) derivatives using one Z.
    """
    if not isinstance(marks,list) or len(marks)>10 or any(type(x)!=str or not x for x in marks) or len(set(marks))!=len(marks):
        raise ValueError("marks must be unique nonempty strings, at most 10")
    N=1<<len(marks)
    def jet(a):
        if not isinstance(a,list) or len(a)!=N:
            raise ValueError("jet length must be 2**number of marks")
        return [_r(x) for x in a]
    z=jet(denominator)
    if z[0]<=0:
        raise ValueError("partition function at base point must be positive")
    if not isinstance(numerators,dict) or not numerators or len(numerators)>64 or any(type(k)!=str or not k for k in numerators):
        raise ValueError("need 1..64 named numerator jets")
    ns={k:jet(a) for k,a in numerators.items()}
    outs={k:divide(a,z) for k,a in ns.items()}
    if (q is None)!=(returns is None):
        raise ValueError("supply both q and three return labels or neither")
    defect=None
    if q is not None:
        q=_r(q)
        if not 0<q<1 or not isinstance(returns,list) or len(returns)!=3 or any(k not in ns for k in returns):
            raise ValueError("q in (0,1), returns must be three existing labels")
        a,b,c=[ns[k] for k in returns]
        raw=[q*x-(1+q)*y+w for x,y,w in zip(a,b,c)]
        defect=divide(raw,z)
        a,b,c=[outs[k] for k in returns]
        if defect != [q*x-(1+q)*y+w for x,y,w in zip(a,b,c)]:
            raise ArithmeticError("normalized signed combination mismatch")
    # Detect exact void directions through the entire supplied multilinear
    # jet, not just isolated first derivatives. This is a finite-order result.
    def inactive(a):
        return [name for j,name in enumerate(marks) if all(not a[m] for m in range(N) if m&(1<<j))]
    result=dict(marks=marks,normalized={k:list(map(str,v)) for k,v in outs.items()},
                inactive={k:inactive(v) for k,v in outs.items()},
                scope="exact supplied square-free derivatives at one base point; "
                      "not a uniform analytic tail bound or proof of connectedness",
                convolution_replayed=True)
    if defect is not None:
        result["signed_defect"]=list(map(str,defect))
        result["defect_inactive"]=inactive(defect)
    return result
