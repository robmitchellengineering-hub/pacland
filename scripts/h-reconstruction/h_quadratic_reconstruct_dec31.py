#!/usr/bin/env python3
"""Targeted exact quadratic reconstruction of the discovered H branch.
The minimal polynomial was found by short-vector relations on coordinate 179.
All exact arithmetic identities are checked; the LLL output is not trusted.
"""
import json,sys,math,importlib
import sympy as s
from fractions import Fraction as F
from pathlib import Path
import numpy as np
sys.path.insert(0,'scripts/h-reconstruction')
from h_exact_dyadic_jump_dec31 import *
lllmod=importlib.import_module('sympy.polys.matrices.lll');lllmod.mfloor=lambda x:x.numerator//x.denominator
import argparse
p=argparse.ArgumentParser(description='Recover the observed quadratic H section from high precision coordinates');p.add_argument('input',type=Path);p.add_argument('--output',type=Path,required=True);args=p.parse_args()
W=json.loads(args.input.read_text());m=W['modulus']//4
alpha=75*W['coefficients'][179]%m;B=8999;C=334650
check((alpha*alpha+B*alpha+C)%m==0,'quadratic root')
D=B*B-4*C;check(math.isqrt(D)**2!=D,'irreducible quadratic')
print('discriminant',D,'factor',s.factorint(D),'alpha residue mod16',alpha%16,flush=True)
rs=[]
for i,x in enumerate(W['coefficients']):
 M=s.Matrix([[m,0,0],[-alpha,1,0],[-x%m,0,1]])
 candidates=[]
 for r in M.lll().tolist():
  a,b,c=map(int,r)
  if c and (a+b*alpha+c*x)%m==0:
   candidates.append((F(-a,c),F(-b,c)))
 check(candidates,'no relation')
 a,b=min(candidates,key=lambda v:max(abs(x.numerator).bit_length()+x.denominator.bit_length() for x in v))
 check(max(abs(t.numerator).bit_length()+t.denominator.bit_length() for t in (a,b))<100,'large relation')
 rs.append((a,b))
print('pairs',len(rs),'nonrational',sum(bool(b) for a,b in rs),flush=True)
d=math.lcm(*(x.denominator for pair in rs for x in pair));print('common denominator',d,flush=True)
def assemble(c):return np.array([(c[j*81:(j+1)*81,None,None]*L[j].astype(object)).sum(axis=0) for j in range(3)])
U=assemble(np.array([int(a*d) for a,b in rs],dtype=object));V=assemble(np.array([int(b*d) for a,b in rs],dtype=object))
def mul(X,Y):
 a,b=X;c,e=Y
 ac=a@c;be=b@e
 return ac-C*be,a@e+b@c-B*be
def deck():
 for g,u,v in zip(perms,U,V):
  for y in range(16):
   for a in [u,v]:check(not np.any(A[perm(y,g)].astype(object)@a-a@A[y].astype(object)),'exact deck')
deck()
for w in words:
 z=(I.astype(object),np.zeros_like(I,dtype=object))
 for a in w:z=mul(z,(U[a],V[a]))
 check(np.array_equal(z[0],d**len(w)*I.astype(object)) and not np.any(z[1]),'exact Coxeter '+str(w))
print('all exact Coxeter passed',flush=True)
def cube(u,v):
 tt=T.astype(object);z=(tt,np.zeros_like(tt))
 for ax in range(3):
  p=tuple([ax]+[i for i in range(3) if i!=ax]);inv=np.argsort(p)
  z=mul((u.T,v.T),tuple(a.transpose(p).reshape(35,-1) for a in z))
  z=tuple(a.reshape(35,35,35).transpose(inv) for a in z)
 return z
for u,v in zip(U,V):
 a,b=cube(u,v)
 check(np.array_equal(a,d**3*T.astype(object)) and not np.any(b),'exact cubic')
print('all exact full cubics passed',flush=True)
qa=(U+alpha*V)%m
check(math.gcd(d,m)==1,'denominator odd')
qa=qa*pow(d,-1,m)%m
check(np.array_equal(qa,np.array(W['exact_deck_generators'],dtype=object)%m),'matches finite witness')
verify(np.asarray(qa%2,dtype=np.int64),2)
out={'field_polynomial':[C,B,1],'alpha_modulus':m,'alpha_residue':alpha,'common_denominator':d,'coefficients':[[str(a),str(b)] for a,b in rs],'constant_numerator_generators':U.tolist(),'alpha_numerator_generators':V.tolist(),'scope':'exact quadratic-field and Z2 via odd denominators and simple root, not integer'}
args.output.write_text(json.dumps(out))
print('EXACT QUADRATIC SUCCESS',flush=True)
