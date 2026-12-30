"""Regenerate all three study archives and check the joint experiment independently."""
import json
from itertools import product
from math import isqrt
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "src"))
from pacland.h_primes import conics, prime23, twins, edge_pairs, joint

ARCHIVE = ROOT / "docs/research/prime-observations"


def verify_joint():
    # Independent coordinate-box enumeration, without signed orbit reduction.
    ps = (17, 19, 23)
    def point(v,p):
        t = next(u for u in v if u % p)
        return tuple(x * pow(t,-1,p) % p for x in v)

    by_shape = {}
    for n in (7429, 14858, 22287, 29716):
        r = isqrt(n)
        for x in range(-r,r+1):
            for y in range(-r,r+1):
                m = n-x*x-y*y
                if m < 0:
                    continue
                z = isqrt(m)
                if z*z != m or x%2 != y%2 or x%2 != z%2:
                    continue
                v = (x,y,z)
                if any(all(t%p==0 for t in v) for p in ps):
                    continue
                row = tuple(point(v,p) for p in ps)
                by_shape.setdefault(tuple(sorted(map(abs,v))),set()).add(row)
        if n != 29716 and by_shape:
            raise ValueError("earlier common lift")
    rows = set().union(*by_shape.values())
    n, observed = joint.minimum(ps)
    if n!=29716 or set(observed)!=rows or len(rows)!=240 or len(by_shape)!=10:
        raise ValueError("lift mismatch")
    # Associate a bit mask of possible shapes with each observed pair.
    tables = [{}, {}, {}]
    keys = sorted(by_shape)
    for i,k in enumerate(keys):
        for a,b,c in by_shape[k]:
            for tab,pair in zip(tables,((a,b),(a,c),(b,c))):
                tab[pair] = tab.get(pair,0) | (1<<i)
    false = []
    for a,b,c in product(*[set(x) for x in zip(*rows)]):
        masks = tuple(t.get(pair,0) for t,pair in zip(tables,((a,b),(a,c),(b,c))))
        if all(masks) and (a,b,c) not in rows:
            false.append(masks)
    def errors(colours):
        return sum(any(all(m&colour for m in masks) for colour in colours) for masks in false)
    tags = joint.tag_experiment()
    colours = [sum(1<<keys.index(k) for k in group) for group in tags["partition"]]
    if sorted(k for group in tags["partition"] for k in group)!=keys:
        raise ValueError("invalid partition")
    if len(false)!=432 or len(colours)!=3 or errors(colours):
        raise ValueError("joint recovery failed")
    if min(errors((i,i^1023)) for i in range(512)) != 48:
        raise ValueError("two-colour control failed")
    proof = tags["two_label_obstruction"]
    centre = 1 << keys.index(proof["centre"])
    leaves = [1 << keys.index(s) for s in proof["leaves"]]
    if [errors([centre | leaf]) for leaf in leaves] != [24,24,24] or errors([sum(leaves)]) != 24:
        raise ValueError("four-shape obstruction failed")
    result = {"comparison":joint.compare(ps), "tags":tags}
    if json.loads(json.dumps(result))!=json.loads((ARCHIVE/"joint.json").read_text()):
        raise ValueError("joint certificate changed")


def main():
    verify_joint()
    windows = joint.transfer_controls()
    if json.loads(json.dumps(windows)) != json.loads((ARCHIVE/"windows.json").read_text()):
        raise ValueError("prime-window comparison changed")
    if len(windows) != 18 or [w["3+5"] for w in windows if w["3+5"]] != [96,48]:
        raise ValueError("unexpected transfer control")
    with TemporaryDirectory() as tmp:
        for folder,modules in (("conics",[conics]),("prime23",[prime23]),("pairs",[twins,edge_pairs])):
            dest = Path(tmp)/folder
            dest.mkdir()
            for mod in modules:
                mod.generate(dest)
            expected = ARCHIVE/folder
            names = {f.name for f in expected.iterdir() if f.suffix in {".csv",".json"}}
            if names!={f.name for f in dest.iterdir()}:
                raise ValueError("archive manifest mismatch: "+folder)
            for name in names:
                actual = (dest/name).read_text()
                stored = (expected/name).read_text()
                if name.endswith(".json"):
                    actual, stored = json.loads(actual), json.loads(stored)
                if actual!=stored:
                    raise ValueError("replay mismatch: "+name)
    print("PASS conics 304, placements 506, twins 1224, triple 240/672, shape labels 3")


if __name__ == "__main__":
    main()
