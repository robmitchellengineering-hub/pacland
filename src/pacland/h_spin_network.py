"""Exact bounded SU(n) defining-channel Wilson word network contraction.

Differentiated invariant projectors from h_intertwiners close higher-valence
edges. Opposite double edges are eliminated through Schur index gluing first.
No finite subgroup approximation, product-plaquette assumption or area-law
inference is made.
"""
from collections import defaultdict
from fractions import Fraction as Q
from math import prod
from .h_intertwiners import su

MAX_FACTOR_ASSIGNMENTS=250000
MAX_ELIM_ASSIGNMENTS=2000000


def contract(n,words,boundary=None):
    """Each word is {edges:[signed IDs], closed:bool}.
    Closed words contribute normalized traces; open words contribute matrix
    entries if their endpoints are fixed. boundary entries are
    {word: index, corner: index, value: 0..n-1}. Unfixed indices are summed.
    Repeated edges and repeated face factors are supported.
    """
    if type(n)!=int or not 2<=n<=12 or not isinstance(words,list) or not words or len(words)>100:
        raise ValueError("bounded nonempty defining SU(n) word network required")
    if boundary is None:boundary=[]
    if not isinstance(boundary,list):
        raise ValueError("boundary must be a list of corner assignments")
    parent={}
    occ=defaultdict(list)
    closed=0
    for i,w in enumerate(words):
        if not isinstance(w,dict) or set(w)!={"edges","closed"} or type(w["closed"])!=bool:
            raise ValueError("each word requires signed edges and closed boolean")
        es=w["edges"]
        if not isinstance(es,list) or not es or len(es)>200 or any(type(e)!=int or not e for e in es):
            raise ValueError("nonempty bounded signed-edge word required")
        m=len(es)+(not w["closed"])
        for j in range(m):parent[i,j]=(i,j)
        if w["closed"]:closed+=1
        for j,e in enumerate(es):
            occ[abs(e)].append((1 if e>0 else -1,(i,j),(i,(j+1)%m)))
    def find(x):
        while parent[x]!=x:
            parent[x]=parent[parent[x]]
            x=parent[x]
        return x
    def join(a,b):
        parent[find(a)]=find(b)
    for b in boundary:
        if not isinstance(b,dict) or set(b)!={"word","corner","value"} or any(type(b[k])!=int for k in b):
            raise ValueError("invalid boundary assignment")
        if (b["word"],b["corner"]) not in parent or not 0<=b["value"]<n:
            raise ValueError("boundary index out of range")
    if any(len(v)==1 for v in occ.values()):
        return dict(value="0",reason="unpaired defining edge",higher_valence_edges=0)
    glued=0
    core=[]
    for edge,items in occ.items():
        if len(items)==2 and items[0][0]==-items[1][0]:
            (_,a,b),(_,c,d)=items
            join(a,d);join(b,c);glued+=1
        else:core.append((edge,items))
    fixed={}
    for b in boundary:
        if not isinstance(b,dict) or set(b)!={"word","corner","value"} or any(type(b[k])!=int for k in b):
            raise ValueError("invalid boundary assignment")
        x=(b["word"],b["corner"]);v=b["value"]
        if x not in parent or not 0<=v<n:
            raise ValueError("boundary index out of range")
        root=find(x)
        if root in fixed and fixed[root]!=v:
            return dict(value="0",reason="inconsistent Schur-glued boundary",higher_valence_edges=len(core))
        fixed[root]=v
    cached={}
    factors=[]
    corevars=set()
    rank_records=[]
    assignments=0
    def edge_projector(ori):
        if ori not in cached:
            result=su(n,list(ori),certificate=True)
            # B maps invariant coordinates into the Cartan-filtered states.
            B={tuple(a):[Q(x) for x in row] for a,row in zip(result["active_states"],result["basis"])}
            G=[[Q(x) for x in row] for row in result["gram_inverse"]]
            # Precompute B G^-1; query independently of the ambient dimension.
            C={a:[sum(row[k]*G[k][j] for k in range(len(G))) for j in range(len(G))]
               for a,row in B.items()}
            cached[ori]=(result["invariant_dimension"],B,C)
        return cached[ori]
    for edge,items in core:
        ori=tuple(q for q,_,_ in items)
        rank,B,C=edge_projector(ori)
        rank_records.append(dict(edge=edge,valence=len(ori),invariant_dimension=rank))
        if not rank:
            return dict(value="0",reason="no invariant at a higher-valence edge",higher_valence_edges=len(core),edge_ranks=rank_records)
        ends=[(q,find(a),find(b)) for q,a,b in items]
        scope=tuple(sorted(set(v for _,a,b in ends for v in (a,b))-fixed.keys()))
        corevars.update(scope)
        # Enumerate only Cartan-compatible states, then join equal boundary
        # labels. This avoids d^(2 valence) dense edge tables.
        leftvars=tuple(a if q==1 else b for q,a,b in ends)
        rightvars=tuple(b if q==1 else a for q,a,b in ends)
        def bind(states,vs):
            out=[]
            for st in states:
                at={}
                for v,x in zip(vs,st):
                    if (v in at and at[v]!=x) or (v in fixed and fixed[v]!=x):
                        break
                    at[v]=x
                else:out.append((st,at))
            return out
        common=tuple(sorted(set(leftvars)&set(rightvars)))
        rr=defaultdict(list)
        for st,at in bind(B,rightvars):
            rr[tuple(at[v] for v in common)].append((st,at))
        values={}
        for l,at in bind(C,leftvars):
            for r,bt in rr[tuple(at[v] for v in common)]:
                assignments+=1
                if assignments>MAX_ELIM_ASSIGNMENTS:
                    raise ValueError("higher-valence edge sparse join exceeds exact-work bound")
                z=sum(a*b for a,b in zip(C[l],B[r]))
                if z:
                    merged=at|bt
                    values[tuple(merged[v] for v in scope)]=z
                    if len(values)>MAX_FACTOR_ASSIGNMENTS:
                        raise ValueError("higher-valence edge factor exceeds exact-work bound")
        if not values:return dict(value="0",reason="zero edge factor after boundary gluing",edge_ranks=rank_records,higher_valence_edges=len(core))
        factors.append((scope,values))
    # Every corner index not present in a surviving core, after fixed
    # assignments, is a free Schur loop.
    free=set(find(x) for x in parent)-fixed.keys()-corevars
    prefactor=Q(n)**(len(free)-closed-glued)
    peak=0
    # Sparse variable elimination, preserving the zero-weight and repeated
    # boundary-label constraints through every join before summing.
    remaining=set(corevars)
    def join_factors(f,g,eliminate=None):
        nonlocal assignments,peak
        a,A=f;b,B=g
        both=tuple(sorted(set(a)&set(b)))
        ac=tuple(a.index(v) for v in both);bc=tuple(b.index(v) for v in both)
        full=set(a)|set(b)
        peak=max(peak,len(full))
        union=tuple(sorted(full-({eliminate} if eliminate is not None else set())))
        # Join by the common labels; no dense cartesian array allocation.
        by=defaultdict(list)
        for x,z in B.items():
            by[tuple(x[i] for i in bc)].append((x,z))
        out=defaultdict(Q)
        src=[(0,a.index(v)) if v in a else (1,b.index(v)) for v in union]
        for x,u in A.items():
            for y,v in by[tuple(x[i] for i in ac)]:
                assignments+=1
                if assignments>MAX_ELIM_ASSIGNMENTS:
                    raise ValueError("core sparse contraction exceeds exact-work bound")
                pair=x,y
                out[tuple(pair[i][j] for i,j in src)]+=u*v
                if len(out)>MAX_FACTOR_ASSIGNMENTS:
                    raise ValueError("core sparse factor exceeds exact-work bound")
        return union,{x:z for x,z in out.items() if z}
    while remaining:
        def neighbors(v):
            relevant=[(a,b) for a,b in factors if v in a]
            return set().union(*(set(a) for a,_ in relevant)),relevant
        v=min(remaining,key=lambda t:(len(neighbors(t)[0]),prod(len(b) for _,b in neighbors(t)[1]),t))
        _,touch=neighbors(v)
        factors=[(a,b) for a,b in factors if v not in a]
        touch.sort(key=lambda x:len(x[1]))
        f=touch.pop(0)
        if touch:
            while touch:
                # Prefer the most shared labels, then the smallest table.
                k=min(range(len(touch)),key=lambda i:(-len(set(f[0])&set(touch[i][0])),len(touch[i][1])))
                other=touch.pop(k)
                # Fuse the final join and summation; no dense intermediate.
                f=join_factors(f,other,eliminate=v if not touch else None)
            outside,values=f
        else:
            a,table=f
            j=a.index(v)
            outside=a[:j]+a[j+1:]
            values=defaultdict(Q)
            for x,z in table.items():
                values[x[:j]+x[j+1:]]+=z
            values={x:z for x,z in values.items() if z}
        if not values:return dict(value="0",reason="core signed cancellation",higher_valence_edges=len(core),edge_ranks=rank_records)
        factors.append((outside,values));remaining.remove(v)
    value=prefactor*prod(x.get((),Q(0)) for a,x in factors)
    return dict(value=str(value),closed_words=closed,schur_glued_edges=glued,
                free_schur_loops=len(free),higher_valence_edges=len(core),edge_ranks=rank_records,
                peak_elimination_variables=peak,assignment_work=assignments,
                scope="Haar contraction of the supplied defining SU(n) word factors; "
                      "fixed corner labels are boundary/source indices; real trace mixtures "
                      "and Wilson coefficients must be assembled with the same weights")
