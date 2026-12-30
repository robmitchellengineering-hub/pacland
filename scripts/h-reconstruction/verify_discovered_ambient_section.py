"""Direct witness replay independent of the C++ compatibility scan."""
import json
from integral_lift_cut import A,pack,rows,flat,mul,inverse,audit,combine,s,pm
from discover_actual_quotient import qvec
from itertools import product
I=tuple(1<<i for i in range(35))
def comp(a,b):return tuple(mul(a,b))
def pcomp(a,b):return tuple(a[b[i]] for i in range(4))
if __name__=='__main__':
    out=json.load(open('/tmp/h-ambient-coxeter-out.json'))
    witness=next(t for t in out['triples'] if 'witness' in t)
    Ps=[tuple(m) for m in witness['witness']]
    perms=[(1,0,2,3),(0,2,1,3),(0,1,3,2)]
    keys=json.load(open('/tmp/h-ambient-coxeter-action-keys.json'))
    Qs=[keys[i][j] for i,j in enumerate(witness['actions'])]
    deck=[tuple(rows(pack([int(x) for row in a.tolist() for x in row]))) for a in A]
    for P,p,Q in zip(Ps,perms,Qs):
        assert inverse(P)==list(P)
        assert comp(P,P)==I
        assert all(comp(P,deck[h])==comp(deck[pm(p,h)],P) for h in range(16))
        assert audit(flat(P))['fail']==0
        for a in s:
            y=flat(mul(mul(P,rows(a)),P))
            assert qvec(y)==combine(Q,qvec(a))
    e=tuple(range(4));G={e:I};todo=[e]
    while todo:
        p=todo.pop()
        for t,T in zip(perms,Ps):
            k=pcomp(p,t);v=comp(G[p],T)
            if k in G:assert G[k]==v
            else:G[k]=v;todo.append(k)
    assert len(G)==24 and len(set(G.values()))==24
    for p,t in product(G,repeat=2):assert comp(G[p],G[t])==G[pcomp(p,t)]
    for p,h in product(G,range(16)):assert comp(G[p],deck[h])==comp(deck[pm(p,h)],G[p])
    assert len({comp(a,b) for a in G.values() for b in deck})==384
    print(json.dumps({'coherent_ambient_sections':out['coherent_triples'],'generator_stabilizer_checks':630,'generator_quotient_checks':630,'composition_checks':576,'deck_checks':384,'faithful_semidirect_order':384,'generators':witness['witness'],'quotient_columns':Qs},indent=2))
