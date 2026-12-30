"""Exact finite atomic spectral reconstruction from normalized moments.
Unsupported symbolic roots are rejected, not approximated.
"""
import sympy as s

def recover(m,r):
    m=list(map(s.Rational,m))
    if r<1 or len(m)<2*r+1 or m[0]!=1: raise ValueError('need normalized moments through 2r')
    H=s.Matrix(r,r,lambda i,j:m[i+j])
    if H.det()==0: raise ValueError('rank assumption fails')
    a=H.inv()*s.Matrix([-m[i+r] for i in range(r)])
    x=s.Symbol('x'); p=x**r+sum(a[i]*x**i for i in range(r))
    roots=s.roots(p,x)
    if len(roots)!=r or any(t.is_real is not True or (t>=0)!=True or (t<=1)!=True for t in roots): raise ValueError('unsupported spectrum')
    nodes=sorted(roots); w=s.Matrix(r,r,lambda i,j:nodes[j]**i).inv()*s.Matrix(m[:r])
    if any((v>0)!=True for v in w) or any(s.simplify(sum(w[j]*nodes[j]**i for j in range(r))-v)!=0 for i,v in enumerate(m)): raise ValueError('inconsistent moments')
    return list(zip(nodes,w))

if __name__=='__main__':
    for r in range(1,9):
        a=[(s.Rational(j+1,r+1),s.Rational(1,r)) for j in range(r)]
        m=[sum(w*x**i for x,w in a) for i in range(2*r+3)]
        assert recover(m,r)==a
        m[-1]+=s.Rational(1,100)
        try: recover(m,r)
        except ValueError: pass
        else: raise AssertionError('bad holdout accepted')
    print('PASS 8 exact reconstructions and 8 corrupted holdouts')
