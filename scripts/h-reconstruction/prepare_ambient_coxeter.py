"""Prepare a compact exact ambient candidate input for the C++ Coxeter scan.
Run after discover_actual_quotient.py and actual_quotient_coherence.py.
"""
import json
from collections import defaultdict
from integral_lift_cut import combine,rows
if __name__=='__main__':
    data=json.load(open('/tmp/h-quotient-discovery-out.json'))
    co=json.load(open('/tmp/h-coherence-out.json'))
    groups=[]
    for r in data:
        G=defaultdict(list)
        for b in r['branches']:
            e=b['exhaustion'];P=int(e['affine_origin']);F=list(map(int,e['affine_basis']))
            for a in e['actions']:
                G[tuple(a['columns'])].extend(rows(P^combine(F,m)) for m in a['masks'])
        assert len(G)==8 and all(len(v)==256 for v in G.values())
        assert all(len(set(map(tuple,v)))==256 for v in G.values())
        groups.append(G)
    keys=[sorted(g) for g in groups]
    with open('/tmp/h-ambient-coxeter-input.txt','w') as f:
        for t in co['triples']:print(*(keys[i].index(tuple(t[i])) for i in range(3)),file=f)
        for i,g in enumerate(groups):
            for k in keys[i]:
                for P in g[k]:print(*P,file=f)
    with open('/tmp/h-ambient-coxeter-action-keys.json','w') as f:json.dump(keys,f)
