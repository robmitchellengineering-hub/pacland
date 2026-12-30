"""Coxeter compatibility of the actually induced quotient actions."""
import json
from collections import Counter
from itertools import product
from integral_lift_cut import combine, A as DECK_A, pack, rows, flat, s, pm
from discover_actual_quotient import qvec,lifts
from involution_normalizer_exhaust import times
def mul(a,b):return tuple(combine(a,x) for x in b)
def braid(a,b):return mul(mul(a,b),a)==mul(mul(b,a),b)
def commute(a,b):return mul(a,b)==mul(b,a)
def solve_quotient(data):
    sets=[]
    for r in data:
        A=Counter()
        for b in r['branches']:
            for a in b['exhaustion']['actions']:A[tuple(a['columns'])]+=a['count']
        sets.append(A)
    a,b,c=sets
    ab={(x,y) for x,y in product(a,b) if braid(x,y)}
    bc={(y,z) for y,z in product(b,c) if braid(y,z)}
    ac={(x,z) for x,z in product(a,c) if commute(x,z)}
    triples=[(x,y,z) for x,y,z in product(a,b,c) if (x,y) in ab and (y,z) in bc and (x,z) in ac]
    # Coxeter generators give a homomorphism S4; deck-intertwining is inherited
    # from actual ambient transporters, but faithful quotient action is checked.
    I=tuple(1<<i for i in range(12))
    def closure(gs):
        G={I};front=[I]
        while front:
            x=front.pop()
            for g in gs:
                y=mul(x,g)
                if y not in G:G.add(y);front.append(y)
        return len(G)
    sizes=Counter(closure(t) for t in triples)
    D=[]
    for a in DECK_A:
        v=pack([int(x) for row in a.tolist() for x in row])
        d=tuple(qvec(times(times(v,l),v)) for l in lifts)
        assert all(qvec(times(times(v,x),v))==combine(d,qvec(x)) for x in s)
        D.append(d)
    assert len(set(D))==16
    perms=[(1,0,2,3),(0,2,1,3),(0,1,3,2)]
    deck_fail=0
    for t in triples:
        for p,g in zip(perms,t):
            for h in range(16):
                if mul(g,D[h])!=mul(D[pm(p,h)],g):deck_fail+=1
    assert not deck_fail
    semidirect=Counter(closure(t+tuple(D[h] for h in [1,2,4,8])) for t in triples)
    return {'unique_action_counts':[len(x) for x in sets],'multiplicities':[dict((str(k),v) for k,v in x.items()) for x in sets],'pair_counts':[len(ab),len(bc),len(ac)],'coherent_triples':len(triples),'image_orders':dict(sizes),'deck_relation_failures':deck_fail,'semidirect_orders':dict(semidirect),'sample_triple':triples[0] if triples else None,'triples':triples}
if __name__=='__main__':
    data=json.load(open('/tmp/h-quotient-discovery-out.json'))
    results=solve_quotient(data)
    print(json.dumps(results,indent=2))
