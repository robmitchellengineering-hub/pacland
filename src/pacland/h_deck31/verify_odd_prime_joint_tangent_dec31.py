#!/usr/bin/env python3
"""Actual H odd-prime cubic/deck joint tangent space; exact rank and Smith proof."""
import itertools,json
from collections import Counter
from pathlib import Path
import numpy as np
import sympy as s
from sympy.matrices.normalforms import smith_normal_form
D=Path(__file__).resolve().parents[3]/'docs'/'research'
def check(b,m):
    if not b:raise ValueError(m)
def load(name):return json.loads((D/name).read_text())
A=np.array(load('H-INFINITY-DECK-INTEGRAL-ACTIONS.json')['actions'],dtype=np.int64)
T=np.zeros((35,35,35),dtype=np.int64)
seen={}
for key,v in load('H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json')['tensor']:
    p=tuple(map(int,key.split(',')))
    check(len(set(p))==3,'repeated index')
    for q in itertools.permutations(p):
        z=v*(-1)**sum(p.index(q[i])>p.index(q[j]) for i in range(3) for j in range(i+1,3))
        check(q not in seen or seen[q]==z,'alternation')
        seen[q]=z;T[q]=z
check(np.max(np.abs(A))<=11 and np.max(np.abs(T))<=24,'arithmetic bounds')
I=np.eye(35,dtype=np.int64)
check(np.array_equal(A[0],I),'identity')
check(all(np.array_equal(A[x]@A[y],A[x^y]) for x,y in itertools.product(range(16),repeat=2)),'deck group')
check(all(np.array_equal(np.einsum('abc,ai,bj,ck->ijk',T,a,a,a,optimize=True),(-1)**y.bit_count()*T) for y,a in enumerate(A)),'twisted cube')
projectors=[sum((-1)**((x&y).bit_count())*A[y] for y in range(16)) for x in range(16)]
def pivots(M,p):
    M=M.copy()%p;r=0;cs=[]
    for j in range(M.shape[1]):
        z=np.flatnonzero(M[r:,j])
        if len(z)==0:continue
        k=r+z[0];M[[r,k]]=M[[k,r]];M[r]=M[r]*pow(int(M[r,j]),-1,p)%p
        M[r+1:]=(M[r+1:]-M[r+1:,j,None]*M[r])%p
        cs.append(j);r+=1
        if r==M.shape[0]:break
    return cs
def derivative(p=None):
    B=[];chars=[]
    for x,P in enumerate(projectors):
        c=pivots(P,p) if p else s.Matrix(P.tolist()).rref()[1]
        B.extend(P[:,j]%p if p else P[:,j] for j in c);chars.extend([x]*len(c))
    B=np.array(B).T
    check(B.shape==(35,35),'character basis')
    if p:check(len(pivots(B,p))==35,'modular basis')
    else:check(np.max(np.abs(B))<=40,'integral bound')
    C=np.einsum('abc,ai,bj,ck->ijk',T,B,B,B,optimize=True)
    if p:C%=p
    check(all(C[i,j,k]==0 for i,j,k in itertools.product(range(35),repeat=3) if chars[i]^chars[j]^chars[k]!=15),'character support')
    pairs=[(a,b) for a,b in itertools.product(range(35),repeat=2) if chars[a]==chars[b]]
    triples=[(i,j,k) for i,j,k in itertools.combinations(range(35),3) if chars[i]^chars[j]^chars[k]==15]
    M=np.array([[int(C[a,j,k])*(b==i)+int(C[i,a,k])*(b==j)+int(C[i,j,a])*(b==k) for a,b in pairs] for i,j,k in triples],dtype=np.int64)
    check(M.shape==(397,81),'dimension')
    return B,chars,M
B,chars,M=derivative()
det=s.Matrix(B.tolist()).det(); factors=s.factorint(abs(det))
S=smith_normal_form(s.Matrix(M.tolist()),domain=s.ZZ)
diag=[abs(S[i,i]) for i in range(81) if S[i,i]]
bad=set(factors)
for d in diag:bad.update(s.factorint(d))
check(bad=={2,3,5} and len(diag)==70,'Smith certificate')
print('basis determinant factors',factors,'Smith',dict(Counter(diag)),'rank',len(diag),'nullity',81-len(diag))
for p in sorted(bad-{2}):
    _,_,m=derivative(int(p));rank=len(pivots(m,int(p)))
    check(rank==70,'exceptional odd-prime rank')
    print('fresh basis rank',p,rank)
print('All odd primes and Q: centralizer tangent dimension 11 (strict cube).')
