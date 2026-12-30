"""Generator-only Miller under ERH, with exact cyclic membership."""
from sympy import primerange

def member(x,g,k,n):
    h=g
    for j in range(k):
        t=pow(x,1<<(k-j-1),n)
        if t==n-1:x=x*pow(h,-1,n)%n
        elif t!=1:return False
        h=h*h%n
    return x==1

def test(n,cyclic=True):
    if n<2:return False
    if n%2==0:return n==2
    d=n-1;s=0
    while d%2==0:d//=2;s+=1
    g=1;k=0
    B=min(n,2*n.bit_length()**2+1)
    for a in (primerange(2,B) if cyclic else range(2,B)):
        x=pow(int(a),d,n);y=x;r=0
        if y!=1:
            while r<s and y!=n-1:y=y*y%n;r+=1
            if y!=n-1 or r>=s:return False
            r+=1
        if cyclic:
            if r>k:
                if not member(g,x,r,n):return False
                g,k=x,r
            elif not member(x,g,k,n):return False
    return True

if __name__=='__main__':
    from sympy import isprime,nextprime
    from time import perf_counter
    assert all(test(n)==isprime(n) for n in range(2,10000))
    print('9998 controls passed')
    for n in [1000000007,2305843009213693951,int(nextprime(10**39)),int(nextprime(10**59))]:
        for c in [False,True]:
            t=perf_counter();assert test(n,c);print(len(str(n)),c,round(perf_counter()-t,6),flush=True)
# Actual container replay, seconds (baseline, cyclic):
# 10 digits .001874, .001029
# 19 digits .082283, .013801
# 40 digits .809574, .099257
# 60 digits 3.949029, .603659
# Soundness: the final cyclic subgroup has unique involution -1;
# every prime base power belongs to it by nested membership.
# All composite base powers belong by multiplicativity.
# Passing implies primality under the applicable ERH witness theorem.
# No Lean proof or Qin-Sun complexity claim.
