"""Check exact finite-translation identities on a massless spectral example.

The radial factor sinc(r)^4 is the Fourier transform of four convolutions
of unit sphere probability. The angular average on a shell is sinc(r*d)
at separation d. The accompanying proof handles all times in [0,1].
"""
from fractions import Fraction as Q
from itertools import product
from math import comb, isqrt


def positive_cube(x):
    return max(Q(0), x)**3


def cosine_transform(s):
    """Integral_0^infty sinc(r)^4 cos(s*r) dr / pi."""
    return sum((-1)**j * comb(4, j) * positive_cube(4+s-2*j)
               for j in range(5)) / 96


def cross_zero(dist):
    # sin(t*r)sin(d*r) = [cos((d-t)*r) - cos((d+t)*r)]/2.
    return all(cosine_transform(dist-Q(i,100)) == cosine_transform(dist+Q(i,100))
               for i in range(101))


def main():
    assert cosine_transform(0) == Q(1, 3)
    assert not cross_zero(4)
    assert all(cross_zero(n) for n in (5, 6, 12))
    pts = list(product(range(4),repeat=3))
    pairs = 0
    for a,b in product(pts,repeat=2):
        if a == b:
            continue
        r2 = sum((6*(i-j))**2 for i,j in zip(a,b))
        assert isqrt(r2) >= 6 and r2 <= 32**2
        pairs += 1
    # N=64. For the self-adjoint example, 32*(D0+D0*)=64 D0.
    assert pairs == 4032
    print("PASS cosine transform and 4032 ordered pairs, N=64, u=1/64")


if __name__ == '__main__':
    main()
