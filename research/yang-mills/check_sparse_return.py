"""Exact controls for the sparse physical cut. No Wilson spectrum assumed."""
from fractions import Fraction as F

def check():
    q = F(1, 2)
    def a(n):
        return F(1,4)**n + F(1,10**10)*F(3,4)**n
    def d(n):
        return a(n+1)-q*a(n)
    first = next(i for i in range(100) if d(i)>0)
    if first != 21:
        raise ArithmeticError(first)
    for i in range(100):
        if d(i+1) < q*d(i):
            raise ArithmeticError(i)
        for n in range(i+1):
            if d(i) < q**(i-n)*d(n):
                raise ArithmeticError((n,i))
    # Flat spectral density on [0,1]. Positive and gapless.
    for i in range(100):
        b = lambda n: F(1, n+1)
        if b(i+2)-2*q*b(i+1)+q*q*b(i)<0 or b(i+1)<q*b(i):
            raise ArithmeticError(i)
    print("PASS sparse return: 5050 backwards comparisons, first soft violation 21, gapless control")
if __name__ == '__main__':
    check()
