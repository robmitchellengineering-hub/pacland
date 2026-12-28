"""Replay the integral 2-adic augmentation tower and actual quotient descent."""
import hashlib,json
from itertools import combinations,product
from collections import Counter
from pathlib import Path
import sys
import sympy as sp
from sympy.matrices.normalforms import hermite_normal_form

ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_two_adic_lattice import deck_report,load_deck,tower_bases,monomials,pack,augmentation_tower
from pacland.h_primes.conics import linear,mul,rank2

ARCHIVE=ROOT/"docs/research/prime-observations/prime2-lattice.json"
DOCS=ROOT/"docs/research"


def check(ok,why):
    if not ok:raise ValueError(why)


def source(name,sha):
    b=(DOCS/name).read_bytes()
    check(hashlib.sha1(("blob %d\0"%len(b)).encode()+b).hexdigest()==sha,"source blob changed: "+name)
    return json.loads(b)


def image_length(M,precision):
    """Independent modular unit elimination, then divide residual by 2."""
    a=[[int(x)%(2**precision) for x in row] for row in M.tolist()]
    total=0
    while precision and a and a[0]:
        modulus=2**precision
        while a and a[0]:
            pivot=next(((i,j) for i,r in enumerate(a) for j,x in enumerate(r) if x%2),None)
            if pivot is None:break
            i,j=pivot
            a[0],a[i]=a[i],a[0]
            for r in a:r[0],r[j]=r[j],r[0]
            inv=pow(a[0][0],-1,modulus)
            row=[x*inv%modulus for x in a[0]]
            a=[[(x-r[0]*y)%modulus for x,y in zip(r[1:],row[1:])] for r in a[1:]]
            total+=precision
        a=[[x//2 for x in r] for r in a]
        precision-=1
    return total


def check_quotient_descent(A):
    q=source("H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json",
             "7643d3f1c5044f9503bfcbbe87e721d43afb7a80")
    d=source("H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json",
             "11930338117ecc8492da33ad9fbf61b94e879920")
    free=q["free"]
    basis=q["basis"]
    Q=pack(q["Q"])
    check(len(free)==len(basis)==210 and len(Q)==210 and rank2(Q)==12,"bad corrected quotient")
    check(all(len(v)==1225 and all(x in (0,1) for x in v) for v in basis),"bad basis")
    check(all(v[f]==int(i==j) for i,v in enumerate(basis) for j,f in enumerate(free)),
          "free coordinates not identity")
    packed=[pack([v[i*35:(i+1)*35] for i in range(35)]) for v in basis]
    actions=[pack(a) for a in A]
    out=[pack(r["M"]) for r in sorted(d["results"],key=lambda r:r["mask"])]
    checked=0
    for g,D in enumerate(actions):
        for i,B in enumerate(packed):
            C=mul(mul(D,B),D)
            coords=sum(((C[f%35]>>(f//35))&1)<<j for j,f in enumerate(free))
            # Reconstruct the whole 35x35 transformed binary matrix, not just
            # its free slots. This independently verifies descent to the basis.
            rebuilt=[0]*35
            x=coords
            while x:
                bit=x&-x
                rebuilt=[u^v for u,v in zip(rebuilt,packed[bit.bit_length()-1])]
                x^=bit
            check(C==rebuilt,"conjugation left stored stabiliser basis")
            check(linear(Q,coords)==linear(out[g],Q[i]),"quotient action mismatch")
            checked+=1
    return checked


def replay():
    source("H-INFINITY-DECK-INTEGRAL-ACTIONS.json","ee5acdb250bf5822d31fc89c07579bbf93a56cfc")
    A=load_deck()
    G=[sp.Matrix(A[i]) for i in (1,2,4,8)]
    N=[g-sp.eye(35) for g in G]
    H,tail=tower_bases(G)
    check(tail==2 and H[3]==2*H[2],"exact tail changed")
    # Direct constructive half-product membership in the actual J² basis.
    piv=list(H[2].T.rref()[1])
    inv=H[2][piv,:].inv()
    mons=monomials(G)
    half_certs=[]
    for ix in combinations(range(4),3):
        M=mons[ix]
        check(all(int(x)%2==0 for x in M),"triple product not even")
        half=M/2
        coeff=inv*half[piv,:]
        check(all(x.is_Integer for x in coeff) and H[2]*coeff==half,
              "half triple product not in J² lattice")
        half_certs.append(dict(indices=ix,rank=coeff.rank()))
    # Independent iterative multiplication of the actual lattice and direct
    # unit-pivot image length checks, rather than only using Smith histograms.
    exact=deck_report(8)
    layers=exact["lattice"]["precision_layers"]
    previous=sp.eye(35)
    for depth in range(0,11):
        raw=previous if depth==0 else sp.Matrix.hstack(*(n*previous for n in N))
        current=hermite_normal_form(raw)
        expected=H[depth] if depth<len(H) else (2**(depth-2))*H[2]
        check(current==expected,"independent iterative lattice mismatch")
        for layer in layers:
            xs=layer["log2_image_sizes"]
            expected_length=xs[depth] if depth<len(xs) else 0
            check(image_length(raw,layer["precision"])==expected_length,
                  "independent modular image length mismatch")
        previous=current
    check([l["nilpotence_index"] for l in layers]==list(range(3,11)),"wrong nilpotence depths")
    lat=source("H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json",
               "3475fa2318780e922fdfaf5a8db837e31b3cfb82")
    check(layers[0]["log2_image_sizes"]==lat["filtration"],"old mod2 certificate mismatch")
    # Direct pair differences, no use of the group-distance shortcut.
    for g in range(16):
        for a in (0,1,2,4,8):
            M=sp.Matrix(A[g])-sp.Matrix(A[a])
            hist=exact["rank_observations"]["smith_histograms"][g^a]
            for m in (1,2,3):
                check(image_length(M,m)==sum(c*max(0,m-(int(k).bit_length()-1)) for k,c in hist.items()),
                      "difference profile modular mismatch")
    profiles=exact["rank_observations"]["profiles"]
    check([p["distinct_profiles"] for p in profiles]==[12,13,13,13]
          and profiles[-1]["ambiguous"]==[[7,11,13,14]],"rank saturation changed")
    checked=check_quotient_descent(A)
    check(checked==3360,"quotient descent count changed")
    q=exact["binary_quotient"]
    check(q["orbit_histogram"]=={1:512,8:2048,16:1536}
          and q["augmentation_image_rank"]==8 and q["fixed_dimension"]==9
          and q["optimal_four_bit_sets"]==117,"quotient observations changed")
    from pacland.h_tools import run
    check(run("prime2-lattice",{"precision":8})==exact,"dispatcher mismatch")
    for d,v in enumerate(q["orbit_images"]):
        bits=[(v>>i)&1 for i in q["selected_output_coordinates"]]
        check(run("prime2-decode",{"bits":bits})["deck_mask"]==d,"measured-bit decoder failed")
    # Independent exhaustive tiny-module images and a negative input control.
    small=augmentation_tower([[[-1,0],[0,1]],[[1,0],[0,-1]]],4)
    for layer in small["precision_layers"]:
        m=layer["modulus"]
        for k,length in enumerate(layer["log2_image_sizes"]):
            vals={(x,y) if not k else ((2**k*x)%m,(2**k*y)%m)
                  for x,y in product(range(m),repeat=2)}
            check(len(vals)==2**length,"small exact image enumeration mismatch")
    try:augmentation_tower([[[1,1],[0,1]]])
    except ValueError:pass
    else:raise ValueError("non-involution accepted")
    return dict(report=exact,half_triple_certificates=half_certs,quotient_conjugations_verified=checked)


if __name__=="__main__":
    result=replay()
    if "--generate" in sys.argv:ARCHIVE.write_text(json.dumps(result,indent=2)+"\n")
    check(json.loads(json.dumps(result))==json.loads(ARCHIVE.read_text()),"archive mismatch")
    print("PASS prime 2: exact J^3=2J^2, 8 precision layers, 3360 quotient descents, optimal 4-bit quotient probe")
