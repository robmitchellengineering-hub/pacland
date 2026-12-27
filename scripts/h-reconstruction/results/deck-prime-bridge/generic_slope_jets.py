"""Replay calibrated generic slope tests. Python 3.10+, SymPy, assertions on.
The frame comes from the unique reversal-passing liftable assignment, not
from a new independent observation. Verify polynomial faces before using it.
"""
import json
from pathlib import Path
from sympy import Matrix, Poly
from discover import data, tree, sub, fil
from flat_holonomy import T, family, multiply, norm

HERE = Path(__file__).resolve().parent
G = data[1]

def main():
    assert __debug__
    records = json.loads((HERE/'six_directions.json').read_text())['liftable']
    [winner] = [r for r in records if r['reversal']]
    axes = {}
    for e,q in enumerate(winner['edges'],1):
        n = norm(q)
        assert n in (5,13,17)
        k = 11 if n==5 else 2 if n==17 else 1 if q[0]==1 else 4
        assert all(x%2==0 for x in q[1:])
        v = tuple(x//2*(-1 if k==1 else 1) for x in q[1:])
        axes[e] = (k,v)
        axes[-e] = (k,tuple(-x for x in v))
    edges = family(axes,T)
    def evaluate(path):
        q = (1,0,0,0)
        for e in path:
            q = tuple(Poly(x,T).as_expr() for x in multiply(q,edges[e]))
        return q
    for w in G['words']:
        q = evaluate(w)
        assert q[1:]==(0,0,0) and q[0].subs(T,0)==1
    paths = tree(G)
    def jet(w):
        out = [0,0,0]
        for e in sub(paths,w):
            k,v = axes[e]
            out = [a+b*(-1 if k==4 else 1) for a,b in zip(out,v)]
        return out
    J = Matrix([jet([e]) for e in G['generators']])
    R = Matrix([[w.count(e)-w.count(-e) for e in G['generators']] for w in fil(G)])
    assert R*J==Matrix.zeros(36,3)
    assert J.rank()==3 and R.rank()==21
    print('First-order rank 3; rational abelianization rank 4')
    sections = json.loads((HERE/'free_section.json').read_text())
    assert len(sections)==17
    for record in sections:
        w = record['word']
        j = jet(w)
        assert any(j)
        q = evaluate(sub(paths,w))
        assert [x.diff(T).subs(T,0) if hasattr(x,'diff') else 0 for x in q[1:]]==j
        assert all(any(x.subs(T,t)!=0 for x in q[1:]) for t in (3,4,5))
        assert q[0].subs(T,2)>0 and all(x.subs(T,2)==0 for x in q[1:])
        print(record['chord'],j)
    print('PASS 17/17 free-section generators separated; not a subgroup faithfulness proof')

if __name__=='__main__':
    main()
