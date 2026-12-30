"""Exact bounded-degree relation discovery in a supplied matrix representation."""
import sympy as s
from itertools import product

def relations(ops,d):
    names=tuple(ops); n=next(iter(ops.values())).rows
    basis=[]; cols=[]; rules=[]
    for k in range(d+1):
        for w in product(names,repeat=k):
            M=s.eye(n)
            for a in w: M=M*ops[a]
            v=M.reshape(n*n,1)
            C=s.Matrix.hstack(*cols,v)
            if C.rank()>len(cols): basis.append(w); cols.append(v)
            else:
                c=s.Matrix.hstack(*cols).gauss_jordan_solve(v)[0]
                rules.append((w,[(u,x) for u,x in zip(basis,c) if x]))
    return basis,rules

if __name__=='__main__':
    A=s.diag(1,-1); B=s.Matrix([[0,1],[1,0]])
    for ops in ({'A':A,'B':B},{'A':A,'B':s.diag(2,3)},{'A':s.diag(1,2,3),'B':s.Matrix([[0,1,0],[1,0,1],[0,1,0]])}):
        basis,rules=relations(ops,4)
        def ev(w):
            M=s.eye(next(iter(ops.values())).rows)
            for a in w:M=M*ops[a]
            return M
        for w,rhs in rules: assert ev(w)==sum((c*ev(u) for u,c in rhs),s.zeros(ev(w).rows))
        print(len(basis),len(rules),rules[:4])
