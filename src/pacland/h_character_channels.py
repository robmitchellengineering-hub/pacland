"""All-order defining SU(n) character moments by exact Schur-Weyl multiplicities.

The algorithm sums Young diagrams with an explicit work limit. It avoids
construction of an n**(p+q) invariant tensor. The determinant-shift test is
specific to defining SU(n), not a generic compact-group representation rule.
"""
from fractions import Fraction as Q
from math import factorial, prod, comb
from functools import lru_cache

MAX_PARTITIONS=250000


def partitions(m,n,top=None):
    if n==0:
        if m==0:yield ()
        return
    top=m if top is None else min(top,m)
    # Remaining rows each <= a; prune impossible completions.
    for a in range(top,(m+n-1)//n-1,-1):
        for tail in partitions(m-a,n-1,a):
            yield (a,)+tail


@lru_cache(maxsize=8192)
def tableaux(lam):
    n=len(lam);m=sum(lam)
    top=factorial(m)*prod(lam[i]-lam[j]+j-i for i in range(n) for j in range(i+1,n))
    bot=prod(factorial(lam[i]+n-i-1) for i in range(n))
    value,rem=divmod(top,bot)
    if rem:raise ArithmeticError("nonintegral hook-length dimension")
    return value


@lru_cache(maxsize=4096)
def rank(n,p,q):
    if type(n)!=int or not 2<=n<=12 or any(type(x)!=int or not 0<=x<=200 for x in (p,q)):
        raise ValueError("bounded defining SU(n) character powers required")
    if n==2:
        m=p+q
        return (0,0) if m%2 else (comb(m,m//2)//(m//2+1),1)
    if (p-q)%n:return 0,0
    if p<q:p,q=q,p
    shift=(p-q)//n
    total=0;count=0
    for mu in partitions(q,n):
        count+=1
        if count>MAX_PARTITIONS:raise ValueError("Young diagram work limit")
        lam=tuple(x+shift for x in mu)
        total+=tableaux(lam)*tableaux(mu)
    return total,count


def moment(n,p,q):
    r,count=rank(n,p,q)
    return dict(n=n,forward=p,inverse=q,invariant_dimension=r,
                normalized_moment=str(Q(r,n**(p+q))),partitions_visited=count,
                scope="defining SU(n), Schur-Weyl and determinant shifts; no finite rank fit")
