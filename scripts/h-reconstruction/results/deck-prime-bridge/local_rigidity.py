"""Exact Jacobian ranks on the unrestricted SU(2) representation space at rho_2."""
from sympy import Matrix, eye, zeros

from discover import fil, tree
from flat_holonomy import G, conjugate, family, multiply, norm, primitive, reconstruct, word
from six_directions import reversal

if not __debug__:
    raise SystemExit("Run with assertions enabled")

labels = G["generators"]


def ad(q):
    vectors = [(0,1,0,0),(0,0,1,0),(0,0,0,1)]
    return Matrix.hstack(*(Matrix(multiply(multiply(q,v),conjugate(q))[1:])
                            for v in vectors))/norm(q)


def jac(rotations, rels):
    m = zeros(3*len(rels),3*len(labels))
    for j,w in enumerate(rels):
        prefix = eye(3)
        for x in w:
            i = labels.index(abs(x))
            rotation = rotations[abs(x)]
            if x<0:
                prefix = prefix*rotation.T
            m[3*j:3*j+3,3*i:3*i+3] += prefix if x>0 else -prefix
            if x>0:
                prefix = prefix*rotation
        assert prefix==eye(3)
    return m


def rank(m):
    return len(m.to_DM().rref()[1])


def check():
    q = family(reconstruct()[0],2)
    paths = tree(G)
    b = {x:primitive(word(q,paths[x])) for x in labels}
    rotations = {x:ad(v) for x,v in b.items()}
    # Second comparison is [18,6,-21,-1] vs [-1,6,-21,18].
    second = [18,6,-21,-1,-18,21,-6,1]
    faces = fil(G)
    assert all(primitive(word(b,w))==(1,0,0,0) for w in faces+[reversal,second])
    M = jac(rotations,faces)
    R = jac(rotations,[reversal,second])
    T = zeros(4,75)
    for j,x in enumerate((1,10,14,18)):
        i = labels.index(x)
        T[j,3*i:3*i+3] = Matrix([b[x][1:]])
    orbit = Matrix.vstack(*(eye(3)-rotations[x] for x in labels))
    assert rank(orbit)==3 and (Matrix.vstack(M,R,T)*orbit).is_zero_matrix
    assert M.shape==(108,75)
    ranks = [rank(m) for m in (M,M.col_join(R[:3,:]),M.col_join(R),M.col_join(T))]
    assert ranks==[68,70,72,72]
    print("PASS relations, first comparison, both comparisons, four trace rows", ranks)


if __name__=="__main__":
    check()
