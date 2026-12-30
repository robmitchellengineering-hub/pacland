"""JSON worker for Sextant H on a PACLAND checkout."""
import json
import sys


def model_degree(n):
    if type(n)!=int or not 1<=n<=7:
        raise ValueError("choose an integer degree from 1 through 7 for the CLI")
    from h_action import Action
    return Action(n)


def action(degree=3,axis=None):
    if axis not in (None,"X","Y","Z"):
        raise ValueError("axis must be X, Y or Z")
    model = model_degree(degree)
    return dict(degree=degree, basis="tensor words on logarithms of 26,27,28",
                C=19, relators_checked=36,
                coefficients={x:p.rational() for x,p in model.D.items() if axis is None or x==axis})


def representations():
    from discover import fil,tree
    from free_deck import project,mask
    from flat_holonomy import G, family, primitive, reconstruct, word
    rel = fil(G)
    axes,_ = reconstruct()
    paths = tree(G)
    maps = {}
    identity = (1,0,0,0)
    for t in (2,3):
        q = family(axes,t)
        mapping = {g:primitive(word(q,paths[g])) for g in G["generators"]}
        if any(primitive(word(mapping,r))!=identity for r in rel):
            raise ArithmeticError("quaternion replay failed")
        maps[t] = mapping
    if any(mask(r) or project(r) for r in rel):
        raise ArithmeticError("quotient replay failed")

    def vector(w):
        return dict(deck=mask(w),free_product=list(project(w)),
                    slope_2=primitive(word(maps[2],w)),slope_3=primitive(word(maps[3],w)))
    return vector


def validate_words(words):
    from flat_holonomy import G
    if any(not isinstance(w,list) or any(type(x)!=int or abs(x) not in G["generators"]
                                        for x in w) for w in words):
        raise ValueError("use arrays of signed labels 1..28 excluding 3, 8, 23")


def paths(words):
    if not isinstance(words,dict) or not words or not all(words):
        raise ValueError("provide named words")
    validate_words(words.values())
    vector = representations()
    return {name:vector(w) for name,w in words.items()}


def compare(left,right,degree=3):
    from discover import inv,reduce,rot,fil
    from flat_holonomy import G
    validate_words((left,right))
    model = model_degree(degree)
    rel = fil(G)
    # Shortening is only used to certify equality. Failure to reduce is inconclusive.
    moves = {}
    for r in rel:
        for w in rot(r):
            for j in range(len(w)//2+1,len(w)+1):
                moves[tuple(w[:j])] = inv(w[j:])
    # Face substitutions prove this extra commuting pair in the group itself.
    from action_centralizer import check_commuting_pair
    check_commuting_pair()
    for w in rot([17,19,-17,-19]):
        moves[tuple(w[:3])] = inv(w[3:])
        moves[tuple(w)] = []
    reduced = reduce(left+inv(right))
    while reduced:
        changed = False
        for i in range(len(reduced)):
            for size in range(min(4,len(reduced)-i),0,-1):
                part = tuple(reduced[i:i+size])
                if part in moves:
                    reduced = reduce(reduced[:i]+moves[part]+reduced[i+size:])
                    changed = True
                    break
            if changed:
                break
        if not changed:
            break
    vector = representations()
    a,b = vector(left),vector(right)
    differences = [k for k in a if a[k]!=b[k]]
    u,k = model.evaluate(left+inv(right))
    lead = None
    if k or u:
        differences.append("filtered")
        order = 1 if k else min(map(len,u.terms))
        lead = dict(degree=order,C_power=k,tensor=u.part(order).rational())
    if not reduced and differences:
        raise ArithmeticError("inconsistent witnesses")
    status = "equal" if not reduced else "different" if differences else "undetermined"
    return dict(status=status, presentation=0, left=a, right=b, degree=degree,
                distinguished_by=differences, leading_difference=lead,
                reduced_relative_word=reduced)


def scan(rows):
    from row_probe import scan as probe
    return dict(**probe(rows),scope="pattern only, no independence or full completion inferred")


if __name__=="__main__":
    if not __debug__:
        raise SystemExit("run with assertions enabled")
    from gate_paths import gates
    from gate_signs import signs
    from gate_action import gate_action
    from recover_h import recover
    from six_readings import six
    runner = {"six":six,"recover":recover,"signs":signs,"gate-action":gate_action,"gates":gates,"paths":paths,"action":action,"compare":compare,"scan":scan}[sys.argv[1]]
    print(json.dumps(runner(**json.load(sys.stdin))))
