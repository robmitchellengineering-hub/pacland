"""Exact prime-2 marking measurements and integral deck transport.

Binary quotient S4 lifts and integral rank-35 deck intertwiners are separate
objects. The latter need not preserve the cubic tensor or compose as a section.
"""
from collections import Counter,defaultdict
from itertools import combinations,permutations,product
from pathlib import Path
import json
import numpy as np
import sympy as sp
from sympy.matrices.normalforms import hermite_normal_form,smith_normal_form
from sympy.polys.domains import ZZ
from .h_two_adic_lattice import load_deck,pack
from .h_primes.conics import rank2,mul,linear

DOCS=Path(__file__).resolve().parents[2]/"docs/research"


def null2(rows,n):
    piv={}
    for x in rows:
        while x:
            i=x.bit_length()-1
            if i in piv:x^=piv[i]
            else:
                piv[i]=x
                break
    basis=[]
    for j in range(n):
        if j in piv:continue
        x=1<<j
        for i in sorted(piv):
            if (x&piv[i]).bit_count()%2:x^=1<<i
        basis.append(x)
    return basis


def select_mask(mask,p):
    return sum(((mask>>i)&1)<<p[i] for i in range(len(p)))


def quotient_group():
    deck=json.loads((DOCS/"H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json").read_text())
    lifts=json.loads((DOCS/"H-INFINITY-BINARY-S4-LIFTS.json").read_text())
    if lifts["convention"]!="Matrices stored as columns; chosen fixed complement t; binary quotient only":
        raise ValueError("unexpected S4 matrix convention")
    A=[pack(m["M"]) for m in sorted(deck["results"],key=lambda x:x["mask"])]
    P={tuple(r["p"]):[sum(x<<i for i,x in enumerate(col)) for col in r["M"]]
       for r in lifts["out"]}
    if len(P)!=24 or len(A)!=16:
        raise ArithmeticError("wrong quotient subgroup sizes")
    if any(mul(P[p],P[q])!=P[tuple(p[i] for i in q)] for p,q in product(P,repeat=2)):
        raise ArithmeticError("S4 law failed")
    if any(mul(P[p],A[g])!=mul(A[select_mask(g,p)],P[p]) for p,g in product(P,range(16))):
        raise ArithmeticError("semidirect relation failed")
    group={(p,g):mul(A[g],P[p]) for p,g in product(sorted(P),range(16))}
    if len({tuple(m) for m in group.values()})!=384:
        raise ArithmeticError("unexpected subgroup order")
    return group


def marking_code(M):
    # These masks are discovered by avoiding all differences of the 192-point
    # orbit of e10. Eight parity checks on e10 and one on e11.
    masks=(1,64,256,512,1024,40,2056,152)
    return sum(((M[10]&w).bit_count()%2)<<i for i,w in enumerate(masks))|(((M[11]&38).bit_count()%2)<<8)


def quotient_report():
    G=quotient_group()
    hist=Counter(len({linear(m,v) for m in G.values()}) for v in range(4096))
    regular=[]
    for i,j in combinations(range(12),2):
        if len({(m[i],m[j]) for m in G.values()})==384:
            regular.append((i,j))
    keys={marking_code(m):key for key,m in G.items()}
    if len(keys)!=384 or max(hist)!=192 or (10,11) not in regular:
        raise ArithmeticError("marking decoder control failed")
    # Derive the actual nine-bit code as a lossless projection, not a guess.
    orbit={m[10] for m in G.values()}
    span={0}
    a=min(orbit)
    for x in orbit:span|={y^a^x for y in span}
    diff={x^y for x,y in product(orbit,repeat=2)}
    kernel=(148,2108,2,4)
    K={0}
    for x in kernel:K|={y^x for y in K}
    if K&diff!={0} or len(K)!=16:
        raise ArithmeticError("eight parity map loses an orbit point")
    by=defaultdict(list)
    for m in G.values():by[m[10]].append(m[11])
    if any(len(v)!=2 or ((v[0]^v[1])&38).bit_count()%2!=1 for v in by.values()):
        raise ArithmeticError("last parity does not separate stabilizer pairs")
    return dict(order=384,orbit_histogram=dict(sorted(hist.items())),
                largest_single_orbit=max(hist),regular_basis_pairs=regular,
                input_vectors=[10,11],first_parity_masks=[1,64,256,512,1024,40,2056,152],
                first_kernel_basis=kernel,first_orbit_affine_rank=rank2([x^a for x in orbit]),
                last_parity_mask=38,distinct_codes=len(keys),minimum_binary_measurements=9,
                scope="Existing order-384 binary quotient subgroup only; parity readings of two specified vector images")


def decode_marking(bits):
    if not isinstance(bits,(list,tuple)) or len(bits)!=9 or any(type(x)!=int or x not in (0,1) for x in bits):
        raise ValueError("provide nine binary measurements in the documented parity order")
    code=sum(x<<i for i,x in enumerate(bits))
    matches=[(p,g) for (p,g),M in quotient_group().items() if marking_code(M)==code]
    if not matches:return dict(status="inconsistent",scope="stored quotient subgroup")
    if len(matches)!=1:raise ArithmeticError("nonunique code")
    p,g=matches[0]
    return dict(status="unique",permutation=p,deck_mask=g,
                scope="stored order-384 binary quotient subgroup, not an integral tensor transporter")


def saturate_two(B):
    """Saturate an integer-column lattice of known 2-power saturation index."""
    n=B.rows
    while True:
        cols=[sum((int(B[i,j])%2)<<i for i in range(n)) for j in range(B.cols)]
        rel=null2(cols_as_rows(cols,n),B.cols)
        if not rel:return B
        extra=[sum((B[:,j] for j in range(B.cols) if x>>j&1),sp.zeros(n,1))/2 for x in rel]
        if any(not v.is_Integer for a in extra for v in a):
            raise ArithmeticError("nonintegral half-saturation vector")
        C=sp.Matrix.hstack(B,*extra)
        B=hermite_normal_form(sp.Matrix([[int(x) for x in row] for row in C.tolist()]))


def cols_as_rows(cols,n):
    return [sum(((x>>i)&1)<<j for j,x in enumerate(cols)) for i in range(n)]


def character_gluing(A):
    """Saturated integral character lattices of the stored elementary 2-group."""
    n=A[0].rows
    E=[]
    for c in range(16):
        # Character projector scaled by 16. Its integral image contains
        # 16 times the entire character lattice, so saturation is 2-primary.
        P=sum(((-1)**((g&c).bit_count()%2)*A[g] for g in range(16)),sp.zeros(n))
        B=saturate_two(hermite_normal_form(P))
        if any(A[g]*B!=(-1)**((g&c).bit_count()%2)*B for g in range(16)):
            raise ArithmeticError("character basis mismatch")
        E.append(B)
    R=sp.Matrix.hstack(*E)
    if R.shape!=(n,n) or not R.det():raise ArithmeticError("missing full rational splitting")
    D=smith_normal_form(R,domain=ZZ)
    diag=[abs(int(D[i,i])) for i in range(n)]
    return E,R,diag


def gluing_equations(R,T,ds,p):
    """For X mapping character c to p(c), require R X T = 0 modulo 4."""
    starts=list(np.cumsum([0]+ds))
    rr=np.array(R.tolist(),dtype=np.int64)%4;tt=np.array(T.tolist(),dtype=np.int64)%4
    cols=[]
    for c,d in enumerate(ds):
        pc=select_mask(c,p)
        if ds[pc]!=d:raise ValueError("character dimensions not permutation-invariant")
        for i in range(d):
            for j in range(d):
                cols.append(np.outer(rr[:,starts[pc]+i],tt[starts[c]+j,:]).ravel()%4)
    return np.array(cols,dtype=np.uint8).T.copy()


def unit_eliminate4(a):
    """Invertible row operations over Z/4, yielding all liftable mod2 values."""
    a=a.copy();piv=[];k=0
    for j in range(a.shape[1]):
        rr=np.flatnonzero(a[k:,j]&1)
        if not len(rr):continue
        i=k+rr[0];a[[i,k]]=a[[k,i]]
        a[k]=(a[k]*int(a[k,j]))%4
        ix=np.flatnonzero(a[:,j]);ix=ix[ix!=k]
        a[ix]=(a[ix]-a[ix,j,None]*a[k])%4
        piv.append(j);k+=1
    if np.any(a[k:]&1):raise ArithmeticError("uneliminated odd coefficient")
    rules=np.vstack((a[:k]%2,(a[k:]//2)%2))
    rows=[sum(int(x)<<i for i,x in enumerate(r)) for r in rules]
    return a,piv,null2(rows,a.shape[1])


def mod2_block_invertible(x,ds):
    st=0
    for d in ds:
        rows=[(x>>(st+d*i))&((1<<d)-1) for i in range(d)]
        if rank2(rows)!=d:return False
        st+=d*d
    return True


def lift4(x,a,piv):
    v=np.array([(x>>i)&1 for i in range(a.shape[1])],dtype=np.int64)
    for j,i in enumerate(piv):
        v[i]=(-sum(int(a[j,k])*int(v[k]) for k in range(len(v)) if k!=i))%4
    if np.any((a.astype(np.int64)@v)%4):raise ArithmeticError("mod4 lift failed")
    return v


def unimodular_lift(B):
    """Lift GL(d,Z/4) to GL(d,Z) by elementary row operations."""
    d=len(B);b=np.array(B,dtype=np.int64)%4;E=sp.eye(d)
    for j in range(d):
        i=next(i for i in range(j,d) if b[i,j]%2)
        b[[i,j]]=b[[j,i]];E.row_swap(i,j)
        if b[j,j]==3:b[j]=(-b[j])%4;E[j,:]=-E[j,:]
        for i in range(d):
            if i==j:continue
            a=int(b[i,j]);b[i]=(b[i]-a*b[j])%4;E[i,:]=E[i,:]-a*E[j,:]
    if not np.array_equal(b,np.eye(d,dtype=np.int64)):raise ArithmeticError("bad row reduction")
    return E.inv()


def integral_markings():
    A=list(map(sp.Matrix,load_deck()))
    E,R,diag=character_gluing(A)
    ds=[B.cols for B in E];starts=list(np.cumsum([0]+ds))
    T=4*R.inv()
    if not all(x.is_Integer for x in T):
        raise ArithmeticError("gluing exponent exceeds four")
    out=[]
    for p in permutations(range(4)):
        eq=gluing_equations(R,T,ds,p)
        a,piv,basis=unit_eliminate4(eq)
        if len(basis)>20:raise ValueError("liftable block reduction too large to exhaust")
        invertible=[]
        for bits in product((0,1),repeat=len(basis)):
            x=0
            for b,v in zip(bits,basis):
                if b:x^=v
            if mod2_block_invertible(x,ds):invertible.append(x)
        if not invertible:raise ArithmeticError("permuted integral deck module has no transporter")
        if p==tuple(range(4)):
            P=sp.eye(35)
            v=np.concatenate([np.eye(d,dtype=np.int64).ravel() for d in ds])
        else:
            v=lift4(min(invertible),a,piv)
            U=sp.zeros(35);st=0
            for c,d in enumerate(ds):
                pc=select_mask(c,p)
                B=v[st:st+d*d].reshape(d,d)
                U[starts[pc]:starts[pc+1],starts[c]:starts[c+1]]=unimodular_lift(B)
                st+=d*d
            P=R*U*T/4
        if np.any((eq.astype(np.int64)@v)%4):
            raise ArithmeticError("gluing check failed")
        if not all(x.is_Integer for x in P) or abs(P.det())!=1 or any(
                P*A[g]!=A[select_mask(g,p)]*P for g in range(16)):
            raise ArithmeticError("integral transporter check failed")
        canonical=sp.Matrix.hstack(*(E[select_mask(c,p)] for c in range(16)))*T/4
        out.append(dict(permutation=p,canonical_denominator=int(sp.ilcm(*(x.q for x in canonical))),
                        mod4_unit_rank=len(piv),liftable_mod2_dim=len(basis),
                        invertible_mod2_block_patterns=len(invertible),
                        block_residues=v.tolist(),matrix=[[int(x) for x in row] for row in P.tolist()]))
    # Independent representatives need not form a group section.
    mats={r["permutation"]:sp.Matrix(r["matrix"]) for r in out}
    # The matrices are small; use exact integer multiplication in int64 after
    # verifying a safe bound for products.
    max_entry=max(abs(int(x)) for m in mats.values() for x in m)
    if 35*max_entry**2>=2**63:raise ArithmeticError("unsafe fast composition bound")
    ints={p:np.array(m.tolist(),dtype=np.int64) for p,m in mats.items()}
    fail=sum(not np.array_equal(ints[p]@ints[q],ints[tuple(p[i] for i in q)]) for p,q in product(ints,repeat=2))
    return dict(character_dimensions=ds,gluing_smith=dict(sorted(Counter(diag).items())),
                gluing_index=int(abs(R.det())),gluing_exponent=max(diag),
                character_basis=[[int(x) for x in row] for row in R.tolist()],
                transports=out,composition_failures=fail,
                scope="Integral deck-module transport only; individual lifts, not a cubic-tensor or coherent S4 lift")


def integral_report(permutation=None):
    if permutation is not None and (not isinstance(permutation,(list,tuple)) or sorted(permutation)!=list(range(4))):
        raise ValueError("expected permutation of 0,1,2,3")
    r=integral_markings()
    if permutation is not None:
        t=next(t for t in r["transports"] if t["permutation"]==tuple(permutation))
        return t | {"binary_stabilizer_test":binary_transport_boundary([t])[0],"scope":r["scope"]}
    return {k:v for k,v in r.items() if k not in ("character_basis","transports")} | {
        "transport_count":len(r["transports"]),
        "transport_summaries":[{k:v for k,v in t.items() if k not in ("matrix","block_residues")}
                               for t in r["transports"]]}


def binary_transport_boundary(transports):
    """Test preservation of the existing 210-dimensional binary stabilizer.

    A failing representative does not rule out a different integral lift.
    """
    q=json.loads((DOCS/"H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json").read_text())
    free=q["free"]
    basis=[pack([v[i*35:(i+1)*35] for i in range(35)]) for v in q["basis"]]
    if len(free)!=210 or len(basis)!=210:
        raise ArithmeticError("unexpected binary basis")
    if any(((v[f%35]>>(f//35))&1)!=int(i==j)
           for i,v in enumerate(basis) for j,f in enumerate(free)):
        raise ArithmeticError("invalid free coordinates")
    result=[]
    for t in transports:
        P=sp.Matrix(t["matrix"])
        L=pack(P.tolist());H=pack(P.inv().tolist())
        bad=None
        for i,B in enumerate(basis):
            C=mul(mul(L,B),H)
            coords=sum(((C[f%35]>>(f//35))&1)<<j for j,f in enumerate(free))
            rebuilt=[0]*35
            while coords:
                b=coords&-coords;coords^=b
                rebuilt=[x^y for x,y in zip(rebuilt,basis[b.bit_length()-1])]
            if rebuilt!=C:
                bad=i
                break
        result.append(dict(permutation=t["permutation"],preserves_binary_stabilizer=bad is None,
                           first_failed_basis=bad))
    return result
