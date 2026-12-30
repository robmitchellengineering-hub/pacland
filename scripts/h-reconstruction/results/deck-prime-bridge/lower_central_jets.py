"""Cross-check lower central witnesses directly in truncated polynomial rings.
No finite differences. Run after residual_jet.py. Python 3.10+, SymPy.
"""
from itertools import product
from math import gcd
from sympy import Matrix
from discover import sub
from free_deck import labels, project, tree_map, identity
from flat_holonomy import family, reconstruct, multiply, conjugate

if not __debug__:
    raise SystemExit("Assertions required")

# Three orbit operations on [w,g1] expressed in the based generator numbering.
words = [
    [-7,-14,20,1,-20,14,7,-1],
    [27,-20,10,-20,18,20,-10,20,-27,-18],
    [-22,-6,1,25,-6,10,6,-25,-1,6,22,-10],
]
initial = Matrix([[-1872,2304,4176],[1872,-2304,4176],[2304,1872,4176]]).T/3757
order = 8
zero = (0,0,0,0)


def product_series(A,B):
    result = []
    for n in range(order+1):
        c = [0]*4
        for i in range(n+1):
            if A[i]==zero or B[n-i]==zero:
                continue
            for k,v in enumerate(multiply(A[i],B[n-i])):
                c[k] += v
        result.append(tuple(c))
    # Only remove a positive common integer. No unit normalisation is needed.
    d = gcd(*(v for coeff in result for v in coeff))
    return [tuple(v//d for v in coeff) for coeff in result]


def bar(A):
    return [conjugate(v) for v in A]


def bracket(A,B):
    return product_series(product_series(A,B),product_series(bar(A),bar(B)))


def coefficient(A,n):
    assert A[0][0]>0
    assert all(v[1:]==(0,0,0) for v in A[:n])
    return Matrix(A[n][1:])/A[0][0]


def main():
    axes,_ = reconstruct()
    # For the exact quadratic family at 2+u extract coefficients at 0,1,2
    # by integer interpolation, then work modulo u^9.
    a,b,c = [family(axes,t) for t in (1,2,3)]
    Q = {}
    for i in range(1,29):
        triples = list(zip(a[i],b[i],c[i],strict=True))
        assert all((r-l)%2==0 for l,m,r in triples)
        Q[i] = [b[i],tuple((r-l)//2 for l,m,r in triples),
                tuple((r+l-2*m)//2 for l,m,r in triples)] + [zero]*(order-2)

    def evaluate(w):
        A = [identity]+[zero]*order
        for i in sub(tree_map,w):
            A = product_series(A,Q[i] if i>0 else bar(Q[-i]))
        return A

    assert all(not project(w) and all(abs(i) in labels for i in w) for w in words)
    first = [evaluate(w) for w in words]
    actual = Matrix.hstack(*(coefficient(a,1) for a in first))
    assert actual==initial and (3757*actual).det()==73604505600
    print("degree 1: three independent K words, scaled determinant 73604505600")
    layer = first
    for n in range(2,order+1):
        choices,values,pairs = [],[],[]
        for i,j in product(range(3),repeat=2):
            A,B = first[i],layer[j]
            C = bracket(A,B)
            u = coefficient(C,n)
            assert u == 2*coefficient(A,1).cross(coefficient(B,n-1))
            if len(values)<3 and Matrix.hstack(*(values+[u])).rank()>len(values):
                values.append(u)
                choices.append(C)
                pairs.append((i,j))
        assert len(choices)==3 and Matrix.hstack(*values).det()!=0
        print("degree",n,"rank 3, pairs",pairs)
        layer = choices
    print("PASS 63 truncated quaternion bracket identities")


if __name__=="__main__":
    main()
