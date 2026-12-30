#!/usr/bin/env python3
"""Exact detector descent audit for the marked H 1024 quotient.
Computes the largest jointly descending quotient of a finite detector bank
by Schreier kernel images, not by choosing arbitrary representative readings.
"""
from collections import deque
from functools import lru_cache
import json
from experimental_product_compiler import check,h_s4_quotient as H,bits
from experimental_observation_compiler import Linear
from pacland.h_detector import detector_evaluation, mul as qmul
from finite_bank_ambiguity import ut4_mul
from one_face_order_audit import SOURCE,prepare,inverse

LABELS=H.GEN_ORDER
def table(n,mul):
    t=tuple(tuple(mul(a,b) for b in range(n)) for a in range(n))
    inv=tuple(row.index(0) for row in t)
    return t,inv

def dihedral(n):
    return table(2*n,lambda a,b: ((a%n+(-1 if a>=n else 1)*(b%n))%n)+((a^b)&n))
def ut4():
    def mul(a,b):
        c=ut4_mul(tuple((a>>i)&1 for i in range(6)),tuple((b>>i)&1 for i in range(6)))
        return sum(x<<i for i,x in enumerate(c))
    return table(64,mul)

def reps():
    wd={0:()};q=deque([0])
    while q:
        a=q.popleft()
        for l in LABELS:
            b=H.mul(a,H.CODES[l])
            if b not in wd:wd[b]=wd[a]+(l,);q.append(b)
    check(len(wd)==1024,"H marked closure")
    return wd

class Bank:
    def __init__(self,names,mod):
        self.names=names;self.mod=mod
        avail={"A":dihedral(mod),"B":dihedral(mod),"UT4":ut4(),
               "Q16":table(16,lambda a,b:qmul(a,b,-1,4)),
               "SD16":table(16,lambda a,b:qmul(a,b,3,0))}
        self.tables=[avail[x] for x in names]
        self.e=(0,)*len(names)
        self.g={l:self.read((l,)) for l in LABELS}
    def read(self,w):
        r=detector_evaluation(w)
        def val(name):
            if name in ("A","B"):return r[name][0]%self.mod+self.mod*r[name][1]
            return r["UT4_code" if name=="UT4" else name]
        return tuple(val(n) for n in self.names)
    def mul(self,a,b):
        return tuple(t[x][y] for (t,_),x,y in zip(self.tables,a,b))
    def inv(self,a):
        return tuple(t[x] for (_,t),x in zip(self.tables,a))
    def eval(self,w):
        a=self.e
        for l in w:a=self.mul(a,self.g[l] if l>0 else self.inv(self.g[-l]))
        return a

def audit(bank,wd,relators):
    for w in relators:
        check(bank.eval(w)==bank.read(w)==bank.e,"detector not hom on presentation")
    image={a:bank.eval(w) for a,w in wd.items()}
    # Schreier generators for the kernel of marked map to H.
    # Process their images incrementally, tracking a word for each element.
    K={bank.e:()};gens=[]
    first=None
    for a in wd:
        for l in LABELS:
            b=H.mul(a,H.CODES[l])
            z=bank.mul(bank.mul(image[a],bank.g[l]),bank.inv(image[b]))
            if z in K:continue
            w=wd[a]+(l,)+inverse(wd[b])
            if first is None:first=w
            check(H.eval_word(w)==0 and bank.eval(w)==z,"Schreier witness")
            gens.append((z,w))
            q=deque(K)
            while q:
                x=q.popleft()
                for g,gw in gens:
                    y=bank.mul(x,g)
                    if y not in K:K[y]=K[x]+gw;q.append(y)
            if len(K)>200000:raise ValueError("bounded kernel cap")
    # Largest descending quotient of original detector image: f(P)/f(ker H).
    check(all(bank.mul(bank.mul(bank.g[l],g),bank.inv(bank.g[l])) in K for l in LABELS for g,_ in gens),
          "kernel not normal")
    # Central kernel of the induced map, plus explicit words in ker(bank)
    # representing all ambiguous central elements of H.
    killed=[z for z in range(64) if image[z<<4] in K]
    check(len(killed)&(len(killed)-1)==0,"central kernel size")
    L=Linear(killed)
    check(len(killed)==1<<L.rank,"central kernel not closed")
    witnesses={}
    for x in killed:
        if x:
            w=wd[x<<4]+inverse(K[image[x<<4]])
            check(H.eval_word(w)==x<<4 and bank.read(w)==bank.e,"ambiguity witness")
            witnesses[x]=w
    # Compute genuinely descended binary central characters by annihilator.
    rows=[a for a in range(1,64) if all((a&x).bit_count()%2==0 for x in killed)]
    basis=[]
    for a in rows:
        if Linear(basis+[a]).rank>len(basis):basis.append(a)
    check(len(basis)==6-L.rank,"annihilator rank")
    return dict(bank=bank.names,mod=bank.mod,kernel_image_order=len(K),
                raw_descends=first is None,obstruction_word=first,
                central_rank=len(basis),central_kernel=killed,
                valid_rows=basis,witnesses={x:list(witnesses[x]) for x in witnesses})

def main():
    item=next(x for x in json.loads(SOURCE.read_text()) if x["index"]==0)
    relators=prepare(item)[0];wd=reps()
    results=[]
    for names,mod in [(("A",),4),(("B",),4),(("A",),8),(("B",),8),
                      (("UT4",),4),(("Q16",),4),(("SD16",),4),
                      (("A","B","UT4","Q16","SD16"),4),
                      (("A","B","UT4","Q16","SD16"),8)]:
        r=audit(Bank(names,mod),wd,relators);results.append(r)
        print(json.dumps({k:v for k,v in r.items() if k!="witnesses"}),flush=True)
    print(json.dumps({"full_results":results}),flush=True)

if __name__=="__main__":main()
