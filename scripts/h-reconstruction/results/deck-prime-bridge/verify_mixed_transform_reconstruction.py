"""Exact mixed-transform reconstruction example; positive domain."""
import sympy as s

def replay():
    a,b,c,d,e,f=s.symbols('a b c d e f',positive=True)
    variables=[a,b,c,d,e,f]
    P=[a*b-c*d,a*a+b*b-e*e,c*f+d*f-c*d]
    witness=dict(zip(variables,[3,4,2,6,5,s.Rational(3,2)]))
    assert all(p.subs(witness)==0 for p in P)
    rank=s.Matrix(P).jacobian(variables).subs(witness).rank()
    assert rank==3
    Q=[p.subs({a:3,b:4,f:s.Rational(3,2)}) for p in P]
    G=s.groebner(Q,d,e,c)
    solutions=s.solve(Q,[c,d,e])
    assert set(solutions)=={(2,6,5),(6,2,5)}
    assert all(all(p.subs(dict(zip([c,d,e],v)))==0 for p in Q) for v in solutions)
    assert s.solve(Q+[c-2],[c,d,e])==[(2,6,5)]
    print('local rank',rank,'local dimension',6-rank)
    print(G)
    print('positive solutions',solutions)
    print('PASS one distinguishing coordinate resolves reflection')
if __name__=='__main__':
    replay()
