"""Run with Python 3 and NumPy. Finite checks, not evidence of continuum uniformity."""
from itertools import permutations, product
from fractions import Fraction as F
from math import cos, exp, pi, tanh
import numpy as np

def exact():
    # Three integer PSD kernels and arbitrary asymmetric insertions.
    count = 0
    for rows in ([[4,1],[1,2]], [[3,1,1],[1,3,1],[1,1,3]], [[2,2],[2,2]]):
        s = np.array(rows, dtype=object)
        d = len(s)
        for m, extra, seed in product((1,2,3), (2,4), range(9)):
            n = 6*m+extra
            power = lambda k: np.linalg.matrix_power(s,k)
            a = np.array([[(i*i+7*j+seed*(i+1)*(j+2))%11-5
                           for j in range(d)] for i in range(d)], dtype=object)
            t, b = power(m),power(extra//2)
            x = (a@t@t-t@t@a)@b
            y = (a@t@t-2*t@a@t+t@t@a)@b
            r = [np.trace(power(n-(2+k)*m)@a.T@power(k*m)@a) for k in range(5)]
            assert (x*x).sum() == r[0]-2*r[2]+r[4]
            assert (y*y).sum() == r[0]-4*r[1]+6*r[2]-4*r[3]+r[4]
            assert (x*power(n//2)).sum() == 0
            count += 1
    print(count, "exact matrix cases")

def cyclic():
    count = 0
    for n, x in product(range(2,101), (0.1,0.5,1.,2.,4.,8.)):
        w = [exp(x*cos(2*pi*i/n)) for i in range(n)]
        r = np.fft.fft(w).real / sum(w)
        assert r.min() >= -1e-12
        assert r[1:].max() <= tanh(x) + 1e-12
        assert abs(r[1:].max()-r[1]) < 1e-12
        count += 1
    print(count, "cyclic kernels")

def controls():
    # Testing the basis vectors alone can hide a slow eigenvector.
    q = F(1,2)
    def p(z):
        return (1+q)**2*(1-z)**4-(1-q)**2*(1-z*z)**2
    assert p(F(3,4)) < 0 < (p(F(1,4))+p(F(3,4)))/2
    assert p(1) == p(q) == 0
    # The probability density 2(1-z) on [0,1] has no gap at 1.
    def mom(n):
        return F(2,(n+1)*(n+2))
    def ratio(n):
        a,b,c,d,e = (mom(n+k) for k in range(5))
        return (a-4*b+6*c-4*d+e)/(a-2*c+e)
    assert ratio(0) > F(1,9) > ratio(32) > ratio(128) > 0
    # A single high Casimir mode mixed into a zero mode refutes the uncapped lift.
    assert min(0+4,2+2) == 4 and min(0,2)+min(4,2) == 2
    assert 1-exp(-4) < 2*(1-exp(-2))
    print("Mixed-state, gapless and minimum-order controls passed")

def nonabelian():
    # One spatial site with three loops. The temporal site gauge is averaged.
    group = list(permutations(range(3)))
    mult = np.array([[group.index(tuple(a[b[i]] for i in range(3)))
                      for b in group] for a in group])
    inv = (mult == 0).argmax(axis=1)
    fix = np.array([sum(i==x for i,x in enumerate(g)) for g in group])
    u = np.array(list(product(range(6), repeat=3)))
    a,b,c = u.T
    def face(i,j):
        return fix[mult[mult[i,j], inv[mult[j,i]]]]
    v = face(a,b)+face(b,c)+face(c,a)
    assert len(set(v)) > 1
    rng = np.random.default_rng(27)
    count = 0
    for beta in (0.4,1.1,2.0):
        w = np.exp(beta*(v-9)/6)
        k = np.zeros((len(u),len(u)))
        for g in range(6):
            y = mult[mult[g,u],inv[g]]
            k += np.exp(beta*(fix[mult[inv[u[:,None,:]],y[None,:,:]]].sum(axis=2)-9)/3)/6
        Q = w[:,None]*k*w[None,:]
        lam,V = np.linalg.eigh(Q)
        assert lam.min() > -1e-10 and np.allclose(Q,Q.T)
        s = Q/lam[-1]
        l = np.maximum(lam/lam[-1],0)
        def power(d):
            return (V*(l**d))@V.T
        for m,M in product((2,3),(23,30)):
            t = np.linalg.matrix_power(s,m)
            A = (s * (v-6)) @ np.linalg.matrix_power(s,m-1)
            A = A + 0.2j * ((fix[a]-1)[:,None]*t)
            A += 0.01*rng.normal()*t
            Z = np.trace(np.linalg.matrix_power(s,M))
            B = power((M-6*m)/2)/np.sqrt(Z)
            X = (A@t@t-t@t@A)@B
            Y = (A@t@t-2*t@A@t+t@t@A)@B
            r = np.array([np.trace(np.linalg.matrix_power(s,M-(j+2)*m)
                  @A.conj().T@np.linalg.matrix_power(s,j*m)@A)/Z for j in range(5)])
            assert abs(np.vdot(X,X)-r@[1,0,-2,0,1]) < 2e-10
            assert abs(np.vdot(Y,Y)-r@[1,-4,6,-4,1]) < 2e-10
            # Reflect the normalized reference kernel to the negative constant.
            W = power(M//2)
            W /= np.linalg.norm(W)
            e = np.ones_like(W)/len(W)
            assert abs(np.vdot(W,X)) < 1e-10
            F0 = X-(W+e)*np.vdot(W+e,X)/(1+np.vdot(W,e))
            assert abs(np.vdot(F0,e)) < 1e-10
            assert abs(np.linalg.norm(F0)-np.linalg.norm(X)) < 1e-10
            count += 1
    print(count, "coupled S3 cases on 216 slice configurations")

if __name__ == "__main__":
    exact()
    cyclic()
    controls()
    nonabelian()
