from sympy import isprime
from time import perf_counter
def test(n,p):
 if n%p==0:return n==p
 c=(p+1)//4
 def mul(x,y):
  a,b=x;u,v=y;return ((a*u-c*b*v)%n,(a*v+b*u-b*v)%n)
 r=(1,0);a=(0,1);k=n
 while k:
  if k&1:r=mul(r,a)
  a=mul(a,a);k//=2
 return r==((0,1) if pow(n%p,(p-1)//2,p)==1 else (n-1,n-1))
if __name__=='__main__':
 t=perf_counter();bad=[];joint=[];count=0
 for n in range(1000001,2000000,2):
  if isprime(n):continue
  count+=1
  if test(n,19):
   bad.append(n)
   if test(n,43):joint.append(n)
 print(count,bad,joint,perf_counter()-t)
 assert (count,bad,joint)==(429565,[1615681],[])
# Local equivalent executed: 5.399222838999776 seconds.
# Finite holdout only. No deterministic stopping theorem.
