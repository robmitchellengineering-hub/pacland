"""Exact replay of prime-2 finite marking code and integral deck gluing."""
import hashlib,json,sys
from itertools import product
from pathlib import Path
import numpy as np
import sympy as sp
from sympy.matrices.normalforms import smith_normal_form
from sympy.polys.domains import ZZ
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_marking_glue import (quotient_report,quotient_group,marking_code,
    integral_markings,load_deck,select_mask,gluing_equations,unit_eliminate4,
    mod2_block_invertible,binary_transport_boundary)
from pacland.h_primes.conics import rank2
from pacland.h_tools import run
ARCHIVE=ROOT/"docs/research/prime-observations/marking-glue.json"
SOURCES={
    "H-INFINITY-DECK-INTEGRAL-ACTIONS.json":"ee5acdb250bf5822d31fc89c07579bbf93a56cfc",
    "H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json":"11930338117ecc8492da33ad9fbf61b94e879920",
    "H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json":"7643d3f1c5044f9503bfcbbe87e721d43afb7a80",
    "H-INFINITY-BINARY-S4-LIFTS.json":"2633bf24b5f1aa1c9df37178365c662b88ab81d8",
}
def check(ok,msg):
    if not ok:raise ValueError(msg)

def replay():
    for name,sha in SOURCES.items():
        b=(ROOT/"docs/research"/name).read_bytes()
        check(hashlib.sha1(("blob %d\0"%len(b)).encode()+b).hexdigest()==sha,"source changed: "+name)
    q=quotient_report(); G=quotient_group()
    check(q["orbit_histogram"]=={1:2,3:6,4:8,6:24,8:16,12:168,24:288,32:128,48:192,96:1344,192:1920}
          and len(q["regular_basis_pairs"])==46,"orbit census mismatch")
    codebook={}
    for (p,g),m in G.items():
        bits=[sum((m[10]>>i)&1 for i in coords)%2 for coords in
               [[0],[6],[8],[9],[10],[3,5],[3,11],[3,4,7]]]
        bits.append(sum((m[11]>>i)&1 for i in [1,2,5])%2)
        word=sum(b<<i for i,b in enumerate(bits))
        check(word==marking_code(m) and word not in codebook,"wrong or duplicate code")
        codebook[word]=dict(permutation=p,deck_mask=g)
    check(len(codebook)==384 and 2**8<384<=2**9,"minimum bit bound failed")
    for word in [min(codebook),max(codebook)]:
        o=run("prime2-marking-decode",{"bits":[(word>>i)&1 for i in range(9)]})
        check(o["status"]=="unique" and all(o[k]==v for k,v in codebook[word].items()),"decoder mismatch")
    word=next(i for i in range(512) if i not in codebook)
    check(run("prime2-marking-decode",{"bits":[(word>>i)&1 for i in range(9)]})["status"]=="inconsistent","invalid word accepted")
    r=integral_markings(); R=sp.Matrix(r["character_basis"]);T=4*R.inv()
    ds=r["character_dimensions"];A=list(map(sp.Matrix,load_deck()))
    check(ds==[4]+[2]*14+[3] and abs(R.det())==2**34 and R*T==4*sp.eye(35),"character splitting mismatch")
    check(r["gluing_smith"]=={1:10,2:16,4:9},"wrong Smith form")
    st=0
    for c,d in enumerate(ds):
        B=R[:,st:st+d];D=smith_normal_form(B,domain=ZZ)
        check(all(abs(D[i,i])==1 for i in range(d)),"nonprimitive character lattice")
        for g in range(16):
            check(A[g]*B==(-1)**((g&c).bit_count()%2)*B,"character mismatch")
        st+=d
    for t in r["transports"]:
        p=t["permutation"];P=sp.Matrix(t["matrix"]);X=T*P*R/4
        check(abs(P.det())==1 and all(x.is_Integer for x in X),"nonunimodular transport")
        check(all(P*A[g]==A[select_mask(g,p)]*P for g in range(16)),"intertwining failure")
        starts=[0]+list(np.cumsum(ds));v=[]
        for c,d in enumerate(ds):
            pc=select_mask(c,p);B=X[starts[pc]:starts[pc+1],starts[c]:starts[c+1]]
            v.extend(int(x)%4 for x in B)
            check(abs(B.det())==1,"bad integral block")
        check(v==t["block_residues"],"mod4 witness mismatch")
        # Reverse variable order as an independent elimination order.
        eq=gluing_equations(R,T,ds,p)
        _,piv,basis=unit_eliminate4(eq[:,::-1])
        count=0
        for bits in product((0,1),repeat=len(basis)):
            x=0
            for b,w in zip(bits,basis):
                if b:x^=w
            y=int(format(x,"081b")[::-1],2)
            count+=mod2_block_invertible(y,ds)
        check((len(piv),len(basis),count)==(50,6,8),"reversed mod4 elimination mismatch")
        check(t["canonical_denominator"]==(1 if p==tuple(range(4)) else 4),"canonical denominator mismatch")
    b=binary_transport_boundary(r["transports"])
    check(sum(x["preserves_binary_stabilizer"] for x in b)==1 and b[0]["preserves_binary_stabilizer"],"binary boundary changed")
    check(r["composition_failures"]==529,"section defect changed")
    return dict(source_blobs=SOURCES,quotient=q,codebook=codebook,integral=r,binary_boundary=b)

if __name__=="__main__":
    result=replay()
    if "--generate" in sys.argv:ARCHIVE.write_text(json.dumps(result,separators=(",",":"))+"\n")
    check(json.loads(json.dumps(result))==json.loads(ARCHIVE.read_text()),"archive mismatch")
    print("PASS prime-2 marking: 384 quotient actions, optimal 9 bits, 24 integral deck transports, coherent/tensor boundary checked")
