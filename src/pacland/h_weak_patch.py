"""Exact gauge-fixed spatial patch Hessian / transfer oscillator geometry.

For the fixed-patch limit of the ACTUAL exponential Wilson transfer see
H-WEAK-PATCH-JAN01.md. No assertion of convergence uniform in growing
spatial volume. Face relator peeling gives a sufficient flat-uniqueness
certificate, not a general noncommutative word solver.
"""
from collections import deque
from fractions import Fraction as Q
import sympy as s
from .h_heat_moments import _psd


def _int(x):
    if type(x)!=int:raise ValueError("integer edge/vertex label required")
    return x


def patch(vertices,edges,faces,steps=24,matrices=False):
    """Vertices labelled integer; oriented positive edge e at list index e-1.
    Face words are signed 1-based edge IDs, walked in their listed order.
    """
    if not isinstance(vertices,list) or len(vertices)<2 or len(set(vertices))!=len(vertices) or any(type(x)!=int for x in vertices):
        raise ValueError("distinct integral vertices required")
    if not isinstance(edges,list) or not edges or any(not isinstance(x,list) or len(x)!=2 or x[0] not in vertices or x[1] not in vertices or x[0]==x[1] for x in edges):
        raise ValueError("oriented edge endpoint pairs required")
    if not isinstance(faces,list) or not faces or type(steps)!=int or not 0<=steps<=48:
        raise ValueError("nonempty face bank and bounded steps required")
    E=len(edges)
    if E>512 or len(faces)>512:raise ValueError("patch exceeds exact-work bound")
    index={v:i for i,v in enumerate(vertices)}
    adj={v:[] for v in vertices}
    for i,(u,v) in enumerate(edges):
        adj[u].append((v,i,1));adj[v].append((u,i,-1))
    root=vertices[0];paths={root:s.zeros(1,E)};tree=set();queue=deque([root])
    while queue:
        u=queue.popleft()
        for v,i,sign in adj[u]:
            if v not in paths:
                row=paths[u].copy();row[0,i]+=sign
                paths[v]=row;tree.add(i);queue.append(v)
    if len(paths)!=len(vertices):raise ValueError("spatial graph disconnected")
    chords=[i for i in range(E) if i not in tree]
    b=len(chords)
    if not b or b>120:raise ValueError("cycle dimension outside exact-work bound")
    rows=[]
    for i in chords:
        u,v=edges[i];row=paths[u]-paths[v];row[0,i]+=1;rows.append(row)
    Qm=s.Matrix.vstack(*rows)
    D=s.zeros(len(faces),E);relators=[]
    chordset=set(chords)
    for j,word in enumerate(faces):
        if not isinstance(word,list) or not word or any(type(x)!=int or not 1<=abs(x)<=E for x in word):
            raise ValueError("invalid signed face word")
        trail=[edges[abs(e)-1] if e>0 else edges[abs(e)-1][::-1] for e in word]
        if any(trail[k][1]!=trail[(k+1)%len(trail)][0] for k in range(len(trail))):
            raise ValueError("face must walk a closed oriented boundary")
        for e in word:D[j,abs(e)-1]+=s.sign(e)
        relators.append([e for e in word if abs(e)-1 in chordset])
    C=D[:,chords]
    if D!=C*Qm:raise ArithmeticError("face-cycle incidence replay failed")
    # Exact sufficient flat-uniqueness certificate: after tree fixing,
    # peel each relator with a sole unresolved chord occurrence.
    solved=set();peel=[]
    def reduced(word):
        a=[]
        for e in word:
            if abs(e) in solved:continue
            if a and a[-1]==-e:a.pop()
            else:a.append(e)
        return a
    while True:
        new=False
        for j,w in enumerate(relators):
            a=reduced(w)
            if len(a)==1:
                solved.add(abs(a[0]));peel.append(dict(face=j,edge=abs(a[0])))
                new=True
        if not new:break
    flat_unique=len(solved)==b
    Sigma=Qm*Qm.T;H=C.T*C
    r=C.rank()
    out=dict(vertices=len(vertices),edges=E,faces=len(faces),cycle_dimension=b,
             hessian_rank=r,flat_unique_by_peeling=flat_unique,relator_peeling=peel,
             scope="fixed graph, compact faithful matrix group; Gaussian limit requires unique flat holonomy "
                   "and positive Hessian, not uniform growing-volume convergence")
    if r<b:
        out.update(status="quadratic_zero_modes",zero_modes=b-r)
    else:
        B=Sigma.inv()
        hi=min(H[i,i]/B[i,i] for i in range(b));lo=s.S.Zero
        if _psd(H-hi*B)[1] is None:
            lo=hi
        else:
            for _ in range(steps):
                mid=(lo+hi)/2
                if _psd(H-mid*B)[1] is None:lo=mid
                else:hi=mid
        out.update(status="fixed_patch_hessian" if flat_unique else "flat_uniqueness_unresolved",
                   stiffness_lower=str(lo),stiffness_upper=str(hi))
        if lo>0 and flat_unique:
            # r(h)^2 <= (1+h/2)^(-2). Strict larger q gives eventual
            # finite-beta one-step ratio by fixed-graph HS convergence.
            limit_upper=(1+lo/2)**-2
            out.update(singlet_limit_ratio_upper=str(limit_upper),eventual_one_step_q=str((1+limit_upper)/2))
    if matrices:
        def enc(M):return [[str(w) for w in row] for row in M.tolist()]
        out.update(cycle_map=enc(Qm),face_map=enc(C),curl=enc(D),
                   covariance=enc(Sigma),stiffness=enc(H))
    return out


def cubical(shape):
    """Open rectangular cubical complex; shape counts unit cells per axis."""
    from itertools import product
    if not isinstance(shape,list) or not 2<=len(shape)<=3 or any(type(n)!=int or n<1 for n in shape):
        raise ValueError("positive 2D/3D cell counts required")
    vs=list(product(*(range(n+1) for n in shape)));vid={v:j for j,v in enumerate(vs)}
    es=[];eid={}
    def step(x,a):
        y=list(x);y[a]+=1;return tuple(y)
    for x in vs:
        for a,n in enumerate(shape):
            if x[a]<n:
                eid[x,a]=len(es)+1;es.append([vid[x],vid[step(x,a)]])
    fs=[]
    for x in vs:
        for a in range(len(shape)):
            for b in range(a+1,len(shape)):
                if x[a]<shape[a] and x[b]<shape[b]:
                    fs.append([eid[x,a],eid[step(x,a),b],-eid[step(x,b),a],-eid[x,b]])
    return dict(vertices=list(vid.values()),edges=es,faces=fs)


def box_upper(N):
    """Rigorous upper test on lowest nonzero open-box curl stiffness.

    Use 12-face streamfunction f_i f_j independent of z; f_j=(j+1)(N-j).
    It lies in range curl and Rayleigh quotient is twice 1D Dirichlet
    ratio. h_min <=20/((N+1)^2+1). Singlet Gaussian mass <=2 sqrt(h_min).
    """
    if type(N)!=int or N<1:raise ValueError("positive cell count required")
    h=Q(20,(N+1)**2+1)
    return dict(N=N,stiffness_upper=str(h),singlet_gaussian_mass_squared_upper=str(4*h),
                physical_mass_upper_at_N_PD="2*sqrt(20)/P",
                scope="Gaussian fixed-patch tangent spectrum, NOT a bound on actual Wilson transfer at growing L")


def run(mode="patch",**kw):
    if mode=="patch":return patch(**kw)
    if mode=="box":return box_upper(**kw)
    if mode=="cubical":
        shape=kw.pop("shape")
        return patch(**cubical(shape),**kw)
    raise ValueError("unknown weak patch mode")
