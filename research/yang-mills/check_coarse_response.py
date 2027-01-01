"""Certified mixed quartic response on a four-link SU(2) Wilson square."""
from fractions import Fraction as Q
from math import factorial, gcd


def check(p):
    if not p:
        raise ArithmeticError("response verification failed")


def character_table(beta, k):
    # χ1 = 2t. Multiplication by χ1 maps χn to χ(n+1)+χ(n-1), χ(-1)=0.
    scale = 2**k * factorial(k)
    counts = [1]
    coeff = [0]*(k+1)
    for j in range(k+1):
        a = scale//(2**j*factorial(j))*beta**j
        nxt = [0]*(j+2)
        for n,m in enumerate(counts):
            coeff[n] += a*m
            nxt[n+1] += m
            if n:
                nxt[n-1] += m
        counts = nxt
    check(sum((n+1)*c for n,c in enumerate(coeff)) ==
          sum(scale//factorial(j)*beta**j for j in range(k+1)))
    return scale, coeff


def responses(beta, k=100):
    check(0 < beta < k+2)
    scale, c = character_table(beta, 2*k)
    # Include all terms through degree 2k. The spectral arrays also run to 2k.
    m = len(c)
    lcm = 1
    for j in range(1,m+1):
        lcm = lcm*j//gcd(lcm,j)
    den = 3*(lcm*scale)**4
    f = [3*(n+1)*(x*(lcm//(n+1)))**4 for n,x in enumerate(c)]
    g = [n*(n+2)*x//3 for n,x in enumerate(f)]  # minus second derivative
    prefix = [0,0]
    for x in c:
        prefix.append(prefix[-2]+x)
    # For the triple integral, keep only the irreps in the truncated weight.
    # Summing over shared parity gives the SU(2) tensor-product multiplicities.
    def gram(i,j):
        top = min(i+j,m-1)
        top -= (top-i-j) % 2
        return prefix[top+2]-prefix[abs(i-j)]
    check(all(gram(i,0) == c[i] for i in range(m)))
    check(all(gram(i,j) >= 0 for i in range(m) for j in range(m)))
    tail = Q(beta**m,factorial(m))/(1-Q(beta,m+1))
    err = 9*3**(8*beta)*tail

    def calc(weighted):
        def entry(x,y):
            if weighted:
                return Q(sum(x[i]*sum(gram(i,j)*y[j] for j in range(m))
                             for i in range(m)), scale*den**2)
            return Q(sum(a*b for a,b in zip(x,y)),den**2)
        a,b,d = entry(f,f),entry(f,g),entry(g,g)
        check(min(a,b,d) > err)
        lo = (d-err)/(a+err) - ((b+err)/(a-err))**2
        hi = (d+err)/(a-err) - ((b-err)/(a+err))**2
        check(0 < lo <= hi and hi-lo < Q(1,10**18))
        return lo,hi
    return calc(False),calc(True)


if __name__ == "__main__":
    for beta in (1,4,8):
        raw, coupled = responses(beta)
        diff = (coupled[0]-raw[1],coupled[1]-raw[0])
        check(diff[1] < 0)
        print(beta, *(f"{float(z[0]):.10g}" for z in (raw, coupled, diff)))
