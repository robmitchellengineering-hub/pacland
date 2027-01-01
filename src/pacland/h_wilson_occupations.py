"""Weighted Wilson Taylor occupations, exact center pruning, and derivative tails.

The polynomial is the positive Taylor truncation of exp(beta*(1+t)), where
t is the normalized real defining SU(n) character. Its common exp(-2 beta)
factor cancels in normalized readings, but is included in marked raw jets.
Haar channel coefficients may be signed. Poisson tail bounds apply to the
positive TOTAL occupation law, not individual oriented tensor channels.
"""
from collections import defaultdict, Counter
from fractions import Fraction as Q
from itertools import product
from math import factorial, prod
from .h_spin_network import contract
from .h_normalized_jets import normalize, subsets
from .h_character_channels import moment

MAX_VISITS=250000
MAX_CHANNELS=20000


def _rat(x):
    if type(x) not in (int,str):
        raise ValueError("exact rational required")
    try:return Q(x)
    except (ValueError,ZeroDivisionError) as exc:raise ValueError("invalid rational") from exc


def _word(w):
    if not isinstance(w,dict) or set(w)!={"edges","closed"} or type(w["closed"])!=bool:
        raise ValueError("each source word needs edges and closed")
    a=w["edges"]
    if not isinstance(a,list) or not a or any(type(e)!=int or not e for e in a):
        raise ValueError("nonempty signed-edge list required")
    return dict(edges=list(a),closed=w["closed"])


def _options(n,b,k):
    # exp(beta(1+t)) cutoff K; r constant factors, p forward traces,
    # q conjugate traces. For SU2 the normalized trace is real and p,q merge.
    f=[b**m/factorial(m) for m in range(k+1)]
    options=[]
    for p in range(k+1):
        for q in ([0] if n==2 else range(k-p+1)):
            a=p+q
            pref=f[p] if n==2 else f[p]*f[q]/2**a
            w=pref*sum(f[:k-a+1])
            j=pref*sum((r+a)*f[r] for r in range(k-a+1))-2*b*w
            if w:
                options.append((p,q,(p-q)%n,w,j))
    return options


def poisson_tail(mean,cutoff):
    """Rational factorial-Markov bound P(Pois(mean)>cutoff)."""
    if mean<0 or type(cutoff)!=int or cutoff<0:
        raise ValueError("nonnegative mean and cutoff required")
    best=z=Q(1)
    for j in range(cutoff+1):
        z*=mean/(cutoff+1-j)
        best=min(best,z)
        if mean>=cutoff-j:break # all further ratios >= 1
    return best


def sqrt_upper(x):
    """Dyadic upper square-root bound, within factor two when x>0."""
    if x<0:raise ValueError("negative square root")
    if not x:return Q(0)
    e=(x.numerator.bit_length()-x.denominator.bit_length())//2
    y=Q(2)**e
    while y*y<x:y*=2
    while (y/2)**2>=x:y/=2
    return y


def _error_bounds(delta,mark_beta,values,bounds,C):
    # Centered marks Y_f=K_f-2 beta_f. On the full positive coupled law
    # E prod Y_f^2 <= prod(2 beta+4 beta²); optional actual action moment
    # certificate improves this to C^|S| prod(2 beta+16).
    N=1<<len(mark_beta)
    if delta>=1:
        return {k:[str(2*b)]+[None]*(N-1) for k,b in bounds.items()}
    M=[];mean=[];eps=[]
    for m in range(N):
        use=[b for j,b in enumerate(mark_beta) if m&(1<<j)]
        a=prod(2*b+4*b*b for b in use)
        if C is not None:
            a=min(a,C**len(use)*prod(2*b+16 for b in use))
        a=Q(a);M.append(a);mean.append(sqrt_upper(a))
        eps.append((sqrt_upper(a*delta)+delta*mean[-1])/(1-delta))
    eps[0]=Q(0) # normalized partition moment of empty set is exactly 1
    out={}
    for name,b in bounds.items():
        approx=list(map(Q,values[name]))
        e=[2*b*delta]+[Q(0)]*(N-1)
        for m in range(1,N):
            e[m]=b*eps[m]+sum(mean[t]*e[m^t]+eps[t]*abs(approx[m^t])
                              for t in subsets(m) if t)
        out[name]=list(map(str,e))
    return out


def occupation_tail(beta,cutoff,faces,action_moment_C=None):
    """Finite rational total-occupation cutoff and centered animal threshold.

    The animal threshold assumes beta>=4, n-face moment bound
    E exp(.5 sum X_f)<=C^n, X=beta(1-t), graph count <=2*882^n.
    """
    b=_rat(beta)
    if b<0 or type(cutoff)!=int or cutoff<0 or type(faces)!=int or faces<1:
        raise ValueError("invalid occupation tail inputs")
    a=poisson_tail(2*b,cutoff)
    out=dict(single_tail=str(a),union_tail=str(min(Q(1),faces*a)))
    if action_moment_C is not None:
        from math import isqrt
        C=_rat(action_moment_C)
        if C<1 or b<4:raise ValueError("animal bound needs beta>=4 and C>=1")
        # ceil sqrt(beta) by integer arithmetic
        B=isqrt(b.numerator//b.denominator)
        if B*B<b:B+=1
        threshold=0
        while 2**threshold<1764*(8+3*C):threshold+=1
        out.update(center=str(2*b),scale=B,threshold=threshold,
                   animal_bad_bound="2*2^(-size) per root; sum >=h: 4*2^(-h) per root",
                   scope="conditional on uniform actual Wilson action moment C and the rooted animal count")
    return out


class _Evaluator:
    def __init__(self,n,faces,marks):
        self.n=n
        self.faces=faces
        self.marks=marks
        self.cache={}
        self.visits=0
        self.channels=0
        self.components=0

    def _network(self,words,boundary):
        if not words:return Q(1)
        # Disjoint link sets factor EXACTLY. Never split on plaquettes
        # sharing a link. Remap source corner labels with their word.
        parent=list(range(len(words)))
        owner={}
        def find(i):
            while parent[i]!=i:
                parent[i]=parent[parent[i]];i=parent[i]
            return i
        for i,w in enumerate(words):
            for edge in map(abs,w["edges"]):
                if edge in owner:parent[find(i)]=find(owner[edge])
                else:owner[edge]=i
        blocks=defaultdict(list)
        for i in range(len(words)):blocks[find(i)].append(i)
        self.components+=len(blocks)
        value=Q(1)
        for ids in blocks.values():
            ix={j:i for i,j in enumerate(ids)}
            block=[words[j] for j in ids]
            bd=[dict(word=ix[b["word"]],corner=b["corner"],value=b["value"]) for b in boundary if b["word"] in ix]
            key=(tuple((tuple(w["edges"]),w["closed"]) for w in block),
                 tuple((b["word"],b["corner"],b["value"]) for b in bd))
            if key not in self.cache:
                # If only one holonomy occurs and at least one of its edge
                # variables occurs once in the base word, that holonomy is
                # Haar. Resum arbitrarily repeated character factors using
                # the exact determinant-shift Young diagram algorithm.
                first=block[0]["edges"];back=[-e for e in reversed(first)]
                if not bd and all(w["closed"] and w["edges"] in (first,back) for w in block) and any(k==1 for k in Counter(map(abs,first)).values()):
                    p=sum(w["edges"]==first for w in block)
                    self.cache[key]=Q(moment(self.n,p,len(block)-p)["normalized_moment"])
                else:
                    self.cache[key]=Q(contract(self.n,block,bd)["value"])
            value*=self.cache[key]
            if not value:break
        return value

    def term(self,words,boundary,coefficient):
        n=self.n;faces=self.faces
        edges=sorted(set(abs(e) for f in faces for e in f["edges"])|
                     set(abs(e) for w in words for e in w["edges"]))
        E=len(edges);ix={e:i for i,e in enumerate(edges)}
        def charge(ws):
            a=[0]*E
            for e in ws:a[ix[abs(e)]]+=(1 if e>0 else -1)
            return tuple(x%n for x in a)
        incidence=[charge(f["edges"]) for f in faces]
        source=charge(e for w in words for e in w["edges"])
        groups=[]
        for f in faces:
            g=defaultdict(list)
            for opt in f["options"]:g[opt[2]].append(opt)
            groups.append(g)
        # Per-edge attainable suffix residue sets are exact projections of
        # the remaining finite charge choices, valid also for composite n.
        suffix=[[{0} for _ in edges] for _ in range(len(faces)+1)]
        for i in range(len(faces)-1,-1,-1):
            for e in range(E):
                suffix[i][e]={(x+incidence[i][e]*q)%n for x in suffix[i+1][e] for q in groups[i]}
        raw=[Q(0)]*(1<<len(self.marks));accepted=0;nonzero=0;sectors=0
        theoretical=prod(len(f["options"]) for f in faces)
        mark_i=[next(i for i,f in enumerate(faces) if f["id"]==m) for m in self.marks]
        def sectors_walk(i,residue,choices):
            nonlocal accepted,nonzero,sectors
            self.visits+=1
            if self.visits>MAX_VISITS:raise ValueError("center-sector search work limit")
            if any((-x)%n not in suffix[i][e] for e,x in enumerate(residue)):return
            if i==len(faces):
                sectors+=1
                for occupation in product(*(groups[j][q] for j,q in enumerate(choices))):
                    self.channels+=1;accepted+=1
                    if self.channels>MAX_CHANNELS:raise ValueError("occupation channel work limit")
                    ws=list(words)
                    for f,(p,q,_,w,j) in zip(faces,occupation):
                        ws.extend([dict(edges=f["edges"],closed=True)]*p)
                        ws.extend([dict(edges=[-e for e in reversed(f["edges"])],closed=True)]*q)
                    value=self._network(ws,boundary)
                    if not value:continue
                    nonzero+=1
                    weight=coefficient*value*prod(o[3] for o in occupation)
                    ratios=[occupation[j][4]/occupation[j][3] for j in mark_i]
                    for mask in range(len(raw)):
                        raw[mask]+=weight*prod(r for j,r in enumerate(ratios) if mask&(1<<j))
                return
            for q in groups[i]:
                nxt=tuple((x+q*a)%n for x,a in zip(residue,incidence[i]))
                sectors_walk(i+1,nxt,choices+[q])
        sectors_walk(0,source,[])
        return raw,dict(theoretical=theoretical,center_survivors=accepted,nonzero=nonzero,sectors=sectors)


def compile(n,faces,observables,marks=None,q=None,returns=None,action_moment_C=None):
    """Finite Taylor polynomial of the coupled defining SU(n) Wilson law.

    Observables are named linear combinations of labelled word-network
    terms. Each term has coefficient, words and optional boundary assignments.
    Marks are distinct face IDs, differentiating beta∂beta once per mark,
    with sources fixed at the base point. Full-law errors are finite-cutoff
    upper bounds, not a continuum extrapolation.
    """
    if type(n)!=int or not 2<=n<=12 or not isinstance(faces,list) or not faces or len(faces)>40:
        raise ValueError("bounded face bank and defining SU(n) required")
    ff=[];ids=set()
    for f in faces:
        if not isinstance(f,dict) or set(f)!={"id","edges","beta","cutoff"}:
            raise ValueError("face requires id, edges, beta and cutoff")
        if type(f["id"])!=str or not f["id"] or f["id"] in ids:
            raise ValueError("unique nonempty face label required")
        ids.add(f["id"]);b=_rat(f["beta"]);k=f["cutoff"]
        if b<0 or type(k)!=int or not 0<=k<=100:
            raise ValueError("nonnegative beta and bounded cutoff required")
        es=_word(dict(edges=f["edges"],closed=True))["edges"]
        ff.append(dict(id=f["id"],edges=es,beta=b,cutoff=k,options=_options(n,b,k)))
    marks=[] if marks is None else marks
    if not isinstance(marks,list) or len(marks)>8 or any(m not in ids for m in marks) or len(set(marks))!=len(marks):
        raise ValueError("at most eight unique marked face IDs")
    if not isinstance(observables,dict) or not observables or len(observables)>64:
        raise ValueError("named observable terms required")
    C=None if action_moment_C is None else _rat(action_moment_C)
    if C is not None and C<1:raise ValueError("action moment constant must be at least one")
    eval=_Evaluator(n,ff,marks)
    Z,zstats=eval.term([],[],Q(1))
    if Z[0]<=0:raise ArithmeticError("nonpositive partition for positive polynomial")
    ns={};stats={};bounds={}
    for name,terms in observables.items():
        if type(name)!=str or not name or not isinstance(terms,list) or not terms or len(terms)>64:
            raise ValueError("nonempty labelled observable combination required")
        tot=[Q(0)]*len(Z);checks=[];B=Q(0)
        for t in terms:
            if not isinstance(t,dict) or set(t)-{"coefficient","words","boundary"} or not {"coefficient","words"}<=set(t):
                raise ValueError("term requires coefficient and words, optional boundary")
            coef=_rat(t["coefficient"])
            if not isinstance(t["words"],list):raise ValueError("word list required")
            ws=[_word(w) for w in t["words"]]
            bd=t.get("boundary",[])
            if not isinstance(bd,list):raise ValueError("boundary list required")
            for x in bd:
                if not isinstance(x,dict) or set(x)!={"word","corner","value"} or any(type(x[k])!=int for k in x):
                    raise ValueError("invalid boundary assignment")
                i=x["word"];j=x["corner"];v=x["value"]
                if not 0<=i<len(ws) or not 0<=j<len(ws[i]["edges"])+(not ws[i]["closed"]) or not 0<=v<n:
                    raise ValueError("boundary label out of range")
            # Open words with unfixed indices represent additional finite
            # sums, as in spin-network; bound each unconstrained corner by n.
            unique={(x["word"],x["corner"]) for x in bd}
            open_free=sum(len(w["edges"])+1 for w in ws if not w["closed"])-sum(not ws[i]["closed"] for i,j in unique)
            # Internal open-word corners are contracted matrix multiplication
            # indices, so the above is conservative; closed traces <=1.
            B+=abs(coef)*n**open_free
            a,st=eval.term(ws,bd,coef)
            tot=[x+y for x,y in zip(tot,a)];checks.append(st)
        ns[name]=tot;stats[name]=checks;bounds[name]=B
    raw_Z=list(map(str,Z));raw_N={k:list(map(str,v)) for k,v in ns.items()}
    out=normalize(marks,raw_Z,raw_N,q,returns)
    delta=min(Q(1),sum(poisson_tail(2*f["beta"],f["cutoff"]) for f in ff))
    beta=[next(f["beta"] for f in ff if f["id"]==m) for m in marks]
    errors=_error_bounds(delta,beta,out["normalized"],bounds,C)
    out.update(raw_denominator=raw_Z,raw_numerators=raw_N,partition_stats=zstats,
               numerator_stats=stats,cache_entries=len(eval.cache),factorized_components=eval.components,
               total_center_visits=eval.visits,total_channels=eval.channels,
               total_occupation_tail=str(delta),full_law_derivative_errors=errors,
               error_scope="finite exponential Wilson law on these same faces; sources fixed at base point. "
                           "Optional C is a supplied action moment certificate, not inferred. "
                           "No bound on absolute signed orientation-channel sum or continuum gap.")
    if q is not None:
        qq=_rat(q)
        es=[errors[k] for k in returns]
        out["signed_defect_errors"]=[None if any(row[m] is None for row in es) else str(qq*Q(es[0][m])+(1+qq)*Q(es[1][m])+Q(es[2][m])) for m in range(len(Z))]
    return out


class FinitePairOracle:
    """Callback for the Mac YM bridge, on explicit finite labelled source terms.

    Keys are opaque JSON-compatible word identifiers and integer lag. No
    meaning of pairWord or continuum source calibration is inferred here.
    """
    def __init__(self,n,faces,pairs,marks=None,action_moment_C=None):
        import json
        self.key=lambda a,b,k:json.dumps([a,b,k],sort_keys=True,separators=(",",":"),allow_nan=False)
        if not isinstance(pairs,list) or not pairs or len(pairs)>64:
            raise ValueError("provide 1..64 explicit paired source term lists")
        self.labels={};obs={}
        for p in pairs:
            if not isinstance(p,dict) or set(p)!={"left","right","lag","terms"} or type(p["lag"])!=int or p["lag"]<0:
                raise ValueError("pair requires opaque left/right, nonnegative lag and terms")
            k=self.key(p["left"],p["right"],p["lag"])
            if k in self.labels:raise ValueError("duplicate pair source")
            name="pair"+str(len(obs));self.labels[k]=name;obs[name]=p["terms"]
        self.result=compile(n,faces,obs,marks=marks,action_moment_C=action_moment_C)

    def __call__(self,a,b,lag):
        """Exact *truncated* Wilson pair reading; compatible with rational callback."""
        name=self.labels[self.key(a,b,lag)]
        return Q(self.result["normalized"][name][0])

    def pair_error(self,a,b,lag):
        name=self.labels[self.key(a,b,lag)]
        return Q(self.result["full_law_derivative_errors"][name][0])

    def bank_errors(self,preparations,num_lags):
        """Conservative lagwise entry error for the Mac's REAL coefficient bank.
        Each preparation is ([opaque words],[exact rational coefficients]).
        """
        if type(num_lags)!=int or num_lags<1 or not preparations:
            raise ValueError("nonempty preparation bank and positive lags required")
        for words,c in preparations:
            if not words or len(words)!=len(c):
                raise ValueError("preparation words and coefficients must align")
        out=[]
        for k in range(num_lags):
            e=max(sum(abs(Q(c))*abs(Q(d))*self.pair_error(x,y,k)
                      for x,c in zip(xs,cs) for y,d in zip(ys,ds))
                  for xs,cs in preparations for ys,ds in preparations)
            out.append(str(e))
        return out
