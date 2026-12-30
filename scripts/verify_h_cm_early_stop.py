from math import gcd,isqrt,prod
from sympy import primerange,isprime
from verify_h_cm_order_certificate import power
from pacland.h_cm_active_constraints import combine,count
L=(7,11,19,23,31,43,47,59,67,71,79,83)
def partial(m,b):
 f={}
 for q in primerange(2,b+1):
  while m%q==0:f[q]=f.get(q,0)+1;m//=q
 return f
def generate(n,b=13):
 if n<3 or n%2==0:return [],0
 fs={m:partial(m,b) for m in (n-1,n+1)};ws=[];mod=1;res={0};calls=0
 for l in L:
  c=(l+1)//4
  if gcd(n,2*l*c)!=1:continue
  m=n-(1 if pow(n%l,(l-1)//2,l)==1 else -1);u=(-1%n,-pow(c,-1,n)%n);calls+=1
  if power(u,m,n,c)!=(1,0):continue
  f={}
  for q,e in fs[m].items():
   for j in range(e,0,-1):
    x,y=power(u,m//q**(e-j+1),n,c)
    if gcd(n,x-1,y)==1:f[q]=j;break
  F=prod(q**e for q,e in f.items());mm,rr=combine(mod,res,F)
  if count(mm,rr,isqrt(n))<count(mod,res,isqrt(n)):
   ws.append((l,m,f));mod,res=mm,rr
  if not count(mod,res,isqrt(n)):return ws,calls
 return [],calls
if __name__=='__main__':
 p=ok=calls=0
 for n in range(3,3000,2):
  w,k=generate(n);p+=isprime(n);ok+=bool(w);calls+=k
  assert not w or isprime(n)
 print(p,ok,calls)
 assert (p,ok,calls)==(429,323,10067)
# Local equivalent executed in this round. Repository imports not replayed.
# Generator only; verify returned witnesses independently before certification.
