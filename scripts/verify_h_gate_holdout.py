from sympy import primerange
G={5:(1,2),13:(3,2),17:(4,1),29:(5,2)}
def symbol(p,q):
    a,b=G[q]; z=((a*a-b*b)*pow(q,-1,p)%p,2*a*b*pow(q,-1,p)%p); x,y=1,0; n=(p-1 if p%4==1 else p+1)//4
    while n:
        u,v=z
        if n&1:x,y=(x*u-y*v)%p,(x*v+y*u)%p
        z=((u*u-v*v)%p,2*u*v%p);n//=2
    return {(1,0):'1',(p-1,0):'-1',(0,1):'i',(0,p-1):'-i'}[x,y]
def main():
    for q,(a,b) in G.items():
        m=q*(4 if a%2 else 8); table={}; conflicts=0
        for p in primerange(3,1501):
            if p==q:continue
            v=symbol(p,q); k=p%m
            conflicts+=k in table and table[k]!=v;table[k]=v
        good=bad=unknown=0
        for p in primerange(1501,100001):
            if p%m not in table:unknown+=1
            elif table[p%m]==symbol(p,q):good+=1
            else:bad+=1
        print(q,m,len(table),conflicts,good,bad,unknown)
        assert (conflicts,good,bad,unknown)==(0,9353,0,0)
if __name__=='__main__':main()
