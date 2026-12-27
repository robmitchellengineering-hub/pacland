# Riemann Hypothesis — status in Sextant (honest record, not a proof claim)

28 December 2026 · created because "solved" must not be recorded as "proved" without independent verification

## What is actually claimed (December 2026)

OpenAI, with Levent Alpöge, **announced** a family of results using a method they call
*arithmetic tensor geometry* (placed tensors, Strassen's asymptotic spectrum, Liouville-type
estimates):

| result | status |
|---|---|
| Extended Riemann Hypothesis (incl. RH) | **announced** |
| ERH for Dedekind zeta functions | **announced, OpenAI-Lean-formalized** ("family 384") |
| abc conjecture | announced |
| elliptic-curve RH | announced |
| Birch–Swinnerton-Dyer rank equality | announced |
| Beal's conjecture | announced |

Survey: [Eto, "The Integers We Thought We Knew", arXiv:2612.39031](https://arxiv.org/html/2612.39031v1).
Press: [Nature, "Alien genius: OpenAI's latest maths claims stun researchers"](https://www.nature.com/articles/d41586-026-04079-8).

## The honest status — "claimed", not "solved"

"Solved" requires **independent community verification**: other mathematicians reproducing the
proof, no gap found, published and accepted. RH has **none of this yet**. The specific facts:

- The Lean formalization is **OpenAI's own check of OpenAI's proof** — a self-verification, not an
  independent one. "Lean-verified by the same party that wrote it" is evidence, not confirmation.
- The result is **contested**: hundreds of academics have publicly criticized Alpöge's claims and
  the surrounding handling (see the Nature piece and the wider reaction).
- No independent reproduction or refereed acceptance exists as of this writing.

So the correct Sextant tier is **`announced` / `unverified-external`** — one step below `proved`,
and it must not be promoted to `proved` by us. We hold no part of the proof, and we should not
import "millions of lines of proofs" we cannot check; that is not how a claim becomes a theorem
here.

## Why the primes are "the key" (the part of the intuition that is right)

RH is *about* the primes: the zeros of `ζ(s)` are, through the explicit formula, a Fourier-style
encoding of the prime distribution, so `Re ρ = 1/2` is exactly the statement that the primes are
as evenly distributed as the counting argument allows. So "primes are the key" is correct — but
there are **two different prime questions**, and it matters which one we are on:

| prime question | what it asks | our machinery |
|---|---|---|
| **distribution** | how primes are spaced/counted | RH, ζ-zeros, the explicit formula |
| **reciprocity** | the multiplicative order of algebraic numbers mod p | our golden-gate work: the proved mod-20 law, the 4q/8q biquadratic-reciprocity law, the cubic/septic layer |

Our golden-gate results live in the **reciprocity** column (quartic/biquadratic reciprocity for the
Gaussian primes `1+2i, 3+2i, 4+i, 5+2i`). RH lives in the **distribution** column. They are both
"prime arithmetic" and they do touch — reciprocity laws are the *input* to many prime-distribution
arguments — but they are **different theorems**, and nothing in our reciprocity work is RH or
implies RH. Claiming a bridge without a proof would be exactly the over-claim the honesty
discipline forbids.

## What Sextant should hold

1. **This status doc** — the honest record above. (Done here.)
2. **No `proved` claim for RH.** A Sextant claim, if added, carries `verdict: UNVERIFIED-EXTERNAL`,
   `tier: announced`, and points at the primary sources — never `FORCED`/`PROVED`.
3. **A watch item:** if independent verification appears (a refereed reproduction), promote it then,
   with the new primary source — not before.

The genuinely usable connection to our work is narrower and honest: our reciprocity laws (quartic
mod-20 / 4q/8q, and the open cubic/septic layer) are **concrete, machine-checked prime arithmetic**
that sits in the same landscape as RH without claiming to be RH. That is the value to keep; the
"RH is solved" headline is not ours to state.
