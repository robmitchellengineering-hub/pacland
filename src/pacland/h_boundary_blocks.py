"""H boundary reconstruction, orthogonal compression and signed gluing.

No boundary function is synthesized: Gram matrices, mixed moments and
replica norms are supplied or evaluated from the same finite weighted
Wilson factors. Orthogonal projection in a COMMON positive boundary
metric makes the two-sided error a residual-residual product.
"""
from fractions import Fraction as Q
from math import prod
import json
import sympy as s
from .h_heat_moments import _psd
from .h_wilson_occupations import compile,poisson_tail,sqrt_upper
from .h_spin_network import contract


def _c(x):
    def f(y):
        if type(y) not in (int,str):raise ValueError("exact rational required")
        z=Q(y);return s.Rational(z.numerator,z.denominator)
    if isinstance(x,list):
        if len(x)!=2:raise ValueError("complex entry must be [re,im]")
        return f(x[0])+s.I*f(x[1])
    return f(x)


def _mat(x):
    if not isinstance(x,list) or not x or not x[0] or any(len(r)!=len(x[0]) for r in x):
        raise ValueError("nonempty rectangular matrix required")
    return s.Matrix([[_c(a) for a in row] for row in x])


def _enc(v):
    a,b=s.expand(v).as_real_imag()
    return str(a) if not b else [str(a),str(b)]


def _rows(M):
    return [[_enc(a) for a in row] for row in M.tolist()]


def _positive(M):
    if M.rows!=M.cols or M!=M.H:return False
    a=M.applyfunc(s.re);b=M.applyfunc(s.im)
    return _psd(a.row_join(-b).col_join(b.row_join(a)))[1] is None


def compress(gram,moments,norm,labels,channels):
    """Boundary Hilbert data: G_ij=<phi_i,phi_j>, Y_ia=<phi_i,F_a>,
    N_ab=<F_a,F_b>. Complex rational, same positive boundary metric.
    Gram dependencies eliminated exactly; residual Gram is N-C*KC.
    """
    G,Y,N=_mat(gram),_mat(moments),_mat(norm)
    if not isinstance(labels,list) or not isinstance(channels,list) or len(set(labels))!=len(labels) or len(set(channels))!=len(channels):
        raise ValueError("unique label and channel lists required")
    if G.shape!=(len(labels),len(labels)) or Y.shape!=(len(labels),len(channels)) or N.shape!=(len(channels),len(channels)):
        raise ValueError("Gram/moment/norm shape mismatch")
    if G.rows>128 or N.rows>64:raise ValueError("boundary Gram exceeds exact-work bound")
    if not _positive(G) or not _positive(N):
        raise ValueError("Gram and norm must be Hermitian positive semidefinite")
    piv=list(G.rref()[1])
    K=G.extract(piv,piv)
    Yr=Y.extract(piv,list(range(Y.cols)))
    C=K.inv()*Yr if piv else s.zeros(0,Y.cols)
    if G[:,piv]*C!=Y:raise ValueError("moments contradict boundary Gram dependencies")
    E=s.simplify(N-C.H*K*C)
    if not _positive(E):raise ValueError("negative residual Gram: inconsistent norm/moments")
    return dict(labels=labels,channels=channels,basis_indices=piv,basis_labels=[labels[i] for i in piv],
                gram=_rows(K),coefficients=_rows(C),residual_gram=_rows(E),
                norm=_rows(N),rank=len(piv),exact_channels=[name for j,name in enumerate(channels) if not E[j,j]],
                scope="conditional on common Hilbert-space Gram, moments and replica norms; finite projection only")


def _term(x):
    if not isinstance(x,dict) or set(x)-{"coefficient","words","boundary"} or not {"coefficient","words"}<=set(x):
        raise ValueError("source term needs coefficient and words")
    c=Q(x["coefficient"])
    words=x["words"]
    if not isinstance(words,list):raise ValueError("word list required")
    for w in words:
        if not isinstance(w,dict) or set(w)!={"edges","closed"} or type(w["closed"])!=bool or not isinstance(w["edges"],list) or not w["edges"] or any(type(v)!=int or not v for v in w["edges"]):
            raise ValueError("invalid word")
    bd=x.get("boundary",[])
    if not isinstance(bd,list):raise ValueError("boundary list required")
    for b in bd:
        if not isinstance(b,dict) or set(b)!={"word","corner","value"} or any(type(v)!=int for v in b.values()):
            raise ValueError("invalid boundary source label")
        if not 0<=b["word"]<len(words):raise ValueError("boundary word outside bank")
        w=words[b["word"]]
        if not 0<=b["corner"]<len(w["edges"])+(not w["closed"]):raise ValueError("invalid corner")
    return dict(coefficient=str(c),words=words,boundary=bd)


ONE=[dict(coefficient="1",words=[],boundary=[])]


def _terms(x):
    if not isinstance(x,list) or not x or len(x)>64:raise ValueError("bounded nonempty term list required")
    return [_term(a) for a in x]


def conjugate(terms):
    out=[]
    for t in terms:
        words=[dict(edges=[-e for e in reversed(w["edges"])],closed=w["closed"]) for w in t["words"]]
        boundary=[]
        for b in t["boundary"]:
            w=t["words"][b["word"]];m=len(w["edges"]);j=m-b["corner"]
            if w["closed"]:j%=m
            boundary.append(dict(word=b["word"],corner=j,value=b["value"]))
        out.append(dict(coefficient=t["coefficient"],words=words,boundary=boundary))
    return out


def multiply(a,b):
    if len(a)*len(b)>64:raise ValueError("source product exceeds exact-work limit")
    return [dict(coefficient=str(Q(x["coefficient"])*Q(y["coefficient"])),
                 words=x["words"]+y["words"],
                 boundary=x["boundary"]+[dict(word=z["word"]+len(x["words"]),corner=z["corner"],value=z["value"]) for z in y["boundary"]])
            for x in a for y in b]


def edges(terms):
    return {abs(e) for t in terms for w in t["words"] for e in w["edges"]}


def remap(terms,mp):
    return [dict(coefficient=x["coefficient"],words=[dict(edges=[mp.get(abs(e),abs(e))*(1 if e>0 else -1) for e in w["edges"]],closed=w["closed"]) for w in x["words"]],boundary=x["boundary"]) for x in terms]


def _integrals(n,faces,obs):
    if faces:
        r=compile(n,faces,obs)
        return {k:Q(v[0]) for k,v in r["raw_numerators"].items()},r["total_channels"]
    out={}
    for k,terms in obs.items():
        a=Q(0)
        for t in terms:
            r=contract(n,t["words"],t["boundary"]) if t["words"] else {"value":"1"}
            a+=Q(t["coefficient"])*Q(r["value"])
        out[k]=a
    return out,0


def _bound(n,terms):
    # Conservative sup-norm for linear combinations of closed normalized
    # traces and open words. Each unconstrained open corner costs at most n.
    return sum(abs(Q(t["coefficient"]))*n**sum(len(w["edges"])+1 for w in t["words"] if not w["closed"]) for t in terms)


def _tail(faces):
    return min(Q(1),sum(poisson_tail(2*Q(f["beta"]),f["cutoff"]) for f in faces))


def project(n,boundary_edges,faces,basis,channels=None,boundary_faces=None):
    """Reconstruct a finite Wilson block on a labelled boundary.
    Boundary weights belong to the SAME positive measure for both blocks.
    They are included ONCE in each Gram/moment/replica integral, never
    duplicated with the interior block. The block density F_a integrates
    its interior edges only, with the given source channel insertion.
    """
    if type(n)!=int or not 2<=n<=12 or not isinstance(boundary_edges,list) or any(type(e)!=int or e<=0 for e in boundary_edges) or len(set(boundary_edges))!=len(boundary_edges):
        raise ValueError("positive distinct boundary edge labels required")
    boundary=set(boundary_edges)
    boundary_faces=[] if boundary_faces is None else boundary_faces
    channels={} if channels is None else channels
    if not isinstance(faces,list) or not isinstance(boundary_faces,list) or not isinstance(basis,dict) or not 1<=len(basis)<=8 or not isinstance(channels,dict) or len(channels)>7 or "Z" in channels:
        raise ValueError("bounded face/basis/channel bank; Z reserved")
    def fls(xs):
        res=[]
        for f in xs:
            if not isinstance(f,dict) or set(f)!={"id","edges","beta","cutoff"}:raise ValueError("face fields required")
            if type(f["id"])!=str or not f["id"] or not isinstance(f["edges"],list) or not f["edges"] or any(type(e)!=int or not e for e in f["edges"]):
                raise ValueError("invalid face")
            b=Q(f["beta"]);k=f["cutoff"]
            if b<0 or type(k)!=int or not 0<=k<=100:raise ValueError("invalid coupling or cutoff")
            res.append(dict(id=f["id"],edges=f["edges"],beta=str(b),cutoff=k))
        return res
    F=fls(faces);W=fls(boundary_faces)
    if len({f["id"] for f in F+W})!=len(F+W) or any(not set(map(abs,f["edges"]))<=boundary for f in W):
        raise ValueError("boundary weights must use only boundary edges and distinct face IDs")
    labels=list(basis)
    B={k:_terms(v) for k,v in basis.items()}
    S={"Z":ONE,**{k:_terms(v) for k,v in channels.items()}}
    names=list(S)
    if any(type(k)!=str or not k for k in labels+names):raise ValueError("labels must be nonempty strings")
    if any(not edges(t)<=boundary for t in B.values()):raise ValueError("basis must use only boundary edges")
    internal=(set(abs(e) for f in F for e in f["edges"])|set().union(*(edges(t) for t in S.values())))-boundary
    # G = boundary metric alone. Y = block+boundary. N = two independent
    # interior replicas, common boundary and one copy of its weight.
    gobs={f"g{i}_{j}":multiply(conjugate(B[a]),B[b]) for i,a in enumerate(labels) for j,b in enumerate(labels) if i<=j}
    yobs={f"y{i}_{j}":multiply(conjugate(B[a]),S[b]) for i,a in enumerate(labels) for j,b in enumerate(names)}
    mx=max(boundary|internal|{0})
    mp={e:mx+i+1 for i,e in enumerate(sorted(internal))}
    replicas=[dict(f,id="replica:"+str(i)+":"+f["id"],edges=[mp.get(abs(e),abs(e))*(1 if e>0 else -1) for e in f["edges"]]) for i,f in enumerate(F)]
    if len({f["id"] for f in W+F+replicas})!=len(W+F+replicas):raise ValueError("replica face label collision")
    nobs={f"n{i}_{j}":multiply(conjugate(S[a]),remap(S[b],mp)) for i,a in enumerate(names) for j,b in enumerate(names) if i<=j}
    g,gw=_integrals(n,W,gobs)
    y,yw=_integrals(n,W+F,yobs)
    norms,nw=_integrals(n,W+F+replicas,nobs)
    G=[[str(g[f"g{min(i,j)}_{max(i,j)}"]) for j in range(len(labels))] for i in range(len(labels))]
    Y=[[str(y[f"y{i}_{j}"]) for j in range(len(names))] for i in range(len(labels))]
    N=[[str(norms[f"n{min(i,j)}_{max(i,j)}"]) for j in range(len(names))] for i in range(len(names))]
    out=compress(G,Y,N,labels,names)
    out.update(observed_gram=G,observed_moments=Y,observed_norm=N)
    out.update(n=n,boundary_edges=sorted(boundary),interior_edges=sorted(internal),
               face_ids=[f["id"] for f in F],boundary_face_ids=[f["id"] for f in W],
               signature=json.dumps(dict(n=n,boundary=sorted(boundary),boundary_faces=W,basis=B),sort_keys=True,separators=(",",":")),
               interior_tail=str(_tail(F)),boundary_tail=str(_tail(W)),
               source_bounds={k:str(_bound(n,v)) for k,v in S.items()},
               channel_work=dict(gram=gw,moments=yw,replica_norms=nw))
    return out


def _compressed_matrices(r):
    p=len(r["basis_indices"]);m=len(r["channels"])
    K=_mat(r["gram"]) if p else s.zeros(0,0)
    C=_mat(r["coefficients"]) if p else s.zeros(0,m)
    E=_mat(r["residual_gram"])
    if K.shape!=(p,p) or C.shape!=(p,m) or E.shape!=(m,m) or not _positive(K) or (p and K.det()<=0) or not _positive(E):
        raise ValueError("invalid compressed block certificate")
    return K,C,E


def glue(left,right,returns=None,q=None,hermitian=True):
    """Real part of common-boundary Hermitian pairing of projected blocks.
    If hermitian=False, caller must provide a conjugation-stable real-valued
    boundary basis and real-valued block channels; this implementation
    deliberately rejects that unverified shortcut and uses the Hermitian
    form. To obtain bilinear glue, conjugate the left source block.
    """
    if hermitian is not True:raise ValueError("use Hermitian glue; conjugate the left source for bilinear contraction")
    if left.get("signature")!=right.get("signature") or left["labels"]!=right["labels"] or left["basis_indices"]!=right["basis_indices"]:
        raise ValueError("boundary basis or weighted metric mismatch")
    physical="signature" in left and "signature" in right
    if physical and (set(left["interior_edges"])&set(right["interior_edges"]) or set(left["face_ids"])&set(right["face_ids"])):
        raise ValueError("interior edges or face ownership overlap")
    K,CL,EL=_compressed_matrices(left);KR,CR,ER=_compressed_matrices(right)
    if K!=KR:raise ValueError("boundary Gram mismatch")
    P=CL.H*K*CR
    lc=left["channels"];rc=right["channels"]
    if "Z" not in lc or "Z" not in rc:raise ValueError("both blocks need Z channels")
    def form(pairs,weights):
        W=s.zeros(len(lc),len(rc))
        for (a,b),v in zip(pairs,weights):W[lc.index(a),rc.index(b)]+=v
        center=s.re(s.trace(W.T*P))
        # Nuclear norm bound on the unknown cross-residual pairing:
        # ||E_L^(1/2) W E_R^(1/2)||_*² <= rank * Frobenius².
        rank=min(EL.rank(),ER.rank(),W.rank())
        e2=s.re(s.trace(W.H*EL*W*ER))*rank
        if e2<0:raise ArithmeticError("negative squared signed residual bound")
        error=sqrt_upper(Q(str(e2)))
        return Q(str(center)),error,Q(str(e2))
    def interval(center,error):return [str(center-error),str(center+error)]
    c,e,e2=form([("Z","Z")],[s.S.One])
    out=dict(projected_denominator=str(c),denominator_interval=interval(c,e),denominator_residual_bound_squared=str(e2))
    delta=Q(0)
    if physical:delta=min(Q(1),Q(left["interior_tail"])+Q(right["interior_tail"])+Q(left["boundary_tail"]))
    def reading(pairs,weights):
        v,r,r2=form(pairs,weights)
        result=dict(projected_numerator=str(v),residual_bound_squared=str(r2),numerator_interval=interval(v,r))
        if c-e<=0:
            result["normalized_interval"]=None
            return result
        cand=[a/b for a in (v-r,v+r) for b in (c-e,c+e)]
        lo,hi=min(cand),max(cand)
        result["normalized_interval"]=[str(lo),str(hi)]
        if physical:
            B=sum(abs(Q(str(w)))*Q(left["source_bounds"][a])*Q(right["source_bounds"][b]) for (a,b),w in zip(pairs,weights))
            err=2*B*delta
            result["full_law_interval"]=[str(lo-err),str(hi+err)]
        return result
    out["pairs"]={a:{b:reading([(a,b)],[s.S.One]) for b in rc} for a in lc}
    if (q is None)!=(returns is None):raise ValueError("supply both q and three return pairs")
    if q is not None:
        q=_c(q)
        if not q.is_real or not 0<q<1 or not isinstance(returns,list) or len(returns)!=3 or any(not isinstance(p,list) or len(p)!=2 or p[0] not in lc or p[1] not in rc for p in returns):
            raise ValueError("invalid q or return channel pairs")
        out["signed_defect"]=reading(returns,[q,-(1+q),s.S.One])
    out.update(total_occupation_tail=str(delta) if physical else None,
               scope="Hermitian common-boundary glue; projection residual bound is quadratic. "
                     "Full-law intervals require same labelled finite Wilson blocks and shared boundary weight; no continuum or heat identification inferred.")
    return out


def heat_glue(left,right,left_lags,right_channels,q,balance=None):
    """Certificate on an entire preparation bank with common right boundary
    sources. The left_lags lists are paired R0,R1,R2 source channel labels;
    same ordering as right_channels. First combine the signed left source
    in its residual Gram, then form a bound valid for *every* coefficient
    vector. No diagonal tests or per-entry absolute cancellation losses.
    """
    if left.get("signature")!=right.get("signature") or left["labels"]!=right["labels"] or left["basis_indices"]!=right["basis_indices"]:
        raise ValueError("boundary basis or weighted metric mismatch")
    physical="signature" in left and "signature" in right
    if physical and (set(left["interior_edges"])&set(right["interior_edges"]) or set(left["face_ids"])&set(right["face_ids"])):
        raise ValueError("interior edges or face ownership overlap")
    K,CL,EL=_compressed_matrices(left);KR,CR,ER=_compressed_matrices(right)
    if K!=KR:raise ValueError("boundary Gram mismatch")
    lc,rc=left["channels"],right["channels"]
    if "Z" not in lc or "Z" not in rc:raise ValueError("Z channel missing")
    if not isinstance(right_channels,list) or not right_channels or any(a not in rc for a in right_channels):
        raise ValueError("nonempty known right preparation channels required")
    m=len(right_channels)
    if not isinstance(left_lags,list) or len(left_lags)!=3 or any(not isinstance(u,list) or len(u)!=m or any(a not in lc for a in u) for u in left_lags):
        raise ValueError("three aligned left source banks required")
    q=_c(q)
    if not q.is_real or not 0<q<1:raise ValueError("q must be real in (0,1)")
    weights=[q,-(1+q),s.S.One]
    J=s.zeros(len(lc),m);I=s.zeros(len(rc),m)
    for j,a in enumerate(right_channels):I[rc.index(a),j]=1
    for w,u in zip(weights,left_lags):
        for j,a in enumerate(u):J[lc.index(a),j]+=w
    M=J.H*CL.H*K*CR*I
    center=(M+M.H)/2
    A=J.H*EL*J;B=I.H*ER*I
    if A==s.zeros(m) or B==s.zeros(m):
        T=s.zeros(m);lam=s.S.One
    else:
        if balance is None:
            lam=s.Rational(str(sqrt_upper(Q(str(s.trace(B)/s.trace(A))))))
        else:
            lam=_c(balance)
        if not lam.is_real or lam<=0:raise ValueError("positive rational balance required")
        T=(lam*A+B/lam)/2
    lower=center-T;upper=center+T
    ok=_positive(lower)
    # Exact realification gives a complex coefficient witness when the
    # entire upper bound is negative in a direction.
    U=upper.applyfunc(s.re);V=upper.applyfunc(s.im)
    _,witness=_psd(U.row_join(-V).col_join(V.row_join(U)))
    negative=None
    if witness is not None:
        negative=[_enc(x+s.I*y) for x,y in zip(witness[:m],witness[m:])]
    zL=lc.index("Z");zR=rc.index("Z")
    z=Q(str(s.re((CL.H*K*CR)[zL,zR])))
    ze=sqrt_upper(Q(str(EL[zL,zL]*ER[zR,zR])))
    out=dict(q=str(q),balance=str(lam),projected_signed_gram=_rows(center),
             signed_left_residual_gram=_rows(A),right_residual_gram=_rows(B),
             residual_form_bound=_rows(T),truncated_lower_form=_rows(lower),
             truncated_upper_form=_rows(upper),truncated_nonnegative=ok,
             robust_negative_coefficients=negative,
             denominator_interval=[str(z-ze),str(z+ze)],
             scope="same labelled source bank; Hermitian forms on all coefficients; "
                   "physical heat identification and continuum limit not inferred")
    if physical and z-ze>0:
        # For the full exponential law, conditional Taylor truncation changes
        # a normalized signed source by <= 2 delta supnorm. A weighted
        # Cauchy-Schwarz bound gives a diagonal quadratic form.
        delta=min(Q(1),Q(left["interior_tail"])+Q(right["interior_tail"])+Q(left["boundary_tail"]))
        r=[Q(right["source_bounds"][a]) for a in right_channels]
        e=[Q(0)]*m
        for w,u in zip(weights,left_lags):
            l=[Q(left["source_bounds"][a]) for a in u]
            for j in range(m):e[j]+=delta*abs(Q(str(w)))*(sum(l)*l[j]+sum(r)*r[j])
        D=s.diag(*[s.Rational(str(x)) for x in e])
        out["full_law_cutoff_form"]=_rows(D)
        if ok:
            F=lower/s.Rational(str(z+ze))-D
            out["full_law_lower_form"]=_rows(F)
            out["full_law_nonnegative"]=_positive(F)
        else:out["full_law_nonnegative"]=False
    return out


def compose(left,middle,right,left_channel="Z",middle_channel="Z",right_channel="Z"):
    """Two successive partial glues through a verified product boundary basis.
    Middle uses X_i(x)*conj(Y_j(y)), with x- and y-metrics disjoint.
    Output includes the coarse right-interface coefficients and a rigorous
    general Hilbert-Schmidt error (linear when input compressions are not
    exact). No assumption of interface-only orthogonality for these errors.
    """
    if any("signature" not in x for x in (left,middle,right)):
        raise ValueError("compose requires labelled physical block certificates")
    l,m,r=[json.loads(x["signature"]) for x in (left,middle,right)]
    X,Y=set(l["boundary"]),set(r["boundary"])
    if X&Y or set(m["boundary"])!=X|Y or len({l["n"],m["n"],r["n"]})!=1:
        raise ValueError("inconsistent disjoint product interfaces")
    def canonical_faces(fs):return sorted(json.dumps(f,sort_keys=True) for f in fs)
    if canonical_faces(l["boundary_faces"]+r["boundary_faces"])!=canonical_faces(m["boundary_faces"]):
        raise ValueError("middle must use each interface weight exactly once")
    if any(a["rank"]!=len(a["labels"]) for a in (left,middle,right)):
        raise ValueError("use independent retained basis labels for product composition")
    for i,a in enumerate((left,middle,right)):
        for b in (left,middle,right)[i+1:]:
            if set(a["interior_edges"]) & (set(b["interior_edges"])|set(b["boundary_edges"])) or set(b["interior_edges"])&set(a["boundary_edges"]) or set(a["face_ids"])&(set(b["face_ids"])|set(b["boundary_face_ids"])) or set(b["face_ids"])&set(a["boundary_face_ids"]):
                raise ValueError("interior ownership overlaps another block")
    expected=[multiply(l["basis"][a],conjugate(r["basis"][b])) for a in left["labels"] for b in right["labels"]]
    if [m["basis"][a] for a in middle["labels"]]!=expected:
        raise ValueError("middle basis must be ordered X_i times conjugate(Y_j)")
    GX,CL,EL=_compressed_matrices(left)
    GM,CM,EM=_compressed_matrices(middle)
    GY,CR,ER=_compressed_matrices(right)
    if GM!=s.kronecker_product(GX,GY.conjugate()):raise ValueError("product metric not established")
    i=left["channels"].index(left_channel);j=middle["channels"].index(middle_channel);k=right["channels"].index(right_channel)
    L=CL[:,i];M=s.Matrix(len(left["labels"]),len(right["labels"]),list(CM[:,j]));R=CR[:,k]
    # F_coarse(y) has coefficients on conjugate Y; return its conjugate
    # coefficients in the original right interface basis.
    h=L.H*GX*M
    coarse=h.H
    v=(coarse.H*GY*R)[0]
    def root(x):return sqrt_upper(Q(str(s.re(x))))
    epsL=root(EL[i,i]);epsM=root(EM[j,j]);epsR=root(ER[k,k])
    lp=root((L.H*GX*L)[0]);mp=root((CM[:,j].H*GM*CM[:,j])[0]);rp=root((R.H*GY*R)[0])
    nl=root(_mat(left["norm"])[i,i]);nm=root(_mat(middle["norm"])[j,j]);nr=root(_mat(right["norm"])[k,k])
    coarse_error=min(epsL*nm+lp*epsM,epsL*mp+nl*epsM)
    hp=root((coarse.H*GY*coarse)[0])
    error=min(coarse_error*nr+hp*epsR,epsL*nm*nr+lp*epsM*nr+lp*mp*epsR)
    return dict(value=_enc(v),absolute_error=str(error),coarse_conjugate_coefficients=[_enc(x) for x in coarse],
                coarse_error=str(coarse_error),coarse_basis_labels=right["labels"],
                scope="two partial glues with verified disjoint product boundary metrics; "
                      "general Hilbert-Schmidt approximation bound, exact when all residuals vanish; "
                      "unnormalized shifted polynomial Wilson channels")


def run(mode="project",**payload):
    if mode=="compress":return compress(**payload)
    if mode=="project":return project(**payload)
    if mode=="glue":return glue(**payload)
    if mode=="heat-glue":return heat_glue(**payload)
    if mode=="compose":return compose(**payload)
    raise ValueError("unknown boundary-block mode")
