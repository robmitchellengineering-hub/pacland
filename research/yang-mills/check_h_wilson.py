"""Exact H word builder and Wilson update checks. Set PACLAND_H_ROOT to the checkout with the
deck-prime-bridge replay directory and SymPy, using ordinary Python 3."""
import os
import sys
from fractions import Fraction as Q
from itertools import permutations, product
from math import isqrt
from pathlib import Path
from random import Random

root = Path(os.environ.get("PACLAND_H_ROOT", Path(__file__).resolve().parents[2]))
sys.path.insert(0, str(root / 'scripts/h-reconstruction/results/deck-prime-bridge'))
from discover import inv, reduce
from flat_holonomy import multiply as mul, conjugate as bar, word, norm
from gate_paths import AXES, PATHS, decode
from h_words import representations


def check(test):
    if not test:
        raise ArithmeticError("H / Wilson identity failed")


def price(q):
    den = isqrt(norm(q))
    check(den * den == norm(q) and den > 0)
    return 1 - Q(q[0], den)


def choose_gate(beta):
    """First crossing. A letter is an exact signed axis word, not a coset."""
    if beta < 3:
        raise ValueError("beta >= 3 required")
    w = [1]*3
    q = word(AXES, w)
    check(q == (117,44,0,0))
    while 6*beta*price(q) > 1:
        j = min((1,2,3), key=lambda i: abs(q[i]))
        p = [j]*3
        w = reduce(p+w+inv(p)+inv(w))
        r = word(AXES, w)
        check(price(q)/4 <= price(r) <= price(q)/2)
        check(decode(r) == (w,1))
        q = r
    check(Q(1,24) < beta*price(q) <= Q(1,6))
    return w,q


def orbit(w,q):
    """Orientation preserving signed permutations, counted with multiplicity."""
    matrices = [[0]*3 for _ in range(3)]
    for perm in permutations(range(3)):
        par = (-1)**sum(perm[i]>perm[j] for i in range(3) for j in range(i+1,3))
        for signs in product((-1,1), repeat=3):
            if par*signs[0]*signs[1]*signs[2] != 1:
                continue
            move = {i+1: signs[i]*(perm[i]+1) for i in range(3)}
            alt = [move[abs(a)]*(1 if a>0 else -1) for a in w]
            x = word(AXES,alt)
            check(decode(x) == (alt,1))
            check(x[0] == q[0] and all(x[1+perm[i]] == signs[i]*q[1+i] for i in range(3)))
            for i,j in product(range(3),repeat=2):
                matrices[i][j] += x[i+1]*x[j+1]
    check(all(matrices[i][j] == (8*(norm(q)-q[0]**2) if i==j else 0)
              for i,j in product(range(3),repeat=2)))


def test_link(beta,q,seed=817):
    # Link (0,0) in a periodic 4^4 lattice. The six affected faces share
    # links in the full configuration. No sampling law is used for the identity.
    rng = Random(seed)
    def step(p,a,n):
        t = list(p)
        t[a] = (t[a]+n)%4
        return tuple(t)
    origin = (0,0,0,0)
    faces = [(step(origin,b,n),b) for b in (1,2,3) for n in (0,-1)]
    def energy(U):
        def plaquette(x,b):
            return mul(mul(U[x,0],U[step(x,0,1),b]),
                       bar(mul(U[x,b],U[step(x,b,1),0])))
        return sum(price(plaquette(x,b)) for x,b in faces)
    for _ in range(40):
        U = {(x,a):word(AXES,[rng.choice((-3,-2,-1,1,2,3)) for _ in range(3)])
             for x in product(range(4),repeat=4) for a in range(4)}
        old = energy(U)
        initial = U[origin,0]
        costs = []
        for move in (q,bar(q)):
            U[origin,0] = mul(move,initial)
            costs.append(beta*(energy(U)-old))
        check(sum(costs) == 2*beta*price(q)*(6-old))
        check(min(costs) <= 1)


def main():
    replay = representations()
    for i in AXES:
        a = replay(PATHS[i])
        check(a['slope_2']==AXES[i] and not a['deck'] and not a['free_product'])
        check(decode(tuple(-x for x in AXES[i]))==([i],-1))
    check(word(AXES,[1,1]) == (-7,-24,0,0))
    print("3 H axes reconstructed, signs distinguished")
    for beta in [3,4,8,16,32,64,128]:
        w,q = choose_gate(beta)
        path = [z for i in w for z in (PATHS[i] if i>0 else inv(PATHS[-i]))]
        check(replay(path)['slope_2']==q)
        orbit(w,q)
        test_link(beta,q)
        print(f"beta={beta} letters={len(w)} beta*price={float(beta*price(q)):.9f}"
              " exact orbit=24 Wilson checks=40")


if __name__ == '__main__':
    main()
