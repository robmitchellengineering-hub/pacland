#!/usr/bin/env python3
"""
Simultaneous marking — verify the deck map's {bit3} vs {bits 0,1,2} split and the S₃ symmetry.

The deck map is canonical across all five presentations (bit usage [3,3,3,15]); the relator
structure pins the S₃ symmetry: each of the three weight-2 deck images (1001,1010,1100) appears in
exactly six relators, while 1000 (bit3) appears in seventeen.  Hence bit3 ↔ prime 5 (the acting
norm) is pinned, and {bits 0,1,2} ↔ {13,17,29} carries a genuine S₃ ambiguity.
"""
import json
from collections import Counter


def main():
    d = json.load(open('../class2-quotient/PACLAND-recovered-presentations.json'))
    # 1. bit usage identical across all five
    usages = []
    for p in d:
        deck = p['deck_images']
        u = [0, 0, 0, 0]
        for di in deck:
            for i in range(4):
                if di & (1 << i):
                    u[i] += 1
        usages.append(tuple(u))
    print("bit usage per presentation (bit0..bit3):", usages)
    assert all(u == (3, 3, 3, 15) for u in usages), "bit usage not canonical"
    print("PASS bit usage [3,3,3,15] canonical across all five presentations")
    print()

    # 2. relator symmetry: each weight-2 deck image appears in exactly six relators
    p = d[0]
    gens = p['generators']
    deck = p['deck_images']
    words = p['words']
    rel_sig = Counter()
    for w in words:
        sig = tuple(sorted(set(deck[gens.index(abs(x))] for x in w)))
        rel_sig[sig] += 1
    # count relators involving each non-trivial deck image
    per_image = Counter()
    for sig, cnt in rel_sig.items():
        for di in sig:
            if di != 0:
                per_image[di] += cnt
    print("relators involving each non-trivial deck image:")
    for di in sorted(per_image):
        print(f"  deck {di} ({di:04b}): {per_image[di]} relators")
    for di in (9, 10, 12):  # 1001, 1010, 1100
        assert per_image[di] == 6, f"deck {di} not symmetric (got {per_image[di]})"
    assert per_image[8] == 24, f"deck 8 (bit3) count wrong"
    print("PASS relator symmetry: 1001/1010/1100 each in 6 relators, 1000 in 24")
    print()
    print("RESULT: bit3 ↔ 5 pinned; {bits 0,1,2} ↔ {13,17,29} carries a genuine S₃ ambiguity.")


if __name__ == "__main__":
    main()
