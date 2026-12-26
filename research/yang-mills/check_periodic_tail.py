"""Periodic tail and mixed-form checks. Run with Python 3 and NumPy.

Optional input: an npz archive with R of shape (time, words, words) including
the adjoint mixed entries from one common cutoff. No cutoff certifies a limit.
"""
from fractions import Fraction as F
from itertools import permutations, product
from math import isclose
import argparse
import numpy as np


def schur_steps(matrix, eps):
    """Check every leading extension, preserving the null-space condition."""
    result = []
    for j in range(len(matrix)):
        h = matrix[:j, :j]
        b = matrix[:j, j]
        vals, vecs = np.linalg.eigh(h)
        coeff = vecs.conj().T @ b
        active = vals > eps
        leak = np.linalg.norm(coeff[~active])
        pivot = matrix[j,j].real - np.sum(abs(coeff[active])**2/vals[active])
        result.append((float(leak), float(pivot)))
        if leak > eps or pivot < -eps:
            break
    return result


def inspect(R, q, tol=1e-10):
    R = np.asarray(R, dtype=complex)
    if R.ndim != 3 or R.shape[0] < 5 or R.shape[1] != R.shape[2] or R.shape[1] == 0:
        raise ValueError("Need at least five nonempty square Gram matrices")
    if not (0 < q < 1 and np.isfinite(R).all()):
        raise ValueError("Check q and input finiteness")
    scale = max(1., np.max(abs(R)))
    eps = scale*tol
    adj = R.conj().transpose(0,2,1)
    if np.max(abs(R-adj)) > eps:
        raise ValueError("Non-Hermitian input")
    R = (R+adj)/2
    B = R[:-2]-2*R[1:-1]+R[2:]
    P = B[1:]-q*B[:-1]
    X = R[0]-2*R[2]+R[4]
    Y = B[0]-2*B[1]+B[2]
    margin = (1+q)**2*Y-(1-q)**2*X
    assert np.max(abs(margin-4*(q*P[1]-P[0]))) < 50*eps
    minimum = lambda mats: float(np.linalg.eigvalsh(mats).min())
    for z in (R, B, P[1:]-q*P[:-1], X, Y):
        if minimum(z) < -50*eps:
            raise ValueError("Failed moment positivity or square check")
    b = B.diagonal(axis1=1, axis2=2).real
    weights = 2.**(-np.arange(1,1+b.shape[1]))/(1+np.maximum(0.,b[0]))
    if np.any(weights == 0):
        raise ValueError("Weight underflow. Use higher precision.")
    a = b @ weights
    eig, vectors = np.linalg.eigh(margin)
    ratios = np.divide(a[1:], a[:-1], out=np.full(len(a)-1,np.nan),
                       where=a[:-1] > 50*eps)
    return dict(curvature=a, ratios=ratios, min_margin=float(eig[0]),
                direction=vectors[:,0], schur=schur_steps(margin,50*eps),
                resolution=50*eps)


def exact():
    count = passed = 0
    for q,N,j in product((F(1,3),F(1,2),F(3,4),F(9,10)),range(1,18),range(12)):
        # The final weight allows both very small and visible reverse transitions.
        z = [F(0), F(1,4), F(2,3), F(1), F(5,4)]
        rows = [[F(1),F(1),F(j,40),F(2),F(1,2**(2*j+5))],
                [F(0),F(1,3),F(1,5),F(1),F(0)]]
        B = [[sum(w*(1-x)**2*x**n for x,w in zip(z,r)) for n in range(N+2)]
             for r in rows]
        weights = [F(1,2**(i+1))/(1+r[0]) for i,r in enumerate(B)]
        a = [sum(w*r[n] for w,r in zip(weights,B)) for n in range(N+2)]
        assert 0 < a[0] <= 1
        for r in B+[a]:
            assert all(r[n+2]-2*q*r[n+1]+q*q*r[n] >= 0 for n in range(N))
        if a[N+1] <= q*a[N]:
            passed += 1
            assert all(a[n+1] <= q*a[n] for n in range(N+1))
            for r,w in zip(B,weights):
                m = 4*(q*(r[2]-q*r[1])-(r[1]-q*r[0]))
                assert r[N] <= q**N/w and N*m >= -4*q/w
        count += 1
    assert 0 < passed < count
    print("Exact cases",count,"late passes",passed,"late failures",count-passed)


def controls():
    # Mixed tests. Both diagonal margins pass and a superposition fails.
    v = np.array([[1,1],[1,-1j]],complex)
    R = np.array([v.conj().T @ np.diag([.25**n,.75**n]) @ v for n in range(19)])
    d = inspect(R,.5)
    assert d["min_margin"] < 0 and d["schur"][0][1] > 0 and d["schur"][1][1] < 0
    assert d["ratios"][0] < .5 < d["ratios"][10]
    assert schur_steps(np.array([[0.,1.],[1.,2.]]),1e-12)[-1][0] == 1.
    assert schur_steps(np.array([[1.,1.],[1.,1.]]),1e-12)[-1] == (0.,0.)
    # Gapless model saturating the fourth-order drop.
    f = lambda n: F(2,(n+1)*(n+2))
    b = lambda n: f(n)-2*f(n+1)+f(n+2)
    for n in range(1000):
        assert b(n+1)/b(n) == F(n+1,n+5)
    # A shrinking weight can make a gapless threshold invisible.
    for n in (8,16,32,64):
        s = lambda j: F(1,4)**j + F(1,8)**n * F(3,4)**j
        assert s(n+1) < F(1,2)*s(n)
    print("Mixed, singular, shrinking-weight and 1000 exact gapless controls passed")


def source_check():
    """Exhaust the periodic paths independently of the transfer implementation.

    Reflection about site zero takes the measured site 1 to -1. The source
    difference is O(1)-O(2). All probability and Hessian arithmetic is exact.
    """
    counts = [0,0,0]
    for rows,M in product(([[4,1],[1,2]],[[5,1],[1,5]],[[4,2],[2,3]]),(8,9,10,11,12)):
        obs = (-2,3)
        S = np.array(rows,dtype=object)
        O = np.diag(np.array(obs,dtype=object))
        powS = lambda n: np.linalg.matrix_power(S,n)
        Z = int(np.trace(powS(M)))
        # Integer-weight sums give the coefficients of log Z at zero.
        paths = []
        for path in product(range(2),repeat=M):
            wt = 1
            for i in range(M):
                wt *= rows[path[i-1]][path[i]]
            paths.append((wt,[obs[x] for x in path]))
        assert sum(w for w,_ in paths)==Z
        R = [F(int(np.trace(powS(M-2-n)@O@powS(n+2)@O)),Z) for n in range(M-3)]
        B = [a-2*b+c for a,b,c in zip(R,R[1:],R[2:])]
        assert B==B[::-1]
        for h,q in product(range(M-6),(F(1,4),F(1,2),F(4,5))):
            alpha = beta = cross = 0
            for w,o in paths:
                f = o[-1]-o[-2]
                g = q*(o[h+1]-o[h+2])-(o[h+2]-o[h+3])
                alpha += w*f
                beta += w*g
                cross += w*f*g
            assert alpha == beta == 0
            hessian = F(cross,Z)-F(alpha*beta,Z*Z)
            assert hessian==q*B[h]-B[h+1]
            counts[0 if hessian<0 else 1 if hessian==0 else 2] += 1
    assert counts[0] and counts[2]
    print("Exact mixed source signs (negative, zero, positive)", counts)


def coupled():
    """One spatial site, three loops, S3 permutation representation and site gauge."""
    G = list(permutations(range(3)))
    mul = np.array([[G.index(tuple(a[b[i]] for i in range(3))) for b in G] for a in G])
    inv = (mul==0).argmax(axis=1)
    tr = np.array([sum(i==x for i,x in enumerate(g)) for g in G])
    u = np.array(list(product(range(6),repeat=3)))
    a,b,c = u.T
    face = lambda i,j: tr[mul[mul[i,j],inv[mul[j,i]]]]
    v = face(a,b)+face(b,c)+face(c,a)
    for beta in (.4,1.1,2.,4.):
        w = np.exp(beta*(v-9)/6)
        k = np.zeros((len(u),len(u)))
        for g in range(6):
            y = mul[mul[g,u],inv[g]]
            k += np.exp(beta*(tr[mul[inv[u[:,None,:]],y[None,:,:]]].sum(axis=2)-9)/3)/6
        S = w[:,None]*k*w[None,:]
        lam,V = np.linalg.eigh(S)
        assert lam.min() > -1e-10
        S /= lam[-1]
        t = np.maximum(lam/lam[-1],0)
        # Slice multiplication between two blank steps. m = 2.
        mats = [S @ (o[:,None]*S) for o in (v-6,tr[a]-1,face(a,b)-1)]
        A = np.array([V.T @ o @ V for o in mats])
        for M in (24,36,60):
            # Keep input and output powers separate, including zeros.
            Z = sum(t**M)
            R = []
            for n in range(M//2-1):
                data = A * (t[:,None]**n * t[None,:]**((M-4-2*n)//2))
                h = data.reshape(3,-1)
                R.append(h.conj() @ h.T / Z)
            d = inspect(R,.8,tol=1e-13)
            # Avoid cancellation between nearly equal returns at late time.
            # B_n uses t_i^(M-8-2n) t_k^(2n) (t_i^2-t_k^2)^2.
            X = abs(A)**2 * (t[None,:]**2-t[:,None]**2)**2
            direct = np.array([np.einsum("ijk,j,k->i", X,t**(2*n),t**(M-8-2*n))/Z
                               for n in range(M//2-3)])
            weights = 2.**(-np.arange(1,4))/(1+direct[0])
            safe = direct @ weights
            assert np.max(abs(d["curvature"]-safe)) < 1e-11 and safe.min()>0
            r = safe[1:]/safe[:-1]
            assert np.min(np.diff(r)) > -1e-8
            assert np.max(abs(r*r[::-1]-1)) < 1e-10
            # The original trace is symmetric about its midpoint.
            assert np.max(abs(d["curvature"]-d["curvature"][::-1])) < 1e-11
            print("S3 beta %.1f M %2d  early %.6g  pre-midpoint %.6g  min margin %.6g" %
                  (beta,M,r[0],r[(len(r)-1)//2],d["min_margin"]))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--input")
    parser.add_argument("--q", type=float, default=.8)
    args = parser.parse_args()
    if args.input:
        with np.load(args.input,allow_pickle=False) as data:
            print(inspect(data["R"],args.q))
    else:
        exact()
        controls()
        source_check()
        coupled()
