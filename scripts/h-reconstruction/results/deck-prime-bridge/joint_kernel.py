"""Verify the joint kernel is NONTRIVIAL: a product of orbit witnesses with masks XORing to 0."""
from flat_holonomy import (G, deck, primitive, reconstruct, source, word)
from discover import extend, sub

def main():
    _, by_index = source()
    q = by_index["0"]
    labels = G["generators"]
    masks = dict(zip(labels, deck[1]["deck_images"], strict=True))
    def mask(w):
        m = 0
        for x in w: m ^= masks[abs(x)]
        return m
    WITNESS = [-7,-14,20,1]
    axes, actions = reconstruct()
    orbit = [sub(extend(f), WITNESS) for _, f, _, _ in actions]
    print("orbit masks:", sorted(set(mask(w) for w in orbit)))
    # find three orbit elements whose masks XOR to 0
    from itertools import combinations
    found = None
    for combo in combinations(orbit, 3):
        if mask(combo[0]) ^ mask(combo[1]) ^ mask(combo[2]) == 0:
            found = combo
            break
    assert found is not None, "no triple XORs to 0"
    a, b, c = found
    print("triple masks:", [mask(a), mask(b), mask(c)], "XOR =", mask(a)^mask(b)^mask(c))
    print("triple words:", a, b, c)
    # compute the product's rho-value (should be identity) and its free-reduced form
    prod = []
    for w in found:
        prod.extend(w)
    # free reduce
    red = []
    for x in prod:
        if red and red[-1] == -x:
            red.pop()
        else:
            red.append(x)
    print("product (freely reduced):", red, "length", len(red))
    # rho-value of the product
    v = (1, 0, 0, 0)
    for x in red:
        v = primitive(word(q, [x])) if False else v  # placeholder
    # use the word evaluator
    vv = primitive(word(q, red)) if red else (1,0,0,0)
    print("rho(product) =", vv, "(should be identity (1,0,0,0))")
    print("delta(product) =", mask(red), "(should be 0)")
    print("NONTRIVIAL joint-kernel element:", len(red) > 0 and vv == (1,0,0,0) and mask(red) == 0)

if __name__ == "__main__":
    main()
