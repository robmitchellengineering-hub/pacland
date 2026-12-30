"""Shortest distinguishing word for two exact finite linear moment models."""
import sympy as s
from collections import deque

def distinguish(A,K,v,B,L,w):
    if set(A)!=set(B): raise ValueError('labels differ')
    ops={a:s.diag(A[a],B[a]) for a in A}
    seed=v.col_join(w); output=(v.T*K).row_join(-w.T*L)
    basis=s.zeros(seed.rows,0); queue=deque([((),seed)])
    while queue:
        word,x=queue.popleft()
        if (output*x)[0]!=0:
            return {'status':'distinguished','word':word,'difference':(output*x)[0]}
        D=basis.row_join(x)
        if D.rank()==basis.cols: continue
        basis=D
        for a,M in ops.items(): queue.append(((a,)+word,M*x))
    return {'status':'all_word_moments_equal','reachable_rank':basis.cols}

if __name__=='__main__':
    for n in range(2,7):
        A={'a':s.zeros(n)}
        for i in range(n-1): A['a'][i,i+1]=A['a'][i+1,i]=1
        B={'a':A['a'].copy()}; B['a'][n-1,n-1]=1
        K=s.eye(n); v=K[:,0]
        r=distinguish(A,K,v,B,K,v)
        assert len(r['word'])==2*n-1 and r['difference']==-1
        assert distinguish(A,K,v,A,K,v)['status']=='all_word_moments_equal'
        print(n,len(r['word']),r['difference'])
    print('PASS 10 controls')
