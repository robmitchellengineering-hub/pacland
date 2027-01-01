"""Closed orientable face-surface channel weights by exact edge gluing.

The arithmetic follows Schur orthogonality for one irreducible unitary
representation; it does not treat branched/multiply occupied edges.
"""
from collections import defaultdict
from fractions import Fraction as Q


def surface(faces, dimension, character="oriented"):
    """Each face is an ordered cyclic list of signed nonzero edge IDs.
    Every edge must occur exactly twice with opposite orientations.
    character='oriented': normalized trace, any irreducible.
    character='real-selfdual': normalized real trace, real character.
    character='real-complex': normalized real trace, non-selfdual irrep.
    """
    if type(dimension)!=int or dimension<1 or character not in ("oriented","real-selfdual","real-complex"):
        raise ValueError("positive integral dimension and explicit character type required")
    if not isinstance(faces,list) or not faces or any(not isinstance(f,list) or len(f)<3 or any(type(e)!=int or not e for e in f) for f in faces):
        raise ValueError("nonempty cyclic signed-edge face lists required")
    corners=[(i,j) for i,f in enumerate(faces) for j in range(len(f))]
    parent={x:x for x in corners}
    fp=list(range(len(faces)))
    def find(p,x):
        while p[x]!=x:
            p[x]=p[p[x]]
            x=p[x]
        return x
    def join(p,x,y):
        p[find(p,x)]=find(p,y)
    occ=defaultdict(list)
    for i,f in enumerate(faces):
        for j,e in enumerate(f):
            occ[abs(e)].append((e,(i,j),(i,(j+1)%len(f))))
    for items in occ.values():
        if len(items)!=2 or items[0][0]!=-items[1][0]:
            raise ValueError("edge multiplicity/orientation outside closed-surface channel")
        (_,a,b),(_,c,d)=items
        join(parent,a,d);join(parent,b,c)
        join(fp,a[0],c[0])
    V=len({find(parent,x) for x in corners})
    E=len(occ)
    F=len(faces)
    C=len({find(fp,i) for i in range(F)})
    chi=V-E+F
    genus2=2*C-chi
    if genus2<0 or genus2%2:
        raise ArithmeticError("inconsistent orientable Euler data")
    weight=Q(dimension)**(V-E-F)
    if character=="real-complex":
        weight*=Q(2)**(C-F)
    return dict(vertices=V,edges=E,faces=F,components=C,euler=chi,
                total_genus=genus2//2,normalized_weight=str(weight),
                representation_dimension=dimension,character=character,
                scope="closed orientable surface; one irreducible trace channel; "
                      "not arbitrary Wilson spin foam or continuum decay")
