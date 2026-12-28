"""Exact H rehearsal on a Z2 Wilson cube. No continuum or SU(N) inference.
Run with PYTHONPATH set to src of PACLAND 9c5c3f703d1e578e029d6b693c34e7d89cf8f7d1.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import product
from math import prod
import json
import sympy as s
from pacland.h_operator_pipeline import recover_operator_system

SIGNS = (-1, 1)


def cube():
    # Bottom and top cycles, then four vertical links. Z2 orientation is immaterial.
    hist = Counter()
    for links in product(SIGNS, repeat=12):
        a, b, c = links[:4], links[4:8], links[8:]
        sides = tuple(a[i]*b[i]*c[i]*c[(i+1) % 4] for i in range(4))
        hist[(prod(a), prod(b)) + sides] += 1
    assert len(hist) == 32 and all(prod(x) == 1 and n == 128 for x,n in hist.items())
    return hist


def source_table(hist, t, mask):
    # Weight proportional to exp(beta * flux), tanh(beta)=t.
    J = {(x,y): F(0) for x,y in product(SIGNS, repeat=2)}
    for flux,count in hist.items():
        J[flux[:2]] += count*prod(1+t*x for i,x in enumerate(flux) if mask & (1 << i))
    return J


def covariance(J):
    Z = sum(J.values())
    A, B, AB = (sum(w*f(x,y) for (x,y),w in J.items()) for f in
                (lambda x,y:x, lambda x,y:y, lambda x,y:x*y))
    return (AB*Z - A*B) / Z**2


def mobius(table):
    a = list(table)
    for i in range((len(a)-1).bit_length()):
        for m in range(len(a)):
            if m & (1<<i):
                a[m] -= a[m ^ (1<<i)]
    return a


def run(hist, k):
    # 1 + t*x proportional to v[x]^2, using v[-1]=1 and v[+1]=k.
    t = F(k*k-1, k*k+1)
    v = {-1: 1, 1: k}
    tables = [source_table(hist,t,m) for m in range(64)]
    values = [covariance(J) for J in tables]
    # Append an independent spectator sign with potential weight 3+z.
    # Its sum is 6 versus 2 when off. Non-normalized answers would change.
    spectators = [{xy:sum((3+z)*w for z in SIGNS)/2 for xy,w in J.items()} for J in tables]
    assert sum(spectators[-1].values()) == 3*sum(tables[-1].values())
    coeff = mobius(values + [covariance(J) for J in spectators])
    assert all(c == 0 for c in coeff[64:])
    assert all(sum(c for m,c in enumerate(coeff[:64]) if m & ~S == 0) == values[S]
               for S in range(64))
    assert {m for m,c in enumerate(coeff) if c} == {60,61,62,63}
    # Opposite faces have no link in common. All four sides are needed here.
    assert values[-1] == t**4*(1-t**2)**2/(1+t**6)**2
    assert sum(abs(c) for c in coeff) > abs(values[-1])

    # Keep the two marked faces active for every evaluation. Invert only
    # over side interactions. Each new term groups four old signed terms.
    fixed = mobius([values[3 | (m<<2)] for m in range(16)])
    assert all(fixed[m] == sum(coeff[(m<<2) | endpoints] for endpoints in range(4))
               for m in range(16))
    assert fixed[:15] == [0]*15 and fixed[15] == values[-1]

    # Training via the enumerated joint law. Split endpoint weights symmetrically.
    J = tables[-1]
    Z = sum(J.values())
    K = {(x,y): w/(Z*v[x]*v[y]) for (x,y),w in J.items()}

    def read(word):
        u = v.copy()
        for letter in reversed(word):
            if letter == 'A':
                u = {x:x*u[x] for x in SIGNS}
            else:
                u = {x:sum(K[x,y]*u[y] for y in SIGNS) for x in SIGNS}
        return sum(v[x]*u[x] for x in SIGNS)

    # Independent held-out path sum. Summing the four side fluxes under
    # product(sides)=x*y gives a factor proportional to 1+t^4*x*y.
    norm = sum(v[x]**2*v[y]**2*(1+t**4*x*y) for x,y in product(SIGNS,repeat=2))

    def path(word):
        total = F(0)
        for states in product(SIGNS, repeat=word.count('T')+1):
            w = prod(v[x]**2 for x in states)
            i = 0
            for letter in word:
                if letter == 'A':
                    w *= states[i]
                else:
                    w *= (1+t**4*states[i]*states[i+1])/norm
                    i += 1
            total += w
        return total

    training = {w:read(w) for n in range(5) for w in product('AT',repeat=n)}
    held = {w:path(w) for n in (5,6) for w in product('AT',repeat=n)}
    result = recover_operator_system('AT',1,training,held)
    assert result['status'] == 'finite_candidate' and not result['universal_certified']
    G,p = result['gram'],result['seed']
    A,T = (result['generators'][name] for name in 'AT')
    E = lambda M: (p.T*G*M*p)[0]
    assert E(T) == 1 and E(A*T*A)-E(A*T)*E(T*A) == s.Rational(values[-1])
    bad = dict(held)
    key = tuple('ATTTA')
    bad[key] += F(1,10000)
    reject = recover_operator_system('AT',1,training,bad)
    assert reject['status'] == 'inconsistent' and key in reject['failures']
    return dict(t=str(t), covariance=str(values[-1]), dimension=G.rows,
                signed_supports={m:str(c) for m,c in enumerate(coeff) if c},
                cancellation_ratio=str(sum(abs(c) for c in coeff)/abs(values[-1])),
                fixed_face_ratio=str(sum(abs(c) for c in fixed)/abs(values[-1])),
                spectator_terms_nonzero=0,training=len(training),held_out=len(held),
                corrupted_word_rejected=''.join(key), universal_certified=False)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError("Assertions must be enabled")
    hist = cube()
    print(json.dumps(dict(model='finite Z2 cube only', link_assignments=sum(hist.values()),
                          cases=[run(hist,k) for k in (2,3,5)]), indent=2))
