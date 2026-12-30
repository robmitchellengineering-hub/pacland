"""Exact 2-adic augmentation tower for a supplied integral commuting-involution module.

The linear deck module and the binary obstruction quotient are distinct
observations. No nonlinear stabiliser or universal H identification is asserted.
"""
from collections import Counter, defaultdict
from itertools import combinations, product
from pathlib import Path
import json
import sympy as sp
from sympy.matrices.normalforms import hermite_normal_form, smith_normal_form
from sympy.polys.domains import ZZ

ROOT=Path(__file__).resolve().parents[2]
DOCS=ROOT/"docs/research"


def valuation2(v):
    v=abs(int(v))
    if not v:raise ValueError("valuation of zero is not finite")
    return (v&-v).bit_length()-1


def smith_values(M):
    D=smith_normal_form(M,domain=ZZ)
    return [abs(int(D[i,i])) for i in range(min(D.shape)) if D[i,i]]


def matrix_generators(generators):
    if not isinstance(generators,(list,tuple)) or not 1<=len(generators)<=6:
        raise ValueError("supply 1 to 6 integral commuting involutions")
    n=len(generators[0])
    if not 1<=n<=50:
        raise ValueError("integral matrices must have dimension 1 to 50")
    if any(len(g)!=n or any(len(r)!=n or any(type(x)!=int for x in r) for r in g)
           for g in generators):
        raise ValueError("all generators must be square integer arrays of the same size")
    G=list(map(sp.Matrix,generators))
    I=sp.eye(n)
    if any(g*g!=I for g in G) or any(a*b!=b*a for a,b in combinations(G,2)):
        raise ValueError("generators must be commuting involutions")
    return G


def monomials(G):
    I=sp.eye(G[0].rows)
    N=[g-I for g in G]
    out={}
    for k in range(1,len(G)+1):
        for ix in combinations(range(len(G)),k):
            m=I
            for i in ix:m=m*N[i]
            out[ix]=m
    return out


def generating_matrix(mons,depth):
    return sp.Matrix.hstack(*(2**(depth-len(ix))*m for ix,m in mons.items() if len(ix)<=depth))


def tower_bases(G):
    """Canonical column HNF for actual J^k L; prove the earliest 2-tail."""
    mons=monomials(G)
    H=[sp.eye(G[0].rows)]
    for k in range(1,len(G)+2):
        H.append(hermite_normal_form(generating_matrix(mons,k)))
        if k>=2 and H[k]==2*H[k-1]:
            return H,k-1
    raise ArithmeticError("commuting-involution tail identity failed")


def augmentation_tower(generators,precision=4):
    """Return all finite precision image sizes and an exact repeating lattice tail."""
    if type(precision)!=int or not 1<=precision<=16:
        raise ValueError("precision must be 1 through 16 binary digits")
    G=matrix_generators(generators)
    H,tail=tower_bases(G)
    n=G[0].rows
    diag=[smith_values(m) for m in H]
    v=[[valuation2(d) for d in ds] for ds in diag]
    if any(d!=2**valuation2(d) for ds in diag[1:] for d in ds):
        raise ArithmeticError("unexpected odd torsion in 2-group augmentation module")
    def values(k):
        return v[k] if k<len(v) else [a+k-tail for a in v[tail]]
    lengths=[]
    for m in range(1,precision+1):
        sizes=[]
        for k in range(m+tail+1):
            sizes.append(sum(max(0,m-a) for a in values(k)))
        first_zero=next(k for k,x in enumerate(sizes) if x==0)
        lengths.append(dict(precision=m,modulus=2**m,log2_image_sizes=sizes[:first_zero+1],
                            nilpotence_index=first_zero))
    quotients=[]
    for k in range(1,tail+1):
        if len(diag[k])!=len(diag[k+1]):
            raise ArithmeticError("augmentation rank changed after first level")
        # 2J^k <= J^(k+1) <= J^k, hence elementary abelian quotient.
        quotients.append(dict(depth=k,dimension=sum(v[k+1])-sum(v[k])))
    return dict(dimension=n,generators=len(G),stable_from=tail,
                initial_lattices=[dict(depth=k,rank=len(ds),smith_histogram=dict(sorted(Counter(ds).items())))
                                  for k,ds in enumerate(diag)],
                graded_quotients=quotients,tail_graded_dimension=len(diag[tail]),
                coinvariant_free_rank=n-len(diag[1]),
                coinvariant_torsion_histogram=dict(sorted(Counter(d for d in diag[1] if d>1).items())),
                precision_layers=lengths,
                scope="Integral augmentation action on supplied commuting-involution lattice, not full group filtration")


def load_deck():
    A=json.loads((DOCS/"H-INFINITY-DECK-INTEGRAL-ACTIONS.json").read_text())["actions"]
    if len(A)!=16 or any(len(m)!=35 or any(len(r)!=35 for r in m) for m in A):
        raise ValueError("wrong stored deck dimension")
    return [[[int(x) for x in r] for r in m] for m in A]


def rank_profiles(A):
    """Smith rank profiles of differences from the identity/four generators."""
    G=list(map(sp.Matrix,A))
    I=sp.eye(35)
    ds=[smith_values(g-I) for g in G]
    if any(x not in (1,2) for d in ds for x in d):
        raise ArithmeticError("involution difference has unexpected elementary divisor")
    # A_g - A_h = A_h (A_(g xor h) - I), from source deck group law.
    anchors=(0,1,2,4,8)
    out=[]
    for m in (1,2,3,4):
        rows=defaultdict(list)
        for d in range(16):
            row=tuple(tuple(sorted(Counter(x for x in ds[d^a] if x<2**m).items())) for a in anchors)
            rows[row].append(d)
        out.append(dict(precision=m,distinct_profiles=len(rows),ambiguous=[v for v in rows.values() if len(v)>1]))
    return dict(anchors=anchors,smith_histograms=[dict(sorted(Counter(d).items())) for d in ds],profiles=out,
                scope="Invariant factors of five matrix differences; not full-entry measurements")


def pack(M):
    return [sum(int(row[j])%2<<i for i,row in enumerate(M)) for j in range(len(M[0]))]


def quotient_observations():
    """Read the corrected Bockstein quotient; verify group law and orbit probes."""
    from .h_primes.conics import linear,mul,rank2
    source=json.loads((DOCS/"H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json").read_text())
    R=sorted(source["results"],key=lambda x:x["mask"])
    A=[pack(r["M"]) for r in R]
    I=[1<<i for i in range(12)]
    if A[0]!=I or any(mul(A[i],A[j])!=A[i^j] for i,j in product(range(16),repeat=2)):
        raise ArithmeticError("quotient action group law failed")
    N=[[a^b for a,b in zip(A[i],I)] for i in range(16)]
    if any(mul(x,y)!=[0]*12 for x,y in product(N,repeat=2)):
        raise ArithmeticError("quotient J^2 action is nonzero")
    hist=Counter(len({linear(m,v) for m in A}) for v in range(1<<12))
    fixed_rank=12-rank2([sum(((N[g][j]>>i)&1)<<j for j in range(12))
                          for g in range(16) for i in range(12)])
    e0=[linear(m,1) for m in A]
    probes=[]
    for ix in combinations(range(12),4):
        if len({tuple((v>>i)&1 for i in ix) for v in e0})==16:
            probes.append(ix)
    if len(set(e0))!=16 or not probes:
        raise ArithmeticError("stored quotient no longer distinguishes source actions")
    selected=probes[0]
    labels=[sum(((v>>i)&1)<<j for j,i in enumerate(selected)) for v in e0]
    offset=labels[0]
    columns=[labels[1<<j]^offset for j in range(4)]
    inverse=[next(g for g in range(16) if labels[g]==((1<<j)^offset)) for j in range(4)]
    if rank2(columns)!=4 or any(linear(columns,g)^offset!=labels[g] or
                                linear(inverse,labels[g]^offset)!=g for g in range(16)):
        raise ArithmeticError("quotient decoder is not an affine binary isomorphism")
    return dict(dim=12,orbit_histogram=dict(sorted(hist.items())),fixed_dimension=fixed_rank,
                augmentation_image_rank=rank2(sum(N,[])),full_orbit_basis_vector=0,
                orbit_images=e0,minimum_output_bits=4,optimal_four_bit_sets=len(probes),
                selected_output_coordinates=selected,output_offset=offset,
                encoder_columns=columns,decoder_columns=inverse,
                scope="Corrected binary obstruction quotient, not the full stabiliser or an integral lift")


def deck_report(precision=4):
    A=load_deck()
    result=augmentation_tower([A[i] for i in (1,2,4,8)],precision)
    return dict(lattice=result,rank_observations=rank_profiles(A),
                binary_quotient=quotient_observations(),
                source="stored integral deck actions and corrected Bockstein quotient")



def decode_quotient(bits):
    """Decode a measured output on the four fixed coordinates of M_g e_0."""
    from .h_primes.conics import linear
    if not isinstance(bits,(list,tuple)) or len(bits)!=4 or any(type(x)!=int or x not in (0,1) for x in bits):
        raise ValueError("provide four measured binary outputs in coordinate order 2,3,5,6")
    q=quotient_observations()
    reading=sum(b<<i for i,b in enumerate(bits))
    mask=linear(q["decoder_columns"],reading^q["output_offset"])
    return dict(deck_mask=mask,generator_bits=[(mask>>i)&1 for i in range(4)],
                coordinates=q["selected_output_coordinates"],
                scope="Decodes one of the sixteen stored quotient deck actions, assuming the measured input vector is e_0")
