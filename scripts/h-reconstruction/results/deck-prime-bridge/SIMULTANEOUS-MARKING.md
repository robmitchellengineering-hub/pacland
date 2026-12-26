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

## Verified: the split is canonical, and the S₃ is genuine

The bit-usage counts `[3, 3, 3, 15]` and the deck-value multiplicities `{0000:10, 1000:6, 1001:3,
1010:3, 1100:3}` are **identical across all five presentations** — the `{bit3}` vs `{bits 0,1,2}`
split is a canonical deck invariant, not a presentation artifact.

The **relator structure confirms it** and pins the S₃ symmetry exactly: each of the three weight-2
deck images `1001, 1010, 1100` (bits 0,1,2) appears in **exactly six relators**, while `1000`
(bit 3) appears in twenty-four. So bits 0,1,2 are genuinely S₃-symmetric — there is **no** relator-level
datum that distinguishes bit 0 from bit 1 from bit 2.

```text
deck 1001 (bit0): relators 11,12,13,14,24,25      deck 1010 (bit1): 27,28,29,30,34,35
deck 1100 (bit2): relators 0,1,2,3,17,18          deck 1000 (bit3): 24 relators
```

## The result of the simultaneous marking

**Pinned:** `bit 3 ↔ prime 5` (the distinguished acting norm) and `{bits 0,1,2} ↔ {13,17,29}` (the
target primes) — this is the full `{base}` vs `{targets}` split, canonical in both the deck data and
the Legendre/determinant structure.

**Residual S₃ ambiguity:** which of `{13,17,29}` maps to which of `{bits 0,1,2}` is **not** determined
by the deck data (bits 0,1,2 are S₃-symmetric in both the deck map and the relators). The Legendre
matrix *does* distinguish the three primes (`(5/13)=(5/17)=−1`, `(5/29)=+1`, so 29 is the square-for-5
target), but there is no deck coordinate to anchor that distinction to.

Breaking the S₃ requires one of: (i) the **deck-action definition** that names the four bits, or (ii) an
**independent order measurement** — e.g. measure the norm-5 move's order at 17 (16) vs 29 (14) on
independently marked data, which would separate 17 from 29 and break the symmetry.

## Replay

```sh
python3 -c "import json; d=json.load(open('scripts/h-reconstruction/results/class2-quotient/PACLAND-recovered-presentations.json')); print([sorted(set(p['deck_images'])) for p in d])"
```
