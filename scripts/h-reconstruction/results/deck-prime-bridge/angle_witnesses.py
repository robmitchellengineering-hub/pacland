"""Regenerate integral row combinations excluding every common-axis-line action."""
from rigidity import angle_rows, flags, core, difference
from sympy import Matrix, eye
from sympy.matrices.normalforms import hermite_normal_form
import json


def witnesses(flag):
    M = Matrix(angle_rows(core, flag))
    # Keep the transformation above the rows being reduced. Zero columns
    # in the lower block are exactly the integral syzygies.
    lifted = hermite_normal_form(eye(M.rows).col_join(M.T))
    block = lifted[M.rows:, :]
    cols = [j for j in range(block.cols) if any(block[:,j])]
    H, U = block[:,cols], lifted[:M.rows,cols]
    assert M.T*U == H
    piv = H.T.rref()[1]
    left = H.extract(piv,range(H.cols)).inv() * eye(20).extract(piv,range(20))

    def witness(i,j,scale):
        target = Matrix(difference(i,j,scale))
        coeff = left*target
        if H*coeff != target or any(t.q != 1 for t in coeff):
            return None
        result = U*coeff
        assert M.T*result == target
        return [i,j,scale,[[k,int(x)] for k,x in enumerate(result) if x]]

    if flag == 0:
        return [witness(i,6,4) for i in range(7,20)]
    for i in range(20):
        for j in range(i+1,6 if i < 6 else 20):
            if (flag >> i ^ flag >> j) & 1:
                continue
            result = witness(i,j,1)
            if result:
                return [result]
    raise AssertionError(flag)


if __name__ == "__main__":
    print(json.dumps({f:witnesses(f) for f in sorted(flags)}, separators=(',',':')))
