"""Exact finite-moment ambiguity witnesses for positive contractions."""
from fractions import Fraction as F
from math import comb

def moment(spectrum,j):
    return sum((w*x**j for x,w in spectrum),F(0))

def ambiguity(k):
    if type(k) is not int or k<1:
        raise ValueError('positive integer order required')
    n=k+1
    a=[]; b=[]
    for i in range(n+1):
        x=F(i,n+1)
        w=F(comb(n,i),2**(n-1))
        (a if i%2==0 else b).append((x,w))
    assert moment(a,0)==moment(b,0)==1
    assert all(moment(a,j)==moment(b,j) for j in range(k+1))
    assert moment(a,n)-moment(b,n)==F((-1)**n*__import__('math').factorial(n),2**(n-1)*(n+1)**n)
    return dict(a=a,b=b,first_distinguishing_moment=n,
                max_a=max(x for x,w in a),max_b=max(x for x,w in b))

if __name__=='__main__':
    for k in range(1,9):
        r=ambiguity(k)
        assert r['max_a']!=r['max_b']
        print(k,r['max_a'],r['max_b'],moment(r['a'],k+1)-moment(r['b'],k+1))
    print('PASS exact finite moment ambiguity')
