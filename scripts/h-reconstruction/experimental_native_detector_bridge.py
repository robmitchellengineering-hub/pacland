#!/usr/bin/env python3
"""Replay previously certified six-D4 representation as actual detector API.
Compiler sees permutation tokens, not H's ten-bit codes.
"""
import random
from experimental_native_detector_audit import Bank,audit,reps,LABELS
from experimental_observation_compiler import Linear,recover,Decoder
from experimental_product_compiler import check,h_s4_quotient as H
from verify_external_permutation_model import perm
from one_face_order_audit import SOURCE,prepare
import json

E=tuple(range(48))
def mul(a,b):return tuple(a[i] for i in b)
def p(code):return tuple(perm(code).array_form)
def read_channel(x,k):
    displaced=x[8*k]-8*k
    if displaced not in (0,4):raise ValueError("sensor used outside centre")
    return displaced//4

def main():
    wd=reps()
    rel=prepare(next(x for x in json.loads(SOURCE.read_text()) if x["index"]==0))[0]
    native=audit(Bank(("A","B","UT4","Q16","SD16"),8),wd,rel)
    check(native["central_rank"]==1 and native["valid_rows"]==[32],"native bank rank changed")
    gens={l:p(H.CODES[l]) for l in LABELS}
    def evaluate(w):
        y=E
        for l in w:
            x=gens[abs(l)]
            if l<0:x=tuple(x.index(i) for i in range(48))
            y=mul(y,x)
        return y
    # These are independently executable marked group operators; no direct
    # coordinate access is used by the new decoder after source calibration.
    tokens={x:evaluate(w) for x,w in wd.items()}
    check(len(set(tokens.values()))==1024 and all(tokens[x]==p(x) for x in wd),"marked model correspondence")
    check(all(evaluate(w)==E for w in rel),"marked permutation relator")
    B=Bank(("B",),4)
    # B mod4 is genuine descended detector. Verify its central observation
    # equals the existing last-pair permutation channel on all centre points.
    for z in range(64):
        val=B.read(wd[z<<4])[0]
        check(val in (0,2) and val//2==read_channel(tokens[z<<4],5),"B channel correspondence")
    centre=[tokens[1<<(4+i)] for i in range(6)]
    rows=[sum(read_channel(g,k)<<j for j,g in enumerate(centre)) for k in range(6)]
    selected=[5];schedule=[]
    # Adaptive measurement selection from pre-existing pair channels.
    while Linear([rows[k] for k in selected]).rank<6:
        current=Linear([sum(((rows[k]>>j)&1)<<i for i,k in enumerate(selected)) for j in range(6)])
        delta=current.kernel[0]
        witness=E
        for j in range(6):
            if delta>>j&1:witness=mul(witness,centre[j])
        check(witness!=E and all(not read_channel(witness,k) for k in selected),"ambiguity witness")
        k=next(k for k in range(6) if k not in selected and read_channel(witness,k))
        selected.append(k);schedule.append(dict(kernel_mask=delta,added=k))
    def read(x):return sum(read_channel(x,k)<<i for i,k in enumerate(selected))
    rng=random.Random(273)
    pool=list(tokens.values())
    invol,central=recover(4,mul,lambda:rng.choice(pool),E,read)
    D=Decoder(mul,E,read,invol,central)
    for x in pool:
        z,k=D.decode(x)
        check(not k and D.encode(z)==x,"permutation reconstruction")
    _,w=H.witness_code()
    x=evaluate(w)
    check(x==tokens[640] and D.encode(D.decode(x)[0])==x,"marked witness")
    print(json.dumps(dict(backend="existing six-pair degree-48 permutation model",
        native_central_rank=1,completion_rank=D.D.rank,quotient_rank=D.Q.rank,
        selected=selected,adaptive_schedule=schedule,exhaustive_roundtrips=len(pool),
        witness_640_preserved=True,synthetic_measurements=False),sort_keys=True))
if __name__=="__main__":main()
