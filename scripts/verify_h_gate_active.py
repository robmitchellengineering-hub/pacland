from verify_h_gate_blind import G,symbol
from sympy import primerange
from math import gcd

def main():
    for q,(a,b) in G.items():
        m=q*(4 if a%2 else 8)
        t={p%m:symbol(p,q) for p in primerange(3,10001) if p!=q}
        missing={k for k in range(m) if gcd(k,m)==1}-t.keys()
        probes={}
        for p in primerange(10001,100001):
            if p%m in missing: probes.setdefault(p%m,p)
        assert probes.keys()==missing
        for k,p in probes.items(): t[k]=symbol(p,q)
        bad=sum(t.get(p%m)!=symbol(p,q) for p in primerange(100001,200001))
        print(q,sorted(probes.values()),len(missing),len(probes),bad)
        assert bad==0
        assert sorted(probes.values())=={73:[10597],89:[13441]}.get(q,[])
if __name__=='__main__':main()
