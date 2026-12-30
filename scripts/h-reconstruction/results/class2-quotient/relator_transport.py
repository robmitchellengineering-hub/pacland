"""Compute the relator transport f* induced by the signed map -1 -> 0 (map A):
for each source relator r, compute f(r) and match to a target relator (cyclic shift + inverse)."""
import json
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
src = data[0]; tgt = data[1]
perm=[0,6,14,19,22,17,1,15,16,20,24,11,18,21,2,7,8,5,12,3,9,13,4,23,10]
neg={1,2,4,5,6,7,10,12,13,14,15,17,18,21,22,24}
gs_src = src['generators']; gs_tgt = tgt['generators']
# map source generator LABEL -> source index; target index -> target label
src_idx = {g:i for i,g in enumerate(gs_src)}
# relators as lists of signed source indices
rel_src = [[ (src_idx[abs(x)], 1 if x>0 else -1) for x in w if abs(x) in src_idx ] for w in src['words']]
# target relators as lists of signed target indices
rel_tgt = [[ (gs_tgt.index(abs(x)), 1 if x>0 else -1) for x in w if abs(x) in gs_tgt ] for w in tgt['words']]

def apply_f(word):
    out=[]
    for (i, s) in word:
        j = perm[i]
        eps = -1 if j in neg else 1
        out.append((j, s*eps))
    return out

def free_reduce(word):
    st=[]
    for (i,s) in word:
        if st and st[-1][0]==i and st[-1][1]==-s:
            st.pop()
        else:
            st.append((i,s))
    return st

def canonical_forms(word):
    """all cyclic shifts and their reversals-inverses, free-reduced."""
    w = free_reduce(word)
    if not w:
        return [tuple()]
    forms=set()
    n=len(w)
    for k in range(n):
        cyc = w[k:]+w[:k]
        forms.add(tuple(cyc))
        # inverse (reverse + negate)
        inv = tuple((i,-s) for (i,s) in reversed(cyc))
        forms.add(inv)
    return forms

# build target relator canonical-form index
tgt_forms = {}
for idx, r in enumerate(rel_tgt):
    for f in canonical_forms(r):
        tgt_forms.setdefault(f, []).append(idx)

# match each source relator image
matched = []
unmatched = 0
for i, r in enumerate(rel_src):
    fr = apply_f(r)
    forms = canonical_forms(fr)
    hit = None
    for f in forms:
        if f in tgt_forms:
            hit = tgt_forms[f][0]
            break
    if hit is None:
        unmatched += 1
        matched.append(None)
    else:
        matched.append(hit)

print("source relators matched to target:", sum(1 for m in matched if m is not None), "of", len(rel_src))
print("unmatched:", unmatched)
print("relator transport is a bijection?", len(set(m for m in matched if m is not None))==36 and unmatched==0)
# save the transport as a list source-index -> target-index
print("transport (source relator -> target relator):", matched)
