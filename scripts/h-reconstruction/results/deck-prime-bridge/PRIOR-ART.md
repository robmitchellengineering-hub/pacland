# Prior art — H is already anchored in the Golden-Gates / corank literature

27 December 2026 · web research · so we cite, not reinvent

## The container is done (cite it)

H's discrete and continuous structure lands inside a mature, active area:

| our result | the literature | source |
|---|---|---|
| Hamilton quaternions `B = (−1,−1)` = `H`, ramified at 2 and ∞ | the quaternion algebra `H` (ramified at 2, ∞) | Ingalls–Jordan–Keeton–Logan–Zaytman |
| **free corank one** (no epimorphism onto a nonabelian free group) | the **corank** invariant `corank G = max{k : G ↠ F_k}` | [arXiv:1911.02137](https://ar5iv.labs.arxiv.org/html/1911.02137), §1 |
| dense `SU(2)` from norm-p gates | Golden Gates (optimal single-qubit synthesis) | [Sarnak's letter](https://math.berkeley.edu/~zstier/sarnakletter.pdf) |
| `(5/p) → PGL₂/PSL₂`, order mod p | the Legendre-symbol reduction classes | Sarnak; [Parzanchevski's slides](https://simons.berkeley.edu/sites/default/files/docs/6177/simonsparzan.pdf) (`S_p ⊆ PGL₂(ℤ[1/p])`) |

So **our `free corank one` is the named "corank" invariant** in Ingalls–Jordan–Keeton–Logan–Zaytman,
who prove it grows *doubly exponentially* in `n` for the cyclotomic families and is `0` exactly for
`n = 8,12,16,24`. Our `corank(G) = 1` is a specific instance of this invariant. The object `H` is
the same one their whole theory is built on.

## What is finer / plausibly new (ours)

The literature computes the **corank of the whole group**. It does not appear to contain:

- the **mod-40 generic-order rule** for the single gate `1+2i`;
- the **exact identity** `r = (1+2i)²/5 = (−3+4i)/5` (the 3-4-5 Pythagorean unit);
- the **defect = index of the Pythagorean unit** conjecture.

These are arithmetic computations about one *gate*, finer than group-level corank.

## Separate (not ours): OpenAI / Alpöge, December 2026

A *different* method — **arithmetic tensor geometry** (placed tensors, Strassen's asymptotic
spectrum, Liouville-type estimates) — is claimed to prove **ERH, abc, elliptic-curve RH, BSD rank
equality, and Beal's conjecture**. Survey: [Eto, "The Integers We Thought We Knew", arXiv:2612.39031](https://arxiv.org/html/2612.39031v1).
Status: **announced, not independently confirmed** (and contested — see
[Nature's "Alien genius"](https://www.nature.com/articles/d41586-026-04079-8)). This is not the
golden-gate/Legendre/order machinery; any connection between its "arithmetic estimate" and our
"index of the Pythagorean unit" is conjectural.

## Correct framing going forward

```text
H's discrete+continuous object  =  instance of Golden Gates (cite Sarnak, I-J-K-L-Z)
H's free corank one             =  instance of the corank invariant (cite I-J-K-L-Z)
H's mod-40 rule + Pythagorean index =  finer single-gate arithmetic, plausibly NEW (our contribution)
OpenAI/Alpöge ERH/abc/BSD      =  separate tensor-geometry method, unconfirmed
```
