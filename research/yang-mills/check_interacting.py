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


def check_blank_margin():
    """Test the output cancellation in (47) before the cubic comparison."""
    import numpy as np
    rng = np.random.default_rng(221226)
    count = 0
    for size, b in product((2, 4, 7), (1, 2)):
        for _ in range(8):
            y = rng.uniform(.1, 1, (size, size))
            S = y @ y.T + np.eye(size)
            t, V = np.linalg.eigh(S)
            S /= t[-1]
            t /= t[-1]
            h = V[:, -1]
            D = np.eye(size) - np.outer(h, h)
            c = 1/(1-t[-2]**2)
            m, M = 8*b, 32*b
            L = M - 2*m
            U = np.linalg.matrix_power(S, m-b) * np.exp(2j*np.pi*rng.random(S.shape))
            A = np.linalg.matrix_power(S, b) @ U
            Z = np.sum(t**M)
            weights = abs(V.T @ A @ V)**2 * t**L / Z
            R = weights.sum()
            loss = (weights * (1-t[:, None]**2)).sum()
            removed = (weights * t[:, None]**(-2*b)).sum()
            ratio = np.sum(t**(M-2*b))/Z
            assert abs(removed - (abs(V.T @ U @ V)**2 * t**L).sum()/Z) < 1e-10
            assert removed <= ratio + 1e-10
            W = (abs(V.T @ D @ A @ V)**2 * t**L).sum()/Z
            assert W <= 2*c*loss + 1e-10
            assert loss <= R*np.log(ratio/R)/b + 1e-10
            count += 1
    return count


def check_cover():
    """Trace per coordinate and log determinant on translated block covers.

    These matrices test the covering argument, not a Wilson simulation.
    A signed block flips the translation, as in the oriented rows.
    """
    import numpy as np

    def plate(n):
        a = np.eye(n)
        shift = np.roll(a, 1, axis=1)
        f = a - shift + 0.125 * (a - shift @ shift)
        r = a[(-np.arange(n)) % n]
        # This map has a reflected output block. Its Gram commutes with shifts.
        form = np.vstack((f, (a + shift) @ r / 3))
        return a + form.T @ form

    count = 0
    for n, mult, eta in product((3, 5, 7, 11), (2, 3, 4), (0.2, 0.7)):
        m = n * mult
        L = np.tile(np.eye(n), (mult, 1))
        M, H = plate(n), plate(m)
        assert np.allclose(H @ L, L @ M, rtol=0, atol=1e-12)
        def price(A):
            d = np.arange(len(A))
            dist = np.abs(d[:, None] - d[None, :])
            return np.max((np.abs(A)*np.exp(eta*np.minimum(dist, len(A)-dist))).sum(1))
        X = max(price(M), price(H))
        alpha = 1/X
        A, U = np.eye(n) - M/X, np.eye(m) - H/X
        J = int(eta*n/2)
        for k in range(1, 10):
            x, y = np.linalg.matrix_power(A, k), np.linalg.matrix_power(U, k)
            assert np.max(np.abs(np.diag(y @ L @ L.T) - np.diag(y))) <= 2**k*np.exp(-eta*n)+1e-12
            assert abs(np.trace(x)/n - np.trace(y)/m) <= 2**k*np.exp(-eta*n)+1e-12
        err = abs(np.linalg.slogdet(M)[1]/n - np.linalg.slogdet(H)[1]/m)
        assert err <= 2*np.exp(-(1-np.log(2)/2)*eta*n)+2*np.exp(-alpha*(J+1))/(alpha*(J+1))+1e-12
        count += 1
    return count


def check_reset():
    """Use rational nonlinear payments, zero divided differences and unequal resets."""
    count = 0
    for n in range(1, 6):
        for e in product((F(-1, 8), F(0), F(1, 5)), repeat=n):
            d, z, t = [7], [F(0)]*(n+1), F(0)
            for i in range(n):
                d.append(d[-1]*(3+2*(i % 2)))
            for i in reversed(range(n)):
                z[i] = z[i+1] + e[i]
            direct, via = F(0), F(0)
            for i in range(n):
                x, y = 4+i+z[i+1], F(4+i)
                direct += d[i]**4*(x*x-y*y)
                via += t*e[i]
                t += d[i]**4*(x+y)
            assert direct == via
            count += 1
    return count


def check_clusters():
    """Check the displacement moment and the single-position product rule."""
    from math import prod

    # Translate a signed three-site stencil through the periodic seam.
    count = 0
    for n in (31, 47, 59):
        for o in range(n):
            x = [(i-o+n//2) % n - n//2 for i in range(n)]
            a = {(o-2) % n: -2, o: 1, (o+1) % n: 1}
            D = lambda i, j: min((i-j) % n, (j-i) % n)**2
            moment = -sum(D(i, j)*a[i]*a[j] for i in a for j in a)
            assert moment == 2*sum(x[i]*a[i] for i in a)**2
            count += 1
    # Exact polynomials at zero, including repeated positions and vanishing values.
    for l in range(1, 6):
        for f in product(((0, 1), (1, -2), (-1, 0), (0, 0)), repeat=l):
            z, j = 1, 0
            for a, b in f:
                z, j = z*a, j*a + z*b
            terms = [b*prod(a for k,(a,_) in enumerate(f) if k != i)
                     for i,(_,b) in enumerate(f)]
            assert j == sum(terms)
            assert abs(z)+sum(map(abs,terms)) <= (1+2*l)*prod(
                max(abs(a), F(abs(b),2)) for a,b in f)
            count += 1
    return count


def check_time_sum():
    """Enumerate stationary binary paths including both end neighbours."""
    count = 0
    for x in (F(0), F(1, 4), F(3, 5), F(9, 10)):
        b = x/(1+x*x)
        for n in range(1, 7):
            variance, cost = F(0), F(0)
            for path in product((-1, 1), repeat=n+2):
                prob = F(1, 2)
                for i in range(1, n+2):
                    prob *= (1+x*path[i-1]*path[i])/2
                variance += prob*sum(path[1:-1])**2
                cost += prob*sum((path[i]-b*(path[i-1]+path[i+1]))**2
                                 for i in range(1, n+1))
            assert variance == n+2*sum((n-j)*x**j for j in range(1, n))
            assert cost == n*(1-x*x)/(1+x*x)
            assert cost/variance >= (1-x)**2/(1+x*x)
            count += 1
    return count


def check_excited_band():
    """Sum every product eigenstate and compare to the geometric formula."""
    from math import prod
    x, y = F(1, 2), F(3, 8)
    count = 0
    for n in range(1, 6):
        for p in (4, 7, 12):
            d = 1+x**p+y**p+(x*y)**p
            mass = {x: F(0), y: F(0)}
            for state in product((F(1), x, y, x*y), repeat=n):
                first = next((s for s in state if s != 1), None)
                if first not in mass:
                    continue
                other = y if first == x else x
                u = prod(state)
                v = (u/first)*other
                mass[first] += u**(p-2)*u*v/d**n
                if F(2, 3) < v/u <= F(4, 5):
                    assert u <= x and u**(p-2) <= x**(p-3)*u
            for i, j in ((x,y), (y,x)):
                assert mass[i] == i**(p-1)*j*(1-d**(-n))/(d-1)
            count += 1
    return count


if __name__ == "__main__":
    print(check_time_sum(), "exact stationary time-sum checks")
    print(check_excited_band(), "exact two-bit product spectra")
    print(check_clusters(), "translated moments and exact cluster products")
    print(check_reset(), "exact nonlinear reset comparisons")
    print(check_cover(), "covering matrices and normalized determinants")
    print(check_blank_margin(), "blank interval and thermal trace checks")
    print(check_response(), "exact periodic comparisons")
    print(check_rows(), "exact row comparisons and three equality cases")
    print(check_periodic(), "finite matrix form and band checks")
