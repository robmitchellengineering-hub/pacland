"""Closed elementary cube, exact polynomial Wilson face weights.
This is a finite local gauge model, not a continuum mass-gap experiment.
"""
from itertools import product
from fractions import Fraction as F
from math import prod
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
import numpy as np
import sympy as s
from pacland.h_wilson_cancellation import cubic_su2
from pacland.h_normalized_jets import normalize

def check(v,msg):
    if not v: raise ArithmeticError(msg)

def mul(q,r):
    a,b,c,d=q;e,f,g,h=r
    return (a*e-b*f-c*g-d*h,a*f+b*e+c*h-d*g,
            a*g-b*h+c*e+d*f,a*h+b*g-c*f+d*e)

def closed_surface():
    rule=cubic_su2()
    for k in range(4):
        for ids in product(range(4),repeat=k):
            moment=sum(w*prod(x[i] for i in ids) for x,w in rule)
            exp=1 if k==0 else F(1,4) if k==2 and ids[0]==ids[1] else 0
            check(moment==exp,"prime-gate Haar moments")
    # Each face tensor is the exact real part of the oriented quaternion
    # boundary product in the four coordinate basis directions.
    edges={}
    faces=[]
    E=[tuple(int(i==j) for i in range(4)) for j in range(4)]
    for orth in range(3):
        a,b=[i for i in range(3) if i!=orth]
        for side in (0,1):
            base=[0]*3;base[orth]=side
            def step(p,i):
                q=list(p);q[i]+=1;return q
            va=step(base,a);vb=step(base,b)
            desc=[(base,a,1),(va,b,1),(vb,a,-1),(base,b,-1)]
            inds=[]
            for v,i,sign in desc:
                key=tuple(v),i
                if key not in edges:edges[key]=len(edges)
                inds.append(edges[key])
            T=np.zeros([4]*4,dtype=np.int64)
            for ix in product(range(4),repeat=4):
                q=E[0]
                for i,(_,_,sign) in zip(ix,desc):
                    x=E[i]
                    if sign<0:x=(x[0],-x[1],-x[2],-x[3])
                    q=mul(q,x)
                T[ix]=q[0]
            faces.append((T,inds))
    check(len(edges)==12 and all(sum(e in inds for _,inds in faces)==2 for e in range(12)),"cube incidence")
    args=[]
    for T,inds in faces:args.extend((T,inds))
    total=int(np.einsum(*args,[],optimize=True))
    K=F(total,4**len(edges))
    check(K==F(1,1024),"closed surface contraction")
    return K

def main():
    K=closed_surface()
    # w_f=1+β_f(1+t_f), t_f=Re tr(U_f)/2. Distinct proper subsets
    # have an odd-degree edge, hence vanish under U_e -> -U_e.
    # The six-face surface survives. An insertion t_0 repeats face 0:
    # if face 0 already selected, parity permits only that repeated face,
    # whose t_0^2 integrates to 1/4; otherwise all six faces must appear.
    beta=s.symbols("b0:6")
    k=s.Rational(K.numerator,K.denominator)
    Z=prod(1+b for b in beta)+k*prod(beta)
    Numer=beta[0]*prod(1+b for b in beta[1:])/4+k*(1+beta[0])*prod(beta[1:])
    marked=[1,2,4] # face 1 is opposite face 0
    base=dict.fromkeys(beta,1)
    def jet(expr):
        out=[]
        for mask in range(8):
            d=expr
            for j,i in enumerate(marked):
                if mask&(1<<j):d=s.diff(d,beta[i])
            out.append(str(d.subs(base)))
        return out
    result=normalize(list(map(str,marked)),jet(Z),{"face0":jet(Numer)})
    check(result["normalized"]["face0"]==jet(Numer/Z),"normalized cube response")
    opposite=s.Rational(result["normalized"]["face0"][1])
    # Delete the closed-surface contribution: the opposite response vanishes
    # even though the raw numerator and partition both depend on that beta.
    z0=prod(1+b for b in beta)
    n0=beta[0]*prod(1+b for b in beta[1:])/4
    trunc=normalize(list(map(str,marked)),jet(z0),{"face0":jet(n0)})
    check(opposite>0 and trunc["normalized"]["face0"][1]=="0","coupling retained")
    print("closed cube Haar coefficient =",K,"; opposite face derivative at beta=1 =",opposite)
    print("PASS Wilson cube jets: 64 prime-gate nodes, 12-link contraction, 8 exact derivatives, disconnected control")
if __name__=="__main__":main()
