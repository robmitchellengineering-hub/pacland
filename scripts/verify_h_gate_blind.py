from sympy import primerange
G={5:(1,2),13:(3,2),17:(4,1),29:(5,2),37:(1,6),41:(5,4),73:(8,3),89:(8,5)}
def symbol(p,q):
 a,b=G[q]; z=((a*a-b*b)*pow(q,-1,p)%p,2*a*b*pow(q,-1,p)%p); x,y=1,0; n=(p-1 if p%4==1 else p+1)//4
 while n:
  u,v=z
  if n&1:x,y=(x*u-y*v)%p,(x*v+y*u)%p
  z=((u*u-v*v)%p,2*u*v%p);n//=2
 return {(1,0):'1',(p-1,0):'-1',(0,1):'i',(0,p-1):'-i'}[x,y]
def main():
 for q,(a,b) in G.items():
  train=[(p,symbol(p,q)) for p in primerange(3,10001) if p!=q]
  for m in range(2,801):
   t={}
   for p,v in train:
    if p%m in t and t[p%m]!=v:break
    t[p%m]=v
   else:break
  else:raise AssertionError('no modulus')
  counts=[0,0,0]
  for p in primerange(10001,100001):
   counts[2 if p%m not in t else int(t[p%m]!=symbol(p,q))]+=1
  print(q,a,b,m,len(t),counts)
  assert m==q*(4 if a%2 else 8) and counts[1]==0
if __name__=='__main__':main()
