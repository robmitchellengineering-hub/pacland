"""Reflection-cut signed score and physical polynomial-band residual bounds.

The block Gram is the unnormalized reflected boundary Gram with a common
partition channel Z. All supplied source/translation identities remain
external assumptions. The physical_band bound holds for compact matrix
groups via the positive Wilson Taylor truncation and conditional Cauchy–
Schwarz, not a finite rank or a gap assumption.
"""
from fractions import Fraction as Q
import sympy as s
from .h_boundary_blocks import _mat,_rows,_enc,_c,_positive,compress
from .h_adaptive_boundary import _negative,_pencil,_vec


def physical_band(beta,D,period,source_degree,source_power,accuracy_power=2,constant=1):
    """Explicit per-link degree and absolute squared reflection-residual bound.
    beta rational, D integer mesh denominator, period integer physical side,
    source bound C D^a (a=source_power), source degree per link.
    Cutoff chosen using e<3 and a dyadic Chernoff bound.
    """
    beta=Q(beta);C=Q(constant)
    if beta<0 or C<0 or type(D)!=int or D<2 or type(period)!=int or period<1 or any(type(v)!=int or v<0 for v in (source_degree,source_power,accuracy_power)):
        raise ValueError("nonnegative coupling/source data and positive integer mesh/period required")
    b=(D-1).bit_length()
    s0=(source_power+accuracy_power+5)*b
    cut=(4*beta).__ceil__()+s0
    faces=6*(period*D)**4
    # Poisson(2 beta) tail P(K>cut)<=exp(2 beta(e-1)-cut)<=2^-s0.
    delta=min(Q(1),Q(faces,2**s0))
    bound=delta**2*(4*C*D**source_power)**2
    return dict(cutoff=cut,per_boundary_link_degree=6*cut+source_degree,
                face_count_upper=faces,half_weight_relative_error=str(delta),
                normalized_signed_residual_squared=str(bound),
                scope="fixed source with supnorm <= C D^a, same Wilson reflection cut; "
                      "complete polynomial band, no uniform finite-rank or adaptive sparsity assertion")


def rooted_derivative_band(beta,D,period,source_degree,source_power,action_moment_C,
                           accuracy_power=2,constant=1,minimum_size=1):
    """Conditional rooted sum of normalized *raw half-source* projection
    residual norms at one base coupling. Marks are distinct face coordinates,
    scaled by epsilon/ceil(sqrt(beta)). Actual joint action moment C required.
    Does not assert connected normalized cumulant smallness or B.
    """
    from math import isqrt
    from .h_wilson_occupations import sqrt_upper
    beta=Q(beta);C=Q(action_moment_C);B=Q(constant)
    if beta<4 or C<1 or B<0 or type(D)!=int or D<2 or type(period)!=int or period<1 or any(type(v)!=int or v<0 for v in (source_degree,source_power,accuracy_power)) or type(minimum_size)!=int or minimum_size<1:
        raise ValueError("beta>=4, C>=1 and bounded integer mesh/source data required")
    b=isqrt(beta.numerator//beta.denominator)
    if b*b<beta:b+=1
    # Allowed half-tail error small enough even after summing ALL face roots.
    ell=(D-1).bit_length()
    s0=2*(source_power+accuracy_power+7)*ell
    cutoff=(4*beta).__ceil__()+s0
    roots=6*(period*D)**4
    delta=min(Q(1),Q(roots,2**s0))
    eps=Q(1)/(1764*sqrt_upper(6*C))
    rho=Q(882)*eps*sqrt_upper(6*C) # <= 1/2, dyadic bound chosen consistently
    # Each animal has residual norm <= B D^a sqrt(delta)*(eps sqrt(6C))^n.
    # Count <=2*882^n; entire rooted tail >=h is <=4*2^-h times prefactor.
    bound=4*roots*B*D**source_power*sqrt_upper(delta)*Q(1,2)**minimum_size
    return dict(cutoff=cutoff,degree_per_boundary_link=6*cutoff+source_degree,
                half_weight_tail=str(delta),scaled_mark=str(eps/b),
                animal_ratio_upper=str(rho),all_root_tail_norm_bound=str(bound),
                minimum_animal_size=minimum_size,
                scope="actual Wilson joint action moment E exp(.5 sum X)<=C^|S| and rooted count required; "
                      "raw signed half-source projection derivatives at fixed base point, not normalized cumulant or gap bound")


def score(data,unshifted,shifted,q,selected=None,slack_cap=None,max_rank=None):
    """Use an actual reflection Gram to select the single signed target
    Y-(1+q)X/2 in the boundary metric. Inputs match boundary-block project
    observed data. X,Y have the same vacuum mean by finite translation.
    The normalized reflected norm divides by the exact Z-channel squared norm.
    """
    channels=data["channels"];labels=data["labels"]
    G,Y,N=map(_mat,(data["observed_gram"],data["observed_moments"],data["observed_norm"]))
    compress(data["observed_gram"],data["observed_moments"],data["observed_norm"],labels,channels)
    if "Z" not in channels or not isinstance(unshifted,list) or not unshifted or not isinstance(shifted,list) or len(unshifted)!=len(shifted) or any(x not in channels for x in unshifted+shifted):
        raise ValueError("aligned reflected source channels and Z required")
    q=_c(q)
    if not q.is_real or not 0<q<1:raise ValueError("q in (0,1)")
    cap=s.S.Zero if slack_cap is None else _c(slack_cap)
    if not cap.is_real or not 0<=cap<1-q:raise ValueError("invalid relative slack cap")
    z=channels.index("Z");Z=N[z,z]
    if Z<=0:raise ValueError("positive reflection partition required")
    m=len(unshifted);d=len(channels)
    X=s.zeros(d,m);U=s.zeros(d,m)
    for j,(a,b) in enumerate(zip(unshifted,shifted)):
        i,k=channels.index(a),channels.index(b)
        if s.simplify(N[z,i]-N[z,k])!=0:
            raise ValueError("reflected shifts do not have equal means")
        mean=s.simplify(N[z,i]/Z)
        X[i,j]+=1;X[z,j]-=mean
        U[k,j]+=1;U[z,j]-=mean
    # Common vacuum is removed exactly, before projected scores. Does not
    # change the physical first and second drops.
    R0=s.simplify(X.H*N*X/Z)
    R1=s.simplify((X.H*N*U+U.H*N*X)/(2*Z))
    R2=s.simplify(U.H*N*U/Z)
    D0=s.simplify(R0-R1);D1=s.simplify(R1-R2)
    a=(1+q)/2;b=(1-q)/2
    B=U-a*X
    NB=s.simplify(B.H*N*B/Z)
    full=s.simplify(q*D0-D1)
    if s.simplify(full-(NB-b*b*R0))!=s.zeros(m):
        raise ArithmeticError("reflection square identity failed")
    if not _positive(s.simplify(D0-D1)):
        raise ArithmeticError("cut difference norm failed")
    selected=[] if selected is None else selected
    if not isinstance(selected,list) or any(x not in labels for x in selected) or len(set(selected))!=len(selected):
        raise ValueError("selected feature list invalid")
    S=[labels.index(x) for x in selected]
    if S and G.extract(S,S).det()==0:raise ValueError("dependent selected basis")
    max_rank=len(S) if max_rank is None else max_rank
    if type(max_rank)!=int or not len(S)<=max_rank<=len(labels):raise ValueError("invalid rank budget")
    history=[]
    def state(S):
        K=G.extract(S,S);Ki=K.inv() if S else s.zeros(0,0)
        V=Y.extract(S,list(range(Y.cols)))
        proj=s.simplify(B.H*V.H*Ki*V*B/Z)
        error=s.simplify(NB-proj)
        if not _positive(error):raise ArithmeticError("negative reflected residual")
        lo=s.simplify(proj-b*b*R0)
        if s.simplify(full-lo-error)!=s.zeros(m):raise ArithmeticError("signed residual identity")
        return lo,error,Ki,V
    status="rank_budget";cert=None;w=None
    while True:
        lo,error,Ki,V=state(S)
        if _positive(lo):
            cert=dict(status="certified",slack_bracket=["0","0"]);status="certified";break
        if cap>0 and _positive(D0) and _positive(lo+cap*D0):
            cert=_pencil(D0,lo,cap,24);status="certified";break
        target=lo+cap*D0 if cap and _positive(D0) else lo
        w=_negative(target)
        if len(S)>=max_rank:break
        gains=[]
        for j in range(len(labels)):
            if j in S:continue
            row=G.extract([j],S)
            d=s.simplify(G[j,j]-(row*Ki*row.H)[0])
            if not d:continue
            if d<0:raise ArithmeticError("negative residual feature norm")
            obs=s.simplify((Y[j,:]-row*Ki*V)*B)
            gain=s.simplify(obs.H*obs/(Z*d))
            val=s.re((w.H*gain*w)[0])
            gains.append((val,-j,j,gain))
        if not gains or max(x[0] for x in gains)==0:
            status="candidate_span_cannot_improve_direction"
            break
        val,_,j,gain=max(gains,key=lambda x:(x[0],x[1]))
        lo1,_,*_=state(S+[j])
        if s.simplify(lo1-lo-gain)!=s.zeros(m) or not _positive(gain):
            raise ArithmeticError("reflection score update failed")
        history.append(dict(selected=labels[j],gain=_enc(val),witness=_vec(w)))
        S.append(j)
    out=dict(status=status,selected=[labels[i] for i in S],history=history,
             centered_R0=_rows(R0),centered_R1=_rows(R1),centered_R2=_rows(R2),
             drop0=_rows(D0),drop1=_rows(D1),exact_signed_form=_rows(full),
             projected_lower_form=_rows(lo),one_sided_residual=_rows(error),
             vacuum_means=[_enc(N[z,channels.index(u)]/Z) for u in unshifted],
             scope="actual common-reflection source identity required; finite Gram certificate only; "
                   "centering preserves drops and projection cannot overstate signed lower form")
    if cert is not None:
        out["relative"]=cert;out["certified_q"]=str(q+_c(cert["slack_bracket"][1]))
    elif w is not None:out["failed_direction"]=_vec(w)
    return out


def run(mode="band",**kw):
    if mode=="band":return physical_band(**kw)
    if mode=="score":return score(**kw)
    if mode=="rooted-derivative-band":return rooted_derivative_band(**kw)
    raise ValueError("unknown reflection-band mode")
