"""Exact separation of the radius-four word ball by pi and slopes 2 and 3.
About a minute and under 1 GiB in the development environment. No probabilistic
acceptance: every list in a common hash bucket is retained and compared.
"""
from collections import Counter
from itertools import product
from short_kernel import alphabet, derive
from free_deck import labels, tree_map, project, normal
from flat_holonomy import family, reconstruct, word, primitive, multiply

if not __debug__:
    raise SystemExit("Assertions required")


def pr(v):
    a = primitive(v)
    return tuple(-x for x in a) if next(x for x in a if x)<0 else a


def main():
    rules,red = derive(width=4)
    assert len(rules)==4273
    axes,_ = reconstruct()

    def base(t):
        q = family(axes,t)
        return {x:primitive(word(q,tree_map[x])) for x in labels}

    b,c = base(2),base(3)
    P = {x:project([x]) for x in alphabet}
    S = {x:word(b,[x]) for x in alphabet}

    def key(w):
        return normal(j for i in w for j in P[i])[1],pr(word(b,w))

    def other(w):
        return pr(word(c,w))

    assert all(key(x)==key(y) and other(x)==other(y) for x,y in rules.items())
    # Do not merge collisions by hash or by one representation. On rare repeats
    # retain a list and verify each pair with exact projective numerators.
    seen,extra = {},{}
    pairs = Counter()

    def insert(u,k):
        h = hash(k)
        if h not in seen:
            seen[h] = u
            return
        bucket = extra.setdefault(h,[seen[h]])
        for old in bucket:
            if key(old)==k:
                assert key(u)==k and other(old)!=other(u), (old,u)
                pairs[len(old)+len(u)] += 1
        bucket.append(u)

    prefixes = []
    counts = Counter()
    for i in range(4):
        for w in product(alphabet,repeat=i):
            if red(w)!=w:
                continue
            k = key(w)
            insert(w,k)
            counts[i] += 1
            if i==3:
                prefixes.append((w,k))
    # Every proper substring of a surviving length-four word lies in its
    # length-three prefix or suffix. Test the whole four-letter rule last.
    ends = {w[-2:] for w,_ in prefixes}
    choices = {a:[x for x in alphabet if red(a+(x,))==a+(x,)] for a in ends}
    for w,(p,v) in prefixes:
        for x in choices[w[-2:]]:
            u = w+(x,)
            if u in rules:
                continue
            k = normal(p+P[x])[1],pr(multiply(v,S[x]))
            insert(u,k)
            counts[4] += 1
    assert counts=={0:1,1:44,2:1740,3:68370,4:2685262}
    print("PASS rules",len(rules),"survivors by length",dict(sorted(counts.items())))
    print("PASS pairs separated at slope 3 by total length",dict(sorted(pairs.items())))
    print("PASS injective joint key on",sum(counts.values()),"irreducible strings")


if __name__=="__main__":
    main()
