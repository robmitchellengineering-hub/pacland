"""Single-link normalization control only. Run with Python 3 and mpmath.
The class density is exp(2*b*cos theta) against SU(2) Haar.
In PublicWilson.wilsonLaw with fundamental SU(2), B=2*b.
No coupled or continuum lower bound follows from this calculation.
"""
import mpmath as mp


def haar_walk(b, nodes):
    # Gauss-Chebyshev quadrature of the second kind for Haar class angles.
    angles = [mp.pi*j/(nodes+1) for j in range(1, nodes+1)]
    weights = [2*mp.sin(a)**2 * mp.exp(2*b*mp.cos(a))/(nodes+1) for a in angles]
    total = mp.fsum(weights)
    rows = [(mp.cos(a), mp.sin(a), w/total) for a,w in zip(angles, weights)]
    one = mp.fsum(x*w for x,_,w in rows)
    # The axes of two independent increments have uniform dot product on
    # [-1,1]. Two-point Gauss-Legendre is exact for this affine integrand.
    u = 1/mp.sqrt(3)
    two = mp.fsum(w*z*((x*y-u*s*t)+(x*y+u*s*t))/2
                  for x,s,w in rows for y,t,z in rows)
    return one, two


def check(b):
    # A Haar starting point converts the fundamental-character return into
    # expected normalized trace of the increment product by orthogonality.
    c1,c2 = haar_walk(b,64)
    r1,r2 = haar_walk(b,32)
    f = lambda x: mp.exp(2*b*mp.cos(x))*mp.sin(x)**2
    direct = mp.quad(lambda x: mp.cos(x)*f(x), [0,mp.pi])/mp.quad(f,[0,mp.pi])
    su = mp.besseli(2,2*b)/mp.besseli(1,2*b)
    circle = mp.besseli(1,2*b)/mp.besseli(0,2*b)
    ratio = (c1-c2)/(1-c1)
    err = max(abs(c1-r1),abs(c2-r2),abs(c1-direct),abs(c1-su),abs(ratio-su))
    if err > mp.mpf("1e-38") or abs(circle-ratio) < mp.mpf("0.01"):
        raise ArithmeticError((b,err))
    print(' '.join(mp.nstr(x,13) for x in [b,2*b,c1,c2,ratio,su,circle,err]))


if __name__ == "__main__":
    mp.mp.dps = 55
    print("b B C1 C2 drop_ratio I2/I1 I1/I0 max_discrepancy")
    for x in ("0.5","1","2"):
        check(mp.mpf(x))
