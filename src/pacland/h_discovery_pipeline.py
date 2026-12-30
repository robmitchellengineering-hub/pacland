"""Bridge transform discovery to exact reconstruction, with independent validation."""
from .h_circuits import transform_search, parse
from .h_constraint_compiler import compile_rules, finite_candidates, distinguishing_coordinates
import math

F={'linear':lambda x:x,'log':math.log,'square':lambda x:x*x,'sqrt':math.sqrt,'reciprocal':lambda x:1/x}

def validate_rule(name, coeff, rows, multiple=3):
    tested=0
    for row in rows:
        if not coeff.keys()<=row.keys():
            continue
        bounds=[]
        for k,c in coeff.items():
            v,u=row[k]
            lo,hi=v-multiple*u,v+multiple*u
            if lo<=0:
                return False,tested
            a,b=sorted((c*F[name](float(lo)),c*F[name](float(hi))))
            bounds.append((a,b))
        tested+=1
        lo=sum(a for a,b in bounds)
        hi=sum(b for a,b in bounds)
        if not lo<=0<=hi:
            return False,tested
    return True,tested

def discover_reconstruct(training, validation, observed, min_support=4, multiple=3):
    if len(validation)<min_support:
        raise ValueError('independent validation rows required')
    if any(r in training for r in validation):
        raise ValueError('validation must not repeat training rows')
    found=transform_search(training,min_support=min_support,multiple=multiple)
    train=[parse(r) for r in training]
    held=[parse(r) for r in validation]
    accepted=[]
    rejected=[]
    for name,group in found.items():
        for rule in group['rules']:
            coeff=rule['coefficients']
            ok1,n1=validate_rule(name,coeff,train,multiple)
            ok2,n2=validate_rule(name,coeff,held,multiple)
            item=dict(transform=name,coefficients=coeff,training_support=n1,validation_support=n2)
            (accepted if ok1 and ok2 and min(n1,n2)>=min_support else rejected).append(item)
    result=dict(accepted=accepted,rejected=rejected,evidence='interval-compatible empirical candidates; not universal identities')
    if not accepted:
        return dict(result,status='no_validated_candidates')
    model=compile_rules((r['transform'],r['coefficients']) for r in accepted)
    if not observed.keys()<=model.variables.keys():
        return dict(result,status='observations_outside_discovered_system')
    solved=finite_candidates(model,observed)
    return dict(result,**solved,distinguishing_coordinates=[(k,n) for k,n in distinguishing_coordinates(solved['candidates']) if k not in observed and n>1])
