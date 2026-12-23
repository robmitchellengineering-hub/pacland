"""Exact chart equations; bounded symbolic solving, never infer global failure from timeout."""
import sympy as s

def chart(L,mons,basis,p):
    n=len(basis)
    x=list(s.symbols("x:"+str(n)))
    x[p]=s.S.One
    variables=[v for i,v in enumerate(x) if i!=p]
    polys=L*s.Matrix([x[i]*x[j] for i,j in mons])
    R=sum((v*M for v,M in zip(x,basis)),s.zeros(basis[0].rows))
    # Rabinowitsch variable enforces invertibility over algebraic closure.
    t=s.Symbol("inverse_det")
    eq=[s.expand(f) for f in polys if f!=0]
    eq.append(t*R.det()-1)
    return variables+[t],eq,R

def solve_chart(L,mons,basis,p):
    variables,eq,R=chart(L,mons,basis,p)
    G=s.groebner(eq,*variables,domain=s.QQ)
    if list(G)==[1]:return {"status":"chart_empty"}
    if not G.is_zero_dimensional:return {"status":"positive_dimensional","basis":list(G)}
    sols=s.solve_poly_system(list(G),*variables)
    if sols is None:return {"status":"inconclusive"}
    out=[]
    for sol in sols:
        if not all(v.is_Rational for v in sol):continue
        sub=dict(zip(variables,sol))
        if any(f.subs(sub)!=0 for f in eq):continue
        M=R.subs(sub)
        if M.det()!=0:out.append(M)
    return {"status":"rational_candidates" if out else "no_rational_candidates_returned","matrices":out}
# Run only on small residual systems; determinant expansion and Groebner
# may be expensive. Verify every candidate with original cup and deck data.
# Full projective coverage requires all charts or a proved nonzero pivot.
