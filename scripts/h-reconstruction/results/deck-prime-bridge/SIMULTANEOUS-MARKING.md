# The deck map breaks S₄ to S₃ — a candidate for the simultaneous marking

26 December 2026 • [complete prime dynamics](complete_prime_dynamics.py) • [prime marking](prime_marking.py)

The stored deck map of presentation −1 assigns the 25 generators to the five deck elements

```text
{0, 8, 9, 10, 12}  =  {0000, 1000, 1001, 1010, 1100}   (4-bit)
```

with bit-usage counts `bit0=3, bit1=3, bit2=3, bit3=15`. So **bit 3 is distinguished** (present in
every non-trivial image: `1000`, `1001`, `1010`, `1100`), while **bits 0, 1, 2 are used symmetrically**
(3 generators each, in `1001`, `1010`, `1100`). This is *not* the full S₄: the stabilizer of this
labelling is the S₃ that permutes bits {0,1,2}, not the S₄ that permutes all four.

This is the first **S₄-breaking** structure found in the deck data itself (contrast README §3:
"all 24 permutations lift, so the four coordinates do not by themselves name four primes" — that
statement is about the deck *group*; the deck *map* is a specific labelling that breaks S₄ to S₃).

## The hypothesis to pin

The Legendre matrix (`prime_marking.py`) also distinguishes **one** prime — the *acting* norm 5, whose
determinant class `(5/13)=−1, (5/17)=−1, (5/29)=+1` is the datum that fixes the Move^112/84/48 orders.
The candidate simultaneous marking is therefore:

```text
bit 3 (distinguished deck coordinate)  ↔  prime 5  (the acting norm)
bits 0,1,2 (symmetric deck coordinates)  ↔  primes {13, 17, 29}  (the targets, S₃-symmetric)
```

**Unverified.** This matching needs the deck-action definition (which name the four bits) or an
independent observation of one prime's marking. The S₃ symmetry among {13,17,29} is *consistent* with
the Legendre matrix (13 and 17 both have `(5/p)=−1`, 29 has `(5/p)=+1`, so the {13,17} vs {29}
distinction is *not* captured by the bit-usage pattern alone — only the {5} vs {13,17,29} split is).

## Replay

```sh
python3 -c "import json; d=json.load(open('scripts/h-reconstruction/results/class2-quotient/PACLAND-recovered-presentations.json')); deck=d[0]['deck_images']; print(sorted(set(deck)))"
```
