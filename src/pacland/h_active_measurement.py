"""Rank exact pairwise witness measurements for a finite candidate collection."""
from itertools import combinations
from collections import Counter
from .h_distinguishing_word import distinguish

def recommend(models):
    witnesses=set(); equivalent=[]
    for i,j in combinations(range(len(models)),2):
        r=distinguish(*models[i],*models[j])
        if r['status']=='distinguished': witnesses.add(r['word'])
        else: equivalent.append((i,j))
    ranked=[]
    for word in witnesses:
        values=[]
        for A,K,v in models:
            x=v
            for a in reversed(word): x=A[a]*x
            values.append((v.T*K*x)[0])
        counts=Counter(values)
        ranked.append(dict(word=word,values=values,worst_remaining=max(counts.values()),separated_pairs=(len(models)**2-sum(c*c for c in counts.values()))//2))
    ranked.sort(key=lambda r:(r['worst_remaining'],-r['separated_pairs'],len(r['word']),r['word']))
    return ranked,equivalent

def recommend_fibre_measurements(model, costs=None, base_probes=(), identify=False,
                                 state_limit=100000):
    """Exact costed refinement plan for a compiled finite fibre system."""
    from .h_fibre_gluing import plan
    return plan(model, costs, base_probes, identify, state_limit)


if __name__=='__main__':
    import sympy as s
    models=[({'a':s.Matrix([[0,1],[1,k]])},s.eye(2),s.Matrix([1,0])) for k in range(5)]
    ranked,eq=recommend(models)
    assert not eq and ranked[0]['word']==('a',)*3 and ranked[0]['worst_remaining']==1 and ranked[0]['separated_pairs']==10
    ranked,eq=recommend(models+[models[0]])
    assert eq==[(0,5)] and ranked[0]['worst_remaining']==2
    print('PASS five candidates separated; duplicate correctly retained')

