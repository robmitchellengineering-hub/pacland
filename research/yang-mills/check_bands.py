"""Exact small examples for the periodic return formulas. Python 3, no packages."""
from fractions import Fraction as F
from itertools import product


def check():
    # We store complex entries as rational pairs.
    t = [F(1), F(1), F(7, 8), F(1, 2), F(0)]
    ij = list(product(range(len(t)), repeat=2))
    cases = 0
    negative = 0
    for m, n, pad, mode in product([1, 2, 3], range(5), [0, 1, 4], range(3)):
        L = (2*n+1)*m + pad
        if L <= (n+2)*m:
            continue
        Z = sum(x**(L+2*m) for x in t)
        def squared(k, i):
            a, b = [(k+i+1, k-i), (k+1, i-2*k), (int((k, i)==(0, 3)), 0)][mode]
            return a*a+b*b
        def trace(j):
            return sum(t[i]**(L-j*m)*t[k]**(j*m)*squared(k, i) for i,k in ij)/Z
        weights = [(t[i]**L*squared(k, i)/Z, (t[k]/t[i])**m) for i,k in ij if t[i]]
        def moment(j):
            return sum(w*z**j for w,z in weights)
        for j in [0, n, n+1, n+2]:
            assert moment(j) == trace(j)
        drop = trace(n)-trace(n+1)
        negative += int(drop < 0)
        if mode == 0:
            paired = sum(t[i]**L*squared(k, i)*(t[k]/t[i])**(m*n)
                         *(1-(t[k]/t[i])**m)*(1-(t[k]/t[i])**pad)
                         for i,k in ij if t[i] > t[k])/Z
            assert paired == drop >= 0
        curvature = drop - trace(n+1) + trace(n+2)
        assert curvature == sum(w*z**n*(1-z)**2 for w,z in weights)
        assert 2*sum(w*z**n*(z-1) for w,z in weights if z>1) <= trace(n+2)
        for r,s in [(F(1,4),F(1,2)),(F(1,2),F(7,8)),(F(7,8),F(99,100))]:
            band = sum(w for w,z in weights if r < z <= s)
            assert r**n*(1-s)**2*band <= curvature
            assert drop <= (r**n+1-s)*trace(0) + band
            def fold(z):
                return 2*z/(1+z*z)
            for order in [0,1,4,11]:
                response = sum(w*(1+z)*(1-fold(z))*fold(z)**order for w,z in weights)
                assert (1-fold(s))*fold(r)**order*band <= response
                assert (order+1)*response <= trace(0)+trace(1)
            cases += 1
    assert negative > 0
    print(f"{cases} exact band comparisons, {4*cases} response tests, {negative} negative unpaired drops. All passed.")


if __name__ == "__main__":
    check()
