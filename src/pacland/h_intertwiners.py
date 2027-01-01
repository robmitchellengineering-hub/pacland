"""Exact differentiated Haar-projector compiler for higher-valence links.

For supplied unitary representations the result is conditional on the given
infinitesimal generators generating the connected group, and supplied
component matrices generating the component action. SU(n) defining matrices
are provided internally from the elementary sl_n generators.
"""
from fractions import Fraction
from itertools import product
from math import prod, comb
from collections import defaultdict
import sympy as s

MAX_AMBIENT = 100000
MAX_ACTIVE = 768
MAX_COMPONENT_WORK = 2000000


def _r(x):
    if type(x) not in (str,int):
        raise ValueError("exact rational entries required")
    try:
        q=Fraction(x)
    except (ValueError,ZeroDivisionError) as e:
        raise ValueError("invalid rational") from e
    return s.Rational(q.numerator,q.denominator)


def _c(x):
    if isinstance(x,list):
        if len(x)!=2:raise ValueError("complex entry must be [real,imag]")
        return _r(x[0])+s.I*_r(x[1])
    return _r(x)


def _matrix(a):
    if not isinstance(a,list) or not a or any(not isinstance(row,list) or len(row)!=len(a) for row in a):
        raise ValueError("nonempty square matrices required")
    return s.Matrix([[_c(x) for x in row] for row in a])


def _encode(x):
    a,b=s.expand(x).as_real_imag()
    return str(a) if not b else [str(a),str(b)]


def _on_columns(M):
    return [[(i,M[i,j]) for i in range(M.rows) if M[i,j]] for j in range(M.cols)]


def _isdiag(M):
    return all(not M[i,j] for i in range(M.rows) for j in range(M.cols) if i!=j)


def _compile(lie,components,dims,orient,queries,certificate,metrics=None):
    ambient=prod(dims)
    if ambient>MAX_AMBIENT:
        raise ValueError("ambient tensor exceeds exact-work bound")
    if any(len(row)!=len(dims) for row in lie+components):
        raise ValueError("factor count mismatch")
    # For Lie algebra actions use sum over tensor positions. Diagonal
    # constraints first remove all nonzero total weights before elimination.
    dl=[g for g in lie if all(_isdiag(M) for M in g)]
    nl=[g for g in lie if not all(_isdiag(M) for M in g)]
    dc=[g for g in components if all(_isdiag(M) for M in g)]
    nc=[g for g in components if not all(_isdiag(M) for M in g)]
    states=[x for x in product(*(range(d) for d in dims))
            if all(not sum(M[i,i] for M,i in zip(g,x)) for g in dl)
            and all(prod(M[i,i] for M,i in zip(g,x))==1 for g in dc)]
    active=len(states)
    if active>MAX_ACTIVE:
        raise ValueError("active invariant system exceeds exact-work bound")
    index=dict(zip(states,range(active)))
    equations={}
    nrows=0
    def append(rows):
        nonlocal nrows
        for row in rows.values():
            values={j:s.expand(v) for j,v in row.items() if s.expand(v)!=0}
            if values:
                for j,v in values.items():equations[nrows,j]=v
                nrows+=1
    for g in nl:
        cols=[_on_columns(M) for M in g]
        rows=defaultdict(lambda:defaultdict(lambda:s.S.Zero))
        for j,x in enumerate(states):
            for k,i in enumerate(x):
                for dest,v in cols[k][i]:
                    y=x[:k]+(dest,)+x[k+1:]
                    rows[y][j]+=v
        append(rows)
    if nc and ambient*active*len(nc)>MAX_COMPONENT_WORK:
        raise ValueError("component tensor action exceeds exact-work bound")
    for g in nc:
        cols=[_on_columns(M) for M in g]
        rows=defaultdict(lambda:defaultdict(lambda:s.S.Zero))
        for j,x in enumerate(states):
            for entries in product(*(cols[k][i] for k,i in enumerate(x))):
                y=tuple(i for i,_ in entries)
                rows[y][j]+=prod(v for _,v in entries)
            rows[x][j]-=1
        append(rows)
    A=s.SparseMatrix(nrows,active,equations)
    # Exact rank/complete kernel via differentiated constraints, no averaging
    # over a finite subgroup or fitting an atomic spectrum.
    kernel=A.nullspace()
    rank=len(kernel)
    B=s.Matrix.hstack(*kernel) if rank else s.zeros(active,0)
    if A*B!=s.zeros(nrows,rank):
        raise ArithmeticError("kernel replay failed")
    if not isinstance(queries,list) or len(queries)>20000:
        raise ValueError("queries must be a bounded list of labelled index pairs")
    if type(certificate)!=bool:
        raise ValueError("certificate must be boolean")
    if (queries or certificate) and rank>128:
        raise ValueError("invariant Gram inversion exceeds exact-work bound")
    identity_metric=metrics is None or all(G==s.eye(G.rows) for G in metrics)
    inv=None
    adjoint=None
    if rank and (queries or certificate):
        if identity_metric:
            adjoint=B.H
        else:
            if active>256:
                raise ValueError("dense invariant metric exceeds exact-work bound")
            # Diagonal generator weight spaces (and fixed eigenspaces of
            # diagonal components) are orthogonal in the invariant metric.
            # Thus the active principal block suffices for the Haar projector.
            Gamma=s.Matrix(active,active,lambda i,j:prod(G[a,b] for G,a,b in zip(metrics,states[i],states[j])))
            adjoint=B.H*Gamma
        inv=(adjoint*B).inv()
    def entry(query):
        if not isinstance(query,dict) or set(query)!={"left","right"}:
            raise ValueError("entry query requires left and right index arrays")
        l,r=query["left"],query["right"]
        if not isinstance(l,list) or not isinstance(r,list) or len(l)!=len(dims) or len(r)!=len(dims):
            raise ValueError("entry index length must equal factor count")
        if any(type(a)!=int or type(b)!=int or not (0<=a<d and 0<=b<d) for a,b,d in zip(l,r,dims)):
            raise ValueError("entry indices out of range")
        # A negative orientation means the original queried matrix U^{-1};
        # swap endpoints to convert to conjugate representation coordinates.
        left=tuple(a if q==1 else b for a,b,q in zip(l,r,orient))
        right=tuple(b if q==1 else a for a,b,q in zip(l,r,orient))
        if not rank or left not in index or right not in index:
            value=s.S.Zero
        else:
            value=s.expand((B[index[left],:]*inv*adjoint[:,index[right]])[0])
        return dict(left=l,right=r,value=_encode(value))
    result=dict(ambient_dimension=ambient,active_coordinates=active,
                constraint_rows=nrows,invariant_dimension=rank,
                projector_trace=rank,orientations=orient,dimensions=dims,
                entries=[entry(q) for q in queries],
                scope="Haar projector if the specified generators and component actions "
                      "generate the stated compact unitary representation; "
                      "source labels refer to original forward/inverse matrix entries")
    if certificate:
        result.update(active_states=[list(x) for x in states],
                      basis=[[_encode(x) for x in row] for row in B.tolist()],
                      gram_inverse=[[_encode(x) for x in row] for row in inv.tolist()] if rank else [],
                      coordinate_convention="B and Gram inverse use dual coordinates, before inverse endpoint swap; projector = B (B* Gamma B)^-1 B* Gamma")
        if not identity_metric:
            result["metric_weighted_adjoint"]=[[_encode(x) for x in row] for row in adjoint.tolist()] if rank else []
    return result


def _su_generators(n):
    g=[]
    for i in range(n-1):
        M=s.zeros(n);M[i,i]=1;M[i+1,i+1]=-1
        g.append(M)
    for i in range(n-1):
        M=s.zeros(n);M[i,i+1]=1;g.extend((M,M.T))
    return g


def su(n,orientations,queries=None,certificate=False):
    """Defining SU(n) rep and inverse factors; complexified Lie equations.
    Adjacent raising/lowering operators generate sl_n; Cartan prefilter is exact.
    """
    if type(n)!=int or not 2<=n<=12:
        raise ValueError("SU(n) defining rank must be 2..12")
    if not isinstance(orientations,list) or not orientations or any(type(x)!=int or x not in (-1,1) for x in orientations):
        raise ValueError("orientations must be a nonempty list of +/-1")
    if n**len(orientations)>MAX_AMBIENT:
        raise ValueError("ambient tensor exceeds exact-work bound")
    g=_su_generators(n)
    lie=[[M if sign==1 else -M.T for sign in orientations] for M in g]
    r=_compile(lie,[],[n]*len(orientations),orientations,[] if queries is None else queries,certificate)
    r["group"]="SU("+str(n)+")"
    r["scope"]="defining SU(n) Haar projector; exact complexified Lie algebra kernel, no finite subgroup approximation"
    return r


def supplied(representations,factors,queries=None,certificate=False):
    """Multiple exact unitary representations with the same generator labels.
    components (optional) list matrices corresponding to the same component
    generators in every representation. metric (optional) is a positive
    Hermitian form in the supplied exact basis. Inputs must be compatible
    actual reps.
    """
    if not isinstance(representations,dict) or not representations or not isinstance(factors,list) or not factors:
        raise ValueError("representations and factors required")
    reps={}
    ng=nc=None
    for name,desc in representations.items():
        if type(name)!=str or not name or not isinstance(desc,dict):
            raise ValueError("invalid representation")
        generators=[_matrix(x) for x in desc.get("generators",[])]
        components=[_matrix(x) for x in desc.get("components",[])]
        if not generators and not components:
            raise ValueError("supply at least one generator or component action")
        d=(generators+components)[0].rows
        if any(M.rows!=d for M in generators+components):
            raise ValueError("representation dimension mismatch")
        G=_matrix(desc["metric"]) if "metric" in desc else s.eye(d)
        if G.rows!=d or G!=G.H or any(G[:k,:k].det()<=0 for k in range(1,d+1)):
            raise ValueError("metric must be positive Hermitian")
        if any(M.H*G+G*M!=s.zeros(d) for M in generators):
            raise ValueError("Lie generators must be skew for the invariant metric")
        if any(M.H*G*M!=G for M in components):
            raise ValueError("component actions must preserve the invariant metric")
        if ng is None:ng,nc=len(generators),len(components)
        if (ng,nc)!=(len(generators),len(components)):
            raise ValueError("generator and component label counts must agree")
        reps[name]=(d,generators,components,G)
    if any(not isinstance(f,dict) or set(f)!={"rep","orientation"} or f["rep"] not in reps or type(f["orientation"])!=int or f["orientation"] not in (-1,1) for f in factors):
        raise ValueError("each factor requires a known rep and orientation +/-1")
    desc=[reps[f["rep"]] for f in factors]
    dims=[x[0] for x in desc]
    ori=[f["orientation"] for f in factors]
    lie=[[x[1][j] if q==1 else -x[1][j].T for x,q in zip(desc,ori)] for j in range(ng)]
    comp=[[x[2][j] if q==1 else x[2][j].inv().T for x,q in zip(desc,ori)] for j in range(nc)]
    metrics=[x[3] if q==1 else x[3].inv().T for x,q in zip(desc,ori)]
    return _compile(lie,comp,dims,ori,[] if queries is None else queries,certificate,metrics)


def character_moment(n,order,kind="absolute"):
    """Exact normalized defining SU(n) character moment via invariant ranks.
    'absolute': E|tr(U)/n|^(2 order). 'real': E(Re tr(U)/n)^(2 order).
    """
    if type(n)!=int or not 2<=n<=12 or type(order)!=int or not 1<=order<=8 or kind not in ("absolute","real"):
        raise ValueError("positive integer order and character kind required")
    if kind=="absolute":
        r=su(n,[1]*order+[-1]*order)["invariant_dimension"]
        return dict(moment=str(s.Rational(r,n**(2*order))),rank=r,order=order,kind=kind)
    ranks={}
    total=0
    for j in range(order+1): # conjugate symmetry pairs j and 2m-j
        # central character screen; valid only for SU(n) defining rep
        if (2*order-2*j)%n:r=0
        else:r=su(n,[1]*(2*order-j)+[-1]*j)["invariant_dimension"]
        ranks[str(j)]=r;ranks[str(2*order-j)]=r
        total+=comb(2*order,j)*r*(1 if j==order else 2)
    return dict(moment=str(s.Rational(total,(2*n)**(2*order))),ranks=ranks,order=order,kind=kind)


def supplied_character_moment(representations,rep,order,kind="real"):
    """Character moment of a supplied compact-group representation.
    No irreducibility or center assumptions; exact generator/component contract.
    """
    if rep not in representations or type(order)!=int or not 1<=order<=8 or kind not in ("absolute","real"):
        raise ValueError("known representation, bounded order and character kind required")
    desc=representations[rep]
    mats=desc.get("generators",[])+desc.get("components",[])
    if not mats:raise ValueError("representation requires an action")
    n=len(mats[0])
    def rank(j):
        factors=[dict(rep=rep,orientation=q) for q in [1]*(2*order-j)+[-1]*j]
        return supplied(representations,factors)["invariant_dimension"]
    if kind=="absolute":
        r=rank(order)
        return dict(moment=str(s.Rational(r,n**(2*order))),rank=r,order=order,kind=kind)
    ranks={}
    total=0
    for j in range(order+1):
        r=rank(j)
        ranks[str(j)]=r;ranks[str(2*order-j)]=r
        total+=comb(2*order,j)*r*(1 if j==order else 2)
    return dict(moment=str(s.Rational(total,(2*n)**(2*order))),ranks=ranks,order=order,kind=kind,
                scope="conditional on supplied actual compact group generators and component actions")


def run(mode="su",**payload):
    if mode=="su":return su(**payload)
    if mode=="supplied":return supplied(**payload)
    if mode=="character-moment":return character_moment(**payload)
    if mode=="supplied-character-moment":return supplied_character_moment(**payload)
    raise ValueError("unknown intertwiner mode")
