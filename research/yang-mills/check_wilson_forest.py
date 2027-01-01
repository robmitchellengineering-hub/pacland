"""Exact two-replica checks on a four-edge spatial ring and periodic time.
Finite Z/2 control. No floating point weights or fitted spectrum.
"""
from fractions import Fraction as Q
from itertools import product

signs = (-1, 1)
pair = list(product(signs, repeat=2))
masks = range(16)
steps = 4


def check(flag):
    if not flag:
        raise ArithmeticError("exact check failed")


def single(mask, u, v, r):
    # Gauge fix spatial slices to (1,1,1,u) and (1,1,1,v).
    # Sum all four vertical links by Haar, retaining precisely mask.
    acc = 0
    for t in product(signs, repeat=4):
        cost = sum(t[i] * t[(i+1) % 4] * (u*v if i == 3 else 1) < 0
                   for i in range(4) if (mask >> i) & 1)
        acc += r**cost
    return acc / 16


def trace_power(entry, states, n):
    return sum(prod(entry[seq[j], seq[(j+1) % n]] for j in range(n))
               for seq in product(states, repeat=n)) / len(states)**n


def prod(xs):
    p = 1
    for x in xs:
        p *= x
    return p


def run(r):
    k = {m: {(u,v): single(m,u,v,r) for u in signs for v in signs} for m in masks}
    full = k[15]
    z = trace_power(full, signs, steps)
    # A specified set is absent in a fixed slab. Compare to the one-copy
    # partition function with those interactions deleted, with the rest full.
    for m in masks:
        omitted = 4 - m.bit_count()
        sub = sum(k[m][t[0],t[1]] * prod(full[t[i],t[(i+1) % steps]]
                  for i in range(1,steps)) for t in product(signs,repeat=steps))/16
        check(r**(2*omitted) * sub**2 <= r**omitted * z**2)
    law = {}
    for m in masks:
        def switched(a,b):
            return sum((-1)**(m.bit_count()-s.bit_count()) * r**(2*(4-s.bit_count()))
                       * k[s][a[0],b[0]] * k[s][a[1],b[1]]
                       for s in masks if s & m == s)
        law[m] = {(a,b): switched(a,b) for a in pair for b in pair}
        check(min(law[m].values()) >= 0)
        if m != 15:
            check(len(set(law[m].values())) == 1)
    total = {(a,b): sum(law[m][a,b] for m in masks) for a in pair for b in pair}
    check(all(total[a,b] == full[a[0],b[0]]*full[a[1],b[1]] for a in pair for b in pair))
    check(trace_power(total, pair, steps) == z*z)
    # F and G are spatial loop signs at times 0 and 2.
    forest = {ab: total[ab]-law[15][ab] for ab in total}
    rows = list(product(pair, repeat=steps))
    contributions = 0
    nulled = 0
    for switches in product((0,1), repeat=steps):
        w = [law[15] if a else forest for a in switches]
        num = sum((t[0][0]-t[0][1])*(t[2][0]-t[2][1]) *
                  prod(w[j][t[j],t[(j+1) % steps]] for j in range(steps)) for t in rows)
        if not all(switches[:2]) and not all(switches[2:]):
            check(num == 0)
            nulled += 1
        contributions += num
    cov = contributions / (2*4**steps*z*z)
    ratio = ((1-r)/(1+r))**4
    check(nulled == 9 and cov == 2*ratio**2/(1+ratio**4))
    print(f"r={r} forest_masks=15 deletion_checks=16 double_cut_zeros={nulled} cov={cov}")


if __name__ == "__main__":
    for weight in (Q(9,10), Q(1,2), Q(1,10), Q(1,100)):
        run(weight)
