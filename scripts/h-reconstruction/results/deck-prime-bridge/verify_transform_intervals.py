"""Independent nonlinear interval-search experiment; floating point, not formal proof."""
import random, math, itertools

F = {'linear': lambda x:x, 'log':math.log, 'square':lambda x:x*x,
     'sqrt':math.sqrt, 'reciprocal':lambda x:1/x}

def generate(seed, planted=True):
    rng=random.Random(seed)
    rows=[]
    for _ in range(12):
        b={f'T{i}':rng.uniform(10,1000) for i in range(10)}
        if planted:
            b['T2']=b['T0']*b['T1']/b['T3']
            b['T6']=math.hypot(b['T4'],b['T5'])
            b['T9']=1/(1/b['T7']+1/b['T8'])
        rows.append({k:(v*(1+rng.uniform(-.0005,.0005)),v*.001) for k,v in b.items()})
    return rows

def search(rows):
    # All built-in transforms are monotone on the positive intervals used here.
    out=set()
    for name,f in F.items():
        transformed=[{k:sorted((f(v-3*u),f(v+3*u))) for k,(v,u) in r.items()} for r in rows]
        for n in (3,4):
            for c in itertools.combinations(sorted(rows[0]),n):
                for tail in itertools.product((1,-1),repeat=n-1):
                    signs=(1,)+tail
                    if all(sum(r[k][0] if s==1 else -r[k][1] for k,s in zip(c,signs))<=0<=sum(r[k][1] if s==1 else -r[k][0] for k,s in zip(c,signs)) for r in transformed):
                        out.add((name,tuple(zip(c,signs))))
    return out

EXPECTED={
    ('log',(('T0',1),('T1',1),('T2',-1),('T3',-1))),
    ('square',(('T4',1),('T5',1),('T6',-1))),
    ('reciprocal',(('T7',1),('T8',1),('T9',-1))),
}

if __name__=='__main__':
    for seed in (11,23,47):
        a=search(generate(seed))
        b=search(generate(seed+100))
        null=search(generate(seed,False))
        assert a==EXPECTED and a&b==EXPECTED and not null
        print(seed,len(a),len(a&b),len(null),sorted(a&b))
    print('PASS three independent seeded interval experiments, held-out and null controls')
