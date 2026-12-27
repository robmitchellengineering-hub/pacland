"""Exact squared-axis subgroup of presentation 0 at slope 2."""
from itertools import product
from math import gcd

from sympy import Matrix
from discover import extend, reduce, sub, tree
from flat_holonomy import G, conjugate, multiply, norm, primitive, word

PATHS = {1:[21,-19], 2:[-12,24], 3:[11,15]}
AXES = {1:(-3,4,0,0), 2:(-3,0,4,0), 3:(-3,0,0,4)}
LETTERS = {**AXES, **{-i:conjugate(q) for i,q in AXES.items()}}


def decode(q):
    """Return (reduced word, central sign) on the projective image, else None."""
    if (not isinstance(q,(list,tuple)) or len(q)!=4
            or any(type(x)!=int for x in q) or not any(q)):
        raise ValueError("quaternion needs four integers, at least one nonzero")
    q = primitive(q)
    out = []
    n = norm(q)
    while n > 1:
        if n%25:
            return None
        choices = []
        for a,b in LETTERS.items():
            t = multiply(conjugate(b),q)
            if all(x%25 == 0 for x in t):
                choices.append((a,tuple(x//25 for x in t)))
        if len(choices)!=1:
            return None
        a,q = choices[0]
        if out and a == -out[-1]:
            return None
        out.append(a)
        n //= 25
    if abs(q[0]) != 1:
        return None
    return out,q[0]


def gates(word=None, quaternion=None, degree=3):
    from h_words import model_degree, representations
    if (word is None)==(quaternion is None):
        raise ValueError("provide exactly one of word or quaternion")
    sign = 1
    if quaternion is not None:
        result = decode(quaternion)
        if result is None:
            return dict(status="outside_projective_subgroup")
        word,sign = result
    if not isinstance(word,list) or any(type(x)!=int or x not in LETTERS for x in word):
        raise ValueError("use signed squared-axis letters 1, 2, 3")
    letters = reduce(word)
    path = sub(extend(PATHS),letters)
    v = representations()(path)
    q = v["slope_2"]
    if decode(q)!=(letters,1) or v["deck"] or v["free_product"]:
        raise ArithmeticError("path or inverse certificate failed")
    if quaternion is not None and primitive(quaternion)!=tuple(sign*x for x in q):
        raise ArithmeticError("target reconstruction failed")
    m = model_degree(degree)
    u,k = m.evaluate(path)
    return dict(status="member" if sign==1 else "projective_only", central_sign=sign,
                reduced_word=letters, presentation_0=path, slope_2=q, degree=degree,
                C_power=k, free_exp_minus_one=u.rational())


def verify():
    from h_words import model_degree, representations
    v = representations()
    model = model_degree(3)
    rows = []
    for a,w in PATHS.items():
        if sub(extend(tree(G)),w)!=w:
            raise ArithmeticError("tree reduction failed")
        if v(w)["slope_2"]!=AXES[a] or v(w)["deck"] or v(w)["free_product"]:
            raise ArithmeticError("wrong holonomy or projection")
        u,k = model.evaluate(w)
        rows.append([k]+[int(u.part(1).rational().get(x,"0")) for x in "XYZ"])
    if rows!=[[0,0,1,-1],[2,-2,1,-2],[0,0,0,1]] or Matrix(rows)[:,1:].det()!=2:
        raise ArithmeticError("wrong filtered chart")
    for g in G["generators"]:
        n = norm(v([g])["slope_2"])
        parity = 0
        for p in (5,17):
            while n%p==0:
                parity ^= 1
                n //= p
        if parity:
            raise ArithmeticError("norm obstruction failed")
    count = 0
    for length in range(5):
        for w in product(LETTERS, repeat=length):
            if reduce(w)!=list(w):
                continue
            q = word(AXES,w)
            if gcd(*q)!=1 or decode(q)!=(list(w),1) or decode(tuple(-x for x in q))!=(list(w),-1):
                raise ArithmeticError("squared gate round-trip failed")
            count += 1
    if count!=937:
        raise ArithmeticError("incomplete word replay")
    print("PASS three squared axes, determinant 2, 25 norm parities and 937 signed round trips")


if __name__=="__main__":
    verify()
