"""Compile signed transform relations into polynomial constraints on positive coordinates.

Exact algebraic encoding, not a certificate that learned relations are true.
"""
from dataclasses import dataclass
import sympy as s

@dataclass
class Compiled:
    variables: dict
    auxiliary: dict
    equations: tuple

def compile_rules(rules):
    rules=list(rules)
    labels=sorted({k for _,coeff in rules for k in coeff})
    x={k:s.Dummy(k,positive=True) for k in labels}
    aux={}
    eq=[]
    for name,coeff in rules:
        if not coeff or any(type(v) is not int or not v for v in coeff.values()):
            raise ValueError("nonzero integer coefficients required")
        if name=='log':
            p=s.prod(x[k]**v for k,v in coeff.items() if v>0)
            q=s.prod(x[k]**(-v) for k,v in coeff.items() if v<0)
            eq.append(p-q)
        elif name=='reciprocal':
            eq.append(sum(v*s.prod(x[j] for j in coeff if j!=k) for k,v in coeff.items()))
        elif name in ('linear','square'):
            eq.append(sum(v*x[k]**(1 if name=='linear' else 2) for k,v in coeff.items()))
        elif name=='sqrt':
            for k in coeff:
                if k not in aux:
                    aux[k]=s.Dummy('root_'+k,positive=True)
                    eq.append(aux[k]**2-x[k])
            eq.append(sum(v*aux[k] for k,v in coeff.items()))
        else:
            raise ValueError('unsupported transform: '+name)
    return Compiled(x,aux,tuple(map(s.expand,eq)))

def finite_candidates(model, observed):
    """Return algebraic candidates, never assert completeness of a general solver."""
    if not observed.keys()<=model.variables.keys():
        raise ValueError('unknown observation')
    known={model.variables[k]:s.Rational(v) for k,v in observed.items()}
    if any(v<=0 for v in known.values()):
        raise ValueError('positive observations required')
    unknown=[v for v in [*model.variables.values(),*model.auxiliary.values()] if v not in known]
    eq=[p.subs(known) for p in model.equations]
    if not unknown:
        return {'status':'verified' if all(p==0 for p in eq) else 'inconsistent','candidates':[]}
    basis=s.groebner(eq,*unknown)
    if list(basis)==[1]:
        return {'status':'inconsistent','candidates':[]}
    if not basis.is_zero_dimensional:
        return {'status':'positive_dimensional_or_unresolved','candidates':[]}
    raw=s.solve(eq,unknown,dict=True)
    out=[]
    for sol in raw:
        if not all(v in sol and sol[v].is_positive is True for v in unknown):
            continue
        if not all(s.simplify(p.subs(sol))==0 for p in eq):
            continue
        out.append({k:s.simplify((known|sol)[v]) for k,v in model.variables.items()})
    return {'status':'candidate_only','candidates':out}

def distinguishing_coordinates(candidates):
    """Rank coordinates by number of distinct exact candidate values."""
    if not candidates:
        return []
    return sorted(((k,len({s.simplify(r[k]) for r in candidates})) for k in candidates[0]),key=lambda t:(-t[1],t[0]))

def compile_finite_fibres(variables, candidates, scopes, candidate_limit=100000):
    """Exact finite-source constraints, beside the polynomial compiler.
    Completeness is relative to the supplied candidate universe and local scopes.
    """
    from .h_fibre_gluing import compile_model
    return compile_model(variables, candidates, scopes, candidate_limit)


def global_compatibility(lifts, coordinate_moduli, scopes, base_modulus=1,
                         norm_bound=None):
    """Finite-fibre measurement discovery with measurement cost = modulus.

    The exact least extending modulus that closes every false join of an
    arbitrary integral observation (arbitrary primitive directions, per-coordinate
    moduli and scope family) via the second-determinantal-divisor criterion. See
    ``h_global_compatibility.discover_measurement``.
    """
    from .h_global_compatibility import discover_measurement
    return discover_measurement(lifts, coordinate_moduli, scopes, base_modulus,
                                norm_bound)


if __name__=='__main__':
    m=compile_rules([('log',dict(a=1,b=1,c=-1,d=-1)),('square',dict(a=1,b=1,e=-1)),('reciprocal',dict(c=1,d=1,f=-1))])
    r=finite_candidates(m,dict(a=3,b=4,f='3/2'))
    assert {(v['c'],v['d'],v['e']) for v in r['candidates']}=={(2,6,5),(6,2,5)}
    assert distinguishing_coordinates(r['candidates'])[:2]==[('c',2),('d',2)]
    print(r)

