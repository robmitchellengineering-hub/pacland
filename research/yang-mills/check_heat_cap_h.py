"""Run with PYTHONPATH=src from the H pipeline at 9c5c3f703d1e578e029d6b693c34e7d89cf8f7d1.
Synthetic exact two-mode regression. No Wilson measurements or continuum claims.
"""
from itertools import product
import sympy as s
from pacland.h_operator_pipeline import recover_operator_system


def moments(lengths):
    # C = diag(1,4), T = exp(-log(2) C), v = (1,1)
    return {w: sum(c**w.count('C') * s.Rational(1, 2)**(c*w.count('T'))
                   for c in (1, 4))
            for k in lengths for w in product('CT', repeat=k)}


def check():
    out = recover_operator_system('CT', 1, moments(range(5)), moments([5, 6]))
    assert out['status'] == 'finite_candidate' and not out['universal_certified']
    K, v = out['gram'], out['seed']
    C, T = (out['generators'][name] for name in 'CT')
    I = s.eye(K.rows)

    def form(M):
        return (v.T*K*M*v)[0]

    b = s.Rational(3, 8)
    # Linear interpolation of min(c,2) at 1 and 4.
    cap = (C + 2*I)/3
    assert (C-I)*(C-4*I) == s.zeros(K.rows)
    modewise = b*form(cap)
    heat = form(I-T)
    aggregate = b*min(form(C), 2*form(I))
    assert (modewise, heat, aggregate) == (s.Rational(9,8), s.Rational(23,16), s.Rational(3,2))
    print(out['status'], out['heldout_count'], 'held out, modewise <= heat < aggregate',
          modewise, heat, aggregate)


if __name__ == '__main__':
    check()
