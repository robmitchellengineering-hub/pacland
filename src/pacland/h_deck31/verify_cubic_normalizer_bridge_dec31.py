#!/usr/bin/env python3
"""Join the actual integral cubic observation mod 2 to the recovered rank-35
Lie stabilizer and coherent binary normalizer sections. No integral lift claim.
Run from repository root; --direct additionally checks all 6144 candidates.
"""
import argparse, json,itertools,time
from pathlib import Path
D=Path(__file__).resolve().parents[3]/'docs'/'research'
def read(p):return json.loads((D/p).read_text())
def bits(x):
    while x:
        b=x&-x;yield b.bit_length()-1;x^=b
def comb(vs,x):
    z=0
    for i in bits(x):z^=vs[i]
    return z
def pack(v):return sum((int(x)&1)<<i for i,x in enumerate(v))
def rows(x):return [(x>>(35*i))&((1<<35)-1) for i in range(35)]
def flat(a):return sum(x<<(35*i) for i,x in enumerate(a))
def cols(P):return [sum((r>>i&1)<<j for j,r in enumerate(P)) for i in range(35)]
def mul(a,b):return [comb(b,r) for r in a]
def rank(vs):
    p={}
    for x in vs:
        while x:
            i=x.bit_length()-1
            if i in p:x^=p[i]
            else:p[i]=x;break
    return len(p)
def check(x,m):
    if not x:raise ValueError(m)

def main(direct=False):
    start=time.perf_counter()
    triples=list(itertools.combinations(range(35),3));N=len(triples)
    idx={p:i for i,p in enumerate(triples)}
    raw=read('H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json')['tensor']
    canonical={}
    for key,v in raw:
        p=tuple(map(int,key.split(',')))
        check(len(set(p))==3,'repeated tensor index')
        sign=(-1)**(sum(p[a]>p[b] for a in range(3) for b in range(a+1,3))%2)
        k=tuple(sorted(p));z=sign*v
        check(k not in canonical or canonical[k]==z,'alternation')
        canonical[k]=z
    tensor=sum(1<<idx[k] for k,v in canonical.items() if v&1)
    check(tensor!=0,'zero tensor')
    T=[[0]*35 for _ in range(35)]
    B=[[[0]*35 for _ in range(35)] for _ in range(35)]
    for k,v in idx.items():
        for i,j,l in itertools.permutations(k):
            B[i][j][l]=1<<v
            if tensor>>v&1:T[i][j]|=1<<l
    data=read('H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json')
    S=[pack(v) for v in data['basis']]
    # First establish equality of stored S and derivative kernel of cube.
    eq=[]
    for i,j,k in triples:
        r=sum(1<<(35*a+i) for a in bits(T[j][k]))^sum(1<<(35*a+j) for a in bits(T[i][k]))^sum(1<<(35*a+k) for a in bits(T[i][j]))
        eq.append(r)
    check(rank(eq)==1015 and rank(S)==210,'Lie dimension')
    check(not any((x&r).bit_count()&1 for x in S for r in eq),'Lie mismatch')
    # Then reconstruct the fixed space of S on ALL alternating cubic forms.
    # Rank N-1 plus known nonzero cube fixed by all S proves exact dimension 1.
    piv={}
    for count,X in enumerate(sorted(S,key=int.bit_count),1):
        C=[[j for j in range(35) if X>>(35*j+i)&1] for i in range(35)]
        for i,j,k in triples:
            r=0
            for a in C[i]:r^=B[a][j][k]
            for a in C[j]:r^=B[i][a][k]
            for a in C[k]:r^=B[i][j][a]
            check(not (r&tensor).bit_count()&1,'fixed tensor mismatch')
            while r:
                j=r.bit_length()-1
                if j in piv:r^=piv[j]
                else:piv[j]=r;break
        if len(piv)==N-1:break
    check(len(piv)==N-1,'fixed space not certified one-dimensional')
    print(json.dumps(dict(cube_nonzero_terms=tensor.bit_count(),cube_dimension=N,
        lie_dimension=210,lie_equation_rank=1015,fixed_space_rank=len(piv),
        fixed_space_dimension=N-len(piv),basis_maps_used_for_rank=count,
        seconds=round(time.perf_counter()-start,3))),flush=True)
    # Direct checks as controls, not a replacement for the invariant-line proof.
    I=[1<<i for i in range(35)]
    def test(P):
        check(mul(P,P)==I,'not involution')
        C=cols(P)
        for i in range(35):
            v=[comb([T[a][b] for a in range(35)],C[i]) for b in range(35)]
            for j in range(i+1,35):
                if comb(v,C[j])!=comb(P,T[i][j]):return False
        return True
    deck=[list(map(pack,a)) for a in read('H-INFINITY-DECK-INTEGRAL-ACTIONS.json')['actions']]
    check(len(deck)==16 and all(test(P) for P in deck),'deck tensor control')
    co=read('H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json')
    Ps=co['verifiedWitness']['generators']
    Qs=co['verifiedWitness']['quotient_columns']
    qmask=[sum((int(v)&1)<<f for v,f in zip(row,data['free'])) for row in data['Q']]
    def qvec(x):return sum(((r&x).bit_count()&1)<<i for i,r in enumerate(qmask))
    for P,Q in zip(Ps,Qs):
        check(test(P),'witness cube')
        for a in S:
            y=flat(mul(mul(P,rows(a)),P))
            c=sum(((y>>f)&1)<<i for i,f in enumerate(data['free']))
            check(comb(S,c)==y and qvec(y)==comb(Q,qvec(a)),'witness S/Q')
    print(json.dumps(dict(deck_cubic_checks=16,witness_cubic_checks=len(Ps),
        direct_S_Q_checks=len(Ps)*len(S),inherited_coherent_sections=co['ambient']['coherent_triples'],
        scope='binary cube only; inherited complete family and coherence certificate')),flush=True)
    if direct:
        for g in read('H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json'):
            passed=total=0
            for b in g['branches']:
                e=b['exhaustion'];O=int(e['affine_origin']);F=list(map(int,e['affine_basis']))
                for a in e['actions']:
                    for m in a['masks']:
                        total+=1;passed+=int(test(rows(O^comb(F,m))))
            check(total==passed==2048,'candidate cubic')
            print(json.dumps(dict(permutation=g['p'],candidates=total,passed=passed)),flush=True)

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--direct',action='store_true')
    main(p.parse_args().direct)
