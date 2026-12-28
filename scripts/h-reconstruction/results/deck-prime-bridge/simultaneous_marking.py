"""Check how the four bit counts change under certified generator substitutions."""
from discover import data, deck
G = data[1]
import json
from pathlib import Path


def counts(masks):
    return tuple(sum((m>>i)&1 for m in masks) for i in range(4))


if __name__=="__main__":
    if not __debug__:
        raise SystemExit("Run without -O")
    from subprocess import run
    import sys
    here = Path(__file__).resolve().parent
    run([sys.executable,str(here/"verify.py")],check=True)
    cert = json.loads((here/"certificate.json").read_text())
    assert all(counts(g["deck_images"])==(3,3,3,15) for g in data)
    labels = dict(zip(G["generators"],deck[1]["deck_images"],strict=True))
    def mask(w):
        m = 0
        for x in w:
            m ^= labels[abs(x)]
        return m
    results = [counts([mask(w) for w in p["forward"]]) for p in cert["permutations"]]
    for i in range(4):
        assert results.count(tuple(15 if i==j else 3 for j in range(4)))==6
    print("PASS each high-count coordinate occurs six times under the 24 word lifts")
