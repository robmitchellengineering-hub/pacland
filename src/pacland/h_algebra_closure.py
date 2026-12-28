"""Finite rational matrix algebra closure and multiplication coordinates."""
import sympy as s

def build(ops):
    if not ops: raise ValueError('generators required')
    n=next(iter(ops.values())).rows
    if any(a.shape!=(n,n) for a in ops.values()): raise ValueError('shape')
    basis=[s.eye(n)]; words=[()]; C=basis[0].reshape(n*n,1); i=0
    while i<len(basis):
        for name,a in ops.items():
            b=basis[i]*a; v=b.reshape(n*n,1); D=C.row_join(v)
            if D.rank()>C.cols:
                basis.append(b); words.append(words[i]+(name,)); C=D
        i+=1
    def coords(a): return C.gauss_jordan_solve(a.reshape(n*n,1))[0]
    table=[[coords(a*b) for b in basis] for a in basis]
    center=s.Matrix.vstack(*[s.Matrix.hstack(*[coords(a*b-b*a) for a in basis]) for b in ops.values()]).nullspace()
    return basis,words,table,center

if __name__=='__main__':
    for ops in [{'A':s.diag(1,-1),'B':s.Matrix([[0,1],[1,0]])},{'A':s.diag(1,2,3)},{'A':s.diag(1,2,3),'B':s.Matrix([[0,1,0],[1,0,1],[0,1,0]])}]:
        b,w,t,z=build(ops); d=len(b)
        for i in range(d):
            for j in range(d):
                assert sum((t[i][j][k]*b[k] for k in range(d)),s.zeros(b[0].rows))==b[i]*b[j]
        print(d,len(z),d*d)
