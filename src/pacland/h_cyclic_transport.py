"""Exact transport of marked cyclic representations, including preparation and metric."""
import sympy as s

def transport(A,K,v,B,L,w):
    if set(A)!=set(B) or K.shape!=L.shape: return None
    n=K.rows
    X=v; Y=w; i=0
    while i<X.cols:
        for a in A:
            x=A[a]*X[:,i]; y=B[a]*Y[:,i]
            D=X.row_join(x)
            if D.rank()>X.cols: X=D; Y=Y.row_join(y)
        i+=1
    if X.cols!=n or Y.rank()!=n: return None
    P=Y*X.inv()
    if P.T*L*P!=K or P*v!=w or any(B[a]*P!=P*A[a] for a in A): return None
    return P

if __name__=='__main__':
    for n in range(2,7):
        A={'a':s.diag(*range(n)), 'b':s.ones(n)}; K=s.eye(n); v=K[:,0]
        Q=s.eye(n); Q[0,1]=2
        B={a:Q*M*Q.inv() for a,M in A.items()}; L=Q.inv().T*Q.inv(); w=Q*v
        assert transport(A,K,v,B,L,w)==Q
        assert transport(A,K,v,B,L,2*w) is None
        assert transport(A,K,v,B,2*L,w) is None
        print(n,'PASS transport, preparation and metric controls')
