"""Finite cyclic *-representation reconstruction from exact supplied moments."""
from itertools import product
import sympy as s

def reconstruct(adjoint, depth, moment):
    names=tuple(adjoint)
    if any(adjoint.get(adjoint[a])!=a for a in names):
        raise ValueError("adjoint must be involutive")
    def star(w): return tuple(adjoint[a] for a in reversed(w))
    def clean(x): return s.simplify(s.expand_complex(x))
    def mat(m): return m.applyfunc(clean)
    W=[w for k in range(depth+1) for w in product(names,repeat=k)]
    G=mat(s.Matrix([[moment(star(u)+v) for v in W] for u in W]))
    if G!=mat(G.H) or G.is_positive_semidefinite is not True:
        raise ValueError("invalid Hermitian Gram")
    piv=list(G.rref()[1])
    if not piv: raise ValueError("zero preparation")
    basis=[W[i] for i in piv]
    K=G.extract(piv,piv)
    inv=K.inv()
    ops={}
    for a in names:
        C=s.Matrix([[moment(star(u)+(a,)+v) for v in basis] for u in basis])
        M=mat(inv*C)
        for j,v in enumerate(basis):
            norm=moment(star(v)+(adjoint[a],a)+v)
            if clean(norm-(M[:,j].H*K*M[:,j])[0])!=0:
                raise ValueError("span not closed")
        ops[a]=M
    for a in names:
        if mat(K*ops[adjoint[a]]-ops[a].H*K)!=s.zeros(K.rows):
            raise ValueError("adjoint mismatch")
    seed=mat(inv*s.Matrix([moment(star(u)) for u in basis]))
    if clean((seed.H*K*seed)[0]-moment(()))!=0:
        raise ValueError("seed mismatch")
    def evaluate(w):
        M=s.eye(K.rows)
        for a in w: M=mat(M*ops[a])
        return clean((seed.H*K*M*seed)[0])
    for u in W:
        for v in W:
            if clean(evaluate(star(u)+v)-moment(star(u)+v))!=0:
                raise ValueError("Gram replay mismatch")
    return K,ops,seed

if __name__=="__main__":
    z=s.I*s.sqrt(38)
    A=s.Matrix([[1,1],[0,1]])
    B=s.Matrix([[1,0],[z,1]])
    ops={"A":A,"B":B,"a":A.H,"b":B.H}
    adj={"A":"a","a":"A","B":"b","b":"B"}
    def moment(w):
        M=s.eye(2)
        for a in w: M=M*ops[a]
        return s.simplify(M[0,0])
    K,R,v=reconstruct(adj,1,moment)
    assert K.rows==2
    for k in range(5):
        for w in product(ops,repeat=k):
            M=s.eye(2)
            for a in w: M=M*R[a]
            assert s.simplify((v.H*K*M*v)[0]-moment(w))==0
    print("PASS complex cyclic star moments")
