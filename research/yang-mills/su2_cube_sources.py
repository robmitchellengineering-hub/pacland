#!/usr/bin/env python3
"""Certified rational bounds for opposite-face sources on the SU(2) Wilson cube.

The six oriented faces of the closed cube surface are included. Boundary is
open in the surrounding lattice: no other plaquettes and no periodic time.
Use weight exp(b * Tr U), with unnormalized fundamental trace Tr in [-2,2].
All Haar measures are probability measures. This is NOT a transfer-gap test.
"""
from fractions import Fraction as F
from math import factorial
import json

def trace_mul(a):
    """SU(2) character fusion chi_1 chi_j = chi_(j+1) + chi_(j-1)."""
    b = [F(0)] * (len(a) + 1)
    for j, v in enumerate(a):
        b[j + 1] += v
        if j:
            b[j - 1] += v
    return b

def coeffs(beta, K):
    a = [F(0)] * (K+1)
    p = [F(1)]
    for k in range(K+1):
        c = beta**k / factorial(k)
        for j, v in enumerate(p):
            a[j] += c*v
        p = trace_mul(p)
    return a

def dot(a,b):
    return sum((x*y for x,y in zip(a,b)), F(0))

def conv(a,b):
    """Central Haar convolution in the irreducible character basis."""
    return [x*y/(j+1) for j,(x,y) in enumerate(zip(a,b))]

def sphere(faces):
    # Sequential Haar convolution on a disc, closed by the last face.
    a = faces[0]
    for b in faces[1:-1]:
        a = conv(a,b)
    return dot(a,faces[-1])

def spin_sum(faces):
    # Independent summation order: common face irrep, edge dimension factors.
    out = F(0)
    for j, row in enumerate(zip(*faces)):
        p = F(1)
        for x in row:
            p *= x
        out += p / (j+1)**4
    return out

def add(a,b):
    return (a[0]+b[0],a[1]+b[1])
def sub(a,b):
    return (a[0]-b[1],a[1]-b[0])
def mul(a,b):
    s = [x*y for x in a for y in b]
    return min(s),max(s)
def div(a,b):
    assert b[0]>0
    return mul(a,(1/b[1],1/b[0]))
def enclosure(v,e):
    return v-e,v+e

def decimal_bounds(x, places=18):
    s = 10**places
    lo = x[0].numerator*s//x[0].denominator
    hi = -((-x[1].numerator*s)//x[1].denominator)
    def fmt(n):
        sign = "-" if n<0 else ""
        n = abs(n)
        return f"{sign}{n//s}.{n%s:0{places}d}"
    return [fmt(lo),fmt(hi)]

def run(beta,K=80):
    a0 = coeffs(beta,K)
    a = a0+[F(0)]
    b = trace_mul(a0)
    faces = [a]*6
    fa = [b,a,a,a,a,a]
    fab = [b,b,a,a,a,a]
    Z,A,B = [sphere(f) for f in (faces,fa,fab)]
    assert [Z,A,B] == [spin_sum(f) for f in (faces,fa,fab)]
    # Exact finite-polynomial identity: the connected source vanishes if
    # any unmarked face is switched off. Its array is the trivial character.
    one=[F(1)]+[F(0)]*(len(a)-1)
    for mask in range(15):
        rest=[a if mask & (1<<j) else one for j in range(4)]
        x=sphere([a,a]+rest)
        y=sphere([b,a]+rest)
        z=sphere([b,b]+rest)
        assert z*x == y*y
    # Same covariance from the nonnegative spin weights on the Taylor model.
    # Terms at j=K+1 have a_j=0 and vanish in the inserted sphere sums.
    p=[a[j]**6 / (j+1)**4 / Z for j in range(K+1)]
    ratio=[b[j]/a[j] for j in range(K+1)]
    variance=sum((x*y*y for x,y in zip(p,ratio)),F(0))-sum((x*y for x,y in zip(p,ratio)),F(0))**2
    assert variance == B/Z-(A/Z)**2 and variance>0
    # Uniform Taylor remainder on [-2beta,2beta], via a geometric tail.
    x=2*beta
    assert x<K+2
    err=x**(K+1)/factorial(K+1)/(1-x/F(K+2))
    # e^x <= 3^ceil(x) for x>=0; all bounds are rational.
    ceilx=-(-x.numerator//x.denominator)
    cap=F(3**ceilx)+err
    e=6*err*cap**5
    zi,ai,bi=enclosure(Z,e),enclosure(A,2*e),enclosure(B,4*e)
    assert zi[0]>0
    mean=div(ai,zi)
    cov=sub(div(bi,zi),mul(mean,mean))
    assert cov[0]>0
    return {"beta_trace_coefficient":str(beta),"K":K,
            "partition":decimal_bounds(zi),"mean_trace":decimal_bounds(mean),
            "opposite_face_covariance":decimal_bounds(cov),
            "cov_over_beta4":decimal_bounds(div(cov,(beta**4,beta**4))),
            "all_15_inactive_complement_cases_exact":True,
            "convolution_equals_spin_sum":True,
            "polynomial_covariance_equals_spin_variance":True}

if __name__ == "__main__":
    print(json.dumps([run(F(beta)) for beta in ("1/100","1/10","1/2","1","2","4")],indent=2))
