"""Exact cyclic word-Gram reconstruction for real symmetric rational generators."""
import sympy as s
from itertools import product

def words(names,d):
    return [w for k in range(d+1) for w in product(names,repeat=k)]

def reconstruct(names,d,moment):
    """moment(word) supplies exact mixed moments; returns candidate on cyclic span."""
    W=words(names,d)
    G=s.Matrix([[s.Rational(moment(u[::-1]+v)) for v in W] for u in W])
    if not G.is_symmetric() or G.is_positive_semidefinite is not True:
        raise ValueError('invalid Gram')
    piv=list(G.rref()[1])
    if not piv: raise ValueError('zero preparation')
    basis=[W[i] for i in piv]
    K=G.extract(piv,piv)
    ops={}
    for a in names:
        C=s.Matrix([[s.Rational(moment(u[::-1]+(a,)+v)) for v in basis] for u in basis])
        M=K.inv()*C
        if K*M!=M.T*K: raise ValueError('not self-adjoint')
        for j,v in enumerate(basis):
            norm=s.Rational(moment(v[::-1]+(a,a)+v))
            if norm!=(M[:,j].T*K*M[:,j])[0]: raise ValueError('span not closed')
        ops[a]=M
    seed=K.inv()*s.Matrix([s.Rational(moment(u[::-1])) for u in basis])
    if (seed.T*K*seed)[0]!=s.Rational(moment(())): raise ValueError('seed outside span')
    return K,ops,seed

if __name__=='__main__':
    A=s.diag(1,2); B=s.Matrix([[0,1],[1,0]]); v=s.Matrix([1,0])
    def moment(w):
        M=s.eye(2)
        for a in w: M=M*{'A':A,'B':B}[a]
        return (v.T*M*v)[0]
    K,ops,seed=reconstruct(('A','B'),1,moment)
    for w in words(('A','B'),5):
        M=s.eye(K.rows)
        for a in w: M=M*ops[a]
        assert (seed.T*K*M*seed)[0]==moment(w)
    print('PASS cyclic word reconstruction')
