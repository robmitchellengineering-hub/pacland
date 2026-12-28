"""Exact regression tests for ordered returns. No Wilson data or Lean build."""
from fractions import Fraction as F
from itertools import product
import unittest


def margin(q, x, y, z):
    return (x - 2*y + z) - (1-q)*(x-y)


def readings(atoms, n=0):
    return tuple(sum(w*t**(n+j) for t, w in atoms) for j in range(3))


class OrderedReturns(unittest.TestCase):
    def test_identity(self):
        grid = [F(i, 5) for i in range(-3, 6)]
        for q, x, y, z in product(grid, repeat=4):
            self.assertEqual(margin(q, x, y, z), q*(x-y) - (y-z))

    def test_mixed_direction(self):
        # T=diag(1/4,3/4); two preparations (1,1),(1,-1).
        q = F(1, 2)
        def check(a, b, n=0):
            atoms = [(F(1,4), (a+b)**2), (F(3,4), (a-b)**2)]
            return margin(q, *readings(atoms, n))
        self.assertEqual(check(1,0), F(1,8))
        self.assertEqual(check(0,1), F(1,8))
        self.assertEqual(check(1,-1), -F(1,4))
        self.assertLess(check(1,0,2), 0)

    def test_vacuum_and_offsets(self):
        for n in range(12):
            for i in range(11):
                t, q = F(i,10), F(3,5)
                self.assertEqual(margin(q, *readings([(t,1),(F(1),37)], n)),
                                 t**n*(1-t)*(q-t))

    def test_order_matters(self):
        # Place the error in y so it hurts the margin.
        q = F(1,2)
        def score(L,k):
            return margin(q, 0, F(L,L+k), 0)
        for L in range(1,21):
            self.assertEqual(score(L,L), -F(3,4))
            self.assertGreater(score(L,200*L), -F(1,100))


if __name__ == '__main__':
    unittest.main()
