"""Exact adaptive signed boundary selection and vacuum-aware relative slack.

All observations use one common Hilbert boundary metric. The monotone
Loewner update holds at fixed positive balance, retaining signed source
combinations BEFORE the residual bound. Certificates refer only to the
supplied preparation bank and metric.
"""
import sympy as s
from .h_boundary_blocks import _mat,_rows,_enc,_c,_positive,compress
from .h_heat_moments import _psd


def _negative(M):
    if M.rows==0:return None
    U=M.applyfunc(s.re);V=M.applyfunc(s.im)
    _,w=_psd(U.row_join(-V).col_join(V.row_join(U)))
    if w is None:return None
    v=s.Matrix([a+s.I*b for a,b in zip(w[:M.rows],w[M.rows:])])
    if s.re((v.H*M*v)[0])>=0:raise ArithmeticError("negative direction replay failed")
    return v


def _vec(v):return [_enc(x) for x in v]


def _pencil(A,L,cap,steps):
    if A.shape!=L.shape or A!=A.H or L!=L.H:raise ValueError("same-size Hermitian pencil required")
    if not _positive(A):
        return dict(status="reference_indefinite",witness=_vec(_negative(A)))
    if _positive(L):
        return dict(status="certified",slack_bracket=["0","0"],kernel_dimension=A.rows-A.rank())
    n=A.rows;piv=list(A.rref()[1]);r=len(piv);null=A.nullspace()
    K=s.Matrix.hstack(*null) if null else s.zeros(n,0)
    P=s.eye(n)[:,piv]
    if not r:
        return dict(status="kernel_obstruction",witness=_vec(_negative(L)),kernel_dimension=n)
    Aplus=P.H*A*P
    F=P.H*L*P
    C=K.H*L*K
    B=P.H*L*K
    if C.rows:
        w=_negative(C)
        if w is not None:
            return dict(status="kernel_obstruction",kernel_dimension=K.cols,witness=_vec(K*w))
        for z in C.nullspace():
            v=B*z
            if v!=s.zeros(r,1):
                # k in kernel A, also L quadratic zero; take k+t u.
                # Re <u,L k> = -||B z||². For any finite slack sufficiently
                # small positive t gives a negative quadratic form.
                return dict(status="kernel_cross_obstruction",kernel_dimension=K.cols,
                            kernel_zero=_vec(K*z),cross_direction=_vec(-P*v),
                            cross_form=_enc(((-P*v).H*L*K*z)[0]))
        idx=list(C.rref()[1])
        if idx:
            D=B[:,idx];F=s.simplify(F-D*C.extract(idx,idx).inv()*D.H)
    # Remaining pencil has positive definite metric Aplus; feasibility
    # above is exact. Check requested finite slack budget then bracket.
    if not _positive(F+cap*Aplus):
        return dict(status="outside_budget",kernel_dimension=K.cols,
                    cap=str(cap),witness=_vec(_negative(L+cap*A)))
    lo=s.S.Zero;hi=cap
    if _positive(F):hi=s.S.Zero
    else:
        for _ in range(steps):
            mid=(lo+hi)/2
            if _positive(F+mid*Aplus):hi=mid
            else:lo=mid
    if not _positive(L+hi*A):raise ArithmeticError("lifted relative pencil certificate failed")
    return dict(status="certified",kernel_dimension=K.cols,slack_bracket=[str(lo),str(hi)])


def relative_slack(reference,lower,cap,steps=24):
    """Smallest nonnegative eta (bracketed) with lower+eta*reference PSD.
    reference is a certified lower form for the actual drop D0.
    Kernel constraints are tested exactly before bisection.
    """
    cap=_c(cap)
    if not cap.is_real or cap<0 or type(steps)!=int or not 0<=steps<=64:
        raise ValueError("nonnegative rational cap and bounded steps required")
    return _pencil(_mat(reference),_mat(lower),cap,steps)


def adaptive(gram,left_moments,right_moments,left_norm,right_norm,labels,
             left_channels,right_channels,left_lags,right_bank,q,cap,
             initial=None,max_rank=None,balance_drop=1,balance_signed=1,
             reference_penalty=None,signed_penalty=None):
    """Select shared boundary modes whose exact Loewner gain addresses a
    failed signed/reference preparation direction. Penalties, if supplied,
    must be valid PSD error forms in the same unnormalized units.
    """
    G,YL,YR,NL,NR=map(_mat,(gram,left_moments,right_moments,left_norm,right_norm))
    # Verify the full supplied observations once, including null relations.
    compress(gram,left_moments,left_norm,labels,left_channels)
    compress(gram,right_moments,right_norm,labels,right_channels)
    if not isinstance(right_bank,list) or not right_bank or any(x not in right_channels for x in right_bank):
        raise ValueError("known right bank required")
    m=len(right_bank)
    if not isinstance(left_lags,list) or len(left_lags)!=3 or any(not isinstance(row,list) or len(row)!=m or any(x not in left_channels for x in row) for row in left_lags):
        raise ValueError("three aligned left lag banks required")
    q,cap,b0,bq=map(_c,(q,cap,balance_drop,balance_signed))
    if not all(x.is_real for x in (q,cap,b0,bq)) or not 0<q<1 or not 0<=cap<1-q or min(b0,bq)<=0:
        raise ValueError("q, slack cap and positive fixed balances required; final q<1")
    max_rank=len(labels) if max_rank is None else max_rank
    if type(max_rank)!=int or not 0<=max_rank<=len(labels):
        raise ValueError("invalid rank budget")
    initial=[] if initial is None else initial
    if not isinstance(initial,list) or any(x not in labels for x in initial) or len(set(initial))!=len(initial) or len(initial)>max_rank:
        raise ValueError("invalid initial boundary basis")
    S=[labels.index(x) for x in initial]
    if S and G.extract(S,S).det()==0:raise ValueError("initial basis dependent")
    D0=s.zeros(m) if reference_penalty is None else _mat(reference_penalty)
    Dq=s.zeros(m) if signed_penalty is None else _mat(signed_penalty)
    if D0.shape!=(m,m) or Dq.shape!=(m,m) or not _positive(D0) or not _positive(Dq):
        raise ValueError("penalties must be PSD preparation forms")
    I=s.zeros(len(right_channels),m)
    J0=s.zeros(len(left_channels),m);Jq=s.zeros(len(left_channels),m)
    for j,x in enumerate(right_bank):I[right_channels.index(x),j]+=1
    for J,weights in ((J0,[1,-1,0]),(Jq,[q,-1-q,1])):
        for w,row in zip(weights,left_lags):
            for j,x in enumerate(row):J[left_channels.index(x),j]+=w
    def state(S):
        K=G.extract(S,S);Ki=K.inv() if S else s.zeros(0,0)
        L=YL.extract(S,list(range(YL.cols)));R=YR.extract(S,list(range(YR.cols)))
        P=L.H*Ki*R
        EL=NL-L.H*Ki*L;ER=NR-R.H*Ki*R
        if not _positive(EL) or not _positive(ER):raise ArithmeticError("residual certificate lost")
        def lo(J,b,penalty):
            M=J.H*P*I
            A=J.H*EL*J;B=I.H*ER*I
            # Deliberately retain the SAME AM-GM bound even if A or B is
            # exactly zero, so nested projection is Loewner-monotone.
            return s.simplify((M+M.H)/2-(b*A+B/b)/2-penalty)
        return lo(J0,b0,D0),lo(Jq,bq,Dq),Ki,L,R
    def gain(j,S,Ki,L,R):
        grow=G.extract([j],S)
        d=s.simplify(G[j,j]-(grow*Ki*grow.H)[0])
        if d==0:return None
        if d<0:raise ArithmeticError("negative orthogonal boundary norm")
        a=s.simplify(YL[j,:]-grow*Ki*L);b=s.simplify(YR[j,:]-grow*Ki*R)
        def f(J,balance):
            w=balance*a*J+b*I
            return s.simplify(w.H*w/(2*balance*d))
        return f(J0,b0),f(Jq,bq)
    hist=[]
    status="rank_budget";cert=None
    while True:
        A,L,Ki,Y0,Y1=state(S)
        if _positive(L):
            cert=dict(status="certified",slack_bracket=["0","0"])
            status="certified";break
        if _positive(A):
            witness=_negative(L+cap*A)
            if witness is None:
                cert=_pencil(A,L,cap,24)
                if cert["status"]!="certified":raise ArithmeticError("relative certificate mismatch")
                status="certified";break
            aim="signed_at_cap"
        else:
            witness=_negative(A);aim="reference"
        if len(S)>=max_rank:break
        ranked=[]
        for j in range(len(labels)):
            if j in S:continue
            gains=gain(j,S,Ki,Y0,Y1)
            if gains is None:continue
            D= gains[0] if aim=="reference" else gains[1]+cap*gains[0]
            score=s.re((witness.H*D*witness)[0])
            ranked.append((score,-j,j,gains))
        if not ranked or max(x[0] for x in ranked)==0:
            status="candidate_span_cannot_improve_direction"
            # independent full-span check on the same fixed failed form
            full=list(G.rref()[1]);Af,Lf,*_=state(full)
            bad=Af if aim=="reference" else Lf+cap*Af
            if s.re((witness.H*bad*witness)[0])>=0:raise ArithmeticError("zero-gain span certificate failed")
            break
        _,_,j,(Ainc,Linc)=max(ranked,key=lambda x:(x[0],x[1]))
        score=s.re((witness.H*(Ainc if aim=="reference" else Linc+cap*Ainc)*witness)[0])
        A1,L1,*_=state(S+[j])
        if A1-A!=Ainc or L1-L!=Linc or not _positive(Ainc) or not _positive(Linc):
            raise ArithmeticError("signed Loewner update replay failed")
        hist.append(dict(selected=labels[j],target=aim,witness=_vec(witness),gain=_enc(score)))
        S.append(j)
    out=dict(status=status,selected=[labels[i] for i in S],rank=len(S),history=hist,
             reference_lower=_rows(A),signed_lower=_rows(L),base_q=str(q),cap=str(cap),
             scope="relative finite preparation-bank certificate conditional on same actual source data "
                   "and supplied unnormalized penalties; continuum uniformity not inferred")
    if cert is not None:
        out["relative"]=cert;out["certified_q"]=str(q+_c(cert["slack_bracket"][1]))
    else:
        out["failed_direction"]=_vec(witness)
        out["failed_target"]=aim
    return out


def adaptive_blocks(left,right,left_lags,right_bank,q,cap,initial=None,max_rank=None,balance_drop=1,balance_signed=1):
    """Adaptive relative certificate with the actual finite exponential
    Wilson cutoff penalty, using complete candidate observations from
    project(). A basis-independent upper bound on the common truncated
    partition keeps the Loewner gain proof valid at every step.
    """
    if "signature" not in left or left["signature"]!=right.get("signature") or left["labels"]!=right["labels"] or left["observed_gram"]!=right["observed_gram"]:
        raise ValueError("same labelled positive boundary metric required")
    if set(left["interior_edges"])&set(right["interior_edges"]) or set(left["face_ids"])&set(right["face_ids"]):
        raise ValueError("block interior or face ownership overlaps")
    if not isinstance(right_bank,list) or not right_bank or any(x not in right["channels"] for x in right_bank) or not isinstance(left_lags,list) or len(left_lags)!=3 or any(len(row)!=len(right_bank) or any(x not in left["channels"] for x in row) for row in left_lags):
        raise ValueError("aligned preparation source banks required")
    from fractions import Fraction as Q
    from .h_wilson_occupations import sqrt_upper
    # Z_T = <F_Z,G_Z> > 0 for the actual finite positive polynomial weights.
    # It is bounded by sqrt(replica norm product), independent of selection.
    NL=_mat(left["observed_norm"]);NR=_mat(right["observed_norm"])
    iz=left["channels"].index("Z");jz=right["channels"].index("Z")
    Zupper=sqrt_upper(Q(str(s.re(NL[iz,iz]*NR[jz,jz]))))
    if Zupper<=0:raise ValueError("positive common partition required")
    delta=min(Q(1),Q(left["interior_tail"])+Q(right["interior_tail"])+Q(left["boundary_tail"]))
    r=[Q(right["source_bounds"][a]) for a in right_bank]
    def penalty(weights):
        v=[Q(0)]*len(r)
        for w,row in zip(weights,left_lags):
            l=[Q(left["source_bounds"][a]) for a in row]
            for i in range(len(r)):
                v[i]+=Zupper*delta*abs(Q(str(w)))*(sum(l)*l[i]+sum(r)*r[i])
        return _rows(s.diag(*[s.Rational(str(x)) for x in v]))
    q0=_c(q)
    p0=penalty([1,-1,0]);pq=penalty([q0,-(1+q0),1])
    out=adaptive(left["observed_gram"],left["observed_moments"],right["observed_moments"],
                 left["observed_norm"],right["observed_norm"],left["labels"],
                 left["channels"],right["channels"],left_lags,right_bank,q,cap,
                 initial,max_rank,balance_drop,balance_signed,p0,pq)
    out.update(total_cutoff_tail=str(delta),truncated_partition_upper=str(Zupper),
               reference_cutoff_penalty=p0,signed_cutoff_penalty=pq,
               scope="conditional on actual finite Wilson source blocks and positive common partition; "
                     "relative forms in common truncated-partition units cover full exponential law, "
                     "no physical pairWord mapping or continuum rate inferred")
    return out


def run(mode="adaptive",**kw):
    if mode=="adaptive":return adaptive(**kw)
    if mode=="relative-slack":return relative_slack(**kw)
    if mode=="adaptive-blocks":return adaptive_blocks(**kw)
    raise ValueError("unknown adaptive boundary mode")
