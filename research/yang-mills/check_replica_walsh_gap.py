"""Exact complete signed Walsh projector-bank controls on SU2 fusion spaces.

The all-connected-simple-group uniform bound is proved on paper. These
tests calculate actual Haar projectors on finite representation slots,
including valence six, rather than fit scalar plaquette moments.
"""
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
from math import comb
import sympy as S
from check_replica_fusion import basis

def need(b,msg):
    if not b:raise ArithmeticError(msg)

@lru_cache(None)
def data(ns):
    # Every Haar projector kills nonzero global torus weights.
    if sum(ns)%2:return [],S.zeros(0)
    keys=[k for k in product(*(range(n+1) for n in ns)) if sum(k)==sum(ns)//2]
    g=S.diag(*(S.prod(S.Rational(1,comb(n,j)) for n,j in zip(ns,k)) for k in keys))
    return keys,g

@lru_cache(None)
def projector(ns,mask):
    keys,g=data(ns)
    vs=basis(ns,mask)
    if not vs:return S.zeros(len(keys))
    b=S.Matrix([[v.get(k,0) for v in vs] for k in keys])
    return b*(b.T*g*b).inv()*b.T*g

def walsh(ps):
    a=list(ps);step=1
    while step<len(a):
        for j in range(0,len(a),2*step):
            for k in range(j,j+step):
                x,y=a[k],a[k+step];a[k],a[k+step]=x+y,x-y
        step*=2
    return [x/len(a) for x in a]

def pd(a):
    # Direct exact LDL recursion; positivity of every pivot certifies PD.
    # All input matrices are real symmetric Gram forms.
    n=a.rows;need(a==a.T,"nonsymmetric metric form")
    rows=[[Q(a[i,j]) for j in range(n)] for i in range(n)]
    for k in range(n):
        p=rows[k][k]
        if p<=0:return False
        for i in range(k+1,n):
            if not rows[i][k]:continue
            for j in range(i,n):
                t=rows[j][i]-rows[j][k]*rows[i][k]/p
                rows[j][i]=rows[i][j]=t
    return True

def case(ns,upper):
    m=len(ns)//2
    keys,g=data(ns); ps=[projector(ns,s) for s in range(1<<m)]
    n=len(keys);zero=S.zeros(n);eye=S.eye(n)
    for i,p in enumerate(ps):
        need(p*p==p and p.T*g==g*p,"Haar projection")
        need(p==ps[i^((1<<m)-1)],"lane complement")
    fs=walsh(ps)
    for label,f in enumerate(fs):
        if bin(label).count("1")%2:need(f==zero,"odd mask Fourier projector")
        need(f.T*g==g*f,"signed metric selfadjoint")
    need(sum((f*f for f in fs),zero)==fs[0],"operator Parseval")
    if any(ns):
        need(pd(g*(S.Rational(upper.numerator,upper.denominator)*eye-fs[0])),"strict average contraction")
        need((eye-fs[0]).det()!=0,"common range should vanish")
    else:need(fs[0]==eye and all(x==zero for x in fs[1:]),"vacuum preserved")
    print("valence",m,"labels",ns,"weight-zero dim",n,"trace(avg)",S.trace(fs[0]),
          "strict upper",upper,"PASS",flush=True)
    return fs,g

def seam_parseval():
    # Four-page fixed labels, two distinct masks with common range:
    # individual nontrivial P has norm one; full Walsh bank contracts.
    ns=(1,0,0,1,1,0,0,1)
    fs,g=case(ns,Q(7,8))
    p=projector(ns,0);q=projector(ns,5)
    common=(S.eye(p.rows)-p).col_join(S.eye(q.rows)-q).nullspace()
    need(bool(common),"partial masks possess a shared invariant")
    need(not (S.eye(p.rows)-fs[0]).nullspace(),"all-mask common range absent")
    # Complete bank product of length 3, exact contraction of sum of squares
    # via transfer of Gram metric. Iterate S(X)=sum F X F instead of
    # enumerating all length-three label strings.
    zero=S.zeros(p.rows);x=S.eye(p.rows)
    for k in range(1,4):
        x=sum((f*x*f for f in fs),zero)
        need(pd(g*(S.Rational(7,8)**k*S.eye(p.rows)-x)),"iterated bank upper bound")
    print("partial-mask common invariant vs complete-bank 3-step contraction PASS")

def main():
    case((0,0,0,0),Q(1))
    case((1,1,1,1),Q(7,8))
    case((2,0,2,0,2,2),Q(7,8))
    case((1,1,1,1,1,1,1,1),Q(7,8))
    case((1,0)*6,Q(7,8))
    case((1,0,1,0,1,1,1,0,1,0,1,1),Q(7,8))
    seam_parseval()
    # Abelian counterexample to non-Abelian slot isolation: U(1) charges,
    # each of the two lanes always gets 1 and -1, regardless of flips.
    charges=(1,1,-1,-1)
    for mask in range(4):
        need(sum(charges[2*f+((mask>>f)&1)] for f in range(2))==0,"abelian control")
    print("Abelian full-mask common sector survives; non-Abelian requirement PASS")
if __name__=="__main__":main()
