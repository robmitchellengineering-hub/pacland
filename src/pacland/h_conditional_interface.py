"""H interface-only projection while leaving external boundary functions intact.

Measure products of interface moments using replicas with external links
shared but interface AND interior links replicated. This certifies the norm
of the conditional projection, not merely a fitted full-boundary rank.
"""
import sympy as s
from fractions import Fraction as Q
from .h_boundary_blocks import (_mat,_rows,_c,_positive,_integrals,_terms,
    ONE,edges,multiply,conjugate,remap)
from .h_wilson_occupations import sqrt_upper


def _indices(selection,m):
    return [i*m+a for i in selection for a in range(m)]


def conditional(gram,coefficient_gram,norm,labels,channels,selected=None):
    """G=<phi_i,phi_j>_Y; M_(i,a),(j,b)=<y_i,a,y_j,b>_X, where
    y_i,a(x)=<phi_i,F_a(x,.)>_Y. N=<F_a,F_b>_{X,Y}.
    """
    G,M,N=map(_mat,(gram,coefficient_gram,norm))
    k=len(labels);m=len(channels)
    if len(set(labels))!=k or len(set(channels))!=m or G.shape!=(k,k) or M.shape!=(k*m,k*m) or N.shape!=(m,m):
        raise ValueError("conditional Gram shape/labels mismatch")
    if k*m>128 or not all(_positive(x) for x in (G,M,N)):
        raise ValueError("positive exact bounded conditional Gram data required")
    piv=list(G.rref()[1]);K=G.extract(piv,piv)
    # If phi_i is dependent, its mixed functions are dependent with the
    # conjugate feature coefficients. In the Gram of those functions the
    # row multiplier is G[:,piv]K^-1 (conjugate y on the row).
    L=s.simplify(G[:,piv]*K.inv()) if piv else s.zeros(k,0)
    T=s.kronecker_product(L.conjugate(),s.eye(m))
    Mp=M.extract(_indices(piv,m),_indices(piv,m))
    if s.simplify(T*Mp*T.H-M)!=s.zeros(k*m):
        raise ValueError("conditional moments violate interface Gram dependencies")
    def evaluate(p):
        if not p:return s.zeros(m)
        Ki=G.extract(p,p).inv()
        return s.simplify(s.Matrix(m,m,lambda a,b:sum(Ki[i,j]*M[p[i]*m+a,p[j]*m+b] for i in range(len(p)) for j in range(len(p)))))
    full=N-evaluate(piv)
    if not _positive(full):
        raise ValueError("negative full conditional residual: inconsistent moments")
    if selected is None:p=piv
    else:
        if not isinstance(selected,list) or len(set(selected))!=len(selected) or any(x not in labels for x in selected):
            raise ValueError("invalid selected interface basis")
        p=[labels.index(x) for x in selected]
        if p and G.extract(p,p).det()==0:
            raise ValueError("selected interface basis dependent")
    E=s.simplify(N-evaluate(p))
    if not _positive(E):raise ArithmeticError("negative conditional residual")
    return dict(labels=labels,channels=channels,selected=[labels[i] for i in p],
                rank=len(p),residual_gram=_rows(E),projected_norm=_rows(N-E),
                exact_channels=[a for i,a in enumerate(channels) if not E[i,i]],
                scope="interface projection only; external functions remain unprojected; exact observed Gram contract required")


def _residual_bound(EL,ER,W):
    rank=min(EL.rank(),ER.rank(),W.rank())
    v=s.re(s.trace(W.H*EL*W*ER))*rank
    if v<0:raise ArithmeticError("negative conditional signed bound")
    return v


def choose(left,right,weights,initial=None,target_squared="0",max_rank=None):
    """Choose nested common interface basis reducing signed PARTIAL-glue
    Hilbert-Schmidt error squared. Left/right contain the same labelled G
    and their own conditional mixed-function Gram and norm.
    """
    labels=left["labels"]
    if labels!=right["labels"] or _mat(left["gram"])!=_mat(right["gram"]):
        raise ValueError("common labelled interface Gram required")
    if left.get("interface_signature")!=right.get("interface_signature"):
        raise ValueError("common interface source labels and weights required")
    if "interface_signature" in left:
        lx=set(left["external_edges"]);rx=set(right["external_edges"])
        li=set(left["internal_edges"]);ri=set(right["internal_edges"])
        if (lx|li)&(rx|ri) or set(left["face_ids"])&set(right["face_ids"]):
            raise ValueError("external and interior block ownership must be disjoint")
    W=_mat(weights)
    if W.shape!=(len(left["channels"]),len(right["channels"])) or W!=W.applyfunc(s.re):
        raise ValueError("real signed coefficient matrix must align with channel banks")
    target=_c(target_squared)
    if not target.is_real or target<0:raise ValueError("nonnegative exact target required")
    G=_mat(left["gram"]);rank=len(G.rref()[1])
    max_rank=rank if max_rank is None else max_rank
    if type(max_rank)!=int or not 0<=max_rank<=rank:raise ValueError("invalid rank budget")
    chosen=[] if initial is None else list(initial)
    if len(chosen)>max_rank:raise ValueError("initial basis exceeds budget")
    def calc(data,S):
        return conditional(data["gram"],data["coefficient_gram"],data["norm"],data["labels"],data["channels"],S)
    def state(S):
        l=calc(left,S);r=calc(right,S)
        E,F=_mat(l["residual_gram"]),_mat(r["residual_gram"])
        return l,r,E,F,_residual_bound(E,F,W)
    history=[]
    status="rank_budget"
    while True:
        L,R,E,F,value=state(chosen)
        if value<=target:status="target_met";break
        if len(chosen)>=max_rank:break
        candidates=[]
        for i,name in enumerate(labels):
            if name in chosen:continue
            p=[labels.index(x) for x in chosen+[name]]
            if G.extract(p,p).det()==0:continue
            l,r,e,f,bound=state(chosen+[name])
            if not _positive(E-e) or not _positive(F-f) or bound>value:
                raise ArithmeticError("conditional Loewner nesting failed")
            candidates.append((value-bound,-i,name))
        if not candidates or max(x[0] for x in candidates)==0:
            status="no_immediate_target_gain";break
        gain,_,name=max(candidates)
        chosen.append(name)
        history.append(dict(selected=name,bound_squared_reduction=str(gain)))
    return dict(status=status,selected=chosen,history=history,bound_squared=str(value),
                bound=str(sqrt_upper(Q(str(value)))),left_residual=L["residual_gram"],right_residual=R["residual_gram"],
                scope="signed partial interface glue L2 norm over disjoint outer boundaries; "
                      "common conditional orthogonal projection; no continuum rate inferred")


def measure(n,external_edges,interface_edges,faces,basis,channels=None,
            external_faces=None,interface_faces=None):
    """Finite defining SU(n) Wilson conditional measurements.
    External boundary weights W_X are shared in both replica integrals.
    Interface weights W_Y are shared for N, duplicated for M.
    """
    if type(n)!=int or not 2<=n<=12 or not isinstance(external_edges,list) or not isinstance(interface_edges,list) or any(type(e)!=int or e<=0 for e in external_edges+interface_edges) or len(set(external_edges+interface_edges))!=len(external_edges+interface_edges):
        raise ValueError("disjoint positive labelled external and interface edges required")
    X=set(external_edges);Y=set(interface_edges)
    external_faces=[] if external_faces is None else external_faces
    interface_faces=[] if interface_faces is None else interface_faces
    channels={} if channels is None else channels
    if not isinstance(basis,dict) or not basis or not isinstance(channels,dict) or "Z" in channels or len(basis)*(len(channels)+1)>10:
        raise ValueError("bounded interface feature/channel bank; Z reserved")
    def fls(fs):
        if not isinstance(fs,list):raise ValueError("face list required")
        out=[]
        for f in fs:
            if not isinstance(f,dict) or set(f)!={"id","edges","beta","cutoff"} or type(f["id"])!=str or not f["id"] or not isinstance(f["edges"],list) or not f["edges"] or any(type(e)!=int or not e for e in f["edges"]):
                raise ValueError("invalid face")
            b=Q(f["beta"]);k=f["cutoff"]
            if b<0 or type(k)!=int or not 0<=k<=100:raise ValueError("invalid face weight")
            out.append(dict(id=f["id"],edges=f["edges"],beta=str(b),cutoff=k))
        return out
    F,WX,WY=fls(faces),fls(external_faces),fls(interface_faces)
    if len({f["id"] for f in F+WX+WY})!=len(F+WX+WY) or any(not set(map(abs,f["edges"]))<=X for f in WX) or any(not set(map(abs,f["edges"]))<=Y for f in WY):
        raise ValueError("face ownership or separable boundary weights invalid")
    B={k:_terms(v) for k,v in basis.items()}
    S={"Z":ONE,**{k:_terms(v) for k,v in channels.items()}}
    labels=list(B);names=list(S)
    if any(not edges(t)<=Y for t in B.values()):
        raise ValueError("interface basis uses external or interior links")
    internal=(set(abs(e) for f in F for e in f["edges"])|set().union(*(edges(t) for t in S.values())))-X-Y
    mx=max(X|Y|internal|{0})
    def duplication(variables,fs,prefix):
        mp={e:mx+j+1 for j,e in enumerate(sorted(variables))}
        new=[dict(f,id=prefix+str(j)+":"+f["id"],edges=[mp.get(abs(e),abs(e))*(1 if e>0 else -1) for e in f["edges"]]) for j,f in enumerate(fs)]
        return mp,new
    def ensure(fs):
        if len({f["id"] for f in fs})!=len(fs):raise ValueError("replica face label collision")
    # G_Y: interface only.
    gobs={f"g{i}_{j}":multiply(conjugate(B[a]),B[b]) for i,a in enumerate(labels) for j,b in enumerate(labels) if i<=j}
    g,gw=_integrals(n,WY,gobs)
    # N: same external and interface links, independent interiors.
    mp,dup=duplication(internal,F,"norm:")
    nf=F+WX+WY+dup;ensure(nf)
    nobs={f"n{i}_{j}":multiply(conjugate(S[a]),remap(S[b],mp)) for i,a in enumerate(names) for j,b in enumerate(names) if i<=j}
    N,nw=_integrals(n,nf,nobs)
    # M: same external X, independent internal+interface links. The two
    # interface measures are independent copies; WX appears only once.
    mp,dup=duplication(internal|Y,F+WY,"partial:")
    cf=F+WX+WY+dup;ensure(cf)
    keys=[(a,b) for a in labels for b in names]
    cobs={f"c{i}_{j}":multiply(multiply(conjugate(S[b]),B[a]),remap(multiply(S[d],conjugate(B[c])),mp))
          for i,(a,b) in enumerate(keys) for j,(c,d) in enumerate(keys) if i<=j}
    C,cw=_integrals(n,cf,cobs)
    def sym(vals,prefix,k):
        return [[str(vals[f"{prefix}{min(i,j)}_{max(i,j)}"]) for j in range(k)] for i in range(k)]
    out=dict(gram=sym(g,"g",len(labels)),coefficient_gram=sym(C,"c",len(keys)),norm=sym(N,"n",len(names)),labels=labels,channels=names,
             interface_signature=__import__("json").dumps(dict(n=n,interface=sorted(Y),weights=WY,basis=B),sort_keys=True,separators=(",",":")),
             external_edges=sorted(X),internal_edges=sorted(internal),face_ids=[f["id"] for f in F+WX],channel_work=dict(gram=gw,norm=nw,conditional_moments=cw))
    out["full_projection"]=conditional(out["gram"],out["coefficient_gram"],out["norm"],labels,names)
    return out


def run(mode="measure",**kw):
    if mode=="measure":return measure(**kw)
    if mode=="conditional":return conditional(**kw)
    if mode=="choose":return choose(**kw)
    raise ValueError("unknown conditional interface mode")
