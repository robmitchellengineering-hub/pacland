"""Discover actual Q actions from all surviving integral-reduction normalizers.
Depends on the pinned exhaustive replay (0278fd7e). Run from PACLAND root.
"""
import json
from collections import Counter,defaultdict
from .integral_lift_cut import *
from . import involution_normalizer_exhaust as E
# Q as linear functionals on flattened ambient entries (only for S-members).
qmask=[sum((int(v)&1)<<f for v,f in zip(row,q['free'])) for row in q['Q']]
def qvec(x):return mv(qmask,x)
def rem(x):
    c=sum(((x>>f)&1)<<i for i,f in enumerate(q['free']))
    return x^combine(s,c)
qcols=[qvec(a) for a in s]
K=[combine(s,c) for c in rels(qcols)]
assert len(K)==198
lifts=[]
for j in range(12):
    c,_=E.solve(qcols,1<<j);assert c is not None
    lifts.append(combine(s,c))
assert [qvec(x) for x in lifts]==[1<<j for j in range(12)]

def discover(P,F,p):
    assert len(F)==12
    n=len(F)
    def polys(a,project):
        Ps=E.times(P,a);Fs=[E.times(b,a) for b in F]
        C=project(E.times(Ps,P))
        L=[project(E.times(Ps,b)^E.times(Fs[i],P)^E.times(Fs[i],b)) for i,b in enumerate(F)]
        Q=[[project(E.times(Fs[i],F[j])^E.times(Fs[j],F[i])) for j in range(i)] for i in range(n)]
        return C,L,Q
    def evaluate(poly,m):
        C,L,Q=poly
        while m:
            i=m.bit_length()-1;m^=1<<i;C^=L[i]
            x=m
            while x:
                b=x&-x;C^=Q[i][b.bit_length()-1];x^=b
        return C
    def filter_zero(poly,active):
        C,L,Q=poly
        if not any(L) and not any(x for r in Q for x in r):
            return active if not C else []
        return [m for m in active if evaluate(poly,m)==0]
    # The previous exact 210-basis exhaustion found that only indices 45 and
    # 55 removed candidates in these deterministic 12-bit affine supersets.
    # Recover those same 512 candidates, then apply K tests before replaying
    # full membership on the survivors. If a survivor exists, replay all 210.
    pol=polys(E.I,lambda x:x)
    active=[m for m in range(1<<n) if evaluate(pol,m)==E.I]
    assert len(active)==4096
    for i in [45,55]:active=filter_zero(polys(s[i],rem),active)
    assert len(active)==512
    normalizer_count=len(active)
    desc_history=[]
    for i,a in enumerate(K):
        if not active:break
        prev=len(active)
        active=filter_zero(polys(a,qvec),active)
        if len(active)!=prev:desc_history.append([i,len(active)])
    # Independently filter the possible descenders against all 210 membership
    # tests, rather than silently relying on the previous replay's counts.
    for i,a in enumerate(s):
        if not active:break
        active=filter_zero(polys(a,rem),active)
    pols=[polys(a,qvec) for a in lifts]
    groups=defaultdict(list)
    for m in active:
        action=tuple(evaluate(pol,m) for pol in pols)
        assert len(span(action))==12
        assert all(combine(action,action[i])==1<<i for i in range(12))
        groups[action].append(m)
    out=[]
    for act,ms in groups.items():
        witness=P^combine(F,ms[0])
        assert E.square(witness)==E.I and E.audit(witness)['fail']==0
        assert all(qvec(E.times(E.times(witness,a),witness))==combine(act,qvec(a)) for a in s)
        out.append({'columns':list(act),'count':len(ms),'masks':ms,'example_rows':rows(witness)})
    return {'prior_normalizer_count':normalizer_count,'kernel_filter_history':desc_history,'descenders':len(active),'distinct_actions':len(groups),'actions':out,'affine_origin':str(P),'affine_basis':list(map(str,F))}
E.exhaust=discover
if __name__=='__main__':
    results=[]
    for p in [(1,0,2,3),(0,2,1,3),(0,1,3,2)]:
        r=E.run(p);results.append(r)
        print('completed',p,[(b['exhaustion']['descenders'],b['exhaustion']['distinct_actions']) for b in r['branches']],flush=True)
    open('/tmp/h-quotient-discovery-out.json','w').write(json.dumps(results,indent=2))
