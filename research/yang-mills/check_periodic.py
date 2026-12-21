"""Numerical regression check for (15). Includes complex insertions and a zero eigenvalue."""
import numpy as np

def check():
    rng = np.random.default_rng(20261221)
    worst = 0.
    both = 0
    for k in range(128):
        d = int(rng.integers(3, 10))
        t = rng.random(d)
        t[0],t[1]=1.,0.
        U,_ = np.linalg.qr(rng.normal(size=(d,d))+1j*rng.normal(size=(d,d)))
        S=(U*t)@U.conj().T
        A=rng.normal(size=(d,d))+1j*rng.normal(size=(d,d))
        M=U.conj().T@A@U
        m=int(rng.integers(1,6))
        L=2*m+int(rng.integers(1,7))
        q=float(rng.uniform(.05,.95))
        power=lambda n: np.linalg.matrix_power(S,n)
        Z=np.trace(power(L)).real
        R=[np.trace(power(L-j*m)@A.conj().T@power(j*m)@A)/Z for j in range(3)]
        lhs=R[1]-R[2]-q*(R[0]-R[1])
        vals=[]
        for i,x in enumerate(t):
            if x == 0: continue
            for j,y in enumerate(t):
                z=(y/x)**m
                item=x**L*abs(M[j,i])**2*(z-q)*(1-z)/Z
                assert item<=0 or q<z<1
                vals.append(item)
        worst=max(worst,float(abs(sum(vals)-lhs)))
        if min(vals)<0<max(vals): both+=1
        np.testing.assert_allclose(sum(vals),lhs,atol=1.e-10,rtol=1.e-11)
    print(f'PASS 128 finite periodic trace identities, {both} with both signs, max absolute discrepancy {worst:.3g}')
if __name__ == '__main__':
    check()
