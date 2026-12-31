#!/usr/bin/env python3
"""Exact H quadratic-field section and arbitrary-precision dyadic evaluator.

All algebraic verification uses Python integers in pairs (u,v) representing
u+v*a, a*a+B*a+C=0. Input matrices have one common odd denominator.
No inference from finite precision or numerical approximation.
"""
import argparse,itertools,json,math,subprocess,sys,tempfile
from pathlib import Path
import numpy as np
D=Path(__file__).resolve().parents[3]/'docs'/'research'
def check(condition,message):
    if not condition: raise ValueError(message)
def load(name):return json.loads((D/name).read_text())
A=np.array(load('H-INFINITY-DECK-INTEGRAL-ACTIONS.json')['actions'],dtype=object)
T=np.zeros((35,35,35),dtype=object)
for key,v in load('H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json')['tensor']:
    p=tuple(map(int,key.split(',')))
    for q in itertools.permutations(p):
        T[q]=v*(-1)**sum(p.index(q[i])>p.index(q[j]) for i in range(3) for j in range(i+1,3))
I=np.eye(35,dtype=object);Z=np.zeros_like(I)
perms=[(1,0,2,3),(0,2,1,3),(0,1,3,2)]
words=[(0,0),(1,1),(2,2),(0,1)*3,(1,2)*3,(0,2)*2]
def perm(y,g):return sum(((y>>i)&1)<<g[i] for i in range(4))
def comp(p,q):return tuple(p[q[i]] for i in range(4))
def run(w,bits,output=None):
    C,B,lead=map(int,w['field_polynomial']);d=int(w['common_denominator'])
    disc=B*B-4*C
    check(lead==1 and disc>0 and math.isqrt(disc)**2!=disc,'quadratic field')
    check(d>0 and d%2==1,'common denominator odd')
    U=np.array(w['constant_numerator_generators'],dtype=object)
    V=np.array(w['alpha_numerator_generators'],dtype=object)
    check(U.shape==V.shape==(3,35,35),'shape')
    def mul(X,Y):
        a,b=X;c,e=Y;be=b@e
        return a@c-C*be,a@e+b@c-B*be
    for g,u,v in zip(perms,U,V):
        for y in range(16):
            for a in (u,v):
                check(not np.any(A[perm(y,g)]@a-a@A[y]),'exact deck')
    for word in words:
        z=(I,Z)
        for a in word:z=mul(z,(U[a],V[a]))
        check(np.array_equal(z[0],d**len(word)*I) and not np.any(z[1]),'exact Coxeter')
    for u,v in zip(U,V):
        z=(T,np.zeros_like(T))
        for ax in range(3):
            p=tuple([ax]+[i for i in range(3) if i!=ax]);inv=np.argsort(p)
            z=mul((u.T,v.T),tuple(a.transpose(p).reshape(35,-1) for a in z))
            z=tuple(a.reshape(35,35,35).transpose(inv) for a in z)
        check(np.array_equal(z[0],d**3*T) and not np.any(z[1]),'exact entire alternating cubic')
    # Hensel: simple root even at p=2; unique root lifting this mark.
    residue=int(w['alpha_residue']);old=int(w['alpha_modulus'])
    check(old>=2 and old&(old-1)==0 and (residue*residue+B*residue+C)%old==0,'archived root')
    a=residue%2
    check((a*a+B*a+C)%2==0 and (2*a+B)%2==1,'simple root')
    k=1
    while k<bits:
        k=min(2*k,bits);m=1<<k
        a=(a-(a*a+B*a+C)*pow(2*a+B,-1,m))%m
        check((a*a+B*a+C)%m==0,'Hensel correction')
    m=1<<bits
    check((a-residue)%min(m,old)==0,'archived branch')
    G=((U+a*V)*pow(d,-1,m))%m
    # Full finite S4 and semidirect group, arbitrary-width integers.
    ident=tuple(range(4));F={ident:I};queue=[ident]
    for p in queue:
        for g,M in zip(perms,G):
            q=comp(p,g);N=F[p]@M%m
            if q in F:check(np.array_equal(F[q],N),'composition')
            else:F[q]=N;queue.append(q)
    check(len(F)==24,'S4 order')
    check(all(np.array_equal(F[p]@F[q]%m,F[comp(p,q)]) for p,q in itertools.product(F,repeat=2)),'576 products')
    check(all(not np.any((A[perm(y,p)]@M-M@A[y])%m) for p,M in F.items() for y in range(16)),'384 deck checks')
    check(len({tuple((a@M%m).ravel()) for a in A for M in F.values()})==384,'faithful semidirect product')
    # The established independent marked S/Q checker applies to the mod2 reduction.
    # Use a temporary witness with ordinary bounded entries.
    with tempfile.TemporaryDirectory() as folder:
        path=Path(folder)/'marked.json'
        path.write_text(json.dumps({'modulus':2,'generators':(G%2).tolist()}))
        subprocess.run([sys.executable,'scripts/h-reconstruction/verify_joint_coherent_dyadic_dec31.py',str(path)],check=True)
    if output: output.write_text(json.dumps({'modulus':m,'alpha':a,'generators':G.tolist()}))
    print(json.dumps({'exact_deck_matrix_checks':96,'exact_Coxeter':6,'exact_full_cubic':3,'bits':bits,'composition':576,'deck':384,'semidirect_order':384,'marked_S_Q':630,'field_discriminant':disc,'denominator':d,'scope':'quadratic field and all dyadic levels, not GL35(Z)'}))
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--witness',type=Path,default=D/'H-EXACT-QUADRATIC-SECTION-DEC31.json')
    p.add_argument('--bits',type=int,default=64);p.add_argument('--output',type=Path)
    args=p.parse_args();check(args.bits>=1,'positive precision')
    run(json.loads(args.witness.read_text()),args.bits,args.output)
