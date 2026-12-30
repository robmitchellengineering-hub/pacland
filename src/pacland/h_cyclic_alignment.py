from math import gcd

def align(m, pairs):
    if m<2: raise ValueError('modulus')
    a,L=0,1
    for x,y in pairs:
        d=gcd(x,m)
        if y%d:return None
        q=m//d
        b=(y//d*pow(x//d,-1,q))%q if q>1 else 0
        h=gcd(L,q)
        if (b-a)%h:return None
        t=((b-a)//h*pow(L//h,-1,q//h))%(q//h) if q//h>1 else 0
        a=(a+L*t)%(L*(q//h));L*=q//h
    if gcd(a,L)!=1:return None
    return a,L

if __name__=='__main__':
    count=0
    for m in range(2,26):
        for x in range(m):
            for y in range(m):
                for z in range(m):
                    pairs=[(x,y),(1,z)]
                    r=align(m,pairs)
                    expected=[u for u in range(m) if gcd(u,m)==1 and all((u*i-j)%m==0 for i,j in pairs)]
                    actual=[] if r is None else [u for u in range(m) if gcd(u,m)==1 and u%r[1]==r[0]]
                    assert actual==expected
                    count+=1
    print(count,'controls passed')
# Actual container output: 105624 controls passed.
# Result (a,L) describes units u modulo m satisfying u=a mod L.
# Controls include a unit anchor; unanchored ambiguity needs separate regression.
