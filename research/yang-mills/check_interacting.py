"""Regression examples for the periodic Wilson and local form bounds."""
from fractions import Fraction as F
from itertools import product


def check_response():
    count = 0
    for z in [F(0), F(1, 12), F(1, 2), F(9, 10), F(1), F(8, 7), F(4)]:
        b = 2*z/(1+z*z)
        for n in (1, 2, 4, 8):
            for k in (16*n*n, 16*n*n + 1, 64*n*n - 1):
                v = (1+z)*(1-b)*b**k
                short = 3*z**(4*n)*(1-z)**2
                wide = 3*(z**(2*n)-2*z**(4*n+1)+z**(6*n+2))
                assert 0 <= v <= short
                assert (2*n+1)**2*short <= wide
                count += 1
    return count


def check_rows():
    count = 0
    for a in map(F, (1, 2, 5)):
        for raw in product([1/a, F(1), a], repeat=3):
            for u in ((1, 1, 1), (1000, 1, 7), (1, 100, 1)):
                p = [c*v for c, v in zip(raw, u)]
                p = [t/sum(p) for t in p]
                q = [F(v, sum(u)) for v in u]
                # This is the exact minimum over all prediction values.
                cost = sum(i*j/(i+j) for i, j in zip(p, q))
                assert 2*a <= (a+1)**2 * cost
                count += 1
        # Opposite two-point rows attain equality.
        assert 2*a == (a+1)**2*sum(i*j/(i+j) for i,j in
                                  [(1/(1+a),a/(1+a)),(a/(1+a),1/(1+a))])
    return count


def check_periodic():
    import numpy as np
    # Reversible ground-state transform, plus a noncommuting insertion.
    rng = np.random.default_rng(211226)
    count = 0
    for N in (3, 5, 9):
        for _ in range(12):
            v = rng.normal(size=(N, 3))
            K = np.exp(-np.sum((v[:, None]-v[None, :])**2, axis=2)/9)
            w = rng.uniform(.25, 1, size=N)
            Q = w[:, None]*K*w[None, :]
            t, U = np.linalg.eigh(Q)
            t /= t[-1]
            h = abs(U[:, -1])
            # Independent refresh in the stationary probability.
            B = np.eye(N)-np.outer(h, h)
            a = np.max(K[:, None, :]/K[None, :, :])
            c = (a+1)**2/(2*a)
            assert np.linalg.eigvalsh(c*(U*(1-t**2))@U.T-B).min() > -1e-11
            A = rng.normal(size=(N,N))+1j*rng.normal(size=(N,N))
            V = U.T@B@A@U
            Y = U.T@A@U
            q, m, L = .05, 2, 12
            ratio = (t[:, None]/t[None, :])**m
            left = np.sum((ratio>q)*(ratio<=.99)*abs(V)**2*t**L)
            right = 2*c*np.sum(t**L*(1-q**(2/m)*t**2)*np.sum(abs(Y)**2,axis=0))
            assert left <= right+1e-10
            count += 1
    return count


if __name__ == "__main__":
    print(check_response(), "exact periodic comparisons")
    print(check_rows(), "exact row comparisons and three equality cases")
    print(check_periodic(), "finite matrix form and band checks")
