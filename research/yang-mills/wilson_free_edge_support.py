#!/usr/bin/env python3
"""Enumerate candidate normalized connected supports on a single open 4D cell.

Marked opposite faces span axes 0,1 at axis 3=0, separated along axis 2.
Each of the 24 square faces is an interaction. All 32 edges are Haar links.
The free-edge cancellation excludes any support with an edge incident on
exactly one active face. Connectivity also excludes detached components.
Counts are NECESSARY support conditions, not weights or a decay bound.
"""
from itertools import combinations, product
from collections import Counter
import json

def faces_and_edges(d=4):
    faces=[]
    for a,b in combinations(range(d),2):
        rest=[k for k in range(d) if k not in (a,b)]
        for bits in product((0,1),repeat=d-2):
            x=[0]*d
            for k,v in zip(rest,bits):
                x[k]=v
            e=[]
            for t in (0,1):
                y=x.copy(); y[b]=t
                e.append((a,tuple(y)))
                y=x.copy(); y[a]=t
                e.append((b,tuple(y)))
            faces.append(((a,b,tuple(x)),frozenset(e)))
    return faces

def run():
    fs=faces_and_edges()
    N=len(fs)
    assert N==24
    edges=sorted(set().union(*(es for _,es in fs)))
    assert len(edges)==32
    masks=[sum(1<<j for j,(_,es) in enumerate(fs) if e in es) for e in edges]
    assert all(x.bit_count()==3 for x in masks)
    marks=[j for j,(f,_) in enumerate(fs) if f in [(0,1,(0,0,0,0)),(0,1,(0,0,1,0))]]
    assert len(marks)==2
    start=sum(1<<j for j in marks)
    allbits=(1<<N)-1
    adj=[sum(1<<k for k,(_,other) in enumerate(fs) if es&other) for _,es in fs]
    def connected(yes):
        seen=1<<marks[0]
        while True:
            new=seen
            for j in range(N):
                if seen&(1<<j):
                    new|=adj[j]&yes
            if new==seen:
                return seen==yes
            seen=new
    free=Counter(); conn=Counter()
    def dfs(yes,no):
        while True:
            oy,on=yes,no
            for m in masks:
                a=(yes&m).bit_count()
                u=m&~(yes|no)
                if a==1:
                    if not u:
                        return
                    if u.bit_count()==1:
                        yes|=u
                elif a==0 and u.bit_count()==1:
                    no|=u
                if yes&no:
                    return
            if (yes,no)==(oy,on):
                break
        u=allbits&~(yes|no)
        if not u:
            assert all((yes&m).bit_count()!=1 for m in masks)
            k=yes.bit_count()
            free[k]+=1
            if connected(yes):
                conn[k]+=1
            return
        bit=u&-u
        dfs(yes|bit,no)
        dfs(yes,no|bit)
    dfs(start,0)
    return {"dimension":4,"faces":N,"edges":len(edges),
            "marked_faces":[fs[j][0] for j in marks],"all_switch_settings":2**(N-2),
            "no_free_edge":dict(sorted(free.items())),
            "no_free_edge_connected":dict(sorted(conn.items())),
            "total_no_free_edge":sum(free.values()),
            "total_both_conditions":sum(conn.values())}

if __name__=="__main__":
    print(json.dumps(run(),indent=2))
