from sympy import primitive_root,isprime
from itertools import product

def build(p,d):
 assert isprime(p) and (p-1)%d==0
 w=(p-1)//d; g=int(primitive_root(p)); C=[{pow(g,i+d*j,p) for j in range(w)} for i in range(d)]
 T=[]
 for A in C:
  row=[]
  for B in C:
   counts=[0]*p
   for a,b in product(A,B):counts[(a+b)%p]+=1
   assert all(len({counts[x] for x in S})==1 for S in C)
   row.append(tuple(counts[min(S)]-counts[0] for S in C))
  T.append(row)
 return T,C

def mul(a,b,T,n=None):
 d=len(T);v=[0]*d
 for i,j in product(range(d),repeat=2):
  if a[i] and b[j]:
   for k,c in enumerate(T[i][j]):v[k]+=a[i]*b[j]*c
 return tuple(x%n for x in v) if n else tuple(v)
def power(a,k,T,n):
 r=(-1,)*len(T)
 while k:
  if k&1:r=mul(r,a,T,n)
  a=mul(a,a,T,n);k//=2
 return r
if __name__=='__main__':
 for p,d in [(3,2),(5,4),(41,8),(17,16)]:
  T,C=build(p,d);E=[tuple(int(i==j) for j in range(d)) for i in range(d)]
  assert all(mul((-1,)*d,e,T)==e for e in E)
  assert all(mul(T[i][j],E[k],T)==mul(E[i],T[j][k],T) for i,j,k in product(range(d),repeat=3))
  assert all(T[(i+1)%d][(j+1)%d][(k+1)%d]==T[i][j][k] for i,j,k in product(range(d),repeat=3))
  bad=[];count=0
  for n in range(2,300):
   if n%p==0:continue
   s=next(i for i,S in enumerate(C) if n%p in S);ok=power(E[0],n,T,n)==E[s];count+=1
   assert not isprime(n) or ok
   if ok and not isprime(n):bad.append(n)
  print(p,d,count,bad)
  if p==41:assert not bad
