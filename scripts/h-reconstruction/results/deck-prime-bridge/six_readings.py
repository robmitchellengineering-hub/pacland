"""Conditional six-reading recovery in the marked signed quaternion model."""
from itertools import product
from math import isqrt, lcm

from sympy import Matrix, eye
from discover import fil, inv
from flat_holonomy import conjugate, multiply, norm, primitive
from recover_h import IDENTITY, PRESENTATIONS, evaluate, normalize, transport

# Plans found by short-relation discovery. The excluded relations are NOT
# used here. Only the original 36 faces constrain the missing values.
SIX = {-1:(1,11,5,4,6,25), 0:(1,15,4,10,2,6), 2:(1,11,4,10,2,6),
       8:(1,2,12,10,6,25), 10:(1,2,19,10,6,25)}


def edge_matrix(w,i,j,values):
    # X A Y B = 1 gives X = B^-1 Y^-1 A^-1 for the signed letters.
    a = evaluate(values,w[i+1:j])
    b = evaluate(values,w[j+1:]+w[:i])

    def column(q):
        if w[j]>0:
            q = conjugate(q)
        out = multiply(multiply(conjugate(b),q),conjugate(a))
        return Matrix(conjugate(out) if w[i]<0 else out)

    t = Matrix.hstack(*(column(q) for q in eye(4).tolist()))
    scale = norm(a)*norm(b)
    if t.T*t != scale*eye(4):
        raise ArithmeticError("expected a scaled orthogonal map")
    return t,scale


def solve_cycles(edges,unknown):
    # z_x = T z_y / sqrt(m). Store z_i = P_i u / sqrt(d_i) along a tree.
    paths = {unknown[0]:(eye(4),1)}
    while len(paths)<len(unknown):
        before = len(paths)
        for x,y,t,m in edges:
            if x not in paths and y in paths:
                p,d = paths[y]
                paths[x] = t*p,m*d
            if y not in paths and x in paths:
                p,d = paths[x]
                paths[y] = t.T*p,m*d
        if before==len(paths):
            raise ArithmeticError("disconnected residual graph")
    rows = []
    for x,y,t,m in edges:
        p,d = paths[x]
        q,e = paths[y]
        # sqrt(d*m*e) P_x u = d T P_y u. An irrational ratio rules
        # out a nonzero rational direction since P_x is invertible.
        root = isqrt(d*m*e)
        if root*root!=d*m*e:
            return paths,None
        rows.append(root*p-d*t*q)
    return paths,Matrix.vstack(*rows).nullspace()


def trace_probe(root, values, directions, seeds):
    # A quaternion subalgebra is spanned by products of length at most two.
    for x,q in directions.items():
        if q[0]:
            return [x]
    model = {**values,**directions}
    for n in (1,2):
        for tail in product(seeds,repeat=n):
            w = [root,*tail]
            if evaluate(model,w)[0]:
                return w
    raise ArithmeticError("one-dimensional solution should admit a trace probe")


def six(presentation=0, readings=None, trace=None, all_images=False, seventh=None):
    if type(presentation) is not int or presentation not in SIX or type(all_images) is not bool:
        raise ValueError("expected a valid presentation and boolean all_images")
    if readings is None:
        readings = {}
    seeds = SIX[presentation]
    if not isinstance(readings,dict) or not set(readings)<={str(x) for x in seeds}:
        raise ValueError("supply only the six marked labels returned by the plan")
    values = {int(k):normalize(q) for k,q in readings.items()}
    probe = None
    if trace is not None:
        if (not isinstance(trace,dict) or set(trace)!={"word","sign"}
                or type(trace["sign"]) is not int or trace["sign"] not in (-1,0,1)):
            raise ValueError("trace requires a word and sign -1, 0 or 1")
        probe = trace["word"]
        if (not isinstance(probe,list) or not 1<=len(probe)<=3
                or any(type(x) is not int for x in probe) or not set(probe[1:])<=set(seeds)):
            raise ValueError("expected one unresolved label followed by up to two measured labels")
    if seventh is not None:
        if trace is not None:
            raise ValueError("supply either a seventh value or a trace")
        seventh = normalize(seventh)
    out = dict(presentation=presentation,measurement_labels=seeds)
    missing = [x for x in seeds if x not in values]
    if missing:
        return dict(out,status="incomplete",missing=missing)
    g = PRESENTATIONS[presentation]
    relations = fil(g)
    while True:
        before = len(values)
        for w in relations:
            left = [i for i,x in enumerate(w) if abs(x) not in values]
            if len(left)==1:
                i = left[0]
                tail = w[i+1:]+w[:i]
                values[abs(w[i])] = evaluate(values, inv(tail) if w[i]>0 else tail)
        if len(values)==before:
            break
    unknown = sorted(set(g["generators"])-values.keys())
    if probe is not None and probe[0] not in unknown:
        raise ValueError("trace must address one of the three unresolved labels")
    edges = []
    for face,w in enumerate(relations,1):
        left = [i for i,x in enumerate(w) if abs(x) not in values]
        if not left:
            if evaluate(values,w)!=IDENTITY:
                return dict(out,status="inconsistent",failed_face=face)
        elif len(left)==2:
            i,j = left
            edges.append((abs(w[i]),abs(w[j]),*edge_matrix(w,i,j,values)))
        else:
            raise ArithmeticError("unexpected face shape")
    if len(unknown)!=3 or len(edges)!=6:
        raise ArithmeticError("residual graph mismatch")
    out.update(forced_labels=len(values),residual_labels=unknown)
    paths,basis = solve_cycles(edges,unknown)
    if basis is None:
        return dict(out,status="inconsistent",reason="no rational quaternion direction")
    out.update(kernel_dimension=len(basis),linear_rank=4*len(unknown)-len(basis))
    if not basis:
        return dict(out,status="inconsistent",reason="zero kernel")
    if seventh is not None:
        model = {**values, **{x:primitive(tuple(map(int,paths[x][0]*Matrix(seventh))))
                             for x in unknown}}
        if any(evaluate(model,w)!=IDENTITY for w in relations):
            return dict(out,status="inconsistent",reason="seventh value violates a face")
    elif len(basis)>1:
        return dict(out,status="more_data_needed",full_reading_label=unknown[0],
                    reason="a trace sign cannot determine a higher dimensional kernel")
    else:
        root = basis[0]
        v = root*lcm(*(int(a.q) for a in root))
        directions = {x:primitive(tuple(map(int,paths[x][0]*v))) for x in unknown}
        choices = []
        for sign in (1,-1):
            extra = {x:tuple(sign*a for a in q) for x,q in directions.items()}
            model = {**values,**extra}
            if any(evaluate(model,w)!=IDENTITY for w in relations):
                raise ArithmeticError("reconstructed candidate fails a relation")
            if probe is not None:
                a = evaluate(model,probe)[0]
                if trace["sign"] != (a>0)-(a<0):
                    continue
            choices.append(extra)
        if not choices:
            return dict(out,status="inconsistent",reason="signed trace contradicts both completions")
        if len(choices)>1:
            return dict(out,status="ambiguous",alternatives=choices,
                        trace_word=trace_probe(unknown[0],values,directions,seeds),
                        full_reading_label=unknown[0])
        model = {**values,**choices[0]}
    images = transport(presentation,model)
    return dict(out,status="recovered",relators_checked=180,
                images=images if all_images else {presentation:model})


def verify():
    import json
    from pathlib import Path

    def require(ok):
        if not ok:
            raise ArithmeticError("six-reading replay failed")

    tables = json.loads(Path(__file__).with_name("flat_holonomy.json").read_text())["images"]
    for i,labels in SIX.items():
        ref = tables[str(i)]
        seeds = {str(x):ref[str(x)] for x in labels}
        r = six(i,seeds)
        require(r["status"]=="ambiguous" and r["linear_rank"]==11)
        first,second = r["alternatives"]
        require(all(first[x]==tuple(-a for a in second[x]) for x in first))
        x, = r["trace_word"]
        sign = 1 if ref[str(x)][0]>0 else -1
        chosen = six(i,seeds,trace={"word":[x],"sign":sign},all_images=True)
        require(json.loads(json.dumps(chosen["images"]))==tables)
        other = six(i,seeds,trace={"word":[x],"sign":-sign})["images"][i]
        require(all(other[y]==tuple(-a for a in q) if y in first else other[y]==tuple(q)
                    for y,q in ((int(k),v) for k,v in ref.items())))
        require(six(i,seeds,seventh=ref[str(x)])["images"][i]==chosen["images"][i])
    print("PASS 5 rank-11 systems, both signs checked, 625 transported comparisons")


if __name__=="__main__":
    verify()
