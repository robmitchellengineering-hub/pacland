import random
import sympy as s
from itertools import combinations
from sparse_polarized_lift import sparse_lift

def test_sparse_against_direct():
    rng=random.Random(17)
    for n in range(3,7):
        ps=list(combinations(range(n),2))
        for trial in range(10):
            mu=s.Matrix(2,len(ps),lambda i,j:rng.randint(-3,3))
            target=s.Matrix(2,len(ps),lambda i,j:rng.randint(-3,3))
            B=[s.Matrix(n,n,lambda i,j:rng.randint(-3,3)) for _ in range(4)]
            L,mons=sparse_lift(mu,target,B)
            K=s.Matrix.hstack(*mu.nullspace())
            for _ in range(3):
                x=[rng.randint(-3,3) for _ in B]
                R=sum((a*M for a,M in zip(x,B)),s.zeros(n))
                W=s.Matrix([[R[p,a]*R[q,b]-R[q,a]*R[p,b] for a,b in ps] for p,q in ps])
                assert L*s.Matrix([x[i]*x[j] for i,j in mons])==s.Matrix(list(target*W*K))
if __name__=="__main__":
    test_sparse_against_direct()
    print("exact regression passed")
# Session independently checked 3710 exterior-square coefficient evaluations
# using BigInt. This full Python regression is not yet executed.
